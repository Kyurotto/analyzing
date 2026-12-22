import base64
import os
import sys
import unittest
from decimal import Decimal
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from fastapi.testclient import TestClient

from app.main import app
from app.routes.deps import current_user_id

PNG = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFAAH/q842iQAAAABJRU5ErkJggg=="
)


class ScanCursor:
    lastrowid = 42

    def __init__(self):
        self.select_row = {
            "product_id": 1,
            "brand_id": 2,
            "category_id": 3,
            "brand": "Nike",
            "category": "Shoes",
            "model": "Air Force 1",
            "min_price": Decimal("4500.00"),
            "max_price": Decimal("6000.00"),
            "currency": "PHP",
            "source": "illustrative seed",
        }
        self.inserts = []

    def execute(self, sql, params=()):
        if "INSERT INTO product_scans" in sql:
            self.inserts.append(params)

    def fetchone(self):
        return self.select_row


class ScanConn:
    def __init__(self):
        self.cur = ScanCursor()

    def cursor(self, *args, **kwargs):
        return self.cur

    def commit(self):
        pass

    def close(self):
        pass


class ProductScanPricingTests(unittest.TestCase):
    def test_product_detect_uses_reference_price_and_saves_product_ids(self):
        conn = ScanConn()
        app.dependency_overrides[current_user_id] = lambda: 1
        try:
            with patch("app.routes.scan.get_connection", return_value=conn), \
                 patch("app.routes.scan.upload_image", return_value="/api/images/product/1/x.png"):
                client = TestClient(app)
                response = client.post(
                    "/api/product-detect",
                    files={"image": ("x.png", PNG, "image/png")},
                    data={"category": "Shoes"},
                )
        finally:
            app.dependency_overrides.clear()
        self.assertEqual(response.status_code, 200, response.text)
        body = response.json()
        self.assertEqual(body["possible_model"], "Air Force 1")
        self.assertEqual(body["ref_min"], 4500.0)
        self.assertEqual(body["ref_max"], 6000.0)
        self.assertEqual(body["reference_price"], "₱4,500–₱6,000")
        self.assertEqual(body["price_match"], "exact")
        self.assertEqual(body["product_id"], 1)
        self.assertEqual(body["scan_id"], 42)
        insert_params = conn.cur.inserts[0]
        self.assertEqual(insert_params[:4], (1, 2, 3, 1))


if __name__ == "__main__":
    unittest.main()
