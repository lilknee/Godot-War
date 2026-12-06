class_name CliffKit
extends RefCounted




















static var off: = UserArgs.args.has("--nocliffkit")
const DIR: = "res://Assets/Terrain/Desert/cliffs_kit/"
const CHUNK: = 96.0



const WALLS: = [
	["namaqualand_cliff_02", Vector3(19.992, 7.196, 7.241), 0.34], 
	["namaqualand_cliff_01", Vector3(8.201, 4.95, 4.591), 0.26], 
	["mountainside", Vector3(9.632, 10.517, 6.859), 0.18], 
	["rock_face_01", Vector3(5.084, 3.564, 4.04), 0.16], 
	["rock_face_02", Vector3(2.917, 2.483, 1.948), 0.06], 
]
const BOULDERS: = [
	["namaqualand_boulder_02", Vector3(2.518, 0.883, 1.24)], 
	["namaqualand_boulder_03", Vector3(2.406, 1.467, 3.095)], 
	["namaqualand_boulder_04", Vector3(2.521, 1.879, 2.481)], 
	["namaqualand_boulder_05", Vector3(1.365, 0.527, 0.737)], 
	["namaqualand_boulders_01", Vector3(1.057, 0.257, 0.58)], 
]

const CROWN: = Vector2(1.06, 1.2)

static var _wall_mesh: Array = []
static var _wall_mat: Array = []
static var _boulder_mesh: Array = []
static var _boulder_mat: Array = []
static var _loaded: = false
static var _mats_for: = -1



static func loaded() -> bool:
	return _loaded




static func release() -> void :
	_wall_mesh.clear()
	_wall_mat.clear()
	_boulder_mesh.clear()
	_boulder_mat.clear()
	_loaded = false
	_mats_for = -1



static func available() -> bool:
	if off:
		return false
	_load()
	return _wall_mesh.size() == WALLS.size() and _boulder_mesh.size() == BOULDERS.size()


static func _load() -> void :
	if _loaded:
		return
	_loaded = true
	for w: Array in WALLS:
		var m: = _mesh_of(String(w[0]))
		if m == null:
			return
		_wall_mesh.append(m)
	for b: Array in BOULDERS:
		var m2: = _mesh_of(String(b[0]))
		if m2 == null:
			return
		_boulder_mesh.append(_unit(m2, b[1]))


static func _mesh_of(name: String) -> Mesh:
	var path: = DIR + name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var scn: = load(path) as PackedScene
	if scn == null:
		return null
	var root: = scn.instantiate()
	var found: Mesh = null
	var stack: Array[Node] = [root]
	while not stack.is_empty() and found == null:
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			found = (n as MeshInstance3D).mesh
		for c in n.get_children():
			stack.append(c)
	root.free()
	return found



static func _unit(m: Mesh, size: Vector3) -> Mesh:
	var out: = ArrayMesh.new()
	var s: = Vector3(1.0 / maxf(size.x, 0.01), 1.0 / maxf(size.y, 0.01), 1.0 / maxf(size.z, 0.01))
	for si in m.get_surface_count():
		var arr: = MeshRead.arrays(m, si)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for i in v.size():
			v[i] = v[i] * s
		arr[Mesh.ARRAY_VERTEX] = v

		if arr[Mesh.ARRAY_NORMAL] != null:
			var nm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			for i in nm.size():
				nm[i] = (nm[i] / s).normalized()
			arr[Mesh.ARRAY_NORMAL] = nm
		if arr[Mesh.ARRAY_TANGENT] != null:
			var tg: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
			for i in range(0, tg.size(), 4):
				var tv: = (Vector3(tg[i], tg[i + 1], tg[i + 2]) * s).normalized()
				tg[i] = tv.x
				tg[i + 1] = tv.y
				tg[i + 2] = tv.z
			arr[Mesh.ARRAY_TANGENT] = tg
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out



static func _materials(style: int) -> void :
	if _mats_for == style and not _wall_mat.is_empty():
		return
	_mats_for = style
	_wall_mat.clear()
	_boulder_mat.clear()
	for w: Array in WALLS:
		_wall_mat.append(_mat(String(w[0]), style))
	for b: Array in BOULDERS:
		_boulder_mat.append(_mat(String(b[0]), style))


static func _mat(name: String, style: int) -> ShaderMaterial:
	var sm: = ShaderMaterial.new()
	sm.shader = load("res://shaders/cliff_kit.gdshader")
	sm.set_shader_parameter("rock_albedo", load(DIR + name + "_diff.jpg"))
	sm.set_shader_parameter("rock_normal", load(DIR + name + "_nor.jpg"))
	sm.set_shader_parameter("rock_arm", load(DIR + name + "_arm.jpg"))
	if style == MatchConfig.Style.SNOW:
		sm.set_shader_parameter("grade_mul", Color(0.66, 0.64, 0.62))
		sm.set_shader_parameter("grade_sat", 0.3)
		sm.set_shader_parameter("sand_colour", Color(0.92, 0.94, 0.97))
		sm.set_shader_parameter("dust_up", 0.85)
	elif style == MatchConfig.Style.GRASS:
		sm.set_shader_parameter("grade_mul", Color(0.74, 0.68, 0.6))
		sm.set_shader_parameter("grade_sat", 0.45)
		sm.set_shader_parameter("sand_colour", Color(0.4, 0.38, 0.25))
	return sm


static func boulder_meshes() -> Array:
	return _boulder_mesh


static func boulder_materials(style: int) -> Array:
	_materials(style)
	return _boulder_mat



static func lay_walls(node, style: int) -> int:
	_materials(style)
	var rock: TerraceSet = node.rock
	var per: = {}
	var laid: = 0
	for fr: Array in rock.face_runs():
		var run: PackedVector2Array = Terraces._resample(fr[0])
		var t: TerraceSet.Terrace = rock.terraces[int(fr[1])]
		if run.size() < 2:
			continue
		var acc: = PackedFloat32Array([0.0])
		for k in range(1, run.size()):
			acc.append(acc[k - 1] + run[k].distance_to(run[k - 1]))
		var total: = acc[acc.size() - 1]
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(Vector3i(t.id, run.size(), int(run[0].x * 13.0))) ^ 23721
		var rise: = t.top_y() - t.base_y()
		var s: = rng.randf_range(0.0, 1.5)
		while s < total - 0.5:
			var pi: = _pick(rng, total - s)
			var size: Vector3 = WALLS[pi][1]
			var sc: = rise * rng.randf_range(CROWN.x, CROWN.y) / size.y
			var w: = size.x * sc
			var mid_s: = minf(s + w * 0.5, total)
			var at: = _point_at(run, acc, mid_s)
			var out: = _out_over(run, acc, s, minf(s + w, total))
			var b: float = node._batter_at(t, at)

			if b <= 0.01 and _in_slot(rock, t, at):
				s += 2.0
				continue
			var d: = size.z * sc

			var p: = at + out * (b * 0.35) - out * (d * 0.46)
			var yaw: = atan2(out.x, out.y) + rng.randf_range(-0.2, 0.2)
			var xf: = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(sc * rng.randf_range(0.92, 1.08), sc, sc)), 
				Vector3(p.x, t.base_y() - rng.randf_range(0.15, 0.45), p.y))
			var key: = Vector3i(pi, int(floor(p.x / CHUNK)), int(floor(p.y / CHUNK)))
			var list: Array = per.get(key, [])
			list.append([xf, t.base_y()])
			per[key] = list
			laid += 1
			s += w * rng.randf_range(0.6, 0.76)
	for key: Vector3i in per:
		var list2: Array = per[key]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _wall_mesh[key.x]
		mm.instance_count = list2.size()
		for k in list2.size():
			mm.set_instance_transform(k, list2[k][0])
			mm.set_instance_custom_data(k, Color(float(list2[k][1]), 0, 0, 0))
		var box: = AABB(Vector3(float(key.y) * CHUNK - 14.0, -2.0, float(key.z) * CHUNK - 14.0), 
			Vector3(CHUNK + 28.0, TerraceSet.STEP * 2.0 + 10.0, CHUNK + 28.0))
		mm.custom_aabb = box
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Cliff%d_%d_%d" % [key.x, key.y, key.z]
		mi.multimesh = mm
		mi.custom_aabb = box
		mi.material_override = _wall_mat[key.x]
		node.add_child(mi)
	return laid



static func _pick(rng: RandomNumberGenerator, left: float) -> int:
	var total: = 0.0
	for k in WALLS.size():
		if k == 0 and left < 12.0:
			continue
		total += float(WALLS[k][2])
	var r: = rng.randf() * total
	for k in WALLS.size():
		if k == 0 and left < 12.0:
			continue
		r -= float(WALLS[k][2])
		if r <= 0.0:
			return k
	return WALLS.size() - 1


static func _point_at(run: PackedVector2Array, acc: PackedFloat32Array, s: float) -> Vector2:
	for k in range(1, run.size()):
		if acc[k] >= s:
			var f: = (s - acc[k - 1]) / maxf(acc[k] - acc[k - 1], 0.0001)
			return run[k - 1].lerp(run[k], f)
	return run[run.size() - 1]



static func _out_over(run: PackedVector2Array, acc: PackedFloat32Array, s0: float, s1: float) -> Vector2:
	var a: = _point_at(run, acc, s0)
	var b: = _point_at(run, acc, s1)
	var e: = b - a
	if e.length_squared() < 0.0001:
		var k: = 1
		while k < run.size() - 1 and acc[k] < s0:
			k += 1
		e = run[k] - run[k - 1]
	return Vector2(e.y, - e.x).normalized()


static func _in_slot(rock: TerraceSet, t: TerraceSet.Terrace, p: Vector2) -> bool:
	for ri in t.ramps:
		var r: TerraceSet.Ramp = rock.ramps[ri]
		if r.contains(p, 0.5) or p.distance_to(r.head) < r.hw + 2.0:
			return true
	return false
