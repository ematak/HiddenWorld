"""Turns a drawn city map into the pictures the map screen moves.

    PYTHONUTF8=1 blender -b --factory-startup --python-exit-code 1 \
        -P tool/scenes/build_map.py -- tool/scenes/map_istanbul.json

Writes <out>.jpg, the drawing itself, and <out>_depth.png, a smaller picture
that is only read by the shader (assets/shaders/relief_map.frag):
  red    how near a point is, 0 at the horizon. The ground comes nearer
         toward the bottom; a building stands upright on its lower edge and
         leans out a little toward its top.
  green  1 where there is open water.
Also writes noise.png beside them, the patterns the shader makes waves
(red) and clouds (green) of.
The outlines in the map's JSON are in the units of its width and height.
"blue" is how much bluer than red water has to be; more keeps snow dry.
"""
import json
import os
import sys

import bpy
import numpy as np

DEPTH_WIDTH = 510
GROUND = 0.8  # Nearness of the ground at the bottom edge.
LEAN = 1.0  # How much nearer a building gets per part of the height.


def load(path):
    image = bpy.data.images.load(os.path.abspath(path))
    w, h = image.size
    pixels = np.array(image.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1, :, :3]
    bpy.data.images.remove(image)
    return pixels


def save(path, rgb, file_format, quality=90):
    h, w = rgb.shape[:2]
    image = bpy.data.images.new("out", w, h, alpha=False)
    image.colorspace_settings.name = "Non-Color" if file_format == "PNG" else "sRGB"
    rgba = np.concatenate([rgb, np.ones((h, w, 1), np.float32)], axis=2).astype(np.float32)
    image.pixels = rgba[::-1].ravel()
    image.filepath_raw = os.path.abspath(path)
    image.file_format = file_format
    image.save(quality=quality)
    bpy.data.images.remove(image)


def inside(points, xs, ys):
    """Which of the grid's points lie in the outline."""
    result = np.zeros(xs.shape, bool)
    for (x1, y1), (x2, y2) in zip(points, points[1:] + points[:1]):
        if y1 == y2:
            continue
        crosses = (y1 > ys) != (y2 > ys)
        result ^= crosses & (xs < (x2 - x1) * (ys - y1) / (y2 - y1) + x1)
    return result


def blur(a, radius):
    for axis in (0, 1):
        for _ in range(2):
            pad = [(radius + 1, radius) if i == axis else (0, 0) for i in (0, 1)]
            total = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis)
            size = a.shape[axis]
            far = np.take(total, range(2 * radius + 1, 2 * radius + 1 + size), axis=axis)
            near = np.take(total, range(0, size), axis=axis)
            a = (far - near) / (2 * radius + 1)
    return a


def noise(size, cells, rng):
    """A soft random pattern that repeats after size pixels."""
    grid = rng.random((cells, cells)).astype(np.float32)
    at = np.arange(size) * cells / size
    low = at.astype(int)
    part = at - low
    part = part * part * (3 - 2 * part)
    high = (low + 1) % cells
    rows = grid[low] * (1 - part)[:, None] + grid[high] * part[:, None]
    return rows[:, low] * (1 - part) + rows[:, high] * part


def save_noise(path):
    rng = np.random.default_rng(7)
    size = 254
    waves = noise(size, 32, rng)
    clouds = 0.55 * noise(size, 8, rng) + 0.3 * noise(size, 16, rng) + 0.15 * noise(size, 32, rng)
    both = np.stack([waves, clouds, np.zeros_like(waves)], axis=2)
    save(path, np.pad(both, ((1, 1), (1, 1), (0, 0)), mode="wrap"), "PNG")


def main():
    spec_path = sys.argv[sys.argv.index("--") + 1]
    with open(spec_path, encoding="utf-8") as file:
        spec = json.load(file)
    picture = load(spec["picture"])
    ph, pw = picture.shape[:2]
    os.makedirs(os.path.dirname(spec["out"]), exist_ok=True)
    save(spec["out"] + ".jpg", picture, "JPEG", 88)

    save_noise(os.path.join(os.path.dirname(spec["out"]), "noise.png"))

    w = DEPTH_WIDTH
    h = round(ph * w / pw)
    height, horizon = spec["height"], spec["horizon"]
    ys, xs = np.mgrid[0:h, 0:w].astype(np.float32)
    xs = (xs + 0.5) * spec["width"] / w
    ys = (ys + 0.5) * height / h

    def ground(y):
        return np.clip((y - horizon) / (height - horizon), 0, 1) * GROUND

    depth = ground(ys)
    for hole in spec["holes"]:
        depth[inside(hole["points"], xs, ys)] += hole["depth"]
    for points in spec["buildings"].values():
        mask = inside(points, xs, ys)
        # The lowest point of the outline under each column.
        foot = np.where(mask, ys, 0).max(axis=0)[None, :]
        depth = np.where(mask, np.maximum(depth, ground(foot) + LEAN * (foot - ys) / height), depth)
    depth = np.clip(blur(depth, 2), 0, 1)

    small = picture[(np.arange(h) * ph // h)][:, (np.arange(w) * pw // w)]
    blue = small[..., 2] > small[..., 0] + spec.get("blue", -0.02)
    built = np.zeros(xs.shape, bool)
    for points in spec["buildings"].values():
        built |= inside(points, xs, ys)
    water = ~inside(spec["land"], xs, ys) & ~built & blue & (ys > horizon)
    for hole in spec["holes"]:
        water |= inside(hole["points"], xs, ys) & (small[..., 2] > small[..., 0] + 0.05)
    water = np.clip(blur(water.astype(np.float32), 1), 0, 1)

    save(spec["out"] + "_depth.png", np.stack([depth, water, np.zeros_like(depth)], axis=2), "PNG")
    print(f"{spec['out']}: {pw}x{ph}, depth {w}x{h}")


main()
