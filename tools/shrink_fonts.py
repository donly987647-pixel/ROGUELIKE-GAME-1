"""갈무리 글꼴을 게임에 필요한 글자만 남겨 줄인다: python3 tools/shrink_fonts.py <Galmuri의 dist 폴더> <나눔고딕 ExtraBold ttf> <Bagel Fat One ttf> (fontTools, brotli 없이)
상용 한글 2350자, 코드에 적힌 글자, 라틴 글자를 남긴다. 시작 화면 제목 글꼴은 web/shell.html에 심는다."""
import base64, glob, io, re, sys
from fontTools import subset
from fontTools.ttLib import TTFont
keep = {chr(c) for c in range(32, 127)} | {chr(c) for c in range(0xA0, 0x100)}
for a in range(0xB0, 0xC9):
    for b in range(0xA1, 0xFF): keep.add(bytes([a, b]).decode('euc-kr'))
for p in glob.glob('scripts/*.gd'): keep |= set(open(p).read())
def cut(src, text):
    f = TTFont(src); o = subset.Options(); o.layout_features = []; o.hinting = False; o.name_IDs = ['*']
    s = subset.Subsetter(o); s.populate(text=''.join(sorted(text))); s.subset(f); return f
d = sys.argv[1]
for n in ('Galmuri11', 'Galmuri11-Bold', 'Galmuri9'): cut(f'{d}/{n}.ttf', keep).save(f'fonts/{n}.ttf')
for src, to in ((sys.argv[2], 'Heading'), (sys.argv[3], 'Logo')): # 줄 높이를 갈무리에 맞춰 줄인다
    f = cut(src, keep)
    f['hhea'].ascent = f['OS/2'].usWinAscent = f['OS/2'].sTypoAscender = 900; f['hhea'].lineGap = f['OS/2'].sTypoLineGap = 0; f['hhea'].descent = f['OS/2'].sTypoDescender = -170; f['OS/2'].usWinDescent = 170
    f.save(f'fonts/{to}.ttf')
h = open('web/shell.html').read(); plain = re.sub(r'data:[^)]*', '', h) + open('web/account.js').read()
for family, src in (('Song', f'{d}/Galmuri11-Bold.ttf'), ('Big', sys.argv[3]), ('Head', sys.argv[2])):
    f = cut(src, {c for c in plain if '가' <= c <= '힣'} | set(map(chr, range(32, 127))) | set('·…←'))
    f.flavor = 'woff'; b = io.BytesIO(); f.save(b)
    h = re.sub(r'(font-family:%s;src:url\()[^)]*' % family, lambda m: m[1] + 'data:font/woff;base64,' + base64.b64encode(b.getvalue()).decode(), h)
open('web/shell.html', 'w').write(h)
