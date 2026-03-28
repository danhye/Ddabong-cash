package com.ssafy.a108.domain.reward.dto;

import com.ssafy.a108.domain.reward.entity.RewardType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
@AllArgsConstructor
public class RewardTransactionResponse {
    private Integer rewardTransactionId;
    private RewardType rewardType;
    private Integer rewardAmount;
    private String storeName;
    private Integer reviewId;
    private Integer orderId;
    private LocalDateTime createdAt;
}
