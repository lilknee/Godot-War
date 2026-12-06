class_name ParlTiles
extends RefCounted














const DIR: = "res://Assets/Buildings/Parliament/"

const ROW_W: = 2048
const ROWS: = 8

const LAYERS_MAX: = 16

static var _info: = {}
static var _loaded: = false
static var _mats: = {}
static var _image: Image = null
static var _tex: ImageTexture = null
static var _rows: = 0
static var _dirty: = false

static var _fall_image: Image = null
static var _fall_tex: ImageTexture = null
static var _fall_dirty: = false



static var _clock: = 0.0
static var _clock_frame: = -1

const FALLING: = 248

const GONE: = 252

static var kills: = 0



const CELLS_W: = 4096
const CELLS: = 16384
static var _cell_image: Image = null
static var _cell_tex: ImageTexture = null
static var _cell_dirty: = false



const FLOOR_W: = 96
const FLOOR_D: = 48
const FLOOR_X0: = -48.0
const FLOOR_Z0: = -30.0
const PODIUM: = 65535
const STAIR: = 65534
static var _floor_image: Image = null
static var _floor_tex: ImageTexture = null


static func _load() -> void :
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(DIR + "parl_tiles.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "parl_tiles.json"))
		if parsed is Dictionary:
			_info = (parsed as Dictionary).get("layers", {})



static func ready() -> bool:
	_load()
	return not _info.is_empty() and ResourceLoader.exists(DIR + "parl_tiles_albedo.png")\
	and ResourceLoader.exists(DIR + "parl_tiles_normal.png")



static func layer(name: String) -> int:
	_load()
	var e: Variant = _info.get(name)
	return int((e as Dictionary).get("layer", 0)) if e is Dictionary else 0



static func reset() -> void :
	_rows = 0
	if _image != null:
		_image.fill(Color(0.0, 0.0, 0.0))
		_fall_image.fill(Color(0.0, 0.0, 0.0, 0.0))
		_cell_image.fill(Color(0.0, 0.0, 0.0, 0.0))
		_floor_image.fill(Color(0.0, 0.0, 0.0))
		_dirty = true
		_fall_dirty = true
		_cell_dirty = true
		_floor_tex.update(_floor_image)
		flush()



static func take_row() -> int:
	_ensure()
	var r: = _rows
	_rows = mini(_rows + 1, ROWS - 1)

	for x in ROW_W:
		_image.set_pixel(x, r, Color(0.0, 0.0, 0.0))
	_touch()
	return r


static func _ensure() -> void :
	if _image == null:
		_image = Image.create(ROW_W, ROWS, false, Image.FORMAT_R8)
		_image.fill(Color(0.0, 0.0, 0.0))
		_tex = ImageTexture.create_from_image(_image)
		_fall_image = Image.create(ROW_W, ROWS, false, Image.FORMAT_RGBAF)
		_fall_image.fill(Color(0.0, 0.0, 0.0, 0.0))
		_fall_tex = ImageTexture.create_from_image(_fall_image)
		_cell_image = Image.create(CELLS_W, ROWS * 8, false, Image.FORMAT_RGBAF)
		_cell_image.fill(Color(0.0, 0.0, 0.0, 0.0))
		_cell_tex = ImageTexture.create_from_image(_cell_image)
		_floor_image = Image.create(FLOOR_W, FLOOR_D * ROWS, false, Image.FORMAT_RG8)
		_floor_image.fill(Color(0.0, 0.0, 0.0))
		_floor_tex = ImageTexture.create_from_image(_floor_image)
		for m: ShaderMaterial in _mats.values():
			m.set_shader_parameter("piece_state", _tex)
			m.set_shader_parameter("piece_fall", _fall_tex)
			m.set_shader_parameter("piece_cells", _cell_tex)
			m.set_shader_parameter("floor_map", _floor_tex)



static func state() -> ImageTexture:
	_ensure()
	return _tex



static func hurt(row: int, pid: int, amount: float) -> void :
	if pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return
	_ensure()

	_image.set_pixel(pid, row, Color(clampf(amount, 0.0, 1.0) * 240.0 / 255.0, 0.0, 0.0))
	_touch()



static func kill(row: int, pid: int) -> void :
	if pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return
	_ensure()
	_image.set_pixel(pid, row, Color(1.0, 0.0, 0.0))
	kills += 1
	_touch()



static func vanish(row: int, pid: int) -> void :
	if pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return
	_ensure()
	_image.set_pixel(pid, row, Color(float(GONE) / 255.0, 0.0, 0.0))
	_touch()




static func byte(row: int, pid: int) -> int:
	if _image == null or pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return 0
	return roundi(_image.get_pixel(pid, row).r * 255.0)



static func now() -> float:
	return _clock



static func advance(delta: float) -> void :
	var f: = Engine.get_process_frames()
	if f == _clock_frame:
		return
	_clock_frame = f
	_clock += delta




static func fall(row: int, pid: int, t0: float, angle: float, how: int, drop: float) -> void :
	if pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return
	_ensure()


	_fall_image.set_pixel(pid, row, Color(t0, angle, float(how + 4), drop))
	_image.set_pixel(pid, row, Color(float(FALLING) / 255.0, 0.0, 0.0))
	_fall_dirty = true
	_touch()




static func warn(row: int, pid: int, t0: float) -> void :
	if pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return
	_ensure()
	_fall_image.set_pixel(pid, row, Color(t0, 0.0, 0.5, 0.0))
	_fall_dirty = true
	_touch()




static func set_cell(row: int, n: int, mid: Vector3, lift: float, plate: Vector3) -> void :
	if n < 0 or n >= CELLS or row < 0 or row >= ROWS:
		return
	_ensure()
	var x: = n % CELLS_W
	var y: = row * 8 + n / CELLS_W
	_cell_image.set_pixel(x, y, Color(mid.x, mid.y, mid.z, lift))
	_cell_image.set_pixel(x, y + 4, Color(plate.x, plate.y, plate.z, 0.0))
	_cell_dirty = true
	_touch()




static func set_floor(row: int, cells: PackedInt32Array) -> void :
	if row < 0 or row >= ROWS or cells.size() < FLOOR_W * FLOOR_D:
		return
	_ensure()
	for z in FLOOR_D:
		for x in FLOOR_W:
			var v: = cells[z * FLOOR_W + x]
			_floor_image.set_pixel(x, row * FLOOR_D + z, Color(float(v & 255) / 255.0, float((v >> 8) & 255) / 255.0, 0.0))
	_floor_tex.update(_floor_image)



static func is_down(row: int, pid: int) -> bool:
	if _image == null or pid <= 0 or pid >= ROW_W or row < 0 or row >= ROWS:
		return false
	return _image.get_pixel(pid, row).r > 0.995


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
	if _fall_dirty and _fall_tex != null:
		_fall_dirty = false
		_fall_tex.update(_fall_image)
	if _cell_dirty and _cell_tex != null:
		_cell_dirty = false
		_cell_tex.update(_cell_image)



static func material(style_v: int) -> ShaderMaterial:
	if _mats.has(style_v):
		return _mats[style_v]
	_load()
	_ensure()
	var m: = ShaderMaterial.new()
	m.shader = load("res://shaders/parliament.gdshader")

	m.set_shader_parameter("tiles", load(DIR + "parl_tiles_albedo.png") as TextureLayered)
	m.set_shader_parameter("tiles_n", load(DIR + "parl_tiles_normal.png") as TextureLayered)
	m.set_shader_parameter("piece_state", _tex)
	m.set_shader_parameter("piece_fall", _fall_tex)
	m.set_shader_parameter("piece_cells", _cell_tex)
	m.set_shader_parameter("floor_map", _floor_tex)

	var metres: = PackedVector2Array()
	metres.resize(LAYERS_MAX)
	for k in LAYERS_MAX:
		metres[k] = Vector2(2.0, 2.0)
	for nm: String in _info:
		var e: Dictionary = _info[nm]
		var li: = int(e.get("layer", -1))
		if li < 0 or li >= LAYERS_MAX:
			continue
		var mm: Array = e.get("metres", [2.0, 2.0])
		metres[li] = Vector2(float(mm[0]), float(mm[1]))
	m.set_shader_parameter("tile_m", metres)
	var st: = 0
	match style_v:
		MatchConfig.Style.DESERT:
			st = 1
		MatchConfig.Style.SNOW:
			st = 2
	m.set_shader_parameter("style", st)
	m.set_shader_parameter("snow_lie", 0.85 if st == 2 else 0.0)
	m.set_shader_parameter("roof_snow", 0.5 if st == 2 else 0.0)
	m.set_shader_parameter("dust", 0.55 if st == 1 else 0.0)

	m.set_shader_parameter("court_new", 0.0 if UserArgs.args.has("--oldparlcourt") else 1.0)

	for arg: String in UserArgs.args:
		if arg == "--parllook=clean":
			m.set_shader_parameter("stone_contrast", 0.5)
			m.set_shader_parameter("stone_tint", Color(1.08, 1.06, 1.02))
			m.set_shader_parameter("grime", 0.35)
			m.set_shader_parameter("streaks", 0.3)
		elif arg == "--parllook=sooty":
			m.set_shader_parameter("stone_contrast", 0.75)
			m.set_shader_parameter("stone_tint", Color(0.8, 0.8, 0.82))
			m.set_shader_parameter("grime", 0.9)
			m.set_shader_parameter("streaks", 0.85)
	_mats[style_v] = m
	return m
