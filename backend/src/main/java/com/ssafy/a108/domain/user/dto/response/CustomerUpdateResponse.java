package com.ssafy.a108.domain.user.dto.response;

import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.User;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class CustomerUpdateResponse {

    private final Integer customerId;
    private final String nickname;
    private final LocalDateTime updatedAt;

    public CustomerUpdateResponse(User user, Customer customer) {
        this.customerId = user.getUserId();
        this.nickname = customer.getNickname();
        this.updatedAt = user.getUpdatedAt();
    }
}