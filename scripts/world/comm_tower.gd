class_name CommTower
extends RefCounted




















static var on: = not UserArgs.args.has("--notowers")


const HEIGHTS: = [8.5, 12.5, 17.0, 23.0]

const APART: = 45.0

const BAY: = 1.45
const PAINT_WHITE: = Color(0.82, 0.81, 0.78)
const PAINT_RED: = Color(0.62, 0.17, 0.12)
const GALV: = Color(0.56, 0.57, 0.56)

static var _all: Array = []



static func dress_city(arena, raised: Array, map_seed: int) -> void :
	_all = _all.filter( func(e: Array) -> bool: return is_instance_valid(e[0]))
	if not on or raised.is_empty():
		return
	var want: = 3 if raised.size() < 14 else 4
	var order: Array = raised.duplicate()

	order.sort_custom(_first.bind(map_seed))
	var heights: Array = HEIGHTS.duplicate()
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 28900
	for i in range(heights.size() - 1, 0, -1):
		var j: = rng.randi() % (i + 1)
		var t: float = heights[i]
		heights[i] = heights[j]
		heights[j] = t
	var picked: Array = []
	for blk in order:
		if picked.size() >= want:
			break
		var c: Vector2 = (blk.layout.rect as Rect2).get_center()
		var near: = false
		for p in picked:
			if (p.layout.rect as Rect2).get_center().distance_to(c) < APART:
				near = true
				break
		if near:
			continue
		if _raise(arena, blk, float(heights[picked.size() % heights.size()])):
			picked.append(blk)


static func _first(a, b, map_seed: int) -> bool:
	if a.storeys != b.storeys:
		return a.storeys > b.storeys
	return hash(Vector2i(a.layout.seed, map_seed)) < hash(Vector2i(b.layout.seed, map_seed))



static func _raise(arena, blk, h: float) -> bool:
	var L: PanelLayout = blk.layout
	var n: int = L.sections.size()
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed ^ 10839

	var order: Array = range(n)
	order.sort_custom( func(a: int, b: int) -> bool: return absf(float(a) - float(n - 1) * 0.5) < absf(float(b) - float(n - 1) * 0.5))
	for s: int in order:
		if not blk.roof_alive(s):
			continue
		var sec: = L.sections[s]

		var west_first: = rng.randf() < 0.5
		for flat in 2:
			var u: float = sec.u0 + PanelLayout.FLAT_W * 0.5 if (flat == 0) == west_first\
			else sec.u1 - PanelLayout.FLAT_W * 0.5
			var v: = PanelLayout.DEPTH * rng.randf_range(0.42, 0.62)
			var clear: = true
			for hole: Array in blk.roof_holes:
				if int(hole[0]) == s and (hole[1] as Vector2).distance_to(Vector2(u, v)) < float(hole[2]) + 1.6:
					clear = false
					break
			if not clear:
				continue
			var foot: = L.to_world(u, v, L.roof_y())
			var t: = {"s": s, "h": h, "foot": foot, "yaw": rng.randf() * TAU, "down": false, "node": null, 
				"mesh": _build(blk, h, rng)}
			blk.set_meta(&"comm_tower", t)
			_all.append([blk, t])
			arena.block_top = maxf(arena.block_top, L.roof_y() + h + 2.5)
			attach(blk, s, blk._mesh[blk.chunk_index(s, blk.storeys)])
			return true
	return false



static func attach(blk, s: int, roof: Node3D) -> void :
	if not blk.has_meta(&"comm_tower") or roof == null or not is_instance_valid(roof):
		return
	var t: Dictionary = blk.get_meta(&"comm_tower")
	if int(t.s) != s or t.down:
		return
	var mi: = MeshInstance3D.new()
	mi.name = "CommTower"
	mi.mesh = t.mesh
	roof.add_child(mi)
	mi.global_transform = Transform3D(Basis(Vector3.UP, float(t.yaw)), t.foot)
	t.node = mi




static func top_near(blk, p: Vector2, r: float) -> float:
	if not blk.has_meta(&"comm_tower"):
		return - INF
	var t: Dictionary = blk.get_meta(&"comm_tower")
	var foot: Vector3 = t.foot
	if t.down or Vector2(foot.x, foot.z).distance_to(p) > r + 1.0:
		return - INF
	return foot.y + float(t.h) + 2.2




static func fall(blk, s: int, lean: Vector3, foot_to: float) -> void :
	if not blk.has_meta(&"comm_tower"):
		return
	var t: Dictionary = blk.get_meta(&"comm_tower")
	if int(t.s) != s or t.down:
		return
	_topple(blk, t, lean, foot_to)




static func blast(at: Vector3, kind: int, size: float, grad: bool, quiet: = false) -> void :
	if _all.is_empty():
		return
	var reach: = 1.2 * BlockHitFX.power_of(kind, size, grad)
	for e: Array in _all:
		var blk = e[0]
		var t: Dictionary = e[1]
		if t.down or not is_instance_valid(blk):
			continue
		var foot: Vector3 = t.foot
		var h: float = t.h

		var y: = clampf(at.y - foot.y, 0.0, h)
		var off: = at - (foot + Vector3.UP * y)
		if off.length() > reach + 0.4:
			continue
		if quiet:
			t.down = true
			if t.node != null and is_instance_valid(t.node):
				(t.node as Node).queue_free()
			t.node = null
			continue
		var away: = - off
		away.y = 0.0
		_topple(blk, t, away if away.length_squared() > 0.01 else Vector3.RIGHT, foot.y)


static func _topple(blk, t: Dictionary, lean: Vector3, foot_to: float) -> void :
	t.down = true
	var g = blk.game() if blk.has_method("game") else null
	var mi: MeshInstance3D = t.node
	if mi == null or not is_instance_valid(mi):
		mi = MeshInstance3D.new()
		mi.mesh = t.mesh
		blk.add_child(mi)
		mi.global_transform = Transform3D(Basis(Vector3.UP, float(t.yaw)), t.foot)
	else:
		mi.reparent(blk, true)
	t.node = mi
	var ld: = Vector3(lean.x, 0.0, lean.z)
	if ld.length_squared() < 0.0001:
		ld = Vector3.RIGHT
	ld = ld.normalized()
	var axis: = Vector3.UP.cross(ld).normalized()
	var base: = mi.global_transform
	var foot0: Vector3 = base.origin
	var h: float = t.h
	var ground: = 0.0

	var c: = clampf((ground + 0.3 - foot_to) / h, -0.95, 0.2)
	var end_ang: = clampf(acos(c), deg_to_rad(70.0), deg_to_rad(118.0))
	var secs: = 1.1 + 0.05 * h
	var tw: Tween = blk.create_tween()
	tw.tween_method(_pose.bind(mi, base, axis, end_ang, foot0, foot_to), 0.0, 1.0, secs)\
	.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_broke.bind(g, mi, ld, h))


static func _pose(x: float, mi: MeshInstance3D, base: Transform3D, axis: Vector3, end_ang: float, foot0: Vector3, 
		foot_to: float) -> void :
	if not is_instance_valid(mi):
		return
	var foot: = Vector3(foot0.x, lerpf(foot0.y, foot_to, minf(x * 1.6, 1.0)), foot0.z)
	mi.global_transform = Transform3D(Basis(axis, end_ang * x) * base.basis, foot)


static func _broke(g, mi: MeshInstance3D, ld: Vector3, h: float) -> void :
	if not is_instance_valid(mi):
		return
	if g != null and is_instance_valid(g) and g.has_method("spawn_dust"):
		var foot: = mi.global_position
		var tip: = foot + mi.global_transform.basis.y.normalized() * h
		for p: Vector3 in [tip, foot.lerp(tip, 0.5)]:
			g.spawn_dust(Vector3(p.x, maxf(p.y, 0.2), p.z), ld + Vector3(0, 0.3, 0), 4, 2.0, 2.6)
		g.on_sound(null, tip, Game.Sfx.IMPACT, true, 3.0)
	mi.queue_free()





static func _build(blk, h: float, rng: RandomNumberGenerator) -> ArrayMesh:
	var L: PanelLayout = blk.layout
	var pm: = PanelMesh.new(L)
	var banded: = h >= 15.0
	var r0: = 0.62 + h * 0.012
	var r1: = 0.26
	var n: = maxi(4, int(round(h / BAY)))
	var plinth: = 0.32
	pm.solid(Vector3(-0.95, 0.0, -0.95), Vector3(0.95, plinth, 0.95), PanelMesh.K_CONCRETE, Color.WHITE, 1.0, 63 & ~ 8)
	var legs: Array[float] = [PI * 0.5, PI * 0.5 + TAU / 3.0, PI * 0.5 + TAU * 2.0 / 3.0]
	for j in n:
		var ya: = plinth + (h - plinth) * float(j) / float(n)
		var yb: = plinth + (h - plinth) * float(j + 1) / float(n)
		var paint: Color = PAINT_WHITE
		if banded:
			paint = PAINT_RED if (j * 7 / n) % 2 == 0 else PAINT_WHITE
		for i in 3:
			var a0: = _leg(legs[i], ya, plinth, h, r0, r1)
			var b0: = _leg(legs[i], yb, plinth, h, r0, r1)
			var b1: = _leg(legs[(i + 1) % 3], yb, plinth, h, r0, r1)
			_bar(pm, a0, b0, 0.045, paint)


			var ring: = Vector3.UP * (0.004 * float(i))
			_bar(pm, _inset(b0, b1) + ring, _inset(b1, b0) + ring, 0.022, paint)
			_bar(pm, _inset(a0, b1), _inset(b1, a0), 0.018, paint)

	for i in 3:
		var a: = legs[i] + PI / 3.0
		var at: = Vector3(cos(a), 0.0, sin(a)) * (r1 + 0.22) + Vector3.UP * (h - 0.9)
		var out: = Vector3(cos(a), 0.0, sin(a))
		pm._turned(at, Vector3.UP, out.cross(Vector3.UP), Vector3(1.35, 0.1, 0.3), PanelMesh.K_JOINERY, PAINT_WHITE)
	for _d in rng.randi_range(1, 2):
		var a: = legs[rng.randi() % 3] + rng.randf_range(-0.3, 0.3)
		var y: = rng.randf_range(0.45, 0.75) * h
		var r: = lerpf(r0, r1, (y - plinth) / (h - plinth))
		var out: = Vector3(cos(a), 0.0, sin(a))
		pm._turned(out * (r + 0.2) + Vector3.UP * y, out, out.cross(Vector3.UP), Vector3(0.22, 0.75, 0.75), 
			PanelMesh.K_JOINERY, PAINT_WHITE)
	_bar(pm, Vector3.UP * h, Vector3.UP * (h + 2.2), 0.02, GALV)
	return pm.commit(PanelBlock.material(blk.style))



static func _inset(a: Vector3, b: Vector3) -> Vector3:
	return a + (b - a).normalized() * 0.04


static func _leg(a: float, y: float, plinth: float, h: float, r0: float, r1: float) -> Vector3:
	var r: = lerpf(r0, r1, (y - plinth) / (h - plinth))
	return Vector3(cos(a) * r, y, sin(a) * r)



static func _bar(pm: PanelMesh, a: Vector3, b: Vector3, r: float, paint: Color) -> void :
	var ax: = b - a
	if ax.length_squared() < 1e-06:
		return
	var s: = ax.cross(Vector3.UP)
	if s.length_squared() < 1e-06:
		s = ax.cross(Vector3.RIGHT)
	s = s.normalized() * r
	var u: = s.cross(ax).normalized() * r
	for k in 4:
		var nrm: = (s if k == 0 else (u if k == 1 else ( - s if k == 2 else - u))).normalized()
		var e: = u if k % 2 == 0 else s
		var c0: = a + nrm * r
		var c1: = b + nrm * r
		pm.quad(c0 - e, c1 - e, c1 + e, c0 + e, nrm, PanelMesh.K_JOINERY, 0, paint, 1.0)
