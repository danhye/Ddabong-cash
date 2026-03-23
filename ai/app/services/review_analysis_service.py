from collections import Counter

from app.core.config import settings
from app.schemas.review_analysis import (
    BalanceMetric,
    BatchAnalyzeRequest,
    BatchAnalyzeResponse,
    ClusteringMeta,
    ConsumerResult,
    DebugClusterPreviewItem,
    DebugPreview,
    FeedbackResult,
    OwnerResult,
    ReviewPayload,
    VectorDataItem,
)
from app.services.clustering.clustering_service import ClusteringService
from app.services.clustering.report_service import ClusteringReportService
from app.services.light.light_analysis_service import LightAnalysisService
from app.services.sentiment_service import SentimentService


class ReviewAnalysisService:
    CATEGORY_LABELS = {
        "taste": "맛",
        "portion": "양",
        "hygiene": "위생",
        "service": "서비스",
        "delivery": "배달",
    }

    def __init__(self) -> None:
        # 하위 서비스 초기화
        self.sentiment_service = SentimentService()
        self.light_analysis_service = LightAnalysisService()
        self.clustering_service = ClusteringService()
        self.clustering_report_service = ClusteringReportService()

    def run_batch(self, request: BatchAnalyzeRequest) -> BatchAnalyzeResponse:
        # 배치 리뷰 분석 실행 메서드
        review_hints = [self._build_review_hint(review) for review in request.reviews]
        if request.analysisMode == "LIGHT":
            return self._run_light_mode(review_hints)
        return self._run_clustering_mode(
            reviews=request.reviews,
            review_hints=review_hints,
            existing_clusters=request.clusters,
            force_recluster=request.forceRecluster,
            include_embeddings=request.includeEmbeddings,
            include_debug_preview=request.includeDebugPreview,
        )

    def _run_light_mode(self, review_hints: list[dict]) -> BatchAnalyzeResponse:
        # LIGHT 분석 실행 메서드
        analysis_result = self.light_analysis_service.analyze_batch(review_hints)
        analyzed = analysis_result["reviews"]
        owner_result = self._build_owner_result(
            analyzed=analyzed,
            owner_summary=analysis_result["owner_summary"],
        )
        consumer_result = ConsumerResult(
            overallSummary=analysis_result["consumer_summary"],
            keywordRanking=self._build_keyword_ranking(analyzed),
            themeTags=self._build_theme_tags(analyzed),
        )
        return BatchAnalyzeResponse(
            analysisMode="LIGHT",
            vectorData=[],
            clusterData=[],
            ownerResult=owner_result,
            consumerResult=consumer_result,
            clusteringMeta=ClusteringMeta(noiseRatio=0.0),
        )

    def _run_clustering_mode(
        self,
        *,
        reviews: list[ReviewPayload],
        review_hints: list[dict],
        existing_clusters: list,
        force_recluster: bool,
        include_embeddings: bool,
        include_debug_preview: bool,
    ) -> BatchAnalyzeResponse:
        # CLUSTERING 분석 실행 메서드
        clustering_result = self.clustering_service.analyze(
            review_hints=review_hints,
            existing_clusters=existing_clusters,
            force_recluster=force_recluster,
        )
        analysis_result = self.light_analysis_service._analyze_with_light_fallback(review_hints)
        raw_vector_data = self._prepare_vector_data(
            clustering_result["vector_data"],
            include_embeddings=include_embeddings,
        )
        vector_data = [VectorDataItem(**item) for item in raw_vector_data]
        analyzed = self._apply_cluster_ids(analysis_result["reviews"], vector_data)
        cluster_report = self.clustering_report_service.build(
            analyzed_reviews=analyzed,
            cluster_data=clustering_result["cluster_data"],
        )

        owner_result = self._build_owner_result(
            analyzed=analyzed,
            owner_summary=cluster_report["owner_summary"],
            action_items=cluster_report["action_items"],
        )
        consumer_result = ConsumerResult(
            overallSummary=cluster_report["consumer_summary"],
            keywordRanking=cluster_report["keyword_ranking"],
            themeTags=cluster_report["theme_tags"],
        )

        from app.schemas.review_analysis import ClusterDataItem

        return BatchAnalyzeResponse(
            analysisMode="CLUSTERING",
            vectorData=vector_data,
            clusterData=[ClusterDataItem(**item) for item in clustering_result["cluster_data"]],
            ownerResult=owner_result,
            consumerResult=consumer_result,
            clusteringMeta=ClusteringMeta(noiseRatio=clustering_result["noise_ratio"]),
            debug=self._build_debug_preview(
                reviews=reviews,
                vector_data=raw_vector_data,
                cluster_data=clustering_result["cluster_data"],
                include_debug_preview=include_debug_preview,
            ),
        )

    def _build_review_hint(self, review: ReviewPayload) -> dict:
        # 리뷰 힌트 생성 메서드
        return self.sentiment_service.analyze(
            review_id=review.reviewId,
            content=review.content,
        )

    def _prepare_vector_data(
        self,
        vector_data: list[dict],
        *,
        include_embeddings: bool,
    ) -> list[dict]:
        # 벡터 응답 구성 메서드
        if include_embeddings:
            return vector_data
        return [
            {
                "reviewId": item["reviewId"],
                "clusterId": item["clusterId"],
            }
            for item in vector_data
        ]

    def _build_debug_preview(
        self,
        *,
        reviews: list[ReviewPayload],
        vector_data: list[dict],
        cluster_data: list[dict],
        include_debug_preview: bool,
    ) -> DebugPreview | None:
        # 디버그 미리보기 생성 메서드
        if not include_debug_preview:
            return None

        review_text_by_id = {review.reviewId: review.content for review in reviews}
        sample_reviews_by_cluster: dict[int, list[str]] = {}

        for item in vector_data:
            cluster_id = item["clusterId"]
            if cluster_id == -1:
                continue
            sample_reviews = sample_reviews_by_cluster.setdefault(cluster_id, [])
            if len(sample_reviews) >= 3:
                continue
            review_text = review_text_by_id.get(item["reviewId"])
            if review_text:
                sample_reviews.append(review_text)

        preview_items = [
            DebugClusterPreviewItem(
                clusterId=cluster["clusterId"],
                clusterLabel=cluster["clusterLabel"],
                reviewCount=cluster["reviewCount"],
                sampleReviews=sample_reviews_by_cluster.get(cluster["clusterId"], []),
            )
            for cluster in cluster_data
        ]
        return DebugPreview(clusterPreview=preview_items)

    def _apply_cluster_ids(
        self,
        analyzed: list[dict],
        vector_data: list[VectorDataItem],
    ) -> list[dict]:
        # 클러스터 ID 반영 메서드
        cluster_by_review_id = {item.reviewId: item.clusterId for item in vector_data}
        for item in analyzed:
            item["cluster_id"] = cluster_by_review_id.get(item["review_id"], -1)
        return analyzed

    def _build_owner_result(
        self,
        *,
        analyzed: list[dict],
        owner_summary: str,
        action_items: list[str] | None = None,
    ) -> OwnerResult:
        # 점주 결과 생성 메서드
        category_positive = Counter()
        category_negative = Counter()
        category_mentions = Counter()
        category_score_sum = Counter()
        category_review_count = Counter()
        sentiment_scores: list[float] = []

        # 카테고리별 지표 집계
        for result in analyzed:
            sentiment_scores.append(result["sentiment_score"])
            for category, stats in result["categories"].items():
                pos = int(stats["positive_count"])
                neg = int(stats["negative_count"])
                category_positive[category] += pos
                category_negative[category] += neg
                if stats["mentioned"]:
                    category_mentions[category] += pos + neg
                    category_score_sum[category] += float(stats["score"])
                    category_review_count[category] += 1

        # balance metric 생성
        balance_metrics: list[BalanceMetric] = []
        for category in self.CATEGORY_LABELS:
            review_count = category_review_count[category]
            avg_score = 0.0 if review_count == 0 else category_score_sum[category] / review_count
            balance_metrics.append(
                BalanceMetric(
                    category=category,
                    positiveCount=category_positive[category],
                    negativeCount=category_negative[category],
                    score=round(avg_score, 2),
                )
            )

        low_mention_cats = self._find_low_mention_categories(category_mentions, len(analyzed))
        final_action_items = action_items or self._build_default_action_items(
            category_negative,
            low_mention_cats,
        )
        avg_sentiment = (
            round(sum(sentiment_scores) / len(sentiment_scores), 3)
            if sentiment_scores
            else 0.0
        )

        return OwnerResult(
            sentimentAvg=avg_sentiment,
            balanceMetrics=balance_metrics,
            feedback=FeedbackResult(
                summary=owner_summary,
                lowMentionCats=low_mention_cats,
                actionItems=final_action_items[:5],
            ),
        )

    def _build_keyword_ranking(self, analyzed: list[dict]):
        # 키워드 랭킹 생성 메서드
        from app.schemas.review_analysis import KeywordRankingItem

        keyword_counter = Counter()
        for result in analyzed:
            if result["sentiment_score"] > 0:
                keyword_counter.update(result["positive_keywords"])
        return [
            KeywordRankingItem(tag=tag, frequency=freq)
            for tag, freq in keyword_counter.most_common(5)
        ]

    def _build_theme_tags(self, analyzed: list[dict]) -> list[str]:
        # 테마 태그 생성 메서드
        theme_counter = Counter()
        for result in analyzed:
            theme_counter.update(result["theme_tags"])
        return [tag for tag, _ in theme_counter.most_common(3)]

    def _find_low_mention_categories(
        self,
        category_mentions: Counter,
        total_review_count: int,
    ) -> list[str]:
        # 저언급 카테고리 추출 메서드
        baseline = max(total_review_count, 1)
        return [
            category
            for category in self.CATEGORY_LABELS
            if category_mentions[category] == 0
            or (category_mentions[category] / baseline) < settings.low_mention_ratio
        ]

    def _build_default_action_items(
        self,
        category_negative: Counter,
        low_mention_cats: list[str],
    ) -> list[str]:
        # 기본 액션 아이템 생성 메서드
        items: list[str] = []
        if category_negative["delivery"] > 0:
            items.append("배달 지연이 반복되지 않도록 피크 시간 운영을 다시 점검하세요.")
        if category_negative["taste"] > 0:
            items.append("맛 편차가 반복되면 간과 조리 기준을 다시 정리하세요.")
        if category_negative["service"] > 0:
            items.append("응대 문구와 고객 안내 방식을 정비해 서비스 품질을 높이세요.")
        for category in low_mention_cats:
            label = self.CATEGORY_LABELS[category]
            items.append(f"{label} 관련 리뷰가 더 모이도록 주문 후 안내 문구를 보강하세요.")
        if not items:
            items.append("현재 강점이 유지되도록 운영 품질을 지속적으로 점검하세요.")
        return items
