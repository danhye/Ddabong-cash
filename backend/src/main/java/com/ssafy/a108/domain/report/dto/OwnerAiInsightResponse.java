package com.ssafy.a108.domain.report.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
@Schema(description = "점주용 AI 인사이트 응답")
public class OwnerAiInsightResponse {

    @Schema(description = "AI 요약 문장")
    private String summaryText;

    @Schema(description = "언급량이 적은 항목 팁")
    private List<String> lowMentionTips;

    @Schema(description = "개선 포인트")
    private List<String> improvementPoints;
}
