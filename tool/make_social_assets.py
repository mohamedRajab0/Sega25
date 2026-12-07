#!/usr/bin/env python3
"""Generate SEGA-25 social profile pictures and cover images."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "marketing" / "assets"
ICON = ROOT / "web" / "icons" / "Icon-512.png"
FONTS = ROOT / "assets" / "fonts"

GOLD = (214, 169, 74)
GOLD_LIGHT = "#F0C75E"


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size)


def background(width: int, height: int, step: int = 72) -> Image.Image:
    base = Image.new("RGB", (width, height), "#0D0A13")
    draw = ImageDraw.Draw(base, "RGBA")
    for y in range(height):
        t = y / height
        draw.line(
            [(0, y), (width, y)],
            fill=(
                int(13 + (30 - 13) * t),
                int(10 + (19 - 10) * t),
                int(19 + (34 - 19) * t),
                255,
            ),
        )
    for y in range(-40, height + 40, step):
        for x in range(-40, width + 40, step):
            points = [(x, y - 18), (x + 18, y), (x, y + 18), (x - 18, y)]
            draw.line(points + [points[0]], fill=(214, 169, 74, 16), width=2)
    return base


def add_glow(base: Image.Image, box: list[float], alpha: int = 34) -> Image.Image:
    glow = Image.new("RGBA", base.size, (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(box, fill=(214, 169, 74, alpha))
    glow = glow.filter(ImageFilter.GaussianBlur(70))
    return Image.alpha_composite(base.convert("RGBA"), glow).convert("RGB")


def kilim_strips(base: Image.Image, height: int = 14) -> None:
    draw = ImageDraw.Draw(base, "RGBA")
    width, total = base.size
    colors = ["#D6A94A", "#B5572F", "#2E8C86", "#D6A94A"]
    step = 24
    for i, x in enumerate(range(-24, width + 24, step)):
        color = colors[i % len(colors)]
        draw.polygon([(x, 0), (x + step, 0), (x + step / 2, height)], fill=color)
        draw.polygon(
            [(x, total), (x + step, total), (x + step / 2, total - height)],
            fill=color,
        )


def paste_emblem(
    base: Image.Image, size: int, center_y: int, radius: int | None = None
) -> None:
    icon = Image.open(ICON).convert("RGBA").resize((size, size), Image.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size, size], radius=radius or int(size * 0.22), fill=255
    )
    base.paste(icon, (base.width // 2 - size // 2, center_y), mask)


def add_text(
    base: Image.Image,
    *,
    wordmark_size: int,
    tagline_size: int,
    subline_size: int,
    url_size: int,
    wordmark_y: int,
    tagline_y: int,
    subline_y: int,
    url_y: int,
) -> None:
    draw = ImageDraw.Draw(base, "RGBA")
    center = base.width // 2
    draw.text(
        (center, wordmark_y),
        "SEGA-25",
        font=font("ArefRuqaa-Bold.ttf", wordmark_size),
        fill=GOLD_LIGHT,
        anchor="mm",
    )
    draw.text(
        (center, tagline_y),
        "سيجة الصعيد الأصلية",
        font=font("Cairo-Black.ttf", tagline_size),
        fill="#F5EFE3",
        anchor="mm",
        direction="rtl",
        language="ar",
    )
    draw.text(
        (center, subline_y),
        "العب أونلاين مجانًا — من غير تسجيل",
        font=font("Cairo-SemiBold.ttf", subline_size),
        fill="#C9B8A0",
        anchor="mm",
        direction="rtl",
        language="ar",
    )

    url = "sega25.web.app"
    url_font = font("Cairo-Bold.ttf", url_size)
    bbox = draw.textbbox((0, 0), url, font=url_font)
    pill_w = (bbox[2] - bbox[0]) + 48
    pill_h = url_size + 24
    x0 = center - pill_w // 2
    y0 = url_y - pill_h // 2
    draw.rounded_rectangle(
        [x0, y0, x0 + pill_w, y0 + pill_h],
        radius=pill_h // 2,
        fill=(214, 169, 74, 24),
        outline=(214, 169, 74, 150),
        width=2,
    )
    draw.text(
        (center, y0 + pill_h // 2 - 2),
        url,
        font=url_font,
        fill="#E8C878",
        anchor="mm",
    )


def profile(width: int = 1080, height: int = 1080) -> Image.Image:
    base = background(width, height, step=90)
    base = add_glow(
        base,
        [width / 2 - 340, height / 2 - 340, width / 2 + 340, height / 2 + 340],
        alpha=42,
    )
    paste_emblem(base, size=int(width * 0.68), center_y=int(height * 0.16))
    # Thin gold ring around the icon for a polished profile avatar.
    draw = ImageDraw.Draw(base, "RGBA")
    pad = int(width * 0.04)
    icon_size = int(width * 0.68)
    x0 = width // 2 - icon_size // 2 - pad
    y0 = int(height * 0.16) - pad
    draw.rounded_rectangle(
        [x0, y0, x0 + icon_size + pad * 2, y0 + icon_size + pad * 2],
        radius=int(icon_size * 0.26),
        outline=(214, 169, 74, 110),
        width=3,
    )
    return base


def banner(width: int, height: int, scale: float) -> Image.Image:
    base = background(width, height, step=int(72 * scale))
    base = add_glow(
        base,
        [width / 2 - 300, -120, width / 2 + 300, height * 0.7],
        alpha=34,
    )
    kilim_strips(base, height=max(10, int(14 * scale)))
    paste_emblem(base, size=int(170 * scale), center_y=int(24 * scale))
    add_text(
        base,
        wordmark_size=int(92 * scale),
        tagline_size=int(40 * scale),
        subline_size=int(28 * scale),
        url_size=int(24 * scale),
        wordmark_y=int(245 * scale),
        tagline_y=int(328 * scale),
        subline_y=int(386 * scale),
        url_y=int(442 * scale),
    )
    return base


def main() -> None:
    ASSETS.mkdir(parents=True, exist_ok=True)
    outputs = {
        "profile-1080.png": profile(),
        "tiktok-banner-1500x500.png": banner(1500, 500, 1.0),
        "facebook-cover-1640x624.png": banner(1640, 624, 1.18),
    }
    for name, image in outputs.items():
        path = ASSETS / name
        image.save(path, optimize=True)
        print(f"wrote {path} ({image.width}x{image.height})")


if __name__ == "__main__":
    main()
