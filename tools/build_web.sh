#!/bin/bash
# 웹 빌드: GODOT=<실행 파일> tools/build_web.sh → build/dist/ (정적 서버에 그대로 올리면 된다)
# ONLINE=1이면 회원가입과 로그인이 있는 판 (web/server.json의 서버, web/server.sql). 없으면 저장이 브라우저에만 남는 판
set -euo pipefail
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
mkdir -p build/raw build/dist; touch build/.gdignore; rm -f build/raw/* build/dist/*
"$G" --headless --path . --import >/dev/null 2>&1 || true
"$G" --headless --path . --export-release Web build/raw/index.html > build/raw/log.txt 2>&1 || { cat build/raw/log.txt; exit 1; }
if grep -q "SCRIPT ERROR" build/raw/log.txt; then cat build/raw/log.txt; exit 1; fi
python3 - <<'P'
import base64, gzip, json, os, re
parts = {}
for f in ('index.wasm', 'index.pck'):
    d = base64.b64encode(gzip.compress(open('build/raw/' + f, 'rb').read(), 9))
    out = f.replace('index.', '') + '.txt'
    open('build/dist/' + out, 'wb').write(d)
    parts[f] = {'size': len(d), 'file': out}
h = open('build/raw/index.html').read()
assert '/*PARTS*/null' in h
h = h.replace('/*PARTS*/null', json.dumps(parts))
if os.environ.get('ONLINE'):
    h = h.replace('/*SERVER*/null', json.dumps(json.load(open('web/server.json')))).replace('<!--ACCOUNT-->', '<script>\n' + open('web/account.js').read() + '</script>')
    open('build/dist/font.woff2', 'wb').write(open('web/font.woff2', 'rb').read())
else: h = re.sub(r'/\*ONLINE\*/.*?/\*END\*/\n', '', h, flags=re.S)
open('build/dist/index.html', 'w').write(h)
P
cp build/raw/index.js build/raw/index.audio*.js build/dist/
ls -la build/dist
