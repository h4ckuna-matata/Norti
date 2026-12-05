from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

from app.api import health
from app.core.config import MEDIA_DIR

app = FastAPI(title="artapp")
app.include_router(health.router)
app.mount("/media", StaticFiles(directory=MEDIA_DIR), name="media")
