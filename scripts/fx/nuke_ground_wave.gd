class_name NukeGroundWave
extends Node3D

































const PROCESS: = "res://shaders/nuke_ground_wave.gdshader"
const DRAW: = "res://shaders/nuke_ground_wave_draw.gdshader"
const DIR: = "res://Assets/Explosions/collapse/"

const TAKES: Array[int] = [1, 4]


const PLUMES: = 640





const SIZE: = Vector2(1.45, 0.95)
const RATE: = 2.6


const CLIP_START: = 1.3
const CLIP_END: = 11.0



const BURST: = 0.55
const HAZE: = 0.17
const OUT_SPEED: = Vector2(46.0, 15.0)
const OUT_TAU: = 0.7



const PRIORITY: = Vector2i(-1, 1)

static var enabled: = not UserArgs.args.has("--nonukegroundwave")

var _emitters: Array[GPUParticles3D] = []
var _process: Array[ShaderMaterial] = []
var plumes: = 0




static func atlas_json(style: String, n: int) -> String:
	for s in [style, ExplosionFX.lender(style), "snow"]:
		if s == "":
			continue
		var p: = DIR + "bc_%s_%d.json" % [s, n]
		if FileAccess.file_exists(p) and ResourceLoader.exists(p.get_basename() + ".png"):
			return p
	return ""





static func prefetch(style: String) -> Array:
	var out: Array = []
	if not enabled:
		return out
	for n in TAKES:
		var j: = atlas_json(style, n)
		if j == "":
			continue
		for p in [j.get_basename() + ".png", j.get_basename() + "_depth.png"]:
			if ResourceLoader.exists(p) and ResourceLoader.load_threaded_request(p) == OK:
				out.append(p)
	return out








func fire(gz: Vector3, burst_h: float, shock: Vector4, r_min: float, r_end: float, 
		map_half: float, seed_v: int, k_size: float, share: float) -> bool:
	if not enabled:
		return false
	var style: String = ExplosionFX.plate_style
	var each: = int(round(PLUMES * clampf(share, 0.0, 1.0) / float(TAKES.size())))
	if each <= 0:
		return false
	var w: = Weather.dir() * (0.5 + 2.4 * Weather.strength)
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	var reach: = r_end + OUT_SPEED.x * OUT_TAU * k_size + 80.0
	var k: = 0
	var fwd: = _view_fwd()
	for n in TAKES:
		var j: = atlas_json(style, n)
		if j == "":
			continue
		for side in [1.0, -1.0]:
			_emit(j, style, n, side, each, gz, burst_h, shock, r_min, r_end, map_half, 
				(seed_v * 31 + k * 977) & 2147483647, k_size, w, quad, reach, fwd)
		plumes += each
		k += 1
	return not _emitters.is_empty()




func _emit(j: String, style: String, n: int, side: float, each: int, gz: Vector3, 
		burst_h: float, shock: Vector4, r_min: float, r_end: float, map_half: float, 
		seed_v: int, k_size: float, w: Vector2, quad: QuadMesh, reach: float, 
		fwd: Vector2) -> bool:
	var draw: = _draw_mat(j, style)
	if draw == null:
		return false
	draw.render_priority = PRIORITY.x if side > 0.0 else PRIORITY.y
	var mat: = ShaderMaterial.new()
	mat.shader = load(PROCESS)
	mat.set_shader_parameter(&"centre", gz)
	mat.set_shader_parameter(&"shock", shock)
	mat.set_shader_parameter(&"burst_h", burst_h)
	mat.set_shader_parameter(&"r_min", r_min)
	mat.set_shader_parameter(&"r_end", r_end)
	mat.set_shader_parameter(&"count", each)
	mat.set_shader_parameter(&"size", SIZE * k_size)
	mat.set_shader_parameter(&"rate", RATE)
	mat.set_shader_parameter(&"clip_start", CLIP_START)
	mat.set_shader_parameter(&"clip_end", CLIP_END)
	mat.set_shader_parameter(&"out_speed", OUT_SPEED * k_size)
	mat.set_shader_parameter(&"out_tau", OUT_TAU)
	mat.set_shader_parameter(&"wind", Vector3(w.x, 0.0, w.y))
	mat.set_shader_parameter(&"map_half", map_half)
	mat.set_shader_parameter(&"burst", BURST)
	mat.set_shader_parameter(&"haze", HAZE)
	mat.set_shader_parameter(&"side", side)
	mat.set_shader_parameter(&"view_fwd", fwd)
	var p: = GPUParticles3D.new()
	p.name = "GroundWave%d%s" % [n, "Far" if side > 0.0 else "Near"]
	p.amount = each


	p.lifetime = NukeStrike.front_time(r_end) + CLIP_END / RATE * sqrt(SIZE.x * k_size) + 2.0
	p.one_shot = true
	p.explosiveness = 1.0
	p.local_coords = false
	p.fixed_fps = 0
	p.interpolate = false
	p.use_fixed_seed = true

	p.seed = seed_v
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.process_material = mat
	p.draw_pass_1 = quad
	p.material_override = draw
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	p.visibility_aabb = AABB(Vector3( - reach, -10.0, - reach), Vector3(reach * 2.0, 100.0, reach * 2.0))
	add_child(p)
	p.global_position = gz
	p.emitting = true
	p.restart()
	_emitters.append(p)
	_process.append(mat)
	return true




func _view_fwd() -> Vector2:
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return Vector2(0.0, -1.0)
	var f: = - cam.global_transform.basis.z
	var v: = Vector2(f.x, f.z)
	return v.normalized() if v.length() > 0.001 else Vector2(0.0, -1.0)



func set_view() -> void :
	if _process.is_empty():
		return
	var fwd: = _view_fwd()
	for m in _process:
		m.set_shader_parameter(&"view_fwd", fwd)





func _draw_mat(json: String, style: String) -> ShaderMaterial:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json))
	if not (parsed is Dictionary):
		return null
	var meta: Dictionary = parsed
	var base: = json.get_basename()
	var sheet: Texture2D = load(FxSheets.path(base + ".png"))
	if sheet == null:
		return null
	var depth: Texture2D = load(FxSheets.path(base + "_depth.png")) if ResourceLoader.exists(base + "_depth.png")\
	else null
	var takes: Array = meta.get("takes", [])
	var t0: Dictionary = takes[0] if not takes.is_empty() else {}
	var uv: Array = t0.get("anchor_uv", [0.5, 0.5])
	var times: = PackedFloat32Array()
	for tt: Variant in meta.get("times", []):
		times.append(float(tt))
	var frames: = times.size()
	times.resize(48)
	var m: = ShaderMaterial.new()
	m.shader = load(DRAW)
	m.set_shader_parameter(&"sheet", sheet)
	m.set_shader_parameter(&"grid", Vector2(float(meta.get("cols", 12)), float(meta.get("rows", 4))))
	m.set_shader_parameter(&"cell_px", float(meta.get("cell", 384)))
	m.set_shader_parameter(&"frames", float(mini(frames, 48)))
	m.set_shader_parameter(&"times", times)
	m.set_shader_parameter(&"anchor", Vector2(float(uv[0]), float(uv[1])))
	m.set_shader_parameter(&"cell_m", float(t0.get("cell_m", 58.0)))
	m.set_shader_parameter(&"has_depth", depth != null and bool(t0.get("depth", false)))
	if depth != null:
		m.set_shader_parameter(&"depth_sheet", depth)
	m.set_shader_parameter(&"depth_m", float(meta.get("depth_m", 18.0)))


	var taken_from: = base.get_file().split("_")[1]
	if taken_from != style and style != "":
		ExplosionFX.set_regrade(m, &"strike", ExplosionFX.regrade_amount
			if ExplosionFX.lender(style) == taken_from else 0.0)
	return m



func live() -> bool:
	for p in _emitters:
		if is_instance_valid(p) and p.emitting:
			return true
	return false
