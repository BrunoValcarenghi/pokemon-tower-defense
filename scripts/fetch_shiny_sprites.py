#!/usr/bin/env python3
"""
Generate 100% authentic Pokémon FireRed Shiny 64x64 front sprites by applying
each species' official shiny.pal from pret/pokefirered onto its indexed front.png.
"""

import sys
from io import BytesIO
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, parse_jasc_pal

ROOT_DIR = Path(__file__).resolve().parent.parent
SHINY_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_shiny"
SHINY_DIR.mkdir(parents=True, exist_ok=True)

SPECIES = [
    (1, "bulbasaur"), (2, "ivysaur"), (3, "venusaur"),
    (4, "charmander"), (5, "charmeleon"), (6, "charizard"),
    (7, "squirtle"), (8, "wartortle"), (9, "blastoise"),
    (10, "caterpie"), (11, "metapod"), (12, "butterfree"),
    (13, "weedle"), (14, "kakuna"), (15, "beedrill"),
    (16, "pidgey"), (17, "pidgeotto"), (18, "pidgeot"),
    (19, "rattata"), (20, "raticate"),
    (21, "spearow"), (22, "fearow"),
    (25, "pikachu"), (26, "raichu"),
    (56, "mankey"), (57, "primeape"),
    (129, "magikarp"), (130, "gyarados"),
]


def main() -> int:
    session = build_session()
    for pid, slug in SPECIES:
        front_bytes = fetch_bytes(session, f"graphics/pokemon/{slug}/front.png")
        pal_bytes = fetch_bytes(session, f"graphics/pokemon/{slug}/shiny.pal")
        pal = parse_jasc_pal(pal_bytes)

        im = Image.open(BytesIO(front_bytes))
        if im.mode != "P":
            im = im.convert("P")
        w, h = im.size
        h_crop = min(64, h)
        idx_px = im.load()

        out = Image.new("RGBA", (w, h_crop), (0, 0, 0, 0))
        opx = out.load()
        for y in range(h_crop):
            for x in range(w):
                ci = idx_px[x, y] & 0x0F
                if ci == 0:
                    continue
                rgb = pal[ci]
                opx[x, y] = (rgb[0], rgb[1], rgb[2], 255)

        out.save(SHINY_DIR / f"{pid:03d}_{slug}.png", format="PNG", optimize=True)
        print(f"SHINY OK #{pid:03d} {slug}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
