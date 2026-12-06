class_name ScreenFill
extends Node










































const WIDE: = 16.0 / 9.0

const SAME: = 0.004


static var _on: = -1

static var _forced: = false

static var _live: Node = null

const MENUS: = ["menu", "tester_menu", "army_menu", "force_menu", "loadout_menu"]

var game: Node = null



static func on() -> bool:
	if _on < 0:
		_on = 0
		if UserArgs.args.has("--noscreenfill"):
			_forced = true
		elif UserArgs.args.has("--screenfill"):
			_on = 1
			_forced = true
		elif DisplayServer.get_name() != "headless":
			var prefs: = ConfigFile.new()
			if PlainVar.load_config(prefs, Game.DISPLAY_PREFS) == OK\
			and bool(prefs.get_value("display", "fill_screen", false)):
				_on = 1
	return _on == 1



static func set_on(v: bool) -> void :
	if on() == v:
		return
	_on = 1 if v else 0
	if not _forced:
		var prefs: = ConfigFile.new()
		PlainVar.load_config(prefs, Game.DISPLAY_PREFS)
		prefs.set_value("display", "fill_screen", v)
		prefs.save(Game.DISPLAY_PREFS)
	if _live != null and is_instance_valid(_live):
		_live.set_process(true)
		_live.call(&"follow")





static func apply(win: Window) -> void :
	if win == null or DisplayServer.get_name() != "headless":
		return
	for a in UserArgs.args:
		var s: = String(a)
		if s.begins_with("--screensize="):
			var p: = s.substr(13).split("x")
			if p.size() == 2 and int(p[0]) > 0 and int(p[1]) > 0:
				win.size = Vector2i(int(p[0]), int(p[1]))


func _init() -> void :
	name = "ScreenFill"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _enter_tree() -> void :
	_live = self


func _exit_tree() -> void :
	if _live == self:
		_live = null




func _ready() -> void :
	set_process(on())


func _process(_delta: float) -> void :
	follow()
	if not on() and get_tree().root.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP:
		set_process(false)





func follow() -> void :
	if not is_inside_tree():
		return
	var win: = get_tree().root
	var want: Window.ContentScaleAspect = Window.CONTENT_SCALE_ASPECT_EXPAND if on() and face()\
	else Window.CONTENT_SCALE_ASPECT_KEEP
	if win.content_scale_aspect != want:
		win.content_scale_aspect = want




func face() -> bool:
	if game == null or not is_instance_valid(game):
		return false
	if game.get("arena") == null or game.get("_menu_backdrop") == true or game.get("match_over") == true:
		return false
	for key: String in MENUS:
		var m = game.get(key)
		if m != null and is_instance_valid(m) and m.get("visible") == true:
			return false
	return true



static func aspect(vp: Viewport) -> float:
	if vp == null:
		return WIDE
	var s: = vp.get_visible_rect().size
	return s.x / maxf(s.y, 1.0)





static func frame(vp: Viewport) -> Vector2:
	var a: = aspect(vp)
	if not on() or a >= WIDE - SAME:
		return Vector2(a, 1.0)
	return Vector2(WIDE, WIDE / a)




static func tall(vp: Viewport) -> float:

	if not on():
		return 1.0
	return frame(vp).y





static func reach(z: float, vp: Viewport) -> float:
	var f: = frame(vp)
	return 0.5 * Vector2(z * f.x, z * f.y / Game.PITCH_SIN).length()




static func reach_scale(vp: Viewport) -> float:
	if not on():
		return 1.0
	var a: = aspect(vp)
	if absf(a - WIDE) < SAME:
		return 1.0
	var f: = frame(vp)
	return Vector2(f.x, f.y / Game.PITCH_SIN).length() / Vector2(WIDE, 1.0 / Game.PITCH_SIN).length()





static func zoom_cap(vp: Viewport) -> float:
	var k: = reach_scale(vp)
	return 1.0 / k if k > 1.0 else 1.0
