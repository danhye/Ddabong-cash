package com.ssafy.a108.domain.settlement.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class SettlementSummaryResponse {
    private Integer totalRewardPool;
    private Integer totalRewardPaid;
    private Integer totalRewardRefunded;
    private List<SettlementResponse> rewards;
    private long totalCount;
    private int page;
    private int size;
}
