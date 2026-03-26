package com.ssafy.a108.domain.blockchain.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ReviewContractResponse {
    private Integer contractId;
    private Integer orderId;
    private Integer customerId;
    private Integer storeId;
    private Integer rewardPool;
    private Short likeQuota;
    private LocalDateTime expiredAt;
    private String blockchainTxHash;
    private LocalDateTime createdAt;
}
