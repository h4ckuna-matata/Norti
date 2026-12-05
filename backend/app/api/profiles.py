import uuid

from fastapi import APIRouter, Depends, HTTPException, Response
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.models import Profile
from app.schemas.profile import ProfileCreate, ProfileOut, ProfileUpdate

router = APIRouter(prefix="/profiles", tags=["profiles"])


def get_profile_or_404(db: Session, profile_id: uuid.UUID) -> Profile:
    profile = db.get(Profile, profile_id)
    if profile is None:
        raise HTTPException(404, "Profile not found")
    return profile


def ensure_username_free(db: Session, username: str) -> None:
    if db.scalar(select(Profile.id).where(Profile.username == username)):
        raise HTTPException(409, "Username taken")


@router.post("", operation_id="createProfile", status_code=201)
def create_profile(body: ProfileCreate, db: Session = Depends(get_db)) -> ProfileOut:
    ensure_username_free(db, body.username)
    profile = Profile(**body.model_dump())
    db.add(profile)
    db.commit()
    return profile


@router.get("/by-username/{username}", operation_id="getProfileByUsername")
def get_profile_by_username(username: str, db: Session = Depends(get_db)) -> ProfileOut:
    profile = db.scalar(select(Profile).where(Profile.username == username))
    if profile is None:
        raise HTTPException(404, "Profile not found")
    return profile


@router.get("/{profile_id}", operation_id="getProfile")
def get_profile(profile_id: uuid.UUID, db: Session = Depends(get_db)) -> ProfileOut:
    return get_profile_or_404(db, profile_id)


@router.patch("/{profile_id}", operation_id="updateProfile")
def update_profile(profile_id: uuid.UUID, body: ProfileUpdate, db: Session = Depends(get_db)) -> ProfileOut:
    profile = get_profile_or_404(db, profile_id)
    data = body.model_dump(exclude_unset=True)
    if "username" in data and data["username"] != profile.username:
        ensure_username_free(db, data["username"])
    for key, value in data.items():
        setattr(profile, key, value)
    db.commit()
    return profile


@router.delete("/{profile_id}", operation_id="deleteProfile", status_code=204)
def delete_profile(profile_id: uuid.UUID, db: Session = Depends(get_db)) -> Response:
    db.delete(get_profile_or_404(db, profile_id))
    db.commit()
    return Response(status_code=204)
