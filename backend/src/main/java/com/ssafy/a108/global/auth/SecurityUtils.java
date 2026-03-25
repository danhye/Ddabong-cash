package com.ssafy.a108.global.auth;

import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public class SecurityUtils {

    private SecurityUtils() {}

    public static Integer getCurrentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated()) {
            Integer fromRequest = getUserIdFromRequest();
            if (fromRequest != null) {
                return fromRequest;
            }
            throw new BusinessException(ErrorCode.UNAUTHORIZED);
        }
        Object principal = authentication.getPrincipal();
        if (principal instanceof CustomUserDetails customUserDetails) {
            return customUserDetails.getUserId();
        }
        if (principal instanceof Integer) {
            return (Integer) principal;
        }
        if (principal instanceof String principalString && !principalString.isBlank()) {
            return Integer.parseInt(principalString);
        }
        Integer fromRequest = getUserIdFromRequest();
        if (fromRequest != null) {
            return fromRequest;
        }
        throw new BusinessException(ErrorCode.UNAUTHORIZED);
    }

    private static Integer getUserIdFromRequest() {
        RequestAttributes attrs = RequestContextHolder.getRequestAttributes();
        if (attrs instanceof ServletRequestAttributes servletAttrs) {
            Object userId = servletAttrs.getRequest().getAttribute("userId");
            if (userId instanceof Integer) {
                return (Integer) userId;
            }
            if (userId != null) {
                return Integer.parseInt(String.valueOf(userId));
            }
        }
        return null;
    }
}
