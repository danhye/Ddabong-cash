package com.ssafy.a108.domain.order.service;

import com.ssafy.a108.domain.order.dto.response.BusinessOrderDetailResponse;
import com.ssafy.a108.domain.order.dto.response.BusinessOrderListResponse;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderItem;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import com.ssafy.a108.domain.order.repository.OrderItemRepository;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.settlement.entity.Settlement;
import com.ssafy.a108.domain.settlement.repository.SettlementRepository;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class BusinessOrderService {

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final StoreRepository storeRepository;
    private final SettlementRepository settlementRepository;

    public BusinessOrderListResponse getBusinessOrders(
            Integer businessId,
            Integer storeId,
            String status,
            int page,
            int size
    ) {
        Store store = storeRepository.findByStoreId(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!store.getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        OrderStatus orderStatus = null;
        if (status != null) {
            try {
                orderStatus = OrderStatus.valueOf(status);
            } catch (IllegalArgumentException e) {
                throw new BusinessException(ErrorCode.INVALID_REQUEST);
            }
        }

        PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<Order> orderPage = orderRepository.findByBusinessId(businessId, storeId, orderStatus, pageRequest);

        List<Integer> orderIds = orderPage.getContent().stream()
                .map(Order::getOrderId)
                .collect(Collectors.toList());

        Map<Integer, List<OrderItem>> itemsByOrderId = orderItemRepository.findByOrder_OrderIdIn(orderIds)
                .stream()
                .collect(Collectors.groupingBy(item -> item.getOrder().getOrderId()));

        List<BusinessOrderListResponse.BusinessOrderSummary> orders = orderPage.getContent().stream()
                .map(order -> {
                    List<BusinessOrderListResponse.BusinessOrderItemInfo> itemInfos =
                            itemsByOrderId.getOrDefault(order.getOrderId(), List.of())
                                    .stream()
                                    .map(item -> BusinessOrderListResponse.BusinessOrderItemInfo.builder()
                                            .orderItemId(item.getOrderItemId())
                                            .menuId(item.getMenu().getMenuId())
                                            .menuName(item.getMenu().getMenuName())
                                            .price(item.getMenu().getPrice())
                                            .quantity(item.getQuantity())
                                            .build())
                                    .collect(Collectors.toList());

                    return BusinessOrderListResponse.BusinessOrderSummary.builder()
                            .orderId(order.getOrderId())
                            .storeId(order.getStore().getStoreId())
                            .storeName(order.getStore().getStoreName())
                            .customerId(order.getCustomer().getCustomerId())
                            .customerNickname(order.getCustomer().getNickname())
                            .orderAmount(order.getOrderAmount())
                            .orderStatus(order.getOrderStatus().name())
                            .reviewContractAgreed(order.getReviewContractAgreed())
                            .likeQuota((int) order.getLikeQuota())
                            .rewardPool(order.getRewardPool())
                            .orderItems(itemInfos)
                            .createdAt(order.getCreatedAt())
                            .build();
                })
                .collect(Collectors.toList());

        return BusinessOrderListResponse.builder()
                .orders(orders)
                .totalCount(orderPage.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }

    public BusinessOrderDetailResponse getOrderDetail(Integer businessId, Integer orderId) {
        Order order = orderRepository.findByOrderIdWithDetails(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        if (!order.getStore().getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        List<BusinessOrderDetailResponse.OrderItemInfo> itemInfos = orderItemRepository.findByOrder_OrderId(orderId)
                .stream()
                .map(item -> BusinessOrderDetailResponse.OrderItemInfo.builder()
                        .orderItemId(item.getOrderItemId())
                        .menuId(item.getMenu().getMenuId())
                        .menuName(item.getMenu().getMenuName())
                        .price(item.getMenu().getPrice())
                        .quantity(item.getQuantity())
                        .build())
                .collect(Collectors.toList());

        int storeRewardAmount = settlementRepository.findByOrder_OrderId(orderId)
                .map(Settlement::getTotalRewardPool)
                .orElse(0);

        String customerPhone = order.getCustomer().getPhone1()
                + order.getCustomer().getPhone2()
                + order.getCustomer().getPhone3();

        return BusinessOrderDetailResponse.builder()
                .orderId(order.getOrderId())
                .storeId(order.getStore().getStoreId())
                .storeName(order.getStore().getStoreName())
                .storeRewardAmount(storeRewardAmount)
                .customerId(order.getCustomer().getCustomerId())
                .customerNickname(order.getCustomer().getNickname())
                .customerPhone(customerPhone)
                .deliveryAddress(order.getCustomer().getDefaultAddress())
                .deliveryDetailAddress(order.getCustomer().getDetailAddress())
                .orderAmount(order.getOrderAmount())
                .orderStatus(order.getOrderStatus().name())
                .reviewContractAgreed(order.getReviewContractAgreed())
                .likeQuota((int) order.getLikeQuota())
                .rewardPool(order.getRewardPool())
                .orderItems(itemInfos)
                .createdAt(order.getCreatedAt())
                .deliveredAt(order.getDeliveredAt())
                .build();
    }
}
