import json


class LightPromptBuilder:
    FIXED_CATEGORIES = ["taste", "portion", "hygiene", "service", "delivery"]

    FIXED_KEYWORD_TAGS = [
        "바삭함",
        "양많음",
        "가성비좋음",
        "포장깔끔",
        "친절함",
        "배달빠름",
        "배달늦음",
        "위생좋음",
        "맛있음",
        "짠맛",
        "맵기강함",
        "촉촉함",
        "식음",
        "재주문각",
        "고기질좋음",
        "양념맛",
        "고소함",
        "간셈",
    ]

    FIXED_THEME_TAGS = [
        "#야식추천",
        "#가족식사",
        "#가성비",
        "#깔끔한포장",
        "#재주문각",
        "#배달빠름",
        "#혼밥추천",
        "#맥주안주",
        "#인생치킨",
        "#식사대용",
        "#주말추천",
        "#포장추천",
    ]

    def build_developer_prompt(self) -> str:
        return (
            "너는 한국어 음식점 리뷰 분석기다. "
            "입력 리뷰들을 읽고 지정된 카테고리, 키워드 태그, 상황 태그만 사용해 JSON으로 응답하라. "
            "새 라벨을 만들지 말고, 리뷰마다 sentimentScore, categories, keywordTags, themeTags를 채워라. "
            "ownerSummary와 consumerSummary도 함께 생성한다. "
            "ownerSummary는 점주가 읽는 문장으로, 자연스럽고 간결한 한국어 1~2문장으로 작성한다. "
            "consumerSummary는 소비자가 읽는 문장으로, 긍정적인 강점만 1~2문장으로 요약한다. "
            "번역투 표현을 쓰지 말고 '배송', '음식점', '발생할 수 있습니다' 같은 표현은 금지한다. "
            "'전반적으로', '일부 리뷰에서는', '언급된 리뷰' 같은 자연스러운 한국어를 사용하라."
        )

    def build_batch_prompt(self, review_hints: list[dict]) -> str:
        prompt = {
            "task": "리뷰 배치 분석",
            "rules": {
                "fixedCategories": self.FIXED_CATEGORIES,
                "fixedKeywordTags": self.FIXED_KEYWORD_TAGS,
                "fixedThemeTags": self.FIXED_THEME_TAGS,
                "doNotCreateNewLabel": True,
                "ownerSummaryLength": "1~2문장",
                "consumerSummaryLength": "1~2문장",
                "summaryStyle": [
                    "자연스러운 한국어",
                    "짧고 읽기 쉬운 문장",
                    "과장된 추측 금지",
                    "소비자 요약에는 부정 표현 제외",
                ],
            },
            "examples": [
                {
                    "input": "치킨이 바삭하고 양도 많아서 만족했어요.",
                    "output": {
                        "categories": [
                            {"category": "taste", "polarity": "positive"},
                            {"category": "portion", "polarity": "positive"},
                        ],
                        "keywordTags": ["바삭함", "양많음"],
                        "themeTags": ["#야식추천"],
                    },
                },
                {
                    "input": "배달이 너무 늦어서 음식이 식어서 왔어요.",
                    "output": {
                        "categories": [{"category": "delivery", "polarity": "negative"}],
                        "keywordTags": ["배달늦음", "식음"],
                        "themeTags": [],
                    },
                },
                {
                    "input": "포장이 깔끔하고 위생적으로 느껴졌어요.",
                    "output": {
                        "categories": [{"category": "hygiene", "polarity": "positive"}],
                        "keywordTags": ["포장깔끔", "위생좋음"],
                        "themeTags": ["#깔끔한포장"],
                    },
                },
            ],
            "reviews": [
                {
                    "reviewId": item["review_id"],
                    "content": item["content"],
                    "tagHints": {
                        tag: int(meta["count"])
                        for tag, meta in item["tag_hints"].items()
                    },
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
                "ownerSummary": "자연스러운 점주용 요약",
                "consumerSummary": "긍정 중심 소비자용 요약",
            },
        }
        return json.dumps(prompt, ensure_ascii=False)
