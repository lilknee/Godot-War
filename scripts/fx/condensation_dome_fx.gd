class_name CondensationDomeFX
extends Node3D


































const SHADER: = "res://shaders/condensation_dome.gdshader"
const SHADOW_SHADER: = "res://shaders/condensation_dome_shadow.gdshader"



const POOL: = 8





const KINDS: = {
	ExplosionFX.Kind.VEHICLE: Vector3(12.0, 0.4, 1.3), 
	ExplosionFX.Kind.SHELL: Vector3(7.0, 0.31, 1.0), 
	ExplosionFX.Kind.BOMB_SMALL: Vector3(8.0, 0.34, 1.0), 
	ExplosionFX.Kind.BOMB: Vector3(11.0, 0.39, 1.0), 
	ExplosionFX.Kind.HEAVY_ARTILLERY: Vector3(11.0, 0.39, 1.0), 
	ExplosionFX.Kind.AIR_BOMB: Vector3(18.0, 0.5, 1.0), 
}

const GRAD: = Vector3(8.0, 0.34, 1.0)


const SHARE: = {
	ExplosionFX.Kind.VEHICLE: 0.75, 
	ExplosionFX.Kind.SHELL: 0.55, 
	ExplosionFX.Kind.BOMB_SMALL: 0.6, 
	ExplosionFX.Kind.BOMB: 0.65, 
	ExplosionFX.Kind.HEAVY_ARTILLERY: 0.65, 
	ExplosionFX.Kind.AIR_BOMB: 0.75, 
}
const GRAD_SHARE: = 0.55


const MIN_VEHICLE_SIZE: = 1.0


const SIZE_RANGE: = Vector2(0.8, 1.2)
const STRENGTH_RANGE: = Vector2(0.75, 1.25)


const FIRE_SHARE: = 0.28


const SHADOW_PRIORITY: = -1


const MAX_COT: = 2.4

const SHADOW_STRENGTH: = 0.5


const HASH_KIND: = 211





const U_PEAK: = 0.5
const GROW_POW: = 0.55






const SPREAD_TAU: = 0.3



const FLASH: = 0.9
const FLASH_HOLD: = Vector2(0.128, 0.288)



const GLOW: = 7.0
const GLOW_HOLD: = 0.08
const GLOW_TAU: = 0.12

const WHOLE: = Vector2(0.6, 3.0)





const FACE_TAU: = 7.0
const THIN_FROM: = 0.228
const THIN_TAU: = 0.125



const HOLLOW: = Vector3(0.256, 0.6, 0.65)

const BREAKUP: = Vector2(0.36, 1.0)







const SQUASH: = Vector4(0.85, 0.62, 0.08, 0.32)



const EDGE: = Vector2(0.07, 0.2)
const LUMP: = Vector2(0.08, 0.12)

static var enabled: = not UserArgs.args.has("--nowhitedome")
static var every: = UserArgs.args.has("--whitedomeall")








static var scud_on: = not UserArgs.args.has("--noscudshock")

static var _scud: Array[Vector2] = []
const SCUD_R: = 4.0

const SCUD_MAX: = 16


const SCUD_DEAL: = Vector2(1.0, 0.95)

static var steps: = 10

static var _noise: NoiseTexture3D = null

var _near: Array[MeshInstance3D] = []
var _far: Array[MeshInstance3D] = []
var _near_mats: Array[ShaderMaterial] = []
var _far_mats: Array[ShaderMaterial] = []
var _shadow: Array[MeshInstance3D] = []
var _shadow_mats: Array[ShaderMaterial] = []
var _sun: Array[Vector3] = []
var _age: = PackedFloat32Array()
var _life: = PackedFloat32Array()
var _radius: = PackedFloat32Array()
var _strength: = PackedFloat32Array()



var _born: = PackedInt64Array()
var _next: = 0




static func noise_tex() -> NoiseTexture3D:
	if _noise == null:
		var n: = FastNoiseLite.new()
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.seed = 20261020
		n.frequency = 0.0625
		n.fractal_type = FastNoiseLite.FRACTAL_FBM
		n.fractal_octaves = 3
		var t: = NoiseTexture3D.new()
		t.width = 64
		t.height = 64
		t.depth = 64
		t.seamless = true
		t.seamless_blend_skirt = 0.15
		t.noise = n
		_noise = t
	return _noise



static func front_share(u: float) -> float:
	if u <= U_PEAK:
		return pow(maxf(u, 0.0) / U_PEAK, GROW_POW)
	return 1.0 + GROW_POW / U_PEAK * SPREAD_TAU * (1.0 - exp( - (u - U_PEAK) / SPREAD_TAU))


func build(pool: = POOL) -> void :
	var shader: Shader = load(SHADER)
	var shadow_shader: Shader = load(SHADOW_SHADER)
	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	var sphere: = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 40
	sphere.rings = 20
	var noise: = noise_tex()
	for i in pool:
		for far in [false, true]:
			var mat: = ShaderMaterial.new()
			mat.shader = shader
			mat.set_shader_parameter("far_half", 1.0 if far else 0.0)
			mat.set_shader_parameter("noise_tex", noise)
			var mi: = MeshInstance3D.new()
			mi.mesh = sphere
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visible = false


			mi.sorting_use_aabb_center = false
			add_child(mi)
			if far:
				_far.append(mi)
				_far_mats.append(mat)
			else:
				_near.append(mi)
				_near_mats.append(mat)
		var smat: = ShaderMaterial.new()
		smat.shader = shadow_shader
		smat.render_priority = SHADOW_PRIORITY
		var sm: = MeshInstance3D.new()
		sm.mesh = box
		sm.material_override = smat
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sm.visible = false
		add_child(sm)
		_shadow.append(sm)
		_shadow_mats.append(smat)
		_sun.append(Vector3.UP)
		_born.append(0)
		_age.append(-1.0)
		_life.append(1.0)
		_radius.append(1.0)
		_strength.append(1.0)






func fire_blast(kind: int, grad: bool, size: float, at: Vector3, sun_toward: Vector3, 
		shade: = Color(0.24, 0.2, 0.19), over: = 1.0) -> int:
	var d: = deal(kind, grad, size, at, over)
	if d.x <= 0.0:
		return -1
	return fire(at, d.x, d.y, sun_toward, d.z, d.w, shade)







static func deal(kind: int, grad: bool, size: float, at: Vector3, over: = 1.0) -> Vector4:
	var spec: Vector3 = GRAD if grad else KINDS.get(kind, Vector3.ZERO)
	if spec.x <= 0.0:
		return Vector4.ZERO
	if kind == ExplosionFX.Kind.VEHICLE and not grad and size < MIN_VEHICLE_SIZE:
		return Vector4.ZERO
	var share: float = GRAD_SHARE if grad else float(SHARE.get(kind, 0.0))
	var h: = ExplosionFX.plate_hash(HASH_KIND + (50 if grad else kind), Vector3(at.x, 0.0, at.z))
	var scud: = is_scud(at)
	if not every and not scud and over <= 1.0 and _unit(h, 0) >= share:
		return Vector4.ZERO
	var dealt: = SCUD_DEAL.x if scud else lerpf(SIZE_RANGE.x, SIZE_RANGE.y, _unit(h, 1374496523))
	var strength: = SCUD_DEAL.y if scud else lerpf(STRENGTH_RANGE.x, STRENGTH_RANGE.y, _unit(h, 739982445))
	var grow: = clampf(size / spec.z, 0.6, 2.0) * dealt * maxf(over, 1.0)
	return Vector4(spec.x * grow, spec.y * sqrt(grow), strength, 
		1.0 + _unit(h, 2135587861) * 997.0)



static func mark_scud(at: Vector3) -> void :
	if not scud_on:
		return
	if _scud.size() >= SCUD_MAX:
		_scud.remove_at(0)
	_scud.append(Vector2(at.x, at.z))



static func unmark_scud(at: Vector3) -> void :
	var p: = Vector2(at.x, at.z)
	var best: = -1
	var best_d: = SCUD_R
	for i in _scud.size():
		var d: = _scud[i].distance_to(p)
		if d <= best_d:
			best_d = d
			best = i
	if best >= 0:
		_scud.remove_at(best)



static func is_scud(at: Vector3) -> bool:
	if _scud.is_empty():
		return false
	var p: = Vector2(at.x, at.z)
	for m in _scud:
		if m.distance_to(p) <= SCUD_R:
			return true
	return false



static func _unit(h: int, salt: int) -> float:
	return float(ExplosionFX._mix32(h ^ salt) & 65535) / 65535.0 if salt != 0\
	else float(h & 65535) / 65536.0




func fire(at: Vector3, radius: float, seconds: float, sun_toward: Vector3, 
		strength: = 1.0, noise_seed: = -1.0, shade: = Color(0.24, 0.2, 0.19)) -> int:
	if _near.is_empty() or not enabled:
		return -1
	var i: = _next
	_next = (_next + 1) % _near.size()
	if noise_seed < 0.0:
		noise_seed = randf_range(1.0, 998.0)
	var sun: = sun_toward.normalized() if sun_toward.length() > 0.001 else Vector3.UP
	if sun.y < 0.05:
		sun = Vector3(sun.x, 0.05, sun.z).normalized()
	for mi in [_near[i], _far[i]]:
		if mi.is_inside_tree():
			mi.global_position = at
		else:
			mi.position = at
		mi.visible = true
	for mat in [_near_mats[i], _far_mats[i]]:
		mat.set_shader_parameter("centre", at)
		mat.set_shader_parameter("seed", noise_seed)
		mat.set_shader_parameter("sun_toward", sun)
		mat.set_shader_parameter("fire_r", maxf(radius * FIRE_SHARE, 0.5))
		mat.set_shader_parameter("max_steps", steps)
	_shadow[i].visible = true
	_shadow_mats[i].set_shader_parameter("centre", at)
	_shadow_mats[i].set_shader_parameter("sun_toward", sun)
	_shadow_mats[i].set_shader_parameter("shade", Vector3(shade.r, shade.g, shade.b))
	_shadow_mats[i].set_shader_parameter("strength", SHADOW_STRENGTH)
	_sun[i] = sun
	_age[i] = 0.0
	_born[i] = Engine.get_process_frames()
	_life[i] = maxf(seconds, 0.08)
	_radius[i] = maxf(radius, 1.0)
	_strength[i] = maxf(strength, 0.0)
	_pose(i)
	return i



func near_mesh(i: int) -> MeshInstance3D:
	return _near[i] if i >= 0 and i < _near.size() else null


func far_mesh(i: int) -> MeshInstance3D:
	return _far[i] if i >= 0 and i < _far.size() else null








func near_lead(i: int) -> float:
	return _radius[i] if i >= 0 and i < _radius.size() else 0.0


func _process(delta: float) -> void :
	var frame: = Engine.get_process_frames()
	for i in _near.size():
		if _age[i] < 0.0 or _born[i] == frame:
			continue
		_age[i] += delta
		if _age[i] >= _life[i]:
			_age[i] = -1.0
			_near[i].visible = false
			_far[i].visible = false
			_shadow[i].visible = false
			continue
		_pose(i)




func _pose(i: int) -> void :
	var u: = clampf(_age[i] / _life[i], 0.0, 1.0)
	var front: = _radius[i] * maxf(front_share(u), 0.02)
	var k: = _strength[i]

	var soft: = smoothstep(0.24, 0.64, u)
	var edge: = front * lerpf(EDGE.x, EDGE.y, soft) + 0.15
	var lump: = lerpf(LUMP.x, LUMP.y, soft)
	var squash: = lerpf(SQUASH.x, SQUASH.y, smoothstep(SQUASH.z, SQUASH.w, u))
	var hollow: = smoothstep(HOLLOW.x, HOLLOW.y, u) * HOLLOW.z

	var tau: = FACE_TAU * exp( - maxf(u - THIN_FROM, 0.0) / THIN_TAU)\
	* (1.0 - smoothstep(0.82, 1.0, u)) * k

	var fire_r: = _radius[i] * FIRE_SHARE
	var thick: = maxf(front * (1.0 - hollow) - fire_r * 0.85 * (1.0 - hollow), 0.3)
	var flash: = FLASH * smoothstep(0.0, 0.028, u)\
	* (1.0 - smoothstep(FLASH_HOLD.x, FLASH_HOLD.y, u)) * k
	var glow: = GLOW * smoothstep(0.0, 0.024, u) * exp( - maxf(u - GLOW_HOLD, 0.0) / GLOW_TAU) * k
	var density: = tau / thick


	var pose_a: = Vector4(front, edge, lump, hollow)
	var pose_b: = Vector4(density, smoothstep(BREAKUP.x, BREAKUP.y, u), _age[i] * 0.9, 
		smoothstep(WHOLE.x, WHOLE.y, tau))
	var pose_c: = Vector3(flash, glow, squash)
	for mat in [_near_mats[i], _far_mats[i]]:
		mat.set_shader_parameter(&"pose_a", pose_a)
		mat.set_shader_parameter(&"pose_b", pose_b)
		mat.set_shader_parameter(&"pose_c", pose_c)


	var reach: = (front * (1.0 + lump) + edge) * 1.04
	_near[i].scale = Vector3(reach, reach * squash, reach)
	_far[i].scale = Vector3(reach, reach * squash, reach)
	_shadow_mats[i].set_shader_parameter(&"pose", Vector4(front, 
		maxf(front * (1.0 - lump) * hollow - edge, 0.0), density, squash))
	_place_shadow(i, reach)





func _place_shadow(i: int, reach: float) -> void :
	var sun: = _sun[i]
	var flat: = Vector3( - sun.x, 0.0, - sun.z)
	var down: = flat.normalized() if flat.length() > 0.001 else Vector3.RIGHT
	var cot: = clampf(flat.length() / maxf(sun.y, 0.05), 0.0, MAX_COT)
	var side: = down.cross(Vector3.UP).normalized()
	var along: = reach * (2.0 + cot) + 2.0
	var across: = reach * 2.0 + 2.0
	var c: = _near[i].global_position if _near[i].is_inside_tree() else _near[i].position
	var origin: = c + down * (reach * cot * 0.5) + Vector3.UP * 2.0
	var xf: = Transform3D(Basis(down * along, Vector3.UP * 10.0, side * across), origin)
	if _shadow[i].is_inside_tree():
		_shadow[i].global_transform = xf
	else:
		_shadow[i].transform = xf


func clear() -> void :
	for i in _near.size():
		_age[i] = -1.0
		_near[i].visible = false
		_far[i].visible = false
		_shadow[i].visible = false
