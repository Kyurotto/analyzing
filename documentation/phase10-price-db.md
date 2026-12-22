# Phase 10 - Product Price Database

Reference products and PHP price ranges live in `documentation/seed.sql` (illustrative data; verify before production use).

## Coverage

- Brands: Nike, Adidas, Puma, Jansport, New Balance, Converse, Vans.
- Categories: Shoes, T-shirts, Bags, Hoodies, Caps, Sandals, Jackets.
- Each product has one `product_prices` row (`min_price <= max_price`, currency `PHP`, condition `new`, source `illustrative seed`).

## Loading

Run after `documentation/schema.sql`:

```powershell
mysql -u root -p logoguard < documentation/seed.sql
```

Both inserts are idempotent: `INSERT IGNORE` skips existing products and the price insert skips products that already have an `illustrative seed` price row.

## API

- `GET /api/products?brand_id=&category_id=` - product models with brand and category names.
- `GET /api/prices?brand_id=&category_id=` - reference price rows for the same filters.

## Checks

```powershell
backend\.venv\Scripts\python.exe -m unittest backend.tests.test_seed
```

`backend/tests/test_seed.py` validates the seed file without a database: unique products, matching price rows, valid ranges, declared brands/categories, and the plan's example models.
