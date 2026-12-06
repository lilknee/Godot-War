class_name VillageRoof
extends RefCounted





















static var on: bool = not UserArgs.args.has("--oldvroof")

const DIR: = "res://Assets/Village/House/"
const SHADER: = preload("res://shaders/vh_roof.gdshader")
const GHOST: = preload("res://shaders/vh_roof_ghost.gdshader")
const SNOW: = "res://Assets/Park/textures/snow_02_diff_1k.jpg"



const SETS: = {
	"vr_clay": {"m": 2.5, "rows": 14, "cols": 23, "waves": 0, "mean": Color(0.57, 0.313, 0.17)}, 
	"vr_clay_old": {"m": 4.0, "rows": 16, "cols": 27, "waves": 0, "mean": Color(0.351, 0.202, 0.11)}, 
	"vr_slate": {"m": 3.0, "rows": 0, "cols": 0, "waves": 0, "mean": Color(0.563, 0.524, 0.461)}, 
	"vr_shingle": {"m": 8.0, "rows": 27, "cols": 69, "waves": 0, "mean": Color(0.342, 0.337, 0.322)}, 
	"vr_zinc": {"m": 1.12, "rows": 0, "cols": 0, "waves": 15, "mean": Color(0.678, 0.708, 0.694)}, 
	"vr_zinc_old": {"m": 1.8, "rows": 0, "cols": 0, "waves": 16, "mean": Color(0.472, 0.465, 0.456)}, 
	"vr_profile": {"m": 2.0, "rows": 0, "cols": 0, "waves": 10, "mean": Color(0.226, 0.226, 0.226)}, 
	"barn_sheet": {"m": 1.8, "rows": 0, "cols": 0, "waves": 13, "mean": Color(0.452, 0.419, 0.39)}, 

	"barn_iron": {"m": 2.0, "rows": 0, "cols": 0, "waves": 61, "mean": Color(0.341, 0.158, 0.094)}, 
}



const KINDS: = [
	["asbestos", "barn_sheet", 0.28, 22.0, 30.0, 0.98, 1.6, 0.0, 0.35, 0.85], 
	["zinc", "vr_zinc", 0.12, 18.0, 26.0, 0.95, 2.0, 0.55, 0.0, 0.15], 
	["zinc_old", "vr_zinc_old", 0.12, 18.0, 27.0, 0.95, 1.8, 0.3, 0.05, 0.3], 
	["profile", "vr_profile", 0.11, 18.0, 26.0, 1.1, 3.0, 0.22, 0.0, 0.1], 
	["clay", "vr_clay", 0.1, 26.0, 34.0, 0.0, 0.0, 0.0, 0.15, 0.55], 
	["clay_old", "vr_clay_old", 0.08, 26.0, 34.0, 0.0, 0.0, 0.0, 0.3, 0.75], 
	["slate", "vr_slate", 0.06, 24.0, 32.0, 0.0, 0.0, 0.0, 0.2, 0.6], 
	["shingle", "vr_shingle", 0.05, 24.0, 32.0, 0.0, 0.0, 0.0, 0.1, 0.4], 



	["paint", "", 0.0, 26.0, 33.0, 0.0, 0.0, 0.0, 0.0, 0.0], 
]


const PROFILE_PAINTS: = [Color(0.2, 0.34, 0.22), Color(0.33, 0.21, 0.15), Color(0.46, 0.15, 0.12), 
	Color(0.2, 0.3, 0.48), Color(0.36, 0.37, 0.38)]


enum Shape{HIP, HALF, GABLE}


static var dealt: = {}



static func deal(seed_v: int) -> Dictionary:
	var r: = RandomNumberGenerator.new()
	r.seed = hash([seed_v, 466959])
	var shares: = PackedFloat32Array()
	for k: Array in KINDS:
		shares.append(float(k[2]))
	var ki: = _weighted(r, shares)
	var k: Array = KINDS[ki]
	var shape_roll: = r.randf()
	var look: = {
		"kind": String(k[0]), 
		"pic": String(k[1]), 
		"pitch": r.randf_range(float(k[3]), float(k[4])), 

		"end_steeper": r.randf_range(0.0, 6.0), 
		"shape": Shape.HIP if shape_roll < 0.46 else (Shape.HALF if shape_roll < 0.62 else Shape.GABLE), 
		"seed": float(r.randi() % 997), 
		"sheet_w": float(k[5]), 
		"sheet_l": float(k[6]), 
		"metal": float(k[7]), 
		"moss": r.randf_range(float(k[8]), float(k[9])), 
		"grime": r.randf_range(0.15, 0.65), 
		"vary": r.randf_range(0.05, 0.11), 
		"renewed": r.randf_range(0.0, 0.1), 




		"snow": r.randf_range(0.4, 0.56), 
		"tint": _tint(r, String(k[0])), 
	}
	dealt[look.kind] = int(dealt.get(look.kind, 0)) + 1
	return look




static func deal_hall(seed_v: int) -> Dictionary:
	var look: = deal(seed_v)
	var r: = RandomNumberGenerator.new()
	r.seed = hash([seed_v, 18962])
	var k: Array = [KINDS[4], KINDS[5], KINDS[1], KINDS[7]][r.randi() % 4]
	look["kind"] = String(k[0])
	look["pic"] = String(k[1])
	look["pitch"] = r.randf_range(float(k[3]), float(k[4]))
	look["sheet_w"] = float(k[5])
	look["sheet_l"] = float(k[6])
	look["metal"] = float(k[7])
	look["moss"] = r.randf_range(float(k[8]), float(k[9]))
	look["shape"] = Shape.HIP
	look["tint"] = _tint(r, String(k[0]))
	return look



static func _tint(r: RandomNumberGenerator, kind: String) -> Color:
	match kind:
		"profile":
			var paint: Color = PROFILE_PAINTS[r.randi() % PROFILE_PAINTS.size()]
			var lum: float = (SETS.vr_profile.mean as Color).r
			return Color(paint.r / lum, paint.g / lum, paint.b / lum) * r.randf_range(0.85, 1.1)
		"zinc":
			var z: = r.randf_range(0.72, 0.95)
			return Color(z, z, z * 1.01)
		"asbestos":
			var a: = r.randf_range(0.82, 1.08)
			return Color(a, a * 0.995, a * 0.98)
		"clay", "clay_old":
			return Color(r.randf_range(0.88, 1.08), r.randf_range(0.86, 1.04), r.randf_range(0.84, 1.02))
		_:
			var g: = r.randf_range(0.85, 1.08)
			return Color(g, g, g)


static func _weighted(r: RandomNumberGenerator, shares: PackedFloat32Array) -> int:
	var total: = 0.0
	for s in shares:
		total += s
	var x: = r.randf() * total
	for i in shares.size():
		x -= shares[i]
		if x <= 0.0:
			return i
	return shares.size() - 1




static func of(vh: Dictionary) -> Dictionary:
	if not on or vh.is_empty():
		return {}
	var lk: Dictionary = vh.get("roof", {})
	if lk.is_empty() or String(lk.get("pic", "")) == "":
		return {}
	return lk



static func pitch(vh: Dictionary, fallback: float) -> float:
	var lk: Dictionary = vh.get("roof", {}) if on else {}
	if lk.is_empty():
		return fallback
	return float(lk.get("pitch", fallback))




static func material(style: int, lk: Dictionary) -> ShaderMaterial:
	var set_name: = String(lk.get("pic", "barn_sheet"))
	var info: Dictionary = SETS[set_name]
	var dir: = "res://Assets/Village/Barn/" if set_name.begins_with("barn_") else DIR
	var m: = ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("roof_albedo", load(dir + set_name + "_albedo.png"))
	m.set_shader_parameter("roof_nrm", load(dir + set_name + "_nrm.png"))
	m.set_shader_parameter("tile_m", float(info.m))
	m.set_shader_parameter("rows", float(info.rows))
	m.set_shader_parameter("cols", float(info.cols))
	m.set_shader_parameter("waves", float(info.waves))
	m.set_shader_parameter("sheet_w", maxf(float(lk.get("sheet_w", 1.0)), 0.5))
	m.set_shader_parameter("sheet_l", maxf(float(lk.get("sheet_l", 1.6)), 0.5))
	m.set_shader_parameter("roof_seed", float(lk.get("seed", 0.0)))
	m.set_shader_parameter("tint", lk.get("tint", Color.WHITE))
	m.set_shader_parameter("vary", float(lk.get("vary", 0.08)))
	m.set_shader_parameter("renewed", float(lk.get("renewed", 0.05)) if int(info.waves) > 0 else 0.0)
	m.set_shader_parameter("metal", float(lk.get("metal", 0.0)))
	m.set_shader_parameter("rough_min", 0.28 if float(lk.get("metal", 0.0)) > 0.0 else 0.45)
	m.set_shader_parameter("moss", float(lk.get("moss", 0.3)))
	m.set_shader_parameter("grime", float(lk.get("grime", 0.4)))
	m.set_shader_parameter("bump", 1.1 if int(info.waves) > 0 else 1.6)
	match style:
		MatchConfig.Style.SNOW:
			m.set_shader_parameter("roof_snow", float(lk.get("snow", 0.75)))
			m.set_shader_parameter("moss", float(lk.get("moss", 0.3)) * 0.6)
		MatchConfig.Style.DESERT:
			m.set_shader_parameter("dust", 0.45)
			m.set_shader_parameter("moss", 0.0)
	if Autumn.on:
		m.set_shader_parameter("moss", minf(float(lk.get("moss", 0.3)) * 1.3, 1.0))
	m.set_meta(&"ghost_shaders", [SHADER, GHOST])
	return m



static func heap_colour(lk: Dictionary) -> Color:
	var info: Dictionary = SETS.get(String(lk.get("pic", "barn_sheet")), SETS.barn_sheet)
	var t: Color = lk.get("tint", Color.WHITE)
	var m: Color = info.mean
	return Color(m.r * t.r, m.g * t.g, m.b * t.b)




static func cap_colour(dir: Vector3) -> Color:
	var d: = dir.normalized()
	return Color(d.x * 0.5 + 0.5, d.y * 0.5 + 0.5, d.z * 0.5 + 0.5, 0.0)





static func debris(style: int, b) -> StandardMaterial3D:
	if b != null and (b as Object).has_meta(&"vroof_debris"):
		return (b as Object).get_meta(&"vroof_debris") as StandardMaterial3D
	var got = b.get("vh_roof") if b != null else null
	var lk: Dictionary = got if got is Dictionary else {}
	var set_name: = String(lk.get("pic", "barn_sheet"))
	var info: Dictionary = SETS.get(set_name, SETS.barn_sheet)
	var dir: = "res://Assets/Village/Barn/" if set_name.begins_with("barn_") else DIR
	var m: = StandardMaterial3D.new()
	m.albedo_texture = load(dir + set_name + "_albedo.png")
	m.albedo_color = lk.get("tint", Color.WHITE)
	m.normal_enabled = true
	m.normal_texture = load(dir + set_name + "_nrm.png")
	m.normal_scale = 1.2
	m.roughness_texture = m.normal_texture
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.roughness = 1.0
	m.metallic = float(lk.get("metal", 0.0)) * 0.6
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3.ONE / float(info.m)
	if style == MatchConfig.Style.SNOW:
		m.albedo_color = (m.albedo_color as Color) * Color(1.02, 1.02, 1.04)
	if b != null:
		(b as Object).set_meta(&"vroof_debris", m)
	return m
