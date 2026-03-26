package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class BusinessOrderListResponse {
    private List<BusinessOrderSummary> orders;
    private long totalCount;
    private int page;
    private int size;

    @Getter
    @Builder
    public static class BusinessOrderSummary {
        private Integer orderId;
        private Integer storeId;
        private String storeName;
        private Integer customerId;
        private String customerNickname;
        private Integer orderAmount;
        private String orderStatus;
        private Boolean reviewContractAgreed;
        private Integer likeQuota;
        private Integer rewardPool;
        private List<BusinessOrderItemInfo> orderItems;
        private LocalDateTime createdAt;
    }

    @Getter
    @Builder
    public static class BusinessOrderItemInfo {
        private Integer orderItemId;
        private Integer menuId;
        private String menuName;
        private Integer price;
        private Short quantity;
    }
}
