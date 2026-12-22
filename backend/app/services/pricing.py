from app.db import get_connection


def compare_price(seller_price: float, min_price: float, max_price: float) -> str:
    if seller_price < min_price:
        return "Below Reference"
    if seller_price > max_price:
        return "Above Reference"
    return "Within Reference"


def format_php_range(min_price: float, max_price: float) -> str:
    def amount(value: float) -> str:
        value = float(value)
        return f"{value:,.0f}" if value.is_integer() else f"{value:,.2f}"

    return f"₱{amount(min_price)}–₱{amount(max_price)}"


def _exact_price(cur, brand: str | None, category: str, model: str | None):
    sql = """SELECT p.id AS product_id, b.id AS brand_id, b.name AS brand,
                    c.id AS category_id, c.name AS category, p.model_name AS model,
                    pp.min_price, pp.max_price, pp.currency, pp.source
             FROM products p
             JOIN brands b ON b.id=p.brand_id
             JOIN categories c ON c.id=p.category_id
             JOIN product_prices pp ON pp.product_id=p.id
             WHERE c.name=%s"""
    params: list = [category]
    if brand:
        sql += " AND b.name=%s"
        params.append(brand)
    if model:
        sql += " AND p.model_name=%s"
        params.append(model)
    sql += " ORDER BY pp.updated_at DESC, pp.id DESC LIMIT 1"
    cur.execute(sql, tuple(params))
    return cur.fetchone()


def _aggregate_price(cur, brand: str | None, category: str):
    sql = """SELECT MIN(pp.min_price) AS min_price, MAX(pp.max_price) AS max_price,
                    MIN(pp.currency) AS currency, MIN(c.id) AS category_id"""
    if brand:
        sql += ", MIN(b.id) AS brand_id"
    sql += """ FROM products p
              JOIN brands b ON b.id=p.brand_id
              JOIN categories c ON c.id=p.category_id
              JOIN product_prices pp ON pp.product_id=p.id
              WHERE c.name=%s"""
    params: list = [category]
    if brand:
        sql += " AND b.name=%s"
        params.append(brand)
    cur.execute(sql, tuple(params))
    return cur.fetchone()


def estimate_reference_price(
    brand: str | None,
    category: str,
    model: str | None = None,
    *,
    conn=None,
) -> dict | None:
    """Estimate a PHP reference range: exact model first, then brand+category, then category."""
    own_conn = conn is None
    if own_conn:
        conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        row = _exact_price(cur, brand, category, model)
        matched = "exact"
        if row is None:
            matched = "brand_category"
            if brand:
                row = _aggregate_price(cur, brand, category)
                if row is not None and row.get("min_price") is None:
                    row = None
            if row is None:
                matched = "category"
                row = _aggregate_price(cur, None, category)
        if row is None or row.get("min_price") is None or row.get("max_price") is None:
            return None
        min_price = float(row["min_price"])
        max_price = float(row["max_price"])
        return {
            "product_id": row.get("product_id"),
            "brand_id": row.get("brand_id"),
            "category_id": row.get("category_id"),
            "brand": row.get("brand") or brand,
            "category": row.get("category") or category,
            "model": row.get("model"),
            "min_price": min_price,
            "max_price": max_price,
            "currency": row.get("currency") or "PHP",
            "source": row.get("source") or "product_prices aggregate",
            "matched": matched,
            "reference_price": format_php_range(min_price, max_price),
        }
    finally:
        if own_conn:
            conn.close()
