"""Packs a city into one file to download, and puts it on the list.

    python tool/packs/build_pack.py <folder> <out> <base url>

<folder> holds
    pack.json     {"id", "title", "version", "order"}
    content.json  {"levels", "place", "treasures"}: the levels as in
                  assets/levels/catalog.json, the city as in journey.json,
                  the treasures as in treasures.json
    files/        everything else; files/a/b.webp is packs/<id>/a/b.webp in
                  the game

<out> gets <id>-<version>.pack and packs.json, the list the game reads (see
lib/features/city_packs/). A pack that names a missing picture is refused. A
published version never changes: a correction gets a higher version.
"""

import hashlib
import json
import os
import re
import struct
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))

# As PackOffer.packFormat.
FORMAT = 1


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def strings(data):
    """Every text in [data], keys included (the tiles' pictures are keys)."""
    if isinstance(data, str):
        yield data
    elif isinstance(data, list):
        for item in data:
            yield from strings(item)
    elif isinstance(data, dict):
        for key, value in data.items():
            yield key
            yield from strings(value)


def main(folder, out, base):
    info = load(os.path.join(folder, "pack.json"))
    id = info["id"]
    if not re.fullmatch(r"[a-z0-9_]+", id):
        raise SystemExit(f"bad id {id}")

    files = {"content.json": os.path.join(folder, "content.json")}
    top = os.path.join(folder, "files")
    for here, _, names in os.walk(top):
        for name in names:
            path = os.path.join(here, name)
            files[f"packs/{id}/" + os.path.relpath(path, top).replace(os.sep, "/")] = path

    named = set()
    for path in files.values():
        if path.endswith(".json"):
            named |= {s for s in strings(load(path)) if re.match(r"(packs|assets)/", s)}
    missing = sorted(
        s for s in named if s not in files and not (s.startswith("assets/") and os.path.exists(os.path.join(ROOT, s)))
    )
    if missing:
        raise SystemExit("missing: " + ", ".join(missing))
    for name in sorted(set(files) - named - {"content.json"}):
        print(f"never used: {name}")

    content = load(files["content.json"])
    game = load(os.path.join(ROOT, "assets", "levels", "catalog.json"))
    known = {level["id"] for world in game["worlds"] for level in world["levels"]}
    levels = [level["id"] for level in content["levels"]]
    on_map = [level for landmark in content["place"]["landmarks"] for level in landmark["levels"]]
    if known & set(levels) or len(set(levels)) != len(levels):
        raise SystemExit("a level id is used twice")
    if on_map != levels:
        raise SystemExit("the map does not have the levels in their order")
    if content["place"]["title"] != info["title"] or "sign" not in content["place"]:
        raise SystemExit("the place needs the pack's title, and a sign")

    index, blobs, offset = {}, [], 0
    for name in sorted(files):
        with open(files[name], "rb") as f:
            blob = f.read()
        index[name] = [offset, len(blob)]
        offset += len(blob)
        blobs.append(blob)
    header = json.dumps({"format": FORMAT, **info, "files": index}, ensure_ascii=False).encode()
    data = b"KEPK" + struct.pack(">I", len(header)) + header + b"".join(blobs)

    os.makedirs(out, exist_ok=True)
    file = f"{id}-{info['version']}.pack"
    target = os.path.join(out, file)
    if os.path.exists(target):
        with open(target, "rb") as f:
            if f.read() != data:
                raise SystemExit(f"{file} is there already and differs: raise the version")
    with open(target, "wb") as f:
        f.write(data)

    path = os.path.join(out, "packs.json")
    offers = load(path)["packs"] if os.path.exists(path) else []
    offers = [offer for offer in offers if offer["id"] != id]
    offers.append({
        "format": FORMAT,
        **info,
        "url": f"{base.rstrip('/')}/{file}",
        "bytes": len(data),
        "sha256": hashlib.sha256(data).hexdigest(),
    })
    offers.sort(key=lambda offer: offer["order"])
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump({"packs": offers}, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"{file}: {len(files)} files, {len(levels)} levels, {len(data) / 1048576:.1f} MB")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    main(*sys.argv[1:])
