from fastapi import APIRouter, HTTPException
from fastapi.responses import FileResponse

from app.services.storage import resolve_image

router = APIRouter()


@router.get("/images/{kind}/{user_id}/{filename}")
def get_image(kind: str, user_id: int, filename: str, expires: int, sig: str):
    path = resolve_image(kind, user_id, filename, expires, sig)
    if path is None:
        raise HTTPException(status_code=404, detail="Image not found")
    return FileResponse(path)
