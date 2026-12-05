"""password hash on profiles, sessions

Revision ID: 0003
Revises: 0002
"""

import sqlalchemy as sa
from alembic import op

revision = "0003"
down_revision = "0002"
branch_labels = None
depends_on = None


def upgrade() -> None:
    with op.batch_alter_table("profiles") as batch:
        # Existing profiles get an empty hash: they exist but cannot sign in.
        batch.add_column(sa.Column("password_hash", sa.String(), nullable=False, server_default=""))

    op.create_table(
        "sessions",
        sa.Column("token", sa.String(64), primary_key=True),
        sa.Column("profile_id", sa.Uuid(), sa.ForeignKey("profiles.id", ondelete="CASCADE"), nullable=False),
        sa.Column("created_at", sa.DateTime(), nullable=False),
        sa.Column("expires_at", sa.DateTime(), nullable=False),
    )
    op.create_index("ix_sessions_profile_id", "sessions", ["profile_id"])


def downgrade() -> None:
    op.drop_table("sessions")
    with op.batch_alter_table("profiles") as batch:
        batch.drop_column("password_hash")
