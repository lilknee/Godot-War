class_name FrontWorks
extends RefCounted



































enum Kind{FIRE, COMMS, SAP, PIT, DUGOUT, POST}


const POST_HW: Array[float] = [3.05, 2.95, 2.75, 2.7]



class Run:
	var pts: = PackedVector2Array()

	var width: = 1.6
	var kind: = 0
	var team: = -1


	var front: = Vector2.ZERO
	var closed: = false















const FIRE_W: = 1.65
const COMMS_W: = 1.35
const SAP_W: = 1.25
const PIT_R: = 1.45

const DUGOUT_SIZE: = Vector2(3.0, 4.0)


const FIRE_SET: = 4.5


const STRETCH: = Vector2(50.0, 110.0)

const ZIG_LEG: = Vector2(8.5, 12.5)
const ZIG_AMP: = Vector2(2.1, 2.7)

const WAVE_LEN: = Vector2(18.0, 30.0)
const WAVE_AMP: = Vector2(1.6, 2.3)

const BAY_EVERY: = Vector2(9.0, 13.0)
const BAY_OUT: = 2.0
const BAY_LEN: = 3.6


const SAW_LEG: = Vector2(5.5, 7.5)
const SAW_AMP: = Vector2(2.0, 2.5)

const SQUARE_LEG: = Vector2(5.0, 6.5)
const SQUARE_AMP: = Vector2(1.9, 2.3)

const COMMS_EVERY: = Vector2(70.0, 120.0)
const SAP_EVERY: = Vector2(24.0, 36.0)

const GAP_CLEAR: = 7.0

const EDGE: = 12.0

var runs: Array = []

var _rng: = RandomNumberGenerator.new()
var _farm: FarmPlan = null


var _fs: = 1.0






func _scaled(n: int, floor_n: int) -> int:
	return maxi(floor_n, roundi(float(n) * _fs))


func generate(farm: FarmPlan, map_seed: int) -> void :
	_farm = farm
	_rng.seed = map_seed ^ 32273
	_fs = clampf(farm.half / MatchConfig.FARM_HALF, 0.35, 1.0)
	runs.clear()
	for ln in farm.lines:
		if ln.belt >= 0 and ln.pts.size() >= 4:
			_dig_belt(ln)

	_plan_defences()



func summary() -> String:
	var metres: = {}
	var pits: = 0
	for r: Run in runs:
		if r.closed:
			pits += 1
			continue
		var l: = 0.0
		for i in r.pts.size() - 1:
			l += r.pts[i].distance_to(r.pts[i + 1])
		metres[r.kind] = float(metres.get(r.kind, 0.0)) + l
	return "%.0f m of fire trench, %.0f m of communication trench, %.0f m of sap, %d pits and dugouts"\
	%[float(metres.get(Kind.FIRE, 0.0)), float(metres.get(Kind.COMMS, 0.0)), 
		float(metres.get(Kind.SAP, 0.0)), pits]





func near(p: Vector2, margin: float) -> bool:
	if _grid.is_empty() and not runs.is_empty():
		_index()
	var c0: = Vector2i(floori((p.x - margin) / GRID), floori((p.y - margin) / GRID))
	var c1: = Vector2i(floori((p.x + margin) / GRID), floori((p.y + margin) / GRID))
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			for e: Array in _grid.get(Vector2i(cx, cy), []):
				if _seg_dist(p, e[0], e[1]) < float(e[2]) + margin:
					return true
	return false


const GRID: = 16.0



var _grid: = {}


func _index() -> void :
	_grid.clear()
	for r: Run in runs:
		if r.closed:
			var c: = Vector2.ZERO
			for q in r.pts:
				c += q
			c /= float(r.pts.size())
			var rad: = 0.0
			for q in r.pts:
				rad = maxf(rad, c.distance_to(q))
			_file(c, c, rad)
			continue
		for i in r.pts.size() - 1:
			_file(r.pts[i], r.pts[i + 1], r.width * 0.5)


func _file(a: Vector2, b: Vector2, hw: float) -> void :
	var lo: = Vector2i(floori((minf(a.x, b.x) - hw) / GRID), floori((minf(a.y, b.y) - hw) / GRID))
	var hi: = Vector2i(floori((maxf(a.x, b.x) + hw) / GRID), floori((maxf(a.y, b.y) + hw) / GRID))
	for cy in range(lo.y, hi.y + 1):
		for cx in range(lo.x, hi.x + 1):
			var k: = Vector2i(cx, cy)
			if not _grid.has(k):
				_grid[k] = []
			(_grid[k] as Array).append([a, b, hw])


static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return p.distance_to(a)
	var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _inside(p: Vector2) -> bool:
	return absf(p.x) < _farm.half - EDGE and absf(p.y) < _farm.half - EDGE



func _gap_between(ln: FarmPlan.Line, d0: float, d1: float) -> bool:
	var d: = d0
	while d <= d1:
		if _farm.gap_at(ln, _farm.line_point(ln, d, 0.0)):
			return true
		d += 2.0
	return false




func _dig_belt(ln: FarmPlan.Line) -> void :
	var team: = ln.belt


	var front: = _farm.n if team == 0 else - _farm.n

	var mid: = ln.length * 0.5
	var sgn: = 1.0
	if (_farm.line_point(ln, mid, 1.0) - _farm.line_point(ln, mid, 0.0)).dot(front) < 0.0:
		sgn = -1.0


	var base: = sgn * (ln.width * 0.5 - FIRE_SET)
	var rear: = - sgn * (ln.width * 0.5 - 2.4)

	var fire: = _new_run(Kind.FIRE, FIRE_W, team, front)
	var d: = 14.0
	var end: = ln.length - 14.0
	while d < end:
		var want: = _rng.randf_range(STRETCH.x, STRETCH.y)
		var stop: = minf(d + want, end)

		var g: = d
		while g < stop:
			if _farm.gap_at(ln, _farm.line_point(ln, g, 0.0)):
				break
			g += 2.0
		if g < stop:
			if g - GAP_CLEAR > d + 4.0:
				_stretch(fire, ln, d, g - GAP_CLEAR, base, sgn)
			_close(fire)
			fire = _new_run(Kind.FIRE, FIRE_W, team, front)

			var past: = g
			while past < end and _farm.gap_at(ln, _farm.line_point(ln, past, 0.0)):
				past += 2.0
			d = past + GAP_CLEAR
			continue
		_stretch(fire, ln, d, stop, base, sgn)
		d = stop
	_close(fire)



	var fires: Array = []
	for r: Run in runs:
		if r.kind == Kind.FIRE and r.team == team and not r.closed:
			fires.append(r)
	var c: = _rng.randf_range(20.0, COMMS_EVERY.x)
	while c < ln.length - 20.0:
		if not _gap_between(ln, c - 12.0, c + 12.0):
			_comms(ln, c, base, rear, sgn, team, front, fires)
		c += _rng.randf_range(COMMS_EVERY.x, COMMS_EVERY.y)
	var s: = _rng.randf_range(10.0, SAP_EVERY.x)
	while s < ln.length - 16.0:
		if not _gap_between(ln, s - 8.0, s + 8.0):
			_sap(ln, s, base, sgn, team, front, fires)
		s += _rng.randf_range(SAP_EVERY.x, SAP_EVERY.y)


func _new_run(kind: int, width: float, team: int, front: Vector2) -> Run:
	var r: = Run.new()
	r.kind = kind
	r.width = width
	r.team = team
	r.front = front
	return r





func _close(r: Run, hold_a: = 0.0) -> void :
	if r.pts.size() < 2:
		return
	var l: = 0.0
	for i in r.pts.size() - 1:
		l += r.pts[i].distance_to(r.pts[i + 1])
	if l >= 10.0:
		_settle(r, hold_a)
		runs.append(r)









func _settle(r: Run, hold_a: = 0.0) -> void :
	if r.pts.is_empty():
		return
	if r.closed:
		var c: = Vector2.ZERO
		for q in r.pts:
			c += q
		c /= float(r.pts.size())
		var off: = natural_offset(c)
		for i in r.pts.size():
			r.pts[i] += off
		return
	r.pts = naturalise(r.pts, hold_a)








const MEANDER: = 0.55
const MEANDER_M: = 11.0
const WOBBLE: = 0.21
const WOBBLE_M: = 2.6
const CALM_M: = 26.0


const EASE_TURN: = 0.45
const EASE: = 0.42





const DENSE: = 0.9



const SETTLE_TOL: = 0.03

const JOIN_HOLD: = 2.0







static func natural_offset(p: Vector2) -> Vector2:
	var b: = Vector2(_vn(p.x / MEANDER_M, p.y / MEANDER_M, 11), 
		_vn(p.x / MEANDER_M + 31.7, p.y / MEANDER_M - 17.3, 12)) - Vector2(0.5, 0.5)
	var f: = Vector2(_vn(p.x / WOBBLE_M, p.y / WOBBLE_M, 13), 
		_vn(p.x / WOBBLE_M - 9.1, p.y / WOBBLE_M + 4.4, 14)) - Vector2(0.5, 0.5)
	var calm: = _vn(p.x / CALM_M + 3.3, p.y / CALM_M - 7.9, 15)
	return b * (2.0 * MEANDER) + f * (2.0 * WOBBLE * (0.3 + 0.7 * calm))








static func naturalise(pts: PackedVector2Array, hold_a: = 0.0, 
		hold_b: = 0.0) -> PackedVector2Array:
	if pts.size() < 2:
		return pts.duplicate()
	var n: = pts.size()


	var eased: = PackedVector2Array([pts[0]])
	for i in range(1, n - 1):
		var a: = pts[i] - pts[i - 1]
		var b: = pts[i + 1] - pts[i]
		var la: = a.length()
		var lb: = b.length()
		if la < 0.0001 or lb < 0.0001 or absf(a.angle_to(b)) < EASE_TURN:
			eased.append(pts[i])
			continue
		var e: = minf(EASE, minf(la, lb) * 0.34)
		eased.append(pts[i] - a / la * e)


		eased.append(pts[i].lerp((pts[i] - a / la * e + pts[i] + b / lb * e) * 0.5, 0.5))
		eased.append(pts[i] + b / lb * e)
	eased.append(pts[n - 1])

	var dense: = PackedVector2Array([eased[0]])
	for i in range(1, eased.size()):
		var a: = eased[i - 1]
		var b: = eased[i]
		var steps: = maxi(1, int(ceil(a.distance_to(b) / DENSE)))
		for s in range(1, steps + 1):
			dense.append(a.lerp(b, float(s) / float(steps)))

	var total: = 0.0
	for i in range(1, dense.size()):
		total += dense[i].distance_to(dense[i - 1])
	var out: = PackedVector2Array()
	out.resize(dense.size())
	var s: = 0.0
	for i in dense.size():
		if i > 0:
			s += dense[i].distance_to(dense[i - 1])
		var k: = 1.0
		if hold_a > 0.0:
			k = minf(k, smoothstep(0.0, hold_a, s))
		if hold_b > 0.0:
			k = minf(k, smoothstep(0.0, hold_b, total - s))
		out[i] = dense[i] + natural_offset(dense[i]) * k


	out = _thin(out, SETTLE_TOL)
	var clean: = PackedVector2Array([out[0]])
	for i in range(1, out.size() - 1):
		if out[i].distance_to(clean[clean.size() - 1]) >= 0.12:
			clean.append(out[i])
	var last: = out[out.size() - 1]
	if clean.size() > 1 and last.distance_to(clean[clean.size() - 1]) < 0.12:
		clean[clean.size() - 1] = last
	else:
		clean.append(last)
	return clean





static func _thin(pts: PackedVector2Array, tol: float) -> PackedVector2Array:
	var n: = pts.size()
	if n < 3:
		return pts
	var keep: = PackedByteArray()
	keep.resize(n)
	keep.fill(0)
	keep[0] = 1
	keep[n - 1] = 1
	var stack: Array[Vector2i] = [Vector2i(0, n - 1)]
	while not stack.is_empty():
		var sp: Vector2i = stack.pop_back()
		var a: = pts[sp.x]
		var b: = pts[sp.y]
		var far: = -1
		var worst: = tol
		for i in range(sp.x + 1, sp.y):
			var d: = _seg_dist(pts[i], a, b)
			if d > worst:
				worst = d
				far = i
		if far >= 0:
			keep[far] = 1
			stack.append(Vector2i(sp.x, far))
			stack.append(Vector2i(far, sp.y))
	var out: = PackedVector2Array()
	for i in n:
		if keep[i] == 1:
			out.append(pts[i])
	return out





static func _vn(x: float, z: float, sd: int) -> float:
	var ix: = floori(x)
	var iz: = floori(z)
	var fx: = x - float(ix)
	var fz: = z - float(iz)
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	var o: = sd * 7919
	return lerpf(lerpf(_hh(ix + o, iz), _hh(ix + 1 + o, iz), fx), 
		lerpf(_hh(ix + o, iz + 1), _hh(ix + 1 + o, iz + 1), fx), fz)


static func _hh(a: int, b: int) -> float:
	var x: = (a * 73856093) ^ (b * 19349663)
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(x & 65535) / 65535.0





static func _hand(rng: RandomNumberGenerator) -> RandomNumberGenerator:
	var h: = RandomNumberGenerator.new()
	h.seed = rng.state ^ 99537382
	return h


func _add(r: Run, ln: FarmPlan.Line, d: float, lat: float) -> void :
	var p: = _farm.line_point(ln, d, lat)
	if not _inside(p):
		return

	if not r.pts.is_empty() and r.pts[r.pts.size() - 1].distance_to(p) < 0.3:
		return
	r.pts.append(p)




enum Style{ZIGZAG, SNAKE, BAYS, DRAWN, SAW, SQUARE}





func _stretch(r: Run, ln: FarmPlan.Line, d0: float, d1: float, base: float, 
		sgn: float) -> void :
	var roll: = _rng.randf()
	var style: = Style.ZIGZAG if roll < 0.46\
	else (Style.SNAKE if roll < 0.76 else Style.BAYS)
	lay(style, _rng, func(d: float, lat: float) -> void : _add(r, ln, d, lat), 
		d0, d1, base, sgn)












static func lay(style: int, rng: RandomNumberGenerator, put: Callable, d0: float, 
		d1: float, base: float, sgn: float) -> void :
	var hand: = _hand(rng)
	match style:
		Style.ZIGZAG:






			var a: = rng.randf_range(ZIG_AMP.x, ZIG_AMP.y)
			var side: = 1.0 if rng.randf() < 0.5 else -1.0
			var x: = d0
			var ak: = a * hand.randf_range(0.8, 1.2)
			var lean: = hand.randf_range(-0.38, 0.38)
			put.call(x, base + (ak + lean) * side)
			while x < d1:
				var leg: = rng.randf_range(ZIG_LEG.x, ZIG_LEG.y)
				var x0: = x
				x = minf(x + leg, d1)
				if x - x0 > 7.0 and hand.randf() < 0.35:
					var t: = hand.randf_range(0.35, 0.65)
					put.call(lerpf(x0, x, t), 
						base + (ak + lean * (1.0 - 2.0 * t) + hand.randf_range(-0.45, 0.45)) * side)
				put.call(x, base + (ak - lean) * side)
				if x >= d1:
					break
				x += 0.8 * hand.randf_range(0.7, 1.7)
				side = - side
				ak = a * hand.randf_range(0.8, 1.2)
				lean = hand.randf_range(-0.38, 0.38)
				put.call(x, base + (ak + lean) * side)
		Style.SNAKE:



			var lam: = rng.randf_range(WAVE_LEN.x, WAVE_LEN.y)
			var amp: = rng.randf_range(WAVE_AMP.x, WAVE_AMP.y)
			var ph: = rng.randf() * TAU
			var sw: = hand.randi_range(0, 9999)
			var x: = d0
			while x <= d1:
				var t: = (x - d0) / lam
				var k: = 0.55 + 0.9 * _vn(t * 0.7, 0.5, sw)
				var drift: = 1.6 * (_vn(t * 0.55, 3.5, sw + 1) - 0.5)
				put.call(x, base + amp * k * sin(TAU * t + ph + drift))
				x += 1.2
		Style.BAYS:



			var lb: = base - 0.5 * sgn
			var x: = d0
			put.call(x, lb)
			var next_bay: = x + rng.randf_range(3.0, BAY_EVERY.x)
			var blen: = BAY_LEN * hand.randf_range(0.8, 1.25)
			var bout: = BAY_OUT * hand.randf_range(0.75, 1.2)
			while x < d1:
				if next_bay + blen + 1.2 < d1:
					put.call(next_bay, lb)
					put.call(next_bay + 0.6, lb + bout * sgn)
					put.call(next_bay + 0.6 + blen, lb + bout * sgn
						* hand.randf_range(0.85, 1.15))
					put.call(next_bay + 1.2 + blen, lb)
					x = next_bay + 1.2 + blen
					next_bay = x + rng.randf_range(BAY_EVERY.x, BAY_EVERY.y)
					blen = BAY_LEN * hand.randf_range(0.8, 1.25)
					bout = BAY_OUT * hand.randf_range(0.75, 1.2)
				else:
					x = d1
					put.call(x, lb)
		Style.SAW:


			var a: = rng.randf_range(SAW_AMP.x, SAW_AMP.y)
			var side: = 1.0 if rng.randf() < 0.5 else -1.0
			var x: = d0
			put.call(x, base + a * side * hand.randf_range(0.85, 1.15))
			while x < d1:
				x = minf(x + rng.randf_range(SAW_LEG.x, SAW_LEG.y), d1)
				side = - side
				put.call(x, base + a * side * hand.randf_range(0.85, 1.15))
		Style.SQUARE:



			var a: = rng.randf_range(SQUARE_AMP.x, SQUARE_AMP.y)
			var side: = sgn if sgn != 0.0 else 1.0
			var x: = d0
			put.call(x, base + a * side)
			while x < d1:
				x = minf(x + rng.randf_range(SQUARE_LEG.x, SQUARE_LEG.y), d1)
				put.call(x, base + a * side * hand.randf_range(0.92, 1.08))
				if x >= d1:
					break
				x += 0.15
				side = - side
				put.call(x, base + a * side * hand.randf_range(0.92, 1.08))
		_:

			var x: = d0
			while x < d1:
				put.call(x, base)
				x += 1.2
			put.call(d1, base)










func dig_ring(centre: Vector2, radius: float, face: Vector2, rng: RandomNumberGenerator, 
		swing: = 1.0, arcs: = 4, gap: = 7.6) -> int:
	var base: = face.angle()
	var span: = TAU / float(arcs) - gap / radius
	var dug: = 0
	for k in arcs:
		var mid_a: = base + TAU * float(k) / float(arcs)
		var a0: = mid_a - span * 0.5
		var r: = _new_run(Kind.FIRE, FIRE_W, -1, Vector2.from_angle(mid_a))
		var put: = func(d: float, lat: float) -> void :
			var q: Vector2 = centre + Vector2.from_angle(a0 + d / radius) * (radius + lat * swing)
			if not r.pts.is_empty() and r.pts[r.pts.size() - 1].distance_to(q) < 0.3:
				return
			r.pts.append(q)
		var st: int = [Style.ZIGZAG, Style.BAYS, Style.SNAKE][rng.randi() % 3]
		lay(st, rng, put, 0.0, span * radius, 0.0, 1.0)
		_close(r)
		if runs.has(r):
			dug += 1
	_grid.clear()
	return dug
































func dig_strongpoint(c: Vector2, rng: RandomNumberGenerator, outer: float, 
		ok: Callable, bunker_th: = 0.0, bunkers: = 0) -> Dictionary:
	var out: = {"fires": [], "keep_runs": [], "starts": [], "o": c, "harm": [], 
		"bunker_runs": []}
	var n0: = runs.size()

	var o: = c + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.8, 2.4)
	var r0: = rng.randf_range(12.0, 13.6)
	var harm: Array = []
	for k: int in [1, 2, 3]:
		var amp: float = [rng.randf_range(0.05, 0.12), rng.randf_range(0.03, 0.08), 
			rng.randf_range(0.0, 0.045)][k - 1]
		harm.append([k, amp, rng.randf() * TAU])
	out["o"] = o
	out["harm"] = [r0, harm]


	var reach: = SP_SWING * ZIG_AMP.y + FIRE_W * 0.5 + 0.6
	var rad: = func(th: float) -> float:
		var r: = r0
		for h: Array in harm:
			r += r0 * float(h[1]) * sin(float(h[0]) * th + float(h[2]))
		var dir: = Vector2.from_angle(th)

		var oc: = o - c
		var b: = oc.dot(dir)
		var cc: = oc.length_squared()
		var hi: = - b + sqrt(maxf(b * b - cc + pow(outer - reach, 2.0), 0.0))
		var lo: = - b + sqrt(maxf(b * b - cc + pow(SP_INNER + reach, 2.0), 0.0))
		return clampf(r, lo, maxf(hi, lo))

	var n_gap: = 2 if rng.randf() < 0.55 else 3
	var gaps: Array = []
	var th0: = rng.randf() * TAU
	for i in n_gap:
		var share: = (float(i) + rng.randf_range(-0.22, 0.22)) / float(n_gap)
		gaps.append([th0 + TAU * share, rng.randf_range(SP_GAP.x, SP_GAP.y)])


	var whole: Array = []
	for i in n_gap:
		var g0: Array = gaps[i]
		var g1: Array = gaps[(i + 1) % n_gap]
		var a0: float = float(g0[0]) + float(g0[1]) * 0.5 / float(rad.call(g0[0]))
		var a1: float = float(g1[0]) - float(g1[1]) * 0.5 / float(rad.call(g1[0]))
		if i == n_gap - 1:
			a1 += TAU
		if a1 - a0 < 0.3:
			continue
		whole.append([a0, a1])








	var b_whole: = {}
	if bunkers > 0 and not whole.is_empty():
		var score: = func(k: int, facing: float) -> float:
			var mid: = (float(whole[k][0]) + float(whole[k][1])) * 0.5
			var len: = (float(whole[k][1]) - float(whole[k][0])) * r0
			return facing * cos(wrapf(mid - bunker_th, - PI, PI)) + minf(len, 30.0) / 30.0 * 1.6
		var best_k: = 0
		var best_s: = - INF
		for k in whole.size():
			var sc: float = score.call(k, 1.0)
			if sc > best_s:
				best_s = sc
				best_k = k
		b_whole[best_k] = true
		if bunkers > 1 and whole.size() > 1:
			var far_k: = -1
			var far_s: = - INF
			for k in whole.size():
				var sc: float = score.call(k, -1.0)
				if k != best_k and sc > far_s:
					far_s = sc
					far_k = k
			if far_k >= 0:
				b_whole[far_k] = true

	var arcs: Array = []
	var straight: = {}
	for i in whole.size():
		var a0: float = whole[i][0]
		var a1: float = whole[i][1]
		var len: = (a1 - a0) * r0
		if not b_whole.has(i) and len > SP_SPLIT and rng.randf() < 0.6:
			var cut: = lerpf(a0, a1, rng.randf_range(0.35, 0.65))
			var half_g: = rng.randf_range(1.5, 2.3) / r0
			arcs.append([a0, cut - half_g])
			arcs.append([cut + half_g, a1])
		else:
			if b_whole.has(i):
				straight[arcs.size()] = true
			arcs.append([a0, a1])

	var tail_k: = rng.randi() % arcs.size() if rng.randf() < SP_TAIL and not arcs.is_empty() else -1
	var fires: Array = []
	for k in arcs.size():
		var a0: float = arcs[k][0]
		var a1: float = arcs[k][1]
		var mid_a: = (a0 + a1) * 0.5
		var r: = _new_run(Kind.FIRE, FIRE_W, -1, Vector2.from_angle(mid_a))
		var r_mean: = 0.0
		for j in 5:
			r_mean += float(rad.call(lerpf(a0, a1, float(j) / 4.0))) * 0.2
		var put: = func(d: float, lat: float) -> void :
			var th: = a0 + d / r_mean
			var q: Vector2 = o + Vector2.from_angle(th) * (float(rad.call(th)) + lat * SP_SWING)
			if not r.pts.is_empty() and r.pts[r.pts.size() - 1].distance_to(q) < 0.3:
				return
			r.pts.append(q)
		var roll: = rng.randf()
		var st: = Style.ZIGZAG if roll < 0.45 else (Style.SNAKE if roll < 0.75 else Style.BAYS)
		var arc_len: = (a1 - a0) * r_mean
		if straight.has(k):






			var p0: Vector2 = o + Vector2.from_angle(a0) * float(rad.call(a0))
			var p1: Vector2 = o + Vector2.from_angle(a1) * float(rad.call(a1))
			var am: = lerpf(a0, a1, rng.randf_range(0.38, 0.62))
			var pm: Vector2 = o + Vector2.from_angle(am) * float(rad.call(am))
			var chord: = p0.lerp(p1, (am - a0) / maxf(a1 - a0, 0.0001))
			var kk: = rng.randf_range(0.35, 0.65)
			var bend: = pm.lerp(chord, kk)
			var keep_d: = SP_INNER + reach + 0.5
			for _i in 6:
				if _seg_dist(c, p0, bend) >= keep_d and _seg_dist(c, bend, p1) >= keep_d:
					break
				kk *= 0.55
				bend = pm.lerp(chord, kk)
			var l0: = p0.distance_to(bend)
			var put_legs: = func(d: float, _lat: float) -> void :
				var q: = p0.lerp(bend, clampf(d / maxf(l0, 0.0001), 0.0, 1.0)) if d <= l0\
				else bend.lerp(p1, clampf((d - l0) / maxf(p1.distance_to(bend), 0.0001), 0.0, 1.0))
				if not r.pts.is_empty() and r.pts[r.pts.size() - 1].distance_to(q) < 0.3:
					return
				r.pts.append(q)
			lay(Style.DRAWN, rng, put_legs, 0.0, l0 + bend.distance_to(p1), 0.0, 1.0)
		else:
			lay(st, rng, put, 0.0, arc_len, 0.0, 1.0)
		if k == tail_k and r.pts.size() >= 2:
			_strong_tail(r, o, a1, rng, ok, n0)
		_close(r)
		if runs.has(r):
			fires.append(r)
			if straight.has(k):
				out["bunker_runs"].append(r)
	out["fires"] = fires
	out["gaps"] = gaps
	if UserArgs.args.has("--sitelog"):
		var desc: PackedStringArray = []
		for k in arcs.size():
			desc.append("%.0f..%.0f deg" % [rad_to_deg(float(arcs[k][0])), rad_to_deg(float(arcs[k][1]))])
		var lens: PackedStringArray = []
		for r: Run in fires:
			var l: = 0.0
			for i in r.pts.size() - 1:
				l += r.pts[i].distance_to(r.pts[i + 1])
			lens.append("%.0f m" % l)
		print("[sitelog] strongpoint r0 %.1f, %d gaps, arcs %s, fire runs %s, tail on %d"
			%[r0, n_gap, ", ".join(desc), ", ".join(lens), tail_k])
	if fires.is_empty():
		_grid.clear()
		return out




	var keep_runs: Array = []
	var order: = range(fires.size())
	_shuffle(order, rng)

	var b_runs: Array = out["bunker_runs"]
	order.sort_custom( func(i: int, j: int) -> bool:
		return int(b_runs.has(fires[i])) < int(b_runs.has(fires[j])))
	var first: Run = fires[order[0]]
	var bear: = (first.pts[first.pts.size() / 2] - c).angle()
	var cd: = c + Vector2.from_angle(bear + rng.randf_range(-0.5, 0.5))\
	* rng.randf_range(SP_KEEP_D.x, SP_KEEP_D.y)
	var comms_n: = 1 if rng.randf() < 0.55 or fires.size() < 2 else 2
	var starts: Array[Vector2] = []
	for i in comms_n:
		var fr: Run = fires[order[i]]


		var best: = Vector2.INF
		var best_s: = - INF
		for q in fr.pts:
			var off: = absf(wrapf((q - c).angle() - (cd - c).angle(), - PI, PI))
			var s: = - absf(off - SP_COMMS_OFF) - 0.05 * absf(q.distance_to(cd) - 11.0)
			if s > best_s:
				best_s = s
				best = q
		if best == Vector2.INF:
			continue
		var end: = cd + (best - cd).normalized() * (0.4 if i == 0 else 0.6)
		var cr: = _strong_comms(best, end, c, rng)
		if cr != null:
			keep_runs.append(cr)
			starts.append(best)
	if not keep_runs.is_empty():
		var ring: = _new_run(Kind.PIT, 0.0, -1, (cd - c).normalized())
		ring.closed = true
		var pts: = PackedVector2Array()
		for kk in 18:
			var a: = TAU * float(kk) / 18.0
			pts.append(cd + Vector2(cos(a), sin(a)) * PIT_R)
		ring.pts = pts
		_settle(ring)
		runs.append(ring)
		keep_runs.append(ring)
	out["starts"] = starts
	var dug_at: Array[Vector2] = [cd]
	var saps: = 1 if rng.randf() < 0.5 else 2
	for i in saps:
		var fr: Run = fires[order[(i + 1) % fires.size()]]
		var q: = fr.pts[clampi(int(fr.pts.size() * rng.randf_range(0.25, 0.75)), 0, fr.pts.size() - 1)]
		if b_runs.has(fr):
			continue
		var outw: = (q - o).normalized()
		var pit: = q + outw * rng.randf_range(6.2, 7.6) + outw.orthogonal() * rng.randf_range(-1.2, 1.2)
		var clear: = true
		for e in dug_at + starts:
			clear = clear and (e as Vector2).distance_to(q) > 5.0
		if not clear or not bool(ok.call(pit, PIT_R + 1.5)) or _foreign_near(pit, PIT_R + 2.0, n0):
			continue
		var sp: = _new_run(Kind.SAP, SAP_W, -1, outw)
		sp.pts = PackedVector2Array([q, pit])
		_settle(sp, JOIN_HOLD)
		runs.append(sp)
		var ring: = _new_run(Kind.PIT, 0.0, -1, outw)
		ring.closed = true
		var pts: = PackedVector2Array()
		for kk in 18:
			var a: = TAU * float(kk) / 18.0
			pts.append(pit + Vector2(cos(a), sin(a)) * PIT_R)
		ring.pts = pts
		_settle(ring)
		runs.append(ring)



	if rng.randf() < SP_FORWARD:
		_strong_forward(o, rad, fires, rng, ok, n0, c)
	out["keep_runs"] = keep_runs
	_grid.clear()
	return out






func _strong_forward(o: Vector2, rad: Callable, fires: Array, rng: RandomNumberGenerator, 
		ok: Callable, n0: int, c: Vector2) -> void :
	var out: = rng.randf_range(SP_FWD_OUT.x, SP_FWD_OUT.y)
	var len: = rng.randf_range(SP_FWD_LEN.x, SP_FWD_LEN.y)
	var best_th: = INF
	var best_n: = 0
	for k in 24:
		var th: = TAU * (float(k) + rng.randf()) / 24.0
		var r_th: float = float(rad.call(th)) + out
		var good: = 0
		for j in 7:
			var t: = th + (float(j) / 6.0 - 0.5) * len / r_th
			var q: Vector2 = o + Vector2.from_angle(t) * (float(rad.call(t)) + out)
			if bool(ok.call(q, FIRE_W + 1.2)) and not _foreign_near(q, FIRE_W + 2.0, n0):
				good += 1
		if good > best_n or (good == best_n and rng.randf() < 0.3):
			best_n = good
			best_th = th
	if best_n < 7:
		return
	var r_b: float = float(rad.call(best_th)) + out
	var a0: = best_th - len * 0.5 / r_b
	var fr: = _new_run(Kind.FIRE, FIRE_W, -1, Vector2.from_angle(best_th))
	var put: = func(d: float, lat: float) -> void :
		var th: = a0 + d / r_b
		var q: Vector2 = o + Vector2.from_angle(th) * (float(rad.call(th)) + out + lat * SP_SWING)
		if not fr.pts.is_empty() and fr.pts[fr.pts.size() - 1].distance_to(q) < 0.3:
			return
		fr.pts.append(q)
	lay(Style.ZIGZAG if rng.randf() < 0.6 else Style.BAYS, rng, put, 0.0, len, 0.0, 1.0)
	_close(fr)
	if not runs.has(fr):
		return

	var m: = fr.pts[fr.pts.size() / 2]
	var best: = Vector2.INF
	for f: Run in fires:
		for q in f.pts:
			if best == Vector2.INF or q.distance_to(m) < best.distance_to(m):
				best = q
	if best == Vector2.INF or best.distance_to(m) < 3.0:
		return
	var link: = _new_run(Kind.COMMS, COMMS_W, -1, (m - best).normalized())
	var dir: = (m - best).normalized()
	var steps: = maxi(3, int(best.distance_to(m) / 1.0))
	var bend: = rng.randf_range(-0.8, 0.8)
	for i in steps + 1:
		var f: = float(i) / float(steps)
		link.pts.append(best.lerp(m, f) + dir.orthogonal() * bend * sin(PI * f))
	link.pts = naturalise(link.pts, JOIN_HOLD, JOIN_HOLD)
	runs.append(link)




const SP_FORWARD: = 0.65
const SP_FWD_OUT: = Vector2(7.5, 9.5)
const SP_FWD_LEN: = Vector2(10.0, 16.0)




static func strong_radius(info: Dictionary, th: float) -> float:
	var h: Array = info.get("harm", [])
	if h.size() < 2:
		return 13.0
	var r0: float = h[0]
	var r: = r0
	for e: Array in h[1]:
		r += r0 * float(e[1]) * sin(float(e[0]) * th + float(e[2]))
	return r




const SP_SWING: = 0.8


const SP_INNER: = 4.6

const SP_GAP: = Vector2(5.0, 9.0)


const SP_SPLIT: = 26.0

const SP_TAIL: = 0.75
const SP_TAIL_LEN: = Vector2(9.0, 22.0)


const SP_KEEP_D: = Vector2(7.0, 8.2)
const SP_COMMS_OFF: = 1.05






func _strong_tail(r: Run, o: Vector2, a_end: float, rng: RandomNumberGenerator, 
		ok: Callable, n0: int) -> void :
	var last: = r.pts[r.pts.size() - 1]
	var prev: = r.pts[maxi(r.pts.size() - 4, 0)]
	var head: = (last - prev).normalized()
	if head == Vector2.ZERO:
		head = Vector2.from_angle(a_end + PI * 0.5)

	var outw: = (last - o).normalized()
	head = (head + outw * rng.randf_range(0.35, 0.8)).normalized()
	var want: = rng.randf_range(SP_TAIL_LEN.x, SP_TAIL_LEN.y)
	var turn: = rng.randf_range(-0.025, 0.025)
	var q: = last
	var walked: = 0.0
	var out0: = last.distance_to(o)
	while walked < want:
		head = head.rotated(turn + rng.randf_range(-0.02, 0.02))
		var nq: = q + head * 1.2

		if nq.distance_to(o) < out0 - 0.5:
			break
		if not bool(ok.call(nq, FIRE_W + 1.0)) or _foreign_near(nq, FIRE_W + 2.0, n0):
			break
		r.pts.append(nq)
		q = nq
		walked += 1.2






func _strong_comms(a: Vector2, b: Vector2, c: Vector2, rng: RandomNumberGenerator) -> Run:
	var len: = a.distance_to(b)
	if len < 6.0:
		return null
	var dir: = (b - a) / len
	var side: = dir.orthogonal()

	var mid: = (a + b) * 0.5
	var sgn: = 1.0 if (mid - c).dot(side) >= 0.0 else -1.0
	var bow: = sgn * rng.randf_range(1.2, 2.6)
	var r: = _new_run(Kind.COMMS, COMMS_W, -1, side * sgn)
	var amp: = rng.randf_range(0.35, 0.75)
	var lam: = rng.randf_range(5.0, 8.0)
	var ph: = rng.randf() * TAU
	var steps: = maxi(6, int(len / 1.1))
	for i in steps + 1:
		var f: = float(i) / float(steps)
		var wig: = amp * sin(TAU * f * len / lam + ph) * sin(PI * f)
		var q: = a + dir * (len * f) + side * (bow * sin(PI * f) + wig)

		var to_c: = q - c
		var need: = SP_INNER + COMMS_W * 0.5 + 0.4
		if to_c.length() < need and f > 0.0 and f < 1.0:
			q = c + to_c.normalized() * need
		if r.pts.is_empty() or r.pts[r.pts.size() - 1].distance_to(q) >= 0.3:
			r.pts.append(q)
	_close(r, JOIN_HOLD)
	return r if runs.has(r) else null




func _foreign_near(p: Vector2, margin: float, n0: int) -> bool:
	for i in mini(n0, runs.size()):
		var r: Run = runs[i]
		if r.pts.is_empty():
			continue
		if r.closed:
			if r.pts[0].distance_to(p) < margin + 6.0:
				return true
			continue
		for j in r.pts.size() - 1:
			var a: = r.pts[j]
			if absf(a.x - p.x) > 40.0 or absf(a.y - p.y) > 40.0:
				continue
			if _seg_dist(p, a, r.pts[j + 1]) < r.width * 0.5 + margin:
				return true
	return false


static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void :
	for i in range(a.size() - 1, 0, -1):
		var j: = rng.randi() % (i + 1)
		var t = a[i]
		a[i] = a[j]
		a[j] = t



func _on_fire(fires: Array, p: Vector2) -> Vector2:
	var best: = p
	var gap: = 9.0
	for r: Run in fires:
		for q in r.pts:
			var d: = q.distance_to(p)
			if d < gap:
				gap = d
				best = q
	return best




func _comms(ln: FarmPlan.Line, d: float, base: float, rear: float, sgn: float, 
		team: int, front: Vector2, fires: Array) -> void :
	var start: = _on_fire(fires, _farm.line_point(ln, d, base))
	if start == _farm.line_point(ln, d, base):
		return
	var r: = _new_run(Kind.COMMS, COMMS_W, team, front)
	r.pts.append(start)
	var bow: = _rng.randf_range(-5.0, 5.0)
	var steps: = 9
	for i in range(1, steps + 1):
		var f: = float(i) / float(steps)
		_add(r, ln, d + bow * sin(PI * f), lerpf(base, rear, f))
	_close(r, JOIN_HOLD)
	if r.pts.size() < 2:
		return

	var at: = _farm.line_point(ln, d, rear - sgn * 1.2)
	if not _inside(at):
		return
	var along: = (_farm.line_point(ln, d + 1.0, rear) - _farm.line_point(ln, d, rear)).normalized()
	var across: = Vector2( - along.y, along.x)
	var hx: = DUGOUT_SIZE.x * 0.5
	var hy: = DUGOUT_SIZE.y * 0.5
	var dug: = _new_run(Kind.DUGOUT, 0.0, team, front)
	dug.closed = true
	dug.pts = PackedVector2Array([at - along * hy - across * hx, 
		at + along * hy - across * hx, at + along * hy + across * hx, 
		at - along * hy + across * hx])
	_settle(dug)
	runs.append(dug)




func _sap(ln: FarmPlan.Line, d: float, base: float, sgn: float, team: int, 
		front: Vector2, fires: Array) -> void :
	var start: = _on_fire(fires, _farm.line_point(ln, d, base + 2.0 * sgn))
	if start == _farm.line_point(ln, d, base + 2.0 * sgn):
		return
	var pit: = _farm.line_point(ln, d + _rng.randf_range(-1.5, 1.5), 
		sgn * (ln.width * 0.5 + 0.3))





	const PIT_EARTH: = 1.4
	var need: = PIT_R + FIRE_W * 0.5 + PIT_EARTH
	var gap: = func(p: Vector2) -> float:
		var g: = INF
		for fr: Run in fires:
			for i in fr.pts.size() - 1:
				var a: = fr.pts[i]
				var b: = fr.pts[i + 1]
				if (absf(a.x - p.x) > 14.0 and absf(b.x - p.x) > 14.0)\
				or (absf(a.y - p.y) > 14.0 and absf(b.y - p.y) > 14.0):
					continue
				g = minf(g, _seg_dist(p, a, b))
		return g
	var pushes: = 0
	while float(gap.call(pit)) < need and pushes < 6:
		pit += front * 0.5
		pushes += 1
	if float(gap.call(pit)) < need:
		return
	if not _inside(pit) or start.distance_to(pit) < 2.0:
		return
	var r: = _new_run(Kind.SAP, SAP_W, team, front)
	r.pts = PackedVector2Array([start, pit])
	_settle(r, JOIN_HOLD)
	runs.append(r)
	var ring: = _new_run(Kind.PIT, 0.0, team, front)
	ring.closed = true
	var pts: = PackedVector2Array()
	for k in 18:
		var a: = TAU * float(k) / 18.0
		pts.append(pit + Vector2(cos(a), sin(a)) * PIT_R)
	ring.pts = pts
	_settle(ring)
	runs.append(ring)












var wire_pts: = PackedVector2Array()
var mine_pts: = PackedVector2Array()
var trap_pts: = PackedVector2Array()





var wire_lines: Array[PackedVector2Array] = []
var trap_lines: Array[PackedVector2Array] = []



var net_lines: Array[PackedVector2Array] = []




func net_team(_i: int) -> int:
	return -1



var nest_sites: Array = []

var wreck_sites: Array = []

var rock_sites: Array = []




const WIRE_OUT: = Vector2(13.0, 19.0)
const WIRE_STRETCH: = Vector2(34.0, 80.0)
const WIRE_GAP: = Vector2(9.0, 18.0)


const MINE_CLUSTERS: = Vector2i(6, 10)
const MINES_PER: = Vector2i(4, 8)
const MINE_OUT: = Vector2(24.0, 75.0)

const NESTS_PER_BELT: = Vector2i(3, 5)
const WRECKS: = Vector2i(6, 10)

const ROCKS: = 90

const PITCH: = 3.6


func _plan_defences() -> void :
	wire_pts = PackedVector2Array()
	mine_pts = PackedVector2Array()
	trap_pts = PackedVector2Array()
	wire_lines.clear()
	trap_lines.clear()
	net_lines.clear()
	nest_sites.clear()
	wreck_sites.clear()
	rock_sites.clear()
	var belts: Array = []
	for ln in _farm.lines:
		if ln.belt >= 0 and ln.pts.size() >= 4:
			belts.append(ln)
			_defend_belt(ln)
	_plan_wrecks(belts)
	_plan_rocks()


func _front_of(ln: FarmPlan.Line) -> Vector2:
	return _farm.n if ln.belt == 0 else - _farm.n



func _lat_sign(ln: FarmPlan.Line, front: Vector2) -> float:
	var mid: = ln.length * 0.5
	return 1.0 if (_farm.line_point(ln, mid, 1.0) - _farm.line_point(ln, mid, 0.0)).dot(front) >= 0.0\
	else -1.0









const HOT_SHARE: = 0.7


const HOT_SPAN: = 160.0
const WRECK_SPAN: = 240.0

const WIRE_SECOND: = Vector2(6.0, 9.0)




func _hot_along(ln: FarmPlan.Line) -> float:
	if _farm.squares.size() < 3:
		return -1.0
	var mid: = Vector2(_farm.squares[0].x, _farm.squares[0].z)
	var line_mid: = _farm.line_point(ln, ln.length * 0.5, 0.0)
	var own: = Vector2(_farm.squares[1].x, _farm.squares[1].z)
	var other: = Vector2(_farm.squares[2].x, _farm.squares[2].z)
	if other.distance_to(line_mid) < own.distance_to(line_mid):
		own = other
	var best: = -1.0
	var gap: = INF
	var d: = 0.0
	while d <= ln.length:
		var p: = _farm.line_point(ln, d, 0.0)
		var g: = Geometry2D.get_closest_point_to_segment(p, mid, own).distance_to(p)
		if g < gap:
			gap = g
			best = d
		d += 4.0
	return best




func _along(ln: FarmPlan.Line, hot: float, margin: float) -> float:
	if hot >= 0.0 and _rng.randf() < HOT_SHARE:
		return clampf(hot + _rng.randf_range( - HOT_SPAN, HOT_SPAN), margin, 
			ln.length - margin)
	return _rng.randf_range(margin, ln.length - margin)




func _wire_row(ln: FarmPlan.Line, sgn: float, out: float, from: float, 
		to: float) -> void :
	var d: = from + _rng.randf_range(0.0, 20.0)
	while d < to:
		var stop: = minf(d + _rng.randf_range(WIRE_STRETCH.x, WIRE_STRETCH.y), to)
		var x: = d
		var run: = PackedVector2Array()
		while x < stop:
			var at: = _farm.line_point(ln, x, sgn * (out + sin(x * 0.07) * 1.5))
			if _inside(at) and not _farm.gap_at(ln, _farm.line_point(ln, x, 0.0)):
				wire_pts.append(at)
				run.append(at)
			else:
				_close_run(run, wire_lines)
				run = PackedVector2Array()
			x += PITCH
		_close_run(run, wire_lines)
		d = stop + _rng.randf_range(WIRE_GAP.x, WIRE_GAP.y)



static func _close_run(run: PackedVector2Array, into: Array[PackedVector2Array]) -> void :
	if run.size() >= 2:
		into.append(run)


func _defend_belt(ln: FarmPlan.Line) -> void :
	var front: = _front_of(ln)
	var sgn: = _lat_sign(ln, front)
	var edge: = ln.width * 0.5
	var hot: = _hot_along(ln)


	var out: = edge + _rng.randf_range(WIRE_OUT.x, WIRE_OUT.y)
	_wire_row(ln, sgn, out, 5.0, ln.length - 5.0)
	if hot >= 0.0:
		_wire_row(ln, sgn, out + _rng.randf_range(WIRE_SECOND.x, WIRE_SECOND.y), 
			maxf(hot - HOT_SPAN, 5.0), minf(hot + HOT_SPAN, ln.length - 5.0))

	for _c in _scaled(_rng.randi_range(MINE_CLUSTERS.x, MINE_CLUSTERS.y), 2):
		var c: = _farm.line_point(ln, _along(ln, hot, 20.0), 
			sgn * (edge + _rng.randf_range(MINE_OUT.x, MINE_OUT.y)))
		for _m in _rng.randi_range(MINES_PER.x, MINES_PER.y):
			var p: = c + Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-8.0, 8.0))
			if _inside(p):
				mine_pts.append(p)


	var g: = 0.0
	while g < ln.length:
		if not _farm.gap_at(ln, _farm.line_point(ln, g, 0.0)):
			g += 2.0
			continue
		var g0: = g
		while g < ln.length and _farm.gap_at(ln, _farm.line_point(ln, g, 0.0)):
			g += 2.0
		var mid: = (g0 + g) * 0.5
		for k in 3:
			var at: = _farm.line_point(ln, mid + (float(k) - 1.0) * PITCH, 
				sgn * (edge + 1.5))
			if _inside(at):
				trap_pts.append(at)


		var trun: = PackedVector2Array()
		var tx: = mid - PITCH * 1.5
		while tx <= mid + PITCH * 1.5 + 0.01:
			var tat: = _farm.line_point(ln, tx, sgn * (edge + 1.5))
			if _inside(tat):
				trun.append(tat)
			else:
				_close_run(trun, trap_lines)
				trun = PackedVector2Array()
			tx += 1.0
		_close_run(trun, trap_lines)
		var on_track: = _farm.line_point(ln, mid, sgn * (edge + 12.0))
		if _inside(on_track):
			mine_pts.append(on_track)


	var want: = _scaled(_rng.randi_range(NESTS_PER_BELT.x, NESTS_PER_BELT.y), 2)
	var placed: = 0
	var tries: = 0
	while placed < want and tries < 60:
		tries += 1
		var nd: = _along(ln, hot, 15.0)
		if _gap_between(ln, nd - 10.0, nd + 10.0):
			continue
		for lat: float in [edge + 2.4, edge + 3.6, edge - 1.0]:
			var p: = _farm.line_point(ln, nd, sgn * lat)
			var back: = p - front * 0.62
			if _inside(p) and not near(p, 2.0) and not near(back, 1.0)\
			and _clear_of(nest_sites, p, 30.0):
				nest_sites.append([p, front])
				placed += 1
				break




func _plan_wrecks(belts: Array) -> void :
	if belts.size() < 2:
		return
	var l0: FarmPlan.Line = belts[0]
	var l1: FarmPlan.Line = belts[1]
	var a: = l0.pts[l0.pts.size() / 2].dot(_farm.n)
	var b: = l1.pts[l1.pts.size() / 2].dot(_farm.n)
	var lo: = minf(a, b) + 25.0
	var hi: = maxf(a, b) - 25.0
	if hi <= lo:
		return
	var kinds: = [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.BMP, Vehicle.Kind.TANK]



	var toward: = _farm.n * signf(a - b)
	var ahead: = atan2(toward.x, toward.y)

	var lane: = Vector2(_farm.squares[0].x, _farm.squares[0].z).dot(_farm.u)\
	if not _farm.squares.is_empty() else INF
	var want: = _scaled(_rng.randi_range(WRECKS.x, WRECKS.y), 3)
	var tries: = 0
	while wreck_sites.size() < want and tries < 300:
		tries += 1
		var t: = _rng.randf_range( - _farm.half * 0.8, _farm.half * 0.8)
		if lane != INF and _rng.randf() < HOT_SHARE:
			t = clampf(lane + _rng.randf_range( - WRECK_SPAN, WRECK_SPAN), 
				- _farm.half * 0.8, _farm.half * 0.8)
		var p: = _farm.n * _rng.randf_range(lo, hi) + _farm.u * t
		if not _inside(p) or near(p, 8.0) or not _clear_of(wreck_sites, p, 25.0):
			continue
		if _farm.kind_at(Vector3(p.x, 0.0, p.y)) == FarmPlan.Kind.HEDGE:
			continue

		if StreetProps.clear_roads() and (_farm.kind_at(Vector3(p.x, 0.0, p.y)) == FarmPlan.Kind.NONE
				or _near_road(p, 9.0)):
			continue

		var r: = _rng.randf()
		var yaw: = ahead + (PI + (r - 0.1) * 4.0 if r < 0.2 else (r - 0.6) * 1.6)
		wreck_sites.append([p, yaw, kinds[_rng.randi() % kinds.size()]])



func _near_road(p: Vector2, r: float) -> bool:
	for pts: PackedVector2Array in _farm.front_roads:
		for k in range(1, pts.size()):
			var a: Vector2 = pts[k - 1]
			var b: Vector2 = pts[k]
			if p.x < minf(a.x, b.x) - r or p.x > maxf(a.x, b.x) + r\
			or p.y < minf(a.y, b.y) - r or p.y > maxf(a.y, b.y) + r:
				continue
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < r:
				return true
	return false




func _plan_rocks() -> void :
	var tries: = 0
	var want: = _scaled(ROCKS, 20)
	while rock_sites.size() < want and tries < want * 8:
		tries += 1
		var ln: FarmPlan.Line = _farm.lines[_rng.randi() % _farm.lines.size()]
		var d: = _rng.randf_range(5.0, ln.length - 5.0)
		var side: = 1.0 if _rng.randf() < 0.5 else -1.0
		var p: = _farm.line_point(ln, d, side * ln.width * _rng.randf_range(0.3, 0.62))
		if not _inside(p) or near(p, 3.5)\
		or _farm.gap_at(ln, _farm.line_point(ln, d, 0.0))\
		or not _clear_of(rock_sites, p, 6.0):
			continue
		rock_sites.append([p, _rng.randf_range(1.0, 2.1)])








func took_runs() -> void :
	if UserArgs.args.has("--oldrocksites"):
		return
	_grid.clear()
	rock_sites = rock_sites.filter( func(s: Array) -> bool:
		return not near(s[0], 3.5 + float(s[1]) * 0.6))
	wreck_sites = wreck_sites.filter( func(s: Array) -> bool:
		return not near(s[0], 8.0))


static func _clear_of(list: Array, p: Vector2, d: float) -> bool:
	for e: Array in list:
		if (e[0] as Vector2).distance_to(p) < d:
			return false
	return true





func release() -> void :
	_farm = null
