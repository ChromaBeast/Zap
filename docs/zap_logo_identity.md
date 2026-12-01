# Zap logo, blue direction

The active identity is a rounded Z built from opposing transfer arrows. Blue
connects it to `AppTokens.signalBlue`; the launcher uses the app's warm ivory
`#FAF9F7`. In-app artwork stays transparent for light and dark surfaces.

- Source: `assets/icons/zap_logo_v2_source.png` (AI-generated, preserved)
- Mark master: `assets/icons/zap_logo_v2_mark.png`, 1024 pixels, transparent
- In-app mark: `assets/icons/zap_logo_v2_mark.webp`, 256 pixels, lossless,
  built by `python scripts/build_bundled_assets.py`. It is the only file in
  `assets/icons/` that pubspec bundles. The other files there are masters
  for the export scripts and historical studies used by the preview.
- Launcher master: `assets/icons/zap_logo_v2.png`, 1024 pixels, ivory background
- Exporter: `powershell -File scripts/export_zap_brand_assets.ps1`
- Preview: `docs/zap_logo_preview.html`

The exporter resizes and packages the source into Android legacy, adaptive,
and monochrome resources for all five densities, and Windows ICO sizes
16, 24, 32, 48, 64, 128, and 256. Android adaptive artwork fits inside the
central 46% of its canvas. The themed monochrome layer retains the silhouette.
No dependencies were added to Flutter.

Artwork was produced using the built-in image-generation tool. Prompt:
"A bold compact Z formed by two rounded opposing transfer-arrow ribbons.
Pastel cornflower and pale sky blues inspired by Zap's #3D8EFF accent,
legible on #FAF9F7 and #111110. Clean broad strokes and intentional negative
space; no file tabs, speed lines, text, tile, shadows, or 3D. Transparent
background." A second pass refined the smooth terminals and edges.

This is raster artwork, not an editable vector. The earlier lavender PNGs
and SVGs are preserved as historical studies and used in the comparison.
`generate_zap_brand_assets.py` now exports only that historical study and
cannot overwrite the active platform resources.
