#!/bin/bash
# 클라우드 세션이 시작될 때 게임을 돌리고 검사하고 빌드할 도구를 준비한다. 이미 있으면 건너뛴다
set -euo pipefail
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then exit 0; fi
cd "${CLAUDE_PROJECT_DIR:-.}"

V=4.5
URL="https://github.com/godotengine/godot/releases/download/$V-stable"

# Godot 본체
if ! godot --version 2>/dev/null | grep -q "^$V\.stable"; then
  t=$(mktemp -d)
  curl -fsSL --retry 3 -o "$t/g.zip" "$URL/Godot_v$V-stable_linux.x86_64.zip"
  python3 -I -m zipfile -e "$t/g.zip" "$t"
  install -m 755 "$t/Godot_v$V-stable_linux.x86_64" /usr/local/bin/godot
  rm -rf "$t"
fi

# 화면 캡처용 가상 화면
if ! command -v xvfb-run >/dev/null; then apt-get update -qq; apt-get install -y -qq xvfb; fi

# 그림과 글꼴을 만드는 파이썬 묶음
if ! python3 -c "import numpy, scipy, PIL, fontTools" 2>/dev/null; then
  python3 -m pip install -q --break-system-packages numpy scipy Pillow fonttools
fi

# 웹 내보내기 틀. 전체는 1GB가 넘어서 쓰는 파일만 골라 받는다
d="$HOME/.local/share/godot/export_templates/$V.stable"
if [ ! -s "$d/web_nothreads_release.zip" ]; then
  mkdir -p "$d"
  python3 -I - "$URL/Godot_v$V-stable_export_templates.tpz" "$d" <<'P'
import io, os, sys, urllib.request, zipfile
url, d = sys.argv[1:]
class Far(io.RawIOBase):  # 멀리 있는 압축 파일을 필요한 곳만 읽는다
    def __init__(s):
        with urllib.request.urlopen(urllib.request.Request(url, method='HEAD')) as r: s.url, s.n = r.url, int(r.headers['Content-Length'])
        s.p = 0
    def seekable(s): return True
    def readable(s): return True
    def tell(s): return s.p
    def seek(s, o, w=0): s.p = [0, s.p, s.n][w] + o; return s.p
    def readinto(s, b):
        if s.p >= s.n or not len(b): return 0
        q = urllib.request.Request(s.url, headers={'Range': f'bytes={s.p}-{min(s.n, s.p + len(b)) - 1}'})
        with urllib.request.urlopen(q) as r:
            assert r.status == 206
            x = r.read()
        b[:len(x)] = x; s.p += len(x); return len(x)
z = zipfile.ZipFile(io.BufferedReader(Far(), 1 << 22))
for f in ('web_nothreads_release.zip', 'version.txt'):
    x = z.read('templates/' + f)
    open(f'{d}/{f}.part', 'wb').write(x); os.replace(f'{d}/{f}.part', f'{d}/{f}')
P
fi

# 처음 받은 저장소는 그림을 한 번 읽어 들여야 돌아간다
if [ ! -d .godot/imported ]; then godot --headless --path . --import >/dev/null 2>&1 || true; fi
