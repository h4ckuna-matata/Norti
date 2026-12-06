import secrets
from datetime import UTC, datetime, timedelta

from argon2 import PasswordHasher
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.db import get_db
from app.models import AuthSession, Profile

hasher = PasswordHasher()
bearer = HTTPBearer(auto_error=False)


def utcnow() -> datetime:
    # SQLite returns naive datetimes, so compare in naive UTC.
    return datetime.now(UTC).replace(tzinfo=None)


def start_session(db: Session, profile: Profile) -> str:
    token = secrets.token_urlsafe(32)
    ttl = timedelta(hours=settings.session_ttl_hours)
    db.add(AuthSession(token=token, profile_id=profile.id, expires_at=utcnow() + ttl))
    db.commit()
    return token


def profile_for_token(db: Session, token: str | None) -> Profile | None:
    session = db.get(AuthSession, token) if token else None
    if session is None or session.expires_at < utcnow():
        return None
    return db.get(Profile, session.profile_id)


def find_session(db: Session, creds: HTTPAuthorizationCredentials | None) -> AuthSession | None:
    return db.get(AuthSession, creds.credentials) if creds else None


def get_current_profile(
    creds: HTTPAuthorizationCredentials | None = Depends(bearer), db: Session = Depends(get_db)
) -> Profile:
    profile = profile_for_token(db, creds.credentials if creds else None)
    if profile is None:
        raise HTTPException(401, "Not signed in")
    return profile


def get_optional_profile(
    creds: HTTPAuthorizationCredentials | None = Depends(bearer), db: Session = Depends(get_db)
) -> Profile | None:
    return profile_for_token(db, creds.credentials if creds else None)
