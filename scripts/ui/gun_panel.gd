class_name GunPanel
extends Control



























static var on: bool = not UserArgs.args.has("--nogunpanel")

const WIDTH: = 216.0
const EDGE_KEEP: = 8.0
const LIFT: = 2.6
const REFRESH: = 0.2

var cmd: Node = null
var gun: MgNest = null

var _panel: PanelContainer = null
var _who: Array = []
var _belt: Array = []
var _man: Button = null
var _leave: Button = null
var _t: = 0.0

var _opened: = -1



static func open(c: Node, n: MgNest) -> void :
	if not on or c == null or n == null or not is_instance_valid(n):
		return

	var p = c.get_meta(&"gun_panel") if c.has_meta(&"gun_panel") else null
	if p == null or not is_instance_valid(p):
		p = new()
		p.cmd = c
		var host: Node = c
		var post_panel = c.get(&"_post_panel")
		if post_panel != null and is_instance_valid(post_panel) and post_panel.get_parent() != null:
			host = post_panel.get_parent()
		host.add_child(p)
		c.set_meta(&"gun_panel", p)
	p.gun = n
	p.visible = true
	p._t = 0.0
	p._opened = Engine.get_process_frames()
	p.refresh()


static func close_on(c: Node) -> void :
	if c == null or not c.has_meta(&"gun_panel"):
		return
	var p = c.get_meta(&"gun_panel")
	if p != null and is_instance_valid(p):
		p.visible = false
		p.gun = null


func _init() -> void :
	name = "GunPanel"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	Dossier.type()
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: = StyleBoxEmpty.new()
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 10.0
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.draw.connect( func() -> void :
		Dossier.glass(_panel, Rect2(Vector2.ZERO, _panel.size)))
	add_child(_panel)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.custom_minimum_size = Vector2(WIDTH, 0.0)
	_panel.add_child(col)
	col.add_child(_label("MACHINE GUN", Dossier.title_font, 11, Dossier.INK))
	var gap: = Control.new()
	gap.custom_minimum_size = Vector2(0.0, 3.0)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)
	_who = _row(col, "GUNNER")
	_belt = _row(col, "BELTS")
	var rule: = ColorRect.new()
	rule.color = Dossier.HAIR
	rule.custom_minimum_size = Vector2(0.0, 1.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)
	_man = _word_row(col, "MAN IT")
	_man.pressed.connect(_on_word.bind(0))
	_man.tooltip_text = "The nearest free man of yours within its call goes to it"
	_leave = _word_row(col, "LEAVE IT")
	_leave.pressed.connect(_on_word.bind(1))
	_leave.tooltip_text = "Its man steps off and the gun stays empty until you say otherwise"


func _label(text: String, font: Font, px: int, c: Color) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



func _row(col: VBoxContainer, words: String) -> Array:
	var row: = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	var name_l: = _label(words, Dossier.caps_font, 9, Dossier.MUTE)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_l)
	var value: = _label("", Dossier.num_font, 12, Dossier.INK)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	col.add_child(row)
	return [value]


func _word_row(col: VBoxContainer, words: String) -> Button:
	var b: = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(WIDTH, 26.0)
	var flat: = StyleBoxEmpty.new()
	var lit: = StyleBoxFlat.new()
	lit.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	lit.border_width_left = 2
	lit.border_color = Dossier.GOLD
	for st in ["normal", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, flat)
	for st in ["hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, lit)
	var row: = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0
	row.offset_right = -2.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_l: = _label(words, Dossier.caps_font, 10, Dossier.INK)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_l)
	var note: = _label("", Dossier.num_font, 11, Dossier.MUTE)
	note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(note)
	b.add_child(row)
	b.set_meta("name", name_l)
	b.set_meta("note", note)
	col.add_child(b)
	return b


func _offer(b: Button, why: String) -> void :
	b.disabled = why != ""
	(b.get_meta("note") as Label).text = why
	(b.get_meta("name") as Label).add_theme_color_override("font_color", Dossier.INK if why == "" else Dossier.MUTE)


func is_open() -> bool:
	return visible


func _process(delta: float) -> void :
	if not visible:
		return
	if gun == null or not is_instance_valid(gun) or cmd == null or not is_instance_valid(cmd):
		visible = false
		gun = null
		return
	_place()
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH
		refresh()



func refresh() -> void :
	if gun == null or not is_instance_valid(gun):
		return

	var manned: bool = gun.manned() or (Net.puppet() and cmd != null and cmd.has_method("_drawn_on") and bool(cmd.call("_drawn_on", gun)))
	var coming: bool = gun.walker != null and is_instance_valid(gun.walker)
	var left: bool = gun.left_empty
	var who: = (_who[0] as Label)
	who.text = "ON IT" if manned else ("COMING" if coming else ("LEFT EMPTY" if left else "NOBODY"))
	who.add_theme_color_override("font_color", Dossier.INK if manned or coming else Dossier.WARN)
	(_belt[0] as Label).text = "%d" % (int(gun.belts) + (1 if int(gun.belt) > 0 else 0))
	_offer(_man, "MANNED" if manned else ("ON HIS WAY" if coming else ""))
	_offer(_leave, "" if (manned or coming or not left) else "EMPTY")


func _place() -> void :
	var g: Node = cmd.get(&"game")
	if g == null or not g.has_method("view_camera"):
		return
	var cam: Camera3D = g.view_camera()
	if cam == null:
		return
	var at: Vector3 = gun.global_position + Vector3.UP * LIFT
	var behind: = cam.is_position_behind(at)
	if _panel.visible == behind:
		_panel.visible = not behind
	if behind:
		return
	_panel.reset_size()
	var box: = _panel.get_combined_minimum_size()
	var screen: = get_viewport_rect().size
	var p: = cam.unproject_position(at) - Vector2(box.x * 0.5, box.y)
	p.x = clampf(p.x, EDGE_KEEP, maxf(screen.x - box.x - EDGE_KEEP, EDGE_KEEP))
	p.y = clampf(p.y, EDGE_KEEP, maxf(screen.y - box.y - EDGE_KEEP, EDGE_KEEP))
	if ScreenFit.menus_clear and is_inside_tree():
		var view: = Rect2(Vector2.ZERO, screen)
		p = ScreenFit.clear_of(Rect2(p, box), ScreenFit.standing(get_tree().root, view, self), view, 8.0, EDGE_KEEP)
	_panel.position = p
	_panel.size = box


func _on_word(word: int) -> void :
	if gun != null and is_instance_valid(gun) and cmd != null and is_instance_valid(cmd):
		cmd.call("_gun_word", gun, word)
	_t = 0.0


func _input(e: InputEvent) -> void :
	if not visible:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		visible = false
		gun = null
		get_viewport().set_input_as_handled()
		return

	if e is InputEventMouseButton and e.pressed and Engine.get_process_frames() != _opened:
		if not Rect2(_panel.position, _panel.size).has_point((e as InputEventMouseButton).position):
			visible = false
			gun = null
