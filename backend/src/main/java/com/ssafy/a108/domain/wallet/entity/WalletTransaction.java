package com.ssafy.a108.domain.wallet.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "wallet_transactions")
public class WalletTransaction {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "wallet_transaction_id")
    private Integer walletTransactionId;

    @Column(name = "tx_type", nullable = false, length = 30)
    @Enumerated(EnumType.STRING)
    private WalletTxType walletTxType;

    @Column(name = "tx_direction", nullable = false, length = 10)
    @Enumerated(EnumType.STRING)
    private TxDirection txDirection;

    @Column(name = "tx_amount", nullable = false)
    private Integer txAmount;

    @Column(name = "reference_id", nullable = false)
    private Integer referenceId;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "wallet_id", nullable = false)
    private Wallet wallet;

    @Builder
    public WalletTransaction(WalletTxType walletTxType, TxDirection txDirection,
                             Integer txAmount, Integer referenceId, Wallet wallet) {
        this.walletTxType = walletTxType;
        this.txDirection = txDirection;
        this.txAmount = txAmount;
        this.referenceId = referenceId;
        this.wallet = wallet;
        this.createdAt = LocalDateTime.now();
    }
}