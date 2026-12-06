class_name Snowfall
extends Node3D













































const MARGIN: = 26.0
const SNAP: = 12.0



const CEILING: = 30.0



const FLOOR: = -3.0


















const NEAR_N: = [434, 929, 1650, 2477]
const HAZE_N: = [0, 2477, 4952, 7429]




const FALL_NEAR: = 2.3
const FALL_HAZE: = 1.7


const DRIFT: = 1.5

















const SIZE_NEAR: = Vector2(0.1801, 0.3285)



const SIZE_HAZE: = Vector2(0.0805, 0.1484)









const WIND_SPEED: = 2.628














var wind: = Weather.dir() * WIND_SPEED







var size_scale: = 1.0
var density: = 1.0
var speed: = 1.0
var alpha: = 1.0

var _near: GPUParticles3D = null
var _haze: GPUParticles3D = null



var _layers: Array[Dictionary] = []
var _at: = Vector3.ZERO
var _reach: = 40.0
static var _flake: ImageTexture = null








const SNOW_ROW: = [0, 0, 0, 1, 2, 3, 3, 3]


func setup(preset: int) -> void :
	var row: int = SNOW_ROW[clampi(preset, 0, SNOW_ROW.size() - 1)]
	var p: = clampi(row, 0, NEAR_N.size() - 1)



	wind = Weather.dir() * WIND_SPEED
	_layers.clear()
	_near = _layer(NEAR_N[p], FALL_NEAR, SIZE_NEAR, 0.92, 0.0)




	if HAZE_N[p] > 0:
		_haze = _layer(HAZE_N[p], FALL_HAZE, SIZE_HAZE, 0.4, 0.35)





func follow(at: Vector3, view_m: float) -> void :
	var want: = view_m * 0.75 + MARGIN


	var snapped: = Vector3(snappedf(at.x, SNAP), 0.0, snappedf(at.z, SNAP))
	if snapped.is_equal_approx(_at) and absf(want - _reach) < 4.0:
		return
	_at = snapped
	_reach = want
	position = Vector3(snapped.x, at.y + (CEILING + FLOOR) * 0.5, snapped.z)
	var ext: = Vector3(_reach, (CEILING - FLOOR) * 0.5, _reach)
	for e in [_near, _haze]:
		if e == null:
			continue
		var pm: ParticleProcessMaterial = e.process_material
		pm.emission_box_extents = ext




		e.visibility_aabb = AABB( - ext, ext * 2.0)

















func set_size(k: float) -> void :
	size_scale = maxf(k, 0.02)
	_apply(false)



func set_density(k: float) -> void :
	density = maxf(k, 0.0)
	_apply(true)






func set_speed(k: float) -> void :
	speed = clampf(k, 0.05, 6.0)
	_apply(true)





func set_alpha(k: float) -> void :
	alpha = clampf(k, 0.0, 1.0)
	_apply(false)


func _apply(restart: bool) -> void :
	for L in _layers:
		var e: GPUParticles3D = L["node"]
		if e == null:
			continue
		var mat: StandardMaterial3D = e.material_override
		var quad: QuadMesh = e.draw_pass_1
		var base: Vector2 = L["size"]







		quad.size = Vector2.ONE * (base.y * size_scale)
		var pm: ParticleProcessMaterial = e.process_material
		pm.scale_min = base.x / base.y
		pm.scale_max = 1.0
		mat.albedo_color.a = float(L["alpha"]) * alpha
		if not restart:
			continue
		var fall: float = float(L["fall"]) * speed
		pm.initial_velocity_min = fall * 0.8
		pm.initial_velocity_max = fall * 1.25
		e.lifetime = (CEILING - FLOOR) / maxf(fall, 0.05)
		e.preprocess = e.lifetime
		e.amount = maxi(1, int(round(float(L["amount"]) * density)))
		e.restart()






func take_wind() -> void :
	wind = Weather.dir() * WIND_SPEED
	for e in [_near, _haze]:
		if e == null:
			continue
		var pm: ParticleProcessMaterial = e.process_material
		pm.direction = Vector3(wind.x, -1.0, wind.y).normalized()
		pm.gravity = Vector3(wind.x * DRIFT * 0.25, -0.35, wind.y * DRIFT * 0.25)




func set_tint(k: float) -> void :
	for L in _layers:
		var e: GPUParticles3D = L["node"]
		if e == null:
			continue
		var mat: StandardMaterial3D = e.material_override
		var a: = mat.albedo_color.a
		mat.albedo_color = Color(0.97 * k, 0.98 * k, 1.0 * k, a)





func set_falling(on: bool) -> void :
	for e in [_near, _haze]:
		if e != null:
			e.emitting = on





func _layer(n: int, fall: float, size: Vector2, a0: float, 
		depth_off: float) -> GPUParticles3D:
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(_reach, (CEILING - FLOOR) * 0.5, _reach)
	pm.direction = Vector3(wind.x, -1.0, wind.y).normalized()
	pm.spread = 8.0
	pm.initial_velocity_min = fall * 0.8
	pm.initial_velocity_max = fall * 1.25






	pm.gravity = Vector3(wind.x * DRIFT * 0.25, -0.35, wind.y * DRIFT * 0.25)


	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.55
	pm.turbulence_noise_scale = 2.4
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.22

	pm.scale_min = size.x / size.y
	pm.scale_max = 1.0
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -60.0
	pm.angular_velocity_max = 60.0



	pm.color = Color(1.0, 1.0, 1.0, 1.0)

	var mat: = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA




	mat.albedo_color = Color(0.97, 0.98, 1.0, 1.0)

	var nk: = NightLight.flake_k()
	mat.albedo_color = Color(0.97 * nk, 0.98 * nk, 1.0 * nk, 1.0)
	mat.albedo_texture = _flake_texture()
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES














	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	mat.disable_receive_shadows = true


	mat.proximity_fade_enabled = true
	mat.proximity_fade_distance = 0.35 + depth_off

	var qm: = QuadMesh.new()
	qm.size = Vector2.ONE

	var e: = GPUParticles3D.new()
	e.name = "Flakes%d" % n
	e.amount = n




	e.lifetime = (CEILING - FLOOR) / fall
	e.preprocess = e.lifetime
	e.process_material = pm
	e.draw_pass_1 = qm
	e.material_override = mat
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	e.local_coords = false
	e.fixed_fps = 30
	e.interpolate = true
	add_child(e)
	_layers.append({"node": e, "amount": n, "fall": fall, "size": size, 
		"alpha": a0})



	_apply(false)
	return e








static func _flake_texture() -> ImageTexture:
	if _flake != null:
		return _flake
	var n: = 32
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c: = (float(n) - 1.0) * 0.5
	for y in n:
		for x in n:
			var d: = Vector2(float(x) - c, float(y) - c).length() / (c * 0.92)
			var a: = clampf(1.0 - d, 0.0, 1.0)



			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a * a))
	_flake = ImageTexture.create_from_image(img)
	return _flake
