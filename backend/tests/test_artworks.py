from tests.conftest import sign_up
from tests.test_artwork_image import png_bytes, upload


def test_artwork_flow(client):
    profile = sign_up(client, "ola")
    assert client.get("/profiles/by-username/ola").json()["id"] == profile["id"]

    body = {
        "city_id": 1,
        "description": "Studium #Akt #węgiel", "width_cm": 50, "height_cm": 70,
    }
    art = client.post("/artworks", json=body).json()
    assert art["tags"] == ["akt", "węgiel"] and art["status"] == "available"
    assert art["artist"] == {k: profile[k] for k in ("id", "username", "display_name", "avatar_url")}
    assert client.get("/artworks").json() == []  # hidden until it has an image
    upload(client, art["id"], png_bytes((10, 10)))

    listed = client.get("/artworks", params={"tag": "WĘGIEL", "city": "krakow"}).json()
    assert [a["artist"]["username"] for a in listed] == ["ola"]
    assert client.get("/artworks", params={"tag": "olej"}).json() == []
    assert [t["name"] for t in client.get("/tags", params={"prefix": "w"}).json()] == ["węgiel"]

    art = client.patch(f"/artworks/{art['id']}", json={"description": "#olej", "price": 300}).json()
    assert art["tags"] == ["olej"] and art["price"] == 300
    assert client.patch(f"/artworks/{art['id']}", json={"description": None}).status_code == 422

    token = client.headers.pop("Authorization")
    assert client.post("/artworks", json=body).status_code == 401
    sign_up(client, "ewa")
    assert client.patch(f"/artworks/{art['id']}", json={"price": 1}).status_code == 403
    assert client.delete(f"/artworks/{art['id']}").status_code == 403

    client.headers["Authorization"] = token
    assert client.delete(f"/profiles/{profile['id']}").status_code == 204
    assert client.get(f"/artworks/{art['id']}").status_code == 404
