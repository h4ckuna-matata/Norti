import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.db import Base, get_db
from app.main import app
from app.models import City


@pytest.fixture
def client(tmp_path):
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


def test_artwork_flow(client):
    res = client.post("/auth/sign-up", json={"username": "ola", "password": "secret123"}).json()
    profile = res["profile"]
    client.headers["Authorization"] = f"Bearer {res['token']}"
    assert client.get("/profiles/by-username/ola").json()["id"] == profile["id"]

    body = {
        "city_id": 1, "image_url": "a.jpg",
        "description": "Studium #Akt #węgiel", "width_cm": 50, "height_cm": 70,
    }
    art = client.post("/artworks", json=body).json()
    assert art["tags"] == ["akt", "węgiel"] and art["status"] == "available"
    assert art["artist"] == {k: profile[k] for k in ("id", "username", "display_name", "avatar_url")}

    listed = client.get("/artworks", params={"tag": "WĘGIEL", "city": "krakow"}).json()
    assert [a["artist"]["username"] for a in listed] == ["ola"]
    assert client.get("/artworks", params={"tag": "olej"}).json() == []
    assert [t["name"] for t in client.get("/tags", params={"prefix": "w"}).json()] == ["węgiel"]

    art = client.patch(f"/artworks/{art['id']}", json={"description": "#olej", "price": 300}).json()
    assert art["tags"] == ["olej"] and art["price"] == 300
    assert client.patch(f"/artworks/{art['id']}", json={"image_url": None}).status_code == 422

    token = client.headers.pop("Authorization")
    assert client.post("/artworks", json=body).status_code == 401
    other = client.post("/auth/sign-up", json={"username": "ewa", "password": "secret123"}).json()
    client.headers["Authorization"] = f"Bearer {other['token']}"
    assert client.patch(f"/artworks/{art['id']}", json={"price": 1}).status_code == 403
    assert client.delete(f"/artworks/{art['id']}").status_code == 403

    client.headers["Authorization"] = token
    assert client.delete(f"/profiles/{profile['id']}").status_code == 204
    assert client.get(f"/artworks/{art['id']}").status_code == 404
