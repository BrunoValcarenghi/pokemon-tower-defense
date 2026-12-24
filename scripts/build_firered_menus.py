#!/usr/bin/env python3
"""
Render 100% authentic Pokémon FireRed (GBA) Trainer Card, Bag screen, and Item icons
directly from pret/pokefirered at native 240x160 and 2x NEAREST upscaled to 480x320.
"""

import io
import struct
from pathlib import Path
from PIL import Image

import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_firered_assets import build_session, fetch_bytes, indexed_png_to_rgba, parse_jasc_pal
from build_firered_ui import decode_4bpp_tiles_and_palettes, render_tilemap_transparent

ROOT_DIR = Path(__file__).resolve().parent.parent
UI_DIR = ROOT_DIR / "assets_raw" / "ui"
ITEMS_DIR = UI_DIR / "items"


def apply_jasc_pal_to_indexed(raw_png: bytes, pal_text: str) -> Image.Image:
    colors = parse_jasc_pal(pal_text)
    with Image.open(io.BytesIO(raw_png)) as im:
        w, h = im.size
        px = im.load()
        out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        opx = out.load()
        for y in range(h):
            for x in range(w):
                ci = px[x, y] & 0x0F
                if ci != 0:
                    opx[x, y] = colors[ci]
        return out


def build_trainer_card(s) -> None:
    tc_tiles, tc_pals = decode_4bpp_tiles_and_palettes(fetch_bytes(s, "graphics/trainer_card/tiles.png"))
    try:
        green_pal = parse_jasc_pal(fetch_bytes(s, "graphics/trainer_card/silver.pal").decode("utf-8"))
        tc_pals[0] = green_pal
    except Exception:
        pass

    bg_bin = fetch_bytes(s, "graphics/trainer_card/bg.bin")
    front_bin = fetch_bytes(s, "graphics/trainer_card/front.bin")

    # trainer_card tilemaps are 30x20 (1200 bytes) or 32x20 (1280 bytes)
    bg_w = 30 if (len(bg_bin) % 60 == 0 and len(bg_bin) != 1280 and len(bg_bin) != 2048) else 32
    fg_w = 30 if (len(front_bin) % 60 == 0 and len(front_bin) != 1280 and len(front_bin) != 2048) else 32

    c0 = (48, 160, 144, 255)
    base = Image.new("RGBA", (240, 160), c0)
    bg_layer = render_tilemap_transparent(tc_tiles, tc_pals, bg_bin, bg_w, len(bg_bin) // (bg_w * 2), 30, 20)
    fg_layer = render_tilemap_transparent(tc_tiles, tc_pals, front_bin, fg_w, len(front_bin) // (fg_w * 2), 30, 20)

    comp = Image.alpha_composite(Image.alpha_composite(base, bg_layer), fg_layer)
    comp.resize((480, 320), Image.Resampling.NEAREST).save(UI_DIR / "fr_trainer_card.png", format="PNG", optimize=True)
    print(f"Saved: fr_trainer_card.png (bg_w={bg_w}, fg_w={fg_w}, bg_len={len(bg_bin)}, fg_len={len(front_bin)})")

    red_front = indexed_png_to_rgba(fetch_bytes(s, "graphics/trainers/front_pics/red_front_pic.png"))
    red_front.save(UI_DIR / "fr_red_card_pic.png", format="PNG", optimize=True)
    print("Saved: fr_red_card_pic.png")


def build_bag_screen(s) -> None:
    bag_tiles, bag_pals = decode_4bpp_tiles_and_palettes(fetch_bytes(s, "graphics/item_menu/bg.png"))
    bg_bin = fetch_bytes(s, "graphics/item_menu/bg.bin")

    c0 = bag_pals[0][0]
    base = Image.new("RGBA", (240, 160), (c0[0], c0[1], c0[2], 255))
    bg_layer = render_tilemap_transparent(bag_tiles, bag_pals, bg_bin, 32, len(bg_bin) // 64, 30, 20)

    comp = Image.alpha_composite(base, bg_layer)
    comp.resize((480, 320), Image.Resampling.NEAREST).save(UI_DIR / "fr_bag_bg.png", format="PNG", optimize=True)
    print("Saved: fr_bag_bg.png")

    # Authentic FireRed yellow male backpack (graphics/interface/bag_male.png + bag.pal)
    bag_pal_txt = fetch_bytes(s, "graphics/interface/bag.pal").decode("utf-8")
    bag_male_raw = fetch_bytes(s, "graphics/interface/bag_male.png")
    bag_male = apply_jasc_pal_to_indexed(bag_male_raw, bag_pal_txt)
    # bag_male.png is 64x256 (4 vertical 64x64 frames: closed, pocket 1, pocket 2, pocket 3)
    for idx in range(min(4, bag_male.height // 64)):
        frm = bag_male.crop((0, idx * 64, 64, (idx + 1) * 64))
        frm.save(UI_DIR / f"fr_bag_male_{idx}.png", format="PNG", optimize=True)
    print("Saved: fr_bag_male_0..3.png")


def build_item_icons(s) -> None:
    ITEMS_DIR.mkdir(parents=True, exist_ok=True)
    item_specs = [
        ("item_poke_ball", "poke_ball.png", "poke_ball.pal"),
        ("item_great_ball", "great_ball.png", "great_ball.pal"),
        ("item_ultra_ball", "ultra_ball.png", "ultra_ball.pal"),
        ("item_potion", "potion.png", "potion.pal"),
        ("item_super_potion", "potion.png", "super_potion.pal"),
        ("item_revive", "revive.png", "revive.pal"),
        ("item_repel", "repel.png", "repel.pal"),
    ]
    for out_name, icon_file, pal_file in item_specs:
        try:
            raw_ic = fetch_bytes(s, f"graphics/items/icons/{icon_file}")
            pal_txt = fetch_bytes(s, f"graphics/items/icon_palettes/{pal_file}").decode("utf-8")
            img = apply_jasc_pal_to_indexed(raw_ic, pal_txt)
            img.save(ITEMS_DIR / f"{out_name}.png", format="PNG", optimize=True)
            print(f"Saved item icon: {out_name}.png ({img.size})")
        except Exception as exc:
            print(f"Item skip {out_name}: {exc}")


def main() -> int:
    s = build_session()
    UI_DIR.mkdir(parents=True, exist_ok=True)
    build_trainer_card(s)
    build_bag_screen(s)
    build_item_icons(s)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
