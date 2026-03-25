package com.ssafy.a108.domain.order.dto;

import com.ssafy.a108.domain.order.dto.OrderResponse.OrderItemInfo;
import lombok.Builder;
import lombok.Getter;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class OrderDetailResponse {
    private Integer orderId;
    private Integer storeId;
    private String storeName;
    private Integer orderAmount;
    private String orderStatus;
    private Boolean reviewContractAgreed;
    private Integer rewardPool;
    private Integer likeQuota;
    private LocalDateTime deliveredAt;
    private LocalDateTime createdAt;
    private List<OrderItemInfo> orderItems;
}
