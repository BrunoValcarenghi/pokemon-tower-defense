#!/usr/bin/env python3
"""Import all 15 Mt. Moon backgrounds, 3 cave trainers, and 10 Mt. Moon Pokémon species into GMS2."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from import_to_gamemaker import write_sprite, YYP_PATH, ASSETS_RAW

SPECIES = [
    (35,  "clefairy"),
    (36,  "clefable"),
    (41,  "zubat"),
    (42,  "golbat"),
    (46,  "paras"),
    (47,  "parasect"),
    (81,  "magnemite"),
    (82,  "magneton"),
    (100, "voltorb"),
    (101, "electrode"),
]


def main() -> int:
    added = []

    # 1. 15 Mt. Moon 4:3 backgrounds
    for idx in range(1, 16):
        pad = f"{idx:02d}"
        name = f"spr_bg_mt_moon_{pad}_43"
        src = ASSETS_RAW / "routes" / f"bg_mt_moon_{pad}_43.png"
        write_sprite(name, [src], "Routes", "folders/Sprites/Routes.yy", origin_mode=0)
        added.append((name, f"sprites/{name}/{name}.yy"))

    # 2. 3 Cave trainer sprites
    for name, fname in [
        ("spr_rocket_m_1x",   "rocket_m_1x.png"),
        ("spr_hiker_1x",      "hiker_1x.png"),
        ("spr_super_nerd_1x", "super_nerd_1x.png"),
    ]:
        src = ASSETS_RAW / "trainers" / fname
        write_sprite(name, [src], "Trainers", "folders/Sprites/Trainers.yy", origin_mode=7)
        added.append((name, f"sprites/{name}/{name}.yy"))

    # 3. 10 Mt. Moon Pokémon species (icons + fronts + shinies)
    for pid, slug in SPECIES:
        pad = f"{pid:03d}"
        ic0 = ASSETS_RAW / "pokemon" / "firered_icons" / f"{pad}_{slug}_f0.png"
        ic1 = ASSETS_RAW / "pokemon" / "firered_icons" / f"{pad}_{slug}_f1.png"
        ic_name = f"spr_poke_icon_{pad}"
        write_sprite(ic_name, [ic0, ic1], "Pokemon", "folders/Sprites/Pokemon.yy", origin_mode=4, playback_speed=4.0)
        added.append((ic_name, f"sprites/{ic_name}/{ic_name}.yy"))

        fr = ASSETS_RAW / "pokemon" / "firered_route1" / f"{pad}_{slug}.png"
        fr_name = f"spr_poke_front_{pad}"
        write_sprite(fr_name, [fr], "Pokemon", "folders/Sprites/Pokemon.yy", origin_mode=4)
        added.append((fr_name, f"sprites/{fr_name}/{fr_name}.yy"))

        sh = ASSETS_RAW / "pokemon" / "firered_shiny" / f"{pad}_{slug}.png"
        sh_name = f"spr_poke_shiny_{pad}"
        write_sprite(sh_name, [sh], "Pokemon", "folders/Sprites/Pokemon.yy", origin_mode=4)
        added.append((sh_name, f"sprites/{sh_name}/{sh_name}.yy"))

    # Register new sprites in .yyp
    yyp_text = YYP_PATH.read_text(encoding="utf-8")
    to_insert = [
        (n, p) for (n, p) in added
        if f'"name":"{n}"' not in yyp_text and f'"name": "{n}"' not in yyp_text
    ]
    if to_insert:
        marker = '"resources":['
        alt_marker = '"resources": ['
        idx = yyp_text.find(marker)
        if idx == -1:
            idx = yyp_text.find(alt_marker)
            mlen = len(alt_marker)
        else:
            mlen = len(marker)
        insert_pos = idx + mlen
        entries = "".join(
            f'\n    {{"id":{{"name":"{n}","path":"{p}",}},}},' for (n, p) in to_insert
        )
        yyp_text = yyp_text[:insert_pos] + entries + yyp_text[insert_pos:]
        YYP_PATH.write_text(yyp_text, encoding="utf-8")

    print(f"Imported {len(added)} Mt. Moon sprites ({len(to_insert)} newly registered in .yyp)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
