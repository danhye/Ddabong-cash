import re
from collections import Counter


class SentimentService:
    # 카테고리별 규칙 힌트 정의
    CATEGORY_RULES = {
        "taste": {
            "positive": ["맛있", "바삭", "고소", "쫄깃", "촉촉", "양념", "풍미", "담백"],
            "negative": ["짜", "싱겁", "느끼", "비리", "탄", "맛없", "딱딱", "질기"],
        },
        "portion": {
            "positive": ["푸짐", "양많", "든든", "넉넉", "혜자", "가성비", "실하다"],
            "negative": ["적", "양적", "부족", "아쉽", "창렬"],
        },
        "hygiene": {
            "positive": ["깔끔", "청결", "위생", "깨끗", "포장깔끔"],
            "negative": ["지저분", "불결", "눅눅", "새", "흘러", "위생별로"],
        },
        "service": {
            "positive": ["친절", "응대", "서비스좋", "센스", "빠른응대"],
            "negative": ["불친절", "응대별로", "무성의", "불편"],
        },
        "delivery": {
            "positive": ["빠른배달", "빨랐", "신속", "정시", "따뜻"],
            "negative": ["늦", "지연", "식었", "차갑", "배달별로", "오래걸"],
        },
    }

    # 정규 태그 힌트 정의
    TAG_HINTS = {
        "바삭함": ["바삭", "바삭함"],
        "양많음": ["푸짐", "양많", "든든", "넉넉", "혜자", "실하다"],
        "가성비좋음": ["가성비", "혜자", "혜자스럽", "실속"],
        "포장깔끔": ["깔끔", "포장깔끔", "깨끗"],
        "친절함": ["친절", "응대"],
        "배달빠름": ["빠른배달", "빨랐", "신속"],
        "고기질좋음": ["고기질", "촉촉", "쫄깃", "부드럽"],
    }

    # 상황 태그 힌트 정의
    THEME_HINTS = {
        "#야식추천": ["야식"],
        "#깔끔한포장": ["포장", "깔끔"],
        "#혼밥추천": ["혼자", "혼밥", "간단"],
        "#가족식사": ["가족", "아이", "함께"],
        "#재주문각": ["재주문", "또주문", "다시시킬"],
        "#인생치킨": ["인생", "최고", "베스트"],
        "#빠른배달": ["빠른배달", "빨랐", "신속"],
    }

    def analyze(self, review_id: int, content: str, user_id: int = 0) -> dict:
        # 규칙 힌트 추출 메서드
        normalized = self._normalize(content)
        category_hints: dict[str, dict[str, float | int | bool]] = {}
        score_components: list[float] = []

        for category, rules in self.CATEGORY_RULES.items():
            pos = self._count_matches(normalized, rules["positive"])
            neg = self._count_matches(normalized, rules["negative"])
            mentions = pos + neg
            category_score = 0.0 if mentions == 0 else (pos - neg) / mentions
            category_hints[category] = {
                "positive_count": pos,
                "negative_count": neg,
                "score": round(category_score, 3),
                "mentioned": mentions > 0,
            }
            if mentions > 0:
                score_components.append(category_score)

        hint_sentiment = (
            round(sum(score_components) / len(score_components), 3)
            if score_components
            else 0.0
        )

        return {
            "review_id": review_id,
            "user_id": user_id,
            "content": content,
            "normalized_content": normalized,
            "hint_sentiment": hint_sentiment,
            "category_hints": category_hints,
            "tag_hints": dict(self._extract_matches(normalized, self.TAG_HINTS)),
            "theme_hints": dict(self._extract_matches(normalized, self.THEME_HINTS)),
        }

    def _normalize(self, text: str) -> str:
        # 리뷰 텍스트 정규화 메서드
        lowered = text.lower().strip()
        return re.sub(r"\s+", " ", lowered)

    def _count_matches(self, text: str, needles: list[str]) -> int:
        # 규칙 키워드 매칭 수 계산 메서드
        return sum(text.count(needle) for needle in needles)

    def _extract_matches(self, text: str, mapping: dict[str, list[str]]) -> Counter:
        # 규칙 기반 태그 힌트 추출 메서드
        counter: Counter = Counter()
        for tag, needles in mapping.items():
            count = self._count_matches(text, needles)
            if count > 0:
                counter[tag] += count
        return counter
