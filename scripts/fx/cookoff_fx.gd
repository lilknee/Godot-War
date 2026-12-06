class_name CookoffFX
extends Node3D














































const ENABLED: = true

const DIR: = "res://Assets/Explosions/baked/"











const SHEETS: Array[String] = [
	"exp_ue_cookoff_1", 
	"exp_ue_cookoff_2", 
	"exp_ue_cookoff_3", 
]











const XG_SHEETS: Array[String] = [
	"exp_xg_cookoff_blowtorch_1", 
	"exp_xg_cookoff_roaring_1", 
	"exp_xg_cookoff_geyser_1", 
	"exp_xg_cookoff_fountain_1", 
	"exp_xg_cookoff_twin_1", 
]

















const XG_SCALE: = 0.7






const XG_FIRE_ENERGY: = 1.4







static func sheet_names(style: String) -> Array[String]:
	var out: Array[String] = []
	for n in XG_SHEETS:
		var p: = ExplosionFX.style_path(DIR + n + ".png", style, true)
		if ResourceLoader.exists(p):
			out.append(p.get_file().get_basename())
	return out if not out.is_empty() else SHEETS




const QUADS: = 8
















const SIZE_MIN: = 30.0
const SIZE_MAX: = 36.0


















const LIFE_MIN: = 3.0
const LIFE_MAX: = 12.0










const PLAY_FROM: = 0.0
const PLAY_TO: = 1.0


















const PLAY_EASE: = 1.0





const GROW: = 1.16








const RISE: = 0.03
const WANE: = 0.7










const FIRE_ENERGY: = 1.9











const SEAT_PUSH: = -0.9

var jet_cap: = QUADS

var _quads: Array[MeshInstance3D] = []
var _mats: Array[ShaderMaterial] = []
var _age: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _born: PackedFloat32Array = PackedFloat32Array()
var _i: = 0




var _deal: = 0
var _have: = false






var _sets: Array[Dictionary] = []

var _style: = ""

var _half: = false


func setup() -> void :

	FxPin.pin(self)
	if not ENABLED:
		return
	_style = ExplosionFX.plate_style
	_load_sets(_style)
	if _sets.is_empty():
		push_warning("CookoffFX: no baked cook-off sheets found in %s. " % DIR
			+ "Tanks brew up with the sprite jet alone.")
	_build_quads()









func set_style(style: String) -> void :

	if not ENABLED or (style == _style and _half == FxSheets.half):
		return
	_style = style

	for i in _quads.size():
		if _age[i] < 0.0:
			for p: String in ["sheet", "data_tex", "flow_tex"]:
				_mats[i].set_shader_parameter(p, null)
	_load_sets(style)
	_have = not _sets.is_empty() and not _quads.is_empty()
	_deal = 0




func release() -> void :
	for i in _quads.size():
		if _age[i] < 0.0:
			for p: String in ["sheet", "data_tex", "flow_tex"]:
				_mats[i].set_shader_parameter(p, null)
	_sets.clear()
	_have = false
	_style = ""



func _load_sets(style: String) -> void :
	_sets.clear()
	_half = FxSheets.half
	for sheet_name in sheet_names(style):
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
			"grid": Vector2(float(meta.get("cols", 12)), float(meta.get("rows", 8))), 
			"ease": float(meta.get("ease", 1.0)), 


			"deck": clampf(float(meta.get("deck", 0.08)), 0.0, 0.5), 




			"aspect": maxf(float(meta.get("cell_aspect", 1.0)), 0.05), 


			"life": maxf(float(meta.get("duration", 6.0)), 0.5), 
			"data": null, 
			"flow": null, 
			"flow_scale": float(meta.get("flow_scale", 0.02)), 



			"metres": float(meta.get("ortho_w", 0.0)) if sheet_name.begins_with("exp_xg_") else 0.0, 

			"regrade": ExplosionFX.regrade_for(sheet_name, style), 
		}
		var dpath: = DIR + str(meta.get("data_sheet", sheet_name + "_data.png"))
		if ResourceLoader.exists(dpath):
			plate["data"] = load(FxSheets.path(dpath))










		var fpath: = DIR + str(meta.get("flow_sheet", sheet_name + "_flow.png"))
		if ResourceLoader.exists(fpath) and ExplosionFX._frame_starved(meta):
			plate["flow"] = load(FxSheets.path(fpath))
		_sets.append(plate)



func _build_quads() -> void :
	_have = not _sets.is_empty()





	var shader: Shader = load("res://shaders/turret_plume.gdshader")
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	for i in QUADS:
		var mat: = ShaderMaterial.new()
		mat.shader = shader


		mat.set_shader_parameter("billboard", false)
		mat.set_shader_parameter("upright", false)
		mat.set_shader_parameter("roll", 0.0)
		mat.set_shader_parameter("progress", 0.0)
		mat.set_shader_parameter("fade", 0.0)

		mat.set_shader_parameter("plume_tint", Color(1.0, 1.0, 1.0))
		mat.set_shader_parameter("plume_gain", 1.0)
		mat.set_shader_parameter("whiten", 0.0)
		mat.set_shader_parameter("density", 1.0)
		mat.set_shader_parameter("fire_energy", FIRE_ENERGY)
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




















func fire(at: Vector3, axis: Vector3, scale: = 1.0, life_scale: = 1.0, 
		sheet: = -1) -> void :
	if not _have or _quads.is_empty():
		return
	var up: = axis
	if up.length_squared() < 0.001:
		up = Vector3.UP
	up = up.normalized()

	var i: = _i
	_i = (_i + 1) % maxi(mini(jet_cap, _quads.size()), 1)


	var pick: = sheet
	if pick < 0:
		pick = _deal
		_deal = (_deal + 1) % _sets.size()
	var plate: Dictionary = _sets[pick % _sets.size()]

	var mat: = _mats[i]
	mat.set_shader_parameter("sheet", plate["tex"])
	mat.set_shader_parameter("grid", plate["grid"])
	mat.set_shader_parameter("ease", plate["ease"])
	mat.set_shader_parameter("data_tex", plate["data"])
	mat.set_shader_parameter("has_data", plate["data"] != null)
	mat.set_shader_parameter("flow_tex", plate["flow"])
	mat.set_shader_parameter("has_flow", plate["flow"] != null)
	mat.set_shader_parameter("flow_scale", plate["flow_scale"])
	mat.set_shader_parameter("axis", up)
	mat.set_shader_parameter("progress", PLAY_FROM)
	mat.set_shader_parameter("fade", 0.0)
	var metres: float = plate["metres"]
	mat.set_shader_parameter("pm_srgb", 1.0 if metres > 0.0 else 0.0)
	ExplosionFX.set_regrade(mat, &"blast", plate["regrade"])
	mat.set_shader_parameter("fire_energy", XG_FIRE_ENERGY if metres > 0.0 else FIRE_ENERGY)

	var size: = randf_range(SIZE_MIN, SIZE_MAX) * maxf(scale, 0.05)
	var aspect: float = plate["aspect"]
	var grow: = GROW
	if metres > 0.0:


		size = metres * XG_SCALE * randf_range(0.96, 1.04) * maxf(scale, 0.05) / Game.PITCH_COS
		aspect *= Game.PITCH_COS

		grow = 1.0
	var mi: = _quads[i]




	var deck: float = float(plate["deck"])
	mi.global_position = at + up * ((0.5 - deck) * size + SEAT_PUSH)










	mi.scale = Vector3(size * aspect, size, size * aspect)
	mi.visible = true
	_age[i] = 0.0




	_life[i] = clampf(float(plate["life"]), LIFE_MIN, LIFE_MAX)\
	* maxf(life_scale, 0.05)
	_born[i] = size


	mi.set_meta("jet_at", at)
	mi.set_meta("jet_axis", up)
	mi.set_meta("jet_deck", deck)
	mi.set_meta("jet_aspect", aspect)
	mi.set_meta("jet_grow", grow)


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
		_mats[i].set_shader_parameter("progress", 
			lerpf(PLAY_FROM, PLAY_TO, pow(t, PLAY_EASE)))
		var k: = 1.0 - smoothstep(WANE, 1.0, t)
		k *= smoothstep(0.0, RISE, t)
		_mats[i].set_shader_parameter("fade", k)
		var mi: = _quads[i]
		var g: float = _born[i] * lerpf(1.0, float(mi.get_meta("jet_grow", GROW)), t)
		var aspect: float = mi.get_meta("jet_aspect", 1.0)
		mi.scale = Vector3(g * aspect, g, g * aspect)
		var axis: Vector3 = mi.get_meta("jet_axis", Vector3.UP)
		var at: Vector3 = mi.get_meta("jet_at", mi.global_position)
		var deck: float = mi.get_meta("jet_deck", 0.08)
		mi.global_position = at + axis * ((0.5 - deck) * g + SEAT_PUSH)


func clear() -> void :
	for i in _quads.size():
		_age[i] = -1.0
		_quads[i].visible = false
	_deal = 0





func plates() -> Array[Dictionary]:
	return _sets
