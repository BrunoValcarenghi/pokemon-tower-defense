#!/usr/bin/env python3
"""
Render 4:3 (480x360) authentic FireRed backgrounds for the right 4:3 game viewport
(leaving x=0..160 as the 160x360 left captured-team sidebar inside 640x360 16:9!),
plus the FireRed-inspired 160x360 left sidebar background with 6 Poké Ball slots.
"""

from pathlib import Path
from PIL import Image, ImageDraw

import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, indexed_png_to_rgba, render_gba_map

ROOT_DIR = Path(__file__).resolve().parent.parent
ASSETS_RAW = ROOT_DIR / "assets_raw"
UI_DIR = ASSETS_RAW / "ui"
ROUTES_DIR = ASSETS_RAW / "routes"
INTERIORS_DIR = ASSETS_RAW / "interiors"
TRAINERS_DIR = ASSETS_RAW / "trainers"


def build_43_oak_lab(session) -> None:
    # Oak's Lab is 13x14 tiles (208x224). With 1-tile border -> 240x256.
    # Crop 240x180 (exact 4:3!) starting at y=8 -> upscale 2x NEAREST -> 480x360!
    lab, info = render_gba_map(session, "building", "lab", "PalletTown_ProfessorOaksLab", 13, 14, border_pad_x=1, border_pad_y=1)
    pokedex_rgba = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/misc/pokedex.png"))
    for (tx, ty) in [(4, 1), (5, 1)]:
        lab.alpha_composite(pokedex_rgba, ((tx + 1) * 16, (ty + 1) * 16 - 2))

    crop_x0, crop_y0 = 0, 8
    c = lab.crop((crop_x0, crop_y0, crop_x0 + 240, crop_y0 + 180))
    up = c.resize((480, 360), Image.Resampling.NEAREST)
    out = UI_DIR / "bg_oak_lab_43.png"
    up.save(out, format="PNG", optimize=True)

    # 2x scale Oak, Red, Poké Ball to match 2x 480x360 Oak's Lab!
    oak_sh = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/people/prof_oak.png"))
    oak_sh.crop((0, 0, 16, 32)).resize((32, 64), Image.Resampling.NEAREST).save(TRAINERS_DIR / "prof_oak_2x.png", format="PNG", optimize=True)

    red_sh = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/people/red_normal.png"))
    red_sh.crop((16, 0, 32, 32)).resize((32, 64), Image.Resampling.NEAREST).save(TRAINERS_DIR / "player_red_2x.png", format="PNG", optimize=True)

    pb = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/misc/item_ball.png"))
    pb.resize((32, 32), Image.Resampling.NEAREST).save(UI_DIR / "spr_pokeball_2x.png", format="PNG", optimize=True)

    def t2s(tx: float, ty: float) -> tuple[int, int]:
        return (int(round(((tx + 1) * 16 - crop_x0) * 2)), int(round(((ty + 1) * 16 - crop_y0) * 2)))

    print(
        "OAK LAB 4:3 (local 0..480):",
        "oak=", t2s(6.5, 4.0),
        "red=", t2s(6.5, 5.0),
        "balls=", [t2s(8.5, 4.5), t2s(9.5, 4.5), t2s(10.5, 4.5)],
    )


def build_43_moms_house(session) -> None:
    house, _ = render_gba_map(session, "building", "generic_building_1", "PalletTown_PlayersHouse_1F", 13, 10, border_pad_x=1, border_pad_y=1)
    # House is 240x192 with 1-tile border -> crop 240x180 starting at y=4 -> 2x = 480x360!
    crop_x0, crop_y0 = 0, 4
    c = house.crop((crop_x0, crop_y0, crop_x0 + 240, crop_y0 + 180))
    up = c.resize((480, 360), Image.Resampling.NEAREST)
    up.save(INTERIORS_DIR / "bg_moms_house_43.png", format="PNG", optimize=True)

    mom_sh = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/people/mom.png"))
    mom_sh.crop((0, 0, 16, 32)).resize((32, 64), Image.Resampling.NEAREST).save(TRAINERS_DIR / "npc_mom_2x.png", format="PNG", optimize=True)

    def t2s(tx: float, ty: float) -> tuple[int, int]:
        return (int(round(((tx + 1) * 16 - crop_x0) * 2)), int(round(((ty + 1) * 16 - crop_y0) * 2)))

    print("MOMS HOUSE 4:3 (local 0..480): mom=", t2s(8.5, 5.0), "red=", t2s(8.5, 6.0))


def build_43_route1(session) -> None:
    # Route 1 is 24x40 tiles (384x640). With 3-tile forest border left & right:
    # (24 + 6) * 16 = 480px EXACT! (Exact 4:3 with 360px height!)
    r1_pad, _ = render_gba_map(session, "general", "pallet_town", "Route1", 24, 40, border_pad_x=3, border_pad_y=2)
    for start_row, fname in [(20, "bg_route_01_p1_43.png"), (0, "bg_route_01_p2_43.png")]:
        y0 = (start_row + 2) * 16 - 24
        cropped = r1_pad.crop((0, y0, 480, y0 + 360))
        cropped.save(ROUTES_DIR / fname, format="PNG", optimize=True)
        print("Saved 4:3 Route 1:", fname)


def build_sidebar_overlay() -> None:
    """Build the 160x360 FireRed-inspired red-orange gradient sidebar with 6 Poké Ball slots."""
    w, h = 160, 360
    img = Image.new("RGBA", (w, h), (0, 0, 0, 255))
    px = img.load()

    # Vibrant FireRed diagonal red-to-orange gradient matching the user's screenshot
    for y in range(h):
        for x in range(w):
            t = (x * 0.55 + (h - y) * 0.45) / (w * 0.55 + h * 0.45)
            r = int(214 + 40 * t)
            g = int(28 + 78 * t)
            b = int(24 + 8 * (1.0 - t))
            px[x, y] = (min(255, r), min(255, g), min(255, b), 255)

    d = ImageDraw.Draw(img)
    # Right separator border (between 160px sidebar and 480px 4:3 game viewport)
    d.rectangle([w - 3, 0, w - 1, h - 1], fill=(24, 18, 22, 255))

    # 6 stacked rounded Poké Ball slot cards (matching Print 1!)
    for i in range(6):
        y0 = 12 + i * 57
        y1 = y0 + 46
        # Drop shadow
        d.rounded_rectangle([24, y0 + 2, 151, y1 + 2], radius=8, fill=(88, 12, 14, 180))
        # Black outline + warm red-orange inner slot
        d.rounded_rectangle([22, y0, 149, y1], radius=8, fill=(242, 62, 34, 255), outline=(18, 14, 18, 255), width=3)
        d.rounded_rectangle([26, y0 + 4, 145, y1 - 4], radius=5, fill=(228, 48, 30, 255))

        # Left Poké Ball emblem overlapping the pill
        cx, cy, rad = 24, (y0 + y1) // 2, 19
        d.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], fill=(18, 14, 18, 255))
        # Red top half
        d.pieslice([cx - rad + 3, cy - rad + 3, cx + rad - 3, cy + rad - 3], start=180, end=360, fill=(244, 108, 108, 255))
        # White bottom half
        d.pieslice([cx - rad + 3, cy - rad + 3, cx + rad - 3, cy + rad - 3], start=0, end=180, fill=(246, 246, 250, 255))
        # Center black belt & white button
        d.rectangle([cx - rad + 2, cy - 2, cx + rad - 2, cy + 2], fill=(18, 14, 18, 255))
        d.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=(18, 14, 18, 255))
        d.ellipse([cx - 4, cy - 4, cx + 4, cy + 4], fill=(244, 246, 250, 255))

    out = UI_DIR / "sidebar_bg.png"
    img.save(out, format="PNG", optimize=True)
    print("Saved sidebar overlay:", out.relative_to(ROOT_DIR))


def main() -> int:
    s = build_session()
    build_43_oak_lab(s)
    build_43_moms_house(s)
    build_43_route1(s)
    build_sidebar_overlay()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
