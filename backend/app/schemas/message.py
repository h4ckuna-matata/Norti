import uuid
from datetime import UTC, datetime
from typing import Annotated

from pydantic import AfterValidator, BaseModel, ConfigDict, StringConstraints

from app.schemas.artwork import ArtistSummary

# >------------------------------------------------------------------- Constants
MAX_BODY_CHARS = 2000

# SQLite returns naive datetimes; they are UTC, and clients need to know it.
UtcDatetime = Annotated[datetime, AfterValidator(lambda d: d if d.tzinfo else d.replace(tzinfo=UTC))]


class MessageCreate(BaseModel):
    body: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=MAX_BODY_CHARS)]
    artwork_id: uuid.UUID | None = None


class ArtworkSummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    thumbnail_url: str | None
    blurhash: str | None


class MessageOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    sender_id: uuid.UUID
    recipient_id: uuid.UUID
    body: str
    artwork: ArtworkSummary | None
    created_at: UtcDatetime


class ConversationOut(BaseModel):
    profile: ArtistSummary
    last_message: MessageOut
