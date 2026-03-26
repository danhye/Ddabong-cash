from __future__ import annotations

import json
from collections import Counter


class LightResponseNormalizer:
    """LLM 배치 응답 정규화기.

    고정 태그 허용 목록(allowed_keyword_tags, allowed_theme_tags) 필터링 없음.
    LLM이 자유롭게 추출한 keywords·themes를 그대로 수용한다.
    intensity(weak/moderate/strong) → 카테고리 score 가중치 적용.
    """

    FIXED_CATEGORIES = ["taste", "portion", "hygiene", "service", "delivery"]
    INTENSITY_WEIGHTS = {"weak": 0.4, "moderate": 0.7, "strong": 1.0}

    def parse_json_content(self, content: str) -> dict:
        stripped = content.strip()
        if stripped.startswith("```"):
            stripped = stripped.strip("`")
            if stripped.startswith("json"):
                stripped = stripped[4:].strip()
        start = stripped.find("{")
        end = stripped.rfind("}")
        if start >= 0 and end >= 0:
            stripped = stripped[start : end + 1]
        return json.loads(stripped)

    def normalize_batch_result(
        self,
        *,
        review_hints: list[dict],
        parsed: dict,
    ) -> dict:
        hint_by_id = {item["review_id"]: item for item in review_hints}
        normalized_reviews: list[dict] = []

        for item in parsed.get("reviews", []):
            review_id = item.get("reviewId")
            if review_id not in hint_by_id:
                continue
            hint = hint_by_id[review_id]

            sentiment_score = round(
                max(min(float(item.get("sentimentScore", 0.0)), 1.0), -1.0), 3
            )
            categories = self._build_category_stats(item.get("categories", []))
            keywords = self._extract_free_form_tags(item.get("keywords", []))
            themes = self._extract_free_form_tags(item.get("themes", []))

            normalized_reviews.append(
                {
                    "review_id": review_id,
                    "user_id": hint["user_id"],
                    "content": hint["content"],
                    "sentiment_score": sentiment_score,
                    "categories": categories,
                    "positive_keywords": keywords,
                    "theme_tags": themes,
                    "analysis_source": "llm",
                }
            )

        return {
            "reviews": normalized_reviews,
            "owner_summary": parsed.get("ownerSummary", "").strip(),
            "consumer_summary": parsed.get("consumerSummary", "").strip(),
        }

    def _build_category_stats(self, llm_categories: list[dict]) -> dict:
        stats = {
            category: {
                "positive_count": 0,
                "negative_count": 0,
                "score": 0.0,
                "mentioned": False,
            }
            for category in self.FIXED_CATEGORIES
        }

        for item in llm_categories:
            name = item.get("name") or item.get("category")
            polarity = item.get("polarity", "neutral")
            intensity = item.get("intensity", "moderate")
            weight = self.INTENSITY_WEIGHTS.get(intensity, 0.7)

            if name not in stats:
                continue

            stats[name]["mentioned"] = True
            if polarity == "positive":
                stats[name]["positive_count"] += 1
                stats[name]["score"] = round(weight, 3)
            elif polarity == "negative":
                stats[name]["negative_count"] += 1
                stats[name]["score"] = round(-weight, 3)

        return stats

    def _extract_free_form_tags(self, tags: list) -> dict[str, int]:
        counter: Counter = Counter()
        for tag in tags:
            if isinstance(tag, str) and tag.strip():
                counter[tag.strip()] += 1
        return dict(counter)
