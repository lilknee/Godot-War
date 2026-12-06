class_name BuildingProps
extends RefCounted

























































const DIR: = "res://Assets/Building props/"



const LOW_DIR: = "res://Assets/Building props/lowpoly/"



















const CATALOG: = {

	&"ac_big": {
		"file": "free_ac_unit.glb", 
		"src_min": Vector3(-2.1342, -1.3276, -1.1849), 



		"src_size": Vector3(3.8294, 3.6967, 2.2789), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 1.75, 
	}, 
	&"ac_split": {
		"file": "air_conditioner_11.glb", 
		"src_min": Vector3(-0.3927, -0.3201, -0.216), 
		"src_size": Vector3(0.8, 0.9279, 0.3742), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.72, 
		"face": Vector3(0, 0, 1), 
	}, 
	&"ac_split_b": {
		"file": "air_conditioner_12.glb", 
		"src_min": Vector3(-0.3927, -0.3201, -0.216), 
		"src_size": Vector3(0.8, 0.9279, 0.3742), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.68, 
		"face": Vector3(0, 0, 1), 
	}, 
	&"dish": {



		"file": "dstv_dish.glb", 
		"src_min": Vector3(-0.9636, -1.1971, -1.0614), 
		"src_size": Vector3(2.2828, 2.2585, 2.1227), 
		"fit_axis": Vector3.AXIS_Z, "fit_m": 1.25, 
		"face": Vector3(1, 0, 0), 
	}, 
	&"vent": {
		"file": "vents.glb", 
		"src_min": Vector3(-0.3899, -0.3141, -1.4564), 
		"src_size": Vector3(0.1246, 0.6281, 1.7705), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.62, 
		"face": Vector3(-1, 0, 0), 
	}, 


	&"cabinet_tall": {
		"file": "electric_box_31.glb", 
		"src_min": Vector3(-0.645, -0.0044, -0.0453), 
		"src_size": Vector3(1.29, 1.6305, 0.3252), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 1.35, 
		"face": Vector3(0, 0, 1), 
		"cover": Vector3(1.1, 1.35, 0.34), 
	}, 
	&"cabinet_mid": {
		"file": "electric_box_34.glb", 
		"src_min": Vector3(-0.5417, -0.0024, -0.1274), 
		"src_size": Vector3(1.084, 1.0413, 0.2551), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.8, 
		"face": Vector3(0, 0, 1), 
	}, 
	&"cabinet_small": {
		"file": "electric_box_44.glb", 
		"src_min": Vector3(-0.46, 0.0, -0.21), 
		"src_size": Vector3(0.92, 1.1203, 0.432), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.66, 
		"face": Vector3(0, 0, 1), 
	}, 


	&"barrel": {
		"file": "free_metal_barrels_-_ps2_low_poly_assets.glb", 
		"piece": "Cylinder_Material_001_0", 
		"src_min": Vector3(-0.305, -0.44, -0.305), 
		"src_size": Vector3(0.61, 0.88, 0.61), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.88, 
		"cover": Vector3(0.62, 0.88, 0.62), 
	}, 
	&"barrel_fallen": {
		"file": "free_metal_barrels_-_ps2_low_poly_assets.glb", 
		"piece": "Cylinder_001_Material_002_0", 
		"src_min": Vector3(0.138, -0.564, -0.698), 
		"src_size": Vector3(1.098, 0.848, 1.117), 
		"fit_axis": Vector3.AXIS_X, "fit_m": 1.1, 
	}, 
	&"gas_bottle": {
		"file": "gas_bottle.glb", 
		"src_min": Vector3(0.0971, -0.004, -0.0353), 
		"src_size": Vector3(0.4984, 0.8353, 0.508), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.84, 
	}, 
	&"bucket": {


		"file": "metal_bucket.glb", 
		"src_min": Vector3(-97.536, 0.0, -311.444), 
		"src_size": Vector3(32.9667, 31.9895, 33.455), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.3, 
	}, 
	&"crate": {
		"file": "metal_crate.glb", 
		"src_min": Vector3(-0.5558, 0.0151, -0.5558), 
		"src_size": Vector3(1.1117, 1.1117, 1.1117), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.82, 
		"cover": Vector3(0.82, 0.82, 0.82), 
	}, 
	&"jerrycan": {
		"file": "metal_jerrycan_green.glb", 
		"src_min": Vector3(-0.2016, 0.0, -0.0854), 
		"src_size": Vector3(0.3739, 0.5009, 0.1709), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 0.47, 
	}, 
	&"trash_can": {
		"file": "simple_trash_can.glb", 
		"src_min": Vector3(-1.2676, -0.3238, -1.2676), 
		"src_size": Vector3(3.4961, 3.2895, 4.0593), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 1.05, 
		"cover": Vector3(0.95, 1.05, 0.95), 
	}, 


	&"dumpster": {
		"file": "dumpster_-_game_ready.glb", 
		"src_min": Vector3(-0.2133, -1.267, -1.3877), 
		"src_size": Vector3(2.5201, 2.5341, 2.2282), 
		"fit_axis": Vector3.AXIS_Y, "fit_m": 1.62, 


		"cover": Vector3(1.55, 1.5, 1.38), 
	}, 
}










const SHEET_FILE: = "damaged_corrugated_sheets_pack (1).glb"



const SHEET_SCALE: = 4.4





const SHEET_W: = 2.45
const SHEET_L: = 2.0
const SHEET_LAP: = 1.2









const RIB_PITCH: = 0.3
const RIB_HEIGHT: = 0.09
const SHEET_DIM: = 0.56
const SHEET_PREFIX: = "corrugated_sheet"













const SHEET_FINISHES: = {
	&"copper": ["_a_04_", "_b_04_", "_c_04_", "_c_02_", "_a_03_"], 
	&"alu": ["_b_02_", "_b_12_", "_c_03_", "_a_02_", "_a_06_"], 
	&"alu_rust": ["_b_11_", "_b_10_", "_b_06_"], 
	&"iron": ["_b_05_", "_c_05_", "_c_06_", "_b_08_", "_c_07_"], 
	&"blue": ["_c_09_", "_c_08_"], 
	&"yellow": ["_b_09_", "_b_13_", "_c_10_"], 
	&"red": ["_b_03_", "_a_05_", "_b_07_"], 
}



const SHEET_WEATHERED: Array[StringName] = [&"alu", &"alu_rust", &"iron"]


const SHEET_PAINTED: Array[StringName] = [&"yellow", &"red"]








const COL_STEEL: = Color(0.33, 0.345, 0.335)
const COL_GALV: = Color(0.52, 0.535, 0.53)
const COL_DARK: = Color(0.118, 0.126, 0.122)
const COL_PIPE: = Color(0.245, 0.252, 0.24)
const COL_COPPER: = Color(0.395, 0.238, 0.148)
const COL_TANK: = Color(0.47, 0.3, 0.225)
const COL_TARP: = Color(0.545, 0.512, 0.386)
const COL_TILE: = Color(0.5, 0.243, 0.17)
const COL_GLASS: = Color(0.075, 0.115, 0.15)
const COL_RUST: = Color(0.372, 0.235, 0.152)
const COL_CONC: = Color(0.505, 0.478, 0.43)
const COL_WOOD: = Color(0.205, 0.145, 0.095)
const COL_WOOD_DARK: = Color(0.12, 0.086, 0.06)
const COL_SNOW_DETAIL: = Color(0.78, 0.81, 0.87)


const COL_SAND: = Color(0.66, 0.596, 0.452)



const COL_IRON_DARK: = Color(0.208, 0.204, 0.196)
const COL_IRON_RUST: = Color(0.352, 0.23, 0.158)
const COL_IRON_GALV: = Color(0.372, 0.382, 0.375)
const COL_IRON_RED: = Color(0.318, 0.176, 0.14)










class Deck:
	var rect: Rect2
	var taken: Array[Rect2] = []
	var rng: RandomNumberGenerator

	func _init(r: Rect2, generator: RandomNumberGenerator) -> void :
		rect = r
		rng = generator

	func reserve(r: Rect2) -> void :
		taken.append(r)

	func free_at(centre: Vector2, size: Vector2, pad: = 0.3) -> bool:
		var want: = Rect2(centre - size * 0.5, size).grow(pad)
		if not rect.encloses(Rect2(centre - size * 0.5, size)):
			return false
		for t in taken:
			if t.intersects(want):
				return false
		return true





	func find(size: Vector2, pull: Vector2, tries: = 24, pad: = 0.3) -> Vector2:
		if size.x + pad * 2.0 > rect.size.x or size.y + pad * 2.0 > rect.size.y:
			return Vector2(NAN, NAN)
		var lo: = rect.position + size * 0.5 + Vector2(pad, pad)
		var hi: = rect.end - size * 0.5 - Vector2(pad, pad)
		for i in tries:



			var bias: = 1.0 - float(i) / float(tries)
			var t: = Vector2(
				rng.randf_range(0.0, 1.0), rng.randf_range(0.0, 1.0))
			t = t.lerp(Vector2(0.5, 0.5) + pull * 0.5, bias * 0.75)
			var c: = Vector2(lerpf(lo.x, hi.x, t.x), lerpf(lo.y, hi.y, t.y))
			if free_at(c, size, pad):
				return c
		return Vector2(NAN, NAN)

	static func valid(v: Vector2) -> bool:
		return not (is_nan(v.x) or is_nan(v.y))


var _rng: = RandomNumberGenerator.new()
var _arena: Node = null





func _winter() -> bool:
	if _arena == null:
		return false





	var v: Variant = _arena.get("style")
	return v != null and int(v) == MatchConfig.Style.SNOW


var _out: Array = []




var _fade: = true
var _fixed: Array = []



var _palette: = PackedStringArray()

static var _ribs: = {}



var _collide: = false


var keep_off: Array[Rect2] = []


var feet: Array[Rect2] = []



var _force_shadow: = false
var _force_shadow_set: = false
var _mats: = {}




static var _packs: = {}
static var _sheet_names: PackedStringArray = PackedStringArray()






static func geom(id: StringName) -> Dictionary:
	var spec: Dictionary = CATALOG[id]
	var size: Vector3 = spec["src_size"]
	var axis: int = spec["fit_axis"]
	var s: float = float(spec["fit_m"]) / maxf(size[axis], 0.0001)
	var mn: Vector3 = spec["src_min"]
	return {
		"scale": s, 
		"size": size * s, 
		"foot": Vector2(size.x, size.z) * s, 


		"anchor": Vector3((mn.x + size.x * 0.5), mn.y, (mn.z + size.z * 0.5)), 
	}


static func height(id: StringName) -> float:
	return float(geom(id)["size"].y)






static func scene_path(file: String) -> String:
	var low: = LOW_DIR + file.get_basename() + ".scn"
	return low if ResourceLoader.exists(low) else DIR + file




static func pack(file: String) -> Dictionary:
	if _packs.has(file):
		return _packs[file]
	var out: = {}
	var ps: = load(scene_path(file)) as PackedScene
	if ps == null:
		push_warning("building prop pack missing: %s" % file)
		_packs[file] = out
		return out
	var root: = ps.instantiate()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi: = n as MeshInstance3D
			var rel: = _relative(mi, root)










			tame_mesh(mi.mesh, SHEET_DIM if file == SHEET_FILE else 0.74)
			out[String(mi.name)] = [mi.mesh, rel, rel * mi.mesh.get_aabb()]
		for c in n.get_children():
			stack.append(c)
	root.free()
	_packs[file] = out
	return out


















static func tame(mat: Material, dim: = 0.74) -> void :
	var m: = mat as BaseMaterial3D
	if m == null or m.has_meta("tamed"):
		return
	m.set_meta("tamed", true)
	m.roughness = maxf(m.roughness, 0.78)
	m.metallic = minf(m.metallic, 0.12)
	m.metallic_specular = minf(m.metallic_specular, 0.35)
	var c: = m.albedo_color
	m.albedo_color = Color(c.r * dim, c.g * dim, c.b * dim, c.a)


static func tame_mesh(mesh: Mesh, dim: = 0.74) -> void :
	if mesh == null:
		return
	for i in mesh.get_surface_count():
		tame(mesh.surface_get_material(i), dim)


static func tame_tree(n: Node) -> void :
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is MeshInstance3D:
			tame_mesh((c as MeshInstance3D).mesh)
		for k in c.get_children():
			stack.append(k)


static func _relative(n: Node3D, root: Node) -> Transform3D:
	var t: = Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != root.get_parent():
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t



static func sheet_names() -> PackedStringArray:
	if _sheet_names.size() > 0:
		return _sheet_names
	var names: Array[String] = []
	for k in pack(SHEET_FILE).keys():
		if String(k).begins_with(SHEET_PREFIX):
			names.append(String(k))
	names.sort()
	_sheet_names = PackedStringArray(names)
	return _sheet_names



func _sheet_palette() -> void :






	var tags: Array[String] = []
	tags.append_array(SHEET_FINISHES[&"iron"])
	var pool: = SHEET_WEATHERED.duplicate()
	pool.shuffle()
	tags.append_array(SHEET_FINISHES[pool[0]])
	if _rng.randf() < 0.18:
		tags.append_array(SHEET_FINISHES[
			SHEET_PAINTED[_rng.randi() % SHEET_PAINTED.size()]])
	elif _rng.randf() < 0.3:
		tags.append_array(SHEET_FINISHES[&"copper"])
	_palette = PackedStringArray()
	for n in sheet_names():
		for tag in tags:
			if n.contains(tag):
				_palette.append(n)
				break



func pick_sheet() -> String:
	if _palette.is_empty():
		_sheet_palette()
	if _palette.is_empty():
		var all: = sheet_names()
		return "" if all.is_empty() else all[_rng.randi() % all.size()]
	return _palette[_rng.randi() % _palette.size()]








func place(id: StringName, at: Vector3, yaw: float, tilt: = 0.0) -> Node3D:
	var spec: Dictionary = CATALOG[id]
	var g: = geom(id)
	var s: float = g["scale"]
	var basis: = Basis(Vector3.UP, yaw)
	if absf(tilt) > 0.001:
		basis = basis * Basis(Vector3.RIGHT, tilt)
	var anchor: Vector3 = g["anchor"]
	var origin: Vector3 = at - basis * (anchor * s)
	var xform: = Transform3D(basis.scaled(Vector3.ONE * s), origin)

	var node: Node3D = null
	if spec.has("piece"):
		var lib: = pack(String(spec["file"]))
		var entry: Variant = lib.get(String(spec["piece"]))
		if entry == null:
			push_warning("building prop piece missing: %s/%s" % [spec["file"], spec["piece"]])
			return null
		node = _arena.add_mesh(entry[0] as Mesh, 
			xform * (entry[1] as Transform3D))


		SnowCap.apply(node, _winter())
	else:
		var ps: = load(scene_path(String(spec["file"]))) as PackedScene
		if ps == null:
			push_warning("building prop missing: %s" % spec["file"])
			return null
		node = ps.instantiate() as Node3D
		if node == null:
			return null
		tame_tree(node)


		SnowCap.apply(node, _winter())
		node.transform = xform
		_arena.add_child(node)
	for child in _all_visuals(node):
		_shadow(child, float(g["size"].y))
	if _collide:
		var foot: Vector2 = g["foot"]
		var full: Vector3 = g["size"]
		var body: StaticBody3D = _arena.add_collider(at + Vector3(0, full.y * 0.5, 0), 
			Vector3(foot.x, full.y, foot.y), basis)

		if node != null:
			node.set_meta(&"prop_body", body)

		var box: = Transform3D(basis, at + Vector3(0, full.y * 0.5, 0)) * AABB( - Vector3(foot.x, full.y, foot.y) * 0.5, 
			Vector3(foot.x, full.y, foot.y))
		feet.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z))
	_record(node)
	return node


static func _all_visuals(n: Node) -> Array[GeometryInstance3D]:
	var found: Array[GeometryInstance3D] = []
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is GeometryInstance3D:
			found.append(c as GeometryInstance3D)
		for k in c.get_children():
			stack.append(k)
	return found







func sheet(sheet_name: String, at: Vector3, yaw: float, tilt: = 0.0, 
		scale_v: = 0.0) -> Node3D:
	var lib: = pack(SHEET_FILE)
	var entry: Variant = lib.get(sheet_name)
	if entry == null:
		return null
	var s: float = scale_v if scale_v > 0.0 else SHEET_SCALE
	var basis: = Basis(Vector3.UP, yaw)
	if absf(tilt) > 0.001:
		basis = basis * Basis(Vector3.RIGHT, tilt)
	var box: AABB = entry[2]
	var anchor: = Vector3(box.get_center().x, box.position.y, box.get_center().z)
	var origin: Vector3 = at - basis * (anchor * s)
	var xform: = Transform3D(basis.scaled(Vector3.ONE * s), origin)
	var node: MeshInstance3D = _arena.add_mesh(entry[0] as Mesh, 
		xform * (entry[1] as Transform3D))
	SnowCap.apply(node, _winter())
	_shadow(node, box.size.y * s)
	_record(node)
	return node




func _make_mats() -> void :
	_mats = {
		&"steel": _mat(COL_STEEL, 0.62, 0.25), 
		&"galv": _mat(COL_GALV, 0.55, 0.35), 
		&"dark": _mat(COL_DARK, 0.88, 0.0), 
		&"pipe": _mat(COL_PIPE, 0.58, 0.3), 
		&"copper": _mat(COL_COPPER, 0.66, 0.28), 
		&"tank": _mat(COL_TANK, 0.78, 0.1), 
		&"tarp": _mat(COL_TARP, 0.96, 0.0), 
		&"tile": _mat(COL_TILE, 0.92, 0.0), 
		&"glass": _mat(COL_GLASS, 0.18, 0.2), 
		&"rust": _mat(COL_RUST, 0.95, 0.0), 
		&"conc": _mat(COL_CONC, 0.93, 0.0), 
		&"wood": _mat(COL_WOOD, 0.96, 0.0), 
		&"wood_dark": _mat(COL_WOOD_DARK, 0.98, 0.0), 
		&"snow_detail": _mat(COL_SNOW_DETAIL, 0.66, 0.0), 
		&"sand": _mat(COL_SAND, 0.99, 0.0), 
		&"iron_dark": _mat(COL_IRON_DARK, 0.86, 0.1), 
		&"iron_rust": _mat(COL_IRON_RUST, 0.92, 0.04), 
		&"iron_galv": _mat(COL_IRON_GALV, 0.72, 0.18), 
		&"iron_red": _mat(COL_IRON_RED, 0.9, 0.05), 

		&"plastic": _mat(Color(0.8, 0.79, 0.75), 0.62, 0.0), 
	}






func _mat(c: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal





	return BuildingGen.share(m)


func _m(key: StringName) -> StandardMaterial3D:
	return _mats[key]












const SHADOW_OVER: = 0.52


func _box(at: Vector3, size: Vector3, key: StringName, 
		basis: = Basis.IDENTITY) -> MeshInstance3D:
	var mi: MeshInstance3D = _arena.add_decor(at, size, _m(key), basis)
	_shadow(mi, size.y)
	_record(mi)
	return mi



func _shadow(g: GeometryInstance3D, h: float) -> void :
	var on: bool = _force_shadow if _force_shadow_set else h >= SHADOW_OVER
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF




func _stand(at: Vector3, size: Vector3, key: StringName, 
		basis: = Basis.IDENTITY) -> MeshInstance3D:
	return _box(at + Vector3(0, size.y * 0.5, 0), size, key, basis)


func _cyl(at: Vector3, radius: float, h: float, key: StringName, 
		basis: = Basis.IDENTITY) -> MeshInstance3D:
	var mesh: = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = h
	mesh.radial_segments = 10
	mesh.rings = 1
	var mi: MeshInstance3D = _arena.add_mesh(mesh, Transform3D(basis, at))
	mi.material_override = _m(key)
	_shadow(mi, h)
	_record(mi)
	return mi



func _pipe(from: Vector3, to: Vector3, radius: float, key: StringName) -> void :
	var d: = to - from
	var l: = d.length()
	if l < 0.02:
		return




	var up: = d / l
	var basis: = Basis.IDENTITY
	if absf(up.dot(Vector3.UP)) < 0.999:
		var right: = Vector3.UP.cross(up).normalized()
		var fwd: = up.cross(right)
		basis = Basis(right, up, fwd)
	elif up.y < 0.0:
		basis = Basis(Vector3.RIGHT, PI)
	var mi: = _cyl((from + to) * 0.5, radius, l, key, basis)



	_shadow(mi, maxf(from.y, to.y) - _deck_y)








func _conduit(points: PackedVector3Array, radius: float, key: StringName) -> void :
	for i in range(points.size() - 1):
		_pipe(points[i], points[i + 1], radius, key)
	for i in range(1, points.size() - 1):
		var sphere: = SphereMesh.new()
		sphere.radius = radius * 1.28
		sphere.height = radius * 2.56
		sphere.radial_segments = 8
		sphere.rings = 4
		var mi: MeshInstance3D = _arena.add_mesh(sphere, 
			Transform3D(Basis.IDENTITY, points[i]))
		mi.material_override = _m(key)
		_shadow(mi, 0.0)
		_record(mi)




func _cable(from: Vector3, to: Vector3, key: StringName, w: = 0.055) -> void :
	var d: = to - from
	var l: = Vector2(d.x, d.z).length()
	if l < 0.05:
		return
	var yaw: = atan2(d.x, d.z)
	var mi: = _box((from + to) * 0.5, Vector3(w, w, l), key, Basis(Vector3.UP, yaw))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



func drawn() -> Array:
	return _fixed + _out




func _record(n: Node) -> void :
	if _fade:
		_out.append(n)
	else:
		_fixed.append(n)







func _hatch(at: Vector3, yaw: float) -> Rect2:
	var w: = _rng.randf_range(1.3, 1.7)
	var d: = _rng.randf_range(1.0, 1.3)
	var basis: = Basis(Vector3.UP, yaw)
	_stand(at, Vector3(w, 0.26, d), &"conc", basis)



	_box(at + Vector3(0, 0.27, 0), Vector3(w - 0.24, 0.03, d - 0.24), &"dark", basis)


	if bool(_arena.get("is_villages")) or _house:
		return Rect2(at.x - w * 0.5 - 0.5, at.z - d * 0.5 - 0.5, w + 1.0, d + 1.0)

	var lid_yaw: = yaw + PI * 0.5
	var lean: = Basis(Vector3.UP, lid_yaw) * Basis(Vector3.RIGHT, deg_to_rad(-62.0))
	_box(at + basis * Vector3(0.0, 0.62, d * 0.5 + 0.12), 
		Vector3(w * 0.94, 0.06, d * 0.96), &"galv", lean)
	_ladder(at + basis * Vector3(w * 0.5 + 0.22, 0.0, - d * 0.18), yaw, 1.6)
	return Rect2(at.x - w * 0.5 - 0.5, at.z - d * 0.5 - 0.5, w + 1.0, d + 1.0)





func _ladder(at: Vector3, yaw: float, h: float) -> void :
	var basis: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, deg_to_rad(16.0))
	for s in [-1.0, 1.0]:
		_box(at + basis * Vector3(s * 0.22, h * 0.5, 0.0), 
			Vector3(0.06, h, 0.06), &"galv", basis)
	var rungs: = maxi(3, int(h / 0.28))
	for i in rungs:
		var y: = (float(i) + 0.5) / float(rungs) * h
		_box(at + basis * Vector3(0.0, y, 0.0), Vector3(0.44, 0.035, 0.035), 
			&"galv", basis)




func _pad(at: Vector3, foot: Vector2, yaw: float) -> void :
	_stand(at, Vector3(foot.x + 0.34, 0.16, foot.y + 0.34), &"conc", 
		Basis(Vector3.UP, yaw))



func _vent_stack(at: Vector3) -> void :
	var h: = _rng.randf_range(0.55, 1.35)
	var r: = _rng.randf_range(0.075, 0.135)
	_cyl(at + Vector3(0, h * 0.5, 0), r, h, &"galv")
	_cyl(at + Vector3(0, h + 0.05, 0), r * 1.9, 0.1, &"galv")





func _water_tank(at: Vector3, yaw: float) -> void :
	var r: = _rng.randf_range(0.62, 0.92)
	var h: = _rng.randf_range(1.05, 1.55)
	var leg: = _rng.randf_range(0.34, 0.7)
	var basis: = Basis(Vector3.UP, yaw)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_stand(at + basis * Vector3(sx * r * 0.62, 0, sz * r * 0.62), 
				Vector3(0.11, leg, 0.11), &"steel", basis)
	_stand(at + Vector3(0, leg, 0), Vector3(r * 1.9, 0.1, r * 1.9), &"steel", basis)


	var skin: StringName = &"tank"
	if bool(_arena.get("is_villages")):
		skin = &"dark" if _rng.randf() < 0.6 else &"plastic"
	_cyl(at + Vector3(0, leg + 0.1 + h * 0.5, 0), r, h, skin)

	_cyl(at + Vector3(0, leg + 0.1 + h + 0.05, 0), r * 0.94, 0.12, skin)
	_cyl(at + basis * Vector3(r * 0.35, leg + h + 0.28, 0), 0.14, 0.22, &"steel")

	var top: = at + basis * Vector3( - r * 0.8, leg + 0.1 + h + 0.1, 0)
	_conduit(PackedVector3Array([
		top + Vector3(0, 0.3, 0), top, 
		at + basis * Vector3( - r - 0.14, leg * 0.4, 0), 
		at + basis * Vector3( - r - 0.14, 0.08, 0)]), 0.052, &"pipe")





func _solar_heater(at: Vector3, yaw: float) -> void :
	var basis: = Basis(Vector3.UP, yaw)
	var w: = _rng.randf_range(1.5, 2.1)
	var d: = _rng.randf_range(1.0, 1.35)

	for s in [-1.0, 1.0]:
		_box(at + basis * Vector3(s * w * 0.5, 0.3, 0.0), 
			Vector3(0.07, 0.6, 0.07), &"galv", basis)
		_box(at + basis * Vector3(s * w * 0.5, 0.09, d * 0.5), 
			Vector3(0.07, 0.18, 0.07), &"galv", basis)
	var tilt: = deg_to_rad(-19.0)
	var rack: = basis * Basis(Vector3.RIGHT, tilt)


	var tubes: = int(w / 0.145)
	for i in tubes:
		var u: = (float(i) + 0.5) / float(tubes) - 0.5
		_cyl(at + Vector3(0, 0.42, 0) + rack * Vector3(u * w, 0.0, 0.0), 
			0.055, d * 1.02, &"glass", rack * Basis(Vector3.RIGHT, PI * 0.5))
	_box(at + Vector3(0, 0.4, 0) + rack * Vector3(0, -0.07, 0), 
		Vector3(w + 0.12, 0.05, d), &"steel", rack)

	var drum: = at + basis * Vector3(0.0, 0.78, - d * 0.52)
	_cyl(drum, 0.21, w * 0.92, &"galv", basis * Basis(Vector3.FORWARD, PI * 0.5))
	_cyl(drum + basis * Vector3(0, 0, -0.06), 0.115, 0.3, &"steel", 
		basis * Basis(Vector3.FORWARD, PI * 0.5))
	_conduit(PackedVector3Array([
		drum + basis * Vector3(w * 0.5, 0.0, 0.0), 
		drum + basis * Vector3(w * 0.5 + 0.22, 0.0, 0.0), 
		at + basis * Vector3(w * 0.5 + 0.22, 0.06, 0.0)]), 0.045, &"pipe")




func _tarp(at: Vector3, yaw: float) -> void :
	var basis: = Basis(Vector3.UP, yaw)
	var w: = _rng.randf_range(1.7, 2.5)
	var d: = _rng.randf_range(1.5, 2.1)
	var h: = _rng.randf_range(0.85, 1.2)
	_box(at + basis * Vector3(0, h + 0.02, 0), Vector3(w * 0.06, 0.05, d), 
		&"rust", basis)
	for s in [-1.0, 1.0]:
		var slope: = basis * Basis(Vector3.FORWARD, s * deg_to_rad(50.0))
		_box(at + basis * Vector3(s * w * 0.25, h * 0.55, 0), 
			Vector3(w * 0.62, 0.035, d), &"tarp", slope)

	for i in 4:
		var sx: float = -1.0 if i % 2 == 0 else 1.0
		var sz: float = -1.0 if i < 2 else 1.0
		_stand(at + basis * Vector3(sx * w * 0.5, 0, sz * d * 0.44), 
			Vector3(0.3, 0.22, 0.26) * _rng.randf_range(0.8, 1.3), &"conc", 
			Basis(Vector3.UP, _sq()))




func _bottle_group(n: int) -> void :
	var foot: Vector2 = geom(&"gas_bottle")["foot"]
	var at: Variant = _slot(Vector2(foot.x * float(n) + 0.25, foot.y + 0.25), 
		_service, 0.2)
	if at == null:
		return
	var base: Vector3 = at
	var side: = Basis(Vector3.UP, _yaw) * Vector3(1, 0, 0)
	for i in n:
		var u: = (float(i) - float(n - 1) * 0.5) * (foot.x + 0.06)
		place(&"gas_bottle", base + side * u, _sq())




func _tile_stack(at: Vector3, yaw: float) -> void :
	var basis: = Basis(Vector3.UP, yaw)
	for i in _rng.randi_range(2, 3):
		var n: = _rng.randi_range(5, 11)
		var p: = at + basis * Vector3(float(i) * 0.52 - 0.5, 0.0, 0.0)
		for k in n:
			_box(p + Vector3(0, 0.035 + float(k) * 0.055, 0), 
				Vector3(0.46, 0.05, 0.34), &"tile", 
				basis * Basis(Vector3.UP, _rng.randf_range(-0.05, 0.05)))




func _cable_coil(at: Vector3) -> void :
	var t: = TorusMesh.new()
	t.inner_radius = _rng.randf_range(0.18, 0.3)
	t.outer_radius = t.inner_radius + _rng.randf_range(0.07, 0.12)
	t.rings = 14
	t.ring_segments = 6
	var mi: MeshInstance3D = _arena.add_mesh(t, Transform3D(
		Basis(Vector3.UP, _rng.randf() * TAU), at + Vector3(0, 0.055, 0)))
	mi.material_override = _m(&"copper")
	_record(mi)




func _mast(at: Vector3, yaw: float) -> void :
	var h: = _rng.randf_range(4.2, 6.4)
	var basis: = Basis(Vector3.UP, yaw)
	var spread: = 0.36
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:


			var foot: = basis * Vector3(sx * spread, 0, sz * spread)
			var head: = basis * Vector3(sx * spread * 0.45, h, sz * spread * 0.45)
			_pipe(at + foot, at + head, 0.062, &"galv")
	var braces: = int(h / 0.55)
	for i in range(1, braces):
		var t: = float(i) / float(braces)
		var s: = lerpf(spread, spread * 0.45, t)
		var y: = t * h
		for e in 4:
			var a: = basis * Vector3(
				(1.0 if e < 2 else -1.0) * s, y, (1.0 if e % 2 == 0 else -1.0) * s)
			var b: = basis * Vector3(
				(1.0 if e % 2 == 0 else -1.0) * s, y - 0.28, 
				(-1.0 if e < 2 else 1.0) * s)
			_pipe(at + a, at + b, 0.028, &"galv")

	for i in _rng.randi_range(2, 3):
		var y: = h * lerpf(0.62, 0.98, float(i) / 3.0)
		var arm_yaw: = yaw + float(i) * 1.9
		var arm: = Basis(Vector3.UP, arm_yaw)
		_box(at + Vector3(0, y, 0), Vector3(1.7, 0.06, 0.06), &"galv", arm)
		for s in [-1.0, 1.0]:
			_box(at + arm * Vector3(s * 0.8, y, 0.0), 
				Vector3(0.13, 0.85, 0.28), &"galv", arm)
			_box(at + arm * Vector3(s * 0.8, y - 0.55, 0.0), 
				Vector3(0.2, 0.2, 0.34), &"steel", arm)
	_stand(at, Vector3(1.25, 0.18, 1.25), &"conc", basis)
	_conduit(PackedVector3Array([
		at + basis * Vector3(spread, h * 0.55, spread), 
		at + basis * Vector3(spread + 0.1, 0.3, spread + 0.1), 
		at + basis * Vector3(spread + 0.1, 0.06, spread + 0.1)]), 0.04, &"pipe")




func _tripod(at: Vector3, yaw: float) -> void :
	var h: = _rng.randf_range(1.9, 2.7)
	var basis: = Basis(Vector3.UP, yaw)
	for i in 3:
		var a: = yaw + float(i) * TAU / 3.0
		_pipe(at + Vector3(cos(a), 0.0, sin(a)) * h * 0.42, 
			at + Vector3(0, h * 0.62, 0), 0.035, &"galv")
	_pipe(at + Vector3(0, h * 0.3, 0), at + Vector3(0, h, 0), 0.032, &"galv")

	var boom_yaw: = yaw + _rng.randf_range(-0.7, 0.7)
	var boom: = Basis(Vector3.UP, boom_yaw)
	_box(at + Vector3(0, h, 0), Vector3(0.035, 0.035, 1.45), &"galv", boom)
	for i in 5:
		var t: = (float(i) + 0.5) / 5.0 - 0.5
		var l: = lerpf(0.86, 0.44, float(i) / 4.0)
		_box(at + Vector3(0, h, 0) + boom * Vector3(0, 0, t * 1.35), 
			Vector3(l, 0.028, 0.028), &"galv", boom)










func _sheet_field(area: Rect2, deck_y: float, yaw: float) -> void :

















	var basis: = Basis(Vector3.UP, yaw)
	var along_x: bool = absf(sin(yaw)) < 0.5
	var span: float = area.size.x if along_x else area.size.y
	var depth: float = area.size.y if along_x else area.size.x
	var mid: = Vector3(area.get_center().x, deck_y, area.get_center().y)
	var at: = func(lx: float, ly: float, lz: float) -> Vector3:
		return mid + Vector3(0, ly, 0) + basis * Vector3(lx, 0.0, lz)

	var cols: = maxi(1, int(round(span / SHEET_W)))
	var rows: = maxi(1, int(round(depth / SHEET_L)))
	var sw: = span / float(cols)
	var sl: = depth / float(rows)



	_box(mid + Vector3(0, 0.055, 0), 
		Vector3(area.size.x, 0.06, area.size.y), &"dark")


	for i in rows + 1:
		var t: = float(i) / float(rows) - 0.5
		_box(at.call(0.0, 0.13, t * depth), 
			Vector3(span + 0.2, 0.11, 0.13), &"rust", basis)



	var tints: = _sheet_tints()
	var lift: = 0.2
	for cz in rows:

		var ly: = lift + float(cz) * 0.045
		for cx in cols:
			if _rng.randf() < 0.05:
				continue
			var u: = (float(cx) + 0.5 - float(cols) * 0.5) * sw
			var v: = (float(cz) + 0.5 - float(rows) * 0.5) * sl
			var mesh: = _rib_mesh(sw * SHEET_LAP, sl * SHEET_LAP)
			var mi: MeshInstance3D = _arena.add_mesh(mesh, 
				Transform3D(basis, at.call(u, ly, v)))
			mi.material_override = tints[_rng.randi() % tints.size()]



			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			_record(mi)


	var inward: float = 1.0
	if along_x:
		inward = 1.0 if area.get_center().y < _deck.rect.get_center().y else -1.0
	else:
		inward = 1.0 if area.get_center().x < _deck.rect.get_center().x else -1.0
	_box(at.call(0.0, lift + 0.02, inward * (depth * 0.5 + 0.07)), 
		Vector3(span + 0.24, 0.22, 0.1), &"rust", basis)


	if _rng.randf() < 0.45:
		_force_shadow = false
		_force_shadow_set = true
		_box(at.call(_rng.randf_range( - span * 0.3, span * 0.3), 
				lift + float(rows) * 0.045 + 0.07, 
				_rng.randf_range( - depth * 0.28, depth * 0.28)), 
			Vector3(_rng.randf_range(0.8, 1.4), 0.03, 
				_rng.randf_range(0.6, 1.0)), &"dark", basis)
		_force_shadow_set = false


	for i in _rng.randi_range(1, 3):
		_force_shadow = false
		_force_shadow_set = true
		_stand(at.call(_rng.randf_range( - span * 0.42, span * 0.42), 
				lift + float(rows) * 0.045 + 0.02, 
				_rng.randf_range( - depth * 0.4, depth * 0.4)), 
			Vector3(0.28, 0.18, 0.24) * _rng.randf_range(0.8, 1.3), &"conc", 
			Basis(Vector3.UP, _sq(20.0)))
		_force_shadow_set = false



func _sheet_tints() -> Array[StandardMaterial3D]:
	var pool: Array[StringName] = [&"iron_dark", &"iron_rust", &"iron_galv", 
		&"iron_red"]
	pool.shuffle()
	var out: Array[StandardMaterial3D] = []
	for i in (3 if _rng.randf() < 0.35 else 2):
		out.append(_m(pool[i]))
	return out







func _rib_mesh(w: float, l: float) -> ArrayMesh:
	var key: = "%.2fx%.2f" % [w, l]
	if _ribs.has(key):
		return _ribs[key]

	var ribs: = maxi(3, int(round(w / RIB_PITCH)))
	var pitch: = w / float(ribs)



	var flat: = pitch * 0.34
	var profile: Array[Vector2] = []
	for r in ribs + 1:
		var x0: = - w * 0.5 + float(r) * pitch
		profile.append(Vector2(x0, 0.0))
		if r < ribs:
			profile.append(Vector2(x0 + (pitch - flat) * 0.5, RIB_HEIGHT))
			profile.append(Vector2(x0 + (pitch + flat) * 0.5, RIB_HEIGHT))







	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	for i in profile.size() - 1:
		var a: Vector2 = profile[i]
		var b: Vector2 = profile[i + 1]
		var t: = (b - a).normalized()
		var n: = Vector3( - t.y, t.x, 0.0)
		if n.y < 0.0:
			n = - n
		var base: = verts.size()
		verts.append(Vector3(a.x, a.y, - l * 0.5))
		verts.append(Vector3(a.x, a.y, l * 0.5))
		verts.append(Vector3(b.x, b.y, - l * 0.5))
		verts.append(Vector3(b.x, b.y, l * 0.5))
		for k in 4:
			norms.append(n)





		idx.append_array([base, base + 2, base + 1, 
			base + 1, base + 2, base + 3])

	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_ribs[key] = mesh
	return mesh




func _leaning_sheet(at: Vector3, yaw: float) -> void :
	sheet(pick_sheet(), at + Vector3(0, 0.55, 0), yaw, 
		deg_to_rad(_rng.randf_range(62.0, 78.0)))




func _rubble(at: Vector3, spread: float, n: int) -> void :
	for i in n:
		var a: = _rng.randf() * TAU
		var p: = at + Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(0.0, spread)
		var s: = Vector3(_rng.randf_range(0.16, 0.44), _rng.randf_range(0.08, 0.24), 
			_rng.randf_range(0.16, 0.4))
		_stand(p, s, &"conc", Basis(Vector3.UP, _sq()))







var _deck: Deck = null
var _deck_y: = 0.0
var _yaw: = 0.0


var _service: = Vector2.ZERO



var _drops: Array = []








func dress_roof(arena: Node, rect: Rect2, deck_y: float, seed_v: int, 
		blocked: Array[Rect2] = [], house: = false) -> Dictionary:
	_arena = arena
	_house = house and not old_roof_clutter











	_rng.seed = _mix(seed_v)
	_out = []
	_fixed = []
	_drops = []
	_fade = true
	_collide = false
	_deck_y = deck_y
	_make_mats()




	var usable: = rect.grow(-1.05)
	if usable.size.x < 2.2 or usable.size.y < 2.2:
		_deck_surface(rect, deck_y)
		return {"parts": _out, "drops": _drops}
	_deck = Deck.new(usable, _rng)
	for b in blocked:
		_deck.reserve(b)



	_yaw = float(_rng.randi_range(0, 3)) * PI * 0.5
	_palette = PackedStringArray()
	_sheet_palette()




	_service = _corner()

	_deck_surface(rect, deck_y)


	if not _house or _deck.rect.get_area() > 30.0:
		var hatch_at: Variant = _slot(Vector2(2.1, 1.8), - _service, 0.3)
		if hatch_at != null:
			_hatch(hatch_at, _yaw + _jitter())




	if bool(arena.get("is_villages")) or _house:
		_scheme_village()
		_sand_drift()
		return {"parts": _out, "drops": _drops}

	match _mix(seed_v ^ 6221079) % 6:
		0: _scheme_telecom()
		1: _scheme_plant()
		2: _scheme_domestic()
		3: _scheme_workshop()
		4: _scheme_storage()
		_: _scheme_derelict()



	_vent_bank(_rng.randi_range(2, 4))
	_junction_boxes(_rng.randi_range(1, 2))
	if _deck.rect.get_area() > 130.0:
		_secondary_cluster()
	_clutter(_rng.randi_range(1, 3))
	_sand_drift()
	return {"parts": _out, "drops": _drops}













func _scheme_village() -> void :



	var tidy: = not old_roof_clutter
	if _rng.randf() < 0.55:
		var t: Variant = _slot(Vector2(2.3, 2.3), _service, 0.3)
		if t != null:
			_water_tank(t, _yaw + _jitter())
	if _rng.randf() < (0.2 if tidy else 0.28):
		var d: Variant = _slot_for(&"dish", _corner(), 0.28)
		if d != null:
			place(&"dish", d, _sq())
	if _rng.randf() < (0.12 if tidy else 0.3):
		var tent: Variant = _slot(Vector2(2.7, 2.4), - _service, 0.3)
		if tent != null:
			_tarp(tent, _yaw + _jitter())
	var groups: = _rng.randi_range(0, 2)
	if tidy:
		groups = 1 if groups == 2 else 0
	_clutter(groups)




static var old_roof_clutter: = UserArgs.args.has("--oldroofclutter")

var _house: = false


func _secondary_cluster() -> void :
	var pull: = - _service
	match _rng.randi_range(0, 4):
		0:
			var t: Variant = _slot(Vector2(2.3, 2.3), pull, 0.32)
			if t != null:
				_water_tank(t, _yaw + _jitter())
		1:
			var s2: Variant = _slot(Vector2(2.5, 1.9), pull, 0.32)
			if s2 != null:
				_solar_heater(s2, _yaw + _jitter())
		2:
			var tent: Variant = _slot(Vector2(2.7, 2.4), pull, 0.3)
			if tent != null:
				_tarp(tent, _yaw + _jitter())
		3:
			_crate_stack(pull)
			var tiles: Variant = _slot(Vector2(1.8, 0.9), pull, 0.22)
			if tiles != null:
				_tile_stack(tiles, _yaw + _jitter())
		_:
			_barrel_line()
			var trip: Variant = _slot(Vector2(1.6, 1.6), pull, 0.26)
			if trip != null:
				_tripod(trip, _sq())









func _sand_drift() -> void :
	if _deck == null:
		return
	var r: = _deck.rect.grow(0.75)
	for i in _rng.randi_range(1, 3):
		var f: = _rng.randi_range(0, 3)
		var along_x: bool = f < 2
		var length: float = (r.size.x if along_x else r.size.y)\
		* _rng.randf_range(0.35, 0.85)
		var w: = _rng.randf_range(0.35, 0.72)
		var t: = _rng.randf_range(-0.25, 0.25)
		var p: Vector3
		var size: Vector3
		if along_x:
			p = Vector3(r.get_center().x + t * r.size.x, _deck_y + 0.035, 
				(r.position.y + w * 0.5) if f == 0 else (r.end.y - w * 0.5))
			size = Vector3(length, 0.07, w)
		else:
			p = Vector3((r.position.x + w * 0.5) if f == 2 else (r.end.x - w * 0.5), 
				_deck_y + 0.035, r.get_center().y + t * r.size.y)
			size = Vector3(w, 0.07, length)
		_box(p, size, &"sand")




static func _mix(x: int) -> int:





	var v: = x ^ -7046029254386353131
	v = (v ^ ((v >> 30) & 17179869183)) * -4658895280553007687
	v = (v ^ ((v >> 27) & 2199023255551)) * -7723592293110705685
	v = v ^ ((v >> 31) & 8589934591)
	return v if v >= 0 else - (v + 1)







func _vent_bank(n: int) -> void :
	var seat: Variant = _slot(Vector2(0.8 + float(n) * 0.95, 0.9), _corner(), 0.22)
	if seat == null:
		return
	var base: Vector3 = seat
	var side: = Basis(Vector3.UP, _yaw) * Vector3(1, 0, 0)
	for i in n:
		var u: = (float(i) - float(n - 1) * 0.5) * 0.92
		_vent_stack(base + side * u)





func _junction_boxes(n: int) -> void :
	var last: = Vector3.INF
	for i in n:
		var at: Variant = _slot(Vector2(0.6, 0.5), _corner(), 0.18)
		if at == null:
			continue
		var p: Vector3 = at
		_stand(p, Vector3(0.42, _rng.randf_range(0.2, 0.34), 0.3), &"steel", 
			Basis(Vector3.UP, _yaw + _jitter()))




		if last != Vector3.INF and last.distance_to(p) < 4.5:
			_cable(last + Vector3(0, 0.06, 0), p + Vector3(0, 0.06, 0), &"dark")
		last = p



func _corner() -> Vector2:
	return Vector2(-1.0 if _rng.randf() < 0.5 else 1.0, 
		-1.0 if _rng.randf() < 0.5 else 1.0)


func _jitter() -> float:
	return deg_to_rad(_rng.randf_range(-3.0, 3.0))










func _sq(spread: = 6.0) -> float:
	return _yaw + float(_rng.randi_range(0, 3)) * PI * 0.5\
	+ deg_to_rad(_rng.randf_range( - spread, spread))






func _slot(size: Vector2, pull: Vector2, pad: = 0.34) -> Variant:
	var fp: = size
	if absf(sin(_yaw)) > 0.7:
		fp = Vector2(size.y, size.x)
	var c: = _deck.find(fp, pull, 26, pad)
	if not Deck.valid(c):
		return null
	_deck.reserve(Rect2(c - fp * 0.5, fp).grow(pad * 0.65))
	return Vector3(c.x, _deck_y, c.y)



func _slot_for(id: StringName, pull: Vector2, pad: = 0.34) -> Variant:
	return _slot(geom(id)["foot"], pull, pad)




func _run_to_edge(from: Vector3, radius: = 0.05) -> void :
	if _deck == null:
		return
	var r: = _deck.rect


	var dl: = from.x - r.position.x
	var dr: = r.end.x - from.x
	var du: = from.z - r.position.y
	var dd: = r.end.y - from.z
	var best: = minf(minf(dl, dr), minf(du, dd))
	var corner: = from
	if best == dl:
		corner.x = r.position.x - 0.55
	elif best == dr:
		corner.x = r.end.x + 0.55
	elif best == du:
		corner.z = r.position.y - 0.55
	else:
		corner.z = r.end.y + 0.55




	var lift: = 0.22
	var a: = Vector3(from.x, _deck_y + lift, from.z)
	var b: = Vector3(corner.x, _deck_y + lift, corner.z)
	var run: = a.distance_to(b)
	var sleepers: = maxi(1, int(run / 1.9))
	for i in sleepers + 1:
		var p: Vector3 = a.lerp(b, float(i) / float(sleepers))
		_stand(Vector3(p.x, _deck_y, p.z), Vector3(0.34, lift - 0.02, 0.28), 
			&"conc", Basis(Vector3.UP, _yaw))
	var across: = (b - a).normalized().cross(Vector3.UP) * 0.09
	_conduit(PackedVector3Array([a - across, b - across]), radius, &"pipe")
	_conduit(PackedVector3Array([a + across, b + across]), radius * 0.72, &"pipe")
	_drops.append(b)













func _scheme_telecom() -> void :
	var at: Variant = _slot(Vector2(1.8, 1.8), _service, 0.55)
	if at != null:
		_mast(at, _yaw + _jitter())
		_run_to_edge(at, 0.055)


	var aim: = _yaw + PI * 0.5 + _rng.randf_range(-0.4, 0.4)
	for i in _rng.randi_range(1, 3):
		var d: Variant = _slot_for(&"dish", _service, 0.32)
		if d != null:
			place(&"dish", d, aim + _rng.randf_range(-0.25, 0.25))
	for i in _rng.randi_range(1, 2):
		var cab: Variant = _slot_for(&"cabinet_tall", _service, 0.3)
		if cab != null:
			var c: Vector3 = cab
			_pad(c, geom(&"cabinet_tall")["foot"], _yaw)
			place(&"cabinet_tall", c + Vector3(0, 0.16, 0), _yaw + _jitter())
			_run_to_edge(c, 0.04)
			_cable_coil(c + Vector3(0.8, 0.0, 0.5))
	var tank: Variant = _slot(Vector2(2.2, 2.2), - _service, 0.34)
	if tank != null:
		_water_tank(tank, _yaw + _jitter())
	var trip: Variant = _slot(Vector2(1.6, 1.6), _corner(), 0.28)
	if trip != null:
		_tripod(trip, _sq())



func _scheme_plant() -> void :
	var at: Variant = _slot_for(&"ac_big", _service, 0.55)
	if at != null:
		var pos: Vector3 = at
		_pad(pos, geom(&"ac_big")["foot"], _yaw)
		place(&"ac_big", pos + Vector3(0, 0.16, 0), _yaw + _jitter())


		var g: Vector2 = geom(&"ac_big")["foot"]
		var side: = Basis(Vector3.UP, _yaw) * Vector3(g.x * 0.5 + 0.24, 0, 0)
		_conduit(PackedVector3Array([
			pos + side + Vector3(0, 1.05, 0), 
			pos + side + Vector3(0, 0.35, 0), 
			pos + side + Vector3(0, 0.14, 0)]), 0.055, &"pipe")
		_run_to_edge(pos + side)
		_run_to_edge(pos + side * 1.16, 0.038)
	var t: Variant = _slot(Vector2(2.3, 2.3), _service, 0.34)
	if t != null:
		_water_tank(t, _yaw + _jitter())
		_run_to_edge(t, 0.045)
	for i in _rng.randi_range(1, 2):
		var small: Variant = _slot_for(&"ac_split", _service, 0.28)
		if small != null:
			var s: Vector3 = small
			var id: StringName = &"ac_split" if _rng.randf() < 0.5 else &"ac_split_b"
			_stand(s, Vector3(0.92, 0.3, 0.55), &"steel", Basis(Vector3.UP, _yaw))
			place(id, s + Vector3(0, 0.3, 0), _yaw + PI * 0.5 + _jitter())
	var d: Variant = _slot_for(&"dish", - _service, 0.3)
	if d != null:
		place(&"dish", d, _sq())
	_gantry()




func _scheme_domestic() -> void :
	_lean_to()
	var s: Variant = _slot(Vector2(2.5, 1.9), _service, 0.36)
	if s != null:
		_solar_heater(s, _yaw + _jitter())
		_run_to_edge(s, 0.042)
	var t: Variant = _slot(Vector2(2.3, 2.3), _service, 0.34)
	if t != null:
		_water_tank(t, _yaw + _jitter())
	var tent: Variant = _slot(Vector2(2.7, 2.4), - _service, 0.34)
	if tent != null:
		_tarp(tent, _yaw + _jitter())
	var tiles: Variant = _slot(Vector2(1.8, 0.9), _service, 0.24)
	if tiles != null:
		_tile_stack(tiles, _yaw + _jitter())
	var trip: Variant = _slot(Vector2(1.6, 1.6), _corner(), 0.28)
	if trip != null:
		_tripod(trip, _sq())
	var d: Variant = _slot_for(&"dish", _corner(), 0.28)
	if d != null:
		place(&"dish", d, _sq())
	_washing_line()




func _scheme_workshop() -> void :
	var t: Variant = _slot(Vector2(2.3, 2.3), _service, 0.34)
	if t != null:
		_water_tank(t, _yaw + _jitter())
		_run_to_edge(t, 0.045)
	var bench: Variant = _slot(Vector2(2.4, 1.1), _service, 0.34)
	if bench != null:
		var b: Vector3 = bench
		var basis: = Basis(Vector3.UP, _yaw)
		_stand(b, Vector3(2.1, 0.82, 0.78), &"rust", basis)
		_box(b + Vector3(0, 0.86, 0), Vector3(2.24, 0.07, 0.92), &"galv", basis)
		for i in _rng.randi_range(1, 3):
			place(&"jerrycan", b + basis * Vector3(
				_rng.randf_range(-0.8, 0.8), 0.9, _rng.randf_range(-0.25, 0.25)), 
				_sq())
		_cable_coil(b + basis * Vector3(1.35, 0.0, 0.25))
	var tent: Variant = _slot(Vector2(2.7, 2.4), _service, 0.32)
	if tent != null:
		_tarp(tent, _yaw + _jitter())
	_bottle_group(_rng.randi_range(2, 4))
	var bin: Variant = _slot_for(&"trash_can", _corner(), 0.28)
	if bin != null:
		place(&"trash_can", bin, _sq())
	var ac: Variant = _slot_for(&"ac_split_b", _corner(), 0.26)
	if ac != null:
		var a: Vector3 = ac
		_stand(a, Vector3(0.88, 0.28, 0.52), &"steel", Basis(Vector3.UP, _yaw))
		place(&"ac_split_b", a + Vector3(0, 0.28, 0), _yaw + _jitter())
		_run_to_edge(a, 0.035)
	_gantry()
	_lean_to()




func _scheme_storage() -> void :
	var t: Variant = _slot(Vector2(2.3, 2.3), _service, 0.34)
	if t != null:
		_water_tank(t, _yaw + _jitter())
	_barrel_line()
	_crate_stack()
	if _rng.randf() < 0.6:
		var s: Variant = _slot(Vector2(1.5, 0.6), _corner(), 0.2)
		if s != null:
			_leaning_sheet(s, _sq())
	var tent: Variant = _slot(Vector2(2.6, 2.3), - _service, 0.32)
	if tent != null:
		_tarp(tent, _yaw + _jitter())
	_lean_to()





func _scheme_derelict() -> void :
	var m: Variant = _slot(Vector2(1.7, 1.7), _service, 0.45)
	if m != null:
		_mast(m, _yaw + _jitter())
	var t: Variant = _slot(Vector2(2.4, 2.4), _corner(), 0.3)
	if t != null:
		var at: Vector3 = t
		var basis: = Basis(Vector3.UP, _sq())
		_cyl(at + Vector3(0, 0.62, 0), 0.62, 1.35, &"tank", 
			basis * Basis(Vector3.FORWARD, PI * 0.5))

		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				_stand(at + Vector3(sx * 0.55, 0, sz * 0.55) + Vector3(1.7, 0, 0), 
					Vector3(0.11, _rng.randf_range(0.3, 0.65), 0.11), &"steel")
		_rubble(at + Vector3(1.0, 0, 0.7), 1.0, _rng.randi_range(4, 8))
	for i in _rng.randi_range(2, 3):
		var s: Variant = _slot(Vector2(1.6, 1.4), _corner(), 0.16)
		if s != null:
			sheet(pick_sheet(), (s as Vector3) + Vector3(0, 0.07, 0), 
				_sq(), _rng.randf_range(-0.1, 0.1))
	for i in _rng.randi_range(1, 3):
		var p: Variant = _slot(Vector2(1.0, 1.0), _corner(), 0.14)
		if p != null:
			_rubble(p, 0.55, _rng.randi_range(2, 4))
	var b: Variant = _slot_for(&"barrel_fallen", _corner(), 0.22)
	if b != null:
		place(&"barrel_fallen", b, _sq())
	var trip: Variant = _slot(Vector2(1.5, 1.5), _corner(), 0.26)
	if trip != null:
		_tripod(trip, _sq())
	_lean_to()








func _lean_to() -> void :
	if _deck == null or _rng.randf() > 0.92:
		return
	var r: = _deck.rect








	var best: = Rect2()
	var best_area: = 0.0
	var best_along: = true
	for f in 4:
		var along_x: bool = f < 2
		var full: float = r.size.y if along_x else r.size.x
		var span: float = r.size.x if along_x else r.size.y
		for depth_frac in [0.62, 0.48, 0.34]:
			var depth: float = minf(full * depth_frac, 5.6)
			if depth < 1.7:
				continue
			var fixed: float
			if along_x:
				fixed = r.position.y if f == 0 else r.end.y - depth
			else:
				fixed = r.position.x if f == 2 else r.end.x - depth
			var lo: = (r.position.x if along_x else r.position.y)
			var hi: = (r.end.x if along_x else r.end.y)
			for trim in 7:
				var keep: float = span * (1.0 - float(trim) * 0.11)
				if keep < 3.4:
					break
				for anchor in 2:
					var a: float = lo if anchor == 0 else hi - keep
					var area: = Rect2(a, fixed, keep, depth) if along_x\
					else Rect2(fixed, a, depth, keep)
					if area.get_area() <= best_area:
						continue
					var clash: = false
					for taken in _deck.taken:
						if taken.intersects(area):
							clash = true
							break
					if not clash:
						best = area
						best_area = area.get_area()
						best_along = along_x
	if best_area < 6.0:
		return
	_sheet_field(best, _deck_y, 0.0 if best_along else PI * 0.5)
	_deck.reserve(best)




func _crate_stack(pull: = Vector2.ZERO) -> void :
	var foot: Vector2 = geom(&"crate")["foot"]
	var wide: = _rng.randi_range(2, 3)
	var deep: = _rng.randi_range(1, 2)
	var at: Variant = _slot(Vector2(foot.x * float(wide) + 0.25, 
		foot.y * float(deep) + 0.25), pull if pull != Vector2.ZERO else _service, 
		0.26)
	if at == null:
		return
	var base: Vector3 = at
	var basis: = Basis(Vector3.UP, _yaw)
	var h: = height(&"crate")
	for ix in wide:
		for iz in deep:
			var u: = (float(ix) - float(wide - 1) * 0.5) * (foot.x + 0.06)
			var v: = (float(iz) - float(deep - 1) * 0.5) * (foot.y + 0.06)
			place(&"crate", base + basis * Vector3(u, 0, v), _sq(4.0))

			if _rng.randf() < 0.45:
				place(&"crate", base + basis * Vector3(u, h, v), _sq(6.0))





func _barrel_line() -> void :
	var r: = _deck.rect
	var along_x: bool = r.size.x >= r.size.y
	var edge: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var n: = _rng.randi_range(3, 6)
	for i in n:
		var t: = (float(i) + 0.5) / float(n)
		var p: Vector3
		if along_x:
			p = Vector3(lerpf(r.position.x + 0.6, r.end.x - 0.6, t), _deck_y, 
				(r.position.y + 0.45) if edge < 0.0 else (r.end.y - 0.45))
		else:
			p = Vector3((r.position.x + 0.45) if edge < 0.0 else (r.end.x - 0.45), 
				_deck_y, lerpf(r.position.y + 0.6, r.end.y - 0.6, t))
		if not _deck.free_at(Vector2(p.x, p.z), Vector2(0.7, 0.7), 0.06):
			continue
		_deck.reserve(Rect2(p.x - 0.4, p.z - 0.4, 0.8, 0.8))
		if _rng.randf() < 0.12:
			place(&"barrel_fallen", p, _sq())
		else:
			place(&"barrel", p, _sq())








func _gantry() -> void :
	if _rng.randf() > 0.75:
		return
	var r: = _deck.rect
	var along_x: bool = r.size.x >= r.size.y
	var run: float = (r.size.x if along_x else r.size.y) * _rng.randf_range(0.5, 0.8)
	var off: float = _rng.randf_range(-0.3, 0.3)
	var mid: = r.get_center() + (Vector2(0, 1) if along_x else Vector2(1, 0))\
	* off * (r.size.y if along_x else r.size.x)
	var dir: = Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)
	var a: = Vector3(mid.x, _deck_y, mid.y) - dir * run * 0.5
	var b: = Vector3(mid.x, _deck_y, mid.y) + dir * run * 0.5
	var h: = _rng.randf_range(0.42, 0.68)
	var legs: = maxi(2, int(run / 2.4))
	for i in legs + 1:
		var p: Vector3 = a.lerp(b, float(i) / float(legs))
		_stand(p, Vector3(0.1, h, 0.1), &"steel")
		_box(p + Vector3(0, h + 0.03, 0), Vector3(0.44, 0.06, 0.44), &"steel", 
			Basis(Vector3.UP, _yaw))
	for k in _rng.randi_range(2, 3):
		var lat: = (float(k) - 0.5) * 0.17
		var side: = Vector3(0, 0, lat) if along_x else Vector3(lat, 0, 0)
		_pipe(a + side + Vector3(0, h + 0.1, 0), b + side + Vector3(0, h + 0.1, 0), 
			_rng.randf_range(0.035, 0.06), &"pipe")
	_run_to_edge(b, 0.045)




func _washing_line() -> void :
	if _rng.randf() > 0.55:
		return
	var a: Variant = _slot(Vector2(0.6, 0.6), _corner(), 0.16)
	if a == null:
		return
	var p: Vector3 = a
	var dir: = Basis(Vector3.UP, _yaw) * Vector3(1, 0, 0)
	var run: = _rng.randf_range(2.4, 4.0)
	var q: Vector3 = p + dir * run
	if not _deck.rect.has_point(Vector2(q.x, q.z)):
		q = p - dir * run
		dir = - dir
	for post in [p, q]:
		_stand(post, Vector3(0.09, 1.55, 0.09), &"galv")
		_box(post + Vector3(0, 1.5, 0), Vector3(0.52, 0.06, 0.06), &"galv", 
			Basis(Vector3.UP, _yaw + PI * 0.5))
	_cable(p + Vector3(0, 1.48, 0), q + Vector3(0, 1.48, 0), &"dark", 0.03)
	var n: = _rng.randi_range(2, 5)
	for i in n:
		var t: = (float(i) + 0.7) / float(n + 1)
		var at: Vector3 = p.lerp(q, t) + Vector3(0, 1.1, 0)
		_box(at, Vector3(0.45, 0.72, 0.03), &"tarp", 
			Basis(Vector3.UP, _yaw + _rng.randf_range(-0.15, 0.15)))




func _clutter(n: int) -> void :









	var bag: Array[StringName] = [&"barrel", &"crate", &"jerrycan", &"bucket", 
		&"gas_bottle", &"trash_can"]
	for group in n:
		var id: StringName = bag[_rng.randi() % bag.size()]
		var foot: Vector2 = geom(id)["foot"]
		var many: = _rng.randi_range(1, 3)


		var at: Variant = _slot(Vector2(foot.x * float(many) + 0.3, 
			foot.y + 0.3), _corner(), 0.2)
		if at == null:
			continue
		var base: Vector3 = at
		var side: = Basis(Vector3.UP, _yaw) * Vector3(1, 0, 0)
		for i in many:
			var u: = (float(i) - float(many - 1) * 0.5) * (foot.x + 0.1)
			place(id, base + side * u
				+ Vector3(_rng.randf_range(-0.05, 0.05), 0.0, 
					_rng.randf_range(-0.05, 0.05)), _sq())
	if _rng.randf() < 0.35:
		var c: Variant = _slot(Vector2(0.9, 0.9), _corner(), 0.14)
		if c != null:
			_cable_coil(c)





func _deck_surface(rect: Rect2, deck_y: float) -> void :


	if _house:
		return



	if _arena != null and bool(_arena.get("is_villages")):
		for i in _rng.randi_range(0, 2):
			_box(Vector3(_rng.randf_range(rect.position.x + 1.4, rect.end.x - 1.4), 
				deck_y + 0.02, 
				_rng.randf_range(rect.position.y + 1.4, rect.end.y - 1.4)), 
				Vector3(_rng.randf_range(1.2, 2.6), 0.04, _rng.randf_range(0.9, 1.8)), 
				&"sand", Basis(Vector3.UP, _rng.randf_range(-0.3, 0.3)))
		return
	var across_x: bool = _rng.randf() < 0.5
	var span: float = rect.size.x if across_x else rect.size.y
	var bands: = maxi(3, int(span / 2.15))
	var c: = rect.get_center()
	for i in range(1, bands):
		var t: = float(i) / float(bands) - 0.5
		var p: = Vector3(c.x, deck_y + 0.022, c.y)
		if across_x:
			p.z += t * rect.size.y
			_box(p, Vector3(rect.size.x - 0.8, 0.04, 0.05), &"dark")
		else:
			p.x += t * rect.size.x
			_box(p, Vector3(0.05, 0.04, rect.size.y - 0.8), &"dark")
	for i in _rng.randi_range(2, 5):
		_box(Vector3(_rng.randf_range(rect.position.x + 1.2, rect.end.x - 1.2), 
			deck_y + 0.032, 
			_rng.randf_range(rect.position.y + 1.2, rect.end.y - 1.2)), 
			Vector3(_rng.randf_range(0.9, 2.1), 0.045, _rng.randf_range(0.7, 1.6)), 
			&"dark", Basis(Vector3.UP, _rng.randf_range(-0.08, 0.08)))






static func _angle(v: Vector3) -> float:
	return atan2(v.x, v.z)










func mount(id: StringName, on_wall: Vector3, normal: Vector3, 
		base_y: float) -> Node3D:
	var spec: Dictionary = CATALOG[id]
	var f: Vector3 = spec.get("face", Vector3(0, 0, 1))
	var foot: Vector2 = geom(id)["foot"]
	var depth: float = absf(f.x) * foot.x + absf(f.z) * foot.y
	var yaw: = _angle(normal) - _angle(f)
	var at: = Vector3(on_wall.x, base_y, on_wall.z) + normal * (depth * 0.5 + 0.02)
	return place(id, at, yaw)













func dress_facade(arena: Node, rect: Rect2, wall_h: float, deck_y: float, 
		openings: PackedVector3Array, seed_v: int, drops: Array, 
		cover_mat: Material) -> Array:
	_arena = arena
	_rng.seed = seed_v ^ 40503
	_fade = false
	_fixed = []
	_make_mats()

	for d in drops:
		_drop_run(rect, d, deck_y, openings)

	_ground_props(rect, openings, cover_mat)
	_wall_fittings(rect, wall_h, openings)
	return _fixed






func dress_country_facade(arena: Node, rect: Rect2, 
		openings: PackedVector3Array, seed_v: int) -> Array:
	_arena = arena
	_rng.seed = seed_v ^ 4886995
	_fade = false
	_fixed = []
	_collide = false
	_deck_y = 0.0
	_make_mats()
	_country_woodpile(rect, openings)
	_country_small_clutter(rect, openings)
	return _fixed



func _country_wall_spot(rect: Rect2, openings: PackedVector3Array, 
		clearance: float, push: = 0.44, reach: = 0.45) -> Dictionary:
	for unused in 16:
		var f: = _rng.randi_range(0, 3)
		var n: Vector3 = [Vector3(0, 0, -1), Vector3(0, 0, 1), 
			Vector3(-1, 0, 0), Vector3(1, 0, 0)][f]
		var along: = Vector3(n.z, 0, - n.x)
		var length: float = rect.size.x if absf(n.z) > 0.5 else rect.size.y
		var wall: = Vector3(rect.get_center().x + n.x * rect.size.x * 0.5, 
			0.0, rect.get_center().y + n.z * rect.size.y * 0.5)
		var u: = _rng.randf_range( - length * 0.34, length * 0.34)
		var at: = wall + along * u + n * push
		if not _clear_of(at, openings, clearance):
			continue
		if _in_wing(at, along, reach):
			continue
		return {"at": at, "n": n, "along": along}
	return {}



func _in_wing(at: Vector3, along: Vector3, reach: float) -> bool:
	for w in keep_off:
		var g: = w.grow(0.35)
		for k in 5:
			var p: = at + along * (reach * (float(k) - 2.0) * 0.5)
			if g.has_point(Vector2(p.x, p.z)):
				return true
	return false


func _country_woodpile(rect: Rect2, openings: PackedVector3Array) -> void :
	var spot: = _country_wall_spot(rect, openings, 2.15, 0.44, 1.3)
	if spot.is_empty():
		return
	var at: Vector3 = spot.at
	var n: Vector3 = spot.n
	var along: Vector3 = spot.along
	var length: = _rng.randf_range(1.65, 2.35)

	for side in [-1.0, 1.0]:
		_stand(at + along * (side * (length * 0.5 + 0.09)) - n * 0.04, 
			Vector3(0.11, 1.02, 0.11), &"wood_dark")
	for row in 4:
		var count: = 4 - row
		for k in count:
			var across: = (float(k) - float(count - 1) * 0.5) * 0.24
			var centre: = at + n * across + Vector3.UP * (0.13 + float(row) * 0.22)
			var l: = length * _rng.randf_range(0.82, 1.0)
			_pipe(centre - along * (l * 0.5), centre + along * (l * 0.5), 
				_rng.randf_range(0.085, 0.12), &"wood")
	if _winter():
		for k in 3:
			var cap_at: = at + along * ((float(k) - 1.0) * length * 0.27)\
			+ Vector3.UP * (0.94 + _rng.randf_range(-0.04, 0.05))
			_box(cap_at, Vector3(length * 0.3, 0.08, 
				0.34 + _rng.randf_range(-0.06, 0.08)), &"snow_detail", 
				Basis(Vector3.UP, _angle(n)))


func _country_small_clutter(rect: Rect2, openings: PackedVector3Array) -> void :
	var bag: Array[StringName] = [&"barrel", &"crate", &"bucket", &"jerrycan"]
	for unused in _rng.randi_range(2, 4):
		var spot: = _country_wall_spot(rect, openings, 1.45, 
			_rng.randf_range(0.42, 0.66))
		if spot.is_empty():
			continue
		var id: StringName = bag[_rng.randi() % bag.size()]
		place(id, spot.at, _sq())


	if _rng.randf() < 0.72:
		var fence: = _country_wall_spot(rect, openings, 2.3, 1.05, 1.45)
		if not fence.is_empty():
			var base: Vector3 = fence.at
			var along: Vector3 = fence.along
			var run: = _rng.randf_range(1.8, 2.8)
			for k in 4:
				var p: = base + along * lerpf( - run * 0.5, run * 0.5, 
					float(k) / 3.0)
				_stand(p, Vector3(0.1, _rng.randf_range(0.72, 1.08), 0.1), 
					&"wood_dark")
			for y in [0.32, 0.63]:
				_pipe(base - along * run * 0.5 + Vector3.UP * y, 
					base + along * run * 0.5 + Vector3.UP * (y + _rng.randf_range(-0.07, 0.07)), 
					0.045, &"wood")


const CLEAR: = 2.35


func _clear_of(p: Vector3, openings: PackedVector3Array, r: = CLEAR) -> bool:
	for o in openings:
		if Vector2(p.x - o.x, p.z - o.z).length() < r:
			return false
	return true



static func _face_normal(rect: Rect2, p: Vector3) -> Vector3:
	var c: = rect.get_center()
	var dx: = (p.x - c.x) / maxf(rect.size.x * 0.5, 0.001)
	var dz: = (p.z - c.y) / maxf(rect.size.y * 0.5, 0.001)
	if absf(dx) >= absf(dz):
		return Vector3(signf(dx), 0, 0)
	return Vector3(0, 0, signf(dz))








func _drop_run(rect: Rect2, drop: Vector3, deck_y: float, 
		openings: PackedVector3Array) -> void :
	var n: = _face_normal(rect, drop)

	var wall: = Vector3(
		rect.get_center().x + n.x * rect.size.x * 0.5, 
		0.0, rect.get_center().y + n.z * rect.size.y * 0.5)
	var along: = Vector3(n.z, 0, - n.x)
	var u: float = (drop.x - wall.x) * along.x + (drop.z - wall.z) * along.z
	u = clampf(u, - (absf(along.x) * rect.size.x + absf(along.z) * rect.size.y) * 0.5 + 0.8, 
		(absf(along.x) * rect.size.x + absf(along.z) * rect.size.y) * 0.5 - 0.8)
	var face: = wall + along * u + n * 0.16

	var box_h: = _rng.randf_range(1.1, 1.7)
	_conduit(PackedVector3Array([
		Vector3(face.x, deck_y + 0.1, face.z), 
		Vector3(face.x, box_h + 0.28, face.z)]), 0.05, &"pipe")

	var clips: = maxi(2, int((deck_y - box_h) / 0.95))
	for i in clips:
		var y: = lerpf(box_h + 0.5, deck_y - 0.25, (float(i) + 0.5) / float(clips))
		_box(Vector3(face.x, y, face.z) - n * 0.08, Vector3(0.16, 0.05, 0.16), 
			&"steel", Basis(Vector3.UP, _angle(n)))

	if not _clear_of(face, openings, 1.5):
		return
	var id: StringName = &"cabinet_mid" if _rng.randf() < 0.55 else &"cabinet_small"
	mount(id, wall + along * u, n, box_h - height(id))
	if _rng.randf() < 0.45:
		mount(&"cabinet_small", wall + along * (u + _rng.randf_range(0.7, 1.1)), n, 
			box_h - height(&"cabinet_small") + _rng.randf_range(-0.2, 0.15))






func _wall_fittings(rect: Rect2, wall_h: float, 
		openings: PackedVector3Array) -> void :
	for f in 4:
		if _rng.randf() < 0.24:
			continue
		var n: Vector3 = [Vector3(0, 0, -1), Vector3(0, 0, 1), 
			Vector3(-1, 0, 0), Vector3(1, 0, 0)][f]
		var along: = Vector3(n.z, 0, - n.x)
		var length: float = rect.size.x if absf(n.z) > 0.5 else rect.size.y
		var wall: = Vector3(
			rect.get_center().x + n.x * rect.size.x * 0.5, 0.0, 
			rect.get_center().y + n.z * rect.size.y * 0.5)
		for i in _rng.randi_range(2, 4):
			var u: = _rng.randf_range( - length * 0.42, length * 0.42)
			var at: = wall + along * u
			if not _clear_of(at, openings, 1.35):
				continue
			match _rng.randi_range(0, 3):
				0:
					mount(&"vent", at, n, _rng.randf_range(2.05, wall_h - 0.75))
				1:
					var id: StringName = &"ac_split" if _rng.randf() < 0.5\
					else &"ac_split_b"
					var y: = _rng.randf_range(1.75, wall_h - 1.05)
					mount(id, at, n, y)

					_box(at + n * 0.22 + Vector3(0, y - 0.06, 0), 
						Vector3(0.55, 0.06, 0.34), &"steel", 
						Basis(Vector3.UP, _angle(n)))
					_conduit(PackedVector3Array([
						at + n * 0.14 + Vector3(0, y + 0.1, 0), 
						at + n * 0.14 + Vector3(0, y - 0.45, 0), 
						at + n * 0.14 + along * 0.32 + Vector3(0, y - 0.45, 0)]), 
						0.035, &"pipe")
				2:
					mount(&"cabinet_small", at, n, _rng.randf_range(0.9, 1.5))
				_:

					_conduit(PackedVector3Array([
						at + n * 0.14 + Vector3(0, wall_h - 0.1, 0), 
						at + n * 0.14 + Vector3(0, 0.32, 0), 
						at + n * 0.3 + Vector3(0, 0.16, 0)]), 0.062, &"pipe")
					_stand(at + n * 0.34, Vector3(0.5, 0.09, 0.4), &"conc", 
						Basis(Vector3.UP, _angle(n)))











func _ground_props(rect: Rect2, openings: PackedVector3Array, 
		cover_mat: Material) -> void :
	var placed: Array[Rect2] = []
	var try_spot: = func(size: Vector2, gap: float) -> Dictionary:
		for attempt in 10:
			var f: = _rng.randi_range(0, 3)
			var n: Vector3 = [Vector3(0, 0, -1), Vector3(0, 0, 1), 
				Vector3(-1, 0, 0), Vector3(1, 0, 0)][f]
			var along: = Vector3(n.z, 0, - n.x)
			var length: float = rect.size.x if absf(n.z) > 0.5 else rect.size.y
			var out: float = (rect.size.y if absf(n.z) > 0.5 else rect.size.x) * 0.5
			var u: = _rng.randf_range( - length * 0.4, length * 0.4)
			var depth: float = absf(n.x) * size.x + absf(n.z) * size.y
			var at: = Vector3(rect.get_center().x, 0.0, rect.get_center().y)\
			+ n * (out + depth * 0.5 + gap) + along * u
			if not _clear_of(at, openings):
				continue
			var fp: = Vector2(size.x, size.y) if absf(n.z) > 0.5\
			else Vector2(size.y, size.x)
			var r: = Rect2(at.x - fp.x * 0.5, at.z - fp.y * 0.5, fp.x, fp.y)
			var hit: = false
			for p in placed:
				if p.grow(0.35).intersects(r):
					hit = true
					break
			if hit:
				continue





			if not _arena.ground_free(r.grow(0.25), 0.3, false):
				continue
			return {"at": at, "n": n, "rect": r}
		return {}



	if _rng.randf() < 0.68:
		var g: Vector2 = geom(&"dumpster")["foot"]
		var spot: Dictionary = try_spot.call(g, 0.28)
		if not spot.is_empty():
			var at: Vector3 = spot["at"]
			var n: Vector3 = spot["n"]
			place(&"dumpster", at, _angle(n) + _rng.randf_range(-0.12, 0.12))
			_cover(at, CATALOG[&"dumpster"]["cover"], n, cover_mat)
			placed.append(spot["rect"])
			_arena.reserve((spot["rect"] as Rect2).grow(0.2))

	var bag: Array[StringName] = [&"barrel", &"crate", &"trash_can", 
		&"gas_bottle", &"barrel_fallen", &"jerrycan", &"cabinet_tall"]
	for i in _rng.randi_range(2, 5):
		var id: StringName = bag[_rng.randi() % bag.size()]
		var foot: Vector2 = geom(id)["foot"]
		var spot2: Dictionary = try_spot.call(foot, 0.16)
		if spot2.is_empty():
			continue
		var at2: Vector3 = spot2["at"]
		var n2: Vector3 = spot2["n"]
		var yaw: float = _angle(n2) if id == &"cabinet_tall"\
		else _sq()
		place(id, at2, yaw)
		placed.append(spot2["rect"])
		var spec: Dictionary = CATALOG[id]
		if spec.has("cover"):
			_cover(at2, spec["cover"], n2, cover_mat)


			_arena.reserve((spot2["rect"] as Rect2).grow(0.2))

		if id == &"barrel" and _rng.randf() < 0.55:
			var side: = Vector3(n2.z, 0, - n2.x) * _rng.randf_range(0.62, 0.78)
			place(&"barrel", at2 + side, _sq())








func _cover(at: Vector3, size: Vector3, n: Vector3, mat: Material) -> void :
	var s: = size if absf(n.z) > 0.5 else Vector3(size.z, size.y, size.x)
	_arena.add_box(Vector3(at.x, 0.0, at.z), s, mat, {"dress": false})













func dress_deck(arena: Node, rect: Rect2, deck_y: float, seed_v: int, 
		blocked: Array[Rect2]) -> void :
	_arena = arena
	_rng.seed = seed_v ^ 11037
	_out = []
	_fixed = []
	_drops = []
	_fade = false
	_collide = true
	_deck_y = deck_y
	_make_mats()

	var usable: = rect.grow(-0.6)
	if usable.size.x < 2.0 or usable.size.y < 2.0:
		_collide = false
		return
	_deck = Deck.new(usable, _rng)
	for b in blocked:
		_deck.reserve(b)

	_deck.reserve(Rect2(usable.get_center() - usable.size * 0.22, 
		usable.size * 0.44))
	_yaw = float(_rng.randi_range(0, 3)) * PI * 0.5





	if not old_roof_clutter:
		var side: = Basis(Vector3.UP, _yaw) * Vector3(1, 0, 0)
		for g in 2:
			var gid: StringName = [&"barrel", &"crate"][_rng.randi() % 2]
			var foot: Vector2 = geom(gid)["foot"]
			var many: = _rng.randi_range(2, 3)
			var at: Variant = _slot(Vector2(foot.x * float(many) + 0.3, foot.y + 0.3), _corner(), 0.2)
			if at == null:
				continue
			for i in many:
				var u: = (float(i) - float(many - 1) * 0.5) * (foot.x + 0.1)
				place(gid, (at as Vector3) + side * u, _sq())
		_collide = false
		return
	var bag: Array[StringName] = [&"barrel", &"crate", &"barrel_fallen", 
		&"gas_bottle", &"jerrycan", &"bucket"]
	for i in _rng.randi_range(3, 6):
		var id: StringName = bag[_rng.randi() % bag.size()]
		var at: Variant = _slot_for(id, _corner(), 0.22)
		if at != null:
			place(id, at, _sq())
	for i in _rng.randi_range(1, 3):
		var s: Variant = _slot(Vector2(1.5, 1.3), _corner(), 0.18)
		if s != null:
			_collide = false
			sheet(pick_sheet(), (s as Vector3) + Vector3(0, 0.06, 0), 
				_sq(), _rng.randf_range(-0.08, 0.08))
			_collide = true
	if _rng.randf() < 0.45:
		var t: Variant = _slot(Vector2(2.5, 2.2), _corner(), 0.3)
		if t != null:
			_collide = false
			_tarp(t, _yaw + _jitter())
			_collide = true
	_collide = false
