"""Makes the second picture of a "find the difference" level.

An image generator changes a few things in a level's full picture
(art_source/drawn/<level id>/full.jpg), and a little of
everything else with it. This keeps the picture as it is and takes from the
changed picture (art_source/drawn/<level id>/changed.jpg) only the areas
listed in differences.json, softly at their edges, so that the two differ
nowhere else. Areas are left, top, right, bottom in shares of the picture.

The game draws the place from the search level's own scene and layers, so
only the areas are written, as they are and as they were changed, in one
picture: <to>_parts.webp (difference_parts.py says where each lies). Import
the scene (import_drawn.py) first: the parts run softly into it.

    blender -b --factory-startup --python-exit-code 1 -P tool/scenes/import_differences.py -- [--check] [--level ID]

--check writes the raw differences to build/scene_preview/ and no level
picture, to see where the areas are.
"""

import glob
import json
import os
import sys

import bpy
import numpy as np

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import city
from difference_parts import CELL, WIDTH, layout

ROOT = os.getcwd()
FEATHER = 14  # px

# A difference must be seen: at least this share of its area must have changed
# by more than CLEAR. (A cloth that only went from grey-green to grey-blue had
# none, and players took its hint for a mistake.)
CLEAR = 0.12
LEAST_CLEAR = 0.02

# And it must be large enough for a phone: the clearly changed part as large as
# a square of this side. No two may lie side by side: their middles are at
# least APART away from each other. Both in px of a picture 1530 wide.
LEAST_SIDE = 35
APART = 290


def load(path, channels=3):
    image = bpy.data.images.load(path)
    w, h = image.size
    pixels = np.array(image.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1, :, :channels].copy()
    bpy.data.images.remove(image)
    return pixels


def search_level(level_id):
    """The search level the parts belong to: its scene with every layer."""
    for path in glob.glob(os.path.join(city.folder("assets/levels"), "*", "*.json")):
        with open(path, encoding="utf-8") as f:
            level = json.load(f)
        if level["id"] == level_id:
            break
    else:
        raise SystemExit(f"{level_id}: import its scene first")
    scene = load(city.place(level["scene"]["asset"]))
    h, w = scene.shape[:2]
    things = [o["sprite"] for o in [*level["objects"], *level.get("decor", [])] if "sprite" in o]
    for thing in sorted(things, key=lambda t: t.get("layer", 0)):
        picture = load(city.place(thing["asset"]), 4)
        x, y = round(thing["left"] * w), round(thing["top"] * h)
        under = scene[y : y + picture.shape[0], x : x + picture.shape[1]]
        picture = picture[: under.shape[0], : under.shape[1]]
        under += (picture[..., :3] - under) * picture[..., 3:]
    return scene


def save(path, rgb):
    h, w = rgb.shape[:2]
    image = bpy.data.images.new("out", w, h)
    rgba = np.concatenate([rgb, np.ones((h, w, 1), np.float32)], axis=2)
    image.pixels = rgba[::-1].ravel()
    image.filepath_raw = path
    image.file_format = "WEBP" if path.endswith(".webp") else "JPEG"
    image.save(quality=90)
    bpy.data.images.remove(image)
    print(f"  wrote {path} ({os.path.getsize(path) // 1024} KB)")


def blurred(a, r):
    p = np.pad(a, r, mode="edge").cumsum(0).cumsum(1)
    p = np.pad(p, ((1, 0), (1, 0)))
    k = 2 * r + 1
    return (p[k:, k:] - p[:-k, k:] - p[k:, :-k] + p[:-k, :-k]) / (k * k)


def main():
    check = "--check" in sys.argv
    with open(os.path.join(city.LISTS, "differences.json"), encoding="utf-8") as f:
        spec = json.load(f)
    only = sys.argv[sys.argv.index("--level") + 1] if "--level" in sys.argv else None
    for level_id, level in spec.items():
        if only and level_id != only:
            continue
        print(level_id)
        scene = load(os.path.join(ROOT, "art_source", "drawn", level_id, "full.jpg"))
        changed = load(os.path.join(ROOT, "art_source", "drawn", level_id, "changed.jpg"))
        if scene.shape != changed.shape:
            raise SystemExit(f"{level_id}: sizes differ: {scene.shape} {changed.shape}")
        h, w = scene.shape[:2]
        apart = blurred(np.abs(scene - changed).max(axis=2), 6)
        mask = np.zeros((h, w), np.float32)
        px = 1530 / w
        middles = {}
        for name, (left, top, right, bottom) in level["areas"].items():
            x0, x1 = round(left * w), round(right * w)
            y0, y1 = round(top * h), round(bottom * h)
            ys, xs = np.mgrid[y0:y1, x0:x1]
            # No feather where the area ends with the picture.
            far = np.full(ys.shape, 1e6, np.float32)
            for edge, gap in ((x0 > 0, xs - x0), (x1 < w, x1 - 1 - xs), (y0 > 0, ys - y0), (y1 < h, y1 - 1 - ys)):
                if edge:
                    far = np.minimum(far, gap)
            if mask[y0:y1, x0:x1].any():
                raise SystemExit(f"{level_id}: {name} lies over another area")
            mask[y0:y1, x0:x1] = np.clip(far / FEATHER, 0, 1)
            clear = (np.abs(scene - changed)[y0:y1, x0:x1].max(axis=2) > CLEAR).mean()
            if clear < LEAST_CLEAR:
                raise SystemExit(f"{level_id}: {name} can hardly be seen ({clear:.3f} of it changed clearly)")
            side = (clear * (x1 - x0) * (y1 - y0)) ** 0.5 * px
            if side < LEAST_SIDE:
                raise SystemExit(f"{level_id}: {name} is too small ({side:.0f} px of {LEAST_SIDE})")
            middle = np.array([(x0 + x1) / 2, (y0 + y1) / 2]) * px
            for other, where in middles.items():
                gap = np.hypot(*(middle - where))
                if gap < APART:
                    raise SystemExit(f"{level_id}: {name} and {other} lie side by side ({gap:.0f} px of {APART})")
            middles[name] = middle
            rim = np.concatenate([apart[y0, x0:x1], apart[y1 - 1, x0:x1], apart[y0:y1, x0], apart[y0:y1, x1 - 1]])
            print(f"  {name}: changed {apart[y0:y1, x0:x1].mean():.3f}, at its edge {rim.mean():.3f} (most {rim.max():.3f})")
        outside = apart[mask == 0]
        print(f"  left out: mean {outside.mean():.3f}")
        if check:
            os.makedirs(os.path.join(ROOT, "build", "scene_preview"), exist_ok=True)
            shown = np.repeat(np.clip(apart * 4, 0, 1)[..., None], 3, axis=2)
            shown[..., 1] = np.maximum(shown[..., 1], (mask > 0) * 0.35)
            save(os.path.join(ROOT, "build", "scene_preview", f"{level_id}_apart.jpg"), shown.astype(np.float32))
            continue
        place = search_level(level_id)
        if place.shape != scene.shape:
            raise SystemExit(f"{level_id}: the scene is {place.shape}, its picture {scene.shape}")
        cuts, half = layout(level["areas"].values(), w, h)
        parts = np.full((2 * half, WIDTH, 3), 0.5, np.float32)
        for x, y, cw, ch, u, v in cuts:
            there = np.s_[y : y + ch, x : x + cw]
            soft = mask[there][..., None]
            for top, picture in ((v, scene), (v + half, changed)):
                part = place[there] + (picture[there] - place[there]) * soft
                # Out to the end of its cells, so nothing bleeds into its edge.
                rim = ((0, -ch % CELL), (0, -cw % CELL), (0, 0))
                part = np.pad(part, rim, mode="edge")
                parts[top : top + part.shape[0], u : u + part.shape[1]] = part
        to = city.place(level["to"])
        os.makedirs(os.path.dirname(to), exist_ok=True)
        save(to + "_parts.webp", parts)


main()
