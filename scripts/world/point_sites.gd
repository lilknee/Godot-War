class_name PointSites
extends RefCounted








































enum Kind{TOWN, TRENCH, ROCKS, STREET}


class Site:
	var kind: = Kind.TOWN
	var letter: = "B"

	var at: = Vector2.ZERO


	var keep: = 0.0


	var town: = -1


	var house: = Rect2()
	var house_front: = Vector2.ZERO






	var craters: Array = []
	var burns: Array = []
	var bunker_spots: Array = []




	var barn: = Rect2()
	var barn_front: = Vector2.ZERO


	var barn_raised: = false
	var yard: = Rect2()
	var walls: Array = []
	var ricks: Array = []
	var woodpile: Array = []




	var garden: = Rect2()
	var track: = PackedVector2Array()


static var enabled: = not UserArgs.args.has("--oldpointsites")






static var look: = not UserArgs.args.has("--oldpointlook")






const RING_R: = 14.0
const RING_SWING: = 0.75



const TRENCH_KEEP: = 19.5
const ROCK_KEEP: = 19.5





const FIELD_IN: = 14.0


const BAND: = 24.0
const FAR_OUT: = 260.0

const SIDE_OUT: = 45.0
const STEP: = 2.0
const SIDE_STEP: = 3.0




const LEAN_MAX: = 0.14


const SIDE_W: = 0.25
const PAIR_LEAN_W: = 1.0

const KEEP_BEST: = 8


const DEAL_SLACK: = 20.0

const EDGE_IN: = 14.0




const ROAD_PAD: = -1.0
const WORKS_PAD: = 3.0


const PLAIN_IN: = 2.0
const HEADLAND: = 7.0






const HOUSE: = Vector2(10.4, 9.2)
const HOUSE_GAP: = 11.8
const HOUSE_JIT: = 2.0
const HOUSE_PAD: = 2.5
const YARD: = 3.0



const DIRS: Array[Vector2] = [Vector2(-1.0, 0.0), Vector2(0.0, -1.0), Vector2(1.0, 0.0), 
	Vector2(0.0, 1.0)]



const WALL_R: = 7.2
const WALL_OUT: = 7.6

const SIGN_R: = 8.3



const PILE_SET: = 0.42
const PILE_DEEP: = 0.34

var sites: Array[Site] = []




var rocks: Array = []

var plan_ms: = 0.0


var made: = {}


var _why: = {}




static func plan(v: VillagePlan, map_seed: int) -> PointSites:
	if not enabled or VillagePlan.backdrop or v == null or v.works == null:
		return null
	var ps: = PointSites.new()
	var t: = Time.get_ticks_usec()
	if not ps._generate(v, map_seed):
		return null
	ps.plan_ms = (Time.get_ticks_usec() - t) / 1000.0
	return ps



func site(letter: String) -> Site:
	for s in sites:
		if s.letter == letter:
			return s
	return null




func gap(p: Vector2) -> float:
	var best: = INF
	for s in sites:
		if s.kind == Kind.TOWN:
			continue
		best = minf(best, p.distance_to(s.at) - s.keep)
		if s.house.size.x > 0.0:
			best = minf(best, _rect_gap(s.house.grow(YARD), p))


		if s.barn.size.x > 0.0:
			best = minf(best, _rect_gap(s.barn.grow(YARD), p))
		if s.yard.size.x > 0.0:
			best = minf(best, _rect_gap(s.yard.grow(YARD), p))
		if s.garden.size.x > 0.0:
			best = minf(best, _rect_gap(s.garden.grow(YARD), p))
		for e: Array in s.walls:
			best = minf(best, FrontWorks._seg_dist(p, e[0], e[1]) - YARD)
	return best



static func _rect_gap(r: Rect2, p: Vector2) -> float:
	var dx: = maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0)
	var dz: = maxf(maxf(r.position.y - p.y, p.y - r.end.y), 0.0)
	if dx > 0.0 or dz > 0.0:
		return sqrt(dx * dx + dz * dz)
	return - minf(minf(p.x - r.position.x, r.end.x - p.x), minf(p.y - r.position.y, r.end.y - p.y))


func summary() -> String:
	var parts: PackedStringArray = []
	for s in sites:
		var what: = ""
		if s.kind == Kind.TRENCH and look:
			what = " [%d runs, %d bunker spots, %d wire, %d traps, %d wrecks, %d holes, %d burns]"\
			%[int(made.get("runs", 0)), s.bunker_spots.size(), int(made.get("wire", 0)), 
				int(made.get("traps", 0)), int(made.get("wrecks", 0)), s.craters.size(), 
				s.burns.size()]
		elif s.kind == Kind.ROCKS and look:
			what = " [barn %s, %d walls, %d ricks, garden %s, track %d pts]" % [
				"yes" if s.barn.size.x > 0.0 else "no", s.walls.size(), s.ricks.size(), 
				"yes" if s.garden.size.x > 0.0 else "no", s.track.size()]
		parts.append("%s %s (%d,%d)%s" % [s.letter, String(Kind.keys()[s.kind]).to_lower(), 
			roundi(s.at.x), roundi(s.at.y), what])
	return "sites: %s; %d stones, %.0f ms" % [", ".join(parts), rocks.size(), plan_ms]




func _generate(v: VillagePlan, map_seed: int) -> bool:




	if v.front_mode():
		var pts: = v.front_points()
		if pts.size() < 3:
			return false
		for k in 3:
			var s: = Site.new()
			s.letter = ["A", "B", "C"][k]
			s.at = pts[k]
			if k == 1:
				s.kind = Kind.TOWN
				s.town = 0
			else:
				s.kind = Kind.STREET
			sites.append(s)
		return true
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 591646
	var s0: = v.spawn_for(0, 2)
	var s1: = v.spawn_for(1, 2)
	if s0 == Vector3.INF or s1 == Vector3.INF:
		return false
	var a: = Vector2(s0.x, s0.z)
	var b: = Vector2(s1.x, s1.z)
	var span: = a.distance_to(b)
	if span < 60.0:
		return false
	var mid: = (a + b) * 0.5
	var along: = (b - a) / span
	var across: = Vector2( - along.y, along.x)

	var town: = Site.new()
	town.kind = Kind.TOWN
	town.letter = "B"
	town.at = v.square_at
	town.town = 0



	var spots: = {}
	var side_roads: = {}
	for side: float in [-1.0, 1.0]:
		var dir: = across * side
		var t0: = v.reach_along(dir) - mid.dot(dir)
		var roads: = _roads_near(v, mid, dir, along, t0)
		side_roads[side] = roads

		var for_trench: = _spots(v, a, b, span, mid, dir, along, t0, TRENCH_KEEP, roads)
		var for_rocks: = for_trench if is_equal_approx(ROCK_KEEP, TRENCH_KEEP)\
		else _spots(v, a, b, span, mid, dir, along, t0, ROCK_KEEP, roads)
		spots[side] = {
			Kind.TRENCH: _best(for_trench.duplicate(true), Kind.TRENCH, v, roads), 
			Kind.ROCKS: _best(for_rocks.duplicate(true), Kind.ROCKS, v, roads), 
		}
	var deal: = _pick(spots, rng)
	var flanks: Array[Site] = []
	var houses: = {}
	for k in 2:
		var side: float = [-1.0, 1.0][k]
		var e: Array = deal[k]
		if e.is_empty():
			continue
		var s: = Site.new()
		s.kind = int(e[0])
		s.letter = "A" if side < 0.0 else "C"
		s.at = e[1]
		s.keep = TRENCH_KEEP if s.kind == Kind.TRENCH else ROCK_KEEP
		flanks.append(s)
		houses[s.letter] = e[2]
	for s in flanks:
		var face: = (a - s.at).normalized()
		var roads: Array = side_roads[-1.0 if s.letter == "A" else 1.0]
		if s.kind == Kind.TRENCH:
			if look:
				_strongpoint(v, s, rng, roads, a, b)
			else:
				v.works.dig_ring(s.at, RING_R, face, rng, RING_SWING)
		elif look:
			_farm(v, s, rng, houses[s.letter], roads)
		else:
			_farmstead(s, face, rng, int(houses[s.letter]))

	for s in flanks:
		if s.letter == "A":
			sites.append(s)
	sites.append(town)
	for s in flanks:
		if s.letter == "C":
			sites.append(s)
	return true




func _roads_near(v: VillagePlan, mid: Vector2, dir: Vector2, along: Vector2, 
		t0: float) -> Array:

	var pad: = maxf(TRENCH_KEEP, HOUSE_GAP + HOUSE.y + HOUSE.x * 0.5) + HOUSE_PAD\
	+ HOUSE_JIT + 8.0
	var corners: Array[Vector2] = [mid + dir * t0 + along * SIDE_OUT, 
		mid + dir * t0 - along * SIDE_OUT, mid + dir * (t0 + FAR_OUT) + along * SIDE_OUT, 
		mid + dir * (t0 + FAR_OUT) - along * SIDE_OUT]
	var lo: = corners[0]
	var hi: = corners[0]
	for c in corners:
		lo = Vector2(minf(lo.x, c.x), minf(lo.y, c.y))
		hi = Vector2(maxf(hi.x, c.x), maxf(hi.y, c.y))
	var box: = Rect2(lo, hi - lo).grow(pad)
	var out: Array = []
	for r: TownPlan.Road in v.roads:
		var rb: = Rect2(Vector2(minf(r.a.x, r.b.x), minf(r.a.y, r.b.y)), 
			(r.a - r.b).abs()).grow(r.width * 0.5)
		if rb.intersects(box):
			out.append(r)
	return out









func _spots(v: VillagePlan, a: Vector2, b: Vector2, span: float, mid: Vector2, 
		dir: Vector2, along: Vector2, t0: float, keep: float, roads: Array) -> Array:
	var out: Array = []
	var first: = INF
	var t: = t0
	var n_side: = int(SIDE_OUT / SIDE_STEP) * 2 + 1
	while t <= t0 + FAR_OUT and t <= first + BAND:
		for k in n_side:
			var l: = float((k + 1) >> 1) * SIDE_STEP * (1.0 if k % 2 == 0 else -1.0)
			var p: = mid + dir * t + along * l
			if not _ground_ok(v, p, keep, roads):
				continue
			var lean: = p.distance_to(a) - p.distance_to(b)
			if absf(lean) > LEAN_MAX * span:
				continue
			out.append([(t - t0) + SIDE_W * absf(l), p, lean, -1])
			first = minf(first, t)
		t += STEP
	return out





func _ground_ok(v: VillagePlan, p: Vector2, keep: float, roads: Array) -> bool:
	var lim: = v.half - keep - EDGE_IN
	if absf(p.x) > lim or absf(p.y) > lim:
		return false
	if not v.field_clear(p, keep - FIELD_IN):
		return false
	var w: FrontWorks = v.works
	if w.near(p, keep + WORKS_PAD):
		return false
	for list in [w.wreck_sites, w.nest_sites, w.rock_sites]:
		for e: Array in list:
			if (e[0] as Vector2).distance_to(p) < keep + WORKS_PAD + 2.0:
				return false
	for pts: PackedVector2Array in [w.wire_pts, w.trap_pts]:
		for q in pts:
			if q.distance_to(p) < keep + WORKS_PAD:
				return false
	for r: TownPlan.Road in roads:
		if FrontWorks._seg_dist(p, r.a, r.b) - r.width * 0.5 < keep + ROAD_PAD:
			return false
	return true






func _house_mask(v: VillagePlan, c: Vector2, roads: Array) -> int:
	var mask: = 0
	for d in DIRS.size():
		if _house_ok(v, _house_rect(c, d, 0.0).grow(HOUSE_PAD + HOUSE_JIT), roads):
			mask |= 1 << d
	return mask




static func _house_rect(c: Vector2, dir: int, jit: float) -> Rect2:
	var away: Vector2 = DIRS[dir]
	var side: = Vector2(away.y, - away.x)
	var size: = Vector2(HOUSE.y, HOUSE.x) if absf(away.x) > 0.5 else Vector2(HOUSE.x, HOUSE.y)
	var hc: = c + away * (HOUSE_GAP + HOUSE.y * 0.5) + side * jit
	return Rect2(hc - size * 0.5, size)


func _house_ok(v: VillagePlan, r: Rect2, roads: Array) -> bool:
	var lim: = v.half - EDGE_IN
	if absf(r.position.x) > lim or absf(r.end.x) > lim or absf(r.position.y) > lim\
	or absf(r.end.y) > lim:
		return false
	var w: FrontWorks = v.works
	for i in 3:
		for j in 3:
			var q: = r.position + r.size * Vector2(float(i) * 0.5, float(j) * 0.5)
			if v.village_gap(q) < 4.0 or w.near(q, 5.0):
				return false
	for list in [w.wreck_sites, w.nest_sites, w.rock_sites]:
		for e: Array in list:
			if r.grow(WORKS_PAD).has_point(e[0]):
				return false
	for pts: PackedVector2Array in [w.wire_pts, w.trap_pts]:
		for q in pts:
			if r.grow(WORKS_PAD).has_point(q):
				return false
	for rd: TownPlan.Road in roads:
		var g: = r.grow(rd.width * 0.5)
		if g.has_point(rd.a) or g.has_point(rd.b):
			return false
		var k: = [g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)]
		for i in 4:
			if Geometry2D.segment_intersects_segment(rd.a, rd.b, k[i], k[(i + 1) % 4]) != null:
				return false
	return true








func _pick(spots: Dictionary, rng: RandomNumberGenerator) -> Array:
	var best: Array = []
	var costs: Array[float] = []
	for deal: Array in [[Kind.TRENCH, Kind.ROCKS], [Kind.ROCKS, Kind.TRENCH]]:
		var la: Array = spots[-1.0][deal[0]]
		var lc: Array = spots[1.0][deal[1]]
		var c_best: = INF
		var p_best: Array = []
		for ca: Array in la:
			for cc: Array in lc:
				var c: float = float(ca[0]) + float(cc[0])\
				+ PAIR_LEAN_W * absf(float(ca[2]) + float(cc[2]))
				if c < c_best:
					c_best = c
					p_best = [[deal[0], ca[1], ca[3]], [deal[1], cc[1], cc[3]]]
		costs.append(c_best)
		best.append(p_best)
	if costs[0] < INF or costs[1] < INF:
		var pick: = 0 if costs[0] <= costs[1] else 1
		if costs[0] < INF and costs[1] < INF and absf(costs[0] - costs[1]) < DEAL_SLACK:
			pick = 0 if rng.randf() < 0.5 else 1
		return best[pick]

	var out: Array = []
	var used: = -1
	for side: float in [-1.0, 1.0]:
		var got: Array = []
		for kind: int in [Kind.ROCKS, Kind.TRENCH]:
			if kind == used:
				continue
			var l: Array = spots[side][kind]
			if not l.is_empty():
				got = [kind, l[0][1], l[0][3]]
				break
		if not got.is_empty():
			used = int(got[0])
		out.append(got)
	return out





func _best(list: Array, kind: int, v: VillagePlan, roads: Array) -> Array:
	var by: = func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0])
	list.sort_custom(by)
	var pos: Array = []
	var neg: Array = []
	for e: Array in list:
		var bucket: Array = pos if float(e[2]) >= 0.0 else neg
		if bucket.size() >= KEEP_BEST:
			if pos.size() >= KEEP_BEST and neg.size() >= KEEP_BEST:
				break
			continue
		if kind == Kind.ROCKS:
			if look:


				var pairs: = _farm_pairs(v, e[1], roads)
				if pairs.is_empty():
					continue
				e[3] = pairs
			else:
				var mask: = _house_mask(v, e[1], roads)
				if mask == 0:
					continue
				e[3] = mask
		bucket.append(e)
	var out: Array = pos
	out.append_array(neg)
	out.sort_custom(by)
	return out



























func _strongpoint(v: VillagePlan, s: Site, rng: RandomNumberGenerator, roads: Array, 
		a: Vector2, b: Vector2) -> void :
	var w: FrontWorks = v.works
	var c: = s.at
	var ok: = func(p: Vector2, margin: float) -> bool:
		return _open(v, p, margin, roads)
	var n_runs: = w.runs.size()
	var n_wire: = w.wire_pts.size()
	var n_traps: = w.trap_pts.size()
	var n_wrecks: = w.wreck_sites.size()





	var from_spawn: = a if rng.randf() < 0.5 else b
	var appr: = (from_spawn - c).normalized()


	var want_b: = 1 + (1 if rng.randf() < 0.6 else 0)
	var info: = w.dig_strongpoint(c, rng, s.keep - SP_EDGE, ok, appr.angle(), want_b)
	var fires: Array = info.get("fires", [])
	var o: Vector2 = info.get("o", c)
	var gaps: Array = info.get("gaps", [])
	var starts: Array = info.get("starts", [])
	var ring: = func(th: float, out: float) -> Vector2:
		return o + Vector2.from_angle(th) * (FrontWorks.strong_radius(info, th) + out)






	var by_face: Array = []
	for f: FrontWorks.Run in fires:
		var mid: = f.pts[f.pts.size() / 2]
		by_face.append([(mid - o).normalized().dot(appr), f])
	by_face.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))

	var along_run: = func(f: FrontWorks.Run) -> PackedVector2Array:
		var spot: = PackedVector2Array()
		var n: = f.pts.size()
		var order: Array[int] = []
		for k in n:
			order.append(k)
		order.sort_custom( func(i: int, j: int) -> bool: return absi(i - n / 2) < absi(j - n / 2))
		for k in order:
			if k < n / 6 or k > n - 1 - n / 6:
				continue
			var q: = f.pts[k]
			var clear: = true
			for st in starts:
				clear = clear and (st as Vector2).distance_to(q) > 4.5
			if clear:
				spot.append(q)
		return spot
	var netted: FrontWorks.Run = null
	var b_runs: Array = info.get("bunker_runs", [])
	for i in mini(want_b, maxi(b_runs.size(), 1)):


		var spot: = PackedVector2Array()
		if i < b_runs.size():
			spot.append_array(along_run.call(b_runs[i]))
		for j in by_face.size():
			var f: FrontWorks.Run = by_face[(i + j) % by_face.size()][1]
			if not b_runs.has(f):
				spot.append_array(along_run.call(f))
		if not spot.is_empty():
			s.bunker_spots.append(spot)

	for e: Array in by_face:
		var f: FrontWorks.Run = e[1]
		if not b_runs.has(f):
			netted = f

	if netted == null and not fires.is_empty() and s.bunker_spots.is_empty():
		netted = fires[0]
	if netted != null:
		var fr: = netted
		var span: = rng.randf_range(NET_LEN.x, NET_LEN.y)
		var line: = PackedVector2Array()
		var arc: = 0.0
		var k: = fr.pts.size() / 2
		while k > 0 and arc < span * 0.5:
			arc += fr.pts[k].distance_to(fr.pts[k - 1])
			k -= 1
		arc = 0.0
		while k < fr.pts.size() and arc < span:
			if not line.is_empty():
				arc += fr.pts[k].distance_to(line[line.size() - 1])
			line.append(fr.pts[k])
			k += 1
		if line.size() >= 2:
			w.net_lines.append(line)


	var wires: = 1 + (1 if rng.randf() < 0.6 else 0)
	var wired: Array[float] = []
	for i in wires:
		var out: = rng.randf_range(WIRE_OUT.x, WIRE_OUT.y)
		var arc_len: = rng.randf_range(WIRE_ARC.x, WIRE_ARC.y)
		var best_th: = INF
		var best_sc: = - INF
		for k in 24:
			var th: = TAU * (float(k) + rng.randf()) / 24.0
			var far: = true
			for u in wired:
				far = far and absf(wrapf(th - u, - PI, PI)) > 1.0
			if not far:
				continue
			var good: = 0
			var r_th: = FrontWorks.strong_radius(info, th) + out
			for j in 7:
				var t: = th + (float(j) / 6.0 - 0.5) * arc_len / r_th
				var q: Vector2 = ring.call(t, out)
				if not _gap_near(gaps, t, o, r_th) and _open(v, q, 1.2, roads) and not w.near(q, 2.4):
					good += 1
			var sc: = float(good) + 1.2 * Vector2.from_angle(th).dot(appr) + rng.randf() * 0.6
			if good >= 3 and sc > best_sc:
				best_sc = sc
				best_th = th
		if best_th == INF:
			break
		wired.append(best_th)
		var ph: = rng.randf() * TAU
		var run: = PackedVector2Array()
		var r_b: = FrontWorks.strong_radius(info, best_th) + out
		var d: = - arc_len * 0.5
		while d <= arc_len * 0.5:
			var t: = best_th + d / r_b
			var q: Vector2 = o + Vector2.from_angle(t) * (FrontWorks.strong_radius(info, t) + out
				+ sin(d * 0.4 + ph) * 0.9)
			var why: = "gap" if _gap_near(gaps, t, o, r_b) else ("ground" if not _open(v, q, 1.2, roads)
				else ("trench" if w.near(q, 2.4) else ""))
			_why[why] = int(_why.get(why, 0)) + 1
			if why != "":
				_end_line(run, w, true)
				run = PackedVector2Array()
			else:
				run.append(q)
			d += 1.2
		_end_line(run, w, true)



	var tr_out: = rng.randf_range(TRAP_OUT.x, TRAP_OUT.y)
	var tr_len: = rng.randf_range(TRAP_LEN.x, TRAP_LEN.y)
	var tr_th: = INF

	for try_out: float in [tr_out, tr_out * 0.72, 5.5]:
		var tr_sc: = - INF
		for k in 36:
			var th: = TAU * (float(k) + rng.randf()) / 36.0
			var cen: Vector2 = ring.call(th, try_out)
			var tang: = Vector2.from_angle(th).orthogonal()
			var good: = 0
			for j in 9:
				var q: = cen + tang * (float(j) / 8.0 - 0.5) * tr_len
				if _open(v, q, 1.4, roads) and not w.near(q, 3.0)\
				and not _near_pts(w.wire_pts, q, 2.5):
					good += 1
			var sc: = float(good) + 2.0 * Vector2.from_angle(th).dot(appr) + rng.randf() * 0.6
			if good >= 4 and sc > tr_sc:
				tr_sc = sc
				tr_th = th
		if tr_th != INF:
			tr_out = try_out
			break
	if tr_th != INF:
		var tr_c: Vector2 = ring.call(tr_th, tr_out)
		var across: = Vector2.from_angle(tr_th).orthogonal()
		var outw: = Vector2.from_angle(tr_th)
		var pieces: = 2 + (1 if rng.randf() < 0.5 else 0)
		var along: = - tr_len * 0.5
		for i in pieces:
			var plen: = rng.randf_range(4.5, 9.5)
			var dirp: = across.rotated(rng.randf_range(-0.22, 0.22))
			var p0: = tr_c + across * along + outw * rng.randf_range(-1.6, 1.6)
			var run: = PackedVector2Array()
			var t: = 0.0
			while t <= plen:
				var q: = p0 + dirp * t
				var why: = "t-ground" if not _open(v, q, 1.4, roads) else ("t-trench" if w.near(q, 3.0)
					else ("t-wire" if _near_pts(w.wire_pts, q, 2.5) else ""))
				_why[why] = int(_why.get(why, 0)) + 1
				if why != "":
					_end_line(run, w, false)
					run = PackedVector2Array()
				else:
					run.append(q)
				t += 1.0
			_end_line(run, w, false)
			along += plen + rng.randf_range(2.8, 5.5)



	var want: = 1 + (1 if rng.randf() < 0.35 else 0)
	var aim: = tr_th if tr_th != INF else appr.angle()
	for n in want:
		var best: = Vector2.INF
		var best_sc: = - INF
		for k in 64:
			var th: = aim + rng.randf_range( - PI, PI) * (0.35 if k < 32 else 1.0)


			var out: = tr_out + rng.randf_range(-3.0, 3.0) + float(n) * rng.randf_range(7.0, 12.0)
			var q: Vector2 = ring.call(th, out)
			if not _open(v, q, 3.2, roads) or w.near(q, 5.0) or _near_list(w.wreck_sites, q, 18.0)\
			or _near_pts(w.wire_pts, q, 4.0) or _near_pts(w.trap_pts, q, 3.6):
				continue
			var sc: = cos(wrapf(th - aim, - PI, PI)) * 2.0 - absf(out - tr_out) * 0.08 + rng.randf() * 0.4
			if sc > best_sc:
				best_sc = sc
				best = q
		if best == Vector2.INF:
			break
		var to_o: = (o - best).normalized()
		var r: = rng.randf()

		var yaw: = atan2(to_o.x, to_o.y) + (PI + rng.randf_range(-0.5, 0.5) if r < 0.16
			else rng.randf_range(-0.55, 0.55))
		var kind: int = Vehicle.Kind.TANK if n == 0\
		else [Vehicle.Kind.BMP, Vehicle.Kind.APC][rng.randi() % 2]
		w.wreck_sites.append([best, yaw, kind])


	var barrages: = 1 + (1 if rng.randf() < 0.6 else 0)
	for i in barrages:
		var head: = Vector2.from_angle(rng.randf() * TAU)
		var through: = o + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0, 7.0)
		var t: = - rng.randf_range(22.0, 34.0)
		var stop: = rng.randf_range(22.0, 34.0)
		while t < stop:
			var q: = through + head * t + head.orthogonal() * rng.randf_range(-3.0, 3.0)
			_shell_hole(v, s, q, rng.randf_range(1.7, 3.1), roads)
			t += rng.randf_range(3.6, 6.4)
	var holes: = s.craters.size() + rng.randi_range(SCATTER.x, SCATTER.y)
	for i in 60:
		if s.craters.size() >= holes:
			break
		var q: = o + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(10.0, 42.0)
		var r: = rng.randf_range(4.0, 5.4) if rng.randf() < 0.15\
		else lerpf(1.6, 3.6, pow(rng.randf(), 1.5))
		_shell_hole(v, s, q, r, roads)

	for spot: PackedVector2Array in s.bunker_spots:
		if rng.randf() < 0.5:
			var dc: Vector2 = spot[0]
			var al: = Vector2.from_angle(rng.randf() * TAU)
			s.burns.append([dc + al * rng.randf_range(2.5, 4.0), al, rng.randf_range(2.6, 4.2), 
				rng.randf_range(1.8, 2.8), 0.6])
	made = {"runs": w.runs.size() - n_runs, "wire": w.wire_pts.size() - n_wire, 
		"traps": w.trap_pts.size() - n_traps, "wrecks": w.wreck_sites.size() - n_wrecks}
	if UserArgs.args.has("--sitelog"):
		print("[sitelog] %s: wire/trap points refused by %s" % [s.letter, str(_why)])
		for e: Array in w.wreck_sites.slice(n_wrecks):
			print("[sitelog]   wreck %d at %.1f m from the flag" % [int(e[2]), (e[0] as Vector2).distance_to(c)])
		for out: float in [6.0, 12.0, 20.0]:
			var row: = ""
			for k in 36:
				var th: = TAU * float(k) / 36.0
				var q: Vector2 = ring.call(th, out)
				var ch: = "."
				if v.village_gap(q) < 5.2:
					ch = "V"
				elif v.kind_at(Vector3(q.x, 0.0, q.y)) == FarmPlan.Kind.HEDGE:
					ch = "T"
				else:
					for rd: TownPlan.Road in roads:
						if FrontWorks._seg_dist(q, rd.a, rd.b) - rd.width * 0.5 < 2.2:
							ch = "R"
				if ch == "." and w.near(q, 2.4):
					ch = "W"
				row += ch
			print("[sitelog]   out %2.0f: %s" % [out, row])




const SP_EDGE: = 1.5

const NET_LEN: = Vector2(7.0, 11.0)

const WIRE_ARC: = Vector2(12.0, 24.0)
const WIRE_OUT: = Vector2(5.0, 8.0)

const TRAP_OUT: = Vector2(9.0, 14.0)
const TRAP_LEN: = Vector2(16.0, 26.0)

const SCATTER: = Vector2i(9, 14)




func _shell_hole(v: VillagePlan, s: Site, q: Vector2, r: float, roads: Array) -> void :
	if q.distance_to(s.at) < r * 1.65 + 3.4:
		return
	if v.works.near(q, r * 0.9 + 0.5):
		return
	if v.village_gap(q) < r * 1.65 + 6.0:
		return
	var lim: = v.half - EDGE_IN
	if absf(q.x) > lim or absf(q.y) > lim:
		return

	for rd: TownPlan.Road in roads:
		if rd.kind != TownPlan.Road.Kind.PATH\
		and FrontWorks._seg_dist(q, rd.a, rd.b) - rd.width * 0.5 < r * 1.65:
			return
	for e: Array in v.works.wreck_sites:
		if (e[0] as Vector2).distance_to(q) < r + 4.5:
			return
	s.craters.append([q, r])








func _open(v: VillagePlan, p: Vector2, margin: float, roads: Array) -> bool:
	var lim: = v.half - EDGE_IN - margin
	if absf(p.x) > lim or absf(p.y) > lim:
		return false
	if v.village_gap(p) < margin + 4.0:
		return false
	for rd: TownPlan.Road in roads:
		if FrontWorks._seg_dist(p, rd.a, rd.b) - rd.width * 0.5 < margin + 1.0:
			return false
	for k in 5:
		var q: = p if k == 0 else p + Vector2.from_angle(TAU * float(k) / 4.0) * margin
		if v.kind_at(Vector3(q.x, 0.0, q.y)) == FarmPlan.Kind.HEDGE:
			return false
	return true





static func _gap_near(gaps: Array, t: float, o: Vector2, r: float) -> bool:
	for g: Array in gaps:
		var half: = (float(g[1]) * 0.5 + 2.0) / maxf(r, 1.0)
		if absf(wrapf(t - float(g[0]), - PI, PI)) < half:
			return true
	return false




static func _end_line(run: PackedVector2Array, w: FrontWorks, wire: bool) -> void :
	if run.size() < 4:
		return
	if wire:
		w.wire_lines.append(run)
	else:
		w.trap_lines.append(run)
	var d: = 0.0
	for i in run.size():
		if i > 0:
			d += run[i].distance_to(run[i - 1])
		if i == 0 or d >= FrontWorks.PITCH:
			if wire:
				w.wire_pts.append(run[i])
			else:
				w.trap_pts.append(run[i])
			d = 0.0


static func _near_list(list: Array, p: Vector2, d: float) -> bool:
	for e: Array in list:
		if (e[0] as Vector2).distance_to(p) < d:
			return true
	return false


static func _near_pts(pts: PackedVector2Array, p: Vector2, d: float) -> bool:
	for q in pts:
		if q.distance_to(p) < d:
			return true
	return false

























func _farm(v: VillagePlan, s: Site, rng: RandomNumberGenerator, pairs, roads: Array) -> void :
	var c: = s.at
	var list: Array = pairs if pairs is Array else []
	if list.is_empty():
		return


	var best_tier: = -1
	var pool: Array = []
	for e: Array in list:
		var tier: = int(int(e[0]) < 2) * 2 + int(int(e[1]) < 2)
		if tier > best_tier:
			best_tier = tier
			pool = [e]
		elif tier == best_tier:
			pool.append(e)
	var pick: Array = pool[rng.randi() % pool.size()]
	var hd: int = pick[0]
	var bd: int = pick[1]
	s.house = _farm_rect(c, hd, FARM_HOUSE, FARM_GAP, rng.randf_range( - HOUSE_JIT, HOUSE_JIT))
	s.house_front = - DIRS[hd]


	var bsz: = Vector2(rng.randf_range(FARM_BARN.x - 1.0, FARM_BARN.x + 1.2), 
		rng.randf_range(FARM_BARN.y - 0.5, FARM_BARN.y + 0.6))
	var toward_house: = DIRS[hd]
	var barn_side: = Vector2(DIRS[bd].y, - DIRS[bd].x)
	var slide: = rng.randf_range(0.8, 2.6) * signf(barn_side.dot(toward_house))
	var barn: = _farm_rect(c, bd, bsz, FARM_GAP + rng.randf_range(-0.6, 0.8), slide)
	if not _house_ok(v, barn.grow(HOUSE_PAD), roads) or barn.grow(FARM_APART).intersects(s.house):
		barn = _farm_rect(c, bd, bsz, FARM_GAP, 0.0)
	if _house_ok(v, barn.grow(HOUSE_PAD), roads) and not barn.grow(FARM_APART).intersects(s.house):
		s.barn = barn
		s.barn_front = - DIRS[bd]


	var lo: = c - Vector2(rng.randf_range(FARM_OPEN.x, FARM_OPEN.y), rng.randf_range(FARM_OPEN.x, FARM_OPEN.y))
	var hi: = c + Vector2(rng.randf_range(FARM_OPEN.x, FARM_OPEN.y), rng.randf_range(FARM_OPEN.x, FARM_OPEN.y))
	for b: Array in [[s.house, hd], [s.barn, bd]]:
		var r: Rect2 = b[0]
		if r.size.x <= 0.0:
			continue
		match int(b[1]):
			0: lo.x = r.end.x
			1: lo.y = r.end.y
			2: hi.x = r.position.x
			3: hi.y = r.position.y
	s.yard = Rect2(lo, hi - lo)

	var open_sides: Array[int] = []
	for d in 4:
		if d != hd and (s.barn.size.x <= 0.0 or d != bd):
			open_sides.append(d)
	var gate_side: = open_sides[0]
	var near_road: = INF
	for d in open_sides:
		var mid: = _side_mid(s.yard, d)
		var rd_d: = INF
		for rd: TownPlan.Road in roads:
			rd_d = minf(rd_d, FrontWorks._seg_dist(mid + DIRS[d] * 4.0, rd.a, rd.b) - rd.width * 0.5)

		rd_d += 0.0 if d >= 2 else 6.0
		if rd_d < near_road:
			near_road = rd_d
			gate_side = d



	var inset: = 0.55
	for d in 4:
		var a: = _side_end(s.yard, d, 0) + DIRS[d] * inset
		var b: = _side_end(s.yard, d, 1) + DIRS[d] * inset
		var len: = a.distance_to(b)
		if len < 3.0:
			continue
		var dir: = (b - a) / len
		var tumble: = rng.randf_range(0.25, 0.75) if rng.randf() < FARM_TUMBLE else 0.0



		if d == hd or (s.barn.size.x > 0.0 and d == bd):
			var r: Rect2 = s.house if d == hd else s.barn
			var lo_t: = INF
			var hi_t: = - INF
			for k in 4:
				var q: Vector2 = [r.position, Vector2(r.end.x, r.position.y), r.end, 
					Vector2(r.position.x, r.end.y)][k]
				var t: = (q - a).dot(dir)
				lo_t = minf(lo_t, t)
				hi_t = maxf(hi_t, t)
			var pad: = FARM_CORNER
			if lo_t - pad > 2.0:
				s.walls.append([a, a + dir * minf(lo_t - pad, len), tumble, false, false])
			if len - (hi_t + pad) > 2.0:
				s.walls.append([a + dir * maxf(hi_t + pad, 0.0), b, 0.0, false, false])
			continue
		if d == gate_side:
			var gw: = rng.randf_range(FARM_GATE.x, FARM_GATE.y)
			var at: = clampf(len * rng.randf_range(0.35, 0.65), gw * 0.5 + 2.0, len - gw * 0.5 - 2.0)
			s.walls.append([a, a + dir * (at - gw * 0.5), 0.0, false, true])
			s.walls.append([a + dir * (at + gw * 0.5), b, tumble, true, false])
		elif rng.randf() < FARM_FIELD_GATE and len > 9.0 and (d != hd and d != bd):

			var gw: = rng.randf_range(2.6, 3.0)
			var at: = clampf(len * rng.randf_range(0.3, 0.7), gw * 0.5 + 1.5, len - gw * 0.5 - 1.5)
			s.walls.append([a, a + dir * (at - gw * 0.5), 0.0, false, false])
			s.walls.append([a + dir * (at + gw * 0.5), b, tumble, false, false])
		else:
			s.walls.append([a, b, tumble, false, false])


	if rng.randf() < FARM_DYKE:
		var d0: int = open_sides[rng.randi() % open_sides.size()]
		var corner: = _side_end(s.yard, d0, rng.randi() % 2) + DIRS[d0] * inset
		var run_dir: Vector2 = DIRS[d0]
		var want: = rng.randf_range(FARM_DYKE_LEN.x, FARM_DYKE_LEN.y)
		var end: = corner
		var t: = 1.0
		while t <= want:
			var q: = corner + run_dir * t
			if not _open(v, q, 1.6, roads):
				break
			end = q
			t += 1.0
		if end.distance_to(corner) >= 6.0:
			s.walls.append([corner + run_dir * 1.2, end, rng.randf_range(0.3, 0.9) if rng.randf() < 0.5 else 0.0, 
				false, false])


	if s.barn.size.x > 0.0:
		for attempt in 6:
			var gable: = Vector2(DIRS[bd].y, - DIRS[bd].x) * (1.0 if rng.randf() < 0.5 else -1.0)
			var reach: = (s.barn.size.x if absf(gable.x) > 0.5 else s.barn.size.y) * 0.5
			var rc: = s.barn.get_center() + gable * (reach + rng.randf_range(2.6, 3.6))\
			+ DIRS[bd] * rng.randf_range(-1.5, 1.5)
			var rr: = rng.randf_range(1.6, 2.1)
			if s.house.grow(rr + 2.0).has_point(rc) or not _house_ok(v, Rect2(rc - Vector2(rr, rr), 
					Vector2(rr, rr) * 2.0).grow(1.0), roads):
				continue
			var off_walls: = true
			for e: Array in s.walls:
				off_walls = off_walls and FrontWorks._seg_dist(rc, e[0], e[1]) > rr + 1.6
			if not off_walls:
				continue
			s.ricks.append([rc, rr])
			break
	var gx: = Vector2(DIRS[hd].y, - DIRS[hd].x) * (1.0 if rng.randf() < 0.5 else -1.0)
	var hreach: = (s.house.size.x if absf(gx.x) > 0.5 else s.house.size.y) * 0.5
	var wp_c: = s.house.get_center() + gx * (hreach + 0.75) + DIRS[hd] * rng.randf_range(-1.5, 1.5)
	var wp_size: = Vector2(1.0, 2.6) if absf(gx.x) > 0.5 else Vector2(2.6, 1.0)
	s.woodpile = [Rect2(wp_c - wp_size * 0.5, wp_size), - gx]


	_farm_garden(v, s, rng, roads, hd, bd)

	_farm_track(v, s, rng, roads, gate_side)


	_farm_stones(v, s, rng, roads)
	if UserArgs.args.has("--sitelog"):
		print("[sitelog] %s: farm house %s, barn %s, yard %s, gate side %d, %d wall lines, %d ricks"
			%[s.letter, "WNES"[hd], "WNES"[bd] if s.barn.size.x > 0.0 else "-", 
				str(s.yard), gate_side, s.walls.size(), s.ricks.size()])






func _farm_garden(v: VillagePlan, s: Site, rng: RandomNumberGenerator, roads: Array, 
		hd: int, bd: int) -> void :
	var h: = s.house
	var along: = Vector2(DIRS[hd].y, - DIRS[hd].x)

	var tries: Array = []
	if s.barn.size.x > 0.0:
		var to_barn: = s.barn.get_center() - h.get_center()
		tries.append(along * (-1.0 if along.dot(to_barn) > 0.0 else 1.0))
	else:
		tries.append(along * (1.0 if rng.randf() < 0.5 else -1.0))
	tries.append(DIRS[hd])
	tries.append( - tries[0])
	for side: Vector2 in tries:
		var deep: = rng.randf_range(GARDEN_DEEP.x, GARDEN_DEEP.y)
		var wide: = rng.randf_range(GARDEN_WIDE.x, GARDEN_WIDE.y)
		var reach: = (h.size.x if absf(side.x) > 0.5 else h.size.y) * 0.5
		var gc: = h.get_center() + side * (reach + GARDEN_OFF + deep * 0.5)

		var sz: = Vector2(deep, wide) if absf(side.x) > 0.5 else Vector2(wide, deep)
		var g: = Rect2(gc - sz * 0.5, sz)
		if g.grow(1.2).intersects(s.yard) or (s.barn.size.x > 0.0 and g.grow(2.4).intersects(s.barn)):
			continue
		if not _house_ok(v, g.grow(1.0), roads):
			continue
		var clear: = true
		for e: Array in s.walls:
			clear = clear and FrontWorks._seg_dist(g.get_center(), e[0], e[1]) > maxf(sz.x, sz.y) * 0.5 + 1.0
		if not clear:
			continue
		s.garden = g



		var inset: = 0.45
		for d in 4:
			var a: = _side_end(g, d, 0) + DIRS[d] * inset
			var b: = _side_end(g, d, 1) + DIRS[d] * inset
			if (DIRS[d] as Vector2).dot(side) < -0.5:
				continue
			var len: = a.distance_to(b)
			var to_yard: = (s.yard.get_center() - g.get_center()).normalized()
			if (DIRS[d] as Vector2).dot(to_yard) > 0.5 and len > 6.0:
				var gw: = 2.7
				var at: = clampf(len * rng.randf_range(0.3, 0.7), gw * 0.5 + 1.2, len - gw * 0.5 - 1.2)
				var dir: = (b - a) / len
				s.walls.append([a, a + dir * (at - gw * 0.5), 0.0, false, false, true])
				s.walls.append([a + dir * (at + gw * 0.5), b, 0.0, false, false, true])
			else:
				s.walls.append([a, b, rng.randf_range(0.3, 0.7) if rng.randf() < 0.25 else 0.0, 
					false, false, true])
		return








func _farm_track(v: VillagePlan, s: Site, rng: RandomNumberGenerator, roads: Array, 
		gate_side: int) -> void :

	var gate: = Vector2.INF
	for i in s.walls.size() - 1:
		var e0: Array = s.walls[i]
		var e1: Array = s.walls[i + 1]
		if bool(e0[4]) and bool(e1[3]):
			gate = ((e0[1] as Vector2) + (e1[0] as Vector2)) * 0.5
			break
	if gate == Vector2.INF:
		return
	var out: Vector2 = DIRS[gate_side]
	var start: = gate + out * 1.5

	var best: = Vector2.INF
	var bd: = INF
	for rd: TownPlan.Road in v.roads:
		var q: = Geometry2D.get_closest_point_to_segment(start, rd.a, rd.b)
		var d: = q.distance_to(start)
		if d < 3.0 or (q - start).dot(out) < -2.0 or d > TRACK_MAX:
			continue
		if d < bd:
			bd = d
			best = q
	if best == Vector2.INF:
		return

	var mid: = start + out * minf(bd * 0.45, 9.0) + out.orthogonal() * rng.randf_range(-2.0, 2.0)
	var pts: = PackedVector2Array()
	var n: = maxi(6, int(bd / 2.5))
	for k in n + 1:
		var t: = float(k) / float(n)
		var q: = start.lerp(mid, t).lerp(mid.lerp(best, t), t)
		pts.append(q)

	for k in range(1, pts.size()):
		var q: = pts[k]
		if s.house.grow(2.0).has_point(q) or s.barn.grow(2.0).has_point(q)\
		or s.garden.grow(1.5).has_point(q) or s.yard.has_point(q):
			return
		for e: Array in s.walls:
			if FrontWorks._seg_dist(q, e[0], e[1]) < 2.4 and q.distance_to(gate) > 3.0:
				return
		if v.village_gap(q) < 0.0 and q.distance_to(best) > 4.0:
			return


	var inner: = PackedVector2Array([gate - out * 2.5])
	if s.barn.size.x > 0.0:
		var bf: = s.barn_front
		var deep: = (s.barn.size.x if absf(bf.x) > 0.5 else s.barn.size.y) * 0.5
		var doors: = s.barn.get_center() + bf * (deep + 3.2)
		var via: = (gate - out * 6.0).lerp(doors, 0.5)
		var ok_in: = true
		var path: = PackedVector2Array()
		var m: = maxi(6, int(gate.distance_to(doors) / 2.0))
		for k in range(1, m + 1):
			var t: = float(k) / float(m)
			var q: = (gate - out * 2.5).lerp(via, t).lerp(via.lerp(doors, t), t)
			var to_c: = q - s.at
			if to_c.length() < TRACK_FLAG:
				q = s.at + to_c.normalized() * TRACK_FLAG
			if s.house.grow(1.5).has_point(q) or s.barn.grow(0.8).has_point(q):
				ok_in = false
				break
			path.append(q)
		if ok_in:
			inner = PackedVector2Array([gate - out * 2.5])
			inner.append_array(path)

	var all: = PackedVector2Array()
	for k in range(inner.size() - 1, -1, -1):
		all.append(inner[k])
	all.append_array(pts)
	pts = all
	s.track = pts
	var before: = v.roads.size()
	v._track(pts)
	for i in range(before, v.roads.size()):
		var rd: TownPlan.Road = v.roads[i]
		rd.width = TRACK_W
		roads.append(rd)




const GARDEN_DEEP: = Vector2(7.0, 9.5)
const GARDEN_WIDE: = Vector2(8.0, 11.0)
const GARDEN_OFF: = 2.6
const TRACK_W: = 3.4
const TRACK_MAX: = 70.0

const TRACK_FLAG: = 6.0





func _farm_pairs(v: VillagePlan, c: Vector2, roads: Array) -> Array:
	var out: Array = []
	for hd in DIRS.size():
		var h: = _farm_rect(c, hd, FARM_HOUSE, FARM_GAP, 0.0)
		if not _house_ok(v, h.grow(HOUSE_PAD + HOUSE_JIT), roads):
			continue
		for bd: int in [(hd + 1) % 4, (hd + 3) % 4]:

			if bd % 2 == hd % 2:
				continue
			var b: = _farm_rect(c, bd, FARM_BARN + Vector2(1.2, 0.6), FARM_GAP + 0.8, 0.0)
			if b.grow(FARM_APART).intersects(h):
				continue
			if _house_ok(v, b.grow(HOUSE_PAD), roads):
				out.append([hd, bd])
	return out





static func _farm_rect(c: Vector2, dir: int, size: Vector2, gap: float, jit: float) -> Rect2:
	var away: Vector2 = DIRS[dir]
	var side: = Vector2(away.y, - away.x)
	var sz: = Vector2(size.y, size.x) if absf(away.x) > 0.5 else size
	var deep: = size.y
	var hc: = c + away * (gap + deep * 0.5) + side * jit
	return Rect2(hc - sz * 0.5, sz)



static func _side_mid(r: Rect2, d: int) -> Vector2:
	return (_side_end(r, d, 0) + _side_end(r, d, 1)) * 0.5



static func _side_end(r: Rect2, d: int, k: int) -> Vector2:
	match d:
		0: return Vector2(r.position.x, r.position.y if k == 0 else r.end.y)
		1: return Vector2(r.position.x if k == 0 else r.end.x, r.position.y)
		2: return Vector2(r.end.x, r.position.y if k == 0 else r.end.y)
	return Vector2(r.position.x if k == 0 else r.end.x, r.end.y)





func _farm_stones(v: VillagePlan, s: Site, rng: RandomNumberGenerator, roads: Array) -> void :
	var placed: Array = []
	for attempt in 40:
		if placed.size() >= 6:
			break
		var big: = placed.size() < 2
		var size: = rng.randf_range(2.6, 3.8) if big else rng.randf_range(0.8, 1.7)
		var yaw: = rng.randf() * TAU
		var reach: = _reach(size, yaw)
		var p: Vector2
		if big or placed.is_empty():
			var th: = rng.randf() * TAU
			p = s.at + Vector2.from_angle(th) * rng.randf_range(13.0, s.keep + 6.0)
		else:
			var q: Array = placed[rng.randi() % placed.size()]
			p = (q[0] as Vector2) + Vector2.from_angle(rng.randf() * TAU) * (float(q[1]) + size) * 0.5
		if s.yard.grow(reach + 1.6).has_point(p) or s.house.grow(reach + 1.5).has_point(p)\
		or s.barn.grow(reach + 1.5).has_point(p):
			continue
		var ok: = _open(v, p, reach + 0.6, roads)
		for e: Array in s.walls:
			ok = ok and FrontWorks._seg_dist(p, e[0], e[1]) > reach + 2.6
		for e: Array in s.ricks:
			ok = ok and (e[0] as Vector2).distance_to(p) > reach + float(e[1]) + 1.5
		for q: Array in placed:
			ok = ok and (q[0] as Vector2).distance_to(p) > (reach + _reach(float(q[1]), float(q[2]))) * 0.62
		if not ok:
			continue
		placed.append([p, size, yaw, size * rng.randf_range(0.42, 0.6) if big else size * rng.randf_range(0.32, 0.5), 
			big or rng.randf() < 0.5])
	rocks.append_array(placed)





const FARM_HOUSE: = Vector2(10.4, 9.2)
const FARM_BARN: = Vector2(12.0, 7.4)
const FARM_GAP: = 10.0
const FARM_APART: = 2.4


const FARM_CORNER: = 2.4
const FARM_OPEN: = Vector2(10.0, 12.0)


const FARM_GATE: = Vector2(4.0, 4.6)
const FARM_FIELD_GATE: = 0.4
const FARM_TUMBLE: = 0.4
const FARM_DYKE: = 0.75
const FARM_DYKE_LEN: = Vector2(10.0, 22.0)















func _farmstead(s: Site, face: Vector2, rng: RandomNumberGenerator, houses: int) -> void :
	var c: = s.at
	var far: Array[int] = []
	var near: Array[int] = []
	for d in DIRS.size():
		if houses & (1 << d):
			(far if d < 2 else near).append(d)
	var pool: = far if not far.is_empty() else near
	if not pool.is_empty():
		var d: int = pool[rng.randi() % pool.size()]
		s.house = _house_rect(c, d, rng.randf_range( - HOUSE_JIT, HOUSE_JIT))
		s.house_front = - DIRS[d]
	var spine: Vector2 = DIRS[1] if s.house_front == - DIRS[0] else DIRS[0]


	var base: = atan2(face.x, face.y)
	var sixth: = TAU / 6.0
	var cam: = atan2(1.0, 1.0)
	var gate: = base + sixth * 0.5
	var gd: = INF
	for k in 6:
		var g: = base + sixth * (float(k) + 0.5)
		var dd: = absf(wrapf(g - cam, - PI, PI))
		if dd < gd:
			gd = dd
			gate = g
	var spine_a: = spine.angle()
	var placed: Array = []





	var o: = c + Vector2.from_angle(spine_a + rng.randf_range(-0.35, 0.35))\
	* rng.randf_range(12.0, 13.5)
	var tor: Array[int] = []
	var first: = _block(c, s, placed, gate, o, rng.randf_range(4.0, 5.0), 
		rng.randf_range(0.5, 0.64), rng.randf() * TAU, true, tor)
	if first >= 0:
		var tangent: = Vector2.from_angle(spine_a + PI * 0.5) * (1.0 if rng.randf() < 0.5 else -1.0)
		for i in 2:
			_against(c, s, placed, gate, rng, tor, tangent * (1.0 if i == 0 else -1.0), 0.45, 
				Vector2(3.2, 4.4), Vector2(0.46, 0.62), 0.8)
		for i in 4:
			_against(c, s, placed, gate, rng, tor, Vector2.ZERO, PI, Vector2(1.6, 2.8), 
				Vector2(0.42, 0.6), 0.6)
		for i in 4:
			_against(c, s, placed, gate, rng, tor, Vector2.ZERO, PI, Vector2(0.7, 1.3), 
				Vector2(0.32, 0.5), 0.3)


	_stone(c, s, placed, gate, rng, spine_a, 0.35, Vector2(WALL_R, WALL_R), 
		Vector2(2.2, 2.7), Vector2(0.46, 0.56), 0.7, true)
	_stone(c, s, placed, gate, rng, spine_a + (1.9 if rng.randf() < 0.5 else -1.9), 0.35, 
		Vector2(WALL_R, WALL_R), Vector2(1.9, 2.4), Vector2(0.46, 0.56), 0.5, true)

	for i in 2:
		_stone(c, s, placed, gate, rng, rng.randf() * TAU, PI, Vector2(9.5, 16.0), 
			Vector2(0.9, 1.6), Vector2(0.34, 0.52), 0.4, false)
	rocks.append_array(placed)




static func _reach(size: float, yaw: float) -> float:
	return size * 0.5 * (absf(cos(yaw)) + absf(sin(yaw)))







func _fits(c: Vector2, s: Site, placed: Array, gate: float, p: Vector2, reach: float, 
		size: float, in_ring: bool, tor: Array[int]) -> bool:
	var d: = p.distance_to(c)
	if d + reach > s.keep - 1.0:
		return false
	if not in_ring and d - reach < WALL_OUT + 0.6:
		return false
	var dir_g: = Vector2(sin(gate), cos(gate))
	if (p - c).normalized().dot(dir_g) > cos(0.42) and d - reach < SIGN_R + 4.0:
		return false
	if s.house.grow(reach + 1.4).has_point(p):
		return false
	for k in placed.size():
		var q: Array = placed[k]
		var qd: = (q[0] as Vector2).distance_to(p)
		if tor.has(k):
			if qd < (float(q[1]) + size) * PILE_DEEP:
				return false
		elif qd < reach + _reach(float(q[1]), float(q[2])) + 0.35:
			return false
	return true



func _block(c: Vector2, s: Site, placed: Array, gate: float, at: Vector2, size: float, 
		tall: float, yaw: float, broken: bool, tor: Array[int]) -> int:
	if not _fits(c, s, placed, gate, at, _reach(size, yaw), size, false, tor):
		return -1
	placed.append([at, size, yaw, size * tall, broken])
	tor.append(placed.size() - 1)
	return placed.size() - 1





func _against(c: Vector2, s: Site, placed: Array, gate: float, rng: RandomNumberGenerator, 
		tor: Array[int], toward: Vector2, spread: float, sz: Vector2, tall: Vector2, 
		slab: float) -> void :
	for attempt in 10:
		var k: int = tor[rng.randi() % tor.size()]
		var q: Array = placed[k]
		var qp: Vector2 = q[0]
		var size: = rng.randf_range(sz.x, sz.y)
		var base: = toward.angle() if toward != Vector2.ZERO else (qp - c).angle()
		var ang: = base + rng.randf_range( - spread, spread)
		var p: = qp + Vector2.from_angle(ang) * (float(q[1]) + size) * PILE_SET
		if _block(c, s, placed, gate, p, size, rng.randf_range(tall.x, tall.y), 
				rng.randf() * TAU, rng.randf() < slab, tor) >= 0:
			return






func _stone(c: Vector2, s: Site, placed: Array, gate: float, rng: RandomNumberGenerator, 
		ang: float, spread: float, r: Vector2, sz: Vector2, tall: Vector2, slab: float, 
		in_ring: bool) -> void :
	var none: Array[int] = []
	for attempt in 8:
		var th: = ang + rng.randf_range( - spread, spread)
		var d: = rng.randf_range(r.x, r.y)
		var size: = rng.randf_range(sz.x, sz.y)
		var yaw: = rng.randf() * TAU
		var height: = size * rng.randf_range(tall.x, tall.y)
		var broken: = rng.randf() < slab
		var p: = c + Vector2.from_angle(th) * d
		if not _fits(c, s, placed, gate, p, _reach(size, yaw), size, in_ring, none):
			continue
		placed.append([p, size, yaw, height, broken])
		return








func patch_map(v: VillagePlan) -> void :
	if v.map_bytes.is_empty() or v.map_px <= 0:
		return

	var bytes: = v.map_bytes
	var m: = v.half * 2.0 / float(v.map_px)
	for s in sites:
		if s.kind == Kind.TOWN or s.kind == Kind.STREET:
			continue
		var r: = s.keep - PLAIN_IN

		var yards: Array[Rect2] = []
		for q: Rect2 in [s.house.grow(YARD), s.barn.grow(YARD), s.yard.grow(1.5), 
				s.garden.grow(1.5)]:
			if q.size.x > YARD * 2.0 + 0.01:
				yards.append(q)
		var box: = Rect2(s.at - Vector2(r, r), Vector2(r, r) * 2.0)
		for q in yards:
			box = box.merge(q)
		box = box.grow(HEADLAND + m)
		var ix0: = clampi(int(floor((box.position.x + v.half) / m)), 0, v.map_px - 1)
		var ix1: = clampi(int(ceil((box.end.x + v.half) / m)), 0, v.map_px - 1)
		var iz0: = clampi(int(floor((box.position.y + v.half) / m)), 0, v.map_px - 1)
		var iz1: = clampi(int(ceil((box.end.y + v.half) / m)), 0, v.map_px - 1)
		for iz in range(iz0, iz1 + 1):
			var wz: = - v.half + (float(iz) + 0.5) * m
			for ix in range(ix0, ix1 + 1):
				var q: = Vector2( - v.half + (float(ix) + 0.5) * m, wz)
				var d: = q.distance_to(s.at) - r
				for yq in yards:
					d = minf(d, _rect_gap(yq, q))
				var i: = (iz * v.map_px + ix) * 4

				if FarmPlan.kind_of(bytes, i) == FarmPlan.Kind.HEDGE:
					continue
				if FarmPlan.old_field_edge:
					if bytes[i] == FarmPlan.Kind.HEDGE:
						continue
					if d < 0.0:
						bytes[i] = FarmPlan.Kind.NONE
						bytes[i + 3] = 0
					elif bytes[i] != FarmPlan.Kind.NONE:
						bytes[i + 3] = mini(int(bytes[i + 3]), int(d * 4.0))
					continue


				bytes[i + 3] = mini(int(bytes[i + 3]), FarmPlan.enc_edge(d))
	v.map_bytes = bytes

	if v.no_textures:
		return
	var img: = Image.create_from_data(v.map_px, v.map_px, false, Image.FORMAT_RGBA8, bytes)
	v.texture = ImageTexture.create_from_image(img)
