import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.db import Base, get_db
from app.main import app
from app.models import City
from app.services import images


@pytest.fixture
def client(tmp_path, monkeypatch):
    """App on a fresh SQLite file with one city (Kraków, id 1); media files go to tmp_path."""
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


def sign_up(client, username: str) -> dict:
    """Signs up with a fixed password and keeps the new token on the client."""
    res = client.post("/auth/sign-up", json={"username": username, "password": "secret123"}).json()
    client.headers["Authorization"] = f"Bearer {res['token']}"
    return res["profile"]
