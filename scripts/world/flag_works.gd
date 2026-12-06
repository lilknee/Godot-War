class_name FlagWorks
extends RefCounted






























static var on: bool = not UserArgs.args.has("--oldflagrings")


static var salt: = 0








static func sync(c: MatchConfig) -> void :
	if c == null or not on:
		salt = 0
		return
	var a: PackedStringArray = UserArgs.args
	var seeded: = a.has("--nomenu")
	for s in a:
		if s.begins_with("--seed=") or s.begins_with("--mapseed="):
			seeded = true
	var loop: = Engine.get_main_loop()
	if loop != null and loop.get_script() != null:
		seeded = true
	if not seeded and not Net.is_client() and c.mode != MatchConfig.Mode.CAMPAIGN and not c.backdrop:
		c.flag_deal = 1 + randi() % 999983
	salt = int(c.flag_deal)

enum Kind{RING, REDOUBT, TRIANGLE, HORSESHOE, SPIRAL, LINES, DOUBLE, CRESCENTS, BLOB, FLECHES}
const NAMES: Array[String] = ["ring", "redoubt", "triangle", "horseshoe", "spiral", "two lines", "double ring", 
	"crescents", "war-left", "fleches"]


const SWING: = 0.75


const INNER: = 6.2
const OUT_PAST: = 9.0


const FULL: = 0.654

const LINK_MIN: = 4.0
const GAP: = 7.6




static func deal(n: int, rng: RandomNumberGenerator) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var deck: Array = []
	while out.size() < n:
		if deck.is_empty():
			deck = range(Kind.size())
			FrontWorks._shuffle(deck, rng)
			if not out.is_empty() and deck.size() > 1 and int(deck[0]) == out[out.size() - 1]:
				var t = deck[0]
				deck[0] = deck[1]
				deck[1] = t
		out.append(int(deck.pop_front()))
	return out






static func dig(w: FrontWorks, kind: int, c: Vector2, rr: float, rng: RandomNumberGenerator, 
		ok: Callable) -> Dictionary:
	var st: = {"w": w, "c": c, "rr": rr, "ok": ok, "planned": 0.0, "dug": 0.0, "runs": [], "extent": 0.0}
	match kind:
		Kind.REDOUBT:
			_redoubt(st, rng)
		Kind.TRIANGLE:
			_triangle(st, rng)
		Kind.HORSESHOE:
			_horseshoe(st, rng)
		Kind.SPIRAL:
			_spiral(st, rng)
		Kind.LINES:
			_lines(st, rng)
		Kind.DOUBLE:
			_double(st, rng)
		Kind.CRESCENTS:
			_crescents(st, rng)
		Kind.FLECHES:
			_fleches(st, rng)
		_:
			_blob(st, rng)
	w._grid.clear()
	var planned: float = st.planned
	return {"dug": FULL * float(st.dug) / planned if planned > 0.0 else 0.0, "runs": st.runs, "extent": st.extent}






static func _redoubt(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var turn: = rng.randf() * TAU
	var h: = rr * rng.randf_range(0.76, 0.82)
	var styles: Array[int] = [FrontWorks.Style.SQUARE, FrontWorks.Style.ZIGZAG, FrontWorks.Style.BAYS, 
		FrontWorks.Style.SAW, FrontWorks.Style.SQUARE, FrontWorks.Style.DRAWN]
	for k in 4:
		var n: = Vector2.from_angle(turn + TAU * float(k) / 4.0 + rng.randf_range(-0.07, 0.07))
		var u: = n.orthogonal()
		var hk: = maxf(h * rng.randf_range(0.93, 1.07), INNER + 2.2)
		var g0: = rng.randf_range(3.0, 4.6)
		var g1: = rng.randf_range(3.0, 4.6)
		var p0: = c + n * hk - u * (h - g0)
		var pts: = _along(_line(p0, u, n), 2.0 * h - g0 - g1, styles[rng.randi() % styles.size()], rng, SWING)
		_fire(st, pts, n)



static func _triangle(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var turn: = rng.randf() * TAU
	var ri: = maxf(rr * rng.randf_range(0.58, 0.64), 8.0)
	var half: = ri * tan(PI / 3.0)
	var styles: Array[int] = [FrontWorks.Style.BAYS, FrontWorks.Style.SAW, FrontWorks.Style.ZIGZAG]
	for k in 3:
		var n: = Vector2.from_angle(turn + TAU * float(k) / 3.0 + rng.randf_range(-0.08, 0.08))
		var u: = n.orthogonal()
		var g0: = rng.randf_range(4.0, 5.6)
		var g1: = rng.randf_range(4.0, 5.6)
		var p0: = c + n * (ri * rng.randf_range(0.95, 1.06)) - u * (half - g0)
		var pts: = _along(_line(p0, u, n), 2.0 * half - g0 - g1, styles[rng.randi() % styles.size()], rng, 0.5)
		_fire(st, pts, n)




static func _horseshoe(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var open: = rng.randf() * TAU
	var span: = rng.randf_range(4.35, 4.95)
	var r: = rr * rng.randf_range(0.93, 1.0)
	var a0: = open + (TAU - span) * 0.5
	var styles: Array[int] = [FrontWorks.Style.ZIGZAG, FrontWorks.Style.SNAKE, FrontWorks.Style.BAYS]
	var pts: = _along(_arc(c, r, a0, 1.0), span * r, styles[rng.randi() % styles.size()], rng, SWING)
	if rng.randf() < 0.66:
		var parts: = _break(pts, rng.randf_range(0.34, 0.66), rng.randf_range(3.0, 4.4))
		for part: PackedVector2Array in parts:
			_fire(st, part, _out(c, part))
	else:
		_fire(st, pts, Vector2.from_angle(open + PI))
	var m: = Vector2.from_angle(open)
	var d_in: = maxf(r * rng.randf_range(0.52, 0.66), INNER + 1.6)
	var hl: = rng.randf_range(4.2, 5.4)
	var stop_styles: Array[int] = [FrontWorks.Style.DRAWN, FrontWorks.Style.BAYS]
	var stop: = _along(_line(c + m * d_in - m.orthogonal() * hl, m.orthogonal(), m), 2.0 * hl, 
		stop_styles[rng.randi() % 2], rng, 0.5)
	_fire(st, stop, m, false)




static func _spiral(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var turns: = rng.randf_range(1.25, 1.45)
	var dir: = 1.0 if rng.randf() < 0.5 else -1.0
	var r_out: = rr * rng.randf_range(0.96, 1.0)
	var r_in: = maxf(rr * 0.52, INNER + 1.4)
	var a0: = rng.randf() * TAU
	var total: = turns * TAU

	var ths: = PackedFloat32Array([0.0])
	var lens: = PackedFloat32Array([0.0])
	var prev: = c + Vector2.from_angle(a0) * r_out
	var steps: = int(ceil(total / 0.06))
	for i in range(1, steps + 1):
		var th: = total * float(i) / float(steps)
		var q: = c + Vector2.from_angle(a0 + dir * th) * lerpf(r_out, r_in, th / total)
		lens.append(lens[lens.size() - 1] + prev.distance_to(q))
		ths.append(th)
		prev = q
	var length: float = lens[lens.size() - 1]
	var at: = func(d: float) -> Array:
		var k: = lens.bsearch(d)
		k = clampi(k, 1, lens.size() - 1)
		var f: = inverse_lerp(lens[k - 1], lens[k], d) if lens[k] > lens[k - 1] else 0.0
		var th: = lerpf(ths[k - 1], ths[k], clampf(f, 0.0, 1.0))
		var o: = Vector2.from_angle(a0 + dir * th)
		return [c + o * lerpf(r_out, r_in, th / total), o]
	var styles: Array[int] = [FrontWorks.Style.SNAKE, FrontWorks.Style.DRAWN, FrontWorks.Style.BAYS]
	var pts: = _along(at, length, styles[rng.randi() % styles.size()], rng, 0.4)
	for part: PackedVector2Array in _break(pts, rng.randf_range(0.46, 0.6), rng.randf_range(3.2, 4.4)):
		_fire(st, part, _out(c, part))




static func _lines(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var th: = rng.randf() * TAU
	var styles: Array[int] = [FrontWorks.Style.ZIGZAG, FrontWorks.Style.SQUARE, FrontWorks.Style.BAYS]
	var side: = 1.0 if rng.randf() < 0.5 else -1.0
	var share: = rng.randf_range(0.5, 0.78)
	var dug: Array = []
	var wants: Array[Vector2] = []
	for sgn: float in [1.0, -1.0]:
		var skew: = rng.randf_range(-0.12, 0.12)
		var u: = Vector2.from_angle(th + skew)
		var n: = u.orthogonal() * sgn
		var d: = maxf(rr * rng.randf_range(0.6, 0.7), INNER + 2.2)
		var half: = sqrt(maxf(pow(rr + 0.6, 2.0) - d * d, 36.0)) * rng.randf_range(0.86, 1.0)
		var pts: = _along(_line(c + n * d - u * half, u, n), 2.0 * half, styles[rng.randi() % styles.size()], rng, 0.6)
		dug.append(_fire(st, pts, n))
		wants.append(c + n * d + u * (half * share * side))
	_link(st, dug[0], wants[0], dug[1], wants[1], rng)




static func _double(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var base: = rng.randf() * TAU
	var styles: Array[int] = [FrontWorks.Style.ZIGZAG, FrontWorks.Style.BAYS, FrontWorks.Style.SNAKE]
	var outer: Array = []
	var span: = TAU / 3.0 - GAP / rr
	for k in 3:
		var mid_a: = base + TAU * float(k) / 3.0 + rng.randf_range(-0.06, 0.06)
		var pts: = _along(_arc(c, rr, mid_a - span * 0.5, 1.0), span * rr, styles[rng.randi() % styles.size()], rng, SWING)
		outer.append(_fire(st, pts, Vector2.from_angle(mid_a)))
	var ri: = clampf(rr - rng.randf_range(4.8, 5.6), INNER + 1.4, 9.0)
	var inner_styles: Array[int] = [FrontWorks.Style.BAYS, FrontWorks.Style.DRAWN, FrontWorks.Style.SNAKE]
	var inner: Array = []
	for k in 2:
		var gap_i: = rng.randf_range(5.0, 6.4)
		var span_i: = PI - gap_i / ri
		var mid_i: = base - PI * 0.5 + PI * float(k) + rng.randf_range(-0.08, 0.08)
		var pts: = _along(_arc(c, ri, mid_i - span_i * 0.5, 1.0), span_i * ri, 
			inner_styles[rng.randi() % inner_styles.size()], rng, 0.45)
		inner.append(_fire(st, pts, Vector2.from_angle(mid_i)))

	var k_in: = rng.randi() % 2
	var bear: = base - PI * 0.5 + PI * float(k_in) + rng.randf_range(-0.25, 0.25)
	var k_out: = 2 if k_in == 0 else 1
	_link(st, inner[k_in], c + Vector2.from_angle(bear) * ri, outer[k_out], 
		c + Vector2.from_angle(bear + rng.randf_range(-0.3, 0.3)) * rr, rng)




static func _crescents(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var b: = rng.randf() * TAU
	var styles: Array[int] = [FrontWorks.Style.ZIGZAG, FrontWorks.Style.SNAKE, FrontWorks.Style.BAYS]
	FrontWorks._shuffle(styles, rng)
	var r1: = rr * rng.randf_range(0.95, 1.0)
	var r2: = maxf(r1 - rng.randf_range(5.0, 5.6), INNER + 1.8)
	var rs: Array[float] = [r1, r2]
	for k in 2:
		var r: float = rs[k]
		var span: = rng.randf_range(3.4, 3.6)
		var mid: = b + PI * float(k) + (rng.randf_range(-0.3, 0.3) if k == 1 else 0.0)
		var pts: = _along(_arc(c, r, mid - span * 0.5, 1.0), span * r, styles[k], rng, 0.5)
		_fire(st, pts, Vector2.from_angle(mid))




static func _fleches(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var n: = 3 if rng.randf() < 0.6 or rr < 12.0 else 4
	var turn: = rng.randf() * TAU
	var styles: Array[int] = [FrontWorks.Style.BAYS, FrontWorks.Style.SAW, FrontWorks.Style.DRAWN, 
		FrontWorks.Style.ZIGZAG]
	for k in n:
		var dir: = Vector2.from_angle(turn + TAU * float(k) / float(n) + rng.randf_range(-0.12, 0.12))
		var apex: = c + dir * (rr * rng.randf_range(0.96, 1.04))
		var legs: Array[PackedVector2Array] = []
		for sgn: float in [1.0, -1.0]:
			var spread: = rng.randf_range(0.87, 1.08) if n == 3 else rng.randf_range(0.96, 1.13)
			var len: = rng.randf_range(7.6, 9.4) if n == 3 else rng.randf_range(6.4, 7.6)
			var u: = ( - dir).rotated(spread * sgn)

			var nrm: = u.orthogonal() * (1.0 if u.orthogonal().dot(dir) > 0.0 else -1.0)
			legs.append(_along(_line(apex, u, nrm), len, styles[rng.randi() % styles.size()], rng, 0.4))

		var pts: = legs[0].duplicate()
		pts.reverse()
		for i in range(1, legs[1].size()):
			pts.append(legs[1][i])
		_fire(st, pts, dir)






static func _blob(st: Dictionary, rng: RandomNumberGenerator) -> void :
	var c: Vector2 = st.c
	var rr: float = st.rr
	var o: = c + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.6, 1.8)
	var r0: = minf(rr * rng.randf_range(0.86, 0.94), 13.4)
	var harm: Array = []
	for k: int in [1, 2, 3]:
		var amp: float = [rng.randf_range(0.05, 0.12), rng.randf_range(0.03, 0.08), rng.randf_range(0.0, 0.045)][k - 1]
		harm.append([k, amp, rng.randf() * TAU])
	var rad: = func(th: float) -> float:
		var r: = r0
		for h: Array in harm:
			r += r0 * float(h[1]) * sin(float(h[0]) * th + float(h[2]))
		return clampf(r, INNER + 2.4, rr + 0.8)
	var n_gap: = 2 if rng.randf() < 0.55 else 3
	var gaps: Array = []
	var th0: = rng.randf() * TAU
	for i in n_gap:
		gaps.append([th0 + TAU * (float(i) + rng.randf_range(-0.22, 0.22)) / float(n_gap), rng.randf_range(5.0, 9.0)])
	var arcs: Array = []
	for i in n_gap:
		var g0: Array = gaps[i]
		var g1: Array = gaps[(i + 1) % n_gap]
		var a0: float = float(g0[0]) + float(g0[1]) * 0.5 / float(rad.call(g0[0]))
		var a1: float = float(g1[0]) - float(g1[1]) * 0.5 / float(rad.call(g1[0]))
		if i == n_gap - 1:
			a1 += TAU
		if a1 - a0 < 0.3:
			continue
		if (a1 - a0) * r0 > 26.0 and rng.randf() < 0.6:
			var cut: = lerpf(a0, a1, rng.randf_range(0.35, 0.65))
			var half_g: = rng.randf_range(1.5, 2.3) / r0
			arcs.append([a0, cut - half_g])
			arcs.append([cut + half_g, a1])
		else:
			arcs.append([a0, a1])
	var tail_k: = rng.randi() % arcs.size() if rng.randf() < 0.75 and not arcs.is_empty() else -1
	var fires: Array = []
	for k in arcs.size():
		var a0: float = arcs[k][0]
		var a1: float = arcs[k][1]
		var r_mean: = 0.0
		for j in 5:
			r_mean += float(rad.call(lerpf(a0, a1, float(j) / 4.0))) * 0.2
		var at: = func(d: float) -> Array:
			var th: = a0 + d / r_mean
			var dir: = Vector2.from_angle(th)
			return [o + dir * float(rad.call(th)), dir]
		var roll: = rng.randf()
		var style: = FrontWorks.Style.ZIGZAG if roll < 0.45 else (FrontWorks.Style.SNAKE if roll < 0.75
			else FrontWorks.Style.BAYS)
		var pts: = _along(at, (a1 - a0) * r_mean, style, rng, 0.8)
		if k == tail_k and pts.size() >= 4:
			_tail(st, pts, o, rng)
		fires.append_array(_fire(st, pts, Vector2.from_angle((a0 + a1) * 0.5)))
	if fires.is_empty():
		return

	var first: PackedVector2Array = fires[rng.randi() % fires.size()]
	var bear: = (first[first.size() / 2] - c).angle()
	var cd: = c + Vector2.from_angle(bear + rng.randf_range(-0.5, 0.5)) * rng.randf_range(7.4, 8.4)
	var ring: = PackedVector2Array()
	for kk in 18:
		ring.append(cd + Vector2.from_angle(TAU * float(kk) / 18.0) * FrontWorks.PIT_R)
	for q in ring:
		if not _ok(st, q, true):
			return
	var best: = Vector2.INF
	var best_s: = - INF
	for q in first:
		var off: = absf(wrapf((q - c).angle() - (cd - c).angle(), - PI, PI))
		var s: = - absf(off - 1.05) - 0.05 * absf(q.distance_to(cd) - 11.0)
		if s > best_s:
			best_s = s
			best = q
	if best == Vector2.INF or best.distance_to(cd) < LINK_MIN + FrontWorks.PIT_R:
		return
	var w: FrontWorks = st.w
	var line: = _bowed(best, cd + (best - cd).normalized() * 0.4, c, rng)
	for q in line:
		if not _ok(st, q, true):
			return
	var pit: = w._new_run(FrontWorks.Kind.PIT, 0.0, -1, (cd - c).normalized())
	pit.closed = true
	pit.pts = ring
	w._settle(pit)
	w.runs.append(pit)
	var cr: = w._new_run(FrontWorks.Kind.COMMS, FrontWorks.COMMS_W, -1, (cd - best).orthogonal().normalized())
	cr.pts = FrontWorks.naturalise(line, FrontWorks.JOIN_HOLD, 0.0)
	w.runs.append(cr)
	(st.runs as Array).append(cr.pts)





static func _line(p0: Vector2, u: Vector2, n: Vector2) -> Callable:
	return func(d: float) -> Array:
		return [p0 + u * d, n]



static func _arc(c: Vector2, r: float, a0: float, dir: float) -> Callable:
	return func(d: float) -> Array:
		var o: = Vector2.from_angle(a0 + dir * d / r)
		return [c + o * r, o]




static func _along(at: Callable, length: float, style: int, rng: RandomNumberGenerator, 
		swing: float) -> PackedVector2Array:
	var got: Array[Vector2] = []
	var put: = func(d: float, lat: float) -> void :
		var e: Array = at.call(clampf(d, 0.0, length))
		var q: Vector2 = (e[0] as Vector2) + (e[1] as Vector2) * (lat * swing)
		if not got.is_empty() and got[got.size() - 1].distance_to(q) < 0.3:
			return
		got.append(q)
	FrontWorks.lay(style, rng, put, 0.0, length, 0.0, 1.0)
	return PackedVector2Array(got)




static func _break(pts: PackedVector2Array, share: float, gap: float) -> Array:
	var total: = TrenchBrush.length_of(pts)
	var lo: = total * share - gap * 0.5
	var hi: = total * share + gap * 0.5
	if lo < OneMapFlags.RUN_MIN + 2.0 or total - hi < OneMapFlags.RUN_MIN + 2.0:
		return [pts]
	var a: = PackedVector2Array()
	var b: = PackedVector2Array()
	var s: = 0.0
	for i in pts.size():
		if i > 0:
			s += pts[i].distance_to(pts[i - 1])
		if s <= lo:
			a.append(pts[i])
		elif s >= hi:
			b.append(pts[i])
	return [a, b]



static func _out(c: Vector2, pts: PackedVector2Array) -> Vector2:
	if pts.is_empty():
		return Vector2.RIGHT
	var d: = pts[pts.size() / 2] - c
	return d.normalized() if d.length() > 0.01 else Vector2.RIGHT




static func _ok(st: Dictionary, q: Vector2, near_flag: = false) -> bool:
	var c: Vector2 = st.c
	var d: = q.distance_to(c)
	if d < (INNER - 0.9 if near_flag else INNER) or d > float(st.rr) + OUT_PAST:
		return false
	return bool((st.ok as Callable).call(q))




static func _fire(st: Dictionary, pts: PackedVector2Array, front: Vector2, main: = true) -> Array:
	var out: Array = []
	var w: FrontWorks = st.w
	if main:
		st.planned = float(st.planned) + TrenchBrush.length_of(pts)
	var run: = PackedVector2Array()
	for i in pts.size() + 1:
		var q: Vector2 = pts[i] if i < pts.size() else Vector2.INF
		if q != Vector2.INF and _ok(st, q):
			run.append(q)
			continue
		if run.size() >= 2 and TrenchBrush.length_of(run) >= OneMapFlags.RUN_MIN:
			var r: = w._new_run(FrontWorks.Kind.FIRE, FrontWorks.FIRE_W, -1, front)
			r.pts = run
			w._settle(r)
			w.runs.append(r)
			w._grid.clear()
			out.append(r.pts)
			(st.runs as Array).append(r.pts)
			if main:
				st.dug = float(st.dug) + TrenchBrush.length_of(run)
			for p in r.pts:
				st.extent = maxf(float(st.extent), p.distance_to(st.c))
		run = PackedVector2Array()
	return out




static func _tail(st: Dictionary, pts: PackedVector2Array, o: Vector2, rng: RandomNumberGenerator) -> void :
	var last: = pts[pts.size() - 1]
	var prev: = pts[maxi(pts.size() - 4, 0)]
	var head: = (last - prev).normalized()
	var outw: = (last - o).normalized()
	head = (head + outw * rng.randf_range(0.35, 0.8)).normalized()
	var want: = rng.randf_range(7.0, 13.0)
	var turn: = rng.randf_range(-0.025, 0.025)
	var q: = last
	var walked: = 0.0
	var out0: = last.distance_to(o)
	while walked < want:
		head = head.rotated(turn + rng.randf_range(-0.02, 0.02))
		var nq: = q + head * 1.2
		if nq.distance_to(o) < out0 - 0.5 or not _ok(st, nq):
			break
		pts.append(nq)
		q = nq
		walked += 1.2




static func _bowed(a: Vector2, b: Vector2, c: Vector2, rng: RandomNumberGenerator) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var len: = a.distance_to(b)
	if len < 0.5:
		return out
	var dir: = (b - a) / len
	var side: = dir.orthogonal()
	var sgn: = 1.0 if ((a + b) * 0.5 - c).dot(side) >= 0.0 else -1.0
	var bow: = sgn * rng.randf_range(0.8, 2.0) * minf(len / 8.0, 1.0)
	var amp: = rng.randf_range(0.3, 0.6)
	var lam: = rng.randf_range(5.0, 8.0)
	var ph: = rng.randf() * TAU
	var steps: = maxi(4, int(len / 1.1))
	for i in steps + 1:
		var f: = float(i) / float(steps)
		var q: = a + dir * (len * f) + side * (bow * sin(PI * f) + amp * sin(TAU * f * len / lam + ph) * sin(PI * f))
		if out.is_empty() or out[out.size() - 1].distance_to(q) >= 0.3:
			out.append(q)
	return out





static func _link(st: Dictionary, lines_a: Array, want_a: Vector2, lines_b: Array, want_b: Vector2, 
		rng: RandomNumberGenerator) -> void :
	var a: = _nearest(lines_a, want_a)
	var b: = _nearest(lines_b, want_b)
	if a == Vector2.INF or b == Vector2.INF or a.distance_to(want_a) > 4.0 or b.distance_to(want_b) > 4.0\
	or a.distance_to(b) < LINK_MIN:
		return
	var line: = _bowed(a, b, st.c, rng)
	for i in line.size():

		if i > 1 and i < line.size() - 2 and not _ok(st, line[i], true):
			return
	var w: FrontWorks = st.w
	var r: = w._new_run(FrontWorks.Kind.COMMS, FrontWorks.COMMS_W, -1, (b - a).orthogonal().normalized())
	r.pts = FrontWorks.naturalise(line, FrontWorks.JOIN_HOLD, FrontWorks.JOIN_HOLD)
	w.runs.append(r)
	w._grid.clear()
	(st.runs as Array).append(r.pts)



static func _nearest(lines: Array, want: Vector2) -> Vector2:
	var best: = Vector2.INF
	for pts: PackedVector2Array in lines:
		for q in pts:
			if best == Vector2.INF or q.distance_to(want) < best.distance_to(want):
				best = q
	return best
