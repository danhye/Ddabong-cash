import json


class LightPromptBuilder:
    # 고정 카테고리 목록
    FIXED_CATEGORIES = ["taste", "portion", "hygiene", "service", "delivery"]

    # 고정 키워드 태그 목록
    FIXED_KEYWORD_TAGS = [
        "바삭함",
        "양많음",
        "가성비좋음",
        "포장깔끔",
        "친절함",
        "배달빠름",
        "서비스좋음",
        "건강한",
        "신선한",
        "꾸덕한",
        "매콤한",
        "달달한",
        "느끼해요",
        "짜요",
        "싱거워요",
        "퍽퍽해요",
        "눅눅해요",
        "매워요",
    ]

    # 고정 상황 태그 목록
    FIXED_THEME_TAGS = [
        "#야식추천",
        "#깔끔한포장",
        "#재주문각",
        "#혼밥추천",
        "#술안주추천",
        "#가족식사",
        "#배달맛집",
        "#다이어트",
        "#인생식당",
        "#친구와함께",
        "#연인과함께",
        "#아이가좋아해요",
    ]

    # 개발자 프롬프트 생성 메서드
    def build_developer_prompt(self) -> str:
        return (
            "리뷰를 읽고 고정 카테고리와 고정 태그만 사용해 분석하세요. "
            "새 라벨은 만들지 말고 JSON만 반환하세요."
        )

    # 배치 프롬프트 생성 메서드
    def build_batch_prompt(self, review_hints: list[dict]) -> str:
        prompt = {
            "task": "리뷰 일괄 분석",
            "rules": {
                "fixedCategories": self.FIXED_CATEGORIES,
                "fixedKeywordTags": self.FIXED_KEYWORD_TAGS,
                "fixedThemeTags": self.FIXED_THEME_TAGS,
                "doNotCreateNewLabel": True,
                "ownerSummaryLength": "1~2문장",
                "consumerSummaryLength": "1~2문장",
            },
            "examples": [
                {
                    "input": "음식이 혜자스러워요",
                    "output": {
                        "categories": [{"category": "portion", "polarity": "positive"}],
                        "keywordTags": ["양많음", "가성비좋음"],
                        "themeTags": [],
                    },
                },
                {
                    "input": "간이 짜고 고기가 질겨요",
                    "output": {
                        "categories": [{"category": "taste", "polarity": "negative"}],
                        "keywordTags": ["짜요", "퍽퍽해요"],
                        "themeTags": [],
                    },
                },
                {
                    "input": "배달이 너무 늦었어요",
                    "output": {
                        "categories": [{"category": "delivery", "polarity": "negative"}],
                        "keywordTags": [],
                        "themeTags": [],
                    },
                },
                {
                    "input": "사장님이 불친절해요",
                    "output": {
                        "categories": [{"category": "service", "polarity": "negative"}],
                        "keywordTags": [],
                        "themeTags": [],
                    },
                },
                {
                    "input": "포장이 깔끔하고 신선한 느낌이에요",
                    "output": {
                        "categories": [{"category": "hygiene", "polarity": "positive"}],
                        "keywordTags": ["포장깔끔", "신선한"],
                        "themeTags": ["#깔끔한포장"],
                    },
                },
                {
                    "input": "눅눅하고 포장이 새서 아쉬웠어요",
                    "output": {
                        "categories": [
                            {"category": "taste", "polarity": "negative"},
                            {"category": "hygiene", "polarity": "negative"}
                        ],
                        "keywordTags": ["눅눅해요"],
                        "themeTags": [],
                    },
                },
                {
                    "input": "매콤하고 달달해서 친구와 야식으로 먹기 좋았어요",
                    "output": {
                        "categories": [{"category": "taste", "polarity": "positive"}],
                        "keywordTags": ["매콤한", "달달한"],
                        "themeTags": ["#친구와함께", "#야식추천"],
                    },
                },
                {
                    "input": "조금 느끼하고 간이 싱거워서 아쉬웠어요",
                    "output": {
                        "categories": [{"category": "taste", "polarity": "negative"}],
                        "keywordTags": ["느끼해요", "싱거워요"],
                        "themeTags": [],
                    },
                },
                {
                    "input": "건강하고 신선해서 다이어트할 때 먹기 좋아요",
                    "output": {
                        "categories": [{"category": "taste", "polarity": "positive"}],
                        "keywordTags": ["건강한", "신선한"],
                        "themeTags": ["#다이어트"],
                    },
                },
            ],
            "reviews": [
                {
                    "reviewId": item["review_id"],
                    "content": item["content"],
                    "tagHints": item["tag_hints"],
                }
                for item in review_hints
            ],
            "responseSchema": {
                "reviews": [
                    {
                        "reviewId": 1,
                        "sentimentScore": 0.3,
                        "categories": [{"category": "taste", "polarity": "positive"}],
                        "keywordTags": ["바삭함"],
                        "themeTags": ["#야식추천"],
                    }
                ],
                "ownerSummary": "점주용 요약",
                "consumerSummary": "소비자용 요약",
            },
        }
        return json.dumps(prompt, ensure_ascii=False)
