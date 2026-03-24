package com.ssafy.a108.domain.settlement.entity;

import com.ssafy.a108.domain.order.entity.Order;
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
public class Settlement {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "settlements_id")
    private Integer settlementsId;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false, unique = true)
    private Order order;

    @Column(name = "total_reward_pool", nullable = false)
    private Integer totalRewardPool;

    @Column(name = "reward_paid", nullable = false)
    private Integer rewardPaid;

    @Column(name = "reward_refunded", nullable = false)
    private Integer rewardRefunded;

    @Column(name = "settled_at", nullable = false, updatable = false)
    private LocalDateTime settledAt;

    @Builder
    public Settlement(Order order, Integer totalRewardPool,
                      Integer rewardPaid, Integer rewardRefunded) {
        this.order = order;
        this.totalRewardPool = totalRewardPool;
        this.rewardPaid = rewardPaid;
        this.rewardRefunded = rewardRefunded;
        this.settledAt = LocalDateTime.now();
    }
}