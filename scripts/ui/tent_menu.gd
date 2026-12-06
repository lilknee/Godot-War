class_name TentMenu
extends Control












signal dismissed

const WIDTH: = 248.0
const EDGE_KEEP: = 8.0
const LIFT: = 6.0
const REFRESH: = 0.2

var game: Node = null
var command: Node = null
var tent: Facility = null

var _panel: PanelContainer = null
var _bearers: Label = null
var _patients: Label = null
var _train: Button = null

var _amb: Button = null
var _point: Label = null
var _t: = 0.0


func _init() -> void :
	name = "TentMenu"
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
	col.add_child(_label("MEDIC TENT", Dossier.title_font, 11, Dossier.INK))
	_bearers = _row(col, "MEDEVAC MEN")
	_patients = _row(col, "PATIENTS")
	var rule: = ColorRect.new()
	rule.color = Dossier.HAIR
	rule.custom_minimum_size = Vector2(0.0, 1.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)
	_train = Button.new()
	_train.focus_mode = Control.FOCUS_NONE
	_train.custom_minimum_size = Vector2(WIDTH, 26.0)
	var flat: = StyleBoxEmpty.new()
	var lit: = StyleBoxFlat.new()
	lit.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	lit.border_width_left = 2
	lit.border_color = Dossier.GOLD
	for st in ["normal", "disabled", "focus"]:
		_train.add_theme_stylebox_override(st, flat)
	for st in ["hover", "pressed", "hover_pressed"]:
		_train.add_theme_stylebox_override(st, lit)
	var row: = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0
	row.offset_right = -2.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm: = _label("TRAIN MEDEVAC", Dossier.caps_font, 10, Dossier.INK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(nm)
	var price: = _label("", Dossier.num_font, 12, Dossier.DIM)
	price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(price)
	_train.add_child(row)
	_train.set_meta("name", nm)
	_train.set_meta("price", price)
	_train.tooltip_text = "A stretcher bearer for this tent: he carries the wounded in"
	_train.pressed.connect(_on_train)
	col.add_child(_train)
	if Ambulance.on:
		_amb = _button(col, "TRAIN AMBULANCE", "An armoured ambulance for this tent: it drives out to the wounded, "\
		+ "four at a time, and brings them in. It waits at the casualty point")
		_amb.pressed.connect(_on_ambulance)
		_point = _row(col, "CASUALTY POINT")



func _button(col: VBoxContainer, words: String, tip: String) -> Button:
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
	var nm: = _label(words, Dossier.caps_font, 10, Dossier.INK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(nm)
	var price: = _label("", Dossier.num_font, 12, Dossier.DIM)
	price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(price)
	b.add_child(row)
	b.set_meta("name", nm)
	b.set_meta("price", price)
	b.tooltip_text = tip
	col.add_child(b)
	return b


func _label(text: String, font: Font, px: int, c: Color) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



func _row(col: VBoxContainer, words: String) -> Label:
	var row: = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w: = _label(words, Dossier.caps_font, 9, Dossier.MUTE)
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(w)
	var v: = _label("", Dossier.caps_font, 10, Dossier.INK)
	row.add_child(v)
	col.add_child(row)
	return v


func open_on(g: Node, cl: Node, f: Facility) -> void :
	game = g
	command = cl
	tent = f
	visible = true
	_t = 0.0
	refresh()


func close() -> void :
	visible = false
	tent = null


func is_open() -> bool:
	return visible


func _process(delta: float) -> void :
	if not visible:
		return
	if tent == null or not is_instance_valid(tent) or tent.hp <= 0.0:
		close()
		dismissed.emit()
		return
	_place()
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH
		refresh()


func refresh() -> void :
	if tent == null or not is_instance_valid(tent) or command == null:
		return
	var queued: int = tent.queue.size() if not Net.puppet() else 0
	_bearers.text = "%d OF %d%s" % [tent.medic_count(), Facility.MEDICS_PER_TENT, 
		("   +%d TRAINING" % queued) if queued > 0 else ""]
	_patients.text = str(tent.patient_count())
	var why: String = command.medevac_why(tent)
	_train.disabled = why != ""
	var cost: = int(ceil(float(command.price_of(CommandLayer.Tool.MEDEVAC))))
	(_train.get_meta("price") as Label).text = str(cost) if why == "" else why
	(_train.get_meta("name") as Label).add_theme_color_override("font_color", 
		Dossier.INK if why == "" else Dossier.MUTE)
	if _amb != null and command.has_method(&"ambulance_why"):
		var aw: String = command.ambulance_why(tent)
		_amb.disabled = aw != ""
		(_amb.get_meta("price") as Label).text = str(Ambulance.PRICE) if aw == "" else aw
		(_amb.get_meta("name") as Label).add_theme_color_override("font_color", Dossier.INK if aw == "" else Dossier.MUTE)
	if _point != null:
		_point.text = "RIGHT-CLICK THE GROUND" if tent.rally == Vector3.INF else "SET"
	_place()


func _on_ambulance() -> void :
	if tent != null and is_instance_valid(tent) and command != null and command.has_method(&"train_ambulance"):
		command.train_ambulance(tent)
	refresh()


func _on_train() -> void :
	if tent != null and is_instance_valid(tent) and command != null:
		command.train_medevac(tent)
	refresh()


func _place() -> void :
	if tent == null or not is_instance_valid(tent) or game == null or not game.has_method("view_camera"):
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var at: Vector3 = tent.global_position + Vector3.UP * LIFT
	if cam.is_position_behind(at):
		return
	_panel.reset_size()
	var box: = _panel.get_combined_minimum_size()
	var screen: = get_viewport_rect().size
	var p: = cam.unproject_position(at) - Vector2(box.x * 0.5, box.y)
	p.x = clampf(p.x, EDGE_KEEP, maxf(screen.x - box.x - EDGE_KEEP, EDGE_KEEP))
	p.y = clampf(p.y, EDGE_KEEP, maxf(screen.y - box.y - EDGE_KEEP, EDGE_KEEP))
	_panel.position = p
	_panel.size = box


func _unhandled_input(e: InputEvent) -> void :
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		close()
		dismissed.emit()
		get_viewport().set_input_as_handled()
