import uuid
from datetime import UTC, datetime

from sqlalchemy import JSON, ForeignKey, String, func, select
from sqlalchemy.orm import Mapped, column_property, mapped_column, relationship

from app.core.db import Base
from app.models.follow import Follow


class Profile(Base):
    __tablename__ = "profiles"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    username: Mapped[str] = mapped_column(String(30), unique=True, index=True)
    display_name: Mapped[str] = mapped_column(String(60))
    avatar_url: Mapped[str | None]
    banner_url: Mapped[str | None]
    bio: Mapped[str | None]
    headline: Mapped[str | None] = mapped_column(String(80))
    affiliation: Mapped[str | None] = mapped_column(String(80))
    open_for_commissions: Mapped[bool] = mapped_column(default=False)
    links: Mapped[list[str]] = mapped_column(JSON, default=list)
    theme: Mapped[dict] = mapped_column(JSON, default=dict)
    home_city_id: Mapped[int | None] = mapped_column(ForeignKey("cities.id"))
    password_hash: Mapped[str]
    created_at: Mapped[datetime] = mapped_column(default=lambda: datetime.now(UTC), index=True)
    followers_count: Mapped[int] = column_property(
        select(func.count()).where(Follow.followee_id == id).correlate_except(Follow).scalar_subquery()
    )

    artworks: Mapped[list["Artwork"]] = relationship(  # noqa: F821
        back_populates="artist", cascade="all, delete-orphan"
    )
    sent_messages: Mapped[list["Message"]] = relationship(  # noqa: F821
        back_populates="sender", foreign_keys="Message.sender_id", cascade="all, delete-orphan"
    )
    received_messages: Mapped[list["Message"]] = relationship(  # noqa: F821
        back_populates="recipient", foreign_keys="Message.recipient_id", cascade="all, delete-orphan"
    )
