import uuid
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field

# >------------------------------------------------------------------- Constants
USERNAME_PATTERN = r"^[a-zA-Z0-9_.]{3,30}$"


class ProfileCreate(BaseModel):
    username: str = Field(pattern=USERNAME_PATTERN)
    display_name: str = Field(min_length=1, max_length=60)
    avatar_url: str | None = None
    bio: str | None = None
    link: str | None = None


class ProfileUpdate(BaseModel):
    # Non-nullable columns: omitted means "keep", explicit null is rejected (422).
    username: str = Field(default=None, pattern=USERNAME_PATTERN)
    display_name: str = Field(default=None, min_length=1, max_length=60)
    avatar_url: str | None = None
    bio: str | None = None
    link: str | None = None


class ProfileOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    username: str
    display_name: str
    avatar_url: str | None
    bio: str | None
    link: str | None
    created_at: datetime
