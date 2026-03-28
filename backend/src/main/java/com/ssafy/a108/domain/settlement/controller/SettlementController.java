package com.ssafy.a108.domain.settlement.controller;

import com.ssafy.a108.domain.settlement.dto.SettlementSummaryResponse;
import com.ssafy.a108.domain.settlement.service.SettlementBatchService;
import com.ssafy.a108.domain.settlement.service.SettlementService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/businesses/me")
public class SettlementController {

    private final SettlementService settlementService;
    private final SettlementBatchService settlementBatchService;

    public SettlementController(SettlementService settlementService, SettlementBatchService settlementBatchService) {
        this.settlementService = settlementService;
        this.settlementBatchService = settlementBatchService;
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

    // 정산 배치 수동 실행 (테스트용)
    @PostMapping("/settlement/run")
    public ResponseEntity<ApiResponse<String>> runSettlement() {
        settlementBatchService.processSettlements();
        return ResponseEntity.ok(
                ApiResponse.success("정산 배치 실행 완료", null));
    }
}
