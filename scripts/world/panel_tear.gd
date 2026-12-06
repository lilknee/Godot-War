class_name PanelTear
extends RefCounted





























const FOOT_MAX: = 0.42
const FOOT_M: = 0.85
const TOP_MAX: = 0.24
const TOP_M: = 0.5

const SOOT_CELL: = 0.8

const SOOT_SIDE: = 1.5
const SOOT_UP: = 3.4
const SOOT_DOWN: = 0.7

const GLASS_NEAR: = 2.2

const CHAR_REACH: = 4.0

const CHAR_DIM: = 0.6

const ROOF_CELL: = 0.6
const ROOF_SCORCH: = 1.6

const HOLE_POINTS: = 28

const WOOD: = [Color(0.3, 0.21, 0.14), Color(0.36, 0.26, 0.17), Color(0.24, 0.17, 0.11), 
	Color(0.4, 0.32, 0.23)]
const STEEL: = Color(0.34, 0.21, 0.13)


static var on: = not UserArgs.args.has("--oldblockhits")





static func holes_near(B, s: int, k: int) -> Array:
	var out: Array = []
	if not on:
		return out
	var L: PanelLayout = B.layout
	for ss in range(s - 1, s + 2):
		if ss < 0 or ss >= L.sections.size():
			continue
		for kk in range(k - 1, k + 2):
			if kk < 0 or kk >= B.storeys or B.cell[B.chunk_index(ss, kk)] == 0:
				continue
			for p: PanelPiece in B.chunk_pieces(ss, kk):
				if p.alive:
					continue
				var w: PanelLayout.Wall = L.walls[p.wall]
				if w.exterior:
					out.append([p.aabb, B.outward(w)])
	out = _merged(out)


	if k >= B.storeys - 2:
		for h: Array in B.roof_holes:
			if absi(int(h[0]) - s) > 1:
				continue
			var c: Vector2 = h[1]
			var r: = float(h[2])
			var at: = L.to_world(c.x, c.y, L.roof_y())
			out.append([AABB(at - Vector3(r, 0.4, r), Vector3(r, 0.4, r) * 2.0), Vector3.UP])
	return out





static func _merged(holes: Array) -> Array:
	var out: Array = []
	for h: Array in holes:
		out.append([h[0], h[1]])
	var again: = true
	while again:
		again = false
		for i in out.size():
			for j in range(i + 1, out.size()):
				var a: Array = out[i]
				var b: Array = out[j]
				if (a[1] as Vector3).dot(b[1] as Vector3) > 0.99\
				and (a[0] as AABB).grow(0.2).intersects(b[0] as AABB):
					a[0] = (a[0] as AABB).merge(b[0] as AABB)
					out.remove_at(j)
					again = true
					break
			if again:
				break
	return out




static func soot_at(at: Vector3, out: Vector3, holes: Array) -> float:
	var s: = 0.0
	for h: Array in holes:
		var o: Vector3 = h[1]
		if o.dot(out) < 0.9:
			continue
		var bx: AABB = h[0]

		var along: = Vector3(absf(out.z), 0.0, absf(out.x))
		var a0: float = bx.position.dot(along)
		var a1: float = bx.end.dot(along)
		var a: float = at.dot(along)
		var da: = maxf(maxf(a0 - a, a - a1), 0.0)
		var dy: = 0.0
		if at.y > bx.end.y:
			dy = (at.y - bx.end.y) / SOOT_UP
		elif at.y < bx.position.y:
			dy = (bx.position.y - at.y) / SOOT_DOWN

		var side: = SOOT_SIDE * (1.0 + 0.5 * clampf(dy, 0.0, 1.0))
		var d: = Vector2(da / side, dy).length()
		s = maxf(s, clampf(1.0 - d, 0.0, 1.0))
	return s * s * (3.0 - 2.0 * s)





static func facade(pm: PanelMesh, lo: Vector3, hi: Vector3, d: Vector3, side: int, holes: Array) -> void :
	var near: = false
	for h: Array in holes:
		if (h[1] as Vector3).dot(d) > 0.9 and (h[0] as AABB).grow(SOOT_UP).intersects(AABB(lo, hi - lo)):
			near = true
			break
	if not near:
		pm.face_to(lo, hi, d, PanelMesh.K_FACADE, side, Color.WHITE, 1.0)
		return
	var ax: = PanelMesh.axis_of(d)
	var at: float = hi[ax.x] if ax.y > 0 else lo[ax.x]

	var along_ax: = 2 if ax.x == 0 else 0
	var span_a: float = hi[along_ax] - lo[along_ax]
	var span_y: float = hi.y - lo.y
	var na: = clampi(int(round(span_a / SOOT_CELL)), 1, 5)
	var ny: = clampi(int(round(span_y / SOOT_CELL)), 1, 5)

	var corners: Array[Vector3] = []
	var tint: Array[Color] = []
	for j in ny + 1:
		for i in na + 1:
			var p: = Vector3()
			p[ax.x] = at
			p[along_ax] = lerpf(lo[along_ax], hi[along_ax], float(i) / float(na))
			p.y = lerpf(lo.y, hi.y, float(j) / float(ny))
			corners.append(p)
			var sv: = soot_at(p, d, holes)
			tint.append(Color(1.0 - sv, 1.0 - sv, 1.0 - sv))
	for i in na:
		for j in ny:
			var a: = j * (na + 1) + i
			var b: = a + 1
			var c: = a + na + 2
			var e: = a + na + 1
			var tints: Array[Color] = [tint[a], tint[b], tint[c], tint[e]]
			pm.quad_tinted(corners[a], corners[b], corners[c], corners[e], d, PanelMesh.K_FACADE, side, 
				tints, 1.0)




static func char_at(at: Vector3, holes: Array) -> float:
	var c: = 0.0
	for h: Array in holes:
		var bx: AABB = h[0]
		var d: = (at.clamp(bx.position, bx.end) - at).length()
		c = maxf(c, clampf(1.0 - d / CHAR_REACH, 0.0, 1.0))
	return c




static func glass_survives(at: Vector3, out: Vector3, holes: Array) -> bool:
	for h: Array in holes:
		var bx: AABB = h[0]
		if (h[1] as Vector3).dot(out) > 0.9 and (at.clamp(bx.position, bx.end) - at).length() < GLASS_NEAR:
			return false
	return true







static func dead_piece(pm: PanelMesh, B, p: PanelPiece, holes: Array) -> void :
	if not on:
		return
	var L: PanelLayout = B.layout
	var w: PanelLayout.Wall = L.walls[p.wall]
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(L.seed, p.id, 32418))
	var f: = Frame.new(pm, B, p, w)
	var h: = p.y1 - p.y0
	var bars: Array = []


	if p.role != PanelPiece.Role.HEAD and p.role != PanelPiece.Role.LINTEL:
		_band(f, rng, p.t0, p.t1, p.y0, minf(FOOT_M, h * FOOT_MAX), true, holes, bars)

	if not w.exterior:
		return

	if p.role != PanelPiece.Role.SILL:
		_band(f, rng, p.t0, p.t1, p.y1, minf(TOP_M, h * TOP_MAX), false, holes, bars)

	for sgn in [-1.0, 1.0]:
		var d: Vector3 = f.run * sgn
		var other = B.neighbour_along(p, d)
		if other == null or not (other as PanelPiece).alive:
			continue
		var edge: = p.t1 if sgn > 0.0 else p.t0
		_teeth(f, rng, edge, - sgn, p.y0, p.y1, holes, bars)

	for b: Array in bars:
		if rng.randf() < 0.55:
			_bar(pm, rng, b[0], b[1])


	if w.exterior and rng.randf() < 0.45 and p.role != PanelPiece.Role.HEAD\
	and (p.k == 0 or not B.bottom_open(p)):
		_boards(f, rng, p)




class Frame:
	var pm: PanelMesh
	var B
	var p: PanelPiece
	var w: PanelLayout.Wall
	var L: PanelLayout
	var run: = Vector3.ZERO


	var pos: = Vector3.ZERO
	var ht: = 0.0
	var room_pos: = Vector2i(-1, -1)
	var room_neg: = Vector2i(-1, -1)

	func _init(pm_v: PanelMesh, b_v, p_v: PanelPiece, w_v: PanelLayout.Wall) -> void :
		pm = pm_v
		B = b_v
		p = p_v
		w = w_v
		L = b_v.layout
		run = (L.to_world(w.b.x, w.b.y) - L.to_world(w.a.x, w.a.y)).normalized()
		if w.exterior:
			pos = B.outward(w)
		else:
			pos = L.v_dir() if w.along_u() else L.u_dir()
		ht = w.t * 0.5
		room_pos = pm._room_toward(p, pos)
		room_neg = pm._room_toward(p, - pos)



	func at(t: float, y: float, d: float) -> Vector3:
		var p: = L.to_world(w.a.x, w.a.y) + run * t + pos * d
		p.y = y
		return p









static func _band(f: Frame, rng: RandomNumberGenerator, t0: float, t1: float, y_edge: float, 
		reach: float, up: bool, holes: Array, bars: Array) -> void :
	var span: = t1 - t0
	if span <= 0.05 or reach <= 0.03:
		return
	var prof: Array[Vector2] = []
	var t: = t0
	while true:
		var mid: = (t - t0) / span
		var ends: = 1.0 - 4.0 * mid * (1.0 - mid)
		var r: = reach * (0.15 + 0.85 * rng.randf()) * (0.45 + 0.55 * ends)
		if rng.randf() < 0.15:
			r *= 0.15
		prof.append(Vector2(t, r))
		if t >= t1 - 0.001:
			break
		t = minf(t + rng.randf_range(0.12, 0.32), t1)
		if t1 - t < 0.08:
			t = t1
	_profile(f, prof, y_edge, 1.0 if up else -1.0, holes)
	for i in range(1, prof.size() - 1):
		if rng.randf() < 0.3:
			var at: = f.at(prof[i].x, y_edge + prof[i].y * (1.0 if up else -1.0), 0.0)
			bars.append([at, Vector3.UP * (1.0 if up else -1.0)])




static func _profile(f: Frame, prof: Array[Vector2], y_edge: float, sgn: float, holes: Array) -> void :
	var out_kind: = PanelMesh.K_FACADE if f.w.exterior else f.pm._inner_kind(f.room_pos)
	var in_kind: = f.pm._inner_kind(f.room_neg)
	var in_tint: = f.pm._charred(f.pm._room_tint(f.B, f.room_neg, f.p.k), f.p.aabb.get_center())
	var out_tint: = Color.WHITE if f.w.exterior\
	else f.pm._charred(f.pm._room_tint(f.B, f.room_pos, f.p.k), f.p.aabb.get_center())
	var up: = Vector3.UP * sgn

	var foot_s: Array[Color] = []
	var top_s: Array[Color] = []
	if f.w.exterior:
		for q in prof:
			var s0: = soot_at(f.at(q.x, y_edge, f.ht), f.pos, holes)
			var s1: = soot_at(f.at(q.x, y_edge + q.y * sgn, f.ht), f.pos, holes)
			foot_s.append(Color(1.0 - s0, 1.0 - s0, 1.0 - s0))
			top_s.append(Color(1.0 - s1, 1.0 - s1, 1.0 - s1))
	for i in prof.size() - 1:
		var a: = prof[i]
		var b: = prof[i + 1]
		var oa0: = f.at(a.x, y_edge, f.ht)
		var ob0: = f.at(b.x, y_edge, f.ht)
		var oa1: = f.at(a.x, y_edge + a.y * sgn, f.ht)
		var ob1: = f.at(b.x, y_edge + b.y * sgn, f.ht)
		var ia0: = f.at(a.x, y_edge, - f.ht)
		var ib0: = f.at(b.x, y_edge, - f.ht)
		var ia1: = f.at(a.x, y_edge + a.y * sgn, - f.ht)
		var ib1: = f.at(b.x, y_edge + b.y * sgn, - f.ht)

		if f.w.exterior:
			var tints: Array[Color] = [foot_s[i], foot_s[i + 1], top_s[i + 1], top_s[i]]
			f.pm.quad_tinted(oa0, ob0, ob1, oa1, f.pos, out_kind, f.w.side, tints, 1.0)
		else:
			f.pm.quad(oa0, ob0, ob1, oa1, f.pos, out_kind, 0, out_tint, 0.0)
		f.pm.quad(ia0, ib0, ib1, ia1, - f.pos, in_kind, 0, in_tint, 0.0)

		var n: = (ob1 - oa1).cross(f.pos).normalized()
		if n.dot(up) < 0.0:
			n = - n
		f.pm.quad(oa1, ob1, ib1, ia1, n, PanelMesh.K_BREAK, 0, Color(0.8, 0.8, 0.8), PanelMesh.FRESH)

	for e in [[prof[0], -1.0], [prof[prof.size() - 1], 1.0]]:
		var q: Vector2 = e[0]
		if q.y < 0.02:
			continue
		var d: Vector3 = f.run * float(e[1])
		f.pm.quad(f.at(q.x, y_edge, f.ht), f.at(q.x, y_edge, - f.ht), f.at(q.x, y_edge + q.y * sgn, - f.ht), 
			f.at(q.x, y_edge + q.y * sgn, f.ht), d, PanelMesh.K_BREAK, 0, Color(0.8, 0.8, 0.8), PanelMesh.FRESH)





static func _teeth(f: Frame, rng: RandomNumberGenerator, edge: float, into: float, y0: float, 
		y1: float, holes: Array, bars: Array) -> void :
	var prof: Array[Vector2] = []
	var y: = y0
	while true:
		var r: = rng.randf_range(0.04, 0.38) if rng.randf() < 0.75 else rng.randf_range(0.0, 0.05)
		prof.append(Vector2(y, r))
		if y >= y1 - 0.001:
			break
		y = minf(y + rng.randf_range(0.15, 0.4), y1)
		if y1 - y < 0.1:
			y = y1


	for i in prof.size() - 1:
		var a: = prof[i]
		var b: = prof[i + 1]
		var oa0: = f.at(edge, a.x, f.ht)
		var ob0: = f.at(edge, b.x, f.ht)
		var oa1: = f.at(edge + into * a.y, a.x, f.ht)
		var ob1: = f.at(edge + into * b.y, b.x, f.ht)
		var ia0: = f.at(edge, a.x, - f.ht)
		var ib0: = f.at(edge, b.x, - f.ht)
		var ia1: = f.at(edge + into * a.y, a.x, - f.ht)
		var ib1: = f.at(edge + into * b.y, b.x, - f.ht)
		if f.w.exterior:
			var tints: Array[Color] = []
			for q in [oa0, ob0, ob1, oa1]:
				var sv: = soot_at(q, f.pos, holes)
				tints.append(Color(1.0 - sv, 1.0 - sv, 1.0 - sv))
			f.pm.quad_tinted(oa0, ob0, ob1, oa1, f.pos, PanelMesh.K_FACADE, f.w.side, tints, 1.0)
		else:
			f.pm.quad(oa0, ob0, ob1, oa1, f.pos, f.pm._inner_kind(f.room_pos), 0, 
				f.pm._room_tint(f.B, f.room_pos, f.p.k), 0.0)
		f.pm.quad(ia0, ib0, ib1, ia1, - f.pos, f.pm._inner_kind(f.room_neg), 0, 
			f.pm._charred(f.pm._room_tint(f.B, f.room_neg, f.p.k), f.p.aabb.get_center()), 0.0)
		var n: = (ob1 - oa1).cross(f.pos).normalized()
		if n.dot(f.run * into) < 0.0:
			n = - n
		f.pm.quad(oa1, ob1, ib1, ia1, n, PanelMesh.K_BREAK, 0, Color(0.8, 0.8, 0.8), PanelMesh.FRESH)
		if rng.randf() < 0.25 and a.y > 0.1:
			bars.append([f.at(edge + into * a.y, a.x, 0.0), f.run * into])



static func _bar(pm: PanelMesh, rng: RandomNumberGenerator, at: Vector3, out: Vector3) -> void :
	var side: = out.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var len: = rng.randf_range(0.18, 0.55)
	var a: = at - out * 0.04
	var b: = a + out * len * 0.5 + side * rng.randf_range(-0.08, 0.08)
	var bend: = (out + side * rng.randf_range(-0.9, 0.9) + Vector3(0, - rng.randf_range(0.0, 0.7), 0)).normalized()
	var c: = b + bend * len * 0.5
	rod(pm, a, b, 0.012, PanelMesh.K_STEEL, STEEL)
	rod(pm, b, c, 0.012, PanelMesh.K_STEEL, STEEL)



static func rod(pm: PanelMesh, a: Vector3, b: Vector3, r: float, kind: int, tint: Color) -> void :
	var ax: = b - a
	if ax.length_squared() < 1e-06:
		return
	var s: = ax.cross(Vector3.UP)
	if s.length_squared() < 1e-06:
		s = ax.cross(Vector3.RIGHT)
	s = s.normalized() * r
	var u: = s.cross(ax).normalized() * r
	for k in 4:
		var n: = (s if k == 0 else (u if k == 1 else ( - s if k == 2 else - u))).normalized()
		var e: = u if k % 2 == 0 else s
		var c0: = a + n * r
		var c1: = b + n * r
		pm.quad(c0 - e, c1 - e, c1 + e, c0 + e, n, kind, 0, tint, PanelMesh.FRESH)




static func plank(pm: PanelMesh, a: Vector3, b: Vector3, wide: float, thick: float, tint: Color, 
		kind: = PanelMesh.K_JOINERY) -> void :
	var ax: = b - a
	if ax.length_squared() < 1e-06:
		return
	var s: = ax.cross(Vector3.UP)
	if s.length_squared() < 1e-06:
		s = Vector3.RIGHT
	s = s.normalized() * wide * 0.5
	var u: = s.cross(ax).normalized() * thick * 0.5
	if u.y < 0.0:
		u = - u
	for k in 4:
		var n: = (u if k == 0 else (s if k == 1 else ( - u if k == 2 else - s))).normalized()
		var off: = (u if k % 2 == 0 else s) * (1.0 if k < 2 else -1.0)
		var e: = s if k % 2 == 0 else u
		pm.quad(a + off - e, b + off - e, b + off + e, a + off + e, n, kind, 0, tint, PanelMesh.FRESH)
	var nb: = ax.normalized()
	pm.quad(b - s - u, b + s - u, b + s + u, b - s + u, nb, kind, 0, tint * 1.15, PanelMesh.FRESH)
	pm.quad(a - s - u, a + s - u, a + s + u, a - s + u, - nb, kind, 0, tint * 1.15, PanelMesh.FRESH)




static func _boards(f: Frame, rng: RandomNumberGenerator, p: PanelPiece) -> void :
	var out: = f.pos
	var floor_y: = f.L.floor_y(p.k) + 0.03
	var mid: = (p.t0 + p.t1) * 0.5
	var base: = f.L.to_world(f.w.a.x, f.w.a.y) + f.run * mid
	var n: = rng.randi_range(1, 2)
	for _i in n:
		var along: = rng.randf_range(-0.42, 0.42) * (p.t1 - p.t0)
		var inner: = base + f.run * along - out * rng.randf_range(0.5, 1.4)
		inner.y = floor_y + rng.randf_range(0.0, 0.25)
		var tip: = base + f.run * (along + rng.randf_range(-0.35, 0.35)) + out * rng.randf_range(0.15, 0.85)
		tip.y = floor_y + rng.randf_range(0.15, 0.9)
		plank(f.pm, inner, tip, rng.randf_range(0.09, 0.16), 0.03, WOOD[rng.randi() % WOOD.size()])
	if rng.randf() < 0.2:

		var foot: = base + f.run * rng.randf_range(-0.3, 0.3) * (p.t1 - p.t0) + out * 0.05
		foot.y = floor_y + rng.randf_range(0.3, 1.0)
		var lean: = (out * rng.randf_range(0.5, 1.2) + Vector3.DOWN * rng.randf_range(0.2, 1.0)).normalized()
		plank(f.pm, foot, foot + lean * rng.randf_range(0.5, 1.0), rng.randf_range(0.35, 0.6), 0.02, 
			WOOD[rng.randi() % WOOD.size()] * 0.8)








static func broken_frame(pm: PanelMesh, B, wi: int, w: PanelLayout.Wall, o: Dictionary, k: int, 
		paint: Color) -> void :
	if not on:
		return
	var L: PanelLayout = B.layout
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector4i(L.seed, wi, k, int(o.i)))
	var roll: = rng.randf()
	if roll > 0.75:
		return
	var run: = (L.to_world(w.b.x, w.b.y) - L.to_world(w.a.x, w.a.y)).normalized()
	var out: = pm._outward(w)
	var a0: = L.to_world(w.a.x, w.a.y)
	var t0: float = float(o.at) - float(o.w) * 0.5 + PanelMesh.FRAME_BAR
	var t1: float = float(o.at) + float(o.w) * 0.5 - PanelMesh.FRAME_BAR
	var y0: float = L.floor_y(k) + float(o.lo) + PanelMesh.FRAME_BAR
	var y1: float = L.floor_y(k) + float(o.hi) - PanelMesh.FRAME_BAR
	var hinge_t: = t0 if rng.randf() < 0.5 else t1
	var free_t: = t1 if hinge_t == t0 else t0
	var hinge: = a0 + run * hinge_t
	var bar: = 0.055

	paint = paint * (0.35 if rng.randf() < 0.5 else 0.62)
	paint.a = 1.0
	if roll < 0.45:

		var swing: = deg_to_rad(rng.randf_range(35.0, 120.0))
		var across: = (run * signf(free_t - hinge_t)).rotated(Vector3.UP, 
			swing * (1.0 if (run * signf(free_t - hinge_t)).cross(out).y > 0.0 else -1.0))
		var wide: = absf(free_t - hinge_t) * rng.randf_range(0.55, 0.62)
		var lo: = hinge + Vector3(0, y0 - hinge.y, 0)
		var hi: = hinge + Vector3(0, y1 - hinge.y, 0)
		var sag: = Vector3(0, - rng.randf_range(0.0, 0.18), 0)
		plank(pm, lo, hi, bar, bar, paint)
		plank(pm, lo + across * wide + sag, hi + across * wide + sag, bar, bar, paint)
		plank(pm, hi, hi + across * wide + sag, bar, bar, paint)
		plank(pm, lo, lo + across * wide + sag, bar, bar, paint)
	else:

		var corner: = hinge + Vector3(0, y1 - hinge.y, 0)
		var drop: = (Vector3.DOWN + out * rng.randf_range(0.2, 0.7) + run * rng.randf_range(-0.3, 0.3)).normalized()
		plank(pm, corner, corner + drop * rng.randf_range(0.5, 1.1), bar, bar, paint)









static func holed_slab(pm: PanelMesh, B, s: int, r: Rect2, top: float) -> bool:
	if not on or B.roof_holes.is_empty():
		return false
	var holes: Array = []
	for h: Array in B.roof_holes:
		if int(h[0]) == s and r.grow(float(h[2]) * 1.2).has_point(h[1] as Vector2):
			holes.append(h)
	if holes.is_empty():
		return false
	var L: PanelLayout = B.layout

	var polys: Array[PackedVector2Array] = []
	var boxes: Array[Rect2] = []
	for h: Array in holes:
		var c: Vector2 = h[1]
		var poly: = PackedVector2Array()
		for i in HOLE_POINTS:
			var a: = TAU * float(i) / float(HOLE_POINTS)
			poly.append(c + Vector2(cos(a), sin(a)) * float(h[2]) * _jag(a, c))
		polys.append(poly)
		var bb: = Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			bb = bb.expand(q)
		boxes.append(bb)
	var y0: = top - PanelLayout.SLAB_T


	var torn: = Rect2()
	for bb in boxes:
		torn = bb.grow(ROOF_SCORCH) if torn.size.x <= 0.0 else torn.merge(bb.grow(ROOF_SCORCH))
	torn = torn.intersection(r)
	for strip: Rect2 in [Rect2(r.position.x, r.position.y, torn.position.x - r.position.x, r.size.y), 
			Rect2(torn.end.x, r.position.y, r.end.x - torn.end.x, r.size.y), 
			Rect2(torn.position.x, r.position.y, torn.size.x, torn.position.y - r.position.y), 
			Rect2(torn.position.x, torn.end.y, torn.size.x, r.end.y - torn.end.y)]:
		if strip.size.x <= 0.01 or strip.size.y <= 0.01:
			continue
		var sb: = pm.local_box(strip.position.x, strip.position.y, strip.end.x, strip.end.y, y0, top)
		pm.box_face(sb, Vector3.UP, PanelMesh.K_ROOF, 0, Color.WHITE, 1.0)
		pm.box_face(sb, Vector3.DOWN, PanelMesh.K_CEILING, 0, Color.WHITE, 0.0)
	var nu: = maxi(1, int(ceil(torn.size.x / ROOF_CELL)))
	var nv: = maxi(1, int(ceil(torn.size.y / ROOF_CELL)))
	var du: = torn.size.x / float(nu)
	var dv: = torn.size.y / float(nv)
	for i in nu:
		for j in nv:
			var u0: = torn.position.x + float(i) * du
			var v0: = torn.position.y + float(j) * dv
			var cellr: = Rect2(u0, v0, du, dv)
			var parts: Array = [PackedVector2Array([Vector2(u0, v0), Vector2(u0 + du, v0), 
				Vector2(u0 + du, v0 + dv), Vector2(u0, v0 + dv)])]
			for hi in polys.size():
				if not boxes[hi].intersects(cellr):
					continue
				var cut: Array = []
				for part: PackedVector2Array in parts:
					var got: = Geometry2D.clip_polygons(part, polys[hi])



					var ring: = false
					for piece: PackedVector2Array in got:
						if Geometry2D.is_polygon_clockwise(piece) != Geometry2D.is_polygon_clockwise(got[0]):
							ring = true
					if ring:
						cut.append(part)
					else:
						cut.append_array(got)
				parts = cut
			for part: PackedVector2Array in parts:
				_slab_piece(pm, L, part, y0, top, holes)

	for hi in polys.size():
		var poly: = polys[hi]
		var c: Vector2 = holes[hi][1]
		for i in poly.size():
			var a2: = poly[i]
			var b2: = poly[(i + 1) % poly.size()]
			if not r.has_point((a2 + b2) * 0.5):
				continue
			var into: = L.to_world(c.x, c.y) - L.to_world((a2.x + b2.x) * 0.5, (a2.y + b2.y) * 0.5)
			into.y = 0.0
			pm.quad(L.to_world(a2.x, a2.y, y0), L.to_world(b2.x, b2.y, y0), L.to_world(b2.x, b2.y, top), 
				L.to_world(a2.x, a2.y, top), into.normalized(), PanelMesh.K_BREAK, 0, 
				Color(0.72, 0.71, 0.69), PanelMesh.FRESH)
		if r.has_point(c):
			_hole_rim(pm, L, holes[hi], top)
	return true




static func _slab_piece(pm: PanelMesh, L: PanelLayout, part: PackedVector2Array, y0: float, 
		top: float, holes: Array) -> void :
	var tri: = Geometry2D.triangulate_polygon(part)
	if tri.is_empty():
		return
	var felt: Array[Color] = []
	var under: Array[Color] = []
	for q in part:
		var near: = clampf(1.0 + _in_hole(q, holes) / ROOF_SCORCH, 0.0, 1.0)
		var f: = 1.0 - 0.85 * near * near
		felt.append(Color(f, f, f))
		var u: = 1.0 - 0.5 * near
		under.append(Color(u, u, u))
	for t in range(0, tri.size(), 3):
		var ia: = tri[t]
		var ib: = tri[t + 1]
		var ic: = tri[t + 2]
		var ft: Array[Color] = [felt[ia], felt[ib], felt[ic]]
		var ut: Array[Color] = [under[ia], under[ib], under[ic]]
		pm.tri_tinted(L.to_world(part[ia].x, part[ia].y, top), L.to_world(part[ib].x, part[ib].y, top), 
			L.to_world(part[ic].x, part[ic].y, top), Vector3.UP, PanelMesh.K_ROOF, 0, ft, 1.0)
		pm.tri_tinted(L.to_world(part[ia].x, part[ia].y, y0), L.to_world(part[ib].x, part[ib].y, y0), 
			L.to_world(part[ic].x, part[ic].y, y0), Vector3.DOWN, PanelMesh.K_CEILING, 0, ut, 0.0)




static func _in_hole(c: Vector2, holes: Array) -> float:
	var best: = - INF
	for h: Array in holes:
		var d: Vector2 = c - (h[1] as Vector2)
		var rad: = float(h[2]) * _jag(atan2(d.y, d.x), h[1] as Vector2)
		best = maxf(best, rad - d.length())
	return best




static func _jag(a: float, centre: Vector2) -> float:
	var sd: = fposmod(centre.x * 12.9898 + centre.y * 78.233, 6.283)
	return 0.92 + 0.13 * sin(3.0 * a + sd) + 0.09 * sin(5.0 * a + sd * 1.7) + 0.06 * sin(9.0 * a - sd)




static func _hole_rim(pm: PanelMesh, L: PanelLayout, h: Array, top: float) -> void :
	var c: Vector2 = h[1]
	var rad: = float(h[2])
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(L.seed, roundi(c.x * 10.0), roundi(c.y * 10.0)))
	var mid: = top - PanelLayout.SLAB_T * 0.5
	for _i in rng.randi_range(3, 5):
		var a: = rng.randf() * TAU
		var edge: = c + Vector2(cos(a), sin(a)) * rad * _jag(a, c) * 0.98
		var hinge: = L.to_world(edge.x, edge.y, mid)
		var into: = (L.to_world(c.x, c.y, mid) - hinge)
		into.y = 0.0
		into = into.normalized()
		var sag: = deg_to_rad(rng.randf_range(25.0, 70.0))
		var along: = (into * cos(sag) - Vector3.UP * sin(sag)).normalized()
		var reach: = rng.randf_range(0.3, minf(0.8, rad * 0.7))
		var side: = into.cross(Vector3.UP).normalized()
		pm._turned(hinge + along * reach * 0.5, along, side, Vector3(reach, PanelLayout.SLAB_T * 0.8, 
			rng.randf_range(0.35, 0.8)), PanelMesh.K_CONCRETE, Color(0.6, 0.59, 0.56))
	for _i in rng.randi_range(4, 8):
		var a: = rng.randf() * TAU
		var edge: = c + Vector2(cos(a), sin(a)) * rad * _jag(a, c)
		var p0: = L.to_world(edge.x, edge.y, mid)
		var into: = (L.to_world(c.x, c.y, mid) - p0)
		into.y = 0.0
		into = into.normalized()
		var p1: = p0 + into * rng.randf_range(0.15, 0.4) + Vector3.DOWN * rng.randf_range(0.0, 0.15)
		var p2: = p1 + (into * 0.3 + Vector3.DOWN).normalized() * rng.randf_range(0.2, 0.6)
		rod(pm, p0, p1, 0.012, PanelMesh.K_STEEL, STEEL)
		rod(pm, p1, p2, 0.012, PanelMesh.K_STEEL, STEEL)




static func under_roof_holes(pm: PanelMesh, B, s: int, k: int) -> void :
	if not on or B.roof_holes.is_empty() or not B.slab_alive(s, k):
		return
	var L: PanelLayout = B.layout
	var y: = L.floor_y(k)
	for h: Array in B.roof_holes:
		if int(h[0]) != s:
			continue
		var c: Vector2 = h[1]
		var rad: = float(h[2])
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(Vector3i(L.seed, roundi(c.x * 10.0), roundi(c.y * 10.0))) ^ 20907
		for _i in rng.randi_range(2, 4):
			var o: = Vector2(rng.randf_range( - rad, rad), rng.randf_range( - rad, rad)) * 0.6
			var w: = rng.randf_range(0.4, 1.0) * rad
			var bx: = pm.local_box(c.x + o.x - w * 0.5, c.y + o.y - w * 0.4, c.x + o.x + w * 0.5, 
				c.y + o.y + w * 0.4, y, y + rng.randf_range(0.06, 0.22))
			pm.solid(bx.position, bx.end, PanelMesh.K_RUBBLE, Color.WHITE, PanelMesh.FRESH, 63 & ~ 8)
		for _i in rng.randi_range(1, 2):
			var at: = L.to_world(c.x + rng.randf_range(-0.5, 0.5) * rad, c.y + rng.randf_range(-0.5, 0.5) * rad, 
				y + 0.12)
			var along: = Vector3(rng.randf_range(-1, 1), rng.randf_range(0.1, 0.35), rng.randf_range(-1, 1)).normalized()
			pm._turned(at, along, along.cross(Vector3.UP).normalized(), 
				Vector3(rng.randf_range(0.5, 1.0), PanelLayout.SLAB_T * 0.8, rng.randf_range(0.4, 0.8)), 
				PanelMesh.K_CONCRETE, Color(0.62, 0.61, 0.58))
