import uuid
from datetime import datetime
from types import SimpleNamespace

from app.core.db import get_db
from app.main import app
from app.models import City
from app.services.feed import distance_km, fresh_followed_artists, interleave, local_artists
from tests.conftest import sign_up
from tests.test_artwork_image import ARTWORK, png_bytes, upload

KRAKOW = City(id=1, lat=50.06, lng=19.94)
KATOWICE = City(id=2, lat=50.26, lng=19.02)
GDANSK = City(id=3, lat=54.35, lng=18.65)


def work(artist, city_id=1, day=1):
    return SimpleNamespace(artist_id=artist, city_id=city_id, created_at=datetime(2026, 12, day))


def test_distance_km():
    assert distance_km(KRAKOW, KRAKOW) == 0
    assert 60 < distance_km(KRAKOW, KATOWICE) < 80
    assert distance_km(KRAKOW, City(id=9)) == float("inf")


def test_local_artists_nearest_city_first_then_newest():
    distances = {c.id: distance_km(KRAKOW, c) for c in (KRAKOW, KATOWICE, GDANSK)}
    works = [work("gda", 3, 9), work("kat", 2, 8), work("old_krk", 1, 2), work("krk", 1, 5)]
    works.sort(key=lambda w: w.created_at, reverse=True)
    assert local_artists(works, distances) == ["krk", "old_krk", "kat", "gda"]
    assert local_artists(works, {}) == ["gda", "kat", "krk", "old_krk"]  # no location: newest first


def test_fresh_followed_skips_stale_and_unfollowed():
    works = [work("a", day=10), work("b", day=9), work("c", day=1)]
    assert fresh_followed_artists(works, {"a", "c"}, datetime(2026, 12, 5)) == ["a"]


def test_interleave_every_third_no_repeats():
    assert interleave(["l1", "l2", "f1", "l3", "l4", "l5"], ["f1", "f2"], 3) == ["l1", "l2", "f1", "l3", "l4", "f2", "l5"]
    assert interleave(["l1"], ["f1", "f2"], 3) == ["l1", "f1", "f2"]  # local ran out
    assert interleave([], [], 3) == []


def add_city(slug: str, lat: float, lng: float) -> int:
    db = next(app.dependency_overrides[get_db]())
    city = City(name=slug, slug=slug, lat=lat, lng=lng)
    db.add(city)
    db.commit()
    return city.id


def post_work(client, city_id=1) -> None:
    art = client.post("/artworks", json={**ARTWORK, "city_id": city_id}).json()
    upload(client, art["id"], png_bytes((10, 10)))


def usernames(res) -> list[str]:
    return list(dict.fromkeys(a["artist"]["username"] for a in res.json()))


def test_feed_city_follows_and_paging(client):
    gdansk = add_city("gdansk", 54.35, 18.65)
    for name in ("far", "near1", "near2", "near3", "star"):
        sign_up(client, name)
        post_work(client, gdansk if name in ("far", "star") else 1)
    star_id = client.get("/profiles/by-username/star").json()["id"]

    assert usernames(client.get("/feed", params={"city": "gdansk"}))[:2] == ["star", "far"]
    assert client.get("/feed", params={"city": "nowhere"}).status_code == 404

    me = sign_up(client, "viewer")
    client.patch(f"/profiles/{me['id']}", json={"home_city_id": 1})
    assert usernames(client.get("/feed")) == ["near3", "near2", "near1", "star", "far"]

    assert client.put(f"/profiles/{star_id}/follow").status_code == 204
    assert usernames(client.get("/feed")) == ["near3", "near2", "star", "near1", "far"]
    assert usernames(client.get("/feed", params={"limit": 2, "offset": 2})) == ["star", "near1"]


def test_follow_unfollow(client):
    ola = sign_up(client, "ola")
    me = sign_up(client, "ewa")
    url = f"/profiles/{ola['id']}/follow"
    assert client.put(url).status_code == 204
    assert client.put(url).status_code == 204  # idempotent
    profile = client.get(f"/profiles/{ola['id']}").json()
    assert profile["is_followed"] is True and profile["followers_count"] == 1
    assert client.delete(url).status_code == 204
    profile = client.get("/profiles/by-username/ola").json()
    assert profile["is_followed"] is False and profile["followers_count"] == 0
    assert client.put(f"/profiles/{me['id']}/follow").status_code == 400
    assert client.put(f"/profiles/{uuid.uuid4()}/follow").status_code == 404
    client.headers.pop("Authorization")
    assert client.put(url).status_code == 401
