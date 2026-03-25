package com.ssafy.a108.domain.order.service;

import com.ssafy.a108.domain.order.dto.*;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderItem;
import com.ssafy.a108.domain.settlement.entity.Settlement;
import com.ssafy.a108.domain.order.repository.OrderItemRepository;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.domain.settlement.repository.SettlementRepository;
import com.ssafy.a108.domain.store.entity.Menu;
import com.ssafy.a108.domain.store.entity.MenuStatus;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreOperate;
import com.ssafy.a108.domain.store.repository.MenuRepository;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.repository.CustomerRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class OrderService {

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final StoreRepository storeRepository;
    private final MenuRepository menuRepository;
    private final CustomerRepository customerRepository;
    private final ReviewRepository reviewRepository;
    private final SettlementRepository settlementRepository;

    @Transactional
    public OrderResponse createOrder(Integer customerId, CreateOrderRequest request) {
        Customer customer = customerRepository.findById(customerId)
                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

        Store store = storeRepository.findById(request.getStoreId())
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (store.getStoreOperate() != StoreOperate.ACTIVE) {
            throw new BusinessException(ErrorCode.STORE_NOT_FOUND);
        }

        int totalAmount = 0;
        List<OrderItem> orderItems = new ArrayList<>();

        for (OrderItemRequest itemReq : request.getOrderItems()) {
            Menu menu = menuRepository.findById(itemReq.getMenuId())
                    .orElseThrow(() -> new BusinessException(ErrorCode.MENU_NOT_FOUND));

            if (!menu.getStore().getStoreId().equals(store.getStoreId())) {
                throw new BusinessException(ErrorCode.MENU_NOT_FOUND);
            }

            if (menu.getMenuStatus() != MenuStatus.SALE) {
                throw new BusinessException(ErrorCode.MENU_NOT_AVAILABLE);
            }

            totalAmount += menu.getPrice() * itemReq.getQuantity();

            OrderItem orderItem = OrderItem.builder()
                    .order(null)
                    .menu(menu)
                    .quantity(itemReq.getQuantity().shortValue())
                    .build();
            orderItems.add(orderItem);
        }

        short likeQuota = (short) Math.floor(totalAmount / 10000.0);
        int rewardPool = (totalAmount >= 10000) ? (likeQuota * store.getStoreRewardAmount()) : 0;

        Order finalOrder = Order.builder()
                .customer(customer)
                .store(store)
                .orderAmount(totalAmount)
                .rewardPool(rewardPool)
                .likeQuota(likeQuota)
                .reviewContractAgreed(request.getReviewContractAgreed())
                .build();

        orderRepository.save(finalOrder);

        List<OrderItem> finalOrderItems = new ArrayList<>();
        for (OrderItem item : orderItems) {
            OrderItem newOrderItem = OrderItem.builder()
                    .order(finalOrder)
                    .menu(item.getMenu())
                    .quantity(item.getQuantity())
                    .build();
            finalOrderItems.add(newOrderItem);
        }
        orderItemRepository.saveAll(finalOrderItems);

        return OrderResponse.of(finalOrder, finalOrderItems);
    }

    @Transactional
    public OrderStatusResponse updateOrderStatus(Integer orderId, UpdateOrderStatusRequest request) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        String currentStatus = order.getOrderStatus().name();
        String newStatus = request.getOrderStatus();

        if ("DELIVERED".equals(currentStatus) || "CANCELLED".equals(currentStatus)) {
            throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION);
        }

        if (!"DELIVERED".equals(newStatus) && !"CANCELLED".equals(newStatus)) {
            throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION);
        }

        if ("DELIVERED".equals(newStatus)) {
            order.deliver();
        } else {
            order.cancel();
        }

        return OrderStatusResponse.builder()
                .orderId(order.getOrderId())
                .orderStatus(order.getOrderStatus().name())
                .deliveredAt(order.getDeliveredAt())
                .reviewContractAgreed(order.getReviewContractAgreed())
                .rewardPool(order.getRewardPool())
                .likeQuota((int) order.getLikeQuota())
                .build();
    }

    @Transactional
    public OrderReviewAgreeResponse agreeReviewContract(Integer customerId, Integer orderId, UpdateReviewContractRequest request) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        if (!order.getCustomer().getCustomerId().equals(customerId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        if (!"DELIVERED".equals(order.getOrderStatus().name())) {
            throw new BusinessException(ErrorCode.ORDER_NOT_DELIVERED);
        }

        if (order.getReviewContractAgreed() != null && order.getReviewContractAgreed()) {
            throw new BusinessException(ErrorCode.ALREADY_AGREED);
        }

        if (!request.getReviewContractAgreed()) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }

        order.agreeReviewContract();

        return OrderReviewAgreeResponse.builder()
                .orderId(order.getOrderId())
                .reviewContractAgreed(order.getReviewContractAgreed())
                .rewardPool(order.getRewardPool())
                .likeQuota((int) order.getLikeQuota())
                .updatedAt(LocalDateTime.now()) // Just return now since we modified it
                .build();
    }

    public OrderWritableResponse checkReviewWritable(Integer customerId, Integer orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        if (!order.getCustomer().getCustomerId().equals(customerId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        boolean writable = true;
        String reason = null;

        if (!"DELIVERED".equals(order.getOrderStatus().name()) || order.getDeliveredAt() == null) {
            writable = false;
            reason = "NOT_DELIVERED";
        } else if (!Boolean.TRUE.equals(order.getReviewContractAgreed())) {
            writable = false;
            reason = "NOT_AGREED";
        } else if (LocalDateTime.now().isAfter(order.getDeliveredAt().plusDays(3))) {
            writable = false;
            reason = "EXPIRED";
        }

        boolean alreadyWritten = reviewRepository.existsByOrder_OrderId(orderId);
        if (alreadyWritten) {
            writable = false;
            reason = "ALREADY_WRITTEN";
        }
        
        LocalDateTime expiredAt = (order.getDeliveredAt() != null) ? order.getDeliveredAt().plusDays(3) : null;

        return OrderWritableResponse.builder()
                .orderId(order.getOrderId())
                .writable(writable)
                .reason(reason)
                .deliveredAt(order.getDeliveredAt())
                .expiredAt(expiredAt)
                .reviewContractAgreed(order.getReviewContractAgreed())
                .alreadyWritten(alreadyWritten)
                .build();
    }

    public OrderListResponse getCustomerOrders(Integer customerId, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<Order> orderPage = orderRepository.findByCustomer_CustomerId(customerId, pageable);

        List<OrderListResponse.OrderSummaryInfo> orders = orderPage.getContent().stream().map(order ->
                OrderListResponse.OrderSummaryInfo.builder()
                        .orderId(order.getOrderId())
                        .storeName(order.getStore().getStoreName())
                        .orderAmount(order.getOrderAmount())
                        .orderStatus(order.getOrderStatus().name())
                        .reviewContractAgreed(order.getReviewContractAgreed())
                        .rewardPool(order.getRewardPool())
                        .likeQuota((int) order.getLikeQuota())
                        .createdAt(order.getCreatedAt())
                        .deliveredAt(order.getDeliveredAt())
                        .build()
        ).collect(Collectors.toList());

        return OrderListResponse.builder()
                .orders(orders)
                .totalCount(orderPage.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }

    public OrderDetailResponse getOrderDetail(Integer customerId, Integer orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        if (!order.getCustomer().getCustomerId().equals(customerId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        List<OrderItem> items = orderItemRepository.findByOrder_OrderId(orderId);

        List<OrderResponse.OrderItemInfo> itemInfos = items.stream().map(item ->
                OrderResponse.OrderItemInfo.builder()
                        .menuId(item.getMenu().getMenuId())
                        .menuName(item.getMenu().getMenuName())
                        .price(item.getMenu().getPrice())
                        .quantity(item.getQuantity())
                        .build()
        ).collect(Collectors.toList());

        return OrderDetailResponse.builder()
                .orderId(order.getOrderId())
                .storeId(order.getStore().getStoreId())
                .storeName(order.getStore().getStoreName())
                .orderAmount(order.getOrderAmount())
                .orderStatus(order.getOrderStatus().name())
                .reviewContractAgreed(order.getReviewContractAgreed())
                .rewardPool(order.getRewardPool())
                .likeQuota((int) order.getLikeQuota())
                .deliveredAt(order.getDeliveredAt())
                .createdAt(order.getCreatedAt())
                .orderItems(itemInfos)
                .build();
    }

    public OrderSettlementResponse getOrderSettlement(Integer businessId, Integer orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

        // Get Business from Store User ID (business_id is User ID)
        if (!order.getStore().getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        Settlement settlement = settlementRepository.findByOrder_OrderId(orderId)
                .orElseThrow(() -> new BusinessException(ErrorCode.SETTLEMENT_NOT_FOUND));

        return OrderSettlementResponse.builder()
                .settlementsId(settlement.getSettlementsId())
                .orderId(order.getOrderId())
                .totalRewardPool(settlement.getTotalRewardPool())
                .rewardPaid(settlement.getRewardPaid())
                .rewardRefunded(settlement.getRewardRefunded())
                .settledAt(settlement.getSettledAt())
                .build();
    }
}