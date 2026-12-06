class_name RotorWash
extends MeshInstance3D
































const SHADER: = "res://shaders/rotor_wash.gdshader"







const LIFT: = 0.045



const RISE: = 4.5
const FALL: = 2.2


const HOLD_FOR: = 0.25




const DRIFT_FULL: = 9.0














const QUAD_F: = 2.7
const RING_F: = 0.72






static var enabled: = true

var _mat: ShaderMaterial = null
var _time: = 0.0
var _want: = 0.0
var _have: = 0.0









var _hold_t: = 0.0



var _drift: = Vector2.ZERO


func _init() -> void :
	var pm: = PlaneMesh.new()
	pm.size = Vector2(1.0, 1.0)

	pm.subdivide_width = 0
	pm.subdivide_depth = 0
	mesh = pm
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


	sorting_offset = 0.6
	visible = false
	var sh: Shader = load(SHADER) if ResourceLoader.exists(SHADER) else null
	if sh == null:
		push_warning("%s missing -- rotor wash will not draw" % SHADER)
		return
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("seed", randf() * 8.0)
	_mat.set_shader_parameter("spin", 1.0)
	material_override = _mat










func hold(at: Vector3, diameter: float, power: float, 
		travel: = Vector2.ZERO) -> void :
	_hold_t = HOLD_FOR
	_want = clampf(power, 0.0, 1.0)
	global_position = Vector3(at.x, at.y + LIFT, at.z)
	scale = Vector3(diameter, 1.0, diameter)





	var d: = travel / DRIFT_FULL
	if d.length() > 1.0:
		d = d.normalized()
	_drift = _drift.lerp(d, 0.12)




func set_strength(power: float) -> void :
	_want = clampf(power, 0.0, 1.0)


func _process(delta: float) -> void :


	_hold_t = maxf(0.0, _hold_t - delta)
	if _hold_t <= 0.0:
		_want = 0.0
	_have = move_toward(_have, _want, (RISE if _want > _have else FALL) * delta)
	visible = enabled and _have > 0.004
	if not visible or _mat == null:
		return
	_time += delta
	_mat.set_shader_parameter("time", _time)
	_mat.set_shader_parameter("strength", _have)
	_mat.set_shader_parameter("drift", _drift)




func set_deck(half: float) -> void :
	if _mat != null:
		_mat.set_shader_parameter("deck_half", half)



func release() -> void :
	_want = 0.0
	_hold_t = 0.0
