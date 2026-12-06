class_name GradHull
extends RefCounted























const SCENE: = "res://Assets/Vehicles/TornadoG/tornado_g.scn"
const BAKE: = "tools/bake_tornado_g.gd"



const SCALE: = 0.97



const STRIPE_AT: = Vector3(1.02, 1.62, -1.18)
const STRIPE_SIZE: = Vector2(0.34, 0.15)




static func fit(v: Vehicle, model: Node3D) -> void :
	if model == null or not model.has_meta(&"ride"):
		return
	var r: Dictionary = model.get_meta(&"ride")
	var axles: Array = r.get("axles", [])
	if axles.size() == 3:
		v._ride_axles = [float(axles[0]), float(axles[1]), float(axles[2])]
	v._ride_half = float(r.get("half", v._ride_half))
	v._ride_base = maxf(float(r.get("base", v._ride_base)), 0.5)
	v._ride_pivot = r.get("pivot", v._ride_pivot)
	v._ride_roll_y = float(r.get("roll_y", v._ride_roll_y))
	v._steer_base = v._ride_base



static func rack_of(model: Node3D) -> Node3D:
	if model == null:
		return null
	return model.get_node_or_null("Body/Rack") as Node3D




static func mark(v: Vehicle, mat: Material, painted: Node3D) -> void :
	var k: = float(Vehicle.MODEL_SCALE[Vehicle.Kind.GRAD])
	var mesh: = v._shared_mark_mesh(Vector3(0.03, STRIPE_SIZE.y, STRIPE_SIZE.x) * k)
	for side in [-1.0, 1.0]:
		var s: float = side
		v._mark_plate(painted, mesh, mat, Vector3(STRIPE_AT.x * s, STRIPE_AT.y, STRIPE_AT.z) * k)
