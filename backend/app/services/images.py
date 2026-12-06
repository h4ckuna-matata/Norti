import io
import uuid

import blurhash
from PIL import Image, ImageCms, ImageOps

from app.core.config import MEDIA_DIR

# >------------------------------------------------------------------- Constants
ALLOWED_FORMATS = ["JPEG", "PNG", "WEBP"]
MAX_UPLOAD_BYTES = 15 * 1024 * 1024
MAX_PIXELS = 40_000_000
FULL_SIZE_PX = 3072
THUMB_SIZE_PX = 1024
AVATAR_SIZE_PX = 512
BANNER_SIZE_PX = 1600
JPEG_QUALITY = 90
SRGB = ImageCms.createProfile("sRGB")
BLURHASH_SAMPLE_PX = 64
ARTWORKS_SUBDIR = "artworks"
PROFILES_SUBDIR = "profiles"


class InvalidImage(ValueError):
    pass


def open_clean_image(data: bytes) -> Image.Image:
    try:
        img = Image.open(io.BytesIO(data), formats=ALLOWED_FORMATS)
        if img.width * img.height > MAX_PIXELS:
            raise InvalidImage("Image has too many pixels")
        img.load()
    except (OSError, Image.DecompressionBombError) as e:
        raise InvalidImage("Not a valid JPEG, PNG or WebP image") from e
    icc = img.info.get("icc_profile")
    img = to_srgb(ImageOps.exif_transpose(img), icc).convert("RGBA")
    # Fresh RGB canvas: only pixels survive, so no EXIF/GPS or extra payload is kept.
    clean = Image.new("RGB", img.size, "white")
    clean.paste(img, mask=img.getchannel("A"))
    return clean


def to_srgb(img: Image.Image, icc: bytes | None) -> Image.Image:
    # Phones save Display P3; dropping the profile without converting makes colors dull.
    if not icc:
        return img
    mode = "RGBA" if "A" in img.getbands() else "RGB"
    try:
        source = ImageCms.ImageCmsProfile(io.BytesIO(icc))
        return ImageCms.profileToProfile(img.convert(mode), source, SRGB, outputMode=mode)
    except (ImageCms.PyCMSError, OSError):
        return img


def save_jpeg(img: Image.Image, max_px: int, rel_path: str) -> tuple[int, int]:
    copy = img.copy()
    copy.thumbnail((max_px, max_px))
    # subsampling=0 (4:4:4) keeps thin colored lines sharp.
    copy.save(MEDIA_DIR / rel_path, "JPEG", quality=JPEG_QUALITY, subsampling=0)
    return copy.size


def blurhash_of(img: Image.Image) -> str:
    """4x3 components for landscape, 3x4 for portrait; a small copy encodes just as well, much faster."""
    small = img.convert("RGB")
    small.thumbnail((BLURHASH_SAMPLE_PX, BLURHASH_SAMPLE_PX))
    x, y = (4, 3) if small.width >= small.height else (3, 4)
    return blurhash.encode(small, x_components=x, y_components=y)


def save_artwork_image(data: bytes) -> tuple[str, str, int, int, str]:
    img = open_clean_image(data)
    (MEDIA_DIR / ARTWORKS_SUBDIR).mkdir(parents=True, exist_ok=True)
    name = uuid.uuid4().hex
    image_path = f"{ARTWORKS_SUBDIR}/{name}.jpg"
    thumb_path = f"{ARTWORKS_SUBDIR}/{name}_thumb.jpg"
    width, height = save_jpeg(img, FULL_SIZE_PX, image_path)
    save_jpeg(img, THUMB_SIZE_PX, thumb_path)
    return image_path, thumb_path, width, height, blurhash_of(img)


def save_profile_image(data: bytes, kind: str) -> str:
    """kind "avatar": square crop; "banner": longer side capped. Returns the media path."""
    img = open_clean_image(data)
    if kind == "avatar":
        img = ImageOps.fit(img, (AVATAR_SIZE_PX, AVATAR_SIZE_PX))
    (MEDIA_DIR / PROFILES_SUBDIR).mkdir(parents=True, exist_ok=True)
    rel_path = f"{PROFILES_SUBDIR}/{kind}_{uuid.uuid4().hex}.jpg"
    save_jpeg(img, BANNER_SIZE_PX, rel_path)
    return rel_path


def read_media_file(rel_path: str) -> bytes:
    return (MEDIA_DIR / rel_path).read_bytes()


def delete_media_files(*rel_paths: str | None) -> None:
    for rel_path in rel_paths:
        # Only files this module created; other paths are left alone.
        if rel_path and rel_path.startswith((f"{ARTWORKS_SUBDIR}/", f"{PROFILES_SUBDIR}/")):
            (MEDIA_DIR / rel_path).unlink(missing_ok=True)
