package com.ssafy.a108.domain.user.service;

import at.favre.lib.crypto.bcrypt.BCrypt;
import com.ssafy.a108.domain.user.dto.request.CustomerRegisterRequest;
import com.ssafy.a108.domain.user.dto.request.CustomerUpdateRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerProfileResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerUpdateResponse;
import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerLoginResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerRegisterResponse;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.UserStatus;
import com.ssafy.a108.domain.user.repository.CustomerRepository;
import com.ssafy.a108.domain.user.repository.UserRepository;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.global.auth.JwtProperties;
import com.ssafy.a108.global.auth.JwtProvider;
import com.ssafy.a108.global.common.util.AesEncryptor;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.blockchain.EthTransferService;
import com.ssafy.a108.infra.redis.RedisRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.web3j.crypto.ECKeyPair;
import org.web3j.crypto.Keys;

@Service
@RequiredArgsConstructor
public class CustomerServiceImpl implements CustomerService{

    private final UserRepository userRepository;
    private final CustomerRepository customerRepository;
    private final WalletRepository walletRepository;
    private final JwtProvider jwtProvider;
    private final RedisRepository redisRepository;
    private final JwtProperties jwtProperties;

    private static final String ROLE_CUSTOMER = "CUSTOMER";
    private final AesEncryptor aesEncryptor;
    private final EthTransferService ethTransferService;

    /* 소비자 회원가입 */
    @Transactional
    public CustomerRegisterResponse register(CustomerRegisterRequest request) {

        // 1. 이메일 중복 확인
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BusinessException(ErrorCode.DUPLICATE_EMAIL);
        }

        // 2. 비밀번호 BCrypt 암호화
        String passwordHash = BCrypt.withDefaults()
                .hashToString(12, request.getPassword().toCharArray());

        // 3. User 저장
        User user = User.builder()
                .email(request.getEmail())
                .name(request.getName())
                .passwordHash(passwordHash)
                .build();
        userRepository.save(user);

        // 4. Customer 저장
        Customer customer = Customer.builder()
                .user(user)
                .nickname(request.getNickname())
                .phone1(request.getPhone1())
                .phone2(request.getPhone2())
                .phone3(request.getPhone3())
                .defaultAddress(request.getDefaultAddress())
                .detailAddress(request.getDetailAddress())
                .build();
        customerRepository.save(customer);

        // 5. Wallet 생성 (개인키 AES 암호화 저장)
        String[] walletInfo = generateWalletWithKey();
        String walletAddress = walletInfo[0];
        String encryptedPrivateKey = walletInfo[1];

        Wallet wallet = Wallet.builder()
                .walletType(WalletType.CUSTOMER)
                .walletAddress(walletAddress)
                .encryptedPrivateKey(encryptedPrivateKey)
                .user(user)
                .build();
        walletRepository.save(wallet);

        // 6. 소비자 지갑에 Gas비 충전
        ethTransferService.sendGasFee(walletAddress);

        return new CustomerRegisterResponse(user, customer, wallet);
    }

    /* 소비자 로그인 */
    @Transactional
    public CustomerLoginResponse login(LoginRequest request) {

        // 1. 이메일로 사용자 조회
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new BusinessException(ErrorCode.INVALID_CREDENTIALS));

        // 2. 탈퇴 계정 확인
        if(user.getUserStatus() == UserStatus.INACTIVE) {
            throw new BusinessException(ErrorCode.INACTIVE_ACCOUNT);
        }

        // 3. 비밀번호 검증
        BCrypt.Result result = BCrypt.verifyer()
                .verify(request.getPassword().toCharArray(),
                        user.getPasswordHash());
        if(!result.verified) {
            throw new BusinessException(ErrorCode.INVALID_CREDENTIALS);
        }

        // 4. 마지막 로그인 시간 업데이트
        user.updateLastLoginAt();

        // 5. JWT 발급
        String accessToken = jwtProvider.generateAccessToken(
                user.getUserId(), ROLE_CUSTOMER);
        String refreshToken = jwtProvider.generateRefreshToken(
                user.getUserId()
        );

        // 6. Refresh Token Redis 저장
        long refreshTtlSeconds = jwtProperties.getRefreshTokenExpiration() / 1000;
        redisRepository.save(
            "refresh:" + user.getUserId(),
                refreshToken,
                refreshTtlSeconds
        );

        // role Redis 저장
        redisRepository.save(
                "role:" + user.getUserId(),
                ROLE_CUSTOMER,
                refreshTtlSeconds
        );

        // 7. Customer 닉네임 조회
        Customer customer = customerRepository
                .findById(user.getUserId())
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        return CustomerLoginResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .customerId(user.getUserId())
                .nickname(customer.getNickname())
                .build();
    }

    /* 소비자 로그아웃 */
    @Transactional
    public void logout(String accessToken) {

        // 1. AccessToken에서 userId 추출
        Integer userId = jwtProvider.getUserId(accessToken);

        // 2. AccessToken 블랙리스트 등록 (남은 만료시간 동안 유지)
        long accessTtlSeconds = jwtProperties.getAccessTokenExpiration() / 1000;
        redisRepository.save(
                "blacklist:" + accessToken,
                "logout",
                accessTtlSeconds
        );

        // 3. RefreshToken 삭제
        redisRepository.delete("refresh:" + userId);

        // 4. Role 삭제
        redisRepository.delete("role:" + userId);
    }

    /* 소비자 정보 조회 */
    @Transactional(readOnly = true)
    public CustomerProfileResponse getProfile(Integer userId) {

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        Customer customer = customerRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        return new CustomerProfileResponse(user, customer);
    }

    /* 소비자 정보 수정 */
    @Transactional
    public CustomerUpdateResponse updateProfile(Integer userId, CustomerUpdateRequest request) {

        // 모든 필드가 비어있으면 400 오류
        if(request.isEmpty()) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        Customer customer = customerRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        customer.updateProfile(
                request.getNickname(),
                request.getPhone1(),
                request.getPhone2(),
                request.getPhone3(),
                request.getDefaultAddress(),
                request.getDetailAddress()
        );

        return new CustomerUpdateResponse(user, customer);
    }

    /* 소비자 회원 탈퇴 */
    @Transactional
    public void deactivate(Integer userId, String accessToken) {

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        if(user.getUserStatus() == UserStatus.INACTIVE) {
            throw new BusinessException(ErrorCode.ALREADY_INACTIVE);
        }

        // 소프트 딜리트
        user.deactivate();

        // AccessToken 블랙리스트 등록
        long accessTtlSeconds = jwtProperties.getAccessTokenExpiration() / 1000;
        redisRepository.save(
                "blacklist:" + accessToken,
                "deactivate",
                accessTtlSeconds
        );

        // RefreshToken / Role 삭제
        redisRepository.delete("refresh:" + userId);
        redisRepository.delete("role:" + userId);
    }

    // 지갑 주소 + 개인키 생성
    private String[] generateWalletWithKey() {
        try {
            ECKeyPair keyPair = Keys.createEcKeyPair();
            String address = "0x" + Keys.getAddress(keyPair);

            // 개인키 16진수 변환 후 AES 암호화
            String privateKeyHex = keyPair.getPrivateKey().toString(16);
            String encryptedPrivateKey = aesEncryptor.encrypt(privateKeyHex);

            return new String[]{address, encryptedPrivateKey};
        } catch (Exception e) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }
    }
}
