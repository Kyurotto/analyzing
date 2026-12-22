# Phase 11 - Price Estimation

Reference price estimation uses the Phase 10 `product_prices` data.

## Behavior

- `GET /api/price-estimate?category=<name>&brand=<name>&model=<name>` returns a PHP reference range.
  - Exact match: brand + category + model found in `products`/`product_prices` -> that row (`matched: "exact"`).
  - Otherwise: aggregate `MIN(min_price)` / `MAX(max_price)` for brand + category (`matched: "brand_category"`).
  - Otherwise: aggregate for the category alone (`matched: "category"`).
  - No rows -> `404 {"detail": "No reference price found"}`.
- `POST /api/product-detect` now calls the same estimator using the predicted brand/model and selected category, then:
  - returns the estimated `ref_min`, `ref_max`, `currency`, `reference_price`, `product_id`, `price_match`, and `price_source`;
  - stores `brand_id`, `category_id`, and `product_id` on the `product_scans` row when available.
- If the estimator returns nothing, the existing placeholder range remains as a fallback.

`reference_price` is formatted like `₱4,500–₱6,000`.

## Checks

```powershell
backend\.venv\Scripts\python.exe -m unittest backend.tests.test_pricing backend.tests.test_scan_pricing backend.tests.test_seed
```

No Flutter change was required: the product result screen already displays `ref_min`/`ref_max` from the scan response.
