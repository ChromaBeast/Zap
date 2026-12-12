# Zap Website Design System

## Source Reference

Inspired by developer-focused design systems from VoltAgent's `awesome-design-md` collection, adapted for Zap's product story and direct-transfer positioning.

Reference:
- https://github.com/VoltAgent/awesome-design-md
- https://github.com/VoltAgent/awesome-design-md/tree/main/design-md/vercel

## 1. Visual Theme & Atmosphere

Zap should feel fast, direct, and trustworthy. The shipped site is a dark, warm-neutral design: hairline rules instead of boxes, one blue accent, one motion moment (the hero screenshot settling in, transform only), and content grounded in real features.

## 2. Color Palette & Roles

Defined as CSS variables in `app/globals.css`.

- `#111110` `--bg-page`: page background
- `#1a1917` `--bg-surface`: bands and page heroes
- `#221f1c` `--bg-card` / `#2a2723` `--bg-card-hover`: cards and hover surfaces
- `#34322d` `--border-subtle`: hairline rules; `#4a4841` `--border-focus`: stronger borders
- `#f5f3ef` `--text-primary`; `#a6a39c` `--text-secondary`; `#928f88` `--text-muted` (at least 4.5:1 on every surface above)
- `#77746c` `--input`: form-field border (4.05:1 on the page, meets the 3:1 UI boundary)
- `#4a95ff` `--signal-blue`: primary accent, CTAs, focus rings; `#ff9500` amber and `#30d158` green are rare signals

No gradients; shadows are the single upper-left light source on the hero and video.

## 3. Typography Rules

- Display: Bricolage Grotesque (headings, tight tracking)
- Body and UI: Geist, 17px base; Geist Mono for labels and code, sparingly
- No all-caps display type, no emoji as icons

## 4. Layout & Narrative

12-column "Swiss" rows: narrow heading column left, content right. Order: hero, why direct (comparison table), routes, the app (video, screenshots), how a transfer goes, security, questions, download, Android alpha signup.

## 5. Accessibility rules

- Skip link to `#main`; every page `<main id="main" tabIndex={-1}>`.
- Below 720px the primary nav collapses into a disclosure menu button.
- Comparison is a real `<table>`; on mobile cells show their column label.
- Respect `prefers-reduced-motion` for all animation, including the accordion.

## 6. Do's and Don'ts

- Do keep one primary action per section and use real product facts only.
- Do not claim files never touch a server: a relay can carry the connection when a network blocks direct links; relay servers cannot read contents.
- Don't invent speeds, file sizes, user counts or "100%" claims.
- Don't add marquees, tilted cards, glows, or fade-in-from-opacity on the hero (it delays LCP).

## 7. Brand mark

The identity is a rounded Z built from opposing transfer arrows in Zap blue
(`AppTokens.signalBlue` `#3D8EFF`); launcher background is warm ivory `#FAF9F7`.
Masters live in `assets/icons/` (`zap_logo_v2_mark.png` transparent,
`zap_logo_v2.png` launcher); regenerate platform icons with
`scripts/export_zap_brand_assets.ps1` and the bundled WebP with
`scripts/build_bundled_assets.py`. The mark is raster, not vector.
