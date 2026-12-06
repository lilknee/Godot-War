class_name RealAutumn
extends RefCounted

























static var on: = false

const WORD: = "REALISTIC AUTUMN"





static var offered: bool = not (OS.has_feature("demo") or OS.has_feature("earlyaccess"))\
or UserArgs.args.has("--realautumn")

static var ground_off: bool = UserArgs.args.has("--norealautumnground")

static var no_aerial: bool = UserArgs.args.has("--noautumnaerial")

static var road_off: bool = UserArgs.args.has("--norealautumnroad")






static var village_off: bool = UserArgs.args.has("--norealautumnvillage")


const DIR: = "res://Assets/Terrain/AutumnReal/"
const PLATES: = ["canopy_albedo", "canopy_normal", "canopy_far_albedo", "canopy_far_normal"]



static func sync(cfg) -> void :
	on = cfg != null and bool(cfg.get("real_autumn"))

	if not on:
		RenderingServer.global_shader_parameter_set(&"tree_breeze", Vector4.ZERO)



static func village_on() -> bool:
	return on and not village_off



static func asked() -> bool:
	return UserArgs.args.has("--realautumn")




static func ground_on(style: int) -> bool:
	return on and Autumn.on and style == MatchConfig.Style.GRASS and not ground_off\
	and ResourceLoader.exists(DIR + "canopy_albedo.png")





static func apply_ground(mat: ShaderMaterial) -> void :
	for k: String in PLATES:
		var p: String = DIR + k + ".png"
		if not ResourceLoader.exists(p):
			continue
		var slot: String = k.replace("canopy_far_", "canopy_macro_")
		mat.set_shader_parameter(slot, load(p))
	mat.set_shader_parameter("canopy_on", 1.0)
	mat.set_shader_parameter("canopy_macro_on", 1.0 if ResourceLoader.exists(DIR + "canopy_far_albedo.png") else 0.0)
	for k: String in ["canopy_lean_x", "canopy_lean_y", "canopy_far_lean_x", "canopy_far_lean_y"]:
		mat.set_shader_parameter(k, Vector3.ZERO)
	var man: = manifest()
	if man.has("canopy"):
		mat.set_shader_parameter("canopy_metres", float((man["canopy"] as Dictionary).get("metres", 16.0)))
	if man.has("canopy_far"):
		mat.set_shader_parameter("canopy_macro_metres", float((man["canopy_far"] as Dictionary).get("metres", 96.0)))
	var u: Dictionary = man.get("canopy_uniforms", {})
	for k: String in u:
		mat.set_shader_parameter(k, _value(u[k]))
	for k: String in LOOK:
		mat.set_shader_parameter(k, LOOK[k])




	if not no_aerial and ResourceLoader.exists(DIR + "aerial.png"):
		mat.set_shader_parameter("canopy_aerial", load(DIR + "aerial.png"))
		var am: = _json(DIR + "aerial.json")
		var au: Dictionary = am.get("aerial_uniforms", {"canopy_aerial_on": 1.0})
		for k: String in au:
			mat.set_shader_parameter(k, _value(au[k]))

	if not road_off and ResourceLoader.exists(DIR + "road_albedo.png"):
		_apply_road(mat)



	var wd: Vector2 = Weather.dir()
	RenderingServer.global_shader_parameter_set(&"tree_breeze", 
		Vector4(0.0 if UserArgs.args.has("--notreebreeze") else 1.0, wd.x, wd.y, 0.0))

	print("[realautumn] the ground in photographs: near %.0f m, far %.0f m, %d dials" % [
		float(mat.get_shader_parameter("canopy_metres")), float(mat.get_shader_parameter("canopy_macro_metres")), 
		u.size() + LOOK.size()])



const LOOK: = {}






static func road_on(style: int) -> bool:
	return ground_on(style) and not road_off and ResourceLoader.exists(DIR + "road_albedo.png")


static var _road_decks: = {}




static func road_shader(extra: String = "") -> Shader:
	if not _road_decks.has(extra):
		var code: = (load("res://shaders/desert_ground.gdshader") as Shader).code
		var nl: = code.find("\n", code.find(";", code.find("render_mode")))
		var sh: = Shader.new()
		sh.code = code.substr(0, nl + 1) + "#define REAL_ROAD\n" + ("" if extra == "" else "#define %s\n" % extra)\
		+ code.substr(nl + 1)
		_road_decks[extra] = sh
	return _road_decks[extra]



static func _apply_road(mat: ShaderMaterial) -> void :
	mat.shader = road_shader()
	for k: String in ["road_albedo", "road_normal"]:
		var p: String = DIR + k + ".png"
		if ResourceLoader.exists(p):
			mat.set_shader_parameter("real_" + k, load(p))
	var rm: = _json(DIR + "road.json")
	var ru: Dictionary = rm.get("road_uniforms", {})
	for k: String in ru:
		mat.set_shader_parameter(k, _value(ru[k]))
	print("[realautumn] the roads in photographs: %d dials" % ru.size())


static var _man: = {}



static func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}



static func manifest() -> Dictionary:
	if _man.is_empty() and FileAccess.file_exists(DIR + "meadow.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "meadow.json"))
		if parsed is Dictionary:
			_man = parsed
	return _man



static func _value(v: Variant) -> Variant:
	if v is Array:
		var a: Array = v
		if a.size() == 2:
			return Vector2(float(a[0]), float(a[1]))
		if a.size() == 3:
			return Color(float(a[0]), float(a[1]), float(a[2]))
		if a.size() == 4:
			return Vector4(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
	return v
