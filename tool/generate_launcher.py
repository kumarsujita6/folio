"""Regenerate Folio's adaptive layers and legacy launcher icons with Pillow."""
from pathlib import Path

from PIL import Image, ImageDraw

RES = Path(__file__).resolve().parents[1] / 'android/app/src/main/res'
INK, FLAME, PAPER = '#0B0B0F', '#FF5C1A', '#F7F5F2'
WALLET = 'M37,34 H71 Q80,34 80,43 V65 Q80,74 71,74 H37 Q28,74 28,65 V43 Q28,34 37,34 Z'
MARK = [(40, 42), (65, 42), (61, 49), (48, 49), (48, 53),
        (59, 53), (55, 60), (48, 60), (48, 67), (40, 67)]
CLASP = 'M80,50 H70 A6,6 0,0 0,70,62 H80 Z'
LETTER = 'M' + ' L'.join(f'{x},{y}' for x, y in MARK) + ' Z'


def vector(layer, paths):
    body = '\n'.join(
        f'    <path android:fillColor="{color}" android:fillType="evenOdd"\n'
        f'        android:pathData="{path}" />' for color, path in paths
    )
    (RES / f'drawable/ic_launcher_{layer}.xml').write_text(
        f'''<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
{body}
</vector>
''', encoding='utf-8')


def legacy(round_icon):
    # 72dp viewport mirrors the visible region of the adaptive foreground.
    scale = 24
    size = 72 * scale
    image = Image.new('RGBA', (size, size))
    draw = ImageDraw.Draw(image)

    def box(*coords):
        return tuple((v - 18) * scale for v in coords)

    draw.rounded_rectangle((0, 0, size-1, size-1),
                           (36 if round_icon else 16) * scale, INK)
    draw.rounded_rectangle(box(28, 34, 80, 74), 9 * scale, FLAME)
    draw.polygon([box(x, y) for x, y in MARK], PAPER)
    draw.ellipse(box(64, 50, 76, 62), INK)
    draw.rectangle(box(70, 50, 80, 62), INK)
    draw.ellipse(box(68, 54, 72, 58), PAPER)
    return image


if __name__ == '__main__':
    vector('background', [(INK, 'M0,0 H108 V108 H0 Z')])
    vector('foreground', [(FLAME, WALLET), (PAPER, LETTER), (INK, CLASP),
                          (PAPER, 'M68,56 A2,2 0,1 0,72,56 A2,2 0,1 0,68,56 Z')])
    vector('monochrome', [('#FFFFFF', WALLET + ' ' + LETTER + ' ' + CLASP)])
    for suffix in ('', '_round'):
        name = 'ic_launcher' + suffix
        (RES / f'mipmap-anydpi-v26/{name}.xml').write_text(
            '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
''', encoding='utf-8')
        source = legacy(bool(suffix))
        for density, px in [('m', 48), ('h', 72), ('xh', 96), ('xxh', 144), ('xxxh', 192)]:
            source.resize((px, px), Image.Resampling.LANCZOS).save(
                RES / f'mipmap-{density}dpi/{name}.png', optimize=True)
