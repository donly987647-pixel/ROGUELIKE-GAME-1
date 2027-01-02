class_name D
extends RefCounted
# 모든 수치는 여기에 모은다. 밸런스는 이 파일만 고치면 된다.

const RAR := ["일반", "희귀", "영웅", "고대", "유적", "서사", "전설", "에픽", "신화", "태초"]
const RCOL := [Color("a8989c"), Color("4fbb62"), Color("3f92f2"), Color("9a5cf5"), Color("f58a1e"), Color("f048b8"), Color("f0302c"), Color("00a8c8"), Color("b0b6ff"), Color("d49a00")]
const SLOTS := ["weapon", "helm", "armor", "cape", "glove", "belt", "boot", "ring", "neck"]
const SLOT_KO := {"weapon": "무기", "helm": "모자", "armor": "옷", "cape": "망토", "belt": "허리띠", "glove": "장갑", "boot": "장화", "ring": "반지", "neck": "목걸이"}
const KINDS := ["sword", "great", "bow", "wand", "dual"]
const KIND_KO := {"sword": "검", "great": "대검", "bow": "활", "wand": "마법봉", "dual": "쌍단검"}
const FAR := ["bow", "wand"] # 멀리서 싸우는 무기

# 능력치: 이름, 퍼센트 여부
const STAT := {
	"atk": ["공격력", false], "hp": ["생명력", false], "armor": ["방어력", false], "heal": ["처치 시 회복", false],
	"crit": ["치명타 확률", true], "critd": ["치명타 피해", true], "aspd": ["공격 속도", true], "mspd": ["이동 속도", true],
	"skill": ["스킬 피해", true], "cdr": ["재사용 단축", true], "gold": ["골드 획득", true], "luck": ["행운", true],
}
const MORE := {"all": ["모든 피해", true], "guard": ["받는 피해 감소", true], "dashr": ["대시 회복 속도", true]} # 유물로만 오르는 것
const CAP := {"crit": 100, "aspd": 140, "mspd": 45, "cdr": 60, "guard": 60}
# 부위별 기본 능력치 (일반 C랭크 기준)
const BASE := {
	"sword": {"atk": 12}, "great": {"atk": 12}, "bow": {"atk": 12}, "wand": {"atk": 12}, "dual": {"atk": 12},
	"helm": {"hp": 22, "armor": 5}, "armor": {"hp": 30, "armor": 10}, "glove": {"atk": 3, "armor": 4},
	"boot": {"armor": 5, "hp": 12}, "ring": {"atk": 4}, "neck": {"hp": 16, "atk": 2},
	"cape": {"armor": 5, "hp": 10}, "belt": {"hp": 16, "armor": 3},
}
# 무기의 손맛은 달라도 공격력 1의 값은 같게: 휘두르는 빠르기, 여러 번 맞히기, 닿는 거리, 기술까지 실제로 싸워 잰 피해(tests/power.gd)를 고르게 맞추는 배율
const HAND := {"sword": 1.11, "great": 1.27, "bow": .78, "wand": 1.03, "dual": .92} # 활과 마법봉은 멀리서 안전하게 때리는 몫을 조금 뺐다
# 무작위 옵션 [최소, 최대]. 등급과 랭크에 따라 커진다
const AFFIX := {
	"atk": [2, 5], "hp": [10, 22], "armor": [3, 7], "heal": [.5, 1], "crit": [3, 8], "critd": [10, 25], "aspd": [4, 10],
	"mspd": [3, 7], "skill": [8, 18], "cdr": [4, 8], "gold": [8, 20], "luck": [5, 14],
}
const AFF_N := [1, 2, 3, 3, 4, 4, 5, 6, 6, 7]
const RAR_MUL := [1.0, 1.12, 1.26, 1.37, 1.48, 1.68, 2.05, 2.5, 3.0, 3.7]
const WIDER := {6: 1.95, 7: 2.35, 8: 2.9} # 바꾸기 전의 값. 옛 장비를 옮길 때만 쓴다

# 장비 드랍표 (%). 일반, 희귀, 영웅, 고대, 유적, 서사, 전설, 에픽, 신화, 태초
const DROP := { # 유적 이상은 두세 번 모험하면 한 번쯤. 줍는 수는 적고 하나하나가 쓸모 있게: 낮은 것은 합성의 재료가 된다
	"mob": [61.558, 28.8, 7.75, 1.51, 0.3, 0.068, 0.012, 0.00136, 0.00048, 0.00016], "elite": [43.93, 36.11, 13.66, 5.1, 0.96, 0.2, 0.034, 0.004, 0.00144, 0.00056], "chest": [36.63, 35.66, 18.31, 7.8, 1.28, 0.27, 0.042, 0.0054, 0.00192, 0.00068],
	"boss": [0.0, 43.74, 28.88, 19.8, 5.8, 1.46, 0.262, 0.0402, 0.0124, 0.0054],
	"pull": [0.0, 59.4, 29.7, 9.3, 1.28, 0.27, 0.042, 0.0054, 0.00192, 0.00068],
}
# 유물 등급표 (%). room 보통 방, elite 정예·소굴, boss 막 보스
const RELIC_DROP := {"room": [48.91, 30.32, 14.67, 5.7, 0.3, 0.08, 0.018, 0.00136, 0.00048, 0.00016], "elite": [0.0, 50.82, 33.88, 14.1, 0.88, 0.25, 0.06, 0.0068, 0.0024, 0.0008], "boss": [0.0, 0.0, 64.85, 32.55, 1.84, 0.6, 0.136, 0.0164, 0.0058, 0.0018]}
const MOB_DROP := .05 # 적이 많으니 한 마리의 몫은 적다
const ELITE_DROP := .7
const BOSS_DROP := 2 # 보스가 떨구는 장비 수
const LEG_CAP := 20.0  # 유적 이상은 이보다 자주 나오지 않는다. 넘치는 행운은 전설 이상과 품질로 간다
const UNI_CAP := 6.0   # 그 안에서 서사의 몫
const MYTH_CAP := 3.0  # 그 안에서 전설 이상의 몫
const PULL_CAP := [6.0, 1.8, .5] # 값싼 장비 뽑기의 천장
static func cap(src: String) -> Array: return PULL_CAP if src == "pull" else [LEG_CAP, UNI_CAP, MYTH_CAP] # [유적 이상, 서사, 전설 이상]
const SPILL := 50.0    # 넘친 행운 이만큼마다 품질을 한 번 더 뽑는다
const SPILL_MAX := 3.0
const PITY_STEP := .002 # 못 얻을 때마다 유적 확률에 더한다(%p). 열 번쯤 모험하면 기본만큼 쌓인다
const PITY_MAX := 1.0
const BOSS_OWN := .5  # 보스의 유적 이상 중 전용템 비율
const LAND_OWN := .2  # 유물은 여러 보스가 나눠 갖는 지역 것이라 덜 겹치게
const PULL_OWN := .3 # 뽑기에서만 나오는 것의 몫
const DEEP_OWN := .2
const ELITE_OWN := .45 # 고유 정예가 고대~전설을 줄 때, 그 정예만 주는 것일 몫
# 뽑기: cost 한 번 값, ten 열 번에 하나는 이 등급부터, cap번 안에 top 등급부터가 반드시 나온다
const GACHA := {
	"gear": {"n": "장비 뽑기", "d": "희귀부터 태초까지!", "src": "pull", "cost": 1000.0, "ten": 3, "top": 4, "cap": 100, "c": "ff9a3c"},
	"pet": {"n": "펫 알 뽑기", "d": "알이 바로 깨어난다", "src": "", "cost": 2500.0, "ten": 2, "top": 4, "cap": 80, "c": "4fbb62"},
	"relic": {"n": "유물 뽑기", "d": "이번 모험 동안 쓰는 유물", "src": "", "cost": 200.0, "ten": 0, "top": 9, "cap": 0, "c": "3f92f2"},
}
const JOIN := 3 # 같은 장비(일반, 희귀, 영웅은 부위와 등급이 같으면 된다) 가운데 랭크까지 같은 것 이만큼을 합치면 랭크가 하나 오른다. 등급은 그대로다
const ECHO := .35 # 던전에서 이미 모으고 있는 장비가 다시 나올 확률. 셋을 모으는 일이 까마득하지 않게

# ---------- 랭크 ----------
# 장비가 자라는 길. 주울 때는 낮은 것이 대부분이고, 높은 랭크는 합성으로 올린다. 기본 능력치와 옵션 모두에 곱한다 [이름, 배율, 나올 확률(%), 빛깔]
const QUAL := [["F", .7, 40.0, Color("8a7a80")], ["E", .8, 28.0, Color("7a8a6a")], ["D", .9, 16.0, Color("3a9a58")], ["C", 1.0, 9.0, Color("2a82d8")], ["B", 1.15, 4.5, Color("7a50e0")], ["A", 1.35, 1.8, Color("e07a10")], ["S", 1.6, .6, Color("e8308a")], ["SS", 2.0, .1, Color("e02030")]]
const QUAL_WAS := [.8, .87, .94, 1.0, 1.08, 1.17, 1.28, 1.45] # 바꾸기 전의 배율. 옛 장비를 옮길 때만 쓴다
const FINE := ["boss"] # 여기서 나온 것은 두 번 뽑아 좋은 쪽을 갖는다
static func q(it: Dictionary) -> int: return int(it.get("q", 3)) # 품질이 없던 때의 장비는 C
static func quality(it: Dictionary) -> String: return QUAL[q(it)][0] + "급"
static func kind_ko(it: Dictionary) -> String: return KIND_KO[it.kind] if it.slot == "weapon" else SLOT_KO[it.slot]

# ---------- 무기 돌려 쓰기 ----------
# 숙련: 무기마다 따로 오르고, 오를 때마다 어떤 무기를 들어도 통하는 힘을 준다. 낮은 단계일수록 빨리 올라 여러 무기를 쓰는 쪽이 이득이다
const MASTERY := [3, 5, 8, 12, 17, 24, 33, 45, 60, 80] # 다음 단계까지 드는 숙련도. 방 하나에 1, 막 보스에 4
const MASTER_UP := [{"atkp": 1.5}, {"hpp": 1.5}] # 홀수 단계, 짝수 단계
const RESTED := 3     # 다른 무기를 쓰는 동안 이만큼까지 기운이 쌓인다
const REST_UP := {"all": 6, "luck": 15, "gold": 15} # 기운 하나마다 그 모험 동안
const SHARE := .7     # 가장 높이 강화해 본 무기의 강화가 다른 무기에도 이만큼 통한다
static func mastery(n: int) -> int: # 숙련도 → 단계
	var l := 0
	while n >= mastery_need(l):
		n -= mastery_need(l)
		l += 1
	return l
static func mastery_need(l: int) -> int: return MASTERY[l] if l < MASTERY.size() else 80 + 20 * (l - MASTERY.size() + 1) # 끝이 없다
static func mastery_left(n: int) -> Array: # [이 단계에서 모은 것, 이 단계에 드는 것]
	var l := 0
	while n >= mastery_need(l):
		n -= mastery_need(l)
		l += 1
	return [n, mastery_need(l)]

# ---------- 전투력 ----------
# 효과 하나의 값어치 [공격이 이만큼 세진 셈, 이만큼 더 버티는 셈]. 공격은 tests/power.gd로 잰 값을 바탕으로, 조건이 붙거나 잴 수 없는 것은 어림한 값이다
const WORTH := {
	"chain": [.28, 0], "hole": [.57, .08], "starfall": [.71, 0], "critboom": [.4, 0], "critarrow": [.16, 0], "clone": [.36, 0], "pulse": [.24, 0], "gamble": [.31, 0], "orbit": [.16, .05], "aura": [.19, .04],
	"meteor": [.4, 0], "infinity": [.27, 0], "combo": [.28, 0], "dashatk": [.14, 0], "trophy": [.25, 0], "execute": [.09, 0], "quake": [.36, 0], "mines": [.14, 0], "ult": [.1, 0], "candy": [.3, 0],
	"hoard": [.2, 0], "rage": [.11, 0], "giant": [.13, 0], "dashbolt": [.07, 0], "pet": [.22, 0], "wave": [.13, 0], "fury": [.19, 0], "midas": [.12, 0], "burn": [.13, 0], "popkill": [.09, 0], "double": [.09, 0],
	"reset": [.1, 0], "souls": [.11, 0], "encore": [.07, 0], "skillnova": [.12, .08], "first": [.08, 0], "roomult": [.05, 0], "crusher": [.05, 0], "homing": [.08, .03], "skillreset": [.06, 0], "enter": [.1, .06],
	"hale": [.2, 0], "duel": [.07, 0], "focus": [.23, 0], "tempo": [.15, 0], "crowd": [.19, 0], "ultclone": [.3, 0], "ultbuff": [.23, 0], "ultmeteor": [.18, 0], "caffeine": [.15, 0], "runner": [.16, 0],
	"snow": [.25, 0], "sniper": [.04, 0], "lonely": [.1, 0], "exploit": [.03, 0], "elitebane": [.15, 0], "toaster": [.14, 0], "yoyo": [.18, 0], "mark": [.16, 0], "raincloud": [.17, 0], "skybolt": [.2, 0],
	"aftershock": [.06, .03], "pinball": [.06, 0], "rush": [.07, .02], "charge": [.07, 0], "splinter": [.06, 0], "ambush": [.05, 0], "party": [.02, 0], "barrage": [.06, 0], "swarm": [.05, 0], "burnkill": [.11, 0],
	"echo": [.07, 0], "billiard": [.04, .02], "petpow": [.03, 0], "egg2": [.08, 0], "laststand": [.05, .08], "berserk": [.1, .05], "speaker": [.1, .1], "bowling": [.04, .04], "revenge": [.16, .02],
	"frostkill": [.07, .1], "frostdash": [.06, .08], "snowman": [.05, .1], "icecrit": [0, .1], "knock": [0, .1], "helmet": [0, .12], "lunchbox": [0, .15], "emergency": [0, .2], "dodge": [0, .14],
	"bribe": [0, .18], "killheal": [0, .15], "clearheal": [0, .18], "critfeed": [.04, .18], "snackkill": [0, .08], "longdash": [0, .06], "barrier": [.03, .45], "dash1": [.03, .15], "erase": [.03, .1], "feast": [0, .25],
	"frost": [.08, .3], "grazeheal": [0, .1], "grit": [0, .3], "plate": [.03, .3], "revive": [0, .35], "slowfield": [.05, .22], "stand": [0, .08], "thorns": [.04, .05], "timeslow": [.06, .1], "ultnova": [.03, .1],
	"haggle": [0, 0], "goldkill": [0, 0], "interest": [0, 0], "gacha": [0, 0], "present": [0, 0], "santa": [0, 0], "evolve": [0, 0], "four": [0, 0],
}
const CRITTY := ["critarrow", "critboom"] # 치명타가 나야 터지는 효과
const AIM := {"even": [.6, "가장 강하게", "전투력이 가장 높은 조합"], "fight": [.85, "공격 위주", "버티기를 덜고 더 빨리 잡는다"], "live": [.3, "생존 위주", "공격을 덜고 덜 죽는다"]} # 공격을 얼마나 높이 치고 고를까. 보여 주는 전투력은 언제나 even의 잣대 하나다
const PART_OF := {"sword": [.66, .26, .08], "great": [.67, .26, .07], "bow": [.56, .28, .16], "wand": [.61, .27, .12], "dual": [.58, .29, .13]} # 실제로 싸워 잰 피해에서 기본 공격, 스킬, 궁극기의 몫 (tests/power.gd)

const LOOK := ["", "b", "c", "d", "e", "f"] # 생김새마다 그림 이름의 꼬리
const NAMES := { # 부위 → 등급 → 생김새 여섯
	"sword": [["와플 단검", "바게트 검", "쿠키 나이프", "피자 커터", "깨찰 막대 검", "허브 나무칼"], ["막대사탕 검", "민트바 검", "딸기우유 검", "귤 줄무늬 검", "솜사탕 소다 검", "청포도 검"], ["설탕유리 세검", "커스터드 검", "포도 소다 검", "딸기 하트 검", "민트 별 세검", "포도 젤리 검"]],
	"great": [["밀대", "꽈배기 몽둥이", "나무 주걱", "국자 몽둥이", "달걀 프라이팬", "초코칩 쟁반"], ["초코바 대검", "딸기바 대검", "생크림 대검", "구운 옥수수 대검", "민트초코 대검", "소다 막대 대검"], ["케이크칼", "빙수 대검", "와플 메이스", "딸기 젤리 대검", "마카롱 꼬치", "별밤 대검"]],
	"bow": [["프레첼 활", "크래커 활", "시나몬 활", "양은 활", "딸기잼 활", "초코 식빵 활"], ["막대사탕 활", "민트초코 활", "레몬 사탕 활", "당근 활", "복숭아 활", "키위 활"], ["포도맛 활", "딸기맛 활", "소다맛 활", "딸기 하트 활", "민트 방울 활", "별빛 꿀 활"]],
	"wand": [["쿠키 요술봉", "꿀뜨개", "별과자 막대", "양은 숟가락 봉", "호두 세 알 봉", "네모 와플 봉"], ["막대사탕 요술봉", "딸기꽃 요술봉", "솜사탕 요술봉", "귤 요술봉", "소다 소용돌이 봉", "달걀꽃 요술봉"], ["별사탕 지팡이", "레몬 초승달 봉", "하트 젤리 봉", "도넛 고리 봉", "날개 하트 봉", "민트 눈꽃 봉"]],
	"dual": [["와플 쌍단검", "꼬마 포크 한 쌍", "아몬드 쌍단검", "감자칼 한 쌍", "고기 꼬치 한 쌍", "버터나이프 한 쌍"], ["막대사탕 쌍단검", "민트초코 쌍단검", "딸기우유 쌍단검", "귤 쌍단검", "소다 쌍단검", "레몬 쌍단검"], ["소다 유리 쌍단검", "포도 젤리 쌍단검", "멜론 크림 쌍단검", "딸기 유리 쌍단검", "민트 젤리 쌍단검", "흑당 포도 쌍단검"]],
	"helm": [["종이 고깔", "밀짚 두건", "호두 베레모", "양은 냄비", "삼베 두건", "종이봉투 모자"], ["제빵사 모자", "딸기 베레모", "민트 비니", "귤 신사 모자", "소다 방울 비니", "딸기 두건"], ["컵케이크 모자", "별사탕 중절모", "하트 크림 모자", "분홍 도넛 모자", "수박 모자", "별 포도 베레모"]],
	"armor": [["밀가루 앞치마", "쌀겨 조끼", "줄무늬 앞치마", "쑥떡 조끼", "양철 조끼", "땅콩 조끼"], ["솜사탕 조끼", "민트칩 조끼", "망고 조끼", "소다 줄무늬 조끼", "키위 조끼", "레몬 별 조끼"], ["와플 갑옷", "포도 별 갑옷", "소다 하트 갑옷", "딸기 점박이 갑옷", "초코민트 갑옷", "민트 하트 갑옷"]],
	"cape": [["밀가루 포대 망토", "빵 봉투 망토", "은박지 망토", "쑥 행주 망토", "누룽지 망토", "체크 식탁보 망토"], ["딸기우유 망토", "민트초코 망토", "레몬 망토", "소다 별 망토", "키위 망토", "솜사탕 줄무늬 망토"], ["포도 별 망토", "소다 거품 망토", "휘핑크림 날개", "딸기 하트 망토", "초코민트 망토", "망고 나비 날개"]],
	"belt": [["비스킷 허리띠", "끈 허리띠", "병뚜껑 허리띠", "쑥떡 허리띠", "밀짚 리본 허리띠", "땅콩 허리띠"], ["딸기 리본 허리띠", "민트 허리띠", "귤 하트 허리띠", "소다 별 허리띠", "수박 허리띠", "포도 보석 허리띠"], ["포도 별 허리띠", "체리 보석 허리띠", "소다 하트 허리띠", "초코민트 허리띠", "민트 리본 허리띠", "망고 보석 허리띠"]],
	"glove": [["주방 장갑", "빵 장갑", "고무장갑", "양철 장갑", "땅콩 장갑", "쑥 점박이 장갑"], ["오븐 장갑", "민트 오븐장갑", "별점 장갑", "소다 별 장갑", "솜사탕 장갑", "당근 장갑"], ["은박 장갑", "포도 별 장갑", "딸기 하트 장갑", "초코딸기 장갑", "민트 별 장갑", "별포도 장갑"]],
	"boot": [["밀가루 장화", "호밀 장화", "양은 장화", "호두 장화", "양철 장화", "깻잎 장화"], ["민트 장화", "귤 장화", "딸기우유 장화", "소다 장화", "레몬 점박이 장화", "키위 장화"], ["딸기초코 장화", "포도 장화", "소다 하트 장화", "딸기 별 장화", "초코민트 장화", "번개 크림 장화"]],
	"ring": [["캐러멜 반지", "올리브 반지", "설탕 반지", "양철 반지", "땅콩 반지", "비스킷 하트 반지"], ["블루베리 반지", "민트 살구 반지", "노란 별 반지", "당근 반지", "솜사탕 반지", "앵두 반지"], ["하트 사탕 반지", "보라 하트 반지", "소다 보석 반지", "멜론 보석 반지", "딸기 별 반지", "흑당 모래시계 반지"]],
	"neck": [["쿠키 목걸이", "체리 목걸이", "우유 하트 목걸이", "치즈 주사위 목걸이", "계피 목걸이", "올리브 목걸이"], ["젤리 목걸이", "민트 방울 목걸이", "귤 소용돌이 목걸이", "소다 별 목걸이", "복숭아 하트 목걸이", "수박 목걸이"], ["별사탕 목걸이", "포도 하트 목걸이", "레몬 눈꽃 목걸이", "딸기 눈꽃 목걸이", "초코민트 목걸이", "레몬 주사위 목걸이"]],
}
const PRE := {"atk": "매콤한", "hp": "든든한", "armor": "바삭한", "heal": "촉촉한", "crit": "새콤한", "critd": "톡 쏘는", "aspd": "재빠른", "mspd": "폭신한", "skill": "달콤한", "cdr": "상쾌한", "gold": "반짝이는", "luck": "행운의"}

# 고유 아이템. src: any 어디서나, boss1~3 보스 전용, shop 상점 전용, deep 고난도 전용
const UNIQ := {
	"stormboots": {"n": "따끔따끔 장화", "slot": "boot", "r": 4, "src": "any", "fx": "dashbolt", "d": "대시를 시작한 자리에 번개가 떨어진다. 공격력 +6%", "s": {"atkp": 6}},
	"tribow": {"n": "세 갈래 프레첼", "slot": "weapon", "k": "bow", "r": 4, "src": "any", "fx": "critarrow", "d": "치명타가 나면 화살 3발이 더 날아간다. 공격력 +17%", "s": {"atkp": 17}},
	"bloodhelm": {"n": "매운 고추 모자", "slot": "helm", "r": 4, "src": "any", "fx": "rage", "d": "생명력이 낮을수록 공격 속도가 최대 60% 오른다. 공격력 +7%", "s": {"atkp": 7}},
	"mirror": {"n": "설탕유리 갑옷", "slot": "armor", "r": 4, "src": "any", "fx": "thorns", "d": "맞으면 충격파가 터져 주변 적을 밀어낸다. 최대 생명력 +35%", "s": {"hpp": 35}},
	"emberhand": {"n": "크렘브륄레 장갑", "slot": "glove", "r": 4, "src": "any", "fx": "burn", "d": "공격이 적을 불태운다. 공격력 +10%", "s": {"atkp": 10}},
	"windblade": {"n": "솜사탕 바람검", "slot": "weapon", "k": "sword", "r": 4, "src": "any", "fx": "wave", "d": "마지막 타격이 크림 물결을 날린다. 공격력 +10%", "s": {"atkp": 10}},
	"hunterneck": {"n": "왕사탕 메달", "slot": "neck", "r": 5, "src": "any", "fx": "giant", "d": "정예와 보스에게 주는 피해 35% 증가. 공격력 +17%", "s": {"atkp": 17}},
	"earthrend": {"n": "거인의 밀대", "slot": "weapon", "k": "great", "r": 5, "src": "any", "fx": "quake", "d": "마지막 타격이 땅을 갈라 앞쪽을 연달아 폭발시킨다. 공격력 +15%", "s": {"atkp": 15}},
	"stormring": {"n": "별사탕 폭풍", "slot": "ring", "r": 6, "src": "any", "fx": "chain", "d": "5번째 타격마다 번개가 적 4명을 잇는다"},
	"deadring": {"n": "체리 쌍둥이 반지", "slot": "ring", "r": 4, "src": "boss1", "fx": "feast", "d": "처치하면 최대 생명력의 0.6%를 회복한다. 최대 생명력 +10%", "s": {"hpp": 10}},
	"reaper": {"n": "케이크 대왕의 포크", "slot": "weapon", "k": "great", "r": 5, "src": "boss1", "fx": "souls", "d": "처치하면 크림 유령이 솟아 가까운 적을 쫓는다. 공격력 +30%", "s": {"atkp": 30}},
	"gravemail": {"n": "생일 케이크 예복", "slot": "armor", "r": 6, "src": "boss1", "fx": "revive", "d": "한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다. 최대 생명력 +65%", "s": {"hpp": 65}},
	"glacier": {"n": "빙판 스케이트", "slot": "boot", "r": 4, "src": "boss2", "fx": "dash1", "d": "대시 횟수 +1. 최대 생명력 +15%", "s": {"hpp": 15}},
	"frostblade": {"n": "소다 얼음검", "slot": "weapon", "k": "sword", "r": 5, "src": "boss2", "fx": "frost", "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 최대 생명력 +35%", "s": {"hpp": 35}},
	"everfrost": {"n": "눈꽃 빙수 목걸이", "slot": "neck", "r": 6, "src": "boss2", "fx": "skillnova", "d": "스킬을 쓰면 얼음 폭발이 일어나 적을 얼린다. 공격력 +40%", "s": {"atkp": 40}},
	"abyssbow": {"n": "용의 눈 초코활", "slot": "weapon", "k": "bow", "r": 4, "src": "boss3", "fx": "homing", "d": "화살이 적을 쫓아 휜다. 공격력 +14%", "s": {"atkp": 14}},
	"lordhand": {"n": "용암 초코 장갑", "slot": "glove", "r": 5, "src": "boss3", "fx": "ult", "d": "궁극기가 60% 빨리 찬다. 공격력 +17%", "s": {"atkp": 17}},
	"abysscrown": {"n": "초코 드래곤 왕관", "slot": "helm", "r": 6, "src": "boss3", "fx": "critboom", "d": "치명타가 폭발해 주변 적까지 휩쓴다. 공격력 +16%", "s": {"atkp": 16}},
	"haggle": {"n": "단골손님 조끼", "slot": "armor", "r": 4, "src": "shop", "fx": "haggle", "d": "상점 가격 30% 할인"},
	"midas": {"n": "금화 초콜릿 반지", "slot": "ring", "r": 5, "src": "shop", "fx": "midas", "d": "이번 막에서 모은 골드가 많을수록 피해 증가, 최대 50%. 공격력 +23%", "s": {"atkp": 23}},
	"gambler": {"n": "초코 주사위 목걸이", "slot": "neck", "r": 6, "src": "shop", "fx": "gamble", "d": "모든 피해가 60%에서 220% 사이로 널뛴다. 공격력 +13%", "s": {"atkp": 13}},
	"shard": {"n": "모래시계 반지", "slot": "ring", "r": 4, "src": "deep", "fx": "timeslow", "d": "공격을 대시로 피하면 1.5초 동안 적이 느려진다. 최대 생명력 +24%", "s": {"hpp": 24}},
	"phoenix": {"n": "불닭 갑옷", "slot": "armor", "r": 5, "src": "deep", "fx": "aura", "d": "몸을 감싼 불길이 가까운 적을 계속 태운다"},
	"doom": {"n": "대왕 뿅망치", "slot": "weapon", "k": "great", "r": 6, "src": "deep", "fx": "reset", "d": "처치할 때마다 스킬 재사용 시간이 1초 준다. 공격력 +50%", "s": {"atkp": 50}},
	"berry_helm": {"n": "딸기 모자", "slot": "helm", "r": 4, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"berry_armor": {"n": "딸기 하트 조끼", "slot": "armor", "r": 4, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"berry_glove": {"n": "딸기 장갑", "slot": "glove", "r": 4, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"berry_boot": {"n": "딸기 장화", "slot": "boot", "r": 4, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"mint_helm": {"n": "민트 뿔모자", "slot": "helm", "r": 4, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"mint_armor": {"n": "민트 눈꽃 외투", "slot": "armor", "r": 4, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"mint_glove": {"n": "민트 장갑", "slot": "glove", "r": 4, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"mint_boot": {"n": "민트 날개 장화", "slot": "boot", "r": 4, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"choco_helm": {"n": "초코 뿔투구", "slot": "helm", "r": 4, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"choco_armor": {"n": "초코 용암 갑옷", "slot": "armor", "r": 4, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"choco_glove": {"n": "초코 발톱", "slot": "glove", "r": 4, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"choco_boot": {"n": "초코 발톱 장화", "slot": "boot", "r": 4, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"popglove": {"n": "팝콘 장갑", "slot": "glove", "r": 4, "src": "any", "fx": "popkill", "d": "처치한 적이 팝콘처럼 폭발해 주변을 휩쓴다. 공격력 +14%", "s": {"atkp": 14}},
	"jellyboots": {"n": "탱탱 젤리 장화", "slot": "boot", "r": 5, "src": "any", "fx": "dashatk", "d": "대시한 뒤 1.5초 동안 모든 피해 +60%"},
	"cocoaring": {"n": "따뜻한 코코아 반지", "slot": "ring", "r": 4, "src": "any", "fx": "stand", "d": "가만히 서 있으면 1초마다 생명력 3% 회복. 최대 생명력 +22%", "s": {"hpp": 22}},
	"wafflehammer": {"n": "와플 망치", "slot": "weapon", "k": "great", "r": 4, "src": "any", "fx": "first", "d": "생명력이 가득한 적에게 주는 피해 +80%. 공격력 +14%", "s": {"atkp": 14}},
	"cottonneck": {"n": "구름 목걸이", "slot": "neck", "r": 4, "src": "any", "fx": "roomult", "d": "방에 들어설 때마다 궁극기가 35% 찬다. 공격력 +19%", "s": {"atkp": 19}},
	"mintsaber": {"n": "민트초코 쌍날검", "slot": "weapon", "k": "sword", "r": 5, "src": "any", "fx": "double", "d": "공격이 25% 확률로 한 번 더 때린다. 공격력 +23%", "s": {"atkp": 23}},
	"jellobow": {"n": "꼬마 젤리 활", "slot": "weapon", "k": "bow", "r": 5, "src": "any", "fx": "pet", "d": "활에 사는 젤리가 0.9초마다 가까운 적에게 사탕을 쏜다. 공격력 +25%", "s": {"atkp": 25}},
	"popcornhat": {"n": "팝콘 통 모자", "slot": "helm", "r": 5, "src": "any", "fx": "combo", "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%"},
	"candyvest": {"n": "사탕 껍질 외투", "slot": "armor", "r": 5, "src": "any", "fx": "fury", "d": "맞으면 4초 동안 모든 피해 +50%. 공격력 +26%", "s": {"atkp": 26}},
	"prismring": {"n": "무지개 사탕 반지", "slot": "ring", "r": 5, "src": "any", "fx": "candy", "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 공격력 +18%", "s": {"atkp": 18}},
	"sodaboot": {"n": "소다 제트 장화", "slot": "boot", "r": 5, "src": "any", "fx": "mines", "d": "대시한 자리에 톡톡 폭탄을 두고 간다. 공격력 +15%", "s": {"atkp": 15}},
	"sugarcrown": {"n": "설탕 왕관", "slot": "helm", "r": 6, "src": "any", "fx": "execute", "d": "생명력 25% 아래의 일반 적을 바로 처치한다. 공격력 +35%", "s": {"atkp": 35}},
	"meltarmor": {"n": "퐁뒤 갑옷", "slot": "armor", "r": 6, "src": "any", "fx": "slowfield", "s": {"guard": 26}, "d": "가까운 적이 늘 느려진다. 받는 피해 -26%"},
	"giantglove": {"n": "거대 찹쌀 장갑", "slot": "glove", "r": 6, "src": "any", "fx": "skillreset", "d": "스킬을 쓰면 30% 확률로 바로 다시 쓸 수 있다. 공격력 +55%", "s": {"atkp": 55}},
	"cakehelm": {"n": "생일 케이크 모자", "slot": "helm", "r": 5, "src": "boss1", "fx": "grazeheal", "d": "아슬아슬하게 피하면 생명력 5% 회복. 최대 생명력 +65%", "s": {"hpp": 65}},
	"icebow": {"n": "빙수 여왕의 고드름 활", "slot": "weapon", "k": "bow", "r": 6, "src": "boss2", "fx": ["frost", "critarrow"], "d": "공격이 적을 얼리고, 치명타가 나면 화살 3발이 더 날아간다. 공격력 +30%", "s": {"atkp": 30}},
	"lavasword": {"n": "흐르는 용암검", "slot": "weapon", "k": "sword", "r": 6, "src": "boss3", "fx": ["burn", "wave"], "d": "공격이 적을 불태우고, 마지막 타격이 크림 물결을 날린다. 공격력 +30%", "s": {"atkp": 30}},
	"coupon": {"n": "할인 쿠폰 목걸이", "slot": "neck", "r": 4, "src": "shop", "fx": "goldkill", "d": "처치하면 15% 확률로 골드가 쏟아진다. 공격력 +5%", "s": {"atkp": 5}},
	"vipboot": {"n": "단골손님 구두", "slot": "boot", "r": 5, "src": "shop", "fx": "goldkill", "s": {"luck": 40}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 행운 +40%"},
	"voidneck": {"n": "블랙홀 목걸이", "slot": "neck", "r": 6, "src": "deep", "fx": "hole", "d": "마지막 타격이 블랙홀을 열어 적을 빨아들인다"},
	"clonehelm": {"n": "거울 사탕 모자", "slot": "helm", "r": 6, "src": "deep", "fx": "clone", "d": "대시할 때마다 분신이 남아 5초 동안 함께 싸운다"},
	"nightbow": {"n": "밤하늘 활", "slot": "weapon", "k": "bow", "r": 6, "src": "deep", "fx": "meteor", "d": "1초마다 별똥별이 적에게 떨어져 크게 폭발한다. 공격력 +16%", "s": {"atkp": 16}},
	"honey_helm": {"n": "꿀벌 더듬이 모자", "slot": "helm", "r": 4, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"honey_armor": {"n": "꿀벌 조끼", "slot": "armor", "r": 4, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"honey_glove": {"n": "꿀벌 장갑", "slot": "glove", "r": 4, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"honey_boot": {"n": "꿀벌 장화", "slot": "boot", "r": 4, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"star_helm": {"n": "별빛 고깔", "slot": "helm", "r": 4, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"star_armor": {"n": "별빛 로브", "slot": "armor", "r": 4, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"star_glove": {"n": "별빛 장갑", "slot": "glove", "r": 4, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"star_boot": {"n": "별빛 장화", "slot": "boot", "r": 4, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"popwand": {"n": "팝콘 요술봉", "slot": "weapon", "k": "wand", "r": 4, "src": "any", "fx": "popkill", "d": "처치한 적이 팝콘처럼 폭발해 주변을 휩쓴다. 공격력 +14%", "s": {"atkp": 14}},
	"icewand": {"n": "눈꽃 요술봉", "slot": "weapon", "k": "wand", "r": 5, "src": "boss2", "fx": "frost", "s": {"skill": 40}, "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 스킬 피해 +40%"},
	"galaxywand": {"n": "은하수 요술봉", "slot": "weapon", "k": "wand", "r": 6, "src": "deep", "fx": ["chain"], "s": {"skill": 3}, "d": "5번째 타격마다 번개가 적 4명을 잇는다. 스킬 피해 +3%"},
	"chopdual": {"n": "쌍둥이 젓가락", "slot": "weapon", "k": "dual", "r": 4, "src": "any", "fx": "double", "d": "공격이 25% 확률로 한 번 더 때린다. 공격력 +7%", "s": {"atkp": 7}},
	"candledual": {"n": "생일 촛불 단검", "slot": "weapon", "k": "dual", "r": 5, "src": "boss1", "fx": "burn", "s": {"aspd": 15}, "d": "공격이 적을 불태운다. 공격 속도 +15%"},
	"fangdual": {"n": "초코 드래곤 송곳니", "slot": "weapon", "k": "dual", "r": 6, "src": "boss3", "fx": ["critboom", "feast"], "d": "치명타가 폭발해 주변 적까지 휩쓸고, 처치하면 생명력 0.6% 회복"},
	"starboots": {"n": "별똥 장화", "slot": "boot", "r": 4, "src": "boss4", "fx": "mines", "s": {"mspd": 2}, "d": "대시한 자리에 별사탕 폭탄을 두고 간다. 이동 속도 +2%"},
	"moonhammer": {"n": "달토끼 절굿공이", "slot": "weapon", "k": "great", "r": 5, "src": "boss4", "fx": ["quake", "first"], "d": "마지막 타격이 땅을 갈라 폭발시키고, 생명력이 가득한 적에게 피해 +80%"},
	"whalewand": {"n": "별고래 요술봉", "slot": "weapon", "k": "wand", "r": 6, "src": "boss4", "fx": ["homing", "critarrow", "roomult"], "d": "마법이 적을 쫓아 휘고, 치명타가 나면 3발이 더 날아간다. 방에 들어설 때마다 궁극기가 35% 찬다. 공격력 +35%", "s": {"atkp": 35}},
	"cloud_helm": {"n": "구름 베레모", "slot": "helm", "r": 4, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"cloud_armor": {"n": "구름 외투", "slot": "armor", "r": 4, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"cloud_glove": {"n": "구름 장갑", "slot": "glove", "r": 4, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"cloud_boot": {"n": "구름 장화", "slot": "boot", "r": 4, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"nighthat": {"n": "밤의 파티셰 모자", "slot": "helm", "r": 6, "src": "night", "fx": ["timeslow", "combo"], "s": {"all": 6}, "d": "공격을 대시로 피하면 적이 느려지고, 처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 모든 피해 +6%"},
	"nightring": {"n": "그믐달 반지", "slot": "ring", "r": 6, "src": "night", "fx": ["raincloud", "reset"], "s": {"cdr": 8, "atkp": 10}, "d": "먹구름이 적을 따라다니며 번개를 내리친다. 처치할 때마다 스킬 재사용 시간이 1초 준다. 재사용 시간 -8%. 공격력 +10%"},
	"nightdual": {"n": "초승달 케이크칼", "slot": "weapon", "k": "dual", "r": 6, "src": "night", "fx": ["souls", "double"], "s": {"crit": 17, "atkp": 12}, "d": "처치하면 크림 유령이 솟고, 공격이 25% 확률로 한 번 더 때린다. 치명타 확률 +17%. 공격력 +12%"},
	"o_wand": {"n": "태초의 오로라 요술봉", "slot": "weapon", "k": "wand", "r": 9, "src": "origin", "fx": ["skillnova", "candy", "meteor"], "s": {"all": 25}, "d": "스킬마다 얼음이 폭발하고, 쫓아가는 사탕과 별똥별이 쏟아진다. 모든 피해 +25%"},
	"o_dual": {"n": "태초의 쌍무지개", "slot": "weapon", "k": "dual", "r": 9, "src": "origin", "fx": ["double", "clone", "chain"], "s": {"all": 10}, "d": "공격이 25% 확률로 한 번 더 때리고, 대시하면 분신이 남고, 번개가 적을 잇는다. 모든 피해 +10%"},
	"o_sword": {"n": "태초의 별빛 검", "slot": "weapon", "k": "sword", "r": 9, "src": "origin", "fx": ["wave", "chain", "double"], "s": {"all": 25}, "d": "크림 물결과 번개를 뿌리고, 공격이 25% 확률로 한 번 더 때린다. 모든 피해 +25%"},
	"o_great": {"n": "태초의 은하 밀대", "slot": "weapon", "k": "great", "r": 9, "src": "origin", "fx": ["quake", "hole"], "s": {"all": 25}, "d": "마지막 타격이 땅을 폭발시키고 블랙홀을 연다. 모든 피해 +25%"},
	"o_bow": {"n": "태초의 무지개 활", "slot": "weapon", "k": "bow", "r": 9, "src": "origin", "fx": ["homing", "candy", "critarrow"], "s": {"all": 45, "atkp": 25}, "d": "화살이 적을 쫓고, 사탕 4발과 화살 3발이 더 날아간다. 모든 피해 +45%. 공격력 +25%"},
	"o_helm": {"n": "태초의 왕관", "slot": "helm", "r": 9, "src": "origin", "fx": ["critboom", "execute"], "s": {"crit": 24}, "d": "치명타가 폭발하고, 생명력 25% 아래의 일반 적을 바로 처치한다. 치명타 확률 +24%"},
	"o_armor": {"n": "태초의 은하 갑옷", "slot": "armor", "r": 9, "src": "origin", "fx": ["barrier", "revive"], "s": {"guard": 35}, "d": "9초마다 피해를 막아 주고, 한 판에 1번 다시 일어선다. 받는 피해 -35%"},
	"o_glove": {"n": "태초의 손길", "slot": "glove", "r": 9, "src": "origin", "fx": ["burn", "frost", "skillreset"], "s": {"skill": 85, "hpp": 70}, "d": "공격이 불태우고 얼리며, 스킬을 30% 확률로 바로 다시 쓴다. 스킬 피해 +85%. 최대 생명력 +70%"},
	"o_boot": {"n": "태초의 발자국", "slot": "boot", "r": 9, "src": "origin", "fx": ["dash1", "clone", "dashbolt"], "s": {"mspd": 10}, "d": "대시 횟수 +1, 대시할 때마다 분신과 번개가 남는다. 이동 속도 +10%"},
	"o_ring": {"n": "태초의 고리", "slot": "ring", "r": 9, "src": "origin", "fx": ["orbit", "meteor"], "s": {"atkp": 40}, "d": "도넛 3개가 주위를 돌고 별똥별이 쏟아진다. 공격력 +40%"},
	"o_neck": {"n": "태초의 심장", "slot": "neck", "r": 9, "src": "origin", "fx": ["infinity", "souls"], "s": {"hpp": 40, "atkp": 45}, "d": "스킬 재사용 시간이 절반이 되고, 처치하면 크림 유령이 솟는다. 생명력 +40%. 공격력 +45%"},
	"a_sword": {"n": "잊힌 설탕 왕의 검", "slot": "weapon", "k": "sword", "r": 7, "src": "ancient", "fx": ["wave", "crusher"], "s": {"all": 30, "atkp": 19}, "d": "마지막 타격이 크림 물결을 날린다. 8초마다 다음 기본 공격이 4배로 꽂힌다. 모든 피해 +30%. 공격력 +19%"},
	"a_great": {"n": "잊힌 거인의 소금 망치", "slot": "weapon", "k": "great", "r": 7, "src": "ancient", "fx": ["quake", "pulse"], "s": {"all": 7}, "d": "마지막 타격이 땅을 갈라 폭발시킨다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 모든 피해 +7%"},
	"a_bow": {"n": "잊힌 태양의 활", "slot": "weapon", "k": "bow", "r": 7, "src": "ancient", "fx": ["homing", "meteor"], "s": {"all": 18}, "d": "쏜 것이 적을 쫓아 휜다. 1초마다 별똥별이 떨어진다. 모든 피해 +18%"},
	"a_wand": {"n": "잊힌 현자의 별지팡이", "slot": "weapon", "k": "wand", "r": 7, "src": "ancient", "fx": ["skillnova", "chain"], "s": {"all": 7}, "d": "스킬을 쓰면 얼음 폭발이 일어난다. 5번째 타격마다 번개가 적 4명을 잇는다. 모든 피해 +7%"},
	"a_dual": {"n": "잊힌 그림자 포크", "slot": "weapon", "k": "dual", "r": 7, "src": "ancient", "fx": ["clone", "candy"], "s": {"all": 7}, "d": "대시할 때마다 분신이 남아 함께 싸운다. 공격 3번마다 사탕 4발이 적을 쫓아간다. 모든 피해 +7%"},
	"a_helm": {"n": "잊힌 초콜릿 가면", "slot": "helm", "r": 7, "src": "ancient", "fx": ["combo", "execute"], "s": {"crit": 10}, "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 생명력 25% 아래의 일반 적을 바로 처치한다. 치명타 확률 +10%"},
	"a_armor": {"n": "잊힌 황금 누가 갑옷", "slot": "armor", "r": 7, "src": "ancient", "fx": ["plate", "barrier"], "s": {"hpp": 45, "atkp": 20}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 9초마다 피해를 1번 막아 준다. 최대 생명력 +45%. 공격력 +20%"},
	"a_glove": {"n": "잊힌 반죽의 손", "slot": "glove", "r": 7, "src": "ancient", "fx": ["trophy", "burn"], "s": {"skill": 50}, "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 공격이 적을 불태운다. 스킬 피해 +50%"},
	"a_boot": {"n": "잊힌 바람 과자 장화", "slot": "boot", "r": 7, "src": "ancient", "fx": ["erase", "dash1"], "s": {"mspd": 14, "hpp": 90}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 대시 횟수 +1. 이동 속도 +14%. 최대 생명력 +90%"},
	"a_ring": {"n": "잊힌 약속의 반지", "slot": "ring", "r": 7, "src": "ancient", "fx": ["orbit", "encore"], "s": {"atkp": 25}, "d": "도넛 3개가 주위를 돈다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 공격력 +25%"},
	"a_neck": {"n": "잊힌 시간 사탕", "slot": "neck", "r": 7, "src": "ancient", "fx": ["timeslow", "grit"], "s": {"cdr": 26}, "d": "공격을 대시로 피하면 적이 느려진다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 재사용 시간 -26%"},
	"t_sword": {"n": "태초의 새벽 검", "slot": "weapon", "k": "sword", "r": 9, "src": "origin", "fx": ["crusher", "starfall"], "s": {"all": 35}, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 0.5초마다 별똥별이 쏟아진다. 모든 피해 +35%"},
	"t_bow": {"n": "태초의 해와 달 활", "slot": "weapon", "k": "bow", "r": 9, "src": "origin", "fx": ["homing", "starfall", "double"], "s": {"all": 30}, "d": "쏜 것이 적을 쫓아 휜다. 0.5초마다 별똥별이 쏟아진다. 공격이 25% 확률로 한 번 더 때린다. 모든 피해 +30%"},
	"t_great": {"n": "태초의 천지 국자", "slot": "weapon", "k": "great", "r": 9, "src": "origin", "fx": ["pulse", "starfall"], "s": {"all": 10}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 0.5초마다 별똥별이 쏟아진다. 모든 피해 +10%"},
	"t_helm": {"n": "태초의 별무리 투구", "slot": "helm", "r": 9, "src": "origin", "fx": ["hoard", "combo", "encore"], "s": {"crit": 26}, "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%. 처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 궁극기를 쓰면 게이지 35%를 돌려받는다. 치명타 확률 +26%"},
	"t_armor": {"n": "태초의 밤하늘 예복", "slot": "armor", "r": 9, "src": "origin", "fx": ["plate", "grit", "aura"], "s": {"guard": 15}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 몸을 감싼 불길이 가까운 적을 태운다. 받는 피해 -15%"},
	"t_boot": {"n": "태초의 무지개 날개", "slot": "boot", "r": 9, "src": "origin", "fx": ["erase", "dashatk", "mines"], "s": {"mspd": 20, "atkp": 29}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 대시한 뒤 1.5초 동안 모든 피해 +60%. 대시한 자리에 폭탄을 두고 간다. 이동 속도 +20%. 공격력 +29%"},
	"t_ring": {"n": "태초의 세 소원 반지", "slot": "ring", "r": 9, "src": "origin", "fx": ["trophy", "chain", "reset"], "s": {"atkp": 16}, "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 5번째 타격마다 번개가 적 4명을 잇는다. 처치할 때마다 스킬 재사용 시간이 1초 준다. 공격력 +16%"},
	"t_neck": {"n": "태초의 눈물", "slot": "neck", "r": 9, "src": "origin", "fx": ["ultnova", "encore", "roomult"], "s": {"hpp": 70, "atkp": 55}, "d": "궁극기를 쓰면 생명력 20% 회복, 둘레의 적이 2초 기절한다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 방에 들어설 때마다 궁극기가 35% 찬다. 최대 생명력 +70%. 공격력 +55%"},
	"sumobelt": {"n": "천하장사 시럽 샅바", "slot": "armor", "r": 5, "src": "b_pancake", "fx": ["plate"], "s": {"guard": 17}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 받는 피해 -17%"},
	"pantop": {"n": "팬케이크 뒤집개", "slot": "weapon", "k": "great", "r": 6, "src": "b_pancake", "fx": ["quake", "aftershock"], "s": {"skill": 20, "atkp": 8}, "d": "마지막 타격이 땅을 갈라 폭발시킨다. 스킬을 쓰면 잠시 뒤 발밑이 터져 둘레를 밀어낸다. 스킬 피해 +20%. 공격력 +8%"},
	"stinger": {"n": "여왕벌 독침", "slot": "weapon", "k": "dual", "r": 5, "src": "b_queenbee", "fx": ["pet", "double"], "d": "0.9초마다 가까운 적에게 사탕을 쏜다. 공격이 25% 확률로 한 번 더 때린다"},
	"royaljelly": {"n": "로열 젤리 왕관", "slot": "helm", "r": 6, "src": "b_queenbee", "fx": ["candy", "feast"], "s": {"hpp": 15}, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 처치하면 생명력 0.6% 회복. 최대 생명력 +15%"},
	"toastglove": {"n": "토스터 장갑", "slot": "glove", "r": 4, "src": "b_toast", "fx": ["burn"], "s": {"atkp": 10}, "d": "공격이 적을 불태운다. 공격력 +10%"},
	"breadbow": {"n": "식빵 석궁", "slot": "weapon", "k": "bow", "r": 6, "src": "b_toast", "fx": ["critarrow", "pulse"], "d": "치명타가 나면 3발이 더 날아간다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다"},
	"rexboot": {"n": "티라노 발도장", "slot": "boot", "r": 5, "src": "b_rex", "fx": ["dashatk"], "s": {"mspd": 5}, "d": "대시한 뒤 1.5초 동안 모든 피해 +60%. 이동 속도 +5%"},
	"rexfang": {"n": "딸기 송곳니 검", "slot": "weapon", "k": "sword", "r": 6, "src": "b_rex", "fx": ["crusher", "burn"], "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 공격이 적을 불태운다. 공격력 +35%", "s": {"atkp": 35}},
	"carrotwand": {"n": "당근 코 요술봉", "slot": "weapon", "k": "wand", "r": 5, "src": "b_snowman", "fx": ["frost", "double"], "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 공격이 25% 확률로 한 번 더 때린다"},
	"scarfneck": {"n": "삼형제 목도리", "slot": "neck", "r": 6, "src": "b_snowman", "fx": ["clone"], "s": {"hpp": 8}, "d": "대시할 때마다 분신이 남아 함께 싸운다. 최대 생명력 +8%"},
	"admiral": {"n": "제독의 모자", "slot": "helm", "r": 5, "src": "b_penguin", "fx": ["combo"], "s": {"gold": 12}, "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 골드 획득 +12%"},
	"anchor": {"n": "꽁꽁 닻", "slot": "weapon", "k": "great", "r": 6, "src": "b_penguin", "fx": ["frost", "quake"], "s": {"atkp": 8}, "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 마지막 타격이 땅을 갈라 폭발시킨다. 공격력 +8%"},
	"yetiglove": {"n": "예티 털장갑", "slot": "glove", "r": 5, "src": "b_yeti", "fx": ["trophy"], "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%"},
	"yetiarmor": {"n": "예티 털옷", "slot": "armor", "r": 6, "src": "b_yeti", "fx": ["slowfield", "plate"], "s": {"hpp": 35, "atkp": 11}, "d": "가까운 적이 늘 느려진다. 적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 최대 생명력 +35%. 공격력 +11%"},
	"harpring": {"n": "하프 줄 반지", "slot": "ring", "r": 5, "src": "b_harp", "fx": ["skybolt"], "s": {"skill": 35}, "d": "스킬을 쓰면 번개 세 줄기가 적에게 떨어진다. 스킬 피해 +35%"},
	"prismbow": {"n": "프리즘 하프 활", "slot": "weapon", "k": "bow", "r": 6, "src": "b_harp", "fx": ["homing", "candy"], "s": {"crit": 14}, "d": "쏜 것이 적을 쫓아 휜다. 공격 3번마다 사탕 4발이 적을 쫓아간다. 치명타 확률 +14%"},
	"rocketfist": {"n": "로켓 주먹", "slot": "glove", "r": 5, "src": "b_golem", "fx": ["crusher"], "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 공격력 +30%", "s": {"atkp": 30}},
	"golemcore": {"n": "골렘의 심장", "slot": "neck", "r": 6, "src": "b_golem", "fx": ["grit"], "s": {"guard": 15, "hpp": 20}, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 받는 피해 -15%, 최대 생명력 +20%"},
	"pepperring": {"n": "매운맛 반지", "slot": "ring", "r": 5, "src": "b_pepper", "fx": ["burn"], "s": {"crit": 17}, "d": "공격이 적을 불태운다. 치명타 확률 +17%"},
	"trident": {"n": "마왕의 삼지창 봉", "slot": "weapon", "k": "wand", "r": 6, "src": "b_pepper", "fx": ["aura", "burn"], "s": {"atkp": 8}, "d": "몸을 감싼 불길이 가까운 적을 태운다. 공격이 적을 불태운다. 공격력 +8%"},
	"whistle": {"n": "기적 소리 호루라기", "slot": "neck", "r": 4, "src": "b_train", "fx": ["enter"], "d": "싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%. 공격력 +5%", "s": {"atkp": 5}},
	"steamboot": {"n": "증기 장화", "slot": "boot", "r": 6, "src": "b_train", "fx": ["dash1", "mines"], "s": {"mspd": 10}, "d": "대시 횟수 +1. 대시한 자리에 폭탄을 두고 간다. 이동 속도 +10%"},
	"inkhook": {"n": "먹물 갈고리", "slot": "weapon", "k": "dual", "r": 5, "src": "b_kraken", "fx": ["souls"], "s": {"aspd": 17, "atkp": 8}, "d": "처치하면 크림 유령이 적을 쫓는다. 공격 속도 +17%. 공격력 +8%"},
	"suckerring": {"n": "빨판 반지", "slot": "ring", "r": 6, "src": "b_kraken", "fx": ["hole"], "d": "마지막 타격이 블랙홀을 열어 적을 빨아들인다"},
	"featherboot": {"n": "천둥 깃털 신", "slot": "boot", "r": 5, "src": "b_eclair", "fx": ["dashbolt"], "s": {"mspd": 14}, "d": "대시한 자리에 번개가 떨어진다. 이동 속도 +14%"},
	"boltsword": {"n": "번개 에클레어 검", "slot": "weapon", "k": "sword", "r": 6, "src": "b_eclair", "fx": ["skybolt", "wave"], "s": {"atkp": 14, "all": 8}, "d": "스킬을 쓰면 번개 세 줄기가 적에게 떨어진다. 마지막 타격이 크림 물결을 날린다. 공격력 +14%. 모든 피해 +8%"},
	"jester": {"n": "광대 모자", "slot": "helm", "r": 5, "src": "b_clown", "fx": ["gamble"], "s": {"luck": 5}, "d": "모든 피해가 60%에서 220% 사이로 널뛴다. 행운 +5%"},
	"balloonsuit": {"n": "풍선 멜빵옷", "slot": "armor", "r": 6, "src": "b_clown", "fx": ["popkill", "revive"], "d": "처치한 적이 폭발한다. 한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다. 최대 생명력 +35%", "s": {"hpp": 35}},
	"sodalamp": {"n": "소다 램프 봉", "slot": "weapon", "k": "wand", "r": 5, "src": "b_genie", "fx": ["candy"], "s": {"cdr": 10}, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 재사용 시간 -10%"},
	"wishring": {"n": "세 가지 소원 반지", "slot": "ring", "r": 6, "src": "b_genie", "fx": ["hoard"], "s": {"luck": 85}, "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%. 행운 +85%"},
	"balletshoe": {"n": "발레 슈즈", "slot": "boot", "r": 5, "src": "b_ballet", "fx": ["erase"], "s": {"cdr": 17, "hpp": 15}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 재사용 시간 -17%. 최대 생명력 +15%"},
	"gearneck": {"n": "태엽 심장", "slot": "neck", "r": 6, "src": "b_ballet", "fx": ["reset", "encore"], "d": "처치할 때마다 스킬 재사용 시간이 1초 준다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 공격력 +35%", "s": {"atkp": 35}},
	"lemonsword": {"n": "레몬 톡톡 검", "slot": "weapon", "k": "sword", "r": 6, "src": "any", "fx": ["pulse"], "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다"},
	"marshbow": {"n": "마시멜로 활", "slot": "weapon", "k": "bow", "r": 4, "src": "any", "fx": ["first"], "d": "생명력이 가득한 적에게 피해 +80%. 공격력 +14%", "s": {"atkp": 14}},
	"cookievest": {"n": "쿠키 방패 조끼", "slot": "armor", "r": 4, "src": "any", "fx": ["barrier"], "d": "9초마다 피해를 1번 막아 준다"},
	"bellneck": {"n": "딸랑 방울 목걸이", "slot": "neck", "r": 4, "src": "any", "fx": ["enter"], "d": "싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%. 공격력 +5%", "s": {"atkp": 5}},
	"dewring": {"n": "민트 이슬 반지", "slot": "ring", "r": 4, "src": "any", "fx": ["grazeheal"], "d": "아슬아슬하게 피하면 생명력 5% 회복. 최대 생명력 +35%", "s": {"hpp": 35}},
	"cherryhelm": {"n": "체리 폭탄 모자", "slot": "helm", "r": 4, "src": "any", "fx": ["popkill"], "d": "처치한 적이 폭발한다. 공격력 +14%", "s": {"atkp": 14}},
	"forkdual": {"n": "은 포크 한 쌍", "slot": "weapon", "k": "dual", "r": 4, "src": "any", "fx": ["wave"], "d": "마지막 타격이 크림 물결을 날린다. 공격력 +10%", "s": {"atkp": 10}},
	"crushglove": {"n": "호두까기 장갑", "slot": "glove", "r": 5, "src": "any", "fx": ["crusher"], "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 공격력 +30%", "s": {"atkp": 30}},
	"soapboot": {"n": "비눗방울 장화", "slot": "boot", "r": 5, "src": "any", "fx": ["erase"], "d": "대시가 지나간 자리의 적 탄이 사라진다. 최대 생명력 +65%", "s": {"hpp": 65}},
	"lollidual": {"n": "막대사탕 쌍봉", "slot": "weapon", "k": "dual", "r": 5, "src": "any", "fx": ["candy"], "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 공격력 +18%", "s": {"atkp": 18}},
	"bellwand": {"n": "종소리 요술봉", "slot": "weapon", "k": "wand", "r": 6, "src": "any", "fx": ["pulse"], "s": {"skill": 8}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 스킬 피해 +8%"},
	"tigervest": {"n": "호떡 호랑이 조끼", "slot": "armor", "r": 5, "src": "any", "fx": ["trophy"], "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%"},
	"owlneck": {"n": "부엉이 안경 목걸이", "slot": "neck", "r": 5, "src": "any", "fx": ["critarrow"], "s": {"crit": 14, "atkp": 11}, "d": "치명타가 나면 3발이 더 날아간다. 치명타 확률 +14%. 공격력 +11%"},
	"echoring": {"n": "메아리 반지", "slot": "ring", "r": 6, "src": "any", "fx": ["encore", "skillnova"], "d": "궁극기를 쓰면 게이지 35%를 돌려받는다. 스킬을 쓰면 얼음 폭발이 일어난다. 공격력 +27%", "s": {"atkp": 27}},
	"sunneck": {"n": "해바라기씨 목걸이", "slot": "neck", "r": 6, "src": "any", "fx": ["grit", "stand"], "s": {"hpp": 35}, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 가만히 서 있으면 1초마다 생명력 3% 회복. 최대 생명력 +35%"},
	"ladle": {"n": "은하수 국자", "slot": "weapon", "k": "great", "r": 6, "src": "any", "fx": ["hole"], "d": "마지막 타격이 블랙홀을 열어 적을 빨아들인다"},
	"kingboot": {"n": "임금님 장화", "slot": "boot", "r": 6, "src": "any", "fx": ["dash1", "dashatk"], "d": "대시 횟수 +1. 대시한 뒤 1.5초 동안 모든 피해 +60%"},
	"bubblewand": {"n": "비눗방울 요술봉", "slot": "weapon", "k": "wand", "r": 6, "src": "any", "fx": ["double", "skillnova"], "s": {"skill": 30}, "d": "공격이 25% 확률로 한 번 더 때린다. 스킬을 쓰면 얼음 폭발이 일어난다. 스킬 피해 +30%"},
	"luckyhelm": {"n": "복주머니 모자", "slot": "helm", "r": 5, "src": "shop", "fx": ["goldkill"], "s": {"luck": 60}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 행운 +60%"},
	"mirrorring": {"n": "거울 호수 반지", "slot": "ring", "r": 6, "src": "deep", "fx": ["clone"], "s": {"crit": 3}, "d": "대시할 때마다 분신이 남아 함께 싸운다. 치명타 확률 +3%"},
	"titanglove": {"n": "거인왕의 장갑", "slot": "glove", "r": 6, "src": "deep", "fx": ["trophy", "giant"], "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 정예와 보스에게 주는 피해 +35%"},
	"crunch_helm": {"n": "바삭 기사 투구", "slot": "helm", "r": 4, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"crunch_armor": {"n": "바삭 기사 갑옷", "slot": "armor", "r": 4, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"crunch_glove": {"n": "바삭 기사 건틀릿", "slot": "glove", "r": 4, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"crunch_boot": {"n": "바삭 기사 각반", "slot": "boot", "r": 4, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"taro_helm": {"n": "타로 고깔모자", "slot": "helm", "r": 4, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"taro_armor": {"n": "타로 보랏빛 로브", "slot": "armor", "r": 4, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"taro_glove": {"n": "타로 장갑", "slot": "glove", "r": 4, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"taro_boot": {"n": "타로 장화", "slot": "boot", "r": 4, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"unicorn_helm": {"n": "유니콘 뿔 머리띠", "slot": "helm", "r": 4, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	"unicorn_armor": {"n": "무지개 갈기 외투", "slot": "armor", "r": 4, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	"unicorn_glove": {"n": "유니콘 장갑", "slot": "glove", "r": 4, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	"unicorn_boot": {"n": "유니콘 말굽 장화", "slot": "boot", "r": 4, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	# 고대: 능력치가 고르게 붙는 이름난 장비
	"bobasword": {"n": "버블티 보바검", "slot": "weapon", "k": "sword", "r": 3, "src": "any", "s": {"crit": 5, "aspd": 6}, "d": "치명타 확률 +5%, 공격 속도 +6%"},
	"churrosword": {"n": "츄러스 대못검", "slot": "weapon", "k": "sword", "r": 3, "src": "any", "s": {"all": 12}, "d": "모든 피해 +12%"},
	"aloesword": {"n": "알로에 가시검", "slot": "weapon", "k": "sword", "r": 3, "src": "any", "fx": "thorns", "s": {"guard": 5}, "d": "맞으면 충격파가 터진다. 받는 피해 -5%"},
	"macaronhammer": {"n": "마카롱 망치", "slot": "weapon", "k": "great", "r": 3, "src": "any", "s": {"critd": 21, "crit": 4}, "d": "치명타 피해 +21%, 치명타 확률 +4%"},
	"melonbat": {"n": "수박 방망이", "slot": "weapon", "k": "great", "r": 3, "src": "any", "s": {"atkp": 14}, "d": "공격력 +14%"},
	"donutmace": {"n": "도넛 철퇴", "slot": "weapon", "k": "great", "r": 3, "src": "any", "s": {"aspd": 10}, "d": "공격 속도 +10%"},
	"churrobow": {"n": "츄러스 활", "slot": "weapon", "k": "bow", "r": 3, "src": "any", "s": {"all": 9, "mspd": 4}, "d": "모든 피해 +9%, 이동 속도 +4%"},
	"grapebow": {"n": "포도송이 활", "slot": "weapon", "k": "bow", "r": 3, "src": "any", "s": {"crit": 12}, "d": "치명타 확률 +12%"},
	"canebow": {"n": "지팡이 사탕 활", "slot": "weapon", "k": "bow", "r": 3, "src": "any", "s": {"skill": 29}, "d": "스킬 피해 +29%"},
	"dangowand": {"n": "삼색 경단 요술봉", "slot": "weapon", "k": "wand", "r": 3, "src": "any", "s": {"skill": 29}, "d": "스킬 피해 +29%"},
	"sundaewand": {"n": "선데이 요술봉", "slot": "weapon", "k": "wand", "r": 3, "src": "any", "s": {"cdr": 6, "all": 3}, "d": "재사용 시간 -6%, 모든 피해 +3%"},
	"pinwheelwand": {"n": "바람개비 요술봉", "slot": "weapon", "k": "wand", "r": 3, "src": "any", "s": {"aspd": 10}, "d": "공격 속도 +10%"},
	"icebardual": {"n": "아이스바 한 쌍", "slot": "weapon", "k": "dual", "r": 3, "src": "any", "s": {"aspd": 7, "mspd": 4}, "d": "공격 속도 +7%, 이동 속도 +4%"},
	"carrotdual": {"n": "당근 쌍단검", "slot": "weapon", "k": "dual", "r": 3, "src": "any", "s": {"crit": 12}, "d": "치명타 확률 +12%"},
	"spoondual": {"n": "은수저 한 쌍", "slot": "weapon", "k": "dual", "r": 3, "src": "any", "s": {"all": 12}, "d": "모든 피해 +12%"},
	"pumpkinhelm": {"n": "호박 모자", "slot": "helm", "r": 3, "src": "any", "s": {"hpp": 20, "atkp": 3}, "d": "최대 생명력 +20%, 공격력 +3%"},
	"flowerhelm": {"n": "꽃차 화관", "slot": "helm", "r": 3, "src": "any", "fx": "stand", "d": "가만히 서 있으면 1초마다 생명력 3% 회복"},
	"catear": {"n": "고양이 귀 머리띠", "slot": "helm", "r": 3, "src": "any", "s": {"crit": 7, "mspd": 4}, "d": "치명타 확률 +7%, 이동 속도 +4%"},
	"eggshell": {"n": "달걀껍질 모자", "slot": "helm", "r": 3, "src": "any", "s": {"guard": 10}, "d": "받는 피해 -10%"},
	"sweater": {"n": "눈사람 스웨터", "slot": "armor", "r": 3, "src": "any", "s": {"hpp": 24}, "d": "최대 생명력 +24%"},
	"raincoat": {"n": "노란 우비", "slot": "armor", "r": 3, "src": "any", "s": {"guard": 10}, "d": "받는 피해 -10%"},
	"hanbok": {"n": "색동저고리", "slot": "armor", "r": 3, "src": "any", "s": {"luck": 35}, "d": "행운 +35%"},
	"overall": {"n": "청포도 멜빵바지", "slot": "armor", "r": 3, "src": "any", "s": {"mspd": 7, "hpp": 10}, "d": "이동 속도 +7%, 최대 생명력 +10%"},
	"knitglove": {"n": "손뜨개 장갑", "slot": "glove", "r": 3, "src": "any", "s": {"skill": 29}, "d": "스킬 피해 +29%"},
	"bearglove": {"n": "곰 발바닥 장갑", "slot": "glove", "r": 3, "src": "any", "s": {"critd": 35}, "d": "치명타 피해 +35%"},
	"magicglove": {"n": "마술사 장갑", "slot": "glove", "r": 3, "src": "any", "s": {"cdr": 9}, "d": "재사용 시간 -9%"},
	"boxglove": {"n": "권투 장갑", "slot": "glove", "r": 3, "src": "any", "s": {"all": 10}, "d": "모든 피해 +10%"},
	"bunnyboot": {"n": "토끼 실내화", "slot": "boot", "r": 3, "src": "any", "s": {"mspd": 12}, "d": "이동 속도 +12%"},
	"skateboot": {"n": "사탕 롤러스케이트", "slot": "boot", "r": 3, "src": "any", "s": {"mspd": 5, "aspd": 7}, "d": "이동 속도 +5%, 공격 속도 +7%"},
	"cloverboot": {"n": "네잎클로버 장화", "slot": "boot", "r": 3, "src": "any", "s": {"luck": 20, "gold": 15}, "d": "행운 +20%, 골드 획득 +15%"},
	"stompboot": {"n": "쿵쿵 장화", "slot": "boot", "r": 3, "src": "any", "s": {"all": 11}, "d": "모든 피해 +11%"},
	"sugarring": {"n": "별사탕 반지", "slot": "ring", "r": 3, "src": "any", "s": {"skill": 27}, "d": "스킬 피해 +27%"},
	"doughring": {"n": "도넛 반지", "slot": "ring", "r": 3, "src": "any", "s": {"hpp": 20, "atkp": 3}, "d": "최대 생명력 +20%, 공격력 +3%"},
	"bellring": {"n": "방울 반지", "slot": "ring", "r": 3, "src": "any", "s": {"aspd": 10}, "d": "공격 속도 +10%"},
	"fishring": {"n": "금붕어빵 반지", "slot": "ring", "r": 3, "src": "any", "s": {"gold": 35}, "d": "골드 획득 +35%"},
	"acornneck": {"n": "도토리 목걸이", "slot": "neck", "r": 3, "src": "any", "s": {"guard": 7, "hpp": 9}, "d": "받는 피해 -7%, 최대 생명력 +9%"},
	"keyneck": {"n": "비밀 열쇠 목걸이", "slot": "neck", "r": 3, "src": "any", "s": {"luck": 35}, "d": "행운 +35%"},
	"candleneck": {"n": "향초 목걸이", "slot": "neck", "r": 3, "src": "any", "s": {"cdr": 8}, "d": "재사용 시간 -8%"},
	"lockneck": {"n": "하트 자물쇠 목걸이", "slot": "neck", "r": 3, "src": "any", "s": {"atkp": 12}, "d": "공격력 +12%"},
	# 망토와 허리띠
	"towelcape": {"n": "목욕 수건 망토", "slot": "cape", "r": 3, "src": "any", "s": {"hpp": 11, "guard": 6}, "d": "최대 생명력 +11%, 받는 피해 -6%"},
	"leafcape": {"n": "깻잎 망토", "slot": "cape", "r": 3, "src": "any", "s": {"mspd": 6, "luck": 12}, "d": "이동 속도 +6%, 행운 +12%"},
	"bluecape": {"n": "별사탕 기사 망토", "slot": "cape", "r": 3, "src": "any", "s": {"all": 11}, "d": "모든 피해 +11%"},
	"gumcape": {"n": "풍선껌 망토", "slot": "cape", "r": 4, "src": "any", "fx": ["popkill"], "d": "처치한 적이 폭발한다. 공격력 +14%", "s": {"atkp": 14}},
	"batcape": {"n": "박쥐 젤리 날개", "slot": "cape", "r": 4, "src": "any", "fx": ["feast"], "s": {"mspd": 4}, "d": "처치하면 최대 생명력의 0.6%를 회복한다. 이동 속도 +4%"},
	"umbrella": {"n": "우산 망토", "slot": "cape", "r": 4, "src": "shop", "fx": ["erase"], "s": {"guard": 8, "hpp": 13}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 받는 피해 -8%. 최대 생명력 +13%"},
	"candlecape": {"n": "촛불 망토", "slot": "cape", "r": 5, "src": "any", "fx": ["burn"], "s": {"atkp": 24}, "d": "공격이 적을 불태운다. 공격력 +24%"},
	"moonfeather": {"n": "달빛 깃털 날개", "slot": "cape", "r": 5, "src": "any", "fx": ["dash1"], "s": {"mspd": 10, "hpp": 24}, "d": "대시 횟수 +1. 이동 속도 +10%. 최대 생명력 +24%"},
	"stagecape": {"n": "마술사의 커튼 망토", "slot": "cape", "r": 6, "src": "shop", "fx": ["clone"], "s": {"luck": 12}, "d": "대시할 때마다 분신이 남아 함께 싸운다. 행운 +12%"},
	"jellyveil": {"n": "해파리 젤리 망토", "slot": "cape", "r": 5, "src": "deep", "fx": ["slowfield"], "s": {"cdr": 17}, "d": "가까운 적이 늘 느려진다. 재사용 시간 -17%"},
	"auroracape": {"n": "오로라 망토", "slot": "cape", "r": 6, "src": "any", "fx": ["barrier", "reset"], "d": "9초마다 피해를 1번 막아 준다. 처치할 때마다 스킬 재사용 시간이 1초 준다. 최대 생명력 +35%", "s": {"hpp": 35}},
	"dragonwing": {"n": "아기 용의 날개", "slot": "cape", "r": 6, "src": "deep", "fx": ["aura", "fury"], "s": {"hpp": 15}, "d": "몸을 감싼 불길이 가까운 적을 계속 태운다. 맞으면 4초 동안 모든 피해 +50%. 최대 생명력 +15%"},
	"a_cape": {"n": "잊힌 별지기의 망토", "slot": "cape", "r": 7, "src": "ancient", "fx": ["meteor", "plate"], "s": {"atkp": 22}, "d": "1초마다 별똥별이 떨어진다. 적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 공격력 +22%"},
	"o_cape": {"n": "태초의 무지개 날개옷", "slot": "cape", "r": 9, "src": "origin", "fx": ["dash1", "starfall", "erase"], "s": {"guard": 12}, "d": "대시 횟수 +1. 0.5초마다 별똥별이 쏟아진다. 대시가 지나간 자리의 적 탄이 사라진다. 받는 피해 -12%"},
	"whiskbelt": {"n": "거품기 허리띠", "slot": "belt", "r": 3, "src": "any", "s": {"skill": 12, "cdr": 4}, "d": "스킬 피해 +12%, 재사용 시간 -4%"},
	"applebelt": {"n": "사과 허리띠", "slot": "belt", "r": 3, "src": "any", "s": {"hpp": 22}, "d": "최대 생명력 +22%"},
	"pouchbelt": {"n": "과자 주머니 허리띠", "slot": "belt", "r": 3, "src": "any", "s": {"gold": 25, "luck": 12}, "d": "골드 획득 +25%, 행운 +12%"},
	"sodabelt": {"n": "소다 펌프 허리띠", "slot": "belt", "r": 4, "src": "any", "fx": ["roomult"], "s": {"aspd": 14}, "d": "방에 들어설 때마다 궁극기가 35% 찬다. 공격 속도 +14%"},
	"drumbelt": {"n": "북소리 허리띠", "slot": "belt", "r": 6, "src": "any", "fx": ["pulse"], "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다"},
	"coinbelt": {"n": "금화 주머니 허리띠", "slot": "belt", "r": 4, "src": "shop", "fx": ["goldkill"], "s": {"gold": 30}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 골드 획득 +30%"},
	"ropebelt": {"n": "줄다리기 밧줄", "slot": "belt", "r": 5, "src": "any", "fx": ["enter"], "s": {"hpp": 20, "atkp": 9}, "d": "싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%. 최대 생명력 +20%. 공격력 +9%"},
	"gearbelt": {"n": "태엽 허리띠", "slot": "belt", "r": 5, "src": "any", "fx": ["double"], "d": "공격이 25% 확률로 한 번 더 때린다. 공격력 +23%", "s": {"atkp": 23}},
	"championbelt": {"n": "챔피언 허리띠", "slot": "belt", "r": 5, "src": "deep", "fx": ["giant"], "s": {"atkp": 12}, "d": "정예와 보스에게 주는 피해 35% 증가. 공격력 +12%"},
	"thornbelt": {"n": "선인장 사탕 허리띠", "slot": "belt", "r": 5, "src": "shop", "fx": ["thorns"], "s": {"guard": 14, "hpp": 14}, "d": "맞으면 충격파가 터져 주변 적을 밀어낸다. 받는 피해 -14%, 최대 생명력 +14%"},
	"galaxybelt": {"n": "은하수 허리띠", "slot": "belt", "r": 6, "src": "any", "fx": ["orbit", "skillnova"], "d": "도넛 3개가 주위를 돈다. 스킬을 쓰면 얼음 폭발이 일어난다"},
	"lavabelt": {"n": "용암 심장 허리띠", "slot": "belt", "r": 6, "src": "deep", "fx": ["rage", "grit"], "s": {"atkp": 15}, "d": "생명력이 낮을수록 공격 속도가 최대 60% 오른다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 공격력 +15%"},
	"a_belt": {"n": "잊힌 천하장사 허리띠", "slot": "belt", "r": 7, "src": "ancient", "fx": ["crusher", "grit"], "s": {"hpp": 35, "atkp": 26}, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 최대 생명력 +35%. 공격력 +26%"},
	"o_belt": {"n": "태초의 일곱 보석", "slot": "belt", "r": 9, "src": "origin", "fx": ["double", "candy", "feast"], "s": {"atkp": 55}, "d": "공격이 25% 확률로 한 번 더 때린다. 공격 3번마다 사탕 4발이 적을 쫓아간다. 처치하면 최대 생명력의 0.6%를 회복한다. 공격력 +55%"},
	"berry_cape": {"n": "딸기밭 망토", "slot": "cape", "r": 4, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"mint_cape": {"n": "눈보라 망토", "slot": "cape", "r": 4, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"choco_belt": {"n": "용암 띠", "slot": "belt", "r": 4, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"honey_belt": {"n": "꿀벌 줄무늬 허리띠", "slot": "belt", "r": 4, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"star_cape": {"n": "밤하늘 망토", "slot": "cape", "r": 4, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"cloud_cape": {"n": "뭉게구름 날개", "slot": "cape", "r": 4, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"crunch_belt": {"n": "바삭 기사 허리띠", "slot": "belt", "r": 4, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"taro_cape": {"n": "타로 안개 망토", "slot": "cape", "r": 4, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"unicorn_belt": {"n": "유니콘 허리띠", "slot": "belt", "r": 4, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	# 열 등급이 되며 늘어난 것들
	"m_sword": {"n": "천둥신의 바게트 검", "slot": "weapon", "k": "sword", "r": 8, "src": "myth", "fx": ["chain", "crusher"], "s": {"all": 32}, "d": "5번째 타격마다 번개가 적 4명을 잇는다. 8초마다 다음 기본 공격이 4배로 꽂힌다. 모든 피해 +32%"},
	"m_sword2": {"n": "달여신의 초승달 검", "slot": "weapon", "k": "sword", "r": 8, "src": "myth", "fx": ["wave", "clone"], "s": {"all": 24, "crit": 8}, "d": "마지막 타격이 크림 물결을 날린다. 대시할 때마다 분신이 남아 함께 싸운다. 모든 피해 +24%, 치명타 확률 +8%"},
	"m_great": {"n": "대지신의 산맥 밀대", "slot": "weapon", "k": "great", "r": 8, "src": "myth", "fx": ["quake", "orbit"], "s": {"all": 10, "hpp": 20}, "d": "마지막 타격이 땅을 갈라 폭발시킨다. 도넛 3개가 주위를 돈다. 모든 피해 +10%, 최대 생명력 +20%"},
	"m_great2": {"n": "바다신의 소용돌이 국자", "slot": "weapon", "k": "great", "r": 8, "src": "myth", "fx": ["hole", "pulse"], "s": {"all": 8}, "d": "마지막 타격이 블랙홀을 열어 적을 빨아들인다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 모든 피해 +8%"},
	"m_bow": {"n": "태양신의 황금 활", "slot": "weapon", "k": "bow", "r": 8, "src": "myth", "fx": ["homing", "burn", "critarrow"], "s": {"all": 26}, "d": "쏜 것이 적을 쫓아 휜다. 공격이 적을 불태운다. 치명타가 나면 화살 3발이 더 날아간다. 모든 피해 +26%"},
	"m_bow2": {"n": "바람신의 솜사탕 활", "slot": "weapon", "k": "bow", "r": 8, "src": "myth", "fx": ["homing", "double"], "s": {"all": 28, "aspd": 10}, "d": "쏜 것이 적을 쫓아 휜다. 공격이 25% 확률로 한 번 더 때린다. 모든 피해 +28%, 공격 속도 +10%"},
	"m_wand": {"n": "지혜신의 별자리 지팡이", "slot": "weapon", "k": "wand", "r": 8, "src": "myth", "fx": ["skillnova", "starfall"], "s": {"all": 12}, "d": "스킬을 쓰면 얼음 폭발이 일어난다. 0.5초마다 별똥별이 쏟아진다. 모든 피해 +12%"},
	"m_wand2": {"n": "꽃여신의 봄날 지팡이", "slot": "weapon", "k": "wand", "r": 8, "src": "myth", "fx": ["candy", "souls"], "s": {"all": 16}, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 처치하면 크림 유령이 솟아 적을 쫓는다. 모든 피해 +16%"},
	"m_dual": {"n": "그림자신의 송곳니", "slot": "weapon", "k": "dual", "r": 8, "src": "myth", "fx": ["double", "critboom"], "s": {"all": 8}, "d": "공격이 25% 확률로 한 번 더 때린다. 치명타가 폭발해 주변 적까지 휩쓴다. 모든 피해 +8%"},
	"m_dual2": {"n": "불꽃신의 쌍부지깽이", "slot": "weapon", "k": "dual", "r": 8, "src": "myth", "fx": ["burn", "clone"], "s": {"all": 12, "aspd": 10}, "d": "공격이 적을 불태운다. 대시할 때마다 분신이 남아 함께 싸운다. 모든 피해 +12%, 공격 속도 +10%"},
	"m_helm": {"n": "번개신의 투구", "slot": "helm", "r": 8, "src": "myth", "fx": ["chain", "combo"], "s": {"crit": 17}, "d": "5번째 타격마다 번개가 적 4명을 잇는다. 처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 치명타 확률 +17%"},
	"m_helm2": {"n": "달여신의 티아라", "slot": "helm", "r": 8, "src": "myth", "fx": ["barrier", "encore"], "s": {"skill": 60, "atkp": 12}, "d": "9초마다 피해를 1번 막아 준다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 스킬 피해 +60%, 공격력 +12%"},
	"m_armor": {"n": "대지신의 누가 갑옷", "slot": "armor", "r": 8, "src": "myth", "fx": ["plate", "grit"], "s": {"hpp": 55, "atkp": 18}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 최대 생명력 +55%, 공격력 +18%"},
	"m_armor2": {"n": "불꽃신의 용암 갑옷", "slot": "armor", "r": 8, "src": "myth", "fx": ["aura", "revive"], "s": {"guard": 18, "atkp": 14}, "d": "몸을 감싼 불길이 가까운 적을 계속 태운다. 한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다. 받는 피해 -18%, 공격력 +14%"},
	"m_glove": {"n": "대장신의 무쇠 장갑", "slot": "glove", "r": 8, "src": "myth", "fx": ["burn", "crusher"], "s": {"atkp": 34}, "d": "공격이 적을 불태운다. 8초마다 다음 기본 공격이 4배로 꽂힌다. 공격력 +34%"},
	"m_glove2": {"n": "꽃여신의 꽃잎 장갑", "slot": "glove", "r": 8, "src": "myth", "fx": ["souls", "skillreset"], "s": {"skill": 55}, "d": "처치하면 크림 유령이 솟아 적을 쫓는다. 스킬을 쓰면 30% 확률로 바로 다시 쓸 수 있다. 스킬 피해 +55%"},
	"m_boot": {"n": "바람신의 날개 신", "slot": "boot", "r": 8, "src": "myth", "fx": ["dash1", "erase"], "s": {"mspd": 16, "atkp": 20}, "d": "대시 횟수 +1. 대시가 지나간 자리의 적 탄이 사라진다. 이동 속도 +16%, 공격력 +20%"},
	"m_boot2": {"n": "번개신의 샌들", "slot": "boot", "r": 8, "src": "myth", "fx": ["dashbolt", "dashatk"], "s": {"mspd": 12, "hpp": 50}, "d": "대시한 자리에 번개가 떨어진다. 대시한 뒤 1.5초 동안 모든 피해 +60%. 이동 속도 +12%, 최대 생명력 +50%"},
	"m_ring": {"n": "바다신의 진주 반지", "slot": "ring", "r": 8, "src": "myth", "fx": ["orbit", "raincloud"], "s": {"atkp": 30}, "d": "도넛 3개가 주위를 돈다. 먹구름이 적을 따라다니며 번개를 내리친다. 공격력 +30%"},
	"m_ring2": {"n": "운명신의 실타래 반지", "slot": "ring", "r": 8, "src": "myth", "fx": ["trophy", "double"], "s": {"atkp": 18}, "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 공격이 25% 확률로 한 번 더 때린다. 공격력 +18%"},
	"m_neck": {"n": "태양신의 목걸이", "slot": "neck", "r": 8, "src": "myth", "fx": ["ultnova", "roomult"], "s": {"hpp": 45, "atkp": 40}, "d": "궁극기를 쓰면 생명력 20% 회복, 둘레의 적이 2초 기절한다. 방에 들어설 때마다 궁극기가 35% 찬다. 최대 생명력 +45%, 공격력 +40%"},
	"m_neck2": {"n": "시간신의 모래시계 목걸이", "slot": "neck", "r": 8, "src": "myth", "fx": ["timeslow", "reset"], "s": {"cdr": 28, "atkp": 20}, "d": "공격을 대시로 피하면 적이 느려진다. 처치할 때마다 스킬 재사용 시간이 1초 준다. 재사용 시간 -28%, 공격력 +20%"},
	"m_cape": {"n": "밤하늘신의 별 망토", "slot": "cape", "r": 8, "src": "myth", "fx": ["starfall", "slowfield"], "s": {"guard": 14}, "d": "0.5초마다 별똥별이 쏟아진다. 가까운 적이 늘 느려진다. 받는 피해 -14%"},
	"m_cape2": {"n": "바람신의 구름 날개", "slot": "cape", "r": 8, "src": "myth", "fx": ["dash1", "clone"], "s": {"mspd": 10, "atkp": 20}, "d": "대시 횟수 +1. 대시할 때마다 분신이 남아 함께 싸운다. 이동 속도 +10%, 공격력 +20%"},
	"m_belt": {"n": "힘의 신의 허리띠", "slot": "belt", "r": 8, "src": "myth", "fx": ["crusher", "giant"], "s": {"hpp": 40, "atkp": 18}, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 정예와 보스에게 주는 피해 +35%. 최대 생명력 +40%, 공격력 +18%"},
	"m_belt2": {"n": "잔치신의 황금 허리띠", "slot": "belt", "r": 8, "src": "myth", "fx": ["feast", "hoard"], "s": {"hpp": 35}, "d": "처치하면 생명력 0.6% 회복. 지닌 유물 하나마다 모든 피해 +2%, 최대 60%. 최대 생명력 +35%"},
	"t_wand": {"n": "태초의 은하수 붓", "slot": "weapon", "k": "wand", "r": 9, "src": "origin", "fx": ["starfall", "skybolt", "souls"], "s": {"all": 18}, "d": "0.5초마다 별똥별이 쏟아진다. 스킬을 쓰면 번개 세 줄기가 적에게 떨어진다. 처치하면 크림 유령이 솟아 적을 쫓는다. 모든 피해 +18%"},
	"t_dual": {"n": "태초의 낮과 밤", "slot": "weapon", "k": "dual", "r": 9, "src": "origin", "fx": ["critboom", "double", "crusher"], "s": {"all": 14}, "d": "치명타가 폭발해 주변 적까지 휩쓴다. 공격이 25% 확률로 한 번 더 때린다. 8초마다 다음 기본 공격이 4배로 꽂힌다. 모든 피해 +14%"},
	"t_glove": {"n": "태초의 별 빚는 손", "slot": "glove", "r": 9, "src": "origin", "fx": ["crusher", "chain", "trophy"], "s": {"atkp": 48}, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 5번째 타격마다 번개가 적 4명을 잇는다. 정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 공격력 +48%"},
	"t_cape": {"n": "태초의 새벽 망토", "slot": "cape", "r": 9, "src": "origin", "fx": ["barrier", "clone", "slowfield"], "s": {"hpp": 60, "atkp": 30}, "d": "9초마다 피해를 1번 막아 준다. 대시할 때마다 분신이 남아 함께 싸운다. 가까운 적이 늘 느려진다. 최대 생명력 +60%, 공격력 +30%"},
	"t_belt": {"n": "태초의 해 고리", "slot": "belt", "r": 9, "src": "origin", "fx": ["revive", "trophy", "combo"], "s": {"hpp": 45, "atkp": 40}, "d": "한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다. 정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 최대 생명력 +45%, 공격력 +40%"},
	"e_sword": {"n": "잊힌 얼음 여왕의 검", "slot": "weapon", "k": "sword", "r": 7, "src": "ancient", "fx": ["frost", "double"], "s": {"all": 18}, "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 공격이 25% 확률로 한 번 더 때린다. 모든 피해 +18%"},
	"e_great": {"n": "잊힌 화산 떡메", "slot": "weapon", "k": "great", "r": 7, "src": "ancient", "fx": ["quake", "aura"], "s": {"all": 8}, "d": "마지막 타격이 땅을 갈라 폭발시킨다. 몸을 감싼 불길이 가까운 적을 계속 태운다. 모든 피해 +8%"},
	"e_bow": {"n": "잊힌 숲지기의 활", "slot": "weapon", "k": "bow", "r": 7, "src": "ancient", "fx": ["homing", "souls"], "s": {"all": 16}, "d": "쏜 것이 적을 쫓아 휜다. 처치하면 크림 유령이 솟아 적을 쫓는다. 모든 피해 +16%"},
	"e_wand": {"n": "잊힌 등대지기의 등불", "slot": "weapon", "k": "wand", "r": 7, "src": "ancient", "fx": ["starfall"], "s": {"all": 12, "skill": 20}, "d": "0.5초마다 별똥별이 쏟아진다. 모든 피해 +12%, 스킬 피해 +20%"},
	"e_dual": {"n": "잊힌 해적의 갈고리", "slot": "weapon", "k": "dual", "r": 7, "src": "ancient", "fx": ["goldkill", "double"], "s": {"all": 12, "gold": 40}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 공격이 25% 확률로 한 번 더 때린다. 모든 피해 +12%, 골드 획득 +40%"},
	"e_helm": {"n": "잊힌 사자 투구", "slot": "helm", "r": 7, "src": "ancient", "fx": ["rage", "crusher"], "s": {"crit": 9}, "d": "생명력이 낮을수록 공격 속도가 최대 60% 오른다. 8초마다 다음 기본 공격이 4배로 꽂힌다. 치명타 확률 +9%"},
	"e_armor": {"n": "잊힌 인어 비늘 갑옷", "slot": "armor", "r": 7, "src": "ancient", "fx": ["timeslow", "thorns"], "s": {"hpp": 40, "guard": 14}, "d": "공격을 대시로 피하면 적이 느려진다. 맞으면 충격파가 터져 주변 적을 밀어낸다. 최대 생명력 +40%, 받는 피해 -14%"},
	"e_glove": {"n": "잊힌 도공의 손", "slot": "glove", "r": 7, "src": "ancient", "fx": ["plate", "double"], "s": {"atkp": 16}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 공격이 25% 확률로 한 번 더 때린다. 공격력 +16%"},
	"e_boot": {"n": "잊힌 사막 여우 신", "slot": "boot", "r": 7, "src": "ancient", "fx": ["dashatk", "mines"], "s": {"mspd": 12, "atkp": 16}, "d": "대시한 뒤 1.5초 동안 모든 피해 +60%. 대시한 자리에 폭탄을 두고 간다. 이동 속도 +12%, 공격력 +16%"},
	"e_ring": {"n": "잊힌 비밀의 눈 반지", "slot": "ring", "r": 7, "src": "ancient", "fx": ["execute", "critboom"], "s": {"crit": 9}, "d": "생명력 25% 아래의 일반 적을 바로 처치한다. 치명타가 폭발해 주변 적까지 휩쓴다. 치명타 확률 +9%"},
	"e_neck": {"n": "잊힌 종지기의 종", "slot": "neck", "r": 7, "src": "ancient", "fx": ["pulse", "enter"], "s": {"atkp": 24}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%. 공격력 +24%"},
	"e_cape": {"n": "잊힌 까마귀 깃 망토", "slot": "cape", "r": 7, "src": "ancient", "fx": ["souls", "dashbolt"], "s": {"atkp": 22}, "d": "처치하면 크림 유령이 솟아 적을 쫓는다. 대시한 자리에 번개가 떨어진다. 공격력 +22%"},
	"e_belt": {"n": "잊힌 천 개의 주머니", "slot": "belt", "r": 7, "src": "ancient", "fx": ["midas", "hoard"], "s": {"gold": 60}, "d": "모은 골드가 많을수록 모든 피해 증가, 최대 50%. 지닌 유물 하나마다 모든 피해 +2%, 최대 60%. 골드 획득 +60%"},
	"frostking": {"n": "서리 임금의 검", "slot": "weapon", "k": "sword", "r": 6, "src": "deep", "fx": ["frost", "wave"], "s": {"all": 10}, "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 마지막 타격이 크림 물결을 날린다. 모든 피해 +10%"},
	"honeycomb": {"n": "벌집 망치", "slot": "weapon", "k": "great", "r": 6, "src": "any", "fx": ["souls", "quake"], "s": {"hpp": 15}, "d": "처치하면 크림 유령이 솟아 적을 쫓는다. 마지막 타격이 땅을 갈라 폭발시킨다. 최대 생명력 +15%"},
	"cometbow": {"n": "혜성 꼬리 활", "slot": "weapon", "k": "bow", "r": 6, "src": "deep", "fx": ["homing", "meteor"], "s": {"atkp": 12}, "d": "쏜 것이 적을 쫓아 휜다. 1초마다 별똥별이 떨어진다. 공격력 +12%"},
	"mermaidwand": {"n": "인어의 조개 지팡이", "slot": "weapon", "k": "wand", "r": 6, "src": "any", "fx": ["skillnova", "souls"], "s": {"skill": 20}, "d": "스킬을 쓰면 얼음 폭발이 일어난다. 처치하면 크림 유령이 솟아 적을 쫓는다. 스킬 피해 +20%"},
	"moondual": {"n": "달빛 가위", "slot": "weapon", "k": "dual", "r": 6, "src": "any", "fx": ["critboom", "clone"], "s": {"crit": 8}, "d": "치명타가 폭발해 주변 적까지 휩쓴다. 대시할 때마다 분신이 남아 함께 싸운다. 치명타 확률 +8%"},
	"dragonhelm": {"n": "아기 용의 투구", "slot": "helm", "r": 6, "src": "deep", "fx": ["burn", "fury"], "s": {"hpp": 20}, "d": "공격이 적을 불태운다. 맞으면 4초 동안 모든 피해 +50%. 최대 생명력 +20%"},
	"pearlarmor": {"n": "진주 조개 갑옷", "slot": "armor", "r": 6, "src": "any", "fx": ["barrier", "stand"], "s": {"hpp": 30}, "d": "9초마다 피해를 1번 막아 준다. 가만히 서 있으면 1초마다 생명력 3% 회복. 최대 생명력 +30%"},
	"thunderglove": {"n": "천둥 북채 장갑", "slot": "glove", "r": 6, "src": "any", "fx": ["chain", "reset"], "s": {"atkp": 14}, "d": "5번째 타격마다 번개가 적 4명을 잇는다. 처치할 때마다 스킬 재사용 시간이 1초 준다. 공격력 +14%"},
	"icarusboot": {"n": "설탕 날개 샌들", "slot": "boot", "r": 6, "src": "deep", "fx": ["dash1", "clone"], "s": {"mspd": 8}, "d": "대시 횟수 +1. 대시할 때마다 분신이 남아 함께 싸운다. 이동 속도 +8%"},
	"eclipsering": {"n": "일식 도넛 반지", "slot": "ring", "r": 6, "src": "any", "fx": ["orbit", "rage"], "s": {"atkp": 14}, "d": "도넛 3개가 주위를 돈다. 생명력이 낮을수록 공격 속도가 최대 60% 오른다. 공격력 +14%"},
	"rosaryneck": {"n": "별사탕 묵주", "slot": "neck", "r": 6, "src": "any", "fx": ["candy", "encore"], "s": {"atkp": 16}, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 공격력 +16%"},
	"ghostcape": {"n": "크림 유령 망토", "slot": "cape", "r": 6, "src": "any", "fx": ["souls", "grit"], "s": {"hpp": 15}, "d": "처치하면 크림 유령이 솟아 적을 쫓는다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 최대 생명력 +15%"},
	"clockbelt": {"n": "태엽 시계 허리띠", "slot": "belt", "r": 6, "src": "any", "fx": ["reset", "timeslow"], "s": {"cdr": 10}, "d": "처치할 때마다 스킬 재사용 시간이 1초 준다. 공격을 대시로 피하면 적이 느려진다. 재사용 시간 -10%"},
	"waffleshield": {"n": "와플 기사검", "slot": "weapon", "k": "sword", "r": 5, "src": "any", "fx": ["barrier"], "s": {"atkp": 14}, "d": "9초마다 피해를 1번 막아 준다. 공격력 +14%"},
	"jellyhammer": {"n": "왕젤리 망치", "slot": "weapon", "k": "great", "r": 5, "src": "any", "fx": ["pulse"], "s": {"hpp": 20}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 최대 생명력 +20%"},
	"harpbow": {"n": "하프 활", "slot": "weapon", "k": "bow", "r": 5, "src": "any", "fx": ["souls"], "s": {"aspd": 14}, "d": "처치하면 크림 유령이 솟아 적을 쫓는다. 공격 속도 +14%"},
	"teawand": {"n": "찻주전자 지팡이", "slot": "weapon", "k": "wand", "r": 5, "src": "any", "fx": ["burn"], "s": {"skill": 35}, "d": "공격이 적을 불태운다. 스킬 피해 +35%"},
	"peppermintdual": {"n": "박하 쌍칼", "slot": "weapon", "k": "dual", "r": 5, "src": "any", "fx": ["frost"], "s": {"aspd": 14}, "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 공격 속도 +14%"},
	"bakerhelm": {"n": "제빵왕의 모자", "slot": "helm", "r": 5, "src": "any", "fx": ["feast"], "s": {"atkp": 18}, "d": "처치하면 생명력 0.6% 회복. 공격력 +18%"},
	"knightarmor": {"n": "캐러멜 기사 갑옷", "slot": "armor", "r": 5, "src": "any", "fx": ["thorns"], "s": {"hpp": 32}, "d": "맞으면 충격파가 터져 주변 적을 밀어낸다. 최대 생명력 +32%"},
	"sewglove": {"n": "바느질 골무", "slot": "glove", "r": 5, "src": "any", "fx": ["first"], "s": {"crit": 12}, "d": "생명력이 가득한 적에게 주는 피해 +80%. 치명타 확률 +12%"},
	"springboot": {"n": "용수철 장화", "slot": "boot", "r": 5, "src": "any", "fx": ["mines"], "s": {"mspd": 14}, "d": "대시한 자리에 폭탄을 두고 간다. 이동 속도 +14%"},
	"candyring": {"n": "보석 사탕 반지", "slot": "ring", "r": 5, "src": "any", "fx": ["goldkill"], "s": {"luck": 35, "atkp": 10}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 행운 +35%, 공격력 +10%"},
	"melonneck": {"n": "수박 부채 목걸이", "slot": "neck", "r": 5, "src": "any", "fx": ["slowfield"], "s": {"guard": 12}, "d": "가까운 적이 늘 느려진다. 받는 피해 -12%"},
	"maplecape": {"n": "단풍잎 망토", "slot": "cape", "r": 5, "src": "any", "fx": ["combo"], "s": {"mspd": 8}, "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 이동 속도 +8%"},
	"pearbelt": {"n": "서양배 허리띠", "slot": "belt", "r": 5, "src": "any", "fx": ["stand"], "s": {"hpp": 34}, "d": "가만히 서 있으면 1초마다 생명력 3% 회복. 최대 생명력 +34%"},
	"baguette": {"n": "바삭 바게트", "slot": "weapon", "k": "sword", "r": 4, "src": "any", "fx": ["giant"], "s": {"atkp": 12}, "d": "정예와 보스에게 주는 피해 +35%. 공격력 +12%"},
	"rollingpin": {"n": "꽃무늬 밀대", "slot": "weapon", "k": "great", "r": 4, "src": "any", "fx": ["burn"], "s": {"atkp": 10}, "d": "공격이 적을 불태운다. 공격력 +10%"},
	"yarnbow": {"n": "털실 활", "slot": "weapon", "k": "bow", "r": 4, "src": "any", "fx": ["slowfield"], "s": {"atkp": 14}, "d": "가까운 적이 늘 느려진다. 공격력 +14%"},
	"soapwand": {"n": "비눗방울 막대", "slot": "weapon", "k": "wand", "r": 4, "src": "any", "fx": ["barrier"], "s": {"skill": 20}, "d": "9초마다 피해를 1번 막아 준다. 스킬 피해 +20%"},
	"cutlassdual": {"n": "사탕 해적칼", "slot": "weapon", "k": "dual", "r": 4, "src": "any", "fx": ["goldkill"], "s": {"atkp": 14}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 공격력 +14%"},
	"sombrero": {"n": "타코 모자", "slot": "helm", "r": 4, "src": "any", "s": {"luck": 30, "hpp": 20}, "d": "행운 +30%, 최대 생명력 +20%"},
	"pajama": {"n": "별무늬 잠옷", "slot": "armor", "r": 4, "src": "any", "fx": ["stand"], "s": {"guard": 10}, "d": "가만히 서 있으면 1초마다 생명력 3% 회복. 받는 피해 -10%"},
	"ovenmitt": {"n": "오븐 장갑", "slot": "glove", "r": 4, "src": "any", "fx": ["burn"], "s": {"hpp": 12}, "d": "공격이 적을 불태운다. 최대 생명력 +12%"},
	"rollerboot": {"n": "롤케이크 신", "slot": "boot", "r": 4, "src": "any", "s": {"mspd": 14, "dashr": 30}, "d": "이동 속도 +14%, 대시 회복 속도 +30%"},
	"popring": {"n": "팝핑 캔디 반지", "slot": "ring", "r": 4, "src": "any", "fx": ["popkill"], "s": {"aspd": 8}, "d": "처치한 적이 팝콘처럼 폭발한다. 공격 속도 +8%"},
	"toothneck": {"n": "빛나는 젖니 목걸이", "slot": "neck", "r": 4, "src": "any", "s": {"critd": 40, "crit": 8}, "d": "치명타 피해 +40%, 치명타 확률 +8%"},
	"picniccape": {"n": "체크 돗자리 망토", "slot": "cape", "r": 4, "src": "any", "s": {"hpp": 24, "guard": 8}, "d": "최대 생명력 +24%, 받는 피해 -8%"},
	"toolbelt": {"n": "제과사 공구 허리띠", "slot": "belt", "r": 4, "src": "any", "s": {"cdr": 10, "skill": 18}, "d": "재사용 시간 -10%, 스킬 피해 +18%"},
	"licoricesword": {"n": "감초 채찍검", "slot": "weapon", "k": "sword", "r": 3, "src": "any", "s": {"aspd": 12, "atkp": 8}, "d": "공격 속도 +12%, 공격력 +8%"},
	"eggwhisk": {"n": "거품기 지팡이", "slot": "weapon", "k": "wand", "r": 3, "src": "any", "s": {"skill": 18, "cdr": 5}, "d": "스킬 피해 +18%, 재사용 시간 -5%"},
	"slingbow": {"n": "새총", "slot": "weapon", "k": "bow", "r": 3, "src": "any", "s": {"crit": 9, "aspd": 6}, "d": "치명타 확률 +9%, 공격 속도 +6%"},
	"pinedual": {"n": "파인애플 칼", "slot": "weapon", "k": "dual", "r": 3, "src": "any", "s": {"critd": 26, "atkp": 6}, "d": "치명타 피해 +26%, 공격력 +6%"},
	"beanie": {"n": "방울 털모자", "slot": "helm", "r": 3, "src": "any", "s": {"hpp": 18, "crit": 5}, "d": "최대 생명력 +18%, 치명타 확률 +5%"},
	"aprongear": {"n": "주방장 앞치마", "slot": "armor", "r": 3, "src": "any", "s": {"hpp": 22, "guard": 5}, "d": "최대 생명력 +22%, 받는 피해 -5%"},
	"rubberglove": {"n": "고무장갑", "slot": "glove", "r": 3, "src": "any", "s": {"atkp": 12, "guard": 5}, "d": "공격력 +12%, 받는 피해 -5%"},
	"duckboot": {"n": "오리 장화", "slot": "boot", "r": 3, "src": "any", "s": {"mspd": 9, "hpp": 10}, "d": "이동 속도 +9%, 최대 생명력 +10%"},
	"buttonring": {"n": "단추 반지", "slot": "ring", "r": 3, "src": "any", "s": {"atkp": 12, "luck": 12}, "d": "공격력 +12%, 행운 +12%"},
	"shellneck": {"n": "조가비 목걸이", "slot": "neck", "r": 3, "src": "any", "s": {"skill": 14, "hpp": 12}, "d": "스킬 피해 +14%, 최대 생명력 +12%"},
	# 정예마다 넷씩: 그 정예를 잡아야만 나온다
	"aq_helm": {"n": "여왕개미 더듬이 왕관", "slot": "helm", "r": 3, "src": "e_antqueen", "fx": [], "s": {"crit": 8, "luck": 15}, "d": "치명타 확률 +8%, 행운 +15%"},
	"aq_armor": {"n": "각설탕 갑옷", "slot": "armor", "r": 4, "src": "e_antqueen", "fx": [], "s": {"guard": 13, "hpp": 21}, "d": "받는 피해 -13%, 최대 생명력 +21%"},
	"aq_dual": {"n": "일개미 집게 한 쌍", "slot": "weapon", "k": "dual", "r": 5, "src": "e_antqueen", "fx": ["pet"], "s": {"atkp": 7, "crit": 5}, "d": "0.9초마다 가까운 적에게 사탕을 쏜다. 공격력 +7%, 치명타 확률 +5%"},
	"aq_neck": {"n": "여왕개미의 알 목걸이", "slot": "neck", "r": 6, "src": "e_antqueen", "fx": ["souls", "candy"], "s": {"atkp": 8}, "d": "처치하면 크림 유령이 솟아 적을 쫓는다. 공격 3번마다 사탕 4발이 적을 쫓아간다. 공격력 +8%"},
	"hb_glove": {"n": "꿀 묻은 곰 장갑", "slot": "glove", "r": 3, "src": "e_honeybear", "fx": [], "s": {"atkp": 8, "hpp": 10}, "d": "공격력 +8%, 최대 생명력 +10%"},
	"hb_helm": {"n": "꿀단지 투구", "slot": "helm", "r": 4, "src": "e_honeybear", "fx": ["feast"], "s": {"hpp": 15, "guard": 4}, "d": "처치하면 생명력 0.6% 회복. 최대 생명력 +15%, 받는 피해 -4%"},
	"hb_great": {"n": "벌꿀 국자 망치", "slot": "weapon", "k": "great", "r": 5, "src": "e_honeybear", "fx": ["slowfield"], "s": {"atkp": 10, "hpp": 14}, "d": "가까운 적이 늘 느려진다. 공격력 +10%, 최대 생명력 +14%"},
	"hb_cape": {"n": "겨울잠 곰 망토", "slot": "cape", "r": 6, "src": "e_honeybear", "fx": ["grit", "plate"], "s": {"hpp": 12, "atkp": 4}, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 최대 생명력 +12%, 공격력 +4%"},
	"tk_boot": {"n": "두꺼비 발 장화", "slot": "boot", "r": 3, "src": "e_toadking", "fx": [], "s": {"mspd": 8, "dashr": 17}, "d": "이동 속도 +8%, 대시 회복 속도 +17%"},
	"tk_helm": {"n": "캐러멜 푸딩 왕관", "slot": "helm", "r": 4, "src": "e_toadking", "fx": [], "s": {"all": 16, "luck": 29}, "d": "모든 피해 +16%, 행운 +29%"},
	"tk_sword": {"n": "두꺼비 혀 채찍검", "slot": "weapon", "k": "sword", "r": 5, "src": "e_toadking", "fx": ["wave"], "s": {"atkp": 13, "crit": 8}, "d": "마지막 타격이 크림 물결을 날린다. 공격력 +13%, 치명타 확률 +8%"},
	"tk_ring": {"n": "푸딩 심장 반지", "slot": "ring", "r": 6, "src": "e_toadking", "fx": ["pulse", "aftershock"], "s": {"atkp": 9, "skill": 13}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 스킬을 쓰면 잠시 뒤 발밑이 터져 둘레를 밀어낸다. 공격력 +9%, 스킬 피해 +13%"},
	"sr_helm": {"n": "도토리 눈모자", "slot": "helm", "r": 3, "src": "e_snowroll", "fx": [], "s": {"hpp": 16, "crit": 5}, "d": "최대 생명력 +16%, 치명타 확률 +5%"},
	"sr_cape": {"n": "눈다람쥐 꼬리 망토", "slot": "cape", "r": 4, "src": "e_snowroll", "fx": [], "s": {"mspd": 10, "hpp": 32}, "d": "이동 속도 +10%, 최대 생명력 +32%"},
	"sr_bow": {"n": "눈뭉치 새총", "slot": "weapon", "k": "bow", "r": 5, "src": "e_snowroll", "fx": ["frost"], "s": {"atkp": 6, "crit": 4}, "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 공격력 +6%, 치명타 확률 +4%"},
	"sr_boot": {"n": "구르는 눈덩이 장화", "slot": "boot", "r": 6, "src": "e_snowroll", "fx": ["dash1", "frost"], "s": {"mspd": 6, "atkp": 4}, "d": "대시 횟수 +1. 공격이 적을 느리게 하고, 겹치면 얼린다. 이동 속도 +6%, 공격력 +4%"},
	"bl_belt": {"n": "얼음 칼날 허리띠", "slot": "belt", "r": 3, "src": "e_blender", "fx": [], "s": {"crit": 8, "critd": 15}, "d": "치명타 확률 +8%, 치명타 피해 +15%"},
	"bl_glove": {"n": "빙수기 손잡이 장갑", "slot": "glove", "r": 4, "src": "e_blender", "fx": [], "s": {"skill": 38, "cdr": 8}, "d": "스킬 피해 +38%, 재사용 시간 -8%"},
	"bl_wand": {"n": "회오리 빙수봉", "slot": "weapon", "k": "wand", "r": 5, "src": "e_blender", "fx": ["skillnova"], "s": {"skill": 26, "atkp": 7}, "d": "스킬을 쓰면 얼음 폭발이 일어난다. 스킬 피해 +26%, 공격력 +7%"},
	"bl_armor": {"n": "빙수기 강철 갑옷", "slot": "armor", "r": 6, "src": "e_blender", "fx": ["barrier", "slowfield"], "s": {"guard": 4, "atkp": 3}, "d": "9초마다 피해를 1번 막아 준다. 가까운 적이 늘 느려진다. 받는 피해 -4%, 공격력 +3%"},
	"mo_neck": {"n": "무스 뿔 목걸이", "slot": "neck", "r": 3, "src": "e_moose", "fx": [], "s": {"atkp": 8, "hpp": 10}, "d": "공격력 +8%, 최대 생명력 +10%"},
	"mo_armor": {"n": "생크림 갈기 갑옷", "slot": "armor", "r": 4, "src": "e_moose", "fx": ["thorns"], "s": {"hpp": 23, "guard": 6}, "d": "맞으면 충격파가 터져 주변 적을 밀어낸다. 최대 생명력 +23%, 받는 피해 -6%"},
	"mo_helm": {"n": "얼음뿔 투구", "slot": "helm", "r": 5, "src": "e_moose", "fx": ["dashatk"], "s": {"atkp": 12, "hpp": 16}, "d": "대시한 뒤 1.5초 동안 모든 피해 +60%. 공격력 +12%, 최대 생명력 +16%"},
	"mo_great": {"n": "빙하 기사의 도끼", "slot": "weapon", "k": "great", "r": 6, "src": "e_moose", "fx": ["quake", "frost"], "s": {"atkp": 8}, "d": "마지막 타격이 땅을 갈라 폭발시킨다. 공격이 적을 느리게 하고, 겹치면 얼린다. 공격력 +8%"},
	"ck_belt": {"n": "추로스 꼬리 허리띠", "slot": "belt", "r": 3, "src": "e_churroking", "fx": [], "s": {"all": 13}, "d": "모든 피해 +13%"},
	"ck_boot": {"n": "설탕 비늘 장화", "slot": "boot", "r": 4, "src": "e_churroking", "fx": ["dashbolt"], "s": {"mspd": 10, "hpp": 18}, "d": "대시한 자리에 번개가 떨어진다. 이동 속도 +10%, 최대 생명력 +18%"},
	"ck_bow": {"n": "용꼬리 추로스 활", "slot": "weapon", "k": "bow", "r": 5, "src": "e_churroking", "fx": ["burn"], "s": {"all": 13, "crit": 8}, "d": "공격이 적을 불태운다. 모든 피해 +13%, 치명타 확률 +8%"},
	"ck_sword": {"n": "기름불 용의 검", "slot": "weapon", "k": "sword", "r": 6, "src": "e_churroking", "fx": ["burn", "critboom"], "s": {"atkp": 8}, "d": "공격이 적을 불태운다. 치명타가 폭발해 주변 적까지 휩쓴다. 공격력 +8%"},
	"ov_armor": {"n": "화덕 벽돌 갑옷", "slot": "armor", "r": 3, "src": "e_oven", "fx": [], "s": {"guard": 6, "atkp": 6}, "d": "받는 피해 -6%, 공격력 +6%"},
	"ov_ring": {"n": "불씨 반지", "slot": "ring", "r": 4, "src": "e_oven", "fx": ["burn"], "s": {"atkp": 13}, "d": "공격이 적을 불태운다. 공격력 +13%"},
	"ov_glove": {"n": "달군 화덕 집게", "slot": "glove", "r": 5, "src": "e_oven", "fx": ["aura"], "s": {"atkp": 8, "hpp": 10}, "d": "몸을 감싼 불길이 가까운 적을 계속 태운다. 공격력 +8%, 최대 생명력 +10%"},
	"ov_wand": {"n": "잉걸불 지팡이", "slot": "weapon", "k": "wand", "r": 6, "src": "e_oven", "fx": ["burn", "popkill"], "s": {"skill": 35, "atkp": 10}, "d": "공격이 적을 불태운다. 처치한 적이 폭발한다. 스킬 피해 +35%, 공격력 +10%"},
	"sc_ring": {"n": "전갈 집게 반지", "slot": "ring", "r": 3, "src": "e_scorpion", "fx": [], "s": {"crit": 8, "atkp": 5}, "d": "치명타 확률 +8%, 공격력 +5%"},
	"sc_dual": {"n": "캐러멜 독침 한 쌍", "slot": "weapon", "k": "dual", "r": 4, "src": "e_scorpion", "fx": ["execute"], "s": {"crit": 17}, "d": "생명력 25% 아래의 일반 적을 바로 처치한다. 치명타 확률 +17%"},
	"sc_cape": {"n": "전갈 껍질 망토", "slot": "cape", "r": 5, "src": "e_scorpion", "fx": ["plate"], "s": {"guard": 7, "atkp": 6}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 받는 피해 -7%, 공격력 +6%"},
	"sc_neck": {"n": "끓는 캐러멜 목걸이", "slot": "neck", "r": 6, "src": "e_scorpion", "fx": ["crusher", "mines"], "s": {"atkp": 16, "critd": 32}, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 대시한 자리에 폭탄을 두고 간다. 공격력 +16%, 치명타 피해 +32%"},
	"sg_neck": {"n": "점성술사의 수정 목걸이", "slot": "neck", "r": 3, "src": "e_stargazer", "fx": [], "s": {"skill": 19, "cdr": 4}, "d": "스킬 피해 +19%, 재사용 시간 -4%"},
	"sg_helm": {"n": "별자리 마녀 모자", "slot": "helm", "r": 4, "src": "e_stargazer", "fx": ["timeslow"], "s": {"skill": 21, "crit": 6}, "d": "공격을 대시로 피하면 적이 느려진다. 스킬 피해 +21%, 치명타 확률 +6%"},
	"sg_wand": {"n": "별자리 요술봉", "slot": "weapon", "k": "wand", "r": 5, "src": "e_stargazer", "fx": ["skybolt"], "s": {"skill": 34}, "d": "스킬을 쓰면 번개 세 줄기가 적에게 떨어진다. 스킬 피해 +34%"},
	"sg_ring": {"n": "운명의 별점 반지", "slot": "ring", "r": 6, "src": "e_stargazer", "fx": ["orbit", "skybolt"], "s": {"skill": 12, "atkp": 3}, "d": "도넛 3개가 주위를 돈다. 스킬을 쓰면 번개 세 줄기가 적에게 떨어진다. 스킬 피해 +12%, 공격력 +3%"},
	"dr_dual": {"n": "둥둥 북채 한 쌍", "slot": "weapon", "k": "dual", "r": 3, "src": "e_drum", "fx": [], "s": {"all": 13}, "d": "모든 피해 +13%"},
	"dr_belt": {"n": "번개 북 허리띠", "slot": "belt", "r": 4, "src": "e_drum", "fx": [], "s": {"skill": 38, "all": 10}, "d": "스킬 피해 +38%, 모든 피해 +10%"},
	"dr_glove": {"n": "천둥 장단 장갑", "slot": "glove", "r": 5, "src": "e_drum", "fx": ["pulse"], "s": {"atkp": 6, "skill": 10}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 공격력 +6%, 스킬 피해 +10%"},
	"dr_great": {"n": "하늘 울림 북망치", "slot": "weapon", "k": "great", "r": 6, "src": "e_drum", "fx": ["pulse", "chain"], "s": {"atkp": 8}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 5번째 타격마다 번개가 적 4명을 잇는다. 공격력 +8%"},
	"gr_cape": {"n": "그리핀 깃털 망토", "slot": "cape", "r": 3, "src": "e_griffin", "fx": [], "s": {"mspd": 8, "atkp": 5}, "d": "이동 속도 +8%, 공격력 +5%"},
	"gr_boot": {"n": "그리핀 발톱 장화", "slot": "boot", "r": 4, "src": "e_griffin", "fx": ["erase"], "s": {"mspd": 10, "atkp": 8}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 이동 속도 +10%, 공격력 +8%"},
	"gr_bow": {"n": "폭풍 깃 활", "slot": "weapon", "k": "bow", "r": 5, "src": "e_griffin", "fx": ["homing"], "s": {"atkp": 15, "crit": 9}, "d": "쏜 것이 적을 쫓아 휜다. 공격력 +15%, 치명타 확률 +9%"},
	"gr_armor": {"n": "그리핀 왕의 날개옷", "slot": "armor", "r": 6, "src": "e_griffin", "fx": ["clone", "barrier"], "s": {"atkp": 5, "hpp": 6}, "d": "대시할 때마다 분신이 남아 함께 싸운다. 9초마다 피해를 1번 막아 준다. 공격력 +5%, 최대 생명력 +6%"},
}
# 세트: 네 부위(모자·옷·장갑·장화). 2개와 4개를 맞추면 힘이 깨어난다. s 능력치, fx 효과
const SETS := {
	"berry": {"n": "딸기 크림", 2: {"d": "생명력 +25%, 처치하면 생명력 0.6% 회복", "s": {"hpp": 25}, "fx": ["feast"]}, 4: {"d": "공격력 +45%, 처치하면 크림 유령이 솟아 적을 쫓는다", "s": {"atkp": 45}, "fx": ["souls"]}},
	"mint": {"n": "민트 빙수", 2: {"d": "재사용 시간 -15%, 스킬 피해 +25%", "s": {"cdr": 15, "skill": 25}, "fx": []}, 4: {"d": "공격력 +35%, 공격이 적을 얼리고 스킬을 쓰면 얼음이 폭발한다", "s": {"atkp": 35}, "fx": ["frost", "skillnova"]}},
	"choco": {"n": "용암 초코", 2: {"d": "치명타 확률 +12%, 공격이 적을 불태운다", "s": {"crit": 12}, "fx": ["burn"]}, 4: {"d": "공격력 +25%, 치명타 피해 +50%, 치명타가 폭발한다", "s": {"atkp": 25, "critd": 50}, "fx": ["critboom"]}},
	"honey": {"n": "꿀벌", 2: {"d": "공격 속도 +20%, 이동 속도 +8%", "s": {"aspd": 20, "mspd": 8}, "fx": []}, 4: {"d": "공격력 +35%, 0.9초마다 가까운 적에게 사탕을 쏜다", "s": {"atkp": 35}, "fx": ["pet"]}},
	"star": {"n": "별빛 마도사", 2: {"d": "스킬 피해 +25%, 치명타 확률 +10%", "s": {"skill": 25, "crit": 10}, "fx": []}, 4: {"d": "공격력 +40%, 1초마다 별똥별이 떨어진다", "s": {"atkp": 40}, "fx": ["meteor"]}},
	"cloud": {"n": "솜사탕 구름", 2: {"d": "이동 속도 +8%, 대시 회복 속도 +30%", "s": {"mspd": 8, "dashr": 30}, "fx": []}, 4: {"d": "공격력 +35%, 대시할 때마다 분신이 남아 함께 싸운다", "s": {"atkp": 35}, "fx": ["clone"]}},
	"crunch": {"n": "바삭 기사단", 2: {"d": "받는 피해 -15%, 생명력 +20%", "s": {"guard": 15, "hpp": 20}, "fx": []}, 4: {"d": "공격력 +35%, 적 12마리를 처치할 때마다 피해를 막아 주고, 맞으면 충격파가 터진다", "s": {"atkp": 35}, "fx": ["plate", "thorns"]}},
	"taro": {"n": "보라 타로", 2: {"d": "치명타 확률 +12%, 재사용 시간 -10%", "s": {"crit": 12, "cdr": 10}, "fx": []}, 4: {"d": "공격력 +45%, 5번째 타격마다 번개가 치고 처치하면 크림 유령이 솟는다", "s": {"atkp": 45}, "fx": ["chain", "souls"]}},
	"unicorn": {"n": "무지개 유니콘", 2: {"d": "모든 피해 +15%, 행운 +30%", "s": {"all": 15, "luck": 30}, "fx": []}, 4: {"d": "공격력 +55%, 쫓아가는 사탕이 쏟아지고 8초마다 다음 공격이 4배로 꽂힌다", "s": {"atkp": 55}, "fx": ["candy", "crusher"]}},
}
const SET_OWN := .35 # 유물이 나올 때 세트일 비율 (상점 제외)
const SET_ANY := [4, 5, 7, 8, 9] # 막을 가리지 않는 세트
const SET_COL := Color("17b3a0")
static func tint(it: Dictionary) -> Color: return SET_COL if it.u and UNIQ[it.u].has("set") else RCOL[it.r]
static func rank(it: Dictionary) -> String: return RAR[it.r] + (" 세트" if it.u and UNIQ[it.u].has("set") else "")
const SRC_KO := {"any": "어디서나", "boss1": "딸기 초원 보스 전용", "boss2": "빙수 설원 보스 전용", "boss3": "초코 화산 보스 전용", "boss4": "구름섬 보스 전용", "night": "숨은 보스 전용", "shop": "장비 뽑기 전용", "deep": "난이도 3 이상", "set1": "딸기 초원 세트", "set2": "빙수 설원 세트", "set3": "초코 화산 세트", "set6": "구름섬 세트", "set4": "난이도 2 세트", "set5": "난이도 3 세트", "set7": "난이도 4 세트", "set8": "난이도 5 세트", "set9": "난이도 7 세트", "ancient": "에픽 등급", "myth": "신화 등급", "origin": "태초 등급"}
static func src_ko(s: String) -> String: return BOSS_KO[s.substr(2)] + " 전용" if s.begins_with("b_") else "정예 " + FOE[s.substr(2)][0] + " 전용" if s.begins_with("e_") else SRC_KO[s]

const RELIC := Relics.ALL # 유물과 조합은 relics.gd에 있다
const COMBO := Relics.COMBO

# 무기: 타격마다 [전체 시간, 판정 시점, 배율, 거리, 부채꼴 각도]. 공격은 몸을 움직이지 않는다
const WEAPON := {
	"sword": {"hits": [[.27, .08, 1.46, 3.4, 2.4], [.27, .08, 1.46, 3.4, 2.4], [.4, .13, 3.0, 4.1, 3.8]], "push": 6.0},
	"great": {"hits": [[.46, .17, 2.06, 3.8, 2.5], [.46, .17, 2.06, 3.8, 2.5], [.66, .28, 4.1, 4.2, 2.8]], "push": 13.0},
	"bow": {"hits": [[.32, .1, 1.0, 16.0, 0.0], [.32, .1, 1.0, 16.0, 0.0], [.46, .16, 2.2, 18.0, 0.0]], "push": 4.0},
	"wand": {"hits": [[.36, .1, .95, 13.0, 0.0], [.36, .1, .95, 13.0, 0.0], [.52, .18, 1.6, 13.0, 0.0]], "push": 3.0},
	"dual": {"hits": [[.2, .05, .65, 2.7, 2.6], [.2, .05, .65, 2.7, 2.6], [.32, .09, 1.15, 3.1, 4.4]], "push": 4.0},
}

# 적: 이름, 생명력, 피해, 속도, 크기, 행동
# 무기 기술: 무기마다 다섯 가지 중 둘을 고른다. 처음 둘은 처음부터 안다
# k 무기, n 이름, d 설명, cd 재사용(초), lv 배우는 용사 레벨, at 나가는 때, mv 쓰는 동안의 움직임
const SKILL := {
	"spin": {"k": "sword", "n": "빙글빙글 베기", "d": "제자리에서 4번 돌며 둘레를 벤다. 번마다 공격력 115% 피해", "cd": 5.0, "lv": 1},
	"rush": {"k": "sword", "n": "사탕 돌진", "d": "무적으로 꿰뚫고 지나가며 360% 피해. 0.5초 기절", "cd": 7.0, "lv": 1},
	"gale": {"k": "sword", "n": "솜사탕 검기", "d": "멀리 나가는 검기 3줄기. 줄기마다 170% 피해, 모두 꿰뚫는다", "cd": 5.5, "lv": 3},
	"guard": {"k": "sword", "n": "설탕 방패", "d": "0.8초 동안 무적. 끝나면 240% 피해로 터지고, 공격을 막아 내면 520%로 받아친다", "cd": 7.0, "lv": 6},
	"flit": {"k": "sword", "n": "번개 디저트", "d": "가까운 적 6마리를 차례로 순간 이동하며 벤다. 번마다 210% 피해, 그동안 무적", "cd": 10.0, "lv": 10},
	"slam": {"k": "great", "n": "반죽 내려치기", "d": "앞쪽 넓은 땅에 460% 피해. 0.8초 기절", "cd": 6.0, "lv": 1, "at": .22},
	"leap": {"k": "great", "n": "폴짝 강타", "d": "적에게 뛰어들어 420% 피해. 0.6초 기절", "cd": 8.0, "lv": 1, "at": .22},
	"crack": {"k": "great", "n": "땅 가르기", "d": "앞으로 6번 줄지어 터진다. 번마다 300% 피해, 0.5초 기절", "cd": 7.0, "lv": 3, "at": .22},
	"shout": {"k": "great", "n": "든든한 함성", "d": "둘레의 적을 1.5초 기절시킨다. 생명력 8% 회복, 5초 동안 피해 +50%", "cd": 13.0, "lv": 6, "at": .15},
	"whirl": {"k": "great", "n": "꽈배기 팽이", "d": "걸어 다니며 11번 돈다. 번마다 95% 피해. 대시로 멈출 수 있다", "cd": 9.0, "lv": 10, "at": .15},
	"fan": {"k": "bow", "n": "부채 사격", "d": "앞으로 화살 9발. 발마다 115% 피해, 4마리까지 꿰뚫는다", "cd": 5.0, "lv": 1},
	"rain": {"k": "bow", "n": "사탕비", "d": "고른 자리에 10번 쏟아진다. 번마다 75% 피해, 적이 느려진다", "cd": 8.0, "lv": 1},
	"flip": {"k": "bow", "n": "공중제비 사격", "d": "뒤로 물러나며 화살 5발을 110% 피해로 쏜다. 있던 자리는 260% 피해로 터진다", "cd": 6.0, "lv": 3},
	"snipe": {"k": "bow", "n": "왕사탕 저격", "d": "줄지어 선 적을 모두 꿰뚫는 한 발. 700% 피해", "cd": 7.0, "lv": 6, "at": .3},
	"buddy": {"k": "bow", "n": "젤리 포수", "d": "7초 동안 함께 쏘는 젤리를 세운다. 발마다 62% 피해, 2마리까지", "cd": 9.0, "lv": 10},
	"roller": {"k": "wand", "n": "왕사탕 굴리기", "d": "커다란 사탕이 굴러가며 0.4초마다 130% 피해를 주고 밀어낸다. 끝에서 200% 피해로 터진다", "cd": 5.5, "lv": 1},
	"pop": {"k": "wand", "n": "톡톡 폭죽", "d": "고른 자리에서 폭죽이 3번 터진다. 번마다 170% 피해, 0.4초 기절", "cd": 6.5, "lv": 1},
	"hop": {"k": "wand", "n": "별빛 순간이동", "d": "움직이는 쪽으로 순간 이동한다. 떠난 자리와 닿은 자리가 200% 피해로 터진다", "cd": 5.5, "lv": 3},
	"beam": {"k": "wand", "n": "무지개 광선", "d": "1.3초 동안 앞을 꿰뚫는 광선을 쏜다. 12번, 번마다 75% 피해. 대시로 멈출 수 있다", "cd": 8.0, "lv": 6},
	"well": {"k": "wand", "n": "소용돌이 사탕", "d": "적을 2초 동안 한곳으로 빨아들이며 0.2초마다 70% 피해. 마지막에 250% 피해", "cd": 11.0, "lv": 10},
	"cross": {"k": "dual", "n": "엇갈려 베기", "d": "무적으로 앞을 가르며 2번 벤다. 번마다 170% 피해", "cd": 4.5, "lv": 1},
	"toss": {"k": "dual", "n": "단검 부메랑", "d": "단검 7자루를 던진다. 90% 피해로 모두 꿰뚫고, 돌아오며 한 번 더 벤다", "cd": 5.5, "lv": 1},
	"jam": {"k": "dual", "n": "딸기잼 바르기", "d": "6초 동안 기본 공격 피해 +40%, 벨 때마다 생명력 0.4% 회복", "cd": 12.0, "lv": 3},
	"shade": {"k": "dual", "n": "그림자 분신", "d": "분신 둘이 2.5초 동안 함께 싸운다. 번마다 120% 피해", "cd": 9.0, "lv": 6},
	"dance": {"k": "dual", "n": "사탕 칼춤", "d": "1.1초 동안 무적으로 빠르게 누비며 10번 벤다. 번마다 80% 피해", "cd": 10.0, "lv": 10, "mv": 1.25},
}
const ULT := { # 무기마다 하나
	"sword": {"n": "달콤한 난무", "d": "둘레를 9번 휩쓴다. 150%씩, 마지막은 500% 피해. 1.4초 무적"},
	"great": {"n": "하늘에서 케이크", "d": "커다란 케이크가 떨어져 1200% 피해. 2초 기절시키고 180%씩 3번 더 울린다"},
	"bow": {"n": "별사탕 유성우", "d": "적을 찾아 별사탕 30개가 쏟아진다. 개마다 85% 피해. 그동안 자유롭게 움직인다"},
	"wand": {"n": "무지개 마법진", "d": "무지개 빛줄기가 돌며 둘레를 14번 태운다. 100%씩, 마지막은 400% 피해. 그동안 자유롭게 움직인다"},
	"dual": {"n": "천 갈래 칼날", "d": "보이지 않는 칼날이 적을 20번 벤다. 100%씩, 마지막은 둘레 모두에게 450% 피해"},
}
const FOE := {
	"jelly": ["딸기 젤리", 13, 6, 5.2, .48, "swarm"], "cookie": ["쿠키 병사", 24, 9, 3.7, .55, "melee"], "mallow": ["마시멜로 사수", 18, 8, 3.0, .45, "shoot"], "donut": ["도넛 거인", 80, 15, 2.1, .95, "slam"],
	"pop": ["아이스바 강아지", 24, 10, 5.0, .6, "charge"], "cone": ["콘 사수", 20, 7, 3.0, .5, "fan"], "macaron": ["마카롱 마법사", 24, 11, 2.8, .5, "cast"], "waffle": ["와플 방패병", 80, 14, 2.6, .8, "slam"],
	"cup": ["컵케이크 요정", 26, 7, 3.4, .48, "heal"], "roll": ["롤케이크 구르미", 30, 10, 3.2, .6, "roll"], "boba": ["버블티 문어", 26, 11, 3.8, .52, "mine"], "mochi": ["찰떡 모찌", 40, 10, 3.4, .66, "split"],
	"wisp": ["시나몬 유령", 24, 13, 4.2, .5, "blink"], "fount": ["초코 분수", 62, 11, 0, .75, "spray"], "nest": ["간식 둥지", 170, 9, 0, 1.3, "nest"], "fake": ["젤라또 허상", 46, 9, 3.4, 1.0, "fan"],
	"starlet": ["별사탕 꼬마", 14, 7, 5.6, .45, "swarm"], "bunny": ["달토끼 병사", 25, 10, 4.0, .55, "leap"], "floaty": ["솜사탕 해파리", 21, 9, 2.8, .5, "shoot"], "thunder": ["천둥 구름빵", 82, 15, 2.4, .9, "slam"],
	"comet": ["별똥별 술사", 26, 11, 3.0, .5, "march"], "lamb": ["솜사탕 양", 34, 11, 4.4, .62, "charge"],
	"thief": ["황금 도둑", 150, 0, 6.4, .5, "thief"],
	"choco": ["초코 꼬마악마", 15, 7, 6.0, .42, "swarm"], "popping": ["톡톡 폭탄", 19, 18, 4.6, .5, "bomb"], "espresso": ["에스프레소 술사", 28, 12, 2.8, .52, "cast"], "brownie": ["브라우니 기사", 88, 17, 3.0, .85, "charge"],
	"ant": ["설탕 개미", 15, 8, 4.6, .46, "trick"], "bee": ["꿀벌 사탕", 17, 8, 5.4, .45, "trick"], "sprout": ["딸기 두더지싹", 26, 8, 0, .55, "trick"], "snail": ["크림 달팽이", 38, 10, 2.5, .6, "trick"],
	"ice": ["각얼음 미끄럼이", 30, 11, 0, .55, "trick"], "mirror": ["거울 양갱", 28, 9, 4.0, .52, "trick"], "igloo": ["빙수 이글루", 32, 8, 2.6, .75, "trick"], "bat": ["고드름 박쥐", 20, 10, 5.6, .45, "trick"],
	"chili": ["불고추 폭주족", 24, 10, 6.6, .48, "trick"], "smore": ["스모어 짝꿍", 32, 12, 4.4, .55, "trick"], "churro": ["츄러스 지렁이", 42, 12, 4.4, .55, "trick"], "volcano": ["뿜뿜 화산이", 50, 10, 2.4, .7, "trick"],
	"halo": ["별고리 유령", 26, 9, 3.6, .5, "trick"], "teddy": ["풍선 곰", 24, 12, 3.2, .58, "trick"], "wind": ["바람개비 새", 26, 0, 4.0, .5, "trick"], "ufo": ["솜사탕 접시", 28, 11, 3.6, .55, "trick"],
	"frog": ["푸딩 개구리", 28, 10, 2.6, .52, "trick"], "shroom": ["버섯 머핀", 32, 9, 2.4, .55, "trick"], "seal": ["빙수 물범", 32, 10, 3.0, .58, "trick"], "flake": ["눈꽃 요정", 20, 9, 3.4, .45, "trick"],
	"crab": ["크루아상 집게", 48, 13, 4.2, .68, "trick"], "candle": ["촛불 머시멜로", 26, 10, 2.8, .48, "trick"], "brolly": ["우산 요정", 26, 11, 3.6, .5, "trick"], "mouse": ["치즈 도둑쥐", 18, 9, 6.4, .42, "trick"],
	"antqueen": ["설탕 여왕개미", 68, 12, 3.4, .85, "trick"], "honeybear": ["꿀단지 곰", 80, 14, 2.8, .9, "trick"], "snowroll": ["눈덩이 다람쥐", 66, 12, 4.0, .8, "trick"], "blender": ["빙수기 대장", 78, 13, 2.6, .85, "trick"],
	"churroking": ["츄러스 용", 78, 14, 4.2, .85, "trick"], "oven": ["화덕 괴물", 86, 15, 2.2, 1.0, "trick"], "stargazer": ["별자리 마녀", 64, 12, 3.0, .75, "trick"], "drum": ["천둥북 너구리", 78, 13, 2.8, .9, "trick"],
	"toadking": ["푸딩 두꺼비 대왕", 82, 14, 2.4, .95, "trick"], "moose": ["빙하 무스 기사", 84, 15, 3.0, .9, "trick"], "scorpion": ["캐러멜 전갈", 76, 14, 3.6, .9, "trick"], "griffin": ["솜사탕 그리핀", 74, 13, 4.2, .9, "trick"],
}
const CHIEF := ["antqueen", "honeybear", "snowroll", "blender", "churroking", "oven", "stargazer", "drum", "toadking", "moose", "scorpion", "griffin"] # 정예로만 나온다
const TIP := { # 처음 만나면 띄우는 말
	"ant": "설탕 개미: 가로세로로 줄이 맞으면 들이받습니다. 비스듬히 서세요", "bee": "꿀벌 사탕: 둘레를 돌다 곧게 꽂힙니다. 옆으로 피하세요", "sprout": "딸기 두더지싹: 땅속에서는 안 맞습니다. 나왔을 때 치세요", "snail": "크림 달팽이: 지나간 크림을 밟으면 느려집니다",
	"ice": "각얼음 미끄럼이: 벽까지 미끄러지고, 깨진 자리가 잠시 뒤 터집니다", "mirror": "거울 양갱: 내 걸음을 거꾸로 따라 하며 한 발씩 쏩니다", "igloo": "빙수 이글루: 문이 닫혀 있으면 단단합니다. 문을 열 때 치세요", "bat": "고드름 박쥐: 머리 위로 오면 고드름이 떨어집니다",
	"chili": "불고추 폭주족: 지나간 자리가 뜨겁습니다", "smore": "스모어 짝꿍: 둘 사이의 뜨거운 끈을 피하세요. 하나가 쓰러지면 울컥합니다", "churro": "츄러스 지렁이: 마디를 때려도 아파합니다", "volcano": "뿜뿜 화산이: 다 뿜고 지쳤을 때 더 아파합니다",
	"halo": "별고리 유령: 둘레의 별을 한꺼번에 던집니다", "teddy": "풍선 곰: 때리면 멀리 튕기고, 쓰러진 자리가 잠시 뒤 터집니다", "wind": "바람개비 새: 바람으로 밀고 당깁니다. 먼저 잡으세요", "ufo": "솜사탕 접시: 십자 빛줄기를 쏩니다. 대각선으로 피하세요",
	"frog": "푸딩 개구리: 표시된 자리로 뛰어내립니다. 내려앉은 뒤가 기회입니다", "shroom": "버섯 머핀: 가까이 가면 포자를 뿜습니다. 포자 밭에서는 느려집니다", "seal": "빙수 물범: 벽에 튕기는 눈공을 굴립니다", "flake": "눈꽃 요정: 바닥에 보이는 길로 얼음 바늘 셋을 쏩니다",
	"crab": "크루아상 집게: 옆으로 걸으며 집게를 두 번 휘두릅니다. 한 번 피하고 안심하지 마세요", "candle": "촛불 머시멜로: 발밑에 불씨를 던집니다. 계속 움직이세요", "brolly": "우산 요정: 우산을 펴면 단단합니다. 우산을 접고 날아든 뒤에 치세요", "mouse": "치즈 도둑쥐: 한 번 찌르고 달아납니다",
	"toadking": "뛰어내린 자리에서 물결이 퍼진다", "moose": "돌진이 끝나면 잠깐 빈틈이 생긴다", "scorpion": "꼬리는 발밑을 노린다. 계속 움직여라", "griffin": "날아든 자리에 깃털이 남는다",
	"antqueen": "일개미를 부르고 벽에서 꺾어 들이받는다", "honeybear": "꿀에 발이 묶이지 않게", "snowroll": "눈덩이는 구를수록 커진다", "blender": "빨아들이면 반대쪽으로 뛰어라", "churroking": "세 번 연달아 덮친다. 몸통도 때릴 수 있다", "oven": "불길이 한쪽에서 쓸고 온다", "stargazer": "별자리를 잇는 선이 차례로 터진다", "drum": "북소리는 안에서 밖으로 퍼진다"}
const DYE := { # 이따금 섞이는 색다른 잡몹: 빛깔, 생명력, 크기, 빠르기
	"gold": [Color(1.5, 1.25, .45), 1.6, 1.0, 1.15], "giant": [Color(.8, .72, 1.1), 2.6, 1.35, .8], "mini": [Color(.75, 1.3, .8), .55, .72, 1.4], "burst": [Color(.6, .95, 1.6), 1.2, 1.0, 1.0], "sticky": [Color(1.05, .85, .5), 1.3, 1.1, .95]}
const DYE_ODDS := .06
# 지역. 앞의 셋이 기본이고, 4번째 구름섬은 막 하나를 대신해서 나온다. 마지막은 숨은 보스의 방
const ACT := [
	{"n": "딸기 크림 초원", "foes": ["jelly", "cookie", "mallow", "donut", "roll", "cup"], "more": ["ant", "bee", "sprout", "snail", "frog", "shroom"], "chief": ["antqueen", "honeybear", "toadking"], "small": ["jelly", "cookie"], "boss": ["cake", "mole", "pancake", "queenbee", "toast", "rex"], "song": "meadow", "say": "소풍 나온 디저트들이 깨어났다. 배고픈 건 이제 그쪽이다"},
	{"n": "민트 빙수 설원", "foes": ["pop", "cone", "macaron", "waffle", "mochi", "boba"], "more": ["ice", "mirror", "igloo", "bat", "seal", "flake"], "chief": ["snowroll", "blender", "moose"], "small": ["pop", "cone"], "boss": ["sundae", "gelato", "snowman", "penguin", "yeti", "harp"], "song": "snow", "say": "한 입 먹으면 머리가 띵, 두 입 먹으면 꽁꽁. 이곳 주인은 녹는 걸 싫어한다"},
	{"n": "초코 용암 화산", "foes": ["choco", "popping", "espresso", "brownie", "wisp", "fount"], "more": ["chili", "smore", "churro", "volcano", "crab", "candle"], "chief": ["churroking", "oven", "scorpion"], "small": ["choco", "popping"], "boss": ["dragon", "fondue", "golem", "pepper", "train", "kraken"], "song": "volcano", "say": "모든 초콜릿이 끓어오르는 곳. 공기까지 카카오 99%다"},
	{"n": "별사탕 구름섬", "foes": ["starlet", "bunny", "floaty", "thunder", "comet", "lamb"], "more": ["halo", "teddy", "wind", "ufo", "brolly", "mouse"], "chief": ["stargazer", "drum", "griffin"], "small": ["starlet", "bunny"], "boss": ["moon", "whale", "eclair", "clown", "genie", "ballet"], "song": "sky", "say": "솜사탕 구름 위에 별사탕이 쏟아진다. 발밑은 폭신하지만 떨어지면 끝이다"},
	{"n": "달빛 주방", "foes": ["starlet", "comet", "floaty", "thunder", "wisp", "bunny"], "more": ["halo", "mirror", "churro", "ufo", "brolly", "candle"], "chief": ["stargazer", "oven", "griffin"], "small": ["starlet", "choco"], "boss": ["night"], "song": "night", "say": "모두가 잠든 밤, 아무도 모르는 주방에 불이 켜졌다. 초대장은 달빛 조각 셋"},
]
const BOSS := {"cake": [2000, 19, 3.4, 1.5], "sundae": [2700, 18, 4.2, 1.35], "dragon": [4100, 23, 3.2, 1.7],
	"mole": [1900, 18, 3.8, 1.5], "gelato": [2350, 17, 3.6, 1.2], "fondue": [3900, 21, 2.6, 1.8],
	"moon": [2000, 18, 4.0, 1.4], "whale": [2150, 18, 3.4, 1.8], "night": [8200, 23, 4.0, 1.35],
	"pancake": [2050, 18, 3.6, 1.6], "queenbee": [1800, 17, 4.6, 1.3], "toast": [1950, 18, 2.6, 1.5], "rex": [2100, 20, 4.4, 1.6], "snowman": [2600, 18, 3.0, 1.6], "penguin": [2400, 18, 4.4, 1.35], "yeti": [2850, 21, 3.4, 1.7], "harp": [2300, 18, 3.4, 1.3], "golem": [4300, 23, 2.2, 1.8], "pepper": [3800, 22, 3.6, 1.4], "train": [4000, 24, 3.0, 1.7], "kraken": [4100, 21, 2.0, 1.8], "eclair": [2050, 19, 5.0, 1.4], "clown": [1950, 17, 4.0, 1.35], "genie": [2050, 18, 3.6, 1.45], "ballet": [1900, 18, 4.2, 1.25]} # 생명력, 피해, 속도, 크기
const BOSS_KO := {"cake": "케이크 대왕", "sundae": "빙수 여왕", "dragon": "초코 드래곤", "mole": "타르트 두더지 대장", "gelato": "젤라또 마술사", "fondue": "퐁듀 마녀", "moon": "달토끼 떡방아 장군", "whale": "솜사탕 고래", "night": "밤의 파티셰",
	"pancake": "팬케이크 스모왕", "queenbee": "꿀벌 여왕", "toast": "토스트 발사대", "rex": "딸기 티라노", "snowman": "눈사람 삼형제", "penguin": "펭귄 제독", "yeti": "빙수 예티", "harp": "얼음 하프 요정", "golem": "브라우니 골렘", "pepper": "고추 마왕", "train": "초코 기관차", "kraken": "먹물 초코 크라켄", "eclair": "에클레어 천둥새", "clown": "별사탕 광대", "genie": "소다 지니", "ballet": "태엽 발레리나"}
const BOSS_SAY := {"cake": "포크가 쫓아온다. 멈추지 말 것", "sundae": "세 번 돌진한다. 옆으로 비켜라", "dragon": "바닥 절반이 무너진다. 반대편으로", "mole": "땅속에서 발밑을 노린다", "gelato": "허상에 속지 말 것. 진짜는 하나", "fondue": "바닥에 고인 치즈는 밟지 말 것", "moon": "온 바닥이 붉어지면 달빛 원 안으로", "whale": "숨을 들이마시면 반대로 달려라", "night": "달이 셋 뜬다. 빛을 따라 옮겨 다닐 것",
	"pancake": "엉덩방아를 찧으면 파도가 퍼진다. 틈으로 빠져나가라", "queenbee": "벌집 모양으로 쏟아지는 침 사이를 누벼라", "toast": "그림자가 보이면 식빵이 떨어진다", "rex": "벽에 부딪히게 만들면 한동안 어지러워한다", "snowman": "몸이 깨질 때마다 더 빨라진다", "penguin": "배로 미끄러지며 벽마다 튕긴다", "yeti": "주먹이 닿은 곳에서 얼음 기둥이 줄지어 솟는다", "harp": "줄이 울리는 차례대로 빛줄기가 지나간다", "golem": "떨어져 나간 주먹도 다시 돌아온다", "pepper": "불길이 한 바퀴 돈다. 같이 돌아라", "train": "기적이 울리면 선로에서 비켜라", "kraken": "바닥에서 다리가 솟는다. 먹물은 밟지 말 것", "eclair": "번개가 친 자리는 한 번 더 친다", "clown": "공이 튀는 차례를 세어라", "genie": "거품은 천천히, 병뚜껑은 빠르게", "ballet": "시곗바늘처럼 도는 빛을 따라 걸어라"}
const RIG := { # 보스 무대의 장치: 그림, 이름표
	"cake": ["candle", "촛대를 때리면 대왕에게 불이 붙는다"], "mole": ["gong", "징을 때리면 땅속에서도 튀어나온다"],
	"sundae": ["icicle", "고드름을 깨면 여왕이 느려진다"], "gelato": ["mirror", "거울을 때리면 허상과 탄이 사라진다"],
	"dragon": ["milk", "우유병을 때리면 바닥이 식고 기운이 난다"], "fondue": ["icebox", "얼음통을 때리면 뜨거운 치즈가 굳는다"],
	"moon": ["mortar", "절구를 때리면 장군의 발에 떡이 달라붙는다"], "whale": ["pinwheel", "바람개비를 때리면 고래가 빙글빙글 돈다"],
	"night": ["starlamp", "별 등불을 때리면 어둠과 탄이 걷힌다"],
	"pancake": ["syrup", "시럽통을 때리면 스모왕이 미끄러져 넘어진다"],
	"queenbee": ["smoker", "연기통을 때리면 벌 떼가 잠든다"],
	"toast": ["plug", "콘센트를 때리면 기계가 잠깐 꺼진다"],
	"rex": ["basket", "과일 바구니를 때리면 티라노가 정신이 팔린다"],
	"snowman": ["stove", "난로를 때리면 눈사람이 녹아 더 아파한다"],
	"penguin": ["fishbox", "생선 상자를 때리면 제독이 생선을 먹으러 간다"],
	"yeti": ["bonfire", "모닥불을 때리면 예티의 털이 그을린다"],
	"harp": ["prism", "프리즘을 때리면 빛이 요정에게 되돌아간다"],
	"golem": ["valve", "우유 밸브를 때리면 골렘이 눅눅해진다"],
	"pepper": ["yogurt", "요거트를 때리면 마왕의 매운 불이 꺼진다"],
	"train": ["switch", "선로 전환기를 때리면 기관차가 탈선한다"],
	"kraken": ["harpoon", "작살을 때리면 크라켄이 꼼짝 못 한다"],
	"eclair": ["rod", "피뢰침을 때리면 번개가 천둥새에게 떨어진다"],
	"clown": ["balloon", "풍선을 터뜨리면 광대가 깜짝 놀라 주저앉는다"],
	"genie": ["cork", "병마개를 때리면 지니가 병으로 빨려 들어간다"],
	"ballet": ["key", "태엽을 때리면 거꾸로 감겨 멈춰 선다"]}
const SKY := 3             # 구름섬
const NIGHT := 4           # 달빛 주방
const SKY_HP := [1.0, 1.32, 1.95] # 구름섬 보스는 어느 막에 나오느냐로 세기가 정해진다
const SKY_ODDS := .6       # 구름섬이 막 하나를 대신할 확률
const MOON := 2            # 달빛 조각을 이만큼 모으면 달빛 주방이 열린다
static func land(run: Dictionary, a := -1) -> int: # 그 막이 어느 지역인가
	if run.get("secret", false) and a < 0: return NIGHT
	var i: int = run.act if a < 0 else a
	return int(run.get("land", [0, 1, 2])[i])
static func here(run: Dictionary, a := -1) -> Dictionary: return ACT[land(run, a)]
static func boss(run: Dictionary, a := -1) -> String: # 이번 판에서 그 막을 지키는 보스
	var i: int = run.act if a < 0 else a
	var l: Array = here(run, a).boss
	return l[int(run.get("boss", [0, 0, 0])[i]) % l.size()] # 달빛 주방에는 하나뿐이다
const ELITE := {"swift": "신속", "volatile": "폭발", "shield": "보호막", "vampire": "흡혈", "storm": "번개"}
# 적은 단단하기보다 아프다: 싸움은 짧게, 대신 맞으면 크게 잃는다. 막이 갈수록 가파르다
const ACT_HP := [1.3, 3.5, 8.0]
const ACT_DMG := [1.85, 5.7, 13.5]
const MOB_HP := 1.0      # 떼로 나오는 적의 생명력 보정
const MOB_DMG := 1.5      # 떼로 나오는 적의 피해 보정
const ELITE_HP := 7.2     # 정예는 잡몹의 몇 배인가
const ELITE_DMG := 1.45
const HORDE_HP := .7     # 소굴의 적은 약하고 많다
# 난이도가 하나 오를 때의 배수. 1에서 2가 가장 크고, 그 뒤로는 조금씩 완만해진다
const STEP_HP := [3.0, 1.6, 1.45, 1.36, 1.3, 1.26, 1.23, 1.2, 1.18]
const STEP_DMG := [2.5, 1.42, 1.33, 1.27, 1.23, 1.2, 1.18, 1.16, 1.15]
const FRESH := [1.05, 1.04]   # 난이도 1의 생명력, 공격력. 봇이 잘하면 둘째 판, 서툴면 셋째 판쯤 처음 깬다
const FAR_HP := 1.1  # 난이도 10 너머
const FAR_DMG := 1.072
const TIER_RULE := {2: "정예가 더 자주 나온다", 3: "적의 공격이 빨라진다", 4: "보스가 처음부터 모든 공격을 쓴다", 6: "정예의 특성이 하나 늘어난다", 7: "화난 보스가 부하를 부른다",
	10: "적의 공격이 한층 더 빨라진다", 11: "방마다 정예가 하나 더 나온다", 15: "정예의 특성이 하나 더 늘어난다", 20: "적의 공격이 더더욱 빨라진다"} # 적이 강해지는 것뿐이다
const RATE := [.88, .98, 1.08, 1.18] # 적이 공격하는 빠르기: 처음, 난이도 3, 10, 20부터
const TOKEN := 1 # 한꺼번에 덤비는 적의 수에 더한다
const GRAZE := 1.3       # 아슬아슬하게 피하면 줄어드는 스킬 재사용 시간

const BOSS_HP := [1.68, 2.16, 2.4, 2.64, 2.64, 2.64] # 두 모습을 모두 거치는 만큼. 보스 생명력에만 곱한다. 난이도 1부터
const BOSS_ACT := [1.3, 1.0, .65, .4] # 막마다의 몫: 1막은 싱겁지 않게, 3막과 숨은 막은 늘어지지 않게
const BOSS_NEW := [.85, .95, .85, .6]  # 난이도 1은 맨몸으로 만나는 첫 보스가 가장 버겁다
static func boss_hp(run: Dictionary) -> float:
	var tier: int = run.tier
	var fade := clampf(1.0 - .02 * (tier - 6), .6, 1.0) # 깊은 난이도는 적 자체가 단단해서 덜 얹어도 싸움 길이가 같다
	return BOSS_HP[mini(tier, BOSS_HP.size()) - 1] * fade * (BOSS_ACT if tier > 1 else BOSS_NEW)[3 if run.get("secret", false) else run.act]
const TURN := [.5] # 생명력이 이만큼 남으면 반드시 마지막 모습으로 바뀐다
const TURN_T := 1.7      # 바뀌는 동안은 다치지 않는다(초)
const ROOMS := 3         # 막마다 보스 앞의 방 수
const ROOM_KO := {"fight": "전투", "elite": "정예", "shop": "상점", "chest": "보물", "spring": "샘", "horde": "소굴", "boss": "보스",
	"hold": "버티기", "thief": "황금 도둑", "trap": "함정", "event": "수상한 만남", "quarry": "강화석 광산", "dark": "깜깜한 창고", "rush": "빨리 먹기 대회", "wheel": "유물 돌림판"}
const ROOM_GIFT := {"fight": "유물", "elite": "좋은 유물 + 장비", "shop": "유물 · 간식 · 강화석", "chest": "장비 + 골드 + 유물", "spring": "생명력 회복 + 유물", "horde": "적 떼 · 좋은 유물", "boss": "전리품 확정",
	"hold": "%d초 버티면 좋은 유물" % HOLD, "thief": "잡으면 골드 + 장비", "trap": "굴러오는 사탕 · 장비", "event": "유물 + 뜻밖의 선택", "quarry": "수정을 캐면 강화석 + 유물", "dark": "앞이 안 보인다 · 좋은 유물", "rush": "%d마리 먹으면 좋은 유물 + 장비" % RUSH_N, "wheel": "돌리면 유물 + 덤"}
const ROOM_W := {"fight": 30, "elite": 22, "shop": 12, "chest": 7, "spring": 6, "horde": 12, "hold": 11, "thief": 11, "trap": 11, "event": 15, "quarry": 12, "dark": 11, "rush": 11, "wheel": 7}
const FIGHTS := ["fight", "elite", "horde", "boss", "hold", "thief", "trap", "quarry", "dark", "rush"] # 싸우는 방
const MUST := ["chest", "event", "wheel", "spring"] # 열거나 돌리거나 골라야 다음 문이 열린다
const CALM := ["shop", "chest", "spring", "event", "wheel"] # 쉬어 가는 방
const GOOD_ROOMS := ["elite", "horde", "hold", "dark"] # 끝나면 좋은 유물
const HOLD := 25          # 버티기 시간(초)
const THIEF := 22         # 도둑이 달아나기까지
const RUSH := 30          # 빨리 먹기 대회의 시간(초)
const RUSH_N := 55        # 그 안에 잡아야 하는 수
const SIGHT := 5.6        # 깜깜한 창고에서 보이는 거리
# 유물 돌림판: 어느 칸이든 유물이 나오고, 칸마다 덤이 다르다 [이름, 그림, 나올 무게, 빛깔, 얻는 것, 덤 그림]
const WHEEL := [["유물", "u_relic", 20, "6cb4ff", {"relic": "room"}, ""], ["유물 + 골드", "u_relic", 16, "ffc850", {"relic": "room", "gold": 90}, "u_gold"], ["좋은 유물", "r_crown", 18, "b080f7", {"relic": "elite"}, ""], ["유물 + 강화석", "u_relic", 16, "5cd8e0", {"relic": "room", "stone": 60}, "u_stone"],
	["유물 + 회복", "u_relic", 12, "ff8a9a", {"relic": "room", "heal": .5}, "u_heart"], ["유물 + 장비", "u_relic", 9, "ffa040", {"relic": "room", "item": "chest"}, "u_chest"], ["유물 2개", "u_relic", 6, "7ad86a", {"relic": "room", "twice": 1}, "u_relic"], ["최고의 유물", "r_o_star", 3, "ff6ab0", {"relic": "boss"}, ""]]

# 방을 깰 때마다 얻는 경험. 쓰러져도 남는다
const GAIN := {"fight": 50, "elite": 100, "horde": 120, "hold": 120, "thief": 100, "trap": 100, "event": 50, "quarry": 100, "dark": 110, "rush": 110, "wheel": 40, "chest": 40, "spring": 40, "shop": 40, "boss": 240}
const WARE := {
	"snack": {"n": "솜사탕 컵케이크", "ic": "u_snack", "d": "먹는 즉시 생명력 %d%% 회복", "cost": 60.0},
	"parfait": {"n": "생크림 파르페", "ic": "u_parfait", "d": "생명력을 가득 채운다", "cost": 170.0},
	"spicy": {"n": "매운 사탕", "ic": "u_k_hand", "d": "이번 모험 동안 공격력 +8%", "cost": 95.0, "mod": {"atkp": 8}},
	"rice": {"n": "든든 주먹밥", "ic": "u_k_rice", "d": "이번 모험 동안 최대 생명력 +12%", "cost": 90.0, "mod": {"hpp": 12}},
	"clover": {"n": "네잎클로버 젤리", "ic": "u_k_dough", "d": "이번 모험 동안 행운 +25%", "cost": 85.0, "mod": {"luck": 25}},
	"wing": {"n": "날개 마카롱", "ic": "u_k_step", "d": "이번 모험 동안 이동 속도 +6%, 대시 회복 속도 +15%", "cost": 75.0, "mod": {"mspd": 6, "dashr": 15}},
	"lens": {"n": "돋보기 사탕", "ic": "r_knife", "d": "이번 모험 동안 치명타 확률 +6%, 치명타 피해 +15%", "cost": 100.0, "mod": {"crit": 6, "critd": 15}},
	"dice": {"n": "유물 주사위", "ic": "u_k_taste", "d": "유물 다시 뽑기 +2번", "cost": 100.0},
	"stone": {"n": "강화석 100개", "ic": "u_stone", "d": "장비를 강화할 때 쓴다. 등급이 높고 단계가 오를수록 많이 든다", "cost": 400.0, "give": 100},
	"stones": {"n": "강화석 1,000개", "ic": "u_stones", "d": "장비를 강화할 때 쓴다. 한꺼번에 사서 조금 싸다", "cost": 3600.0, "give": 1000},
	"scroll": {"n": "파괴방지 주문서", "ic": "u_scroll", "d": "강화할 때 함께 쓰면 부서지지 않는다. 성공하든 실패하든 한 장이 사라진다", "cost": 5000.0},
	"egg": {"n": "펫의 알", "ic": "egg0", "d": "장비 창의 펫에서 깨우면 새 친구가 나온다", "cost": 2100.0},
	"pack": {"n": "유물 도시락", "ic": "u_k_lunch", "d": "다음 모험을 영웅 이상 유물 1개와 함께 시작한다", "cost": 420.0},
	"cookie": {"n": "경험치 쿠키", "ic": "u_cookie", "d": "먹으면 경험 %d을 얻는다", "cost": 240.0},
}
static func cookie(tier: int) -> int: return roundi(300 * lesson(tier)) # 경험치 쿠키 하나
const TREATS := ["spicy", "rice", "clover", "wing", "lens", "dice", "parfait"] # 떠돌이 가게가 골라 오는 것
# 수상한 만남: 말, 그림, 고를 것들 [단추, 설명, 치르는 것, 얻는 것]
const EVENT := {
	"fairy": {"n": "배고픈 요정", "say": "반짝이는 거 있어? 주면 나도 좋은 거 줄게!", "o": [["골드를 준다", "모은 골드의 절반을 주고 좋은 유물 1개를 고른다", {"gold": .5}, {"relic": "elite"}]]},
	"oven": {"n": "펄펄 끓는 오븐", "say": "뜨거운 오븐 안에서 무언가 반짝인다.", "o": [["손을 넣는다", "생명력 25%를 잃고 장비 1개를 얻는다", {"hp": .25}, {"item": "chest"}], ["불을 쬔다", "이번 판 동안 공격력 +10%, 생명력 -8%", {}, {"mod": {"atkp": 10, "hpp": -8}}]]},
	"twins": {"n": "쌍둥이 상자", "say": "하나는 선물, 하나는 장난이래. 어느 쪽일까?", "o": [["왼쪽 상자", "절반은 장비 1개, 절반은 정예와 싸운다", {}, {"flip": 1}], ["오른쪽 상자", "절반은 장비 1개, 절반은 정예와 싸운다", {}, {"flip": 1}]]},
	"trader": {"n": "유물 수집가", "say": "그 유물, 내 것과 바꾸지 않을래? 더 좋은 거야!", "o": [["바꾼다", "가장 낮은 등급의 유물 1개를 한 등급 높은 것으로 바꾼다", {"swap": 1}, {}]]},
	"cake": {"n": "정체 모를 케이크", "say": "아무도 없는 식탁에 케이크 한 조각. 냄새는 좋다.", "o": [["한입에 먹는다", "생명력 +12%를 이번 판 동안 얻는다. 대신 이동 속도 -6%", {}, {"mod": {"hpp": 12, "mspd": -6}}], ["조금만 먹는다", "생명력 25%를 회복한다", {}, {"heal": .25}]]},
	"duel": {"n": "결투장", "say": "한판 붙자! 이기면 내 보물을 주지!", "o": [["받아들인다", "정예 둘과 싸운다. 이기면 좋은 유물과 장비를 얻는다", {}, {"duel": 2}]]},
	"lost": {"n": "길 잃은 꼬마 젤리", "say": "집에 가는 길을 잃어버렸어요...", "o": [["간식을 나눠 준다", "간식값으로 모은 골드의 30%를 주고 경험 300을 얻는다", {"gold": .3}, {"xp": 300}], ["길을 알려 준다", "경험 120을 얻는다", {}, {"xp": 120}]]},
	"peddler": {"n": "떠돌이 대장장이", "say": "수레가 무거워 죽겠네. 돌 좀 사 가게!", "o": [["강화석을 산다", "모은 골드의 30%를 주고 강화석 60개를 얻는다", {"gold": .3}, {"stone": 60}], ["수레를 민다", "생명력 15%를 잃고 강화석 35개를 얻는다", {"hp": .15}, {"stone": 35}]]},
	"coin": {"n": "동전 던지기 여우", "say": "앞면이면 두 배! 뒷면이면 내 거. 어때?", "o": [["건다", "모은 골드의 절반을 건다. 절반의 확률로 두 배가 되어 돌아온다", {"gold": .5}, {"coin": 1}], ["구경만 한다", "경험 80을 얻는다", {}, {"xp": 80}]]},
	"well": {"n": "소원의 샘", "say": "동전을 던지면 무언가 하나는 들어준대.", "o": [["동전을 던진다", "모은 골드의 20%를 던진다. 생명력 50%, 경험 300, 강화석 50개 가운데 하나", {"gold": .2}, {"wish": 1}]]},
	"statue": {"n": "설탕 석상", "say": "석상의 두 눈이 천천히 이쪽을 본다.", "o": [["검을 만진다", "이번 모험 동안 공격력 +16%, 받는 피해 +8%", {}, {"mod": {"atkp": 16, "guard": -8}}], ["방패를 만진다", "이번 모험 동안 최대 생명력 +18%, 공격 속도 -6%", {}, {"mod": {"hpp": 18, "aspd": -6}}]]},
	"brood": {"n": "버려진 둥지", "say": "식어 가는 알이 하나 놓여 있다.", "o": [["품어 준다", "생명력 20%를 잃는다. 30% 확률로 펫의 알을 얻는다", {"hp": .2}, {"egg": .3}], ["깃털을 줍는다", "이번 모험 동안 이동 속도 +5%, 대시 회복 속도 +12%", {}, {"mod": {"mspd": 5, "dashr": 12}}]]},
	"library": {"n": "부엉이의 요리책", "say": "부엉. 한 쪽만 읽고 가도 좋네.", "o": [["모험 이야기를 읽는다", "경험 200을 얻는다", {}, {"xp": 200}], ["비법을 베껴 쓴다", "유물 다시 뽑기 +2번", {}, {"again": 2}]]},
	"melter": {"n": "녹이는 너구리", "say": "쓸모없는 유물 있지? 녹이면 좋은 돌이 나와.", "o": [["녹인다", "가장 낮은 등급의 유물 1개를 강화석 80개로 바꾼다", {"lose": 1}, {"stone": 80}]]},
}

# +n에서 +n+1로 갈 때 [성공, 파괴] %. 나머지는 실패(그대로). +5부터 아주 작게 부서지기 시작해 점점 커진다
const PLUS := [[95, 0], [95, 0], [90, 0], [90, 0], [85, 0], [85, .5], [80, 1], [70, 1.5], [60, 2], [50, 3],
	[45, 4], [40, 5], [35, 6], [30, 7.5], [27, 9], [24, 11], [21, 13], [18, 15], [15, 18], [12, 22]]
const PLUS_COST := 1.5 # 한 단계마다 강화석이 이만큼 곱해진다
const STONE := [10.0, 15.0, 22.0, 34.0, 50.0, 70.0, 100.0, 145.0, 205.0, 300.0] # 등급마다 한 번 두드리는 데 드는 강화석
# 분해: F급에서 나오는 강화석. 랭크가 하나 오르면 세 배라, 셋을 합성한 것과 셋을 따로 분해한 것이 똑같다
const MELT := [1, 2, 4, 8, 16, 26, 42, 68, 110, 180]
const BACK := .7 # 강화하는 데 보통 드는 강화석을 분해할 때 이만큼 돌려준다
const STONE_DROP := {"elite": 8.0, "chest": 20.0, "boss": 40.0} # 떨어지는 강화석. 막이 깊을수록 조금 더
static func stones(src: String, run: Dictionary) -> int: # 이번에 떨어질 강화석. 소수는 확률로 올린다
	var x: float = STONE_DROP[src] * (1 + .25 * run.act) * gold_up(run.tier)
	return int(x) + int(randf() < fmod(x, 1))
static func plus(n: int) -> float: return 1.0 + .08 * mini(n, 10) + .11 * clampi(n - 10, 0, 5) + .15 * maxi(n - 15, 0) # 기본 능력치 배수
static func plus_col(n: int) -> Color: return Color("ffe070") if n < 10 else Color("ffb040") if n < 15 else Color("ff9cf0") if n < 20 else Color("a8fff4")
const SIP := [.012, .03] # 처치·베기로 되찾는 생명력은 1초에 이만큼, 한꺼번에는 이만큼까지
const FEAST := .006
const PRICE := [30, 70, 160, 300, 480, 850, 1500, 2800, 4400, 7000]

# 난이도가 오르면 적이 강해지고, 아래 셋이 아주 조금씩 는다. 그 밖에는 아무것도 달라지지 않는다
const DROP_UP := .015 # 장비가 떨어질 확률
const GOLD_UP := .02  # 골드
const XP_UP := .02    # 경험
static func drops_up(tier: int) -> float: return 1 + DROP_UP * (tier - 1)
static func gold_up(tier: int) -> float: return 1 + GOLD_UP * (tier - 1)
static func rich(run: Dictionary) -> float: return gold_up(run.tier) # 이 모험의 골드 배수
# 난이도에는 끝이 없다. 장비에는 레벨이 없으니 적이 자라는 만큼을 레벨, 랭크와 등급, 강화, 숙련으로 따라잡는다 (tests/farm.gd로 잰다)
static func tier_hp(tier: int) -> float: return climb(tier, STEP_HP, FAR_HP) * FRESH[0]
static func tier_dmg(tier: int) -> float: return climb(tier, STEP_DMG, FAR_DMG) * FRESH[1]
const ADVISE := 1500.0 # 난이도 1의 권장 전투력. 이만하면 대충 움직여도 힘으로 밀고 나간다 (봇으로 잰 값)
static func advised(tier: int) -> int: # 적의 생명력과 공격력이 함께 오른 만큼
	var x := ADVISE * pow(tier_hp(tier) / tier_hp(1), .6) * pow(tier_dmg(tier) / tier_dmg(1), .4)
	var z := pow(10, floorf(log(x) / log(10)) - 1)
	return int(roundf(x / z) * z)
static func climb(tier: int, up: Array, far: float) -> float:
	var x := 1.0
	for i in mini(tier - 1, up.size()): x *= up[i]
	return x * pow(far, maxi(0, tier - 1 - up.size()))
static func foe_hp(tier: int, act: int) -> float: return ACT_HP[act] * tier_hp(tier)
static func foe_dmg(tier: int, act: int) -> float: return ACT_DMG[act] * tier_dmg(tier)
static func rooms(_run: Dictionary) -> int: return ROOMS
static func hp(run: Dictionary) -> float: return foe_hp(run.tier, run.act)
static func dmg(run: Dictionary) -> float: return foe_dmg(run.tier, run.act)
static func where(run: Dictionary) -> String: return "숨은 막" if run.get("secret", false) else "%d막" % (run.act + 1)

static func pairs(id: String) -> Array: return COMBO.keys().filter(func(k): return id in COMBO[k].r) # 이 유물이 든 조합

static func page(it: Dictionary) -> String: return it.u if it.u else (it.kind if it.slot == "weapon" else it.slot) + str(mini(it.r, 2)) + LOOK[it.get("x", 0)] # 도감의 자리이자 그림 이름
static func fx_name(k: String) -> String: # 이 효과를 주는 것의 이름
	if k.begins_with("own:"): return Own.GIFT[k.substr(4)][0]
	for l in [UNIQ, RELIC, COMBO]: for i in l: if k in powers(l[i]): return l[i].n
	for s in SETS: for n in [2, 4]: if k in SETS[s][n].get("fx", []): return "%s %d세트" % [SETS[s].n, n]
	for l in [COSTUME, PET]: for i in l: if k in powers(l[i]): return l[i].n
	return "특수 효과"
static func powers(o: Dictionary) -> Array: # 효과 이름들
	var l := []
	for k in ["fx", "fx2"]: if o.has(k): l.append_array(o[k] if o[k] is Array else [o[k]])
	return l

# 용사 칭호: 마을 명예의 전당에서 고른다. 겉모습은 장비가 정하고 칭호는 힘만 준다. s 능력치, fx 효과, how 얻는 법, need [기록, 수], ic 그림
const COSTUME := {
	"chef": {"n": "줍줍 초보 용사", "ic": "i_sword0", "d": "골드 획득 +10%", "s": {"gold": 10}, "how": "처음부터", "need": ["", 0]},
	"berry": {"n": "딸기밭 해결사", "ic": "r_jam", "d": "최대 생명력 +18%, 처치하면 생명력 0.15% 회복", "s": {"hpp": 18, "kill": .15}, "how": "1막 보스 물리치기", "need": ["boss0", 1]},
	"penguin": {"n": "빙수 정복자", "ic": "r_ice", "d": "재사용 시간 -12%, 대시 회복 속도 +25%", "s": {"cdr": 12, "dashr": 25}, "how": "2막 보스 물리치기", "need": ["boss1", 1]},
	"dragon": {"n": "용암을 건넌 자", "ic": "r_lava", "d": "공격이 적을 불태운다. 공격력 +12%", "s": {"atkp": 12}, "fx": "burn", "how": "3막 보스 물리치기", "need": ["boss2", 1]},
	"rabbit": {"n": "천 마리의 용사", "ic": "u_fight", "d": "공격 속도 +15%, 이동 속도 +8%", "s": {"aspd": 15, "mspd": 8}, "how": "적 1,000마리 물리치기", "need": ["kills", 1000]},
	"cat": {"n": "유물 수집가", "ic": "r_pudding", "d": "대시 횟수 +1, 치명타 확률 +6%", "s": {"crit": 6}, "fx": "dash1", "how": "유물 25가지 발견하기", "need": ["relics", 25]},
	"ghost": {"n": "오뚝이 용사", "ic": "r_ghost", "d": "한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다", "fx": "revive", "how": "모험에서 5번 쓰러지기", "need": ["falls", 5]},
	"ninja": {"n": "종이 한 장 차이", "ic": "u_s_dash", "d": "공격을 대시로 피하면 1.5초 동안 적이 느려진다. 치명타 피해 +25%", "s": {"critd": 25}, "fx": "timeslow", "how": "아슬아슬하게 100번 피하기", "need": ["grazes", 100]},
	"pirate": {"n": "꼼꼼한 정리꾼", "ic": "u_gold", "d": "골드 획득 +60%, 행운 +30%", "s": {"gold": 60, "luck": 30}, "how": "장비 50개 분해", "need": ["sold", 50]},
	"boba": {"n": "단골손님", "ic": "u_shop", "d": "받는 피해 -12%, 방에 들어설 때마다 생명력 5% 회복", "s": {"guard": 12, "rest": 5}, "how": "명예의 전당에서 구입", "need": ["", 0], "cost": 4000},
	"wizard": {"n": "베테랑 용사", "ic": "r_wand", "d": "스킬 피해 +35%, 궁극기가 60% 빨리 찬다", "s": {"skill": 35}, "fx": "ult", "how": "난이도 2 완주", "need": ["tier", 3]},
	"king": {"n": "도감 박사", "ic": "u_bag", "d": "모든 피해 +15%, 행운 +40%", "s": {"all": 15, "luck": 40}, "how": "도감 장비 70가지 채우기", "need": ["gear", 70]},
	"pudding": {"n": "전설을 주운 자", "ic": "r_crown", "d": "유물이 4장씩 나온다", "fx": "four", "how": "전설 등급 이상 장비 확정하기", "need": ["myth", 1]},
	"cloud": {"n": "구름 위의 용사", "ic": "r_cloud", "d": "이동 속도 +10%, 대시한 뒤 1.5초 동안 모든 피해 +60%", "s": {"mspd": 10}, "fx": "dashatk", "how": "구름섬 보스 물리치기", "need": ["sky", 1]},
	"night": {"n": "달을 삼킨 용사", "ic": "r_hole", "d": "모든 피해 +25%, 치명타 피해 +40%. 적을 처치하면 크림 유령이 솟는다", "s": {"all": 25, "critd": 40}, "fx": "souls", "how": "숨은 보스 물리치기", "need": ["b_night", 1]},
	"unicorn": {"n": "왕국의 영웅", "ic": "u_heart", "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 모든 피해 +20%", "s": {"all": 20}, "fx": "candy", "how": "난이도 5 완주", "need": ["tier", 6]},
	"smith": {"n": "망치의 달인", "ic": "u_hammer", "d": "공격력 +22%", "s": {"atkp": 22}, "how": "장비를 +15까지 강화하기", "need": ["top_plus", 15]},
	"hunter": {"n": "현상금 사냥꾼", "ic": "u_boss", "d": "정예와 보스에게 주는 피해 +35%", "fx": "giant", "how": "서로 다른 보스 12종 물리치기", "need": ["bosskinds", 12]},
	"slayer": {"n": "보스들의 악몽", "ic": "u_boss", "d": "모든 피해 +30%. 정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%", "s": {"all": 30}, "fx": "trophy", "how": "모든 보스 물리치기", "need": ["bosskinds", 25]},
	"climber": {"n": "한계를 넘는 자", "ic": "u_medal", "d": "받는 피해 -15%, 방에 들어설 때마다 생명력 4% 회복", "s": {"guard": 15, "rest": 4}, "how": "난이도 8 완주", "need": ["tier", 9]},
	"summit": {"n": "구름을 뚫은 자", "ic": "u_medal", "d": "모든 피해 +35%, 최대 생명력 +20%", "s": {"all": 35, "hpp": 20}, "how": "난이도 15 완주", "need": ["tier", 16]},
	"relicist": {"n": "에픽을 만난 자", "ic": "r_a_recipe", "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%", "fx": "hoard", "how": "에픽 등급 이상 장비 확정하기", "need": ["antique", 1]},
	"first": {"n": "태초의 용사", "ic": "r_o_star", "d": "모든 피해 +40%. 0.5초마다 별똥별이 쏟아진다", "s": {"all": 40}, "fx": "starfall", "how": "태초 등급 장비 확정하기", "need": ["genesis", 1]},
	"lv30": {"n": "든든한 용사", "ic": "u_heart", "d": "최대 생명력 +25%, 공격력 +12%", "s": {"hpp": 25, "atkp": 12}, "how": "용사 레벨 30", "need": ["level", 30]},
	"lv100": {"n": "전설의 용사", "ic": "u_power", "d": "모든 피해 +30%, 행운 +40%", "s": {"all": 30, "luck": 40}, "how": "용사 레벨 100", "need": ["level", 100]},
	"chef2": {"n": "맛의 달인", "ic": "u_s_well", "d": "스킬 피해 +30%, 치명타 확률 +8%", "s": {"skill": 30, "crit": 8}, "how": "유물 시너지 20가지 깨우기", "need": ["combokinds", 20]},
	"tamer": {"n": "펫 대장", "ic": "p_hamster_0", "d": "모든 피해 +12%, 이동 속도 +6%", "s": {"all": 12, "mspd": 6}, "how": "펫 15마리 만나기", "need": ["petkinds", 15]},
	"rich": {"n": "백만장자", "ic": "r_coin", "d": "골드 획득 +150%, 행운 +50%", "s": {"gold": 150, "luck": 50}, "how": "장비 800개 분해", "need": ["sold", 800]},
	"regular": {"n": "개근상 용사", "ic": "u_stamp", "d": "행운 +70%", "s": {"luck": 70}, "how": "오늘의 수배범 10번 잡기", "need": ["wanted", 10]},
}

# 펫: 보스가 떨어뜨린 알에서 태어나 모험을 따라다닌다. 한 마리만 데려간다
# r 귀함(0 흔함, 1 귀함, 2 아주 귀함), d 하는 일(%s에 숫자), s 능력치 [처음, 단계마다], act 스스로 하는 일, pow [처음, 단계마다], cd 쉬는 시간(초)
const PET := {
	"duck": {"n": "푸딩 오리", "r": 0, "d": "이동 속도 +%s%%", "s": {"mspd": [3, 0.8]}},
	"mouse": {"n": "치즈 생쥐", "r": 0, "d": "치명타 확률 +%s%%", "s": {"crit": [4, 1]}},
	"frog": {"n": "멜론 개구리", "r": 0, "d": "공격 속도 +%s%%", "s": {"aspd": [5, 1.2]}},
	"snail": {"n": "롤케이크 달팽이", "r": 0, "d": "최대 생명력 +%s%%", "s": {"hpp": [6, 1.4]}},
	"bunny": {"n": "모찌 토끼", "r": 0, "d": "치명타 피해 +%s%%", "s": {"critd": [12, 3]}},
	"crab": {"n": "프레첼 꽃게", "r": 0, "d": "공격력 +%s%%", "s": {"atkp": [4, 1]}},
	"hamster": {"n": "모찌 햄스터", "r": 1, "d": "골드 획득 +%s%%. 멀리 떨어진 골드도 물어 온다", "s": {"gold": [20, 6]}, "act": "fetch"},
	"chick": {"n": "푸딩 병아리", "r": 1, "d": "방에 들어설 때마다 생명력 %s%% 회복", "s": {"rest": [4, .9]}},
	"cat": {"n": "별사탕 고양이", "r": 1, "d": "1.1초마다 가까운 적에게 공격력 %s%% 피해의 별사탕을 던진다", "act": "shoot", "pow": [60, 14], "cd": 1.1},
	"turtle": {"n": "멜론빵 거북이", "r": 1, "d": "받는 피해 -%s%%", "s": {"guard": [4, 1]}},
	"hedgehog": {"n": "밤송이 고슴도치", "r": 1, "d": "2.6초마다 몸을 털어 공격력 %s%% 피해의 가시 8개를 사방으로 쏜다", "act": "spike", "pow": [55, 12], "cd": 2.6},
	"corgi": {"n": "식빵 코기", "r": 1, "d": "행운 +%s%%. 멀리 떨어진 골드도 물어 온다", "s": {"luck": [9, 2.4]}, "act": "fetch"},
	"jellyfish": {"n": "소다 해파리", "r": 1, "d": "2.8초마다 번개를 불러 적 5마리에게 공격력 %s%% 피해를 준다", "act": "bolt", "pow": [62, 14], "cd": 2.8, "fly": true},
	"fox": {"n": "빙수 여우", "r": 2, "d": "4초마다 눈덩이를 터뜨려 둘레의 적에게 공격력 %s%% 피해를 주고 느리게 한다", "act": "frost", "pow": [120, 26], "cd": 4.0},
	"drake": {"n": "아기 초코 용", "r": 2, "d": "3초마다 불을 뿜어 앞의 적에게 공격력 %s%% 피해를 주고 불태운다", "act": "fire", "pow": [150, 34], "cd": 3.0},
	"lamb": {"n": "구름 아기 양", "r": 2, "d": "행운 +%s%%. 유적 등급 이상이 더 잘 나온다", "s": {"luck": [15, 4]}},
	"penguin": {"n": "꼬마 펭귄", "r": 2, "d": "스킬 재사용 시간 -%s%%", "s": {"cdr": [5, 1]}},
	"bee": {"n": "꿀벌 배달부", "r": 2, "d": "0.7초마다 가까운 적에게 공격력 %s%% 피해의 꿀 방울을 쏜다", "act": "shoot", "pow": [46, 11], "cd": 0.7, "fly": true},
	"bat": {"n": "초코 박쥐", "r": 2, "d": "2.4초마다 번개를 불러 적 5마리에게 공격력 %s%% 피해를 준다", "act": "bolt", "pow": [85, 19], "cd": 2.4, "fly": true},
	"pig": {"n": "딸기 꿀꿀이", "r": 2, "d": "골드 획득 +%s%%. 멀리 떨어진 골드도 물어 온다", "s": {"gold": [38, 10]}, "act": "fetch"},
	"squirrel": {"n": "도토리 다람쥐", "r": 2, "d": "2.8초마다 도토리 폭탄을 던져 공격력 %s%% 피해를 준다", "act": "bomb", "pow": [190, 42], "cd": 2.8},
	"koala": {"n": "녹차 코알라", "r": 2, "d": "방에 들어설 때마다 생명력 %s%% 회복", "s": {"rest": [7, 1.3]}},
	"dino": {"n": "젤리 공룡", "r": 2, "d": "4초마다 쿵쿵 뛰어 둘레의 적에게 공격력 %s%% 피해를 주고 1초 기절시킨다", "act": "stomp", "pow": [130, 29], "cd": 4.0},
	"owl": {"n": "밤하늘 부엉이", "r": 3, "d": "모든 피해 +%s%%. 2초마다 달빛을 쏘아 적 3마리를 꿰뚫는다", "s": {"all": [8, 1.8]}, "act": "moon", "pow": [130, 28], "cd": 2.0, "fly": true, "say": "all"},
	"panda": {"n": "찹쌀 판다", "r": 3, "d": "받는 피해 -%s%%. 4초마다 바닥을 굴러 둘레의 적을 1초 기절시킨다", "s": {"guard": [7, 1.2]}, "act": "stomp", "pow": [160, 36], "cd": 4.0, "say": "guard"},
	"pony": {"n": "무지개 조랑말", "r": 3, "d": "행운 +%s%%. 2.2초마다 별똥별 둘을 떨어뜨린다", "s": {"luck": [18, 4]}, "act": "stars", "pow": [140, 30], "cd": 2.2, "say": "luck"},
	"specter": {"n": "크림 꼬마 유령", "r": 3, "d": "모든 피해 +%s%%. 1.4초마다 유령불이 적을 쫓아간다", "s": {"all": [7, 1.6]}, "act": "soul", "pow": [100, 22], "cd": 1.4, "fly": true, "say": "all"},
	"whale": {"n": "아기 별고래", "r": 3, "d": "스킬 피해 +%s%%. 12초마다 물을 뿜어 생명력 3%% 회복", "s": {"skill": [14, 3]}, "act": "heal", "pow": [4, 0], "cd": 12.0, "fly": true, "say": "skill"},
	"raccoon": {"n": "흑당 너구리", "r": 3, "d": "골드 획득 +%s%%. 멀리 떨어진 골드도 물어 온다", "s": {"gold": [50, 13], "luck": [10, 2]}, "act": "fetch", "say": "gold"},
	"otter": {"n": "수박 해달", "r": 3, "d": "스킬 피해 +%s%%. 3.4초마다 물보라로 둘레의 적을 느리게 한다", "s": {"skill": [10, 2.4]}, "act": "frost", "pow": [150, 33], "cd": 3.4, "say": "skill"},
	"tiger": {"n": "호떡 호랑이", "r": 3, "d": "치명타 피해 +%s%%. 2.6초마다 불을 뿜어 앞의 적을 불태운다", "s": {"critd": [18, 4]}, "act": "fire", "pow": [180, 40], "cd": 2.6, "say": "critd"},
	"deer": {"n": "체리 사슴", "r": 3, "d": "최대 생명력 +%s%%. 2.4초마다 별똥별 둘을 떨어뜨린다", "s": {"hpp": [10, 2.2]}, "act": "stars", "pow": [130, 28], "cd": 2.4, "say": "hpp"},
	"phoenix": {"n": "불사조 병아리", "r": 4, "d": "모든 피해 +%s%%. 2.5초마다 불꽃 고리를 터뜨려 둘레를 불태운다", "s": {"all": [14, 3]}, "act": "nova", "pow": [220, 48], "cd": 2.5, "fly": true, "say": "all"},
	"crowncat": {"n": "왕관 고양이", "r": 4, "d": "행운 +%s%%. 0.8초마다 왕관 별을 던진다", "s": {"luck": [32, 7]}, "act": "shoot", "pow": [90, 20], "cd": 0.8, "say": "luck"},
	"galaxy": {"n": "은하 아기용", "r": 4, "d": "모든 피해 +%s%%. 1.5초마다 별똥별 셋을 떨어뜨린다", "s": {"all": [12, 2.6]}, "act": "stars3", "pow": [170, 38], "cd": 1.5, "fly": true, "say": "all"},
	"swan": {"n": "생크림 백조", "r": 4, "d": "받는 피해 -%s%%. 9초마다 물을 뿜어 생명력 3%% 회복", "s": {"guard": [9, 1.3]}, "act": "heal", "pow": [4, 0], "cd": 9.0, "say": "guard"},
	"griffin": {"n": "와플 그리핀", "r": 4, "d": "치명타 확률 +%s%%. 1.9초마다 번개가 적 5마리를 잇는다", "s": {"crit": [9, 1.6]}, "act": "bolt", "pow": [130, 28], "cd": 1.9, "fly": true, "say": "crit"},
	"ninetail": {"n": "딸기 구미호", "r": 5, "d": "모든 피해 +%s%%. 1초마다 여우불이 적을 쫓아간다", "s": {"all": [16, 3.2]}, "act": "soul", "pow": [140, 30], "cd": 1.0, "say": "all"},
	"moonrabbit": {"n": "달토끼", "r": 5, "d": "스킬 피해 +%s%%. 1.5초마다 달빛을 쏘아 적 3마리를 꿰뚫는다", "s": {"skill": [28, 5.5]}, "act": "moon", "pow": [200, 42], "cd": 1.5, "say": "skill"},
	"lavadrake": {"n": "용암 초코룡", "r": 6, "d": "모든 피해 +%s%%. 2초마다 불꽃 고리를 터뜨려 둘레를 불태운다", "s": {"all": [21, 4]}, "act": "nova", "pow": [300, 62], "cd": 2.0, "fly": true, "say": "all"},
	"icewolf": {"n": "빙하 늑대", "r": 6, "d": "공격 속도 +%s%%. 2초마다 눈보라로 둘레의 적을 느리게 한다", "s": {"aspd": [18, 3.2], "all": [10, 2]}, "act": "frost", "pow": [300, 62], "cd": 2.0, "say": "aspd"},
	"cookiegolem": {"n": "잊힌 쿠키 골렘", "r": 7, "d": "받는 피해 -%s%%. 모든 피해도 늘고, 3초마다 땅을 울려 적을 기절시킨다", "s": {"guard": [14, 1.6], "all": [18, 3.6]}, "act": "stomp", "pow": [420, 86], "cd": 3.0, "say": "guard"},
	"sphinx": {"n": "잊힌 과자 스핑크스", "r": 7, "d": "행운 +%s%%. 모든 피해도 늘고, 1.2초마다 별똥별 셋을 떨어뜨린다", "s": {"luck": [60, 12], "all": [18, 3.6]}, "act": "stars3", "pow": [240, 50], "cd": 1.2, "say": "luck"},
	"dough": {"n": "태초의 반죽", "r": 9, "d": "모든 피해 +%s%%. 최대 생명력도 늘고, 1.6초마다 커다란 빛의 고리를 터뜨린다", "s": {"all": [34, 6], "hpp": [20, 4]}, "act": "nova", "pow": [420, 86], "cd": 1.6, "say": "all"},
	"cosmos": {"n": "태초의 별알", "r": 9, "d": "모든 피해 +%s%%. 행운도 늘고, 1초마다 별똥별 셋을 떨어뜨린다", "s": {"all": [34, 6], "luck": [40, 8]}, "act": "stars3", "pow": [320, 66], "cd": 1.0, "fly": true, "say": "all"},
	"sparrow": {"n": "깨찰빵 참새", "r": 0, "d": "재사용 시간 -%s%%", "s": {"cdr": [2, 0.5]}},
	"puppy": {"n": "크림빵 강아지", "r": 0, "d": "받는 피해 -%s%%", "s": {"guard": [2, 0.5]}},
	"goldfish": {"n": "젤리 금붕어", "r": 1, "d": "스킬 피해 +%s%%", "s": {"skill": [9, 2.2]}, "fly": true},
	"ladybug": {"n": "딸기 무당벌레", "r": 1, "d": "1초마다 가까운 적에게 공격력 %s%% 피해의 점박이 씨앗을 쏜다", "act": "shoot", "pow": [56, 13], "cd": 1.0, "fly": true},
	"seal": {"n": "떡 물범", "r": 2, "d": "3.6초마다 물보라로 둘레의 적에게 공격력 %s%% 피해를 주고 느리게 한다", "act": "frost", "pow": [115, 25], "cd": 3.6},
	"chameleon": {"n": "젤리 카멜레온", "r": 2, "d": "치명타 확률 +%s%%", "s": {"crit": [7, 1.5]}},
	"flamingo": {"n": "솜사탕 플라밍고", "r": 3, "d": "이동 속도 +%s%%. 1.8초마다 달빛을 쏘아 적 3마리를 꿰뚫는다", "s": {"mspd": [6, 1]}, "act": "moon", "pow": [125, 27], "cd": 1.8, "say": "mspd"},
	"elephant": {"n": "밀크티 아기 코끼리", "r": 3, "d": "최대 생명력 +%s%%. 3.6초마다 쿵쿵 뛰어 적을 기절시킨다", "s": {"hpp": [13, 2.6]}, "act": "stomp", "pow": [170, 37], "cd": 3.6, "say": "hpp"},
	"lion": {"n": "꽈배기 사자", "r": 4, "d": "공격력 +%s%%. 2.2초마다 불을 뿜어 앞의 적을 불태운다", "s": {"atkp": [15, 3.1]}, "act": "fire", "pow": [240, 52], "cd": 2.2, "say": "atkp"},
	"peacock": {"n": "마카롱 공작", "r": 4, "d": "스킬 피해 +%s%%. 2초마다 깃털 8개를 사방으로 쏜다", "s": {"skill": [22, 4.5]}, "act": "spike", "pow": [95, 20], "cd": 2.0, "say": "skill"},
	"unicorn": {"n": "별사탕 유니콘", "r": 5, "d": "행운 +%s%%. 1.6초마다 별똥별 셋을 떨어뜨린다", "s": {"luck": [42, 9], "all": [8, 1.6]}, "act": "stars3", "pow": [170, 36], "cd": 1.6, "say": "luck"},
	"serpent": {"n": "꿀떡 바다뱀", "r": 5, "d": "공격 속도 +%s%%. 1.6초마다 번개가 적 5마리를 잇는다", "s": {"aspd": [15, 3]}, "act": "bolt", "pow": [170, 36], "cd": 1.6, "fly": true, "say": "aspd"},
	"thunderbird": {"n": "천둥 까치", "r": 6, "d": "치명타 피해 +%s%%. 1.4초마다 번개가 적 5마리를 잇는다", "s": {"critd": [36, 7], "all": [10, 2]}, "act": "bolt", "pow": [230, 48], "cd": 1.4, "fly": true, "say": "critd"},
	"mammoth": {"n": "잊힌 빙수 매머드", "r": 7, "d": "최대 생명력 +%s%%. 모든 피해도 늘고, 2.6초마다 눈보라로 둘레를 얼린다", "s": {"hpp": [26, 4.6], "all": [18, 3.6]}, "act": "frost", "pow": [420, 86], "cd": 2.6, "say": "hpp"},
	"azure": {"n": "푸른 탄산 용", "r": 8, "d": "스킬 피해 +%s%%. 모든 피해도 늘고, 1.1초마다 번개가 적 5마리를 잇는다", "s": {"skill": [40, 8], "all": [24, 4.6]}, "act": "bolt", "pow": [300, 62], "cd": 1.1, "fly": true, "say": "skill"},
	"firebird": {"n": "붉은 석류 봉황", "r": 8, "d": "모든 피해 +%s%%. 1.8초마다 커다란 불꽃 고리를 터뜨린다", "s": {"all": [28, 5.2]}, "act": "nova", "pow": [380, 78], "cd": 1.8, "fly": true, "say": "all"},
	"whitetiger": {"n": "하얀 눈꽃 호랑이", "r": 8, "d": "치명타 확률 +%s%%. 모든 피해도 늘고, 1.8초마다 앞의 적을 할퀴어 태운다", "s": {"crit": [14, 2], "all": [22, 4.4]}, "act": "fire", "pow": [420, 86], "cd": 1.8, "say": "crit"},
	"aurora": {"n": "태초의 오로라 나비", "r": 9, "d": "모든 피해 +%s%%. 재사용 시간도 줄고, 0.6초마다 빛 방울이 적을 쫓아간다", "s": {"all": [32, 5.8], "cdr": [10, 1.4]}, "act": "soul", "pow": [260, 54], "cd": 0.6, "fly": true, "say": "all"},
}
const PET_ODDS := [44.55, 31.96, 15.49, 6.0, 1.52, 0.38, 0.08, 0.0136, 0.0048, 0.0016] # 알에서 나올 등급. 장비·유물과 같은 열 등급
const PET_LV := 50 # 펫이 자라는 끝
const PET_SOFT := .25 # 10단계부터는 한 단계가 이만큼씩만 는다
static var PET_XP := range(PET_LV).map(func(l): return roundi(2.2 * l * l + 6 * l)) # 단계마다 필요한 경험
const PET_ROOM := 1        # 방 하나를 끝내면
const PET_BOSS := 5        # 보스를 잡으면
const EGG := 6.0           # 보스가 알을 떨어뜨릴 확률(%)
const EGG_UP := 3.0        # 못 얻을 때마다 더해지는 확률
static func pet_lv(xp: int) -> int: return PET_XP.filter(func(x): return xp >= x).size()
static func pet_num(l: Array, lv_: int) -> float: return l[0] + l[1] * (mini(lv_, 10) - 1 + PET_SOFT * maxi(0, lv_ - 10))
static func pet_say(id: String, lv_: int) -> String: # 지금 단계의 설명
	var o: Dictionary = PET[id]
	var x := pet_num(o.pow if o.has("pow") else o.s.values()[0], lv_)
	if o.has("say"): x = pet_num(o.s[o.say], lv_)
	return o.d % (str(roundi(x)) if absf(x - roundf(x)) < .05 else "%.1f" % x)

# ---------- 오래 하는 재미 ----------
# 용사 레벨: 쓰러져도 경험은 남고, 끝이 없다. 레벨마다 1점을 골라 쓴다. 이름, 설명(%s는 지금까지 오른 수), 한 점에 오르는 것, 그림
const STEP := 10 # 한 능력치에 점수를 이만큼 모을 때마다 보너스(m)가 하나 더 붙는다
const TRAIN := {
	"power": {"n": "힘", "d": "공격력 +%s%%", "s": {"atkp": 1.0}, "m": {"all": 1.0}, "ic": "i_sword1", "c": "ff6478"},
	"body": {"n": "체력", "d": "최대 생명력 +%s%%", "s": {"hpp": .5}, "m": {"guard": 1.0}, "ic": "u_heart", "c": "72dc7c"},
	"craft": {"n": "솜씨", "d": "스킬 피해 +%s%%", "s": {"skill": 1.5}, "m": {"cdr": 1.0}, "ic": "r_wand", "c": "6cb4ff"},
	"edge": {"n": "급소", "d": "치명타 피해 +%s%%", "s": {"critd": 2.0}, "m": {"crit": 1.0}, "ic": "r_knife", "c": "ffa040"},
	"eye": {"n": "줍는 눈", "d": "행운 +%s%%", "s": {"luck": 1.0}, "m": {"luck": 5.0}, "ic": "r_clover", "c": "9ad84a"},
	"rich": {"n": "돈 냄새", "d": "골드 획득 +%s%%", "s": {"gold": 2.0}, "m": {"gold": 10.0}, "ic": "u_gold", "c": "ffc850"},
}
const XP := {"mob": 6, "elite": 36, "boss": 360}
static func lesson(tier: int) -> float: return 1 + XP_UP * (tier - 1)
const NEED := [560, 175] # 첫 1막 보스를 잡으면 레벨 3쯤
static func xp_need(l: int) -> int: return roundi(NEED[0] + NEED[1] * l) # l레벨에서 다음으로
# 레벨이 오를 때마다 저절로 오르는 것
const GROWN := {"atkp": 2.0, "hpp": .3}
const TOUGH := 200.0 # 방어력이 이만큼이면 받는 피해가 절반
const MILD := .7 # 모든 회복에 곱한다
const LEVEL_HEAL := .04 # 모험 중에 레벨이 오르면 이만큼 회복한다
const AGAIN := 3 # 모험마다 유물을 다시 뽑는 횟수

# 현상수배: 같은 보스를 이만큼 잡을 때마다 메달이 오르고, 메달 하나마다 모든 피해가 오른다
const MEDAL := [1, 5, 15, 40, 100]
const MEDAL_KO := ["동", "은", "금", "백금", "무지개"]
const MEDAL_COL := [Color("c87c40"), Color("a8b8cc"), Color("f0b020"), Color("58c8d8"), Color("ff70c0")]
const MEDAL_MORE := 100 # 마지막 메달 뒤로는 이만큼 잡을 때마다 하나씩, 끝없이
const MEDAL_UP := .5
# 도감 보상: 모은 가짓수마다 능력치가 영원히 오른다 [무엇, 몇 가지마다, 오르는 것]
const SHELF := {
	"gear": {"n": "장비", "each": 18, "s": {"atkp": 3}, "d": "공격력 +3%"},
	"relic": {"n": "유물", "each": 10, "s": {"hpp": 4}, "d": "최대 생명력 +4%"},
	"combo": {"n": "유물 시너지", "each": 5, "s": {"skill": 5}, "d": "스킬 피해 +5%"},
	"pet": {"n": "펫", "each": 4, "s": {"luck": 6}, "d": "행운 +6%"},
}
const WANTED_LUCK := 250.0 # 오늘의 수배범이 주는 상자의 행운
static func region(b: String) -> int: # 보스가 사는 지역
	for i in ACT.size(): if b in ACT[i].boss: return i
	return 0
