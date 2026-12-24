#!/usr/bin/env python3
"""
Render 100% authentic Pokémon FireRed (GBA) maps & sprites:
- assets_raw/routes/bg_route_01_p1.png (640x360, 1x native GBA Route 1 South rows 20..39 + seamless pine tree border)
- assets_raw/routes/bg_route_01_p2.png (640x360, 1x native GBA Route 1 North rows 0..19 + seamless pine tree border)
- assets_raw/interiors/bg_moms_house.png (640x360, 3x crisp GBA PalletTown_PlayersHouse_1F)
- assets_raw/trainers/npc_mom.png (48x96, 3x crisp GBA Mom sprite)
- assets_raw/trainers/youngster_1x.png & lass_1x.png (16x32 native 1x GBA overworld trainers)
- assets_raw/ui/item_ball_1x.png (16x16 native 1x GBA ground item Poké Ball)
- assets_raw/pokemon/firered_icons/{id:03d}_{slug}_f0.png & _f1.png (32x32 x 2 frames authentic FireRed GBA icons)
"""

import struct
from pathlib import Path
from PIL import Image

import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import (
    build_session,
    fetch_bytes,
    indexed_png_to_rgba,
    render_gba_map,
    load_tileset_indices,
    parse_metatiles,
    parse_jasc_pal,
    NUM_TILES_IN_PRIMARY,
    NUM_METATILES_IN_PRIMARY,
    NUM_PALS_IN_PRIMARY,
    NUM_PALS_TOTAL,
)

ROOT_DIR = Path(__file__).resolve().parent.parent
ASSETS_RAW = ROOT_DIR / "assets_raw"
ROUTES_DIR = ASSETS_RAW / "routes"
INTERIORS_DIR = ASSETS_RAW / "interiors"
TRAINERS_DIR = ASSETS_RAW / "trainers"
UI_DIR = ASSETS_RAW / "ui"
FR_ICONS_DIR = ASSETS_RAW / "pokemon" / "firered_icons"


def build_route1_two_parts(session) -> None:
    """
    Render the EXACT original FireRed Route 1 (24x40 tiles) with 8-tile forest padding on left & right
    (total 40x42 tiles = 640x672 native GBA pixels), then slice cleanly into:
      - Part 1 (South): rows 20..39 placed at y=24..344 (+ row 40 bottom border at y=344..360)
      - Part 2 (North): rows 0..19 placed at y=24..344 (+ row 20 seamless bottom overlap at y=344..360)
    """
    r1_padded, info = render_gba_map(
        session,
        primary_name="general",
        secondary_name="pallet_town",
        layout_folder="Route1",
        width=24,
        height=40,
        border_pad_x=8,
        border_pad_y=2,
    )
    # r1_padded dimensions: (24 + 16)*16 = 640 wide, (40 + 4)*16 = 704 tall.
    # Original Route 1 row r (0..39) starts at pixel y = (r + 2) * 16 in r1_padded!

    def make_slice(start_row: int, out_path: Path) -> None:
        # We want original start_row to land at screen y = 24 (directly below 24px top HUD bar).
        # So we crop starting 24px ABOVE start_row in r1_padded, height = 360!
        y0 = (start_row + 2) * 16 - 24
        cropped = r1_padded.crop((0, y0, 640, y0 + 360))
        out_path.parent.mkdir(parents=True, exist_ok=True)
        cropped.save(out_path, format="PNG", optimize=True)
        print("Saved:", out_path.relative_to(ROOT_DIR))

    make_slice(20, ROUTES_DIR / "bg_route_01_p1.png")
    make_slice(0, ROUTES_DIR / "bg_route_01_p2.png")


def build_moms_house(session) -> None:
    """Render authentic FireRed PalletTown_PlayersHouse_1F (13x10 tiles) framed to 640x360 at crisp 3x scale."""
    house, info = render_gba_map(
        session,
        primary_name="building",
        secondary_name="generic_building_1",
        layout_folder="PalletTown_PlayersHouse_1F",
        width=13,
        height=10,
        border_pad_x=1,
        border_pad_y=1,
    )
    # 13x10 tiles -> 208x160 native inside (15x12 = 240x192) padded image.
    # Crop 214x120 cleanly inside the room walls (x: 32..240 -> 13 tiles = 208px; use border-free crop x=20..234)
    crop_x0 = 20
    crop_y0 = 16
    cropped = house.crop((crop_x0, crop_y0, crop_x0 + 214, crop_y0 + 120))
    up = cropped.resize((214 * 3, 120 * 3), Image.Resampling.NEAREST).crop((0, 0, 640, 360))
    out_bg = INTERIORS_DIR / "bg_moms_house.png"
    out_bg.parent.mkdir(parents=True, exist_ok=True)
    up.save(out_bg, format="PNG", optimize=True)
    print("Saved:", out_bg.relative_to(ROOT_DIR))

    # Extract authentic FireRed Mom sprite (frame 0 facing down, 16x32 -> 3x = 48x96)
    mom_sheet = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/people/mom.png"))
    mom_down = mom_sheet.crop((0, 0, 16, 32)).resize((48, 96), Image.Resampling.NEAREST)
    mom_down.save(TRAINERS_DIR / "npc_mom.png", format="PNG", optimize=True)
    print("Saved:", (TRAINERS_DIR / "npc_mom.png").relative_to(ROOT_DIR))

    # Print exact screen coords for Mom at tile (8,4) and Red at tile (8,5)
    def t2s(tx: float, ty: float) -> tuple[int, int]:
        return (int(round(((tx + 1) * 16 - crop_x0) * 3)), int(round(((ty + 1) * 16 - crop_y0) * 3)))
    print("MOMS HOUSE COORDS (640x360): mom=", t2s(8.5, 5.0), "red=", t2s(8.5, 6.0))


def build_1x_overworld_assets_and_icons(session) -> None:
    """Save 1x native GBA trainers, 1x ground item Poké Ball, and 2-frame authentic FireRed Pokémon icons."""
    # Native 1x item Poké Ball (16x16)
    item_ball = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/misc/item_ball.png"))
    item_ball.save(UI_DIR / "item_ball_1x.png", format="PNG", optimize=True)

    # Native 1x trainers (16x32 facing down)
    for out_name, src_file in [("youngster_1x.png", "youngster.png"), ("lass_1x.png", "lass.png")]:
        sh = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{src_file}"))
        sh.crop((0, 0, 16, 32)).save(TRAINERS_DIR / out_name, format="PNG", optimize=True)

    # Authentic 2-frame FireRed GBA Pokémon Icons (32x64 -> two 32x32 frames)
    FR_ICONS_DIR.mkdir(parents=True, exist_ok=True)
    for pid, slug in [(1, "bulbasaur"), (4, "charmander"), (7, "squirtle"), (16, "pidgey"), (19, "rattata")]:
        ic = indexed_png_to_rgba(fetch_bytes(session, f"graphics/pokemon/{slug}/icon.png"))
        f0 = ic.crop((0, 0, 32, 32))
        f1 = ic.crop((0, 32, 32, 64))
        f0.save(FR_ICONS_DIR / f"{pid:03d}_{slug}_f0.png", format="PNG", optimize=True)
        f1.save(FR_ICONS_DIR / f"{pid:03d}_{slug}_f1.png", format="PNG", optimize=True)
        print(f"Saved FireRed 2-frame icon: {pid:03d}_{slug}")


def main() -> int:
    s = build_session()
    build_route1_two_parts(s)
    build_moms_house(s)
    build_1x_overworld_assets_and_icons(s)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
