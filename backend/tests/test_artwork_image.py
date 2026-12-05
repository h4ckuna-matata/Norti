import io

import pytest
from fastapi.testclient import TestClient
from PIL import Image
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.db import Base, get_db
from app.main import app
from app.models import City
from app.services import images

# >------------------------------------------------------------------- Constants
ARTWORK = {"city_id": 1, "width_cm": 30, "height_cm": 40}


@pytest.fixture
def client(tmp_path, monkeypatch):
    monkeypatch.setattr(images, "MEDIA_DIR", tmp_path)
    engine = create_engine(f"sqlite:///{tmp_path / 'test.db'}")
    Base.metadata.create_all(engine)
    Session = sessionmaker(engine)
    with Session() as db:
        db.add(City(name="Kraków", slug="krakow"))
        db.commit()

    def override():
        with Session() as db:
            yield db

    app.dependency_overrides[get_db] = override
    yield TestClient(app)
    app.dependency_overrides.clear()


def sign_up(client, username: str) -> None:
    res = client.post("/auth/sign-up", json={"username": username, "password": "secret123"}).json()
    client.headers["Authorization"] = f"Bearer {res['token']}"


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
    assert (art["image_width_px"], art["image_height_px"]) == (2048, 683)
    full = Image.open(tmp_path / art["image_url"])
    assert full.format == "JPEG" and not full.getexif()
    assert max(Image.open(tmp_path / art["thumbnail_url"]).size) == 512
    assert client.get(f"/artworks/{art['id']}").json()["image_url"] == art["image_url"]

    new = upload(client, art["id"], png_bytes((100, 100))).json()
    assert not (tmp_path / art["image_url"]).exists()
    assert not (tmp_path / art["thumbnail_url"]).exists()

    assert client.delete(f"/artworks/{art['id']}").status_code == 204
    assert not (tmp_path / new["image_url"]).exists()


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
