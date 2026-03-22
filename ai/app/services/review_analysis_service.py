from collections import Counter

from app.core.config import settings
from app.schemas.review_analysis import (
    BalanceMetric,
    BatchAnalyzeRequest,
    BatchAnalyzeResponse,
    ClusteringMeta,
    ConsumerResult,
    FeedbackResult,
    KeywordRankingItem,
    OwnerResult,
    ReviewPayload,
    VectorDataItem,
)
from app.services.light_analysis_service import LightAnalysisService
from app.services.sentiment_service import SentimentService


class ReviewAnalysisService:
    # 카테고리 라벨 정의
    CATEGORY_LABELS = {
        "taste": "맛",
        "portion": "양",
        "hygiene": "위생",
        "service": "서비스",
        "delivery": "배달",
    }

    def __init__(self) -> None:
        self.sentiment_service = SentimentService()
        self.light_analysis_service = LightAnalysisService()

    def run_batch(self, request: BatchAnalyzeRequest) -> BatchAnalyzeResponse:
        # 배치 분석 전체 흐름 실행 메서드
        target_reviews = self._resolve_target_reviews(request)
        total_review_count = request.totalReviewCount or len(target_reviews)
        analysis_mode = (
            "CLUSTERING"
            if total_review_count >= settings.review_threshold_for_clustering
            else "LIGHT"
        )

        review_hints = [self._build_review_hint(review) for review in target_reviews]
        light_result = self.light_analysis_service.analyze_batch(review_hints)
        analyzed = light_result["reviews"]

        owner_result = self._build_owner_result(
            analyzed=analyzed,
            total_review_count=total_review_count,
            owner_summary=light_result["owner_summary"],
        )
        consumer_result = self._build_consumer_result(
            analyzed=analyzed,
            consumer_summary=light_result["consumer_summary"],
        )

        vector_data: list[VectorDataItem] = []
        if analysis_mode == "CLUSTERING":
            vector_data = []

        return BatchAnalyzeResponse(
            analysisMode=analysis_mode,
            vectorData=vector_data,
            ownerResult=owner_result,
            consumerResult=consumer_result,
            clusteringMeta=ClusteringMeta(noiseRatio=0.0),
        )

    def _build_review_hint(self, review: ReviewPayload) -> dict:
        # 리뷰 힌트 생성 메서드
        return self.sentiment_service.analyze(
            review_id=review.reviewId,
            content=review.content,
            user_id=review.userId,
        )

    def _resolve_target_reviews(self, request: BatchAnalyzeRequest) -> list[ReviewPayload]:
        # 분석 대상 리뷰 확정 메서드
        return request.reviews

    def _build_owner_result(
        self,
        *,
        analyzed: list[dict],
        total_review_count: int,
        owner_summary: str,
    ) -> OwnerResult:
        # 점주용 집계 결과 생성 메서드
        category_positive = Counter()
        category_negative = Counter()
        category_mentions = Counter()
        category_score_sum = Counter()
        category_review_count = Counter()
        sentiment_scores: list[float] = []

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

        low_mention_cats = self._find_low_mention_categories(category_mentions, total_review_count)
        action_items = self._build_action_items(category_negative, low_mention_cats)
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
                actionItems=action_items,
            ),
        )

    def _build_consumer_result(
        self,
        *,
        analyzed: list[dict],
        consumer_summary: str,
    ) -> ConsumerResult:
        # 소비자용 집계 결과 생성 메서드
        keyword_counter = Counter()
        theme_counter = Counter()

        for result in analyzed:
            if result["sentiment_score"] > 0:
                keyword_counter.update(result["positive_keywords"])
            theme_counter.update(result["theme_tags"])

        keyword_ranking = [
            KeywordRankingItem(tag=tag, frequency=freq)
            for tag, freq in keyword_counter.most_common(5)
        ]
        theme_tags = [tag for tag, _ in theme_counter.most_common(3)]

        return ConsumerResult(
            overallSummary=consumer_summary,
            keywordRanking=keyword_ranking,
            themeTags=theme_tags,
        )

    def _find_low_mention_categories(
        self,
        category_mentions: Counter,
        total_review_count: int,
    ) -> list[str]:
        # 저빈도 카테고리 추출 메서드
        baseline = max(total_review_count, 1)
        return [
            category
            for category in self.CATEGORY_LABELS
            if category_mentions[category] == 0
            or (category_mentions[category] / baseline) < settings.low_mention_ratio
        ]

    def _build_action_items(
        self,
        category_negative: Counter,
        low_mention_cats: list[str],
    ) -> list[str]:
        # 점주용 액션 아이템 생성 메서드
        items: list[str] = []

        if category_negative["delivery"] > 0:
            items.append("배달 피크 시간대 예상 소요 시간을 재조정하고 보온 포장 상태를 함께 점검하세요.")
        if category_negative["taste"] > 0:
            items.append("짠맛이나 간 편차가 반복되면 조리 표준과 염도 옵션을 다시 정리하세요.")
        if category_negative["service"] > 0:
            items.append("응대 속도와 안내 문구를 정비해 고객이 체감하는 서비스 일관성을 높이세요.")

        for category in low_mention_cats:
            label = self.CATEGORY_LABELS[category]
            items.append(f"{label} 관련 리뷰를 유도할 수 있도록 주문 후 안내 문구나 리뷰 이벤트 문항을 보강하세요.")

        if not items:
            items.append("현재 강점을 유지할 수 있도록 핵심 운영 지표를 주 단위로 점검하세요.")
        return items[:5]
