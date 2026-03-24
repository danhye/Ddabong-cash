import logging
from collections import Counter

from app.core.config import settings
from app.services.light_analysis_client import LightAnalysisClient
from app.services.light_prompt_builder import LightPromptBuilder
from app.services.light_response_normalizer import LightResponseNormalizer


logger = logging.getLogger(__name__)


class LightAnalysisService:
    # 고정 카테고리 정의
    FIXED_CATEGORIES = LightPromptBuilder.FIXED_CATEGORIES

    # 고정 키워드 태그 정의
    FIXED_KEYWORD_TAGS = LightPromptBuilder.FIXED_KEYWORD_TAGS

    # 고정 상황 태그 정의
    FIXED_THEME_TAGS = LightPromptBuilder.FIXED_THEME_TAGS

    def __init__(self) -> None:
        self.light_analysis_client = LightAnalysisClient()
        self.light_prompt_builder = LightPromptBuilder()
        self.light_response_normalizer = LightResponseNormalizer()

    # Light 모드 일괄 분석 메서드
    def analyze_batch(self, review_hints: list[dict]) -> dict:
        if settings.llm_api_key:
            try:
                logger.info(
                    "LLM Light 일괄 분석 시작 reviewCount=%s model=%s",
                    len(review_hints),
                    settings.llm_model,
                )
                return self._analyze_with_light(review_hints)
            except Exception as exc:
                logger.warning("LLM Light 일괄 분석 실패로 fallback 사용 reason=%s", exc)

        return self._analyze_with_light_fallback(review_hints)

    # LLM 일괄 분석 호출 메서드
    def _analyze_with_light(self, review_hints: list[dict]) -> dict:
        content = self.light_analysis_client.call(
            developer_prompt=self.light_prompt_builder.build_developer_prompt(),
            user_prompt=self.light_prompt_builder.build_batch_prompt(review_hints),
        )
        parsed = self.light_response_normalizer.parse_json_content(content)
        logger.info("LLM Light 일괄 분석 성공 reviewCount=%s", len(review_hints))
        normalized_result = self.light_response_normalizer.normalize_batch_result(
            review_hints=review_hints,
            parsed=parsed,
            allowed_keyword_tags=self.FIXED_KEYWORD_TAGS,
            allowed_theme_tags=self.FIXED_THEME_TAGS,
        )
        if len(normalized_result["reviews"]) == len(review_hints):
            return normalized_result

        logger.warning(
            "LLM Light 일괄 분석 누락 리뷰 보완 fallback 사용 missingCount=%s",
            len(review_hints) - len(normalized_result["reviews"]),
        )
        fallback_result = self._analyze_with_light_fallback(review_hints)
        light_by_id = {item["review_id"]: item for item in normalized_result["reviews"]}
        normalized_result["reviews"] = [
            light_by_id.get(item["review_id"], item)
            for item in fallback_result["reviews"]
        ]
        if not normalized_result["owner_summary"]:
            normalized_result["owner_summary"] = fallback_result["owner_summary"]
        if not normalized_result["consumer_summary"]:
            normalized_result["consumer_summary"] = fallback_result["consumer_summary"]
        return normalized_result

    # 규칙 기반 일괄 fallback 메서드
    def _analyze_with_light_fallback(self, review_hints: list[dict]) -> dict:
        logger.info("규칙 기반 fallback Light 일괄 분석 사용 reviewCount=%s", len(review_hints))
        reviews: list[dict] = []
        keyword_counter = Counter()
        negative_reviews: list[str] = []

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

            keywords = Counter(hint["tag_hints"])
            themes = Counter(hint["theme_hints"])
            text = hint["normalized_content"]
            if "혜자" in text or "가성비" in text:
                categories["portion"]["positive_count"] += 1
                categories["portion"]["mentioned"] = True
                categories["portion"]["score"] = max(float(categories["portion"]["score"]), 0.7)
                keywords["가성비좋음"] += 1
                keywords["양많음"] += 1

            sentiment_score = hint["hint_sentiment"]
            if keywords:
                sentiment_score = max(sentiment_score, 0.4)
            if sentiment_score < 0:
                negative_reviews.append(hint["content"])

            keyword_counter.update(keywords)
            reviews.append(
                {
                    "review_id": hint["review_id"],
                    "user_id": hint["user_id"],
                    "content": hint["content"],
                    "sentiment_score": round(max(min(sentiment_score, 1.0), -1.0), 3),
                    "categories": categories,
                    "positive_keywords": dict(keywords),
                    "theme_tags": dict(themes),
                    "analysis_source": "fallback",
                }
            )

        owner_summary = (
            "부정 리뷰를 기준으로 운영 보완이 필요한 지점이 확인됩니다."
            if negative_reviews
            else "전반적인 리뷰 흐름은 안정적이지만 운영 품질 유지 점검이 필요합니다."
        )
        consumer_summary = (
            f"{', '.join(tag for tag, _ in keyword_counter.most_common(3))} 강점이 반복적으로 언급되는 매장입니다."
            if keyword_counter
            else "아직 대표 강점을 정리할 만큼 리뷰 데이터가 충분하지 않습니다."
        )

        return {
            "reviews": reviews,
            "owner_summary": owner_summary,
            "consumer_summary": consumer_summary,
        }
