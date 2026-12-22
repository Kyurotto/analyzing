import os
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from fastapi.testclient import TestClient

from app.main import app
from app.services.auth import hash_password, user_id_from_token, verify_password


class AuthCursor:
    def __init__(self, conn):
        self.conn = conn
        self.lastrowid = 5

    def execute(self, sql, params=()):
        self.conn.sql.append(sql)
        if self.conn.insert_error is not None and sql.strip().startswith("INSERT"):
            raise Exception(self.conn.insert_error)
        self.conn.params.append(params)

    def fetchone(self):
        return self.conn.fetchone_value


class AuthConn:
    def __init__(self, fetchone_value=None, insert_error=None):
        self.fetchone_value = fetchone_value
        self.insert_error = insert_error
        self.sql = []
        self.params = []
        self.committed = False
        self.rolled_back = False
        self.closed = False
        self.cur = AuthCursor(self)

    def cursor(self, *args, **kwargs):
        return self.cur

    def commit(self):
        self.committed = True

    def rollback(self):
        self.rolled_back = True

    def close(self):
        self.closed = True


class AuthRouteTests(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)

    def test_register_creates_user_with_hashed_password(self):
        conn = AuthConn()
        with patch("app.routes.auth.get_connection", return_value=conn):
            response = self.client.post("/api/register", json={
                "name": "Tester", "email": "tester@example.com", "password": "secret123",
            })
        self.assertEqual(response.status_code, 201, response.text)
        self.assertEqual(response.json(), {"id": 5, "name": "Tester", "email": "tester@example.com"})
        stored_hash = conn.params[0][2]
        self.assertNotEqual(stored_hash, "secret123")
        self.assertTrue(verify_password("secret123", stored_hash))
        self.assertIn("'user'", conn.sql[0])
        self.assertTrue(conn.committed)
        self.assertTrue(conn.closed)

    def test_register_duplicate_email_returns_409(self):
        conn = AuthConn(insert_error="Duplicate entry 'tester@example.com' for key 'email'")
        with patch("app.routes.auth.get_connection", return_value=conn):
            response = self.client.post("/api/register", json={
                "name": "Tester", "email": "tester@example.com", "password": "secret123",
            })
        self.assertEqual(response.status_code, 409)
        self.assertTrue(conn.rolled_back)

    def test_register_validates_input(self):
        response = self.client.post("/api/register", json={
            "name": "Tester", "email": "not-an-email", "password": "123",
        })
        self.assertEqual(response.status_code, 422)

    def test_login_returns_token_and_role(self):
        conn = AuthConn(fetchone_value={
            "id": 9, "email": "admin@example.com", "name": "Admin",
            "password_hash": hash_password("secret123"), "role": "admin",
        })
        with patch("app.routes.auth.get_connection", return_value=conn):
            response = self.client.post("/api/login", json={"email": "admin@example.com", "password": "secret123"})
        self.assertEqual(response.status_code, 200, response.text)
        body = response.json()
        self.assertEqual(body["user"]["role"], "admin")
        self.assertEqual(body["user"]["email"], "admin@example.com")
        self.assertEqual(user_id_from_token(body["access_token"]), 9)

    def test_login_rejects_bad_password_and_unknown_email(self):
        conn = AuthConn(fetchone_value={
            "id": 9, "email": "admin@example.com", "name": "Admin",
            "password_hash": hash_password("secret123"), "role": "admin",
        })
        with patch("app.routes.auth.get_connection", return_value=conn):
            bad = self.client.post("/api/login", json={"email": "admin@example.com", "password": "wrong"})
        self.assertEqual(bad.status_code, 401)

        with patch("app.routes.auth.get_connection", return_value=AuthConn(fetchone_value=None)):
            missing = self.client.post("/api/login", json={"email": "nobody@example.com", "password": "secret123"})
        self.assertEqual(missing.status_code, 401)


if __name__ == "__main__":
    unittest.main()
