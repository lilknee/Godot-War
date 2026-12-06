class_name ShockCloudFX
extends Node3D

































const SHADER: = "res://shaders/shock_cloud.gdshader"
const SHADOW_SHADER: = "res://shaders/shock_cloud_shadow.gdshader"



const POOL: = 10

const NEAR_PRIORITY: = 2


const FAR_PRIORITY: = -16

const SHADOW_PRIORITY: = -17


const VEHICLE_RADIUS: = 16.0
const VEHICLE_LIFE: = 0.9
const VEHICLE_FIRE: = 3.5







const KINDS: = {
	ExplosionFX.Kind.SHELL: Vector3(12.0, 3.0, 1.0), 
	ExplosionFX.Kind.VEHICLE: Vector3(VEHICLE_RADIUS, VEHICLE_FIRE, 1.3), 
	ExplosionFX.Kind.BOMB_SMALL: Vector3(12.0, 3.0, 1.0), 
	ExplosionFX.Kind.BOMB: Vector3(16.0, 4.0, 1.0), 
	ExplosionFX.Kind.HEAVY_ARTILLERY: Vector3(22.0, 5.0, 1.0), 
	ExplosionFX.Kind.AIR_BOMB: Vector3(34.0, 8.0, 1.0), 
}

const GRAD: = Vector3(13.0, 3.2, 1.0)


const GROWTH: = 1.8


const FACE_ALPHA: = 0.12

const LOBES: = 0.1


const MAX_COT: = 2.4

const SHADOW_STRENGTH: = 0.5




const SNOW_MULTI_GAIN: = 1.0
const SNOW_SHADOW_STRENGTH: = 0.75
const SNOW_CLOUD: = Color(0.9, 0.91, 0.93)

const MULTI_GAIN: = 1.9
const CLOUD: = Color(0.95, 0.94, 0.92)



const SHARE: = 0.5
const SIZE_RANGE: = Vector2(0.65, 1.4)
const STRENGTH_RANGE: = Vector2(0.65, 1.6)


const HASH_KIND: = 157

const GLOW_COLOR: = Vector3(1.0, 0.55, 0.28)

static var enabled: = UserArgs.args.has("--shockcloud")\
or UserArgs.args.has("--shockcloudall") or _arg_float("--shockcloud=", 0.0) > 0.0
static var radius_override: = _arg_float("--shockcloud=", 0.0)
static var life_override: = _arg_float("--shockcloudlife=", 0.0)
static var shadow_enabled: = not UserArgs.args.has("--noshockshadow")
static var every: = UserArgs.args.has("--shockcloudall")

var _near: Array[MeshInstance3D] = []
var _far: Array[MeshInstance3D] = []
var _shadow: Array[MeshInstance3D] = []
var _near_mats: Array[ShaderMaterial] = []
var _far_mats: Array[ShaderMaterial] = []
var _shadow_mats: Array[ShaderMaterial] = []
var _age: = PackedFloat32Array()
var _life: = PackedFloat32Array()
var _radius: = PackedFloat32Array()
var _fire_r: = PackedFloat32Array()
var _strength: = PackedFloat32Array()
var _centre: Array[Vector3] = []
var _sun: Array[Vector3] = []
var _next: = 0




var _driven: = PackedByteArray()
var _surge: = PackedFloat32Array()





var _floor: = PackedFloat32Array()
var _glow_set: = PackedFloat32Array()
var _skirt: = PackedByteArray()



var _sheet: = PackedVector2Array()


static func _arg_float(prefix: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(prefix):
			return float(a.substr(prefix.length()))
	return fallback


func build(pool: = POOL) -> void :
	var shader: Shader = load(SHADER)
	var shadow_shader: Shader = load(SHADOW_SHADER)
	var sphere: = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 48
	sphere.rings = 24
	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	for i in pool:
		for far in [false, true]:
			var mat: = ShaderMaterial.new()
			mat.shader = shader
			mat.render_priority = FAR_PRIORITY if far else NEAR_PRIORITY
			mat.set_shader_parameter("far_half", 1.0 if far else 0.0)
			mat.set_shader_parameter("lobes", LOBES)
			var mi: = _instance(sphere, mat)
			if far:
				_far.append(mi)
				_far_mats.append(mat)
			else:
				_near.append(mi)
				_near_mats.append(mat)
		var smat: = ShaderMaterial.new()
		smat.shader = shadow_shader
		smat.render_priority = SHADOW_PRIORITY
		smat.set_shader_parameter("lobes", LOBES)
		_shadow.append(_instance(box, smat))
		_shadow_mats.append(smat)
		_age.append(-1.0)
		_life.append(1.0)
		_radius.append(1.0)
		_fire_r.append(1.0)
		_strength.append(1.0)
		_centre.append(Vector3.ZERO)
		_sun.append(Vector3.UP)
		_driven.append(0)
		_surge.append(0.0)
		_floor.append(NAN)
		_glow_set.append(-1.0)
		_skirt.append(0)
		_sheet.append(Vector2(-1.0, -1.0))


func _instance(mesh: Mesh, mat: ShaderMaterial) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	add_child(mi)
	return mi








func fire_blast(kind: int, grad: bool, size: float, at: Vector3, sun_toward: Vector3, 
		shade: Color, dust: Color) -> void :
	var spec: Vector3 = GRAD if grad else KINDS.get(kind, Vector3.ZERO)
	if spec.x <= 0.0:
		return
	var h: = ExplosionFX.plate_hash(HASH_KIND + (99 if grad else kind), Vector3(at.x, 0.0, at.z))
	if not every and _unit(h, 0) >= SHARE:
		return
	var dealt: = lerpf(SIZE_RANGE.x, SIZE_RANGE.y, _unit(h, 1374496523))
	var strength: = lerpf(STRENGTH_RANGE.x, STRENGTH_RANGE.y, _unit(h, 739982445))
	var base: = spec.x
	var life: = VEHICLE_LIFE * sqrt(spec.x / VEHICLE_RADIUS)
	if kind == ExplosionFX.Kind.VEHICLE and not grad:
		if radius_override > 0.0:
			base = radius_override
		if life_override > 0.0:
			life = life_override
	var grow: = clampf(size / spec.z, 0.5, 2.5)
	fire(at, base * grow * dealt, life * sqrt(grow * dealt), spec.y * grow, 
		sun_toward, shade, dust, strength, 1.0 + _unit(h, 2135587861) * 999.0)



static func _unit(h: int, salt: int) -> float:
	return float(ExplosionFX._mix32(h ^ salt) & 65535) / 65535.0 if salt != 0\
	else float(h & 65535) / 65536.0







func fire(at: Vector3, radius: float, seconds: float, fire_radius: float, 
		sun_toward: Vector3, shade: Color, dust: Color, strength: = 1.0, 
		noise_seed: = -1.0, floor_y: = NAN) -> int:
	if _near.is_empty():
		return -1
	var i: = _next
	_next = (_next + 1) % _near.size()
	if noise_seed < 0.0:
		noise_seed = randf_range(1.0, 1000.0)
	var sun: = sun_toward.normalized() if sun_toward.length() > 0.001 else Vector3.UP
	if sun.y < 0.05:
		sun = Vector3(sun.x, 0.05, sun.z).normalized()
	for mi in [_near[i], _far[i]]:
		if mi.is_inside_tree():
			mi.global_position = at
		else:
			mi.position = at
		mi.visible = true
	_shadow[i].visible = shadow_enabled
	for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
		mat.set_shader_parameter("centre", at)
		mat.set_shader_parameter("seed", noise_seed)
		mat.set_shader_parameter("fire_r", fire_radius)
		mat.set_shader_parameter("fluff_scale", maxf(radius * 0.09, 0.5))
	var snow: = ExplosionFX.plate_style == "snow"
	for mat in [_near_mats[i], _far_mats[i]]:
		mat.set_shader_parameter("foot_color", dust)
		mat.set_shader_parameter("multi_gain", SNOW_MULTI_GAIN if snow else MULTI_GAIN)
		mat.set_shader_parameter("cloud_color", SNOW_CLOUD if snow else CLOUD)
	_shadow_mats[i].set_shader_parameter("sun_toward", sun)
	_shadow_mats[i].set_shader_parameter("shade", shade)


	_shadow_mats[i].set_shader_parameter("strength", SNOW_SHADOW_STRENGTH if snow else SHADOW_STRENGTH)
	_age[i] = 0.0
	_life[i] = maxf(seconds, 0.1)
	_radius[i] = maxf(radius, 1.0)
	_fire_r[i] = maxf(fire_radius, 0.2)
	_strength[i] = maxf(strength, 0.0)
	_centre[i] = at
	_sun[i] = sun

	_driven[i] = 0
	_surge[i] = 0.0
	_floor[i] = floor_y
	_glow_set[i] = -1.0
	_skirt[i] = 0
	_sheet[i] = Vector2(-1.0, -1.0)
	for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
		mat.set_shader_parameter("lobes", LOBES)
	for mat in [_near_mats[i], _far_mats[i]]:
		mat.set_shader_parameter("glow_color", GLOW_COLOR)
		mat.set_shader_parameter("glow_r", 0.0)
	for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
		mat.set_shader_parameter("surge", 0.0)
		mat.set_shader_parameter("cap_thin", 0.0)
	_pose(i, 0.0)
	return i







func drive(i: int, front_r: float, t01: float, delta: float) -> void :
	if i < 0 or i >= _near.size() or _age[i] < 0.0:
		return
	_driven[i] = 1
	_age[i] = clampf(t01, 0.0, 1.0) * _life[i]
	if t01 >= 1.0:
		_age[i] = -1.0
		_near[i].visible = false
		_far[i].visible = false
		_shadow[i].visible = false
		return
	_pose(i, delta, front_r)








func set_surge(i: int, height: float, dust: Color, map_half: = 1000000.0, skirt: = false) -> void :
	if i < 0 or i >= _near.size():
		return
	_skirt[i] = 1 if skirt else 0
	_surge[i] = maxf(height, 1.0)
	for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
		mat.set_shader_parameter("surge", 1.0)
		mat.set_shader_parameter("surge_h", _surge[i])

		mat.set_shader_parameter("map_half", map_half)


		mat.set_shader_parameter("fluff_scale", _surge[i] * 0.55)
	for mat in [_near_mats[i], _far_mats[i]]:
		mat.set_shader_parameter("cloud_color", dust)
		mat.set_shader_parameter("foot_color", dust)

		mat.set_shader_parameter("multi_gain", 1.15)





func set_surge_h(i: int, height: float) -> void :
	if i < 0 or i >= _near.size() or _surge[i] <= 0.0:
		return
	_surge[i] = maxf(height, 1.0)
	for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
		mat.set_shader_parameter("surge_h", _surge[i])
		mat.set_shader_parameter("fluff_scale", _surge[i] * 0.55)










func set_sheet(i: int, young: float, old: float, gain: = -1.0, lobes: = -1.0) -> void :
	if i < 0 or i >= _near.size():
		return
	_sheet[i] = Vector2(young, old)
	if gain > 0.0:
		for mat in [_near_mats[i], _far_mats[i]]:
			mat.set_shader_parameter("multi_gain", gain)
	if lobes >= 0.0:
		for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
			mat.set_shader_parameter("lobes", lobes)





func set_cap_thin(i: int, k: float) -> void :
	if i < 0 or i >= _near.size():
		return
	for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
		mat.set_shader_parameter("cap_thin", clampf(k, 0.0, 1.0))







func set_glow(i: int, amount: float, color: Color, reach: = 0.0) -> void :
	if i < 0 or i >= _near.size():
		return
	_glow_set[i] = maxf(amount, 0.0)
	for mat in [_near_mats[i], _far_mats[i]]:
		mat.set_shader_parameter("glow_color", Vector3(color.r, color.g, color.b))
		mat.set_shader_parameter("glow_r", reach)


func _process(delta: float) -> void :


	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		for i in _near.size():
			if _age[i] >= 0.0:
				_near_mats[i].set_shader_parameter("cam_near", cam.near)
				_far_mats[i].set_shader_parameter("cam_near", cam.near)
	for i in _near.size():
		if _age[i] < 0.0 or _driven[i] != 0:
			continue
		_age[i] += delta
		if _age[i] >= _life[i]:
			_age[i] = -1.0
			_near[i].visible = false
			_far[i].visible = false
			_shadow[i].visible = false
			continue
		_pose(i, delta)




func _pose(i: int, delta: float, front_r: = -1.0) -> void :
	var t: = clampf(_age[i] / _life[i], 0.0, 1.0)
	var r0: = _fire_r[i] * 0.8
	var span: = _radius[i] - r0
	var front: = r0 + span * (1.0 - pow(1.0 - t, GROWTH))

	var speed: = span * GROWTH * pow(1.0 - t, GROWTH - 1.0) / _life[i]

	if front_r >= 0.0:
		var was: = float(_near_mats[i].get_shader_parameter("front"))
		speed = maxf(front_r - was, 0.0) / maxf(delta, 1.0 / 120.0)
		front = front_r
	var edge: = maxf(0.025 * front, speed * maxf(delta, 1.0 / 60.0) * 0.6)
	var width: = lerpf(0.08, 0.2, t) * front

	if _sheet[i].x > 0.0:
		width = lerpf(_sheet[i].x, _sheet[i].y, t) * front
		edge = minf(edge, 0.012 * front + 0.5)

	var amp: = smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.45, 1.0, t))


	if _surge[i] > 0.0:
		width = lerpf(0.22, 0.4, t) * front
		edge = maxf(edge, 0.04 * front)
		amp = smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.55, 1.0, t))


		if _skirt[i] != 0:
			width = lerpf(0.035, 0.09, t) * front + 2.0
			edge = maxf(edge, 0.012 * front + 0.6)
			amp = smoothstep(0.0, 0.02, t) * (1.0 - smoothstep(0.6, 1.0, t))

	var density: = - log(1.0 - FACE_ALPHA) / maxf(width, 0.1) * amp * 1.25 * _strength[i]
	var breakup: = smoothstep(0.2, 1.0, t)
	if _surge[i] > 0.0:
		breakup = smoothstep(0.35, 1.0, t) * 0.85


		if _skirt[i] != 0:
			breakup = 0.45 + 0.4 * t
	var glow: = exp( - t / 0.12)

	if _glow_set[i] >= 0.0:
		glow = _glow_set[i]
	for mat in [_near_mats[i], _far_mats[i], _shadow_mats[i]]:
		mat.set_shader_parameter("front", front)
		mat.set_shader_parameter("width", width)
		mat.set_shader_parameter("edge", edge)
		mat.set_shader_parameter("density", density)
		mat.set_shader_parameter("breakup", breakup)
	_near_mats[i].set_shader_parameter("glow", glow)
	_far_mats[i].set_shader_parameter("glow", glow)


	var reach: = front * (1.0 + LOBES) + edge
	_near[i].scale = Vector3.ONE * reach * 1.03
	_far[i].scale = Vector3.ONE * reach * 1.03
	_place_shadow(i, reach)





func _place_shadow(i: int, reach: float) -> void :
	if not _shadow[i].visible:
		return
	var sun: = _sun[i]
	var flat: = Vector3( - sun.x, 0.0, - sun.z)
	var down: = flat.normalized() if flat.length() > 0.001 else Vector3.RIGHT
	var cot: = clampf(flat.length() / maxf(sun.y, 0.05), 0.0, MAX_COT)
	var side: = down.cross(Vector3.UP).normalized()
	var along: = reach * (2.0 + cot) + 2.0
	var across: = reach * 2.0 + 2.0

	var c: = _centre[i]
	if not is_nan(_floor[i]):
		c = Vector3(c.x, _floor[i], c.z)
	var origin: = c + down * (reach * cot * 0.5) + Vector3.UP * 3.0
	var xf: = Transform3D(Basis(down * along, Vector3.UP * 12.0, side * across), origin)
	if _shadow[i].is_inside_tree():
		_shadow[i].global_transform = xf
	else:
		_shadow[i].transform = xf


func clear() -> void :
	for i in _near.size():
		_age[i] = -1.0
		_driven[i] = 0
		_near[i].visible = false
		_far[i].visible = false
		_shadow[i].visible = false
