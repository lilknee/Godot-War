class_name CityStreets
extends RefCounted



































static var off: = UserArgs.args.has("--oldcitystreets")



const SQUARE_M: = 0.32
const MAX_PX: = 2048



const RANGE: = 6.0


const STREET_MIN_W: = 5.3

const FADE_END: = 1.1


const JOINT_CAP: = 1.6



const CORE: = 0.85

var texture: ImageTexture = null
var centre: = Vector2.ZERO
var radius: = 0.0

var span: = 1.0
var px: = 0



var core: = CORE
var zone: = 0.0

var segments: = 0
var lay_ms: = 0.0

var _bytes: = PackedByteArray()



static func wanted(arena) -> bool:
	if off or arena == null or arena.get("plan") == null or arena.plan == null:
		return false
	var f = arena.plan.farm
	if not (f is CityPlan) or (f as CityPlan).as_town:
		return false
	return int(arena.get("style")) == MatchConfig.Style.SNOW and not Autumn.on




static func is_street(r) -> bool:
	return r.drawn and int(r.kind) >= TownPlan.Road.Kind.STREET and float(r.width) >= STREET_MIN_W






func lay(roads: Array, at: Vector2, r: float, square: = SQUARE_M) -> void :
	var t0: = Time.get_ticks_usec()
	centre = at
	radius = r
	var reach: = r * FADE_END
	span = reach + 6.0
	px = clampi(int(ceil(span * 2.0 / maxf(square, 0.05))), 64, MAX_PX)
	var n: = px
	var m: = span * 2.0 / float(n)
	var inv: = 1.0 / m
	_bytes = PackedByteArray()
	_bytes.resize(n * n)
	_bytes.fill(255)


	var list: Array = []
	var ends: = {}
	for rd in roads:
		if not is_street(rd):
			continue
		var a: Vector2 = rd.a
		var b: Vector2 = rd.b
		var ab: = b - a
		var l2: = ab.length_squared()
		if l2 < 0.01:
			continue
		var t: = clampf((at - a).dot(ab) / l2, 0.0, 1.0)
		if (a + ab * t).distance_to(at) > reach:
			continue
		list.append(rd)
		var dir: = ab / sqrt(l2)
		for e in 2:
			var p: Vector2 = a if e == 0 else b
			var key: = Vector2i(roundi(p.x * 4.0), roundi(p.y * 4.0))
			if not ends.has(key):
				ends[key] = []
			(ends[key] as Array).append(dir if e == 0 else - dir)
	var widest: = 1.0
	segments = list.size()
	for rd in list:
		var a: Vector2 = rd.a - at
		var b: Vector2 = rd.b - at
		var len: = a.distance_to(b)
		var dir: = (b - a) / len
		var scale: = TownPlan.HIGHWAY_W / maxf(float(rd.width), 0.1)
		widest = maxf(widest, scale)
		var band: = RANGE / scale
		var cap_a: = _cap(ends, rd.a as Vector2, dir, band)
		var cap_b: = _cap(ends, rd.b as Vector2, - dir, band)
		var a2: = a - dir * cap_a
		var b2: = b + dir * cap_b
		var ix0: = clampi(int(floor((minf(a2.x, b2.x) - band + span) * inv)), 0, n - 1)
		var ix1: = clampi(int(ceil((maxf(a2.x, b2.x) + band + span) * inv)), 0, n - 1)
		var iz0: = clampi(int(floor((minf(a2.y, b2.y) - band + span) * inv)), 0, n - 1)
		var iz1: = clampi(int(ceil((maxf(a2.y, b2.y) + band + span) * inv)), 0, n - 1)

		var k: = scale * 255.0 / RANGE
		var ds: = m * dir.x
		var de: = - m * dir.y
		var far: = len + cap_b
		var x0: = - span + (float(ix0) + 0.5) * m - a.x
		for iz in range(iz0, iz1 + 1):
			var z: = - span + (float(iz) + 0.5) * m - a.y
			var s: = x0 * dir.x + z * dir.y
			var e: = - x0 * dir.y + z * dir.x
			var row: = iz * n
			for ix in range(ix0, ix1 + 1):
				if s >= - cap_a and s <= far and e <= band and e >= - band:
					var al: = 0.0
					if s < 0.0:
						al = - s
					elif s > len:
						al = s - len
					var q: = int(sqrt(e * e + al * al) * k + 0.5)
					if q < _bytes[row + ix]:
						_bytes[row + ix] = q
				s += ds
				e += de
	zone = m * 1.4143 * widest + 0.06
	core = maxf(CORE, zone)
	lay_ms = float(Time.get_ticks_usec() - t0) / 1000.0




func _cap(ends: Dictionary, p: Vector2, away: Vector2, band: float) -> float:
	var at_end: Array = ends.get(Vector2i(roundi(p.x * 4.0), roundi(p.y * 4.0)), [])
	if at_end.size() != 2:
		return band
	for d: Vector2 in at_end:
		if d.dot(away) < -0.906:
			return minf(JOINT_CAP, band)
	return band



func upload() -> void :
	if px <= 0 or _bytes.is_empty():
		return
	texture = ImageTexture.create_from_image(Image.create_from_data(px, px, false, Image.FORMAT_R8, _bytes))




func value_at(p: Vector2) -> float:
	if px <= 0 or _bytes.is_empty():
		return RANGE
	var f: = float(px) / (span * 2.0)
	var ix: = int(floor((p.x - centre.x + span) * f))
	var iz: = int(floor((p.y - centre.y + span) * f))
	if ix < 0 or iz < 0 or ix >= px or iz >= px:
		return RANGE
	return float(_bytes[iz * px + ix]) * RANGE / 255.0




func read(p: Vector2) -> float:
	if px <= 0 or _bytes.is_empty():
		return RANGE
	var f: = float(px) / (span * 2.0)
	var x: = clampf((p.x - centre.x + span) * f - 0.5, 0.0, float(px - 1))
	var y: = clampf((p.y - centre.y + span) * f - 0.5, 0.0, float(px - 1))
	var x0: = int(floor(x))
	var y0: = int(floor(y))
	var x1: = mini(x0 + 1, px - 1)
	var y1: = mini(y0 + 1, px - 1)
	var fx: = x - float(x0)
	var fy: = y - float(y0)
	var top: = lerpf(float(_bytes[y0 * px + x0]), float(_bytes[y0 * px + x1]), fx)
	var bot: = lerpf(float(_bytes[y1 * px + x0]), float(_bytes[y1 * px + x1]), fx)
	return maxf(lerpf(top, bot, fy) * RANGE / 255.0, core)



func bind(m: ShaderMaterial) -> void :
	if m == null or texture == null:
		return
	m.set_shader_parameter("city_streets", 1.0)
	m.set_shader_parameter("city_at", centre)
	m.set_shader_parameter("city_r", radius)
	m.set_shader_parameter("city_sdf", texture)
	m.set_shader_parameter("city_span", span)
	m.set_shader_parameter("city_range", RANGE)
	m.set_shader_parameter("city_core", core)




static func apply_to(m: ShaderMaterial, arena) -> void :
	if m == null or arena == null:
		return
	var cs = arena.get("city_streets")
	if cs is CityStreets:
		(cs as CityStreets).bind(m)
