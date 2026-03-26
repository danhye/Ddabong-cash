package com.ssafy.a108.domain.blockchain.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ReviewContractDetailResponse {
    private Integer contractId;
    private Integer orderId;
    private Integer storeId;
    private String storeName;
    private Integer rewardPool;
    private Short likeQuota;
    private String reviewStatus;
    private Boolean isWritten;
    private LocalDateTime expiredAt;
    private LocalDateTime createdAt;
}
