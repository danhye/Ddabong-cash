package com.ssafy.a108.global.auth;

import com.ssafy.a108.global.common.dto.request.ReissueRequest;
import com.ssafy.a108.global.common.dto.response.ReissueResponse;
import com.ssafy.a108.global.common.response.ApiResponse;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisRepository;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final JwtProvider jwtProvider;
    private final RedisRepository redisRepository;

    // Access Token 재발급
    @PostMapping("/reissue")
    public ResponseEntity<ApiResponse<ReissueResponse>> reissue(
            @Valid @RequestBody ReissueRequest request) {

        String refreshToken = request.getRefreshToken();

        // 1. Refresh Token 유효성 검증
        jwtProvider.validateToken(refreshToken);

        // 2. userId 추출
        Integer userId = jwtProvider.getUserId(refreshToken);

        // 3. Redis에서 저장된 Refresh Token 조회
        String savedRefreshToken = redisRepository.get("refresh:" + userId);

        // 4. 저장된 토큰과 요청 토큰 일치 여부 확인
        if (savedRefreshToken == null || !savedRefreshToken.equals(refreshToken)) {
            throw new BusinessException(ErrorCode.INVALID_TOKEN);
        }

        // 5. role 추출 후 새 Access Token 발급
        String role = jwtProvider.getRole(refreshToken);

        // Refresh Token에는 role이 없으므로 Redis에서 role 조회
        String savedRole = redisRepository.get("role:" + userId);
        if (savedRole == null) {
            throw new BusinessException(ErrorCode.INVALID_TOKEN);
        }

        String newAccessToken = jwtProvider.generateAccessToken(userId, savedRole);

        return ResponseEntity.ok(
                ApiResponse.success("Access Token이 재발급되었습니다.",
                        ReissueResponse.builder()
                                .accessToken(newAccessToken)
                                .build()
                )
        );
    }
}