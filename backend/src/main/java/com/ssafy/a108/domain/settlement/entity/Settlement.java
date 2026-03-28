package com.ssafy.a108.domain.settlement.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.global.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "settlements")
public class Settlement extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "settlements_id")
    private Integer settlementsId;

    @JsonIgnore
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @Column(name = "total_reward_pool", nullable = false)
    private Integer totalRewardPool;

    @Column(name = "reward_paid", nullable = false)
    private Integer rewardPaid;

    @Column(name = "reward_refunded", nullable = false)
    private Integer rewardRefunded;

    @Column(name = "settled_at")
    private LocalDateTime settledAt;

    // Additional fields for store payout tracking
    @Column(name = "bank_code", length = 3)
    private String bankCode;

    @Column(name = "account_no", length = 20)
    private String accountNo;

    @Column(name = "status", length = 20)
    private String status; // REQUESTED, COMPLETED, FAILED

    @Builder
    public Settlement(Order order, Integer totalRewardPool, Integer rewardPaid, Integer rewardRefunded, LocalDateTime settledAt, String bankCode, String accountNo, String status) {
        this.order = order;
        this.totalRewardPool = totalRewardPool;
        this.rewardPaid = rewardPaid;
        this.rewardRefunded = rewardRefunded;
        this.settledAt = settledAt != null ? settledAt : LocalDateTime.now();
        this.bankCode = bankCode;
        this.accountNo = accountNo;
        this.status = status;
    }
}