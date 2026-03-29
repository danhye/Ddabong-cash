package com.ssafy.a108.batch.report;

import com.ssafy.a108.domain.report.dto.ReportGenerateRequest;
import com.ssafy.a108.domain.report.entity.StoreAiReport;
import com.ssafy.a108.domain.report.repository.StoreAiReportRepository;
import com.ssafy.a108.domain.report.service.ReportService;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
@EnableConfigurationProperties(ReportBatchProperties.class)
public class ReportBatchService {

    private final StoreRepository storeRepository;
    private final ReviewRepository reviewRepository;
    private final StoreAiReportRepository storeAiReportRepository;
    private final ReportService reportService;
    private final ReportBatchProperties properties;

    public ReportBatchRunResponse run() {
        List<Store> stores = storeRepository.findAll();
        int executedStoreCount = 0;
        int failedStoreCount = 0;

        for (Store store : stores) {
            BatchExecutionStatus status = runForTargetStore(store);
            if (status == BatchExecutionStatus.EXECUTED) {
                executedStoreCount++;
            } else if (status == BatchExecutionStatus.FAILED) {
                failedStoreCount++;
            }
        }

        return ReportBatchRunResponse.builder()
                .checkedStoreCount(stores.size())
                .executedStoreCount(executedStoreCount)
                .failedStoreCount(failedStoreCount)
                .build();
    }

    public ReportBatchRunResponse runForStore(Integer storeId) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        reportService.generateReport(store, buildRequest(store));
        log.info("AI report batch completed. storeId={}", store.getStoreId());

        return ReportBatchRunResponse.builder()
                .checkedStoreCount(1)
                .executedStoreCount(1)
                .failedStoreCount(0)
                .build();
    }

    public ReportBatchRunResponse reclusterForStore(Integer storeId) {
        try {
            reportService.reclusterStore(storeId);
            log.info("Recluster completed. storeId={}", storeId);
            return ReportBatchRunResponse.builder()
                    .checkedStoreCount(1).executedStoreCount(1).failedStoreCount(0).build();
        } catch (Exception e) {
            log.error("Recluster failed. storeId={}", storeId, e);
            return ReportBatchRunResponse.builder()
                    .checkedStoreCount(1).executedStoreCount(0).failedStoreCount(1).build();
        }
    }

    private boolean shouldGenerateReport(Store store) {
        long unanalyzedCount = reviewRepository.countUnanalyzedByStoreId(store.getStoreId());

        if (unanalyzedCount >= properties.getMinUnanalyzedReviews()) {
            return true;
        }

        return storeAiReportRepository.findTopByStore_StoreIdOrderByCreatedAtDesc(store.getStoreId())
                .map(this::isExpired)
                .orElse(unanalyzedCount > 0);
    }

    private boolean isExpired(StoreAiReport report) {
        return report.getCreatedAt().isBefore(LocalDateTime.now().minusDays(properties.getMaxReportAgeDays()));
    }

    private ReportGenerateRequest buildRequest(Store store) {
        ReportGenerateRequest request = new ReportGenerateRequest();
        request.setAnalysisMode(store.getStoreAnalysisMode());
        request.setForceRecluster(false);
        request.setIncludeEmbeddings(false);
        request.setIncludeDebugPreview(false);
        return request;
    }

    private BatchExecutionStatus runForTargetStore(Store store) {
        if (!shouldGenerateReport(store)) {
            return BatchExecutionStatus.SKIPPED;
        }

        try {
            reportService.generateReport(store, buildRequest(store));
            log.info("AI report batch completed. storeId={}", store.getStoreId());
            return BatchExecutionStatus.EXECUTED;
        } catch (Exception e) {
            log.error("AI report batch failed. storeId={}", store.getStoreId(), e);
            return BatchExecutionStatus.FAILED;
        }
    }

    private enum BatchExecutionStatus {
        SKIPPED,
        EXECUTED,
        FAILED
    }
}
