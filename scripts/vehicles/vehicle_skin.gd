class_name VehicleSkin
extends RefCounted





















































const STYLE_AMOUNT: = [0.3, 0.78, 0.34, 0.66]
const STYLE_KIND: = [3, 1, 3, 2]
const STYLE_TINT: = [Color(0.46, 0.41, 0.32), Color(0.71, 0.62, 0.46), 
	Color(0.44, 0.4, 0.3), Color(0.82, 0.85, 0.9)]





const COAT_AMOUNT: = [1.0, 0.95, 0.9, 0.85, 0.85, 0.95, 0.0, 1.0, 0.95, 0.95, 0.9, 0.55, 
	1.0, 0.95, 1.0, 0.0, 0.0, 0.95, 1.0, 0.95, 0.95, 0.9, 0.9, 0.9, 1.0, 0.9, 0.8, 1.0, 0.85]






const SHAKE_FIRE: = 0.38
const SHAKE_HIT: = 0.85







const RECOVER: = 0.006





const SHAKE_V: = 14.0




const SHAKE_JOLT: = 0.3

static var enabled: = not UserArgs.args.has("--noskin")
static var coat_on: = not UserArgs.args.has("--nocoat")












static var camo_on: = not UserArgs.args.has("--novehcamo")

const CAMO_STYLE: = [0, 0, 1, 0]


const NOT_PAINT: = ["glass", "rubber", "tyre", "tire", "wheel", "lamp", "light", 
	"mirror", "black", "plastic", "bolt", "chrome", "silver", "jack", "foot", "wood", 
	"radar_mesh", "radar_frame", "hold", "crate", "metal", "missile", "translucent", 
	"szyby"]







const PAINT_ONLY: = {Vehicle.Kind.TECHNICAL: ["toyota_destroy"], Vehicle.Kind.APACHE: [], 
	Vehicle.Kind.BLACKHAWK: [], Vehicle.Kind.EXCAVATOR: [], 

	Vehicle.Kind.SCUD: []}


const CAMO_SCHEME: = [1, 2, 3]

static var _shader: Shader = null


static var _cache: = {}
static var _style: = -1






static func set_style(style: int) -> void :
	_style = style
	for key in _cache:
		var e: Array = _cache[key]
		_apply_style(e[0], e[1], float(e[3]) if e.size() > 3 else -1.0, float(e[4]) if e.size() > 4 else 1.0, 
			float(e[5]) if e.size() > 5 else 1.0)




static func _apply_style(m: ShaderMaterial, kind: int, unit: = -1.0, share: = 1.0, film: = 1.0) -> void :
	var amount: = 0.0
	var ck: = 0
	var tint: = Color.WHITE
	if coat_on and _style >= 0 and _style < STYLE_AMOUNT.size():
		amount = STYLE_AMOUNT[_style] * COAT_AMOUNT[kind] * (share if STYLE_KIND[_style] == 2 else film)
		ck = STYLE_KIND[_style] if amount > 0.0 else 0
		tint = STYLE_TINT[_style]
	m.set_shader_parameter(&"coat_kind", ck)
	m.set_shader_parameter(&"coat_amount", amount)
	m.set_shader_parameter(&"coat_tint", tint)
	m.set_shader_parameter(&"coat_unit", unit if unit > 0.0 else float(Vehicle.MODEL_SCALE[kind]))
	m.set_shader_parameter(&"camo_style", camo_style())





static func camo_style() -> int:
	if not camo_on or Autumn.plain_kit() or _style < 0 or _style >= CAMO_STYLE.size():
		return 0
	return CAMO_STYLE[_style]




static func camo_paint_ok(sm: StandardMaterial3D, kind: int) -> bool:
	var nm: = sm.resource_name.to_lower()
	if PAINT_ONLY.has(kind):
		for w in PAINT_ONLY[kind]:
			if nm.contains(w):
				return true
		return false
	for w in NOT_PAINT:
		if nm.contains(w):
			return false
	return true





static func _set_camo(v: Vehicle) -> void :
	var f: = Game.faction_of(v.team)
	var scheme: int = CAMO_SCHEME[clampi(f, 0, CAMO_SCHEME.size() - 1)]
	set_param(v, &"camo_hull", Vector4(scheme, float(seed_of(v)) / 9973.0, 1.0, 0.0))







static func seed_of(v: Vehicle) -> int:
	if v.variant >= 0:
		return posmod(hash(v.variant * 7919 + int(v.kind) * 104729 + 17), 9973)
	return posmod(hash(String(v.name).trim_suffix("_n")), 9973)



static func dress(v: Vehicle, model: Node3D) -> void :
	v.skin_meshes.clear()
	v.skin_mats.clear()
	if not enabled or model == null:
		return
	if _shader == null:
		_shader = load("res://shaders/vehicle_skin.gdshader")
	var gl: = Quality.is_compat()
	for mi in Vehicle._all_meshes(model):
		if mi.material_override != null:
			continue
		var touched: = false
		for i in mi.mesh.get_surface_count():
			var src: = mi.get_active_material(i)
			var out: ShaderMaterial = null
			if src is ShaderMaterial and (src as ShaderMaterial).shader != null\
			and (src as ShaderMaterial).shader.resource_path.ends_with("vehicle_gear.gdshader"):


				out = src as ShaderMaterial

				_apply_style(out, v.kind, _drawn_scale(mi) if M35Truck.on
					and (v.kind == Vehicle.Kind.TRUCK or v.kind == Vehicle.Kind.ARTILLERY) else -1.0)
				if gl:
					out = out.duplicate() as ShaderMaterial
					mi.set_surface_override_material(i, out)
				touched = true
			elif src is StandardMaterial3D:
				var sm: = src as StandardMaterial3D
				if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED\
				or sm.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL:
					continue
				out = _convert(sm, v.kind, mi, i)
				if gl:
					out = out.duplicate() as ShaderMaterial
				mi.set_surface_override_material(i, out)
				touched = true
			if out != null and gl:
				v.skin_mats.append(out)
		if touched:
			v.skin_meshes.append(mi)
	_set_camo(v)


static func _convert(sm: StandardMaterial3D, kind: int, mi: MeshInstance3D, 
		surface: int) -> ShaderMaterial:
	var key: = sm.get_instance_id()
	if _cache.has(key):
		return _cache[key][0]
	var m: = ShaderMaterial.new()
	m.shader = _shader
	m.resource_name = sm.resource_name
	m.set_shader_parameter(&"albedo_color", sm.albedo_color)
	if sm.albedo_texture != null:
		m.set_shader_parameter(&"albedo_tex", sm.albedo_texture)
		m.set_shader_parameter(&"use_albedo_tex", true)
	m.set_shader_parameter(&"roughness", sm.roughness)
	m.set_shader_parameter(&"metallic", sm.metallic)
	m.set_shader_parameter(&"specular", sm.metallic_specular)
	if sm.roughness_texture != null:
		m.set_shader_parameter(&"rough_tex", sm.roughness_texture)
		m.set_shader_parameter(&"use_rough_tex", true)
		m.set_shader_parameter(&"rough_ch", int(sm.roughness_texture_channel))
	if sm.metallic_texture != null:
		m.set_shader_parameter(&"metal_tex", sm.metallic_texture)
		m.set_shader_parameter(&"use_metal_tex", true)
		m.set_shader_parameter(&"metal_ch", int(sm.metallic_texture_channel))
	if sm.normal_enabled and sm.normal_texture != null:
		m.set_shader_parameter(&"normal_tex", sm.normal_texture)
		m.set_shader_parameter(&"use_normal", true)
		m.set_shader_parameter(&"normal_scale", sm.normal_scale)
	if sm.emission_enabled:
		m.set_shader_parameter(&"emission", sm.emission)
		m.set_shader_parameter(&"emission_energy", sm.emission_energy_multiplier)
	if sm.uv1_scale != Vector3.ONE or sm.uv1_offset != Vector3.ZERO:
		m.set_shader_parameter(&"uv_scale", sm.uv1_scale)
		m.set_shader_parameter(&"uv_offset", sm.uv1_offset)


	m.set_shader_parameter(&"camo_ok", camo_paint_ok(sm, kind))
	m.set_shader_parameter(&"camo_daub", sm.has_meta(&"paint_lum"))
	m.set_shader_parameter(&"camo_flat", 0.0 if sm.albedo_texture != null else 1.0)



	if sm.has_meta(&"paint_lum"):
		m.set_shader_parameter(&"use_paint", true)
		m.set_shader_parameter(&"paint_lum", sm.get_meta(&"paint_lum"))

	if sm.has_meta(&"rest_custom"):
		m.set_shader_parameter(&"use_rest", true)






	var unit: = -1.0
	if M35Truck.on and (kind == Vehicle.Kind.TRUCK or kind == Vehicle.Kind.ARTILLERY):
		unit = _drawn_scale(mi)
	_apply_style(m, kind, unit)


	_cache[key] = [m, kind, sm, unit]
	return m




static func _drawn_scale(mi: Node3D) -> float:
	var k: = 1.0
	var n: Node = mi
	while n != null and not (n is Vehicle):
		if n is Node3D:
			k *= (n as Node3D).scale.x
			if (n as Node3D).top_level:
				break
		n = n.get_parent()
	return k



static func set_param(v: Vehicle, pname: StringName, value) -> void :
	if v.skin_meshes.is_empty():
		return
	if Quality.is_compat():
		for m in v.skin_mats:
			m.set_shader_parameter(pname, value)
		return
	for mi in v.skin_meshes:
		if is_instance_valid(mi):
			mi.set_instance_shader_parameter(pname, value)






static func set_paint(v: Vehicle, a: Color, b: Color) -> void :
	set_param(v, &"paint_a", a)
	set_param(v, &"paint_b", b)





static func scar(v: Vehicle, at: Vector3, radius: float) -> void :
	if v.skin_meshes.is_empty():
		return
	var best: MeshInstance3D = null
	var best_d: = INF
	for mi in v.skin_meshes:

		if not is_instance_valid(mi) or mi.has_meta(&"painted_on"):
			continue
		var box: = mi.get_aabb()
		var local: Vector3 = mi.global_transform.affine_inverse() * at

		if v.digger_rig != null and mi == v.digger_rig.mesh:
			local = local.rotated(Vector3.UP, - v.digger_rig.slew)
		var near: = Vector3(
			clampf(local.x, box.position.x, box.end.x), 
			clampf(local.y, box.position.y, box.end.y), 
			clampf(local.z, box.position.z, box.end.z))
		var d: = local.distance_to(near)
		if d < best_d:
			best_d = d
			best = mi
	if best == null:
		return
	var lp: Vector3 = best.global_transform.affine_inverse() * at
	var unit: = float(Vehicle.MODEL_SCALE[v.kind])
	var slot: int = v._scar_next.get(best, 0)
	v._scar_next[best] = (slot + 1) % 4
	var value: = Vector4(lp.x * unit, lp.y * unit, lp.z * unit, radius)
	var pname: = StringName("scar%d" % slot)
	if Quality.is_compat():
		for m in v.skin_mats:
			m.set_shader_parameter(pname, value)
	else:
		best.set_instance_shader_parameter(pname, value)
		for mi in v.skin_meshes:
			if is_instance_valid(mi) and mi.has_meta(&"painted_on") and mi.get_meta(&"painted_on") == best:
				mi.set_instance_shader_parameter(pname, value)






const GOUGE: = 100.0


static func gouge(v: Vehicle, at: Vector3, radius: float) -> void :
	scar(v, at, GOUGE + radius)




static var _plain: = {}


static func plain_material(albedo: Color, rough: = 0.82, metal: = 0.18) -> Material:
	if not enabled:
		var std: = StandardMaterial3D.new()
		std.albedo_color = albedo
		std.roughness = rough
		std.metallic = metal
		return std
	var key: = "%s|%.2f|%.2f" % [albedo.to_html(false), rough, metal]
	if _plain.has(key):
		return _plain[key]
	if _shader == null:
		_shader = load("res://shaders/vehicle_skin.gdshader")
	var m: = ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter(&"albedo_color", albedo)
	m.set_shader_parameter(&"roughness", rough)
	m.set_shader_parameter(&"metallic", metal)
	_apply_style(m, Vehicle.Kind.TANK)
	_cache[m.get_instance_id()] = [m, Vehicle.Kind.TANK, m]
	_plain[key] = m
	return m









static func painted_material(tex: Texture2D, kind: int, share: = 1.0, film: = 1.0, rough: = 0.86) -> Material:
	if not enabled:
		var std: = StandardMaterial3D.new()
		std.albedo_texture = tex
		std.roughness = rough
		return std
	var key: = "painted|%d|%d|%.2f|%.2f" % [tex.get_instance_id() if tex != null else 0, kind, share, film]
	if _plain.has(key):
		return _plain[key]
	if _shader == null:
		_shader = load("res://shaders/vehicle_skin.gdshader")
	var m: = ShaderMaterial.new()
	m.shader = _shader
	if tex != null:
		m.set_shader_parameter(&"albedo_tex", tex)
		m.set_shader_parameter(&"use_albedo_tex", true)
	m.set_shader_parameter(&"roughness", rough)
	m.set_shader_parameter(&"metallic", 0.0)
	_apply_style(m, kind, -1.0, share, film)
	_cache[m.get_instance_id()] = [m, kind, m, -1.0, share, film]
	_plain[key] = m
	return m






static func wear(v: Vehicle, mi: MeshInstance3D, on: MeshInstance3D = null) -> void :
	if not enabled or v == null or mi == null or v.skin_meshes.has(mi):
		return
	var m: = mi.material_override as ShaderMaterial
	if m == null or m.shader != _shader:
		return
	if on != null:
		mi.set_meta(&"painted_on", on)
	if Quality.is_compat():
		m = m.duplicate() as ShaderMaterial
		mi.material_override = m
		v.skin_mats.append(m)
	v.skin_meshes.append(mi)


static func clear_cache() -> void :
	_cache.clear()
	_plain.clear()
