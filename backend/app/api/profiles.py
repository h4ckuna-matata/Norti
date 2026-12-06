import uuid

from fastapi import APIRouter, Depends, HTTPException, Query, Response, UploadFile
from sqlalchemy import func, select, update
from sqlalchemy.orm import Session, selectinload

from app.core.auth import get_current_profile, get_optional_profile
from app.core.db import get_db, get_or_404
from app.models import Artwork, City, Follow, Profile
from app.schemas.artwork import ArtistSummary, ArtworkOut
from app.schemas.profile import PinnedUpdate, ProfileOut, ProfileUpdate
from app.services.images import (
    MAX_UPLOAD_BYTES,
    InvalidImage,
    delete_media_files,
    read_media_file,
    save_profile_image,
)

router = APIRouter(prefix="/profiles", tags=["profiles"])


def get_own_profile(profile_id: uuid.UUID, me: Profile = Depends(get_current_profile)) -> Profile:
    if profile_id != me.id:
        raise HTTPException(403, "Not your profile")
    return me


def ensure_username_free(db: Session, username: str) -> None:
    if db.scalar(select(Profile.id).where(Profile.username == username)):
        raise HTTPException(409, "Username taken")


def read_upload(file: UploadFile) -> bytes:
    data = file.file.read(MAX_UPLOAD_BYTES + 1)
    if len(data) > MAX_UPLOAD_BYTES:
        raise HTTPException(413, "Image too large")
    return data


def set_profile_image(db: Session, profile: Profile, field: str, data: bytes) -> Profile:
    """Saves data as the avatar or banner (field), replacing and deleting the old file."""
    try:
        path = save_profile_image(data, field.removesuffix("_url"))
    except InvalidImage as e:
        raise HTTPException(400, str(e))
    old = getattr(profile, field)
    setattr(profile, field, path)
    db.commit()
    delete_media_files(old)
    return profile


def clear_profile_image(db: Session, profile: Profile, field: str) -> Profile:
    old = getattr(profile, field)
    setattr(profile, field, None)
    db.commit()
    delete_media_files(old)
    return profile


def profile_for_viewer(db: Session, profile: Profile, viewer: Profile | None) -> ProfileOut:
    """In: profile and the signed-in viewer (or None). Out: ProfileOut with is_followed set."""
    followed = viewer is not None and db.get(Follow, (viewer.id, profile.id)) is not None
    return ProfileOut.model_validate(profile).model_copy(update={"is_followed": followed})


@router.get("/search", operation_id="searchProfiles")
def search_profiles(
    q: str = Query(min_length=1), limit: int = Query(20, ge=1, le=50), db: Session = Depends(get_db)
) -> list[ArtistSummary]:
    """In: part of a handle or display name (a leading @ is ignored). Out: matches, handle-prefix hits first."""
    text = q.strip().removeprefix("@").lower()
    if not text:
        return []
    escaped = text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    username = func.py_lower(Profile.username)
    pattern = f"%{escaped}%"
    matches = username.like(pattern, escape="\\") | func.py_lower(Profile.display_name).like(pattern, escape="\\")
    prefix_first = username.like(f"{escaped}%", escape="\\").desc()
    return db.scalars(select(Profile).where(matches).order_by(prefix_first, username).limit(limit)).all()


@router.get("/by-username/{username}", operation_id="getProfileByUsername")
def get_profile_by_username(
    username: str, viewer: Profile | None = Depends(get_optional_profile), db: Session = Depends(get_db)
) -> ProfileOut:
    profile = db.scalar(select(Profile).where(Profile.username == username))
    if profile is None:
        raise HTTPException(404, "Profile not found")
    return profile_for_viewer(db, profile, viewer)


@router.get("/{profile_id}", operation_id="getProfile")
def get_profile(
    profile_id: uuid.UUID, viewer: Profile | None = Depends(get_optional_profile), db: Session = Depends(get_db)
) -> ProfileOut:
    return profile_for_viewer(db, get_or_404(db, Profile, profile_id, "Profile"), viewer)


@router.patch("/{profile_id}", operation_id="updateProfile")
def update_profile(
    body: ProfileUpdate, profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)
) -> ProfileOut:
    data = body.model_dump(exclude_unset=True)
    if "username" in data and data["username"] != profile.username:
        ensure_username_free(db, data["username"])
    if data.get("home_city_id") is not None:
        get_or_404(db, City, data["home_city_id"], "City")
    for key, value in data.items():
        setattr(profile, key, value)
    db.commit()
    return profile


@router.post("/{profile_id}/avatar", operation_id="uploadAvatar")
def upload_avatar(
    file: UploadFile, profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)
) -> ProfileOut:
    return set_profile_image(db, profile, "avatar_url", read_upload(file))


@router.delete("/{profile_id}/avatar", operation_id="deleteAvatar")
def delete_avatar(profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)) -> ProfileOut:
    return clear_profile_image(db, profile, "avatar_url")


@router.post("/{profile_id}/banner", operation_id="uploadBanner")
def upload_banner(
    file: UploadFile, profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)
) -> ProfileOut:
    return set_profile_image(db, profile, "banner_url", read_upload(file))


@router.post("/{profile_id}/banner/from-artwork/{artwork_id}", operation_id="setBannerFromArtwork")
def set_banner_from_artwork(
    artwork_id: uuid.UUID, profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)
) -> ProfileOut:
    artwork = get_or_404(db, Artwork, artwork_id, "Artwork")
    if artwork.artist_id != profile.id:
        raise HTTPException(403, "Not your artwork")
    if artwork.image_url is None:
        raise HTTPException(400, "Artwork has no image")
    # A copy, so deleting the artwork later does not take the banner with it.
    return set_profile_image(db, profile, "banner_url", read_media_file(artwork.image_url))


@router.delete("/{profile_id}/banner", operation_id="deleteBanner")
def delete_banner(profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)) -> ProfileOut:
    return clear_profile_image(db, profile, "banner_url")


@router.put("/{profile_id}/pinned", operation_id="setPinnedArtworks")
def set_pinned_artworks(
    body: PinnedUpdate, profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)
) -> list[ArtworkOut]:
    """In: ordered artwork ids (own, up to 6). Out: the pinned artworks in that order."""
    if len(set(body.artwork_ids)) != len(body.artwork_ids):
        raise HTTPException(422, "Artworks must not repeat")
    artworks = {a.id: a for a in db.scalars(select(Artwork).where(Artwork.id.in_(body.artwork_ids)))}
    if len(artworks) != len(body.artwork_ids) or any(a.artist_id != profile.id for a in artworks.values()):
        raise HTTPException(403, "Only your own artworks can be pinned")
    db.execute(update(Artwork).where(Artwork.artist_id == profile.id).values(pin_order=None))
    for order, artwork_id in enumerate(body.artwork_ids):
        artworks[artwork_id].pin_order = order
    db.commit()
    query = (
        select(Artwork)
        .options(selectinload(Artwork.artist), selectinload(Artwork.tags))
        .where(Artwork.artist_id == profile.id, Artwork.pin_order.is_not(None))
        .order_by(Artwork.pin_order)
    )
    return db.scalars(query).all()


@router.delete("/{profile_id}", operation_id="deleteProfile", status_code=204)
def delete_profile(profile: Profile = Depends(get_own_profile), db: Session = Depends(get_db)) -> Response:
    files = [profile.avatar_url, profile.banner_url]
    files += [path for a in profile.artworks for path in (a.image_url, a.thumbnail_url)]
    db.delete(profile)
    db.commit()
    delete_media_files(*files)
    return Response(status_code=204)
