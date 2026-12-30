"""Makes the folder of a trial city out of the game's first place, to try the
download with before a real city is drawn:

    python tool/packs/make_trial.py build/packs/trial
    python tool/packs/build_pack.py build/packs/trial build/packs/out http://<address>:8000

It stands where Efes will. Never publish it.
"""

import json
import os
import shutil
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
ID = "trial"


def load(*path):
    with open(os.path.join(ROOT, *path), encoding="utf-8") as f:
        return json.load(f)


def main(folder):
    def moved(data):
        """[data] with every picture and file of the game taken along."""
        if isinstance(data, str) and data.startswith("assets/"):
            name = data.removeprefix("assets/")
            to = os.path.join(folder, "files", name)
            os.makedirs(os.path.dirname(to), exist_ok=True)
            if not os.path.exists(to):
                if data.endswith(".json"):
                    level = moved(load(data))
                    level["id"] = f"{ID}_{level['id']}"
                    write(to, level)
                else:
                    shutil.copyfile(os.path.join(ROOT, data), to)
            return f"packs/{ID}/{name}"
        if isinstance(data, list):
            return [moved(item) for item in data]
        if isinstance(data, dict):
            return {moved(key): moved(value) for key, value in data.items()}
        return data

    def write(path, data):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(data, f, ensure_ascii=False)

    journey = load("assets", "levels", "journey.json")
    city, efes = journey["places"][:2]
    landmark = city["landmarks"][0]
    levels = {level["id"]: level for level in load("assets", "levels", "catalog.json")["worlds"][0]["levels"]}
    story = load("assets", "levels", "treasures.json")
    treasure = next(t for t in story["treasures"] if t["place"] == landmark["title"])

    place = {
        "title": efes["title"],
        "sign": efes["sign"],
        "map": city["map"],
        "landmarks": [{**landmark, "title": "Deneme Yeri", "levels": [f"{ID}_{id}" for id in landmark["levels"]]}],
    }
    write(os.path.join(folder, "pack.json"), {"id": ID, "title": efes["title"], "version": 1, "order": 1})
    write(
        os.path.join(folder, "content.json"),
        moved({
            "levels": [{**levels[id], "id": f"{ID}_{id}"} for id in landmark["levels"]],
            "place": place,
            "treasures": {**story, "treasures": [{**treasure, "place": "Deneme Yeri"}]},
        }),
    )


if __name__ == "__main__":
    main(sys.argv[1])
