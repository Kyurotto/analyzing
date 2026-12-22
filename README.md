# LogoGuard

AI-powered mobile application for brand logo and whole-product authenticity assessment with Philippine peso price estimation.

## Structure

- `lib/` - Flutter mobile app (user-facing)
- `backend/` - FastAPI backend (API + AI inference)
- `ai/` - model training, datasets, saved models
- `admin/` - Flutter Web admin dashboard
- `documentation/` - schema and project docs
- `tests/e2e/` - Playwright smoke tests

## Phase 1 setup

1. Flutter: `flutter pub get`
2. Backend: `cd backend && python -m venv .venv && .venv\Scripts\activate && pip install -r requirements.txt`
3. Configure `backend/.env` from `backend/.env.example`
4. Create MySQL DB and run `documentation/schema.sql` (optional sample data: `documentation/seed.sql`)
5. Run API: `cd backend && uvicorn app.main:app --reload`
6. Run app: `flutter run`

## Phase 5 - dataset collection

Local, no images committed. See `documentation/phase5-dataset.md`.

1. `python ai/training/prepare_dataset.py` (creates `ai/dataset/manifest.csv`)
2. Add verified image rows to the manifest, then rerun the script
3. `python ai/training/test_prepare_dataset.py` (pure self-check)

## Phase 6 - baseline training + optional inference

See `documentation/phase6-training.md`.

1. `pip install -r ai/requirements.txt`
2. `python ai/training/train_classifier.py` (writes gitignored `ai/models/classifier.json`)
3. `python ai/training/test_train_classifier.py` and `python backend/tests/test_inference.py`

The API uses the artifact automatically when present and falls back to Phase 4 placeholder results otherwise.

## Phase 7 - app/API integration

See `documentation/phase7-integration.md`.

- Flutter now calls the backend for auth, scans, price comparison, and history; offline sessions keep the Phase 3 demo flow.
- `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000` (same flag works for `flutter build web`).
- `flutter test` covers the API client and history mapping.

## Phase 9 - Image storage

See `documentation/phase9-storage.md`.

- Scan uploads are stored under `backend/uploads/` and served via signed, time-limited URLs (`/api/images/...`).
- Scan responses include `image_url`.

## Phase 10 - Product price database

See `documentation/phase10-price-db.md`.

- `documentation/seed.sql` seeds 7 brands, 7 categories, and 45 product models with PHP reference price ranges.
- `GET /api/products` and `GET /api/prices` expose the catalog with optional `brand_id` / `category_id` filters.

## Phase 11 - Price estimation

See `documentation/phase11-price-estimation.md`.

- `GET /api/price-estimate?category=&brand=&model=` estimates a PHP reference range (exact model, then brand+category, then category).
- `POST /api/product-detect` fills `ref_min`/`ref_max` from the estimate and stores `brand_id`/`category_id`/`product_id` on the scan.

## Phase 12 - Price comparison

See `documentation/phase12-price-comparison.md`.

- `POST /api/price-compare/scan/{id}?seller_price=` compares and saves the result in `price_comparisons`; invalid prices and scans without a reference range are rejected.
- The app persists comparisons for online product scans and prefills the previous seller price/result.

## Phase 13 - Admin dashboard

See `documentation/phase13-admin.md`.

- Admin-only API (`/api/admin/stats|users|scans|prices`, `PUT /api/admin/prices/{id}`) guarded by `users.role='admin'`.
- `admin/` Flutter Web app: admin login, stats cards, users/scans lists, and reference price editing.

## Phase 14 - Testing

See `documentation/phase14-testing.md`.

- Backend 38 tests, Flutter app 9 tests, admin app 6 tests, Playwright 9 passed (6 live-API tests skipped without `API_BASE_URL`).
- Run backend: `backend\.venv\Scripts\python.exe -m unittest discover -s backend/tests -t . -p "test_*.py"`.

## Phase 15 - Deployment

See `documentation/phase15-deployment.md`.

- `backend/Dockerfile` + `docker-compose.yml` run MySQL (auto schema/seed) and the FastAPI backend with a persistent uploads volume.
- `CORS_ORIGINS` is now configurable via env; root `.env.example` lists deployment secrets.
- Release Android builds get the `INTERNET` permission in the main manifest.
- Deploy Flutter Web (`build/web`) and admin (`admin/build/web`) with `--dart-define=API_BASE_URL=https://...`.
