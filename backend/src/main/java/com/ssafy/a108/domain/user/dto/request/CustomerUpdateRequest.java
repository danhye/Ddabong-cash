package com.ssafy.a108.domain.user.dto.request;

import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Getter;

@Getter
public class CustomerUpdateRequest {

    @Size(max = 50, message = "닉네임은 50자 이하여야 합니다.")
    private String nickname;

    @Pattern(regexp = "\\d{3}", message = "연락처1은 3자리 숫자여야 합니다.")
    private String phone1;

    @Pattern(regexp = "\\d{4}", message = "연락처2는 4자리 숫자여야 합니다.")
    private String phone2;

    @Pattern(regexp = "\\d{4}", message = "연락처3은 4자리 숫자여야 합니다.")
    private String phone3;

    private String defaultAddress;

    private String detailAddress;

    // 모든 필드가 비어있는지 확인
    public boolean isEmpty() {
        return (nickname == null || nickname.isBlank())
                && (phone1 == null || phone1.isBlank())
                && (phone2 == null || phone2.isBlank())
                && (phone3 == null || phone3.isBlank())
                && (defaultAddress == null || defaultAddress.isBlank())
                && (detailAddress == null || detailAddress.isBlank());
    }
}