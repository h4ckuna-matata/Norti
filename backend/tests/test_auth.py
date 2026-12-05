from tests.conftest import sign_up

# >------------------------------------------------------------------- Constants
CREDS = {"username": "ola", "password": "secret123"}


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
    other = sign_up(client, "ewa")
    me = sign_up(client, "ola")

    assert client.patch(f"/profiles/{me['id']}", json={"bio": "hi"}).json()["bio"] == "hi"
    assert client.patch(f"/profiles/{other['id']}", json={"bio": "x"}).status_code == 403

    del client.headers["Authorization"]
    assert client.patch(f"/profiles/{me['id']}", json={"bio": "x"}).status_code == 401
    client.headers["Authorization"] = "Bearer bogus"
    assert client.delete(f"/profiles/{me['id']}").status_code == 401


def test_sign_out(client):
    me = sign_up(client, "ola")
    assert client.post("/auth/sign-out").status_code == 204
    assert client.patch(f"/profiles/{me['id']}", json={"bio": "x"}).status_code == 401
    assert client.post("/auth/sign-out").status_code == 204


def test_me(client):
    me = sign_up(client, "ola")
    assert client.get("/auth/me").json()["id"] == me["id"]
    del client.headers["Authorization"]
    assert client.get("/auth/me").status_code == 401
