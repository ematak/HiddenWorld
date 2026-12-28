"""Makes the game's first impression from three drawn pictures.

art_source/opening/ holds them (prompts: tool/scenes/ACILIS_*.txt):
  splash.jpg  the view behind the loading screen and the menus
  logo.jpg    the title on flat green
  icon.jpg    the app icon, a full square
Writes background.webp and logo.webp, the title of the Android and iOS start
screens, the Android and iOS app icons and the 512 px store icon.

Run from the project root:
  blender -b --factory-startup --python-exit-code 1 -P tool/ui/import_opening.py
"""

import os

import bpy
import numpy as np

ROOT = os.getcwd()
SOURCE = os.path.join(ROOT, "art_source", "opening")
UI = os.path.join(ROOT, "assets", "images", "ui")
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")
IOS = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
IOS_LAUNCH = os.path.join(os.path.dirname(IOS), "LaunchImage.imageset")
STORE_ICON = os.path.join(ROOT, "tool", "icon", "icon_512.png")

BACKGROUND_HEIGHT = 1920
LOGO_WIDTH = 1468
# Android 12 shows a 288 dp square through a 192 dp circle: the title must
# fit the circle. Its width is launchTitleWidth in splash_screen.dart.
TITLE_DP = 160
# Share of the adaptive icon's 108 dp canvas the picture takes. Launchers
# show the middle two thirds, so the medallion keeps room around it.
ADAPTIVE_SHARE = 0.72


def load(name):
    image = bpy.data.images.load(os.path.join(SOURCE, name))
    w, h = image.size
    pixels = np.array(image.pixels[:], np.float32).reshape(h, w, 4)[::-1].copy()
    bpy.data.images.remove(image)
    return pixels


def resized(rgba, width, height):
    """Averages whole blocks first: scaling far down in one go flickers."""
    while rgba.shape[0] >= 2 * height and rgba.shape[1] >= 2 * width:
        h, w = rgba.shape[0] // 2 * 2, rgba.shape[1] // 2 * 2
        rgba = rgba[:h, :w].reshape(h // 2, 2, w // 2, 2, 4).mean((1, 3))
    h, w = rgba.shape[:2]
    if (w, h) == (width, height):
        return rgba
    image = bpy.data.images.new("r", w, h, alpha=True)
    image.pixels = rgba[::-1].ravel()
    image.scale(width, height)
    out = np.array(image.pixels[:], np.float32).reshape(height, width, 4)[::-1].copy()
    bpy.data.images.remove(image)
    return out


def save(path, rgba, file_format="WEBP", opaque=False):
    h, w = rgba.shape[:2]
    image = bpy.data.images.new("out", w, h, alpha=True)
    image.pixels = np.ascontiguousarray(rgba[::-1]).ravel()
    scene = bpy.context.scene
    scene.view_settings.view_transform = "Standard"
    settings = scene.render.image_settings
    settings.file_format = file_format
    settings.color_mode = "RGB" if opaque else "RGBA"
    settings.quality = 90
    image.save_render(path, scene=scene)
    bpy.data.images.remove(image)


def cut_logo():
    sheet = load("logo.jpg")
    rgb = sheet[..., :3]
    # Gold light shines over the green sheet, so a pixel is part logo and part
    # sheet: what is greener than gold or dark blue can be came from the sheet.
    # Bright gold and white are never greener than red, and stay as they are.
    top = np.maximum(rgb[..., 0], rgb[..., 2])
    lit = np.clip((rgb[..., 1] - top) / 0.12, 0, 1)
    own = top + lit * (np.maximum(rgb[..., 0] * 0.76, rgb[..., 2] * 0.62) - top)
    alpha = 1 - np.clip((rgb[..., 1] - own - 0.08) / 0.86, 0, 1)
    alpha[alpha < 0.04] = 0
    mixed = alpha < 0.995
    rgb[..., 1] = np.where(mixed, np.minimum(rgb[..., 1], own), rgb[..., 1])
    rgb[mixed] = np.clip(rgb[mixed] / np.maximum(alpha[mixed], 0.04)[:, None], 0, 1)
    # The heart of the light stays golden too, not lime.
    golden = rgb[..., 0] > rgb[..., 2] + 0.3
    rgb[..., 1] = np.where(golden, np.minimum(rgb[..., 1], rgb[..., 0] * 0.86), rgb[..., 1])
    # Nor do its thin rays keep a green tinge: warm gold, paler where white.
    warm = rgb[..., 0] * 0.68 + rgb[..., 2] * 0.3
    ray = golden & mixed
    rgb[..., 1] = np.where(ray, np.minimum(rgb[..., 1], warm), rgb[..., 1])
    ys, xs = np.nonzero(alpha > 0.5)
    y0, y1, x0, x1 = ys.min() - 2, ys.max() + 3, xs.min() - 2, xs.max() + 3
    rgb, alpha = rgb[y0:y1, x0:x1].copy(), alpha[y0:y1, x0:x1]
    # Colour under see-through pixels, so shrinking brings no dark edge.
    rgb[alpha == 0] = rgb[alpha > 0.9].mean(0)
    return np.dstack([rgb, alpha])


def main():
    view = load("splash.jpg")
    h, w = view.shape[:2]
    view = resized(view, round(w * BACKGROUND_HEIGHT / h), BACKGROUND_HEIGHT)
    save(os.path.join(UI, "background.webp"), view, opaque=True)

    logo = cut_logo()
    h, w = logo.shape[:2]
    save(os.path.join(UI, "logo.webp"), resized(logo, LOGO_WIDTH, round(LOGO_WIDTH * h / w)))
    title = resized(logo, 840, round(840 * h / w))
    save(os.path.join(RES, "drawable-nodpi", "launch_logo.webp"), title)
    canvas = np.zeros((864, 864, 4), np.float32)
    tw, th = TITLE_DP * 3, round(TITLE_DP * 3 * h / w)
    x, y = (864 - tw) // 2, (864 - th) // 2
    canvas[y : y + th, x : x + tw] = resized(logo, tw, th)
    save(os.path.join(RES, "drawable-nodpi", "splash_title.webp"), canvas)
    for factor, suffix in [(1, ""), (2, "@2x"), (3, "@3x")]:
        small = resized(logo, TITLE_DP * factor, round(TITLE_DP * factor * h / w))
        save(os.path.join(IOS_LAUNCH, f"LaunchImage{suffix}.png"), small, "PNG")
    ys, xs = np.nonzero(logo[..., 3] > 0.3)
    across = 2 * np.hypot(xs - w / 2, ys - h / 2).max() * TITLE_DP / w
    print(f"TITLE {TITLE_DP} x {TITLE_DP * h / w:.1f} dp, needs a circle of {across:.0f} dp, has 192")

    icon = load("icon.jpg")
    save(STORE_ICON, resized(icon, 512, 512), "PNG", opaque=True)
    for folder, scale in [("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3), ("xxxhdpi", 4)]:
        d = os.path.join(RES, f"mipmap-{folder}")
        size = int(48 * scale)
        save(os.path.join(d, "ic_launcher.png"), resized(icon, size, size), "PNG", opaque=True)
        size = int(108 * scale)
        inner = round(size * ADAPTIVE_SHARE / 2) * 2
        margin = (size - inner) // 2
        # The tiles go on, mirrored, where launchers hardly ever show them.
        layer = np.pad(resized(icon, inner, inner), ((margin, size - inner - margin),) * 2 + ((0, 0),), "reflect")
        save(os.path.join(d, "ic_launcher_background.png"), layer, "PNG", opaque=True)
    for name in os.listdir(IOS):
        if name.endswith(".png"):
            points, factor = name[len("Icon-App-") : -len(".png")].split("@")
            size = round(float(points.split("x")[0]) * int(factor[:-1]))
            save(os.path.join(IOS, name), resized(icon, size, size), "PNG", opaque=True)


if __name__ == "__main__":
    main()
