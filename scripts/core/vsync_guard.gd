class_name VsyncGuard
extends RefCounted




















static var on: bool = not UserArgs.args.has("--oldvsyncoff")

const NEEDLE: = "Couldn't create Vulkan swapchain"

const WITHIN_S: = 60.0

static var taken_back: = 0

static var _off_ms: = -1
static var _pending: = false
static var _game: WeakRef = null



static func turned(g: Node, sync: bool) -> void :
	_game = weakref(g)
	_off_ms = -1 if sync else Time.get_ticks_msec()
	_refused_ms.clear()








const REFUSALS: = 3
const REFUSALS_S: = 20.0
static var old_first: bool = UserArgs.args.has("--oldvsyncfirst")
static var _refused_ms: Array[int] = []



static func engine_said(message: String) -> void :
	if not on or _off_ms < 0 or _pending or not message.contains(NEEDLE):
		return
	var now: = Time.get_ticks_msec()
	if now - _off_ms > int(WITHIN_S * 1000.0):
		return
	if not old_first:
		_refused_ms.append(now)
		while not _refused_ms.is_empty() and now - _refused_ms[0] > int(REFUSALS_S * 1000.0):
			_refused_ms.pop_front()
		if _refused_ms.size() < REFUSALS:
			return
		_refused_ms.clear()
	_pending = true
	_take_back.call_deferred()



static func _take_back() -> void :
	_pending = false
	var g = _game.get_ref() if _game != null else null
	if g == null or not is_instance_valid(g) or _off_ms < 0:
		return
	var q = g.get("quality")
	if q == null or bool(q.vsync):
		_off_ms = -1
		return
	_off_ms = -1
	taken_back += 1
	g.call(&"set_vsync", true)
	for menu in [g.get("pause_menu"), g.get("tester_menu")]:
		if menu != null and is_instance_valid(menu) and menu.has_method("set_vsync"):
			menu.call(&"set_vsync", true)
	print("[vsync] this screen refused VSYNC off (the engine could not make its swapchain): VSYNC is back on")
	if PlayLog.on:
		PlayLog.note("MENU", "VSYNC back on: this screen refused it off")
