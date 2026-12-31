#!/bin/bash
# 웹 빌드: GODOT=<실행 파일> tools/build_web.sh  →  build/dist/
# 엔진(약 36MB)과 데이터를 gzip + base64 텍스트로 싣고, web/shell.html이 풀어서 쓴다.
set -euo pipefail
cd "$(dirname "$0")/.."
G=${GODOT:-godot}
mkdir -p build/raw build/dist; touch build/.gdignore; rm -f build/raw/* build/dist/*
"$G" --headless --path . --import >/dev/null 2>&1 || true
"$G" --headless --path . --export-release Web build/raw/index.html 2>&1 | tee build/raw/log.txt
if grep -q "SCRIPT ERROR" build/raw/log.txt; then echo "스크립트 오류로 중단"; exit 1; fi
python3 - <<'P'
import base64,gzip,json
parts={}
for f in ('index.wasm','index.pck'):
    d=base64.b64encode(gzip.compress(open('build/raw/'+f,'rb').read(),9))
    out=f.replace('index.','')+'.txt'
    open('build/dist/'+out,'wb').write(d); parts[f]={'size':len(d),'files':[out]}
h=open('build/raw/index.html').read()
assert '/*PARTS*/null' in h
open('build/dist/index.html','w').write(h.replace('/*PARTS*/null',json.dumps(parts)))
P
cp build/raw/index.js build/raw/index.audio*.js build/dist/
ls -la build/dist
