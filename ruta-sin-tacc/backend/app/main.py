from fastapi import FastAPI
from sqlalchemy import create_engine, text
from sqlalchemy.exc import SQLAlchemyError
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "Ruta Sin TACC"
    app_env: str = "development"
    app_debug: bool = True

    database_host: str = "postgres"
    database_port: int = 5432
    database_name: str = "ruta_sin_tacc"
    database_user: str = "ruta_admin"
    database_password: str = "ruta_sin_tacc_dev"

    model_config = SettingsConfigDict(
        env_file=".env",
        extra="ignore"
    )


settings = Settings()


DATABASE_URL = (
    f"postgresql+psycopg2://"
    f"{settings.database_user}:"
    f"{settings.database_password}@"
    f"{settings.database_host}:"
    f"{settings.database_port}/"
    f"{settings.database_name}"
)


engine = create_engine(
    DATABASE_URL,
    pool_pre_ping=True,
)


app = FastAPI(
    title=settings.app_name,
    version="1.0.0",
    debug=settings.app_debug,
)


@app.get("/")
def root():
    return {
        "message": "Ruta Sin TACC API funcionando",
        "environment": settings.app_env,
    }


@app.get("/api/v1/health")
def health_check():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        return {
            "status": "ok",
            "database": "connected",
        }

    except SQLAlchemyError:
        return {
            "status": "error",
            "database": "disconnected",
        }


@app.get("/api/v1/provincias")
def obtener_provincias():
    try:
        with engine.connect() as connection:
            result = connection.execute(
                text("""
                    SELECT id, nombre, activo
                    FROM provincias
                    WHERE activo = true
                    ORDER BY nombre
                """)
            )

            provincias = [
                {
                    "id": row.id,
                    "nombre": row.nombre,
                    "activo": row.activo,
                }
                for row in result
            ]

        return {
            "total": len(provincias),
            "provincias": provincias,
        }

    except SQLAlchemyError as error:
        return {
            "status": "error",
            "message": "No se pudieron obtener las provincias.",
            "detail": str(error),
        }
