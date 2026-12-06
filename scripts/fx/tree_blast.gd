class_name TreeBlast
extends Node3D


















































static var enabled: = true

static var leaves_on: = true

static var birds_on: = true
static var _args_read: = false


static func configure() -> void :
	if _args_read:
		return
	_args_read = true
	var a: = UserArgs.args
	if a.has("--notreeshake"):
		enabled = false
	if a.has("--noleaffall"):
		leaves_on = false
	if a.has("--nobirds"):
		birds_on = false







const FLEX: = {
	&"elm": 0.9, 


	&"date_palm_a": 1.3, &"date_palm_b": 1.3, &"date_palm_c": 1.3, &"date_palm_d": 1.35, 
	&"date_palm_e": 1.25, &"date_palm_f": 1.2, &"date_palm_g": 1.25, 
	&"date_palm_young_a": 1.45, &"date_palm_young_b": 1.45, &"date_palm_young_c": 1.45, 
	&"linden": 0.85, &"maple": 0.85, &"poplar": 1.1, &"oak": 0.75, 
	&"birch": 1.15, &"ash": 1.0, &"willow": 1.2, &"hornbeam": 0.9, 
	&"young_ash": 1.2, &"young_lime": 1.15, 
	&"dead_tree": 0.55, &"dead_tree_b": 0.55, &"dead_tree_c": 0.55, 
	&"dead_tree_d": 0.55, &"dead_conifer": 0.6, &"dead_conifer_b": 0.6, 
	&"snag": 0.35, &"pole": 0.5, &"pole_b": 0.5, 


	&"w_oak": 0.6, &"w_lime": 0.85, &"w_spruce": 0.7, &"w_orchard": 0.9, 
	&"w_lime_s": 1.0, &"w_spruce_s": 0.9, 

	&"a_oak": 0.6, &"a_maple": 0.75, &"a_lime": 0.8, &"a_birch": 1.05, &"a_alder": 0.95, &"a_poplar": 0.85, 
	&"a_birch_s": 1.1, &"a_maple_s": 1.0, &"a_lime_s": 1.0, &"a_orchard": 0.9, 
	&"a_fir": 0.7, &"a_fir_s": 0.9, &"a_bare": 0.55, &"a_thin": 0.65, 
}


const GROUP: = {
	&"date_palm_a": &"palm", &"date_palm_b": &"palm", &"date_palm_c": &"palm", &"date_palm_d": &"palm", 
	&"date_palm_e": &"palm", &"date_palm_f": &"palm", &"date_palm_g": &"palm", 
	&"date_palm_young_a": &"palm", &"date_palm_young_b": &"palm", &"date_palm_young_c": &"palm", 
	&"dead_tree": &"dead", &"dead_tree_b": &"dead", &"dead_tree_c": &"dead", 
	&"dead_tree_d": &"dead", &"dead_conifer": &"dead", &"dead_conifer_b": &"dead", 
	&"snag": &"dead", &"pole": &"dead", &"pole_b": &"dead", 


	&"w_oak": &"dead", &"w_lime": &"dead", &"w_orchard": &"dead", &"w_spruce": &"conifer", 
	&"w_lime_s": &"dead", &"w_spruce_s": &"conifer", 

	&"a_bare": &"dead", &"a_thin": &"dead", 
}

const SHED: = {&"broad": 150.0, &"palm": 40.0, &"dead": 12.0, &"conifer": 60.0}

const SHED_SNOW: = {&"broad": 64.0, &"palm": 24.0, &"dead": 10.0, &"conifer": 40.0}

const SNOW_SHARE: = {&"broad": 0.55, &"palm": 0.4, &"dead": 0.65, &"conifer": 0.8}


const CROWN_MID: = {&"broad": 0.66, &"palm": 0.9, &"dead": 0.62, &"conifer": 0.55}






const LEAF: = {

	&"date_palm_a": Color(0.298, 0.343, 0.043), &"date_palm_b": Color(0.298, 0.343, 0.043), 
	&"date_palm_c": Color(0.298, 0.343, 0.043), &"date_palm_d": Color(0.298, 0.343, 0.043), 
	&"date_palm_e": Color(0.298, 0.343, 0.043), &"date_palm_f": Color(0.298, 0.343, 0.043), 
	&"date_palm_g": Color(0.298, 0.343, 0.043), &"date_palm_young_a": Color(0.298, 0.343, 0.043), 
	&"date_palm_young_b": Color(0.298, 0.343, 0.043), &"date_palm_young_c": Color(0.298, 0.343, 0.043), 
	&"elm": Color(0.301, 0.36, 0.195), &"linden": Color(0.543, 0.705, 0.325), 
	&"maple": Color(0.341, 0.4, 0.133), &"young_lime": Color(0.497, 0.523, 0.158), 
	&"poplar": Color(0.325, 0.381, 0.082), &"oak": Color(0.325, 0.381, 0.082), 
	&"ash": Color(0.325, 0.381, 0.082), &"willow": Color(0.325, 0.381, 0.082), 
	&"young_ash": Color(0.325, 0.381, 0.082), 
	&"birch": Color(0.366, 0.295, 0.056), &"hornbeam": Color(0.366, 0.295, 0.056), 
	&"dead_tree": Color(0.29, 0.239, 0.173), &"dead_tree_b": Color(0.29, 0.239, 0.173), 
	&"dead_tree_c": Color(0.29, 0.239, 0.173), &"dead_tree_d": Color(0.29, 0.239, 0.173), 
	&"dead_conifer": Color(0.275, 0.224, 0.196), &"dead_conifer_b": Color(0.275, 0.224, 0.196), 
	&"pole": Color(0.275, 0.224, 0.196), &"pole_b": Color(0.275, 0.224, 0.196), 
	&"snag": Color(0.13, 0.15, 0.12), 

	&"a_oak": Autumn.LEAF[&"a_oak"], &"a_maple": Autumn.LEAF[&"a_maple"], &"a_lime": Autumn.LEAF[&"a_lime"], 
	&"a_birch": Autumn.LEAF[&"a_birch"], &"a_alder": Autumn.LEAF[&"a_alder"], &"a_poplar": Autumn.LEAF[&"a_poplar"], 
	&"a_birch_s": Autumn.LEAF[&"a_birch_s"], &"a_maple_s": Autumn.LEAF[&"a_maple_s"], 
	&"a_lime_s": Autumn.LEAF[&"a_lime_s"], &"a_orchard": Autumn.LEAF[&"a_orchard"], 
	&"a_fir": Autumn.LEAF[&"a_fir"], &"a_fir_s": Autumn.LEAF[&"a_fir_s"], 
	&"a_bare": Autumn.LEAF[&"a_bare"], &"a_thin": Autumn.LEAF[&"a_thin"], 
}


const DRY: = Color(0.5, 0.41, 0.24)
const DRY_SHARE: = 0.35
const PALM_DRY: = Color(0.52, 0.44, 0.29)



const LOOK: = {
	&"broad_farm": [Color(0.25, 0.27, 0.16), Color(0.37, 0.36, 0.22)], 
	&"broad_snow": [Color(0.23, 0.17, 0.1), Color(0.37, 0.28, 0.16)], 
	&"palm_village": [Color(0.46, 0.44, 0.28), Color(0.56, 0.49, 0.33)], 
	&"dead_snow": [Color(0.31, 0.28, 0.24), Color(0.19, 0.17, 0.14)], 
	&"conifer_snow": [Color(0.09, 0.13, 0.08), Color(0.17, 0.2, 0.12)], 
}








const REACH: = 5.5


const SWAY_LIFE: = 7.0


const AABB_PAD: = 3.5




const SLOTS: = 12
static var _slots: = PackedVector4Array()
static var _ends: = PackedFloat32Array()





static var _slow: = PackedFloat32Array()


static var clock_pin: = -1.0


static func now() -> float:
	return clock_pin if clock_pin >= 0.0 else Time.get_ticks_msec() * 0.001




static func reset_slots() -> void :
	_slots.resize(SLOTS)
	_slots.fill(Vector4.ZERO)
	_ends.resize(SLOTS)
	_ends.fill(0.0)
	_slow.resize(SLOTS)
	_slow.fill(0.0)
	for g in 3:
		_push_group(g)
	_push_slow()
	RenderingServer.global_shader_parameter_set(&"tree_blast_n", 0.0)
	RenderingServer.global_shader_parameter_set(&"tree_blast_live", 0.0)
	RenderingServer.global_shader_parameter_set(&"tree_blast_box", Vector4.ZERO)







static func claim(at: Vector3, reach: float, slow: = 0.0, lead: = 0.0) -> int:
	if _slots.size() != SLOTS:
		reset_slots()
	var t: = now()
	var best: = 0
	var soonest: = INF
	for i in SLOTS:
		if _ends[i] <= t:
			best = i
			break
		if _ends[i] < soonest:
			soonest = _ends[i]
			best = i
	_slots[best] = Vector4(at.x, at.z, t - lead, reach)
	_ends[best] = t - lead + reach * (slow if slow > 0.0 else 1.0 / 340.0) + SWAY_LIFE
	_push_group(best / 4)
	if _slow[best] != maxf(slow, 0.0):
		_slow[best] = maxf(slow, 0.0)
		_push_slow()
	var n: = 0
	var live: = 0.0
	var box: = Vector4(INF, INF, - INF, - INF)
	for i in SLOTS:
		if _ends[i] > t:
			n = i + 1
			live = maxf(live, _ends[i])
			var s: = _slots[i]
			box = Vector4(minf(box.x, s.x - s.w), minf(box.y, s.y - s.w), 
				maxf(box.z, s.x + s.w), maxf(box.w, s.y + s.w))
	RenderingServer.global_shader_parameter_set(&"tree_blast_n", float(n))
	RenderingServer.global_shader_parameter_set(&"tree_blast_live", live)
	RenderingServer.global_shader_parameter_set(&"tree_blast_box", box)
	return best


static func _push_group(g: int) -> void :
	var o: = g * 4
	RenderingServer.global_shader_parameter_set(StringName("tree_blast%d" % g), 
		Projection(_slots[o], _slots[o + 1], _slots[o + 2], _slots[o + 3]))




static func _push_slow() -> void :
	var c: Array[Vector4] = []
	for g in 3:
		var o: = g * 4
		c.append(Vector4(_slow[o], _slow[o + 1], _slow[o + 2], _slow[o + 3]))
	RenderingServer.global_shader_parameter_set(&"tree_blast_c", 
		Projection(c[0], c[1], c[2], Vector4.ZERO))



static func live() -> bool:
	var t: = now()
	for e in _ends:
		if e > t:
			return true
	return false




const SWAY_INC: = "res://shaders/tree_sway.gdshaderinc"

const MEN_INC: = "res://shaders/men_through_leaves.gdshaderinc"

static var sway_mats: Array[ShaderMaterial] = []

static var refused: = {}
static var _made: = {}
static var _owner: = {}


static var _shaders: = {}



static func begin_map() -> void :
	configure()
	sway_mats.clear()
	refused.clear()
	_made.clear()
	_owner.clear()
	reset_slots()



static func flex_of(id: StringName) -> float:
	configure()
	if not enabled:
		return 0.0
	return float(FLEX.get(id, 0.0))






static func swayed(mesh: Mesh, flex: float) -> Mesh:
	var src: = mesh as ArrayMesh
	if src == null or flex <= 0.0:
		return mesh
	var top: = src.get_aabb().end.y
	if top <= 0.0:
		return mesh
	var out: = src.duplicate() as ArrayMesh
	if out == null:
		return mesh
	var any: = false
	for i in out.get_surface_count():
		var m: = _sway_mat(out.surface_get_material(i), top, flex)
		if m != null:
			out.surface_set_material(i, m)
			any = true
	return out if any else mesh


static func _sway_mat(m: Material, top: float, flex: float) -> ShaderMaterial:
	if m == null:
		return null
	var key: = "%d|%.4f|%.3f" % [m.get_instance_id(), top, flex]
	if _made.has(key):
		return _made[key]
	var out: ShaderMaterial = null
	if m is ShaderMaterial:
		var sm: = m as ShaderMaterial
		if sm.shader == null or not sm.shader.code.contains("tree_sway"):
			refused[str(m)] = "a shader without tree_sway.gdshaderinc"
			return null



		if _owner.has(sm.get_instance_id()):
			out = sm.duplicate() as ShaderMaterial
			TerrainProps.winter_mats.append(out)
		else:
			out = sm
			_owner[sm.get_instance_id()] = key
	elif m is StandardMaterial3D:
		var std: = m as StandardMaterial3D
		var why: = unsupported(std)
		if not why.is_empty():
			refused[str(m)] = why
			return null
		var code: = std_code(std)
		var sh: Shader = _shaders.get(code)
		if sh == null:
			sh = Shader.new()
			sh.code = code
			_shaders[code] = sh
		out = ShaderMaterial.new()
		out.shader = sh
		copy_params(std, out)
	else:
		refused[str(m)] = m.get_class()
		return null
	out.set_shader_parameter(&"tree_top", top)
	out.set_shader_parameter(&"tree_sway", flex)
	_made[key] = out
	sway_mats.append(out)
	return out





static func unsupported(m: StandardMaterial3D) -> String:
	var out: PackedStringArray = []
	for f in ["emission_enabled", "refraction_enabled", "rim_enabled", 
			"clearcoat_enabled", "anisotropy_enabled", "ao_enabled", 
			"heightmap_enabled", "subsurf_scatter_enabled", 
			"subsurf_scatter_transmittance_enabled", "backlight_enabled", 
			"detail_enabled", "bent_normal_enabled", "uv1_triplanar", 
			"uv2_triplanar", "use_point_size", "albedo_texture_msdf", 
			"fixed_size", "use_z_clip_scale", "use_fov_override", "grow", 
			"proximity_fade_enabled", "use_particle_trails"]:
		if bool(m.get(f)):
			out.append(f)
	if m.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
		out.append("billboard_mode")
	if m.distance_fade_mode != BaseMaterial3D.DISTANCE_FADE_DISABLED:
		out.append("distance_fade_mode")
	if m.stencil_mode != BaseMaterial3D.STENCIL_MODE_DISABLED:
		out.append("stencil_mode")
	return ", ".join(out)







static func std_code(m: StandardMaterial3D) -> String:
	var tf: = ""
	match m.texture_filter:
		BaseMaterial3D.TEXTURE_FILTER_NEAREST:
			tf = "filter_nearest"
		BaseMaterial3D.TEXTURE_FILTER_LINEAR:
			tf = "filter_linear"
		BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS:
			tf = "filter_nearest_mipmap"
		BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:
			tf = "filter_linear_mipmap"
		BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC:
			tf = "filter_nearest_mipmap_anisotropic"
		BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC:
			tf = "filter_linear_mipmap_anisotropic"
	tf += ", repeat_enable" if m.texture_repeat else ", repeat_disable"
	var scissor: = m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	var hashed: = m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
	var aa: = m.alpha_antialiasing_mode != BaseMaterial3D.ALPHA_ANTIALIASING_OFF\
	and (scissor or hashed)

	var c: = "shader_type spatial;\nrender_mode "
	c += ["blend_mix", "blend_add", "blend_sub", "blend_mul", 
		"blend_premul_alpha"][m.blend_mode]
	c += [", depth_draw_opaque", ", depth_draw_always", 
		", depth_draw_never"][m.depth_draw_mode]
	c += [", cull_back", ", cull_front", ", cull_disabled"][m.cull_mode]
	c += [", diffuse_burley", ", diffuse_lambert", ", diffuse_lambert_wrap", 
		", diffuse_toon"][m.diffuse_mode]
	c += [", specular_schlick_ggx", ", specular_toon", 
		", specular_disabled"][m.specular_mode]
	if m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
		c += ", unshaded"
	if m.no_depth_test:
		c += ", depth_test_disabled"
	elif m.depth_test == BaseMaterial3D.DEPTH_TEST_INVERTED:
		c += ", depth_test_inverted"
	if m.shading_mode == BaseMaterial3D.SHADING_MODE_PER_VERTEX:
		c += ", vertex_lighting"
	if m.disable_receive_shadows:
		c += ", shadows_disabled"
	if m.disable_ambient_light:
		c += ", ambient_light_disabled"
	if m.shadow_to_opacity:
		c += ", shadow_to_opacity"
	if m.disable_fog:
		c += ", fog_disabled"
	if m.disable_specular_occlusion:
		c += ", specular_occlusion_disabled"
	if m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS:
		c += ", depth_prepass_alpha"
	if aa:
		if m.alpha_antialiasing_mode == BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE:
			c += ", alpha_to_coverage"
		else:
			c += ", alpha_to_coverage_and_one"
	c += ";\n"
	c += "\n#include \"%s\"\n" % SWAY_INC
	if scissor or hashed:
		c += "#include \"%s\"\n" % MEN_INC

	c += "\nuniform vec4 albedo : source_color;\n"
	c += "uniform sampler2D texture_albedo : source_color, %s;\n" % tf
	if scissor:
		c += "uniform float alpha_scissor_threshold : hint_range(0.0, 1.0, 0.001);\n"
	elif hashed:
		c += "uniform float alpha_hash_scale : hint_range(0.0, 2.0, 0.01);\n"
	if aa:
		c += "uniform float alpha_antialiasing_edge : hint_range(0.0, 1.0, 0.01);\n"
	c += "uniform ivec2 albedo_texture_size;\n"
	c += "uniform float point_size : hint_range(0.1, 128.0, 0.1);\n"
	c += "\nuniform float roughness : hint_range(0.0, 1.0);\n"
	c += "uniform sampler2D texture_metallic : hint_default_white, %s;\n" % tf
	c += "uniform vec4 metallic_texture_channel;\n"
	c += "uniform sampler2D texture_roughness : %s, %s;\n" % [
		["hint_roughness_r", "hint_roughness_g", "hint_roughness_b", 
			"hint_roughness_a", "hint_roughness_gray"][m.roughness_texture_channel], tf]
	c += "\nuniform float specular : hint_range(0.0, 1.0, 0.01);\n"
	c += "uniform float metallic : hint_range(0.0, 1.0, 0.01);\n"
	if m.normal_enabled:
		c += "\nuniform sampler2D texture_normal : hint_roughness_normal, %s;\n" % tf
		c += "uniform float normal_scale : hint_range(-16.0, 16.0);\n"
	c += "\nuniform vec3 uv1_scale;\nuniform vec3 uv1_offset;\n"
	c += "uniform vec3 uv2_scale;\nuniform vec3 uv2_offset;\n"

	c += "\nvoid vertex() {\n"
	if m.vertex_color_is_srgb:
		c += "\tif (!OUTPUT_IS_SRGB) {\n"
		c += "\t\tCOLOR.rgb = mix(\n"
		c += "\t\t\t\tpow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)),\n"
		c += "\t\t\t\tCOLOR.rgb * (1.0 / 12.92),\n"
		c += "\t\t\t\tlessThan(COLOR.rgb, vec3(0.04045)));\n"
		c += "\t}\n"
	if m.shading_mode == BaseMaterial3D.SHADING_MODE_PER_VERTEX:
		c += "\tROUGHNESS = roughness;\n"
	c += "\tUV = UV * uv1_scale.xy + uv1_offset.xy;\n"
	c += "\tVERTEX += tree_sway_local(VERTEX, MODEL_MATRIX);\n"
	c += "}\n"

	c += "\nvoid fragment() {\n"
	c += "\tvec2 base_uv = UV;\n"
	c += "\tvec4 albedo_tex = texture(texture_albedo, base_uv);\n"
	if m.albedo_texture_force_srgb:
		c += "\talbedo_tex.rgb = mix(\n"
		c += "\t\t\tpow((albedo_tex.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)),\n"
		c += "\t\t\talbedo_tex.rgb.rgb * (1.0 / 12.92),\n"
		c += "\t\t\tlessThan(albedo_tex.rgb, vec3(0.04045)));\n"
	if m.vertex_color_use_as_albedo:
		c += "\talbedo_tex *= COLOR;\n"
	c += "\tALBEDO = albedo.rgb * albedo_tex.rgb;\n"
	c += "\tfloat metallic_tex = dot(texture(texture_metallic, base_uv), metallic_texture_channel);\n"
	c += "\tMETALLIC = metallic_tex * metallic;\n"
	c += "\tSPECULAR = specular;\n"
	c += "\tvec4 roughness_texture_channel = %s;\n" % [
		"vec4(1.0, 0.0, 0.0, 0.0)", "vec4(0.0, 1.0, 0.0, 0.0)", 
		"vec4(0.0, 0.0, 1.0, 0.0)", "vec4(0.0, 0.0, 0.0, 1.0)", 
		"vec4(0.333333, 0.333333, 0.333333, 0.0)"][m.roughness_texture_channel]
	c += "\tfloat roughness_tex = dot(texture(texture_roughness, base_uv), roughness_texture_channel);\n"
	c += "\tROUGHNESS = roughness_tex * roughness;\n"
	if m.normal_enabled:
		c += "\tNORMAL_MAP = texture(texture_normal, base_uv).rgb;\n"
		c += "\tNORMAL_MAP_DEPTH = normal_scale;\n"
	if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.shadow_to_opacity:
		c += "\tALPHA *= albedo.a * albedo_tex.a;\n"
	if scissor or hashed:


		c += "\tif (!IN_SHADOW_PASS && men_leaf_cut(SCREEN_UV, -VERTEX.z, FRAGCOORD.xy, 1.0) > 0.5) {\n"
		c += "\t\tALPHA = 0.0;\n\t}\n"
	if hashed:
		c += "\tALPHA_HASH_SCALE = alpha_hash_scale;\n"
	elif scissor:
		c += "\tALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;\n"
	if aa:
		c += "\tALPHA_ANTIALIASING_EDGE = alpha_antialiasing_edge;\n"
		c += "\tALPHA_TEXTURE_COORDINATE = UV * vec2(albedo_texture_size);\n"
	c += "}\n"
	return c


const _MASKS: = [Vector4(1, 0, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0, 1, 0), 
	Vector4(0, 0, 0, 1), Vector4(0.3333333, 0.3333333, 0.3333333, 0)]




static func copy_params(m: StandardMaterial3D, out: ShaderMaterial) -> void :
	out.set_shader_parameter(&"albedo", m.albedo_color)
	var tex: = m.albedo_texture
	if tex != null:
		out.set_shader_parameter(&"texture_albedo", tex)
		out.set_shader_parameter(&"albedo_texture_size", 
			Vector2i(tex.get_width(), tex.get_height()))
	out.set_shader_parameter(&"alpha_scissor_threshold", m.alpha_scissor_threshold)
	out.set_shader_parameter(&"alpha_hash_scale", m.alpha_hash_scale)
	out.set_shader_parameter(&"alpha_antialiasing_edge", m.alpha_antialiasing_edge)
	out.set_shader_parameter(&"point_size", m.point_size)
	out.set_shader_parameter(&"roughness", m.roughness)
	if m.metallic_texture != null:
		out.set_shader_parameter(&"texture_metallic", m.metallic_texture)
	out.set_shader_parameter(&"metallic_texture_channel", 
		_MASKS[m.metallic_texture_channel])
	if m.roughness_texture != null:
		out.set_shader_parameter(&"texture_roughness", m.roughness_texture)
	out.set_shader_parameter(&"specular", m.metallic_specular)
	out.set_shader_parameter(&"metallic", m.metallic)
	if m.normal_enabled:
		if m.normal_texture != null:
			out.set_shader_parameter(&"texture_normal", m.normal_texture)
		out.set_shader_parameter(&"normal_scale", m.normal_scale)
	out.set_shader_parameter(&"uv1_scale", m.uv1_scale)
	out.set_shader_parameter(&"uv1_offset", m.uv1_offset)
	out.set_shader_parameter(&"uv2_scale", m.uv2_scale)
	out.set_shader_parameter(&"uv2_offset", m.uv2_offset)
	out.render_priority = m.render_priority
	out.next_pass = m.next_pass




const LEAF_SHADER: = "res://shaders/leaf_fall.gdshader"
const LEAF_DRAW: = "res://shaders/leaf_card.gdshader"
const BIRD_SHADER: = "res://shaders/bird_flock.gdshader"
const BIRD_DRAW: = "res://shaders/bird.gdshader"


const LEAF_POOL: = 6
const LEAF_AMOUNT: = 640
const LEAF_LIFE: = 14.0
const BIRD_POOL: = 3
const BIRD_AMOUNT: = 40
const BIRD_LIFE: = 16.0

const LEAF_TREES: = 8


const LEAF_MIN: = 6


const ROOST_CELL: = 30.0

const ROOST_P: = 0.6

const FLUSH_P: = 0.85

const REGROW: = Vector2(150.0, 330.0)

const PERCHES: = 6




const BIRDS: = {
	&"rook": {"span": 0.92, "hz": 3.7, "spacing": 3.4, "speed": 11.5, 
		"n": Vector2i(6, 16), "col": Color(0.06, 0.06, 0.07), "wave": 0.15, 
		"alt": 12.5}, 
	&"jackdaw": {"span": 0.7, "hz": 4.7, "spacing": 2.6, "speed": 12.5, 
		"n": Vector2i(8, 24), "col": Color(0.15, 0.15, 0.16), "wave": 0.3, 
		"alt": 11.5}, 
	&"starling": {"span": 0.39, "hz": 9.5, "spacing": 1.15, "speed": 16.0, 
		"n": Vector2i(18, 40), "col": Color(0.1, 0.1, 0.09), "wave": 1.0, 
		"alt": 10.5}, 
	&"pigeon": {"span": 0.66, "hz": 6.4, "spacing": 1.9, "speed": 15.0, 
		"n": Vector2i(8, 22), "col": Color(0.44, 0.45, 0.48), "wave": 0.4, 
		"alt": 11.5}, 
	&"dove": {"span": 0.52, "hz": 7.0, "spacing": 1.7, "speed": 14.0, 
		"n": Vector2i(5, 14), "col": Color(0.58, 0.52, 0.45), "wave": 0.3, 
		"alt": 10.5}, 
}
const STYLE_BIRDS: = {
	MatchConfig.Style.SNOW: [&"rook", &"jackdaw", &"rook"], 
	MatchConfig.Style.GRASS: [&"starling", &"rook", &"jackdaw"], 
	MatchConfig.Style.DESERT: [&"pigeon", &"dove"], 
	MatchConfig.Style.PROTOTYPE: [&"pigeon"], 
}

var _props: TerrainProps = null
var _seed: = 0
var _style: = 0
var _farm: = false
var _villages: = false
var _leaf_fx: Array[GPUParticles3D] = []
var _leaf_mats: Array[ShaderMaterial] = []
var _leaf_used: = PackedFloat32Array()
var _bird_fx: Array[GPUParticles3D] = []
var _bird_mats: Array[ShaderMaterial] = []
var _bird_used: = PackedFloat32Array()

var _roost: = {}


var shaken: = 0
var trees_moved: = 0
var leaves_shed: = 0
var flocks: = 0
var last_flock: = {}
var last_leaves: = 0

static var _bird_mesh: ArrayMesh = null
static var _leaf_mesh: QuadMesh = null


func setup(props: TerrainProps, map_seed: int) -> void :
	_props = props
	_seed = map_seed
	_style = props.style
	var arena: Node = props.get("_arena")
	_farm = arena != null and bool(arena.get("is_farmland"))
	_villages = arena != null and bool(arena.get("is_villages"))
	if leaves_on:
		var sh: Shader = load(LEAF_SHADER)
		var draw: = ShaderMaterial.new()
		draw.shader = load(LEAF_DRAW)
		if _leaf_mesh == null:
			_leaf_mesh = QuadMesh.new()
			_leaf_mesh.size = Vector2.ONE
		for i in LEAF_POOL:
			var p: = _emitter(LEAF_AMOUNT, LEAF_LIFE, sh, draw, _leaf_mesh, false)
			p.name = "Leaves%d" % i
			_leaf_fx.append(p)
			_leaf_mats.append(p.process_material as ShaderMaterial)
		_leaf_used.resize(LEAF_POOL)
		_leaf_used.fill( - INF)
	if birds_on:
		var sh: Shader = load(BIRD_SHADER)
		var draw: = ShaderMaterial.new()
		draw.shader = load(BIRD_DRAW)
		for i in BIRD_POOL:
			var p: = _emitter(BIRD_AMOUNT, BIRD_LIFE, sh, draw, bird_mesh(), true)
			p.name = "Flock%d" % i
			_bird_fx.append(p)
			_bird_mats.append(p.process_material as ShaderMaterial)
		_bird_used.resize(BIRD_POOL)
		_bird_used.fill( - INF)
	_stage_read()















static var shown_from_start: bool = not SpeedSwitch.old("windshow")


func _emitter(amount: int, life: float, sh: Shader, draw: ShaderMaterial, 
		mesh: Mesh, shadow: bool) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.emitting = false
	p.local_coords = false


	p.fixed_fps = 0
	p.interpolate = false
	p.use_fixed_seed = true
	p.draw_order = GPUParticles3D.DRAW_ORDER_INDEX
	var pm: = ShaderMaterial.new()
	pm.shader = sh
	p.process_material = pm
	p.draw_pass_1 = mesh
	p.material_override = draw
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



	p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	p.visible = shown_from_start
	add_child(p)
	return p







func blast(at: Vector3, radius: float, _power: float) -> void :
	if radius <= 0.0 or _props == null:
		return
	var fell: = radius * TerrainProps.TREE_BLAST
	var reach: = fell * REACH
	var near: Array = _props.trees_near(at, reach)
	if near.is_empty():
		return


	var first: Dictionary = near[0]
	if not TunnelNet.same_storey(at, first.p):
		return
	shaken += 1
	trees_moved += near.size()
	claim(at, reach)
	for t: Dictionary in near:
		t["q"] = clampf((reach - float(t.d)) / maxf(reach - fell, 0.01), 0.0, 1.0)
	near.sort_custom( func(a: Dictionary, b: Dictionary) -> bool: return a.q > b.q)
	if leaves_on and not _leaf_fx.is_empty():
		_shed(at, near)
	if birds_on and not _bird_fx.is_empty():
		_flush(at, near)
	if _stage_every > 0.0:
		print("[treeblast] blast at (%.1f, %.1f) r=%.1f reach=%.1f: %d trees, %d leaves, flock %s" % [
			at.x, at.z, radius, reach, near.size(), last_leaves, 
			str(last_flock) if not last_flock.is_empty() else "none"])
	elif _log and shaken % 10 == 1:



		print("[treeblast]%s %s" % ["" if Net.role == Net.Role.OFF else (" host"
			if Net.role == Net.Role.HOST else " joiner"), summary()])


func _group(id: StringName) -> StringName:
	return GROUP.get(id, &"broad")



func _look(id: StringName) -> Array[Color]:
	var g: = _group(id)
	var key: = &""
	if _style == MatchConfig.Style.SNOW:
		key = &"dead_snow" if g == &"dead" else (&"conifer_snow" if g == &"conifer" else &"broad_snow")
	elif _farm and g == &"broad":
		key = &"broad_farm"
	elif g == &"palm" and _villages:
		key = &"palm_village"
	if not key.is_empty():
		var pair: Array = LOOK[key]
		return [(pair[0] as Color).srgb_to_linear(), (pair[1] as Color).srgb_to_linear()]
	var tint: Color = TerrainProps.PLANT_TINT.get(_style, Color.WHITE)
	var leaf: Color = (LEAF.get(id, LEAF[&"dead_tree"]) as Color).srgb_to_linear()
	var a: = Color(leaf.r * tint.r, leaf.g * tint.g, leaf.b * tint.b)
	var dry: Color = (PALM_DRY if g == &"palm" else DRY).srgb_to_linear()
	dry = Color(dry.r * tint.r, dry.g * tint.g, dry.b * tint.b)
	return [a, a.lerp(dry, 0.6 if g == &"palm" else DRY_SHARE)]



func _shed(at: Vector3, near: Array) -> void :
	last_leaves = 0
	var snowy: = _style == MatchConfig.Style.SNOW
	var trees: = PackedVector4Array()
	var crowns: = PackedVector4Array()
	var col_a: = PackedVector4Array()
	var col_b: = PackedVector4Array()
	var shares: Array[float] = []
	var total: = 0.0
	var snow: = 0.0
	for t: Dictionary in near:
		if trees.size() >= LEAF_TREES:
			break
		var q: float = t.q
		if q <= 0.0:
			break
		var id: StringName = t.id
		var g: = _group(id)
		var h: float = t.h
		var n: float = float((SHED_SNOW if snowy else SHED)[g]) * pow(q, 1.2)\
		* clampf(h / 10.0, 0.4, 1.6)
		if snowy:
			n /= 1.0 - float(SNOW_SHARE[g])
		var p: Vector3 = t.p
		trees.append(Vector4(p.x, p.y, p.z, h))
		crowns.append(Vector4(float(CROWN_MID[g]), float(t.crown), 0.0, q))
		var look: = _look(id)
		var ca: Color = look[0]
		var cb: Color = look[1]
		col_a.append(Vector4(ca.r, ca.g, ca.b, 1.0))
		col_b.append(Vector4(cb.r, cb.g, cb.b, 1.0))
		shares.append(n)
		total += n
		if snowy:
			snow += n * float(SNOW_SHARE[g])
	if total < LEAF_MIN or trees.is_empty():
		return
	var count: = mini(int(total), LEAF_AMOUNT)
	var run: = 0.0
	for i in shares.size():
		run += shares[i] / total
		var c: = crowns[i]
		crowns[i] = Vector4(c.x, c.y, run, c.w)
	while trees.size() < LEAF_TREES:
		trees.append(Vector4.ZERO)
		crowns.append(Vector4(0.5, 1.0, 1.0, 0.0))
		col_a.append(Vector4.ZERO)
		col_b.append(Vector4.ZERO)
	var k: = _pick(_leaf_used, LEAF_LIFE)
	var p: = _leaf_fx[k]
	var m: = _leaf_mats[k]
	m.set_shader_parameter(&"trees", trees)
	m.set_shader_parameter(&"crowns", crowns)
	m.set_shader_parameter(&"col_a", col_a)
	m.set_shader_parameter(&"col_b", col_b)
	m.set_shader_parameter(&"tree_n", mini(shares.size(), LEAF_TREES))
	m.set_shader_parameter(&"count", count)
	m.set_shader_parameter(&"blast", at)
	var w: = Weather.dir() * (0.5 + 2.4 * Weather.strength)
	m.set_shader_parameter(&"wind", Vector3(w.x, 0.0, w.y))
	m.set_shader_parameter(&"snow", snow / total if snowy else 0.0)
	var reach: = float(near[0].d) + 1.0
	for t: Dictionary in near:
		reach = maxf(reach, float(t.d))
	var r: = reach + 50.0
	_place(p, Vector3(at.x, float(near[0].p.y), at.z))
	p.visibility_aabb = AABB(Vector3( - r, -6.0, - r), Vector3(r * 2.0, 44.0, r * 2.0))
	p.seed = _die(at, 1) & 2147483647
	p.visible = true
	p.restart()
	_leaf_used[k] = now()
	leaves_shed += count
	last_leaves = count







func shed_hull(at: Vector3, centre: Vector3, top: float, radius: float, q: float, 
		count: int, ca: Color, cb: Color) -> void :
	if not leaves_on or _leaf_fx.is_empty() or count <= 0:
		return
	var trees: = PackedVector4Array()
	var crowns: = PackedVector4Array()
	var col_a: = PackedVector4Array()
	var col_b: = PackedVector4Array()

	var h: = maxf(top, 0.5)
	trees.append(Vector4(centre.x, centre.y, centre.z, h))
	crowns.append(Vector4(0.78, radius, 1.0, clampf(q, 0.0, 1.0)))
	col_a.append(Vector4(ca.r, ca.g, ca.b, 1.0))
	col_b.append(Vector4(cb.r, cb.g, cb.b, 1.0))
	while trees.size() < LEAF_TREES:
		trees.append(Vector4.ZERO)
		crowns.append(Vector4(0.5, 1.0, 1.0, 0.0))
		col_a.append(Vector4.ZERO)
		col_b.append(Vector4.ZERO)
	var k: = _pick(_leaf_used, LEAF_LIFE)
	var p: = _leaf_fx[k]
	var m: = _leaf_mats[k]
	m.set_shader_parameter(&"trees", trees)
	m.set_shader_parameter(&"crowns", crowns)
	m.set_shader_parameter(&"col_a", col_a)
	m.set_shader_parameter(&"col_b", col_b)
	m.set_shader_parameter(&"tree_n", 1)
	m.set_shader_parameter(&"count", mini(count, LEAF_AMOUNT))
	m.set_shader_parameter(&"blast", at)
	var w: = Weather.dir() * (0.5 + 2.4 * Weather.strength)
	m.set_shader_parameter(&"wind", Vector3(w.x, 0.0, w.y))
	m.set_shader_parameter(&"snow", 0.0)
	var r: = radius + 40.0
	_place(p, centre)
	p.visibility_aabb = AABB(Vector3( - r, -6.0, - r), Vector3(r * 2.0, 30.0, r * 2.0))
	p.seed = _die(at, 3) & 2147483647
	p.visible = true
	p.restart()
	_leaf_used[k] = now()
	leaves_shed += count




func _place(p: GPUParticles3D, at: Vector3) -> void :
	if p.is_inside_tree():
		p.global_position = at
	else:
		p.position = at



func _pick(used: PackedFloat32Array, life: float) -> int:
	var t: = now()
	var best: = 0
	var oldest: = INF
	for i in used.size():
		if t - used[i] > life + 0.5:
			return i
		if used[i] < oldest:
			oldest = used[i]
			best = i
	return best






func _flush(at: Vector3, near: Array) -> void :
	last_flock = {}
	var t: = now()



	var seen: = {}
	var ready: Array[Vector2i] = []
	for tr: Dictionary in near:
		var q: float = tr.q
		if q < 0.05:
			break
		var p: Vector3 = tr.p
		var cell: = Vector2i(floori(p.x / ROOST_CELL), floori(p.z / ROOST_CELL))
		if seen.has(cell):
			continue
		seen[cell] = true
		if t >= _roost_time(cell):
			ready.append(cell)
	if ready.is_empty():
		return
	var first: = ready[0]
	var dice: = _cell_die(first, 11 + int(float(_roost.get(first, 0.0)) * 10.0) % 997)


	for cell in ready:
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var nb: = cell + Vector2i(dx, dz)
				var back: = t + lerpf(REGROW.x, REGROW.y, _cell_die(nb, 23))
				_roost[nb] = maxf(float(_roost.get(nb, 0.0)), back)
	if dice >= FLUSH_P:
		return
	_launch(at, first, near, ready.size())




func _roost_time(cell: Vector2i) -> float:
	if _roost.has(cell):
		return float(_roost[cell])
	var there: = _cell_die(cell, 1) < ROOST_P
	var back: = 0.0 if there else now() + lerpf(120.0, 420.0, _cell_die(cell, 2))
	_roost[cell] = back
	return back


func _cell_die(cell: Vector2i, salt: int) -> float:
	var h: = hash([_seed, cell.x, cell.y, salt])
	return float(h & 16777215) / 16777216.0


func _die(at: Vector3, salt: int) -> int:
	return hash([_seed, int(roundf(at.x * 4.0)), int(roundf(at.z * 4.0)), salt])


func _launch(at: Vector3, cell: Vector2i, near: Array, roosts: = 1) -> void :
	var perches: = PackedVector4Array()
	var mid: = Vector3.ZERO
	var ground: = 0.0
	for tr: Dictionary in near:
		var p: Vector3 = tr.p
		if Vector2i(floori(p.x / ROOST_CELL), floori(p.z / ROOST_CELL)) != cell:
			continue
		var h: float = tr.h
		var cy: = p.y + h * float(CROWN_MID[_group(tr.id)])
		perches.append(Vector4(p.x, cy, p.z, maxf(float(tr.crown), 1.0)))
		mid += Vector3(p.x, cy, p.z)
		ground += p.y
		if perches.size() >= PERCHES:
			break
	if perches.is_empty():
		return
	var n: = perches.size()
	mid /= float(n)
	ground /= float(n)
	while perches.size() < PERCHES:
		perches.append(perches[0])
	var kinds: Array = STYLE_BIRDS.get(_style, [&"pigeon"])
	var kind: StringName = kinds[int(_cell_die(cell, 31) * kinds.size()) % kinds.size()]
	var b: Dictionary = BIRDS[kind]
	var rng: = RandomNumberGenerator.new()
	rng.seed = _die(at, 77)
	var span_n: Vector2i = b.n
	var count: = mini(rng.randi_range(span_n.x, span_n.y)
		* (1 + (roosts - 1) / 2), BIRD_AMOUNT)
	var away: = Vector2(mid.x - at.x, mid.z - at.z)
	var heading: = away.angle() if away.length() > 0.5 else rng.randf() * TAU
	heading += rng.randf_range(-0.6, 0.6)
	var col: Color = (b.col as Color).srgb_to_linear()
	var alt: = minf(float(b.alt) + rng.randf_range(-1.5, 2.5), 16.0)
	var k: = _pick(_bird_used, BIRD_LIFE)
	var p: = _bird_fx[k]
	var m: = _bird_mats[k]
	m.set_shader_parameter(&"perches", perches)
	m.set_shader_parameter(&"perch_n", n)
	m.set_shader_parameter(&"count", count)
	m.set_shader_parameter(&"blast", at)
	m.set_shader_parameter(&"origin", mid)
	m.set_shader_parameter(&"ground_y", ground)
	m.set_shader_parameter(&"heading", heading)
	m.set_shader_parameter(&"curve", rng.randf_range(-0.012, 0.012))
	m.set_shader_parameter(&"cruise", float(b.speed) * rng.randf_range(0.9, 1.1))
	m.set_shader_parameter(&"altitude", alt)
	m.set_shader_parameter(&"spacing", float(b.spacing))
	m.set_shader_parameter(&"span", float(b.span))
	m.set_shader_parameter(&"flap_hz", float(b.hz))
	m.set_shader_parameter(&"plumage", Vector3(col.r, col.g, col.b))
	m.set_shader_parameter(&"wave", float(b.wave))
	_place(p, mid)
	p.visibility_aabb = AABB(Vector3(-270.0, -20.0, -270.0), Vector3(540.0, 80.0, 540.0))
	p.seed = _die(at, 5) & 2147483647
	p.visible = true
	p.restart()
	_bird_used[k] = now()
	flocks += 1
	last_flock = {"kind": kind, "count": count, "from": mid, "trees": n}















const WIDE_BAND: = 55.0
const WIDE_SECTORS: = 8

const WIDE_FLOCKS_A_BAND: = 3
const WIDE_FLOCKS: = 30
const WIDE_LEAVES: = 10

const WIDE_LEAF_TREES: = 8

var _wide_bands: Array = []
var _wide_at: = Vector3.ZERO
var _wleaf_fx: Array[GPUParticles3D] = []
var _wleaf_mats: Array[ShaderMaterial] = []
var _wleaf_used: = PackedFloat32Array()
var _wbird_fx: Array[GPUParticles3D] = []
var _wbird_mats: Array[ShaderMaterial] = []
var _wbird_used: = PackedFloat32Array()

var wide_flocks: = 0
var wide_birds: = 0
var wide_leaves: = 0




func prepare_wide() -> void :
	if leaves_on and _wleaf_fx.is_empty():
		var sh: Shader = load(LEAF_SHADER)
		var draw: = ShaderMaterial.new()
		draw.shader = load(LEAF_DRAW)
		if _leaf_mesh == null:
			_leaf_mesh = QuadMesh.new()
			_leaf_mesh.size = Vector2.ONE
		for i in WIDE_LEAVES:
			var p: = _emitter(LEAF_AMOUNT, LEAF_LIFE, sh, draw, _leaf_mesh, false)
			p.name = "WideLeaves%d" % i
			_wleaf_fx.append(p)
			var m: = p.process_material as ShaderMaterial

			m.set_shader_parameter(&"shock_slow", 0.0)
			_wleaf_mats.append(m)
		_wleaf_used.resize(WIDE_LEAVES)
		_wleaf_used.fill( - INF)
	if birds_on and _wbird_fx.is_empty():
		var sh: Shader = load(BIRD_SHADER)
		var draw: = ShaderMaterial.new()
		draw.shader = load(BIRD_DRAW)
		for i in WIDE_FLOCKS:
			var p: = _emitter(BIRD_AMOUNT, BIRD_LIFE, sh, draw, bird_mesh(), true)
			p.name = "WideFlock%d" % i
			_wbird_fx.append(p)
			var m: = p.process_material as ShaderMaterial
			m.set_shader_parameter(&"shock_slow", 0.0)
			_wbird_mats.append(m)
		_wbird_used.resize(WIDE_FLOCKS)
		_wbird_used.fill( - INF)







func blast_wide(at: Vector3, radius: float, slow: float, lead: float) -> int:
	_wide_bands.clear()
	wide_flocks = 0
	wide_birds = 0
	wide_leaves = 0
	if radius <= 0.0 or _props == null:
		return 0
	var fell: = radius * TerrainProps.TREE_BLAST
	var reach: = fell * REACH
	var near: Array = _props.trees_near(at, reach)
	if near.is_empty():
		return 0
	var first: Dictionary = near[0]
	if not TunnelNet.same_storey(at, first.p):
		return 0
	shaken += 1
	trees_moved += near.size()
	claim(at, reach, slow, lead)
	_wide_at = at

	for t: Dictionary in near:
		var d: float = t.d
		t["q"] = clampf((reach - d) / maxf(reach - fell, 0.01), 0.0, 1.0)
		var k: = int(d / WIDE_BAND)
		while _wide_bands.size() <= k:
			_wide_bands.append([])
		(_wide_bands[k] as Array).append(t)
	return near.size()



func wide_count() -> int:
	return _wide_bands.size()





func wide_band(k: int) -> void :
	if k < 0 or k >= _wide_bands.size():
		return
	var band: Array = _wide_bands[k]
	if band.is_empty():
		return
	if birds_on and not _wbird_fx.is_empty():
		_flush_band(k, band)
	if leaves_on and not _wleaf_fx.is_empty():
		_shed_band(k, band)


func _flush_band(k: int, band: Array) -> void :
	var t: = now()

	var cells: = {}
	var sectors: Array = []
	sectors.resize(WIDE_SECTORS)
	for i in WIDE_SECTORS:
		sectors[i] = []
	for tr: Dictionary in band:
		var p: Vector3 = tr.p
		var cell: = Vector2i(floori(p.x / ROOST_CELL), floori(p.z / ROOST_CELL))
		if cells.has(cell):
			continue
		cells[cell] = true
		if t < _roost_time(cell):
			continue
		var a: = atan2(p.z - _wide_at.z, p.x - _wide_at.x)
		var sec: = posmod(int(floor((a + PI) / TAU * float(WIDE_SECTORS))), WIDE_SECTORS)
		(sectors[sec] as Array).append(cell)

	for cell: Vector2i in cells:
		if t >= _roost_time(cell):
			_roost[cell] = t + lerpf(REGROW.x, REGROW.y, _cell_die(cell, 23))
	var order: Array = []
	for i in WIDE_SECTORS:
		if not (sectors[i] as Array).is_empty():
			order.append(i)
	order.sort_custom( func(a: int, b: int) -> bool: return (sectors[a] as Array).size() > (sectors[b] as Array).size())
	for n in mini(order.size(), WIDE_FLOCKS_A_BAND):
		var sec_cells: Array = sectors[order[n]]
		var want: = {}
		for c: Vector2i in sec_cells:
			want[c] = true
		_launch_wide(band, want, k * WIDE_SECTORS + int(order[n]))




func _launch_wide(band: Array, want: Dictionary, salt: int) -> void :
	var perches: = PackedVector4Array()
	var mid: = Vector3.ZERO
	var ground: = 0.0
	for tr: Dictionary in band:
		var p: Vector3 = tr.p
		if not want.has(Vector2i(floori(p.x / ROOST_CELL), floori(p.z / ROOST_CELL))):
			continue
		var h: float = tr.h
		var cy: = p.y + h * float(CROWN_MID[_group(tr.id)])
		perches.append(Vector4(p.x, cy, p.z, maxf(float(tr.crown), 1.0)))
		mid += Vector3(p.x, cy, p.z)
		ground += p.y
		if perches.size() >= PERCHES:
			break
	if perches.is_empty():
		return
	var n: = perches.size()
	mid /= float(n)
	ground /= float(n)
	while perches.size() < PERCHES:
		perches.append(perches[0])
	var first: Vector2i = want.keys()[0]
	var kinds: Array = STYLE_BIRDS.get(_style, [&"pigeon"])
	var kind: StringName = kinds[int(_cell_die(first, 31) * kinds.size()) % kinds.size()]
	var b: Dictionary = BIRDS[kind]
	var rng: = RandomNumberGenerator.new()
	rng.seed = _die(_wide_at, 900 + salt)
	var span_n: Vector2i = b.n
	var roosts: = want.size()
	var count: = mini(rng.randi_range(span_n.x, span_n.y) * (1 + (roosts - 1) / 2), BIRD_AMOUNT)
	var away: = Vector2(mid.x - _wide_at.x, mid.z - _wide_at.z)
	var heading: = away.angle() if away.length() > 0.5 else rng.randf() * TAU
	heading += rng.randf_range(-0.45, 0.45)
	var col: Color = (b.col as Color).srgb_to_linear()
	var alt: = minf(float(b.alt) + rng.randf_range(-1.5, 2.5), 16.0)
	var k: = _pick(_wbird_used, BIRD_LIFE)
	var p: = _wbird_fx[k]
	var m: = _wbird_mats[k]
	m.set_shader_parameter(&"perches", perches)
	m.set_shader_parameter(&"perch_n", n)
	m.set_shader_parameter(&"count", count)
	m.set_shader_parameter(&"blast", _wide_at)
	m.set_shader_parameter(&"origin", mid)
	m.set_shader_parameter(&"ground_y", ground)
	m.set_shader_parameter(&"heading", heading)
	m.set_shader_parameter(&"curve", rng.randf_range(-0.008, 0.008))

	m.set_shader_parameter(&"cruise", float(b.speed) * rng.randf_range(1.05, 1.25))
	m.set_shader_parameter(&"altitude", alt)
	m.set_shader_parameter(&"spacing", float(b.spacing))
	m.set_shader_parameter(&"span", float(b.span))
	m.set_shader_parameter(&"flap_hz", float(b.hz))
	m.set_shader_parameter(&"plumage", Vector3(col.r, col.g, col.b))
	m.set_shader_parameter(&"wave", float(b.wave))
	_place(p, mid)
	p.visibility_aabb = AABB(Vector3(-270.0, -20.0, -270.0), Vector3(540.0, 80.0, 540.0))
	p.seed = _die(_wide_at, 1000 + salt) & 2147483647
	p.visible = true
	p.restart()
	_wbird_used[k] = now()
	_hide_after(p, true, k, BIRD_LIFE)
	flocks += 1
	wide_flocks += 1
	wide_birds += count
	last_flock = {"kind": kind, "count": count, "from": mid, "trees": n}







func _hide_after(p: GPUParticles3D, birds: bool, k: int, life: float) -> void :
	if not is_inside_tree():
		return
	var at: float = (_wbird_used if birds else _wleaf_used)[k]
	get_tree().create_timer(life + 0.5, false).timeout.connect( func() -> void :
		var used: PackedFloat32Array = _wbird_used if birds else _wleaf_used
		if is_instance_valid(p) and k < used.size() and used[k] == at and not shown_from_start:
			p.visible = false)




func _shed_band(k: int, band: Array) -> void :
	var snowy: = _style == MatchConfig.Style.SNOW
	var trees: = PackedVector4Array()
	var crowns: = PackedVector4Array()
	var col_a: = PackedVector4Array()
	var col_b: = PackedVector4Array()
	var shares: Array[float] = []
	var total: = 0.0
	var snow: = 0.0
	var step: = maxi(band.size() / WIDE_LEAF_TREES, 1)
	var i: = (k * 7) % step
	while i < band.size() and trees.size() < WIDE_LEAF_TREES:
		var t: Dictionary = band[i]
		i += step
		var q: float = t.q
		if q <= 0.0:
			continue
		var id: StringName = t.id
		var g: = _group(id)
		var h: float = t.h
		var n: float = float((SHED_SNOW if snowy else SHED)[g]) * pow(q, 1.2)\
		* clampf(h / 10.0, 0.4, 1.6)
		if snowy:
			n /= 1.0 - float(SNOW_SHARE[g])
		var p: Vector3 = t.p
		trees.append(Vector4(p.x, p.y, p.z, h))
		crowns.append(Vector4(float(CROWN_MID[g]), float(t.crown), 0.0, q))
		var look: = _look(id)
		var ca: Color = look[0]
		var cb: Color = look[1]
		col_a.append(Vector4(ca.r, ca.g, ca.b, 1.0))
		col_b.append(Vector4(cb.r, cb.g, cb.b, 1.0))
		shares.append(n)
		total += n
		if snowy:
			snow += n * float(SNOW_SHARE[g])
	if total < LEAF_MIN or trees.is_empty():
		return
	var count: = mini(int(total), LEAF_AMOUNT)
	var run: = 0.0
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	for j in shares.size():
		run += shares[j] / total
		var c: = crowns[j]
		crowns[j] = Vector4(c.x, c.y, run, c.w)
		var tp: = Vector3(trees[j].x, trees[j].y, trees[j].z)
		lo = lo.min(tp)
		hi = hi.max(tp)
	while trees.size() < LEAF_TREES:
		trees.append(Vector4.ZERO)
		crowns.append(Vector4(0.5, 1.0, 1.0, 0.0))
		col_a.append(Vector4.ZERO)
		col_b.append(Vector4.ZERO)
	var e: = _pick(_wleaf_used, LEAF_LIFE)
	var p: = _wleaf_fx[e]
	var m: = _wleaf_mats[e]
	m.set_shader_parameter(&"trees", trees)
	m.set_shader_parameter(&"crowns", crowns)
	m.set_shader_parameter(&"col_a", col_a)
	m.set_shader_parameter(&"col_b", col_b)
	m.set_shader_parameter(&"tree_n", mini(shares.size(), LEAF_TREES))
	m.set_shader_parameter(&"count", count)
	m.set_shader_parameter(&"blast", _wide_at)
	var w: = Weather.dir() * (0.5 + 2.4 * Weather.strength)
	m.set_shader_parameter(&"wind", Vector3(w.x, 0.0, w.y))
	m.set_shader_parameter(&"snow", snow / total if snowy else 0.0)

	var mid: = (lo + hi) * 0.5
	var half: = (hi - lo) * 0.5 + Vector3(40.0, 0.0, 40.0)
	_place(p, mid)
	p.visibility_aabb = AABB(Vector3( - half.x, -6.0, - half.z), Vector3(half.x * 2.0, 44.0, half.z * 2.0))
	p.seed = _die(_wide_at, 2000 + k) & 2147483647
	p.visible = true
	p.restart()
	_wleaf_used[e] = now()
	_hide_after(p, false, e, LEAF_LIFE)
	leaves_shed += count
	wide_leaves += count





static func bird_mesh() -> ArrayMesh:
	if _bird_mesh != null:
		return _bird_mesh
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rings: = [
		[0.28, 0.0, 0.0, 0.0], 
		[0.2, 0.034, 0.03, 0.012], 
		[0.12, 0.03, 0.028, 0.008], 
		[0.03, 0.058, 0.052, 0.0], 
		[-0.08, 0.05, 0.044, 0.004], 
		[-0.14, 0.024, 0.018, 0.008], 
	]
	var pts: Array = []
	for r: Array in rings:
		var z: float = r[0]
		var w: float = r[1] * 0.5
		var h: float = r[2] * 0.5
		var y0: float = r[3]
		pts.append([Vector3(w, y0, z), Vector3(0.0, y0 + h, z), 
			Vector3( - w, y0, z), Vector3(0.0, y0 - h, z)])
	for i in pts.size() - 1:
		var a: Array = pts[i]
		var b: Array = pts[i + 1]
		for j in 4:
			var j2: = (j + 1) % 4

			if not (b[j] as Vector3).is_equal_approx(b[j2]):
				_tri(st, a[j], b[j], b[j2], 0.0)
			if not (a[j] as Vector3).is_equal_approx(a[j2]):
				_tri(st, a[j], b[j2], a[j2], 0.0)

	var tail: = [Vector3(0.012, 0.012, -0.13), Vector3(-0.012, 0.012, -0.13), 
		Vector3(-0.06, 0.006, -0.31), Vector3(0.06, 0.006, -0.31)]
	_tri(st, tail[0], tail[1], tail[2], 0.0)
	_tri(st, tail[0], tail[2], tail[3], 0.0)

	for side: float in [1.0, -1.0]:
		var s0: = Vector3(0.031 * side, 0.012, 0.075)
		var s1: = Vector3(0.031 * side, 0.012, -0.055)
		var w0: = Vector3(0.24 * side, 0.01, 0.078)
		var w1: = Vector3(0.24 * side, 0.01, -0.085)
		var t0: = Vector3(0.47 * side, 0.004, 0.012)
		var t1: = Vector3(0.5 * side, 0.004, -0.055)
		_quad(st, s0, w0, w1, s1)
		_quad(st, w0, t0, t1, w1)
	st.generate_normals()
	_bird_mesh = st.commit()
	return _bird_mesh


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, wing: float) -> void :
	st.set_smooth_group(-1)
	for v: Vector3 in [a, b, c]:
		st.set_uv(Vector2(wing, 0.0))
		st.add_vertex(v)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void :


	_tri(st, a, b, c, 1.0)
	_tri(st, a, c, d, 1.0)











var _stage_every: = 0.0
var _stage_kind: = ExplosionFX.Kind.SHELL
var _stage_max: = 0
var _stage_n: = 0
var _stage_t: = 3.0
var _stage_at: = Vector3.INF
var _stage_stand: = Vector3.INF
var _stage_quiet: = false
var _log: = false


func _stage_read() -> void :
	_log = UserArgs.args.has("--log")
	for a: String in UserArgs.args:
		if not a.begins_with("--treeblasttest"):
			continue
		var v: = a.substr(16).split(",") if a.length() > 16 else PackedStringArray()
		_stage_every = float(v[1]) if v.size() > 1 else 5.0
		_stage_max = int(v[2]) if v.size() > 2 else 0
		var kinds: = {"grenade": ExplosionFX.Kind.GRENADE, 
			"rocket": ExplosionFX.Kind.ROCKET, "shell": ExplosionFX.Kind.SHELL, 
			"bomb": ExplosionFX.Kind.BOMB, "heavy": ExplosionFX.Kind.HEAVY_ARTILLERY, 
			"airbomb": ExplosionFX.Kind.AIR_BOMB}
		if v.size() > 0 and kinds.has(v[0]):
			_stage_kind = kinds[v[0]]
		elif v.size() > 0 and v[0] == "quiet":
			_stage_quiet = true
		elif v.size() > 0 and not v[0].is_empty():
			_stage_kind = ExplosionFX.Kind.SHELL
	for a: String in UserArgs.args:
		if a.begins_with("--at="):
			var xz: = a.substr(5).split(",")
			if xz.size() >= 2:
				_stage_at = Vector3(float(xz[0]), 0.0, float(xz[1]))
	set_process(_stage_every > 0.0)


func _process(delta: float) -> void :
	if _stage_every <= 0.0 or Net.puppet():
		set_process(false)
		return






	if clock_pin < 0.0:
		clock_pin = Time.get_ticks_msec() * 0.001
	clock_pin += delta
	RenderingServer.global_shader_parameter_set(&"veh_clock", clock_pin)
	var game: = _props.get_parent().get_parent() if _props.get_parent() != null else null
	if game == null or not game.has_method(&"on_explosion"):
		return
	_stage_t -= delta
	if _stage_t > 0.0:
		return
	if _stage_max > 0 and _stage_n >= _stage_max:
		return
	_stage_t = _stage_every
	if _stage_stand == Vector3.INF:
		var look: Vector3 = _stage_at
		if look == Vector3.INF and game.has_method(&"camera_focus"):
			look = game.call(&"camera_focus")
		_stage_stand = _props.stand_near(look if look != Vector3.INF else Vector3.ZERO)
		if _stage_stand == Vector3.INF:
			print("[treeblast] test: no trees on this map")
			set_process(false)
			return
		var pivot = game.get("_cam_pivot")
		if pivot is Node3D:
			(pivot as Node3D).position = Vector3(_stage_stand.x, 0.0, _stage_stand.z)
		print("[treeblast] test: the stand at (%.1f, %.1f); --at=%.0f,%.0f frames it" % [
			_stage_stand.x, _stage_stand.z, _stage_stand.x, _stage_stand.z])
		_stage_t = 1.5
		return


	var preset: Variant = game.get("_explosion_preset")
	var r: = 3.0
	if preset != null:
		r = float(preset.call(&"breach_radius", _stage_kind))\
		* float(preset.call(&"tier_size", _stage_kind))
	var off: = r * TerrainProps.TREE_BLAST * 1.25 + 1.5
	var ang: = float(_stage_n) * 2.39 + 0.6
	var at: = _stage_stand + Vector3(cos(ang), 0.0, sin(ang)) * (off + 4.0)
	at.y = _stage_stand.y
	_stage_n += 1
	if _stage_quiet:
		blast(at, r, 6.0)
		return
	game.call(&"on_explosion", at, 1, Vector3.UP, 1.0, _stage_kind)



func summary() -> String:
	return "tree blast -- %d blasts shook %d trees, %d leaves, %d flocks" % [
		shaken, trees_moved, leaves_shed, flocks]
