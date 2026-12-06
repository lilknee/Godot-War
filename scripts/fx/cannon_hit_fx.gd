class_name CannonHitFX
extends Node3D


























const SHADER: = "res://shaders/cannon_flash.gdshader"
const SELF_PATH: = "res://scripts/fx/cannon_hit_fx.gd"

const POOL: = 20

const REACH: = 2.7
const LIFE: = Vector2(0.2, 0.3)

const STANDOFF: = 0.16



const GLARE_TINT: = Color(1.0, 0.66, 0.3)
static var warm_glare: = not UserArgs.args.has("--oldcannonglare")

const LIGHT_COL: = Color(1.0, 0.76, 0.42)
const LIGHT_ENERGY: = 6.0

const PRIORITY: = 6


static var on: = not UserArgs.args.has("--oldcannonhit")
static var _of: = {}


const NET_EV: = 127
static var net_sent: = [0, 0]

var game: Node = null
var _mesh: Array[MeshInstance3D] = []
var _age: = PackedFloat32Array()
var _life: = PackedFloat32Array()
var _born: = PackedInt64Array()
var _next: = 0
var _rng: = RandomNumberGenerator.new()





static func of(g: Node):
	if g == null:
		return null
	var key: = g.get_instance_id()
	var s = _of.get(key)
	if s != null and is_instance_valid(s):
		return s
	s = (load(SELF_PATH) as GDScript).new()
	s.name = "CannonHitFX"
	s.game = g
	g.add_child(s)
	_of[key] = s
	return s


func _ready() -> void :
	FxPin.pin(self)
	_rng.seed = 803904
	var shader: Shader = load(SHADER) if ResourceLoader.exists(SHADER) else null
	if shader == null:
		push_warning("CannonHitFX: no shader at %s" % SHADER)
		return
	var mat: = ShaderMaterial.new()
	mat.shader = shader
	mat.render_priority = PRIORITY
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	for i in POOL:
		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-1.0, -1.0, -1.0), Vector3(2.0, 2.0, 2.0))
		mi.visible = false
		add_child(mi)
		_mesh.append(mi)
		_age.append(-1.0)
		_life.append(0.2)
		_born.append(0)




func hit(at: Vector3, incoming: Vector3, normal: Vector3, size: = 1.0, deck_y: = 0.0, 
		air: = false) -> void :
	if not BlackFog.fx_ok(at):
		return
	var n: = normal.normalized() if normal.length_squared() > 0.01 else Vector3.UP
	if n.dot(incoming) > 0.0:
		n = - n
	var layer: = TunnelNet.fx_layer(at)
	if not _mesh.is_empty():
		var i: = _next
		_next = (_next + 1) % _mesh.size()
		var mi: = _mesh[i]
		TunnelNet.relayer(mi, layer)
		var reach: = REACH * size * _rng.randf_range(0.85, 1.15)
		var src: = at + n * reach * STANDOFF
		if mi.is_inside_tree():
			mi.global_position = src
		else:
			mi.position = src
		mi.scale = Vector3.ONE * reach * 2.0
		_life[i] = _rng.randf_range(LIFE.x, LIFE.y) * (1.0 + (size - 1.0) * 0.5)
		mi.set_instance_shader_parameter(&"age", 0.0)
		mi.set_instance_shader_parameter(&"life", _life[i])
		mi.set_instance_shader_parameter(&"seed", _rng.randf() * 10.0)
		mi.set_instance_shader_parameter(&"strength", _rng.randf_range(0.85, 1.1))
		mi.visible = true
		_age[i] = 0.0
		_born[i] = Engine.get_process_frames()
	if game != null and game.has_method("flash_light"):
		game.flash_light(at + n * 0.7, LIGHT_COL, LIGHT_ENERGY * size)
	var rf = game.get("_ricochets") if game != null else null
	if rf != null:
		rf.cannon(at, incoming, n, size, deck_y, air)





static func net_send(g: Node, at: Vector3, dir: Vector3, n: Vector3, size: float, air: bool) -> void :
	if g == null or not Net.tells():
		return
	var ng = g.get("net_game")
	if ng == null or not ng.is_live():
		return
	ng.rec([NET_EV, at, dir, n, size, air])
	net_sent[1 if air else 0] += 1


func _process(delta: float) -> void :
	var frame: = Engine.get_process_frames()
	for i in _mesh.size():
		if _age[i] < 0.0 or _born[i] == frame:
			continue
		_age[i] += delta
		if _age[i] >= _life[i]:
			_age[i] = -1.0
			_mesh[i].visible = false
			continue
		_mesh[i].set_instance_shader_parameter(&"age", _age[i])
