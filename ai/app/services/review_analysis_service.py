import json
import logging
from collections import Counter

from app.core.config import settings
from app.schemas.review_analysis import (
    AiInsight,
    BalanceData,
    BalanceMetric,
    BatchAnalyzeRequest,
    BatchAnalyzeResponse,
    ClusterDataItem,
    ClusteringMeta,
    ConsumerResult,
    DebugClusterPreviewItem,
    DebugPreview,
    FeedbackResult,
    KeywordRankingItem,
    OwnerResult,
    PositiveTagItem,
    ReportContext,
    ReviewPayload,
    VectorDataItem,
)
from app.services.clustering.clustering_service import ClusteringService
from app.services.clustering.report_context_service import ClusteringReportContextService
from app.services.light.light_analysis_client import LightAnalysisClient
from app.services.light.light_analysis_service import LightAnalysisService
from app.services.llm_response_utils import normalize_text_list, parse_json_response
from app.services.sentiment_service import SentimentService


logger = logging.getLogger(__name__)


class ReviewAnalysisService:
    CATEGORY_LABELS = {
        "taste": "맛",
        "portion": "양",
        "hygiene": "위생",
        "service": "서비스",
        "delivery": "배달",
    }

    def __init__(self) -> None:
        self.sentiment_service = SentimentService()
        self.light_analysis_client = LightAnalysisClient()
        self.light_analysis_service = LightAnalysisService()
        self.clustering_service = ClusteringService()
        self.clustering_report_service = ClusteringReportContextService()

    def run_batch(self, request: BatchAnalyzeRequest) -> BatchAnalyzeResponse:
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
        analysis_result = self.light_analysis_service.analyze_batch(review_hints)
        analyzed = analysis_result["reviews"]
        owner_result = self._build_owner_result(analyzed=analyzed)
        keyword_ranking = self._build_keyword_ranking(analyzed)
        theme_tags = self._build_theme_tags(analyzed)
        consumer_result = ConsumerResult(
            overallSummary=analysis_result["consumer_summary"],
            keywordRanking=keyword_ranking,
            themeTags=theme_tags,
            topPositiveTags=self._build_top_positive_tags(keyword_ranking),
            situationTags=theme_tags,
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
        # 클러스터링과 감성 분석 결과를 하나의 응답 모델로 합친다.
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
        analyzed = self._apply_cluster_ids(
            analysis_result["reviews"],
            clustering_result["vector_data"],
        )
        balance_metrics, _, _ = self._collect_owner_metrics(analyzed)
        report_context = self.clustering_report_service.build_report_context(
            analyzed_reviews=analyzed,
            cluster_data=clustering_result["cluster_data"],
        )
        return BatchAnalyzeResponse(
            analysisMode="CLUSTERING",
            vectorData=vector_data,
            clusterData=[ClusterDataItem(**item) for item in clustering_result["cluster_data"]],
            reportContext=ReportContext(
                balanceMetrics=balance_metrics,
                patterns=report_context["patterns"],
            ),
            clusteringMeta=ClusteringMeta(noiseRatio=clustering_result["noise_ratio"]),
            debug=self._build_debug_preview(
                reviews=reviews,
                vector_data=raw_vector_data,
                cluster_data=clustering_result["cluster_data"],
                include_debug_preview=include_debug_preview,
            ),
        )

    def _build_review_hint(self, review: ReviewPayload) -> dict:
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
        if include_embeddings:
            return vector_data
        return [
            {
                "reviewId": item["reviewId"],
                "clusterId": item["clusterId"],
                "clusterIds": item.get("clusterIds", []),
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
        if not include_debug_preview:
            return None

        # 같은 리뷰가 여러 군집에 걸칠 수 있어서 clusterIds 기준으로 샘플을 모은다.
        review_text_by_id = {review.reviewId: review.content for review in reviews}
        sample_reviews_by_cluster: dict[int, list[str]] = {}

        for item in vector_data:
            review_text = review_text_by_id.get(item["reviewId"])
            if not review_text:
                continue

            for cluster_id in item.get("clusterIds", []):
                sample_reviews = sample_reviews_by_cluster.setdefault(cluster_id, [])
                if len(sample_reviews) >= 3:
                    continue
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

    def _build_owner_result(self, *, analyzed: list[dict]) -> OwnerResult:
        balance_metrics, low_mention_cats, avg_sentiment = self._collect_owner_metrics(analyzed)
        summary = self._build_owner_summary(balance_metrics, len(analyzed))
        fallback_action_items = self._build_default_action_items(balance_metrics, low_mention_cats)
        fallback_low_mention_tips = self._build_low_mention_tips(low_mention_cats)
        # LLM 조언이 실패해도 기본 액션 아이템으로 결과를 유지한다.
        owner_insight = self._build_owner_insight_with_llm(
            summary=summary,
            balance_metrics=balance_metrics,
            low_mention_cats=low_mention_cats,
            fallback_action_items=fallback_action_items,
            fallback_low_mention_tips=fallback_low_mention_tips,
        )

        return OwnerResult(
            sentimentAvg=avg_sentiment,
            balanceMetrics=balance_metrics,
            feedback=FeedbackResult(
                summary=summary,
                lowMentionCats=low_mention_cats,
                actionItems=self._slice_text_items(owner_insight["action_items"]),
            ),
            balanceData=self._build_balance_data(balance_metrics),
            aiInsight=AiInsight(
                summaryText=summary,
                lowMentionTips=self._slice_text_items(owner_insight["low_mention_tips"]),
                improvementPoints=self._slice_text_items(owner_insight["action_items"]),
            ),
        )

    def _build_balance_data(self, balance_metrics: list[BalanceMetric]) -> BalanceData:
        return BalanceData(
            radarLabels=[self.CATEGORY_LABELS[metric.category] for metric in balance_metrics],
            negativeRatePercents=[int(round(metric.negativeReviewRate * 100)) for metric in balance_metrics],
            mentionSharePercents=[int(round(metric.mentionShare * 100)) for metric in balance_metrics],
            mentionReviewCounts=[metric.mentionReviewCount for metric in balance_metrics],
            statusLabels=[metric.statusLabel for metric in balance_metrics],
        )

    def _collect_owner_metrics(
        self,
        analyzed: list[dict],
    ) -> tuple[list[BalanceMetric], list[str], float]:
        total_review_count = max(len(analyzed), 1)
        mention_review_count = Counter()
        positive_review_count = Counter()
        negative_review_count = Counter()
        sentiment_scores: list[float] = []

        for result in analyzed:
            sentiment_scores.append(result["sentiment_score"])
            for category, stats in result["categories"].items():
                positive = int(stats["positive_count"]) > 0
                negative = int(stats["negative_count"]) > 0
                mentioned = bool(stats["mentioned"]) or positive or negative

                if mentioned:
                    mention_review_count[category] += 1
                if positive:
                    positive_review_count[category] += 1
                if negative:
                    negative_review_count[category] += 1

        balance_metrics: list[BalanceMetric] = []
        for category in self.CATEGORY_LABELS:
            mention_count = mention_review_count[category]
            positive_count = positive_review_count[category]
            negative_count = negative_review_count[category]
            positive_rate = 0.0 if mention_count == 0 else positive_count / mention_count
            negative_rate = 0.0 if mention_count == 0 else negative_count / mention_count
            mention_share = mention_count / total_review_count

            balance_metrics.append(
                BalanceMetric(
                    category=category,
                    mentionReviewCount=mention_count,
                    positiveReviewCount=positive_count,
                    negativeReviewCount=negative_count,
                    positiveReviewRate=round(positive_rate, 3),
                    negativeReviewRate=round(negative_rate, 3),
                    mentionShare=round(mention_share, 3),
                    statusLabel=self._build_status_label(mention_count, negative_rate),
                )
            )

        low_mention_cats = self._find_low_mention_categories(balance_metrics)
        avg_sentiment = round(sum(sentiment_scores) / len(sentiment_scores), 3) if sentiment_scores else 0.0
        return balance_metrics, low_mention_cats, avg_sentiment

    def _build_status_label(self, mention_count: int, negative_rate: float) -> str:
        if mention_count == 0:
            return "데이터 부족"
        if negative_rate >= 0.7:
            return "개선 필요"
        if negative_rate >= 0.4:
            return "주의 필요"
        if negative_rate >= 0.2:
            return "보통"
        return "양호"

    def _build_owner_summary(
        self,
        balance_metrics: list[BalanceMetric],
        total_review_count: int,
    ) -> str:
        positive_metrics = sorted(
            [metric for metric in balance_metrics if metric.mentionReviewCount > 0],
            key=lambda metric: (metric.positiveReviewRate * metric.mentionShare, metric.mentionReviewCount),
            reverse=True,
        )
        negative_metrics = sorted(
            [metric for metric in balance_metrics if metric.negativeReviewCount > 0],
            key=lambda metric: (metric.negativeReviewRate * metric.mentionShare, metric.negativeReviewCount),
            reverse=True,
        )

        segments: list[str] = []
        if positive_metrics:
            top = positive_metrics[0]
            segments.append(
                f"{self.CATEGORY_LABELS[top.category]}에 대한 반응은 전반적으로 좋은 편입니다. "
                f"언급된 리뷰 {top.mentionReviewCount}개 중 {top.positiveReviewCount}개가 긍정적이었습니다"
            )
        if negative_metrics:
            top = negative_metrics[0]
            segments.append(
                f"{self.CATEGORY_LABELS[top.category]}은 언급된 리뷰 {top.mentionReviewCount}개 중 "
                f"{top.negativeReviewCount}개에서 아쉬움이 있었습니다"
            )
        if not segments:
            return f"이번 분석은 리뷰 {total_review_count}개를 기준으로 정리했습니다."
        return ". ".join(segments) + f". 이번 분석은 리뷰 {total_review_count}개를 기준으로 정리했습니다."

    def _apply_cluster_ids(
        self,
        analyzed: list[dict],
        vector_data: list[dict],
    ) -> list[dict]:
        # 후속 리포트 단계에서 바로 쓰도록 분석 결과에 군집 정보를 덧붙인다.
        cluster_by_review_id = {item["reviewId"]: item["clusterId"] for item in vector_data}
        cluster_ids_by_review_id = {item["reviewId"]: item.get("clusterIds", []) for item in vector_data}
        for item in analyzed:
            item["cluster_id"] = cluster_by_review_id.get(item["review_id"], -1)
            item["cluster_ids"] = cluster_ids_by_review_id.get(item["review_id"], [])
        return analyzed

    def _build_keyword_ranking(self, analyzed: list[dict]) -> list[KeywordRankingItem]:
        keyword_counter = Counter()
        negative_keywords = {"배달늦음", "식음", "짠맛", "간셈"}
        for result in analyzed:
            if result["sentiment_score"] <= 0:
                continue
            keyword_counter.update(
                {
                    tag: count
                    for tag, count in result["positive_keywords"].items()
                    if tag not in negative_keywords
                }
            )
        return [
            KeywordRankingItem(tag=tag, frequency=freq)
            for tag, freq in keyword_counter.most_common(5)
        ]

    def _build_theme_tags(self, analyzed: list[dict]) -> list[str]:
        theme_counter = Counter()
        for result in analyzed:
            if result["sentiment_score"] <= 0:
                continue
            theme_counter.update(result["theme_tags"])
        return [tag for tag, _ in theme_counter.most_common(3)]

    def _build_top_positive_tags(self, keyword_ranking: list[KeywordRankingItem]) -> list[PositiveTagItem]:
        return [
            PositiveTagItem(
                name=item.tag if str(item.tag).startswith("#") else f"#{item.tag}",
                freq=item.frequency,
            )
            for item in keyword_ranking[:5]
        ]

    def _find_low_mention_categories(self, balance_metrics: list[BalanceMetric]) -> list[str]:
        return [
            metric.category
            for metric in balance_metrics
            if metric.mentionReviewCount == 0 or metric.mentionShare < settings.low_mention_ratio
        ]

    def _build_default_action_items(
        self,
        balance_metrics: list[BalanceMetric],
        low_mention_cats: list[str],
    ) -> list[str]:
        items: list[str] = []
        for metric in sorted(
            [item for item in balance_metrics if item.negativeReviewCount > 0],
            key=lambda item: (item.negativeReviewRate, item.mentionReviewCount),
            reverse=True,
        )[:2]:
            if metric.category == "delivery":
                items.append("배달 지연과 음식 온도 저하 여부를 우선 점검하세요.")
            elif metric.category == "taste":
                items.append("간 세기와 맛 편차가 없는지 조리 기준을 다시 점검하세요.")
            elif metric.category == "service":
                items.append("응대 속도와 요청 반영 경험이 잘 전달되는지 점검하세요.")
            else:
                items.append(f"{self.CATEGORY_LABELS[metric.category]} 관련 운영 품질을 다시 점검하세요.")

        for category in low_mention_cats:
            items.append(
                f"{self.CATEGORY_LABELS[category]} 관련 리뷰가 더 쌓일 수 있도록 주문 후 안내 문구를 보강하세요."
            )

        if not items:
            items.append("현재 강점이 유지되도록 운영 품질을 지속적으로 점검하세요.")
        return items

    def _build_low_mention_tips(self, low_mention_cats: list[str]) -> list[str]:
        tip_map = {
            "taste": "맛 관련 만족 경험이 드러날 수 있도록 대표 메뉴 안내 문구를 보강해보세요.",
            "portion": "양 관련 만족 경험이 드러날 수 있도록 주문 후 안내 문구를 보강해보세요.",
            "hygiene": "포장 상태나 청결 관련 만족 경험을 자연스럽게 리뷰로 유도해보세요.",
            "service": "친절한 응대나 요청 반영 경험에 대한 언급을 유도해보세요.",
            "delivery": "도착 시간, 음식 온도, 포장 상태 관련 리뷰를 유도해보세요.",
        }
        return [tip_map[category] for category in low_mention_cats if category in tip_map]

    def _build_owner_insight_with_llm(
        self,
        *,
        summary: str,
        balance_metrics: list[BalanceMetric],
        low_mention_cats: list[str],
        fallback_action_items: list[str],
        fallback_low_mention_tips: list[str],
    ) -> dict:
        if not settings.llm_api_key:
            return {
                "action_items": fallback_action_items,
                "low_mention_tips": fallback_low_mention_tips,
            }

        try:
            content = self.light_analysis_client.call(
                developer_prompt=self._build_owner_insight_developer_prompt(),
                user_prompt=self._build_owner_insight_user_prompt(
                    summary=summary,
                    balance_metrics=balance_metrics,
                    low_mention_cats=low_mention_cats,
                ),
            )
            parsed = parse_json_response(content)
            action_items = normalize_text_list(parsed.get("actionItems", []))
            low_mention_tips = normalize_text_list(parsed.get("lowMentionTips", []))
            return {
                "action_items": action_items or fallback_action_items,
                "low_mention_tips": low_mention_tips or fallback_low_mention_tips,
            }
        except Exception as exc:
            logger.warning("점주용 조언 LLM 생성 실패, fallback 사용 reason=%s", exc)
            return {
                "action_items": fallback_action_items,
                "low_mention_tips": fallback_low_mention_tips,
            }

    def _slice_text_items(self, items: list[str], limit: int = 5) -> list[str]:
        return items[:limit]

    def _build_owner_insight_developer_prompt(self) -> str:
        return (
            "너는 점주용 리뷰 분석 조언 문구 생성기다. "
            "입력으로 받은 summary, balanceMetrics, lowMentionCategories를 바탕으로 "
            "자연스럽고 구체적인 actionItems와 lowMentionTips를 JSON으로만 반환하라. "
            "같은 문장 패턴을 반복하지 말고, '주문 후 안내 문구를 보강하세요' 같은 뻔한 문장은 피하라. "
            "점주가 바로 실행할 수 있는 짧고 자연스러운 한국어 문장으로 작성하라."
        )

    def _build_owner_insight_user_prompt(
        self,
        *,
        summary: str,
        balance_metrics: list[BalanceMetric],
        low_mention_cats: list[str],
    ) -> str:
        payload = {
            "summary": summary,
            "balanceMetrics": [
                {
                    "category": metric.category,
                    "mentionReviewCount": metric.mentionReviewCount,
                    "positiveReviewCount": metric.positiveReviewCount,
                    "negativeReviewCount": metric.negativeReviewCount,
                    "negativeReviewRate": metric.negativeReviewRate,
                    "statusLabel": metric.statusLabel,
                }
                for metric in balance_metrics
            ],
            "lowMentionCategories": low_mention_cats,
            "responseSchema": {
                "actionItems": ["배달 피크 시간대 운영을 다시 점검해보세요."],
                "lowMentionTips": ["양에 대한 만족 경험이 자연스럽게 드러나도록 리뷰를 유도해보세요."],
            },
        }
        return json.dumps(payload, ensure_ascii=False)
