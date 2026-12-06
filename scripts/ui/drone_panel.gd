class_name DronePanel
extends CanvasLayer
























signal pick_area_requested()
signal fly_requested()
signal launch_requested()
signal stand_down_requested()
signal closed()

static var BG: = Color(0.055, 0.065, 0.08, 0.97)
static var EDGE: = Color(0.16, 0.62, 0.66, 0.85)
static var ACCENT: = Color(0.3, 0.86, 0.9)
static var DIM: = Color(0.52, 0.58, 0.63)

var _dim: = DIM
static var WARN: = Color(0.95, 0.62, 0.24)





static var new_look: = not UserArgs.args.has("--olddronepanel") and not UserArgs.args.has("--oldhud")

static var LIVE: = Color(0.933, 0.808, 0.557)

const W: = 316.0



const OFFSET: = Vector2(18, -8)

var op: DroneOperator = null

var _root: Control = null
var _panel: PanelContainer = null
var _title: Label = null
var _status: Label = null
var _pips: Control = null
var _note: Label = null
var _pick: Button = null
var _fly: Button = null
var _again: Button = null
var _down: Button = null


func _ready() -> void :
	layer = 38
	if new_look and HudLook.u2_rest:
		_dim = Dossier.DIM
	process_mode = Node.PROCESS_MODE_ALWAYS

	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)




	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.gui_input.connect(_on_backdrop)
	add_child(_root)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", _box(BG, EDGE))
	if new_look and HudLook.u2_rest:
		_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		_panel.draw.connect( func() -> void : Dossier.glass(_panel, Rect2(Vector2.ZERO, _panel.size)))
	_panel.custom_minimum_size = Vector2(W, 0)
	_root.add_child(_panel)

	var pad: = MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 16)
	_panel.add_child(pad)

	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 9)
	pad.add_child(col)

	_title = Label.new()
	_title.text = "FPV SECTION"
	_title.add_theme_font_size_override("font_size", 19)
	_title.add_theme_color_override("font_color", ACCENT)
	if new_look and HudLook.u2_rest:
		Dossier.type()
		_title.add_theme_font_override("font", Dossier.caps_font)
		_title.add_theme_font_size_override("font_size", 12)
		_title.add_theme_color_override("font_color", Dossier.INK)
	col.add_child(_title)

	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 13)
	_status.add_theme_color_override("font_color", _dim)
	if new_look and HudLook.u2_rest:
		_status.add_theme_font_override("font", Dossier.caps_font)
		_status.add_theme_font_size_override("font_size", 10)
	col.add_child(_status)




	_pips = Control.new()
	_pips.custom_minimum_size = Vector2(W, 12)
	_pips.draw.connect(_draw_pips)
	col.add_child(_pips)

	col.add_child(_rule())


	_fly = _button("FLY IT YOURSELF", true)
	_fly.pressed.connect( func():
		fly_requested.emit()
		close())
	col.add_child(_fly)

	_pick = _button("SELECT TARGET AREA", true)
	_pick.pressed.connect( func():
		pick_area_requested.emit()
		close())
	col.add_child(_pick)

	_again = _button("LAUNCH ON LAST AREA", false)
	_again.pressed.connect( func():
		launch_requested.emit()
		close())
	col.add_child(_again)

	_down = _button("STAND DOWN", false)
	_down.pressed.connect( func():
		stand_down_requested.emit()
		close())
	col.add_child(_down)

	_note = Label.new()
	_note.add_theme_font_size_override("font_size", 12)
	_note.add_theme_color_override("font_color", _dim)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(W - 32, 0)
	col.add_child(_note)

	hide()




func _box(fill: Color, edge: Color) -> StyleBoxFlat:
	var b: = StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = edge
	b.set_border_width_all(1)
	b.set_corner_radius_all(7)
	b.shadow_color = Color(0, 0, 0, 0.45)
	b.shadow_size = 12
	return b


func _rule() -> Control:
	var r: = ColorRect.new()
	r.color = Color(1, 1, 1, 0.07)
	r.custom_minimum_size = Vector2(0, 1)
	return r


func _button(text: String, primary: bool) -> Button:
	var b: = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 34)
	b.add_theme_font_size_override("font_size", 14)
	var base: = Color(0.1, 0.26, 0.28) if primary else Color(0.11, 0.12, 0.14)
	var line: = EDGE if primary else Color(1, 1, 1, 0.12)
	b.add_theme_stylebox_override("normal", _flat(base, line))
	b.add_theme_stylebox_override("hover", _flat(base.lightened(0.16), ACCENT))
	b.add_theme_stylebox_override("pressed", _flat(base.darkened(0.2), ACCENT))
	b.add_theme_stylebox_override("disabled", _flat(Color(0.09, 0.09, 0.1), 
		Color(1, 1, 1, 0.06)))
	b.add_theme_color_override("font_color", 
		ACCENT if primary else Color(0.82, 0.86, 0.89))
	b.add_theme_color_override("font_hover_color", Color(0.95, 0.99, 1.0))
	b.add_theme_color_override("font_disabled_color", Color(0.34, 0.36, 0.38))
	if new_look and HudLook.u2_rest:
		RideMenu.dress(b)
		if primary:

			var on: = HudLook.tile_box(HudLook.ON).duplicate() as StyleBoxFlat
			on.content_margin_left = 12.0
			on.content_margin_right = 12.0
			b.add_theme_stylebox_override("normal", on)
			b.add_theme_color_override("font_color", LIVE)
	return b


func _flat(fill: Color, edge: Color) -> StyleBoxFlat:
	var s: = StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(5)
	s.content_margin_left = 12
	s.content_margin_right = 12
	return s


func _draw_pips() -> void :
	if op == null:
		return
	var r: = 5.0
	for i in DroneOperator.DRONES:
		var c: = Vector2(r + float(i) * (r * 2.0 + 8.0), 6.0)
		if i < op.drones_left:
			_pips.draw_circle(c, r, LIVE if new_look and HudLook.u2_rest else ACCENT)
		else:
			_pips.draw_arc(c, r, 0.0, TAU, 14, Color(1, 1, 1, 0.16), 1.0)









func open(operator: DroneOperator, at: Vector2) -> void :
	op = operator
	if op == null:
		return
	_refresh()
	show()



	await get_tree().process_frame
	if not visible:
		return
	var vp: = _root.size
	var size: = _panel.size
	var p: = at + OFFSET
	p.x = clampf(p.x, 8.0, maxf(vp.x - size.x - 8.0, 8.0))
	p.y = clampf(p.y, 8.0, maxf(vp.y - size.y - 8.0, 8.0))
	_panel.position = p


func close() -> void :
	if not visible:
		return
	hide()
	op = null
	closed.emit()


func _process(_delta: float) -> void :
	if visible:
		if op == null or not is_instance_valid(op) or op.body == null\
		or op.body.dead or op.body.downed:


			close()
			return
		_refresh()


func _refresh() -> void :
	if op == null:
		return
	_title.text = "FPV  %s" % op.body.name
	_status.text = op.status()
	_status.add_theme_color_override("font_color", 
		(LIVE if new_look and HudLook.u2_rest else ACCENT) if op.busy() else _dim)
	_pips.queue_redraw()

	var can: bool = op.drones_left > 0
	_fly.visible = FpvPilot.enabled
	_fly.disabled = not can and not (op.flying != null and is_instance_valid(op.flying))
	_pick.disabled = not can
	_again.disabled = not can or op.area == Vector3.INF
	_again.visible = op.area != Vector3.INF
	_down.visible = op.busy()

	if not can:
		_note.text = "Out of aircraft. He is a rifleman again."
		_note.add_theme_color_override("font_color", WARN)
	elif op.busy():
		_note.text = "He is off the line while he flies. Stand him down to get "\
		+ "him back."
		_note.add_theme_color_override("font_color", _dim)
	else:
		_note.text = "He will take the nearest cover, sit down and fly one in. "\
		+ "Scroll while placing to size the area."
		_note.add_theme_color_override("font_color", _dim)


func _on_backdrop(e: InputEvent) -> void :


	if e is InputEventMouseButton and e.pressed:
		close()
		_root.accept_event()


func _unhandled_key_input(e: InputEvent) -> void :
	if visible and e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()
