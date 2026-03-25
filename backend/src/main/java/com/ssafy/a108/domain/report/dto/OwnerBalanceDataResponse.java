package com.ssafy.a108.domain.report.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
@Schema(description = "점주용 균형 데이터 응답")
public class OwnerBalanceDataResponse {

    @Schema(description = "레이더 차트 라벨")
    private List<String> radarLabels;

    @Schema(description = "레이더 차트 점수")
    private List<Integer> radarScores;

    @Schema(description = "카테고리별 언급 리뷰 수")
    private List<Integer> mentionCounts;
}
