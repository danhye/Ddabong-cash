package com.ssafy.a108.domain.reward.entity;

import com.ssafy.a108.domain.review.entity.Review;
import com.ssafy.a108.domain.review.entity.ReviewLike;
import com.ssafy.a108.domain.user.entity.Customer;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "reward_transactions")
public class RewardTransaction {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "reward_transaction_id")
    private Integer rewardTransactionId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "review_like_id", nullable = false)
    private ReviewLike reviewLike;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id", nullable = false)
    private Customer customer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "review_id", nullable = false)
    private Review review;

    @Column(name = "reward_type", nullable = false, length = 30)
    @Enumerated(EnumType.STRING)
    private RewardType rewardType;

    @Column(name = "reward_amount", nullable = false)
    private Integer rewardAmount;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public RewardTransaction(ReviewLike reviewLike, Customer customer,
                             Review review, RewardType rewardType, Integer rewardAmount) {
        this.reviewLike = reviewLike;
        this.customer = customer;
        this.review = review;
        this.rewardType = rewardType;
        this.rewardAmount = rewardAmount;
        this.createdAt = LocalDateTime.now();
    }
}