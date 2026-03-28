package com.ssafy.a108.domain.business.dto.response;

import com.ssafy.a108.domain.business.entity.Business;
import com.ssafy.a108.domain.user.entity.User;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class BusinessProfileResponse {

    private final Integer businessId;
    private final String email;
    private final String name;
    private final String ownerName;
    private final String businessNumber;
    private final String bankCode;
    private final String accountNo;
    private final LocalDateTime createdAt;

    public BusinessProfileResponse(User user, Business business) {
        this.businessId = user.getUserId();
        this.email = user.getEmail();
        this.name = user.getName();
        this.ownerName = business.getOwnerName();
        this.businessNumber = business.getBusinessNumber();
        this.bankCode = business.getBankCode();
        this.accountNo = business.getAccountNo();
        this.createdAt = user.getCreatedAt();
    }
}