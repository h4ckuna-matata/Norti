"""profile customization: banner, headline, links, theme JSON; pinned artworks

Revision ID: 0007
Revises: 0006
"""

import sqlalchemy as sa
from alembic import op

revision = "0007"
down_revision = "0006"
branch_labels = None
depends_on = None


def upgrade() -> None:
    with op.batch_alter_table("profiles") as batch:
        batch.add_column(sa.Column("banner_url", sa.String(), nullable=True))
        batch.add_column(sa.Column("headline", sa.String(80), nullable=True))
        batch.add_column(sa.Column("affiliation", sa.String(80), nullable=True))
        batch.add_column(sa.Column("open_for_commissions", sa.Boolean(), nullable=False, server_default=sa.false()))
        batch.add_column(sa.Column("links", sa.JSON(), nullable=False, server_default="[]"))
        batch.add_column(sa.Column("theme", sa.JSON(), nullable=False, server_default="{}"))
    op.execute("UPDATE profiles SET links = json_array(link) WHERE link IS NOT NULL AND link != ''")
    with op.batch_alter_table("profiles") as batch:
        batch.drop_column("link")
    with op.batch_alter_table("artworks") as batch:
        batch.add_column(sa.Column("pin_order", sa.Integer(), nullable=True))


def downgrade() -> None:
    with op.batch_alter_table("artworks") as batch:
        batch.drop_column("pin_order")
    with op.batch_alter_table("profiles") as batch:
        batch.add_column(sa.Column("link", sa.String(), nullable=True))
    op.execute("UPDATE profiles SET link = json_extract(links, '$[0]')")
    with op.batch_alter_table("profiles") as batch:
        for column in ("theme", "links", "open_for_commissions", "affiliation", "headline", "banner_url"):
            batch.drop_column(column)
