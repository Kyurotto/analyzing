# Phase 13 - Admin Dashboard

Admin dashboard merged into the main Flutter app (`lib/screens/admin/` + `lib/app/admin_api.dart`) and backed by admin-only FastAPI endpoints. Open it at `/admin` (`/#/admin` on web), or use the **Admin dashboard** button in Profile when logged in as an admin.

## Create an admin account

Register normally (app or `POST /api/register`), then promote the user in MySQL:

```sql
UPDATE users SET role='admin' WHERE email='admin@example.com';
```

Login now returns `user.role`; the admin screen refuses non-admin accounts.

## Backend endpoints (require `role='admin'`)

- `GET /api/admin/stats` - counts of users, logo/product scans, products, price rows, comparisons.
- `GET /api/admin/users` - user list without password hashes.
- `GET /api/admin/scans?limit=100` - recent logo + product scans with user email and reference prices.
- `GET /api/admin/prices` - reference price rows including `price_id`.
- `PUT /api/admin/prices/{price_id}` - update `min_price`, `max_price`, `condition_label`, `source`; validates `min_price <= max_price`.

Non-admin tokens get `403`; missing/invalid tokens get `401`.

## Run the admin dashboard

Run the main app from the repo root and open `/#/admin`, or log in with an admin account and tap **Admin dashboard** in Profile:

```powershell
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Build for web:

```powershell
flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

The dashboard shows stats cards plus Users / Recent scans / Prices tabs. Prices can be edited inline via the edit dialog.

## Checks

```powershell
backend\.venv\Scripts\python.exe -m unittest backend.tests.test_admin
flutter analyze
flutter test
flutter build web
```
