class_name HillSites
extends RefCounted




























const DICE: = 5904357

enum Kind{TEMPLE, CITADEL, CARAVANSERAI, TOMBS, COLONNADE, PALACE, HIGH_PLACE}
const KIND_NAME: = ["temple", "citadel", "caravanserai", "tombs", "colonnade", "palace", "high place"]


const NEED: = [
	Vector3(7.0, 11.0, 2.2), 
	Vector3(13.0, 13.0, 1.5), 
	Vector3(12.0, 12.0, 1.3), 
	Vector3(5.5, 9.0, 4.5), 
	Vector3(5.0, 18.0, 7.0), 
	Vector3(10.0, 10.0, 1.35), 
	Vector3(4.5, 5.5, 2.5), 
]

const MOST: = [
	Vector2(11.0, 21.0), 
	Vector2(25.0, 30.0), 
	Vector2(19.0, 21.0), 
	Vector2(11.0, 30.0), 
	Vector2(9.0, 44.0), 
	Vector2(16.0, 18.0), 
	Vector2(9.0, 13.0), 
]

const MARGIN: = 7.0
const HEAD_PAD: = 4.0

const CELL: = 2.0
const MAX_CELLS: = 160000

const MID_PULL: = 0.035

const GROW_MOST: = Vector2(26.0, 44.0)


const TRACK_W: = 5.0
const SUMMIT_TRACK_W: = 3.6
const PATH_W: = 2.4
const JOIN_MAX: = 340.0
const STEP: = 3.0

static var lay_ms: = 0.0





const VILLAGE_SHARE: = 0.5

const VILLAGE_ROOM: = 27.0
const VILLAGE_DICE: = 7448293
static var no_villages: = UserArgs.args.has("--nohillvillages")


class Site:
	var terrace: = 0
	var kind: = 0
	var seed_v: = 0

	var centre: = Vector2.ZERO
	var half: = Vector2.ZERO

	var face: = Vector2.DOWN

	var y: = 0.0
	var room: = 0.0

	var way: = -1
	var track: = -1


	var village: = false
	var space: = Vector2.ZERO

	func rect() -> Rect2:
		return Rect2(centre - half, half * 2.0)


	func w() -> float:
		return half.y if absf(face.x) > 0.5 else half.x

	func l() -> float:
		return half.x if absf(face.x) > 0.5 else half.y


	func right() -> Vector2:
		return Vector2( - face.y, face.x)


	func at(a: float, b: float) -> Vector2:
		return centre + right() * a + face * b


	func gate() -> Vector2:
		return centre + face * l()

	func copy_less(o: Vector2) -> Site:
		var s: = Site.new()
		s.terrace = terrace
		s.kind = kind
		s.seed_v = seed_v
		s.centre = centre - o
		s.half = half
		s.face = face
		s.y = y
		s.room = room
		s.way = way
		s.track = track
		s.village = village
		s.space = space
		return s


class Track:
	var pts: = PackedVector2Array()

	var widths: = PackedFloat32Array()

	var main: = true
	var terrace: = -1

	func add(p: Vector2, w: float) -> void :
		if not pts.is_empty() and pts[pts.size() - 1].distance_to(p) < 0.5:
			return
		pts.append(p)
		widths.append(w)

	func copy_less(o: Vector2) -> Track:
		var t: = Track.new()
		for q in pts:
			t.pts.append(q - o)
		t.widths = widths.duplicate()
		t.main = main
		t.terrace = terrace
		return t






static func lay(ts: TerraceSet, roads: Array, seed_v: int) -> void :
	var t0: = Time.get_ticks_usec()
	ts.sites.clear()
	ts.tracks.clear()

	if HillRuins.off:
		return



	if GenRuins.no_old_ruins():
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ DICE
	for t in ts.terraces:
		var s: = _site_for(ts, t)
		if s != null:
			s.seed_v = rng.randi()
			ts.sites.append(s)
	_deal(ts, rng)

	_deal_villages(ts, seed_v ^ VILLAGE_DICE)

	var order: Array = ts.sites.duplicate()
	order.sort_custom( func(a: Site, b: Site) -> bool:
		var la: = ts.terraces[a.terrace].level
		var lb: = ts.terraces[b.terrace].level
		return la < lb if la != lb else a.terrace < b.terrace)
	for s: Site in order:
		_roads_to(ts, s, roads, rng)
	lay_ms = float(Time.get_ticks_usec() - t0) * 0.001



static func _site_for(ts: TerraceSet, t: TerraceSet.Terrace) -> Site:
	var b: = t.bounds.grow(CELL * 2.0)
	var cell: = CELL
	while (b.size.x / cell) * (b.size.y / cell) > float(MAX_CELLS):
		cell *= 1.25
	var nx: = int(ceil(b.size.x / cell))
	var nz: = int(ceil(b.size.y / cell))
	var d: = PackedFloat32Array()
	d.resize(nx * nz)
	d.fill(0.0)
	_fill_poly(d, nx, nz, b.position, cell, t.outline, INF)

	for k in ts.terraces:
		if k.parent == t.id:
			_fill_poly(d, nx, nz, b.position, cell, k.outline, 0.0)
	for r in ts.ramps:
		if r.terrace == t.id:
			_fill_disc(d, nx, nz, b.position, cell, r.head - r.n_out * 2.0, r.hw + HEAD_PAD, 0.0)
		elif ts.terraces[r.terrace].parent == t.id:
			_fill_poly(d, nx, nz, b.position, cell, r.slot(), 0.0)
			_fill_disc(d, nx, nz, b.position, cell, r.mouth, r.hw_foot + HEAD_PAD, 0.0)
	_chamfer(d, nx, nz, cell)

	var mid: = b.get_center()
	var best: = - INF
	var bi: = -1
	for iz in nz:
		for ix in nx:
			var i: = iz * nx + ix
			if d[i] < MARGIN + NEED[Kind.HIGH_PLACE].x:
				continue
			var p: = b.position + Vector2(ix + 0.5, iz + 0.5) * cell
			var sc: = d[i] - MID_PULL * p.distance_to(mid)
			if sc > best:
				best = sc
				bi = i
	if bi < 0:
		return null

	var cx: = bi % nx
	var cz: = bi / nx
	var h0: = maxi(int(floor((d[bi] - MARGIN) / (cell * 1.42))), 0)
	var x0: = cx - h0
	var x1: = cx + h0
	var z0: = cz - h0
	var z1: = cz + h0
	while h0 > 0 and not _all_room(d, nx, x0, x1, z0, z1):
		h0 -= 1
		x0 = cx - h0
		x1 = cx + h0
		z0 = cz - h0
		z1 = cz + h0
	var most: = Vector2i(int(GROW_MOST.y * 2.0 / cell), int(GROW_MOST.y * 2.0 / cell))
	var grew: = true
	while grew:
		grew = false
		for side in 4:
			var sx0: = x0 - (1 if side == 0 else 0)
			var sx1: = x1 + (1 if side == 1 else 0)
			var sz0: = z0 - (1 if side == 2 else 0)
			var sz1: = z1 + (1 if side == 3 else 0)
			var w: = sx1 - sx0 + 1
			var h: = sz1 - sz0 + 1
			if sx0 < 0 or sz0 < 0 or sx1 >= nx or sz1 >= nz or w > most.x or h > most.y:
				continue
			if float(maxi(w, h)) > float(mini(w, h)) * NEED[Kind.COLONNADE].z:
				continue
			var ok: = true
			if side < 2:
				ok = _all_room(d, nx, sx0 if side == 0 else sx1, sx0 if side == 0 else sx1, sz0, sz1)
			else:
				ok = _all_room(d, nx, sx0, sx1, sz0 if side == 2 else sz1, sz0 if side == 2 else sz1)
			if ok:
				x0 = sx0
				x1 = sx1
				z0 = sz0
				z1 = sz1
				grew = true
	var lo: = b.position + Vector2(x0, z0) * cell
	var hi: = b.position + Vector2(x1 + 1, z1 + 1) * cell
	var s: = Site.new()
	s.terrace = t.id
	s.centre = (lo + hi) * 0.5
	s.half = (hi - lo) * 0.5
	s.y = t.top_y()
	s.room = d[bi]
	if minf(s.half.x, s.half.y) < NEED[Kind.HIGH_PLACE].x:
		return null
	return s


static func _all_room(d: PackedFloat32Array, nx: int, x0: int, x1: int, z0: int, z1: int) -> bool:
	for iz in range(z0, z1 + 1):
		for ix in range(x0, x1 + 1):
			if d[iz * nx + ix] < MARGIN:
				return false
	return true



static func _fill_poly(d: PackedFloat32Array, nx: int, nz: int, org: Vector2, cell: float, 
		poly: PackedVector2Array, v: float) -> void :
	var n: = poly.size()
	if n < 3:
		return
	for iz in nz:
		var z: = org.y + (iz + 0.5) * cell
		var xs: = PackedFloat32Array()
		for i in n:
			var a: = poly[i]
			var c: = poly[(i + 1) % n]
			if (a.y <= z) != (c.y <= z):
				xs.append(a.x + (z - a.y) / (c.y - a.y) * (c.x - a.x))
		xs.sort()
		for j in range(0, xs.size() - 1, 2):
			var i0: = maxi(int(ceil((xs[j] - org.x) / cell - 0.5)), 0)
			var i1: = mini(int(floor((xs[j + 1] - org.x) / cell - 0.5)), nx - 1)
			for ix in range(i0, i1 + 1):
				d[iz * nx + ix] = v


static func _fill_disc(d: PackedFloat32Array, nx: int, nz: int, org: Vector2, cell: float, c: Vector2, 
		r: float, v: float) -> void :
	var i0: = maxi(int(floor((c.x - r - org.x) / cell)), 0)
	var i1: = mini(int(ceil((c.x + r - org.x) / cell)), nx - 1)
	var j0: = maxi(int(floor((c.y - r - org.y) / cell)), 0)
	var j1: = mini(int(ceil((c.y + r - org.y) / cell)), nz - 1)
	for iz in range(j0, j1 + 1):
		for ix in range(i0, i1 + 1):
			if (org + Vector2(ix + 0.5, iz + 0.5) * cell).distance_to(c) <= r:
				d[iz * nx + ix] = v



static func _chamfer(d: PackedFloat32Array, nx: int, nz: int, cell: float) -> void :
	var dg: = cell * 1.4142
	for iz in nz:
		for ix in nx:
			var i: = iz * nx + ix
			var m: = d[i]
			if m <= 0.0:
				continue
			if ix > 0:
				m = minf(m, d[i - 1] + cell)
			if iz > 0:
				m = minf(m, d[i - nx] + cell)
				if ix > 0:
					m = minf(m, d[i - nx - 1] + dg)
				if ix < nx - 1:
					m = minf(m, d[i - nx + 1] + dg)
			d[i] = m
	for iz in range(nz - 1, -1, -1):
		for ix in range(nx - 1, -1, -1):
			var i: = iz * nx + ix
			var m: = d[i]
			if m <= 0.0:
				continue
			if ix < nx - 1:
				m = minf(m, d[i + 1] + cell)
			if iz < nz - 1:
				m = minf(m, d[i + nx] + cell)
				if ix < nx - 1:
					m = minf(m, d[i + nx + 1] + dg)
				if ix > 0:
					m = minf(m, d[i + nx - 1] + dg)
			d[i] = m






static func _deal(ts: TerraceSet, rng: RandomNumberGenerator) -> void :
	var order: Array = ts.sites.duplicate()
	order.sort_custom( func(a: Site, b: Site) -> bool:
		var aa: = a.half.x * a.half.y
		var bb: = b.half.x * b.half.y
		return aa > bb if absf(aa - bb) > 0.01 else a.terrace < b.terrace)
	var used: = PackedInt32Array()
	used.resize(Kind.size())
	used.fill(0)
	var kept: Array = []
	for s: Site in order:
		var t: = ts.terraces[s.terrace]
		var near_kind: = -1
		var near_d: = 900.0
		for o: Site in kept:
			var dd: = o.centre.distance_to(s.centre)
			if dd < near_d:
				near_d = dd
				near_kind = o.kind
		var best: = -1
		var best_sc: = INF
		var best_fit: = Vector3.ZERO
		for k in Kind.size():
			if t.level >= 2 and (k == Kind.CARAVANSERAI or k == Kind.COLONNADE):
				continue


			if k == Kind.PALACE and not UserArgs.args.has("--palaces"):
				continue
			var fit: = _fit(s.half, k)
			if fit == Vector3.ZERO:
				continue
			var sc: = float(used[k]) * 10.0 + rng.randf() * 3.0
			if k == near_kind:
				sc += 6.0
			if _likes(t, fit, k):
				sc -= 4.0
			if sc < best_sc:
				best_sc = sc
				best = k
				best_fit = fit
		if best < 0:
			continue
		s.kind = best

		s.space = s.half
		s.half = Vector2(best_fit.y, best_fit.x) if best_fit.z > 0.5 else Vector2(best_fit.x, best_fit.y)
		s.face = Vector2.RIGHT if best_fit.z > 0.5 else Vector2.DOWN
		used[best] += 1
		kept.append(s)
	kept.sort_custom( func(a: Site, b: Site) -> bool: return a.terrace < b.terrace)
	ts.sites = kept




static func _deal_villages(ts: TerraceSet, seed_v: int) -> void :
	if no_villages or ts.sites.size() < 2:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var mid: = Vector2.ZERO
	for s: Site in ts.sites:
		mid += s.centre
	mid /= float(ts.sites.size())
	var order: Array = ts.sites.duplicate()
	order.sort_custom( func(a: Site, b: Site) -> bool:
		return (a.centre - mid).angle() < (b.centre - mid).angle())
	var want: = int(round(float(order.size()) * VILLAGE_SHARE))
	var owed: = 0
	var turn: = rng.randi() % 2
	var made: = 0
	for i in order.size():
		var s: Site = order[i]
		if made >= want:
			break
		if (i + turn) % 2 == 0:
			owed += 1
		if owed > 0 and minf(s.space.x, s.space.y) >= VILLAGE_ROOM:
			s.village = true
			owed -= 1
			made += 1




static func _fit(half: Vector2, k: int) -> Vector3:
	var need: Vector3 = NEED[k]
	var most: Vector2 = MOST[k]
	var best: = Vector3.ZERO
	var area: = 0.0
	for along_x in [true, false]:
		var l: float = half.x if along_x else half.y
		var w: float = half.y if along_x else half.x
		if w < need.x or l < need.y:
			continue
		var w2: = minf(w, most.x)
		var l2: = minf(minf(l, most.y), w2 * need.z)
		if l2 < need.y:
			continue
		if w2 * l2 > area:
			area = w2 * l2
			best = Vector3(w2, l2, 1.0 if along_x else 0.0)
	return best




static func _likes(t: TerraceSet.Terrace, fit: Vector3, k: int) -> bool:
	var w: = fit.x
	var l: = fit.y
	if t.level >= 2:
		return k == Kind.TEMPLE or k == Kind.CITADEL or k == Kind.PALACE
	if l > w * 2.2:
		return k == Kind.COLONNADE or k == Kind.TOMBS
	if w >= 15.0:
		return k == Kind.CITADEL or k == Kind.CARAVANSERAI or k == Kind.PALACE
	if w < 8.0:
		return k == Kind.HIGH_PLACE or k == Kind.TOMBS
	return false





static func _roads_to(ts: TerraceSet, s: Site, roads: Array, rng: RandomNumberGenerator) -> void :
	var t: = ts.terraces[s.terrace]
	var ways: Array = []
	for r in ts.ramps:
		if r.terrace == t.id:
			ways.append(r)
	if ways.is_empty():
		return

	var lines: Array = roads
	if t.parent >= 0:
		lines = []
		for o: Site in ts.sites:
			if o.terrace == t.parent and o.track >= 0:
				lines.append(ts.tracks[o.track].pts)
	var main: TerraceSet.Ramp = null
	var best: = INF
	for r: TerraceSet.Ramp in ways:
		var near: = _nearest(lines, r.mouth - r.axis * 3.0)
		var c: = minf(float(near[0]), JOIN_MAX * 1.5) + 0.3 * r.head.distance_to(s.centre)
		if r.hw < TerraceSet.HULL_RAMP_HW:
			c += 400.0
		if c < best:
			best = c
			main = r
	_face_to(s, main.head)
	var w: = TRACK_W if t.level == 1 else SUMMIT_TRACK_W
	if main.hw < TerraceSet.HULL_RAMP_HW:
		w = minf(w, SUMMIT_TRACK_W)
	var tr: = Track.new()
	tr.terrace = t.id
	tr.main = true
	_below(ts, tr, main, lines, t.level - 1, w, true, rng)
	_up(tr, main, w, rng)
	_across(ts, tr, main, s.gate() + s.face * 1.5, s.face, t.level, w, w)
	s.way = main.id
	s.track = ts.tracks.size()
	ts.tracks.append(tr)
	for r: TerraceSet.Ramp in ways:
		if r == main:
			continue
		var fp: = Track.new()
		fp.terrace = t.id
		fp.main = false
		_below(ts, fp, r, [], t.level - 1, PATH_W, false, rng)
		_up(fp, r, PATH_W, rng)

		var to: = _rect_edge(s.rect().grow(3.0), r.head)
		_across(ts, fp, r, to, (to - s.centre).normalized(), t.level, PATH_W, PATH_W * 0.7)
		if fp.pts.size() >= 2:
			ts.tracks.append(fp)




static func _face_to(s: Site, p: Vector2) -> void :
	var to: = (p - s.centre).normalized()
	var axis_x: = absf(s.face.x) > 0.5
	var long_kind: = s.kind == Kind.TEMPLE or s.kind == Kind.COLONNADE or s.kind == Kind.TOMBS
	var cands: Array = []
	if long_kind:
		cands = [Vector2.RIGHT, Vector2.LEFT] if axis_x else [Vector2.DOWN, Vector2.UP]
	else:
		var need: Vector3 = NEED[s.kind]
		for c: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
			var l: = s.half.x if absf(c.x) > 0.5 else s.half.y
			var w: = s.half.y if absf(c.x) > 0.5 else s.half.x
			if w >= need.x and l >= need.y:
				cands.append(c)
		if cands.is_empty():
			cands = [Vector2.RIGHT, Vector2.LEFT] if axis_x else [Vector2.DOWN, Vector2.UP]
	var best: = - INF
	for c: Vector2 in cands:
		var dt: = c.dot(to)
		if dt > best:
			best = dt
			s.face = c



static func _nearest(lines: Array, p: Vector2) -> Array:
	var best: = [INF, p, Vector2.RIGHT]
	for line: PackedVector2Array in lines:
		for i in range(1, line.size()):
			var a: = line[i - 1]
			var c: = line[i]
			var q: = Geometry2D.get_closest_point_to_segment(p, a, c)
			var dd: = q.distance_to(p)
			if dd < float(best[0]):
				best = [dd, q, (c - a).normalized()]
	return best





static func _below(ts: TerraceSet, tr: Track, way: TerraceSet.Ramp, lines: Array, lvl: int, w: float, 
		join: bool, rng: RandomNumberGenerator) -> void :
	var f0: = way.mouth - way.axis * 2.5
	var pts: = PackedVector2Array()
	var joined: = false
	if join and not lines.is_empty():
		var near: = _nearest(lines, f0)
		var dd: float = near[0]
		if dd < JOIN_MAX and dd > 4.0:
			var j: Vector2 = near[1]
			var tan: Vector2 = near[2]
			var to: = f0 - j
			var lt: = tan if tan.dot(to) >= 0.0 else - tan
			var leave: = (lt + to.normalized()).normalized()
			pts = _bezier(j, j + leave * dd * 0.38, f0 - way.axis * dd * 0.42, f0)
			joined = _clear(ts, pts, lvl, way)
	if not joined:
		var out: = rng.randf_range(45.0, 85.0) if join else rng.randf_range(16.0, 32.0)
		var dir: = ( - way.axis).rotated(rng.randf_range(-0.45, 0.45))
		var s0: = f0 + dir * out
		pts = _bezier(s0, s0 - dir * out * 0.3, f0 - way.axis * out * 0.45, f0)
		while pts.size() > 2 and not _clear(ts, pts, lvl, way):
			pts = pts.slice(1)
	var n: = pts.size()
	for i in n:
		var f: = float(i) / float(maxi(n - 1, 1))

		var wi: = w if joined else lerpf(w * (0.22 if join else 0.35), w, smoothstep(0.0, 0.45, f))
		tr.add(pts[i], wi)



static func _up(tr: Track, way: TerraceSet.Ramp, w: float, rng: RandomNumberGenerator) -> void :
	var bow: = rng.randf_range(0.12, 0.28) * way.hw * (1.0 if rng.randf() < 0.5 else -1.0)
	var n: = maxi(3, int(ceil(way.run / STEP)))
	for i in n + 1:
		var a: = way.run * float(i) / float(n)
		tr.add(way.at(a, bow * sin(PI * a / way.run)), w)




static func _across(ts: TerraceSet, tr: Track, way: TerraceSet.Ramp, to: Vector2, arrive_out: Vector2, 
		lvl: int, w: float, w_end: float) -> void :
	var h0: = way.head - way.n_out * 4.0
	var dd: = h0.distance_to(to)
	if dd < 2.0:
		tr.add(to, w_end)
		return
	var pts: = _bezier(h0, h0 - way.n_out * dd * 0.4, to + arrive_out * dd * 0.4, to)
	var ok: = true
	for p in pts:
		if ts.level_at(p) != lvl:
			ok = false
			break
	if not ok:
		pts = _bezier(h0, h0.lerp(to, 0.33), h0.lerp(to, 0.66), to)
	var n: = pts.size()
	for i in n:
		tr.add(pts[i], lerpf(w, w_end, smoothstep(0.6, 1.0, float(i) / float(maxi(n - 1, 1)))))




static func _clear(ts: TerraceSet, pts: PackedVector2Array, lvl: int, way: TerraceSet.Ramp) -> bool:
	for p in pts:
		if p.distance_to(way.mouth) < 14.0:
			continue
		if lvl == 0:
			if ts.rock_near(p, 3.0):
				return false

			if ts.water != null and not ts.water.clear(p, 10.0):
				return false
		elif ts.level_at(p) != lvl or ts.ramp_at(p) != null:
			return false
	return true



static func _rect_edge(r: Rect2, p: Vector2) -> Vector2:
	var q: = Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))
	if not r.has_point(p):
		return q
	var dl: = p.x - r.position.x
	var dr: = r.end.x - p.x
	var dt: = p.y - r.position.y
	var db: = r.end.y - p.y
	var m: = minf(minf(dl, dr), minf(dt, db))
	if m == dl:
		return Vector2(r.position.x, p.y)
	if m == dr:
		return Vector2(r.end.x, p.y)
	if m == dt:
		return Vector2(p.x, r.position.y)
	return Vector2(p.x, r.end.y)



static func _bezier(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> PackedVector2Array:
	var length: = a.distance_to(b) + b.distance_to(c) + c.distance_to(d)
	var n: = maxi(2, int(ceil(length / STEP)))
	var out: = PackedVector2Array()
	for i in n + 1:
		var t: = float(i) / float(n)
		var u: = 1.0 - t
		out.append(a * (u * u * u) + b * (3.0 * u * u * t) + c * (3.0 * u * t * t) + d * (t * t * t))
	return out






static func fit_roads(roads: Array, ts: TerraceSet) -> void :
	if ts == null:
		return
	var kept: = off_rock_of(roads, ts)
	if kept.size() != roads.size():
		roads.clear()
		roads.append_array(kept)
	roads.append_array(track_roads(ts))



static func track_roads(ts: TerraceSet) -> Array:
	var out: Array = []
	for tr: Track in ts.tracks:
		for i in range(1, tr.pts.size()):
			var w: = (tr.widths[i - 1] + tr.widths[i]) * 0.5
			var rd: = TownPlan.Road.new(tr.pts[i - 1], tr.pts[i], w, false, -1, TownPlan.Road.Kind.PATH)
			rd.reach = minf(w * 0.5 + 10.0, RoadField.RANGE)
			out.append(rd)
	return out




static func track_look(skin: Node) -> Dictionary:
	var out: = {}
	if skin == null or not skin.has_method("_pal"):
		return out
	var pal: Dictionary = skin.call("_pal")
	for k: String in ["road_half_w", "road_soft", "road_wobble", "road_tint"]:
		if pal.has(k):
			out["hill_" + k] = pal[k]
	return out




static func off_rock(roads: Array) -> Array:
	return off_rock_of(roads, Terraces.cur) if Terraces.on else roads


static func off_rock_of(roads: Array, ts: TerraceSet) -> Array:
	var out: Array = []
	for rd in roads:
		var a: Vector2 = rd.a
		var b: Vector2 = rd.b
		var seg_len: = a.distance_to(b)
		var n: = maxi(1, int(ceil(seg_len / 2.0)))
		var any: = false
		var on: = PackedByteArray()
		on.resize(n + 1)
		for i in n + 1:
			var p: = a.lerp(b, float(i) / float(n))
			var bad: = ts.level_at(p) > 0 or ts.ramp_at(p) != null
			on[i] = 1 if bad else 0
			any = any or bad
		if not any:
			out.append(rd)
			continue
		var i0: = -1
		for i in n + 2:
			var free: = i <= n and on[i] == 0
			if free and i0 < 0:
				i0 = i
			elif not free and i0 >= 0:
				if i - 1 > i0:
					var piece: = TownPlan.Road.new(a.lerp(b, float(i0) / float(n)), a.lerp(b, float(i - 1) / float(n)), 
						rd.width, rd.highway, rd.link, rd.kind)
					piece.reach = rd.reach
					piece.drawn = rd.drawn
					out.append(piece)
				i0 = -1
	return out
