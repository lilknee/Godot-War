class_name RoomDeal
extends RefCounted

















const LOOKS: = preload("res://scripts/world/room_looks.gd")
const REAL: = preload("res://scripts/world/room_real.gd")
const WHITE: = Color(1, 1, 1, 0)

const Z_LONG: = ["gondola_a", "gondola_b", "spill", "bed_iron_a", "bed_iron_b", "bed_iron_c", "bed_wood_a", "bed_wood_b", "rug_a", "rug_b", 
	"rug_c", "doorleaf"]
const FLAT: = ["rug_a", "rug_b", "rug_c", "rug_d", "papers_a", "papers_b", "glass_floor", "books_floor", "doorframe", "sill"]

const CLOTH: = [Color(0.72, 0.6, 0.46), Color(0.5, 0.56, 0.48), Color(0.62, 0.42, 0.38), Color(0.8, 0.77, 0.7), Color(0.52, 0.55, 0.62), 
	Color(0.66, 0.62, 0.4)]

const DOORS: = [Color(0.92, 0.9, 0.84, 0), Color(0.66, 0.52, 0.38, 0), Color(0.46, 0.34, 0.25, 0)]
const WOOD_TINT: = [Color(1, 1, 1), Color(0.82, 0.8, 0.78), Color(1.08, 0.98, 0.88), Color(0.7, 0.66, 0.64)]
const UNIT_TINT: = [Color(1, 1, 1), Color(0.78, 0.88, 0.8), Color(0.8, 0.86, 0.92), Color(0.95, 0.88, 0.72)]



class Room:
	var blk
	var L: PanelLayout
	var s: = 0
	var k: = 0
	var room: = 0
	var y: = 0.0

	var u0: = 0.0
	var v0: = 0.0
	var u1: = 0.0
	var v1: = 0.0

	var hv: = 0.0
	var wv: = 0.0
	var sgn: = 1.0
	var burnt: = 0.0
	var level: = 0
	var out: Array
	var kit: Dictionary
	var rng: = RandomNumberGenerator.new()

	func mid_u() -> float:
		return (u0 + u1) * 0.5

	func mid_v() -> float:
		return (v0 + v1) * 0.5

	func depth() -> float:
		return absf(wv - hv)



static func deal(blk, s: int, k: int, kit: Dictionary) -> Array:
	var out: Array = []
	var L: PanelLayout = blk.layout
	if L == null or kit.is_empty():
		return out
	if L.mall:
		_mall(blk, L, s, k, kit, out)
	else:
		_flats(blk, L, s, k, kit, out)
	if not L.open_floors():
		_hall(blk, L, s, k, kit, out)
	if k > 0:
		out = _kept_clear(blk, L, s, k, kit, out)
	_windows(blk, L, s, k, kit, out)
	return out




static func clear_points(blk, L: PanelLayout, s: int, k: int) -> PackedVector2Array:
	var pts: = PackedVector2Array()
	var y: = L.floor_y(k)
	var sec: = L.sections[s]
	for cp in blk.slots:
		if absf(cp.position.y - y) > 0.6:
			continue
		var q: = L.to_local(cp.position)
		if q.x > sec.u0 - 0.3 and q.x < sec.u1 + 0.3:
			pts.append(q)
	for w: PanelLayout.Wall in L.walls:
		if w.section != s or w.exterior or not w.along_u():
			continue
		for d: Dictionary in L.doorways(w, k):
			var u: = w.a.x + float(d.at)
			var into: = 1.0 if w.a.y > (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5 else -1.0
			for off: float in [-0.55, 0.0, 0.55, 1.1, 1.6, 2.1, 2.6]:
				pts.append(Vector2(u, w.a.y + into * off))
	return pts



const UNDER_CUT: = 1.42

const ABOVE: = 0.3

const BODY: = 0.2
const HUNG: = ["frame", "mirror", "wallrug", "meterbox", "doorframe", "curtain", "sill", "radiator"]


static func stands(it: Array, kit: Dictionary, floor_y: float) -> bool:
	var name: String = it[0]
	if FLAT.has(name) or not kit.has(name):
		return false
	for h: String in HUNG:
		if name.begins_with(h):
			return false
	var xf: Transform3D = it[1]
	return xf.origin.y - floor_y < ABOVE and (kit[name]["hi"] as Vector3).y * xf.basis.get_scale().y > ABOVE



static func covers(it: Array, kit: Dictionary, at: Vector3, grow: float) -> bool:
	var xf: Transform3D = it[1]
	var lo: Vector3 = kit[it[0]]["lo"]
	var hi: Vector3 = kit[it[0]]["hi"]
	var sc: = xf.basis.get_scale()
	var p: = xf.affine_inverse() * at
	return p.x > lo.x - grow / sc.x and p.x < hi.x + grow / sc.x and p.z > lo.z - grow / sc.z and p.z < hi.z + grow / sc.z



static func _kept_clear(blk, L: PanelLayout, s: int, k: int, kit: Dictionary, items: Array) -> Array:
	var y: = L.floor_y(k)
	var pts: Array = []
	for q in clear_points(blk, L, s, k):
		pts.append(L.to_world(q.x, q.y, y + 0.2))
	var gone: Array = []
	var out: Array = []
	for it: Array in items:
		var drop: = false
		if stands(it, kit, y):
			for p: Vector3 in pts:
				if covers(it, kit, p, BODY):
					drop = true
					break
		if drop:
			gone.append(it)
		else:
			out.append(it)
	if gone.is_empty():
		return out
	return out.filter( func(it: Array) -> bool:
		var o: Vector3 = (it[1] as Transform3D).origin
		if o.y - y < ABOVE:
			return true
		for h: String in HUNG:
			if String(it[0]).begins_with(h):
				return true
		for g: Array in gone:
			if covers(g, kit, o, 0.05):
				return false
		return true)




static func _rng(L: PanelLayout, s: int, k: int, room: int, salt: int) -> RandomNumberGenerator:
	var r: = RandomNumberGenerator.new()
	r.seed = L.seed * 73 + s * 1031 + k * 163 + room * 37 + salt * 7919
	return r



static func _put(out: Array, L: PanelLayout, kit: Dictionary, y: float, name: String, u: float, v: float, du: float, dv: float, lift: = 0.0, 
		scale: = Vector3.ONE, tint: = WHITE, cast: = true, turn: = 0.0) -> void :
	if not kit.has(name):
		return
	var z: = (L.u_dir() * du + L.v_dir() * dv).normalized()
	if turn != 0.0:
		z = z.rotated(Vector3.UP, turn)
	var x: = Vector3.UP.cross(z)
	var b: = Basis(x * scale.x, Vector3.UP * scale.y, z * scale.z)
	out.append([name, Transform3D(b, L.to_world(u, v, y + lift)), tint, cast and not FLAT.has(name)])


static func _size(kit: Dictionary, name: String) -> Vector3:
	if not kit.has(name):
		return Vector3(1, 1, 1)
	var r: Dictionary = kit[name]
	return (r["hi"] as Vector3) - (r["lo"] as Vector3)






static func _wall(r: Room, name: String, wall: String, along: float, gap: = 0.02, lift: = 0.0, tint: = WHITE, side: = 0, scale: = Vector3.ONE, 
		turn: = 0.0) -> void :
	if not r.kit.has(name):
		return
	var lo: Vector3 = r.kit[name]["lo"]
	var hi: Vector3 = r.kit[name]["hi"]
	var c: Color = Color(tint.r, tint.g, tint.b, maxf(tint.a, r.burnt))
	var off: float = gap - lo.z * scale.z
	var half: float = gap + (hi.x - lo.x) * 0.5 * scale.x
	match wall:
		"lo", "hi":
			var d: = 1.0 if wall == "lo" else -1.0
			var base: = r.u0 if wall == "lo" else r.u1
			var v: = r.hv + r.sgn * along
			if side != 0:
				_put(r.out, r.L, r.kit, r.y, name, base + d * half, v, 0.0, r.sgn * float(side), lift, scale, c, true, turn)
			else:
				_put(r.out, r.L, r.kit, r.y, name, base + d * off, v, d, 0.0, lift, scale, c, true, turn)
		"hall":
			_put(r.out, r.L, r.kit, r.y, name, r.u0 + along, r.hv + r.sgn * off, 0.0, r.sgn, lift, scale, c, true, turn)
		"win":
			_put(r.out, r.L, r.kit, r.y, name, r.u0 + along, r.wv - r.sgn * off, 0.0, - r.sgn, lift, scale, c, true, turn)




static func _floor(r: Room, name: String, u: float, v: float, turn: = 0.0, tint: = WHITE, lift: = 0.0, scale: = Vector3.ONE) -> void :
	var b: = r.burnt
	if name.begins_with("debris"):
		b = minf(b, 0.3)
	_put(r.out, r.L, r.kit, r.y, name, u, v, 0.0, 1.0, lift, scale, Color(tint.r, tint.g, tint.b, maxf(tint.a, b)), true, turn)



static func _wall_stands(r: Room, wall: String, along: float) -> bool:
	var u: = 0.0
	var v: = 0.0
	match wall:
		"lo", "hi":
			u = (r.u0 - 0.04) if wall == "lo" else (r.u1 + 0.04)
			v = r.hv + r.sgn * along
		"hall":
			u = r.u0 + along
			v = r.hv - r.sgn * 0.04
		_:
			u = r.u0 + along
			v = r.wv + r.sgn * 0.04
	return _piece_at(r.blk, r.L, r.s, r.k, u, v, r.y + 1.1)


static func _piece_at(blk, L: PanelLayout, s: int, k: int, u: float, v: float, y: float) -> bool:
	var p: = L.to_world(u, v, y)
	for pc in blk.chunk_pieces(s, k):
		if pc.alive and pc.aabb.grow(0.09).has_point(p):
			return true
	return false




static func _room(blk, L: PanelLayout, s: int, k: int, room: int, kit: Dictionary, out: Array) -> Room:
	var r: = Room.new()
	r.blk = blk
	r.L = L
	r.s = s
	r.k = k
	r.room = room
	r.kit = kit
	r.out = out
	r.y = L.floor_y(k) + (0.025 if k == 0 else 0.0)
	var q: = L.room_rect(s, room)
	var last: = L.sections.size() - 1
	var west: = room == PanelLayout.Room.W_YARD or room == PanelLayout.Room.S_W
	var east: = room == PanelLayout.Room.E_YARD or room == PanelLayout.Room.S_E
	var f: = PanelLayout.FACADE_T * 0.5
	var c: = PanelLayout.CROSS_T * 0.5
	r.u0 = q.position.x + ((f if s == 0 else c) if west else c)
	r.u1 = q.end.x - ((f if s == last else c) if east else c)
	var yard: = room == PanelLayout.Room.W_YARD or room == PanelLayout.Room.E_YARD
	if yard:
		r.v0 = f
		r.v1 = PanelLayout.YARD_V - PanelLayout.HALL_T * 0.5
		r.hv = r.v1
		r.wv = r.v0
	else:
		r.v0 = PanelLayout.HALL_V + PanelLayout.HALL_T * 0.5
		r.v1 = PanelLayout.DEPTH - f
		r.hv = r.v0
		r.wv = r.v1
	r.sgn = signf(r.wv - r.hv)
	r.burnt = 0.93 if blk.room_burnt(s, mini(k, L.storeys - 1), room) else 0.0
	r.level = REAL.level(L, s, k, room)
	r.rng = _rng(L, s, k, room, 1)
	return r


static func _flats(blk, L: PanelLayout, s: int, k: int, kit: Dictionary, out: Array) -> void :
	var real_ground: bool = k == 0 and not L.ground_of.is_empty()
	if real_ground:
		_fittings(blk, L, s, kit, out)
	var join: int = L.joined(s, k)
	for room in [PanelLayout.Room.W_YARD, PanelLayout.Room.E_YARD, PanelLayout.Room.S_W, PanelLayout.Room.S_MID, PanelLayout.Room.S_E]:
		var r: = _room(blk, L, s, k, room, kit, out)
		if real_ground:
			_ground_floor(r, join)
		elif room == PanelLayout.Room.S_MID:
			_kitchen(r, join)
		elif k == 0 and room == PanelLayout.Room.E_YARD:
			pass
		else:
			var d: = LOOKS._dice(L.seed, s, k, room, 31)
			var big: bool = join == room
			if r.burnt > 0.0:
				_burnt(r)
			elif big:
				if d < 0.8:
					_living(r, true)
				else:
					_war_room(r)
			elif d < 0.4:
				_bedroom(r)
			elif d < 0.58:
				_kids(r)
			elif d < 0.78:
				_living(r, false)
			elif d < 0.9:
				_study(r)
			else:
				_war_room(r)
		_litter(r, join)



static func _blind(r: Room, join: int) -> Array:
	var lo_bay: = r.room == PanelLayout.Room.S_E and join == PanelLayout.Room.S_E
	var hi_bay: = r.room == PanelLayout.Room.S_W and join == PanelLayout.Room.S_W
	if lo_bay:
		return ["hi", "hall"]
	if hi_bay:
		return ["lo", "hall"]
	return ["lo", "hi"] if r.rng.randf() < 0.5 else ["hi", "lo"]


static func _pick(r: Room, a: Array) -> String:
	return String(a[r.rng.randi() % a.size()])


static func _jit(r: Room, d: float) -> float:
	return r.rng.randf_range( - d, d)



static func _hang(r: Room, wall: String, along: float, carpet: float) -> void :
	if r.burnt > 0.0 or not _wall_stands(r, wall, along):
		return
	if r.rng.randf() < carpet:
		_wall(r, _pick(r, ["wallrug_a", "wallrug_b"]), wall, along, 0.005, 0.4)
		return
	var n: = r.rng.randi_range(1, 2)
	for i in n:
		var nm: = _pick(r, ["frame_a", "frame_b", "frame_c", "frame_d", "mirror"])

		var lift: = minf(r.rng.randf_range(1.02, 1.12), UNDER_CUT - _size(r.kit, nm).y)
		_wall(r, nm, wall, along + (float(i) - 0.5 * float(n - 1)) * 0.85, 0.004, lift, WHITE, 0, Vector3.ONE, 0.0)



static func _on(r: Room, what: Array, wall: String, along: float, h: float, gap: float, turn: = 0.0) -> void :
	if r.burnt > 0.0:
		return
	_wall(r, _pick(r, what), wall, along, gap, h, WHITE, 0, Vector3.ONE, turn + _jit(r, 0.25))


static func _living(r: Room, big: bool) -> void :
	var join: = r.L.joined(r.s, r.k)
	var w: = _blind(r, join if big else -1)
	var a: String = w[0]
	var b: String = w[1]
	var at: = 2.35 + _jit(r, 0.15)
	var sofa: = _pick(r, ["sofa_a", "sofa_b", "sofa_c", "daybed", "sofa_a"])
	var st: = WHITE
	if sofa == "sofa_b":
		st = [Color(0.8, 0.74, 0.62, 0), Color(0.55, 0.6, 0.5, 0), Color(0.64, 0.46, 0.42, 0), Color(0.52, 0.56, 0.64, 0)][r.rng.randi() % 4]
	_wall(r, sofa, a, at, 0.05, 0.0, st)
	_hang(r, a, at, 0.6)
	_wall(r, _pick(r, ["sidetable", "nightstand_a", "plantstand", "nightstand_b"]), a, at - 1.32, 0.05)
	_on(r, ["lamp", "oil_lamp", "vase", "clock", "plant_b", "books"], a, at - 1.32, 0.55, 0.1)
	if sofa != "sofa_c" and r.rng.randf() < 0.45:
		_wall(r, "pillows", a, at + 0.3, 0.16, 0.4, WHITE, 0, Vector3(0.8, 0.8, 0.8), 0.3)

	if b == "hall":

		var far_u: = 0.75 if a == "hi" else (r.u1 - r.u0) - 0.75
		_wall(r, _pick(r, ["bookcase_a", "wardrobe_a", "cab_blue", "wardrobe_b"]), "hall", far_u, 0.03)
	else:
		match r.rng.randi() % 4:
			0:
				_wall(r, "cab_hutch", b, 1.3, 0.03)
				_tv(r, b, 3.0)
			1:
				_wall(r, "bookcase_a", b, 0.95, 0.03)
				_wall(r, "bookcase_b", b, 2.16, 0.03)
				_tv(r, b, 3.45)
			2:
				_wall(r, _pick(r, ["wardrobe_a", "wardrobe_b"]), b, 0.98, 0.03)
				_wall(r, "commode_b", b, 2.55, 0.03)
				_on(r, ["tv_b", "boombox", "clock", "vase"], b, 2.55, 0.84, 0.1)
				_hang(r, b, 2.55, 0.0)
			_:
				_wall(r, "drawers_tall", b, 1.0, 0.03)
				_tv(r, b, 2.6)
				_wall(r, _pick(r, ["plant_a", "plant_c", "plantstand"]), b, 3.75, 0.12)

	var ru: = r.mid_u()
	var rv: = r.hv + r.sgn * 2.45
	_rug(r, ru, rv, ["rug_a", "rug_b"], 0.85)
	var corner: = 0.72 if a == "lo" else (r.u1 - r.u0) - 0.72
	if r.rng.randf() < 0.7:
		_wall(r, _pick(r, ["armchair_a", "armchair_b", "armchair_c", "lounge"]), "hall", corner, 0.1, 0.0, WHITE, 0, Vector3.ONE, 
			(0.5 if a == "lo" else -0.5) * (1.0 if r.sgn > 0.0 else -1.0))
	if r.rng.randf() < 0.6:
		_wall(r, _pick(r, ["plant_a", "plant_c", "table_low", "nightstand_b"]), "win", 2.9 + _jit(r, 0.1), 0.06)



static func _tv(r: Room, wall: String, along: float) -> void :
	_wall(r, "tvstand", wall, along, 0.04)
	if r.rng.randf() < 0.85:
		_wall(r, _pick(r, ["tv_a", "tv_b"]), wall, along - 0.2 + _jit(r, 0.1), 0.08, 0.5, Color(1, 1, 1, r.burnt))
	if r.rng.randf() < 0.5:
		_on(r, ["books", "vase", "clock", "radio"], wall, along + 0.52, 0.5, 0.1)


static func _rug(r: Room, u: float, v: float, what: Array, share: float) -> void :
	if r.burnt > 0.0 or r.rng.randf() > share:
		return
	var along_u: = r.rng.randf() < 0.6
	var t: = r.rng.randf_range(0.86, 1.02)
	_floor(r, _pick(r, what), u, v, (PI * 0.5 if along_u else 0.0) + _jit(r, 0.06), Color(t, t, t, 0))


static func _bed(r: Room, wall: String, along: float) -> void :
	var bed: = _pick(r, ["bed_wood_a", "bed_wood_b", "bed_iron_a", "bed_iron_b", "bed_wood_a"])
	var head: = 1 if r.rng.randf() < 0.5 else -1
	_wall(r, bed, wall, along, 0.04, 0.0, WHITE, head)
	_hang(r, wall, along, 0.55)

	var t_at: = along - float(head) * 1.28
	if t_at > 0.35 and t_at < r.depth() - 0.5:
		_wall(r, _pick(r, ["nightstand_a", "nightstand_b", "sidetable"]), wall, t_at, 0.05)
		_on(r, ["lamp", "books", "clock", "oil_lamp", "jug"], wall, t_at, 0.55, 0.1)


static func _bedroom(r: Room) -> void :
	var w: = _blind(r, -1)
	_bed(r, w[0], 2.35 + _jit(r, 0.12))
	_wall(r, _pick(r, ["wardrobe_a", "wardrobe_b", "wardrobe_c", "wardrobe_a"]), w[1], 0.98, 0.03, 0.0, _wood(r))
	_wall(r, _pick(r, ["commode_a", "commode_b", "cab_low"]), w[1], 2.62, 0.03)
	_on(r, ["vase", "clock", "books", "tv_b", "boombox"], w[1], 2.45, 0.88, 0.12)
	_hang(r, w[1], 2.62, 0.0)
	_rug(r, r.mid_u(), r.hv + r.sgn * 2.4, ["rug_b", "rug_a"], 0.7)
	if r.rng.randf() < 0.6:
		_chair(r, r.u0 + 2.9, r.wv - r.sgn * 0.45, r.rng.randf_range(0.0, TAU))
	if r.rng.randf() < 0.45:
		_wall(r, _pick(r, ["suitcase", "basket", "box_a", "crate_a"]), "hall", (0.7 if w[0] == "lo" else (r.u1 - r.u0) - 0.7), 0.06)


static func _kids(r: Room) -> void :
	var w: = _blind(r, -1)
	_wall(r, _pick(r, ["bed_wood_b", "bed_iron_a"]), w[0], 2.35, 0.04, 0.0, WHITE, 1)
	_hang(r, w[0], 2.35, 0.35)
	_wall(r, _pick(r, ["bed_iron_a", "bed_wood_b", "daybed"]), w[1], 2.75, 0.04, 0.0, WHITE, 1 if r.rng.randf() < 0.5 else -1)
	_wall(r, _pick(r, ["wardrobe_c", "cab_blue", "bookcase_b"]), w[1], 0.85, 0.03)
	_wall(r, "desk_school", "win", 2.9, 0.08)
	_chair(r, r.u0 + 2.9, r.wv - r.sgn * 0.85, 0.0 if r.sgn < 0.0 else PI)
	_wall(r, "shelf_small", w[0], 0.75, 0.04)
	_rug(r, r.mid_u(), r.hv + r.sgn * 2.4, ["rug_b", "rug_c"], 0.8)


static func _study(r: Room) -> void :
	var w: = _blind(r, -1)
	_wall(r, "bookcase_a", w[0], 0.95, 0.03)
	_wall(r, "bookcase_b", w[0], 2.16, 0.03)
	_wall(r, "bookcase_a", w[0], 3.35, 0.03)
	_wall(r, _pick(r, ["desk_office", "table_a"]), w[1], 2.4, 0.45)
	_wall(r, _pick(r, ["chair_c", "chair_a", "lounge"]), w[1], 2.4, 0.06)
	_on(r, ["laptop", "lamp", "radio", "books"], w[1], 2.2, 0.76, 0.62)
	_wall(r, _pick(r, ["drawers_tall", "cabinet_steel", "commode_a"]), w[1], 0.8, 0.03)
	_rug(r, r.mid_u(), r.hv + r.sgn * 2.4, ["rug_b", "rug_a"], 0.5)
	_floor(r, "papers_a", r.mid_u() + _jit(r, 0.6), r.mid_v() + _jit(r, 0.5), r.rng.randf_range(0.0, TAU))



static func _war_room(r: Room) -> void :
	var w: = _blind(r, r.L.joined(r.s, r.k) if r.L.joined(r.s, r.k) == r.room else -1)
	_wall(r, _pick(r, ["bed_iron_c", "bed_iron_b"]), w[0], 1.45, 0.04, 0.0, WHITE, 1)
	_wall(r, _pick(r, ["bed_iron_c", "bed_iron_b"]), w[0], 3.5, 0.04, 0.0, WHITE, -1)
	if w[1] == "hall":
		_wall(r, "stovedrum", "hall", (r.u1 - r.u0) - 0.7 if w[0] == "lo" else 0.7, 0.15)
	else:
		_wall(r, "stovedrum", w[1], 2.6, 0.22)
		_wall(r, "crates", w[1], 1.0, 0.06, 0.0, WHITE, 0, Vector3(0.95, 0.9, 0.7))
		_wall(r, _pick(r, ["crate_a", "box_a", "generator"]), w[1], 3.7, 0.08)
	_wall(r, "jerrycan", "hall", 0.5, 0.06)
	_wall(r, "gas", "hall", (r.u1 - r.u0) - 0.45, 0.06)
	_floor(r, "blanket_floor", r.mid_u() + _jit(r, 0.8), r.hv + r.sgn * 2.2, r.rng.randf_range(0.0, TAU))
	_wall(r, "box_a", "win", 2.7, 0.06, 0.0, WHITE, 0, Vector3.ONE, 0.3)
	_on(r, ["cans", "cans_b", "kettle"], "win", 3.2, 0.0, 0.2)



static func _burnt(r: Room) -> void :
	var w: = _blind(r, -1)
	_wall(r, "bed_iron_c", w[0], 2.4, 0.1, 0.0, WHITE, 1, Vector3.ONE, _jit(r, 0.2))
	_wall(r, _pick(r, ["wardrobe_a", "commode_a", "bookcase_b", "cab_low"]), w[1], 1.2, 0.05)
	if r.rng.randf() < 0.6:
		_wall(r, _pick(r, ["armchair_b", "chair_a", "tvstand"]), w[1], 3.0, 0.2, 0.0, WHITE, 0, Vector3.ONE, _jit(r, 0.5))
	_floor(r, "debris_c", r.mid_u() + _jit(r, 1.0), r.mid_v() + _jit(r, 0.8), r.rng.randf_range(0.0, TAU), Color(0.62, 0.6, 0.58, 0))


static func _wood(r: Room) -> Color:
	var c: Color = WOOD_TINT[r.rng.randi() % WOOD_TINT.size()]
	return Color(c.r, c.g, c.b, 0.0)


static func _chair(r: Room, u: float, v: float, turn: float) -> void :
	_floor(r, _pick(r, ["chair_a", "chair_b", "chair_c", "chair_d", "stool_a", "stool_b"]), u, v, turn)



static func _kitchen(r: Room, join: int) -> void :
	var wall: = "hi" if join == PanelLayout.Room.S_W else "lo"
	if join < 0:
		wall = "hi" if r.rng.randf() < 0.5 else "lo"
	var ut: Color = UNIT_TINT[r.rng.randi() % UNIT_TINT.size()]
	var c: = Color(ut.r, ut.g, ut.b, 0.0)
	var at: = 0.36
	_wall(r, "fridge", wall, at, 0.03, 0.0, WHITE)
	at += 0.31 + 0.27
	_wall(r, "stove", wall, at, 0.03)
	_on(r, ["pot", "kettle", "pan"], wall, at - 0.1, 0.86, 0.16)
	_on(r, ["pot", "pan"], wall, at + 0.12, 0.86, 0.3)
	at += 0.27 + 0.36
	_wall(r, "unit_sink", wall, at, 0.02, 0.0, c)
	at += 0.36 + 0.26
	_wall(r, "unit_drawers", wall, at, 0.02, 0.0, c)
	_on(r, ["microwave", "boombox", "cans_b", "bowl"], wall, at, 0.85, 0.08)
	at += 0.26 + 0.41
	if at + 0.4 < r.depth() - 0.75:
		_wall(r, "unit_doors", wall, at, 0.02, 0.0, c)
		_on(r, ["tea", "jug", "cans", "bowl", "gallon"], wall, at, 0.85, 0.12)
	if join >= 0:
		var mid: = (r.u1 - r.u0) * 0.5
		_wall(r, _pick(r, ["table_cloth", "table_a", "table_round"]), "hall", mid, 0.1)
		_on(r, ["tea", "jug", "cans", "bowl", "kettle"], "hall", mid + _jit(r, 0.2), 0.77, 0.42)
		_floor(r, _pick(r, ["chair_a", "chair_b", "stool_a"]), r.u0 + mid - 0.45, r.hv + r.sgn * 1.12, (0.0 if r.sgn < 0.0 else PI) + _jit(r, 0.4))
		if r.rng.randf() < 0.6:
			_floor(r, _pick(r, ["chair_a", "stool_b", "chair_d"]), r.u0 + mid + 0.5, r.hv + r.sgn * 1.16, (0.0 if r.sgn < 0.0 else PI) + _jit(r, 
				0.5))
	if r.rng.randf() < 0.6:
		_rug(r, r.mid_u() + (0.3 if wall == "lo" else -0.3), r.hv + r.sgn * 2.5, ["rug_c"], 1.0)
	if r.rng.randf() < 0.5:
		_wall(r, _pick(r, ["bin", "bucket", "churn", "crate_b"]), "win", 2.45 if wall == "lo" else 0.35, 0.08)



static func _ground_floor(r: Room, _join: int) -> void :
	var g: = r.L.ground(r.s)
	if r.burnt > 0.0:
		_floor(r, "debris_c", r.mid_u() + _jit(r, 1.0), r.mid_v() + _jit(r, 0.8), r.rng.randf_range(0.0, TAU), Color(0.62, 0.6, 0.58, 0))
		return
	if g == PanelLayout.Ground.FLATS and r.room != PanelLayout.Room.S_MID and r.room != PanelLayout.Room.E_YARD:
		_rug(r, r.mid_u() + _jit(r, 0.3), r.mid_v() + _jit(r, 0.2), ["rug_a", "rug_b"], 0.6)
		_hang(r, "lo" if r.room == PanelLayout.Room.W_YARD or r.room == PanelLayout.Room.S_W else "hi", 2.4, 0.4)
	elif g == PanelLayout.Ground.SHOP or g == PanelLayout.Ground.HALL:
		if r.rng.randf() < 0.5:
			_floor(r, _pick(r, ["papers_a", "papers_b"]), r.mid_u() + _jit(r, 1.5), r.mid_v() + _jit(r, 1.0), r.rng.randf_range(0.0, TAU))



static func _litter(r: Room, join: int) -> void :
	var lv: = r.level if r.level < 3 else 1
	var n: = 1 + lv + (2 if r.burnt > 0.0 else 0)
	for i in n:
		if r.rng.randf() < 0.3:
			continue

		var u: float
		var v: float
		if r.rng.randf() < 0.7:
			u = r.u0 + 0.45 if r.rng.randf() < 0.5 else r.u1 - 0.45
			v = r.rng.randf_range(r.v0 + 0.5, r.v1 - 0.5)
		else:
			u = r.rng.randf_range(r.u0 + 0.5, r.u1 - 0.5)
			v = r.rng.randf_range(r.v0 + 0.5, r.v1 - 0.5)
		var sc: = r.rng.randf_range(0.7, 1.1)
		var d: = _pick(r, ["debris_a", "debris_b", "debris_d", "debris_d"] if lv < 2 else ["debris_a", "debris_b", "debris_c", "debris_d"])
		_floor(r, d, u, v, r.rng.randf_range(0.0, TAU), Color(0.66, 0.64, 0.62, 0) if r.burnt > 0.0 else WHITE, 0.0, Vector3(sc, sc, sc))
	if r.burnt > 0.0:
		return
	for i in 2:
		if r.rng.randf() < 0.36:
			_floor(r, _pick(r, ["papers_b", "clothes_a", "clothes_b", "books_floor", "papers_a"]), r.rng.randf_range(r.u0 + 0.8, r.u1 - 0.8), 
				r.rng.randf_range(r.v0 + 0.8, r.v1 - 0.8), r.rng.randf_range(0.0, TAU))

	if r.k > 0 and r.room != PanelLayout.Room.S_MID and r.rng.randf() < 0.1 + 0.1 * float(lv):
		_floor(r, "doorleaf", r.u0 + (r.u1 - r.u0) * 0.5 + _jit(r, 0.25), r.hv + r.sgn * r.rng.randf_range(1.15, 1.5), _jit(r, 0.5), 
			DOORS[(r.L.seed + r.k) % DOORS.size()])





static func _fittings(blk, L: PanelLayout, s: int, kit: Dictionary, out: Array) -> void :
	var rng: = _rng(L, s, 0, 0, 5)
	var y: = L.floor_y(0) + 0.025
	var g: = L.ground(s)
	for f: Array in L.ground_fittings(s):
		var rect: Rect2 = f[0]
		var h: = float(f[1])
		var room: Vector2i = L.room_at_local(rect.get_center())
		var burnt: = 0.93 if room.y >= 0 and blk.room_burnt(s, 0, room.y) else 0.0
		var c: = L.room_rect(s, maxi(room.y, 0)).get_center()
		var name: = ""
		var tint: = WHITE
		match String(f[2]):
			"wardrobe":
				name = ["wardrobe_a", "wardrobe_b", "wardrobe_c"][rng.randi() % 3]
			"lockers":
				name = "lockers_wide" if maxf(rect.size.x, rect.size.y) > 1.0 else "lockers"
				tint = [Color(1, 1, 1, 0), Color(0.75, 0.82, 0.95, 0), Color(0.95, 0.92, 0.85, 0)][rng.randi() % 3]
			"table":
				name = "table_long" if g == PanelLayout.Ground.HALL else ["table_a", "table_cloth"][rng.randi() % 2]
			"bench":
				name = "workbench" if g == PanelLayout.Ground.WORKS else "bench_a"
			"sofa":
				name = ["sofa_a", "sofa_b", "sofa_c"][rng.randi() % 3]
			"dresser":
				name = ["commode_b", "commode_a", "cab_low"][rng.randi() % 3]
			"counter":
				name = "counter"
			"post":
				name = "postboxes"
			"shelving":
				name = "shelving"
			"gondola":
				name = ["gondola_a", "gondola_b"][rng.randi() % 2]
			"racking":
				name = "racking"
			"crate":
				name = "crates"
			"pallet":
				name = "pallet"
			"boiler":
				name = "boiler"
			"drums":
				name = "drums"
		tint.a = burnt
		_fill(out, L, kit, y, name, rect, h, c, tint)
		if burnt > 0.0:
			continue
		if name == "counter" and rng.randf() < 0.7:
			_top(out, L, kit, y, "register", rect, h, c, rng)
		elif name.begins_with("table_") and rng.randf() < 0.7:
			_top(out, L, kit, y, ["tea", "cans", "jug", "bowl"][rng.randi() % 4], rect, h, c, rng)
		elif name.begins_with("comm") and rng.randf() < 0.7:
			_top(out, L, kit, y, ["tv_b", "vase", "clock", "boombox"][rng.randi() % 4], rect, h, c, rng)

		if name.begins_with("table_"):
			var lng: = rect.size.x >= rect.size.y
			for side: float in [-1.0, 1.0]:
				if rng.randf() < 0.35:
					continue
				var u: = rect.get_center().x + (rng.randf_range(-0.35, 0.35) * rect.size.x if lng else side * (rect.size.x * 0.5 + 0.12))
				var v: = rect.get_center().y + (side * (rect.size.y * 0.5 + 0.12) if lng else rng.randf_range(-0.35, 0.35) * rect.size.y)
				_put(out, L, kit, y, ["chair_a", "stool_a", "stool_c", "chair_e"][rng.randi() % 4], u, v, 0.0 if lng else - side, 
					- side if lng else 0.0, 0.0, Vector3.ONE, WHITE, true, rng.randf_range(-0.3, 0.3))



static func _fill(out: Array, L: PanelLayout, kit: Dictionary, y: float, name: String, rect: Rect2, h: float, c: Vector2, tint: Color) -> void :
	if not kit.has(name):
		return
	var size: = _size(kit, name)
	var lo: Vector3 = kit[name]["lo"]
	var hi: Vector3 = kit[name]["hi"]
	var along_u: = rect.size.x >= rect.size.y
	var zl: = Z_LONG.has(name)
	var m: = rect.get_center()
	var du: = 0.0
	var dv: = 0.0
	var sc: = Vector3.ONE

	var x_on_u: = along_u != zl
	if x_on_u:
		dv = 1.0 if c.y >= m.y else -1.0
		sc = Vector3(rect.size.x / size.x, 1.0, rect.size.y / size.z)
	else:
		du = 1.0 if c.x >= m.x else -1.0
		sc = Vector3(rect.size.y / size.x, 1.0, rect.size.x / size.z)
	sc.x = clampf(sc.x, 0.55, 1.5)
	sc.z = clampf(sc.z, 0.55, 1.6)
	sc.y = clampf(h / size.y, 0.8, 1.25)

	var ox: = - (lo.x + hi.x) * 0.5 * sc.x
	var oz: = - (lo.z + hi.z) * 0.5 * sc.z
	var z: = (L.u_dir() * du + L.v_dir() * dv).normalized()
	var x: = Vector3.UP.cross(z)
	var at: = L.to_world(m.x, m.y, y) + x * ox + z * oz
	out.append([name, Transform3D(Basis(x * sc.x, Vector3.UP * sc.y, z * sc.z), at), tint, true])



static func _top(out: Array, L: PanelLayout, kit: Dictionary, y: float, name: String, rect: Rect2, h: float, c: Vector2, 
		rng: RandomNumberGenerator) -> void :
	var along_u: = rect.size.x >= rect.size.y
	var m: = rect.get_center()
	var slide: = rng.randf_range(-0.28, 0.28)
	var u: = m.x + (slide * rect.size.x if along_u else 0.0)
	var v: = m.y + (0.0 if along_u else slide * rect.size.y)
	var du: = 0.0 if along_u else (1.0 if c.x >= m.x else -1.0)
	var dv: = (1.0 if c.y >= m.y else -1.0) if along_u else 0.0
	_put(out, L, kit, y, name, u, v, du, dv, h, Vector3.ONE, WHITE, true, rng.randf_range(-0.2, 0.2))




static func _mall(blk, L: PanelLayout, s: int, k: int, kit: Dictionary, out: Array) -> void :
	var sec: = L.sections[s]
	var rng: = _rng(L, s, k, 0, 9)
	var y: = L.floor_y(k) + (0.025 if k == 0 else 0.0)
	var burnt: = 0.93 if blk.room_burnt(s, mini(k, L.storeys - 1), PanelLayout.Room.S_W) else 0.0
	var t: = Color(1, 1, 1, burnt)
	if not L.open_floors():
		for room in [PanelLayout.Room.W_YARD, PanelLayout.Room.E_YARD, PanelLayout.Room.S_W, PanelLayout.Room.S_E]:
			var r: = _room(blk, L, s, k, room, kit, out)
			if k == 0:
				for wall: String in ["lo", "hi"]:
					_wall(r, "shelving", wall, 2.4, 0.03)
				_wall(r, "counter", "hall", 1.1, 0.1)
			else:
				for wall: String in ["lo", "hi"]:
					_wall(r, "desk_office", wall, 2.4, 0.5)
					_wall(r, "chair_c", wall, 2.4, 0.06)
				_wall(r, "cabinet_steel", "lo", 0.6, 0.03)
			_litter(r, -1)
		return
	if k == 0:
		for f: Array in L.mall_fittings(s):
			var rect: Rect2 = f[0]
			var name: = "gondola_a" if rng.randf() < 0.5 else "gondola_b"
			match String(f[2]):
				"desk":
					name = "counter_long"
				"down":
					name = "spill"
			var c: = Vector2(rect.get_center().x, PanelLayout.DEPTH * 0.5)
			_fill(out, L, kit, y, name, rect, float(f[1]), c, t)
			if name == "counter_long" and burnt <= 0.0:
				_top(out, L, kit, y, "register", rect, float(f[1]), c, rng)
	else:
		for band in 2:
			var vm: = PanelLayout.YARD_V * 0.5 if band == 0 else (PanelLayout.HALL_V + PanelLayout.DEPTH) * 0.5
			for u_mid: float in [1.5, 4.5, 10.5, 13.5]:
				if rng.randf() < 0.3:
					continue
				var off: = 1.0 if rng.randf() < 0.5 else -1.0
				var u: = sec.u0 + u_mid
				var v: = vm + off * 0.55
				_put(out, L, kit, y, "desk_office", u, v, 0.0, off, 0.0, Vector3.ONE, t)
				_put(out, L, kit, y, ["chair_c", "lounge", "chair_e"][rng.randi() % 3], u + rng.randf_range(-0.2, 0.2), v - off * 0.62, 0.0, off, 0.0, 
					Vector3.ONE, t, true, rng.randf_range(-0.6, 0.6))
				if burnt <= 0.0:
					_put(out, L, kit, y, ["laptop", "lamp", "radio", "books"][rng.randi() % 4], u + rng.randf_range(-0.35, 0.35), v, 0.0, off, 0.75, 
						Vector3.ONE, WHITE, false)
					if rng.randf() < 0.4:
						_put(out, L, kit, y, "papers_b", u + rng.randf_range(-1.0, 1.0), v + off * 1.1, 0.0, 1.0, 0.0, Vector3.ONE, WHITE, false, 
							rng.randf_range(0.0, TAU))
		if rng.randf() < 0.75:
			_put(out, L, kit, y, "cabinet_steel", sec.u0 + PanelLayout.FLAT_W - 0.38, PanelLayout.YARD_V * 0.5, -1.0, 0.0, 0.0, Vector3.ONE, t)
	for i in (4 if burnt > 0.0 else 2):
		if rng.randf() > 0.6:
			continue
		_put(out, L, kit, y, ["debris_a", "debris_b", "debris_c", "debris_d"][rng.randi() % 4], sec.u0 + rng.randf_range(0.5, 
			PanelLayout.SECTION_L - 1.3), rng.randf_range(0.6, PanelLayout.DEPTH - 1.4), 0.0, 1.0, 0.0, Vector3.ONE, Color(0.6, 0.6, 0.6, 0) if 
			burnt > 0.0 else WHITE, true, rng.randf_range(0.0, TAU))




static func _windows(blk, L: PanelLayout, s: int, k: int, kit: Dictionary, out: Array) -> void :
	var rng: = _rng(L, s, k, 0, 13)
	var y: = L.floor_y(k) + (0.025 if k == 0 else 0.0)
	for wi in L.walls.size():
		var w: PanelLayout.Wall = L.walls[wi]
		if w.section != s or not w.exterior:
			continue
		for o: Dictionary in L.openings(w, k):
			var hole: = int(o.hole)

			var d_cur: = rng.randf()
			var d_tone: = rng.randi()
			var d_pot: = rng.randf()
			var d_glass: = rng.randf()
			var d_one: = rng.randf()
			if hole != PanelLayout.Hole.WINDOW and hole != PanelLayout.Hole.BALCONY:
				continue
			var burnt: bool = L.is_burnt(w, int(o.i), k)
			var b: = 0.93 if burnt else 0.0
			var framed: bool = blk.opening_framed(wi, k, int(o.i))
			var at: = float(o.at)

			var inward: = Vector2.ZERO
			var p: = Vector2.ZERO
			var ht: = w.t * 0.5
			match w.side:
				PanelLayout.Side.YARD:
					inward = Vector2(0, 1)
					p = Vector2(w.a.x + at, w.a.y + ht)
				PanelLayout.Side.STREET:
					inward = Vector2(0, -1)
					p = Vector2(w.a.x + at, w.a.y - ht)
				PanelLayout.Side.GABLE_LO:
					inward = Vector2(1, 0)
					p = Vector2(w.a.x + ht, w.a.y + at)
				PanelLayout.Side.GABLE_HI:
					inward = Vector2(-1, 0)
					p = Vector2(w.a.x - ht, w.a.y + at)
			var flat_use: String = LOOKS.use_of(L, s, k, int(o.room))
			if framed and hole == PanelLayout.Hole.WINDOW:
				_put(out, L, kit, y, "radiator", p.x + inward.x * 0.085, p.y + inward.y * 0.085, inward.x, inward.y, 0.09, Vector3.ONE, Color(0.9, 
					0.9, 0.88, b))
				_put(out, L, kit, y, "sill", p.x, p.y, inward.x, inward.y, float(o.lo) - 0.004, Vector3.ONE, Color(1, 1, 1, b), false)
				if not burnt and d_pot < 0.24 and (flat_use == "flat" or flat_use == "kitchen"):
					_put(out, L, kit, y, "plant_b" if d_pot < 0.14 else "flowerpot", p.x + inward.x * 0.1 + inward.y * (d_one - 0.5) * 0.9, 
						p.y + inward.y * 0.1 + inward.x * (d_one - 0.5) * 0.9, inward.x, inward.y, float(o.lo) + 0.03, Vector3.ONE, WHITE, false)

			if framed and not burnt and not L.mall and (flat_use == "flat" or flat_use == "kitchen") and d_cur < 0.62:
				var c: Color = CLOTH[d_tone % CLOTH.size()]
				for side: float in [-1.0, 1.0]:
					if side > 0.0 and d_one < 0.18:
						continue
					var off: = float(o.w) * 0.5 + 0.1
					_put(out, L, kit, y, "curtain_a" if d_one < 0.6 else "curtain_b", p.x + inward.x * 0.09 + absf(inward.y) * side * off, 
						p.y + inward.y * 0.09 + absf(inward.x) * side * off, inward.x, inward.y, 0.24, Vector3.ONE, Color(c.r, c.g, c.b, 0.0))

			if not burnt and not L.has_glass(w, int(o.i), k) and d_glass < 0.6:
				_put(out, L, kit, y, "glass_floor", p.x + inward.x * 0.7, p.y + inward.y * 0.7, inward.x, inward.y, 0.0, Vector3.ONE, WHITE, false, 
					d_tone * 0.01)


static func _hall(blk, L: PanelLayout, s: int, k: int, kit: Dictionary, out: Array) -> void :
	var rng: = _rng(L, s, k, 0, 17)
	var y: = L.floor_y(k) + (0.025 if k == 0 else 0.0)
	var sec: = L.sections[s]
	var f0: = PanelLayout.YARD_V + PanelLayout.HALL_T * 0.5
	var f1: = PanelLayout.HALL_V - PanelLayout.HALL_T * 0.5

	if k > 0:
		for wi in L.walls.size():
			var w: PanelLayout.Wall = L.walls[wi]
			if w.section != s or w.exterior or not w.along_u():
				continue
			for d: Dictionary in L.doorways(w, k):
				if int(d.neg) == PanelLayout.Room.STAIR or int(d.pos) == PanelLayout.Room.STAIR:
					continue
				var u: = w.a.x + float(d.at)
				var hw: = float(d.w) * 0.5
				if not _piece_at(blk, L, s, k, u - hw - 0.15, w.a.y, y + 1.0) or not _piece_at(blk, L, s, k, u + hw + 0.15, w.a.y, y + 1.0):
					continue
				var t: Color = DOORS[(L.seed + k) % DOORS.size()]
				_put(out, L, kit, y, "doorframe", u, w.a.y, 0.0, 1.0, 0.0, Vector3(float(d.w) / 1.25, 1.0, 1.0), t, true)

				if rng.randf() < 0.45:
					var hs: = 1.0 if w.a.y < (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5 else -1.0
					_put(out, L, kit, y, "rug_d", u + rng.randf_range(-0.1, 0.1), w.a.y + hs * 0.42, 0.0, 1.0, 0.0, Vector3.ONE, Color(0.7, 0.66, 0.6, 
						0), false, rng.randf_range(-0.1, 0.1))

	for spot: Array in [[1.1, 0], [4.9, 0], [10.2, 0], [13.9, 0], [1.2, 1], [5.2, 1], [7.5, 1], [10.0, 1], [13.8, 1]]:
		var d: = rng.randf()
		var pick: = rng.randi()
		var j: = rng.randf_range(-0.25, 0.25)
		var low: = int(spot[1]) == 0
		if k == 0 and L.ground(s) == PanelLayout.Ground.HALL:
			continue
		if int(spot[1]) == 1 and float(spot[0]) == 7.5 and L.joined(s, k) < 0:
			continue
		var u: = sec.u0 + float(spot[0]) + j
		var face: = 1.0 if low else -1.0
		var wall_v: = f0 if low else f1
		if d < 0.3:
			var name: String = ["box_a", "crate_a", "bin", "bucket", "suitcase", "crate_b", "crate_c", "churn", "basket", "gas", "stool_a", 
				"box_a"][pick % 12]
			var size: = _size(kit, name)
			var dep: = minf(size.x, size.z) if name != "suitcase" else size.z
			var turn_z: = size.z > size.x + 0.02
			var off: = 0.05 + dep * 0.5
			if turn_z:
				_put(out, L, kit, y, name, u, wall_v + face * off, face, 0.0)
			else:
				_put(out, L, kit, y, name, u, wall_v + face * off, 0.0, face)
		elif d < 0.42 and _piece_at(blk, L, s, k, u, wall_v - face * 0.05, y + 1.1):
			_put(out, L, kit, y, "meterbox", u, wall_v + face * 0.02, 0.0, face, 1.08, Vector3(1, 1, 0.5))
		elif d < 0.7:
			var sc: = 0.6 + 0.4 * rng.randf()
			_put(out, L, kit, y, ["debris_d", "debris_b", "debris_a"][pick % 3], u, wall_v + face * 0.32, 0.0, 1.0, 0.0, Vector3(sc, sc, sc), WHITE, 
				false, float(pick % 628) * 0.01)
		elif d < 0.78:
			_put(out, L, kit, y, "papers_b", u, (f0 + f1) * 0.5 + j, 0.0, 1.0, 0.0, Vector3.ONE, WHITE, false, float(pick % 628) * 0.01)
