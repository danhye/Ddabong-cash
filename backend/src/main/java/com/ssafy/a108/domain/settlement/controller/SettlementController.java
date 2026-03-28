package com.ssafy.a108.domain.settlement.controller;

import com.ssafy.a108.domain.settlement.entity.Settlement;
import com.ssafy.a108.domain.settlement.service.SettlementService;
import com.ssafy.a108.global.auth.JwtProvider;
import com.ssafy.a108.global.common.response.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/settlements")
@RequiredArgsConstructor
public class SettlementController {

    private final SettlementService settlementService;
    private final JwtProvider jwtProvider;

    @GetMapping("/history")
    public ApiResponse<List<Settlement>> getSettlementHistory(
            @RequestHeader("Authorization") String token) {
        
        Integer businessId = jwtProvider.getUserId(token.replace("Bearer ", ""));
        List<Settlement> history = settlementService.getSettlementHistory(businessId);
        
        return ApiResponse.success("정산 내역 조회 성공", history);
    }
}
