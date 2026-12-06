class_name RubbleScans
extends RefCounted













const DIR: = "res://Assets/Buildings/Rubble/"

static var off: = UserArgs.args.has("--oldrubblelook")

static var _info: = {}
static var _tried: = false
static var _heap_mats: = {}
static var _chunk_mats: = {}


const PARAMS: = ["rubble_scans", "rubble_albedo", "rubble_normal", "rubble_mean_0", "rubble_mean_1", "rubble_mean_2", 
	"rubble_scan_m", "rubble_scan_hue"]



static func info() -> Dictionary:
	if not _tried:
		_tried = true
		if not off and ResourceLoader.exists(DIR + "rubble_albedo.png") and ResourceLoader.exists(DIR + "rubble_normal.png")\
		and FileAccess.file_exists(DIR + "rubble.json"):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "rubble.json"))
			if parsed is Dictionary and (parsed as Dictionary).has("mean"):
				_info = parsed
	return _info


static func on() -> bool:
	return not info().is_empty()




static func dress(m: ShaderMaterial, metres: = -1.0, hue: = -1.0) -> void :
	if not on():
		return
	var alb: = load(DIR + "rubble_albedo.png") as TextureLayered
	var nrm: = load(DIR + "rubble_normal.png") as TextureLayered
	if alb == null or nrm == null:
		return
	m.set_shader_parameter("rubble_albedo", alb)
	m.set_shader_parameter("rubble_normal", nrm)
	var I: = info()
	var means: Array = I["mean"]
	for k in mini(means.size(), 3):
		var c: Array = means[k]
		m.set_shader_parameter("rubble_mean_%d" % k, Vector3(float(c[0]), float(c[1]), float(c[2])))
	m.set_shader_parameter("rubble_scan_m", metres if metres > 0.0 else float(I.get("metres", 2.0)))
	if hue >= 0.0:
		m.set_shader_parameter("rubble_scan_hue", hue)
	m.set_shader_parameter("rubble_scans", 1.0)



static func heap_material(style_v: int) -> ShaderMaterial:
	if _heap_mats.has(style_v):
		return _heap_mats[style_v]
	var m: = ShaderMaterial.new()
	m.shader = load("res://shaders/rubble.gdshader")



	dress(m, -1.0, 0.0 if style_v == MatchConfig.Style.DESERT else -1.0)
	if style_v == MatchConfig.Style.DESERT:
		m.set_shader_parameter("rubble_scan_grain", 0.8)
	_heap_mats[style_v] = m
	return m





static func chunk_material(base: StandardMaterial3D) -> StandardMaterial3D:
	if not on() or not ResourceLoader.exists(DIR + "rubble_chunk_albedo.png")\
	or not ResourceLoader.exists(DIR + "rubble_chunk_normal.png"):
		return null
	var key: = base.albedo_color.to_html()
	if _chunk_mats.has(key):
		return _chunk_mats[key]
	var alb: = load(DIR + "rubble_chunk_albedo.png") as Texture2D
	var nrm: = load(DIR + "rubble_chunk_normal.png") as Texture2D
	if alb == null or nrm == null:
		return null
	var m: = base.duplicate() as StandardMaterial3D
	m.albedo_texture = alb

	var lin: = base.albedo_color.srgb_to_linear()
	m.albedo_color = Color(lin.r * 2.0, lin.g * 2.0, lin.b * 2.0, base.albedo_color.a).linear_to_srgb()
	m.normal_enabled = true
	m.normal_texture = nrm
	m.normal_scale = 1.0
	m.roughness = 1.0
	m.roughness_texture = nrm
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.ao_enabled = true
	m.ao_texture = alb
	m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_ALPHA
	m.ao_light_affect = 0.6
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_triplanar_sharpness = 4.0
	m.uv1_scale = Vector3(0.45, 0.45, 0.45)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_chunk_mats[key] = m
	return m
