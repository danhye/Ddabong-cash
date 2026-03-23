package com.ssafy.a108.domain.user.service;

import at.favre.lib.crypto.bcrypt.BCrypt;
import com.ssafy.a108.domain.user.dto.CustomerRegisterRequest;
import com.ssafy.a108.domain.user.dto.CustomerRegisterResponse;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.Users;
import com.ssafy.a108.domain.user.repository.CustomerRepository;
import com.ssafy.a108.domain.user.repository.UsersRepository;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class CustomerService {

    private final UsersRepository usersRepository;
    private final CustomerRepository customerRepository;
    private final WalletRepository walletRepository;

    // 소비자 회원가입
    @Transactional
    public CustomerRegisterResponse register(CustomerRegisterRequest request) {

        // 1. 이메일 중복 확인
        if (usersRepository.existsByEmail(request.getEmail())) {
            throw new BusinessException(ErrorCode.DUPLICATE_EMAIL);
        }

        // 2. 비밀번호 BCrypt 암호화
        String passwordHash = BCrypt.withDefaults()
                .hashToString(12, request.getPassword().toCharArray());

        // 3. Users 저장
        Users users = Users.builder()
                .email(request.getEmail())
                .name(request.getName())
                .passwordHash(passwordHash)
                .build();
        usersRepository.save(users);

        // 4. Customer 저장
        Customer customer = Customer.builder()
                .users(users)
                .nickname(request.getNickname())
                .phone1(request.getPhone1())
                .phone2(request.getPhone2())
                .phone3(request.getPhone3())
                .defaultAddress(request.getDefaultAddress())
                .detailAddress(request.getDetailAddress())
                .build();
        customerRepository.save(customer);

        // 5. Wallet 생성 (임시 주소 - 추후 블록체인 연동 시 교체)
        Wallet wallet = Wallet.builder()
                .walletType(WalletType.CUSTOMER)
                .walletAddress("0x" + users.getUserId())
                .users(users)
                .build();
        walletRepository.save(wallet);

        return new CustomerRegisterResponse(users, customer);
    }
}