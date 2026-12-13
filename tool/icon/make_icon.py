"""Builds the app icon from the game's own art.

The village from the menu background, dimmed, with the hint magnifier in
front; its lens shows the village magnified. Writes the Android legacy and
adaptive icons and the iOS icon set.

Run from the project root:
  blender -b --factory-startup --python-exit-code 1 -P tool/icon/make_icon.py
"""

import os

import bpy
import numpy as np

ROOT = os.getcwd()
UI = os.path.join(ROOT, "assets", "images", "ui")
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
IOS = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
PREVIEW = os.path.join(ROOT, "tool", "icon", "icon_512.png")

N = 1024  # master size; the adaptive icon's 108 dp canvas
SOURCE_BOX = (90, 600, 900)  # village square in background.webp: x, y, size
LENS = (212.5, 141.5, 84.0)  # lens centre and glass radius in icon_hint.webp
SCALE = 1.8  # magnifier size in the master
ZOOM = 1.9  # how much the lens magnifies


def load(name):
    im = bpy.data.images.load(os.path.join(UI, name))
    w, h = im.size
    px = np.array(im.pixels[:], np.float32).reshape(h, w, 4)[::-1].copy()
    bpy.data.images.remove(im)
    return px


def sample(img, xs, ys):
    """Bilinear sample of img at float pixel coordinates."""
    h, w = img.shape[:2]
    xs = np.clip(xs, 0, w - 1.001)
    ys = np.clip(ys, 0, h - 1.001)
    x0 = xs.astype(int)
    y0 = ys.astype(int)
    fx = (xs - x0)[..., None]
    fy = (ys - y0)[..., None]
    a = img[y0, x0] * (1 - fx) + img[y0, x0 + 1] * fx
    b = img[y0 + 1, x0] * (1 - fx) + img[y0 + 1, x0 + 1] * fx
    return a * (1 - fy) + b * fy


def save(px, path, size, alpha=True):
    im = bpy.data.images.new("out", N, N, alpha=True)
    im.pixels = px[::-1].ravel()
    if size != N:
        im.scale(size, size)
    if not alpha:
        flat = np.array(im.pixels[:], np.float32).reshape(-1, 4)
        flat[:, 3] = 1
        im.pixels = flat.ravel()
    im.filepath_raw = path
    im.file_format = "PNG"
    im.alpha_mode = "STRAIGHT"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.save()
    bpy.data.images.remove(im)


def build():
    village = load("background.webp")
    glass = load("icon_hint.webp")
    yy, xx = np.mgrid[0:N, 0:N].astype(np.float32) + 0.5
    sx, sy, ss = SOURCE_BOX
    k = ss / N

    # Background: the village, dimmed towards the edges, warm in the middle.
    bg = sample(village, sx + xx * k, sy + yy * k)
    d = np.hypot(xx - N / 2, yy - N / 2) / (N / 2)
    light = (0.95 - 0.45 * np.clip(d - 0.25, 0, 1))[..., None]
    bg[..., :3] *= light
    bg[..., :3] = bg[..., :3] * 0.85 + np.array([0.12, 0.07, 0.02]) * (1 - d.clip(0, 1))[..., None]
    bg[..., 3] = 1

    # Foreground: the magnifier, centred.
    gh, gw = glass.shape[:2]
    ox = N / 2 - gw * SCALE / 2
    oy = N / 2 - gh * SCALE / 2
    fg = sample(glass, (xx - ox) / SCALE, (yy - oy) / SCALE)
    inside = ((xx - ox) / SCALE >= 0) & ((xx - ox) / SCALE < gw) & ((yy - oy) / SCALE >= 0) & ((yy - oy) / SCALE < gh)
    fg[~inside] = 0

    # The lens: the village under it, magnified and brighter, with a shine.
    lx = ox + LENS[0] * SCALE
    ly = oy + LENS[1] * SCALE
    lr = LENS[2] * SCALE
    under_x = sx + lx * k + (xx - lx) * k / ZOOM
    under_y = sy + ly * k + (yy - ly) * k / ZOOM
    zoomed = sample(village, under_x, under_y)
    zoomed[..., :3] = np.clip(zoomed[..., :3] * 1.12 + 0.03, 0, 1)
    r = np.hypot(xx - lx, yy - ly) / lr
    shine = np.clip(1 - np.hypot(xx - (lx - lr * 0.35), yy - (ly - lr * 0.4)) / (lr * 0.55), 0, 1) ** 2 * 0.35
    zoomed[..., :3] = np.clip(zoomed[..., :3] + shine[..., None], 0, 1)
    lens_a = np.clip((1 - r) * lr / 2.0, 0, 1)  # soft 2 px edge
    fg[..., :3] = fg[..., :3] * (1 - lens_a[..., None]) + zoomed[..., :3] * lens_a[..., None]
    fg[..., 3] = np.maximum(fg[..., 3], lens_a)

    # A soft shadow under the magnifier, part of the foreground.
    shadow = np.zeros((N, N), np.float32)
    sxs = sample(glass[..., 3:4], (xx - ox - 14) / SCALE, (yy - oy - 20) / SCALE)[..., 0]
    shadow = np.where(inside, sxs, 0) * 0.45
    out_a = fg[..., 3] + shadow * (1 - fg[..., 3])
    fg_rgb = np.where(out_a[..., None] > 0, fg[..., :3] * fg[..., 3:4] / np.maximum(out_a[..., None], 1e-6), 0)
    fg = np.dstack([fg_rgb, out_a])

    full = bg.copy()
    full[..., :3] = bg[..., :3] * (1 - fg[..., 3:4]) + fg[..., :3] * fg[..., 3:4]
    return bg, fg, full


def main():
    bg, fg, full = build()
    # Also the Play Store listing icon: 512 x 512, no transparency.
    save(full, PREVIEW, 512, alpha=False)

    # Android: legacy icons (48 dp) and adaptive layers (108 dp).
    for folder, scale in [("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3), ("xxxhdpi", 4)]:
        d = os.path.join(RES, f"mipmap-{folder}")
        save(full, os.path.join(d, "ic_launcher.png"), int(48 * scale), alpha=False)
        save(bg, os.path.join(d, "ic_launcher_background.png"), int(108 * scale), alpha=False)
        save(fg, os.path.join(d, "ic_launcher_foreground.png"), int(108 * scale))

    # iOS: every size the icon set lists; no transparency allowed.
    for name in os.listdir(IOS):
        if name.endswith(".png"):
            spec = name[len("Icon-App-"):-len(".png")]  # e.g. 83.5x83.5@2x
            points, factor = spec.split("@")
            size = round(float(points.split("x")[0]) * int(factor[:-1]))
            save(full, os.path.join(IOS, name), size, alpha=False)


main()
