package com.ssafy.a108.domain.order.controller;

import com.ssafy.a108.domain.order.dto.request.CreateOrderRequest;
import com.ssafy.a108.domain.order.dto.request.UpdateOrderStatusRequest;
import com.ssafy.a108.domain.order.dto.request.UpdateReviewContractRequest;
import com.ssafy.a108.domain.order.dto.response.*;
import com.ssafy.a108.domain.order.service.OrderService;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    // 주문 생성 (소비자)
    @PostMapping
    public ResponseEntity<ApiResponse<OrderResponse>> createOrder(
            HttpServletRequest request,
            @Valid @RequestBody CreateOrderRequest orderRequest) {

        Integer customerId = (Integer) request.getAttribute("userId");
        OrderResponse response = orderService.createOrder(customerId, orderRequest);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("주문이 생성되었습니다.", response));
    }

    // 주문 상태 변경 (사업자)
    @PatchMapping("/{orderId}/status")
    public ResponseEntity<ApiResponse<OrderStatusResponse>> updateOrderStatus(
            @PathVariable Integer orderId,
            @Valid @RequestBody UpdateOrderStatusRequest statusRequest) {

        OrderStatusResponse response = orderService.updateOrderStatus(
                orderId, statusRequest);
        return ResponseEntity
                .ok(ApiResponse.success("주문 상태가 변경되었습니다.", response));
    }

    // 리뷰 계약 동의 (소비자)
    @PatchMapping("/{orderId}/review-contract/agreed")
    public ResponseEntity<ApiResponse<OrderReviewAgreeResponse>> agreeReviewContract(
            HttpServletRequest request,
            @PathVariable Integer orderId,
            @Valid @RequestBody UpdateReviewContractRequest contractRequest) {

        Integer customerId = (Integer) request.getAttribute("userId");
        OrderReviewAgreeResponse response = orderService.agreeReviewContract(
                customerId, orderId, contractRequest);
        return ResponseEntity
                .ok(ApiResponse.success("리뷰 계약에 동의했습니다.", response));
    }

    // 리뷰 작성 가능 여부 확인 (소비자)
    @GetMapping("/{orderId}/writable")
    public ResponseEntity<ApiResponse<OrderWritableResponse>> checkReviewWritable(
            HttpServletRequest request,
            @PathVariable Integer orderId) {

        Integer customerId = (Integer) request.getAttribute("userId");
        OrderWritableResponse response = orderService.checkReviewWritable(
                customerId, orderId);
        return ResponseEntity
                .ok(ApiResponse.success("리뷰 작성 가능 여부 조회에 성공했습니다.", response));
    }

    // 소비자 주문 목록 조회
    @GetMapping("/me")
    public ResponseEntity<ApiResponse<OrderListResponse>> getCustomerOrders(
            HttpServletRequest request,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        Integer customerId = (Integer) request.getAttribute("userId");
        OrderListResponse response = orderService.getCustomerOrders(
                customerId, page, size);
        return ResponseEntity
                .ok(ApiResponse.success("주문 목록 조회에 성공했습니다.", response));
    }

    // 주문 상세 조회 (소비자)
    @GetMapping("/{orderId}")
    public ResponseEntity<ApiResponse<OrderDetailResponse>> getOrderDetail(
            HttpServletRequest request,
            @PathVariable Integer orderId) {

        Integer customerId = (Integer) request.getAttribute("userId");
        OrderDetailResponse response = orderService.getOrderDetail(
                customerId, orderId);
        return ResponseEntity
                .ok(ApiResponse.success("주문 상세 조회에 성공했습니다.", response));
    }

    // 정산 조회 (사업자)
    @GetMapping("/{orderId}/settlement")
    public ResponseEntity<ApiResponse<OrderSettlementResponse>> getOrderSettlement(
            HttpServletRequest request,
            @PathVariable Integer orderId) {

        Integer businessId = (Integer) request.getAttribute("userId");
        OrderSettlementResponse response = orderService.getOrderSettlement(
                businessId, orderId);
        return ResponseEntity
                .ok(ApiResponse.success("정산 조회에 성공했습니다.", response));
    }
}