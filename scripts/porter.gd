class_name Porter
extends RefCounted
# 저장 코드를 게임 밖으로 내보내고 들여온다. 웹에서는 글상자를 띄우고(web/shell.html), 아니면 클립보드를 쓴다.
static var keep: Array = [] # 브라우저가 부를 함수는 붙들고 있어야 한다

# ---------- 계정 (web/account.js) ----------
static func online() -> JavaScriptObject: # 로그인한 판. 서버가 없는 판이면 null
	return JavaScriptBridge.get_interface("account") if web() and JavaScriptBridge.eval("!!window.account", true) else null
static func desk() -> String: # 이 계정의 저장을 펼쳐 두고 그 길을 알려 준다
	var a := online()
	if not a: return ""
	var p := "user://u_%s.json" % str(a.id())
	var code := str(a.code())
	var d := Vault.import_code(code) if code else {}
	if code and d.is_empty(): a.broken() # 읽지 못한 기록을 빈 것으로 덮지 않게 멈춘다
	for e in ["", ".bak"]: if FileAccess.file_exists(p + e): DirAccess.remove_absolute(p + e)
	if d:
		var f := FileAccess.open(p, FileAccess.WRITE)
		f.store_string(JSON.stringify(d))
		f.close()
	return p
static var who_ := ""
static func who() -> String: # 로그인한 아이디. 계정이 없는 판에서는 용사
	if not who_:
		var a := online()
		who_ = str(a.who()) if a else ""
		if not who_ or who_ == "<null>": who_ = "용사"
	return who_
static func title(on: bool) -> void: # 첫 화면에만 이름표를 단다
	var a := online()
	if a: a.title(on)
static func sync(v: Vault) -> void:
	var a := online()
	if a: a.save(v.export_code(), JSON.stringify(v.brief()))

static func web() -> bool: return OS.has_feature("web")
static func give(code: String) -> void:
	if not web():
		DisplayServer.clipboard_set(code)
		return
	JavaScriptBridge.get_interface("window").saveBox("give", code, null)
static func take(f: Callable) -> void: # f(글자). 그만두면 부르지 않는다
	if not web():
		f.call(DisplayServer.clipboard_get())
		return
	var cb := JavaScriptBridge.create_callback(func(a): f.call_deferred(str(a[0])))
	keep = [cb]
	JavaScriptBridge.get_interface("window").saveBox("take", "", cb)
