class_name HousePlan
extends RefCounted






























static var on: bool = not UserArgs.args.has("--oldhouseplan")


const SMALL: = 9.6

const BACK_SHARE: = 0.38
const BACK_MIN: = 4.0
const BACK_MAX: = 5.6
const BIG: = 16.0

const DEEP_MIN: = 5.6

const CUT_ONE: = 0.62
const CUT_A: = 0.34
const CUT_B: = 0.68

const NEAR: = 0.27
const FAR: = 0.73

const WINDOW_KEEP: = 0.4
const DOOR_KEEP: = 0.9

enum Role{ANY, LIVING, KITCHEN, BEDROOM, HALL}
const ROLE_NAME: = ["any", "living", "kitchen", "bedroom", "hall"]


static var planned_two: = 0
static var planned_three: = 0
static var planned_one: = 0




static func plan(gen, spans: Array) -> void :
	gen._plan = {}
	if not on or gen._b == null or gen._b.wings.size() != 1 or gen.church or gen.barn:
		return
	var r: Rect2 = gen._b.wings[0]
	var inner: Rect2 = r.grow( - BuildingGen.WALL_T)
	var long_x: bool = inner.size.x >= inner.size.y
	var length: float = inner.size.x if long_x else inner.size.y
	var deep: float = inner.size.y if long_x else inner.size.x
	var lo: float = inner.position.x if long_x else inner.position.y
	var d_lo: float = inner.position.y if long_x else inner.position.x
	if length < SMALL or deep < DEEP_MIN:
		planned_one += 1
		gen._plan = {"long_x": long_x, "cuts": [], "gaps": [], "roles": [Role.ANY]}
		return
	var h: = int(gen._country_detail_seed)
	var flip: bool = ((h >> 5) & 1) == 1
	var cuts: Array = []
	var roles: Array = []
	if length >= BIG:
		cuts = [lo + length * CUT_A, lo + length * CUT_B]
		roles = [Role.KITCHEN, Role.HALL, Role.LIVING] if flip else [Role.LIVING, Role.HALL, Role.KITCHEN]
		planned_three += 1
	else:

		var back: float = clampf(length * BACK_SHARE, BACK_MIN, BACK_MAX)
		cuts = [(lo + back + BuildingGen.WALL_T * 0.5) if flip else (lo + length - back - BuildingGen.WALL_T * 0.5)]
		roles = [Role.BEDROOM, Role.LIVING] if flip else [Role.LIVING, Role.BEDROOM]
		planned_two += 1

	var long_doors: Array = []
	var end_at: = {}
	for sp: Dictionary in spans:
		if not bool(sp.door):
			continue
		var along_long: bool = (int(sp.face) <= 1) == long_x
		if along_long:
			long_doors.append(sp)
		else:


			var high_end: bool = int(sp.face) == (3 if long_x else 1)
			var side: float = 1.0 if ((int(gen._country_detail_seed) >> (3 + int(high_end))) & 1) == 1 else -1.0
			var off: float = side * 0.24 * maxf(float(sp.len) - BuildingGen.DOOR_W, 0.0)
			sp["door_at"] = off
			end_at[high_end] = (sp.c.z if long_x else sp.c.x) + off

	long_doors.sort_custom( func(a, b): return int(a.face == gen._front) > int(b.face == gen._front))
	var rooms: Array = _spans_of(lo, length, cuts)
	var big_i: = 0
	for i in rooms.size():
		if (rooms[i].y - rooms[i].x) > (rooms[big_i].y - rooms[big_i].x):
			big_i = i
	for k in long_doors.size():
		var sp: Dictionary = long_doors[k]
		var want_room: int
		if cuts.size() == 2:
			want_room = 1
		elif k == 0:
			want_room = big_i
		else:
			want_room = 1 - big_i
		var seg: Vector2 = rooms[want_room]
		if seg.y - seg.x < BuildingGen.DOOR_W + DOOR_KEEP * 2.0:
			seg = rooms[big_i]

		var mid: float = (seg.x + seg.y) * 0.5
		var room_free: float = (seg.y - seg.x) * 0.5 - BuildingGen.DOOR_W * 0.5 - DOOR_KEEP
		if k > 0 and room_free > 0.2:
			mid += (1.0 if ((h >> (7 + k)) & 1) == 1 else -1.0) * minf(room_free, 1.4)
		var c_along: float = sp.c.x if long_x else sp.c.z
		var half: float = (float(sp.len) - BuildingGen.DOOR_W) * 0.5 - 0.5
		sp["door_at"] = clampf(mid - c_along, - half, half) if half > 0.0 else 0.0

	var gaps: Array = []
	for i in cuts.size():
		var far_side: bool = ((h >> (11 + i)) & 1) == 1
		if cuts.size() == 2:
			far_side = (i == 0) != flip


		var end_key: bool = (i == 1) if cuts.size() == 2 else (float(cuts[i]) > lo + length * 0.5)
		if end_at.has(end_key):
			far_side = float(end_at[end_key]) < d_lo + deep * 0.5
		elif cuts.size() == 1 and end_at.has( not end_key):
			far_side = float(end_at[ not end_key]) < d_lo + deep * 0.5
		var g: float = d_lo + deep * (FAR if far_side else NEAR)
		gaps.append(clampf(g, d_lo + BuildingGen.DOOR_W * 0.5 + 0.7, d_lo + deep - BuildingGen.DOOR_W * 0.5 - 0.7))
	gen._plan = {"long_x": long_x, "cuts": cuts, "gaps": gaps, "roles": roles}



static func _spans_of(lo: float, length: float, cuts: Array) -> Array:
	var out: Array = []
	var a: = lo
	for q: float in cuts:
		out.append(Vector2(a, q - BuildingGen.WALL_T * 0.5))
		a = q + BuildingGen.WALL_T * 0.5
	out.append(Vector2(a, lo + length))
	return out



static func window_ok(gen, sp: Dictionary, at: float) -> bool:
	var pl: Dictionary = gen._plan
	if pl.is_empty() or (pl.cuts as Array).is_empty():
		return true
	var long_x: bool = pl.long_x
	if (int(sp.face) <= 1) != long_x:
		return true
	var w: float = (sp.c.x if long_x else sp.c.z) + at
	for q: float in pl.cuts:
		if absf(w - q) < BuildingGen.WINDOW_W * 0.5 + BuildingGen.WALL_T * 0.5 + WINDOW_KEEP:
			return false
	return true




static func build(gen, wing_i: int, inner: Rect2) -> bool:
	var pl: Dictionary = gen._plan
	if pl.is_empty() or wing_i != 0:
		return false
	var long_x: bool = pl.long_x
	var cuts: Array = pl.cuts
	var lo: float = inner.position.x if long_x else inner.position.y
	var length: float = inner.size.x if long_x else inner.size.y
	var deep: float = inner.size.y if long_x else inner.size.x
	var d_mid: float = (inner.position.y if long_x else inner.position.x) + deep * 0.5
	for i in cuts.size():
		var q: float = cuts[i]
		var wall_c: = Vector3(q, 0.0, d_mid) if long_x else Vector3(d_mid, 0.0, q)
		var wall_dir: = Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0)
		gen._pierced_wall(wall_c, wall_dir, deep, [
			{"at": float(pl.gaps[i]) - d_mid, "w": BuildingGen.DOOR_W, "door": true}, 
		], false, Vector3.ZERO, gen._split_h)
	var roles: Array = pl.roles
	var k: = 0
	for seg: Vector2 in _spans_of(lo, length, cuts):
		var rr: Rect2
		if long_x:
			rr = Rect2(seg.x, inner.position.y, seg.y - seg.x, inner.size.y)
		else:
			rr = Rect2(inner.position.x, seg.x, inner.size.x, seg.y - seg.x)
		gen._add_room(rr)
		gen._b.rooms[gen._b.rooms.size() - 1].role = int(roles[k]) if k < roles.size() else Role.ANY
		k += 1
	return true
