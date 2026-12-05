"""profiles, cities, artworks, tags

Revision ID: 0002
Revises: 0001
"""

import sqlalchemy as sa
from alembic import op

revision = "0002"
down_revision = "0001"
branch_labels = None
depends_on = None

# >------------------------------------------------------------------- Constants
# Approximate city-centre coordinates.
CITIES = [
    ("Warszawa", "warszawa", 52.2297, 21.0122),
    ("Kraków", "krakow", 50.0647, 19.9450),
    ("Łódź", "lodz", 51.7592, 19.4560),
    ("Wrocław", "wroclaw", 51.1079, 17.0385),
    ("Poznań", "poznan", 52.4064, 16.9252),
    ("Gdańsk", "gdansk", 54.3520, 18.6466),
    ("Szczecin", "szczecin", 53.4285, 14.5528),
    ("Bydgoszcz", "bydgoszcz", 53.1235, 18.0084),
    ("Lublin", "lublin", 51.2465, 22.5684),
    ("Białystok", "bialystok", 53.1325, 23.1688),
    ("Katowice", "katowice", 50.2649, 19.0238),
    ("Gdynia", "gdynia", 54.5189, 18.5305),
    ("Częstochowa", "czestochowa", 50.8118, 19.1203),
    ("Radom", "radom", 51.4027, 21.1471),
    ("Toruń", "torun", 53.0138, 18.5984),
    ("Rzeszów", "rzeszow", 50.0412, 21.9991),
    ("Kielce", "kielce", 50.8661, 20.6286),
    ("Olsztyn", "olsztyn", 53.7784, 20.4801),
]


def upgrade() -> None:
    op.create_table(
        "profiles",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("username", sa.String(30), nullable=False),
        sa.Column("display_name", sa.String(60), nullable=False),
        sa.Column("avatar_url", sa.String(), nullable=True),
        sa.Column("bio", sa.String(), nullable=True),
        sa.Column("link", sa.String(), nullable=True),
        sa.Column("created_at", sa.DateTime(), nullable=False),
    )
    op.create_index("ix_profiles_username", "profiles", ["username"], unique=True)
    op.create_index("ix_profiles_created_at", "profiles", ["created_at"])

    cities = op.create_table(
        "cities",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("name", sa.String(60), nullable=False),
        sa.Column("slug", sa.String(60), nullable=False, unique=True),
        sa.Column("lat", sa.Double(), nullable=True),
        sa.Column("lng", sa.Double(), nullable=True),
    )

    op.create_table(
        "tags",
        sa.Column("id", sa.Integer(), primary_key=True),
        sa.Column("name", sa.String(50), nullable=False, unique=True),
    )

    op.create_table(
        "artworks",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column("artist_id", sa.Uuid(), sa.ForeignKey("profiles.id", ondelete="CASCADE"), nullable=False),
        sa.Column("city_id", sa.Integer(), sa.ForeignKey("cities.id"), nullable=False),
        sa.Column("image_url", sa.String(), nullable=False),
        sa.Column("thumbnail_url", sa.String(), nullable=True),
        sa.Column("image_width_px", sa.Integer(), nullable=True),
        sa.Column("image_height_px", sa.Integer(), nullable=True),
        sa.Column("blurhash", sa.String(), nullable=True),
        sa.Column("description", sa.Text(), nullable=False),
        sa.Column("width_cm", sa.Double(), nullable=False),
        sa.Column("height_cm", sa.Double(), nullable=False),
        sa.Column("price", sa.Integer(), nullable=True),
        sa.Column(
            "status",
            sa.Enum("available", "reserved", "sold", "not_for_sale", name="artworkstatus", native_enum=False, length=20),
            nullable=False,
        ),
        sa.Column("created_at", sa.DateTime(), nullable=False),
    )
    op.create_index("ix_artworks_artist_id", "artworks", ["artist_id"])
    op.create_index("ix_artworks_city_id", "artworks", ["city_id"])
    op.create_index("ix_artworks_status", "artworks", ["status"])
    op.create_index("ix_artworks_created_at", "artworks", ["created_at"])

    op.create_table(
        "artwork_tags",
        sa.Column("artwork_id", sa.Uuid(), sa.ForeignKey("artworks.id", ondelete="CASCADE"), primary_key=True),
        sa.Column("tag_id", sa.Integer(), sa.ForeignKey("tags.id", ondelete="CASCADE"), primary_key=True),
    )
    op.create_index("ix_artwork_tags_tag_id", "artwork_tags", ["tag_id"])

    op.bulk_insert(cities, [dict(name=n, slug=s, lat=lat, lng=lng) for n, s, lat, lng in CITIES])


def downgrade() -> None:
    op.drop_table("artwork_tags")
    op.drop_table("artworks")
    op.drop_table("tags")
    op.drop_table("cities")
    op.drop_table("profiles")
