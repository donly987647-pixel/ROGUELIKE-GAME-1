class_name D
extends RefCounted
# 모든 수치는 여기에 모은다. 밸런스는 이 파일만 고치면 된다.

const RAR := ["일반", "마법", "희귀", "전설", "신화"]
const RCOL := [Color("b9b0a2"), Color("5f9dff"), Color("f2cf45"), Color("ff7f27"), Color("ff3d74")]
const SLOTS := ["weapon", "helm", "armor", "glove", "boot", "ring", "neck"]
const SLOT_KO := {"weapon": "무기", "helm": "투구", "armor": "갑옷", "glove": "장갑", "boot": "장화", "ring": "반지", "neck": "목걸이"}
const KINDS := ["sword", "great", "bow"]
const KIND_KO := {"sword": "검", "great": "대검", "bow": "활"}

# 능력치: 이름, 퍼센트 여부
const STAT := {
	"atk": ["공격력", false], "hp": ["생명력", false], "armor": ["방어력", false], "heal": ["처치 시 회복", false],
	"crit": ["치명타 확률", true], "critd": ["치명타 피해", true], "aspd": ["공격 속도", true], "mspd": ["이동 속도", true],
	"skill": ["스킬 피해", true], "cdr": ["재사용 단축", true], "gold": ["골드 획득", true], "luck": ["행운", true],
}
const CAP := {"crit": 100, "aspd": 120, "mspd": 45, "cdr": 55}
# 부위별 기본 능력치 (아이템 레벨 1, 일반 기준)
const BASE := {
	"sword": {"atk": 12}, "great": {"atk": 15}, "bow": {"atk": 10},
	"helm": {"hp": 22, "armor": 5}, "armor": {"hp": 30, "armor": 10}, "glove": {"atk": 3, "armor": 4},
	"boot": {"armor": 5, "hp": 12}, "ring": {"atk": 4}, "neck": {"hp": 16, "atk": 2},
}
# 무작위 옵션 [최소, 최대]. 퍼센트가 아닌 것은 아이템 레벨에 따라 커진다
const AFFIX := {
	"atk": [2, 5], "hp": [10, 22], "armor": [3, 7], "heal": [1, 2], "crit": [3, 8], "critd": [10, 25], "aspd": [4, 10],
	"mspd": [3, 7], "skill": [8, 18], "cdr": [4, 8], "gold": [8, 20], "luck": [5, 14],
}
const AFF_N := [0, 2, 4, 4, 5]
const RAR_MUL := [1.0, 1.12, 1.28, 1.5, 1.75]
const GROW := 1.09 # 아이템 레벨 1당

# 드랍표 (%). 일반, 마법, 희귀, 전설, 신화
const DROP := {
	"mob": [60.0, 30.0, 8.95, 1.0, .05], "elite": [0.0, 60.0, 34.8, 5.0, .2], "chest": [0.0, 40.0, 52.0, 7.5, .5],
	"boss": [0.0, 0.0, 78.0, 20.0, 2.0], "shop": [20.0, 45.0, 30.0, 4.9, .1], "altar": [0.0, 0.0, 86.0, 13.0, 1.0],
}
const MOB_DROP := .12
const PITY_STEP := .1
const PITY_MAX := 5.0
const BOSS_OWN := .5  # 보스의 전설·신화 중 전용템 비율
const SHOP_OWN := .3
const DEEP_OWN := .2
const DEEP_TIER := 3
const STASH := 200

const NAMES := {
	"sword": ["낡은 장검", "용병의 검", "은빛 세검"], "great": ["무딘 대검", "처형인의 검", "강철 대검"], "bow": ["사냥 활", "흑단 활", "추적자의 활"],
	"helm": ["가죽 두건", "철 투구", "감시자의 투구"], "armor": ["누비 갑옷", "사슬 갑옷", "판금 흉갑"], "glove": ["가죽 장갑", "철 장갑", "투사의 손"],
	"boot": ["낡은 장화", "철 장화", "정찰병의 장화"], "ring": ["구리 반지", "은 반지", "핏빛 반지"], "neck": ["뼈 목걸이", "은 목걸이", "수정 목걸이"],
}
const PRE := {"atk": "날카로운", "hp": "강인한", "armor": "단단한", "heal": "굶주린", "crit": "예리한", "critd": "잔혹한", "aspd": "재빠른", "mspd": "바람의", "skill": "비전의", "cdr": "집중의", "gold": "탐욕의", "luck": "행운의"}

# 고유 아이템. src: any 어디서나, boss1~3 보스 전용, shop 상점 전용, deep 고난도 전용
const UNIQ := {
	"stormboots": {"n": "뇌운의 장화", "slot": "boot", "r": 3, "src": "any", "fx": "dashbolt", "d": "대시를 시작한 자리에 번개가 떨어진다"},
	"tribow": {"n": "세 갈래 이빨", "slot": "weapon", "k": "bow", "r": 3, "src": "any", "fx": "critarrow", "d": "치명타가 나면 화살 3발이 더 날아간다"},
	"bloodhelm": {"n": "핏빛 면갑", "slot": "helm", "r": 3, "src": "any", "fx": "rage", "d": "생명력이 낮을수록 공격 속도가 최대 60% 오른다"},
	"stormring": {"n": "폭풍의 눈", "slot": "ring", "r": 4, "src": "any", "fx": "chain", "d": "다섯 번째 타격마다 번개가 적 4명을 잇는다"},
	"hunterneck": {"n": "거인 사냥꾼", "slot": "neck", "r": 3, "src": "any", "fx": "giant", "d": "정예와 보스에게 주는 피해 35% 증가"},
	"mirror": {"n": "거울 흉갑", "slot": "armor", "r": 3, "src": "any", "fx": "thorns", "d": "맞으면 충격파가 터져 주변 적을 밀어낸다"},
	"emberhand": {"n": "잿불 손아귀", "slot": "glove", "r": 3, "src": "any", "fx": "burn", "d": "공격이 적을 불태운다"},
	"windblade": {"n": "칼바람", "slot": "weapon", "k": "sword", "r": 3, "src": "any", "fx": "wave", "d": "마지막 타격이 검기를 날린다"},
	"earthrend": {"n": "대지 분쇄자", "slot": "weapon", "k": "great", "r": 4, "src": "any", "fx": "quake", "d": "마지막 타격이 땅을 갈라 앞쪽을 연달아 폭발시킨다"},
	"reaper": {"n": "묘지기의 낫날", "slot": "weapon", "k": "great", "r": 3, "src": "boss1", "fx": "souls", "d": "처치하면 영혼이 솟아 가까운 적을 쫓는다"},
	"deadring": {"n": "망자의 고리", "slot": "ring", "r": 3, "src": "boss1", "fx": "feast", "d": "처치하면 최대 생명력의 2%를 회복한다"},
	"gravemail": {"n": "묘비 흉갑", "slot": "armor", "r": 4, "src": "boss1", "fx": "revive", "d": "한 판에 한 번, 죽는 대신 생명력 40%로 일어선다"},
	"frostblade": {"n": "서리 기사의 맹세", "slot": "weapon", "k": "sword", "r": 3, "src": "boss2", "fx": "frost", "d": "공격이 적을 느리게 하고, 겹치면 얼린다"},
	"glacier": {"n": "빙하 질주", "slot": "boot", "r": 3, "src": "boss2", "fx": "dash1", "d": "대시 충전 횟수 +1"},
	"everfrost": {"n": "영겁의 서리", "slot": "neck", "r": 4, "src": "boss2", "fx": "skillnova", "d": "스킬을 쓰면 얼음 폭발이 일어나 적을 얼린다"},
	"abyssbow": {"n": "심연의 눈동자", "slot": "weapon", "k": "bow", "r": 3, "src": "boss3", "fx": "homing", "d": "화살이 적을 쫓아 휜다"},
	"lordhand": {"n": "군주의 손", "slot": "glove", "r": 3, "src": "boss3", "fx": "ult", "d": "궁극기가 60% 빨리 찬다"},
	"abysscrown": {"n": "심연의 왕관", "slot": "helm", "r": 4, "src": "boss3", "fx": "critboom", "d": "치명타가 폭발해 주변 적까지 휩쓴다"},
	"midas": {"n": "미다스의 반지", "slot": "ring", "r": 3, "src": "shop", "fx": "midas", "d": "미확정 골드가 많을수록 피해 증가 (최대 50%)"},
	"haggle": {"n": "거상의 외투", "slot": "armor", "r": 3, "src": "shop", "fx": "haggle", "d": "상점 가격 30% 할인"},
	"gambler": {"n": "도박사의 주사위", "slot": "neck", "r": 4, "src": "shop", "fx": "gamble", "d": "모든 피해가 60%에서 220% 사이로 널뛴다"},
	"doom": {"n": "파멸", "slot": "weapon", "k": "great", "r": 4, "src": "deep", "fx": "reset", "d": "처치할 때마다 스킬 재사용 시간이 1초 준다"},
	"shard": {"n": "시간의 파편", "slot": "ring", "r": 3, "src": "deep", "fx": "timeslow", "d": "공격을 대시로 피하면 1.5초 동안 적이 느려진다"},
	"phoenix": {"n": "불사조의 품", "slot": "armor", "r": 4, "src": "deep", "fx": "aura", "d": "몸을 감싼 불길이 가까운 적을 계속 태운다"},
	"grave_helm": {"n": "망자의 두개골", "slot": "helm", "r": 3, "src": "set1", "set": "grave", "d": "망자의 군단 세트"},
	"grave_armor": {"n": "망자의 늑골", "slot": "armor", "r": 3, "src": "set1", "set": "grave", "d": "망자의 군단 세트"},
	"grave_glove": {"n": "망자의 손뼈", "slot": "glove", "r": 3, "src": "set1", "set": "grave", "d": "망자의 군단 세트"},
	"grave_boot": {"n": "망자의 발걸음", "slot": "boot", "r": 3, "src": "set1", "set": "grave", "d": "망자의 군단 세트"},
	"frost_helm": {"n": "서리 맹세의 뿔투구", "slot": "helm", "r": 3, "src": "set2", "set": "frost", "d": "서리 맹세 세트"},
	"frost_armor": {"n": "서리 맹세의 갑주", "slot": "armor", "r": 3, "src": "set2", "set": "frost", "d": "서리 맹세 세트"},
	"frost_glove": {"n": "서리 맹세의 손", "slot": "glove", "r": 3, "src": "set2", "set": "frost", "d": "서리 맹세 세트"},
	"frost_boot": {"n": "서리 맹세의 발굽", "slot": "boot", "r": 3, "src": "set2", "set": "frost", "d": "서리 맹세 세트"},
	"abyss_helm": {"n": "심연의 불꽃 가면", "slot": "helm", "r": 3, "src": "set3", "set": "abyss", "d": "심연의 불꽃 세트"},
	"abyss_armor": {"n": "심연의 불꽃 갑옷", "slot": "armor", "r": 3, "src": "set3", "set": "abyss", "d": "심연의 불꽃 세트"},
	"abyss_glove": {"n": "심연의 불꽃 발톱", "slot": "glove", "r": 3, "src": "set3", "set": "abyss", "d": "심연의 불꽃 세트"},
	"abyss_boot": {"n": "심연의 불꽃 군화", "slot": "boot", "r": 3, "src": "set3", "set": "abyss", "d": "심연의 불꽃 세트"},
}
# 세트: 네 부위(투구·갑옷·장갑·장화). 2개와 4개를 맞추면 힘이 깨어난다. s 능력치, fx 효과
const SETS := {
	"grave": {"n": "망자의 군단", 2: {"d": "생명력 +25%, 처치하면 생명력 2% 회복", "s": {"hpp": 25}, "fx": ["feast"]}, 4: {"d": "공격력 +45%, 처치하면 영혼이 솟아 적을 쫓는다", "s": {"atkp": 45}, "fx": ["souls"]}},
	"frost": {"n": "서리 맹세", 2: {"d": "재사용 시간 -15%, 스킬 피해 +25%", "s": {"cdr": 15, "skill": 25}, "fx": []}, 4: {"d": "공격력 +35%, 공격이 적을 얼리고 스킬을 쓰면 얼음이 폭발한다", "s": {"atkp": 35}, "fx": ["frost", "skillnova"]}},
	"abyss": {"n": "심연의 불꽃", 2: {"d": "치명타 확률 +12%, 공격이 적을 불태운다", "s": {"crit": 12}, "fx": ["burn"]}, 4: {"d": "공격력 +25%, 치명타 피해 +50%, 치명타가 폭발한다", "s": {"atkp": 25, "critd": 50}, "fx": ["critboom"]}},
}
const SET_OWN := .35 # 전설이 나올 때 그 막의 세트일 비율 (상점 제외)
const SET_COL := Color("4fd368")
static func tint(it: Dictionary) -> Color: return SET_COL if it.u and UNIQ[it.u].has("set") else RCOL[it.r]
static func rank(it: Dictionary) -> String: return "세트" if it.u and UNIQ[it.u].has("set") else RAR[it.r]
const SRC_KO := {"any": "어디서나", "boss1": "1막 보스 전용", "boss2": "2막 보스 전용", "boss3": "3막 보스 전용", "shop": "상점 전용", "deep": "난이도 3 이상", "set1": "1막 세트", "set2": "2막 세트", "set3": "3막 세트"}

# 축복: 그 판에서만. s 능력치, fx 효과, m 최대 겹침
const BOON := {
	"fury": {"n": "분노", "d": "공격력 +20%", "s": {"atkp": 20}, "m": 5}, "haste": {"n": "질풍", "d": "공격 속도 +15%", "s": {"aspd": 15}, "m": 4},
	"vital": {"n": "생명", "d": "최대 생명력 +25%, 즉시 그만큼 회복", "s": {"hpp": 25}, "m": 4}, "swift": {"n": "경쾌", "d": "이동 속도 +10%", "s": {"mspd": 10}, "m": 2},
	"keen": {"n": "급소", "d": "치명타 확률 +10%", "s": {"crit": 10}, "m": 4}, "cruel": {"n": "잔혹", "d": "치명타 피해 +35%", "s": {"critd": 35}, "m": 3},
	"arcane": {"n": "비전", "d": "스킬 피해 +30%", "s": {"skill": 30}, "m": 4}, "focus": {"n": "집중", "d": "재사용 시간 -15%", "s": {"cdr": 15}, "m": 2},
	"stone": {"n": "바위", "d": "받는 피해 -10%", "s": {"guard": 10}, "m": 3}, "blink": {"n": "잔상", "d": "대시 충전 횟수 +1", "fx": "dash1", "m": 1},
	"bolt": {"n": "낙뢰", "d": "대시한 자리에 번개가 떨어진다", "fx": "dashbolt", "m": 1}, "ember": {"n": "불씨", "d": "공격이 적을 불태운다", "fx": "burn", "m": 1},
	"rime": {"n": "서리", "d": "공격이 적을 느리게 하고 얼린다", "fx": "frost", "m": 1}, "arc": {"n": "전류", "d": "다섯 번째 타격마다 번개가 튄다", "fx": "chain", "m": 1},
	"feast": {"n": "포식", "d": "처치하면 생명력 2% 회복", "fx": "feast", "m": 1}, "zeal": {"n": "열광", "d": "궁극기가 60% 빨리 찬다", "fx": "ult", "m": 1},
	"echo": {"n": "검기", "d": "마지막 타격이 검기를 날린다", "fx": "wave", "m": 1}, "spike": {"n": "가시", "d": "맞으면 충격파가 터진다", "fx": "thorns", "m": 1},
}

# 무기: 타격마다 [전체 시간, 판정 시점, 배율, 거리, 부채꼴 각도, 전진]
const WEAPON := {
	"sword": {"hits": [[.27, .08, 1.0, 3.0, 2.2, 5.0], [.27, .08, 1.0, 3.0, 2.2, 5.0], [.4, .13, 1.9, 3.7, 3.6, 8.0]], "push": 6.0, "s1": ["회전 베기", 5.0], "s2": ["꿰뚫는 질주", 7.0]},
	"great": {"hits": [[.46, .17, 1.9, 3.8, 2.5, 5.0], [.46, .17, 1.9, 3.8, 2.5, 5.0], [.66, .28, 3.8, 4.2, 2.8, 8.0]], "push": 13.0, "s1": ["대지 강타", 6.0], "s2": ["도약 강습", 8.0]},
	"bow": {"hits": [[.32, .1, 1.0, 16.0, 0.0, -1.0], [.32, .1, 1.0, 16.0, 0.0, -1.0], [.46, .16, 2.2, 18.0, 0.0, -4.0]], "push": 4.0, "s1": ["부채 사격", 5.0], "s2": ["화살비", 8.0]},
}

# 적: 이름, 생명력, 피해, 속도, 크기, 행동
const FOE := {
	"skel": ["해골 병사", 34, 9, 3.6, .55, "melee"], "archer": ["해골 궁수", 24, 8, 3.0, .5, "shoot"], "ghoul": ["구울", 18, 6, 5.6, .45, "swarm"], "golem": ["묘비 골렘", 95, 15, 2.0, .95, "slam"],
	"wolf": ["서리 늑대", 34, 10, 5.0, .6, "charge"], "shaman": ["얼음 주술사", 32, 11, 2.8, .5, "cast"], "icer": ["고드름 사수", 28, 7, 3.0, .5, "fan"], "guard": ["성채 방패병", 100, 14, 2.5, .8, "slam"],
	"imp": ["화염 임프", 22, 7, 6.0, .42, "swarm"], "larva": ["폭발 유충", 26, 18, 4.6, .5, "bomb"], "priest": ["심연 사제", 38, 12, 2.8, .52, "cast"], "hellk": ["지옥 기사", 110, 17, 3.0, .85, "charge"],
}
const ACT := [
	{"n": "잿빛 묘지", "foes": ["skel", "ghoul", "archer", "golem"], "small": ["skel", "ghoul"], "boss": "keeper", "bn": "묘지기 모르간", "song": "grave", "say": "종이 울리지 않는 밤마다, 묻힌 자들이 스스로 무덤을 연다"},
	{"n": "얼어붙은 성채", "foes": ["guard", "wolf", "icer", "shaman"], "small": ["wolf", "icer"], "boss": "knight", "bn": "서리 기사 이스발", "song": "frost", "say": "맹세를 버린 기사는 성과 함께 얼어, 백 년째 문을 지킨다"},
	{"n": "불타는 심연", "foes": ["imp", "hellk", "larva", "priest"], "small": ["imp", "larva"], "boss": "lord", "bn": "심연의 군주", "song": "abyss", "say": "모든 잿불이 시작된 곳. 꺼뜨리거나, 삼켜지거나"},
]
const BOSS := {"keeper": [2100, 19, 3.4, 1.4], "knight": [3000, 21, 4.2, 1.3], "lord": [4200, 23, 3.2, 1.7]} # 생명력, 피해, 속도, 크기
const ELITE := {"swift": "신속", "volatile": "폭발", "shield": "보호막", "vampire": "흡혈", "storm": "낙뢰"}
const ACT_HP := [1.1, 2.1, 3.7]
const ACT_DMG := [1.6, 2.4, 3.4]
const HORDE_HP := .55    # 소굴의 적은 약하고 많다
const ALTAR_HP := .35    # 제단에 바치는 생명력
const TIER_HP := 1.75
const TIER_DMG := 1.55
const TIER_RULE := {2: "정예가 더 자주 나온다", 3: "적의 공격이 빨라진다", 4: "보스가 새 공격을 쓴다", 5: "회복량이 절반이 된다", 6: "정예의 특성이 하나 늘어난다"}

const ROOMS := 6
const ROOM_KO := {"fight": "전투", "elite": "정예", "shop": "상점", "chest": "보물", "spring": "샘", "horde": "소굴", "altar": "제단", "boss": "보스"}
const ROOM_GIFT := {"fight": "축복", "elite": "축복 + 장비", "shop": "장비 구매", "chest": "장비 + 골드", "spring": "생명력 회복", "horde": "적 떼 + 장비", "altar": "피의 거래", "boss": "전리품 확정"}
const ROOM_W := {"fight": 50, "elite": 22, "shop": 12, "chest": 8, "spring": 8, "horde": 14, "altar": 8}

const PLUS := [100, 100, 100, 100, 100, 80, 65, 50, 40, 30] # +n에서 +n+1로 갈 확률
const PLUS_UP := .08
const MATS := [1, 2, 5, 16, 40]

static func grow(ilv: int) -> float: return pow(GROW, ilv - 1)
static func ilv(tier: int, act: int) -> int: return (tier - 1) * 5 + act + 1 # act는 0부터
static func leg_mul(tier: int) -> float: return minf(3.0, 1.0 + .15 * (tier - 1))
static func foe_hp(tier: int, act: int) -> float: return ACT_HP[act] * pow(TIER_HP, tier - 1)
static func foe_dmg(tier: int, act: int) -> float: return ACT_DMG[act] * pow(TIER_DMG, tier - 1)
