package com.ssafy.a108.domain.reward.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class RewardHistoryResponse {
    private Integer totalReward;
    private List<RewardTransactionResponse> rewards;
    private long totalCount;
    private int page;
    private int size;
}
