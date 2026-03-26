package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;
import java.time.LocalDateTime;

@Getter
@Builder
public class OrderSettlementResponse {
    private Integer settlementsId;
    private Integer orderId;
    private Integer totalRewardPool;
    private Integer rewardPaid;
    private Integer rewardRefunded;
    private LocalDateTime settledAt;
}