"""Turns phone screenshots into Play Store screenshots.

Play takes phone screenshots of at most 2:1; a 1080 x 2340 capture is
taller. Each capture loses its status bar, is scaled to fit and centred on
a 1080 x 1920 card in the game's brown with a thin gold frame.

  blender -b --factory-startup --python-exit-code 1 -P tool/store/make_screenshots.py -- OUT_DIR IN.png [IN.png ...]
"""

import os
import sys

import bpy
import numpy as np

W, H = 1080, 1920
MARGIN = 40
STATUS_BAR = 78  # px of black status bar on top of a capture
BROWN = np.array([0x3A, 0x24, 0x14]) / 255
GOLD = np.array([0xE8, 0xB8, 0x4A]) / 255


def load(path):
    im = bpy.data.images.load(path)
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


def card(shot):
    shot = shot[STATUS_BAR:]
    h, w = shot.shape[:2]
    th = H - 2 * MARGIN
    tw = round(w * th / h)
    shot = scaled(shot, tw, th)
    out = np.ones((H, W, 4), np.float32)
    out[..., :3] = BROWN
    x0 = (W - tw) // 2
    out[MARGIN - 4:MARGIN + th + 4, x0 - 4:x0 + tw + 4, :3] = GOLD
    out[MARGIN:MARGIN + th, x0:x0 + tw, :3] = shot[..., :3]
    return out


def save(px, path):
    im = bpy.data.images.new("o", W, H, alpha=False)
    im.pixels = px[::-1].ravel()
    im.filepath_raw = path
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)


args = sys.argv[sys.argv.index("--") + 1:]
out_dir, shots = args[0], args[1:]
os.makedirs(out_dir, exist_ok=True)
for i, path in enumerate(shots, 1):
    save(card(load(path)), os.path.join(out_dir, f"{i:02d}.png"))
    print("wrote", i)
