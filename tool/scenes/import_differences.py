"""Makes the second picture of a "find the difference" level.

An image generator changes a few things in a level's full picture
(art_source/drawn/<level id>/full.jpg), and a little of
everything else with it. This keeps the picture as it is and takes from the
changed picture (art_source/drawn/<level id>/changed.jpg) only the areas
listed in differences.json, softly at their edges, so that the two differ
nowhere else. Areas are left, top, right, bottom in shares of the picture.
Writes <to>_a.jpg and <to>_b.jpg.

    blender -b --factory-startup --python-exit-code 1 -P tool/scenes/import_differences.py -- [--check]

--check writes the raw differences to build/scene_preview/ and no level
picture, to see where the areas are.
"""

import json
import os
import sys

import bpy
import numpy as np

ROOT = os.getcwd()
FEATHER = 14  # px


def load(path):
    image = bpy.data.images.load(path)
    w, h = image.size
    pixels = np.array(image.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1, :, :3]
    bpy.data.images.remove(image)
    return pixels


def save(path, rgb):
    h, w = rgb.shape[:2]
    image = bpy.data.images.new("out", w, h)
    rgba = np.concatenate([rgb, np.ones((h, w, 1), np.float32)], axis=2)
    image.pixels = rgba[::-1].ravel()
    image.filepath_raw = path
    image.file_format = "JPEG"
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
    with open(os.path.join(ROOT, "tool", "scenes", "differences.json"), encoding="utf-8") as f:
        spec = json.load(f)
    for level_id, level in spec.items():
        print(level_id)
        scene = load(os.path.join(ROOT, "art_source", "drawn", level_id, "full.jpg"))
        changed = load(os.path.join(ROOT, "art_source", "drawn", level_id, "changed.jpg"))
        if scene.shape != changed.shape:
            raise SystemExit(f"{level_id}: sizes differ: {scene.shape} {changed.shape}")
        h, w = scene.shape[:2]
        apart = blurred(np.abs(scene - changed).max(axis=2), 6)
        mask = np.zeros((h, w), np.float32)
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
        out = scene + (changed - scene) * mask[..., None]
        save(os.path.join(ROOT, level["to"] + "_a.jpg"), scene)
        save(os.path.join(ROOT, level["to"] + "_b.jpg"), out.astype(np.float32))


main()
