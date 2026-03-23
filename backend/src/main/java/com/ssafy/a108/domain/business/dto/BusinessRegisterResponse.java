package com.ssafy.a108.domain.business.dto.response;

import com.ssafy.a108.domain.business.entity.Business;
import com.ssafy.a108.domain.user.entity.Users;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class BusinessRegisterResponse {

    private final Integer businessId;
    private final String email;
    private final String ownerName;
    private final LocalDateTime createdAt;

    public BusinessRegisterResponse(Users users, Business business) {
        this.businessId = users.getUserId();
        this.email = users.getEmail();
        this.ownerName = business.getOwnerName();
        this.createdAt = users.getCreatedAt();
    }
}