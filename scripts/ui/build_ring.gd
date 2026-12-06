class_name BuildRing
extends Control

























































enum Cat{DEFENCES, BUILDINGS, INFANTRY, VEHICLES}

const CAT_NAME: = ["DEFENCES", "BUILDINGS", "INFANTRY", "VEHICLES"]










const CAT_BEARING: = [PI * 0.5, PI * 1.5, 0.0, PI]










const CAT_CW: = [true, false, true, false]





const R_IN: = 78.0
const R_OUT: = 182.0















const R_IN_WIDE: = 152.0
const R_OUT_WIDE: = 268.0












const BLOCK_AT: = 0.58



const NARROW: = PI * 0.2



const R_SLOP: = 300.0




const HOVER_GROW: = 7.0









static var COL_BACK: = Color(0.05, 0.06, 0.08, 0.34)
static var COL_WEDGE: = Color(0.11, 0.13, 0.16, 0.62)
static var COL_WEDGE_HOT: = Color(0.2, 0.44, 0.66, 0.8)


static var COL_WEDGE_POOR: = Color(0.09, 0.09, 0.1, 0.58)


static var COL_WEDGE_DIM: = Color(0.08, 0.09, 0.11, 0.42)
static var COL_EDGE_HOT: = Color(0.62, 0.88, 1.0, 0.95)
static var COL_TEXT: = Color(0.9, 0.93, 0.96, 1.0)
static var COL_TEXT_DIM: = Color(0.7, 0.74, 0.78, 0.8)
static var COL_TEXT_POOR: = Color(0.52, 0.5, 0.48, 1.0)
static var COL_COST: = Color(0.92, 0.78, 0.36, 1.0)
static var COL_COST_POOR: = Color(0.68, 0.36, 0.3, 1.0)
static var COL_HUB: = Color(0.05, 0.06, 0.08, 0.66)
static var COL_NOTE: = Color(0.62, 0.66, 0.71, 0.95)


static var COL_CURRENT: = Color(0.98, 0.78, 0.3, 0.85)

const FONT_CAT: = 17
const FONT_NAME: = 14



const FONT_NAME_MIN: = 10
const FONT_COST: = 13
const FONT_HUB: = 15
const FONT_NOTE: = 11



const ROW_NUM: = 11.0
const ROW_ICON: = 24.0
const LINE_H: = 15.0
const ROW_COST: = 16.0





const OPEN_TIME: = 0.16













static var new_look: = not UserArgs.args.has("--oldbuildring") and not UserArgs.args.has("--oldhud")

static var _look_cols: = {
	COL_BACK: HudLook.SMOKE, 
	COL_WEDGE: Color(0.024, 0.027, 0.031, 0.44), 

	COL_WEDGE_HOT: Color(0.933, 0.808, 0.557, 0.32), 
	COL_WEDGE_POOR: Color(0.024, 0.027, 0.031, 0.3), 
	COL_WEDGE_DIM: Color(0.024, 0.027, 0.031, 0.22), 
	COL_EDGE_HOT: Color(HudLook.GOLD, 0.95), 
	COL_TEXT: Dossier.INK, 
	COL_TEXT_DIM: Dossier.DIM, 
	COL_TEXT_POOR: Dossier.MUTE, 
	COL_COST: HudLook.GOLD, 
	COL_COST_POOR: Dossier.WARN, 
	COL_HUB: Color(0.024, 0.027, 0.031, 0.62), 
	COL_NOTE: Dossier.DIM, 
	COL_CURRENT: Color(HudLook.GOLD, 0.85), 
	Color(1.0, 0.78, 0.3): HudLook.GOLD, 
	Color(0.55, 0.62, 0.7): Dossier.MUTE, 
}



static func _k(c: Color) -> Color:
	return _look_cols.get(c, c) if new_look and HudLook.u2_rest else c


static var COL_TRAIN: = Color(1.0, 0.78, 0.3)
static var COL_TRAIN_HELD: = Color(0.55, 0.62, 0.7)


signal chose(tool: int)








signal refresh()


signal dismissed(stop_building: bool)

var open: = false

var _centre: = Vector2.ZERO

var _items: Array = []

var _cats: Array = []

var _cat: = -1

var _slices: Array = []
var _hot: = -1
var _building: = false
var _in: = 0.0

var _r_in: = R_IN
var _r_out: = R_OUT


const HUB: = -1
const OUTSIDE: = -2


func _ready() -> void :






	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(false)















func update_items(items: Array) -> void :
	if not open or items.is_empty():
		return
	_items = items
	var was: = _hot




	_rebuild(false)


	if was >= 0 and was < _slices.size() or was == HUB:
		_hot = was
	queue_redraw()


func show_at(at: Vector2, items: Array, building: bool) -> void :
	if items.is_empty():
		return
	_items = items
	_building = building
	_cats.clear()
	for it: Dictionary in items:
		var c: = int(it.get("cat", Cat.DEFENCES))
		if not _cats.has(c):
			_cats.append(c)
	_cats.sort()

	_cat = int(_cats[0]) if _cats.size() == 1 else -1
	var vp: = get_viewport_rect().size




	var pad: = R_OUT_WIDE + 14.0
	_centre = Vector2(clampf(at.x, pad, maxf(pad, vp.x - pad)), 
		clampf(at.y, pad, maxf(pad, vp.y - pad)))
	_hot = -1
	_in = 0.0
	open = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	_rebuild()


func close() -> void :
	open = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	_items.clear()
	_slices.clear()
	_cats.clear()
	_cat = -1
	_hot = -1














const POLL: = 0.125


func _process(delta: float) -> void :
	if _in < 1.0:
		_in = minf(1.0, _in + delta / OPEN_TIME)
		queue_redraw()
	var moved: = false
	for s: Dictionary in _slices:
		var q: Dictionary = s.get("queue", {})
		if q.is_empty() or not bool(q.get("front", false))\
		or not bool(q.get("running", false)):
			continue
		var r: = float(q.get("rate", 0.0))
		if r <= 0.0:
			continue
		q["progress"] = minf(float(q.get("progress", 0.0)) + r * delta, 1.0)
		moved = true
	if moved:
		queue_redraw()
	_poll -= delta
	if _poll <= 0.0:
		_poll = POLL
		refresh.emit()


var _poll: = 0.0
















func _span_of_cat() -> float:
	if _cats.size() <= 1:
		return TAU
	if _cats.size() == 2:
		return PI
	return PI * 0.5







func _cat_a0(cat: int) -> float:
	return fposmod(CAT_BEARING[cat] - _span_of_cat() * 0.5, TAU)









func _rebuild(replay_animation: = true) -> void :
	_slices.clear()
	var branch: = _span_of_cat()
	_r_in = R_IN
	_r_out = R_OUT
	if _cat < 0:

		for c: int in _cats:
			_slices.append({
				"a0": _cat_a0(c), "span": branch, 
				"label": CAT_NAME[c], "cat": c, "tool": -1, 
				"cost": -1, "ok": true, "why": "", 
				"current": _has_current(c), "dim": false, 
			})
	else:
		var leaves: = _in_cat(_cat)
		var base: = _cat_a0(_cat)
		var span: = branch / maxf(float(leaves.size()), 1.0)


		if span < NARROW:
			_r_in = R_IN_WIDE
			_r_out = R_OUT_WIDE
		var cw: bool = CAT_CW[_cat]
		for k in leaves.size():
			var it: Dictionary = leaves[k]




			var a0: float = fposmod(base + span * float(k), TAU) if cw\
			else fposmod(base + branch - span * float(k + 1), TAU)
			_slices.append({
				"a0": a0, "span": span, 
				"label": String(it.name), "cat": -1, "tool": int(it.tool), 
				"cost": int(it.cost), "ok": bool(it.ok), 
				"queue": it.get("queue", {}), "keep": bool(it.get("keep", false)), 
				"why": String(it.get("why", "")), 
				"current": bool(it.get("current", false)), "dim": false, 
			})


		for c: int in _cats:
			if c == _cat:
				continue
			_slices.append({
				"a0": _cat_a0(c), "span": branch, 
				"label": CAT_NAME[c], "cat": c, "tool": -1, 
				"cost": -1, "ok": true, "why": "", "current": false, "dim": true, 
			})
	if replay_animation:
		_in = 0.0
	queue_redraw()


func _in_cat(cat: int) -> Array:
	var out: Array = []
	for it: Dictionary in _items:
		if int(it.get("cat", Cat.DEFENCES)) == cat:
			out.append(it)
	return out



func _has_current(cat: int) -> bool:
	for it: Dictionary in _in_cat(cat):
		if bool(it.get("current", false)):
			return true
	return false



func _at(p: Vector2) -> int:
	var d: = p - _centre
	var r: = d.length()
	if r < _r_in:
		return HUB




	if r > _r_out + (R_SLOP - R_OUT) or _slices.is_empty():
		return OUTSIDE
	var a: = fposmod(atan2(d.x, - d.y), TAU)
	for i in _slices.size():
		var s: Dictionary = _slices[i]



		if fposmod(a - float(s.a0), TAU) < float(s.span):
			return i
	return OUTSIDE




func _gui_input(e: InputEvent) -> void :
	if not open:
		return
	if e is InputEventMouseMotion:
		var h: = _at((e as InputEventMouseMotion).position)
		if h != _hot:
			_hot = h
			queue_redraw()
		accept_event()
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var mb: = e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_take(_at(mb.position))
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:



			_cancel()
			accept_event()
		return
	if e is InputEventKey and (e as InputEventKey).pressed:
		var k: = (e as InputEventKey).keycode
		if k == KEY_ESCAPE:
			_cancel()
			accept_event()
		elif k >= KEY_1 and k <= KEY_9:




			_take(k - KEY_1)
			accept_event()




func _cancel() -> void :
	if _cat >= 0 and _cats.size() > 1:
		_cat = -1
		_hot = HUB
		_rebuild()
		return
	close()
	dismissed.emit(false)


func _take(i: int) -> void :
	if i == OUTSIDE:




		close()
		dismissed.emit(false)
		return
	if i == HUB or i < 0 or i >= _slices.size():



		if _cat >= 0 and _cats.size() > 1:
			_cat = -1
			_hot = HUB
			_rebuild()
			return
		close()
		dismissed.emit(_building)
		return
	var s: Dictionary = _slices[i]
	if int(s.cat) >= 0:


		_cat = int(s.cat)
		_hot = HUB
		_rebuild()
		return














	if bool(s.get("keep", false)):
		chose.emit(int(s.tool))
		refresh.emit()
		return
	close()
	chose.emit(int(s.tool))




func _draw() -> void :
	if not open or _slices.is_empty():
		return
	var font: = get_theme_default_font()
	if new_look and HudLook.u2_rest:
		Dossier.type()
		font = Dossier.caps_font




	var grow: = 0.84 + 0.16 * _in
	var r_in: = _r_in * grow
	var r_out: = _r_out * grow
	var fade: = _in


	draw_circle(_centre, r_out + 6.0, Color(_k(COL_BACK), _k(COL_BACK).a * fade))

	for i in _slices.size():
		_draw_slice(font, i, r_in, r_out, fade)











	draw_circle(_centre, minf(r_in, R_IN * grow) - 3.0, 
		Color(_k(COL_HUB), _k(COL_HUB).a * fade))
	if fade < 0.6:
		return
	_draw_hub(font)


func _draw_slice(font: Font, i: int, r_in: float, r_out: float, 
		fade: float) -> void :
	var s: Dictionary = _slices[i]
	var hot: = i == _hot
	var ok: bool = s.ok
	var dim: bool = s.dim
	var span: float = s.span


	var a0: float = float(s.a0) - PI * 0.5
	var a1: = a0 + span
	var pad: = 0.012
	var ro: = r_out + (HOVER_GROW if hot else 0.0)

	var col: = _k(COL_WEDGE_HOT) if hot else\
	(_k(COL_WEDGE_DIM) if dim else (_k(COL_WEDGE) if ok else _k(COL_WEDGE_POOR)))
	_wedge(_centre, r_in, ro, a0 + pad, a1 - pad, Color(col, col.a * fade))
	if bool(s.current) and not hot:
		_wedge_edge(_centre, r_in, ro, a0 + pad, a1 - pad, 
			Color(_k(COL_CURRENT), _k(COL_CURRENT).a * fade), 2.0)
	elif hot and new_look and HudLook.u2_rest:


		_wedge_edge(_centre, r_in, ro, a0 + pad, a1 - pad, Color(0.0, 0.0, 0.0, 0.45 * fade), 5.0)
		_wedge_edge(_centre, r_in, ro, a0 + pad, a1 - pad, Color(Dossier.GOLD_HI, fade), 2.6)
	elif hot:
		_wedge_edge(_centre, r_in, ro, a0 + pad, a1 - pad, 
			Color(_k(COL_EDGE_HOT), _k(COL_EDGE_HOT).a * fade), 2.0)

	if fade < 0.6:
		return
	var mid: = a0 + span * 0.5
	var dir: = Vector2(cos(mid), sin(mid))











	var at: = _centre + dir * (r_in + (ro - r_in) * 0.5)
	if int(s.cat) >= 0:
		_draw_branch(font, s, at, dim)
	else:
		_draw_leaf(font, s, i, at, a0, a1, r_in, ro, ok)
		_draw_training(font, s, at, a0, a1, r_in, ro, fade)























func _draw_training(font: Font, s: Dictionary, at: Vector2, a0: float, 
		a1: float, r_in: float, ro: float, fade: float) -> void :
	var q: Dictionary = s.get("queue", {})
	if q.is_empty():
		return
	var count: = int(q.get("count", 0))
	if count <= 0:
		return















	var band: = r_in + (ro - r_in) * 0.8
	var pad: = 0.012
	var running: = bool(q.get("running", false))
	var col: = _k(COL_TRAIN) if running else _k(COL_TRAIN_HELD)
	draw_arc(_centre, band, a0 + pad, a1 - pad, 28, 
		Color(col.r, col.g, col.b, 0.16 * fade), 3.0, true)
	if bool(q.get("front", false)):
		var p: float = clampf(float(q.get("progress", 0.0)), 0.0, 1.0)
		if p > 0.001:
			draw_arc(_centre, band, a0 + pad, 
				a0 + pad + (a1 - a0 - pad * 2.0) * p, 28, 
				Color(col.r, col.g, col.b, 0.95 * fade), 3.0, true)





	if count > 1:
		var mid: = (a0 + a1) * 0.5





		var tag: = _centre + Vector2(cos(mid), sin(mid))\
		* (r_in + (ro - r_in) * 0.94)
		var txt: = "x%d" % count
		var w: = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 
			11).x
		draw_string(font, tag - Vector2(w * 0.5, -4.0), txt, 
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 
			Color(col.r, col.g, col.b, 0.95 * fade))








func _draw_branch(font: Font, s: Dictionary, at: Vector2, dim: bool) -> void :
	var col: = _k(COL_TEXT_DIM) if dim else _k(COL_TEXT)
	_centred(font, at - Vector2(0.0, 4.0), String(s.label), FONT_CAT, col)
	var kids: = _in_cat(int(s.cat))
	if kids.is_empty():
		return











	const SLOT: = 20.0
	const TAG: = 18.0
	var band: = _r_out - _r_in
	var shown: = kids.size()
	var more: = 0
	if float(shown) * SLOT > band:
		shown = maxi(int((band - TAG) / SLOT), 1)
		more = kids.size() - shown
	var tag_w: = TAG if more > 0 else 0.0
	var step: = minf(26.0, (band - tag_w) / maxf(float(shown), 1.0))
	var x: = at.x - (step * float(shown) + tag_w) * 0.5 + step * 0.5
	for i in shown:
		var it: Dictionary = kids[i]
		_icon(Vector2(x, at.y + 20.0), int(it.tool), col, bool(it.ok), 0.72)
		x += step
	if more > 0:
		draw_string(font, Vector2(x - step * 0.5 + 3.0, at.y + 24.0), "+%d" % more, 
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, col)



func _draw_leaf(font: Font, s: Dictionary, i: int, at: Vector2, a0: float, 
		a1: float, r_in: float, ro: float, ok: bool) -> void :
	var name_col: = _k(COL_TEXT) if ok else _k(COL_TEXT_POOR)
	var cost_col: = _k(COL_COST) if ok else _k(COL_COST_POOR)









	var mid: = (a0 + a1) * 0.5
	var rel: = Vector2(cos(mid), sin(mid)) * (r_in + (ro - r_in) * BLOCK_AT)
	at = _centre + rel
	var guess: = ROW_NUM + ROW_ICON + LINE_H + ROW_COST
	var name_y: = rel.y - guess * 0.5 + ROW_NUM + ROW_ICON + LINE_H * 0.5




	var room: = _room_at(rel.x, name_y, r_in, ro, a0, a1) - 20.0
	var fitted: = _fit(font, String(s.label), FONT_NAME, room)
	var lines: PackedStringArray = fitted[0]
	var size: int = fitted[1]
	var line_h: = LINE_H * float(size) / float(FONT_NAME)


	var tall: = ROW_NUM + ROW_ICON + float(lines.size()) * line_h + ROW_COST
	var y: = at.y - tall * 0.5
	_centred(font, Vector2(at.x, y + 8.0), "%d" % (i + 1), 10, 
		Color(name_col, 0.4))
	y += ROW_NUM
	_icon(Vector2(at.x, y + ROW_ICON * 0.5), int(s.tool), name_col, ok)
	y += ROW_ICON
	for line: String in lines:
		_centred(font, Vector2(at.x, y + line_h * 0.75), line, size, name_col)
		y += line_h
	_centred(font, Vector2(at.x, y + 12.0), "FREE" if CommandLayer.is_free_tool(int(s.tool)) else "%d" % int(s.cost), 
		FONT_COST, cost_col)


func _draw_hub(font: Font) -> void :
	if _hot >= 0 and _hot < _slices.size():
		var s: Dictionary = _slices[_hot]
		if int(s.cat) >= 0:



			_centred(font, _centre + Vector2(0.0, 4.0), String(s.label), FONT_HUB, _k(COL_TEXT))
			return
		_centred(font, _centre + Vector2(0.0, -6.0), String(s.label), FONT_HUB, 
			_k(COL_TEXT))


		_centred(font, _centre + Vector2(0.0, 10.0), 
			"FREE" if CommandLayer.is_free_tool(int(s.tool)) else "READY" if int(s.cost) == 0 else "%d SUPPLY" % int(s.cost), 
			FONT_NOTE, _k(COL_COST) if s.ok else _k(COL_COST_POOR))
		if not bool(s.ok):




			var why: = String(s.get("why", ""))
			_centred(font, _centre + Vector2(0.0, 24.0), 
				why if why != "" else "CAN'T AFFORD", FONT_NOTE, _k(COL_TEXT_POOR))
		elif String(s.get("roll", "")) != "":
			_centred(font, _centre + Vector2(0.0, 24.0), String(s.get("roll", "")), 
				FONT_NOTE, _k(COL_NOTE))
		return


	if _cat >= 0 and _cats.size() > 1:
		_centred(font, _centre + Vector2(0.0, 4.0), "BACK", FONT_HUB, _k(COL_TEXT))
		return


	_centred(font, _centre + Vector2(0.0, 4.0), "STOP" if _building else "CLOSE", FONT_HUB, 
		_k(COL_TEXT))



func _wedge(c: Vector2, ri: float, ro: float, a0: float, a1: float, 
		col: Color) -> void :
	var pts: = _ring_poly(c, ri, ro, a0, a1)
	draw_colored_polygon(pts, col)


func _wedge_edge(c: Vector2, ri: float, ro: float, a0: float, a1: float, 
		col: Color, w: float) -> void :
	var pts: = _ring_poly(c, ri, ro, a0, a1)
	pts.append(pts[0])
	draw_polyline(pts, col, w, true)


static func _ring_poly(c: Vector2, ri: float, ro: float, a0: float, 
		a1: float) -> PackedVector2Array:
	var steps: = maxi(3, int((a1 - a0) / 0.12))
	var pts: = PackedVector2Array()
	for k in steps + 1:
		var a: = lerpf(a0, a1, float(k) / float(steps))
		pts.append(c + Vector2(cos(a), sin(a)) * ro)
	for k in range(steps, -1, -1):
		var a: = lerpf(a0, a1, float(k) / float(steps))
		pts.append(c + Vector2(cos(a), sin(a)) * ri)
	return pts



















static func _room_at(px: float, py: float, ri: float, ro: float, 
		a0: float, a1: float) -> float:
	var left: = -1000000000.0
	var right: = 1000000000.0
	for a in [a0, a1]:
		var sa: = sin(a)


		if absf(sa) < 0.0001:
			continue
		var t: = py / sa
		if t <= 0.0:
			continue
		var x: = t * cos(a)
		if x < px:
			left = maxf(left, x)
		else:
			right = minf(right, x)
	var outer: = sqrt(maxf(ro * ro - py * py, 0.0))
	right = minf(right, outer)
	left = maxf(left, - outer)

	if absf(py) < ri:
		var inner: = sqrt(ri * ri - py * py)
		if px >= 0.0:
			left = maxf(left, inner)
		else:
			right = minf(right, - inner)
	return maxf(minf(right - px, px - left) * 2.0, 8.0)






















static func _fit(font: Font, s: String, size: int, room: float) -> Array:
	if font == null:
		return [PackedStringArray([s]), size]
	if _widest(font, PackedStringArray([s]), size) <= room:
		return [PackedStringArray([s]), size]
	var cut: = s.rfind(" ")
	var wrapped: = PackedStringArray([s]) if cut <= 0\
	else PackedStringArray([s.substr(0, cut), s.substr(cut + 1)])
	if cut > 0 and _widest(font, wrapped, size) <= room:
		return [wrapped, size]

	var best: = wrapped if _widest(font, wrapped, size)\
	< _widest(font, PackedStringArray([s]), size) else PackedStringArray([s])
	var k: = size
	while k > FONT_NAME_MIN and _widest(font, best, k) > room:
		k -= 1
	return [best, k]


static func _widest(font: Font, lines: PackedStringArray, size: int) -> float:
	var w: = 0.0
	for l: String in lines:
		w = maxf(w, font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x)
	return w


func _centred(font: Font, at: Vector2, s: String, size: int, col: Color) -> void :
	if font == null:
		return

	if new_look and HudLook.u2_rest:
		size = maxi(roundi(float(size) * 0.8), 9)
	var w: = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x
	draw_string(font, at - Vector2(w * 0.5, 0.0), s, HORIZONTAL_ALIGNMENT_LEFT, 
		-1.0, size, col)















const GLYPHS: = [

	CommandLayer.Tool.TRENCH, CommandLayer.Tool.WIRE, CommandLayer.Tool.MINE, 
	CommandLayer.Tool.NETTING, CommandLayer.Tool.TANKPIT, CommandLayer.Tool.CWALL, 
	CommandLayer.Tool.TANKTRAP, CommandLayer.Tool.HMG, CommandLayer.Tool.TOWER, 
	CommandLayer.Tool.SHAFT, CommandLayer.Tool.TUNNEL, CommandLayer.Tool.DUMP, 
	CommandLayer.Tool.CHARGE, CommandLayer.Tool.TRAP_PUNJI, CommandLayer.Tool.TRAP_WIRE, 
	CommandLayer.Tool.TRAP_LOG, CommandLayer.Tool.TRAP_DEADFALL, 
	CommandLayer.Tool.AID_POST, CommandLayer.Tool.QUARTERS, CommandLayer.Tool.BUNKER, CommandLayer.Tool.BUNKER_FORT, 
	CommandLayer.Tool.OUTPOST, 
	CommandLayer.Tool.DEFENCES, CommandLayer.Tool.SANDBAGS, 

	CommandLayer.Tool.IED, 

	CommandLayer.Tool.FOB, CommandLayer.Tool.BARRACKS, CommandLayer.Tool.FACTORY, 
	CommandLayer.Tool.RESEARCH, CommandLayer.Tool.MEDIC_TENT, CommandLayer.Tool.DOCKS, 
	CommandLayer.Tool.RIFLEMAN, CommandLayer.Tool.GUNNER, CommandLayer.Tool.MEDIC, 
	CommandLayer.Tool.MARKSMAN, CommandLayer.Tool.DRONE, CommandLayer.Tool.ROCKET, 
	CommandLayer.Tool.MEDEVAC, CommandLayer.Tool.ENGINEER, 
	CommandLayer.Tool.APC, CommandLayer.Tool.TANK, CommandLayer.Tool.TRUCK, 
	CommandLayer.Tool.AMMO_TRUCK, CommandLayer.Tool.RADAR, 

	CommandLayer.Tool.RECON, 
]



static func has_glyph(tool: int) -> bool:
	return GLYPHS.has(tool)


func _icon(at: Vector2, tool: int, col: Color, ok: bool, k: = 1.0) -> void :
	var c: = Color(col, col.a * (0.92 if ok else 0.45))
	var w: = 1.8 * maxf(k, 0.7)
	match tool:
		CommandLayer.Tool.TRENCH:

			draw_polyline(_poly(at, k, [
				Vector2(-13, -3), Vector2(-6, -3), Vector2(-4, 5), 
				Vector2(4, 5), Vector2(6, -3), Vector2(13, -3), 
			]), c, w, true)
		CommandLayer.Tool.WIRE:



			draw_line(at + Vector2(-12, 9) * k, at + Vector2(-12, -6) * k, c, w, true)
			draw_line(at + Vector2(12, 9) * k, at + Vector2(12, -6) * k, c, w, true)
			for j in 5:
				draw_arc(at + Vector2(-8.0 + float(j) * 4.0, 1.5) * k, 4.0 * k, 0.0, TAU, 
					14, c, w * 0.75, true)
		CommandLayer.Tool.MINE:

			draw_arc(at + Vector2(0, 2) * k, 7.0 * k, 0.0, TAU, 20, c, w, true)
			draw_line(at + Vector2(0, -5) * k, at + Vector2(0, -9) * k, c, w, true)
		CommandLayer.Tool.SANDBAGS:



			draw_polyline(_poly(at, k, [
				Vector2(-14, 3), Vector2(-4, 3), Vector2(-2, 10), 
				Vector2(8, 10), Vector2(10, 3), Vector2(14, 3), 
			]), c, w, true)
			for bag: Rect2 in [Rect2(-15, -1, 13, 4), Rect2(-15, -5, 5, 4), Rect2(-6, -5, 4, 4), 
					Rect2(-15, -9, 13, 4)]:
				draw_polyline(_poly(at, k, [bag.position, Vector2(bag.end.x, bag.position.y), 
					bag.end, Vector2(bag.position.x, bag.end.y), bag.position]), c, w * 0.8, true)
		CommandLayer.Tool.NETTING:




			draw_polyline(_poly(at, k, [
				Vector2(-13, 3), Vector2(-7, 3), Vector2(-5, 10), 
				Vector2(5, 10), Vector2(7, 3), Vector2(13, 3), 
			]), c, w, true)
			draw_polyline(_poly(at, k, [
				Vector2(-14, 3), Vector2(-8, -5), Vector2(0, -7), 
				Vector2(8, -5), Vector2(14, 3), 
			]), c, w, true)
			for x: float in [-6.0, -2.0, 2.0, 6.0]:
				draw_line(at + Vector2(x - 2.0, -5.0 + absf(x) * 0.3) * k, 
					at + Vector2(x + 2.0, -1.0 + absf(x) * 0.3) * k, c, w * 0.6, true)
				draw_line(at + Vector2(x + 2.0, -5.0 + absf(x) * 0.3) * k, 
					at + Vector2(x - 2.0, -1.0 + absf(x) * 0.3) * k, c, w * 0.6, true)
		CommandLayer.Tool.TANKPIT:




			draw_polyline(_poly(at, k, [
				Vector2(-15, 0), Vector2(-11, 0), Vector2(-5, 9), 
				Vector2(9, 9), Vector2(10, 0), Vector2(15, 0), 
			]), c, w, true)

			draw_rect(Rect2(at + Vector2(-4, 3) * k, Vector2(12, 5) * k), c, false, w)

			draw_rect(Rect2(at + Vector2(0, -3) * k, Vector2(6, 4) * k), c, false, w)
			draw_line(at + Vector2(6, -1.5) * k, at + Vector2(15, -1.5) * k, c, w, true)
		CommandLayer.Tool.FOB:

			draw_rect(Rect2(at + Vector2(-11, -1) * k, Vector2(22, 8) * k), 
				c, false, w)
			draw_line(at + Vector2(0, -1) * k, at + Vector2(0, -11) * k, c, w, true)
			draw_line(at + Vector2(-4, -8) * k, at + Vector2(4, -8) * k, c, w, true)
		CommandLayer.Tool.BARRACKS:

			for side in [-6.0, 6.0]:
				draw_polyline(_poly(at, k, [
					Vector2(side - 6, 7), Vector2(side, -4), Vector2(side + 6, 7), 
				]), c, w, true)
			draw_line(at + Vector2(-13, 7) * k, at + Vector2(13, 7) * k, c, w, true)
		CommandLayer.Tool.FACTORY:

			draw_polyline(_poly(at, k, [
				Vector2(-12, 7), Vector2(-12, 0), Vector2(-5, -4), 
				Vector2(-5, 0), Vector2(2, -4), Vector2(2, 0), 
				Vector2(9, -4), Vector2(9, 7), 
			]), c, w, true)
			draw_line(at + Vector2(12, 7) * k, at + Vector2(12, -8) * k, c, w, true)
		CommandLayer.Tool.DOCKS:


			var arch: Array = []
			for i in 9:
				var a: = PI * float(i) / 8.0
				arch.append(Vector2(-6.0 - cos(a) * 5.0, 2.0 - sin(a) * 6.0))
			draw_polyline(_poly(at, k, [Vector2(-11, 6)] + arch + [Vector2(-1, 6)]), c, w, true)
			draw_line(at + Vector2(5, 6) * k, at + Vector2(5, -7) * k, c, w, true)
			draw_line(at + Vector2(5, -7) * k, at + Vector2(12, -3) * k, c, w, true)
			draw_line(at + Vector2(12, -3) * k, at + Vector2(12, 1) * k, c, w, true)
			draw_polyline(_poly(at, k, [Vector2(-12, 9), Vector2(-8, 7.5), Vector2(-4, 9), 
				Vector2(0, 7.5), Vector2(4, 9), Vector2(8, 7.5), Vector2(12, 9)]), c, w, true)
		CommandLayer.Tool.MEDIC_TENT:


			draw_polyline(_poly(at, k, [
				Vector2(-9, 8), Vector2(0, -6), Vector2(9, 8), 
			]), c, w, true)
			draw_line(at + Vector2(-12, 8) * k, at + Vector2(12, 8) * k, c, w, true)
			draw_line(at + Vector2(-3, 3) * k, at + Vector2(3, 3) * k, c, w, true)
			draw_line(at + Vector2(0, 0) * k, at + Vector2(0, 6) * k, c, w, true)
		CommandLayer.Tool.RESEARCH:

			draw_arc(at + Vector2(0, -1) * k, 8.0 * k, PI * 1.15, TAU * 0.93, 18, 
				c, w, true)
			draw_line(at + Vector2(0, -1) * k, at + Vector2(0, 8) * k, c, w, true)
			draw_line(at + Vector2(-5, 8) * k, at + Vector2(5, 8) * k, c, w, true)







		CommandLayer.Tool.RIFLEMAN:
			_man(at, k, c, w)

			draw_line(at + Vector2(-6, 1) * k, at + Vector2(7, -2) * k, c, w, true)
		CommandLayer.Tool.GUNNER:
			_man(at, k, c, w)

			draw_line(at + Vector2(-6, 1) * k, at + Vector2(9, -2) * k, c, 
				w * 1.5, true)
			draw_line(at + Vector2(7, -2) * k, at + Vector2(5, 4) * k, c, w, true)
			draw_line(at + Vector2(7, -2) * k, at + Vector2(9, 4) * k, c, w, true)
		CommandLayer.Tool.MEDIC:
			_man(at, k, c, w)


			draw_line(at + Vector2(4, -2) * k, at + Vector2(9, -2) * k, c, w, true)
			draw_line(at + Vector2(6.5, -4.5) * k, at + Vector2(6.5, 0.5) * k, 
				c, w, true)
		CommandLayer.Tool.MEDEVAC:
			_man(at, k, c, w)


			draw_rect(Rect2(at + Vector2(-2, -3) * k, Vector2(14, 3) * k), 
				c, false, w)
			draw_line(at + Vector2(-5, -3) * k, at + Vector2(15, -3) * k, c, w, true)
		CommandLayer.Tool.ENGINEER:
			_man(at, k, c, w)


			draw_line(at + Vector2(-6, 2) * k, at + Vector2(7, -3) * k, c, w * 1.3, true)
			draw_arc(at + Vector2(8.5, -3.6) * k, 2.4 * k, deg_to_rad(200.0), 
				deg_to_rad(470.0), 8, c, w, true)
			draw_arc(at + Vector2(-7.5, 2.6) * k, 2.4 * k, deg_to_rad(20.0), 
				deg_to_rad(290.0), 8, c, w, true)
		CommandLayer.Tool.MARKSMAN:
			_man(at, k, c, w)

			draw_line(at + Vector2(-7, 1) * k, at + Vector2(10, -3) * k, c, w, true)
			draw_line(at + Vector2(0, -2) * k, at + Vector2(4, -3) * k, c, 
				w * 1.6, true)
		CommandLayer.Tool.RECON:


			draw_line(at + Vector2(-9, 4) * k, at + Vector2(5, 4) * k, c, w * 1.8, true)
			draw_circle(at + Vector2(6.5, 2.6) * k, 2.0 * k, c)
			draw_line(at + Vector2(2, 1.6) * k, at + Vector2(12, 1.6) * k, c, w, true)
			draw_line(at + Vector2(4, -0.4) * k, at + Vector2(8, -0.4) * k, c, w * 1.6, true)
			for x in [-7.0, -3.5, 0.0]:
				draw_polyline(PackedVector2Array([at + Vector2(x - 1.6, 3.0) * k, 
					at + Vector2(x, -1.5) * k, at + Vector2(x + 1.6, 3.0) * k]), c, w * 0.8, true)
		CommandLayer.Tool.ROCKET:
			_man(at, k, c, w)



			draw_line(at + Vector2(-8, 0) * k, at + Vector2(9, -6) * k, c, w * 1.4, true)
			draw_circle(at + Vector2(10.5, -6.5) * k, 2.2 * k, c)
		CommandLayer.Tool.DRONE:
			_man(at, k, c, w)





			var hub: = at + Vector2(6.5, -6.0) * k
			for arm: Vector2 in [Vector2(-4, -2.6), Vector2(4, -2.6), 
					Vector2(-4, 2.6), Vector2(4, 2.6)]:
				draw_line(hub, hub + arm * k, c, w, true)
				draw_arc(hub + arm * k, 1.7 * k, 0.0, TAU, 10, c, w, true)

		CommandLayer.Tool.APC:


			draw_polyline(_poly(at, k, [
				Vector2(-11, 3), Vector2(-11, -2), Vector2(4, -2), 
				Vector2(11, 1), Vector2(11, 3), 
			]), c, w, true)
			for x in [-7.0, 0.0, 7.0]:
				draw_arc(at + Vector2(x, 4.5) * k, 2.4 * k, 0.0, TAU, 12, c, w, true)
		CommandLayer.Tool.TANK:


			draw_rect(Rect2(at + Vector2(-11, 0) * k, Vector2(22, 5) * k), 
				c, false, w)
			draw_rect(Rect2(at + Vector2(-5, -5) * k, Vector2(10, 5) * k), 
				c, false, w)
			draw_line(at + Vector2(5, -3) * k, at + Vector2(14, -3) * k, c, w, true)
		CommandLayer.Tool.TRUCK:




			draw_polyline(_poly(at, k, [
				Vector2(-12, 3), Vector2(-12, -6), Vector2(-5, -6), 
				Vector2(-5, -1), Vector2(12, -1), Vector2(12, 3), 
			]), c, w, true)
			for x in [-9.0, 3.0, 8.0]:
				draw_arc(at + Vector2(x, 4.5) * k, 2.4 * k, 0.0, TAU, 12, c, w, true)
		CommandLayer.Tool.AMMO_TRUCK:



			draw_polyline(_poly(at, k, [
				Vector2(-12, 3), Vector2(-12, -3), Vector2(-9, -7), Vector2(11, -7), 
				Vector2(12, -3), Vector2(12, 3), 
			]), c, w, true)
			draw_rect(Rect2(at + Vector2(-3, -10) * k, Vector2(5, 3) * k), c, false, w)
			draw_rect(Rect2(at + Vector2(3, -4) * k, Vector2(6, 5) * k), c, false, w)
			for x in [-7.0, 7.0]:
				draw_arc(at + Vector2(x, 4.5) * k, 3.2 * k, 0.0, TAU, 12, c, w, true)
		CommandLayer.Tool.RADAR:


			draw_polyline(_poly(at, k, [
				Vector2(-12, 5), Vector2(-12, 0), Vector2(-7, 0), 
				Vector2(-7, 3), Vector2(-4, 3), Vector2(-4, -1), Vector2(12, -1), Vector2(12, 5), 
			]), c, w, true)
			for x in [-9.0, 4.0, 9.0]:
				draw_arc(at + Vector2(x, 6.0) * k, 2.2 * k, 0.0, TAU, 12, c, w, true)
			draw_line(at + Vector2(3, -1) * k, at + Vector2(3, -12) * k, c, w, true)
			for y in [-6.0, -11.0]:
				draw_arc(at + Vector2(3, y) * k, 1.0 * k, 0.0, TAU, 8, c, w, true)
				draw_line(at + Vector2(-4, y) * k, at + Vector2(10, y) * k, c, w, true)

		CommandLayer.Tool.DEFENCES:


			draw_polyline(_poly(at, k, [
				Vector2(-14, 8), Vector2(-9, 4), Vector2(-4, 8), Vector2(1, 4), 
				Vector2(6, 8), Vector2(11, 4), Vector2(14, 6), 
			]), c, w, true)
			for j in 5:
				draw_arc(at + Vector2(-10.0 + float(j) * 5.0, -3.0) * k, 2.4 * k, 0.0, TAU, 
					10, c, w * 0.6, true)
			for j in 3:
				draw_circle(at + Vector2(-7.0 + float(j) * 7.0, -11.0) * k, 1.3 * k, c)
		CommandLayer.Tool.TANKTRAP:


			draw_line(at + Vector2(-9, 8) * k, at + Vector2(7, -8) * k, c, w * 1.2, true)
			draw_line(at + Vector2(9, 8) * k, at + Vector2(-7, -8) * k, c, w * 1.2, true)
			draw_line(at + Vector2(-11, 2) * k, at + Vector2(11, -1) * k, c, w * 1.2, true)
			draw_line(at + Vector2(-14, 9) * k, at + Vector2(14, 9) * k, c, w * 0.6, true)
		CommandLayer.Tool.HMG:


			draw_polyline(_poly(at, k, [
				Vector2(-14, 2), Vector2(-11, 2), Vector2(-9, 9), Vector2(-3, 9), 
				Vector2(-2, 2), Vector2(14, 2), 
			]), c, w, true)
			draw_line(at + Vector2(3, -3) * k, at + Vector2(0, 2) * k, c, w, true)
			draw_line(at + Vector2(3, -3) * k, at + Vector2(7, 2) * k, c, w, true)
			draw_rect(Rect2(at + Vector2(-1, -6) * k, Vector2(7, 3) * k), c, false, w)
			draw_line(at + Vector2(6, -5) * k, at + Vector2(15, -5) * k, c, w * 1.3, true)
			draw_line(at + Vector2(-1, -5) * k, at + Vector2(-4, -3) * k, c, w, true)
		CommandLayer.Tool.CWALL:

			draw_rect(Rect2(at + Vector2(-12, -3) * k, Vector2(11, 12) * k), c, false, w)
			draw_rect(Rect2(at + Vector2(1, -3) * k, Vector2(11, 12) * k), c, false, w)
			for j in 6:
				draw_arc(at + Vector2(-10.0 + float(j) * 4.0, -5.5) * k, 2.3 * k, 0.0, TAU, 
					10, c, w * 0.7, true)
		CommandLayer.Tool.TOWER:


			draw_rect(Rect2(at + Vector2(-8, -12) * k, Vector2(14, 6) * k), c, false, w)
			draw_line(at + Vector2(-6, -6) * k, at + Vector2(-7, 9) * k, c, w, true)
			draw_line(at + Vector2(4, -6) * k, at + Vector2(5, 9) * k, c, w, true)
			draw_line(at + Vector2(9, -6) * k, at + Vector2(9, 9) * k, c, w * 0.7, true)
			draw_line(at + Vector2(12, -6) * k, at + Vector2(12, 9) * k, c, w * 0.7, true)
			for y: float in [-3.0, 1.0, 5.0]:
				draw_line(at + Vector2(9, y) * k, at + Vector2(12, y) * k, c, w * 0.7, true)
			draw_line(at + Vector2(-13, 9) * k, at + Vector2(14, 9) * k, c, w * 0.6, true)
		CommandLayer.Tool.DUMP:

			draw_polyline(_poly(at, k, [
				Vector2(-13, -3), Vector2(-7, -3), Vector2(-5, 9), 
				Vector2(5, 9), Vector2(7, -3), Vector2(13, -3), 
			]), c, w, true)
			draw_rect(Rect2(at + Vector2(-4, 3) * k, Vector2(4, 5) * k), c, false, w)
			draw_rect(Rect2(at + Vector2(0.5, 0) * k, Vector2(4, 8) * k), c, false, w)
			draw_rect(Rect2(at + Vector2(-3, -2) * k, Vector2(3.5, 4) * k), c, false, w)
		CommandLayer.Tool.SHAFT:

			draw_rect(Rect2(at + Vector2(-8, -10) * k, Vector2(16, 4) * k), c, false, w)
			draw_line(at + Vector2(-4, -6) * k, at + Vector2(-4, 10) * k, c, w, true)
			draw_line(at + Vector2(4, -6) * k, at + Vector2(4, 10) * k, c, w, true)
			for y: float in [-2.0, 2.0, 6.0]:
				draw_line(at + Vector2(-4, y) * k, at + Vector2(4, y) * k, c, w * 0.8, true)
		CommandLayer.Tool.TUNNEL:

			draw_arc(at + Vector2(0, 7) * k, 11.0 * k, PI, TAU, 18, c, w, true)
			draw_arc(at + Vector2(0, 7) * k, 6.5 * k, PI, TAU, 14, c, w * 0.8, true)
			draw_line(at + Vector2(-14, 7) * k, at + Vector2(14, 7) * k, c, w, true)
		CommandLayer.Tool.OUTPOST:


			draw_arc(at + Vector2(0, 0) * k, 9.0 * k, 0.0, TAU, 26, c, w, true)
			draw_line(at + Vector2(-5.5, -6.5) * k, at + Vector2(-11, -13) * k, c, w, true)
			draw_line(at + Vector2(5.5, -6.5) * k, at + Vector2(11, -13) * k, c, w, true)
			draw_line(at + Vector2(-2, 9) * k, at + Vector2(-2, 15) * k, c, w * 0.8, true)
			draw_line(at + Vector2(2, 9) * k, at + Vector2(2, 15) * k, c, w * 0.8, true)
			draw_line(at + Vector2(0, 2) * k, at + Vector2(0, -6) * k, c, w * 0.9, true)
			draw_line(at + Vector2(-3, -3) * k, at + Vector2(3, -3) * k, c, w * 0.7, true)
		CommandLayer.Tool.BUNKER_FORT:

			draw_rect(Rect2(at + Vector2(-11, -11) * k, Vector2(22, 22) * k), c, false, w)
			draw_rect(Rect2(at + Vector2(-6, -6) * k, Vector2(12, 12) * k), c, false, w * 0.8)
			for d: Vector2 in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
				draw_line(at + d * 11.0 * k, at + d * 16.0 * k, c, w, true)
		CommandLayer.Tool.BUNKER:


			draw_line(at + Vector2(-14, 4) * k, at + Vector2(-11, 4) * k, c, w, true)
			draw_line(at + Vector2(11, 4) * k, at + Vector2(14, 4) * k, c, w, true)
			draw_polyline(_poly(at, k, [
				Vector2(-6, 5), Vector2(-5, 10), Vector2(5, 10), Vector2(6, 5), 
			]), c, w, true)
			draw_rect(Rect2(at + Vector2(-11, -6) * k, Vector2(22, 10) * k), c, false, w)
			draw_line(at + Vector2(-6, -1) * k, at + Vector2(6, -1) * k, c, w * 1.8, true)
		CommandLayer.Tool.IED:

			draw_polyline(_poly(at, k, [
				Vector2(-11, -6), Vector2(-10, 8), Vector2(-2, 8), Vector2(-1, -6), 
			]), c, w, true)
			draw_line(at + Vector2(-12, -7) * k, at + Vector2(0, -7) * k, c, w, true)
			draw_line(at + Vector2(-8, -10) * k, at + Vector2(-4, -10) * k, c, w * 0.8, true)
			draw_line(at + Vector2(-1, 6) * k, at + Vector2(12, 6) * k, c, w * 0.55, true)
			draw_line(at + Vector2(12, 9) * k, at + Vector2(13, 2) * k, c, w, true)
		CommandLayer.Tool.CHARGE:

			draw_rect(Rect2(at + Vector2(-11, -2) * k, Vector2(13, 8) * k), c, false, w)
			draw_line(at + Vector2(-7, -2) * k, at + Vector2(-7, 6) * k, c, w * 0.7, true)
			draw_line(at + Vector2(-2, -2) * k, at + Vector2(-2, 6) * k, c, w * 0.7, true)
			draw_polyline(_poly(at, k, [
				Vector2(2, 1), Vector2(7, 0), Vector2(9, -5), Vector2(12, -7), 
			]), c, w * 0.8, true)
			draw_rect(Rect2(at + Vector2(10, -11) * k, Vector2(4, 4) * k), c, false, w)
		CommandLayer.Tool.TRAP_PUNJI:

			draw_polyline(_poly(at, k, [
				Vector2(-14, -2), Vector2(-8, -2), Vector2(-8, 9), 
				Vector2(8, 9), Vector2(8, -2), Vector2(14, -2), 
			]), c, w, true)
			for x: float in [-5.0, -1.0, 3.0]:
				draw_line(at + Vector2(x, 9) * k, at + Vector2(x + 1.0, 2) * k, c, w, true)
		CommandLayer.Tool.TRAP_WIRE:

			draw_line(at + Vector2(-11, 9) * k, at + Vector2(-11, 1) * k, c, w, true)
			draw_line(at + Vector2(11, 9) * k, at + Vector2(11, 1) * k, c, w, true)
			draw_line(at + Vector2(-11, 4) * k, at + Vector2(11, 4) * k, c, w * 0.7, true)
			draw_arc(at + Vector2(-11, -3) * k, 3.0 * k, 0.0, TAU, 12, c, w, true)
			draw_line(at + Vector2(-11, -6) * k, at + Vector2(-7, -8) * k, c, w * 0.8, true)
			draw_line(at + Vector2(-14, 9) * k, at + Vector2(14, 9) * k, c, w * 0.6, true)
		CommandLayer.Tool.TRAP_LOG:

			draw_line(at + Vector2(-8, -11) * k, at + Vector2(-6, -2) * k, c, w * 0.7, true)
			draw_line(at + Vector2(8, -11) * k, at + Vector2(6, -2) * k, c, w * 0.7, true)
			draw_rect(Rect2(at + Vector2(-12, -2) * k, Vector2(24, 5) * k), c, false, w)
			for x: float in [-8.0, -3.0, 2.0, 7.0]:
				draw_line(at + Vector2(x, 3) * k, at + Vector2(x + 1.0, 8) * k, c, w, true)
		CommandLayer.Tool.TRAP_DEADFALL:

			draw_polyline(_poly(at, k, [
				Vector2(-13, -4), Vector2(11, -11), Vector2(12, -7), Vector2(-12, 0), 
				Vector2(-13, -4), 
			]), c, w, true)
			draw_line(at + Vector2(4, -7) * k, at + Vector2(6, 9) * k, c, w, true)
			draw_line(at + Vector2(-14, 9) * k, at + Vector2(14, 9) * k, c, w * 0.6, true)
		CommandLayer.Tool.AID_POST:

			draw_arc(at + Vector2(0, 7) * k, 11.0 * k, PI, TAU, 18, c, w, true)
			draw_line(at + Vector2(-14, 7) * k, at + Vector2(14, 7) * k, c, w, true)
			draw_line(at + Vector2(-4, 0) * k, at + Vector2(4, 0) * k, c, w * 1.3, true)
			draw_line(at + Vector2(0, -4) * k, at + Vector2(0, 4) * k, c, w * 1.3, true)
		CommandLayer.Tool.QUARTERS:

			draw_arc(at + Vector2(0, 7) * k, 11.0 * k, PI, TAU, 18, c, w, true)
			draw_line(at + Vector2(-14, 7) * k, at + Vector2(14, 7) * k, c, w, true)
			draw_rect(Rect2(at + Vector2(-6, -4) * k, Vector2(12, 3) * k), c, false, w * 0.8)
			draw_rect(Rect2(at + Vector2(-6, 2) * k, Vector2(12, 3) * k), c, false, w * 0.8)
		_:
			draw_arc(at, 7.0 * k, 0.0, TAU, 18, c, w, true)






func _man(at: Vector2, k: float, c: Color, w: float) -> void :
	draw_arc(at + Vector2(-4, -6) * k, 2.6 * k, 0.0, TAU, 12, c, w, true)
	draw_line(at + Vector2(-4, -3.4) * k, at + Vector2(-4, 3) * k, c, w, true)
	draw_line(at + Vector2(-4, 3) * k, at + Vector2(-7, 8) * k, c, w, true)
	draw_line(at + Vector2(-4, 3) * k, at + Vector2(-1, 8) * k, c, w, true)


static func _poly(at: Vector2, k: float, pts: Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for p: Vector2 in pts:
		out.append(at + p * k)
	return out
