"""Compose real Zap captures into upload-ready phone screenshots."""
from pathlib import Path
import json
import zipfile
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/banners/play-store/phone-ready'
RAW = ROOT / 'assets/banners/play-store/screenshots/raw'
FONT = ROOT / 'assets/fonts'
OUT.mkdir(parents=True, exist_ok=True)

shots = [
    ('01-share-anywhere', ROOT / 'brag-output/home-corrected.png',
     (40, 345, 1040, 1850), ['Your files.', 'Anywhere.'],
     'Send, receive, and connect in Zap.', 'Nearby or over the internet.'),
    ('02-recipient-first', ROOT / 'brag-output/composition/assets/recipient-controls.png',
     None, ['Recipient first.', 'Files next.'],
     'Choose a friend, device, or nearby receiver.', 'Friends. Devices. Nearby.'),
    ('03-choose-files', RAW / 'files-fixed-selected.png',
     (0, 90, 1080, 1270), ['Choose what', 'travels.'],
     'Photos, documents, and more.', 'Multiple files. One selection.'),
    ('04-transfer-preferences', ROOT / 'brag-output/store-scrolled.png',
     (35, 335, 1045, 1375), ['Stay in', 'the loop.'],
     'Choose which transfer alerts reach you.', 'Notifications on your terms.'),
    ('05-choose-your-theme', RAW / 'store-theme-blue.png',
     (0, 1510, 1080, 2340), ['A theme for', 'your style.'],
     'Daylight, Eclipse, or Midnight.', 'Make Zap yours.'),
]

def font(size, bold=False):
    return ImageFont.truetype(str(FONT / ('GoogleSans-Bold.ttf' if bold
                                        else 'GoogleSans-Regular.ttf')), size)

def render(spec):
    name, source, crop, title, caption, footer = spec
    img = Image.new('RGB', (1080, 1920), '#111110')
    # Soft blue depth follows the current Eclipse palette.
    light = Image.new('RGB', img.size, '#1c324d')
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
    y = 680 if name == '05-choose-your-theme' else 455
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
    paths = [render(shot) for shot in shots]
    preview = Image.new('RGB', (1500, 550), '#111110')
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
    print(f'Exported {len(paths)} RGB PNG screenshots and upload ZIP to {OUT}')
