import json
import logging
import re
from collections import Counter

from app.core.config import settings
from app.services.light.light_analysis_client import LightAnalysisClient


logger = logging.getLogger(__name__)


class SentimentService:
    CATEGORY_RULES = {
        "taste": {
            "positive": [
                "맛있",
                "존맛",
                "존맛탱",
                "개맛있",
                "바삭",
                "겉바속촉",
                "고소",
                "촉촉",
                "양념맛",
                "중독적",
                "도른자",
                "도랏",
            ],
            "negative": [
                "노맛",
                "맛없",
                "별로",
                "개별로",
                "짜요",
                "짬",
                "간이 세",
                "간이 강",
                "물림",
                "염도가 센",
                "맛이 덜",
                "맛이 약",
            ],
        },
        "portion": {
            "positive": [
                "양 많",
                "푸짐",
                "혜자",
                "가성비",
                "둘이 먹고도 남",
                "양이 진짜",
            ],
            "negative": [
                "창렬",
                "양 적",
                "너무 적",
                "적어요",
                "한입컷",
                "양 실화냐",
                "양이 아쉽",
            ],
        },
        "hygiene": {
            "positive": [
                "깔끔",
                "정갈",
                "위생",
                "청결",
                "안 샘",
                "안새",
                "꼼꼼",
                "포장 상태가 좋",
            ],
            "negative": [
                "샜",
                "새서",
                "눅눅",
                "찢어",
                "포장 불량",
                "지저분",
                "위생이 별로",
                "청결이 별로",
            ],
        },
        "service": {
            "positive": [
                "친절",
                "응대 좋",
                "요청 반영",
                "서비스 좋",
            ],
            "negative": [
                "불친절",
                "응대 별로",
                "서비스 별로",
                "싸가지",
                "무뚝뚝",
            ],
        },
        "delivery": {
            "positive": [
                "배달 빨",
                "빨리 왔",
                "예상 시간보다 빨리",
                "따끈",
                "따뜻하게",
                "금방 왔",
            ],
            "negative": [
                "배달 늦",
                "너무 늦",
                "한참 늦",
                "개늦",
                "느림",
                "오래 걸",
                "식어서",
                "식어",
                "온도가 아쉽",
                "배민창",
                "지연",
            ],
        },
    }

    TAG_HINTS = {
        "바삭함": {"category": "taste", "needles": ["바삭", "겉바속촉"]},
        "맛있음": {"category": "taste", "needles": ["맛있", "존맛", "존맛탱", "개맛있", "도른자", "도랏"]},
        "재주문각": {"category": "taste", "needles": ["재주문", "또간집", "또 시킨다", "또또또"]},
        "양념맛": {"category": "taste", "needles": ["양념맛", "양념이", "중독적"]},
        "고소함": {"category": "taste", "needles": ["고소"]},
        "짠맛": {"category": "taste", "needles": ["짜요", "짬", "간이 세", "간이 강", "염도가 센"]},
        "양많음": {"category": "portion", "needles": ["양 많", "푸짐", "혜자", "둘이 먹고도 남"]},
        "가성비좋음": {"category": "portion", "needles": ["가성비", "혜자"]},
        "양적음": {"category": "portion", "needles": ["창렬", "양 적", "너무 적", "한입컷"]},
        "포장깔끔": {"category": "hygiene", "needles": ["깔끔", "정갈", "꼼꼼", "안 샘", "안새"]},
        "위생좋음": {"category": "hygiene", "needles": ["위생", "청결"]},
        "포장불량": {"category": "hygiene", "needles": ["샜", "새서", "찢어", "포장 불량"]},
        "친절함": {"category": "service", "needles": ["친절", "응대 좋", "요청 반영"]},
        "불친절": {"category": "service", "needles": ["불친절", "응대 별로", "서비스 별로", "싸가지"]},
        "배달빠름": {"category": "delivery", "needles": ["배달 빨", "빨리 왔", "예상 시간보다 빨리", "금방 왔"]},
        "배달늦음": {"category": "delivery", "needles": ["배달 늦", "너무 늦", "한참 늦", "개늦", "지연"]},
        "식음": {"category": "delivery", "needles": ["식어서", "식어", "온도가 아쉽"]},
    }

    THEME_HINTS = {
        "#야식추천": ["야식"],
        "#가성비": ["가성비", "혜자"],
        "#깔끔한포장": ["깔끔", "정갈", "꼼꼼"],
        "#가족식사": ["가족", "부모님"],
        "#재주문각": ["재주문", "또간집", "또 시킨다", "또또또"],
        "#배달": ["배달"],
    }

    CATEGORY_ORDER = ["taste", "portion", "hygiene", "service", "delivery"]

    def __init__(self) -> None:
        self.light_analysis_client = LightAnalysisClient()

    def analyze(self, review_id: int, content: str, user_id: int = 0) -> dict:
        # 리뷰 힌트 추출
        normalized = self._normalize(content)
        category_hints = self._build_rule_based_category_hints(normalized)
        tag_hints = self._extract_tag_hints(normalized)
        theme_hints = dict(self._extract_matches(normalized, self.THEME_HINTS))

        if self._should_request_llm(content, category_hints):
            llm_result = self._analyze_with_llm(content)
            if llm_result:
                category_hints = self._merge_category_hints(category_hints, llm_result["category_hints"])
                tag_hints = self._merge_tag_hints(tag_hints, llm_result["tag_hints"])
                theme_hints = dict(Counter(theme_hints) + Counter(llm_result["theme_hints"]))

        score_components: list[float] = []
        for stats in category_hints.values():
            mentions = int(stats["positive_count"]) + int(stats["negative_count"])
            if mentions > 0:
                score_components.append(float(stats["score"]))

        hint_sentiment = round(sum(score_components) / len(score_components), 3) if score_components else 0.0

        return {
            "review_id": review_id,
            "user_id": user_id,
            "content": content,
            "normalized_content": normalized,
            "hint_sentiment": hint_sentiment,
            "category_hints": category_hints,
            "tag_hints": tag_hints,
            "theme_hints": theme_hints,
        }

    def _build_rule_based_category_hints(self, text: str) -> dict[str, dict[str, float | int | bool]]:
        # 카테고리 규칙 집계
        category_hints: dict[str, dict[str, float | int | bool]] = {}
        for category, rules in self.CATEGORY_RULES.items():
            pos = self._count_matches(text, rules["positive"])
            neg = self._count_matches(text, rules["negative"])
            mentions = pos + neg
            category_score = 0.0 if mentions == 0 else (pos - neg) / mentions
            category_hints[category] = {
                "positive_count": pos,
                "negative_count": neg,
                "score": round(category_score, 3),
                "mentioned": mentions > 0,
            }
        return category_hints

    def _extract_tag_hints(self, text: str) -> dict[str, dict[str, int | str]]:
        # 태그 힌트 추출
        tag_hints: dict[str, dict[str, int | str]] = {}
        for tag, config in self.TAG_HINTS.items():
            count = self._count_matches(text, config["needles"])
            if count > 0:
                tag_hints[tag] = {
                    "count": count,
                    "category": config["category"],
                }
        return tag_hints

    def _normalize(self, text: str) -> str:
        # 텍스트 정규화
        lowered = text.lower().strip()
        normalized = re.sub(r"\s+", " ", lowered)
        replacements = {
            "ㅂㄹ": "별로",
            "존맛탱": "존맛",
            "존맛": "맛있음",
            "도른자": "맛있음",
            "도랏": "맛있음",
            "노맛": "맛없음",
            "개늦": "너무 늦",
            "넘 늦": "너무 늦",
            "혜자": "양많음",
            "창렬": "양적음",
        }
        for source, target in replacements.items():
            normalized = normalized.replace(source, target)
        return normalized

    def _count_matches(self, text: str, needles: list[str]) -> int:
        return sum(text.count(needle) for needle in needles)

    def _extract_matches(self, text: str, mapping: dict[str, list[str]]) -> Counter:
        counter: Counter = Counter()
        for tag, needles in mapping.items():
            count = self._count_matches(text, needles)
            if count > 0:
                counter[tag] += count
        return counter

    def _should_request_llm(self, raw_content: str, category_hints: dict[str, dict[str, float | int | bool]]) -> bool:
        # LLM 보조 분기
        if not settings.llm_api_key:
            return False

        mention_count = sum(1 for stats in category_hints.values() if bool(stats["mentioned"]))
        mixed_count = sum(
            1
            for stats in category_hints.values()
            if int(stats["positive_count"]) > 0 and int(stats["negative_count"]) > 0
        )
        short_text = len(raw_content.strip()) <= 18
        slang_signal = any(
            token in raw_content.lower()
            for token in ["ㅋㅋ", "ㅠㅠ", "킹받", "도른", "창렬", "혜자", "존맛", "ㅂㄹ"]
        )
        return mention_count == 0 or mixed_count > 0 or (short_text and slang_signal)

    def _analyze_with_llm(self, content: str) -> dict | None:
        try:
            response = self.light_analysis_client.call(
                developer_prompt=self._build_llm_developer_prompt(),
                user_prompt=self._build_llm_user_prompt(content),
            )
            parsed = self._parse_llm_response(response)
            return self._convert_llm_response(parsed)
        except Exception as exc:
            logger.warning("리뷰 분류용 LLM 호출 실패, 규칙 기반 유지 reason=%s", exc)
            return None

    def _build_llm_developer_prompt(self) -> str:
        return (
            "너는 배달앱 리뷰 분류기다. "
            "리뷰를 taste, portion, hygiene, service, delivery 카테고리로 나누고, "
            "각 카테고리의 polarity를 positive 또는 negative로 판단해라. "
            "keywordTags는 허용된 태그만 사용하고, themeTags도 허용된 태그만 사용해라. "
            "반드시 JSON만 반환해라."
        )

    def _build_llm_user_prompt(self, content: str) -> str:
        payload = {
            "review": content,
            "allowedCategories": self.CATEGORY_ORDER,
            "allowedKeywordTags": [
                {"tag": tag, "category": config["category"]}
                for tag, config in self.TAG_HINTS.items()
            ],
            "allowedThemeTags": list(self.THEME_HINTS.keys()),
            "responseSchema": {
                "categories": [{"category": "taste", "polarity": "positive"}],
                "keywordTags": ["바삭함"],
                "themeTags": ["#야식추천"],
            },
        }
        return json.dumps(payload, ensure_ascii=False)

    def _parse_llm_response(self, content: str) -> dict:
        stripped = content.strip()
        if stripped.startswith("```"):
            stripped = stripped.strip("`")
            if stripped.startswith("json"):
                stripped = stripped[4:].strip()
        return json.loads(stripped)

    def _convert_llm_response(self, parsed: dict) -> dict:
        # LLM 응답 변환
        category_hints = {
            category: {
                "positive_count": 0,
                "negative_count": 0,
                "score": 0.0,
                "mentioned": False,
            }
            for category in self.CATEGORY_ORDER
        }

        for item in parsed.get("categories", []):
            category = item.get("category")
            polarity = item.get("polarity")
            if category not in category_hints or polarity not in {"positive", "negative"}:
                continue
            category_hints[category]["mentioned"] = True
            if polarity == "positive":
                category_hints[category]["positive_count"] = 1
                category_hints[category]["score"] = 1.0
            else:
                category_hints[category]["negative_count"] = 1
                category_hints[category]["score"] = -1.0

        keyword_hints: dict[str, dict[str, int | str]] = {}
        for raw_tag in parsed.get("keywordTags", []):
            if isinstance(raw_tag, dict):
                tag = str(raw_tag.get("tag", "")).strip()
            else:
                tag = str(raw_tag).strip()
            if tag not in self.TAG_HINTS:
                continue
            keyword_hints[tag] = {
                "count": 1,
                "category": self.TAG_HINTS[tag]["category"],
            }

        theme_hints: dict[str, int] = {}
        for raw_tag in parsed.get("themeTags", []):
            if isinstance(raw_tag, dict):
                tag = str(raw_tag.get("tag", "")).strip()
            else:
                tag = str(raw_tag).strip()
            if tag in self.THEME_HINTS:
                theme_hints[tag] = 1

        return {
            "category_hints": category_hints,
            "tag_hints": keyword_hints,
            "theme_hints": theme_hints,
        }

    def _merge_category_hints(self, base: dict, llm_hints: dict) -> dict:
        merged = {}
        for category in self.CATEGORY_ORDER:
            base_stats = base[category]
            llm_stats = llm_hints[category]
            positive = max(int(base_stats["positive_count"]), int(llm_stats["positive_count"]))
            negative = max(int(base_stats["negative_count"]), int(llm_stats["negative_count"]))
            mentioned = bool(base_stats["mentioned"]) or bool(llm_stats["mentioned"])
            mentions = positive + negative
            score = 0.0 if mentions == 0 else (positive - negative) / mentions
            merged[category] = {
                "positive_count": positive,
                "negative_count": negative,
                "score": round(score, 3),
                "mentioned": mentioned,
            }
        return merged

    def _merge_tag_hints(
        self,
        base: dict[str, dict[str, int | str]],
        llm_hints: dict[str, dict[str, int | str]],
    ) -> dict[str, dict[str, int | str]]:
        # 태그 힌트 병합
        merged = {
            tag: {
                "count": int(meta["count"]),
                "category": str(meta["category"]),
            }
            for tag, meta in base.items()
        }
        for tag, meta in llm_hints.items():
            if tag in merged:
                merged[tag]["count"] = int(merged[tag]["count"]) + int(meta["count"])
            else:
                merged[tag] = {
                    "count": int(meta["count"]),
                    "category": str(meta["category"]),
                }
        return merged
