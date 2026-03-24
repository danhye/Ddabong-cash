import logging

import httpx

from app.core.config import settings


logger = logging.getLogger(__name__)


class EmbeddingClient:
    # OpenAI 호환 임베딩 호출 클라이언트
    def embed_texts(self, texts: list[str]) -> list[list[float]]:
        # 빈 입력 처리
        if not texts:
            return []

        # 요청 본문 구성
        payload = {
            "model": settings.embedding_model,
            "input": texts,
            "encoding_format": "float",
        }
        if settings.embedding_dimension > 0:
            payload["dimensions"] = settings.embedding_dimension

        # 인증 헤더 구성
        headers = {
            "Authorization": f"Bearer {settings.llm_api_key}",
            "Content-Type": "application/json",
        }

        # 임베딩 API 호출
        timeout = httpx.Timeout(connect=10.0, write=30.0, read=90.0, pool=90.0)
        with httpx.Client(timeout=timeout) as client:
            response = client.post(
                f"{settings.llm_base_url}/embeddings",
                headers=headers,
                json=payload,
            )
            if response.is_error:
                logger.warning(
                    "임베딩 호출 실패 status=%s body=%s",
                    response.status_code,
                    response.text,
                )
            response.raise_for_status()

        # 응답 파싱
        body = response.json()
        embeddings = [item["embedding"] for item in body["data"]]

        # 호출 결과 로깅
        logger.info(
            "임베딩 호출 성공 model=%s count=%s totalTokens=%s",
            settings.embedding_model,
            len(embeddings),
            body.get("usage", {}).get("total_tokens"),
        )
        return embeddings
