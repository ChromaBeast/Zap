# Zap phone screenshots

Upload the five numbered PNG files, in order, or extract the upload ZIP.
Each image is 1080 × 1920, RGB PNG without transparency.

These exports use actual Android captures with the shared recipient tiles,
device icons, blue switches and connection selector. Private profile details,
status bars, account information and live QR identities are excluded.

Regenerate from the saved captures with:

```powershell
python scripts/render_play_store_screenshots.py
```

`preview.jpg` is a contact sheet for review; it is not an upload screenshot.
`manifest.json` records export dimensions, color mode and file sizes.
