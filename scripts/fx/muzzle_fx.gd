class_name MuzzleFX
extends Node3D



























const SHEET: = "res://Assets/Shoot/baked/muzzle_sheet.png"




const FLASHES: = 48



const SIZE: = 0.78



const GROW: = 1.18

var _quads: Array[MeshInstance3D] = []
var _mats: Array[ShaderMaterial] = []
var _age: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _size: PackedFloat32Array = PackedFloat32Array()
var _i: = 0

var _cols: = 3
var _rows: = 6
var _anchor: = 0.22
var _dur: = 0.062
var _have: = false


func setup() -> void :

	FxPin.pin(self)
	var tex: Texture2D = load(SHEET) if ResourceLoader.exists(SHEET) else null
	if tex == null:
		push_warning("MuzzleFX: no sheet at %s -- run tools/bake_muzzle.py. " % SHEET
			+ "Weapons fire without a flash.")
		return
	_have = true

	var meta: = SHEET.get_basename() + ".json"
	if FileAccess.file_exists(meta):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta))
		if parsed is Dictionary:
			_cols = int(parsed.get("cols", 3))
			_rows = int(parsed.get("rows", 6))
			_anchor = float(parsed.get("anchor", 0.22))
			_dur = float(parsed.get("duration", 0.062))

	var shader: Shader = load("res://shaders/explosion_flipbook.gdshader")
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE

	for i in FLASHES:
		var mat: = ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("sheet", tex)
		mat.set_shader_parameter("grid", Vector2(_cols, _rows))




		mat.set_shader_parameter("upright", false)
		mat.set_shader_parameter("strip", Vector2(0.0, _cols))




		mat.set_shader_parameter("ease", 1.0)




		mat.set_shader_parameter("fire_energy", 1.9)
		mat.set_shader_parameter("fire_lo", 0.02)
		mat.set_shader_parameter("fire_hi", 0.16)




		mat.set_shader_parameter("white_lo", 0.62)
		mat.set_shader_parameter("white_hi", 0.88)
		mat.set_shader_parameter("density", 0.85)




		mat.set_shader_parameter("soft_dist", 0.1)
		mat.set_shader_parameter("progress", 1.0)
		mat.set_shader_parameter("fade", 0.0)

		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3.ONE * -1.0, Vector3.ONE * 2.0)
		mi.visible = false
		add_child(mi)
		_quads.append(mi)
		_mats.append(mat)
		_age.append(-1.0)
		_life.append(_dur)
		_size.append(SIZE)













var flash_cap: = FLASHES


func flash(at: Vector3, dir: Vector3, scale: = 1.0, cam: Camera3D = null) -> void :
	if not _have:
		return
	if cam != null and is_instance_valid(cam) and not cam.is_position_in_frustum(at):
		return
	if dir.length_squared() < 1e-06:
		dir = Vector3.FORWARD
	dir = dir.normalized()

	var i: = _i
	_i = (_i + 1) % maxi(mini(flash_cap, _quads.size()), 1)
	var mi: = _quads[i]
	var mat: = _mats[i]

	TunnelNet.relayer(mi, TunnelNet.fx_layer(at))

	var s: = SIZE * scale * randf_range(0.88, 1.14)
	_size[i] = s



	mi.global_position = at + dir * ((0.5 - _anchor) * s)
	mi.scale = Vector3.ONE * s
	mi.visible = true

	var row: = randi() % _rows
	mat.set_shader_parameter("strip", Vector2(float(row * _cols), float(_cols)))
	mat.set_shader_parameter("progress", 0.0)
	mat.set_shader_parameter("fade", 1.0)
	mat.set_shader_parameter("roll", _roll_for(dir, cam))

	_age[i] = 0.0
	_life[i] = _dur












func _roll_for(dir: Vector3, cam: Camera3D) -> float:
	if cam == null:
		return 0.0
	var b: = cam.global_transform.basis
	var right: = b.x
	var up: = b.y
	var x: = dir.dot(right)
	var y: = dir.dot(up)
	if absf(x) < 1e-05 and absf(y) < 1e-05:



		return 0.0
	return - atan2(y, x)


func clear() -> void :
	for i in _quads.size():
		_quads[i].visible = false
		_age[i] = -1.0


func summary() -> String:
	return "muzzle %d variants" % _rows if _have\
	else "muzzle flashes OFF (run tools/bake_muzzle.py)"


func _process(delta: float) -> void :
	for i in _quads.size():
		if _age[i] < 0.0:
			continue
		_age[i] += delta
		var u: float = _age[i] / _life[i]
		if u >= 1.0:
			_quads[i].visible = false
			_age[i] = -1.0
			continue
		_mats[i].set_shader_parameter("progress", u)




		_mats[i].set_shader_parameter("fade", 1.0 if u < 0.62 else (1.0 - u) / 0.38)
		_quads[i].scale = Vector3.ONE * (_size[i] * lerpf(1.0, GROW, u))
