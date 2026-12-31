"""Makes the pictures puzzles have of their own (the "picture" of a visit).

Copies art_source/drawn/plays/<name>.jpg to assets/images/plays/<name>.webp,
packed smaller.

    blender -b --factory-startup --python-exit-code 1 -P tool/scenes/import_puzzles.py
"""

import json
import os
import sys

import bpy

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import city

ROOT = os.getcwd()
OUT = city.folder("assets/images/plays")

with open(os.path.join(city.LISTS, "visits.json"), encoding="utf-8") as f:
    names = [visit["picture"] for visit in json.load(f)["levels"] if "picture" in visit]
for name in names:
    source = os.path.join(ROOT, "art_source", "drawn", "plays", name + ".jpg")
    if not os.path.exists(source):
        print(f"  not yet: {name}")
        continue
    image = bpy.data.images.load(source)
    path = os.path.join(OUT, name + ".webp")
    # As changed pixels: an untouched picture is saved in the format it had.
    image.pixels = image.pixels[:]
    image.file_format = "WEBP"
    image.save(filepath=path, quality=85)
    print(f"  {name}: {image.size[0]}x{image.size[1]}, {os.path.getsize(path) // 1024} KB")
