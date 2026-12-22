"""Local image storage with signed, time-limited URLs."""

from __future__ import annotations

import hashlib
import hmac
import time
from pathlib import Path
from uuid import uuid4

from app.config import APP_SECRET

UPLOAD_DIR = Path(__file__).resolve().parents[2] / "uploads"
URL_TTL = 7 * 24 * 3600


def _safe_name(filename: str) -> str:
    name = Path(filename or "upload.jpg").name
    return "".join(ch for ch in name if ch.isalnum() or ch in "._-") or "upload.jpg"


def _sign(kind: str, user_id: int, name: str, expires: int) -> str:
    message = f"{kind}/{user_id}/{name}:{expires}".encode()
    return hmac.new(APP_SECRET.encode(), message, hashlib.sha256).hexdigest()


def make_url(kind: str, user_id: int, name: str, expires: int | None = None) -> str:
    exp = expires if expires is not None else int(time.time()) + URL_TTL
    return f"/api/images/{kind}/{user_id}/{name}?expires={exp}&sig={_sign(kind, user_id, name, exp)}"


def upload_image(image_bytes: bytes, filename: str, *, user_id: int, kind: str) -> str:
    """Store bytes under uploads/{kind}/{user_id}/ and return a signed relative URL."""
    name = f"{uuid4().hex}-{_safe_name(filename)}"
    folder = UPLOAD_DIR / kind / str(user_id)
    folder.mkdir(parents=True, exist_ok=True)
    (folder / name).write_bytes(image_bytes)
    return make_url(kind, user_id, name)


def resolve_image(kind: str, user_id: int, name: str, expires: int, sig: str) -> Path | None:
    if kind not in ("logo", "product") or not name or Path(name).name != name:
        return None
    if expires < int(time.time()) or not hmac.compare_digest(sig, _sign(kind, user_id, name, expires)):
        return None
    path = UPLOAD_DIR / kind / str(user_id) / name
    return path if path.is_file() else None
