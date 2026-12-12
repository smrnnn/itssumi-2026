from fastapi import FastAPI, HTTPException
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.database import engine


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
