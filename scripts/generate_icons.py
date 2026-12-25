"""Builds every icon of Anthos from the artwork branding/icon_anthos.jpeg.

The artwork is a dark rounded square on a light background, with a drop shadow. This script cuts the square out
of its background, then writes:
- branding/generated/: the sources of the Android icons, read by flutter_launcher_icons;
- assets/icons/: the logo shown inside the application;
- web/: the favicon and the icons of the web application, the maskable ones filling the whole square;
- windows/runner/resources/app_icon.ico: every size from 16 to 256 pixels.

Usage, from the root of the repository: python3 scripts/generate_icons.py
Then: dart run flutter_launcher_icons
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

REPOSITORY_FOLDER = Path(__file__).resolve().parent.parent
ARTWORK_PATH = REPOSITORY_FOLDER / "branding" / "icon_anthos.jpeg"

# Bounds of the dark rounded square in the 1024 px artwork, measured on the image, inset by 2 px so that no pixel of
# the light background or of the anti-aliased edge is kept
CROP_BOX = (173, 173, 851, 851)

# Radius of the corners of the mask, in the cropped square: slightly larger than the drawn corners, so that the mask
# always stays inside the dark area
CORNER_RADIUS_IN_CROP = 165
MASTER_SIZE = 1024
SUPERSAMPLING = 4

# Share of the foreground layer of an Android adaptive icon taken by the square: the flower (82 % of the square) must
# fit in the inner 61 % of the layer, the launchers cutting the rest
ADAPTIVE_FOREGROUND_SQUARE_RATIO = 0.74
ADAPTIVE_FOREGROUND_FEATHER_RATIO = 0.06

WINDOWS_ICON_SIZES = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256]


def build_rounded_mask(size, radius):
    """Mask of a rounded square, drawn larger then reduced for smooth edges."""
    large_size = size * SUPERSAMPLING
    large_mask = Image.new("L", (large_size, large_size), 0)
    ImageDraw.Draw(large_mask).rounded_rectangle(
        (0, 0, large_size - 1, large_size - 1), radius=radius * SUPERSAMPLING, fill=255)
    return large_mask.resize((size, size), Image.LANCZOS)


def average_background_color(square):
    """Color of the dark background near the corners and the edges, inside the mask."""
    size = square.size[0]
    sample_points = [(0.1, 0.1), (0.9, 0.1), (0.1, 0.9), (0.9, 0.9), (0.03, 0.5), (0.97, 0.5), (0.5, 0.03), (0.5, 0.97)]
    samples = [square.getpixel((int(x * size), int(y * size))) for x, y in sample_points]
    return tuple(round(sum(channel) / len(samples)) for channel in zip(*samples))


def build_adaptive_foreground(full_bleed):
    """Foreground layer of the Android adaptive icon: the square reduced, with feathered edges, on transparency."""
    foreground_size = round(MASTER_SIZE * ADAPTIVE_FOREGROUND_SQUARE_RATIO)
    reduced = full_bleed.resize((foreground_size, foreground_size), Image.LANCZOS)

    feather_width = round(foreground_size * ADAPTIVE_FOREGROUND_FEATHER_RATIO)
    feather_mask = Image.new("L", (foreground_size, foreground_size), 0)
    ImageDraw.Draw(feather_mask).rectangle(
        (feather_width, feather_width, foreground_size - feather_width, foreground_size - feather_width), fill=255)
    reduced.putalpha(feather_mask.filter(ImageFilter.GaussianBlur(feather_width / 2)))

    foreground = Image.new("RGBA", (MASTER_SIZE, MASTER_SIZE), (0, 0, 0, 0))
    offset = (MASTER_SIZE - foreground_size) // 2
    foreground.alpha_composite(reduced, (offset, offset))
    return foreground


def save_resized(image, size, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.resize((size, size), Image.LANCZOS).save(path, optimize=True)


def main():
    artwork = Image.open(ARTWORK_PATH).convert("RGB")
    crop = artwork.crop(CROP_BOX)
    square = crop.resize((MASTER_SIZE, MASTER_SIZE), Image.LANCZOS)
    scale = MASTER_SIZE / crop.size[0]

    rounded = square.convert("RGBA")
    rounded.putalpha(build_rounded_mask(MASTER_SIZE, round(CORNER_RADIUS_IN_CROP * scale)))

    background_color = average_background_color(square)
    full_bleed = Image.new("RGBA", (MASTER_SIZE, MASTER_SIZE), background_color + (255,))
    full_bleed.alpha_composite(rounded)

    generated_folder = REPOSITORY_FOLDER / "branding" / "generated"
    generated_folder.mkdir(parents=True, exist_ok=True)
    rounded.save(generated_folder / "icon-rounded-1024.png", optimize=True)
    build_adaptive_foreground(full_bleed).save(generated_folder / "icon-adaptive-foreground-1024.png", optimize=True)

    save_resized(rounded, 256, REPOSITORY_FOLDER / "assets" / "icons" / "icon-256.png")

    web_folder = REPOSITORY_FOLDER / "web"
    save_resized(rounded, 64, web_folder / "favicon.png")
    save_resized(rounded, 192, web_folder / "icons" / "Icon-192.png")
    save_resized(rounded, 512, web_folder / "icons" / "Icon-512.png")
    save_resized(full_bleed, 192, web_folder / "icons" / "Icon-maskable-192.png")
    save_resized(full_bleed, 512, web_folder / "icons" / "Icon-maskable-512.png")

    windows_icon_path = REPOSITORY_FOLDER / "windows" / "runner" / "resources" / "app_icon.ico"
    rounded.save(windows_icon_path, sizes=[(size, size) for size in WINDOWS_ICON_SIZES])

    print("Background color of the adaptive icon: #%02X%02X%02X" % background_color)


if __name__ == "__main__":
    main()
