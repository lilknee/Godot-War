class_name AirburstFX
extends MeshInstance3D


























const SHADER: = preload("res://shaders/airburst.gdshader")

const LIFE: = 4.6

static var _mat: ShaderMaterial = null
static var _quad: QuadMesh = null

var _age: = 0.0


static func prewarm_resources() -> void :
	_shared()


static func _shared() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		_quad = QuadMesh.new()
		_quad.size = Vector2.ONE
	return _mat





static func burst(g: Node, at: Vector3, power: = 1.0, going: = Vector3.ZERO) -> void :
	if g == null:
		return
	var b: = AirburstFX.new()
	b.mesh = _quad if _quad != null else null
	g.add_child(b)
	b.global_position = at
	b.set_instance_shader_parameter("power", power)
	b.set_instance_shader_parameter("seed", randf())
	b.set_instance_shader_parameter("age", 0.0)
	if g.has_method("flash_light"):
		g.flash_light(at, Color(1.0, 0.8, 0.52), 15.0 * power)
	if g.has_method("spawn_trail_puff"):
		var soot: = Color(0.16, 0.15, 0.14, 0.0)
		for i in 5:
			var j: = Vector3(randf_range(-1.0, 1.0), randf_range(-0.5, 0.8), 
				randf_range(-1.0, 1.0)) * 1.4 * power
			g.spawn_trail_puff(at + j, 2.6 * power, soot, 2.2)
	if g.has_method("spawn_impact_sparks"):
		var fwd: = going.normalized() if going.length_squared() > 0.01 else Vector3.FORWARD
		var side: = fwd.cross(Vector3.UP)
		side = side.normalized() if side.length_squared() > 0.0001 else Vector3.RIGHT
		g.spawn_impact_sparks(at, - fwd, (fwd + Vector3.UP * 0.3).normalized(), 0.9 * power)
		g.spawn_impact_sparks(at, - side, side, 0.7 * power)
		g.spawn_impact_sparks(at, side, - side, 0.7 * power)


func _ready() -> void :
	material_override = _shared()
	if mesh == null:
		mesh = _quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED


	custom_aabb = AABB(Vector3(-9.0, -9.0, -9.0), Vector3(18.0, 18.0, 18.0))


func _process(delta: float) -> void :
	_age += delta
	set_instance_shader_parameter("age", _age)
	if _age >= LIFE:
		queue_free()
