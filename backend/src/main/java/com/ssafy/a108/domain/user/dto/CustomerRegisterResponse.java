package com.ssafy.a108.domain.user.dto;

import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.Users;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class CustomerRegisterResponse {

    private final Integer customerId;
    private final String email;
    private final String nickname;
    private final LocalDateTime createdAt;

    public CustomerRegisterResponse(Users users, Customer customer) {
        this.customerId = users.getUserId();
        this.email = users.getEmail();
        this.nickname = customer.getNickname();
        this.createdAt = users.getCreatedAt();
    }
}