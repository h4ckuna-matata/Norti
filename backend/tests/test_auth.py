import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.db import Base, get_db
from app.main import app

# >------------------------------------------------------------------- Constants
CREDS = {"username": "ola", "password": "secret123"}


@pytest.fixture
def client(tmp_path):
    engine = create_engine(f"sqlite:///{tmp_path / 'test.db'}")
    Base.metadata.create_all(engine)
    Session = sessionmaker(engine)

    def override():
        with Session() as db:
            yield db

    app.dependency_overrides[get_db] = override
    yield TestClient(app)
    app.dependency_overrides.clear()


def sign_up(client, creds) -> dict:
    res = client.post("/auth/sign-up", json=creds).json()
    client.headers["Authorization"] = f"Bearer {res['token']}"
    return res["profile"]


def test_sign_up_and_sign_in(client):
    res = client.post("/auth/sign-up", json=CREDS)
    assert res.status_code == 201 and res.json()["token"]
    profile = res.json()["profile"]
    assert profile["display_name"] == "ola" and "password_hash" not in profile
    assert client.post("/auth/sign-up", json=CREDS).status_code == 409
    assert client.post("/auth/sign-up", json={"username": "ewa", "password": "short"}).status_code == 422

    assert client.post("/auth/sign-in", json={**CREDS, "password": "wrong-pass"}).status_code == 401
    assert client.post("/auth/sign-in", json={**CREDS, "username": "nobody"}).status_code == 401
    res = client.post("/auth/sign-in", json=CREDS)
    assert res.status_code == 200 and res.json()["profile"]["id"] == profile["id"]


def test_only_own_profile_editable(client):
    other = sign_up(client, {"username": "ewa", "password": "secret123"})
    me = sign_up(client, CREDS)

    assert client.patch(f"/profiles/{me['id']}", json={"bio": "hi"}).json()["bio"] == "hi"
    assert client.patch(f"/profiles/{other['id']}", json={"bio": "x"}).status_code == 403

    del client.headers["Authorization"]
    assert client.patch(f"/profiles/{me['id']}", json={"bio": "x"}).status_code == 401
    client.headers["Authorization"] = "Bearer bogus"
    assert client.delete(f"/profiles/{me['id']}").status_code == 401


def test_sign_out(client):
    me = sign_up(client, CREDS)
    assert client.post("/auth/sign-out").status_code == 204
    assert client.patch(f"/profiles/{me['id']}", json={"bio": "x"}).status_code == 401
    assert client.post("/auth/sign-out").status_code == 204
