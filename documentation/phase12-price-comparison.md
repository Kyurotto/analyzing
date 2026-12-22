# Phase 12 - Price Comparison

Compares a seller's asking price with a product scan's reference range.

## Behavior

- `POST /api/price-compare` (auth) - pure comparison with `seller_price`, `min_price`, `max_price`; returns `Below Reference`, `Within Reference`, or `Above Reference`.
- `POST /api/price-compare/scan/{product_scan_id}?seller_price=` (auth) - loads the scan's saved reference range, compares, and inserts a `price_comparisons` row. Returns `comparison_id` and the result. Rejects non-positive prices (`422`), missing scans (`404`), and scans without a reference price (`400`).
- Flutter `PriceCompareScreen` now:
  - validates the price is a number greater than 0;
  - calls the scan comparison endpoint for online product scans (persisting the comparison for history), falls back to `/api/price-compare` for other records, and uses the local comparison when offline;
  - prefills the last saved seller price and result when reopened.
- `GET /api/history` already joins `price_comparisons` so the saved `seller_price` / `price_result` survive reloads.

## Checks

```powershell
backend\.venv\Scripts\python.exe -m unittest backend.tests.test_comparison backend.tests.test_pricing backend.tests.test_pure
flutter test
```
