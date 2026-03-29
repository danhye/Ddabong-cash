package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;
import com.fasterxml.jackson.annotation.JsonProperty;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class OrderListResponse {
    private List<OrderSummaryInfo> orders;
    private long totalCount;
    private Integer totalLikes;
    private int page;
    private int size;

    @Getter
    @Builder
    public static class OrderSummaryInfo {
        private Integer orderId;
        @JsonProperty("storeId")
        private Integer storeId;
        private String storeName;
        private String storeImage;
        private Integer orderAmount;
        private String orderStatus;
        private Boolean reviewContractAgreed;
        private Integer rewardPool;
        private Integer likeQuota;
        private LocalDateTime createdAt;
        private LocalDateTime deliveredAt;
        private Boolean isReviewed;
    }
}