from fastapi import APIRouter, Depends, File, Form, UploadFile

from app.db import get_connection
from app.routes.deps import current_user_id
from app.services.analysis import analyze_logo, analyze_product
from app.services.pricing import estimate_reference_price
from app.services.storage import upload_image

router = APIRouter()


@router.post("/logo-detect")
async def logo_detect(
    image: UploadFile = File(...),
    user_id: int = Depends(current_user_id),
):
    image_bytes = await image.read()
    filename = image.filename or "logo.jpg"
    image_url = upload_image(image_bytes, filename, user_id=user_id, kind="logo")
    result = analyze_logo(image_bytes, filename)
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """INSERT INTO logo_scans
               (user_id, image_url, detected_logo, assessment, confidence)
               VALUES (%s, %s, %s, %s, %s)""",
            (user_id, image_url, result["logo"], result["assessment"], result["confidence"]),
        )
        conn.commit()
        result["scan_id"] = cur.lastrowid
    finally:
        conn.close()
    result["image_url"] = image_url
    return result


@router.post("/product-detect")
async def product_detect(
    image: UploadFile = File(...),
    category: str = Form("Shoes"),
    user_id: int = Depends(current_user_id),
):
    image_bytes = await image.read()
    filename = image.filename or "product.jpg"
    image_url = upload_image(image_bytes, filename, user_id=user_id, kind="product")
    result = analyze_product(image_bytes, filename, category)
    conn = get_connection()
    try:
        estimate = estimate_reference_price(
            result.get("brand"), category, result.get("possible_model"), conn=conn
        )
        if estimate:
            result.update({
                "brand": estimate["brand"] or result["brand"],
                "category": category,
                "ref_min": estimate["min_price"],
                "ref_max": estimate["max_price"],
                "currency": estimate["currency"],
                "reference_price": estimate["reference_price"],
                "price_match": estimate["matched"],
                "price_source": estimate["source"],
                "product_id": estimate["product_id"],
            })
            if estimate["model"]:
                result["possible_model"] = estimate["model"]
        cur = conn.cursor()
        cur.execute(
            """INSERT INTO product_scans
               (user_id, brand_id, category_id, product_id, image_url, assessment, confidence,
                ref_min_price, ref_max_price, currency)
               VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)""",
            (
                user_id,
                estimate["brand_id"] if estimate else None,
                estimate["category_id"] if estimate else None,
                estimate["product_id"] if estimate else None,
                image_url,
                result["assessment"],
                result["confidence"],
                result["ref_min"],
                result["ref_max"],
                result["currency"],
            ),
        )
        conn.commit()
        result["scan_id"] = cur.lastrowid
    finally:
        conn.close()
    result["image_url"] = image_url
    return result
