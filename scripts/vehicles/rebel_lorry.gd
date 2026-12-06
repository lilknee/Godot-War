class_name RebelLorry
extends RefCounted





































const DIR: = "res://Assets/Vehicles/RebelTrucks"

const LOADS: = 4






const PALETTE: Array[Color] = [
	Color(0.0, 0.0, 0.0, 0.0), 
	Color(0.86, 0.86, 0.84, 1.0), 
	Color(0.62, 0.63, 0.65, 1.0), 
	Color(0.62, 0.1, 0.08, 1.0), 
	Color(0.1, 0.17, 0.4, 1.0), 
	Color(0.72, 0.62, 0.42, 1.0), 
	Color(0.07, 0.07, 0.075, 1.0), 
	Color(0.13, 0.28, 0.16, 1.0), 
	Color(0.85, 0.4, 0.08, 1.0), 
	Color(0.4, 0.62, 0.78, 1.0), 
	Color(0.36, 0.08, 0.12, 1.0), 
]


const BOARDS: Array[Color] = [
	Color(0.0, 0.0, 0.0, 0.0), 
	Color(0.12, 0.2, 0.42, 1.0), 
	Color(0.48, 0.14, 0.08, 1.0), 
	Color(0.42, 0.44, 0.44, 1.0), 
	Color(0.3, 0.34, 0.2, 1.0), 
]















const MARKS: = {
	"pickup": {"deck": Vector3(0.0, 2.06, -0.47), "deck_size": Vector2(0.64, 0.26), 
		"cab": Vector3(0.985, 1.21, -0.72)}, 
	"rusty": {"deck": Vector3(0.0, 2.27, -1.45), "deck_size": Vector2(0.92, 0.3), 
		"cab": Vector3(0.985, 1.46, -1.66)}, 
}

static var enabled: = not UserArgs.args.has("--norebellorry")



static var _next: = {}
static var _match: = 0





static func next_variant(team: int, match_key: = 0) -> int:
	if match_key != _match:
		_match = match_key
		_next.clear()
	var v: int = _next.get(team, 0)
	_next[team] = v + 1
	return v


static func reset() -> void :
	_next.clear()
	_match = 0





static func scene_path(f: int, variant: int) -> String:
	if not enabled:
		return ""
	var stem: = stem_for(f, variant)
	if stem == "":
		return ""
	var path: = "%s/%s.scn" % [DIR, stem]
	return path if ResourceLoader.exists(path) else ""



static func stem_for(f: int, variant: int) -> String:
	var list: Array = Faction.lorries(f)
	if list.is_empty():
		return ""
	return String(list[posmod(maxi(variant, 0), list.size())])





static func colours_for(f: int, variant: int) -> Array[Color]:
	var n: = maxi(Faction.lorries(f).size(), 1)
	var m: = posmod(maxi(variant, 0), n)
	var lap: = maxi(variant, 0) / n
	return [PALETTE[(lap + m * 3) % PALETTE.size()], BOARDS[(lap + m) % BOARDS.size()]]





static func load_index(f: int, variant: int) -> int:
	var n: = maxi(Faction.lorries(f).size(), 1)
	var lap: = maxi(variant, 0) / n
	return (lap + lap / PALETTE.size()) % LOADS





static func fit(v: Vehicle, model: Node3D, f: int, variant: int) -> void :
	var body: = model.get_node_or_null("Body") as Node3D
	var stem: = stem_for(f, variant)
	if body != null and stem != "":
		var lp: = "%s/loads/%s_%d.res" % [DIR, stem, load_index(f, variant)]
		if ResourceLoader.exists(lp):
			var mi: = MeshInstance3D.new()
			mi.name = "Load"
			mi.mesh = load(lp)
			body.add_child(mi)


	if model.has_meta(&"ride"):
		var r: Dictionary = model.get_meta(&"ride")
		var axles: Array = r.get("axles", [])
		if axles.size() == 3:
			v._ride_axles = [float(axles[0]), float(axles[1]), float(axles[2])]
		v._ride_half = float(r.get("half", v._ride_half))
		v._ride_base = maxf(float(r.get("base", v._ride_base)), 0.5)
		v._ride_pivot = r.get("pivot", v._ride_pivot)
		v._ride_roll_y = float(r.get("roll_y", v._ride_roll_y))



static func paint(v: Vehicle, f: int, variant: int) -> void :
	var c: = colours_for(f, variant)
	VehicleSkin.set_paint(v, c[0], c[1])




static func marks_for(f: int, variant: int) -> Dictionary:
	return MARKS.get(stem_for(f, variant), {})



static func words(f: int, variant: int) -> String:
	if stem_for(f, variant) == "":
		return ""
	var c: = colours_for(f, variant)
	return "%s #%d %s load %d" % [stem_for(f, variant), variant, 
		"as baked" if c[0].a <= 0.0 else c[0].to_html(false), load_index(f, variant)]
