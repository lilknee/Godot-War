class_name CampaignFront
extends RefCounted





















const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")


const SECTOR: = 560.0

enum Size{SMALL, MEDIUM, LARGE, HUGE}
const SIZE_NAME: = ["SMALL", "MEDIUM", "LARGE", "HUGE"]

const SIZE_GRID: = [Vector2i(6, 4), Vector2i(10, 6), Vector2i(16, 10), Vector2i(24, 16)]


const AREA_COLS: = 3



const LETTERS: = "ABCDEFGHJKLMNOPQRSTUVWXYZ"


class Sector:
	var i: = 0
	var c: = 0
	var r: = 0
	var centre: = Vector2.ZERO
	var seed: = 0
	var name: = ""

	var control: = 0.0

	var scars: = {}


	var works: = {}

	var height: = 0


	var town: = ""

	var city: = false

	var industrial: = false


var size: = Size.HUGE
var cols: = 24
var rows: = 16
var seed: = 0
var sectors: Array[Sector] = []


var roads: Array[PackedVector2Array] = []


var depots: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]






var rivers: Array = []


var river_net: DesertRiver.Waters = null
var bridges: Array = []
const RIVER_STEP: = 20.0




var nature: FrontNature = null


var terraces: TerraceSet = null




const GEN: = 4

static var cities_off: = UserArgs.args.has("--nocities")
var gen: = GEN


var ladder_n: = 0

static var nature_off: = UserArgs.args.has("--nofrontnature")


static var lighter_off: = UserArgs.args.has("--oldfronttowns")


func generate(front_seed: int, s: int, generator: = -1) -> void :
	gen = generator if generator > 0 else (1 if nature_off else (3 if lighter_off else GEN))
	nature = null
	seed = front_seed
	size = clampi(s, 0, SIZE_GRID.size() - 1)
	cols = SIZE_GRID[size].x
	rows = SIZE_GRID[size].y

	if OneMapFront.on:
		cols = OneMapFront.grid()
		rows = OneMapFront.grid()
	var rng: = RandomNumberGenerator.new()
	rng.seed = front_seed ^ 24263
	sectors.clear()
	for r in rows:
		for c in cols:
			var sc: = Sector.new()
			sc.i = sectors.size()
			sc.c = c
			sc.r = r
			sc.centre = Vector2((float(c) + 0.5) * SECTOR, (float(r) + 0.5) * SECTOR)
			sc.seed = seed_of(c, r)
			sc.name = grid_name(c, r)
			if rng.randf() < 0.18:
				sc.height = 180 + rng.randi_range(0, 60)
			sectors.append(sc)
	var e: = extent()


	var rim: = map_margin()
	depots[0] = Vector2(e.x * 0.5, e.y - rim - SECTOR * 0.3)
	depots[1] = Vector2(e.x * 0.5, rim + SECTOR * 0.3)
	if OneMapFront.on and (Autumn.on or DesertMap.on):
		OneMapFront.shift_depots(self)
	if OneMapFront.on and CityAssault.on:
		OneMapFront.pull_depots(self)

	if OneMapFront.on and OneMapFront.roads_on:
		roads.clear()
	else:
		_lay_roads(rng)
	ladder_n = roads.size()
	_place_towns(rng)

	if OneMapFront.on:
		OneMapFront.place_towns(self, rng)

		OneMapFront.pull_towns(self)


		OneMapFront.third_depot(self)
	else:
		_lay_rivers()
	if gen >= 2:
		_lay_nature()







func _lay_nature() -> void :
	var defs: Dictionary = CampaignBook.i().fronts
	var fd: Dictionary = defs.get("snow_farmland", defs.values()[0]) if not defs.is_empty() else {}
	var dials: = FrontLighter.dials_for(fd, gen)
	if Autumn.on:
		dials.merge(Autumn.dials(), true)

	if DesertMap.on:
		dials.merge(DesertMap.DIALS, true)

	if MapGen.active != null:
		dials.merge(MapGen.dials(), true)


		if EAST_COUNTRY.country():
			dials.merge(EAST_COUNTRY.dials(), true)

		if bool(preload("res://scripts/world/map_gen_look.gd").linear()):
			dials.merge(preload("res://scripts/world/map_gen_look.gd").ROAD_DIALS, true)


			dials.merge(preload("res://scripts/world/map_gen_look.gd").TOWN_DIALS, true)
			dials["wood_trees_max"] = int(float(dials.get("wood_trees_max", 900)) * float(preload("res://scripts/world/map_gen_look.gd").WOOD_CAP_K))


		if OneMapFront.small():
			for key in ["town_road_wander", "town_road_step"]:
				if dials.has(key):
					dials[key] = float(dials[key]) * OneMapFront.SKIRMISH_CROP
	_settle_towns()
	if gen >= 3 and not cities_off and not OneMapFront.on:
		_place_cities()
	nature = FrontNature.new()
	nature.generate(self, dials)


	for ci in cities():
		var ris: = rivers_in(ci)
		if ris.is_empty():
			continue
		var rl: = river_local(ci)
		var c: = sectors[ci].centre
		for bb in CityPlan.layout_bridges(sectors[ci].seed, SECTOR * 0.5, rl[0], float(rl[1]) + 3.0):
			_add_bridge(ris[0], c + (bb[0] as Vector2), bb[1], true)
	var n0: = roads.size()


	if OneMapFront.on and OneMapFront.roads_on:
		roads.append_array(OneMapFront.lay_roads(self, nature))
	else:
		roads.append_array(nature.lay_town_roads(self))

	for ri in rivers.size():
		var pts: PackedVector2Array = rivers[ri].pts
		for k in range(n0, roads.size()):
			var road: = roads[k]
			for a in range(1, road.size()):
				for j in range(1, pts.size()):
					var x = Geometry2D.segment_intersects_segment(road[a - 1], road[a], pts[j - 1], pts[j])
					if x != null:
						_add_bridge(ri, x, (pts[j] - pts[j - 1]).normalized(), true)
	nature.smooth_roads(self)


	river_net = null
	if DesertRiver.on and DesertMap.on and OneMapFront.on:
		river_net = DesertRiver.lay(self, nature)

	elif MapGen.active != null and OneMapFront.on:
		river_net = MapGen.lay_water(self, nature)

	terraces = null
	if DesertMap.on and OneMapFront.on and not Terraces.off and (MapGen.active == null or MapGen.active.high > 0):
		terraces = TerraceSet.lay_front(self, nature)

	elif MapGen.active != null and MapGen.active.high > 0 and OneMapFront.on and not Terraces.off:
		terraces = TerraceSet.lay_front(self, nature)


	elif MapGen.active != null and OneMapFront.on and not Terraces.off and WildFlank.on(MapGen.active):
		terraces = WildFlank.lay(self, nature)


	if MapGen.active != null and OneMapFront.on and nature != null and bool(preload("res://scripts/world/map_gen_look.gd").balkas()):
		nature.lay_water_woods(self)

	if MapGen.active != null and OneMapFront.on:
		MapGen.shape_places(self, nature)






func _settle_towns() -> void :
	for sc in sectors:
		if sc.town == "" or rivers_in(sc.i).is_empty():
			continue
		var a: = sc.c / AREA_COLS
		var best: = -1
		var best_d: = 1 << 30
		for cand in sectors:
			if cand.town != "" or cand.c / AREA_COLS != a or absi(cand.r - sc.r) > 1:
				continue
			if not rivers_in(cand.i).is_empty():
				continue
			var d: = absi(cand.c - sc.c) * 2 + absi(cand.r - sc.r) * 3
			if d < best_d:
				best_d = d
				best = cand.i
		if best >= 0:
			sectors[best].town = sc.town
		sc.town = ""









func _place_cities() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed ^ 792549
	var r0: = int(float(rows) / 3.0)
	var r1: = maxi(r0 + 1, int(float(rows) * 2.0 / 3.0))
	var n: = area_count()
	var want: = maxi(1, int(ceil(float(n) / 2.0)))
	var first: = rng.randi() % 2
	var made: = 0
	for a in range(first, n + first):
		if made >= want:
			break
		var area: = a % n
		if (a - first) % 2 == 1 and n > 2:
			continue
		var best: = -1
		for sc in sectors:
			if sc.town == "" or sc.city or sc.c / AREA_COLS != area or sc.r < r0 or sc.r >= r1:
				continue
			best = sc.i
			break
		if best < 0:
			continue
		var sc: = sectors[best]

		if rng.randf() < 0.5:
			for d in [-1, 1]:
				var j: = sector_index(sc.c + d, sc.r)
				if j < 0 or sectors[j].town != "" or rivers_in(j).is_empty():
					continue
				sectors[j].town = sc.town
				sc.town = ""
				sc = sectors[j]
				break
		sc.city = true
		made += 1



func is_city(i: int) -> bool:
	return nature != null and bool(nature.town_of(i).get("city", false))



func cities() -> Array[int]:
	var out: Array[int] = []
	for sc in sectors:
		if sc.city and sc.town != "":
			out.append(sc.i)
	return out




func river_local(i: int) -> Array:
	var ris: = rivers_in(i)
	if ris.is_empty():
		return [PackedVector2Array(), 0.0]
	var ri: int = ris[0]
	var c: = sectors[i].centre
	var pts: = PackedVector2Array()
	var box: = Rect2(c - Vector2(SECTOR, SECTOR) * 0.6, Vector2(SECTOR, SECTOR) * 1.2)
	for p: Vector2 in rivers[ri].pts:
		if box.has_point(p):
			pts.append(p - c)
	return [pts, float(rivers[ri].w)]




func is_town(i: int) -> bool:
	return nature != null and not nature.town_of(i).is_empty()



enum Purpose{BATTLE, PAINT, LAYOUT}














func plan_for(i: int, purpose: int, belts: = {}, runs: Array = [], half: = SECTOR * 0.5) -> FarmPlan:
	var sc: = sectors[i]

	var plan: FarmPlan = VillagePlan.new() if is_town(i) and FarmPlan.campaign_angle != INF\
	else FarmPlan.new()





	var gen_whole: = MapGen.active != null and not is_city(i) and OneMapFront.is_whole(self, i, half)\
	and purpose == Purpose.BATTLE
	if (is_city(i) or gen_whole) and FarmPlan.campaign_angle != INF:
		var cp: CityPlan = OneMapPlan.new() if OneMapFront.is_whole(self, i, half)\
		and purpose == Purpose.BATTLE else CityPlan.new()
		cp.as_town = gen_whole
		if cp is OneMapPlan:
			(cp as OneMapPlan).stamp_towns(self, i)


			if terraces != null:
				(cp as OneMapPlan).terraces = ColdCode.alone(ColdCode.FARM_PLAN, terraces.localize.bind(sc.centre))
		var rl: = river_local(i)
		cp.river = rl[0]
		cp.river_hw = float(rl[1]) + 3.0

		if river_net != null:
			cp.water = ColdCode.alone(ColdCode.FARM_PLAN, river_net.localized.bind(sc.centre))

		var craters: PackedFloat32Array = sc.scars.get("craters", PackedFloat32Array())
		cp.war_level = clampf(0.5 + float(craters.size() / 4) / 160.0, 0.5, 0.95)

		if GenRuins.active():
			cp.war_level = maxf(cp.war_level, GenRuins.city_war())
		plan = cp
	plan.no_textures = true
	plan.origin = sc.centre
	plan.layout_only = purpose == Purpose.LAYOUT
	plan.belts_wanted = belts
	if purpose == Purpose.BATTLE:
		plan.extra_runs = runs


	ColdCode.alone(ColdCode.FARM_PLAN, plan.generate.bind(sc.seed, half, Autumn.campaign_style()))
	return plan







func town_points(i: int) -> PackedVector2Array:
	if not is_town(i):
		return PackedVector2Array()
	_pts_lock.lock()
	var got = _town_pts.get(i)
	_pts_lock.unlock()
	if got != null:
		return got
	var local: PackedVector2Array
	if is_city(i):
		var rl: = river_local(i)
		local = ColdCode.alone(ColdCode.FARM_PLAN, CityPlan.layout_points_city.bind(sectors[i].seed, 
			SECTOR * 0.5, rl[0], float(rl[1]) + 3.0, nature.town_of(i) if nature != null else {}))
	else:
		local = ColdCode.alone(ColdCode.FARM_PLAN, 
			VillagePlan.layout_points.bind(sectors[i].seed, SECTOR * 0.5, nature.town_park, 
				nature.town_of(i)))
	var out: = PackedVector2Array()
	for q in local:
		out.append(sectors[i].centre + q)


	if OneMapFlags.enabled() and not is_city(i) and out.size() > 1:
		out = PackedVector2Array([out[1]])
	_pts_lock.lock()
	_town_pts[i] = out
	_pts_lock.unlock()
	return out




func set_town_points(i: int, pts: PackedVector2Array) -> void :
	_pts_lock.lock()
	_town_pts[i] = pts
	_pts_lock.unlock()


var _town_pts: = {}
var _pts_lock: = Mutex.new()





const TOWN_HEAD: = ["Nov", "Star", "Velyk", "Mal", "Zel", "Kras", "Bil", "Chorn", "Hor", "Lys", 
	"Dub", "Ol", "Pol", "Ber", "Vys", "Sos", "Kam", "Yas", "Luh", "Tor", "Hrab", "Mykh", "Ver", "Pid"]
const TOWN_TAIL: = ["ivka", "ove", "yne", "ske", "ychi", "anka", "eve", "ivske", "ky", "opil", "ynka", "avka"]


func _place_towns(rng: RandomNumberGenerator) -> void :
	var used: = {}
	for a in area_count():
		var c0: = a * AREA_COLS
		for band in 3:
			var r0: = int(float(rows) * float(band) / 3.0)
			var r1: = maxi(r0 + 1, int(float(rows) * float(band + 1) / 3.0))
			var c: = mini(c0 + rng.randi_range(0, AREA_COLS - 1), cols - 1)
			var r: = rng.randi_range(r0, r1 - 1)
			var i: = sector_index(c, r)
			if i < 0 or sectors[i].town != "":
				continue
			var name: = ""
			for _try in 8:
				name = TOWN_HEAD[rng.randi() % TOWN_HEAD.size()] + TOWN_TAIL[rng.randi() % TOWN_TAIL.size()]
				if not used.has(name):
					break
			used[name] = true
			sectors[i].town = name



func towns() -> Array[int]:
	var out: Array[int] = []
	for sc in sectors:
		if sc.town != "":
			out.append(sc.i)
	return out




func seed_of(c: int, r: int) -> int:
	return absi(hash(Vector3i(seed, c, r))) % 2000000000


func grid_name(c: int, r: int) -> String:
	return "%s%d" % [LETTERS[c % LETTERS.length()], r + 1]


func extent() -> Vector2:
	return Vector2(float(cols), float(rows)) * SECTOR





func map_margin() -> float:
	return OneMapFront.margin(self) if OneMapFront.on else 0.0



func map_rect() -> Rect2:
	var m: = map_margin()
	return Rect2(Vector2(m, m), extent() - Vector2(m, m) * 2.0)


func sector_index(c: int, r: int) -> int:
	if c < 0 or r < 0 or c >= cols or r >= rows:
		return -1
	return r * cols + c



func sector_at(p: Vector2) -> int:
	return sector_index(int(floor(p.x / SECTOR)), int(floor(p.y / SECTOR)))


func centre_of(i: int) -> Vector2:
	return sectors[i].centre if i >= 0 and i < sectors.size() else Vector2.ZERO



func local_of(i: int, p: Vector2) -> Vector3:
	var o: = centre_of(i)
	return Vector3(p.x - o.x, 0.0, p.y - o.y)



func front_of(i: int, local: Vector3) -> Vector2:
	return centre_of(i) + Vector2(local.x, local.z)


func neighbours(i: int) -> Array[int]:
	var out: Array[int] = []
	if i < 0 or i >= sectors.size():
		return out
	var s: = sectors[i]
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var j: = sector_index(s.c + d.x, s.r + d.y)
		if j >= 0:
			out.append(j)
	return out









var stretches: Array = [PackedInt32Array(), PackedInt32Array()]



func area_of(p: Vector2, side: = 0) -> int:
	var b: PackedInt32Array = stretches[clampi(side, 0, 1)]
	if b.size() < 2:
		return clampi(int(floor(p.x / (SECTOR * AREA_COLS))), 0, area_count() - 1)
	var c: = clampi(int(floor(p.x / SECTOR)), 0, cols - 1)
	for a in b.size() - 1:
		if c < b[a + 1]:
			return a
	return b.size() - 2




func area_count() -> int:
	return maxi(1, int(ceil(float(cols) / float(AREA_COLS))))



func area_span(a: int, side: = 0) -> Vector2:
	var cc: = area_cols(a, side)
	return Vector2(float(cc.x) * SECTOR, minf(float(cc.y) * SECTOR, extent().x))



func area_cols(a: int, side: = 0) -> Vector2i:
	var b: PackedInt32Array = stretches[clampi(side, 0, 1)]
	if b.size() >= 2 and a >= 0 and a < b.size() - 1:
		return Vector2i(b[a], b[a + 1])
	var c0: = clampi(a * AREA_COLS, 0, cols)
	return Vector2i(c0, mini(c0 + AREA_COLS, cols))



func fixed_span(a: int) -> Vector2:
	var x0: = float(a * AREA_COLS) * SECTOR
	return Vector2(x0, minf(x0 + AREA_COLS * SECTOR, extent().x))




func bounds_of(side: int) -> PackedInt32Array:
	var b: PackedInt32Array = stretches[clampi(side, 0, 1)]
	if b.size() == area_count() + 1:
		return b.duplicate()
	var out: = PackedInt32Array()
	for a in area_count():
		out.append(mini(a * AREA_COLS, cols))
	out.append(cols)
	return out




func set_bounds(side: int, b: PackedInt32Array) -> String:
	if b.size() != area_count() + 1:
		return "one stretch a general"
	if b[0] != 0 or b[b.size() - 1] != cols:
		return "the stretches must cover the front"
	for a in b.size() - 1:
		if b[a + 1] <= b[a]:
			return "every general holds at least a column"
	stretches[clampi(side, 0, 1)] = b.duplicate() if b != _default_bounds() else PackedInt32Array()
	return ""


func _default_bounds() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for a in area_count():
		out.append(mini(a * AREA_COLS, cols))
	out.append(cols)
	return out




func _lay_roads(rng: RandomNumberGenerator) -> void :
	roads.clear()
	var e: = extent()
	for side in 2:
		var y: = depots[side].y
		var lateral: = PackedVector2Array()
		var x: = 0.0
		while x <= e.x + 1.0:
			lateral.append(Vector2(x, y + rng.randf_range(-40.0, 40.0)))
			x += SECTOR * 0.5
		roads.append(lateral)
	for a in area_count():
		var span: = fixed_span(a)
		var x: = (span.x + span.y) * 0.5 + rng.randf_range( - SECTOR * 0.4, SECTOR * 0.4)
		var up: = PackedVector2Array()
		var y: = depots[1].y
		while y <= depots[0].y + 1.0:
			up.append(Vector2(x + rng.randf_range(-60.0, 60.0), y))
			y += SECTOR * 0.5
		roads.append(up)




func _lay_rivers() -> void :
	rivers.clear()
	bridges.clear()
	if UserArgs.args.has("--norivers"):
		return
	var defs: Dictionary = CampaignBook.i().fronts
	if defs.is_empty():
		return
	var fd: Dictionary = defs.get("snow_farmland", defs.values()[0])
	var rr: = RandomNumberGenerator.new()
	rr.seed = seed ^ 20942
	var e: = extent()
	for ri in (fd.get("rivers", []) as Array).size():
		var rd: Dictionary = fd.rivers[ri]
		var xs: Array = rd.get("x", [0.5, 0.5, 0.5])
		var wander: = float(rd.get("wander", 60.0))
		var ph: = [rr.randf() * TAU, rr.randf() * TAU, rr.randf() * TAU]
		var pts: = PackedVector2Array()
		var y: = -60.0
		while y <= e.y + 60.0:
			var f: = clampf(y / e.y, 0.0, 1.0)

			var base: = lerpf(float(xs[0]), float(xs[1]), smoothstep(0.0, 1.0, f * 2.0)) if f < 0.5\
			else lerpf(float(xs[1]), float(xs[2]), smoothstep(0.0, 1.0, f * 2.0 - 1.0))
			var off: = sin(y * 0.0031 + ph[0]) * wander + sin(y * 0.0089 + ph[1]) * wander * 0.45\
			+ sin(y * 0.0213 + ph[2]) * wander * 0.18
			pts.append(Vector2(base * e.x + off, y))
			y += RIVER_STEP
		rivers.append({"name": String(rd.get("name", "the river")), "pts": pts, 
			"w": float(rd.get("w", 9.6))})

		for road in roads:
			for k in range(1, road.size()):
				for j in range(1, pts.size()):
					var x = Geometry2D.segment_intersects_segment(road[k - 1], road[k], pts[j - 1], pts[j])
					if x != null:
						_add_bridge(ri, x, (pts[j] - pts[j - 1]).normalized(), true)

		for sh in rd.get("bridges", []):
			var at: = river_point(ri, float(sh) * e.y)
			_add_bridge(ri, at, river_dir(ri, at), false)


func _add_bridge(ri: int, at: Vector2, dir: Vector2, road: bool) -> void :
	for b in bridges:
		if int(b.river) == ri and (b.at as Vector2).distance_to(at) < 120.0:
			b.road = bool(b.road) or road
			return
	bridges.append({"at": at, "dir": dir, "river": ri, "road": road, "sector": sector_at(at)})



func river_point(ri: int, y: float) -> Vector2:
	var pts: PackedVector2Array = rivers[ri].pts
	for j in range(1, pts.size()):
		if pts[j].y >= y:
			var f: = (y - pts[j - 1].y) / maxf(pts[j].y - pts[j - 1].y, 0.001)
			return pts[j - 1].lerp(pts[j], f)
	return pts[pts.size() - 1]



func river_dir(ri: int, at: Vector2) -> Vector2:
	var pts: PackedVector2Array = rivers[ri].pts
	var best: = 1
	var best_d: = INF
	for j in range(1, pts.size()):
		var d: = Geometry2D.get_closest_point_to_segment(at, pts[j - 1], pts[j]).distance_squared_to(at)
		if d < best_d:
			best_d = d
			best = j
	return (pts[best] - pts[best - 1]).normalized()



func rivers_in(s: int) -> Array[int]:
	var out: Array[int] = []
	if s < 0 or s >= sectors.size():
		return out
	var c: = sectors[s].centre
	var h: = SECTOR * 0.5
	var box: = Rect2(c - Vector2(h, h), Vector2(SECTOR, SECTOR))
	for ri in rivers.size():
		for q in (rivers[ri].pts as PackedVector2Array):
			if box.has_point(q):
				out.append(ri)
				break
	return out



func nearest_road(p: Vector2) -> Vector3:
	var best: = Vector2.INF
	var best_d: = INF
	for line in roads:
		for k in range(1, line.size()):
			var q: = Geometry2D.get_closest_point_to_segment(p, line[k - 1], line[k])
			var d: = q.distance_to(p)
			if d < best_d:
				best_d = d
				best = q
	return Vector3(best.x, best.y, best_d)
