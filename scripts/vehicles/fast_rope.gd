class_name FastRope
extends Node3D












































const SEGMENTS: = 14


const RELAX: = 4


const DAMP: = 0.986

const GROUND_DAMP: = 0.72
const G: = 9.81


const WIDTH: = 0.085


const COLOUR: = Color(0.24, 0.22, 0.17)


const SETTLE_T: = 1.6
const STILL: = 0.012


const GROUND_LIFT: = 0.05





const RETRACT_RATE: = 3.4

enum RopeState{HANGING, RELEASED, SETTLED, RETRACTING}

var state: int = RopeState.HANGING

var anchors: Array[Vector3] = []

var length: = 12.0

var _pos: Array[PackedVector3Array] = []
var _prev: Array[PackedVector3Array] = []



var _ground: PackedFloat32Array = PackedFloat32Array()
var _meshes: Array[MeshInstance3D] = []
var _mat: StandardMaterial3D = null
var _still_t: = 0.0
var _seg: = 1.0



var hull: Node3D = null
var ground_at: Callable = Callable()






func deploy(h: Node3D, at: Array[Vector3], rope_len: float, 
		ground: Callable) -> void :
	hull = h
	ground_at = ground
	anchors = at.duplicate()
	length = maxf(rope_len, 2.0)
	_seg = length / float(SEGMENTS - 1)
	state = RopeState.HANGING
	_pos.clear()
	_prev.clear()
	_ground.resize(anchors.size())
	for m in _meshes:
		m.queue_free()
	_meshes.clear()
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = COLOUR
	_mat.roughness = 0.95
	_mat.metallic = 0.0
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in anchors.size():
		var top: = _anchor_world(i)
		var p: = PackedVector3Array()
		p.resize(SEGMENTS)








		var out: = Vector3.RIGHT
		if hull != null:
			out = hull.global_transform.basis.x * signf(anchors[i].x)
			out.y = 0.0
			out = out.normalized() if out.length_squared() > 0.001 else Vector3.RIGHT
		var dir: = (out * 0.55 + Vector3.DOWN * 0.83).normalized()
		for k in SEGMENTS:
			p[k] = top + dir * (_seg * 0.3 * float(k))\
			+ Vector3(randf_range(-0.04, 0.04), 0.0, randf_range(-0.04, 0.04))
		_pos.append(p)
		_prev.append(p.duplicate())
		_ground[i] = 0.0
		var mi: = MeshInstance3D.new()
		mi.name = "Rope%d" % i
		mi.mesh = ImmediateMesh.new()
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF




		mi.custom_aabb = AABB(Vector3(-400.0, -50.0, -400.0), Vector3(800.0, 200.0, 800.0))
		add_child(mi)
		_meshes.append(mi)


func count() -> int:
	return _pos.size()


func attached() -> bool:
	return state == RopeState.HANGING


func settled() -> bool:
	return state == RopeState.SETTLED




func release() -> void :
	if state == RopeState.HANGING:
		state = RopeState.RELEASED
		_still_t = 0.0






func retract() -> void :
	if state == RopeState.HANGING:
		state = RopeState.RETRACTING


func _pinned() -> bool:
	return state == RopeState.HANGING or state == RopeState.RETRACTING






func point_at(i: int, s: float) -> Vector3:
	if i < 0 or i >= _pos.size():
		return hull.global_position if hull != null else global_position
	var p: PackedVector3Array = _pos[i]
	var u: = clampf(s, 0.0, length) / _seg
	var k: = mini(int(floor(u)), SEGMENTS - 2)
	var f: = clampf(u - float(k), 0.0, 1.0)
	return p[k].lerp(p[k + 1], f)




func tangent_at(i: int, s: float) -> Vector3:
	if i < 0 or i >= _pos.size():
		return Vector3.DOWN
	var p: PackedVector3Array = _pos[i]
	var u: = clampf(s, 0.0, length) / _seg
	var k: = mini(int(floor(u)), SEGMENTS - 2)
	var d: = p[k + 1] - p[k]
	return d.normalized() if d.length_squared() > 0.0001 else Vector3.DOWN



func ground_under(i: int) -> float:
	if i < 0 or i >= _ground.size():
		return 0.0
	return _ground[i]


func _anchor_world(i: int) -> Vector3:
	if hull == null:
		return global_position + anchors[i]
	return hull.global_transform * anchors[i]






func tick(delta: float) -> void :
	if state == RopeState.SETTLED or _pos.is_empty():
		return
	var dt2: = delta * delta
	var moving: = 0.0
	if state == RopeState.RETRACTING:
		length = maxf(length - RETRACT_RATE * delta, 0.0)
		_seg = maxf(length / float(SEGMENTS - 1), 0.001)
		if length < 0.6:
			state = RopeState.SETTLED
			for m in _meshes:
				m.visible = false
			return
	var pinned: = _pinned()
	for i in _pos.size():
		var p: PackedVector3Array = _pos[i]
		var q: PackedVector3Array = _prev[i]
		var top: = _anchor_world(i)
		if ground_at.is_valid():
			_ground[i] = float(ground_at.call(p[SEGMENTS / 2] if not pinned else top))
		var deck: float = _ground[i] + GROUND_LIFT

		var start: = 1 if pinned else 0
		for k in range(start, SEGMENTS):
			var cur: = p[k]
			var vel: = (cur - q[k]) * (GROUND_DAMP if cur.y <= deck + 0.01 else DAMP)
			q[k] = cur
			var nxt: = cur + vel
			nxt.y -= G * dt2
			if nxt.y < deck:
				nxt.y = deck
			p[k] = nxt
			moving = maxf(moving, vel.length())
		if pinned:
			q[0] = p[0]
			p[0] = top

		for _r in RELAX:
			if pinned:
				p[0] = top
			for k in range(0, SEGMENTS - 1):
				var a: = p[k]
				var b: = p[k + 1]
				var d: = b - a
				var l: = d.length()
				if l < 0.0001:
					continue
				var corr: = d * ((l - _seg) / l) * 0.5
				if k == 0 and pinned:
					p[k + 1] = b - corr * 2.0
				else:
					p[k] = a + corr
					p[k + 1] = b - corr
			for k in range(start, SEGMENTS):
				if p[k].y < deck:
					var c: = p[k]
					c.y = deck
					p[k] = c
		_pos[i] = p
		_prev[i] = q
	if state == RopeState.RELEASED:


		if moving < STILL:
			_still_t += delta
		else:
			_still_t = 0.0
		if _still_t >= SETTLE_T:
			state = RopeState.SETTLED
	_draw()





func _draw() -> void :
	var cam_pos: = Vector3.INF
	var vp: = get_viewport()
	if vp != null and vp.get_camera_3d() != null:
		cam_pos = vp.get_camera_3d().global_position
	var inv: = global_transform.affine_inverse()
	for i in _pos.size():
		var im: = _meshes[i].mesh as ImmediateMesh
		if im == null:
			continue
		im.clear_surfaces()
		var p: PackedVector3Array = _pos[i]
		var quads: Array = []
		for k in range(0, SEGMENTS - 1):
			var a: Vector3 = p[k]
			var b: Vector3 = p[k + 1]
			var axis: = b - a
			if axis.length_squared() < 1e-06:
				continue
			axis = axis.normalized()
			var toward: = Vector3.RIGHT
			if cam_pos != Vector3.INF:
				toward = (cam_pos - (a + b) * 0.5)
			var side: = axis.cross(toward)
			if side.length_squared() < 1e-06:
				side = axis.cross(Vector3.FORWARD)
			side = side.normalized() * (WIDTH * 0.5)
			var n: = side.cross(axis).normalized()
			quads.append([inv * (a - side), inv * (a + side), inv * (b - side), 
				inv * (b + side), n])


		if quads.is_empty():
			continue
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for qd: Array in quads:
			im.surface_set_normal(qd[4])
			im.surface_add_vertex(qd[0])
			im.surface_add_vertex(qd[2])
			im.surface_add_vertex(qd[1])
			im.surface_add_vertex(qd[1])
			im.surface_add_vertex(qd[2])
			im.surface_add_vertex(qd[3])
		im.surface_end()
