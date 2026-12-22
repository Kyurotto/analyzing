from fastapi import APIRouter, Depends, HTTPException, Query

from app.db import get_connection
from app.models.schemas import PriceCompareIn
from app.routes.deps import current_user_id
from app.services.pricing import compare_price

router = APIRouter()

DISCLAIMER = "Informational only; price does not prove authenticity."


@router.post("/price-compare")
def price_compare(data: PriceCompareIn, user_id: int = Depends(current_user_id)):
    result = compare_price(data.seller_price, data.min_price, data.max_price)
    return {
        "seller_price": data.seller_price,
        "min_price": data.min_price,
        "max_price": data.max_price,
        "currency": "PHP",
        "result": result,
        "disclaimer": DISCLAIMER,
    }


@router.post("/price-compare/scan/{product_scan_id}")
def price_compare_scan(
    product_scan_id: int,
    seller_price: float = Query(gt=0),
    user_id: int = Depends(current_user_id),
):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(
            "SELECT ref_min_price, ref_max_price FROM product_scans WHERE id=%s AND user_id=%s",
            (product_scan_id, user_id),
        )
        scan = cur.fetchone()
        if scan is None:
            raise HTTPException(status_code=404, detail="Product scan not found")
        if scan["ref_min_price"] is None or scan["ref_max_price"] is None:
            raise HTTPException(status_code=400, detail="Product scan has no reference price")
        min_price = float(scan["ref_min_price"])
        max_price = float(scan["ref_max_price"])
        if max_price <= 0:
            raise HTTPException(status_code=400, detail="Product scan has no reference price")
        result = compare_price(seller_price, min_price, max_price)
        cur = conn.cursor()
        cur.execute(
            """INSERT INTO price_comparisons
               (product_scan_id, seller_price, ref_min_price, ref_max_price, result)
               VALUES (%s, %s, %s, %s, %s)""",
            (product_scan_id, seller_price, min_price, max_price, result),
        )
        conn.commit()
        return {
            "comparison_id": cur.lastrowid,
            "product_scan_id": product_scan_id,
            "seller_price": seller_price,
            "min_price": min_price,
            "max_price": max_price,
            "currency": "PHP",
            "result": result,
            "disclaimer": DISCLAIMER,
        }
    finally:
        conn.close()
