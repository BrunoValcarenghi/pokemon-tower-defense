#!/usr/bin/env python3
"""
Render authentic Pokémon FireRed Cerulean Gym, Route 24 (Rival + Nugget Bridge P1/P2),
and Route 25 (P1, P2 Gauntlet, Bill's Sea Cottage), fetch Misty/Swimmer/Picnicker 1x sprites,
fetch Cerulean/Route 24-25 Pokémon sprites (icons + fronts + shinies), and import all into GMS2.
"""

import sys
from io import BytesIO
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, indexed_png_to_rgba, render_gba_map, parse_jasc_pal
from import_to_gamemaker import write_sprite, YYP_PATH

ROOT_DIR = Path(__file__).resolve().parent.parent
ROUTES_DIR = ROOT_DIR / "assets_raw" / "routes"
TRAINERS_DIR = ROOT_DIR / "assets_raw" / "trainers"
ICONS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_icons"
FRONTS_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_route1"
SHINY_DIR = ROOT_DIR / "assets_raw" / "pokemon" / "firered_shiny"
SCRATCH = Path(r"C:\Users\Bruno\.gemini\antigravity\brain\78bb2f6a-79c6-4245-b691-f34f1a1956bc\scratch")

CERULEAN_SPECIES = [
    (60,  "poliwag",   "poliwag"),
    (61,  "poliwhirl", "poliwhirl"),
    (63,  "abra",      "abra"),
    (64,  "kadabra",   "kadabra"),
    (79,  "slowpoke",  "slowpoke"),
    (90,  "shellder",  "shellder"),
    (116, "horsea",    "horsea"),
    (118, "goldeen",   "goldeen"),
    (119, "seaking",   "seaking"),
    (120, "staryu",    "staryu"),
    (121, "starmie",   "starmie"),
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


def save_with_grid(im: Image.Image, name: str) -> Path:
    out = ROUTES_DIR / name
    im.save(out, format="PNG", optimize=True)
    g = im.copy()
    d = ImageDraw.Draw(g)
    for x in range(0, im.width, 32):
        d.line([(x, 0), (x, im.height)], fill=(255, 0, 0, 110))
        d.text((x + 2, 2), str(x), fill=(255, 255, 0, 255))
    for y in range(0, im.height, 32):
        d.line([(0, y), (im.width, y)], fill=(255, 0, 0, 110))
        d.text((2, y + 2), str(y), fill=(255, 255, 0, 255))
    g.save(SCRATCH / f"grid_{name}")
    print("Saved:", name)
    return out


def main() -> int:
    session = build_session()
    for d in (ROUTES_DIR, TRAINERS_DIR, ICONS_DIR, FRONTS_DIR, SHINY_DIR, SCRATCH):
        d.mkdir(parents=True, exist_ok=True)

    # 1. Cerulean Gym (17x20 = 272x320) centered on dark navy 480x360 frame
    gym_raw, _ = render_gba_map(
        session, "building", "cerulean_gym", "CeruleanCity_Gym", width=17, height=20, border_pad_x=0, border_pad_y=0
    )
    gym_bg = Image.new("RGBA", (480, 360), (16, 22, 34, 255))
    gx = (480 - gym_raw.width) // 2  # 104
    gy = (360 - gym_raw.height) // 2 + 8  # 28
    gym_bg.alpha_composite(gym_raw, (gx, gy))
    p_gym = save_with_grid(gym_bg, "bg_cerulean_gym_43.png")

    # 2. Cerulean City North Bridge (Rival Blue encounter, Img 2)
    cer, _ = render_gba_map(
        session, "general", "cerulean_city", "CeruleanCity", width=48, height=40, border_pad_x=0, border_pad_y=0
    )
    # North bridge is around x=200..440, y=0..240 -> crop (160, 0, 640, 360)
    p_rival = save_with_grid(cer.crop((144, 0, 624, 360)), "bg_route_24_rival_43.png")

    # 3. Route 24 (Nugget Bridge P1 South + P2 North, Img 3)
    r24, _ = render_gba_map(
        session, "general", "cerulean_city", "Route24", width=24, height=40, border_pad_x=3, border_pad_y=2
    )
    # r24 is 480 x 704 -> P1 bottom (y=344..704), P2 top (y=0..360)
    p_r24_1 = save_with_grid(r24.crop((0, r24.height - 360, 480, r24.height)), "bg_route_24_p1_43.png")
    p_r24_2 = save_with_grid(r24.crop((0, 0, 480, 360)), "bg_route_24_p2_43.png")

    # 4. Route 25 (72x20 -> pad 2,2 => 1216x384 -> P1 West, P2 Gauntlet, Bill's Cottage)
    r25, _ = render_gba_map(
        session, "general", "cerulean_city", "Route25", width=72, height=20, border_pad_x=2, border_pad_y=2
    )
    p_r25_1 = save_with_grid(r25.crop((0,   16, 480,  376)), "bg_route_25_p1_43.png")
    p_r25_2 = save_with_grid(r25.crop((336, 16, 816,  376)), "bg_route_25_p2_43.png")
    p_bill  = save_with_grid(r25.crop((736, 16, 1216, 376)), "bg_route_25_bill_43.png")

    # 5. Fetch Misty, Swimmer, Picnicker 1x trainer sprites
    trainer_files = [
        ("spr_misty_1x",     "misty_1x.png",     ["misty.png"]),
        ("spr_swimmer_1x",   "swimmer_1x.png",   ["swimmer_m_water.png", "swimmer_m_land.png"]),
        ("spr_picnicker_1x", "picnicker_1x.png", ["picnicker.png"]),
    ]
    trainer_paths = []
    for sname, out_name, candidates in trainer_files:
        for cand in candidates:
            try:
                sh = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{cand}"))
                out_p = TRAINERS_DIR / out_name
                sh.crop((0, 0, 16, 32)).save(out_p, format="PNG", optimize=True)
                trainer_paths.append((sname, out_p))
                print("Saved trainer:", out_name, "from", cand)
                break
            except Exception as e:
                print("Fallback for", cand, e)

    # 6. Fetch Cerulean Pokémon icons + fronts + shinies
    for pid, fr_slug, local_slug in CERULEAN_SPECIES:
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

    # 7. Import all sprites into GameMaker & register in .yyp
    added = []
    for sname, spath in [
        ("spr_bg_cerulean_gym_43", p_gym),
        ("spr_bg_route_24_rival_43", p_rival),
        ("spr_bg_route_24_p1_43", p_r24_1),
        ("spr_bg_route_24_p2_43", p_r24_2),
        ("spr_bg_route_25_p1_43", p_r25_1),
        ("spr_bg_route_25_p2_43", p_r25_2),
        ("spr_bg_route_25_bill_43", p_bill),
    ]:
        write_sprite(sname, [spath], "Routes", "folders/Sprites/Routes.yy", origin_mode=0)
        added.append((sname, f"sprites/{sname}/{sname}.yy"))

    for sname, spath in trainer_paths:
        write_sprite(sname, [spath], "Trainers", "folders/Sprites/Trainers.yy", origin_mode=7)
        added.append((sname, f"sprites/{sname}/{sname}.yy"))

    for pid, _, slug in CERULEAN_SPECIES:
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
        pos = idx + len(marker)
        entries = "".join(f'\n    {{"id":{{"name":"{n}","path":"{p}",}},}},' for (n, p) in to_insert)
        yyp_text = yyp_text[:pos] + entries + yyp_text[pos:]
        YYP_PATH.write_text(yyp_text, encoding="utf-8")

    print(f"Imported {len(added)} Cerulean sprites ({len(to_insert)} newly registered in .yyp)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
