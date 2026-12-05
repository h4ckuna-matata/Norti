"""Fills an empty local backend with the sample artists and artworks through the API.

Run from mobile/: uv run --project ../backend python tool/seed_backend.py
"""

import json
import shutil
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen

from PIL import Image

# >------------------------------------------------------------------- Constants
API = "http://localhost:8000"
PASSWORD = "password123"  # every sample artist, local dev only
SAMPLE_DIR = Path(__file__).parent.parent / "assets" / "sample"
MEDIA_DIR = Path(__file__).parent.parent.parent / "backend" / "media" / "sample"
B83 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz#$%*+,-.:;=?@[]^_{|}~"

ARTISTS = {
    "ola.wrona": "Ola Wrona",
    "kubalis": "Kuba Lis",
    "tymek_kruk": "Tymek Kruk",
    "nina.sowa": "Nina Sowa",
}
# (username, file, description, width_cm, height_cm, price, status); created newest-last, listed newest-first.
WORKS = [
    ("nina.sowa", "chleb", "Chleb\n#studium #olej", 30, 40, 120, "available"),
    ("nina.sowa", "martwa", "Martwa natura z dzbanem\nZadanie z pracowni, I rok. #asp #olej", 40, 30, None, "not_for_sale"),
    ("tymek_kruk", "horyzont", "Horyzont\nLinoryt, nakład 12. #linoryt", 40, 25, 260, "available"),
    ("kubalis", "woda", "Studium wody\nJeszcze nie skończone. #wtoku #akwarela", 24, 32, None, "not_for_sale"),
    ("kubalis", "noc", "Noc na Bałutach\n#olej", 50, 35, 600, "sold"),
    ("kubalis", "wieza", "Wieża ciśnień\n#olej #łódź", 30, 70, 650, "available"),
    ("kubalis", "pomarancz", "Pomarańcz #4\nCzwarta próba tego samego koła. #studium #gwasz", 30, 30, 420, "available"),
    ("ola.wrona", "tramwaj", "Tramwaj 8\nStudium koloru. #studium #akwarela", 30, 20, 150, "reserved"),
    ("ola.wrona", "dlonie", "Dłonie\nĆwiczenie na zajęciach z rysunku. #szkic #ołówek", 15, 21, 70, "available"),
    ("ola.wrona", "okno", "Okno na Kazimierzu\nSzkic z tramwaju, tusz na papierze. #szkic #tusz", 21, 30, 180, "available"),
]


def blurhash_1x1(img: Image.Image) -> str:
    """In: image. Out: blurhash with a single (average color) component."""
    r, g, b = img.resize((1, 1), Image.Resampling.BOX).getpixel((0, 0))
    value = (r << 16) + (g << 8) + b
    dc = "".join(B83[(value // 83**i) % 83] for i in (3, 2, 1, 0))
    return "00" + dc


def call(method: str, path: str, body: dict | None = None, token: str | None = None):
    """In: HTTP method, API path, JSON body, optional bearer token. Out: decoded JSON response."""
    data = json.dumps(body).encode() if body is not None else None
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = Request(API + path, data=data, method=method, headers=headers)
    with urlopen(req) as res:
        return json.load(res)


def sign_in(username: str) -> str:
    """In: sample username. Out: session token; signs up first and sets the display name if needed."""
    creds = {"username": username, "password": PASSWORD}
    try:
        return call("POST", "/auth/sign-in", creds)["token"]
    except HTTPError:
        auth = call("POST", "/auth/sign-up", creds)
        call("PATCH", f"/profiles/{auth['profile']['id']}", {"display_name": ARTISTS[username]}, auth["token"])
        return auth["token"]


def main() -> None:
    if call("GET", "/artworks?limit=1"):
        print("Backend already has artworks, nothing to seed.")
        return
    MEDIA_DIR.mkdir(parents=True, exist_ok=True)
    city_id = call("GET", "/cities")[0]["id"]
    tokens = {username: sign_in(username) for username in ARTISTS}
    for username, file, description, wcm, hcm, price, status in WORKS:
        src = SAMPLE_DIR / f"{file}.png"
        shutil.copy(src, MEDIA_DIR / src.name)
        img = Image.open(src).convert("RGB")
        call("POST", "/artworks", {
            "city_id": city_id, "image_url": f"sample/{src.name}",
            "image_width_px": img.width, "image_height_px": img.height, "blurhash": blurhash_1x1(img),
            "description": description, "width_cm": wcm, "height_cm": hcm, "price": price, "status": status,
        }, tokens[username])
    print(f"Seeded {len(WORKS)} artworks.")


if __name__ == "__main__":
    main()
