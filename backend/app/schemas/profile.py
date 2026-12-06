import uuid
from datetime import datetime
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator

# >------------------------------------------------------------------- Constants
USERNAME_PATTERN = r"^[a-zA-Z0-9_.]{3,30}$"
HEX_COLOR = r"^#[0-9A-Fa-f]{6}$"
URL_PATTERN = r"^https?://\S+$"
MAX_LINKS = 3
MAX_PINNED = 6

Link = Annotated[str, Field(max_length=200, pattern=URL_PATTERN)]
Font = Literal["bricolage", "plex_mono", "fraunces", "instrument_serif", "caveat", "unbounded", "syne", "pixel"]
Texture = Literal["none", "grain", "dots", "grid"]
AvatarShape = Literal["circle", "square", "rounded", "arch", "hexagon", "blob"]
ArtworkShape = Literal["sharp", "rounded", "arch"]
GalleryLayout = Literal["grid", "masonry", "column", "strip"]
Section = Literal["bio", "pinned", "gallery", "for_sale", "links"]
DEFAULT_SECTIONS: list[Section] = ["bio", "pinned", "gallery", "for_sale", "links"]


class ProfileTheme(BaseModel):
    """Look of a profile page; every field has a default, so a stored {} is a valid theme."""

    font: Font = "bricolage"
    bg_color: str = Field(default="#EFEEEA", pattern=HEX_COLOR)
    text_color: str = Field(default="#121212", pattern=HEX_COLOR)
    accent_color: str = Field(default="#2F3BFF", pattern=HEX_COLOR)
    texture: Texture = "none"
    avatar_shape: AvatarShape = "circle"
    artwork_shape: ArtworkShape = "sharp"
    gallery_layout: GalleryLayout = "grid"
    gallery_columns: int = Field(default=2, ge=2, le=4)
    gallery_gap: int = Field(default=4, ge=0, le=16)
    sections: list[Section] = Field(default=DEFAULT_SECTIONS)

    @field_validator("sections")
    @classmethod
    def unique_sections(cls, sections: list[str]) -> list[str]:
        if len(set(sections)) != len(sections):
            raise ValueError("Sections must not repeat")
        return sections


class ProfileUpdate(BaseModel):
    # Non-nullable columns: omitted means "keep", explicit null is rejected (422).
    # Avatar and banner are set only by their upload endpoints.
    username: str = Field(default=None, pattern=USERNAME_PATTERN)
    display_name: str = Field(default=None, min_length=1, max_length=60)
    bio: str | None = Field(default=None, max_length=500)
    headline: str | None = Field(default=None, max_length=80)
    affiliation: str | None = Field(default=None, max_length=80)
    open_for_commissions: bool = None
    links: list[Link] = Field(default=None, max_length=MAX_LINKS)
    theme: ProfileTheme = None
    home_city_id: int | None = None


class PinnedUpdate(BaseModel):
    artwork_ids: list[uuid.UUID] = Field(max_length=MAX_PINNED)


class ProfileOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    username: str
    display_name: str
    avatar_url: str | None
    banner_url: str | None
    bio: str | None
    headline: str | None
    affiliation: str | None
    open_for_commissions: bool
    links: list[str]
    theme: ProfileTheme
    home_city_id: int | None
    followers_count: int
    is_followed: bool = False  # by the signed-in viewer; filled only by the profile GET endpoints
    created_at: datetime
