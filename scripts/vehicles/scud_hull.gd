class_name ScudHull
extends RefCounted
























const SCENE: = "res://Assets/Vehicles/Scud/scud.scn"
const MISSILE_SCENE: = "res://Assets/Vehicles/Scud/scud_missile.scn"
const BAKE: = "tools/blender/bake_scud.py, then tools/bake_scud.gd"

static var enabled: = not UserArgs.args.has("--noscud")

const COATS: = ["olive", "woodland", "desert", "desert_camo"]


const STRIPE_AT: = Vector3(1.29, 1.42, -5.52)
const STRIPE_SIZE: = Vector2(0.42, 0.13)



static var _coat_mats: = {}



static func coat_for(style: int, autumn: bool, seed: int) -> String:
	match style:
		MatchConfig.Style.DESERT:
			return "desert_camo" if posmod(seed, 2) == 1 else "desert"
		MatchConfig.Style.GRASS:
			return "woodland"
		_:
			return "woodland" if autumn else "olive"



static func fit(v: Vehicle, model: Node3D) -> void :
	if model == null:
		return
	if model.has_meta(&"ride"):
		var r: Dictionary = model.get_meta(&"ride")
		var axles: Array = r.get("axles", [])
		if axles.size() == 3:
			v._ride_axles = [float(axles[0]), float(axles[1]), float(axles[2])]
		v._ride_half = float(r.get("half", v._ride_half))
		v._ride_base = maxf(float(r.get("base", v._ride_base)), 0.5)
		v._ride_pivot = r.get("pivot", v._ride_pivot)
		v._ride_roll_y = float(r.get("roll_y", v._ride_roll_y))
		v._steer_base = v._ride_base
	var game = v.game
	var style: int = int(game.cfg.style) if game != null and game.get("cfg") != null else MatchConfig.Style.DESERT
	var autumn: bool = bool(game.cfg.autumn) if game != null and game.get("cfg") != null else false
	put_coat(model, coat_for(style, autumn, VehicleSkin.seed_of(v)))




static func put_coat(model: Node3D, coat: String) -> void :
	if not COATS.has(coat):
		return
	for mi in Vehicle._all_meshes(model):
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src: = mi.mesh.surface_get_material(i)
			if not (src is StandardMaterial3D) or not src.resource_name.begins_with("scud_hull"):
				continue
			mi.set_surface_override_material(i, coat_material(src as StandardMaterial3D, coat))
	model.set_meta(&"coat", coat)


static func coat_material(base: StandardMaterial3D, coat: String) -> StandardMaterial3D:
	if coat == "olive":
		return base
	if _coat_mats.has(coat) and is_instance_valid(_coat_mats[coat]):
		return _coat_mats[coat]
	var m: = base.duplicate() as StandardMaterial3D
	m.resource_name = "scud_hull_" + coat
	var path: = "res://Assets/Vehicles/Scud/scud_%s_albedo.png" % coat
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	_coat_mats[coat] = m
	return m



static func mark(v: Vehicle, mat: Material, painted: Node3D) -> void :
	var mesh: = v._shared_mark_mesh(Vector3(0.03, STRIPE_SIZE.y, STRIPE_SIZE.x))
	for side in [-1.0, 1.0]:
		var s: float = side
		v._mark_plate(painted, mesh, mat, Vector3(STRIPE_AT.x * s, STRIPE_AT.y, STRIPE_AT.z))
