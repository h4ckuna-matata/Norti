from pydantic import BaseModel, Field

from app.schemas.profile import USERNAME_PATTERN, ProfileOut


class Credentials(BaseModel):
    username: str = Field(pattern=USERNAME_PATTERN)
    password: str = Field(min_length=8, max_length=128)


class AuthOut(BaseModel):
    token: str
    profile: ProfileOut
