#!/usr/bin/env python3
"""Import Route 3 backgrounds, Lass/Youngster trainers, and Route 3 Pokémon sprites into GMS2."""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from import_to_gamemaker import write_sprite, ROOT_DIR, YYP_PATH, ASSETS_RAW

SPECIES = [
    (23, "ekans"),
    (24, "arbok"),
    (29, "nidoran-f"),
    (30, "nidorina"),
    (31, "nidoqueen"),
    (32, "nidoran-m"),
    (33, "nidorino"),
    (34, "nidoking"),
    (39, "jigglypuff"),
    (40, "wigglytuff"),
]


def main() -> int:
    added = []

    # 1. Route 3 4:3 backgrounds
    for p in range(1, 5):
        name = f"spr_bg_route_03_p{p}_43"
        src = ASSETS_RAW / "routes" / f"bg_route_03_p{p}_43.png"
        write_sprite(name, [src], "Routes", "folders/Sprites/Routes.yy", origin_mode=0)
        added.append((name, f"sprites/{name}/{name}.yy"))

    # 2. Lass & Youngster 1x trainer sprites
    for name, fname in [("spr_lass_1x", "lass_1x.png"), ("spr_youngster_1x", "youngster_1x.png")]:
        src = ASSETS_RAW / "trainers" / fname
        write_sprite(name, [src], "Trainers", "folders/Sprites/Trainers.yy", origin_mode=7)
        added.append((name, f"sprites/{name}/{name}.yy"))

    # 3. Route 3 Pokémon icons (2 frames), fronts, and shinies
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

    # Register any new sprites in pokemon-tower-defense.yyp
    yyp_text = YYP_PATH.read_text(encoding="utf-8")
    # GMS2 .yyp has trailing commas; parse cleanly via strip-trailing-comma or line insertion
    existing_names = set()
    for name, path in added:
        if f'"name":"{name}"' in yyp_text or f'"name": "{name}"' in yyp_text:
            existing_names.add(name)

    to_insert = [(n, p) for (n, p) in added if n not in existing_names]
    if to_insert:
        marker = '"resources":['
        alt_marker = '"resources": ['
        idx = yyp_text.find(marker)
        if idx == -1:
            idx = yyp_text.find(alt_marker)
            mlen = len(alt_marker)
        else:
            mlen = len(marker)
        assert idx != -1, "Could not find resources array in .yyp!"
        insert_pos = idx + mlen
        entries = "".join(
            f'\n    {{"id":{{"name":"{n}","path":"{p}",}},}},' for (n, p) in to_insert
        )
        yyp_text = yyp_text[:insert_pos] + entries + yyp_text[insert_pos:]
        YYP_PATH.write_text(yyp_text, encoding="utf-8")

    print(f"Imported {len(added)} sprites ({len(to_insert)} newly registered in .yyp)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
