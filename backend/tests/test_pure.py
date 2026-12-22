import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services.auth import hash_password, verify_password
from app.services.pricing import compare_price
from app.config import parse_origins


class Phase4PureTests(unittest.TestCase):
    def test_password_hash_roundtrip(self):
        stored = hash_password("secret123")
        self.assertTrue(verify_password("secret123", stored))
        self.assertFalse(verify_password("wrong", stored))

    def test_price_comparison(self):
        self.assertEqual(compare_price(1200, 4500, 6000), "Below Reference")
        self.assertEqual(compare_price(5000, 4500, 6000), "Within Reference")
        self.assertEqual(compare_price(7000, 4500, 6000), "Above Reference")

    def test_cors_origin_parsing(self):
        self.assertEqual(parse_origins("https://a.example, https://b.example"), ["https://a.example", "https://b.example"])
        self.assertEqual(parse_origins(" * "), ["*"])
        self.assertEqual(parse_origins(" , "), ["*"])


if __name__ == "__main__":
    unittest.main()
