package com.ssafy.a108.domain.order.service;

import com.ssafy.a108.domain.order.dto.response.BusinessOrderListResponse;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderItem;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import com.ssafy.a108.domain.order.repository.OrderItemRepository;
import com.ssafy.a108.domain.order.repository.OrderRepository;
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

    public BusinessOrderListResponse getBusinessOrders(Integer businessId, Integer storeId,
                                                       String status, int page, int size) {
        // 가게 존재 여부 및 본인 가게인지 검증
        Store store = storeRepository.findByStoreId(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));
        if (!store.getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        // status 문자열을 enum으로 변환 (null이면 전체 조회)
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

        // 조회된 주문들의 orderItem을 한 번의 쿼리로 일괄 조회
        List<Integer> orderIds = orderPage.getContent().stream()
                .map(Order::getOrderId)
                .collect(Collectors.toList());

        Map<Integer, List<OrderItem>> itemsByOrderId = orderItemRepository
                .findByOrder_OrderIdIn(orderIds)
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
}
