from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import APP_NAME, CORS_ORIGINS, parse_origins
from app.routes.admin import router as admin_router
from app.routes.auth import router as auth_router
from app.routes.catalog import router as catalog_router
from app.routes.comparison import router as comparison_router
from app.routes.health import router as health_router
from app.routes.history import router as history_router
from app.routes.images import router as images_router
from app.routes.scan import router as scan_router

app = FastAPI(title=APP_NAME)

allowed_origins = parse_origins(CORS_ORIGINS)
app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=allowed_origins != ["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

for router in (health_router, auth_router, admin_router, catalog_router, scan_router, comparison_router, history_router, images_router):
    app.include_router(router, prefix="/api")
