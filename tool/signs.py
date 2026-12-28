"""Draws the cedi and naira signs from Manrope's own letters: the font lacks them.

Without them a browser would fetch another font from outside, and a phone may show an empty box.
Run: python tool/signs.py  (needs fonttools)
"""
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

HERE = 'packages/asakim_ui/fonts/'
SIGNS = {0x20B5: ('cedi', 'C', 'v'), 0x20A6: ('naira', 'N', 'h')}

for weight, name in ((500, 'Medium'), (700, 'Bold')):
    source = instantiateVariableFont(TTFont(HERE + 'Manrope.ttf'), {'wght': weight})
    glyphs, cmap, em = source.getGlyphSet(), source.getBestCmap(), source['head'].unitsPerEm
    thick = round(em * (0.055 if weight == 500 else 0.075))
    out, widths = {'.notdef': TTGlyphPen(None).glyph()}, {'.notdef': (em // 2, 0)}

    def bar(pen, x0, y0, x1, y1):
        pen.moveTo((x0, y0)); pen.lineTo((x0, y1)); pen.lineTo((x1, y1)); pen.lineTo((x1, y0)); pen.closePath()

    for code, (glyph, letter, way) in SIGNS.items():
        g = glyphs[cmap[ord(letter)]]
        box = BoundsPen(glyphs); g.draw(box)
        x0, y0, x1, y1 = (round(v) for v in box.bounds)
        rec, pen = DecomposingRecordingPen(glyphs), TTGlyphPen(None)
        g.draw(rec); rec.replay(pen)
        if way == 'v':
            mid, over = (x0 + x1) // 2 + thick // 4, round(em * 0.09)
            bar(pen, mid - thick // 2, y0 - over, mid + thick // 2, y1 + over)
        else:
            over, high = round(em * 0.05), y1 - y0
            for part in (0.36, 0.60):
                y = y0 + round(high * part)
                bar(pen, x0 - over, y - thick // 2, x1 + over, y + thick // 2)
        out[glyph], widths[glyph] = pen.glyph(), (round(g.width), x0)

    font = FontBuilder(em, isTTF=True)
    font.setupGlyphOrder(list(out))
    font.setupCharacterMap({c: v[0] for c, v in SIGNS.items()})
    font.setupGlyf(out)
    font.setupHorizontalMetrics(widths)
    font.setupHorizontalHeader(ascent=source['hhea'].ascent, descent=source['hhea'].descent)
    font.setupNameTable({'familyName': 'Asakim Signs', 'styleName': name})
    font.setupOS2(usWeightClass=weight, sTypoAscender=source['hhea'].ascent, sTypoDescender=source['hhea'].descent)
    font.setupPost()
    font.save(HERE + f'Signs-{name}.ttf')
