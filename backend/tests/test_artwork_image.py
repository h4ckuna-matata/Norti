import io

from PIL import Image, ImageCms

from app.services import images
from tests.conftest import sign_up

# >------------------------------------------------------------------- Constants
ARTWORK = {"city_id": 1, "width_cm": 30, "height_cm": 40}


def png_bytes(size=(3000, 1000)) -> bytes:
    buf = io.BytesIO()
    img = Image.new("RGBA", size, (255, 0, 0, 128))
    exif = Image.Exif()
    exif[0x010F] = "SecretCam"  # Make
    img.save(buf, "PNG", exif=exif)
    return buf.getvalue()


def upload(client, art_id, data: bytes, filename="a.png"):
    return client.post(f"/artworks/{art_id}/image", files={"file": (filename, data, "image/png")})


def test_upload_replace_and_delete(client, tmp_path):
    sign_up(client, "ola")
    art = client.post("/artworks", json=ARTWORK).json()
    assert art["image_url"] is None

    res = upload(client, art["id"], png_bytes(), filename="../../app.db")
    assert res.status_code == 200
    art = res.json()
    assert art["image_url"].startswith("artworks/") and art["image_url"].endswith(".jpg")
    assert (art["image_width_px"], art["image_height_px"]) == (3000, 1000)
    full = Image.open(tmp_path / art["image_url"])
    assert full.format == "JPEG" and not full.getexif()
    assert max(Image.open(tmp_path / art["thumbnail_url"]).size) == 1024
    assert len(art["blurhash"]) == 28  # 4 + 2 * 4x3 components
    assert client.get(f"/artworks/{art['id']}").json()["image_url"] == art["image_url"]

    new = upload(client, art["id"], png_bytes((100, 100))).json()
    assert not (tmp_path / art["image_url"]).exists()
    assert not (tmp_path / art["thumbnail_url"]).exists()

    assert client.delete(f"/artworks/{art['id']}").status_code == 204
    assert not (tmp_path / new["image_url"]).exists()


def jpeg_with_icc(icc: bytes) -> bytes:
    buf = io.BytesIO()
    Image.new("RGB", (40, 40), (200, 30, 60)).save(buf, "JPEG", quality=100, icc_profile=icc)
    return buf.getvalue()


def test_upload_color_profiles(client, tmp_path):
    sign_up(client, "ola")
    art_id = client.post("/artworks", json=ARTWORK).json()["id"]
    srgb = ImageCms.ImageCmsProfile(ImageCms.createProfile("sRGB")).tobytes()

    for icc in (srgb, b"not a profile"):
        art = upload(client, art_id, jpeg_with_icc(icc), filename="a.jpg").json()
        full = Image.open(tmp_path / art["image_url"])
        assert "icc_profile" not in full.info
        r, g, b = full.getpixel((20, 20))
        assert abs(r - 200) < 6 and abs(g - 30) < 6 and abs(b - 60) < 6


def test_upload_rejects_bad_input(client, monkeypatch):
    sign_up(client, "ola")
    art_id = client.post("/artworks", json=ARTWORK).json()["id"]

    assert upload(client, art_id, b"<svg onload=alert(1)>").status_code == 400
    assert upload(client, art_id, png_bytes()[:200]).status_code == 400
    monkeypatch.setattr(images, "MAX_PIXELS", 100)
    assert upload(client, art_id, png_bytes((20, 20))).status_code == 400
    monkeypatch.setattr(images, "MAX_PIXELS", 40_000_000)

    monkeypatch.setattr("app.api.artworks.MAX_UPLOAD_BYTES", 10)
    assert upload(client, art_id, png_bytes()).status_code == 413

    sign_up(client, "ewa")
    assert upload(client, art_id, png_bytes()).status_code == 403
    client.headers.pop("Authorization")
    assert upload(client, art_id, png_bytes()).status_code == 401


def test_blurhash_follows_orientation():
    # The first char encodes the component counts: (x - 1) + (y - 1) * 9.
    assert images.blurhash_of(Image.new("RGB", (300, 100), "red"))[0] == "L"  # 4x3
    assert images.blurhash_of(Image.new("RGB", (100, 300), "red"))[0] == "T"  # 3x4
