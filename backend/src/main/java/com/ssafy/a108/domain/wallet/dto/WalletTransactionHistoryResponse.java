package com.ssafy.a108.domain.wallet.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class WalletTransactionHistoryResponse {
    private Integer balance;
    private List<WalletTransactionResponse> transactions;
    private long totalCount;
    private int page;
    private int size;
}
