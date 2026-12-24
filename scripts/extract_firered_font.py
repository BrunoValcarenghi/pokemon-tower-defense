#!/usr/bin/env python3
"""
Extract the authentic Pokémon FireRed (GBA) bitmap font from pret/pokefirered
(graphics/fonts/latin_normal.png + charmap.txt) into individual per-glyph PNG frames
for GameMaker's font_add_sprite_ext().
"""

import io
import json
from pathlib import Path

import requests
from PIL import Image, ImageDraw

ROOT_DIR = Path(__file__).resolve().parent.parent
RAW_BASE = "https://raw.githubusercontent.com/pret/pokefirered/master"
FONT_OUT_DIR = ROOT_DIR / "assets_raw" / "ui" / "font_gba_frames"

# Clean ordered character map supported in Portuguese + UI
CHAR_ORDER = (
    " !#$%&'()*+,-./"
    "0123456789:;<=>?"
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_|"
    "abcdefghijklmnopqrstuvwxyz"
    "ÁÀÂÃÇÉÊÍÓÔÕÚáàâãçéêíóôõú♂♀"
)

# Exact GBA 1px pixel glyphs for the few UI symbols absent from FireRed's charmap
CUSTOM_GLYPHS: dict[str, list[str]] = {
    "#": [
        " . . ",
        "#####",
        " . . ",
        "#####",
        " . . ",
    ],
    "[": [
        "###",
        "#  ",
        "#  ",
        "#  ",
        "#  ",
        "#  ",
        "#  ",
        "###",
    ],
    "]": [
        "###",
        "  #",
        "  #",
        "  #",
        "  #",
        "  #",
        "  #",
        "###",
    ],
    "|": [
        "#",
        "#",
        "#",
        "#",
        "#",
        "#",
        "#",
        "#",
    ],
    "_": [
        "     ",
        "     ",
        "     ",
        "     ",
        "     ",
        "     ",
        "     ",
        "#####",
    ],
    ">": [
        "#   ",
        "##  ",
        "### ",
        "####",
        "### ",
        "##  ",
        "#   ",
    ],
    "<": [
        "   #",
        "  ##",
        " ###",
        "####",
        " ###",
        "  ##",
        "   #",
    ],
    "*": [
        "  #  ",
        "# # #",
        " ### ",
        "# # #",
        "  #  ",
    ],
    "'": [
        "#",
        "#",
        "#",
    ],
    "$": [
        "  #  ",
        " ####",
        "# #  ",
        " ### ",
        "  # #",
        "#### ",
        "  #  ",
    ],
}

TILDE_PATTERN = [
    " ## #",
    "#  ##",
]


def parse_charmap(text: str) -> dict[str, int]:
    mapping: dict[str, int] = {}
    for line in text.splitlines():
        line = line.strip()
        if line.startswith("'") and "=" in line:
            lhs, rhs = line.split("=", 1)
            lhs = lhs.strip()
            rhs_tok = rhs.strip().split()[0]
            if len(lhs) >= 3 and lhs[0] == "'" and lhs[-1] == "'" and len(rhs_tok) <= 2:
                ch = lhs[1:-1]
                try:
                    mapping[ch] = int(rhs_tok, 16)
                except ValueError:
                    pass
    return mapping


def extract_glyph_from_sheet(sheet: Image.Image, code: int, cell_w: int = 10, cell_h: int = 14) -> Image.Image:
    """Extract a single FireRed glyph (16x16 cell in latin_normal.png) into cell_w x cell_h RGBA (pure white fg)."""
    gx = (code % 16) * 16
    gy = (code // 16) * 16
    src = sheet.crop((gx, gy, gx + 16, gy + 16))
    spx = src.load()

    out = Image.new("RGBA", (cell_w, cell_h), (0, 0, 0, 0))
    opx = out.load()

    # In latin_normal.png: uppercase sits at y=3..10, accents y=1..10, descenders y=5..13.
    # Shift up by 1 pixel so accents fit at y=0..9 and descenders fit at y=4..12 inside 14px height!
    xs = [x for y in range(16) for x in range(16) if spx[x, y] == 1]
    if not xs:
        return out

    min_x = min(xs)
    for y in range(16):
        dy = y - 1
        if not (0 <= dy < cell_h):
            continue
        for x in range(16):
            if spx[x, y] == 1:
                dx = x - min_x
                if 0 <= dx < cell_w:
                    opx[dx, dy] = (255, 255, 255, 255)
    return out


def render_custom_glyph(ch: str, cell_w: int = 10, cell_h: int = 14) -> Image.Image:
    out = Image.new("RGBA", (cell_w, cell_h), (0, 0, 0, 0))
    opx = out.load()
    pat = CUSTOM_GLYPHS[ch]
    y_off = 2 if ch != "'" else 2
    if ch in ("#", "*", "$"):
        y_off = 3
    for ry, row in enumerate(pat):
        for rx, c in enumerate(row):
            if c in ("#", ".") and rx < cell_w and (y_off + ry) < cell_h:
                opx[rx, y_off + ry] = (255, 255, 255, 255)
    return out


def compose_tilde_glyph(base_img: Image.Image, is_lower: bool) -> Image.Image:
    out = base_img.copy()
    opx = out.load()
    # Find horizontal bounds of base letter
    xs = [x for y in range(out.height) for x in range(out.width) if opx[x, y][3] > 0]
    ys = [y for y in range(out.height) for x in range(out.width) if opx[x, y][3] > 0]
    if not xs:
        return out
    x0 = max(0, (min(xs) + max(xs) - 4) // 2)
    y0 = max(0, min(ys) - 3) if is_lower else 0
    for ry, row in enumerate(TILDE_PATTERN):
        for rx, c in enumerate(row):
            if c == "#" and (x0 + rx) < out.width and (y0 + ry) < out.height:
                opx[x0 + rx, y0 + ry] = (255, 255, 255, 255)
    return out


def main() -> int:
    s = requests.Session()
    s.headers.update({"User-Agent": "PokemonRTD-FontExtractor/1.0"})

    raw_png = s.get(f"{RAW_BASE}/graphics/fonts/latin_normal.png", timeout=20).content
    charmap_txt = s.get(f"{RAW_BASE}/charmap.txt", timeout=20).text

    sheet = Image.open(io.BytesIO(raw_png))
    cmap = parse_charmap(charmap_txt)

    FONT_OUT_DIR.mkdir(parents=True, exist_ok=True)
    for old in FONT_OUT_DIR.glob("*.png"):
        old.unlink()

    tilde_bases = {"Ã": ("A", False), "Õ": ("O", False), "ã": ("a", True), "õ": ("o", True)}
    special_codes = {"♂": 0xB5, "♀": 0xB6}

    FONT_2X_DIR = ROOT_DIR / "assets_raw" / "ui" / "font_gba_2x_frames"
    FONT_2X_DIR.mkdir(parents=True, exist_ok=True)
    for old in FONT_2X_DIR.glob("*.png"):
        old.unlink()

    glyph_imgs: list[Image.Image] = []
    for idx, ch in enumerate(CHAR_ORDER):
        if ch == " ":
            g = Image.new("RGBA", (10, 14), (0, 0, 0, 0))
            gpx = g.load()
            gpx[0, 0] = (255, 255, 255, 1)
            gpx[3, 0] = (255, 255, 255, 1)
        elif ch in special_codes:
            g = extract_glyph_from_sheet(sheet, special_codes[ch])
        elif ch in tilde_bases:
            base_ch, is_low = tilde_bases[ch]
            base_g = extract_glyph_from_sheet(sheet, cmap[base_ch])
            g = compose_tilde_glyph(base_g, is_lower=is_low)
        elif ch in CUSTOM_GLYPHS:
            g = render_custom_glyph(ch)
        elif ch in cmap:
            g = extract_glyph_from_sheet(sheet, cmap[ch])
        else:
            g = Image.new("RGBA", (10, 14), (0, 0, 0, 0))

        g.save(FONT_OUT_DIR / f"glyph_{idx:03d}.png", format="PNG", optimize=True)
        g2x = g.resize((20, 28), Image.Resampling.NEAREST)
        g2x.save(FONT_2X_DIR / f"glyph_{idx:03d}.png", format="PNG", optimize=True)
        glyph_imgs.append(g)

    meta = {
        "charmap": CHAR_ORDER,
        "count": len(CHAR_ORDER),
        "cell_w": 10,
        "cell_h": 14,
    }
    (FONT_OUT_DIR / "font_meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")

    # Render a quick preview strip in scratch to visually inspect our extracted GBA FireRed font!
    scratch = Path(r"C:\Users\Bruno\.gemini\antigravity\brain\c90d1ffb-c268-4070-b16b-12419ee5185c\scratch")
    scratch.mkdir(parents=True, exist_ok=True)
    prev = Image.new("RGBA", (420, 96), (248, 246, 236, 255))
    lines = [
        "PROF. CARVALHO: Escolha seu Pokémon inicial!",
        "#004 CHARMANDER  |  FOGO  |  CUSTO 75",
        "Iniciar jornada na Rota 1 com CHARMANDER?",
        "> SIM, ESCOLHER!    NÃO, VOLTAR",
        "[Setas/Mouse] Navegar  [Z] Confirmar  [X] Voltar",
    ]
    for li, line in enumerate(lines):
        cx = 10
        cy = 8 + li * 17
        for ch in line:
            if ch == " ":
                cx += 4
                continue
            pos = CHAR_ORDER.find(ch)
            if pos < 0:
                continue
            g = glyph_imgs[pos]
            bbox = g.getbbox()
            if not bbox:
                cx += 4
                continue
            # Shadow + dark GBA ink
            sh = Image.new("RGBA", g.size, (0, 0, 0, 0))
            fg = Image.new("RGBA", g.size, (0, 0, 0, 0))
            gpx, spx, fpx = g.load(), sh.load(), fg.load()
            for y in range(g.height):
                for x in range(g.width):
                    if gpx[x, y][3] > 0:
                        spx[x, y] = (204, 200, 192, 255)
                        fpx[x, y] = (64, 64, 72, 255)
            prev.alpha_composite(sh, (cx + 1, cy + 1))
            prev.alpha_composite(fg, (cx, cy))
            cx += (bbox[2] - bbox[0]) + 1
    prev_2x = prev.resize((prev.width * 2, prev.height * 2), Image.Resampling.NEAREST)
    prev_2x.save(scratch / "font_preview.png")

    print(f"Extracted {len(CHAR_ORDER)} original FireRed GBA glyphs to {FONT_OUT_DIR.relative_to(ROOT_DIR)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
