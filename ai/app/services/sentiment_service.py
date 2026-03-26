from __future__ import annotations

import re
import logging


logger = logging.getLogger(__name__)


class SentimentService:
    """리뷰 텍스트 전처리기.

    규칙 기반 키워드 매칭 없이 LLM에 전달할 최소한의 정규화만 수행한다.
    실제 감성 분석·카테고리 분류는 LightAnalysisService(LLM 배치)가 담당한다.
    """

    def prepare(self, review_id: int, content: str, user_id: int = 0) -> dict:
        normalized = self._normalize(content)
        return {
            "review_id": review_id,
            "user_id": user_id,
            "content": content,
            "normalized_content": normalized,
        }

    # ReviewAnalysisService 하위 호환 — prepare() 위임
    def analyze(self, review_id: int, content: str, user_id: int = 0) -> dict:
        return self.prepare(review_id=review_id, content=content, user_id=user_id)

    def _normalize(self, text: str) -> str:
        """공백 정규화·소문자 변환만 수행. 하드코딩된 슬랭 치환 없음."""
        return re.sub(r"\s+", " ", text.lower().strip())
