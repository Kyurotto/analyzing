import os
import sys
import unittest
from decimal import Decimal
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from fastapi.testclient import TestClient

from app.main import app
from app.services import pricing


class FakeCursor:
    def __init__(self, rows):
        self.rows = list(rows)
        self.calls = []

    def execute(self, sql, params=()):
        self.calls.append((sql, params))

    def fetchone(self):
        return self.rows.pop(0) if self.rows else None


class FakeConn:
    def __init__(self, rows):
        self.cursor_obj = FakeCursor(rows)

    def cursor(self, *args, **kwargs):
        return self.cursor_obj

    def close(self):
        pass


def _price_row(**overrides):
    row = {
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
        "matched": "exact",
        "reference_price": "₱4,500–₱6,000",
    }
    row.update(overrides)
    return row


class PriceEstimateTests(unittest.TestCase):
    def test_format_php_range(self):
        self.assertEqual(pricing.format_php_range(4500, 6000), "₱4,500–₱6,000")
        self.assertEqual(pricing.format_php_range(999.5, 1500), "₱999.50–₱1,500")

    def test_exact_model_match(self):
        conn = FakeConn([_price_row()])
        result = pricing.estimate_reference_price("Nike", "Shoes", "Air Force 1", conn=conn)
        self.assertEqual(result["matched"], "exact")
        self.assertEqual(result["product_id"], 1)
        self.assertEqual(result["model"], "Air Force 1")
        self.assertEqual(result["min_price"], 4500.0)
        self.assertEqual(result["max_price"], 6000.0)
        self.assertEqual(result["reference_price"], "₱4,500–₱6,000")

    def test_falls_back_to_brand_category(self):
        conn = FakeConn([
            None,
            {"brand_id": 2, "category_id": 4, "min_price": Decimal("2500"), "max_price": Decimal("4000"),
             "currency": "PHP"},
        ])
        result = pricing.estimate_reference_price("Nike", "Hoodies", "Unknown Model", conn=conn)
        self.assertEqual(result["matched"], "brand_category")
        self.assertIsNone(result["product_id"])
        self.assertIsNone(result["model"])
        self.assertEqual(result["brand"], "Nike")
        self.assertEqual(result["min_price"], 2500.0)
        self.assertEqual(result["max_price"], 4000.0)

    def test_falls_back_to_category_when_brand_missing(self):
        conn = FakeConn([
            None,
            {"min_price": None, "max_price": None, "currency": None, "category_id": 3, "brand_id": 99},
            {"min_price": Decimal("1500"), "max_price": Decimal("5000"), "currency": "PHP", "category_id": 3},
        ])
        result = pricing.estimate_reference_price("Unknown", "Bags", None, conn=conn)
        self.assertEqual(result["matched"], "category")
        self.assertIsNone(result["brand_id"])
        self.assertEqual(result["category_id"], 3)
        self.assertEqual(result["min_price"], 1500.0)

    def test_no_prices_returns_none(self):
        conn = FakeConn([None, {"min_price": None, "max_price": None}, {"min_price": None, "max_price": None}])
        self.assertIsNone(pricing.estimate_reference_price("Nike", "Unknown", None, conn=conn))

    def test_price_estimate_endpoint(self):
        client = TestClient(app)
        with patch("app.routes.catalog.estimate_reference_price", return_value=_price_row(min_price=4500.0, max_price=6000.0)):
            response = client.get("/api/price-estimate", params={"category": "Shoes", "brand": "Nike", "model": "Air Force 1"})
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["reference_price"], "₱4,500–₱6,000")

        with patch("app.routes.catalog.estimate_reference_price", return_value=None):
            missing = client.get("/api/price-estimate", params={"category": "Unknown"})
        self.assertEqual(missing.status_code, 404)


if __name__ == "__main__":
    unittest.main()
