# 뱅글카트 런

드리프트로 부스터를 모아 달리는 3D 카트 레이싱 로그라이트. Godot 4.5, 폰 터치(세로·가로)와 키보드 지원.

- 시즌 하나 = 3대륙 × 3경기. 순위 안에 들면 부품을 골라 다음 경기로, 못 들면 도전 기회가 준다.
- 트랙은 매번 새로 만들어진다. 세 번째 경기마다 숙적전.
- 시즌이 끝나도 별은 남아 영구 강화와 새 카트에 쓴다.

| 조작 | 터치 | 키보드 |
|---|---|---|
| 방향 | 왼쪽 화살표 단추 | ←→ / A D |
| 드리프트 | 드리프트 단추 | Shift |
| 부스터 | 불꽃 단추 | Ctrl / X |
| 아이템 | 아이템 단추 | Z / Space |

## 구조
- `scripts/data.gd` 카트·부품·경기·강화 수치 (밸런스는 여기서)
- `scripts/track.gd` 트랙 생성, `scripts/race.gd` 주행·상대·아이템 계산
- `scripts/view.gd`, `models.gd`, `mesher.gd` 3D 화면. 모형은 모두 코드로 만든다
- `music/` 배경음악. `python3 tools/make_music.py`로 다시 만든다
- `scripts/looks.gd` 셰이더 재질(도장, 노면, 물, 불꽃). 화질 단계는 `view.gd`의 `set_quality`
- `scripts/kit.gd` 메뉴 부품(판, 카드, 시상대). 부품 모형은 `models.gd`의 `gear_up`, 그림은 `art/`
- `scripts/hud.gd` 계기판과 터치 단추, `scripts/main.gd` 메뉴와 저장, `scripts/sfx.gd` 소리 합성

## 실행과 검사
```
godot --path .                                   # 실행
godot --headless -s tests/bot.gd                 # 봇 주행으로 난이도·막힘 확인
godot --headless --fixed-fps 10 -s tests/flow.gd # 메뉴를 눌러 시즌 완주 (저장 파일을 지우므로 주의)
GODOT=godot tools/build_web.sh                   # 웹 빌드 → build/dist
```
글꼴: Jua (SIL OFL, `fonts/OFL.txt`)
