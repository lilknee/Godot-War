class_name FogSight
extends RefCounted



















const CELL_K: = 2.0

const MAX_PX: = 512

var origin: = Vector2.ZERO
var span: = 0.0
var cell: = 4.0
var n: = 0
var img: Image = null
var tex: ImageTexture = null

var bytes: = PackedByteArray()

var version: = 0

var stamped: = 0
var shared: = 0

var _sig: = 0
var _brushes: = {}
var _keys: = {}



func setup(o: Vector2, s: float, found_cell: float) -> void :
	origin = o
	cell = maxf(found_cell * CELL_K, s / float(MAX_PX))
	n = maxi(int(ceil(s / cell - 0.001)), 16)
	span = float(n) * cell
	img = Image.create(n, n, false, Image.FORMAT_LA8)
	img.fill(Color(0.0, 0.0, 0.0, 1.0))
	tex = ImageTexture.create_from_image(img)
	bytes = img.get_data()



func begin() -> void :
	_keys.clear()
	stamped = 0
	shared = 0



func add(at: Vector3, r: float, into: Array) -> void :
	var px: = Vector2i(int(floor((at.x - origin.x) / cell)), int(floor((at.z - origin.y) / cell)))
	var rp: = sight_disc(r, cell).x
	var key: = (px.x * 4099 + px.y) * 977 + rp
	if _keys.has(key):
		shared += 1
		return
	_keys[key] = true
	into.append(Vector3i(px.x, px.y, rp))







func commit(discs: Array) -> bool:
	if not plan(discs):
		return false
	publish(lay(discs), discs.size(), true)
	return true



func plan(discs: Array) -> bool:
	var sig: = discs.size()
	for d: Vector3i in discs:
		sig = (sig * 31 + d.x * 7919 + d.y * 104729 + d.z) & 70368744177663
	if sig == _sig and version > 0:
		stamped = discs.size()
		return false
	_sig = sig
	return true



func lay(discs: Array) -> PackedByteArray:
	lay_into(img, discs)
	return img.get_data()



func lay_into(target: Image, discs: Array) -> void :
	target.fill(Color(0.0, 0.0, 0.0, 1.0))
	var bp: = sight_disc(FogEyes.MAN, cell).y
	for d: Vector3i in discs:
		var brush: = _brush(d.z, bp)
		var half: = d.z + bp
		target.blend_rect(brush, Rect2i(0, 0, brush.get_width(), brush.get_height()), 
			Vector2i(d.x - half, d.y - half))





func publish(b: PackedByteArray, n_discs: int, direct: bool) -> void :
	stamped = n_discs
	bytes = b
	tex.update(img if direct else Image.create_from_data(n, n, false, Image.FORMAT_LA8, b))
	version += 1



func at(p: Vector3) -> float:
	if n <= 0 or bytes.is_empty():
		return 0.0
	var fx: = (p.x - origin.x) / cell - 0.5
	var fy: = (p.z - origin.y) / cell - 0.5
	var x0: = int(floor(fx))
	var y0: = int(floor(fy))
	var tx: = fx - float(x0)
	var ty: = fy - float(y0)
	var a: = _px(x0, y0)
	var b: = _px(x0 + 1, y0)
	var c: = _px(x0, y0 + 1)
	var d: = _px(x0 + 1, y0 + 1)
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), ty)


func _px(x: int, y: int) -> float:
	if x < 0 or y < 0 or x >= n or y >= n:
		return 0.0
	return float(bytes[(y * n + x) * 2]) / 255.0



func reset() -> void :
	_sig = 0
	version = 0
	if img != null:
		img.fill(Color(0.0, 0.0, 0.0, 1.0))
		bytes = img.get_data()
		tex.update(img)



func _brush(rp: int, bp: int) -> Image:
	var k: = rp * 1000 + bp
	if _brushes.has(k):
		return _brushes[k]
	var b: = disc(rp, bp)
	_brushes[k] = b
	return b




static func sight_disc(r: float, cs: float) -> Vector2i:
	return Vector2i(maxi(int(ceil(r / cs + 0.71)), 1), maxi(int(ceil(FogEyes.BAND / cs)), 1))




static func found_disc(r: float, cs: float, cf: float) -> Vector2i:
	var sd: = sight_disc(r, cs)
	var solid: = (float(sd.x) + 0.71) * cs
	return Vector2i(maxi(int(ceil(solid / cf + 0.71)), 2), maxi(int(ceil(float(sd.y) * cs / cf)), 1))




static func disc(rp: int, bp: int) -> Image:
	var half: = rp + bp
	var size: = half * 2 + 1
	var b: = Image.create(size, size, false, Image.FORMAT_LA8)
	for y in size:
		for x in size:
			var dd: = Vector2(x - half, y - half).length()
			b.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf((float(half) - dd) / float(bp), 0.0, 1.0)))
	return b
