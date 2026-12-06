class_name Barrow
extends Node3D



























enum Mode{HIDDEN, GROUND, PUSHED}

const MODEL: = "res://Assets/Tunnels/wheel_barrow.glb"



const SCAN_SCALE: = 0.01
const WHEEL_BOX_HALF_X: = 10.5
const WHEEL_BOX_MAX_Z: = 43.5
const WHEEL_BOX_MAX_Y: = -16.0


const AXLE: = Vector3(0.0, 0.216, -0.393)
const WHEEL_R: = 0.2145


const GRIP: = Vector3(0.245, 0.575, 0.55)
const TRAY_Y: = 0.3
const CRATE_Z: = [-0.34, -0.02]
const CRATE_SIZE: = Vector3(0.4, 0.22, 0.28)


const CAPACITY: = 2







const PUSH_AHEAD: = 0.74
const PUSH_TILT: = deg_to_rad(16.0)

const WRIST_ABOVE: = 0.06



const ROCK: = deg_to_rad(2.2)
const ROCK_UP: = 0.012
const ROCK_FULL_SPEED: = 1.6

var team: = 0
var mode: int = Mode.HIDDEN

var holder: Soldier = null

var crates: = 0: set = set_crates

var rest: = Transform3D.IDENTITY

var pushed_m: = 0.0
var _last_holder_pos: = Vector3.INF
var _speed: = 0.0

var _model: Node3D = null
var _wheel: MeshInstance3D = null
var _crate_nodes: Array[Node3D] = []

var _layer_now: = 1

static var _tray_mesh: ArrayMesh = null
static var _wheel_mesh: ArrayMesh = null
static var _crate_mat: StandardMaterial3D = null
static var _lid_mats: = {}


func _init() -> void :
	name = "Barrow"


func _ready() -> void :


	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_build()
	visible = mode != Mode.HIDDEN



static func _load_meshes() -> bool:
	if _tray_mesh != null:
		return true
	if not ResourceLoader.exists(MODEL):
		return false
	var packed: = load(MODEL) as PackedScene
	if packed == null:
		return false
	var scene: = packed.instantiate()
	var src: MeshInstance3D = null
	for mi in scene.find_children("*", "MeshInstance3D", true, false):
		src = mi
		break
	if src == null or src.mesh == null or src.mesh.get_surface_count() == 0:
		scene.free()
		return false
	var arrays: Array = MeshRead.arrays(src.mesh, 0)
	var mat: Material = src.mesh.surface_get_material(0)
	var parts: = _split(arrays)
	_tray_mesh = ArrayMesh.new()
	_tray_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts[0])
	_tray_mesh.surface_set_material(0, mat)
	_wheel_mesh = ArrayMesh.new()
	_wheel_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts[1])
	_wheel_mesh.surface_set_material(0, mat)
	scene.free()
	return true





static func _split(arrays: Array) -> Array:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var in_wheel: = PackedByteArray()
	in_wheel.resize(verts.size())
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	for i in verts.size():
		var p: = verts[i]
		var w: = absf(p.x) <= WHEEL_BOX_HALF_X and p.z <= WHEEL_BOX_MAX_Z and p.y <= WHEEL_BOX_MAX_Y
		in_wheel[i] = 1 if w else 0
		if w:
			lo = Vector3(minf(lo.x, p.x), minf(lo.y, p.y), minf(lo.z, p.z))
			hi = Vector3(maxf(hi.x, p.x), maxf(hi.y, p.y), maxf(hi.z, p.z))
	var centre: = (lo + hi) * 0.5
	centre.x = 0.0
	var out: Array = []
	for part in 2:
		var remap: = PackedInt32Array()
		remap.resize(verts.size())
		remap.fill(-1)
		var used: = PackedInt32Array()
		var keep: = PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var a: = idx[t]
			var b: = idx[t + 1]
			var c: = idx[t + 2]
			var wheel_tri: = in_wheel[a] == 1 and in_wheel[b] == 1 and in_wheel[c] == 1
			if wheel_tri != (part == 1):
				continue
			for v in [a, b, c]:
				if remap[v] < 0:
					remap[v] = used.size()
					used.append(v)
				keep.append(remap[v])
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		for k in Mesh.ARRAY_MAX:
			if k == Mesh.ARRAY_INDEX:
				arr[k] = keep
				continue
			var src = arrays[k]
			if src == null:
				continue



			var stride: = 1
			if k == Mesh.ARRAY_TANGENT and src is PackedFloat32Array:
				stride = 4
			elif k == Mesh.ARRAY_BONES or k == Mesh.ARRAY_WEIGHTS:
				stride = 4
			var dst = src.duplicate()
			dst.resize(used.size() * stride)
			for j in used.size():
				for e in stride:
					dst[j * stride + e] = src[used[j] * stride + e]
			if k == Mesh.ARRAY_VERTEX and part == 1:
				for j in used.size():
					dst[j] = (dst[j] as Vector3) - centre
			arr[k] = dst
		out.append(arr)
	return out





static func scan_basis() -> Basis:
	return Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)).scaled(
		Vector3.ONE * SCAN_SCALE)


func _build() -> void :
	if not _load_meshes():
		return
	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)
	var tray: = MeshInstance3D.new()
	tray.name = "Tray"
	tray.mesh = _tray_mesh
	tray.transform = Transform3D(scan_basis(), Vector3.ZERO)
	tray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_model.add_child(tray)
	_wheel = MeshInstance3D.new()
	_wheel.name = "Wheel"
	_wheel.mesh = _wheel_mesh
	_wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


	var hub: = Node3D.new()
	hub.name = "Hub"
	hub.position = AXLE
	_model.add_child(hub)
	_wheel.transform = Transform3D(scan_basis(), Vector3.ZERO)
	hub.add_child(_wheel)
	for k in CAPACITY:


		var real: = AmmoCrate.dress(team, CRATE_SIZE)
		if real != null:
			real.name = "Crate%d" % k
			real.position = Vector3(0.0, TRAY_Y, float(CRATE_Z[k]))
			real.visible = false
			_model.add_child(real)
			_crate_nodes.append(real)
			continue
		var c: = MeshInstance3D.new()
		c.name = "Crate%d" % k
		var bm: = BoxMesh.new()
		bm.size = CRATE_SIZE
		c.mesh = bm
		c.material_override = _crate_material()
		c.position = Vector3(0.0, TRAY_Y + CRATE_SIZE.y * 0.5, float(CRATE_Z[k]))
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		c.visible = false
		_model.add_child(c)
		var lid: = MeshInstance3D.new()
		var lm: = BoxMesh.new()
		lm.size = Vector3(CRATE_SIZE.x + 0.02, 0.04, CRATE_SIZE.z + 0.02)
		lid.mesh = lm
		lid.material_override = _lid_material(team)
		lid.position = Vector3(0.0, CRATE_SIZE.y * 0.5 + 0.01, 0.0)
		c.add_child(lid)
		_crate_nodes.append(c)
	set_crates(crates)
	apply_layer()






static func _crate_material() -> StandardMaterial3D:
	if _crate_mat == null:
		_crate_mat = StandardMaterial3D.new()
		_crate_mat.albedo_color = Color(0.2, 0.21, 0.155)
		_crate_mat.roughness = 0.96
	return _crate_mat


static func _lid_material(t: int) -> StandardMaterial3D:
	if not _lid_mats.has(t):
		var m: = StandardMaterial3D.new()
		m.albedo_color = (AmmoCrate.LID_BASE * 0.7).lerp(
			Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()], AmmoCrate.LID_TINT * 0.6)
		m.roughness = 0.92
		_lid_mats[t] = m
	return _lid_mats[t]


func set_crates(n: int) -> void :
	crates = clampi(n, 0, CAPACITY)
	for k in _crate_nodes.size():
		_crate_nodes[k].visible = k < crates





func apply_layer() -> void :
	var layer: int = TunnelNet.LAYER if global_position.y < TunnelNet.BELOW_Y else 1
	if layer != _layer_now:
		_layer_now = layer
		Soldier._apply_layer(self, layer)



func lay(at: Transform3D) -> void :
	mode = Mode.GROUND
	holder = null
	rest = at
	global_transform = at
	_last_holder_pos = Vector3.INF
	visible = true
	apply_layer()



func take(man: Soldier) -> void :
	mode = Mode.PUSHED
	holder = man
	_last_holder_pos = Vector3.INF
	visible = true


func hide_away() -> void :
	mode = Mode.HIDDEN
	holder = null
	visible = false



func world_xf() -> Transform3D:
	if mode == Mode.PUSHED and _ok(holder):
		return push_xf(holder.get_global_transform_interpolated(), pushed_m, _speed)
	return rest



func tick_xf() -> Transform3D:
	if mode == Mode.PUSHED and _ok(holder):
		return push_xf(holder.global_transform, pushed_m, _speed)
	return rest





static func push_xf(man: Transform3D, metres: = 0.0, speed: = 0.0) -> Transform3D:
	var fwd: = - man.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 1e-06 else Vector3.FORWARD
	var right: = Vector3( - fwd.z, 0.0, fwd.x)
	var b: = Basis(right, Vector3.UP, - fwd)
	var origin: = man.origin + fwd * PUSH_AHEAD
	origin.y = man.origin.y


	var w: = clampf(speed / ROCK_FULL_SPEED, 0.0, 1.0)
	var phase: = metres * 2.6
	var roll: = sin(phase) * ROCK * w
	var pitch: = Basis(right, - PUSH_TILT) * Basis(fwd, roll)
	var axle_world: = origin + b * AXLE
	var nb: = (pitch * b).orthonormalized()
	var new_origin: = axle_world - nb * AXLE
	new_origin.y += ROCK_UP * w * (0.5 - 0.5 * cos(2.0 * phase))
	return Transform3D(nb, new_origin)



func grip_world(xf: Transform3D, side: int) -> Vector3:
	return xf * Vector3(GRIP.x * float(side), GRIP.y, GRIP.z)


func _process(delta: float) -> void :
	if mode == Mode.HIDDEN:
		visible = false
		return
	visible = true
	if mode == Mode.GROUND:
		global_transform = rest
		return
	if not _ok(holder):
		return

	var p: Vector3 = holder.get_global_transform_interpolated().origin
	if _last_holder_pos != Vector3.INF:
		var d: = p - _last_holder_pos
		d.y = 0.0
		var dist: = d.length()
		if dist > 3.0:
			dist = 0.0
		pushed_m += dist
		var v: = dist / maxf(delta, 0.0001)
		_speed = lerpf(_speed, v, minf(1.0, delta / 0.12))
	_last_holder_pos = p
	global_transform = world_xf()
	if _wheel != null:
		_wheel.get_parent().rotation = Vector3( - pushed_m / WHEEL_R, 0.0, 0.0)
	visible = holder.visible and not holder.stowed()
	var want_layer: int = TunnelNet.LAYER if holder.below else 1
	if _layer_now != want_layer:
		_layer_now = want_layer
		Soldier._apply_layer(self, want_layer)




static func _ok(s) -> bool:
	return s != null and is_instance_valid(s) and not s.retired
