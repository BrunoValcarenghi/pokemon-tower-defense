#!/usr/bin/env python3
"""
Render all 8 authentic Pokémon FireRed 4:3 (480x360) map slices for:
- Route 22 (Part 1 East, Part 2 West with pond + gatehouse)
- Route 23 (Victory Road Badge Check Gate)
- Route 2 South (entering Viridian Forest)
- Viridian Forest (Parts 1, 2, 3, 4 -> Pewter City, with P1 upper-left path blocked by trees)
Plus fetch authentic FireRed 2-frame icons, 64x64 front sprites, and 1x trainers.
"""

import sys
from io import BytesIO
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, indexed_png_to_rgba, render_gba_map

ROOT_DIR = Path(__file__).resolve().parent.parent
ROUTES_DIR = ROOT_DIR / "assets_raw" / "routes"
TRAINERS_DIR = ROOT_DIR / "assets_raw" / "trainers"
ICONS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_icons"
FRONTS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_route1"

BASE_POKE = "https://raw.githubusercontent.com/pret/pokefirered/master/graphics/pokemon"

NEW_SPECIES = [
    (10, "caterpie"),
    (11, "metapod"),
    (12, "butterfree"),
    (13, "weedle"),
    (14, "kakuna"),
    (15, "beedrill"),
    (21, "spearow"),
    (22, "fearow"),
    (25, "pikachu"),
    (26, "raichu"),
    (56, "mankey"),
    (57, "primeape"),
    (129, "magikarp"),
    (130, "gyarados"),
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
    return im.convert("RGBA")


def crop_480x360(img: Image.Image, x0: int, y0: int, out_path: Path) -> None:
    w, h = img.size
    x0 = max(0, min(x0, w - 480))
    y0 = max(0, min(y0, h - 360))
    sl = img.crop((x0, y0, x0 + 480, y0 + 360))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    sl.save(out_path, format="PNG", optimize=True)
    print("Saved:", out_path.relative_to(ROOT_DIR))


def main() -> int:
    session = build_session()
    ROUTES_DIR.mkdir(parents=True, exist_ok=True)
    TRAINERS_DIR.mkdir(parents=True, exist_ok=True)
    ICONS_DIR.mkdir(parents=True, exist_ok=True)
    FRONTS_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Route 22 (48x24 tiles -> with pad_x=2, pad_y=2 => 52x28 tiles = 832x448px)
    r22, _ = render_gba_map(
        session, "general", "viridian_city", "Route22", width=48, height=24, border_pad_x=2, border_pad_y=2
    )
    # Part 1 (East, Img 1): cols 18..47 -> pixel x = (18+2)*16 = 320, y = 2*16 = 32
    crop_480x360(r22, (18 + 2) * 16, 2 * 16, ROUTES_DIR / "bg_route_22_p1_43.png")
    # Part 2 (West with pond & gatehouse, Img 2): cols 0..29 -> pixel x = 2*16 = 32, y = 2*16 = 32
    crop_480x360(r22, 2 * 16, 2 * 16, ROUTES_DIR / "bg_route_22_p2_43.png")

    # 2. Route 23 Badge Check Gate (24x160 tiles -> pad_x=3, pad_y=2 => 30x164 tiles = 480x2624px)
    r23, _ = render_gba_map(
        session, "general", "indigo_plateau", "Route23", width=24, height=160, border_pad_x=3, border_pad_y=2
    )
    # South gatehouses (Img 3): rows ~136..158 -> y = (136+2)*16 = 2208
    crop_480x360(r23, 0, (136 + 2) * 16, ROUTES_DIR / "bg_route_23_gate_43.png")

    # 3. Route 2 South (24x80 tiles -> pad_x=3, pad_y=2 => 30x84 tiles = 480x1344px)
    r2, _ = render_gba_map(
        session, "general", "viridian_city", "Route2", width=24, height=80, border_pad_x=3, border_pad_y=2
    )
    # South gatehouse into Viridian Forest (Img 4): rows 50..72 -> y = (50+2)*16 = 832
    crop_480x360(r2, 0, (48 + 2) * 16, ROUTES_DIR / "bg_route_02_south_43.png")

    # 4. Viridian Forest (54x69 tiles -> pad_x=2, pad_y=2 => 58x73 tiles = 928x1168px)
    vf, _ = render_gba_map(
        session, "general", "viridian_forest", "ViridianForest", width=54, height=69, border_pad_x=2, border_pad_y=2
    )
    # Part 1 (Img 5: South-East entry, cols 20..49, rows 46..68)
    vf_p1 = vf.crop(((20 + 2) * 16, (46 + 2) * 16, (20 + 2) * 16 + 480, (46 + 2) * 16 + 360))
    # Block the upper-left path crossed out in blue on Img 5 by stamping authentic forest trees from the same map!
    tree_block = vf.crop(((2 + 2) * 16, (46 + 2) * 16, (2 + 2) * 16 + 32, (46 + 2) * 16 + 48))
    for tx in range(0, 128, 32):
        vf_p1.paste(tree_block, (tx, 24))
    vf_p1.save(ROUTES_DIR / "bg_vforest_p1_43.png", format="PNG", optimize=True)
    print("Saved:", (ROUTES_DIR / "bg_vforest_p1_43.png").relative_to(ROOT_DIR))

    # Part 2 (Img 6: East corridor going North, cols 24..53, rows 24..46)
    crop_480x360(vf, (24 + 2) * 16, (24 + 2) * 16, ROUTES_DIR / "bg_vforest_p2_43.png")

    # Part 3 (Img 7: North-Center going West, cols 14..43, rows 4..26)
    crop_480x360(vf, (14 + 2) * 16, (4 + 2) * 16, ROUTES_DIR / "bg_vforest_p3_43.png")

    # Part 4 (Img 8: West exit going North into Pewter Gatehouse, cols 0..29, rows 0..22)
    crop_480x360(vf, (0 + 2) * 16, (0 + 2) * 16, ROUTES_DIR / "bg_vforest_p4_43.png")

    # 5. Fetch 1x authentic FireRed trainer sprites (Bug Catcher, Rival Blue, Policeman)
    for out_name, src_file in [
        ("bug_catcher_1x.png", "bug_catcher.png"),
        ("blue_1x.png", "blue.png"),
        ("policeman_1x.png", "policeman.png"),
    ]:
        sh = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{src_file}"))
        sh.crop((0, 0, 16, 32)).save(TRAINERS_DIR / out_name, format="PNG", optimize=True)
        print("Saved:", (TRAINERS_DIR / out_name).relative_to(ROOT_DIR))

    # 6. Fetch 14 new FireRed Pokémon 2-frame icons + 64x64 front sprites
    for pid, slug in NEW_SPECIES:
        r_icon = session.get(f"{BASE_POKE}/{slug}/icon.png", timeout=15)
        r_icon.raise_for_status()
        im_icon = transparent_index0(Image.open(BytesIO(r_icon.content)))
        im_icon.crop((0, 0, 32, 32)).save(ICONS_DIR / f"{pid:03d}_{slug}_f0.png")
        im_icon.crop((0, 32, 32, 64)).save(ICONS_DIR / f"{pid:03d}_{slug}_f1.png")

        r_front = session.get(f"{BASE_POKE}/{slug}/front.png", timeout=15)
        r_front.raise_for_status()
        im_front = transparent_index0(Image.open(BytesIO(r_front.content)))
        if im_front.height > 64:
            im_front = im_front.crop((0, 0, 64, 64))
        im_front.save(FRONTS_DIR / f"{pid:03d}_{slug}.png")
        print(f"OK #{pid:03d} {slug}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
