from __future__ import annotations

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

    CATEGORY_SITUATION_TAGS = {
        "taste": "#맛만족",
        "portion": "#푸짐한한끼",
        "hygiene": "#깔끔한식사",
        "service": "#요청사항반영",
        "delivery": "#배달만족",
    }

    def __init__(self) -> None:
        self.sentiment_service = SentimentService()
        self.light_analysis_client = LightAnalysisClient()
        self.light_analysis_service = LightAnalysisService()
        self.clustering_service = ClusteringService()
        self.clustering_report_service = ClusteringReportContextService()

    # ------------------------------------------------------------------
    # 진입점
    # ------------------------------------------------------------------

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
            existing_analyzed_reviews=request.existingAnalyzedReviews,
        )

    # ------------------------------------------------------------------
    # LIGHT 모드
    # ------------------------------------------------------------------

    def _run_light_mode(self, review_hints: list[dict]) -> BatchAnalyzeResponse:
        analysis_result = self.light_analysis_service.analyze_batch(review_hints)
        analyzed = analysis_result["reviews"]

        owner_result = self._build_owner_result(analyzed=analyzed)
        keyword_ranking = self._build_keyword_ranking(analyzed)
        consumer_result = ConsumerResult(
            overallSummary=analysis_result["consumer_summary"],
            keywordRanking=keyword_ranking,
            themeTags=self._build_theme_tags(analyzed),
            topPositiveTags=self._build_top_positive_tags(keyword_ranking),
            situationTags=self._build_situation_tags(analyzed),
        )
        return BatchAnalyzeResponse(
            analysisMode="LIGHT",
            vectorData=[],
            clusterData=[],
            ownerResult=owner_result,
            consumerResult=consumer_result,
            clusteringMeta=ClusteringMeta(noiseRatio=0.0),
        )

    # ------------------------------------------------------------------
    # CLUSTERING 모드
    # ------------------------------------------------------------------

    def _run_clustering_mode(
        self,
        *,
        reviews: list[ReviewPayload],
        review_hints: list[dict],
        existing_clusters: list,
        force_recluster: bool,
        include_embeddings: bool,
        include_debug_preview: bool,
        existing_analyzed_reviews: list[dict],
    ) -> BatchAnalyzeResponse:
        # 1. LLM 배치 분석 (sentiment, category, keywords, themes) - 신규 리뷰만
        analysis_result = self.light_analysis_service.analyze_batch(review_hints)
        analyzed = analysis_result["reviews"]

        # 2. 의미 기반 클러스터링 (HDBSCAN)
        clustering_result = self.clustering_service.analyze(
            analyzed_reviews=analyzed,
            existing_clusters=existing_clusters,
            force_recluster=force_recluster,
        )

        raw_vector_data = self._prepare_vector_data(
            clustering_result["vector_data"],
            include_embeddings=include_embeddings,
        )
        vector_data = [VectorDataItem(**item) for item in raw_vector_data]

        analyzed_with_clusters = self._apply_cluster_ids(
            analyzed, clustering_result["vector_data"]
        )

        # 기존 분석 리뷰를 내부 형식으로 변환해 신규 리뷰와 합산한다.
        # 증분 분석 시 reportContext가 전체 리뷰 데이터를 반영하도록 한다.
        existing_converted = self._convert_existing_reviews(existing_analyzed_reviews)
        all_analyzed = existing_converted + analyzed_with_clusters
        existing_memberships = self._build_existing_memberships(existing_analyzed_reviews)
        all_memberships = existing_memberships + clustering_result["cluster_memberships"]

        balance_metrics, _, _ = self._collect_owner_metrics(all_analyzed)

        # 3. 클러스터별 패턴 집계 (전체 리뷰 기준)
        report_context = self.clustering_report_service.build_report_context(
            analyzed_reviews=all_analyzed,
            cluster_data=clustering_result["cluster_data"],
            cluster_memberships=all_memberships,
        )

        # 4. 전체 클러스터 LLM 레이블링
        self._label_all_clusters(
            cluster_data=clustering_result["cluster_data"],
            patterns=report_context["patterns"],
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
            reviewDetails=self._build_review_details(analyzed_with_clusters),
        )

    # ------------------------------------------------------------------
    # 전처리
    # ------------------------------------------------------------------

    def _build_review_hint(self, review: ReviewPayload) -> dict:
        return self.sentiment_service.prepare(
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

    def _apply_cluster_ids(
        self,
        analyzed: list[dict],
        vector_data: list[dict],
    ) -> list[dict]:
        cluster_by_id = {item["reviewId"]: item["clusterId"] for item in vector_data}
        cluster_ids_by_id = {
            item["reviewId"]: item.get("clusterIds", []) for item in vector_data
        }
        for item in analyzed:
            item["cluster_id"] = cluster_by_id.get(item["review_id"], -1)
            item["cluster_ids"] = cluster_ids_by_id.get(item["review_id"], [])
        return analyzed

    # ------------------------------------------------------------------
    # 클러스터 레이블 LLM 생성 (전체 클러스터 대상)
    # ------------------------------------------------------------------

    def _label_all_clusters(
        self,
        *,
        cluster_data: list[dict],
        patterns: list[dict],
    ) -> None:
        if not settings.llm_api_key or not patterns:
            return

        try:
            content = self.light_analysis_client.call(
                developer_prompt=(
                    "너는 리뷰 클러스터 레이블 생성기다. "
                    "각 클러스터의 샘플 리뷰와 키워드를 읽고 "
                    "한국어로 짧고 자연스러운 레이블을 생성하라. "
                    "레이블은 '어떤 점이 어떻다'를 간결하게 표현하라. "
                    "예: '바삭한 튀김에 만족', '배달이 너무 늦음', '양 많고 가성비 좋음'. "
                    "JSON만 반환하라."
                ),
                user_prompt=json.dumps(
                    {
                        "clusters": [
                            {
                                "clusterId": p["clusterId"],
                                "sentimentAvg": p["sentimentAvg"],
                                "keywords": (
                                    p.get("positiveKeywords", [])
                                    + p.get("negativeKeywords", [])
                                )[:6],
                                "sampleReviews": p.get("sampleReviews", [])[:3],
                            }
                            for p in patterns
                        ],
                        "responseSchema": {
                            "clusters": [
                                {"clusterId": 1, "clusterLabel": "바삭한 치킨에 만족"}
                            ]
                        },
                    },
                    ensure_ascii=False,
                ),
            )
            parsed = parse_json_response(content)
        except Exception as exc:
            logger.warning("클러스터 레이블 LLM 생성 실패 reason=%s", exc)
            return

        label_map: dict[int, str] = {}
        for item in parsed.get("clusters", []):
            cid = item.get("clusterId")
            label = str(item.get("clusterLabel", "")).strip()
            if label and cid is not None:
                label_map[int(cid)] = label

        for cluster in cluster_data:
            cid = int(cluster["clusterId"])
            if cid in label_map:
                cluster["clusterLabel"] = label_map[cid]

        for pattern in patterns:
            cid = int(pattern["clusterId"])
            if cid in label_map:
                pattern["clusterLabel"] = label_map[cid]

    # ------------------------------------------------------------------
    # OwnerResult 빌드
    # ------------------------------------------------------------------

    def _build_owner_result(self, *, analyzed: list[dict]) -> OwnerResult:
        balance_metrics, low_mention_cats, avg_sentiment = self._collect_owner_metrics(
            analyzed
        )
        summary = self._build_owner_summary(balance_metrics, len(analyzed))
        fallback_action_items = self._build_default_action_items(balance_metrics)
        fallback_low_mention_tips = self._build_low_mention_tips(low_mention_cats)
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
                actionItems=self._slice_items(owner_insight["action_items"]),
            ),
            balanceData=self._build_balance_data(balance_metrics),
            aiInsight=AiInsight(
                summaryText=summary,
                lowMentionTips=self._slice_items(owner_insight["low_mention_tips"]),
                improvementPoints=self._slice_items(owner_insight["action_items"]),
            ),
        )

    def _collect_owner_metrics(
        self,
        analyzed: list[dict],
    ) -> tuple[list[BalanceMetric], list[str], float]:
        total = max(len(analyzed), 1)
        mention_count: Counter = Counter()
        positive_count: Counter = Counter()
        negative_count: Counter = Counter()
        sentiment_scores: list[float] = []

        for result in analyzed:
            sentiment_scores.append(result["sentiment_score"])
            for category, stats in result["categories"].items():
                pos = int(stats["positive_count"]) > 0
                neg = int(stats["negative_count"]) > 0
                mentioned = bool(stats["mentioned"]) or pos or neg
                if mentioned:
                    mention_count[category] += 1
                if pos:
                    positive_count[category] += 1
                if neg:
                    negative_count[category] += 1

        balance_metrics: list[BalanceMetric] = []
        for category in self.CATEGORY_LABELS:
            mc = mention_count[category]
            pc = positive_count[category]
            nc = negative_count[category]
            pos_rate = 0.0 if mc == 0 else pc / mc
            neg_rate = 0.0 if mc == 0 else nc / mc
            balance_metrics.append(
                BalanceMetric(
                    category=category,
                    mentionReviewCount=mc,
                    positiveReviewCount=pc,
                    negativeReviewCount=nc,
                    positiveReviewRate=round(pos_rate, 3),
                    negativeReviewRate=round(neg_rate, 3),
                    mentionShare=round(mc / total, 3),
                    statusLabel=self._status_label(mc, neg_rate),
                )
            )

        low_mention_cats = [
            m.category
            for m in balance_metrics
            if m.mentionReviewCount == 0
            or m.mentionShare < settings.low_mention_ratio
        ]
        avg_sentiment = (
            round(sum(sentiment_scores) / len(sentiment_scores), 3)
            if sentiment_scores
            else 0.0
        )
        return balance_metrics, low_mention_cats, avg_sentiment

    def _status_label(self, mention_count: int, neg_rate: float) -> str:
        if mention_count == 0:
            return "데이터 부족"
        if neg_rate >= 0.7:
            return "개선 필요"
        if neg_rate >= 0.4:
            return "주의 필요"
        if neg_rate >= 0.2:
            return "보통"
        return "양호"

    def _build_balance_data(self, balance_metrics: list[BalanceMetric]) -> BalanceData:
        return BalanceData(
            radarLabels=[self.CATEGORY_LABELS[m.category] for m in balance_metrics],
            negativeRatePercents=[int(round(m.negativeReviewRate * 100)) for m in balance_metrics],
            mentionSharePercents=[int(round(m.mentionShare * 100)) for m in balance_metrics],
            mentionReviewCounts=[m.mentionReviewCount for m in balance_metrics],
            statusLabels=[m.statusLabel for m in balance_metrics],
        )

    def _build_owner_summary(
        self,
        balance_metrics: list[BalanceMetric],
        total_review_count: int,
    ) -> str:
        positive_metrics = sorted(
            [m for m in balance_metrics if m.mentionReviewCount > 0],
            key=lambda m: (m.positiveReviewRate * m.mentionShare, m.mentionReviewCount),
            reverse=True,
        )
        negative_metrics = sorted(
            [m for m in balance_metrics if m.negativeReviewCount > 0],
            key=lambda m: (m.negativeReviewRate * m.mentionShare, m.negativeReviewCount),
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
            top_neg = next(
                (m for m in negative_metrics if m.category != top_positive_category),
                None,
            )
            if top_neg:
                segments.append(
                    f"{self.CATEGORY_LABELS[top_neg.category]}은 언급된 리뷰 {top_neg.mentionReviewCount}개 중 "
                    f"{top_neg.negativeReviewCount}개에서 아쉬움이 있었습니다"
                )
        if not segments:
            return f"이번 분석은 리뷰 {total_review_count}개를 기준으로 정리했습니다."
        return (
            ". ".join(segments)
            + f". 이번 분석은 리뷰 {total_review_count}개를 기준으로 정리했습니다."
        )

    def _build_default_action_items(
        self,
        balance_metrics: list[BalanceMetric],
    ) -> list[str]:
        items: list[str] = []
        for metric in sorted(
            [m for m in balance_metrics if m.negativeReviewCount > 0],
            key=lambda m: (m.negativeReviewRate, m.mentionReviewCount),
            reverse=True,
        )[:2]:
            if metric.category == "delivery":
                items.append("배달 지연과 음식 온도 저하 여부를 우선 점검하세요.")
            elif metric.category == "taste":
                items.append("간 세기와 맛 편차가 없는지 조리 기준을 다시 점검하세요.")
            elif metric.category == "service":
                items.append("응대 속도와 요청 반영 경험이 잘 전달되는지 점검하세요.")
            else:
                items.append(
                    f"{self.CATEGORY_LABELS[metric.category]} 관련 운영 품질을 다시 점검하세요."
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
        return [tip_map[c] for c in low_mention_cats if c in tip_map]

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
                developer_prompt=(
                    "너는 점주용 리뷰 분석 조언 문구 생성기다. "
                    "입력으로 받은 summary, balanceMetrics, lowMentionCategories를 바탕으로 "
                    "자연스럽고 구체적인 actionItems와 lowMentionTips를 JSON으로만 반환하라. "
                    "같은 문장 패턴을 반복하지 말고, 점주가 바로 실행할 수 있는 짧고 자연스러운 한국어 문장으로 작성하라."
                ),
                user_prompt=json.dumps(
                    {
                        "summary": summary,
                        "balanceMetrics": [
                            {
                                "category": m.category,
                                "mentionReviewCount": m.mentionReviewCount,
                                "positiveReviewCount": m.positiveReviewCount,
                                "negativeReviewCount": m.negativeReviewCount,
                                "negativeReviewRate": m.negativeReviewRate,
                                "statusLabel": m.statusLabel,
                            }
                            for m in balance_metrics
                        ],
                        "lowMentionCategories": low_mention_cats,
                        "responseSchema": {
                            "actionItems": ["배달 피크 시간대 운영을 다시 점검해보세요."],
                            "lowMentionTips": [
                                "양에 대한 만족 경험이 자연스럽게 드러나도록 리뷰를 유도해보세요."
                            ],
                        },
                    },
                    ensure_ascii=False,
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
            logger.warning("점주용 조언 LLM 생성 실패 reason=%s", exc)
            return {
                "action_items": fallback_action_items,
                "low_mention_tips": fallback_low_mention_tips,
            }

    # ------------------------------------------------------------------
    # ConsumerResult 빌드
    # ------------------------------------------------------------------

    def _build_keyword_ranking(self, analyzed: list[dict]) -> list[KeywordRankingItem]:
        """긍정 리뷰의 LLM 추출 키워드를 빈도순 집계.

        2회 이상 등장한 키워드만 노출한다. 해당 키워드가 없으면 최다 빈도 top-5로 fallback.
        """
        counter: Counter = Counter()
        for result in analyzed:
            if result["sentiment_score"] <= 0.2:
                continue
            counter.update(result["positive_keywords"])
        ranked = [(tag, freq) for tag, freq in counter.most_common(10) if freq >= 2]
        if not ranked:
            ranked = counter.most_common(10)
        deduped = self._deduplicate_keywords(ranked)
        return [
            KeywordRankingItem(tag=tag, frequency=freq)
            for tag, freq in deduped[:5]
        ]

    def _deduplicate_keywords(self, ranked: list[tuple]) -> list[tuple]:
        """부분 문자열 관계인 키워드 빈도를 병합.

        '바삭한 튀김'(1)과 '바삭한 튀김옷'(1)처럼 한쪽이 다른 쪽에 포함되면
        먼저 등장한 대표 키워드(더 짧거나 빈도 높은 쪽)에 빈도를 합산한다.
        결과는 병합 후 빈도 내림차순.
        """
        merged: dict[str, int] = {}
        for tag, freq in ranked:
            canonical = next(
                (kept for kept in merged if kept in tag or tag in kept),
                None,
            )
            if canonical:
                merged[canonical] += freq
            else:
                merged[tag] = freq
        return sorted(merged.items(), key=lambda x: x[1], reverse=True)

    def _build_theme_tags(self, analyzed: list[dict]) -> list[str]:
        """언급된 카테고리를 빈도순으로 반환."""
        category_counter: Counter = Counter()
        for result in analyzed:
            for category, stats in result["categories"].items():
                if (
                    bool(stats.get("mentioned"))
                    or int(stats.get("positive_count", 0)) > 0
                    or int(stats.get("negative_count", 0)) > 0
                ):
                    category_counter[category] += 1
        return [
            self.CATEGORY_LABELS[c]
            for c, _ in category_counter.most_common()
            if c in self.CATEGORY_LABELS
        ][:5]

    def _build_situation_tags(self, analyzed: list[dict]) -> list[str]:
        """긍정 리뷰의 LLM 생성 테마 태그를 빈도순으로 반환. 하드코딩 우선순위 없음."""
        theme_counter: Counter = Counter()
        keyword_counter: Counter = Counter()
        category_counter: Counter = Counter()
        for result in analyzed:
            if result["sentiment_score"] <= 0:
                continue
            theme_counter.update(result["theme_tags"])
            keyword_counter.update(result["positive_keywords"])
            for category, stats in result["categories"].items():
                if int(stats.get("positive_count", 0)) > 0:
                    category_counter[category] += 1

        theme_tags = [tag for tag, _ in theme_counter.most_common(3)]
        if theme_tags:
            return theme_tags

        keyword_tags = self._keywords_to_situation_tags(keyword_counter)
        if keyword_tags:
            return keyword_tags

        return [
            self.CATEGORY_SITUATION_TAGS[category]
            for category, _ in category_counter.most_common(3)
            if category in self.CATEGORY_SITUATION_TAGS
        ]

    def _keywords_to_situation_tags(self, keyword_counter: Counter) -> list[str]:
        tags: list[str] = []
        seen: set[str] = set()
        for keyword, _ in keyword_counter.most_common(10):
            normalized = self._normalize_situation_tag(keyword)
            if not normalized or normalized in seen:
                continue
            seen.add(normalized)
            tags.append(normalized)
            if len(tags) >= 3:
                break
        return tags

    def _normalize_situation_tag(self, value: str) -> str:
        cleaned = (value or "").strip().lstrip("#").replace(" ", "")
        if not cleaned:
            return ""
        return f"#{cleaned}"

    def _build_top_positive_tags(
        self, keyword_ranking: list[KeywordRankingItem]
    ) -> list[PositiveTagItem]:
        return [
            PositiveTagItem(name=item.tag, freq=item.frequency)
            for item in keyword_ranking[:5]
        ]

    # ------------------------------------------------------------------
    # 증분 분석 보조 메서드
    # ------------------------------------------------------------------

    def _convert_existing_reviews(self, existing: list[dict]) -> list[dict]:
        """백엔드에서 전달된 기존 분석 리뷰(camelCase)를 내부 snake_case 형식으로 변환한다."""
        result = []
        for r in existing:
            cluster_id = int(r.get("clusterId", -1))
            result.append({
                "review_id": r["reviewId"],
                "content": r.get("content", ""),
                "sentiment_score": float(r.get("sentimentScore", 0.0)),
                "categories": {
                    c: {"positive_count": 0, "negative_count": 0, "score": 0.0, "mentioned": False}
                    for c in self.CATEGORY_LABELS
                },
                "positive_keywords": {kw: 1 for kw in r.get("positiveKeywords", [])},
                "theme_tags": {tag: 1 for tag in r.get("themeTags", [])},
                "cluster_id": cluster_id,
                "cluster_ids": [cluster_id] if cluster_id >= 0 else [],
            })
        return result

    def _build_existing_memberships(self, existing: list[dict]) -> list[dict]:
        """기존 분석 리뷰의 클러스터 멤버십을 생성한다."""
        return [
            {
                "reviewId": r["reviewId"],
                "clusterId": int(r["clusterId"]),
                "keywords": list(r.get("positiveKeywords", [])),
                "themes": list(r.get("themeTags", [])),
                "sentimentScore": float(r.get("sentimentScore", 0.0)),
                "isPrimary": True,
            }
            for r in existing
            if int(r.get("clusterId", -1)) >= 0
        ]

    def _build_review_details(self, analyzed_with_clusters: list[dict]) -> list[dict]:
        """신규 분석 리뷰의 LLM 결과를 백엔드 저장용 형식으로 변환한다."""
        return [
            {
                "reviewId": r["review_id"],
                "sentimentScore": r.get("sentiment_score", 0.0),
                "positiveKeywords": list(r.get("positive_keywords", {}).keys()),
                "themeTags": list(r.get("theme_tags", {}).keys()),
                "clusterId": r.get("cluster_id", -1),
            }
            for r in analyzed_with_clusters
        ]

    # ------------------------------------------------------------------
    # 디버그·유틸
    # ------------------------------------------------------------------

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

        review_text_by_id = {r.reviewId: r.content for r in reviews}
        sample_reviews_by_cluster: dict[int, list[str]] = {}

        for item in vector_data:
            text = review_text_by_id.get(item["reviewId"])
            if not text:
                continue
            for cid in item.get("clusterIds", []):
                samples = sample_reviews_by_cluster.setdefault(cid, [])
                if len(samples) < 3:
                    samples.append(text)

        return DebugPreview(
            clusterPreview=[
                DebugClusterPreviewItem(
                    clusterId=c["clusterId"],
                    clusterLabel=c["clusterLabel"],
                    reviewCount=c["reviewCount"],
                    sampleReviews=sample_reviews_by_cluster.get(c["clusterId"], []),
                )
                for c in cluster_data
            ]
        )

    def _slice_items(self, items: list[str], limit: int = 5) -> list[str]:
        return items[:limit]
