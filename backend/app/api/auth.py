from argon2.exceptions import VerifyMismatchError
from fastapi import APIRouter, Depends, HTTPException, Response
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.profiles import ensure_username_free
from app.core.auth import hasher, start_session
from app.core.db import get_db
from app.models import Profile
from app.schemas.auth import Credentials
from app.schemas.profile import ProfileOut

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/sign-up", operation_id="signUp", status_code=201)
def sign_up(body: Credentials, response: Response, db: Session = Depends(get_db)) -> ProfileOut:
    ensure_username_free(db, body.username)
    profile = Profile(
        username=body.username, display_name=body.username, password_hash=hasher.hash(body.password)
    )
    db.add(profile)
    db.commit()
    start_session(db, response, profile)
    return profile


@router.post("/sign-in", operation_id="signIn")
def sign_in(body: Credentials, response: Response, db: Session = Depends(get_db)) -> ProfileOut:
    profile = db.scalar(select(Profile).where(Profile.username == body.username))
    try:
        hasher.verify(profile.password_hash if profile else "", body.password)
    except (VerifyMismatchError, ValueError):
        raise HTTPException(401, "Wrong username or password")
    start_session(db, response, profile)
    return profile
