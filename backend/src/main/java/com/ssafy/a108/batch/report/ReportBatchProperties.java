package com.ssafy.a108.batch.report;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;

@Getter
@Setter
@ConfigurationProperties(prefix = "report.batch")
public class ReportBatchProperties {
    private String cron = "0 0 3 * * *";
    private int minUnanalyzedReviews = 10;
    private int maxReportAgeDays = 7;
}
