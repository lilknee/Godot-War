class_name FootBar
extends Control



















signal given(id: int, right: bool)
signal play(id: int)

const LOOK: = preload("res://scripts/ui/hud_look.gd")
const ROWS: = preload("res://scripts/ui/hud_rows.gd")
const SYMS: = preload("res://scripts/ui/assault_symbols.gd")
const PLAY: = preload("res://scripts/ai/assault_play.gd")
const PLAY_ROW: = preload("res://scripts/ui/assault_row.gd")

const BW: = 590.0
const PLAY_H: = 30.0
const LABEL_W: = 72.0
const TILE_GAP: = 4.0

const CLEAR: = 8.0

var st: = {}
var pv: = {}

var hover: = -1
var age: = 99.0
var _throws: Array = []
var _plays: Array[Rect2] = []
var _glow: = 0.0
var _auto_shown: = -1

var _off: = Vector2.ZERO
var _h: = 0.0


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	visible = false



func show_state(rows: Dictionary, plays: Dictionary) -> void :
	var has_throws: = not rows.is_empty() and not rows.has("only")
	if not has_throws and plays.is_empty():
		if visible:
			visible = false
			st = {}
			pv = {}
			hover = -1
		return
	if not visible:
		visible = true
		age = 0.0
		modulate.a = 0.0
	if rows == st and plays == pv:
		return

	var chose: = int(plays.get("shown", -1)) if int(plays.get("pick", 0)) == PLAY.Play.AUTO and not plays.is_empty() else -1
	if chose != _auto_shown:
		_auto_shown = chose
		_glow = PLAY_ROW.GLOW_S if chose >= 0 else 0.0
	var relay: = has_throws != ( not _throws.is_empty()) or plays.is_empty() != pv.is_empty()\
	or rows.has("hull") != st.has("hull")
	st = rows
	pv = plays
	if relay or (_throws.is_empty() and _plays.is_empty()):
		_lay_out(has_throws)
	queue_redraw()


func _lay_out(has_throws: bool) -> void :
	var pad: float = LOOK.PAD
	var y: = pad
	_throws = []
	if has_throws:
		_throws = ROWS.foot_parts(pad, y, BW - pad * 2.0, st)
		y += ROWS.THROW_H
	_plays.clear()
	if not pv.is_empty():
		if has_throws:
			y += 8.0
		var n: int = PLAY.PICKS
		var x0: = pad + LABEL_W
		var tw: = (BW - pad - x0 - TILE_GAP * float(n - 1)) / float(n)
		for i in n:
			var x: = x0 + float(i) * (tw + TILE_GAP)
			_plays.append(Rect2(roundf(x), y, roundf(x + tw) - roundf(x), PLAY_H))
		y += PLAY_H
	_h = y + pad
	custom_minimum_size = Vector2(BW, _h)
	_place()






func keep_off(taken: Array[Rect2]) -> void :
	if not visible or not is_inside_tree() or _h <= 0.0:
		return
	var view: = get_viewport_rect()
	var home: = Rect2(roundf((view.size.x - BW) * 0.5), view.size.y - LOOK.EDGE - _h, BW, _h)
	var off: = Vector2.ZERO
	if _meets(home, taken):

		var best: = INF
		for t in taken:
			if t.end.y <= home.position.y - CLEAR or t.position.y >= home.end.y + CLEAR:
				continue
			for x: float in [ceilf(t.end.x + CLEAR), floorf(t.position.x - CLEAR - BW)]:
				if x < LOOK.EDGE or x + BW > view.size.x - LOOK.EDGE or absf(x - home.position.x) >= absf(best):
					continue
				if not _meets(Rect2(x, home.position.y, BW, _h), taken):
					best = x - home.position.x
		if best != INF:
			off = Vector2(best, 0.0)
		else:
			var up: = ScreenFit.room_for(home, taken, PackedFloat32Array([0.0]), maxf(home.position.y - 320.0, LOOK.EDGE), 
				CLEAR)
			if up != Vector2.INF:
				off = up
	if not off.is_equal_approx(_off):
		_off = off
		_place()


static func _meets(r: Rect2, taken: Array[Rect2]) -> bool:
	var wide: = r.grow(CLEAR - 0.5)
	for t in taken:
		if t.intersects(wide):
			return true
	return false


func _place() -> void :
	offset_left = roundf( - BW * 0.5 + _off.x)
	offset_right = offset_left + BW
	offset_bottom = - LOOK.EDGE + _off.y
	offset_top = offset_bottom - _h


func step(delta: float) -> void :
	if not visible:
		return
	if _glow > 0.0:
		_glow = maxf(_glow - delta, 0.0)
		queue_redraw()
	if age >= Dossier.ARRIVE:
		return
	age += delta
	modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	queue_redraw()


func _part_at(p: Vector2) -> int:
	for i in _plays.size():
		if _plays[i].grow(TILE_GAP * 0.5).has_point(p):
			return 2000 + i
	return ROWS.at(_throws, p, st)


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var i: = _part_at((e as InputEventMouseMotion).position)
		if i != hover:
			hover = i
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i >= 0 else Control.CURSOR_ARROW
			queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var b: = e as InputEventMouseButton
		var i: = _part_at(b.position)
		if b.button_index == MOUSE_BUTTON_LEFT:
			if i >= 2000:
				play.emit(i - 2000)
			elif i >= 0 and ROWS.can(i, st):
				given.emit(i, false)
		elif b.button_index == MOUSE_BUTTON_RIGHT and i >= 0 and i < 2000 and ROWS.can(i, st):
			given.emit(i, true)
		accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
		hover = -1
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()


func _draw() -> void :
	if _throws.is_empty() and _plays.is_empty():
		return
	Dossier.type()
	var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	draw_set_transform(Vector2(0.0, roundf((1.0 - e) * Dossier.RISE)))
	LOOK.pane(self, Rect2(Vector2.ZERO, size))
	ROWS.draw(self, _throws, st, hover if hover < 2000 else -1)
	if _plays.is_empty():
		return
	var pick: = int(pv.get("pick", 0))
	var shown: = int(pv.get("shown", -1))
	var r0: Rect2 = _plays[0]
	Dossier.words(self, Dossier.caps_font, Vector2(LOOK.PAD + 3.0, r0.position.y + r0.size.y * 0.5 + 3.5), "ASSAULT", 9, 
		LOOK.QUIET_INK)
	for i in _plays.size():
		var r: Rect2 = _plays[i]
		var on: = i == pick
		var lit: = i == shown
		var hot: = hover == 2000 + i
		LOOK.tile(self, r, LOOK.ON if (on or lit) else (LOOK.HOT if hot else LOOK.QUIET))

		if lit and pick == PLAY.Play.AUTO:
			PLAY_ROW._glow(self, r.grow(-1.0), _glow / PLAY_ROW.GLOW_S)
		var ours: Color = LOOK.GOLD if (on or lit) else (Color.WHITE if hot else Dossier.INK)
		SYMS.draw(self, i, r.position + (r.size - SYMS.SIZE) * 0.5, 1.0, ours, Color(ours, 0.62))

	var named: = hover - 2000 if hover >= 2000 else shown
	if named < 0 or named >= _plays.size():
		return
	var said: = String(PLAY.NAME[named])
	var ph: = String(pv.get("phase", "")) if hover < 2000 else ""
	if hover < 2000 and pick == PLAY.Play.AUTO:
		said = "AUTO  ·  " + said
	var w: = Dossier.width(Dossier.caps_font, said, 9) + 22.0
	if ph != "":
		w += Dossier.width(Dossier.caps_font, ph, 8) + 10.0
	var cx: = clampf(_plays[named].get_center().x, w * 0.5, size.x - w * 0.5)
	var cr: = Rect2(roundf(cx - w * 0.5), -32.0, w, 24.0)
	LOOK.pane(self, cr, 1.35)
	var x: = cr.position.x + 11.0
	x += Dossier.words(self, Dossier.caps_font, Vector2(x, cr.position.y + 15.5), said, 9, 
		LOOK.GOLD if hover < 2000 else Dossier.INK) + 10.0
	if ph != "":
		Dossier.words(self, Dossier.caps_font, Vector2(x, cr.position.y + 15.5), ph, 8, LOOK.QUIET_INK)
