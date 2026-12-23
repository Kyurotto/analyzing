# Phase 1 - Project Setup (completed scaffold)

## Decisions (defaults applied; change if needed)
- Flutter kept at repo root; added `backend/`, `ai/`, `documentation/`.
- App renamed from `analyzing` to `logoguard` (pubspec/web/native titles).
- MySQL config is scaffolded via `backend/.env.example` + `documentation/schema.sql` (no live DB connection made).
- Firebase is placeholder-only (no credentials added).
- Backend is a FastAPI skeleton (Python 3.11+ target) with `requirements.txt`.
- Admin dashboard is part of the main Flutter app under `lib/screens/admin/` (merged from the original separate `admin/` app).

## Next (Phase 2)
- Create MySQL database/user locally, copy `backend/.env.example` to `backend/.env`, run `documentation/schema.sql`.
- Then proceed to Phase 3 (Flutter UI) per plan.
