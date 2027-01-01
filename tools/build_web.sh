#!/bin/bash
# 웹 빌드: GODOT=<실행 파일> tools/build_web.sh → build/dist/ (정적 서버에 그대로 올리면 된다)
# ONLINE=1이면 회원가입과 로그인이 있는 판 (web/server.json의 서버, web/server.sql). 없으면 저장이 브라우저에만 남는 판
set -euo pipefail
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
mkdir -p build/raw build/dist; touch build/.gdignore; rm -rf build/raw/* build/dist/*
"$G" --headless --path . --import >/dev/null 2>&1 || true
"$G" --headless --path . --export-release Web build/raw/index.html > build/raw/log.txt 2>&1 || { cat build/raw/log.txt; exit 1; }
if grep -q "SCRIPT ERROR" build/raw/log.txt; then cat build/raw/log.txt; exit 1; fi
python3 - <<'P'
import base64, gzip, hashlib, json, os, re
parts = {}
for f in ('index.wasm', 'index.pck'):
    d = open('build/raw/' + f, 'rb').read()
    if os.environ.get('ONLINE'): # 서버가 압축해 보내는 진짜 파일. 이름에 내용이 들어 있어 두 번째부터는 받지 않는다 (vercel.json)
        out = 'data/%s-%s' % (hashlib.sha256(d).hexdigest()[:12], f)
        os.makedirs('build/dist/data', exist_ok=True)
        open('build/dist/' + out, 'wb').write(d)
        parts[f] = {'size': len(d), 'file': out}
        continue
    d = base64.b64encode(gzip.compress(d, 9))
    out = f.replace('index.', '') + '.txt'
    open('build/dist/' + out, 'wb').write(d)
    parts[f] = {'size': len(d), 'file': out, 'text': 1}
h = open('build/raw/index.html').read()
assert '/*PARTS*/null' in h
h = h.replace('/*PARTS*/null', json.dumps(parts))
if os.environ.get('ONLINE'):
    h = h.replace('/*SERVER*/null', json.dumps(json.load(open('web/server.json')))).replace('<!--ACCOUNT-->', '<script>\n' + open('web/account.js').read() + '</script>')
    open('build/dist/font.woff2', 'wb').write(open('web/font.woff2', 'rb').read())
else: h = re.sub(r'/\*ONLINE\*/.*?/\*END\*/\n', '', h, flags=re.S)
h = re.sub(r'/\*IMG:(.*?)\*/', lambda m: 'data:image/png;base64,' + base64.b64encode(open(m[1], 'rb').read()).decode(), h)
open('build/dist/index.html', 'w').write(h)
P
cp build/raw/index.js build/raw/index.audio*.js build/dist/
ls -la build/dist
