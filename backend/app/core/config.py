from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict

# >------------------------------------------------------------------- Constants
BACKEND_DIR = Path(__file__).resolve().parents[2]
DATA_DIR = BACKEND_DIR / "data"
MEDIA_DIR = BACKEND_DIR / "media"
DATABASE_URL = f"sqlite:///{(DATA_DIR / 'app.db').as_posix()}"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=BACKEND_DIR / ".env")

    base_url: str = "http://localhost:8000"
    session_ttl_hours: int = 720


settings = Settings()
