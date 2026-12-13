"""Compose real Zap captures into upload-ready phone screenshots."""
from pathlib import Path
import json
import zipfile
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/banners/play-store/phone-ready'
RAW = ROOT / 'assets/banners/play-store/screenshots/raw'
# fastlane supply uploads these with the listing_images lane.
PLAY = ROOT / 'android/fastlane/listing_images/phoneScreenshots'
FONT = ROOT / 'assets/fonts'
OUT.mkdir(parents=True, exist_ok=True)

# Captures come from test/preview/store_screenshots_test.dart (1080x2339,
# Eclipse theme, sample data). Crops are in capture pixels.
shots = [
    ('01-share-anywhere', RAW / 'store-home.png',
     (0, 60, 1080, 2010), ['Your files.', 'Anywhere.'],
     'Send, receive, and connect in Zap.', 'Nearby or over the internet.'),
    ('02-send-anything', RAW / 'store-share.png',
     (0, 1400, 1080, 2230), ['Files, text', 'or a QR code.'],
     'Everything you share starts in one place.', 'Send. Receive. Connect.'),
    ('03-friends', RAW / 'store-friends.png',
     (0, 60, 1080, 2020), ['Your people,', 'one tap away.'],
     'See who is online and send straight to them.', 'Friends. Devices. Nearby.'),
    ('04-history', RAW / 'store-history.png',
     (0, 60, 1080, 1900), ['Every transfer,', 'on record.'],
     'Search, filter, and resend from history.', 'Sent and received, together.'),
    ('05-connect-with-qr', RAW / 'store-my-code.png',
     (0, 60, 1080, 1640), ['Connect with', 'a scan.'],
     'Show your code on one device, scan it on the other.', 'No setup needed.'),
    ('06-choose-your-theme', RAW / 'store-theme.png',
     (0, 1215, 1080, 2300), ['A theme for', 'your style.'],
     'Match your device, or pick Daylight, Eclipse or Midnight.', 'Make Zap yours.'),
]

# Short, wide crops sit lower so they don't hang off the caption.
WIDE = {'02-send-anything', '06-choose-your-theme'}

def font(size, bold=False):
    return ImageFont.truetype(str(FONT / ('GoogleSans-Bold.ttf' if bold
                                        else 'GoogleSans-Regular.ttf')), size)

def render(spec):
    name, source, crop, title, caption, footer = spec
    img = Image.new('RGB', (1080, 1920), '#111110')
    # Soft blue depth uses the golden palette's Dark (AppGoldenPalette.dark).
    light = Image.new('RGB', img.size, '#173661')
    mask = Image.new('L', img.size, 0)
    ImageDraw.Draw(mask).ellipse((280, -520, 1640, 830), fill=140)
    img.paste(light, (0, 0), mask.filter(ImageFilter.GaussianBlur(200)))
    d = ImageDraw.Draw(img)
    logo = Image.open(ROOT / 'assets/icons/zap_logo_v2_mark.png').convert('RGBA')
    logo = ImageOps.contain(logo, (62, 62), Image.Resampling.LANCZOS)
    img.paste(logo, (78, 54), logo)
    d.text((164, 60), 'Zap', font=font(36, True), fill='#f4f2ee')
    for index, line in enumerate(title):
        assert d.textbbox((0, 0), line, font=font(82, True))[2] < 932
        d.text((78, 153 + 92 * index), line, font=font(82, True), fill='#f4f2ee')
    assert d.textbbox((0, 0), caption, font=font(30))[2] < 932
    d.text((82, 351), caption, font=font(30), fill='#b5b9c3')
    capture = Image.open(source).convert('RGB')
    if crop:
        assert crop[0] >= 0 and crop[1] >= 0
        assert crop[2] <= capture.width and crop[3] <= capture.height
        capture = capture.crop(crop)
    capture = ImageOps.contain(capture, (940, 1340), Image.Resampling.LANCZOS)
    x = (1080 - capture.width) // 2
    y = 680 if name in WIDE else 455
    rounded = Image.new('L', capture.size, 0)
    ImageDraw.Draw(rounded).rounded_rectangle((0, 0, capture.width, capture.height),
                                               radius=30, fill=255)
    shadow = Image.new('RGBA', img.size)
    ImageDraw.Draw(shadow).rounded_rectangle((x, y + 20, x + capture.width,
                                              y + capture.height + 20),
                                             radius=30, fill=(0, 0, 0, 105))
    img = Image.alpha_composite(img.convert('RGBA'), shadow.filter(ImageFilter.GaussianBlur(22)))
    img.paste(capture, (x, y), rounded)
    if footer:
        d = ImageDraw.Draw(img)
        d.text((82, 1820), footer, font=font(30), fill='#b5b9c3')
    img = img.convert('RGB')
    path = OUT / (name + '.png')
    img.save(path, optimize=True)
    assert Image.open(path).mode == 'RGB' and path.stat().st_size < 8_000_000
    return path

if __name__ == '__main__':
    for old in OUT.glob('[0-9][0-9]-*.png'):
        old.unlink()
    paths = [render(shot) for shot in shots]
    preview = Image.new('RGB', (300 * len(paths), 550), '#111110')
    for i, path in enumerate(paths):
        tile = ImageOps.contain(Image.open(path), (288, 512), Image.Resampling.LANCZOS)
        preview.paste(tile, (i * 300 + 6, 16))
    preview.save(OUT / 'preview.jpg', quality=93)
    with zipfile.ZipFile(OUT / 'zap-play-store-screenshots.zip', 'w', zipfile.ZIP_DEFLATED) as archive:
        for path in paths:
            archive.write(path, path.name)
    manifest = [{'file': p.name, 'size': '1080x1920', 'mode': 'RGB',
                 'bytes': p.stat().st_size} for p in paths]
    (OUT / 'manifest.json').write_text(json.dumps(manifest, indent=2), encoding='utf-8')
    PLAY.mkdir(parents=True, exist_ok=True)
    for old in PLAY.glob('*.png'):
        old.unlink()
    for path in paths:
        (PLAY / path.name).write_bytes(path.read_bytes())
    print(f'Exported {len(paths)} RGB PNG screenshots and upload ZIP to {OUT}')
