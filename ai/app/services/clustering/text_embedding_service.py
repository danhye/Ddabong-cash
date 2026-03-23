import hashlib
import logging
import math
import re

from app.clients.embedding_client import EmbeddingClient
from app.core.config import settings


logger = logging.getLogger(__name__)


class TextEmbeddingService:
    TOKEN_PATTERN = re.compile(r"[0-9가-힣]+")

    def __init__(self) -> None:
        # 임베딩 클라이언트 초기화
        self.embedding_client = EmbeddingClient()
        self.dimension = settings.embedding_dimension

    def embed_texts(self, texts: list[str]) -> list[list[float]]:
        # 다중 텍스트 임베딩 생성 메서드
        if not texts:
            return []

        # API 임베딩 우선 사용
        if settings.llm_api_key:
            try:
                return self._embed_with_api(texts)
            except Exception as exc:
                logger.warning("임베딩 API 실패로 fallback 사용 reason=%s", exc)

        # fallback 임베딩 사용
        return [self._embed_with_fallback(text) for text in texts]

    def _embed_with_api(self, texts: list[str]) -> list[list[float]]:
        # 임베딩 API 호출 메서드
        results: list[list[float]] = []
        batch_size = max(settings.embedding_batch_size, 1)
        for start in range(0, len(texts), batch_size):
            batch = texts[start : start + batch_size]
            results.extend(self.embedding_client.embed_texts(batch))
        return results

    def _embed_with_fallback(self, text: str) -> list[float]:
        # 규칙 기반 fallback 임베딩 메서드
        tokens = self._tokenize(text)
        vector = [0.0] * self.dimension
        if not tokens:
            return vector

        # 토큰별 해시 벡터 누적
        for token in tokens:
            digest = hashlib.sha256(token.encode("utf-8")).digest()
            index = int.from_bytes(digest[:2], "big") % self.dimension
            sign = 1.0 if digest[2] % 2 == 0 else -1.0
            weight = 1.0 + (digest[3] / 255.0)
            vector[index] += sign * weight

        # 벡터 정규화
        norm = math.sqrt(sum(value * value for value in vector))
        if norm == 0:
            return vector
        return [round(value / norm, 6) for value in vector]

    def _tokenize(self, text: str) -> list[str]:
        # 한국어 토큰 분리 메서드
        return self.TOKEN_PATTERN.findall(text.lower())
