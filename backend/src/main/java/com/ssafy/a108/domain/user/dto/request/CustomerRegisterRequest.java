package com.ssafy.a108.domain.user.dto.request;

import jakarta.validation.constraints.*;
import lombok.Getter;

@Getter
public class CustomerRegisterRequest {

    @NotBlank(message = "이메일은 필수입니다.")
    @Email(message = "이메일 형식이 올바르지 않습니다.")
    private String email;

    @NotBlank(message = "비밀번호는 필수입니다.")
    @Size(min = 8, message = "비밀번호는 8자 이상이어야 합니다.")
    private String password;

    @NotBlank(message = "성명은 필수입니다.")
    @Size(max = 50, message = "성명은 50자 이하여야 합니다.")
    private String name;

    @NotBlank(message = "닉네임은 필수입니다.")
    @Size(max = 50, message = "닉네임은 50자 이하여야 합니다.")
    private String nickname;

    @NotBlank(message = "연락처1은 필수입니다.")
    @Pattern(regexp = "\\d{3}", message = "연락처1은 3자리 숫자여야 합니다.")
    private String phone1;

    @NotBlank(message = "연락처2는 필수입니다.")
    @Pattern(regexp = "\\d{4}", message = "연락처2는 4자리 숫자여야 합니다.")
    private String phone2;

    @NotBlank(message = "연락처3은 필수입니다.")
    @Pattern(regexp = "\\d{4}", message = "연락처3은 4자리 숫자여야 합니다.")
    private String phone3;

    @NotBlank(message = "기본주소는 필수입니다.")
    private String defaultAddress;

    private String detailAddress;
}
