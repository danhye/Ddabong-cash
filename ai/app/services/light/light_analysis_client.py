import logging

import httpx

from app.core.config import settings


logger = logging.getLogger(__name__)


class LightAnalysisClient:
    # Light 모드 LLM 호출 클라이언트
    def call(self, *, developer_prompt: str, user_prompt: str) -> str:
        payload = {
            "model": settings.llm_model,
            "messages": [
                {"role": "developer", "content": developer_prompt},
                {"role": "user", "content": user_prompt},
            ],
        }
        headers = {
            "Authorization": f"Bearer {settings.llm_api_key}",
            "Content-Type": "application/json",
        }
        timeout = httpx.Timeout(connect=10.0, write=20.0, read=90.0, pool=90.0)
        with httpx.Client(timeout=timeout) as client:
            response = client.post(
                f"{settings.llm_base_url}/chat/completions",
                headers=headers,
                json=payload,
            )
            if response.is_error:
                logger.warning(
                    "LLM 호출 실패 status=%s body=%s",
                    response.status_code,
                    response.text,
                )
            response.raise_for_status()
            logger.info(
                "LLM 호출 성공 model=%s status=%s",
                settings.llm_model,
                response.status_code,
            )
            return response.json()["choices"][0]["message"]["content"]
