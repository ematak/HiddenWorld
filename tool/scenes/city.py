"""Where the builders in this folder read their lists and write their files.

Without HW_CITY: the game's own first city, lists in tool/scenes/, files in
assets/. With HW_CITY=efes: a later city, downloaded as a pack. Its lists are
in cities/efes/ and its files go to cities/efes/files/, which the game knows as
packs/efes/ (tool/packs/build_pack.py makes the pack of that folder).

A path the game reads ("assets/images/...") stays the way to name a file here:
named() turns it into the city's own, place() finds it on the disk.
"""

import os

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
CITY = os.environ.get("HW_CITY")
LISTS = os.path.join(ROOT, "cities", CITY) if CITY else os.path.join(ROOT, "tool", "scenes")


def named(asset):
    return f"packs/{CITY}/" + asset.removeprefix("assets/") if CITY else asset


def place(asset):
    if CITY and asset.startswith(f"packs/{CITY}/"):
        return os.path.join(LISTS, "files", asset.removeprefix(f"packs/{CITY}/"))
    return os.path.join(ROOT, asset)


def folder(asset):
    """The folder a named asset path stands for, made if need be."""
    path = place(named(asset))
    os.makedirs(path, exist_ok=True)
    return path
