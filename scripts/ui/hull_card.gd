class_name HullCard
extends Control

































const HULL: = preload("res://scripts/ui/hull_readout.gd")

const CHIPS: = preload("res://scripts/ui/ammo_chips.gd")

signal watch

signal orders(which: int)

signal stats
const STATS_HOVER: = 10
var _stats_btn: = Rect2()

signal land
const LAND_HOVER: = 11
var _land_btn: = Rect2()

signal auto_build
const AUTO_HOVER: = 12
var _auto_btn: = Rect2()



signal dismount
const OUT_HOVER: = 13
var _out_btn: = Rect2()

const PAD: = 16.0
const PHOTO: = Vector2(160.0, 104.0)

const STATS_Y: = 126.0
const STATS_Y_BARE: = 92.0

const HARM_H: = 17.0
const ROW_H: = 20.0
const CREW_H: = 18.0
const STATUS_H: = 26.0


const PLAN: = Vector2(64.0, 30.0)

const CELL: = Vector2(6.0, 11.0)
const CELL_GAP: = 3.0
const DOT_R: = 1.7
const DOT_PITCH: = 5.0
const BAR_W: = 54.0

static var LINE: = Color(1.0, 1.0, 1.0, 0.4)
static var FILL: = Color(1.0, 1.0, 1.0, 0.07)
static var TRACK: = Color(1.0, 1.0, 1.0, 0.16)
static var SEAT: = Color(0.955, 0.958, 0.955, 0.62)

var vm: = {}

var level: = -1.0
var age: = 99.0
var hover: = -1
var _id: = -1
var _photo: Control = null
var _face: Control = null
var _watch: = Rect2()
var _chips: Array = []

var _y: = {}


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_photo = Dossier._Photo.new()
	_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_photo)
	_face = _Face.new()
	_face.card = self
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_face)


class _Face:
	extends Control
	var card = null

	func _draw() -> void :
		if card != null:
			card.draw_face(self)


func show_hull(v: Dictionary) -> void :
	var id: = int(v.get("id", -1))
	if id != _id:
		_id = id
		level = float(v.get("level", 0.0))
	vm = v
	_photo.set_picture(v.get("photo") as Texture2D)
	_lay()
	custom_minimum_size = Vector2(Dossier.CARD_W, float(_y.height))
	_place()
	queue_redraw()
	_face.queue_redraw()



func arrive() -> void :
	if not visible:
		visible = true
		age = 0.0
		modulate.a = 0.0


func lift() -> float:
	var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	return roundf((1.0 - e) * Dossier.RISE)


func step(delta: float) -> void :
	if not visible:
		return
	var moving: = age < Dossier.ARRIVE
	if moving:
		age += delta
		modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
		queue_redraw()
	var to: = float(vm.get("level", 0.0))
	if absf(level - to) > 0.001:
		level = move_toward(level, to, delta * 1.6)
		moving = true
	if moving:
		_place()
		_face.queue_redraw()


func _place() -> void :
	var w: = custom_minimum_size.x
	_photo.position = Vector2(w - PHOTO.x - 1.0, 1.0 + lift())
	_photo.size = PHOTO
	_face.position = Vector2(0.0, lift())
	_face.size = custom_minimum_size




func _lay() -> void :
	var y: float = STATS_Y if vm.has("ladder") else STATS_Y_BARE
	_y = {"stats": y}
	y += 13.0 + 10.0
	_y["harm"] = y
	y += HARM_H * float((vm.get("harm", []) as Array).size())
	var arms: Array = vm.get("arms", [])
	_y["arms"] = y + 4.0
	if not arms.is_empty():
		y += 4.0 + ROW_H * float(arms.size()) + 4.0
	var crew: Array = vm.get("crew", [])
	_y["crew"] = y + 4.0
	if not crew.is_empty():
		y += 4.0 + CREW_H * float(crew.size()) + 2.0
	_y["status"] = y + 18.0
	_y["height"] = y + STATUS_H + 4.0

	if not (vm.get("orders", {}) as Dictionary).is_empty():
		_y["orders"] = float(_y.height)
		_y["height"] = float(_y.height) + CHIPS.ROW

	if String(vm.get("land", "")) != "":
		_y["land"] = float(_y.height)
		_y["height"] = float(_y.height) + CHIPS.ROW

	if vm.has("auto"):
		_y["auto"] = float(_y.height)
		_y["height"] = float(_y.height) + CHIPS.ROW

	if int(vm.get("riders", 0)) > 0:
		_y["riders"] = float(_y.height)
		_y["height"] = float(_y.height) + CHIPS.ROW


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var mp: = (e as InputEventMouseMotion).position
		var ci: int = CHIPS.at(_chips, mp)
		var h: = 0 if _watch.has_point(mp) else (STATS_HOVER if _stats_btn.has_point(mp)\
		else (LAND_HOVER if _land_btn.has_point(mp) else (AUTO_HOVER if _auto_btn.has_point(mp)\
		else (OUT_HOVER if _out_btn.has_point(mp) else (1 + ci if ci >= 0 else -1)))))
		if h != hover:
			hover = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h >= 0\
			else Control.CURSOR_ARROW
			_face.queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var bp: = (e as InputEventMouseButton).position
		if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if _watch.has_point(bp):
				watch.emit()
			elif _stats_btn.has_point(bp):
				stats.emit()
			elif _land_btn.has_point(bp):
				land.emit()
			elif _auto_btn.has_point(bp):
				auto_build.emit()
			elif _out_btn.has_point(bp):
				dismount.emit()
			elif CHIPS.at(_chips, bp) >= 0:
				orders.emit(CHIPS.at(_chips, bp))
		accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
		hover = -1
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		if _face != null:
			_face.queue_redraw()


func _draw() -> void :
	draw_set_transform(Vector2(0.0, lift()))
	Dossier.glass(self, Rect2(Vector2.ZERO, size))




func draw_face(c: CanvasItem) -> void :
	Dossier.type()
	var w: = size.x
	var p: = PAD
	_head(c, w, p)
	_figures(c, w, p)
	_harm(c, w, p)
	_arms(c, w, p)
	_crew(c, w, p)
	_status(c, w, p)
	_orders(c, w, p)




func _head(c: CanvasItem, w: float, p: float) -> void :
	var grade: = int(vm.get("grade", 0))
	var faction: = int(vm.get("faction", 0))
	var air: = bool(vm.get("lead_air", false))
	var ins: = Vector2(p + 11.0, 38.0)
	if vm.has("ladder"):
		if grade > 0 or air:
			RankInsignia.draw(c, ins, grade, faction, 22.0, 1.0, air)
		else:
			var s: = 5.0
			c.draw_polyline(PackedVector2Array([ins + Vector2(0.0, - s), ins + Vector2(s, 0.0), 
				ins + Vector2(0.0, s), ins + Vector2( - s, 0.0), ins + Vector2(0.0, - s)]), 
				Color(1.0, 1.0, 1.0, 0.22), 1.0, true)
	else:

		UnitBadge._glyph(c, ins, 6.2, Vehicle.ROLE[clampi(int(vm.get("kind", 0)), 0, 
			Vehicle.ROLE.size() - 1)], true, Color(Dossier.DIM, 0.85))
	var x: = p + 35.0
	var room: = w - p - x
	var kx: = x
	var nick: = String(vm.get("nick", ""))
	if nick != "":
		kx += Dossier.words(c, Dossier.caps_font, Vector2(kx, 22.0), "“%s”" % nick, 9, 
			Dossier.GOLD)
	var kick: Array = vm.get("kicker", [])
	for i in kick.size():
		if i > 0 or nick != "":
			c.draw_line(Vector2(kx + 7.5, 14.0), Vector2(kx + 7.5, 23.0), 
				Color(1.0, 1.0, 1.0, 0.18), 1.0)
			kx += 15.0
		kx += Dossier.words(c, Dossier.caps_font, Vector2(kx, 22.0), String(kick[i]), 9, 
			Dossier.MUTE)

	var name: = String(vm.get("name", ""))
	var px: = 18
	while px > 12 and Dossier.width(Dossier.name_font, name, px) > room:
		px -= 1
	Dossier.words(c, Dossier.name_font, Vector2(x, 42.0), name, px, Dossier.INK)
	if not vm.has("ladder"):
		return
	var rw: = Dossier.words(c, Dossier.caps_font, Vector2(x, 59.0), String(vm.get("rank", "")), 
		10, Dossier.GOLD if grade > 0 or air else Dossier.MUTE)
	Dossier.words(c, Dossier.time_font, Vector2(x + rw + 10.0, 59.0), String(vm.get("xp", "")), 
		10, Dossier.MUTE)
	Dossier.draw_ladder(c, vm.get("ladder", []), grade, level, p + 4.0, w - p - 4.0, 78.0)





func _figures(c: CanvasItem, w: float, p: float) -> void :
	var y: = float(_y.stats)
	var sx: = p
	var stats: Array = vm.get("stats", [])
	for i in mini(stats.size(), 2):
		var nw: = Dossier.words(c, Dossier.num_font, Vector2(sx, y), String(stats[i][0]), 17, 
			Dossier.INK)
		var lw: = Dossier.words(c, Dossier.caps_font, Vector2(sx, y + 13.0), String(stats[i][1]), 9, 
			Dossier.MUTE)
		sx += maxf(maxf(nw, lw) + 18.0, 50.0)
	var hp: = float(vm.get("hp", 1.0))
	var ink: Color = Dossier.INK if hp > 0.5 else (Dossier.WARN if hp > 0.25 else Dossier.BAD)
	var hw: = Dossier.words(c, Dossier.num_font, Vector2(sx, y), str(roundi(hp * 100.0)), 17, ink)
	Dossier.words(c, Dossier.caps_font, Vector2(sx + hw + 1.0, y), "%", 10, Dossier.MUTE)
	Dossier.words(c, Dossier.caps_font, Vector2(sx, y + 13.0), String(vm.get("hp_word", "HULL")), 9, 
		Dossier.MUTE)
	var pr: = Rect2(Vector2(w - p - PLAN.x - 4.0, y - PLAN.y + 4.0), PLAN)
	draw_plan(c, pr, vm.get("plan", {}))
	if stats.size() > 2:
		var hits: = int(String(stats[2][0]))
		Dossier.words(c, Dossier.caps_font, Vector2(w - p, y + 13.0), 
			"%d HIT%s TAKEN" % [hits, "" if hits == 1 else "S"] if hits > 0 else "NOT HIT", 9, 
			Dossier.MUTE, true)




func _harm(c: CanvasItem, _w: float, p: float) -> void :
	var y: = float(_y.harm)
	for h in vm.get("harm", []):
		var b: = y + 12.0
		var t: = int(h[1])
		Dossier.dot(c, Vector2(p + 3.0, b - 3.5), t)
		var ww: = Dossier.words(c, Dossier.caps_font, Vector2(p + 13.0, b), String(h[0]), 10, 
			Dossier.tone_ink(t))
		var rest: = String(h[2])
		if rest != "":
			Dossier.words(c, Dossier.caps_font, Vector2(p + 13.0 + ww + 10.0, b), rest, 10, 
				Dossier.MUTE)
		y += HARM_H


func _arms(c: CanvasItem, w: float, p: float) -> void :
	var arms: Array = vm.get("arms", [])
	if arms.is_empty():
		return
	var y: = float(_y.arms)
	c.draw_line(Vector2(p, y - 3.5), Vector2(w - p, y - 3.5), Dossier.HAIR, 1.0)
	for a in arms:
		var b: = y + 14.0
		var mid: = y + ROW_H * 0.5
		Dossier.words(c, Dossier.caps_font, Vector2(p, b), String(a.get("word", "")), 10, Dossier.DIM)
		var right: = w - p
		var kind: = int(a.get("arm", 0))
		if kind == HULL.Arm.GUN:

			var full: = maxf(float(a.get("full", 1.0)), 0.01)
			var left: = float(a.get("left", 0.0))
			if bool(a.get("empty", false)):

				Dossier.words(c, Dossier.caps_font, Vector2(right, b), "EMPTY", 9, Dossier.BAD, true)
			elif left > 0.05:
				_bar(c, Vector2(right - BAR_W, mid), 1.0 - clampf(left / full, 0.0, 1.0))
				Dossier.words(c, Dossier.time_font, Vector2(right - BAR_W - 8.0, b), 
					"%d S" % int(ceil(left)), 10, Dossier.MUTE, true)
			else:
				Dossier.words(c, Dossier.caps_font, Vector2(right, b), "LOADED", 9, Dossier.MUTE, true)
		elif kind == HULL.Arm.BELT:
			var changing: = bool(a.get("changing", false))
			_bar(c, Vector2(right - BAR_W, mid), 0.0 if changing else float(a.get("frac", 1.0)))
			if changing:
				Dossier.words(c, Dossier.caps_font, Vector2(right - BAR_W - 8.0, b), "RELOADING", 
					9, Dossier.MUTE, true)
		elif kind == HULL.Arm.STORE:
			_store(c, right, b, mid, a)
		else:
			Dossier.words(c, Dossier.caps_font, Vector2(right, b), String(a.get("say", "")), 10, 
				Dossier.tone_ink(int(a.get("tone", Dossier.Tone.QUIET))), true)
		y += ROW_H



func _bar(c: CanvasItem, at: Vector2, f: float) -> void :
	var r: = Rect2(at.x, at.y - 1.0, BAR_W, 2.0)
	c.draw_rect(r, Color(1.0, 1.0, 1.0, 0.12))
	if f > 0.004:
		c.draw_rect(Rect2(r.position, Vector2(roundf(BAR_W * clampf(f, 0.0, 1.0)), 2.0)), 
			Dossier.DIM)





func _store(c: CanvasItem, right: float, b: float, mid: float, a: Dictionary) -> void :
	var n: = int(a.get("n", 0))
	var mx: = maxi(int(a.get("max", 1)), 1)
	var frac: = float(n) / float(mx)
	var ink: Color = Dossier.DIM
	if n <= 0:
		ink = Dossier.BAD
	elif frac <= HULL.LOW:
		ink = Dossier.WARN
	var mw: = Dossier.words(c, Dossier.time_font, Vector2(right, b), " / %d" % mx, 10, 
		Dossier.MUTE, true)
	var nw: = Dossier.words(c, Dossier.num_font, Vector2(right - mw, b + 0.5), str(n), 12, 
		Dossier.INK if n > 0 and frac > HULL.LOW else ink, true)
	var x1: = right - mw - nw - 10.0

	var coming: = mini(n + int(floor(float(a.get("fill", 0.0)) * float(mx - n))), mx)
	var dry_rim: = Color(Dossier.BAD, 0.55)
	var rim: = dry_rim if n <= 0 else Color(1.0, 1.0, 1.0, 0.22)
	if int(a.get("look", 0)) == HULL.Look.DOTS:
		var rows: = 2 if mx > 16 else 1
		var cols: = int(ceil(float(mx) / float(rows)))
		var x0: = x1 - float(cols - 1) * DOT_PITCH - DOT_R
		for i in mx:
			var col: = i % cols
			var row: = i / cols
			var m: = Vector2(x0 + float(col) * DOT_PITCH, 
				mid + (float(row) - float(rows - 1) * 0.5) * DOT_PITCH)
			if i < n:
				c.draw_circle(m, DOT_R, Color(ink, 0.92), true, -1.0, true)
			elif i < coming:
				c.draw_circle(m, DOT_R, Color(Dossier.INK, 0.3), true, -1.0, true)
			else:
				c.draw_arc(m, DOT_R - 0.4, 0.0, TAU, 10, rim, 1.0, true)
		return
	var x0: = x1 - float(mx) * CELL.x - float(mx - 1) * CELL_GAP
	for i in mx:
		var r: = Rect2(Vector2(roundf(x0 + float(i) * (CELL.x + CELL_GAP)), roundf(mid - CELL.y * 0.5)), 
			CELL)
		if i < n:
			c.draw_rect(r, Color(ink, 0.88))
			c.draw_rect(Rect2(r.position + Vector2(1.0, 1.0), Vector2(CELL.x - 2.0, 1.0)), 
				Color(1.0, 1.0, 1.0, 0.22))
		elif i < coming:
			c.draw_rect(r, Color(Dossier.INK, 0.26))
		else:
			c.draw_rect(Rect2(r.position + Vector2(0.5, 0.5), r.size - Vector2(1.0, 1.0)), rim, false, 
				1.0)



func _crew(c: CanvasItem, w: float, p: float) -> void :
	var crew: Array = vm.get("crew", [])
	if crew.is_empty():
		return
	var y: = float(_y.crew)
	c.draw_line(Vector2(p, y - 3.5), Vector2(w - p, y - 3.5), Dossier.HAIR, 1.0)
	var rank_w: = 0.0
	for row in crew:
		rank_w = maxf(rank_w, Dossier.width(Dossier.caps_font, String(row.get("rank", "")), 10))
	for row in crew:
		var mid: = y + CREW_H * 0.5
		var b: = roundf(mid + 4.0)
		var grade: = int(row.get("grade", 0))
		var air: = bool(row.get("air", false))
		if grade > 0 or air:
			RankInsignia.draw(c, Vector2(p + 6.0, mid), grade, int(row.get("faction", 0)), 10.0, 0.95, 
				air)
		var x: = p + 20.0
		var nm: = String(row.get("name", ""))
		var gone: = nm == ""
		if not gone:
			Dossier.words(c, Dossier.caps_font, Vector2(x, b - 0.5), String(row.get("rank", "")), 10, 
				Dossier.GOLD if grade > 0 or air else Dossier.MUTE)
			Dossier.words(c, Dossier.caps_font, Vector2(x + rank_w + 8.0, b), 
				Dossier.fit(Dossier.caps_font, nm, 12, w - p - 70.0 - (x + rank_w + 8.0)), 12, 
				Dossier.INK)
		else:

			c.draw_line(Vector2(x, mid + 0.5), Vector2(x + 12.0, mid + 0.5), Color(Dossier.FAINT, 0.8), 
				1.0)
		Dossier.words(c, Dossier.caps_font, Vector2(w - p, b - 0.5), String(row.get("seat", "")), 9, 
			Color(Dossier.BAD, 0.85) if bool(row.get("empty", false)) else Dossier.MUTE, true)
		y += CREW_H




func _status(c: CanvasItem, w: float, p: float) -> void :
	var sb: = float(_y.status)
	var t: = int(vm.get("tone", Dossier.Tone.CALM))
	Dossier.dot(c, Vector2(p + 3.0, sb - 3.5), t)
	var sw: = Dossier.words(c, Dossier.caps_font, Vector2(p + 13.0, sb), String(vm.get("word", "")), 
		10, Dossier.tone_ink(t) if t >= Dossier.Tone.WARN else Dossier.DIM)
	var st: Dictionary = vm.get("rearm", {})
	var phase: = int(st.get("phase", HULL.Phase.NONE))
	if phase != HULL.Phase.NONE:
		var detail: = String(HULL.rearm_words(st)[1])
		if detail != "":
			Dossier.words(c, Dossier.time_font, Vector2(p + 13.0 + sw + 10.0, sb), detail, 10, 
				Dossier.WARN if phase == HULL.Phase.WAIT else Dossier.MUTE)
	var on: = bool(vm.get("watching", false))
	var lit: = hover == 0
	var ink: Color = Dossier.INK if lit or on else Dossier.MUTE
	var ww: = Dossier.words(c, Dossier.caps_font, Vector2(w - p, sb), "WATCHING" if on else "WATCH", 9, 
		ink, true)
	Dossier._Card._eye(c, Vector2(w - p - ww - 11.0, sb - 3.5), ink)
	_watch = Rect2(w - p - ww - 22.0, sb - 15.0, ww + 22.0 + p, 22.0)
	if lit:
		c.draw_line(Vector2(w - p - ww, sb + 3.5), Vector2(w - p, sb + 3.5), Color(ink, 0.6), 1.0)

	_stats_btn = Rect2()
	if bool(vm.get("sheet", false)):
		var open: = bool(vm.get("sheet_open", false))
		var lit_s: = hover == STATS_HOVER
		var ink_s: Color = Dossier.INK if lit_s or open else Dossier.MUTE
		var right_s: = _watch.position.x - 4.0
		var sw2: = Dossier.words(c, Dossier.caps_font, Vector2(right_s, sb), "STATS", 9, ink_s, true)
		Dossier.stats_glyph(c, Vector2(right_s - sw2 - 10.0, sb - 3.5), ink_s)
		_stats_btn = Rect2(right_s - sw2 - 20.0, sb - 15.0, sw2 + 22.0, 22.0)
		if lit_s or open:
			c.draw_line(Vector2(right_s - sw2, sb + 3.5), Vector2(right_s, sb + 3.5), Color(ink_s, 0.6), 1.0)
	if phase == HULL.Phase.LOAD or phase == HULL.Phase.WAIT:
		var fy: = float(_y.height) - 5.5
		c.draw_line(Vector2(p, fy), Vector2(w - p, fy), Color(1.0, 1.0, 1.0, 0.1), 1.0)
		var f: = clampf(float(st.get("frac", 0.0)), 0.0, 1.0)
		if phase == HULL.Phase.LOAD and f > 0.002:
			c.draw_line(Vector2(p, fy), Vector2(lerpf(p, w - p, f), fy), Color(Dossier.INK, 0.85), 1.5)







static func draw_plan(c: CanvasItem, r: Rect2, pl: Dictionary) -> void :
	if pl.is_empty():
		return
	var shape: = int(pl.get("shape", HULL.Plan.TRACKS))
	var seats: Array = pl.get("seats", [0, 0])
	if shape == HULL.Plan.AIR:
		_plan_air(c, r, seats, bool(pl.get("rotor", true)))
		return
	var L: = r.size.x
	var H: = r.size.y
	var x0: = r.position.x
	var y0: = r.position.y
	var body: = Rect2(x0 + 2.0, y0 + H * 0.2, L - 4.0, H * 0.6)
	if shape == HULL.Plan.TRACKS:
		var tr: Array = pl.get("track", [0, 0])
		for side in 2:
			var band: = Rect2(x0, y0 + (0.0 if side == 0 else H * 0.8), L, H * 0.2)
			var s: = int(tr[side])
			if s == 2:
				_dashed_rect(c, band, Color(Dossier.BAD, 0.85))
			else:
				c.draw_rect(band, TRACK)
				_outline(c, band, Color(Dossier.WARN, 0.9) if s == 1 else Color(LINE, 0.28))

				var k: = 4.0
				while k < L - 2.0:
					c.draw_line(Vector2(x0 + k, band.position.y + 1.0), Vector2(x0 + k, band.end.y - 1.0), 
						Color(1.0, 1.0, 1.0, 0.07), 1.0)
					k += 4.0
		c.draw_rect(body, FILL)
		_outline(c, body, LINE)
	else:

		var n: = maxi(int(pl.get("tyres", 2)), 1)
		var blown: Array = pl.get("blown", [0, 0])
		var tw: = minf(L * 0.13, 8.0)
		for side in 2:
			for i in n:
				var t: = (float(i) + 0.5) / float(n)
				var cx: = lerpf(x0 + L * 0.16, x0 + L * 0.84, t)
				var tyre: = Rect2(cx - tw * 0.5, y0 + (H * 0.06 if side == 0 else H * 0.76), tw, H * 0.18)

				var gone: = n - 1 - i < int(blown[side])
				if gone:
					c.draw_rect(tyre, Color(Dossier.WARN, 0.85))
				else:
					c.draw_rect(tyre, TRACK)
					_outline(c, tyre, Color(LINE, 0.25))
		c.draw_rect(body, FILL)
		_outline(c, body, LINE)
		var cab: = body.position.x + body.size.x * 0.72
		c.draw_line(Vector2(cab, body.position.y + 1.0), Vector2(cab, body.end.y - 1.0), 
			Color(LINE, 0.3), 1.0)

	if shape == HULL.Plan.TRACKS:
		for i in 3:
			var gx: = body.position.x + 3.0 + float(i) * 2.5
			c.draw_line(Vector2(gx, body.position.y + body.size.y * 0.28), 
				Vector2(gx, body.end.y - body.size.y * 0.28), Color(1.0, 1.0, 1.0, 0.16), 1.0)
	var mid: = body.get_center()
	var gunner: = Vector2(body.position.x + body.size.x * 0.45, mid.y)
	if bool(pl.get("turret", false)):
		var tr_r: = H * 0.27
		var gun_end: = Vector2(r.end.x + 3.0, mid.y)
		c.draw_line(gunner + Vector2(tr_r - 1.0, 0.0), gun_end, Color(LINE, 0.85), 1.4, true)


		c.draw_circle(gunner, tr_r, Color(0.075, 0.082, 0.09, 1.0), true, -1.0, true)
		c.draw_arc(gunner, tr_r, 0.0, TAU, 28, LINE, 1.0, true)

	var driver: = Vector2(body.position.x + body.size.x * 0.84, body.position.y + body.size.y * 0.3)
	_seat(c, driver, int(seats[0]) if seats.size() > 0 else 0)
	_seat(c, gunner, int(seats[1]) if seats.size() > 1 else 0)


static func _plan_air(c: CanvasItem, r: Rect2, seats: Array, rotor: bool) -> void :
	var L: = r.size.x
	var H: = r.size.y
	var mid: = r.get_center()

	var fus: = PackedVector2Array()
	var a0: = Vector2(r.position.x + L * 0.42, mid.y)
	for i in 24:
		var t: = TAU * float(i) / 24.0
		fus.append(a0 + Vector2(cos(t) * L * 0.3, sin(t) * H * 0.17))
	c.draw_colored_polygon(fus, FILL)
	fus.append(fus[0])
	c.draw_polyline(fus, LINE, 1.0, true)
	c.draw_line(Vector2(r.position.x + L * 0.02, mid.y), Vector2(a0.x - L * 0.28, mid.y), LINE, 1.4, true)
	c.draw_line(Vector2(r.position.x + L * 0.02, mid.y - H * 0.18), 
		Vector2(r.position.x + L * 0.02, mid.y + H * 0.18), Color(LINE, 0.7), 1.0, true)
	if rotor:
		c.draw_line(Vector2(a0.x - 1.0, mid.y - H * 0.34), Vector2(a0.x - 1.0, mid.y + H * 0.34), 
			Color(LINE, 0.7), 2.0, true)
	c.draw_arc(Vector2(a0.x + L * 0.04, mid.y), H * 0.5, 0.0, TAU, 40, Color(1.0, 1.0, 1.0, 0.12), 1.0, 
		true)
	_seat(c, Vector2(a0.x + L * 0.2, mid.y), int(seats[0]) if seats.size() > 0 else 0)
	_seat(c, Vector2(a0.x + L * 0.09, mid.y), int(seats[1]) if seats.size() > 1 else 0)



static func _seat(c: CanvasItem, at: Vector2, s: int) -> void :
	match s:
		1:
			c.draw_circle(at, 1.8, SEAT, true, -1.0, true)
		2:
			c.draw_circle(at, 3.4, Color(Dossier.BAD, 0.22), true, -1.0, true)
			c.draw_circle(at, 2.0, Dossier.BAD, true, -1.0, true)
		3:
			c.draw_circle(at, 2.0, Dossier.WARN, true, -1.0, true)


static func _outline(c: CanvasItem, r: Rect2, col: Color) -> void :
	c.draw_rect(Rect2(r.position + Vector2(0.5, 0.5), r.size - Vector2(1.0, 1.0)), col, false, 1.0)


static func _dashed_rect(c: CanvasItem, r: Rect2, col: Color) -> void :
	var a: = r.position + Vector2(0.5, 0.5)
	var b: = r.end - Vector2(0.5, 0.5)
	for seg in [[a, Vector2(b.x, a.y)], [Vector2(b.x, a.y), b], [b, Vector2(a.x, b.y)], 
			[Vector2(a.x, b.y), a]]:
		var p0: Vector2 = seg[0]
		var p1: Vector2 = seg[1]
		var d: = p0.distance_to(p1)
		var k: = 0.0
		while k < d:
			var e: = minf(k + 3.0, d)
			c.draw_line(p0.lerp(p1, k / d), p0.lerp(p1, e / d), col, 1.0)
			k += 5.0







static func draw_hull_row(c: CanvasItem, r: Rect2, row: Dictionary, hot: bool) -> void :
	var w: = r.size.x
	var mid: = r.position.y + r.size.y * 0.5
	if hot:
		c.draw_rect(Rect2(r.position.x + 5.0, r.position.y + 1.0, w - 10.0, r.size.y - 2.0), 
			Color(1.0, 1.0, 1.0, 0.06))
		c.draw_rect(Rect2(r.position.x + 5.0, r.position.y + 4.0, 2.0, r.size.y - 8.0), 
			Color(Dossier.INK, 0.9))
	UnitBadge._glyph(c, Vector2(r.position.x + 26.0, mid), 4.6, int(row.get("glyph", 0)), true, 
		Color(Dossier.INK if hot else Dossier.DIM, 0.85))
	Dossier.words(c, Dossier.caps_font, Vector2(r.position.x + 48.0, mid + 4.5), 
		String(row.get("name", "")), 12, Color.WHITE if hot else Dossier.INK)
	var bar_x: = r.end.x - 15.0 - BAR_W
	var said: = String(row.get("word", ""))
	if said != "":
		Dossier.words(c, Dossier.caps_font, Vector2(bar_x - 10.0, mid + 4.0), said, 9, 
			Dossier.tone_ink(int(row.get("tone", Dossier.Tone.QUIET))), true)
	var f: = clampf(float(row.get("hp", 1.0)), 0.0, 1.0)
	var br: = Rect2(bar_x, mid - 1.0, BAR_W, 2.0)
	c.draw_rect(br, Color(1.0, 1.0, 1.0, 0.12))
	var hc: Color = Dossier.DIM if f > 0.6 else (Dossier.WARN if f > 0.3 else Dossier.BAD)
	c.draw_rect(Rect2(br.position, Vector2(br.size.x * f, br.size.y)), hc)




func _orders(c: CanvasItem, w: float, p: float) -> void :
	_land(c, w, p)
	_auto(c, w, p)
	_out(c, w, p)
	var st: Dictionary = vm.get("orders", {})
	if st.is_empty() or not _y.has("orders"):
		_chips = []
		return
	_chips = CHIPS.rects(p, w - p, float(_y.orders))

	if bool(st.get("only_auto", false)):
		_chips = [Rect2(p, float(_y.orders), w - p * 2.0, CHIPS.H)]
	CHIPS.draw(c, _chips, st, hover - 1 if hover >= 1 and hover < STATS_HOVER else -1)



func _auto(c: CanvasItem, w: float, p: float) -> void :
	if not vm.has("auto") or not _y.has("auto"):
		_auto_btn = Rect2()
		return
	_auto_btn = Rect2(p, float(_y.auto), w - p * 2.0, CHIPS.H)
	var lit: = hover == AUTO_HOVER
	var on: = bool(vm.get("auto", false))
	Dossier.tab_glass(c, _auto_btn, lit)
	var ink: Color = Dossier.INK if lit else (Dossier.DIM if on else Dossier.MUTE)
	Dossier.words(c, Dossier.caps_font, Vector2(_auto_btn.position.x + 10.0, 
		_auto_btn.position.y + _auto_btn.size.y * 0.5 + 3.5), "AUTO BUILD", 9, ink)
	CHIPS.switch(c, Vector2(_auto_btn.end.x - 9.0 - CHIPS.SW.x * 0.5, _auto_btn.position.y + _auto_btn.size.y * 0.5), on, ink)



func _out(c: CanvasItem, w: float, p: float) -> void :
	var n: = int(vm.get("riders", 0))
	if n <= 0 or not _y.has("riders"):
		_out_btn = Rect2()
		return
	_out_btn = Rect2(p, float(_y.riders), w - p * 2.0, CHIPS.H)
	var lit: = hover == OUT_HOVER
	Dossier.tab_glass(c, _out_btn, true)
	var k: Color = Dossier.GOLD_HI if lit else Dossier.GOLD
	var my: = _out_btn.position.y + _out_btn.size.y * 0.5
	var gm: = Vector2(_out_btn.position.x + 13.0, my)
	c.draw_line(gm + Vector2(0.0, -4.5), gm + Vector2(0.0, 4.5), k, 1.3, true)
	c.draw_line(gm + Vector2(0.0, 4.5), gm + Vector2(-3.2, 1.3), k, 1.3, true)
	c.draw_line(gm + Vector2(0.0, 4.5), gm + Vector2(3.2, 1.3), k, 1.3, true)
	Dossier.words(c, Dossier.caps_font, Vector2(_out_btn.position.x + 24.0, my + 3.5), "DISMOUNT", 10, k)
	Dossier.words(c, Dossier.num_font, Vector2(_out_btn.end.x - 10.0, my + 4.0), str(n), 11, k, true)
	c.draw_line(Vector2(_out_btn.position.x + 4.0, _out_btn.end.y - 0.5), Vector2(_out_btn.end.x - 4.0, _out_btn.end.y - 0.5), 
		Color(Dossier.GOLD, 0.9 if lit else 0.55), 1.0)



func _land(c: CanvasItem, w: float, p: float) -> void :
	var said: = String(vm.get("land", ""))
	if said == "" or not _y.has("land"):
		_land_btn = Rect2()
		return
	_land_btn = Rect2(p, float(_y.land), w - p * 2.0, CHIPS.H)
	var lit: = hover == LAND_HOVER
	Dossier.tab_glass(c, _land_btn, lit)
	Dossier.words(c, Dossier.caps_font, Vector2(_land_btn.position.x + 10.0, 
		_land_btn.position.y + _land_btn.size.y * 0.5 + 3.5), said, 9, Dossier.INK if lit else Dossier.DIM)
