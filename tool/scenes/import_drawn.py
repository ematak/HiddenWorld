"""Turns drawn scenes into levels.

Each level in levels_drawn.json has, in art_source/drawn/<level id>/, a
picture with every object (full.jpg) and the same picture with the objects
painted out (empty.jpg), and its objects drawn alone on a magenta sheet
(icons.jpg, or icons_a.jpg and icons_b.jpg for a long list). Where the two differ, an object was. For each object
this cuts its pixels out of full.jpg as a sprite, makes a tray icon and a hit
polygon, and writes the level JSON; empty.jpg becomes the scene.

Run with Blender's Python, which has numpy and can read and write images:

    blender -b --factory-startup --python-exit-code 1 -P tool/scenes/import_drawn.py -- [--level ID]

It also writes a check picture per level to build/scene_preview/, showing
each object's outline, so a bad cut is easy to spot.
"""

import hashlib
import json
import os
import subprocess
import sys
import tempfile
from collections import deque

import bpy
import numpy as np

ROOT = os.getcwd()
SPEC = os.path.join(ROOT, "tool", "scenes")
SOURCE = os.path.join(ROOT, "art_source", "drawn")

# A pixel belongs to an object where the pictures differ by more than this,
# after a small blur that ignores JPEG noise.
DIFF_THRESHOLD = 0.08
BLUR = 2  # Box blur radius, px.
GROW = 4  # Joins the thin parts of an object (cage bars, a chain), px.
SEED_REACH = 60  # How far from 'at' the object may start, px.
MIN_PIXELS = 300  # Smaller cuts are a mistake in the spec or the pictures.
ICON_SIZE = 192
MAX_POLYGON = 32
# Icons leave out what changed only a little: the glow of a lamp on the
# wall, a soft shadow.
ICON_THRESHOLD = 0.2
ICON_CLOSE = 12
# An icon drops loose bits smaller than this share of its biggest part.
ICON_SPECK = 0.12
# What of an object goes into its sprite: pixels that changed more than
# this, grown by SPRITE_MARGIN px and faded out over SPRITE_FEATHER px.
SPRITE_THRESHOLD = 0.12
SPRITE_MARGIN = 2
SPRITE_FEATHER = 2
# Pixels that changed more than this make an object's body.
CORE_THRESHOLD = 0.2
# A loose piece joins an object at most this many px away, if it is at most
# this share of the object's size.
ORPHAN_GAP = 30
ORPHAN_SHARE = 0.5
# A piece at most ORPHAN_TOUCH px away touches the object.
ORPHAN_TOUCH = 4
ORPHAN_TOUCH_SHARE = float("inf")
BOX_MARGIN = 24
# Image generators tend to paint pale, pastel scenes; the game wants bright
# colour. How strongly dull colours are lifted (0 leaves the picture as
# drawn); a level may set its own "vivid".
VIVID = 0.6


def vivid(rgb, strength):
    """A little more contrast, and more saturation for dull colours than for
    colours that are already strong, so nothing turns garish. The same
    change on the full and the empty picture keeps them matching."""
    if strength <= 0:
        return rgb
    out = np.clip((rgb - 0.5) * (1 + 0.2 * strength) + 0.5 - 0.04 * strength, 0, 1)
    grey = (out * np.array([0.299, 0.587, 0.114], np.float32)).sum(axis=2, keepdims=True)
    hi, lo = out.max(axis=2, keepdims=True), out.min(axis=2, keepdims=True)
    spread = hi - lo
    # Browns and oranges (wood, sand, straw) are lifted far less, or a
    # wooden room turns orange.
    r, g, bl = out[..., :1], out[..., 1:2], out[..., 2:]
    warm = (r >= g) & (g >= bl) & (spread > 0.02)
    hue = np.where(warm, 60 * (g - bl) / np.maximum(spread, 1e-6), 180)
    wood = np.exp(-(((hue - 28) / 18) ** 2))
    boost = 1 + strength * (1 - spread) * (1 - 0.8 * wood)
    return np.clip(grey + (out - grey) * boost, 0, 1).astype(np.float32)


def load(path, size=None):
    """RGB pixels, top row first; scaled to size (w, h) when given."""
    image = bpy.data.images.load(path)
    if size and tuple(image.size) != tuple(size):
        image.scale(*size)
    w, h = image.size
    pixels = np.array(image.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1]
    bpy.data.images.remove(image)
    return pixels[..., :3]


def save(path, rgba, file_format="PNG"):
    h, w = rgba.shape[:2]
    image = bpy.data.images.new("out", w, h, alpha=rgba.shape[2] == 4)
    if rgba.shape[2] == 3:
        rgba = np.concatenate([rgba, np.ones((h, w, 1), np.float32)], axis=2)
    image.pixels = rgba[::-1].ravel()
    image.filepath_raw = path
    image.file_format = file_format
    if file_format == "PNG":
        image.save()
    else:
        image.save(quality=WEBP_QUALITY if file_format == "WEBP" else 92)
    bpy.data.images.remove(image)


# Real-ESRGAN (realesrgan-ncnn-vulkan), the upscaler for drawn pictures,
# kept with the other tools outside the project.
UPSCALER = os.path.join(os.environ.get("LOCALAPPDATA", ""), "HiddenWorldTools", "realesrgan", "realesrgan-ncnn-vulkan.exe")
UPSCALE_MODEL = "realesr-animevideov3"


# WebP quality of the scenes and their sprites: small in the app, with no
# loss to be seen (40 dB).
WEBP_QUALITY = 90

# WebP quality of the icons in the list of objects to find.
ICON_WEBP_QUALITY = 90


def sharpen(path, factor, dest):
    """Writes to dest a WebP of the picture at path, factor times larger,
    drawn out by Real-ESRGAN so it stays crisp when the player zooms in,
    and removes the picture at path. The level JSON gives sizes as shares
    of the scene, so they need no change."""
    if not os.path.exists(UPSCALER):
        sys.exit(f"upscaler not found: {UPSCALER}")
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "up.png")
        subprocess.run(
            [UPSCALER, "-i", path, "-o", out, "-n", UPSCALE_MODEL, "-s", str(factor)],
            check=True, capture_output=True,
        )
        image = bpy.data.images.load(out)
        settings = bpy.context.scene.render.image_settings
        settings.file_format = "WEBP"
        settings.quality = WEBP_QUALITY
        settings.color_mode = "RGBA" if path.endswith(".png") else "RGB"
        image.save_render(dest, scene=bpy.context.scene)
        bpy.data.images.remove(image)
    os.remove(path)


def resized(rgba, width, height):
    """rgba scaled to width x height, edges kept clean: colour is scaled
    premultiplied by alpha."""
    h, w = rgba.shape[:2]
    pre = np.concatenate([rgba[..., :3] * rgba[..., 3:], rgba[..., 3:]], axis=2)
    image = bpy.data.images.new("resize", w, h, alpha=True)
    image.pixels = pre[::-1].ravel()
    image.scale(width, height)
    out = np.array(image.pixels[:], dtype=np.float32).reshape(height, width, 4)[::-1].copy()
    bpy.data.images.remove(image)
    a = out[..., 3:]
    out[..., :3] = np.where(a > 1e-4, out[..., :3] / np.maximum(a, 1e-4), 0)
    return np.clip(out, 0, 1)


# A composed level places each icon of the sheet in the empty picture
# where the full picture had the object, with a soft contact shadow.
SHADOW_BLUR = 5
SHADOW_SHIFT = (3, 5)  # x, y, px.
SHADOW_STRENGTH = 0.3
COMPOSE_PAD = 12
# No placed object is longer than this share of the scene's width (a level
# may scale it with "size"): small things among the clutter, not props.
COMPOSE_MAX = 1 / 14
# A placed object takes on some of the light and colour around it, so it
# does not stand out from the painting.
AMBIENT_MIX = 0.18
# Report a seam of at least this many pixels.
SEAM_PIXELS = 25
# Each object's own size factor: most lie between these.
SIZE_LOW, SIZE_HIGH = 0.95, 1.9
# A few tiny ones, for the sharp-eyed.
TINY_SHARE = 0.15
TINY_LOW, TINY_HIGH = 0.5, 0.7
# Two placed objects closer than this share of the width are reported:
# side by side they are found together.
CROWD = 1 / 8


def variety(level, object_id):
    """A size factor of its own for each object, the same on every run.
    The level's objects are put in a fixed shuffled order and spread over
    the sizes in that order, so no two share a size: a few are tiny
    (TINY_SHARE of them, from TINY_LOW to TINY_HIGH), the rest run from
    SIZE_LOW up to SIZE_HIGH."""
    def seed(i):
        return hashlib.md5(f"{level['id']}/{i}".encode()).hexdigest()
    ids = sorted((o["id"] for o in level["objects"] if not o.get("keep")), key=seed)
    n = len(ids)
    tiny = max(1, round(n * TINY_SHARE))
    r = ids.index(object_id)
    if r < tiny:
        return TINY_LOW + (TINY_HIGH - TINY_LOW) * r / max(1, tiny - 1)
    return SIZE_LOW + (SIZE_HIGH - SIZE_LOW) * (r - tiny) / max(1, n - tiny - 1)


# How far a placed object may slide along its surface, and how much the
# surface under it may differ from where it was drawn, to keep it on the
# same shelf or floor.
SLIDE_REACH = 480
SLIDE_STEP = 16
SURFACE_MATCH = 0.1


def slide(cw, ch, x0, y0, centres, empty, apart):
    """How far to move a placed object sideways so that it stands apart
    from those placed before, on the same surface; 0 if it already does or
    no such place is near."""
    h, w = empty.shape[:2]

    def free(x):
        cx, cy = x + cw / 2, y0 + ch / 2
        return all(np.hypot(cx - px, cy - py) >= apart for px, py in centres)

    if free(x0):
        return 0
    pad = COMPOSE_PAD
    foot = y0 + ch - pad

    def surface(x):
        return empty[max(0, foot - 6) : foot + 4, x + pad : x + cw - pad].reshape(-1, 3).mean(axis=0)

    home = surface(x0)
    for d in sorted(range(-SLIDE_REACH, SLIDE_REACH + 1, SLIDE_STEP), key=abs):
        x = x0 + d
        if d == 0 or x < 0 or x + cw > w:
            continue
        if free(x) and np.abs(surface(x) - home).max() < SURFACE_MATCH:
            return d
    return 0


def compose(icon, body_box, fit, longest, ambient):
    """The icon scaled to sit in body_box (x0, y0, x1, y1), bottom centre
    on the box's bottom centre, over its shadow. Returns the sprite (rgba),
    its place in the scene (x0, y0) and the icon's own mask."""
    bx0, by0, bx1, by1 = body_box
    ih, iw = icon.shape[:2]
    scale = min((bx1 - bx0) / iw, (by1 - by0) / ih, longest / max(iw, ih)) * fit
    nw, nh = max(1, round(iw * scale)), max(1, round(ih * scale))
    placed = resized(icon, nw, nh)
    # Light: as bright as its surroundings, a little of their colour.
    luma = np.array([0.299, 0.587, 0.114], np.float32)
    seen = placed[..., 3] > 0.5
    own = float((placed[..., :3][seen] @ luma).mean()) if seen.any() else 0.5
    around = float(ambient @ luma)
    placed[..., :3] *= np.clip((around / max(own, 1e-3)) ** 0.3, 0.75, 1.1)
    placed[..., :3] = np.clip(placed[..., :3] * (1 - AMBIENT_MIX) + ambient * AMBIENT_MIX, 0, 1)
    pad = COMPOSE_PAD
    cw, ch = nw + 2 * pad, nh + 2 * pad
    alpha = np.zeros((ch, cw), np.float32)
    alpha[pad : pad + nh, pad : pad + nw] = placed[..., 3]
    sx, sy = SHADOW_SHIFT
    shadow = np.zeros_like(alpha)
    shadow[sy:, sx:] = alpha[: ch - sy, : cw - sx]
    shadow = box_blur(shadow, SHADOW_BLUR) * SHADOW_STRENGTH
    rgb = np.zeros((ch, cw, 3), np.float32)
    rgb[pad : pad + nh, pad : pad + nw] = placed[..., :3]
    out_a = alpha + shadow * (1 - alpha)
    out_rgb = np.where(out_a[..., None] > 1e-4, rgb * alpha[..., None] / np.maximum(out_a, 1e-4)[..., None], 0)
    sprite = np.concatenate([out_rgb, out_a[..., None]], axis=2)
    x0 = round((bx0 + bx1) / 2 - nw / 2) - pad
    y0 = by1 - nh - pad
    return sprite, x0, y0, alpha > 0.5


def without_key(icon, reach=5):
    """The icon without the sheet's magenta: along its edges and in what is
    thinner than that, such as a net or hair, the background shines through
    even where it looks solid. That share is taken out of the colour, and out
    of the alpha. Things that are pink or purple themselves keep it: only what
    goes beyond their inside is taken."""
    rgb, alpha = icon[..., :3], icon[..., 3]
    key = np.clip(np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1], 0, 0.95)
    solid = alpha > 0.9
    inside = solid & ~grow(np.pad(~solid, reach, constant_values=True), reach)[reach:-reach, reach:-reach]
    own = float(np.median(key[inside])) if inside.sum() > 0.15 * solid.sum() else 0.0
    share = np.where(inside, 0, np.clip(key - own, 0, 0.95))[..., None]
    clean = np.clip((rgb - share * SHEET_KEY) / (1 - share), 0, 1)
    return np.concatenate([clean, alpha[..., None] * (1 - share)], axis=2)


def save_scaled(path, rgba, width, height):
    h, w = rgba.shape[:2]
    image = bpy.data.images.new("icon", w, h, alpha=True)
    image.pixels = rgba[::-1].ravel()
    image.scale(width, height)
    if path.endswith(".webp"):
        # WebP keeps the app small; "Standard" keeps the colours as drawn.
        scene = bpy.context.scene
        scene.view_settings.view_transform = "Standard"
        scene.view_settings.look = "None"
        settings = scene.render.image_settings
        settings.file_format = "WEBP"
        settings.quality = ICON_WEBP_QUALITY
        settings.color_mode = "RGBA"
        image.save_render(path, scene=scene)
    else:
        image.filepath_raw = path
        image.file_format = "PNG"
        image.save()
    bpy.data.images.remove(image)


def box_blur(a, r):
    if r <= 0:
        return a
    p = np.pad(a, r, mode="edge")
    c = p.cumsum(0).cumsum(1)
    c = np.pad(c, ((1, 0), (1, 0)))
    k = 2 * r + 1
    return (c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]) / (k * k)


def grow(mask, r):
    out = mask.copy()
    for _ in range(r):
        m = out.copy()
        m[1:] |= out[:-1]
        m[:-1] |= out[1:]
        m[:, 1:] |= out[:, :-1]
        m[:, :-1] |= out[:, 1:]
        out = m
    return out


def nearest_on(mask, x, y, reach):
    h, w = mask.shape
    y0, y1, x0, x1 = max(0, y - reach), min(h, y + reach + 1), max(0, x - reach), min(w, x + reach + 1)
    ys, xs = np.nonzero(mask[y0:y1, x0:x1])
    if len(xs) == 0:
        return None
    d = (xs + x0 - x) ** 2 + (ys + y0 - y) ** 2
    i = int(d.argmin())
    return int(xs[i] + x0), int(ys[i] + y0)


def split(mask, seeds):
    """Grows every seed (x, y, label) through the mask at once: each pixel
    goes to the object it is nearest to along the mask, so touching objects
    part along the middle. Returns a label image, 0 where no object."""
    h, w = mask.shape
    labels = np.zeros((h, w), np.int32)
    queue = deque()
    for x, y, k in seeds:
        labels[y, x] = k
        queue.append((x, y))
    while queue:
        x, y = queue.popleft()
        k = labels[y, x]
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not labels[ny, nx]:
                labels[ny, nx] = k
                queue.append((nx, ny))
    return labels


def components(mask):
    """Connected pieces of a mask, as a label image (0 outside) and a list
    of (ys, xs) per piece, label i at index i - 1."""
    h, w = mask.shape
    out = np.zeros((h, w), np.int32)
    pieces = []
    for y, x in zip(*np.nonzero(mask)):
        if out[y, x]:
            continue
        n = len(pieces) + 1
        out[y, x] = n
        queue = deque([(x, y)])
        ys, xs = [], []
        while queue:
            cx, cy = queue.popleft()
            ys.append(cy)
            xs.append(cx)
            for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not out[ny, nx]:
                    out[ny, nx] = n
                    queue.append((nx, ny))
        pieces.append((np.array(ys), np.array(xs)))
    return out, pieces


def spread(labels, mask):
    """Grows every labelled pixel through the mask's unlabelled pixels at
    once, so each goes to the label nearest along the mask. A negative
    label is a wall."""
    h, w = labels.shape
    queue = deque((int(x), int(y)) for y, x in zip(*np.nonzero(labels > 0)))
    while queue:
        x, y = queue.popleft()
        k = labels[y, x]
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and labels[ny, nx] == 0:
                labels[ny, nx] = k
                queue.append((nx, ny))


def clip_to_boxes(labels, boxes):
    h, w = labels.shape
    for k, (bx0, by0, bx1, by1) in boxes.items():
        outside = np.ones((h, w), bool)
        outside[by0:by1, bx0:bx1] = False
        labels[(labels == k) & outside] = 0


# A changed piece outside every box that touches one searched object and
# is small beside it is a bit of that object its box missed (an antler, a
# tail, a blade's edge); left out, it would stay behind once the object is
# found.
EDGE_TOUCH = 3
EDGE_SHARE = 0.35


def claim_edges(level, labels, joined):
    pieces, _ = components(joined & (labels == 0))
    claimed = np.zeros_like(joined)
    sizes = np.bincount(labels.ravel(), minlength=len(level["objects"]) + 1)
    for p in range(1, pieces.max() + 1):
        piece = pieces == p
        ys, xs = np.nonzero(piece)
        y0, y1 = max(0, ys.min() - EDGE_TOUCH), ys.max() + EDGE_TOUCH + 1
        x0, x1 = max(0, xs.min() - EDGE_TOUCH), xs.max() + EDGE_TOUCH + 1
        ring = grow(piece[y0:y1, x0:x1], EDGE_TOUCH)
        touching = [
            k for k in set(np.unique(labels[y0:y1, x0:x1][ring])) - {0}
            if k > 0 and not level["objects"][k - 1].get("keep")
            # "only_box": what its box leaves out is redrawn scenery, not a bit of it.
            and not level["objects"][k - 1].get("only_box")
        ]
        if not touching:
            continue
        k = max(touching, key=lambda k: (labels[y0:y1, x0:x1][ring] == k).sum())
        if len(xs) <= EDGE_SHARE * sizes[k]:
            labels[piece] = k
            claimed |= piece
    return labels, claimed


def segment(level, joined, core, boxes):
    """Which object every changed pixel belongs to (0: none).

    The bodies first: the strongly changed pixels, where objects that do not
    really touch stay apart. Each seed takes its whole body, so a big
    object's far edge is not handed to a small neighbour. A loose piece (a
    lollipop stick seen through glass, a balloon string) joins an object
    within ORPHAN_GAP px if it is small next to it and fits its box; other
    pieces are things the generator also removed and stay out. Then the
    faint changes around the bodies (edges, soft shadows) go to the nearest
    body."""
    h, w = joined.shape
    core = core & joined
    labels = np.zeros((h, w), np.int32)
    seeds = []
    for k, obj in enumerate(level["objects"], start=1):
        # 'also' names more points of an object drawn in separate pieces.
        for at in [obj["at"], *obj.get("also", [])]:
            seed = nearest_on(core, *at, SEED_REACH) or nearest_on(joined, *at, SEED_REACH)
            if seed is None:
                sys.exit(f"{level['id']}: nothing differs near {obj['id']} at {at}")
            seeds.append((*seed, k))
    for x, y, k in seeds:
        labels[y, x] = k
    spread(labels, core)
    clip_to_boxes(labels, boxes)

    # Loose pieces of the bodies' mask nobody reached.
    pieces_map, pieces = components(core & (labels == 0))
    # An object's size counts its faint edges too: a pale object has a small
    # body next to its own antlers or chain.
    extent = labels.copy()
    spread(extent, joined)
    sizes = np.bincount(extent.ravel(), minlength=len(level["objects"]) + 1)
    wall = np.zeros((h, w), bool)
    for ys, xs in pieces:
        y0, y1 = max(0, ys.min() - ORPHAN_GAP), min(h, ys.max() + ORPHAN_GAP + 1)
        x0, x1 = max(0, xs.min() - ORPHAN_GAP), min(w, xs.max() + ORPHAN_GAP + 1)
        piece = np.zeros((y1 - y0, x1 - x0), bool)
        piece[ys - y0, xs - x0] = True
        near = labels[y0:y1, x0:x1]
        # Only an object whose box holds the whole piece may take it.
        def holds(k):
            if k not in boxes:
                return True
            bx0, by0, bx1, by1 = boxes[k]
            return xs.min() >= bx0 and xs.max() < bx1 and ys.min() >= by0 and ys.max() < by1

        owner, gap = 0, 0
        ring = piece
        for gap in range(1, ORPHAN_GAP + 1):
            ring = grow(ring, 1)
            hit = [k for k in near[ring & (near > 0)] if holds(int(k))]
            if hit:
                owner = int(np.bincount(hit).argmax())
                break
        # A piece that touches an object is part of it (a watch's case and
        # chain, a flower's other blooms) whatever its size: only its box,
        # if any, may refuse it. A piece across a gap joins only if it is
        # small next to the object.
        share = ORPHAN_TOUCH_SHARE if gap <= ORPHAN_TOUCH else ORPHAN_SHARE
        if owner and len(ys) <= share * sizes[owner]:
            labels[ys, xs] = owner
        else:
            wall[ys, xs] = True
    labels[wall] = -1
    spread(labels, joined)
    labels[labels < 0] = 0
    clip_to_boxes(labels, boxes)
    return labels


def fill_holes(mask):
    """Pixels the outside cannot reach become part of the object."""
    h, w = mask.shape
    outside = np.zeros_like(mask)
    queue = deque()
    for x in range(w):
        for y in (0, h - 1):
            if not mask[y, x] and not outside[y, x]:
                outside[y, x] = True
                queue.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if not mask[y, x] and not outside[y, x]:
                outside[y, x] = True
                queue.append((x, y))
    while queue:
        x, y = queue.popleft()
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not mask[ny, nx] and not outside[ny, nx]:
                outside[ny, nx] = True
                queue.append((nx, ny))
    return ~outside


def hull(points):
    """Convex hull, counter-clockwise (monotone chain)."""
    pts = sorted(set(points))
    if len(pts) < 3:
        return pts

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


def thin(polygon, limit):
    """Drops the corners that change the shape least until few are left."""
    poly = list(polygon)
    while len(poly) > limit:
        best, best_area = 0, None
        for i in range(len(poly)):
            a, b, c = poly[i - 1], poly[i], poly[(i + 1) % len(poly)]
            area = abs((b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1]))
            if best_area is None or area < best_area:
                best, best_area = i, area
        poly.pop(best)
    return poly


def shrink(mask, r):
    return ~grow(~mask, r)


def largest_blob(mask):
    """Only the biggest connected piece of a mask."""
    h, w = mask.shape
    seen = np.zeros_like(mask)
    best = None
    for y, x in zip(*np.nonzero(mask)):
        if seen[y, x]:
            continue
        blob = []
        queue = deque([(x, y)])
        seen[y, x] = True
        while queue:
            cx, cy = queue.popleft()
            blob.append((cx, cy))
            for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    queue.append((nx, ny))
        if best is None or len(blob) > len(best):
            best = blob
    out = np.zeros_like(mask)
    for x, y in best or ():
        out[y, x] = True
    return out


# Clockwise from west, as (dx, dy) with y pointing down.
_AROUND = [(-1, 0), (-1, -1), (0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1)]


def trace(mask):
    """The outline of a single blob, pixel by pixel (Moore neighbours)."""
    h, w = mask.shape
    ys, xs = np.nonzero(mask)
    start = (int(xs[ys == ys.min()].min()), int(ys.min()))
    outline = [start]
    current, came_from = start, 0  # Entered the start pixel from the west.
    for _ in range(4 * mask.size):
        for turn in range(8):
            d = (came_from + turn) % 8
            nx, ny = current[0] + _AROUND[d][0], current[1] + _AROUND[d][1]
            if 0 <= nx < w and 0 <= ny < h and mask[ny, nx]:
                came_from = (d + 5) % 8  # Back one step, then on clockwise.
                current = (nx, ny)
                break
        else:
            return outline  # A single pixel.
        if current == start:
            return outline
        outline.append(current)
    return outline


def simplify(points, tolerance):
    """Douglas-Peucker on a closed outline."""
    if len(points) < 4:
        return points

    def run(pts):
        if len(pts) < 3:
            return pts
        (x1, y1), (x2, y2) = pts[0], pts[-1]
        length = max(1e-9, ((x2 - x1) ** 2 + (y2 - y1) ** 2) ** 0.5)
        far, far_i = -1, 0
        for i in range(1, len(pts) - 1):
            x, y = pts[i]
            d = abs((y2 - y1) * x - (x2 - x1) * y + x2 * y1 - y2 * x1) / length
            if d > far:
                far, far_i = d, i
        if far <= tolerance:
            return [pts[0], pts[-1]]
        return run(pts[: far_i + 1])[:-1] + run(pts[far_i:])

    half = len(points) // 2
    return run(points[: half + 1])[:-1] + run(points[half:] + [points[0]])[:-1]


def tight_outline(mask, x0, y0):
    """Follows the object's own shape, a little inside its cut so two
    neighbours' outlines never meet."""
    inner = largest_blob(shrink(mask, 3))
    if not inner.any():
        inner = largest_blob(mask)
    outline = simplify(trace(inner), 1.5)
    return [(x + x0, y + y0) for x, y in outline]


def _segments_cross(p, q, a, b):
    def side(o, u, v):
        return (u[0] - o[0]) * (v[1] - o[1]) - (u[1] - o[1]) * (v[0] - o[0])

    return side(p, q, a) * side(p, q, b) < 0 and side(a, b, p) * side(a, b, q) < 0


def _inside(point, poly):
    x, y = point
    hit = False
    for i in range(len(poly)):
        (x1, y1), (x2, y2) = poly[i - 1], poly[i]
        if (y1 > y) != (y2 > y) and x < x1 + (y - y1) * (x2 - x1) / (y2 - y1):
            hit = not hit
    return hit


def overlap(a, b):
    for i in range(len(a)):
        for j in range(len(b)):
            if _segments_cross(a[i - 1], a[i], b[j - 1], b[j]):
                return True
    return _inside(a[0], b) or _inside(b[0], a)


def drop_specks(mask, keep=0.03):
    """Removes the loose bits of a mask but keeps every real part of an
    object: thin bars stay joined to their body, a speck of shadow does not."""
    seen = np.zeros_like(mask)
    blobs = [largest_blob_from(mask, seen, x, y) for y, x in zip(*np.nonzero(mask)) if not seen[y, x]]
    if not blobs:
        return mask
    biggest = max(len(b[0]) for b in blobs)
    out = np.zeros_like(mask)
    for ys, xs in blobs:
        if len(ys) >= biggest * keep:
            out[ys, xs] = True
    return out


def crop_to_alpha(rgba, pad=2):
    ys, xs = np.nonzero(rgba[..., 3] > 0.02)
    if len(xs) == 0:
        return rgba
    h, w = rgba.shape[:2]
    return rgba[max(0, ys.min() - pad) : min(h, ys.max() + pad + 1), max(0, xs.min() - pad) : min(w, xs.max() + pad + 1)]


# The icon sheet's background: a flat magenta no object is painted in.
SHEET_KEY = np.array([1.0, 0.0, 1.0], np.float32)


def _find(folder, name):
    return next((os.path.join(folder, name + ext) for ext in (".png", ".jpg") if os.path.exists(os.path.join(folder, name + ext))), None)


def load_icon_sheets(folder, count, level_id, reach=6):
    """The level's icons, in the order of its objects: from one sheet
    (icons), or for a long list from two (icons_a with the first half,
    rounded up, and icons_b with the rest). None if the level has none."""
    single = _find(folder, "icons")
    if single:
        return read_icon_sheet(single, count, level_id, reach)
    first, second = _find(folder, "icons_a"), _find(folder, "icons_b")
    if first is None and second is None:
        return None
    if first is None or second is None:
        sys.exit(f"{level_id}: icons_a and icons_b go together")
    half = (count + 1) // 2
    return read_icon_sheet(first, half, level_id, reach) + read_icon_sheet(second, count - half, level_id, reach)


def read_icon_sheet(path, count, level_id, reach=6):
    """The objects drawn one by one on a flat magenta sheet, read row by
    row, left to right. Parts closer than reach pixels count as one object;
    a level raises it ("sheet_reach") when an icon is drawn in pieces, such
    as a pair of dice."""
    sheet = load(path)
    h, w = sheet.shape[:2]
    # Distance from magenta; the ramp gives soft, clean edges.
    distance = np.abs(sheet - SHEET_KEY).max(axis=2)
    alpha = np.clip((distance - 0.25) / 0.3, 0, 1)
    solid = fill_holes(alpha > 0.5)
    blobs = []
    seen = np.zeros_like(solid)
    joined = grow(solid, reach)  # Keeps a chain or a handle with its object.
    for y, x in zip(*np.nonzero(joined)):
        if seen[y, x]:
            continue
        blob = largest_blob_from(joined, seen, x, y)
        if len(blob[0]) > h * w * 0.001:
            blobs.append(blob)
    if len(blobs) != count:
        sys.exit(f"{level_id}: {os.path.basename(path)} has {len(blobs)} objects, it should have {count}")
    # Rows: a new row starts where an object's centre is below the previous
    # row's tallest object.
    boxes = [(xs.min(), ys.min(), xs.max() + 1, ys.max() + 1) for ys, xs in blobs]
    order = sorted(range(len(boxes)), key=lambda i: (boxes[i][1] + boxes[i][3]) / 2)
    rows, row, row_bottom = [], [], -1
    for i in order:
        top, bottom = boxes[i][1], boxes[i][3]
        if row and (top + bottom) / 2 > row_bottom:
            rows.append(row)
            row, row_bottom = [], -1
        row.append(i)
        row_bottom = max(row_bottom, bottom)
    rows.append(row)
    icons = []
    for row in rows:
        for i in sorted(row, key=lambda i: boxes[i][0]):
            x0, y0, x1, y1 = boxes[i]
            region = np.zeros((y1 - y0, x1 - x0), bool)
            ys, xs = blobs[i]
            region[ys - y0, xs - x0] = True
            a = alpha[y0:y1, x0:x1] * region
            rgb = sheet[y0:y1, x0:x1].copy()
            # Takes the magenta tint out of half-transparent edge pixels.
            rgb[..., 1] = np.maximum(rgb[..., 1], np.minimum(rgb[..., 0], rgb[..., 2]) * (1 - a))
            icons.append(crop_to_alpha(np.concatenate([rgb, a[..., None]], axis=2)))
    return icons


def clean_icon(icon, glass):
    """Two kinds of object the magenta sheet spoils. Glass lets the sheet
    through: its pink goes. A purple flower is half taken for the sheet, and
    comes out pale and grey: it gets its colour and body back."""
    rgb, a = icon[..., :3], icon[..., 3]
    low = np.minimum(rgb[..., 0], rgb[..., 2])
    if glass:
        pink = low > rgb[..., 1]
        rgb[..., 0] = np.where(pink, np.minimum(rgb[..., 0], rgb[..., 1] + (rgb[..., 0] - low)), rgb[..., 0])
        rgb[..., 2] = np.where(pink, np.minimum(rgb[..., 2], rgb[..., 1]), rgb[..., 2])
    else:
        soft = (a > 0.05) & (a < 0.98) & (np.abs(rgb[..., 0] - rgb[..., 2]) < 0.3) & (low > 0.35)
        rgb[..., 1] = np.where(soft, low * 0.55, rgb[..., 1])
        a[soft] = np.minimum(1, a[soft] * 2.2)


def largest_blob_from(mask, seen, x, y):
    """Marks and returns (ys, xs) of the piece of mask that holds (x, y)."""
    h, w = mask.shape
    xs, ys = [], []
    queue = deque([(x, y)])
    seen[y, x] = True
    while queue:
        cx, cy = queue.popleft()
        xs.append(cx)
        ys.append(cy)
        for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
            if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not seen[ny, nx]:
                seen[ny, nx] = True
                queue.append((nx, ny))
    return np.array(ys), np.array(xs)


def hex_colour(colour):
    return colour if colour.startswith("#") else "#" + colour


def import_level(world, number, level):
    # The files go by number: a level put in before others would write over
    # theirs, so new levels belong at the end of the list.
    there = os.path.join(ROOT, "assets", "levels", world["id"], f"level_{number:02d}.json")
    if os.path.exists(there):
        with open(there, encoding="utf-8") as file:
            owner = json.load(file)["id"]
        if owner != level["id"]:
            raise SystemExit(f"{there} belongs to {owner}: put {level['id']} at the end of the list")
    folder = os.path.join(SOURCE, level["id"])
    full = load(os.path.join(folder, "full.jpg"))
    h, w = full.shape[:2]
    # An image editor may hand back the edited picture at another size with
    # the same framing; it is scaled to match.
    empty = load(os.path.join(folder, "empty.jpg"), (w, h))
    # An object the last picture lost comes from an earlier one, from the
    # same spot: "from_picture" [file, x0, y0, x1, y1].
    for name, px0, py0, px1, py1 in level.get("from_picture", []):
        other = load(os.path.join(folder, name), (w, h))
        full[py0:py1, px0:px1] = other[py0:py1, px0:px1]

    diff = box_blur(np.abs(full - empty).max(axis=2), BLUR)
    # A pair whose empty picture shifted a little everywhere needs a higher
    # bar, set per level.
    # "ignore": areas where the full picture shows something nobody searches
    # for; the game keeps the empty scene there.
    for ix0, iy0, ix1, iy1 in level.get("ignore", []):
        diff[iy0:iy1, ix0:ix1] = 0
    changed = diff > level.get("threshold", DIFF_THRESHOLD)
    # Colour is lifted after the two pictures are compared.
    strength = level.get("vivid", VIVID)
    full, empty = vivid(full, strength), vivid(empty, strength)
    core = diff > CORE_THRESHOLD
    # An object the empty picture left a look-alike blob for (a coconut
    # turned into a brown patch) changed only a little: its own
    # "threshold" lowers the bar inside its box.
    for obj in level["objects"]:
        if "threshold" in obj:
            bx0, by0, bx1, by1 = obj["box"]
            low = diff[by0:by1, bx0:bx1] > obj["threshold"]
            changed[by0:by1, bx0:bx1] |= low
            core[by0:by1, bx0:bx1] |= low
    joined = grow(changed, GROW)

    # A box is drawn by eye on a small preview; the margin keeps it from
    # clipping the object's own edge.
    boxes = {
        k: [max(0, obj["box"][0] - BOX_MARGIN), max(0, obj["box"][1] - BOX_MARGIN), obj["box"][2] + BOX_MARGIN, obj["box"][3] + BOX_MARGIN]
        for k, obj in enumerate(level["objects"], start=1)
        if "box" in obj
    }
    labels = segment(level, joined, core, boxes)
    labels, claimed = claim_edges(level, labels, joined)

    sprite_dir = os.path.join(ROOT, "assets", "images", "sprites")
    icon_dir = os.path.join(ROOT, "assets", "images", "objects")
    scene_dir = os.path.join(ROOT, "assets", "images", "scenes", world["id"])
    level_dir = os.path.join(ROOT, "assets", "levels", world["id"])
    for d in (sprite_dir, icon_dir, scene_dir, level_dir, os.path.join(ROOT, "build", "scene_preview")):
        os.makedirs(d, exist_ok=True)

    # Icons are cut from the scene, so each is the very object the player
    # looks for. A generator redraws whatever it is asked for, so a sheet
    # of icons it drew never quite matches the scene; a level may still
    # opt into one with "use_sheet" (then "sheet_unused" lists sheet places,
    # 1-based row by row, of objects the empty picture left in the scene).
    sheet_icons = None
    if level.get("use_sheet") or level.get("compose"):
        unused = set(level.get("sheet_unused", []))
        # Pieces of scenery named only to keep them ("off_sheet") were never
        # drawn on the sheet; every other object has its place there.
        on_sheet = [k for k, obj in enumerate(level["objects"], start=1) if not obj.get("off_sheet")]
        sheet_icons = load_icon_sheets(
            folder, len(on_sheet) + len(unused), level["id"], level.get("sheet_reach", 6)
        )
        if sheet_icons and unused:
            sheet_icons = [icon for place, icon in enumerate(sheet_icons, start=1) if place not in unused]
        if sheet_icons:
            sheet_icons = dict(zip(on_sheet, sheet_icons))
            for k, obj in enumerate(level["objects"], start=1):
                if k in sheet_icons and (obj.get("icon_purple") or obj.get("icon_glass")):
                    clean_icon(sheet_icons[k], bool(obj.get("icon_glass")))
    background = empty.copy()
    # Whatever else the generator took away, and no object claimed, goes
    # back: it is part of the scene, not something to find, and must not
    # go missing from it.
    left_out = joined & (labels == 0)
    # "keep_empty": the empty picture is the approved scene, and what no
    # object claims is a mistake of the full one; nothing goes back.
    if level.get("keep_empty"):
        left_out = np.zeros_like(left_out)
    # A second copy of a searched object (a redrawing that kept the object
    # where it was and also hid it somewhere new) is not scenery: the pieces
    # at the level's "erase" points stay as the empty picture drew them.
    if level.get("erase"):
        parts, _ = components(left_out)
        for ex, ey in level["erase"]:
            near = parts[max(0, ey - 12) : ey + 13, max(0, ex - 12) : ex + 13]
            found = set(np.unique(near)) - {0}
            if not found:
                sys.exit(f"{level['id']}: nothing to erase at {ex},{ey}")
            left_out &= ~np.isin(parts, list(found))
    if level.get("compose"):
        # A composed level puts back only whole pieces: a changed piece
        # that also holds a searched object stays as the empty picture
        # drew it, all of it, so nothing shows cut off along a line.
        keep_ids_ = np.array([False] + [bool(o.get("keep")) for o in level["objects"]])
        parts, _ = components(joined)
        mixed = set(np.unique(parts[(labels > 0) & ~keep_ids_[labels]])) - {0}
        whole = joined & ~np.isin(parts, list(mixed))
        background[whole] = full[whole]
        left_out = np.zeros_like(left_out)
    else:
        background[left_out] = full[left_out]
    # A piece left right beside a searched object may be a bit of it that
    # its box missed: it would stay in the scene once the object is found.
    pieces, _ = components(left_out & (diff > CORE_THRESHOLD))
    for k, obj in enumerate(level["objects"], start=1):
        if obj.get("keep"):
            continue
        near = grow(labels == k, 3)
        for p in set(np.unique(pieces[near])) - {0}:
            size = int((pieces == p).sum())
            if size >= 150:
                ys, xs = np.nonzero(pieces == p)
                print(f"  check {obj['id']}: {size} px left beside it at {int(xs.mean())},{int(ys.mean())}")
    keep_ids = np.array([False] + [bool(o.get("keep")) for o in level["objects"]])
    check = empty * 0.45
    objects = []
    centres = []  # Of the objects placed so far, in a composed level.
    hulls, tight = [], []
    for k, obj in enumerate(level["objects"], start=1):
        ys, xs = np.nonzero(labels == k)
        if obj.get("keep"):
            # Painted out of empty.jpg but not to be searched for (say, it
            # looks like another object): it goes back into the scene.
            if level.get("compose"):
                continue
            keep = labels == k
            # Only the kept thing itself: a piece of its region that also
            # touches a searched object (half of the plate under it) is
            # that object's, and putting it back would show a cut-off half.
            searched = grow((labels > 0) & (labels != k) & ~keep_ids[labels], 2)
            parts, _ = components(keep)
            ax, ay = obj["at"]
            own = parts[ay, ax]
            for p in set(np.unique(parts[searched & keep])) - {0, own}:
                keep &= parts != p
            background[keep] = full[keep]
            print(f"  {obj['id']}: kept in the scene")
            continue
        if len(xs) < MIN_PIXELS:
            sys.exit(f"{level['id']}: {obj['id']} is only {len(xs)} px; check its 'at' and the pictures")
        pad = 2
        x0, x1 = max(0, xs.min() - pad), min(w, xs.max() + pad + 1)
        y0, y1 = max(0, ys.min() - pad), min(h, ys.max() + pad + 1)
        mask = fill_holes(labels[y0:y1, x0:x1] == k)
        # The empty picture also shifts the object's surroundings a little
        # (a tray, a shelf edge, a shadow). The sprite takes only what
        # really changed, without the loose specks, and fades out over a few
        # pixels, so no ring or straight seam of the full picture shows
        # around it in the scene.
        core = drop_specks(fill_holes(mask & (diff[y0:y1, x0:x1] > obj.get("threshold", SPRITE_THRESHOLD))))
        # A camouflaged object hardly differs from what is behind it in
        # places, which would leave holes and gaps in it: "close" joins its
        # parts over that many px.
        if level.get("close"):
            reach = level["close"]
            room = np.pad(core, reach)
            core = fill_holes(shrink(grow(room, reach), reach))[reach:-reach, reach:-reach]
            mask |= core
        body = grow(core, SPRITE_MARGIN) & mask
        alpha = np.clip(box_blur(body.astype(np.float32), SPRITE_FEATHER) * 1.25, 0, 1)
        rgba = np.concatenate([full[y0:y1, x0:x1], alpha[..., None]], axis=2)
        if level.get("compose"):
            # The sheet's own drawing goes where the object was: the icon
            # and the object in the scene are then the very same picture.
            by, bx = np.nonzero(body)
            box = (x0 + bx.min(), y0 + by.min(), x0 + bx.max() + 1, y0 + by.max() + 1)
            drawn = sheet_icons[k].copy()
            drawn[..., :3] = vivid(drawn[..., :3], strength)
            # "place" [x, y] puts its bottom centre elsewhere: away from a
            # neighbour it would sit beside.
            if "place" in obj:
                px, py = obj["place"]
                bw, bh = box[2] - box[0], box[3] - box[1]
                box = (px - bw // 2, py - bh, px - bw // 2 + bw, py)
            ax0, ay0 = max(0, box[0] - 40), max(0, box[1] - 40)
            ambient = empty[ay0 : box[3] + 40, ax0 : box[2] + 40].reshape(-1, 3).mean(axis=0)
            longest = w * COMPOSE_MAX * level.get("size", 1.0) * obj.get("size", variety(level, obj["id"]))
            rgba, x0, y0, mask = compose(drawn, box, obj.get("fit", 1.0), longest, ambient)
            # "shift" moves it a little.
            dx, dy = obj.get("shift", (0, 0))
            x0, y0 = x0 + dx, y0 + dy
            if "place" not in obj and "shift" not in obj:
                moved = slide(rgba.shape[1], rgba.shape[0], x0, y0, centres, empty, w * CROWD)
                if moved:
                    print(f"  {obj['id']}: slid {moved} px away from a neighbour")
                    x0 += moved
            centres.append((x0 + rgba.shape[1] / 2, y0 + rgba.shape[0] / 2))
            y1, x1 = y0 + rgba.shape[0], x0 + rgba.shape[1]
            if x0 < 0 or y0 < 0 or x1 > w or y1 > h:
                sys.exit(f"{level['id']}: {obj['id']} does not fit in the scene")

        slug = f"{level['id']}_{obj['id']}"
        sprite_path = f"assets/images/sprites/{slug}.webp"
        icon_path = f"assets/images/objects/{slug}.webp"
        if level.get("sharpen"):
            drawn = os.path.join(ROOT, f"assets/images/sprites/{slug}.png")
            save(drawn, rgba)
            sharpen(drawn, level["sharpen"], os.path.join(ROOT, sprite_path))
        else:
            save(os.path.join(ROOT, sprite_path), rgba, "WEBP")
        sw, sh = x1 - x0, y1 - y0
        # "scene_icon" cuts the icon from the scene even when the level uses
        # a sheet.
        if sheet_icons and not obj.get("scene_icon"):
            icon = without_key(sheet_icons[k])
            icon[..., :3] = vivid(icon[..., :3], strength)
        else:
            # The object as it shows in the scene, without the glow or
            # shadow it casts around it.
            # The clearly changed pixels, closed over ICON_CLOSE px so a pale
            # object's own patches join into one shape; the glow outside
            # that shape stays out.
            # An object much like what is behind it (a dark hat on a dark
            # wall) changed too little for that: "icon": "sprite" takes the
            # whole sprite for it.
            # Pieces claimed only so they leave with the object stay out.
            # "icon": "whole" keeps them: they are the object's own parts
            # (a deer's antlers), and the whole sprite is the icon.
            own = body & ~claimed[y0:y1, x0:x1]
            if obj.get("icon") == "whole":
                solid = body
            elif obj.get("icon") == "sprite":
                solid = own
            else:
                strong = drop_specks(own & (diff[y0:y1, x0:x1] > ICON_THRESHOLD))
                solid = own & fill_holes(shrink(grow(strong, ICON_CLOSE), ICON_CLOSE))
                solid = drop_specks(solid, ICON_SPECK)
            icon_alpha = np.clip(box_blur(solid.astype(np.float32), 1) * 1.2, 0, 1)
            icon = crop_to_alpha(np.concatenate([full[y0:y1, x0:x1], icon_alpha[..., None]], axis=2))
        ih, iw = icon.shape[:2]
        scale = min(1.0, ICON_SIZE / max(iw, ih))
        save_scaled(os.path.join(ROOT, icon_path), icon, max(1, round(iw * scale)), max(1, round(ih * scale)))

        my, mx = np.nonzero(mask)
        edge = [(int(x + x0), int(y + y0)) for x, y in zip(mx, my)]
        polygon = thin(hull(edge), MAX_POLYGON)
        tight.append(thin(tight_outline(mask, x0, y0), MAX_POLYGON))
        hulls.append(polygon)
        entry = {"id": obj["id"], "name": obj["name"]}
        if "clue" in obj:
            entry["clue"] = obj["clue"]
        objects.append(
            {
                **entry,
                "icon": icon_path,
                "sprite": {
                    "asset": sprite_path,
                    "left": round(x0 / w, 6),
                    "top": round(y0 / h, 6),
                    "width": round(sw / w, 6),
                    "height": round(sh / h, 6),
                    "layer": 0,
                },
            }
        )
        tint = np.array([(k * 0.37) % 1, (k * 0.61) % 1, (k * 0.83) % 1], np.float32) * 0.6 + 0.4
        region = check[y0:y1, x0:x1]
        region[mask] = region[mask] * 0.3 + tint * 0.7
        print(f"  {obj['id']}: {int(mask.sum())} px, {sw}x{sh}")

    if level.get("compose"):
        centres = [(np.mean([p[0] for p in hl]), np.mean([p[1] for p in hl])) for hl in hulls]
        for i in range(len(centres)):
            for j in range(i + 1, len(centres)):
                d = np.hypot(centres[i][0] - centres[j][0], centres[i][1] - centres[j][1])
                if d < w * CROWD:
                    print(f"  crowd {objects[i]['id']} - {objects[j]['id']}: {int(d)} px")

    # Hulls are generous to tap, but two must never overlap or one tap would
    # find either object: where they do, both get their tight outline.
    polygons = list(hulls)
    for i in range(len(hulls)):
        for j in range(i + 1, len(hulls)):
            if overlap(hulls[i], hulls[j]):
                polygons[i], polygons[j] = tight[i], tight[j]
                print(f"  {objects[i]['id']} and {objects[j]['id']} touch: tight outlines")
    for i, j in ((i, j) for i in range(len(polygons)) for j in range(i + 1, len(polygons))):
        if overlap(polygons[i], polygons[j]):
            sys.exit(f"{level['id']}: {objects[i]['id']} and {objects[j]['id']} overlap; give one a 'box'")
    for obj, polygon in zip(objects, polygons):
        obj["hitArea"] = [{"x": round(x / w, 4), "y": round(y / h, 4)} for x, y in polygon]

    save(os.path.join(ROOT, "build", "scene_preview", f"{level['id']}_cuts.jpg"), check, "JPEG")
    scene_path = f"assets/images/scenes/{world['id']}/level_{number:02d}.webp"
    # A seam: part of the full picture put back right against a searched
    # object's region, where the two pictures differ, shows a thing cut
    # off along a straight line.
    restored = np.abs(background - empty).max(axis=2) > 0.02
    for k, obj in enumerate(level["objects"], start=1):
        if obj.get("keep"):
            continue
        edge = grow(labels == k, 2) & restored & (diff > CORE_THRESHOLD)
        if edge.sum() >= SEAM_PIXELS:
            ys, xs = np.nonzero(edge)
            print(f"  seam {obj['id']}: {int(edge.sum())} px at {int(xs.mean())},{int(ys.mean())}")
    if level.get("sharpen"):
        drawn = os.path.join(ROOT, scene_path.replace(".webp", ".jpg"))
        save(drawn, background, "JPEG")
        sharpen(drawn, level["sharpen"], os.path.join(ROOT, scene_path))
    else:
        save(os.path.join(ROOT, scene_path), background, "WEBP")

    level_json = {
        "schemaVersion": 1,
        "id": level["id"],
        "worldId": world["id"],
        "title": level["title"],
        "scene": {"asset": scene_path, "width": w, "height": h},
        **({"story": {k: level[k] for k in ("intro", "outro", "outroTitle", "era", "builder", "teaser", "more") if k in level}} if "intro" in level else {}),
        "effects": {
            "motes": level.get("motes", 0),
            "glows": [
                {
                    "x": round(g["at"][0] / w, 4),
                    "y": round(g["at"][1] / h, 4),
                    "radius": round(g["radius"] / w, 4),
                    "color": hex_colour(g["color"]),
                }
                for g in level.get("glows", [])
            ],
        },
        "objects": objects,
    }
    path = os.path.join(level_dir, f"level_{number:02d}.json")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(level_json, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"  wrote {path}")


def main():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    only = argv[argv.index("--level") + 1] if "--level" in argv else None
    with open(os.path.join(SPEC, "levels_drawn.json"), encoding="utf-8") as f:
        spec = json.load(f)
    for world in spec["worlds"]:
        for number, level in enumerate(world["levels"], start=1):
            if only in (None, "all", level["id"]):
                print(level["id"])
                import_level(world, number, level)


if __name__ == "__main__":
    main()
