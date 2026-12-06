class_name SnowCap
extends RefCounted






















const SHADER: = "res://shaders/snow_cap.gdshader"



static var mats: Array[ShaderMaterial] = []

static var _shader: Shader = null



static var _shader_two: Shader = null
static var _by_src: = {}




static func reset() -> void :
	_by_src.clear()
	mats.clear()





static func release() -> void :
	reset()
	_shader = null
	_shader_two = null







static func apply(n: Node, winter: = true) -> void :
	if not winter or n == null:
		return
	if _shader == null:
		_shader = load(SHADER)
	if _shader == null:
		return
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		var mi: = c as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():


			var src: = mi.get_active_material(i) as BaseMaterial3D
			mi.set_surface_override_material(i, _mat(src))




static func _two_sided() -> Shader:
	if _shader_two != null:
		return _shader_two
	var code: = _shader.code
	const CULL: = "render_mode cull_back,"
	const NRM: = "vec3 n = normalize(world_nrm);"
	if code.count(CULL) != 1 or code.count(NRM) != 1:
		push_error("SnowCap: snow_cap.gdshader no longer has the lines its two-sided copy is made from")
		_shader_two = _shader
		return _shader_two
	code = code.replace(CULL, "render_mode cull_disabled,")
	code = code.replace(NRM, NRM + "\n\tif (!FRONT_FACING) {\n\t\tn = -n;\n\t}")
	_shader_two = Shader.new()
	_shader_two.code = code
	return _shader_two








static func _mat(src: BaseMaterial3D) -> ShaderMaterial:
	var key: = src.get_instance_id() if src != null else 0
	var have: ShaderMaterial = _by_src.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = _shader
	if src != null and src.cull_mode == BaseMaterial3D.CULL_DISABLED and not FaceFix.old:
		m.shader = _two_sided()
	if src != null:
		var tex: = src.albedo_texture
		if tex != null:
			m.set_shader_parameter("tex", tex)
		m.set_shader_parameter("has_tex", 1.0 if tex != null else 0.0)
		m.set_shader_parameter("base_col", src.albedo_color)



		m.set_shader_parameter("vc_srgb", 1.0 if (src.vertex_color_use_as_albedo
			and src.vertex_color_is_srgb) else 0.0)



		m.set_shader_parameter("rough", maxf(src.roughness, 0.78))
		m.set_shader_parameter("metal", minf(src.metallic, 0.12))
		var cut: = src.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.set_shader_parameter("alpha_cut", 
			src.alpha_scissor_threshold if cut else 0.0)
	else:
		m.set_shader_parameter("has_tex", 0.0)
	_by_src[key] = m
	mats.append(m)
	return m
