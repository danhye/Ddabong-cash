package com.ssafy.a108.domain.reward.controller;

import com.ssafy.a108.domain.reward.dto.RewardHistoryResponse;
import com.ssafy.a108.domain.reward.service.RewardService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/customers/me")
public class RewardController {

    private final RewardService rewardService;

    public RewardController(RewardService rewardService) {
        this.rewardService = rewardService;
    }

    @GetMapping("/rewards")
    public ResponseEntity<ApiResponse<RewardHistoryResponse>> getRewards(
            @RequestParam(required = false) String rewardType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        RewardHistoryResponse response = rewardService.getRewardHistory(customerId, rewardType, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("보상 내역 조회에 성공했습니다.", response));
    }
}
