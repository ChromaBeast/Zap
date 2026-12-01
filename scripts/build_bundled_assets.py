"""Build the size-optimised assets the app bundles from their full masters.

Masters stay in the repository but are not listed in pubspec.yaml:
- assets/fonts/GoogleSans-*.ttf -> assets/fonts/subset/ (Latin, Devanagari,
  punctuation and common symbols; all OpenType layout features kept).
- assets/icons/zap_logo_v2_mark.png (1024 px) -> zap_logo_v2_mark.webp
  (256 px, lossless; the mark never renders above 52 dp).

Requires: pip install fonttools pillow
Usage: python scripts/build_bundled_assets.py
"""
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
FONTS = ROOT / "assets" / "fonts"
ICONS = ROOT / "assets" / "icons"

# Latin (incl. Ext-A/B and Ext Additional for accented names), IPA/modifiers,
# combining marks, Devanagari (Hindi), general punctuation, currency,
# letterlike, number forms, arrows, math, enclosed numbers, shapes,
# miscellaneous symbols and dingbats (e.g. check marks).
UNICODES = (
    "U+0000-024F,U+0250-02FF,U+0300-036F,U+0900-097F,U+1CD0-1CFF,"
    "U+1E00-1EFF,U+2000-206F,U+20A0-20CF,U+2100-218F,U+2190-21FF,"
    "U+2200-22FF,U+2460-24FF,U+25A0-25FF,U+2600-26FF,U+2700-27BF,"
    "U+A8E0-A8FF,U+FEFF"
)


def subset_fonts() -> None:
    out_dir = FONTS / "subset"
    out_dir.mkdir(exist_ok=True)
    for font_path in sorted(FONTS.glob("GoogleSans-*.ttf")):
        options = subset.Options()
        options.layout_features = ["*"]  # kerning, ligatures, Devanagari shaping
        options.name_IDs = ["*"]
        options.notdef_outline = True
        options.glyph_names = False
        font = TTFont(font_path)
        subsetter = subset.Subsetter(options)
        subsetter.populate(unicodes=subset.parse_unicodes(UNICODES))
        subsetter.subset(font)
        out = out_dir / font_path.name
        font.save(out)
        print(f"{font_path.name}: {font_path.stat().st_size:,} -> "
              f"{out.stat().st_size:,} bytes")


def export_logo_mark() -> None:
    source = ICONS / "zap_logo_v2_mark.png"
    out = ICONS / "zap_logo_v2_mark.webp"
    mark = Image.open(source).convert("RGBA").resize((256, 256), Image.LANCZOS)
    mark.save(out, "WEBP", lossless=True, method=6)
    print(f"{out.name}: {out.stat().st_size:,} bytes")


if __name__ == "__main__":
    subset_fonts()
    export_logo_mark()
