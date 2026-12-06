class_name DesertRiver
extends RefCounted






















static var on: = false

const WORD: = "DESERT RIVER"

static var never: = UserArgs.args.has("--nodesertriver")



static func sync(cfg) -> void :
	on = cfg != null and bool(cfg.get("desert_river")) and bool(cfg.get("desert_map"))



static func offered() -> bool:
	return not never and DesertMap.offered()



static func asked() -> bool:
	return UserArgs.args.has("--campaignstart=desertriver")




enum Kind{RING, CITY, ARM}

const DICE: = 54759

const STEP: = 3.2


const RING_GAP: = 76.0
const RING_WOB: = Vector3(8.0, 4.5, 2.2)


const RING_HW: = 8.6
const CITY_HW: = 6.4
const ARM_HW: = Vector2(8.4, 11.4)

const ARM_OUT: = 150.0

const TOWN_KEEP: = 110.0
const RAIL_KEEP: = 280.0
const CORNER_KEEP: = 240.0
const ARM_APART: = 150.0

const AVOID_MOUTH: = 0.7


const LINKS_PER_ARM: = 2
const LINK_REACH: = 700.0
const LINK_APART: = 300.0

const JUNCTION_KEEP: = 62.0
const CROSS_APART: = 40.0


const APPROACH: = 12.0
const BLEND: = 44.0

const ROAD_KEEP: = 12.0


const BEND_MAX: = 0.28



class Course:
	var kind: = 0
	var pts: = PackedVector2Array()
	var hw: = PackedFloat32Array()

	var closed: = false

	var from: = -1
	var into: = -1

	func dir_at(i: int) -> Vector2:
		var m: = pts.size()
		var a: Vector2
		var b: Vector2
		if closed:
			a = pts[posmod(i - 1, m - 1)]
			b = pts[posmod(i + 1, m - 1)]
		else:
			a = pts[maxi(i - 1, 0)]
			b = pts[mini(i + 1, m - 1)]
		var d: = b - a
		return d.normalized() if d.length() > 0.0001 else Vector2(1, 0)



class Waters:
	var courses: Array[Course] = []

	var crossings: Array[Dictionary] = []

	var junctions: = PackedVector2Array()
	var city: = Vector2.ZERO
	var city_r: = 0.0
	var _cell: = 64.0
	var _buckets: = {}
	var _max_hw: = 0.0


	const FAR: = 160.0
	var _ccell: = 32.0
	var _corg: = Vector2.ZERO
	var _cw: = 0
	var _ch: = 0
	var _coarse: = PackedFloat32Array()


	func index() -> void :
		_buckets.clear()
		_max_hw = 0.0
		_index_coarse()
		for ci in courses.size():
			var c: = courses[ci]
			for i in range(1, c.pts.size()):
				var a: = c.pts[i - 1]
				var b: = c.pts[i]
				var h: = maxf(c.hw[i - 1], c.hw[i])
				_max_hw = maxf(_max_hw, h)
				var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(h, h)
				var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(h, h)
				for gy in range(int(floor(lo.y / _cell)), int(floor(hi.y / _cell)) + 1):
					for gx in range(int(floor(lo.x / _cell)), int(floor(hi.x / _cell)) + 1):
						var k: = Vector2i(gx, gy)
						if not _buckets.has(k):
							_buckets[k] = []

						(_buckets[k] as Array).append(ci * 100000 + i)

	func _index_coarse() -> void :
		var box: = Rect2()
		var first: = true
		for c in courses:
			for q in c.pts:
				if first:
					box = Rect2(q, Vector2.ZERO)
					first = false
				else:
					box = box.expand(q)
		box = box.grow(FAR + _ccell)
		_corg = box.position
		_cw = int(ceil(box.size.x / _ccell)) + 1
		_ch = int(ceil(box.size.y / _ccell)) + 1
		_coarse = PackedFloat32Array()
		_coarse.resize(_cw * _ch)
		_coarse.fill(FAR)
		var reach: = int(ceil(FAR / _ccell))
		for c in courses:
			var m: = c.pts.size()
			for i in range(0, m, 4) + ([m - 1] if (m - 1) % 4 != 0 else []):
				var q: = c.pts[i]
				var gx0: = int(floor((q.x - _corg.x) / _ccell))
				var gy0: = int(floor((q.y - _corg.y) / _ccell))
				for gy in range(maxi(gy0 - reach, 0), mini(gy0 + reach + 1, _ch)):
					for gx in range(maxi(gx0 - reach, 0), mini(gx0 + reach + 1, _cw)):
						var k: = gy * _cw + gx
						var d: = q.distance_to(_corg + Vector2((float(gx) + 0.5) * _ccell, (float(gy) + 0.5) * _ccell))
						if d < _coarse[k]:
							_coarse[k] = d


	func edge_d(p: Vector2, reach: = 120.0) -> float:


		var gx: = int(floor((p.x - _corg.x) / _ccell))
		var gy: = int(floor((p.y - _corg.y) / _ccell))
		if gx < 0 or gy < 0 or gx >= _cw or gy >= _ch:
			return reach
		var lb: = _coarse[gy * _cw + gx]
		if lb >= FAR or lb - _ccell * 0.7072 - STEP * 2.0 - _max_hw >= reach:
			return reach
		var best: = reach
		var r: = reach + _max_hw
		for by in range(int(floor((p.y - r) / _cell)), int(floor((p.y + r) / _cell)) + 1):
			for bx in range(int(floor((p.x - r) / _cell)), int(floor((p.x + r) / _cell)) + 1):
				var segs = _buckets.get(Vector2i(bx, by))
				if segs == null:
					continue
				for code: int in segs:
					var c: = courses[code / 100000]
					var i: = code % 100000
					var a: = c.pts[i - 1]
					var b: = c.pts[i]
					var ab: = b - a
					var t: = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-06), 0.0, 1.0)
					var d: = p.distance_to(a + ab * t) - lerpf(c.hw[i - 1], c.hw[i], t)
					best = minf(best, d)
		return best


	func clear(p: Vector2, pad: float) -> bool:
		return edge_d(p, pad + 1.0) >= pad


	func circle_clear(c: Vector2, r: float, pad: float) -> bool:
		return edge_d(c, r + pad + 1.0) >= r + pad



	func rect_clear(r: Rect2, pad: float) -> bool:
		var c: = r.get_center()
		var hd: = r.size.length() * 0.5
		if edge_d(c, hd + pad + 1.0) >= hd + pad:
			return true
		var pts: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), c, 
			Vector2(c.x, r.position.y), Vector2(c.x, r.end.y), Vector2(r.position.x, c.y), Vector2(r.end.x, c.y)]
		for q: Vector2 in pts:
			if edge_d(q, pad + 1.0) < pad:
				return false

		for code in _codes_near(c, hd + pad):
			var cc: = courses[code / 100000]
			var i: = code % 100000
			var a: = cc.pts[i - 1]
			var b: = cc.pts[i]
			var g: = r.grow(pad + maxf(cc.hw[i - 1], cc.hw[i]))
			if g.has_point(a) or g.has_point(b) or g.has_point((a + b) * 0.5):
				return false
		return true

	func _codes_near(p: Vector2, reach: float) -> Array[int]:
		var out: Array[int] = []
		var r: = reach + _max_hw
		var seen: = {}
		for gy in range(int(floor((p.y - r) / _cell)), int(floor((p.y + r) / _cell)) + 1):
			for gx in range(int(floor((p.x - r) / _cell)), int(floor((p.x + r) / _cell)) + 1):
				var segs = _buckets.get(Vector2i(gx, gy))
				if segs == null:
					continue
				for code: int in segs:
					if not seen.has(code):
						seen[code] = true
						out.append(code)
		return out


	func line_clear(a: Vector2, b: Vector2, pad: float) -> bool:
		var n: = maxi(2, int(a.distance_to(b) / 3.0) + 1)
		for k in n:
			if edge_d(a.lerp(b, float(k) / float(n - 1)), pad + 1.0) < pad:
				return false
		return true


	func localized(origin: Vector2) -> Waters:
		var w: = Waters.new()
		for c in courses:
			var k: = Course.new()
			k.kind = c.kind
			k.closed = c.closed
			k.from = c.from
			k.into = c.into
			k.hw = c.hw.duplicate()
			for q in c.pts:
				k.pts.append(q - origin)
			w.courses.append(k)
		for x: Dictionary in crossings:
			var y: = x.duplicate()
			y.at = (x.at as Vector2) - origin
			w.crossings.append(y)
		for q in junctions:
			w.junctions.append(q - origin)
		w.city = city - origin
		w.city_r = city_r
		w.index()
		return w


	func local(origin: Vector2) -> Array:
		var out: Array = []
		for c in courses:
			var p: = PackedVector2Array()
			for q in c.pts:
				p.append(q - origin)
			out.append([p, c.hw.duplicate(), c.kind, c.closed, c.from, c.into])
		return out


	func crossings_local(origin: Vector2) -> Array:
		var out: Array = []
		for x: Dictionary in crossings:
			out.append([(x.at as Vector2) - origin, x.dir])
		return out

	func summary() -> String:
		var per: = {}
		for x: Dictionary in crossings:
			per[int(x.course)] = int(per.get(int(x.course), 0)) + 1
		var s: = ""
		for ci in courses.size():
			var c: = courses[ci]
			s += " %s %.0f m (%d crossings)" % [["ring", "city", "arm"][c.kind], float(c.pts.size() - 1) * STEP, 
				int(per.get(ci, 0))]
		return "[desertriver] %d courses:%s, %d crossings, %d junctions" % [courses.size(), s, crossings.size(), 
			junctions.size()]





static func lay(front, nat) -> Waters:
	var net: = Waters.new()
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(front.seed) ^ DICE
	var ci: int = OneMapFront.centre_sector(front)
	net.city = front.centre_of(ci)
	net.city_r = CityPlan.radius_for(OneMapFront.half())
	var ring: = _ring(net.city, net.city_r, rng)
	net.courses.append(ring)
	var through: = _through(front, ci, net, ring, rng)
	if through != null:
		net.courses.append(through)
	var towns: Array = []
	for i: int in front.towns():
		if front.is_city(i):
			continue
		var r: = 64.0
		if nat != null:
			r = float(nat.town_of(i).get("radius", 64.0))
		towns.append([front.centre_of(i), r])
	var mr: Rect2 = OneMapFront.map_rect(front)
	var lines: Array = nat.roads if nat != null else front.roads

	var avoid: Array = []
	if through != null:
		avoid.append((through.pts[0] - net.city).angle())
		avoid.append((through.pts[through.pts.size() - 1] - net.city).angle())
	for arm in _arms(net, ring, towns, front.depots, lines, mr, avoid, rng):
		net.courses.append(arm)
	for k in net.courses.size():
		var c: = net.courses[k]
		if c.from == 0:
			net.junctions.append(c.pts[0])
		if c.into == 0:
			net.junctions.append(c.pts[c.pts.size() - 1])
	net.index()
	if nat != null:
		_fit_roads(front, nat, net)
		_link_arms(front, nat, net)
	return net



static func _ring(city: Vector2, city_r: float, rng: RandomNumberGenerator) -> Course:
	var c: = Course.new()
	c.kind = Kind.RING
	c.closed = true
	var r0: = city_r + RING_GAP
	var ph: = [rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU]
	var am: = [rng.randf_range(RING_WOB.x * 0.7, RING_WOB.x), rng.randf_range(RING_WOB.y * 0.6, RING_WOB.y), 
		rng.randf_range(RING_WOB.z * 0.6, RING_WOB.z)]
	var n: = int(round(TAU * r0 / STEP))
	for i in n + 1:
		var a: = TAU * float(i % n) / float(n)
		var rr: float = r0 + am[0] * sin(2.0 * a + ph[0]) + am[1] * sin(3.0 * a + ph[1]) + am[2] * sin(5.0 * a + ph[2])
		c.pts.append(city + Vector2.from_angle(a) * rr)
		c.hw.append(RING_HW * (1.0 + 0.06 * sin(3.0 * a + ph[1] + 1.3)))
	return c



static func _ring_at(ring: Course, city: Vector2, a: float) -> int:
	var best: = 0
	var bd: = INF
	for i in ring.pts.size() - 1:
		var d: = absf(angle_difference((ring.pts[i] - city).angle(), a))
		if d < bd:
			bd = d
			best = i
	return best







static func _through(front, ci: int, net: Waters, ring: Course, rng: RandomNumberGenerator) -> Course:
	var cp: = CityPlan.new()
	cp.half = OneMapFront.half()
	cp._rng.seed = int(front.sectors[ci].seed) ^ 334446
	cp._front = true
	cp._front_park = true
	cp.spread = false
	cp._lay_village()
	var main: VillagePlan.Street = null
	var cross: VillagePlan.Street = null
	for s in cp.streets:
		if not s.main:
			continue
		if main == null:
			main = s
		elif cross == null:
			cross = s
	if main == null or cross == null:
		return null
	var along: VillagePlan.Street = main if rng.randf() < 0.5 else cross
	var ax: = along.axis
	var offs: Array = []
	for s in cp.streets:
		if s.axis == ax and absf(s.at) < cp.radius:
			offs.append(s.at)
	offs.sort()
	var sq: Vector2 = cp.square_at
	var side: = - signf((sq.y if ax == 0 else sq.x) - along.at)
	if side == 0.0:
		side = 1.0
	var gap: = INF
	for i in range(offs.size() - 1):
		var mid: = (float(offs[i]) + float(offs[i + 1])) * 0.5
		if signf(mid - along.at) != side:
			continue
		if absf(mid - along.at) < absf(gap - along.at):
			gap = mid
	if gap == INF:
		return null
	var u: = Vector2(1, 0) if ax == 0 else Vector2(0, 1)
	var v: = Vector2(0, 1) if ax == 0 else Vector2(1, 0)
	var r: = cp.radius


	var ph: = rng.randf() * TAU
	var fine: = PackedVector2Array()
	var edge: = sqrt(maxf(r * r - gap * gap, 0.0)) + 10.0
	var bend: = deg_to_rad(rng.randf_range(32.0, 46.0))
	var steps: = 90
	for k in steps + 1:
		var t: = lerpf( - edge, edge, float(k) / float(steps))
		fine.append(u * t + v * (gap + sin(t / edge * PI + ph) * 2.6))

	var out_dir: = [ - u * cos(bend) + v * side * sin(bend), u * cos(bend) + v * side * sin(bend)]
	var ends: Array = []
	for e in 2:
		var p0: Vector2 = fine[0] if e == 0 else fine[fine.size() - 1]
		var d0: Vector2 = - u if e == 0 else u
		var want: Vector2 = out_dir[e]

		var seg: = PackedVector2Array()
		var p: = p0
		var d: = d0
		for k in 60:
			d = d.slerp(want, 0.12).normalized()
			p += d * 4.0
			seg.append(p)
			if p.length() >= _ring_r(ring, net.city, p.angle()):
				break
		ends.append(seg)
	var all: = PackedVector2Array()
	var head: PackedVector2Array = ends[0]
	for k in range(head.size() - 1, -1, -1):
		all.append(head[k])
	all.append_array(fine)
	all.append_array(ends[1])

	var c: = Course.new()
	c.kind = Kind.CITY
	var raw: = PackedVector2Array()
	var i0: = _ring_at(ring, net.city, all[0].angle())
	var i1: = _ring_at(ring, net.city, all[all.size() - 1].angle())
	raw.append(ring.pts[i0])
	for q in all:
		var w: = net.city + q
		if q.length() < _ring_r(ring, net.city, q.angle()) - 2.0:
			raw.append(w)
	raw.append(ring.pts[i1])
	c.pts = _resample(_chaikin(raw, 2), STEP)
	for i in c.pts.size():
		c.hw.append(CITY_HW)
	c.from = 0
	c.into = 0
	return c



static func _ring_r(ring: Course, city: Vector2, a: float) -> float:
	return (ring.pts[_ring_at(ring, city, a)] - city).length()





static func _arms(net: Waters, ring: Course, towns: Array, depots: Array, lines: Array, mr: Rect2, 
		avoid: Array, rng: RandomNumberGenerator) -> Array:
	var roads: = _Segs.new(lines)
	var best_set: Array = []
	var best_cost: = INF
	var phi0: = rng.randf() * PI * 0.5
	for pi in 18:
		var phi: = phi0 + deg_to_rad(float(pi) * 5.0)
		var cost: = 0.0
		var set: Array = []
		for k in 4:
			var bc: = INF
			var ba: = 0.0
			for j in range(-6, 7):
				var a: = phi + PI * 0.5 * float(k) + deg_to_rad(float(j) * 4.0)
				var c: = _ray_cost(net.city, a, towns, depots, roads, mr, avoid) + absf(float(j)) * 0.35
				if c < bc:
					bc = c
					ba = a
			cost += bc
			set.append(ba)
		if cost < best_cost:
			best_cost = cost
			best_set = set
	var out: Array = []
	for k in best_set.size():
		var a: float = best_set[k]
		var i0: = _ring_at(ring, net.city, a)
		var p0: = ring.pts[i0]
		var exit: = _edge_hit(net.city, Vector2.from_angle(a), mr)
		var path: = _wander(p0, exit, mr, towns, depots, out, rng)
		var c: = Course.new()
		c.kind = Kind.ARM
		var inward: = k % 2 == 0
		var m: = path.size()
		for i in m:
			var f: = float(i) / float(maxi(m - 1, 1))
			c.hw.append(lerpf(ARM_HW.x, ARM_HW.y, f * f * (3.0 - 2.0 * f)))
		c.pts = path
		if inward:
			c.pts.reverse()
			c.hw.reverse()
			c.into = 0
		else:
			c.from = 0
		out.append(c)
	return out



class _Segs:
	var lines: Array = []
	var cell: = 64.0
	var b: = {}

	func _init(l: Array) -> void :
		lines = l
		for li in lines.size():
			var line: PackedVector2Array = lines[li]
			for i in range(1, line.size()):
				var a: = line[i - 1]
				var c: = line[i]
				var lo: = Vector2(minf(a.x, c.x), minf(a.y, c.y))
				var hi: = Vector2(maxf(a.x, c.x), maxf(a.y, c.y))
				for gy in range(int(floor(lo.y / cell)), int(floor(hi.y / cell)) + 1):
					for gx in range(int(floor(lo.x / cell)), int(floor(hi.x / cell)) + 1):
						var k: = Vector2i(gx, gy)
						if not b.has(k):
							b[k] = []
						(b[k] as Array).append(li * 100000 + i)


	func near(p: Vector2, r: float) -> Array:
		var best: = INF
		var bd: = Vector2.ZERO
		for gy in range(int(floor((p.y - r) / cell)), int(floor((p.y + r) / cell)) + 1):
			for gx in range(int(floor((p.x - r) / cell)), int(floor((p.x + r) / cell)) + 1):
				var segs = b.get(Vector2i(gx, gy))
				if segs == null:
					continue
				for code: int in segs:
					var line: PackedVector2Array = lines[code / 100000]
					var i: = code % 100000
					var q: = Geometry2D.get_closest_point_to_segment(p, line[i - 1], line[i])
					var d: = q.distance_to(p)
					if d < best:
						best = d
						bd = (line[i] - line[i - 1]).normalized()
		return [best, bd]



static func _ray_cost(city: Vector2, a: float, towns: Array, depots: Array, roads: _Segs, mr: Rect2, 
		avoid: Array) -> float:
	var dir: = Vector2.from_angle(a)
	var end: = _edge_hit(city, dir, mr)
	var len: = city.distance_to(end)
	var cost: = 0.0
	for b: float in avoid:
		var off: = absf(angle_difference(a, b))
		if off < AVOID_MOUTH:
			cost += (AVOID_MOUTH - off) * 40.0
	var s: = 280.0
	while s < len:
		var p: = city + dir * s
		for t: Array in towns:
			var d: float = p.distance_to(t[0]) - float(t[1])
			if d < TOWN_KEEP + 40.0:
				cost += (TOWN_KEEP + 40.0 - d) / 12.0
		for rp: Vector2 in depots:
			var d2: = p.distance_to(rp)
			if d2 < RAIL_KEEP + 40.0:
				cost += (RAIL_KEEP + 40.0 - d2) / 16.0
		var nr: Array = roads.near(p, 30.0)
		if float(nr[0]) < 30.0:
			var par: = absf((nr[1] as Vector2).dot(dir))
			if par > 0.75:
				cost += (par - 0.75) * 8.0
		s += 20.0

	var cx: = minf(absf(end.x - mr.position.x), absf(end.x - mr.end.x))
	var cy: = minf(absf(end.y - mr.position.y), absf(end.y - mr.end.y))
	if maxf(cx, cy) < CORNER_KEEP:
		cost += (CORNER_KEEP - maxf(cx, cy)) / 6.0
	return cost



static func _edge_hit(from: Vector2, dir: Vector2, mr: Rect2) -> Vector2:
	var t: = INF
	if absf(dir.x) > 0.0001:
		t = minf(t, ((mr.end.x if dir.x > 0.0 else mr.position.x) - from.x) / dir.x)
	if absf(dir.y) > 0.0001:
		t = minf(t, ((mr.end.y if dir.y > 0.0 else mr.position.y) - from.y) / dir.y)
	return from + dir * t





static func _wander(a: Vector2, exit: Vector2, mr: Rect2, towns: Array, depots: Array, laid: Array, 
		rng: RandomNumberGenerator) -> PackedVector2Array:
	var out_n: = Vector2.ZERO
	if absf(exit.x - mr.position.x) < 1.0:
		out_n = Vector2(-1, 0)
	elif absf(exit.x - mr.end.x) < 1.0:
		out_n = Vector2(1, 0)
	elif absf(exit.y - mr.position.y) < 1.0:
		out_n = Vector2(0, -1)
	else:
		out_n = Vector2(0, 1)
	var d: = exit - a
	var len: = d.length()
	var n: = Vector2( - d.y, d.x) / maxf(len, 1.0)
	var best: = PackedVector2Array()
	var best_c: = INF
	for attempt in 14:
		var amp: = minf(len * 0.13, 120.0)
		var ph: = [rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU]
		var gn: = [rng.randf_range(-1.0, 1.0) * amp, rng.randf_range(-1.0, 1.0) * amp * 0.5, 
			rng.randf_range(-1.0, 1.0) * amp * 0.26]
		var fine: = PackedVector2Array()
		var steps: = maxi(40, int(len / 4.0))
		for k in steps + 1:
			var t: = float(k) / float(steps)
			var bow: = 0.0
			for o in 3:
				bow += sin(t * PI * float(o + 1) + ph[o]) * gn[o]
			bow *= smoothstep(0.0, 0.22, t) * (1.0 - smoothstep(0.86, 1.0, t))
			fine.append(a + d * t + n * bow)
		fine.append(exit + out_n * ARM_OUT * 0.5)
		fine.append(exit + out_n * ARM_OUT)
		var c: = 0.0
		for q in fine:
			for tt: Array in towns:
				var dd: float = q.distance_to(tt[0]) - float(tt[1])
				if dd < TOWN_KEEP:
					c += (TOWN_KEEP - dd) * 4.0
			for rp: Vector2 in depots:
				var d2: = q.distance_to(rp)
				if d2 < RAIL_KEEP:
					c += RAIL_KEEP - d2
			for other: Course in laid:
				var o2: = INF
				for k2 in range(0, other.pts.size(), 6):
					o2 = minf(o2, q.distance_to(other.pts[k2]))
				if o2 < ARM_APART and q.distance_to(a) > ARM_APART:
					c += (ARM_APART - o2) * 2.0
		if c < best_c:
			best_c = c
			best = fine
	return _resample(best, STEP)










static func _fit_roads(front, nat, net: Waters) -> void :
	net.crossings.clear()
	for ri in nat.roads.size():
		var line: PackedVector2Array = nat.roads[ri]
		var coarse: PackedVector2Array = front.roads[ri] if ri < front.roads.size() else line
		var fitted_any: = false
		var skip: Array = []
		for _pass in 10:
			var x: = _first_unfitted(line, net, ri, skip)
			if x.is_empty():
				break
			var site: = _site_for(net, int(x.course), int(x.seg), x.at)
			var fitted: = PackedVector2Array() if site.is_empty()\
			else _square_coarse(coarse, _coarse_seg(coarse, int(x.road_seg)), site, net)
			if fitted.is_empty():


				push_warning("[desertriver] road %d meets course %d at (%.0f, %.0f) with no reach to carry a bridge"
					%[ri, int(x.course), (x.at as Vector2).x, (x.at as Vector2).y])
				skip.append(x.at)
				continue
			coarse = fitted
			line = FrontNature.smooth(coarse, FrontNature.ROAD_STEP)
			fitted_any = true
			net.crossings.append({"at": site.at, "dir": site.dir, "course": site.course, "road": ri, 
				"hw": site.hw})





		if not fitted_any:
			continue
		nat.roads[ri] = line
		if ri < front.roads.size():
			front.roads[ri] = coarse
	nat._road_rects.clear()
	for line: PackedVector2Array in nat.roads:
		var r: = Rect2(line[0], Vector2.ZERO)
		for q in line:
			r = r.expand(q)
		nat._road_rects.append(r)






static func _link_arms(front, nat, net: Waters) -> void :
	var road_pts: = PackedVector2Array()
	for line: PackedVector2Array in nat.roads:
		road_pts.append_array(line)
	for ci in net.courses.size():
		if net.courses[ci].kind != Kind.ARM:
			continue
		for _k in LINKS_PER_ARM:
			var have: = 0
			for x: Dictionary in net.crossings:
				if int(x.course) == ci:
					have += 1
			if have >= LINKS_PER_ARM or not _link_over(front, nat, net, ci, road_pts):
				break
			road_pts.append_array(nat.roads[nat.roads.size() - 1])




static func _link_over(front, nat, net: Waters, ci: int, road_pts: PackedVector2Array, edge: = 60.0) -> bool:
	var c: = net.courses[ci]
	var m: = c.pts.size()
	var mr: Rect2 = OneMapFront.map_rect(front)
	var best: Dictionary = {}
	var best_cost: = INF
	var tried: = {}
	for s in range(int(m * 0.22), int(m * 0.82), 12):
		if not mr.grow( - edge).has_point(c.pts[s]):
			continue
		var site: = _site_for(net, ci, s, c.pts[s])
		if site.is_empty() or tried.has(int(site.station)):
			continue
		tried[int(site.station)] = true
		var p: Vector2 = site.at
		var far: = true
		for x: Dictionary in net.crossings:
			if int(x.course) == ci and (x.at as Vector2).distance_to(p) < LINK_APART:
				far = false
				break
		if not far:
			continue
		var acr: Vector2 = (site.dir as Vector2).orthogonal()
		var half: = float(site.hw) + WaterNet.BANK_WOB + WaterNet.BANK_RUN + 0.7 + Bridge.ABUT_LEN + Bridge.RAMP_LEN
		var ends: Array = []
		var cost: = 0.0
		for sgn in [-1.0, 1.0]:
			var e: Vector2 = p + acr * (half + APPROACH) * sgn
			var join: = _nearest_join(road_pts, net, e, acr * sgn)
			if join.is_empty():
				ends.clear()
				break
			ends.append([e, join])
			cost += float(join.d)
		if ends.size() < 2:
			continue
		if cost < best_cost:
			best_cost = cost
			best = {"site": site, "ends": ends, "acr": acr}
	if best.is_empty():
		return false
	var site: Dictionary = best.site
	var acr: Vector2 = best.acr
	var e0: Array = best.ends[0]
	var e1: Array = best.ends[1]


	var a_end: Vector2 = e0[0]
	var b_end: Vector2 = e1[0]
	var coarse: = PackedVector2Array([(e0[1] as Dictionary).at])
	for q: Vector2 in [a_end - acr * 8.0, a_end, (site.at as Vector2), b_end, b_end + acr * 8.0]:
		if coarse[coarse.size() - 1].distance_to(q) > 2.0:
			coarse.append(q)
	if coarse[coarse.size() - 1].distance_to((e1[1] as Dictionary).at) > 2.0:
		coarse.append((e1[1] as Dictionary).at)
	var line: = FrontNature.smooth(coarse, FrontNature.ROAD_STEP)
	var ri: int = nat.roads.size()
	nat.roads.append(line)
	front.roads.append(coarse)
	var r: = Rect2(line[0], Vector2.ZERO)
	for q in line:
		r = r.expand(q)
	nat._road_rects.append(r)
	net.crossings.append({"at": site.at, "dir": site.dir, "course": ci, "road": ri, "hw": site.hw, "link": true})
	return true




static func _nearest_join(road_pts: PackedVector2Array, net: Waters, e: Vector2, out: Vector2) -> Dictionary:

	var cand: Array = []
	for q in road_pts:
		var d: = q.distance_to(e)
		if d >= LINK_REACH or d < 6.0:
			continue

		if (q - e).dot(out) < - d * 0.3:
			continue
		cand.append(Vector3(q.x, q.y, d))
	cand.sort_custom( func(a: Vector3, b: Vector3) -> bool: return a.z < b.z)
	for v: Vector3 in cand:
		var q: = Vector2(v.x, v.y)
		if net.clear(q, ROAD_KEEP) and net.line_clear(e, q, ROAD_KEEP * 0.6):
			return {"at": q, "d": v.z}
	return {}




static func _first_unfitted(line: PackedVector2Array, net: Waters, ri: int, skip: Array) -> Dictionary:
	for i in range(1, line.size()):
		var a: = line[i - 1]
		var b: = line[i]
		for code in net._codes_near((a + b) * 0.5, a.distance_to(b) * 0.5 + 4.0):
			var c: = net.courses[code / 100000]
			var j: = code % 100000
			var x = Geometry2D.segment_intersects_segment(a, b, c.pts[j - 1], c.pts[j])
			if x == null:
				continue

			if (x as Vector2).distance_to(net.city) < net.city_r + 14.0:
				continue
			var done: = false
			for k: Dictionary in net.crossings:
				if int(k.road) == ri and (k.at as Vector2).distance_to(x) < 8.0:
					done = true
					break
			for q: Vector2 in skip:
				if q.distance_to(x) < 8.0:
					done = true
			if done:
				continue
			return {"course": code / 100000, "seg": j, "at": x, "road_seg": i}
	return {}




static func _site_for(net: Waters, ci: int, j: int, at: Vector2) -> Dictionary:
	var c: = net.courses[ci]
	var m: = c.pts.size()
	for step in 30:
		for sgn in ([1] if step == 0 else [-1, 1]):
			var s: int = j + step * int(sgn)
			if c.closed:
				s = posmod(s, m - 1)
			elif s < 3 or s > m - 4:
				continue
			var p: = c.pts[s]
			if p.distance_to(net.city) < net.city_r + 14.0 and c.kind == Kind.CITY:
				continue
			var bend: = absf(c.dir_at(s - 3).angle_to(c.dir_at(s + 3)))
			if bend > BEND_MAX:
				continue
			var near_j: = false
			for q in net.junctions:
				if q.distance_to(p) < JUNCTION_KEEP + c.hw[s]:
					near_j = true
					break
			if near_j:
				continue
			var taken: = false
			for k: Dictionary in net.crossings:
				if (k.at as Vector2).distance_to(p) < CROSS_APART:
					taken = true
					break
			if taken:
				continue

			var dir: = c.dir_at(s)
			var acr: = dir.orthogonal()
			var reach: = c.hw[s] + WaterNet.BANK_WOB + WaterNet.BANK_RUN + 0.7 + Bridge.ABUT_LEN + Bridge.RAMP_LEN\
			+ APPROACH
			var runs: = 0
			var was: = false
			var t: = - reach
			while t <= reach:
				var wet: = net.edge_d(p + acr * t, 4.0) < 0.5
				if wet and not was:
					runs += 1
				was = wet
				t += 1.5
			if runs != 1:
				continue
			return {"at": p, "dir": dir, "course": ci, "hw": c.hw[s], "station": s}
	return {}




static func _coarse_seg(coarse: PackedVector2Array, fine_seg: int) -> int:
	var acc: = 0
	for k in range(1, coarse.size()):
		var n: = maxi(1, int(ceil(coarse[k - 1].distance_to(coarse[k]) / FrontNature.ROAD_STEP)))
		if fine_seg <= acc + n:
			return k
		acc += n
	return coarse.size() - 1







static func _square_coarse(coarse: PackedVector2Array, seg: int, site: Dictionary, net: Waters) -> PackedVector2Array:
	var p: Vector2 = site.at
	var acr: Vector2 = (site.dir as Vector2).orthogonal()
	if acr.dot(coarse[seg] - coarse[seg - 1]) < 0.0:
		acr = - acr
	var half: = float(site.hw) + WaterNet.BANK_WOB + WaterNet.BANK_RUN + 0.7 + Bridge.ABUT_LEN + Bridge.RAMP_LEN
	var s: = half + APPROACH
	var ia: = seg - 1
	while ia > 0 and coarse[ia].distance_to(p) < s + BLEND:
		ia -= 1
	var ib: = seg
	while ib < coarse.size() - 1 and coarse[ib].distance_to(p) < s + BLEND:
		ib += 1
	var out: = PackedVector2Array()
	for k in ia + 1:
		out.append(coarse[k])
	for t: float in [ - s - 8.0, - s, 0.0, s, s + 8.0]:
		var q: = p + acr * t

		if out[out.size() - 1].distance_to(q) > 2.0:
			out.append(q)
	for k in range(ib, coarse.size()):
		if out[out.size() - 1].distance_to(coarse[k]) > 2.0:
			out.append(coarse[k])

	var fine: = FrontNature.smooth(out, FrontNature.ROAD_STEP)
	for k in range(1, fine.size()):
		var m: = (fine[k - 1] + fine[k]) * 0.5
		if m.distance_to(p) <= s + 0.5:
			continue

		if m.distance_to(p) > s + BLEND * 2.0 + 40.0:
			continue
		if not net.clear(m, ROAD_KEEP * 0.6):
			return PackedVector2Array()
	return out




static func _resample(src: PackedVector2Array, step: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	if src.size() < 2:
		return out
	out.append(src[0])
	var carry: = 0.0
	for i in range(1, src.size()):
		var a: Vector2 = src[i - 1]
		var b: Vector2 = src[i]
		var seg: = a.distance_to(b)
		if seg < 1e-05:
			continue
		var t: = step - carry
		while t <= seg:
			out.append(a.lerp(b, t / seg))
			t += step
		carry = fmod(carry + seg, step)
	if out[out.size() - 1].distance_to(src[src.size() - 1]) > step * 0.4:
		out.append(src[src.size() - 1])
	return out


static func _chaikin(pts: PackedVector2Array, rounds: int) -> PackedVector2Array:
	var p: = pts
	for r in rounds:
		if p.size() < 3:
			return p
		var q: = PackedVector2Array([p[0]])
		for k in range(p.size() - 1):
			q.append(p[k].lerp(p[k + 1], 0.25))
			q.append(p[k].lerp(p[k + 1], 0.75))
		q.append(p[p.size() - 1])
		p = q
	return p
