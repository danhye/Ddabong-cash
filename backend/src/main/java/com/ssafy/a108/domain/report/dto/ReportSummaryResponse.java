package com.ssafy.a108.domain.report.dto;

import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
@Schema(description = "AI 분석/리포트 생성 결과 요약")
public class ReportSummaryResponse {
    private Integer storeId;
    private Integer reportId;
    private StoreAnalysisMode analysisMode;
    private Integer analyzedReviewCount;
    private Integer lastAnalyzedReviewId;
}
