package com.ssafy.a108.global.auth;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.ssafy.a108.global.common.response.ApiResponse;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisRepository;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.MediaType;
import org.springframework.util.AntPathMatcher;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

@Slf4j
@RequiredArgsConstructor
public class JwtFilter extends OncePerRequestFilter {

    private final JwtProvider jwtProvider;
    private final RedisRepository redisRepository;
    private final ObjectMapper objectMapper;

    // 인증 불필요 경로
    private static final List<String> WHITE_LIST = List.of(
            "/api/customers/auth/signup",
            "/api/customers/auth/login",
            "/api/businesses/auth/signup",
            "/api/businesses/auth/login",
            "/api/auth/reissue",
            "/api/internal/report-batch/run",
            "/api/internal/report-batch/run/*",
            "/api/ai/consumer/analysis/*",
            "/api/stores",
            "/api/stores/*",
            "/api/stores/*/menus",
            "/api/ai/stores/*/report/customer"
    );

    private final AntPathMatcher pathMatcher = new AntPathMatcher();

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain)
            throws ServletException, IOException {

        String requestUri = request.getRequestURI();

        // 화이트리스트 경로는 통과
        if (isWhiteListed(requestUri)) {
            filterChain.doFilter(request, response);
            return;
        }

        // Authorization 헤더에서 토큰 추출
        String token = extractToken(request);
        if (token == null) {
            sendErrorResponse(response, ErrorCode.UNAUTHORIZED);
            return;
        }

        try {
            // 토큰 유효성 검증
            jwtProvider.validateToken(token);

            // 블랙리스트 확인 (로그아웃된 토큰)
            if (redisRepository.exists("blacklist:" + token)) {
                sendErrorResponse(response, ErrorCode.INVALID_TOKEN);
                return;
            }

            // 요청에 userId, role 저장
            Integer userId = jwtProvider.getUserId(token);
            String role = jwtProvider.getRole(token);
            request.setAttribute("userId", userId);
            request.setAttribute("role", role);

            filterChain.doFilter(request, response);

        } catch (BusinessException e) {
            sendErrorResponse(response, e.getErrorCode());
        }
    }

    // Bearer 토큰 추출
    private String extractToken(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            return header.substring(7);
        }
        return null;
    }

    // 화이트리스트 확인
    private boolean isWhiteListed(String uri) {
        return WHITE_LIST.stream()
                .anyMatch(pattern -> pathMatcher.match(pattern, uri));
    }

    // 에러 응답 전송
    private void sendErrorResponse(HttpServletResponse response,
                                   ErrorCode errorCode) throws IOException {
        response.setStatus(errorCode.getHttpStatus().value());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(
                objectMapper.writeValueAsString(
                        ApiResponse.fail(errorCode.getCode(), errorCode.getMessage())
                )
        );
    }
}
