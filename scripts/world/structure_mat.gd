class_name StructureMat
extends RefCounted
































const SH_STRUCT: = "res://shaders/structure.gdshader"
const SH_CANVAS: = "res://shaders/canvas.gdshader"
const SH_FLAG: = "res://shaders/flag.gdshader"
const SH_RADAR_DISH: = "res://shaders/radar_dish.gdshader"






const CONCRETE: = Color(0.61, 0.592, 0.535)


const WALL_CONCRETE: = Color(0.452, 0.449, 0.436)
const SANDBAG: = Color(0.52, 0.452, 0.318)
const SANDBAG_2: = Color(0.585, 0.512, 0.372)
const PLANK: = Color(0.412, 0.3, 0.196)
const BEAM: = Color(0.352, 0.246, 0.152)
const STEEL: = Color(0.335, 0.342, 0.33)
const CANVAS: = Color(0.505, 0.492, 0.408)
const DRUM: = Color(0.298, 0.352, 0.272)
const BRICK: = Color(0.468, 0.402, 0.352)
const ROOF: = Color(0.615, 0.622, 0.612)
const GLASS: = Color(0.442, 0.56, 0.618)
const DARK: = Color(0.205, 0.212, 0.208)
const RUST: = Color(0.402, 0.268, 0.188)
const SOLAR: = Color(0.152, 0.198, 0.288)
const CRATE: = Color(0.28, 0.3, 0.22)

static var _shaders: = {}
static var _cache: = {}


















static var winter: = false





const SNOW_LIE: = 0.82
















const CONCRETE_METAL: = 0.562













static func mat(key: String) -> ShaderMaterial:
	var have: ShaderMaterial = _cache.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = _shader(SH_STRUCT)



	m.set_shader_parameter("rough", 0.9)
	m.set_shader_parameter("metal", 0.0)
	m.set_shader_parameter("grain_metres", 0.3)
	m.set_shader_parameter("grain", 0.1)
	m.set_shader_parameter("bump", 0.4)
	m.set_shader_parameter("blotch_metres", 2.6)
	m.set_shader_parameter("blotch", 0.16)
	m.set_shader_parameter("blotch_tint", Color(0.55, 0.52, 0.47))
	m.set_shader_parameter("grime", 0.22)
	m.set_shader_parameter("grime_height", 1.6)
	m.set_shader_parameter("grime_tint", Color(0.44, 0.4, 0.34))
	m.set_shader_parameter("dust", 0.3)
	m.set_shader_parameter("dust_tint", Color(0.76, 0.66, 0.48))
	m.set_shader_parameter("wash", 0.0)
	m.set_shader_parameter("wash_width", 0.42)
	m.set_shader_parameter("wash_fall", 2.2)
	m.set_shader_parameter("wash_tint", Color(0.34, 0.31, 0.27))
	m.set_shader_parameter("rust", 0.0)
	m.set_shader_parameter("rust_tint", Color(0.36, 0.19, 0.1))
	m.set_shader_parameter("rust_from", 1.2)
	m.set_shader_parameter("course_metres", 0.0)
	m.set_shader_parameter("course_ratio", 2.4)
	m.set_shader_parameter("course", 0.5)
	m.set_shader_parameter("course_vert", 1.0)
	m.set_shader_parameter("course_vary", 0.1)
	m.set_shader_parameter("cavity", 0.22)
	m.set_shader_parameter("paint_glow", 0.0)
	m.set_shader_parameter("glow_tint", Color(1.0, 1.0, 1.0))
	m.set_shader_parameter("glow_flicker", 0.0)
	m.set_shader_parameter("cope_metres", 0.0)
	m.set_shader_parameter("lichen", 0.0)

	match key:
		"concrete":








			_apply(m, CONCRETE, {"grain_metres": 0.34, "grain": 0.085, 
				"bump": 0.55, "blotch": 0.2, "blotch_tint": Color(0.53, 0.51, 0.46), 
				"grime": 0.28, "grime_height": 1.6, 
				"grime_tint": Color(0.42, 0.38, 0.32), "dust": 0.34, 
				"wash": 0.3, "wash_width": 0.38, "wash_fall": 1.9, 
				"rust": 0.07, "rust_from": 2.2, "cavity": 0.26, "rough": 0.93, 
				"course_metres": 0.22, "course_ratio": 9.0, "course": 0.42, 
				"course_vert": 0.15, "course_vary": 0.055})

			if winter:
				m.set_shader_parameter("metal", CONCRETE_METAL)
		"track_dirt":




			_apply(m, Color(0.412, 0.362, 0.286), {
				"grain_metres": 0.09, "grain": 0.22, "bump": 0.22, 
				"blotch_metres": 1.8, "blotch": 0.26, 
				"blotch_tint": Color(0.46, 0.41, 0.32), 
				"grime": 0.1, "dust": 0.34, 
				"dust_tint": Color(0.72, 0.63, 0.46), "rough": 0.98})
		"masonry":























			_apply(m, Color(0.672, 0.61, 0.492), {
				"grain_metres": 0.16, "grain": 0.16, "bump": 0.34, 
				"blotch_metres": 3.4, "blotch": 0.18, 
				"blotch_tint": Color(0.62, 0.56, 0.45), 
				"grime": 0.13, "grime_height": 1.5, 
				"grime_tint": Color(0.44, 0.4, 0.33), 
				"dust": 0.3, "wash": 0.22, "wash_width": 0.55, 
				"wash_fall": 3.0, "wash_tint": Color(0.46, 0.41, 0.33), 
				"course_metres": 0.4, "course_ratio": 2.1, 
				"course": 0.52, "course_vary": 0.32, "course_vert": 1.0, 
				"rough": 0.92})
		"bridge_stone":






			_apply(m, Color(0.52, 0.492, 0.438), {
				"grain_metres": 0.14, "grain": 0.2, "bump": 0.52, 
				"blotch_metres": 2.2, "blotch": 0.3, 
				"blotch_tint": Color(0.42, 0.42, 0.36), 
				"grime": 0.42, "grime_height": 2.6, 
				"grime_tint": Color(0.3, 0.31, 0.26), 
				"dust": 0.18, "dust_tint": Color(0.62, 0.57, 0.46), 
				"wash": 0.4, "wash_width": 0.4, 
				"wash_fall": 2.4, "wash_tint": Color(0.33, 0.32, 0.28), 
				"course_metres": 0.42, "course_ratio": 1.7, 
				"course": 0.62, "course_vary": 0.42, "course_vert": 1.0, 
				"cavity": 0.34, "rough": 0.95, 

				"cope_metres": 0.74, "lichen": 0.38})
		"bridge_concrete":



			_apply(m, Color(0.505, 0.468, 0.41), {
				"grain_metres": 0.26, "grain": 0.16, "bump": 0.46, 
				"blotch_metres": 2.2, "blotch": 0.44, 
				"blotch_tint": Color(0.46, 0.45, 0.41), 
				"grime": 0.4, "grime_height": 2.8, 
				"grime_tint": Color(0.32, 0.32, 0.28), "dust": 0.26, 
				"dust_tint": Color(0.62, 0.58, 0.48), 
				"wash": 0.46, "wash_width": 0.32, "wash_fall": 2.6, 
				"wash_tint": Color(0.3, 0.29, 0.26), 
				"rust": 0.05, "rust_from": 1.2, "cavity": 0.26, "rough": 0.94, 
				"course_metres": 0.3, "course_ratio": 8.0, "course": 0.18, 
				"course_vert": 0.12, "course_vary": 0.05, 

				"cope_metres": 1.0, "lichen": 0.22})
			if winter:
				m.set_shader_parameter("metal", CONCRETE_METAL)
		"bridge_deck":



			_apply(m, Color(0.418, 0.398, 0.36), {
				"grain_metres": 0.08, "grain": 0.32, "bump": 0.34, 
				"blotch_metres": 1.3, "blotch": 0.46, 
				"blotch_tint": Color(0.4, 0.36, 0.29), 
				"grime": 0.12, "dust": 0.3, 
				"dust_tint": Color(0.66, 0.58, 0.44), "rough": 0.98})
		"bridge_iron":

			_apply(m, Color(0.235, 0.238, 0.23), {
				"grain_metres": 0.1, "grain": 0.08, "bump": 0.2, 
				"blotch": 0.2, "blotch_tint": Color(0.3, 0.26, 0.22), 
				"grime": 0.2, "grime_height": 0.9, "dust": 0.1, 
				"rust": 0.3, "rust_from": 0.5, "rough": 0.78})
		"field_concrete":






















			_apply(m, WALL_CONCRETE, {"grain_metres": 0.3, "grain": 0.095, 
				"bump": 0.5, "blotch": 0.26, 
				"blotch_tint": Color(0.47, 0.47, 0.45), 
				"grime": 0.34, "grime_height": 2.4, 
				"grime_tint": Color(0.36, 0.34, 0.3), "dust": 0.3, 




				"wash": 0.44, "wash_width": 0.34, "wash_fall": 2.4, 
				"wash_tint": Color(0.31, 0.29, 0.26), 
				"rust": 0.09, "rust_from": 1.6, "cavity": 0.24, "rough": 0.94, 
				"course_metres": 0.3, "course_ratio": 7.0, "course": 0.26, 
				"course_vert": 0.22, "course_vary": 0.045})
			if winter:
				m.set_shader_parameter("metal", CONCRETE_METAL)
		"tower":









			_apply(m, Color(0.535, 0.515, 0.47), {"grain_metres": 0.28, "grain": 0.11, 
				"bump": 0.62, "blotch": 0.3, "blotch_metres": 1.9, 
				"blotch_tint": Color(0.44, 0.43, 0.4), 
				"grime": 0.4, "grime_height": 2.2, 
				"grime_tint": Color(0.34, 0.32, 0.28), "dust": 0.3, 
				"wash": 0.5, "wash_width": 0.3, "wash_fall": 2.6, 
				"wash_tint": Color(0.3, 0.28, 0.25), 
				"rust": 0.12, "rust_from": 1.4, "cavity": 0.3, "rough": 0.95, 
				"course_metres": 0.36, "course_ratio": 4.2, "course": 0.3, 
				"course_vert": 0.18, "course_vary": 0.06})
			if winter:
				m.set_shader_parameter("metal", CONCRETE_METAL)
		"hall":


































			_apply(m, Color(0.395, 0.428, 0.33), 
				{"grain_metres": 0.34, "grain": 0.065, "bump": 0.24, 
				"blotch_metres": 3.2, "blotch": 0.22, 
				"blotch_tint": Color(0.3, 0.33, 0.25), "grime": 0.26, 
				"grime_height": 3.0, "grime_tint": Color(0.32, 0.31, 0.24), 
				"dust": 0.34, "rust": 0.34, "rust_from": 1.2, "cavity": 0.18, 
				"rough": 0.76, "metal": 0.22, "course_metres": 1.5, 
				"course_ratio": 1.6, "course": 0.14, "course_vert": 0.35, 
				"course_vary": 0.03})
		"stack":



















			_apply(m, Color(0.47, 0.452, 0.428), 
				{"grain_metres": 0.26, "grain": 0.075, "bump": 0.24, 
				"blotch_metres": 2.2, "blotch": 0.2, 
				"blotch_tint": Color(0.38, 0.36, 0.34), "grime": 0.0, 
				"dust": 0.2, "rust": 0.22, "rust_from": 2.0, "cavity": 0.18, 
				"rough": 0.86, "metal": 0.12})
		"silo":















			_apply(m, Color(0.585, 0.575, 0.545), 
				{"grain_metres": 0.5, "grain": 0.055, "bump": 0.22, 
				"blotch_metres": 3.4, "blotch": 0.26, 
				"blotch_tint": Color(0.47, 0.46, 0.43), "grime": 0.26, 
				"grime_height": 3.4, "grime_tint": Color(0.42, 0.4, 0.35), 
				"dust": 0.26, "rust": 0.18, "rust_from": 6.0, "cavity": 0.16, 
				"rough": 0.94})
		"olive":





			_apply(m, Color(0.318, 0.352, 0.252), 
				{"grain_metres": 0.26, "grain": 0.08, "bump": 0.28, 
				"blotch_metres": 2.2, "blotch": 0.2, 
				"blotch_tint": Color(0.28, 0.3, 0.22), "grime": 0.16, 
				"grime_height": 1.2, "dust": 0.34, "rust": 0.3, 
				"rust_from": 2.4, "rough": 0.72, "metal": 0.25, "cavity": 0.2})
		"oxide":




			_apply(m, Color(0.452, 0.252, 0.182), 
				{"grain_metres": 0.2, "grain": 0.1, "bump": 0.3, 
				"blotch": 0.18, "blotch_tint": Color(0.38, 0.22, 0.16), 
				"grime": 0.14, "dust": 0.28, "rust": 0.34, "rust_from": 1.4, 
				"rough": 0.8, "metal": 0.18, "cavity": 0.2})
		"rope":





			_apply(m, Color(0.352, 0.318, 0.262), 
				{"grain_metres": 0.06, "grain": 0.14, "bump": 0.2, 
				"blotch": 0.1, "grime": 0.14, "dust": 0.16, "rough": 1.0, 
				"metal": 0.0, "cavity": 0.16})
		"sandbag":






			_apply(m, SANDBAG, {"grain_metres": 0.18, "grain": 0.11, "bump": 0.75, 
				"blotch_metres": 1.4, "blotch": 0.16, 
				"blotch_tint": Color(0.5, 0.44, 0.33), "grime": 0.16, 
				"grime_height": 0.7, "grime_tint": Color(0.42, 0.36, 0.26), 
				"dust": 0.32, "cavity": 0.32, "rough": 1.0})
		"sandbag_2":
			_apply(m, SANDBAG_2, {"grain_metres": 0.16, "grain": 0.11, "bump": 0.75, 
				"blotch_metres": 1.4, "blotch": 0.16, 
				"blotch_tint": Color(0.55, 0.49, 0.38), "grime": 0.16, 
				"grime_height": 0.7, "grime_tint": Color(0.46, 0.4, 0.3), 
				"dust": 0.32, "cavity": 0.32, "rough": 1.0})
		"plank", "beam":



			_apply(m, PLANK if key == "plank" else BEAM, 
				{"grain_metres": 0.26, "grain": 0.12, "bump": 0.45, 
				"blotch_metres": 1.8, "blotch": 0.2, 
				"blotch_tint": Color(0.36, 0.28, 0.2), "grime": 0.16, 
				"grime_tint": Color(0.3, 0.23, 0.16), "dust": 0.36, 
				"cavity": 0.22, "rough": 0.96})
		"steel":



			_apply(m, STEEL, {"grain_metres": 0.22, "grain": 0.07, "bump": 0.25, 
				"blotch": 0.12, "grime": 0.14, "dust": 0.2, "rust": 0.22, 
				"rust_from": 2.6, "rough": 0.62, "metal": 0.55, "cavity": 0.16})
		"iron":


			_apply(m, Color(0.545, 0.508, 0.455), 
				{"grain_metres": 0.24, "grain": 0.1, "bump": 0.3, 
				"blotch_metres": 1.9, "blotch": 0.22, 
				"blotch_tint": Color(0.48, 0.4, 0.33), "grime": 0.12, 
				"dust": 0.4, "rust": 0.45, "rust_from": 0.4, "rough": 0.68, 
				"metal": 0.35, "cavity": 0.18})
		"rust":
			_apply(m, RUST, {"grain_metres": 0.2, "grain": 0.12, "bump": 0.4, 
				"blotch": 0.18, "grime": 0.14, "dust": 0.32, "rust": 0.34, 
				"rust_from": 3.0, "rough": 0.94, "metal": 0.1, "cavity": 0.22})
		"brick":





			_apply(m, BRICK, {"grain_metres": 0.3, "grain": 0.09, "bump": 0.5, 
				"blotch_metres": 3.2, "blotch": 0.2, 
				"blotch_tint": Color(0.42, 0.35, 0.31), "grime": 0.3, 
				"grime_height": 2.2, "grime_tint": Color(0.34, 0.29, 0.25), 
				"dust": 0.28, "cavity": 0.26, "rough": 0.96, 
				"course_metres": 0.078, "course_ratio": 2.45, "course": 0.55, 
				"course_vert": 1.0, "course_vary": 0.14})
		"roof":


			_apply(m, ROOF, {"grain_metres": 0.4, "grain": 0.07, "bump": 0.22, 
				"blotch": 0.16, "grime": 0.1, "dust": 0.52, "rust": 0.24, 
				"rust_from": 0.6, "rough": 0.74, "metal": 0.22, "cavity": 0.14})
		"dish":




			_apply(m, Color(0.76, 0.752, 0.726), 
				{"grain_metres": 0.55, "grain": 0.04, "bump": 0.1, 
				"blotch": 0.09, "grime": 0.06, "dust": 0.2, "rust": 0.0, 
				"rough": 0.46, "metal": 0.1, "cavity": 0.08})
		"glass":



			_apply(m, GLASS, {"grain_metres": 0.5, "grain": 0.03, "bump": 0.04, 
				"blotch": 0.08, "grime": 0.08, "dust": 0.3, "cavity": 0.06, 
				"rough": 0.18, "metal": 0.12})
		"dark":










			_apply(m, Color(0.255, 0.262, 0.252), 
				{"grain_metres": 0.3, "grain": 0.06, "bump": 0.08, 
				"blotch": 0.06, "grime": 0.04, "dust": 0.04, "cavity": 0.08, 
				"rough": 0.95})
		"forge":






			_apply(m, Color(0.15, 0.115, 0.088), 
				{"grain_metres": 0.35, "grain": 0.1, "bump": 0.1, 
				"blotch": 0.1, "grime": 0.0, "dust": 0.0, "cavity": 0.1, 
				"rough": 0.92, "paint_glow": 2.6, 
				"glow_tint": Color(1.0, 0.52, 0.2), "glow_flicker": 0.35})
		"drum":
			_apply(m, DRUM, {"grain_metres": 0.16, "grain": 0.07, "bump": 0.22, 
				"blotch": 0.14, "grime": 0.12, "dust": 0.26, "rust": 0.28, 
				"rust_from": 0.8, "rough": 0.7, "metal": 0.3, "cavity": 0.18})
		"crate":
			_apply(m, CRATE, {"grain_metres": 0.15, "grain": 0.1, "bump": 0.3, 
				"blotch": 0.16, "grime": 0.12, "dust": 0.3, "rough": 0.92, 
				"cavity": 0.2})
		"solar":
			_apply(m, SOLAR, {"grain_metres": 0.4, "grain": 0.04, "bump": 0.06, 
				"blotch": 0.06, "grime": 0.06, "dust": 0.34, "rough": 0.16, 
				"metal": 0.3, "cavity": 0.06})
		"canvas_flat":


			_apply(m, CANVAS, {"grain_metres": 0.14, "grain": 0.11, "bump": 0.4, 
				"blotch_metres": 1.4, "blotch": 0.18, "grime": 0.16, 
				"dust": 0.18, "rough": 0.95, "cavity": 0.24})
		_:
			push_warning("[structure] unknown material '%s' -- using concrete" % key)
			_apply(m, CONCRETE, {})




	_snow(m)
	m.set_meta("no_tangents", true)
	_cache[key] = m
	return m





static func canvas(key: = "olive") -> ShaderMaterial:
	var id: = "canvas:" + key
	var have: ShaderMaterial = _cache.get(id)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = _shader(SH_CANVAS)
	match key:
		"sand":
			m.set_shader_parameter("albedo", Color(0.56, 0.512, 0.402))
			m.set_shader_parameter("albedo_2", Color(0.512, 0.468, 0.372))
		"olive_2":
			m.set_shader_parameter("albedo", Color(0.372, 0.392, 0.312))
			m.set_shader_parameter("albedo_2", Color(0.322, 0.342, 0.276))
		"camo":




			m.set_shader_parameter("albedo", Color(0.4, 0.37, 0.24))
			m.set_shader_parameter("albedo_2", Color(0.35, 0.33, 0.21))
		_:
			m.set_shader_parameter("albedo", Color(0.418, 0.436, 0.348))
			m.set_shader_parameter("albedo_2", Color(0.362, 0.378, 0.302))
	m.set_meta("no_tangents", true)
	_cache[id] = m
	return m


const SH_TENT: = "res://shaders/barracks_canvas.gdshader"
const SH_NET: = "res://shaders/camo_net.gdshader"




























const NET_PRIORITY: = -107
const NET_PRIORITY_OLD: = -30
static var old_net_sort: bool = UserArgs.args.has("--oldnetsort")
static var old_net_fog: bool = UserArgs.args.has("--oldnetfog")




static func net_priority() -> int:
	return NET_PRIORITY_OLD if old_net_fog else NET_PRIORITY


















static func tent_canvas(key: = "olive", net: = false) -> ShaderMaterial:
	var m: = canvas(key).duplicate() as ShaderMaterial
	m.shader = _shader(SH_NET if net else SH_TENT)
	if net and not old_net_sort:
		m.render_priority = net_priority()
	_snow(m, 0.7)
	return m








static var old_team_cache: bool = UserArgs.args.has("--oldstructcache")


static func _team_key(what: String, team: int, accent: Color) -> String:
	return "%s:%d" % [what, team] if old_team_cache else "%s:%d:%s" % [what, team, accent.to_html()]


static func flag(team: int, accent: Color) -> ShaderMaterial:
	var id: = _team_key("flag", team, accent)
	var have: ShaderMaterial = _cache.get(id)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = _shader(SH_FLAG)
	m.set_shader_parameter("team_col", accent)
	m.set_meta("no_tangents", true)
	_cache[id] = m
	return m










static func radar_dish(team: int, accent: Color, radius: float) -> ShaderMaterial:
	var safe_radius: = maxf(radius, 0.01)


	var radius_mm: = int(round(safe_radius * 1000.0))
	var id: = "%s:%d" % [_team_key("radar_dish", team, accent), radius_mm]
	var have: ShaderMaterial = _cache.get(id)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = _shader(SH_RADAR_DISH)
	m.set_shader_parameter("team_col", accent)
	m.set_shader_parameter("dish_radius", float(radius_mm) / 1000.0)
	if winter:
		m.set_shader_parameter("snow", SNOW_LIE)


		m.set_shader_parameter("dust_amount", 0.06)
	m.set_meta("no_tangents", true)
	_cache[id] = m
	return m









static func paint(team: int, accent: Color) -> ShaderMaterial:
	var id: = _team_key("paint", team, accent)
	var have: ShaderMaterial = _cache.get(id)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = _shader(SH_STRUCT)
	_apply(m, accent.darkened(0.12), {"grain_metres": 0.22, "grain": 0.06, 
		"bump": 0.16, "blotch": 0.1, "blotch_tint": accent.darkened(0.4), 
		"grime": 0.16, "grime_height": 1.0, "dust": 0.26, "rust": 0.08, 
		"rough": 0.66, "cavity": 0.14, "paint_glow": 0.3})




	_snow(m, 0.5)
	m.set_meta("no_tangents", true)
	_cache[id] = m
	return m





static func _snow(m: ShaderMaterial, k: = 1.0) -> void :
	if not winter:
		return
	m.set_shader_parameter("snow", SNOW_LIE * k)





	var dust: Variant = m.get_shader_parameter("dust")
	if dust != null:
		m.set_shader_parameter("dust", float(dust) * 0.35)




static func clear_cache() -> void :
	_cache.clear()
	_shaders.clear()


static func _shader(path: String) -> Shader:
	var sh: Shader = _shaders.get(path)
	if sh == null:
		sh = load(path)
		_shaders[path] = sh
	return sh


static func _apply(m: ShaderMaterial, col: Color, over: Dictionary) -> void :
	m.set_shader_parameter("albedo", col)
	for k in over:
		m.set_shader_parameter(k, over[k])
