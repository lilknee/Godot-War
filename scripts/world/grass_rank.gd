class_name GrassRank
extends RefCounted


















const METRES: = 1.0


const SHORT_Q: = 0.36
const TALL_Q: = 0.68
const FREQ: = 1.0 / 46.0

static var _key: = ""
static var _img: Image = null


static var _bytes: = PackedByteArray()
static var _tex: ImageTexture = null
static var _half: = 0.0
static var _px: = 0
static var band: = Vector2(0.45, 0.6)




static func build(map_seed: int, half: float) -> void :
	var key: = "%d@%.1f" % [map_seed, half]
	if key == _key and _img != null:
		return
	_key = key
	_half = half
	_px = maxi(16, int(ceil(half * 2.0 / METRES)))
	var n: = FastNoiseLite.new()
	n.seed = map_seed ^ 27221
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = FREQ * METRES
	n.fractal_type = FastNoiseLite.FRACTAL_FBM
	n.fractal_octaves = 3
	_img = n.get_image(_px, _px, false, false, true)
	if _img.get_format() != Image.FORMAT_L8:
		_img.convert(Image.FORMAT_L8)
	_bytes = _img.get_data()

	var data: = _bytes
	var sample: = PackedFloat32Array()
	var step: = maxi(1, data.size() / 4096)
	for i in range(0, data.size(), step):
		sample.append(float(data[i]) / 255.0)
	sample.sort()
	band = Vector2(sample[int(sample.size() * SHORT_Q)], sample[int(sample.size() * TALL_Q)])
	var mip: = _img.duplicate() as Image
	mip.generate_mipmaps()
	_tex = ImageTexture.create_from_image(mip)


static func texture() -> ImageTexture:
	return _tex


static func half() -> float:
	return _half




static func rank_at(p: Vector3) -> float:
	if _img == null:
		return 0.0
	var u: = clampf((p.x + _half) / METRES, 0.0, float(_px - 1))
	var v: = clampf((p.z + _half) / METRES, 0.0, float(_px - 1))
	var x0: = int(u)
	var y0: = int(v)
	var x1: = mini(x0 + 1, _px - 1)
	var y1: = mini(y0 + 1, _px - 1)
	var fx: = u - float(x0)
	var fy: = v - float(y0)
	var r0: = y0 * _px
	var r1: = y1 * _px
	var a: = lerpf(float(_bytes[r0 + x0]), float(_bytes[r0 + x1]), fx)
	var b: = lerpf(float(_bytes[r1 + x0]), float(_bytes[r1 + x1]), fx)
	return smoothstep(band.x, band.y, lerpf(a, b, fy) / 255.0)
