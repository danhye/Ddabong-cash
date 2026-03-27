package com.ssafy.a108.domain.report.service;

import com.ssafy.a108.domain.report.dto.ConsumerAnalysisResponse;
import com.ssafy.a108.domain.report.dto.OwnerAiInsightResponse;
import com.ssafy.a108.domain.report.dto.OwnerAnalysisResponse;
import com.ssafy.a108.domain.report.dto.OwnerBalanceDataResponse;
import com.ssafy.a108.domain.report.dto.PositiveTagResponse;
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
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.ai.AiFastApiClient;
import com.ssafy.a108.infra.ai.dto.AiAnalyzeRequest;
import com.ssafy.a108.infra.ai.dto.AiAnalyzeResponse;
import com.ssafy.a108.infra.ai.dto.AiReportRequest;
import com.ssafy.a108.infra.ai.dto.AiReportResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportService {

    private final StoreRepository storeRepository;
    private final ReviewRepository reviewRepository;
    private final ReviewAnalysisDetailRepository reviewAnalysisDetailRepository;
    private final ReviewAnalysisVectorRepository reviewAnalysisVectorRepository;
    private final StoreAiReportRepository storeAiReportRepository;
    private final AiFastApiClient aiFastApiClient;

    @Transactional
    public ReportSummaryResponse generateReport(Integer storeId, ReportGenerateRequest request) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));
        return generateReport(store, request);
    }

    @Transactional
    public ReportSummaryResponse generateReport(Store store, ReportGenerateRequest request) {
        StoreAnalysisMode analysisMode = determineAnalysisMode(store);

        // 미분석 리뷰만 조회해 AI 분석 대상으로 사용한다.
        List<Review> reviews = reviewRepository.findAllUnanalyzedByStoreId(store.getStoreId());
        if (reviews.isEmpty()) {
            throw new BusinessException(ErrorCode.NO_REVIEWS);
        }

        AiAnalyzeResponse analyzeResponse =
                aiFastApiClient.analyze(store.getStoreId(), buildAnalyzeRequest(request, reviews, analysisMode));
        saveAnalysisResults(reviews, analyzeResponse);

        Map<String, Object> ownerReport = analyzeResponse.getOwnerResult();
        Map<String, Object> consumerReport = analyzeResponse.getConsumerResult();

        // CLUSTERING 모드는 report API까지 호출해 최종 리포트를 만든다.
        if (analysisMode == StoreAnalysisMode.CLUSTERING) {
            AiReportResponse reportResponse = aiFastApiClient.generateReport(
                    store.getStoreId(),
                    AiReportRequest.builder()
                            .analysisMode(StoreAnalysisMode.CLUSTERING)
                            .reportContext(analyzeResponse.getReportContext())
                            .build()
            );
            ownerReport = reportResponse.getOwnerResult();
            consumerReport = reportResponse.getConsumerResult();
        }

        Integer lastAnalyzedReviewId = reviews.stream()
                .map(Review::getReviewId)
                .max(Comparator.naturalOrder())
                .orElse(0);

        StoreAiReport storeAiReport = StoreAiReport.builder()
                .store(store)
                .analysisMode(analysisMode)
                .reviewCount(reviews.size())
                .lastAnalyzedReviewId(lastAnalyzedReviewId)
                .build();
        storeAiReport.updateReports(
                ownerlessMap(consumerReport),
                ownerlessMap(ownerReport)
        );
        StoreAiReport savedReport = storeAiReportRepository.save(storeAiReport);

        return ReportSummaryResponse.builder()
                .storeId(store.getStoreId())
                .reportId(savedReport.getReportId())
                .analysisMode(analysisMode)
                .analyzedReviewCount(reviews.size())
                .lastAnalyzedReviewId(lastAnalyzedReviewId)
                .build();
    }

    @Transactional(readOnly = true)
    public ConsumerAnalysisResponse getConsumerAnalysis(Integer storeId) {
        return storeAiReportRepository.findTopByStore_StoreIdOrderByCreatedAtDesc(storeId)
                .map(report -> {
                    Map<String, Object> consumerReport = ownerlessMap(report.getConsumerReport());
                    return ConsumerAnalysisResponse.builder()
                            .overallSummary(toStringValue(consumerReport.get("overallSummary")))
                            .topPositiveTags(extractPositiveTags(consumerReport.get("topPositiveTags")))
                            .situationTags(extractStringList(consumerReport.get("situationTags")))
                            .build();
                })
                .orElseGet(() -> ConsumerAnalysisResponse.builder()
                        .overallSummary("")
                        .topPositiveTags(List.of())
                        .situationTags(List.of())
                        .build());
    }

    @Transactional(readOnly = true)
    public OwnerAnalysisResponse getOwnerAnalysis(Integer storeId, Integer userId, String role) {
        validateOwnerAccess(storeId, userId, role);

        return storeAiReportRepository.findTopByStore_StoreIdOrderByCreatedAtDesc(storeId)
                .map(report -> {
                    Map<String, Object> ownerReport = ownerlessMap(report.getOwnerReport());
                    Map<String, Object> balanceData = asMap(ownerReport.get("balanceData"));
                    Map<String, Object> aiInsight = asMap(ownerReport.get("aiInsight"));

                    return OwnerAnalysisResponse.builder()
                            .totalReviews(report.getReviewCount())
                            .analysisMode(report.getAnalysisMode())
                            .balanceData(OwnerBalanceDataResponse.builder()
                                    .radarLabels(extractStringList(balanceData.get("radarLabels")))
                                    .radarScores(toPositiveScores(balanceData.get("negativeRatePercents")))
                                    .mentionCounts(extractIntegerList(balanceData.get("mentionReviewCounts")))
                                    .build())
                            .aiInsight(OwnerAiInsightResponse.builder()
                                    .summaryText(toStringValue(aiInsight.get("summaryText")))
                                    .lowMentionTips(extractStringList(aiInsight.get("lowMentionTips")))
                                    .improvementPoints(extractStringList(aiInsight.get("improvementPoints")))
                                    .build())
                            .build();
                })
                .orElseGet(() -> OwnerAnalysisResponse.builder()
                        .totalReviews(0)
                        .analysisMode(StoreAnalysisMode.LIGHT)
                        .balanceData(OwnerBalanceDataResponse.builder()
                                .radarLabels(List.of())
                                .radarScores(List.of())
                                .mentionCounts(List.of())
                                .build())
                        .aiInsight(OwnerAiInsightResponse.builder()
                                .summaryText("아직 분석된 리뷰가 없습니다.")
                                .lowMentionTips(List.of())
                                .improvementPoints(List.of())
                                .build())
                        .build());
    }

    private AiAnalyzeRequest buildAnalyzeRequest(
            ReportGenerateRequest request,
            List<Review> reviews,
            StoreAnalysisMode analysisMode
    ) {
        List<AiAnalyzeRequest.ReviewPayload> reviewPayloads = reviews.stream()
                .map(review -> AiAnalyzeRequest.ReviewPayload.builder()
                        .reviewId(review.getReviewId())
                        .content(review.getReviewContent())
                        .build())
                .toList();

        return AiAnalyzeRequest.builder()
                .analysisMode(analysisMode)
                .forceRecluster(request.isForceRecluster())
                .includeEmbeddings(request.isIncludeEmbeddings())
                .includeDebugPreview(request.isIncludeDebugPreview())
                .reviews(reviewPayloads)
                .clusters(List.of())
                .build();
    }

    private StoreAnalysisMode determineAnalysisMode(Store store) {
        if (store.getStoreAnalysisMode() == StoreAnalysisMode.CLUSTERING) {
            return StoreAnalysisMode.CLUSTERING;
        }

        long totalReviewCount = reviewRepository.countAllByStoreId(store.getStoreId());
        if (totalReviewCount >= 30) {
            return StoreAnalysisMode.CLUSTERING;
        }

        return StoreAnalysisMode.LIGHT;
    }


    private void validateOwnerAccess(Integer storeId, Integer userId, String role) {
        if (userId == null || role == null) {
            throw new BusinessException(ErrorCode.UNAUTHORIZED);
        }

        if (!"BUSINESS".equals(role)) {
            throw new BusinessException(ErrorCode.FORBIDDEN, "점주 계정만 조회할 수 있습니다.");
        }

        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        Integer ownerUserId = store.getBusiness().getBusinessId();
        if (!ownerUserId.equals(userId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN, "본인 가게의 점주용 분석만 조회할 수 있습니다.");
        }
    }

    private void saveAnalysisResults(List<Review> reviews, AiAnalyzeResponse analyzeResponse) {
        Map<Integer, Review> reviewById = reviews.stream()
                .collect(Collectors.toMap(Review::getReviewId, review -> review));

        List<ReviewAnalysisDetail> details = new ArrayList<>();
        List<ReviewAnalysisVector> vectors = new ArrayList<>();

        for (Map<String, Object> item : extractReviewResults(analyzeResponse)) {
            Integer reviewId = toInteger(item.get("reviewId"));
            Review review = reviewById.get(reviewId);
            if (review == null) {
                continue;
            }

            details.add(ReviewAnalysisDetail.builder()
                    .review(review)
                    .result(item)
                    .build());
            review.markAnalyzed();
        }

        if (analyzeResponse.getVectorData() != null) {
            for (AiAnalyzeResponse.VectorDataItem item : analyzeResponse.getVectorData()) {
                Review review = reviewById.get(item.getReviewId());
                if (review == null) {
                    continue;
                }
                vectors.add(ReviewAnalysisVector.builder()
                        .review(review)
                        .embedding(null)
                        .clusterId(item.getClusterId() == null ? -1 : item.getClusterId())
                        .build());
            }
        }

        reviewAnalysisDetailRepository.saveAll(details);
        reviewAnalysisVectorRepository.saveAll(vectors);
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> extractReviewResults(AiAnalyzeResponse analyzeResponse) {
        // 상세 리뷰 결과가 없으면 vectorData 기반 최소 정보로 저장한다.
        Object debug = analyzeResponse.getDebug();
        if (debug instanceof Map<?, ?> debugMap) {
            Object reviews = debugMap.get("reviews");
            if (reviews instanceof List<?>) {
                return (List<Map<String, Object>>) reviews;
            }
        }

        List<Map<String, Object>> fallback = new ArrayList<>();
        if (analyzeResponse.getVectorData() != null) {
            for (AiAnalyzeResponse.VectorDataItem item : analyzeResponse.getVectorData()) {
                fallback.add(Map.of(
                        "reviewId", item.getReviewId(),
                        "clusterId", item.getClusterId() == null ? -1 : item.getClusterId(),
                        "clusterIds", item.getClusterIds() == null ? List.of() : item.getClusterIds()
                ));
            }
        }
        return fallback;
    }

    private Integer toInteger(Object value) {
        if (value instanceof Integer integer) {
            return integer;
        }
        if (value instanceof Number number) {
            return number.intValue();
        }
        return null;
    }

    private String toStringValue(Object value) {
        return value == null ? "" : String.valueOf(value);
    }

    private List<String> extractStringList(Object value) {
        if (!(value instanceof List<?> list)) {
            return List.of();
        }
        return list.stream()
                .filter(Objects::nonNull)
                .map(String::valueOf)
                .toList();
    }

    private List<Integer> extractIntegerList(Object value) {
        if (!(value instanceof List<?> list)) {
            return List.of();
        }
        return list.stream()
                .map(this::toInteger)
                .filter(Objects::nonNull)
                .toList();
    }

    private List<Integer> toPositiveScores(Object value) {
        return extractIntegerList(value).stream()
                .map(score -> Math.max(0, 100 - score))
                .toList();
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> ownerlessMap(Map<String, Object> value) {
        return value == null ? Map.of() : value;
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> asMap(Object value) {
        if (value instanceof Map<?, ?> map) {
            return (Map<String, Object>) map;
        }
        return Map.of();
    }

    private List<PositiveTagResponse> extractPositiveTags(Object value) {
        if (!(value instanceof List<?> list)) {
            return List.of();
        }

        List<PositiveTagResponse> tags = new ArrayList<>();
        for (Object item : list) {
            if (!(item instanceof Map<?, ?> map)) {
                continue;
            }
            tags.add(PositiveTagResponse.builder()
                    .name(toStringValue(map.get("name")))
                    .freq(toInteger(map.get("freq")))
                    .build());
        }
        return tags;
    }
}
