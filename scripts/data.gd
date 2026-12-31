class_name D
extends RefCounted
# 모든 수치는 여기에 모은다. 밸런스는 이 파일만 고치면 된다.

const RAR := ["일반", "희귀", "레어", "전설", "유니크", "신화"]
const RCOL := [Color("a8989c"), Color("4fbb62"), Color("3f92f2"), Color("f58a1e"), Color("b455f0"), Color("ff2f63")]
const SLOTS := ["weapon", "helm", "armor", "glove", "boot", "ring", "neck"]
const SLOT_KO := {"weapon": "무기", "helm": "모자", "armor": "옷", "glove": "장갑", "boot": "장화", "ring": "반지", "neck": "목걸이"}
const KINDS := ["sword", "great", "bow"]
const KIND_KO := {"sword": "검", "great": "대검", "bow": "활"}

# 능력치: 이름, 퍼센트 여부
const STAT := {
	"atk": ["공격력", false], "hp": ["생명력", false], "armor": ["방어력", false], "heal": ["처치 시 회복", false],
	"crit": ["치명타 확률", true], "critd": ["치명타 피해", true], "aspd": ["공격 속도", true], "mspd": ["이동 속도", true],
	"skill": ["스킬 피해", true], "cdr": ["재사용 단축", true], "gold": ["골드 획득", true], "luck": ["행운", true],
}
const MORE := {"all": ["모든 피해", true], "guard": ["받는 피해 감소", true], "dashr": ["대시 회복 속도", true]} # 유물로만 오르는 것
const CAP := {"crit": 100, "aspd": 140, "mspd": 45, "cdr": 60, "guard": 60}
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
const AFF_N := [0, 2, 3, 4, 4, 5]
const RAR_MUL := [1.0, 1.12, 1.26, 1.48, 1.68, 1.95]
const GROW := 1.09 # 아이템 레벨 1당

# 장비 드랍표 (%). 일반, 희귀, 레어, 전설, 유니크, 신화
const DROP := {
	"mob": [58.0, 30.0, 11.0, .85, .13, .02], "elite": [0.0, 52.0, 38.0, 8.0, 1.7, .3], "chest": [0.0, 38.0, 47.0, 12.0, 2.5, .5],
	"boss": [0.0, 0.0, 66.0, 25.0, 7.0, 2.0], "shop": [15.0, 42.0, 36.0, 5.8, 1.0, .2], "altar": [0.0, 0.0, 76.0, 18.0, 5.0, 1.0],
}
# 유물 등급표 (%). room 보통 방, elite 정예·소굴, boss 막 보스
const RELIC_DROP := {"room": [45.0, 28.0, 16.0, 7.0, 3.0, 1.0], "elite": [0.0, 46.0, 32.0, 13.5, 6.0, 2.5], "boss": [0.0, 0.0, 56.0, 26.0, 13.0, 5.0]}
const MOB_DROP := .07
const PITY_STEP := .1
const PITY_MAX := 5.0
const BOSS_OWN := .5  # 보스의 전설 이상 중 전용템 비율
const SHOP_OWN := .3
const DEEP_OWN := .2
const DEEP_TIER := 3
const STASH := 200

const NAMES := {
	"sword": ["와플 단검", "막대사탕 검", "설탕유리 세검"], "great": ["밀대", "초코바 대검", "케이크칼"], "bow": ["프레첼 활", "막대사탕 활", "포도맛 활"],
	"helm": ["종이 고깔", "제빵사 모자", "컵케이크 모자"], "armor": ["밀가루 앞치마", "솜사탕 조끼", "와플 갑옷"], "glove": ["주방 장갑", "오븐 장갑", "은박 장갑"],
	"boot": ["밀가루 장화", "민트 장화", "딸기초코 장화"], "ring": ["캐러멜 반지", "블루베리 반지", "하트 사탕 반지"], "neck": ["쿠키 목걸이", "젤리 목걸이", "별사탕 목걸이"],
}
const PRE := {"atk": "매콤한", "hp": "든든한", "armor": "바삭한", "heal": "촉촉한", "crit": "새콤한", "critd": "톡 쏘는", "aspd": "재빠른", "mspd": "폭신한", "skill": "달콤한", "cdr": "상쾌한", "gold": "반짝이는", "luck": "행운의"}

# 고유 아이템. src: any 어디서나, boss1~3 보스 전용, shop 상점 전용, deep 고난도 전용
const UNIQ := {
	"stormboots": {"n": "따끔따끔 장화", "slot": "boot", "r": 3, "src": "any", "fx": "dashbolt", "d": "대시를 시작한 자리에 번개가 떨어진다"},
	"tribow": {"n": "세 갈래 프레첼", "slot": "weapon", "k": "bow", "r": 3, "src": "any", "fx": "critarrow", "d": "치명타가 나면 화살 3발이 더 날아간다"},
	"bloodhelm": {"n": "매운 고추 모자", "slot": "helm", "r": 3, "src": "any", "fx": "rage", "d": "생명력이 낮을수록 공격 속도가 최대 60% 오른다"},
	"mirror": {"n": "설탕유리 갑옷", "slot": "armor", "r": 3, "src": "any", "fx": "thorns", "d": "맞으면 충격파가 터져 주변 적을 밀어낸다"},
	"emberhand": {"n": "크렘브륄레 장갑", "slot": "glove", "r": 3, "src": "any", "fx": "burn", "d": "공격이 적을 불태운다"},
	"windblade": {"n": "솜사탕 바람검", "slot": "weapon", "k": "sword", "r": 3, "src": "any", "fx": "wave", "d": "마지막 타격이 크림 물결을 날린다"},
	"hunterneck": {"n": "왕사탕 메달", "slot": "neck", "r": 4, "src": "any", "fx": "giant", "d": "정예와 보스에게 주는 피해 35% 증가"},
	"earthrend": {"n": "거인의 밀대", "slot": "weapon", "k": "great", "r": 4, "src": "any", "fx": "quake", "d": "마지막 타격이 땅을 갈라 앞쪽을 연달아 폭발시킨다"},
	"stormring": {"n": "별사탕 폭풍", "slot": "ring", "r": 5, "src": "any", "fx": "chain", "d": "5번째 타격마다 번개가 적 4명을 잇는다"},
	"deadring": {"n": "체리 쌍둥이 반지", "slot": "ring", "r": 3, "src": "boss1", "fx": "feast", "d": "처치하면 최대 생명력의 2%를 회복한다"},
	"reaper": {"n": "케이크 대왕의 포크", "slot": "weapon", "k": "great", "r": 4, "src": "boss1", "fx": "souls", "d": "처치하면 크림 유령이 솟아 가까운 적을 쫓는다"},
	"gravemail": {"n": "생일 케이크 예복", "slot": "armor", "r": 5, "src": "boss1", "fx": "revive", "d": "한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다"},
	"glacier": {"n": "빙판 스케이트", "slot": "boot", "r": 3, "src": "boss2", "fx": "dash1", "d": "대시 횟수 +1"},
	"frostblade": {"n": "소다 얼음검", "slot": "weapon", "k": "sword", "r": 4, "src": "boss2", "fx": "frost", "d": "공격이 적을 느리게 하고, 겹치면 얼린다"},
	"everfrost": {"n": "눈꽃 빙수 목걸이", "slot": "neck", "r": 5, "src": "boss2", "fx": "skillnova", "d": "스킬을 쓰면 얼음 폭발이 일어나 적을 얼린다"},
	"abyssbow": {"n": "용의 눈 초코활", "slot": "weapon", "k": "bow", "r": 3, "src": "boss3", "fx": "homing", "d": "화살이 적을 쫓아 휜다"},
	"lordhand": {"n": "용암 초코 장갑", "slot": "glove", "r": 4, "src": "boss3", "fx": "ult", "d": "궁극기가 60% 빨리 찬다"},
	"abysscrown": {"n": "초코 드래곤 왕관", "slot": "helm", "r": 5, "src": "boss3", "fx": "critboom", "d": "치명타가 폭발해 주변 적까지 휩쓴다"},
	"haggle": {"n": "단골손님 조끼", "slot": "armor", "r": 3, "src": "shop", "fx": "haggle", "d": "상점 가격 30% 할인"},
	"midas": {"n": "금화 초콜릿 반지", "slot": "ring", "r": 4, "src": "shop", "fx": "midas", "d": "아직 확정하지 않은 골드가 많을수록 피해 증가, 최대 50%"},
	"gambler": {"n": "초코 주사위 목걸이", "slot": "neck", "r": 5, "src": "shop", "fx": "gamble", "d": "모든 피해가 60%에서 220% 사이로 널뛴다"},
	"shard": {"n": "모래시계 반지", "slot": "ring", "r": 3, "src": "deep", "fx": "timeslow", "d": "공격을 대시로 피하면 1.5초 동안 적이 느려진다"},
	"phoenix": {"n": "불닭 갑옷", "slot": "armor", "r": 4, "src": "deep", "fx": "aura", "d": "몸을 감싼 불길이 가까운 적을 계속 태운다"},
	"doom": {"n": "대왕 뿅망치", "slot": "weapon", "k": "great", "r": 5, "src": "deep", "fx": "reset", "d": "처치할 때마다 스킬 재사용 시간이 1초 준다"},
	"berry_helm": {"n": "딸기 모자", "slot": "helm", "r": 3, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"berry_armor": {"n": "딸기 하트 조끼", "slot": "armor", "r": 3, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"berry_glove": {"n": "딸기 장갑", "slot": "glove", "r": 3, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"berry_boot": {"n": "딸기 장화", "slot": "boot", "r": 3, "src": "set1", "set": "berry", "d": "딸기 크림 세트"},
	"mint_helm": {"n": "민트 뿔모자", "slot": "helm", "r": 3, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"mint_armor": {"n": "민트 눈꽃 외투", "slot": "armor", "r": 3, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"mint_glove": {"n": "민트 장갑", "slot": "glove", "r": 3, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"mint_boot": {"n": "민트 날개 장화", "slot": "boot", "r": 3, "src": "set2", "set": "mint", "d": "민트 빙수 세트"},
	"choco_helm": {"n": "초코 뿔투구", "slot": "helm", "r": 3, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"choco_armor": {"n": "초코 용암 갑옷", "slot": "armor", "r": 3, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"choco_glove": {"n": "초코 발톱", "slot": "glove", "r": 3, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
	"choco_boot": {"n": "초코 발톱 장화", "slot": "boot", "r": 3, "src": "set3", "set": "choco", "d": "용암 초코 세트"},
}
# 세트: 네 부위(모자·옷·장갑·장화). 2개와 4개를 맞추면 힘이 깨어난다. s 능력치, fx 효과
const SETS := {
	"berry": {"n": "딸기 크림", 2: {"d": "생명력 +25%, 처치하면 생명력 2% 회복", "s": {"hpp": 25}, "fx": ["feast"]}, 4: {"d": "공격력 +45%, 처치하면 크림 유령이 솟아 적을 쫓는다", "s": {"atkp": 45}, "fx": ["souls"]}},
	"mint": {"n": "민트 빙수", 2: {"d": "재사용 시간 -15%, 스킬 피해 +25%", "s": {"cdr": 15, "skill": 25}, "fx": []}, 4: {"d": "공격력 +35%, 공격이 적을 얼리고 스킬을 쓰면 얼음이 폭발한다", "s": {"atkp": 35}, "fx": ["frost", "skillnova"]}},
	"choco": {"n": "용암 초코", 2: {"d": "치명타 확률 +12%, 공격이 적을 불태운다", "s": {"crit": 12}, "fx": ["burn"]}, 4: {"d": "공격력 +25%, 치명타 피해 +50%, 치명타가 폭발한다", "s": {"atkp": 25, "critd": 50}, "fx": ["critboom"]}},
}
const SET_OWN := .35 # 전설이 나올 때 그 막의 세트일 비율 (상점 제외)
const SET_COL := Color("17b3a0")
static func tint(it: Dictionary) -> Color: return SET_COL if it.u and UNIQ[it.u].has("set") else RCOL[it.r]
static func rank(it: Dictionary) -> String: return "전설 세트" if it.u and UNIQ[it.u].has("set") else RAR[it.r]
const SRC_KO := {"any": "어디서나", "boss1": "케이크 대왕 전용", "boss2": "빙수 여왕 전용", "boss3": "초코 드래곤 전용", "shop": "상점 전용", "deep": "난이도 3 이상", "set1": "1막 세트", "set2": "2막 세트", "set3": "3막 세트"}

# 유물: 그 판에서만. r 등급, s 능력치, fx 효과, m 최대 겹침. 그림은 r_<이름>
const RELIC := {
	"sugar": {"n": "각설탕", "r": 0, "d": "공격력 +12%", "s": {"atkp": 12}, "m": 5},
	"milk": {"n": "우유 한 잔", "r": 0, "d": "최대 생명력 +15%", "s": {"hpp": 15}, "m": 5},
	"straw": {"n": "사탕 빨대", "r": 0, "d": "공격 속도 +10%", "s": {"aspd": 10}, "m": 5},
	"sprinkle": {"n": "알록달록 스프링클", "r": 0, "d": "치명타 확률 +7%", "s": {"crit": 7}, "m": 5},
	"crumb": {"n": "쿠키 부스러기", "r": 0, "d": "받는 피해 -7%", "s": {"guard": 7}, "m": 4},
	"butter": {"n": "미끌미끌 버터", "r": 0, "d": "이동 속도 +8%", "s": {"mspd": 8}, "m": 3},
	"jam": {"n": "딸기잼", "r": 0, "d": "처치하면 생명력 0.6% 회복", "s": {"kill": .6}, "m": 3},
	"coin": {"n": "초콜릿 금화", "r": 0, "d": "골드 획득 +30%", "s": {"gold": 30}, "m": 3},
	"honey": {"n": "꿀단지", "r": 1, "d": "공격력 +16%, 최대 생명력 +12%", "s": {"atkp": 16, "hpp": 12}, "m": 3},
	"croissant": {"n": "갓 구운 크루아상", "r": 1, "d": "공격 속도 +16%, 이동 속도 +5%", "s": {"aspd": 16, "mspd": 5}, "m": 3},
	"mint": {"n": "페퍼민트 잎", "r": 1, "d": "재사용 시간 -14%", "s": {"cdr": 14}, "m": 3},
	"lemon": {"n": "레몬 조각", "r": 1, "d": "치명타 피해 +45%", "s": {"critd": 45}, "m": 3},
	"espresso": {"n": "에스프레소 샷", "r": 1, "d": "대시 회복 속도 +40%", "s": {"dashr": 40}, "m": 2},
	"clover": {"n": "네잎 젤리", "r": 1, "d": "행운 +50%. 장비와 유물 모두 전설 이상이 잘 나온다", "s": {"luck": 50}, "m": 3},
	"cherry": {"n": "꼭지 달린 체리", "r": 1, "d": "스킬 피해 +35%", "s": {"skill": 35}, "m": 3},
	"cloud": {"n": "구름 솜사탕", "r": 1, "d": "방에 들어설 때마다 생명력 8% 회복", "s": {"rest": 8}, "m": 2},
	"popping": {"n": "톡톡 캔디", "r": 2, "d": "5번째 타격마다 번개가 적 4명을 잇는다", "fx": "chain", "m": 1},
	"chili": {"n": "청양 초콜릿", "r": 2, "d": "공격이 적을 불태운다. 공격력 +10%", "s": {"atkp": 10}, "fx": "burn", "m": 1},
	"ice": {"n": "각얼음", "r": 2, "d": "공격이 적을 느리게 하고, 겹치면 얼린다", "fx": "frost", "m": 1},
	"soda": {"n": "번개 소다", "r": 2, "d": "대시한 자리에 번개가 떨어진다", "fx": "dashbolt", "m": 1},
	"chestnut": {"n": "밤송이", "r": 2, "d": "맞으면 충격파가 터진다. 받는 피해 -10%", "s": {"guard": 10}, "fx": "thorns", "m": 1},
	"shield": {"n": "마카롱 방패", "r": 2, "d": "9초마다 피해를 1번 막아 준다", "fx": "barrier", "m": 1},
	"donut": {"n": "꼬마 도넛들", "r": 2, "d": "도넛 3개가 주위를 돌며 적을 때린다", "fx": "orbit", "m": 1},
	"churro": {"n": "별 추로스", "r": 2, "d": "마지막 타격이 크림 물결을 날린다", "fx": "wave", "m": 1},
	"pudding": {"n": "탱글탱글 푸딩", "r": 3, "d": "한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다", "fx": "revive", "m": 1},
	"birthday": {"n": "생일 케이크", "r": 3, "d": "치명타가 폭발한다. 치명타 확률 +15%", "s": {"crit": 15}, "fx": "critboom", "m": 1},
	"fondue": {"n": "초코 퐁뒤", "r": 3, "d": "처치하면 생명력 2% 회복, 최대 생명력 +25%", "s": {"hpp": 25, "kill": 2}, "m": 1},
	"lava": {"n": "용암 초코 케이크", "r": 3, "d": "몸을 감싼 불길이 가까운 적을 계속 태운다. 스킬 피해 +25%", "s": {"skill": 25}, "fx": "aura", "m": 1},
	"pepper": {"n": "후추통", "r": 3, "d": "처치할 때마다 스킬 재사용 시간이 1초 준다", "fx": "reset", "m": 1},
	"ghost": {"n": "크림 유령", "r": 3, "d": "처치하면 크림 유령이 솟아 가까운 적을 쫓는다", "fx": "souls", "m": 1},
	"hourglass": {"n": "설탕 모래시계", "r": 3, "d": "공격을 대시로 피하면 1.5초 동안 적이 느려진다. 대시 횟수 +1", "fx": "timeslow", "fx2": "dash1", "m": 1},
	"rainbow": {"n": "무지개 왕사탕", "r": 4, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다", "fx": "candy", "m": 1},
	"knife": {"n": "전설의 빵칼", "r": 4, "d": "모든 피해 +35%, 생명력 25% 아래의 일반 적을 바로 처치한다", "s": {"all": 35}, "fx": "execute", "m": 1},
	"wand": {"n": "별사탕 요술봉", "r": 4, "d": "스킬을 쓰면 얼음 폭발이 일어난다. 스킬 피해 +60%", "s": {"skill": 60}, "fx": "skillnova", "m": 1},
	"dice": {"n": "초코 주사위", "r": 4, "d": "앞으로 유물이 4장씩 나온다. 행운 +100%", "s": {"luck": 100}, "fx": "four", "m": 1},
	"tart": {"n": "불사조 타르트", "r": 4, "d": "받는 피해 -25%, 생명력이 40% 아래면 모든 피해 2배", "s": {"guard": 25}, "fx": "berserk", "m": 1},
	"spicy": {"n": "지옥맛 사탕", "r": 4, "d": "공격력 +80%, 공격 속도 +25%, 받는 피해 +15%", "s": {"atkp": 80, "aspd": 25, "guard": -15}, "m": 1},
	"twins": {"n": "생강쿠키 쌍둥이", "r": 5, "d": "대시할 때마다 분신이 남아 5초 동안 함께 싸운다", "fx": "clone", "m": 1},
	"meteor": {"n": "별똥별 사탕비", "r": 5, "d": "1초마다 별똥별이 적에게 떨어져 크게 폭발한다", "fx": "meteor", "m": 1},
	"crown": {"n": "디저트 왕관", "r": 5, "d": "모든 피해 2배, 최대 생명력 +50%", "s": {"all": 100, "hpp": 50}, "m": 1},
	"infinity": {"n": "무한 젤리", "r": 5, "d": "스킬 재사용 시간이 절반이 되고 궁극기가 2배 빨리 찬다", "fx": "infinity", "m": 1},
	"hole": {"n": "블랙홀 도넛", "r": 5, "d": "마지막 타격이 블랙홀을 열어 적을 빨아들이고 갈아 버린다", "fx": "hole", "m": 1},
}

# 무기: 타격마다 [전체 시간, 판정 시점, 배율, 거리, 부채꼴 각도, 전진]
const WEAPON := {
	"sword": {"hits": [[.27, .08, 1.0, 3.0, 2.2, 5.0], [.27, .08, 1.0, 3.0, 2.2, 5.0], [.4, .13, 1.9, 3.7, 3.6, 8.0]], "push": 6.0, "s1": ["빙글빙글 베기", 5.0], "s2": ["사탕 돌진", 7.0]},
	"great": {"hits": [[.46, .17, 1.9, 3.8, 2.5, 5.0], [.46, .17, 1.9, 3.8, 2.5, 5.0], [.66, .28, 3.8, 4.2, 2.8, 8.0]], "push": 13.0, "s1": ["반죽 내려치기", 6.0], "s2": ["폴짝 강타", 8.0]},
	"bow": {"hits": [[.32, .1, 1.0, 16.0, 0.0, -1.0], [.32, .1, 1.0, 16.0, 0.0, -1.0], [.46, .16, 2.2, 18.0, 0.0, -4.0]], "push": 4.0, "s1": ["부채 사격", 5.0], "s2": ["사탕비", 8.0]},
}

# 적: 이름, 생명력, 피해, 속도, 크기, 행동
const FOE := {
	"jelly": ["딸기 젤리", 13, 6, 5.2, .48, "swarm"], "cookie": ["쿠키 병사", 24, 9, 3.7, .55, "melee"], "mallow": ["마시멜로 사수", 18, 8, 3.0, .45, "shoot"], "donut": ["도넛 거인", 80, 15, 2.1, .95, "slam"],
	"pop": ["아이스바 강아지", 24, 10, 5.0, .6, "charge"], "cone": ["콘 사수", 20, 7, 3.0, .5, "fan"], "macaron": ["마카롱 마법사", 24, 11, 2.8, .5, "cast"], "waffle": ["와플 방패병", 80, 14, 2.6, .8, "slam"],
	"choco": ["초코 꼬마악마", 15, 7, 6.0, .42, "swarm"], "popping": ["톡톡 폭탄", 19, 18, 4.6, .5, "bomb"], "espresso": ["에스프레소 술사", 28, 12, 2.8, .52, "cast"], "brownie": ["브라우니 기사", 88, 17, 3.0, .85, "charge"],
}
const ACT := [
	{"n": "딸기 크림 초원", "foes": ["jelly", "cookie", "mallow", "donut"], "small": ["jelly", "cookie"], "boss": "cake", "bn": "케이크 대왕", "song": "meadow", "say": "소풍 나온 디저트들이 깨어났다. 배고픈 건 이제 그쪽이다"},
	{"n": "민트 빙수 설원", "foes": ["pop", "cone", "macaron", "waffle"], "small": ["pop", "cone"], "boss": "sundae", "bn": "빙수 여왕", "song": "snow", "say": "한 입 먹으면 머리가 띵, 두 입 먹으면 꽁꽁. 여왕은 녹는 걸 싫어한다"},
	{"n": "초코 용암 화산", "foes": ["choco", "popping", "espresso", "brownie"], "small": ["choco", "popping"], "boss": "dragon", "bn": "초코 드래곤", "song": "volcano", "say": "모든 초콜릿이 끓어오르는 곳. 용은 카카오 99%다"},
]
const BOSS := {"cake": [2000, 19, 3.4, 1.5], "sundae": [2700, 18, 4.2, 1.35], "dragon": [4100, 23, 3.2, 1.7]} # 생명력, 피해, 속도, 크기
const ELITE := {"swift": "신속", "volatile": "폭발", "shield": "보호막", "vampire": "흡혈", "storm": "번개"}
const ACT_HP := [1.3, 2.9, 5.6]
const ACT_DMG := [1.9, 3.3, 5.0]
const MOB_DMG := 1.25     # 떼로 나오는 적의 피해 보정
const HORDE_HP := .7     # 소굴의 적은 약하고 많다
const ALTAR_HP := .35    # 솥에 바치는 생명력
const TIER_HP := 1.75
const TIER_DMG := 1.55
const TIER_RULE := {2: "정예가 더 자주 나온다", 3: "적의 공격이 빨라진다", 4: "보스가 더 일찍 화를 낸다", 5: "회복량이 절반이 된다", 6: "정예의 특성이 하나 늘어난다"}
const GRAZE := 1.3       # 아슬아슬하게 피하면 줄어드는 스킬 재사용 시간

const ROOMS := 4         # 막마다 보스 앞의 방 수
const ROOM_KO := {"fight": "전투", "elite": "정예", "shop": "상점", "chest": "보물", "spring": "샘", "horde": "소굴", "altar": "마법 솥", "boss": "보스"}
const ROOM_GIFT := {"fight": "유물", "elite": "좋은 유물 + 장비", "shop": "장비 구매", "chest": "장비 + 골드", "spring": "생명력 회복", "horde": "적 떼 · 좋은 유물", "altar": "위험한 거래", "boss": "전리품 확정"}
const ROOM_W := {"fight": 46, "elite": 26, "shop": 12, "chest": 9, "spring": 7, "horde": 20, "altar": 8}

const PLUS := [100, 100, 100, 100, 100, 80, 65, 50, 40, 30] # +n에서 +n+1로 갈 확률
const PLUS_UP := .08
const MATS := [1, 2, 5, 14, 24, 45]
const PRICE := [30, 70, 160, 480, 900, 1700]

static func grow(ilv: int) -> float: return pow(GROW, ilv - 1)
static func ilv(tier: int, act: int) -> int: return (tier - 1) * 5 + act + 1 # act는 0부터
static func leg_mul(tier: int) -> float: return minf(3.0, 1.0 + .15 * (tier - 1))
static func foe_hp(tier: int, act: int) -> float: return ACT_HP[act] * pow(TIER_HP, tier - 1)
static func foe_dmg(tier: int, act: int) -> float: return ACT_DMG[act] * pow(TIER_DMG, tier - 1)
static func page(it: Dictionary) -> String: return it.u if it.u else (it.kind if it.slot == "weapon" else it.slot) + str(mini(it.r, 2)) # 도감의 자리이자 그림 이름
