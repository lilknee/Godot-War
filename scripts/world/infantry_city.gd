class_name InfantryCity
extends RefCounted









































const CROP: = [0.32, 0.42, 0.52]
const SUMMARY: = "infantry city"

const EDGE_IN: = 30.0
const BASE_GAP: = 112.0


const CUT_OVER: = 150.0
const LEAVE: = 82.0
const PIECE_MIN: = 36.0

const CENTRE_K: = Vector2(0.3, 0.36)
const WORKS_K: = Vector2(0.62, 0.62)
const OLD_K: = 0.65


const TALL_K: = 0.48

const OPEN_YARD: = 0.2

const SQUARE: = Vector2(86.0, 64.0)

const FLAG_ROOM: = 18.0



const FLAG_RING: = 16.0

const GREEN: = Vector2(46.0, 40.0)

const MALLS: = [1, 3, 3]


const HALF_MALL_K: = 0.47
const FORECOURT: = 36.0
const FORECOURT_MIN: = 30.0

const HALF_MALL_REACH: = 360.0


const MALL_FAIR: = 0.16

const CLUSTER: = 70.0
const TWO_ROWS: = 112.0

const TOWN_REACH: = 40.0

const EDGE_N: = 3.4










enum Ring{OPEN, SEA, CLIFFS}
const RING_WORD: = ["OPEN", "SEA", "CLIFFS"]
const RING_KEY: = ["", "S", "C"]

const RING_SUMMARY: = ["", " · by the sea", " · walled by cliffs"]
const RING_LINE: = ["", ", the sea all round it", ", cliffs all round it"]
static var no_ring: bool = UserArgs.args.has("--noinfantryring")



const RING_IN: = [50.0, 110.0, 110.0]
const SHORE_OUT: = 18.0


const CLIFF_OUT: = 6.0
const CLIFF_LEDGE: = 9.0


const NECK_K: = 0.3
const NECK_MIN: = 260.0
const ROUND_P: = 9.0

const NECK_SLACK: = 14.0


const PAST_EDGE: = 500.0

const OUTLINE_N: = 720





static func ring_in(size: = -1) -> float:
	var sz: = size if size >= 0 else (MapGen.active.size if MapGen.active != null else 1)
	if clampi(sz, 0, 2) == 0 and ring_in_small_arg > 0.0:
		return ring_in_small_arg
	return float(RING_IN[clampi(sz, 0, 2)])


static var ring_in_small_arg: float = _arg_f("--ringinsmall", -1.0)


static func _arg_f(name: String, plain: float) -> float:
	for a in UserArgs.args:
		if String(a).begins_with(name + "="):
			return float(String(a).get_slice("=", 1))
	return plain



static func _ring_room(c: Vector2) -> Rect2:
	return Rect2(c - Vector2(FLAG_RING, FLAG_RING), Vector2(FLAG_RING, FLAG_RING) * 2.0)





static var no_floors: bool = UserArgs.args.has("--nocityfloors")

static func plan_problems(P: CityPlan, s: MapGen.Settings) -> Array[String]:
	var bad: Array[String] = []
	var tall: = 0
	var wings: = 0
	for st: CityPlan.Site in P.sites:
		if st.storeys >= 8:
			tall += 1
		if st.mall:
			wings += 1
	var malls: = Mall.plans_of(P).size()
	var want: = 0 if Mall.off else int(MALLS[clampi(s.size, 0, 2)])
	if malls != want or wings != malls * 2:
		bad.append("the city's malls: %d of %d (%d wings)" % [malls, want, wings])
	if P.sites.size() < 20 or tall < 3:
		bad.append("the city's blocks: %d (%d tall)" % [P.sites.size(), tall])
	if IndustrialTown.offered:
		var halls: = 0
		for L: IndustrialTown.Layout in P.industries:
			halls += L.halls.size()
		if P.industries.size() != 2 or halls < (4 if s.size == 0 else 8):
			bad.append("the city's works: %d (%d sheds)" % [P.industries.size(), halls])


	var rail_z: = P.half - MapGen.RAIL_IN
	var ds: Array[float] = []
	for fl: Array in P.get_meta(&"infantry_flags", []):
		if int(fl[2]) == 1:
			var q: Vector2 = fl[0]
			ds.append(minf(q.distance_to(Vector2(0.0, - rail_z)), q.distance_to(Vector2(0.0, rail_z))))
	if ds.size() == 2 and absf(ds[0] - ds[1]) / maxf(maxf(ds[0], ds[1]), 1.0) >= MALL_FAIR:
		bad.append("the halves' malls unfair: %.0f and %.0f m from their railheads" % [ds[0], ds[1]])
	return bad



static func ring() -> int:
	if no_ring or not active():
		return Ring.OPEN
	return clampi(int(MapGen.active.ring), 0, 2)




static func reach(half: float, rg: = -1, size: = -1) -> Vector2:
	var r: = ring() if rg < 0 else rg
	var rx: = maxf(half - (EDGE_IN if r == Ring.OPEN else ring_in(size)), 200.0)
	var rz: = clampf(half - MapGen.RAIL_IN - BASE_GAP, 140.0, rx)
	return Vector2(rx, rz)





static func outline(half: float, seed: int, out: = SHORE_OUT, rg: = Ring.SEA, size: = -1) -> PackedVector2Array:
	var r: = reach(half, rg, size)
	var neck: = maxf(half * 2.0 * NECK_K, NECK_MIN) * 0.5
	var far: = half + PAST_EDGE
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed ^ 789079
	var ph: = [rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU]
	var pts: = PackedVector2Array()
	for k in OUTLINE_N:
		var a: = TAU * float(k) / float(OUTLINE_N)
		var ca: = absf(cos(a))
		var sa: = absf(sin(a))
		var re: = 1.0 / pow(pow(ca / r.x, EDGE_N) + pow(sa / r.y, EDGE_N), 1.0 / EDGE_N)
		re += out + 6.0 * sin(3.0 * a + ph[0]) + 3.5 * sin(7.0 * a + ph[1]) + 1.5 * sin(17.0 * a + ph[2])

		var nk: = neck + 7.0 * sin(5.0 * a + ph[1]) + 4.0 * sin(13.0 * a + ph[2])
		var rn: = minf(nk / maxf(ca, 0.0001), far / maxf(sa, 0.0001))
		var rr: = pow(pow(re, ROUND_P) + pow(rn, ROUND_P), 1.0 / ROUND_P)
		pts.append(Vector2(cos(a), sin(a)) * rr)
	return pts



static func coast(half: float, seed: int) -> PackedVector2Array:
	return outline(half, seed, SHORE_OUT, Ring.SEA)





static func cliffs(half: float, seed: int) -> TerraceSet:
	var ts: = TerraceSet.new()
	var line: = outline(half, seed, SHORE_OUT + CLIFF_OUT, Ring.CLIFFS)
	var neck: = maxf(half * 2.0 * NECK_K, NECK_MIN) * 0.5
	var far: = half + PAST_EDGE
	for side: float in [-1.0, 1.0]:

		var start: = -1
		for k in line.size():
			var here: = line[k].x * side > neck - NECK_SLACK
			var prev: = line[posmod(k - 1, line.size())].x * side > neck - NECK_SLACK
			if here and not prev:
				start = k
				break
		if start < 0:
			continue
		var chain: = PackedVector2Array()
		for i in line.size():
			var q: = line[(start + i) % line.size()]
			if q.x * side <= neck - NECK_SLACK:
				break
			chain.append(q)
		if chain.size() < 8:
			continue


		var last: = chain[chain.size() - 1]
		var first: = chain[0]
		var corner: = far + 60.0
		chain.append(Vector2(side * corner, signf(last.y) * corner))
		chain.append(Vector2(side * corner, signf(first.y) * corner))
		var tid: = ts._add(_thinned(chain), TerraceSet.Kind.MESA, 1, -1)
		if tid < 0:
			continue
		ts.terraces[tid].name = "the west cliffs" if side < 0.0 else "the east cliffs"
		_open_far(ts.terraces[tid], half)
		var inner: Array = Geometry2D.offset_polygon(ts.terraces[tid].outline, - CLIFF_LEDGE, Geometry2D.JOIN_ROUND)
		var best: = PackedVector2Array()
		for poly: PackedVector2Array in inner:
			if poly.size() > best.size():
				best = poly
		best = _thinned(best)
		if best.size() >= 6:
			var sid: = ts._add(best, TerraceSet.Kind.MESA, 2, tid)
			if sid >= 0:
				ts.terraces[sid].name = ts.terraces[tid].name
				_open_far(ts.terraces[sid], half)
	ts._finish()
	ts.set_meta(&"no_sites", true)
	return ts





const FAR_OPEN: = PAST_EDGE - 60.0


static func _open_far(t: TerraceSet.Terrace, half: float) -> void :
	var m: = t.outline.size()
	var lim: = half + FAR_OPEN
	for i in m:
		var a: = t.outline[i]
		var b: = t.outline[(i + 1) % m]
		if maxf(absf(a.x), absf(a.y)) > lim and maxf(absf(b.x), absf(b.y)) > lim:
			t.open[i] = 1





static func _thinned(poly: PackedVector2Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var n: = poly.size()
	for i in n:
		var q: = poly[i]
		if not out.is_empty() and q.distance_to(out[out.size() - 1]) < 1.5:
			continue
		out.append(q)
	var changed: = true
	while changed and out.size() > 6:
		changed = false
		var keep: = PackedVector2Array()
		var m: = out.size()
		for i in m:
			var a: = out[posmod(i - 1, m)]
			var b: = out[i]
			var c: = out[(i + 1) % m]
			var u: = (b - a)
			var v: = (c - b)
			if u.length() < 0.01 or v.length() < 0.01:
				changed = true
				continue
			if absf(u.normalized().cross(v.normalized())) < 0.006 and u.dot(v) > 0.0:
				changed = true
				continue
			keep.append(b)
		out = keep
	return out



static func active() -> bool:
	return MapGen.active != null and MapGen.active.urban



static func across_km(size: int) -> float:
	return 2.8 * float(CROP[clampi(size, 0, 2)])



static func sync(_cfg, _mode_on: bool) -> void :
	pass



static func town_radius() -> float:
	return OneMapFront.half()





static var timed: bool = UserArgs.args.has("--ictime")
static var _t_us: = 0
static var _t_line: = PackedStringArray()


static func _tick(what: String) -> void :
	if not timed:
		return
	var now: = Time.get_ticks_usec()
	_t_line.append("%s %d" % [what, (now - _t_us) / 1000])
	_t_us = now



static func lay(P: CityPlan) -> void :
	_t_us = Time.get_ticks_usec()
	_t_line = PackedStringArray()
	_lay(P)
	if timed:
		print("[icity] lay ms: %s" % ", ".join(_t_line))


static func _lay(P: CityPlan) -> void :
	var rng: RandomNumberGenerator = P._rng
	var size: = clampi(MapGen.active.size, 0, 2) if MapGen.active != null else 1
	_clear(P)
	var rr: = reach(P.half)
	var rx: = rr.x
	var rz: = rr.y
	P.radius = rx
	P.profile = 2
	P.war_level = 0.6
	_outline(P, rx, rz, rng)

	var ax: = 1

	var c0: = rng.randf_range(8.0, 16.0) * (-1.0 if rng.randf() < 0.5 else 1.0)
	var m_off: = SQUARE.y * 0.5 + CityPlan.CROSS_W * 0.5 + VillagePlan.STREET_VERGE + 1.6
	var m0: = - m_off if rng.randf() < 0.5 else m_off
	var x1: = rng.randf_range(0.4, 0.47) * rx
	var z1: = rng.randf_range(0.53, 0.6) * rz
	var prospekt: = _avenue(P, 1, c0, CityPlan.AVENUE_W, rng)
	var cross: = _avenue(P, 0, m0, CityPlan.CROSS_W, rng)
	var west: = _avenue(P, 1, - x1 + rng.randf_range(-6.0, 6.0), CityPlan.CROSS_W, rng)
	var east: = _avenue(P, 1, x1 + rng.randf_range(-6.0, 6.0), CityPlan.CROSS_W, rng)
	var north: = _avenue(P, 0, - z1 + rng.randf_range(-6.0, 6.0), CityPlan.CROSS_W, rng)
	var south: = _avenue(P, 0, z1 + rng.randf_range(-6.0, 6.0), CityPlan.CROSS_W, rng)
	if prospekt == null or cross == null:
		return
	for a: VillagePlan.Street in [prospekt, west, east]:
		for b: VillagePlan.Street in [cross, north, south]:
			if a != null and b != null:
				P.village_junctions.append(P._meet(a, b))

	var x: = P._meet(prospekt, cross)
	var qb: = 1.0 if m0 < 0.0 else -1.0
	var qa: = 1.0 if c0 < 0.0 else -1.0
	var sq: = P._corner(x, cross, prospekt, qa, qb, SQUARE)
	var sq_plot: = TownPlan.Plot.new()
	sq_plot.rect = sq
	sq_plot.square = true
	sq_plot.park = true
	sq_plot.front = P._front_dir(cross.axis, qb)
	P._add_plot(sq_plot, 0)
	P.square_at = sq.get_center()
	P.park = sq
	P.keep_off.append(sq.grow(2.0))
	var flags: Array = [[sq.get_center(), "CITY SQUARE", 0]]
	_tick("avenues")

	var ulines: Array = []
	for s in [north, cross, south]:
		if s != null:
			ulines.append(s)
	ulines.sort_custom( func(a: VillagePlan.Street, b: VillagePlan.Street) -> bool: return a.at < b.at)
	var wlines: Array = []
	for s in [west, prospekt, east]:
		if s != null:
			wlines.append(s)
	wlines.sort_custom( func(a: VillagePlan.Street, b: VillagePlan.Street) -> bool: return a.at < b.at)
	var far: = P.radius * 1.06
	var todo: Array = []
	for iu in ulines.size() + 1:
		for iw in wlines.size() + 1:
			var pc: = SovietCity.Piece.new()
			pc.u0 = - far if iu == 0 else (ulines[iu - 1] as VillagePlan.Street).at
			pc.u1 = far if iu == ulines.size() else (ulines[iu] as VillagePlan.Street).at
			pc.w0 = - far if iw == 0 else (wlines[iw - 1] as VillagePlan.Street).at
			pc.w1 = far if iw == wlines.size() else (wlines[iw] as VillagePlan.Street).at
			pc.by = [null if iu == 0 else ulines[iu - 1], null if iu == ulines.size() else ulines[iu], 
				null if iw == 0 else wlines[iw - 1], null if iw == wlines.size() else wlines[iw]]
			todo.append(pc)
	var pieces: Array = []
	var guard: = 0
	while not todo.is_empty() and guard < 900:
		guard += 1
		var pc: SovietCity.Piece = todo.pop_back()
		var halves: = _cut(P, pc, ax, rng)
		if halves.is_empty():
			pieces.append(pc)
		else:
			todo.append_array(halves)
	_tick("pieces")

	var zones: = {"centre": [], "micro": [], "works_w": [], "works_e": [], "old_n": [], "old_s": []}
	for pc: SovietCity.Piece in pieces:
		var q: = SovietCity._ground(P, pc, ax)
		if q.size.x < 22.0 or q.size.y < 22.0:
			continue
		if q.intersects(sq.grow(3.0)):
			q = SovietCity._off(q, sq.grow(3.0))
			if q.size.x < 22.0 or q.size.y < 22.0:
				continue
		if not P._dry(q, 6.0):
			continue
		var c: = q.get_center()
		var nx: = absf(c.x) / rx
		var nz: = absf(c.y) / rz
		var zone: = "micro"
		if nx < CENTRE_K.x and nz < CENTRE_K.y:
			zone = "centre"
		elif nx > WORKS_K.x and nz < WORKS_K.y and IndustrialTown.offered:
			zone = "works_w" if c.x < 0.0 else "works_e"
		elif nz > OLD_K:
			zone = "old_n" if c.y < 0.0 else "old_s"
		(zones[zone] as Array).append([q, pc])
	_tick("districts")

	var storeys: = 2 if size == 0 else Mall.STOREYS
	var want: = 0 if Mall.off else int(MALLS[size])
	if want >= 1:
		var m: = _mall_in(P, zones.centre, sq.get_center(), sq.get_center(), rng, storeys)
		if m == null:
			m = _mall_in(P, zones.micro, sq.get_center(), sq.get_center(), rng, storeys)
		if m != null:
			m.name = "CENTRAL MALL"
	if want >= 3:

		var pair: = _mall_pair(P, zones.micro, c0, rz, rng, storeys, FORECOURT)

		if pair.is_empty():
			pair = _mall_pair(P, zones.micro, c0, rz, rng, storeys, FORECOURT_MIN)
		for mh: Mall.Plan in pair:
			var pz: = Mall.forecourt(mh)
			mh.name = "NORTH MALL" if pz.get_center().y < 0.0 else "SOUTH MALL"
			flags.append([pz.get_center(), mh.name, 1])
			P.keep_off.append(pz)
			P.keep_off.append(_ring_room(pz.get_center()))
	_tick("malls")

	for side: String in ["works_w", "works_e"]:
		var sgn: = -1.0 if side == "works_w" else 1.0
		var grounds: Array = zones[side]
		if grounds.is_empty():
			continue
		var target: = Vector2(sgn * 0.8 * rx, 0.0)
		var best: Array = []
		for g: Array in grounds:
			if best.is_empty() or (g[0] as Rect2).get_center().distance_to(target) < (best[0] as Rect2).get_center().distance_to(target):
				best = g
		var bq: Rect2 = best[0]
		var room_c: = Vector2(clampf(target.x, bq.position.x + FLAG_ROOM, bq.end.x - FLAG_ROOM), 
			clampf(target.y, bq.position.y + FLAG_ROOM, bq.end.y - FLAG_ROOM))
		var room: = Rect2(room_c - Vector2(FLAG_ROOM, FLAG_ROOM), Vector2(FLAG_ROOM, FLAG_ROOM) * 2.0)
		P.keep_off.append(room)
		var gs: Array = []
		for g: Array in grounds:
			var q: Rect2 = g[0]
			if q.intersects(room):
				q = SovietCity._off(q, room.grow(1.5))
			if q.size.x >= 18.0 and q.size.y >= 18.0:
				gs.append([q, g[1]])
		gs.sort_custom( func(a: Array, b: Array) -> bool: return (a[0] as Rect2).get_area() > (b[0] as Rect2).get_area())
		var L: = IndustrialTown.Layout.new()
		L.radius = sqrt(_area_of(gs)) * 0.6
		L.centre = room_c
		for g: Array in gs:
			L.grounds.append(g[0] as Rect2)
		IndustrialTown._programme(P, L, gs, ax, rng)
		IndustrialTown._fences(P, L, gs, ax, rng)
		_occupy_works(P, L)
		P.industries.append(L)
		if P.industry == null:
			P.industry = L
		flags.append([room_c, "WEST WORKS" if sgn < 0.0 else "EAST WORKS", 0])
	_tick("works")

	for side: String in ["old_n", "old_s"]:
		var sgn: = -1.0 if side == "old_n" else 1.0
		var grounds: Array = zones[side]
		var target: = Vector2(c0 + rng.randf_range(-0.15, 0.15) * rx, sgn * 0.86 * rz)
		var best: Array = []
		for g: Array in grounds:
			var q: Rect2 = g[0]
			if q.size.x < GREEN.x * 0.7 or q.size.y < GREEN.y * 0.7:
				continue
			if best.is_empty() or q.get_center().distance_to(target) < (best[0] as Rect2).get_center().distance_to(target):
				best = g
		if not best.is_empty():
			var bq: Rect2 = best[0]
			var gc: = bq.get_center()
			var gsz: = Vector2(minf(GREEN.x, bq.size.x - 4.0), minf(GREEN.y, bq.size.y - 4.0))
			var green: = Rect2(gc - gsz * 0.5, gsz)
			P.yards.append(green)
			P.keep_off.append(green)
			P.keep_off.append(_ring_room(gc))
			SovietCity._occupy(P, green)
			flags.append([gc, "NORTH TOWN" if sgn < 0.0 else "SOUTH TOWN", 2])
		for g: Array in grounds:
			if g == best:
				continue
			var q: Rect2 = g[0]
			if rng.randf() > 0.24:
				continue
			var long_x: = q.size.x >= q.size.y
			var secs: = clampi(int(floor(((q.size.x if long_x else q.size.y) - 6.0) / PanelLayout.SECTION_L)), 1, 2)
			var have: = P.sites.size()
			if P._slab(q, long_x, secs, rng.randf() < 0.5, rng.randf_range(0.2, 0.8), 3 if rng.randf() < 0.55 else 4):
				for k in range(have, P.sites.size()):
					SovietCity._occupy(P, P.sites[k].rect.grow(5.0))
	_tick("old towns")

	for g: Array in zones.centre:
		_clusters(P, g[0], rng, true, rz)
	for g: Array in zones.micro:
		_clusters(P, g[0], rng, false, rz)
	_tick("clusters")
	SovietCity._yards_off_rooms(P)
	_tick("yards off rooms")

	var taken: = P._occupied.size()
	P._occupied.append_array(P.keep_off)
	_town_rows(P, rx, rz)
	_tick("rows")
	for k in P.keep_off.size():
		P._occupied.remove_at(taken)
	_houses_in_towns(P, rx, rz)
	_tick("houses")
	P._gardens()
	_tick("gardens")
	P.set_meta(&"infantry_flags", flags)




static func _avenue(P: CityPlan, axis: int, at: float, w: float, rng: RandomNumberGenerator) -> VillagePlan.Street:
	var sp: = _chord(P, axis, at, 1.0)
	if sp.y - sp.x < 80.0:
		return null
	var s: = P._street(axis, at, sp.x, sp.y, w, true)
	SovietCity._bend(s, rng.randf_range(3.0, 7.0), rng.randf_range(2.2, 3.2) * P.radius, rng)
	return s



static func _clear(P: CityPlan) -> void :
	P.streets.clear()
	P.plots.clear()
	P.gardens.clear()
	P.village_junctions.clear()
	P._occupied.clear()
	P._plot_street = PackedInt32Array()
	P.sites.clear()
	P.yards.clear()
	P.quarters.clear()
	P.bridges_at.clear()
	P.keep_off.clear()
	P.industry = null
	P.industries.clear()
	P.set_meta(&"malls", [])
	P.set_meta(&"infantry_flags", [])



static func _outline(P: CityPlan, rx: float, rz: float, rng: RandomNumberGenerator) -> void :
	P.set_meta(&"ic_r", Vector2(rx, rz))
	rng.randf()
	rng.randf()
	P._shape = PackedFloat32Array()
	P._shape.resize(CityPlan.SHAPE_BINS)
	for k in CityPlan.SHAPE_BINS:
		var a: = TAU * float(k) / float(CityPlan.SHAPE_BINS)
		var cx: = absf(cos(a)) / rx
		var cz: = absf(sin(a)) / rz
		var r: = 1.0 / pow(pow(cx, EDGE_N) + pow(cz, EDGE_N), 1.0 / EDGE_N)
		P._shape[k] = clampf(r / rx, 0.2, 1.0)




static func _chord(P: CityPlan, axis: int, o: float, k: float) -> Vector2:
	var r: Vector2 = P.get_meta(&"ic_r", Vector2(P.radius, P.radius))
	var a_r: = (r.x if axis == 0 else r.y) * k
	var o_r: = (r.y if axis == 0 else r.x) * k
	var f: = absf(o) / maxf(o_r, 0.001)
	if f >= 1.0:
		return Vector2.ZERO
	var ext: = a_r * pow(1.0 - pow(f, EDGE_N), 1.0 / EDGE_N)
	return Vector2( - ext, ext)




static func _cut(P: CityPlan, pc: SovietCity.Piece, ax: int, rng: RandomNumberGenerator) -> Array:
	var r: = P.radius
	var mid_u: = (maxf(pc.u0, - r) + minf(pc.u1, r)) * 0.5
	var mid_w: = (maxf(pc.w0, - r) + minf(pc.w1, r)) * 0.5
	var su: = _chord(P, ax, mid_w, 0.98)
	var sw: = _chord(P, 1 - ax, mid_u, 0.98)
	var u0: = maxf(pc.u0, su.x) if pc.by[0] == null else pc.u0
	var u1: = minf(pc.u1, su.y) if pc.by[1] == null else pc.u1
	var w0: = maxf(pc.w0, sw.x) if pc.by[2] == null else pc.w0
	var w1: = minf(pc.w1, sw.y) if pc.by[3] == null else pc.w1
	var len_u: = u1 - u0
	var len_w: = w1 - w0
	var longest: = maxf(len_u, len_w)
	if longest < LEAVE:
		return []
	if longest < CUT_OVER and rng.randf() < 0.5:
		return []
	var cut_u: = len_u >= len_w
	var lo: = u0 if cut_u else w0
	var hi: = u1 if cut_u else w1
	if hi - lo < PIECE_MIN * 2.0:
		return []
	var t: = lerpf(lo, hi, rng.randf_range(0.36, 0.64))
	t = clampf(t, lo + PIECE_MIN, hi - PIECE_MIN)

	var clear: = FLAG_ROOM + CityPlan.GRID_W * 0.5 + VillagePlan.STREET_VERGE
	for room: Rect2 in P.keep_off:
		var f: = room.get_center()
		var fu: = f.y if ax == 1 else f.x
		var fw: = f.x if ax == 1 else f.y
		var f_along: = fu if cut_u else fw
		var f_across: = fw if cut_u else fu
		if f_across < (w0 if cut_u else u0) - FLAG_ROOM or f_across > (w1 if cut_u else u1) + FLAG_ROOM:
			continue
		var half_room: = (room.size.y if (ax == 1) == cut_u else room.size.x) * 0.5
		if absf(t - f_along) < clear + half_room - FLAG_ROOM:
			t = f_along + (clear + half_room - FLAG_ROOM) * (1.0 if t >= f_along else -1.0)
			if t < lo + PIECE_MIN or t > hi - PIECE_MIN:
				return []
	var s_axis: = (1 - ax) if cut_u else ax
	var span: = _chord(P, s_axis, t, 0.98)
	var b_lo: VillagePlan.Street = pc.by[2] if cut_u else pc.by[0]
	var b_hi: VillagePlan.Street = pc.by[3] if cut_u else pc.by[1]
	var e_lo: float = span.x if b_lo == null else b_lo.across(t)
	var e_hi: float = span.y if b_hi == null else b_hi.across(t)
	if e_hi - e_lo < CityPlan.SHAPE_STREET_MIN:
		return []
	var s: = P._street(s_axis, t, e_lo, e_hi, CityPlan.GRID_W, false)
	P._straighten(s, 1.2)
	s.closed = [b_lo != null, b_hi != null]
	for b: VillagePlan.Street in [b_lo, b_hi]:
		if b != null:
			P.village_junctions.append(s.point(e_lo if b == b_lo else e_hi))
	var a: = SovietCity.Piece.new()
	var b2: = SovietCity.Piece.new()
	for h: SovietCity.Piece in [a, b2]:
		h.u0 = pc.u0
		h.u1 = pc.u1
		h.w0 = pc.w0
		h.w1 = pc.w1
		h.by = pc.by.duplicate()
	if cut_u:
		a.u1 = t
		a.by[1] = s
		b2.u0 = t
		b2.by[0] = s
	else:
		a.w1 = t
		a.by[3] = s
		b2.w0 = t
		b2.by[2] = s
	return [a, b2]




static func _mall_in(P: CityPlan, grounds: Array, at: Vector2, toward: Vector2, rng: RandomNumberGenerator, 
		storeys: int) -> Mall.Plan:
	var order: = grounds.duplicate()
	order.sort_custom( func(a: Array, b: Array) -> bool:
		return (a[0] as Rect2).get_center().distance_to(at) < (b[0] as Rect2).get_center().distance_to(at))
	for g: Array in order:
		var q: Rect2 = g[0]
		if q.get_center().distance_to(at) > 260.0:
			break
		var m: = Mall.plan_on(P, q, rng, toward, storeys)
		if m != null:
			grounds.erase(g)
			return m
	return null






static func _mall_pair(P: CityPlan, grounds: Array, c0: float, rz: float, rng: RandomNumberGenerator, 
		storeys: int, fore: float) -> Array:
	var rail_z: = P.half - MapGen.RAIL_IN
	var cands: Array = [[], []]
	for g: Array in grounds:
		var q: Rect2 = g[0]
		var c: = q.get_center()
		var side: = 0 if c.y < 0.0 else 1
		var target: = Vector2(c0, (-1.0 if side == 0 else 1.0) * HALF_MALL_K * rz)
		if c.distance_to(target) > HALF_MALL_REACH:
			continue
		var m: = Mall.layout_for(q, target, fore, storeys)
		if m == null:
			continue
		var f: = Mall.forecourt(m).get_center()
		var rail: = Vector2(0.0, - rail_z if side == 0 else rail_z)
		(cands[side] as Array).append([g, target, f.distance_to(rail), c.distance_to(target)])
	var best: Array = []
	var best_cost: = INF
	for a: Array in cands[0]:
		for b: Array in cands[1]:
			var cost: = absf(float(a[2]) - float(b[2])) + 0.25 * (float(a[3]) + float(b[3]))
			if cost < best_cost:
				best_cost = cost
				best = [a, b]
	if best.is_empty():
		return []
	var out: Array = []
	for e: Array in best:
		var g: Array = e[0]
		var m: = Mall.plan_on(P, g[0] as Rect2, rng, e[1] as Vector2, storeys, fore)
		if m != null:
			grounds.erase(g)
			out.append(m)
	return out





static func _clusters(P: CityPlan, q: Rect2, rng: RandomNumberGenerator, centre: bool, rz: float) -> void :
	var long_x: = q.size.x >= q.size.y
	var long_len: = q.size.x if long_x else q.size.y
	var short_len: = q.size.y if long_x else q.size.x
	var gap: = CityPlan.BLOCK_GAP * 2.0
	var n_long: = clampi(int(round(long_len / CLUSTER)), 1, 4)
	var n_short: = 2 if short_len >= TWO_ROWS else 1
	var cuts_l: = SovietCity._shares(long_len, n_long, gap, rng)
	var cuts_s: = SovietCity._shares(short_len, n_short, gap, rng)
	for a: Vector2 in cuts_l:
		for b: Vector2 in cuts_s:
			var sub: = Rect2(q.position.x + a.x, q.position.y + b.x, a.y, b.y) if long_x\
			else Rect2(q.position.x + b.x, q.position.y + a.x, b.y, a.y)
			if sub.size.x < 20.0 or sub.size.y < 20.0:
				continue
			var nz: = absf(sub.get_center().y) / rz
			if not centre and rng.randf() < OPEN_YARD:
				P.yards.append(sub.grow(-2.0))
				SovietCity._occupy(P, sub)
				continue
			P.quarters.append(sub)
			if centre or nz < TALL_K:
				P._microdistrict(sub, 0.12 if centre else nz)
			else:
				P._low_blocks(sub)
			SovietCity._occupy(P, sub)



static func _occupy_works(P: CityPlan, L: IndustrialTown.Layout) -> void :
	for h in L.halls:
		SovietCity._occupy(P, h.rect.grow(2.0))
	for b in L.bunds:
		SovietCity._occupy(P, b.grow(1.0))
	for s in L.silos:
		SovietCity._occupy(P, s.rect.grow(1.5))
		SovietCity._occupy(P, s.tower.grow(1.0))
	for s in L.stacks:
		SovietCity._occupy(P, Rect2(s.at - Vector2(4.0, 4.0), Vector2(8.0, 8.0)))
	for k in L.coolers:
		SovietCity._occupy(P, Rect2(k.at - Vector2(k.r + 2.0, k.r + 2.0), Vector2(k.r + 2.0, k.r + 2.0) * 2.0))
	for y in L.yards:
		SovietCity._occupy(P, y.rect)


static func _area_of(gs: Array) -> float:
	var a: = 0.0
	for g: Array in gs:
		a += (g[0] as Rect2).get_area()
	return a






static func _town_rows(P: CityPlan, rx: float, rz: float) -> void :
	var all: = P.streets
	var near: Array[int] = []
	for si in all.size():
		for q: Vector2 in all[si].pts:
			if _towny(q, rx, rz, TOWN_REACH):
				near.append(si)
				break
	var sub: Array[VillagePlan.Street] = []
	for si in near:
		sub.append(all[si])
	var p0: = P.plots.size()
	P.streets = sub
	for j in sub.size():
		for side: float in [-1.0, 1.0]:
			P._plot_row(j, side)
	P.streets = all
	for k in range(p0, P.plots.size()):
		P._plot_street[k] = near[P._plot_street[k]]



static func _towny(q: Vector2, rx: float, rz: float, pad: = 0.0) -> bool:
	var nx: = (absf(q.x) + pad) / rx
	var nz: = (absf(q.y) + pad) / rz
	return nz > OLD_K - 0.05 or (nx > WORKS_K.x and nz > WORKS_K.y - 0.04)




static func _houses_in_towns(P: CityPlan, rx: float, rz: float) -> void :
	var keep: Array = []
	var keep_street: = PackedInt32Array()
	for i in P.plots.size():
		var p: TownPlan.Plot = P.plots[i]
		if not (p.square or p.church):
			var c: = p.rect.get_center()
			var town: = _towny(c, rx, rz)
			if not town or not P._dry(p.rect, 4.0):
				continue
			var on_room: = false
			for room: Rect2 in P.keep_off:
				if room.intersects(p.rect):
					on_room = true
					break
			if on_room:
				continue
		keep.append(p)
		keep_street.append(P._plot_street[i])
	P.plots = keep
	P._plot_street = keep_street







static func flag_rows(p: CityPlan, sector: int) -> Array:
	var rows: Array = []
	var flags: Array = p.get_meta(&"infantry_flags", []) if p.has_meta(&"infantry_flags") else []
	for f: Array in flags:
		rows.append([f[0] as Vector2, "", sector, -1, String(f[1]), int(f[2]) == 1])
	return rows
