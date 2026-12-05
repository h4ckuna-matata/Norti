import secrets
from datetime import UTC, datetime, timedelta

from argon2 import PasswordHasher
from fastapi import Depends, HTTPException, Response
from fastapi.security import APIKeyCookie
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.db import get_db
from app.models import AuthSession, Profile

# >------------------------------------------------------------------- Constants
COOKIE_NAME = "session"

hasher = PasswordHasher()
session_cookie = APIKeyCookie(name=COOKIE_NAME, auto_error=False)


def utcnow() -> datetime:
    # SQLite returns naive datetimes, so compare in naive UTC.
    return datetime.now(UTC).replace(tzinfo=None)


def start_session(db: Session, response: Response, profile: Profile) -> None:
    token = secrets.token_urlsafe(32)
    ttl = timedelta(hours=settings.session_ttl_hours)
    db.add(AuthSession(token=token, profile_id=profile.id, expires_at=utcnow() + ttl))
    db.commit()
    response.set_cookie(
        COOKIE_NAME, token, max_age=int(ttl.total_seconds()), httponly=True, samesite="lax"
    )


def get_current_profile(token: str | None = Depends(session_cookie), db: Session = Depends(get_db)) -> Profile:
    session = db.get(AuthSession, token) if token else None
    if session is None or session.expires_at < utcnow():
        raise HTTPException(401, "Not signed in")
    return db.get(Profile, session.profile_id)
