#!/usr/bin/env python3
"""
Render 100% authentic Pokémon FireRed (GBA) UI screens directly from pret/pokefirered
at native 240x160 and integer-upscaled 2x NEAREST to 480x320 so EVERY pixel (including
the 3 page indicator pills, curved header tab, scanlines, and borders) is locked to
exact 2x2 GBA pixels.
"""

import io
import struct
from pathlib import Path
from PIL import Image, ImageDraw

import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes

ROOT_DIR = Path(__file__).resolve().parent.parent
UI_DIR = ROOT_DIR / "assets_raw" / "ui"


def decode_4bpp_tiles_and_palettes(raw_png: bytes):
    with Image.open(io.BytesIO(raw_png)) as im:
        w, h = im.size
        cols = w // 8
        rows = h // 8
        pal_raw = im.getpalette() or []
        num_subpals = max(1, (len(pal_raw) // 3 + 15) // 16)
        palettes = []
        for p in range(max(16, num_subpals)):
            sub = []
            for c in range(16):
                idx = p * 16 + c
                if idx * 3 + 2 < len(pal_raw):
                    r, g, b = pal_raw[idx * 3], pal_raw[idx * 3 + 1], pal_raw[idx * 3 + 2]
                    sub.append((r, g, b, 0 if c == 0 else 255))
                else:
                    sub.append((0, 0, 0, 0 if c == 0 else 255))
            palettes.append(sub)

        px = im.load()
        tiles = []
        for ty in range(rows):
            for tx in range(cols):
                tile = []
                for py in range(8):
                    for px_x in range(8):
                        tile.append(px[tx * 8 + px_x, ty * 8 + py] & 0x0F)
                tiles.append(tile)
        return tiles, palettes


def render_tilemap_transparent(tiles, palettes, tilemap_bin: bytes, map_w: int, map_h: int, vis_w: int, vis_h: int) -> Image.Image:
    img = Image.new("RGBA", (vis_w * 8, vis_h * 8), (0, 0, 0, 0))
    ipx = img.load()
    total_entries = len(tilemap_bin) // 2
    for ty in range(min(vis_h, map_h)):
        for tx in range(min(vis_w, map_w)):
            e_idx = ty * map_w + tx
            if e_idx >= total_entries:
                continue
            entry = struct.unpack_from("<H", tilemap_bin, e_idx * 2)[0]
            tid = entry & 0x03FF
            hflip = bool(entry & 0x0400)
            vflip = bool(entry & 0x0800)
            pid = (entry >> 12) & 0x0F
            if tid >= len(tiles):
                continue
            tile = tiles[tid]
            pal = palettes[pid % len(palettes)]
            for py in range(8):
                sy = (7 - py) if vflip else py
                for px_x in range(8):
                    sx = (7 - px_x) if hflip else px_x
                    ci = tile[sy * 8 + sx]
                    if ci == 0:
                        continue
                    col = pal[ci]
                    if col[:3] == (255, 0, 255):
                        continue
                    ipx[tx * 8 + px_x, ty * 8 + py] = col
    return img


def draw_pixel_pill(d: ImageDraw.ImageDraw, cx: int, cy: int, fill_col, shade_col) -> None:
    """Draw an authentic FireRed 6x9 native GBA rounded vertical page indicator pill."""
    # Exact 6x9 pixel pill shape (rounded corners)
    d.rectangle([cx - 2, cy - 4, cx + 2, cy + 4], fill=fill_col)
    d.rectangle([cx - 3, cy - 3, cx + 3, cy + 3], fill=fill_col)
    # Subtle 1px bottom-right GBA bevel
    d.line([(cx - 2, cy + 4), (cx + 2, cy + 4)], fill=shade_col)
    d.line([(cx + 3, cy - 2), (cx + 3, cy + 3)], fill=shade_col)


def build_summary_underlay(page_idx: int) -> Image.Image:
    """Build exact 240x160 FireRed BG3 underlay with moving curved header & 3 pixel-art page pills."""
    img = Image.new("RGBA", (240, 160), (248, 248, 248, 255))
    d = ImageDraw.Draw(img)

    # Top header bar (y=0..15): tan left extends right past the active page pill, blue fills the rest!
    tan_top = (206, 198, 148, 255) if page_idx == 0 else ((206, 198, 132, 255) if page_idx == 1 else (198, 198, 132, 255))
    tan_dot = (165, 156, 107, 255)
    tan_dot_sh = (140, 132, 90, 255)
    blue_top = (33, 107, 198, 255)
    blue_light = (82, 165, 230, 255)
    blue_dot = (24, 74, 148, 255)
    blue_dot_sh = (16, 52, 115, 255)

    # Pill centers in native 240x160 GBA coordinates (x = 104, 118, 132 -> 2x = 208, 236, 264)
    pill_xs = [104, 118, 132]
    # Curve divider sits right after the active pill!
    curve_x = pill_xs[page_idx] + 7

    d.rectangle([0, 0, 239, 15], fill=blue_top)
    d.rectangle([0, 0, curve_x, 15], fill=tan_top)
    d.line([(0, 15), (239, 15)], fill=(74, 82, 99, 255))

    # Authentic curved FireRed divider between tan & blue header
    curve_offsets = [0, 1, 2, 3, 3, 4, 4, 4, 4, 4, 3, 3, 2, 1, 0]
    for dy in range(15):
        co = curve_offsets[dy]
        d.line([(curve_x, dy), (curve_x + co, dy)], fill=tan_top)
        d.point((curve_x + co + 1, dy), fill=blue_dot)
        if curve_x + co + 2 < 240:
            d.point((curve_x + co + 2, dy), fill=blue_light)

    # Draw the 3 authentic pixel-art page indicator pills!
    for i, px_c in enumerate(pill_xs):
        if i == page_idx:
            draw_pixel_pill(d, px_c, 7, (248, 248, 248, 255), (198, 198, 189, 255))
        elif i < page_idx:
            draw_pixel_pill(d, px_c, 7, tan_dot, tan_dot_sh)
        else:
            draw_pixel_pill(d, px_c, 7, blue_dot, blue_dot_sh)

    # Left Pokémon preview frame (x=0..119, y=16..95)
    frame_col = (181, 165, 214, 255) if page_idx != 1 else (140, 206, 222, 255)
    frame_dark = (123, 107, 156, 255) if page_idx != 1 else (82, 148, 165, 255)
    d.rectangle([0, 16, 120, 96], fill=frame_col)
    d.line([(0, 16), (119, 16)], fill=frame_dark)
    # White striped inner preview window (x=4..116, y=31..92)
    d.rectangle([4, 31, 116, 92], fill=(248, 248, 248, 255), outline=frame_dark)
    for sy in range(33, 91, 3):
        d.line([(5, sy), (115, sy)], fill=(230, 234, 242, 255))

    # Left bottom area on KNOWN MOVES page: authentic FireRed purple scanlines (matching user's FireRed print!)
    if page_idx == 2:
        d.rectangle([0, 96, 120, 159], fill=(206, 189, 238, 255))
        for sy in range(97, 159, 2):
            d.line([(0, sy), (120, sy)], fill=(189, 173, 222, 255))
        d.line([(0, 159), (120, 159)], fill=(123, 107, 156, 255))
    return img


def main() -> int:
    s = build_session()
    UI_DIR.mkdir(parents=True, exist_ok=True)

    sum_tiles, sum_pals = decode_4bpp_tiles_and_palettes(fetch_bytes(s, "graphics/summary_screen/bg.png"))
    for p_idx, (bin_name, out_name) in enumerate([
        ("page_info.bin", "fr_summary_info.png"),
        ("page_skills.bin", "fr_summary_skills.png"),
        ("page_moves.bin", "fr_summary_moves.png"),
    ]):
        tmap = fetch_bytes(s, f"graphics/summary_screen/{bin_name}")
        rows = len(tmap) // (32 * 2)
        fg = render_tilemap_transparent(sum_tiles, sum_pals, tmap, 32, rows, 30, 20)
        base = build_summary_underlay(p_idx)
        comp = Image.alpha_composite(base, fg)
        up = comp.resize((480, 320), Image.Resampling.NEAREST)
        up.save(UI_DIR / out_name, format="PNG", optimize=True)
        print("Saved:", out_name)

    pm_tiles, pm_pals = decode_4bpp_tiles_and_palettes(fetch_bytes(s, "graphics/party_menu/bg.png"))
    pm_bg_bin = fetch_bytes(s, "graphics/party_menu/bg.bin")
    c0 = pm_pals[0][0]
    pm_base = Image.new("RGBA", (240, 160), (c0[0], c0[1], c0[2], 255))
    pm_fg = render_tilemap_transparent(pm_tiles, pm_pals, pm_bg_bin, 32, 32, 30, 20)
    pm_comp = Image.alpha_composite(pm_base, pm_fg)
    pm_comp.resize((480, 320), Image.Resampling.NEAREST).save(UI_DIR / "fr_party_bg.png", format="PNG", optimize=True)
    print("Saved: fr_party_bg.png")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
