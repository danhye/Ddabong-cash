package com.ssafy.a108.domain.account.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Getter;

@Getter
public class AccountAuthRequest {

    @NotBlank(message = "은행코드는 필수입니다.")
    @Size(min = 3, max = 3, message = "은행코드는 3자리여야 합니다.")
    private String bankCode;

    @NotBlank(message = "계좌번호는 필수입니다.")
    private String accountNo;
}