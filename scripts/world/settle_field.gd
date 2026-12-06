class_name SettleField
extends RefCounted




































































const FIELD_N: = 512




const D_IN: = 2.4





const D_OUT: = 3.6





const PACK: = D_IN + D_OUT





const RECT_MIN: = 0.35



const PATH_RANGE: = 3.0





const FLUSH_INTERVAL: = 1.0 / 8.0


var texture: ImageTexture
var half: = 130.0
var count: = 0

var _img: Image = null
var _sd: PackedFloat32Array = PackedFloat32Array()

var _pd: PackedFloat32Array = PackedFloat32Array()
var _cell: = 0.5
var _live: = false
var _dirty: = false
var _flush_t: = 0.0
var _mats: Array[ShaderMaterial] = []


func setup(half_extent: float) -> void :
	half = maxf(half_extent, 1.0)
	_cell = half * 2.0 / float(FIELD_N)
	_img = Image.create(FIELD_N, FIELD_N, false, Image.FORMAT_RGBA8)


	_img.fill(Color(1.0, 0.0, 0.0, 1.0))
	_sd = PackedFloat32Array()
	_sd.resize(FIELD_N * FIELD_N)
	_sd.fill(D_OUT)
	_pd = PackedFloat32Array()
	_pd.resize(FIELD_N * FIELD_N)
	_pd.fill(PATH_RANGE)
	texture = ImageTexture.create_from_image(_img)
	_live = false
	_dirty = false
	_flush_t = 0.0
	_mats.clear()
	count = 0








func apply_to(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("settle_map", texture)
	mat.set_shader_parameter("settle_half", half)
	mat.set_shader_parameter("settle_in", D_IN)
	mat.set_shader_parameter("settle_out", D_OUT)
	mat.set_shader_parameter("settle_px", float(FIELD_N))
	mat.set_shader_parameter("settle_path_range", PATH_RANGE)
	mat.set_shader_parameter("settle_active", 1.0 if _live else 0.0)
	if not _mats.has(mat):
		_mats.append(mat)








func stamp_rect(centre: Vector3, half_ext: Vector2, weight: = 1.0, dirt: = 0.0) -> void :
	if _img == null:
		return
	var h: = Vector2(absf(half_ext.x), absf(half_ext.y))
	if maxf(h.x, h.y) * 2.0 < RECT_MIN:
		return
	var w: = clampf(weight, 0.0, 1.0)
	if w <= 0.0:
		return
	var dt: = clampf(dirt, 0.0, 1.0)








	var pad: = D_OUT + _cell * 0.71
	var i0: = _cell_i(centre.x - h.x - pad)
	var i1: = _cell_i(centre.x + h.x + pad)
	var j0: = _cell_i(centre.z - h.y - pad)
	var j1: = _cell_i(centre.z + h.y + pad)

	for j in range(j0, j1 + 1):
		var wz: = - half + (j + 0.5) * _cell
		for i in range(i0, i1 + 1):
			var wx: = - half + (i + 0.5) * _cell




			var dx: = absf(wx - centre.x) - h.x
			var dz: = absf(wz - centre.z) - h.y
			var outside: = Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length()
			var inside: = minf(maxf(dx, dz), 0.0)
			var sd: = outside + inside
			if sd >= D_OUT:
				continue
			var k: = j * FIELD_N + i
			if sd >= _sd[k]:
				continue
			_sd[k] = sd




			var packed: = clampf((sd + D_IN) / PACK, 0.0, 1.0)
			_img.set_pixel(i, j, Color(packed, w, dt, _pd[k] / PATH_RANGE))

	count += 1
	_dirty = true





func stamp_path(a: Vector3, b: Vector3) -> void :
	if _img == null:
		return
	var pa: = Vector2(a.x, a.z)
	var pb: = Vector2(b.x, b.z)
	var reach: = PATH_RANGE + _cell * 0.71
	var i0: = _cell_i(minf(pa.x, pb.x) - reach)
	var i1: = _cell_i(maxf(pa.x, pb.x) + reach)
	var j0: = _cell_i(minf(pa.y, pb.y) - reach)
	var j1: = _cell_i(maxf(pa.y, pb.y) + reach)
	var ab: = pb - pa
	var l2: = maxf(ab.length_squared(), 1e-06)
	for j in range(j0, j1 + 1):
		var wz: = - half + (j + 0.5) * _cell
		for i in range(i0, i1 + 1):
			var p: = Vector2( - half + (i + 0.5) * _cell, wz)
			var t: = clampf((p - pa).dot(ab) / l2, 0.0, 1.0)
			var d: = p.distance_to(pa + ab * t)
			var k: = j * FIELD_N + i
			if d >= _pd[k]:
				continue
			_pd[k] = d
			var c: = _img.get_pixel(i, j)
			c.a = d / PATH_RANGE
			_img.set_pixel(i, j, c)
	count += 1
	_dirty = true





func flush(delta: float) -> void :
	_flush_t -= delta
	if _flush_t > 0.0:
		return
	_flush_t = FLUSH_INTERVAL
	if not _dirty or texture == null:
		return
	_dirty = false
	texture.update(_img)
	if _live:
		return



	_live = true
	for m in _mats:
		m.set_shader_parameter("settle_active", 1.0)


func live() -> bool:
	return _live











func sample(at: Vector3) -> Color:
	if _img == null:
		return Color(1.0, 0.0, 0.0, 0.0)
	return _img.get_pixel(_cell_i(at.x), _cell_i(at.z))









func distance_at(at: Vector3) -> float:
	return sample(at).r * PACK - D_IN




func weight_at(at: Vector3) -> float:
	var c: = sample(at)
	return 0.0 if c.r >= 1.0 else c.g



func dirt_at(at: Vector3) -> float:
	var c: = sample(at)
	return 0.0 if c.r >= 1.0 else c.b




func path_at(at: Vector3) -> float:
	if _pd.is_empty():
		return PATH_RANGE
	return _pd[_cell_i(at.z) * FIELD_N + _cell_i(at.x)]


func cell_size() -> float:
	return _cell


func _cell_i(v: float) -> int:
	return clampi(int((v + half) / _cell), 0, FIELD_N - 1)
