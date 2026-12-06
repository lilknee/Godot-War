class_name MarketSquare
extends RefCounted




































static var on: = not UserArgs.args.has("--nomarketsquare")


const FLAG_CLEAR: = 12.5

const EDGE_IN: = 4.0

const PATH_OFF: = 0.9
const ROW_OFF: = VillagePlan.PARK_PATH_W * 0.5 + PATH_OFF + 0.4

const LANE: = 1.4

const ROW_GAP: = Vector2(0.6, 1.7)
const ROW_WAY: = 0.2
const ROW_WAY_W: = Vector2(3.0, 4.2)
const ROW_MISS: = 0.1

const STOCK_SHARE: = 0.45
const STOCK_HIGH: = 0.55

const INNER: = 7.2

const TEAR_AT: = 0.3

enum Quarter{TENTS, YARD, CARPETS}



const TENT_COLS: = [
	Color(0.2, 0.31, 0.46), 
	Color(0.32, 0.35, 0.24), 
	Color(0.5, 0.17, 0.12), 
	Color(0.56, 0.4, 0.17), 
	Color(0.4, 0.15, 0.14), 
	Color(0.47, 0.44, 0.35), 
]
const PARASOL_COLS: = [
	Color(0.19, 0.29, 0.45), 
	Color(0.5, 0.15, 0.1), 
	Color(0.6, 0.45, 0.19), 
	Color(0.25, 0.36, 0.23), 
	Color(0.44, 0.16, 0.22), 
]

const CRATE_WOOD: = Color(0.5, 0.39, 0.25)
const CRATE_PLASTIC: = [
	Color(0.2, 0.32, 0.47), 
	Color(0.24, 0.37, 0.23), 
	Color(0.47, 0.15, 0.12), 
	Color(0.4, 0.4, 0.38), 
	Color(0.6, 0.48, 0.16), 
]

const SACK_COLS: = [
	Color(0.46, 0.37, 0.25), 
	Color(0.5, 0.41, 0.28), 
	Color(0.36, 0.29, 0.19), 
	Color(0.6, 0.58, 0.51), 
	Color(0.42, 0.43, 0.36), 
]

const RUG_FIELD: = [
	Color(0.38, 0.07, 0.06), 
	Color(0.11, 0.13, 0.27), 
	Color(0.46, 0.14, 0.08), 
	Color(0.44, 0.29, 0.1), 
	Color(0.26, 0.09, 0.14), 
]
const RUG_BORDER: = [
	Color(0.58, 0.48, 0.32), 
	Color(0.09, 0.1, 0.18), 
	Color(0.14, 0.09, 0.07), 
	Color(0.4, 0.11, 0.08), 
]
const RUG_LINE: = [Color(0.62, 0.52, 0.3), Color(0.12, 0.08, 0.06), Color(0.3, 0.36, 0.4)]
const CHAIR_COLS: = [Color(0.74, 0.74, 0.7), Color(0.71, 0.71, 0.67), Color(0.52, 0.13, 0.1)]

const DUST: = Color(0.56, 0.47, 0.34)

var dv: DesertVillages = null
var arena: Arena = null
var _rng: = RandomNumberGenerator.new()
var _c: = Vector2.ZERO
var _r: = Rect2()

var _taken: Array[Rect2] = []

var _falls: Array[Dictionary] = []

var _first: = {}

var boxes: = PackedInt32Array()


var footprint: Array[Rect2] = []
var stalls: = 0
var tents: = 0
var parasols: = 0
var carts: = 0
var stacks: = 0
var high_stacks: = 0
var sacks: = 0
var rugs: = 0
var rails: = 0
var chairs: = 0
var fallen: = 0
var themes: Array[int] = []


func _init(d: DesertVillages) -> void :
	dv = d




func lay(a: Arena, r: Rect2, c: Vector2, quads: Array[Rect2], market_q: Array, keep: Array[Rect2], 
		map_seed: int) -> void :
	arena = a
	_r = r
	_c = c
	_rng.seed = map_seed ^ 238279
	_taken.clear()
	for k: Rect2 in keep:
		_taken.append(k.grow(0.5))

	a.field_keep.append(r)
	var deal: Array[int] = [Quarter.TENTS, Quarter.YARD, Quarter.CARPETS]
	for i in range(deal.size() - 1, 0, -1):
		var j: = _rng.randi_range(0, i)
		var t: = deal[i]
		deal[i] = deal[j]
		deal[j] = t
	for i in market_q.size():
		var q: Rect2 = quads[int(market_q[i])]
		var sx: = signf(q.get_center().x - c.x)
		var sz: = signf(q.get_center().y - c.y)
		_rows(sx, sz)
		var th: int = deal[i % deal.size()]
		themes.append(th)
		match th:
			Quarter.TENTS:
				_tents_quarter(sx, sz)
			Quarter.YARD:
				_yard_quarter(sx, sz)
			_:
				_carpets_quarter(sx, sz)
	if UserArgs.args.has("--parklog"):
		print("[market] %s" % summary())






func _rows(sx: float, sz: float) -> void :
	var both: = _rng.randf() < 0.7
	var first_x: = _rng.randf() < 0.5
	for k in 2:
		var along_x: = (k == 0) == first_x
		if k == 1 and not both:
			continue
		_row(sx, sz, along_x)



func _row(sx: float, sz: float, along_x: bool) -> void :

	var u: = Vector2( - sz, 0.0) if along_x else Vector2(0.0, sx)
	var out: = Vector2( - u.y, u.x)
	var s_run: = sx if along_x else sz
	var edge: = absf((_r.end.x if sx > 0.0 else _r.position.x) - _c.x) if along_x\
	else absf((_r.end.y if sz > 0.0 else _r.position.y) - _c.y)
	var lim: = edge - EDGE_IN


	var t: = sqrt(FLAG_CLEAR * FLAG_CLEAR - 0.49) + 0.15 + _rng.randf_range(0.0, 1.2)
	var n: = 0
	while t < lim - 2.6:
		var seed_v: = _rng.randi()
		var wd: = _stall_size(seed_v)
		var w: = wd.x
		var d: = wd.y
		if t + w > lim:
			break
		var mid: = t + w * 0.5
		var at: = _c + (Vector2(s_run * mid, sz * ROW_OFF) if along_x else Vector2(sx * ROW_OFF, s_run * mid))

		var foot: = _rect_on(at, u, w + 0.2, d + 1.4, - out * 0.55)
		var miss: = _rng.randf() < ROW_MISS
		if not miss and _free(foot, 0.0):
			var before: = arena.boxes.size()
			dv._stall(at, u, seed_v)
			if arena.boxes.size() > before:
				boxes.append(before)
			stalls += 1
			n += 1
			_mark("stall", at)

			if _rng.randf() < STOCK_SHARE:
				_stock_behind(at, u, out, w, d)
			_take(foot, 0.0)
		elif miss and _rng.randf() < 0.4:

			var ca: = at - out * 1.3
			_cart(ca, atan2(u.x, u.y) + (PI if _rng.randf() < 0.5 else 0.0) + _rng.randf_range(-0.3, 0.3))
		t += w + (_rng.randf_range(ROW_WAY_W.x, ROW_WAY_W.y) if _rng.randf() < ROW_WAY
			else _rng.randf_range(ROW_GAP.x, ROW_GAP.y))



static func _stall_size(seed_v: int) -> Vector2:
	var r: = RandomNumberGenerator.new()
	r.seed = seed_v
	var w: = r.randf_range(3.0, 4.0)
	return Vector2(w, r.randf_range(2.4, 3.0))



func _stock_behind(at: Vector2, u: Vector2, out: Vector2, w: float, d: float) -> void :
	var along: = u.normalized()
	var slide: = along * _rng.randf_range( - w * 0.25, w * 0.25)

	var back: = maxf(0.4 + 0.95, d * 0.5 + 0.12)
	if _rng.randf() < 0.62:
		var nu: = _rng.randi_range(2, 4)
		var nv: = _rng.randi_range(1, 2)
		var high: = _rng.randf() < STOCK_HIGH
		var plastic: = _rng.randf() < 0.5
		var size: = _stack_size(along, nu, nv, plastic)
		var deep: = size.y if along.x != 0.0 else size.x
		var c: = at + slide - out * (back + deep * 0.5)
		var r: = Rect2(c - size * 0.5, size)
		if _free(r, 0.35) and _inside(r):
			_stack(c, along, nu, nv, 6 if high else 3, plastic)
			_take(r, 0.4)
	else:
		var n: = _rng.randi_range(3, 4)
		var size: = _sacks_size(along, n)
		var deep: = size.y if along.x != 0.0 else size.x
		var c: = at + slide - out * (back + deep * 0.5)
		var r: = Rect2(c - size * 0.5, size)
		if _free(r, 0.35) and _inside(r):
			_sacks(c, along, n)
			_take(r, 0.4)





func _ground(sx: float, sz: float) -> Rect2:
	var x0: = _c.x + sx * INNER
	var x1: = (_r.end.x if sx > 0.0 else _r.position.x) - sx * EDGE_IN
	var z0: = _c.y + sz * INNER
	var z1: = (_r.end.y if sz > 0.0 else _r.position.y) - sz * EDGE_IN
	return Rect2(minf(x0, x1), minf(z0, z1), absf(x1 - x0), absf(z1 - z0))



func _tents_quarter(sx: float, sz: float) -> void :
	var g: = _ground(sx, sz)
	var n: = 2 if _rng.randf() < 0.55 else 1
	for i in n:
		var big: = i == 0
		var L: = _rng.randf_range(6.0, 7.2) if big else _rng.randf_range(4.8, 5.6)
		var D: = _rng.randf_range(4.0, 4.6) if big else _rng.randf_range(3.6, 4.0)
		var along_x: = g.size.x >= g.size.y if big else _rng.randf() < 0.5
		var along: = Vector2(1, 0) if along_x else Vector2(0, 1)

		var to_path: = - sz if along_x else - sx
		var mouth: = to_path if _rng.randf() < 0.75 else - to_path
		var size: = Vector2(L, D) if along_x else Vector2(D, L)
		var at: = _find(g, size + Vector2(LANE, LANE) * 2.0, 40)
		if at == Vector2.INF:
			continue
		_tent(at, along, L, D, mouth)
		var r: = Rect2(at - size * 0.5, size)
		_taken.append(r.grow(0.3))
		_mark("tent", at)

		if _rng.randf() < 0.7:
			var end_s: = 1.0 if _rng.randf() < 0.5 else -1.0
			var perp: = Vector2(along.y, along.x)
			if _rng.randf() < 0.6:
				var nu: = _rng.randi_range(2, 3)
				var ssz: = _stack_size(perp, nu, 2, false)
				var e: = at + along * end_s * (L * 0.5 + 0.6 + (ssz.x if along.x != 0.0 else ssz.y) * 0.5)
				var rr: = Rect2(e - ssz * 0.5, ssz)
				if _free(rr, 0.15) and _inside(rr):
					_stack(e, perp, nu, 2, 6 if _rng.randf() < 0.55 else 3, _rng.randf() < 0.3)
					_take(rr, 0.4)
			else:
				var ssz2: = _sacks_size(perp, 3)
				var e2: = at + along * end_s * (L * 0.5 + 0.6 + (ssz2.x if along.x != 0.0 else ssz2.y) * 0.5)
				var rr2: = Rect2(e2 - ssz2 * 0.5, ssz2)
				if _free(rr2, 0.15) and _inside(rr2):
					_sacks(e2, perp, 3)
					_take(rr2, 0.4)
		_take(r, LANE)
	if _rng.randf() < 0.6:
		var ca: = _find(g, Vector2(2.6, 2.6) + Vector2(LANE, LANE), 30)
		if ca != Vector2.INF:
			_cart(ca, _rng.randf() * TAU)



func _yard_quarter(sx: float, sz: float) -> void :
	var g: = _ground(sx, sz)

	var n: = _rng.randi_range(2, 3)
	var base: = _find(g, Vector2(7.0, 5.0), 40)
	if base != Vector2.INF:
		var near: = Rect2(base - Vector2(4.5, 4.5), Vector2(9.0, 9.0)).intersection(g)
		for i in n:
			var along: = Vector2(1, 0) if _rng.randf() < 0.5 else Vector2(0, 1)
			var nu: = _rng.randi_range(2, 4)
			var high: = i < 2 or _rng.randf() < 0.35
			var plastic: = _rng.randf() < 0.55
			var size: = _stack_size(along, nu, 2, plastic)

			var c: = base if i == 0 else _find(near, size + Vector2(LANE, LANE) * 2.0, 25)
			if c == Vector2.INF:
				continue
			var r: = Rect2(c - size * 0.5, size)
			if _free(r, 0.0) and _inside(r):
				_stack(c, along, nu, 2, 6 if high else 3, plastic)
				_take(r, LANE)
	for i in _rng.randi_range(1, 2):
		var nn: = _rng.randi_range(3, 5)
		var along2: = Vector2(1, 0) if _rng.randf() < 0.5 else Vector2(0, 1)
		var size2: = _sacks_size(along2, nn)
		var at2: = _find(g, size2 + Vector2(LANE, LANE) * 2.0, 30)
		if at2 != Vector2.INF:
			_sacks(at2, along2, nn)
			_take(Rect2(at2 - size2 * 0.5, size2), LANE)
	for i in _rng.randi_range(1, 2):
		var s: = _rng.randf_range(2.6, 3.1)
		var at3: = _find(g, Vector2(s, s) + Vector2(LANE, LANE), 30)
		if at3 != Vector2.INF:
			_parasol(at3, s, false)
	if _rng.randf() < 0.5:
		var ca: = _find(g, Vector2(2.6, 2.6) + Vector2(LANE, LANE), 30)
		if ca != Vector2.INF:
			_cart(ca, _rng.randf() * TAU)
	var dr: = _find(g, Vector2(1.6, 1.6) + Vector2(LANE, LANE), 20)
	if dr != Vector2.INF:
		_drums(dr)



func _carpets_quarter(sx: float, sz: float) -> void :
	var g: = _ground(sx, sz)
	var along_x: = _rng.randf() < 0.5
	var along: = Vector2(1, 0) if along_x else Vector2(0, 1)
	var n: = _rng.randi_range(3, 4)
	var len: = float(n) * 1.45 + 0.4

	var face: = Vector2(0, - sz) if along_x else Vector2( - sx, 0)
	var size: = Vector2(len, 0.6) if along_x else Vector2(0.6, len)
	var room: = Vector2(len, 4.2) if along_x else Vector2(4.2, len)
	var at: = _find(g, room + Vector2(LANE, LANE), 40)
	if at != Vector2.INF:

		var rail: = at - face * (2.1 - 0.3)
		_rug_rail(rail, along, face, n)
		_take(Rect2(at - room * 0.5, room), LANE * 0.5)
		for k in _rng.randi_range(2, 3):
			var rl: = _rng.randf_range(1.9, 2.6)
			var rw: = _rng.randf_range(1.2, 1.6)
			var ra: = rail + face * _rng.randf_range(1.6, 2.8) + along * _rng.randf_range( - len * 0.35, len * 0.35)
			_rug(ra, face if _rng.randf() < 0.6 else along, rl, rw, k)
	var s: = _rng.randf_range(2.7, 3.1)
	var tea: = _find(g, Vector2(s, s) + Vector2(LANE, LANE) * 1.6, 30)
	if tea != Vector2.INF:
		_parasol(tea, s, true)
	if _rng.randf() < 0.6:
		var nn: = _rng.randi_range(3, 4)
		var a2: = Vector2(1, 0) if _rng.randf() < 0.5 else Vector2(0, 1)
		var ss: = _sacks_size(a2, nn)
		var p: = _find(g, ss + Vector2(LANE, LANE) * 2.0, 30)
		if p != Vector2.INF:
			_sacks(p, a2, nn)
			_take(Rect2(p - ss * 0.5, ss), LANE)
	elif _rng.randf() < 0.6:
		var nu: = _rng.randi_range(2, 3)
		var a3: = Vector2(1, 0) if _rng.randf() < 0.5 else Vector2(0, 1)
		var sz3: = _stack_size(a3, nu, 2, true)
		var p3: = _find(g, sz3 + Vector2(LANE, LANE) * 2.0, 30)
		if p3 != Vector2.INF:
			_stack(p3, a3, nu, 2, 3, true)
			_take(Rect2(p3 - sz3 * 0.5, sz3), LANE)





static func _rect_on(at: Vector2, u: Vector2, w: float, d: float, shift: = Vector2.ZERO) -> Rect2:
	var sz: = Vector2(w, d) if u.x != 0.0 else Vector2(d, w)
	return Rect2(at + shift - sz * 0.5, sz)



func _free(r: Rect2, pad: float, also: Array = []) -> bool:
	var g: = r.grow(pad)
	for t: Rect2 in _taken:
		if t.intersects(g):
			return false
	for t2: Rect2 in also:
		if t2.intersects(g):
			return false
	return _clear_of_flag(r)


func _clear_of_flag(r: Rect2) -> bool:

	var p: = Vector2(clampf(_c.x, r.position.x, r.end.x), clampf(_c.y, r.position.y, r.end.y))
	return p.distance_to(_c) >= FLAG_CLEAR



func _inside(r: Rect2) -> bool:
	if not _r.grow( - EDGE_IN).encloses(r):
		return false
	var hw: = VillagePlan.PARK_PATH_W * 0.5 + PATH_OFF
	if Rect2(_r.position.x, _c.y - hw, _r.size.x, hw * 2.0).intersects(r):
		return false
	if Rect2(_c.x - hw, _r.position.y, hw * 2.0, _r.size.y).intersects(r):
		return false
	return true



func _find(g: Rect2, size: Vector2, tries: int) -> Vector2:
	if g.size.x < size.x or g.size.y < size.y:
		return Vector2.INF
	for k in tries:
		var at: = g.position + size * 0.5 + Vector2(_rng.randf() * (g.size.x - size.x), _rng.randf() * (g.size.y - size.y))
		var r: = Rect2(at - size * 0.5, size)
		if _free(r, 0.0) and _inside(r):
			return at
	return Vector2.INF



func _take(r: Rect2, pad: float) -> void :
	_taken.append(r.grow(pad))
	footprint.append(r)


func _mark(kind: String, at: Vector2) -> void :
	if not _first.has(kind):
		_first[kind] = at



func first(kind: String) -> Variant:
	return _first.get(kind)



func blast_target() -> Variant:
	for f: Dictionary in _falls:
		if String(f.kind) == "stack":
			return f.anchor
	return _falls[0].anchor if not _falls.is_empty() else null



func _register(at: Vector2, size: Vector3) -> int:
	var id: = arena.add_box(Vector3(at.x, 0.0, at.y), size, null, {"dress": false, "fixed": true})
	if id >= 0:
		boxes.append(id)
	return id



func _falls_with(kind: String, box: int, anchor: Vector2) -> void :
	_falls.append({"box": box, "anchor": anchor, "kind": kind, "down": false})







func blast(at: Vector3, radius: float, power: float, _ramming: bool, out: Array) -> void :
	if _falls.is_empty() or radius <= 0.0 or not _r.grow(radius).has_point(Vector2(at.x, at.z)):
		return
	var field: DestructionField = arena.skin.destruction if arena != null and arena.skin != null else null
	if field == null:
		return
	for f: Dictionary in _falls:
		if bool(f.down):
			continue
		if field.stamp_at(f.anchor as Vector2, at, radius, power) <= TEAR_AT:
			continue
		f.down = true
		fallen += 1
		var id: = int(f.box)
		if id >= 0:
			var rect: Rect2 = arena.remove_box(id)
			if rect.size.x > 0.0:
				out.append({"box": id, "rect": rect})
		if UserArgs.args.has("--parklog"):
			print("[market] %s down at %.1f, %.1f (box %d)" % [f.kind, (f.anchor as Vector2).x, 
				(f.anchor as Vector2).y, id])



func standing() -> int:
	var n: = 0
	for f: Dictionary in _falls:
		if not bool(f.down):
			n += 1
	return n


func falls() -> Array[Dictionary]:
	return _falls


func summary() -> String:
	var names: = []
	for t: int in themes:
		names.append(["tents", "yard", "carpets"][t])
	return "market: %d stalls, %d tents, %d parasols, %d carts, %d stacks (%d head high), %d heaps of sacks, %d rugs, %d rails, %d chairs; quarters %s; %d of %d brought down; boxes %s" % [
		stalls, tents, parasols, carts, stacks, high_stacks, sacks, rugs, rails, chairs, ",".join(names), fallen, 
		_falls.size(), print_boxes()]



func print_boxes() -> String:
	if arena == null:
		return "none"
	var hv: = 0
	for id in boxes:
		var b: Dictionary = arena.boxes[id]
		hv = hash([hv, id, Vector3i((b.center as Vector3) * 20.0), Vector3i((b.size as Vector3) * 20.0), bool(b.dead)])
	return "%d #%08x" % [boxes.size(), hv & 4294967295]





static func _stack_size(along: Vector2, nu: int, nv: int, plastic: bool) -> Vector2:
	var cu: = (0.56 if plastic else 0.6) + 0.03
	var cv: = (0.38 if plastic else 0.42) + 0.03
	var a: = float(nu) * cu
	var b: = float(nv) * cv
	return Vector2(a, b) if along.x != 0.0 else Vector2(b, a)





func _stack(at: Vector2, along: Vector2, nu: int, nv: int, nh: int, plastic: bool) -> void :
	var cs: = Vector3(0.56 if plastic else 0.6, 0.3 if plastic else 0.32, 0.38 if plastic else 0.42)
	var size: = _stack_size(along, nu, nv, plastic)
	var h: = float(nh) * cs.y
	var box: = _register(at, Vector3(size.x - 0.04, h, size.y - 0.04))
	if box < 0:
		return
	stacks += 1
	if h > Arena.HIGH_AT:
		high_stacks += 1
	_mark("stack", at)
	var st: = dv._tool(dv._cloth, at, true)
	var anchor: = Color(at.x, at.y, 0.0, 0.0)
	var base_col: Color = CRATE_PLASTIC[_rng.randi() % CRATE_PLASTIC.size()] if plastic else CRATE_WOOD
	var across: = Vector2(along.y, along.x)
	for k in nh:
		for i in nu:
			for j in nv:


				if k == nh - 1 and nh > 1 and _rng.randf() < 0.28:
					continue
				var p: = at + along * ((float(i) - float(nu - 1) * 0.5) * (cs.x + 0.03))\
				+ across * ((float(j) - float(nv - 1) * 0.5) * (cs.z + 0.03))\
				+ Vector2(_rng.randf_range(-0.012, 0.012), _rng.randf_range(-0.012, 0.012))
				var col: = base_col * _rng.randf_range(0.86, 1.08)
				if plastic and _rng.randf() < 0.12:
					col = CRATE_PLASTIC[_rng.randi() % CRATE_PLASTIC.size()]
				col.a = 1.0
				var s: = Vector3(cs.x, cs.y - 0.01, cs.z) if along.x != 0.0 else Vector3(cs.z, cs.y - 0.01, cs.x)

				var full: = (k == nh - 1 or nh == 1) and _rng.randf() < 0.45
				_crate(st, Vector3(p.x, float(k) * cs.y, p.y), s, col, anchor, not plastic, not full)
				if full:
					var g: = Vector3(s.x - 0.1, 0.06, s.z - 0.1)
					var gc: Color = DesertVillages.GOODS_COLS[_rng.randi() % DesertVillages.GOODS_COLS.size()]
					DesertVillages._goods_box(st, Vector3(p.x, float(k + 1) * cs.y - 0.06 + g.y * 0.5, p.y), g, 
						gc * _rng.randf_range(0.82, 0.98), anchor)
	_falls_with("stack", box, at)



const SACK_H: = 0.33
const SACK_STEP: = 0.28





static func _crate(st: SurfaceTool, foot: Vector3, s: Vector3, col: Color, anchor: Color, wood: bool, 
		dark: bool) -> void :
	var h: = s * 0.5
	var bands: Array = [[0.0, 0.28, 0.96], [0.28, 0.38, 0.62], [0.38, 0.66, 1.0], [0.66, 0.76, 0.62], 
		[0.76, 1.0, 1.04]] if wood else [[0.0, 0.16, 0.86], [0.16, 0.74, 0.68], [0.74, 1.0, 1.05]]
	var sides: = [[Vector3.RIGHT, Vector3(h.x, 0, - h.z), Vector3(h.x, 0, h.z)], 
		[Vector3.LEFT, Vector3( - h.x, 0, h.z), Vector3( - h.x, 0, - h.z)], 
		[Vector3.BACK, Vector3(h.x, 0, h.z), Vector3( - h.x, 0, h.z)], 
		[Vector3.FORWARD, Vector3( - h.x, 0, - h.z), Vector3(h.x, 0, - h.z)]]
	for sd: Array in sides:
		var nrm: Vector3 = sd[0]
		var a0: Vector3 = foot + (sd[1] as Vector3)
		var a1: Vector3 = foot + (sd[2] as Vector3)
		for b: Array in bands:
			var y0: = float(b[0]) * s.y
			var y1: = float(b[1]) * s.y
			var c: = col * float(b[2])
			c.a = 0.0
			_cquad_n(st, a0 + Vector3(0, y0, 0), a1 + Vector3(0, y0, 0), a1 + Vector3(0, y1, 0), a0 + Vector3(0, y1, 0), 
				c, anchor, nrm)

	var y: = foot.y + s.y
	var rim: = 0.035
	var lip: = col * 1.08
	lip.a = 0.0
	var inner: = col * (0.4 if dark else 0.7)
	inner.a = 0.0
	var o: = Vector3(foot.x, y, foot.z)
	var xs: = [ - h.x, - h.x + rim, h.x - rim, h.x]
	var zs: = [ - h.z, - h.z + rim, h.z - rim, h.z]
	for i in 3:
		for j in 3:
			var c2: = inner if i == 1 and j == 1 else lip
			_cquad_n(st, o + Vector3(xs[i], 0, zs[j]), o + Vector3(xs[i + 1], 0, zs[j]), o + Vector3(xs[i + 1], 0, zs[j + 1]), 
				o + Vector3(xs[i], 0, zs[j + 1]), c2, anchor, Vector3.UP)



static func _sacks_size(along: Vector2, n: int) -> Vector2:
	var a: = float(n) * 0.52 + 0.1
	return Vector2(a, 0.95) if along.x != 0.0 else Vector2(0.95, a)




func _sacks(at: Vector2, along: Vector2, n: int) -> void :
	var size: = _sacks_size(along, n)

	var courses: = 3 if n >= 3 else 2
	var h: = SACK_H + float(courses - 1) * SACK_STEP + 0.06
	var box: = _register(at, Vector3(size.x - 0.06, h, size.y - 0.06))
	if box < 0:
		return
	sacks += 1
	_mark("sacks", at)
	var st: = dv._tool(dv._cloth, at, true)
	var anchor: = Color(at.x, at.y, 0.0, 0.0)
	var col0: Color = SACK_COLS[_rng.randi() % SACK_COLS.size()]
	var yaw: = atan2(along.x, along.y) + PI * 0.5
	for k in courses:
		var m: = n - k
		for i in m:
			var p: = at + along * ((float(i) - float(m - 1) * 0.5) * 0.52)\
			+ Vector2(_rng.randf_range(-0.05, 0.05), _rng.randf_range(-0.05, 0.05))
			var col: Color = col0 if _rng.randf() < 0.75 else SACK_COLS[_rng.randi() % SACK_COLS.size()]
			col = col * _rng.randf_range(0.88, 1.08)
			_pillow(st, Vector3(p.x, float(k) * SACK_STEP, p.y), Vector3(0.5, SACK_H, 0.86), 
				yaw + _rng.randf_range(-0.12, 0.12), col, anchor)
	_falls_with("sacks", box, at)




static func _pillow(st: SurfaceTool, foot: Vector3, s: Vector3, yaw: float, col: Color, anchor: Color) -> void :
	var b: = Basis(Vector3.UP, yaw)
	var hx: = s.x * 0.5
	var hz: = s.z * 0.5
	var h: = s.y

	var lo: = [Vector3( - hx * 0.9, 0.0, - hz * 0.92), Vector3(hx * 0.9, 0.0, - hz * 0.92), 
		Vector3(hx * 0.9, 0.0, hz * 0.92), Vector3( - hx * 0.9, 0.0, hz * 0.92)]
	var mid: = [Vector3( - hx, h * 0.5, - hz), Vector3(hx, h * 0.5, - hz), Vector3(hx, h * 0.5, hz), Vector3( - hx, h * 0.5, hz)]
	var top: = [Vector3( - hx * 0.6, h * 0.92, - hz * 0.8), Vector3(hx * 0.6, h * 0.92, - hz * 0.8), 
		Vector3(hx * 0.6, h * 0.92, hz * 0.8), Vector3( - hx * 0.6, h * 0.92, hz * 0.8)]
	var ridge: = [Vector3(0.0, h * 1.08, - hz * 0.72), Vector3(0.0, h * 1.08, hz * 0.72)]
	var c: = col
	c.a = 0.0
	var out: = func(v: Vector3) -> Vector3:
		return foot + b * v
	var inside: = foot + Vector3(0.0, h * 0.5, 0.0)
	var c_lo: = c * 0.72
	var c_top: = c * 1.05
	var c_ridge: = c * 1.1

	for i in 4:
		var j: = (i + 1) % 4
		_cquad_in(st, out.call(lo[i]), out.call(lo[j]), out.call(mid[j]), out.call(mid[i]), c, anchor, inside, 
			[c_lo, c_lo, c, c])
		_cquad_in(st, out.call(mid[i]), out.call(mid[j]), out.call(top[j]), out.call(top[i]), c, anchor, inside, 
			[c, c, c_top, c_top])

	_cquad_in(st, out.call(top[0]), out.call(top[3]), out.call(ridge[1]), out.call(ridge[0]), c, anchor, inside, 
		[c_top, c_top, c_ridge, c_ridge])
	_cquad_in(st, out.call(top[2]), out.call(top[1]), out.call(ridge[0]), out.call(ridge[1]), c, anchor, inside, 
		[c_top, c_top, c_ridge, c_ridge])
	_ctri_auto(st, out.call(top[1]), out.call(top[0]), out.call(ridge[0]), c, anchor, inside)
	_ctri_auto(st, out.call(top[3]), out.call(top[2]), out.call(ridge[1]), c, anchor, inside)




func _goods_table(at: Vector2, along: Vector2, w: float, d: float, h: float) -> void :
	var size: = Vector3(w, h, d) if along.x != 0.0 else Vector3(d, h, w)
	if _register(at, Vector3(size.x, h + 0.12, size.z)) < 0:
		return
	dv._wood_box(Vector3(at.x, h - 0.04, at.y), Vector3(size.x, 0.06, size.z))
	for s: float in [-0.4, 0.4]:
		var leg: = at + along * (w * s)
		var ls: = Vector3(0.06, h - 0.07, d * 0.85) if along.x != 0.0 else Vector3(d * 0.85, h - 0.07, 0.06)
		dv._wood_box(Vector3(leg.x, (h - 0.07) * 0.5, leg.y), ls)
	var st: = dv._tool(dv._cloth, at, true)
	var anchor: = Color(at.x, at.y, 0.0, 0.0)
	var n: = _rng.randi_range(2, 4)
	for i in n:
		var t: = (float(i) + 0.5) / float(n) - 0.5
		var p: = at + along * (t * w * 0.8)
		var gs: = Vector3(_rng.randf_range(0.34, 0.5), _rng.randf_range(0.12, 0.24), _rng.randf_range(0.3, 0.42))
		if along.x == 0.0:
			gs = Vector3(gs.z, gs.y, gs.x)
		DesertVillages._goods_box(st, Vector3(p.x, h - 0.01 + gs.y * 0.5, p.y), gs, 
			DesertVillages.GOODS_COLS[_rng.randi() % DesertVillages.GOODS_COLS.size()] * _rng.randf_range(0.9, 1.08), 
			anchor)






func _tent(at: Vector2, along: Vector2, L: float, D: float, mouth: float) -> void :
	tents += 1
	var across: = Vector2( - along.y, along.x) * mouth
	var he: = _rng.randf_range(2.0, 2.2)
	var hr: = he + _rng.randf_range(0.8, 1.0)
	var col: Color = TENT_COLS[_rng.randi() % TENT_COLS.size()] * _rng.randf_range(0.92, 1.06)
	var stripe: = _rng.randf() < 0.22
	var st: = dv._tool(dv._cloth, at, true)
	var hl: = L * 0.5
	var hd: = D * 0.5
	var p3: = func(p: Vector2, y: float) -> Vector3:
		return Vector3(p.x, y, p.y)
	var r0: Vector3 = p3.call(at - along * hl, hr)
	var r1: Vector3 = p3.call(at + along * hl, hr)
	var f0: Vector3 = p3.call(at - along * hl + across * hd, he)
	var f1: Vector3 = p3.call(at + along * hl + across * hd, he)
	var b0: Vector3 = p3.call(at - along * hl - across * hd, he)
	var b1: Vector3 = p3.call(at + along * hl - across * hd, he)
	var nv: = maxi(8, int(L / 0.45))

	var front_mid: = at + across * (hd * 0.5)
	var back_mid: = at - across * (hd * 0.5)
	var sd: = _rng.randi() & 65535
	_sheet(st, r0, f0, r1, f1, 5, nv, col, 0.16, Vector3(across.x, 1.4, across.y), _anchor(front_mid, stripe), 0, 
		0.035, sd)
	_sheet(st, r0, b0, r1, b1, 5, nv, col, 0.16, Vector3( - across.x, 1.4, - across.y), _anchor(back_mid, stripe), 0, 
		0.035, sd + 1)

	var o: = Vector3(across.x, 0.0, across.y) * 0.03
	_sheet(st, f0 + o, f0 + o + Vector3(0, -0.24, 0), f1 + o, f1 + o + Vector3(0, -0.24, 0), 1, nv, col * 0.94, 
		0.0, Vector3(across.x, 0.0, across.y), _anchor(at + across * hd, stripe), 1, 0.015, sd + 2)

	var wb0: Vector3 = b0 - Vector3(across.x, 0.0, across.y) * 0.05
	var wb1: Vector3 = b1 - Vector3(across.x, 0.0, across.y) * 0.05
	_sheet(st, wb0, Vector3(wb0.x, 0.12, wb0.z), wb1, Vector3(wb1.x, 0.12, wb1.z), 5, nv, col * 0.9, 0.08, 
		Vector3( - across.x, 0.0, - across.y), _anchor(at - across * hd, false), 1, 0.05, sd + 3)

	var ends: = 0
	for e: float in [-1.0, 1.0]:
		if _rng.randf() >= (0.55 if ends == 0 else 0.25):
			continue
		ends += 1
		var ef: Vector3 = f1 if e > 0.0 else f0
		var eb: Vector3 = b1 if e > 0.0 else b0
		var er: Vector3 = r1 if e > 0.0 else r0
		var o2: = Vector3(along.x, 0.0, along.y) * e * 0.04
		var en: = Vector3(along.x, 0.0, along.y) * e
		var ea: = _anchor(at + along * hl * e, false)
		var ccol: = col * 0.92
		ccol.a = 0.0
		_ctri_n(st, ef + o2, eb + o2, er + o2, ccol, ea, en)
		_sheet(st, ef + o2, Vector3(ef.x, 0.12, ef.z) + o2, eb + o2, Vector3(eb.x, 0.12, eb.z) + o2, 5, 8, col * 0.9, 
			0.06, en, ea, 1, 0.045, sd + 4 + ends)

	var poles: Array[Vector2] = [at - along * hl + across * hd, at + along * hl + across * hd, 
		at - along * hl - across * hd, at + along * hl - across * hd]
	if L > 5.6:
		poles.append(at + across * hd)
		poles.append(at - across * hd)
	for p: Vector2 in poles:
		dv._wood_box(Vector3(p.x, he * 0.5, p.y), Vector3(0.075, he, 0.075))
	for e2: float in [-1.0, 1.0]:
		var rp: = at + along * hl * e2 * 0.985
		dv._wood_box(Vector3(rp.x, hr * 0.5, rp.y), Vector3(0.08, hr, 0.08))
	var rail: = Vector3(L, 0.06, 0.06) if along.x != 0.0 else Vector3(0.06, 0.06, L)
	dv._wood_box(Vector3(at.x, hr - 0.06, at.y), rail)

	_rug(at + across * 0.1, along, L * 0.62, D * 0.46, 0)
	var sk: = at - across * (hd - 0.62)
	var nsk: = clampi(int(L * 0.5 / 0.52), 2, 5)
	var ssz: = _sacks_size(along, nsk)
	if _free(Rect2(sk - ssz * 0.5, ssz), 0.0):
		_sacks(sk, along, nsk)
	_goods_table(at + across * (hd - 0.55), along, L * 0.42, 0.7, 0.82)





func _parasol(at: Vector2, s: float, tea: bool) -> void :
	parasols += 1
	_mark("parasol", at)
	var st: = dv._tool(dv._cloth, at, true)
	var rim_h: = _rng.randf_range(2.12, 2.3)
	var apex: = Vector3(at.x, rim_h + _rng.randf_range(0.5, 0.62), at.y)
	var col: Color = PARASOL_COLS[_rng.randi() % PARASOL_COLS.size()] * _rng.randf_range(0.92, 1.06)
	var yaw: = _rng.randf_range(-0.25, 0.25)
	var b: = Basis(Vector3.UP, yaw)
	var hs: = s * 0.5
	var corners: Array[Vector3] = []
	for k in 4:
		var v: Vector3 = [Vector3( - hs, 0, - hs), Vector3(hs, 0, - hs), Vector3(hs, 0, hs), Vector3( - hs, 0, hs)][k]
		corners.append(Vector3(at.x, rim_h, at.y) + b * v)
	var anchor: = _anchor(at, _rng.randf() < 0.2)
	var R: = 4
	var W: = 6
	var sd: = _rng.randi() & 65535
	for k in 4:
		var c0: = corners[k]
		var c1: = corners[(k + 1) % 4]
		var face: = (c0 - apex).cross(c1 - apex).normalized()
		if face.y < 0.0:
			face = - face

		var pos: = []
		for i in R + 1:
			var row: = []
			var t: = float(i) / float(R)
			for j in W + 1:
				var w: = float(j) / float(W)
				var p: = apex.lerp(c0.lerp(c1, w), t)
				p.y -= 0.14 * sin(PI * w) * pow(t, 1.4) + (_hash01(i + k * 31, j, sd) - 0.5) * 0.012 * t
				row.append(p)
			pos.append(row)
		var pts: = []
		for i in R + 1:
			var row: = []
			var t: = float(i) / float(R)
			for j in W + 1:
				var w: = float(j) / float(W)
				var vn: = face
				if i > 0:
					var du: Vector3 = (pos[mini(i + 1, R)][j] as Vector3) - (pos[i - 1][j] as Vector3)
					var dv: Vector3 = (pos[i][mini(j + 1, W)] as Vector3) - (pos[i][maxi(j - 1, 0)] as Vector3)
					vn = du.cross(dv)
					vn = face if vn.length_squared() < 1e-12 else vn.normalized()
					if vn.dot(face) < 0.0:
						vn = - vn
				var shade: = 1.0 + (_hash01(j, i + k * 31, sd + 3) - 0.5) * 0.08 - sin(PI * w) * t * 0.06
				var cc: = Color(col.r * shade, col.g * shade, col.b * shade)
				row.append([pos[i][j], sin(PI * w) * t * 0.6, Vector2(t * hs * 1.41, w * s), vn, cc])
			pts.append(row)
		for i in R:
			for j in W:
				var q: Array = [pts[i][j], pts[i][j + 1], pts[i + 1][j + 1], pts[i + 1][j]]
				if i == 0:
					_cv_tri(st, q[0], q[2], q[3], col, face, anchor)
				else:
					_cv_tri(st, q[0], q[1], q[2], col, face, anchor)
					_cv_tri(st, q[0], q[2], q[3], col, face, anchor)

		var o: = (((c0 + c1) * 0.5) - Vector3(at.x, rim_h, at.y)).normalized() * 0.01
		for j in W:
			var a0: Vector3 = (pos[R][j] as Vector3) + o
			var a1: Vector3 = (pos[R][j + 1] as Vector3) + o
			_sheet(st, a0, a0 + Vector3(0, -0.16, 0), a1, a1 + Vector3(0, -0.16, 0), 1, 1, col * 0.9, 0.0, 
				Vector3(face.x, 0.0, face.z), anchor, 1)
	dv._wood_box(Vector3(at.x, apex.y * 0.5, at.y), Vector3(0.05, apex.y, 0.05))

	_dark_box(Vector3(at.x, 0.09, at.y), Vector3(0.34, 0.18, 0.34))
	if not tea:
		var along: = Vector2(1, 0) if _rng.randf() < 0.5 else Vector2(0, 1)
		_goods_table(at, along, _rng.randf_range(1.2, 1.6), 0.7, 0.76)

		var pa: = _rng.randf() * TAU
		for i in _rng.randi_range(1, 2):
			var p2: = at + Vector2.from_angle(pa + PI * float(i)) * _rng.randf_range(0.95, 1.1)
			dv._prop([&"crate", &"bucket", &"jerrycan"][_rng.randi() % 3], p2, _rng.randf() * TAU)
		_take(Rect2(at - Vector2(hs, hs), Vector2(s, s)), LANE * 0.5)
		return

	var tst: = dv._tool(dv._cloth, at, true)
	var tc: = Color(0.4, 0.32, 0.22)
	tc.a = 0.0
	var tt: = at + Vector2(0.48, 0.0)
	DesertVillages._goods_box(tst, Vector3(tt.x, 0.3, tt.y), Vector3(0.6, 0.6, 0.6), tc, anchor)
	DesertVillages._goods_box(tst, Vector3(tt.x, 0.62, tt.y), Vector3(0.36, 0.04, 0.28), 
		Color(0.62, 0.56, 0.38), anchor)

	var n: = _rng.randi_range(3, 4)
	for i in n:
		var a: = lerpf( - PI * 0.62, PI * 0.62, (float(i) + 0.5) / float(n)) + _rng.randf_range(-0.2, 0.2)
		var cp: = tt + Vector2.from_angle(a) * _rng.randf_range(0.82, 1.0)
		_chair(cp, atan2(tt.x - cp.x, tt.y - cp.y) + _rng.randf_range(-0.4, 0.4), 
			CHAIR_COLS[_rng.randi() % CHAIR_COLS.size()], anchor)
	_take(Rect2(at - Vector2(hs, hs), Vector2(s, s)), LANE * 0.5)



func _chair(at: Vector2, yaw: float, col: Color, anchor: Color) -> void :
	chairs += 1
	var st: = dv._tool(dv._cloth, at, true)
	var b: = Basis(Vector3.UP, yaw)
	var o: = Vector3(at.x, 0.0, at.y)
	var c: = col
	c.a = 0.0
	_obox_cloth(st, Transform3D(b, o + b * Vector3(0, 0.44, 0)), Vector3(0.44, 0.04, 0.42), c, anchor)
	_obox_cloth(st, Transform3D(b * Basis(Vector3.RIGHT, -0.18), o + b * Vector3(0, 0.66, -0.2)), 
		Vector3(0.42, 0.42, 0.035), c, anchor)
	for lx: float in [-0.19, 0.19]:
		for lz: float in [-0.18, 0.18]:
			_obox_cloth(st, Transform3D(b, o + b * Vector3(lx, 0.21, lz)), Vector3(0.035, 0.42, 0.035), c, anchor)




func _cart(at: Vector2, yaw: float) -> void :
	var b: = Basis(Vector3.UP, yaw)

	var ex: = absf(b.x.x) * 0.55 + absf(b.z.x) * 0.85
	var ez: = absf(b.x.z) * 0.55 + absf(b.z.z) * 0.85

	var reach: = Rect2(at - Vector2(ex, ez), Vector2(ex, ez) * 2.0).expand(at + Vector2(b.z.x, b.z.z) * 1.9)
	if not (_free(reach, 0.2) and _inside(reach)):
		return
	if _register(at, Vector3(ex * 2.0, 0.95, ez * 2.0)) < 0:
		return
	carts += 1
	_mark("cart", at)
	_take(reach, 0.6)
	var o: = Vector3(at.x, 0.0, at.y)
	var wst: = dv._tool(dv._wood, at)
	var xf: = func(v: Vector3) -> Transform3D:
		return Transform3D(b, o + b * v)

	_obox_wood(wst, xf.call(Vector3(0, 0.58, 0)), Vector3(1.0, 0.06, 1.62))
	for sx: float in [-0.48, 0.48]:
		_obox_wood(wst, xf.call(Vector3(sx, 0.7, 0)), Vector3(0.04, 0.18, 1.62))
	_obox_wood(wst, xf.call(Vector3(0, 0.7, -0.765)), Vector3(0.88, 0.18, 0.04))

	for hx: float in [-0.42, 0.42]:
		_obox_wood(wst, xf.call(Vector3(hx, 0.6, 1.25)), Vector3(0.05, 0.05, 1.0))
	_obox_wood(wst, xf.call(Vector3(0, 0.27, 0.62)), Vector3(0.06, 0.54, 0.06))

	for wx: float in [-0.56, 0.56]:
		_wheel(wst, o + b * Vector3(wx, 0.34, -0.1), b.x, 0.34, 0.06)
	_obox_wood(wst, xf.call(Vector3(0, 0.34, -0.1)), Vector3(1.16, 0.05, 0.05))

	var st: = dv._tool(dv._cloth, at, true)
	var anchor: = Color(at.x, at.y, 0.0, 0.0)
	if _rng.randf() < 0.45:
		var c0: Color = SACK_COLS[_rng.randi() % SACK_COLS.size()]
		for i in 3:
			_pillow(st, o + b * Vector3((float(i) - 1.0) * 0.3, 0.61, _rng.randf_range(-0.2, 0.2)), 
				Vector3(0.5, 0.26, 0.82), yaw + _rng.randf_range(-0.2, 0.2), c0 * _rng.randf_range(0.9, 1.06), anchor)
	else:
		for i in _rng.randi_range(3, 5):
			var gp: = o + b * Vector3(_rng.randf_range(-0.3, 0.3), 0.61, _rng.randf_range(-0.6, 0.6))
			var gs: = Vector3(_rng.randf_range(0.3, 0.46), _rng.randf_range(0.14, 0.26), _rng.randf_range(0.3, 0.44))
			DesertVillages._goods_box(st, gp + Vector3(0, gs.y * 0.5, 0), gs, 
				DesertVillages.GOODS_COLS[_rng.randi() % DesertVillages.GOODS_COLS.size()] * _rng.randf_range(0.9, 1.06), 
				anchor)




func _drums(at: Vector2) -> void :
	if _register(at, Vector3(1.6, 0.9, 1.6)) < 0:
		return
	_take(Rect2(at - Vector2(0.8, 0.8), Vector2(1.6, 1.6)), LANE)

	var n: = _rng.randi_range(2, 4)
	var a0: = _rng.randf() * TAU
	for i in n:
		var a: = a0 + TAU * float(i) / float(n) + _rng.randf_range(-0.08, 0.08)
		var p: = at + Vector2.from_angle(a) * 0.5
		dv._prop([&"barrel", &"barrel", &"gas_bottle", &"jerrycan"][_rng.randi() % 4], p, _rng.randf() * TAU)




func _rug(at: Vector2, along: Vector2, L: float, W: float, layer: int) -> void :
	rugs += 1
	var st: = dv._tool(dv._cloth, at, true)
	var anchor: = Color(at.x, at.y, 0.0, 0.0)
	var across: = Vector2( - along.y, along.x)
	var y: = 0.022 + float(layer) * 0.014
	var field: Color = RUG_FIELD[_rng.randi() % RUG_FIELD.size()] * _rng.randf_range(0.9, 1.06)
	var border: Color = RUG_BORDER[_rng.randi() % RUG_BORDER.size()] * _rng.randf_range(0.9, 1.06)
	var line: Color = RUG_LINE[_rng.randi() % RUG_LINE.size()] * _rng.randf_range(0.9, 1.06)
	field.a = 0.0
	border.a = 0.0
	line.a = 0.0
	var bw: = minf(0.18, minf(L, W) * 0.12)
	var lw: = 0.05
	var us: = [ - L * 0.5, - L * 0.5 + bw, - L * 0.5 + bw + lw, L * 0.5 - bw - lw, L * 0.5 - bw, L * 0.5]
	var vs: = [ - W * 0.5, - W * 0.5 + bw, - W * 0.5 + bw + lw, W * 0.5 - bw - lw, W * 0.5 - bw, W * 0.5]
	for i in 5:
		for j in 5:
			var ring: = mini(mini(i, 4 - i), mini(j, 4 - j))
			var col: = border if ring == 0 else (line if ring == 1 else field)
			var p: = func(u: float, v: float) -> Vector3:
				var q: = at + along * u + across * v
				return Vector3(q.x, y, q.y)
			_cquad_n(st, p.call(us[i], vs[j]), p.call(us[i + 1], vs[j]), p.call(us[i + 1], vs[j + 1]), 
				p.call(us[i], vs[j + 1]), col, anchor, Vector3.UP)




func _rug_rail(at: Vector2, along: Vector2, face: Vector2, n: int) -> void :
	rails += 1
	_mark("rail", at)
	var len: = float(n) * 1.45 + 0.2
	var bar_h: = 2.2
	for e: float in [-0.5, 0.5]:
		var p: = at + along * len * e
		dv._wood_box(Vector3(p.x, (bar_h + 0.1) * 0.5, p.y), Vector3(0.08, bar_h + 0.1, 0.08))
	var bar: = Vector3(len + 0.1, 0.06, 0.06) if along.x != 0.0 else Vector3(0.06, 0.06, len + 0.1)
	dv._wood_box(Vector3(at.x, bar_h, at.y), bar)
	var st: = dv._tool(dv._cloth, at, true)
	for i in n:
		rugs += 1
		var w: = _rng.randf_range(1.15, 1.35)
		var bottom: = _rng.randf_range(0.18, 0.4)
		var mid: = at + along * ((float(i) - float(n - 1) * 0.5) * 1.45) + face * (0.045 * float(i % 2) - 0.02)
		var anchor: = Color(mid.x, mid.y, 0.0, 0.0)
		var field: Color = RUG_FIELD[_rng.randi() % RUG_FIELD.size()] * _rng.randf_range(0.9, 1.06)
		var border: Color = RUG_BORDER[_rng.randi() % RUG_BORDER.size()] * _rng.randf_range(0.9, 1.06)
		var bw: = 0.13
		var top: = bar_h - 0.03
		var us: = [ - w * 0.5, - w * 0.5 + bw, w * 0.5 - bw, w * 0.5]
		var ys: = [top, top - bw, bottom + bw, bottom]
		var n3: = Vector3(face.x, 0.0, face.y)
		for a in 3:
			for b in 3:
				var col: = field if a == 1 and b == 1 else border

				var s0: = clampf((top - float(ys[b])) / (top - bottom), 0.0, 1.0) * 0.3
				var s1: = clampf((top - float(ys[b + 1])) / (top - bottom), 0.0, 1.0) * 0.3
				var p: = func(u: float, yy: float) -> Vector3:
					var q: = mid + along * u
					return Vector3(q.x, yy, q.y)
				_cquad_slack(st, p.call(us[a], ys[b]), p.call(us[a + 1], ys[b]), p.call(us[a + 1], ys[b + 1]), 
					p.call(us[a], ys[b + 1]), col, [s0, s0, s1, s1], anchor, n3)





static func _anchor(at: Vector2, stripe: bool) -> Color:
	return Color(at.x, at.y, 1.0 if stripe else 0.0, 0.0)






static func _sheet(st: SurfaceTool, p00: Vector3, p10: Vector3, p01: Vector3, p11: Vector3, nu: int, nv: int, 
		col: Color, sag: float, face: Vector3, anchor: Color, mode: int, folds: = 0.0, seed_v: = 0) -> void :
	var n: = (p10 - p00).cross(p01 - p00)
	if n.length_squared() < 1e-08:
		return
	n = n.normalized()
	if n.dot(face) < 0.0:
		n = - n
	var lu: = p00.distance_to(p10)
	var lv: = p00.distance_to(p01)
	var down: = Vector3.DOWN if mode == 0 else - n


	var nf: = maxf(1.0, roundf(lv / 0.85))
	var ph: = float(seed_v % 997) * 0.37
	var pos: = []
	for i in nu + 1:
		var row: = []
		var u: = float(i) / float(nu)
		var reach: = pow(u, 0.6) if mode == 0 else 0.35 + 0.65 * u
		for j in nv + 1:
			var v: = float(j) / float(nv)
			var p: = p00.lerp(p10, u).lerp(p01.lerp(p11, u), v)
			p += down * (sag * sin(PI * u) * sin(PI * v))
			var f: = sin(TAU * v * nf + ph) * sin(PI * v) * folds * reach
			p += n * (f + (_hash01(i, j, seed_v) - 0.5) * folds * 0.6 * reach)
			row.append(p)
		pos.append(row)
	var pts: = []
	for i in nu + 1:
		var row: = []
		var u: = float(i) / float(nu)
		var reach2: = pow(u, 0.6) if mode == 0 else 0.35 + 0.65 * u
		for j in nv + 1:
			var v: = float(j) / float(nv)
			var du: Vector3 = (pos[mini(i + 1, nu)][j] as Vector3) - (pos[maxi(i - 1, 0)][j] as Vector3)
			var dv: Vector3 = (pos[i][mini(j + 1, nv)] as Vector3) - (pos[i][maxi(j - 1, 0)] as Vector3)
			var vn: = du.cross(dv)
			vn = n if vn.length_squared() < 1e-12 else vn.normalized()
			if vn.dot(n) < 0.0:
				vn = - vn

			var trough: = maxf( - sin(TAU * v * nf + ph) * sin(PI * v), 0.0) * reach2 * (0.12 if folds > 0.0 else 0.0)
			var shade: = 1.0 + (_hash01(j, i, seed_v + 7) - 0.5) * 0.1 - trough
			var c: = Color(col.r * shade, col.g * shade, col.b * shade)
			if mode == 1:
				c = c.lerp(DUST, smoothstep(0.55, 1.0, u) * 0.4)
			var slack: = sin(PI * v) * pow(u, 0.7) * 0.9 if mode == 0 else sin(PI * v) * u * 0.3
			row.append([pos[i][j], slack, Vector2(u * lu, v * lv), vn, c])
		pts.append(row)
	for i in nu:
		for j in nv:
			var q: Array = [pts[i][j], pts[i][j + 1], pts[i + 1][j + 1], pts[i + 1][j]]
			_cv_tri(st, q[0], q[1], q[2], col, n, anchor)
			_cv_tri(st, q[0], q[2], q[3], col, n, anchor)



static func _hash01(a: int, b: int, c: int) -> float:
	return float(absi(hash(Vector3i(a, b, c))) % 10007) / 10007.0





static func _cv_tri(st: SurfaceTool, a: Array, b: Array, c: Array, col: Color, n: Vector3, anchor: Color) -> void :
	var pa: Vector3 = a[0]
	var pb: Vector3 = b[0]
	var pc: Vector3 = c[0]
	var order: Array = [a, b, c] if (pb - pa).cross(pc - pa).dot(n) < 0.0 else [a, c, b]
	for e: Array in order:
		var k: Color = e[4] if e.size() > 4 else col
		k.a = float(e[1])
		st.set_color(k)
		st.set_normal(e[3] if e.size() > 3 else n)
		st.set_uv(e[2])
		st.set_custom(0, anchor)
		st.add_vertex(e[0])



static func _cquad_n(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, anchor: Color, 
		n: Vector3) -> void :
	_cquad_slack(st, a, b, c, d, col, [0.0, 0.0, 0.0, 0.0], anchor, n)


static func _cquad_slack(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, slack: Array, 
		anchor: Color, n: Vector3) -> void :
	var uv: = func(p: Vector3) -> Vector2:
		return Vector2(p.x + p.z, p.y + p.x * 0.5)
	var e: = [[a, float(slack[0]), uv.call(a)], [b, float(slack[1]), uv.call(b)], [c, float(slack[2]), uv.call(c)], 
		[d, float(slack[3]), uv.call(d)]]
	_cv_tri(st, e[0], e[1], e[2], col, n, anchor)
	_cv_tri(st, e[0], e[2], e[3], col, n, anchor)



static func _cquad_in(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, anchor: Color, 
		inside: Vector3, cols: Array = []) -> void :
	var n: = (b - a).cross(d - a)
	if n.length_squared() < 1e-10:
		n = (c - b).cross(a - b)
	n = n.normalized()
	if n.dot((a + b + c + d) * 0.25 - inside) < 0.0:
		n = - n
	var k: Array = cols if cols.size() == 4 else [col, col, col, col]
	var e: = [[a, 0.0, Vector2(a.x + a.z, a.y), n, k[0]], [b, 0.0, Vector2(b.x + b.z, b.y), n, k[1]], 
		[c, 0.0, Vector2(c.x + c.z, c.y), n, k[2]], [d, 0.0, Vector2(d.x + d.z, d.y), n, k[3]]]
	_cv_tri(st, e[0], e[1], e[2], col, n, anchor)
	_cv_tri(st, e[0], e[2], e[3], col, n, anchor)



static func _ctri_auto(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, anchor: Color, 
		inside: Vector3) -> void :
	var n: = (b - a).cross(c - a).normalized()
	if n.dot((a + b + c) / 3.0 - inside) < 0.0:
		n = - n
	_cv_tri(st, [a, 0.0, Vector2(a.x + a.z, a.y)], [b, 0.0, Vector2(b.x + b.z, b.y)], 
		[c, 0.0, Vector2(c.x + c.z, c.y)], col, n, anchor)



static func _ctri_n(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, anchor: Color, 
		n: Vector3) -> void :
	_cv_tri(st, [a, 0.0, Vector2(a.x + a.z, a.y)], [b, 0.0, Vector2(b.x + b.z, b.y)], 
		[c, 0.0, Vector2(c.x + c.z, c.y)], col, n, anchor)



static func _obox_cloth(st: SurfaceTool, xf: Transform3D, s: Vector3, col: Color, anchor: Color) -> void :
	var h: = s * 0.5
	for f: Array in _BOX_FACES:
		var nrm: Vector3 = (xf.basis * (f[0] as Vector3)).normalized()
		if (f[0] as Vector3) == Vector3.DOWN:
			continue
		var q: Array = []
		for v: Vector3 in f[1]:
			q.append(xf * (v * h))
		_cv_tri(st, [q[0], 0.0, Vector2.ZERO], [q[1], 0.0, Vector2(s.x, 0)], [q[2], 0.0, Vector2(s.x, s.y)], col, 
			nrm, anchor)
		_cv_tri(st, [q[0], 0.0, Vector2.ZERO], [q[2], 0.0, Vector2(s.x, s.y)], [q[3], 0.0, Vector2(0, s.y)], col, 
			nrm, anchor)



static func _obox_wood(st: SurfaceTool, xf: Transform3D, s: Vector3) -> void :
	var h: = s * 0.5
	for f: Array in _BOX_FACES:
		var nrm: Vector3 = (xf.basis * (f[0] as Vector3)).normalized()
		var q: Array = []
		for v: Vector3 in f[1]:
			q.append(xf * (v * h))
		_wtri(st, q[0], q[1], q[2], nrm)
		_wtri(st, q[0], q[2], q[3], nrm)



const _BOX_FACES: = [
	[Vector3.UP, [Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(1, 1, 1), Vector3(-1, 1, 1)]], 
	[Vector3.DOWN, [Vector3(-1, -1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, -1, -1)]], 
	[Vector3.RIGHT, [Vector3(1, -1, -1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(1, 1, -1)]], 
	[Vector3.LEFT, [Vector3(-1, -1, 1), Vector3(-1, -1, -1), Vector3(-1, 1, -1), Vector3(-1, 1, 1)]], 
	[Vector3.BACK, [Vector3(1, -1, 1), Vector3(-1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1)]], 
	[Vector3.FORWARD, [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1)]], 
]



static func _wtri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void :
	var order: Array = [a, b, c] if (b - a).cross(c - a).dot(n) < 0.0 else [a, c, b]
	for v: Vector3 in order:
		st.set_normal(n)
		st.add_vertex(v)



static func _wheel(st: SurfaceTool, c: Vector3, axis: Vector3, r: float, w: float) -> void :
	var ax: = axis.normalized()
	var u: = Vector3.UP
	var v: = ax.cross(u).normalized()
	const SIDES: = 10
	var ring0: Array[Vector3] = []
	var ring1: Array[Vector3] = []
	for i in SIDES:
		var a: = TAU * float(i) / float(SIDES)
		var p: = c + (u * cos(a) + v * sin(a)) * r
		ring0.append(p - ax * w * 0.5)
		ring1.append(p + ax * w * 0.5)
	for i in SIDES:
		var j: = (i + 1) % SIDES
		var mid: = (ring0[i] + ring0[j]) * 0.5 + ax * w * 0.5
		var n: = (mid - c).normalized()
		_wtri(st, ring0[i], ring0[j], ring1[j], n)
		_wtri(st, ring0[i], ring1[j], ring1[i], n)
		_wtri(st, c - ax * w * 0.5, ring0[j], ring0[i], - ax)
		_wtri(st, c + ax * w * 0.5, ring1[i], ring1[j], ax)



func _dark_box(c: Vector3, s: Vector3) -> void :
	DesertVillages._box_into(dv._tool(dv._dark, Vector2(c.x, c.z)), c, s)
