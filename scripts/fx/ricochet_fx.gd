class_name RicochetFX
extends Node3D

















































const ENABLED: = true

var quiet_next: = false









const SHOWERS: = 8




const SPARKS: = 420


const SHARE_CORE: = 0.15
const SHARE_FAN: = 0.63
const SHARE_SKID: = 0.22


const SPEED_CORE: = Vector2(26.0, 48.0)
const SPEED_FAN: = Vector2(5.0, 24.0)
const SPEED_SKID: = Vector2(14.0, 33.0)
const SPEED_WAKE: = Vector2(11.0, 24.0)



const LIFE_CORE: = Vector2(0.1, 0.24)
const LIFE_FAN: = Vector2(0.5, 1.9)
const LIFE_SKID: = Vector2(0.16, 0.46)
const LIFE_WAKE: = Vector2(0.2, 0.6)


const CONE_CORE: = 0.42
const CONE_FAN: = 1.02
const CONE_WAKE: = 0.3


const SKID_LIFT: = 0.26




const FAN_TOWARD_NORMAL: = 0.34





const DRAG: = 4.1


const GRAVITY: = 13.0




const BOUNCE: = 0.3
const SKID_KEEP: = 0.62


const BOUNCE_COOL: = 0.55




const STREAK_T: = 0.032
const STREAK_MIN: = 0.045
const STREAK_MAX: = 0.95



const STREAK_W: = 0.022








const FLASH_ENERGY: = 4.0
const FLASH_RANGE: = 6.0
const FLASH_TIME: = 0.09
const FLASH_COL: = Color(1.0, 0.94, 0.82)
const GLOW_ENERGY: = 0.95
const GLOW_RANGE: = 5.0
const GLOW_TIME: = 0.34
const GLOW_COL: = Color(1.0, 0.55, 0.2)



const LIGHT_CULL: = 90.0




const CULL_RANGE: = 130.0
























const STRIKE_SHOWERS: = 18
const STRIKE_SPARKS: = 54







const STRIKE_CORE: = 0.2
const STRIKE_FAN: = 0.46
const STRIKE_SKID: = 0.34





const STRIKE_SPEED_CORE: = Vector2(17.0, 33.0)
const STRIKE_SPEED_FAN: = Vector2(5.0, 17.0)
const STRIKE_SPEED_SKID: = Vector2(9.0, 23.0)




const STRIKE_LIFE_CORE: = Vector2(0.06, 0.15)
const STRIKE_LIFE_FAN: = Vector2(0.24, 0.8)
const STRIKE_LIFE_SKID: = Vector2(0.11, 0.34)

const STRIKE_CONE_CORE: = 0.52
const STRIKE_CONE_FAN: = 1.16




const STRIKE_TOWARD_NORMAL: = 0.46





const STRIKE_SPREAD: = 0.045







const STRIKE_CULL: = 62.0









const STRIKE_GROUND_KEEP: = 0.48





















const AIR_SHOWERS: = 14
const AIR_SPARKS: = 90


const AIR_STREAK_W: = 0.03
const AIR_CORE: = 0.22
const AIR_FAN: = 0.56
const AIR_SPEED_CORE: = Vector2(22.0, 40.0)
const AIR_SPEED_FAN: = Vector2(6.0, 22.0)
const AIR_SPEED_SKID: = Vector2(10.0, 26.0)
const AIR_LIFE_CORE: = Vector2(0.08, 0.2)
const AIR_LIFE_FAN: = Vector2(0.35, 1.3)
const AIR_LIFE_SKID: = Vector2(0.14, 0.44)
const AIR_CONE_CORE: = 0.46
const AIR_CONE_FAN: = 1.05
const AIR_TOWARD_NORMAL: = 0.4
const AIR_SPREAD: = 0.1
const AIR_CULL: = 130.0






const ERA_CORE: = 0.16
const ERA_EMBER: = 0.2
const ERA_CONE_CORE: = 0.35
const ERA_CONE_FAN: = 1.22
const ERA_SPEED_CORE: = Vector2(34.0, 58.0)
const ERA_SPEED_FAN: = Vector2(12.0, 38.0)
const ERA_SPEED_EMBER: = Vector2(4.0, 11.0)
const ERA_LIFE_CORE: = Vector2(0.1, 0.26)
const ERA_LIFE_FAN: = Vector2(0.45, 1.5)
const ERA_LIFE_EMBER: = Vector2(0.9, 2.2)









const CANNON_SHOWERS: = 14
const CANNON_SPARKS: = 340

const CANNON_STREAK_W: = 0.034


const CANNON_CORE: = 0.1
const CANNON_FOUNT: = 0.64
const CANNON_EMBER: = 0.13
const CANNON_SPEED_CORE: = Vector2(30.0, 56.0)
const CANNON_SPEED_FOUNT: = Vector2(10.0, 40.0)
const CANNON_SPEED_EMBER: = Vector2(3.0, 9.0)
const CANNON_SPEED_SKID: = Vector2(12.0, 30.0)
const CANNON_LIFE_CORE: = Vector2(0.08, 0.22)
const CANNON_LIFE_FOUNT: = Vector2(0.5, 1.6)
const CANNON_LIFE_EMBER: = Vector2(1.2, 2.6)
const CANNON_LIFE_SKID: = Vector2(0.15, 0.45)
const CANNON_CONE_CORE: = 0.5

const CANNON_CONE_FOUNT: = 1.22
const CANNON_CONE_EMBER: = 0.85


const CANNON_LIFT: = 0.62
const CANNON_MIRROR: = 0.3

const CANNON_SPREAD: = 0.16
const CANNON_CULL: = 130.0


const CANNON_COL_COLD: = Vector3(3.4, 1.05, 0.14)
const CANNON_COL_WARM: = Vector3(5.4, 2.9, 0.55)
const CANNON_COL_HOT: = Vector3(7.2, 5.9, 3.4)
const CANNON_MIN_PX: = 1.6












const MUZZLE_SHOWERS: = 18


const MUZZLE_SPARKS: = 28
const MUZZLE_CONE: = 0.48
const MUZZLE_SPREAD: = 0.035
const MUZZLE_CULL: = 62.0




















const MUZZLE_SHOWER_SHARE: = 0.62
const MUZZLE_SHOWER_COUNT: = Vector2i(18, 28)
const MUZZLE_GRAIN_COUNT: = Vector2i(3, 7)
const MUZZLE_CORE_SHARE: = 0.28
const MUZZLE_EMBER_SHARE: = 0.16
const MUZZLE_CORE_CONE: = 0.16
const MUZZLE_CORE_SPEED: = Vector2(24.0, 40.0)
const MUZZLE_CORE_LIFE: = Vector2(0.05, 0.13)
const MUZZLE_FAN_SPEED: = Vector2(9.0, 24.0)
const MUZZLE_FAN_LIFE: = Vector2(0.14, 0.4)
const MUZZLE_EMBER_SPEED: = Vector2(3.0, 8.0)
const MUZZLE_EMBER_LIFE: = Vector2(0.35, 0.75)

const SHADER: = "res://shaders/ricochet_spark.gdshader"
const MUZZLE_SHADER: = "res://shaders/muzzle_spark.gdshader"

const CANNON_SHADER: = "res://shaders/cannon_spark.gdshader"







class Shower:
	var mmi: MultiMeshInstance3D
	var mm: MultiMesh
	var light: OmniLight3D
	var pos: = PackedVector3Array()
	var vel: = PackedVector3Array()
	var age: = PackedFloat32Array()
	var life: = PackedFloat32Array()
	var heat: = PackedFloat32Array()
	var sparkle: = PackedFloat32Array()
	var rate: = PackedFloat32Array()




	var zscale: = PackedFloat32Array()


	var age_bias: = PackedFloat32Array()



	var gone: = PackedByteArray()
	var alive: = 0
	var used: = 0
	var t: = 0.0
	var span: = 0.0
	var floor_y: = 0.0
	var live: = false




	var width: = STREAK_W


var _showers: Array[Shower] = []
var _next: = 0




var _strikes: Array[Shower] = []

var _airs: Array[Shower] = []
var _air_next: = 0
var _strike_next: = 0


var _muzzles: Array[Shower] = []
var _muzzle_next: = 0



var _muzzle_rng: = RandomNumberGenerator.new()


var _cannons: Array[Shower] = []
var _cannon_next: = 0
var _cannon_rng: = RandomNumberGenerator.new()
var _cannon_mat: ShaderMaterial
var _mat: ShaderMaterial


var listener_at: = Vector3.ZERO



var density: = 1.0




var strike_density: = 1.0




var strikes_on: = true


func setup() -> void :

	FxPin.pin(self)
	var shader: Shader = load(SHADER) if ResourceLoader.exists(SHADER) else null
	if shader == null:
		push_warning("RicochetFX: no shader at %s -- impacts fall back to "
			%SHADER + "the ordinary spark spray.")
		return
	_mat = ShaderMaterial.new()
	_mat.shader = shader



	var quad: = QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	quad.center_offset = Vector3(0.0, -0.5, 0.0)
	quad.material = _mat



	for i in SHOWERS:
		_showers.append(_make_shower(quad, SPARKS, true))









	for i in STRIKE_SHOWERS:
		_strikes.append(_make_shower(quad, STRIKE_SPARKS, false))



	for i in AIR_SHOWERS:
		_airs.append(_make_shower(quad, AIR_SPARKS, false, AIR_STREAK_W))




	var muzzle_quad: Mesh = quad
	var muzzle_shader: Shader = load(MUZZLE_SHADER)\
	if ResourceLoader.exists(MUZZLE_SHADER) else null
	if muzzle_shader != null:
		var muzzle_mat: = ShaderMaterial.new()
		muzzle_mat.shader = muzzle_shader
		var mq: = QuadMesh.new()
		mq.size = Vector2(1.0, 1.0)
		mq.center_offset = Vector3(0.0, -0.5, 0.0)
		mq.material = muzzle_mat
		muzzle_quad = mq
	_muzzle_rng.seed = 24301
	for i in MUZZLE_SHOWERS:
		_muzzles.append(_make_shower(muzzle_quad, MUZZLE_SPARKS, false))




	var cannon_shader: Shader = load(CANNON_SHADER) if ResourceLoader.exists(CANNON_SHADER) else null
	_cannon_mat = ShaderMaterial.new()
	if cannon_shader != null:
		_cannon_mat.shader = cannon_shader
	else:
		_cannon_mat.shader = shader
		_cannon_mat.set_shader_parameter(&"col_cold", CANNON_COL_COLD)
		_cannon_mat.set_shader_parameter(&"col_warm", CANNON_COL_WARM)
		_cannon_mat.set_shader_parameter(&"col_hot", CANNON_COL_HOT)
		_cannon_mat.set_shader_parameter(&"min_px", CANNON_MIN_PX)
	var cannon_quad: = QuadMesh.new()
	cannon_quad.size = Vector2(1.0, 1.0)
	cannon_quad.center_offset = Vector3(0.0, -0.5, 0.0)
	cannon_quad.material = _cannon_mat
	_cannon_rng.seed = 829296
	for i in CANNON_SHOWERS:
		_cannons.append(_make_shower(cannon_quad, CANNON_SPARKS, false, CANNON_STREAK_W))








func _make_shower(quad: Mesh, sparks: int, lit: bool, width: = STREAK_W) -> Shower:
	var s: = Shower.new()
	s.width = width
	s.mm = MultiMesh.new()
	s.mm.transform_format = MultiMesh.TRANSFORM_3D




	s.mm.use_custom_data = true
	s.mm.mesh = quad
	s.mm.instance_count = sparks
	s.mm.visible_instance_count = 0
	s.mmi = MultiMeshInstance3D.new()
	s.mmi.multimesh = s.mm
	s.mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF






	s.mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	s.mmi.visible = false
	add_child(s.mmi)

	if lit:
		s.light = OmniLight3D.new()
		s.light.shadow_enabled = false
		s.light.light_energy = 0.0
		s.light.visible = false
		add_child(s.light)

	s.pos.resize(sparks)
	s.vel.resize(sparks)
	s.age.resize(sparks)
	s.life.resize(sparks)
	s.heat.resize(sparks)
	s.sparkle.resize(sparks)
	s.rate.resize(sparks)
	s.zscale.resize(sparks)
	s.age_bias.resize(sparks)
	s.gone.resize(sparks)
	return s

















func fire(at: Vector3, incoming: Vector3, normal: Vector3, strength: = 1.0, 
		deck_y: = 0.0, deflected: = Vector3.ZERO) -> void :
	if _mat == null or _showers.is_empty():
		return
	if listener_at.distance_squared_to(at) > CULL_RANGE * CULL_RANGE:
		return

	var i: = incoming.normalized()
	if i.length_squared() < 0.5:
		i = Vector3.FORWARD
	var n: = normal.normalized()
	if n.length_squared() < 0.5:
		n = Vector3.UP



	if n.dot(i) > 0.0:
		n = - n

	var mirror: = (i - 2.0 * n * n.dot(i)).normalized()



	var slide: = i - n * n.dot(i)
	if slide.length_squared() < 0.0001:
		slide = n.cross(Vector3.UP)
		if slide.length_squared() < 0.0001:
			slide = n.cross(Vector3.RIGHT)
	slide = slide.normalized()
	var cross: = n.cross(slide).normalized()

	var s: = _claim()
	var want: = clampi(int(SPARKS * clampf(strength, 0.25, 1.0)
		* clampf(density, 0.1, 1.0)), 12, SPARKS)
	var n_core: = int(want * SHARE_CORE)
	var n_fan: = int(want * SHARE_FAN)
	var n_wake: = int(want * 0.16) if deflected.length_squared() > 0.5 else 0
	var wake: = deflected.normalized() if n_wake > 0 else mirror

	s.used = want
	s.alive = want
	s.t = 0.0
	s.floor_y = deck_y
	s.live = true

	for k in want:
		var dir: Vector3
		var speed: float
		var span: Vector2
		var hot: float
		if k < n_core:
			dir = _cone(mirror, CONE_CORE)
			speed = randf_range(SPEED_CORE.x, SPEED_CORE.y)
			span = LIFE_CORE
			hot = randf_range(1.5, 2.4)
		elif k < n_core + n_fan:
			dir = _cone(mirror.lerp(n, FAN_TOWARD_NORMAL).normalized(), CONE_FAN)
			speed = randf_range(SPEED_FAN.x, SPEED_FAN.y)
			span = LIFE_FAN




			hot = randf_range(0.55, 1.35) if randf() > 0.11\
			else randf_range(2.0, 3.1)
		elif k < n_core + n_fan + n_wake:
			dir = _cone(wake, CONE_WAKE)
			speed = randf_range(SPEED_WAKE.x, SPEED_WAKE.y)
			span = LIFE_WAKE
			hot = randf_range(1.0, 1.9)
		else:


			var a: = randf_range(-1.15, 1.15)
			dir = (slide * cos(a) + cross * sin(a)
				+ n * randf_range(0.02, SKID_LIFT)).normalized()
			speed = randf_range(SPEED_SKID.x, SPEED_SKID.y)
			span = LIFE_SKID
			hot = randf_range(0.6, 1.3)








		s.pos[k] = at + n * randf_range(0.02, 0.24)\
		+ (slide * randf_range(-0.26, 0.26) + cross * randf_range(-0.26, 0.26))
		s.vel[k] = dir * speed * clampf(0.7 + strength * 0.4, 0.7, 1.5)
		s.age[k] = 0.0
		s.life[k] = randf_range(span.x, span.y)
		s.heat[k] = hot * clampf(0.75 + strength * 0.35, 0.7, 1.4)
		s.sparkle[k] = randf()


		s.rate[k] = randf_range(22.0, 62.0)
		s.zscale[k] = STREAK_W / maxf(s.life[k], 0.001)
		s.gone[k] = 0

	_seat(s, at, want, SPEED_CORE.y / DRAG + 1.5, deck_y)

	s.light.global_position = at + n * 0.35
	s.light.light_color = FLASH_COL
	s.light.light_energy = FLASH_ENERGY * clampf(strength, 0.5, 1.6)
	s.light.omni_range = FLASH_RANGE * clampf(strength, 0.6, 1.5)
	s.light.visible = listener_at.distance_squared_to(at)\
	<= LIGHT_CULL * LIGHT_CULL









func _seat(s: Shower, at: Vector3, want: int, reach: float, deck_y: float) -> void :


	TunnelNet.relayer(s.mmi, TunnelNet.fx_layer(at))
	for k in range(want, s.gone.size()):
		s.gone[k] = 1

	s.mm.visible_instance_count = want





	var lo: = at - Vector3(reach, reach, reach)
	lo.y = minf(lo.y, deck_y - 0.5)
	var box: = AABB(lo, Vector3(reach * 2.0, at.y + reach - lo.y, reach * 2.0))
	s.mm.custom_aabb = box
	s.mmi.custom_aabb = box
	s.mmi.visible = true

	s.span = 0.0
	for k in want:
		s.span = maxf(s.span, s.life[k])




	s.mmi.set_instance_shader_parameter("shower_t", 0.0)
	_write(s, true)

















func strike(at: Vector3, incoming: Vector3, normal: Vector3, 
		strength: = 1.0) -> bool:

	if quiet_next:
		quiet_next = false
		return true
	if not strikes_on or _mat == null or _strikes.is_empty():
		return false



	if listener_at.distance_squared_to(at) > STRIKE_CULL * STRIKE_CULL:
		return false

	var i: = incoming.normalized()
	if i.length_squared() < 0.5:
		i = Vector3.FORWARD
	var n: = normal.normalized()
	if n.length_squared() < 0.5:
		n = Vector3.UP
	if n.dot(i) > 0.0:
		n = - n



	var ground: = absf(n.y)
	var keep: = lerpf(1.0, STRIKE_GROUND_KEEP, ground * ground)

	var mirror: = (i - 2.0 * n * n.dot(i)).normalized()
	var slide: = i - n * n.dot(i)
	if slide.length_squared() < 0.0001:
		slide = n.cross(Vector3.UP)
		if slide.length_squared() < 0.0001:
			slide = n.cross(Vector3.RIGHT)
	slide = slide.normalized()
	var cross: = n.cross(slide).normalized()

	var want: = clampi(int(STRIKE_SPARKS * clampf(strength, 0.3, 1.0) * keep
		* clampf(strike_density, 0.1, 1.0)), 5, STRIKE_SPARKS)
	var n_core: = int(want * STRIKE_CORE)
	var n_fan: = int(want * STRIKE_FAN)
	var fan_axis: = mirror.lerp(n, STRIKE_TOWARD_NORMAL).normalized()
	var punch: = clampf(0.7 + strength * 0.4, 0.7, 1.4)

	var s: = _claim_from(_strikes)
	s.used = want
	s.alive = want
	s.t = 0.0
	s.live = true

	for k in want:
		var dir: Vector3
		var speed: float
		var span: Vector2
		var hot: float
		if k < n_core:
			dir = _cone(mirror, STRIKE_CONE_CORE)
			speed = randf_range(STRIKE_SPEED_CORE.x, STRIKE_SPEED_CORE.y)
			span = STRIKE_LIFE_CORE
			hot = randf_range(2.0, 3.2)
		elif k < n_core + n_fan:
			dir = _cone(fan_axis, STRIKE_CONE_FAN)
			speed = randf_range(STRIKE_SPEED_FAN.x, STRIKE_SPEED_FAN.y)
			span = STRIKE_LIFE_FAN



			hot = randf_range(0.85, 1.75) if randf() > 0.14\
			else randf_range(2.4, 3.6)
		else:
			var a: = randf_range(-1.25, 1.25)
			dir = (slide * cos(a) + cross * sin(a)
				+ n * randf_range(0.02, SKID_LIFT)).normalized()
			speed = randf_range(STRIKE_SPEED_SKID.x, STRIKE_SPEED_SKID.y)
			span = STRIKE_LIFE_SKID
			hot = randf_range(0.85, 1.7)

		s.pos[k] = at + n * randf_range(0.01, 0.06)\
		+ (slide * randf_range( - STRIKE_SPREAD, STRIKE_SPREAD)
			+ cross * randf_range( - STRIKE_SPREAD, STRIKE_SPREAD))
		s.vel[k] = dir * speed * punch
		s.age[k] = 0.0
		s.life[k] = randf_range(span.x, span.y)
		s.heat[k] = hot
		s.sparkle[k] = randf()
		s.rate[k] = randf_range(26.0, 74.0)
		s.zscale[k] = STREAK_W / maxf(s.life[k], 0.001)
		s.gone[k] = 0







	s.floor_y = at.y - 2.2
	_seat(s, at, want, STRIKE_SPEED_CORE.y / DRAG + 0.8, s.floor_y)
	return true





func airframe(at: Vector3, incoming: Vector3, normal: Vector3, 
		strength: = 1.0, deck_y: = 0.0) -> bool:
	if not strikes_on or _mat == null or _airs.is_empty():
		return false
	if listener_at.distance_squared_to(at) > AIR_CULL * AIR_CULL:
		return false

	var i: = incoming.normalized()
	if i.length_squared() < 0.5:
		i = Vector3.FORWARD
	var n: = normal.normalized()
	if n.length_squared() < 0.5:
		n = Vector3.UP
	if n.dot(i) > 0.0:
		n = - n

	var mirror: = (i - 2.0 * n * n.dot(i)).normalized()
	var slide: = i - n * n.dot(i)
	if slide.length_squared() < 0.0001:
		slide = n.cross(Vector3.UP)
		if slide.length_squared() < 0.0001:
			slide = n.cross(Vector3.RIGHT)
	slide = slide.normalized()
	var cross: = n.cross(slide).normalized()

	var want: = clampi(int(AIR_SPARKS * clampf(strength, 0.5, 1.0)
		* clampf(strike_density, 0.1, 1.0)), 12, AIR_SPARKS)
	var n_core: = int(want * AIR_CORE)
	var n_fan: = int(want * AIR_FAN)
	var fan_axis: = mirror.lerp(n, AIR_TOWARD_NORMAL).normalized()
	var punch: = clampf(0.8 + strength * 0.4, 0.8, 1.6)

	var s: = _claim_from(_airs)
	s.used = want
	s.alive = want
	s.t = 0.0
	s.live = true

	for k in want:
		var dir: Vector3
		var speed: float
		var span: Vector2
		var hot: float
		if k < n_core:
			dir = _cone(mirror, AIR_CONE_CORE)
			speed = randf_range(AIR_SPEED_CORE.x, AIR_SPEED_CORE.y)
			span = AIR_LIFE_CORE
			hot = randf_range(2.2, 3.4)
		elif k < n_core + n_fan:
			dir = _cone(fan_axis, AIR_CONE_FAN)
			speed = randf_range(AIR_SPEED_FAN.x, AIR_SPEED_FAN.y)
			span = AIR_LIFE_FAN


			hot = randf_range(0.9, 1.8) if randf() > 0.14\
			else randf_range(2.5, 3.6)
		else:
			var a: = randf_range(-1.25, 1.25)
			dir = (slide * cos(a) + cross * sin(a)
				+ n * randf_range(0.02, SKID_LIFT)).normalized()
			speed = randf_range(AIR_SPEED_SKID.x, AIR_SPEED_SKID.y)
			span = AIR_LIFE_SKID
			hot = randf_range(0.9, 1.8)

		s.pos[k] = at + n * randf_range(0.02, 0.1)\
		+ (slide * randf_range( - AIR_SPREAD, AIR_SPREAD)
			+ cross * randf_range( - AIR_SPREAD, AIR_SPREAD))
		s.vel[k] = dir * speed * punch
		s.age[k] = 0.0
		s.life[k] = randf_range(span.x, span.y)
		s.heat[k] = hot
		s.sparkle[k] = randf()
		s.rate[k] = randf_range(26.0, 74.0)
		s.zscale[k] = s.width / maxf(s.life[k], 0.001)
		s.gone[k] = 0

	s.floor_y = minf(deck_y, at.y - 0.5)


	_seat(s, at, want, AIR_SPEED_CORE.y / DRAG + 1.0, s.floor_y)
	return true







func cannon(at: Vector3, incoming: Vector3, normal: Vector3, strength: = 1.0, 
		deck_y: = 0.0, air: = false) -> bool:
	if _cannon_mat == null or _cannons.is_empty():
		return false
	if listener_at.distance_squared_to(at) > CANNON_CULL * CANNON_CULL:
		return false
	var rng: = _cannon_rng
	var i: = incoming.normalized()
	if i.length_squared() < 0.5:
		i = Vector3.FORWARD
	var n: = normal.normalized()
	if n.length_squared() < 0.5:
		n = Vector3.UP
	if n.dot(i) > 0.0:
		n = - n
	var mirror: = (i - 2.0 * n * n.dot(i)).normalized()
	var slide: = i - n * n.dot(i)
	if slide.length_squared() < 0.0001:
		slide = n.cross(Vector3.UP)
		if slide.length_squared() < 0.0001:
			slide = n.cross(Vector3.RIGHT)
	slide = slide.normalized()
	var cross: = n.cross(slide).normalized()
	var lift: = 0.0 if air else CANNON_LIFT
	var fount: = (n + mirror * CANNON_MIRROR + Vector3.UP * lift).normalized()
	var core_axis: = mirror.lerp(n, 0.5).normalized()
	var ember_axis: = (n * 0.5 + Vector3.UP * (0.15 if air else 1.0)).normalized()

	var want: = clampi(int(CANNON_SPARKS * clampf(strength, 0.4, 1.0)
		* clampf(density, 0.1, 1.0)), 16, CANNON_SPARKS)
	var n_core: = int(want * CANNON_CORE)
	var n_fount: = int(want * CANNON_FOUNT)
	var n_ember: = int(want * CANNON_EMBER)
	var punch: = clampf(0.75 + strength * 0.3, 0.75, 1.3)
	var warm: = clampf(0.8 + strength * 0.25, 0.8, 1.3)

	var s: = _claim_from(_cannons)
	s.used = want
	s.alive = want
	s.t = 0.0
	s.live = true
	for k in want:
		var dir: Vector3
		var speed: float
		var span: Vector2
		var hot: float
		if k < n_core:
			dir = _cone_from(rng, core_axis, CANNON_CONE_CORE)
			speed = rng.randf_range(CANNON_SPEED_CORE.x, CANNON_SPEED_CORE.y)
			span = CANNON_LIFE_CORE
			hot = rng.randf_range(2.2, 3.4)
		elif k < n_core + n_fount:
			dir = _cone_from(rng, fount, CANNON_CONE_FOUNT)
			speed = rng.randf_range(CANNON_SPEED_FOUNT.x, CANNON_SPEED_FOUNT.y)
			span = CANNON_LIFE_FOUNT

			hot = rng.randf_range(0.8, 1.7) if rng.randf() > 0.11 else rng.randf_range(2.3, 3.3)
		elif k < n_core + n_fount + n_ember:
			dir = _cone_from(rng, ember_axis, CANNON_CONE_EMBER)
			speed = rng.randf_range(CANNON_SPEED_EMBER.x, CANNON_SPEED_EMBER.y)
			span = CANNON_LIFE_EMBER
			hot = rng.randf_range(0.7, 1.3)
		else:
			var a: = rng.randf_range(-1.2, 1.2)
			dir = (slide * cos(a) + cross * sin(a)
				+ n * rng.randf_range(0.02, SKID_LIFT)).normalized()
			speed = rng.randf_range(CANNON_SPEED_SKID.x, CANNON_SPEED_SKID.y)
			span = CANNON_LIFE_SKID
			hot = rng.randf_range(0.8, 1.5)
		s.pos[k] = at + n * rng.randf_range(0.02, 0.2)\
		+ (slide * rng.randf_range( - CANNON_SPREAD, CANNON_SPREAD)
			+ cross * rng.randf_range( - CANNON_SPREAD, CANNON_SPREAD))
		s.vel[k] = dir * speed * punch
		s.age[k] = 0.0
		s.life[k] = rng.randf_range(span.x, span.y)
		s.heat[k] = hot * warm
		s.sparkle[k] = rng.randf()
		s.rate[k] = rng.randf_range(24.0, 70.0)
		s.zscale[k] = s.width / maxf(s.life[k], 0.001)
		s.gone[k] = 0
	s.floor_y = minf(deck_y, at.y - 0.5) if air else deck_y
	_seat(s, at, want, CANNON_SPEED_CORE.y / DRAG + 1.5, s.floor_y)
	return true









func era(at: Vector3, axis: Vector3, strength: float, rng: RandomNumberGenerator, 
		deck_y: = 0.0) -> bool:
	if _mat == null or _showers.is_empty():
		return false
	if listener_at.distance_squared_to(at) > CULL_RANGE * CULL_RANGE:
		return false
	var n: = axis.normalized()
	if n.length_squared() < 0.5:
		n = Vector3.UP
	var side: = n.cross(Vector3.UP)
	if side.length_squared() < 0.0001:
		side = n.cross(Vector3.RIGHT)
	side = side.normalized()
	var lift: = side.cross(n).normalized()
	var want: = clampi(int(SPARKS * clampf(density, 0.1, 1.0)), 40, SPARKS)
	var n_core: = int(want * ERA_CORE)
	var n_ember: = int(want * ERA_EMBER)
	var punch: = clampf(0.8 + strength * 0.25, 0.8, 1.3)
	var s: = _claim()
	s.used = want
	s.alive = want
	s.t = 0.0
	s.floor_y = deck_y
	s.live = true
	for k in want:
		var dir: Vector3
		var speed: float
		var span: Vector2
		var hot: float
		if k < n_core:
			dir = _cone_from(rng, n, ERA_CONE_CORE)
			speed = rng.randf_range(ERA_SPEED_CORE.x, ERA_SPEED_CORE.y)
			span = ERA_LIFE_CORE
			hot = rng.randf_range(2.2, 3.4)
		elif k < n_core + n_ember:
			dir = _cone_from(rng, (n + Vector3.UP * 0.4).normalized(), ERA_CONE_FAN)
			speed = rng.randf_range(ERA_SPEED_EMBER.x, ERA_SPEED_EMBER.y)
			span = ERA_LIFE_EMBER
			hot = rng.randf_range(0.8, 1.4)
		else:
			dir = _cone_from(rng, n, ERA_CONE_FAN)
			speed = rng.randf_range(ERA_SPEED_FAN.x, ERA_SPEED_FAN.y)
			span = ERA_LIFE_FAN


			hot = rng.randf_range(1.1, 1.9) if rng.randf() > 0.12 else rng.randf_range(2.4, 3.4)
		s.pos[k] = at + n * rng.randf_range(0.02, 0.18)\
		+ (side * rng.randf_range(-0.3, 0.3) + lift * rng.randf_range(-0.2, 0.2))
		s.vel[k] = dir * speed * punch
		s.age[k] = 0.0
		s.life[k] = rng.randf_range(span.x, span.y)
		s.heat[k] = hot
		s.sparkle[k] = rng.randf()
		s.rate[k] = rng.randf_range(18.0, 58.0)
		s.zscale[k] = STREAK_W / maxf(s.life[k], 0.001)
		s.gone[k] = 0
	_seat(s, at, want, ERA_SPEED_CORE.y / DRAG + 2.0, deck_y)
	s.light.global_position = at + n * 0.4
	s.light.light_color = GLOW_COL
	s.light.light_energy = FLASH_ENERGY * 1.4 * clampf(strength, 0.6, 1.4)
	s.light.omni_range = FLASH_RANGE * 1.5
	s.light.visible = listener_at.distance_squared_to(at) <= LIGHT_CULL * LIGHT_CULL
	return true










func muzzle(at: Vector3, direction: Vector3, strength: = 1.0) -> bool:
	if _mat == null or _muzzles.is_empty():
		return false
	if listener_at.distance_squared_to(at) > MUZZLE_CULL * MUZZLE_CULL:
		return false

	var along: = direction.normalized()
	if along.length_squared() < 0.5:
		along = Vector3.FORWARD
	var side: = along.cross(Vector3.UP)
	if side.length_squared() < 0.0001:
		side = along.cross(Vector3.RIGHT)
	side = side.normalized()
	var lift: = side.cross(along).normalized()
	var punch: = clampf(0.82 + strength * 0.18, 0.82, 1.35)
	var rng: = _muzzle_rng
	var thin: = clampf(strike_density, 0.1, 1.0)
	var shower: = rng.randf() < MUZZLE_SHOWER_SHARE
	var want: int
	if shower:
		want = clampi(int(rng.randi_range(MUZZLE_SHOWER_COUNT.x, MUZZLE_SHOWER_COUNT.y)
			* thin), 6, MUZZLE_SPARKS)
	else:
		want = rng.randi_range(MUZZLE_GRAIN_COUNT.x, MUZZLE_GRAIN_COUNT.y)

	var s: = _claim_from(_muzzles)
	s.used = want
	s.alive = want
	s.t = 0.0
	s.live = true



	s.floor_y = at.y - 1.8

	for k in want:
		var cone: = MUZZLE_CONE
		var speed_range: Vector2
		var life_range: Vector2
		var heat: = rng.randf_range(0.9, 1.8) if rng.randf() > 0.18\
		else rng.randf_range(2.2, 3.3)
		var u: = rng.randf() if shower else 1.0
		if u < MUZZLE_CORE_SHARE:

			cone = MUZZLE_CORE_CONE
			speed_range = MUZZLE_CORE_SPEED
			life_range = MUZZLE_CORE_LIFE
			heat = rng.randf_range(2.4, 3.6)
		elif u < MUZZLE_CORE_SHARE + MUZZLE_EMBER_SHARE:

			speed_range = MUZZLE_EMBER_SPEED
			life_range = MUZZLE_EMBER_LIFE
			heat = rng.randf_range(1.2, 2.0)
		else:
			speed_range = MUZZLE_FAN_SPEED
			life_range = MUZZLE_FAN_LIFE
			heat = rng.randf_range(1.5, 2.6) if rng.randf() > 0.2\
			else rng.randf_range(2.6, 3.4)
		var dir: = _cone_from(rng, along, cone)
		var speed: = rng.randf_range(speed_range.x, speed_range.y) * punch
		var life: = rng.randf_range(life_range.x, life_range.y)
		var across: = side * rng.randf_range( - MUZZLE_SPREAD, MUZZLE_SPREAD)\
		+ lift * rng.randf_range( - MUZZLE_SPREAD, MUZZLE_SPREAD)
		s.pos[k] = at + along * rng.randf_range(0.025, 0.1) + across
		s.vel[k] = dir * speed
		s.age[k] = 0.0
		s.life[k] = life
		s.heat[k] = heat
		s.sparkle[k] = rng.randf()
		s.rate[k] = rng.randf_range(30.0, 78.0)
		s.zscale[k] = STREAK_W / maxf(life, 0.001)
		s.gone[k] = 0

	_seat(s, at, want, MUZZLE_CORE_SPEED.y * 1.35 / DRAG + 0.8, s.floor_y)
	return true



static func _cone_from(rng: RandomNumberGenerator, axis: Vector3, half: float) -> Vector3:
	var a: = axis.normalized()
	var up: = Vector3.UP if absf(a.y) < 0.94 else Vector3.RIGHT
	var x: = a.cross(up).normalized()
	var y: = a.cross(x).normalized()
	var cz: = rng.randf_range(cos(half), 1.0)
	var sz: = sqrt(maxf(1.0 - cz * cz, 0.0))
	var ph: = rng.randf() * TAU
	return (a * cz + x * (sz * cos(ph)) + y * (sz * sin(ph))).normalized()








static func _cone(axis: Vector3, half: float) -> Vector3:
	var a: = axis.normalized()
	var up: = Vector3.UP if absf(a.y) < 0.94 else Vector3.RIGHT
	var x: = a.cross(up).normalized()
	var y: = a.cross(x).normalized()
	var cos_h: = cos(half)
	var cz: = randf_range(cos_h, 1.0)
	var sz: = sqrt(maxf(1.0 - cz * cz, 0.0))
	var ph: = randf() * TAU
	return (a * cz + x * (sz * cos(ph)) + y * (sz * sin(ph))).normalized()









func _claim() -> Shower:
	return _claim_from(_showers)



func _claim_from(pool: Array[Shower]) -> Shower:
	var strike: = pool == _strikes
	var muzzle_bank: = pool == _muzzles
	var air_bank: = pool == _airs
	var cannon_bank: = pool == _cannons
	var cursor: = _muzzle_next if muzzle_bank else (_strike_next if strike\
	else (_air_next if air_bank else (_cannon_next if cannon_bank else _next)))
	var chosen: = -1
	for k in pool.size():
		var i: = (cursor + k) % pool.size()
		if not pool[i].live:
			chosen = i
			break
	if chosen < 0:
		var best: = -1.0
		chosen = 0
		for i in pool.size():
			var f: float = pool[i].t / maxf(pool[i].span, 0.01)
			if f > best:
				best = f
				chosen = i
	var nxt: = (chosen + 1) % pool.size()
	if muzzle_bank:
		_muzzle_next = nxt
	elif strike:
		_strike_next = nxt
	elif air_bank:
		_air_next = nxt
	elif cannon_bank:
		_cannon_next = nxt
	else:
		_next = nxt
	return pool[chosen]

















static var measure: = false
static var tick_usec: = 0


func _process(delta: float) -> void :
	if measure:
		var t0: = Time.get_ticks_usec()
		_tick_all(delta)
		tick_usec += Time.get_ticks_usec() - t0
	else:
		_tick_all(delta)


func _tick_all(delta: float) -> void :
	for s in _showers:
		if s.live:
			_tick(s, delta)
	for s in _strikes:
		if s.live:
			_tick(s, delta)
	for s in _muzzles:
		if s.live:
			_tick(s, delta)
	for s in _airs:
		if s.live:
			_tick(s, delta)
	for s in _cannons:
		if s.live:
			_tick(s, delta)


func _tick(s: Shower, delta: float) -> void :
	s.t += delta




	if s.light != null and s.light.visible:
		if s.t <= FLASH_TIME:
			var f: = 1.0 - s.t / FLASH_TIME
			s.light.light_color = FLASH_COL
			s.light.light_energy = FLASH_ENERGY * f + GLOW_ENERGY * (1.0 - f)
			s.light.omni_range = lerpf(GLOW_RANGE, FLASH_RANGE, f)
		elif s.t <= FLASH_TIME + GLOW_TIME:
			var g: = 1.0 - (s.t - FLASH_TIME) / GLOW_TIME
			s.light.light_color = GLOW_COL


			s.light.light_energy = GLOW_ENERGY * g * g
			s.light.omni_range = GLOW_RANGE
		else:
			s.light.light_energy = 0.0



			s.light.visible = false








	var damp: = 1.0 - minf(DRAG * delta, 0.85)
	var gdt: = GRAVITY * delta
	var mm: = s.mm
	var width: = s.width
	var still_alive: = 0
	for k in s.used:
		if s.gone[k] != 0:
			continue
		var a: float = s.age[k] + delta
		s.age[k] = a
		if a >= s.life[k]:
			s.gone[k] = 1



			mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3.ZERO), 
				s.pos[k]))
			continue
		var v: = s.vel[k]
		v.y -= gdt
		v *= damp
		var p: = s.pos[k] + v * delta
		if p.y <= s.floor_y:
			p.y = s.floor_y + 0.005
			v = Vector3(v.x * SKID_KEEP, absf(v.y) * BOUNCE, v.z * SKID_KEEP)



			s.heat[k] *= BOUNCE_COOL
			s.age[k] = minf(a + s.life[k] * 0.12, s.life[k])



			_write_custom(s, k)
		s.vel[k] = v
		s.pos[k] = p
		still_alive += 1


		var sp: = v.length()
		var up: = v / sp if sp > 0.0001 else Vector3.UP
		var side: = Vector3( - up.z, 0.0, up.x)
		if side.length_squared() < 1e-05:
			side = Vector3(0.0, up.z, - up.y)
		side = side.normalized()
		mm.set_instance_transform(k, Transform3D(Basis(
			side * width, 
			up * clampf(sp * STREAK_T, STREAK_MIN, STREAK_MAX), 
			side.cross(up) * s.zscale[k]), p))

	s.alive = still_alive
	if still_alive > 0:
		s.mmi.set_instance_shader_parameter("shower_t", s.t)
		return
	if s.light == null or not s.light.visible:
		s.live = false
		s.mmi.visible = false
		s.mm.visible_instance_count = 0



























static func _carrier(v: Vector3, zscale: float) -> Basis:
	var sp: = v.length()
	var up: = v / sp if sp > 0.0001 else Vector3.UP




	var streak: = clampf(sp * STREAK_T, STREAK_MIN, STREAK_MAX)


	var side: = Vector3( - up.z, 0.0, up.x)
	if side.length_squared() < 1e-05:
		side = Vector3(0.0, up.z, - up.y)
	side = side.normalized()
	return Basis(side * STREAK_W, up * streak, side.cross(up) * zscale)




func _write(s: Shower, write_custom: = false) -> void :
	for k in s.used:
		if s.gone[k] != 0:
			continue
		s.mm.set_instance_transform(k, 
			Transform3D(_carrier(s.vel[k], s.zscale[k]), s.pos[k]))
		if write_custom:
			_write_custom(s, k)





static func _write_custom(s: Shower, k: int) -> void :
	var life: = maxf(s.life[k], 0.001)
	s.age_bias[k] = clampf((s.age[k] - s.t) / life, 0.0, 1.0)
	s.mm.set_instance_custom_data(k, Color(
		s.age_bias[k], 
		s.sparkle[k], s.heat[k], s.rate[k]))



func clear() -> void :
	for s in _showers:
		_retire(s)
	for s in _strikes:
		_retire(s)
	for s in _muzzles:
		_retire(s)
	for s in _airs:
		_retire(s)
	for s in _cannons:
		_retire(s)


static func _retire(s: Shower) -> void :
	s.live = false
	s.alive = 0
	s.used = 0
	s.mmi.visible = false
	s.mm.visible_instance_count = 0
	if s.light != null:
		s.light.light_energy = 0.0
		s.light.visible = false
