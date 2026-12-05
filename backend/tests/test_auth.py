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


def test_sign_up_and_sign_in(client):
    res = client.post("/auth/sign-up", json=CREDS)
    assert res.status_code == 201 and "session" in res.cookies
    assert res.json()["display_name"] == "ola" and "password_hash" not in res.json()
    assert client.post("/auth/sign-up", json=CREDS).status_code == 409
    assert client.post("/auth/sign-up", json={"username": "ewa", "password": "short"}).status_code == 422

    client.cookies.clear()
    assert client.post("/auth/sign-in", json={**CREDS, "password": "wrong-pass"}).status_code == 401
    assert client.post("/auth/sign-in", json={**CREDS, "username": "nobody"}).status_code == 401
    res = client.post("/auth/sign-in", json=CREDS)
    assert res.status_code == 200 and "session" in res.cookies


def test_only_own_profile_editable(client):
    other = client.post("/auth/sign-up", json={"username": "ewa", "password": "secret123"}).json()
    client.cookies.clear()
    me = client.post("/auth/sign-up", json=CREDS).json()

    assert client.patch(f"/profiles/{me['id']}", json={"bio": "hi"}).json()["bio"] == "hi"
    assert client.patch(f"/profiles/{other['id']}", json={"bio": "x"}).status_code == 403

    client.cookies.clear()
    assert client.patch(f"/profiles/{me['id']}", json={"bio": "x"}).status_code == 401
    client.cookies.set("session", "bogus")
    assert client.delete(f"/profiles/{me['id']}").status_code == 401
