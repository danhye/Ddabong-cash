package com.ssafy.a108.domain.wallet.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class WalletBalanceResponse {
    private Integer walletId;
    private String walletAddress;
    private Integer balance;
    private LocalDateTime updatedAt;
}
