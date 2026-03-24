package com.ssafy.a108.domain.business.dto.response;

import com.ssafy.a108.domain.business.entity.Business;
import com.ssafy.a108.domain.user.entity.User;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class BusinessUpdateResponse {

    private final Integer businessId;
    private final String ownerName;
    private final LocalDateTime updatedAt;

    public BusinessUpdateResponse(User user, Business business) {
        this.businessId = user.getUserId();
        this.ownerName = business.getOwnerName();
        this.updatedAt = user.getUpdatedAt();
    }
}