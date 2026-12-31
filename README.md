# 디저트 왕국 대소동

폭신한 도트 그림의 핵앤슬래시 로그라이트. 아이템 파밍과 빠른 조작을 합쳤다. Godot 4.5, 키보드·마우스·게임패드·폰 터치(가로, 세로) 지원.
(예전 3D 판 "잿불 사냥꾼"은 `claude/beautiful-einstein-kb4s0h` 가지에 있다.)

- 걸어 다니는 **마을**이 거점이다. 디저트 던전(난이도 선택), 대장간(강화·옵션·분해), 판매점(팔기·되사기), 창고, 의상실, 도감관이 있다.
- **코스튬** 14벌은 저마다 능력이 다르고, 업적이나 골드로 얻어 의상실에서 갈아입는다.
- 한 판은 3막. 막마다 방 4개(전투·정예·소굴·상점·보물·샘·마법 솥)와 보스가 있다.
- **막 보스를 잡아야 그 막에서 얻은 장비와 골드가 확정된다.** 그 전에 쓰러지면 그 막에서 얻은 것만 잃는다.
- 확정한 장비·골드·강화는 다음 판에도 이어지고, 3막을 깨면 더 센 난이도가 열린다.
- 등급은 일반, 희귀, 레어, 전설, 유니크, 신화. 장비에는 그 위에 **태초**가 하나 더 있다.
- 방을 정리하면 상자에서 **유물** 카드 3장이 나온다(72종). 보통 방 확률은 45/28/16/7/3/1%. 유물은 그 판에서만 산다.
- 장비는 156종: 기본 81, 고유 46, 세트 5벌(20개), 태초 9. 보스 전용·상점 전용·고난도 전용이 따로 있다.
- 공격을 대시로 아슬아슬하게 피하면 기술이 1.3초 빨리 돌아온다.
- 도감에 못 얻은 장비와 유물은 `???`로 남고, 확률표에서 지금의 실제 확률을 본다.

| 조작 | 키보드·마우스 | 터치 |
|---|---|---|
| 이동 | WASD / 화살표 | 왼쪽 화면 어디든 끌기 |
| 공격 | J / 왼클릭 (누르고 있으면 연타) | 다가가면 자동, 또는 분홍 단추 |
| 대시 (무적) | Space / Shift | 파란 단추 |
| 기술 1, 2 | K, L / Q, E / 오른클릭 | 보라 단추 둘 |
| 궁극기 | I / R | 노란 단추 |
| 유물 고르기 | 1 ~ 4 또는 클릭 | 카드 누르기 |
| 장비 / 일시정지 | Tab / Esc | 오른쪽 위 |
| 마을 건물에 들어가기 | E·F·Enter / 건물 클릭 | 건물을 톡 / 분홍 단추 |

## 구조
- `scripts/data.gd` **모든 수치** (드랍률, 장비, 유물, 적, 난이도)
- `scripts/loot.gd` 등급 추첨과 아이템 생성, `vault.gd` 저장·확정·강화·상점·유물, `run.gd` 방 순서와 적 무리
- `scripts/arena.gd` 전투 진행과 방 그리기, `hero.gd` 주인공, `foe.gd` 적과 보스, `fx.gd` 타격 효과
- 화면은 1/3 크기로 그려 정수배로 키운다. 세계 1칸 = 도트 16개(`Art.U`)
- `art/`와 `scripts/atlas.gd`는 `python3 tools/make_pixels.py`(numpy, scipy, Pillow)가 만든다. 직접 고치지 말고 `tools/pixel/`을 고친 뒤 `godot --headless --path . --import`
- 그림 이름: 유물 `r_<이름>`, 장비 `i_<이름>`(기본 장비는 `i_<부위><등급>`에 b, c), 코스튬 `c_<이름>_<0~8>`, 건물 `b_<이름>`, 적 `<이름>_<0~8>`
- `scripts/ui.gd` 메뉴와 도감, `hud.gd` 계기판과 터치, `main.gd` 전체 흐름, `sfx.gd` 소리 합성
- `music/`는 `python3 tools/make_music.py`로 다시 만든다
- 글꼴은 도트가 맞도록 10과 12의 배수 크기로만 쓴다. 새 글자를 쓰면 `tools/shrink_fonts.py <원본 폴더>`를 다시 돌린다

## 실행과 검사
```
godot --path .                                                                  # 실행
godot --headless --path . -s tests/rules.gd                                     # 확률·확정·저장·강화·유물·도감 규칙
godot --headless --fixed-fps 60 --path . -s tests/effects.gd                    # 장비와 유물의 고유 효과
godot --headless --fixed-fps 60 --path . -s tests/pad.gd                        # 게임패드
godot --headless --fixed-fps 30 --path . -s tests/bot.gd -- 5 1 1 up clumsy     # 봇이 5판 (난이도 확인, 끝에 bow·great를 붙이면 그 무기만)
xvfb-run godot --fixed-fps 30 --resolution 1280x720 --path . -s tests/shots.gd -- <폴더>              # 화면 캡처
tools/build_web.sh                                                              # 웹 빌드 → build/dist
```
그림·음악·소리는 모두 이 저장소의 코드로 만들었다. 글꼴: [Galmuri](https://github.com/quiple/galmuri) (SIL OFL, `fonts/OFL-Galmuri.txt`)
