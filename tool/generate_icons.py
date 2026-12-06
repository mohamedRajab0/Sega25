#!/usr/bin/env python3
"""Generate the Sega 25 icon set from the in-app Sa'idi emblem.

Run from the project root:
    python3 tool/generate_icons.py

Requires Pillow. The master is drawn at 2048px and downsampled with LANCZOS.
"""

from __future__ import annotations

import json
import math
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent

NIGHT = (13, 10, 19)
NIGHT_LIFT = (26, 17, 36)
GOLD = (227, 176, 75)
GOLD_LIGHT = (245, 217, 138)
GOLD_DARK = (169, 123, 37)
CRIMSON = (166, 30, 50)
CRIMSON_LIGHT = (226, 69, 90)
NILE = (30, 111, 115)
NILE_LIGHT = (72, 194, 180)
TERRACOTTA = (184, 92, 56)
PARCHMENT = (243, 228, 200)
WOOD_TOP = (107, 64, 39)
WOOD_MID = (59, 35, 23)
WOOD_BOTTOM = (36, 20, 13)


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def vertical_gradient(size: int) -> Image.Image:
    image = Image.new("RGB", (1, size), NIGHT)
    px = image.load()
    for y in range(size):
        t = y / max(1, size - 1)
        if t < 0.55:
            color = lerp(NIGHT_LIFT, NIGHT, t / 0.55)
        else:
            color = lerp(NIGHT, (7, 5, 12), (t - 0.55) / 0.45)
        px[0, y] = color
    return image.resize((size, size), Image.Resampling.NEAREST)


def radial_glow(size: int, center, radius: int, color, alpha: int) -> Image.Image:
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    steps = 42
    for i in range(steps, 0, -1):
        r = int(radius * i / steps)
        a = int(alpha * (1 - i / steps) ** 1.7)
        draw.ellipse(
            [center[0] - r, center[1] - r, center[0] + r, center[1] + r],
            fill=color + (a,),
        )
    return layer.filter(ImageFilter.GaussianBlur(radius / 18))


def kilim_pattern(size: int, opacity: int = 12) -> Image.Image:
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    step = size // 11
    for row in range(-1, 12):
        for col in range(-1, 12):
            cx = col * step + (step // 2 if row % 2 else 0)
            cy = row * step
            w = step * 0.22
            h = step * 0.22
            draw.polygon(
                [(cx, cy - h), (cx + w, cy), (cx, cy + h), (cx - w, cy)],
                outline=GOLD + (opacity,),
                width=max(1, size // 900),
            )
    return layer


def draw_palm_fan(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float):
    for i in range(9):
        angle = math.pi * 1.04 + i * (math.pi * 0.115)
        tip = (cx + math.cos(angle) * r * 0.78, cy + math.sin(angle) * r * 0.58)
        mid = (cx + math.cos(angle) * r * 0.42, cy + math.sin(angle) * r * 0.30)
        draw.line([(cx, cy - r * 0.06), mid, tip], fill=GOLD + (26,), width=max(2, int(r * 0.035)))
        # small leaflets
        for t in (0.45, 0.62, 0.78):
            px = cx + (tip[0] - cx) * t
            py = cy + (tip[1] - cy) * t
            draw.ellipse(
                [px - r * 0.03, py - r * 0.018, px + r * 0.03, py + r * 0.018],
                fill=NILE_LIGHT + (18,),
            )


def draw_stone(draw: ImageDraw.ImageDraw, center, radius: float, dark, light):
    x, y = center
    draw.ellipse(
        [x - radius, y - radius + radius * 0.22, x + radius, y + radius + radius * 0.22],
        fill=(0, 0, 0, 95),
    )
    # body with a simple radial-ish shading: concentric circles
    steps = 26
    for i in range(steps, 0, -1):
        t = i / steps
        r = radius * t
        color = lerp(light, dark, min(1.0, t * 1.05))
        draw.ellipse([x - r, y - r, x + r, y + r], fill=color)
    draw.ellipse(
        [x - radius, y - radius, x + radius, y + radius],
        outline=(255, 255, 255, 55),
        width=max(1, int(radius * 0.05)),
    )
    draw.ellipse(
        [x - radius * 0.52, y - radius * 0.62, x - radius * 0.12, y - radius * 0.32],
        fill=(255, 255, 255, 125),
    )


def draw_emblem(size: int, safe: float = 1.0) -> Image.Image:
    """Draw the full icon at `size` px. `safe` < 1 leaves a maskable margin."""
    # Work at 2x for smooth edges.
    S = size * 2
    image = vertical_gradient(S).convert("RGBA")
    image.alpha_composite(kilim_pattern(S, opacity=10))
    image.alpha_composite(
        radial_glow(S, (S * 0.78, S * 0.16), int(S * 0.34), GOLD, 34)
    )
    draw = ImageDraw.Draw(image)

    cx = cy = S / 2
    r = (S * 0.47) * safe
    band = r * 0.115

    # Palm fan behind the board.
    draw_palm_fan(draw, cx, cy, r * 0.98)

    # Outer rings.
    draw.ellipse(
        [cx - r, cy - r, cx + r, cy + r],
        fill=(21, 16, 32, 255),
        outline=GOLD_DARK + (255,),
        width=max(2, int(r * 0.035)),
    )
    draw.ellipse(
        [cx - r * 0.94, cy - r * 0.94, cx + r * 0.94, cy + r * 0.94],
        outline=GOLD + (190,),
        width=max(1, int(r * 0.012)),
    )

    # Kilim diamonds around the ring.
    colors = [CRIMSON, GOLD, NILE, TERRACOTTA]
    segments = 24
    for i in range(segments):
        angle = (math.tau / segments) * i
        px = cx + math.cos(angle) * r * 0.93
        py = cy + math.sin(angle) * r * 0.93
        dw = r * 0.040
        dh = r * 0.058
        # rotate a diamond around its center
        points = []
        for ox, oy in ((0, -dh), (dw, 0), (0, dh), (-dw, 0)):
            rx = ox * math.cos(angle + math.pi / 2) - oy * math.sin(angle + math.pi / 2)
            ry = ox * math.sin(angle + math.pi / 2) + oy * math.cos(angle + math.pi / 2)
            points.append((px + rx, py + ry))
        draw.polygon(points, fill=colors[i % len(colors)] + (235,))
    draw.ellipse(
        [cx - r * 0.84, cy - r * 0.84, cx + r * 0.84, cy + r * 0.84],
        outline=GOLD + (150,),
        width=max(1, int(r * 0.012)),
    )

    # Wooden board.
    side = S * 0.57 * safe
    left = cx - side / 2
    top = cy - side / 2
    radius = side * 0.07
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        [left, top + side * 0.03, left + side, top + side + side * 0.03],
        radius=radius,
        fill=(0, 0, 0, 130),
    )
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(side * 0.018)))

    # Wood gradient inside the rounded board.
    board = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    bd = ImageDraw.Draw(board)
    for i in range(90):
        t = i / 89
        color = lerp(WOOD_TOP, WOOD_MID, min(1.0, t * 1.35)) if t < 0.74 else lerp(WOOD_MID, WOOD_BOTTOM, (t - 0.74) / 0.26)
        bd.rectangle([left, top + side * t, left + side, top + side * (t + 1 / 90)], fill=color + (255,))
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [left, top, left + side, top + side], radius=radius, fill=255
    )
    image.paste(board, (0, 0), mask)

    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(
        [left, top, left + side, top + side],
        radius=radius,
        outline=GOLD + (255,),
        width=max(2, int(side * 0.022)),
    )
    draw.rounded_rectangle(
        [left + side * 0.035, top + side * 0.035, left + side * 0.965, top + side * 0.965],
        radius=radius * 0.8,
        outline=GOLD_LIGHT + (110,),
        width=max(1, int(side * 0.004)),
    )

    # 5x5 brass grid.
    inner = side * 0.83
    ix = cx - inner / 2
    iy = cy - inner / 2
    cell = inner / 5
    line_width = max(1, int(side * 0.006))
    for i in range(1, 5):
        x = ix + cell * i
        y = iy + cell * i
        draw.line([(x, iy), (x, iy + inner)], fill=GOLD_LIGHT + (150,), width=line_width)
        draw.line([(ix, y), (ix + inner, y)], fill=GOLD_LIGHT + (150,), width=line_width)
    draw.rounded_rectangle(
        [ix, iy, ix + inner, iy + inner],
        radius=side * 0.03,
        outline=GOLD_LIGHT + (120,),
        width=line_width,
    )

    # Balanced opening stones.
    stone_r = cell * 0.29
    red_cells = [(0, 0), (0, 2), (0, 4), (1, 1), (1, 3)]
    gold_cells = [(4, 0), (4, 2), (4, 4), (3, 1), (3, 3)]
    for row, col in red_cells:
        draw_stone(
            draw,
            (ix + (col + 0.5) * cell, iy + (row + 0.5) * cell),
            stone_r,
            CRIMSON,
            CRIMSON_LIGHT,
        )
    for row, col in gold_cells:
        draw_stone(
            draw,
            (ix + (col + 0.5) * cell, iy + (row + 0.5) * cell),
            stone_r,
            GOLD_DARK,
            GOLD_LIGHT,
        )

    return image.resize((size, size), Image.Resampling.LANCZOS)


def save(image: Image.Image, path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, "PNG", optimize=True)


def main():
    master = draw_emblem(1024, safe=1.0)
    maskable = draw_emblem(1024, safe=0.78)
    mono_master = draw_monochrome(1024, safe=0.78)

    # Web / PWA
    web = ROOT / "web"
    save(master.resize((512, 512), Image.Resampling.LANCZOS), web / "icons/Icon-512.png")
    save(master.resize((192, 192), Image.Resampling.LANCZOS), web / "icons/Icon-192.png")
    save(maskable.resize((512, 512), Image.Resampling.LANCZOS), web / "icons/Icon-maskable-512.png")
    save(maskable.resize((192, 192), Image.Resampling.LANCZOS), web / "icons/Icon-maskable-192.png")
    save(master.resize((64, 64), Image.Resampling.LANCZOS), web / "favicon.png")

    # Android legacy + adaptive layers
    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    foreground_sizes = {
        "mipmap-mdpi": 108,
        "mipmap-hdpi": 162,
        "mipmap-xhdpi": 216,
        "mipmap-xxhdpi": 324,
        "mipmap-xxxhdpi": 432,
    }
    res = ROOT / "android/app/src/main/res"
    for folder, px in android_sizes.items():
        save(master.resize((px, px), Image.Resampling.LANCZOS), res / folder / "ic_launcher.png")
    for folder, px in foreground_sizes.items():
        # Foreground art sits inside the 66% adaptive safe zone.
        save(
            draw_emblem(px, safe=0.66),
            res / folder / "ic_launcher_foreground.png",
        )
        save(
            draw_monochrome(px, safe=0.66),
            res / folder / "ic_launcher_monochrome.png",
        )

    # iOS
    appicon_dir = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    contents = json.loads((appicon_dir / "Contents.json").read_text())
    for entry in contents.get("images", []):
        filename = entry.get("filename")
        size = entry.get("size")
        scale = entry.get("scale")
        if not filename or not size or not scale:
            continue
        base = float(size.split("x")[0])
        factor = float(scale.rstrip("x"))
        px = round(base * factor)
        save(master.resize((px, px), Image.Resampling.LANCZOS), appicon_dir / filename)

    # iOS launch image (opaque, centered emblem on night background)
    launch_dir = ROOT / "ios/Runner/Assets.xcassets/LaunchImage.imageset"
    for name, px in (("LaunchImage.png", 320), ("LaunchImage@2x.png", 640), ("LaunchImage@3x.png", 960)):
        save(master.resize((px, px), Image.Resampling.LANCZOS), launch_dir / name)

    print("Generated web, Android, and iOS icons.")


def draw_monochrome(size: int, safe: float = 1.0) -> Image.Image:
    S = size * 2
    image = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    cx = cy = S / 2
    r = (S * 0.47) * safe
    white = (255, 255, 255, 255)
    draw.ellipse(
        [cx - r, cy - r, cx + r, cy + r],
        outline=white,
        width=max(2, int(r * 0.035)),
    )
    # ring dots
    for i in range(24):
        angle = math.tau * i / 24
        px = cx + math.cos(angle) * r * 0.93
        py = cy + math.sin(angle) * r * 0.93
        d = r * 0.025
        draw.ellipse([px - d, py - d, px + d, py + d], fill=white)
    side = S * 0.57 * safe
    left, top = cx - side / 2, cy - side / 2
    draw.rounded_rectangle(
        [left, top, left + side, top + side],
        radius=side * 0.07,
        outline=white,
        width=max(2, int(side * 0.022)),
    )
    inner = side * 0.83
    ix, iy = cx - inner / 2, cy - inner / 2
    cell = inner / 5
    lw = max(1, int(side * 0.007))
    for i in range(1, 5):
        draw.line([(ix + cell * i, iy), (ix + cell * i, iy + inner)], fill=white, width=lw)
        draw.line([(ix, iy + cell * i), (ix + inner, iy + cell * i)], fill=white, width=lw)
    for row, col in ((0, 0), (0, 2), (0, 4), (1, 1), (1, 3), (4, 0), (4, 2), (4, 4), (3, 1), (3, 3)):
        x = ix + (col + 0.5) * cell
        y = iy + (row + 0.5) * cell
        rr = cell * 0.29
        draw.ellipse([x - rr, y - rr, x + rr, y + rr], fill=white)
    return image.resize((size, size), Image.Resampling.LANCZOS)


if __name__ == "__main__":
    main()
