#!/usr/bin/env python3
"""
Generate identifiable pixel-art placeholder PNGs into assets_raw/placeholders/
based on datafiles/world/assets_manifest.json.
"""

import json
from pathlib import Path
from PIL import Image, ImageDraw

ROOT_DIR = Path(__file__).resolve().parent.parent
MANIFEST_PATH = ROOT_DIR / "datafiles" / "world" / "assets_manifest.json"
PLACEHOLDERS_DIR = ROOT_DIR / "assets_raw" / "placeholders"

CATEGORY_COLORS = {
    "routes": ((76, 153, 76, 255), (42, 92, 42, 255)),
    "pokecenter": ((220, 92, 92, 255), (140, 40, 40, 255)),
    "pokemart": ((72, 132, 214, 255), (36, 74, 140, 255)),
    "trainers": ((214, 152, 64, 255), (132, 82, 24, 255)),
    "ui": ((118, 92, 184, 255), (62, 44, 114, 255)),
}


def make_placeholder(
    dest: Path,
    label: str,
    width: int,
    height: int,
    frames: int,
    tile_size: int,
    colors: tuple[tuple[int, int, int, int], tuple[int, int, int, int]],
) -> None:
    total_w = width * max(1, frames)
    total_h = height
    fill_color, border_color = colors

    img = Image.new("RGBA", (total_w, total_h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    for f in range(max(1, frames)):
        x0 = f * width
        x1 = x0 + width - 1
        y0 = 0
        y1 = height - 1

        shade_delta = (f % 2) * 14
        frame_fill = (
            max(0, fill_color[0] - shade_delta),
            max(0, fill_color[1] - shade_delta),
            max(0, fill_color[2] - shade_delta),
            255,
        )
        draw.rectangle([x0, y0, x1, y1], fill=frame_fill, outline=border_color, width=1)

        if tile_size >= 8 and width >= tile_size * 2:
            for gx in range(x0 + tile_size, x1, tile_size):
                draw.line([(gx, y0), (gx, y1)], fill=(255, 255, 255, 55), width=1)
            for gy in range(y0 + tile_size, y1, tile_size):
                draw.line([(x0, gy), (x1, gy)], fill=(255, 255, 255, 55), width=1)

        if width >= 24 and height >= 16:
            tag = f"{label}" if frames == 1 else f"{label} f{f}"
            draw.text((x0 + 3, y0 + 2), tag[: max(4, width // 6)], fill=(255, 255, 255, 245))

    dest.parent.mkdir(parents=True, exist_ok=True)
    img.save(dest, format="PNG", optimize=True)


def main() -> int:
    with MANIFEST_PATH.open("r", encoding="utf-8") as fh:
        manifest = json.load(fh)

    PLACEHOLDERS_DIR.mkdir(parents=True, exist_ok=True)
    generated = 0

    for ts in manifest.get("route_tilesets", []):
        w, h = ts["resolution"]
        dest = PLACEHOLDERS_DIR / "routes" / f"{ts['id']}.png"
        make_placeholder(dest, ts["id"], w, h, ts.get("frames", 1), ts.get("tile_size", 16), CATEGORY_COLORS["routes"])
        generated += 1

    for room_key, items in manifest.get("interiors", {}).items():
        colors = CATEGORY_COLORS.get(room_key, CATEGORY_COLORS["ui"])
        for item in items:
            w, h = item["resolution"]
            dest = PLACEHOLDERS_DIR / "interiors" / room_key / f"{item['id']}.png"
            make_placeholder(dest, item["id"], w, h, item.get("frames", 1), item.get("tile_size", 16), colors)
            generated += 1

    for trainer in manifest.get("trainers", []):
        w, h = trainer["resolution"]
        dest = PLACEHOLDERS_DIR / "trainers" / f"{trainer['id']}.png"
        make_placeholder(dest, trainer["id"], w, h, trainer.get("frames", 1), 16, CATEGORY_COLORS["trainers"])
        generated += 1

    for ui_el in manifest.get("ui", []):
        w, h = ui_el["resolution"]
        dest = PLACEHOLDERS_DIR / "ui" / f"{ui_el['id']}.png"
        make_placeholder(dest, ui_el["id"], w, h, ui_el.get("frames", 1), ui_el.get("tile_size", 8), CATEGORY_COLORS["ui"])
        generated += 1

    print(f"Generated {generated} placeholder PNG sprites in {PLACEHOLDERS_DIR.relative_to(ROOT_DIR)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
