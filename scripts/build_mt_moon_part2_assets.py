#!/usr/bin/env python3
"""
Slice Mt. Moon B2F finale (mt_moon_16..22), render FireRed Route 4 East -> Cerulean City,
fetch Grimer/Muk/Koffing/Weezing sprites for Super Nerd Miguel, and import all into GMS2.
"""

import sys
from io import BytesIO
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, render_gba_map, parse_jasc_pal
from import_to_gamemaker import write_sprite, YYP_PATH, ASSETS_RAW

ROOT_DIR = Path(__file__).resolve().parent.parent
ROUTES_DIR = ROOT_DIR / "assets_raw" / "routes"
ICONS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_icons"
FRONTS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_route1"
SHINY_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_shiny"
SCRATCH = Path(r"C:\Users\Bruno\.gemini\antigravity\brain\78bb2f6a-79c6-4245-b691-f34f1a1956bc\scratch")

NEW_SPECIES = [
    (88,  "grimer",  "grimer"),
    (89,  "muk",     "muk"),
    (109, "koffing", "koffing"),
    (110, "weezing", "weezing"),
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


def main() -> int:
    session = build_session()
    b2f = Image.open(SCRATCH / "mt_moon_b2f_full.png").convert("RGBA")

    # 1. Crop Mt. Moon 16..22 from B2F
    b2f_slices = [
        ("bg_mt_moon_16_43.png", 288, 224),
        ("bg_mt_moon_17_43.png", 288, 256),
        ("bg_mt_moon_18_43.png", 288, 280),
        ("bg_mt_moon_19_43.png",   0, 280),
        ("bg_mt_moon_20_43.png",   0, 144),
        ("bg_mt_moon_21_43.png",   0,   0),
        ("bg_mt_moon_22_43.png",   0,   0),
    ]
    for fname, x0, y0 in b2f_slices:
        x0 = max(0, min(x0, b2f.width - 480))
        y0 = max(0, min(y0, b2f.height - 360))
        b2f.crop((x0, y0, x0 + 480, y0 + 360)).save(ROUTES_DIR / fname, format="PNG", optimize=True)
    print("Saved 7 Mt. Moon B2F finale slices.")

    # 2. Render FireRed Route 4 (108x20 tiles -> pad_x=2, pad_y=2 => 112x24 = 1792x384px)
    r4, _ = render_gba_map(
        session, "general", "cerulean_city", "Route4", width=108, height=20, border_pad_x=2, border_pad_y=2
    )
    # East grass + trees + dirt path leading into Cerulean City (cols ~58..87 -> x0 = 944, y0 = 16)
    r4_x0 = 944
    r4_sl = r4.crop((r4_x0, 16, r4_x0 + 480, 376))
    r4_sl.save(ROUTES_DIR / "bg_route_04_east_43.png", format="PNG", optimize=True)
    g = r4_sl.copy()
    d = ImageDraw.Draw(g)
    for x in range(0, 480, 32):
        d.line([(x, 0), (x, 360)], fill=(255, 0, 0, 120))
        d.text((x + 2, 2), str(x), fill=(255, 255, 0, 255))
    for y in range(0, 360, 32):
        d.line([(0, y), (480, y)], fill=(255, 0, 0, 120))
        d.text((2, y + 2), str(y), fill=(255, 255, 0, 255))
    g.save(SCRATCH / "grid_bg_route_04_east_43.png")
    print("Saved Route 4 East slice.")

    # 3. Fetch Grimer/Muk/Koffing/Weezing sprites
    for pid, fr_slug, local_slug in NEW_SPECIES:
        ic = transparent_index0(Image.open(BytesIO(fetch_bytes(session, f"graphics/pokemon/{fr_slug}/icon.png"))))
        ic.crop((0, 0, 32, 32)).save(ICONS_DIR / f"{pid:03d}_{local_slug}_f0.png")
        ic.crop((0, 32, 32, 64)).save(ICONS_DIR / f"{pid:03d}_{local_slug}_f1.png")

        fr_im = Image.open(BytesIO(fetch_bytes(session, f"graphics/pokemon/{fr_slug}/front.png")))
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

    # 4. Import all 20 new sprites into GameMaker & register in .yyp
    added = []
    for idx in range(16, 23):
        name = f"spr_bg_mt_moon_{idx:02d}_43"
        write_sprite(name, [ROUTES_DIR / f"bg_mt_moon_{idx:02d}_43.png"], "Routes", "folders/Sprites/Routes.yy", origin_mode=0)
        added.append((name, f"sprites/{name}/{name}.yy"))

    write_sprite("spr_bg_route_04_east_43", [ROUTES_DIR / "bg_route_04_east_43.png"], "Routes", "folders/Sprites/Routes.yy", origin_mode=0)
    added.append(("spr_bg_route_04_east_43", "sprites/spr_bg_route_04_east_43/spr_bg_route_04_east_43.yy"))

    for pid, _, slug in NEW_SPECIES:
        pad = f"{pid:03d}"
        for sname, frames, spd in [
            (f"spr_poke_icon_{pad}",  [ICONS_DIR / f"{pad}_{slug}_f0.png", ICONS_DIR / f"{pad}_{slug}_f1.png"], 4.0),
            (f"spr_poke_front_{pad}", [FRONTS_DIR / f"{pad}_{slug}.png"], 0.0),
            (f"spr_poke_shiny_{pad}", [SHINY_DIR / f"{pad}_{slug}.png"], 0.0),
        ]:
            write_sprite(sname, frames, "Pokemon", "folders/Sprites/Pokemon.yy", origin_mode=4, playback_speed=spd)
            added.append((sname, f"sprites/{sname}/{sname}.yy"))

    yyp_text = YYP_PATH.read_text(encoding="utf-8")
    to_insert = [
        (n, p) for (n, p) in added
        if f'"name":"{n}"' not in yyp_text and f'"name": "{n}"' not in yyp_text
    ]
    if to_insert:
        marker = '"resources":['
        idx = yyp_text.find(marker)
        if idx == -1:
            marker = '"resources": ['
            idx = yyp_text.find(marker)
        insert_pos = idx + len(marker)
        entries = "".join(f'\n    {{"id":{{"name":"{n}","path":"{p}",}},}},' for (n, p) in to_insert)
        yyp_text = yyp_text[:insert_pos] + entries + yyp_text[insert_pos:]
        YYP_PATH.write_text(yyp_text, encoding="utf-8")

    print(f"Imported {len(added)} sprites ({len(to_insert)} newly registered in .yyp)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
