class_name BlastSmoke
extends SmokeCloud































































































const SPREAD: = 1.0



const HEIGHT_F: = 0.85













const BUILD_T: = 0.2










const HOLD_T: = 1.4
const FADE_T: = 9.0





const FADE_POW: = 2.5











const BLIND_MIN: = 0.68






const BLOCK_F: = 0.42




const CEIL_F: = 1.1









const N_JET: = 2.1
const N_SURGE: = 0.85
const N_BODY: = 1.0
const N_CROWN: = 0.42









const ATLAS_FRAMES: = 4
const ATLAS_PX: = 112











const TORN_LOBES: = 1.22
const TORN_BITE: = 0.53







const JET_ASPECT: = Vector2(0.78, 1.0)













const JET_LIFE: = 1.45



const PRIORITY: = -3






const REF_SPAN: = 6.0



var _radius: = 6.0
var _height: = 5.0
var _span: = 6.0
var _build_t: = BUILD_T
var _hold_t: = HOLD_T
var _fade_t: = FADE_T
var _jet_life: = JET_LIFE

var _layers: Array[GPUParticles3D] = []
var _mats: Array[StandardMaterial3D] = []
var _tints: Array[Color] = []




var _scale_curves: Array[CurveTexture] = []
var _life_ramps: Array[GradientTexture1D] = []
var _initial_ramps: Array[GradientTexture1D] = []




static var _dust_atlas: ImageTexture = null
static var _torn_atlas: ImageTexture = null


func _init() -> void :


	live = false
	set_process(false)





func build(opacity: float, surge_col: Color, body_col: Color, 
		crown_col: Color, jet_col: Color, count: int) -> void :
	if _dust_atlas == null:
		_dust_atlas = ExplosionFX.puff_atlas(ATLAS_PX, 60613, ATLAS_FRAMES)
	if _torn_atlas == null:
		_torn_atlas = ExplosionFX.puff_atlas(ATLAS_PX, 60614, ATLAS_FRAMES, 
			TORN_LOBES, TORN_BITE)
	_tints = [surge_col, body_col, crown_col, jet_col]
	_build_tuning_resources()
	var n: = maxi(count, 4)
	_add_layer(0, int(n * N_SURGE), opacity)
	_add_layer(1, int(n * N_BODY), opacity)
	_add_layer(2, int(n * N_CROWN), opacity)
	_add_layer(3, int(n * N_JET), opacity)
	visible = false


func _build_tuning_resources() -> void :
	if not _scale_curves.is_empty():
		return
	_scale_curves = [
		ExplosionFX.ramp_curve(1.0, 4.3, 0.24, 0.62), 
		ExplosionFX.ramp_curve(1.0, 3.4, 0.2, 0.52), 
		ExplosionFX.ramp_curve(1.0, 3.0, 0.2, 0.44), 
		ExplosionFX.ramp_curve(1.0, 0.34, 0.42, 0.55), 
	]
	_life_ramps = [
		_life_ramp(_tints[0], 0.8, 0.01, 1.08), 
		_life_ramp(_tints[1], 1.0, 0.03, 1.1), 
		_life_ramp(_tints[2], 0.3, 0.075, 1.07), 
		_life_ramp(_tints[3], 1.0, 0.05, 1.02), 
	]
	_initial_ramps = [
		ExplosionFX.spread_ramp(0.52, 1.1), 
		ExplosionFX.spread_ramp(0.4, 1.15), 
		ExplosionFX.spread_ramp(0.46, 0.94), 
		ExplosionFX.spread_ramp(0.62, 1.16), 
	]












func fire(at: Vector3, span: float, in_team: = -1, 
		hold_scale: = 1.0, drawn: = true) -> void :
	_span = maxf(span, 0.6)
	_radius = _span * SPREAD
	_height = _radius * HEIGHT_F

	var stretch: float = pow(clampf(_span / REF_SPAN, 0.35, 4.0), 1.0 / 3.0)
	_build_t = BUILD_T
	_hold_t = HOLD_T * stretch * maxf(hold_scale, 0.1)
	_fade_t = FADE_T * stretch
	_jet_life = JET_LIFE * stretch

	seat = at
	conceals = true
	_retire = -1.0




	team = in_team






	if is_inside_tree():
		global_position = at
	else:
		position = at
	age = 0.0
	live = true

	reach_now = reach()
	visible = drawn
	set_process(true)
	if not drawn:
		for p in _layers:
			p.emitting = false
		return

	for i in _layers.size():
		_tune(i)
		var p: = _layers[i]



		p.lifetime = _layer_life(i)
		p.emitting = false
		p.restart()
		p.emitting = true









func retire() -> void :
	if live and _retire < 0.0:
		_retire = RETIRE_T


const RETIRE_T: = 1.5
var _retire: = -1.0


func retiring() -> bool:
	return _retire >= 0.0


func douse() -> void :
	live = false
	visible = false
	set_process(false)
	for p in _layers:
		p.emitting = false




func _life() -> float:
	return _build_t + _hold_t + _fade_t





func _layer_life(which: int) -> float:
	return _jet_life if which == 3 else _life()




func _add_layer(which: int, amount: int, opacity: float) -> void :
	var jet: = which == 3
	var p: = GPUParticles3D.new()
	p.amount = maxi(amount, 2)
	p.one_shot = true
	p.emitting = false
	p.local_coords = false
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.process_material = ParticleProcessMaterial.new()
	p.draw_pass_1 = ExplosionFX.puff_quad(JET_ASPECT if jet else Vector2.ONE)








	var m: = ExplosionFX.puff_material(
		_dust_atlas if which == 1 else _torn_atlas, ATLAS_FRAMES)




	m.render_priority = (PRIORITY + 1) if jet else PRIORITY












	m.proximity_fade_distance = 0.3 if jet else 0.6
	p.material_override = m

	_mats.append(m)
	_layers.append(p)
	add_child(p)
	_tune(which)





func _tune(which: int) -> void :
	var p: = _layers[which]
	var pm: = p.process_material as ParticleProcessMaterial
	var life: = _layer_life(which)

	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.turbulence_enabled = true





	var drift: = SmokeCloud.wind * (2.0 / (life * life))

	match which:
		0:

			pm.emission_sphere_radius = _span * 0.18
			pm.direction = Vector3(0, 1, 0)
			pm.spread = 92.0


			pm.flatness = 0.93
			pm.initial_velocity_min = _radius * 2.1
			pm.initial_velocity_max = _radius * 4.0




			pm.damping_min = _radius * 1.5
			pm.damping_max = _radius * 2.7
			pm.gravity = drift + Vector3(0, 0.3, 0)
			pm.angular_velocity_min = -26.0
			pm.angular_velocity_max = 26.0







			pm.scale_min = _span * 0.11
			pm.scale_max = _span * 0.27
			pm.scale_curve = _scale_curves[which]
			pm.lifetime_randomness = 0.38
			pm.turbulence_noise_strength = 0.42
			pm.turbulence_noise_scale = 2.1
			pm.turbulence_influence_min = 0.08
			pm.turbulence_influence_max = 0.3


			pm.color_ramp = _life_ramps[which]
			pm.color_initial_ramp = _initial_ramps[which]


			p.explosiveness = 1.0
			p.position = Vector3(0.0, _height * 0.03, 0.0)
		1:

			pm.emission_sphere_radius = _span * 0.34
			pm.direction = Vector3(0, 1, 0)
			pm.spread = 74.0
			pm.flatness = 0.44
			pm.initial_velocity_min = _radius * 0.3
			pm.initial_velocity_max = _radius * 1.05
			pm.damping_min = _radius * 0.28
			pm.damping_max = _radius * 0.62
			pm.gravity = drift + Vector3(0, 0.42, 0)
			pm.angular_velocity_min = -11.0
			pm.angular_velocity_max = 11.0




			pm.scale_min = _span * 0.17
			pm.scale_max = _span * 0.38




			pm.scale_curve = _scale_curves[which]
			pm.lifetime_randomness = 0.3
			pm.turbulence_noise_strength = 0.58
			pm.turbulence_noise_scale = 1.5
			pm.turbulence_influence_min = 0.1
			pm.turbulence_influence_max = 0.34
			pm.color_ramp = _life_ramps[which]



			pm.color_initial_ramp = _initial_ramps[which]


			p.explosiveness = clampf(1.0 - 0.75 / life, 0.0, 1.0)
			p.position = Vector3(0.0, _height * 0.16, 0.0)
		2:

			pm.emission_sphere_radius = _span * 0.28
			pm.direction = Vector3(0, 1, 0)
			pm.spread = 52.0
			pm.flatness = 0.18
			pm.initial_velocity_min = _radius * 0.48
			pm.initial_velocity_max = _radius * 1.45
			pm.damping_min = _radius * 0.34
			pm.damping_max = _radius * 0.7
			pm.gravity = drift + Vector3(0, 0.66, 0)
			pm.angular_velocity_min = -8.0
			pm.angular_velocity_max = 8.0
			pm.scale_min = _span * 0.16
			pm.scale_max = _span * 0.42
			pm.scale_curve = _scale_curves[which]
			pm.lifetime_randomness = 0.42


			pm.turbulence_noise_strength = 0.86
			pm.turbulence_noise_scale = 1.1
			pm.turbulence_influence_min = 0.16
			pm.turbulence_influence_max = 0.52





			pm.color_ramp = _life_ramps[which]
			pm.color_initial_ramp = _initial_ramps[which]
			p.explosiveness = clampf(1.0 - 1.1 / life, 0.0, 1.0)
			p.position = Vector3(0.0, _height * 0.38, 0.0)
		_:








			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			pm.emission_ring_axis = Vector3(0, 1, 0)
			pm.emission_ring_radius = _span * 0.22
			pm.emission_ring_inner_radius = _span * 0.04
			pm.emission_ring_height = _span * 0.04
			pm.direction = Vector3(0, 1, 0)



			pm.spread = 21.0
			pm.flatness = 0.0















			pm.initial_velocity_min = _radius * 2.4
			pm.initial_velocity_max = _radius * 4.2



			pm.damping_min = _radius * 4.2
			pm.damping_max = _radius * 6.2




			pm.gravity = drift * 0.35 + Vector3(0, -3.4, 0)


















			pm.angular_velocity_min = -34.0
			pm.angular_velocity_max = 34.0
			pm.scale_min = _span * 0.2
			pm.scale_max = _span * 0.38




			pm.scale_curve = _scale_curves[which]
			pm.lifetime_randomness = 0.62


			pm.turbulence_noise_strength = 0.24
			pm.turbulence_noise_scale = 3.4
			pm.turbulence_influence_min = 0.02
			pm.turbulence_influence_max = 0.11


			pm.color_ramp = _life_ramps[which]
			pm.color_initial_ramp = _initial_ramps[which]









			p.explosiveness = 0.18
			p.position = Vector3(0.0, _height * 0.02, 0.0)





	var reach: = _radius * 2.6
	p.visibility_aabb = AABB(Vector3( - reach, -2.0, - reach), 
		Vector3(reach * 2.0, _height * 3.2 + 6.0, reach * 2.0))












func _life_ramp(col: Color, opacity: float, peak: float, 
		lift: float) -> GradientTexture1D:




	var pk: = clampf(peak, 0.004, 0.4)
	var rest: = 1.0 - pk
	var offs: = PackedFloat32Array([0.0, pk * 0.4, pk])
	var cols: = PackedColorArray([
		Color(col.r * 0.68, col.g * 0.68, col.b * 0.68, 0.0), 
		Color(col.r * 0.86, col.g * 0.86, col.b * 0.86, opacity * 0.74), 
		Color(col.r, col.g, col.b, opacity), 
	])



	var stops: = PackedFloat32Array([0.14, 0.32, 0.54, 0.76, 1.0])
	var alphas: = PackedFloat32Array([0.86, 0.62, 0.38, 0.17, 0.0])
	for i in stops.size():
		var f: = stops[i]
		var k: = 1.0 + (lift - 1.0) * f
		offs.append(pk + rest * f)


		cols.append(Color(minf(col.r * k, 1.0), minf(col.g * (k - 0.03 * f), 1.0), 
			minf(col.b * (k - 0.07 * f), 1.0), opacity * alphas[i]))
	var g: = Gradient.new()
	g.offsets = offs
	g.colors = cols
	var t: = GradientTexture1D.new()
	t.gradient = g
	t.width = 128
	return t
















func density() -> float:
	if age < _build_t:
		var u: = clampf(age / _build_t, 0.0, 1.0)
		return u * u * (3.0 - 2.0 * u)
	if age < _build_t + _hold_t:
		return 1.0
	var v: = clampf((age - _build_t - _hold_t) / _fade_t, 0.0, 1.0)
	return pow(1.0 - v, FADE_POW)






func reach() -> float:
	return _radius + _height










func blocks(a: Vector3, b: Vector3) -> bool:
	if not live:
		return false
	var d: = density()
	if d < BLIND_MIN:
		return false
	var r: = _radius * BLOCK_F * d
	var hit: = _closest_on(a, b, seat, _drift_axis_top())
	if hit.x >= r:
		return false
	return a.lerp(b, hit.y).y <= seat.y + _height * CEIL_F




func cover_left() -> float:
	if not live or not conceals:
		return 0.0
	var v: = 1.0 - pow(BLIND_MIN, 1.0 / FADE_POW)
	return clampf(_build_t + _hold_t + _fade_t * v - age, 0.0, 999.0)






func _drift_axis_top() -> Vector3:
	return seat + Vector3.UP * _height + SmokeCloud.wind * (age * 0.35)


func _process(delta: float) -> void :
	if not live:
		return
	age += delta
	var gone: = age >= _life()
	var k: = 1.0
	if _retire >= 0.0:
		_retire -= delta
		gone = gone or _retire <= 0.0
		k = clampf(_retire / RETIRE_T, 0.0, 1.0)
	if gone:





		live = false
		visible = false
		set_process(false)
		return











	if not visible:
		return
	var d: = clampf(density() * 1.05, 0.0, 1.0) * k

	var nk: = NightLight.smoke_at(global_position)
	for m in _mats:
		m.albedo_color = Color(nk, nk, nk, d)
