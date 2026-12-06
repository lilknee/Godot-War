class_name AmmoHull
extends RefCounted




























const SPEC: = {


	"m113": {
		"scene": "res://Assets/Vehicles/lowpoly/m113u.scn", 
		"bake": "tools/blender/bake_utility.py --model m113, then tools/bake_armour.gd -- --only=m113u", 
		"name": "M113", 
		"parts": {"door": "Ramp", "rws": "Turret", "aerial": "Aerial"}, 
		"door_lean": PI * 0.5, 
		"door_open": deg_to_rad(104.0), 
		"ride": {"axles": [-1.38, -0.01, 1.32], "half": 1.12, "base": 2.7, "pivot": Vector3(0.0, 0.85, 0.0)}, 
		"draw": Vector3(0.0, 0.0, 4.55), 
		"crate_size": Vector3(0.44, 0.3, 0.3), 
		"crate_rest": Vector3(0.0, 0.78, 1.72), 
		"crate_out": Vector3(0.0, 0.0, 1.0), 
		"crate_run": 0.92, 
		"cookoff": Vector3(0.0, 1.3, 0.6), 
		"rws_droop": 0.0, 
		"aps": false, 
		"marks": {"deck": Vector3(0.0, 1.905, 1.2), "deck_size": Vector2(0.92, 0.3), 
			"flank": [1.325, 1.325, 1.45, -1.3]}, 
	}, 

	"mtlb": {
		"scene": "res://Assets/Vehicles/lowpoly/mtlb.scn", 
		"bake": "tools/blender/bake_utility.py --model mtlb, then tools/bake_armour.gd -- --only=mtlb", 
		"name": "MT-LB", 
		"parts": {"door": "DoorL", "rws": "Turret", "aerial": "Aerial"}, 
		"door_open": deg_to_rad(-104.0), 
		"ride": {"axles": [-1.72, -0.24, 1.96], "half": 1.27, "base": 3.68, "pivot": Vector3(0.0, 0.8, 0.0)}, 
		"draw": Vector3(-0.45, 0.0, 3.22 + 1.9), 
		"crate_size": Vector3(0.4, 0.28, 0.28), 
		"crate_rest": Vector3(-0.46, 1.02, 2.5), 
		"crate_out": Vector3(0.0, 0.0, 1.0), 
		"crate_run": 0.62, 
		"cookoff": Vector3(0.0, 1.2, 1.2), 
		"rws_droop": 0.0, 
		"aps": false, 
		"marks": {"deck": Vector3(0.0, 1.66, 2.1), "deck_size": Vector2(0.92, 0.3), 
			"flank": [1.405, 1.405, 1.3, 0.4]}, 
	}, 
}


const FALLBACK: = "m113"

















static var crush_on: bool = not UserArgs.args.has("--oldammocrush")




static func paint(_f: int) -> Color:
	return Color(0, 0, 0, 0)



static func model(f: int) -> String:
	var row: Array = Faction.AMMO
	var stem: String = String(row[clampi(f, 0, row.size() - 1)])
	return stem if SPEC.has(stem) else FALLBACK


static func spec(stem: String) -> Dictionary:
	return SPEC[stem] if SPEC.has(stem) else SPEC[FALLBACK]



static func scene_path(f: int) -> String:
	return String(spec(model(f))["scene"])



static func scale_of(f: int) -> float:
	return float(spec(model(f)).get("scale", 1.0))



static func steer_base(f: int) -> float:
	return float(spec(model(f)).get("steer_base", 0.0))


static func bake_of(f: int) -> String:
	return String(spec(model(f))["bake"])







static func marks_for(f: int) -> Dictionary:
	return spec(model(f))["marks"]



static func label(f: int) -> String:
	return String(spec(model(f))["name"])




static func carrier_kind(f: int) -> int:
	return Vehicle.Kind.MTLB if model(f) == "mtlb" else Vehicle.Kind.APC




static func crush_kind(kind: int, f: int) -> int:
	if kind != Vehicle.Kind.AMMO or not crush_on:
		return kind
	return carrier_kind(f)
