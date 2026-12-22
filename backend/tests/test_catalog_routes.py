import os
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from fastapi.testclient import TestClient

from app.main import app


class CatalogRouteTests(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)

    def test_brands_and_categories(self):
        with patch("app.routes.catalog.get_brands", return_value=[{"id": 1, "name": "Nike"}]), \
             patch("app.routes.catalog.get_categories", return_value=[{"id": 2, "name": "Shoes"}]):
            self.assertEqual(self.client.get("/api/brands").json()[0]["name"], "Nike")
            self.assertEqual(self.client.get("/api/categories").json()[0]["name"], "Shoes")

    def test_products_and_prices_forward_filters(self):
        with patch("app.routes.catalog.get_products", return_value=[{"id": 1, "model_name": "Air Force 1"}]) as products:
            response = self.client.get("/api/products?brand_id=2&category_id=3")
        self.assertEqual(response.status_code, 200)
        products.assert_called_once_with(2, 3)

        with patch("app.routes.catalog.get_prices", return_value=[{"product_id": 1, "min_price": 4500}]) as prices:
            response = self.client.get("/api/prices?brand_id=1")
        self.assertEqual(response.status_code, 200)
        prices.assert_called_once_with(1, None)

    def test_products_without_filters(self):
        with patch("app.routes.catalog.get_products", return_value=[]) as products:
            response = self.client.get("/api/products")
        self.assertEqual(response.status_code, 200)
        products.assert_called_once_with(None, None)


if __name__ == "__main__":
    unittest.main()
