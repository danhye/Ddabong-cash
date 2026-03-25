package com.ssafy.a108.domain.report.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
@Schema(description = "소비자용 리뷰 분석 조회 응답")
public class ConsumerAnalysisResponse {

    @Schema(description = "전체 리뷰 요약")
    private String overallSummary;

    @Schema(description = "상위 긍정 태그 목록")
    private List<PositiveTagResponse> topPositiveTags;

    @Schema(description = "상황 태그 목록")
    private List<String> situationTags;
}
