# Zap phone screenshots

Upload the six numbered PNG files, in order, or extract the upload ZIP.
Each image is 1080 × 1920, RGB PNG without transparency.

These exports use captures of the current app, rendered from its real screens
with sample data in the Eclipse theme (Android layout, 1080 pixels wide). The
account is a made-up "Maya Kapoor", so no real profile details, status bars or
live QR identities appear.

Capture the screens again, then frame them:

```powershell
$env:STORE_CAPTURE_DIR = "assets/banners/play-store/screenshots/raw"
flutter test test/preview/store_screenshots_test.dart
python scripts/render_play_store_screenshots.py
```

`preview.jpg` is a contact sheet for review; it is not an upload screenshot.
`manifest.json` records export dimensions, color mode and file sizes.
