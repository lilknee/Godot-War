class_name NukeMissile
extends Node3D










































const CLIMB_A: = 1.6
const CLIMB_B: = 1.1


const CLIMB_TOP: = 210.0

const TILT: = 9.0


const T_FLY: = 24.0
const T_FLY_OFFMAP: = 16.0


const DIVE_FROM: = 170.0
const DIVE_ANGLE: = 72.0
const DIVE_S: = 2.4

const FLAME: = Vector2(3.0, 13.0)

const PILLAR_TOP: = 120.0


const TRAIL: = Vector4(5.5, 2.4, 42.0, 85.0)
const TRAIL_STEP: = 1.6

const LAUNCH_SND: = "res://Assets/Audio/nuke/launch.wav"


const SILO_LAYOUT: = "res://Assets/Buildings/Silo/silo_complex_layout.json"
const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")
const FLAME_SHADER: = preload("res://shaders/missile_flame.gdshader")

static var _flame_mat: ShaderMaterial = null
static var _streak_mat: ShaderMaterial = null
static var _puffs: ImageTexture = null
static var live: Array = []

var game: Node = null
var strike: Node = null


var from: = Vector3.INF
var gz: = Vector3.ZERO
var burst_h: = 52.0
var t_fly: = T_FLY

var heading: = Vector3.FORWARD

var _base0: = Vector3.ZERO
var _length: = 16.0
var _holder: Node3D = null
var _mesh: MeshInstance3D = null
var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _trail: SmokeRibbon = null
var _pillar: GPUParticles3D = null
var _fire: GPUParticles3D = null
var _last_lay: = Vector3.INF
var _lit: = false
var _clouds: = false
var _gone: = false
var _rv: Node3D = null
var _streak: MeshInstance3D = null
var _rv_light: OmniLight3D = null
var _snd: AudioStreamPlayer = null
var _bursts: Array[GPUParticles3D] = []



static func flight_time(launch: Vector3) -> float:
	return T_FLY if launch != Vector3.INF else T_FLY_OFFMAP



static func climb_at(s: float) -> float:
	s = maxf(s, 0.0)
	return CLIMB_A * s * s + CLIMB_B * s * s * s



static func climb_time(h: float) -> float:
	var lo: = 0.0
	var hi: = 30.0
	for _i in 40:
		var mid: = (lo + hi) * 0.5
		if climb_at(mid) < h:
			lo = mid
		else:
			hi = mid
	return hi





static func sky_top() -> float:
	var top: = 0.0
	for m in live:
		if not is_instance_valid(m) or bool(m.get("_gone")):
			continue
		top = maxf(top, float(m.call("_top_now")))
	return top


func _top_now() -> float:
	var s: = _s()
	if from != Vector3.INF and s < climb_time(CLIMB_TOP + _length) + 1.0:
		return from.y + CLIMB_TOP + _length + 4.0
	if s >= t_fly - DIVE_S - 1.0 and s <= t_fly:
		return gz.y + DIVE_FROM + 6.0
	return 0.0




func at(s: float) -> Vector3:
	var top: = burst_point()
	var d0: = dive_start()
	if s >= t_fly - DIVE_S:
		var k: = clampf((s - (t_fly - DIVE_S)) / DIVE_S, 0.0, 1.0)
		return d0.lerp(top, k)
	if from == Vector3.INF:
		return d0
	var h: = climb_at(s)
	var lean: = deg_to_rad(TILT) * smoothstep(2.5, 5.5, s)
	var climb: = _base0 + Vector3.UP * (h + _length) + heading * (h * tan(lean) * 0.5)
	var t_top: = climb_time(CLIMB_TOP + _length)
	if s <= t_top:
		return climb
	var k2: = clampf((s - t_top) / maxf(t_fly - DIVE_S - t_top, 0.1), 0.0, 1.0)
	var mid: = climb.lerp(d0, k2)
	mid.y += 2200.0 * sin(PI * k2)
	return mid


func burst_point() -> Vector3:
	return Vector3(gz.x, gz.y + burst_h, gz.z)



func dive_start() -> Vector3:
	var back: = Vector3( - heading.x, 0.0, - heading.z)
	var run: = (DIVE_FROM - burst_h) / tan(deg_to_rad(DIVE_ANGLE))
	return Vector3(gz.x, gz.y + DIVE_FROM, gz.z) + back * run





func setup(g: Node, n: Node, launch: Vector3, ground: Vector3, h: float) -> void :
	game = g
	strike = n
	from = launch
	gz = ground
	burst_h = h
	t_fly = flight_time(launch)
	var d: = Vector3(gz.x - from.x, 0.0, gz.z - from.z) if from != Vector3.INF else Vector3.ZERO
	if d.length() < 1.0 and g != null and g.has_method("view_up"):
		d = - (g.view_up() as Vector3)
	heading = d.normalized() if d.length() > 0.01 else Vector3.FORWARD
	name = "NukeMissile"
	top_level = true


func _ready() -> void :
	live.append(self)
	global_transform = Transform3D.IDENTITY
	if from != Vector3.INF:
		_take_missile()
		_build_climb()
	_build_dive()


func _exit_tree() -> void :
	live.erase(self)
	if is_instance_valid(_trail) and _trail.open:
		_trail.close()



func _s() -> float:
	if strike == null or not is_instance_valid(strike):
		return 0.0
	return float(strike.get("t")) - float(strike.get("released_at"))






func _take_missile() -> void :
	var silo_vis: RefCounted = null


	for c in NUKE_SILO.live:
		if c == null or not is_instance_valid(c.fac):
			continue
		var lp: Vector3 = c.launch_point()
		if Vector2(lp.x - from.x, lp.z - from.z).length() < 3.0:
			silo_vis = c.fac.get("_silo_visual")
			break
	var lay: Dictionary = KitVisual.layout_of(SILO_LAYOUT)
	var ms: Dictionary = lay.get("missile", {})
	_length = float(ms.get("length", 16.0))
	var tip: = float(ms.get("tip", -0.25)) + float(ms.get("lift", 2.9))
	var rim: = float(lay.get("rim_y", 1.0))

	_base0 = from + Vector3.UP * (tip - rim - _length)
	_holder = Node3D.new()
	_holder.name = "Body"
	_holder.top_level = true
	add_child(_holder)
	_holder.global_position = _base0
	var m: MeshInstance3D = silo_vis.take_missile() if silo_vis != null else null
	if m != null:
		var xf: = m.transform
		_holder.add_child(m)


		var base_local: Vector3 = xf.affine_inverse() * _base0
		m.transform = Transform3D(xf.basis, - (xf.basis * base_local))
		_mesh = m


func _build_climb() -> void :
	if _flame_mat == null:
		_flame_mat = ShaderMaterial.new()
		_flame_mat.shader = FLAME_SHADER
		_flame_mat.set_shader_parameter("brightness", 6.5)
	_flame = MeshInstance3D.new()
	_flame.name = "Flame"
	var q: = QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	_flame.mesh = q
	_flame.material_override = _flame_mat
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flame.set_instance_shader_parameter("seed", randf())
	_flame.set_instance_shader_parameter("power", 0.0)

	_flame.rotation = Vector3(PI, 0.0, 0.0)
	_flame.scale = Vector3(FLAME.x, FLAME.y, 1.0)
	_flame.visible = false
	_holder.add_child(_flame)
	_light = OmniLight3D.new()
	_light.name = "MotorLight"
	_light.light_color = Color(1.0, 0.68, 0.36)
	_light.omni_range = 30.0
	_light.omni_attenuation = 2.0
	_light.light_energy = 0.0
	_light.shadow_enabled = false
	_light.position = Vector3(0.0, -2.5, 0.0)
	_holder.add_child(_light)
	_trail = SmokeRibbon.make(game if game != null else self, SmokeRibbon.Kind.LAUNCH, 
		TRAIL.x, TRAIL.y, TRAIL.z, TRAIL.w)
	_pillar = _puff_emitter(false)
	add_child(_pillar)
	_fire = _puff_emitter(true)
	add_child(_fire)
	for k in 3:
		var b: = _burst_emitter(k == 0)
		add_child(b)
		_bursts.append(b)





func _puff_emitter(fire: bool) -> GPUParticles3D:
	if _puffs == null:
		_puffs = ExplosionFX.puff_atlas(128, 7177)
	var p: = GPUParticles3D.new()
	p.name = "Fire" if fire else "Pillar"
	p.amount = 34 if fire else 150
	p.lifetime = 1.4 if fire else 12.0
	p.local_coords = false
	p.emitting = false
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-60.0, -20.0, -60.0), Vector3(120.0, 120.0, 120.0))
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 2.2 if fire else 1.2
	pm.direction = Vector3.UP if fire else Vector3.DOWN
	pm.spread = 25.0 if fire else 70.0
	pm.flatness = 0.0 if fire else 0.35
	pm.initial_velocity_min = 9.0 if fire else 2.0
	pm.initial_velocity_max = 16.0 if fire else 6.5
	pm.damping_min = 3.0 if fire else 1.6
	pm.damping_max = 5.0 if fire else 2.6
	var d: = Weather.dir()
	pm.gravity = Vector3(d.x, 0.0, d.y) * (0.2 + 0.4 * Weather.strength) + Vector3(0.0, 0.55 if fire else 0.32, 0.0)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -10.0
	pm.angular_velocity_max = 10.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.scale_min = 2.4 if fire else 4.5
	pm.scale_max = 4.2 if fire else 9.0
	pm.scale_curve = ExplosionFX.ramp_curve(1.0, 1.7 if fire else 2.6, 0.25, 0.45)
	var g: = Gradient.new()
	if fire:
		g.offsets = PackedFloat32Array([0.0, 0.2, 0.6, 1.0])
		g.colors = PackedColorArray([Color(1.0, 0.92, 0.7, 0.95), Color(1.0, 0.6, 0.22, 0.85), 
			Color(0.45, 0.32, 0.25, 0.5), Color(0.3, 0.28, 0.27, 0.0)])
	else:
		g.offsets = PackedFloat32Array([0.0, 0.08, 0.5, 1.0])
		var w: = Color(0.86, 0.86, 0.87) if not Game.winter else Color(0.72, 0.73, 0.76)
		g.colors = PackedColorArray([Color(1.0, 0.8, 0.55, 0.0), Color(w.r, w.g, w.b, 0.78), 
			Color(w.r * 0.95, w.g * 0.95, w.b * 0.96, 0.6), Color(w.r, w.g, w.b, 0.0)])
	var ramp: = GradientTexture1D.new()
	ramp.gradient = g
	pm.color_ramp = ramp
	pm.color_initial_ramp = ExplosionFX.spread_ramp(0.82, 1.06)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 3.0
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.2
	p.process_material = pm
	var mat: = ExplosionFX.puff_material(_puffs)
	if fire:
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.proximity_fade_distance = 0.6
	p.draw_pass_1 = ExplosionFX.puff_quad()
	p.material_override = mat
	return p





func _burst_emitter(throat: bool) -> GPUParticles3D:
	if _puffs == null:
		_puffs = ExplosionFX.puff_atlas(128, 7177)
	var p: = GPUParticles3D.new()
	p.name = "LaunchCloud"
	p.amount = 70 if throat else 36
	p.lifetime = 16.0
	p.one_shot = true
	p.explosiveness = 0.82
	p.local_coords = false
	p.emitting = false
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-60.0, -10.0, -60.0), Vector3(120.0, 60.0, 120.0))
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 2.4 if throat else 1.0
	pm.direction = Vector3.UP
	pm.spread = 180.0 if throat else 60.0
	pm.flatness = 0.72 if throat else 0.4
	pm.initial_velocity_min = 9.0 if throat else 6.0
	pm.initial_velocity_max = 19.0 if throat else 13.0
	pm.damping_min = 3.2
	pm.damping_max = 5.0
	var d: = Weather.dir()
	pm.gravity = Vector3(d.x, 0.0, d.y) * (0.15 + 0.35 * Weather.strength) + Vector3(0.0, 0.42, 0.0)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -6.0
	pm.angular_velocity_max = 6.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.scale_min = 4.5
	pm.scale_max = 9.5
	pm.scale_curve = ExplosionFX.ramp_curve(1.0, 2.8, 0.2, 0.5)
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.05, 0.45, 1.0])
	var w: = Color(0.84, 0.84, 0.85) if not Game.winter else Color(0.74, 0.75, 0.78)
	g.colors = PackedColorArray([Color(1.0, 0.72, 0.42, 0.0), Color(w.r, w.g, w.b, 0.9), 
		Color(w.r * 0.96, w.g * 0.96, w.b * 0.97, 0.72), Color(w.r, w.g, w.b, 0.0)])
	var ramp: = GradientTexture1D.new()
	ramp.gradient = g
	pm.color_ramp = ramp
	pm.color_initial_ramp = ExplosionFX.spread_ramp(0.8, 1.05)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.8
	pm.turbulence_noise_scale = 3.5
	pm.turbulence_influence_min = 0.04
	pm.turbulence_influence_max = 0.18
	p.process_material = pm
	p.draw_pass_1 = ExplosionFX.puff_quad()
	p.material_override = ExplosionFX.puff_material(_puffs)
	return p


func _process(_delta: float) -> void :
	if strike == null or not is_instance_valid(strike) or bool(strike.get("burst")):
		_end_climb()
		_end_dive()
		return
	var s: = _s()
	if from != Vector3.INF and not _gone:
		_tick_climb(s)
	_tick_dive(s)


func _tick_climb(s: float) -> void :
	if not _lit:
		_lit = true
		_ignite()
	var h: = climb_at(s)
	var lean: = deg_to_rad(TILT) * smoothstep(2.5, 5.5, s)
	var base: = _base0 + Vector3.UP * h + heading * (h * tan(lean) * 0.5)
	if _holder != null:
		_holder.global_position = base
		var up: = (Vector3.UP * cos(lean) + heading * sin(lean)).normalized()
		_holder.global_transform.basis = Basis(Quaternion(Vector3.UP, up))


	var out_of: = base.y > from.y - 1.5
	var power: = 1.0 if s > 0.15 else s / 0.15
	if _flame != null:
		_flame.visible = out_of
		_flame.set_instance_shader_parameter("power", power)


		var room: = maxf(base.y - from.y + 0.8, 0.0)
		_flame.scale = Vector3(FLAME.x, clampf(room, 0.5, FLAME.y), 1.0)
	if _light != null:
		_light.light_energy = 4.0 * power * (0.85 + 0.15 * sin(s * 47.0))



	var rise: = base.y - from.y
	if _trail != null and is_instance_valid(_trail) and _trail.open and rise > -0.5:
		var dens: = 1.0 - smoothstep(CLIMB_TOP - 60.0, CLIMB_TOP, rise)



		dens *= smoothstep(0.0, 14.0, rise)
		if _last_lay == Vector3.INF or base.distance_to(_last_lay) >= TRAIL_STEP:
			_trail.add(base, dens)
			_last_lay = base
		else:
			_trail.head(base)
		if rise >= CLIMB_TOP:
			_trail.close()

	if _pillar != null:
		_pillar.global_position = base
		_pillar.emitting = rise > -2.0 and rise < PILLAR_TOP
	if _fire != null:
		_fire.global_position = from + Vector3.UP * 0.6
		_fire.emitting = s < 2.4
	if rise >= CLIMB_TOP + 20.0:
		_gone = true
		_end_climb()




func _ignite() -> void :
	if game != null and game.has_method("flash_light"):
		game.flash_light(from + Vector3.UP * 2.0, Color(1.0, 0.72, 0.4), 14.0)
	if not _clouds and game != null:
		_clouds = true
		var lay: Dictionary = KitVisual.layout_of(SILO_LAYOUT)
		var pts: Array = lay.get("launch", [])
		var rim: = float(lay.get("rim_y", 1.0))
		var sv: Array = lay.get("silo", [1.5, 1.0, 4.8])
		var fac_at: = from - Vector3(float(sv[0]), rim, float(sv[2]))

		for pt: Array in pts:
			var at0: = fac_at + Vector3(float(pt[0]), float(pt[1]), float(pt[2]))
			var throat: = int(pt[3]) == 0
			for b in _bursts:
				if is_instance_valid(b) and not b.emitting and (b.amount > 50) == throat:
					b.global_position = at0
					b.restart()
					b.emitting = true
					break

		for pt: Array in pts:
			var at: = fac_at + Vector3(float(pt[0]), 0.0, float(pt[2]))
			at.y = from.y - rim
			var c: = SmokeCloud.new()
			game.add_child(c)
			c.ignite(at, int(strike.get("team")) if strike != null else 0, -1, false)
			if game.has_method("register_smoke"):
				game.register_smoke(c)
	_play_roar()


func _play_roar() -> void :
	if not ResourceLoader.exists(LAUNCH_SND):
		return
	_snd = AudioStreamPlayer.new()
	_snd.stream = load(LAUNCH_SND)
	_snd.bus = MenuMusic.sfx_bus()
	var focus: Vector3 = game.camera_focus() if game != null and game.has_method("camera_focus")\
	else from
	var d: = Vector2(focus.x - from.x, focus.z - from.z).length()
	_snd.volume_db = lerpf(-2.0, -15.0, clampf(d / 260.0, 0.0, 1.0))
	add_child(_snd)
	_snd.play()


func _end_climb() -> void :
	if is_instance_valid(_holder):
		_holder.queue_free()
	_holder = null
	_flame = null
	_light = null
	if is_instance_valid(_trail) and _trail.open:
		_trail.close()
	if is_instance_valid(_pillar):
		_pillar.emitting = false
	if is_instance_valid(_fire):
		_fire.emitting = false




func _build_dive() -> void :
	if _streak_mat == null:
		_streak_mat = ShaderMaterial.new()
		_streak_mat.shader = FLAME_SHADER
		_streak_mat.set_shader_parameter("brightness", 7.5)
		_streak_mat.set_shader_parameter("core_col", Color(1.0, 0.98, 0.92))
		_streak_mat.set_shader_parameter("mid_col", Color(1.0, 0.78, 0.45))
		_streak_mat.set_shader_parameter("tail_col", Color(0.95, 0.42, 0.16))
	_rv = Node3D.new()
	_rv.name = "Warhead"
	_rv.top_level = true
	_rv.visible = false
	add_child(_rv)
	var cone: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 1.0
	cm.height = 3.4
	cm.radial_segments = 12
	cone.mesh = cm
	var sm: = StandardMaterial3D.new()
	sm.albedo_color = Color(0.12, 0.11, 0.1)
	sm.emission_enabled = true
	sm.emission = Color(1.0, 0.55, 0.25)
	sm.emission_energy_multiplier = 2.2
	cone.material_override = sm

	cone.rotation = Vector3(PI, 0.0, 0.0)
	_rv.add_child(cone)
	_streak = MeshInstance3D.new()
	var q: = QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	_streak.mesh = q
	_streak.material_override = _streak_mat
	_streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_streak.set_instance_shader_parameter("power", 1.0)
	_streak.set_instance_shader_parameter("seed", randf())

	_streak.scale = Vector3(3.0, 44.0, 1.0)
	_rv.add_child(_streak)
	_rv_light = OmniLight3D.new()
	_rv_light.light_color = Color(1.0, 0.8, 0.55)
	_rv_light.omni_range = 30.0
	_rv_light.light_energy = 0.0
	_rv_light.shadow_enabled = false
	_rv.add_child(_rv_light)


func _tick_dive(s: float) -> void :
	if _rv == null:
		return
	var t0: = t_fly - DIVE_S
	if s < t0 or s > t_fly:
		_rv.visible = false
		return
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	var p: = at(s)
	var d0: = dive_start()
	var way: = (burst_point() - d0).normalized()
	_rv.visible = true
	_rv.global_position = _flat(p, cam)
	var up_hint: = Vector3.UP if absf(way.y) < 0.98 else heading

	_rv.global_transform.basis = Basis.looking_at(way, up_hint)
	if _streak != null:

		_streak.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, - way)), _rv.global_position)\
		.scaled_local(Vector3(3.0, 44.0 * clampf((s - t0) / 0.4, 0.2, 1.0), 1.0))
	var cone: = _rv.get_child(0) as Node3D
	if cone != null:
		cone.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, way)), _rv.global_position)
	if _rv_light != null:
		_rv_light.light_energy = 8.0 * clampf((s - t0) / 0.5, 0.0, 1.0)


func _end_dive() -> void :
	if is_instance_valid(_rv):
		_rv.visible = false




func _flat(p: Vector3, cam: Camera3D) -> Vector3:
	if cam == null:
		return p
	var back: = cam.global_transform.basis.z.normalized()
	return p - back * (p - gz).dot(back)
