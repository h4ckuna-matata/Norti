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
from app.models import Artwork, ArtworkStatus, City, Profile
from app.services.hashtags import set_artwork_tags
from app.services.images import save_artwork_image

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


def create_profile(randomizer: random.Random, password_hash: str) -> Profile:
    profile_id = uuid.uuid4()
    return Profile(
        id=profile_id,
        username=f"artist_{profile_id.hex[:20]}",
        display_name=randomizer.choice(PROFILE_NAMES),
        avatar_url=None,
        bio=randomizer.choice(PROFILE_BIOS),
        link=None,
        password_hash=password_hash,
    )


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
    profiles = [create_profile(randomizer, password_hash) for _ in range(user_count)]
    db.add_all(profiles)

    for index, row in enumerate(rows):
        # Same processing as an upload: 2048 px JPEG + 512 px thumbnail, metadata stripped.
        image_path, thumb_path, width, height = save_artwork_image((images_dir / row["filename"]).read_bytes())
        # Random longer side; the other follows the image, so the stated size never stretches it.
        long_cm = randomizer.uniform(20, 100)
        width_cm, height_cm = (long_cm, long_cm * height / width) if width >= height else (long_cm * width / height, long_cm)
        artwork = Artwork(
            artist=profiles[index % len(profiles)],
            city_id=randomizer.choice(cities).id,
            image_url=image_path,
            thumbnail_url=thumb_path,
            image_width_px=width,
            image_height_px=height,
            description=describe(row, randomizer),
            width_cm=round(width_cm, 1),
            height_cm=round(height_cm, 1),
            price=randomizer.randint(50, 3000),
            status=ArtworkStatus.available,
        )
        db.add(artwork)
        set_artwork_tags(db, artwork)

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
