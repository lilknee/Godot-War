class_name WarScars
extends RefCounted

























const TEXEL: = 1.0



const TRACK_RANGE: = 3.2



const FRONT_BAND: = 70.0
const PER_FRONT: = 170.0
const PER_MIDDLE: = 520.0
const PER_REAR: = 3600.0


const PER_LINE_M: = 45.0

const TRACKS: = 56
const BURNS: = 28

var half: = 736.0
var px: = 0
var bytes: = PackedByteArray()
var texture: ImageTexture = null

var no_textures: = false






var seeded: = true
static var old_front_scars: = UserArgs.args.has("--oldfrontscars")

var craters: = 0
var tracks: = 0
var burns: = 0

var burn_at: = PackedVector2Array()

var _rng: = RandomNumberGenerator.new()
var _farm: FarmPlan = null



var _fs: = 1.0


var _front_lo: = - INF
var _front_hi: = INF


func generate(farm: FarmPlan, map_seed: int, severity: = 1.0) -> void :
	_farm = farm
	half = farm.half
	_fs = clampf(half / MatchConfig.FARM_HALF, 0.35, 1.0)
	_rng.seed = map_seed ^ 23714
	px = int(ceil(half * 2.0 / TEXEL))


	var img: = Image.create(px, px, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 1.0, 0.0))
	bytes = img.get_data()
	craters = 0
	tracks = 0
	burns = 0
	_find_front()
	if seeded or old_front_scars:
		_scatter_craters(severity)
		_wear_tracks(severity)
		_burn(severity)
		_wreck_marks()
	_extra()
	if no_textures:
		return
	img = Image.create_from_data(px, px, false, Image.FORMAT_RGBA8, bytes)
	texture = ImageTexture.create_from_image(img)



func make_texture() -> void :
	if not no_textures:
		return
	no_textures = false
	var img: = Image.create_from_data(px, px, false, Image.FORMAT_RGBA8, bytes)
	texture = ImageTexture.create_from_image(img)



func apply_to(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("farm_war", texture)
	mat.set_shader_parameter("farm_war_px", float(px))
	mat.set_shader_parameter("farm_track_range", TRACK_RANGE)
	mat.set_shader_parameter("farm_scars", 1.0)


func summary() -> String:
	return "%d craters, %d worn tracks, %d burns" % [craters, tracks, burns]




func _find_front() -> void :
	var ss: Array[float] = []
	for ln in _farm.lines:
		if ln.belt < 0 or ln.pts.is_empty():
			continue
		ss.append(ln.pts[ln.pts.size() / 2].dot(_farm.n))
	ss.sort()
	if ss.size() >= 2:
		_front_lo = ss[0]
		_front_hi = ss[ss.size() - 1]




func _front_weight(s: float) -> float:
	var rear: = PER_MIDDLE / PER_REAR
	if _front_lo == - INF:
		return rear
	if s >= _front_lo and s <= _front_hi:
		return 1.0
	var out: = minf(absf(s - _front_lo), absf(s - _front_hi))
	return lerpf(1.0, rear, smoothstep(0.0, 120.0, out))






func _radius() -> float:
	if _rng.randf() < 0.066:
		return _rng.randf_range(4.0, 7.5)
	return lerpf(1.1, 3.4, pow(_rng.randf(), 1.8))


func _scatter_craters(severity: float) -> void :
	var area: = half * half * 4.0


	var n: = int(area / PER_MIDDLE * severity)
	for _i in n:
		var p: = Vector2(_rng.randf_range( - half, half), _rng.randf_range( - half, half))
		var r: = _radius()
		if _rng.randf() > _front_weight(p.dot(_farm.n)):
			continue
		_crater(p, r)

	for ln in _farm.lines:
		if ln.belt < 0:
			continue
		var k: = int(ln.length * FRONT_BAND * 2.0 / PER_FRONT * severity)
		for _i in k:
			var d: = _rng.randf() * ln.length
			var lat: = FRONT_BAND * pow(_rng.randf(), 1.6)\
			* (1.0 if _rng.randf() < 0.5 else -1.0)
			_crater(_farm.line_point(ln, d, lat), _radius())

	for ln in _farm.lines:
		var k: = int(ln.length / PER_LINE_M * severity)
		for _i in k:
			var q: = _farm.line_point(ln, _rng.randf() * ln.length, 
				_rng.randf_range( - ln.width, ln.width))
			_crater(q, _radius())






func _crater(c: Vector2, r: float) -> void :
	var reach: = r * 1.65
	var inv: = 1.0 / TEXEL
	var ix0: = clampi(int((c.x - reach + half) * inv), 0, px - 1)
	var ix1: = clampi(int((c.x + reach + half) * inv), 0, px - 1)
	var iz0: = clampi(int((c.y - reach + half) * inv), 0, px - 1)
	var iz1: = clampi(int((c.y + reach + half) * inv), 0, px - 1)
	var depth: = clampf(r / 5.0, 0.25, 1.0) * 255.0
	var inv_r: = 1.0 / r
	for iz in range(iz0, iz1 + 1):
		var dz: = ( - half + (float(iz) + 0.5) * TEXEL - c.y) * inv_r
		var row: = iz * px
		for ix in range(ix0, ix1 + 1):
			var dx: = ( - half + (float(ix) + 0.5) * TEXEL - c.x) * inv_r
			var d: = sqrt(dx * dx + dz * dz)
			if d > 1.65:
				continue
			var i: = (row + ix) * 4
			if d < 1.0:
				var b: = int((1.0 - d * d) * depth)
				if b > bytes[i]:
					bytes[i] = b
			var rim: = smoothstep(0.78, 1.0, d) * (1.0 - smoothstep(1.0, 1.65, d))
			var g: = int(rim * depth)
			if g > bytes[i + 1]:
				bytes[i + 1] = g
	craters += 1








func _wear_tracks(severity: float) -> void :
	if _farm.junctions.is_empty():
		return
	var n: = int(TRACKS * severity * _fs)
	for _t in n:
		var start: Vector2 = _farm.junctions[_rng.randi() % _farm.junctions.size()]
		for _k in 2:
			var other: Vector2 = _farm.junctions[_rng.randi() % _farm.junctions.size()]
			if _front_weight(other.dot(_farm.n)) > _front_weight(start.dot(_farm.n)):
				start = other
		var heading: = _rng.randf() * TAU
		var turn: = 0.0
		var p: = start
		var pts: = PackedVector2Array()
		pts.append(p)


		var want: = _rng.randf_range(260.0, 900.0) * _fs
		var walked: = 0.0
		var in_field: = false
		while walked < want:
			turn = clampf(turn + _rng.randf_range(-0.04, 0.04), -0.022, 0.022)
			heading += turn
			var q: = p + Vector2(cos(heading), sin(heading)) * 4.0
			if absf(q.x) > half - 8.0 or absf(q.y) > half - 8.0:
				break
			var k: = _farm.kind_at(Vector3(q.x, 0.0, q.y))
			if k == FarmPlan.Kind.HEDGE and in_field and walked > 30.0:
				break
			if k != FarmPlan.Kind.HEDGE and k != FarmPlan.Kind.NONE:
				in_field = true
			p = q
			pts.append(p)
			walked += 4.0
		if pts.size() < 10 or not in_field:
			continue
		_rasterise_track(pts)
		tracks += 1


func _rasterise_track(pts: PackedVector2Array) -> void :
	var inv: = 1.0 / TEXEL
	var scale: = 255.0 / TRACK_RANGE


	var i: = 0
	while i + 2 < pts.size():
		var a: = pts[i]
		var b: = pts[i + 2]
		i += 2
		var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2.ONE * TRACK_RANGE
		var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2.ONE * TRACK_RANGE
		var ix0: = clampi(int((lo.x + half) * inv), 0, px - 1)
		var ix1: = clampi(int((hi.x + half) * inv), 0, px - 1)
		var iz0: = clampi(int((lo.y + half) * inv), 0, px - 1)
		var iz1: = clampi(int((hi.y + half) * inv), 0, px - 1)
		var ab: = b - a
		var l2: = maxf(ab.length_squared(), 1e-06)
		for iz in range(iz0, iz1 + 1):
			var wz: = - half + (float(iz) + 0.5) * TEXEL
			var row: = iz * px
			for ix in range(ix0, ix1 + 1):
				var wx: = - half + (float(ix) + 0.5) * TEXEL
				var ap: = Vector2(wx - a.x, wz - a.y)
				var t: = clampf(ap.dot(ab) / l2, 0.0, 1.0)
				var d: = (ap - ab * t).length()
				if d >= TRACK_RANGE:
					continue
				var v: = int(d * scale)
				var k: = (row + ix) * 4 + 2
				if v < bytes[k]:
					bytes[k] = v











func _burn(severity: float) -> void :
	var n: = int(BURNS * severity * _fs)

	var wind: = _rng.randf() * TAU
	for _b in n:
		var p: = Vector2(_rng.randf_range( - half, half), _rng.randf_range( - half, half))
		if _rng.randf() > _front_weight(p.dot(_farm.n)):
			continue
		burn_at.append(p)
		var a: = wind + _rng.randf_range(-0.45, 0.45)
		var along: = Vector2(cos(a), sin(a))
		var across: = Vector2( - along.y, along.x)
		var r: = _rng.randf_range(6.0, 15.0)
		var run: = r * _rng.randf_range(1.6, 3.4)
		var blobs: = 4 + _rng.randi() % 5
		for k in blobs:
			var f: = float(k) / float(blobs - 1)
			var c: = p + along * (f - 0.25) * run\
			+ across * _rng.randf_range(-0.35, 0.35) * r
			var ra: = r * _rng.randf_range(0.55, 1.0) * lerpf(0.55, 1.0, sin(f * PI))
			_burn_blob(c, along, ra * 1.3, ra * _rng.randf_range(0.55, 0.85))
		burns += 1




func _burn_blob(c: Vector2, along: Vector2, la: float, lb: float, peak: = 1.0) -> void :
	var inv: = 1.0 / TEXEL
	var reach: = la * 1.25
	var ix0: = clampi(int((c.x - reach + half) * inv), 0, px - 1)
	var ix1: = clampi(int((c.x + reach + half) * inv), 0, px - 1)
	var iz0: = clampi(int((c.y - reach + half) * inv), 0, px - 1)
	var iz1: = clampi(int((c.y + reach + half) * inv), 0, px - 1)
	var ia: = 1.0 / la
	var ib: = 1.0 / lb
	for iz in range(iz0, iz1 + 1):
		var dz: = - half + (float(iz) + 0.5) * TEXEL - c.y
		var row: = iz * px
		for ix in range(ix0, ix1 + 1):
			var dx: = - half + (float(ix) + 0.5) * TEXEL - c.x
			var u: = (dx * along.x + dz * along.y) * ia
			var v: = (dz * along.x - dx * along.y) * ib
			var d: = sqrt(u * u + v * v)
			if d > 1.25:
				continue
			var al: = int((1.0 - smoothstep(0.5, 1.25, d)) * peak * 255.0)
			var k: = (row + ix) * 4 + 3
			if al > bytes[k]:
				bytes[k] = al









func _wreck_marks() -> void :
	if _farm.works == null:
		return
	for s: Array in _farm.works.wreck_sites:
		var p: Vector2 = s[0]
		var yaw: float = s[1]
		var fwd: = Vector2(sin(yaw), cos(yaw))
		var side: = Vector2( - fwd.y, fwd.x)



		for _k in 5:
			var c: = p + fwd * _rng.randf_range(-3.5, 3.5)\
			+ side * _rng.randf_range(-2.2, 2.2)
			var la: = _rng.randf_range(3.0, 5.5)
			_burn_blob(c, fwd, la, la * _rng.randf_range(0.6, 0.9), 0.72)
		burns += 1


		var heading: = atan2( - fwd.y, - fwd.x)
		var turn: = 0.0
		var q: = p
		var pts: = PackedVector2Array([q])
		var want: = _rng.randf_range(90.0, 220.0)
		var walked: = 0.0
		while walked < want:
			turn = clampf(turn + _rng.randf_range(-0.05, 0.05), -0.03, 0.03)
			heading += turn
			q += Vector2(cos(heading), sin(heading)) * 4.0
			if absf(q.x) > half - 8.0 or absf(q.y) > half - 8.0:
				break
			if walked > 30.0 and _farm.kind_at(Vector3(q.x, 0.0, q.y)) == FarmPlan.Kind.HEDGE:
				break
			pts.append(q)
			walked += 4.0
		if pts.size() >= 10:
			_rasterise_track(pts)
			tracks += 1




func _extra() -> void :
	pass





func release() -> void :
	_farm = null
