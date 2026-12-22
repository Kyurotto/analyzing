import os
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from fastapi import HTTPException
from fastapi.testclient import TestClient

from app.main import app
from app.routes import deps


class RoleCursor:
    def __init__(self, row):
        self.row = row

    def execute(self, *args, **kwargs):
        pass

    def fetchone(self):
        return self.row


class RoleConn:
    def __init__(self, row):
        self.row = row

    def cursor(self, *args, **kwargs):
        return RoleCursor(self.row)

    def close(self):
        pass


class AdminGuardTests(unittest.TestCase):
    def test_admin_role_allowed(self):
        with patch("app.routes.deps.get_connection", return_value=RoleConn({"role": "admin"})):
            self.assertEqual(deps.current_admin(1), 1)

    def test_non_admin_forbidden(self):
        with patch("app.routes.deps.get_connection", return_value=RoleConn({"role": "user"})):
            with self.assertRaises(HTTPException) as ctx:
                deps.current_admin(1)
        self.assertEqual(ctx.exception.status_code, 403)

    def test_missing_user_forbidden(self):
        with patch("app.routes.deps.get_connection", return_value=RoleConn(None)):
            with self.assertRaises(HTTPException) as ctx:
                deps.current_admin(1)
        self.assertEqual(ctx.exception.status_code, 403)


class AdminRouteTests(unittest.TestCase):
    def setUp(self):
        app.dependency_overrides[deps.current_admin] = lambda: 1
        self.client = TestClient(app)

    def tearDown(self):
        app.dependency_overrides.clear()

    def test_requires_admin_when_not_overridden(self):
        app.dependency_overrides.clear()
        response = TestClient(app).get("/api/admin/stats")
        self.assertEqual(response.status_code, 401)

    def test_stats_users_scans_prices(self):
        with patch("app.services.admin.get_stats", return_value={"users": 2}), \
             patch("app.services.admin.get_users", return_value=[{"id": 1, "email": "a@example.com"}]), \
             patch("app.services.admin.get_scans", return_value=[{"id": 1, "type": "logo"}]), \
             patch("app.services.admin.get_prices", return_value=[{"price_id": 3}]):
            self.assertEqual(self.client.get("/api/admin/stats").json(), {"users": 2})
            self.assertEqual(self.client.get("/api/admin/users").json()[0]["email"], "a@example.com")
            self.assertEqual(self.client.get("/api/admin/scans?limit=5").json()[0]["type"], "logo")
            self.assertEqual(self.client.get("/api/admin/prices").json()[0]["price_id"], 3)

    def test_update_price(self):
        row = {"price_id": 3, "min_price": 4700, "max_price": 6200}
        with patch("app.services.admin.update_price", return_value=row) as update:
            response = self.client.put(
                "/api/admin/prices/3",
                json={"min_price": 4700, "max_price": 6200, "condition_label": "new", "source": "admin"},
            )
        self.assertEqual(response.status_code, 200)
        update.assert_called_once_with(3, 4700.0, 6200.0, "new", "admin")

    def test_update_price_validation(self):
        with patch("app.services.admin.update_price", return_value=None) as update:
            bad_range = self.client.put("/api/admin/prices/3", json={"min_price": 7000, "max_price": 6000})
            non_positive = self.client.put("/api/admin/prices/3", json={"min_price": 0, "max_price": 6000})
            missing = self.client.put("/api/admin/prices/99", json={"min_price": 4700, "max_price": 6200})
        self.assertEqual(bad_range.status_code, 422)
        self.assertEqual(non_positive.status_code, 422)
        self.assertEqual(missing.status_code, 404)
        update.assert_called_once_with(99, 4700.0, 6200.0, "new", None)


if __name__ == "__main__":
    unittest.main()
