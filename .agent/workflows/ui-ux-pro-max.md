---
description: Search UI/UX design intelligence database (styles, color palettes, font pairings, chart types, stacks, and accessibility rules) for design decisions and visual polish.
---

# UI/UX Pro Max - Design Intelligence Command

This workflow executes design intelligence searches using the `ui-ux-pro-max` skill engine.

## Step 1: Run Design System Search

To generate comprehensive design system rules (style, palette, typography, layout, and UX accessibility guidelines) for the target project/feature:

```bash
python -X utf8 C:\Users\sheer\.gemini\config\skills\skills\ui-ux-pro-max\scripts\search.py "<product_type_or_keywords>" --design-system --stack flutter -f markdown
```

## Step 2: Domain-Specific Intelligence Lookup

For targeted queries across specific design domains:

```bash
# Style & Theme Guidelines
python -X utf8 C:\Users\sheer\.gemini\config\skills\skills\ui-ux-pro-max\scripts\search.py "<keywords>" --domain style

# Color Palette Search
python -X utf8 C:\Users\sheer\.gemini\config\skills\skills\ui-ux-pro-max\scripts\search.py "<keywords>" --domain color

# Typography & Font Pairings
python -X utf8 C:\Users\sheer\.gemini\config\skills\skills\ui-ux-pro-max\scripts\search.py "<keywords>" --domain typography

# UX Guidelines & Touch Target Rules
python -X utf8 C:\Users\sheer\.gemini\config\skills\skills\ui-ux-pro-max\scripts\search.py "<keywords>" --domain ux
```

## Step 3: Pre-Delivery Checklist Verification

1. **Accessibility**: Minimum 4.5:1 text contrast ratio, clear focus indicators.
2. **Touch Targets**: Minimum 44x44px clickable areas with 8px+ target gaps.
3. **Typography & Icons**: Consistent icon library (Lucide/SVG), zero layout thrashes on hover.
4. **Theme Contrast**: Dual-mode support (Light & Dark OLED/Midnight) with tokenized colors.
5. **Code Maintainability**: One public widget per large file, `build` methods ≤ 80 lines (extract sub-widgets), files ≤ 600 lines; see `scripts/check_dart_code_size.dart`.
