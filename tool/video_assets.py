"""Shared visual helpers for the SEGA-25 promo videos."""

from __future__ import annotations

import math
from pathlib import Path

import qrcode
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONTS = ROOT / "assets" / "fonts"
ICON = ROOT / "web" / "icons" / "Icon-512.png"

W, H = 1080, 1920
GOLD = (214, 169, 74)
GOLD_LIGHT = "#F0C75E"
CREAM = "#F5EFE3"
SAND = "#C9B8A0"


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size)


def background(width: int = W, height: int = H, step: int = 84) -> Image.Image:
    base = Image.new("RGB", (width, height), "#0D0A13")
    draw = ImageDraw.Draw(base, "RGBA")
    for y in range(height):
        t = y / height
        draw.line(
            [(0, y), (width, y)],
            fill=(
                int(13 + (32 - 13) * t),
                int(10 + (20 - 10) * t),
                int(19 + (36 - 19) * t),
                255,
            ),
        )
    for y in range(-40, height + 40, step):
        for x in range(-40, width + 40, step):
            points = [(x, y - 20), (x + 20, y), (x, y + 20), (x - 20, y)]
            draw.line(points + [points[0]], fill=(214, 169, 74, 18), width=2)
    return base


def glow(base: Image.Image, box, alpha: int = 40, blur: int = 90) -> Image.Image:
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).ellipse(box, fill=(214, 169, 74, alpha))
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    return Image.alpha_composite(base.convert("RGBA"), layer).convert("RGB")


def kilim_strip(base: Image.Image, height: int = 22) -> None:
    draw = ImageDraw.Draw(base, "RGBA")
    width, total = base.size
    colors = ["#D6A94A", "#B5572F", "#2E8C86", "#D6A94A"]
    step = 34
    for i, x in enumerate(range(-34, width + 34, step)):
        color = colors[i % len(colors)]
        draw.polygon([(x, 0), (x + step, 0), (x + step / 2, height)], fill=color)
        draw.polygon(
            [(x, total), (x + step, total), (x + step / 2, total - height)],
            fill=color,
        )


def emblem(base: Image.Image, size: int, center_y: int) -> None:
    icon = Image.open(ICON).convert("RGBA").resize((size, size), Image.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size, size], radius=int(size * 0.22), fill=255
    )
    base.paste(icon, ((base.width - size) // 2, center_y), mask)


def text_center(
    draw: ImageDraw.ImageDraw,
    xy,
    text: str,
    fnt: ImageFont.FreeTypeFont,
    fill,
    *,
    anchor: str = "mm",
    stroke: int = 0,
    stroke_fill=None,
) -> None:
    draw.text(
        xy,
        text,
        font=fnt,
        fill=fill,
        anchor=anchor,
        direction="rtl",
        language="ar",
        stroke_width=stroke,
        stroke_fill=stroke_fill,
    )


def wrap(draw: ImageDraw.ImageDraw, text: str, fnt, max_width: int) -> list[str]:
    words = text.split()
    lines: list[str] = []
    current = ""
    for word in words:
        probe = f"{current} {word}".strip()
        width = draw.textlength(probe, font=fnt, direction="rtl", language="ar")
        if width <= max_width or not current:
            current = probe
        else:
            lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def qr_image(url: str, size: int = 360) -> Image.Image:
    qr = qrcode.QRCode(border=2, box_size=12, error_correction=qrcode.constants.ERROR_CORRECT_M)
    qr.add_data(url)
    qr.make(fit=True)
    img = qr.make_image(fill_color="#0D0A13", back_color="#F5EFE3").convert("RGB")
    return img.resize((size, size), Image.NEAREST)


def end_card(headline: str, subtitle: str, path: Path) -> None:
    base = background()
    base = glow(base, [W / 2 - 420, 120, W / 2 + 420, 760], alpha=46)
    kilim_strip(base, 20)
    emblem(base, 250, 150)

    draw = ImageDraw.Draw(base, "RGBA")
    draw.text(
        (W / 2, 480),
        "SEGA-25",
        font=font("ArefRuqaa-Bold.ttf", 120),
        fill=GOLD_LIGHT,
        anchor="mm",
    )
    text_center(draw, (W / 2, 590), "سيجة الصعيد الأصلية", font("Cairo-Black.ttf", 52), CREAM)
    text_center(draw, (W / 2, 668), "لعبة الأجداد… بروح جديدة", font("Cairo-SemiBold.ttf", 34), SAND)

    # CTA button
    btn_w, btn_h = 800, 132
    x0, y0 = (W - btn_w) / 2, 790
    draw.rounded_rectangle(
        [x0, y0, x0 + btn_w, y0 + btn_h],
        radius=btn_h // 2,
        fill=(227, 176, 75, 255),
    )
    text_center(
        draw,
        (W / 2, y0 + btn_h / 2 - 4),
        headline,
        font("Cairo-Black.ttf", 58),
        "#1A1020",
    )

    text_center(draw, (W / 2, 990), subtitle, font("Cairo-SemiBold.ttf", 38), SAND)

    # URL pill
    url = "sega25.web.app"
    pill_w, pill_h = 620, 86
    px, py = (W - pill_w) / 2, 1070
    draw.rounded_rectangle(
        [px, py, px + pill_w, py + pill_h],
        radius=pill_h // 2,
        fill=(214, 169, 74, 26),
        outline=(214, 169, 74, 170),
        width=3,
    )
    draw.text(
        (W / 2, py + pill_h / 2 - 3),
        url,
        font=font("Cairo-Bold.ttf", 44),
        fill="#E8C878",
        anchor="mm",
    )

    # QR code with a caption
    qr = qr_image("https://sega25.web.app", 320)
    qr_box = 380
    qx, qy = (W - qr_box) / 2, 1215
    draw.rounded_rectangle(
        [qx, qy, qx + qr_box, qy + qr_box],
        radius=36,
        fill=(245, 239, 227, 255),
    )
    base.paste(qr, (int(qx + (qr_box - qr.width) / 2), int(qy + (qr_box - qr.height) / 2)))
    text_center(draw, (W / 2, qy + qr_box + 44), "امسح الكود والعب على طول", font("Cairo-Bold.ttf", 32), SAND)
    text_center(draw, (W / 2, 1780), "مجانًا · من غير تسجيل · أندرويد وآيفون", font("Cairo-SemiBold.ttf", 30), "#8F806D")

    base.save(path, optimize=True)
    print("wrote", path)


def hook_overlay(lines: list[tuple[str, str]], path: Path, top: int = 250) -> None:
    """Render a transparent hook card. lines = [(text, color), ...]."""
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img, "RGBA")
    # soft dark band
    band_top = top - 40
    band_h = 90 * len(lines) + 110
    for i in range(band_h):
        t = i / band_h
        alpha = int(190 * math.sin(math.pi * min(max(t, 0), 1)) ** 0.6)
        draw.line([(0, band_top + i), (W, band_top + i)], fill=(9, 7, 14, alpha))

    y = top + 10
    for text, color in lines:
        fnt = font("Cairo-Black.ttf", 78)
        # shrink long lines
        while draw.textlength(text, font=fnt, direction="rtl", language="ar") > W - 130 and fnt.size > 44:
            fnt = font("Cairo-Black.ttf", fnt.size - 4)
        text_center(draw, (W / 2, y), text, fnt, color, stroke=10, stroke_fill=(10, 8, 14, 220))
        y += 100
    img.save(path, optimize=True)
    print("wrote", path)


def brand_pill(path: Path) -> None:
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img, "RGBA")
    text = "SEGA-25"
    fnt = font("Cairo-Bold.ttf", 30)
    tw = draw.textlength(text, font=fnt)
    pad = 26
    w, h = tw + pad * 2, 58
    x, y = 36, 196
    draw.rounded_rectangle(
        [x, y, x + w, y + h], radius=h // 2, fill=(9, 7, 14, 190), outline=(214, 169, 74, 130), width=2
    )
    draw.text((x + w / 2, y + h / 2 - 2), text, font=fnt, fill="#E8C878", anchor="mm")
    img.save(path, optimize=True)
    print("wrote", path)


if __name__ == "__main__":
    out = Path("/tmp/opencode/video_assets")
    out.mkdir(parents=True, exist_ok=True)
    end_card("العب دلوقتي مجانًا", "سيجة الصعيد الأصلية — أونلاين", out / "end-1.png")
    hook_overlay([("لو من الصعيد…", CREAM), ("أكيد لعبت السيجة", GOLD_LIGHT)], out / "hook-test.png")
    brand_pill(out / "brand.png")
