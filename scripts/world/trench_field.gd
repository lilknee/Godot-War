class_name TrenchField
extends RefCounted

































const RANGE: = 8.0




const PX_PER_M: = 1.5
const MAX_PX: = 384

var texture: ImageTexture = null
var half: = 84.0

var _px: = 256
var _data: PackedFloat32Array = PackedFloat32Array()
var _img: Image = null










func bake(cells: Dictionary, origin: float, pitch: float, map_half: float) -> void :
	half = maxf(map_half, 1.0)
	_px = clampi(int(half * 2.0 * PX_PER_M), 128, MAX_PX)
	var n: = _px
	if _data.size() != n * n:
		_data = PackedFloat32Array()
		_data.resize(n * n)
		texture = null
		_img = null







	_data.fill(1.0)

	var m_per_px: = half * 2.0 / float(n)
	var inv: = 1.0 / m_per_px
	var hs: = pitch * 0.5
	var norm: = 1.0 / RANGE

	for c: Vector2i in cells:
		var cx: = origin + (float(c.x) + 0.5) * pitch
		var cz: = origin + (float(c.y) + 0.5) * pitch
		var lo_x: = cx - hs - RANGE
		var hi_x: = cx + hs + RANGE
		var lo_z: = cz - hs - RANGE
		var hi_z: = cz + hs + RANGE

		var ix0: = clampi(int(floor((lo_x + half) * inv)), 0, n - 1)
		var ix1: = clampi(int(ceil((hi_x + half) * inv)), 0, n - 1)
		var iz0: = clampi(int(floor((lo_z + half) * inv)), 0, n - 1)
		var iz1: = clampi(int(ceil((hi_z + half) * inv)), 0, n - 1)

		for iz in range(iz0, iz1 + 1):
			var wz: = - half + (float(iz) + 0.5) * m_per_px
			var qz: = absf(wz - cz) - hs
			var row: = iz * n
			for ix in range(ix0, ix1 + 1):
				var wx: = - half + (float(ix) + 0.5) * m_per_px
				var qx: = absf(wx - cx) - hs






				var d: = sqrt(maxf(qx, 0.0) * maxf(qx, 0.0)
					+ maxf(qz, 0.0) * maxf(qz, 0.0)) * norm
				if qx < 0.0 and qz < 0.0:
					d = 0.0
				if d < _data[row + ix]:
					_data[row + ix] = d






	var bytes: = _data.to_byte_array()
	if _img == null:
		_img = Image.create_from_data(n, n, false, Image.FORMAT_RF, bytes)
	else:
		_img.set_data(n, n, false, Image.FORMAT_RF, bytes)
	if texture == null:
		texture = ImageTexture.create_from_image(_img)
	else:



		texture.update(_img)




func distance_at(p: Vector3) -> float:
	if _data.is_empty():
		return RANGE
	var n: = _px
	var inv: = float(n) / (half * 2.0)
	var ix: = clampi(int((p.x + half) * inv), 0, n - 1)
	var iz: = clampi(int((p.z + half) * inv), 0, n - 1)
	return _data[iz * n + ix] * RANGE




func apply_to(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("trench_sdf", texture)
	mat.set_shader_parameter("trench_range", RANGE)
	mat.set_shader_parameter("map_half", half)
