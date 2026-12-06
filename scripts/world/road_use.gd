class_name RoadUse
extends RefCounted

























static var off: = UserArgs.args.has("--oldroaduse")


const SQUARE_M: = 2.0
const MAX_PX: = 1024



const PAST_M: = 3.0
const FADE_M: = 4.0


const DRAWN: = 0.41
const ROAD_PAST_M: = 0.75

var texture: ImageTexture = null
var half: = 1.0
var px: = 0

var tracks: = 0
var roads_laid: = 0
var lay_ms: = 0.0
var _bytes: = PackedByteArray()



static func wanted(arena) -> bool:
	if off or arena == null:
		return false
	return int(arena.get("style")) == MatchConfig.Style.SNOW or Autumn.on




static func track_of(width: float) -> float:
	return smoothstep(1.62, 1.9, TownPlan.HIGHWAY_W / maxf(width, 0.1))





func lay(roads: Array, map_half: float, square: = SQUARE_M) -> void :
	var t0: = Time.get_ticks_usec()
	half = maxf(map_half, 1.0)
	px = clampi(int(ceil(half * 2.0 / maxf(square, 0.25))), 32, MAX_PX)
	_bytes = PackedByteArray()
	_bytes.resize(px * px)
	_bytes.fill(0)
	tracks = 0
	roads_laid = 0

	for rd in roads:
		if not rd.drawn:
			continue
		var u: = track_of(float(rd.width))
		if u <= 0.0:
			continue
		tracks += 1
		_band(rd.a as Vector2, rd.b as Vector2, float(rd.width) * 0.5 + PAST_M, FADE_M, u, true)
	if tracks == 0:
		lay_ms = float(Time.get_ticks_usec() - t0) / 1000.0
		return

	for rd in roads:
		if not rd.drawn:
			continue
		var u: = track_of(float(rd.width))
		if u >= 1.0:
			continue
		roads_laid += 1
		_band(rd.a as Vector2, rd.b as Vector2, float(rd.width) * DRAWN + ROAD_PAST_M, FADE_M, u, false)
	lay_ms = float(Time.get_ticks_usec() - t0) / 1000.0





func _band(a: Vector2, b: Vector2, full: float, fade: float, u: float, raise: bool) -> void :
	var n: = px
	var m: = half * 2.0 / float(n)
	var inv: = 1.0 / m
	var len: = a.distance_to(b)
	if len < 0.01:
		return
	var dir: = (b - a) / len
	var band: = full + fade
	var ix0: = clampi(int(floor((minf(a.x, b.x) - band + half) * inv)), 0, n - 1)
	var ix1: = clampi(int(ceil((maxf(a.x, b.x) + band + half) * inv)), 0, n - 1)
	var iz0: = clampi(int(floor((minf(a.y, b.y) - band + half) * inv)), 0, n - 1)
	var iz1: = clampi(int(ceil((maxf(a.y, b.y) + band + half) * inv)), 0, n - 1)
	var ds: = m * dir.x
	var de: = - m * dir.y
	var x0: = - half + (float(ix0) + 0.5) * m - a.x
	var top: = u * 255.0
	for iz in range(iz0, iz1 + 1):
		var z: = - half + (float(iz) + 0.5) * m - a.y
		var s: = x0 * dir.x + z * dir.y
		var e: = - x0 * dir.y + z * dir.x
		var row: = iz * n
		for ix in range(ix0, ix1 + 1):
			if s >= - band and s <= len + band and e <= band and e >= - band:
				var al: = 0.0
				if s < 0.0:
					al = - s
				elif s > len:
					al = s - len
				var d: = sqrt(e * e + al * al)
				if d < band:
					var cover: = 1.0 if d <= full else 1.0 - (d - full) / fade
					if raise:
						var q: = int(top * cover + 0.5)
						if q > _bytes[row + ix]:
							_bytes[row + ix] = q
					else:
						var was: = float(_bytes[row + ix])
						if was > top:
							_bytes[row + ix] = int(was + (top - was) * cover + 0.5)
			s += ds
			e += de



func upload() -> void :
	if px <= 0 or _bytes.is_empty() or tracks == 0:
		texture = null
		return
	texture = ImageTexture.create_from_image(Image.create_from_data(px, px, false, Image.FORMAT_R8, _bytes))



func value_at(p: Vector2) -> float:
	if px <= 0 or _bytes.is_empty():
		return 0.0
	var f: = float(px) / (half * 2.0)
	var ix: = clampi(int(floor((p.x + half) * f)), 0, px - 1)
	var iz: = clampi(int(floor((p.y + half) * f)), 0, px - 1)
	return float(_bytes[iz * px + ix]) / 255.0




func read(p: Vector2) -> float:
	if px <= 0 or _bytes.is_empty():
		return 0.0
	var f: = float(px) / (half * 2.0)
	var x: = clampf((p.x + half) * f - 0.5, 0.0, float(px - 1))
	var y: = clampf((p.y + half) * f - 0.5, 0.0, float(px - 1))
	var x0: = int(floor(x))
	var y0: = int(floor(y))
	var x1: = mini(x0 + 1, px - 1)
	var y1: = mini(y0 + 1, px - 1)
	var fx: = x - float(x0)
	var fy: = y - float(y0)
	var top: = lerpf(float(_bytes[y0 * px + x0]), float(_bytes[y0 * px + x1]), fx)
	var bot: = lerpf(float(_bytes[y1 * px + x0]), float(_bytes[y1 * px + x1]), fx)
	return lerpf(top, bot, fy) / 255.0



func bind(m: ShaderMaterial) -> void :
	if m == null:
		return
	m.set_shader_parameter("road_use_on", texture != null)
	if texture != null:
		m.set_shader_parameter("road_use_map", texture)
