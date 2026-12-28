"""Builds the game's levels in play order: assets/levels/catalog.json, and
the levels of each place in assets/levels/journey.json.

The order is that of visits.json; levels whose pictures are not there yet are
left out. The search of a picture is its own file (see import_drawn.py), and a
picture is searched only once; another visit plays that file in another way
and tells something new.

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


# The old things drawn for tiles only (assets/images/plays/, import_plays.py).
RELICS = {
    "iznik_plate": "İznik tabağı",
    "copper_ewer": "Bakır ibrik",
    "gold_coin": "Bizans altını",
    "astrolabe": "Usturlap",
    "amphora": "Amfora",
    "mosque_lamp": "Cam kandil",
    "iron_key": "Demir anahtar",
    "turban_jewel": "Zümrüt sorguç",
    "sealed_scroll": "Mühürlü ferman",
    "brass_bell": "Pirinç çan",
    "pearl_box": "Sedef kutu",
    "coffee_pot": "Bakır cezve",
    "marble_capital": "Mermer sütun başlığı",
    "leather_book": "Deri ciltli kitap",
    "hourglass": "Kum saati",
    "medusa": "Medusa madalyonu",
    "fez": "Fes",
    "coffee_cup": "Kahve fincanı",
    "oud": "Ut",
    "dagger": "Hançer",
    "prayer_beads": "Kehribar tespih",
    "carpet": "Halı",
    "gold_crown": "Bizans tacı",
    "telescope": "Dürbün",
    "dove_mosaic": "Güvercin mozaiği",
    "galley": "Kadırga",
    "hand_mirror": "Gümüş ayna",
    "inkwell": "Hokka ve tüy kalem",
    "star_tile": "Yıldız çini",
    "glass_lantern": "Cam fener",
    "glass_bottle": "Gülsuyu şişesi",
    "helmet": "Miğfer",
}


# The six levels of every place: a search, then another kind of play. The place
# that is searched first comes back only in the last level.
ORDER = ["search", "puzzle", "search", "tiles", "search", "differences"]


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


def icons(assets):
    """Picture and name of every object there is to find, by its id."""
    found = {}
    for asset in assets.values():
        for thing in load(ROOT, asset)["objects"]:
            if thing["id"] in found:
                raise SystemExit(f"two objects are called {thing['id']}")
            found[thing["id"]] = (thing["icon"], thing["name"])
    return found


def tiles(visit, things):
    """What is on the tiles of [visit]: "relics", or ids of objects."""
    if visit["tiles"] == "relics":
        return {f"assets/images/plays/{id}.webp": name for id, name in RELICS.items()}
    return dict(things[id] for id in visit["tiles"])


def entry(visit, assets, differences, things):
    """The catalog's entry of [visit]; None while its pictures are missing."""
    of, kind = visit["of"], visit["kind"]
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
    if "picture" in visit:
        made["picture"] = f"assets/images/plays/{visit['picture']}.webp"
        if not os.path.exists(os.path.join(ROOT, made["picture"])):
            return None
    if kind == "tiles":
        made["tiles"] = tiles(visit, things)
    if kind == "differences":
        pictures = differences[of]
        made["differences"] = {
            "picture": pictures["to"] + "_a.webp",
            "changed": pictures["to"] + "_b.webp",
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
    things = icons(assets)
    levels, places, shown = [], {}, None
    for visit in load(HERE, "visits.json")["levels"]:
        made = entry(visit, assets, differences, things)
        if made is None:
            print(f"not yet: {visit['of']} {visit['kind']}")
            continue
        # The same picture is never seen twice in a row (tiles show none).
        picture = None if visit["kind"] == "tiles" else visit.get("picture", visit["of"])
        if picture and shown == picture:
            raise SystemExit(f"{made['id']} shows the picture of the level before it")
        shown = picture
        levels.append(made)
        places.setdefault(visit["of"], []).append(made["id"])
    write(CATALOG, {"worlds": [{"id": "world_main", "title": "Kayıp Eser", "levels": levels}]})

    journey = load(JOURNEY)
    order = [level["id"] for level in levels]
    kinds = {level["id"]: level.get("kind", "search") for level in levels}
    for place in journey["places"]:
        for landmark in place.get("landmarks", []):
            landmark["levels"] = sorted(
                (id for of in landmark["pictures"] for id in places.get(of, [])), key=order.index
            )
            for id, wanted in zip(landmark["levels"], ORDER * bool(landmark["levels"])):
                if kinds[id] != wanted:
                    print(f"{landmark['title']}: {id} should be a {wanted}")
            if len(landmark["levels"]) not in (0, len(ORDER)):
                print(f"{landmark['title']}: {len(landmark['levels'])} levels, not {len(ORDER)}")
    write(JOURNEY, journey)
    print(f"{len(levels)} levels")


if __name__ == "__main__":
    main()
