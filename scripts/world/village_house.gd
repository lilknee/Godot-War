class_name VillageHouse
extends RefCounted








































static var on: bool = not UserArgs.args.has("--oldvillagehouse")


const DOOR_WAY: = preload("res://scripts/ai/door_way.gd")
const KIT: = preload("res://scripts/world/vh_kit.gd")
const VROOF: = preload("res://scripts/world/village_roof.gd")


static var slate_on: bool = UserArgs.args.has("--vhslate")


static var shapes_on: bool = not UserArgs.args.has("--oldhouseshapes")

static var shapes: = {}


static var inner_leaves: bool = UserArgs.args.has("--oldinnerleaves")


const SINGLE: = 1.0
const DOUBLE: = 1.5

const WINDOW: = 1.0
const PANEL: = 1.45



const CORNER_KEEP: = 1.05

const CORNER_KEEP_DOUBLE: = 1.3


const SNAP_SLACK: = 0.26

const WINDOW_KEEP: = 0.45

const INTO: = 0.04

const LEAF_H: = 2.05
const LEAF_T: = 0.045

const STOVE: = Vector3(1.05, 2.25, 1.0)










static var thin_on: bool = not UserArgs.args.has("--oldvillagewalls")
const THICK_OUT: = 0.28
const THICK_IN: = 0.15


const FACE_T: = 0.02
const FACE_OFF: = 0.013
const CAP_OVER: = 0.026



static func thick(outer: bool) -> float:
	if not thin_on:
		return BuildingGen.WALL_T
	return THICK_OUT if outer else THICK_IN



static func inner() -> float:
	return thick(true) - BuildingGen.WALL_T * 0.5


static func half_in() -> float:
	return thick(false) * 0.5








static func corners(wings: Array, c: Vector3, dir: Vector3, length: float) -> Vector2:
	if not thin_on:
		return Vector2.ZERO
	var out: = Vector2.ZERO
	for k in 2:
		var sgn: = -1.0 if k == 0 else 1.0
		var e: = c + dir * (sgn * length * 0.5)
		var on: = Vector2(e.x + dir.x * sgn * 0.12, e.z + dir.z * sgn * 0.12)
		var free: = true

		var back: = Vector2(e.x - dir.x * sgn * 0.3, e.z - dir.z * sgn * 0.3)
		var across: = Vector2(dir.z, dir.x).abs() * 0.3
		var sides: = 0
		for w: Rect2 in wings:
			if w.grow(0.05).has_point(on):
				free = false
				break
			if w.has_point(back + across) or w.has_point(back - across):
				sides += 1 if not (w.has_point(back + across) and w.has_point(back - across)) else 2
		if free and sides == 1:
			out[k] = BuildingGen.WALL_T * 0.5 - (0.0 if absf(dir.x) > 0.5 else thick(true))
	return out





static func wrap(past: Vector2, own: float, back: float) -> Vector2:
	var out: = Vector2.ZERO
	for k in 2:
		if past[k] > 0.0:
			out[k] = own
		elif past[k] < 0.0:
			out[k] = thick(true) + back
	return out




static func inner_framed() -> bool:
	return not (thin_on and load("res://scripts/world/room_house.gd").can())






static func room_gain(wings: Array, r: Rect2, side: int) -> float:
	if not thin_on:
		return 0.0
	var half: = BuildingGen.WALL_T * 0.5
	var at: float = [r.position.y, r.end.y, r.position.x, r.end.x][side]
	var mid: = r.get_center()
	var own: = -1
	for i in wings.size():
		if (wings[i] as Rect2).grow(0.1).has_point(mid):
			own = i
			break
	if own < 0:
		return 0.0
	var w: Rect2 = wings[own]
	var edge: float = [w.position.y, w.end.y, w.position.x, w.end.x][side]
	if absf(edge - at) > half + 0.05:
		return half - half_in()
	for i in own:
		var o: Rect2 = wings[i]
		var oe: float = [o.end.y, o.position.y, o.end.x, o.position.x][side]
		if absf(oe - edge) < 0.05:
			var a0: = maxf(r.position.x, o.position.x) if side < 2 else maxf(r.position.y, o.position.y)
			var a1: = minf(r.end.x, o.end.x) if side < 2 else minf(r.end.y, o.end.y)
			if a1 - a0 > 0.3:
				return 0.0
	return half - inner()



static func floor_rect(gen, r: Rect2) -> Rect2:
	if not thin_on:
		return r.grow(BuildingGen.WALL_T * 0.5 - 0.02)
	var w: Array = gen._b.wings
	return r.grow_individual(room_gain(w, r, 2) + 0.02, room_gain(w, r, 0) + 0.02, room_gain(w, r, 3) + 0.02, room_gain(w, r, 1) + 0.02)




static func gain(gen, r: Rect2, side: int) -> float:
	var g: = room_gain(gen._b.wings, r, side)
	return 0.0 if g <= 0.0 else g + 0.044 - (FACE_OFF + FACE_T * 0.5)



static var made: = 0
static var singles: = 0
static var doubles: = 0
static var snapped: = 0
static var unsnapped: = 0







static func deal(seed_v: int, max_a: float, max_b: float, vside: int) -> Dictionary:
	var r: = RandomNumberGenerator.new()
	r.seed = hash([seed_v, 6126097])
	var w: = snappedf(r.randf_range(6.3, 7.8), 0.1)
	var d: = snappedf(r.randf_range(8.0, 10.0), 0.1)
	var vd: = snappedf(r.randf_range(2.5, 3.0), 0.1)
	var has_v: = r.randf() < 0.9
	var vl_roll: = r.randf()
	var vat_roll: = r.randf()
	var look: = {
		"hip": r.randf() < 0.42, 
		"pitch": r.randf_range(33.0, 40.0), 
		"double": r.randf() < 0.25, 
		"back_door": r.randf() < 0.55, 
		"cross": r.randf_range(0.4, 0.48), 
		"split": r.randf_range(0.44, 0.56), 
		"leaf": r.randi(), 
		"vside": 1 if vside >= 0 else -1, 
	}


	look["slate"] = r.randf() < 0.65 and slate_on


	var wall_roll: = r.randf()
	look["wall"] = _pick_colour(WALL_PAINTS, wall_roll)
	var white_house: bool = (look["wall"] as Color).get_luminance() > 0.8
	look["joinery"] = Color(0.24, 0.45, 0.7) if (white_house and r.randf() < 0.7) else Color(0.93, 0.93, 0.9)
	look["shutters"] = r.randf() < 0.66
	look["shutter"] = SHUTTER_PAINTS[r.randi() % SHUTTER_PAINTS.size()]
	look["veranda"] = VERANDA_PAINTS[r.randi() % VERANDA_PAINTS.size()]


	look["roof"] = VROOF.deal(r.randi())




	var shape_roll: = r.randf()
	if shapes_on:
		var sr: = RandomNumberGenerator.new()
		sr.seed = hash([seed_v, 23198])
		if shape_roll < 0.3:
			w = snappedf(sr.randf_range(9.4, 12.0), 0.1)
			d = snappedf(sr.randf_range(6.4, 7.6), 0.1)
			look["shape"] = "long"
		elif shape_roll < 0.45:
			w = snappedf(sr.randf_range(7.6, 8.8), 0.1)
			d = snappedf(w * sr.randf_range(0.92, 1.08), 0.1)
			look["shape"] = "square"
		elif shape_roll < 0.55:
			w = snappedf(sr.randf_range(5.8, 6.4), 0.1)
			d = snappedf(sr.randf_range(6.8, 8.0), 0.1)
			has_v = false
			look["shape"] = "small"
		else:
			look["shape"] = "gable_on"

	if not has_v or w + vd > max_a:
		vd = 0.0
	w = minf(w, max_a - vd)
	d = minf(d, max_b)
	if w < 5.6 or d < 6.4:
		return {}
	var vl: = 0.0
	var vat: = 0.0
	if vd > 0.0:
		vl = snappedf(clampf(lerpf(3.6, 6.0, vl_roll), 3.0, d - 1.4), 0.1)

		var room: = d - vl
		vat = 0.0 if vat_roll < 0.4 else (snappedf(room * 0.5, 0.1) if vat_roll < 0.78 else room)
		if vl < 3.0:
			vd = 0.0
			vl = 0.0
	look["w"] = w
	look["d"] = d
	look["vd"] = vd
	look["vl"] = vl
	look["vat"] = vat
	var sk: = String(look.get("shape", "gable_on"))
	shapes[sk] = int(shapes.get(sk, 0)) + 1
	return look



const WALL_PAINTS: = [[Color(0.9, 0.89, 0.84), 0.3], [Color(0.38, 0.56, 0.8), 0.2], [Color(0.62, 0.74, 0.86), 0.14], 
	[Color(0.58, 0.72, 0.5), 0.14], [Color(0.86, 0.77, 0.48), 0.12], [Color(0.84, 0.68, 0.64), 0.1]]
const SHUTTER_PAINTS: = [Color(0.12, 0.24, 0.52), Color(0.12, 0.34, 0.24), Color(0.36, 0.22, 0.14), Color(0.2, 0.42, 0.68)]


static func _pick_colour(table: Array, roll: float) -> Color:
	var total: = 0.0
	for e: Array in table:
		total += float(e[1])
	var x: = roll * total
	for e: Array in table:
		x -= float(e[1])
		if x <= 0.0:
			return e[0]
	return (table.back() as Array)[0]








static var hall_on: bool = not UserArgs.args.has("--oldhall")
const HALL_PAINTS: = [Color(0.4, 0.53, 0.4), Color(0.74, 0.63, 0.38), Color(0.4, 0.52, 0.66), Color(0.56, 0.34, 0.27)]


static func deal_hall(seed_v: int, max_a: float, max_b: float) -> Dictionary:
	var look: = deal(seed_v, max_a, max_b, 1)
	if look.is_empty():
		return {}
	var r: = RandomNumberGenerator.new()
	r.seed = hash([seed_v, 18961])
	var w: = snappedf(minf(r.randf_range(13.0, 15.0), max_a), 0.1)
	var d: = snappedf(minf(r.randf_range(8.6, 9.6), max_b), 0.1)
	if w < 9.0 or d < 7.0:
		return {}
	look["w"] = w
	look["d"] = d
	look["vd"] = 0.0
	look["vl"] = 0.0
	look["vat"] = 0.0
	look["hall"] = true
	look["shape"] = "hall"
	look["double"] = true
	look["wall"] = HALL_PAINTS[r.randi() % HALL_PAINTS.size()]
	look["joinery"] = Color(0.93, 0.93, 0.9)
	look["shutters"] = true
	look["roof"] = VROOF.deal_hall(r.randi())
	return look



static func size_ab(look: Dictionary) -> Vector2:
	return Vector2(float(look.w) + float(look.vd), float(look.d))




static func orient(look: Dictionary, a: Vector2, b: Vector2) -> void :
	look["a"] = a
	look["b"] = b






static func _wp(look: Dictionary, u: float, v: float) -> Vector2:
	return (look._om as Vector2) + (look.a as Vector2) * u + (look.b as Vector2) * v


static func _rect(look: Dictionary, u0: float, v0: float, u1: float, v1: float) -> Rect2:
	var p0: = _wp(look, u0, v0)
	var p1: = _wp(look, u1, v1)
	return Rect2(Vector2(minf(p0.x, p1.x), minf(p0.y, p1.y)), (p1 - p0).abs())



static func _origin(r: Rect2, a: Vector2, b: Vector2) -> Vector2:
	var o: = r.position
	if a.x < -0.5 or b.x < -0.5:
		o.x = r.end.x
	if a.y < -0.5 or b.y < -0.5:
		o.y = r.end.y
	return o



static func _along(p: Vector2, dir: Vector3) -> float:
	return p.x if absf(dir.x) > absf(dir.z) else p.y



static func _axis3(v: Vector2) -> Vector3:
	return Vector3(absf(v.x), 0.0, absf(v.y))






static func plan_wings(gen, r: Rect2) -> void :
	var lk: Dictionary = gen.vhouse
	var a: Vector2 = lk.a
	var b: Vector2 = lk.b
	var vd: float = lk.vd
	var vs: int = lk.vside
	var o: = _origin(r, a, b)

	lk["_om"] = o + a * (vd if (vd > 0.0 and vs < 0) else 0.0)
	var w: float = lk.w
	var d: float = lk.d
	var wings: Array[Rect2] = [_rect(lk, 0.0, 0.0, w, d)]
	var hs: = PackedFloat32Array([BuildingGen.WALL_H])
	if vd > 0.0:
		var vat: float = lk.vat
		var vl: float = lk.vl
		var u0: = w if vs > 0 else - vd
		wings.append(_rect(lk, u0, vat, u0 + vd, vat + vl))
		hs.append(BuildingGen.ANNEX_H)
		var flush: = vat < 0.05 or vat + vl > d - 0.05
		gen._b.shape = BuildingGen.Shape.ELL if flush else BuildingGen.Shape.TEE
	else:
		gen._b.shape = BuildingGen.Shape.RECT
	gen._b.wings.assign(wings)
	gen._b.wing_h = hs


	gen._b.set_meta(&"vh_paints", {"joinery": lk.get("joinery", Color.WHITE), 
		"shutter": lk.get("shutter", Color(0.12, 0.24, 0.52)), "veranda": lk.get("veranda", Color(0.9, 0.9, 0.88))})
	gen._b.set_meta(&"vh_shutters", bool(lk.get("shutters", false)))
	gen._b.set_meta(&"vh_back", lk.b)
	made += 1







static func plan(gen, spans: Array) -> void :
	var lk: Dictionary = gen.vhouse
	var arena: Node = gen._arena
	var t: = BuildingGen.WALL_T * 0.5
	var w: float = lk.w
	var d: float = lk.d
	var vd: float = lk.vd
	var vs: int = lk.vside
	var vat: float = lk.vat
	var vl: float = lk.vl
	var a: Vector2 = lk.a
	var b: Vector2 = lk.b

	var vc: = snappedf(t + (d - 2.0 * t) * float(lk.cross), 0.05)
	var split: = w - 2.0 * t >= 5.0
	var uc: = snappedf(t + (w - 2.0 * t) * float(lk.split), 0.05) if split else -1.0

	var k0: = uc if (split and vs > 0) else 0.0
	var k1: = w if ( not split or vs > 0) else uc
	var pl: = {"vc": vc, "uc": uc, "k0": k0, "k1": k1, "doors": []}

	var cross_u: = _place(arena, a, (k0 + k1) * 0.5, k0 + CORNER_KEEP, k1 - CORNER_KEEP, lk, true)
	pl["cross_door"] = cross_u


	if split:
		var stove_end: = d - t - STOVE.x
		var hi_s: = minf(d - CORNER_KEEP, stove_end - SINGLE * 0.5 - TacticalMap.SOLDIER_RADIUS - 0.6)
		pl["stove"] = hi_s >= vc + CORNER_KEEP
		var pv: = 0.0
		if bool(pl.stove):
			pv = _place(arena, b, vc + CORNER_KEEP + 0.2, vc + CORNER_KEEP, hi_s, lk, false)
		else:
			pv = _place(arena, b, vc + (d - vc) * 0.42, vc + CORNER_KEEP, d - CORNER_KEEP, lk, false)
		pl["split_door"] = pv

	if vd > 0.0:
		var lo: = maxf(vat, vc) + CORNER_KEEP
		var hi: = minf(vat + vl, d) - CORNER_KEEP
		if hi < lo:
			lo = vat + CORNER_KEEP
			hi = minf(vat + vl, vc) - CORNER_KEEP
		if hi >= lo:
			pl["party_door"] = _place(arena, b, (lo + hi) * 0.5, lo, hi, lk, false)
	gen._plan = {"long_x": absf(b.x) > 0.5, "cuts": [vc], "gaps": [], "roles": [], "vhouse": true}
	lk["_plan"] = pl


	for sp: Dictionary in spans:
		var n2: = Vector2(sp.n.x, sp.n.z)
		var wing: int = sp.wing
		var dir: Vector3 = sp.dir
		var c_along: float = _along(Vector2(sp.c.x, sp.c.z), dir)
		var half_len: float = float(sp.len) * 0.5
		if n2.dot(a * float(vs)) > 0.5 and ((vd > 0.0 and wing == 1) or (vd <= 0.0 and wing == 0)):
			var wide: bool = bool(lk.double)
			var keep: = CORNER_KEEP_DOUBLE if wide else CORNER_KEEP
			var v_lo: = (vat if vd > 0.0 else vc) + keep
			var v_hi: = (vat + vl if vd > 0.0 else d) - keep

			var want: = lerpf(v_lo, v_hi, 0.3)
			if pl.has("party_door"):
				var pd: float = pl.party_door
				want = v_lo if absf(pd - v_lo) > absf(pd - v_hi) else v_hi
			if v_hi >= v_lo:
				var v: = _place(arena, b, want, v_lo, v_hi, lk, false)
				var at: = _along(_wp(lk, (w + vd * 0.5) if vs > 0 else - vd * 0.5, v), dir) - c_along
				if absf(at) <= half_len - keep + 0.3:
					sp.door = true
					sp["door_at"] = at
					sp["door_w"] = DOUBLE if wide else SINGLE
		elif wing == 0 and n2.dot(b) > 0.5 and bool(lk.back_door) and _back_room(pl, w).y - _back_room(pl, w).x\
		>= 2.0 * CORNER_KEEP:

			var br: = _back_room(pl, w)
			var u: = _place(arena, a, (br.x + br.y) * 0.5, br.x + CORNER_KEEP, br.y - CORNER_KEEP, lk, true)
			var at2: = _along(_wp(lk, u, d), dir) - c_along
			if absf(at2) <= half_len - CORNER_KEEP + 0.3:
				sp.door = true
				sp["door_at"] = at2
				sp["door_w"] = SINGLE
				pl["back_door"] = u




static func _back_room(pl: Dictionary, w: float) -> Vector2:
	var k0: float = pl.k0
	var k1: float = pl.k1
	if not bool(pl.get("stove", false)):
		return Vector2(k0, k1)
	var uc: float = pl.uc
	return Vector2(0.0, uc) if k0 > 0.01 else Vector2(uc, w)





static func _place(arena: Node, axis: Vector2, want: float, lo: float, hi: float, lk: Dictionary, 
		_is_u: = false) -> float:
	var x: = clampf(want, lo, maxf(lo, hi))
	if not DOOR_WAY.on:
		return x

	var base: Vector2 = _wp(lk, 0.0, 0.0)
	var s: = 1.0 if (axis.x + axis.y) > 0.0 else -1.0
	var wb: float = base.x if absf(axis.x) > 0.5 else base.y
	var c: = TacticalMap.CELL
	var best: = INF
	var out: = x

	for slack in [0.001, SNAP_SLACK]:
		for k in range(-3, 4):
			var world: float = DOOR_WAY.snap(arena, wb + s * x + float(k) * c)
			var local: = (world - wb) * s
			if local < lo - slack or local > hi + slack:
				continue
			var dd: = absf(local - x)
			if dd < best:
				best = dd
				out = local
		if best < INF:
			break
	if best < INF:
		snapped += 1
	else:
		unsnapped += 1
	return out




static func pierce(gen, sp: Dictionary) -> void :
	var lk: Dictionary = gen.vhouse
	var pl: Dictionary = lk._plan
	var a: Vector2 = lk.a
	var b: Vector2 = lk.b
	var w: float = lk.w
	var d: float = lk.d
	var vd: float = lk.vd
	var vs: int = lk.vside
	var vc: float = pl.vc
	var uc: float = pl.uc
	var dir: Vector3 = sp.dir
	var n2: = Vector2(sp.n.x, sp.n.z)
	var c_along: float = _along(Vector2(sp.c.x, sp.c.z), dir)
	var length: float = sp.len
	var wing: int = sp.wing
	var openings: = []
	if bool(sp.get("door", false)) and sp.has("door_at"):
		var dw: float = sp.get("door_w", SINGLE)
		openings.append({"at": float(sp.door_at), "w": dw, "door": true})
		if dw > SINGLE + 0.01:
			doubles += 1
		else:
			singles += 1

	var want: Array = []
	if wing == 0:
		if n2.dot( - b) > 0.5:

			var n: = 3 if w >= 6.9 else 2
			for k in n:
				want.append([w * (float(k) + 0.5) / float(n), WINDOW, true])
		elif n2.dot(b) > 0.5:

			if uc > 0.0:
				want.append([uc * 0.5, WINDOW, true])
				want.append([(uc + w) * 0.5, WINDOW, true])
			else:
				want.append([w * 0.5, WINDOW, true])
		else:

			want.append([vc * 0.5, WINDOW, false])
			want.append([(vc + d) * 0.5, WINDOW, false])
	else:

		var vat: float = lk.vat
		var vl: float = lk.vl
		if n2.dot(a * float(vs)) > 0.5:
			var n_p: = maxi(1, int(floor((vl - 0.6) / (PANEL + 0.45))))
			for k in n_p:
				want.append([vat + vl * (float(k) + 0.5) / float(n_p), PANEL, false])
		else:
			var u_mid: = (w + vd * 0.5) if vs > 0 else - vd * 0.5

			want.append([u_mid, KIT.SHORT_PANEL if vd - 1.45 >= KIT.SHORT_PANEL else 0.0, true])
	for q: Array in want:
		var ww: float = q[1]
		if ww < 0.8:
			continue
		var along_u: bool = q[2]
		var p: = Vector2.ZERO
		if along_u:
			p = _wp(lk, float(q[0]), 0.0)
		else:
			p = _wp(lk, 0.0, float(q[0]))
		var at: = _along(p, dir) - c_along

		if absf(at) > length * 0.5 - ww * 0.5 - WINDOW_KEEP - BuildingGen.WALL_T * 0.5:
			continue

		var clash: = false
		if not along_u and wing == 0:
			var wv: = _along(_wp(lk, 0.0, vc), dir) - c_along
			if absf(at - wv) < ww * 0.5 + BuildingGen.WALL_T * 0.5 + WINDOW_KEEP:
				clash = true
		if along_u and wing == 0 and uc > 0.0 and n2.dot(b) > 0.5:
			var wu: = _along(_wp(lk, uc, 0.0), dir) - c_along
			if absf(at - wu) < ww * 0.5 + BuildingGen.WALL_T * 0.5 + WINDOW_KEEP:
				clash = true

			if bool(pl.get("stove", false)):
				var s_side: = 1.0 if int(lk.vside) > 0 else -1.0
				var s_mid: = _along(_wp(lk, uc + s_side * (BuildingGen.WALL_T * 0.5 + STOVE.z * 0.5), 0.0), dir) - c_along
				if absf(at - s_mid) < ww * 0.5 + STOVE.z * 0.5 + 0.15:
					clash = true
		for o in openings:
			if absf(float(o.at) - at) < (float(o.w) + ww) * 0.5 + WINDOW_KEEP:
				clash = true
		if not clash:
			openings.append({"at": at, "w": ww, "door": false})
	gen._pierced_wall(sp.c, sp.dir, length, openings, true, sp.n, sp.h)




static func party_walls(gen) -> void :
	var lk: Dictionary = gen.vhouse
	var pl: Dictionary = lk._plan
	var b: Vector2 = lk.b
	var wings: Array = gen._b.wings
	for i in wings.size():
		var r: Rect2 = wings[i]
		for j in range(i + 1, wings.size()):
			var o: Rect2 = wings[j]
			for face in 4:
				if not BuildingGen._faces_meet(r, o, face):
					continue
				var fa: Array = gen._face_span(r, face)
				var fb: Array = gen._face_span(o, BuildingGen._opposite(face))
				var lo: = maxf(fa[0], fb[0])
				var hi: = minf(fa[1], fb[1])
				if hi - lo < 0.3:
					continue
				var sp: Dictionary = gen._span_entry(i, face, r, minf(gen._b.wing_h[i], gen._b.wing_h[j]), lo, hi)
				var openings: = []
				if pl.has("party_door"):
					var at: = _along(_wp(lk, 0.0, float(pl.party_door)), sp.dir) - _along(Vector2(sp.c.x, sp.c.z), sp.dir)
					if absf(at) <= (hi - lo) * 0.5 - SINGLE * 0.5 - 0.2:
						openings.append({"at": at, "w": SINGLE, "door": true})
						singles += 1
				gen._pierced_wall(sp.c, sp.dir, hi - lo, openings, false, sp.n, sp.h)



static func rooms(gen, wing_i: int) -> bool:
	var lk: Dictionary = gen.vhouse
	var pl: Dictionary = lk._plan
	var t: = BuildingGen.WALL_T * 0.5
	var w: float = lk.w
	var d: float = lk.d
	var vs: int = lk.vside
	var a: Vector2 = lk.a
	var b: Vector2 = lk.b
	if wing_i == 1:
		var vd: float = lk.vd
		var vat: float = lk.vat
		var vl: float = lk.vl
		var u0: = w if vs > 0 else - vd
		gen._add_room(_rect(lk, u0 + t, vat + t, u0 + vd - t, vat + vl - t))
		gen._b.rooms.back().role = HousePlan.Role.HALL
		return true
	var vc: float = pl.vc
	var uc: float = pl.uc
	var h: float = gen._split_h

	var cross_c: = _wp(lk, w * 0.5, vc)
	var cross_dir: = _axis3(a)
	var cross_len: = w - 2.0 * inner() + 2.0 * INTO
	var door_at: = _along(_wp(lk, float(pl.cross_door), vc), cross_dir) - _along(cross_c, cross_dir)
	gen._pierced_wall(Vector3(cross_c.x, 0.0, cross_c.y), cross_dir, cross_len, 
		[{"at": door_at, "w": SINGLE, "door": true}], false, Vector3.ZERO, h)
	singles += 1
	if uc > 0.0:
		var v0: = vc + half_in() - INTO
		var v1: = d - inner() + INTO
		var sc: = _wp(lk, uc, (v0 + v1) * 0.5)
		var sdir: = _axis3(b)
		var s_at: = _along(_wp(lk, uc, float(pl.split_door)), sdir) - _along(sc, sdir)
		gen._pierced_wall(Vector3(sc.x, 0.0, sc.y), sdir, v1 - v0, 
			[{"at": s_at, "w": SINGLE, "door": true}], false, Vector3.ZERO, h)
		singles += 1

	gen._add_room(_rect(lk, t, t, w - t, vc - t))
	gen._b.rooms.back().role = HousePlan.Role.LIVING
	if uc > 0.0:

		var kit_hi: = vs > 0
		gen._add_room(_rect(lk, (uc + t) if kit_hi else t, vc + t, w - t if kit_hi else uc - t, d - t))
		gen._b.rooms.back().role = HousePlan.Role.KITCHEN
		gen._add_room(_rect(lk, t if kit_hi else uc + t, vc + t, uc - t if kit_hi else w - t, d - t))
		gen._b.rooms.back().role = HousePlan.Role.BEDROOM
	else:
		gen._add_room(_rect(lk, t, vc + t, w - t, d - t))
		gen._b.rooms.back().role = HousePlan.Role.KITCHEN
	if bool(pl.get("stove", false)):
		_stove(gen, lk, pl)
	return true






static func _stove(gen, lk: Dictionary, pl: Dictionary) -> void :
	var uc: float = pl.uc
	var d: float = lk.d
	var a: Vector2 = lk.a
	var b: Vector2 = lk.b
	var side: = 1.0 if int(lk.vside) > 0 else -1.0
	var u: = uc + side * (half_in() + STOVE.z * 0.5 + 0.02)
	var v: = d - inner() - STOVE.x * 0.5 - 0.02
	var p2: = _wp(lk, u, v)
	var along_x: bool = absf(b.x) > 0.5
	var size: = Vector3(STOVE.x, STOVE.y, STOVE.z) if along_x else Vector3(STOVE.z, STOVE.y, STOVE.x)
	var front: = Vector3(a.x, 0.0, a.y) * side
	gen._cur_role = HousePlan.Role.KITCHEN
	var id: int = gen._stand(Vector3(p2.x, 0.0, p2.y), size, true, front, true)
	if id >= 0:
		gen._b.stove = AABB(Vector3(p2.x - size.x * 0.5, 0.0, p2.y - size.z * 0.5), size)





const DIR: = "res://Assets/Village/House/"

const PLASTER_M: = 2.0
const PLASTER_SHADER: = preload("res://shaders/village_plaster.gdshader")
const VH_PLASTER_SHADER: = preload("res://shaders/vh_plaster.gdshader")






static func wall_material(gen, finish: Color) -> Material:
	var lk: Dictionary = gen.vhouse

	if bool(lk.get("hall", false)):
		if not lk.has("_hall_boards"):
			lk["_hall_boards"] = _hall_boards(int(gen._style()), lk.get("wall", finish))
		if lk._hall_boards != null:
			return lk._hall_boards
	return _plaster(int(gen._style()), lk.get("wall", finish), 0.32)



static func wall_colour(gen, finish: Color) -> Color:
	var lk: Dictionary = gen.vhouse
	return lk.get("wall", finish)



static func plinth_material(gen) -> Material:
	var lk: Dictionary = gen.vhouse
	if not lk.has("_plinth"):
		var m = _plaster(int(gen._style()), Color(0.5, 0.5, 0.49), 0.0)
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("foot_dark", 0.7)
			(m as ShaderMaterial).set_shader_parameter("metres", 1.6)
			(m as ShaderMaterial).set_shader_parameter("streak", 0.15)
		lk["_plinth"] = m if m != null else gen._mat_country_wood
	return lk._plinth




const VERANDA_PAINTS: = [Color(0.86, 0.86, 0.83), Color(0.62, 0.72, 0.78), Color(0.64, 0.74, 0.62), 
	Color(0.84, 0.8, 0.66)]





static func span_material(gen, at: Vector3, mat: Material) -> Material:
	var lk: Dictionary = gen.vhouse
	if float(lk.get("vd", 0.0)) <= 0.0 or gen._b.wings.size() < 2:
		return mat
	var ver: Rect2 = gen._b.wings[1]
	if not ver.grow(0.3).has_point(Vector2(at.x, at.z)):
		return mat
	if not lk.has("_boards"):
		lk["_boards"] = _boards(int(gen._style()), lk.get("veranda", VERANDA_PAINTS[int(lk.get("leaf", 0)) % VERANDA_PAINTS.size()]))
	return lk._boards if lk._boards != null else mat



static func _boards(style: int, paint: Color) -> Material:

	var alb: = DIR + "vh_flaky_albedo.png"
	if not ResourceLoader.exists(alb):
		return null
	var m: = ShaderMaterial.new()



	m.shader = VH_PLASTER_SHADER
	m.set_shader_parameter("plaster_albedo", load(alb))
	m.set_shader_parameter("plaster_normal", load(DIR + "vh_flaky_nrm.png"))
	m.set_shader_parameter("plaster_rough", load(DIR + "vh_flaky_rough.png"))
	m.set_shader_parameter("tint", paint)
	m.set_shader_parameter("metres", 1.4)
	m.set_shader_parameter("bump", 1.0)
	m.set_shader_parameter("pattern", 0.95)
	m.set_shader_parameter("stain", 0.22)
	m.set_shader_parameter("streak", 0.35)
	m.set_shader_parameter("streak_top", BuildingGen.ANNEX_H)
	m.set_shader_parameter("streak_top2", BuildingGen.ANNEX_H + 0.3)
	m.set_shader_parameter("foot_h", 0.45)
	m.set_shader_parameter("foot_dark", 0.45)
	var winter: bool = style == MatchConfig.Style.SNOW
	m.set_shader_parameter("foot_earth", Color(0.52, 0.48, 0.44) if winter else Color(0.6, 0.5, 0.4))
	m.set_shader_parameter("brick_loss", 0.0)
	if Autumn.on:
		m.set_shader_parameter("overgrowth", 0.0 if Autumn.no_overgrowth else 1.0)
	return m



static func _hall_boards(style: int, paint: Color) -> Material:
	var m = _boards(style, paint)
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("streak_top", BuildingGen.WALL_H)
		(m as ShaderMaterial).set_shader_parameter("streak_top2", BuildingGen.WALL_H + 0.3)
		(m as ShaderMaterial).set_shader_parameter("metres", 1.6)
	return m



static var halls: = 0





static func belfry(gen) -> void :
	var b = gen._b
	var info: Dictionary = b.get_meta(&"vroof_ctx", {})
	var lk: Dictionary = gen.vhouse
	if info.is_empty() or not bool(lk.get("hall", false)):
		return
	var at: Vector3 = info.at
	var rise: float = info.rise
	var y0: = rise - 0.9
	var paint: Color = lk.get("wall", Color(0.5, 0.5, 0.45))
	var wood: = StandardMaterial3D.new()
	wood.albedo_texture = load(DIR + "vh_flaky_albedo.png")
	wood.albedo_color = paint
	wood.normal_enabled = true
	wood.normal_texture = load(DIR + "vh_flaky_nrm.png")
	wood.roughness_texture = load(DIR + "vh_flaky_rough.png")
	wood.roughness = 1.0
	var dark: = StandardMaterial3D.new()
	dark.albedo_color = Color(0.05, 0.05, 0.05)
	dark.roughness = 1.0
	var roof_m: Material = VROOF.material(int(gen._style()), lk.get("roof", {}))
	var sw: = SurfaceTool.new()
	sw.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sd: = SurfaceTool.new()
	sd.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sr: = SurfaceTool.new()
	sr.begin(Mesh.PRIMITIVE_TRIANGLES)

	var base_top: = rise + 1.05
	_bel_box(sw, Vector3(0, (y0 + base_top) * 0.5, 0), Vector3(1.9, base_top - y0, 1.9))

	_bel_box(sw, Vector3(0, base_top + 0.05, 0), Vector3(2.05, 0.1, 2.05))

	var st_h: = 1.25
	var s0: = base_top + 0.1
	for cx: float in [-0.66, 0.66]:
		for cz: float in [-0.66, 0.66]:
			_bel_box(sw, Vector3(cx, s0 + st_h * 0.5, cz), Vector3(0.16, st_h, 0.16))
	_bel_box(sd, Vector3(0, s0 + st_h * 0.5, 0), Vector3(1.2, st_h, 1.2))
	for k in 3:
		var yy: = s0 + 0.3 + 0.32 * float(k)
		for f in 4:
			var ang: = TAU * float(f) / 4.0
			var o: = Vector3(sin(ang), 0, cos(ang)) * 0.64
			var sz: = Vector3(1.18, 0.05, 0.05) if absf(o.z) > 0.1 else Vector3(0.05, 0.05, 1.18)
			_bel_box(sw, o + Vector3(0, yy, 0), sz)

	var e: = s0 + st_h
	var ov: = 0.95
	var apex: = Vector3(0, e + 1.05, 0)
	var corners: = [Vector3( - ov, e, - ov), Vector3(ov, e, - ov), Vector3(ov, e, ov), Vector3( - ov, e, ov)]
	for i in 4:
		var c0: Vector3 = corners[i]
		var c1: Vector3 = corners[(i + 1) % 4]
		var n: = (c1 - c0).cross(apex - c0).normalized()
		if n.y < 0.0:
			n = - n
		_bel_tri(sr, c0, c1, apex, n)
		_bel_tri(sr, c0, c1, apex - Vector3(0, 0.04, 0), - n)
	_bel_box(sw, Vector3(0, e + 1.45, 0), Vector3(0.07, 0.9, 0.07))
	_bel_box(sw, Vector3(0, e + 1.95, 0), Vector3(0.16, 0.16, 0.16))
	var mesh: = ArrayMesh.new()
	sw.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, wood)
	sd.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, dark)
	sr.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, roof_m)
	var node: MeshInstance3D = gen._arena.add_mesh(mesh, Transform3D(Basis.IDENTITY, at))
	b.parts.append(node)
	b.roof_parts.append(node)
	b.set_meta(&"vh_hall", true)
	halls += 1



static func _bel_box(st: SurfaceTool, c: Vector3, s: Vector3) -> void :
	var h: = s * 0.5
	var faces: = [[Vector3.UP, Vector3.RIGHT], [Vector3.RIGHT, Vector3.BACK], [Vector3.LEFT, Vector3.FORWARD], 
		[Vector3.BACK, Vector3.LEFT], [Vector3.FORWARD, Vector3.RIGHT]]
	for f: Array in faces:
		var n: Vector3 = f[0]
		var t: Vector3 = f[1]
		var bt: = n.cross(t)
		var o: = c + n * absf(n.dot(h))
		var ht: = absf(t.dot(h))
		var hb: = absf(bt.dot(h))
		var p0: = o - t * ht - bt * hb
		var p1: = o + t * ht - bt * hb
		var p2: = o + t * ht + bt * hb
		var p3: = o - t * ht + bt * hb
		_bel_tri(st, p0, p1, p2, n)
		_bel_tri(st, p0, p2, p3, n)



static func _bel_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void :
	if (b - a).cross(c - a).dot(n) > 0.0:
		var tmp: = b
		b = c
		c = tmp
	var t: = Vector3.UP.cross(n)
	if t.length_squared() < 0.0001:
		t = Vector3.RIGHT
	t = t.normalized()
	var up: = n.cross(t).normalized()
	for p: Vector3 in [a, b, c]:
		st.set_normal(n)
		st.set_uv(Vector2(p.dot(t), - p.dot(up)) / 1.6)
		st.add_vertex(p)



static func ruin_wall_material(style: int, finish: Color) -> Material:
	return _plaster(style, finish, 0.7)


static func _plaster(style: int, finish: Color, brick_loss: float) -> Material:
	var alb: = DIR + "vh_plaster_albedo.png"
	if not ResourceLoader.exists(alb):
		return null
	var m: = ShaderMaterial.new()

	m.shader = VH_PLASTER_SHADER
	if ResourceLoader.exists(DIR + "vh_brick_albedo.png"):
		m.set_shader_parameter("brick_albedo", load(DIR + "vh_brick_albedo.png"))
		m.set_shader_parameter("brick_photo", 1.0)
		m.set_shader_parameter("brick_metres", 2.0)
	else:
		m.set_shader_parameter("brick_photo", 0.0)
	m.set_shader_parameter("plaster_albedo", load(alb))
	m.set_shader_parameter("plaster_normal", load(DIR + "vh_plaster_nrm.png"))
	m.set_shader_parameter("plaster_rough", load(DIR + "vh_plaster_rough.png"))
	m.set_shader_parameter("tint", finish)
	m.set_shader_parameter("metres", PLASTER_M)
	m.set_shader_parameter("bump", 0.9)

	m.set_shader_parameter("pattern", 0.9)
	m.set_shader_parameter("stain", 0.3)
	m.set_shader_parameter("stain_metres", 2.2)
	m.set_shader_parameter("streak", 0.5)
	m.set_shader_parameter("streak_top", BuildingGen.WALL_H)
	m.set_shader_parameter("streak_top2", BuildingGen.WALL_H + 0.3)
	m.set_shader_parameter("streak_run", 1.2)
	m.set_shader_parameter("foot_h", 0.55)
	m.set_shader_parameter("foot_dark", 0.55)
	var winter: bool = style == MatchConfig.Style.SNOW
	m.set_shader_parameter("foot_earth", Color(0.52, 0.48, 0.44) if winter else Color(0.6, 0.5, 0.4))
	m.set_shader_parameter("grime", Color(0.5, 0.47, 0.43))

	m.set_shader_parameter("brick_loss", brick_loss)
	m.set_shader_parameter("course_h", 0.15)
	m.set_shader_parameter("brick_l", 0.34)
	m.set_shader_parameter("joint_w", 0.03)
	m.set_shader_parameter("brick_col", Color(0.6, 0.47, 0.37))
	m.set_shader_parameter("trowel", 0.06)
	if Autumn.on:
		m.set_shader_parameter("overgrowth", 0.0 if Autumn.no_overgrowth else 1.0)
	return m






static func rise(gen, short_span: float) -> float:
	var lk: Dictionary = gen.vhouse
	var half: = (short_span + 1.15) * 0.5

	return clampf(tan(deg_to_rad(VROOF.pitch(lk, float(lk.get("pitch", 36.0))))) * half, 1.0, 4.6)




static func slate_look(lk: Dictionary) -> Dictionary:
	var leaf: int = int(lk.get("leaf", 0))
	return {
		"roof_seed": float(leaf % 991), 
		"iron": 0.03 + float(leaf % 7) * 0.008, 
		"lichen": 0.3 + float(leaf % 47) * 0.01, 
	}




static func house_look(gen, look: Dictionary) -> void :
	var lk: Dictionary = gen.vhouse

	look["hip"] = bool(lk.get("hip", false)) and not bool(lk.get("slate", false))


	var rl: Dictionary = lk.get("roof", {}) if VROOF.on else {}
	if not rl.is_empty() and not bool(lk.get("slate", false)):
		var shape: int = int(rl.get("shape", VROOF.Shape.GABLE))
		look["hip"] = shape != VROOF.Shape.GABLE
		look["full_hip"] = shape == VROOF.Shape.HIP and String(rl.get("pic", "")) != ""
		look["end_steeper"] = float(rl.get("end_steeper", 3.0))
	look["dormer"] = BuildingGen.Dormer.NONE if int(look.get("dormer", 0)) != BuildingGen.Dormer.VENT\
	else BuildingGen.Dormer.VENT







static func frames(kit: MeshKit, arena: Node, b, mats: Array) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = hash([b.frame_seed, 7855])
	var frame_m: Material = mats[0]
	var glaze_m: Material = mats[2]
	var paint: Material = mats[3] if mats.size() > 3 else mats[0]
	var paint_light: Material = mats[4] if mats.size() > 4 else mats[1]
	var kit_on: bool = KIT.ready()
	for o: BuildingGen.Opening in b.openings:
		if not o.is_door:
			continue
		var ang_a: = r.randf()
		var ang_b: = r.randf()
		var side_roll: = r.randf()
		var gone: = r.randf()
		if BuildingGen.blown(arena, o):
			continue

		if kit_on and not KIT.modules_for(b, o).is_empty():
			continue
		var n: = o.normal
		if n.length_squared() < 0.5:
			continue
		n = n.normalized()

		if not o.exterior:
			if inner_framed():
				BuildingGen._frame_door(kit, o, frame_m, false, false, 0.0, paint, paint_light)





			if not inner_leaves:
				continue
		var t: = Vector3( - n.z, 0.0, n.x)
		var w: = o.width()
		var head: float = maxf(o.wall_h - BuildingGen.LINTEL, 1.9)
		var leaf_h: = minf(LEAF_H, head - 0.04)

		var out_side: = n if o.exterior else (n if side_roll < 0.5 else - n)
		var face: = o.mid() + out_side * (o.wall_t() * 0.5)
		var hinge_side: = -1.0 if side_roll < 0.5 else 1.0

		if o.exterior and gone < 0.08:
			_fanlight(kit, o, t, n, w, leaf_h, head, glaze_m, paint_light)
			continue


		var lo_deg: = 148.0 if o.exterior else 96.0


		var leaf_m: Material = paint if o.exterior else (mats[1] if mats.size() > 1 else paint)
		if w > SINGLE + 0.2:
			var lw: = w * 0.5 - 0.03
			_leaf(kit, leaf_m, paint_light, face, t, out_side, - w * 0.5 + 0.015, lw, leaf_h, lerpf(lo_deg, 174.0, ang_a))
			_leaf(kit, leaf_m, paint_light, face, - t, out_side, - w * 0.5 + 0.015, lw, leaf_h, lerpf(lo_deg, 174.0, ang_b))
		else:
			_leaf(kit, leaf_m, paint_light, face, t * hinge_side, out_side, - w * 0.5 + 0.015, w - 0.08, leaf_h, 
				lerpf(lo_deg, 174.0, ang_a))
		_fanlight(kit, o, t, n, w, leaf_h, head, glaze_m, paint_light)

	if kit_on:
		gas_pipe(kit, b)





static func gas_pipe(kit: MeshKit, b) -> void :
	if b.wings.is_empty():
		return
	var back: Vector2 = b.get_meta(&"vh_back", Vector2.ZERO)
	if back.length_squared() < 0.5:
		return
	var main: Rect2 = b.wings[0]
	var fwd: = - back
	var face_c: = main.get_center() + fwd * (absf(fwd.x) * main.size.x * 0.5 + absf(fwd.y) * main.size.y * 0.5)
	var along: = Vector2(absf(fwd.y), absf(fwd.x))
	var half: = absf(along.x) * main.size.x * 0.5 + absf(along.y) * main.size.y * 0.5
	var off: = fwd * (BuildingGen.WALL_T * 0.5 + 0.13)
	var y: = BuildingGen.WALL_H - 0.68
	var m: = _pipe_mat()
	var p0: = face_c + off - along * (half + 0.5)
	var p1: = face_c + off + along * (half - 0.25)
	var mid: = (p0 + p1) * 0.5
	var len: = (p1 - p0).length()
	var sz: = Vector3(len if absf(along.x) > 0.5 else 0.065, 0.065, len if absf(along.y) > 0.5 else 0.065)
	kit.box(m, Vector3(mid.x, y, mid.y), sz)

	kit.box(m, Vector3(p1.x, y * 0.5 + 0.45, p1.y), Vector3(0.065, y - 0.9, 0.065))
	var mb: = p1 + fwd * 0.05
	kit.box(m, Vector3(mb.x, 1.2, mb.y), Vector3(0.42 if absf(along.x) > 0.5 else 0.18, 0.5, 0.42 if absf(along.y) > 0.5 else 0.18))

	var n: = maxi(2, int(len / 1.5))
	for k in n + 1:
		var q: = p0.lerp(p1, float(k) / float(n))
		var qb: = q - fwd * 0.07
		kit.box(m, Vector3(qb.x, y, qb.y), Vector3(0.03 if absf(along.x) > 0.5 else 0.15, 0.03, 0.15 if absf(along.x) > 0.5 else 0.03))


static var _pipe: StandardMaterial3D = null


static func _pipe_mat() -> StandardMaterial3D:
	if _pipe == null:
		_pipe = StandardMaterial3D.new()
		_pipe.albedo_color = Color(0.93, 0.68, 0.08)
		_pipe.roughness = 0.75
	return _pipe




static func _leaf(kit: MeshKit, m: Material, light: Material, face: Vector3, t: Vector3, out: Vector3, 
		hinge_u: float, lw: float, lh: float, deg: float) -> void :
	var hinge: = face + t * hinge_u + out * (LEAF_T * 0.5 + 0.01)
	var th: = deg_to_rad(deg)

	var along: = (t * cos(th) + out * sin(th)).normalized()
	var norm: = along.cross(Vector3.UP).normalized()
	var basis: = Basis(along, Vector3.UP, norm)
	var c: = hinge + along * (lw * 0.5) + Vector3.UP * (lh * 0.5 + 0.01)
	kit.box(m, c, Vector3(lw, lh, LEAF_T), basis, Color.WHITE)

	for y in [-0.36, 0.36]:
		kit.box(light, c + Vector3.UP * (y * lh) - norm * (LEAF_T * 0.5 + 0.012), Vector3(lw - 0.06, 0.11, 0.024), 
			basis, Color.WHITE)
	kit.box(light, c + norm * (LEAF_T * 0.5 + 0.008), Vector3(lw - 0.16, 0.07, 0.016), basis, Color.WHITE)

	kit.box(light, c + along * (lw * 0.5 - 0.09) + Vector3.UP * (1.0 - lh * 0.5) + norm * (LEAF_T * 0.5 + 0.03), 
		Vector3(0.03, 0.14, 0.05), basis, Color(0.35, 0.33, 0.3))



static func _fanlight(kit: MeshKit, o: BuildingGen.Opening, t: Vector3, n: Vector3, w: float, leaf_h: float, 
		head: float, glaze_m: Material, bar_m: Material) -> void :
	var y0: = leaf_h + 0.05
	if head - y0 < 0.18:
		return
	var c: = o.mid() + Vector3.UP * ((y0 + head) * 0.5)
	var sz: = Vector3(absf(t.x) * (w - 0.02) + absf(n.x) * 0.05, head - y0, absf(t.z) * (w - 0.02) + absf(n.z) * 0.05)
	kit.box(glaze_m, c, sz)
	var bar: = Vector3(absf(t.x) * (w - 0.02) + absf(n.x) * 0.07, 0.05, absf(t.z) * (w - 0.02) + absf(n.z) * 0.07)
	kit.box(bar_m, o.mid() + Vector3.UP * (y0 + 0.025), bar)





static var ruins: = 0
static var ruin_stoves: = 0
static var ruin_pieces: = 0









static func ruin(arena: Node, b, frame, region: Rect2) -> PackedInt32Array:
	var out: = PackedInt32Array()
	if not on or b == null or not bool(b.get("is_vhouse")) or frame == null:
		return out

	KIT.refresh(arena, b, KIT.paints_of(b))
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash([int(b.frame_seed), 22289])
	var style: int = int(arena.get("style"))
	var wall_m: Material = ruin_wall_material(style, b.wall_col)
	if wall_m == null:
		wall_m = BuildingGen.vertex_material(0.95)
	ruins += 1
	var kit: = MeshKit.new()
	var vm: Material = BuildingGen.vertex_material(0.92)

	var st: AABB = b.stove
	if st.size.x > 0.1:
		var c: = st.get_center()
		if region.has_point(Vector2(c.x, c.z)):
			var h: = rng.randf_range(1.55, 2.15)
			var sz: = Vector3(st.size.x - 0.08, h, st.size.z - 0.08)
			var id: int = arena._add_box(Vector3(c.x, 0.0, c.z), sz, null, {"dress": false, "rammable": true})
			if id >= 0:
				out.append(id)
				ruin_stoves += 1
				_ruined_stove(kit, vm, Vector3(c.x, 0.0, c.z), sz, rng, b.wall_col)

	var main: Rect2 = b.wings[0]
	var mc: = main.get_center()
	var corners: = [main.position, Vector2(main.end.x, main.position.y), main.end, Vector2(main.position.x, main.end.y)]
	var two: = rng.randf() < 0.55
	var first: = rng.randi() % 4
	for k in (2 if two else 1):
		var cp: Vector2 = corners[(first + k * 2) % 4]
		if not region.grow(0.3).has_point(cp):
			continue
		var arms: Array[Vector2] = [Vector2(signf(mc.x - cp.x), 0.0), Vector2(0.0, signf(mc.y - cp.y))]
		for ai in arms.size():
			var arm: Vector2 = arms[ai]
			var length: = rng.randf_range(0.9, 2.3)
			var top: = rng.randf_range(0.95, 1.9)


			var a0: = - BuildingGen.WALL_T * 0.5 if ai == 0 else inner() + 0.002

			var rt: = thick(true)
			var r_off: Vector2 = - arms[1 - ai] * ((BuildingGen.WALL_T - rt) * 0.5)
			for s_i in 3:
				var a1: = length * float(s_i + 1) / 3.0
				var hh: = top * (1.0 - 0.36 * float(s_i)) * rng.randf_range(0.82, 1.0)
				var mid: Vector2 = cp + arm * ((a0 + a1) * 0.5) + r_off
				var run: = a1 - a0
				var size: = Vector3(run, hh, rt) if absf(arm.x) > 0.5\
				else Vector3(rt, hh, run)
				var id2: int = arena._add_box(Vector3(mid.x, 0.0, mid.y), size, null, {"dress": false, "rammable": true})
				if id2 >= 0:
					out.append(id2)
					ruin_pieces += 1
					var mi: Node = arena.add_decor(Vector3(mid.x, hh * 0.5, mid.y), size, wall_m, Basis.IDENTITY)
					if mi != null:
						frame.debris.append(mi)
				a0 = a1
	if not kit.is_empty():
		var node: Node = arena.add_mesh(kit.commit(), Transform3D.IDENTITY)
		if node != null:
			frame.debris.append(node)
	return out




static func _ruined_stove(kit: MeshKit, m: Material, at: Vector3, sz: Vector3, rng: RandomNumberGenerator, 
		wall_col: Color) -> void :
	var white: = Color(0.8, 0.79, 0.75).lerp(wall_col, 0.25)
	var soot: = Color(0.16, 0.15, 0.14)
	var brick: = Color(0.5, 0.33, 0.26)
	kit.box(m, at + Vector3(0.0, sz.y * 0.5, 0.0), sz, Basis.IDENTITY, white)

	kit.box(m, at + Vector3(0.0, sz.y - 0.22, 0.0), Vector3(sz.x + 0.012, 0.44, sz.z + 0.012), Basis.IDENTITY, 
		white.lerp(soot, 0.55))

	for i in 4:
		var cx: = (sz.x * 0.5 - 0.09) * (1.0 if i & 1 else -1.0)
		var cz: = (sz.z * 0.5 - 0.09) * (1.0 if i & 2 else -1.0)
		var bh: = rng.randf_range(0.15, 0.45)
		kit.box(m, at + Vector3(cx, sz.y + bh * 0.5 - 0.02, cz), Vector3(0.2, bh, 0.2), Basis.IDENTITY, 
			brick.darkened(rng.randf_range(0.0, 0.3)))

	var ch: = rng.randf_range(0.35, 0.8)
	kit.box(m, at + Vector3(rng.randf_range(-0.15, 0.15), sz.y + ch * 0.5, rng.randf_range(-0.12, 0.12)), 
		Vector3(0.4, ch, 0.4), Basis.IDENTITY, brick.darkened(0.15))

	kit.box(m, at + Vector3(0.0, 0.42, sz.z * 0.5 + 0.012), Vector3(0.3, 0.26, 0.03), Basis.IDENTITY, soot)
	kit.box(m, at + Vector3(0.0, 0.82, sz.z * 0.5 + 0.02), Vector3(sz.x * 0.86, 0.05, 0.06), Basis.IDENTITY, 
		soot.lightened(0.1))



static func report() -> String:
	return "village houses %d: %d single doors, %d double, %d on the grid, %d off it; shapes %s"\
	%[made, singles, doubles, snapped, unsnapped, str(shapes)]
