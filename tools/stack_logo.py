"""로딩 화면 제목 두 장을 위아래로 이어 128색으로 줄인다 (tools/loading.gd 다음에): web/load/logo0.png + logo1.png → logo.png"""
import os
from PIL import Image
for n in ('logo', 'logo_tall'):
    a = [Image.open('web/load/%s%d.png' % (n, i)).convert('RGBA') for i in (0, 1)]; w, h = a[0].size
    o = Image.new('RGBA', (w, h * 2)); [o.paste(x, (0, h * i)) for i, x in enumerate(a)]
    o.quantize(128, Image.Quantize.FASTOCTREE).save('web/load/%s.png' % n, optimize=True)
    for i in (0, 1): os.remove('web/load/%s%d.png' % (n, i))
