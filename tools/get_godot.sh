#!/bin/bash
# Godot과 웹 내보내기 틀을 준비한다. 이미 있으면 건너뛴다 (클라우드 세션과 Vercel 빌드가 함께 쓴다)
set -euo pipefail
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
