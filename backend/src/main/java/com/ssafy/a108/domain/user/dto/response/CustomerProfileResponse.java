package com.ssafy.a108.domain.user.dto.response;

import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.User;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class CustomerProfileResponse {

    private final Integer customerId;
    private final String email;
    private final String name;
    private final String nickname;
    private final String phone;
    private final String defaultAddress;
    private final String detailAddress;
    private final LocalDateTime createdAt;

    public CustomerProfileResponse(User user, Customer customer) {
        this.customerId = user.getUserId();
        this.email = user.getEmail();
        this.name = user.getName();
        this.nickname = customer.getNickname();
        this.phone = customer.getPhone1() + "-"
                + customer.getPhone2() + "-"
                + customer.getPhone3();
        this.defaultAddress = customer.getDefaultAddress();
        this.detailAddress = customer.getDetailAddress();
        this.createdAt = user.getCreatedAt();
    }
}