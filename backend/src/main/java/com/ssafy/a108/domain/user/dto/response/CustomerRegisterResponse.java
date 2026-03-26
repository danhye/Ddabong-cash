package com.ssafy.a108.domain.user.dto.response;

import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class CustomerRegisterResponse {

    private final Integer customerId;
    private final String email;
    private final String nickname;
    private final String walletAddress;
    private final LocalDateTime createdAt;

    public CustomerRegisterResponse(User users, Customer customer, Wallet wallet) {
        this.customerId = users.getUserId();
        this.email = users.getEmail();
        this.nickname = customer.getNickname();
        this.walletAddress = wallet.getWalletAddress();
        this.createdAt = users.getCreatedAt();
    }
}
