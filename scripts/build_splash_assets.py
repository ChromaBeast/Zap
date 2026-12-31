"""Build the launch splash images for Android, iOS, web and the Flutter side.

Every platform shows the same picture: Zap's lockup (the mark's upper arrow
in white, its lower arrow keeping the logo's pale blue, with the "Zap"
wordmark under it) in a 192 dp
square, centred on a brand colour: Main blue (#3D8EFF) on a light device,
Dark navy (#173661) on a dark one. The Flutter splash
(lib/shared/widgets/feedback/launch_splash.dart) draws the same image at the
same size and position, so the hand-off from the native launch screen to
Flutter's first frame changes no pixel.

The lockup fits inside a 192 dp circle, because Android 12+ masks its splash
icon to one (a 192 dp circle inside a 288 dp canvas).

Source: assets/icons/zap_logo_v2_mark.png (1024 px master) and
assets/fonts/GoogleSans-Bold.ttf.
Outputs:
- assets/icons/zap_splash_lockup.webp: 768 px (4x of 192 dp), lossless.
- android/app/src/main/res/drawable-<density>/splash_lockup.png: 192 dp, for
  the launch theme before Android 12.
- android/app/src/main/res/drawable-<density>/splash_lockup_android12.png:
  288 dp canvas with the 192 dp lockup centred, for Android 12+.
- ios/Runner/Assets.xcassets/LaunchImage.imageset: 192 pt at 1x/2x/3x.
- ios/Runner/Assets.xcassets/LaunchBackground.imageset: 1 px light/dark.
- web/splash/zap_splash_lockup.png: 384 px (2x of 192 css px).

Colours live in android/app/src/main/res/values(-night)/colors.xml, the web
page's CSS and LaunchSplash; test/shared/widgets/feedback/launch_splash_test.dart
checks they still equal AppGoldenPalette.main and .dark.

Requires: pip install pillow
Usage: python scripts/build_splash_assets.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icons" / "zap_logo_v2_mark.png"
FONT = ROOT / "assets" / "fonts" / "GoogleSans-Bold.ttf"
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS_ASSETS = ROOT / "ios" / "Runner" / "Assets.xcassets"

LOCKUP_DP = 192
ANDROID12_CANVAS_DP = 288
LIGHT_BACKGROUND = (0x3D, 0x8E, 0xFF)  # AppGoldenPalette.main
DARK_BACKGROUND = (0x17, 0x36, 0x61)  # AppGoldenPalette.dark
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}

# Layout inside the 192 dp square, in dp.
GLYPH_HEIGHT = 96
WORDMARK_GAP = 14
WORDMARK_CAP = 27

# The mark's two arrow colours in the source.
UPPER_RED, LOWER_RED = 90, 164


def white_mark() -> Image.Image:
    """The mark with its upper arrow white and its pale lower arrow kept."""
    src = Image.open(SOURCE).convert("RGBA")
    src = src.crop(src.getbbox())
    out = Image.new("RGBA", src.size, (255, 255, 255, 0))
    sp, op = src.load(), out.load()
    for y in range(src.size[1]):
        for x in range(src.size[0]):
            r, g, b, a = sp[x, y]
            if a == 0:
                continue
            # 0 on the upper arrow, 1 on the lower one, between on the
            # anti-aliased edge where they meet.
            t = min(1.0, max(0.0, (r - UPPER_RED) / (LOWER_RED - UPPER_RED)))
            op[x, y] = (round(255 + (r - 255) * t), round(255 + (g - 255) * t),
                        round(255 + (b - 255) * t), a)
    return out


def lockup_master(scale: int = 8) -> Image.Image:
    size = LOCKUP_DP * scale
    canvas = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    mark = white_mark()
    glyph_h = GLYPH_HEIGHT * scale
    glyph_w = round(mark.size[0] * glyph_h / mark.size[1])
    mark = mark.resize((glyph_w, glyph_h), Image.LANCZOS)

    # Size the wordmark by its cap height ("Z").
    font_size = WORDMARK_CAP * scale
    font = ImageFont.truetype(str(FONT), font_size)
    for _ in range(6):
        box = font.getbbox("Z")
        font_size = round(font_size * WORDMARK_CAP * scale / (box[3] - box[1]))
        font = ImageFont.truetype(str(FONT), font_size)
    text_box = font.getbbox("Zap")
    cap_box = font.getbbox("Z")
    text_w = text_box[2] - text_box[0]

    total = glyph_h + WORDMARK_GAP * scale + WORDMARK_CAP * scale
    top = (size - total) // 2
    canvas.alpha_composite(mark, ((size - glyph_w) // 2, top))
    draw = ImageDraw.Draw(canvas)
    text_top = top + glyph_h + WORDMARK_GAP * scale
    draw.text(((size - text_w) // 2 - text_box[0], text_top - cap_box[1]),
              "Zap", font=font, fill=(255, 255, 255, 255))
    return canvas


MASTER = None


def lockup(size: int) -> Image.Image:
    global MASTER
    if MASTER is None:
        MASTER = lockup_master()
    return MASTER.resize((size, size), Image.LANCZOS)


def android() -> None:
    for name, scale in DENSITIES.items():
        folder = ANDROID_RES / f"drawable-{name}"
        folder.mkdir(exist_ok=True)
        for old in ("splash_mark.png", "splash_mark_android12.png"):
            (folder / old).unlink(missing_ok=True)
        size = round(LOCKUP_DP * scale)
        lockup(size).save(folder / "splash_lockup.png", optimize=True)
        canvas_size = round(ANDROID12_CANVAS_DP * scale)
        canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
        offset = (canvas_size - size) // 2
        canvas.alpha_composite(lockup(size), (offset, offset))
        canvas.save(folder / "splash_lockup_android12.png", optimize=True)


def ios() -> None:
    launch = IOS_ASSETS / "LaunchImage.imageset"
    for suffix, scale in (("", 1), ("@2x", 2), ("@3x", 3)):
        lockup(LOCKUP_DP * scale).save(launch / f"LaunchImage{suffix}.png",
                                       optimize=True)
    background = IOS_ASSETS / "LaunchBackground.imageset"
    background.mkdir(exist_ok=True)
    Image.new("RGB", (1, 1), LIGHT_BACKGROUND).save(
        background / "background.png")
    Image.new("RGB", (1, 1), DARK_BACKGROUND).save(
        background / "background_dark.png")


def flutter_and_web() -> None:
    icons = ROOT / "assets" / "icons"
    (icons / "zap_splash_mark.webp").unlink(missing_ok=True)
    # Lossless, like the native PNGs, so the hand-off matches them exactly.
    lockup(LOCKUP_DP * 4).save(icons / "zap_splash_lockup.webp", "WEBP",
                               lossless=True, quality=100, method=6)
    web = ROOT / "web" / "splash"
    web.mkdir(exist_ok=True)
    (web / "zap_splash_mark.png").unlink(missing_ok=True)
    lockup(LOCKUP_DP * 2).save(web / "zap_splash_lockup.png", optimize=True)


if __name__ == "__main__":
    android()
    ios()
    flutter_and_web()
    print("Splash assets written.")
