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

    CATEGORY_SITUATION_TAGS = {
        "taste": "#맛만족",
        "portion": "#푸짐한한끼",
        "hygiene": "#깔끔한식사",
        "service": "#요청사항반영",
        "delivery": "#배달만족",
    }

    def __init__(self) -> None:
        self.light_analysis_client = LightAnalysisClient()

    def generate(self, request: ReportGenerateRequest) -> ReportGenerateResponse:
        fallback_result = self._build_fallback_report(request)
        llm_result = self._build_safe_llm_result(request, fallback_result["low_mention_cats"])

        balance_metrics = request.reportContext.balanceMetrics or self._empty_balance_metrics()
        top_positive_tags = self._build_top_positive_tags(request.reportContext.patterns)
        theme_tags = self._build_theme_tags(balance_metrics)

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
                themeTags=theme_tags,
                topPositiveTags=top_positive_tags,
                situationTags=fallback_result["situation_tags"],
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
            for tag, freq in self._merge_similar_keywords(keyword_counter)[:5]
        ]
        situation_tags = self._build_situation_tags_with_fallback(
            theme_tags=[tag for tag, _ in theme_counter.most_common(10)],
            keyword_tags=[tag for tag, _ in keyword_counter.most_common(10)],
            pattern_labels=[pattern.clusterLabel for pattern in patterns],
            balance_metrics=balance_metrics,
        )

        return {
            "owner_summary": self._build_owner_summary(balance_metrics, patterns),
            "consumer_summary": self._build_consumer_summary(patterns, keyword_ranking),
            "action_items": self._build_owner_action_items(balance_metrics),
            "low_mention_tips": self._build_low_mention_tips(low_mention_cats),
            "keyword_ranking": keyword_ranking,
            "situation_tags": situation_tags,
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
        top_positive_category: str | None = None
        if positive_metrics:
            top = positive_metrics[0]
            top_positive_category = top.category
            segments.append(
                f"{self.CATEGORY_LABELS[top.category]}에 대한 반응은 전반적으로 좋은 편입니다. "
                f"언급된 리뷰 {top.mentionReviewCount}개 중 {top.positiveReviewCount}개가 긍정적이었습니다"
            )
        if negative_metrics:
            # 긍정 top과 같은 카테고리가 부정 top이 되면 모순된 문장이 되므로 건너뜀
            top_neg = next(
                (m for m in negative_metrics if m.category != top_positive_category),
                None,
            )
            if top_neg:
                segments.append(
                    f"{self.CATEGORY_LABELS[top_neg.category]}은 언급된 리뷰 {top_neg.mentionReviewCount}개 중 "
                    f"{top_neg.negativeReviewCount}개에서 아쉬움이 있었습니다"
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
            "너는 한국어 음식점 리뷰 리포트 문구 생성기다. "
            "consumerSummary, actionItems, lowMentionTips를 JSON으로만 생성하라.\n"
            "규칙:\n"
            "- consumerSummary: 소비자용. 긍정적인 내용만 1~2문장. 자연스럽고 구체적으로.\n"
            "- actionItems: 점주용 개선 행동. 카테고리별로 반드시 별도 항목으로 작성하라. "
            "여러 카테고리를 한 문장에 묶지 마라. 배달 문제와 맛 문제를 같은 항목에 넣지 마라. "
            "점주가 오늘 당장 실행할 수 있는 구체적인 행동 1가지만 담아라.\n"
            "- lowMentionTips: 언급이 적은 카테고리별로 별도 항목. 리뷰에 자연스럽게 드러날 수 있는 "
            "운영 포인트를 구체적으로 제안하라.\n"
            "뻔한 템플릿('주문 후 안내 문구를 보강하세요', '모니터링하세요') 표현 금지.\n"
            "문장 끝맺음을 다양하게 써라: '-해보세요', '-확인해보세요', '-높아집니다', '-줄어듭니다', "
            "'-달라집니다', '-중요합니다' 등. '점검해보세요'를 연속으로 2회 이상 쓰지 마라."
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
                        "negativeKeywords": pattern.negativeKeywords,
                        "themeTags": pattern.themeTags,
                        "sampleReviews": pattern.sampleReviews,
                    },
                    ensure_ascii=False,
                )
            )

        negative_metrics = [
            {
                "category": self.CATEGORY_LABELS.get(m.category, m.category),
                "negativeReviewCount": m.negativeReviewCount,
                "negativeReviewRate": round(m.negativeReviewRate, 2),
                "statusLabel": m.statusLabel,
            }
            for m in (request.reportContext.balanceMetrics or [])
            if m.negativeReviewCount > 0
        ]

        return (
            "다음 데이터를 바탕으로 consumerSummary, actionItems, lowMentionTips를 생성해줘.\n"
            "actionItems는 negativeMetrics의 각 카테고리별로 별도 항목을 만들어줘. 절대 카테고리를 한 항목에 묶지 마.\n"
            "lowMentionTips는 lowMentionCategories 각각에 대해 별도 항목으로 만들어줘.\n"
            f"negativeMetrics: {json.dumps(negative_metrics, ensure_ascii=False)}\n"
            f"lowMentionCategories: {json.dumps([self.CATEGORY_LABELS.get(c, c) for c in low_mention_cats], ensure_ascii=False)}\n"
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

    def _build_top_positive_tags(self, patterns: list) -> list[PositiveTagItem]:
        """sentimentAvg > 0.3인 긍정 클러스터에서만 키워드를 집계.

        keywordRanking(전체 빈도 순위)과 차별화해 '이 매장이 특별히 잘하는 것'을 표현한다.
        긍정 클러스터가 없으면 전체 패턴으로 fallback.
        """
        counter: Counter = Counter()
        positive_patterns = [p for p in patterns if p.sentimentAvg > 0.3]
        source = positive_patterns or patterns
        for pattern in source:
            counter.update(pattern.positiveKeywords)
        return [
            PositiveTagItem(name=tag, freq=freq)
            for tag, freq in counter.most_common(5)
        ]

    def _merge_similar_keywords(self, counter: Counter) -> list[tuple[str, int]]:
        """부분 문자열 관계인 키워드 빈도를 병합해 대표 키워드로 통합.

        '바삭한 튀김'(1)과 '바삭한 튀김옷'(1)처럼 한쪽이 다른 쪽에 포함되면
        먼저 등장한 키워드에 빈도를 합산한다. 결과는 빈도 내림차순.
        """
        merged: dict[str, int] = {}
        for tag, freq in counter.most_common():
            canonical = next(
                (kept for kept in merged if kept in tag or tag in kept),
                None,
            )
            if canonical:
                merged[canonical] += freq
            else:
                merged[tag] = freq
        return sorted(merged.items(), key=lambda x: x[1], reverse=True)

    def _build_situation_tags(self, theme_tags: list[str]) -> list[str]:
        """빈도 기준 상위 테마 태그 반환. 하드코딩 우선순위 없음."""
        seen: set[str] = set()
        result: list[str] = []
        for tag in theme_tags:
            if tag not in seen:
                seen.add(tag)
                result.append(tag)
            if len(result) >= 3:
                break
        return result

    def _build_situation_tags_with_fallback(
        self,
        theme_tags: list[str],
        keyword_tags: list[str] | None = None,
        pattern_labels: list[str] | None = None,
        balance_metrics: list[BalanceMetric] | None = None,
    ) -> list[str]:
        result = self._build_situation_tags(theme_tags)
        if result:
            return result[:3]

        result = self._keywords_to_situation_tags(keyword_tags or [])
        if result:
            return result[:3]

        result = self._keywords_to_situation_tags(pattern_labels or [])
        if result:
            return result[:3]

        if not balance_metrics:
            return []

        fallback_tags = [
            self.CATEGORY_SITUATION_TAGS[metric.category]
            for metric in sorted(
                [metric for metric in balance_metrics if metric.mentionReviewCount > 0],
                key=lambda metric: metric.mentionReviewCount,
                reverse=True,
            )
            if metric.category in self.CATEGORY_SITUATION_TAGS
        ]
        return self._dedupe_tags(fallback_tags)[:3]

    def _dedupe_tags(self, tags: list[str]) -> list[str]:
        seen: set[str] = set()
        result: list[str] = []
        for tag in tags:
            if not tag or tag in seen:
                continue
            seen.add(tag)
            result.append(tag)
        return result

    def _keywords_to_situation_tags(self, values: list[str]) -> list[str]:
        return self._dedupe_tags([
            normalized
            for normalized in (self._normalize_situation_tag(value) for value in values)
            if normalized
        ])

    def _normalize_situation_tag(self, value: str) -> str:
        cleaned = (value or "").strip().lstrip("#").replace(" ", "")
        if not cleaned:
            return ""
        return f"#{cleaned}"

    def _build_theme_tags(self, balance_metrics: list[BalanceMetric]) -> list[str]:
        ordered_metrics = sorted(
            [metric for metric in balance_metrics if metric.mentionReviewCount > 0],
            key=lambda metric: metric.mentionReviewCount,
            reverse=True,
        )
        return [
            self.CATEGORY_LABELS.get(metric.category, metric.category)
            for metric in ordered_metrics[:5]
        ]

    def _find_low_mention_categories(self, balance_metrics: list[BalanceMetric]) -> list[str]:
        return [
            metric.category
            for metric in balance_metrics
            if metric.mentionReviewCount == 0 or metric.mentionShare < settings.low_mention_ratio
        ]

    def _build_low_mention_tips(self, low_mention_cats: list[str]) -> list[str]:
        tip_map = {
            "taste": "대표 메뉴 사진이나 한 줄 설명에 맛의 특징을 담으면 리뷰에서도 자연스럽게 언급될 가능성이 높아집니다.",
            "portion": "음식 양이 충분하다는 점을 메뉴 소개나 포장에서 미리 보여주면 고객 기대치를 맞추기 쉬워집니다.",
            "hygiene": "포장 마감 방식 하나를 바꾸는 것만으로도 청결감 인상이 크게 달라질 수 있습니다.",
            "service": "주문 수락·도착 알림 같은 작은 소통 접점에서 친절함이 얼마나 전달되는지 직접 확인해보세요.",
            "delivery": "배달 예상 시간을 조금 더 정확하게 안내하면 고객의 대기 스트레스를 줄일 수 있습니다.",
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
