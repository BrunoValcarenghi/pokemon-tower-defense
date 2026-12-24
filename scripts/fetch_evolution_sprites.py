#!/usr/bin/env python3
"""Fetch authentic Pokemon FireRed 2-frame icons and 64x64 front sprites for Gen 1 starter/Route 1 evolutions."""

from io import BytesIO
from pathlib import Path
import requests
from PIL import Image

ROOT_DIR = Path(__file__).resolve().parent.parent
ICONS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_icons"
FRONTS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_route1"
ICONS_DIR.mkdir(parents=True, exist_ok=True)
FRONTS_DIR.mkdir(parents=True, exist_ok=True)

BASE_URL = "https://raw.githubusercontent.com/pret/pokefirered/master/graphics/pokemon"

SPECIES = [
    (2, "ivysaur"),
    (3, "venusaur"),
    (5, "charmeleon"),
    (6, "charizard"),
    (8, "wartortle"),
    (9, "blastoise"),
    (17, "pidgeotto"),
    (18, "pidgeot"),
    (20, "raticate"),
]


def transparent_index0(im: Image.Image) -> Image.Image:
    if im.mode == "P":
        rgba = im.convert("RGBA")
        px = rgba.load()
        idx_px = im.load()
        w, h = im.size
        for y in range(h):
            for x in range(w):
                if idx_px[x, y] == 0:
                    px[x, y] = (0, 0, 0, 0)
        return rgba
    rgba = im.convert("RGBA")
    bg = rgba.getpixel((0, 0))
    px = rgba.load()
    w, h = rgba.size
    for y in range(h):
        for x in range(w):
            if px[x, y] == bg:
                px[x, y] = (0, 0, 0, 0)
    return rgba


def main() -> int:
    sess = requests.Session()
    for pid, slug in SPECIES:
        # 1. 2-frame map icon (32x64 -> two 32x32 frames)
        r_icon = sess.get(f"{BASE_URL}/{slug}/icon.png", timeout=15)
        r_icon.raise_for_status()
        im_icon = transparent_index0(Image.open(BytesIO(r_icon.content)))
        f0 = im_icon.crop((0, 0, 32, 32))
        f1 = im_icon.crop((0, 32, 32, 64))
        f0.save(ICONS_DIR / f"{pid:03d}_{slug}_f0.png")
        f1.save(ICONS_DIR / f"{pid:03d}_{slug}_f1.png")

        # 2. 64x64 front sprite
        r_front = sess.get(f"{BASE_URL}/{slug}/front.png", timeout=15)
        r_front.raise_for_status()
        im_front = transparent_index0(Image.open(BytesIO(r_front.content)))
        if im_front.height > 64:
            im_front = im_front.crop((0, 0, 64, 64))
        im_front.save(FRONTS_DIR / f"{pid:03d}_{slug}.png")
        print(f"OK #{pid:03d} {slug}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
