package com.ssafy.a108.batch.report;

import com.ssafy.a108.global.common.response.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Report Batch", description = "리포트 배치 수동 실행 API")
@RestController
@RequestMapping("/api/internal/report-batch")
@RequiredArgsConstructor
public class ReportBatchController {

    private final ReportBatchService reportBatchService;

    @Operation(summary = "리포트 배치 전체 수동 실행")
    @PostMapping("/run")
    public ResponseEntity<ApiResponse<ReportBatchRunResponse>> runBatch() {
        ReportBatchRunResponse response = reportBatchService.run();
        return ResponseEntity.ok(ApiResponse.success("리포트 배치를 실행했습니다.", response));
    }

    @Operation(summary = "특정 가게 리포트 배치 수동 실행")
    @PostMapping("/run/{storeId}")
    public ResponseEntity<ApiResponse<ReportBatchRunResponse>> runBatchForStore(@PathVariable Integer storeId) {
        ReportBatchRunResponse response = reportBatchService.runForStore(storeId);
        return ResponseEntity.ok(ApiResponse.success("가게 리포트 배치를 실행했습니다.", response));
    }

    @Operation(summary = "특정 가게 클러스터 강제 재생성")
    @PostMapping("/recluster/{storeId}")
    public ResponseEntity<ApiResponse<ReportBatchRunResponse>> reclusterForStore(@PathVariable Integer storeId) {
        ReportBatchRunResponse response = reportBatchService.reclusterForStore(storeId);
        return ResponseEntity.ok(ApiResponse.success("클러스터 재생성을 실행했습니다.", response));
    }
}
