class_name Data
# 밸런스 수치와 문구. 대부분의 조정은 여기서 한다.

const TOP := 34.0       # 기본 최고 속도(m/s)
const HALF := 9.0       # 도로 반폭
const STAGES := 9       # 3대륙 x 3경기, 세 번째는 숙적전

const KARTS := {
	"duck": {"name": "꽥꽥이", "t": "두루 무난하다", "col": "ffc928", "body": "ff4b3e", "top": 1.0, "turn": 1.0, "gauge": 1.0, "acc": 1.0, "cost": 0},
	"cat": {"name": "냥폭주", "t": "드리프트 게이지가 빨리 찬다", "col": "f7f1e8", "body": "7b4fd6", "top": .985, "turn": 1.06, "gauge": 1.3, "acc": 1.05, "cost": 25},
	"bear": {"name": "곰탱크", "t": "빠르고 무겁다. 회전은 둔하다", "col": "9a6236", "body": "2b7de0", "top": 1.045, "turn": .94, "gauge": .9, "acc": .9, "cost": 45},
}

const WORLDS := [
	{"name": "파도 해변", "sky": ["2f9fe0", "bfeefa"], "ground": "f2d594", "road": "5c6470", "wall": ["ffffff", "ff4b3e"], "line": "fff3c4", "prop": "palm", "fog": "bfeefa", "sun": 1.15, "amb": "cfe6f5"},
	{"name": "단풍 고개", "sky": ["e88b4a", "ffe6b0"], "ground": "b8763a", "road": "554a4e", "wall": ["fff1d6", "8c3a22"], "line": "ffe08a", "prop": "maple", "fog": "ffdca8", "sun": 1.05, "amb": "f3d8c0"},
	{"name": "네온 시가지", "sky": ["140f3a", "5a2a7e"], "ground": "221c46", "road": "2f3050", "wall": ["28e0d8", "ff3f9a"], "line": "ffe94a", "prop": "tower", "fog": "3c2464", "sun": .75, "amb": "a8a0e8"},
]

const BOSSES := [
	{"name": "모래게 집게왕", "t": "바나나 껍질을 흩뿌린다", "col": "ff6a3c", "body": "c22d1a"},
	{"name": "너구리 도깨비", "t": "기름 웅덩이를 깐다", "col": "8a6a58", "body": "2f7a4a"},
	{"name": "챔피언 제로", "t": "로켓을 쏘고 부스터를 몰아 쓴다", "col": "e8ecf5", "body": "22252e"},
]
const RIVALS := [["토순이", "f6d9e2", "ff7fae"], ["개굴장군", "79c24a", "3f8f3a"], ["펭귄씨", "3a4a66", "4fb4e8"], ["여우비", "f08a3c", "ffffff"], ["꿀꿀이", "ffb0b8", "f2a71b"], ["문어발", "b06ad8", "28c0b8"], ["햄찌", "e8b878", "5a6ae0"]]

# need: 통과 순위, n: 상대 수
const RACES := {
	"speed": {"name": "스피드전", "t": "드리프트로 부스터를 모아 달린다", "need": 3, "n": 5, "laps": 3, "coin": 1.0},
	"item": {"name": "아이템전", "t": "물음표 상자에서 아이템이 나온다", "need": 3, "n": 5, "laps": 3, "coin": 1.0, "items": true},
	"rain": {"name": "빗길 경주", "t": "길이 미끄럽다. 희귀 부품이 나온다", "need": 3, "n": 5, "laps": 3, "coin": 1.0, "rain": true, "rare": true},
	"gold": {"name": "황금 경주", "t": "코인이 쏟아지지만 상대가 빠르다", "need": 3, "n": 5, "laps": 3, "coin": 2.2, "hard": .02},
	"crowd": {"name": "난장판", "t": "일곱 대와 아이템 싸움. 4등까지 통과", "need": 4, "n": 7, "laps": 3, "coin": 1.3, "items": true},
	"boss": {"name": "숙적전", "t": "먼저 들어와야 다음 대륙으로 간다", "need": 1, "n": 1, "laps": 3, "coin": 1.5, "rare": true},
}

const ITEMS := {"rocket": "로켓", "peel": "바나나", "shield": "방패", "magnet": "자석", "storm": "먹구름", "boost": "부스터"}

const PARTS := {
	"engine": {"name": "고출력 엔진", "max": 5, "t": "최고 속도 +3%"},
	"gear": {"name": "경주용 기어", "max": 3, "t": "가속 +25%"},
	"tire": {"name": "끈끈이 타이어", "max": 3, "t": "회전력 +8%, 드리프트가 안정됨"},
	"gauge": {"name": "충전 코일", "max": 4, "t": "드리프트 게이지 충전 +22%"},
	"snap": {"name": "순간 점화", "max": 3, "t": "드리프트 끝 순간 부스터가 더 길고 강함"},
	"turbo": {"name": "터보 노즐", "max": 3, "t": "부스터 속도 +5%"},
	"tank": {"name": "대형 탱크", "max": 3, "t": "부스터 지속 +20%"},
	"rack": {"name": "부스터 선반", "max": 2, "t": "부스터를 하나 더 보관, 하나 들고 출발"},
	"chain": {"name": "연속 드리프트", "max": 2, "rare": true, "t": "1초 안에 이어진 드리프트는 게이지 +60%"},
	"draft": {"name": "꼬리물기", "max": 2, "t": "상대 뒤를 따라가면 더 빨라지고 게이지도 참"},
	"bumper": {"name": "황소 범퍼", "max": 1, "rare": true, "t": "부스터 중 들이받은 상대가 빙글 돔"},
	"wall": {"name": "고무 옆구리", "max": 2, "t": "벽에 부딪혀 잃는 속도가 절반"},
	"magnet": {"name": "코인 자석", "max": 2, "t": "코인을 멀리서 끌어옴"},
	"greed": {"name": "황금 엔진", "max": 2, "t": "경기 중 코인 하나마다 최고 속도 +0.25%"},
	"lap": {"name": "한 바퀴의 선물", "max": 1, "rare": true, "t": "새 바퀴를 시작할 때 부스터 +1"},
	"guard": {"name": "비상 방패", "max": 2, "t": "경기마다 방패 1개로 공격을 자동으로 막음"},
	"bag": {"name": "선물 가방", "max": 1, "t": "어떤 경기든 아이템을 들고 출발"},
	"late": {"name": "뒷심", "max": 2, "t": "4등 이하일 때 최고 속도 +5%"},
	"flame": {"name": "불꽃 자국", "max": 1, "rare": true, "t": "부스터 중 뒤에 바짝 붙은 상대를 느리게"},
	"sticker": {"name": "행운 스티커", "max": 2, "t": "코인 획득 +30%"},
}

const META := {
	"top": {"name": "엔진 오일", "max": 5, "t": "기본 최고 속도 +0.8%", "cost": 6},
	"gauge": {"name": "드리프트 교본", "max": 5, "t": "게이지 충전 +5%", "cost": 6},
	"life": {"name": "예비 타이어", "max": 2, "t": "도전 기회 +1", "cost": 20},
	"reroll": {"name": "단골 할인", "max": 3, "t": "부품 다시 뽑기 +1", "cost": 9},
	"coin": {"name": "두둑한 주머니", "max": 3, "t": "코인 30개를 들고 시작", "cost": 7},
	"start": {"name": "후원 계약", "max": 1, "t": "부품 하나를 골라 시작", "cost": 30},
}

static func stats(run: Dictionary) -> Dictionary:
	var p: Dictionary = run.parts
	var m: Dictionary = run.meta
	var k: Dictionary = KARTS[run.kart]
	var l := func(id: String) -> int: return int(p.get(id, 0))
	return {
		"top": TOP * k.top * (1 + .008 * m.get("top", 0)) * (1 + .03 * l.call("engine")), "acc": k.acc * (1 + .25 * l.call("gear")),
		"turn": k.turn * (1 + .08 * l.call("tire")), "gauge": k.gauge * (1 + .05 * m.get("gauge", 0)) * (1 + .22 * l.call("gauge")),
		"snap": l.call("snap"), "turbo": 1.3 + .05 * l.call("turbo"), "tank": 2.4 * (1 + .2 * l.call("tank")), "rack": 2 + l.call("rack"),
		"chain": l.call("chain"), "draft": l.call("draft"), "bumper": l.call("bumper"), "wall": pow(.5, l.call("wall")), "magnet": l.call("magnet"),
		"greed": l.call("greed"), "lap": l.call("lap"), "guard": l.call("guard"), "bag": l.call("bag"), "late": l.call("late"), "flame": l.call("flame"),
	}

static func new_run(kart: String, meta: Dictionary) -> Dictionary:
	return {"stage": 0, "kart": kart, "parts": {}, "coins": 30 * int(meta.get("coin", 0)), "lives": 3 + int(meta.get("life", 0)), "stars": 0,
		"rerolls": int(meta.get("reroll", 0)), "time": 0.0, "wins": 0, "races": 0, "next": "speed", "meta": meta.duplicate()}

static func roll_parts(run: Dictionary, n: int, rare := false) -> Array:
	var pool := []
	for k in PARTS:
		if int(run.parts.get(k, 0)) < PARTS[k].max: pool.append(k)
	var out := []
	while out.size() < n and not pool.is_empty():
		var w := []
		var sum := 0.0
		for k in pool:
			var x := (2.4 if rare else .5) if PARTS[k].has("rare") else 1.0
			if run.parts.has(k): x *= 1.3
			w.append(x)
			sum += x
		var q := randf() * sum
		var i := 0
		while i < pool.size() - 1 and q > w[i]:
			q -= w[i]
			i += 1
		out.append(pool.pop_at(i))
	return out
