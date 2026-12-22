# Phase 14 - Testing

Automated suites cover the backend API, Flutter app, admin dashboard, and browser E2E flows. Tests use fake DB cursors so they run without MySQL.

## Suites

| Layer | Command | Coverage |
| --- | --- | --- |
| Backend (38 tests) | `backend\.venv\Scripts\python.exe -m unittest discover -s backend/tests -t . -p "test_*.py"` | seed validation, pricing/estimation, product scan pricing, price comparison, storage signing/expiry, admin guard/endpoints, auth routes, catalog filters, history, inference |
| Flutter app (9 tests) | `flutter test` | login/API error, scan comparison client, multipart product upload, history mapping, offline navigation flows (history, logo scan, product scan + price compare) |
| Admin app (6 tests) | `cd admin; flutter test` | admin API client, non-admin login rejection, dashboard render with stats/users/scans/prices |
| Browser E2E (9 passed, 6 skipped) | `npx playwright test` | login, logo scan result, product scan + price compare, no horizontal overflow on mobile/tablet/desktop |
| Live API E2E (optional) | `$env:API_BASE_URL='http://127.0.0.1:8000'; npx playwright test tests/e2e/api.spec.ts` | health + unauthenticated history; requires running backend and MySQL |

Static checks:

```powershell
backend\.venv\Scripts\python.exe -m py_compile backend\app\main.py
dart analyze lib test
cd admin; flutter analyze
flutter build web --no-wasm-dry-run
cd admin; flutter build web --no-wasm-dry-run
```

## Manual checklist (live backend + MySQL)

1. Run `documentation/schema.sql` and `documentation/seed.sql`.
2. Register a user, promote one account with `UPDATE users SET role='admin' WHERE email='...'`, then start `uvicorn app.main:app --reload`.
3. Login in the mobile app with `--dart-define=API_BASE_URL=http://127.0.0.1:8000`; run a logo scan and a product scan; confirm estimated PHP range and that the scan appears in history after reload.
4. Compare a seller price from the product result; reload history and confirm the saved seller price/result.
5. Open the admin app with the admin account; check stats/users/scans; edit a price and confirm the new range is returned by `GET /api/price-estimate` and new product scans.
6. Verify the scan image URL loads while fresh and returns `404` after tampering the signature.

## Known gaps

- No live MySQL integration suite in CI; live API E2E is skipped unless `API_BASE_URL` is set.
- AI inference uses placeholder predictions until a trained `ai/models/classifier.json` exists.
- Camera capture is simulated with one transparent PNG.
- Admin dashboard has widget tests and a web build check, but no browser E2E yet.
