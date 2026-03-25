package com.ssafy.a108.domain.report.controller;

import com.ssafy.a108.domain.report.dto.ConsumerAnalysisResponse;
import com.ssafy.a108.domain.report.dto.OwnerAnalysisResponse;
import com.ssafy.a108.domain.report.service.ReportService;
import com.ssafy.a108.global.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "AI Report", description = "AI 리뷰 분석 조회 API")
@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class ReportController {

    private final ReportService reportService;

    @Operation(summary = "소비자용 리뷰 분석 조회", security = {})
    @GetMapping("/ai/consumer/analysis/{storeId}")
    public ResponseEntity<ApiResponse<ConsumerAnalysisResponse>> getConsumerAnalysis(@PathVariable Integer storeId) {
        ConsumerAnalysisResponse response = reportService.getConsumerAnalysis(storeId);
        return ResponseEntity.ok(ApiResponse.success("소비자용 리뷰 분석 결과를 조회했습니다.", response));
    }

    @Operation(
            summary = "점주용 리뷰 분석 조회",
            security = @SecurityRequirement(name = "bearerAuth")
    )
    @GetMapping("/ai/owner/analysis/{storeId}")
    public ResponseEntity<ApiResponse<OwnerAnalysisResponse>> getOwnerAnalysis(
            HttpServletRequest request,
            @PathVariable Integer storeId
    ) {
        Integer userId = (Integer) request.getAttribute("userId");
        String role = (String) request.getAttribute("role");
        OwnerAnalysisResponse response = reportService.getOwnerAnalysis(storeId, userId, role);
        return ResponseEntity.ok(ApiResponse.success("점주용 리뷰 분석 결과를 조회했습니다.", response));
    }
}
