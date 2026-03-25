package com.ssafy.a108.batch.report;

import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class ReportBatchJob {

    private final ReportBatchService reportBatchService;

    // 기본값은 매일 새벽 3시에 리포트 생성 여부를 점검한다.
    @Scheduled(cron = "${report.batch.cron:0 0 3 * * *}")
    public void run() {
        reportBatchService.run();
    }
}
