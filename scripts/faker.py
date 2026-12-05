import argparse
import hashlib
import random
import shutil
import sys
import uuid
from dataclasses import dataclass
from pathlib import Path

from PIL import Image
from sqlalchemy import select
from sqlalchemy.orm import Session

BACKEND_DIR = Path(__file__).resolve().parents[1] / "backend"
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.core.auth import hasher
from app.core.config import MEDIA_DIR
from app.core.db import SessionLocal
from app.models import Artwork, ArtworkStatus, City, Profile
from app.services.hashtags import set_artwork_tags

# >------------------------------------------------------------------- Constants
DEFAULT_USER_COUNT = 5
FAKE_PASSWORD = "password123"  # every fake profile, local dev only
SUPPORTED_IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
IMAGE_FORMAT_EXTENSIONS = {"JPEG": ".jpg", "PNG": ".png", "WEBP": ".webp"}
PROFILE_NAMES = ("Alex Morgan", "Taylor Kim", "Jordan Lee", "Casey Patel", "Riley Chen")
PROFILE_BIOS = (
    "Painter exploring color, texture, and everyday moments.",
    "I make small studies inspired by places and people.",
    "Working with bold shapes and quiet colors.",
    "Artist experimenting with traditional and digital techniques.",
    "Collecting ideas from walks, books, and conversations.",
)
ARTWORK_DESCRIPTIONS = (
    "A study in color and light",
    "Shapes and textures from an imagined landscape",
    "A quiet moment captured in paint",
    "An experiment with layered forms",
    "A small study inspired by daily life",
)
ARTWORK_TAGS = ("abstract", "portrait", "landscape", "study", "color", "light")


@dataclass(frozen=True)
class Photo:
    source: Path
    filename: str
    width: int
    height: int

    @property
    def image_url(self) -> str:
        return f"/media/faker/{self.filename}"


def read_photos(images_dir: Path) -> list[Photo]:
    if not images_dir.is_dir():
        raise FileNotFoundError(f"Image folder does not exist: {images_dir}")

    photos = []
    for source in sorted(images_dir.iterdir()):
        if not source.is_file() or source.suffix.lower() not in SUPPORTED_IMAGE_EXTENSIONS:
            continue

        with Image.open(source) as image:
            width, height = image.size
            image_format = image.format
            image.verify()

        extension = IMAGE_FORMAT_EXTENSIONS.get(image_format)
        if extension is None:
            raise ValueError(f"Unsupported image format in {source}: {image_format}")

        hasher = hashlib.sha256()
        with source.open("rb") as file:
            for chunk in iter(lambda: file.read(1024 * 1024), b""):
                hasher.update(chunk)
        digest = hasher.hexdigest()
        photos.append(Photo(source, f"{digest}{extension}", width, height))

    if not photos:
        raise ValueError(f"No supported images found in {images_dir} (use JPG, PNG, or WebP).")
    return photos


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


def seed_data(
    db: Session,
    images_dir: Path,
    user_count: int | None = None,
    media_dir: Path = MEDIA_DIR,
) -> tuple[int, int]:
    photos = read_photos(images_dir)
    existing_urls = set(db.scalars(select(Artwork.image_url)).all())
    new_photos = []
    for photo in photos:
        if photo.image_url not in existing_urls:
            existing_urls.add(photo.image_url)
            new_photos.append(photo)

    if not new_photos:
        return 0, 0

    if user_count is None:
        user_count = min(DEFAULT_USER_COUNT, len(new_photos))
    if user_count < 1 or user_count > len(new_photos):
        raise ValueError(f"User count must be between 1 and {len(new_photos)}.")

    cities = db.scalars(select(City).order_by(City.id)).all()
    if not cities:
        raise RuntimeError("No cities are present. Run the database migrations first.")

    randomizer = random.Random()
    password_hash = hasher.hash(FAKE_PASSWORD)
    profiles = [create_profile(randomizer, password_hash) for _ in range(user_count)]
    db.add_all(profiles)

    photo_dir = media_dir / "faker"
    photo_dir.mkdir(parents=True, exist_ok=True)
    for index, photo in enumerate(new_photos):
        destination = photo_dir / photo.filename
        if photo.source.resolve() != destination.resolve():
            shutil.copy2(photo.source, destination)

        artwork = Artwork(
            artist=profiles[index % len(profiles)],
            city_id=randomizer.choice(cities).id,
            image_url=photo.image_url,
            image_width_px=photo.width,
            image_height_px=photo.height,
            description=(
                f"{randomizer.choice(ARTWORK_DESCRIPTIONS)} "
                f"#{randomizer.choice(ARTWORK_TAGS)} #{randomizer.choice(ARTWORK_TAGS)}"
            ),
            width_cm=round(randomizer.uniform(10, 200), 1),
            height_cm=round(randomizer.uniform(10, 200), 1),
            price=randomizer.randint(50, 3000),
            status=ArtworkStatus.available,
        )
        db.add(artwork)
        set_artwork_tags(db, artwork)

    db.commit()
    return len(profiles), len(new_photos)


def main() -> None:
    parser = argparse.ArgumentParser(description="Insert fake profiles and artworks using a folder of images.")
    parser.add_argument("--images-dir", type=Path, required=True, help="Folder containing JPG, PNG, or WebP images.")
    parser.add_argument("--users", type=int, default=None, help=f"Number of profiles (default: up to {DEFAULT_USER_COUNT}).")
    args = parser.parse_args()

    with SessionLocal() as db:
        profile_count, artwork_count = seed_data(db, args.images_dir, args.users)
    print(f"Inserted {profile_count} fake profiles and {artwork_count} artworks.")


if __name__ == "__main__":
    main()