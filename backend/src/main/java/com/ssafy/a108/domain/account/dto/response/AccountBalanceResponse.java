package com.ssafy.a108.domain.account.dto.response;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class AccountBalanceResponse {

    private String bankName;
    private String accountNo;
    private Long balance;
}