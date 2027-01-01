"""갈무리 글꼴을 게임에 필요한 글자만 남겨 줄인다: python3 tools/shrink_fonts.py <Galmuri의 dist 폴더> (fontTools, brotli 없이)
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
h = open('web/shell.html').read()
f = cut(f'{d}/Galmuri11-Bold.ttf', set('줍줍용사 : 디저트 왕국에서 무한파밍') | set(re.sub(r'data:[^)]*', '', h)) & {c for c in h if '가' <= c <= '힣'} | set('0123456789 /.MB'))
f.flavor = 'woff'; b = io.BytesIO(); f.save(b)
open('web/shell.html', 'w').write(re.sub(r'url\(data:font[^)]*\)', 'url(data:font/woff;base64,' + base64.b64encode(b.getvalue()).decode() + ')', h))
