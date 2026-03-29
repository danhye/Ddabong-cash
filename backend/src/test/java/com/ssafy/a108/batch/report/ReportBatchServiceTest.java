package com.ssafy.a108.batch.report;

import com.ssafy.a108.domain.report.dto.ReportGenerateRequest;
import com.ssafy.a108.domain.report.service.ReportService;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.domain.report.repository.StoreAiReportRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ReportBatchServiceTest {

    @Mock
    private StoreRepository storeRepository;
    @Mock
    private ReviewRepository reviewRepository;
    @Mock
    private StoreAiReportRepository storeAiReportRepository;
    @Mock
    private ReportService reportService;
    @Mock
    private ReportBatchProperties properties;

    @InjectMocks
    private ReportBatchService reportBatchService;

    @Test
    void runForStore_executesImmediatelyWithoutBatchThresholdChecks() {
        Store store = mock(Store.class);
        when(store.getStoreId()).thenReturn(102);
        when(store.getStoreAnalysisMode()).thenReturn(StoreAnalysisMode.LIGHT);
        when(storeRepository.findById(102)).thenReturn(Optional.of(store));

        ReportBatchRunResponse response = reportBatchService.runForStore(102);

        ArgumentCaptor<ReportGenerateRequest> requestCaptor = ArgumentCaptor.forClass(ReportGenerateRequest.class);
        verify(reportService).generateReport(eq(store), requestCaptor.capture());
        verifyNoInteractions(reviewRepository, storeAiReportRepository);

        ReportGenerateRequest request = requestCaptor.getValue();
        assertThat(request.getAnalysisMode()).isEqualTo(StoreAnalysisMode.LIGHT);
        assertThat(request.isForceRecluster()).isFalse();
        assertThat(response.getCheckedStoreCount()).isEqualTo(1);
        assertThat(response.getExecutedStoreCount()).isEqualTo(1);
        assertThat(response.getFailedStoreCount()).isEqualTo(0);
    }
}
