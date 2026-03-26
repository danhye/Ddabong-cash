package com.ssafy.a108.domain.blockchain.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class StoreReviewContractListItem {
    private Integer contractId;
    private Integer orderId;
    private String customerNickname;
    private Integer rewardPool;
    private Short likeQuota;
    private Boolean isWritten;
    private LocalDateTime expiredAt;
    private LocalDateTime createdAt;
}
