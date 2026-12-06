class_name BlockTops
extends RefCounted




























const DIR: = "res://Assets/Buildings/Tops/"

static var old: bool = UserArgs.args.has("--oldblocktops")


const PARAMS: = ["tops_on", "tops_albedo", "tops_normal", "tops_m", "tops_felt_mean", "tops_concrete_mean", 
	"tops_snow_mean", "tops_felt_col", "tops_felt_hue", "tops_felt_bump", "tops_felt_damp", "tops_felt_moss", 
	"tops_concrete_col", "tops_concrete_hue", "tops_concrete_bump", "tops_runs", "tops_snow_bump", "tops_drift", 
	"tops_drift_m", "tops_thin_soft", "tops_swell", "tops_ridge", "tops_whole", "tops_speckle", "tops_wind"]


const LOOK: = {
	MatchConfig.Style.GRASS: {"tops_felt_col": Color(0.25, 0.245, 0.235), "tops_felt_moss": 0.5, 
		"tops_concrete_col": Color(0.58, 0.575, 0.55)}, 
	MatchConfig.Style.SNOW: {"tops_felt_col": Color(0.25, 0.245, 0.24), "tops_felt_moss": 0.0, 
		"tops_concrete_col": Color(0.62, 0.615, 0.6)}, 
	MatchConfig.Style.DESERT: {"tops_felt_col": Color(0.3, 0.28, 0.25), "tops_felt_moss": 0.0, 
		"tops_concrete_col": Color(0.7, 0.64, 0.55), "tops_concrete_hue": 0.5}, 
}

static var _man: = {}



static func on() -> bool:
	return not old and ResourceLoader.exists(DIR + "tops_albedo.png") and ResourceLoader.exists(DIR + "tops_normal.png")



static func manifest() -> Dictionary:
	if _man.is_empty() and FileAccess.file_exists(DIR + "tops.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "tops.json"))
		if parsed is Dictionary:
			_man = parsed
	return _man



static func dress(m: ShaderMaterial, style_v: int) -> void :
	if not on():
		return

	var alb: = load(DIR + "tops_albedo.png") as TextureLayered
	var nrm: = load(DIR + "tops_normal.png") as TextureLayered
	if alb == null or nrm == null:
		return
	m.set_shader_parameter("tops_albedo", alb)
	m.set_shader_parameter("tops_normal", nrm)
	var man: = manifest()
	var mt: Dictionary = man.get("metres", {})
	m.set_shader_parameter("tops_m", Vector3(float(mt.get("bitumen", 20.0)), float(mt.get("concrete", 1.8)), 
		float(mt.get("snow", 2.0))))
	var means: Dictionary = man.get("means", {})
	for k: String in ["bitumen", "concrete", "snow"]:
		var a: Array = means.get(k, [])
		if a.size() == 3:
			m.set_shader_parameter("tops_%s_mean" % ("felt" if k == "bitumen" else k), 
				Vector3(float(a[0]), float(a[1]), float(a[2])))
	var look: Dictionary = LOOK.get(style_v, {})
	for k: String in look:
		m.set_shader_parameter(k, look[k])

	var deg: float = float(Weather.STYLE_BEARING.get(style_v, -35.0))
	m.set_shader_parameter("tops_wind", Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg))))
	m.set_shader_parameter("tops_on", 1.0)
