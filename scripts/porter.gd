class_name Porter
extends RefCounted
# 저장 코드를 게임 밖으로 내보내고 들여온다. 웹에서는 글상자를 띄우고(web/shell.html), 아니면 클립보드를 쓴다.
static var keep: Array = [] # 브라우저가 부를 함수는 붙들고 있어야 한다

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
