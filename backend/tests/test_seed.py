import os
import re
import unittest
from pathlib import Path

SEED = Path(__file__).resolve().parents[2] / "documentation" / "seed.sql"

ROW = re.compile(
    r"SELECT\s+'([^']+)'(?:\s+brand)?\s*,\s*'([^']+)'(?:\s+cat)?\s*,\s*'([^']+)'(?:\s+model_name)?"
    r"(?:,\s*(\d+(?:\.\d+)?)(?:\s+min_price)?\s*,\s*(\d+(?:\.\d+)?)(?:\s+max_price)?)?"
)


def _rows(block: str):
    return [
        (b, c, m, float(lo) if lo else None, float(hi) if hi else None)
        for b, c, m, lo, hi in ROW.findall(block)
    ]


class SeedTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        sql = SEED.read_text(encoding="utf-8")
        cls.sql = sql
        cls.products = _rows(sql.split("INSERT IGNORE INTO products")[1].split("JOIN brands b ON b.name = p.brand")[0])
        cls.prices = _rows(sql.split("INSERT INTO product_prices")[1].split(") x")[0])

    def test_brands_and_categories_declared(self):
        for _, _, model, _, _ in self.products:
            self.assertTrue(model)
        brands = set(re.findall(r"'([^']+)'", self.sql.split("INSERT IGNORE INTO brands")[1].split(";")[0]))
        categories = set(re.findall(r"'([^']+)'", self.sql.split("INSERT IGNORE INTO categories")[1].split(";")[0]))
        self.assertTrue({b for b, _, _, _, _ in self.products} <= brands)
        self.assertTrue({c for _, c, _, _, _ in self.products} <= categories)

    def test_products_are_unique_and_priced(self):
        keys = [(b, c, m) for b, c, m, _, _ in self.products]
        self.assertEqual(len(keys), len(set(keys)))
        self.assertEqual(set(keys), {(b, c, m) for b, c, m, _, _ in self.prices})
        self.assertTrue(all(lo is not None and hi is not None for _, _, _, lo, hi in self.prices))

    def test_price_ranges_valid(self):
        for brand, cat, model, lo, hi in self.prices:
            self.assertLessEqual(lo, hi, f"{brand} {cat} {model}")
            self.assertGreater(lo, 0, f"{brand} {cat} {model}")
        self.assertIn("'PHP'", self.sql)

    def test_plan_examples_present(self):
        keys = {(b, c, m) for b, c, m, _, _ in self.prices}
        for example in [
            ("Nike", "Shoes", "Air Force 1"),
            ("Nike", "Shoes", "Dunk Low"),
            ("Nike", "T-shirts", "Sportswear Tee"),
            ("Nike", "Bags", "Backpack"),
            ("Jansport", "Bags", "SuperBreak Backpack"),
        ]:
            self.assertIn(example, keys)


if __name__ == "__main__":
    unittest.main()
