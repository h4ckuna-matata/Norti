import re

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import Artwork, Tag

# >------------------------------------------------------------------- Constants
HASHTAG_RE = re.compile(r"#(\w{1,50})")
MAX_TAGS = 10


def extract_hashtags(text: str) -> list[str]:
    names = dict.fromkeys(m.lower() for m in HASHTAG_RE.findall(text))
    return list(names)[:MAX_TAGS]


def set_artwork_tags(db: Session, artwork: Artwork) -> None:
    names = extract_hashtags(artwork.description)
    existing = db.scalars(select(Tag).where(Tag.name.in_(names))).all() if names else []
    by_name = {t.name: t for t in existing}
    artwork.tags = [by_name.get(n) or Tag(name=n) for n in names]
