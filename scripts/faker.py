import argparse
import csv
import random
import sys
import uuid
from pathlib import Path

from sqlalchemy import select
from sqlalchemy.orm import Session

BACKEND_DIR = Path(__file__).resolve().parents[1] / "backend"
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.core.auth import hasher
from app.core.db import SessionLocal
from app.models import Artwork, ArtworkStatus, City, Follow, Profile
from app.services.hashtags import set_artwork_tags
from app.services.images import save_artwork_image, save_profile_image

# >------------------------------------------------------------------- Constants
DEFAULT_USER_COUNT = 5
FAKE_PASSWORD = "password123"  # every fake profile, local dev only
METADATA_FILE = "paintings_metadata.csv"
PROFILE_NAMES = ("Alex Morgan", "Taylor Kim", "Jordan Lee", "Casey Patel", "Riley Chen")
PROFILE_BIOS = (
    "Painter exploring color, texture, and everyday moments.",
    "I make small studies inspired by places and people.",
    "Working with bold shapes and quiet colors.",
    "Artist experimenting with traditional and digital techniques.",
    "Collecting ideas from walks, books, and conversations.",
)
ARTWORK_TAGS = ("abstract", "portrait", "landscape", "study", "color", "light")
PROFILE_HEADLINES = (
    "Oil, dust and slow afternoons",
    "Drawing every single day",
    "Studies first, masterpieces later",
    "Color is a mood",
    "Small canvases, big feelings",
)
PROFILE_AFFILIATIONS = ("ASP Kraków · II rok", "ASP Warszawa · IV rok", "Self-taught", "ASP Gdańsk · alumni", None)
PINNED_COUNT = 3
FOLLOWS_PER_PROFILE = 2
# Hand-picked looks, so the demo shows how different profiles can be.
PROFILE_THEMES = (
    {"font": "fraunces", "bg_color": "#F3EADB", "text_color": "#3B2416", "accent_color": "#C2522D",
     "texture": "grain", "avatar_shape": "arch", "artwork_shape": "arch", "gallery_layout": "masonry"},
    {"font": "unbounded", "bg_color": "#0E0E10", "text_color": "#F2F2F2", "accent_color": "#C6FF3D",
     "texture": "grid", "avatar_shape": "square", "artwork_shape": "sharp", "gallery_layout": "grid",
     "gallery_columns": 3, "gallery_gap": 2},
    {"font": "caveat", "bg_color": "#FBE7EC", "text_color": "#5A1F33", "accent_color": "#E0457B",
     "texture": "dots", "avatar_shape": "blob", "artwork_shape": "rounded", "gallery_layout": "masonry",
     "gallery_gap": 10, "sections": ["bio", "gallery", "pinned", "for_sale", "links"]},
    {"font": "pixel", "bg_color": "#1B1F5E", "text_color": "#FFE45C", "accent_color": "#FF6FB5",
     "texture": "grid", "avatar_shape": "hexagon", "artwork_shape": "sharp", "gallery_layout": "strip"},
    {"font": "instrument_serif", "bg_color": "#E4E9E1", "text_color": "#1F3324", "accent_color": "#3E7B4F",
     "texture": "none", "avatar_shape": "rounded", "artwork_shape": "rounded", "gallery_layout": "column",
     "gallery_gap": 16, "sections": ["pinned", "bio", "for_sale", "gallery", "links"]},
)


def read_paintings(images_dir: Path) -> list[dict]:
    """In: folder with images and paintings_metadata.csv. Out: CSV rows whose image file exists."""
    metadata = images_dir / METADATA_FILE
    if not metadata.is_file():
        raise FileNotFoundError(f"Missing {metadata}")
    with metadata.open(encoding="utf-8") as file:
        rows = [row for row in csv.DictReader(file) if (images_dir / row["filename"]).is_file()]
    if not rows:
        raise ValueError(f"No images from {METADATA_FILE} found in {images_dir}.")
    return rows


def describe(row: dict, randomizer: random.Random) -> str:
    """In: CSV row. Out: "Title\\nMedium, date #tag" (the app shows the first line as the title)."""
    details = ", ".join(part for part in (row["medium"], row["date"]) if part)
    return f"{row['title']}\n{details} #{randomizer.choice(ARTWORK_TAGS)}"


def create_profile(randomizer: random.Random, password_hash: str, index: int) -> Profile:
    """In: index of the profile. Out: profile with text and one of PROFILE_THEMES (images come later)."""
    profile_id = uuid.uuid4()
    username = f"artist_{profile_id.hex[:20]}"
    return Profile(
        id=profile_id,
        username=username,
        display_name=randomizer.choice(PROFILE_NAMES),
        bio=randomizer.choice(PROFILE_BIOS),
        headline=PROFILE_HEADLINES[index % len(PROFILE_HEADLINES)],
        affiliation=PROFILE_AFFILIATIONS[index % len(PROFILE_AFFILIATIONS)],
        open_for_commissions=index % 2 == 0,
        links=[f"https://example.com/{username}"],
        theme=PROFILE_THEMES[index % len(PROFILE_THEMES)],
        password_hash=password_hash,
    )


def decorate_profile(profile: Profile, artworks: list[tuple[Artwork, Path]], randomizer: random.Random) -> None:
    """In: profile and its (artwork, original image file). Sets avatar and banner crops and pins a few works."""
    if not artworks:
        return
    picks = randomizer.sample(artworks, min(PINNED_COUNT, len(artworks)))
    profile.avatar_url = save_profile_image(picks[0][1].read_bytes(), "avatar")
    profile.banner_url = save_profile_image(picks[-1][1].read_bytes(), "banner")
    for order, (artwork, _) in enumerate(picks):
        artwork.pin_order = order


def add_follows(db: Session, profiles: list[Profile], randomizer: random.Random) -> None:
    """In: new profiles. Adds FOLLOWS_PER_PROFILE random follows per profile (never itself)."""
    for profile in profiles:
        others = [p for p in profiles if p.id != profile.id]
        for followee in randomizer.sample(others, min(FOLLOWS_PER_PROFILE, len(others))):
            db.add(Follow(follower_id=profile.id, followee_id=followee.id))


def seed_data(db: Session, images_dir: Path, user_count: int | None = None) -> tuple[int, int]:
    """In: DB session, image folder, profile count. Out: (profiles, artworks) inserted; (0, 0) if already seeded."""
    if db.scalar(select(Artwork.id).limit(1)) is not None:
        return 0, 0
    rows = read_paintings(images_dir)

    if user_count is None:
        user_count = min(DEFAULT_USER_COUNT, len(rows))
    if user_count < 1 or user_count > len(rows):
        raise ValueError(f"User count must be between 1 and {len(rows)}.")

    cities = db.scalars(select(City).order_by(City.id)).all()
    if not cities:
        raise RuntimeError("No cities are present. Run the database migrations first.")

    randomizer = random.Random()
    password_hash = hasher.hash(FAKE_PASSWORD)
    profiles = [create_profile(randomizer, password_hash, i) for i in range(user_count)]
    for profile in profiles:
        profile.home_city_id = randomizer.choice(cities).id
    db.add_all(profiles)
    add_follows(db, profiles, randomizer)
    works_by_profile: dict[uuid.UUID, list[tuple[Artwork, Path]]] = {p.id: [] for p in profiles}

    for index, row in enumerate(rows):
        # Same processing as an upload: 2048 px JPEG + 512 px thumbnail, metadata stripped.
        image_file = images_dir / row["filename"]
        image_path, thumb_path, width, height, blurhash = save_artwork_image(image_file.read_bytes())
        # Random longer side; the other follows the image, so the stated size never stretches it.
        long_cm = randomizer.uniform(20, 100)
        width_cm, height_cm = (long_cm, long_cm * height / width) if width >= height else (long_cm * width / height, long_cm)
        artist = profiles[index % len(profiles)]
        artwork = Artwork(
            artist=artist,
            city_id=artist.home_city_id,  # artists post where they live, so the local feed has clusters
            image_url=image_path,
            thumbnail_url=thumb_path,
            image_width_px=width,
            image_height_px=height,
            blurhash=blurhash,
            description=describe(row, randomizer),
            width_cm=round(width_cm, 1),
            height_cm=round(height_cm, 1),
            price=randomizer.randint(50, 3000),
            status=ArtworkStatus.available,
        )
        db.add(artwork)
        set_artwork_tags(db, artwork)
        works_by_profile[artist.id].append((artwork, image_file))

    for profile in profiles:
        decorate_profile(profile, works_by_profile[profile.id], randomizer)
    db.commit()
    return len(profiles), len(rows)


def main() -> None:
    parser = argparse.ArgumentParser(description="Insert fake profiles and artworks from a folder of scraped paintings.")
    parser.add_argument("--images-dir", type=Path, required=True, help=f"Folder with the images and {METADATA_FILE}.")
    parser.add_argument("--users", type=int, default=None, help=f"Number of profiles (default: up to {DEFAULT_USER_COUNT}).")
    args = parser.parse_args()

    with SessionLocal() as db:
        profile_count, artwork_count = seed_data(db, args.images_dir, args.users)
    if artwork_count == 0:
        print("Database already has artworks, nothing to seed.")
    else:
        print(f"Inserted {profile_count} fake profiles and {artwork_count} artworks.")


if __name__ == "__main__":
    main()
