from fastapi import APIRouter, Depends

from app.db import get_connection
from app.routes.deps import current_user_id

router = APIRouter()


@router.get("/history")
def history(user_id: int = Depends(current_user_id)):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute("""SELECT ls.id, 'logo' AS type, b.name AS brand, ls.detected_logo AS label,
                              ls.assessment, ls.confidence, ls.created_at
                       FROM logo_scans ls
                       LEFT JOIN brands b ON b.id=ls.brand_id
                       WHERE ls.user_id=%s""", (user_id,))
        logo = cur.fetchall()
        cur.execute("""SELECT ps.id, 'product' AS type, b.name AS brand, c.name AS category,
                              p.model_name AS label, ps.assessment, ps.confidence,
                              ps.ref_min_price, ps.ref_max_price, ps.currency,
                              pc.seller_price, pc.result AS price_result, ps.created_at
                       FROM product_scans ps
                       LEFT JOIN brands b ON b.id=ps.brand_id
                       LEFT JOIN categories c ON c.id=ps.category_id
                       LEFT JOIN products p ON p.id=ps.product_id
                       LEFT JOIN price_comparisons pc ON pc.product_scan_id=ps.id
                       WHERE ps.user_id=%s""", (user_id,))
        products = cur.fetchall()
        return {"logo_scans": logo, "product_scans": products}
    finally:
        conn.close()
