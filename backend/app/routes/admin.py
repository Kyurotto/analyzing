from fastapi import APIRouter, Depends, HTTPException, Query

from app.models.schemas import PriceUpdateIn
from app.routes.deps import current_admin
from app.services import admin as admin_service

router = APIRouter(prefix="/admin", dependencies=[Depends(current_admin)])


@router.get("/stats")
def stats():
    return admin_service.get_stats()


@router.get("/users")
def users():
    return admin_service.get_users()


@router.get("/scans")
def scans(limit: int = Query(default=100, ge=1, le=500)):
    return admin_service.get_scans(limit)


@router.get("/prices")
def prices():
    return admin_service.get_prices()


@router.put("/prices/{price_id}")
def update_price(price_id: int, data: PriceUpdateIn):
    if data.min_price > data.max_price:
        raise HTTPException(status_code=422, detail="min_price must be <= max_price")
    row = admin_service.update_price(
        price_id,
        data.min_price,
        data.max_price,
        data.condition_label,
        data.source,
    )
    if row is None:
        raise HTTPException(status_code=404, detail="Price row not found")
    return row
