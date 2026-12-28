"""Draws the app icons from the mark: python tool/icons.py"""
from pathlib import Path

from PIL import Image, ImageDraw

APP = Path(__file__).resolve().parent.parent / 'apps' / 'asakim'
BRAND, PAPER = (0x5A, 0x1F, 0x45, 255), (255, 255, 255, 255)
STROKES = [((69, 26), (72, 50), (60, 72), (26, 76)), ((34, 26), (35, 42), (41, 56), (53, 64))]


def mark(size, scale=1.0, tile=True, radius=0.0):
    big = size * 4
    im = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if tile:
        d.rounded_rectangle((0, 0, big - 1, big - 1), radius * big, fill=BRAND)
    u = big / 100 * scale
    off = big * (1 - scale) / 2
    r = 5.5 * u
    for a, b, c, e in STROKES:
        for i in range(401):
            t = i / 400
            k = ((1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t**3)
            x = off + u * sum(w * p[0] for w, p in zip(k, (a, b, c, e)))
            y = off + u * sum(w * p[1] for w, p in zip(k, (a, b, c, e)))
            d.ellipse((x - r, y - r, x + r, y + r), fill=PAPER)
    return im.resize((size, size), Image.LANCZOS)


res = APP / 'android' / 'app' / 'src' / 'main' / 'res'
for name, k in {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}.items():
    mark(int(48 * k), radius=0.2).save(res / f'mipmap-{name}' / 'ic_launcher.png')
    mark(int(108 * k), scale=0.6, tile=False).save(res / f'mipmap-{name}' / 'ic_launcher_foreground.png')
(res / 'mipmap-anydpi-v26').mkdir(exist_ok=True)
(res / 'mipmap-anydpi-v26' / 'ic_launcher.xml').write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@color/brand"/>\n    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    '    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>\n</adaptive-icon>\n', encoding='utf-8')
(res / 'values' / 'colors.xml').write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="brand">#5A1F45</color>\n</resources>\n', encoding='utf-8')

web = APP / 'web'
mark(64, radius=0.2).save(web / 'favicon.png')
for s in (192, 512):
    mark(s, radius=0.2).save(web / 'icons' / f'Icon-{s}.png')
    mark(s, scale=0.8).save(web / 'icons' / f'Icon-maskable-{s}.png')

for f in (APP / 'ios' / 'Runner' / 'Assets.xcassets' / 'AppIcon.appiconset').glob('*.png'):
    mark(Image.open(f).size[0]).convert('RGB').save(f)
