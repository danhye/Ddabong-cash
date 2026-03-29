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

    // Paths that do not require JWT
    private static final List<String> WHITE_LIST = List.of(
            "/api/customers/auth/**",
            "/api/businesses/auth/**",
            "/api/auth/reissue",
            "/api/ai/stores/*/report/customer",
            "/api/admin/**" // 패턴 수정: 플랫폼 계좌 내역 확인용
    );

    private final AntPathMatcher pathMatcher = new AntPathMatcher();

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain)
            throws ServletException, IOException {

        // Allow OPTIONS requests for CORS preflight
        if ("OPTIONS".equalsIgnoreCase(request.getMethod())) {
            filterChain.doFilter(request, response);
            return;
        }

        String requestUri = request.getRequestURI();

        // 화이트리스트 경로는 토큰 여부와 상관없이 무조건 통과
        if (isWhiteListed(requestUri)) {
            filterChain.doFilter(request, response);
            return;
        }

        // Authorization header check
        String token = extractToken(request);
        
        if (token == null) {
            // 토큰이 없는데 화이트리스트도 아니면 인증 실패
            sendErrorResponse(response, ErrorCode.UNAUTHORIZED);
            return;
        }

        try {
            // Validate token
            jwtProvider.validateToken(token);

            // Check blacklist (logout)
            if (redisRepository.exists("blacklist:" + token)) {
                if (isWhiteListed(requestUri)) {  // isWhiteListed → isWhiteListed(requestUri)
                    filterChain.doFilter(request, response);
                    return;
                }
                sendErrorResponse(response, ErrorCode.INVALID_TOKEN);
                return;
            }

            // Bind user info to request
            Integer userId = jwtProvider.getUserId(token);
            String role = jwtProvider.getRole(token);
            request.setAttribute("userId", userId);
            request.setAttribute("role", role);

            filterChain.doFilter(request, response);

        } catch (BusinessException e) {
            if (isWhiteListed(requestUri)) {  // isWhiteListed → isWhiteListed(requestUri)
                log.debug("Ignoring invalid/expired token for whitelisted URI: {}", requestUri);
                filterChain.doFilter(request, response);
                return;
            }
            sendErrorResponse(response, e.getErrorCode());
        }
    }

    // Bearer token extraction
    private String extractToken(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if (header != null && header.startsWith("Bearer ")) {
            return header.substring(7);
        }
        return null;
    }

    // Whitelist match
    private boolean isWhiteListed(String uri) {
        for (String pattern : WHITE_LIST) {
            if (pathMatcher.match(pattern, uri)) {
                return true;
            }
        }
        return false;
    }

    // Write error response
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
