package com.ssafy.a108.domain.order.controller;

import com.ssafy.a108.domain.order.dto.*;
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

    // TODO: 연동 시 AuthenticationPrincipal 로드 방식으로 교체. 현재는 테스트를 파라미터나 기본값으로 우회 처리 중
    private Integer getCustomerIdFromRequest() {
        // 보안 필터에서 인증은 뚫었다고 가정하고, 기본적으로 테스트 유저 1번 반환.
        return 1;
    }
    
    // 비즈니스 소유자도 현재 2번으로 하드코딩 우회 중
    private Integer getBusinessIdFromRequest() {
        return 2;
    }

    @PostMapping
    public ResponseEntity<ApiResponse<OrderResponse>> createOrder(
            @Valid @RequestBody CreateOrderRequest request) {
        OrderResponse response = orderService.createOrder(getCustomerIdFromRequest(), request);
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.success("Success", response));
    }

    @PatchMapping("/{orderId}/status")
    public ResponseEntity<ApiResponse<OrderStatusResponse>> updateOrderStatus(
            @PathVariable Integer orderId,
            @Valid @RequestBody UpdateOrderStatusRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Success", orderService.updateOrderStatus(orderId, request)));
    }

    @PatchMapping("/{orderId}/review-contract/agreed")
    public ResponseEntity<ApiResponse<OrderReviewAgreeResponse>> agreeReviewContract(
            @PathVariable Integer orderId,
            @Valid @RequestBody UpdateReviewContractRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Success", orderService.agreeReviewContract(getCustomerIdFromRequest(), orderId, request)));
    }

    @GetMapping("/{orderId}/writable")
    public ResponseEntity<ApiResponse<OrderWritableResponse>> checkReviewWritable(
            @PathVariable Integer orderId) {
        return ResponseEntity.ok(ApiResponse.success("Success", orderService.checkReviewWritable(getCustomerIdFromRequest(), orderId)));
    }

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<OrderListResponse>> getCustomerOrders(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(ApiResponse.success("Success", orderService.getCustomerOrders(getCustomerIdFromRequest(), page, size)));
    }

    @GetMapping("/{orderId}")
    public ResponseEntity<ApiResponse<OrderDetailResponse>> getOrderDetail(
            @PathVariable Integer orderId) {
        return ResponseEntity.ok(ApiResponse.success("Success", orderService.getOrderDetail(getCustomerIdFromRequest(), orderId)));
    }

    @GetMapping("/{orderId}/settlement")
    public ResponseEntity<ApiResponse<OrderSettlementResponse>> getOrderSettlement(
            @PathVariable Integer orderId) {
        return ResponseEntity.ok(ApiResponse.success("Success", orderService.getOrderSettlement(getBusinessIdFromRequest(), orderId)));
    }
}