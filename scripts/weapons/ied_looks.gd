class_name IedLooks
extends RefCounted














const DIR: = "res://Assets/Rebels/ied/"
const SHEET: = DIR + "ied_looks_albedo.png"
const SHADER: = "res://shaders/ied_look.gdshader"

enum Look{BIN, TYRE, TYRES, BOXES, CRATES, BAGS}

const FILE: = ["bin", "tyre", "tyres", "boxes", "crates", "bags"]

const WORD: = ["BIN", "TYRE", "TYRES", "BOXES", "CRATES", "BIN BAGS"]

const SURFACE: = [[0.74, 0.32], [0.9, 0.2], [0.9, 0.2], [0.93, 0.15], [0.62, 0.36], [0.42, 0.5]]


const RADIUS: = [0.24, 0.34, 0.38, 0.5, 0.32, 0.42]

const HEIGHT: = [0.75, 0.24, 0.5, 0.5, 0.67, 0.56]

const TOWN_R: = 16.0

static var _meshes: = {}
static var _mats: = {}



static func mesh(look: int) -> Mesh:
	look = clampi(look, 0, FILE.size() - 1)
	if _meshes.has(look):
		return _meshes[look]
	var m: Mesh = null
	var path: String = DIR + String(FILE[look]) + ".res"
	if ResourceLoader.exists(path):
		m = load(path) as Mesh
	if m == null:
		var bm: = BoxMesh.new()
		bm.size = Vector3(RADIUS[look] * 1.6, HEIGHT[look], RADIUS[look] * 1.6)
		m = bm
	_meshes[look] = m
	return m




static func material(look: int, style: int) -> Material:
	look = clampi(look, 0, FILE.size() - 1)
	var key: = look * 16 + style
	if _mats.has(key):
		return _mats[key]
	var mat: Material = null
	if ResourceLoader.exists(SHADER) and ResourceLoader.exists(SHEET):
		var sm: = ShaderMaterial.new()
		sm.shader = load(SHADER)
		sm.set_shader_parameter("albedo_tex", load(SHEET))
		sm.set_shader_parameter("roughness", float(SURFACE[look][0]))
		sm.set_shader_parameter("specular", float(SURFACE[look][1]))
		sm.set_shader_parameter("snow", 0.85 if style == MatchConfig.Style.SNOW else 0.0)
		sm.set_shader_parameter("dust", 0.42 if style == MatchConfig.Style.DESERT else 0.0)

		if look == Look.BAGS and style == MatchConfig.Style.SNOW:
			sm.set_shader_parameter("tint", 1.25)
		mat = sm
	else:
		var st: = StandardMaterial3D.new()
		st.albedo_color = Color(0.16, 0.15, 0.14)
		st.roughness = 0.9
		mat = st
	_mats[key] = mat
	return mat



static func clear() -> void :
	_meshes.clear()
	_mats.clear()



static func pick(game, at: Vector3, rng: RandomNumberGenerator) -> int:
	var choices: = allowed(game, at)
	return int(choices[rng.randi_range(0, choices.size() - 1)])



static func allowed(game, at: Vector3) -> Array:
	var out: Array = [Look.TYRE, Look.TYRES, Look.BOXES, Look.CRATES, Look.BAGS]
	if near_houses(game, at):
		out.push_front(Look.BIN)

		out.append(Look.BIN)
		out.append(Look.BAGS)
	return out



static func turn(game, at: Vector3, look: int, step: int) -> int:
	var ok: = {}
	for l in allowed(game, at):
		ok[int(l)] = true
	var n: = FILE.size()
	var l2: = look
	for _i in n:
		l2 = posmod(l2 + step, n)
		if ok.has(l2):
			return l2
	return look


static func near_houses(game, at: Vector3) -> bool:
	if game == null:
		return false
	var arena = game.get("arena")
	if arena == null or not arena.has_method("building_at"):
		return false
	return arena.building_at(at, TOWN_R) != null
