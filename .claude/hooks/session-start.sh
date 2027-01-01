#!/bin/bash
# 클라우드 세션이 시작될 때 게임을 돌리고 검사하고 빌드할 도구를 준비한다. 이미 있으면 건너뛴다
set -euo pipefail
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then exit 0; fi
cd "${CLAUDE_PROJECT_DIR:-.}"

# Godot 본체와 웹 내보내기 틀
bash tools/get_godot.sh

# 화면 캡처용 가상 화면
if ! command -v xvfb-run >/dev/null; then apt-get update -qq; apt-get install -y -qq xvfb; fi

# 그림과 글꼴을 만드는 파이썬 묶음
if ! python3 -c "import numpy, scipy, PIL, fontTools" 2>/dev/null; then
  python3 -m pip install -q --break-system-packages numpy scipy Pillow fonttools
fi

# 처음 받은 저장소는 그림을 한 번 읽어 들여야 돌아간다
if [ ! -d .godot/imported ]; then godot --headless --path . --import >/dev/null 2>&1 || true; fi
