class_name PanelRuin
extends RefCounted





















static var on: = not UserArgs.args.has("--oldopenroof")


const STEP: = 0.24

const GONE: = 0.035

const LIFT: = 0.004


const JOINT: = 0.003
const CONCRETE: = Color(0.62, 0.61, 0.58)
const BREAK: = Color(0.72, 0.71, 0.69)



static func ledges(pm: PanelMesh, B, s: int, k: int) -> void :
	if not on or k != B.storeys - 1 or B.roof_alive(s):
		return
	var L: PanelLayout = B.layout
	var top: = L.roof_y()
	var mid: = Vector2(L.length * 0.5, PanelLayout.DEPTH * 0.5)
	var pieces: Array = B.chunk_pieces(s, k)
	var reach: = top - PanelLayout.SLAB_T - 0.05
	for p: PanelPiece in pieces:
		if not p.alive or p.y1 < reach:
			continue
		var w: PanelLayout.Wall = L.walls[p.wall]
		var prev: = false
		var next: = false
		for q: PanelPiece in pieces:
			if q == p or q.wall != p.wall or not q.alive or q.y1 < reach:
				continue
			if absf(q.t1 - p.t0) < 0.03:
				prev = true
			if absf(q.t0 - p.t1) < 0.03:
				next = true


		var cut: = L.end_reach(p.wall).abs()
		var t0: = maxf(p.t0, cut.x)
		var t1: = minf(p.t1, w.length() - cut.y)
		if t1 - t0 < 0.05:
			continue
		var d: = (w.b - w.a).normalized()
		var n: = Vector2( - d.y, d.x)
		var c: = w.a + d * ((t0 + t1) * 0.5)
		if w.exterior:
			_ledge(pm, L, p, w, 1.0 if (mid - c).dot(n) > 0.0 else -1.0, w.t * 0.5, top, t0, t1, prev, next)
		elif p.role == PanelPiece.Role.HALF:


			var sec: PanelLayout.Section = L.sections[w.section]
			var home: = Vector2((sec.u0 + sec.u1) * 0.5, PanelLayout.DEPTH * 0.5)
			_ledge(pm, L, p, w, 1.0 if (home - c).dot(n) > 0.0 else -1.0, JOINT - w.t * 0.5, top, t0, t1, prev, next)
		else:
			_ledge(pm, L, p, w, 1.0, 0.0, top, t0, t1, prev, next)
			_ledge(pm, L, p, w, -1.0, 0.0, top, t0, t1, prev, next)



static func debris(pm: PanelMesh, B, s: int, k: int) -> void :
	if not on or k != B.storeys - 1 or B.roof_alive(s):
		return
	var L: PanelLayout = B.layout
	var pieces: Array = B.chunk_pieces(s, k)
	for room in PanelLayout.ROOMS:
		if room == PanelLayout.Room.STAIR:
			continue
		_room(pm, L, s, k, room, pieces)





static func _ledge(pm: PanelMesh, L: PanelLayout, p: PanelPiece, w: PanelLayout.Wall, side: float, from: float, 
		top: float, t0: float, t1: float, prev: bool, next: bool) -> void :
	var d: = (w.b - w.a).normalized()
	var nl: = Vector2( - d.y, d.x) * side
	var nw: = (L.u_dir() * nl.x + L.v_dir() * nl.y).normalized()
	var dw: = (L.u_dir() * d.x + L.v_dir() * d.y).normalized()
	var lift: = 0.0 if w.along_u() else LIFT
	var yt: = top - lift
	var yb: = top - PanelLayout.SLAB_T + lift
	var steps: = maxi(1, int(ceil((t1 - t0) / STEP)))
	var sd: = L.seed * 31 + p.wall * 7 + (1 if side > 0.0 else 0)
	var outer: Array[Vector2] = []
	var inner: Array[Vector2] = []
	var wd: = PackedFloat32Array()
	for i in steps + 1:
		var t: = lerpf(t0, t1, float(i) / float(steps))
		var c: = w.a + d * t
		var o: = c + nl * from
		var width: = _width(t, sd)


		if from <= 0.0:
			width = w.t * 0.5 - from + width * 0.7
		outer.append(o)


		inner.append(o + nl * maxf(width, 0.02))
		wd.append(width - (w.t * 0.5 - from if from <= 0.0 else 0.0))
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector4i(L.seed, p.id, 1 if side > 0.0 else 0, 23150))
	for i in steps:
		if wd[i] < GONE and wd[i + 1] < GONE and from > 0.0:
			continue
		var o0: = L.to_world(outer[i].x, outer[i].y)
		var o1: = L.to_world(outer[i + 1].x, outer[i + 1].y)
		var i0: = L.to_world(inner[i].x, inner[i].y)
		var i1: = L.to_world(inner[i + 1].x, inner[i + 1].y)
		pm.quad(_at(o0, yt), _at(o1, yt), _at(i1, yt), _at(i0, yt), Vector3.UP, PanelMesh.K_ROOF, 0, Color.WHITE, 1.0)
		pm.quad(_at(o0, yb), _at(o1, yb), _at(i1, yb), _at(i0, yb), Vector3.DOWN, PanelMesh.K_CEILING, 0, 
			Color.WHITE, 0.0)
		var en: = (i1 - i0).cross(Vector3.UP).normalized()
		if en.dot(nw) < 0.0:
			en = - en
		pm.quad(_at(i0, yb), _at(i1, yb), _at(i1, yt), _at(i0, yt), en, PanelMesh.K_BREAK, 0, BREAK, 
			PanelMesh.FRESH)

		if from < 0.0:
			pm.quad(_at(o0, yb), _at(o1, yb), _at(o1, yt), _at(o0, yt), - nw, PanelMesh.K_BREAK, 0, BREAK, 
				PanelMesh.FRESH)


		if wd[i] > 0.06 and rng.randf() < 0.42:
			var a: = _at(i0.lerp(i1, rng.randf_range(0.15, 0.85)), top - PanelLayout.SLAB_T * 0.5)
			var b: = a + nw * rng.randf_range(0.1, 0.32) + Vector3.DOWN * rng.randf_range(0.0, 0.08)
			var e: = b + (nw * 0.3 + Vector3.DOWN).normalized() * rng.randf_range(0.15, 0.5)
			PanelTear.rod(pm, a, b, 0.012, PanelMesh.K_STEEL, PanelTear.STEEL)
			PanelTear.rod(pm, b, e, 0.015, PanelMesh.K_STEEL, PanelTear.STEEL)

	for e in 2:
		var i: = 0 if e == 0 else steps
		if (e == 0 and prev) or (e == 1 and next) or (wd[i] < GONE and from > 0.0):
			continue
		var o: = L.to_world(outer[i].x, outer[i].y)
		var q: = L.to_world(inner[i].x, inner[i].y)
		pm.quad(_at(o, yb), _at(q, yb), _at(q, yt), _at(o, yt), - dw if e == 0 else dw, PanelMesh.K_BREAK, 0, BREAK, 
			PanelMesh.FRESH)

	var best: = 0
	for i in wd.size():
		if wd[i] > wd[best]:
			best = i
	if wd[best] > 0.3 and rng.randf() < 0.35:
		var hinge: = _at(L.to_world(inner[best].x, inner[best].y), top - PanelLayout.SLAB_T * 0.5)
		var sag: = deg_to_rad(rng.randf_range(28.0, 68.0))
		var along: = (nw * cos(sag) + Vector3.DOWN * sin(sag)).normalized()
		var reach: = rng.randf_range(0.35, 0.85)
		pm._turned(hinge + along * reach * 0.5, along, dw, Vector3(reach, PanelLayout.SLAB_T * 0.8, 
			rng.randf_range(0.4, 0.9)), PanelMesh.K_CONCRETE, CONCRETE)




static func _width(t: float, sd: int) -> float:
	var big: = _vn(t * 0.42, sd)
	var mid: = _vn(t * 1.6, sd + 101)
	var fine: = _vn(t * 4.7, sd + 202)
	return maxf(0.0, -0.06 + 0.55 * smoothstep(0.5, 0.88, big) + 0.17 * mid + 0.07 * fine)


static func _vn(x: float, sd: int) -> float:
	var i: = floori(x)
	var f: = x - float(i)
	f = f * f * (3.0 - 2.0 * f)
	return lerpf(_h(i, sd), _h(i + 1, sd), f)


static func _h(i: int, sd: int) -> float:
	return float(hash(Vector2i(i, sd)) & 65535) / 65535.0


static func _at(p: Vector3, y: float) -> Vector3:
	return Vector3(p.x, y, p.z)



static func _room(pm: PanelMesh, L: PanelLayout, s: int, k: int, room: int, pieces: Array) -> void :
	var r: = L.room_rect(s, room).grow(-0.3)
	if r.size.x < 0.8 or r.size.y < 0.8:
		return
	var y: = L.floor_y(k)
	var hall: = room == PanelLayout.Room.HALL
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(L.seed, s, room)) ^ 32273

	for _i in rng.randi_range(1, 2) if hall else rng.randi_range(2, 4):
		var q: = _by_wall(r, rng, 0.15, 0.8)
		var a: = rng.randf_range(0.35, 1.1)
		var b: = rng.randf_range(0.3, 0.75)
		var bx: = pm.local_box(q.x - a * 0.5, q.y - b * 0.5, q.x + a * 0.5, q.y + b * 0.5, y, 
			y + rng.randf_range(0.05, 0.2))
		pm.solid(bx.position, bx.end, PanelMesh.K_RUBBLE, Color.WHITE, PanelMesh.FRESH, 63 & ~ 8)

	for _i in 0 if hall else rng.randi_range(1, 2):
		var q: = _by_wall(r, rng, 0.3, 1.1)
		var at: = L.to_world(q.x, q.y, y + rng.randf_range(0.08, 0.2))
		var along: = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(0.08, 0.35), rng.randf_range(-1.0, 1.0)).normalized()
		pm._turned(at, along, along.cross(Vector3.UP).normalized(), Vector3(rng.randf_range(0.5, 1.15), 
			PanelLayout.SLAB_T * 0.85, rng.randf_range(0.4, 0.85)), PanelMesh.K_CONCRETE, CONCRETE)

	for _i in rng.randi_range(0, 1) if hall else rng.randi_range(1, 3):
		var wood: Color = PanelTear.WOOD[rng.randi() % PanelTear.WOOD.size()]
		var wide: = rng.randf_range(0.1, 0.24)
		var q: = _by_wall(r, rng, 0.25, 1.3)
		var foot: = L.to_world(q.x, q.y, y + rng.randf_range(0.03, 0.14))
		if rng.randf() < 0.4:
			var lean: = _lean_to(L, r, q, rng, pieces, y)
			if lean != Vector3.INF:
				PanelTear.plank(pm, foot, lean, wide, 0.035, wood)
				continue
		var ang: = rng.randf() * TAU
		var length: = rng.randf_range(1.0, 2.6)
		var tip: = foot + Vector3(cos(ang), 0.0, sin(ang)) * length
		tip.y = y + rng.randf_range(0.03, 0.2)
		PanelTear.plank(pm, foot, tip, wide, 0.035, wood)



static func _by_wall(r: Rect2, rng: RandomNumberGenerator, lo: float, hi: float) -> Vector2:
	var into: = rng.randf_range(lo, minf(hi, minf(r.size.x, r.size.y) * 0.45))
	match rng.randi() % 4:
		0:
			return Vector2(rng.randf_range(r.position.x, r.end.x), r.position.y + into)
		1:
			return Vector2(rng.randf_range(r.position.x, r.end.x), r.end.y - into)
		2:
			return Vector2(r.position.x + into, rng.randf_range(r.position.y, r.end.y))
		_:
			return Vector2(r.end.x - into, rng.randf_range(r.position.y, r.end.y))




static func _lean_to(L: PanelLayout, r: Rect2, q: Vector2, rng: RandomNumberGenerator, pieces: Array, y: float) -> Vector3:
	var gaps: = [q.y - r.position.y, r.end.y - q.y, q.x - r.position.x, r.end.x - q.x]
	var best: = 0
	for i in 4:
		if gaps[i] < gaps[best]:
			best = i
	var hit: = q
	match best:
		0:
			hit.y = r.position.y - 0.28
		1:
			hit.y = r.end.y + 0.28
		2:
			hit.x = r.position.x - 0.28
		_:
			hit.x = r.end.x + 0.28
	var top: = L.to_world(hit.x, hit.y, y + rng.randf_range(1.1, 2.3))
	for p: PanelPiece in pieces:
		if p.alive and p.aabb.grow(0.12).has_point(top):
			return top
	return Vector3.INF
