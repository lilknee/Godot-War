class_name ClipRecHud
extends CanvasLayer




















const LAYER: = 70

const TOP: = 86.0
const SIZE: = 11


const SIDE: = 40.0



const CUE_IN: = 0.1
const CUE_HOLD: = 0.55
const CUE_OUT: = 0.16
const CUE_RISE: = 8.0
const CUE_TEXT: = "RECORDING   ·   R TO STOP"
static var COL_PLATE: = Color(0.016, 0.02, 0.025, 0.62)
static var COL_TEXT: = Color(0.955, 0.958, 0.955)
const W: = 540.0

const MID_W: = 840.0
const HELP: = "R records a clip and sends it to Defilade Clips by itself. It uses Steam's recorder, which is off for this game. Switch it on once: the button opens Steam's Game Recording page."




const CHOICES: Array[String] = ["Recording Off", "Record in Background", "Record Manually"]
const CHOICE: = 1




const STEAM_PAGE: = "steam://open/settings/gamerecording"





const NEXT: = "Steam starts recording at once. Come back to your match and press R: R records, and R again stops and sends the clip."
const AFTER: = "SWITCHED IT ON?  ·  PRESS R TO RECORD"


static var open_override: = Callable()

var _plate: PanelContainer
var _row: HBoxContainer
var _dot_box: CenterContainer
var _dot: Panel
var _font: Font
var _label: Label

var _cue_ms: = 0
var _cue_gone: = 3

var _rec_ms: = 0
var _rec_s: = -1
var _top: = TOP
var _hide_at_ms: = 0
var _card: Control = null
var _buttons: Array[Button] = []
var _focus: = 0


func _ready() -> void :
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS


	_plate = PanelContainer.new()
	_plate.name = "Plate"
	var glass: = StyleBoxFlat.new()
	glass.bg_color = COL_PLATE
	glass.corner_radius_top_right = 7
	glass.corner_detail = 1
	glass.shadow_color = Color(0.0, 0.0, 0.0, 0.16)
	glass.shadow_size = 8
	glass.shadow_offset = Vector2(0.0, 2.0)
	glass.content_margin_left = 12.0
	glass.content_margin_right = 12.0
	glass.content_margin_top = 6.0
	glass.content_margin_bottom = 6.0
	_plate.add_theme_stylebox_override("panel", glass)

	if MenuStyle.pane_cards and HudLook.u2_rest:
		var bare: = StyleBoxEmpty.new()
		bare.content_margin_left = 12.0
		bare.content_margin_right = 12.0
		bare.content_margin_top = 6.0
		bare.content_margin_bottom = 6.0
		_plate.add_theme_stylebox_override("panel", bare)
		_plate.draw.connect( func() -> void : HudLook.pane(_plate, Rect2(Vector2.ZERO, _plate.size), 1.0, true))
		_plate.resized.connect(_plate.queue_redraw)
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.visible = false
	add_child(_plate)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 9)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.add_child(_row)
	_dot_box = CenterContainer.new()
	_dot_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot = Panel.new()
	_dot.custom_minimum_size = Vector2(8, 8)
	var round: = StyleBoxFlat.new()
	round.bg_color = Color(0.93, 0.27, 0.22)
	round.set_corner_radius_all(4)
	_dot.add_theme_stylebox_override("panel", round)
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot_box.add_child(_dot)
	_row.add_child(_dot_box)
	_label = Label.new()
	_font = MenuStyle.font(650, SIZE, 2.0)
	_label.add_theme_font_override("font", _font)
	_label.add_theme_font_size_override("font_size", SIZE)
	_label.add_theme_color_override("font_color", COL_TEXT)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_label)
	set_process(false)




func cue() -> void :
	_cue_ms = Time.get_ticks_msec()
	_cue_gone = 0
	_rec_ms = 0
	_hide_at_ms = 0
	_dot_box.visible = true
	_label.text = CUE_TEXT
	_plate.modulate.a = 0.0
	_plate.visible = true
	_place()
	set_process(true)




func rec(started_ms: int) -> void :
	_cue_ms = 0
	_cue_gone = 3
	_rec_ms = maxi(1, started_ms)
	_rec_s = -1
	_hide_at_ms = 0
	_dot_box.visible = true
	_plate.modulate.a = 1.0
	_plate.visible = true
	set_process(true)
	_tick()


func _tick() -> void :
	var s: int = (Time.get_ticks_msec() - _rec_ms) / 1000
	if s == _rec_s:
		return
	_rec_s = s
	_label.text = "REC  %d:%02d   ·   R TO STOP" % [s / 60, s % 60]
	_place()



func cue_done() -> bool:
	return _cue_ms == 0 and _cue_gone >= 3



static func cue_seconds() -> float:
	return CUE_IN + CUE_HOLD + CUE_OUT



func hush() -> void :
	_cue_ms = 0
	_cue_gone = 3
	_rec_ms = 0
	_hide_at_ms = 0
	_plate.visible = false
	_plate.modulate.a = 1.0
	set_process(false)



func say(text: String, hold: = 0.0) -> void :
	_cue_ms = 0
	_cue_gone = 3
	_rec_ms = 0
	_dot_box.visible = false
	_label.text = _fit(text)
	_plate.modulate.a = 1.0
	_plate.visible = true
	_hide_at_ms = (Time.get_ticks_msec() + int(hold * 1000.0)) if hold > 0.0 else 0
	set_process(hold > 0.0)
	_place()



func shown() -> bool:
	return _plate.visible


func _process(_delta: float) -> void :
	if _rec_ms > 0:
		_tick()
	elif _cue_ms > 0:
		var t: = float(Time.get_ticks_msec() - _cue_ms) / 1000.0
		if t < CUE_IN:
			_plate.modulate.a = t / CUE_IN
			_plate.position.y = _top
		elif t < CUE_IN + CUE_HOLD:
			_plate.modulate.a = 1.0
			_plate.position.y = _top
		elif t < CUE_IN + CUE_HOLD + CUE_OUT:
			var k: = (t - CUE_IN - CUE_HOLD) / CUE_OUT
			_plate.modulate.a = 1.0 - k
			_plate.position.y = _top - CUE_RISE * k
		else:

			_plate.visible = false
			_plate.modulate.a = 1.0
			_cue_ms = 0
			_cue_gone = 0
	elif _cue_gone < 3:
		_cue_gone += 1
		if _cue_gone >= 3 and _hide_at_ms == 0:
			set_process(false)
	elif _hide_at_ms > 0 and Time.get_ticks_msec() >= _hide_at_ms:
		_hide_at_ms = 0
		_plate.visible = false
		set_process(false)



func _fit(text: String) -> String:
	var room: = get_viewport().get_visible_rect().size.x - 2.0 * SIDE - 24.0


	room = minf(room, MID_W - 24.0)
	return Dossier.fit(_font, text, SIZE, maxf(160.0, room))


func _place() -> void :
	_plate.reset_size()
	var view: = get_viewport().get_visible_rect().size
	var top: = TOP
	if ConquestHud.shown:


		top = maxf(TOP, ConquestHud.TOP + ConquestHud.PLATE.y + TownBanner.TOP + TownBanner.H + 10.0)



	var px: = roundf((view.x - _plate.size.x) * 0.5)
	if is_inside_tree():
		var off: = ScreenFit.room_for(Rect2(px, top, _plate.size.x, _plate.size.y), 
			ScreenFit.standing(get_tree().root, Rect2(Vector2.ZERO, view), self), PackedFloat32Array([0.0]), 0.0, 8.0, 
			true, view.y * 0.5)
		if off != Vector2.INF:
			top += off.y
	_top = top
	_plate.position = Vector2(px, top)




func help_up() -> bool:
	return _card != null and is_instance_valid(_card)



func help() -> void :
	if help_up():
		return
	_buttons.clear()
	_card = Control.new()
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_card)
	_card.add_child(MenuStyle.vignette(0.5))
	var centre: = CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(centre)
	var panel: = PanelContainer.new()
	panel.name = "Panel"
	MenuStyle.pane_panel(panel, 30.0, Color(MenuStyle.ACCENT, 0.32))
	centre.add_child(panel)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.custom_minimum_size = Vector2(W, 0)
	panel.add_child(col)
	var head: = MenuStyle.heading("Recording with R", MenuStyle.INK)
	head.add_theme_font_override("font", MenuStyle.font(650, 14, 3.0))
	col.add_child(_inset(head))
	col.add_child(MenuStyle.gap(8))
	col.add_child(MenuStyle.rule(0.0, Color(1, 1, 1, 0.1)))
	col.add_child(MenuStyle.gap(10))
	col.add_child(_inset(MenuStyle.note(HELP, MenuStyle.DIM, W - 28.0)))
	col.add_child(MenuStyle.gap(10))
	col.add_child(_inset(_choices()))
	col.add_child(MenuStyle.gap(10))
	col.add_child(_inset(MenuStyle.note(NEXT, MenuStyle.INK, W - 28.0)))
	col.add_child(MenuStyle.gap(12))
	if SteamLink.i != null and is_instance_valid(SteamLink.i) and SteamLink.i.on:
		_item(col, "OPEN STEAM'S GAME RECORDING", _open_settings)
	_item(col, "CLOSE", _close_help)
	_grab.call_deferred(0)


func _open_settings() -> void :


	if open_override.is_valid():
		open_override.call(STEAM_PAGE)
	elif OS.shell_open(STEAM_PAGE) != OK:
		if SteamLink.i != null and is_instance_valid(SteamLink.i):
			SteamLink.i.open_overlay("settings")
	_close_help()

	say(AFTER, 60.0)



func _choices() -> Control:
	var box: = VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	for k in CHOICES.size():
		var on: = k == CHOICE
		var row: = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var mark: = Control.new()
		mark.custom_minimum_size = Vector2(12, 17)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var d: = ColorRect.new()
		d.size = Vector2(7, 7)
		d.position = Vector2(2.5, 5.5)
		d.pivot_offset = Vector2(3.5, 3.5)
		d.rotation = PI / 4.0
		d.color = MenuStyle.ACCENT if on else Color(MenuStyle.MUTE, 0.5)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.add_child(d)
		row.add_child(mark)
		row.add_child(MenuStyle.note(CHOICES[k], MenuStyle.INK if on else MenuStyle.MUTE))
		if on:
			var tag: = MenuStyle.hint("THIS ONE")
			tag.add_theme_color_override("font_color", MenuStyle.ACCENT)
			row.add_child(tag)
		box.add_child(row)
	return box


func _close_help() -> void :
	if help_up():
		_card.queue_free()
	_card = null
	_buttons.clear()


func _inset(c: Control) -> Control:
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m


func _item(col: Control, text: String, cb: Callable) -> Button:
	var b: = MenuStyle.item(text, W, true)
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void : b.grab_focus())
	col.add_child(b)
	_buttons.append(b)
	return b


func _grab(k: int) -> void :
	if _buttons.is_empty():
		return
	_focus = wrapi(k, 0, _buttons.size())
	_buttons[_focus].grab_focus()


func _input(e: InputEvent) -> void :
	if not help_up() or not (e is InputEventKey):
		return
	var k: = e as InputEventKey

	get_viewport().set_input_as_handled()
	if not k.pressed or k.echo:
		return
	if k.keycode == KEY_ESCAPE:
		_close_help()
	elif k.keycode == KEY_UP or k.keycode == KEY_W:
		_grab(_focus - 1)
	elif k.keycode == KEY_DOWN or k.keycode == KEY_S or k.keycode == KEY_TAB:
		_grab(_focus + 1)
	elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
		if _focus >= 0 and _focus < _buttons.size():
			_buttons[_focus].pressed.emit()
