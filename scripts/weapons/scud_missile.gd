class_name ScudMissile
extends Node3D



































const IGNITE_S: = 1.45
const EJECT_V: = 16.0
const G: = 9.8
const COAST_TILT: = 4.0

const ACCEL: = 18.0
const LEAN: = 22.0
const CLIMB_TOP: = 240.0

const DIVE_FROM: = 190.0
const DIVE_ANGLE: = 74.0
const DIVE_S: = 2.3

const FLAME: = Vector2(2.6, 12.0)

const TRAIL: = Vector4(4.4, 2.1, 40.0, 75.0)
const TRAIL_STEP: = 1.4





const LETHAL: = TosCookoff.LETHAL_2
const BLAST: = TosCookoff.BLAST_2

const SAFE: = BLAST + 22.0


const ROAR: = "res://Assets/Audio/nuke/launch.wav"
const FLAME_SHADER: = preload("res://shaders/missile_flame.gdshader")
const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")


signal detonated(where: Vector3, normal: Vector3)

static var _flame_mat: ShaderMaterial = null
static var _streak_mat: ShaderMaterial = null
static var _puffs: ImageTexture = null
static var _scene: PackedScene = null

static var live: Array = []

var game: Node = null
var shooter = null
var team: = 0
var net_cosmetic: = false


var from: = Vector3.ZERO
var up0: = Vector3.UP
var target: = Vector3.ZERO
var t_fly: = 20.0

var s: = 0.0
var heading: = Vector3.FORWARD
var landed: = false
var lit: = false

var climbs: = true

var _body: Node3D = null
var _length: = 10.67
var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _fire: GPUParticles3D = null
var _trail: SmokeRibbon = null
var _last_lay: = Vector3.INF
var _gone: = false
var _rv: Node3D = null
var _streak: MeshInstance3D = null
var _rv_light: OmniLight3D = null
var _roar: AudioStreamPlayer = null
var _fall_on: = false

var _blew: = false



static func flight_time(d: float) -> float:
	return clampf(16.0 + d / 50.0, 18.0, 34.0)



static func throw_at(t: float) -> float:
	return EJECT_V * t - 0.5 * G * t * t




func setup(g: Node, by, in_team: int, at: Vector3, axis: Vector3, to: Vector3, fly: float, age: = 0.0) -> void :
	game = g
	shooter = by
	team = in_team
	from = at
	up0 = axis.normalized() if axis.length_squared() > 0.01 else Vector3.UP
	target = to
	t_fly = fly
	s = maxf(age, 0.0)
	var d: = Vector3(to.x - at.x, 0.0, to.z - at.z)
	heading = d.normalized() if d.length() > 0.5 else Vector3.FORWARD
	name = "ScudMissile"
	top_level = true


func _ready() -> void :
	live.append(self)
	global_transform = Transform3D.IDENTITY


	CondensationDomeFX.mark_scud(target)
	if climbs:
		_build_body()
	else:
		_gone = true
	_build_dive()
	lit = s >= IGNITE_S
	if lit:
		_light_up(false)


func _exit_tree() -> void :
	live.erase(self)
	if is_instance_valid(_trail) and _trail.open:
		_trail.close()


	if not _blew:
		CondensationDomeFX.unmark_scud(target)



static func sky_top() -> float:
	var top: = 0.0
	for m in live:
		if not is_instance_valid(m):
			continue
		top = maxf(top, float(m.call("_top_now")))
	return top


func _top_now() -> float:
	if not _gone:
		return from.y + CLIMB_TOP + _length + 6.0
	if s >= t_fly - DIVE_S - 1.0:
		return target.y + DIVE_FROM + 8.0
	return 0.0





static func lean_at(t: float) -> float:
	if t < IGNITE_S:
		return deg_to_rad(COAST_TILT) * smoothstep(0.35, IGNITE_S, t)
	return deg_to_rad(COAST_TILT + (LEAN - COAST_TILT) * smoothstep(0.8, 6.5, t - IGNITE_S))



static func rise_at(t: float) -> float:
	if t < IGNITE_S:
		return throw_at(t)
	var u: = t - IGNITE_S
	var v_i: = EJECT_V - G * IGNITE_S
	return throw_at(IGNITE_S) + v_i * u + 0.5 * ACCEL * u * u



func climb_at(t: float) -> Transform3D:
	var h: = rise_at(t)
	var lean: = lean_at(t)
	var at: = from + up0 * h + heading * (h * tan(lean) * 0.5)
	var ax: = (up0 * cos(lean) + heading * sin(lean)).normalized()
	return Transform3D(Basis(Quaternion(Vector3.UP, ax)), at)



func dive_start() -> Vector3:
	var back: = Vector3( - heading.x, 0.0, - heading.z)
	return Vector3(target.x, target.y + DIVE_FROM, target.z) + back * (DIVE_FROM / tan(deg_to_rad(DIVE_ANGLE)))




func _build_body() -> void :
	if _scene == null and ResourceLoader.exists(ScudHull.MISSILE_SCENE):
		_scene = load(ScudHull.MISSILE_SCENE) as PackedScene
	_body = Node3D.new()
	_body.name = "Body"
	_body.top_level = true
	add_child(_body)
	if _scene != null:
		var m: = _scene.instantiate() as Node3D
		_length = float(m.get_meta(&"length", _length))
		_body.add_child(m)
	if _flame_mat == null:
		_flame_mat = ShaderMaterial.new()
		_flame_mat.shader = FLAME_SHADER
		_flame_mat.set_shader_parameter("brightness", 6.0)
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
	_body.add_child(_flame)
	_light = OmniLight3D.new()
	_light.name = "MotorLight"
	_light.light_color = Color(1.0, 0.68, 0.38)
	_light.omni_range = 34.0
	_light.omni_attenuation = 2.0
	_light.light_energy = 0.0
	_light.shadow_enabled = false
	_light.position = Vector3(0.0, -3.0, 0.0)
	_body.add_child(_light)
	_fire = _fire_emitter()
	add_child(_fire)
	_body.global_transform = climb_at(s)



func _fire_emitter() -> GPUParticles3D:
	if _puffs == null:
		_puffs = ExplosionFX.puff_atlas(128, 7313)
	var p: = GPUParticles3D.new()
	p.name = "Ignition"
	p.amount = 46
	p.lifetime = 2.6
	p.one_shot = true
	p.explosiveness = 0.85
	p.local_coords = false
	p.emitting = false
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-30.0, -30.0, -30.0), Vector3(60.0, 60.0, 60.0))
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 1.4
	pm.direction = Vector3.DOWN
	pm.spread = 70.0
	pm.initial_velocity_min = 6.0
	pm.initial_velocity_max = 15.0
	pm.damping_min = 3.0
	pm.damping_max = 5.0
	pm.gravity = Vector3(0.0, 0.6, 0.0)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -12.0
	pm.angular_velocity_max = 12.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.scale_min = 2.4
	pm.scale_max = 4.6
	pm.scale_curve = ExplosionFX.ramp_curve(1.0, 2.4, 0.25, 0.45)
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.16, 0.5, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.94, 0.74, 0.95), Color(1.0, 0.58, 0.22, 0.85), 
		Color(0.46, 0.4, 0.36, 0.55), Color(0.62, 0.6, 0.58, 0.0)])
	var ramp: = GradientTexture1D.new()
	ramp.gradient = g
	pm.color_ramp = ramp
	pm.color_initial_ramp = ExplosionFX.spread_ramp(0.84, 1.06)
	p.process_material = pm
	var mat: = ExplosionFX.puff_material(_puffs)
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.proximity_fade_distance = 0.6
	p.draw_pass_1 = ExplosionFX.puff_quad()
	p.material_override = mat
	return p


func _build_dive() -> void :
	if _streak_mat == null:
		_streak_mat = ShaderMaterial.new()
		_streak_mat.shader = FLAME_SHADER
		_streak_mat.set_shader_parameter("brightness", 7.0)
		_streak_mat.set_shader_parameter("core_col", Color(1.0, 0.98, 0.92))
		_streak_mat.set_shader_parameter("mid_col", Color(1.0, 0.8, 0.5))
		_streak_mat.set_shader_parameter("tail_col", Color(0.95, 0.45, 0.18))
	_rv = Node3D.new()
	_rv.name = "Dive"
	_rv.top_level = true
	_rv.visible = false
	add_child(_rv)
	if _scene != null:
		var m: = _scene.instantiate() as Node3D
		_rv.add_child(m)
	_streak = MeshInstance3D.new()
	var q: = QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	_streak.mesh = q
	_streak.material_override = _streak_mat
	_streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_streak.set_instance_shader_parameter("power", 1.0)
	_streak.set_instance_shader_parameter("seed", randf())
	_streak.top_level = true
	_rv.add_child(_streak)
	_rv_light = OmniLight3D.new()
	_rv_light.light_color = Color(1.0, 0.8, 0.55)
	_rv_light.omni_range = 26.0
	_rv_light.light_energy = 0.0
	_rv_light.shadow_enabled = false
	_rv.add_child(_rv_light)




func _process(delta: float) -> void :
	if landed:
		return
	s += delta
	if not _gone:
		_tick_climb()



	if _gone and IndirectReach.edge > 0.0 and IndirectReach.gone(target):
		landed = true
		queue_free()
		return
	_tick_dive()


	if not _fall_on and s >= t_fly - BLAST_SOUND.ahead(BLAST_SOUND.Round.BOMB):
		_fall_on = true
		if not net_cosmetic and game != null and game.has_method("on_sound"):
			game.on_sound(null, Vector3(target.x, 0.0, target.z), Game.Sfx.INCOMING, false, 
				float(BLAST_SOUND.Round.BOMB))
	if s >= t_fly:
		_land()


func _tick_climb() -> void :
	var xf: = climb_at(s)
	if _body != null:
		_body.global_transform = xf
	if not lit and s >= IGNITE_S:
		lit = true
		_light_up(true)
	var rise: = rise_at(s)
	if lit:
		var on: = s - IGNITE_S
		var power: = clampf(on / 0.12, 0.0, 1.0)
		_flame.visible = true
		_flame.set_instance_shader_parameter("power", power)
		_flame.scale = Vector3(FLAME.x, FLAME.y * (0.55 + 0.45 * smoothstep(0.0, 0.6, on)), 1.0)
		_light.light_energy = 5.0 * power * (0.85 + 0.15 * sin(s * 51.0)) * (1.0 - smoothstep(120.0, CLIMB_TOP, rise))
		if _trail == null and game != null:
			_trail = SmokeRibbon.make(game, SmokeRibbon.Kind.LAUNCH, TRAIL.x, TRAIL.y, TRAIL.z, TRAIL.w)
		if _trail != null and is_instance_valid(_trail) and _trail.open:
			var nozzle: = xf.origin

			var dens: = smoothstep(0.0, 6.0, on * 10.0) * (1.0 - smoothstep(CLIMB_TOP - 60.0, CLIMB_TOP, rise))
			if _last_lay == Vector3.INF or nozzle.distance_to(_last_lay) >= TRAIL_STEP:
				_trail.add(nozzle, dens)
				_last_lay = nozzle
			else:
				_trail.head(nozzle)
			if rise >= CLIMB_TOP:
				_trail.close()
	if rise >= CLIMB_TOP + 25.0:
		_gone = true
		if is_instance_valid(_body):
			_body.queue_free()
		_body = null
		if is_instance_valid(_trail) and _trail.open:
			_trail.close()




func _light_up(fresh: bool) -> void :
	if not fresh or _body == null:
		return
	var at: = _body.global_position
	if game != null and game.has_method("flash_light"):
		game.flash_light(at, Color(1.0, 0.74, 0.42), 16.0)
	if is_instance_valid(_fire):
		_fire.global_position = at
		_fire.restart()
		_fire.emitting = true
	_roar = _play(ROAR, at, 0.0 if ScudLauncher.old_loud else ScudLauncher.ROAR_DB, 320.0)


func _tick_dive() -> void :
	if _rv == null:
		return
	var t0: = t_fly - DIVE_S
	if s < t0 or s > t_fly:
		_rv.visible = false
		return
	var k: = clampf((s - t0) / DIVE_S, 0.0, 1.0)
	var d0: = dive_start()
	var way: = (target - d0).normalized()
	var p: = d0.lerp(target, k * (0.55 + 0.45 * k))
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	p = _flat(p, cam)
	_rv.visible = true

	_rv.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, way)), p)
	if _streak != null:
		_streak.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, - way)), p + way * 0.0)\
		.scaled_local(Vector3(2.4, 34.0 * clampf((s - t0) / 0.4, 0.2, 1.0), 1.0))
	if _rv_light != null:
		_rv_light.light_energy = 7.0 * clampf((s - t0) / 0.5, 0.0, 1.0)




func _flat(p: Vector3, cam: Camera3D) -> Vector3:
	if cam == null:
		return p
	var back: = cam.global_transform.basis.z.normalized()
	return p - back * (p - target).dot(back)




func _land() -> void :
	if landed:
		return
	landed = true
	if is_instance_valid(_rv):
		_rv.visible = false
	if game == null:
		queue_free()
		return
	var at: = target



	if not net_cosmetic:
		detonated.emit(at, Vector3.UP)
	TosCookoff.at_point(game, at, team, not net_cosmetic)
	_blew = true
	queue_free()




static func incoming(g: Node, side: int, aim: Vector3, from_dir: Vector3) -> ScudMissile:
	var m: = ScudMissile.new()
	var dir: = Vector3(from_dir.x, 0.0, from_dir.z)
	if dir.length() < 0.01:
		dir = Vector3.FORWARD
	m.climbs = false
	m.setup(g, null, side, aim - dir.normalized() * 2000.0, Vector3.UP, aim, DIVE_S + 0.8)
	g.add_child(m)
	return m




func _play(path: String, at: Vector3, db: float, far: float) -> AudioStreamPlayer:
	if not ResourceLoader.exists(path):
		return null
	var p: = AudioStreamPlayer.new()
	p.stream = load(path)
	p.bus = MenuMusic.sfx_bus()
	var focus: Vector3 = game.camera_focus() if game != null and game.has_method("camera_focus") else at
	var d: = Vector2(focus.x - at.x, focus.z - at.z).length()
	p.volume_db = db + lerpf(-1.0, -16.0, clampf(d / far, 0.0, 1.0))

	var host: Node = game if game != null else self
	host.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p
