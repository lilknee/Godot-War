class_name StanceGhosts
extends Node3D






















const PATH: = "res://Assets/UI/ghost/ghost_%s.res"


const POSE_SUFFIX: = ["", "_crouch", "_prone"]
const FACTION_KEY: = ["blue", "red", "rebels"]

const MAX: = 48

const GLIDE: = 0.055


const SNAP: = 7.0

const APPEAR_S: = 0.24
const FADE_S: = 0.12

var _mmi: MultiMeshInstance3D = null
var _mm: MultiMesh = null

var _pose_mmi: Array = [null, null]
var _pose_mesh: Array = [null, null]
var _mat: ShaderMaterial = null
var _faction: = -1

var _want: Array = []

var _have: Array = []
var _appear: = 0.0
var _live: = false

var shown: = 0


func _ready() -> void :
	name = "StanceGhosts"
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/stance_ghost.gdshader")
	var xray: = ShaderMaterial.new()
	xray.shader = load("res://shaders/stance_ghost_xray.gdshader")
	_mat.next_pass = xray
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.instance_count = MAX
	_mm.visible_instance_count = 0
	_mmi = MultiMeshInstance3D.new()
	_mmi.multimesh = _mm
	_mmi.material_override = _mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_mmi.layers = 1 | TunnelNet.LAYER


	_mmi.custom_aabb = AABB(Vector3(-4000.0, -60.0, -4000.0), Vector3(8000.0, 200.0, 8000.0))
	_mmi.visible = false
	add_child(_mmi)
	set_process(false)



func use_faction(f: int) -> void :
	if f == _faction:
		return
	_faction = f
	var key: String = FACTION_KEY[clampi(f, 0, FACTION_KEY.size() - 1)]
	var mesh: Mesh = null
	var p: = PATH % key
	if ResourceLoader.exists(p):
		mesh = load(p) as Mesh
	if mesh == null:


		var c: = CapsuleMesh.new()
		c.radius = 0.26
		c.height = 1.15
		var am: = ArrayMesh.new()
		var arr: = c.get_mesh_arrays()
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for i in v.size():
			v[i].y += 0.575
		arr[Mesh.ARRAY_VERTEX] = v
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh = am
	_mm.mesh = mesh
	for i in 2:
		var pp: = PATH % (key + POSE_SUFFIX[i + 1])
		_pose_mesh[i] = load(pp) as Mesh if ResourceLoader.exists(pp) else mesh
		if _pose_mmi[i] != null:
			_pose_mmi[i].multimesh.mesh = _pose_mesh[i]


func _pose_mm(i: int) -> MultiMesh:
	if _pose_mmi[i] == null:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _pose_mesh[i] if _pose_mesh[i] != null else _mm.mesh
		mm.instance_count = MAX
		mm.visible_instance_count = 0
		var mi: = MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = _mmi.layers
		mi.custom_aabb = _mmi.custom_aabb
		add_child(mi)
		_pose_mmi[i] = mi
	return _pose_mmi[i].multimesh




func show_spots(spots: Array) -> void :
	if spots.is_empty():
		hide_spots()
		return
	if _mm.mesh == null:
		use_faction(0)
	_want = spots.slice(0, MAX)
	if not _live:
		_live = true
		_appear = 0.0
		_have.clear()
	_mmi.visible = true
	set_process(true)


func hide_spots() -> void :
	if not _live:
		return
	_live = false
	_want = []


func is_up() -> bool:
	return _live


func _process(delta: float) -> void :
	if _live:
		_appear = minf(_appear + delta / APPEAR_S, 1.0)
	var k: = 1.0 - exp( - delta / GLIDE)


	for i in _want.size():
		var want_p: Vector3 = _want[i][0]
		var face: Vector3 = _want[i][1]
		var yaw: = atan2( - face.x, - face.z) if face.length_squared() > 0.001 else 0.0
		var pose: int = int(_want[i][2]) if (_want[i] as Array).size() > 2 else 0
		if i >= _have.size():
			_have.append([want_p, yaw, 0.0, pose])
			continue
		var h: Array = _have[i]
		h[3] = pose
		var p: Vector3 = h[0]
		if p.distance_to(want_p) > SNAP:
			h[0] = want_p
			h[1] = yaw
		else:
			h[0] = p.lerp(want_p, k)
			h[1] = lerp_angle(float(h[1]), yaw, k)
		h[2] = minf(float(h[2]) + delta / FADE_S, 1.0)
	var alive: = 0
	for i in _have.size():
		var h: Array = _have[i]
		if i >= _want.size():
			h[2] = maxf(float(h[2]) - delta / FADE_S, 0.0)
		if float(h[2]) > 0.0:
			alive += 1
	if not _live and alive == 0:
		_have.clear()
		_mm.visible_instance_count = 0
		_mmi.visible = false
		for pm in _pose_mmi:
			if pm != null:
				pm.multimesh.visible_instance_count = 0
				pm.visible = false
		shown = 0
		set_process(false)
		return
	var n: = mini(_have.size(), MAX)
	var counts: = [0, 0, 0]
	for i in n:
		var h: Array = _have[i]
		var xf: = Transform3D(Basis(Vector3.UP, float(h[1])), h[0])
		var pose: int = h[3]
		var mm: MultiMesh = _mm if pose == 0 else _pose_mm(pose - 1)
		var slot: int = counts[pose]
		mm.set_instance_transform(slot, xf)
		mm.set_instance_custom_data(slot, Color(float(h[2]), 0.0, 0.0, 0.0))
		counts[pose] = slot + 1
	_mm.visible_instance_count = counts[0]
	for i in 2:
		if _pose_mmi[i] != null:
			_pose_mmi[i].multimesh.visible_instance_count = counts[i + 1]
			_pose_mmi[i].visible = counts[i + 1] > 0
	_mat.set_shader_parameter("appear", _appear)
	(_mat.next_pass as ShaderMaterial).set_shader_parameter("appear", _appear)
	shown = n
