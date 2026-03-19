# Config settings\nfrom pydantic import BaseSettings\nclass Settings(BaseSettings):\n    app_name: str = 'ai-app'\nsettings = Settings()\n
