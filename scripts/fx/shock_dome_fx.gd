class_name ShockDomeFX
extends Node3D












const SHADER: = "res://shaders/shock_dome.gdshader"



const POOL: = 8


const GROWTH: = 2.6

static var enabled: = not UserArgs.args.has("--noshockdome")

var _mesh: Array[MeshInstance3D] = []
var _mats: Array[ShaderMaterial] = []
var _age: = PackedFloat32Array()
var _life: = PackedFloat32Array()
var _radius: = PackedFloat32Array()
var _next: = 0


func build() -> void :
	var shader: Shader = load(SHADER)
	var dome: = SphereMesh.new()
	dome.radius = 1.0
	dome.height = 1.0
	dome.is_hemisphere = true
	dome.radial_segments = 48
	dome.rings = 16
	for i in POOL:
		var mat: = ShaderMaterial.new()
		mat.shader = shader


		mat.render_priority = -17
		mat.set_shader_parameter("progress", 1.0)
		var mi: = MeshInstance3D.new()
		mi.mesh = dome
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		_mesh.append(mi)
		_mats.append(mat)
		_age.append(-1.0)
		_life.append(1.0)
		_radius.append(1.0)



func fire(at: Vector3, radius: float, effect_strength: float, seconds: float) -> void :
	if _mesh.is_empty():
		return
	var i: = _next
	_next = (_next + 1) % _mesh.size()
	var place: = at + Vector3.UP * 0.2
	if _mesh[i].is_inside_tree():
		_mesh[i].global_position = place
	else:
		_mesh[i].position = place
	_mesh[i].scale = Vector3.ONE * 0.5
	_mesh[i].visible = true
	_age[i] = 0.0
	_life[i] = maxf(seconds, 0.1)
	_radius[i] = maxf(radius, 1.0)
	_mats[i].set_shader_parameter("progress", 0.0)
	_mats[i].set_shader_parameter("strength", maxf(effect_strength, 0.0))
	_mats[i].set_shader_parameter("seed", randf_range(1.0, 1000.0))
	_centre(i)


func _process(delta: float) -> void :
	for i in _mesh.size():
		if _age[i] < 0.0:
			continue
		_age[i] += delta
		var t: = _age[i] / _life[i]
		if t >= 1.0:
			_age[i] = -1.0
			_mesh[i].visible = false
			continue
		var r: = _radius[i] * (1.0 - pow(1.0 - t, GROWTH))
		_mesh[i].scale = Vector3.ONE * maxf(r, 0.5)
		_mats[i].set_shader_parameter("progress", t)
		_centre(i)



func _centre(i: int) -> void :
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return
	var p: = cam.unproject_position(_mesh[i].global_position)
	var vs: = get_viewport().get_visible_rect().size
	if vs.x > 0.0 and vs.y > 0.0:
		_mats[i].set_shader_parameter("centre_uv", Vector2(p.x / vs.x, p.y / vs.y))


func clear() -> void :
	for i in _mesh.size():
		_age[i] = -1.0
		_mesh[i].visible = false
