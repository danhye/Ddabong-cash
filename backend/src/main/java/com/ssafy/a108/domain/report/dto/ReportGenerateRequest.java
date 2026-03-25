package com.ssafy.a108.domain.report.dto;

import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@Schema(description = "AI 리포트 생성 요청")
public class ReportGenerateRequest {

    @NotNull
    @Schema(description = "분석 모드", example = "LIGHT")
    private StoreAnalysisMode analysisMode;

    @Schema(description = "기존 군집을 무시하고 다시 군집화할지 여부", example = "false")
    private boolean forceRecluster;

    @Schema(description = "임베딩 포함 여부", example = "false")
    private boolean includeEmbeddings;

    @Schema(description = "디버그 프리뷰 포함 여부", example = "false")
    private boolean includeDebugPreview;
}
