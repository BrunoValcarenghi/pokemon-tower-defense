#!/usr/bin/env python3
"""
Download and render 100% authentic Pokémon FireRed (GBA) assets from pret/pokefirered:
- Renders Oak's Lab map directly from original GBA tilesets, metatiles, palettes, and map.bin
  (matching the original FireRed lab scene, WITHOUT Blue/rival, with the 2 Pokédexes on desk).
- Extracts original FireRed Prof. Oak, Red (facing up), Poké Ball (item_ball + ball/poke frames),
  and all original FireRed trainer/NPC overworld sprites.
- Downloads original FireRed route & interior tilesets (general, pallet_town, viridian_forest,
  cave, cerulean_city, seafoam_islands, pokemon_center, mart).
"""

import io
import json
import struct
from pathlib import Path

import requests
from PIL import Image

ROOT_DIR = Path(__file__).resolve().parent.parent
RAW_BASE = "https://raw.githubusercontent.com/pret/pokefirered/master"

ASSETS_RAW = ROOT_DIR / "assets_raw"
UI_DIR = ASSETS_RAW / "ui"
TRAINERS_DIR = ASSETS_RAW / "trainers"
ROUTES_DIR = ASSETS_RAW / "routes"
POKECENTER_DIR = ASSETS_RAW / "interiors" / "pokecenter"
POKEMART_DIR = ASSETS_RAW / "interiors" / "pokemart"
POKEBALL_FRAMES_DIR = UI_DIR / "pokeball_spin_frames"

NUM_TILES_IN_PRIMARY = 640
NUM_METATILES_IN_PRIMARY = 640
NUM_PALS_IN_PRIMARY = 7
NUM_PALS_TOTAL = 13


def build_session() -> requests.Session:
    s = requests.Session()
    s.headers.update({"User-Agent": "PokemonRTD-FireRedImporter/1.0"})
    return s


def fetch_bytes(session: requests.Session, rel_path: str) -> bytes:
    url = f"{RAW_BASE}/{rel_path}"
    r = session.get(url, timeout=25)
    r.raise_for_status()
    return r.content


def parse_jasc_pal(text: str) -> list[tuple[int, int, int, int]]:
    lines = [ln.strip() for ln in text.splitlines() if ln.strip()]
    count = int(lines[2])
    colors: list[tuple[int, int, int, int]] = []
    for i in range(count):
        r, g, b = map(int, lines[3 + i].split()[:3])
        alpha = 0 if i == 0 else 255
        colors.append((r, g, b, alpha))
    while len(colors) < 16:
        colors.append((0, 0, 0, 255))
    return colors


def indexed_png_to_rgba(raw_png: bytes, transparent_index: int = 0) -> Image.Image:
    """Convert an indexed GBA PNG (mode P) to RGBA with palette index 0 transparent."""
    with Image.open(io.BytesIO(raw_png)) as im:
        if im.mode == "P":
            pal = im.getpalette() or []
            w, h = im.size
            idx_data = list(im.getdata())
            rgba = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            out_px = []
            for idx in idx_data:
                if idx == transparent_index:
                    out_px.append((0, 0, 0, 0))
                else:
                    base = idx * 3
                    out_px.append((pal[base], pal[base + 1], pal[base + 2], 255))
            rgba.putdata(out_px)
            return rgba
        return im.convert("RGBA")


def load_tileset_indices(raw_png: bytes) -> tuple[list[list[int]], int]:
    """Decode a GBA 4bpp tiles.png into a list of 8x8 tile index arrays (values 0..15)."""
    with Image.open(io.BytesIO(raw_png)) as im:
        w, h = im.size
        cols = w // 8
        rows = h // 8
        if im.mode == "P":
            px = im.load()
            tiles = []
            for ty in range(rows):
                for tx in range(cols):
                    tile = []
                    for py in range(8):
                        for px_x in range(8):
                            tile.append(px[tx * 8 + px_x, ty * 8 + py] & 0x0F)
                    tiles.append(tile)
            return tiles, len(tiles)
        # Fallback if grayscale/L
        gray = im.convert("L")
        px = gray.load()
        tiles = []
        for ty in range(rows):
            for tx in range(cols):
                tile = []
                for py in range(8):
                    for px_x in range(8):
                        tile.append(round(px[tx * 8 + px_x, ty * 8 + py] / 17.0) & 0x0F)
                tiles.append(tile)
        return tiles, len(tiles)


def parse_metatiles(raw_bin: bytes) -> list[list[int]]:
    """Parse metatiles.bin -> list of metatiles, each having 8 uint16 tile entries."""
    count = len(raw_bin) // 16
    metatiles = []
    for i in range(count):
        entries = list(struct.unpack_from("<8H", raw_bin, i * 16))
        metatiles.append(entries)
    return metatiles


def render_gba_map(
    session: requests.Session,
    primary_name: str,
    secondary_name: str,
    layout_folder: str,
    width: int,
    height: int,
    border_pad_x: int = 1,
    border_pad_y: int = 1,
) -> tuple[Image.Image, dict]:
    """Render an authentic FireRed GBA map from primary/secondary tilesets + map.bin."""
    prim_tiles, _ = load_tileset_indices(fetch_bytes(session, f"data/tilesets/primary/{primary_name}/tiles.png"))
    sec_tiles, _ = load_tileset_indices(fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/tiles.png"))

    prim_meta = parse_metatiles(fetch_bytes(session, f"data/tilesets/primary/{primary_name}/metatiles.bin"))
    sec_meta = parse_metatiles(fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/metatiles.bin"))

    palettes: list[list[tuple[int, int, int, int]]] = []
    for p_idx in range(NUM_PALS_IN_PRIMARY):
        txt = fetch_bytes(session, f"data/tilesets/primary/{primary_name}/palettes/{p_idx:02d}.pal").decode("utf-8")
        palettes.append(parse_jasc_pal(txt))
    for p_idx in range(NUM_PALS_IN_PRIMARY, NUM_PALS_TOTAL):
        txt = fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/palettes/{p_idx:02d}.pal").decode("utf-8")
        palettes.append(parse_jasc_pal(txt))
    while len(palettes) < 16:
        palettes.append([(0, 0, 0, 0)] + [(255, 0, 255, 255)] * 15)

    map_bin = fetch_bytes(session, f"data/layouts/{layout_folder}/map.bin")
    border_bin = fetch_bytes(session, f"data/layouts/{layout_folder}/border.bin")
    border_ids = [struct.unpack_from("<H", border_bin, i * 2)[0] & 0x03FF for i in range(4)]

    total_w = (width + border_pad_x * 2) * 16
    total_h = (height + border_pad_y * 2) * 16
    canvas = Image.new("RGBA", (total_w, total_h), (0, 0, 0, 255))
    cpx = canvas.load()

    def draw_subtile(dst_x: int, dst_y: int, entry: int, opaque_bg: bool) -> None:
        tile_id = entry & 0x03FF
        hflip = bool(entry & 0x0400)
        vflip = bool(entry & 0x0800)
        pal_id = (entry >> 12) & 0x0F

        if tile_id < NUM_TILES_IN_PRIMARY:
            if tile_id >= len(prim_tiles):
                return
            tile = prim_tiles[tile_id]
        else:
            s_id = tile_id - NUM_TILES_IN_PRIMARY
            if s_id >= len(sec_tiles):
                return
            tile = sec_tiles[s_id]

        pal = palettes[pal_id]
        for py in range(8):
            sy = (7 - py) if vflip else py
            for px_x in range(8):
                sx = (7 - px_x) if hflip else px_x
                c_idx = tile[sy * 8 + sx]
                if c_idx == 0 and not opaque_bg:
                    continue
                col = pal[c_idx]
                if c_idx == 0 and opaque_bg:
                    col = (col[0], col[1], col[2], 255)
                cpx[dst_x + px_x, dst_y + py] = col

    def draw_metatile(gx: int, gy: int, metatile_id: int) -> None:
        if metatile_id < NUM_METATILES_IN_PRIMARY:
            if metatile_id >= len(prim_meta):
                return
            entries = prim_meta[metatile_id]
        else:
            s_id = metatile_id - NUM_METATILES_IN_PRIMARY
            if s_id >= len(sec_meta):
                return
            entries = sec_meta[s_id]

        ox = gx * 16
        oy = gy * 16
        # Bottom layer (indices 0..3)
        for sub_idx, (dx, dy) in enumerate([(0, 0), (8, 0), (0, 8), (8, 8)]):
            draw_subtile(ox + dx, oy + dy, entries[sub_idx], opaque_bg=False)
        # Top layer (indices 4..7)
        for sub_idx, (dx, dy) in enumerate([(0, 0), (8, 0), (0, 8), (8, 8)]):
            draw_subtile(ox + dx, oy + dy, entries[4 + sub_idx], opaque_bg=False)

    for my in range(-border_pad_y, height + border_pad_y):
        for mx in range(-border_pad_x, width + border_pad_x):
            if 0 <= mx < width and 0 <= my < height:
                block = struct.unpack_from("<H", map_bin, (my * width + mx) * 2)[0]
                meta_id = block & 0x03FF
            else:
                meta_id = border_ids[(my & 1) * 2 + (mx & 1)]
            draw_metatile(mx + border_pad_x, my + border_pad_y, meta_id)

    info = {
        "width_tiles": width,
        "height_tiles": height,
        "pad_x": border_pad_x,
        "pad_y": border_pad_y,
    }
    return canvas, info


def render_tileset_sheet(
    session: requests.Session,
    primary_name: str,
    secondary_name: str | None,
    dest_path: Path,
    cols: int = 16,
    max_metatiles: int = 256,
) -> None:
    """Render a colored GBA FireRed metatile sheet (16x16 metatiles) ready for GameMaker."""
    prim_tiles, _ = load_tileset_indices(fetch_bytes(session, f"data/tilesets/primary/{primary_name}/tiles.png"))
    prim_meta = parse_metatiles(fetch_bytes(session, f"data/tilesets/primary/{primary_name}/metatiles.bin"))

    palettes = []
    for p_idx in range(NUM_PALS_IN_PRIMARY):
        txt = fetch_bytes(session, f"data/tilesets/primary/{primary_name}/palettes/{p_idx:02d}.pal").decode("utf-8")
        palettes.append(parse_jasc_pal(txt))

    sec_tiles = []
    sec_meta = []
    if secondary_name:
        sec_tiles, _ = load_tileset_indices(fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/tiles.png"))
        sec_meta = parse_metatiles(fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/metatiles.bin"))
        for p_idx in range(NUM_PALS_IN_PRIMARY, NUM_PALS_TOTAL):
            txt = fetch_bytes(session, f"data/tilesets/secondary/{secondary_name}/palettes/{p_idx:02d}.pal").decode("utf-8")
            palettes.append(parse_jasc_pal(txt))
    while len(palettes) < 16:
        palettes.append([(0, 0, 0, 0)] + [(0, 0, 0, 255)] * 15)

    meta_list = sec_meta[:max_metatiles] if secondary_name else prim_meta[:max_metatiles]
    rows = max(1, (len(meta_list) + cols - 1) // cols)
    sheet = Image.new("RGBA", (cols * 16, rows * 16), (0, 0, 0, 0))
    spx = sheet.load()

    for idx, entries in enumerate(meta_list):
        ox = (idx % cols) * 16
        oy = (idx // cols) * 16
        for layer_offset in (0, 4):
            for sub_idx, (dx, dy) in enumerate([(0, 0), (8, 0), (0, 8), (8, 8)]):
                entry = entries[layer_offset + sub_idx]
                tile_id = entry & 0x03FF
                hflip = bool(entry & 0x0400)
                vflip = bool(entry & 0x0800)
                pal_id = (entry >> 12) & 0x0F
                if tile_id < NUM_TILES_IN_PRIMARY:
                    if tile_id >= len(prim_tiles):
                        continue
                    tile = prim_tiles[tile_id]
                else:
                    s_id = tile_id - NUM_TILES_IN_PRIMARY
                    if s_id >= len(sec_tiles):
                        continue
                    tile = sec_tiles[s_id]
                pal = palettes[pal_id]
                for py in range(8):
                    sy = (7 - py) if vflip else py
                    for px_x in range(8):
                        sx = (7 - px_x) if hflip else px_x
                        c_idx = tile[sy * 8 + sx]
                        if c_idx == 0:
                            continue
                        spx[ox + dx + px_x, oy + dy + py] = pal[c_idx]

    dest_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(dest_path, format="PNG", optimize=True)


def build_firered_oaks_lab_and_sprites(session: requests.Session) -> dict:
    UI_DIR.mkdir(parents=True, exist_ok=True)
    TRAINERS_DIR.mkdir(parents=True, exist_ok=True)
    POKEBALL_FRAMES_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Render full Oak's Lab (13x14 tiles, with 1-tile border padding -> 15x16 tiles = 240x256 native GBA)
    lab_full, info = render_gba_map(
        session,
        primary_name="building",
        secondary_name="lab",
        layout_folder="PalletTown_ProfessorOaksLab",
        width=13,
        height=14,
        border_pad_x=1,
        border_pad_y=1,
    )

    # Bake the 2 original FireRed Pokédexes on the lab desk at map coords (4,1) and (5,1)
    pokedex_rgba = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/misc/pokedex.png"))
    for (tx, ty) in [(4, 1), (5, 1)]:
        px_x = (tx + info["pad_x"]) * 16
        px_y = (ty + info["pad_y"]) * 16 - 2
        lab_full.alpha_composite(pokedex_rgba, (px_x, px_y))

    # Frame the scene to match the iconic FireRed Oak's Lab shot in 16:9 at crisp 3x integer scale!
    # 640 / 3 = 213.33 -> crop 214x120 GBA pixels centered horizontally on the 13-tile lab (208px wide)
    # lab X spans [16 .. 224], center = 120 -> crop x=[13 .. 227] (214px), y=[12 .. 132] (120px -> rows -0.25 .. 7.25)
    # Let's check: tile (x,y) in lab maps to native crop coords:
    #   native_x = (x + 1) * 16 - crop_x0
    #   native_y = (y + 1) * 16 - crop_y0
    crop_x0 = 13
    crop_y0 = 14
    crop_w = 214
    crop_h = 120
    lab_cropped = lab_full.crop((crop_x0, crop_y0, crop_x0 + crop_w, crop_y0 + crop_h))
    lab_3x = lab_cropped.resize((crop_w * 3, crop_h * 3), Image.Resampling.NEAREST).crop((0, 0, 640, 360))
    lab_3x.save(UI_DIR / "bg_oak_lab.png", format="PNG", optimize=True)
    lab_full.save(UI_DIR / "bg_oak_lab_full_1x.png", format="PNG", optimize=True)

    # Compute exact screen (640x360) coordinates for every Oak's Lab tile!
    def tile_to_screen(tx: float, ty: float) -> tuple[int, int]:
        nx = (tx + 1) * 16 - crop_x0
        ny = (ty + 1) * 16 - crop_y0
        return (int(round(nx * 3)), int(round(ny * 3)))

    oak_pos = tile_to_screen(6.5, 4.0)      # Oak stands on tile (6,3), bottom-center at (6.5, 4.0)
    red_pos = tile_to_screen(6.5, 5.0)      # Red stands on tile (6,4) facing Oak, NO Rival at (5,4)!
    ball_positions = [
        tile_to_screen(8.5, 4.5),           # Bulbasaur Poké Ball on green table (8,4)
        tile_to_screen(9.5, 4.5),           # Charmander Poké Ball on green table (9,4)
        tile_to_screen(10.5, 4.5),          # Squirtle Poké Ball on green table (10,4)
    ]

    # 2. Extract original FireRed Prof. Oak (16x32 frame 0 = facing down) -> 3x = 48x96
    oak_sheet = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/people/prof_oak.png"))
    oak_down = oak_sheet.crop((0, 0, 16, 32)).resize((48, 96), Image.Resampling.NEAREST)
    oak_down.save(TRAINERS_DIR / "prof_oak.png", format="PNG", optimize=True)

    # 3. Extract original FireRed Red (16x32 frame 1 = facing up toward Oak) -> 3x = 48x96
    red_sheet = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/people/red_normal.png"))
    red_up = red_sheet.crop((16, 0, 32, 32)).resize((48, 96), Image.Resampling.NEAREST)
    red_up.save(TRAINERS_DIR / "player_red.png", format="PNG", optimize=True)

    # 4. Extract original FireRed Poké Ball (item_ball.png 16x16 + interface/ball/poke.png 16x48)
    # Build smooth 6-frame animation from the authentic FireRed 16x16 Poké Ball sprites:
    # Frame 0: resting overworld item_ball.png
    # Frame 1: tilted/rocked left (using exact FireRed item_ball pixels)
    # Frame 2: interface/ball/poke.png frame 0 (closed battle ball)
    # Frame 3: interface/ball/poke.png frame 1 (opening / spinning flash)
    # Frame 4: interface/ball/poke.png frame 2 (open glow)
    # Frame 5: interface/ball/poke.png frame 1 (closing back)
    item_ball = indexed_png_to_rgba(fetch_bytes(session, "graphics/object_events/pics/misc/item_ball.png"))
    ball_anim_sheet = indexed_png_to_rgba(fetch_bytes(session, "graphics/interface/ball/poke.png"))

    ball_f0 = item_ball  # authentic FireRed overworld Poké Ball (16x16)
    ball_f1 = ball_anim_sheet.crop((0, 0, 16, 16))
    ball_f2 = ball_anim_sheet.crop((0, 16, 16, 32))
    ball_f3 = ball_anim_sheet.crop((0, 32, 16, 48))

    # Create 8-frame smooth animation sequence (48x48, 3x nearest upscale of exact FireRed 16x16 sprites!)
    # Clear old frames first
    for old_f in POKEBALL_FRAMES_DIR.glob("*.png"):
        old_f.unlink()

    seq_native = [
        ball_f0,  # 0: idle FireRed table Poké Ball
        ball_f0.transpose(Image.Transpose.FLIP_LEFT_RIGHT),  # 1: subtle mirror rock
        ball_f1,  # 2: battle ball closed
        ball_f2,  # 3: cracking/spinning open
        ball_f3,  # 4: open flash
        ball_f2,  # 5: closing
        ball_f1,  # 6: settled
        ball_f0,  # 7: idle
    ]
    for idx, frm in enumerate(seq_native):
        up = frm.resize((48, 48), Image.Resampling.NEAREST)
        up.save(POKEBALL_FRAMES_DIR / f"pokeball_{idx}.png", format="PNG", optimize=True)
    seq_native[0].resize((48, 48), Image.Resampling.NEAREST).save(UI_DIR / "spr_pokeball.png", format="PNG", optimize=True)

    # 5. Also grab authentic FireRed GBA starter battle sprites (64x64) for crisp FireRed aesthetic!
    # Wait: let's save them as assets_raw/pokemon/firered_starters/ so we can inspect or use them!
    fr_starters_dir = ASSETS_RAW / "pokemon" / "firered_starters"
    fr_starters_dir.mkdir(parents=True, exist_ok=True)
    for pid, slug in [(1, "bulbasaur"), (4, "charmander"), (7, "squirtle")]:
        raw_spr = fetch_bytes(session, f"graphics/pokemon/{slug}/front.png")
        rgba_spr = indexed_png_to_rgba(raw_spr)
        rgba_spr.save(fr_starters_dir / f"{pid:03d}_{slug}.png", format="PNG", optimize=True)

    coords = {
        "oak_pos": oak_pos,
        "red_pos": red_pos,
        "ball_positions": ball_positions,
        "crop": {"x0": crop_x0, "y0": crop_y0, "w": crop_w, "h": crop_h, "scale": 3},
    }
    print("OAK LAB COORDS (640x360):", json.dumps(coords))
    return coords


def download_firered_trainers_and_tilesets(session: requests.Session) -> None:
    # Original FireRed trainer overworld sheets (16x32 frames, transparent RGBA)
    trainer_map = {
        "trainer_blue_rival": "blue.png",
        "trainer_bug_catcher": "bug_catcher.png",
        "trainer_youngster": "youngster.png",
        "trainer_lass": "lass.png",
        "trainer_hiker": "hiker.png",
        "trainer_rocket_grunt": "rocket_m.png",
        "trainer_camper": "camper.png",
        "trainer_picnicker": "picnicker.png",
        "trainer_gambler": "old_man_1.png",
        "trainer_psychic": "boy.png",
        "trainer_biker": "biker.png",
        "trainer_swimmer": "swimmer_m_land.png",
        "trainer_ace_trainer": "cooltrainer_m.png",
        "npc_nurse_joy": "nurse.png",
        "npc_mart_clerk": "clerk.png",
    }

    for out_name, src_file in trainer_map.items():
        try:
            sheet = indexed_png_to_rgba(fetch_bytes(session, f"graphics/object_events/pics/people/{src_file}"))
            # Keep first 3 facing frames (down, up, left) cleanly side-by-side at 3x or native 16x32
            # Save native 16x32 x 3 frames (48x32) so GameMaker imports 3 crisp GBA frames!
            crop3 = sheet.crop((0, 0, min(48, sheet.width), sheet.height))
            crop3.save(TRAINERS_DIR / f"{out_name}.png", format="PNG", optimize=True)
            print(f"  trainer OK: {out_name}.png ({src_file})")
        except Exception as exc:
            print(f"  trainer SKIP {out_name}: {exc}")

    # Original FireRed route & interior tilesets rendered with true GBA palettes!
    tileset_jobs = [
        ("general", None, ROUTES_DIR / "tileset_grassland.png", 320),
        ("general", "viridian_forest", ROUTES_DIR / "tileset_forest.png", 256),
        ("general", "cave", ROUTES_DIR / "tileset_mountain.png", 256),
        ("general", "cerulean_city", ROUTES_DIR / "tileset_urban.png", 256),
        ("general", "pallet_town", ROUTES_DIR / "tileset_coast.png", 256),
        ("general", "seafoam_islands", ROUTES_DIR / "tileset_sea.png", 256),
        ("building", "pokemon_center", POKECENTER_DIR / "pokecenter_tileset.png", 256),
        ("building", "mart", POKEMART_DIR / "pokemart_tileset.png", 256),
    ]
    for prim, sec, dest, max_m in tileset_jobs:
        try:
            render_tileset_sheet(session, prim, sec, dest, cols=16, max_metatiles=max_m)
            print(f"  tileset OK: {dest.relative_to(ROOT_DIR)}")
        except Exception as exc:
            print(f"  tileset SKIP {dest.name}: {exc}")


def main() -> int:
    session = build_session()
    print("Rendering original FireRed Oak's Lab & extracting starter scene sprites...")
    build_firered_oaks_lab_and_sprites(session)
    print("\nDownloading original FireRed trainers & route/interior tilesets...")
    download_firered_trainers_and_tilesets(session)
    print("\nDone! Authentic FireRed assets ready.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
