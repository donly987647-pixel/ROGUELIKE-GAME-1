#!/bin/bash
# Vercel이 부르는 빌드: 도구를 받아 로그인이 있는 웹판을 build/dist에 굽는다 (vercel.json)
set -euo pipefail
cd "$(dirname "$0")/.."
bash tools/get_godot.sh
godot --headless --path . --import >/dev/null 2>&1 || true # 처음 받은 저장소는 그림을 한 번 읽어 들여야 한다
ONLINE=1 bash tools/build_web.sh
