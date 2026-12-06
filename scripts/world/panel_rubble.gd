class_name PanelRubble
extends RefCounted













const CELL: = 0.8
const HEADROOM: = preload("res://scripts/world/rubble_headroom.gd")

const HEAP_GROUND: = preload("res://scripts/world/heap_ground.gd")

const TRENCH_CUT: = preload("res://scripts/world/heap_trench_cut.gd")





const SPILL_V: = 4.5
const SPILL_U: = 3.6








const SINK: = 0.06
static var old_edge: = UserArgs.args.has("--oldrubbleedge")








const EDGE_VAR: = 0.45
const EDGE_RAG: = 0.16
const FOOT_CHUNKS: = 0.75
const FOOT_REACH: = 0.75
static var old_foot: = UserArgs.args.has("--oldrubblefoot")







static var shut_to_hulls: bool = not UserArgs.args.has("--oldheaphulls")





static var old_cut: bool = UserArgs.args.has("--oldrubblecut")

var node: Node3D = null
var boxes: = PackedInt32Array()
var peak: = 0.0

var _s: = 0
var _k0: = 0
var _aged: = false
var on_ground: = false
var reach: = Rect2()

var _runs: TrenchRuns = null
var _drop: PanelMesh = null

var _ghs: = PackedFloat32Array()
var _gL: PanelLayout = null
var _gu0: = 0.0
var _gv0: = 0.0
var _gu1: = 1.0
var _gv1: = 1.0
var _gnu: = 1
var _gnv: = 1
var _gbase: = 0.0
var _gsink: = 0.0

var _gtri: = false







static var _w: = PanelMesh.FRESH


func hull_rect() -> Rect2:
	if not shut_to_hulls or not on_ground or node == null or not is_instance_valid(node):
		return Rect2()
	return reach


static func make(block, s: int, k0: int, aged: = false) -> PanelRubble:
	var R: = PanelRubble.new()
	R._s = s
	R._k0 = k0
	R._aged = aged
	_w = 1.0 if aged else PanelMesh.FRESH
	R._build(block, s, k0)
	_w = PanelMesh.FRESH
	return R




func remake(block) -> void :


	var hidden: bool = node != null and is_instance_valid(node) and not node.visible
	if node != null and is_instance_valid(node):
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
		node.queue_free()
	node = null
	_w = 1.0 if _aged else PanelMesh.FRESH
	_build(block, _s, _k0, false)
	_w = PanelMesh.FRESH
	if hidden and node != null and is_instance_valid(node):
		var claimed: = false
		for c in block.get_children():
			if c.has_method(&"heap_remade") and c.get("heap") == self:
				c.heap_remade(node)
				claimed = true
		node.visible = not claimed



func section() -> int:
	return _s



func _dst(pm: PanelMesh, at: Vector3) -> PanelMesh:
	return _drop if _runs != null and TRENCH_CUT.over(_runs, at) else pm


func _build(block, s: int, k0: int, boxes_too: = true) -> void :
	var L: PanelLayout = block.layout
	var sec: = L.sections[s]
	on_ground = k0 == 0
	var base: = L.floor_y(k0)
	var fallen: = float(block.storeys - k0 + 1)
	peak = fallen * PanelLayout.STOREY_H * PanelFall.CRUSH * 1.35 + 0.5
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed * 131 + s * 17 + k0
	var sink: = 0.0 if old_edge else SINK





	var su: = SPILL_U if on_ground else 0.0
	var sv: = SPILL_V if on_ground else 0.0

	var lobe: = EDGE_VAR if on_ground and not old_foot else 0.0
	var u0: = sec.u0 - su * (1.0 + lobe)
	var u1: = sec.u1 + su * (1.0 + lobe)
	var v0: = - sv * (1.0 + lobe)
	var v1: = PanelLayout.DEPTH + sv * (1.0 + lobe)
	var nu: = maxi(2, int(ceil((u1 - u0) / CELL)))
	var nv: = maxi(2, int(ceil((v1 - v0) / CELL)))




	var eased: bool = HEAP_GROUND.slope_on
	if eased:
		var n_in_u: = maxi(1, int(ceil((sec.u1 - sec.u0) / CELL)))
		var cell_u: = (sec.u1 - sec.u0) / float(n_in_u)
		var k_u: = int(ceil(su * (1.0 + lobe) / cell_u)) if su > 0.0 else 0
		u0 = sec.u0 - float(k_u) * cell_u
		u1 = sec.u1 + float(k_u) * cell_u
		nu = n_in_u + 2 * k_u
		var n_in_v: = maxi(1, int(ceil(PanelLayout.DEPTH / CELL)))
		var cell_v: = PanelLayout.DEPTH / float(n_in_v)
		var k_v: = int(ceil(sv * (1.0 + lobe) / cell_v)) if sv > 0.0 else 0
		v0 = - float(k_v) * cell_v
		v1 = PanelLayout.DEPTH + float(k_v) * cell_v
		nv = n_in_v + 2 * k_v



	var n_sec: = L.sections.size()
	var lo_open: bool = s == 0 or block.cell[block.chunk_index(s - 1, k0)] == 0
	var hi_open: bool = s == n_sec - 1 or block.cell[block.chunk_index(s + 1, k0)] == 0

	var room: Array = HEADROOM.caps(block, s, k0, base)
	var hs: = PackedFloat32Array()
	hs.resize((nu + 1) * (nv + 1))
	var ps: = PackedVector3Array()
	ps.resize((nu + 1) * (nv + 1))

	var und: = PackedByteArray()
	und.resize((nu + 1) * (nv + 1))
	var ph: = Vector2(rng.randf() * 50.0, rng.randf() * 50.0)
	var cu: = (sec.u0 + sec.u1) * 0.5
	var cv: = PanelLayout.DEPTH * 0.5
	for j in nv + 1:
		for i in nu + 1:
			var u: = lerpf(u0, u1, float(i) / float(nu))
			var v: = lerpf(v0, v1, float(j) / float(nv))
			var h: = 0.0


			var under: = v > 0.0 and v < PanelLayout.DEPTH\
			and ((u < sec.u0 and not lo_open) or (u > sec.u1 and not hi_open))





			var u_place: = u
			if eased:
				under = v > 0.001 and v < PanelLayout.DEPTH - 0.001\
				and ((u < sec.u0 - 0.001 and not lo_open) or (u > sec.u1 + 0.001 and not hi_open))
			if under:
				u = clampf(u, sec.u0, sec.u1)
				und[j * (nu + 1) + i] = 1
			if not under or eased:

				var ou: = maxf(absf(u - cu) - PanelLayout.SECTION_L * 0.5, 0.0)
				var ov: = maxf(absf(v - cv) - PanelLayout.DEPTH * 0.5, 0.0)
				var prof: = 0.0
				if ou <= 0.0 and ov <= 0.0:


					var du: = absf(u - cu) / (PanelLayout.SECTION_L * 0.5)
					var dv: = absf(v - cv) / (PanelLayout.DEPTH * 0.5)
					prof = 1.0 - pow(maxf(du, dv), 2.2) * 0.55
				elif Vector2(ou / maxf(su, 0.1), ov / maxf(sv, 0.1)).length() < 1.0 + lobe + EDGE_RAG:





					var out: = _spill_out(ou, ov, su, sv, u, v, ph, lobe)
					prof = 0.45 * maxf(0.0, 1.0 - out) * maxf(0.0, 1.0 - out)



				if prof > 0.0:
					var n: = _noise(u * 0.55 + ph.x, v * 0.55 + ph.y)
					var lumps: = _noise(u * 1.3 + ph.y, v * 1.3 + ph.x) * 0.1
					h = peak * prof * (0.8 + 0.24 * n) + lumps * prof * peak * 0.4
			h = HEADROOM.hold(h, room, u, v, sec.u0, sec.u1)

			if (i == 0 or j == 0 or i == nu or j == nv) and not (under and eased):
				h = 0.0
			hs[j * (nu + 1) + i] = maxf(h, 0.0)
			ps[j * (nu + 1) + i] = L.to_world(u_place if eased else u, v, base + maxf(h, 0.0) - sink)

	_runs = TRENCH_CUT.runs_of(block) if on_ground else null
	_drop = PanelMesh.new(L) if _runs != null else null
	if TRENCH_CUT.hold(_runs, hs, ps, nu, nv):
		for k in ps.size():
			ps[k].y = base + hs[k] - sink


	if eased and HEAP_GROUND.ease(hs, nu, nv, (u1 - u0) / float(nu), (v1 - v0) / float(nv)) > 0:
		for k in ps.size():
			ps[k].y = base + hs[k] - sink
	reach = Rect2(Vector2(ps[0].x, ps[0].z), Vector2.ZERO)
	for q in ps:
		reach = reach.expand(Vector2(q.x, q.z))
	_ghs = hs
	if eased:

		_ghs = hs.duplicate()
		for k in und.size():
			if und[k] != 0:
				_ghs[k] = 0.0
	_gL = L
	_gu0 = u0
	_gv0 = v0
	_gu1 = u1
	_gv1 = v1
	_gnu = nu
	_gnv = nv
	_gbase = base
	_gsink = sink
	_gtri = eased
	var pm: = PanelMesh.new(L)
	var faces: = PackedVector3Array()


	var smooth: = RUBBLE_SCANS.on()
	var nrm: = PackedVector3Array()
	if smooth:
		nrm.resize(ps.size())
		for j in nv + 1:
			for i in nu + 1:
				var l: = ps[j * (nu + 1) + maxi(i - 1, 0)]
				var r: = ps[j * (nu + 1) + mini(i + 1, nu)]
				var dn: = ps[maxi(j - 1, 0) * (nu + 1) + i]
				var up: = ps[mini(j + 1, nv) * (nu + 1) + i]
				var nn: = (r - l).cross(up - dn)
				if nn.length_squared() < 1e-10:
					nn = Vector3.UP
				nn = nn.normalized()
				if nn.y < 0.0:
					nn = - nn
				nrm[j * (nu + 1) + i] = nn
	for j in nv:
		for i in nu:
			var p00: = ps[j * (nu + 1) + i]
			var p10: = ps[j * (nu + 1) + i + 1]
			var p11: = ps[(j + 1) * (nu + 1) + i + 1]
			var p01: = ps[(j + 1) * (nu + 1) + i]

			if (p10 - p00).length_squared() < 1e-06 and (p11 - p01).length_squared() < 1e-06:
				continue


			if eased:
				var qu: = lerpf(u0, u1, (float(i) + 0.5) / float(nu))
				var qv: = lerpf(v0, v1, (float(j) + 0.5) / float(nv))
				if qv > 0.0 and qv < PanelLayout.DEPTH and ((qu < sec.u0 and not lo_open) or (qu > sec.u1 and not hi_open)):
					continue

			if sink > 0.0 and maxf(maxf(hs[j * (nu + 1) + i], hs[j * (nu + 1) + i + 1]), 
					maxf(hs[(j + 1) * (nu + 1) + i + 1], hs[(j + 1) * (nu + 1) + i])) < sink:
				continue
			var n: = (p10 - p00).cross(p01 - p00).normalized()
			if n.y < 0.0:
				n = - n
			if smooth:
				pm.quad_smooth(p00, p10, p11, p01, n, nrm[j * (nu + 1) + i], nrm[j * (nu + 1) + i + 1], 
					nrm[(j + 1) * (nu + 1) + i + 1], nrm[(j + 1) * (nu + 1) + i], PanelMesh.K_RUBBLE, 0, 
					Color(0.92, 0.91, 0.88), _w)
			else:
				pm.quad(p00, p10, p11, p01, n, PanelMesh.K_RUBBLE, 0, Color(0.92, 0.91, 0.88), _w)
			faces.append_array([p00, p10, p11, p00, p11, p01])



	for side: float in [-1.0, 1.0]:
		var stands: bool = ( not lo_open) if side < 0.0 else ( not hi_open)
		if not stands:
			continue
		var line_u: = sec.u0 if side < 0.0 else sec.u1

		if eased:
			_hall_ramp_line(pm, faces, L, line_u, side, base, sink, u0, v0, u1, v1, nu, nv, hs)
			continue
		var hv: = (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5
		var top: = _height_at(L, line_u - side * 0.5, hv, u0, v0, u1, v1, nu, nv, hs)
		if top < 0.3:
			continue
		_hall_ramp(pm, faces, L, line_u, side, top - sink, base)

	var slabs: = 6 + int(fallen * 2.0)
	if RUBBLE_SCANS.on():
		slabs = 9 + int(fallen * 3.0)
	for i in slabs:
		var u: = rng.randf_range(sec.u0 + 1.0, sec.u1 - 1.0)
		var v: = rng.randf_range(0.8, PanelLayout.DEPTH - 0.8)
		var h: = _height_at(L, u, v, u0, v0, u1, v1, nu, nv, hs)
		var at: = L.to_world(u, v, base + h * rng.randf_range(0.55, 0.9) - sink)
		var size: = Vector3(rng.randf_range(1.6, 3.2), 0.2, rng.randf_range(1.2, 2.4))
		var b: = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(0.25, 0.9))
		var pd: = _dst(pm, at)
		_slab(pd, at, size, b, PanelMesh.K_CONCRETE, Color(0.78, 0.77, 0.74))
		if rng.randf() < 0.6:
			var tip: = at + b * Vector3(size.x * 0.5, 0.0, rng.randf_range(-0.5, 0.5))
			var rod: = (b * Vector3.RIGHT).normalized()
			for r in 3:
				var o: = (b * Vector3.FORWARD) * (float(r) - 1.0) * 0.25
				var a0: = tip + o
				var a1: = tip + o + rod * rng.randf_range(0.4, 1.1) + Vector3(0, rng.randf_range(-0.2, 0.4), 0)
				pd.quad(a0, a1, a1 + Vector3(0, 0.025, 0), a0 + Vector3(0, 0.025, 0), 
					Vector3.UP.cross(rod).normalized(), PanelMesh.K_STEEL, 0, Color(0.32, 0.2, 0.13), _w)
	var panels: = 3 + int(fallen)
	for i in panels:
		var u: = rng.randf_range(sec.u0, sec.u1)
		var side: = -1.0 if rng.randf() < 0.5 else 1.0
		var v: = (rng.randf_range(-2.8, 0.8)) if side < 0.0 else (PanelLayout.DEPTH + rng.randf_range(-0.8, 2.8))
		if not on_ground:
			v = clampf(v, 0.5, PanelLayout.DEPTH - 0.5)
		var h: = _height_at(L, u, v, u0, v0, u1, v1, nu, nv, hs)
		var at: = L.to_world(u, v, base + maxf(h - sink, 0.0) + 0.1)
		var size: = Vector3(PanelLayout.WINDOW_PITCH, 0.3, rng.randf_range(1.4, PanelLayout.STOREY_H))
		var b: = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.35, 0.35))
		_slab(_dst(pm, at), at, size, b, PanelMesh.K_FACADE, Color.WHITE)

	if lobe > 0.0:
		_foot(pm, L, s, sec, base, sink, su, sv, ph, lobe, lo_open, hi_open)



	if RUBBLE_SCANS.on():
		_lumps_on(pm, L, s, sec, base, sink, u0, v0, u1, v1, nu, nv, hs)
	node = MeshInstance3D.new()
	(node as MeshInstance3D).mesh = pm.commit(PanelBlock.material(block.style))
	node.name = "Rubble_%d" % s
	block.add_child(node)

	apply_focus(block)

	var body: = StaticBody3D.new()
	body.collision_layer = PanelBlock.LAYER
	body.collision_mask = 0
	var cs: = CollisionShape3D.new()
	var shape: = ConcavePolygonShape3D.new()


	shape.backface_collision = true
	shape.set_faces(faces)
	cs.shape = shape
	body.add_child(cs)
	node.add_child(body)
	_drop = null

	if boxes_too and on_ground and block.arena != null:
		var wr: = L.world_rect(Rect2(sec.u0 + 1.2, 1.4, PanelLayout.SECTION_L - 2.4, PanelLayout.DEPTH - 2.8))
		var core_h: = minf(peak * 0.8, 3.0)
		var opts: = {"dress": false, "body": false, "fixed": true, "walk": false, 
			"sight": core_h > 1.8, "rubble": true}
		boxes.append(block.arena.add_box(Vector3(wr.get_center().x, 0.0, wr.get_center().y), 
			Vector3(wr.size.x, core_h, wr.size.y), null, opts))

		for edge in [[-1.8, -0.6], [PanelLayout.DEPTH + 0.6, PanelLayout.DEPTH + 1.8]]:
			var er: = L.world_rect(Rect2(sec.u0 + 0.6, float(edge[0]), PanelLayout.SECTION_L - 1.2, 
				float(edge[1]) - float(edge[0])))
			boxes.append(block.arena.add_box(Vector3(er.get_center().x, 0.0, er.get_center().y), 
				Vector3(er.size.x, 1.05, er.size.y), null, 
				{"dress": false, "body": false, "fixed": true, "walk": false, "sight": false}))


func _slab(pm: PanelMesh, at: Vector3, size: Vector3, b: Basis, kind: int, tint: Color) -> void :

	var hx: = b.x * size.x * 0.5
	var hy: = b.y * size.y * 0.5
	var hz: = b.z * size.z * 0.5
	var pairs: = [[hy, hx, hz], [ - hy, hx, - hz], [hx, hy, - hz], [ - hx, hy, hz], [hz, hx, - hy], [ - hz, hx, hy]]

	var brk: = _k_break()
	if kind == PanelMesh.K_CONCRETE and brk == PanelMesh.K_HEAP:
		kind = PanelMesh.K_HEAP
	for i in pairs.size():
		var n: Vector3 = pairs[i][0]
		var e1: Vector3 = pairs[i][1]
		var e2: Vector3 = pairs[i][2]
		var c: = at + n
		var k: = kind if i < 2 else brk
		pm.quad(c - e1 - e2, c + e1 - e2, c + e1 + e2, c - e1 + e2, n.normalized(), k, 
			PanelLayout.Side.YARD, tint, _w)





static func _spill_out(ou: float, ov: float, su: float, sv: float, u: float, v: float, ph: Vector2, 
		lobe: float) -> float:
	var out: = Vector2(ou / maxf(su, 0.1), ov / maxf(sv, 0.1)).length()
	if lobe <= 0.0:
		return out

	var n: = clampf((_noise(u * 0.27 + ph.x * 1.7, v * 0.27 + ph.y * 1.3) - 0.5) * 2.4 + 0.5, 0.0, 1.0)
	var rag: = _noise(u * 1.15 + ph.y * 0.7, v * 1.15 - ph.x * 0.9) - 0.5
	return out / (1.0 + lobe * (2.0 * n - 1.0)) + rag * EDGE_RAG








func _foot(pm: PanelMesh, L: PanelLayout, s: int, sec: PanelLayout.Section, base: float, sink: float, su: float, 
		sv: float, ph: Vector2, lobe: float, lo_open: bool, hi_open: bool) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed * 977 + s * 29 + 3

	var edge: = clampf(1.0 - sqrt(sink / maxf(peak * 0.45 * 0.9, 0.05)), 0.5, 0.95)
	var lu: = sec.u1 - sec.u0
	var lv: = PanelLayout.DEPTH


	var sides: = [lu, lv if hi_open else 0.0, lu, lv if lo_open else 0.0]
	var total: = 0.0
	for x: float in sides:
		total += x
	var want: = int((total + PI * (su + sv)) * FOOT_CHUNKS)
	var tints: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE]
	for _k in want:
		var at_s: = rng.randf() * total
		var side: = 0
		while side < 3 and at_s > float(sides[side]):
			at_s -= float(sides[side])
			side += 1

		var u: = 0.0
		var v: = 0.0
		var dir: = Vector2.ZERO
		var reach: = sv
		var slide: = rng.randf_range(-0.5, 0.5)
		match side:
			0:
				u = sec.u0 + at_s + slide * su
				dir = Vector2(0.0, -1.0)
			1:
				u = sec.u1
				v = at_s + slide * sv
				dir = Vector2(1.0, 0.0)
				reach = su
			2:
				u = sec.u1 - at_s + slide * su
				v = lv
				dir = Vector2(0.0, 1.0)
			_:
				u = sec.u0
				v = lv - at_s + slide * sv
				dir = Vector2(-1.0, 0.0)
				reach = su

		var t: = pow(rng.randf(), 1.6) * 1.08 - 0.08
		var lob: = clampf((_noise(u * 0.27 + ph.x * 1.7, v * 0.27 + ph.y * 1.3) - 0.5) * 2.4 + 0.5, 0.0, 1.0)
		var d: = reach * (1.0 + lobe * (2.0 * lob - 1.0)) * (edge + t * FOOT_REACH)
		u += dir.x * d
		v += dir.y * d

		if v > -0.4 and v < lv + 0.4 and ((u < sec.u0 + 0.4 and not lo_open) or (u > sec.u1 - 0.4 and not hi_open)):
			continue

		var w: = lerpf(0.13, 0.58, pow(rng.randf(), 1.7)) * lerpf(1.0, 0.5, clampf(t, 0.0, 1.0))

		var at: = L.to_world(u, v, base)
		if rng.randf() < 0.3:
			_lump(_dst(pm, at), at, w, maxf(w * rng.randf_range(0.18, 0.32), 0.05), rng, PanelMesh.K_FACADE, Color.WHITE, 
				tints)
		else:
			var g: = rng.randf_range(0.66, 0.8)
			_lump(_dst(pm, at), at, w, maxf(w * rng.randf_range(0.25, 0.5), 0.05), rng, _k_break(), 
				Color(g, g * 0.99, g * 0.95), tints)




func _lumps_on(pm: PanelMesh, L: PanelLayout, s: int, sec: PanelLayout.Section, base: float, sink: float, u0: float, 
		v0: float, u1: float, v1: float, nu: int, nv: int, hs: PackedFloat32Array) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed * 613 + s * 41 + _k0 * 7 + 11
	var tints: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE]
	var want: = int((u1 - u0) * (v1 - v0) * 0.32)
	for _k in want:
		var u: = rng.randf_range(u0, u1)
		var v: = rng.randf_range(v0, v1)
		var h: = _height_at(L, u, v, u0, v0, u1, v1, nu, nv, hs)
		if h < 0.2:
			continue
		var w: = lerpf(0.16, 0.85, pow(rng.randf(), 2.2))
		var at: = L.to_world(u, v, base + h - sink - w * 0.12)
		var g: = rng.randf_range(0.62, 0.86)
		var col: = Color(g, g * 0.99, g * 0.96)
		if rng.randf() < 0.12:
			col = Color(0.62, 0.45, 0.38)
		_lump(_dst(pm, at), at, w, maxf(w * rng.randf_range(0.3, 0.6), 0.06), rng, PanelMesh.K_HEAP, col, tints)




func _lump(pm: PanelMesh, at: Vector3, w: float, h: float, rng: RandomNumberGenerator, kind: int, tint: Color, 
		tints: Array[Color]) -> void :
	tints[0] = tint
	tints[1] = tint
	tints[2] = tint
	var apex: = at + Vector3(rng.randf_range(-0.2, 0.2) * w, h, rng.randf_range(-0.2, 0.2) * w)
	var yaw: = rng.randf() * TAU
	var pts: Array[Vector3] = []
	for k in 3:
		var a: = yaw + TAU * (float(k) + rng.randf_range(-0.15, 0.15)) / 3.0
		var r: = w * rng.randf_range(0.5, 0.8)
		pts.append(at + Vector3(cos(a) * r, -0.03, sin(a) * r))
	for k in 3:
		var b: Vector3 = pts[k]
		var c: Vector3 = pts[(k + 1) % 3]
		var n: = (c - b).cross(apex - b).normalized()
		if n.dot((b + c) * 0.5 - at) < 0.0:
			n = - n
		pm.tri_tinted(apex, b, c, n, kind, PanelLayout.Side.YARD, tints, _w)



static func _k_break() -> int:
	return PanelMesh.K_HEAP if RUBBLE_SCANS.on() else PanelMesh.K_BREAK


const RUBBLE_SCANS: = preload("res://scripts/world/rubble_scans.gd")


static func _noise(x: float, y: float) -> float:
	var ix: = floorf(x)
	var iy: = floorf(y)
	var fx: = x - ix
	var fy: = y - iy
	var a: = _h(ix, iy)
	var b: = _h(ix + 1.0, iy)
	var c: = _h(ix, iy + 1.0)
	var d: = _h(ix + 1.0, iy + 1.0)
	var ux: = fx * fx * (3.0 - 2.0 * fx)
	var uy: = fy * fy * (3.0 - 2.0 * fy)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uy)





func _hall_ramp(pm: PanelMesh, faces: PackedVector3Array, L: PanelLayout, line_u: float, 
		side: float, top: float, base: float) -> void :
	var va: = PanelLayout.YARD_V + PanelLayout.HALL_T * 0.5
	var vb: = PanelLayout.HALL_V - PanelLayout.HALL_T * 0.5
	var far_u: = line_u + side * SPILL_U
	var a: = L.to_world(line_u, va, base + top)
	var b: = L.to_world(line_u, vb, base + top)
	var c: = L.to_world(far_u, vb, base + 0.02)
	var d: = L.to_world(far_u, va, base + 0.02)
	var n: = (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		n = - n
	pm.quad(a, b, c, d, n, PanelMesh.K_RUBBLE, 0, Color(0.92, 0.91, 0.88), _w)
	faces.append_array([a, b, c, a, c, d])







func _hall_ramp_line(pm: PanelMesh, faces: PackedVector3Array, L: PanelLayout, line_u: float, side: float, 
		base: float, sink: float, u0: float, v0: float, u1: float, v1: float, nu: int, nv: int, 
		hs: PackedFloat32Array) -> void :
	var va: = PanelLayout.YARD_V + PanelLayout.HALL_T * 0.5
	var vb: = PanelLayout.HALL_V - PanelLayout.HALL_T * 0.5
	var w: = nu + 1
	var cell_v: = (v1 - v0) / float(nv)
	var col: = clampi(int(round((line_u - u0) / ((u1 - u0) / float(nu)))), 0, nu)

	var vs: = PackedFloat32Array()
	vs.append(va)
	for j in range(int(floor((va - v0) / cell_v)) + 1, int(ceil((vb - v0) / cell_v))):
		var vj: = v0 + float(j) * cell_v
		if vj > va + 0.01 and vj < vb - 0.01:
			vs.append(vj)
	vs.append(vb)
	var top: = 0.0
	var hh: = PackedFloat32Array()
	for v: float in vs:
		var f: = clampf((v - v0) / cell_v, 0.0, float(nv))
		var j0: = mini(int(f), nv - 1)
		var h: = lerpf(hs[j0 * w + col], hs[(j0 + 1) * w + col], f - float(j0))
		hh.append(h)
		top = maxf(top, h)
	if top < 0.3:
		return
	var far_u: = line_u + side * maxf(SPILL_U, top / HEAP_GROUND.EDGE)
	for k in vs.size() - 1:
		var a: = L.to_world(line_u, vs[k], base + hh[k] - sink)
		var b: = L.to_world(line_u, vs[k + 1], base + hh[k + 1] - sink)
		var c: = L.to_world(far_u, vs[k + 1], base + 0.02)
		var d: = L.to_world(far_u, vs[k], base + 0.02)
		var n: = (b - a).cross(d - a).normalized()
		if n.y < 0.0:
			n = - n
		pm.quad(a, b, c, d, n, PanelMesh.K_RUBBLE, 0, Color(0.92, 0.91, 0.88), _w)
		faces.append_array([a, b, c, a, c, d])


static func _h(x: float, y: float) -> float:
	var v: = sin(x * 127.1 + y * 311.7) * 43758.5453
	return v - floorf(v)


func _height_at(L: PanelLayout, u: float, v: float, u0: float, v0: float, u1: float, v1: float, 
		nu: int, nv: int, hs: PackedFloat32Array) -> float:
	var i: = clampi(int(round((u - u0) / (u1 - u0) * float(nu))), 0, nu)
	var j: = clampi(int(round((v - v0) / (v1 - v0) * float(nv))), 0, nv)
	return hs[j * (nu + 1) + i]




func top_at(p: Vector3) -> float:
	if _gL == null or _ghs.is_empty():
		return - INF
	var q: = _gL.to_local(p)
	var fu: = (q.x - _gu0) / maxf(_gu1 - _gu0, 0.01) * float(_gnu)
	var fv: = (q.y - _gv0) / maxf(_gv1 - _gv0, 0.01) * float(_gnv)
	if fu < 0.0 or fv < 0.0 or fu > float(_gnu) or fv > float(_gnv):
		return - INF
	var i: = mini(int(fu), _gnu - 1)
	var j: = mini(int(fv), _gnv - 1)
	var tu: = fu - float(i)
	var tv: = fv - float(j)
	var w: = _gnu + 1



	if _gtri:
		var h00: = _ghs[j * w + i]
		var h10: = _ghs[j * w + i + 1]
		var h11: = _ghs[(j + 1) * w + i + 1]
		var h01: = _ghs[(j + 1) * w + i]
		var ht: = (h00 + (h10 - h00) * tu + (h11 - h10) * tv) if tu >= tv else (h00 + (h11 - h01) * tu + (h01 - h00) * tv)
		return _gbase + ht - _gsink
	var h: = lerpf(lerpf(_ghs[j * w + i], _ghs[j * w + i + 1], tu), 
		lerpf(_ghs[(j + 1) * w + i], _ghs[(j + 1) * w + i + 1], tu), tv)
	return _gbase + h - _gsink




func apply_focus(block) -> void :
	if node == null or not is_instance_valid(node):
		return
	var hidden: bool = not old_cut and block.focus >= 0 and _k0 > block.focus
	(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if hidden\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_ON



func clear(arena) -> void :
	if arena == null:
		return
	for id in boxes:
		arena.remove_box(id)
	boxes.clear()
