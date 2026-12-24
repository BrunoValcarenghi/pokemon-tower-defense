#!/usr/bin/env python3
"""
Generate crisp GBA/FireRed-inspired pixel-art sprites for the Starter Selection scene:
- assets_raw/ui/bg_oak_lab.png (640x360, drawn at 320x180 and 2x nearest upscaled)
- assets_raw/ui/spr_pokeball_frames/frame_0..7.png (32x32 x 8 spinning frames)
- assets_raw/trainers/prof_oak.png (64x84, drawn at 32x42 and 2x nearest upscaled)
"""

import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT_DIR = Path(__file__).resolve().parent.parent
UI_DIR = ROOT_DIR / "assets_raw" / "ui"
TRAINERS_DIR = ROOT_DIR / "assets_raw" / "trainers"
POKEBALL_FRAMES_DIR = UI_DIR / "pokeball_spin_frames"


def generate_oak_lab_bg() -> Path:
    w, h = 320, 180
    img = Image.new("RGBA", (w, h), (224, 214, 192, 255))
    d = ImageDraw.Draw(img)

    # Upper wall with soft vertical panel shading
    d.rectangle([0, 0, w - 1, 86], fill=(236, 228, 206, 255))
    for x in range(0, w, 16):
        d.line([(x, 0), (x, 86)], fill=(224, 215, 192, 255), width=1)
    # Wall baseboard & trim
    d.rectangle([0, 82, w - 1, 88], fill=(168, 146, 114, 255))
    d.rectangle([0, 88, w - 1, 90], fill=(118, 96, 70, 255))

    # Wooden laboratory floorboards
    d.rectangle([0, 91, w - 1, h - 1], fill=(208, 178, 134, 255))
    for y in range(91, h, 8):
        tone = (196, 164, 120, 255) if ((y // 8) % 2 == 0) else (214, 184, 140, 255)
        d.rectangle([0, y, w - 1, min(h - 1, y + 7)], fill=tone)
        d.line([(0, y), (w - 1, y)], fill=(170, 138, 98, 255), width=1)
        offset = ((y // 8) % 2) * 20
        for x in range(offset, w, 40):
            d.line([(x, y), (x, min(h - 1, y + 7))], fill=(176, 144, 102, 255), width=1)

    # Soft central lab carpet under table
    d.rectangle([86, 102, 274, 148], fill=(184, 78, 74, 255), outline=(128, 48, 46, 255), width=1)
    d.rectangle([90, 106, 270, 144], fill=(198, 92, 86, 255), outline=(232, 198, 132, 255), width=1)

    # Left Bookshelf
    bx0, by0, bx1, by1 = 12, 14, 72, 86
    d.rectangle([bx0, by0, bx1, by1], fill=(138, 96, 58, 255), outline=(74, 48, 26, 255), width=1)
    d.rectangle([bx0 + 3, by0 + 3, bx1 - 3, by1 - 3], fill=(96, 66, 38, 255))
    book_colors = [
        (196, 72, 68, 255),
        (74, 132, 196, 255),
        (82, 164, 96, 255),
        (218, 176, 72, 255),
        (158, 102, 178, 255),
        (224, 214, 196, 255),
    ]
    for shelf_idx, sy in enumerate([22, 40, 58, 74]):
        d.rectangle([bx0 + 3, sy + 7, bx1 - 3, sy + 9], fill=(154, 108, 66, 255))
        cx = bx0 + 5
        ci = shelf_idx * 2
        while cx < bx1 - 7:
            bw = 4 + ((cx + shelf_idx) % 3)
            bh = 10 + ((cx * 3 + shelf_idx) % 4)
            col = book_colors[ci % len(book_colors)]
            d.rectangle([cx, sy + 7 - bh, min(bx1 - 4, cx + bw - 1), sy + 6], fill=col, outline=(48, 34, 22, 255), width=1)
            cx += bw + 1
            ci += 1

    # Window in center-left wall
    wx0, wy0, wx1, wy1 = 88, 16, 152, 62
    d.rectangle([wx0, wy0, wx1, wy1], fill=(142, 104, 68, 255), outline=(78, 52, 30, 255), width=1)
    d.rectangle([wx0 + 3, wy0 + 3, wx1 - 3, wy1 - 3], fill=(156, 214, 246, 255))
    d.rectangle([wx0 + 3, wy0 + 28, wx1 - 3, wy1 - 3], fill=(122, 192, 114, 255))
    # Fluffy clouds
    d.rectangle([wx0 + 10, wy0 + 10, wx0 + 24, wy0 + 15], fill=(246, 250, 255, 255))
    d.rectangle([wx0 + 34, wy0 + 14, wx0 + 52, wy0 + 19], fill=(246, 250, 255, 255))
    # Window panes
    d.rectangle([wx0 + 31, wy0 + 3, wx0 + 33, wy1 - 3], fill=(142, 104, 68, 255))
    d.rectangle([wx0 + 3, wy0 + 22, wx1 - 3, wy0 + 24], fill=(142, 104, 68, 255))
    # Subtle sunlight glow on floor (alpha-composited)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    od.polygon([(wx0 + 6, 91), (wx1 - 6, 91), (wx1 + 14, 130), (wx0 - 4, 130)], fill=(255, 248, 214, 52))
    img = Image.alpha_composite(img, overlay)
    d = ImageDraw.Draw(img)

    # Kanto Map / Research Poster on center-right wall
    px0, py0, px1, py1 = 170, 18, 232, 58
    d.rectangle([px0, py0, px1, py1], fill=(246, 242, 224, 255), outline=(108, 86, 62, 255), width=1)
    d.rectangle([px0 + 3, py0 + 3, px1 - 3, py1 - 3], fill=(124, 186, 216, 255))
    d.polygon([(px0 + 8, py0 + 28), (px0 + 18, py0 + 12), (px0 + 44, py0 + 10), (px0 + 54, py0 + 26), (px0 + 36, py0 + 34)], fill=(124, 186, 104, 255))
    # Red route dots on map
    for mx, my in [(186, 36), (196, 28), (208, 30), (218, 24)]:
        d.rectangle([mx, my, mx + 2, my + 2], fill=(224, 68, 60, 255))

    # Right Lab Computer Desk & Equipment
    cx0, cy0, cx1, cy1 = 248, 24, 308, 86
    d.rectangle([cx0, cy0 + 26, cx1, cy1], fill=(176, 184, 194, 255), outline=(82, 88, 98, 255), width=1)
    d.rectangle([cx0 + 4, cy0 + 30, cx1 - 4, cy1 - 4], fill=(148, 158, 170, 255))
    # CRT Monitor
    d.rectangle([cx0 + 8, cy0, cx0 + 42, cy0 + 26], fill=(214, 218, 210, 255), outline=(74, 78, 84, 255), width=1)
    d.rectangle([cx0 + 11, cy0 + 3, cx0 + 39, cy0 + 21], fill=(42, 92, 118, 255))
    # Green radar/data lines on monitor
    d.line([(cx0 + 13, cy0 + 14), (cx0 + 20, cy0 + 8), (cx0 + 27, cy0 + 16), (cx0 + 36, cy0 + 7)], fill=(116, 236, 152, 255), width=1)
    d.rectangle([cx0 + 46, cy0 + 10, cx0 + 55, cy0 + 26], fill=(196, 202, 208, 255), outline=(74, 78, 84, 255), width=1)
    d.rectangle([cx0 + 48, cy0 + 14, cx0 + 50, cy0 + 16], fill=(92, 224, 112, 255))
    d.rectangle([cx0 + 52, cy0 + 14, cx0 + 53, cy0 + 16], fill=(232, 84, 72, 255))

    # Iconic Wooden Starter Presentation Table (center-right: x=96..266, y=104..136)
    tx0, ty0, tx1, ty1 = 98, 102, 266, 134
    # Table shadow on carpet (alpha-composited)
    shadow_ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow_ov)
    sd.rectangle([tx0 + 4, ty1 + 2, tx1 + 4, ty1 + 8], fill=(48, 18, 18, 95))
    img = Image.alpha_composite(img, shadow_ov)
    d = ImageDraw.Draw(img)
    # Table legs
    d.rectangle([tx0 + 6, ty1 - 2, tx0 + 14, ty1 + 6], fill=(118, 76, 42, 255), outline=(64, 38, 18, 255), width=1)
    d.rectangle([tx1 - 14, ty1 - 2, tx1 - 6, ty1 + 6], fill=(118, 76, 42, 255), outline=(64, 38, 18, 255), width=1)
    # Table front apron
    d.rectangle([tx0 + 2, ty1 - 8, tx1 - 2, ty1], fill=(142, 92, 52, 255), outline=(64, 38, 18, 255), width=1)
    # Table top
    d.rectangle([tx0, ty0, tx1, ty1 - 6], fill=(194, 138, 82, 255), outline=(76, 46, 22, 255), width=1)
    d.rectangle([tx0 + 2, ty0 + 2, tx1 - 2, ty1 - 9], fill=(214, 160, 100, 255))
    # 3 recessed pads on table where Poké Balls sit
    for pad_x in [132, 182, 232]:
        d.ellipse([pad_x - 14, ty0 + 7, pad_x + 14, ty0 + 20], fill=(162, 112, 64, 255), outline=(124, 80, 42, 255), width=1)
        d.ellipse([pad_x - 10, ty0 + 9, pad_x + 10, ty0 + 18], fill=(178, 126, 74, 255))

    # Decorative potted plant bottom-left corner
    d.rectangle([16, 112, 34, 128], fill=(184, 96, 62, 255), outline=(92, 46, 28, 255), width=1)
    d.ellipse([12, 94, 38, 116], fill=(64, 148, 74, 255), outline=(34, 84, 42, 255), width=1)
    d.ellipse([16, 90, 34, 108], fill=(92, 184, 96, 255))

    # Upscale 2x with NEAREST for crisp 640x360 pixel art
    final_img = img.resize((640, 360), Image.Resampling.NEAREST)
    UI_DIR.mkdir(parents=True, exist_ok=True)
    out_path = UI_DIR / "bg_oak_lab.png"
    final_img.save(out_path, format="PNG", optimize=True)
    return out_path


def generate_pokeball_spin_frames() -> list[Path]:
    """Generate 8 frames of a 32x32 pixel-art Poké Ball spinning smoothly around Y-axis."""
    POKEBALL_FRAMES_DIR.mkdir(parents=True, exist_ok=True)
    paths: list[Path] = []
    size = 32
    cx, cy, r = 15.5, 15.5, 12.5

    for f in range(8):
        img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        px = img.load()
        angle = (f / 8.0) * 2.0 * math.pi
        btn_x = cx + math.sin(angle) * (r * 0.68)
        btn_visible = math.cos(angle) > -0.35
        btn_rx = max(1.5, abs(math.cos(angle)) * 3.8)
        btn_ry = 3.6
        belt_tilt = math.sin(angle) * 0.9

        for y in range(size):
            for x in range(size):
                dx = x - cx
                dy = y - cy
                dist = math.hypot(dx, dy)
                if dist > r + 0.6:
                    continue

                if dist > r - 1.1:
                    px[x, y] = (34, 32, 44, 255)
                    continue

                belt_y = cy + belt_tilt * (dx / r)
                if abs(y - belt_y) <= 1.35:
                    px[x, y] = (38, 36, 48, 255)
                    continue

                # Lighting gradient (top-left light source)
                light = (-dx * 0.45 - dy * 0.55) / r

                if y < belt_y:
                    # Red upper hemisphere
                    if light > 0.35 and dist < r - 3.0 and dx < 1 and dy < -2:
                        col = (252, 134, 124, 255)
                    elif light > 0.0:
                        col = (228, 56, 54, 255)
                    elif light > -0.35:
                        col = (194, 38, 42, 255)
                    else:
                        col = (146, 26, 34, 255)
                else:
                    # White lower hemisphere
                    if light > 0.15:
                        col = (250, 250, 252, 255)
                    elif light > -0.25:
                        col = (228, 232, 240, 255)
                    else:
                        col = (182, 188, 204, 255)

                px[x, y] = col

        # Center button (sweeps across sphere to give authentic 3D spin illusion)
        if btn_visible:
            for y in range(size):
                for x in range(size):
                    dx = x - cx
                    dy = y - cy
                    if math.hypot(dx, dy) > r - 0.6:
                        continue
                    bx = (x - btn_x) / btn_rx
                    by = (y - cy) / btn_ry
                    bdist = math.hypot(bx, by)
                    if bdist <= 1.0:
                        if bdist > 0.68:
                            px[x, y] = (38, 36, 48, 255)
                        elif bdist > 0.36:
                            px[x, y] = (242, 246, 252, 255)
                        else:
                            # Subtle shine on inner button
                            px[x, y] = (212, 224, 240, 255) if (f % 2 == 0) else (255, 255, 255, 255)

        out = POKEBALL_FRAMES_DIR / f"pokeball_{f}.png"
        img.save(out, format="PNG", optimize=True)
        paths.append(out)

    # Also save frame 0 as standard reference sprite
    Image.open(paths[0]).save(UI_DIR / "spr_pokeball.png", format="PNG", optimize=True)
    return paths


def generate_prof_oak() -> Path:
    """Generate a crisp pixel-art Professor Oak sprite (40x56 drawn, 2x upscaled to 80x112)."""
    w, h = 40, 56
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    outline = (36, 32, 40, 255)
    hair_dark = (128, 122, 118, 255)
    hair_mid = (166, 160, 154, 255)
    hair_hi = (196, 192, 186, 255)
    skin = (244, 202, 166, 255)
    skin_shade = (218, 168, 132, 255)
    coat = (242, 244, 248, 255)
    coat_shade = (206, 214, 226, 255)
    shirt = (176, 68, 62, 255)
    shirt_shade = (138, 48, 44, 255)
    pants = (158, 136, 102, 255)
    pants_shade = (124, 104, 76, 255)
    shoe = (86, 58, 42, 255)

    # Hair (spiky classic Oak silhouette)
    d.rectangle([12, 3, 27, 11], fill=hair_mid, outline=outline)
    d.rectangle([10, 6, 29, 14], fill=hair_mid, outline=outline)
    d.rectangle([13, 4, 25, 8], fill=hair_hi)
    d.rectangle([11, 10, 14, 15], fill=hair_dark)
    d.rectangle([25, 10, 28, 15], fill=hair_dark)

    # Head & face
    d.rectangle([13, 9, 26, 21], fill=skin, outline=outline)
    d.rectangle([14, 19, 25, 20], fill=skin_shade)
    # Eyebrows (bushy grey)
    d.rectangle([15, 12, 18, 13], fill=hair_dark)
    d.rectangle([21, 12, 24, 13], fill=hair_dark)
    # Eyes
    d.rectangle([16, 14, 17, 16], fill=outline)
    d.rectangle([22, 14, 23, 16], fill=outline)
    d.point((16, 14), fill=(255, 255, 255, 255))
    d.point((22, 14), fill=(255, 255, 255, 255))
    # Friendly smile
    d.line([(18, 18), (21, 18)], fill=(144, 86, 68, 255))

    # Neck & red collar/shirt
    d.rectangle([17, 21, 22, 23], fill=skin_shade)
    d.rectangle([15, 23, 24, 37], fill=shirt, outline=outline)
    d.rectangle([18, 24, 21, 36], fill=shirt_shade)

    # White lab coat torso + lapels
    d.rectangle([9, 23, 16, 44], fill=coat, outline=outline)
    d.rectangle([23, 23, 30, 44], fill=coat, outline=outline)
    d.rectangle([10, 36, 15, 43], fill=coat_shade)
    d.rectangle([24, 36, 29, 43], fill=coat_shade)
    # Pocket details
    d.rectangle([11, 37, 14, 41], fill=coat, outline=coat_shade)
    d.rectangle([25, 37, 28, 41], fill=coat, outline=coat_shade)

    # Left arm resting, right arm holding a mini Poké Ball
    d.rectangle([6, 25, 10, 38], fill=coat, outline=outline)
    d.rectangle([6, 38, 10, 41], fill=skin, outline=outline)

    d.rectangle([29, 25, 34, 35], fill=coat, outline=outline)
    d.rectangle([30, 34, 35, 38], fill=skin, outline=outline)
    # Mini Poké Ball in hand
    d.ellipse([30, 29, 36, 35], fill=(228, 56, 54, 255), outline=outline)
    d.rectangle([31, 32, 35, 34], fill=(248, 248, 252, 255))
    d.line([(31, 32), (35, 32)], fill=outline)
    d.point((33, 32), fill=(255, 255, 255, 255))

    # Khaki trousers
    d.rectangle([13, 38, 19, 50], fill=pants, outline=outline)
    d.rectangle([20, 38, 26, 50], fill=pants, outline=outline)
    d.rectangle([14, 45, 18, 49], fill=pants_shade)
    d.rectangle([21, 45, 25, 49], fill=pants_shade)

    # Shoes
    d.rectangle([12, 50, 19, 54], fill=shoe, outline=outline)
    d.rectangle([20, 50, 27, 54], fill=shoe, outline=outline)

    final_img = img.resize((80, 112), Image.Resampling.NEAREST)
    TRAINERS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = TRAINERS_DIR / "prof_oak.png"
    final_img.save(out_path, format="PNG", optimize=True)
    return out_path


def main() -> int:
    bg = generate_oak_lab_bg()
    frames = generate_pokeball_spin_frames()
    oak = generate_prof_oak()
    print(f"Created {bg.relative_to(ROOT_DIR)}")
    print(f"Created {len(frames)} Poké Ball spin frames in {POKEBALL_FRAMES_DIR.relative_to(ROOT_DIR)}")
    print(f"Created {oak.relative_to(ROOT_DIR)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
