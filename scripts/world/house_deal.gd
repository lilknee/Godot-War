class_name HouseDeal
extends RefCounted

















const REAL: = preload("res://scripts/world/room_real.gd")
const DEAL: = preload("res://scripts/world/room_deal.gd")
const VHOUSE: = preload("res://scripts/world/village_house.gd")
const WHITE: = Color(1, 1, 1, 0)


static func cut_top() -> float:
	return 1.92 if WallCut.high_on else 1.42



const PAPER: = [Color(0.72, 0.67, 0.56), Color(0.6, 0.66, 0.58), Color(0.58, 0.64, 0.67), Color(0.67, 0.58, 0.56), Color(0.7, 0.62, 0.48), 
	Color(0.66, 0.69, 0.62), Color(0.73, 0.7, 0.65)]
const OIL: = [Color(0.4, 0.53, 0.46), Color(0.4, 0.5, 0.6), Color(0.62, 0.54, 0.36), Color(0.5, 0.54, 0.56), Color(0.55, 0.46, 0.4)]
const LIME: = Color(0.8, 0.79, 0.75)
const BOARDED: = [Color(0.66, 0.66, 0.6), Color(0.52, 0.6, 0.64), Color(0.56, 0.62, 0.52), Color(0.7, 0.64, 0.5)]

const LIVING: = 1
const KITCHEN: = 2
const BEDROOM: = 3
const HALL: = 4


const MODELS: = {
	0: ["wardrobe_a", "wardrobe_b", "wardrobe_c"], 
	1: ["bookcase_a", "bookcase_b", "cab_hutch"], 
	2: ["cab_hutch", "cab_blue", "cab_hutch"], 
	3: ["commode_a", "commode_b", "cab_low", "drawers_tall"], 
	5: ["table_a", "table_cloth", "table_round", "table_long", "workbench"], 
	6: ["bed_iron_a", "bed_iron_b", "bed_wood_a", "bed_wood_b"], 
	7: ["sofa_a", "sofa_b", "sofa_c", "daybed"], 
	8: ["petch_a", "petch_b"], 
	9: ["crates"], 
	10: ["chest"], 
}

const STRETCH: = Vector2(0.55, 1.75)



class Room:
	var b
	var i: = 0
	var role: = 0

	var f: = Rect2()
	var y: = 0.0
	var level: = 1
	var rng: = RandomNumberGenerator.new()
	var out: Array
	var kit: Dictionary

	var holes: = [[], [], [], []]

	var things: Array = []

	func lo(side: int) -> float:
		return f.position.x if side < 2 else f.position.y

	func hi(side: int) -> float:
		return f.end.x if side < 2 else f.end.y





static func faces(wings: Array, r: Rect2) -> Rect2:
	var g: = PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
	for side in 4:
		var k: float = VHOUSE.room_gain(wings, r, side)

		g[side] = k - ((VHOUSE.FACE_OFF + VHOUSE.FACE_T * 0.5) if VHOUSE.thin_on else 0.044)
	return r.grow_individual(g[2], g[0], g[3], g[1])



static func look_of(b, i: int) -> Dictionary:
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash([int(b.frame_seed), i, 14865])
	var role: int = int(b.rooms[i].role)
	var lv: = 0 if rng.randf() < 0.4 else (1 if rng.randf() < 0.85 else 2)
	var rid: = rng.randf()
	var out: = {"wall": REAL.PAINT, "wall_hi": REAL.WHITE, "paint": OIL[rng.randi() % OIL.size()], "paint_hi": LIME, "dado": 1.2, "floor": REAL.BOARDS, 
		"floor_paint": Color(0.5, 0.42, 0.34), "level": lv, "rid": rid}

	var paper: int = int(REAL.PAPERS[(absi(int(b.frame_seed)) + i) % REAL.PAPERS.size()])
	match role:
		LIVING, BEDROOM, 0:
			if rng.randf() < (0.86 if role == LIVING else 0.72):
				out.wall = paper
				out.wall_hi = 0
				var c: Color = PAPER[rng.randi() % PAPER.size()]
				out.paint = c
				out.paint_hi = c
			else:
				out.wall = REAL.PEEL if rng.randf() < 0.5 else REAL.PAINT

			var fl: = (absi(int(b.frame_seed)) / 7 + (1 if role == BEDROOM else 0)) % 4
			out.floor = [REAL.BOARDS, REAL.PARQUET, REAL.STRIP, REAL.LINO][fl]
		KITCHEN:
			if rng.randf() < 0.5:
				out.wall = REAL.KITCHEN
				out.wall_hi = 0
				out.paint = [Color(0.66, 0.68, 0.62), Color(0.6, 0.66, 0.68), Color(0.72, 0.68, 0.58)][rng.randi() % 3]
				out.paint_hi = out.paint
			else:
				out.wall = REAL.PEEL if rng.randf() < 0.55 else REAL.PAINT
			var fl: = rng.randf()
			out.floor = REAL.TILE_BROWN if fl < 0.34 else (REAL.LINO_PRINT if fl < 0.68 else REAL.TILE_CHECK2)
		HALL:
			out.wall = REAL.PANEL
			out.wall_hi = 0
			out.paint = BOARDED[rng.randi() % BOARDED.size()]
			out.paint_hi = out.paint
			out.floor = REAL.BOARDS if rng.randf() < 0.6 else REAL.TILE_SMALL
	return out



static func deal(b, arena, kit: Dictionary) -> Array:
	var out: Array = []
	if b == null or kit.is_empty():
		return out
	for i in b.rooms.size():
		var r: = _room(b, arena, i, kit, out)
		_things(r, arena)
		_slim(r)
		_flat(r)
		_walls(r)
		_windows(r)
		_corners(r)
	_casings(b, arena, kit, out)
	return out



static func pieces(b, arena) -> Array:
	var out: Array = []
	for n in b.inside_parts:
		if not is_instance_valid(n) or not (n as Node).has_meta(&"piece"):
			continue
		var m: Array = (n as Node).get_meta(&"piece")
		var id: = int(m[0])
		if id < 0 or id >= arena.boxes.size() or bool(arena.boxes[id].get("dead", false)):
			continue
		out.append(m)
	return out


static func _room(b, arena, i: int, kit: Dictionary, out: Array) -> Room:
	var r: = Room.new()
	r.b = b
	r.i = i
	r.role = int(b.rooms[i].role)
	r.f = faces(b.wings, b.rooms[i].rect)
	r.y = float(b.centre.y) + HouseInside.FLOOR_TOP + 0.012
	r.rng.seed = hash([int(b.frame_seed), i, 20958])
	r.level = int(look_of(b, i).level)
	r.out = out
	r.kit = kit
	for o in b.openings:
		for side in 4:
			var across: float = [r.f.position.y, r.f.end.y, r.f.position.x, r.f.end.x][side]
			var at: float = o.pos.z if side < 2 else o.pos.x
			var along: float = o.pos.x if side < 2 else o.pos.z
			var n_across: bool = (absf(o.normal.z) > 0.5) if side < 2 else (absf(o.normal.x) > 0.5)
			if not n_across or absf(at - across) > 0.45 or along < r.lo(side) - 0.2 or along > r.hi(side) + 0.2:
				continue
			r.holes[side].append([along - o.width() * 0.5, along + o.width() * 0.5, bool(o.is_door), o])
	for m: Array in pieces(b, arena):
		var p: Vector3 = m[4]
		if not r.f.grow(0.1).has_point(Vector2(p.x, p.z)):
			continue
		var s: Vector3 = m[3]
		var rect: = Rect2(p.x - s.x * 0.5, p.z - s.z * 0.5, s.x, s.z)
		var near: = -1
		var best: = 0.4
		for side in 4:
			var d: float = [rect.position.y - r.f.position.y, r.f.end.y - rect.end.y, rect.position.x - r.f.position.x, r.f.end.x - rect.end.x][side]
			if absf(d) < best:
				best = absf(d)
				near = side
		r.things.append([rect, s.y, int(m[1]), near, m])
	return r


static func inward(side: int) -> Vector3:
	return [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)][side]




static func _size(kit: Dictionary, name: String) -> Vector3:
	var e: Dictionary = kit[name]
	return (e["hi"] as Vector3) - (e["lo"] as Vector3)


static func _put(r: Room, name: String, at: Vector3, z: Vector3, scale: = Vector3.ONE, tint: = WHITE, cast: = true) -> void :
	if not r.kit.has(name):
		return
	var x: = Vector3.UP.cross(z)
	r.out.append([name, Transform3D(Basis(x * scale.x, Vector3.UP * scale.y, z * scale.z), at), tint, cast and not DEAL.FLAT.has(name)])



static func _wall(r: Room, name: String, side: int, along: float, gap: float, lift: float, tint: = WHITE, scale: = Vector3.ONE) -> void :
	if not r.kit.has(name):
		return
	var n: = inward(side)
	var lo: Vector3 = r.kit[name]["lo"]
	var across: float = [r.f.position.y, r.f.end.y, r.f.position.x, r.f.end.x][side]
	var p: = Vector3(along, r.y + lift, across) if side < 2 else Vector3(across, r.y + lift, along)
	_put(r, name, p + n * (gap - lo.z * scale.z), n, scale, tint)


static func _floor(r: Room, name: String, u: float, v: float, turn: float, tint: = WHITE, scale: = Vector3.ONE) -> void :
	_put(r, name, Vector3(u, r.y, v), Vector3(sin(turn), 0.0, cos(turn)), scale, tint)


static func _pick(r: Room, a: Array) -> String:
	return String(a[r.rng.randi() % a.size()])



static func _on_thing(r: Room, u: float, v: float, grow: float) -> bool:
	for t: Array in r.things:
		if (t[0] as Rect2).grow(grow).has_point(Vector2(u, v)):
			return true
	return false



static func _clear(r: Room, side: int, along: float, half: float, door: float, win: float) -> bool:
	if along - half < r.lo(side) + 0.06 or along + half > r.hi(side) - 0.06:
		return false
	for h: Array in r.holes[side]:
		var k: float = door if bool(h[2]) else win
		if along + half > float(h[0]) - k and along - half < float(h[1]) + k:
			return false
	return true




static func _things(r: Room, arena) -> void :
	for t: Array in r.things:
		var m: Array = t[4]
		var kind: = int(m[1])
		var f: Vector3 = m[2]
		var s: Vector3 = m[3]
		var p: Vector3 = m[4]

		if kind == 4:
			_counter(r, t, f, s, p)
			continue
		var names: Array = MODELS.get(kind, [])

		if kind == 8 and bool(r.b.get("is_vhouse")) and not (r.b.stove as AABB).grow(0.1).has_point(Vector3(p.x, r.b.stove.position.y + 0.5, p.z)):
			names = ["closet"]
		if names.is_empty():
			continue

		var best: = ""
		var cost: = INF
		var w: = absf(f.z) * s.x + absf(f.x) * s.z
		var d: = absf(f.x) * s.x + absf(f.z) * s.z
		for q in names.size():
			var nm: = String(names[(q + absi(int(r.b.frame_seed)) + r.i) % names.size()])
			if not r.kit.has(nm):
				continue
			var ms: = _size(r.kit, nm)
			var lng: = DEAL.Z_LONG.has(nm)
			var mw: = ms.z if lng else ms.x
			var md: = ms.x if lng else ms.z
			var c: = absf(log(w / mw)) + absf(log(d / md)) + 0.7 * absf(log(s.y / ms.y)) + r.rng.randf() * 0.25
			if c < cost:
				cost = c
				best = nm
		if best == "":
			continue
		_fill(r, best, f, s, p)
		_tops(r, best, kind, f, s, p, int(t[3]))



static func _fill(r: Room, name: String, f: Vector3, s: Vector3, p: Vector3, tint: = WHITE) -> void :
	var lo: Vector3 = r.kit[name]["lo"]
	var hi: Vector3 = r.kit[name]["hi"]
	var ms: = hi - lo
	var z: = f
	if DEAL.Z_LONG.has(name):

		z = Vector3(f.z, 0.0, f.x).abs()
		var mid: = r.f.get_center()
		var toward: = (p.x - mid.x) * z.x + (p.z - mid.y) * z.z
		if toward > 0.0:
			z = - z
	var x: = Vector3.UP.cross(z)
	var w: = absf(x.x) * s.x + absf(x.z) * s.z
	var d: = absf(z.x) * s.x + absf(z.z) * s.z
	var sc: = Vector3(clampf(w / ms.x, STRETCH.x, STRETCH.y), clampf(s.y / ms.y, STRETCH.x, 1.5), clampf(d / ms.z, STRETCH.x, STRETCH.y))
	var at: = Vector3(p.x, r.y, p.z) - x * ((lo.x + hi.x) * 0.5 * sc.x) - z * ((lo.z + hi.z) * 0.5 * sc.z)
	r.out.append([name, Transform3D(Basis(x * sc.x, Vector3.UP * sc.y, z * sc.z), at), tint, true])



static func _counter(r: Room, t: Array, f: Vector3, s: Vector3, p: Vector3) -> void :
	var w: = absf(f.z) * s.x + absf(f.x) * s.z
	var runs: = [["stove", "unit_sink"], ["stove", "unit_sink", "unit_drawers"], ["unit_drawers", "stove", "unit_sink", "unit_doors"]]
	var best: Array = runs[0]
	var cost: = INF
	for q: Array in runs:
		var l: = 0.0
		for nm: String in q:
			l += _size(r.kit, nm).x if r.kit.has(nm) else 0.6
		var c: = absf(log(w / l))
		if c < cost:
			cost = c
			best = q
	var total: = 0.0
	for nm: String in best:
		total += _size(r.kit, nm).x
	var k: = w / total
	var x: = Vector3.UP.cross(f)
	var at: = - w * 0.5
	var ut: Color = DEAL.UNIT_TINT[absi(int(r.b.frame_seed)) % DEAL.UNIT_TINT.size()]
	var d: = absf(f.x) * s.x + absf(f.z) * s.z
	for nm: String in best:
		var ms: = _size(r.kit, nm)
		var lo: Vector3 = r.kit[nm]["lo"]
		var hi: Vector3 = r.kit[nm]["hi"]
		var uw: = ms.x * k
		var sc: = Vector3(k, clampf(s.y / 0.86, 0.8, 1.2), clampf(d / 0.58, 0.8, 1.4))
		var c: = Vector3(p.x, r.y, p.z) + x * (at + uw * 0.5) - x * ((lo.x + hi.x) * 0.5 * sc.x) - f * ((lo.z + hi.z) * 0.5 * sc.z)
		r.out.append([nm, Transform3D(Basis(x * sc.x, Vector3.UP * sc.y, f * sc.z), c), WHITE if nm == "stove" else Color(ut.r, ut.g, ut.b, 0.0), true])
		var top: = Vector3(p.x, r.y + 0.86 * sc.y, p.z) + x * (at + uw * 0.5)
		if nm == "stove":
			_put(r, _pick(r, ["pot", "kettle", "pot"]), top + x * -0.11 + f * 0.06, f)
			if r.rng.randf() < 0.6:
				_put(r, _pick(r, ["pan", "pot"]), top + x * 0.12 - f * 0.08, f)
		elif nm == "unit_drawers" and r.rng.randf() < 0.7:
			_put(r, _pick(r, ["microwave", "cans_b", "bowl", "gallon"]), top - f * 0.05, f)
		elif nm == "unit_doors" and r.rng.randf() < 0.7:
			_put(r, _pick(r, ["tea", "jug", "cans", "bowl"]), top, f)
		at += uw



static func _tops(r: Room, name: String, kind: int, f: Vector3, s: Vector3, p: Vector3, side: int) -> void :
	var top: = Vector3(p.x, r.y + s.y, p.z)
	var x: = Vector3.UP.cross(f)
	var w: = absf(f.z) * s.x + absf(f.x) * s.z
	var d: = absf(f.x) * s.x + absf(f.z) * s.z
	match kind:
		3:
			if s.y < 1.25:
				var what: = ["tv_b", "tv_a", "vase", "clock", "radio", "boombox", "books", "oil_lamp"]
				if r.role == KITCHEN:
					what = ["radio", "jug", "cans_b", "bowl", "tea", "microwave"]
				_put(r, _pick(r, what), top + x * r.rng.randf_range(-0.2, 0.2) * w, f.rotated(Vector3.UP, r.rng.randf_range(-0.2, 0.2)))
				if w > 1.0 and r.rng.randf() < 0.5:
					_put(r, _pick(r, ["vase", "books", "clock", "plant_b"]), top + x * (0.36 * w), f)
		5:
			var n: = 1 if w * d < 1.0 else 2
			for k in n:
				_put(r, _pick(r, ["tea", "jug", "bowl", "cans", "kettle", "oil_lamp", "books"] if r.role != KITCHEN else ["tea", "bowl", "jug", "pot", "cans"]), 
					top + x * ((float(k) - 0.5 * float(n - 1)) * 0.42 * w + r.rng.randf_range(-0.06, 0.06)) + f * r.rng.randf_range(-0.12, 0.12) * d, 
					f.rotated(Vector3.UP, r.rng.randf_range(-0.5, 0.5)))

			if s.y < 1.0:
				for q in [[x, w, d, f], [ - x, w, d, f], [f, d, w, x], [ - f, d, w, x]]:
					if r.rng.randf() < 0.45:
						continue
					var dir: Vector3 = q[0]
					var at: = Vector3(p.x, r.y, p.z) + dir * (float(q[1]) * 0.5 - 0.1) + (q[3] as Vector3) * r.rng.randf_range(-0.2, 0.2) * float(q[2])
					if not r.f.grow(-0.35).has_point(Vector2(at.x, at.z)) or not _off_doors(r, at, 0.9):
						continue
					_put(r, _pick(r, ["stool_a", "stool_b", "chair_a", "chair_b", "stool_a"]), at, ( - dir).rotated(Vector3.UP, r.rng.randf_range(-0.15, 0.15)))
		6, 7:
			if side >= 0:
				var along: float = p.x if side < 2 else p.z
				if r.rng.randf() < 0.72 and _clear(r, side, along, 0.95, 0.05, 0.05):
					_wall(r, _pick(r, ["wallrug_a", "wallrug_b"]), side, along, 0.006, 0.66 if WallCut.high_on else 0.38)
		8:
			if name.begins_with("petch") and r.rng.randf() < 0.6:
				_put(r, _pick(r, ["pot", "kettle", "jug", "basket"]), Vector3(p.x, r.y + s.y * 0.655, p.z) + f * (0.32 * d) + x * r.rng.randf_range(-0.3, 0.3) * w, f)



static func _off_doors(r: Room, at: Vector3, far: float) -> bool:
	for side in 4:
		for h: Array in r.holes[side]:
			if not bool(h[2]):
				continue
			var o = h[3]
			var mid: Vector3 = o.pos
			var n: = inward(side)
			var d: = at - mid
			var along: = absf(d.x * n.z + d.z * n.x)
			var into: = d.x * n.x + d.z * n.z
			if along < o.width() * 0.5 + 0.3 and into > -0.5 and into < far + 1.2:
				return false
	return true







static func _slim(r: Room) -> void :
	var area: = r.f.size.x * r.f.size.y
	var want: = clampi(int(area / 5.0) - r.things.size(), 1, 4)
	var put: Array = []
	if r.role == KITCHEN and not r.things.any( func(t: Array) -> bool: return int(t[2]) == 4) and _run_units(r, put):
		want -= 1
	var what: Array = {LIVING: ["bookcase_b", "tvstand", "drawers_tall", "commode_a", "bench_low", "plantstand", "sidetable", "shelf_small"], 
		BEDROOM: ["commode_a", "bookcase_b", "nightstand_a", "bench_low", "sidetable", "shelf_small", "chair_a"], 
		KITCHEN: ["cab_low", "fridge", "bench_low", "shelf_small", "chair_b"], 
		HALL: ["bench_low", "shelf_small", "crate_a"]}.get(r.role, ["bench_low", "shelf_small"])
	if r.role == HALL:
		want = mini(want, 1)

	var order: Array = what.duplicate()
	for k in range(order.size() - 1, 0, -1):
		if r.rng.randf() < 0.6:
			var q: = r.rng.randi_range(maxi(0, k - 2), k)
			var t: Variant = order[k]
			order[k] = order[q]
			order[q] = t
	for nm: String in order:
		if want <= 0:
			return
		if not r.kit.has(nm):
			continue
		var ms: = _size(r.kit, nm)
		var depth: = minf(0.4, ms.z)
		for k in 9:
			var side: = r.rng.randi() % 4
			var along: = r.rng.randf_range(r.lo(side), r.hi(side))
			if not _slim_free(r, side, along, ms.x * 0.5, depth, put):
				continue
			_slim_put(r, nm, side, along, depth, put)
			want -= 1
			break



static func _slim_free(r: Room, side: int, along: float, half: float, depth: float, put: Array) -> bool:
	if along - half < r.lo(side) + 0.55 or along + half > r.hi(side) - 0.55:
		return false
	if not _clear(r, side, along, half, 0.5 if r.role == KITCHEN else 0.75, 0.34):
		return false
	var rect: = _slim_rect(r, side, along, half, depth)
	if not _off_doors(r, Vector3(rect.get_center().x, 0.0, rect.get_center().y), 0.9):
		return false
	for t: Array in r.things:
		if (t[0] as Rect2).grow(0.3).intersects(rect):
			return false
	for q: Rect2 in put:
		if q.grow(0.35).intersects(rect):
			return false
	return true


static func _slim_rect(r: Room, side: int, along: float, half: float, depth: float) -> Rect2:
	var n: = inward(side)
	var across: float = [r.f.position.y, r.f.end.y, r.f.position.x, r.f.end.x][side]
	var p: = Vector3(along, 0.0, across) if side < 2 else Vector3(across, 0.0, along)
	var mid: = p + n * (depth * 0.5 + 0.02)
	var gx: = half if side < 2 else depth * 0.5
	var gz: = depth * 0.5 if side < 2 else half
	return Rect2(mid.x - gx, mid.z - gz, gx * 2.0, gz * 2.0)


static func _slim_put(r: Room, nm: String, side: int, along: float, depth: float, put: Array) -> void :
	var ms: = _size(r.kit, nm)
	_wall(r, nm, side, along, 0.02, 0.0, WHITE, Vector3(1.0, 1.0, depth / ms.z))
	var rect: = _slim_rect(r, side, along, ms.x * 0.5, depth)
	put.append(rect)

	r.things.append([rect, ms.y, 3, side, []])
	var n: = inward(side)
	var top: = Vector3(rect.get_center().x, r.y + ms.y, rect.get_center().y)
	match nm:
		"tvstand":
			_put(r, _pick(r, ["tv_a", "tv_b"]), top + n * 0.02, n, Vector3(1, 1, 0.8))
		"commode_a", "cab_low", "sidetable", "nightstand_a", "shelf_small", "plantstand":
			if ms.y < 1.15 and r.rng.randf() < 0.85:
				_put(r, "plant_b" if nm == "plantstand" else _pick(r, ["lamp", "oil_lamp", "clock", "vase", "radio", "books", "jug"]), top, n)
		"stove":
			_put(r, _pick(r, ["pot", "kettle"]), top - Vector3(0.0, 0.0, 0.0) + n * -0.04, n)
		"unit_drawers":
			_put(r, _pick(r, ["cans_b", "bowl", "tea", "microwave"]), top, n, Vector3(1, 1, 0.85))



static func _run_units(r: Room, put: Array) -> bool:
	var units: Array = ["stove", "unit_sink", "unit_drawers"]
	var total: = 0.0
	for nm: String in units:
		if not r.kit.has(nm):
			return false
		total += _size(r.kit, nm).x
	var depth: = 0.44
	var ut: Color = DEAL.UNIT_TINT[absi(int(r.b.frame_seed)) % DEAL.UNIT_TINT.size()]
	for k in 24:
		var side: = r.rng.randi() % 4
		var along: = r.rng.randf_range(r.lo(side), r.hi(side))
		if not _slim_free(r, side, along, total * 0.5, depth, put):
			continue
		var at: = along - total * 0.5
		var n: = inward(side)
		for nm: String in units:
			var ms: = _size(r.kit, nm)
			var a: = at + ms.x * 0.5
			var tint: = WHITE if nm == "stove" else Color(ut.r, ut.g, ut.b, 0.0)

			var hair: = 0.0025 * float(units.find(nm) % 2)
			_wall(r, nm, side, a, 0.01, 0.0, tint, Vector3(1.0, 1.0 + hair, (depth + hair) / ms.z))
			var rect: = _slim_rect(r, side, a, ms.x * 0.5, depth)
			var top: = Vector3(rect.get_center().x, r.y + 0.86, rect.get_center().y)
			if nm == "stove":
				_put(r, _pick(r, ["pot", "kettle", "pot"]), top, n)
			elif nm == "unit_drawers":
				_put(r, _pick(r, ["cans_b", "bowl", "tea", "jug"]), top, n, Vector3(1, 1, 0.85))
			at += ms.x
		var whole: = _slim_rect(r, side, along, total * 0.5, depth)
		put.append(whole)
		r.things.append([whole, 1.0, 4, side, []])
		return true
	return false



static func _casings(b, arena, kit: Dictionary, out: Array) -> void :
	if VHOUSE.inner_framed() or not kit.has("doorframe"):
		return
	var t: Color = DEAL.DOORS[absi(int(b.frame_seed)) % 2]
	for o in b.openings:
		if not o.is_door or o.exterior or BuildingGen.blown(arena, o):
			continue
		var n: Vector3 = o.normal.normalized()
		var x: = Vector3.UP.cross(n)
		var wide: float = o.width() / 1.25
		var at: Vector3 = o.mid()
		at.y = float(b.centre.y) + HouseInside.FLOOR_TOP

		var deep: float = (o.wall_t() + 2.0 * (VHOUSE.FACE_OFF + VHOUSE.FACE_T * 0.5) + 0.05) / 0.23
		out.append(["doorframe", Transform3D(Basis(x * wide, Vector3.UP * (1.35 if WallCut.high_on else 0.935), n * deep), at), t, true])

		if kit.has("sill"):
			var ms: = _size(kit, "sill")
			var zl: Vector3 = kit["sill"]["lo"]
			var zh: Vector3 = kit["sill"]["hi"]
			var sd: float = (o.wall_t() + 0.1) / ms.z
			var top: = at - n * ((zl.z + zh.z) * 0.5 * sd)
			top.y = float(b.centre.y) + HouseInside.FLOOR_TOP + 0.007
			out.append(["sill", Transform3D(Basis(x * ((o.width() + 0.04) / ms.x), Vector3.UP * 0.5, n * sd), top), Color(0.62, 0.52, 0.42, 0.0), false])





static func _hatch(b) -> Vector3:
	var owner = b.get("fob_owner")
	if owner == null or not is_instance_valid(owner):
		return Vector3(INF, 0.0, INF)
	var h = owner.get("house")
	if h == null or not (h.get("hatch") is Vector3):
		return Vector3(INF, 0.0, INF)
	return h.get("hatch")


static func _flat(r: Room) -> void :
	var first: = r.out.size()
	_lay_flat(r)
	var hatch: = _hatch(r.b)
	if is_inf(hatch.x):
		return
	for k in range(r.out.size() - 1, first - 1, -1):
		var o: Vector3 = (r.out[k][1] as Transform3D).origin
		if Vector2(o.x - hatch.x, o.z - hatch.z).length() < (2.1 if String(r.out[k][0]).begins_with("rug_") else 1.3):
			r.out.remove_at(k)


static func _lay_flat(r: Room) -> void :
	var c: = r.f.get_center()
	var along_x: = r.f.size.x >= r.f.size.y
	var small: = minf(r.f.size.x, r.f.size.y)
	match r.role:
		LIVING, BEDROOM, 0:
			var nm: = _pick(r, ["rug_a", "rug_b"])
			var ms: = _size(r.kit, nm) if r.kit.has(nm) else Vector3.ONE
			var k: = clampf((small - 1.2) / ms.x, 0.75, 1.25)
			var t: = r.rng.randf_range(0.86, 1.02)
			_floor(r, nm, c.x + r.rng.randf_range(-0.2, 0.2), c.y + r.rng.randf_range(-0.2, 0.2), (PI * 0.5 if along_x else 0.0) + r.rng.randf_range(-0.05, 0.05), 
				Color(t, t, t, 0), Vector3(k, 1.0, k))
		KITCHEN:
			if r.rng.randf() < 0.6:
				_floor(r, "rug_c", c.x + r.rng.randf_range(-0.2, 0.2), c.y + r.rng.randf_range(-0.2, 0.2), (PI * 0.5 if along_x else 0.0) + r.rng.randf_range(-0.05, 0.05))

	for side in 4:
		for h: Array in r.holes[side]:
			if bool(h[2]) and bool(h[3].exterior) and r.rng.randf() < 0.7:
				var n: = inward(side)
				var p: Vector3 = h[3].pos + n * 0.75
				_floor(r, "rug_d", p.x, p.z, 0.0 if side < 2 else PI * 0.5)

	var n2: = r.level + (1 if r.rng.randf() < 0.5 else 0)
	for k in n2:
		var side: = r.rng.randi() % 4
		var along: = r.rng.randf_range(r.lo(side) + 0.5, r.hi(side) - 0.5)
		if not _clear(r, side, along, 0.35, 0.5, -0.2):
			continue
		var n: = inward(side)
		var across: float = [r.f.position.y, r.f.end.y, r.f.position.x, r.f.end.x][side]
		var p: = Vector3(along, 0.0, across) if side < 2 else Vector3(across, 0.0, along)
		p += n * 0.34
		if _on_thing(r, p.x, p.z, 0.25):
			continue
		var sc: = r.rng.randf_range(0.55, 0.85)
		_floor(r, _pick(r, ["debris_b", "debris_d", "debris_d", "debris_a"]), p.x, p.z, r.rng.randf() * TAU, WHITE, Vector3(sc, sc, sc))
	for k in 2:
		if r.rng.randf() < 0.38:
			var u: = r.rng.randf_range(r.f.position.x + 0.7, r.f.end.x - 0.7)
			var v: = r.rng.randf_range(r.f.position.y + 0.7, r.f.end.y - 0.7)
			if not _on_thing(r, u, v, 0.5):
				_floor(r, _pick(r, ["papers_b", "clothes_a", "clothes_b", "books_floor"]), u, v, r.rng.randf() * TAU, WHITE, Vector3(0.8, 1.0, 0.8))



static func _walls(r: Room) -> void :
	if r.role == HALL:
		return
	var want: = r.rng.randi_range(2, 4)
	for k in 14:
		if want <= 0:
			break
		var side: = r.rng.randi() % 4
		var nm: = _pick(r, ["frame_a", "frame_b", "frame_c", "frame_d", "mirror", "frame_c"])
		if not r.kit.has(nm):
			continue
		var ms: = _size(r.kit, nm)
		var along: = r.rng.randf_range(r.lo(side) + 0.4, maxf(r.hi(side) - 0.4, r.lo(side) + 0.41))
		if not _clear(r, side, along, ms.x * 0.5, 0.22, 0.22):
			continue
		var lift: = cut_top() - ms.y - r.rng.randf_range(0.0, 0.04)
		var bad: = false
		for t: Array in r.things:
			var rect: Rect2 = t[0]
			if int(t[3]) != side:
				continue
			var a0: = rect.position.x if side < 2 else rect.position.y
			var a1: = rect.end.x if side < 2 else rect.end.y
			if along + ms.x * 0.5 > a0 - 0.05 and along - ms.x * 0.5 < a1 + 0.05 and (float(t[1]) > lift - 0.05 or int(t[2]) >= 6):
				bad = true
				break

		for it: Array in r.out:
			var o: Vector3 = (it[1] as Transform3D).origin
			if DEAL.HUNG.any( func(hh: String) -> bool: return String(it[0]).begins_with(hh)):
				var oa: float = o.x if side < 2 else o.z
				var oc: float = o.z if side < 2 else o.x
				var across: float = [r.f.position.y, r.f.end.y, r.f.position.x, r.f.end.x][side]
				if absf(oc - across) < 0.25 and absf(oa - along) < ms.x * 0.5 + 0.55:
					bad = true
					break
		if bad:
			continue
		_wall(r, nm, side, along, 0.004, lift)
		want -= 1



static func _windows(r: Room) -> void :
	var cloth: Color = DEAL.CLOTH[r.rng.randi() % DEAL.CLOTH.size()]
	for side in 4:
		for h: Array in r.holes[side]:
			if bool(h[2]):
				continue
			var o = h[3]
			var mid: float = (float(h[0]) + float(h[1])) * 0.5
			var ww: float = float(h[1]) - float(h[0])
			if r.kit.has("sill"):
				var ms: = _size(r.kit, "sill")
				_wall(r, "sill", side, mid, -0.04, BuildingGen.SILL_H - HouseInside.FLOOR_TOP - 0.01, WHITE, Vector3((ww + 0.16) / ms.x, 1.0, 0.75))
			if r.role == HALL:
				continue
			var look: = r.rng.randf()
			if look < 0.8:
				for sgn: float in [-1.0, 1.0]:
					if r.rng.randf() < 0.14:
						continue
					var a: = mid + sgn * (ww * 0.5 + 0.1)
					if a < r.lo(side) + 0.2 or a > r.hi(side) - 0.2:
						continue

					_wall(r, _pick(r, ["curtain_a", "curtain_b"]), side, a, 0.015, 0.46 if WallCut.high_on else 0.21, Color(cloth.r, cloth.g, cloth.b, 0.0), 
						Vector3(0.72, 1.24 if WallCut.high_on else 1.0, 0.8))
			if r.rng.randf() < 0.18 + 0.14 * float(r.level):
				var n: = inward(side)
				var across: float = [r.f.position.y, r.f.end.y, r.f.position.x, r.f.end.x][side]
				var p: = Vector3(mid, 0.0, across) if side < 2 else Vector3(across, 0.0, mid)
				p += n * 0.55
				_floor(r, "glass_floor", p.x, p.z, r.rng.randf() * TAU, WHITE, Vector3(0.7, 1.0, 0.7))



static func _corners(r: Room) -> void :
	var what: = {KITCHEN: ["bucket", "churn", "gas", "basket", "crate_b"], HALL: ["bucket", "basket", "crate_b", "churn", "jerrycan"], 
		LIVING: ["basket", "plant_c", "box_a"], BEDROOM: ["basket", "suitcase", "box_a"]}.get(r.role, ["basket"]) as Array
	var n: = 2 if r.role == HALL or r.role == KITCHEN else 1
	for k in 4:
		if n <= 0:
			break
		if r.rng.randf() < 0.35:
			continue
		var cx: float = r.f.position.x + 0.3 if (k & 1) == 0 else r.f.end.x - 0.3
		var cz: float = r.f.position.y + 0.3 if (k & 2) == 0 else r.f.end.y - 0.3
		if _on_thing(r, cx, cz, 0.35) or not _off_doors(r, Vector3(cx, 0.0, cz), 0.6):
			continue
		var bad: = false
		for side in 4:
			for h: Array in r.holes[side]:
				var o = h[3]
				if Vector2(o.pos.x - cx, o.pos.z - cz).length() < o.width() * 0.5 + 0.75:
					bad = true
		if bad:
			continue
		_floor(r, _pick(r, what), cx, cz, r.rng.randf() * TAU)
		n -= 1
