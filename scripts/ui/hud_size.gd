class_name HudSize
extends Node
























const LOOK: = preload("res://scripts/ui/hud_look.gd")
const MIN: = 0.7
const STEP: = 0.05

const MENUS: = ["menu", "tester_menu", "army_menu", "force_menu", "loadout_menu"]

static var _size: = -1.0

static var _forced: = false

static var _dragging: = false
static var _pending: = 1.0

static var _live: Node = null

var game: Node = null



static func size() -> float:
	if _size < 0.0:
		_size = 1.0
		if not LOOK.on:
			return _size



		if DisplayServer.get_name() == "headless":
			return _size
		for a in UserArgs.args:
			if String(a).begins_with("--hudsize="):
				_size = clampf(float(String(a).substr(10)), MIN, 1.0)
				_forced = true
				return _size
		var prefs: = ConfigFile.new()
		if PlainVar.load_config(prefs, Game.DISPLAY_PREFS) == OK:
			_size = clampf(float(prefs.get_value("ui", "hud_size", 1.0)), MIN, 1.0)
	return _size



static func set_size(v: float) -> void :
	var was: = size()
	_size = clampf(snappedf(v, STEP), MIN, 1.0)
	if _live != null and is_instance_valid(_live):
		_live.set_process(true)
	if _forced or is_equal_approx(was, _size):
		return
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, Game.DISPLAY_PREFS)
	prefs.set_value("ui", "hud_size", _size)
	prefs.save(Game.DISPLAY_PREFS)






static func row(width: float) -> Button:
	_pending = size()
	var b: = MenuStyle.slider_row("UI size", size(), _picked, width)
	var s: = b.get_meta("slider") as HSlider
	s.min_value = MIN
	s.step = STEP
	s.set_value_no_signal(size())
	MenuStyle.set_value(b, MenuStyle.percent(size()))
	s.drag_started.connect( func() -> void : _dragging = true)
	s.drag_ended.connect( func(_moved: bool) -> void :
		_dragging = false
		set_size(_pending))
	return b


static func _picked(v: float) -> void :
	_pending = v
	if not _dragging:
		set_size(v)



static func nudge(b: Button, d: int) -> void :
	set_size(size() + STEP * float(d))
	_pending = size()
	MenuStyle.set_slider(b, size())


func _init() -> void :
	name = "HudSize"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _enter_tree() -> void :
	_live = self



func _ready() -> void :
	set_process(size() < 1.0)



func _face() -> bool:
	if game == null or not is_instance_valid(game):

		var d: = get_parent()
		game = d.get("game") as Node if d != null else null
		if game == null:
			return false
	if game.get("match_over") == true:
		return false
	for key: String in MENUS:
		var m = game.get(key)
		if m != null and is_instance_valid(m) and m.get("visible") == true:
			return false
	return true


func _process(_delta: float) -> void :
	var want: = size() if _face() else 1.0
	var win: = get_tree().root
	if not is_equal_approx(win.content_scale_factor, want):
		win.content_scale_factor = want

	if is_equal_approx(size(), 1.0) and is_equal_approx(win.content_scale_factor, 1.0):
		set_process(false)









static var exit_rule: bool = not UserArgs.args.has("--oldhudexit")


func _exit_tree() -> void :
	if _live == self:
		_live = null
	var win: = get_tree().root if is_inside_tree() else null
	if win != null and not is_equal_approx(win.content_scale_factor, 1.0):
		if exit_rule:
			win.set_deferred(&"content_scale_factor", 1.0)
		else:
			win.content_scale_factor = 1.0
