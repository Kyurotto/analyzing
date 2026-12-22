from fastapi import APIRouter, HTTPException, Query

from app.services.catalog import get_brands, get_categories, get_products, get_prices
from app.services.pricing import estimate_reference_price

router = APIRouter()


@router.get("/brands")
def brands():
    return get_brands()


@router.get("/categories")
def categories():
    return get_categories()


@router.get("/products")
def products(brand_id: int | None = Query(default=None), category_id: int | None = Query(default=None)):
    return get_products(brand_id, category_id)


@router.get("/prices")
def prices(brand_id: int | None = Query(default=None), category_id: int | None = Query(default=None)):
    return get_prices(brand_id, category_id)


@router.get("/price-estimate")
def price_estimate(
    category: str = Query(min_length=1, max_length=100),
    brand: str | None = Query(default=None, max_length=100),
    model: str | None = Query(default=None, max_length=255),
):
    estimate = estimate_reference_price(brand, category, model)
    if estimate is None:
        raise HTTPException(status_code=404, detail="No reference price found")
    return estimate
