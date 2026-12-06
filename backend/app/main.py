from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

from app.api import artworks, auth, chats, cities, feed, follows, health, profiles, tags
from app.core.config import MEDIA_DIR

app = FastAPI(title="artapp")
app.include_router(health.router)
app.include_router(auth.router)
app.include_router(profiles.router)
app.include_router(follows.router)
app.include_router(feed.router)
app.include_router(cities.router)
app.include_router(artworks.router)
app.include_router(tags.router)
app.include_router(chats.router)
app.mount("/media", StaticFiles(directory=MEDIA_DIR), name="media")
