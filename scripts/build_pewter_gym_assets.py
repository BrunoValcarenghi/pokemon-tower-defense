#!/usr/bin/env python3
"""
Render authentic Pokémon FireRed PewterCity_Gym (480x360), Brock/Camper/GymGuide 1x sprites,
Geodude/Onix/Diglett/Sandshrew icons + front + shiny sprites, TM39 Rock Tomb icon, and Boulder Badge!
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
ITEMS_DIR = ROOT_DIR / "assets_raw" / "ui" / "items"
UI_DIR = ROOT_DIR / "assets_raw" / "ui"
SCRATCH = Path("C:/Users/Bruno/.gemini/antigravity/brain/c90d1ffb-c268-4070-b16b-12419ee5185c/scratch")

GYM_SPECIES = [
    (27, "sandshrew"),
    (50, "diglett"),
    (74, "geodude"),
    (95, "onix"),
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
    for d in (ROUTES_DIR, TRAINERS_DIR, ICONS_DIR, FRONTS_DIR, SHINY_DIR, ITEMS_DIR, UI_DIR):
        d.mkdir(parents=True, exist_ok=True)

    # 1. Authentic PewterCity_Gym (13x16 tiles = 208x256 native 1x) centered on 480x360 black interior frame
    gym_raw, _ = render_gba_map(
        session, "building", "pewter_gym", "PewterCity_Gym", width=13, height=16, border_pad_x=0, border_pad_y=0
    )
    canvas = Image.new("RGBA", (480, 360), (16, 16, 20, 255))
    ox = (480 - gym_raw.width) // 2   # 136
    oy = (360 - gym_raw.height) // 2 + 8  # 60 (leaves top HUD bar clear)
    canvas.alpha_composite(gym_raw, (ox, oy))
    canvas.save(ROUTES_DIR / "bg_pewter_gym_43.png", format="PNG", optimize=True)
    print(f"Saved bg_pewter_gym_43.png (gym at ox={ox}, oy={oy}, size={gym_raw.size})")

    # Save grid preview in scratch
    g = canvas.copy()
    d = ImageDraw.Draw(g)
    for x in range(0, 480, 32):
        d.line([(x, 0), (x, 360)], fill=(255, 0, 0, 110))
        d.text((x + 2, 2), str(x), fill=(255, 255, 0, 255))
    for y in range(0, 360, 32):
        d.line([(0, y), (480, y)], fill=(255, 0, 0, 110))
        d.text((2, y + 2), str(y), fill=(255, 255, 0, 255))
    g.save(SCRATCH / "bg_pewter_gym_43_grid.png")

    # 2. Authentic 1x trainer sprites: Brock, Camper, Gym Guy
    for out_name, src_file in [
        ("brock_1x.png", "brock.png"),
        ("camper_1x.png", "camper.png"),
        ("gym_guy_1x.png", "gym_guy.png"),
    ]:
        sh = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{src_file}"))
        sh.crop((0, 0, 16, 32)).save(TRAINERS_DIR / out_name, format="PNG", optimize=True)
        print("Saved:", out_name)

    # 3. Geodude, Onix, Diglett, Sandshrew (icons + front + shiny!)
    for pid, slug in GYM_SPECIES:
        ic_bytes = fetch_bytes(session, f"graphics/pokemon/{slug}/icon.png")
        ic = transparent_index0(Image.open(BytesIO(ic_bytes)))
        ic.crop((0, 0, 32, 32)).save(ICONS_DIR / f"{pid:03d}_{slug}_f0.png")
        ic.crop((0, 32, 32, 64)).save(ICONS_DIR / f"{pid:03d}_{slug}_f1.png")

        fr_bytes = fetch_bytes(session, f"graphics/pokemon/{slug}/front.png")
        fr_im = Image.open(BytesIO(fr_bytes))
        fr_rgba = transparent_index0(fr_im)
        if fr_rgba.height > 64:
            fr_rgba = fr_rgba.crop((0, 0, 64, 64))
        fr_rgba.save(FRONTS_DIR / f"{pid:03d}_{slug}.png")

        pal = parse_jasc_pal(fetch_bytes(session, f"graphics/pokemon/{slug}/shiny.pal"))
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
        sh_out.save(SHINY_DIR / f"{pid:03d}_{slug}.png")
        print(f"OK #{pid:03d} {slug} (icon + front + shiny)")

    # 4. Authentic TM Rock icon (24x24)
    tm_im = Image.open(BytesIO(fetch_bytes(session, "graphics/items/icons/tm.png")))
    tm_pal = parse_jasc_pal(fetch_bytes(session, "graphics/items/icon_palettes/rock_tm_hm.pal"))
    if tm_im.mode != "P":
        tm_im = tm_im.convert("P")
    tpx = tm_im.load()
    tm_out = Image.new("RGBA", tm_im.size, (0, 0, 0, 0))
    topx = tm_out.load()
    for y in range(tm_im.height):
        for x in range(tm_im.width):
            ci = tpx[x, y] & 0x0F
            if ci != 0:
                rgb = tm_pal[ci]
                topx[x, y] = (rgb[0], rgb[1], rgb[2], 255)
    tm_out.save(ITEMS_DIR / "item_tm_rock.png", format="PNG", optimize=True)
    print("Saved: item_tm_rock.png")

    # 5. Authentic FireRed Boulder Badge (16x16 -> 2x = 32x32 for Trainer Card!)
    bdg_bytes = fetch_bytes(session, "graphics/trainer_card/badges.png")
    bdg_im = transparent_index0(Image.open(BytesIO(bdg_bytes)))
    boulder = bdg_im.crop((0, 0, 16, 16)).resize((32, 32), Image.Resampling.NEAREST)
    boulder.save(UI_DIR / "badge_boulder.png", format="PNG", optimize=True)
    print("Saved: badge_boulder.png")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
