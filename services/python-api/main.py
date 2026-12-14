from fastapi import FastAPI, HTTPException
from database import get_connection

app = FastAPI()


@app.get("/")
def home():
    return {"message": "Python API is running"}


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/ready")
def readiness():
    try:
        with get_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute("SELECT 1")
                cursor.fetchone()

        return {"status": "ready"}

    except Exception:
        raise HTTPException(
            status_code=503,
            detail="Database unavailable"
        )