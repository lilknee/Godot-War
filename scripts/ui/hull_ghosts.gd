class_name HullGhosts
extends Node3D






















const GLIDE: = 0.06


const SNAP: = 12.0


const APPEAR_S: = 0.3
const FADE_S: = 0.14






const FILL: = 0.24
const RIM: = 0.6
const INK: = 0.7
const XRAY: = 0.14



static var _meshes: = {}


var _draw: = {}

var _want: Array = []

var _have: = {}
var _appear: = 0.0
var _live: = false

var shown: = 0


func _ready() -> void :
	name = "HullGhosts"
	set_process(false)





func show_spots(spots: Array) -> void :
	if spots.is_empty():
		hide_spots()
		return
	_want = spots
	if not _live:
		_live = true
		_appear = 0.0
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
	var wanted: = {}
	for w in _want:
		var v = w[0]
		if not is_instance_valid(v):
			continue
		var model: Array = v.model_rest()
		if model.is_empty() or _mesh_for(model[0], model[1]).is_empty():
			continue
		var id: int = v.get_instance_id()
		wanted[id] = true
		var want_p: Vector3 = w[1]
		var face: Vector3 = w[2]
		var yaw: = atan2( - face.x, - face.z)
		var h: Dictionary = _have.get(id, {})
		if h.is_empty() or (h.pos as Vector3).distance_to(want_p) > SNAP:
			_have[id] = {"path": model[0], "pos": want_p, "yaw": yaw, 
				"fade": float(h.get("fade", 0.0))}
			h = _have[id]
		else:
			h.pos = (h.pos as Vector3).lerp(want_p, k)
			h.yaw = lerp_angle(float(h.yaw), yaw, k)
		h.fade = minf(float(h.fade) + delta / FADE_S, 1.0)

	for id in _have.keys():
		if not wanted.has(id):
			var h: Dictionary = _have[id]
			h.fade = maxf(float(h.fade) - delta / FADE_S, 0.0)
			if float(h.fade) <= 0.0:
				_have.erase(id)

	var per: = {}
	for h: Dictionary in _have.values():
		if not per.has(h.path):
			per[h.path] = []
		(per[h.path] as Array).append(h)
	shown = 0
	for path in _draw.keys():
		if not per.has(path):
			var idle: MultiMeshInstance3D = _draw[path][0]
			idle.multimesh.visible_instance_count = 0
			idle.visible = false
	for path in per.keys():
		var list: Array = per[path]
		var mmi: = _node_for(path, list.size())
		var mm: = mmi.multimesh
		for i in list.size():
			var h: Dictionary = list[i]
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(h.yaw)), h.pos))
			mm.set_instance_custom_data(i, Color(float(h.fade), 0.0, 0.0, 0.0))
		mm.visible_instance_count = list.size()
		mmi.visible = true
		var mat: ShaderMaterial = _draw[path][1]
		mat.set_shader_parameter("appear", _appear)
		(mat.next_pass as ShaderMaterial).set_shader_parameter("appear", _appear)
		shown += list.size()
	if not _live and _have.is_empty():
		set_process(false)




func _node_for(path: String, n: int) -> MultiMeshInstance3D:
	var d: Array = _draw.get(path, [])
	if d.is_empty():
		var built: Array = _meshes[path]
		var mat: = ShaderMaterial.new()
		mat.shader = load("res://shaders/stance_ghost.gdshader")
		var xray: = ShaderMaterial.new()
		xray.shader = load("res://shaders/stance_ghost_xray.gdshader")
		mat.next_pass = xray
		for m: ShaderMaterial in [mat, xray]:
			m.set_shader_parameter("height", float(built[1]))
			m.set_shader_parameter("fill_alpha", FILL)
			m.set_shader_parameter("rim_alpha", RIM)
			m.set_shader_parameter("ink", INK)
		xray.set_shader_parameter("xray", XRAY)
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = built[0]
		var mmi: = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = mat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


		mmi.custom_aabb = AABB(Vector3(-4000.0, -60.0, -4000.0), Vector3(8000.0, 200.0, 8000.0))
		add_child(mmi)
		d = [mmi, mat]
		_draw[path] = d
	var mmi: MultiMeshInstance3D = d[0]
	if mmi.multimesh.instance_count < n:
		mmi.multimesh.instance_count = maxi(n, 4)
	return mmi










static func _mesh_for(path: String, rest: Transform3D) -> Array:
	if _meshes.has(path):
		return _meshes[path]
	var ps: PackedScene = null
	if ResourceLoader.exists(path):
		ps = load(path) as PackedScene
	if ps == null:
		_meshes[path] = []
		return []
	var root: = ps.instantiate() as Node3D
	var am: = ArrayMesh.new()
	var stack: Array = [[root, rest]]
	while not stack.is_empty():
		var top: Array = stack.pop_back()
		var n: Node = top[0]
		var xf: Transform3D = top[1]
		if n is Skeleton3D or (n is Node3D and not (n as Node3D).visible):
			continue
		var mi: = n as MeshInstance3D
		if mi != null and mi.mesh != null and mi.skin == null:
			var nx: = Transform3D(xf.basis.inverse().transposed(), Vector3.ZERO)
			for k in mi.mesh.get_surface_count():
				if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).surface_get_primitive_type(k)\
				!= Mesh.PRIMITIVE_TRIANGLES:
					continue
				var a: = MeshRead.arrays(mi.mesh, k)
				var arr: = []
				arr.resize(Mesh.ARRAY_MAX)
				arr[Mesh.ARRAY_VERTEX] = xf * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
				if a[Mesh.ARRAY_NORMAL] is PackedVector3Array\
				and not (a[Mesh.ARRAY_NORMAL] as PackedVector3Array).is_empty():
					arr[Mesh.ARRAY_NORMAL] = nx * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array)
				if a[Mesh.ARRAY_INDEX] is PackedInt32Array\
				and not (a[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
					arr[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		for ch in n.get_children():
			stack.append([ch, xf * (ch as Node3D).transform if ch is Node3D else xf])
	root.free()
	if am.get_surface_count() == 0:
		_meshes[path] = []
		return []
	_meshes[path] = [am, am.get_aabb().end.y + 0.15]
	return _meshes[path]
