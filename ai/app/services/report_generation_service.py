import json
import logging
from collections import Counter

from app.core.config import settings
from app.schemas.review_analysis import (
    AiInsight,
    BalanceData,
    BalanceMetric,
    ConsumerResult,
    FeedbackResult,
    KeywordRankingItem,
    OwnerResult,
    PositiveTagItem,
    ReportGenerateRequest,
    ReportGenerateResponse,
)
from app.services.light.light_analysis_client import LightAnalysisClient
from app.services.llm_response_utils import normalize_text_list, parse_json_response


logger = logging.getLogger(__name__)


class ReportGenerationService:
    CATEGORY_LABELS = {
        "taste": "맛",
        "portion": "양",
        "hygiene": "위생",
        "service": "서비스",
        "delivery": "배달",
    }

    def __init__(self) -> None:
        self.light_analysis_client = LightAnalysisClient()

    def generate(self, request: ReportGenerateRequest) -> ReportGenerateResponse:
        fallback_result = self._build_fallback_report(request)
        llm_result = self._build_safe_llm_result(request, fallback_result["low_mention_cats"])

        balance_metrics = request.reportContext.balanceMetrics or self._empty_balance_metrics()
        top_positive_tags = self._build_top_positive_tags(fallback_result["keyword_ranking"])

        # 기본 리포트를 바탕으로 LLM 결과를 필요한 곳에만 덮어쓴다.
        owner_summary = fallback_result["owner_summary"]
        improvement_points = self._slice_text_items(llm_result["action_items"]) or self._slice_text_items(
            fallback_result["action_items"]
        )
        low_mention_tips = self._slice_text_items(llm_result["low_mention_tips"]) or self._slice_text_items(
            fallback_result["low_mention_tips"]
        )
        consumer_summary = llm_result["consumer_summary"] or fallback_result["consumer_summary"]

        return ReportGenerateResponse(
            analysisMode=request.analysisMode,
            ownerResult=OwnerResult(
                sentimentAvg=fallback_result["sentiment_avg"],
                balanceMetrics=balance_metrics,
                feedback=FeedbackResult(
                    summary=owner_summary,
                    lowMentionCats=fallback_result["low_mention_cats"],
                    actionItems=improvement_points,
                ),
                balanceData=self._build_balance_data(balance_metrics),
                aiInsight=AiInsight(
                    summaryText=owner_summary,
                    lowMentionTips=low_mention_tips,
                    improvementPoints=improvement_points,
                ),
            ),
            consumerResult=ConsumerResult(
                overallSummary=consumer_summary,
                keywordRanking=fallback_result["keyword_ranking"],
                themeTags=fallback_result["theme_tags"],
                topPositiveTags=top_positive_tags,
                situationTags=fallback_result["theme_tags"],
            ),
        )

    def _build_safe_llm_result(
        self,
        request: ReportGenerateRequest,
        low_mention_cats: list[str],
    ) -> dict:
        try:
            return self._build_with_llm(request, low_mention_cats)
        except Exception as exc:
            logger.warning("리포트 LLM 생성 실패, fallback 사용 reason=%s", exc)
            return {
                "consumer_summary": "",
                "action_items": [],
                "low_mention_tips": [],
            }

    def _build_with_llm(self, request: ReportGenerateRequest, low_mention_cats: list[str]) -> dict:
        content = self.light_analysis_client.call(
            developer_prompt=self._build_developer_prompt(),
            user_prompt=self._build_user_prompt(request, low_mention_cats),
        )
        parsed = parse_json_response(content)
        consumer_summary = str(parsed.get("consumerSummary", "")).strip()
        action_items = normalize_text_list(parsed.get("actionItems", []))
        low_mention_tips = normalize_text_list(parsed.get("lowMentionTips", []))
        return {
            "consumer_summary": self._normalize_consumer_summary(consumer_summary),
            "action_items": action_items,
            "low_mention_tips": low_mention_tips,
        }

    def _slice_text_items(self, items: list[str], limit: int = 5) -> list[str]:
        return items[:limit]

    def _build_fallback_report(self, request: ReportGenerateRequest) -> dict:
        # LLM 응답이 비어도 화면을 구성할 수 있도록 기본 리포트를 먼저 만든다.
        patterns = sorted(
            request.reportContext.patterns,
            key=lambda item: item.reviewCount,
            reverse=True,
        )
        balance_metrics = request.reportContext.balanceMetrics or self._empty_balance_metrics()
        low_mention_cats = self._find_low_mention_categories(balance_metrics)
        keyword_counter = Counter()
        theme_counter = Counter()

        for pattern in patterns:
            keyword_counter.update(pattern.positiveKeywords)
            theme_counter.update(pattern.themeTags)

        keyword_ranking = [
            KeywordRankingItem(tag=tag, frequency=freq)
            for tag, freq in keyword_counter.most_common(5)
        ]
        theme_tags = [tag for tag, _ in theme_counter.most_common(3)]

        return {
            "owner_summary": self._build_owner_summary(balance_metrics, patterns),
            "consumer_summary": self._build_consumer_summary(patterns, keyword_ranking),
            "action_items": self._build_owner_action_items(balance_metrics, low_mention_cats),
            "low_mention_tips": self._build_low_mention_tips(low_mention_cats),
            "keyword_ranking": keyword_ranking,
            "theme_tags": theme_tags,
            "sentiment_avg": self._build_sentiment_avg(balance_metrics),
            "low_mention_cats": low_mention_cats,
        }

    def _build_owner_summary(self, balance_metrics: list[BalanceMetric], patterns: list) -> str:
        positive_metrics = sorted(
            [metric for metric in balance_metrics if metric.mentionReviewCount > 0],
            key=lambda metric: (metric.positiveReviewRate * metric.mentionShare, metric.mentionReviewCount),
            reverse=True,
        )
        negative_metrics = sorted(
            [metric for metric in balance_metrics if metric.negativeReviewCount > 0],
            key=lambda metric: (metric.negativeReviewRate * metric.mentionShare, metric.mentionReviewCount),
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
        if patterns:
            top_pattern = patterns[0]
            total_reviews = sum(pattern.reviewCount for pattern in patterns)
            segments.append(
                f"가장 많이 반복된 패턴은 {top_pattern.clusterLabel}이며 "
                f"분석된 리뷰 {total_reviews}개 중 {top_pattern.reviewCount}개에 나타났습니다"
            )
        if not segments:
            return "분석에 활용할 만한 리뷰 데이터가 아직 충분하지 않습니다."
        return ". ".join(segments) + "."

    def _build_owner_action_items(
        self,
        balance_metrics: list[BalanceMetric],
        low_mention_cats: list[str],
    ) -> list[str]:
        items: list[str] = []
        negative_metrics = sorted(
            [metric for metric in balance_metrics if metric.negativeReviewCount > 0],
            key=lambda metric: (metric.negativeReviewRate, metric.mentionReviewCount),
            reverse=True,
        )

        for metric in negative_metrics[:2]:
            if metric.category == "delivery":
                items.append("배달 지연이 반복되지 않도록 피크 시간대 운영과 음식 온도 관리를 점검해보세요.")
            elif metric.category == "taste":
                items.append("간 세기나 맛 편차가 없는지 조리 기준을 한 번 더 점검해보세요.")
            elif metric.category == "service":
                items.append("응대 속도와 요청 반영 경험이 잘 전달되는지 운영 흐름을 살펴보세요.")
            else:
                items.append(f"{self.CATEGORY_LABELS[metric.category]} 관련 운영 흐름을 한 번 점검해보세요.")

        for category in low_mention_cats:
            items.append(
                f"{self.CATEGORY_LABELS[category]}에 대한 만족 경험이 리뷰에 자연스럽게 드러날 수 있는 포인트를 점검해보세요."
            )

        if not items:
            items.append("현재 강점이 유지되도록 운영 품질을 꾸준히 점검해보세요.")
        return items[:5]

    def _build_consumer_summary(self, patterns: list, keyword_ranking: list[KeywordRankingItem]) -> str:
        if patterns:
            labels = [pattern.clusterLabel for pattern in patterns[:2]]
            return f"{', '.join(labels)} 관련 반응이 두드러지는 매장입니다."
        if keyword_ranking:
            labels = [item.tag for item in keyword_ranking[:2]]
            return f"{', '.join(labels)} 관련 만족도가 높은 매장입니다."
        return "전반적으로 긍정적인 반응이 모인 매장입니다."

    def _build_developer_prompt(self) -> str:
        return (
            "너는 한국어 리뷰 리포트 문구 생성기다. "
            "consumerSummary, actionItems, lowMentionTips를 JSON으로만 생성하라. "
            "consumerSummary는 소비자용 문장이라서 긍정적인 내용만 1~2문장으로 자연스럽게 작성한다. "
            "actionItems와 lowMentionTips는 점주가 바로 실행할 수 있는 자연스러운 한국어 문장으로 작성한다. "
            "같은 문장 패턴을 반복하지 말고, '주문 후 안내 문구를 보강하세요' 같은 뻔한 템플릿 표현은 피하라."
        )

    def _build_user_prompt(
        self,
        request: ReportGenerateRequest,
        low_mention_cats: list[str],
    ) -> str:
        pattern_lines: list[str] = []
        for pattern in request.reportContext.patterns:
            pattern_lines.append(
                json.dumps(
                    {
                        "clusterId": pattern.clusterId,
                        "clusterLabel": pattern.clusterLabel,
                        "reviewCount": pattern.reviewCount,
                        "sentimentAvg": pattern.sentimentAvg,
                        "positiveKeywords": pattern.positiveKeywords,
                        "themeTags": pattern.themeTags,
                        "sampleReviews": pattern.sampleReviews,
                    },
                    ensure_ascii=False,
                )
            )

        return (
            "다음 패턴 데이터를 바탕으로 consumerSummary, actionItems, lowMentionTips를 생성해줘.\n"
            "consumerSummary는 소비자에게 보여줄 문장이라서 긍정적인 내용만 자연스럽게 정리해줘.\n"
            "actionItems와 lowMentionTips는 점주가 바로 실행할 수 있는 자연스러운 문장으로 작성해줘.\n"
            f"lowMentionCategories: {json.dumps(low_mention_cats, ensure_ascii=False)}\n"
            f"patterns:\n{chr(10).join(pattern_lines)}"
        )

    def _empty_balance_metrics(self) -> list[BalanceMetric]:
        categories = ["taste", "portion", "hygiene", "service", "delivery"]
        return [
            BalanceMetric(
                category=category,
                mentionReviewCount=0,
                positiveReviewCount=0,
                negativeReviewCount=0,
                positiveReviewRate=0.0,
                negativeReviewRate=0.0,
                mentionShare=0.0,
                statusLabel="데이터 부족",
            )
            for category in categories
        ]

    def _build_balance_data(self, balance_metrics: list[BalanceMetric]) -> BalanceData:
        return BalanceData(
            radarLabels=[self.CATEGORY_LABELS.get(metric.category, metric.category) for metric in balance_metrics],
            negativeRatePercents=[int(round(metric.negativeReviewRate * 100)) for metric in balance_metrics],
            mentionSharePercents=[int(round(metric.mentionShare * 100)) for metric in balance_metrics],
            mentionReviewCounts=[metric.mentionReviewCount for metric in balance_metrics],
            statusLabels=[metric.statusLabel for metric in balance_metrics],
        )

    def _build_top_positive_tags(
        self,
        keyword_ranking: list[KeywordRankingItem],
    ) -> list[PositiveTagItem]:
        return [
            PositiveTagItem(
                name=item.tag if item.tag.startswith("#") else f"#{item.tag}",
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

    def _build_low_mention_tips(self, low_mention_cats: list[str]) -> list[str]:
        tip_map = {
            "taste": "대표 메뉴의 맛 포인트가 자연스럽게 드러나도록 리뷰 경험을 설계해보세요.",
            "portion": "양에 대한 만족감이 리뷰에 드러날 수 있도록 제공 방식이나 안내 포인트를 점검해보세요.",
            "hygiene": "포장 상태나 청결감이 잘 전달되는 순간을 고객이 자연스럽게 느끼도록 점검해보세요.",
            "service": "응대나 요청 반영 경험이 기억에 남을 수 있도록 접점 포인트를 살펴보세요.",
            "delivery": "도착 시간과 음식 온도에 대한 만족 경험이 남을 수 있도록 배달 흐름을 점검해보세요.",
        }
        return [tip_map[category] for category in low_mention_cats if category in tip_map]

    def _build_sentiment_avg(self, balance_metrics: list[BalanceMetric]) -> float:
        weighted = []
        for metric in balance_metrics:
            if metric.mentionReviewCount == 0:
                continue
            weighted.append((metric.positiveReviewRate - metric.negativeReviewRate) * metric.mentionShare)
        return round(sum(weighted), 3) if weighted else 0.0

    def _normalize_consumer_summary(self, text: str) -> str:
        normalized = (text or "").strip()
        normalized = normalized.replace("배송", "배달").replace("음식점", "매장")
        for phrase in ["다만", "하지만", "아쉬움", "늦", "지연", "부정"]:
            if phrase in normalized:
                return ""
        return normalized
