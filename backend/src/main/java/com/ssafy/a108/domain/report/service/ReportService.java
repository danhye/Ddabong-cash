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
import com.ssafy.a108.domain.review.repository.StoreReviewClusterRepository;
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
import java.util.Arrays;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportService {

    private static final double NOISE_RATIO_THRESHOLD = 0.3;

    private final StoreRepository storeRepository;
    private final ReviewRepository reviewRepository;
    private final ReviewAnalysisDetailRepository reviewAnalysisDetailRepository;
    private final ReviewAnalysisVectorRepository reviewAnalysisVectorRepository;
    private final StoreReviewClusterRepository storeReviewClusterRepository;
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
        List<AiAnalyzeRequest.ClusterPayload> existingClusters =
                analysisMode == StoreAnalysisMode.CLUSTERING
                        ? loadExistingClusters(store.getStoreId())
                        : List.of();
        boolean bootstrapClustering = shouldBootstrapClustering(store, analysisMode, existingClusters);

        // 미분석 리뷰만 조회해 AI 분석 대상으로 사용한다.
        List<Review> reviews = bootstrapClustering
                ? reviewRepository.findAllByStoreId(store.getStoreId())
                : reviewRepository.findAllUnanalyzedByStoreId(store.getStoreId());
        if (reviews.isEmpty()) {
            throw new BusinessException(ErrorCode.NO_REVIEWS);
        }

        // CLUSTERING 모드에서는 기존 클러스터 centroid를 AI에 전달해 증분 클러스터링을 수행한다.
        if (bootstrapClustering) {
            clearAnalysisResults(store.getStoreId());
        }

        AnalyzeRequestPlan analyzeRequestPlan = buildAnalyzeRequest(
                request,
                reviews,
                analysisMode,
                existingClusters,
                store.getStoreId(),
                bootstrapClustering
        );
        AiAnalyzeResponse analyzeResponse =
                aiFastApiClient.analyze(store.getStoreId(), analyzeRequestPlan.request());
        saveAnalysisResults(reviews, analyzeResponse);

        int reportReviewCount = analyzeRequestPlan.reportReviewCount();
        boolean needsRecluster = false;

        if (analysisMode == StoreAnalysisMode.CLUSTERING) {
            needsRecluster = !bootstrapClustering
                    && extractNoiseRatio(analyzeResponse) > NOISE_RATIO_THRESHOLD;
            if (needsRecluster) {
                // noise 비율이 높으면 전체 리뷰를 대상으로 재클러스터링한다.
                List<Review> allReviews = reviewRepository.findAllByStoreId(store.getStoreId());
                analyzeResponse = performRecluster(store.getStoreId(), allReviews);
                reportReviewCount = allReviews.size();
            }
            // 클러스터 구조가 실제로 바뀐 경우(초기 분석 또는 재클러스터)에만 테이블을 갱신한다.
            // 증분 분석(Path A) 시에는 기존 cluster_id PK를 유지해 review_analysis_vector 참조를 보존한다.
            if (needsRecluster || existingClusters.isEmpty()) {
                Map<Integer, Integer> clusterIdMap = saveClusterResults(store, analyzeResponse.getClusterData());
                remapClusterIds(store.getStoreId(), clusterIdMap);
            }
        }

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
                .reviewCount(reportReviewCount)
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

    private record AnalyzeRequestPlan(AiAnalyzeRequest request, int reportReviewCount) {
    }

    /**
     * 특정 가게의 클러스터를 강제로 전면 재생성한다.
     * 미분석 리뷰 여부와 무관하게 전체 리뷰를 대상으로 HDBSCAN을 새로 수행하고
     * store_review_cluster와 store_ai_report를 갱신한다.
     *
     * review_analysis_detail(sentimentScore, keywords 등)은 클러스터링과 무관한 LLM 분석 결과이므로
     * 의도적으로 갱신하지 않는다. 리뷰 내용 자체가 바뀌지 않는 한 재분석할 필요가 없다.
     */
    @Transactional
    public ReportSummaryResponse reclusterStore(Integer storeId) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        List<Review> allReviews = reviewRepository.findAllByStoreId(store.getStoreId());
        if (allReviews.isEmpty()) {
            throw new BusinessException(ErrorCode.NO_REVIEWS);
        }

        AiAnalyzeResponse analyzeResponse = performRecluster(store.getStoreId(), allReviews);
        Map<Integer, Integer> clusterIdMap = saveClusterResults(store, analyzeResponse.getClusterData());
        remapClusterIds(store.getStoreId(), clusterIdMap);

        AiReportResponse reportResponse = aiFastApiClient.generateReport(
                store.getStoreId(),
                AiReportRequest.builder()
                        .analysisMode(StoreAnalysisMode.CLUSTERING)
                        .reportContext(analyzeResponse.getReportContext())
                        .build()
        );

        Integer lastAnalyzedReviewId = allReviews.stream()
                .map(Review::getReviewId)
                .max(Comparator.naturalOrder())
                .orElse(0);

        StoreAiReport storeAiReport = StoreAiReport.builder()
                .store(store)
                .analysisMode(StoreAnalysisMode.CLUSTERING)
                .reviewCount(allReviews.size())
                .lastAnalyzedReviewId(lastAnalyzedReviewId)
                .build();
        storeAiReport.updateReports(
                ownerlessMap(reportResponse.getConsumerResult()),
                ownerlessMap(reportResponse.getOwnerResult())
        );
        StoreAiReport saved = storeAiReportRepository.save(storeAiReport);

        return ReportSummaryResponse.builder()
                .storeId(store.getStoreId())
                .reportId(saved.getReportId())
                .analysisMode(StoreAnalysisMode.CLUSTERING)
                .analyzedReviewCount(allReviews.size())
                .lastAnalyzedReviewId(lastAnalyzedReviewId)
                .build();
    }

    private AnalyzeRequestPlan buildAnalyzeRequest(
            ReportGenerateRequest request,
            List<Review> reviews,
            StoreAnalysisMode analysisMode,
            List<AiAnalyzeRequest.ClusterPayload> existingClusters,
            Integer storeId,
            boolean forceRecluster
    ) {
        List<AiAnalyzeRequest.ReviewPayload> reviewPayloads = reviews.stream()
                .map(review -> AiAnalyzeRequest.ReviewPayload.builder()
                        .reviewId(review.getReviewId())
                        .content(review.getReviewContent())
                        .build())
                .toList();

        // 증분 클러스터링 시 기존 리뷰 분석 데이터를 AI에 전달해
        // reportContext가 전체 리뷰를 반영하도록 한다.
        List<Map<String, Object>> existingAnalyzedReviews = List.of();
        if (analysisMode == StoreAnalysisMode.CLUSTERING && !existingClusters.isEmpty() && !forceRecluster) {
            existingAnalyzedReviews = buildExistingAnalyzedReviews(storeId, reviews);
        }

        AiAnalyzeRequest analyzeRequest = AiAnalyzeRequest.builder()
                .analysisMode(analysisMode)
                .forceRecluster(request.isForceRecluster() || forceRecluster)
                .includeEmbeddings(analysisMode == StoreAnalysisMode.CLUSTERING)
                .includeDebugPreview(request.isIncludeDebugPreview())
                .reviews(reviewPayloads)
                .clusters(existingClusters)
                .existingAnalyzedReviews(existingAnalyzedReviews)
                .build();
        return new AnalyzeRequestPlan(analyzeRequest, reviews.size() + existingAnalyzedReviews.size());
    }

    /**
     * 이미 분석된 리뷰의 LLM 결과와 클러스터 ID를 조합해
     * AI 증분 분석 요청의 existingAnalyzedReviews 페이로드를 구성한다.
     */
    private List<Map<String, Object>> buildExistingAnalyzedReviews(Integer storeId, List<Review> newReviews) {
        Set<Integer> newReviewIds = newReviews.stream()
                .map(Review::getReviewId)
                .collect(Collectors.toSet());

        Map<Integer, Integer> clusterByReviewId = reviewAnalysisVectorRepository.findAllByStoreId(storeId).stream()
                .collect(Collectors.toMap(
                        ReviewAnalysisVector::getReviewId,
                        v -> v.getClusterId() != null ? v.getClusterId() : -1,
                        (a, b) -> a
                ));

        List<Map<String, Object>> result = new ArrayList<>();
        for (ReviewAnalysisDetail detail : reviewAnalysisDetailRepository.findAllByStoreId(storeId)) {
            Integer reviewId = detail.getReview().getReviewId();
            if (newReviewIds.contains(reviewId)) {
                continue; // 이번에 새로 분석하는 리뷰는 제외
            }
            Map<String, Object> d = detail.getResult();
            if (d == null) {
                continue;
            }
            Integer clusterId = clusterByReviewId.getOrDefault(reviewId, -1);
            Object rawKeywords = d.get("positiveKeywords");
            Object rawThemes = d.get("themeTags");
            result.add(Map.of(
                    "reviewId", reviewId,
                    "content", detail.getReview().getReviewContent(),
                    "sentimentScore", d.getOrDefault("sentimentScore", 0.0),
                    "positiveKeywords", rawKeywords instanceof List ? rawKeywords : List.of(),
                    "themeTags", rawThemes instanceof List ? rawThemes : List.of(),
                    "clusterId", clusterId
            ));
        }
        return result;
    }

    /**
     * forceRecluster=true로 AI를 호출해 전체 리뷰를 재클러스터링한다.
     * review_analysis_vector.cluster_id를 새 결과로 일괄 갱신한다.
     */
    private AiAnalyzeResponse performRecluster(Integer storeId, List<Review> reviews) {
        List<AiAnalyzeRequest.ReviewPayload> payloads = reviews.stream()
                .map(r -> AiAnalyzeRequest.ReviewPayload.builder()
                        .reviewId(r.getReviewId())
                        .content(r.getReviewContent())
                        .build())
                .toList();

        AiAnalyzeRequest reclusterRequest = AiAnalyzeRequest.builder()
                .analysisMode(StoreAnalysisMode.CLUSTERING)
                .forceRecluster(true)
                .includeEmbeddings(true)
                .includeDebugPreview(false)
                .reviews(payloads)
                .clusters(List.of())
                .build();

        AiAnalyzeResponse response = aiFastApiClient.analyze(storeId, reclusterRequest);
        updateClusterIds(storeId, response);
        return response;
    }

    /**
     * AI 재클러스터 결과로 review_analysis_vector.cluster_id를 일괄 갱신한다.
     */
    private void updateClusterIds(Integer storeId, AiAnalyzeResponse analyzeResponse) {
        if (analyzeResponse.getVectorData() == null) {
            return;
        }

        Map<Integer, Integer> clusterByReviewId = analyzeResponse.getVectorData().stream()
                .filter(v -> v.getReviewId() != null && v.getClusterId() != null)
                .collect(Collectors.toMap(
                        AiAnalyzeResponse.VectorDataItem::getReviewId,
                        AiAnalyzeResponse.VectorDataItem::getClusterId,
                        (a, b) -> a
                ));

        List<ReviewAnalysisVector> vectors = reviewAnalysisVectorRepository.findAllByStoreId(storeId);
        for (ReviewAnalysisVector vector : vectors) {
            Integer newClusterId = clusterByReviewId.get(vector.getReviewId());
            if (newClusterId != null) {
                vector.updateClusterId(newClusterId);
            }
        }
    }

    /**
     * store_review_cluster 테이블을 기존 레코드 삭제 후 새 클러스터 데이터로 재삽입한다.
     * centroid는 pgvector 타입이므로 native INSERT 쿼리를 사용한다.
     * 삽입 후 AI cluster ID → 새 PK 매핑을 반환한다.
     *
     * AI ID → PK 매핑은 삽입 순서(cluster_id ASC)와 조회 순서(ORDER BY cluster_id)가
     * 동일 트랜잭션 안에서 일치한다는 전제 하에 인덱스로 매핑한다.
     * 이 메서드는 internal endpoint에서만 호출되므로 동시 실행은 고려하지 않는다.
     */
    private Map<Integer, Integer> saveClusterResults(Store store, List<AiAnalyzeResponse.ClusterDataItem> clusterData) {
        storeReviewClusterRepository.deleteAllByStoreId(store.getStoreId());
        Map<Integer, Integer> aiIdToPkMap = new HashMap<>();
        if (clusterData == null || clusterData.isEmpty()) {
            return aiIdToPkMap;
        }

        // cluster_id 오름차순으로 정렬해서 삽입 순서와 조회 순서를 일치시킨다.
        List<AiAnalyzeResponse.ClusterDataItem> sorted = clusterData.stream()
                .filter(item -> item.getCentroid() != null && !item.getCentroid().isEmpty())
                .sorted(Comparator.comparingInt(item -> item.getClusterId() != null ? item.getClusterId() : 0))
                .toList();

        List<Integer> aiIds = new ArrayList<>();
        for (AiAnalyzeResponse.ClusterDataItem item : sorted) {
            String label = item.getClusterLabel() != null && !item.getClusterLabel().isBlank()
                    ? item.getClusterLabel() : "클러스터-" + item.getClusterId();
            storeReviewClusterRepository.insertWithCentroid(
                    store.getStoreId(),
                    label,
                    centroidToString(item.getCentroid())
            );
            aiIds.add(item.getClusterId() != null ? item.getClusterId() : 0);
        }

        // 삽입된 순서대로 새 PK를 조회해 AI ID → 새 PK 매핑을 구성한다.
        List<Integer> newPks = storeReviewClusterRepository.findClusterIdsByStoreIdOrderByClusterId(store.getStoreId());
        for (int i = 0; i < Math.min(aiIds.size(), newPks.size()); i++) {
            aiIdToPkMap.put(aiIds.get(i), newPks.get(i));
        }
        return aiIdToPkMap;
    }

    /**
     * saveClusterResults() 호출 후 review_analysis_vector.cluster_id를
     * AI 레이블에서 새로 부여된 store_review_cluster.cluster_id PK로 갱신한다.
     */
    private void remapClusterIds(Integer storeId, Map<Integer, Integer> aiIdToPkMap) {
        if (aiIdToPkMap.isEmpty()) {
            return;
        }
        List<ReviewAnalysisVector> vectors = reviewAnalysisVectorRepository.findAllByStoreId(storeId);
        for (ReviewAnalysisVector vector : vectors) {
            Integer newPk = aiIdToPkMap.get(vector.getClusterId());
            if (newPk != null) {
                vector.updateClusterId(newPk);
            }
        }
    }

    /**
     * DB에 저장된 클러스터 centroid를 읽어 AI 증분 분석 요청의 시드로 전달한다.
     */
    private List<AiAnalyzeRequest.ClusterPayload> loadExistingClusters(Integer storeId) {
        return storeReviewClusterRepository.findRawClusterDataByStoreId(storeId).stream()
                .map(row -> AiAnalyzeRequest.ClusterPayload.builder()
                        .clusterId(((Number) row[0]).intValue())
                        .clusterLabel((String) row[1])
                        .centroid(parseCentroid((String) row[2]))
                        .reviewCount(0)
                        .build())
                .toList();
    }

    private double extractNoiseRatio(AiAnalyzeResponse analyzeResponse) {
        Map<String, Object> meta = analyzeResponse.getClusteringMeta();
        if (meta == null) {
            return 0.0;
        }
        Object value = meta.get("noiseRatio");
        return value instanceof Number n ? n.doubleValue() : 0.0;
    }

    /** "[0.1,0.2,...]" 형태의 pgvector 텍스트를 List<Double>로 파싱한다. */
    private List<Double> parseCentroid(String centroidStr) {
        if (centroidStr == null || centroidStr.isBlank()) {
            return List.of();
        }
        String inner = centroidStr.strip().replaceAll("^\\[|]$", "");
        if (inner.isBlank()) {
            return List.of();
        }
        return Arrays.stream(inner.split(","))
                .map(String::strip)
                .map(Double::parseDouble)
                .toList();
    }

    /** List<Double> → "[0.1,0.2,...]" pgvector 리터럴 변환 */
    private String centroidToString(List<Double> centroid) {
        return "[" + centroid.stream()
                .map(String::valueOf)
                .collect(Collectors.joining(",")) + "]";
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

    private boolean shouldBootstrapClustering(
            Store store,
            StoreAnalysisMode analysisMode,
            List<AiAnalyzeRequest.ClusterPayload> existingClusters
    ) {
        return analysisMode == StoreAnalysisMode.CLUSTERING
                && store.getStoreAnalysisMode() == StoreAnalysisMode.LIGHT
                && existingClusters.isEmpty();
    }

    private void clearAnalysisResults(Integer storeId) {
        reviewAnalysisDetailRepository.deleteAllByStoreId(storeId);
        reviewAnalysisVectorRepository.deleteAllByStoreId(storeId);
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
                        .clusterId(item.getClusterId() == null ? -1 : item.getClusterId())
                        .build());
            }
        }

        reviewAnalysisDetailRepository.saveAll(details);
        reviewAnalysisVectorRepository.saveAll(vectors);

        // embedding이 있으면 native UPDATE로 저장 (pgvector는 JPA 직접 쓰기 불가)
        if (analyzeResponse.getVectorData() != null) {
            for (AiAnalyzeResponse.VectorDataItem item : analyzeResponse.getVectorData()) {
                if (item.getEmbedding() == null || item.getEmbedding().isEmpty()) {
                    continue;
                }
                if (!reviewById.containsKey(item.getReviewId())) {
                    continue;
                }
                reviewAnalysisVectorRepository.updateEmbedding(
                        item.getReviewId(),
                        centroidToString(item.getEmbedding())
                );
            }
        }
    }

    private List<Map<String, Object>> extractReviewResults(AiAnalyzeResponse analyzeResponse) {
        // AI가 반환한 reviewDetails를 우선 사용한다 (sentimentScore, positiveKeywords, themeTags 포함).
        List<Map<String, Object>> reviewDetails = analyzeResponse.getReviewDetails();
        if (reviewDetails != null && !reviewDetails.isEmpty()) {
            return reviewDetails;
        }

        // reviewDetails가 없으면 vectorData 기반 최소 정보로 저장한다.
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
