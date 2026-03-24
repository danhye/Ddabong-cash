import os
from dataclasses import dataclass

from dotenv import load_dotenv


load_dotenv()


@dataclass(frozen=True)
class Settings:
    app_name: str = os.getenv("AI_APP_NAME", "ai-app")
    database_url: str = os.getenv("AI_DATABASE_URL", "sqlite:///./ai.db")
    review_threshold_for_clustering: int = int(
        os.getenv("AI_CLUSTERING_THRESHOLD", "30")
    )
    low_mention_ratio: float = float(os.getenv("AI_LOW_MENTION_RATIO", "0.35"))
    llm_provider: str = os.getenv("AI_LLM_PROVIDER", "fallback")
    llm_api_key: str = os.getenv("AI_LLM_API_KEY", "")
    llm_base_url: str = os.getenv("AI_LLM_BASE_URL", "https://api.openai.com/v1")
    llm_model: str = os.getenv("AI_LLM_MODEL", "gpt-4o-mini")


settings = Settings()
