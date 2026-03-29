package com.ssafy.a108.domain.order.dto.response;

import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderItem;
import com.ssafy.a108.domain.store.entity.Menu;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Getter
@NoArgsConstructor
@Builder
@AllArgsConstructor
public class OrderResponse {

    private Integer orderId;
    private Integer storeId;
    private String storeName;
    private Integer orderAmount;
    private Short likeQuota;
    private Integer rewardPool;
    private Boolean reviewContractAgreed;
    private String orderStatus;
    private List<OrderItemInfo> orderItems;
    private LocalDateTime createdAt;

    public static OrderResponse of(Order order, List<OrderItem> items) {
        return OrderResponse.builder()
                .orderId(order.getOrderId())
                .storeId(order.getStore().getStoreId())
                .storeName(order.getStore().getStoreName())
                .orderAmount(order.getOrderAmount())
                .likeQuota(order.getLikeQuota())
                .rewardPool(order.getRewardPool())
                .reviewContractAgreed(order.getReviewContractAgreed())
                .orderStatus(order.getOrderStatus().name())
                .createdAt(order.getCreatedAt())
                .orderItems(items.stream().map(OrderItemInfo::of).collect(Collectors.toList()))
                .build();
    }

    @Getter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class OrderItemInfo {
        private Integer menuId;
        private String menuName;
        private String menuImage;
        private Integer price;
        private Short quantity;

        public static OrderItemInfo of(OrderItem item) {
            Menu menu = item.getMenu();
            return OrderItemInfo.builder()
                    .menuId(menu.getMenuId())
                    .menuName(menu.getMenuName())
                    .menuImage(menu.getMenuImage())
                    .price(menu.getPrice())
                    .quantity(item.getQuantity())
                    .build();
        }
    }
}