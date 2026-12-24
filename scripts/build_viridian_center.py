#!/usr/bin/env python3
"""
Render authentic Pokémon FireRed PokemonCenter_1F (480x360, 2x crisp GBA)
and the 4 Viridian City Pokémon Center NPC sprites at 2x scale (32x64).
"""

import sys
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, indexed_png_to_rgba, render_gba_map

ROOT_DIR = Path(__file__).resolve().parent.parent
INTERIORS_DIR = ROOT_DIR / "assets_raw" / "interiors"
TRAINERS_DIR = ROOT_DIR / "assets_raw" / "trainers"


def main() -> int:
    session = build_session()

    # Check exact layout size from layouts.json
    import json
    layouts = json.loads(fetch_bytes(session, "data/layouts/layouts.json").decode("utf-8"))
    pc_layout = next(l for l in layouts["layouts"] if l["id"] == "LAYOUT_POKEMON_CENTER_1F")
    w = pc_layout["width"]
    h = pc_layout["height"]
    print(f"PokemonCenter_1F: {w}x{h} tiles ({w*16}x{h*16}px)")

    pc_img, _ = render_gba_map(
        session,
        primary_name="building",
        secondary_name="pokemon_center",
        layout_folder="PokemonCenter_1F",
        width=w,
        height=h,
        border_pad_x=2,
        border_pad_y=2,
    )
    # Center the 240x180 native GBA viewport around the map center at 2x -> 480x360!
    pw, ph = pc_img.size
    crop_w, crop_h = 240, 180
    cx0 = max(0, (pw - crop_w) // 2)
    cy0 = max(0, (ph - crop_h) // 2 - 4)
    cropped = pc_img.crop((cx0, cy0, cx0 + crop_w, cy0 + crop_h))
    up = cropped.resize((480, 360), Image.Resampling.NEAREST)

    out_bg = INTERIORS_DIR / "bg_pokecenter_43.png"
    out_bg.parent.mkdir(parents=True, exist_ok=True)
    up.save(out_bg, format="PNG", optimize=True)
    print("Saved:", out_bg.relative_to(ROOT_DIR))

    # Print exact screen coords (inside 480x360 viewport, before +vx=160 offset) for each tile!
    def t2s(tx: float, ty: float) -> tuple[int, int]:
        return (int(round(((tx + 2) * 16 - cx0) * 2)), int(round(((ty + 2) * 16 - cy0) * 2)))

    print("NPC coords inside 480x360 viewport:")
    print("  nurse     (7.5, 3.0) =", t2s(7.5, 3.0))
    print("  red       (7.5, 5.0) =", t2s(7.5, 5.0))
    print("  gentleman (12.5, 6.0) =", t2s(12.5, 6.0))
    print("  boy       (4.5, 8.0) =", t2s(4.5, 8.0))
    print("  youngster (2.5, 4.0) =", t2s(2.5, 4.0))

    # Extract 4 authentic FireRed NPC sprites (16x32 frame 0 facing down -> 2x = 32x64)
    TRAINERS_DIR.mkdir(parents=True, exist_ok=True)
    for out_name, src_file in [
        ("npc_nurse_2x.png", "nurse.png"),
        ("npc_gentleman_2x.png", "gentleman.png"),
        ("npc_boy_2x.png", "boy.png"),
        ("npc_youngster_2x.png", "youngster.png"),
    ]:
        sh = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{src_file}"))
        sp = sh.crop((0, 0, 16, 32)).resize((32, 64), Image.Resampling.NEAREST)
        sp.save(TRAINERS_DIR / out_name, format="PNG", optimize=True)
        print("Saved:", (TRAINERS_DIR / out_name).relative_to(ROOT_DIR))

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
