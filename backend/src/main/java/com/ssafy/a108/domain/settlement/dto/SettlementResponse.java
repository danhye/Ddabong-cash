package com.ssafy.a108.domain.settlement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
@AllArgsConstructor
public class SettlementResponse {
    private Integer orderId;
    private String storeName;
    private Integer rewardPool;
    private Integer rewardPaid;
    private Integer rewardRefunded;
    private Short likeQuota;
    private Long usedLikeCount;
    private LocalDateTime settledAt;
}
