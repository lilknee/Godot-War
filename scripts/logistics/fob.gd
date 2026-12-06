class_name Fob
extends Node3D













































static var PAD: float = 14.0 if UserArgs.args.has("--oldfob") else (15.6 if UserArgs.args.has("--nohescofob") else 17.7)

const STRUCTURE_LIFT: = 0.003
















const BUILD_LABOUR: = 3.0
const BUILD_WORK: = float(PAD_CELLS) * TrenchNet.DIG_TIME / BUILD_SPEED * BUILD_LABOUR



static func build_work() -> float:
	var w: = BUILD_WORK
	return w * CREW_LABOUR if crew_on() else w




















const CREW_LABOUR: = 2.0
const CREW_EXP: = 2.0 / 3.0
const CREW_MAX: = 16


static func crew_on() -> bool:
	return SupplyNet.rule_on("--nofobcrew")







const BUILD_CREW: = 6






const BUILD_CALL: = 44.0



const GROW_MIN: = 0.02













const SETTLE_WEIGHT: = 1.0

const RING_CELLS: = 5









const PAD_CELLS: = 4













const BUILD_SPEED: = 5.0






const AMMO_MAX: = 12.0


static func ammo_max() -> float:
	return RtsSettings.i().fob_ammo_max





static func ammo_drain() -> float:
	var s: = RtsSettings.i()
	return s.fob_ammo_max / maxf(s.fob_ammo_drain_time, 1.0)


static func ammo_warn() -> float:
	return ammo_max() * 0.55


static func ammo_low() -> float:
	return ammo_max() * 0.2





const AMMO_DRAIN: = AMMO_MAX / 180.0

const MAX_HP: = 900.0


static func max_hp() -> float:

	return RtsSettings.i().fob_hp * (FobBunker.HP_MUL if FobBunker.enabled else 1.0)









const DISH_SLEW: = deg_to_rad(14.0)



const DISH_DWELL: = Vector2(7.0, 17.0)


const FLAG_W: = 1.55
const FLAG_H: = 0.98

var game: Node = null
var net: Node = null
var team: = 0



var force: = -1
var hp: = max_hp()





var invulnerable: = false


var last_hit_ms: = 0
var ammo: = 0.0






var capture_team: = -1
var capture_t: = 0.0





static var CAPTURE_REACH: float = PAD * 0.5 + 5.0






const DEFEND_R: = 46.0



var defenders: = 0
var contested: = false




const HALT_R: = 30.0
var halted: = false
var builders: = 0



var pad_cells: Array[Vector2i] = []


var site_cell: = Vector2i(-9999, -9999)


var _growing: = false
var pad_left: = 0



var built: = false



var _boxes: Array = []
var bunker: BuildingGen.Building = null


var house_b = null
var house: FobHouse = null

var dug: FobBunker = null


var hesco: HescoFob = null




var post: = false


var outpost: Outpost = null
var facing: = Vector2.ZERO



var og: = false












static var _models: Dictionary = {}
static var _layouts: Dictionary = {}





func faction() -> int:
	return Game.faction_of(team)


static func model_for(f: int, dug_in: = false) -> PackedScene:
	var path: = FobBunker.MODEL if dug_in else Faction.fob_model(f)
	if not _models.has(path):
		_models[path] = load(path)
	return _models[path]


static func layout_for(f: int) -> Dictionary:
	var path: = Faction.fob_layout(f)
	if not _layouts.has(path):
		_layouts[path] = JSON.parse_string(FileAccess.get_file_as_string(path))
	return _layouts[path]





var _lay: Dictionary = {}


func layout() -> Dictionary:
	if _lay.is_empty() and house != null:
		_lay = house.layout()
	if _lay.is_empty():
		if outpost != null:
			_lay = outpost.layout(faction())
		elif hesco != null:
			_lay = hesco.layout(faction())
		else:
			_lay = FobBunker.layout(faction()) if dug != null else layout_for(faction())
	return _lay




func shed_order() -> Array:
	return layout().get("shed", SHED_ORDER)


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])



func delivery_point() -> Vector3:
	return global_position + (_door if _door != Vector3.INF else _v(layout().dropoff))



var _door: = Vector3.INF


func set_door(off: Vector3) -> void :
	_door = off



func traffic_rect() -> Rect2:

	if house != null:
		return house.traffic_rect()

	if outpost != null:
		return outpost.rect()

	var h: = FobBunker.REACH + 0.4 if dug != null else 7.6

	if hesco != null:
		h = hesco.reach()
	return Rect2(Vector2(global_position.x, global_position.z)
		- Vector2.ONE * h, Vector2.ONE * h * 2.0)



func pad() -> float:
	if outpost != null:
		return outpost.pad()
	if post:
		return 15.6
	return hesco.pad() if hesco != null else PAD




static func foot_half(main: bool) -> float:
	if HescoFob.on:
		return HescoFob.reach_of(main)
	return 7.6




static func door_off(main: bool) -> float:
	if HescoFob.on:
		return HescoFob.door_of(main)
	return 13.0



func door() -> Vector2:
	if hesco != null or _door != Vector3.INF:
		var d: = delivery_point()
		return Vector2(d.x, d.z)
	return Vector2(global_position.x, global_position.z + 13.0)



static func pad_for(main: bool) -> float:
	if HescoFob.on:
		return HescoFob.pad_of(main)
	return PAD






func road_rect() -> Rect2:
	if house != null and FobHouse.stand_fix:
		return house.road_rect()
	return traffic_rect()


















static var _fix: = -1


static func fix_on() -> bool:
	if _fix < 0:
		_fix = 0 if UserArgs.args.has("--nofobfix") else 1
	return _fix == 1







static var _fill: = -1


static func west_fill() -> int:
	if _fill < 0:
		var args: = UserArgs.args
		_fill = 1 if args.has("--westfillnav") else (2 if args.has("--westfillbody") else 0)
	return _fill





const CREW_OUT: = 1.25

const CREW_RING: = 24


const ISSUE_REACH: = 2.5

const ISSUE_OUT: = 1.4


const HULL_CLEAR: = 6.0

const EVICT_OUT: = 0.12

var evicted: = 0



func in_zone(p: Vector3, pad: = 0.0) -> bool:
	return traffic_rect().grow(pad).has_point(Vector2(p.x, p.z))



func issue_gap(p: Vector3) -> float:
	if outpost != null:
		return outpost.issue_gap(p)
	var r: = traffic_rect()
	var dx: = maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0)
	var dz: = maxf(maxf(r.position.y - p.z, p.z - r.end.y), 0.0)
	return sqrt(dx * dx + dz * dz)




func issue_point(from: Vector3) -> Vector3:

	if outpost != null and outpost.built:
		return outpost.issue_point(from)


	if hesco != null and hesco.built:
		return hesco.issue_point(from)
	return _ring_point(from, ISSUE_OUT)





func approach_point(from: Vector3, clear: = ISSUE_OUT) -> Vector3:
	return _ring_point(from, clear)





func _ring_point(from: Vector3, out: float) -> Vector3:
	var h: = traffic_rect().size.x * 0.5 + out
	var c: = global_position
	var map = game.get("map") if game != null else null
	var best: = Vector3.INF
	var best_d: = INF
	var any: = Vector3.INF
	var any_d: = INF
	for side in 4:
		for k in 8:
			var q: = _ring_at(c, h, side, - h + (float(k) + 0.5) * h * 0.25)
			var d: = Vector2(q.x - from.x, q.z - from.z).length_squared()
			if d < any_d:
				any_d = d
				any = q
			if d >= best_d:
				continue
			if map != null and ( not map.covers(q) or map.is_solid_world(q)):
				continue
			best_d = d
			best = q
	return best if best != Vector3.INF else any




static func _ring_at(c: Vector3, h: float, side: int, u: float) -> Vector3:
	match side:
		0:
			return Vector3(c.x + u, 0.0, c.z - h)
		1:
			return Vector3(c.x + h, 0.0, c.z + u)
		2:
			return Vector3(c.x - u, 0.0, c.z + h)
	return Vector3(c.x - h, 0.0, c.z - u)













func crew_points() -> Array:

	if house != null:
		return house.crew_points()

	if outpost != null:
		var op_pts: = outpost.crew_points()
		if not op_pts.is_empty():
			return op_pts

	if hesco != null:
		var hp_pts: = hesco.crew_points()
		if not hp_pts.is_empty():
			return hp_pts
	var h: = traffic_rect().size.x * 0.5 + CREW_OUT
	var c: = global_position
	var map = game.get("map") if game != null else null
	var trench = game.get("trench") if game != null else null
	var open: Array = []
	var all: Array = []
	var step: = 8.0 * h / float(CREW_RING)
	for n in CREW_RING:

		var k: = (n * 7) % CREW_RING
		var s: = (float(k) + 0.5) * step
		var side: = mini(int(s / (2.0 * h)), 3)
		var q: = _ring_at(c, h, side, s - float(side) * 2.0 * h - h)
		all.append(q)
		if map != null and ( not map.covers(q) or map.is_solid_world(q)):
			continue
		if trench != null and trench.contains_point(q):
			continue
		open.append(q)
	return open if not open.is_empty() else all















func _evict() -> void :

	if dug != null:
		dug.evict()
		return

	if game == null or not ("soldiers" in game) or (_boxes.is_empty() and hesco == null) or Net.puppet():
		return
	var r: = TacticalMap.SOLDIER_RADIUS
	var out: = r + EVICT_OUT
	var rects: Array[Rect2] = []

	if hesco != null:
		rects = hesco.rects()
	if outpost != null:
		rects = outpost.rects()
	for b: Dictionary in _boxes:
		var bc: Vector3 = b.center
		var bs: Vector3 = b.size
		rects.append(Rect2(bc.x - bs.x * 0.5, bc.z - bs.z * 0.5, bs.x, bs.z))
	var room: Rect2 = bunker.rect if bunker != null else Rect2()
	var map = game.get("map")
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.get("carrier") != null:
			continue
		var p: Vector3 = s.global_position
		if p.y < -0.5:
			continue
		var here: = Vector2(p.x, p.z)
		var cands: Array[Vector2] = []
		for q: Rect2 in rects:
			if not q.grow(r).has_point(here):
				continue
			cands.append(Vector2(q.position.x - out, p.z))
			cands.append(Vector2(q.end.x + out, p.z))
			cands.append(Vector2(p.x, q.position.y - out))
			cands.append(Vector2(p.x, q.end.y + out))
		if cands.is_empty():
			continue
		for rad in [0.8, 1.3, 1.8, 2.5, 3.5, 5.0]:
			for k in 16:
				var a: = TAU * float(k) / 16.0
				cands.append(here + Vector2(cos(a), sin(a)) * rad)
		var best: = Vector2.INF
		var best_d: = INF
		for cand: Vector2 in cands:
			var d: = cand.distance_to(here)
			if d >= best_d or not _evict_ok(cand, rects, room, map):
				continue
			best_d = d
			best = cand
		if best_d < INF:
			s.global_position = Vector3(best.x, p.y, best.y)
			if s.has_method("halt"):
				s.halt()
			evicted += 1

	FobHullClear.clear(game, global_position, rects, 60.0)




func _evict_ok(c: Vector2, rects: Array[Rect2], room: Rect2, map) -> bool:
	if room.has_point(c):
		return false
	for o: Rect2 in rects:
		if o.grow(TacticalMap.SOLDIER_RADIUS).has_point(c):
			return false
	if map == null:
		return true
	var at: = Vector3(c.x, 0.0, c.y)
	return map.covers(at) and not map.is_solid_world(at)















const WEST_FILL_AT: = Vector3(-5.9625, 0.0, -1.0)
const WEST_FILL_SIZE: = Vector3(1.425, 1.65, 7.75)


func _register_west_fill(arena: Arena) -> void :
	var id: = arena.add_box(global_position + WEST_FILL_AT, WEST_FILL_SIZE, null, {
		"walk": true, "slots": false, "dress": false, "fixed": true, 
		"body": west_fill() == 2, "sight": false})
	if id < 0:
		return
	var box: Dictionary = arena.boxes[id]
	box.fob = true
	box.section = "wall_w"
	box.nav_fill = true
	_boxes.append(box)


























static var pocket_fix: = not UserArgs.args.has("--oldgather")\
and not UserArgs.args.has("--oldfobpocket")

static var _cache: = {}



var _here: Array = []
var _lanes_owed: = false
var _here_checked: = false

const POCKET_MARGIN: = 3.0
const LANE_MAX: = 3.0





const LANE_CLEAR: = 0.25

static var lanes_us: = 0







func lanes() -> Array:
	if not pocket_fix or not built or _boxes.is_empty():
		return []
	if _lanes_owed:
		_lanes_owed = false
		_find_lanes()
	if not _here_checked:
		_here_checked = true
		_here = _clear_of_map(_here)
	var out: Array = []
	for l: Array in _here:
		out.append({"a": global_position + (l[0] as Vector3), 
			"b": global_position + (l[1] as Vector3), "hw": TacticalMap.SOLDIER_RADIUS + 0.2})
	return out





static func pump_lanes(fobs: Array) -> bool:
	for f in fobs:
		if is_instance_valid(f) and (f as Fob)._lanes_owed:
			(f as Fob)._lanes_owed = false
			(f as Fob)._find_lanes()
			return true
	return false





func _clear_of_map(ls: Array) -> Array:
	var arena = game.get("arena") if game != null else null
	if arena == null or ls.is_empty():
		return ls
	var mine: = {}
	for b in _boxes:
		mine[b] = true
	var idx: PackedInt32Array = arena._near_boxes(global_position, 12.0, arena.boxes.size())
	var walls: Array[Rect2] = []
	for i in idx:
		var b: Dictionary = arena.boxes[i]
		if mine.has(b) or bool(b.get("dead", false)) or not bool(b.get("walk", true)):
			continue
		var bb: = Arena.box_aabb(b)
		if bb.size.y < TacticalMap.STEP_OVER:
			continue
		walls.append(Rect2(bb.position.x - global_position.x, bb.position.z - global_position.z, 
			bb.size.x, bb.size.z).grow(LANE_CLEAR))
	var out: Array = []
	for l: Array in ls:
		var a: = Vector2((l[0] as Vector3).x, (l[0] as Vector3).z)
		var bq: = Vector2((l[1] as Vector3).x, (l[1] as Vector3).z)
		var ok: = true
		for w: Rect2 in walls:
			if _seg_hits(w, a, bq):
				ok = false
				break
		if ok:
			out.append(l)
	return out





func _find_lanes() -> void :
	var map = game.get("map") if game != null else null
	if map == null:
		return
	var c: = TacticalMap.CELL
	var half: = 7.6 + POCKET_MARGIN
	var o: float = float(map.ORIGIN) + c * 0.5
	var off: = Vector2(fposmod(o - global_position.x + half, c), 
		fposmod(o - global_position.z + half, c))
	var key: = "%s|%.2f|%.2f" % [Faction.fob_layout(faction()), off.x, off.y]
	if _cache.has(key):
		_here = _cache[key]
		return
	var t0: = Time.get_ticks_usec()
	var rects: Array[Rect2] = []
	for spec: Dictionary in layout().boxes:
		if not spec.nav or float(_v(spec.size).y) < TacticalMap.STEP_OVER:
			continue
		var at: = _v(spec.pos)
		var size: = _v(spec.size)
		rects.append(Rect2(at.x - size.x * 0.5, at.z - size.z * 0.5, size.x, size.z))
	_here = _alley_lanes(rects, off)
	_cache[key] = _here
	lanes_us = Time.get_ticks_usec() - t0









static func _alley_lanes(rects: Array[Rect2], off: Vector2) -> Array:
	var c: = TacticalMap.CELL
	var half: = 7.6 + POCKET_MARGIN
	var lo: = Vector2( - half, - half)
	var n: = int(ceil(half * 2.0 / c)) + 1
	var sol: = PackedByteArray()
	sol.resize(n * n)
	var r: = TacticalMap.SOLDIER_RADIUS
	for b: Rect2 in rects:
		var i0: = maxi(int(ceil((b.position.x - r - lo.x - off.x) / c)), 0)
		var i1: = mini(int(floor((b.end.x + r - lo.x - off.x) / c)), n - 1)
		var j0: = maxi(int(ceil((b.position.y - r - lo.y - off.y) / c)), 0)
		var j1: = mini(int(floor((b.end.y + r - lo.y - off.y) / c)), n - 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				sol[j * n + i] = 1
	var seen: = PackedByteArray()
	seen.resize(n * n)
	var q: = PackedInt32Array()
	for j in n:
		for i in n:
			if (i == 0 or j == 0 or i == n - 1 or j == n - 1) and sol[j * n + i] == 0:
				seen[j * n + i] = 1
				q.append(j * n + i)
	var head: = 0
	while head < q.size():
		var cur: = q[head]
		head += 1
		var ci: = cur % n
		var cj: = cur / n
		for dj in range(-1, 2):
			for di in range(-1, 2):
				var ni: = ci + di
				var nj: = cj + dj
				if ni < 0 or nj < 0 or ni >= n or nj >= n or seen[nj * n + ni] == 1\
				or sol[nj * n + ni] == 1:
					continue
				if di != 0 and dj != 0 and (sol[cj * n + ni] == 1 or sol[nj * n + ci] == 1):
					continue
				seen[nj * n + ni] = 1
				q.append(nj * n + ni)

	var comp: = PackedInt32Array()
	comp.resize(n * n)
	comp.fill(-1)
	var out: Array = []
	var clear_rects: Array[Rect2] = []
	for b: Rect2 in rects:
		clear_rects.append(b.grow(LANE_CLEAR))
	var reach: = int(ceil(LANE_MAX / c))
	for j0 in n:
		for i0 in n:
			var id0: = j0 * n + i0
			if seen[id0] == 1 or sol[id0] == 1 or comp[id0] >= 0:
				continue
			var p0: = lo + off + Vector2(float(i0), float(j0)) * c
			if absf(p0.x) > 7.6 or absf(p0.y) > 7.6:
				continue

			var cells: = PackedInt32Array([id0])
			comp[id0] = out.size()
			var h2: = 0
			while h2 < cells.size():
				var cc: = cells[h2]
				h2 += 1
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var ni: int = cc % n + d.x
					var nj: int = cc / n + d.y
					if ni < 0 or nj < 0 or ni >= n or nj >= n:
						continue
					var nid: = nj * n + ni
					if seen[nid] == 1 or sol[nid] == 1 or comp[nid] >= 0:
						continue
					comp[nid] = comp[id0]
					cells.append(nid)
			var pairs: Array = []
			for cc in cells:
				var ci: = cc % n
				var cj: = cc / n
				for dj in range( - reach, reach + 1):
					for di in range( - reach, reach + 1):
						var d2: = di * di + dj * dj
						var ni: = ci + di
						var nj: = cj + dj
						if d2 > reach * reach or ni < 0 or nj < 0 or ni >= n or nj >= n\
						or seen[nj * n + ni] == 0:
							continue
						pairs.append(Vector3i(d2, cc, nj * n + ni))
			pairs.sort()
			for pr: Vector3i in pairs:
				var a: = lo + off + Vector2(float(pr.y % n), float(pr.y / n)) * c
				var b: = lo + off + Vector2(float(pr.z % n), float(pr.z / n)) * c
				var ok: = true
				for rc: Rect2 in clear_rects:
					if _seg_hits(rc, a, b):
						ok = false
						break
				if ok:
					out.append([Vector3(a.x, 0.0, a.y), Vector3(b.x, 0.0, b.y)])
					break
	return out





func pockets_of(map, margin: = POCKET_MARGIN) -> Dictionary:
	if map == null or map.solid.is_empty():
		return {}
	var r: = traffic_rect()
	var lo: Vector2i = map.world_to_fine(Vector3(r.position.x - margin, 0.0, 
		r.position.y - margin))
	var hi: Vector2i = map.world_to_fine(Vector3(r.end.x + margin, 0.0, 
		r.end.y + margin))
	var w: = hi.x - lo.x + 1
	var h: = hi.y - lo.y + 1
	var n: int = map.N
	var sol: PackedByteArray = map.solid
	var seen: = PackedByteArray()
	seen.resize(w * h)
	var q: = PackedInt32Array()
	for j in h:
		for i in w:
			if (i == 0 or j == 0 or i == w - 1 or j == h - 1)\
			and sol[(lo.y + j) * n + lo.x + i] == 0:
				seen[j * w + i] = 1
				q.append(j * w + i)
	var head: = 0
	while head < q.size():
		var cur: = q[head]
		head += 1
		var ci: = cur % w
		var cj: = cur / w
		for dj in range(-1, 2):
			for di in range(-1, 2):
				var ni: = ci + di
				var nj: = cj + dj
				if ni < 0 or nj < 0 or ni >= w or nj >= h or seen[nj * w + ni] == 1\
				or sol[(lo.y + nj) * n + lo.x + ni] == 1:
					continue
				if di != 0 and dj != 0 and (sol[(lo.y + cj) * n + lo.x + ni] == 1
						or sol[(lo.y + nj) * n + lo.x + ci] == 1):
					continue
				seen[nj * w + ni] = 1
				q.append(nj * w + ni)
	var cells: Array[Vector2i] = []
	for j in h:
		for i in w:
			if seen[j * w + i] == 1 or sol[(lo.y + j) * n + lo.x + i] == 1:
				continue
			var wp: Vector3 = map.fine_to_world(lo.x + i, lo.y + j)
			if r.has_point(Vector2(wp.x, wp.z)):
				cells.append(Vector2i(lo.x + i, lo.y + j))
	return {"cells": cells}



static func _seg_hits(r: Rect2, a: Vector2, b: Vector2) -> bool:
	var d: = b - a
	var t0: = 0.0
	var t1: = 1.0
	var p: = [ - d.x, d.x, - d.y, d.y]
	var qv: = [a.x - r.position.x, r.end.x - a.x, a.y - r.position.y, r.end.y - a.y]
	for k in 4:
		var pk: float = p[k]
		var qk: float = qv[k]
		if absf(pk) < 1e-09:
			if qk < 0.0:
				return false
			continue
		var t: float = qk / pk
		if pk < 0.0:
			t0 = maxf(t0, t)
		else:
			t1 = minf(t1, t)
		if t0 > t1:
			return false
	return true




var _readout: Node3D = null
var _site: Node3D = null
var _structure: Node3D = null
var _rng: = RandomNumberGenerator.new()


var _dish: Node3D = null
var _dish_tilt: Node3D = null
var _dish_want_yaw: = 0.0
var _dish_want_tilt: = 0.0
var _dish_dwell: = 0.0


func setup(g: Node, n: Node, in_team: int, at: Vector3) -> void :
	game = g
	net = n
	team = in_team
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.born(g, self)

	global_position = Vector3(at.x, SupplyNet.ground_y(at), at.z)
	_rng.seed = hash(Vector2(at.x, at.z))





	if post and facing != Vector2.ZERO:
		outpost = Outpost.new(self, facing)
	elif post:
		dug = FobBunker.new(self)
	elif HescoFob.on and house_b == null:
		hesco = HescoFob.new(self, og)
	elif FobBunker.enabled and global_position.y < 0.1 and not og:
		dug = FobBunker.new(self)

	if house_b != null:
		house = FobHouse.new(self, house_b)
		dug = null



	if pocket_fix:
		_lanes_owed = true
	_build_site()
	_stake()










func _stake() -> void :

	SiteTrees.clear(game, traffic_rect())

	HescoFob.clear_in(game, traffic_rect())
	Outpost.clear_in(game, traffic_rect())
	var trench: TrenchNet = game.trench
	if trench == null:
		return
	var here: Vector2i = trench.cell_of(global_position)



























	var meta: = {"fob": get_instance_id(), 
		"speed": TrenchNet.DIG_TIME / (build_work() * (Outpost.WORK_K if outpost != null else 1.0)), 
		"crew": BUILD_CREW, "call": BUILD_CALL}


	if outpost != null:
		meta["bare"] = true

	if crew_on():
		meta["hands_exp"] = CREW_EXP
		meta["hands_max"] = CREW_MAX



	if fix_on():
		meta["stand"] = crew_points()
		meta["stand_at"] = global_position
	here = trench.plan_site(here, team, meta, PAD * 0.5)
	if here == TrenchNet.NONE:
		push_warning("[fob] site off the grid at %v -- raising immediately"
			%global_position)
		_raise()
		return
	site_cell = here
	pad_cells = [here]
	pad_left = 1


	_build_structure()
	_begin_growth()




func count_builders() -> int:
	var t = game.trench if game != null else null
	if t == null or site_cell.x < -9000 or not t.works.has(site_cell):
		return 0
	var n: = 0
	for s in t.works[site_cell].crew:
		if is_instance_valid(s) and s.digging:
			n += 1

	if t.machine_on(site_cell):
		n += 1
	return n




func set_halted(on: bool) -> void :
	halted = on
	var t = game.trench if game != null else null
	if t != null and site_cell.x > -9000 and t.works.has(site_cell):
		if on:
			t.works[site_cell]["halt"] = true
		else:
			t.works[site_cell].erase("halt")





func on_cell_built(_cell: Vector2i) -> void :
	pad_left = 0
	_raise(RaiseOwed.on(game))






func _raise(owe: = false) -> void :
	if built:
		return
	built = true


	var prof: bool = game != null and game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0
	if _site != null:
		_site.queue_free()
		_site = null


	if _structure == null:
		_build_structure()
	_end_growth()


	var dug_ground: = false
	if dug != null:
		dug_ground = dug.finish_trench()
	if house != null:
		dug_ground = house.finish_trench()

	if outpost != null:
		dug_ground = outpost.finish_trench()
	if prof:
		game._prof_end(&"fobb_trench", t)
	var tb: int = game._prof_begin() if prof else 0
	_register_boxes()
	if prof:
		game._prof_end(&"fobb_register", tb)
		tb = game._prof_begin()
	if dug != null:
		dug.raise()

	if hesco != null:
		hesco.raise()

	if outpost != null:
		outpost.raise()


	if house != null:
		house.raise()
		dug_ground = true
		if _structure != null:
			_structure.visible = true
	if prof:
		game._prof_end(&"fobb_raise", tb)
		tb = game._prof_begin()








	if game != null and game.arena != null and global_position.y < 0.1:


		game.arena.settle_ground(_boxes.filter(
			func(b): return not b.get("nav_fill", false)), SETTLE_WEIGHT)


		var yard: Array = layout().get("yard", [])
		if yard.size() == 4:
			game.arena.settle_ground([{"center": global_position + Vector3(
					float(yard[0]) + float(yard[2]) * 0.5, 0.0, 
					float(yard[1]) + float(yard[3]) * 0.5), 
				"size": Vector3(float(yard[2]), 0.0, float(yard[3]))}], 
				float(layout().get("yard_weight", 0.7)))
	if prof:
		game._prof_end(&"fobb_settle", tb)
		game._prof_end(&"fob_boxes", t)
		t = game._prof_begin()





	if owe and game != null and game.get("raise_owed") != null:
		game.raise_owed.owe_cover_within(traffic_rect().grow(1.5))
	elif game != null and game.has_method("_after_geometry_change"):
		var dirty: = PackedInt32Array()
		var affected: = traffic_rect().grow(1.5)
		for box in game.arena.boxes:
			var at: Vector3 = box.center
			if affected.has_point(Vector2(at.x, at.z)):
				dirty.append(int(box.id))
		game._after_geometry_change(dirty, [])
	if prof:
		game._prof_end(&"fob_cover", t)
		t = game._prof_begin()




	_crumble()
	if game != null and game.has_method("rebuild_terrain_near"):
		var r: = PAD * 0.5 + TrenchNet.CELL

		if dug != null:
			r = FobBunker.REACH + TrenchNet.CELL
		if hesco != null:
			r = hesco.reach() + TrenchNet.CELL
		if outpost != null:
			r = OutpostPlan.REACH + TrenchNet.CELL

		if house != null:
			r = house.traffic_rect().size.x * 0.5 + FobHouse.EXIT_OUT + TrenchNet.CELL


		game.rebuild_terrain_near(Rect2(global_position.x - r, global_position.z - r, 
			r * 2.0, r * 2.0), dug_ground, owe)



	if fix_on():
		_evict()
	if prof:
		game._prof_end(&"fob_nav", t)
	if game != null:
		game.on_sound(null, global_position, Game.Sfx.RESUPPLY, false)
	if prof:
		t = game._prof_begin()
	_light_stoves()
	if prof:
		game._prof_end(&"fob_stoves", t)
		t = game._prof_begin()
	if net != null and net.has_method("on_fob_built"):

		if not post:
			net.on_fob_built(self, owe)
	if prof:
		game._prof_end(&"fob_road", t)





func deliver(crates: float) -> void :
	ammo = clampf(ammo + crates, 0.0, float(Outpost.MAX_CRATES) if outpost != null else ammo_max())
	_refresh_readout()



func tick(delta: float, connected: bool) -> void :
	if not built:
		return
	if not connected and ammo > 0.0:
		ammo = maxf(0.0, ammo - ammo_drain() * delta)



	if ammo_train_t >= 0.0 and connected:
		ammo_train_t += delta

	if digger_train_t >= 0.0 and connected:
		digger_train_t += delta

	if dug != null:
		dug.late_look(delta)
	_refresh_readout()
	_refresh_capture_label()










var ammo_train_t: = -1.0

var digger_train_t: = -1.0


func training_ammo_truck() -> bool:
	return ammo_train_t >= 0.0





func ammo_train_cycle() -> float:
	if net != null and net.has_method(&"cycle_of"):
		return maxf(float(net.cycle_of(team, Facility.Kind.FACTORY)), 0.1)
	return Facility.CYCLE[Facility.Kind.FACTORY]


func ammo_train_progress() -> float:
	if ammo_train_t < 0.0:
		return 0.0
	return clampf(ammo_train_t / ammo_train_cycle(), 0.0, 1.0)



func ammo_train_left() -> float:
	if ammo_train_t < 0.0:
		return 0.0
	return maxf(ammo_train_cycle() - ammo_train_t, 0.0)



func can_issue() -> bool:
	return built and hp > 0.0 and ammo >= 1.0



func issue() -> bool:
	if not can_issue():
		return false
	ammo -= 1.0
	_refresh_readout()
	return true


func ammo_fraction() -> float:
	if outpost != null:
		return clampf(ammo / float(Outpost.MAX_CRATES), 0.0, 1.0)
	return clampf(ammo / maxf(ammo_max(), 0.001), 0.0, 1.0)








func crates() -> int:
	return int(floor(ammo + 0.001))















var _reload_line: = {}


const LINE_FORGET: = 30





func reload_turn(who: Object, cost: float) -> bool:


	var op_keep: = OutpostFight.keeps(self, who, cost)
	if not SupplyNet.rule_on("--oldfobammo"):
		return ammo - op_keep >= cost
	var now: = Engine.get_physics_frames()
	var id: = who.get_instance_id()
	if not _reload_line.has(id):
		_reload_line[id] = [now, now]
	var mine: Array = _reload_line[id]
	mine[1] = now
	for k in _reload_line.keys():
		var e: Array = _reload_line[k]
		if now - int(e[1]) > LINE_FORGET:
			_reload_line.erase(k)
		elif int(e[0]) < int(mine[0]):
			return false
	return ammo - op_keep >= cost



func leave_reload_line(who: Object) -> void :
	_reload_line.erase(who.get_instance_id())





static var tree_guard: bool = not UserArgs.args.has("--oldtreeguard")





func readout_point() -> Vector3:
	if tree_guard and not is_inside_tree():
		return position + Vector3.UP * 4.2
	if is_instance_valid(_readout):
		return _readout.global_position
	return global_position + Vector3.UP * 4.2




func _refresh_readout() -> void :
	if is_instance_valid(_readout):
		_readout.visible = built and not post



















const SITE_HP_K: = 0.12
static var site_frail: bool = not UserArgs.args.has("--oldsitehp")


func take_blast(amount: float, _from: = Vector3.INF) -> void :
	if amount <= 0.0 or hp <= 0.0 or invulnerable:
		return
	last_hit_ms = SimClock.ms()


	if house != null:
		if game != null and game.get("rts_commander") != null:
			game.rts_commander.note_hit(self, _from, amount)
		return
	if site_frail and not built:
		hp = minf(hp, max_hp() * SITE_HP_K)



	if game != null and game.get("rts_commander") != null:
		game.rts_commander.note_hit(self, _from, amount)
	hp -= amount


	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.HP, self, maxf(hp, 0.0)])
	if hp > 0.0:
		_crumble()
		return
	hp = 0.0
	if net != null and net.has_method("on_fob_lost"):
		net.on_fob_lost(self)




func integrity() -> float:
	return clampf(hp / maxf(max_hp(), 1.0), 0.0, 1.0)








func _crumble() -> void :
	if not built or _structure == null:
		return
	var frac: = integrity()

	if dug != null:
		dug.set_integrity(frac)

	if hesco != null:
		hesco.set_integrity(frac)
	if outpost != null:
		outpost.set_integrity(frac)
	var crumble_at: float = RtsSettings.i().fob_crumble_at
	var order: = shed_order()
	var n: int = order.size()
	while _shed_next < n\
	and frac <= StructureDamage.shed_at(_shed_next, n, crumble_at):
		var name: String = order[_shed_next]
		_shed_next += 1
		var node: Node3D = _sections.get(name)
		if node == null or not is_instance_valid(node):
			continue
		_sections.erase(name)


		if dug != null and dug.sheds(name):
			continue
		StructureDamage.shed(game, node, _rng)
		_drop_section_boxes(name)








func _drop_section_boxes(name: String) -> void :
	if game == null or game.arena == null:
		return
	var dirty: = PackedInt32Array()
	var opened: Array = []
	for i in range(_boxes.size() - 1, -1, -1):
		var b: Dictionary = _boxes[i]
		if String(b.get("section", "")) != name:
			continue
		var rect: Rect2 = game.arena.remove_box(int(b.id))
		if rect.size.x > 0.0:
			opened.append(rect)
		dirty.append(int(b.id))
		_boxes.remove_at(i)
	if dirty.is_empty():
		return
	if game.has_method("_after_geometry_change"):
		game._after_geometry_change(dirty, opened)






func _exit_tree() -> void :
	if outpost != null and outpost.fob == self:
		outpost.unlink()


func release() -> void :


	if dug != null:
		if hp <= 0.0 and built:
			dug.collapse()
		dug.release()

	if hesco != null:
		hesco.release(hp <= 0.0 and built)
	if outpost != null:
		outpost.release(outpost.destroyed or (hp <= 0.0 and built))

	if house != null:
		house.release()
	var trench: TrenchNet = game.trench if game != null else null
	if trench != null:
		for c in pad_cells:
			trench.unplan(c)
	if game != null and game.arena != null:
		var dirty: = PackedInt32Array()
		var opened: Array = []
		for b in _boxes:
			dirty.append(int(b.id))
			opened.append(game.arena.remove_box(int(b.id)))
		if game.has_method("_after_geometry_change"):
			game._after_geometry_change(dirty, opened)
		if bunker != null:
			bunker.fallen = true
			bunker.fob_owner = null
	bunker = null
	_boxes.clear()









func _build_site() -> void :

	if house_b != null:
		_site = Node3D.new()
		_site.name = "Site"
		add_child(_site)
		return
	_site = Node3D.new()
	_site.name = "Site"
	add_child(_site)

	if outpost != null:
		outpost.build_site(_site)
		return

	var tape: = _mat(Color(0.85, 0.72, 0.2), 1.0)
	var peg: = _mat(Color(0.541, 0.451, 0.29), 1.0)
	var half: = PAD * 0.5
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(_site, Vector3(half * sx, 0.42, half * sz), 
				Vector3(0.1, 0.84, 0.1), peg)

	for i in 4:
		var a: = Vector3(half * (1.0 if i < 2 else -1.0), 0.66, 
			half * (1.0 if i % 2 == 0 else -1.0))
		var b: = Vector3(half * (1.0 if i % 2 == 0 else -1.0), 0.66, 
			half * (-1.0 if i < 2 else 1.0))
		var mid: = (a + b) * 0.5
		var span: = a.distance_to(b)
		if span < 0.1:
			continue
		var dir: = (b - a).normalized()
		var basis: = Basis.looking_at(dir, Vector3.UP)
		_box(_site, mid, Vector3(0.03, 0.05, span), tape, basis)





	var canvas: = StructureMat.mat("canvas_flat")
	_box(_site, Vector3(1.6, 0.55, -1.2), Vector3(2.6, 1.1, 1.9), canvas, 
		Basis(Vector3.UP, 0.22))
	_flush(_site)













func _build_structure() -> void :

	if outpost != null:
		_structure = Node3D.new()
		_structure.name = "Structure"
		add_child(_structure)
		_readout = Node3D.new()
		_readout.name = "Ammo"
		_readout.position = Vector3(0.0, 3.2, 0.0)
		_structure.add_child(_readout)
		_refresh_readout()
		return
	var lay: = layout()

	if house != null:
		_structure = model_for(faction(), true).instantiate() as Node3D
	else:
		_structure = model_for(faction(), dug != null or hesco != null).instantiate() as Node3D
	_structure.name = "Structure"


	if dug != null:
		dug.pick_roof(_structure)





	_structure.position.y = 0.0 if FaceFix.old else STRUCTURE_LIFT
	add_child(_structure)
	var winter_halves: Array[MeshInstance3D] = []
	for child in _structure.get_children():
		if child is MeshInstance3D:
			var section_name: = String(child.name)


			if section_name.ends_with(SNOW_SUFFIX):
				winter_halves.append(child)
				continue
			var holder: = Node3D.new()
			holder.name = section_name + "Section"
			_structure.add_child(holder)
			child.owner = null
			child.reparent(holder, false)
			_sections[section_name] = holder


			for i in child.mesh.get_surface_count():
				var m: Material = child.mesh.surface_get_material(i)
				if m != null and m.resource_name.begins_with("TeamPaint"):
					var paint: = m.duplicate() as StandardMaterial3D
					paint.albedo_color = _accent()
					child.set_surface_override_material(i, paint)
					_paints.append(paint)
				elif m != null and m.resource_name.begins_with("Canvas | ")\
				and section_name != String(lay.get("canvas", "")):





					var spec_name: = m.resource_name.trim_prefix("Canvas | ")
					var spec: = _canvas_spec(lay, spec_name)
					var cloth_mat: = _canvas_material(spec)


					if section_name == "roof":
						cloth_mat.set_meta(&"ghost_shaders", [NET_SHADER, NET_GHOST_SHADER]
							if bool(spec.get("net", false)) else [CANVAS_SHADER, CANVAS_GHOST_SHADER])
					child.set_surface_override_material(i, cloth_mat)


					child.custom_aabb = child.get_aabb().grow(CAMO.AABB_GROW
						if bool(spec.get("net", false)) else 0.35)
				elif m != null and m.resource_name.begins_with("Earth | ")\
				and lay.has("earth_tints"):


					var earth: = _earth_material(m as BaseMaterial3D)
					if earth != null:
						child.set_surface_override_material(i, earth)







	var canvas_key: = String(lay.get("canvas", ""))
	if canvas_key != "" and _sections.has(canvas_key):
		var roof_spec: = _canvas_spec(lay, String(lay.get("canvas_spec", "")))
		var net: = bool(roof_spec.get("net", false))
		for mesh: MeshInstance3D in _sections[canvas_key].get_children():
			mesh.material_override = _canvas_material(roof_spec)


			mesh.custom_aabb = mesh.get_aabb().grow(CAMO.AABB_GROW if net else 0.35)
			mesh.set_meta("ghost_shaders", [NET_SHADER, NET_GHOST_SHADER] if net
				else [CANVAS_SHADER, CANVAS_GHOST_SHADER])





			var twin: = MeshInstance3D.new()
			twin.name = "Shade"
			twin.mesh = mesh.mesh
			twin.material_override = mesh.material_override.duplicate()
			twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			twin.custom_aabb = mesh.custom_aabb
			mesh.add_child(twin)
	_dish = _sections.get("dish")
	if _dish != null:
		_dish.name = "Dish"
		var pivot: = _v(lay.get("dish_pivot", [-1.8, 4.65, -1.0]))
		_dish.position = pivot
		for child in _dish.get_children():
			child.position -= pivot
	var flag: Node3D = _sections.get("flag")
	if flag != null:
		flag.name = "Flag"
		flag.reparent(section_node("mast"), false)
		_sections.erase("flag")
		var fl: Dictionary = lay.get("flag", {})
		for mesh: MeshInstance3D in flag.get_children():
			for i in mesh.mesh.get_surface_count():
				var source: = mesh.get_active_material(i) as StandardMaterial3D
				var cloth: = ShaderMaterial.new()
				cloth.shader = preload("res://shaders/fob_flag.gdshader")
				cloth.set_shader_parameter("base_color", source.albedo_color)


				if fl.has("x0"):
					cloth.set_shader_parameter("hoist_x", float(fl.x0))
				if fl.has("w"):
					cloth.set_shader_parameter("flag_w", float(fl.w))
				if fl.get("rifle", false):
					cloth.set_shader_parameter("rifle", true)

				if fl.get("star", false):
					cloth.set_shader_parameter("star", true)
				mesh.set_surface_override_material(i, cloth)

				if _paints.has(source):
					_cloths.append(cloth)
			mesh.extra_cull_margin = 0.25
	_readout = Node3D.new()
	_readout.name = "Ammo"
	_readout.position = _v(lay.get("readout", [5.0, 4.2, -1.8]))
	section_node("mast").add_child(_readout)
	_refresh_readout()


	FobDress.build(self, lay)

	if house != null:
		house.dress(self, _structure, _sections)
	if dug != null:
		dug.dress(_structure)

	if hesco != null:
		hesco.dress(_structure, _sections)
	for half in winter_halves:


		if half.is_queued_for_deletion():
			continue
		_place_snow(half)
	if StructureMat.winter:
		_lay_winter()
	_light_stoves()









var _stoves: ChimneySmoke = null


func _light_stoves() -> void :
	if _stoves != null or not ChimneySmoke.enabled:
		return
	var pts: Array = layout().get("stoves", [])
	if pts.is_empty():
		return
	if not built:

		ChimneySmoke.warm()
		return


	var at: = global_position if is_inside_tree() else position
	var tops: = PackedVector3Array()
	for p: Array in pts:
		tops.append(at + _v(p))
	_stoves = ChimneySmoke.new()
	_stoves.name = "Stoves"




	_stoves.top_level = true
	add_child(_stoves)
	_stoves.light(tops, Weather.wind)






const SNOW_SUFFIX: = "__snow"
const SNOW_SHADER: = preload("res://shaders/fob_snow.gdshader")
const SNOW_GHOST_SHADER: = preload("res://shaders/fob_snow_ghost.gdshader")




static var _winter_mats: = {}
static var _earth_mats: = {}





func style_key() -> String:
	if StructureMat.winter:
		return "snow"
	var cfg = game.get("cfg") if game != null else null
	var st = cfg.get("style") if cfg != null else null
	if st is int:
		match st:
			MatchConfig.Style.PROTOTYPE:
				return "proto"
			MatchConfig.Style.GRASS:
				return "grass"
			MatchConfig.Style.SNOW:
				return "snow"
	return "desert"




func earth_tint() -> Color:
	var tints: Dictionary = layout().get("earth_tints", {})
	var c: Array = tints.get(style_key(), tints.get("desert", [1.0, 1.0, 1.0]))
	return Color(float(c[0]), float(c[1]), float(c[2]))





func _earth_material(src: BaseMaterial3D) -> BaseMaterial3D:
	if src == null:
		return null
	var key: = "%d:%s" % [src.get_instance_id(), style_key()]
	var have: BaseMaterial3D = _earth_mats.get(key)
	if have != null:
		return have
	var m: = src.duplicate() as BaseMaterial3D
	m.albedo_color = earth_tint()
	_earth_mats[key] = m
	return m




static func _snow_material(src: BaseMaterial3D, tint: Variant = null) -> ShaderMaterial:
	var key: = "%d:%s" % [src.get_instance_id(), str(tint)]
	var have: ShaderMaterial = _winter_mats.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = SNOW_SHADER
	var tex: = src.albedo_texture
	if tex != null:
		m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("has_tex", 1.0 if tex != null else 0.0)
	m.set_shader_parameter("base_col", tint if tint is Color else src.albedo_color)
	m.set_shader_parameter("rough", maxf(src.roughness, 0.6))
	m.set_shader_parameter("metal", src.metallic)
	_winter_mats[key] = m
	return m



static func _snow_cap_material() -> ShaderMaterial:
	var have: ShaderMaterial = _winter_mats.get("cap")
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = SNOW_SHADER
	m.set_shader_parameter("has_tex", 0.0)
	m.set_shader_parameter("cap", 1.0)
	m.set_shader_parameter("rough", 0.6)
	_winter_mats["cap"] = m
	return m







func _place_snow(half: MeshInstance3D) -> void :
	if not StructureMat.winter:
		_structure.remove_child(half)
		half.queue_free()
		return
	var sec: = String(half.name).trim_suffix(SNOW_SUFFIX)
	half.owner = null
	half.reparent(section_node(sec), false)
	half.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if sec == "roof":
		half.material_override = _snow_cap_material().duplicate()
		half.set_meta(&"ghost_shaders", [SNOW_SHADER, SNOW_GHOST_SHADER])
	else:
		half.material_override = _snow_cap_material()








func _lay_winter() -> void :
	for name in _sections.keys():
		if name == "dish":
			continue
		var holder: Node3D = _sections[name]
		if holder == null or not is_instance_valid(holder):
			continue
		for node in holder.find_children("*", "MeshInstance3D", true, false):
			var mesh: = node as MeshInstance3D
			if mesh.material_override != null or mesh.mesh == null:
				continue
			for i in mesh.mesh.get_surface_count():
				if mesh.get_surface_override_material(i) is ShaderMaterial:
					continue
				var src: = mesh.mesh.surface_get_material(i) as BaseMaterial3D
				if src == null or src.emission_enabled:
					continue
				var rn: = src.resource_name
				if rn.begins_with("TeamPaint") or rn.begins_with("Canvas | "):
					continue
				var tint: Variant = earth_tint() if rn.begins_with("Earth | ")\
				and layout().has("earth_tints") else null
				var sm: = _snow_material(src, tint)
				if name == "roof":
					sm = sm.duplicate() as ShaderMaterial
					sm.set_meta(&"ghost_shaders", [SNOW_SHADER, SNOW_GHOST_SHADER])
				mesh.set_surface_override_material(i, sm)


const CANVAS_SHADER: = preload("res://shaders/barracks_canvas.gdshader")
const CANVAS_GHOST_SHADER: = preload("res://shaders/tent_canvas_ghost.gdshader")
const NET_SHADER: = preload("res://shaders/camo_net.gdshader")
const CAMO: = preload("res://scripts/world/camo_net.gd")
const NET_GHOST_SHADER: = preload("res://shaders/camo_net_ghost.gdshader")





static func _canvas_spec(lay: Dictionary, name: String) -> Dictionary:
	var specs: Dictionary = lay.get("canvas_specs", {})
	if specs.has(name):
		return specs[name]
	var spec: = {}
	for k in ["canvas_key", "panel_metres", "wind_amp", "camo_metres"]:
		if lay.has(k):
			spec[k.trim_prefix("canvas_")] = lay[k]
	return spec







func _canvas_material(spec: Dictionary) -> ShaderMaterial:


	var styles: Dictionary = spec.get("styles", {})
	if styles.has(style_key()):
		spec = spec.duplicate()
		spec.merge(styles[style_key()], true)




	var m: = CAMO.make(style_key(), faction()) if bool(spec.get("net", false))\
	else StructureMat.tent_canvas(String(spec.get("key", "camo")), bool(spec.get("net", false)))


	m.set_shader_parameter("panel_metres", float(spec.get("panel_metres", 1.55)))
	m.set_shader_parameter("wind_amp", float(spec.get("wind_amp", 0.15)))
	m.set_shader_parameter("wind_metres", float(spec.get("wind_metres", 1.7)))
	m.set_shader_parameter("hem_height", float(spec.get("hem_height", 0.0)))


	m.set_shader_parameter("bleach", float(spec.get("bleach", 0.1)))
	m.set_shader_parameter("camo", bool(spec.get("camo", true)))
	m.set_shader_parameter("camo_metres", float(spec.get("camo_metres", 1.3)))


	for k in ["albedo", "albedo_2", "camo_base", "camo_blotch", "camo_dark", "camo_light"]:
		if spec.has(k):
			var c: Array = spec[k]
			m.set_shader_parameter(k, Color(float(c[0]), float(c[1]), float(c[2])))


	if bool(spec.get("net", false)):
		for k in ["net_open", "net_metres"]:
			if spec.has(k):
				m.set_shader_parameter(k, float(spec[k]))



	if spec.has("snow"):


		var laid = m.get_shader_parameter("snow")
		if laid != null:
			m.set_shader_parameter("snow", float(laid) * float(spec.snow))
	return m


func _accent() -> Color:
	return Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]






var _paints: Array[StandardMaterial3D] = []
var _cloths: Array[ShaderMaterial] = []
var _capture_label: Label3D = null


const WORLD_TAGS: = preload("res://scripts/ui/world_tags.gd")
var tag_words: = ""
var tag_ink: = Color(1.0, 1.0, 1.0)


var tag_bar: = Color(0.0, 0.0, 0.0, 0.0)



func in_capture_zone(p: Vector3) -> bool:

	if house != null and house.raised:
		return house.contains(p, 0.3)



	if hesco != null and hesco.built:
		return hesco.contains(p, 0.3)
	if dug != null and dug.built:
		return dug.contains(p, 0.3)
	var c: = global_position
	return absf(p.x - c.x) <= CAPTURE_REACH and absf(p.z - c.z) <= CAPTURE_REACH



func being_taken_by(t: int) -> bool:
	return capture_team == t and capture_t > 0.0



func capture_left() -> float:
	return maxf(SupplyNet.base_capture_time() - capture_t, 0.0)







func change_team(t: int) -> void :
	team = t
	capture_team = -1
	capture_t = 0.0


	ammo_train_t = -1.0
	digger_train_t = -1.0
	var col: = _accent()
	for m in _paints:
		m.albedo_color = col
	for c in _cloths:
		c.set_shader_parameter("base_color", col)
	_refresh_readout()
	_refresh_capture_label()







func _refresh_capture_label() -> void :



	var on: = built and hp > 0.0 and ((capture_team >= 0 and capture_t > 0.0)
		or contested)
	if WORLD_TAGS.on:
		_tag_capture(on)
		return
	if not on:
		if _capture_label != null and is_instance_valid(_capture_label):
			_capture_label.visible = false
		return
	if _capture_label == null or not is_instance_valid(_capture_label):
		_capture_label = Label3D.new()
		_capture_label.name = "Capture"
		_capture_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_capture_label.no_depth_test = true
		_capture_label.pixel_size = 0.008
		_capture_label.font_size = 80
		_capture_label.outline_size = 18
		_capture_label.outline_modulate = Color(0.0, 0.0, 0.0, 0.85)
		_capture_label.position = Vector3(0.0, 7.6, 0.0)
		add_child(_capture_label)


	var v = game.get("player_team") if game != null else null
	var me: int = v if v is int else 0
	var word: = "BEING TAKEN" if team == me and capture_team != me else "TAKING"
	var text: = "%s  %ds" % [word, int(ceil(capture_left()))]
	var col: Color = Game.TEAM_ACCENT[maxi(capture_team, 0) % Game.TEAM_ACCENT.size()]
	if contested:
		text = "DEFENDED" if capture_t <= 0.0\
		else "DEFENDED  %ds" % int(ceil(capture_left()))
		col = Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]
	if _capture_label.text != text:
		_capture_label.text = text
	_capture_label.modulate = col
	_capture_label.visible = true




func _tag_capture(on: bool) -> void :
	if _capture_label != null and is_instance_valid(_capture_label):
		_capture_label.visible = false
	if not on:
		tag_words = ""
		return
	var v = game.get("player_team") if game != null else null
	var me: int = v if v is int else 0
	var taken: = team == me and capture_team != me
	tag_words = "%s · %d S" % ["BEING TAKEN" if taken else "TAKING", int(ceil(capture_left()))]
	tag_ink = Dossier.BAD if taken else Dossier.GOLD
	tag_bar = Color(Game.TEAM_ACCENT[maxi(capture_team, 0) % Game.TEAM_ACCENT.size()], 0.95)
	if contested:
		tag_words = "DEFENDED" if capture_t <= 0.0 else "DEFENDED · %d S" % int(ceil(capture_left()))
		tag_ink = Dossier.INK
		tag_bar = Color(Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()], 0.95)






































func _begin_growth() -> void :
	if _structure == null:
		return
	_growing = true
	_structure.scale.y = GROW_MIN



func _grow() -> void :
	if built or not _growing or _structure == null:
		return
	var t: TrenchNet = game.trench if game != null else null
	if t == null or site_cell.x < -9000:
		return
	var frac: = clampf(t.work_progress(site_cell), 0.0, 1.0)
	_structure.scale.y = maxf(GROW_MIN, frac)

	if house != null:
		house.step(frac)
		house.show_build(frac)


	if dug != null:
		dug.step(frac)
		dug.show_build(frac)

	if hesco != null:
		hesco.show_build(frac)
	if outpost != null:
		_structure.scale.y = 1.0
		outpost.step(frac)
		outpost.show_build(frac)








func site_words() -> Array:
	var t = game.trench if game != null else null
	var done: float = t.work_progress(site_cell) if t != null else 0.0
	var head: = "BUILDING  %d%%" % int(floor(clampf(done, 0.0, 1.0) * 100.0))
	if halted:
		return ["WORK STOPPED\nENEMY NEAR", Color(1.0, 0.36, 0.24)]
	if builders <= 0:
		return [head + "\nNOBODY ON IT", Color(1.0, 0.78, 0.24)]
	var men: = "%d MAN" % builders if builders == 1 else "%d MEN" % builders
	if crew_on() and builders >= CREW_MAX:
		men += "  (FULL)"
	return [head + "\n" + men, Color(0.55, 0.95, 0.55)]





func _end_growth() -> void :
	_growing = false
	if _structure != null:
		_structure.scale.y = 1.0


func _process(delta: float) -> void :
	_grow()
	_smoke(delta)

	if hesco != null and built:
		hesco.poll_stock(ammo_fraction())
	if outpost != null and built:
		outpost.poll_stock(ammo)
	if _dish == null:
		return
	_dish_dwell -= delta
	if _dish_dwell <= 0.0:




		_dish_want_yaw = wrapf(_dish_want_yaw
			+ _rng.randf_range(0.9, 1.0) * (1.0 if _rng.randf() < 0.5 else -1.0)
			* _rng.randf_range(1.2, 3.0), - PI, PI)
		_dish_want_tilt = _rng.randf_range(0.12, 0.72)
		_dish_dwell = _rng.randf_range(DISH_DWELL.x, DISH_DWELL.y)

	var step: = DISH_SLEW * delta
	var dy: = wrapf(_dish_want_yaw - _dish.rotation.y, - PI, PI)
	_dish.rotation.y += clampf(dy, - step, step)
	if _dish_tilt != null:



		var dt: = _dish_want_tilt - _dish_tilt.rotation.x
		_dish_tilt.rotation.x += clampf(dt, - step * 0.55, step * 0.55)














func _smoke(delta: float) -> void :
	if not built or hp <= 0.0 or game == null:
		return
	var wear: = 1.0 - integrity()
	if wear < 1.0 - RtsSettings.i().fob_crumble_at:
		return
	_smoke_t -= delta
	if _smoke_t > 0.0:
		return
	_smoke_t = lerpf(StructureDamage.SMOKE_EVERY.x, StructureDamage.SMOKE_EVERY.y, 
		clampf(wear, 0.0, 1.0)) * _rng.randf_range(0.7, 1.3)
	var r: = pad() * 0.4
	var at: = global_position + Vector3(_rng.randf_range( - r, r), 0.9, 
		_rng.randf_range( - r, r))




	game.spawn_dust(at, Vector3.UP, 3, 1.5 + wear * 1.4, 3.4)


var _smoke_t: = 0.0














func _register_boxes() -> void :
	if game == null or game.arena == null or not _boxes.is_empty():
		return
	var arena: Arena = game.arena
	for spec: Dictionary in layout().boxes:
		var at: = _v(spec.pos)
		var size: = _v(spec.size)
		if not spec.nav:
			_physics_box(at + size * Vector3(0, 0.5, 0), size, 
				section_node(String(spec.section)))
			continue





		var id: = arena.add_box(global_position + at, size, null, {
			"walk": true, "slots": spec.slots, "dress": false, 
			"fixed": true, "window": _v(spec.window), 
			"sight": spec.get("sight", true), 
			"body": spec.get("body", true)})
		if id < 0:
			continue
		var box: Dictionary = arena.boxes[id]
		box.fob = true
		box.section = spec.section
		_boxes.append(box)
	var lay: = layout()
	if fix_on() and west_fill() > 0 and lay.get("west_fill", true):
		_register_west_fill(arena)



	var rb: Dictionary = lay.get("roof_box", {"pos": [-1, 3.17, -1], "size": [8.7, 0.3, 7.65]})
	if not rb.is_empty():
		_physics_box(_v(rb.pos), _v(rb.size), section_node("roof"))


	if house != null:
		return
	if dug != null:
		return

	if hesco != null or outpost != null:
		return
	bunker = BuildingGen.Building.new()
	bunker.fob_owner = self
	var r: Array = lay.bunker_rect
	bunker.rect = Rect2(global_position.x + r[0], global_position.z + r[1], r[2], r[3])
	bunker.centre = global_position + _v(lay.get("centre", [-1, 0, -1]))




	var wall_h: = float(lay.get("wall_h", 3.05))
	for w in lay.get("wings", [r]):
		bunker.wings.append(Rect2(global_position.x + w[0], global_position.z + w[1], w[2], w[3]))
		bunker.wing_h.append(wall_h)
	var room: = BuildingGen.Room.new()
	room.rect = bunker.rect.grow(-0.25)
	room.centre = bunker.centre
	bunker.rooms.append(room)
	for spec: Dictionary in lay.openings:
		var opening: = BuildingGen.Opening.new()
		opening.pos = global_position + _v(spec.pos)
		opening.normal = _v(spec.normal)
		opening.is_door = spec.door
		opening.exterior = true
		opening.wall_h = wall_h
		bunker.openings.append(opening)
		if opening.is_door:
			bunker.doors.append(opening)
			room.doors.append(opening)
		else:
			bunker.windows.append(opening)
	for child in section_node("roof").get_children():
		if child is MeshInstance3D:
			if bunker.roof == null:
				bunker.roof = child
			else:

				bunker.roof_parts.append(child)


	if lay.has("roof_zone"):
		var rz: Array = lay.roof_zone
		bunker.roof_zone = Rect2(global_position.x + float(rz[0]), 
			global_position.z + float(rz[1]), float(rz[2]), float(rz[3]))
	if _dish != null:
		bunker.roof_parts.append(_dish)
	arena.buildings.append(bunker)
	if arena.wall_foot != null:
		arena.wall_foot.add_building(bunker)
	arena.frames.append(null)


func _physics_box(centre: Vector3, size: Vector3, parent: Node3D) -> void :
	var body: = StaticBody3D.new()
	body.position = centre
	body.collision_layer = 1
	body.collision_mask = 0
	var shape: = BoxShape3D.new()
	shape.size = size
	var collider: = CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)
























func _box(under: Node3D, at: Vector3, size: Vector3, mat: Material, 
		basis: = Basis.IDENTITY) -> void :
	if under == _structure and _section != "":
		under = section_node(_section)
	var batch: BoxBatch = _batches.get(under)
	if batch == null:
		batch = BoxBatch.new()
		_batches[under] = batch
























	var lo: float = size[size.min_axis_index()]
	var cham: float = 0.0 if lo < 0.14 else minf(lo * 0.11, 0.055)
	batch.add(at, size, mat, basis, 
		maxf(maxf(size.x, size.y), size.z) >= 0.52, cham)




func _flush(under: Node3D) -> void :
	var batch: BoxBatch = _batches.get(under)
	if batch == null:
		return
	batch.flush(under)
	_batches.erase(under)



var _batches: = {}







var _section: = ""
var _sections: = {}
var _shed_next: = 0







const SHED_ORDER: = ["stores", "revetment", "wall_e", "mast", "wall_w", 
	"wall_n"]


func section_node(name: String) -> Node3D:
	var n: Node3D = _sections.get(name)
	if n != null and is_instance_valid(n):
		return n
	n = Node3D.new()
	n.name = name
	_structure.add_child(n)
	_sections[name] = n
	return n


func _mat(col: Color, rough: = 0.9, metallic: = 0.0) -> Material:
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metallic
	return m
