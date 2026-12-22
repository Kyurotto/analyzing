# LogoGuard Backend

FastAPI backend for API + AI inference.

## Setup (Python 3.11+)

```powershell
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
Copy-Item .env.example .env  # then fill values
uvicorn app.main:app --reload
```

## Endpoints

- `GET /api/health`
- `POST /api/register`
- `POST /api/login`
- `GET /api/brands`
- `GET /api/categories`
- `GET /api/products?brand_id=&category_id=`
- `POST /api/logo-detect` (auth, multipart image)
- `POST /api/product-detect` (auth, multipart image + `category`)
- `GET /api/prices?brand_id=&category_id=`
- `GET /api/price-estimate?category=&brand=&model=`
- `POST /api/price-compare` (auth)
- `POST /api/price-compare/scan/{product_scan_id}?seller_price=` (auth; saves to `price_comparisons`)
- `GET /api/history` (auth)
- `GET /api/admin/stats|users|scans|prices` (admin)
- `PUT /api/admin/prices/{price_id}` (admin)

Protected endpoints use `Authorization: Bearer <access_token>`.

Detection endpoints return placeholder assessments until real AI models are integrated.

## Deployment

Docker Compose (MySQL + API): see `../documentation/phase15-deployment.md`.

- Build image: `docker build -t logoguard-api ./backend`
- Run from repo root: `docker compose up -d --build`
- Env: `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `APP_SECRET`, `CORS_ORIGINS` (comma-separated origins or `*`).
