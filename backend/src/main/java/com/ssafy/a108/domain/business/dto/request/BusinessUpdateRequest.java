package com.ssafy.a108.domain.business.dto.request;

import jakarta.validation.constraints.Size;
import lombok.Getter;

@Getter
public class BusinessUpdateRequest {

    @Size(max = 50, message = "성명은 50자 이하여야 합니다.")
    private String name;

    @Size(max = 100, message = "대표자명은 100자 이하여야 합니다.")
    private String ownerName;

    @Size(max = 3, message = "은행 코드는 3자여야 합니다.")
    private String bankCode;

    @Size(max = 20, message = "계좌 번호는 20자 이하여야 합니다.")
    private String accountNo;

    // 모든 필드가 비어있는지 확인
    public boolean isEmpty() {
        return (name == null || name.isBlank())
                && (ownerName == null || ownerName.isBlank())
                && (bankCode == null || bankCode.isBlank())
                && (accountNo == null || accountNo.isBlank());
    }
}