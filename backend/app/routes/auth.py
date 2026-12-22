from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm

from app.db import get_connection
from app.models.schemas import LoginIn, RegisterIn
from app.services.auth import hash_password, make_token, verify_password

router = APIRouter()


@router.post("/register", status_code=status.HTTP_201_CREATED)
def register(data: RegisterIn):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO users (email, name, password_hash, role) VALUES (%s, %s, %s, 'user')",
            (data.email, data.name, hash_password(data.password)),
        )
        conn.commit()
        return {"id": cur.lastrowid, "name": data.name, "email": data.email}
    except Exception as exc:
        conn.rollback()
        if "Duplicate" in str(exc) or "1062" in str(exc):
            raise HTTPException(status_code=409, detail="Email already registered")
        raise
    finally:
        conn.close()


@router.post("/login")
def login(data: LoginIn):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute("SELECT id, email, name, password_hash, role FROM users WHERE email=%s", (data.email,))
        user = cur.fetchone()
        if not user or not verify_password(data.password, user["password_hash"]):
            raise HTTPException(status_code=401, detail="Invalid credentials")
        return {
            "access_token": make_token(user["id"]),
            "token_type": "bearer",
            "user": {"id": user["id"], "name": user["name"], "email": user["email"], "role": user["role"]},
        }
    finally:
        conn.close()


@router.post("/login/form")
def login_form(form: OAuth2PasswordRequestForm = Depends()):
    return login(LoginIn(email=form.username, password=form.password))
