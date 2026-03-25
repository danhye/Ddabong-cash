package com.ssafy.a108.domain.report.dto;

import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
@Schema(description = "점주용 리뷰 분석 조회 응답")
public class OwnerAnalysisResponse {

    @Schema(description = "총 리뷰 수")
    private Integer totalReviews;

    @Schema(description = "분석 모드")
    private StoreAnalysisMode analysisMode;

    @Schema(description = "카테고리 균형 데이터")
    private OwnerBalanceDataResponse balanceData;

    @Schema(description = "AI 인사이트")
    private OwnerAiInsightResponse aiInsight;
}
