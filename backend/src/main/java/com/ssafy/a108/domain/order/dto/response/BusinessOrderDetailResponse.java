package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class BusinessOrderDetailResponse {

    private Integer orderId;
    private Integer storeId;
    private String storeName;
    private Integer storeRewardAmount;
    private Integer customerId;
    private String customerNickname;
    private String customerPhone;
    private String deliveryAddress;
    private String deliveryDetailAddress;
    private Integer orderAmount;
    private String orderStatus;
    private Boolean reviewContractAgreed;
    private Integer likeQuota;
    private Integer rewardPool;
    private List<OrderItemInfo> orderItems;
    private LocalDateTime createdAt;
    private LocalDateTime deliveredAt;

    @Getter
    @Builder
    public static class OrderItemInfo {
        private Integer orderItemId;
        private Integer menuId;
        private String menuName;
        private Integer price;
        private Short quantity;
    }
}
