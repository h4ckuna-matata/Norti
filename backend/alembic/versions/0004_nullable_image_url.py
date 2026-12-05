"""artworks.image_url nullable: image is uploaded after the artwork is created

Revision ID: 0004
Revises: 0003
"""

import sqlalchemy as sa
from alembic import op

revision = "0004"
down_revision = "0003"
branch_labels = None
depends_on = None


def upgrade() -> None:
    with op.batch_alter_table("artworks") as batch:
        batch.alter_column("image_url", existing_type=sa.String(), nullable=True)


def downgrade() -> None:
    with op.batch_alter_table("artworks") as batch:
        batch.alter_column("image_url", existing_type=sa.String(), nullable=False)
