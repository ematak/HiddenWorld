"""Builds assets/levels/catalog.json: the game's levels, made from the scenes.

Each scene (a drawn picture with its hidden objects, see import_drawn.py)
is played in four rounds. Round 1 shows every scene once, in the mixed
order of FIRST_ROUND; rounds 2 to 4 bring them back in a shuffled order, never sooner than
MIN_GAP levels after the scene was last played. Each round asks for more
objects (ROUND_COUNTS) and for a different choice of them, so a scene that
comes back is a new search; what a level does not ask for stays in the
picture as scenery.

A scene that comes back also looks new: round 2 plays it flipped left to
right, and rounds 3 and 4 play its second drawing (the same room with the
objects hidden elsewhere, id "<scene id>b" in the VARIANT_WORLD of
levels_drawn.json), round 4 flipped. Without a second drawing, rounds 3
and 4 play the first one. A drawing may lack a few of the scene's objects
(the generator left them out); its levels choose among those it has.

The order is fixed by SEED and the planned number of scenes, so a level
keeps its place and id as scenes are added: a scene not drawn yet is left
out, and the levels after it close the gap.

The scenes of the history world (HISTORY_WORLD) come before all of them:
each is one level of its own that asks for every object.

Run with any Python 3:
    python tool/scenes/build_catalog.py
"""

import json
import os
import random

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
SPEC = os.path.join(ROOT, "tool", "scenes", "levels_drawn.json")
CATALOG = os.path.join(ROOT, "assets", "levels", "catalog.json")

# The world in levels_drawn.json that holds the scenes.
SCENE_WORLD = "scenes"
# The world in levels_drawn.json that holds the second drawings.
VARIANT_WORLD = "variants"
# The world in levels_drawn.json that holds the historical places.
HISTORY_WORLD = "history"
# Objects asked for in each round, out of a scene's 25.
ROUND_COUNTS = (15, 18, 21, 25)
# Every 5th level is Zorlu and every 10th Usta (LevelDifficulty in the
# app): they ask for at least this many.
CHALLENGING, HARD = 21, 25
# Levels that must pass before a scene comes back.
MIN_GAP = 20
# Round 1, by scene number: the newer scenes (12 on, drawn with two object
# lists) take turns with the older ones, and scenes that look alike (shops,
# places by the water, places with food) are kept apart. Scene 21 is not
# drawn yet; scenes not listed here follow in number order.
FIRST_ROUND = (12, 1, 15, 4, 17, 8, 13, 2, 19, 11, 20, 7, 14, 5, 21, 16, 9, 18, 6, 3, 10)
SEED = 20261213


def first_round(numbers):
    """Round 1: FIRST_ROUND, then the scenes it does not list."""
    order = [n for n in FIRST_ROUND if n in numbers]
    return order + [n for n in sorted(numbers) if n not in order]


def round_orders(numbers, rounds, gap, seed):
    """Scene numbers (1-based) of each round, out of the drawn ones in
    numbers: round 1 as first_round lays it out, the others shuffled so a
    scene is never played again within gap levels."""
    rng = random.Random(seed)
    count = len(numbers)
    orders = [first_round(numbers)]
    last = {n: i for i, n in enumerate(orders[0])}  # level index, 0-based
    position = count
    for _ in range(rounds - 1):
        for _attempt in range(1000):
            pool = list(numbers)
            rng.shuffle(pool)
            order, ok = [], True
            at = position
            for _ in range(count):
                # The scene played longest ago among those allowed, with a
                # little chance, keeps the order from looking mechanical.
                # A scene that was a Zorlu or Usta level last time is not
                # one again: it would ask for all its objects twice.
                allowed = [
                    n for n in pool
                    if at - last[n] > gap and ((at + 1) % 5 or (last[n] + 1) % 5)
                ]
                if not allowed:
                    ok = False
                    break
                pick = rng.choice(allowed[:3]) if len(allowed) > 2 else allowed[0]
                pool.remove(pick)
                order.append(pick)
                at += 1
            if ok:
                break
        else:
            raise SystemExit("no order keeps the gap; lower MIN_GAP")
        for i, n in enumerate(order):
            last[n] = position + i
        position += count
        orders.append(order)
    return orders


def wanted(round_index, number):
    """How many objects the level played number-th (from 1) asks for."""
    count = ROUND_COUNTS[round_index]
    if number % 10 == 0:
        return max(count, HARD)
    if number % 5 == 0:
        return max(count, CHALLENGING)
    return count


def least(number):
    """Fewest objects the level played number-th (from 1) may ask for."""
    if number % 10 == 0:
        return HARD
    if number % 5 == 0:
        return CHALLENGING
    return ROUND_COUNTS[0]


def choice(object_ids, asked, count, seed):
    """count of the drawing's ids, those asked for least often before (asked
    counts them) first, so a drawing seen again asks for what was left
    out; ties go by a fixed shuffle of the drawing."""
    ids = list(object_ids)
    random.Random(seed).shuffle(ids)
    ids.sort(key=lambda i: asked[i])  # stable: the shuffle breaks ties
    return ids[: min(count, len(ids))]


def main():
    with open(SPEC, encoding="utf-8") as f:
        spec = json.load(f)
    def built(world_id):
        world = next((w for w in spec["worlds"] if w["id"] == world_id), {"levels": []})
        for number, level in enumerate(world["levels"], start=1):
            asset = f"assets/levels/{world_id}/level_{number:02d}.json"
            if os.path.exists(os.path.join(ROOT, asset)):
                yield number, level, asset

    variants = {level["id"]: (level, asset) for _, level, asset in built(VARIANT_WORLD)}
    scenes = {}
    for number, level, asset in built(SCENE_WORLD):
        searched = [o["id"] for o in level["objects"] if not o.get("keep")]
        second = variants.get(level["id"] + "b")
        if second:
            again = [o["id"] for o in second[0]["objects"] if not o.get("keep")]
            scenes[number] = (level, searched, asset, again, second[1])
        else:
            scenes[number] = (level, searched, asset, searched, asset)

    def drawing(n, r, need):
        """(ids, asset) a round plays scene n with: the second drawing from
        round 3 on, unless it has fewer than need objects and the first has
        them."""
        level, searched, asset, again, second = scenes[n]
        if r >= 2 and (len(again) >= need or len(searched) < need):
            return again, second
        return searched, asset

    def enough(n, r, i):
        """Scene n can be the round's i-th level."""
        return len(drawing(n, r, least(first + i))[0]) >= least(first + i)

    levels = [
        {"id": level["id"], "title": level["title"], "asset": asset}
        for _, level, asset in built(HISTORY_WORLD)
    ]
    asked = {}  # asset -> id -> times asked for so far
    numbers = sorted(scenes)
    # A gap as long as the scenes allow: a round reorders all of them.
    gap = min(MIN_GAP, len(numbers) - 6)
    for r, order in enumerate(round_orders(numbers, len(ROUND_COUNTS), gap, SEED)):
        first = len(levels) + 1
        needs = [wanted(r, first + i) for i in range(len(order))]
        # A drawing may lack a few objects; a Zorlu or Usta level it cannot
        # fill trades places with the nearest scene of the round that can.
        for i in range(len(order)):
            if enough(order[i], r, i):
                continue
            for j in sorted(range(len(order)), key=lambda j: abs(j - i)):
                if enough(order[j], r, i) and enough(order[i], r, j):
                    order[i], order[j] = order[j], order[i]
                    break
        for i, need in enumerate(needs):
            n = order[i]
            level = scenes[n][0]
            ids, asset = drawing(n, r, least(first + i))
            seen = asked.setdefault(asset, {k: 0 for k in ids})
            find = choice(ids, seen, need, f"{SEED}/{level['id']}")
            for k in find:
                seen[k] += 1
            entry = {
                "id": f"{level['id']}_r{r + 1}",
                "title": level["title"],
                "asset": asset,
                "find": find,
            }
            if r % 2 == 1:
                entry["mirror"] = True
            levels.append(entry)

    catalog = {"worlds": [{"id": "world_main", "title": "Gizli Dünya", "levels": levels}]}
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as f:
        json.dump(catalog, f, ensure_ascii=False, indent=2)
        f.write("\n")
    # The closest a scene comes back, as a check on the order.
    seen_at, closest = {}, len(levels)
    for i, entry in enumerate(levels):
        if "find" not in entry:
            continue
        scene = entry["id"].rsplit("_r", 1)[0]
        if scene in seen_at:
            closest = min(closest, i - seen_at[scene])
        seen_at[scene] = i
    print(f"{len(levels)} levels from {len(scenes)} scenes; a scene comes back after {closest} levels at the soonest")


if __name__ == "__main__":
    main()
