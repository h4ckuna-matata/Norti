import enum
import uuid
from datetime import UTC, datetime

from sqlalchemy import Enum, ForeignKey, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.db import Base
from app.models.artwork import Artwork
from app.models.profile import Profile


class MessageKind(enum.StrEnum):
    text = "text"
    buy_request = "buy_request"
    like = "like"


class Message(Base):
    __tablename__ = "messages"

    id: Mapped[int] = mapped_column(primary_key=True)
    sender_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id", ondelete="CASCADE"), index=True)
    recipient_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("profiles.id", ondelete="CASCADE"), index=True)
    body: Mapped[str] = mapped_column(Text)
    kind: Mapped[MessageKind] = mapped_column(
        Enum(MessageKind, native_enum=False, length=20), default=MessageKind.text
    )
    artwork_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("artworks.id", ondelete="SET NULL"))
    created_at: Mapped[datetime] = mapped_column(default=lambda: datetime.now(UTC))

    sender: Mapped[Profile] = relationship(back_populates="sent_messages", foreign_keys=[sender_id])
    recipient: Mapped[Profile] = relationship(back_populates="received_messages", foreign_keys=[recipient_id])
    artwork: Mapped[Artwork | None] = relationship()
