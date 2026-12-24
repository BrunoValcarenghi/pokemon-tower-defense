#!/usr/bin/env python3
"""
Build an authentic Pokémon FireRed (GBA) Route 1 map (640x360 at crisp 2x integer scale = 20x11.25 tiles)
using real gTileset_General + gTileset_PalletTown metatiles and palettes from pret/pokefirered,
plus authentic FireRed Pidgey & Rattata sprites for Route 1 wild/trainer battles.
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
    load_tileset_indices,
    parse_metatiles,
    parse_jasc_pal,
    NUM_TILES_IN_PRIMARY,
    NUM_METATILES_IN_PRIMARY,
    NUM_PALS_IN_PRIMARY,
    NUM_PALS_TOTAL,
)

ROOT_DIR = Path(__file__).resolve().parent.parent
ROUTES_DIR = ROOT_DIR / "assets_raw" / "routes"
FR_ROUTE1_POKE_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_route1"
TRAINERS_DIR = ROOT_DIR / "assets_raw" / "trainers"


def render_custom_metatile_map(
    session,
    primary_name: str,
    secondary_name: str,
    grid: list[list[int]],
) -> Image.Image:
    prim_tiles, _ = load_tileset_indices(fetch_bytes(session, f"data/tilesets/primary/{primary_name}/tiles.png"))
    sec_tiles, _ = load_tileset_indices(fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/tiles.png"))
    prim_meta = parse_metatiles(fetch_bytes(session, f"data/tilesets/primary/{primary_name}/metatiles.bin"))
    sec_meta = parse_metatiles(fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/metatiles.bin"))

    palettes = []
    for p_idx in range(NUM_PALS_IN_PRIMARY):
        txt = fetch_bytes(session, f"data/tilesets/primary/{primary_name}/palettes/{p_idx:02d}.pal").decode("utf-8")
        palettes.append(parse_jasc_pal(txt))
    for p_idx in range(NUM_PALS_IN_PRIMARY, NUM_PALS_TOTAL):
        txt = fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/palettes/{p_idx:02d}.pal").decode("utf-8")
        palettes.append(parse_jasc_pal(txt))
    while len(palettes) < 16:
        palettes.append([(0, 0, 0, 0)] + [(255, 0, 255, 255)] * 15)

    rows = len(grid)
    cols = len(grid[0])
    img = Image.new("RGBA", (cols * 16, rows * 16), (0, 0, 0, 255))
    cpx = img.load()

    for r in range(rows):
        for c in range(cols):
            mid = grid[r][c]
            entries = prim_meta[mid] if mid < NUM_METATILES_IN_PRIMARY else sec_meta[mid - NUM_METATILES_IN_PRIMARY]
            ox = c * 16
            oy = r * 16
            for layer_off in (0, 4):
                for sub_idx, (dx, dy) in enumerate([(0, 0), (8, 0), (0, 8), (8, 8)]):
                    entry = entries[layer_off + sub_idx]
                    tile_id = entry & 0x03FF
                    hflip = bool(entry & 0x0400)
                    vflip = bool(entry & 0x0800)
                    pal_id = (entry >> 12) & 0x0F
                    tile = prim_tiles[tile_id] if tile_id < NUM_TILES_IN_PRIMARY else sec_tiles[tile_id - NUM_TILES_IN_PRIMARY]
                    pal = palettes[pal_id]
                    for py in range(8):
                        sy = (7 - py) if vflip else py
                        for px_x in range(8):
                            sx = (7 - px_x) if hflip else px_x
                            ci = tile[sy * 8 + sx]
                            if ci == 0:
                                continue
                            cpx[ox + dx + px_x, oy + dy + py] = pal[ci]
    return img


def build_route1_grid() -> list[list[int]]:
    """
    20x12 metatile grid (320x192 native -> 2x = 640x384, cropped y=16..376 -> 640x360).
    Each visible tile (c, r_vis) at 2x is 32x32 px with:
      screen_x = c * 32
      screen_y = r * 32 - 16   (so row 0 top half sits cleanly under top HUD bar)
    """
    cols, rows = 20, 12

    # Base checkered FireRed meadow grass
    grid = [[(8 if (c % 2 == 0) else 9) if (r % 2 == 0) else (16 if (c % 2 == 0) else 17) for c in range(cols)] for r in range(rows)]

    # Top tree border (rows 0..1)
    for c in range(cols):
        grid[0][c] = 28 if (c % 2 == 0) else 29
        grid[1][c] = 36 if (c % 2 == 0) else 37

    # Bottom tree border (row 11) + white fence row 10 accents
    for c in range(cols):
        grid[11][c] = 14 if (c % 2 == 0) else 15

    # Paint winding S-curve road (3 tiles thick? 2 tiles thick = 64px wide!)
    # Segments:
    #   Seg 1: cols 0..6, rows 5..6  (center y = 5.5*32 - 16 + 16 = 176 -> exact y=176!)
    #   Seg 2: cols 5..6, rows 3..6  (turn up)
    #   Seg 3: cols 5..12, rows 3..4 (upper straightaway, center y = 112!)
    #   Seg 4: cols 11..12, rows 3..8 (turn down)
    #   Seg 5: cols 11..19, rows 7..8 (lower straightaway to Viridian City, center y = 240!)
    road = [[False] * cols for _ in range(rows)]
    for c in range(0, 7):
        for r in (5, 6):
            road[r][c] = True
    for c in (5, 6):
        for r in range(3, 7):
            road[r][c] = True
    for c in range(5, 13):
        for r in (3, 4):
            road[r][c] = True
    for c in (11, 12):
        for r in range(3, 9):
            road[r][c] = True
    for c in range(11, 20):
        for r in (7, 8):
            road[r][c] = True

    def is_r(r: int, c: int) -> bool:
        if c < 0 or c >= cols:
            return r in (5, 6) if c < 0 else r in (7, 8)
        if r < 0 or r >= rows:
            return False
        return road[r][c]

    for r in range(rows):
        for c in range(cols):
            if not road[r][c]:
                continue
            u, d, l, ri = is_r(r - 1, c), is_r(r + 1, c), is_r(r, c - 1), is_r(r, c + 1)
            ul, ur, dl, dr = is_r(r - 1, c - 1), is_r(r - 1, c + 1), is_r(r + 1, c - 1), is_r(r + 1, c + 1)

            if not u and not l:
                mid = 211
            elif not u and not ri:
                mid = 213
            elif not d and not l:
                mid = 227
            elif not d and not ri:
                mid = 229
            elif not u:
                mid = 212
            elif not d:
                mid = 228
            elif not l:
                mid = 219
            elif not ri:
                mid = 221
            elif not ul:
                mid = 258
            elif not ur:
                mid = 259
            elif not dl:
                mid = 260
            elif not dr:
                mid = 261
            else:
                mid = 220
            grid[r][c] = mid

    # Tall Grass Patch A (bottom-left below entrance road): cols 1..4, rows 7..9
    for r in range(7, 10):
        for c in range(1, 5):
            grid[r][c] = 13

    # Tall Grass Patch B (middle pocket inside S-curve): cols 7..10, rows 5..7
    for r in range(5, 8):
        for c in range(7, 11):
            grid[r][c] = 13

    # Tall Grass Patch C (top-right overlooking final road): cols 14..18, rows 3..5
    for r in range(3, 6):
        for c in range(14, 19):
            grid[r][c] = 13

    # Classic FireRed decorative details: flowers, signposts, fences, ledges
    for (r, c) in [(3, 2), (4, 3), (8, 7), (9, 8), (6, 15), (9, 14), (9, 16)]:
        grid[r][c] = 4

    # Route 1 signpost near Pallet entrance & Viridian exit
    grid[4][1] = 2
    grid[6][18] = 2

    # White wooden fence along bottom meadow
    for c in range(5, 11):
        grid[10][c] = 231
    for c in range(13, 19):
        grid[10][c] = 231

    # Classic ledge accents
    grid[2][2] = 176
    grid[2][3] = 135
    grid[2][4] = 177

    return grid


def main() -> int:
    s = build_session()
    ROUTES_DIR.mkdir(parents=True, exist_ok=True)
    FR_ROUTE1_POKE_DIR.mkdir(parents=True, exist_ok=True)

    grid = build_route1_grid()
    native = render_custom_metatile_map(s, "general", "pallet_town", grid)
    # 320x192 -> 2x = 640x384 -> crop y=16..376 -> exact 640x360!
    up = native.resize((640, 384), Image.Resampling.NEAREST).crop((0, 16, 640, 376))
    out_bg = ROUTES_DIR / "bg_route_01.png"
    up.save(out_bg, format="PNG", optimize=True)
    print("Saved:", out_bg.relative_to(ROOT_DIR))

    # Fetch original FireRed Pidgey & Rattata front sprites (64x64)
    for pid, slug in [(16, "pidgey"), (19, "rattata")]:
        raw = fetch_bytes(s, f"graphics/pokemon/{slug}/front.png")
        rgba = indexed_png_to_rgba(raw)
        dest = FR_ROUTE1_POKE_DIR / f"{pid:03d}_{slug}.png"
        rgba.save(dest, format="PNG", optimize=True)
        print("Saved:", dest.relative_to(ROOT_DIR))

    # Also save 2x FireRed Youngster (32x64, facing down) for crisp 2x scale on Route 1!
    ys_sheet = indexed_png_to_rgba(fetch_bytes(s, "graphics/object_events/pics/people/youngster.png"))
    ys_down = ys_sheet.crop((0, 0, 16, 32)).resize((32, 64), Image.Resampling.NEAREST)
    ys_down.save(TRAINERS_DIR / "youngster_route1.png", format="PNG", optimize=True)
    print("Saved:", (TRAINERS_DIR / "youngster_route1.png").relative_to(ROOT_DIR))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
