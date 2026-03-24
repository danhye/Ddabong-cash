package com.ssafy.a108.domain.exchange.entity;

import com.ssafy.a108.domain.account.entity.Account;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "exchanges")
public class Exchange {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "exchange_id")
    private Integer exchangeId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "wallet_id", nullable = false)
    private Wallet wallet;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "account_id", nullable = false)
    private Account account;

    @Column(name = "exchange_amount", nullable = false)
    private Integer exchangeAmount;

    @Column(name = "exchange_status", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private ExchangeStatus exchangeStatus;

    @Column(name = "requested_at", nullable = false, updatable = false)
    private LocalDateTime requestedAt;

    @Column(name = "processed_at")
    private LocalDateTime processedAt;

    @Column(name = "fail_reason", length = 255)
    private String failReason;

    @Builder
    public Exchange(Wallet wallet, Account account, Integer exchangeAmount) {
        this.wallet = wallet;
        this.account = account;
        this.exchangeAmount = exchangeAmount;
        this.exchangeStatus = ExchangeStatus.REQUESTED;
        this.requestedAt = LocalDateTime.now();
    }

    // 환전 완료 처리
    public void complete() {
        this.exchangeStatus = ExchangeStatus.COMPLETED;
        this.processedAt = LocalDateTime.now();
    }

    // 환전 실패 처리
    public void fail(String reason) {
        this.exchangeStatus = ExchangeStatus.FAILED;
        this.processedAt = LocalDateTime.now();
        this.failReason = reason;
    }
}