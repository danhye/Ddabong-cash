package com.ssafy.a108.domain.order.service;

import com.ssafy.a108.domain.order.dto.request.CancelOrderRequest;
import com.ssafy.a108.domain.order.dto.response.BusinessOrderDetailResponse;
import com.ssafy.a108.domain.order.dto.response.BusinessOrderListResponse;
import com.ssafy.a108.domain.order.dto.response.CancelOrderResponse;
import com.ssafy.a108.domain.order.dto.response.ConfirmOrderResponse;
import com.ssafy.a108.domain.order.dto.response.DeliverOrderResponse;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderItem;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import com.ssafy.a108.domain.order.repository.OrderItemRepository;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.review.repository.ReviewLikeRepository;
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

import java.time.LocalDateTime;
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
    private final ReviewLikeRepository reviewLikeRepository;
    private final OrderService orderService;

    public BusinessOrderListResponse getBusinessOrders(
            Integer businessId,
            Integer storeId,
            String status,
            int page,
            int size
    ) {
        if (storeId != null) {
            Store store = storeRepository.findByStoreId(storeId)
                    .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

            if (!store.getBusiness().getBusinessId().equals(businessId)) {
                throw new BusinessException(ErrorCode.FORBIDDEN);
            }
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

        // Fetch used counts for the orders on the current page
        List<Object[]> usedCountList = reviewLikeRepository.countByOrderIds(orderIds);
        Map<Integer, Long> usedCountMap = usedCountList.stream()
                .collect(Collectors.toMap(
                        arr -> (Integer) arr[0],
                        arr -> (Long) arr[1]
                ));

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

                    int usedCount = usedCountMap.getOrDefault(order.getOrderId(), 0L).intValue();
                    int remainingQuota = Math.max(0, order.getLikeQuota() - usedCount);

                    return BusinessOrderListResponse.BusinessOrderSummary.builder()
                            .orderId(order.getOrderId())
                            .storeId(order.getStore().getStoreId())
                            .storeName(order.getStore().getStoreName())
                            .customerId(order.getCustomer().getCustomerId())
                            .customerNickname(order.getCustomer().getNickname())
                            .orderAmount(order.getOrderAmount())
                            .orderStatus(order.getOrderStatus().name())
                            .reviewContractAgreed(order.getReviewContractAgreed())
                            .likeQuota(remainingQuota)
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
                .likeQuota(Math.max(0, (int) order.getLikeQuota() - (int) reviewLikeRepository.countByOrder_OrderId(orderId)))
                .rewardPool(order.getRewardPool())
                .orderItems(itemInfos)
                .createdAt(order.getCreatedAt())
                .deliveredAt(order.getDeliveredAt())
                .build();
    }

    @Transactional
    public ConfirmOrderResponse confirmOrder(Integer businessId, Integer orderId) {
        Order order = orderRepository.findByOrderIdWithDetails(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        if (!order.getStore().getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        if (order.getOrderStatus() != OrderStatus.CREATED) {
            throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION,
                    "주문 확정할 수 없는 상태입니다. 현재 상태: " + order.getOrderStatus().name());
        }

        order.confirm();

        return ConfirmOrderResponse.builder()
                .orderId(order.getOrderId())
                .orderStatus(order.getOrderStatus().name())
                .updatedAt(LocalDateTime.now())
                .build();
    }

    @Transactional
    public DeliverOrderResponse deliverOrder(Integer businessId, Integer orderId) {
        Order order = orderRepository.findByOrderIdWithDetails(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        // 본인 가게의 주문인지 검증
        if (!order.getStore().getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        // CONFIRMED 상태인지 검증 (주문 확정 후에만 배달 완료 가능)
        if (order.getOrderStatus() != OrderStatus.CONFIRMED) {
            throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION,
                    "배달 완료 처리할 수 없는 주문 상태입니다. 주문 확정(CONFIRMED) 후에만 가능합니다. 현재 상태: " + order.getOrderStatus().name());
        }

        // Unify delivery logic using OrderService (to handle rewards, review contract, etc.)
        com.ssafy.a108.domain.order.dto.request.UpdateOrderStatusRequest statusRequest = 
                new com.ssafy.a108.domain.order.dto.request.UpdateOrderStatusRequest("DELIVERED");
        orderService.updateOrderStatus(orderId, statusRequest);

        // Fetch updated order and settlement for response
        Order updatedOrder = orderRepository.findByOrderId(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));
        
        Settlement settlement = settlementRepository.findByOrder_OrderId(orderId)
                .orElse(null);

        DeliverOrderResponse.DeliverOrderResponseBuilder builder = DeliverOrderResponse.builder()
                .orderId(updatedOrder.getOrderId())
                .orderStatus(updatedOrder.getOrderStatus().name())
                .deliveredAt(updatedOrder.getDeliveredAt())
                .reviewContractAgreed(updatedOrder.getReviewContractAgreed())
                .likeQuota(Math.max(0, (int) updatedOrder.getLikeQuota() - (int) reviewLikeRepository.countByOrder_OrderId(orderId)));

        if (settlement != null) {
            builder.settlement(DeliverOrderResponse.SettlementInfo.builder()
                    .settlementsId(settlement.getSettlementsId())
                    .totalRewardPool(settlement.getTotalRewardPool())
                    .rewardPaid(settlement.getRewardPaid())
                    .rewardRefunded(settlement.getRewardRefunded())
                    .settledAt(settlement.getSettledAt())
                    .build());
        }

        return builder.build();
    }

    @Transactional
    public CancelOrderResponse cancelOrder(Integer businessId, Integer orderId, CancelOrderRequest request) {
        Order order = orderRepository.findByOrderIdWithDetails(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        // 본인 가게의 주문인지 검증
        if (!order.getStore().getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        // CREATED 또는 CONFIRMED 상태인지 검증
        if (order.getOrderStatus() != OrderStatus.CREATED && order.getOrderStatus() != OrderStatus.CONFIRMED) {
            throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION,
                    "취소할 수 없는 주문 상태입니다. 현재 상태: " + order.getOrderStatus().name());
        }

        // 주문 상태 변경: CREATED/CONFIRMED → CANCELLED
        order.cancel();
        // @LastModifiedDate는 flush 시점에 갱신되므로 현재 시각으로 응답
        LocalDateTime cancelledAt = LocalDateTime.now();

        return CancelOrderResponse.builder()
                .orderId(order.getOrderId())
                .orderStatus(order.getOrderStatus().name())
                .updatedAt(cancelledAt)
                .build();
    }
}
