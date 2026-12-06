class_name TrenchBags
extends RefCounted




























static var on: bool = not UserArgs.args.has("--oldtrenchbags")

const SCENE: = "res://Assets/defences/TrenchBags/trench_bags.glb"

const SHAPES: = 4

const LEN: = 0.56
const WIDTH: = 0.35
const HEIGHT: = 0.21

const NEST: = 0.15

static var _meshes: Array[Mesh] = []
static var _tried: = false
static var _mat: ShaderMaterial = null
static var _mat_winter: = false

static var laid: = 0



static func meshes() -> Array[Mesh]:
	if _tried:
		return _meshes
	_tried = true
	var ps: = load(SCENE) as PackedScene
	if ps == null:
		push_warning("TrenchBags: %s did not load" % SCENE)
		return _meshes
	var root: = ps.instantiate()
	for i in SHAPES:
		var mi: = root.find_child("bag_%d" % i, true, false) as MeshInstance3D
		if mi != null and mi.mesh != null:
			_meshes.append(mi.mesh)
	root.free()
	return _meshes





const SCENE_LITE: = "res://Assets/defences/TrenchBags/trench_bags_lite.glb"
static var _lite: Array[Mesh] = []
static var _lite_tried: = false


static func meshes_lite() -> Array[Mesh]:
	if _lite_tried:
		return _lite if not _lite.is_empty() else meshes()
	_lite_tried = true
	if ResourceLoader.exists(SCENE_LITE):
		var ps: = load(SCENE_LITE) as PackedScene
		if ps != null:
			var root: = ps.instantiate()
			for i in SHAPES:
				var mi: = root.find_child("bag_%d" % i, true, false) as MeshInstance3D
				if mi != null and mi.mesh != null:
					_lite.append(mi.mesh)
			root.free()
	if _lite.size() != SHAPES:
		_lite.clear()
	return _lite if not _lite.is_empty() else meshes()





const SCENE_WALL: = "res://Assets/defences/TrenchBags/trench_bags_wall.glb"
static var _wall: Array[Mesh] = []
static var _wall_tried: = false


static func meshes_wall() -> Array[Mesh]:
	if _wall_tried:
		return _wall if not _wall.is_empty() else meshes_lite()
	_wall_tried = true
	if ResourceLoader.exists(SCENE_WALL):
		var ps: = load(SCENE_WALL) as PackedScene
		if ps != null:
			var root: = ps.instantiate()
			for i in SHAPES:
				var mi: = root.find_child("bag_%d" % i, true, false) as MeshInstance3D
				if mi != null and mi.mesh != null:
					_wall.append(mi.mesh)
			root.free()
	if _wall.size() != SHAPES:
		_wall.clear()
	return _wall if not _wall.is_empty() else meshes_lite()







static func material() -> ShaderMaterial:
	var winter: bool = StructureMat.winter
	if _mat != null and _mat_winter == winter:
		return _mat
	var m: = FobBunker.bag_material().duplicate() as ShaderMaterial
	m.set_shader_parameter("tone", 1.0)
	m.set_shader_parameter("dust", StructureMat.SANDBAG)
	m.set_shader_parameter("dust_amt", 0.38)
	m.set_shader_parameter("snow_lie", 0.55)
	m.set_shader_parameter("snow_cling", 0.62)
	m.set_shader_parameter("snow_shade", Color(0.8, 0.8, 0.8))
	m.set_shader_parameter("snow_rough", 0.92)
	_mat = m
	_mat_winter = winter
	return m




static var _own: ShaderMaterial = null
static var _own_winter: = false


static func material_own() -> ShaderMaterial:
	var winter: bool = StructureMat.winter
	if _own != null and _own_winter == winter:
		return _own
	var m: = material().duplicate() as ShaderMaterial
	m.set_shader_parameter("bag_own_on", 1.0)


	if winter:
		m.set_shader_parameter("snow_lie", 0.72)
		m.set_shader_parameter("snow_cling", 0.5)
	_own = m
	_own_winter = winter
	return m





static func at(bottom: Vector3, along: Vector3, size: = 1.0, roll: = 0.0) -> Transform3D:
	var x: = Vector3(along.x, 0.0, along.z)
	if x.length_squared() < 1e-08:
		x = Vector3.RIGHT
	x = x.normalized()
	var b: = Basis(x, Vector3.UP, x.cross(Vector3.UP))
	if absf(roll) > 0.0001:
		b = Basis(x, roll) * b
	return Transform3D(b.scaled(Vector3.ONE * size), bottom)




static func lay(parent: Node3D, bags: Array, prefix: String) -> Array[GeometryInstance3D]:
	var out: Array[GeometryInstance3D] = []
	var ms: = meshes()
	if ms.is_empty() or bags.is_empty():
		return out
	var by: Array = []
	by.resize(ms.size())
	for i in ms.size():
		by[i] = []
	for b: Array in bags:
		(by[int(b[0]) % ms.size()] as Array).append(b[1])
	var mat: = material()
	for i in ms.size():
		var xs: Array = by[i]
		if xs.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ms[i]
		mm.instance_count = xs.size()
		for k in xs.size():
			mm.set_instance_transform(k, xs[k])
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "%s_%d" % [prefix, i]
		mmi.multimesh = mm
		mmi.material_override = mat


		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		parent.add_child(mmi)
		out.append(mmi)
	laid += bags.size()
	return out
