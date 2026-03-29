package com.ssafy.a108.domain.order.dto.response;

import com.ssafy.a108.domain.order.dto.response.OrderResponse.OrderItemInfo;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderDetailResponse {
    private Integer orderId;
    private Integer storeId;
    private String storeName;
    private String storeImage;
    private Integer orderAmount;
    private String orderStatus;
    private Boolean reviewContractAgreed;
    private Integer rewardPool;
    private Integer likeQuota;
    private LocalDateTime deliveredAt;
    private LocalDateTime createdAt;
    private Boolean isReviewed;
    private List<OrderItemInfo> orderItems;
    private LocalDateTime likeExpiredAt;
}