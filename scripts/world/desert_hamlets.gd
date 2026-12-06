class_name DesertHamlets
extends RefCounted




















static var off: = UserArgs.args.has("--nohamlets")


const CITY_N: = Vector2i(3, 4)
const CITY_OUT: = Vector2(55.0, 150.0)


const CLIFF_N: = Vector2i(3, 5)
const CLIFF_OUT: = 3.0
const CLIFF_IN: = 0.72

const CITY_R: = Vector2(46.0, 62.0)
const CLIFF_R: = Vector2(38.0, 52.0)


const TOP_R: = Vector2(22.0, 40.0)
const TOP_R_K: = 1.4
const TOP_KEEP: = 2.5
const HEAD_KEEP: = 7.0


const TOP_HOUSES: = 2
const TOP_FRAME: = 40.0

const APART: = 60.0
const FOOT_KEEP: = 26.0
const TRACK_KEEP: = 7.0

const ROAD_IN: = 0.42

const JOIN_MAX: = 260.0
const TRACK_W: = 6.2

const ROAD_HW: = 2.7
const VERGE: = 3.4


class Site:

	var centre: = Vector2.ZERO
	var radius: = 44.0

	var axis: = 0
	var seed_v: = 0

	var at_cliff: = false

	var join: = Vector2.INF



	var top: = -1
	var top_y: = 0.0

	func copy_less(o: Vector2) -> Site:
		var s: = Site.new()
		s.centre = centre - o
		s.radius = radius
		s.axis = axis
		s.seed_v = seed_v
		s.at_cliff = at_cliff
		s.join = join - o if join != Vector2.INF else Vector2.INF
		s.top = top
		s.top_y = top_y
		return s







static func sites_for(ts: TerraceSet, k, seed_v: int) -> Array:
	var out: Array = []
	if off:
		return out
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ 4866535

	var want: = rng.randi_range(CITY_N.x, CITY_N.y)
	var a0: = rng.randf() * TAU
	for q in want:
		for _try in 14:
			var r: = rng.randf_range(CITY_R.x, CITY_R.y)
			var a: = a0 + TAU * (float(q) + rng.randf_range(-0.3, 0.3)) / float(want)
			var c: Vector2 = k.city + Vector2.from_angle(a) * (float(k.city_r) + r + rng.randf_range(CITY_OUT.x, CITY_OUT.y))
			if _site_ok(ts, k, c, r, out):
				out.append(_site(ts, k, c, r, false, _city_axis(c - k.city), rng))
				break


	var cands: Array = []
	for t: TerraceSet.Terrace in ts.terraces:
		if t.level != 1:
			continue
		var n: = t.outline.size()
		var step: = maxi(3, n / 24)
		for i in range(0, n, step):
			if t.open[i] == 1 or t.open[posmod(i - 1, n)] == 1:
				continue
			var a: = t.outline[posmod(i - 1, n)]
			var b: = t.outline[(i + 1) % n]
			var tng: = (b - a).normalized()

			var out_n: = Vector2( - tng.y, tng.x)
			if ts.level_at(t.outline[i] + out_n * 4.0) >= t.level:
				out_n = - out_n
			cands.append([t.id, t.outline[i], out_n, tng])
	for i in range(cands.size() - 1, 0, -1):
		var j: = rng.randi_range(0, i)
		var tmp = cands[i]
		cands[i] = cands[j]
		cands[j] = tmp
	var cliff_want: = rng.randi_range(CLIFF_N.x, CLIFF_N.y)
	var per: = {}
	for cd: Array in cands:
		if out.size() - want >= cliff_want:
			break
		var tid: int = cd[0]
		var most: = 2 if ts.terraces[tid].kind == TerraceSet.Kind.RIDGE else 1
		if int(per.get(tid, 0)) >= most:
			continue
		var r: = rng.randf_range(CLIFF_R.x, CLIFF_R.y)
		var c: Vector2 = (cd[1] as Vector2) + (cd[2] as Vector2) * (TerraceSet.EDGE_R + CLIFF_OUT + r * CLIFF_IN)
		if not _site_ok(ts, k, c, r, out):
			continue
		var tg: Vector2 = cd[3]

		out.append(_site(ts, k, c, r, true, 0 if absf(tg.x) >= absf(tg.y) else 1, rng))
		per[tid] = int(per.get(tid, 0)) + 1



	var trng: = RandomNumberGenerator.new()
	trng.seed = seed_v ^ 7401894




	var first: Array = []
	var rest: Array = []
	for st: HillSites.Site in ts.sites:
		if st.village:
			first.append(st)
		elif minf(st.space.x, st.space.y) >= HillSites.VILLAGE_ROOM * 0.85:
			rest.append(st)
	rest.sort_custom( func(a: HillSites.Site, b: HillSites.Site) -> bool:
		return minf(a.space.x, a.space.y) > minf(b.space.x, b.space.y))
	var want_tops: = int(round(float(ts.sites.size()) * HillSites.VILLAGE_SHARE))
	var made: = 0
	for st: HillSites.Site in first + rest:
		st.village = false
		if made >= want_tops or HillSites.no_villages:
			continue
		var s: = Site.new()
		s.centre = st.centre
		s.radius = clampf(minf(st.space.x, st.space.y) * TOP_R_K, TOP_R.x, TOP_R.y)
		s.axis = 0 if absf(st.face.x) >= absf(st.face.y) else 1
		s.seed_v = trng.randi() & 2147483647
		s.top = st.terrace
		s.top_y = st.y
		var tv: = _lay_top(s, ts)
		var n: = 0
		for c in tv.compounds:
			if (c.kind == VillagesPlan.Kind.HOUSE or c.kind == VillagesPlan.Kind.SHOP) and c.house.size.x > 0.0:
				n += 1
		if n >= TOP_HOUSES:
			st.village = true
			out.append(s)
			made += 1
	return out





static func _lay_top(st: Site, ts: TerraceSet) -> VillagesPlan:
	var h: = DesertHamlets.new()
	h._ts = ts
	h.sites = [st]
	var vp_t: = VillagesPlan.new()
	var c: = st.centre
	vp_t.avoid = func(r: Rect2) -> bool:
		return h._refuses(Rect2(r.position + c, r.size))
	vp_t.lay_given([[Vector2.ZERO, st.radius, st.axis, st.seed_v]], st.radius + TOP_FRAME)
	return vp_t


static func _site(ts: TerraceSet, k, c: Vector2, r: float, at_cliff: bool, axis: int, 
		rng: RandomNumberGenerator) -> Site:
	var s: = Site.new()
	s.centre = c
	s.radius = r
	s.axis = axis
	s.at_cliff = at_cliff
	s.seed_v = rng.randi() & 2147483647
	s.join = _join(ts, k, c, r)
	return s



static func _city_axis(d: Vector2) -> int:
	return 1 if absf(d.x) >= absf(d.y) else 0





static func _site_ok(ts: TerraceSet, k, c: Vector2, r: float, placed: Array) -> bool:
	if not k.clear_of(c, r + 34.0):
		return false
	for o: Site in placed:
		if c.distance_to(o.centre) < r + o.radius + APART:
			return false
	var step: = 9.0
	var y: = - r * 0.8
	while y <= r * 0.8:
		var x: = - r * 0.8
		while x <= r * 0.8:
			if x * x + y * y <= r * r * 0.64 and not ts.clear_at(c + Vector2(x, y)):
				return false
			x += step
		y += step
	if float(k.road_d(c, r)) < r * ROAD_IN:
		return false
	for rp: TerraceSet.Ramp in ts.ramps:
		if rp.foot().distance_to(c) < r * 1.18 + FOOT_KEEP:
			return false
	for tr: HillSites.Track in ts.tracks:
		for q in tr.pts:
			if q.distance_to(c) < r * 1.18 + TRACK_KEEP:
				return false
	return true




static func _join(ts: TerraceSet, k, c: Vector2, r: float) -> Vector2:
	var best: = Vector2.INF
	var best_d: = JOIN_MAX
	for line: PackedVector2Array in k.roads:
		for i in range(1, line.size()):
			var q: = Geometry2D.get_closest_point_to_segment(c, line[i - 1], line[i])
			var d: = q.distance_to(c)
			if d < best_d:
				best_d = d
				best = q
	if best == Vector2.INF or best_d < r * 0.9:
		return Vector2.INF
	var n: = int(ceil(best_d / 6.0))
	for i in range(1, n):
		var q: = c.lerp(best, float(i) / float(n))
		if not ts.clear_at(q):
			return Vector2.INF

		if ts.water != null and not ts.water.clear(q, 10.0):
			return Vector2.INF
	return best





var vp: VillagesPlan = null
var sites: Array = []
var tracks: Array = []




var bridges: Array = []


const BRIDGE_GAP: = Vector2(2.2, 6.5)
const BRIDGE_W: = 1.9
const BRIDGE_CORNER: = 1.5
const BRIDGES_MOST: = 3
const BRIDGE_ODDS: = 0.65
const BRIDGE_ARCH: = 0.6

var discs: Array = []
var _near: = Rect2()
const GAP_FAR: = 700.0
var _ts: TerraceSet = null
var _lines: Array = []
var _line_rects: Array[Rect2] = []
var _river: PackedVector2Array = PackedVector2Array()
var _river_hw: = 0.0

var top_refused: = {"ground": 0, "head": 0, "track": 0, "taken": 0}




static func layout(given: Array, ts: TerraceSet, lines: Array, river: PackedVector2Array, river_hw: float, 
		half: float) -> DesertHamlets:
	var h: = DesertHamlets.new()
	h._ts = ts
	h._river = river
	h._river_hw = river_hw
	for line: PackedVector2Array in lines:
		if line.size() < 2:
			continue
		var rr: = Rect2(line[0], Vector2.ZERO)
		for q in line:
			rr = rr.expand(q)
		h._lines.append(line)
		h._line_rects.append(rr)
	h.sites = given
	h.vp = VillagesPlan.new()
	h.vp.avoid = h._refuses
	var list: Array = []
	for s: Site in given:
		if s.top < 0:
			list.append([s.centre, s.radius, s.axis, s.seed_v])
		h.discs.append([s.centre, s.radius * 1.25])
		var b: = Rect2(s.centre, Vector2.ZERO).grow(s.radius * 1.25 + GAP_FAR)
		h._near = b if h._near.size == Vector2.ZERO else h._near.merge(b)
	h.vp.lay_given(list, half)

	for s: Site in given:
		if s.top >= 0:
			h._merge_top(_lay_top(s, ts), s.centre)
	h._lay_tracks()
	if not UserArgs.args.has("--nobridges"):
		h._find_bridges()
	return h



func _merge_top(tv: VillagesPlan, c: Vector2) -> void :
	var base: = vp.sites.size()
	for st in tv.sites:
		st.index += base
		st.centre += c
		st.square = Rect2(st.square.position + c, st.square.size)
		for i in st.gates.size():
			st.gates[i] += c
		vp.sites.append(st)
	for cp in tv.compounds:
		cp.site += base
		cp.rect = Rect2(cp.rect.position + c, cp.rect.size)
		if cp.house.size.x > 0.0:
			cp.house = Rect2(cp.house.position + c, cp.house.size)
		vp.compounds.append(cp)
	for gd in tv.gardens:
		gd.site += base
		gd.rect = Rect2(gd.rect.position + c, gd.rect.size)
		vp.gardens.append(gd)
	for w in tv.wells:
		vp.wells.append(w + c)
	for sl: Array in tv.stalls:
		vp.stalls.append([(sl[0] as Vector2) + c, sl[1]])
	for oc: Array in tv.outcrops:
		vp.outcrops.append([(oc[0] as Vector2) + c, oc[1], oc[2]])
	for rd in tv.roads:
		rd.a += c
		rd.b += c
		vp.roads.append(rd)
	for j in tv.junctions:
		vp.junctions.append(j + c)



func on_top(ci: int) -> bool:
	return ground_y(vp.compounds[ci].rect.get_center()) > 0.0 if vp != null and ci < vp.compounds.size() else false




func _find_bridges() -> void :
	var rng: = RandomNumberGenerator.new()
	for s in vp.sites:
		rng.seed = s.seed_v ^ 12066158

		if ground_y(s.centre) > 0.0:
			continue
		var mine: Array[int] = []
		for i in vp.compounds.size():
			var c: VillagesPlan.Compound = vp.compounds[i]
			if c.site == s.index and (c.kind == VillagesPlan.Kind.HOUSE or c.kind == VillagesPlan.Kind.SHOP)\
			and c.house.size.x > 0.0:
				mine.append(i)
		var cands: Array = []
		for x in mine.size():
			for y in range(x + 1, mine.size()):
				var d: = _bridge_between(mine[x], mine[y])
				if not d.is_empty():
					cands.append(d)
		for i in range(cands.size() - 1, 0, -1):
			var j: = rng.randi_range(0, i)
			var tmp = cands[i]
			cands[i] = cands[j]
			cands[j] = tmp
		var used: = {}
		var n: = 0
		for d: Dictionary in cands:
			if n >= BRIDGES_MOST:
				break
			if used.has(d.a) or used.has(d.b) or rng.randf() > BRIDGE_ODDS:
				continue
			d["arch"] = rng.randf() < BRIDGE_ARCH
			d["seed"] = rng.randi() & 2147483647
			bridges.append(d)
			used[d.a] = true
			used[d.b] = true
			n += 1



func _bridge_between(ia: int, ib: int) -> Dictionary:
	var A: Rect2 = vp.compounds[ia].house
	var B: Rect2 = vp.compounds[ib].house
	for axis in 2:
		var o: = 1 - axis
		var a_lo: = A.position[axis]
		var a_hi: = A.end[axis]
		var b_lo: = B.position[axis]
		var b_hi: = B.end[axis]
		var lo: = 0.0
		var hi: = 0.0
		var first: = ia
		var second: = ib
		if b_lo - a_hi >= BRIDGE_GAP.x and b_lo - a_hi <= BRIDGE_GAP.y:
			lo = a_hi
			hi = b_lo
		elif a_lo - b_hi >= BRIDGE_GAP.x and a_lo - b_hi <= BRIDGE_GAP.y:
			lo = b_hi
			hi = a_lo
			first = ib
			second = ia
		else:
			continue
		var s0: = maxf(A.position[o], B.position[o]) + BRIDGE_CORNER
		var s1: = minf(A.end[o], B.end[o]) - BRIDGE_CORNER
		if s1 - s0 < BRIDGE_W:
			continue
		var at: = (s0 + s1) * 0.5
		var deck: = Rect2(Vector2(lo, at - BRIDGE_W * 0.5), Vector2(hi - lo, BRIDGE_W)) if axis == 0\
		else Rect2(Vector2(at - BRIDGE_W * 0.5, lo), Vector2(BRIDGE_W, hi - lo))
		var clear: = true
		for k in vp.compounds.size():
			if k == ia or k == ib:
				continue
			var c: VillagesPlan.Compound = vp.compounds[k]
			if c.house.size.x > 0.0 and c.house.grow(0.4).intersects(deck):
				clear = false
				break
		if not clear:
			continue
		return {"a": first, "b": second, "along_x": axis == 0, "lo": lo, "hi": hi, "at": at, "deck": deck}
	return {}



func gaps_for(i: int) -> Array:
	var out: Array = []
	for d: Dictionary in bridges:
		if int(d.a) == i:
			out.append(gap_rect(d, true))
		elif int(d.b) == i:
			out.append(gap_rect(d, false))
	return out




static func gap_rect(d: Dictionary, first: bool) -> Rect2:
	var wall: float = float(d.lo) if first else float(d.hi)
	var w: = BRIDGE_W * 0.5 + 0.3
	var at: float = float(d.at)
	return Rect2(Vector2(wall - 1.0, at - w), Vector2(2.0, w * 2.0)) if bool(d.along_x)\
	else Rect2(Vector2(at - w, wall - 1.0), Vector2(w * 2.0, 2.0))




func _refuses(rect: Rect2) -> bool:

	var mid0: = rect.get_center()
	for st: Site in sites:
		if st.top >= 0 and mid0.distance_to(st.centre) <= st.radius * 1.4:
			return _refuses_top(rect, st)
	var r: = rect.grow(1.0)
	for fy: float in [0.0, 0.5, 1.0]:
		for fx: float in [0.0, 0.5, 1.0]:
			if not _ts.clear_at(r.position + r.size * Vector2(fx, fy)):
				return true


	if _rect_rock(rect):
		return true
	var mid: = r.get_center()
	var reach: = r.size.length() * 0.5
	for rp: TerraceSet.Ramp in _ts.ramps:
		if rp.foot().distance_to(mid) < reach + FOOT_KEEP * 0.6:
			return true
	for tr: HillSites.Track in _ts.tracks:
		for q in tr.pts:
			if r.grow(TRACK_KEEP * 0.5).has_point(q):
				return true
	var g: = r.grow(ROAD_HW + VERGE)
	for i in _lines.size():
		if not _line_rects[i].intersects(g):
			continue
		var line: PackedVector2Array = _lines[i]
		for j in range(1, line.size()):
			if VillagesPlan._seg_hits_rect(line[j - 1], line[j], g):
				return true
	if _river.size() >= 2:
		var gr: = r.grow(_river_hw + 10.0)
		for j in range(1, _river.size()):
			if VillagesPlan._seg_hits_rect(_river[j - 1], _river[j], gr):
				return true
	return false





func _refuses_top(rect: Rect2, st: Site) -> bool:
	var lvl: int = _ts.terraces[st.top].level if st.top < _ts.terraces.size() else 1
	var r: = rect.grow(TOP_KEEP)
	var nx: = maxi(2, int(ceil(r.size.x / 3.0)))
	var ny: = maxi(2, int(ceil(r.size.y / 3.0)))
	for j in ny + 1:
		for i in nx + 1:
			var q: = r.position + r.size * Vector2(float(i) / float(nx), float(j) / float(ny))
			if _ts.level_at(q) != lvl or absf(_ts.y_at(q) - st.top_y) > 0.25:
				top_refused["ground"] += 1
				return true
	var mid: = rect.get_center()
	var reach: = rect.size.length() * 0.5
	for rp: TerraceSet.Ramp in _ts.ramps:
		if rp.head.distance_to(mid) < reach + rp.hw + HEAD_KEEP:
			top_refused["head"] += 1
			return true

	for tr: HillSites.Track in _ts.tracks:
		for q in tr.pts:
			if rect.grow(1.2).has_point(q):
				top_refused["track"] += 1
				return true
	top_refused["taken"] += 1
	return false



func ground_y(p: Vector2) -> float:
	for st: Site in sites:
		if st.top >= 0 and p.distance_to(st.centre) <= st.radius * 1.4:
			return st.top_y
	return 0.0




func _rect_rock(r: Rect2) -> bool:
	var pad: = Terraces.FOOT + 0.5
	if not _ts.rock_near(r.get_center(), pad + r.size.length() * 0.5):
		return false
	var nx: = maxi(1, int(ceil(r.size.x / 3.0)))
	var ny: = maxi(1, int(ceil(r.size.y / 3.0)))
	var sx: = r.size.x / float(nx)
	var sy: = r.size.y / float(ny)
	var reach: = pad + Vector2(sx, sy).length() * 0.5
	for j in ny:
		for i in nx:
			if _ts.rock_near(r.position + Vector2((float(i) + 0.5) * sx, (float(j) + 0.5) * sy), reach):
				return true
	return false




func _lay_tracks() -> void :
	for s: Site in sites:
		if s.join == Vector2.INF:
			continue
		var best: = Vector2.INF
		var best_dir: = Vector2.ZERO
		var best_d: = INF
		for r in vp.roads:
			if r.kind != TownPlan.Road.Kind.STREET or s.centre.distance_to(r.a) > s.radius * 1.4:
				continue
			for e: Array in [[r.a, r.a - r.b], [r.b, r.b - r.a]]:
				var p: Vector2 = e[0]
				var d: = p.distance_to(s.join)
				if d < best_d:
					best_d = d
					best = p
					best_dir = (e[1] as Vector2).normalized()
		if best == Vector2.INF or best_d < 8.0:
			continue
		var n0: = vp.roads.size()
		vp.call("_lay_track", best, best_dir, s.join, Vector2.ZERO, TRACK_W, -1)
		var pts: = PackedVector2Array()
		for i in range(n0, vp.roads.size()):
			pts.append(vp.roads[i].a)
		if vp.roads.size() > n0:
			pts.append(vp.roads[vp.roads.size() - 1].b)
		tracks.append(pts)



func roads() -> Array:
	return vp.roads if vp != null else []





func gap(p: Vector2) -> float:
	if not _near.has_point(p):
		return GAP_FAR
	var g: = INF
	for d: Array in discs:
		g = minf(g, p.distance_to(d[0]) - float(d[1]))
	return g




static func house_look(seed_v: int, plot: Rect2, gaps: Array = []) -> Dictionary:
	var walls: Array = BuildingGen.VILLAGES_WALL_FINISHES
	return {"walls": walls[absi(seed_v * 31 + 7) % walls.size()], "terrace": true, "plot": plot, 
		"village_roof": true, "bridge_gaps": gaps}


func summary() -> String:
	if vp == null:
		return "no villages"
	var cl: = 0
	var tops: = 0
	var per: Array = []
	for i in sites.size():
		var s: Site = sites[i]
		if s.at_cliff:
			cl += 1
		if s.top >= 0:
			tops += 1
			var n: = 0
			for c in vp.compounds:
				if c.site == i and (c.kind == VillagesPlan.Kind.HOUSE or c.kind == VillagesPlan.Kind.SHOP) and c.house.size.x > 0.0:
					n += 1
			per.append(n)
	return "%d villages (%d at the cliffs, %d on tops with %s houses; their plots %s), %d yards, %d gardens, %d tracks out, %d bridges planned" % [
		sites.size(), cl, tops, str(per), str(top_refused), vp.compounds.size(), vp.gardens.size(), tracks.size(), 
		bridges.size()]
