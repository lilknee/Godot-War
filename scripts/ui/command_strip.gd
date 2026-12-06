class_name CommandStrip
extends Control






signal given(id: int, right: bool)



const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")
const HUD_ROWS: = preload("res://scripts/ui/hud_rows.gd")

const TOP: = 9.0
const FOOT: = 9.0

var st: = {}
var age: = 99.0
var hover: = -1
var _parts: Array = []


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	custom_minimum_size = Vector2(Dossier.CARD_W, TOP + CommandRows.height(st) + FOOT)
	visible = false


func show_state(s: Dictionary) -> void :

	if HUD_LOOK.on and not HUD_ROWS.has_card(s):
		s = {}
	if s.is_empty():
		if visible:
			visible = false
			st = {}
			hover = -1
		return
	if not visible:
		visible = true
		age = 0.0
		modulate.a = 0.0
	if s != st:
		st = s
		_parts = CommandRows.parts(TOP, Dossier.CARD_W, st)

		var h: = TOP + CommandRows.height(st) + FOOT
		if HUD_LOOK.on:
			_parts = HUD_ROWS.card_parts(HUD_LOOK.PAD, HUD_LOOK.PAD, Dossier.CARD_W - HUD_LOOK.PAD * 2.0, st)
			h = HUD_LOOK.PAD * 2.0 + HUD_ROWS.card_height(st)
		if not is_equal_approx(custom_minimum_size.y, h):
			custom_minimum_size = Vector2(Dossier.CARD_W, h)
			update_minimum_size()
		queue_redraw()


func step(delta: float) -> void :
	if not visible or age >= Dossier.ARRIVE:
		return
	age += delta
	modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	queue_redraw()


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var h: = CommandRows.at(_parts, (e as InputEventMouseMotion).position)
		if HUD_LOOK.on:
			h = HUD_ROWS.at(_parts, (e as InputEventMouseMotion).position, st)
		if h != hover:
			hover = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h >= 0 and CommandRows.can(h, st)\
			else Control.CURSOR_ARROW
			queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var b: = e as InputEventMouseButton
		var id: = CommandRows.at(_parts, b.position)
		if HUD_LOOK.on:
			id = HUD_ROWS.at(_parts, b.position, st)
		if id >= 0 and CommandRows.can(id, st):
			if b.button_index == MOUSE_BUTTON_LEFT:
				given.emit(id, false)
			elif b.button_index == MOUSE_BUTTON_RIGHT:
				given.emit(id, true)
		accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
		hover = -1
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()


func _draw() -> void :
	if st.is_empty():
		return
	Dossier.type()
	var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	draw_set_transform(Vector2(0.0, roundf((1.0 - e) * Dossier.RISE)))
	if HUD_LOOK.on:
		HUD_LOOK.pane(self, Rect2(Vector2.ZERO, size))
		HUD_ROWS.draw(self, _parts, st, hover)
		return
	Dossier.glass(self, Rect2(Vector2.ZERO, size))
	CommandRows.draw(self, _parts, st, hover)
