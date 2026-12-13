"""Cuts the interface pictures drawn by Gemini (see GEMINI_UI_PROMPT.md)
into the game's UI assets in assets/images/ui/.

The five pictures are read from images/arayuz/ in the order they were
saved: background, logo, buttons, panels, icons. The sheets have a flat
magenta background; each piece is cut out with a soft edge and saved as a
WebP with transparency, named as in SHEETS.

Run with Blender's Python (for its image reading and writing):
    blender -b --factory-startup --python-exit-code 1 -P tool/ui/import_ui.py
"""

import os
import sys
from collections import deque

import bpy
import numpy as np

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
SOURCE = os.path.join(ROOT, "images", "arayuz")
OUT = os.path.join(ROOT, "assets", "images", "ui")
KEY = np.array([1.0, 0.0, 1.0], np.float32)  # Magenta.
WEBP_QUALITY = 90
# Pieces closer than this (px) are one piece.
JOIN = 24
# Longest side of the background as shipped, px.
BACKGROUND_HEIGHT = 1920

SHEETS = {
    "logo": ["logo"],
    "buttons": [
        "button_green", "button_orange", "button_blue",
        "round_wood", "round_green", "counter",
    ],
    "panels": ["panel", "ribbon", "shelf", "medallion"],
    "icons": [
        "icon_settings", "icon_pause", "icon_back", "icon_hint",
        "icon_sound", "icon_music", "icon_vibration", "icon_coin",
        "icon_star", "icon_star_empty", "icon_bolt", "icon_flame",
        "icon_gift", "icon_check", "icon_home", "icon_replay",
    ],
}


def load(path):
    image = bpy.data.images.load(path)
    w, h = image.size
    pixels = np.array(image.pixels[:], np.float32).reshape(h, w, 4)[::-1]
    bpy.data.images.remove(image)
    return pixels[..., :3]


def save(path, rgba):
    h, w = rgba.shape[:2]
    opaque = rgba.shape[2] == 3
    if opaque:
        rgba = np.concatenate([rgba, np.ones((h, w, 1), np.float32)], 2)
    image = bpy.data.images.new("out", w, h, alpha=True)
    image.pixels = rgba[::-1].ravel()
    scene = bpy.context.scene
    settings = scene.render.image_settings
    settings.file_format = "WEBP"
    settings.color_mode = "RGB" if opaque else "RGBA"
    settings.quality = WEBP_QUALITY
    image.save_render(path, scene=scene)
    bpy.data.images.remove(image)


def resized(rgb, width, height):
    h, w = rgb.shape[:2]
    image = bpy.data.images.new("r", w, h)
    image.pixels = np.concatenate([rgb, np.ones((h, w, 1), np.float32)], 2)[::-1].ravel()
    image.scale(width, height)
    out = np.array(image.pixels[:], np.float32).reshape(height, width, 4)[::-1]
    bpy.data.images.remove(image)
    return out[..., :3]


def blobs(mask, min_size):
    """Connected pieces of mask (on a quarter-size grid, for speed) as
    pixel boxes, biggest pieces only."""
    s = 4
    h, w = mask.shape
    small = mask[: h // s * s, : w // s * s].reshape(h // s, s, w // s, s).any((1, 3))
    # Keeps loose strokes (sound waves, sparkles) with their icon.
    reach = JOIN // s
    padded = np.pad(small, reach)
    H, W = small.shape
    joined = np.zeros_like(small)
    for dy in range(2 * reach + 1):
        for dx in range(2 * reach + 1):
            joined |= padded[dy : dy + H, dx : dx + W]
    small = joined
    seen = np.zeros_like(small)
    found = []
    for y, x in zip(*np.nonzero(small)):
        if seen[y, x]:
            continue
        seen[y, x] = True
        queue, ys, xs = deque([(x, y)]), [], []
        while queue:
            cx, cy = queue.popleft()
            ys.append(cy)
            xs.append(cx)
            for nx in (cx - 1, cx, cx + 1):
                for ny in (cy - 1, cy, cy + 1):
                    if 0 <= nx < W and 0 <= ny < H and small[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        queue.append((nx, ny))
        if len(xs) * s * s >= min_size:
            found.append((min(xs) * s, min(ys) * s, (max(xs) + 1) * s, (max(ys) + 1) * s))
    return found


def cut_sheet(path, names):
    sheet = load(path)
    h, w = sheet.shape[:2]
    distance = np.abs(sheet - KEY).max(axis=2)
    alpha = np.clip((distance - 0.25) / 0.3, 0, 1)
    boxes = blobs(alpha > 0.5, h * w * 0.002)
    if len(boxes) != len(names):
        sys.exit(f"{os.path.basename(path)} has {len(boxes)} pieces, it should have {len(names)}")
    # Row by row, left to right.
    boxes.sort(key=lambda b: (b[1] + b[3]) / 2)
    rows, row, bottom = [], [], -1
    for b in boxes:
        if row and (b[1] + b[3]) / 2 > bottom:
            rows.append(row)
            row, bottom = [], -1
        row.append(b)
        bottom = max(bottom, b[3])
    rows.append(row)
    ordered = [b for r in rows for b in sorted(r)]
    for name, (x0, y0, x1, y1) in zip(names, ordered):
        pad = 2
        x0, y0 = max(0, x0 - pad), max(0, y0 - pad)
        x1, y1 = min(w, x1 + pad), min(h, y1 + pad)
        a = alpha[y0:y1, x0:x1]
        rgb = sheet[y0:y1, x0:x1].copy()
        # Takes the magenta tint out of half-transparent edge pixels.
        rgb[..., 1] = np.maximum(rgb[..., 1], np.minimum(rgb[..., 0], rgb[..., 2]) * (1 - a))
        save(os.path.join(OUT, name + ".webp"), np.concatenate([rgb, a[..., None]], 2))
        print(f"  {name}: {x1 - x0}x{y1 - y0}")
        if name == "shelf":
            # The plank's middle, without its rough ends and edges: a wood
            # texture to fill any bar.
            hh, ww = rgb.shape[:2]
            save(os.path.join(OUT, "wood.webp"), rgb[int(hh * 0.35) : int(hh * 0.62), int(ww * 0.15) : int(ww * 0.85)].copy())
            print("  wood")


def main():
    pictures = sorted(
        (os.path.join(SOURCE, f) for f in os.listdir(SOURCE) if f.lower().endswith((".jpg", ".jpeg", ".png"))),
        key=os.path.getmtime,
    )
    if len(pictures) != 5:
        sys.exit(f"images/arayuz should have 5 pictures, it has {len(pictures)}")
    os.makedirs(OUT, exist_ok=True)
    background, logo, buttons, panels, icons = pictures
    rgb = load(background)
    h, w = rgb.shape[:2]
    if h > BACKGROUND_HEIGHT:
        rgb = resized(rgb, round(w * BACKGROUND_HEIGHT / h), BACKGROUND_HEIGHT)
    save(os.path.join(OUT, "background.webp"), rgb)
    print("  background")
    for path, kind in ((logo, "logo"), (buttons, "buttons"), (panels, "panels"), (icons, "icons")):
        cut_sheet(path, SHEETS[kind])


main()
