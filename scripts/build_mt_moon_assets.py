#!/usr/bin/env python3
"""
Render authentic Pokémon FireRed Mt. Moon 1F, B1F, and B2F full maps (with tile grids
for exact 480x360 slicing), plus fetch Team Rocket Grunt, Hiker, Super Nerd 1x sprites
and Mt. Moon Pokémon sprites (Clefairy, Zubat, Paras, Magnemite, Voltorb + evolutions).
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

MT_MOON_SPECIES = [
    (35,  "clefairy",  "clefairy"),
    (36,  "clefable",  "clefable"),
    (41,  "zubat",     "zubat"),
    (42,  "golbat",    "golbat"),
    (46,  "paras",     "paras"),
    (47,  "parasect",  "parasect"),
    (81,  "magnemite", "magnemite"),
    (82,  "magneton",  "magneton"),
    (100, "voltorb",   "voltorb"),
    (101, "electrode", "electrode"),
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


def save_full_with_grid(img: Image.Image, name: str) -> None:
    img.save(SCRATCH / f"{name}.png")
    g = img.copy()
    d = ImageDraw.Draw(g)
    for x in range(0, img.width, 64):
        d.line([(x, 0), (x, img.height)], fill=(255, 0, 0, 130))
        d.text((x + 2, 2), str(x), fill=(255, 255, 0, 255))
    for y in range(0, img.height, 64):
        d.line([(0, y), (img.width, y)], fill=(255, 0, 0, 130))
        d.text((2, y + 2), str(y), fill=(255, 255, 0, 255))
    g.save(SCRATCH / f"grid_{name}.png")
    print(f"Saved {name}: {img.size}")


def main() -> int:
    session = build_session()
    for d in (ROUTES_DIR, TRAINERS_DIR, ICONS_DIR, FRONTS_DIR, SHINY_DIR, SCRATCH):
        d.mkdir(parents=True, exist_ok=True)

    # 1. Load or render Mt. Moon 1F, B1F, B2F
    maps = {}
    for mname, w, h, out_name in [
        ("MtMoon_1F",  48, 40, "mt_moon_1f_full"),
        ("MtMoon_B1F", 49, 40, "mt_moon_b1f_full"),
        ("MtMoon_B2F", 48, 40, "mt_moon_b2f_full"),
    ]:
        cached = SCRATCH / f"{out_name}.png"
        if cached.exists():
            im = Image.open(cached).convert("RGBA")
        else:
            im, _ = render_gba_map(session, "general", "cave", mname, width=w, height=h, border_pad_x=0, border_pad_y=0)
            save_full_with_grid(im, out_name)
        maps[mname] = im

    # Crop all 15 480x360 Mt. Moon slices
    slices = [
        ("bg_mt_moon_01_43.png", "MtMoon_1F",  144, 280),
        ("bg_mt_moon_02_43.png", "MtMoon_1F",  224, 160),
        ("bg_mt_moon_03_43.png", "MtMoon_B1F", 304, 280),
        ("bg_mt_moon_04_43.png", "MtMoon_B2F", 192, 280),
        ("bg_mt_moon_05_43.png", "MtMoon_1F",  288, 224),
        ("bg_mt_moon_06_43.png", "MtMoon_1F",  288, 280),
        ("bg_mt_moon_07_43.png", "MtMoon_1F",  288, 280),
        ("bg_mt_moon_08_43.png", "MtMoon_1F",  288, 144),
        ("bg_mt_moon_09_43.png", "MtMoon_1F",  288,   0),
        ("bg_mt_moon_10_43.png", "MtMoon_1F",  128,  32),
        ("bg_mt_moon_11_43.png", "MtMoon_B1F", 144,   0),
        ("bg_mt_moon_12_43.png", "MtMoon_B2F", 288,   0),
        ("bg_mt_moon_13_43.png", "MtMoon_1F",   64, 144),
        ("bg_mt_moon_14_43.png", "MtMoon_1F",    0,   0),
        ("bg_mt_moon_15_43.png", "MtMoon_B1F",   0,   0),
    ]
    for fname, mkey, x0, y0 in slices:
        src = maps[mkey]
        x0 = max(0, min(x0, src.width - 480))
        y0 = max(0, min(y0, src.height - 360))
        src.crop((x0, y0, x0 + 480, y0 + 360)).save(ROUTES_DIR / fname, format="PNG", optimize=True)
    print(f"Saved {len(slices)} Mt. Moon 480x360 slices.")

    # 2. Fetch Team Rocket Grunt, Hiker, Super Nerd 1x sprites
    for out_name, src_file in [
        ("rocket_m_1x.png",   "rocket_m.png"),
        ("hiker_1x.png",      "hiker.png"),
        ("super_nerd_1x.png", "scientist.png"),
    ]:
        sh = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{src_file}"))
        sh.crop((0, 0, 16, 32)).save(TRAINERS_DIR / out_name, format="PNG", optimize=True)
        print("Saved trainer:", out_name)

    # 3. Fetch Mt. Moon Pokémon icons + fronts + shinies
    for pid, fr_slug, local_slug in MT_MOON_SPECIES:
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
