# Phase 9 - Image Storage

Scan images are stored locally and served through signed, time-limited URLs. (Firebase Storage was not used: it requires the Blaze billing plan.)

## Behavior

- `POST /api/logo-detect` and `POST /api/product-detect` write the uploaded bytes to `backend/uploads/{kind}/{user_id}/{uuid}-{filename}` before inserting the scan row.
- The response includes `image_url`, e.g. `/api/images/logo/3/<uuid>-logo.jpg?expires=<unix>&sig=<hmac>`.
- `GET /api/images/{kind}/{user_id}/{filename}` validates the HMAC signature (using `APP_SECRET`), expiry (7 days), kind, user id, and filename, then returns the file. Invalid/tampered/expired URLs return `404`.
- The returned URL is relative; clients prepend the API base URL (e.g. `http://127.0.0.1:8000`).
- `backend/uploads/` is gitignored.

<!-- shortcut: HMAC URL only, no per-user auth on GET; keep APP_SECRET private and add auth if needed. -->

## Checks

```powershell
backend\.venv\Scripts\python.exe -m unittest backend.tests.test_storage backend.tests.test_pure backend.tests.test_inference
```
