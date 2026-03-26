package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class OrderStatusResponse {
    private Integer orderId;
    private String orderStatus;
    private LocalDateTime deliveredAt;
    private Boolean reviewContractAgreed;
    private Integer rewardPool;
    private Integer likeQuota;
}