package com.ssafy.a108.global.auth;

import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

public class SecurityUtils {

    private SecurityUtils() {}

    public static Integer getCurrentUserId() {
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
