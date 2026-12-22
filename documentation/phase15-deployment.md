# Phase 15 - Deployment

LogoGuard runs as three deployable pieces:

1. MySQL 8 database (`documentation/schema.sql` + `documentation/seed.sql`)
2. FastAPI backend (`backend/`, Docker image included)
3. Static Flutter Web builds (user app in `build/web`, admin in `admin/build/web`) plus Android/iOS builds of the mobile app

## Backend + MySQL with Docker Compose

```powershell
Copy-Item .env.example .env
# edit .env: strong DB passwords, long random APP_SECRET, explicit CORS_ORIGINS
docker compose up -d --build
curl http://127.0.0.1:8000/api/health
```

- `db` uses `mysql:8.4`; `documentation/schema.sql` and `seed.sql` run on first initialization only.
- `backend` builds from `backend/Dockerfile`, waits for the MySQL healthcheck, and persists uploaded scans in the `uploads` volume (`/app/uploads`).
- To re-run init scripts on an existing volume (destructive): `docker compose down -v` then `docker compose up -d --build`.
- For an existing external database, apply `schema.sql` and `seed.sql` manually and skip the `db` service.

## Backend without Docker

```powershell
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env   # fill DB_*, APP_SECRET, CORS_ORIGINS
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

Put a TLS-terminating reverse proxy (Nginx/Caddy/cloud LB) in front and expose only HTTPS.

## Web builds

```powershell
flutter build web --no-wasm-dry-run --dart-define=API_BASE_URL=https://api.example.com
cd admin
flutter build web --no-wasm-dry-run --dart-define=API_BASE_URL=https://api.example.com
```

Serve `build/web` and `admin/build/web` from HTTPS static hosting. Set `CORS_ORIGINS` to their exact origins (comma-separated, no trailing slash). When `CORS_ORIGINS=*`, credentialed CORS is disabled; set explicit origins for browser deployments.

## Android release

```powershell
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.example.com
```

- `android/app/src/main/AndroidManifest.xml` now includes the `INTERNET` permission required by release builds.
- Configure a release keystore (`android/key.properties`, not committed) before publishing; use HTTPS for `API_BASE_URL`.
- The existing `android/app/google-services.json` is unused by the current build (Firebase SDK/plugin not applied).

## Production checklist

- Set a long random `APP_SECRET` (tokens and signed image URLs depend on it).
- Use strong MySQL credentials and restrict network access to the DB.
- Set explicit `CORS_ORIGINS` and serve everything over HTTPS.
- Promote at least one admin account after registering it:
  `UPDATE users SET role='admin' WHERE email='admin@example.com';`
- Persist and back up `backend/uploads/` (or the `uploads` volume) and MySQL `db_data`.
- Train and place `ai/models/classifier.json` (or set `MODEL_ARTIFACT`) for real inference; otherwise placeholder results are returned.
- Verify `/api/health`, login, scan upload, history, price comparison, and admin dashboard after deploy.

## Checks

```powershell
backend\.venv\Scripts\python.exe -m py_compile backend\app\main.py backend\app\config.py
backend\.venv\Scripts\python.exe -m unittest discover -s backend/tests -t . -p "test_*.py"
flutter build apk --debug
```

Docker CLI was not available in the development environment, so `docker compose config`/`up` must be verified on the deployment host.
