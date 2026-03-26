package com.ssafy.a108.domain.order.controller;

import com.ssafy.a108.domain.order.dto.response.BusinessOrderDetailResponse;
import com.ssafy.a108.domain.order.dto.response.BusinessOrderListResponse;
import com.ssafy.a108.domain.order.service.BusinessOrderService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@Tag(name = "Business Order", description = "점주 주문 관리 API")
@RestController
@RequestMapping("/api/businesses/me")
@RequiredArgsConstructor
public class BusinessOrderController {

    private final BusinessOrderService businessOrderService;

    @Operation(summary = "점주 주문 목록 조회", description = "가게별 주문 목록을 페이지네이션으로 조회합니다.")
    @GetMapping("/orders")
    public ResponseEntity<ApiResponse<BusinessOrderListResponse>> getBusinessOrders(
            @Parameter(description = "가게 ID", required = true) @RequestParam Integer storeId,
            @Parameter(description = "주문 상태 (CREATED, DELIVERED, CANCELLED). 생략 시 전체 조회") @RequestParam(required = false) String status,
            @Parameter(description = "페이지 번호 (0부터 시작)") @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "페이지 크기") @RequestParam(defaultValue = "20") int size
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        BusinessOrderListResponse response = businessOrderService.getBusinessOrders(
                businessId, storeId, status, page, size);
        return ResponseEntity.ok(ApiResponse.success("주문 목록 조회에 성공했습니다.", response));
    }

    @Operation(summary = "점주 주문 상세 조회", description = "특정 주문의 상세 정보를 조회합니다.")
    @GetMapping("/orders/{orderId}")
    public ResponseEntity<ApiResponse<BusinessOrderDetailResponse>> getOrderDetail(
            @Parameter(description = "주문 ID", required = true) @PathVariable Integer orderId
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        BusinessOrderDetailResponse response = businessOrderService.getOrderDetail(businessId, orderId);
        return ResponseEntity.ok(ApiResponse.success("주문 상세 조회 성공", response));
    }
}
