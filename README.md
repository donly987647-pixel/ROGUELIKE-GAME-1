# 잿불 사냥꾼

디아블로식 아이템 파밍과 하데스식 조작을 합친 3D 핵앤슬래시 로그라이트. Godot 4.5, 키보드·마우스·폰 터치(가로) 지원.

- 한 판은 3막. 막마다 방 6개(전투·정예·소굴·상점·보물·샘·제단)와 보스가 있다.
- **막 보스를 잡아야 그 막에서 얻은 장비와 골드가 확정된다.** 그 전에 죽으면 그 막에서 얻은 것만 잃는다.
- 확정한 장비·골드·강화는 다음 판에도 이어지고, 3막을 깨면 더 센 난이도가 열린다.
- 장비 5등급, 고유 효과를 가진 전설·신화 24개. 보스 전용·상점 전용·고난도 전용이 따로 있다.
- 강화는 새 장비로 옮길 수 있고, 지금 것보다 강한 장비에는 초록 화살표가 붙는다.

| 조작 | 키보드·마우스 | 터치 |
|---|---|---|
| 이동 | WASD / 화살표 | 왼쪽 화면 어디든 끌기 |
| 공격 | J / 왼클릭 (누르고 있으면 연타) | 다가가면 자동, 또는 큰 단추 |
| 대시 (무적) | Space / Shift | 화살 단추 |
| 기술 1, 2 | K, L / Q, E / 오른클릭 | 작은 단추 둘 |
| 궁극기 | I / R | 폭발 단추 |
| 장비 / 일시정지 | Tab / Esc | 오른쪽 위 |

## 구조
- `scripts/data.gd` **모든 수치** (드랍률, 고유 아이템, 축복, 적, 난이도)
- `scripts/loot.gd` 등급 추첨과 아이템 생성, `vault.gd` 저장·확정·강화·상점, `run.gd` 방 순서와 적 무리
- `scripts/arena.gd` 전투 진행, `hero.gd` 주인공, `foe.gd` 적과 보스, `fx.gd` 타격 효과
- `scripts/models.gd`, `mesher.gd` 모형 (모두 코드), `shaders/` 재질, `orb.gd` 생명력·분노 구슬, `icon.gd` 아이콘
- 고유·세트 장비의 색과 덧붙임은 `models.gd`의 `SKIN` 표 하나로 정하고, 그림과 캐릭터 모습이 함께 바뀐다. 세트 효과는 `data.gd`의 `SETS`
- `tests/pad.gd` 게임패드 시험, `tools/shrink_fonts.py` 글꼴 줄이기. 새 글자를 쓰면 원본 글꼴로 다시 돌린다
- `art/` 바닥·벽·액자·아이콘 그림. 직접 고치지 말고 `python3 tools/make_art.py`(numpy, Pillow)로 다시 만든 뒤 `godot --headless --path . --import`
- `scripts/doll.gd` 뼈대와 동작 재생, `trail.gd` 칼 자취. 동작 묶음 `art/moves.res`는 `tools/make_moves.gd`가 원본 GLB에서 옮겨 만든다
- 막 소개 풍경 `art/vista*.webp`는 `tools/make_vista.gd`로 게임 모형을 찍은 것
- `scripts/ui.gd` 메뉴, `hud.gd` 계기판과 터치, `main.gd` 전체 흐름, `sfx.gd` 소리 합성
- `music/`는 `python3 tools/make_music.py`로 다시 만든다

## 실행과 검사
```
godot --path .                                                                  # 실행
godot --headless --path . -s tests/rules.gd                                     # 확률·확정·저장·강화 규칙
godot --headless --fixed-fps 60 --path . -s tests/effects.gd                    # 고유 효과 24개
godot --headless --fixed-fps 30 --path . -s tests/bot.gd -- 6 1 1 up clumsy     # 봇이 6판 (난이도 확인, 끝에 bow·great를 붙이면 그 무기만)
xvfb-run godot --fixed-fps 30 --path . -s tests/shots.gd -- <폴더>              # 화면 캡처
tools/build_web.sh                                                              # 웹 빌드 → build/dist
```
설계와 계획은 `docs/superpowers/`에 있다. 글꼴: Song Myung, Hahmlet (SIL OFL, `fonts/`)

캐릭터 동작: [KayKit Character Pack: Skeletons](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0) (Kay Lousberg, CC0)의 동작을 우리 뼈대에 옮겨 썼다.
