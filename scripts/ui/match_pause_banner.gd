class_name MatchPauseBanner
extends CanvasLayer










const W: = 360.0
const TOP_FRACTION: = 0.24

var game: Game = null

var _veil: Control
var _sheet: Control
var _title: Label
var _who: Label
var _resume: Button

var _rule_box: Control
var _air_low: Control
var _left: Label
var _shown: = false


var _fed: = -1000

const STALE_FRAMES: = 30


func _ready() -> void :
	layer = 44
	process_mode = Node.PROCESS_MODE_ALWAYS
	_veil = MenuStyle.vignette(0.34)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_veil.visible = false
	add_child(_veil)

	var sheet: = TesterMenu.GlassSheet.new()
	sheet.solid = 0.62
	sheet.name = "PauseBanner"
	sheet.add_theme_constant_override("margin_left", 24)
	sheet.add_theme_constant_override("margin_right", 24)
	sheet.add_theme_constant_override("margin_top", 18)
	sheet.add_theme_constant_override("margin_bottom", 16)
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	sheet.visible = false
	add_child(sheet)
	_sheet = sheet

	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(col)
	_title = Label.new()
	_title.add_theme_font_override("font", MenuStyle.font(650, 20, 3.2))
	_title.add_theme_font_size_override("font_size", 20)
	_title.add_theme_color_override("font_color", MenuStyle.INK)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_indent(_title))
	_who = MenuStyle.note("", MenuStyle.DIM, W - 14.0)
	col.add_child(_indent(_who))
	col.add_child(MenuStyle.gap(10))
	var rule: = MarginContainer.new()
	rule.add_theme_constant_override("margin_left", 14)
	rule.add_theme_constant_override("margin_right", 14)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.add_child(MenuStyle.rule(0.0, Dossier.HAIR))
	col.add_child(rule)
	_rule_box = rule
	_air_low = MenuStyle.gap(8)
	col.add_child(_air_low)
	_resume = MenuStyle.item("RESUME", W)
	_resume.pressed.connect(_on_resume)
	_resume.mouse_entered.connect( func() -> void : _resume.grab_focus())
	col.add_child(_resume)
	_left = MenuStyle.note("", MenuStyle.MUTE, W - 14.0)
	col.add_child(_indent(_left))
	get_viewport().size_changed.connect(_place)


func _indent(c: Control) -> MarginContainer:
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m





func show_state(held: bool, count_s: float, left_s: float, who: String, mine: int) -> void :
	_fed = Engine.get_process_frames()
	if not held:
		if _shown:
			_shown = false
			_veil.visible = false
			_sheet.visible = false
			var f: = get_viewport().gui_get_focus_owner()
			if f == _resume:
				f.release_focus()
		return
	if count_s >= 0.0:
		_title.text = "STARTING IN %d" % maxi(1, int(ceil(count_s)))
		_who.text = ("%s started it again" % who) if who != "" else "the pause is over"
		_resume.visible = false
		_left.visible = false
		_rule_box.visible = false
		_air_low.visible = false
	else:
		_title.text = "PAUSED"
		var s: = maxi(0, int(ceil(left_s)))
		_who.text = "by %s  ·  starts again in %d:%02d" % [who if who != "" else "a player", s / 60, s % 60]
		_resume.visible = true
		_left.visible = true
		_rule_box.visible = true
		_air_low.visible = true
		_left.text = "no pauses left for you" if mine <= 0 else ("1 pause left for you" if mine == 1
			else "%d pauses left for you" % mine)
	if not _shown:
		_shown = true
		_veil.visible = true
		_sheet.visible = true
	_place()



func _place() -> void :
	if _sheet == null or not _sheet.visible:
		return

	if not is_inside_tree():
		return
	var vp: = get_viewport().get_visible_rect().size
	ScreenFit.resize(_sheet, Vector2(W + 48.0, 0.0))
	_sheet.position = Vector2(round((vp.x - _sheet.size.x) * 0.5), round(vp.y * TOP_FRACTION))


func _on_resume() -> void :
	NetPause.ask_local(game, false)



func _process(_d: float) -> void :
	if not _shown:
		return
	var live: bool = game != null and is_instance_valid(game) and not game._menu_backdrop\
	and not (game.tester_menu != null and is_instance_valid(game.tester_menu))
	if not live or Engine.get_process_frames() - _fed > STALE_FRAMES:
		show_state(false, -1.0, 0.0, "", 0)



func _unhandled_input(e: InputEvent) -> void :
	if not _shown or game == null or not get_tree().paused or not (e is InputEventKey):
		return
	var k: = e as InputEventKey
	if not k.pressed or k.echo or k.keycode != KEY_ESCAPE:
		return
	var pm = game.pause_menu
	if pm != null and is_instance_valid(pm) and not pm.is_open:
		pm.open()
		get_viewport().set_input_as_handled()
