from app.db import get_connection


def _fetch_all(query: str, params: tuple = ()) -> list[dict]:
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(query, params)
        return cur.fetchall()
    finally:
        conn.close()


def get_stats() -> dict:
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(
            """SELECT
                 (SELECT COUNT(*) FROM users) AS users,
                 (SELECT COUNT(*) FROM logo_scans) AS logo_scans,
                 (SELECT COUNT(*) FROM product_scans) AS product_scans,
                 (SELECT COUNT(*) FROM products) AS products,
                 (SELECT COUNT(*) FROM product_prices) AS prices,
                 (SELECT COUNT(*) FROM price_comparisons) AS comparisons"""
        )
        return cur.fetchone() or {}
    finally:
        conn.close()


def get_users() -> list[dict]:
    return _fetch_all(
        "SELECT id, email, name, role, created_at FROM users ORDER BY created_at DESC, id DESC"
    )


def get_scans(limit: int = 100) -> list[dict]:
    sql = """SELECT ls.id, 'logo' AS type, u.email AS user_email, b.name AS brand,
                    NULL AS category, ls.detected_logo AS model, ls.assessment,
                    ls.confidence, NULL AS ref_min_price, NULL AS ref_max_price, ls.created_at
             FROM logo_scans ls
             LEFT JOIN users u ON u.id=ls.user_id
             LEFT JOIN brands b ON b.id=ls.brand_id
             UNION ALL
             SELECT ps.id, 'product' AS type, u.email AS user_email, b.name AS brand,
                    c.name AS category, p.model_name AS model, ps.assessment,
                    ps.confidence, ps.ref_min_price, ps.ref_max_price, ps.created_at
             FROM product_scans ps
             LEFT JOIN users u ON u.id=ps.user_id
             LEFT JOIN brands b ON b.id=ps.brand_id
             LEFT JOIN categories c ON c.id=ps.category_id
             LEFT JOIN products p ON p.id=ps.product_id
             ORDER BY created_at DESC LIMIT %s"""
    return _fetch_all(sql, (limit,))


def get_prices() -> list[dict]:
    return _fetch_all(
        """SELECT pp.id AS price_id, pp.product_id, p.model_name, b.name AS brand,
                  c.name AS category, pp.min_price, pp.max_price, pp.currency,
                  pp.condition_label, pp.source, pp.updated_at
           FROM product_prices pp
           JOIN products p ON p.id=pp.product_id
           JOIN brands b ON b.id=p.brand_id
           JOIN categories c ON c.id=p.category_id
           ORDER BY b.name, c.name, p.model_name, pp.id"""
    )


def update_price(price_id: int, min_price: float, max_price: float, condition_label: str, source: str | None) -> dict | None:
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(
            """UPDATE product_prices
               SET min_price=%s, max_price=%s, condition_label=%s, source=%s
               WHERE id=%s""",
            (min_price, max_price, condition_label, source, price_id),
        )
        if cur.rowcount == 0:
            conn.rollback()
            return None
        conn.commit()
        cur = conn.cursor(dictionary=True)
        cur.execute(
            """SELECT pp.id AS price_id, pp.product_id, p.model_name, b.name AS brand,
                      c.name AS category, pp.min_price, pp.max_price, pp.currency,
                      pp.condition_label, pp.source, pp.updated_at
               FROM product_prices pp
               JOIN products p ON p.id=pp.product_id
               JOIN brands b ON b.id=p.brand_id
               JOIN categories c ON c.id=p.category_id
               WHERE pp.id=%s""",
            (price_id,),
        )
        return cur.fetchone()
    finally:
        conn.close()
