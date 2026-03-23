package com.ssafy.a108.domain.business.dto.response;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class BusinessLoginResponse {

    private final String accessToken;
    private final String refreshToken;
    private final Integer businessId;
    private final String ownerName;
}