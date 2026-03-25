package com.ssafy.a108.batch.report;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
@Schema(description = "리포트 배치 수동 실행 결과")
public class ReportBatchRunResponse {

    @Schema(description = "검사한 가게 수")
    private int checkedStoreCount;

    @Schema(description = "실제로 분석을 실행한 가게 수")
    private int executedStoreCount;

    @Schema(description = "실패한 가게 수")
    private int failedStoreCount;
}
