class_name PanelLayout
extends RefCounted














































const STOREY_H: = 2.8
const SLAB_T: = 0.22
const FACADE_T: = 0.32


const CROSS_T: = 0.2
const HALL_T: = 0.2
const SILL: = 0.95
const WIN_HEAD: = 2.35
const WIN_W: = 1.45


const DOOR_GROUND: = 2.2
const DOOR_UP: = 1.25
const STAIR_MOUTH: = 2.4
const DOOR_HEAD: = 2.2
const ENTRANCE_W: = 2.3
const ENTRANCE_HEAD: = 2.35


const PARAPET_H: = 1.05

const HUT_H: = 2.55
const HUT_DOOR: = 1.6
const PLINTH_H: = 0.55

const FLAT_W: = 6.0
const STAIR_W: = 3.0
const SECTION_L: = FLAT_W * 2.0 + STAIR_W
const DEPTH: = 12.0

const YARD_V: = 5.0
const HALL_V: = 7.4


const LANDING_V: = 3.4
const HALF_V: = 1.2

const FLIGHT_W: = 1.32
const WINDOW_PITCH: = 3.0
const BALCONY_D: = 1.05
const BALCONY_W: = 2.9


const BURNT_LO: = 0.08
const BURNT_HI: = 0.3
const WAR_BURNT: = 0.16

const GABLE_I: = 5

enum Room{W_YARD, STAIR, E_YARD, HALL, S_W, S_MID, S_E}
const ROOMS: = 7
enum Side{YARD, STREET, GABLE_LO, GABLE_HI}

enum Hole{WINDOW, BALCONY, STAIR_WINDOW, ENTRANCE}

enum Finish{PANEL_WHITE, PANEL_GREY, PANEL_CREAM, BRICK_SAND, BRICK_RED, TILE, DESERT_RENDER, DESERT_BLOCK}
const FINISH_NAME: = ["panel white", "panel grey", "panel cream", "brick sand", "brick red", "tile", "desert render", 
	"desert block"]


class Wall:
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO
	var t: = 0.2

	var section: = 0
	var exterior: = false

	var side: = -1

	var bearing: = true


	var doors: Array = []

	func along_u() -> bool:
		return absf(b.x - a.x) > absf(b.y - a.y)

	func length() -> float:
		return a.distance_to(b)


class Section:
	var index: = 0
	var u0: = 0.0
	var u1: = 0.0

	var balcony: = []

	var tint: = PackedColorArray()


var rect: = Rect2()
var long_x: = true

var yard_lo: = true
var storeys: = 5
var sections: Array[Section] = []
var walls: Array[Wall] = []
var finish: = Finish.PANEL_WHITE
var seed: = 0
var length: = 0.0


var glass_share: = 0.22

var burnt_share: = 0.18

var glazed_share: = 0.35



var war: = 0


var mall: = false

const SHOP_W: = 2.4










static var old_mall_rooms: bool = UserArgs.args.has("--oldmallrooms")

const OPEN_PIER: = 0.55
const OPEN_W: = FLAT_W - OPEN_PIER * 2.0
const OPEN_MID_W: = STAIR_W - 0.7

var unit_of: = PackedInt32Array()



func open_floors() -> bool:
	return mall and not old_mall_rooms



















enum Ground{FLATS, SHOP, HALL, WORKS}
const GROUND_NAME: = ["flats", "shop", "hall", "works"]
static var old_ground: bool = UserArgs.args.has("--oldblockground")

var ground_of: = PackedInt32Array()

const GROUND_PIER: = 0.55









static var flats_on: bool = not UserArgs.args.has("--oldblockflats")




func joined_room(s: int) -> int:
	if not flats_on or mall or open_floors():
		return -1
	return Room.S_W if ((s + int(seed)) & 1) == 0 else Room.S_E



func joined(s: int, k: int) -> int:
	var j: = joined_room(s)
	if j < 0 or (k == 0 and ground(s) != Ground.FLATS):
		return -1
	return j



func ground(s: int) -> int:
	if mall or s < 0 or s >= ground_of.size():
		return Ground.FLATS
	return ground_of[s]


func _deal_ground() -> void :
	ground_of = PackedInt32Array()
	if mall or old_ground:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed * 67 + 911
	ground_of.resize(sections.size())
	for s in sections.size():
		var r: = rng.randf()
		ground_of[s] = Ground.FLATS if r < 0.3 else (Ground.SHOP if r < 0.62 else (Ground.HALL if r < 0.84 else Ground.WORKS))






func ground_fittings(s: int) -> Array:
	var out: Array = []
	if mall or s < 0 or s >= ground_of.size():
		return out
	var u0: float = sections[s].u0
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed * 71 + s * 1049

	var things: Array = []

	things.append([14.4, 1.6, 0.35, 1.4, 1.2, "post", 0.9])
	match ground(s):
		Ground.FLATS:
			things.append([0.25, 1.9, 0.6, 1.2, 1.9, "wardrobe", 0.85])
			things.append([3.3, 2.5, 1.4, 0.6, 0.8, "table", 0.7])
			things.append([0.25, 8.7, 0.6, 1.2, 1.9, "wardrobe", 0.85])
			things.append([3.4, 9.5, 1.7, 0.8, 0.8, "sofa", 0.7])
			things.append([6.15, 8.6, 0.6, 1.5, 0.9, "dresser", 0.75])
			things.append([14.15, 8.7, 0.6, 1.2, 1.9, "wardrobe", 0.85])
			things.append([10.0, 9.5, 1.5, 0.7, 0.8, "table", 0.6])
		Ground.SHOP:
			things.append([4.5, 7.65, 1.4, 0.6, 1.0, "counter", 1.0])
			things.append([9.15, 7.65, 1.45, 0.6, 1.0, "counter", 1.0])
			things.append([0.25, 8.6, 0.5, 1.9, 1.9, "shelving", 0.9])
			things.append([14.25, 8.6, 0.5, 1.9, 1.9, "shelving", 0.9])
			things.append([2.1, 8.6, 0.6, 1.9, 1.5, "gondola", 0.85])
			things.append([7.2, 8.5, 0.6, 2.0, 1.5, "gondola", 0.85])
			things.append([0.3, 2.0, 1.1, 1.0, 1.1, "crate", 0.85])
			things.append([0.3, 3.2, 1.1, 1.0, 1.1, "crate", 0.6])
			things.append([4.7, 2.2, 1.1, 1.2, 1.4, "pallet", 0.8])
		Ground.HALL:
			things.append([1.3, 1.8, 2.0, 0.75, 0.8, "table", 0.9])
			things.append([3.2, 3.3, 2.0, 0.75, 0.8, "table", 0.9])
			things.append([1.3, 8.3, 2.0, 0.75, 0.8, "table", 0.9])
			things.append([3.2, 9.7, 2.0, 0.75, 0.8, "table", 0.9])
			things.append([0.25, 3.6, 0.5, 0.9, 1.9, "lockers", 0.8])
			things.append([0.25, 7.75, 0.5, 0.9, 1.9, "lockers", 0.8])
			things.append([6.15, 8.6, 0.6, 1.5, 0.9, "dresser", 0.8])
			things.append([14.15, 8.7, 0.6, 1.2, 1.9, "lockers", 0.85])
			things.append([10.0, 9.6, 1.7, 0.6, 0.8, "bench", 0.7])
		Ground.WORKS:
			things.append([4.6, 1.6, 1.1, 1.1, 1.9, "boiler", 1.0])
			things.append([4.6, 3.0, 1.1, 1.1, 1.9, "boiler", 0.8])
			things.append([0.3, 2.2, 0.7, 1.8, 0.9, "bench", 0.85])
			things.append([0.3, 8.4, 1.1, 1.0, 1.1, "crate", 0.85])
			things.append([0.3, 9.6, 1.1, 1.0, 1.1, "crate", 0.6])
			things.append([6.15, 8.4, 0.55, 1.9, 1.9, "racking", 0.85])
			things.append([14.2, 8.4, 0.55, 2.0, 1.9, "racking", 0.85])
			things.append([10.0, 9.4, 1.3, 0.9, 0.9, "drums", 0.75])
	for f: Array in things:

		var there: = rng.randf() < float(f[6])
		if there:
			out.append([Rect2(u0 + float(f[0]), float(f[1]), float(f[2]), float(f[3])), float(f[4]), String(f[5])])
	return out

var _rng: = RandomNumberGenerator.new()

var _reach: Array[Vector2] = []




func as_mall() -> void :
	mall = true


	var had_ground: = not ground_of.is_empty()
	ground_of = PackedInt32Array()
	if had_ground and old_mall_rooms:
		_lay_walls()
	if old_mall_rooms:
		for sec in sections:
			for k in storeys:
				if k < sec.balcony.size():
					sec.balcony[k] = [false, false]
				for room in [Room.W_YARD, Room.E_YARD, Room.S_W, Room.S_E, Room.S_MID]:
					sec.tint[k * ROOMS + room] = _shop_paint() if k == 0 else _office_paint()
		glass_share = clampf(glass_share + 0.1, 0.0, 0.5)
		return


	_deal_units()
	_lay_walls()
	for sec in sections:
		for k in storeys:
			if k < sec.balcony.size():
				sec.balcony[k] = [false, false]
	var n_units: = (unit_of[unit_of.size() - 1] + 1) if not unit_of.is_empty() else 0
	for u in n_units:
		for k in storeys:
			var paint: = _shop_paint() if k == 0 else _office_paint()
			for sec in sections:
				if unit_of[sec.index] != u:
					continue
				for room in [Room.W_YARD, Room.E_YARD, Room.S_W, Room.S_E, Room.S_MID, Room.HALL, Room.STAIR]:
					sec.tint[k * ROOMS + room] = paint
	glass_share = clampf(glass_share + 0.1, 0.0, 0.5)



func _deal_units() -> void :
	var n: = sections.size()
	unit_of.resize(n)
	var s: = 0
	var u: = 0
	while s < n:
		var left: = n - s
		var r: = _rng.randf()
		var take: = 2
		if left >= 3 and r < 0.34:
			take = 3
		elif r > 0.82:
			take = 1
		take = mini(take, left)
		for i in take:
			unit_of[s + i] = u
		s += take
		u += 1







const GONDOLA_H: = 1.5
const GONDOLA_DOWN_H: = 0.62
const DESK_H: = 1.02


func mall_fittings(s: int) -> Array:
	var out: Array = []
	if not open_floors() or s < 0 or s >= sections.size():
		return out
	var sec: = sections[s]
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed * 59 + s * 1031

	for u_mid: float in [WINDOW_PITCH, WINDOW_PITCH * 4.0]:
		for band in 2:
			var pick: = rng.randf()
			if pick < 0.14:
				continue
			var v0: = 1.4 if band == 0 else HALL_V + 1.2
			var v1: = YARD_V - 1.4 if band == 0 else DEPTH - 1.2
			var h: = GONDOLA_H
			var kind: = "gondola"
			if pick > 0.84:
				h = GONDOLA_DOWN_H
				kind = "down"
			out.append([Rect2(sec.u0 + u_mid - 0.3, v0, 0.6, v1 - v0), h, kind])
	out.append([Rect2(sec.u0 + FLAT_W + 0.35, HALL_V + 1.3, STAIR_W - 0.7, 0.6), DESK_H, "desk"])
	return out




func _shared_wall(s: int) -> bool:
	if not open_floors() or unit_of.size() != sections.size() or s + 1 >= sections.size():
		return true
	return unit_of[s] != unit_of[s + 1]


func _shop_paint() -> Color:
	var pal: = [Color(0.86, 0.85, 0.82), Color(0.8, 0.78, 0.74), Color(0.62, 0.7, 0.74), Color(0.78, 0.66, 0.52), 
		Color(0.7, 0.74, 0.64), Color(0.84, 0.76, 0.7)]
	var c: Color = pal[_rng.randi() % pal.size()]
	var j: = _rng.randf_range(-0.03, 0.03)
	return Color(c.r + j, c.g + j, c.b + j) * 0.94


func _office_paint() -> Color:
	var g: = _rng.randf_range(0.66, 0.78)
	return Color(g, g * 0.99, g * 0.96)





static func make(r: Rect2, n: int, seed_v: int, yard_on_lo: = true) -> PanelLayout:
	var L: = PanelLayout.new()
	L.seed = seed_v
	L._rng.seed = seed_v
	L.long_x = r.size.x >= r.size.y
	L.yard_lo = yard_on_lo
	L.storeys = clampi(n, 2, 12)
	var long_len: float = r.size.x if L.long_x else r.size.y
	var count: = clampi(int(floor(long_len / SECTION_L)), 1, 8)
	L.length = float(count) * SECTION_L
	var c: = r.get_center()
	if L.long_x:
		L.rect = Rect2(c.x - L.length * 0.5, c.y - DEPTH * 0.5, L.length, DEPTH)
	else:
		L.rect = Rect2(c.x - DEPTH * 0.5, c.y - L.length * 0.5, DEPTH, L.length)
	L._pick_finish()
	for s in count:
		var sec: = Section.new()
		sec.index = s
		sec.u0 = float(s) * SECTION_L
		sec.u1 = sec.u0 + SECTION_L
		L.sections.append(sec)
	L._deal_ground()
	L._lay_walls()
	L._deal_rooms()
	return L



static func length_of(count: int) -> float:
	return float(count) * SECTION_L


func _pick_finish() -> void :


	var r: = _rng.randf()
	if storeys >= 8:
		finish = Finish.TILE if r < 0.45 else (Finish.PANEL_WHITE if r < 0.8 else Finish.PANEL_GREY)
	elif r < 0.38:
		finish = Finish.PANEL_WHITE
	elif r < 0.6:
		finish = Finish.PANEL_GREY
	elif r < 0.74:
		finish = Finish.PANEL_CREAM
	elif r < 0.9:
		finish = Finish.BRICK_SAND
	else:
		finish = Finish.BRICK_RED
	glass_share = _rng.randf_range(0.08, 0.34)
	burnt_share = burnt_share_of(seed)
	glazed_share = _rng.randf_range(0.15, 0.55)





static func burnt_share_of(seed_v: int) -> float:
	return lerpf(BURNT_LO, BURNT_HI, float(((seed_v & 65535) >> 10) & 63) / 63.0)


func _lay_walls() -> void :
	walls.clear()
	_reach.clear()
	var n: = sections.size()
	for sec in sections:
		var u0: = sec.u0
		var u1: = sec.u1
		var s: = sec.index
		var uw: = u0 + FLAT_W
		var ue: = uw + STAIR_W

		_wall(s, Vector2(u0, 0.0), Vector2(u1, 0.0), FACADE_T, true, Side.YARD)
		_wall(s, Vector2(u0, DEPTH), Vector2(u1, DEPTH), FACADE_T, true, Side.STREET)


		var open: = open_floors()
		for end in 2:
			var u: = u0 if end == 0 else u1
			var at_block_end: = (end == 0 and s == 0) or (end == 1 and s == n - 1)
			if at_block_end:
				_wall(s, Vector2(u, 0.0), Vector2(u, DEPTH), FACADE_T, true, 
					Side.GABLE_LO if end == 0 else Side.GABLE_HI)
			elif _shared_wall(s if end == 1 else s - 1):
				var uh: = u + CROSS_T * 0.25 * (1.0 if end == 0 else -1.0)
				_wall(s, Vector2(uh, 0.0), Vector2(uh, YARD_V), CROSS_T * 0.5, false, -1)
				_wall(s, Vector2(uh, HALL_V), Vector2(uh, DEPTH), CROSS_T * 0.5, false, -1)


		var gnd: = ground(s)

		var join: int = joined_room(s)
		if not open:
			for u in [uw, ue]:
				_wall(s, Vector2(u, 0.0), Vector2(u, YARD_V), CROSS_T, false, -1)
				var cw: = _wall(s, Vector2(u, HALL_V), Vector2(u, DEPTH), CROSS_T, false, -1)
				var bay: float = DEPTH - HALL_V - GROUND_PIER * 2.0

				var joins_here: bool = (join == Room.S_W and u == uw) or (join == Room.S_E and u == ue)
				var up_w: float = bay if joins_here else 0.0


				var gnd_w: float = bay if (gnd == Ground.SHOP or (joins_here and gnd == Ground.FLATS)) else 0.0
				if gnd_w > 0.0 or up_w > 0.0:
					cw.doors.append([(DEPTH - HALL_V) * 0.5, gnd_w, up_w, 
						Room.S_MID if u == uw else Room.S_E, Room.S_W if u == uw else Room.S_MID])
		if open:

			var wy: = _wall(s, Vector2(u0, YARD_V), Vector2(u1, YARD_V), HALL_T, false, -1)
			wy.doors.append([FLAT_W * 0.5, OPEN_W, OPEN_W, Room.HALL, Room.W_YARD])
			wy.doors.append([FLAT_W + STAIR_W * 0.5, STAIR_MOUTH, STAIR_MOUTH, Room.HALL, Room.STAIR])
			wy.doors.append([FLAT_W + STAIR_W + FLAT_W * 0.5, OPEN_W, OPEN_W, Room.HALL, Room.E_YARD])
			var ws: = _wall(s, Vector2(u0, HALL_V), Vector2(u1, HALL_V), HALL_T, false, -1)
			ws.doors.append([FLAT_W * 0.5, OPEN_W, OPEN_W, Room.S_W, Room.HALL])
			ws.doors.append([FLAT_W + STAIR_W * 0.5, OPEN_MID_W, OPEN_MID_W, Room.S_MID, Room.HALL])
			ws.doors.append([FLAT_W + STAIR_W + FLAT_W * 0.5, OPEN_W, OPEN_W, Room.S_E, Room.HALL])
			continue


		var west_w: float = OPEN_W if gnd == Ground.HALL else DOOR_GROUND
		var w: = _wall(s, Vector2(u0, YARD_V), Vector2(u1, YARD_V), HALL_T, false, -1)
		w.doors.append([FLAT_W * 0.5, west_w, DOOR_UP, Room.HALL, Room.W_YARD])
		w.doors.append([FLAT_W + STAIR_W * 0.5, STAIR_MOUTH, STAIR_MOUTH, Room.HALL, Room.STAIR])
		w.doors.append([FLAT_W + STAIR_W + FLAT_W * 0.5, DOOR_GROUND, DOOR_UP, Room.HALL, Room.E_YARD])
		w = _wall(s, Vector2(u0, HALL_V), Vector2(u1, HALL_V), HALL_T, false, -1)
		w.doors.append([FLAT_W * 0.5, west_w, DOOR_UP, Room.S_W, Room.HALL])

		w.doors.append([FLAT_W + STAIR_W * 0.5, 0.0 if (join >= 0 and gnd == Ground.FLATS) else DOOR_GROUND, 
			0.0 if join >= 0 else DOOR_UP, Room.S_MID, Room.HALL])
		w.doors.append([FLAT_W + STAIR_W + FLAT_W * 0.5, DOOR_GROUND, DOOR_UP, Room.S_E, Room.HALL])













func end_reach(wi: int) -> Vector2:
	if FaceFix.old:
		return Vector2.ZERO
	if _reach.size() != walls.size():
		_reach.clear()
		for w in walls:
			_reach.append(_end_reach(w))
	return _reach[wi]


func _end_reach(w: Wall) -> Vector2:
	if w.exterior:
		if not w.along_u():
			return Vector2( - FACADE_T * 0.5, - FACADE_T * 0.5)
		return Vector2(FACADE_T * 0.5 if minf(w.a.x, w.b.x) <= 0.01 else 0.0, 
			FACADE_T * 0.5 if maxf(w.a.x, w.b.x) >= length - 0.01 else 0.0)
	return Vector2( - _met_at(w, w.a), - _met_at(w, w.b))




func _met_at(w: Wall, at: Vector2) -> float:
	var best: = 0.0
	for o in walls:
		if o == w or o.along_u() == w.along_u():
			continue
		var on: bool
		if o.along_u():
			on = absf(at.y - o.a.y) < 0.01 and at.x >= minf(o.a.x, o.b.x) - 0.01\
			and at.x <= maxf(o.a.x, o.b.x) + 0.01
		else:
			on = absf(at.x - o.a.x) < 0.01 and at.y >= minf(o.a.y, o.b.y) - 0.01\
			and at.y <= maxf(o.a.y, o.b.y) + 0.01
		if on:
			best = maxf(best, o.t * 0.5)
	return best


func _wall(s: int, a: Vector2, b: Vector2, t: float, ext: bool, side: int) -> Wall:
	var w: = Wall.new()
	w.section = s
	w.a = a
	w.b = b
	w.t = t
	w.exterior = ext
	w.side = side
	walls.append(w)
	return w




func _deal_rooms() -> void :
	for sec in sections:
		sec.tint.resize(storeys * ROOMS)
		sec.balcony.clear()
		for k in storeys:
			var west: = _wallpaper()
			var east: = _wallpaper()
			sec.tint[k * ROOMS + Room.W_YARD] = west
			sec.tint[k * ROOMS + Room.S_W] = _shade(west)
			sec.tint[k * ROOMS + Room.E_YARD] = east
			sec.tint[k * ROOMS + Room.S_E] = _shade(east)
			sec.tint[k * ROOMS + Room.S_MID] = _shade(_wallpaper())

			sec.tint[k * ROOMS + Room.STAIR] = Color(0.44, 0.54, 0.5)
			sec.tint[k * ROOMS + Room.HALL] = Color(0.46, 0.53, 0.56) if (k + seed) % 2 == 0\
			else Color(0.52, 0.5, 0.42)
			var bw: = k > 0 and _rng.randf() < 0.82
			var be: = k > 0 and _rng.randf() < 0.82
			sec.balcony.append([bw, be])


func _wallpaper() -> Color:

	var pal: = [Color(0.78, 0.72, 0.58), Color(0.63, 0.7, 0.6), Color(0.6, 0.68, 0.72), 
		Color(0.72, 0.6, 0.58), Color(0.75, 0.64, 0.45), Color(0.68, 0.66, 0.62), 
		Color(0.7, 0.74, 0.66), Color(0.8, 0.76, 0.7)]
	var c: Color = pal[_rng.randi() % pal.size()]
	var j: = _rng.randf_range(-0.04, 0.04)

	var g: = (c.r + c.g + c.b) / 3.0
	c = c.lerp(Color(g, g, g * 0.97), 0.38) * 0.92
	return Color(c.r + j, c.g + j, c.b + j)


func _shade(c: Color) -> Color:
	var j: = _rng.randf_range(-0.06, 0.03)
	return Color(clampf(c.r + j, 0.0, 1.0), clampf(c.g + j * 0.8, 0.0, 1.0), clampf(c.b + j * 0.6, 0.0, 1.0))





func to_world(u: float, v: float, y: = 0.0) -> Vector3:
	var vv: = v if yard_lo else DEPTH - v
	if long_x:
		return Vector3(rect.position.x + u, y, rect.position.y + vv)
	return Vector3(rect.position.x + vv, y, rect.position.y + u)



func to_local(p: Vector3) -> Vector2:
	var u: float
	var vv: float
	if long_x:
		u = p.x - rect.position.x
		vv = p.z - rect.position.y
	else:
		u = p.z - rect.position.y
		vv = p.x - rect.position.x
	return Vector2(u, vv if yard_lo else DEPTH - vv)



func u_dir() -> Vector3:
	return Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)


func v_dir() -> Vector3:
	var d: = Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0)
	return d if yard_lo else - d



func world_rect(r: Rect2) -> Rect2:
	var a: = to_world(r.position.x, r.position.y)
	var b: = to_world(r.end.x, r.end.y)
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z))
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z))
	return Rect2(lo, hi - lo)




func room_rect(s: int, room: int) -> Rect2:
	var sec: = sections[s]
	var u0: = sec.u0
	var uw: = u0 + FLAT_W
	var ue: = uw + STAIR_W
	var u1: = sec.u1
	match room:
		Room.W_YARD:
			return Rect2(u0, 0.0, FLAT_W, YARD_V)
		Room.STAIR:
			return Rect2(uw, 0.0, STAIR_W, YARD_V)
		Room.E_YARD:
			return Rect2(ue, 0.0, u1 - ue, YARD_V)
		Room.HALL:
			return Rect2(u0, YARD_V, SECTION_L, HALL_V - YARD_V)
		Room.S_W:
			return Rect2(u0, HALL_V, FLAT_W, DEPTH - HALL_V)
		Room.S_MID:
			return Rect2(uw, HALL_V, STAIR_W, DEPTH - HALL_V)
		_:
			return Rect2(ue, HALL_V, u1 - ue, DEPTH - HALL_V)



func room_at_local(q: Vector2) -> Vector2i:
	if q.x < 0.0 or q.x > length or q.y < 0.0 or q.y > DEPTH:
		return Vector2i(-1, -1)
	var s: = clampi(int(floor(q.x / SECTION_L)), 0, sections.size() - 1)
	var du: = q.x - sections[s].u0
	if q.y >= YARD_V and q.y < HALL_V:
		return Vector2i(s, Room.HALL)
	var col: = 0 if du < FLAT_W else (1 if du < FLAT_W + STAIR_W else 2)
	if q.y < YARD_V:
		return Vector2i(s, [Room.W_YARD, Room.STAIR, Room.E_YARD][col])
	return Vector2i(s, [Room.S_W, Room.S_MID, Room.S_E][col])



func storey_of_y(y: float) -> int:
	return clampi(int(floor((y + 0.9) / STOREY_H)), 0, storeys)


func floor_y(k: int) -> float:
	return float(k) * STOREY_H


func roof_y() -> float:
	return float(storeys) * STOREY_H




func openings(w: Wall, k: int) -> Array:
	var out: Array = []
	if not w.exterior:
		return out
	if w.side == Side.GABLE_LO or w.side == Side.GABLE_HI:

		var mid: = (YARD_V + HALL_V) * 0.5
		if k == 0:
			out.append({"at": mid, "w": DOOR_GROUND, "lo": 0.0, "hi": ENTRANCE_HEAD, 
				"hole": Hole.ENTRANCE, "room": Room.HALL, "i": GABLE_I})
		else:
			out.append({"at": mid, "w": WIN_W, "lo": SILL, "hi": WIN_HEAD, 
				"hole": Hole.WINDOW, "room": Room.HALL, "i": GABLE_I})
		return out
	var sec: = sections[w.section]
	for i in 5:
		var at: = WINDOW_PITCH * (float(i) + 0.5)
		var room: = -1
		var hole: = Hole.WINDOW


		if mall and k == 0 and i != 2:
			if w.side == Side.YARD:
				room = [Room.W_YARD, Room.W_YARD, Room.STAIR, Room.E_YARD, Room.E_YARD][i]
			else:
				room = [Room.S_W, Room.S_W, Room.S_MID, Room.S_E, Room.S_E][i]
			out.append({"at": at, "w": SHOP_W, "lo": 0.0, "hi": ENTRANCE_HEAD, "hole": Hole.ENTRANCE, "room": room, 
				"i": i})
			continue
		if w.side == Side.YARD:
			room = [Room.W_YARD, Room.W_YARD, Room.STAIR, Room.E_YARD, Room.E_YARD][i]
			if i == 2:
				hole = Hole.STAIR_WINDOW


			if i == 3 and k == 0:
				hole = Hole.ENTRANCE
		else:
			room = [Room.S_W, Room.S_W, Room.S_MID, Room.S_E, Room.S_E][i]

			if k == 0:
				var g: = ground(w.section)
				if (g == Ground.SHOP and (i == 1 or i == 3)) or (g == Ground.WORKS and i == 1):
					hole = Hole.ENTRANCE

			if k > 0 and k < sec.balcony.size():
				if i == 1 and sec.balcony[k][0]:
					hole = Hole.BALCONY
				elif i == 3 and sec.balcony[k][1]:
					hole = Hole.BALCONY
		var lo: = SILL
		var hi: = WIN_HEAD
		var wide: = WIN_W
		if hole == Hole.ENTRANCE:
			lo = 0.0
			hi = ENTRANCE_HEAD
			wide = ENTRANCE_W
		elif hole == Hole.BALCONY:
			lo = 0.0
		out.append({"at": at, "w": wide, "lo": lo, "hi": hi, "hole": hole, "room": room, "i": i})
	return out



func doorways(w: Wall, k: int) -> Array:
	var out: Array = []
	for d: Array in w.doors:
		var wide: float = float(d[1]) if k == 0 else float(d[2])

		if wide <= 0.01:
			continue
		out.append({"at": float(d[0]), "w": wide, "pos": int(d[3]), "neg": int(d[4])})
	return out






func stair_geometry(s: int) -> Dictionary:
	var sec: = sections[s]
	var inner0: = sec.u0 + FLAT_W + CROSS_T * 0.5
	var inner1: = sec.u0 + FLAT_W + STAIR_W - CROSS_T * 0.5
	var well: = inner1 - inner0 - FLIGHT_W * 2.0
	var a0: = inner0
	var b0: = inner0 + FLIGHT_W + well
	return {
		"inner": Vector2(inner0, inner1), 
		"a": Vector2(a0, a0 + FLIGHT_W), 
		"b": Vector2(b0, b0 + FLIGHT_W), 
		"landing": Rect2(inner0, LANDING_V, inner1 - inner0, YARD_V - HALL_T * 0.5 - LANDING_V), 
		"half": Rect2(inner0, FACADE_T * 0.5, inner1 - inner0, HALF_V - FACADE_T * 0.5), 
		"run": LANDING_V - HALF_V, 
	}







func stair_points(s: int, k: int) -> PackedVector3Array:
	var g: = stair_geometry(s)
	var ua: float = (g.a.x + g.a.y) * 0.5
	var ub: float = (g.b.x + g.b.y) * 0.5
	var um: float = (g.inner.x + g.inner.y) * 0.5
	var y0: = floor_y(k)
	var yh: = y0 + STOREY_H * 0.5
	var y1: = floor_y(k + 1)
	var land_v: = _landing_v()
	var turn_v: = (FACADE_T * 0.5 + HALF_V) * 0.5
	var out: = PackedVector3Array()
	out.append(to_world(um, land_v, y0))
	out.append(to_world(ua, LANDING_V + 0.05, y0))
	out.append(to_world(ua, HALF_V - 0.05, yh))
	out.append(to_world(um, turn_v, yh))
	out.append(to_world(ub, HALF_V - 0.05, yh))
	out.append(to_world(ub, LANDING_V + 0.05, y1))
	out.append(to_world(um, land_v, y1))
	return out


func _landing_v() -> float:
	return (LANDING_V + YARD_V - HALL_T * 0.5) * 0.5




func landing_point(s: int, k: int) -> Vector3:
	var g: = stair_geometry(s)
	var um: float = (g.inner.x + g.inner.y) * 0.5
	return to_world(um, _landing_v(), floor_y(k))



func hall_point(s: int, k: int, u: = -1.0) -> Vector3:
	var g: = stair_geometry(s)
	var um: float = (g.inner.x + g.inner.y) * 0.5 if u < 0.0 else u
	return to_world(um, (YARD_V + HALL_V) * 0.5, floor_y(k))



func entrance_out(s: int) -> Vector3:
	var sec: = sections[s]
	return to_world(sec.u0 + WINDOW_PITCH * 3.5, -1.6, 0.0)



func entrance_at(s: int) -> float:
	return sections[s].u0 + WINDOW_PITCH * 3.5




func roof_door(s: int) -> Vector3:
	var g: = stair_geometry(s)
	var um: float = (g.inner.x + g.inner.y) * 0.5
	return to_world(um, YARD_V + 0.9, roof_y())



func hut_h() -> float:
	return HUT_H + (0.8 if storeys >= 8 else 0.0)






func hut_parts(s: int) -> Array:
	var sec: = sections[s]
	var uw: = sec.u0 + FLAT_W
	var ue: = uw + STAIR_W
	var um: = (uw + ue) * 0.5
	var top: = roof_y()
	var hy1: = top + hut_h()
	var pt: = FACADE_T
	var dh: = HUT_DOOR * 0.5
	return [
		[uw, - pt * 0.5, ue, pt * 0.5, top, hy1, "-v"], 
		[uw - 0.1, 0.0, uw + 0.1, YARD_V, top, hy1, "-u"], 
		[ue - 0.1, 0.0, ue + 0.1, YARD_V, top, hy1, "+u"], 
		[uw + 0.1, YARD_V - 0.1, um - dh, YARD_V + 0.1, top, hy1, "+v"], 
		[um + dh, YARD_V - 0.1, ue - 0.1, YARD_V + 0.1, top, hy1, "+v"], 
		[um - dh, YARD_V - 0.1, um + dh, YARD_V + 0.1, top + 2.15, hy1, "+v"], 
		[uw - 0.2, - pt * 0.5 - 0.1, ue + 0.2, YARD_V + 0.2, hy1, hy1 + 0.14, "up"], 
	]



func dir_of(name: String) -> Vector3:
	match name:
		"-v":
			return - v_dir()
		"+v":
			return v_dir()
		"-u":
			return - u_dir()
		"+u":
			return u_dir()
	return Vector3.UP




func roof_lane_v() -> float:
	return (HALL_V + DEPTH) * 0.5





static func win_hash(seed_v: int, side: int, col: int, k: int) -> float:
	var h: int = (seed_v & 65535) * 73856093
	h = (h ^ ((side + 1) * 19349663)) & 4294967295
	h = (h ^ ((col + 7) * 83492791)) & 4294967295
	h = (h ^ ((k + 3) * 2654435761)) & 4294967295
	h = (h ^ (h >> 13)) & 4294967295
	h = (h * 1540483477) & 4294967295
	h = (h ^ (h >> 15)) & 4294967295
	return float(h & 65535) / 65535.0



func window_col(w: Wall, i: int) -> int:
	if i == GABLE_I:
		return -1 if w.side == Side.GABLE_LO else 999
	return w.section * 5 + i


func is_burnt(w: Wall, i: int, k: int) -> bool:
	return win_hash(seed, w.side, window_col(w, i), k) < burnt_share + float(war) * WAR_BURNT


func has_glass(w: Wall, i: int, k: int) -> bool:
	var h: = win_hash(seed ^ 695, w.side, window_col(w, i), k)
	return not is_burnt(w, i, k) and h < glass_share * (1.0 - float(war) * 0.28)


func summary() -> String:
	var uses: = ""
	for g in ground_of:
		uses += (", ground " if uses == "" else "/") + String(GROUND_NAME[g])
	return "%d sections x %d storeys, %.0f x %.0f m, %s%s" % [sections.size(), storeys, 
		length, DEPTH, FINISH_NAME[finish], uses]
