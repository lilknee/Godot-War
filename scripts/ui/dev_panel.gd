class_name DevPanel
extends CanvasLayer












































































const TOGGLE_KEY: = KEY_H
const TOGGLE_ALT: = KEY_F1




const LAYER: = 39

const WIDTH: = 560
const LABEL_W: = 204
const NUM_W: = 86






const PRESET_DIR: = "user://dev_presets/"


const PRESET_PATH: = "user://dev_visuals.json"
const EXPORT_PATH: = "user://dev_visuals.txt"






const DEFAULT_NAME: = "— DEFAULT (code) —"





const AB_KEY: = KEY_QUOTELEFT





















const FPS_RING: = 64


const PROBE_SETTLE: = 1.2


const PROBE_MIN: = 1.0
















const MEASURE_IDLE: = 45.0





static var typing: = false










var _title: = "DEV · VISUALS"
var _width: = WIDTH
var _preset_dir: = PRESET_DIR
var _export_path: = EXPORT_PATH
var _toggle_keys: = [TOGGLE_KEY, TOGGLE_ALT]

var game: Node = null

var _open: = false
var _built: = false



var _token: = 0

var _entries: Array = []
var _rows: = {}
var _defaults: = {}
var _groups: = {}


var _collapsed: = {}


var _sel: = {"structure": "concrete", "canvas": "olive", "flag": 0}

var _panel: PanelContainer
var _list: VBoxContainer
var _scroll: ScrollContainer
var _search: LineEdit
var _status: Label
var _preset_opt: OptionButton
var _name_edit: LineEdit
var _ab_btn: Button
var _measure_btn: Button


var _measure: = false
var _ft: = PackedFloat32Array()
var _ft_n: = 0
var _ft_at: = 0
var _last_us: = 0
var _probe_id: = ""
var _probe_before: = 0.0
var _probe_t: = 0.0

var _measure_idle: = 0.0

var _deltas: = {}
var _saved_vsync: = -1
var _saved_cap: = -1


var _code_style: = -1
var _changed_only: = false
var _sync: = false


func _ready() -> void :
	layer = LAYER


	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_shell()







	if game != null and bool(game.get("locked")):
		set_process_unhandled_key_input(false)


func setup(g: Node) -> void :
	game = g


















static func parse_uniforms(path: String) -> Array:
	var out: Array = []
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_warning("[devpanel] cannot read " + path)
		return out
	var src: = f.get_as_text()
	f.close()
	src = _inline_includes(src, path)

	var re: = RegEx.new()


	re.compile("(?m)^[ \\t]*uniform[ \\t]+(\\w+)[ \\t]+(\\w+)[ \\t]*(?::([^=;]*))?(?:=([^;]*))?;")
	var rng: = RegEx.new()
	rng.compile("hint_range\\(([^)]*)\\)")

	for m in re.search_all(src):
		var kind: = m.get_string(1)
		var name: = m.get_string(2)
		var hint: = m.get_string(3).strip_edges()
		var dtxt: = m.get_string(4).strip_edges()
		if kind not in ["float", "int", "bool", "vec2", "vec3", "vec4"]:
			continue
		var is_col: = hint.contains("source_color")
		var e: = {
			"name": name, "type": kind, "is_color": is_col, 
			"lo": 0.0, "hi": 1.0, "step": 0.0, 
			"default": _parse_literal(dtxt, kind, is_col), 
		}
		var rm: = rng.search(hint)
		if rm != null:
			var parts: = rm.get_string(1).split(",")
			if parts.size() >= 2:
				e["lo"] = float(parts[0])
				e["hi"] = float(parts[1])
			if parts.size() >= 3:
				e["step"] = float(parts[2])
		elif kind in ["float", "int"]:




			var d: float = float(e["default"])
			e["lo"] = minf(0.0, d * 2.0)
			e["hi"] = maxf(1.0, absf(d) * 4.0)
		out.append(e)
	return out


















static func _inline_includes(src: String, from: String) -> String:
	if not src.contains("#include"):
		return src
	var re: = RegEx.new()
	re.compile("(?m)^[ \t]*#include[ \t]+\"([^\"]+)\"")
	var out: = src
	for m in re.search_all(src):
		var path: = m.get_string(1)
		if not path.begins_with("res://"):
			path = from.get_base_dir().path_join(path)
		var f: = FileAccess.open(path, FileAccess.READ)
		if f == null:
			continue
		var inc: = f.get_as_text()
		f.close()
		out = out.replace(m.get_string(0), inc)
	return out


static func _parse_literal(txt: String, kind: String, is_col: bool) -> Variant:
	txt = txt.strip_edges()
	if txt.is_empty():
		match kind:
			"bool": return false
			"int": return 0
			"float": return 0.0
			"vec2": return Vector2.ZERO
			"vec3": return Color.BLACK if is_col else Vector3.ZERO
			"vec4": return Color.BLACK
		return null
	if kind == "bool":
		return txt.begins_with("true")
	if kind == "int":
		return int(txt)
	if kind == "float":
		return float(txt)



	var inner: = txt.substr(txt.find("(") + 1)
	inner = inner.substr(0, inner.rfind(")")) if inner.rfind(")") >= 0 else inner
	var p: = inner.split(",")
	var n: = func(i: int) -> float:
		return float(p[i].strip_edges()) if i < p.size() else 0.0
	if p.size() == 1:

		var v: float = n.call(0)
		if kind == "vec2":
			return Vector2(v, v)
		return Color(v, v, v) if is_col else Vector3(v, v, v)
	match kind:
		"vec2": return Vector2(n.call(0), n.call(1))
		"vec3": return Color(n.call(0), n.call(1), n.call(2)) if is_col\
		else Vector3(n.call(0), n.call(1), n.call(2))
		"vec4": return Color(n.call(0), n.call(1), n.call(2), n.call(3))
	return null




























const NOT_A_LOOK: = [
	"map_half", "road_range", "trench_range", "track_half", "track_active", 
	"way_half", "way_active", "way_cut", "destr_half", "destr_active", 
	"destr_core", "use_normal", "camo_offset", 



	"farm_active", "farm_half", "farm_px", "farm_edge_bias", "farm_row_filter", 

	"farm_war_px", "farm_track_range", "farm_scars", "farm_dug", "farm_dug_range", "farm_dug_on", 









	"crater_half", "crater_q_max", "crater_radius_max", "crater_cell_n", "crater_exact", 
	"crater_px", "crater_active", 








	"settle_half", "settle_in", "settle_out", 
	"settle_px", "settle_active", 




	"blood_on", "blood_half", "blood_tile", "blood_grid", "blood_snow", 













	"wind_dir", "wind_amount", 








	"film_zoom", 






	"wet_amount", 
	"wet_y", 
	"wet_run", 
	"wet_col", 



	"pit_detail", 
]









const WATER_PLUMBING: = [
	"sun_dir", "sun_col", "detail", "iter_fragment", "debug", 
	"water_half", "water_range", "refl_on", "shade_left", 
]











const WATER_STEMS: = {
	"colour": ["shallow_", "mid_", "deep_", "absorb", "clarity", "film", 
		"band_", "body_gain"], 
	"swell": ["sea_", "chop", "wave_", "normal_", "iter_", "flow_"], 
	"light": ["sheen", "glint", "sky_", "rough_", "mottle", "spark_"], 
	"foam": ["foam_", "voronoi_", "shore_"], 
	"caustics": ["caustics"], 



	"river": ["refl_", "white_", "contact_", "sun_share"], 
}





var _code: = {}









var _base: = {}


var _changes: = {}



var _ab_stash: = {}
var _showing_base: = false


func _rebuild_registry() -> void :
	_entries.clear()
	_add_environment()
	_add_lights()
	_add_ground()
	_add_stone()
	_add_water()
	_add_structures()
	_add_camo()
	_add_planting()
	_add_snow()
	_add_film()
	_add_unit_ui()
	_add_bokeh()
	_add_buildings()
	_add_performance()











	var style_now: int = game.cfg.style if game != null and game.cfg != null else -1
	if style_now != _code_style:
		_code.clear()
		_base.clear()
		_changes.clear()
		_dirty_set.clear()
		_base_albedo.clear()
		_deltas.clear()
		_code_style = style_now
	for e in _entries:
		var id: String = e["id"]
		if not _code.has(id):
			_code[id] = e["get"].call()
		if not _base.has(id):
			_base[id] = _code[id]
		if _changes.has(id):
			e["set"].call(_changes[id])
	_token = _skin_token()


func _skin_token() -> int:
	var gs: = _skin()
	return 0 if gs == null else gs.get_instance_id()

















func _is_collapsed(g: String) -> bool:
	return bool(_collapsed.get(g, true))






func _head_text(g: String, open_now: bool) -> String:
	return ("▾  " if open_now else "▸  ") + g.to_upper()


func _skin() -> GroundStyle:
	if game == null or game.arena == null:
		return null
	return game.arena.skin


func _add(id: String, group: String, label: String, where: String, type: String, 
		getter: Callable, setter: Callable, extra: = {}) -> void :
	var e: = {
		"id": id, "group": group, "label": label, "where": where, 
		"type": type, "get": getter, "set": setter, 
		"lo": 0.0, "hi": 1.0, "step": 0.0, "opts": [], 
	}
	e.merge(extra, true)
	_entries.append(e)


















func _matches(name: String, stems: Array) -> bool:
	for st in stems:
		if name.begins_with(st):
			return true
	return false












func _add_shader_group(group: String, mats: Array, where: String, 
		prefix: String, solo: = [], only: = [], taken: = [], 
		skip: = []) -> void :
	var live: Array = []
	for m in mats:
		if m is ShaderMaterial and m.shader != null:
			live.append(m)
	if live.is_empty():
		return
	var path: String = live[0].shader.resource_path
	if path.is_empty():
		return
	for u in parse_uniforms(path):
		var name: String = u["name"]
		if name in NOT_A_LOOK or name in skip:
			continue
		if not only.is_empty():
			if not _matches(name, only):
				continue
		elif not taken.is_empty() and _matches(name, taken):
			continue
		var targets: Array = [live[0]] if name in solo else live
		var dflt: Variant = u["default"]




		var getter: = func() -> Variant:
			var v: Variant = targets[0].get_shader_parameter(name)
			return dflt if v == null else v
		var setter: = func(v: Variant) -> void :
			for m in targets:
				m.set_shader_parameter(name, v)
		var type: = "float"
		match u["type"]:
			"bool": type = "bool"
			"int": type = "int"
			"vec2": type = "vec2"
			"vec3": type = "color" if u["is_color"] else "vec3"
			"vec4": type = "color"
		_add(prefix + "." + name, group, name, where, type, getter, setter, 
			{"lo": u["lo"], "hi": u["hi"], "step": u["step"]})




func _add_environment() -> void :
	var env: Environment = game.get("_env") if game != null else null
	if env == null:
		return
	var g: = "environment"
	var w: = "game.gd  _setup_environment() / _apply_style_light()"
	var prop: = func(p: String, type: String, lo: = 0.0, hi: = 1.0, 
			step: = 0.0) -> void :
		_add("env." + p, g, p, w, type, 
			func() -> Variant: return env.get(p), 
			func(v: Variant) -> void : env.set(p, v), 
			{"lo": lo, "hi": hi, "step": step})

	prop.call("background_color", "color")
	prop.call("background_energy_multiplier", "float", 0.0, 4.0)
	prop.call("ambient_light_color", "color")
	prop.call("ambient_light_energy", "float", 0.0, 4.0)
	prop.call("ambient_light_sky_contribution", "float", 0.0, 1.0)

	_add("env.tonemap_mode", g, "tonemap_mode", w, "enum", 
		func() -> Variant: return env.tonemap_mode, 
		func(v: Variant) -> void : env.tonemap_mode = int(v), 
		{"opts": [["LINEAR", 0], ["REINHARD", 1], ["FILMIC", 2], ["ACES", 3], 
			["AGX", 4]]})
	prop.call("tonemap_exposure", "float", 0.0, 4.0)
	prop.call("tonemap_white", "float", 0.1, 8.0)

	prop.call("adjustment_enabled", "bool")
	prop.call("adjustment_brightness", "float", 0.1, 3.0)
	prop.call("adjustment_contrast", "float", 0.1, 3.0)
	prop.call("adjustment_saturation", "float", 0.0, 3.0)






	prop.call("fog_enabled", "bool")
	_add("env.fog_mode", g, "fog_mode", w, "enum", 
		func() -> Variant: return env.fog_mode, 
		func(v: Variant) -> void : env.fog_mode = int(v), 
		{"opts": [["EXPONENTIAL", 0], ["DEPTH", 1]]})
	prop.call("fog_light_color", "color")
	prop.call("fog_light_energy", "float", 0.0, 4.0)
	prop.call("fog_sun_scatter", "float", 0.0, 1.0)
	prop.call("fog_density", "float", 0.0, 0.05, 0.0001)
	prop.call("fog_aerial_perspective", "float", 0.0, 1.0)
	prop.call("fog_sky_affect", "float", 0.0, 1.0)
	prop.call("fog_height", "float", -20.0, 60.0)
	prop.call("fog_height_density", "float", -8.0, 8.0)
	prop.call("fog_depth_curve", "float", 0.05, 8.0)
	prop.call("fog_depth_begin", "float", 0.0, 400.0)
	prop.call("fog_depth_end", "float", 0.0, 900.0)

	prop.call("glow_enabled", "bool")
	prop.call("glow_intensity", "float", 0.0, 4.0)
	prop.call("glow_strength", "float", 0.0, 2.0)
	prop.call("glow_bloom", "float", 0.0, 1.0)
	prop.call("glow_hdr_threshold", "float", 0.0, 4.0)
	prop.call("glow_hdr_scale", "float", 0.0, 4.0)
	prop.call("glow_mix", "float", 0.0, 1.0)
	_add("env.glow_blend_mode", g, "glow_blend_mode", w, "enum", 
		func() -> Variant: return env.glow_blend_mode, 
		func(v: Variant) -> void : env.glow_blend_mode = int(v), 
		{"opts": [["ADDITIVE", 0], ["SCREEN", 1], ["SOFTLIGHT", 2], 
			["REPLACE", 3], ["MIX", 4]]})

	prop.call("ssao_enabled", "bool")
	prop.call("ssao_radius", "float", 0.05, 6.0)
	prop.call("ssao_intensity", "float", 0.0, 8.0)
	prop.call("ssao_power", "float", 0.1, 6.0)
	prop.call("ssao_detail", "float", 0.0, 5.0)
	prop.call("ssao_horizon", "float", 0.0, 1.0)
	prop.call("ssao_sharpness", "float", 0.0, 1.0)
	prop.call("ssao_light_affect", "float", 0.0, 1.0)
	prop.call("ssao_ao_channel_affect", "float", 0.0, 1.0)

	prop.call("ssil_enabled", "bool")
	prop.call("ssil_radius", "float", 0.1, 12.0)
	prop.call("ssil_intensity", "float", 0.0, 4.0)
	prop.call("ssil_sharpness", "float", 0.0, 1.0)
	prop.call("ssil_normal_rejection", "float", 0.0, 1.0)




func _add_lights() -> void :
	var sun: DirectionalLight3D = game.get("_sun") if game != null else null
	var fill: DirectionalLight3D = game.get("_fill") if game != null else null
	var g: = "sun & fill"
	var w: = "game.gd  _setup_environment() / _apply_style_light()"

	if sun != null:





















		var push_sun: = func() -> void :
			if game != null and game.has_method("_push_water_sun"):
				game.call("_push_water_sun")
		_add("sun.elevation", g, "elevation °", w + "  _sun_elev", "float", 
			func() -> Variant: return game.get("_sun_elev"), 
			func(v: Variant) -> void :
				sun.rotation_degrees.x = v
				game.set("_sun_elev", v)
				push_sun.call(), 
			{"lo": -89.0, "hi": -5.0})
		_add("sun.azimuth", g, "azimuth °", w + "  _sun_azim", "float", 
			func() -> Variant: return game.get("_sun_azim"), 
			func(v: Variant) -> void :
				sun.rotation_degrees.y = v
				game.set("_sun_azim", v)
				push_sun.call(), 
			{"lo": -180.0, "hi": 180.0})
		_add("sun.color", g, "colour", w, "color", 
			func() -> Variant: return sun.light_color, 
			func(v: Variant) -> void :
				sun.light_color = v
				push_sun.call())
		_add("sun.energy", g, "energy", w, "float", 
			func() -> Variant: return sun.light_energy, 
			func(v: Variant) -> void : sun.light_energy = v, {"lo": 0.0, "hi": 6.0})
		_add("sun.specular", g, "specular", w, "float", 
			func() -> Variant: return sun.light_specular, 
			func(v: Variant) -> void : sun.light_specular = v, {"lo": 0.0, "hi": 2.0})
		_add("sun.indirect", g, "indirect energy", w, "float", 
			func() -> Variant: return sun.light_indirect_energy, 
			func(v: Variant) -> void : sun.light_indirect_energy = v, 
			{"lo": 0.0, "hi": 4.0})
		_add("sun.shadow_enabled", g, "shadow", w, "bool", 
			func() -> Variant: return sun.shadow_enabled, 
			func(v: Variant) -> void : sun.shadow_enabled = v)
		_add("sun.shadow_blur", g, "shadow blur", w, "float", 
			func() -> Variant: return sun.shadow_blur, 
			func(v: Variant) -> void : sun.shadow_blur = v, {"lo": 0.0, "hi": 4.0})
		_add("sun.shadow_opacity", g, "shadow opacity", w, "float", 
			func() -> Variant: return sun.shadow_opacity, 
			func(v: Variant) -> void : sun.shadow_opacity = v, {"lo": 0.0, "hi": 1.0})



		_add("sun.shadow_bias", g, "shadow bias", w + "  _sun_bias (scaled)", 
			"float", 
			func() -> Variant: return sun.shadow_bias, 
			func(v: Variant) -> void : sun.shadow_bias = v, {"lo": 0.0, "hi": 0.4, 
				"step": 0.001})
		_add("sun.shadow_normal_bias", g, "shadow n-bias", 
			w + "  _sun_nbias (scaled)", "float", 
			func() -> Variant: return sun.shadow_normal_bias, 
			func(v: Variant) -> void : sun.shadow_normal_bias = v, 
			{"lo": 0.0, "hi": 4.0, "step": 0.001})
		_add("sun.shadow_max_distance", g, "shadow reach m", 
			w + "  _shadow_distance()", "float", 
			func() -> Variant: return sun.directional_shadow_max_distance, 
			func(v: Variant) -> void : sun.directional_shadow_max_distance = v, 
			{"lo": 20.0, "hi": 900.0})

	if fill != null:
		_add("fill.elevation", g, "fill elevation °", w, "float", 
			func() -> Variant: return fill.rotation_degrees.x, 
			func(v: Variant) -> void : fill.rotation_degrees.x = v, 
			{"lo": -89.0, "hi": 89.0})
		_add("fill.azimuth", g, "fill azimuth °", w, "float", 
			func() -> Variant: return fill.rotation_degrees.y, 
			func(v: Variant) -> void : fill.rotation_degrees.y = v, 
			{"lo": -180.0, "hi": 180.0})
		_add("fill.color", g, "fill colour", w, "color", 
			func() -> Variant: return fill.light_color, 
			func(v: Variant) -> void : fill.light_color = v)
		_add("fill.energy", g, "fill energy", w, "float", 
			func() -> Variant: return fill.light_energy, 
			func(v: Variant) -> void : fill.light_energy = v, {"lo": 0.0, "hi": 3.0})








func _style_word() -> String:
	if game == null or game.cfg == null:
		return "?"
	match game.cfg.style:
		MatchConfig.Style.GRASS: return "grassland sward"
		MatchConfig.Style.SNOW: return "lying snow"
		MatchConfig.Style.DESERT: return "desert sand"
	return "prototype"


func _add_ground() -> void :
	var gs: = _skin()
	if gs == null:
		return














	var mats: = [gs.mat_ground, gs.mat_sand]


	if gs.mat_skirt != null:
		mats.append(gs.mat_skirt)
	var where: = "shaders/desert_ground.gdshader defaults · GroundStyle.PALETTE[style].ground_uniforms"

	var solo: = ["sand_cover", "sand_softness", "macro_strength"]


	_add_shader_group("terrain colour · %s" % _style_word(), mats, 
		"shaders/desert_ground.gdshader  the terrain grade", "ground", solo, 
		["deck_"])
	var sub: = ["road_", "rut_", "pave_", "mark_", "trench_", "track_", "snow_", 
		"wind_", "crater_", "dune_", "ripple_", "grit_", "settle_", "blood_"]
	_add_shader_group("terrain roads · %s" % _style_word(), mats, where, 
		"ground", solo, ["road_", "rut_"])





	_add_shader_group("terrain pavement · %s" % _style_word(), mats, 
		"shaders/desert_ground.gdshader · GroundStyle.URBAN", "ground", solo, 
		["pave_"])







	_add_shader_group("terrain markings · %s" % _style_word(), mats, 
		"shaders/desert_ground.gdshader · GroundStyle.URBAN", "ground", solo, 
		["mark_"])
	_add_shader_group("terrain trenches · %s" % _style_word(), mats, where, 
		"ground", solo, ["trench_"])
	_add_shader_group("terrain tracks & boot prints · %s" % _style_word(), mats, 
		where, "ground", solo, ["track_"])






	_add_shader_group("terrain snow · %s" % _style_word(), mats, 
		"shaders/snow.gdshaderinc · GroundStyle.PALETTE[SNOW].ground_uniforms", 
		"ground", solo, ["snow_"])










	_add_shader_group("terrain wind · %s" % _style_word(), mats, 
		"shaders/wind.gdshaderinc · GroundStyle.PALETTE[style].ground_uniforms", 
		"ground", solo, ["wind_"])
	_add_wind_runtime("terrain wind · %s" % _style_word())










	_add_shader_group("terrain craters · %s" % _style_word(), mats, 
		"shaders/crater.gdshaderinc · GroundStyle.PALETTE[style].ground_uniforms", 
		"ground", solo, ["crater_"])





	_add_shader_group("terrain bullet pits · %s" % _style_word(), mats, 
		"shaders/bullet_pits.gdshaderinc · GroundStyle.PALETTE[style].ground_uniforms", 
		"ground", solo, ["pit_"])











	_add_shader_group("terrain built-on · %s" % _style_word(), mats, 
		"shaders/settle.gdshaderinc · GroundStyle.PALETTE[style].ground_uniforms", 
		"ground", solo, ["settle_"])



	_add_shader_group("terrain blood · %s" % _style_word(), mats, 
		"shaders/blood_ground.gdshaderinc", "ground", solo, ["blood_"])







	_add_shader_group("terrain dunes · %s" % _style_word(), mats, 
		"shaders/desert_ground.gdshader · GroundStyle.PALETTE[style].ground_uniforms", 
		"ground", solo, ["dune_", "ripple_", "grit_"])


	_add_shader_group("terrain deck & drift · %s" % _style_word(), mats, where, 
		"ground", solo, [], ["deck_"] + sub)

















func _add_wind_runtime(g: String) -> void :
	_add("wind.bearing", g, "wind bearing (deg)", 
		"weather.gd  Weather.STYLE_BEARING[style]", "float", 
		func() -> Variant: return Weather.bearing(), 
		func(v: Variant) -> void : Weather.set_wind(float(v), Weather.strength), 
		{"lo": -180.0, "hi": 180.0})
	_add("wind.strength", g, "wind strength", 
		"weather.gd  Weather.STYLE_STRENGTH[style]", "float", 
		func() -> Variant: return Weather.strength, 
		func(v: Variant) -> void : Weather.set_wind(Weather.bearing(), float(v)), 
		{"lo": 0.0, "hi": 1.0})


func _add_stone() -> void :
	var gs: = _skin()
	if gs == null:
		return
	var stone: = [gs.mat_stone, gs.mat_core]
	_add_shader_group("stone · cover & ruins · %s" % _style_word(), stone, 
		"shaders/desert_stone.gdshader defaults · GroundStyle.PALETTE[style].stone_uniforms + stone_tint", 
		"stone", [], [], ["snow_"])





	_add_shader_group("stone snow · %s" % _style_word(), stone, 
		"shaders/snow.gdshaderinc · GroundStyle.PALETTE[SNOW].stone_uniforms", 
		"stone", [], ["snow_"])




	var plinth: ShaderMaterial = gs.get("_mat_plinth")
	if plinth != null:
		_add_shader_group("plinth (map edge)", [plinth], 
			"GroundStyle.plinth_material() · PALETTE[style].plinth_tint", 
			"plinth")


	var far: FarGround = game.arena.far
	if far != null and far.material != null:
		_add_shader_group("far ground (past the map edge)", [far.material], 
			"shaders/far_ground.gdshader defaults · FarGround._make_material", 
			"far")
































func _add_water() -> void :
	if game == null or game.arena == null:
		return
	var w: WaterNet = game.arena.water
	if w == null:
		return

	var surf: = w.surface_material()
	if surf != null:
		var where: = "shaders/water.gdshader defaults · WaterNet.PALETTE[style]"














		var plumbing: = WATER_PLUMBING
		var colour: Array = WATER_STEMS["colour"]
		var swell: Array = WATER_STEMS["swell"]
		var light: Array = WATER_STEMS["light"]
		var foam: Array = WATER_STEMS["foam"]
		var caust: Array = WATER_STEMS["caustics"]
		var river: Array = WATER_STEMS["river"]


		_add_shader_group("water · river colour & depth", [surf], 
			where, "water", [], colour, [], plumbing)
		_add_shader_group("water · waves & swell", [surf], 
			"shaders/water.gdshader  the sea_octave field", "water", [], 
			swell, [], plumbing)
		_add_shader_group("water · sun, sheen & sparkle", [surf], 
			"shaders/water.gdshader  the glitter path", "water", [], 
			light, [], plumbing)
		_add_shader_group("water · foam & shoreline", [surf], 
			"shaders/water.gdshader  the foam band", "water", [], 
			foam, [], plumbing)
		_add_shader_group("water · caustics", [surf], 
			"shaders/water.gdshader  the caustics block", "water", [], 
			caust, [], plumbing)
		_add_shader_group("water · reflections & white water", [surf], 
			"shaders/water.gdshader  the march, the whitecaps, the contact foam", 
			"water", [], river, [], plumbing)






		_add_shader_group("water · surface (unsorted)", [surf], where, 
			"water", [], [], colour + swell + light + foam + caust + river, plumbing)








	var bed: = w.bed_material()
	if bed != null:
		_add_shader_group("water · river bed", [bed], 
			"scripts/world/water.gd  WaterNet._bed_material()", "waterbed", 
			[], ["earth_", "rough", "spec"])






	var rock: = w.rock_material()
	if rock != null:
		var rwhere: = "scripts/world/water.gd  WaterNet._belt() · WaterNet.PALETTE[style]"




		_add_shader_group("water · river stone", [rock], rwhere, "waterrock", 
			[], ["rock_", "grain_", "blotch_"], [], ["wet_mul"])








		_add_shader_group("water · stone sand, moss & waterline", [rock], 
			rwhere, "waterrock", [], ["sand_", "moss_", "wet_"], [], 
			["wet_mul"])











func _struct_keys() -> Array:
	var keys: Array = StructureMat._cache.keys()
	keys.sort()
	return keys


func _add_structures() -> void :
	var keys: = _struct_keys()
	if keys.is_empty():
		return
	var key: String = _sel["structure"]
	if key not in keys:
		key = keys[0]
		_sel["structure"] = key
	var m: ShaderMaterial = StructureMat._cache[key]
	if m == null:
		return



	var where: = "structure_mat.gd  mat(\"%s\")" % key
	if key.begins_with("canvas:"):
		where = "structure_mat.gd  canvas(\"%s\")" % key.trim_prefix("canvas:")
	elif key.begins_with("flag:"):
		where = "structure_mat.gd  flag() · Game.TEAM_ACCENT[%s]" % key.trim_prefix("flag:")
	elif key.begins_with("paint:"):
		where = "structure_mat.gd  paint() · Game.TEAM_ACCENT[%s]" % key.trim_prefix("paint:")
	_add_shader_group("structures › " + key, [m], where, 
		"structure." + key)







func _camo_mats() -> Array:
	var out: Array = []
	for k in Soldier._tint_cache:
		var m = Soldier._tint_cache[k]
		if m is ShaderMaterial and m.shader != null\
		and m.shader.resource_path.ends_with("soldier_camo.gdshader"):
			out.append(m)
	return out


func _add_camo() -> void :
	var mats: = _camo_mats()
	if mats.is_empty():
		return
	_add_shader_group("soldier camouflage", mats, 
		"shaders/soldier_camo.gdshader defaults", "camo")








var _base_albedo: = {}


func _tint_mats(mats: Array, tint: Color) -> void :
	for m: BaseMaterial3D in mats:
		var id: = m.get_instance_id()
		if not _base_albedo.has(id):
			_base_albedo[id] = m.albedo_color
		var b: Color = _base_albedo[id]



		m.albedo_color = Color(b.r * tint.r, b.g * tint.g, b.b * tint.b, 
			m.albedo_color.a)


func _tint_of(mats: Array) -> Color:
	if mats.is_empty():
		return Color.WHITE
	var m: BaseMaterial3D = mats[0]
	var b: Color = _base_albedo.get(m.get_instance_id(), m.albedo_color)
	var c: = m.albedo_color
	return Color(c.r / maxf(b.r, 0.0001), c.g / maxf(b.g, 0.0001), 
		c.b / maxf(b.b, 0.0001))






func _plant_mats() -> Array:
	var out: Array = []
	if game == null or game.arena == null:
		return out
	var growth = game.arena.get("growth")
	if growth == null:
		return out
	var stack: Array = [growth]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var mm: = n as MultiMeshInstance3D
		if mm == null or mm.multimesh == null or mm.multimesh.mesh == null:
			continue
		var mesh: = mm.multimesh.mesh
		for s in mesh.get_surface_count():
			var mat = mesh.surface_get_material(s)
			if mat is BaseMaterial3D and mat not in out:
				out.append(mat)
	return out


func _add_planting() -> void :
	var gs: = _skin()
	if gs != null and gs.mat_shrub != null:
		var shrub: StandardMaterial3D = gs.mat_shrub
		_add("planting.tuft_colour", "planting", "tuft / grass colour", 
			"ground_style.gd  PALETTE[style].tuft_colour", "color", 
			func() -> Variant: return shrub.albedo_color, 
			func(v: Variant) -> void : shrub.albedo_color = v)
		_add("planting.tuft_rough", "planting", "tuft roughness", 
			"ground_style.gd  _build_materials()  mat_shrub.roughness", "float", 
			func() -> Variant: return shrub.roughness, 
			func(v: Variant) -> void : shrub.roughness = v, {"lo": 0.0, "hi": 1.0})






	if not TerrainProps.winter_mats.is_empty():
		_add_shader_group("winter foliage (×%d plates)"
				%TerrainProps.winter_mats.size(), 
			TerrainProps.winter_mats, "shaders/winter_foliage.gdshader defaults", 
			"foliage")

	var plants: = _plant_mats()
	if not plants.is_empty():
		_add("planting.foliage_tint", "planting", 
			"foliage tint (×%d mats)" % plants.size(), 
			"terrain_props.gd  CATALOG · bake_terrain_props.gd  LEAF_LIFT", "color", 
			func() -> Variant: return _tint_of(plants), 
			func(v: Variant) -> void : _tint_mats(plants, v))
























func _add_snow() -> void :
	if game == null or game.snowfall == null:
		return
	var sf: Snowfall = game.snowfall
	var g: = "snowfall"
	_add("snow.falling", g, "is it snowing", "game.gd  --nosnowfall", "bool", 
		func() -> Variant: return sf.get("_near") != null\
		and (sf.get("_near") as GPUParticles3D).emitting, 
		func(v: Variant) -> void : sf.set_falling(bool(v)))


	_add("snow.wind_dir", g, "wind bearing (deg)", 
		"snowfall.gd  Snowfall.wind", "float", 
		func() -> Variant: return rad_to_deg(atan2(sf.wind.y, sf.wind.x)), 
		func(v: Variant) -> void :
			var m: float = sf.wind.length()
			sf.wind = Vector2(cos(deg_to_rad(v)), sin(deg_to_rad(v))) * m
			_blow(sf), 
		{"lo": -180.0, "hi": 180.0})



	_add("snow.size", g, "flake size (×built)", 
		"snowfall.gd  Snowfall.SIZE_NEAR / SIZE_HAZE", "float", 
		func() -> Variant: return sf.size_scale, 
		func(v: Variant) -> void : sf.set_size(float(v)), 
		{"lo": 0.1, "hi": 4.0})
	_add("snow.count", g, "flakes (×preset)", 
		"snowfall.gd  Snowfall.NEAR_N / HAZE_N", "float", 
		func() -> Variant: return sf.density, 
		func(v: Variant) -> void : sf.set_density(float(v)), 
		{"lo": 0.0, "hi": 4.0})
	_add("snow.alpha", g, "flake opacity", "snowfall.gd  Snowfall._layer  alpha", 
		"float", 
		func() -> Variant: return sf.alpha, 
		func(v: Variant) -> void : sf.set_alpha(float(v)), 
		{"lo": 0.0, "hi": 1.0})
	_add("snow.speed", g, "fall speed (×built)", 
		"snowfall.gd  Snowfall.FALL_NEAR / FALL_HAZE", "float", 
		func() -> Variant: return sf.speed, 
		func(v: Variant) -> void : sf.set_speed(float(v)), 
		{"lo": 0.1, "hi": 4.0})
	_add("snow.wind", g, "wind strength", "snowfall.gd  Snowfall.wind", "float", 
		func() -> Variant: return sf.wind.length(), 
		func(v: Variant) -> void :
			var d: Vector2 = sf.wind.normalized()
			if d == Vector2.ZERO:
				d = Vector2.RIGHT
			sf.wind = d * float(v)
			_blow(sf), 
		{"lo": 0.0, "hi": 3.0})








func _blow(sf: Snowfall) -> void :
	for k in ["_near", "_haze"]:
		var e: GPUParticles3D = sf.get(k)
		if e == null:
			continue
		var pm: ParticleProcessMaterial = e.process_material
		pm.direction = Vector3(sf.wind.x, -1.0, sf.wind.y).normalized()
		var gr: Vector3 = pm.gravity
		pm.gravity = Vector3(sf.wind.x * Snowfall.DRIFT * 0.25, gr.y, 
			sf.wind.y * Snowfall.DRIFT * 0.25)


































func _add_film() -> void :
	var fl = game.get("film") if game != null else null
	if fl == null or fl.mat == null:
		return
	var g: = "film & grade"
	_add("film.look", g, "look", "scripts/fx/film_look.gd  FilmLook.PRESET[]", 
		"enum", 
		func() -> Variant: return fl.look, 
		func(v: Variant) -> void : fl.set_look(int(v)), 
		{"opts": _film_opts()})
	_add_shader_group(g, [fl.mat], 
		"shaders/film_look.gdshader defaults · FilmLook.PRESET[look]", "film")




	var h = game.get("hud") if game != null else null
	if h != null:
		_add("ui.text", g, "ui text", "scripts/ui/hud.gd  Hud.text_on", "bool", 
			func() -> Variant: return bool(h.text_on), 
			func(v: Variant) -> void : h.text_on = bool(v))






func _add_unit_ui() -> void :
	if game == null or not game.has_method("set_soldier_ui"):
		return
	var g: = "film & grade"
	var w: = "scripts/core/game.gd  "
	_add("ui.units", g, "unit ui", w + "Game.soldier_ui", "bool", 
		func() -> Variant: return bool(game.get("soldier_ui")), 
		func(v: Variant) -> void : game.set_soldier_ui(bool(v)))
	if game.has_method("set_unit_markers"):
		var opts: Array = []
		for i in UnitBadge.MARKER_NAME.size():
			opts.append([UnitBadge.MARKER_NAME[i], i])
		_add("ui.markers", g, "unit markers", w + "Game.unit_markers", "enum", 
			func() -> Variant: return int(game.get("unit_markers")), 
			func(v: Variant) -> void : game.set_unit_markers(int(v)), 
			{"opts": opts})
	if game.has_method("set_marks_opacity"):
		_add("ui.marks_opacity", g, "marker opacity", w + "Game.unit_marks_opacity", "float", 
			func() -> Variant: return float(game.call("marks_opacity")), 
			func(v: Variant) -> void : game.set_marks_opacity(float(v)), 
			{"lo": 0.0, "hi": 1.0, "step": 0.05})







func _add_bokeh() -> void :
	var b = game.get("bokeh") if game != null else null
	if b == null or b.mat == null:
		return
	_add_shader_group("lens edge", [b.mat], 
		"shaders/edge_bokeh.gdshader defaults · EdgeBokeh", "bokeh", [], [], [], 
		["amount", "px_per_cm", "taps"])


func _film_opts() -> Array:
	var out: Array = []
	for i in FilmLook.LOOK_NAME.size():
		out.append([FilmLook.LOOK_NAME[i], i])
	return out



func _preset_opts() -> Array:
	var out: Array = []
	for i in Quality.LEVELS:
		out.append([Quality.PRESET_NAME[i], i])
	return out


func _add_performance() -> void :
	var vp: = get_viewport()
	if vp == null:
		return
	var g: = "performance"
	var w: = "quality.gd  apply()"
	var vprop: = func(id: String, label: String, prop: String, type: String, 
			lo: = 0.0, hi: = 1.0, step: = 0.0, opts: = []) -> void :
		_add("perf." + id, g, label, w + "  vp." + prop, type, 
			func() -> Variant: return vp.get(prop), 
			func(v: Variant) -> void : vp.set(prop, v), 
			{"lo": lo, "hi": hi, "step": step, "opts": opts})

	if game != null and game.quality != null:
		var q = game.quality
		_add("perf.preset", g, "quality preset", "quality.gd  Quality.preset", 
			"enum", 
			func() -> Variant: return q.preset, 
			func(v: Variant) -> void :
				q.preset = int(v)
				q.apply(vp)
				if game != null and game.has_method("_apply_fx_quality"):
					game._apply_fx_quality()


				if game != null and game.has_method("_apply_render_overrides"):
					game._apply_render_overrides()


				if _measure:
					_force_uncapped(), 
			{"opts": _preset_opts()})
		_add("perf.fps_cap", g, "fps cap (0 = free)", 
			"quality.gd  Quality.fps_cap", "int", 
			func() -> Variant: return q.fps_cap, 
			func(v: Variant) -> void :
				q.fps_cap = int(v)

				Engine.max_fps = FramePacer.engine_cap(int(v), q.vsync), 
			{"lo": 0.0, "hi": 240.0})
		_add("perf.physics_hz", g, "physics Hz", 
			"quality.gd  Quality.physics_hz", "int", 
			func() -> Variant: return Engine.physics_ticks_per_second, 
			func(v: Variant) -> void :
				Engine.physics_ticks_per_second = maxi(int(v), 20)
				q.physics_hz = int(v), 
			{"lo": 20.0, "hi": 120.0})

	vprop.call("render_scale", "render scale", "scaling_3d_scale", "float", 
		0.4, 1.0)
	vprop.call("scaling_mode", "scaling mode", "scaling_3d_mode", "enum", 
		0.0, 1.0, 0.0, [["BILINEAR", 0], ["FSR 1.0", 1], ["FSR 2.2", 2]])
	vprop.call("fsr_sharpness", "FSR sharpness", "fsr_sharpness", "float", 
		0.0, 2.0)


	vprop.call("mip_bias", "texture mip bias", "texture_mipmap_bias", "float", 
		-2.0, 3.0)
	vprop.call("aniso", "anisotropic filter", "anisotropic_filtering_level", 
		"enum", 0.0, 1.0, 0.0, 
		[["off", 0], ["2x", 1], ["4x", 2], ["8x", 3], ["16x", 4]])
	vprop.call("mesh_lod", "mesh LOD error px", "mesh_lod_threshold", "float", 
		0.0, 24.0)
	vprop.call("msaa", "MSAA 3D", "msaa_3d", "enum", 0.0, 1.0, 0.0, 
		[["off", 0], ["2x", 1], ["4x", 2], ["8x", 3]])
	vprop.call("ssaa", "screen-space AA", "screen_space_aa", "enum", 
		0.0, 1.0, 0.0, [["off", 0], ["FXAA", 1]])
	vprop.call("taa", "TAA", "use_taa", "bool")
	vprop.call("debanding", "debanding", "use_debanding", "bool")



















func _skin_mats(role: int) -> Array:
	var out: Array = []
	if game == null or game.arena == null:
		return out
	var want: Texture2D = null
	var style: int = game.arena.get("style")
	match role:
		0:
			var rc: Dictionary = BuildingGen._roof_maps_cache
			if rc.has(style):
				want = rc[style][0]
		1:
			var fc: Array = BuildingGen._floor_maps_cache
			if not fc.is_empty():
				want = fc[0]
		2:
			var pc: Dictionary = BuildingGen._plaster_maps_cache
			if pc.has(style):
				want = pc[style][0]
	if want == null:
		return out
	var take: = func(m: Variant) -> void :
		if m is BaseMaterial3D and m.albedo_texture == want and m not in out:
			out.append(m)
	var stack: Array = [game.arena]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var mi: = n as MeshInstance3D
		if mi == null:
			continue
		take.call(mi.material_override)
		take.call(mi.material_overlay)
		if mi.mesh != null:
			for si in mi.mesh.get_surface_count():
				take.call(mi.get_surface_override_material(si))
				take.call(mi.mesh.surface_get_material(si))
	return out


func _add_buildings() -> void :
	var roles: = [
		[0, "roof tint", "building.gd  palette(style)[\"roof\"] / roof_material()"], 
		[1, "floor tint", "building.gd  floor_material(col) callers"], 
		[2, "wall plaster tint", "building.gd  plaster_material(col) callers"], 
	]
	for r in roles:
		var mats: = _skin_mats(r[0])
		if mats.is_empty():
			continue
		var label: String = "%s (×%d)" % [r[1], mats.size()]
		_add("building.tint_%d" % r[0], "buildings", label, r[2], "color", 
			func() -> Variant: return _tint_of(mats), 
			func(v: Variant) -> void : _tint_mats(mats, v))








func _build_extra(_col: VBoxContainer) -> void :
	pass


func _add_head_buttons(_head: HBoxContainer) -> void :
	pass


func _build_shell() -> void :
	var root: = Control.new()





	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)



	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var pan: = PanelContainer.new()
	pan.anchor_left = 1.0
	pan.anchor_right = 1.0
	pan.anchor_top = 0.0
	pan.anchor_bottom = 1.0
	pan.offset_left = - float(_width)
	pan.offset_right = 0.0
	pan.offset_top = 0.0
	pan.offset_bottom = 0.0
	pan.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.075, 0.085, 0.93)
	sb.border_color = Color(0.3, 0.33, 0.36, 0.9)
	sb.border_width_left = 1
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	pan.add_theme_stylebox_override("panel", sb)
	root.add_child(pan)
	_panel = pan

	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	pan.add_child(col)

	var head: = HBoxContainer.new()
	col.add_child(head)
	var title: = Label.new()
	title.text = _title
	title.add_theme_color_override("font_color", Color(0.62, 0.78, 0.95))
	head.add_child(title)
	var gap: = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(gap)



	_ab_btn = Button.new()
	_ab_btn.text = "A/B"
	_ab_btn.toggle_mode = true
	_ab_btn.focus_mode = Control.FOCUS_NONE
	_ab_btn.tooltip_text = "show the A slot  ·  or hold `"
	_ab_btn.toggled.connect( func(on: bool) -> void : _flip(on))
	head.add_child(_ab_btn)
	_measure_btn = Button.new()
	_measure_btn.text = "MEASURE"
	_measure_btn.toggle_mode = true
	_measure_btn.focus_mode = Control.FOCUS_NONE
	_measure_btn.tooltip_text = "lift the fps cap and price each row you change"
	_measure_btn.toggled.connect( func(on: bool) -> void : set_measure(on))
	head.add_child(_measure_btn)


	var lab_btn: = Button.new()
	lab_btn.text = "CQB LAB"
	lab_btn.focus_mode = Control.FOCUS_NONE
	lab_btn.tooltip_text = "breach after breach on every building type, each run recorded, the close fight's dials on its page"
	lab_btn.pressed.connect( func() -> void :
		if game != null and not bool(game.get("locked")):
			load("res://scripts/modes/cqb_lab.gd").open_in(game)
			_on_close())
	head.add_child(lab_btn)
	_add_head_buttons(head)
	var pin: = Button.new()
	pin.text = "PIN A"
	pin.focus_mode = Control.FOCUS_NONE
	pin.tooltip_text = "compare against what is on screen from now on"
	pin.pressed.connect(_on_pin)
	head.add_child(pin)
	for spec in [["EXPORT", _on_export], ["RESET", _on_reset_all], 
			["✕", _on_close]]:
		var b: = Button.new()
		b.text = spec[0]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(spec[1])
		head.add_child(b)


	var pre: = HBoxContainer.new()
	col.add_child(pre)
	_preset_opt = OptionButton.new()
	_preset_opt.focus_mode = Control.FOCUS_NONE
	_preset_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_opt.item_selected.connect(_on_preset_picked)
	pre.add_child(_preset_opt)
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "name…"
	_name_edit.custom_minimum_size = Vector2(120, 0)
	pre.add_child(_name_edit)
	for spec2 in [["SAVE", _on_save], ["DEL", _on_delete]]:
		var b2: = Button.new()
		b2.text = spec2[0]
		b2.focus_mode = Control.FOCUS_NONE
		b2.pressed.connect(spec2[1])
		pre.add_child(b2)

	var tools: = HBoxContainer.new()
	col.add_child(tools)
	_search = LineEdit.new()
	_search.placeholder_text = "filter…"
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text_changed.connect( func(_t: String) -> void : _apply_filter())
	tools.add_child(_search)
	var only: = CheckBox.new()
	only.text = "changed"
	only.focus_mode = Control.FOCUS_NONE
	only.toggled.connect( func(on: bool) -> void :
		_changed_only = on
		_apply_filter())
	tools.add_child(only)








	_build_extra(col)

	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 11)
	_status.add_theme_color_override("font_color", Color(0.65, 0.68, 0.72))
	col.add_child(_status)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 1)
	_scroll.add_child(_list)

	_sync_preset_list()








var _rebuilds: = 0


func _rebuild() -> void :
	_rebuilds += 1
	var keep: = _scroll.scroll_vertical if _scroll != null else 0
	_rebuild_registry()
	for c in _list.get_children():
		c.queue_free()
	_rows.clear()
	_groups.clear()

	var last: = ""
	for e in _entries:
		var g: String = e["group"]
		if g != last:
			last = g
			_list.add_child(_group_header(g))
		var row: = _make_row(e)
		_list.add_child(row)
		if not _groups.has(g):
			_groups[g] = []
		_groups[g].append(row)
	_built = true
	_apply_filter()
	_refresh_values()
	await get_tree().process_frame
	if _scroll != null:
		_scroll.scroll_vertical = keep


func _group_header(g: String) -> Control:
	var b: = Button.new()
	b.text = _head_text(g, not _is_collapsed(g))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_color_override("font_color", Color(0.85, 0.8, 0.6))
	b.pressed.connect( func() -> void :
		_collapsed[g] = not _is_collapsed(g)



		_apply_filter())
	b.set_meta("group_header", g)




	if g.begins_with("structures ›"):
		var wrap: = HBoxContainer.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrap.add_child(b)
		var opt: = OptionButton.new()
		opt.focus_mode = Control.FOCUS_NONE
		var keys: = _struct_keys()
		for i in keys.size():
			opt.add_item(keys[i], i)
			if keys[i] == _sel["structure"]:
				opt.select(i)
		opt.item_selected.connect( func(i: int) -> void :
			_sel["structure"] = keys[i]
			_rebuild())
		wrap.add_child(opt)
		wrap.set_meta("group_header", g)
		return wrap
	return b


func _make_row(e: Dictionary) -> Control:
	var box: = HBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.set_meta("row_of", e["group"])
	box.set_meta("row_id", e["id"])

	var dot: = Label.new()
	dot.text = " "
	dot.custom_minimum_size = Vector2(10, 0)
	dot.add_theme_color_override("font_color", Color(1.0, 0.72, 0.22))
	box.add_child(dot)

	var name: = Label.new()
	name.text = e["label"]
	name.custom_minimum_size = Vector2(LABEL_W, 0)
	name.clip_text = true
	name.tooltip_text = "%s\n\n%s" % [e["id"], e["where"]]
	name.add_theme_font_size_override("font_size", 12)
	box.add_child(name)

	var push: = _make_editor(e, box)





	var fps: = Label.new()
	fps.custom_minimum_size = Vector2(46, 0)
	fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fps.add_theme_font_size_override("font_size", 11)
	fps.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(fps)

	var rst: = Button.new()
	rst.text = "↺"
	rst.focus_mode = Control.FOCUS_NONE
	rst.tooltip_text = "back to what the code does"
	rst.tooltip_text = "back to the A slot  ·  or double-click the row"
	rst.pressed.connect( func() -> void : reset_row(e["id"]))
	box.add_child(rst)






	name.mouse_filter = Control.MOUSE_FILTER_STOP
	name.gui_input.connect( func(ev: InputEvent) -> void :
		if ev is InputEventMouseButton and ev.double_click\
		and ev.button_index == MOUSE_BUTTON_LEFT:
			reset_row(e["id"]))

	_rows[e["id"]] = {"box": box, "push": push, "dot": dot, "entry": e, 
		"fps": fps}
	if _deltas.has(e["id"]):
		_show_delta(e["id"])
	return box





func _make_editor(e: Dictionary, box: HBoxContainer) -> Callable:
	var id: String = e["id"]
	var commit: = func(v: Variant) -> void :
		if _sync:
			return
		e["set"].call(v)
		_changes[id] = v
		_mark(id)
		_note_change(id)

	match e["type"]:
		"bool":
			var cb: = CheckBox.new()
			cb.focus_mode = Control.FOCUS_NONE
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cb.toggled.connect( func(on: bool) -> void : commit.call(on))
			box.add_child(cb)
			return func(v: Variant) -> void : cb.button_pressed = bool(v)

		"color":
			var cp: = ColorPickerButton.new()
			cp.focus_mode = Control.FOCUS_NONE
			cp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cp.custom_minimum_size = Vector2(120, 20)
			cp.edit_alpha = false
			cp.color_changed.connect( func(c: Color) -> void : commit.call(c))
			box.add_child(cp)
			return func(v: Variant) -> void : cp.color = _as_color(v)

		"enum":
			var opt: = OptionButton.new()
			opt.focus_mode = Control.FOCUS_NONE
			opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var vals: Array = []
			for o in e["opts"]:
				opt.add_item(o[0])
				vals.append(o[1])
			opt.item_selected.connect( func(i: int) -> void : commit.call(vals[i]))
			box.add_child(opt)
			return func(v: Variant) -> void :
				var i: = vals.find(v)
				if i >= 0:
					opt.select(i)

		"int":
			var sp: = _spin(e["lo"], e["hi"], 1.0)
			sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sp.value_changed.connect( func(v: float) -> void : commit.call(int(v)))
			box.add_child(sp)
			return func(v: Variant) -> void : sp.value = float(v)

		"vec2", "vec3":
			var n: = 2 if e["type"] == "vec2" else 3
			var sps: Array = []
			for i in n:
				var sp: = _spin(e["lo"], e["hi"], _nice_step(e["lo"], e["hi"], e["step"]))
				sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sp.value_changed.connect( func(_v: float) -> void :
					if n == 2:
						commit.call(Vector2(sps[0].value, sps[1].value))
					else:
						commit.call(Vector3(sps[0].value, sps[1].value, 
							sps[2].value)))
				box.add_child(sp)
				sps.append(sp)
			return func(v: Variant) -> void :
				for i in n:
					sps[i].value = float(v[i])

		_:




			var step: = _nice_step(e["lo"], e["hi"], e["step"])
			var sl: = HSlider.new()
			sl.min_value = e["lo"]
			sl.max_value = e["hi"]
			sl.step = step
			sl.focus_mode = Control.FOCUS_NONE
			sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sl.custom_minimum_size = Vector2(120, 0)
			box.add_child(sl)
			var sp: = _spin(e["lo"], e["hi"], step)
			box.add_child(sp)





			sl.gui_input.connect( func(ev: InputEvent) -> void :
				if ev is InputEventMouseButton and ev.double_click\
				and ev.button_index == MOUSE_BUTTON_LEFT:
					reset_row(id))
			sl.value_changed.connect( func(v: float) -> void :
				if _sync:
					return
				_sync = true
				sp.value = v
				_sync = false
				commit.call(v))
			sp.value_changed.connect( func(v: float) -> void :
				if _sync:
					return
				_sync = true
				sl.value = clampf(v, sl.min_value, sl.max_value)
				_sync = false
				commit.call(v))
			return func(v: Variant) -> void :
				var f: = float(v)
				sl.value = clampf(f, sl.min_value, sl.max_value)
				sp.value = f
















static func _nice_step(lo: float, hi: float, declared: float) -> float:
	if declared > 0.0:
		return declared
	var span: float = maxf(absf(float(hi) - float(lo)), 0.0001)
	var mag: = pow(10.0, floorf(log(span / 500.0) / log(10.0)))
	return clampf(mag, 1e-05, 1.0)


func _spin(lo: float, hi: float, step: float) -> SpinBox:
	var sp: = SpinBox.new()
	sp.min_value = lo
	sp.max_value = hi
	sp.step = maxf(step, 0.0001)



	sp.allow_greater = true
	sp.allow_lesser = true
	sp.custom_minimum_size = Vector2(NUM_W, 0)
	sp.select_all_on_focus = true
	return sp


func _as_color(v: Variant) -> Color:
	if v is Color:
		return v
	if v is Vector3:
		return Color(v.x, v.y, v.z)
	if v is Vector4:
		return Color(v.x, v.y, v.z, v.w)
	return Color.BLACK









const EPS: = 5e-05


static func _differs(a: Variant, b: Variant) -> bool:
	if a is float or a is int:
		return absf(float(a) - float(b)) > EPS
	if a is Color and b is Color:
		return absf(a.r - b.r) > EPS or absf(a.g - b.g) > EPS\
		or absf(a.b - b.b) > EPS or absf(a.a - b.a) > EPS
	if a is Vector2 and b is Vector2:
		return a.distance_squared_to(b) > EPS * EPS
	if a is Vector3 and b is Vector3:
		return a.distance_squared_to(b) > EPS * EPS
	return a != b


func _is_changed(id: String) -> bool:
	var r = _rows.get(id)
	if r == null or not _code.has(id):
		return false
	return _differs(r["entry"]["get"].call(), _code[id])









var _dirty_set: = {}


func _mark(id: String) -> void :
	var r = _rows.get(id)
	if r == null:
		return
	var on: = _is_changed(id)
	r["dot"].text = "●" if on else " "
	if on:
		_dirty_set[id] = true
	else:
		_dirty_set.erase(id)
	_update_status()


func _update_status() -> void :
	var style: = "?"
	if game != null and game.cfg != null:
		style = MatchConfig.STYLE_NAME[game.cfg.style]
	if _showing_base:



		_status.text = "▶ SHOWING A (baseline) — release ` or click A/B to return"
		_status.add_theme_color_override("font_color", Color(1.0, 0.72, 0.22))
		return
	_status.add_theme_color_override("font_color", Color(0.65, 0.68, 0.72))
	var pinned: = ""
	for id in _base:
		if _code.has(id) and _differs(_base[id], _code[id]):
			pinned = " · A pinned"
			break
	var meas: = ""
	if _measure:
		var ms: = _frame_ms()
		meas = "  ·  ⏱ UNCAPPED %.1f fps (%.2f ms)" % [_fps_now(), ms] if ms > 0.0\
		else "  ·  ⏱ UNCAPPED"
	_status.text = "%d changed · %d exposed · %s · %s%s%s   [%s closes · ` flips]"\
	%[_dirty_set.size(), _entries.size(), style, 
		"paused" if get_tree().paused else "live", pinned, meas, 
		OS.get_keycode_string(_toggle_keys[0])]


func _refresh_values() -> void :
	_sync = true
	_dirty_set.clear()
	for id in _rows:
		var r = _rows[id]


		var v: Variant = r["entry"]["get"].call()





		if r["box"].visible:
			r["push"].call(v)
		var on: = _differs(v, _code.get(id, null))
		r["dot"].text = "●" if on else " "
		if on:
			_dirty_set[id] = true
	_sync = false
	_update_status()


func _apply_filter() -> void :
	var q: = _search.text.strip_edges().to_lower() if _search != null else ""
	var filtering: = not q.is_empty() or _changed_only
	var head: Control = null
	var kept: = 0







	for c in _list.get_children():
		var ctl: = c as Control
		if ctl == null:
			continue
		if ctl.has_meta("group_header"):
			if head != null:
				_close_head(head, kept, filtering)
			head = ctl
			kept = 0
			ctl.visible = true
			continue






		if not ctl.has_meta("row_of"):
			continue
		var id: String = ctl.get_meta("row_id", "")
		var grp: String = ctl.get_meta("row_of", "")
		var show: = true
		if not q.is_empty():
			show = id.to_lower().contains(q) or grp.to_lower().contains(q)
		if show and _changed_only:
			show = _dirty_set.has(id)










		if show and not filtering:
			show = not _is_collapsed(grp)
		var was_shown: bool = ctl.visible
		ctl.visible = show
		if show:
			kept += 1


			if not was_shown and _rows.has(id) and not _showing_base:
				_sync = true
				_rows[id]["push"].call(_rows[id]["entry"]["get"].call())
				_sync = false
	if head != null:
		_close_head(head, kept, filtering)









func _close_head(head: Control, kept: int, filtering: bool) -> void :
	var g: String = head.get_meta("group_header")
	head.visible = kept > 0 or not filtering
	var btn: = head as Button
	if btn == null and head.get_child_count() > 0:
		btn = head.get_child(0) as Button
	if btn != null:
		btn.text = _head_text(g, kept > 0)






static func _fmt(v: Variant) -> String:
	if v is bool:
		return "true" if v else "false"
	if v is int:
		return str(v)
	if v is float:
		var s: = "%.5f" % v


		while s.length() > 3 and s.ends_with("0") and not s.ends_with(".0"):
			s = s.substr(0, s.length() - 1)
		return s
	if v is Color:
		if absf(v.a - 1.0) > EPS:
			return "Color(%.4f, %.4f, %.4f, %.4f)" % [v.r, v.g, v.b, v.a]
		return "Color(%.4f, %.4f, %.4f)" % [v.r, v.g, v.b]
	if v is Vector2:
		return "Vector2(%.4f, %.4f)" % [v.x, v.y]
	if v is Vector3:
		return "Vector3(%.4f, %.4f, %.4f)" % [v.x, v.y, v.z]
	return str(v)








func _export_text(all: = false) -> String:
	var out: = PackedStringArray()
	var style: = "?"
	var mode: = "?"
	var sd: = "?"
	if game != null and game.cfg != null:
		style = MatchConfig.STYLE_NAME[game.cfg.style]
		mode = MatchConfig.MODE_NAME[game.cfg.mode]
		sd = str(game.cfg.map_seed)
	var rows: Array = []
	for e in _entries:
		if all or _is_changed(e["id"]):
			rows.append(e)

	out.append("# ---- Defilade · dev visual export ----")
	out.append("# %s   style=%s  mode=%s  seed=%s" % [
		Time.get_datetime_string_from_system(true, true), style, mode, sd])
	out.append("# %d of %d rows%s" % [rows.size(), _entries.size(), 
		"  (everything, changed or not)" if all else "  changed"])
	out.append("#")
	out.append("# `was` is what the code produces today. Anything not listed is untouched.")
	out.append("")

	var last: = ""
	for e in rows:
		if e["group"] != last:
			last = e["group"]
			out.append("")
			out.append("## " + last.to_upper())
		var now: Variant = e["get"].call()
		var was: Variant = _code.get(e["id"], now)



		out.append("%-34s = %-30s  # was %-30s  %s" % [
			e["id"], _fmt(now), _fmt(was), e["where"]])

	out.append("")
	out.append("# ---- machine block: exact values, id -> literal ----")
	var pack: = {}
	for e in rows:
		pack[e["id"]] = _pack(e["get"].call())
	out.append(JSON.stringify(pack, "  ", false))
	return "\n".join(out)


static func _pack(v: Variant) -> Variant:
	if v is Color:
		return {"c": [v.r, v.g, v.b, v.a]}
	if v is Vector2:
		return {"v2": [v.x, v.y]}
	if v is Vector3:
		return {"v3": [v.x, v.y, v.z]}
	return v


static func _unpack(v: Variant) -> Variant:
	if v is Dictionary:
		if v.has("c"):
			var c: Array = v["c"]
			return Color(c[0], c[1], c[2], c[3])
		if v.has("v2"):
			var a: Array = v["v2"]
			return Vector2(a[0], a[1])
		if v.has("v3"):
			var b: Array = v["v3"]
			return Vector3(b[0], b[1], b[2])
	return v







func export_now(all: bool) -> String:
	if not _built:
		_rebuild()
	var txt: = _export_text(all)
	var f: = FileAccess.open(_export_path, FileAccess.WRITE)
	if f != null:
		f.store_string(txt)
		f.close()
	return txt


func _on_export() -> void :



	var txt: = export_now(Input.is_key_pressed(KEY_SHIFT))
	DisplayServer.clipboard_set(txt)
	print(txt)
	_status.text = "copied to clipboard · also %s   (⇧EXPORT dumps everything)"\
	%ProjectSettings.globalize_path(_export_path)














func load_preset(path: String) -> Vector2:



	if not path.contains("/") and not path.contains(":"):
		path = _preset_dir + path.trim_suffix(".json") + ".json"
	if not FileAccess.file_exists(path):
		return Vector2(-1.0, 0.0)
	if not _built:
		_rebuild()
	var f: = FileAccess.open(path, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data is not Dictionary:
		return Vector2(-1.0, 0.0)
	var hit: = 0
	var miss: = 0
	for e in _entries:
		if data.has(e["id"]):
			var v: Variant = _unpack(data[e["id"]])
			e["set"].call(v)
			_changes[e["id"]] = v
			hit += 1
	for k in data:
		if not _rows.has(k):
			miss += 1
	return Vector2(float(hit), float(miss))




func reset_row(id: String) -> void :
	var r = _rows.get(id)
	if r == null:
		return
	if _base.has(id):
		r["entry"]["set"].call(_base[id])
	if _code.has(id) and not _differs(_base.get(id), _code[id]):
		_changes.erase(id)
	else:
		_changes[id] = _base.get(id)
	_sync = true
	r["push"].call(r["entry"]["get"].call())
	_sync = false
	_mark(id)




func _on_reset_all() -> void :
	_flip(false)
	for e in _entries:
		if _code.has(e["id"]):
			e["set"].call(_code[e["id"]])
	_changes.clear()
	_base = _code.duplicate(true)
	_base_albedo.clear()
	_refresh_values()
	_status.text = "back to the code's own values · A slot reset with it"












func _force_uncapped() -> void :
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if game != null and game.quality != null:
		game.quality.fps_cap = 0
		game.quality.vsync = false


func set_measure(on: bool) -> void :
	if on == _measure:
		return
	_measure = on
	if on:


		_saved_cap = game.quality.fps_cap if game != null and game.quality != null\
		else Engine.max_fps
		_saved_vsync = DisplayServer.window_get_vsync_mode()
		_force_uncapped()
	else:
		var cap: = _saved_cap if _saved_cap >= 0 else 60
		Engine.max_fps = FramePacer.engine_cap(cap, 
			_saved_vsync != DisplayServer.VSYNC_DISABLED)
		if _saved_vsync >= 0:
			DisplayServer.window_set_vsync_mode(_saved_vsync)
		if game != null and game.quality != null:
			game.quality.fps_cap = cap
			game.quality.vsync = _saved_vsync != DisplayServer.VSYNC_DISABLED
		_probe_id = ""
	_ft_n = 0
	_ft_at = 0
	_measure_idle = 0.0
	if _measure_btn != null:
		_measure_btn.button_pressed = on
	_update_status()


func _tick_fps() -> void :
	var now: = Time.get_ticks_usec()
	if _last_us > 0:
		if _ft.size() < FPS_RING:
			_ft.resize(FPS_RING)
		_ft[_ft_at] = float(now - _last_us) / 1000.0
		_ft_at = (_ft_at + 1) % FPS_RING
		_ft_n = mini(_ft_n + 1, FPS_RING)
	_last_us = now






func _frame_ms() -> float:
	if _ft_n < 8:
		return 0.0
	var a: Array[float] = []
	for i in _ft_n:
		a.append(_ft[i])
	a.sort()
	return a[a.size() / 2]


func _fps_now() -> float:
	var ms: = _frame_ms()
	return 0.0 if ms <= 0.0 else 1000.0 / ms



func _note_change(id: String) -> void :
	if not _measure:
		return
	if _probe_id != id:


		_probe_before = _fps_now()
		_probe_id = id
	_probe_t = PROBE_SETTLE
	_measure_idle = 0.0


	_ft_n = 0
	_ft_at = 0


func _settle_probe(delta: float) -> void :
	if _probe_id == "" or not _measure:
		return
	_probe_t -= delta

	if _probe_t > 0.0 or _ft_n < FPS_RING:
		return
	var after: = _fps_now()
	if _probe_before > 0.0 and after > 0.0:
		_deltas[_probe_id] = after - _probe_before
		_show_delta(_probe_id)
	_probe_id = ""


func _show_delta(id: String) -> void :
	var r = _rows.get(id)
	if r == null:
		return
	var lbl: Label = r["fps"]
	var d: float = _deltas.get(id, 0.0)
	if absf(d) < PROBE_MIN:
		lbl.text = "·"
		lbl.add_theme_color_override("font_color", Color(0.42, 0.44, 0.47))
		lbl.tooltip_text = "no measurable change (under %.1f fps)" % PROBE_MIN
		return
	lbl.text = "%+.1f" % d
	lbl.add_theme_color_override("font_color", 
		Color(0.42, 0.85, 0.45) if d > 0.0 else Color(0.95, 0.45, 0.4))
	lbl.tooltip_text = "%+.1f fps against this row's previous value" % d



















func _flip(to_base: bool) -> void :
	if to_base == _showing_base:
		return
	if to_base:
		_ab_stash.clear()
		for e in _entries:
			var id: String = e["id"]
			if not _base.has(id):
				continue
			var now: Variant = e["get"].call()
			if _differs(now, _base[id]):
				_ab_stash[id] = now
				e["set"].call(_base[id])
		_showing_base = true
	else:
		for e in _entries:
			if _ab_stash.has(e["id"]):
				e["set"].call(_ab_stash[e["id"]])
		_ab_stash.clear()
		_showing_base = false
	_ab_btn.button_pressed = _showing_base
	_update_status()



func _on_pin() -> void :
	_flip(false)
	for e in _entries:
		_base[e["id"]] = e["get"].call()
	_refresh_values()
	_status.text = "A slot pinned to what is on screen · ` flips against it"






func _preset_names() -> Array:
	var out: Array = []
	DirAccess.make_dir_recursive_absolute(_preset_dir)
	var d: = DirAccess.open(_preset_dir)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".json"):
			out.append(f.trim_suffix(".json"))
	out.sort()
	return out




func _sync_preset_list(select: = "") -> void :
	_preset_opt.clear()
	_preset_opt.add_item(DEFAULT_NAME, 0)
	var i: = 1
	for n in _preset_names():
		_preset_opt.add_item(n, i)
		if n == select:
			_preset_opt.select(i)
		i += 1
	if select == "":
		_preset_opt.select(0)


func _on_preset_picked(idx: int) -> void :
	var name: = _preset_opt.get_item_text(idx)
	if name == DEFAULT_NAME:
		_on_reset_all()
		_status.text = "DEFAULT · the values in the source"
		return
	_name_edit.text = name
	var got: = load_preset(_preset_dir + name + ".json")
	if got.x < 0.0:
		_status.text = "could not read " + name
		return
	_refresh_values()
	_status.text = "%s · %d applied%s" % [name, int(got.x), 
		"  ·  %d not on this map" % int(got.y) if got.y > 0 else ""]


func _on_save() -> void :
	var name: = _name_edit.text.strip_edges()
	if name.is_empty() or name == DEFAULT_NAME:
		_status.text = "give it a name first — DEFAULT cannot be overwritten"
		return



	name = name.validate_filename()
	_flip(false)
	var pack: = {}
	for e in _entries:
		var id: String = e["id"]
		if _code.has(id) and _differs(e["get"].call(), _code[id]):
			pack[id] = _pack(e["get"].call())
	DirAccess.make_dir_recursive_absolute(_preset_dir)
	var f: = FileAccess.open(_preset_dir + name + ".json", FileAccess.WRITE)
	if f == null:
		_status.text = "could not write " + _preset_dir + name
		return
	f.store_string(JSON.stringify(pack, "  ", false))
	f.close()
	_sync_preset_list(name)
	_status.text = "saved %d rows as \"%s\"" % [pack.size(), name]


func _on_delete() -> void :
	var idx: = _preset_opt.selected
	var name: = _preset_opt.get_item_text(idx) if idx >= 0 else ""
	if name == "" or name == DEFAULT_NAME:
		_status.text = "DEFAULT is the source and cannot be deleted"
		return
	DirAccess.remove_absolute(_preset_dir + name + ".json")
	_sync_preset_list()
	_status.text = "deleted \"%s\"" % name


func _on_close() -> void :
	set_open(false)
















func _unhandled_key_input(e: InputEvent) -> void :
	var k: = e as InputEventKey
	if k == null or k.echo:
		return
	if k.pressed and _toggle_keys.has(k.keycode):
		set_open( not _open)
		get_viewport().set_input_as_handled()
		return



	if _open and k.keycode == AB_KEY:
		_flip(k.pressed)
		get_viewport().set_input_as_handled()


func set_open(on: bool) -> void :
	_open = on
	visible = on
	if not on:
		typing = false




		set_measure(false)
		return
	if not _built or _stale():
		_rebuild()
	else:
		_refresh_values()






func _stale() -> bool:
	return _skin_token() != _token\
	or _entries.is_empty()\
	or _struct_keys().size() != _struct_seen\
	or _camo_mats().size() != _camo_seen


var _struct_seen: = -1
var _camo_seen: = -1
var _tick: = 0.0


func _process(delta: float) -> void :
	if not _open:
		if typing:
			typing = false
		return



	var f: = get_viewport().gui_get_focus_owner()
	typing = f != null and _panel != null and _panel.is_ancestor_of(f)

	if _measure:
		_tick_fps()
		_settle_probe(delta)
		_measure_idle += delta
		if _measure_idle >= MEASURE_IDLE:
			set_measure(false)
			_status.text = "MEASURE off after %ds idle · the cap is back on"\
			%int(MEASURE_IDLE)

	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.25

	if _stale() and not _showing_base\
	and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)\
	and not typing:
		_struct_seen = _struct_keys().size()
		_camo_seen = _camo_mats().size()
		_rebuild()
		return


	if not _showing_base and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)\
	and not typing:
		_refresh_values()







func focus_group(q: String) -> void :
	if not _built:
		_rebuild()
	_search.text = q
	_apply_filter()
