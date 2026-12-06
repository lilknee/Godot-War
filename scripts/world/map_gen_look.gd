class_name MapGenLook
extends RefCounted


































static var off: bool = UserArgs.args.has("--oldgenlook")















static var old_layout: bool = UserArgs.args.has("--oldgenlayout")

const LONG_K: = Vector2(2.35, 2.7)
const CROSS_K: = 0.55

const GARDEN_K: = 2.6


const HOUSE_GAP: = Vector2(2.0, 12.0)

const TRACK_SHARE: = 0.4

const REACH_K: = 2.2

const ROAD_DIALS: = {"town_road_wander": 20.0, "town_road_step": 300.0}


const ROAD_NOISE_K: = 0.35

const ROAD_CLIMB_K: = 0.35


const THROUGH_M: = 150.0
const EDGE_ROADS: = [1, 1, 2]



const HIGHWAY_SPREAD: = 40.0
const ON_SPREAD: = 50.0

const COUNTRY_ROADS: = [0, 1, 2]

const FIELD_WAVES: = [[4200.0, 0.2], [2400.0, 0.07]]


const BALKAS: = [4, 6, 9]
const BALKA_FROM: = 0.22
const BALKA_R: = Vector2(9.0, 17.0)
const BALKA_LEN: = Vector2(500.0, 1200.0)
const BALKA_ARM: = 0.12

const BALKA_FINGER: = Vector2(80.0, 260.0)



const RIVER_WOOD_SHARE: = 0.62
const RIVER_WOOD_OFF: = Vector2(16.0, 38.0)
const RIVER_WOOD_R: = Vector2(7.0, 15.0)
const RIVER_WOOD_BRIDGE: = 45.0



const TOWN_DIALS: = {"town_yard_trees": [0.1, 0.42], "town_street_trees": 0.5, "town_edge": 0.9, "town_orchards": 0.45}


const WOOD_CAP_K: = 1.7



const END_MET: = 4.0

const END_AMONG: = 12.0
const JOIN_M: = 25.0
const TRACK_ON_M: = 260.0
const TRACK_W: = 4.0









static var old_beside: bool = UserArgs.args.has("--oldgenbeside")
const GATE_M: = 95.0
const GATE_LEN: = 2.9
const GATE_T: = 0.7
const GATE_GARDEN: = 24.0

const GATE_END_IN: = 25.0


const GATE_FAR_PAST: = 90.0

const GATE_WATER: = 60.0


const TEE_ROAD: = Vector2(14.0, 24.0)
const TEE_AWAY: = Vector2(28.0, 55.0)









static var old_city: bool = UserArgs.args.has("--oldgencity")
const CITY_ASIDE: = Vector2(0.8, 0.95)

const CITY_ASIDE_MIN: = 380.0







static var old_lattice: bool = UserArgs.args.has("--oldgenlattice")
const LATTICE_SLACK: = 12.0
const LATTICE_SNAP: = 28.0

const LATTICE_WATER: = 45.0









static var old_lowlands: bool = UserArgs.args.has("--oldgenlowlands")
const LOWLAND_EVERY: = 420.0
const LOWLAND_LEN: = Vector2(600.0, 1200.0)
const LOWLAND_STEP: = 25.0

const LOWLAND_OUT: = 140.0
const LOWLAND_MERGE: = 35.0
const LOWLAND_FORK_EVERY: = 200.0
const LOWLAND_FORK: = 0.25
const LOWLAND_FORK_LEN: = Vector2(0.45, 0.75)
const LOWLAND_EDGE_ROOTS: = [2, 3, 4]
const LOWLAND_R: = Vector2(6.0, 11.0)
const LOWLAND_GAP: = 0.3


const LOWLAND_THICK: = Vector2(0.22, 0.38)

const LOWLAND_MIDDLE_KEEP: = 260.0
const LOWLAND_BAND: = Vector2(9.0, 22.0)


const TOWN_LOWLAND_ON: = 1.6
const TOWN_LOWLAND_AT: = 90.0
const TOWN_LOWLAND_SPREAD: = 70.0
const TOWN_LOWLAND_K: = 1.1







const LADDER_RAIL: = 0.6
const LADDER_RUNG: = 0.3

const LADDER_PAST: = 3.0
const CITY_GATE_M: = 275.0
const CITY_GATE_LEN: = 230.0
const TOWN_BALKA_FAR: = 145.0
const TOWN_BALKA_LEN: = Vector2(300.0, 750.0)
const TOWN_BALKA_KEEP_FAR: = 115.0
const TOWN_BALKA_KEEP_END: = 80.0




const DUSK_HOUR: = 19.0

const TIME_WORD: = ["DAY", "DUSK"]

const GROUND_WORD: = ["REALISTIC", "CLASSIC"]




static func _gen():
	var a = MapGen.active
	if off or a == null or bool(a.urban):
		return null
	return a




static func linear() -> bool:
	var a = _gen()
	return a != null and not old_layout and int(a.biome) != MapGen.Biome.DESERT and not bool(a.east)











static func join_ends(plan) -> void :
	if not linear():
		return
	var roads: Array = plan.roads
	var half: float = plan.half
	var wn = plan.get("water")
	var ts = plan.get("terraces")
	var works = plan.get("works")
	var occupied: Array = plan.get("_occupied")
	var free_segs: Array = plan.get("_free_segs")
	var grid: = {}
	for i in roads.size():
		_grid_add(grid, roads[i], i)
	var path_kind: = int(TownPlan.Road.Kind.PATH)
	var clear_at: = func(x: Vector2, lv: int) -> bool:
		if absf(x.x) > half - 2.0 or absf(x.y) > half - 2.0:
			return false
		if wn != null and not wn.clear(x, 4.0):
			return false
		if ts != null and int(ts.level_at(x)) != lv:
			return false
		if works != null and works.near(x, 2.5):
			return false
		for rc: Rect2 in occupied:
			if rc.grow(1.0).has_point(x):
				return false
		return true
	var joined: = 0
	var tracked: = 0
	var n: = roads.size()
	for i in n:
		var r = roads[i]
		if int(r.kind) == path_kind or not bool(r.drawn) or not bool(r.mapped):
			continue
		for end in 2:
			var p: Vector2 = r.a if end == 0 else r.b
			var back: Vector2 = r.b if end == 0 else r.a
			if p.distance_to(back) < 0.5 or _met(roads, grid, p, i, END_MET, -1):
				continue
			if absf(p.x) > half - 40.0 or absf(p.y) > half - 40.0:
				continue
			if wn != null and not wn.clear(p, 30.0):
				continue

			var among: = false
			for rc: Rect2 in occupied:
				if rc.grow(END_AMONG).has_point(p):
					among = true
					break
			if among:
				continue
			var lv: int = int(ts.level_at(p)) if ts != null else 0
			var d: = (p - back).normalized()

			var best: = Vector2.INF
			var best_d: = JOIN_M
			var c0: = Vector2i(int(floor((p.x - JOIN_M) / GRID_CELL)), int(floor((p.y - JOIN_M) / GRID_CELL)))
			var c1: = Vector2i(int(floor((p.x + JOIN_M) / GRID_CELL)), int(floor((p.y + JOIN_M) / GRID_CELL)))
			for cx in range(c0.x, c1.x + 1):
				for cy in range(c0.y, c1.y + 1):
					for j: int in grid.get(Vector2i(cx, cy), []):
						var o = roads[j]
						if j == i or int(o.kind) == path_kind:
							continue
						var q: = Geometry2D.get_closest_point_to_segment(p, o.a, o.b)
						var l: = q.distance_to(p)
						if l < best_d and l > END_MET * 0.5 and (q - p).dot(d) > 0.3 * l:
							best_d = l
							best = q
			if best != Vector2.INF:
				var ok: = true
				var steps: = maxi(2, int(ceil(best_d / 2.0)))
				for k in range(1, steps):
					if not clear_at.call(p.lerp(best, float(k) / float(steps)), lv):
						ok = false
						break
				if ok:
					var rd: = TownPlan.Road.new(p, best, r.width, r.highway, -1, r.kind)
					rd.reach = r.reach
					roads.append(rd)
					_grid_add(grid, rd, roads.size() - 1)
					free_segs.append([p, best, float(r.width) * 0.5])
					joined += 1
					continue

			var u: Vector2 = plan.u
			var nn: Vector2 = plan.n
			var ax: = u if absf(d.dot(u)) >= absf(d.dot(nn)) else nn
			if ax.dot(d) < 0.0:
				ax = - ax
			var pts: = PackedVector2Array([p])
			var x: = p
			var ok: = false
			for k in int(TRACK_ON_M / 5.0):
				x += ax * 5.0
				if absf(x.x) > half - 8.0 or absf(x.y) > half - 8.0:
					ok = k >= 6
					break
				if not clear_at.call(x, lv):
					break
				pts.append(x)
				if k >= 2 and _met(roads, grid, x, i, 3.0, n):
					ok = true
					break
			if not ok or pts.size() < 3:
				continue
			for k in pts.size() - 1:
				var rd: = TownPlan.Road.new(pts[k], pts[k + 1], TRACK_W, false, -1, TownPlan.Road.Kind.PATH)
				rd.reach = FarmPlan.ROAD_REACH
				roads.append(rd)
				_grid_add(grid, rd, roads.size() - 1)
				free_segs.append([pts[k], pts[k + 1], TRACK_W * 0.5])
			tracked += 1
	if joined + tracked > 0:
		print("[genroads] the roads' loose ends: %d joined to the road past them, %d run on as field tracks" % [joined, tracked])



const GRID_CELL: = 40.0


static func _grid_add(grid: Dictionary, r, i: int) -> void :
	var lo: Vector2 = (r.a as Vector2).min(r.b as Vector2)
	var hi: Vector2 = (r.a as Vector2).max(r.b as Vector2)
	for cx in range(int(floor((lo.x - 5.0) / GRID_CELL)), int(floor((hi.x + 5.0) / GRID_CELL)) + 1):
		for cy in range(int(floor((lo.y - 5.0) / GRID_CELL)), int(floor((hi.y + 5.0) / GRID_CELL)) + 1):
			var k: = Vector2i(cx, cy)
			if not grid.has(k):
				grid[k] = []
			(grid[k] as Array).append(i)




static func _met(roads: Array, grid: Dictionary, p: Vector2, own: int, m: float, from: int) -> bool:
	for j: int in grid.get(Vector2i(int(floor(p.x / GRID_CELL)), int(floor(p.y / GRID_CELL))), []):
		if j == own or (from >= 0 and j >= from):
			continue
		var o = roads[j]
		if Geometry2D.get_closest_point_to_segment(p, o.a, o.b).distance_to(p) < m:
			return true
	return false



static func city_aside() -> bool:
	return linear() and not old_city



static func lattice_roads() -> bool:
	return linear() and not old_lattice



static func lowlands() -> bool:
	return linear() and not old_lowlands



static func beside() -> bool:
	return linear() and not old_beside



static func balkas() -> bool:
	return linear()



static func towns_photoreal() -> bool:
	var a = _gen()
	return a != null and int(a.biome) != MapGen.Biome.DESERT



static func city_natural() -> bool:
	var a = _gen()
	return a != null and int(a.biome) != MapGen.Biome.DESERT




static func autumn_real() -> bool:
	return bool(preload("res://scripts/world/real_autumn.gd").offered)



static func ground_word(s) -> String:
	if s == null:
		return ""
	match int(s.biome):
		MapGen.Biome.WINTER:
			return String(GROUND_WORD[clampi(int(s.ground), 0, 1)])
		MapGen.Biome.AUTUMN:
			return "REALISTIC" if autumn_real() else "CLASSIC"
	return "DESERT"



static func time_word(s) -> String:
	return String(TIME_WORD[clampi(int(s.time), 0, 1)]) if s != null else ""





static func config(cfg, s) -> void :
	if cfg == null or s == null or bool(s.urban):
		return
	if off:
		cfg.real_east = false
		cfg.real_autumn = false
		return
	var winter: bool = int(s.biome) == MapGen.Biome.WINTER
	cfg.real_east = winter and (bool(s.east) or int(s.ground) == 0)
	cfg.real_autumn = int(s.biome) == MapGen.Biome.AUTUMN and autumn_real()



static func hour() -> float:
	var a = _gen()
	if a == null or int(a.time) != 1:
		return -1.0
	return DUSK_HOUR



static func war_start() -> float:
	return hour()



static func war_start_of(code: String) -> float:
	if off or code == "":
		return -1.0
	var s = MapGen.from_code(code)
	return DUSK_HOUR if s != null and not bool(s.urban) and int(s.time) == 1 else -1.0
