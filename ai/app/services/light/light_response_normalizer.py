import json
from collections import Counter


class LightResponseNormalizer:
    # 고정 카테고리 정의
    FIXED_CATEGORIES = ["taste", "portion", "hygiene", "service", "delivery"]

    # JSON 응답 파싱 메서드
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

    # LLM 배치 결과 정규화 메서드
    def normalize_batch_result(
        self,
        *,
        review_hints: list[dict],
        parsed: dict,
        allowed_keyword_tags: list[str],
        allowed_theme_tags: list[str],
    ) -> dict:
        hint_by_id = {item["review_id"]: item for item in review_hints}
        normalized_reviews: list[dict] = []

        for item in parsed.get("reviews", []):
            review_id = item.get("reviewId")
            if review_id not in hint_by_id:
                continue
            hint = hint_by_id[review_id]
            normalized_reviews.append(
                {
                    "review_id": review_id,
                    "user_id": hint["user_id"],
                    "content": hint["content"],
                    "sentiment_score": round(
                        max(min(float(item.get("sentimentScore", hint["hint_sentiment"])), 1.0), -1.0),
                        3,
                    ),
                    "categories": self.build_category_stats(
                        item.get("categories", []),
                        hint["category_hints"],
                    ),
                    "positive_keywords": self.count_fixed_tags(
                        item.get("keywordTags", []),
                        allowed_keyword_tags,
                    ),
                    "theme_tags": self.count_fixed_tags(
                        item.get("themeTags", []),
                        allowed_theme_tags,
                    ),
                    "tag_hints": hint["tag_hints"],
                    "analysis_source": "llm",
                }
            )

        return {
            "reviews": normalized_reviews,
            "owner_summary": parsed.get("ownerSummary", "").strip(),
            "consumer_summary": parsed.get("consumerSummary", "").strip(),
        }

    # 카테고리 결과 정규화 메서드
    def build_category_stats(self, light_categories: list[dict], hints: dict) -> dict:
        stats = {
            category: {
                "positive_count": 0,
                "negative_count": 0,
                "score": 0.0,
                "mentioned": False,
            }
            for category in self.FIXED_CATEGORIES
        }

        for item in light_categories:
            category = item.get("category")
            polarity = item.get("polarity", "neutral")
            if category not in stats:
                continue
            stats[category]["mentioned"] = True
            if polarity == "positive":
                stats[category]["positive_count"] += 1
                stats[category]["score"] = 1.0
            elif polarity == "negative":
                stats[category]["negative_count"] += 1
                stats[category]["score"] = -1.0

        for category in self.FIXED_CATEGORIES:
            if not stats[category]["mentioned"] and hints[category]["mentioned"]:
                stats[category] = {
                    "positive_count": int(hints[category]["positive_count"]),
                    "negative_count": int(hints[category]["negative_count"]),
                    "score": float(hints[category]["score"]),
                    "mentioned": bool(hints[category]["mentioned"]),
                }

        return stats

    # 고정 태그 카운트 메서드
    def count_fixed_tags(self, tags: list[str], allowed_tags: list[str]) -> dict[str, int]:
        counter = Counter(tag for tag in tags if tag in allowed_tags)
        return dict(counter)
