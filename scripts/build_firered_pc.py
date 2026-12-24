#!/usr/bin/env python3
"""
Render 100% authentic Pokémon FireRed PC Storage Box UI from pret/pokefirered:
- assets_raw/ui/fr_pc_box_bg.png (480x320, exact 2x GBA PC Box screen)
- assets_raw/ui/fr_pc_party_tray.png (exact 2x GBA slide-out Party Pokémon tray)
- assets_raw/ui/fr_pc_cursor_0.png & fr_pc_cursor_1.png (2x GBA hand cursor open & holding)
"""

import struct
import sys
from io import BytesIO
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, parse_jasc_pal

ROOT_DIR = Path(__file__).resolve().parent.parent
UI_DIR = ROOT_DIR / "assets_raw" / "ui"
BASE = "graphics/pokemon_storage"


def load_4bpp_tiles(png_bytes: bytes) -> list[list[int]]:
    im = Image.open(BytesIO(png_bytes))
    if im.mode != "P":
        im = im.convert("P")
    w, h = im.size
    px = im.load()
    tiles = []
    for ty in range(0, h, 8):
        for tx in range(0, w, 8):
            tile = []
            for y in range(8):
                for x in range(8):
                    tile.append(px[tx + x, ty + y] & 0x0F)
            tiles.append(tile)
    return tiles


def load_palette_from_png(png_bytes: bytes) -> list[tuple[int, int, int]]:
    im = Image.open(BytesIO(png_bytes))
    raw = im.getpalette() or [0] * 768
    return [(raw[i * 3], raw[i * 3 + 1], raw[i * 3 + 2]) for i in range(16)]


def render_tilemap(
    tilemap_bytes: bytes,
    map_w: int,
    map_h: int,
    tiles: list[list[int]],
    pals: dict[int, list[tuple[int, int, int]]],
    default_pal: list[tuple[int, int, int]],
    transparent_zero: bool = True,
    tile_offset: int = 0,
) -> Image.Image:
    out = Image.new("RGBA", (map_w * 8, map_h * 8), (0, 0, 0, 0))
    px = out.load()
    count = min(map_w * map_h, len(tilemap_bytes) // 2)
    entries = struct.unpack(f"<{count}H", tilemap_bytes[: count * 2])
    for idx, val in enumerate(entries):
        tx = idx % map_w
        ty = idx // map_w
        tid = (val & 0x3FF) - tile_offset
        hflip = (val >> 10) & 1
        vflip = (val >> 11) & 1
        pidx = (val >> 12) & 0xF
        if tid < 0 or tid >= len(tiles):
            continue
        tile = tiles[tid]
        pal = pals.get(pidx, default_pal)
        for y in range(8):
            sy = (7 - y) if vflip else y
            for x in range(8):
                sx = (7 - x) if hflip else x
                c = tile[sy * 8 + sx]
                if c == 0 and transparent_zero:
                    continue
                rgb = pal[c]
                px[tx * 8 + x, ty * 8 + y] = (rgb[0], rgb[1], rgb[2], 255)
    return out


def main() -> int:
    session = build_session()
    UI_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Load scrolling peach background + interface palettes + menu tiles
    scroll_png = fetch_bytes(session, f"{BASE}/scrolling_bg.png")
    scroll_bin = fetch_bytes(session, f"{BASE}/scrolling_bg.bin")
    scroll_tiles = load_4bpp_tiles(scroll_png)
    scroll_pal = load_palette_from_png(scroll_png)

    # Scrolling BG is 32x32 tilemap; crop to 240x160
    bg_layer = render_tilemap(
        scroll_bin, 32, 20, scroll_tiles, {0: scroll_pal}, scroll_pal, transparent_zero=False
    ).crop((0, 0, 240, 160))

    # 2. Load Savanna wallpaper (20x18 tiles = 160x144) placed at (80, 16)
    wp_png = fetch_bytes(session, f"{BASE}/wallpapers/savanna/tiles.png")
    wp_bin = fetch_bytes(session, f"{BASE}/wallpapers/savanna/tilemap.bin")
    wp_tiles = load_4bpp_tiles(wp_png)
    wp_pal = load_palette_from_png(wp_png)
    # Check if savanna has extra palettes or single 16-color palette from tiles.png
    wp_img = render_tilemap(wp_bin, 20, 18, wp_tiles, {}, wp_pal, transparent_zero=True)

    # 3. Load main PC interface (menu.png + menu.bin at tile_offset=256!)
    menu_png = fetch_bytes(session, f"{BASE}/menu.png")
    menu_bin = fetch_bytes(session, f"{BASE}/menu.bin")
    close_bin = fetch_bytes(session, f"{BASE}/close_box_button.bin")
    party_bin = fetch_bytes(session, f"{BASE}/party_menu.bin")
    menu_tiles = load_4bpp_tiles(menu_png)
    pal_iface = parse_jasc_pal(fetch_bytes(session, f"{BASE}/interface.pal"))
    pal_menu = parse_jasc_pal(fetch_bytes(session, f"{BASE}/menu.pal"))
    pal_misc1 = parse_jasc_pal(fetch_bytes(session, f"{BASE}/misc1.pal"))
    pal_misc2 = parse_jasc_pal(fetch_bytes(session, f"{BASE}/misc2.pal"))
    pal_party = parse_jasc_pal(fetch_bytes(session, f"{BASE}/party_menu.pal"))

    menu_pals = {
        0: pal_iface,
        1: pal_party,
        2: pal_misc1,
        3: pal_misc2,
    }
    menu_img = render_tilemap(
        menu_bin, 32, 20, menu_tiles, menu_pals, pal_iface, transparent_zero=True, tile_offset=256
    ).crop((0, 0, 240, 160))

    # Top buttons: PARTY POKEMON (x=80, y=0) & CLOSE BOX (x=168, y=0) from close_box_button.bin & party_menu
    close_img = render_tilemap(
        close_bin, 9, 4, menu_tiles, {0: pal_menu}, pal_menu, transparent_zero=True, tile_offset=256
    )

    # Box scroll arrows (left & right of Box title banner at y=22)
    arr_bytes = fetch_bytes(session, f"{BASE}/box_scroll_arrow.png")
    arr_im = Image.open(BytesIO(arr_bytes))
    if arr_im.mode == "P":
        arr_rgba = arr_im.convert("RGBA")
        apx, ipx = arr_rgba.load(), arr_im.load()
        for y in range(arr_im.height):
            for x in range(arr_im.width):
                if ipx[x, y] == 0:
                    apx[x, y] = (0, 0, 0, 0)
    else:
        arr_rgba = arr_im.convert("RGBA")
    arr_left = arr_rgba.crop((0, 0, 8, 16))
    arr_right = arr_left.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

    # Composite final 240x160 PC Box screen
    canvas = Image.new("RGBA", (240, 160), (248, 224, 208, 255))
    canvas.alpha_composite(bg_layer, (0, 0))
    canvas.alpha_composite(wp_img, (80, 16))
    canvas.alpha_composite(menu_img, (0, 0))
    canvas.alpha_composite(arr_left, (88, 22))
    canvas.alpha_composite(arr_right, (224, 22))

    # Scale 2x -> 480x320 crisp nearest-neighbor
    out_bg = UI_DIR / "fr_pc_box_bg.png"
    canvas.resize((480, 320), Image.Resampling.NEAREST).save(out_bg, format="PNG", optimize=True)
    print("Saved:", out_bg.relative_to(ROOT_DIR))

    # Also save Party Tray (12x22 tiles = 96x176 -> crop 96x160 -> 2x = 192x320)
    party_tray = render_tilemap(
        party_bin, 12, 22, menu_tiles, {1: pal_party}, pal_party, transparent_zero=True, tile_offset=256
    ).crop((0, 0, 96, 160))
    party_tray.resize((192, 320), Image.Resampling.NEAREST).save(UI_DIR / "fr_pc_party_tray.png", format="PNG", optimize=True)
    print("Saved: fr_pc_party_tray.png")

    # 4. Extract authentic FireRed Hand Cursor (cursor.png: 32x64 or 32x96)
    cur_png = fetch_bytes(session, f"{BASE}/cursor.png")
    cur_im = Image.open(BytesIO(cur_png))
    print("cursor.png size:", cur_im.size, "mode:", cur_im.mode)
    if cur_im.mode == "P":
        cur_rgba = cur_im.convert("RGBA")
        cpx = cur_rgba.load()
        ipx = cur_im.load()
        for y in range(cur_im.height):
            for x in range(cur_im.width):
                if ipx[x, y] == 0:
                    cpx[x, y] = (0, 0, 0, 0)
    else:
        cur_rgba = cur_im.convert("RGBA")

    # Frame 0 (open pointing hand) and Frame 1 (grabbing hand)
    fw = cur_rgba.width
    fh = fw  # square 32x32 frames stacked vertically
    f0 = cur_rgba.crop((0, 0, fw, fh)).resize((fw * 2, fh * 2), Image.Resampling.NEAREST)
    f1_y = min(fh, max(0, cur_rgba.height - fh))
    f1 = cur_rgba.crop((0, f1_y, fw, f1_y + fh)).resize((fw * 2, fh * 2), Image.Resampling.NEAREST)
    f0.save(UI_DIR / "fr_pc_cursor_0.png", format="PNG", optimize=True)
    f1.save(UI_DIR / "fr_pc_cursor_1.png", format="PNG", optimize=True)
    print("Saved: fr_pc_cursor_0.png & fr_pc_cursor_1.png")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
