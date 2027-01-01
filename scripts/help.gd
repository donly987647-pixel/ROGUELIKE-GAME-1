class_name Help
extends RefCounted
# 물음표 단추로 여는 길잡이. 시설마다 [그림, 제목, 설명]
const TOPIC := {"town": "처음이라면", "gate": "던전", "drops": "전리품 표", "bag": "장비 관리", "me": "내 정보", "smith": "대장간", "stash": "창고", "sell": "상점", "codex": "도감관", "board": "의뢰", "dojo": "수련장", "gacha": "뽑기방", "wear": "명예의 전당", "pet": "펫 목장", "tower": "끝없는 탑"}
static func text(id: String, v: Vault) -> Array:
	match id:
		"town": return [
			["q_gate", "한 판의 흐름", "무기 종류를 고르고, 그 종류로 가진 무기 가운데 들고 갈 것을 눌러 던전으로 떠납니다. 한 판은 3막이고, 막마다 방 %d개와 보스 하나가 있습니다." % D.ROOMS],
			["u_shop", "줍고 입고 강해지기", "적과 상자가 떨어뜨린 장비는 더 강하면 바로 입습니다. 모험 중에는 고른 무기 종류만 쓸 수 있습니다."],
			["u_gold", "잃는 것과 지키는 것", "막 보스를 잡으면 그 막에서 얻은 장비와 골드가 내 것이 됩니다. 그 전에 쓰러지면 그 막에서 얻은 것만 잃습니다."],
			["u_xp", "쓰러져도 남는 것", "경험은 절대 잃지 않습니다. 레벨이 오르면 강해지고, 레벨에는 끝이 없습니다."],
			["i_great2", "무기 돌려 쓰기", "쓰지 않은 무기에는 기운이 쌓여 다음에 들 때 더 강합니다. 무기 숙련은 어떤 무기를 들어도 통합니다."],
			["r_rainbow", "아홉 등급", "일반, 희귀, 레어, 영웅, 전설, 유니크, 신화, 고대, 태초 순서로 귀합니다. 장비, 유물, 펫이 모두 같습니다."]]
		"gate": return [
			["i_great2", "푹 쉰 무기와 숙련", "보스를 하나라도 잡고 돌아오면 쓰지 않은 무기마다 기운이 하나씩 쌓입니다(최대 %d). 그 무기를 들고 가면 기운 하나마다 %s. 숙련은 낮을수록 빨리 오르니 여러 무기를 쓰는 쪽이 이득입니다." % [D.RESTED, Ui.rest_text(1)]],
			["q_gate", "끝없는 난이도", "3막 보스까지 잡으면 다음 난이도가 열리고, 끝이 없습니다. 높을수록 적이 강해지고 장비 레벨과 전설 이상 확률이 오릅니다."],
			["u_medal", "난이도마다 붙는 규칙", ", ".join(D.TIER_RULE.keys().map(func(x): return "%d부터 %s" % [x, D.TIER_RULE[x]])) + "."],
			["u_medal", "보스 노리기", "전리품 표에서 보스를 골라 노리면 다음 모험부터 그 보스가 자기 지역을 지킵니다. 원하는 장비가 있을 때 쓰세요."],
			["r_clover", "오늘의 수배범", "날마다 보스 하나에게 현상금이 걸립니다. 그날 처음 잡으면 행운 %d%%가 실린 상자를 하나 더 줍니다." % D.WANTED_LUCK],
			["moonbit", "숨은 문", "막마다 정예나 소굴 같은 어려운 방을 깨고 보스를 잡으면 달이 하나 켜집니다. 한 모험에서 %d개를 모두 켜면 숨은 보스의 문이 열립니다." % D.MOON],
			["u_tower", "끝없는 케이크 탑", "3막을 한 번 깨면 열립니다. 어디까지 오를 수 있는지 겨루는 곳입니다."]]
		"tower": return [
			["u_tower", "층", "한 층은 방 2개와 보스 하나입니다. 끝이 없고, 오를수록 적도 장비 레벨도 높아집니다."],
			["u_medal", "기록 선물", "최고 기록을 %d층 넘길 때마다 유니크 이상 장비를 받습니다." % D.DEEP_GIFT],
			["u_gold", "안전한 층", "보스를 잡을 때마다 전리품이 내 것이 됩니다. 쓰러지면 그 층에서 얻은 것만 잃습니다."]]
		"drops": return [
			["u_medal", "보스마다 다른 장비", "지역 네 곳에 보스가 6마리씩 있고 저마다 다른 장비와 기술을 가졌습니다. 유니크나 신화가 나오면 절반은 그 보스 전용입니다."],
			["r_clover", "확률 읽기", "장비 옆의 숫자는 그 보스를 한 번 잡을 때 하나라도 나올 확률입니다. 지금 난이도와 행운, 불운 보정이 모두 들어 있습니다."],
			["u_s_snipe", "이 보스 노리기", "누르면 다음 모험부터 그 보스가 꼭 나옵니다. 다시 누르면 그만둡니다."],
			["r_rainbow", "고대와 태초", "어디서든 나올 수 있지만 보스가 가장 잘 줍니다. 행운을 올리고 난이도를 높이면 확률도 함께 오릅니다."]]
		"bag": return [
			["i_sword1", "입기", "장비를 누르면 지금 것과 견줘 보여 줍니다. 빠르게 두 번 누르면 바로 입습니다. '가장 강하게 입기'는 공격형, 균형형, 생존형 가운데 골라 세트와 특수 효과까지 따져 줍니다."],
			["r_diamondsugar", "품질 F ~ SS", "같은 장비라도 품질이 다릅니다. " + ", ".join(D.QUAL.map(func(x): return "%s급 %d%%" % [x[0], roundi(x[1] * 100)])) + ". SS급은 %s%%로 나오고, 막 보스와 반짝 뽑기에서는 두 번 뽑아 좋은 쪽을 줍니다." % str(D.QUAL[7][2])],
			["u_gold", "강화 · 팔기", "하나를 고르면 바로 강화하고 팔 수 있습니다. 아래의 '모두'에서 할 일을 고르고 등급을 누르면 한꺼번에 치웁니다. 입거나 잠근 것, 강화한 것은 남습니다."],
			["u_shop", "되사기", "마을에서 방금 판 장비는 아래 줄에 남아 같은 값에 되살 수 있습니다."],
			["q_stash", "가방 넓히기", "처음 %d칸에서 %d번까지 %d칸씩 넓힐 수 있습니다. 넘친 장비는 창고로 갑니다." % [D.BAG, D.BAG_MAX, D.BAG_UP]],
			["u_lock", "잠금", "잠근 장비는 팔리지도, 부서지지도 않습니다."]]
		"me": return [
			["i_sword2", "전투력", "때리는 힘과 버티는 힘을 함께 견준 값입니다. 특수 효과와 세트 효과도 하나하나 값을 매겨 셈합니다."],
			["u_heart", "방어력과 받는 피해", "방어력은 많을수록 덜 아프지만 조금씩 효과가 줄고, '받는 피해'는 그만큼 바로 줄어듭니다."],
			["r_clover", "행운", "전설 이상이 나올 확률을 그만큼 곱합니다. 행운 100%면 두 배입니다."],
			["u_s_dash", "재사용 시간과 대시 회복", "재사용 시간이 줄면 기술을, 대시 회복이 빠르면 피하기를 더 자주 씁니다."]]
		"smith": return [
			["u_hammer", "강화", "골드로 두드려 기본 능력치를 키웁니다. +20이 끝입니다. +5까지는 반드시 성공하고, +10까지는 실패해도 부서지지 않습니다."],
			["i_sword2", "강화 나눔", "가장 높이 강화한 무기의 강화가 다른 무기에도 %d%%만큼 통합니다. 다른 종류를 들어도 처음부터 다시 두드리지 않아도 됩니다." % roundi(D.SHARE * 100)],
			["u_fight", "파괴", "+10부터는 2~12%로 장비가 부서집니다. 잠근 장비는 부서질 수 있는 강화를 할 수 없습니다."],
			["r_clover", "찬스 타임", "같은 장비로 세 번 잇달아 실패하면 다음은 무조건 성공합니다."],
			["u_gold", "값", "한 단계마다 골드가 %d%%씩 비싸집니다. 장비 레벨과 등급이 높을수록 더 듭니다." % roundi((D.PLUS_COST - 1) * 100)],
			["r_wand", "옵션 뽑기", "마음에 들지 않는 옵션 하나를 골라 다른 것으로 바꿉니다. 뽑을수록 비싸집니다."],
			["u_shop", "강화 옮기기", "새 장비에는 낀 장비의 강화를 옮길 수 있고, +10을 넘긴 강화는 두 단계까지 깎입니다."]]
		"stash": return [
			["q_stash", "보관", "지금 안 쓰는 장비를 맡기는 곳입니다. 장비 관리에서 창고를 눌러 펼치고, 꺼내면 바로 강화하거나 팔 수 있습니다."],
			["u_gold", "칸 넓히기", "처음 %d칸이고 골드로 %d칸씩 넓힙니다. 넓힐 때마다 비싸집니다." % [D.STASH, D.STASH_UP]],
			["u_shop", "가득 차면", "모험에서 돌아올 때 가방과 창고가 모두 차 있으면 낮은 등급부터 골드로 바뀝니다."]]
		"sell": return [
			["u_shop", "오늘의 진열대", "영웅 등급 이상 장비 3개와 여러 물건이 놓입니다. 하나는 반값입니다. 모험을 다녀오면 모두 바뀌고, 골드를 내면 바로 다시 진열합니다."],
			["q_gacha", "두근두근 뽑기", "골드로 장비를 뽑습니다. 던전의 가게에서는 유물도 뽑습니다."],
			["egg0", "펫의 알", "보스에게서 안 나올 때 여기서 살 수 있습니다."],
			["u_gold", "팔기", "'장비 팔기'를 누르면 장비 관리가 열립니다. 상점에서만 파는 장비도 있으니 가끔 들러 보세요."]]
		"codex": return [
			["q_codex", "수집 기록", "한 번이라도 얻은 장비와 유물, 시너지, 펫이 남습니다. 아직 못 본 것은 ???로 보입니다."],
			["u_medal", "수집 보상", "장비 %d개, 유물 %d개, 시너지 %d개, 펫 %d마리를 모을 때마다 능력치가 영원히 오릅니다. 명예의 전당에서 확인하세요." % ["gear", "relic", "combo", "pet"].map(func(k): return D.SHELF[k].each)],
			["r_clover", "확률표", "지금 난이도와 행운으로 계산한 실제 확률을 모두 보여 줍니다."]]
		"board": return [
			["u_board", "의뢰", "부탁 셋이 늘 붙어 있습니다. 모험하면 저절로 채워지고, 여기 와서 보상을 받습니다."],
			["u_stamp", "도장", "의뢰를 끝낼 때마다 도장 하나. %d개를 모으면 보스급 장비가 든 특별 상자를 받습니다." % D.STAMPS],
			["u_gold", "바꾸기", "하기 싫은 의뢰는 골드를 내고 다른 것으로 바꿉니다."]]
		"dojo": return [
			["q_dojo", "기술 고르기", "무기 다섯 종류마다 기술이 5개씩 있고, 그중 둘을 골라 갑니다. 무기를 바꾸면 그 무기의 기술로 바뀝니다."],
			["u_xp", "레벨업", "방을 깨고 적을 잡으면 경험이 쌓이고 쓰러져도 남습니다. 레벨마다 기본 능력이 오르고, 점수 1점을 마음대로 나눕니다."],
			["u_s_ult_sword", "궁극기", "적을 때리면 게이지가 차고, 가득 차면 둘레를 쓸어버리는 한 방을 씁니다."]]
		"gacha": return [
			["q_gacha", "뽑기", "마음에 드는 기계를 골라 한 번 또는 열 번 뽑습니다. 열 번은 한 번 값이 공짜이고, 높은 등급 하나가 꼭 들어 있습니다."],
			["r_rainbow", "확정", "오래 안 나오면 높은 등급이 반드시 나옵니다. 남은 횟수는 화면에 적혀 있습니다."]]
		"wear": return [
			["u_medal", "칭호", "업적을 이루면 칭호를 얻고, 하나를 골라 힘을 씁니다. 모습은 입은 장비대로입니다."],
			["r_knife", "현상수배", "같은 보스를 1, 5, 15, 40, 100번, 그 뒤로는 100번마다 모든 피해가 %s%%씩 오릅니다." % D.MEDAL_UP],
			["r_rainbow", "수집 보상", "도감을 채울수록 공격력, 생명력, 스킬 피해, 행운이 영원히 오릅니다."]]
		"pet": return [
			["egg0", "알", "보스가 떨어뜨립니다. 안 나올수록 다음 확률이 %d%%씩 오릅니다. 지금은 %d%%입니다." % [D.EGG_UP, mini(100, roundi(D.EGG + D.EGG_UP * v.save.egg_pity))]],
			["q_pet", "펫", "한 마리를 데려가면 함께 싸웁니다. 모두 %d마리이고 " % D.PET.size() + ", ".join(range(D.RAR.size()).map(func(i): return "%s %s" % [D.RAR[i], Ui.pct(D.PET_ODDS[i])])) + " 확률로 태어납니다."],
			["r_clover", "성장", "함께 모험하면 자라고, 같은 펫이 또 태어나면 레벨이 바로 1 오릅니다. 레벨 %d이 끝입니다." % D.PET_XP.size()]]
	return []

static func show(u: Ui, id: String, back: Callable) -> void:
	u.again = func(): show(u, id, back)
	var m := u.screen("help", .6)
	var all := u.col(m, 10)
	var head := u.row(all, 12)
	u.title(head, "길잡이", 36)
	u.gap(head)
	u.button(head, "닫기", back, true).custom_minimum_size.x = 120
	var r: BoxContainer = u.col(all, 10) if u.tall else u.row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var side := u.panel(r, 12)
	var g: GridContainer = u.shelf(side if u.tall else u.scroll(side), 4 if u.tall else 1)
	if not u.tall: side.custom_minimum_size.x = 218
	for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 6)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in TOPIC:
		var b := u.button(g, TOPIC[k], func(): show(u, k, back), false, false, 20)
		u.tab_(b, k == id)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var p := u.panel(r, 22)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var s := u.col(u.scroll(p), 12)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	u.title(s, TOPIC[id], 36)
	for o in text(id, u.v):
		var c := u.panel(s, 14, "card")
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		var w := u.row(c, 16)
		var ic := Icon.make(o[0], 56, Color.WHITE)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		w.add_child(ic)
		var q := u.col(w, 4)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		u.label(q, o[1], 24, Ui.ROSE)
		u.rich(q, o[2], 24 if not u.tall else 20, Ui.TXT, false)
