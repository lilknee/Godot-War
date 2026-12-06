class_name PanelFall
extends Node3D




















const G: = 8.2

const CRUSH: = 0.13

const CRUSH_S: = 0.22

const LEAN_MAX: = deg_to_rad(5.5)

const SETTLE_S: = 1.1













static var old_fall: = UserArgs.args.has("--oldfallpop")

const SINK_SETTLE: = 1.0

const SLAB_STAY: = 40.0
const SLAB_SINK_S: = 4.0

class Piece:
	var node: Node3D = null
	var y0: = 0.0
	var drop: = 0.0
	var t_land: = 0.0
	var landed: = false
	var crush_t: = 0.0
	var base: = Transform3D.IDENTITY



class Slab:
	var node: MeshInstance3D = null
	var foot: = Vector3.ZERO
	var out: = Vector3.ZERO
	var axis: = Vector3.ZERO
	var ang: = 0.0
	var w: = 0.0
	var vy: = 0.0
	var drop: = 0.0
	var floor_y: = 0.0
	var size: = Vector3.ONE
	var done: = false

	var drawn: = false
	var t0_inv: = Transform3D.IDENTITY

var _pieces: Array[Piece] = []
var _slabs: Array[Slab] = []
var _t: = 0.0
var _lean_axis: = Vector3.RIGHT
var _lean_pivot: = Vector3.ZERO
var _end_t: = 0.0
var _rubble: Node3D = null
var _on_land: Callable
var _slab_mat: Material = null
var _landed_n: = 0

var block: Node3D = null
var heap = null


var _rise: MeshInstance3D = null
var _rise_base: = 0.0
var _rise_t1: = 1.0
var _rise_depth: = 3.0

var _along: = Vector3.ZERO

var _base_y: = 0.0
var _storey_h: = 2.8




var _riders: Array = []
var _rider_piece: Piece = null






func start(nodes: Array, from_k: int, base_y: float, storey_h: float, pivot: Vector3, 
		lean_dir: Vector3, rubble: Node3D, on_land: Callable, slab_mat: Material, along: = Vector3.ZERO) -> void :
	_on_land = on_land
	_rubble = rubble
	_slab_mat = slab_mat
	_lean_pivot = pivot
	_base_y = base_y
	_storey_h = storey_h
	if not old_fall and along.length_squared() > 0.01:
		_along = Vector3(along.x, 0.0, along.z).normalized()
	var ld: = Vector3(lean_dir.x, 0.0, lean_dir.z)
	if ld.length_squared() < 0.01:
		ld = Vector3.RIGHT
	ld = ld.normalized()
	_lean_axis = Vector3.UP.cross(ld).normalized()
	if _rubble != null:
		_rubble.visible = false
	for i in nodes.size():
		var n: Node3D = nodes[i]
		if n == null or not is_instance_valid(n):
			continue
		var p: = Piece.new()
		p.node = n
		p.base = n.global_transform

		var k: = from_k + i
		p.y0 = float(k) * storey_h
		var rest: = base_y + float(i) * storey_h * CRUSH
		p.drop = maxf(p.y0 - rest, 0.0)
		p.t_land = sqrt(2.0 * p.drop / G) if p.drop > 0.01 else 0.05 * float(i)
		_pieces.append(p)
		_end_t = maxf(_end_t, p.t_land + CRUSH_S)
	_end_t += SETTLE_S


	if not old_fall and _rubble is MeshInstance3D and is_instance_valid(_rubble):
		var hm: = _rubble as MeshInstance3D
		_rise = MeshInstance3D.new()
		_rise.mesh = hm.mesh
		_rise.cast_shadow = hm.cast_shadow
		add_child(_rise)
		_rise_base = base_y
		_rise_t1 = maxf(_end_t - SETTLE_S * 0.45, 0.3)
		_rise_depth = (float(heap.peak) if heap != null else 3.0) + 0.3
		_place_rise(0.0)
	set_process(true)




func carry(riders: Array, roof: Node3D) -> void :
	if old_fall or riders.is_empty():
		return
	for p in _pieces:
		if p.node == roof:
			_rider_piece = p
	for e: Array in riders:
		var mm: MultiMesh = e[0]
		var i: = int(e[1])
		if is_instance_valid(mm) and i < mm.instance_count:

			_riders.append([mm, i, e[2] if e.size() > 2 else mm.get_instance_transform(i)])
	if _rider_piece == null:
		_drop_riders()


func _place_riders() -> void :
	if _rider_piece == null or not is_instance_valid(_rider_piece.node):
		return

	var d: Transform3D = _rider_piece.node.global_transform * _rider_piece.base.affine_inverse()
	for e: Array in _riders:
		var mm: MultiMesh = e[0]
		if is_instance_valid(mm):
			mm.set_instance_transform(int(e[1]), d * (e[2] as Transform3D))


func _drop_riders() -> void :
	for e: Array in _riders:
		var mm: MultiMesh = e[0]
		if is_instance_valid(mm) and int(e[1]) < mm.instance_count:
			mm.set_instance_transform(int(e[1]), Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))
	_riders.clear()
	_rider_piece = null




func peel(foot: Vector3, out: Vector3, size: Vector3, delay: float, floor_y: float) -> void :
	var s: = Slab.new()
	var mi: = MeshInstance3D.new()
	s.foot = foot
	s.out = out.normalized()
	s.axis = Vector3.UP.cross(s.out).normalized()
	s.size = size
	var drawn: ArrayMesh = null
	if not old_fall and block != null and is_instance_valid(block):
		drawn = _panel_mesh(s)
	if drawn != null:
		mi.mesh = drawn
		s.drawn = true
		s.t0_inv = Transform3D(Basis(s.axis, Vector3.UP, s.out), foot + Vector3.UP * (size.y * 0.5)).affine_inverse()
	else:
		var bm: = BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.material_override = _slab_mat
	add_child(mi)
	s.node = mi


	s.floor_y = floor_y if old_fall else _rest_y(s)
	s.ang = - delay * 0.6
	s.w = 0.0
	_slabs.append(s)
	_place_slab(s)


func _process(delta: float) -> void :
	_t += delta
	if _pieces_done:


		var moving: = false
		for s in _slabs:
			_tick_slab(s, delta)
			moving = moving or not s.done
		if not moving:
			_settle_slabs()
		return
	var lean: = LEAN_MAX * clampf(_t / maxf(_end_t - SETTLE_S, 0.3), 0.0, 1.0)
	lean *= lean / LEAN_MAX
	for p in _pieces:
		if not is_instance_valid(p.node):
			continue
		var fallen: = minf(0.5 * G * _t * _t, p.drop)
		var sy: = 1.0
		var spread: = 1.0
		var sink: = 0.0
		if _t >= p.t_land:
			if not p.landed:
				p.landed = true
				_landed_n += 1
				if _on_land.is_valid():
					_on_land.call(p.y0 - p.drop, _landed_n)
			p.crush_t = minf(p.crush_t + delta, CRUSH_S)
			var q: = p.crush_t / CRUSH_S
			sy = lerpf(1.0, CRUSH, q * q * (3.0 - 2.0 * q))
			spread = lerpf(1.0, 1.07, q)

			if _rise != null:
				var g: = clampf((_t - (_end_t - SETTLE_S * 1.15)) / (SETTLE_S * 0.95), 0.0, 1.0)

				var depth: = (p.y0 - p.drop - _base_y) + _storey_h * CRUSH
				sink = g * g * (3.0 - 2.0 * g) * SINK_SETTLE * depth
				sy *= lerpf(1.0, 0.25, g)
		var tr: = p.base

		var lean_b: = Basis(_lean_axis, lean)
		var rel: = tr.origin - _lean_pivot
		tr.origin = _lean_pivot + lean_b * rel
		tr.basis = lean_b * tr.basis
		tr.origin.y -= fallen


		if sy < 1.0:
			var floor_w: = p.y0 - fallen
			var sc: = Basis.from_scale(Vector3(spread, sy, spread))
			if _along != Vector3.ZERO:

				var across: = _along.cross(Vector3.UP).normalized()
				var F: = Basis(_along, Vector3.UP, across)
				sc = F * Basis.from_scale(Vector3(1.0, sy, spread)) * F.transposed()
			var about: = Vector3(_lean_pivot.x, floor_w, _lean_pivot.z)
			tr = Transform3D(sc, about - sc * about) * tr
		tr.origin.y -= sink
		p.node.global_transform = tr
	for s in _slabs:
		_tick_slab(s, delta)
	if _rise != null:
		_place_rise(_t)
	if not _riders.is_empty():
		_place_riders()
	if _t >= _end_t:
		_finish()





func heap_remade(rubble: Node3D) -> void :
	_rubble = rubble
	if rubble == null or not is_instance_valid(rubble):
		return
	rubble.visible = false
	if _rise != null and is_instance_valid(_rise) and rubble is MeshInstance3D:
		_rise.mesh = (rubble as MeshInstance3D).mesh




func _place_rise(t: float) -> void :
	if _rise == null or _rubble == null or not is_instance_valid(_rubble):
		return
	var f: = clampf(t / _rise_t1, 0.0, 1.0)
	f = f * f * (3.0 - 2.0 * f)


	var up: = Transform3D(Basis.IDENTITY, Vector3(0.0, - (1.0 - f) * _rise_depth, 0.0))
	_rise.global_transform = up * _rubble.global_transform
	_rise.visible = t > 0.02


func _tick_slab(s: Slab, delta: float) -> void :
	if s.done:
		return
	if s.ang < 0.0:
		s.ang += delta
		return

	s.w += 3.2 * sin(maxf(s.ang, 0.05)) * delta + 0.6 * delta
	s.ang = minf(s.ang + s.w * delta, PI * 0.5)
	if s.ang >= PI * 0.5 - 0.01:
		s.vy += G * delta
		s.drop += s.vy * delta
		if s.foot.y - s.drop <= s.floor_y + 0.1:
			s.done = true
	_place_slab(s)


func _place_slab(s: Slab) -> void :


	var r: = Basis(s.axis, maxf(s.ang, 0.0))
	var b0: = Basis(s.axis, Vector3.UP, s.out)
	var c: = s.foot + (r * Vector3.UP) * (s.size.y * 0.5)
	c.y = maxf(c.y - s.drop, s.floor_y + s.size.z * 0.5)
	var t: = Transform3D(r * b0, c)
	s.node.global_transform = t * s.t0_inv if s.drawn else t




func _rest_y(s: Slab) -> float:
	var L: PanelLayout = block.layout
	var ground: = L.floor_y(0)
	var land: = s.foot + s.out * (s.size.y * 0.5)
	if heap != null and heap.has_method(&"top_at"):
		ground = maxf(ground, float(heap.top_at(land)) - s.size.z * 0.35)
	return ground





func _panel_mesh(s: Slab) -> ArrayMesh:
	var L: PanelLayout = block.layout
	var pm: = PanelMesh.new(L)
	var c0: = s.foot + Vector3.UP * (s.size.y * 0.5)
	var hx: = s.axis * (s.size.x * 0.5)
	var hy: = Vector3.UP * (s.size.y * 0.5)
	var hz: = s.out * (s.size.z * 0.5)
	var side: = PanelLayout.Side.STREET if s.out.dot(L.v_dir()) > 0.0 else PanelLayout.Side.YARD
	var f: = PanelMesh.FRESH
	pm.quad(c0 + hz - hx - hy, c0 + hz + hx - hy, c0 + hz + hx + hy, c0 + hz - hx + hy, s.out, PanelMesh.K_FACADE, side, 
		Color.WHITE, f)
	pm.quad(c0 - hz - hx - hy, c0 - hz + hx - hy, c0 - hz + hx + hy, c0 - hz - hx + hy, - s.out, PanelMesh.K_PLASTER, 0, 
		Color(0.72, 0.68, 0.6), f)
	var brk: = PanelMesh.K_HEAP if RUBBLE_SCANS.on() else PanelMesh.K_BREAK
	var grey: = Color(0.85, 0.84, 0.81)
	for e: Vector3 in [hx, - hx]:
		pm.quad(c0 + e - hz - hy, c0 + e + hz - hy, c0 + e + hz + hy, c0 + e - hz + hy, e.normalized(), brk, 0, grey, f)
	for e: Vector3 in [hy, - hy]:
		pm.quad(c0 + e - hz - hx, c0 + e + hz - hx, c0 + e + hz + hx, c0 + e - hz + hx, e.normalized(), brk, 0, grey, f)
	return pm.commit(PanelBlock.material(int(block.style)))


const RUBBLE_SCANS: = preload("res://scripts/world/rubble_scans.gd")


func _finish() -> void :
	set_process(false)

	_drop_riders()
	for p in _pieces:
		if is_instance_valid(p.node):
			p.node.queue_free()
	_pieces.clear()
	if _rubble != null and is_instance_valid(_rubble):
		_rubble.visible = true
	if _rise != null:
		_rise.queue_free()
		_rise = null
	if old_fall:

		var tw: = create_tween()
		tw.tween_interval(40.0)
		tw.tween_callback(queue_free)
		return

	_pieces_done = true
	set_process(true)


var _pieces_done: = false



func _settle_slabs() -> void :
	set_process(false)
	var tw2: = create_tween()
	tw2.tween_interval(SLAB_STAY)
	var any: = false
	for s in _slabs:
		if s.node != null and is_instance_valid(s.node):
			var to: = s.node.position - Vector3(0.0, s.size.z + 0.25, 0.0)
			if not any:
				tw2.tween_property(s.node, "position", to, SLAB_SINK_S).set_trans(Tween.TRANS_SINE)
				any = true
			else:
				tw2.parallel().tween_property(s.node, "position", to, SLAB_SINK_S).set_trans(Tween.TRANS_SINE)
	tw2.tween_callback(queue_free)
