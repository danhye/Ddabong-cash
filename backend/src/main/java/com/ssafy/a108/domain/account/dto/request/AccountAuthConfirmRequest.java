package com.ssafy.a108.domain.account.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Getter;

@Getter
public class AccountAuthConfirmRequest {

    @NotBlank(message = "계좌번호는 필수입니다.")
    private String accountNo;

    @NotBlank(message = "인증코드는 필수입니다.")
    @Pattern(regexp = "\\d{4}", message = "인증코드는 4자리 숫자여야 합니다.")
    private String authCode;
}