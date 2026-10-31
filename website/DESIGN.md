# Zap Website Design System

## Source Reference

Inspired by developer-focused design systems from VoltAgent's `awesome-design-md` collection, adapted for Zap's product story and direct-transfer positioning.

Reference:
- https://github.com/VoltAgent/awesome-design-md
- https://github.com/VoltAgent/awesome-design-md/tree/main/design-md/vercel

## 1. Visual Theme & Atmosphere

Zap should feel fast, direct, and trustworthy — like the transfer itself. The overall experience prioritises:

- large, high-contrast sections with clear hierarchy
- flat colour blocks only — no gradients anywhere
- a single, obvious primary action per section
- product-focused content grounded in real features

The design borrows structural discipline from systems like Vercel: near-black backgrounds, off-white light surfaces, and a single vivid accent. Zap's identity comes from Electric Cyan as a flat primary and Bolt Amber as a rare kinetic accent.

## 2. Color Palette & Roles

- `#050507` Night: hero and dark section backgrounds
- `#0d0d10` Night Surface: elevated dark surfaces
- `#14141a` Night Card: dark card backgrounds
- `#f4f4f6` Frost: light sections and page background
- `#ffffff` White: cards, text on dark
- `#09090b` Ink: primary text on light surfaces
- `#00d4ff` Zap Cyan: primary CTA, accent, interactive element — used flat, never in gradient
- `#f59e0b` Bolt Amber: rare highlight for labels and captions
- `rgba(9,9,11,0.52)` Soft Ink: secondary text on light surfaces
- `rgba(255,255,255,0.62)` Soft White: secondary text on dark surfaces

**Rule: No gradients. Flat colour blocks only.**

## 3. Typography Rules

- Display: Bricolage Grotesque (headings, sentence case, tight tracking)
- Body and UI: Geist
- Labels and code: Geist Mono, used sparingly

No all-caps display type, no emoji as icons.

## 4. Layout & Narrative

The site explains Zap in this sequence:

1. **What it is**: ultra-fast direct file transfer (hero)
2. **Proof points**: transfer modes, encryption, integrity (numbers section)
3. **Why it matters**: direct transfer vs. cloud-upload theater (narrative block)
4. **How it works**: three transfer modes (modes section)
5. **The app**: cross-platform Flutter app preview (showcase)
6. **All features**: full feature grid (features section)
7. **Step-by-step**: three-step how-it-works flow (how it works section)
8. **Security**: encryption, verification, no server storage (security section)
9. **Call to action**: contact and privacy (CTA band)

## 5. Do's and Don'ts

- ✅ Use flat `#00d4ff` for primary CTAs
- ✅ Use `#050507` or `#0d0d10` for dark sections
- ✅ Use `#f4f4f6` for light sections
- ✅ Use `#f59e0b` sparingly for labels and captions
- ❌ Never use `linear-gradient` or `radial-gradient` anywhere
- ❌ Never use a blue secondary accent — `--zap-blue` (#2684ff) has been removed from the design system entirely as it was only used in gradients
- ❌ Never fake product copy: no invented speeds, file sizes, user counts or "100%" claims. Every statement must match what the app does.
- ❌ No marquees, tilted cards, glows or decorative shadows
