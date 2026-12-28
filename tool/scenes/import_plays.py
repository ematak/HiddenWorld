"""Makes the pictures of the tile game ("Tarihi Mahjong").

From art_source/drawn/plays/: icons.jpg and icons_b.jpg (the old things on
magenta sheets, in the order below), chest.jpg (the empty chest from above,
the table) and shelf.jpg (niches on magenta, the tray). Writes assets/images/plays/*.webp.

    blender -b --factory-startup --python-exit-code 1 -P tool/scenes/import_plays.py
"""

import os
import sys

import numpy as np

sys.path.insert(0, os.path.join(os.getcwd(), "tool", "scenes"))
from import_drawn import read_icon_sheet, load, save_scaled, without_key  # noqa: E402

SOURCE = os.path.join(os.getcwd(), "art_source", "drawn", "plays")
DEST = os.path.join(os.getcwd(), "assets", "images", "plays")
# The names in tool/scenes/build_catalog.py.
RELICS = [
    "iznik_plate", "copper_ewer", "gold_coin", "astrolabe",
    "amphora", "mosque_lamp", "iron_key", "turban_jewel",
    "sealed_scroll", "brass_bell", "pearl_box", "coffee_pot",
    "marble_capital", "leather_book", "hourglass", "medusa",
]
MORE = [
    "fez", "coffee_cup", "oud", "dagger",
    "prayer_beads", "carpet", "gold_crown", "telescope",
    "dove_mosaic", "galley", "hand_mirror", "inkwell",
    "star_tile", "glass_lantern", "glass_bottle", "helmet",
]


def write(name, rgba, longest):
    h, w = rgba.shape[:2]
    scale = min(1, longest / max(w, h))
    path = os.path.join(DEST, name + ".webp")
    save_scaled(path, rgba.astype(np.float32), round(w * scale), round(h * scale))
    print(f"  {name}: {round(w * scale)}x{round(h * scale)}, {os.path.getsize(path) // 1024} KB")


def main():
    os.makedirs(DEST, exist_ok=True)
    for sheet, names in (("icons.jpg", RELICS), ("icons_b.jpg", MORE)):
        for name, icon in zip(names, read_icon_sheet(os.path.join(SOURCE, sheet), len(names), "plays")):
            write(name, without_key(icon), 320)
    chest = os.path.join(SOURCE, "chest.jpg")
    if os.path.exists(chest):
        rgb = load(chest)
        write("chest", np.concatenate([rgb, np.ones(rgb.shape[:2] + (1,), np.float32)], axis=2), 1440)
    shelf = os.path.join(SOURCE, "shelf.jpg")
    if os.path.exists(shelf):
        write("shelf", read_icon_sheet(shelf, 1, "plays")[0], 1080)


if __name__ == "__main__":
    main()
