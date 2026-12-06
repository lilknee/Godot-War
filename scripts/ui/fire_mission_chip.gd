class_name FireMissionChip
extends Control














signal pressed


signal ceased

const H: = 34.0

const CEASE_W: = 108.0

var state: = {}
var age: = 99.0
var hover: = false
var hover_cease: = false


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	custom_minimum_size = Vector2(Dossier.CARD_W, H)
	visible = false



func show_state(s: Dictionary) -> void :
	if s.is_empty():
		visible = false
		state = {}
		return
	if not visible:
		visible = true
		age = 0.0
		modulate.a = 0.0
	if s != state:
		state = s
		queue_redraw()


func step(delta: float) -> void :
	if not visible or age >= Dossier.ARRIVE:
		return
	age += delta
	modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	queue_redraw()



func on_cease(x: float) -> bool:
	return bool(state.get("cease", false)) and x >= size.x - CEASE_W


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var hc: = on_cease((e as InputEventMouseMotion).position.x)
		if not hover or hc != hover_cease:
			hover = true
			hover_cease = hc
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if on_cease((e as InputEventMouseButton).position.x):
				ceased.emit()
			else:
				pressed.emit()
		accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover:
		hover = false
		hover_cease = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()


func _draw() -> void :
	var lift: = roundf((1.0 - (1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0))) * Dossier.RISE)
	draw_set_transform(Vector2(0.0, lift))
	paint(self, Rect2(Vector2.ZERO, size), state, hover and not hover_cease, hover_cease)






static var note_fits: bool = not UserArgs.args.has("--oldfirenote")



static func smoke_glyph(c: CanvasItem, cen: Vector2, ink: Color) -> void :
	c.draw_arc(cen + Vector2(-3.4, 1.4), 3.3, PI * 0.62, PI * 1.62, 12, ink, 1.3, true)
	c.draw_arc(cen + Vector2(0.3, -1.4), 4.1, PI * 1.02, PI * 1.98, 14, ink, 1.3, true)
	c.draw_arc(cen + Vector2(4.0, 1.6), 3.1, PI * 1.38, PI * 2.38, 12, ink, 1.3, true)
	c.draw_line(cen + Vector2(-7.4, 4.7), cen + Vector2(7.6, 4.7), ink, 1.3, true)




static func air_glyph(c: CanvasItem, cen: Vector2, ink: Color) -> void :
	var b: = cen + Vector2(0.0, -4.2)
	for k in 6:
		var d: = Vector2.RIGHT.rotated(float(k) * TAU / 6.0 + 0.26)
		c.draw_line(b + d * 1.2, b + d * 3.0, ink, 1.2, true)
	c.draw_circle(b, 1.1, ink)
	for x: float in [-6.0, -2.4, 2.4, 6.0]:
		c.draw_line(b + Vector2(x * 0.28, 2.6), cen + Vector2(x, 3.6), Color(ink, ink.a * 0.75), 1.0, true)
	c.draw_line(cen + Vector2(-7.6, 4.8), cen + Vector2(7.6, 4.8), ink, 1.3, true)


static func paint(c: CanvasItem, r: Rect2, s: Dictionary, hot: bool, hot_cease: = false) -> void :
	Dossier.type()
	var on: = bool(s.get("on", false))
	var ok: = bool(s.get("ok", true))
	Dossier.glass(c, r, Dossier.GOLD if on else Color(1.0, 1.0, 1.0, 0.0))
	var ink: Color = Dossier.GOLD_HI if on else (Dossier.INK if hot and ok else (Dossier.DIM if ok else Dossier.FAINT))
	var base: = r.position.y + r.size.y * 0.5 + 4.0
	var x: = r.position.x + 16.0

	var cen: = Vector2(x + 6.0, base - 4.0)
	if String(s.get("glyph", "")) == "smoke":

		smoke_glyph(c, cen, ink)
	elif String(s.get("glyph", "")) == "air":

		air_glyph(c, cen, ink)
	else:
		c.draw_arc(cen, 6.0, 0.0, TAU, 24, ink, 1.3, true)
		for k in 4:
			var d: = Vector2.RIGHT.rotated(float(k) * PI * 0.5)
			c.draw_line(cen + d * 4.0, cen + d * 8.5, ink, 1.2, true)
		c.draw_circle(cen, 1.3, ink)
	var w: = Dossier.words(c, Dossier.caps_font, Vector2(x + 20.0, base), String(s.get("word", "FIRE MISSION")), 
		10, ink)
	if hot and not on and ok:
		c.draw_line(Vector2(x + 20.0, base + 3.5), Vector2(x + 20.0 + w, base + 3.5), Color(ink, 0.6), 1.0)
	var note: = String(s.get("note", ""))
	var cease: = bool(s.get("cease", false))
	var note_x: = r.end.x - 16.0
	if cease:

		var x0: = r.end.x - CEASE_W
		note_x = x0 - 10.0
		c.draw_line(Vector2(x0, r.position.y + 8.0), Vector2(x0, r.end.y - 8.0), Color(Dossier.FAINT, 0.7), 1.0)
		var ci: Color = Dossier.WARN if hot_cease else Dossier.DIM
		var cw: = Dossier.width(Dossier.caps_font, "CEASE FIRE", 9)
		var mx: = r.end.x - 16.0 - cw - 13.0
		c.draw_rect(Rect2(Vector2(mx, base - 8.5), Vector2(8.0, 8.0)), ci, false, 1.3)
		c.draw_rect(Rect2(Vector2(mx + 2.5, base - 6.0), Vector2(3.0, 3.0)), ci)
		Dossier.words(c, Dossier.caps_font, Vector2(r.end.x - 16.0, base), "CEASE FIRE", 9, ci, true)
		if hot_cease:
			c.draw_line(Vector2(r.end.x - 16.0 - cw, base + 3.5), Vector2(r.end.x - 16.0, base + 3.5), Color(ci, 0.6), 1.0)



	if note != "" and note_fits:
		var room: = note_x - (x + 20.0 + w + 12.0)
		if Dossier.width(Dossier.caps_font, note, 9) > room and note.contains(" · "):
			note = note.get_slice(" · ", note.get_slice_count(" · ") - 1)
		if Dossier.width(Dossier.caps_font, note, 9) > room:
			note = ""
	if note != "":
		var nc: Color = Dossier.GOLD if on else (Dossier.WARN if not ok else Dossier.MUTE)
		Dossier.words(c, Dossier.caps_font, Vector2(note_x, base), note, 9, nc, true)
