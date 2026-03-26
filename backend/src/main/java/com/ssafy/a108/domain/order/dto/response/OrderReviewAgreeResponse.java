package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class OrderReviewAgreeResponse {
    private Integer orderId;
    private Boolean reviewContractAgreed;
    private Integer rewardPool;
    private Integer likeQuota;
    private LocalDateTime updatedAt;
}
