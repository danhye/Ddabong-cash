package com.ssafy.a108.domain.user.service;

import at.favre.lib.crypto.bcrypt.BCrypt;
import com.ssafy.a108.domain.user.dto.request.CustomerRegisterRequest;
import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.domain.user.dto.response.CustomerLoginResponse;
import com.ssafy.a108.domain.user.dto.response.CustomerRegisterResponse;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.UserStatus;
import com.ssafy.a108.domain.user.repository.CustomerRepository;
import com.ssafy.a108.domain.user.repository.UsersRepository;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.global.auth.JwtProperties;
import com.ssafy.a108.global.auth.JwtProvider;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class CustomerServiceImpl implements CustomerService{

    private final UsersRepository usersRepository;
    private final CustomerRepository customerRepository;
    private final WalletRepository walletRepository;
    private final JwtProvider jwtProvider;
    private final RedisRepository redisRepository;
    private final JwtProperties jwtProperties;

    private static final String ROLE_CUSTOMER = "CUSTOMER";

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
        User user = User.builder()
                .email(request.getEmail())
                .name(request.getName())
                .passwordHash(passwordHash)
                .build();
        usersRepository.save(user);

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

        // 5. Wallet 생성 (임시 주소 - 추후 블록체인 연동 시 교체)
        Wallet wallet = Wallet.builder()
                .walletType(WalletType.CUSTOMER)
                .walletAddress("0x" + user.getUserId())
                .user(user)
                .build();
        walletRepository.save(wallet);

        return new CustomerRegisterResponse(user, customer);
    }

    // 소비자 로그인
    @Transactional
    public CustomerLoginResponse login(LoginRequest request) {

        // 1. 이메일로 사용자 조회
        User user = usersRepository.findByEmail(request.getEmail())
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
}