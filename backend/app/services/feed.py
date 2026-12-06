import math
import uuid
from datetime import datetime, timedelta

from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.models import Artwork, City, Follow

# >------------------------------------------------------------------- Constants
FOLLOWED_EVERY = 3  # every 3rd artist slot goes to a followed artist
FOLLOWED_FRESH_DAYS = 14  # a followed artist is promoted only with a work this recent
EARTH_RADIUS_KM = 6371


def distance_km(a: City, b: City) -> float:
    """In: two cities. Out: great-circle distance in km; infinity if either has no coordinates."""
    if a.id == b.id:
        return 0.0
    if None in (a.lat, a.lng, b.lat, b.lng):
        return math.inf
    lat1, lng1, lat2, lng2 = map(math.radians, (a.lat, a.lng, b.lat, b.lng))
    h = math.sin((lat2 - lat1) / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin((lng2 - lng1) / 2) ** 2
    return 2 * EARTH_RADIUS_KM * math.asin(math.sqrt(h))


def local_artists(artworks: list[Artwork], distances: dict[int, float]) -> list[uuid.UUID]:
    """In: works newest first, km per city id. Out: artists by their closest work's city, then by newest work."""
    nearest_first = sorted(artworks, key=lambda a: distances.get(a.city_id, 0.0))  # stable: keeps newest first
    return list(dict.fromkeys(a.artist_id for a in nearest_first))


def fresh_followed_artists(artworks: list[Artwork], followed: set[uuid.UUID], since: datetime) -> list[uuid.UUID]:
    """In: works newest first, followed artist ids, cutoff. Out: followed artists with a work after the cutoff."""
    return list(dict.fromkeys(a.artist_id for a in artworks if a.artist_id in followed and a.created_at >= since))


def interleave(local: list[uuid.UUID], followed: list[uuid.UUID], every: int) -> list[uuid.UUID]:
    """In: local and followed artist ids. Out: every `every`-th slot from followed, the rest local; no repeats."""
    promoted = set(followed)
    local_iter = iter(a for a in local if a not in promoted)
    followed_iter = iter(followed)
    order = []
    while True:
        first, second = (followed_iter, local_iter) if (len(order) + 1) % every == 0 else (local_iter, followed_iter)
        artist = next(first, None) or next(second, None)
        if artist is None:
            return order
        order.append(artist)


def build_feed(db: Session, base: City | None, viewer_id: uuid.UUID | None, now: datetime) -> list[list[Artwork]]:
    """In: base city (None = no location), viewer id (None = anonymous), naive UTC now.
    Out: one list of works (newest first) per artist, artists in feed order."""
    query = (
        select(Artwork)
        .where(Artwork.image_url.is_not(None))
        .options(selectinload(Artwork.artist), selectinload(Artwork.tags))
        .order_by(Artwork.created_at.desc())
    )
    artworks = db.scalars(query).all()
    distances = {c.id: distance_km(base, c) for c in db.scalars(select(City))} if base else {}
    followed = set(db.scalars(select(Follow.followee_id).where(Follow.follower_id == viewer_id))) if viewer_id else set()
    since = now - timedelta(days=FOLLOWED_FRESH_DAYS)

    order = interleave(local_artists(artworks, distances), fresh_followed_artists(artworks, followed, since), FOLLOWED_EVERY)
    works = {artist: [] for artist in order}
    for artwork in artworks:
        works[artwork.artist_id].append(artwork)
    return list(works.values())
