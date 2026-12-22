# Phase 7 - App/API integration

Defaults applied: the Flutter app talks to the FastAPI backend when reachable and keeps the Phase 3 demo flow when it is not.

## What changed

- `lib/app/api_client.dart` - JSON + multipart client for `/api/login`, `/api/register`, `/api/logo-detect`, `/api/product-detect`, `/api/price-compare`, `/api/history`. Base URL comes from `API_BASE_URL`; empty by default, so plain `flutter run`/e2e stays offline. Pass `--dart-define=API_BASE_URL=http://127.0.0.1:8000` for live API calls.
- `lib/app/app_state.dart` - keeps the Bearer token, loads real history, maps API rows to `ScanRecord`, and returns validation errors to the screens.
- Login/register, logo/product loading, price compare, and history screens use the client.
- `backend/app/routes/history.py` - history rows now include `brand` and `category` names so the app does not guess them.

## Offline fallback

Only connection failures/timeouts fall back to local demo data. Real API errors (401, 409, validation errors) are shown in a SnackBar and do not silently sign the user in. This keeps the original mock e2e flow runnable without a backend.

The simulated camera uploads one transparent PNG; no device camera integration is included in this phase.

## Run with a live backend

```powershell
cd backend
.venv\Scripts\activate
uvicorn app.main:app --reload
```

```powershell
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

For web builds: `flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:8000`.

Backend CORS currently allows all origins; tighten it before deployment.

## Checks

```powershell
flutter test
python -m py_compile backend\app\routes\history.py
```
