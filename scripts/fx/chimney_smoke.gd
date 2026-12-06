class_name ChimneySmoke
extends Node3D















static var enabled: = true


const LIFE: = 9.0
const PER_CHIMNEY: = 12


const RISE: = Vector2(0.45, 0.75)
const SIZE: = 0.9
const SIZE_END: = 4.6


const DRIFT: = 10.0




const TINT: = Color(0.64, 0.65, 0.69)






const ATLAS: = "res://Assets/Explosions/baked/chimney_puffs.png"
const ATLAS_SEED: = 50919
static var _atlas: Texture2D = null

var chimneys: = 0
var _p: GPUParticles3D = null

var _tops: = PackedVector3Array()
var _img: Image = null
var _pts: ImageTexture = null





static func warm() -> void :
	if _atlas == null and enabled:
		_atlas = load(ATLAS) as Texture2D if ResourceLoader.exists(ATLAS)\
		else ExplosionFX.puff_atlas(128, ATLAS_SEED)




func light(tops: PackedVector3Array, wind: Vector2) -> void :
	if tops.is_empty() or not enabled:
		return
	chimneys = tops.size()
	warm()
	var img: = Image.create(tops.size(), 1, false, Image.FORMAT_RGBF)
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	for i in tops.size():
		var t: = tops[i]
		img.set_pixel(i, 0, Color(t.x, t.y, t.z))
		lo = lo.min(t)
		hi = hi.max(t)
	var pts: = ImageTexture.create_from_image(img)
	_tops = tops.duplicate()
	_img = img
	_pts = pts

	_p = GPUParticles3D.new()
	_p.amount = tops.size() * PER_CHIMNEY
	_p.lifetime = LIFE
	_p.preprocess = LIFE
	_p.local_coords = false
	_p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	var pad: = DRIFT + SIZE_END * 2.0
	_p.visibility_aabb = AABB(lo - Vector3(pad, 1.0, pad), 
		hi - lo + Vector3(pad * 2.0, 14.0, pad * 2.0))

	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINTS
	pm.emission_point_texture = pts
	pm.emission_point_count = tops.size()
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 8.0
	pm.initial_velocity_min = RISE.x
	pm.initial_velocity_max = RISE.y
	var w: = wind.normalized() if wind.length_squared() > 1e-06 else Vector2(1.0, 0.0)
	pm.gravity = Vector3(w.x, 0.0, w.y) * (DRIFT * 2.0 / (LIFE * LIFE))\
	+ Vector3(0.0, 0.04, 0.0)
	pm.damping_min = 0.02
	pm.damping_max = 0.08
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -8.0
	pm.angular_velocity_max = 8.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.lifetime_randomness = 0.3
	pm.scale_min = SIZE * 0.8
	pm.scale_max = SIZE * 1.2
	pm.scale_curve = ExplosionFX.ramp_curve(1.0, SIZE_END / SIZE, 0.1, 0.6)
	pm.color_ramp = _ramp()
	pm.color_initial_ramp = ExplosionFX.spread_ramp(0.92, 1.04)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.25
	pm.turbulence_noise_scale = 3.0
	pm.turbulence_influence_min = 0.03
	pm.turbulence_influence_max = 0.12
	_p.process_material = pm

	var mat: = ExplosionFX.puff_material(_atlas)
	mat.albedo_color = TINT
	mat.proximity_fade_distance = 0.6
	_p.draw_pass_1 = ExplosionFX.puff_quad()
	_p.material_override = mat
	_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_p)






func douse(top: Vector3) -> bool:
	if _img == null or _pts == null:
		return false
	for i in _tops.size():
		if _tops[i].y > -100.0 and _tops[i].distance_squared_to(top) < 0.36:
			_tops[i] = Vector3(_tops[i].x, -500.0, _tops[i].z)
			_img.set_pixel(i, 0, Color(_tops[i].x, _tops[i].y, _tops[i].z))
			_pts.update(_img)
			chimneys -= 1
			return true
	return false




static func _ramp() -> GradientTexture1D:
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.1, 0.45, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.5), 
		Color(1, 1, 1, 0.3), Color(1, 1, 1, 0.0)])
	var t: = GradientTexture1D.new()
	t.gradient = g
	return t


func summary() -> String:
	return "chimney smoke: %d chimneys, %d puffs" % [chimneys, _p.amount if _p != null else 0]
