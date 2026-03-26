from __future__ import annotations

import json


class LightPromptBuilder:
    """LLM 프롬프트 빌더.

    카테고리 구조(5종)만 도메인 고정값으로 유지하고,
    키워드·테마 태그는 LLM이 리뷰 내용에서 자유롭게 추출한다.
    고정 태그 목록 없음.
    """

    FIXED_CATEGORIES = ["taste", "portion", "hygiene", "service", "delivery"]
    CATEGORY_LABELS = {
        "taste": "맛",
        "portion": "양/가격",
        "hygiene": "위생/포장",
        "service": "서비스",
        "delivery": "배달",
    }

    def build_developer_prompt(self) -> str:
        return (
            "너는 한국어 음식점 리뷰 분석 전문가다. "
            "입력된 리뷰들을 읽고 각 리뷰에 대해 다음을 JSON으로 반환하라.\n"
            "1. sentimentScore: -1.0(매우 부정) ~ 1.0(매우 긍정) 연속값\n"
            "2. categories: 리뷰에서 명시적으로 언급된 카테고리 목록\n"
            "   허용 카테고리: taste(맛), portion(양/가격), hygiene(위생/포장), "
            "service(서비스), delivery(배달)\n"
            "   각 항목에 polarity(positive/negative)와 intensity(weak/moderate/strong) 포함\n"
            "3. keywords: 리뷰의 핵심 특징을 나타내는 한국어 명사형 표현 (최대 3개)\n"
            "   규칙: 2~4어절 이내 명사구로 표준화하라. 같은 의미의 변형('바삭함'·'바삭한 식감')은 "
            "가장 간결한 하나만 사용하라. 구어체·슬랭('미쳤다', '폼 미쳤다')은 제외하라.\n"
            "   예: '바삭한 치킨', '푸짐한 양', '느린 배달', '친절한 응대'\n"
            "4. themes: 이 리뷰가 어울리는 상황/목적 태그 (최대 3개, # 접두사 포함, 자유롭게 생성)\n"
            "   예: '#야식추천', '#가성비', '#가족식사', '#재주문각'\n"
            "순수 JSON만 반환하라. 설명·번역투·과장된 추측 금지."
        )

    def build_batch_prompt(self, reviews: list[dict]) -> str:
        prompt = {
            "task": "리뷰 배치 분석",
            "categories": self.CATEGORY_LABELS,
            "rules": [
                "카테고리는 리뷰에서 명시적으로 언급된 것만 포함하라",
                "keywords는 고정 목록 없이 리뷰 내용에서 자연스럽게 추출하라",
                "themes는 # 접두사를 붙여 자유롭게 생성하라",
                "sentimentScore는 전체 리뷰 느낌을 반영한 연속값으로 부여하라",
                "소비자 요약(consumerSummary)에는 부정 표현을 포함하지 마라",
            ],
            "examples": [
                {
                    "content": "치킨이 진짜 바삭하고 양도 엄청 많아서 완전 만족! 배달도 빨랐어요.",
                    "output": {
                        "sentimentScore": 0.9,
                        "categories": [
                            {"name": "taste", "polarity": "positive", "intensity": "strong"},
                            {"name": "portion", "polarity": "positive", "intensity": "strong"},
                            {"name": "delivery", "polarity": "positive", "intensity": "moderate"},
                        ],
                        "keywords": ["바삭한 치킨", "푸짐한 양", "빠른 배달"],  # 간결한 명사구
                        "themes": ["#야식추천", "#재주문각"],
                    },
                },
                {
                    "content": "배달이 한 시간 넘게 걸렸고 음식도 다 식어있었어요. 맛은 그냥저냥.",
                    "output": {
                        "sentimentScore": -0.5,
                        "categories": [
                            {"name": "delivery", "polarity": "negative", "intensity": "strong"},
                            {"name": "taste", "polarity": "positive", "intensity": "weak"},
                        ],
                        "keywords": ["늦은 배달", "식어버린 음식"],
                        "themes": [],
                    },
                },
                {
                    "content": "포장이 너무 꼼꼼하고 깔끔해서 좋았어요. 사장님도 친절하시고요.",
                    "output": {
                        "sentimentScore": 0.8,
                        "categories": [
                            {"name": "hygiene", "polarity": "positive", "intensity": "strong"},
                            {"name": "service", "polarity": "positive", "intensity": "moderate"},
                        ],
                        "keywords": ["꼼꼼한 포장", "친절한 사장님"],
                        "themes": ["#깔끔한포장"],
                    },
                },
            ],
            "reviews": [
                {"reviewId": r["review_id"], "content": r["content"]}
                for r in reviews
            ],
            "responseSchema": {
                "reviews": [
                    {
                        "reviewId": 1,
                        "sentimentScore": 0.8,
                        "categories": [
                            {"name": "taste", "polarity": "positive", "intensity": "strong"}
                        ],
                        "keywords": ["바삭한 치킨", "푸짐한 양"],
                        "themes": ["#야식추천"],
                    }
                ],
                "ownerSummary": "점주용 자연스러운 한국어 1~2문장 요약",
                "consumerSummary": "소비자용 긍정 중심 1~2문장 요약",
            },
        }
        return json.dumps(prompt, ensure_ascii=False)
