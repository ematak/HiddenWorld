"""Builds the game's levels in play order: assets/levels/catalog.json, and
the levels of each place in assets/levels/journey.json.

The order is that of visits.json; levels whose pictures are not there yet are
left out. The first search of a picture is its own file (see import_drawn.py),
a second search (search2) of <id> is the file <id>2; another visit plays the
first file in another way and tells something new.

Run with any Python 3:
    python tool/scenes/build_catalog.py
"""

import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
CATALOG = os.path.join(ROOT, "assets", "levels", "catalog.json")
JOURNEY = os.path.join(ROOT, "assets", "levels", "journey.json")


def load(*path):
    with open(os.path.join(*path), encoding="utf-8") as f:
        return json.load(f)


def files():
    """The level file of each picture that has been imported."""
    found = {}
    for world in load(HERE, "levels_drawn.json")["worlds"]:
        for number, level in enumerate(world["levels"], start=1):
            asset = f"assets/levels/{world['id']}/level_{number:02d}.json"
            if os.path.exists(os.path.join(ROOT, asset)):
                found[level["id"]] = asset
    return found


def entry(visit, assets, differences):
    """The catalog's entry of [visit]; None while its pictures are missing."""
    of, kind = visit["of"], visit["kind"]
    if kind == "search2":
        # Other objects in the same picture, a file of its own.
        of, kind = of + "2", "search"
    if of not in assets:
        return None
    level = load(ROOT, assets[of])
    if kind == "search":
        return {"id": of, "title": level["title"], "asset": assets[of]}
    if kind == "differences" and of not in differences:
        return None
    if "outro" not in visit:
        raise SystemExit(f"{of} {kind} tells nothing new")
    story = {**level["story"], **{k: visit[k] for k in ("intro", "outro", "teaser", "more")}}
    made = {"id": f"{of}_{kind}", "title": level["title"], "asset": assets[of], "kind": kind, "story": story}
    if kind == "differences":
        pictures = differences[of]
        made["differences"] = {
            "picture": pictures["to"] + "_a.jpg",
            "changed": pictures["to"] + "_b.jpg",
            "areas": list(pictures["areas"].values()),
        }
    return made


def write(path, data):
    """As JSON, with points and other short lists of numbers on one line."""
    text = json.dumps(data, ensure_ascii=False, indent=2)
    number = r"-?[\d.]+"
    text = re.sub(
        rf"\[\s+({number}(?:,\s+{number})*)\s+\]",
        lambda m: "[" + re.sub(r"\s+", " ", m[1]) + "]",
        text,
    )
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text + "\n")


def main():
    assets, differences = files(), load(HERE, "differences.json")
    levels, places = [], {}
    for visit in load(HERE, "visits.json")["levels"]:
        made = entry(visit, assets, differences)
        if made is None:
            print(f"not yet: {visit['of']} {visit['kind']}")
            continue
        levels.append(made)
        places.setdefault(visit["of"], []).append(made["id"])
    write(CATALOG, {"worlds": [{"id": "world_main", "title": "Gizli Dünya", "levels": levels}]})

    journey = load(JOURNEY)
    order = [level["id"] for level in levels]
    for place in journey["places"]:
        for landmark in place.get("landmarks", []):
            landmark["levels"] = sorted(
                (id for of in landmark["pictures"] for id in places.get(of, [])), key=order.index
            )
    write(JOURNEY, journey)
    print(f"{len(levels)} levels")


if __name__ == "__main__":
    main()
