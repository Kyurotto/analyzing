import os
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()

APP_NAME = "LogoGuard API"
DB_HOST = os.getenv("DB_HOST", "127.0.0.1")
DB_PORT = int(os.getenv("DB_PORT", "3306"))
DB_NAME = os.getenv("DB_NAME", "logoguard")
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")
APP_SECRET = os.getenv("APP_SECRET", "dev-only-change-me")
CORS_ORIGINS = os.getenv("CORS_ORIGINS", "*")
MODEL_ARTIFACT = os.getenv(
    "MODEL_ARTIFACT",
    str(Path(__file__).resolve().parents[2] / "ai" / "models" / "classifier.json"),
)


def parse_origins(raw: str) -> list[str]:
    origins = [origin.strip() for origin in raw.split(",") if origin.strip()]
    return origins or ["*"]
