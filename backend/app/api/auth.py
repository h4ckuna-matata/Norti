from argon2.exceptions import VerifyMismatchError
from fastapi import APIRouter, Depends, HTTPException, Response
from fastapi.security import HTTPAuthorizationCredentials
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.profiles import ensure_username_free
from app.core.auth import bearer, find_session, get_current_profile, hasher, start_session
from app.core.db import get_db
from app.models import Profile
from app.schemas.auth import AuthOut, Credentials
from app.schemas.profile import ProfileOut

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/sign-up", operation_id="signUp", status_code=201)
def sign_up(body: Credentials, db: Session = Depends(get_db)) -> AuthOut:
    ensure_username_free(db, body.username)
    profile = Profile(
        username=body.username, display_name=body.username, password_hash=hasher.hash(body.password)
    )
    db.add(profile)
    db.commit()
    return AuthOut(token=start_session(db, profile), profile=profile)


@router.post("/sign-in", operation_id="signIn")
def sign_in(body: Credentials, db: Session = Depends(get_db)) -> AuthOut:
    profile = db.scalar(select(Profile).where(Profile.username == body.username))
    try:
        hasher.verify(profile.password_hash if profile else "", body.password)
    except (VerifyMismatchError, ValueError):
        raise HTTPException(401, "Wrong username or password")
    return AuthOut(token=start_session(db, profile), profile=profile)


@router.post("/sign-out", operation_id="signOut", status_code=204)
def sign_out(
    creds: HTTPAuthorizationCredentials | None = Depends(bearer), db: Session = Depends(get_db)
) -> Response:
    session = find_session(db, creds)
    if session:
        db.delete(session)
        db.commit()
    return Response(status_code=204)


@router.get("/me", operation_id="getMe")
def get_me(me: Profile = Depends(get_current_profile)) -> ProfileOut:
    return me
