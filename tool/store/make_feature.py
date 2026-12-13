"""Builds the 1024 x 500 Play Store feature graphic from the game's own art.

A band of the village from the menu background, softly darkened towards
the edges, with the wooden logo in the middle.

Run from the project root:
  blender -b --factory-startup --python-exit-code 1 -P tool/store/make_feature.py
"""

import os

import bpy
import numpy as np

ROOT = os.getcwd()
UI = os.path.join(ROOT, "assets", "images", "ui")
OUT = os.path.join(ROOT, "docs", "store", "feature_1024x500.png")

W, H = 1024, 500
BAND_TOP = 520  # y of the village band in background.webp (1080 wide)
LOGO_HEIGHT = 400
VIGNETTE = 0.45  # how much the corners darken


def load(name):
    im = bpy.data.images.load(os.path.join(UI, name))
    w, h = im.size
    px = np.array(im.pixels[:], np.float32).reshape(h, w, 4)[::-1].copy()
    bpy.data.images.remove(im)
    return px


def scaled(px, width, height):
    h, w = px.shape[:2]
    im = bpy.data.images.new("s", w, h, alpha=True)
    im.pixels = px[::-1].ravel()
    im.scale(width, height)
    out = np.array(im.pixels[:], np.float32).reshape(height, width, 4)[::-1].copy()
    bpy.data.images.remove(im)
    return out


def save(px, path):
    im = bpy.data.images.new("o", W, H, alpha=False)
    im.pixels = px[::-1].ravel()
    im.filepath_raw = path
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)


bg = load("background.webp")
bw = bg.shape[1]
band_h = round(bw * H / W)
out = scaled(bg[BAND_TOP:BAND_TOP + band_h], W, H)
out[..., 3] = 1.0

ys, xs = np.mgrid[0:H, 0:W]
r = np.hypot((xs - W / 2) / (W / 2), (ys - H / 2) / (H / 2)) / np.sqrt(2)
out[..., :3] *= (1.0 - VIGNETTE * r**2)[..., None]

logo = load("logo.webp")
lh, lw = logo.shape[:2]
logo_w = round(lw * LOGO_HEIGHT / lh)
logo = scaled(logo, logo_w, LOGO_HEIGHT)
x0, y0 = (W - logo_w) // 2, (H - LOGO_HEIGHT) // 2
a = logo[..., 3:4]
region = out[y0:y0 + LOGO_HEIGHT, x0:x0 + logo_w, :3]
out[y0:y0 + LOGO_HEIGHT, x0:x0 + logo_w, :3] = logo[..., :3] * a + region * (1 - a)

save(out, OUT)
print("wrote", OUT)
