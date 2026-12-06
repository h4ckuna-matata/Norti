"""backfill artworks.blurhash from existing thumbnails

Revision ID: 0009
Revises: 0008
"""

import sqlalchemy as sa
from alembic import op
from PIL import Image

from app.core.config import MEDIA_DIR
from app.services.images import blurhash_of

revision = "0009"
down_revision = "0008"
branch_labels = None
depends_on = None


def upgrade() -> None:
    db = op.get_bind()
    rows = db.execute(sa.text("SELECT id, thumbnail_url FROM artworks WHERE thumbnail_url IS NOT NULL")).all()
    for id_, thumb in rows:
        path = MEDIA_DIR / thumb
        if not path.exists():
            continue
        with Image.open(path) as img:
            hash_ = blurhash_of(img)
        db.execute(sa.text("UPDATE artworks SET blurhash = :h WHERE id = :id"), {"h": hash_, "id": id_})


def downgrade() -> None:
    pass
