import base64
import hashlib
import hmac
import os

from app.config import APP_SECRET


def hash_password(password: str) -> str:
    salt = os.urandom(16)
    key = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, 120_000)
    return f"{salt.hex()}:{key.hex()}"


def verify_password(password: str, stored: str) -> bool:
    try:
        salt_hex, key_hex = stored.split(":", 1)
        key = hashlib.pbkdf2_hmac("sha256", password.encode(), bytes.fromhex(salt_hex), 120_000)
        return hmac.compare_digest(key.hex(), key_hex)
    except (ValueError, TypeError):
        return False


def make_token(user_id: int) -> str:
    payload = str(user_id).encode()
    sig = hmac.new(APP_SECRET.encode(), payload, hashlib.sha256).hexdigest().encode()
    return base64.urlsafe_b64encode(payload + b"." + sig).decode()


def user_id_from_token(token: str) -> int | None:
    try:
        payload, sig = base64.urlsafe_b64decode(token.encode()).rsplit(b".", 1)
        expected = hmac.new(APP_SECRET.encode(), payload, hashlib.sha256).hexdigest().encode()
        if not hmac.compare_digest(sig, expected):
            return None
        return int(payload.decode())
    except (ValueError, TypeError):
        return None
