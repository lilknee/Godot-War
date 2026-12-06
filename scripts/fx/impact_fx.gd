class_name ImpactFX
extends Node3D























const SHEET: = "res://Assets/Bullet impacts/baked/impact_sheet.png"
const MANIFEST: = "res://Assets/Bullet impacts/baked/hole_manifest.json"



const DECAL_LAYER: = 1 << 19

const HOLES: = 96




const BURSTS: = 32


const HOLE_FADE: = 1.2




const COOL_TIME: = 7.0
const FRESH_TINT: = Color(0.5, 0.46, 0.42)
const COOL_TINT: = Color(0.27, 0.28, 0.3)



const COOL_REFRESH: = 0.1





const BURST_SIZE: = 1.25
const HOLE_SIZE: = 0.56
const HOLE_DEPTH: = 0.34

var _bursts: Array[MeshInstance3D] = []
var _burst_mats: Array[ShaderMaterial] = []
var _burst_age: PackedFloat32Array = PackedFloat32Array()
var _burst_i: = 0
var _sheet_grid: = Vector2(3, 2)
var _sheet_ease: = 1.0
var _sheet_dur: = 0.25

var _holes: Array[Decal] = []
var _hole_age: PackedFloat32Array = PackedFloat32Array()
var _hole_i: = 0


const SCARS: = 40
const SCAR_SIZE: = 0.8
const SCAR_TINT: = Color(0.34, 0.33, 0.33)
var _scars: Array[Decal] = []
var _scar_i: = 0









var hole_cap: = HOLES
var _cool_refresh_t: = 0.0

var _have_sheet: = false
var _have_holes: = false
var _hole_kinds: = 0


func setup() -> void :

	FxPin.pin(self)
	_build_bursts()
	_build_holes()


func _build_bursts() -> void :
	var tex: Texture2D = load(SHEET) if ResourceLoader.exists(SHEET) else null
	if tex == null:
		push_warning("ImpactFX: no strike sheet at %s -- run " % SHEET
			+ "tools/bake_impact.py --flipbook. Strikes fall back to sparks.")
		return
	_have_sheet = true



	var meta_path: = SHEET.get_basename() + ".json"
	if FileAccess.file_exists(meta_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
		if parsed is Dictionary:
			_sheet_grid = Vector2(parsed.get("cols", 3), parsed.get("rows", 2))
			_sheet_ease = parsed.get("ease", 1.0)
			_sheet_dur = parsed.get("duration", 0.25)

	var shader: Shader = load("res://shaders/explosion_flipbook.gdshader")
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	for i in BURSTS:
		var mat: = ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("sheet", tex)
		mat.set_shader_parameter("grid", _sheet_grid)




		mat.set_shader_parameter("upright", false)
		mat.set_shader_parameter("ease", _sheet_ease)










		mat.set_shader_parameter("fire_energy", 1.0)
		mat.set_shader_parameter("fire_lo", 0.62)
		mat.set_shader_parameter("fire_hi", 0.95)
		mat.set_shader_parameter("white_lo", 1.6)
		mat.set_shader_parameter("white_hi", 1.9)
		mat.set_shader_parameter("smoke_tint", Vector3(1.0, 1.0, 1.0))
		mat.set_shader_parameter("density", 0.95)



		mat.set_shader_parameter("soft_dist", 0.22)
		mat.set_shader_parameter("progress", 1.0)
		mat.set_shader_parameter("fade", 0.0)

		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3.ONE * -1.0, Vector3.ONE * 2.0)
		mi.visible = false
		add_child(mi)
		_bursts.append(mi)
		_burst_mats.append(mat)
		_burst_age.append(-1.0)


func _build_holes() -> void :
	var albedo: Array[Texture2D] = []
	var normal: Array[Texture2D] = []
	if FileAccess.file_exists(MANIFEST):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
		if parsed is Dictionary:
			for d in parsed.get("decals", []):
				var a: = _tex("res://" + str(d.get("albedo", "")))
				if a == null:
					continue
				albedo.append(a)
				normal.append(_tex("res://" + str(d.get("normal", ""))))
	if albedo.is_empty():
		push_warning("ImpactFX: no bullet-hole decals -- run "
			+ "tools/bake_impact.py --decals. Hits leave no marks.")
		return
	_have_holes = true
	_hole_kinds = albedo.size()

	for i in HOLES:
		var d: = Decal.new()
		var k: = i % albedo.size()
		d.texture_albedo = albedo[k]
		if normal[k] != null:
			d.texture_normal = normal[k]
		d.albedo_mix = 1.0
		d.cull_mask = 1048575 & ~ DECAL_LAYER


		d.upper_fade = 0.6
		d.lower_fade = 1.4
		d.normal_fade = 0.35
		d.visible = false
		add_child(d)
		_holes.append(d)
		_hole_age.append(-1.0)
	for i in SCARS:
		var d: = Decal.new()
		var k: = (i * 7 + 3) % albedo.size()
		d.texture_albedo = albedo[k]
		if normal[k] != null:
			d.texture_normal = normal[k]
		d.albedo_mix = 1.0
		d.cull_mask = 1048575 & ~ DECAL_LAYER
		d.upper_fade = 0.6
		d.lower_fade = 1.4
		d.normal_fade = 0.35
		d.visible = false
		add_child(d)
		_scars.append(d)


func _tex(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null









func strike(at: Vector3, normal: Vector3, scale: = 1.0, burst: = true) -> void :
	if normal.length_squared() < 0.001:
		normal = Vector3.UP
	normal = normal.normalized()
	if _have_sheet and burst:




		_fire_burst(at + normal * 0.22, scale)
	if _have_holes:
		_stamp_hole(at, normal, scale)






func dust(at: Vector3, normal: Vector3, scale: float, roll: float) -> void :
	if not _have_sheet:
		return
	var n: = normal.normalized() if normal.length_squared() > 0.001 else Vector3.UP
	_burst_at(at + n * 0.22, BURST_SIZE * scale, roll)


func _fire_burst(at: Vector3, scale: float) -> void :

	var s: = BURST_SIZE * scale * randf_range(0.82, 1.24)
	_burst_at(at, s, randf_range(0.0, TAU))


func _burst_at(at: Vector3, s: float, roll: float) -> void :
	var i: = _burst_i
	_burst_i = (_burst_i + 1) % _bursts.size()
	var mi: = _bursts[i]

	TunnelNet.relayer(mi, TunnelNet.fx_layer(at))
	mi.global_position = at
	mi.scale = Vector3.ONE * s
	mi.visible = true
	_burst_age[i] = 0.0
	var mat: = _burst_mats[i]
	mat.set_shader_parameter("progress", 0.0)
	mat.set_shader_parameter("fade", 1.0)



	mat.set_shader_parameter("roll", roll)





func _stamp_hole(at: Vector3, normal: Vector3, scale: float) -> void :
	var i: = _hole_i
	_hole_i = (_hole_i + 1) % maxi(mini(hole_cap, _holes.size()), 1)
	var d: = _holes[i]
	TunnelNet.relayer(d, TunnelNet.fx_layer(at))
	var s: = HOLE_SIZE * scale * randf_range(0.72, 1.18)
	d.size = Vector3(s, HOLE_DEPTH, s)


	var up: = normal
	var ref: = Vector3.UP if absf(up.dot(Vector3.UP)) < 0.92 else Vector3.FORWARD
	var right: = ref.cross(up).normalized()
	var fwd: = up.cross(right)
	d.global_transform = Transform3D(Basis(right, up, fwd), at + normal * 0.02)
	d.rotate_object_local(Vector3.UP, randf_range(0.0, TAU))

	d.modulate = FRESH_TINT
	d.visible = true
	_hole_age[i] = 0.0






func scar(at: Vector3, normal: Vector3, size: float, roll: float, _due: = 0.0) -> void :
	if not _have_holes or _scars.is_empty():
		return
	var live: = clampi(hole_cap / 2, 4, _scars.size())
	var i: = _scar_i % live
	_scar_i = (_scar_i + 1) % live
	var d: = _scars[i]
	TunnelNet.relayer(d, TunnelNet.fx_layer(at))
	var n: = normal.normalized() if normal.length_squared() > 0.001 else Vector3.UP
	var s: = HOLE_SIZE * SCAR_SIZE * clampf(size, 0.5, 1.2)
	d.size = Vector3(s, HOLE_DEPTH, s)
	var ref: = Vector3.UP if absf(n.dot(Vector3.UP)) < 0.92 else Vector3.FORWARD
	var right: = ref.cross(n).normalized()
	var fwd: = n.cross(right)
	d.global_transform = Transform3D(Basis(right, n, fwd), at + n * 0.02)
	d.rotate_object_local(Vector3.UP, roll)
	d.modulate = SCAR_TINT
	d.visible = true




func has_strike_sheet() -> bool:
	return _have_sheet



func summary() -> String:
	if not _have_sheet and not _have_holes:
		return "impacts OFF (run tools/bake_impact.py)"
	return "impacts %s + %s" % [
		"strike sheet" if _have_sheet else "no strike sheet", 
		"%d hole decals" % _hole_kinds if _have_holes else "no hole decals"]


func clear() -> void :
	for i in _holes.size():
		_holes[i].visible = false
		_hole_age[i] = -1.0
	for d in _scars:
		d.visible = false
	for i in _bursts.size():
		_bursts[i].visible = false
		_burst_age[i] = -1.0
	_cool_refresh_t = 0.0




func _process(delta: float) -> void :
	for i in _bursts.size():
		if _burst_age[i] < 0.0:
			continue
		_burst_age[i] += delta
		var u: float = _burst_age[i] / _sheet_dur
		if u >= 1.0:
			_bursts[i].visible = false
			_burst_age[i] = -1.0
			continue
		_burst_mats[i].set_shader_parameter("progress", u)



		_burst_mats[i].set_shader_parameter("fade", 
			1.0 if u < 0.42 else (1.0 - u) / 0.58)

	_cool_refresh_t -= delta
	var refresh_cooling: = _cool_refresh_t <= 0.0
	if refresh_cooling:
		_cool_refresh_t = COOL_REFRESH

	for i in _holes.size():
		if _hole_age[i] < 0.0:
			continue
		_hole_age[i] += delta
		var d: = _holes[i]






		if refresh_cooling and _hole_age[i] < COOL_TIME:
			var k: = clampf(_hole_age[i] / COOL_TIME, 0.0, 1.0)
			var c: = FRESH_TINT.lerp(COOL_TINT, k)
			d.modulate = Color(c.r, c.g, c.b, d.modulate.a)



		var live: int = maxi(mini(hole_cap, _holes.size()), 1)
		var ahead: = (i - _hole_i + live) % live
		if ahead > 3:
			continue


		d.modulate.a = maxf(0.0, d.modulate.a - delta / HOLE_FADE)
