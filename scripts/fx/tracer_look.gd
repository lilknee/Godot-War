class_name TracerLook
extends RefCounted









































static var old: = UserArgs.args.has("--oldtracers")





const STREAK_SHADER: = preload("res://shaders/tracer_streak.gdshader")
static var _streak_mesh: ArrayMesh = null





static var min_px: = 2.5








const ACCENT: = [0.0, 1.0, 0.0, 1.0]
const DAY_GLOW: = [1.35, 1.6, 1.35, 1.3]
const DAY_PULL: = [0.0, 0.8, 0.0, 1.0]




static var day_hue: = 0.045
static var day_sat: = 0.86
static var cool_pull: = 1.0




static var cool_glow: = 1.15
const WARM_TO: = 0.2
const GREY_S: = 0.1


static var accent: = 0.0
static var day_glow: = 1.35
static var hue_pull: = 0.0



static func set_style(style: int) -> void :
	var i: = clampi(style, 0, ACCENT.size() - 1)
	accent = float(ACCENT[i])
	day_glow = float(DAY_GLOW[i])
	hue_pull = float(DAY_PULL[i])
	side_peak = float(SIDE_PEAK[i])





static func colour(c: Color, burns: = true) -> Color:
	var base: = Game.TRACER_GLOW
	if old or not burns:
		return c * base
	if c.s < GREY_S:
		return c * base
	var h: = c.h
	if h > 0.75:
		h -= 1.0
	var warm: = h < WARM_TO
	var day: = accent * (1.0 - clampf(NightLight.dark_now, 0.0, 1.0))
	if day <= 0.001:
		return c * (base if warm else minf(base, cool_glow))
	var k: = lerpf(base, day_glow, day)
	var out: Color
	if warm:
		out = Color.from_hsv(fposmod(lerpf(h, day_hue, day * hue_pull), 1.0), 
			lerpf(c.s, maxf(c.s, day_sat), day), c.v)
	else:
		out = c.lerp(Color.from_hsv(day_hue, day_sat, c.v), day * cool_pull)
		k = lerpf(minf(base, cool_glow), k, day * cool_pull)
	return Color(out.r * k, out.g * k, out.b * k, 1.0)












const SIDE_PEAK: = [100.0, 100.0, 100.0, 0.9]
static var side_peak: = 100.0


static func side_colour(c: Color, bright: = 1.0) -> Color:
	var base: = Game.TRACER_GLOW * bright
	if old:
		return Color(c.r * base, c.g * base, c.b * base, 1.0)
	var day: = accent * (1.0 - clampf(NightLight.dark_now, 0.0, 1.0))
	var out: = Color.from_hsv(c.h, lerpf(c.s, maxf(c.s, day_sat), day), c.v)
	var top: = maxf(maxf(out.r, out.g), maxf(out.b, 0.001))
	var k: = minf(lerpf(base, base * day_glow / Game.TRACER_GLOW, day), side_peak / top)
	return Color(out.r * k, out.g * k, out.b * k, 1.0)





static func streak_mesh() -> ArrayMesh:
	if _streak_mesh != null:
		return _streak_mesh
	var v: = PackedVector3Array([Vector3(0, -0.5, 0), Vector3(1, -0.5, 0), Vector3(0, 0.5, 0), 
		Vector3(1, 0.5, 0)])
	var uv: = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)])
	var n: = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 2, 1, 3])
	_streak_mesh = ArrayMesh.new()
	_streak_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_streak_mesh.custom_aabb = AABB(Vector3(0, -0.5, -0.5), Vector3(1, 1, 1))
	return _streak_mesh





static func least(vp: Viewport) -> Vector2:
	if old or vp == null or min_px <= 0.0:
		return Vector2.ZERO
	var cam: = vp.get_camera_3d()
	if cam == null:
		return Vector2.ZERO
	var rows: = float(Quality.target_px(vp).y) * maxf(vp.scaling_3d_scale, 0.1)
	if rows < 1.0:
		return Vector2.ZERO
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		return Vector2(min_px * cam.size / rows, 0.0)
	return Vector2(0.0, min_px * 2.0 * tan(deg_to_rad(cam.fov) * 0.5) / rows)
