package com.ssafy.a108.domain.business.service;

import at.favre.lib.crypto.bcrypt.BCrypt;
import com.ssafy.a108.domain.business.dto.request.BusinessRegisterRequest;
import com.ssafy.a108.domain.business.dto.request.BusinessUpdateRequest;
import com.ssafy.a108.domain.business.dto.response.BusinessLoginResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessProfileResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessRegisterResponse;
import com.ssafy.a108.domain.business.dto.response.BusinessUpdateResponse;
import com.ssafy.a108.domain.business.entity.Business;
import com.ssafy.a108.domain.business.repository.BusinessRepository;
import com.ssafy.a108.global.common.dto.request.LoginRequest;
import com.ssafy.a108.domain.user.entity.UserStatus;
import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.domain.user.repository.UserRepository;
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
public class BusinessServiceImpl implements BusinessService{

    private final UserRepository usersRepository;
    private final BusinessRepository businessRepository;
    private final JwtProvider jwtProvider;
    private final JwtProperties jwtProperties;
    private final RedisRepository redisRepository;

    private static final String ROLE_BUSINESS = "BUSINESS";

    /* 사업자 회원가입 */
    @Transactional
    public BusinessRegisterResponse register(BusinessRegisterRequest request) {

        // 1. 이메일 중복 확인
        if (usersRepository.existsByEmail(request.getEmail())) {
            throw new BusinessException(ErrorCode.DUPLICATE_EMAIL);
        }

        // 2. 사업자등록번호 중복 확인
        if (businessRepository.existsByBusinessNumber(request.getBusinessNumber())) {
            throw new BusinessException(ErrorCode.DUPLICATE_BUSINESS_NUMBER);
        }

        // 3. 비밀번호 BCrypt 암호화
        String passwordHash = BCrypt.withDefaults()
                .hashToString(12, request.getPassword().toCharArray());

        // 4. Users 저장
        User user = User.builder()
                .email(request.getEmail())
                .name(request.getName())
                .passwordHash(passwordHash)
                .build();
        usersRepository.save(user);

        // 5. Business 저장
        Business business = Business.builder()
                .user(user)
                .businessNumber(request.getBusinessNumber())
                .ownerName(request.getOwnerName())
                .build();
        businessRepository.save(business);

        return new BusinessRegisterResponse(user, business);
    }

    /* 사업자 로그인 */
    @Transactional
    public BusinessLoginResponse login(LoginRequest request) {

        // 1. 이메일로 사용자 조회
        User user = usersRepository.findByEmail((request.getEmail()))
                .orElseThrow(() -> new BusinessException(ErrorCode.INVALID_CREDENTIALS));

        // 2. 탈퇴 계정 확인
        if(user.getUserStatus() == UserStatus.INACTIVE) {
            throw new BusinessException(ErrorCode.INACTIVE_ACCOUNT);
        }

        // 3. 사업자 계정 확인
        Business business = businessRepository.findById(user.getUserId())
                .orElseThrow(() -> new BusinessException(ErrorCode.INVALID_CREDENTIALS));

        // 4. 비밀번호 검증
        BCrypt.Result result = BCrypt.verifyer()
                .verify(request.getPassword().toCharArray(),
                        user.getPasswordHash());
        if(!result.verified) {
            throw new BusinessException(ErrorCode.INVALID_CREDENTIALS);
        }

        // 5. 마지막 로그인 시간 업데이트
        user.updateLastLoginAt();

        // 6. JWT 발급
        String accessToken = jwtProvider.generateAccessToken(
                user.getUserId(), ROLE_BUSINESS);
        String refreshToken = jwtProvider.generateRefreshToken(
                user.getUserId());

        // 7. Refresh Token Redis 저장
        long refreshTtlSeconds = jwtProperties.getRefreshTokenExpiration() / 1000;
        redisRepository.save(
                "refresh:" + user.getUserId(),
                refreshToken,
                refreshTtlSeconds
        );

        // role Redis 저장
        redisRepository.save(
                "role:" + user.getUserId(),
                ROLE_BUSINESS,
                refreshTtlSeconds
        );

        return BusinessLoginResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .businessId(user.getUserId())
                .ownerName(business.getOwnerName())
                .build();
    }

    /* 사업자 로그아웃 */
    @Transactional
    public void logout(String accessToken) {

        // 1. AccessToken에서 userId 추출
        Integer userId = jwtProvider.getUserId(accessToken);

        // 2. AccessToken 블랙리스트 등록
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

    /* 사업자 정보조회 */
    @Transactional(readOnly = true)
    public BusinessProfileResponse getProfile(Integer userId) {

        User user = usersRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        Business business = businessRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        return new BusinessProfileResponse(user, business);
    }

    /* 사업자 정보 수정 */
    @Transactional
    public BusinessUpdateResponse updateProfile(Integer userId, BusinessUpdateRequest request) {

        // 모든 필드가 비어있으면 400 오류
        if(request.isEmpty()) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }

        User user = usersRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        Business business = businessRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        // User 수정
        if (request.getName() != null && !request.getName().isBlank()) {
            user.updateName(request.getName());
        }

        // Business 수정
        business.updateOwnerName(request.getOwnerName());
        business.updateAccount(request.getBankCode(), request.getAccountNo());

        return new BusinessUpdateResponse(user, business);
    }

    /* 사업자 회원 탈퇴 */
    @Transactional
    public void deactivate(Integer userId, String accessToken) {

        User user = usersRepository.findById(userId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        if (user.getUserStatus() == UserStatus.INACTIVE) {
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

        // Refresh oken / Role 삭제
        redisRepository.delete("refresh:" + userId);
        redisRepository.delete("role:" + userId);
    }

}