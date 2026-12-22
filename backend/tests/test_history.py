import os
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from fastapi.testclient import TestClient

from app.main import app
from app.routes.deps import current_user_id


class HistoryCursor:
    def __init__(self, logo_rows, product_rows):
        self.logo_rows = logo_rows
        self.product_rows = product_rows
        self.queries = []

    def execute(self, sql, params=()):
        self.queries.append((sql, params))

    def fetchall(self):
        sql = self.queries[-1][0]
        return self.logo_rows if "FROM logo_scans" in sql else self.product_rows


class HistoryConn:
    def __init__(self, logo_rows, product_rows):
        self.cur = HistoryCursor(logo_rows, product_rows)

    def cursor(self, *args, **kwargs):
        return self.cur

    def close(self):
        pass


class HistoryRouteTests(unittest.TestCase):
    def tearDown(self):
        app.dependency_overrides.clear()

    def test_history_requires_auth(self):
        response = TestClient(app).get("/api/history")
        self.assertEqual(response.status_code, 401)

    def test_history_returns_logo_and_product_rows_for_user(self):
        logo = [{"id": 1, "type": "logo", "brand": "Nike", "label": "Swoosh",
                 "assessment": "Potentially Original", "confidence": 96}]
        product = [{"id": 2, "type": "product", "brand": "Nike", "category": "Shoes",
                    "label": "Air Force 1", "assessment": "Potentially Fake", "confidence": 88,
                    "ref_min_price": 4500, "ref_max_price": 6000, "currency": "PHP"}]
        conn = HistoryConn(logo, product)
        app.dependency_overrides[current_user_id] = lambda: 7
        with patch("app.routes.history.get_connection", return_value=conn):
            response = TestClient(app).get("/api/history")
        self.assertEqual(response.status_code, 200, response.text)
        body = response.json()
        self.assertEqual(body["logo_scans"], logo)
        self.assertEqual(body["product_scans"], product)
        self.assertEqual(len(conn.cur.queries), 2)
        self.assertEqual(conn.cur.queries[0][1], (7,))
        self.assertEqual(conn.cur.queries[1][1], (7,))


if __name__ == "__main__":
    unittest.main()
