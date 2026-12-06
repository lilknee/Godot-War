class_name CraterField
extends RefCounted













































































const FIELD_N: = 512




const Q_MAX: = 1.6




const R_MAX: = 26.0




const R_MIN: = 0.9






const FLUSH_INTERVAL: = 1.0 / 8.0













const CELL_M: = 8.0
const CELLS_MAX: = 256
const LIST_W: = 256
const CELL_MAX: = 24
static var old_exact: bool = UserArgs.args.has("--oldcraters")


static var old_edge: bool = UserArgs.args.has("--oldcrateredge")
var exact: = false
var _cells: = 64
var _list_img: Image
var _list_tex: ImageTexture
var _off: = PackedInt32Array()
var _room: = PackedByteArray()
var _cnt: = PackedByteArray()
var _top: = 0

var texture: ImageTexture
var half: = 21.0


var count: = 0

var _img: Image





var _q: PackedFloat32Array = PackedFloat32Array()
var _cell: = 1.0
var _dirty: = false
var _flush_t: = 0.0




var _pending: Array[Array] = []



var _mats: Array[ShaderMaterial] = []
var _live: = false



static var record: = false
var stamps: = PackedFloat32Array()


func setup(half_extent: float) -> void :
	half = maxf(half_extent, 1.0)
	exact = not old_exact and RenderingServer.get_current_rendering_method() != "gl_compatibility"
	if exact:
		_cells = clampi(ceili(half * 2.0 / CELL_M), 16, CELLS_MAX)
		_cell = half * 2.0 / float(_cells)
		_img = Image.create(_cells, _cells, false, Image.FORMAT_RGBA8)
		_list_img = Image.create(LIST_W, LIST_W, false, Image.FORMAT_RGBAH)
		_off = PackedInt32Array()
		_off.resize(_cells * _cells)
		_room = PackedByteArray()
		_room.resize(_cells * _cells)
		_cnt = PackedByteArray()
		_cnt.resize(_cells * _cells)
		_top = 0
		texture = ImageTexture.create_from_image(_img)
		_list_tex = ImageTexture.create_from_image(_list_img)
		_live = false
		_dirty = false
		_flush_t = 0.0
		_pending.clear()
		count = 0
		return
	_cell = half * 2.0 / float(FIELD_N)
	_img = Image.create(FIELD_N, FIELD_N, false, Image.FORMAT_RGBA8)



	_img.fill(Color(1.0, 0.0, 0.0, 0.0))
	_q = PackedFloat32Array()
	_q.resize(FIELD_N * FIELD_N)
	_q.fill(Q_MAX)
	texture = ImageTexture.create_from_image(_img)
	_live = false
	_dirty = false
	_flush_t = 0.0
	_pending.clear()
	count = 0









func apply_to(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	if exact:
		mat.set_shader_parameter("crater_cells", texture)
		mat.set_shader_parameter("crater_list", _list_tex)
		mat.set_shader_parameter("crater_cell_n", float(_cells))
		mat.set_shader_parameter("crater_exact", 1.0)
		mat.set_shader_parameter("crater_plate", _plates())
		mat.set_shader_parameter("crater_relief_plate", _relief())

		if _relief() == null:
			mat.set_shader_parameter("crater_plate_depth", 0.0)
	else:
		mat.set_shader_parameter("crater_map", texture)
	mat.set_shader_parameter("crater_half", half)
	mat.set_shader_parameter("crater_q_max", Q_MAX)
	mat.set_shader_parameter("crater_radius_max", R_MAX)
	mat.set_shader_parameter("crater_px", float(FIELD_N))
	mat.set_shader_parameter("crater_active", 1.0 if _live else 0.0)


	if UserArgs.args.has("--nocraterlift"):
		mat.set_shader_parameter("crater_lighten", 1.0)
	mat.set_shader_parameter("crater_close", maxf(_close, 0.0))
	if not _mats.has(mat):
		_mats.append(mat)







const CLOSE_FROM: = 26.0
const CLOSE_TO: = 10.0
var _close: = -1.0


func set_view_span(span: float) -> void :
	var c: = 0.0 if UserArgs.args.has("--nocratersoft")\
	else clampf((CLOSE_FROM - span) / (CLOSE_FROM - CLOSE_TO), 0.0, 1.0)
	c = c * c * (3.0 - 2.0 * c)
	if absf(c - _close) < 0.005:
		return
	_close = c
	for m in _mats:
		m.set_shader_parameter("crater_close", c)












func stamp(at: Vector3, radius: float, develop: = 1.0) -> void :
	if _img == null:
		return
	var r: = clampf(radius, R_MIN, R_MAX)
	var seed_v: = randf()
	var dev: = clampf(develop, 0.0, 1.0)
	var reach: = r * Q_MAX





	reach = maxf(reach, _cell * 0.71)





	var off: = maxf(absf(at.x), absf(at.z)) - half
	if off > reach:
		return
	var on_map: = off <= 0.0
	if record:
		stamps.append_array(PackedFloat32Array([at.x, at.z, r, dev]))
	if exact:


		_list(at, r, dev, fposmod(sin(at.x * 12.9898 + at.z * 78.233) * 43758.5453, 1.0))
		count += 1
		_dirty = true
		return

	var i0: = _cell_i(at.x - reach)
	var i1: = _cell_i(at.x + reach)
	var j0: = _cell_i(at.z - reach)
	var j1: = _cell_i(at.z + reach)
	var rgba: = Color(0.0, r / R_MAX, dev, seed_v)

	for j in range(j0, j1 + 1):
		var wz: = - half + (j + 0.5) * _cell
		for i in range(i0, i1 + 1):
			var wx: = - half + (i + 0.5) * _cell
			var d: = Vector2(wx - at.x, wz - at.z).length()
			var q: = d / r
			if q >= Q_MAX:
				continue
			var k: = j * FIELD_N + i
			if q >= _q[k]:
				continue
			_q[k] = q
			rgba.r = q / Q_MAX
			_img.set_pixel(i, j, rgba)





	var ci: = _cell_i(at.x)
	var cj: = _cell_i(at.z)
	var ck: = cj * FIELD_N + ci
	if on_map and _q[ck] > 0.0:
		_q[ck] = 0.0
		rgba.r = 0.0
		_img.set_pixel(ci, cj, rgba)

	count += 1
	_dirty = true





func _list(at: Vector3, r: float, dev: float, seed_v: float) -> void :

	var reach: = r * Q_MAX + 0.6
	var i0: = clampi(int((at.x - reach + half) / _cell), 0, _cells - 1)
	var i1: = clampi(int((at.x + reach + half) / _cell), 0, _cells - 1)
	var j0: = clampi(int((at.z - reach + half) / _cell), 0, _cells - 1)
	var j1: = clampi(int((at.z + reach + half) / _cell), 0, _cells - 1)

	var w: = floorf(dev * 7.99) + seed_v * 0.98
	var c: = Color(at.x, at.z, r, w)
	for j in range(j0, j1 + 1):
		var wz: = - half + (float(j) + 0.5) * _cell
		for i in range(i0, i1 + 1):
			var wx: = - half + (float(i) + 0.5) * _cell

			var dx: = maxf(absf(wx - at.x) - _cell * 0.5, 0.0)
			var dz: = maxf(absf(wz - at.z) - _cell * 0.5, 0.0)
			if dx * dx + dz * dz < reach * reach:
				_push(i, j, c)





func _push(i: int, j: int, c: Color) -> void :
	var k: = j * _cells + i
	var n: = int(_cnt[k])
	var o: = _off[k]
	var room: = int(_room[k])
	if n >= room and room < CELL_MAX:
		var grown: = mini(maxi(room * 2, 2), CELL_MAX)
		if _top + grown <= LIST_W * LIST_W:
			for s in n:
				_put(_top + s, _got(o + s))
			o = _top
			_off[k] = o
			_room[k] = grown
			_top += grown
			room = grown
	if n >= room:
		var low: = -1
		var lr: = INF
		for s in n:
			var e: = _got(o + s).b
			if e < lr:
				lr = e
				low = s
		if low < 0 or lr > c.b:
			return
		for s in range(low, n - 1):
			_put(o + s, _got(o + s + 1))
		_put(o + n - 1, c)
		return
	_put(o + n, c)
	_cnt[k] = n + 1
	_img.set_pixel(i, j, Color(float(o % 256) / 255.0, float(o / 256) / 255.0, float(n + 1) / 255.0, 1.0))


func _put(e: int, c: Color) -> void :
	_list_img.set_pixel(e % LIST_W, e / LIST_W, c)


func _got(e: int) -> Color:
	return _list_img.get_pixel(e % LIST_W, e / LIST_W)



static var _plate_tex: TextureLayered = null
static var _relief_tex: TextureLayered = null


static func _plates() -> TextureLayered:
	if _plate_tex == null and ResourceLoader.exists("res://Assets/Terrain/crater_plates.png"):
		_plate_tex = load("res://Assets/Terrain/crater_plates.png") as TextureLayered
	return _plate_tex


static func _relief() -> TextureLayered:
	if _relief_tex == null and ResourceLoader.exists("res://Assets/Terrain/crater_plates_relief.png"):
		_relief_tex = load("res://Assets/Terrain/crater_plates_relief.png") as TextureLayered
	return _relief_tex


func queue_stamp(at: Vector3, radius: float, develop: = 1.0) -> void :
	_pending.append([at, radius, develop, Engine.get_process_frames() + 1])




func flush(delta: float) -> void :
	if not _pending.is_empty()\
	and Engine.get_process_frames() >= int(_pending[0][3]):
		var queued: Array = _pending.pop_front()
		stamp(queued[0], float(queued[1]), float(queued[2]))
	_flush_t -= delta
	if _flush_t > 0.0:
		return
	_flush_t = FLUSH_INTERVAL
	if not _dirty or texture == null:
		return
	_dirty = false
	texture.update(_img)
	if _list_tex != null and exact:
		_list_tex.update(_list_img)
	if _live:
		return



	_live = true
	for m in _mats:
		m.set_shader_parameter("crater_active", 1.0)


func live() -> bool:
	return _live










func sample(at: Vector3) -> Color:
	if _img == null:
		return Color(1.0, 0.0, 0.0, 0.0)
	if exact:

		var i: = clampi(int((at.x + half) / _cell), 0, _cells - 1)
		var j: = clampi(int((at.z + half) / _cell), 0, _cells - 1)
		var best: = Color(1.0, 0.0, 0.0, 0.0)
		var k: = j * _cells + i
		for s in int(_cnt[k]):
			var e: = _got(_off[k] + s)
			var q: = Vector2(at.x - e.r, at.z - e.g).length() / e.b / Q_MAX
			if q < best.r:
				best = Color(q, e.b / R_MAX, floorf(e.a) / 7.99, fposmod(e.a, 1.0))
		return best
	return _img.get_pixel(_cell_i(at.x), _cell_i(at.z))





func q_at(at: Vector3) -> float:
	return sample(at).r * Q_MAX



func radius_at(at: Vector3) -> float:
	var c: = sample(at)
	return 0.0 if c.r >= 1.0 else c.g * R_MAX


func cell_size() -> float:
	return _cell


func _cell_i(v: float) -> int:
	return clampi(int((v + half) / _cell), 0, FIELD_N - 1)
