package com.ssafy.a108.domain.wallet.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class WalletOnchainBalanceResponse {
    private String walletAddress;
    private String tokenAddress;
    private Integer decimals;
    private String rawBalance;
    private String balance;
}
