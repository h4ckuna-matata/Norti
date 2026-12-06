import uuid
from datetime import UTC, datetime
from typing import Annotated

from pydantic import AfterValidator, BaseModel, ConfigDict, StringConstraints, model_validator

from app.models import ArtworkStatus, MessageKind
from app.schemas.artwork import ArtistSummary

# >------------------------------------------------------------------- Constants
MAX_BODY_CHARS = 2000
DEFAULT_BODIES = {
    MessageKind.buy_request: "I would like to buy this artwork.",
    MessageKind.like: "I like this artwork.",
}

# SQLite returns naive datetimes; they are UTC, and clients need to know it.
UtcDatetime = Annotated[datetime, AfterValidator(lambda d: d if d.tzinfo else d.replace(tzinfo=UTC))]
Body = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=MAX_BODY_CHARS)]


class MessageCreate(BaseModel):
    body: Body | None = None
    kind: MessageKind = MessageKind.text
    artwork_id: uuid.UUID | None = None

    @model_validator(mode="after")
    def check_kind(self):
        if self.kind in DEFAULT_BODIES:
            if self.artwork_id is None:
                raise ValueError(f"A {self.kind} message needs artwork_id")
            self.body = self.body or DEFAULT_BODIES[self.kind]
        elif self.body is None:
            raise ValueError("body is required")
        return self


class ArtworkSummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    thumbnail_url: str | None
    blurhash: str | None
    price: int | None
    status: ArtworkStatus


class MessageOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    sender_id: uuid.UUID
    recipient_id: uuid.UUID
    body: str
    kind: MessageKind
    artwork: ArtworkSummary | None
    created_at: UtcDatetime


class ConversationOut(BaseModel):
    profile: ArtistSummary
    last_message: MessageOut


class BuyRequestStatus(BaseModel):
    sent: bool
