from PIL import Image

from tests.conftest import sign_up
from tests.test_artwork_image import ARTWORK, png_bytes, upload


def upload_profile_image(client, profile_id, kind, data):
    return client.post(f"/profiles/{profile_id}/{kind}", files={"file": ("a.png", data, "image/png")})


def test_new_profile_has_default_theme(client):
    me = sign_up(client, "ola")
    assert me["theme"]["font"] == "bricolage"
    assert me["theme"]["sections"] == ["bio", "pinned", "gallery", "for_sale", "links"]
    assert me["links"] == [] and me["open_for_commissions"] is False


def test_update_texts_and_theme(client):
    me = sign_up(client, "ola")
    body = {
        "headline": "Ink & rust",
        "affiliation": "ASP Kraków · II rok",
        "open_for_commissions": True,
        "links": ["https://ola.art"],
        "theme": {"font": "caveat", "bg_color": "#101820", "gallery_layout": "masonry", "sections": ["gallery", "bio"]},
    }
    res = client.patch(f"/profiles/{me['id']}", json=body)
    assert res.status_code == 200
    theme = client.get(f"/profiles/{me['id']}").json()["theme"]
    assert theme["font"] == "caveat" and theme["bg_color"] == "#101820"
    assert theme["text_color"] == "#121212"  # omitted fields fall back to defaults
    assert theme["sections"] == ["gallery", "bio"]


def test_update_rejects_bad_values(client):
    me = sign_up(client, "ola")
    url = f"/profiles/{me['id']}"
    assert client.patch(url, json={"theme": {"font": "comic_sans"}}).status_code == 422
    assert client.patch(url, json={"theme": {"bg_color": "red"}}).status_code == 422
    assert client.patch(url, json={"theme": {"gallery_columns": 7}}).status_code == 422
    assert client.patch(url, json={"theme": {"sections": ["bio", "bio"]}}).status_code == 422
    assert client.patch(url, json={"links": ["javascript:alert(1)"]}).status_code == 422
    assert client.patch(url, json={"links": ["https://a.pl"] * 4}).status_code == 422
    assert client.patch(url, json={"avatar_url": "../../etc/passwd"}).json()["avatar_url"] is None


def test_avatar_and_banner_upload_replace_delete(client, tmp_path):
    me = sign_up(client, "ola")
    avatar = upload_profile_image(client, me["id"], "avatar", png_bytes()).json()["avatar_url"]
    assert avatar.startswith("profiles/") and Image.open(tmp_path / avatar).size == (512, 512)
    banner = upload_profile_image(client, me["id"], "banner", png_bytes()).json()["banner_url"]
    assert max(Image.open(tmp_path / banner).size) == 1600

    new_banner = upload_profile_image(client, me["id"], "banner", png_bytes((100, 50))).json()["banner_url"]
    assert not (tmp_path / banner).exists() and (tmp_path / new_banner).exists()
    assert client.delete(f"/profiles/{me['id']}/avatar").json()["avatar_url"] is None
    assert not (tmp_path / avatar).exists()
    assert upload_profile_image(client, me["id"], "avatar", b"nope").status_code == 400


def test_banner_from_artwork_is_a_copy(client, tmp_path):
    me = sign_up(client, "ola")
    art = upload(client, client.post("/artworks", json=ARTWORK).json()["id"], png_bytes()).json()
    banner = client.post(f"/profiles/{me['id']}/banner/from-artwork/{art['id']}").json()["banner_url"]
    assert banner.startswith("profiles/")
    client.delete(f"/artworks/{art['id']}")
    assert (tmp_path / banner).exists()


def test_pinned_artworks(client):
    me = sign_up(client, "ola")
    ids = [client.post("/artworks", json=ARTWORK).json()["id"] for _ in range(3)]
    pinned = client.put(f"/profiles/{me['id']}/pinned", json={"artwork_ids": [ids[2], ids[0]]}).json()
    assert [a["id"] for a in pinned] == [ids[2], ids[0]]
    assert [a["pin_order"] for a in pinned] == [0, 1]

    pinned = client.put(f"/profiles/{me['id']}/pinned", json={"artwork_ids": [ids[1]]}).json()
    assert [a["id"] for a in pinned] == [ids[1]]
    assert client.get(f"/artworks/{ids[2]}").json()["pin_order"] is None


def test_cannot_touch_someone_else(client):
    ola = sign_up(client, "ola")
    ola_art = client.post("/artworks", json=ARTWORK).json()["id"]
    bob = sign_up(client, "bob")
    assert client.patch(f"/profiles/{ola['id']}", json={"headline": "x"}).status_code == 403
    assert upload_profile_image(client, ola["id"], "avatar", png_bytes()).status_code == 403
    assert client.put(f"/profiles/{bob['id']}/pinned", json={"artwork_ids": [ola_art]}).status_code == 403
    assert client.post(f"/profiles/{bob['id']}/banner/from-artwork/{ola_art}").status_code == 403


def search(client, q):
    return [p["username"] for p in client.get("/profiles/search", params={"q": q}).json()]


def test_search_profiles_by_handle_and_name(client):
    sign_up(client, "joanna")
    sign_up(client, "anna_k")
    me = sign_up(client, "Zofia")
    client.patch(f"/profiles/{me['id']}", json={"display_name": "Zosia Annowska"})
    assert search(client, "ANN") == ["anna_k", "joanna", "Zofia"]  # handle-prefix hits first
    assert search(client, "@zof") == ["Zofia"]
    assert search(client, "a_k") == ["anna_k"]  # "_" is literal, not a wildcard
    assert search(client, "%") == []
    assert search(client, "@") == []
    client.patch(f"/profiles/{me['id']}", json={"display_name": "Łucja Żak"})
    assert search(client, "łucja ż") == ["Zofia"]  # non-ASCII letters fold too
    assert client.get("/profiles/search", params={"q": ""}).status_code == 422
