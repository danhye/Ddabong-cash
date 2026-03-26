package com.ssafy.a108.domain.order.controller;

import com.ssafy.a108.domain.order.dto.response.BusinessOrderListResponse;
import com.ssafy.a108.domain.order.service.BusinessOrderService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/businesses/me")
@RequiredArgsConstructor
public class BusinessOrderController {

    private final BusinessOrderService businessOrderService;

    @GetMapping("/orders")
    public ResponseEntity<ApiResponse<BusinessOrderListResponse>> getBusinessOrders(
            @RequestParam Integer storeId,
            @RequestParam(required = false) String status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        BusinessOrderListResponse response = businessOrderService.getBusinessOrders(
                businessId, storeId, status, page, size);
        return ResponseEntity.ok(ApiResponse.success("주문 목록 조회에 성공했습니다.", response));
    }
}
