package com.ssafy.a108.domain.settlement.controller;

import com.ssafy.a108.domain.settlement.dto.SettlementSummaryResponse;
import com.ssafy.a108.domain.settlement.service.SettlementService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/businesses/me")
public class SettlementController {

    private final SettlementService settlementService;

    public SettlementController(SettlementService settlementService) {
        this.settlementService = settlementService;
    }

    @GetMapping("/rewards")
    public ResponseEntity<ApiResponse<SettlementSummaryResponse>> getRewardSummary(
            @RequestParam(required = false) Integer storeId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer businessId = SecurityUtils.getCurrentUserId();
        SettlementSummaryResponse response = settlementService.getRewardSummary(businessId, storeId, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("보상 지급 현황 조회에 성공했습니다.", response));
    }
}
