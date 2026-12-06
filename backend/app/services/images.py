import io
import uuid

from PIL import Image, ImageCms, ImageOps

from app.core.config import MEDIA_DIR

# >------------------------------------------------------------------- Constants
ALLOWED_FORMATS = ["JPEG", "PNG", "WEBP"]
MAX_UPLOAD_BYTES = 15 * 1024 * 1024
MAX_PIXELS = 40_000_000
FULL_SIZE_PX = 3072
THUMB_SIZE_PX = 1024
JPEG_QUALITY = 90
SRGB = ImageCms.createProfile("sRGB")
ARTWORKS_SUBDIR = "artworks"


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


def save_artwork_image(data: bytes) -> tuple[str, str, int, int]:
    img = open_clean_image(data)
    (MEDIA_DIR / ARTWORKS_SUBDIR).mkdir(parents=True, exist_ok=True)
    name = uuid.uuid4().hex
    image_path = f"{ARTWORKS_SUBDIR}/{name}.jpg"
    thumb_path = f"{ARTWORKS_SUBDIR}/{name}_thumb.jpg"
    width, height = save_jpeg(img, FULL_SIZE_PX, image_path)
    save_jpeg(img, THUMB_SIZE_PX, thumb_path)
    return image_path, thumb_path, width, height


def delete_artwork_files(*rel_paths: str | None) -> None:
    for rel_path in rel_paths:
        # Only files this module created; seeded paths (e.g. faker) are left alone.
        if rel_path and rel_path.startswith(f"{ARTWORKS_SUBDIR}/"):
            (MEDIA_DIR / rel_path).unlink(missing_ok=True)
