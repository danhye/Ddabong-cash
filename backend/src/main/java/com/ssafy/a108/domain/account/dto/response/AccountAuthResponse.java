package com.ssafy.a108.domain.account.dto.response;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class AccountAuthResponse {

    private final String accountNo;
    private final String authCode;  // 시연용
}