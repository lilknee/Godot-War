class_name CommandWheel
extends Control


















static var on: bool = not UserArgs.args.has("--oldordermenu")

const R_HUB: = 70.0
const R_IN0: = 74.0
const R_IN1: = 124.0
const R_OUT0: = 128.0
const R_OUT1: = 198.0
const PAD: = 18.0

const INNER_ARC: = 43.0
const OPEN_S: = 0.15

const FLICK_S: = 0.2
const SEGS: = 14

var menu = null
var men: = 0
var _wedges: Array = []
var hover: = -1
var _t: = 1.0
var _opened_ms: = 0
var key_held: = false


func _init() -> void :
	name = "CommandWheel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var d: = (R_OUT1 + PAD) * 2.0
	ScreenFit.resize(self, Vector2(d, d))
	pivot_offset = size * 0.5


func _ready() -> void :

	set_process(false)
	set_process_input(false)



func open(at: Vector2, inner: Array, outer: Array, lit: Dictionary, off: Dictionary, n: int, by_key: = false) -> void :
	Dossier.type()
	men = n
	_wedges.clear()

	var posts: Array = inner.filter( func(i): return i >= StanceMenu.POST_AUTO and i <= StanceMenu.POST_PRONE)
	var fires: Array = inner.filter( func(i): return i >= StanceMenu.FIRE_FREE and i <= StanceMenu.FIRE_HOLD)
	_arc_row(posts, -90.0, INNER_ARC, 0, lit, off)
	_arc_row(fires, 90.0, INNER_ARC, 0, lit, off)
	var arc: = 360.0 / float(maxi(outer.size(), 1))
	_arc_row(outer, -90.0, arc, 1, lit, off)
	hover = -1
	key_held = by_key
	_opened_ms = Time.get_ticks_msec()
	var screen: = get_viewport_rect().size
	var half: = size * 0.5
	var c: = Vector2(clampf(at.x, half.x, maxf(screen.x - half.x, half.x)), clampf(at.y, half.y, maxf(screen.y - half.y, half.y)))
	position = c - half
	_t = 0.0
	_step(0.0)
	visible = true
	set_process(true)
	set_process_input(true)
	queue_redraw()


func close() -> void :
	visible = false
	key_held = false
	set_process(false)
	set_process_input(false)


func _arc_row(ids: Array, mid_deg: float, arc: float, ring: int, lit: Dictionary, off: Dictionary) -> void :
	var total: = arc * float(ids.size())
	for i in ids.size():
		var a0: = mid_deg - total * 0.5 + arc * float(i)
		_wedges.append({"id": ids[i], "a0": deg_to_rad(a0), "a1": deg_to_rad(a0 + arc), "ring": ring, 
			"lit": lit.has(ids[i]), "off": off.has(ids[i])})


func _process(delta: float) -> void :
	if _t < 1.0:
		_step(delta)


func _step(delta: float) -> void :
	_t = minf(_t + delta / OPEN_S, 1.0)
	var e: = 1.0 - (1.0 - _t) * (1.0 - _t)
	modulate.a = e
	scale = Vector2.ONE * lerpf(0.94, 1.0, e)


func _input(e: InputEvent) -> void :

	if key_held and e is InputEventKey and e.keycode == KEY_TAB and not e.pressed:
		key_held = false
		if Time.get_ticks_msec() - _opened_ms > int(FLICK_S * 1000.0):
			_pick_hover()
			get_viewport().set_input_as_handled()
		return
	if key_held and e is InputEventMouseMotion:
		_hover_at(get_local_mouse_position(), true)


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		_hover_at((e as InputEventMouseMotion).position, false)
	elif e is InputEventMouseButton:
		var b: = e as InputEventMouseButton
		if b.pressed and b.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_hover_at(b.position, false)
			accept_event()
			if hover >= 0:
				_pick_hover()
			else:
				_dismiss()
		elif not b.pressed and b.button_index == MOUSE_BUTTON_RIGHT\
		and Time.get_ticks_msec() - _opened_ms > int(FLICK_S * 1000.0) and hover >= 0:
			accept_event()
			_pick_hover()


func _dismiss() -> void :
	if menu != null:
		menu.close()
		menu.dismissed.emit()


func _pick_hover() -> void :
	if hover < 0 or hover >= _wedges.size():
		_dismiss()
		return
	var w: Dictionary = _wedges[hover]
	if bool(w.off):
		return
	if menu != null:
		menu._pick(int(w.id))


func _hover_at(p: Vector2, flick: bool) -> void :
	var was: = hover
	hover = _wedge_at(p, flick)
	if hover != was:
		queue_redraw()



func word_at(p: Vector2) -> String:
	var i: = _wedge_at(p, true)
	if i < 0 or i >= _wedges.size():
		return ""
	var id: int = int(_wedges[i].id)
	return StanceMenu.ORDER_WORDS[id] if id >= 0 and id < StanceMenu.ORDER_WORDS.size() else str(id)


func _wedge_at(p: Vector2, flick: bool) -> int:
	var v: = p - size * 0.5
	var r: = v.length()
	if r < R_HUB:
		return -1
	if r > R_OUT1 + 2.0 and not flick:
		return -1
	var ring: = 0 if r < R_OUT0 - 2.0 else 1
	var a: = v.angle()
	for i in _wedges.size():
		var w: Dictionary = _wedges[i]
		if int(w.ring) != ring:
			continue
		if _in_arc(a, float(w.a0), float(w.a1)):
			return i
	return -1


static func _in_arc(a: float, a0: float, a1: float) -> bool:
	var d: = wrapf(a - a0, 0.0, TAU)
	return d <= wrapf(a1 - a0, 0.0001, TAU)


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1 and not key_held:
		hover = -1
		queue_redraw()


func _sector(c: Vector2, r0: float, r1: float, a0: float, a1: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for k in SEGS + 1:
		var a: = lerpf(a0, a1, float(k) / float(SEGS))
		out.append(c + Vector2(cos(a), sin(a)) * r1)
	for k in range(SEGS, -1, -1):
		var a: = lerpf(a0, a1, float(k) / float(SEGS))
		out.append(c + Vector2(cos(a), sin(a)) * r0)
	return out


func _draw() -> void :
	var c: = size * 0.5

	draw_circle(c + Vector2(0.0, 3.0), R_OUT1 + 8.0, Color(Dossier.SHADOW, 0.16), true, -1.0, true)
	_annulus(c, R_OUT0, R_OUT1, Color(Dossier.GLASS, 0.8))
	_annulus(c, R_IN0, R_IN1, Color(Dossier.GLASS, 0.86))
	draw_circle(c, R_HUB, Color(Dossier.GLASS, 0.9), true, -1.0, true)

	_annulus_arc(c, R_OUT0, R_OUT1, deg_to_rad(-150.0), deg_to_rad(-30.0), Dossier.GLASS_SHEEN)
	_rim(c, R_OUT1, Color(Dossier.GOLD, 0.62))
	draw_arc(c, R_OUT1, 0.0, TAU, 96, Color(1.0, 1.0, 1.0, 0.05), 1.0, true)
	draw_arc(c, R_OUT0 - 2.0, 0.0, TAU, 80, Color(1.0, 1.0, 1.0, 0.05), 1.0, true)
	draw_arc(c, R_HUB + 2.0, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.06), 1.0, true)

	for deg: float in [45.0, 135.0, 225.0, 315.0]:
		var d: = Vector2.from_angle(deg_to_rad(deg))
		draw_line(c + d * (R_OUT1 + 5.0), c + d * (R_OUT1 + 11.0), Color(Dossier.GOLD, 0.34), 1.0, true)
	for i in _wedges.size():
		_draw_wedge(c, i)
	_draw_hub(c)


func _annulus(c: Vector2, r0: float, r1: float, col: Color) -> void :
	draw_arc(c, (r0 + r1) * 0.5, 0.0, TAU, 96, col, r1 - r0, true)


func _annulus_arc(c: Vector2, r0: float, r1: float, a0: float, a1: float, col: Color) -> void :
	draw_arc(c, (r0 + r1) * 0.5, a0, a1, 48, col, r1 - r0, true)



func _rim(c: Vector2, r: float, col: Color) -> void :
	var n: = 24
	for k in n:
		var t0: = float(k) / float(n)
		var t1: = float(k + 1) / float(n)
		var a0: = deg_to_rad(lerpf(-170.0, -10.0, t0))
		var a1: = deg_to_rad(lerpf(-170.0, -10.0, t1))
		var fade: = sin(lerpf(t0, t1, 0.5) * PI)
		draw_arc(c, r, a0, a1, 4, Color(col, col.a * fade), 1.0, true)


func _draw_wedge(c: Vector2, i: int) -> void :
	var w: Dictionary = _wedges[i]
	var outer: = int(w.ring) == 1
	var r0: float = R_OUT0 if outer else R_IN0
	var r1: float = R_OUT1 if outer else R_IN1
	var a0: float = w.a0
	var a1: float = w.a1
	var gap: = deg_to_rad(0.6)
	var hot: = i == hover
	var lit: bool = w.lit
	var off: bool = w.off
	if hot and not off:
		draw_colored_polygon(_sector(c, r0, r1 - 0.5, a0 + gap, a1 - gap), MenuStyle.FILL_HOVER if not lit else MenuStyle.FILL_FOCUS)
	elif lit:
		draw_colored_polygon(_sector(c, r0, r1 - 0.5, a0 + gap, a1 - gap), Color(1.0, 1.0, 1.0, 0.03))

	var d0: = Vector2.from_angle(a0)
	draw_line(c + d0 * (r0 + 5.0), c + d0 * (r1 - 5.0), Color(1.0, 1.0, 1.0, 0.055), 1.0, true)
	if not outer:
		var d1: = Vector2.from_angle(a1)
		draw_line(c + d1 * (r0 + 5.0), c + d1 * (r1 - 5.0), Color(1.0, 1.0, 1.0, 0.055), 1.0, true)

	if lit or (hot and not off):
		draw_arc(c, r1 - 2.0, a0 + gap * 4.0, a1 - gap * 4.0, 16, Color(Dossier.GOLD, 0.95 if lit else 0.55), 1.5, true)
	var ink: Color = Dossier.GOLD_HI if lit else (Dossier.INK if hot else Dossier.DIM)
	if off:
		ink = Dossier.FAINT
	var mid: = (a0 + a1) * 0.5
	var at: = c + Vector2.from_angle(mid) * ((r0 + r1) * 0.5 - (6.0 if outer else 5.0))
	var id: int = w.id
	var gcol: = Color(ink, 0.95 if not off else 0.55)
	if id == SoldierBrain.Stance.ATTACK_MOVE and not lit and not off:
		gcol = StanceMenu.ATTACK_INK if hot else Color(StanceMenu.ATTACK_INK, 0.82)
	StanceMenu.glyph(self, id, at, 8.0 if outer else 6.2, gcol, 1.35 if outer else 1.15)
	var word: String = StanceMenu.SHORT.get(id, "")
	var px: = 9 if outer else 8
	var ww: = Dossier.width(Dossier.caps_font, word, px)
	Dossier.words(self, Dossier.caps_font, at + Vector2( - ww * 0.5, (8.0 if outer else 6.2) + 11.0), word, px, ink)


func _draw_hub(c: Vector2) -> void :
	var w: Dictionary = _wedges[hover] if hover >= 0 and hover < _wedges.size() else {}
	if w.is_empty():
		var word: = "%d %s" % [men, "MAN" if men == 1 else "MEN"] if men > 0 else "ORDERS"
		var ww: = Dossier.width(Dossier.caps_font, word, 11)
		Dossier.words(self, Dossier.caps_font, c + Vector2( - ww * 0.5, 4.0), word, 11, Dossier.MUTE)
		return
	var id: int = w.id
	var title: String = StanceMenu.ORDER_WORDS[id] if id < StanceMenu.ORDER_WORDS.size() else ""
	var px: = 12 if Dossier.width(Dossier.caps_font, title, 12) < R_HUB * 1.7 else 10
	var tw: = Dossier.width(Dossier.caps_font, title, px)
	Dossier.words(self, Dossier.caps_font, c + Vector2( - tw * 0.5, -8.0), title, px, Dossier.INK if not bool(w.off) else Dossier.MUTE)
	var note: String = StanceMenu.ORDER_NOTES[id] if id < StanceMenu.ORDER_NOTES.size() else ""
	var lines: = _two_lines(note, R_HUB * 1.62)
	for k in lines.size():
		var lw: = Dossier.width(Dossier.body_font, lines[k], 10)
		Dossier.words(self, Dossier.body_font, c + Vector2( - lw * 0.5, 8.0 + float(k) * 13.0), lines[k], 10, Dossier.MUTE)



static func _two_lines(s: String, width: float) -> Array:
	if Dossier.width(Dossier.body_font, s, 10) <= width:
		return [s]
	var parts: = s.split(" ")
	var a: = ""
	var cut: = parts.size()
	for i in parts.size():
		var t: = (a + " " + parts[i]) if a != "" else parts[i]
		if Dossier.width(Dossier.body_font, t, 10) > width and i > 0:
			cut = i
			break
		a = t
	var b: = " ".join(parts.slice(cut))
	return [a, b] if b != "" else [a]
