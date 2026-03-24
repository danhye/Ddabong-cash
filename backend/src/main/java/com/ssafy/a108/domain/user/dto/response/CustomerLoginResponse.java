package com.ssafy.a108.domain.user.dto.response;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class CustomerLoginResponse {

    private final String accessToken;
    private final String refreshToken;
    private final Integer customerId;
    private final String nickname;
}