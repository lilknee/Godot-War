class_name TurretPlumeFX
extends Node3D








































const ENABLED: = true

const DIR: = "res://Assets/Explosions/baked/"







const SHEETS: Array[String] = [
	"exp_ue_stalk_1", 
	"exp_ue_snap_1", 
	"exp_ue_jet_1", 
]



const QUADS: = 10





const LIFE_MIN: = 1.35
const LIFE_MAX: = 1.85
















const PLAY_FROM: = 0.2
const PLAY_TO: = 0.74




const SIZE_MIN: = 7.0
const SIZE_MAX: = 10.0



const GROW: = 1.22




const RISE: = 0.045
const WANE: = 0.52






const TINTS: Array[Color] = [
	Color(1.0, 0.99, 0.97), 
	Color(0.98, 0.98, 1.0), 
	Color(1.0, 0.97, 0.92), 
	Color(0.96, 0.97, 0.99), 
]







const GAIN_MIN: = 3.1
const GAIN_MAX: = 3.9








const MUZZLE_PUSH: = -0.55

var plume_cap: = QUADS

var _quads: Array[MeshInstance3D] = []
var _mats: Array[ShaderMaterial] = []
var _age: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _born: PackedFloat32Array = PackedFloat32Array()
var _i: = 0
var _have: = false





var _sets: Array[Dictionary] = []

var _half: = false


func setup() -> void :
	if not ENABLED:
		return
	_load_sheets()

	if _sets.is_empty():
		push_warning("TurretPlumeFX: no baked column sheets found in %s. "
			%DIR + "Tank guns fire without a muzzle plume.")
		return
	_have = true
	_build_quads()





func set_tier() -> void :
	if not ENABLED or not _have or _half == FxSheets.half:
		return

	for i in _quads.size():
		if _age[i] < 0.0:
			for p: String in ["sheet", "data_tex", "flow_tex"]:
				_mats[i].set_shader_parameter(p, null)
	_load_sheets()
	_have = not _sets.is_empty()



func _load_sheets() -> void :
	_sets.clear()
	_half = FxSheets.half
	for sheet_name in SHEETS:
		var path: = DIR + sheet_name + ".png"
		if not ResourceLoader.exists(path):
			continue
		var tex: Texture2D = load(FxSheets.path(path))
		if tex == null:
			continue
		var meta: = {}
		var meta_path: = DIR + sheet_name + ".json"
		if FileAccess.file_exists(meta_path):
			var parsed: Variant = JSON.parse_string(
				FileAccess.get_file_as_string(meta_path))
			if parsed is Dictionary:
				meta = parsed
		var plate: = {
			"tex": tex, 
			"grid": Vector2(float(meta.get("cols", 8)), float(meta.get("rows", 8))), 
			"ease": float(meta.get("ease", 1.0)), 


			"deck": clampf(float(meta.get("deck", 0.08)), 0.0, 0.5), 
			"data": null, 
			"flow": null, 
			"flow_scale": float(meta.get("flow_scale", 0.03)), 
		}
		var dpath: = DIR + str(meta.get("data_sheet", sheet_name + "_data.png"))
		if ResourceLoader.exists(dpath):
			plate["data"] = load(FxSheets.path(dpath))
		var fpath: = DIR + str(meta.get("flow_sheet", sheet_name + "_flow.png"))
		if ResourceLoader.exists(fpath):
			plate["flow"] = load(FxSheets.path(fpath))
		_sets.append(plate)



func _build_quads() -> void :
	var shader: Shader = load("res://shaders/turret_plume.gdshader")
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	for i in QUADS:
		var mat: = ShaderMaterial.new()
		mat.shader = shader


		mat.set_shader_parameter("billboard", false)
		mat.set_shader_parameter("upright", false)
		mat.set_shader_parameter("roll", 0.0)
		mat.set_shader_parameter("progress", 1.0)
		mat.set_shader_parameter("fade", 0.0)
		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



		mi.custom_aabb = AABB(Vector3.ONE * -1.2, Vector3.ONE * 2.4)
		mi.visible = false
		add_child(mi)
		_quads.append(mi)
		_mats.append(mat)
		_age.append(-1.0)
		_life.append(LIFE_MIN)
		_born.append(SIZE_MIN)





func skip() -> void :
	if not _have or _quads.is_empty():
		return
	randi()
	randi()
	randf()
	randf()
	randf()




func fire(at: Vector3, bore: Vector3, scale: = 1.0) -> void :
	if not _have or _quads.is_empty():
		return
	var axis: = bore
	if axis.length_squared() < 0.001:
		axis = Vector3.FORWARD
	axis = axis.normalized()

	var i: = _i
	_i = (_i + 1) % maxi(mini(plume_cap, _quads.size()), 1)
	var plate: Dictionary = _sets[randi() % _sets.size()]
	var mat: = _mats[i]
	mat.set_shader_parameter("sheet", plate["tex"])
	mat.set_shader_parameter("grid", plate["grid"])
	mat.set_shader_parameter("ease", plate["ease"])
	mat.set_shader_parameter("data_tex", plate["data"])
	mat.set_shader_parameter("has_data", plate["data"] != null)
	mat.set_shader_parameter("flow_tex", plate["flow"])
	mat.set_shader_parameter("has_flow", plate["flow"] != null)
	mat.set_shader_parameter("flow_scale", plate["flow_scale"])
	mat.set_shader_parameter("axis", axis)
	mat.set_shader_parameter("plume_tint", TINTS[randi() % TINTS.size()])
	mat.set_shader_parameter("plume_gain", randf_range(GAIN_MIN, GAIN_MAX))
	mat.set_shader_parameter("progress", PLAY_FROM)
	mat.set_shader_parameter("fade", 0.0)

	var size: = randf_range(SIZE_MIN, SIZE_MAX) * maxf(scale, 0.05)
	var mi: = _quads[i]





	var seat: float = (0.5 - float(plate["deck"])) * size
	mi.global_position = at + axis * (seat + MUZZLE_PUSH * maxf(scale, 0.05))
	mi.scale = Vector3.ONE * size
	mi.visible = true
	_age[i] = 0.0
	_life[i] = randf_range(LIFE_MIN, LIFE_MAX)
	_born[i] = size


	mi.set_meta("plume_at", at)
	mi.set_meta("plume_axis", axis)
	mi.set_meta("plume_deck", float(plate["deck"]))
	mi.set_meta("plume_push", MUZZLE_PUSH * maxf(scale, 0.05))


func _process(delta: float) -> void :
	if not _have:
		return
	for i in _quads.size():
		if _age[i] < 0.0:
			continue
		_age[i] += delta
		var t: float = _age[i] / maxf(_life[i], 0.01)
		if t >= 1.0:
			_age[i] = -1.0
			_quads[i].visible = false
			continue
		_mats[i].set_shader_parameter("progress", lerpf(PLAY_FROM, PLAY_TO, t))
		var k: = 1.0 - smoothstep(WANE, 1.0, t)
		k *= smoothstep(0.0, RISE, t)
		_mats[i].set_shader_parameter("fade", k)
		var mi: = _quads[i]
		var g: float = _born[i] * lerpf(1.0, GROW, t)
		mi.scale = Vector3.ONE * g
		var axis: Vector3 = mi.get_meta("plume_axis", Vector3.UP)
		var at: Vector3 = mi.get_meta("plume_at", mi.global_position)
		var deck: float = mi.get_meta("plume_deck", 0.08)
		var push: float = mi.get_meta("plume_push", MUZZLE_PUSH)
		mi.global_position = at + axis * ((0.5 - deck) * g + push)


func clear() -> void :
	for i in _quads.size():
		_age[i] = -1.0
		_quads[i].visible = false
