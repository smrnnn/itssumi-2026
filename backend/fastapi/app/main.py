from fastapi import FastAPI, HTTPException
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.database import engine
from app.routers.auth import router as auth_router


app = FastAPI(
    title="ItsSumi Mobile API",
    description=(
        "REST API untuk aplikasi rekomendasi menu gizi "
        "dan pemantauan pertumbuhan balita ItsSumi."
    ),
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)


@app.get("/", tags=["System"])
def root():
    return {
        "application": "ItsSumi Mobile API",
        "version": "1.0.0",
        "status": "running",
        "documentation": "/docs",
    }


@app.get("/health", tags=["System"])
def health():
    return {
        "status": "ok",
        "service": "itssumi-fastapi",
    }


@app.get("/health/db", tags=["System"])
def database_health():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        return {
            "status": "ok",
            "database": "MariaDB",
            "connection": "connected",
        }

    except SQLAlchemyError:
        raise HTTPException(
            status_code=503,
            detail="Database connection unavailable",
        )


from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse


@app.exception_handler(RequestValidationError)
async def validation_error_handler(request, exc):
    return JSONResponse(
        status_code=422,
        content={
            "detail": "Data yang dimasukkan tidak valid."
        },
    )


app.include_router(auth_router)


from app.routers.profile import router as profile_router

app.include_router(profile_router)


from app.routers.children import router as children_router

app.include_router(children_router)


from app.routers.growth import router as growth_router

app.include_router(growth_router)


from app.routers.menus import router as menus_router

app.include_router(menus_router)


from app.routers.nutrition import router as nutrition_router

app.include_router(nutrition_router)
