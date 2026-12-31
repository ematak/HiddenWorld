"""Finds searched objects that look alike in two different levels.

The rule: the same object is never searched in two hidden-object levels. Names
do not show it ("Kozalak" and "Çam kozalağı" are one thing), so this compares
the icon pictures of every search level with each other.

    python -I -X utf8 tool/scenes/twins.py <out folder> [how many pairs]

Writes contact sheets of the closest pairs and prints them in the same order.
Read-only: it changes nothing in the game.
"""
import glob
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np

SIZE = 32
SOURCES = (
    ("assets/levels/history", None),
    ("cities/efes/files/levels/efes", "cities/efes/files/"),
)


def objects():
    for folder, root in SOURCES:
        for path in sorted(glob.glob(folder + "/*.json")):
            level = json.load(open(path, encoding="utf8"))
            for o in level["objects"]:
                icon = o["icon"]
                if root:
                    icon = root + icon.split("/", 2)[2]
                yield level["id"], o["id"], o["name"], icon


def pixels(icon):
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", icon, "-vf",
         f"format=rgba,scale=96:96:force_original_aspect_ratio=decrease,"
         f"pad=96:96:(ow-iw)/2:(oh-ih)/2:color=0x00000000,format=rgba",
         "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "rgba", "-"],
        capture_output=True, check=True).stdout
    a = np.frombuffer(raw, np.uint8).reshape(96, 96, 4).astype(np.float32) / 255
    a = a.reshape(SIZE, 3, SIZE, 3, 4).mean((1, 3))
    rgb = a[..., :3] * a[..., 3:] + 0.9 * (1 - a[..., 3:])
    full = np.concatenate([rgb, a[..., 3:] * 0.5], -1)
    # Only the detail counts: two round things are not yet the same thing.
    soft = full
    for axis in (0, 1):
        p = np.pad(soft, [(4, 4) if k == axis else (0, 0) for k in range(3)], "edge")
        soft = sum(np.roll(p, k, axis) for k in range(-4, 5)) / 9
        soft = soft.take(range(4, 4 + SIZE), axis)
    return full - soft


def main():
    out = sys.argv[1]
    count = int(sys.argv[2]) if len(sys.argv) > 2 else 128
    os.makedirs(out, exist_ok=True)
    items = list(objects())
    with ThreadPoolExecutor(8) as pool:
        pics = np.stack(list(pool.map(lambda i: pixels(i[3]), items)))

    def unit(x):
        x = x.reshape(len(x), -1)
        return x / np.linalg.norm(x, axis=1, keepdims=True)

    flat = unit(pics)
    like = np.maximum(flat @ flat.T, flat @ unit(pics[:, :, ::-1]).T)
    scenes = np.array([i[0] for i in items])
    like[scenes[:, None] == scenes[None, :]] = 0
    like = np.triu(np.maximum(like, like.T), 1)
    order = np.argsort(-like, axis=None)[:count]
    pairs = [np.unravel_index(k, like.shape) for k in order]
    for n, (a, b) in enumerate(pairs):
        print(f"{n:3} {like[a, b]:.3f} {items[a][0]} {items[a][2]} | "
              f"{items[b][0]} {items[b][2]}")
    per = 48
    for page in range(0, len(pairs), per):
        part = pairs[page:page + per]
        args, graph = [], ""
        for k, icon in enumerate(items[i][3] for p in part for i in p):
            args += ["-i", icon]
            x = "color=0xE8E0D0:s=120x120"
            graph += (f"[{k}:v]scale=114:114:force_original_aspect_ratio=decrease,"
                      f"format=rgba,setsar=1[a{k}];{x}[b{k}];[b{k}][a{k}]overlay="
                      f"(W-w)/2:(H-h)/2:shortest=1,trim=end_frame=1[c{k}];")
        total = len(part) * 2
        graph += "".join(f"[c{k}]" for k in range(total))
        graph += f"xstack=inputs={total}:fill=red:layout=" + "|".join(
            f"{k % 12 * 120 + k % 12 // 2 * 8}_{k // 12 * 126}" for k in range(total))
        subprocess.run(["ffmpeg", "-v", "error", "-y", *args, "-filter_complex",
                        graph, "-frames:v", "1", f"{out}/twins_{page // per}.jpg"],
                       check=True)


main()
