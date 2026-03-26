package com.ssafy.a108.domain.wallet.dto;

import com.ssafy.a108.domain.wallet.entity.TxDirection;
import com.ssafy.a108.domain.wallet.entity.WalletTxType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
@AllArgsConstructor
public class WalletTransactionResponse {
    private Integer walletTransactionId;
    private WalletTxType txType;
    private TxDirection txDirection;
    private Integer txAmount;
    private Integer referenceId;
    private LocalDateTime createdAt;
}
