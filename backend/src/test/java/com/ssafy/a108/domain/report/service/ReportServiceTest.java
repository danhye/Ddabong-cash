package com.ssafy.a108.domain.report.service;

import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.report.dto.ReportGenerateRequest;
import com.ssafy.a108.domain.report.dto.ReportSummaryResponse;
import com.ssafy.a108.domain.report.entity.StoreAiReport;
import com.ssafy.a108.domain.report.repository.StoreAiReportRepository;
import com.ssafy.a108.domain.review.entity.Review;
import com.ssafy.a108.domain.review.entity.ReviewAnalysisDetail;
import com.ssafy.a108.domain.review.entity.ReviewAnalysisVector;
import com.ssafy.a108.domain.review.repository.ReviewAnalysisDetailRepository;
import com.ssafy.a108.domain.review.repository.ReviewAnalysisVectorRepository;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.domain.review.repository.StoreReviewClusterRepository;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.infra.ai.AiFastApiClient;
import com.ssafy.a108.infra.ai.dto.AiAnalyzeRequest;
import com.ssafy.a108.infra.ai.dto.AiAnalyzeResponse;
import com.ssafy.a108.infra.ai.dto.AiReportResponse;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ReportServiceTest {

    @Mock
    private StoreRepository storeRepository;
    @Mock
    private ReviewRepository reviewRepository;
    @Mock
    private ReviewAnalysisDetailRepository reviewAnalysisDetailRepository;
    @Mock
    private ReviewAnalysisVectorRepository reviewAnalysisVectorRepository;
    @Mock
    private StoreReviewClusterRepository storeReviewClusterRepository;
    @Mock
    private StoreAiReportRepository storeAiReportRepository;
    @Mock
    private AiFastApiClient aiFastApiClient;

    @InjectMocks
    private ReportService reportService;

    @Test
    void generateReport_bootstrapsClusteringWithAllReviews_whenLightStoreReachesThirtyReviews() {
        Store store = createStore(102, StoreAnalysisMode.LIGHT);
        List<Review> allReviews = createReviews(store, 30);
        ReportGenerateRequest request = createRequest(StoreAnalysisMode.LIGHT);

        when(reviewRepository.countAllByStoreId(102)).thenReturn(30L);
        when(reviewRepository.findAllByStoreId(102)).thenReturn(allReviews);
        when(storeReviewClusterRepository.findRawClusterDataByStoreId(102)).thenReturn(List.of());
        when(aiFastApiClient.analyze(eq(102), any(AiAnalyzeRequest.class))).thenReturn(createAnalyzeResponse(allReviews));
        when(aiFastApiClient.generateReport(eq(102), any())).thenReturn(createReportResponse());
        when(storeAiReportRepository.save(any(StoreAiReport.class))).thenAnswer(invocation -> invocation.getArgument(0));

        ReportSummaryResponse response = reportService.generateReport(store, request);

        ArgumentCaptor<AiAnalyzeRequest> requestCaptor = ArgumentCaptor.forClass(AiAnalyzeRequest.class);
        verify(aiFastApiClient).analyze(eq(102), requestCaptor.capture());
        AiAnalyzeRequest analyzeRequest = requestCaptor.getValue();

        assertThat(analyzeRequest.isForceRecluster()).isTrue();
        assertThat(analyzeRequest.getAnalysisMode()).isEqualTo(StoreAnalysisMode.CLUSTERING);
        assertThat(analyzeRequest.getReviews()).hasSize(30);
        assertThat(response.getAnalysisMode()).isEqualTo(StoreAnalysisMode.CLUSTERING);
        assertThat(response.getAnalyzedReviewCount()).isEqualTo(30);

        verify(reviewRepository).findAllByStoreId(102);
        verify(reviewRepository, never()).findAllUnanalyzedByStoreId(102);
        verify(reviewAnalysisDetailRepository).deleteAllByStoreId(102);
        verify(reviewAnalysisVectorRepository).deleteAllByStoreId(102);
    }

    @Test
    void generateReport_keepsLightIncrementalFlow_whenStoreHasFewerThanThirtyReviews() {
        Store store = createStore(102, StoreAnalysisMode.LIGHT);
        List<Review> newReviews = createReviews(store, 9);
        ReportGenerateRequest request = createRequest(StoreAnalysisMode.LIGHT);

        when(reviewRepository.countAllByStoreId(102)).thenReturn(29L);
        when(reviewRepository.findAllUnanalyzedByStoreId(102)).thenReturn(newReviews);
        when(aiFastApiClient.analyze(eq(102), any(AiAnalyzeRequest.class))).thenReturn(createAnalyzeResponse(newReviews));
        when(storeAiReportRepository.save(any(StoreAiReport.class))).thenAnswer(invocation -> invocation.getArgument(0));

        ReportSummaryResponse response = reportService.generateReport(store, request);

        ArgumentCaptor<AiAnalyzeRequest> requestCaptor = ArgumentCaptor.forClass(AiAnalyzeRequest.class);
        verify(aiFastApiClient).analyze(eq(102), requestCaptor.capture());
        AiAnalyzeRequest analyzeRequest = requestCaptor.getValue();

        assertThat(analyzeRequest.isForceRecluster()).isFalse();
        assertThat(analyzeRequest.getAnalysisMode()).isEqualTo(StoreAnalysisMode.LIGHT);
        assertThat(analyzeRequest.getReviews()).hasSize(9);
        assertThat(response.getAnalysisMode()).isEqualTo(StoreAnalysisMode.LIGHT);
        assertThat(response.getAnalyzedReviewCount()).isEqualTo(9);

        verify(reviewRepository).findAllUnanalyzedByStoreId(102);
        verify(reviewRepository, never()).findAllByStoreId(102);
        verify(reviewAnalysisDetailRepository, never()).deleteAllByStoreId(102);
        verify(reviewAnalysisVectorRepository, never()).deleteAllByStoreId(102);
        verify(aiFastApiClient, never()).generateReport(eq(102), any());
    }

    @Test
    void generateReport_storesAllReviewsUsedForIncrementalClustering() {
        Store store = createStore(102, StoreAnalysisMode.LIGHT);
        List<Review> existingReviews = createReviews(store, 1, 30);
        List<Review> newReviews = createReviews(store, 31, 12);
        ReportGenerateRequest request = createRequest(StoreAnalysisMode.LIGHT);

        when(reviewRepository.countAllByStoreId(102)).thenReturn(42L);
        when(reviewRepository.findAllUnanalyzedByStoreId(102)).thenReturn(newReviews);
        when(storeReviewClusterRepository.findRawClusterDataByStoreId(102))
                .thenReturn(java.util.Collections.singletonList(new Object[]{1, "cluster-1", "[0.1,0.2]"}));
        when(reviewAnalysisDetailRepository.findAllByStoreId(102))
                .thenReturn(createAnalysisDetails(existingReviews));
        when(reviewAnalysisVectorRepository.findAllByStoreId(102))
                .thenReturn(createAnalysisVectors(existingReviews, 1));
        when(aiFastApiClient.analyze(eq(102), any(AiAnalyzeRequest.class))).thenReturn(createAnalyzeResponse(newReviews));
        when(aiFastApiClient.generateReport(eq(102), any())).thenReturn(createReportResponse());
        when(storeAiReportRepository.save(any(StoreAiReport.class))).thenAnswer(invocation -> invocation.getArgument(0));

        ReportSummaryResponse response = reportService.generateReport(store, request);

        ArgumentCaptor<AiAnalyzeRequest> analyzeCaptor = ArgumentCaptor.forClass(AiAnalyzeRequest.class);
        ArgumentCaptor<StoreAiReport> reportCaptor = ArgumentCaptor.forClass(StoreAiReport.class);
        verify(aiFastApiClient).analyze(eq(102), analyzeCaptor.capture());
        verify(storeAiReportRepository).save(reportCaptor.capture());

        assertThat(analyzeCaptor.getValue().getExistingAnalyzedReviews()).hasSize(30);
        assertThat(reportCaptor.getValue().getReviewCount()).isEqualTo(42);
        assertThat(response.getAnalysisMode()).isEqualTo(StoreAnalysisMode.CLUSTERING);
        assertThat(response.getAnalyzedReviewCount()).isEqualTo(12);
    }

    private ReportGenerateRequest createRequest(StoreAnalysisMode mode) {
        ReportGenerateRequest request = new ReportGenerateRequest();
        request.setAnalysisMode(mode);
        request.setForceRecluster(false);
        request.setIncludeEmbeddings(false);
        request.setIncludeDebugPreview(false);
        return request;
    }

    private Store createStore(Integer storeId, StoreAnalysisMode mode) {
        Store store = Store.builder()
                .storeName("test-store")
                .storeImage(null)
                .storeTel1("010")
                .storeTel2("1234")
                .storeTel3("5678")
                .storeDefaultAddress("Seoul")
                .storeDetailAddress("Detail")
                .storeCategory("치킨")
                .storeRewardAmount(1000)
                .storeAnalysisMode(mode)
                .business(null)
                .build();
        ReflectionTestUtils.setField(store, "storeId", storeId);
        return store;
    }

    private List<Review> createReviews(Store store, int count) {
        return createReviews(store, 1, count);
    }

    private List<Review> createReviews(Store store, int startId, int count) {
        return java.util.stream.IntStream.range(startId, startId + count)
                .mapToObj(i -> createReview(store, i))
                .toList();
    }

    private List<ReviewAnalysisDetail> createAnalysisDetails(List<Review> reviews) {
        return reviews.stream()
                .map(review -> ReviewAnalysisDetail.builder()
                        .review(review)
                        .result(Map.of(
                                "sentimentScore", 0.8,
                                "positiveKeywords", List.of("taste"),
                                "themeTags", List.of("food")
                        ))
                        .build())
                .toList();
    }

    private List<ReviewAnalysisVector> createAnalysisVectors(List<Review> reviews, int clusterId) {
        return reviews.stream()
                .map(review -> {
                    ReviewAnalysisVector vector = ReviewAnalysisVector.builder()
                            .review(review)
                            .clusterId(clusterId)
                            .build();
                    ReflectionTestUtils.setField(vector, "reviewId", review.getReviewId());
                    return vector;
                })
                .toList();
    }

    private Review createReview(Store store, int id) {
        Order order = Order.builder()
                .store(store)
                .customer(null)
                .orderAmount(20000)
                .reviewContractAgreed(false)
                .rewardPool(0)
                .likeQuota((short) 0)
                .build();
        ReflectionTestUtils.setField(order, "orderId", id);

        Review review = Review.builder()
                .order(order)
                .build();
        review.writeContent("review-" + id, (short) 5);
        ReflectionTestUtils.setField(review, "reviewId", id);
        return review;
    }

    private AiAnalyzeResponse createAnalyzeResponse(List<Review> reviews) {
        AiAnalyzeResponse response = new AiAnalyzeResponse();
        response.setOwnerResult(Map.of());
        response.setConsumerResult(Map.of());
        response.setReportContext(Map.of());
        response.setClusteringMeta(Map.of("noiseRatio", 0.0));

        List<AiAnalyzeResponse.VectorDataItem> vectorData = reviews.stream()
                .map(review -> {
                    AiAnalyzeResponse.VectorDataItem item = new AiAnalyzeResponse.VectorDataItem();
                    item.setReviewId(review.getReviewId());
                    item.setClusterId(1);
                    item.setClusterIds(List.of(1));
                    return item;
                })
                .toList();
        response.setVectorData(vectorData);

        List<Map<String, Object>> reviewDetails = reviews.stream()
                .map(review -> {
                    Map<String, Object> detail = new HashMap<>();
                    detail.put("reviewId", review.getReviewId());
                    detail.put("sentimentScore", 0.8);
                    detail.put("positiveKeywords", List.of("맛"));
                    detail.put("themeTags", List.of("food"));
                    return detail;
                })
                .toList();
        response.setReviewDetails(reviewDetails);
        response.setClusterData(List.of());
        return response;
    }

    private AiReportResponse createReportResponse() {
        AiReportResponse response = new AiReportResponse();
        response.setOwnerResult(Map.of());
        response.setConsumerResult(Map.of());
        return response;
    }
}
