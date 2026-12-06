class_name VillagesPlan
extends RefCounted
























































enum Kind{HOUSE, SHOP, RUIN, PEN, STORE}
const KIND_NAME: = ["house", "shop", "ruin", "pen", "store"]


class Site:
	var index: = 0
	var centre: = Vector2.ZERO
	var radius: = 40.0

	var hamlet: = false

	var axis: = 0

	var square: = Rect2()


	var gates: Array[Vector2] = []
	var gate_dirs: Array[Vector2] = []


	var street_side: = 1.0

	var seed_v: = 0

	func square_centre() -> Vector2:
		return square.get_center()



class Compound:
	var rect: = Rect2()


	var front: = Vector2.ZERO
	var kind: = Kind.HOUSE
	var site: = 0

	var reach: = 0.0


	var house: = Rect2()

	var storeys: = 0


	var house_front: = false
	var seed_v: = 0



class Garden:
	var rect: = Rect2()
	var site: = 0

	var gate: = Vector2.ZERO
	var seed_v: = 0




const PER_KM2: = 15.5
const MIN_VILLAGES: = 4
const MAX_VILLAGES: = 16




const HAMLET_R: = Vector2(36.0, 44.0)
const VILLAGE_R: = Vector2(46.0, 60.0)
const BIG_R: = Vector2(60.0, 70.0)
const HAMLET_SHARE: = 0.3
const BIG_SHARE: = 0.25


const APART: = 40.0
const SPAWN_KEEP: = 78.0

const EDGE_KEEP: = 26.0

const CANDIDATES: = 28


const LANE_W: = 5.2
const TRACK_W: = 6.2
const SPUR_W: = 5.0



const SQUARE: = Vector2(30.0, 30.0)


const FRONTAGE: = Vector2(14.5, 24.0)
const DEPTH: = Vector2(14.0, 21.0)
const SETBACK: = Vector2(0.8, 3.4)




const ALLEY: = Vector2(2.3, 4.4)

const OPEN_LOT: = 0.07



const HOUSE_MIN: = Vector2(10.0, 9.0)
const HOUSE_MAX: = Vector2(18.0, 14.5)

const HOUSE_DEPTH: = Vector2(0.5, 0.64)

const GARDEN_SIZE: = Vector2(16.0, 32.0)
const GARDEN_DEPTH: = Vector2(14.0, 26.0)

const GATE_RUN: = 14.0

var half: = 300.0
var teams: = 2
var sites: Array[Site] = []
var compounds: Array[Compound] = []
var gardens: Array[Garden] = []

var wells: PackedVector2Array = PackedVector2Array()

var outcrops: Array = []

var stalls: Array = []
var spawns: Array[Vector3] = []


var roads: Array = []
var junctions: Array[Vector2] = []

var links: = 0

var _rng: = RandomNumberGenerator.new()



var avoid: = Callable()


var _taken: Array[Rect2] = []



static func village_count(map_half: float) -> int:
	var km2: = (map_half * 2.0) * (map_half * 2.0) / 1000000.0
	return clampi(roundi(km2 * PER_KM2), MIN_VILLAGES, MAX_VILLAGES)


func generate(map_seed: int, map_half: float, team_count: = 2) -> void :
	half = map_half
	teams = clampi(team_count, 1, 4)
	_rng.seed = map_seed ^ 1896982245
	sites.clear()
	compounds.clear()
	gardens.clear()
	wells = PackedVector2Array()
	outcrops.clear()
	stalls.clear()
	spawns.clear()
	roads.clear()
	junctions.clear()
	links = 0
	_taken.clear()

	_place_spawns()
	_place_sites()
	for s in sites:
		_lay_streets(s)
	_lay_tracks()
	for s in sites:
		_lay_square(s)
	for s in sites:
		_lay_compounds(s)
	for s in sites:
		_lay_gardens(s)
	_lay_outcrops()






func lay_given(given: Array, map_half: float) -> void :
	half = map_half
	_rng.seed = 1896982245 ^ given.size()
	sites.clear()
	compounds.clear()
	gardens.clear()
	wells = PackedVector2Array()
	outcrops.clear()
	stalls.clear()
	spawns.clear()
	roads.clear()
	junctions.clear()
	links = 0
	_taken.clear()
	for g: Array in given:
		var s: = Site.new()
		s.index = sites.size()
		s.centre = g[0]
		s.radius = float(g[1])
		s.hamlet = s.radius < VILLAGE_R.x - 0.01
		s.axis = int(g[2])
		s.seed_v = int(g[3])
		sites.append(s)
		_rng.seed = _rng.seed ^ s.seed_v
	for s in sites:
		var r0: = roads.size()
		_lay_streets(s)
		if avoid.is_valid():
			for i in range(roads.size() - 1, r0 - 1, -1):
				var rd: TownPlan.Road = roads[i]
				if bool(avoid.call(Rect2(rd.a, Vector2.ZERO).expand(rd.b).grow(LANE_W * 0.5 + 0.6))):
					roads.remove_at(i)
	for s in sites:
		_lay_square(s)
	for s in sites:
		_lay_compounds(s)
	for s in sites:
		_lay_gardens(s)






func _place_spawns() -> void :
	var phase: = _rng.randf() * TAU
	var r: = half - 3.4
	var n: = maxi(teams, 1)
	for t in n:
		var a: = phase + TAU * float(t) / float(n)
		spawns.append(Vector3(cos(a) * r, 0.0, sin(a) * r))


func spawn_for(team: int) -> Vector3:
	if team < 0 or team >= spawns.size():
		return Vector3.INF
	return spawns[team]




func _place_sites() -> void :
	var want: = village_count(half)


	var rings: = want / maxi(teams, 1)
	var middle: = want - rings * maxi(teams, 1) > 0 or rings == 0
	if middle:
		var r: = _deal_radius()


		var c: = Vector2.ZERO
		if teams == 2:
			var s: = Vector2(spawns[0].x, spawns[0].z).normalized()
			var across: = Vector2( - s.y, s.x)
			c = across * _rng.randf_range(-0.12, 0.12) * half
		_add_site(c, r)
	for ring in rings:
		var r: = _deal_radius()


		if ring == 0:
			r = maxf(r, _rng.randf_range(VILLAGE_R.x, VILLAGE_R.y))
		for attempt in 3:
			var best: = Vector2.INF
			var best_score: = - INF
			for k in CANDIDATES:
				var reach: = half - r - EDGE_KEEP
				var c: = Vector2(_rng.randf_range( - reach, reach), _rng.randf_range( - reach, reach))
				var sc: = _site_score(c, r)
				if sc > best_score:
					best_score = sc
					best = c
			if best != Vector2.INF and best_score >= 0.0:
				for t in maxi(teams, 1):
					_add_site(best.rotated(TAU * float(t) / float(maxi(teams, 1))), r)
				break

			r = maxf(HAMLET_R.x, r * 0.82)



func _deal_radius() -> float:
	var u: = _rng.randf()
	if u < HAMLET_SHARE:
		return _rng.randf_range(HAMLET_R.x, HAMLET_R.y)
	if half > 350.0 and u > 1.0 - BIG_SHARE:
		return _rng.randf_range(BIG_R.x, BIG_R.y)
	return _rng.randf_range(VILLAGE_R.x, VILLAGE_R.y)





func _site_score(c: Vector2, r: float) -> float:
	var n: = maxi(teams, 1)
	var worst: = INF
	for t in n:
		var p: = c.rotated(TAU * float(t) / float(n))
		if absf(p.x) + r + EDGE_KEEP > half or absf(p.y) + r + EDGE_KEEP > half:
			return -1.0
		for s in spawns:
			var d: = p.distance_to(Vector2(s.x, s.z)) - r - SPAWN_KEEP
			if d < 0.0:
				return -1.0
			worst = minf(worst, d * 1.2)
		for o in sites:
			var d: = p.distance_to(o.centre) - r - o.radius - APART
			if d < 0.0:
				return -1.0
			worst = minf(worst, d)

		for u in range(t + 1, n):
			var q: = c.rotated(TAU * float(u) / float(n))
			var d: = p.distance_to(q) - r * 2.0 - APART
			if d < 0.0:
				return -1.0
			worst = minf(worst, d)
	return worst


func _add_site(c: Vector2, r: float) -> void :
	var s: = Site.new()
	s.index = sites.size()
	s.centre = c
	s.radius = r
	s.hamlet = r < VILLAGE_R.x - 0.01
	s.axis = _rng.randi() % 2
	s.seed_v = _rng.randi()
	sites.append(s)







func _lay_streets(s: Site) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = s.seed_v ^ 360167
	var u: = Vector2.RIGHT if s.axis == 0 else Vector2.DOWN
	var v: = Vector2( - u.y, u.x)


	var side: = 1.0 if rng.randf() < 0.5 else -1.0
	s.street_side = side
	var sq_c: = s.centre
	var sq_half_u: = SQUARE.x * 0.5
	var sq_half_v: = SQUARE.y * 0.5
	s.square = _rect_uv(sq_c, u, v, - sq_half_u, sq_half_u, - sq_half_v, sq_half_v)
	var street_v: = side * (sq_half_v + LANE_W * 0.5 + 1.2)
	var reach: = s.radius * rng.randf_range(0.95, 1.12)
	var a: = sq_c + u * ( - reach) + v * street_v
	var b: = sq_c + u * reach + v * street_v
	_street(a, b)
	s.gates.append(a)
	s.gate_dirs.append( - u)
	s.gates.append(b)
	s.gate_dirs.append(u)
	if s.hamlet:
		return


	var end: = 1.0 if rng.randf() < 0.5 else -1.0
	var cross_u: = end * (sq_half_u + LANE_W * 0.5 + 1.2)
	var out_far: = s.radius * rng.randf_range(0.8, 1.05)
	var out_near: = s.radius * rng.randf_range(0.45, 0.85)

	var c0: = sq_c + u * cross_u + v * (street_v - side * out_far)
	var c1: = sq_c + u * cross_u + v * (street_v + side * out_near)
	_street(c0, c1)
	s.gates.append(c0)
	s.gate_dirs.append( - v * side)
	s.gates.append(c1)
	s.gate_dirs.append(v * side)
	junctions.append(sq_c + u * cross_u + v * street_v)


func _street(a: Vector2, b: Vector2) -> void :



	var d: = b - a
	var n: = maxi(1, int(ceil(d.length() / 20.0)))
	var prev: = a
	for k in range(1, n + 1):
		var p: = a + d * (float(k) / float(n))
		roads.append(TownPlan.Road.new(prev, p, LANE_W, false, -1, TownPlan.Road.Kind.STREET))
		prev = p



static func _rect_uv(c: Vector2, u: Vector2, v: Vector2, u0: float, u1: float, 
		v0: float, v1: float) -> Rect2:
	var p0: = c + u * u0 + v * v0
	var p1: = c + u * u1 + v * v1
	var lo: = Vector2(minf(p0.x, p1.x), minf(p0.y, p1.y))
	var hi: = Vector2(maxf(p0.x, p1.x), maxf(p0.y, p1.y))
	return Rect2(lo, hi - lo)







func _lay_tracks() -> void :
	var nodes: Array[Vector2] = []
	for s in sites:
		nodes.append(s.centre)
	var spawn_base: = nodes.size()
	for sp in spawns:
		nodes.append(Vector2(sp.x, sp.z))
	var n: = nodes.size()
	if n < 2:
		return


	var edges: Array = []
	for i in n:
		for j in range(i + 1, n):
			if i >= spawn_base and j >= spawn_base:
				continue
			if _crosses_a_village(nodes[i], nodes[j], i, j):
				continue
			edges.append([nodes[i].distance_to(nodes[j]), i, j])
	edges.sort_custom( func(x, y) -> bool: return float(x[0]) < float(y[0]))
	var parent: = PackedInt32Array()
	for i in n:
		parent.append(i)
	var chosen: Array = []
	var extra: Array = []
	for e in edges:
		var ra: = _root(parent, int(e[1]))
		var rb: = _root(parent, int(e[2]))
		if ra != rb:
			parent[ra] = rb
			chosen.append(e)
		else:
			extra.append(e)



	var loops: = maxi(1, sites.size() / 3)
	for e in extra:
		if loops <= 0:
			break
		if int(e[1]) >= spawn_base or int(e[2]) >= spawn_base:
			continue
		if float(e[0]) > half * 0.9:
			continue
		chosen.append(e)
		loops -= 1
	for e in chosen:
		_track_between(int(e[1]), int(e[2]), spawn_base, nodes)
	_braid()


	var spurs: = 2 + (1 if half > 380.0 else 0)
	var dirs: = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]
	var start: = _rng.randi() % 4
	for k in 4:
		if spurs <= 0:
			break
		var d: Vector2 = dirs[(start + k) % 4]
		var best: Site = null
		var best_v: = - INF
		for s in sites:
			var val: = s.centre.dot(d)
			if val > best_v:
				best_v = val
				best = s
		if best == null or half - best_v < best.radius + 60.0:
			continue
		var gi: = _best_gate(best, best.centre + d * half)
		var g: Vector2 = best.gates[gi]
		var out: Vector2 = g + d * (half - g.dot(d) + 4.0)


		out.x = clampf(out.x, - half - 4.0, half + 4.0)
		out.y = clampf(out.y, - half - 4.0, half + 4.0)
		_lay_track(g, best.gate_dirs[gi], out, Vector2.ZERO, SPUR_W, links)
		links += 1
		spurs -= 1


static func _root(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		i = parent[i]
	return i


func _crosses_a_village(a: Vector2, b: Vector2, i: int, j: int) -> bool:
	for s in sites:
		if s.index == i or s.index == j:
			continue
		if TownPlan._seg_distance(s.centre, a, b) < s.radius + 14.0:
			return true
	return false


func _track_between(i: int, j: int, spawn_base: int, nodes: Array[Vector2]) -> void :
	var a: = nodes[i]
	var b: = nodes[j]
	var a_dir: = Vector2.ZERO
	var b_dir: = Vector2.ZERO
	if i < spawn_base:
		var gi: = _best_gate(sites[i], b)
		a_dir = sites[i].gate_dirs[gi]
		a = sites[i].gates[gi]
	if j < spawn_base:
		var gj: = _best_gate(sites[j], a)
		b_dir = sites[j].gate_dirs[gj]
		b = sites[j].gates[gj]
	_lay_track(a, a_dir, b, b_dir, TRACK_W, links)
	links += 1




func _best_gate(s: Site, to: Vector2) -> int:
	var best: = 0
	var best_v: = - INF
	for k in s.gates.size():
		var g: Vector2 = s.gates[k]
		var d: Vector2 = s.gate_dirs[k]
		var want: = (to - g)
		var len: = want.length()
		if len < 0.01:
			return k
		var val: float = d.dot(want / len) * 1.5 - len / maxf(half, 1.0)
		if val > best_v:
			best_v = val
			best = k
	return best








const BRAID_W: = Vector2(2.4, 3.4)
const BRAID_OFF: = Vector2(2.6, 5.2)


func _braid() -> void :
	var tracks: = {}
	for r in roads:
		if r.kind != TownPlan.Road.Kind.HIGHWAY:
			continue
		var list: Array = tracks.get(r.link, [])
		list.append(r)
		tracks[r.link] = list
	for id in tracks:
		var segs: Array = tracks[id]
		if _rng.randf() < 0.25:
			continue
		var side: = 1.0 if _rng.randf() < 0.5 else -1.0
		var w: = _rng.randf_range(BRAID_W.x, BRAID_W.y)
		var off: = _rng.randf_range(BRAID_OFF.x, BRAID_OFF.y)
		var ph: = _rng.randf() * TAU
		var run: = 0.0
		var prev: = Vector2.INF
		for r in segs:
			var d: Vector2 = r.b - r.a
			var len: = d.length()
			if len < 0.5:
				continue
			var n: = Vector2( - d.y, d.x) / len
			var steps: = maxi(1, int(len / 8.0))
			for k in steps + 1:
				var t: = float(k) / float(steps)
				var p: Vector2 = r.a + d * t
				run += len / float(steps) if k > 0 else 0.0

				var sway: = off * (0.55 + 0.45 * sin(run / 37.0 + ph))
				var q: = p + n * side * sway
				if not _braid_ok(q, w):
					prev = Vector2.INF
					continue
				if prev != Vector2.INF and prev.distance_to(q) > 0.5:
					roads.append(TownPlan.Road.new(prev, q, w, false, -1, 
						TownPlan.Road.Kind.ALLEY))
				prev = q


func _braid_ok(q: Vector2, w: float) -> bool:
	if absf(q.x) > half - 4.0 or absf(q.y) > half - 4.0:
		return false
	for s in sites:
		if q.distance_to(s.centre) < s.radius * 1.25 + 8.0:
			return false
	for sp in spawns:
		if q.distance_to(Vector2(sp.x, sp.z)) < 20.0:
			return false
	return true




func _lay_track(a: Vector2, a_dir: Vector2, b: Vector2, b_dir: Vector2, w: float, 
		id: int) -> void :
	var pts: = PackedVector2Array([a])
	var a2: = a + a_dir * GATE_RUN if a_dir != Vector2.ZERO else a
	var b2: = b + b_dir * GATE_RUN if b_dir != Vector2.ZERO else b
	if a2 != a:
		pts.append(a2)
	var d: = b2 - a2
	var len: = d.length()
	if len > 4.0:
		var nrm: = Vector2( - d.y, d.x) / len
		var steps: = maxi(3, int(len / 22.0))
		var sway: = _rng.randf_range(-1.0, 1.0) * minf(len * 0.12, 22.0)
		var sway2: = _rng.randf_range(-1.0, 1.0) * minf(len * 0.06, 10.0)
		for k in range(1, steps):
			var t: = float(k) / float(steps)
			var bow: = sin(t * PI) * sway + sin(t * TAU) * sway2
			pts.append(a2 + d * t + nrm * bow)
	pts.append(b2)
	if b2 != b:
		pts.append(b)
	for k in range(1, pts.size()):
		if pts[k - 1].distance_to(pts[k]) < 0.5:
			continue
		roads.append(TownPlan.Road.new(pts[k - 1], pts[k], w, true, id, 
			TownPlan.Road.Kind.HIGHWAY))
	if a_dir != Vector2.ZERO:
		junctions.append(a)
	if b_dir != Vector2.ZERO:
		junctions.append(b)






func _lay_square(s: Site) -> void :
	_taken.append(s.square)
	var rng: = RandomNumberGenerator.new()
	rng.seed = s.seed_v ^ 23050
	var best: = Vector2.ZERO
	var best_d: = - INF
	for cx: float in [0.22, 0.78]:
		for cz: float in [0.22, 0.78]:
			var p: = s.square.position + s.square.size * Vector2(cx, cz)
			var d: = _distance_to_roads(p)
			if d > best_d:
				best_d = d
				best = p
	wells.append(best)



	var u: = Vector2.RIGHT if s.axis == 0 else Vector2.DOWN
	var v: = Vector2( - u.y, u.x)
	var n: = 0 if s.hamlet and rng.randf() < 0.5 else rng.randi_range(2, 4)
	var edge_v: = s.street_side * (SQUARE.y * 0.5 - 1.7)
	var span: = SQUARE.x * 0.84
	for k in n:
		var along: = - span * 0.5 + span * (float(k) + 0.5) / float(n)\
		+ rng.randf_range(-0.8, 0.8)
		stalls.append([s.square.get_center() + u * along + v * edge_v, u])


func _distance_to_roads(p: Vector2) -> float:
	var best: = INF
	for r in roads:
		best = minf(best, TownPlan._seg_distance(p, r.a, r.b))
	return best






func _lay_compounds(s: Site) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = s.seed_v ^ 49319
	var mine: Array = []
	for r in roads:
		if r.kind != TownPlan.Road.Kind.STREET:
			continue
		if TownPlan._seg_distance(s.centre, r.a, r.b) > s.radius * 1.3:
			continue
		mine.append(r)

	var runs: = _street_runs(mine)
	for run: Array in runs:
		var a: Vector2 = run[0]
		var b: Vector2 = run[1]
		var d: = b - a
		var len: = d.length()
		if len < 10.0:
			continue
		var u: = d / len
		var v: = Vector2( - u.y, u.x)
		for side: float in [-1.0, 1.0]:
			var t: = rng.randf_range(0.0, 5.0)
			while t < len - FRONTAGE.x * 0.6:
				if rng.randf() < OPEN_LOT:
					t += rng.randf_range(6.0, 14.0)
					continue
				var w: = rng.randf_range(FRONTAGE.x, FRONTAGE.y)
				var dp: = rng.randf_range(DEPTH.x, DEPTH.y)
				var off: = LANE_W * 0.5 + rng.randf_range(SETBACK.x, SETBACK.y)
				var t1: = minf(t + w, len)
				if t1 - t < FRONTAGE.x * 0.8:
					break
				var rect: = _rect_uv(a, u, v, t, t1, side * off, side * (off + dp))
				if _plot_ok(rect, s):
					_add_compound(rect, - v * side, s, rng)
					t = t1 + rng.randf_range(ALLEY.x, ALLEY.y)
				else:
					t += 3.0

	for k in 4:
		var n: = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][k] as Vector2
		var along: = Vector2(absf(n.y), absf(n.x))
		var edge_c: = s.square.get_center() + n * (SQUARE.x * 0.5)
		var t: = - SQUARE.x * 0.5 - rng.randf_range(0.0, 6.0)
		while t < SQUARE.x * 0.5:
			var w: = rng.randf_range(FRONTAGE.x, FRONTAGE.y)
			var dp: = rng.randf_range(DEPTH.x, DEPTH.y)
			var off: = rng.randf_range(1.2, 3.0)
			var rect: = _rect_uv(edge_c, along, n, t, t + w, off, off + dp)
			if _plot_ok(rect, s):
				_add_compound(rect, - n, s, rng)
				t += w + rng.randf_range(ALLEY.x, ALLEY.y)
			else:
				t += 3.0




	var tries: = int(s.radius * 3.6)
	for k in tries:
		var kin: Array = []
		for c in compounds:
			if c.site == s.index:
				kin.append(c)
		if kin.is_empty():
			break
		var anchor: Compound = kin[rng.randi() % kin.size()]
		var sides: = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
		var dir: Vector2 = sides[rng.randi() % 4]
		if dir == anchor.front:
			continue
		var w: = rng.randf_range(FRONTAGE.x * 0.9, FRONTAGE.y * 0.9)
		var dp: = rng.randf_range(DEPTH.x, DEPTH.y)
		var gap: = rng.randf_range(ALLEY.x, ALLEY.y)
		var ar: = anchor.rect
		var rect: = Rect2()
		var slide: = rng.randf_range(-0.35, 0.35)
		if dir.x != 0.0:
			var x0: float = ar.end.x + gap if dir.x > 0.0 else ar.position.x - gap - dp
			var zc: float = ar.get_center().y + slide * ar.size.y
			rect = Rect2(x0, zc - w * 0.5, dp, w)
		else:
			var z0: float = ar.end.y + gap if dir.y > 0.0 else ar.position.y - gap - dp
			var xc: float = ar.get_center().x + slide * ar.size.x
			rect = Rect2(xc - w * 0.5, z0, w, dp)
		if not _plot_ok(rect, s):
			continue


		var front: = - dir
		var best_d: = INF
		for f: Vector2 in sides:
			var edge: = rect.get_center() + f * (absf(f.x) * rect.size.x + absf(f.y) * rect.size.y) * 0.5
			var d: = _distance_to_roads(edge + f * 3.0)
			if d < best_d - 4.0 and d < 7.0:
				best_d = d
				front = f
		_add_compound(rect, front, s, rng)




static func _street_runs(pieces: Array) -> Array:
	var out: Array = []
	var used: = {}
	for i in pieces.size():
		if used.has(i):
			continue
		var a: Vector2 = pieces[i].a
		var b: Vector2 = pieces[i].b
		used[i] = true
		var grew: = true
		while grew:
			grew = false
			for j in pieces.size():
				if used.has(j):
					continue
				var p = pieces[j]
				if p.a.distance_to(b) < 0.05 and (p.b - p.a).normalized().dot((b - a).normalized()) > 0.99:
					b = p.b
					used[j] = true
					grew = true
				elif p.b.distance_to(a) < 0.05 and (p.b - p.a).normalized().dot((b - a).normalized()) > 0.99:
					a = p.a
					used[j] = true
					grew = true
		out.append([a, b])
	return out


func _plot_ok(rect: Rect2, s: Site) -> bool:
	if rect.size.x < 9.0 or rect.size.y < 9.0:
		return false
	if rect.position.x < - half + 8.0 or rect.end.x > half - 8.0\
	or rect.position.y < - half + 8.0 or rect.end.y > half - 8.0:
		return false
	var mid: = rect.get_center()
	if mid.distance_to(s.centre) > s.radius * 1.18:
		return false
	for o: Rect2 in _taken:
		if rect.grow(ALLEY.x).intersects(o):
			return false
	for sp in spawns:
		if rect.grow(SPAWN_KEEP * 0.5).has_point(Vector2(sp.x, sp.z)):
			return false

	for r in roads:
		var lim: float = r.width * 0.5 + 0.6
		if _seg_hits_rect(r.a, r.b, rect.grow(lim)):
			return false
	if avoid.is_valid() and bool(avoid.call(rect)):
		return false
	return true


static func _seg_hits_rect(a: Vector2, b: Vector2, r: Rect2) -> bool:
	if r.has_point(a) or r.has_point(b):
		return true
	var d: = b - a
	var len: = d.length()
	var steps: = maxi(1, int(ceil(len / 1.0)))
	for k in range(1, steps):
		if r.has_point(a + d * (float(k) / float(steps))):
			return true
	return false


func _add_compound(rect: Rect2, front: Vector2, s: Site, rng: RandomNumberGenerator) -> void :
	var c: = Compound.new()
	c.rect = rect
	c.front = front
	c.site = s.index
	c.seed_v = rng.randi()
	c.reach = clampf(rect.get_center().distance_to(s.centre) / maxf(s.radius, 1.0), 0.0, 1.4)
	_taken.append(rect)


	var u: = rng.randf()
	var ruin: = clampf(0.05 + c.reach * 0.12, 0.05, 0.2)
	var pen: = 0.06
	var store: = 0.06
	if u < ruin:
		c.kind = Kind.RUIN
	elif u < ruin + pen:
		c.kind = Kind.PEN
	elif u < ruin + pen + store:
		c.kind = Kind.STORE
	else:
		c.kind = Kind.HOUSE
		if s.square.grow(8.0).intersects(rect) and rng.randf() < 0.55:
			c.kind = Kind.SHOP
	if c.kind == Kind.HOUSE or c.kind == Kind.SHOP:
		c.house = _house_in(c, rng)
		if c.house.size == Vector2.ZERO:
			c.kind = Kind.PEN if rng.randf() < 0.5 else Kind.RUIN
		else:




			var big: = maxf(c.house.size.x, c.house.size.y)
			var thin: = minf(c.house.size.x, c.house.size.y)
			c.storeys = 2 if big >= 9.5 and thin >= 8.0 and rng.randf() < 0.72 else 1
	compounds.append(c)




func _house_in(c: Compound, rng: RandomNumberGenerator) -> Rect2:
	var r: = c.rect

	var along_x: = c.front.y != 0.0
	var width: = r.size.x if along_x else r.size.y
	var depth: = r.size.y if along_x else r.size.x
	var hd: = clampf(depth * rng.randf_range(HOUSE_DEPTH.x, HOUSE_DEPTH.y), 
		HOUSE_MIN.y, HOUSE_MAX.y)

	if depth - hd < 4.0:
		hd = depth - 4.0
	var hw: = width
	if rng.randf() < 0.45:


		hw = maxf(width * rng.randf_range(0.62, 0.82), HOUSE_MIN.x + 0.5)
	hw = minf(minf(hw, HOUSE_MAX.x), width)
	if hw < HOUSE_MIN.x or hd < HOUSE_MIN.y:
		return Rect2()
	var left: = rng.randf() < 0.5
	var w0: = 0.0 if left else width - hw


	c.house_front = rng.randf() < 0.36
	var at_back: = not c.house_front
	var h: = Rect2()
	if along_x:
		var x0: = r.position.x + w0
		var back_z: = r.position.y if c.front.y > 0.0 else r.end.y - hd
		var front_z: = r.end.y - hd if c.front.y > 0.0 else r.position.y
		h = Rect2(x0, back_z if at_back else front_z, hw, hd)
	else:
		var z0: = r.position.y + w0
		var back_x: = r.position.x if c.front.x > 0.0 else r.end.x - hd
		var front_x: = r.end.x - hd if c.front.x > 0.0 else r.position.x
		h = Rect2(back_x if at_back else front_x, z0, hd, hw)
	return h





func _lay_gardens(s: Site) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = s.seed_v ^ 435422
	var want: = rng.randi_range(1, 2) if s.hamlet else rng.randi_range(2, 3)
	var tries: = 0
	while want > 0 and tries < 90:
		tries += 1
		var ang: = rng.randf() * TAU
		var dist: = s.radius * rng.randf_range(0.75, 1.55)
		var c: = s.centre + Vector2(cos(ang), sin(ang)) * dist
		var sz: = Vector2(rng.randf_range(GARDEN_SIZE.x, GARDEN_SIZE.y), 
			rng.randf_range(GARDEN_DEPTH.x, GARDEN_DEPTH.y))
		if rng.randf() < 0.5:
			sz = Vector2(sz.y, sz.x)
		var rect: = Rect2(c - sz * 0.5, sz)
		if not _garden_ok(rect):
			continue
		var g: = Garden.new()
		g.rect = rect
		g.site = s.index
		g.seed_v = rng.randi()
		var to: = s.centre - c
		g.gate = Vector2(signf(to.x), 0.0) if absf(to.x) > absf(to.y)\
		else Vector2(0.0, signf(to.y))
		gardens.append(g)
		_taken.append(rect)
		want -= 1


func _garden_ok(rect: Rect2) -> bool:
	if rect.position.x < - half + 10.0 or rect.end.x > half - 10.0\
	or rect.position.y < - half + 10.0 or rect.end.y > half - 10.0:
		return false
	for o: Rect2 in _taken:
		if rect.grow(ALLEY.x + 0.6).intersects(o):
			return false
	for sp in spawns:
		if rect.grow(SPAWN_KEEP * 0.6).has_point(Vector2(sp.x, sp.z)):
			return false
	for r in roads:
		if _seg_hits_rect(r.a, r.b, rect.grow(r.width * 0.5 + 1.5)):
			return false
	if avoid.is_valid() and bool(avoid.call(rect)):
		return false
	return true




























const ZONE_PER: = 30000.0
const ZONE_LEN: = Vector2(30.0, 60.0)
const ZONE_PILES: = Vector2i(2, 4)
const ZONE_OFF: = Vector2(16.0, 34.0)


const ZONE_CLEAR_MIDDLE: = 0.28
const BEND_PER: = 180000.0
const OUTCROP_R: = Vector2(7.0, 14.0)


func _lay_outcrops() -> void :
	var area: = half * half * 4.0
	var copies: = maxi(teams, 1)
	var tracks: Array = []
	for rd in roads:
		if rd.kind == TownPlan.Road.Kind.HIGHWAY and rd.a.distance_to(rd.b) > 6.0:
			tracks.append(rd)
	var zones: = maxi(1, int(round(area / ZONE_PER / float(copies))))
	var tries: = zones * 16
	while zones > 0 and tries > 0:
		tries -= 1
		var at: = Vector2.ZERO
		var dir: = Vector2.RIGHT
		var roll: = _rng.randf()
		if roll < 0.6 and not tracks.is_empty():

			var rd: TownPlan.Road = tracks[_rng.randi() % tracks.size()]
			var u: = (rd.b - rd.a).normalized()
			var side: = 1.0 if _rng.randf() < 0.5 else -1.0
			at = rd.a.lerp(rd.b, _rng.randf()) + Vector2( - u.y, u.x) * side\
			* _rng.randf_range(ZONE_OFF.x, ZONE_OFF.y)
			dir = u.rotated(_rng.randf_range(-0.3, 0.3))
		elif roll < 0.8 and not sites.is_empty():

			var st: Site = sites[_rng.randi() % sites.size()]
			var ang: = _rng.randf() * TAU
			at = st.centre + Vector2.from_angle(ang) * (st.radius * 1.2 + _rng.randf_range(16.0, 34.0))
			dir = Vector2.from_angle(ang + PI * 0.5)
		else:

			var edge: = _rng.randi() % 4
			var along: = _rng.randf_range( - half * 0.8, half * 0.8)
			var inset: = half - _rng.randf_range(24.0, 60.0)
			at = [Vector2(inset, along), Vector2( - inset, along), 
				Vector2(along, inset), Vector2(along, - inset)][edge]
			dir = Vector2(0.0, 1.0) if edge < 2 else Vector2(1.0, 0.0)
		if at.length() < half * ZONE_CLEAR_MIDDLE:
			continue
		var length: = _rng.randf_range(ZONE_LEN.x, ZONE_LEN.y)
		var wide: = length * _rng.randf_range(0.35, 0.55)
		var cross: = Vector2( - dir.y, dir.x)
		var laid: = 0
		for _k in _rng.randi_range(ZONE_PILES.x, ZONE_PILES.y):
			var p: = at + dir * (_rng.randf() - 0.5) * length\
			+ cross * (_rng.randf() - 0.5) * wide
			var r: = _rng.randf_range(OUTCROP_R.x, OUTCROP_R.y)
			if _lay_fair(p, r, copies):
				laid += 1
		if laid >= 2:
			zones -= 1


	var bends: = int(round(area / BEND_PER / float(copies)))
	tries = bends * 12
	while bends > 0 and tries > 0 and tracks.size() > 1:
		tries -= 1
		var i: = _rng.randi() % (tracks.size() - 1)
		var r0: TownPlan.Road = tracks[i]
		var r1: TownPlan.Road = tracks[i + 1]
		if r0.b.distance_to(r1.a) > 0.5:
			continue
		var d0: = (r0.b - r0.a).normalized()
		var d1: = (r1.b - r1.a).normalized()
		if absf(d0.cross(d1)) < 0.06:
			continue

		var out: = (d0 - d1).normalized()
		var r: = _rng.randf_range(OUTCROP_R.x, OUTCROP_R.y * 0.8)
		if _lay_fair(r0.b + out * (r0.width * 0.5 + r + _rng.randf_range(6.0, 14.0)), r, copies):
			bends -= 1




	var first: = sites.size() % copies
	var dealt: Array[int] = []
	for si in first:
		dealt.append(si)
	for si in range(first, sites.size(), copies):
		dealt.append(si)
	for si in dealt:
		var st: Site = sites[si]
		for _k in _rng.randi_range(1, 2):
			var ang: = _rng.randf() * TAU
			var r: = _rng.randf_range(OUTCROP_R.x, OUTCROP_R.y * 0.85)
			var p: = st.centre + Vector2.from_angle(ang) * (st.radius * 1.15 + r + 12.0)
			_lay_fair(p, r, copies)





func _lay_fair(p: Vector2, r: float, copies: int) -> bool:
	var spots: Array[Vector2] = []
	for t in copies:
		var q: = p.rotated(TAU * float(t) / float(copies))
		var ok: = _outcrop_ok(q, r)
		var n: = 0
		while not ok and n < 8:
			n += 1
			var alt: = q + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(3.0, 9.0)
			if _outcrop_ok(alt, r):
				q = alt
				ok = true

		for other: Vector2 in spots:
			if other.distance_to(q) < r * 2.0 + 3.0:
				ok = false
		if not ok:
			return false
		spots.append(q)
	var seed_v: = _rng.randi()
	for t in copies:
		outcrops.append([spots[t], r, seed_v + t])
	return true


func _outcrop_ok(p: Vector2, r: float) -> bool:
	if absf(p.x) + r > half - 10.0 or absf(p.y) + r > half - 10.0:
		return false
	for s in sites:
		if p.distance_to(s.centre) < s.radius * 1.15 + r + 10.0:
			return false
	for sp in spawns:
		if p.distance_to(Vector2(sp.x, sp.z)) < SPAWN_KEEP * 0.55 + r:
			return false
	for g in gardens:
		if g.rect.grow(r + 6.0).has_point(p):
			return false
	for o: Array in outcrops:
		if p.distance_to(o[0]) < float(o[1]) + r + 3.0:
			return false
	for rd in roads:
		if TownPlan._seg_distance(p, rd.a, rd.b) < rd.width * 0.5 + r + 3.0:
			return false
	return true





func site_at(p: Vector2) -> int:
	for s in sites:
		if p.distance_to(s.centre) < s.radius * 1.2:
			return s.index
	return -1


func summary() -> String:
	var kinds: = [0, 0, 0, 0, 0]
	for c in compounds:
		kinds[c.kind] += 1
	var hamlets: = 0
	for s in sites:
		if s.hamlet:
			hamlets += 1
	return "%d villages (%d hamlets), %d compounds (%d houses, %d shops, %d ruins, %d pens, %d stores), %d gardens, %d outcrops, %d tracks, %d roads" % [
		sites.size(), hamlets, compounds.size(), kinds[Kind.HOUSE], kinds[Kind.SHOP], 
		kinds[Kind.RUIN], kinds[Kind.PEN], kinds[Kind.STORE], gardens.size(), 
		outcrops.size(), links, roads.size()]
