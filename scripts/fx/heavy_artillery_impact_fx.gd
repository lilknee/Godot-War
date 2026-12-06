class_name HeavyArtilleryImpactFX
extends Node3D






const SHADER: = "res://shaders/heavy_artillery_shockwave.gdshader"



const POOL: = 8

var _mesh: Array[MeshInstance3D] = []
var _mats: Array[ShaderMaterial] = []
var _age: = PackedFloat32Array()
var _life: = PackedFloat32Array()
var _next: = 0


func build() -> void :
	var shader: Shader = load(SHADER)
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	for i in POOL:
		var mat: = ShaderMaterial.new()
		mat.shader = shader


		mat.render_priority = -18
		mat.set_shader_parameter("progress", 1.0)

		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.rotation.x = - PI * 0.5
		mi.visible = false
		add_child(mi)
		_mesh.append(mi)
		_mats.append(mat)
		_age.append(-1.0)
		_life.append(1.0)




func fire(at: Vector3, diameter: float, effect_strength: float, 
		dust: Color, seconds: float) -> void :
	if _mesh.is_empty():
		return
	var i: = _next
	_next = (_next + 1) % _mesh.size()
	var place: = at + Vector3.UP * 0.075


	if _mesh[i].is_inside_tree():
		_mesh[i].global_position = place
	else:
		_mesh[i].position = place
	_mesh[i].scale = Vector3.ONE * maxf(diameter, 1.0)
	_mesh[i].visible = true
	_age[i] = 0.0
	_life[i] = maxf(seconds, 0.1)
	_mats[i].set_shader_parameter("progress", 0.0)
	_mats[i].set_shader_parameter("strength", maxf(effect_strength, 0.0))
	_mats[i].set_shader_parameter("seed", randf_range(1.0, 1000.0))
	_mats[i].set_shader_parameter("dust_color", dust)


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
		_mats[i].set_shader_parameter("progress", t)


func clear() -> void :
	for i in _mesh.size():
		_age[i] = -1.0
		_mesh[i].visible = false
