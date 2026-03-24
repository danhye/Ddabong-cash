import logging
from collections import Counter

from app.core.config import settings
from app.services.light.light_analysis_client import LightAnalysisClient
from app.services.light.light_prompt_builder import LightPromptBuilder
from app.services.light.light_response_normalizer import LightResponseNormalizer


logger = logging.getLogger(__name__)


class LightAnalysisService:
    FIXED_CATEGORIES = LightPromptBuilder.FIXED_CATEGORIES
    FIXED_KEYWORD_TAGS = LightPromptBuilder.FIXED_KEYWORD_TAGS
    FIXED_THEME_TAGS = LightPromptBuilder.FIXED_THEME_TAGS
    NEGATIVE_KEYWORD_TAGS = {"배달늦음", "식음", "짠맛", "간셈"}

    def __init__(self) -> None:
        self.light_analysis_client = LightAnalysisClient()
        self.light_prompt_builder = LightPromptBuilder()
        self.light_response_normalizer = LightResponseNormalizer()

    def analyze_batch(self, review_hints: list[dict]) -> dict:
        if settings.llm_api_key:
            try:
                logger.info(
                    "LLM Light 배치 분석 시도 reviewCount=%s model=%s",
                    len(review_hints),
                    settings.llm_model,
                )
                return self._analyze_with_light(review_hints)
            except Exception as exc:
                logger.warning("LLM Light 분석 실패, fallback 사용 reason=%s", exc)
        return self._analyze_with_light_fallback(review_hints)

    def _analyze_with_light(self, review_hints: list[dict]) -> dict:
        content = self.light_analysis_client.call(
            developer_prompt=self.light_prompt_builder.build_developer_prompt(),
            user_prompt=self.light_prompt_builder.build_batch_prompt(review_hints),
        )
        parsed = self.light_response_normalizer.parse_json_content(content)
        normalized_result = self.light_response_normalizer.normalize_batch_result(
            review_hints=review_hints,
            parsed=parsed,
            allowed_keyword_tags=self.FIXED_KEYWORD_TAGS,
            allowed_theme_tags=self.FIXED_THEME_TAGS,
        )

        if len(normalized_result["reviews"]) != len(review_hints):
            logger.warning(
                "LLM Light 결과 일부 누락, fallback으로 보완 missingCount=%s",
                len(review_hints) - len(normalized_result["reviews"]),
            )
            fallback_result = self._analyze_with_light_fallback(review_hints)
            light_by_id = {item["review_id"]: item for item in normalized_result["reviews"]}
            normalized_result["reviews"] = [
                light_by_id.get(item["review_id"], item) for item in fallback_result["reviews"]
            ]
            if not normalized_result.get("owner_summary"):
                normalized_result["owner_summary"] = fallback_result["owner_summary"]
            if not normalized_result.get("consumer_summary"):
                normalized_result["consumer_summary"] = fallback_result["consumer_summary"]

        normalized_result["owner_summary"] = self._normalize_summary_text(
            normalized_result.get("owner_summary", "")
        )
        normalized_result["consumer_summary"] = self._normalize_consumer_summary(
            normalized_result.get("consumer_summary", "")
        )
        return normalized_result

    def _analyze_with_light_fallback(self, review_hints: list[dict]) -> dict:
        logger.info("규칙 기반 fallback Light 분석 사용 reviewCount=%s", len(review_hints))
        reviews: list[dict] = []
        positive_keyword_counter = Counter()
        positive_theme_counter = Counter()
        category_positive_reviews = Counter()
        category_negative_reviews = Counter()

        for hint in review_hints:
            categories = {}
            for category in self.FIXED_CATEGORIES:
                category_hint = hint["category_hints"][category]
                categories[category] = {
                    "positive_count": int(category_hint["positive_count"]),
                    "negative_count": int(category_hint["negative_count"]),
                    "score": float(category_hint["score"]),
                    "mentioned": bool(category_hint["mentioned"]),
                }

            keywords = Counter(
                {
                    tag: int(meta["count"])
                    for tag, meta in hint["tag_hints"].items()
                }
            )
            themes = Counter(hint["theme_hints"])
            text = hint["normalized_content"]

            if any(token in text for token in ["혜자", "푸짐", "양많", "둘이 먹고도 남"]):
                categories["portion"]["positive_count"] += 1
                categories["portion"]["mentioned"] = True
                categories["portion"]["score"] = max(float(categories["portion"]["score"]), 0.7)
                keywords["양많음"] += 1
                keywords["가성비좋음"] += 1

            if any(token in text for token in ["존맛", "도른자", "또간집", "맛도리"]):
                categories["taste"]["positive_count"] += 1
                categories["taste"]["mentioned"] = True
                categories["taste"]["score"] = max(float(categories["taste"]["score"]), 0.8)
                keywords["맛있음"] += 1

            sentiment_score = hint["hint_sentiment"]
            if keywords:
                sentiment_score = max(sentiment_score, 0.4)

            for category, stats in categories.items():
                if int(stats["positive_count"]) > 0:
                    category_positive_reviews[category] += 1
                if int(stats["negative_count"]) > 0:
                    category_negative_reviews[category] += 1

            for keyword, count in keywords.items():
                if keyword not in self.NEGATIVE_KEYWORD_TAGS and sentiment_score >= 0:
                    positive_keyword_counter[keyword] += count
            if sentiment_score >= 0:
                positive_theme_counter.update(themes)

            reviews.append(
                {
                    "review_id": hint["review_id"],
                    "user_id": hint["user_id"],
                    "content": hint["content"],
                    "sentiment_score": round(max(min(sentiment_score, 1.0), -1.0), 3),
                    "categories": categories,
                    "positive_keywords": dict(keywords),
                    "theme_tags": dict(themes),
                    "tag_hints": hint["tag_hints"],
                    "analysis_source": "fallback",
                }
            )

        owner_summary = self._build_owner_summary(
            review_count=len(review_hints),
            category_positive_reviews=category_positive_reviews,
            category_negative_reviews=category_negative_reviews,
        )
        consumer_summary = self._build_consumer_summary(positive_keyword_counter, positive_theme_counter)

        return {
            "reviews": reviews,
            "owner_summary": owner_summary,
            "consumer_summary": consumer_summary,
        }

    def _build_owner_summary(
        self,
        *,
        review_count: int,
        category_positive_reviews: Counter,
        category_negative_reviews: Counter,
    ) -> str:
        parts: list[str] = []
        if category_positive_reviews["taste"] > 0:
            parts.append("맛에 대한 반응은 전반적으로 좋은 편입니다")
        elif category_positive_reviews["hygiene"] > 0:
            parts.append("포장과 위생에 대한 반응은 대체로 좋습니다")

        if category_negative_reviews["delivery"] > 0:
            parts.append("일부 리뷰에서는 배달이 늦었다는 아쉬움이 보입니다")
        elif category_negative_reviews["taste"] > 0:
            parts.append("일부 리뷰에서는 간이나 맛에 대한 아쉬움이 보입니다")

        if not parts:
            return f"이번 분석은 리뷰 {review_count}개를 기준으로 정리했습니다."
        return ". ".join(parts) + f". 이번 분석은 리뷰 {review_count}개를 기준으로 정리했습니다."

    def _build_consumer_summary(
        self,
        positive_keyword_counter: Counter,
        positive_theme_counter: Counter,
    ) -> str:
        top_keywords = [tag for tag, _ in positive_keyword_counter.most_common(3)]
        top_themes = [tag for tag, _ in positive_theme_counter.most_common(2)]

        if "바삭함" in top_keywords and "양많음" in top_keywords:
            return "바삭한 식감과 푸짐한 양이 강점으로 보이는 매장입니다."
        if "바삭함" in top_keywords and "포장깔끔" in top_keywords:
            return "바삭한 식감과 깔끔한 포장으로 만족도가 높은 매장입니다."
        if top_keywords:
            return f"{', '.join(top_keywords[:2])} 관련 반응이 좋은 매장입니다."
        if top_themes:
            return f"{', '.join(top_themes[:2])} 분위기로 찾기 좋은 매장입니다."
        return "전반적으로 긍정적인 반응이 모인 매장입니다."

    def _normalize_summary_text(self, text: str) -> str:
        normalized = (text or "").strip()
        replacements = {
            "배송": "배달",
            "음식점": "매장",
            "발생할 수 있습니다": "있습니다",
            "좋고, 맛도 있는": "맛이 좋고",
        }
        for source, target in replacements.items():
            normalized = normalized.replace(source, target)
        return normalized

    def _normalize_consumer_summary(self, text: str) -> str:
        normalized = self._normalize_summary_text(text)
        for phrase in ["다만", "하지만", "아쉬움", "늦", "지연", "부정"]:
            if phrase in normalized:
                return "전반적으로 만족도가 높은 매장입니다."
        return normalized
