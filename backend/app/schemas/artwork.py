import uuid
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, field_validator

from app.models import ArtworkStatus


class ArtistSummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    username: str
    display_name: str
    avatar_url: str | None


class ArtworkCreate(BaseModel):
    artist_id: uuid.UUID
    city_id: int
    image_url: str
    thumbnail_url: str | None = None
    image_width_px: int | None = Field(default=None, gt=0)
    image_height_px: int | None = Field(default=None, gt=0)
    blurhash: str | None = None
    description: str = ""
    width_cm: float = Field(gt=0)
    height_cm: float = Field(gt=0)
    price: int | None = Field(default=None, ge=0)
    status: ArtworkStatus = ArtworkStatus.available


class ArtworkUpdate(BaseModel):
    # Non-nullable columns: omitted means "keep", explicit null is rejected (422).
    city_id: int = None
    image_url: str = None
    thumbnail_url: str | None = None
    image_width_px: int | None = Field(default=None, gt=0)
    image_height_px: int | None = Field(default=None, gt=0)
    blurhash: str | None = None
    description: str = None
    width_cm: float = Field(default=None, gt=0)
    height_cm: float = Field(default=None, gt=0)
    price: int | None = Field(default=None, ge=0)
    status: ArtworkStatus = None


class ArtworkOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    artist: ArtistSummary
    city_id: int
    image_url: str
    thumbnail_url: str | None
    image_width_px: int | None
    image_height_px: int | None
    blurhash: str | None
    description: str
    width_cm: float
    height_cm: float
    price: int | None
    status: ArtworkStatus
    created_at: datetime
    tags: list[str]

    @field_validator("tags", mode="before")
    @classmethod
    def tag_names(cls, tags: list) -> list[str]:
        return [t if isinstance(t, str) else t.name for t in tags]
