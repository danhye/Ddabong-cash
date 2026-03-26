package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class DeliverOrderResponse {

    private Integer orderId;
    private String orderStatus;
    private LocalDateTime deliveredAt;
    private Boolean reviewContractAgreed;
    private Integer likeQuota;
    private SettlementInfo settlement;

    @Getter
    @Builder
    public static class SettlementInfo {
        private Integer settlementsId;
        private Integer totalRewardPool;
        private Integer rewardPaid;
        private Integer rewardRefunded;
        private LocalDateTime settledAt;
    }
}
