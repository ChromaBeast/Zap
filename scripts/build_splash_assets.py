"""Build the launch splash images for Android, iOS, web and the Flutter side.

Every platform shows the same picture: the Zap mark, 128 dp square (the
mark's own padding included), centred on the app's surface colour. The
Flutter splash (lib/shared/widgets/feedback/launch_splash.dart) draws the
same mark at the same size and position, so the hand-off from the native
launch screen to Flutter's first frame changes no pixel.

Source: assets/icons/zap_logo_v2_mark.png (1024 px master).
Outputs:
- assets/icons/zap_splash_mark.webp: 512 px (4x of 128 dp), quality 90.
- android/app/src/main/res/drawable-<density>/splash_mark.png: 128 dp, for
  the launch theme before Android 12.
- android/app/src/main/res/drawable-<density>/splash_mark_android12.png:
  288 dp canvas with the 128 dp mark centred. Android 12+ masks the splash
  icon to a 192 dp circle; the mark sits well inside it.
- ios/Runner/Assets.xcassets/LaunchImage.imageset: 128 pt at 1x/2x/3x.
- ios/Runner/Assets.xcassets/LaunchBackground.imageset: 1 px light/dark.
- web/splash/zap_splash_mark.png: 256 px (2x of 128 css px).

Colours live in android/app/src/main/res/values(-night)/colors.xml, the web
page's CSS and LaunchSplash; test/shared/widgets/feedback/launch_splash_test.dart
checks they still equal the app's light and dark surface.

Requires: pip install pillow
Usage: python scripts/build_splash_assets.py
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icons" / "zap_logo_v2_mark.png"
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS_ASSETS = ROOT / "ios" / "Runner" / "Assets.xcassets"

MARK_DP = 128
ANDROID12_CANVAS_DP = 288
LIGHT_SURFACE = (0xFC, 0xF8, 0xFA)
DARK_SURFACE = (0x13, 0x13, 0x15)
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def mark(size: int) -> Image.Image:
    return Image.open(SOURCE).convert("RGBA").resize((size, size), Image.LANCZOS)


def android() -> None:
    for name, scale in DENSITIES.items():
        folder = ANDROID_RES / f"drawable-{name}"
        folder.mkdir(exist_ok=True)
        size = round(MARK_DP * scale)
        mark(size).save(folder / "splash_mark.png", optimize=True)
        canvas_size = round(ANDROID12_CANVAS_DP * scale)
        canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
        offset = (canvas_size - size) // 2
        canvas.alpha_composite(mark(size), (offset, offset))
        canvas.save(folder / "splash_mark_android12.png", optimize=True)


def ios() -> None:
    launch = IOS_ASSETS / "LaunchImage.imageset"
    for suffix, scale in (("", 1), ("@2x", 2), ("@3x", 3)):
        mark(MARK_DP * scale).save(launch / f"LaunchImage{suffix}.png",
                                   optimize=True)
    background = IOS_ASSETS / "LaunchBackground.imageset"
    background.mkdir(exist_ok=True)
    Image.new("RGB", (1, 1), LIGHT_SURFACE).save(background / "background.png")
    Image.new("RGB", (1, 1), DARK_SURFACE).save(
        background / "background_dark.png")


def flutter_and_web() -> None:
    mark(MARK_DP * 4).save(ROOT / "assets" / "icons" / "zap_splash_mark.webp",
                           "WEBP", quality=90, alpha_quality=100, method=6)
    web = ROOT / "web" / "splash"
    web.mkdir(exist_ok=True)
    mark(MARK_DP * 2).save(web / "zap_splash_mark.png", optimize=True)


if __name__ == "__main__":
    android()
    ios()
    flutter_and_web()
    print("Splash assets written.")
