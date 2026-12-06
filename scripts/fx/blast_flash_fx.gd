class_name BlastFlashFX
extends Node3D



















const SHADER: = "res://shaders/blast_flash.gdshader"


const POOL: = 16





const REACH: = {
	ExplosionFX.Kind.GRENADE: Vector2(2.4, 1.0), 
	ExplosionFX.Kind.ROCKET: Vector2(3.0, 1.0), 
	ExplosionFX.Kind.SHELL: Vector2(4.7, 1.0), 
	ExplosionFX.Kind.VEHICLE: Vector2(8.0, 1.3), 
	ExplosionFX.Kind.BOMB_SMALL: Vector2(5.4, 1.0), 
	ExplosionFX.Kind.BOMB: Vector2(7.4, 1.0), 
	ExplosionFX.Kind.HEAVY_ARTILLERY: Vector2(7.4, 1.0), 
	ExplosionFX.Kind.AIR_BOMB: Vector2(12.0, 1.0), 
}

const GRAD_REACH: = Vector2(5.4, 1.0)


const LIFT: = 0.2

const LIFE: = 0.32

const SPREAD: = 0.15

const PRIORITY: = 30

const HASH_KIND: = 223

static var enabled: = not UserArgs.args.has("--noblastflash")





static var oomph: = not UserArgs.args.has("--oldoomph")
const OOMPH_REACH: = 1.1
const OOMPH_STRENGTH: = 1.3
const OOMPH_SNOW: = 1.35


const OOMPH_LIGHT: = 1.25
const OOMPH_LIGHT_SNOW: = 1.4



static func light_oomph() -> float:
	if not oomph:
		return 1.0
	return OOMPH_LIGHT_SNOW if ExplosionFX.plate_style == "snow" else OOMPH_LIGHT

var _mesh: Array[MeshInstance3D] = []
var _age: = PackedFloat32Array()


var _born: = PackedInt64Array()
var _next: = 0


func build(pool: = POOL) -> void :
	var mat: = ShaderMaterial.new()
	mat.shader = load(SHADER)
	mat.render_priority = PRIORITY
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	for i in pool:
		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


		mi.custom_aabb = AABB(Vector3(-1.0, -1.0, -1.0), Vector3(2.0, 2.0, 2.0))
		mi.visible = false
		add_child(mi)
		_mesh.append(mi)
		_age.append(-1.0)
		_born.append(0)




static func reach_of(kind: int, size: float, grad: = false) -> float:
	var r: Vector2 = GRAD_REACH if grad else REACH.get(kind, REACH[ExplosionFX.Kind.GRENADE])
	return r.x * clampf(size / r.y, 0.4, 2.5)





func fire(at: Vector3, deck_y: float, reach: float, layer: = 1, air: = false) -> void :
	if _mesh.is_empty() or not enabled:
		return
	var i: = _next
	_next = (_next + 1) % _mesh.size()
	reach = maxf(reach, 0.5)
	var h: = ExplosionFX.plate_hash(HASH_KIND, Vector3(at.x, 0.0, at.z))
	var k: = 1.0 + SPREAD * (float(h & 65535) / 65535.0 * 2.0 - 1.0)
	if oomph:
		reach *= OOMPH_REACH
		k *= OOMPH_STRENGTH * (OOMPH_SNOW if ExplosionFX.plate_style == "snow" else 1.0)
	var src: = at if air else Vector3(at.x, maxf(at.y, deck_y) + reach * LIFT, at.z)
	var mi: = _mesh[i]
	TunnelNet.relayer(mi, layer)
	if mi.is_inside_tree():
		mi.global_position = src
	else:
		mi.position = src
	mi.scale = Vector3.ONE * reach * 2.0
	mi.set_instance_shader_parameter(&"age", 0.0)
	mi.set_instance_shader_parameter(&"strength", k)
	mi.set_instance_shader_parameter(&"seed", float((h >> 16) & 1023) * 0.01)
	mi.visible = true
	_age[i] = 0.0
	_born[i] = Engine.get_process_frames()


func _process(delta: float) -> void :
	var frame: = Engine.get_process_frames()
	for i in _mesh.size():
		if _age[i] < 0.0 or _born[i] == frame:
			continue
		_age[i] += delta
		if _age[i] >= LIFE:
			_age[i] = -1.0
			_mesh[i].visible = false
			continue
		_mesh[i].set_instance_shader_parameter(&"age", _age[i])


func clear() -> void :
	for i in _mesh.size():
		_age[i] = -1.0
		_mesh[i].visible = false
