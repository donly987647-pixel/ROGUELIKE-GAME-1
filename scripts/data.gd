class_name D
extends RefCounted
# 모든 수치는 여기에 모은다. 밸런스는 이 파일만 고치면 된다.

const RAR := ["일반", "희귀", "레어", "전설", "유니크", "신화", "고대", "태초"]
const RCOL := [Color("a8989c"), Color("4fbb62"), Color("3f92f2"), Color("f58a1e"), Color("b455f0"), Color("ff2f63"), Color("00a8c8"), Color("d49a00")]
const SLOTS := ["weapon", "helm", "armor", "glove", "boot", "ring", "neck"]
const SLOT_KO := {"weapon": "무기", "helm": "모자", "armor": "옷", "glove": "장갑", "boot": "장화", "ring": "반지", "neck": "목걸이"}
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
# 부위별 기본 능력치 (아이템 레벨 1, 일반 기준)
const BASE := {
	"sword": {"atk": 12}, "great": {"atk": 15}, "bow": {"atk": 10}, "wand": {"atk": 9}, "dual": {"atk": 9},
	"helm": {"hp": 22, "armor": 5}, "armor": {"hp": 30, "armor": 10}, "glove": {"atk": 3, "armor": 4},
	"boot": {"armor": 5, "hp": 12}, "ring": {"atk": 4}, "neck": {"hp": 16, "atk": 2},
}
# 무작위 옵션 [최소, 최대]. 퍼센트가 아닌 것은 아이템 레벨에 따라 커진다
const AFFIX := {
	"atk": [2, 5], "hp": [10, 22], "armor": [3, 7], "heal": [.5, 1], "crit": [3, 8], "critd": [10, 25], "aspd": [4, 10],
	"mspd": [3, 7], "skill": [8, 18], "cdr": [4, 8], "gold": [8, 20], "luck": [5, 14],
}
const AFF_N := [0, 2, 3, 4, 4, 5, 6, 7]
const RAR_MUL := [1.0, 1.12, 1.26, 1.48, 1.68, 1.95, 2.35, 2.9]
const GROW := 1.09 # 아이템 레벨 1당

# 장비 드랍표 (%). 일반, 희귀, 레어, 전설, 유니크, 신화, 고대, 태초
const DROP := {
	"mob": [58.0, 30.0, 11.0, .85, .13, .0179, .0019, .0002], "elite": [0.0, 52.0, 38.0, 8.0, 1.7, .265, .031, .004], "chest": [0.0, 38.0, 47.0, 12.0, 2.5, .44, .053, .007],
	"boss": [0.0, 0.0, 66.0, 25.0, 7.0, 1.75, .22, .03], "shop": [15.0, 42.0, 36.0, 5.8, 1.0, .18, .018, .002], "altar": [0.0, 0.0, 76.0, 18.0, 5.0, .88, .106, .014],
	"altar2": [0.0, 0.0, 0.0, 84.0, 13.6, 2.19, .19, .02], "altar3": [0.0, 0.0, 0.0, 63.9, 31.0, 4.6, .44, .06],
}
# 유물 등급표 (%). room 보통 방, elite 정예·소굴, boss 막 보스
const RELIC_DROP := {"room": [45.0, 28.0, 16.0, 7.0, 3.0, .95, .045, .005], "elite": [0.0, 46.0, 32.0, 13.5, 6.0, 2.35, .13, .02], "boss": [0.0, 0.0, 56.0, 26.0, 13.0, 4.6, .35, .05]}
const MOB_DROP := .056
const PITY_STEP := .1
const PITY_MAX := 5.0
const BOSS_OWN := .5  # 보스의 전설 이상 중 전용템 비율
const LAND_OWN := .2  # 전설은 여러 보스가 나눠 갖는 지역 것이라 덜 겹치게
const SHOP_OWN := .3
const DEEP_OWN := .2
const DEEP_TIER := 3
const BAG := 120      # 가방의 처음 칸
const BAG_UP := 20    # 한 번 넓힐 때
const BAG_MAX := 6
const STASH := 60     # 창고의 처음 칸
const STASH_UP := 20  # 한 번 넓힐 때
const STASH_MAX := 10
const SELL := .3      # 상점 값의 이만큼에 판다

const NAMES := { # 부위 → 등급 → 생김새 셋
	"sword": [["와플 단검", "바게트 검", "쿠키 나이프"], ["막대사탕 검", "민트바 검", "딸기우유 검"], ["설탕유리 세검", "커스터드 검", "포도 소다 검"]],
	"great": [["밀대", "꽈배기 몽둥이", "나무 주걱"], ["초코바 대검", "딸기바 대검", "생크림 대검"], ["케이크칼", "빙수 대검", "와플 메이스"]],
	"bow": [["프레첼 활", "크래커 활", "시나몬 활"], ["막대사탕 활", "민트초코 활", "레몬 사탕 활"], ["포도맛 활", "딸기맛 활", "소다맛 활"]],
	"wand": [["쿠키 요술봉", "꿀뜨개", "별과자 막대"], ["막대사탕 요술봉", "딸기꽃 요술봉", "솜사탕 요술봉"], ["별사탕 지팡이", "레몬 초승달 봉", "하트 젤리 봉"]],
	"dual": [["와플 쌍단검", "꼬마 포크 한 쌍", "아몬드 쌍단검"], ["막대사탕 쌍단검", "민트초코 쌍단검", "딸기우유 쌍단검"], ["소다 유리 쌍단검", "포도 젤리 쌍단검", "멜론 크림 쌍단검"]],
	"helm": [["종이 고깔", "밀짚 두건", "호두 베레모"], ["제빵사 모자", "딸기 베레모", "민트 비니"], ["컵케이크 모자", "별사탕 중절모", "하트 크림 모자"]],
	"armor": [["밀가루 앞치마", "쌀겨 조끼", "줄무늬 앞치마"], ["솜사탕 조끼", "민트칩 조끼", "망고 조끼"], ["와플 갑옷", "포도 별 갑옷", "소다 하트 갑옷"]],
	"glove": [["주방 장갑", "빵 장갑", "고무장갑"], ["오븐 장갑", "민트 오븐장갑", "별점 장갑"], ["은박 장갑", "포도 별 장갑", "딸기 하트 장갑"]],
	"boot": [["밀가루 장화", "호밀 장화", "양은 장화"], ["민트 장화", "귤 장화", "딸기우유 장화"], ["딸기초코 장화", "포도 장화", "소다 하트 장화"]],
	"ring": [["캐러멜 반지", "올리브 반지", "설탕 반지"], ["블루베리 반지", "민트 살구 반지", "노란 별 반지"], ["하트 사탕 반지", "보라 하트 반지", "소다 보석 반지"]],
	"neck": [["쿠키 목걸이", "체리 목걸이", "우유 하트 목걸이"], ["젤리 목걸이", "민트 방울 목걸이", "귤 소용돌이 목걸이"], ["별사탕 목걸이", "포도 하트 목걸이", "레몬 눈꽃 목걸이"]],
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
	"deadring": {"n": "체리 쌍둥이 반지", "slot": "ring", "r": 3, "src": "boss1", "fx": "feast", "d": "처치하면 최대 생명력의 0.6%를 회복한다"},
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
	"popglove": {"n": "팝콘 장갑", "slot": "glove", "r": 3, "src": "any", "fx": "popkill", "d": "처치한 적이 팝콘처럼 폭발해 주변을 휩쓴다"},
	"jellyboots": {"n": "탱탱 젤리 장화", "slot": "boot", "r": 3, "src": "any", "fx": "dashatk", "d": "대시한 뒤 1.5초 동안 모든 피해 +60%"},
	"cocoaring": {"n": "따뜻한 코코아 반지", "slot": "ring", "r": 3, "src": "any", "fx": "stand", "d": "가만히 서 있으면 1초마다 생명력 3% 회복"},
	"wafflehammer": {"n": "와플 망치", "slot": "weapon", "k": "great", "r": 3, "src": "any", "fx": "first", "d": "생명력이 가득한 적에게 주는 피해 +80%"},
	"cottonneck": {"n": "구름 목걸이", "slot": "neck", "r": 3, "src": "any", "fx": "roomult", "d": "방에 들어설 때마다 궁극기가 35% 찬다"},
	"mintsaber": {"n": "민트초코 쌍날검", "slot": "weapon", "k": "sword", "r": 4, "src": "any", "fx": "double", "d": "공격이 25% 확률로 한 번 더 때린다"},
	"jellobow": {"n": "꼬마 젤리 활", "slot": "weapon", "k": "bow", "r": 4, "src": "any", "fx": "pet", "d": "활에 사는 젤리가 0.9초마다 가까운 적에게 사탕을 쏜다"},
	"popcornhat": {"n": "팝콘 통 모자", "slot": "helm", "r": 4, "src": "any", "fx": "combo", "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%"},
	"candyvest": {"n": "사탕 껍질 망토", "slot": "armor", "r": 4, "src": "any", "fx": "fury", "d": "맞으면 4초 동안 모든 피해 +50%"},
	"prismring": {"n": "무지개 사탕 반지", "slot": "ring", "r": 4, "src": "any", "fx": "candy", "d": "공격 3번마다 사탕 4발이 적을 쫓아간다"},
	"sodaboot": {"n": "소다 제트 장화", "slot": "boot", "r": 4, "src": "any", "fx": "mines", "d": "대시한 자리에 톡톡 폭탄을 두고 간다"},
	"sugarcrown": {"n": "설탕 왕관", "slot": "helm", "r": 5, "src": "any", "fx": "execute", "d": "생명력 25% 아래의 일반 적을 바로 처치한다"},
	"meltarmor": {"n": "퐁뒤 갑옷", "slot": "armor", "r": 5, "src": "any", "fx": "slowfield", "s": {"guard": 15}, "d": "가까운 적이 늘 느려진다. 받는 피해 -15%"},
	"giantglove": {"n": "거대 찹쌀 장갑", "slot": "glove", "r": 5, "src": "any", "fx": "skillreset", "d": "스킬을 쓰면 30% 확률로 바로 다시 쓸 수 있다"},
	"cakehelm": {"n": "생일 케이크 모자", "slot": "helm", "r": 4, "src": "boss1", "fx": "grazeheal", "d": "아슬아슬하게 피하면 생명력 5% 회복"},
	"icebow": {"n": "빙수 여왕의 고드름 활", "slot": "weapon", "k": "bow", "r": 5, "src": "boss2", "fx": ["frost", "critarrow"], "d": "공격이 적을 얼리고, 치명타가 나면 화살 3발이 더 날아간다"},
	"lavasword": {"n": "흐르는 용암검", "slot": "weapon", "k": "sword", "r": 5, "src": "boss3", "fx": ["burn", "wave"], "d": "공격이 적을 불태우고, 마지막 타격이 크림 물결을 날린다"},
	"coupon": {"n": "할인 쿠폰 목걸이", "slot": "neck", "r": 3, "src": "shop", "fx": "goldkill", "d": "처치하면 15% 확률로 골드가 쏟아진다"},
	"vipboot": {"n": "단골손님 구두", "slot": "boot", "r": 4, "src": "shop", "fx": "goldkill", "s": {"luck": 40}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 행운 +40%"},
	"voidneck": {"n": "블랙홀 목걸이", "slot": "neck", "r": 5, "src": "deep", "fx": "hole", "d": "마지막 타격이 블랙홀을 열어 적을 빨아들인다"},
	"clonehelm": {"n": "거울 사탕 모자", "slot": "helm", "r": 5, "src": "deep", "fx": "clone", "d": "대시할 때마다 분신이 남아 5초 동안 함께 싸운다"},
	"nightbow": {"n": "밤하늘 활", "slot": "weapon", "k": "bow", "r": 5, "src": "deep", "fx": "meteor", "d": "1초마다 별똥별이 적에게 떨어져 크게 폭발한다"},
	"honey_helm": {"n": "꿀벌 더듬이 모자", "slot": "helm", "r": 3, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"honey_armor": {"n": "꿀벌 조끼", "slot": "armor", "r": 3, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"honey_glove": {"n": "꿀벌 장갑", "slot": "glove", "r": 3, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"honey_boot": {"n": "꿀벌 장화", "slot": "boot", "r": 3, "src": "set4", "set": "honey", "d": "꿀벌 세트"},
	"star_helm": {"n": "별빛 고깔", "slot": "helm", "r": 3, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"star_armor": {"n": "별빛 로브", "slot": "armor", "r": 3, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"star_glove": {"n": "별빛 장갑", "slot": "glove", "r": 3, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"star_boot": {"n": "별빛 장화", "slot": "boot", "r": 3, "src": "set5", "set": "star", "d": "별빛 마도사 세트"},
	"popwand": {"n": "팝콘 요술봉", "slot": "weapon", "k": "wand", "r": 3, "src": "any", "fx": "popkill", "d": "처치한 적이 팝콘처럼 폭발해 주변을 휩쓴다"},
	"icewand": {"n": "눈꽃 요술봉", "slot": "weapon", "k": "wand", "r": 4, "src": "boss2", "fx": "frost", "s": {"skill": 25}, "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 스킬 피해 +25%"},
	"galaxywand": {"n": "은하수 요술봉", "slot": "weapon", "k": "wand", "r": 5, "src": "deep", "fx": ["chain", "candy"], "d": "5번째 타격마다 번개가 적 4명을 잇고, 공격 3번마다 사탕 4발이 적을 쫓아간다"},
	"chopdual": {"n": "쌍둥이 젓가락", "slot": "weapon", "k": "dual", "r": 3, "src": "any", "fx": "double", "d": "공격이 25% 확률로 한 번 더 때린다"},
	"candledual": {"n": "생일 촛불 단검", "slot": "weapon", "k": "dual", "r": 4, "src": "boss1", "fx": "burn", "s": {"aspd": 15}, "d": "공격이 적을 불태운다. 공격 속도 +15%"},
	"fangdual": {"n": "초코 드래곤 송곳니", "slot": "weapon", "k": "dual", "r": 5, "src": "boss3", "fx": ["critboom", "feast"], "d": "치명타가 폭발해 주변 적까지 휩쓸고, 처치하면 생명력 0.6% 회복"},
	"starboots": {"n": "별똥 장화", "slot": "boot", "r": 3, "src": "boss4", "fx": "mines", "s": {"mspd": 6}, "d": "대시한 자리에 별사탕 폭탄을 두고 간다. 이동 속도 +6%"},
	"moonhammer": {"n": "달토끼 절굿공이", "slot": "weapon", "k": "great", "r": 4, "src": "boss4", "fx": ["quake", "first"], "d": "마지막 타격이 땅을 갈라 폭발시키고, 생명력이 가득한 적에게 피해 +80%"},
	"whalewand": {"n": "별고래 요술봉", "slot": "weapon", "k": "wand", "r": 5, "src": "boss4", "fx": ["homing", "critarrow", "roomult"], "d": "마법이 적을 쫓아 휘고, 치명타가 나면 3발이 더 날아간다. 방에 들어설 때마다 궁극기가 35% 찬다"},
	"cloud_helm": {"n": "구름 베레모", "slot": "helm", "r": 3, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"cloud_armor": {"n": "구름 망토", "slot": "armor", "r": 3, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"cloud_glove": {"n": "구름 장갑", "slot": "glove", "r": 3, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"cloud_boot": {"n": "구름 장화", "slot": "boot", "r": 3, "src": "set6", "set": "cloud", "d": "솜사탕 구름 세트"},
	"nighthat": {"n": "밤의 파티셰 모자", "slot": "helm", "r": 5, "src": "night", "fx": ["timeslow", "combo"], "s": {"all": 15}, "d": "공격을 대시로 피하면 적이 느려지고, 처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 모든 피해 +15%"},
	"nightring": {"n": "그믐달 반지", "slot": "ring", "r": 5, "src": "night", "fx": ["chain", "reset"], "d": "5번째 타격마다 번개가 적 4명을 잇고, 처치할 때마다 스킬 재사용 시간이 1초 준다"},
	"nightdual": {"n": "초승달 케이크칼", "slot": "weapon", "k": "dual", "r": 5, "src": "night", "fx": ["souls", "double"], "s": {"crit": 10}, "d": "처치하면 크림 유령이 솟고, 공격이 25% 확률로 한 번 더 때린다. 치명타 확률 +10%"},
	"o_wand": {"n": "태초의 오로라 요술봉", "slot": "weapon", "k": "wand", "r": 7, "src": "origin", "fx": ["skillnova", "candy", "meteor"], "s": {"all": 25}, "d": "스킬마다 얼음이 폭발하고, 쫓아가는 사탕과 별똥별이 쏟아진다. 모든 피해 +25%"},
	"o_dual": {"n": "태초의 쌍무지개", "slot": "weapon", "k": "dual", "r": 7, "src": "origin", "fx": ["double", "clone", "chain"], "s": {"all": 25}, "d": "공격이 25% 확률로 한 번 더 때리고, 대시하면 분신이 남고, 번개가 적을 잇는다. 모든 피해 +25%"},
	"o_sword": {"n": "태초의 별빛 검", "slot": "weapon", "k": "sword", "r": 7, "src": "origin", "fx": ["wave", "chain", "double"], "s": {"all": 25}, "d": "크림 물결과 번개를 뿌리고, 공격이 25% 확률로 한 번 더 때린다. 모든 피해 +25%"},
	"o_great": {"n": "태초의 은하 밀대", "slot": "weapon", "k": "great", "r": 7, "src": "origin", "fx": ["quake", "hole"], "s": {"all": 25}, "d": "마지막 타격이 땅을 폭발시키고 블랙홀을 연다. 모든 피해 +25%"},
	"o_bow": {"n": "태초의 무지개 활", "slot": "weapon", "k": "bow", "r": 7, "src": "origin", "fx": ["homing", "candy", "critarrow"], "s": {"all": 25}, "d": "화살이 적을 쫓고, 사탕 4발과 화살 3발이 더 날아간다. 모든 피해 +25%"},
	"o_helm": {"n": "태초의 왕관", "slot": "helm", "r": 7, "src": "origin", "fx": ["critboom", "execute"], "s": {"crit": 15}, "d": "치명타가 폭발하고, 생명력 25% 아래의 일반 적을 바로 처치한다. 치명타 확률 +15%"},
	"o_armor": {"n": "태초의 은하 갑옷", "slot": "armor", "r": 7, "src": "origin", "fx": ["barrier", "revive"], "s": {"guard": 20}, "d": "9초마다 피해를 막아 주고, 한 판에 1번 다시 일어선다. 받는 피해 -20%"},
	"o_glove": {"n": "태초의 손길", "slot": "glove", "r": 7, "src": "origin", "fx": ["burn", "frost", "skillreset"], "s": {"skill": 50}, "d": "공격이 불태우고 얼리며, 스킬을 30% 확률로 바로 다시 쓴다. 스킬 피해 +50%"},
	"o_boot": {"n": "태초의 발자국", "slot": "boot", "r": 7, "src": "origin", "fx": ["dash1", "clone", "dashbolt"], "s": {"mspd": 10}, "d": "대시 횟수 +1, 대시할 때마다 분신과 번개가 남는다. 이동 속도 +10%"},
	"o_ring": {"n": "태초의 고리", "slot": "ring", "r": 7, "src": "origin", "fx": ["orbit", "meteor"], "s": {"atkp": 40}, "d": "도넛 3개가 주위를 돌고 별똥별이 쏟아진다. 공격력 +40%"},
	"o_neck": {"n": "태초의 심장", "slot": "neck", "r": 7, "src": "origin", "fx": ["infinity", "souls"], "s": {"hpp": 40}, "d": "스킬 재사용 시간이 절반이 되고, 처치하면 크림 유령이 솟는다. 생명력 +40%"},
	"a_sword": {"n": "고대 설탕 왕의 검", "slot": "weapon", "k": "sword", "r": 6, "src": "ancient", "fx": ["wave", "crusher"], "s": {"all": 18}, "d": "마지막 타격이 크림 물결을 날린다. 8초마다 다음 기본 공격이 4배로 꽂힌다. 모든 피해 +18%"},
	"a_great": {"n": "고대 거인의 소금 망치", "slot": "weapon", "k": "great", "r": 6, "src": "ancient", "fx": ["quake", "pulse"], "s": {"all": 18}, "d": "마지막 타격이 땅을 갈라 폭발시킨다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 모든 피해 +18%"},
	"a_bow": {"n": "고대 태양의 활", "slot": "weapon", "k": "bow", "r": 6, "src": "ancient", "fx": ["homing", "meteor"], "s": {"all": 18}, "d": "쏜 것이 적을 쫓아 휜다. 1초마다 별똥별이 떨어진다. 모든 피해 +18%"},
	"a_wand": {"n": "고대 현자의 별지팡이", "slot": "weapon", "k": "wand", "r": 6, "src": "ancient", "fx": ["skillnova", "chain"], "s": {"all": 18}, "d": "스킬을 쓰면 얼음 폭발이 일어난다. 5번째 타격마다 번개가 적 4명을 잇는다. 모든 피해 +18%"},
	"a_dual": {"n": "고대 그림자 포크", "slot": "weapon", "k": "dual", "r": 6, "src": "ancient", "fx": ["clone", "critboom"], "s": {"all": 18}, "d": "대시할 때마다 분신이 남아 함께 싸운다. 치명타가 폭발한다. 모든 피해 +18%"},
	"a_helm": {"n": "고대 초콜릿 가면", "slot": "helm", "r": 6, "src": "ancient", "fx": ["combo", "execute"], "s": {"crit": 10}, "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 생명력 25% 아래의 일반 적을 바로 처치한다. 치명타 확률 +10%"},
	"a_armor": {"n": "고대 황금 누가 갑옷", "slot": "armor", "r": 6, "src": "ancient", "fx": ["plate", "barrier"], "s": {"hpp": 25}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 9초마다 피해를 1번 막아 준다. 최대 생명력 +25%"},
	"a_glove": {"n": "고대 반죽의 손", "slot": "glove", "r": 6, "src": "ancient", "fx": ["trophy", "burn"], "s": {"skill": 30}, "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 공격이 적을 불태운다. 스킬 피해 +30%"},
	"a_boot": {"n": "고대 바람 과자 장화", "slot": "boot", "r": 6, "src": "ancient", "fx": ["erase", "dash1"], "s": {"mspd": 8}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 대시 횟수 +1. 이동 속도 +8%"},
	"a_ring": {"n": "고대 약속의 반지", "slot": "ring", "r": 6, "src": "ancient", "fx": ["orbit", "encore"], "s": {"atkp": 25}, "d": "도넛 3개가 주위를 돈다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 공격력 +25%"},
	"a_neck": {"n": "고대 시간 사탕", "slot": "neck", "r": 6, "src": "ancient", "fx": ["timeslow", "grit"], "s": {"cdr": 15}, "d": "공격을 대시로 피하면 적이 느려진다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 재사용 시간 -15%"},
	"t_sword": {"n": "태초의 새벽 검", "slot": "weapon", "k": "sword", "r": 7, "src": "origin", "fx": ["crusher", "starfall"], "s": {"all": 35}, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 0.4초마다 별똥별이 쏟아진다. 모든 피해 +35%"},
	"t_bow": {"n": "태초의 해와 달 활", "slot": "weapon", "k": "bow", "r": 7, "src": "origin", "fx": ["homing", "starfall", "double"], "s": {"all": 30}, "d": "쏜 것이 적을 쫓아 휜다. 0.4초마다 별똥별이 쏟아진다. 공격이 25% 확률로 한 번 더 때린다. 모든 피해 +30%"},
	"t_great": {"n": "태초의 천지 국자", "slot": "weapon", "k": "great", "r": 7, "src": "origin", "fx": ["quake", "pulse", "starfall"], "s": {"all": 30}, "d": "마지막 타격이 땅을 갈라 폭발시킨다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 0.4초마다 별똥별이 쏟아진다. 모든 피해 +30%"},
	"t_helm": {"n": "태초의 별무리 투구", "slot": "helm", "r": 7, "src": "origin", "fx": ["hoard", "combo", "encore"], "s": {"crit": 15}, "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%. 처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 궁극기를 쓰면 게이지 35%를 돌려받는다. 치명타 확률 +15%"},
	"t_armor": {"n": "태초의 밤하늘 망토", "slot": "armor", "r": 7, "src": "origin", "fx": ["plate", "grit", "aura"], "s": {"guard": 15}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 몸을 감싼 불길이 가까운 적을 태운다. 받는 피해 -15%"},
	"t_boot": {"n": "태초의 무지개 날개", "slot": "boot", "r": 7, "src": "origin", "fx": ["erase", "dashatk", "mines"], "s": {"mspd": 12}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 대시한 뒤 1.5초 동안 모든 피해 +60%. 대시한 자리에 폭탄을 두고 간다. 이동 속도 +12%"},
	"t_ring": {"n": "태초의 세 소원 반지", "slot": "ring", "r": 7, "src": "origin", "fx": ["trophy", "chain", "reset"], "s": {"atkp": 40}, "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 5번째 타격마다 번개가 적 4명을 잇는다. 처치할 때마다 스킬 재사용 시간이 1초 준다. 공격력 +40%"},
	"t_neck": {"n": "태초의 눈물", "slot": "neck", "r": 7, "src": "origin", "fx": ["ultnova", "encore", "roomult"], "s": {"hpp": 40}, "d": "궁극기를 쓰면 생명력 20% 회복, 둘레의 적이 2초 기절한다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 방에 들어설 때마다 궁극기가 35% 찬다. 최대 생명력 +40%"},
	"sumobelt": {"n": "천하장사 시럽 샅바", "slot": "armor", "r": 4, "src": "b_pancake", "fx": ["plate"], "s": {"guard": 10}, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 받는 피해 -10%"},
	"pantop": {"n": "팬케이크 뒤집개", "slot": "weapon", "k": "great", "r": 5, "src": "b_pancake", "fx": ["quake", "pulse"], "d": "마지막 타격이 땅을 갈라 폭발시킨다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다"},
	"stinger": {"n": "여왕벌 독침", "slot": "weapon", "k": "dual", "r": 4, "src": "b_queenbee", "fx": ["pet", "double"], "d": "0.9초마다 가까운 적에게 사탕을 쏜다. 공격이 25% 확률로 한 번 더 때린다"},
	"royaljelly": {"n": "로열 젤리 왕관", "slot": "helm", "r": 5, "src": "b_queenbee", "fx": ["candy", "feast"], "s": {"hpp": 15}, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 처치하면 생명력 0.6% 회복. 최대 생명력 +15%"},
	"toastglove": {"n": "토스터 장갑", "slot": "glove", "r": 3, "src": "b_toast", "fx": ["burn"], "s": {"atkp": 10}, "d": "공격이 적을 불태운다. 공격력 +10%"},
	"breadbow": {"n": "식빵 석궁", "slot": "weapon", "k": "bow", "r": 5, "src": "b_toast", "fx": ["critarrow", "pulse"], "d": "치명타가 나면 3발이 더 날아간다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다"},
	"rexboot": {"n": "티라노 발도장", "slot": "boot", "r": 4, "src": "b_rex", "fx": ["dashatk"], "s": {"mspd": 5}, "d": "대시한 뒤 1.5초 동안 모든 피해 +60%. 이동 속도 +5%"},
	"rexfang": {"n": "딸기 송곳니 검", "slot": "weapon", "k": "sword", "r": 5, "src": "b_rex", "fx": ["crusher", "burn"], "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 공격이 적을 불태운다"},
	"carrotwand": {"n": "당근 코 요술봉", "slot": "weapon", "k": "wand", "r": 4, "src": "b_snowman", "fx": ["frost", "double"], "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 공격이 25% 확률로 한 번 더 때린다"},
	"scarfneck": {"n": "삼형제 목도리", "slot": "neck", "r": 5, "src": "b_snowman", "fx": ["clone", "frost"], "d": "대시할 때마다 분신이 남아 함께 싸운다. 공격이 적을 느리게 하고, 겹치면 얼린다"},
	"admiral": {"n": "제독의 모자", "slot": "helm", "r": 4, "src": "b_penguin", "fx": ["combo"], "s": {"gold": 30}, "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 골드 획득 +30%"},
	"anchor": {"n": "꽁꽁 닻", "slot": "weapon", "k": "great", "r": 5, "src": "b_penguin", "fx": ["frost", "hole"], "d": "공격이 적을 느리게 하고, 겹치면 얼린다. 마지막 타격이 블랙홀을 연다"},
	"yetiglove": {"n": "예티 털장갑", "slot": "glove", "r": 4, "src": "b_yeti", "fx": ["trophy"], "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%"},
	"yetiarmor": {"n": "예티 털옷", "slot": "armor", "r": 5, "src": "b_yeti", "fx": ["slowfield", "plate"], "s": {"hpp": 20}, "d": "가까운 적이 늘 느려진다. 적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 최대 생명력 +20%"},
	"harpring": {"n": "하프 줄 반지", "slot": "ring", "r": 4, "src": "b_harp", "fx": ["chain"], "s": {"skill": 20}, "d": "5번째 타격마다 번개가 적 4명을 잇는다. 스킬 피해 +20%"},
	"prismbow": {"n": "프리즘 하프 활", "slot": "weapon", "k": "bow", "r": 5, "src": "b_harp", "fx": ["homing", "candy"], "s": {"crit": 8}, "d": "쏜 것이 적을 쫓아 휜다. 공격 3번마다 사탕 4발이 적을 쫓아간다. 치명타 확률 +8%"},
	"rocketfist": {"n": "로켓 주먹", "slot": "glove", "r": 4, "src": "b_golem", "fx": ["crusher"], "d": "8초마다 다음 기본 공격이 4배로 꽂힌다"},
	"golemcore": {"n": "골렘의 심장", "slot": "neck", "r": 5, "src": "b_golem", "fx": ["grit"], "s": {"guard": 15, "hpp": 20}, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 받는 피해 -15%, 최대 생명력 +20%"},
	"pepperring": {"n": "매운맛 반지", "slot": "ring", "r": 4, "src": "b_pepper", "fx": ["burn"], "s": {"crit": 10}, "d": "공격이 적을 불태운다. 치명타 확률 +10%"},
	"trident": {"n": "마왕의 삼지창 봉", "slot": "weapon", "k": "wand", "r": 5, "src": "b_pepper", "fx": ["aura", "critboom"], "d": "몸을 감싼 불길이 가까운 적을 태운다. 치명타가 폭발한다"},
	"whistle": {"n": "기적 소리 호루라기", "slot": "neck", "r": 3, "src": "b_train", "fx": ["enter"], "d": "싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%"},
	"steamboot": {"n": "증기 장화", "slot": "boot", "r": 5, "src": "b_train", "fx": ["dash1", "mines"], "s": {"mspd": 6}, "d": "대시 횟수 +1. 대시한 자리에 폭탄을 두고 간다. 이동 속도 +6%"},
	"inkhook": {"n": "먹물 갈고리", "slot": "weapon", "k": "dual", "r": 4, "src": "b_kraken", "fx": ["souls"], "s": {"aspd": 10}, "d": "처치하면 크림 유령이 적을 쫓는다. 공격 속도 +10%"},
	"suckerring": {"n": "빨판 반지", "slot": "ring", "r": 5, "src": "b_kraken", "fx": ["hole", "chain"], "d": "마지막 타격이 블랙홀을 연다. 5번째 타격마다 번개가 적 4명을 잇는다"},
	"featherboot": {"n": "천둥 깃털 신", "slot": "boot", "r": 4, "src": "b_eclair", "fx": ["dashbolt"], "s": {"mspd": 8}, "d": "대시한 자리에 번개가 떨어진다. 이동 속도 +8%"},
	"boltsword": {"n": "번개 에클레어 검", "slot": "weapon", "k": "sword", "r": 5, "src": "b_eclair", "fx": ["chain", "wave"], "d": "5번째 타격마다 번개가 적 4명을 잇는다. 마지막 타격이 크림 물결을 날린다"},
	"jester": {"n": "광대 모자", "slot": "helm", "r": 4, "src": "b_clown", "fx": ["gamble"], "s": {"luck": 30}, "d": "모든 피해가 60%에서 220% 사이로 널뛴다. 행운 +30%"},
	"balloonsuit": {"n": "풍선 멜빵옷", "slot": "armor", "r": 5, "src": "b_clown", "fx": ["popkill", "revive"], "d": "처치한 적이 폭발한다. 한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다"},
	"sodalamp": {"n": "소다 램프 봉", "slot": "weapon", "k": "wand", "r": 4, "src": "b_genie", "fx": ["candy"], "s": {"cdr": 10}, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 재사용 시간 -10%"},
	"wishring": {"n": "세 가지 소원 반지", "slot": "ring", "r": 5, "src": "b_genie", "fx": ["hoard"], "s": {"luck": 50}, "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%. 행운 +50%"},
	"balletshoe": {"n": "발레 슈즈", "slot": "boot", "r": 4, "src": "b_ballet", "fx": ["erase"], "s": {"cdr": 10}, "d": "대시가 지나간 자리의 적 탄이 사라진다. 재사용 시간 -10%"},
	"gearneck": {"n": "태엽 심장", "slot": "neck", "r": 5, "src": "b_ballet", "fx": ["reset", "encore"], "d": "처치할 때마다 스킬 재사용 시간이 1초 준다. 궁극기를 쓰면 게이지 35%를 돌려받는다"},
	"lemonsword": {"n": "레몬 톡톡 검", "slot": "weapon", "k": "sword", "r": 3, "src": "any", "fx": ["pulse"], "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다"},
	"marshbow": {"n": "마시멜로 활", "slot": "weapon", "k": "bow", "r": 3, "src": "any", "fx": ["first"], "d": "생명력이 가득한 적에게 피해 +80%"},
	"cookievest": {"n": "쿠키 방패 조끼", "slot": "armor", "r": 3, "src": "any", "fx": ["barrier"], "d": "9초마다 피해를 1번 막아 준다"},
	"bellneck": {"n": "딸랑 방울 목걸이", "slot": "neck", "r": 3, "src": "any", "fx": ["enter"], "d": "싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%"},
	"dewring": {"n": "민트 이슬 반지", "slot": "ring", "r": 3, "src": "any", "fx": ["grazeheal"], "d": "아슬아슬하게 피하면 생명력 5% 회복"},
	"cherryhelm": {"n": "체리 폭탄 모자", "slot": "helm", "r": 3, "src": "any", "fx": ["popkill"], "d": "처치한 적이 폭발한다"},
	"forkdual": {"n": "은 포크 한 쌍", "slot": "weapon", "k": "dual", "r": 3, "src": "any", "fx": ["wave"], "d": "마지막 타격이 크림 물결을 날린다"},
	"crushglove": {"n": "호두까기 장갑", "slot": "glove", "r": 4, "src": "any", "fx": ["crusher"], "d": "8초마다 다음 기본 공격이 4배로 꽂힌다"},
	"soapboot": {"n": "비눗방울 장화", "slot": "boot", "r": 4, "src": "any", "fx": ["erase"], "d": "대시가 지나간 자리의 적 탄이 사라진다"},
	"lollidual": {"n": "막대사탕 쌍봉", "slot": "weapon", "k": "dual", "r": 4, "src": "any", "fx": ["candy"], "d": "공격 3번마다 사탕 4발이 적을 쫓아간다"},
	"bellwand": {"n": "종소리 요술봉", "slot": "weapon", "k": "wand", "r": 4, "src": "any", "fx": ["pulse"], "s": {"skill": 20}, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 스킬 피해 +20%"},
	"tigervest": {"n": "호떡 호랑이 조끼", "slot": "armor", "r": 4, "src": "any", "fx": ["trophy"], "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%"},
	"owlneck": {"n": "부엉이 안경 목걸이", "slot": "neck", "r": 4, "src": "any", "fx": ["critarrow"], "s": {"crit": 8}, "d": "치명타가 나면 3발이 더 날아간다. 치명타 확률 +8%"},
	"echoring": {"n": "메아리 반지", "slot": "ring", "r": 5, "src": "any", "fx": ["encore", "skillnova"], "d": "궁극기를 쓰면 게이지 35%를 돌려받는다. 스킬을 쓰면 얼음 폭발이 일어난다"},
	"sunneck": {"n": "해바라기씨 목걸이", "slot": "neck", "r": 5, "src": "any", "fx": ["grit", "stand"], "s": {"hpp": 20}, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 가만히 서 있으면 1초마다 생명력 3% 회복. 최대 생명력 +20%"},
	"ladle": {"n": "은하수 국자", "slot": "weapon", "k": "great", "r": 5, "src": "any", "fx": ["pulse", "hole"], "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 마지막 타격이 블랙홀을 연다"},
	"kingboot": {"n": "임금님 장화", "slot": "boot", "r": 5, "src": "any", "fx": ["dash1", "dashatk"], "d": "대시 횟수 +1. 대시한 뒤 1.5초 동안 모든 피해 +60%"},
	"bubblewand": {"n": "비눗방울 요술봉", "slot": "weapon", "k": "wand", "r": 5, "src": "any", "fx": ["double", "skillnova"], "s": {"skill": 30}, "d": "공격이 25% 확률로 한 번 더 때린다. 스킬을 쓰면 얼음 폭발이 일어난다. 스킬 피해 +30%"},
	"luckyhelm": {"n": "복주머니 모자", "slot": "helm", "r": 4, "src": "shop", "fx": ["goldkill"], "s": {"luck": 60}, "d": "처치하면 15% 확률로 골드가 쏟아진다. 행운 +60%"},
	"mirrorring": {"n": "거울 호수 반지", "slot": "ring", "r": 4, "src": "deep", "fx": ["clone"], "s": {"crit": 8}, "d": "대시할 때마다 분신이 남아 함께 싸운다. 치명타 확률 +8%"},
	"titanglove": {"n": "거인왕의 장갑", "slot": "glove", "r": 5, "src": "deep", "fx": ["trophy", "giant"], "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 정예와 보스에게 주는 피해 +35%"},
	"crunch_helm": {"n": "바삭 기사 투구", "slot": "helm", "r": 3, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"crunch_armor": {"n": "바삭 기사 갑옷", "slot": "armor", "r": 3, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"crunch_glove": {"n": "바삭 기사 건틀릿", "slot": "glove", "r": 3, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"crunch_boot": {"n": "바삭 기사 각반", "slot": "boot", "r": 3, "src": "set7", "set": "crunch", "d": "바삭 기사단 세트"},
	"taro_helm": {"n": "타로 고깔모자", "slot": "helm", "r": 3, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"taro_armor": {"n": "타로 보랏빛 로브", "slot": "armor", "r": 3, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"taro_glove": {"n": "타로 장갑", "slot": "glove", "r": 3, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"taro_boot": {"n": "타로 장화", "slot": "boot", "r": 3, "src": "set8", "set": "taro", "d": "보라 타로 세트"},
	"unicorn_helm": {"n": "유니콘 뿔 머리띠", "slot": "helm", "r": 3, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	"unicorn_armor": {"n": "무지개 갈기 망토", "slot": "armor", "r": 3, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	"unicorn_glove": {"n": "유니콘 장갑", "slot": "glove", "r": 3, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
	"unicorn_boot": {"n": "유니콘 말굽 장화", "slot": "boot", "r": 3, "src": "set9", "set": "unicorn", "d": "무지개 유니콘 세트"},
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
const SET_OWN := .35 # 전설이 나올 때 세트일 비율 (상점 제외)
const SET_TIER := {4: 2, 5: 3, 7: 4, 8: 5, 9: 7} # 막을 가리지 않는 세트가 나오기 시작하는 난이도
const SET_COL := Color("17b3a0")
static func tint(it: Dictionary) -> Color: return SET_COL if it.u and UNIQ[it.u].has("set") else RCOL[it.r]
static func rank(it: Dictionary) -> String: return "전설 세트" if it.u and UNIQ[it.u].has("set") else RAR[it.r]
const SRC_KO := {"any": "어디서나", "boss1": "딸기 초원 보스 전용", "boss2": "빙수 설원 보스 전용", "boss3": "초코 화산 보스 전용", "boss4": "구름섬 보스 전용", "night": "숨은 보스 전용", "shop": "상점 전용", "deep": "난이도 3 이상", "set1": "딸기 초원 세트", "set2": "빙수 설원 세트", "set3": "초코 화산 세트", "set6": "구름섬 세트", "set4": "난이도 2 세트", "set5": "난이도 3 세트", "set7": "난이도 4 세트", "set8": "난이도 5 세트", "set9": "난이도 7 세트", "ancient": "고대 등급", "origin": "태초 등급"}
static func src_ko(s: String) -> String: return BOSS_KO[s.substr(2)] + " 전용" if s.begins_with("b_") else SRC_KO[s]

# 유물: 그 판에서만. r 등급, s 능력치, fx 효과, m 최대 겹침. 그림은 r_<이름>
const RELIC := {
	"sugar": {"n": "각설탕", "r": 0, "d": "공격력 +12%", "s": {"atkp": 12}, "m": 5},
	"milk": {"n": "우유 한 잔", "r": 0, "d": "최대 생명력 +15%", "s": {"hpp": 15}, "m": 5},
	"straw": {"n": "사탕 빨대", "r": 0, "d": "공격 속도 +10%", "s": {"aspd": 10}, "m": 5},
	"sprinkle": {"n": "알록달록 스프링클", "r": 0, "d": "치명타 확률 +7%", "s": {"crit": 7}, "m": 5},
	"crumb": {"n": "쿠키 부스러기", "r": 0, "d": "받는 피해 -7%", "s": {"guard": 7}, "m": 4},
	"butter": {"n": "미끌미끌 버터", "r": 0, "d": "이동 속도 +8%", "s": {"mspd": 8}, "m": 3},
	"jam": {"n": "딸기잼", "r": 0, "d": "처치하면 생명력 0.2% 회복", "s": {"kill": .2}, "m": 3},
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
	"fondue": {"n": "초코 퐁뒤", "r": 3, "d": "처치하면 생명력 0.6% 회복, 최대 생명력 +25%", "s": {"hpp": 25, "kill": .6}, "m": 1},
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
	"latte": {"n": "라떼 한 모금", "r": 0, "d": "대시 회복 속도 +20%", "s": {"dashr": 20}, "m": 3},
	"bubble": {"n": "풍선껌", "r": 0, "d": "스킬 피해 +16%", "s": {"skill": 16}, "m": 5},
	"chips": {"n": "초코칩", "r": 0, "d": "치명타 피해 +20%", "s": {"critd": 20}, "m": 5},
	"syrup": {"n": "바닐라 시럽", "r": 0, "d": "재사용 시간 -6%", "s": {"cdr": 6}, "m": 4},
	"raisin": {"n": "건포도", "r": 0, "d": "행운 +25%", "s": {"luck": 25}, "m": 3},
	"pair": {"n": "마카롱 한 쌍", "r": 1, "d": "공격 속도 +10%, 치명타 확률 +6%", "s": {"aspd": 10, "crit": 6}, "m": 3},
	"pretzel": {"n": "꽈배기 프레첼", "r": 1, "d": "공격력 +10%, 치명타 피해 +25%", "s": {"atkp": 10, "critd": 25}, "m": 3},
	"yogurt": {"n": "플레인 요거트", "r": 1, "d": "최대 생명력 +15%, 받는 피해 -6%", "s": {"hpp": 15, "guard": 6}, "m": 3},
	"peach": {"n": "복숭아 통조림", "r": 1, "d": "최대 생명력 +10%, 방에 들어설 때마다 생명력 5% 회복", "s": {"hpp": 10, "rest": 5}, "m": 2},
	"tea": {"n": "홍차 티백", "r": 1, "d": "재사용 시간 -8%, 스킬 피해 +18%", "s": {"cdr": 8, "skill": 18}, "m": 3},
	"popcorn": {"n": "팝콘 한 통", "r": 2, "d": "처치한 적이 폭발해 주변을 휩쓴다", "fx": "popkill", "m": 1},
	"shoe": {"n": "젤리 롤러스케이트", "r": 2, "d": "대시한 뒤 1.5초 동안 모든 피해 +60%", "fx": "dashatk", "m": 1},
	"cocoa": {"n": "마시멜로 코코아", "r": 2, "d": "가만히 서 있으면 1초마다 생명력 3% 회복", "fx": "stand", "m": 1},
	"kettle": {"n": "끓는 주전자", "r": 2, "d": "방에 들어설 때마다 궁극기가 35% 찬다", "fx": "roomult", "m": 1},
	"bite": {"n": "첫 입 쿠키", "r": 2, "d": "생명력이 가득한 적에게 주는 피해 +80%", "fx": "first", "m": 1},
	"bung": {"n": "화난 붕어빵", "r": 2, "d": "맞으면 4초 동안 모든 피해 +50%", "fx": "fury", "m": 1},
	"piggy": {"n": "저금통 푸딩", "r": 2, "d": "처치하면 15% 확률로 골드가 쏟아진다", "fx": "goldkill", "m": 1},
	"bomb": {"n": "톡톡 폭탄", "r": 2, "d": "대시한 자리에 폭탄을 두고 간다", "fx": "mines", "m": 1},
	"bee": {"n": "꿀벌 친구", "r": 3, "d": "꿀벌이 0.9초마다 가까운 적에게 사탕을 쏜다", "fx": "pet", "m": 1},
	"tower": {"n": "탑 쌓기 케이크", "r": 3, "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%", "fx": "combo", "m": 1},
	"butterfly": {"n": "나비 젤리", "r": 3, "d": "아슬아슬하게 피하면 생명력 5% 회복, 이동 속도 +8%", "s": {"mspd": 8}, "fx": "grazeheal", "m": 1},
	"popsicle": {"n": "쌍쌍바", "r": 3, "d": "공격이 25% 확률로 한 번 더 때린다", "fx": "double", "m": 1},
	"dryice": {"n": "드라이아이스", "r": 3, "d": "가까운 적이 늘 느려진다. 받는 피해 -10%", "s": {"guard": 10}, "fx": "slowfield", "m": 1},
	"spatula": {"n": "마법 주걱", "r": 4, "d": "스킬을 쓰면 30% 확률로 바로 다시 쓸 수 있다. 스킬 피해 +30%", "s": {"skill": 30}, "fx": "skillreset", "m": 1},
	"spoon": {"n": "거인의 숟가락", "r": 4, "d": "정예와 보스에게 주는 피해 +35%, 공격력 +40%", "s": {"atkp": 40}, "fx": "giant", "m": 1},
	"wasabi": {"n": "고추냉이 떡", "r": 4, "d": "치명타 확률 +25%, 치명타 피해 +70%", "s": {"crit": 25, "critd": 70}, "m": 1},
	"ticket": {"n": "황금 초대권", "r": 4, "d": "행운 +80%, 골드 획득 +100%, 처치하면 15% 확률로 골드가 쏟아진다", "s": {"luck": 80, "gold": 100}, "fx": "goldkill", "m": 1},
	"parfait": {"n": "시간의 파르페", "r": 5, "d": "가까운 적이 늘 느려지고, 공격을 대시로 피하면 1.5초 동안 모든 적이 느려진다. 재사용 시간 -25%, 모든 피해 +40%", "s": {"cdr": 25, "all": 40}, "fx": ["slowfield", "timeslow"], "m": 1},
	"galaxy": {"n": "우주 사탕", "r": 5, "d": "번개, 치명타 폭발, 쫓아가는 사탕이 한꺼번에 깨어난다", "fx": ["chain", "critboom", "candy"], "m": 1},
	"bigheart": {"n": "대왕 젤리 심장", "r": 5, "d": "최대 생명력 2배, 처치하면 생명력 0.5% 회복, 한 판에 1번 다시 일어선다", "s": {"hpp": 100, "kill": .5}, "fx": "revive", "m": 1},
	"marsh": {"n": "구운 마시멜로", "r": 0, "d": "최대 생명력 +8%, 받는 피해 -4%", "s": {"hpp": 8, "guard": 4}, "m": 5},
	"bean": {"n": "젤리빈", "r": 0, "d": "공격력 +6%, 치명타 확률 +4%", "s": {"atkp": 6, "crit": 4}, "m": 5},
	"wafer": {"n": "웨하스", "r": 0, "d": "공격 속도 +6%, 이동 속도 +4%", "s": {"aspd": 6, "mspd": 4}, "m": 4},
	"match": {"n": "생일 초", "r": 0, "d": "모든 피해 +6%", "s": {"all": 6}, "m": 5},
	"matcha": {"n": "말차 가루", "r": 1, "d": "재사용 시간 -8%, 대시 회복 속도 +25%", "s": {"cdr": 8, "dashr": 25}, "m": 3},
	"maple": {"n": "메이플 시럽", "r": 1, "d": "모든 피해 +12%", "s": {"all": 12}, "m": 3},
	"cheese": {"n": "크림치즈", "r": 1, "d": "받는 피해 -8%, 방에 들어설 때마다 생명력 4% 회복", "s": {"guard": 8, "rest": 4}, "m": 2},
	"orange": {"n": "귤 한 봉지", "r": 1, "d": "치명타 확률 +6%, 방에 들어설 때마다 생명력 4% 회복", "s": {"crit": 6, "rest": 4}, "m": 2},
	"bell": {"n": "딸랑 방울", "r": 1, "d": "행운 +25%, 골드 획득 +25%", "s": {"luck": 25, "gold": 25}, "m": 3},
	"drum": {"n": "사탕 북", "r": 2, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다", "fx": ["pulse"], "m": 1},
	"alarm": {"n": "쿠키 알람시계", "r": 2, "d": "싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%", "fx": ["enter"], "m": 1},
	"top": {"n": "팽이 과자", "r": 2, "d": "대시가 지나간 자리의 적 탄이 사라진다", "fx": ["erase"], "m": 1},
	"album": {"n": "스티커 앨범", "r": 2, "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%", "fx": ["hoard"], "m": 1},
	"nutcracker": {"n": "호두까기 인형", "r": 2, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다", "fx": ["crusher"], "m": 1},
	"platecookie": {"n": "갑옷 쿠키", "r": 2, "d": "적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다", "fx": ["plate"], "m": 1},
	"medal": {"n": "사냥꾼 메달", "r": 3, "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 공격력 +15%", "s": {"atkp": 15}, "fx": ["trophy"], "m": 1},
	"mic": {"n": "반짝이 마이크", "r": 3, "d": "궁극기를 쓰면 생명력 20% 회복, 둘레의 적이 2초 기절한다", "fx": ["ultnova"], "m": 1},
	"battery": {"n": "사탕 건전지", "r": 3, "d": "궁극기를 쓰면 게이지 35%를 돌려받는다", "fx": ["encore"], "m": 1},
	"magnet": {"n": "자석 젤리", "r": 3, "d": "스킬 피해 +30%, 재사용 시간 -15%", "s": {"skill": 30, "cdr": 15}, "m": 1},
	"umbrella": {"n": "사탕 우산", "r": 3, "d": "대시가 지나간 자리의 적 탄이 사라진다. 받는 피해 -18%", "s": {"guard": 18}, "fx": ["erase"], "m": 1},
	"sauce": {"n": "불닭 소스", "r": 3, "d": "공격이 적을 불태운다. 처치한 적이 폭발한다", "fx": ["burn", "popkill"], "m": 1},
	"orb": {"n": "용의 여의주 사탕", "r": 4, "d": "공격이 적을 불태운다. 공격력 +60%", "s": {"atkp": 60}, "fx": ["burn"], "m": 1},
	"grail": {"n": "초코 성배", "r": 4, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 최대 생명력 +40%", "s": {"hpp": 40}, "fx": ["grit"], "m": 1},
	"mask": {"n": "가면무도회 가면", "r": 4, "d": "치명타 확률 +20%, 모든 피해 +30%", "s": {"crit": 20, "all": 30}, "m": 1},
	"cuckoo": {"n": "뻐꾸기 시계", "r": 4, "d": "처치할 때마다 스킬 재사용 시간이 1초 준다. 재사용 시간 -15%", "s": {"cdr": 15}, "fx": ["reset"], "m": 1},
	"jar": {"n": "끝없는 사탕 통", "r": 4, "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 공격 속도 +20%", "s": {"aspd": 20}, "fx": ["candy"], "m": 1},
	"starjar": {"n": "별을 담은 병", "r": 5, "d": "0.4초마다 별똥별이 쏟아진다", "fx": ["starfall"], "m": 1},
	"throne": {"n": "젤리 왕좌", "r": 5, "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%. 모든 피해 +60%", "s": {"all": 60}, "fx": ["hoard"], "m": 1},
	"heartcake": {"n": "하트 케이크", "r": 5, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 최대 생명력 +80%, 받는 피해 -20%", "s": {"hpp": 80, "guard": 20}, "fx": ["grit"], "m": 1},
	"blender": {"n": "무적의 믹서", "r": 5, "d": "도넛 3개가 주위를 돈다. 12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 모든 피해 +50%", "s": {"all": 50}, "fx": ["orbit", "pulse"], "m": 1},
	"baton": {"n": "대마법사의 지휘봉", "r": 5, "d": "궁극기를 쓰면 생명력 20% 회복, 둘레의 적이 2초 기절한다. 궁극기를 쓰면 게이지 35%를 돌려받는다. 스킬 피해 +80%", "s": {"skill": 80}, "fx": ["ultnova", "encore"], "m": 1},
	"a_recipe": {"n": "고대의 레시피", "r": 6, "d": "모든 피해 +150%", "s": {"all": 150}, "m": 1},
	"a_sand": {"n": "고대 모래시계", "r": 6, "d": "공격을 대시로 피하면 적이 느려진다. 스킬 재사용 시간이 절반이 되고 궁극기가 2배 빨리 찬다. 모든 피해 +50%", "s": {"all": 50}, "fx": ["timeslow", "infinity"], "m": 1},
	"a_seed": {"n": "설탕나무 씨앗", "r": 6, "d": "정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%. 최대 생명력 +100%, 공격력 +80%", "s": {"hpp": 100, "atkp": 80}, "fx": ["trophy"], "m": 1},
	"a_eye": {"n": "초코 신의 눈", "r": 6, "d": "치명타가 폭발한다. 치명타 확률 +50%, 치명타 피해 +150%", "s": {"crit": 50, "critd": 150}, "fx": ["critboom"], "m": 1},
	"a_bell": {"n": "고대의 종", "r": 6, "d": "12번째 타격마다 커다란 파동이 둘레를 휩쓴다. 싸움이 시작되면 4초 동안 적이 느려지고 모든 피해 +60%. 9초마다 피해를 1번 막아 준다. 모든 피해 +60%", "s": {"all": 60}, "fx": ["pulse", "enter", "barrier"], "m": 1},
	"a_egg": {"n": "고대 용의 알", "r": 6, "d": "대시할 때마다 분신이 남아 함께 싸운다. 처치하면 크림 유령이 적을 쫓는다. 0.9초마다 가까운 적에게 사탕을 쏜다. 모든 피해 +50%", "s": {"all": 50}, "fx": ["clone", "souls", "pet"], "m": 1},
	"o_sugar": {"n": "태초의 설탕 한 알", "r": 7, "d": "모든 피해 +300%", "s": {"all": 300}, "m": 1},
	"o_star": {"n": "태초의 별", "r": 7, "d": "0.4초마다 별똥별이 쏟아진다. 5번째 타격마다 번개가 적 4명을 잇는다. 공격 3번마다 사탕 4발이 적을 쫓아간다. 모든 피해 +100%", "s": {"all": 100}, "fx": ["starfall", "chain", "candy"], "m": 1},
	"o_oven": {"n": "태초의 오븐", "r": 7, "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 공격이 적을 불태운다. 치명타가 폭발한다. 공격력 +200%", "s": {"atkp": 200}, "fx": ["crusher", "burn", "critboom"], "m": 1},
	"o_bite": {"n": "태초의 한 입", "r": 7, "d": "방마다 1번, 쓰러질 피해를 생명력 1로 버틴다. 적 12마리를 처치할 때마다 다음 피해를 1번 막아 준다. 최대 생명력 +200%, 받는 피해 -30%, 모든 피해 +100%", "s": {"hpp": 200, "guard": 30, "all": 100}, "fx": ["grit", "plate"], "m": 1},
}

# 무기: 타격마다 [전체 시간, 판정 시점, 배율, 거리, 부채꼴 각도, 전진]
const WEAPON := {
	"sword": {"hits": [[.27, .08, 1.35, 3.4, 2.4, 5.0], [.27, .08, 1.35, 3.4, 2.4, 5.0], [.4, .13, 2.8, 4.1, 3.8, 8.0]], "push": 6.0},
	"great": {"hits": [[.46, .17, 1.9, 3.8, 2.5, 5.0], [.46, .17, 1.9, 3.8, 2.5, 5.0], [.66, .28, 3.8, 4.2, 2.8, 8.0]], "push": 13.0},
	"bow": {"hits": [[.32, .1, 1.0, 16.0, 0.0, -1.0], [.32, .1, 1.0, 16.0, 0.0, -1.0], [.46, .16, 2.2, 18.0, 0.0, -4.0]], "push": 4.0},
	"wand": {"hits": [[.36, .1, .95, 13.0, 0.0, 0.0], [.36, .1, .95, 13.0, 0.0, 0.0], [.52, .18, 1.6, 13.0, 0.0, -2.0]], "push": 3.0},
	"dual": {"hits": [[.2, .05, .65, 2.7, 2.6, 6.0], [.2, .05, .65, 2.7, 2.6, 6.0], [.32, .09, 1.15, 3.1, 4.4, 9.0]], "push": 4.0},
}

# 적: 이름, 생명력, 피해, 속도, 크기, 행동
# 무기 기술: 무기마다 다섯 가지 중 둘을 고른다. 처음 둘은 처음부터 안다
# k 무기, n 이름, d 설명, cd 재사용(초), cost 레시피 조각, at 나가는 때, mv 쓰는 동안의 움직임
const SKILL := {
	"spin": {"k": "sword", "n": "빙글빙글 베기", "d": "제자리에서 4번 돌며 둘레를 벤다. 번마다 공격력 115% 피해", "cd": 5.0, "cost": 0},
	"rush": {"k": "sword", "n": "사탕 돌진", "d": "무적으로 꿰뚫고 지나가며 360% 피해. 0.5초 기절", "cd": 7.0, "cost": 0},
	"gale": {"k": "sword", "n": "솜사탕 검기", "d": "멀리 나가는 검기 3줄기. 줄기마다 170% 피해, 모두 꿰뚫는다", "cd": 5.5, "cost": 15},
	"guard": {"k": "sword", "n": "설탕 방패", "d": "0.8초 동안 무적. 끝나면 240% 피해로 터지고, 공격을 막아 내면 520%로 받아친다", "cd": 7.0, "cost": 25},
	"flit": {"k": "sword", "n": "번개 디저트", "d": "가까운 적 6마리를 차례로 순간 이동하며 벤다. 번마다 210% 피해, 그동안 무적", "cd": 10.0, "cost": 40},
	"slam": {"k": "great", "n": "반죽 내려치기", "d": "앞쪽 넓은 땅에 460% 피해. 0.8초 기절", "cd": 6.0, "cost": 0, "at": .22, "mv": .1},
	"leap": {"k": "great", "n": "폴짝 강타", "d": "적에게 뛰어들어 420% 피해. 0.6초 기절", "cd": 8.0, "cost": 0, "at": .22, "mv": .1},
	"crack": {"k": "great", "n": "땅 가르기", "d": "앞으로 6번 줄지어 터진다. 번마다 300% 피해, 0.5초 기절", "cd": 7.0, "cost": 15, "at": .22, "mv": .1},
	"shout": {"k": "great", "n": "든든한 함성", "d": "둘레의 적을 1.5초 기절시킨다. 생명력 8% 회복, 5초 동안 피해 +50%", "cd": 13.0, "cost": 25, "at": .15, "mv": .3},
	"whirl": {"k": "great", "n": "꽈배기 팽이", "d": "걸어 다니며 11번 돈다. 번마다 95% 피해. 대시로 멈출 수 있다", "cd": 9.0, "cost": 40, "at": .15},
	"fan": {"k": "bow", "n": "부채 사격", "d": "앞으로 화살 9발. 발마다 115% 피해, 4마리까지 꿰뚫는다", "cd": 5.0, "cost": 0},
	"rain": {"k": "bow", "n": "사탕비", "d": "고른 자리에 10번 쏟아진다. 번마다 75% 피해, 적이 느려진다", "cd": 8.0, "cost": 0},
	"flip": {"k": "bow", "n": "공중제비 사격", "d": "뒤로 물러나며 화살 5발을 110% 피해로 쏜다. 있던 자리는 260% 피해로 터진다", "cd": 6.0, "cost": 15},
	"snipe": {"k": "bow", "n": "왕사탕 저격", "d": "줄지어 선 적을 모두 꿰뚫는 한 발. 700% 피해", "cd": 7.0, "cost": 25, "at": .3, "mv": .1},
	"buddy": {"k": "bow", "n": "젤리 포수", "d": "7초 동안 함께 쏘는 젤리를 세운다. 발마다 62% 피해, 2마리까지", "cd": 9.0, "cost": 40},
	"roller": {"k": "wand", "n": "왕사탕 굴리기", "d": "커다란 사탕이 굴러가며 0.4초마다 130% 피해를 주고 밀어낸다. 끝에서 200% 피해로 터진다", "cd": 5.5, "cost": 0},
	"pop": {"k": "wand", "n": "톡톡 폭죽", "d": "고른 자리에서 폭죽이 3번 터진다. 번마다 170% 피해, 0.4초 기절", "cd": 6.5, "cost": 0},
	"hop": {"k": "wand", "n": "별빛 순간이동", "d": "움직이는 쪽으로 순간 이동한다. 떠난 자리와 닿은 자리가 200% 피해로 터진다", "cd": 5.5, "cost": 15},
	"beam": {"k": "wand", "n": "무지개 광선", "d": "1.3초 동안 앞을 꿰뚫는 광선을 쏜다. 12번, 번마다 75% 피해. 대시로 멈출 수 있다", "cd": 8.0, "cost": 25, "mv": .35},
	"well": {"k": "wand", "n": "소용돌이 사탕", "d": "적을 2초 동안 한곳으로 빨아들이며 0.2초마다 70% 피해. 마지막에 250% 피해", "cd": 11.0, "cost": 40},
	"cross": {"k": "dual", "n": "엇갈려 베기", "d": "무적으로 앞을 가르며 2번 벤다. 번마다 170% 피해", "cd": 4.5, "cost": 0},
	"toss": {"k": "dual", "n": "단검 부메랑", "d": "단검 7자루를 던진다. 90% 피해로 모두 꿰뚫고, 돌아오며 한 번 더 벤다", "cd": 5.5, "cost": 0},
	"jam": {"k": "dual", "n": "딸기잼 바르기", "d": "6초 동안 기본 공격 피해 +40%, 벨 때마다 생명력 0.4% 회복", "cd": 12.0, "cost": 15},
	"shade": {"k": "dual", "n": "그림자 분신", "d": "분신 둘이 2.5초 동안 함께 싸운다. 번마다 120% 피해", "cd": 9.0, "cost": 25},
	"dance": {"k": "dual", "n": "사탕 칼춤", "d": "1.1초 동안 무적으로 빠르게 누비며 10번 벤다. 번마다 80% 피해", "cd": 10.0, "cost": 40, "mv": 1.25},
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
	"antqueen": ["설탕 여왕개미", 68, 12, 3.4, .85, "trick"], "honeybear": ["꿀단지 곰", 80, 14, 2.8, .9, "trick"], "snowroll": ["눈덩이 다람쥐", 66, 12, 4.0, .8, "trick"], "blender": ["빙수기 대장", 78, 13, 2.6, .85, "trick"],
	"churroking": ["츄러스 용", 78, 14, 4.2, .85, "trick"], "oven": ["화덕 괴물", 86, 15, 2.2, 1.0, "trick"], "stargazer": ["별자리 마녀", 64, 12, 3.0, .75, "trick"], "drum": ["천둥북 너구리", 78, 13, 2.8, .9, "trick"],
}
const CHIEF := ["antqueen", "honeybear", "snowroll", "blender", "churroking", "oven", "stargazer", "drum"] # 정예로만 나온다
const TIP := { # 처음 만나면 띄우는 말
	"ant": "설탕 개미: 가로세로로 줄이 맞으면 들이받습니다. 비스듬히 서세요", "bee": "꿀벌 사탕: 둘레를 돌다 곧게 꽂힙니다. 옆으로 피하세요", "sprout": "딸기 두더지싹: 땅속에서는 안 맞습니다. 나왔을 때 치세요", "snail": "크림 달팽이: 지나간 크림을 밟으면 느려집니다",
	"ice": "각얼음 미끄럼이: 벽까지 미끄러지고, 깨지면 조각이 튑니다", "mirror": "거울 양갱: 내 걸음을 거꾸로 따라 하고 반대편에서도 쏩니다", "igloo": "빙수 이글루: 문이 닫혀 있으면 단단합니다. 문을 열 때 치세요", "bat": "고드름 박쥐: 머리 위로 오면 고드름이 떨어집니다",
	"chili": "불고추 폭주족: 지나간 자리가 뜨겁습니다", "smore": "스모어 짝꿍: 둘 사이의 뜨거운 끈을 피하세요. 하나가 쓰러지면 울컥합니다", "churro": "츄러스 지렁이: 마디를 때려도 아파합니다", "volcano": "뿜뿜 화산이: 다 뿜고 지쳤을 때 더 아파합니다",
	"halo": "별고리 유령: 둘레의 별을 한꺼번에 던집니다", "teddy": "풍선 곰: 때리면 멀리 튕기고, 터지면 탄이 튑니다", "wind": "바람개비 새: 바람으로 밀고 당깁니다. 먼저 잡으세요", "ufo": "솜사탕 접시: 십자 빛줄기를 쏩니다. 대각선으로 피하세요",
	"antqueen": "일개미를 부르고 벽에서 꺾어 들이받는다", "honeybear": "꿀에 발이 묶이지 않게", "snowroll": "눈덩이는 구를수록 커진다", "blender": "빨아들이면 반대쪽으로 뛰어라", "churroking": "세 번 연달아 덮친다. 몸통도 때릴 수 있다", "oven": "불길이 한쪽에서 쓸고 온다", "stargazer": "별자리를 잇는 선이 차례로 터진다", "drum": "북소리의 빈틈으로 빠져나가라"}
const DYE := { # 이따금 섞이는 색다른 잡몹: 빛깔, 생명력, 크기, 빠르기
	"gold": [Color(1.5, 1.25, .45), 1.6, 1.0, 1.15], "giant": [Color(.8, .72, 1.1), 2.6, 1.35, .8], "mini": [Color(.75, 1.3, .8), .55, .72, 1.4], "burst": [Color(.6, .95, 1.6), 1.2, 1.0, 1.0], "sticky": [Color(1.05, .85, .5), 1.3, 1.1, .95]}
const DYE_ODDS := .06
# 지역. 앞의 셋이 기본이고, 4번째 구름섬은 막 하나를 대신해서 나온다. 마지막은 숨은 보스의 방
const ACT := [
	{"n": "딸기 크림 초원", "foes": ["jelly", "cookie", "mallow", "donut", "roll", "cup"], "more": ["ant", "bee", "sprout", "snail"], "chief": ["antqueen", "honeybear"], "small": ["jelly", "cookie"], "boss": ["cake", "mole", "pancake", "queenbee", "toast", "rex"], "song": "meadow", "say": "소풍 나온 디저트들이 깨어났다. 배고픈 건 이제 그쪽이다"},
	{"n": "민트 빙수 설원", "foes": ["pop", "cone", "macaron", "waffle", "mochi", "boba"], "more": ["ice", "mirror", "igloo", "bat"], "chief": ["snowroll", "blender"], "small": ["pop", "cone"], "boss": ["sundae", "gelato", "snowman", "penguin", "yeti", "harp"], "song": "snow", "say": "한 입 먹으면 머리가 띵, 두 입 먹으면 꽁꽁. 이곳 주인은 녹는 걸 싫어한다"},
	{"n": "초코 용암 화산", "foes": ["choco", "popping", "espresso", "brownie", "wisp", "fount"], "more": ["chili", "smore", "churro", "volcano"], "chief": ["churroking", "oven"], "small": ["choco", "popping"], "boss": ["dragon", "fondue", "golem", "pepper", "train", "kraken"], "song": "volcano", "say": "모든 초콜릿이 끓어오르는 곳. 공기까지 카카오 99%다"},
	{"n": "별사탕 구름섬", "foes": ["starlet", "bunny", "floaty", "thunder", "comet", "lamb"], "more": ["halo", "teddy", "wind", "ufo"], "chief": ["stargazer", "drum"], "small": ["starlet", "bunny"], "boss": ["moon", "whale", "eclair", "clown", "genie", "ballet"], "song": "sky", "say": "솜사탕 구름 위에 별사탕이 쏟아진다. 발밑은 폭신하지만 떨어지면 끝이다"},
	{"n": "달빛 주방", "foes": ["starlet", "comet", "floaty", "thunder", "wisp", "bunny"], "more": ["halo", "mirror", "churro", "ufo"], "chief": ["stargazer", "oven"], "small": ["starlet", "choco"], "boss": ["night"], "song": "night", "say": "모두가 잠든 밤, 아무도 모르는 주방에 불이 켜졌다. 초대장은 달빛 조각 셋"},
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
const MOON := 3            # 달빛 조각을 이만큼 모으면 달빛 주방이 열린다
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
const ACT_HP := [1.3, 2.9, 5.6]
const ACT_DMG := [1.9, 3.3, 5.0]
const MOB_DMG := 1.25     # 떼로 나오는 적의 피해 보정
const HORDE_HP := .7     # 소굴의 적은 약하고 많다
const POT := [ # 마법 솥: 오래 저을수록 많이 잃고 크게 얻는다. 생명력, 장비 추첨, 유물 추첨
	{"n": "살짝 젓는다", "hp": .15, "item": "altar", "relic": "room", "d": "레어 이상 장비 1개 + 유물"},
	{"n": "푹 끓인다", "hp": .35, "item": "altar2", "relic": "elite", "d": "전설 이상 장비 1개 + 좋은 유물"},
	{"n": "바닥까지 졸인다", "hp": .55, "item": "altar3", "relic": "boss", "d": "전설 이상 장비 1개, 유니크가 잘 나온다 + 보스급 유물"}]
const TIER_HP := 1.75
const TIER_DMG := 1.55
const TIER_RULE := {2: "정예가 더 자주 나온다", 3: "적의 공격이 빨라진다", 4: "보스가 더 일찍 화를 낸다", 5: "회복량이 절반이 된다", 6: "정예의 특성이 하나 늘어난다",
	7: "화난 보스가 부하를 부른다", 8: "쓰러진 적이 가끔 폭탄을 남긴다", 9: "싸우는 동안 하늘에서 사탕이 떨어진다", 10: "적의 공격이 한층 더 빨라진다", 11: "방마다 정예가 하나 더 나온다", 12: "대시가 30% 느리게 찬다"}
const GRAZE := 1.3       # 아슬아슬하게 피하면 줄어드는 스킬 재사용 시간

const ROOMS := 4         # 막마다 보스 앞의 방 수
const ROOM_KO := {"fight": "전투", "elite": "정예", "shop": "상점", "chest": "보물", "spring": "샘", "horde": "소굴", "altar": "마법 솥", "boss": "보스",
	"hold": "버티기", "thief": "황금 도둑", "trap": "함정", "event": "수상한 만남"}
const ROOM_GIFT := {"fight": "유물", "elite": "좋은 유물 + 장비", "shop": "장비 구매", "chest": "장비 + 골드", "spring": "생명력 회복", "horde": "적 떼 · 좋은 유물", "altar": "생명력으로 전설 장비 + 유물", "boss": "전리품 확정",
	"hold": "%d초 버티면 좋은 유물" % HOLD, "thief": "잡으면 골드 + 장비", "trap": "굴러오는 사탕 · 장비", "event": "선택에 따라 달라진다"}
const ROOM_W := {"fight": 30, "elite": 22, "shop": 12, "chest": 7, "spring": 6, "horde": 13, "altar": 6, "hold": 13, "thief": 12, "trap": 13, "event": 14}
const FIGHTS := ["fight", "elite", "horde", "boss", "hold", "thief", "trap"] # 싸우는 방
const GOOD_ROOMS := ["elite", "horde", "hold"] # 끝나면 좋은 유물
const HOLD := 25          # 버티기 시간(초)
const THIEF := 22         # 도둑이 달아나기까지

# 비밀 레시피: 방을 깰 때마다 조각이 모이고, 져도 남는다
const NOTE := {"fight": 2, "elite": 3, "horde": 4, "hold": 4, "thief": 3, "trap": 3, "event": 1, "altar": 3, "chest": 1, "spring": 1, "shop": 1, "boss": 10} # 막마다 +1, 보스는 +5
# 이름, 설명(%d는 단계만큼 곱한 수), 단계마다 드는 조각, 단계마다 오르는 것
const NOTE_FALL := 2     # 쓰러져도 이만큼은 받는다
const COOK := {
	"rice": {"n": "든든한 밥심", "d": "생명력 +%d%%", "k": 4, "cost": [10, 20, 38, 64, 100], "s": {"hpp": 4}},
	"hand": {"n": "요리사의 손맛", "d": "공격력 +%d%%", "k": 3, "cost": [12, 24, 44, 74, 115], "s": {"atkp": 3}},
	"step": {"n": "가벼운 발걸음", "d": "대시 회복 속도 +%d%%", "k": 10, "cost": [14, 34, 70], "s": {"dashr": 10}},
	"lunch": {"n": "모험 도시락", "d": ["출발할 때 유물 1개를 고른다", "출발할 때 좋은 유물 1개를 고른다"], "cost": [30, 120]},
	"taste": {"n": "까다로운 입맛", "d": "유물 다시 뽑기 판마다 %d번", "k": 1, "cost": [20, 60, 120]},
	"rest": {"n": "달콤한 휴식", "d": "방에 들어갈 때 생명력 +%d%%", "k": 1, "cost": [16, 44, 90], "s": {"rest": 1}},
	"purse": {"n": "단골 손님", "d": "골드 획득 +%d%%", "k": 8, "cost": [10, 28, 60], "s": {"gold": 8}},
	"dough": {"n": "행운의 반죽", "d": "고급 아이템 확률 +%d%%", "k": 6, "cost": [18, 48, 100], "s": {"luck": 6}},
	"spring": {"n": "용수철 신발", "d": "대시 횟수 +%d", "k": 1, "cost": [150], "fx": "dash1"},
}
# 수상한 만남: 말, 그림, 고를 것들 [단추, 설명, 치르는 것, 얻는 것]
const EVENT := {
	"fairy": {"n": "배고픈 요정", "say": "반짝이는 거 있어? 주면 나도 좋은 거 줄게!", "o": [["골드를 준다", "가진 미확정 골드의 절반을 주고 좋은 유물 1개를 고른다", {"gold": .5}, {"relic": "elite"}]]},
	"oven": {"n": "펄펄 끓는 오븐", "say": "뜨거운 오븐 안에서 무언가 반짝인다.", "o": [["손을 넣는다", "생명력 25%를 잃고 장비 1개를 얻는다", {"hp": .25}, {"item": "chest"}], ["불을 쬔다", "이번 판 동안 공격력 +10%, 생명력 -8%", {}, {"mod": {"atkp": 10, "hpp": -8}}]]},
	"twins": {"n": "쌍둥이 상자", "say": "하나는 선물, 하나는 장난이래. 어느 쪽일까?", "o": [["왼쪽 상자", "절반은 장비 1개, 절반은 정예와 싸운다", {}, {"flip": 1}], ["오른쪽 상자", "절반은 장비 1개, 절반은 정예와 싸운다", {}, {"flip": 1}]]},
	"trader": {"n": "유물 수집가", "say": "그 유물, 내 것과 바꾸지 않을래? 더 좋은 거야!", "o": [["바꾼다", "가장 낮은 등급의 유물 1개를 한 등급 높은 것으로 바꾼다", {"swap": 1}, {}]]},
	"cake": {"n": "정체 모를 케이크", "say": "아무도 없는 식탁에 케이크 한 조각. 냄새는 좋다.", "o": [["한입에 먹는다", "생명력 +12%를 이번 판 동안 얻는다. 대신 이동 속도 -6%", {}, {"mod": {"hpp": 12, "mspd": -6}}], ["조금만 먹는다", "생명력 25%를 회복한다", {}, {"heal": .25}]]},
	"duel": {"n": "결투장", "say": "한판 붙자! 이기면 내 보물을 주지!", "o": [["받아들인다", "정예 둘과 싸운다. 이기면 좋은 유물과 장비를 얻는다", {}, {"duel": 2}]]},
	"lost": {"n": "길 잃은 꼬마 젤리", "say": "집에 가는 길을 잃어버렸어요...", "o": [["간식을 나눠 준다", "재료 3개를 주고 레시피 조각 12개를 얻는다", {"mats": 3}, {"note": 12}], ["길을 알려 준다", "레시피 조각 4개를 얻는다", {}, {"note": 4}]]},
}

# +n에서 +n+1로 갈 때 [성공, 파괴] %. 나머지는 실패(그대로). +10까지는 부서지지 않는다
const PLUS := [[100, 0], [100, 0], [100, 0], [100, 0], [100, 0], [90, 0], [80, 0], [70, 0], [60, 0], [50, 0],
	[45, 2], [40, 3], [35, 4], [30, 5], [27, 6], [24, 7], [21, 8], [18, 9], [15, 10], [12, 12]]
const PLUS_COST := 1.28 # 한 단계마다 골드가 이만큼 곱해진다
static func plus(n: int) -> float: return 1.0 + .08 * mini(n, 10) + .11 * clampi(n - 10, 0, 5) + .15 * maxi(n - 15, 0) # 기본 능력치 배수
static func plus_col(n: int) -> Color: return Color("ffe070") if n < 10 else Color("ffb040") if n < 15 else Color("ff9cf0") if n < 20 else Color("a8fff4")
const MATS := [1, 2, 5, 14, 24, 45, 90, 200]
const SIP := [.012, .03] # 처치·베기로 되찾는 생명력은 1초에 이만큼, 한꺼번에는 이만큼까지
const FEAST := .006
const PRICE := [30, 70, 160, 480, 900, 1700, 4200, 12000]

static func grow(ilv: int) -> float: return pow(GROW, ilv - 1)
static func ilv(tier: int, act: int) -> int: return (tier - 1) * 5 + act + 1 # act는 0부터
static func leg_mul(tier: int) -> float: return minf(3.0, 1.0 + .15 * (tier - 1))
static func foe_hp(tier: int, act: int) -> float: return ACT_HP[act] * pow(TIER_HP, tier - 1)
static func foe_dmg(tier: int, act: int) -> float: return ACT_DMG[act] * pow(TIER_DMG, tier - 1)
# 끝없는 탑: 층마다 방 둘과 보스. 세 층마다 난이도 규칙이 하나씩 는다. run.deep은 1부터 세는 층
const DEEP_ROOMS := 2
const DEEP_HP := 1.75
const DEEP_DMG := 1.36
const DEEP_GIFT := 5 # 이만큼 새 기록을 세울 때마다 유니크 이상 장비
static func rooms(run: Dictionary) -> int: return DEEP_ROOMS if run.get("deep", 0) else ROOMS
static func lv(run: Dictionary) -> int: return ilv(run.base, 0) + roundi((run.deep - 1) * 1.7) if run.get("deep", 0) else ilv(run.tier, run.act)
static func hp(run: Dictionary) -> float: return foe_hp(run.base, 0) * pow(DEEP_HP, run.deep - 1) if run.get("deep", 0) else foe_hp(run.tier, run.act)
static func dmg(run: Dictionary) -> float: return foe_dmg(run.base, 0) * pow(DEEP_DMG, run.deep - 1) if run.get("deep", 0) else foe_dmg(run.tier, run.act)
static func where(run: Dictionary) -> String: return "%d층" % run.deep if run.get("deep", 0) else "숨은 막" if run.get("secret", false) else "%d막" % (run.act + 1)

# 유물 조합: 둘을 함께 지니면 깨어난다
const COMBO := {
	"cereal": {"n": "시리얼 아침밥", "r": ["milk", "crumb"], "d": "받는 피해 -10%, 방에 들어설 때마다 생명력 6% 회복", "s": {"guard": 10, "rest": 6}},
	"butter": {"n": "허니버터", "r": ["honey", "butter"], "d": "공격력 +25%, 이동 속도 +6%", "s": {"atkp": 25, "mspd": 6}},
	"toast": {"n": "잼 바른 크루아상", "r": ["jam", "croissant"], "d": "공격 속도 +18%, 처치하면 생명력 0.2% 회복", "s": {"aspd": 18, "kill": .2}},
	"mintchoco": {"n": "민트초코", "r": ["mint", "chips"], "d": "재사용 시간 -12%, 치명타 피해 +40%", "s": {"cdr": 12, "critd": 40}},
	"lemontea": {"n": "레몬 홍차", "r": ["lemon", "tea"], "d": "스킬 피해 +35%, 치명타 확률 +8%", "s": {"skill": 35, "crit": 8}},
	"affogato": {"n": "아포가토", "r": ["espresso", "latte"], "d": "대시 횟수 +1", "fx": "dash1"},
	"party": {"n": "두근두근 파티", "r": ["sprinkle", "bubble"], "d": "치명타 확률 +10%, 스킬 피해 +25%", "s": {"crit": 10, "skill": 25}},
	"sweet": {"n": "당 충전", "r": ["sugar", "syrup"], "d": "공격력 +20%, 방에 들어설 때마다 궁극기가 35% 찬다", "s": {"atkp": 20}, "fx": "roomult"},
	"float": {"n": "구름 코코아", "r": ["cloud", "cocoa"], "d": "최대 생명력 +30%, 받는 피해 -10%", "s": {"hpp": 30, "guard": 10}},
	"fizz": {"n": "톡톡 소다", "r": ["popping", "soda"], "d": "대시한 자리에 폭탄도 두고 간다. 공격력 +20%", "s": {"atkp": 20}, "fx": "mines"},
	"bingsu": {"n": "체리 빙수", "r": ["ice", "cherry"], "d": "스킬을 쓰면 얼음 폭발이 일어나 적을 얼린다", "fx": "skillnova"},
	"dip": {"n": "추로스 찍먹", "r": ["churro", "fondue"], "d": "모든 피해 +25%, 공격이 적을 불태운다", "s": {"all": 25}, "fx": "burn"},
	"shop": {"n": "도넛 가게", "r": ["donut", "coin"], "d": "처치할 때마다 그 방에서 모든 피해 +2%, 최대 50%. 골드 획득 +50%", "s": {"gold": 50}, "fx": "combo"},
	"farm": {"n": "꿀벌 농장", "r": ["bee", "honey"], "d": "공격 3번마다 사탕 4발이 적을 쫓아간다", "fx": "candy"},
	"treasure": {"n": "보물 사냥꾼", "r": ["clover", "piggy"], "d": "행운 +60%, 골드 획득 +60%", "s": {"luck": 60, "gold": 60}},
	"movie": {"n": "영화관 세트", "r": ["popcorn", "pretzel"], "d": "치명타가 폭발해 주변 적까지 휩쓴다", "fx": "critboom"},
	"street": {"n": "겨울 길거리", "r": ["bung", "chestnut"], "d": "맞아도 덜 아프다. 받는 피해 -18%, 최대 생명력 +20%", "s": {"guard": 18, "hpp": 20}},
	"volcano": {"n": "화산 폭발", "r": ["chili", "lava"], "d": "모든 피해 +30%, 처치한 적이 폭발한다", "s": {"all": 30}, "fx": "popkill"},
	"hell": {"n": "불지옥 한 입", "r": ["spicy", "wasabi"], "d": "모든 피해 +60%", "s": {"all": 60}},
	"starry": {"n": "별 헤는 밤", "r": ["meteor", "rainbow"], "d": "모든 피해 +60%, 재사용 시간 -15%", "s": {"all": 60, "cdr": 15}},
	"smores": {"n": "스모어", "r": ["marsh", "chips"], "d": "최대 생명력 +15%, 치명타 피해 +35%", "s": {"hpp": 15, "critd": 35}},
	"brunch": {"n": "팬케이크 브런치", "r": ["maple", "butter"], "d": "모든 피해 +20%, 이동 속도 +6%", "s": {"all": 20, "mspd": 6}},
	"greenlatte": {"n": "말차 라떼", "r": ["matcha", "latte"], "d": "재사용 시간 -10%, 대시 회복 속도 +40%", "s": {"cdr": 10, "dashr": 40}},
	"cheesecake": {"n": "치즈케이크", "r": ["cheese", "crumb"], "d": "받는 피해 -10%, 최대 생명력 +20%", "s": {"guard": 10, "hpp": 20}},
	"band": {"n": "사탕 악단", "r": ["drum", "top"], "d": "8초마다 다음 기본 공격이 4배로 꽂힌다. 모든 피해 +15%", "s": {"all": 15}, "fx": "crusher"},
	"vitamin": {"n": "비타민 충전", "r": ["orange", "tea"], "d": "스킬 피해 +30%, 치명타 확률 +8%", "s": {"skill": 30, "crit": 8}},
	"concert": {"n": "앙코르 콘서트", "r": ["mic", "battery"], "d": "방에 들어설 때마다 궁극기가 35% 찬다. 스킬 피해 +50%", "s": {"skill": 50}, "fx": "roomult"},
	"hunt": {"n": "괴물 사냥꾼", "r": ["medal", "nutcracker"], "d": "정예와 보스에게 주는 피해 +35%. 공격력 +20%", "s": {"atkp": 20}, "fx": "giant"},
	"fireroad": {"n": "불닭 챌린지", "r": ["sauce", "chili"], "d": "모든 피해 +35%", "s": {"all": 35}},
	"ball": {"n": "가면무도회", "r": ["mask", "dice"], "d": "모든 피해 +50%, 행운 +40%", "s": {"all": 50, "luck": 40}},
	"clockshop": {"n": "시계 가게", "r": ["cuckoo", "hourglass"], "d": "재사용 시간 -20%, 모든 피해 +25%", "s": {"cdr": 20, "all": 25}},
	"milkyway": {"n": "은하수", "r": ["starjar", "meteor"], "d": "모든 피해 +100%", "s": {"all": 100}},
	"wedding": {"n": "결혼 피로연", "r": ["heartcake", "grail"], "d": "한 판에 1번, 쓰러지는 대신 생명력 40%로 일어선다. 최대 생명력 +60%", "s": {"hpp": 60}, "fx": "revive"},
	"bedtime": {"n": "꿈나라", "r": ["alarm", "cloud"], "d": "방에 들어설 때마다 생명력 6% 회복, 모든 피해 +15%", "s": {"rest": 6, "all": 15}},
	"stickers": {"n": "수집가의 방", "r": ["album", "raisin"], "d": "행운 +60%, 모든 피해 +15%", "s": {"luck": 60, "all": 15}},
	"genesis": {"n": "태초의 만찬", "r": ["o_sugar", "a_recipe"], "d": "모든 피해 +200%, 최대 생명력 +100%", "s": {"all": 200, "hpp": 100}},
}
static func pairs(id: String) -> Array: return COMBO.keys().filter(func(k): return id in COMBO[k].r) # 이 유물이 든 조합

# 의뢰: 무엇을(n 이름, d 설명), k 세는 기록, g 목표들, z 보상 크기, ic 그림
const QUEST := {
	"clean": {"n": "간식 대청소", "d": "적 %d마리 물리치기", "k": "kills", "g": [250, 500], "z": 1.0, "ic": "u_fight"},
	"elite": {"n": "덩치 큰 손님", "d": "정예 %d마리 물리치기", "k": "elites", "g": [4, 8], "z": 1.2, "ic": "u_elite"},
	"boss": {"n": "대장을 혼내 줘", "d": "보스 %d번 물리치기", "k": "bosses", "g": [2, 4], "z": 1.7, "ic": "u_boss"},
	"dodge": {"n": "종이 한 장 차이", "d": "아슬아슬하게 %d번 피하기", "k": "grazes", "g": [15, 30], "z": 1.0, "ic": "u_s_dash"},
	"horde": {"n": "소굴 소탕", "d": "소굴 %d번 정리하기", "k": "room_horde", "g": [1, 2], "z": 1.2, "ic": "u_horde"},
	"hold": {"n": "버티기 장인", "d": "버티기 방 %d번 살아남기", "k": "room_hold", "g": [1, 2], "z": 1.2, "ic": "u_hold"},
	"thief": {"n": "도둑 잡기", "d": "황금 도둑 %d번 잡기", "k": "thieves", "g": [1, 2], "z": 1.4, "ic": "u_thief"},
	"trap": {"n": "사탕 볼링", "d": "함정 방 %d번 지나기", "k": "room_trap", "g": [1, 2], "z": 1.0, "ic": "u_trap"},
	"meet": {"n": "길 위의 인연", "d": "수상한 만남 %d번 겪기", "k": "room_event", "g": [1, 3], "z": .9, "ic": "u_event"},
	"relic": {"n": "유물 수집가", "d": "유물 %d개 고르기", "k": "picks", "g": [10, 18], "z": 1.0, "ic": "u_chest"},
	"combo": {"n": "맛의 조화", "d": "유물 시너지 %d번 깨우기", "k": "combos", "g": [1, 3], "z": 1.5, "ic": "u_stamp"},
	"shiny": {"n": "반짝이는 것", "d": "전설 이상 장비 %d개 줍기", "k": "legends", "g": [1, 3], "z": 1.5, "ic": "u_stamp"},
	"forge": {"n": "단단하게 굽기", "d": "강화 %d번 성공하기", "k": "forged", "g": [4, 8], "z": 1.0, "ic": "u_s_atk"},
	"sell": {"n": "가게 돕기", "d": "장비 %d개 팔기", "k": "sold", "g": [6, 12], "z": .8, "ic": "u_shop"},
	"ult": {"n": "화려한 솜씨", "d": "궁극기 %d번 쓰기", "k": "ults", "g": [8, 15], "z": 1.0, "ic": "u_stamp"},
	"full": {"n": "끝까지 가 보자", "d": "모험 %d번 완주하기", "k": "clears", "g": [1, 1], "z": 2.4, "ic": "u_boss"},
	"climb": {"n": "탑 오르기", "d": "끝없는 탑 %d층 정리하기", "k": "floors", "g": [3, 6], "z": 1.9, "ic": "u_tower"},
	"k_sword": {"n": "검 솜씨 자랑", "d": "검으로 보스 %d번 물리치기", "k": "k_sword", "g": [1, 2], "z": 1.6, "ic": "i_sword1"},
	"k_great": {"n": "대검 솜씨 자랑", "d": "대검으로 보스 %d번 물리치기", "k": "k_great", "g": [1, 2], "z": 1.6, "ic": "i_great1"},
	"k_bow": {"n": "활 솜씨 자랑", "d": "활로 보스 %d번 물리치기", "k": "k_bow", "g": [1, 2], "z": 1.6, "ic": "i_bow1"},
	"k_wand": {"n": "마법봉 솜씨 자랑", "d": "마법봉으로 보스 %d번 물리치기", "k": "k_wand", "g": [1, 2], "z": 1.6, "ic": "i_wand1"},
	"k_dual": {"n": "쌍단검 솜씨 자랑", "d": "쌍단검으로 보스 %d번 물리치기", "k": "k_dual", "g": [1, 2], "z": 1.6, "ic": "i_dual1"},
}
const STAMPS := 5 # 도장을 이만큼 모으면 특별 상자

static func page(it: Dictionary) -> String: return it.u if it.u else (it.kind if it.slot == "weapon" else it.slot) + str(mini(it.r, 2)) + ["", "b", "c"][it.get("x", 0)] # 도감의 자리이자 그림 이름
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
	"pirate": {"n": "큰손 장사꾼", "ic": "u_gold", "d": "골드 획득 +60%, 행운 +30%", "s": {"gold": 60, "luck": 30}, "how": "장비 50개 팔기", "need": ["sold", 50]},
	"boba": {"n": "단골손님", "ic": "u_shop", "d": "받는 피해 -12%, 방에 들어설 때마다 생명력 5% 회복", "s": {"guard": 12, "rest": 5}, "how": "명예의 전당에서 구입", "need": ["", 0], "cost": 4000},
	"wizard": {"n": "베테랑 용사", "ic": "r_wand", "d": "스킬 피해 +35%, 궁극기가 60% 빨리 찬다", "s": {"skill": 35}, "fx": "ult", "how": "난이도 2 완주", "need": ["tier", 3]},
	"king": {"n": "도감 박사", "ic": "u_bag", "d": "모든 피해 +15%, 행운 +40%", "s": {"all": 15, "luck": 40}, "how": "도감 장비 70가지 채우기", "need": ["gear", 70]},
	"pudding": {"n": "신화를 주운 자", "ic": "r_crown", "d": "유물이 4장씩 나온다", "fx": "four", "how": "신화 이상 장비 확정하기", "need": ["myth", 1]},
	"cloud": {"n": "구름 위의 용사", "ic": "r_cloud", "d": "이동 속도 +10%, 대시한 뒤 1.5초 동안 모든 피해 +60%", "s": {"mspd": 10}, "fx": "dashatk", "how": "구름섬 보스 물리치기", "need": ["sky", 1]},
	"night": {"n": "달을 삼킨 용사", "ic": "r_hole", "d": "모든 피해 +25%, 치명타 피해 +40%. 적을 처치하면 크림 유령이 솟는다", "s": {"all": 25, "critd": 40}, "fx": "souls", "how": "숨은 보스 물리치기", "need": ["b_night", 1]},
	"unicorn": {"n": "왕국의 영웅", "ic": "u_heart", "d": "공격 3번마다 사탕 4발이 적을 쫓아간다. 모든 피해 +20%", "s": {"all": 20}, "fx": "candy", "how": "난이도 5 완주", "need": ["tier", 6]},
	"smith": {"n": "망치의 달인", "ic": "u_mats", "d": "공격력 +22%", "s": {"atkp": 22}, "how": "장비를 +15까지 강화하기", "need": ["top_plus", 15]},
	"hunter": {"n": "현상금 사냥꾼", "ic": "u_boss", "d": "정예와 보스에게 주는 피해 +35%", "fx": "giant", "how": "서로 다른 보스 12종 물리치기", "need": ["bosskinds", 12]},
	"slayer": {"n": "보스들의 악몽", "ic": "u_boss", "d": "모든 피해 +30%. 정예와 보스를 처치할 때마다 이번 판 동안 공격력 +4%, 최대 80%", "s": {"all": 30}, "fx": "trophy", "how": "모든 보스 물리치기", "need": ["bosskinds", 25]},
	"climber": {"n": "탑을 오르는 자", "ic": "u_tower", "d": "받는 피해 -15%, 방에 들어설 때마다 생명력 4% 회복", "s": {"guard": 15, "rest": 4}, "how": "끝없는 탑 15층", "need": ["floor", 15]},
	"summit": {"n": "구름을 뚫은 자", "ic": "u_tower", "d": "모든 피해 +35%, 최대 생명력 +20%", "s": {"all": 35, "hpp": 20}, "how": "끝없는 탑 40층", "need": ["floor", 40]},
	"relicist": {"n": "고대를 만난 자", "ic": "r_a_recipe", "d": "지닌 유물 하나마다 모든 피해 +2%, 최대 60%", "fx": "hoard", "how": "고대 이상 장비 확정하기", "need": ["antique", 1]},
	"first": {"n": "태초의 용사", "ic": "r_o_star", "d": "모든 피해 +40%. 0.4초마다 별똥별이 쏟아진다", "s": {"all": 40}, "fx": "starfall", "how": "태초 장비 확정하기", "need": ["genesis", 1]},
	"lv30": {"n": "든든한 용사", "ic": "u_heart", "d": "최대 생명력 +25%, 공격력 +12%", "s": {"hpp": 25, "atkp": 12}, "how": "용사 레벨 30", "need": ["level", 30]},
	"lv100": {"n": "전설의 용사", "ic": "u_power", "d": "모든 피해 +30%, 행운 +40%", "s": {"all": 30, "luck": 40}, "how": "용사 레벨 100", "need": ["level", 100]},
	"chef2": {"n": "맛의 달인", "ic": "u_altar", "d": "스킬 피해 +30%, 치명타 확률 +8%", "s": {"skill": 30, "crit": 8}, "how": "유물 시너지 20가지 깨우기", "need": ["combokinds", 20]},
	"tamer": {"n": "펫 대장", "ic": "p_hamster_0", "d": "모든 피해 +12%, 이동 속도 +6%", "s": {"all": 12, "mspd": 6}, "how": "펫 15마리 만나기", "need": ["petkinds", 15]},
	"rich": {"n": "백만장자", "ic": "r_coin", "d": "골드 획득 +150%, 행운 +50%", "s": {"gold": 150, "luck": 50}, "how": "장비 800개 팔기", "need": ["sold", 800]},
	"regular": {"n": "개근상 용사", "ic": "u_stamp", "d": "행운 +70%", "s": {"luck": 70}, "how": "오늘의 수배범 10번 잡기", "need": ["wanted", 10]},
}

# 펫: 보스가 떨어뜨린 알에서 태어나 모험을 따라다닌다. 한 마리만 데려간다
# r 귀함(0 흔함, 1 귀함, 2 아주 귀함), d 하는 일(%s에 숫자), s 능력치 [처음, 단계마다], act 스스로 하는 일, pow [처음, 단계마다], cd 쉬는 시간(초)
const PET := {
	"hamster": {"n": "모찌 햄스터", "r": 0, "d": "골드 획득 +%s%%. 멀리 떨어진 골드와 재료도 물어 온다", "s": {"gold": [20, 6]}, "act": "fetch"},
	"chick": {"n": "푸딩 병아리", "r": 0, "d": "방에 들어설 때마다 생명력 %s%% 회복", "s": {"rest": [4, .9]}},
	"cat": {"n": "별사탕 고양이", "r": 0, "d": "1.1초마다 가까운 적에게 공격력 %s%% 피해의 별사탕을 던진다", "act": "shoot", "pow": [60, 14], "cd": 1.1},
	"turtle": {"n": "멜론빵 거북이", "r": 0, "d": "받는 피해 -%s%%", "s": {"guard": [4, 1]}},
	"fox": {"n": "빙수 여우", "r": 1, "d": "4초마다 눈덩이를 터뜨려 둘레의 적에게 공격력 %s%% 피해를 주고 느리게 한다", "act": "frost", "pow": [120, 26], "cd": 4.0},
	"drake": {"n": "아기 초코 용", "r": 1, "d": "3초마다 불을 뿜어 앞의 적에게 공격력 %s%% 피해를 주고 불태운다", "act": "fire", "pow": [150, 34], "cd": 3.0},
	"lamb": {"n": "구름 아기 양", "r": 1, "d": "행운 +%s%%. 전설 이상이 더 잘 나온다", "s": {"luck": [15, 4]}},
	"owl": {"n": "밤하늘 부엉이", "r": 2, "d": "모든 피해 +%s%%. 2초마다 달빛을 쏘아 적 3마리를 꿰뚫는다", "s": {"all": [8, 1.8]}, "act": "moon", "pow": [130, 28], "cd": 2.0, "fly": true, "say": "all"},
	"duck": {"n": "푸딩 오리", "r": 0, "d": "이동 속도 +%s%%", "s": {"mspd": [3, 0.8]}},
	"mouse": {"n": "치즈 생쥐", "r": 0, "d": "치명타 확률 +%s%%", "s": {"crit": [4, 1]}},
	"frog": {"n": "멜론 개구리", "r": 0, "d": "공격 속도 +%s%%", "s": {"aspd": [5, 1.2]}},
	"snail": {"n": "롤케이크 달팽이", "r": 0, "d": "최대 생명력 +%s%%", "s": {"hpp": [6, 1.4]}},
	"hedgehog": {"n": "밤송이 고슴도치", "r": 0, "d": "2.6초마다 몸을 털어 공격력 %s%% 피해의 가시 8개를 사방으로 쏜다", "act": "spike", "pow": [55, 12], "cd": 2.6},
	"penguin": {"n": "꼬마 펭귄", "r": 1, "d": "스킬 재사용 시간 -%s%%", "s": {"cdr": [5, 1]}},
	"bee": {"n": "꿀벌 배달부", "r": 1, "d": "0.7초마다 가까운 적에게 공격력 %s%% 피해의 꿀 방울을 쏜다", "act": "shoot", "pow": [46, 11], "cd": 0.7, "fly": true},
	"bat": {"n": "초코 박쥐", "r": 1, "d": "2.4초마다 번개를 불러 적 5마리에게 공격력 %s%% 피해를 준다", "act": "bolt", "pow": [85, 19], "cd": 2.4, "fly": true},
	"pig": {"n": "딸기 꿀꿀이", "r": 1, "d": "골드 획득 +%s%%. 멀리 떨어진 골드와 재료도 물어 온다", "s": {"gold": [38, 10]}, "act": "fetch"},
	"squirrel": {"n": "도토리 다람쥐", "r": 1, "d": "2.8초마다 도토리 폭탄을 던져 공격력 %s%% 피해를 준다", "act": "bomb", "pow": [190, 42], "cd": 2.8},
	"panda": {"n": "찹쌀 판다", "r": 2, "d": "받는 피해 -%s%%. 4초마다 바닥을 굴러 둘레의 적을 1초 기절시킨다", "s": {"guard": [7, 1.2]}, "act": "stomp", "pow": [160, 36], "cd": 4.0, "say": "guard"},
	"pony": {"n": "무지개 조랑말", "r": 2, "d": "행운 +%s%%. 2.2초마다 별똥별 둘을 떨어뜨린다", "s": {"luck": [18, 4]}, "act": "stars", "pow": [140, 30], "cd": 2.2, "say": "luck"},
	"specter": {"n": "크림 꼬마 유령", "r": 2, "d": "모든 피해 +%s%%. 1.4초마다 유령불이 적을 쫓아간다", "s": {"all": [7, 1.6]}, "act": "soul", "pow": [100, 22], "cd": 1.4, "fly": true, "say": "all"},
	"whale": {"n": "아기 별고래", "r": 2, "d": "스킬 피해 +%s%%. 12초마다 물을 뿜어 생명력 4%% 회복", "s": {"skill": [14, 3]}, "act": "heal", "pow": [4, 0], "cd": 12.0, "fly": true, "say": "skill"},
	"phoenix": {"n": "불사조 병아리", "r": 3, "d": "모든 피해 +%s%%. 2.5초마다 불꽃 고리를 터뜨려 둘레를 불태운다", "s": {"all": [14, 3]}, "act": "nova", "pow": [220, 48], "cd": 2.5, "fly": true, "say": "all"},
	"crowncat": {"n": "왕관 고양이", "r": 3, "d": "행운 +%s%%. 0.8초마다 왕관 별을 던진다", "s": {"luck": [32, 7]}, "act": "shoot", "pow": [90, 20], "cd": 0.8, "say": "luck"},
	"galaxy": {"n": "은하 아기용", "r": 3, "d": "모든 피해 +%s%%. 1.5초마다 별똥별 셋을 떨어뜨린다", "s": {"all": [12, 2.6]}, "act": "stars3", "pow": [170, 38], "cd": 1.5, "fly": true, "say": "all"},
}
const PET_KO := ["흔함", "귀함", "아주 귀함", "전설"]
const PET_COL := [Color("4fbb62"), Color("3f92f2"), Color("b455f0"), Color("f58a1e")]
const PET_ODDS := [64.0, 28.0, 7.2, .8]
const PET_XP := [0, 8, 20, 36, 56, 80, 110, 146, 188, 236] # 단계마다 필요한 경험
const PET_ROOM := 1        # 방 하나를 끝내면
const PET_BOSS := 5        # 보스를 잡으면
const PET_TWIN := 16       # 이미 있는 펫이 또 태어나면
const EGG := 25.0          # 보스가 알을 떨어뜨릴 확률(%)
const EGG_UP := 12.0       # 못 얻을 때마다 더해지는 확률
static func pet_lv(xp: int) -> int: return PET_XP.filter(func(x): return xp >= x).size()
static func pet_num(l: Array, lv_: int) -> float: return l[0] + l[1] * (lv_ - 1)
static func pet_say(id: String, lv_: int) -> String: # 지금 단계의 설명
	var o: Dictionary = PET[id]
	var x := pet_num(o.pow if o.has("pow") else o.s.values()[0], lv_)
	if o.has("say"): x = pet_num(o.s[o.say], lv_)
	return o.d % (str(roundi(x)) if absf(x - roundf(x)) < .05 else "%.1f" % x)

# ---------- 오래 하는 재미 ----------
# 용사 레벨: 쓰러져도 경험은 남고, 끝이 없다. 레벨마다 1점을 골라 쓴다. 이름, 설명(%s는 지금까지 오른 수), 한 점에 오르는 것, 그림
const TRAIN := {
	"power": {"n": "힘", "d": "공격력 +%s%%", "s": {"atkp": 1.0}, "ic": "i_sword1", "c": "e0304c"},
	"body": {"n": "체력", "d": "최대 생명력 +%s%%", "s": {"hpp": 1.5}, "ic": "u_heart", "c": "1f9a3c"},
	"craft": {"n": "솜씨", "d": "스킬 피해 +%s%%", "s": {"skill": 1.5}, "ic": "r_wand", "c": "2a68e0"},
	"edge": {"n": "급소", "d": "치명타 피해 +%s%%", "s": {"critd": 2.0}, "ic": "r_knife", "c": "d86a00"},
	"eye": {"n": "줍는 눈", "d": "행운 +%s%%", "s": {"luck": 1.0}, "ic": "r_clover", "c": "3a9a10"},
}
const XP := {"mob": 1, "elite": 6, "room": 8, "boss": 60}
static func xp_need(l: int) -> int: return roundi(60 + 16 * pow(l, 1.3)) # l레벨에서 다음으로
# 현상수배: 같은 보스를 이만큼 잡을 때마다 메달이 오르고, 메달 하나마다 모든 피해가 오른다
const MEDAL := [1, 5, 15, 40, 100]
const MEDAL_KO := ["동", "은", "금", "백금", "무지개"]
const MEDAL_COL := [Color("c87c40"), Color("a8b8cc"), Color("f0b020"), Color("58c8d8"), Color("ff70c0")]
const MEDAL_UP := .5
# 도감 보상: 모은 가짓수마다 능력치가 영원히 오른다 [무엇, 몇 가지마다, 오르는 것]
const SHELF := {
	"gear": {"n": "장비", "each": 15, "s": {"atkp": 3}, "d": "공격력 +3%"},
	"relic": {"n": "유물", "each": 10, "s": {"hpp": 4}, "d": "최대 생명력 +4%"},
	"combo": {"n": "유물 시너지", "each": 5, "s": {"skill": 5}, "d": "스킬 피해 +5%"},
	"pet": {"n": "펫", "each": 4, "s": {"luck": 6}, "d": "행운 +6%"},
}
const WANTED_LUCK := 250.0 # 오늘의 수배범이 주는 상자의 행운
static func region(b: String) -> int: # 보스가 사는 지역
	for i in ACT.size(): if b in ACT[i].boss: return i
	return 0
