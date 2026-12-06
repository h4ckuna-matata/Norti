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
    # One event loop for the whole test, so a POST can push to an open socket.
    with TestClient(app) as client:
        yield client
    app.dependency_overrides.clear()


def sign_up(client, username: str) -> tuple[str, dict]:
    res = client.post("/auth/sign-up", json={"username": username, "password": "secret123"}).json()
    return res["profile"]["id"], {"Authorization": f"Bearer {res['token']}"}


def send(client, auth, to, body, **extra):
    return client.post(f"/chats/{to}/messages", json={"body": body, **extra}, headers=auth)


def test_chat_flow(client):
    ola, ola_auth = sign_up(client, "ola")
    ewa, ewa_auth = sign_up(client, "ewa")
    jan, jan_auth = sign_up(client, "jan")
    art = client.post(
        "/artworks", json={"city_id": 1, "width_cm": 30, "height_cm": 40}, headers=ewa_auth
    ).json()

    first = send(client, ola_auth, ewa, "  Is it for sale?  ", artwork_id=art["id"]).json()
    assert first["body"] == "Is it for sale?" and first["artwork"]["id"] == art["id"]
    assert first["created_at"].endswith("Z")
    send(client, ewa_auth, ola, "Yes")
    send(client, jan_auth, ola, "Hi")

    convs = client.get("/chats", headers=ola_auth).json()
    assert [(c["profile"]["username"], c["last_message"]["body"]) for c in convs] == [("jan", "Hi"), ("ewa", "Yes")]

    msgs = client.get(f"/chats/{ola}/messages", headers=ewa_auth).json()
    assert [m["body"] for m in msgs] == ["Yes", "Is it for sale?"]
    older = client.get(f"/chats/{ola}/messages", params={"before_id": msgs[0]["id"]}, headers=ewa_auth)
    assert [m["body"] for m in older.json()] == ["Is it for sale?"]
    assert client.get(f"/chats/{ola}/messages", headers=jan_auth).json()[0]["body"] == "Hi"


def test_send_errors(client):
    ola, ola_auth = sign_up(client, "ola")
    ewa, _ = sign_up(client, "ewa")
    assert send(client, ola_auth, ola, "me").status_code == 400
    assert send(client, ola_auth, ewa, "   ").status_code == 422
    assert send(client, ola_auth, ewa, "x" * 2001).status_code == 422
    assert send(client, ola_auth, ewa, "x", artwork_id=ola).status_code == 404
    assert send(client, ola_auth, "00000000-0000-0000-0000-000000000000", "x").status_code == 404
    assert send(client, {}, ewa, "x").status_code == 401


def test_socket_push(client):
    ola, ola_auth = sign_up(client, "ola")
    ewa, ewa_auth = sign_up(client, "ewa")
    token = ewa_auth["Authorization"].removeprefix("Bearer ")
    with client.websocket_connect(f"/chats/ws?token={token}") as ws:
        sent = send(client, ola_auth, ewa, "Hello").json()
        assert ws.receive_json() == sent


def test_socket_rejects_bad_token(client):
    with pytest.raises(Exception), client.websocket_connect("/chats/ws?token=nope") as ws:
        ws.receive_json()


def test_profile_delete_removes_messages(client):
    ola, ola_auth = sign_up(client, "ola")
    ewa, ewa_auth = sign_up(client, "ewa")
    send(client, ola_auth, ewa, "Hello")
    assert client.delete(f"/profiles/{ola}", headers=ola_auth).status_code == 204
    assert client.get("/chats", headers=ewa_auth).json() == []


def test_buy_request(client):
    ola, ola_auth = sign_up(client, "ola")
    ewa, ewa_auth = sign_up(client, "ewa")
    art = client.post(
        "/artworks", json={"city_id": 1, "width_cm": 30, "height_cm": 40, "price": 500}, headers=ewa_auth
    ).json()

    status_url = f"/chats/buy-requests/{art['id']}"
    assert client.get(status_url, headers=ola_auth).json() == {"sent": False}
    msg = client.post(
        f"/chats/{ewa}/messages", json={"kind": "buy_request", "artwork_id": art["id"]}, headers=ola_auth
    ).json()
    assert client.get(status_url, headers=ola_auth).json() == {"sent": True}
    assert client.get(status_url, headers=ewa_auth).json() == {"sent": False}
    assert client.get(status_url).status_code == 401
    assert msg["kind"] == "buy_request" and msg["body"] == "I would like to buy this artwork."
    assert msg["artwork"]["price"] == 500 and msg["artwork"]["status"] == "available"
    again = send(client, ola_auth, ewa, "Pick up Friday?", kind="buy_request", artwork_id=art["id"])
    assert again.status_code == 409
    jan, jan_auth = sign_up(client, "jan")
    custom = send(client, jan_auth, ewa, "Pick up Friday?", kind="buy_request", artwork_id=art["id"]).json()
    assert custom["body"] == "Pick up Friday?"
    assert send(client, ola_auth, ewa, "Hi").json()["kind"] == "text"


def test_buy_request_errors(client):
    ola, ola_auth = sign_up(client, "ola")
    ewa, ewa_auth = sign_up(client, "ewa")
    art = client.post(
        "/artworks", json={"city_id": 1, "width_cm": 30, "height_cm": 40, "status": "sold"}, headers=ewa_auth
    ).json()
    assert send(client, ola_auth, ewa, "x", kind="buy_request").status_code == 422
    assert client.post(f"/chats/{ewa}/messages", json={}, headers=ola_auth).status_code == 422
    assert send(client, ewa_auth, ola, "x", kind="buy_request", artwork_id=art["id"]).status_code == 400
    assert send(client, ola_auth, ewa, "x", kind="buy_request", artwork_id=art["id"]).status_code == 400


def test_like(client):
    ola, ola_auth = sign_up(client, "ola")
    ewa, ewa_auth = sign_up(client, "ewa")
    art = client.post(
        "/artworks", json={"city_id": 1, "width_cm": 30, "height_cm": 40, "status": "sold"}, headers=ewa_auth
    ).json()

    status_url = f"/chats/buy-requests/{art['id']}?kind=like"
    assert client.get(status_url, headers=ola_auth).json() == {"sent": False}
    msg = client.post(f"/chats/{ewa}/messages", json={"kind": "like", "artwork_id": art["id"]}, headers=ola_auth)
    assert msg.json()["kind"] == "like" and msg.json()["body"] == "I like this artwork."
    assert client.get(status_url, headers=ola_auth).json() == {"sent": True}
    assert client.get(f"/chats/buy-requests/{art['id']}", headers=ola_auth).json() == {"sent": False}
    assert send(client, ola_auth, ewa, "x", kind="like", artwork_id=art["id"]).status_code == 409
    assert send(client, ola_auth, ewa, "x", kind="like").status_code == 422
    assert send(client, ewa_auth, ola, "x", kind="like", artwork_id=art["id"]).status_code == 400
