"""Builds assets/levels/catalog.json: the game's levels in play order.

Every level of levels_drawn.json that has been imported (see
import_drawn.py) is one level of the game and asks for all of its objects.

Run with any Python 3:
    python tool/scenes/build_catalog.py
"""

import json
import os

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
SPEC = os.path.join(ROOT, "tool", "scenes", "levels_drawn.json")
CATALOG = os.path.join(ROOT, "assets", "levels", "catalog.json")


def main():
    with open(SPEC, encoding="utf-8") as f:
        spec = json.load(f)
    levels = []
    for world in spec["worlds"]:
        for number, level in enumerate(world["levels"], start=1):
            asset = f"assets/levels/{world['id']}/level_{number:02d}.json"
            if os.path.exists(os.path.join(ROOT, asset)):
                levels.append({"id": level["id"], "title": level["title"], "asset": asset})
    catalog = {"worlds": [{"id": "world_main", "title": "Gizli Dünya", "levels": levels}]}
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as f:
        json.dump(catalog, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"{len(levels)} levels")


if __name__ == "__main__":
    main()
