"""글꼴을 게임에 필요한 글자만 남겨 줄인다: python3 tools/shrink_fonts.py <Hahmlet[wght].ttf> <SongMyung-Regular.ttf> (fontTools)
상용 한글 2350자, 코드에 적힌 글자, 라틴 글자를 남기고 Hahmlet은 굵기 600으로 굳힌다."""
import glob, sys
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
keep = {chr(c) for c in range(32, 127)} | {chr(c) for c in range(0xA0, 0x180)}
for a in range(0xB0, 0xC9):
    for b in range(0xA1, 0xFF): keep.add(bytes([a, b]).decode('euc-kr'))
for p in glob.glob('scripts/*.gd') + ['web/shell.html']: keep |= set(open(p).read())
for src, out in zip(sys.argv[1:], ('fonts/Hahmlet.ttf', 'fonts/SongMyung-Regular.ttf')):
    f = TTFont(src)
    if 'fvar' in f: f = instantiateVariableFont(f, {'wght': 600})
    o = subset.Options(); o.layout_features = ['kern', 'ccmp', 'locl', 'mark', 'mkmk']; o.hinting = False; o.name_IDs = ['*']
    s = subset.Subsetter(o); s.populate(text=''.join(sorted(keep))); s.subset(f); f.save(out)
