import os
import sys
import unittest
from decimal import Decimal
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from fastapi.testclient import TestClient

from app.main import app
from app.routes.deps import current_user_id


class CompareCursor:
    lastrowid = 77

    def __init__(self, scan):
        self.scan = scan
        self.inserts = []

    def execute(self, sql, params=()):
        if "INSERT INTO price_comparisons" in sql:
            self.inserts.append(params)

    def fetchone(self):
        return self.scan


class CompareConn:
    def __init__(self, scan):
        self.cur = CompareCursor(scan)

    def cursor(self, *args, **kwargs):
        return self.cur

    def commit(self):
        pass

    def close(self):
        pass


class PriceComparisonRouteTests(unittest.TestCase):
    def setUp(self):
        app.dependency_overrides[current_user_id] = lambda: 1
        self.client = TestClient(app)

    def tearDown(self):
        app.dependency_overrides.clear()

    def _post(self, conn, scan_id=5, price="5000"):
        with patch("app.routes.comparison.get_connection", return_value=conn):
            return self.client.post(f"/api/price-compare/scan/{scan_id}?seller_price={price}")

    def test_compares_and_persists(self):
        conn = CompareConn({"ref_min_price": Decimal("4500.00"), "ref_max_price": Decimal("6000.00")})
        response = self._post(conn, price="7000")
        self.assertEqual(response.status_code, 200, response.text)
        body = response.json()
        self.assertEqual(body["result"], "Above Reference")
        self.assertEqual(body["comparison_id"], 77)
        self.assertEqual(conn.cur.inserts[0], (5, 7000.0, 4500.0, 6000.0, "Above Reference"))

    def test_missing_scan_returns_404(self):
        response = self._post(CompareConn(None))
        self.assertEqual(response.status_code, 404)

    def test_scan_without_reference_price_returns_400(self):
        conn = CompareConn({"ref_min_price": None, "ref_max_price": None})
        response = self._post(conn)
        self.assertEqual(response.status_code, 400)
        self.assertEqual(conn.cur.inserts, [])

    def test_non_positive_price_rejected(self):
        conn = CompareConn({"ref_min_price": Decimal("4500"), "ref_max_price": Decimal("6000")})
        response = self._post(conn, price="0")
        self.assertEqual(response.status_code, 422)
        self.assertEqual(conn.cur.inserts, [])


if __name__ == "__main__":
    unittest.main()
