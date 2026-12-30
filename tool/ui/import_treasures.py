"""Cuts the story's treasures out of the drawn sheets.

art_source/treasures/ holds them on flat magenta, in grids of columns and rows
(see SHEETS); each becomes a square picture in assets/images/treasures/, which the
game breaks into pieces itself (broken_picture.dart).

Run from the project root:
  blender -b --factory-startup --python-exit-code 1 -P tool/ui/import_treasures.py
"""

import json
import os
import sys

import bpy
import numpy as np

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import import_opening as pictures

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scenes"))
import city

ROOT = os.getcwd()
SOURCE = os.path.join(ROOT, "art_source", "treasures")
OUT = city.folder("assets/images/treasures")

SHEETS = [
    ("sheet_1.jpg", 2, 2, ["plate", "box", "shield", "carpet"]),
    ("sheet_2.jpg", 2, 2, ["bird", "sphere", "medusa", "music_box"]),
    # The sheet's own medallion has the star of the first icon: not used.
    ("sheet_3.jpg", 3, 2, ["falcon", "bowl", "lantern", None, "butterfly"]),
    ("medallion.jpg", 1, 1, ["medallion"]),
]
if city.CITY:
    # A later city lists its own.
    with open(os.path.join(city.LISTS, "sheets.json"), encoding="utf-8") as file:
        SHEETS = json.load(file)
SIZE = {"medallion": 720, "butterfly": 256}
# Share of the square the treasure fills.
FILL = 0.96


def cut(rgb):
    """What is not the magenta sheet, with the sheet's light taken off."""
    pink = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
    alpha = 1 - np.clip((pink - 0.08) / 0.8, 0, 1)
    alpha[alpha < 0.06] = 0
    sheet = np.array([1, 0, 1], np.float32)
    a = np.maximum(alpha, 0.06)[..., None]
    own = np.clip((rgb - (1 - alpha[..., None]) * sheet) / a, 0, 1)
    mixed = alpha < 0.995
    for channel in (0, 2):
        most = own[..., 1] + np.maximum(0, own[..., channel] - np.minimum(own[..., 0], own[..., 2]))
        own[..., channel] = np.where(mixed, np.minimum(own[..., channel], most), own[..., channel])
    return np.dstack([own, alpha])


def square(cell):
    solid = cell[..., 3] > 0.4
    # A stray speck is no part of it: rows and columns need some of it.
    ys = np.nonzero(solid.sum(1) > 3)[0]
    xs = np.nonzero(solid.sum(0) > 3)[0]
    y0, y1, x0, x1 = ys[0], ys[-1] + 1, xs[0], xs[-1] + 1
    h, w = cell.shape[:2]
    if y0 < 4 or x0 < 4 or y1 > h - 4 or x1 > w - 4:
        raise SystemExit("cut off by its cell")
    side = int(max(y1 - y0, x1 - x0) / FILL)
    out = np.zeros((side, side, 4), np.float32)
    top, left = (side - (y1 - y0)) // 2, (side - (x1 - x0)) // 2
    out[top : top + y1 - y0, left : left + x1 - x0] = cell[y0:y1, x0:x1]
    return out


def smaller(rgba, size):
    """Scaled with its alpha counted in, so no dark edge comes up."""
    pre = rgba.copy()
    pre[..., :3] *= pre[..., 3:]
    pre = pictures.resized(pre, size, size)
    pre[..., :3] = np.clip(pre[..., :3] / np.maximum(pre[..., 3:], 1e-4), 0, 1)
    return pre


def main():
    pictures.SOURCE = SOURCE
    os.makedirs(OUT, exist_ok=True)
    for name, columns, rows, ids in SHEETS:
        if not os.path.exists(os.path.join(SOURCE, name)):
            print("not yet:", name)
            continue
        sheet = cut(pictures.load(name)[..., :3])
        h, w = sheet.shape[0] // rows, sheet.shape[1] // columns
        for i, id in enumerate(ids):
            if id is None:
                continue
            row, column = divmod(i, columns)
            cell = sheet[row * h : (row + 1) * h, column * w : (column + 1) * w]
            size = SIZE.get(id, 640)
            pictures.save(os.path.join(OUT, id + ".webp"), smaller(square(cell), size))
            print(id, size)


main()
