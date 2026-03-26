package com.ssafy.a108.domain.account.service;

import com.ssafy.a108.domain.account.dto.request.AccountAuthConfirmRequest;
import com.ssafy.a108.domain.account.dto.request.AccountAuthRequest;
import com.ssafy.a108.domain.account.dto.response.AccountAuthResponse;
import com.ssafy.a108.domain.account.dto.response.AccountResponse;
import com.ssafy.a108.domain.account.entity.Account;
import com.ssafy.a108.domain.account.entity.DummyAccount;
import com.ssafy.a108.domain.account.repository.AccountRepository;
import com.ssafy.a108.domain.account.repository.DummyAccountRepository;
import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.domain.user.repository.UserRepository;
import com.ssafy.a108.global.client.SsafyApiClient;
import com.ssafy.a108.global.common.util.AesEncryptor;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AccountServiceImpl implements AccountService {

    private final UserRepository userRepository;
    private final AccountRepository accountRepository;
    private final DummyAccountRepository dummyAccountRepository;
    private final SsafyApiClient ssafyApiClient;
    private final AesEncryptor aesEncryptor;

    // 1원 인증 요청
    @Override
    @Transactional
    public AccountAuthResponse requestAuth(Integer userId, AccountAuthRequest request) {

        // 이미 계좌 등록된 경우
        if (accountRepository.existsByUser_UserId(userId)) {
            throw new BusinessException(ErrorCode.DUPLICATE_ACCOUNT);
        }

        // 은행코드와 계좌번호 앞 3자리 일치 검증
        String accountBankCode = request.getAccountNo().substring(0, 3);
        if (!accountBankCode.equals(request.getBankCode())) {
            throw new BusinessException(ErrorCode.INVALID_BANK_CODE);
        }

        // dummy_accounts에서 userKey 조회
        DummyAccount dummyAccount = dummyAccountRepository
                .findByAccountNo(request.getAccountNo())
                .orElseThrow(() -> new BusinessException(
                        ErrorCode.INVALID_ACCOUNT_NO));

        // 1원 인증 요청
        ssafyApiClient.sendOneWonAuth(
                request.getAccountNo(),
                dummyAccount.getUserKey()
        );

        // 시연용 - 거래내역에서 인증코드 조회 후 응답에 포함
        String authCode = ssafyApiClient.getAuthCodeFromHistory(
                request.getAccountNo(),
                dummyAccount.getUserKey()
        );

        return AccountAuthResponse.builder()
                .accountNo(request.getAccountNo())
                .authCode(authCode)  // ← 시연용 인증코드 포함!
                .build();
    }

    // 1원 인증 확인 + 계좌 등록
    @Override
    @Transactional
    public AccountResponse confirmAuth(Integer userId,
                                       AccountAuthConfirmRequest request) {

        // 이미 계좌 등록된 경우
        if (accountRepository.existsByUser_UserId(userId)) {
            throw new BusinessException(ErrorCode.DUPLICATE_ACCOUNT);
        }

        // dummy_accounts에서 userKey 조회
        DummyAccount dummyAccount = dummyAccountRepository
                .findByAccountNo(request.getAccountNo())
                .orElseThrow(() -> new BusinessException(
                        ErrorCode.INVALID_ACCOUNT_NO));

        // 1원 인증 확인
        boolean isValid = ssafyApiClient.checkAuthCode(
                request.getAccountNo(),
                dummyAccount.getUserKey(),
                request.getAuthCode()
        );

        if (!isValid) {
            throw new BusinessException(ErrorCode.INVALID_AUTH_CODE);
        }

        // 계좌번호 AES 암호화 후 저장
        String encryptedAccountNo = aesEncryptor.encrypt(
                request.getAccountNo());

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(
                        ErrorCode.USER_NOT_FOUND));

        Account account = Account.builder()
                .bankCode("999")
                .accountNumber(encryptedAccountNo)
                .accountHolderName(aesEncryptor.encrypt(
                        dummyAccount.getUserId()))
                .user(user)
                .build();
        accountRepository.save(account);

        return new AccountResponse(
                account,
                aesEncryptor.maskAccountNumber(request.getAccountNo())
        );
    }

    // 계좌 조회
    @Override
    @Transactional(readOnly = true)
    public AccountResponse getAccount(Integer userId) {

        Account account = accountRepository.findByUser_UserId(userId)
                .orElseThrow(() -> new BusinessException(
                        ErrorCode.ACCOUNT_NOT_FOUND));

        String decryptedAccountNo = aesEncryptor.decrypt(
                account.getAccountNumber());

        return new AccountResponse(
                account,
                aesEncryptor.maskAccountNumber(decryptedAccountNo)
        );
    }
}