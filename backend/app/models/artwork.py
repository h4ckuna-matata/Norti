import enum
import uuid
from datetime import UTC, datetime

from sqlalchemy import Enum, ForeignKey, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.db import Base
from app.models.profile import Profile
from app.models.tag import Tag, artwork_tags


class ArtworkStatus(enum.StrEnum):
    available = "available"
    reserved = "reserved"
    sold = "sold"
    not_for_sale = "not_for_sale"


class Artwork(Base):
    __tablename__ = "artworks"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    artist_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id", ondelete="CASCADE"), index=True)
    city_id: Mapped[int] = mapped_column(ForeignKey("cities.id"), index=True)
    image_url: Mapped[str | None]
    thumbnail_url: Mapped[str | None]
    image_width_px: Mapped[int | None]
    image_height_px: Mapped[int | None]
    blurhash: Mapped[str | None]
    description: Mapped[str] = mapped_column(Text, default="")
    width_cm: Mapped[float]
    height_cm: Mapped[float]
    price: Mapped[int | None]
    pin_order: Mapped[int | None]  # position among the artist's pinned works; null = not pinned
    status: Mapped[ArtworkStatus] = mapped_column(
        Enum(ArtworkStatus, native_enum=False, length=20), default=ArtworkStatus.available, index=True
    )
    created_at: Mapped[datetime] = mapped_column(default=lambda: datetime.now(UTC), index=True)

    artist: Mapped[Profile] = relationship(back_populates="artworks")
    tags: Mapped[list[Tag]] = relationship(secondary=artwork_tags, order_by=Tag.name)
