class_name FieldWarp
extends RefCounted














var _terms: Array = []

const CELL: = 40.0

const PAD: = 520.0
var _org: = Vector2.ZERO
var _w: = 0
var _h: = 0
var _qx: = PackedFloat32Array()
var _qy: = PackedFloat32Array()

var reach: = 0.0




func setup(seed_v: int, extent: Vector2, waves: Array) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ 23063
	_terms.clear()
	var first: = rng.randf() * TAU
	reach = 0.0
	for i in waves.size():
		var e: Array = waves[i]
		var k: = TAU / float(e[0])
		var amp: = float(e[1]) / k

		var dir: = first + PI * float(i) / float(waves.size()) + rng.randf_range(-0.4, 0.4)
		var kv: = Vector2.from_angle(dir) * k


		var mv: = Vector2.from_angle(dir + PI * 0.5 + rng.randf_range(-0.28, 0.28)) * amp
		_terms.append([mv.x, mv.y, kv.x, kv.y, rng.randf() * TAU])
		reach += amp
	_org = Vector2( - PAD, - PAD)
	_w = int(ceil((extent.x + PAD * 2.0) / CELL)) + 2
	_h = int(ceil((extent.y + PAD * 2.0) / CELL)) + 2
	_qx.resize(_w * _h)
	_qy.resize(_w * _h)
	var q: = _org
	for iy in _h:
		for ix in _w:
			var p: = _org + Vector2(float(ix), float(iy)) * CELL

			if ix == 0:
				q = p - offset(p)
			for _r in 6:
				q = p - offset(q)
			_qx[iy * _w + ix] = q.x
			_qy[iy * _w + ix] = q.y



func offset(q: Vector2) -> Vector2:
	var d: = Vector2.ZERO
	for tm: Array in _terms:
		var v: = sin(float(tm[2]) * q.x + float(tm[3]) * q.y + float(tm[4]))
		d.x += float(tm[0]) * v
		d.y += float(tm[1]) * v
	return d



func f(q: Vector2) -> Vector2:
	return q + offset(q)



func inv(p: Vector2) -> Vector2:
	var fx: = clampf((p.x - _org.x) / CELL, 0.0, float(_w - 2))
	var fy: = clampf((p.y - _org.y) / CELL, 0.0, float(_h - 2))
	var ix: = int(fx)
	var iy: = int(fy)
	var ax: = fx - float(ix)
	var ay: = fy - float(iy)
	var i: = iy * _w + ix
	return Vector2(
		lerpf(lerpf(_qx[i], _qx[i + 1], ax), lerpf(_qx[i + _w], _qx[i + _w + 1], ax), ay), 
		lerpf(lerpf(_qy[i], _qy[i + 1], ax), lerpf(_qy[i + _w], _qy[i + _w + 1], ax), ay))
