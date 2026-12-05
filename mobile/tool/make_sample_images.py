"""Draws sample artworks for SAMPLE_DATA mode and prints their 1x1 blurhash.

Run from mobile/: uv run --project ../backend python tool/make_sample_images.py
"""

from pathlib import Path

from PIL import Image, ImageDraw

# >------------------------------------------------------------------- Constants
OUT_DIR = Path(__file__).parent.parent / "assets" / "sample"
LONG_SIDE = 1200
B83 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz#$%*+,-.:;=?@[]^_{|}~"

# name: (width_cm, height_cm, paper, shapes); shape = (left%, top%, width%, height%, color, kind)
WORKS = {
    "okno": (21, 30, "#FBFAF6", [
        (15, 15, 70, 0.6, "#1B1B1B", "r"), (15, 85, 70, 0.6, "#1B1B1B", "r"),
        (15, 15, 0.9, 70, "#1B1B1B", "r"), (84.1, 15, 0.9, 70, "#1B1B1B", "r"),
        (49.6, 15, 0.5, 70, "#1B1B1B", "r"), (15, 50, 70, 0.4, "#1B1B1B", "r"),
        (31, 60, 9, 6.3, "#1B1B1B", "o"), (32.5, 66, 6, 19, "#1B1B1B", "r")]),
    "dlonie": (15, 21, "#F2E9D8", [
        (18, 28, 38, 40, "#B8B0A0", "o"), (44, 40, 38, 34, "#8A8478", "o"),
        (30, 20, 1, 30, "#8A8478", "r"), (60, 30, 1, 25, "#8A8478", "r")]),
    "tramwaj": (30, 20, "#E9EEF0", [
        (0, 0, 100, 45, "#A9B8C6", "r"), (12, 42, 76, 28, "#C9473A", "r"),
        (17, 48, 13, 10, "#F2E9D8", "r"), (34, 48, 13, 10, "#F2E9D8", "r"),
        (51, 48, 13, 10, "#F2E9D8", "r"), (68, 48, 13, 10, "#F2E9D8", "r"),
        (0, 70, 100, 30, "#5E6E56", "r")]),
    "pomarancz": (30, 30, "#1F2A44", [
        (28, 14, 44, 44, "#E8622C", "o"), (0, 73, 100, 27, "#D9CDB4", "r"), (20, 73, 4, 27, "#1F2A44", "r")]),
    "wieza": (30, 70, "#2E3D63", [
        (0, 0, 100, 62, "#121A30", "r"), (34, 18, 32, 60, "#B9452F", "r"),
        (28, 14, 44, 8, "#7A2B1D", "o"), (44, 30, 12, 6, "#E6C784", "r"),
        (0, 78, 100, 22, "#1F2A44", "r"), (72, 6, 14, 6, "#F2E9D8", "o")]),
    "noc": (50, 35, "#121A30", [
        (8, 30, 30, 70, "#2E3D63", "r"), (44, 46, 26, 54, "#2E3D63", "r"),
        (16, 42, 5, 7, "#E6C784", "r"), (26, 58, 5, 7, "#E6C784", "r"),
        (52, 58, 5, 7, "#E6C784", "r"), (76, 12, 10, 14, "#F2E9D8", "o")]),
    "woda": (24, 32, "#A9B8C6", [
        (0, 40, 100, 60, "#3B5A7A", "r"), (0, 72, 100, 28, "#1F2A44", "r"), (28, 22, 44, 2.5, "#F2E9D8", "r")]),
    "horyzont": (40, 25, "#2B2B2B", [(0, 40, 100, 4, "#EFEEEA", "r"), (0, 53, 100, 1.5, "#E8622C", "r")]),
    "martwa": (40, 30, "#C9D3C0", [
        (10, 48, 38, 34, "#3E5C3A", "o"), (53, 18, 17, 62, "#F2E9D8", "r"),
        (74, 60, 22, 18, "#B9452F", "o"), (0, 80, 100, 20, "#8C9A84", "r")]),
    "chleb": (30, 40, "#3A2A1E", [
        (14, 44, 72, 30, "#C99A3E", "o"), (14, 62, 72, 12, "#8A5A2B", "r"), (0, 78, 100, 22, "#F2E9D8", "r")]),
}


def draw(width_cm: float, height_cm: float, paper: str, shapes: list) -> Image.Image:
    """In: physical size, paper color, shapes in %. Out: RGB image, long side LONG_SIDE px."""
    scale = LONG_SIDE / max(width_cm, height_cm)
    w, h = round(width_cm * scale), round(height_cm * scale)
    img = Image.new("RGB", (w, h), paper)
    pen = ImageDraw.Draw(img)
    for left, top, sw, sh, color, kind in shapes:
        box = (left * w / 100, top * h / 100, (left + sw) * w / 100, (top + sh) * h / 100)
        if kind == "o":
            pen.ellipse(box, fill=color)
        else:
            pen.rectangle(box, fill=color)
    return img


def blurhash_1x1(img: Image.Image) -> str:
    """In: image. Out: blurhash with a single (average color) component."""
    r, g, b = img.resize((1, 1), Image.Resampling.BOX).getpixel((0, 0))
    value = (r << 16) + (g << 8) + b
    dc = "".join(B83[(value // 83**i) % 83] for i in (3, 2, 1, 0))
    return "00" + dc


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for name, (wcm, hcm, paper, shapes) in WORKS.items():
        img = draw(wcm, hcm, paper, shapes)
        img.save(OUT_DIR / f"{name}.png", optimize=True)
        print(f"{name}: {img.width}x{img.height} {blurhash_1x1(img)}")


if __name__ == "__main__":
    main()
