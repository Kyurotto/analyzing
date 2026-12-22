from app.db import get_connection


def fetch_all(query: str, params: tuple = ()) -> list[dict]:
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(query, params)
        return cur.fetchall()
    finally:
        conn.close()


def get_brands():
    return fetch_all("SELECT id, name FROM brands ORDER BY name")


def get_categories():
    return fetch_all("SELECT id, name FROM categories ORDER BY name")


def get_products(brand_id: int | None = None, category_id: int | None = None):
    sql = """SELECT p.id, p.model_name, b.name AS brand, c.name AS category
             FROM products p JOIN brands b ON b.id=p.brand_id
             JOIN categories c ON c.id=p.category_id WHERE 1=1"""
    params = []
    if brand_id is not None:
        sql += " AND p.brand_id=%s"
        params.append(brand_id)
    if category_id is not None:
        sql += " AND p.category_id=%s"
        params.append(category_id)
    return fetch_all(sql + " ORDER BY b.name, c.name, p.model_name", tuple(params))


def get_prices(brand_id: int | None = None, category_id: int | None = None):
    sql = """SELECT p.id AS product_id, p.model_name, b.name AS brand, c.name AS category,
                    pp.min_price, pp.max_price, pp.currency, pp.condition_label, pp.source, pp.updated_at
             FROM product_prices pp JOIN products p ON p.id=pp.product_id
             JOIN brands b ON b.id=p.brand_id JOIN categories c ON c.id=p.category_id WHERE 1=1"""
    params = []
    if brand_id is not None:
        sql += " AND p.brand_id=%s"
        params.append(brand_id)
    if category_id is not None:
        sql += " AND p.category_id=%s"
        params.append(category_id)
    return fetch_all(sql + " ORDER BY b.name, c.name, p.model_name", tuple(params))
