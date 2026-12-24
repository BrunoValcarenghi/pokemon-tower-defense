#!/usr/bin/env python3
"""
Render all 4 authentic Pokémon FireRed 4:3 (480x360) map slices for Route 3,
plus fetch Lass & Youngster 1x trainer sprites and Route 3 Pokémon sprites
(Ekans, Nidoran F/M, Jigglypuff and evolutions: icons + fronts + shinies).
"""

import sys
from io import BytesIO
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, indexed_png_to_rgba, render_gba_map, parse_jasc_pal

ROOT_DIR = Path(__file__).resolve().parent.parent
ROUTES_DIR = ROOT_DIR / "assets_raw" / "routes"
TRAINERS_DIR = ROOT_DIR / "assets_raw" / "trainers"
ICONS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_icons"
FRONTS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_route1"
SHINY_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_shiny"
SCRATCH = Path(r"C:\Users\Bruno\.gemini\antigravity\brain\78bb2f6a-79c6-4245-b691-f34f1a1956bc\scratch")

# (dex_id, pokefirered_folder, local_slug)
ROUTE3_SPECIES = [
    (23, "ekans",      "ekans"),
    (24, "arbok",      "arbok"),
    (29, "nidoran_f",  "nidoran-f"),
    (30, "nidorina",   "nidorina"),
    (31, "nidoqueen",  "nidoqueen"),
    (32, "nidoran_m",  "nidoran-m"),
    (33, "nidorino",   "nidorino"),
    (34, "nidoking",   "nidoking"),
    (39, "jigglypuff", "jigglypuff"),
    (40, "wigglytuff", "wigglytuff"),
]


def transparent_index0(im: Image.Image) -> Image.Image:
    if im.mode == "P":
        rgba = im.convert("RGBA")
        px, ipx = rgba.load(), im.load()
        for y in range(im.height):
            for x in range(im.width):
                if ipx[x, y] == 0:
                    px[x, y] = (0, 0, 0, 0)
        return rgba
    return im.convert("RGBA")


def save_slice_with_grid(img: Image.Image, x0: int, y0: int, name: str) -> None:
    w, h = img.size
    x0 = max(0, min(x0, w - 480))
    y0 = max(0, min(y0, h - 360))
    sl = img.crop((x0, y0, x0 + 480, y0 + 360))
    out_path = ROUTES_DIR / name
    sl.save(out_path, format="PNG", optimize=True)
    print(f"Saved {name} from ({x0}, {y0})")

    g = sl.copy()
    d = ImageDraw.Draw(g)
    for x in range(0, 480, 32):
        d.line([(x, 0), (x, 360)], fill=(255, 0, 0, 120))
        d.text((x + 2, 2), str(x), fill=(255, 255, 0, 255))
    for y in range(0, 360, 32):
        d.line([(0, y), (480, y)], fill=(255, 0, 0, 120))
        d.text((2, y + 2), str(y), fill=(255, 255, 0, 255))
    g.save(SCRATCH / f"grid_{name}")


def main() -> int:
    session = build_session()
    for d in (ROUTES_DIR, TRAINERS_DIR, ICONS_DIR, FRONTS_DIR, SHINY_DIR, SCRATCH):
        d.mkdir(parents=True, exist_ok=True)

    # 1. Render full FireRed Route 3 (84x20 tiles -> with pad_x=2, pad_y=2 => 88x24 tiles = 1408x384px)
    r3, _ = render_gba_map(
        session, "general", "pewter_city", "Route3", width=84, height=20, border_pad_x=2, border_pad_y=2
    )
    r3.save(SCRATCH / "route3_full.png")
    print(f"Rendered full Route 3: {r3.size}")

    # 4 slices matching the user's 4 reference images (left to right along Route 3):
    # P1: cols 2..31, P2: cols 22..51, P3: cols 42..71, P4: cols 58..87
    save_slice_with_grid(r3, 4 * 16,  1 * 16, "bg_route_03_p1_43.png")
    save_slice_with_grid(r3, 25 * 16, 1 * 16, "bg_route_03_p2_43.png")
    save_slice_with_grid(r3, 46 * 16, 1 * 16, "bg_route_03_p3_43.png")
    save_slice_with_grid(r3, 58 * 16, 1 * 16, "bg_route_03_p4_43.png")

    # 2. Fetch Lass & Youngster 1x trainer sprites
    for out_name, src_file in [
        ("lass_1x.png", "lass.png"),
        ("youngster_1x.png", "youngster.png"),
    ]:
        sh = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{src_file}"))
        sh.crop((0, 0, 16, 32)).save(TRAINERS_DIR / out_name, format="PNG", optimize=True)
        print("Saved trainer:", out_name)

    # 3. Fetch Route 3 Pokémon icons + fronts + shinies
    for pid, fr_slug, local_slug in ROUTE3_SPECIES:
        ic_bytes = fetch_bytes(session, f"graphics/pokemon/{fr_slug}/icon.png")
        ic = transparent_index0(Image.open(BytesIO(ic_bytes)))
        ic.crop((0, 0, 32, 32)).save(ICONS_DIR / f"{pid:03d}_{local_slug}_f0.png")
        ic.crop((0, 32, 32, 64)).save(ICONS_DIR / f"{pid:03d}_{local_slug}_f1.png")

        fr_bytes = fetch_bytes(session, f"graphics/pokemon/{fr_slug}/front.png")
        fr_im = Image.open(BytesIO(fr_bytes))
        fr_rgba = transparent_index0(fr_im)
        if fr_rgba.height > 64:
            fr_rgba = fr_rgba.crop((0, 0, 64, 64))
        fr_rgba.save(FRONTS_DIR / f"{pid:03d}_{local_slug}.png")

        pal = parse_jasc_pal(fetch_bytes(session, f"graphics/pokemon/{fr_slug}/shiny.pal"))
        if fr_im.mode != "P":
            fr_im = fr_im.convert("P")
        ipx = fr_im.load()
        sh_out = Image.new("RGBA", (fr_im.width, min(64, fr_im.height)), (0, 0, 0, 0))
        spx = sh_out.load()
        for y in range(min(64, fr_im.height)):
            for x in range(fr_im.width):
                ci = ipx[x, y] & 0x0F
                if ci != 0:
                    rgb = pal[ci]
                    spx[x, y] = (rgb[0], rgb[1], rgb[2], 255)
        sh_out.save(SHINY_DIR / f"{pid:03d}_{local_slug}.png")
        print(f"OK #{pid:03d} {local_slug}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
