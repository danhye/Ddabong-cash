from __future__ import annotations

import logging

from app.core.config import settings
from app.services.light.light_analysis_client import LightAnalysisClient
from app.services.light.light_prompt_builder import LightPromptBuilder
from app.services.light.light_response_normalizer import LightResponseNormalizer


logger = logging.getLogger(__name__)

_BATCH_CHUNK_SIZE = 30  # LLM 단일 호출당 최대 리뷰 수


class LightAnalysisService:
    """LLM 배치 리뷰 분석 서비스.

    모든 리뷰를 LLM으로 한 번에 분석한다(청크 단위).
    하드코딩된 키워드 매칭 fallback 없음.
    LLM 호출 불가 시 중립(neutral) fallback만 반환한다.
    """

    FIXED_CATEGORIES = LightPromptBuilder.FIXED_CATEGORIES

    def __init__(self) -> None:
        self.light_analysis_client = LightAnalysisClient()
        self.light_prompt_builder = LightPromptBuilder()
        self.light_response_normalizer = LightResponseNormalizer()

    def analyze_batch(self, review_hints: list[dict]) -> dict:
        """모든 리뷰를 LLM으로 분석한다."""
        if not settings.llm_api_key:
            return self._neutral_fallback(review_hints)
        return self._analyze_chunked(review_hints)

    def _analyze_chunked(self, review_hints: list[dict]) -> dict:
        """리뷰를 청크 단위로 나눠 LLM 호출, 결과를 합친다."""
        all_reviews: list[dict] = []
        owner_summary = ""
        consumer_summary = ""

        for i in range(0, len(review_hints), _BATCH_CHUNK_SIZE):
            chunk = review_hints[i : i + _BATCH_CHUNK_SIZE]
            try:
                result = self._call_llm(chunk)
                all_reviews.extend(result["reviews"])
                if not owner_summary:
                    owner_summary = result.get("owner_summary", "")
                if not consumer_summary:
                    consumer_summary = result.get("consumer_summary", "")
            except Exception as exc:
                logger.warning(
                    "LLM 청크 분석 실패 chunk_start=%s reason=%s", i, exc
                )
                fallback = self._neutral_fallback(chunk)
                all_reviews.extend(fallback["reviews"])

        total = len(review_hints)
        return {
            "reviews": all_reviews,
            "owner_summary": owner_summary or f"리뷰 {total}개가 분석되었습니다.",
            "consumer_summary": consumer_summary or "전반적으로 다양한 반응이 모인 매장입니다.",
        }

    def _call_llm(self, review_hints: list[dict]) -> dict:
        logger.info(
            "LLM 배치 분석 호출 reviewCount=%s model=%s",
            len(review_hints),
            settings.llm_model,
        )
        raw = self.light_analysis_client.call(
            developer_prompt=self.light_prompt_builder.build_developer_prompt(),
            user_prompt=self.light_prompt_builder.build_batch_prompt(review_hints),
        )
        parsed = self.light_response_normalizer.parse_json_content(raw)
        result = self.light_response_normalizer.normalize_batch_result(
            review_hints=review_hints,
            parsed=parsed,
        )

        if len(result["reviews"]) != len(review_hints):
            logger.warning(
                "LLM 결과 누락 — neutral fallback으로 보완 missing=%s",
                len(review_hints) - len(result["reviews"]),
            )
            fallback = self._neutral_fallback(review_hints)
            llm_by_id = {r["review_id"]: r for r in result["reviews"]}
            result["reviews"] = [
                llm_by_id.get(r["review_id"], r) for r in fallback["reviews"]
            ]

        if not result.get("owner_summary"):
            result["owner_summary"] = self._derive_owner_summary(result["reviews"])
        if not result.get("consumer_summary"):
            result["consumer_summary"] = self._derive_consumer_summary(result["reviews"])

        return result

    def _neutral_fallback(self, review_hints: list[dict]) -> dict:
        """LLM 사용 불가 시 중립 결과만 반환. 하드코딩 키워드 매칭 없음."""
        logger.info("중립 fallback 사용 reviewCount=%s", len(review_hints))
        reviews = [
            {
                "review_id": hint["review_id"],
                "user_id": hint["user_id"],
                "content": hint["content"],
                "sentiment_score": 0.0,
                "categories": {
                    c: {
                        "positive_count": 0,
                        "negative_count": 0,
                        "score": 0.0,
                        "mentioned": False,
                    }
                    for c in self.FIXED_CATEGORIES
                },
                "positive_keywords": {},
                "theme_tags": {},
                "analysis_source": "fallback",
            }
            for hint in review_hints
        ]
        return {
            "reviews": reviews,
            "owner_summary": f"리뷰 {len(review_hints)}개가 수집되었습니다.",
            "consumer_summary": "전반적으로 다양한 반응이 모인 매장입니다.",
        }

    def _derive_owner_summary(self, reviews: list[dict]) -> str:
        count = len(reviews)
        avg = sum(r["sentiment_score"] for r in reviews) / max(count, 1)
        trend = "긍정적" if avg > 0.2 else "부정적" if avg < -0.2 else "중립적"
        return f"리뷰 {count}개 분석 결과 전반적으로 {trend}인 반응입니다."

    def _derive_consumer_summary(self, reviews: list[dict]) -> str:
        avg = sum(r["sentiment_score"] for r in reviews) / max(len(reviews), 1)
        return (
            "전반적으로 긍정적인 반응이 모인 매장입니다."
            if avg > 0
            else "다양한 의견이 모인 매장입니다."
        )
