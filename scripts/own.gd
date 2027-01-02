class_name Own
extends RefCounted
# 고유 능력: 고대 등급부터 장비마다 하나씩 (세트 장비는 세트 효과가 대신한다)
# [이름, 언제, 무엇이, 그림(빈칸이면 그 장비의 그림, 아니면 유물 그림), 빛깔과 덤: f 불 i 얼음 z 번개 p 느림 c 사탕 m 풀빛 w 크림 g 금빛]
const GIFT := {
	# ---- 고대
	"bobasword": ["타피오카 난사", "hit", "ring", "pearlboba", "p"], "churrosword": ["대못 박기", "last", "snipe", "", "w"], "aloesword": ["가시 덩굴", "hurt", "nova", "", "m"],
	"macaronhammer": ["마카롱 샌드", "last", "drop", "pair", "c"], "melonbat": ["만루 홈런", "crit", "bounce", "", "m"], "donutmace": ["도넛 굴리기", "hit", "boomer", "donut", "c"],
	"churrobow": ["설탕 가루 비", "kill", "rain", "churro", "w"], "grapebow": ["알알이 포도", "crit", "swarm", "grape", "p"], "canebow": ["갈고리 사탕", "skill", "boomer", "", "c"],
	"dangowand": ["경단 삼형제", "skill", "swarm", "", "m"], "sundaewand": ["체리 얹기", "time", "drop", "cherry", "c"], "pinwheelwand": ["바람개비 바람", "last", "spin", "", "i"],
	"icebardual": ["녹기 전에", "hit", "slash", "popsicle", "i"], "carrotdual": ["당근 찌르기", "crit", "beam", "", "f"], "spoondual": ["은빛 숟가락질", "last", "slash", "spoon", "w"],
	"pumpkinhelm": ["호박 등불", "dash", "bomb", "", "f"], "flowerhelm": ["꽃잎 흩날리기", "time", "ring", "sugar", "c"], "catear": ["고양이 발톱", "crit", "slash", "", "w"],
	"eggshell": ["깨진 껍질", "hurt", "ring", "", "w"], "sweater": ["포근한 눈싸움", "hurt", "swarm", "snowball", "i"], "raincoat": ["소나기", "time", "rain", "a_rain", "i"],
	"hanbok": ["복주머니", "kill", "gold", "", "g"], "overall": ["포도알 튕기기", "dash", "bounce", "grape", "m"], "knitglove": ["실타래 묶기", "skill", "pool", "", "p"],
	"bearglove": ["곰 펀치", "crit", "drop", "", "f"], "magicglove": ["깜짝 상자", "skill", "bomb", "toybox", "p"], "boxglove": ["원투 스트레이트", "last", "beam", "", "f"],
	"bunnyboot": ["깡충 내려찍기", "dash", "nova", "", "c"], "skateboot": ["빙글 돌기", "dash", "spin", "skate", "i"], "cloverboot": ["행운의 발자국", "kill", "gold", "clover", "g"],
	"stompboot": ["쿵쿵 구르기", "last", "nova", "", "f"], "sugarring": ["별사탕 쏘기", "hit", "swarm", "sprinkle", "z"], "doughring": ["도넛 고리", "time", "spin", "donut", "c"],
	"bellring": ["딸랑 소리", "hit", "nova", "bell", "z"], "fishring": ["붕어빵 헤엄", "kill", "swarm", "bung", "g"], "acornneck": ["도토리 비", "hurt", "rain", "chestnut", "f"],
	"keyneck": ["비밀 상자", "room", "gold", "", "g"], "candleneck": ["향초 켜기", "time", "pool", "", "f"], "lockneck": ["찰칵 잠그기", "crit", "sleep", "", "c"],
	"towelcape": ["수건 펄럭", "graze", "hush", "", "i"], "leafcape": ["깻잎 날리기", "dash", "ring", "mint", "m"], "bluecape": ["기사의 돌진", "dash", "beam", "", "i"],
	"whiskbelt": ["거품 내기", "skill", "nova", "", "w"], "applebelt": ["사과 떨구기", "kill", "drop", "", "m"], "pouchbelt": ["주머니 탈탈", "kill", "rain", "crumb", "g"],
	"licoricesword": ["감초 채찍", "hit", "beam", "", "p"], "eggwhisk": ["머랭 치기", "last", "pool", "", "w"], "slingbow": ["새총 명중", "hit", "snipe", "almond", "z"],
	"pinedual": ["파인애플 조각", "crit", "ring", "mango", "z"], "beanie": ["방울 튕기기", "hurt", "bounce", "snowball", "c"], "aprongear": ["오늘의 특선", "room", "star", "", "g"],
	"rubberglove": ["고무 늘이기", "hit", "snipe", "", "c"], "duckboot": ["꽥꽥 행진", "kill", "ring", "", "z"], "buttonring": ["단추 다섯 개", "last", "swarm", "biscuit", "w"], "shellneck": ["파도 소리", "skill", "quake", "", "i"],
	"aq_helm": ["개미 떼 부르기", "kill", "swarm", "sugar", "c"], "hb_glove": ["끈적 꿀 한 방", "crit", "pool", "honey", "p"], "tk_boot": ["두꺼비 점프", "dash", "drop", "pudding", "m"],
	"sr_helm": ["도토리 폭격", "time", "rain", "chestnut", "f"], "bl_belt": ["회전 칼날", "crit", "spin", "", "i"], "mo_neck": ["무스 뿔 치기", "last", "quake", "", "w"],
	"ck_belt": ["꼬리 후리기", "hurt", "quake", "churro", "f"], "ov_armor": ["화덕 열기", "hurt", "pool", "", "f"], "sc_ring": ["집게 콱", "hit", "slash", "", "p"],
	"sg_neck": ["수정 점괘", "time", "bolts", "", "p"], "dr_dual": ["북 치기", "last", "bolts", "drum", "z"], "gr_cape": ["깃털 바람", "graze", "ring", "", "w"],
	# ---- 유적
	"stormboots": ["번개 발자국", "dash", "bolts", "", "z"], "tribow": ["세 갈래 저격", "crit", "snipe", "pretzel", "w"], "bloodhelm": ["고추 불길", "hurt", "pool", "chili", "f"], "mirror": ["거울 조각", "hurt", "ring", "mirrorcandy", "i"],
	"emberhand": ["설탕 그을리기", "hit", "pool", "", "f"], "windblade": ["솜사탕 돌개바람", "last", "spin", "cloud", "c"], "deadring": ["체리 한 쌍", "kill", "bounce", "cherry", "c"], "glacier": ["얼음판 질주", "dash", "pool", "ice", "i"],
	"abyssbow": ["용의 시선", "crit", "beam", "a_eye", "f"], "haggle": ["덤이요", "room", "gold", "", "g"], "shard": ["멈춘 모래", "graze", "sleep", "hourglass", "z"],
	"popglove": ["팝콘 터뜨리기", "last", "rain", "popcorn", "w"], "cocoaring": ["마시멜로 퐁당", "time", "drop", "marsh", "w"], "wafflehammer": ["와플 찍기", "hit", "drop", "", "g"], "cottonneck": ["구름 이불", "skill", "sleep", "cloud", "c"],
	"coupon": ["반값 행사", "kill", "gold", "ticket", "g"], "popwand": ["팝콘 소나기", "skill", "rain", "popcorn", "w"], "chopdual": ["젓가락 집기", "last", "slash", "", "f"], "starboots": ["별똥 발자국", "dash", "rain", "sprinkle", "z"],
	"toastglove": ["식빵 튀어오르기", "hit", "ring", "toaster", "f"], "whistle": ["기차 지나간다", "room", "beam", "", "f"], "marshbow": ["마시멜로 폭탄", "crit", "bomb", "marsh", "w"], "cookievest": ["쿠키 방패", "time", "plate", "", "w"],
	"bellneck": ["딸랑 시작종", "room", "star", "bell", "z"], "dewring": ["이슬 방울", "graze", "swarm", "mintball", "i"], "cherryhelm": ["체리 폭탄", "kill", "bomb", "cherry", "c"], "forkdual": ["포크 투척", "crit", "swarm", "fork", "w"],
	"gumcape": ["풍선껌 펑", "dash", "bomb", "gumball", "c"], "batcape": ["박쥐 떼", "kill", "swarm", "vampire", "p"], "umbrella": ["우산 펼치기", "hurt", "hush", "umbrella", "c"], "sodabelt": ["탄산 폭발", "ult", "nova", "soda", "i"], "coinbelt": ["금화 세례", "crit", "rain", "coin", "g"],
	"baguette": ["바게트 내려치기", "last", "drop", "", "w"], "rollingpin": ["반죽 밀기", "last", "quake", "", "w"], "yarnbow": ["털실 덫", "hit", "pool", "", "p"], "soapwand": ["비눗방울 막", "skill", "hush", "bubble", "i"], "cutlassdual": ["해적의 약탈", "crit", "gold", "", "g"],
	"sombrero": ["모자 던지기", "hit", "boomer", "", "g"], "pajama": ["꿈나라", "time", "sleep", "", "p"], "ovenmitt": ["뜨거운 쟁반", "hurt", "boomer", "", "f"], "rollerboot": ["롤케이크 굴리기", "dash", "bounce", "", "c"], "popring": ["톡톡 사탕", "hit", "bolts", "popping", "c"],
	"toothneck": ["이 빠진 자리", "crit", "nova", "", "w"], "picniccape": ["도시락 나누기", "room", "plate", "picnic", "m"], "toolbelt": ["연장 던지기", "skill", "ring", "spatula", "w"],
	"aq_armor": ["각설탕 벽", "hurt", "plate", "sugar", "w"], "hb_helm": ["꿀비", "time", "pool", "honeypot", "p"], "tk_helm": ["푸딩 낙하", "kill", "drop", "pudding", "g"], "sr_cape": ["눈덩이 굴리기", "dash", "boomer", "snowball", "i"],
	"bl_glove": ["빙수 갈기", "skill", "spin", "ice", "i"], "mo_armor": ["생크림 돌진", "dash", "quake", "", "w"], "ck_boot": ["기름불 자국", "dash", "pool", "", "f"], "ov_ring": ["불씨 튀기기", "crit", "swarm", "emberc", "f"],
	"sc_dual": ["캐러멜 독", "crit", "pool", "", "p"], "sg_helm": ["별점 적중", "crit", "drop", "starshard", "z"], "dr_belt": ["천둥북", "skill", "bolts", "drum", "z"], "gr_boot": ["그리핀 급강하", "dash", "slash", "", "w"],
	# ---- 서사
	"hunterneck": ["사냥의 표적", "time", "snipe", "medal", "g"], "earthrend": ["거인의 반죽", "last", "drop", "", "w"], "reaper": ["대왕의 한 입", "last", "slash", "giantfork", "c"], "frostblade": ["고드름 비", "crit", "rain", "icepick", "i"],
	"lordhand": ["용암 분수", "ult", "pool", "lava", "f"], "midas": ["황금 비", "kill", "rain", "coin", "g"], "phoenix": ["불닭의 부활 불꽃", "hurt", "nova", "", "f"], "jellyboots": ["젤리 트램펄린", "dash", "nova", "jellybear", "m"],
	"mintsaber": ["민트 쌍회전", "hit", "spin", "", "i"], "jellobow": ["젤리곰 부대", "time", "swarm", "jellybear", "m"], "popcornhat": ["팝콘 대폭발", "kill", "ring", "popcorn", "w"], "candyvest": ["사탕 껍질 폭풍", "hurt", "spin", "", "c"],
	"prismring": ["무지개 빛줄기", "crit", "beam", "rainbow", "c"], "sodaboot": ["소다 로켓", "dash", "beam", "soda", "i"], "cakehelm": ["촛불 끄기", "graze", "nova", "birthday", "f"], "vipboot": ["단골 대접", "room", "gold", "", "g"],
	"icewand": ["눈꽃 장막", "skill", "sleep", "", "i"], "candledual": ["촛농 떨구기", "last", "pool", "", "f"], "moonhammer": ["달떡 찧기", "last", "drop", "mooncake", "g"],
	"sumobelt": ["천하장사 밀치기", "hurt", "hush", "", "w"], "stinger": ["벌침 난사", "crit", "ring", "bee", "z"], "rexboot": ["공룡 발도장", "dash", "drop", "", "m"], "carrotwand": ["눈사람 부르기", "skill", "drop", "snowman", "i"],
	"admiral": ["함포 사격", "time", "rain", "dynamite", "f"], "yetiglove": ["예티 눈덩이", "last", "boomer", "snowball", "i"], "harpring": ["하프 음파", "skill", "beam", "", "z"], "rocketfist": ["로켓 주먹", "hit", "snipe", "", "f"],
	"pepperring": ["매운 숨결", "crit", "nova", "chili", "f"], "inkhook": ["먹물 뿌리기", "last", "pool", "", "p"], "featherboot": ["천둥 깃털", "dash", "swarm", "", "z"], "jester": ["저글링", "time", "bounce", "pinball", "c"],
	"sodalamp": ["램프의 요정", "ult", "star", "a_lamp", "g"], "balletshoe": ["백조의 회전", "graze", "spin", "", "w"], "crushglove": ["호두 으깨기", "last", "nova", "nutcracker", "f"], "soapboot": ["거품 미끄럼", "dash", "hush", "bathbomb", "i"],
	"lollidual": ["막대사탕 팽이", "crit", "boomer", "lolly", "c"], "tigervest": ["호랑이 포효", "hurt", "sleep", "", "g"], "owlneck": ["밤눈 저격", "crit", "snipe", "nightowl", "p"], "luckyhelm": ["복 터지는 날", "crit", "gold", "", "g"],
	"candlecape": ["촛불 행렬", "dash", "rain", "", "f"], "moonfeather": ["달빛 깃", "graze", "swarm", "", "i"], "jellyveil": ["해파리 전기", "hurt", "bolts", "", "i"],
	"ropebelt": ["줄다리기", "last", "hole", "", "w"], "gearbelt": ["톱니 맞물리기", "hit", "spin", "", "g"], "championbelt": ["승자의 일격", "kill", "star", "gladiator", "g"], "thornbelt": ["선인장 포옹", "hurt", "ring", "", "m"],
	"waffleshield": ["기사의 방패", "kill", "plate", "", "g"], "jellyhammer": ["왕젤리 출렁", "last", "bounce", "", "m"], "harpbow": ["유령 연주", "kill", "swarm", "ghost", "w"], "teawand": ["찻물 쏟기", "skill", "pool", "royaltea", "f"],
	"peppermintdual": ["박하 회오리", "last", "spin", "", "i"], "bakerhelm": ["갓 구운 빵", "kill", "drop", "croissant", "g"], "knightarmor": ["기사의 맹세", "time", "plate", "", "g"], "sewglove": ["바느질 열 땀", "hit", "slash", "", "w"],
	"springboot": ["용수철 튕기기", "dash", "boomer", "", "g"], "candyring": ["보석 사탕 비", "crit", "rain", "diamondsugar", "c"], "melonneck": ["수박씨 발사", "time", "ring", "raisin", "m"], "maplecape": ["단풍 폭풍", "dash", "spin", "maple", "f"],
	"pearbelt": ["배 떨어지기", "time", "drop", "", "m"],
	"aq_dual": ["일개미 총출동", "last", "swarm", "sugar", "w"], "hb_great": ["꿀 늪", "last", "pool", "honey", "p"], "tk_sword": ["혀 낚아채기", "hit", "hole", "", "c"], "sr_bow": ["큰 눈뭉치", "hit", "bounce", "snowball", "i"],
	"bl_wand": ["회오리 빙수", "skill", "hole", "ice", "i"], "mo_helm": ["얼음뿔 들이받기", "dash", "beam", "", "i"], "ck_bow": ["용꼬리 화살", "crit", "boomer", "", "f"], "ov_glove": ["화덕에서 꺼내기", "hit", "drop", "toaster", "f"],
	"sc_cape": ["전갈 꼬리", "graze", "snipe", "", "p"], "sg_wand": ["별자리 잇기", "skill", "bolts", "", "z"], "dr_glove": ["북장단", "hit", "nova", "drum", "z"], "gr_bow": ["깃털 폭풍", "last", "ring", "", "w"],
	# ---- 전설
	"stormring": ["별사탕 번개구름", "time", "bolts", "stormcandy", "z"], "gravemail": ["생일 축포", "hurt", "rain", "birthday", "c"], "everfrost": ["눈꽃 만개", "skill", "nova", "", "i"], "abysscrown": ["초코 용의 숨결", "crit", "quake", "", "f"],
	"gambler": ["주사위 대박", "crit", "drop", "dice", "g"], "doom": ["대왕 뿅!", "last", "drop", "", "z"], "sugarcrown": ["설탕 기둥", "kill", "quake", "", "w"], "meltarmor": ["퐁뒤 바다", "hurt", "pool", "fondue", "f"],
	"giantglove": ["거대 손바닥", "skill", "drop", "", "w"], "icebow": ["여왕의 고드름", "crit", "snipe", "icepick", "i"], "lavasword": ["용암 가르기", "last", "quake", "", "f"], "voidneck": ["검은 심연", "time", "hole", "", "p"],
	"clonehelm": ["거울 군단", "crit", "ring", "mirrorcandy", "i"], "nightbow": ["유성우", "crit", "rain", "comet", "p"], "galaxywand": ["은하 회전", "skill", "spin", "galaxy", "p"], "fangdual": ["용의 이빨", "crit", "slash", "", "f"],
	"whalewand": ["별고래 헤엄", "skill", "boomer", "", "i"], "nighthat": ["한밤의 만찬", "graze", "star", "", "p"], "nightring": ["그믐의 번개", "kill", "bolts", "", "p"], "nightdual": ["초승달 난무", "last", "slash", "", "p"],
	"pantop": ["팬케이크 뒤집기", "last", "drop", "pair", "g"], "royaljelly": ["여왕벌의 부름", "kill", "swarm", "bee", "g"], "breadbow": ["식빵 연발", "hit", "ring", "toaster", "f"], "rexfang": ["티라노 물어뜯기", "last", "slash", "", "c"],
	"scarfneck": ["눈사람 삼형제", "time", "rain", "snowman", "i"], "anchor": ["닻 내리기", "last", "drop", "", "i"], "yetiarmor": ["눈사태", "hurt", "quake", "snowball", "i"], "prismbow": ["프리즘 광선", "crit", "beam", "rainbow", "c"],
	"golemcore": ["골렘의 고동", "time", "nova", "", "f"], "trident": ["마왕의 작살", "skill", "beam", "", "f"], "steamboot": ["증기 분출", "dash", "nova", "", "w"], "suckerring": ["크라켄의 품", "kill", "hole", "", "p"],
	"boltsword": ["번개 에클레어", "last", "bolts", "eclair2", "z"], "balloonsuit": ["풍선 다발", "hurt", "bomb", "balloon", "c"], "wishring": ["세 번째 소원", "ult", "star", "", "g"], "gearneck": ["태엽 감기", "time", "haste", "clockrabbit", "g"],
	"lemonsword": ["톡톡 레몬", "last", "nova", "lemon", "z"], "bellwand": ["대종 울리기", "skill", "nova", "bell", "g"], "echoring": ["메아리 파동", "ult", "nova", "", "p"], "sunneck": ["해바라기 햇살", "time", "beam", "", "g"],
	"ladle": ["은하수 젓기", "last", "hole", "galaxy", "p"], "kingboot": ["임금님 행차", "dash", "quake", "", "g"], "bubblewand": ["비눗방울 폭풍", "skill", "ring", "bubble", "i"], "mirrorring": ["물그림자", "graze", "slash", "", "i"],
	"titanglove": ["거인왕의 주먹", "last", "drop", "", "f"], "stagecape": ["무대 위 폭죽", "dash", "rain", "firework", "c"], "auroracape": ["오로라 장막", "time", "hush", "", "i"], "dragonwing": ["아기 용 날갯짓", "dash", "pool", "", "f"],
	"drumbelt": ["북의 울림", "last", "nova", "drum", "f"], "galaxybelt": ["은하수 고리", "time", "spin", "galaxy", "p"], "lavabelt": ["용암 심장", "hurt", "star", "", "f"],
	"frostking": ["서리 임금의 칙령", "last", "sleep", "", "i"], "honeycomb": ["벌집 터뜨리기", "last", "swarm", "bee", "g"], "cometbow": ["혜성 낙하", "crit", "drop", "comet", "z"], "mermaidwand": ["인어의 파도", "skill", "quake", "", "i"],
	"moondual": ["달빛 가위질", "crit", "slash", "", "w"], "dragonhelm": ["용의 불숨", "time", "beam", "", "f"], "pearlarmor": ["진주 껍데기", "hurt", "plate", "", "i"], "thunderglove": ["천둥 북채", "hit", "bolts", "", "z"],
	"icarusboot": ["태양으로", "dash", "drop", "m_sun", "f"], "eclipsering": ["일식", "ult", "hole", "", "p"], "rosaryneck": ["별의 기도", "kill", "rain", "sprinkle", "z"], "ghostcape": ["유령 행진", "graze", "swarm", "ghost", "w"],
	"clockbelt": ["시계탑 종소리", "time", "sleep", "clocktower", "g"],
	"aq_neck": ["알에서 깨어나", "kill", "swarm", "", "c"], "hb_cape": ["겨울잠 포효", "hurt", "sleep", "", "g"], "tk_ring": ["푸딩 출렁", "skill", "bounce", "pudding", "g"], "sr_boot": ["눈덩이 대굴대굴", "dash", "bounce", "snowball", "i"],
	"bl_armor": ["강철 칼바람", "hurt", "spin", "", "i"], "mo_great": ["빙하 쪼개기", "last", "quake", "glacierpop", "i"], "ck_sword": ["기름불 용오름", "last", "pool", "", "f"], "ov_wand": ["잉걸불 비", "skill", "rain", "emberc", "f"],
	"sc_neck": ["끓는 캐러멜", "dash", "pool", "", "f"], "sg_ring": ["운명의 별", "crit", "bolts", "starshard", "z"], "dr_great": ["하늘 북", "last", "bolts", "", "z"], "gr_armor": ["날개옷 깃발", "graze", "ring", "", "w"],
	# ---- 에픽
	"a_sword": ["설탕 왕의 심판", "last", "drop", "", "g"], "a_great": ["소금 사막", "last", "quake", "salt", "w"], "a_bow": ["태양 쏘기", "crit", "beam", "m_sun", "f"], "a_wand": ["현자의 별", "skill", "rain", "starshard", "z"],
	"a_dual": ["그림자 포식", "crit", "slash", "", "p"], "a_helm": ["가면의 저주", "kill", "sleep", "a_mask", "p"], "a_armor": ["황금 누가 벽", "time", "plate", "", "g"], "a_glove": ["반죽 거인의 손", "last", "drop", "", "w"],
	"a_boot": ["사막 회오리", "dash", "spin", "a_sand", "g"], "a_ring": ["영원한 약속", "ult", "star", "", "c"], "a_neck": ["멈춘 시계", "graze", "sleep", "hourglass", "p"], "a_cape": ["별지기의 밤", "time", "rain", "comet", "p"], "a_belt": ["천하장사의 발", "hurt", "quake", "", "f"],
	"e_sword": ["얼음 여왕의 숨", "last", "sleep", "snowqueen", "i"], "e_great": ["화산 떡메", "last", "pool", "lava", "f"], "e_bow": ["숲의 정령", "kill", "swarm", "a_seed", "m"], "e_wand": ["등대의 빛", "skill", "beam", "a_lamp", "g"],
	"e_dual": ["보물 갈고리", "crit", "rain", "coin", "g"], "e_helm": ["사자후", "hurt", "star", "", "f"], "e_armor": ["인어의 바다", "hurt", "hole", "", "i"], "e_glove": ["도공의 가마", "hit", "bomb", "", "f"],
	"e_boot": ["신기루", "dash", "slash", "", "g"], "e_ring": ["꿰뚫어 보는 눈", "crit", "snipe", "a_eye", "p"], "e_neck": ["종지기의 타종", "time", "nova", "a_bell", "g"], "e_cape": ["까마귀 떼", "graze", "swarm", "", "p"], "e_belt": ["천 개의 주머니", "kill", "ring", "goldleaf", "g"],
	# ---- 신화
	"m_sword": ["천둥신의 낙뢰", "last", "bolts", "m_thunder", "z"], "m_sword2": ["초승달 베기", "last", "slash", "m_moon", "w"], "m_great": ["산맥 솟구치기", "last", "quake", "m_earth", "f"], "m_great2": ["바다의 소용돌이", "last", "hole", "m_ocean", "i"],
	"m_bow": ["태양의 화살", "crit", "drop", "m_sun", "f"], "m_bow2": ["바람의 춤", "crit", "boomer", "m_wind", "m"], "m_wand": ["별자리 강림", "skill", "rain", "starshard", "z"], "m_wand2": ["봄의 개화", "skill", "ring", "m_love", "c"],
	"m_dual": ["그림자 송곳니", "crit", "slash", "", "p"], "m_dual2": ["불꽃 부지깽이", "last", "pool", "", "f"], "m_helm": ["신의 번개", "time", "bolts", "m_thunder", "z"], "m_helm2": ["달의 눈물", "skill", "rain", "m_moon", "i"],
	"m_armor": ["대지의 품", "time", "plate", "m_earth", "m"], "m_armor2": ["용암 심판", "hurt", "pool", "", "f"], "m_glove": ["신의 대장간", "hit", "drop", "", "f"], "m_glove2": ["꽃보라", "kill", "ring", "m_love", "c"],
	"m_boot": ["바람의 길", "dash", "beam", "m_wind", "m"], "m_boot2": ["번개 걸음", "dash", "bolts", "", "z"], "m_ring": ["진주 파도", "time", "quake", "m_ocean", "i"], "m_ring2": ["운명의 실", "crit", "snipe", "m_fate", "p"],
	"m_neck": ["태양 강림", "ult", "drop", "m_sun", "f"], "m_neck2": ["시간의 모래", "graze", "sleep", "hourglass", "g"], "m_cape": ["밤하늘의 별", "kill", "rain", "sprinkle", "p"], "m_cape2": ["구름 분신", "dash", "ring", "cloud", "w"],
	"m_belt": ["신의 힘", "hurt", "star", "", "g"], "m_belt2": ["신들의 잔치", "kill", "rain", "banquet", "g"],
	# ---- 태초
	"o_sword": ["태초의 별빛", "last", "beam", "o_star", "g"], "o_great": ["은하 반죽", "last", "hole", "galaxy", "p"], "o_bow": ["무지개 폭우", "crit", "rain", "rainbow", "c"], "o_wand": ["오로라 폭발", "skill", "nova", "o_sugar", "i"], "o_dual": ["쌍무지개 난무", "crit", "slash", "rainbow", "c"],
	"o_helm": ["태초의 왕명", "kill", "drop", "o_star", "g"], "o_armor": ["은하 방벽", "time", "plate", "galaxy", "p"], "o_glove": ["창조의 손", "hit", "drop", "", "w"], "o_boot": ["태초의 첫걸음", "dash", "quake", "", "c"], "o_ring": ["별들의 고리", "time", "spin", "o_star", "g"],
	"o_neck": ["태초의 고동", "time", "nova", "", "c"], "o_cape": ["무지개 날개", "dash", "ring", "rainbow", "c"], "o_belt": ["일곱 보석", "kill", "swarm", "diamondsugar", "c"],
	"t_sword": ["새벽을 가르다", "last", "quake", "m_sun", "g"], "t_bow": ["해와 달", "crit", "drop", "m_moon", "w"], "t_great": ["천지창조", "last", "drop", "", "g"], "t_wand": ["은하수 그리기", "skill", "beam", "galaxy", "p"], "t_dual": ["낮과 밤", "last", "slash", "", "p"],
	"t_helm": ["별무리", "time", "rain", "o_star", "z"], "t_armor": ["밤하늘의 품", "hurt", "hole", "galaxy", "p"], "t_boot": ["무지개 다리", "dash", "beam", "rainbow", "c"], "t_glove": ["별 빚기", "hit", "rain", "o_star", "g"], "t_ring": ["세 가지 기적", "ult", "star", "", "g"],
	"t_neck": ["태초의 눈물", "skill", "pool", "o_seed", "i"], "t_cape": ["새벽의 장막", "graze", "hush", "", "g"], "t_belt": ["해의 고리", "hurt", "spin", "m_sun", "f"],
}
const HUE := {"f": "ff8a3c", "i": "9fe8ff", "z": "ffe850", "p": "b890ff", "c": "ff90c0", "m": "90e070", "w": "fff4dc", "g": "ffd040"}
const SHARE := [0, 0, 0, .03, .05, .08, .10, .13, .16, .20] # 등급마다: 주인이 내는 피해의 이만큼을 더 낸다
# 언제: [몇 번마다, 다시 일어나기까지 최소 몇 초, 보통 몇 초에 한 번인가 (tests/own.gd로 잰다), 말]
const WHEN := {
	"hit": [15, 4, 10.0, "기본 공격을 %d번 맞힐 때마다"], "crit": [4, 4, 8.0, "치명타가 %d번 터질 때마다"], "kill": [8, 4, 10.0, "적을 %d마리 잡을 때마다"], "last": [3, 4, 8.0, "연속 공격을 %d번 끝낼 때마다"],
	"dash": [1, 6, 12.0, "대시하면"], "skill": [1, 5, 7.0, "기술을 쓰면"], "ult": [1, 1, 24.0, "궁극기를 쓰면"], "hurt": [1, 6, 14.0, "공격을 맞으면"], "graze": [1, 5, 12.0, "공격을 대시로 피하면"],
	"room": [1, 1, 25.0, "방에 들어서면"], "time": [1, 8, 8.0, "싸우는 동안 %d초마다"]}
# 무엇이: 한 번 벌어질 때 적을 모두 몇 번 때리는가
const HITS := {"drop": 2.3, "rain": 7.0, "ring": 4.7, "swarm": 7.0, "beam": 3.9, "bolts": 4.9, "nova": 2.0, "pool": 9.0, "spin": 9.5, "boomer": 4.0, "hole": 2.5, "slash": 8.0, "quake": 6.7, "bounce": 5.5, "bomb": 2.7, "snipe": 1.45}
const FLOW := 6.0 # 보통 차림의 용사가 1초에 내는 피해 (공격력의 몇 배)
const SAY := {
	"drop": "커다란 {이} 떨어져", "rain": "{n} 여섯 개가 쏟아져 하나마다", "ring": "{이} 사방으로 날아가", "swarm": "{n} 다섯 개가 적을 쫓아가 하나마다", "beam": "앞으로 눈부신 빛줄기를 쏘아", "bolts": "적 네 마리에게 번개가 떨어져",
	"nova": "둘레가 크게 터지며", "pool": "가까운 적 발밑에 3초 동안 {장} 생겨 0.5초마다", "spin": "{n} 네 개가 4초 동안 둘레를 돌며 0.5초마다", "boomer": "{을} 던졌다 되받으며 지나갈 때마다", "hole": "적들을 한곳에 빨아들였다가 터뜨려",
	"slash": "가까운 적을 여섯 번 베어 한 번마다", "quake": "땅이 앞으로 다섯 번 솟구쳐 한 번마다", "bounce": "커다란 {이} 5초 동안 튕겨 다니며 부딪칠 때마다", "bomb": "그 자리에 {n} 폭탄을 두고 1초 뒤 터뜨려", "snipe": "가장 튼튼한 적에게 {을} 쏘아"}

static func has(id: String) -> bool: return GIFT.has(id)
static func rank(id: String) -> int: return D.UNIQ[id].r
static func tone(id: String) -> Color: return Color(HUE[GIFT[id][4]])
static func look(id: String) -> String: # 날아다니는 그림
	var k := "r_" + str(GIFT[id][3])
	return k if Atlas.AT.has(k) else "i_" + id
const NOUN := { # 설명에 쓰는 짧은 이름
	"churrosword": "대못", "melonbat": "수박 방망이", "canebow": "갈고리 사탕", "dangowand": "경단", "pinwheelwand": "바람개비", "pumpkinhelm": "호박", "eggshell": "달걀껍질", "bearglove": "곰 발바닥", "applebelt": "사과", "rubberglove": "고무 주먹", "duckboot": "오리",
	"bl_belt": "얼음 칼날", "gr_cape": "깃털", "wafflehammer": "와플 망치", "baguette": "바게트", "sombrero": "타코 모자", "ovenmitt": "뜨거운 쟁반", "rollerboot": "롤케이크", "earthrend": "밀대", "mintsaber": "민트 칼날", "candyvest": "사탕 껍질", "rexboot": "공룡 발",
	"rocketfist": "로켓 주먹", "featherboot": "천둥 깃털", "balletshoe": "발레 슈즈", "candlecape": "촛불", "moonfeather": "달빛 깃", "gearbelt": "톱니", "thornbelt": "가시", "jellyhammer": "왕젤리", "peppermintdual": "박하 칼날", "springboot": "용수철", "pearbelt": "서양배",
	"ck_bow": "용꼬리 화살", "sc_cape": "전갈 꼬리", "gr_bow": "폭풍 깃", "doom": "뿅망치", "giantglove": "손바닥", "whalewand": "별고래", "anchor": "닻", "titanglove": "거인 주먹", "aq_neck": "아기 개미", "bl_armor": "강철 칼날", "gr_armor": "왕의 깃", "a_sword": "설탕 왕의 검",
	"a_glove": "거인의 손", "e_glove": "도자기", "e_cape": "까마귀", "m_glove": "무쇠 주먹", "o_glove": "창조의 손", "t_great": "천지 국자",
	"r_pearlboba": "타피오카", "r_pair": "마카롱", "r_donut": "도넛", "r_churro": "추로스", "r_cherry": "체리", "r_snowball": "눈덩이", "r_a_rain": "빗방울 병", "r_sprinkle": "별사탕", "r_bung": "붕어빵", "r_mint": "깻잎", "r_crumb": "부스러기", "r_almond": "아몬드", "r_pudding": "푸딩", "r_pretzel": "프레첼",
	"r_cloud": "구름", "r_popcorn": "팝콘", "r_marsh": "마시멜로", "r_toaster": "식빵", "r_fork": "포크", "r_gumball": "풍선껌", "r_vampire": "박쥐", "r_coin": "금화", "r_spatula": "연장", "r_ice": "얼음", "r_emberc": "불씨", "r_starshard": "별 조각", "r_medal": "메달", "r_icepick": "고드름", "r_jellybear": "젤리곰",
	"r_mooncake": "달떡", "r_bee": "꿀벌", "r_snowman": "눈사람", "r_dynamite": "대포알", "r_pinball": "공", "r_lolly": "막대사탕", "r_nightowl": "올빼미", "r_croissant": "크루아상", "r_diamondsugar": "보석", "r_raisin": "수박씨", "r_maple": "단풍", "r_birthday": "케이크", "r_dice": "주사위", "r_comet": "혜성",
	"r_galaxy": "은하", "r_balloon": "풍선", "r_bubble": "비눗방울", "r_firework": "폭죽", "r_m_sun": "태양", "r_a_sand": "모래시계", "r_a_seed": "씨앗", "r_a_eye": "화살", "r_goldleaf": "금박", "r_m_wind": "바람 깃", "r_m_love": "꽃잎", "r_m_moon": "달", "r_m_fate": "주사위", "r_banquet": "요리", "r_rainbow": "무지개 사탕", "r_o_star": "태초의 별"}
static func noun(id: String) -> String:
	var k := look(id).trim_prefix("i_")
	return NOUN.get(k, D.RELIC[GIFT[id][3]].n if D.RELIC.has(GIFT[id][3]) else D.UNIQ[id].n)
static func need(id: String) -> int: # 몇 번마다. 방패는 등급이 높을수록 자주
	var g: Array = GIFT[id]
	if g[2] == "plate" and g[1] in ["kill", "time"]: return clampi(roundi((1.6 if g[1] == "kill" else 1.5) / SHARE[rank(id)]), 8, 40)
	return 8 if g[1] == "time" else WHEN[g[1]][0]
static func gap(id: String) -> float: return need(id) if GIFT[id][1] == "time" else 12.0 if GIFT[id][2] == "plate" and GIFT[id][1] == "hurt" else WHEN[GIFT[id][1]][1]
static func force(id: String) -> float: # 한 대의 피해 (공격력의 몇 배)
	var g: Array = GIFT[id]
	return snappedf(maxf(.1, SHARE[rank(id)] * FLOW * WHEN[g[1]][2] / HITS.get(g[2], 1.0)), .05)
static func span(id: String) -> float: # 북돋우고 재우는 시간
	var g: Array = GIFT[id]
	var x: float = SHARE[rank(id)] * WHEN[g[1]][2]
	return snappedf(clampf({"star": x / .45, "haste": x / .25, "sleep": .8 + 4 * SHARE[rank(id)], "hush": .5 + 3 * SHARE[rank(id)]}.get(g[2], 0.0), .5, 9), .1)
static func worth(id: String) -> Array: # 전투력에 얹는 [공격 몫, 버티기 몫]
	var x: float = SHARE[rank(id)]
	match GIFT[id][2]:
		"gold": return [0.0, 0.0]
		"plate": return [0.0, x * 1.5]
		"hush": return [0.0, x]
		"sleep": return [x * .2, x]
	return [x, 0.0]

static func josa(t: String, a: String, b: String) -> String: # 받침이 있으면 a, 없으면 b
	var c := t.unicode_at(t.length() - 1)
	return t + (a if c >= 0xAC00 and c <= 0xD7A3 and (c - 0xAC00) % 28 else b)
static func tell(id: String) -> String: # 설명
	var g: Array = GIFT[id]
	var n := need(id)
	var s: String = WHEN[g[1]][3]
	if "%d" in s: s = s % n
	s += " "
	match g[2]:
		"plate": return s + "방패를 하나 얻는다. 방패는 공격을 한 번 막아 준다 (최대 3개)"
		"gold": return s + "금화가 %d닢 쏟아진다" % coins(id)
		"hush": return s + "둘레의 적 탄을 모두 지우고 적을 밀쳐 %s초 동안 기절시킨다" % num(span(id))
		"sleep": return s + "둘레의 적을 %s초 동안 꼼짝 못 하게 한다" % num(span(id))
		"star": return s + "%s초 동안 모든 피해가 50%% 늘어난다" % num(span(id))
		"haste": return s + "%s초 동안 공격이 40%% 빨라진다" % num(span(id))
	var w := noun(id)
	s += SAY[g[2]].replace("{n}", w).replace("{이}", josa(w, "이", "가")).replace("{을}", josa(w, "을", "를")).replace("{장}", {"f": "불바다가", "i": "얼음판이", "p": "끈끈한 늪이"}.get(g[4], "소용돌이가"))
	return s + " 공격력의 %d%% 피해를 %s" % [roundi(force(id) * 100), {"f": "주고 불태운다", "i": "주고 얼린다", "p": "주고 느리게 한다"}.get(g[4], "준다")]
static func num(x: float) -> String: return str(roundi(x)) if absf(x - roundf(x)) < .05 else "%.1f" % x
static func coins(id: String) -> int: return rank(id) + (4 if GIFT[id][1] == "room" else 0)

# ---------- 싸움터에서 ----------
static func on(h: Hero, when: String) -> void: # 무슨 일이 벌어졌다: 그때를 기다리던 능력들을 깨운다
	for id in h.st.own: if GIFT[id][1] == when:
		if when in ["hit", "crit", "kill", "last"]:
			h.beat["n" + id] = h.beat.get("n" + id, 0) + 1
			if h.beat["n" + id] < need(id): continue
		if h.clock < h.beat.get("t" + id, 0.0) or not ready(h): continue
		h.beat["n" + id] = 0
		h.beat["t" + id] = h.clock + gap(id)
		cast(h, id)
static func ready(h: Hero) -> bool: return not h.dead and not h.a.foes.is_empty() and (h.a.live or h.a.home)
static func tick(h: Hero, dt: float) -> void:
	for id in h.st.own: if GIFT[id][1] == "time" and ready(h) and h.a.closest(h.p, 14):
		h.beat["t" + id] = h.beat.get("t" + id, gap(id) * .5) - dt
		if h.beat["t" + id] > 0: continue
		h.beat["t" + id] = gap(id)
		cast(h, id)

static func mark(a: Arena, q: Vector2, r: float, m: float, o: Dictionary, e: String) -> void: # 한 자리를 때리고 덤을 얹는다
	if not is_instance_valid(a.hero) or a.hero.dead: return
	a.strike(q, r, m, o)
	if e in "fp": for f in a.foes: if not f.gone() and f.p.distance_to(q) < r + f.r:
		if e == "f": f.burn = maxf(f.burn, 2.0)
		else: f.slow = maxf(f.slow, 1.5)
static func cast(h: Hero, id: String) -> void:
	var a := h.a
	var g: Array = GIFT[id]
	var e: String = g[4]
	var c := tone(id)
	var k := look(id)
	var m := force(id)
	var o := {"sec": true, "mute": true, "push": 4}
	if e == "i": o.ice = 3
	var at := h.p
	var best := a.closest(h.p, 13)
	var to := best.p if best else h.p + h.face * 4
	var d := (to - h.p).normalized() if to.distance_to(h.p) > .2 else h.face
	if a.gauge: a.gauge["n" + str(g[1])] = a.gauge.get("n" + str(g[1]), 0) + 1
	h.sign_("i_" + id) # 어느 장비가 낸 힘인지 비춘다
	a.fx.ring(h.p, 1.7, c, .3)
	if a.clock > a.said: # 이름은 어쩌다 한 번만 띄워 화면을 어지럽히지 않는다
		a.said = a.clock + 2.5
		a.fx.text(h.p, str(g[0]) + "!", c.lightened(.25), 30, 2.7)
	match g[2]:
		"drop":
			gag(a, {"k": "drop", "mesh": k, "p": to, "z": 2.6, "t": .5, "c": c, "r": 2.7})
			a.later(.5, func():
				a.fx.disc(to, 2.7, c, .3)
				a.fx.burst(to, c, 18, 10)
				a.fx.jolt(.35)
				a.sfx.play("slam", 1.1)
				mark(a, to, 2.7, m, o.merged({"push": 8}, true), e))
		"rain":
			var l := a.foes.filter(func(f): return not f.gone() and f.p.distance_to(h.p) < 13)
			for i in 6:
				var q: Vector2 = (l.pick_random().p if l else to) + Vector2.from_angle(randf() * TAU) * randf() * 1.2
				a.later(i * .12, func(): gag(a, {"k": "drop", "mesh": k, "p": q, "z": 1.3, "t": .4, "c": c, "r": 1.7}))
				a.later(i * .12 + .4, func():
					a.fx.disc(q, 1.7, c, .22)
					a.fx.burst(q, c, 7, 7)
					a.sfx.play("crack", 1.2 + i * .06)
					mark(a, q, 1.7, m, o, e))
		"ring": for i in 10: a.shot({"p": h.p, "v": Vector2.from_angle(d.angle() + TAU * i / 10) * 13, "r": .55, "m": m, "life": .95, "mesh": k, "pierce": 2, "turn": 9.0, "elem": e}.merged(o))
		"swarm": for i in 5: a.shot({"p": h.p, "v": Vector2.from_angle(d.angle() + (i - 2) * .6) * 13, "r": .5, "m": m, "life": 2.4, "mesh": k, "homing": 9.0, "turn": 7.0, "elem": e}.merged(o))
		"beam":
			a.fx.lane(h.p, d, 14, 2.6, c, .4)
			a.fx.lane(h.p, d, 14, 1.0, Color.WHITE, .25)
			a.fx.jolt(.3)
			a.sfx.play("bolt", .8)
			gag(a, {"k": "fly", "mesh": k, "p": h.p, "v": d * 42, "z": 1.5, "t": .33, "c": c})
			for f in a.foes.duplicate(): if not f.gone():
				var x: Vector2 = f.p - at
				if x.dot(d) > -f.r and x.dot(d) < 14 + f.r and absf(x.cross(d)) < 1.3 + f.r: touch(a, f, m, o, e, d)
		"bolts":
			var l := a.foes.filter(func(f): return not f.gone() and f.p.distance_to(h.p) < 14)
			l.shuffle()
			for i in mini(4, l.size()):
				var q: Vector2 = l[i].p
				a.later(.05 + i * .08, func():
					a.fx.bolt(q, c, 2.0)
					a.sfx.play("bolt", 1.1 + i * .05)
					mark(a, q, 2.0, m, o, e))
		"nova":
			a.fx.disc(h.p, 4.6, Color(c, .55), .3)
			a.fx.ring(h.p, 4.8, c, .45)
			a.fx.burst(h.p, c, 22, 12)
			a.sfx.play("slam", 1.3)
			mark(a, h.p, 4.8, m, o.merged({"push": 9}, true), e)
		"pool":
			gag(a, {"k": "pool", "p": to, "r": 2.7, "t": 3.0, "c": c, "mesh": k, "e": e})
			for i in 6: a.later(.3 + i * .5, func(): mark(a, to, 2.7, m, {"sec": true, "mute": true, "push": 0, "ice": 1} if e == "i" else {"sec": true, "mute": true, "push": 0}, e))
		"spin":
			gag(a, {"k": "spin", "t": 4.0, "mesh": k, "c": c, "z": 1.2, "a": d.angle()})
			for i in 8: a.later(.1 + i * .5, func(): for j in 4: mark(a, h.p + Vector2.from_angle(turn(a, d.angle(), .1 + i * .5) + TAU * j / 4) * 3.0, 1.2, m, {"sec": true, "mute": true, "push": 3, "ice": 1} if e == "i" else {"sec": true, "mute": true, "push": 3}, e))
		"boomer":
			var s := {"p": h.p, "v": d * 17, "r": .95, "m": m, "life": 1.3, "mesh": k, "pierce": 99, "turn": 14.0, "z": 1.7, "elem": e}.merged(o)
			a.shot(s)
			a.later(.6, func():
				s.seen.clear()
				s.v = (h.p - s.p).normalized() * 19)
		"hole":
			gag(a, {"k": "pool", "p": to, "r": 3.4, "t": .9, "c": c, "mesh": "hole", "e": "p"})
			for i in 9: a.later(i * .1, func(): for f in a.foes: if not f.gone() and not f.boss and f.kind != "nest" and f.p.distance_to(to) < 6.5: f.p = a.fit(f.p.move_toward(to, .55), f.r))
			a.later(.95, func():
				a.fx.disc(to, 3.6, c, .32)
				a.fx.burst(to, c, 20, 12)
				a.fx.jolt(.35)
				a.sfx.play("boom", 1.1)
				mark(a, to, 3.6, m, o.merged({"push": 7}, true), e))
		"slash":
			var who := best.get_instance_id() if best else 0 # 그사이 쓰러져 사라질 수 있다
			for i in 6: a.later(i * .08, func():
				var f: Foe = instance_from_id(who) if who and is_instance_id_valid(who) else null
				if not f or f.gone(): f = a.closest(h.p, 9)
				if not f: return
				a.fx.slash(f.p, randf() * TAU, 2.5, c if i % 2 else Color.WHITE, .18)
				a.sfx.play("swing", 1.3 + i * .07)
				mark(a, f.p, 1.7, m, {"sec": true, "mute": true, "push": 1, "ice": 1} if e == "i" else {"sec": true, "mute": true, "push": 1}, e))
		"quake": for i in 5: a.later(i * .09 + .05, func():
			var q := at + d * (2.2 + i * 2.1)
			gag(a, {"k": "pop", "mesh": k, "p": q, "z": 1.5, "t": .35, "c": c})
			a.fx.disc(q, 2.0, c, .3)
			a.fx.burst(q, c, 10, 9)
			a.fx.jolt(.2)
			a.sfx.play("slam", 1.2 + i * .05)
			mark(a, q, 2.0, m, o.merged({"push": 6}, true), e))
		"bounce": a.shot({"p": h.p, "v": d.rotated(.5) * 14, "r": .95, "m": m, "life": 5.0, "mesh": k, "pierce": 999, "bounce": 999, "again": .5, "turn": 6.0, "z": 1.9, "elem": e}.merged(o))
		"bomb":
			gag(a, {"k": "bomb", "mesh": k, "p": at, "z": 1.7, "t": 1.0, "c": c, "r": 3.4})
			a.later(1.0, func():
				a.fx.disc(at, 3.4, c, .32)
				a.fx.candy(at, 24, 12)
				a.fx.jolt(.4)
				a.sfx.play("boom", 1.2)
				mark(a, at, 3.4, m, o.merged({"push": 10}, true), e))
		"snipe":
			var f: Foe = null
			for x in a.foes: if not x.gone() and x.p.distance_to(h.p) < 16 and (not f or x.hp > f.hp): f = x
			if not f: return
			a.fx.link(h.p, f.p, c)
			gag(a, {"k": "fly", "mesh": k, "p": h.p, "v": (f.p - h.p) / .16, "z": 1.9, "t": .16, "c": c})
			var who := f.get_instance_id()
			a.later(.16, func():
				if not is_instance_id_valid(who) or h.dead: return
				var x: Foe = instance_from_id(who)
				if x.gone(): return
				a.fx.disc(x.p, 1.8, c, .28)
				a.fx.burst(x.p, c, 16, 11)
				a.fx.jolt(.3)
				a.sfx.play("punch", .9)
				touch(a, x, m, o.merged({"push": 7}, true), e, d))
		"plate":
			if h.plates < 3: h.plates += 1
			a.fx.ring(h.p, 2.2, c, .4)
			a.sfx.play("crack", 1.6)
		"hush":
			a.fx.ring(h.p, 6, c, .45)
			a.fx.disc(h.p, 5.6, Color(c, .35), .3)
			a.sfx.play("slam", 1.4)
			for s in a.shots.duplicate(): if s.has("dmg") and not s.has("roll") and s.p.distance_to(h.p) < 6:
				a.shots.erase(s)
				a.fx.star(s.p, c, .8, .5)
			stop(a, h.p, 6, span(id), 7.0)
		"sleep":
			a.fx.ring(h.p, 5.5, c, .5)
			a.fx.disc(h.p, 5.2, Color(c, .4), .35)
			a.sfx.play("crack", 1.3)
			stop(a, h.p, 5.5, span(id), 0.0)
		"star":
			h.star = maxf(h.star, span(id))
			a.fx.burst(h.p, c, 20, 9)
			a.sfx.play("level", 1.2)
		"haste":
			h.buzz = maxf(h.buzz, span(id))
			a.sfx.play("level", 1.4)
		"gold":
			if a.v.run and a.live: for i in coins(id): a.put({"gold": maxi(1, roundi(randf_range(1.5, 3) * D.rich(a.v.run)))}, h.p, 3.0)
			a.sfx.play("coin", 1.2)
static func touch(a: Arena, f: Foe, m: float, o: Dictionary, e: String, d: Vector2) -> void: # 하나만 때린다
	if e == "f": f.burn = maxf(f.burn, 2.0)
	elif e == "p": f.slow = maxf(f.slow, 1.5)
	a.hurt(f, m, o, d)
static func stop(a: Arena, q: Vector2, r: float, t: float, push: float) -> void: # 꼼짝 못 하게. 보스는 느려질 뿐이다
	for f in a.foes: if not f.gone() and f.p.distance_to(q) < r + f.r:
		if f.boss: f.slow = maxf(f.slow, t)
		else:
			f.stun = maxf(f.stun, t * (.6 if f.elite else 1.0))
			a.calm(f)
			if f.mode == "wind": f.rest(.3)
			if push: f.push += (f.p - q).normalized() * push

# ---------- 그림 ----------
static func gag(a: Arena, o: Dictionary) -> void:
	o.full = o.t
	if a.gags.size() < 60: a.gags.append(o)
static func turn(_a: Arena, a0: float, t: float) -> float: return a0 + t * 4.5
static func step(a: Arena, dt: float) -> void:
	for o in a.gags:
		o.t -= dt
		if o.has("v"): o.p += o.v * dt
	a.gags = a.gags.filter(func(o): return o.t > 0)
static func low(c: CanvasItem, a: Arena) -> void: # 발밑에 깔리는 것
	for o in a.gags:
		var q: Vector2 = o.get("p", a.hero.p) * Art.U
		var u: float = 1.0 - o.t / o.full
		match o.k:
			"drop", "bomb":
				c.draw_circle(q, o.r * Art.U * (.35 + .65 * u), Color(o.c, .16))
				c.draw_arc(q, o.r * Art.U, 0, TAU, 40, Color(o.c, .55), 2)
			"pool":
				var r: float = o.r * Art.U * minf(1, minf(u * 8, o.t * 4))
				c.draw_circle(q, r, Color(o.c, .26))
				c.draw_circle(q, r * .68, Color(o.c, .2))
				c.draw_arc(q, r, 0, TAU, 40, Color(o.c.lightened(.3), .7), 2)
				for i in 9: # 보글보글 솟는 방울
					var w := fmod(a.clock * 1.1 + i * .37, 1.0)
					var p := q + Vector2.from_angle(i * 2.4) * r * (.25 + .08 * i)
					c.draw_rect(Rect2((p - Vector2(1, w * 9)).round(), Vector2(2, 2) * (2 if i % 3 == 0 else 1)), Color(o.c.lightened(.45), sin(w * PI)))
static func high(c: CanvasItem, a: Arena) -> void:
	for o in a.gags:
		var q: Vector2 = o.get("p", a.hero.p) * Art.U
		var u: float = 1.0 - o.t / o.full
		match o.k:
			"drop": Art.put(c, o.mesh, q + Vector2(70, -260) * (1 - u * u) - Vector2(0, 8), Vector2.ONE * o.z, u * 3.0)
			"fly": Art.put(c, o.mesh, q - Vector2(0, 8), Vector2.ONE * o.z, o.v.angle() + PI / 4)
			"pop": Art.put(c, o.mesh, q - Vector2(0, 6 + sin(u * PI) * 16), Vector2.ONE * o.z * minf(1, u * 6), 0, Color(1, 1, 1, minf(1, o.t * 8)))
			"bomb": Art.put(c, o.mesh, q - Vector2(0, 8), Vector2.ONE * o.z * (1 + .12 * sin(u * u * 40)), 0, Color(2, 2, 2) if fmod(u * u * 9, 1.0) > .6 else Color.WHITE)
			"spin": for i in 4: Art.put(c, o.mesh, q + Vector2.from_angle(turn(a, o.a, o.full - o.t) + TAU * i / 4) * 3.0 * Art.U - Vector2(0, 8), Vector2.ONE * o.z * minf(1, minf(u * 12, o.t * 4)), a.clock * 6)
