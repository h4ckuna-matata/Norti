import uuid
from datetime import UTC, datetime

from sqlalchemy import String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.db import Base


class Profile(Base):
    __tablename__ = "profiles"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    username: Mapped[str] = mapped_column(String(30), unique=True, index=True)
    display_name: Mapped[str] = mapped_column(String(60))
    avatar_url: Mapped[str | None]
    bio: Mapped[str | None]
    link: Mapped[str | None]
    password_hash: Mapped[str]
    created_at: Mapped[datetime] = mapped_column(default=lambda: datetime.now(UTC), index=True)

    artworks: Mapped[list["Artwork"]] = relationship(  # noqa: F821
        back_populates="artist", cascade="all, delete-orphan"
    )
    sent_messages: Mapped[list["Message"]] = relationship(  # noqa: F821
        back_populates="sender", foreign_keys="Message.sender_id", cascade="all, delete-orphan"
    )
    received_messages: Mapped[list["Message"]] = relationship(  # noqa: F821
        back_populates="recipient", foreign_keys="Message.recipient_id", cascade="all, delete-orphan"
    )
