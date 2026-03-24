package com.ssafy.a108.domain.user.dto.response;

import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.User;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class CustomerRegisterResponse {

    private final Integer customerId;
    private final String email;
    private final String nickname;
    private final LocalDateTime createdAt;

    public CustomerRegisterResponse(User user, Customer customer) {
        this.customerId = user.getUserId();
        this.email = user.getEmail();
        this.nickname = customer.getNickname();
        this.createdAt = user.getCreatedAt();
    }
}