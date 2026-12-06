from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.auth import get_optional_profile, utcnow
from app.core.db import get_db
from app.models import City, Profile
from app.schemas.artwork import ArtworkOut
from app.services.feed import build_feed

router = APIRouter(prefix="/feed", tags=["feed"])


@router.get("", operation_id="getFeed")
def get_feed(
    city: str | None = None,
    limit: int = Query(30, ge=1, le=100),
    offset: int = Query(0, ge=0),
    viewer: Profile | None = Depends(get_optional_profile),
    db: Session = Depends(get_db),
) -> list[ArtworkOut]:
    """In: city slug (default: viewer's home city), limit/offset counted in artists.
    Out: works of those artists, each artist's works side by side, in feed order."""
    if city:
        base = db.scalar(select(City).where(City.slug == city))
        if base is None:
            raise HTTPException(404, "City not found")
    else:
        base = db.get(City, viewer.home_city_id) if viewer and viewer.home_city_id else None
    groups = build_feed(db, base, viewer.id if viewer else None, utcnow())
    return [work for group in groups[offset : offset + limit] for work in group]
