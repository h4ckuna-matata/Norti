"""follows table; profile home city

Revision ID: 0008
Revises: 0007
"""

import sqlalchemy as sa
from alembic import op

revision = "0008"
down_revision = "0007"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "follows",
        sa.Column("follower_id", sa.Uuid(), sa.ForeignKey("profiles.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("followee_id", sa.Uuid(), sa.ForeignKey("profiles.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("created_at", sa.DateTime(), nullable=False),
    )
    op.create_index("ix_follows_followee_id", "follows", ["followee_id"])
    with op.batch_alter_table("profiles") as batch:
        batch.add_column(sa.Column("home_city_id", sa.Integer(), nullable=True))
        batch.create_foreign_key("fk_profiles_home_city_id", "cities", ["home_city_id"], ["id"])


def downgrade() -> None:
    with op.batch_alter_table("profiles") as batch:
        batch.drop_constraint("fk_profiles_home_city_id", type_="foreignkey")
        batch.drop_column("home_city_id")
    op.drop_index("ix_follows_followee_id", "follows")
    op.drop_table("follows")
