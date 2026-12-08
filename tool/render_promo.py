"""Render vertical promo videos from screen recordings.

Usage:
    python3 tool/render_promo.py plan.json

The plan is a list of videos; every video is a list of segments. See
marketing/videos/plan.json for the shipped timelines.

Requires: ffmpeg (imageio-ffmpeg), Pillow with Raqm, numpy.
"""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

import imageio_ffmpeg
import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from video_assets import W, H, font  # noqa: E402

FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
FPS = 30


def load_overlay(path: str) -> tuple[np.ndarray, np.ndarray]:
    img = Image.open(path).convert("RGBA")
    if img.size != (W, H):
        img = img.resize((W, H), Image.LANCZOS)
    arr = np.asarray(img, dtype=np.uint8)
    return arr[:, :, :3].astype(np.float32), arr[:, :, 3:4].astype(np.float32) / 255.0


def smoothstep(edge0: float, edge1: float, x: float) -> float:
    if edge1 <= edge0:
        return 1.0 if x >= edge1 else 0.0
    t = min(max((x - edge0) / (edge1 - edge0), 0.0), 1.0)
    return t * t * (3 - 2 * t)


def text_overlay(lines, top, path: Path) -> np.ndarray:
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img, "RGBA")
    band_h = 104 * len(lines) + 96
    band_top = top - 44
    for i in range(band_h):
        t = i / band_h
        alpha = int(200 * (np.sin(np.pi * t) ** 0.55))
        draw.line([(0, band_top + i), (W, band_top + i)], fill=(9, 7, 14, alpha))
    y = top + 16
    for text, color in lines:
        fnt = font("Cairo-Black.ttf", 80)
        while (
            draw.textlength(text, font=fnt, direction="rtl", language="ar") > W - 120
            and fnt.size > 42
        ):
            fnt = font("Cairo-Black.ttf", fnt.size - 4)
        draw.text(
            (W / 2, y),
            text,
            font=fnt,
            fill=color,
            anchor="mm",
            direction="rtl",
            language="ar",
            stroke_width=9,
            stroke_fill=(10, 8, 14, 230),
        )
        y += 104
    img.save(path)
    return path


def cta_overlay(path: Path) -> np.ndarray:
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img, "RGBA")
    text = "العب مجانًا: sega25.web.app"
    fnt = font("Cairo-Bold.ttf", 30)
    tw = draw.textlength(text, font=fnt, direction="rtl", language="ar")
    w, h = tw + 72, 66
    x, y = (W - w) / 2, 1655
    draw.rounded_rectangle(
        [x, y, x + w, y + h],
        radius=h // 2,
        fill=(9, 7, 14, 205),
        outline=(214, 169, 74, 150),
        width=2,
    )
    draw.text(
        (W / 2, y + h / 2 - 3),
        text,
        font=fnt,
        fill="#F0C75E",
        anchor="mm",
        direction="rtl",
        language="ar",
    )
    img.save(path)
    return path


def decode_frames(src: Path, start: float, end: float, speed: float, zoom: float, seg_crop=None):
    duration = max(end - start, 0.05)
    out_duration = duration / speed
    filters = [f"setpts=PTS/{speed}", f"fps={FPS}"]
    crop = seg_crop
    if crop:
        cw, ch, cx, cy = crop
        filters.append(f"crop={cw}:{ch}:{cx}:{cy}")
    filters.append(f"scale={W}:{H}:flags=lanczos")
    cmd = [
        FFMPEG,
        "-hide_banner",
        "-loglevel",
        "error",
        "-ss",
        f"{start:.3f}",
        "-t",
        f"{duration:.3f}",
        "-i",
        str(src),
        "-vf",
        ",".join(filters),
        "-f",
        "rawvideo",
        "-pix_fmt",
        "rgb24",
        "pipe:1",
    ]
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, bufsize=10**9)
    frame_bytes = W * H * 3
    total = int(round(out_duration * FPS))
    for i in range(total):
        raw = proc.stdout.read(frame_bytes)
        if len(raw) < frame_bytes:
            break
        frame = np.frombuffer(raw, dtype=np.uint8).reshape(H, W, 3)
        if zoom > 0:
            z = zoom * (i / max(total - 1, 1))
            cw, ch = int(W * (1 - z)), int(H * (1 - z))
            x0, y0 = (W - cw) // 2, (H - ch) // 2
            crop = frame[y0:y0 + ch, x0:x0 + cw]
            frame = np.asarray(
                Image.fromarray(crop).resize((W, H), Image.BILINEAR), dtype=np.uint8
            )
        yield frame
    proc.stdout.close()
    proc.wait(timeout=20)


def encoder(out: Path):
    out.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        FFMPEG,
        "-y",
        "-hide_banner",
        "-loglevel",
        "error",
        "-f",
        "rawvideo",
        "-pix_fmt",
        "rgb24",
        "-s",
        f"{W}x{H}",
        "-r",
        str(FPS),
        "-i",
        "-",
        "-an",
        "-c:v",
        "libx264",
        "-preset",
        "veryfast",
        "-threads",
        "2",
        "-crf",
        "22",
        "-pix_fmt",
        "yuv420p",
        "-movflags",
        "+faststart",
        str(out),
    ]
    return subprocess.Popen(cmd, stdin=subprocess.PIPE, bufsize=10**9)


def blend(frame: np.ndarray, rgb: np.ndarray, alpha: np.ndarray, opacity: float):
    a = alpha * opacity
    if a.max() <= 0.001:
        return frame
    return (frame.astype(np.float32) * (1 - a) + rgb * a).astype(np.uint8)


def render_segment(proc, seg, overlays, cache_dir: Path, seg_index: int, global_time: list[float]):
    src = Path(seg["src"])
    start, end = seg["start"], seg["end"]
    speed = seg.get("speed", 1.0)
    duration = (end - start) / speed
    zoom = seg.get("zoom", 0.0)
    dim = seg.get("dim", 0.0)

    text_layers = []
    for i, block in enumerate(seg.get("texts", [])):
        path = cache_dir / f"s{seg_index}-t{i}.png"
        text_overlay(block["lines"], block.get("top", 250), path)
        text_layers.append((load_overlay(path), block, path))

    count = 0
    for frame in decode_frames(src, start, end, speed, zoom, seg.get("crop")):
        t = count / FPS
        out = frame
        if dim:
            out = (out * (1 - dim)).astype(np.uint8)
        for (rgb, alpha), block, _ in text_layers:
            t0 = block.get("at", 0.0)
            t1 = block.get("until", duration)
            if t0 <= t <= t1:
                fade = smoothstep(t0, t0 + 0.22, t) * (1.0 - smoothstep(t1 - 0.22, t1, t))
                out = blend(out, rgb, alpha, fade)
        if seg.get("cta", True):
            g = global_time[0]
            rgb, alpha = overlays["cta"]
            out = blend(out, rgb, alpha, smoothstep(2.2, 2.7, g))
        if count < 2:
            flash = 0.22 * (1 - count / 2)
            out = (out.astype(np.float32) * (1 - flash) + 245 * flash).astype(np.uint8)
        proc.stdin.write(out.tobytes())
        global_time[0] += 1 / FPS
        count += 1
    return count


def render_image(proc, seg, overlays, cache_dir, seg_index, global_time):
    img = Image.open(seg["image"]).convert("RGB")
    if img.size != (W, H):
        img = img.resize((W, H), Image.LANCZOS)
    base = np.asarray(img, dtype=np.uint8)
    duration = seg.get("duration", 3.0)
    total = int(duration * FPS)
    zoom = seg.get("zoom", 0.04)
    text_layers = []
    for i, block in enumerate(seg.get("texts", [])):
        path = cache_dir / f"i{seg_index}-t{i}.png"
        text_overlay(block["lines"], block.get("top", 250), path)
        text_layers.append((load_overlay(path), block))
    for i in range(total):
        t = i / FPS
        z = zoom * (i / max(total - 1, 1))
        cw, ch = int(W * (1 - z)), int(H * (1 - z))
        x0, y0 = (W - cw) // 2, (H - ch) // 2
        crop = base[y0:y0 + ch, x0:x0 + cw]
        frame = np.asarray(Image.fromarray(crop).resize((W, H), Image.BILINEAR))
        for (rgb, alpha), block in text_layers:
            t0 = block.get("at", 0.0)
            t1 = block.get("until", duration)
            if t0 <= t <= t1:
                fade = smoothstep(t0, t0 + 0.22, t) * (1.0 - smoothstep(t1 - 0.22, t1, t))
                frame = blend(frame, rgb, alpha, fade)
        if seg.get("cta", True):
            g = global_time[0]
            rgb, alpha = overlays["cta"]
            frame = blend(frame, rgb, alpha, smoothstep(2.2, 2.7, g))
        proc.stdin.write(frame.tobytes())
        global_time[0] += 1 / FPS


def render_card(proc, seg, overlays, global_time):
    card = Image.open(seg["card"]).convert("RGB")
    if card.size != (W, H):
        card = card.resize((W, H), Image.LANCZOS)
    base = np.asarray(card, dtype=np.uint8)
    duration = seg.get("duration", 3.0)
    total = int(duration * FPS)
    for i in range(total):
        zoom = seg.get("zoom", 0.02) * (i / max(total - 1, 1))
        cw, ch = int(W * (1 - zoom)), int(H * (1 - zoom))
        x0, y0 = (W - cw) // 2, (H - ch) // 2
        crop = base[y0:y0 + ch, x0:x0 + cw]
        frame = np.asarray(Image.fromarray(crop).resize((W, H), Image.BILINEAR))
        fade = smoothstep(0, 0.35, i / FPS)
        frame = (frame.astype(np.float32) * fade).astype(np.uint8)
        proc.stdin.write(frame.tobytes())
        global_time[0] += 1 / FPS


def render_video(video: dict, workdir: Path) -> Path:
    workdir.mkdir(parents=True, exist_ok=True)
    cta_path = cta_overlay(workdir / "cta.png")
    overlays = {"cta": load_overlay(cta_path)}
    out = Path(video["output"])
    proc = encoder(out)
    global_time = [0.0]
    try:
        for i, seg in enumerate(video["segments"]):
            if "card" in seg:
                render_card(proc, seg, overlays, global_time)
            elif "image" in seg:
                render_image(proc, seg, overlays, workdir, i, global_time)
            else:
                render_segment(proc, seg, overlays, workdir, i, global_time)
    finally:
        proc.stdin.close()
        proc.wait()
    print(f"wrote {out} ({global_time[0]:.1f}s)", flush=True)
    return out


def main(plan_path: str):
    plan = json.loads(Path(plan_path).read_text())
    workdir = Path(tempfile.mkdtemp(prefix="sega25-promo-"))
    for video in plan["videos"]:
        render_video(video, workdir)


if __name__ == "__main__":
    main(sys.argv[1])
