class_name IndTiles
extends RefCounted














const DIR: = "res://Assets/Industrial/"

const ROW_W: = 1024
const ROWS: = 256

const LAYERS_MAX: = 32

static var _info: = {}
static var _loaded: = false

const PROPS: = "res://Assets/Industrial/props/"
static var _props: = {}
static var _prop_arrays: = {}
static var _mats: = {}
static var _image: Image = null
static var _tex: ImageTexture = null
static var _rows: = 0
static var _dirty: = false

static var kills: = 0


static func _load() -> void :
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(DIR + "ind_tiles.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "ind_tiles.json"))
		if parsed is Dictionary:
			_info = (parsed as Dictionary).get("layers", {})
	if FileAccess.file_exists(PROPS + "props.json") and ResourceLoader.exists(PROPS + "ind_props_albedo.png"):
		var book: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROPS + "props.json"))
		if book is Dictionary:
			_props = book



static func ready() -> bool:
	_load()
	return not _info.is_empty() and ResourceLoader.exists(DIR + "ind_tiles_albedo.png")\
	and ResourceLoader.exists(DIR + "ind_tiles_normal.png")



static func layer(name: String) -> int:
	_load()
	var e: Variant = _info.get(name)
	return int((e as Dictionary).get("layer", 0)) if e is Dictionary else 0



static func has(name: String) -> bool:
	_load()
	return _info.has(name)



static func size(name: String) -> Vector2:
	_load()
	var e: Variant = _info.get(name)
	if e is Dictionary:
		var m: Array = (e as Dictionary).get("metres", [3.0, 3.0])
		return Vector2(float(m[0]), float(m[1]))
	return Vector2(3.0, 3.0)



static func has_prop(name: String) -> bool:
	_load()
	return _props.has(name)



static func prop_size(name: String) -> Vector3:
	_load()
	var e: Variant = _props.get(name)
	if e is Dictionary:
		var z: Array = (e as Dictionary).get("size", [0.0, 0.0, 0.0])
		return Vector3(float(z[0]), float(z[1]), float(z[2]))
	return Vector3.ZERO



static func prop_layer(name: String) -> int:
	_load()
	var e: Variant = _props.get(name)
	return int((e as Dictionary).get("layer", 0)) if e is Dictionary else 0



static func prop_arrays(name: String) -> Array:
	_load()
	if _prop_arrays.has(name):
		return _prop_arrays[name]
	var out: Array = []
	if _props.has(name) and ResourceLoader.exists(PROPS + name + ".res"):
		var mesh: = load(PROPS + name + ".res") as ArrayMesh
		if mesh != null and mesh.get_surface_count() > 0:
			out = MeshRead.arrays(mesh, 0)
	_prop_arrays[name] = out
	return out



static func reset() -> void :
	_rows = 0
	if _image != null:
		_image.fill(Color(0.0, 0.0, 0.0))
		_dirty = true
		flush()



static func take_row() -> int:
	_ensure()
	var r: = _rows
	_rows = mini(_rows + 1, ROWS - 1)
	return r


static func _ensure() -> void :
	if _image == null:
		_image = Image.create(ROW_W, ROWS, false, Image.FORMAT_R8)
		_image.fill(Color(0.0, 0.0, 0.0))
		_tex = ImageTexture.create_from_image(_image)
		for m: ShaderMaterial in _mats.values():
			m.set_shader_parameter("piece_state", _tex)



static func state() -> ImageTexture:
	_ensure()
	return _tex



static func hurt(row: int, pid: int, amount: float) -> void :
	if pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return
	_ensure()
	_image.set_pixel(pid, row, Color(clampf(amount, 0.0, 1.0) * 254.0 / 255.0, 0.0, 0.0))
	_touch()



static func kill(row: int, pid: int) -> void :
	if pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return
	_ensure()
	_image.set_pixel(pid, row, Color(1.0, 0.0, 0.0))
	kills += 1
	_touch()


static func _touch() -> void :
	if _dirty:
		return
	_dirty = true

	var loop: = Engine.get_main_loop()
	if loop is SceneTree:
		(loop as SceneTree).process_frame.connect(flush, CONNECT_ONE_SHOT)
	else:
		flush()


static func flush() -> void :
	if not _dirty or _tex == null:
		_dirty = false
		return
	_dirty = false
	_tex.update(_image)



static func material(style_v: int) -> ShaderMaterial:
	if _mats.has(style_v):
		return _mats[style_v]
	_ensure()
	var m: = ShaderMaterial.new()
	m.shader = load("res://shaders/ind_hall.gdshader")

	m.set_shader_parameter("tiles", load(DIR + "ind_tiles_albedo.png") as TextureLayered)
	m.set_shader_parameter("tiles_n", load(DIR + "ind_tiles_normal.png") as TextureLayered)
	m.set_shader_parameter("piece_state", _tex)
	if ResourceLoader.exists(PROPS + "ind_props_albedo.png"):
		m.set_shader_parameter("props", load(PROPS + "ind_props_albedo.png") as TextureLayered)


	var ribs: = PackedFloat32Array()
	var phase: = PackedFloat32Array()
	var tin: = PackedFloat32Array()
	var metres: = PackedVector2Array()
	ribs.resize(LAYERS_MAX)
	phase.resize(LAYERS_MAX)
	tin.resize(LAYERS_MAX)
	metres.resize(LAYERS_MAX)
	for k in LAYERS_MAX:
		metres[k] = Vector2(3.0, 3.0)
	for nm: String in _info:
		var e: Dictionary = _info[nm]
		var li: = int(e.get("layer", -1))
		if li < 0 or li >= LAYERS_MAX:
			continue
		ribs[li] = float(e.get("ribs", 0.0))
		phase[li] = float(e.get("phase", 0.0))

		var tv: Variant = e.get("tin", 0.0)
		tin[li] = (4.0 if bool(tv) else 0.0) if tv is bool else float(tv)
		var mm: Array = e.get("metres", [3.0, 3.0])
		metres[li] = Vector2(float(mm[0]), float(mm[1]))
	m.set_shader_parameter("tile_ribs", ribs)
	m.set_shader_parameter("tile_phase", phase)
	m.set_shader_parameter("tile_tin", tin)
	m.set_shader_parameter("tile_m", metres)

	m.set_shader_parameter("tall_layer", layer("window_tall"))
	var st: = 0
	match style_v:
		MatchConfig.Style.DESERT:
			st = 1
		MatchConfig.Style.SNOW:
			st = 2
	m.set_shader_parameter("style", st)
	m.set_shader_parameter("snow_lie", 0.85 if st == 2 else 0.0)

	m.set_shader_parameter("roof_snow", 0.46 if st == 2 else 0.0)
	m.set_shader_parameter("roof_snow_flat", 0.74 if st == 2 else 0.0)
	m.set_shader_parameter("dust", 0.55 if st == 1 else 0.0)
	_mats[style_v] = m
	return m
