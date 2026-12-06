class_name TrenchBrush
extends RefCounted









































enum Bad{OK, EDGE, BUILT, BLADE, ALONG, SELF}


const SECTION: = TrenchNet.CELL

const SNAP: = 2.5

const TAPER: = 4.5

const STEP: = 1.0



const EARTH: = 1.0






const EDGE: = 6.0


const RUN_MIN: = 3.0

const MIN_LEN: = 4.0


const ALONG_MAX: = 4.0


const RING_LEN: = 25.0

const CHECK_STEP: = 0.5

const SELF_STRIDE: = 3

const SMOOTH_PASSES: = 6




static var enabled: = true






static func enemy_front(arena: Arena, team: int) -> Vector2:
	if arena != null and arena.plan != null and arena.plan.farm != null:
		var n: Vector2 = arena.plan.farm.n
		return n if team == 0 else - n
	if arena != null and arena.spawns.size() >= 2:
		var own: = arena.spawns[clampi(team, 0, arena.spawns.size() - 1)]
		var other: = arena.spawns[1 if team == 0 else 0]
		var d: = Vector2(other.x - own.x, other.z - own.z)
		if d.length_squared() > 1.0:
			return d.normalized()
	return Vector2(0.0, 1.0)



static func width_of(kind: int) -> float:
	match kind:
		FrontWorks.Kind.COMMS:
			return FrontWorks.COMMS_W
		FrontWorks.Kind.SAP:
			return FrontWorks.SAP_W
		FrontWorks.Kind.PIT:
			return FrontWorks.PIT_R * 2.0
		FrontWorks.Kind.DUGOUT:
			return FrontWorks.DUGOUT_SIZE.x

		FrontWorks.Kind.POST:
			return FrontWorks.POST_HW[0] * 2.0
	return FrontWorks.FIRE_W


static func style_named(s: String) -> int:
	match s.to_lower():
		"snake", "wave":
			return FrontWorks.Style.SNAKE
		"bays", "bay", "notched":
			return FrontWorks.Style.BAYS
		"drawn", "free", "line":
			return FrontWorks.Style.DRAWN
		"saw", "sawtooth":
			return FrontWorks.Style.SAW
		"square", "crenel":
			return FrontWorks.Style.SQUARE
	return FrontWorks.Style.ZIGZAG


static func kind_named(s: String) -> int:
	match s.to_lower():
		"comms", "communication":
			return FrontWorks.Kind.COMMS
		"sap":
			return FrontWorks.Kind.SAP
		"pit":
			return FrontWorks.Kind.PIT
		"dugout":
			return FrontWorks.Kind.DUGOUT
	return FrontWorks.Kind.FIRE




static func is_line(kind: int) -> bool:
	return kind != FrontWorks.Kind.PIT and kind != FrontWorks.Kind.DUGOUT and kind != FrontWorks.Kind.POST
















static func smooth(raw: PackedVector2Array) -> PackedVector2Array:
	var pts: = walk(raw, 0.5)
	if pts.size() < 3:
		return walk(pts, STEP)
	for _pass in SMOOTH_PASSES:
		var c: = pts.duplicate()
		for i in range(1, pts.size() - 1):
			c[i] = (pts[i - 1] + pts[i] * 2.0 + pts[i + 1]) * 0.25
		pts = c
	return walk(pts, STEP)



static func _old_walk(pts: PackedVector2Array, step: float) -> PackedVector2Array:
	return resample(pts, step)




static func walk(pts: PackedVector2Array, step: float) -> PackedVector2Array:
	if TrenchFit.old:
		return _old_walk(pts, step)
	var n: = pts.size()
	if n < 2:
		return pts.duplicate()
	var out: = PackedVector2Array([pts[0]])
	var need: = step
	for i in n - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		var seg: = a.distance_to(b)
		if seg < 1e-05:
			continue
		var at: = 0.0
		while seg - at >= need:
			at += need
			out.append(a.lerp(b, at / seg))
			need = step
		need -= seg - at
	var last: = pts[n - 1]
	if out.size() > 1 and out[out.size() - 1].distance_to(last) < step * 0.25:
		out[out.size() - 1] = last
	else:
		out.append(last)
	return out



static func arc_of(pts: PackedVector2Array) -> PackedFloat32Array:
	var arc: = PackedFloat32Array()
	arc.resize(pts.size())
	var t: = 0.0
	for i in pts.size():
		if i > 0:
			t += pts[i].distance_to(pts[i - 1])
		arc[i] = t
	return arc


static func length_of(pts: PackedVector2Array) -> float:
	var t: = 0.0
	for i in range(1, pts.size()):
		t += pts[i].distance_to(pts[i - 1])
	return t




static func point_at(pts: PackedVector2Array, arc: PackedFloat32Array, d: float, 
		lat: float) -> Vector2:
	if pts.size() < 2:
		return pts[0] if pts.size() == 1 else Vector2.ZERO
	var i: = clampi(arc.bsearch(d) - 1, 0, pts.size() - 2)
	var a: = pts[i]
	var b: = pts[i + 1]
	var seg: = maxf(arc[i + 1] - arc[i], 0.001)
	var f: = clampf((d - arc[i]) / seg, 0.0, 1.0)
	var dir: = (b - a) / seg
	return a.lerp(b, f) + Vector2( - dir.y, dir.x) * lat



static func resample(pts: PackedVector2Array, step: float) -> PackedVector2Array:
	if pts.size() < 2:
		return pts.duplicate()
	var arc: = arc_of(pts)
	var total: = arc[arc.size() - 1]
	var out: = PackedVector2Array()
	if total < 0.0001:
		out.append(pts[0])
		return out
	var n: = maxi(int(ceil(total / step)), 1)
	for i in n + 1:
		out.append(point_at(pts, arc, total * float(i) / float(n), 0.0))
	out[n] = pts[pts.size() - 1]
	return out








static func make(raw: PackedVector2Array, style: int, front: Vector2, 
		runs) -> Dictionary:
	var out: = prepare(raw, runs)
	if not bool(out.ok):
		return out
	var stroke: PackedVector2Array = out.stroke
	out.line = lay_line(stroke, style, front, seeded(stroke), out.snap_a, out.snap_b)
	out.dense = dense(out.line)
	return out





static func prepare(raw: PackedVector2Array, runs) -> Dictionary:
	var stroke: = smooth(raw)
	var out: = {ok = false, line = PackedVector2Array(), stroke = stroke, 
		snap_a = Vector2.INF, snap_b = Vector2.INF, ring = false}
	if stroke.size() < 2 or length_of(stroke) < MIN_LEN:
		return out
	var ring: = stroke[0].distance_to(stroke[stroke.size() - 1]) < SNAP\
	and length_of(stroke) >= RING_LEN
	var sa: = Vector2.INF
	var sb: = Vector2.INF
	if ring:
		stroke[stroke.size() - 1] = stroke[0]
		sa = stroke[0]
		sb = stroke[0]
	elif runs != null:
		var snapped: = snap_ends(stroke, runs)
		stroke = snapped[0]
		sa = snapped[1]
		sb = snapped[2]
	out.ok = true
	out.stroke = stroke
	out.snap_a = sa
	out.snap_b = sb
	out.ring = ring
	return out



static func seeded(stroke: PackedVector2Array) -> RandomNumberGenerator:
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(stroke[0].x * 2.0), roundi(stroke[0].y * 2.0)))
	return rng





static func dense(line: PackedVector2Array) -> PackedVector2Array:
	return walk(line, CHECK_STEP)





static func snap_ends(stroke: PackedVector2Array, runs) -> Array:
	var tail: Array = _snap_tail(stroke, runs)
	var pts: PackedVector2Array = tail[0]
	pts.reverse()
	var head: Array = _snap_tail(pts, runs)
	pts = head[0]
	pts.reverse()
	return [pts, head[1], tail[1]]





static func _snap_tail(pts: PackedVector2Array, runs) -> Array:
	var n: = pts.size()
	var end: = pts[n - 1]
	var ridge: Vector2 = runs.ridge_point(end, SNAP)
	if ridge == Vector2.INF:
		return [pts, Vector2.INF]

	var cut: = n - 1
	while cut > 0 and runs.sdf(pts[cut].x, pts[cut].y) < 0.6:
		cut -= 1
	var q: = pts[cut]
	var out: = PackedVector2Array()
	for i in cut + 1:
		out.append(pts[i])
	var g: Vector2 = runs.normal_at(q.x, q.y)
	if g != Vector2.ZERO and q.distance_to(ridge) > 0.3:
		var dir: = (ridge - q).normalized()
		if dir.dot( - g) < 0.766:


			var knee: Vector2 = ridge + g * ( - float(runs.sdf(ridge.x, ridge.y)) + 2.0)
			while out.size() > 1 and out[out.size() - 1].distance_to(knee) < 2.5:
				out.remove_at(out.size() - 1)
			out.append(knee)
	out.append(ridge)
	return [resample(out, STEP), ridge]







static func lay_line(stroke: PackedVector2Array, style: int, front: Vector2, 
		rng: RandomNumberGenerator, snap_a: = Vector2.INF, 
		snap_b: = Vector2.INF, damp: = Callable()) -> PackedVector2Array:
	if stroke.size() < 2:
		return stroke.duplicate()
	var arc: = arc_of(stroke)
	var total: = arc[arc.size() - 1]


	var chord: = stroke[stroke.size() - 1] - stroke[0]
	if chord.length_squared() < 1.0:
		chord = stroke[1] - stroke[0]
	chord = chord.normalized()
	var sgn: = 1.0 if Vector2( - chord.y, chord.x).dot(front) >= 0.0 else -1.0
	var ease_a: = snap_a != Vector2.INF
	var ease_b: = snap_b != Vector2.INF
	var got: Array[Vector2] = []
	var put: = func(d: float, lat: float) -> void :
		var k: = 1.0
		if ease_a:
			k = minf(k, clampf(d / TAPER, 0.0, 1.0))
		if ease_b:
			k = minf(k, clampf((total - d) / TAPER, 0.0, 1.0))

		if damp.is_valid():
			k = minf(k, float(damp.call(d)))
		var p: = TrenchBrush.point_at(stroke, arc, d, lat * k)
		if not got.is_empty() and got[got.size() - 1].distance_to(p) < 0.3:
			return
		got.append(p)
	FrontWorks.lay(style, rng, put, 0.0, total, 0.0, sgn)
	var line: = PackedVector2Array(got)
	if ease_b and line[line.size() - 1].distance_to(snap_b) > 0.05:
		line.append(snap_b)




	return FrontWorks.naturalise(line, TAPER if ease_a else 0.0, 
		TAPER if ease_b else 0.0)






static func sections(line: PackedVector2Array) -> PackedVector2Array:
	var total: = length_of(line)
	var n: = maxi(int(round(total / SECTION)), 1)
	var out: = PackedVector2Array()
	for i in n:
		out.append(Vector2(total * float(i) / float(n), total * float(i + 1) / float(n)))
	return out





static func piece(line: PackedVector2Array, arc: PackedFloat32Array, a: float, 
		b: float) -> PackedVector2Array:
	var out: = PackedVector2Array([point_at(line, arc, a, 0.0)])
	for i in line.size():
		if arc[i] > a + 0.05 and arc[i] < b - 0.05:
			out.append(line[i])
	out.append(point_at(line, arc, b, 0.0))
	return out



static func pit_ring(c: Vector2) -> PackedVector2Array:
	var pts: = PackedVector2Array()
	for k in 18:
		var a: = TAU * float(k) / 18.0
		pts.append(c + Vector2(cos(a), sin(a)) * FrontWorks.PIT_R)
	return pts




static func dugout_box(c: Vector2, along: Vector2) -> PackedVector2Array:
	var al: = along.normalized() if along.length_squared() > 1e-06 else Vector2(1.0, 0.0)
	var ac: = Vector2( - al.y, al.x)
	var hx: = FrontWorks.DUGOUT_SIZE.x * 0.5
	var hy: = FrontWorks.DUGOUT_SIZE.y * 0.5
	return PackedVector2Array([c - al * hy - ac * hx, c + al * hy - ac * hx, 
		c + al * hy + ac * hx, c - al * hy + ac * hx])









static func check_line(line: PackedVector2Array, kind: int, trench, 
		runs, half: float, eased_a: = false, 
		eased_b: = false) -> PackedByteArray:
	var n: = line.size()
	var out: = PackedByteArray()
	out.resize(n)
	if n == 0:
		return out
	var hw: = width_of(kind) * 0.5
	var arc: = arc_of(line)
	var total: = arc[n - 1]

	var field: = PackedFloat32Array()
	if runs != null:
		field.resize(n)
		for i in n:
			field[i] = runs.sdf(line[i].x, line[i].y)
	for i in n:
		var p: = line[i]
		var bad: = Bad.OK
		if absf(p.x) > half - EDGE or absf(p.y) > half - EDGE:
			bad = Bad.EDGE
		elif trench != null and trench.blocked_at(Vector3(p.x, 0.0, p.y), hw + 0.15):
			bad = Bad.BUILT
		elif runs != null:
			var near_end: = (eased_a and arc[i] < TAPER + SNAP)\
			or (eased_b and total - arc[i] < TAPER + SNAP)
			var d: float = field[i]
			if not near_end and d > hw - 0.3 and d - hw < EARTH:


				var t: = (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
				var g: Vector2 = runs.normal_at(p.x, p.y)
				if g == Vector2.ZERO or absf(t.dot(g)) < 0.5:
					bad = Bad.BLADE
		out[i] = bad

	if runs != null:
		var i: = 0
		while i < n:
			if field[i] >= 0.0:
				i += 1
				continue
			var j: = i
			while j + 1 < n and field[j + 1] < 0.0:
				j += 1
			var near_end: = (eased_a and arc[i] < TAPER + SNAP)\
			or (eased_b and total - arc[j] < TAPER + SNAP)
			if not near_end and arc[j] - arc[i] > ALONG_MAX:
				for k in range(i, j + 1):
					if out[k] == Bad.OK:
						out[k] = Bad.ALONG
			i = j + 1
	_check_self(line, arc, hw, out)
	return out



static func _check_self(line: PackedVector2Array, arc: PackedFloat32Array, 
		hw: float, out: PackedByteArray) -> void :
	var n: = line.size()
	var reach: = hw * 2.0 + EARTH
	var skip: = reach * 2.0 + 2.0



	var stride: = 1 if TrenchFit.old else SELF_STRIDE
	var grid: = {}
	var i: = 0
	while i < n:
		var k: = Vector2i(floori(line[i].x / 4.0), floori(line[i].y / 4.0))
		if not grid.has(k):
			grid[k] = []
		(grid[k] as Array).append(i)
		i += stride
	var total: = arc[n - 1]
	var ring: = n > 2 and line[0].distance_to(line[n - 1]) < 0.5
	i = 0
	while i < n:
		var k: = Vector2i(floori(line[i].x / 4.0), floori(line[i].y / 4.0))
		var hit: = false
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				var list = grid.get(Vector2i(k.x + dx, k.y + dz))
				if list == null:
					continue
				for j: int in list:
					var sep: = absf(arc[i] - arc[j])
					if ring:
						sep = minf(sep, total - sep)
					if sep >= skip and line[i].distance_to(line[j]) < reach:
						hit = true
		if hit:
			for m in range(maxi(i - stride + 1, 0), mini(i + stride, n)):
				if out[m] == Bad.OK:
					out[m] = Bad.SELF
		i += stride



static func all_ok(flags: PackedByteArray) -> bool:
	for f in flags:
		if f != Bad.OK:
			return false
	return true














static func ok_runs(flags: PackedByteArray, line: PackedVector2Array, 
		min_len: = RUN_MIN) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var n: = mini(flags.size(), line.size())
	var i: = 0
	while i < n:
		if flags[i] != Bad.OK:
			i += 1
			continue
		var j: = i
		var len: = 0.0
		while j + 1 < n and flags[j + 1] == Bad.OK:
			len += line[j + 1].distance_to(line[j])
			j += 1
		if j > i and len >= min_len:
			out.append(Vector2i(i, j))
		i = j + 1
	return out













static func style_for(key: String) -> int:
	var h: = absi(hash(key)) % 100
	if h < 40:
		return FrontWorks.Style.ZIGZAG
	if h < 62:
		return FrontWorks.Style.BAYS
	if h < 76:
		return FrontWorks.Style.SAW
	if h < 88:
		return FrontWorks.Style.SQUARE
	return FrontWorks.Style.SNAKE






static func lay_planned(raw: PackedVector2Array, style: int, front: Vector2, 
		key: String, hold_a: = false, hold_b: = false) -> PackedVector2Array:
	var stroke: = resample(raw, STEP)
	if stroke.size() < 2:
		return stroke
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(key)
	return lay_line(stroke, style, front, rng, 
		stroke[0] if hold_a else Vector2.INF, 
		stroke[stroke.size() - 1] if hold_b else Vector2.INF)








static func cut_pieces(line: PackedVector2Array, kind: int, front: Vector2, 
		order: int, sections: = 4) -> Array:
	var out: Array = []
	if line.size() < 2:
		return out
	var total: = length_of(line)
	if total < MIN_LEN:
		return out
	var n: = maxi(1, int(ceil(total / (float(sections) * SECTION))))
	var arc: = arc_of(line)
	var cut: Array = []
	for i in n:
		cut.append(piece(line, arc, total * float(i) / float(n), 
			total * float(i + 1) / float(n)))
	var idx: Array[int] = []
	match order:
		1:
			var mid: = n / 2
			idx.append(mid)
			var k: = 1
			while idx.size() < n and k <= 2 * n:
				var j: = mid + (k + 1) / 2 * (1 if k % 2 == 1 else -1)
				if j >= 0 and j < n and not idx.has(j):
					idx.append(j)
				k += 1
		2:
			var a: = 0
			var b: = n - 1
			while a <= b:
				idx.append(a)
				if b != a:
					idx.append(b)
				a += 1
				b -= 1
		_:
			for i in n:
				idx.append(i)
	for j in idx:
		out.append({"pts": cut[j], "kind": kind, "front": front, "ids": []})
	return out








static func ok_stretches(pts: PackedVector2Array, kind: int, trench: TrenchNet, 
		runs: TrenchRuns, half: float) -> Array:
	var out: Array = []
	var dn: = dense(pts)
	if dn.size() < 2:
		return out
	var flags: = check_line(dn, kind, trench, runs, half, true, true)


	if not all_ok(flags):
		var round_it: = TrenchFit.planned(pts, dn, flags, kind, trench)
		if round_it.size() >= 2:
			pts = round_it
			dn = dense(pts)
			flags = check_line(dn, kind, trench, runs, half, true, true)
	var arc_d: = arc_of(dn)
	var arc_p: = arc_of(pts)
	for r: Vector2i in ok_runs(flags, dn):
		var sub: = piece(pts, arc_p, arc_d[r.x], arc_d[r.y])
		if length_of(sub) >= RUN_MIN:
			out.append(sub)
	return out



static func nearest_on(line: PackedVector2Array, p: Vector2) -> Vector2:
	var best: = line[0] if not line.is_empty() else p
	var best_d: = INF
	for i in line.size() - 1:
		var q: = Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])
		var dd: = q.distance_squared_to(p)
		if dd < best_d:
			best_d = dd
			best = q
	return best
