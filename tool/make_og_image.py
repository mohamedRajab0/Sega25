#!/usr/bin/env python3
"""Generate the 1200x630 social preview card for the web build."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "web" / "og-image.png"
ICON = ROOT / "web" / "icons" / "Icon-512.png"
FONTS = ROOT / "assets" / "fonts"

W, H = 1200, 630
GOLD = "#D6A94A"
GOLD_LIGHT = "#F0C75E"

base = Image.new("RGB", (W, H), "#0D0A13")
draw = ImageDraw.Draw(base, "RGBA")

# Vertical background gradient.
for y in range(H):
    t = y / H
    draw.line(
        [(0, y), (W, y)],
        fill=(
            int(13 + (30 - 13) * t),
            int(10 + (19 - 10) * t),
            int(19 + (34 - 19) * t),
            255,
        ),
    )

# Subtle kilim diamond lattice.
for y in range(-40, H + 40, 72):
    for x in range(-40, W + 40, 72):
        points = [(x, y - 18), (x + 18, y), (x, y + 18), (x - 18, y)]
        draw.line(points + [points[0]], fill=(214, 169, 74, 16), width=2)

# Soft glow behind the emblem.
glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
ImageDraw.Draw(glow).ellipse(
    [W / 2 - 290, 20, W / 2 + 290, 400], fill=(214, 169, 74, 34)
)
base = Image.alpha_composite(base.convert("RGBA"), glow.filter(ImageFilter.GaussianBlur(70)))
base = base.convert("RGB")
draw = ImageDraw.Draw(base, "RGBA")

# Top and bottom kilim strips.
def kilim_strip(bottom: bool) -> None:
    colors = ["#D6A94A", "#B5572F", "#2E8C86", "#D6A94A"]
    step = 24
    for i, x in enumerate(range(-24, W + 24, step)):
        color = colors[i % len(colors)]
        if bottom:
            draw.polygon([(x, H), (x + step, H), (x + step / 2, H - 14)], fill=color)
        else:
            draw.polygon([(x, 0), (x + step, 0), (x + step / 2, 14)], fill=color)


kilim_strip(False)
kilim_strip(True)

# App emblem.
size = 196
icon = Image.open(ICON).convert("RGBA").resize((size, size), Image.LANCZOS)
mask = Image.new("L", (size, size), 0)
ImageDraw.Draw(mask).rounded_rectangle([0, 0, size, size], radius=44, fill=255)
base.paste(icon, (W // 2 - size // 2, 44), mask)

# Text.
def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size)


draw.text(
    (W // 2, 292),
    "SEGA-25",
    font=font("ArefRuqaa-Bold.ttf", 104),
    fill=GOLD_LIGHT,
    anchor="mm",
)
draw.text(
    (W // 2, 408),
    "سيجة الصعيد الأصلية",
    font=font("Cairo-Black.ttf", 44),
    fill="#F5EFE3",
    anchor="mm",
    direction="rtl",
    language="ar",
)
draw.text(
    (W // 2, 470),
    "العب أونلاين مجانًا — من غير تسجيل",
    font=font("Cairo-SemiBold.ttf", 30),
    fill="#C9B8A0",
    anchor="mm",
    direction="rtl",
    language="ar",
)

# URL pill.
url = "sega25.web.app"
url_font = font("Cairo-Bold.ttf", 24)
bbox = draw.textbbox((0, 0), url, font=url_font)
pill_w = (bbox[2] - bbox[0]) + 56
pill_h = 50
x0 = W // 2 - pill_w // 2
y0 = 524
draw.rounded_rectangle(
    [x0, y0, x0 + pill_w, y0 + pill_h],
    radius=25,
    fill=(214, 169, 74, 24),
    outline=(214, 169, 74, 150),
    width=2,
)
draw.text(
    (W // 2, y0 + pill_h // 2 - 2),
    url,
    font=url_font,
    fill="#E8C878",
    anchor="mm",
)

base.save(OUT, optimize=True)
print(f"wrote {OUT} ({base.width}x{base.height})")
