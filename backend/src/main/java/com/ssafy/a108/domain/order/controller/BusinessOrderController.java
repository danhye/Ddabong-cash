package com.ssafy.a108.domain.order.controller;

import com.ssafy.a108.domain.order.dto.request.CancelOrderRequest;
import com.ssafy.a108.domain.order.dto.response.BusinessOrderDetailResponse;
import com.ssafy.a108.domain.order.dto.response.BusinessOrderListResponse;
import com.ssafy.a108.domain.order.dto.response.CancelOrderResponse;
import com.ssafy.a108.domain.order.dto.response.ConfirmOrderResponse;
import com.ssafy.a108.domain.order.dto.response.DeliverOrderResponse;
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
            @Parameter(description = "가게 ID", required = false) @RequestParam(required = false) Integer storeId,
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

    @Operation(summary = "주문 확정 처리", description = "주문 상태를 CREATED → CONFIRMED로 변경합니다.")
    @PatchMapping("/orders/{orderId}/confirm")
    public ResponseEntity<ApiResponse<ConfirmOrderResponse>> confirmOrder(
            @Parameter(description = "주문 ID", required = true) @PathVariable Integer orderId
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        ConfirmOrderResponse response = businessOrderService.confirmOrder(businessId, orderId);
        return ResponseEntity.ok(ApiResponse.success("주문이 확정되었습니다.", response));
    }

    @Operation(
            summary = "배달 완료 처리",
            description = "주문 상태를 CREATED → DELIVERED로 변경하고 정산 레코드를 생성합니다. " +
                    "이후 고객이 review_contract_agreed=true이고 like_quota>0이면 따봉 권한이 활성화됩니다."
    )
    @PatchMapping("/orders/{orderId}/deliver")
    public ResponseEntity<ApiResponse<DeliverOrderResponse>> deliverOrder(
            @Parameter(description = "주문 ID", required = true) @PathVariable Integer orderId
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        DeliverOrderResponse response = businessOrderService.deliverOrder(businessId, orderId);
        return ResponseEntity.ok(ApiResponse.success("배달이 완료되었습니다.", response));
    }

    @Operation(
            summary = "주문 취소",
            description = "주문 상태를 CREATED → CANCELLED로 변경합니다. DELIVERED 상태에서는 취소할 수 없습니다."
    )
    @PatchMapping("/orders/{orderId}/cancel")
    public ResponseEntity<ApiResponse<CancelOrderResponse>> cancelOrder(
            @Parameter(description = "주문 ID", required = true) @PathVariable Integer orderId,
            @RequestBody(required = false) CancelOrderRequest request
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        CancelOrderResponse response = businessOrderService.cancelOrder(
                businessId, orderId, request != null ? request : new CancelOrderRequest());
        return ResponseEntity.ok(ApiResponse.success("주문이 취소되었습니다.", response));
    }
}
