class_name M35Truck
extends RefCounted


















const SCENE: = "res://Assets/Vehicles/M35/m35.scn"











static var on: = true


const STEER_BASE: = 3.36

const DECK_AT: = Vector3(0.0, 2.475, 1.25)
const DECK_SIZE: = Vector2(0.92, 0.3)

const DOOR_OPEN: = deg_to_rad(68.0)



const STRIPE_AT: = Vector3(0.028, -0.22, 0.44)
const STRIPE_SIZE: = Vector2(0.52, 0.16)





const STAR_AT: = Vector3(0.028, -0.24, 0.44)
const STAR_R: = 0.17
const STAR_T: = 0.03
const STAR_WHITE: = Color(0.86, 0.86, 0.8)
static var _star: ArrayMesh = null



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



static func is_m35(model: Node3D) -> bool:
	return model != null and model.get_node_or_null("Body/DoorL") != null



static func door(model: Node3D, side: int) -> Node3D:
	if model == null:
		return null
	return model.get_node_or_null("Body/DoorL" if side == 0 else "Body/DoorR") as Node3D



static func set_door(model: Node3D, side: int, open: float) -> void :
	var d: = door(model, side)
	if d == null:
		return
	var a: = DOOR_OPEN * clampf(open, 0.0, 1.0)
	d.rotation.y = - a if side == 0 else a



static func mark(v: Vehicle, mat: Material, painted: Node3D) -> void :

	if not v.has_meta(&"open_bed"):
		v._mark_plate(painted, v._shared_mark_mesh(Vector3(DECK_SIZE.x, 0.03, DECK_SIZE.y)), mat, DECK_AT)
	mark_doors(v, mat)



static func mark_doors(v: Vehicle, mat: Material) -> void :
	var model: = v.get_node_or_null("Model") as Node3D
	var star: = Game.faction_of(v.team) == Faction.Kind.BLUE
	var mesh: Mesh = star_mesh() if star else v._shared_mark_mesh(Vector3(0.03, STRIPE_SIZE.y, STRIPE_SIZE.x))
	var paint: Material = Vehicle._mark_mat(v.team, STAR_WHITE) if star else mat
	var at: = STAR_AT if star else STRIPE_AT
	for side in 2:
		var d: = door(model, side)
		if d == null:
			continue
		var out: = -1.0 if side == 0 else 1.0
		v._mark_plate(d, mesh, paint, Vector3(at.x * out, at.y, at.z))




static func star_mesh() -> ArrayMesh:
	if _star != null:
		return _star
	var rim: Array[Vector3] = []
	for k in 10:
		var a: = float(k) * PI / 5.0
		var r: = STAR_R if k % 2 == 0 else STAR_R * 0.382
		rim.append(Vector3(0.0, cos(a) * r, sin(a) * r))
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h: = STAR_T * 0.5
	for face: float in [1.0, -1.0]:
		var x: = Vector3(face * h, 0.0, 0.0)
		for k in 10:
			_star_tri(st, Vector3(face, 0.0, 0.0), x, rim[k] + x, rim[(k + 1) % 10] + x)

	for k in 10:
		var a: Vector3 = rim[k]
		var b: Vector3 = rim[(k + 1) % 10]
		var e: = b - a
		var n: = Vector3(0.0, e.z, - e.y).normalized()
		if n.dot(a + b) < 0.0:
			n = - n
		var front: = Vector3(h, 0.0, 0.0)
		_star_tri(st, n, a + front, b + front, b - front)
		_star_tri(st, n, a + front, b - front, a - front)
	_star = st.commit()
	return _star



static func _star_tri(st: SurfaceTool, n: Vector3, p0: Vector3, p1: Vector3, p2: Vector3) -> void :
	if (p1 - p0).cross(p2 - p0).dot(n) > 0.0:
		var t: = p1
		p1 = p2
		p2 = t
	for p: Vector3 in [p0, p1, p2]:
		st.set_normal(n)
		st.add_vertex(p)
