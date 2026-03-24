package com.ssafy.a108.domain.business.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Getter;

@Getter
public class BusinessRegisterRequest {

    @NotBlank(message = "이메일은 필수입니다.")
    @Email(message = "이메일 형식이 올바르지 않습니다.")
    private String email;

    @NotBlank(message = "비밀번호는 필수입니다.")
    @Size(min = 8, message = "비밀번호는 8자 이상이어야 합니다.")
    private String password;

    @NotBlank(message = "성명은 필수입니다.")
    @Size(max = 50, message = "성명은 50자 이하여야 합니다.")
    private String name;

    @NotBlank(message = "사업자등록번호는 필수입니다.")
    @Size(min = 12, max = 12, message = "사업자등록번호는 12자리여야 합니다.")
    private String businessNumber;

    @NotBlank(message = "대표자명은 필수입니다.")
    @Size(max = 100, message = "대표자명은 100자 이하여야 합니다.")
    private String ownerName;
}