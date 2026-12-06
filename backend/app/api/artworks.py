import uuid

from fastapi import APIRouter, Depends, HTTPException, Query, Response, UploadFile
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.auth import get_current_profile
from app.core.db import get_db, get_or_404
from app.models import Artwork, ArtworkStatus, City, Profile, Tag
from app.schemas.artwork import ArtworkCreate, ArtworkOut, ArtworkUpdate
from app.services.hashtags import set_artwork_tags
from app.services.images import MAX_UPLOAD_BYTES, InvalidImage, delete_media_files, save_artwork_image

router = APIRouter(prefix="/artworks", tags=["artworks"])


def get_own_artwork(
    artwork_id: uuid.UUID, me: Profile = Depends(get_current_profile), db: Session = Depends(get_db)
) -> Artwork:
    artwork = get_or_404(db, Artwork, artwork_id, "Artwork")
    if artwork.artist_id != me.id:
        raise HTTPException(403, "Not your artwork")
    return artwork


@router.post("", operation_id="createArtwork", status_code=201)
def create_artwork(
    body: ArtworkCreate, me: Profile = Depends(get_current_profile), db: Session = Depends(get_db)
) -> ArtworkOut:
    get_or_404(db, City, body.city_id, "City")
    artwork = Artwork(**body.model_dump(), artist_id=me.id)
    set_artwork_tags(db, artwork)
    db.add(artwork)
    db.commit()
    return artwork


@router.get("", operation_id="listArtworks")
def list_artworks(
    city: str | None = None,
    tag: str | None = None,
    status: ArtworkStatus | None = None,
    artist_id: uuid.UUID | None = None,
    limit: int = Query(20, ge=1, le=100),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db),
) -> list[ArtworkOut]:
    query = (
        select(Artwork)
        .where(Artwork.image_url.is_not(None))
        .options(selectinload(Artwork.artist), selectinload(Artwork.tags))
        .order_by(Artwork.created_at.desc())
        .limit(limit)
        .offset(offset)
    )
    if city:
        query = query.join(City).where(City.slug == city)
    if tag:
        query = query.where(Artwork.tags.any(Tag.name == tag.lower().lstrip("#")))
    if status:
        query = query.where(Artwork.status == status)
    if artist_id:
        query = query.where(Artwork.artist_id == artist_id)
    return db.scalars(query).all()


@router.get("/{artwork_id}", operation_id="getArtwork")
def get_artwork(artwork_id: uuid.UUID, db: Session = Depends(get_db)) -> ArtworkOut:
    return get_or_404(db, Artwork, artwork_id, "Artwork")


@router.patch("/{artwork_id}", operation_id="updateArtwork")
def update_artwork(
    body: ArtworkUpdate, artwork: Artwork = Depends(get_own_artwork), db: Session = Depends(get_db)
) -> ArtworkOut:
    data = body.model_dump(exclude_unset=True)
    if "city_id" in data:
        get_or_404(db, City, data["city_id"], "City")
    for key, value in data.items():
        setattr(artwork, key, value)
    if "description" in data:
        set_artwork_tags(db, artwork)
    db.commit()
    return artwork


@router.post("/{artwork_id}/image", operation_id="uploadArtworkImage")
def upload_artwork_image(
    file: UploadFile, artwork: Artwork = Depends(get_own_artwork), db: Session = Depends(get_db)
) -> ArtworkOut:
    data = file.file.read(MAX_UPLOAD_BYTES + 1)
    if len(data) > MAX_UPLOAD_BYTES:
        raise HTTPException(413, "Image too large")
    try:
        image_path, thumb_path, width, height, hash_ = save_artwork_image(data)
    except InvalidImage as e:
        raise HTTPException(400, str(e))
    old_files = (artwork.image_url, artwork.thumbnail_url)
    artwork.image_url, artwork.thumbnail_url = image_path, thumb_path
    artwork.image_width_px, artwork.image_height_px = width, height
    artwork.blurhash = hash_
    db.commit()
    delete_media_files(*old_files)
    return artwork


@router.delete("/{artwork_id}", operation_id="deleteArtwork", status_code=204)
def delete_artwork(artwork: Artwork = Depends(get_own_artwork), db: Session = Depends(get_db)) -> Response:
    files = (artwork.image_url, artwork.thumbnail_url)
    db.delete(artwork)
    db.commit()
    delete_media_files(*files)
    return Response(status_code=204)
