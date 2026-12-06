class_name ScudLaunchFX
extends Node3D



















const CAP_THROW: = 15.0
const CAP_SIDE: = 3.2
const CAP_SPIN: = 7.0

const CAP_LIE: = 75.0
const G: = 9.8

static var _puffs: ImageTexture = null

var game: Node = null
var _cap: MeshInstance3D = null
var _cap_v: = Vector3.ZERO
var _cap_w: = Vector3.ZERO
var _cap_rest: = false
var _cap_t: = 0.0
var _ground_y: = 0.0
var _life: = 0.0
var _breath: GPUParticles3D = null


static func make(g: Node) -> ScudLaunchFX:
	var fx: = ScudLaunchFX.new()
	fx.game = g
	fx.name = "ScudLaunchFX"
	fx.top_level = true
	g.add_child(fx)
	fx.global_transform = Transform3D.IDENTITY
	return fx



static func dust_colour(g: Node) -> Color:
	if Game.winter:
		return Color(0.86, 0.88, 0.91)
	var style: int = int(g.cfg.style) if g != null and g.get("cfg") != null else MatchConfig.Style.DESERT
	match style:
		MatchConfig.Style.DESERT:
			return Color(0.74, 0.64, 0.48)
		MatchConfig.Style.GRASS:
			return Color(0.56, 0.5, 0.41)
		_:
			return Color(0.62, 0.58, 0.52)




func pop(cap: MeshInstance3D, mouth: Vector3, axis: Vector3, foot: Vector3, ground_y: float) -> void :
	_ground_y = ground_y
	var up: = axis.normalized() if axis.length_squared() > 0.01 else Vector3.UP
	if cap != null and cap.mesh != null:
		_cap = MeshInstance3D.new()
		_cap.name = "Cap"
		_cap.mesh = cap.mesh
		for i in cap.mesh.get_surface_count():
			var m: = cap.get_active_material(i)
			if m != null:
				_cap.set_surface_override_material(i, m)
		_cap.top_level = true
		add_child(_cap)
		_cap.global_transform = cap.global_transform
		var side: = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		_cap_v = up * CAP_THROW + side.normalized() * randf_range(1.2, CAP_SIDE)
		_cap_w = Vector3(randf_range(-1.0, 1.0), randf_range(-0.4, 0.4), randf_range(-1.0, 1.0)).normalized()\
		* CAP_SPIN
	_burst(mouth, up, 64, 2.2, 7.0, 19.0, 0.3, Color(0.9, 0.9, 0.9), 9.0, 2.6, 5.4)
	_burst(foot + Vector3.UP * 0.6, Vector3.UP, 30, 1.6, 4.0, 10.0, 0.82, Color(0.82, 0.82, 0.82), 7.0, 2.4, 4.4)
	_life = maxf(_life, 12.0)




func ignite(at: Vector3, ground_y: float) -> void :
	_burst(at + Vector3.UP * 0.8, Vector3.DOWN, 34, 1.6, 5.0, 12.0, 0.35, Color(0.62, 0.52, 0.44), 7.0, 2.4, 5.0)
	var foot: = Vector3(at.x, ground_y + 0.4, at.z)
	var c: = dust_colour(game)
	_burst(foot, Vector3.UP, 96, 4.0, 9.0, 21.0, 0.86, c, 14.0, 4.0, 8.5)

	_burst(foot + Vector3.UP * 2.5, Vector3.UP, 40, 3.0, 5.0, 12.0, 0.6, Color(0.66, 0.64, 0.62), 12.0, 3.4, 7.0)
	_life = maxf(_life, 18.0)



func breathe(mouth: Vector3, axis: Vector3, secs: float) -> void :
	if _puffs == null:
		_puffs = ExplosionFX.puff_atlas(128, 7313)
	var p: = _emitter(18, 4.5, false, 0.6, axis, 22.0, 0.8, 2.2, Color(0.88, 0.88, 0.88), 1.4, 3.0)
	add_child(p)
	p.global_position = mouth
	p.emitting = true
	_breath = p
	var t: = get_tree().create_timer(secs) if is_inside_tree() else null
	if t != null:
		t.timeout.connect( func():
			if is_instance_valid(p):
				p.emitting = false)
	_life = maxf(_life, secs + 6.0)


func _process(delta: float) -> void :
	_tick_cap(delta)
	_life -= delta
	if _life <= 0.0 and (_cap == null or not is_instance_valid(_cap)):
		queue_free()


func _tick_cap(delta: float) -> void :
	if _cap == null or not is_instance_valid(_cap):
		return
	if _cap_rest:
		_cap_t += delta
		if _cap_t > CAP_LIE:

			_cap.global_position.y -= delta * 0.4
			if _cap_t > CAP_LIE + 3.0:
				_cap.queue_free()
				_cap = null
		return
	_cap_v.y -= G * delta
	var xf: = _cap.global_transform
	xf.origin += _cap_v * delta
	if _cap_w.length_squared() > 1e-06:
		xf.basis = Basis(_cap_w.normalized(), _cap_w.length() * delta) * xf.basis

	if xf.origin.y <= _ground_y + 0.35 and _cap_v.y < 0.0:
		xf.origin.y = _ground_y + 0.35
		if absf(_cap_v.y) > 3.0:
			_burst(Vector3(xf.origin.x, _ground_y + 0.2, xf.origin.z), Vector3.UP, 12, 1.0, 2.0, 5.0, 0.7, 
				dust_colour(game), 4.0, 1.4, 2.6)
			if game != null and game.get("audio") != null and game.audio != null:
				game.audio.play("digger_clank", xf.origin, 0.62)
			_cap_v = Vector3(_cap_v.x * 0.35, - _cap_v.y * 0.22, _cap_v.z * 0.35)
			_cap_w *= 0.35
		else:
			_cap_rest = true

			xf.basis = Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, deg_to_rad(randf_range(70.0, 110.0)))
	_cap.global_transform = xf
	_life = maxf(_life, 1.0)





func _burst(at: Vector3, dir: Vector3, n: int, r: float, v0: float, v1: float, flat: float, col: Color, 
		life: float, s0: float, s1: float) -> void :
	if not BlackFog.fx_ok(at):
		return
	if _puffs == null:
		_puffs = ExplosionFX.puff_atlas(128, 7313)
	var p: = _emitter(n, life, true, flat, dir, 180.0 if flat > 0.5 else 30.0, v0, v1, col, s0, s1)
	(p.process_material as ParticleProcessMaterial).emission_sphere_radius = r
	add_child(p)
	p.global_position = at
	p.restart()
	p.emitting = true
	_life = maxf(_life, life + 0.5)


func _emitter(n: int, life: float, one_shot: bool, flat: float, dir: Vector3, spread: float, v0: float, 
		v1: float, col: Color, s0: float, s1: float) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.amount = n
	p.lifetime = life
	p.one_shot = one_shot
	p.explosiveness = 0.88 if one_shot else 0.0
	p.local_coords = false
	p.emitting = false
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-60.0, -10.0, -60.0), Vector3(120.0, 80.0, 120.0))
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 1.0
	pm.direction = dir.normalized()
	pm.spread = spread
	pm.flatness = flat
	pm.initial_velocity_min = v0
	pm.initial_velocity_max = v1
	pm.damping_min = 2.6
	pm.damping_max = 4.4
	var d: = Weather.dir()
	pm.gravity = Vector3(d.x, 0.0, d.y) * (0.25 + 0.5 * Weather.strength) + Vector3(0.0, 0.36, 0.0)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -8.0
	pm.angular_velocity_max = 8.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.scale_min = s0
	pm.scale_max = s1
	pm.scale_curve = ExplosionFX.ramp_curve(1.0, 2.7, 0.2, 0.5)
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.06, 0.5, 1.0])
	g.colors = PackedColorArray([Color(col.r, col.g, col.b, 0.0), Color(col.r, col.g, col.b, 0.86), 
		Color(col.r * 0.96, col.g * 0.96, col.b * 0.97, 0.62), Color(col.r, col.g, col.b, 0.0)])
	var ramp: = GradientTexture1D.new()
	ramp.gradient = g
	pm.color_ramp = ramp
	pm.color_initial_ramp = ExplosionFX.spread_ramp(0.84, 1.06)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.7
	pm.turbulence_noise_scale = 3.2
	pm.turbulence_influence_min = 0.04
	pm.turbulence_influence_max = 0.18
	p.process_material = pm
	p.draw_pass_1 = ExplosionFX.puff_quad()
	p.material_override = ExplosionFX.puff_material(_puffs)
	return p
