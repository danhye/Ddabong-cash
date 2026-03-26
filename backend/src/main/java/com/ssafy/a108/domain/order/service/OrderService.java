package com.ssafy.a108.domain.order.service;

import com.ssafy.a108.domain.order.dto.request.CreateOrderRequest;
import com.ssafy.a108.domain.order.dto.request.UpdateOrderStatusRequest;
import com.ssafy.a108.domain.order.dto.request.UpdateReviewContractRequest;
import com.ssafy.a108.domain.order.dto.response.*;

public interface OrderService {

    OrderResponse createOrder(Integer customerId, CreateOrderRequest request);

    OrderStatusResponse updateOrderStatus(Integer orderId, UpdateOrderStatusRequest request);

    OrderReviewAgreeResponse agreeReviewContract(Integer customerId, Integer orderId, UpdateReviewContractRequest request);

    OrderWritableResponse checkReviewWritable(Integer customerId, Integer orderId);

    OrderListResponse getCustomerOrders(Integer customerId, int page, int size);

    OrderDetailResponse getOrderDetail(Integer customerId, Integer orderId);

    OrderSettlementResponse getOrderSettlement(Integer businessId, Integer orderId);
}
