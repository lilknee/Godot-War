class_name StreetProps
extends Node3D

































const HULL_H: = 1.15
const COUNTER_H: = 1.05
const BAG_H: = 1.1

const REAL_EAST: = preload("res://scripts/world/real_east.gd")








const COVER_MIN: = 0.34



const WRECK_EVERY: = 68.0
const STALL_EVERY: = 34.0

var _rng: = RandomNumberGenerator.new()
var _arena: Node = null
var _plan: TownPlan = null

var _mat_body: StandardMaterial3D
var _mat_burnt: StandardMaterial3D
var _mat_rust: StandardMaterial3D
var _mat_glass: StandardMaterial3D
var _mat_tyre: StandardMaterial3D




var _mat_dark: StandardMaterial3D






var _mat_steel: StandardMaterial3D
var _mat_canvas: StandardMaterial3D
var _mat_timber: StandardMaterial3D
var _mat_bag: StandardMaterial3D





var hulls: Array[Rect2] = []

var wrecks: = 0


var scans: = 0
var wreck_at: = PackedVector2Array()

var bags_at: = PackedVector2Array()

var hulks: = 0
var stalls: = 0
var nests: = 0
var parked: = 0
var burned: = 0






var city: = false


var village: = false
const VILLAGE_WRECKS: = 2.6










var live_cars: Array[Dictionary] = []





var cars: CityCars = null


func scatter(arena: Node, plan: TownPlan, map_seed: int) -> void :
	_arena = arena
	_plan = plan
	city = bool(arena.get("is_city"))
	_rng.seed = map_seed ^ 22386
	_make_materials()

	if CityCars.wanted(arena):
		cars = CityCars.new()
		cars.name = "CityCars"
		add_child(cars)
		cars.park(self, arena, plan, map_seed)
	for r in plan.roads:
		_along_road(r)





	if not REAL_EAST.no_street_bags() and not bool(preload("res://scripts/world/map_gen_look.gd").towns_photoreal()):
		for j in plan.junctions:
			if _rng.randf() < (0.22 if city else (0.25 if village else 0.42)):
				_sandbags(j)
	_hulks(plan)



func _along_road(r) -> void :
	var d: Vector2 = r.b - r.a
	var len: = d.length()
	if len < 8.0:
		return
	var dir: = d / len
	var side: = Vector2( - dir.y, dir.x)


	if r.kind == TownPlan.Road.Kind.PATH:
		return
















	if city:

		if cars == null:
			_parked_row(r, dir, side, len)
		return




	if cars != null and REAL_EAST.village_cars(_arena):
		return
	var every: float = WRECK_EVERY * (VILLAGE_WRECKS if village else 1.0)
	var at: = _rng.randf_range(4.0, every)
	while at < len - 4.0:
		var p: Vector2 = r.a + dir * at




		var off: Vector2 = side * _rng.randf_range(-1.0, 1.0) * (r.width * 0.28)





		if clear_roads():
			var s: = signf(off.dot(side)) if off.dot(side) != 0.0 else 1.0
			var out: float = r.width * 0.5 + OFF_ROAD
			if not _wreck(p + side * s * out, dir):
				_wreck(p - side * s * out, dir)
		else:
			_wreck(p + off, dir)
		at += every * _rng.randf_range(0.55, 1.7)





	if r.highway or city or village:
		return
	at = _rng.randf_range(4.0, STALL_EVERY)
	while at < len - 4.0:
		var p: Vector2 = r.a + dir * at
		var s: = 1.0 if _rng.randf() < 0.5 else -1.0
		var out: float = r.width * 0.5 + _rng.randf_range(1.1, 2.0)
		_stall(p + side * s * out, side * - s)
		at += STALL_EVERY * _rng.randf_range(0.6, 1.8)
















































const CAR_MODELS: Array[Dictionary] = [
	{
		"path": "res://Assets/Wrecks/destroyed_car_03_raw_scan.glb", 
		"src_len": 28.24842, "src_wide": 14.37104, 
		"src_height": 8.37586, "src_floor": -3.49121, 
		"mid_along": -5.46264, "mid_across": -0.98098, 
		"turn": -1.206023, "length": 4.65, "lorry": false, 
	}, 
	{
		"path": "res://Assets/Wrecks/destroyed_car_07_raw_scan.glb", 
		"src_len": 15.65819, "src_wide": 7.45458, 
		"src_height": 7.00495, "src_floor": -3.74367, 
		"mid_along": -4.54158, "mid_across": 0.60316, 
		"turn": -1.19206, "length": 4.3, "lorry": false, 
	}, 
	{
		"path": "res://Assets/Wrecks/destroyed_car_03__backrooms_car_gameready_ver.glb", 
		"src_len": 3.16131, "src_wide": 1.61917, 
		"src_height": 0.95766, "src_floor": -0.04271, 
		"mid_along": 0.13375, "mid_across": -0.12044, 
		"turn": -2.981022, "length": 4.25, "lorry": false, 
	}, 
	{
		"path": "res://Assets/Wrecks/gutted_junkyard_car_free_raw_scan.glb", 
		"src_len": 20.3906, "src_wide": 8.17291, 
		"src_height": 5.46158, "src_floor": -3.90394, 
		"mid_along": -4.50378, "mid_across": -2.01911, 
		"turn": -2.497566, "length": 4.7, "lorry": false, 
	}, 








	{
		"path": "res://Assets/Terrain props/mo_10_truck.glb", 
		"src_len": 1732.82379, "src_wide": 737.76041, 
		"src_height": 615.47839, "src_floor": -0.23315, 
		"mid_along": 578.54614, "mid_across": 30.89671, 
		"turn": -1.490511, "length": 7.8, "lorry": true, 
	}, 
	{
		"path": "res://Assets/Resource truck/ural_4320.glb", 
		"src_len": 7.56943, "src_wide": 3.05744, 
		"src_height": 3.2747, "src_floor": -0.00132, 
		"mid_along": -0.47459, "mid_across": 0.0003, 
		"turn": -1.570796, "length": 6.9, "lorry": true, 
	}, 
]





static func model_size(spec: Dictionary) -> Vector2:
	var k: float = float(spec["length"]) / float(spec["src_len"])
	return Vector2(float(spec["length"]), float(spec["src_wide"]) * k)






const PAINT: = [
	Color(0.741, 0.722, 0.678), 
	Color(0.404, 0.451, 0.478), 
	Color(0.549, 0.475, 0.353), 
	Color(0.478, 0.322, 0.235), 
	Color(0.353, 0.376, 0.302), 
	Color(0.616, 0.573, 0.51), 
]






















func _model_path(spec: Dictionary) -> String:
	var raw: = String(spec["path"])
	var stem: = "res://Assets/Wrecks/lowpoly/" + raw.get_file().get_basename()
	if city and ResourceLoader.exists(stem + "_city.scn"):
		return stem + "_city.scn"
	return stem + ".scn" if ResourceLoader.exists(stem + ".scn") else raw




const OFF_ROAD: = 2.2
static var old_road_wrecks: = UserArgs.args.has("--oldroadwrecks")



static func clear_roads() -> bool:
	return OneMapFront.on and not old_road_wrecks



func _wreck(at: Vector2, along: Vector2) -> bool:


	if not _arena.dress_ok(Vector3(at.x, 0.0, at.y)):
		return false
	var x_axis: bool = absf(along.x) >= absf(along.y)
	var spec: Dictionary = _pick_model(false)
	var yaw: = 0.0 if x_axis else PI * 0.5
	if along.x < 0.0 or along.y < 0.0:
		yaw += PI




	if _place_vehicle(spec, at, x_axis, yaw, BURNT_TINT, not clear_roads()).is_empty():
		return false
	_debris(at, float(spec["length"]), _painted(PAINT[_rng.randi() % PAINT.size()]))
	wrecks += 1
	scans += 1
	wreck_at.append(at)
	return true





































const HULKS: Array[Dictionary] = []


const HULK_PER: = 15000.0
const HULK_MAX: = 5










func _hulks(plan: TownPlan) -> void :
	if HULKS.is_empty() or _arena == null:
		return
	var half: float = _arena.half
	var want: = clampi(int(half * half * 4.0 / HULK_PER), 1, HULK_MAX)
	var spots: Array[Vector2] = []
	for sq in plan.squares:
		spots.append(Vector2(sq.x, sq.z))
	for j in plan.junctions:
		spots.append(j)
	if spots.is_empty():
		return
	spots.shuffle()
	var placed: = 0



	for i in mini(spots.size(), want * 8):
		if placed >= want:
			break
		var spec: Dictionary = HULKS[_rng.randi() % HULKS.size()]
		var a: = _rng.randf() * TAU
		var d: = _rng.randf_range(7.0, 15.0)
		var at: Vector2 = spots[i] + Vector2(cos(a), sin(a)) * d
		if absf(at.x) > half - 8.0 or absf(at.y) > half - 8.0\
		or not _arena.dress_ok(Vector3(at.x, 0.0, at.y)):
			continue




		var x_axis: bool = _rng.randf() < 0.5
		var yaw: float = 0.0 if x_axis else PI * 0.5
		if _rng.randf() < 0.5:
			yaw += PI
		var made: = _place_vehicle(spec, at, x_axis, yaw, BURNT_TINT)
		if made.is_empty():
			continue


		_debris(at, float(spec["length"]) * 0.6, _mat_burnt)
		hulks += 1
		placed += 1










func _pick_model(allow_lorry: bool) -> Dictionary:
	if allow_lorry and _rng.randf() < LORRY_SHARE:
		var lorries: Array[Dictionary] = []
		for m in CAR_MODELS:
			if m["lorry"]:
				lorries.append(m)
		if not lorries.is_empty():
			return lorries[_rng.randi() % lorries.size()]
	var cars: Array[Dictionary] = []
	for m in CAR_MODELS:
		if not m["lorry"]:
			cars.append(m)
	return cars[_rng.randi() % cars.size()]














const LORRY_SHARE: = 0.2


















const BURNT_TINT: = Color(0.34, 0.315, 0.295)

















func _place_vehicle(spec: Dictionary, at: Vector2, x_axis: bool, yaw: float, 
		tint: Color, on_road: = true, ask: = true) -> Dictionary:
	var size: = model_size(spec)
	var fp: = Vector2(size.x, size.y) if x_axis else Vector2(size.y, size.x)
	var rect: = Rect2(at.x - fp.x * 0.5, at.y - fp.y * 0.5, fp.x, fp.y)


	if ask and not _arena.ground_free(rect, 0.35, on_road):
		return {}
	_arena.reserve(rect)





	var box_id: int = _arena.add_box(Vector3(at.x, 0.0, at.y), 
		Vector3(fp.x, HULL_H, fp.y), _mat_body, {"dress": false})
	hulls.append(rect)

	var scale: float = float(spec["length"]) / float(spec["src_len"])


	var node: Node3D = null
	if not spec.has("city_car"):
		node = _place_model(spec, scale, Vector3(at.x, 0.0, at.y), 
			Basis(Vector3.UP, yaw))
		if node == null:
			return {}
		if tint != Color.WHITE:
			_tint(node, tint)




		SnowCap.apply(node, _arena != null
			and int(_arena.get("style")) == MatchConfig.Style.SNOW)





	var upper: StaticBody3D = null
	var height: float = float(spec["src_height"]) * scale
	if height > HULL_H:
		upper = _arena.add_collider(
			Vector3(at.x, HULL_H + (height - HULL_H) * 0.5, at.y), 
			Vector3(fp.x, height - HULL_H, fp.y))
	return {"node": node, "box": box_id, "upper": upper, "rect": rect, 
		"fp": fp}




























const CAR_GAP: = Vector2(1.9, 5.4)









const CAR_SKIP: = 0.5

const CAR_JUNCTION: = 7.5


const LANE_MIN: = 2.9

const CAR_PAD: = 0.12









const CAR_BLAST: = 1.25
const CAR_POWER: = 0.55



func _parked_row(r, dir: Vector2, side: Vector2, run: float) -> void :
	if run < 16.0:
		return







	if absf(dir.x) < 0.985 and absf(dir.y) < 0.985:
		return
	var x_axis: bool = absf(dir.x) >= absf(dir.y)




	var thinnest: = INF
	for m in CAR_MODELS:
		if not m["lorry"]:
			thinnest = minf(thinnest, model_size(m).y)
	var sides: Array = [-1.0, 1.0]
	if r.width - 2.0 * (thinnest + CAR_PAD) < LANE_MIN:
		if r.width - (thinnest + CAR_PAD) < LANE_MIN:
			return
		sides = [1.0 if _rng.randf() < 0.5 else -1.0]
	var both: bool = sides.size() > 1

	for sgn: float in sides:
		var at: = _rng.randf_range(2.0, 9.0)
		while at < run - 6.0:
			var spec: = _pick_model(true)
			var size: = model_size(spec)




			var rows: float = 2.0 if both else 1.0
			if r.width - rows * (size.y + CAR_PAD) < LANE_MIN:
				spec = _pick_model(false)
				size = model_size(spec)
			if at + size.x > run - 4.0:
				break
			if _rng.randf() > CAR_SKIP:
				var mid: float = at + size.x * 0.5
				var out: float = r.width * 0.5 - (size.y + CAR_PAD) * 0.5 - 0.1
				var p: Vector2 = r.a + dir * mid + side * (sgn * out)
				_parked_car(p, spec, x_axis, _rng.randf() < WRECK_SHARE)
			at += size.x + _rng.randf_range(CAR_GAP.x, CAR_GAP.y)









const WRECK_SHARE: = 0.16



func _parked_car(at: Vector2, spec: Dictionary, x_axis: bool, 
		burnt: = false) -> void :


	if _plan != null:
		for j in _plan.junctions:
			if j.distance_squared_to(at) < CAR_JUNCTION * CAR_JUNCTION:
				return




	var yaw: = 0.0 if x_axis else PI * 0.5
	if _rng.randf() < 0.5:
		yaw += PI
	var tint: Color = CAR_TINT[_rng.randi() % CAR_TINT.size()]
	if burnt:
		tint = Color(tint.r * BURNT_TINT.r, tint.g * BURNT_TINT.g, 
			tint.b * BURNT_TINT.b)
	var made: = _place_vehicle(spec, at, x_axis, yaw, tint)
	if made.is_empty():
		return

	if burnt:





		_scorch(Vector3(at.x, 0.0, at.y))
		wrecks += 1
		return
	made["at"] = Vector3(at.x, 0.0, at.y)
	made["tint"] = tint
	made["size"] = model_size(spec)
	live_cars.append(made)
	parked += 1



















func blast(at: Vector3, radius: float, power: float, ramming: = false) -> Array[Dictionary]:
	if cars != null:
		return cars.blast(at, radius, power, ramming)
	var gone: Array[Dictionary] = []
	if power < CAR_POWER or live_cars.is_empty():
		return gone
	var reach: = radius * CAR_BLAST
	var keep: Array[Dictionary] = []
	for c in live_cars:







		var node = c.get("node")
		if node == null or not is_instance_valid(node):
			continue
		var d: Vector3 = c.at - at
		d.y = 0.0


		var near: float = maxf(d.length() - float((c.size as Vector2).x) * 0.42, 0.0)
		if near > reach:
			keep.append(c)
			continue
		gone.append(_burn_car(c))
		burned += 1
	live_cars = keep
	return gone



























func _burn_car(c: Dictionary) -> Dictionary:






	var node = c.get("node")
	if node != null and is_instance_valid(node):
		(node as Node).queue_free()





	var upper = c.get("upper")
	if upper != null and is_instance_valid(upper):
		(upper as Node).queue_free()

	var rect: Rect2 = _arena.remove_box(int(c.get("box", -1)))
	_husk(c.at, c.get("fp", Vector2(4.4, 2.0)))
	_scorch(c.at)
	return {"at": c.at, "box": int(c.get("box", -1)), "rect": rect}











func _husk(at: Vector3, fp: Vector2) -> void :
	var n: = clampi(int(fp.x * fp.y * 0.55), 4, 9)
	for i in n:
		var u: = _rng.randf_range(-0.42, 0.42)
		var v: = _rng.randf_range(-0.4, 0.4)
		var p: = Vector2(at.x + fp.x * u, at.z + fp.y * v)
		var h: = _rng.randf_range(0.14, HUSK_MAX)
		var sz: = Vector3(_rng.randf_range(0.5, 1.5), h, 
			_rng.randf_range(0.4, 1.1))
		_arena.add_decor(Vector3(p.x, h * 0.5 - 0.03, p.y), sz, _mat_burnt, 
			Basis(Vector3.UP, _rng.randf_range(-0.5, 0.5))
				* Basis(Vector3.RIGHT, _rng.randf_range(-0.16, 0.16)))





const HUSK_MAX: = 0.28



func _scorch(at: Vector3) -> void :
	for i in _rng.randi_range(3, 6):
		var a: = _rng.randf() * TAU
		var d: = _rng.randf_range(1.4, 3.6)
		var p: = Vector2(at.x + cos(a) * d, at.z + sin(a) * d)
		var sz: = Vector3(_rng.randf_range(0.3, 0.75), _rng.randf_range(0.05, 0.14), 
			_rng.randf_range(0.25, 0.6))
		_arena.add_decor(Vector3(p.x, sz.y * 0.5, p.y), sz, 
			_mat_burnt if i % 2 == 0 else _mat_rust, 
			Basis(Vector3.UP, _rng.randf() * TAU))









func _place_model(spec: Dictionary, scale: float, origin: Vector3, 
		basis: Basis) -> Node3D:
	var packed: = load(_model_path(spec)) as PackedScene
	if packed == null:
		push_warning("Could not load vehicle model: %s" % spec["path"])
		return null
	var car: = packed.instantiate() as Node3D
	if car == null:
		push_warning("Vehicle scene has no 3D root: %s" % spec["path"])
		return null
	car.name = "Car"


	var model_basis: = basis * Basis(Vector3.UP, float(spec["turn"]))
	var ground_lift: = - float(spec["src_floor"]) * scale





	var centre_offset: = basis * Vector3(float(spec["mid_along"]) * scale, 
		0.0, float(spec["mid_across"]) * scale)
	car.transform = Transform3D(model_basis.scaled(Vector3.ONE * scale), 
		origin - centre_offset + Vector3.UP * ground_lift)
	_arena.add_child(car)
	return car













































const CAR_LIFT: = 1.85




const CAR_TINT: = [
	Color(1.0, 1.0, 1.0), 
	Color(0.62, 0.72, 0.98), 
	Color(0.98, 0.62, 0.55), 
	Color(0.66, 0.86, 0.7), 
	Color(0.96, 0.86, 0.6), 
	Color(0.8, 0.82, 0.88), 
	Color(0.44, 0.46, 0.52), 
	Color(0.92, 0.92, 0.94), 
	Color(0.86, 0.72, 0.58), 
]







var _tint_cache: = {}








func _tint(node: Node, tint: Color) -> void :
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		var mi: = c as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src: = mi.mesh.surface_get_material(i) as BaseMaterial3D
			if src == null:
				continue
			mi.set_surface_override_material(i, _tint_mat(src, tint))


func _tint_mat(src: BaseMaterial3D, tint: Color) -> BaseMaterial3D:
	var key: = "%d:%d" % [src.get_instance_id(), hash(tint)]
	var have: BaseMaterial3D = _tint_cache.get(key)
	if have != null:
		return have



	var m: = src.duplicate() as BaseMaterial3D
	m.albedo_color = Color(
		src.albedo_color.r * tint.r * CAR_LIFT, 
		src.albedo_color.g * tint.g * CAR_LIFT, 
		src.albedo_color.b * tint.b * CAR_LIFT, 
		src.albedo_color.a)


	m.roughness = maxf(src.roughness, 0.74)
	m.metallic = minf(src.metallic, 0.14)
	_tint_cache[key] = m
	return m










func _debris(at: Vector2, len: float, body: StandardMaterial3D) -> void :
	var scatter: = func() -> Vector2:
		var a: = _rng.randf() * TAU
		return at + Vector2(cos(a), sin(a)) * _rng.randf_range(len * 0.55, len * 1.25)


	if _rng.randf() < 0.55:
		var p: Vector2 = scatter.call()
		if _arena.ground_free(Rect2(p.x - 0.5, p.y - 0.5, 1.0, 1.0), 0.2, true):
			var r: = _rng.randf_range(0.34, 0.42)
			var w: = _rng.randf_range(0.24, 0.32)
			var mesh: = VehicleMesh.loose_wheel(r, w, _vehicle_mats(body), _rng)


			var lie: = Basis(Vector3.UP, _rng.randf_range(0.0, TAU))\
			* Basis(Vector3.RIGHT, PI * 0.5)
			_arena.add_mesh(mesh, Transform3D(lie, 
				Vector3(p.x, w * 0.5, p.y)))


	if _rng.randf() < 0.42:
		var p: Vector2 = scatter.call()
		if _arena.ground_free(Rect2(p.x - 0.7, p.y - 0.7, 1.4, 1.4), 0.2, true):
			_decor(Vector3(p.x, 0.07, p.y), 
				Vector3(_rng.randf_range(0.95, 1.3), 0.1, 
					_rng.randf_range(0.7, 0.95)), 
				Basis(Vector3.UP, _rng.randf_range(0.0, PI)), body)

	for i in _rng.randi_range(2, 4):
		var p: Vector2 = scatter.call()
		var rect: = Rect2(p.x - 0.5, p.y - 0.5, 1.0, 1.0)
		if not _arena.ground_free(rect, 0.2, true):
			continue
		var h: = _rng.randf_range(0.22, 0.52)
		var sz: = Vector3(_rng.randf_range(0.5, 1.1), h, _rng.randf_range(0.4, 0.9))
















		if h > COVER_MIN:
			_arena.add_box(Vector3(p.x, 0.0, p.y), sz, _mat_rust, {"dress": false})










		_arena.add_decor(Vector3(p.x, h * 0.5 - 0.04, p.y), sz, _mat_rust, 
			Basis(Vector3.UP, _rng.randf_range(-0.4, 0.4))
				* Basis(Vector3.RIGHT, _rng.randf_range(-0.14, 0.14)))











func build_row(parent: Node3D, origin: Vector3, map_seed: int) -> void :
	_rng.seed = map_seed
	_make_materials()
	for i in CAR_MODELS.size():
		var spec: Dictionary = CAR_MODELS[i]
		var scale: float = float(spec["length"]) / float(spec["src_len"])
		var yaw: = 0.0 if i % 2 == 0 else PI * 0.5
		var packed: = load(_model_path(spec)) as PackedScene
		if packed == null:
			push_warning("Could not load vehicle model: %s" % spec["path"])
			continue
		var car: = packed.instantiate() as Node3D
		if car == null:
			continue
		var row: = floori(float(i) / 2.0)
		var col: = i % 2
		var basis: = Basis(Vector3.UP, yaw)
		var centre_offset: = basis * Vector3(float(spec["mid_along"]) * scale, 
			0.0, float(spec["mid_across"]) * scale)
		var at: = origin + Vector3(float(col) * 11.0 - 5.5, 0.0, 
			float(row) * 9.0 - 9.0)
		car.transform = Transform3D(
			(basis * Basis(Vector3.UP, float(spec["turn"]))).scaled(
				Vector3.ONE * scale), 
			at - centre_offset + Vector3.UP * - float(spec["src_floor"]) * scale)
		parent.add_child(car)



		_tint(car, CAR_TINT[(i * 3 + 1) % CAR_TINT.size()])




func _vehicle_mats(body: StandardMaterial3D) -> Dictionary:
	return {
		"body": body, 
		"glass": _mat_glass, 
		"tyre": _mat_tyre, 
		"trim": _mat_steel, 
		"dark": _mat_dark, 
	}











func _stall(at: Vector2, face: Vector2) -> void :
	if not _arena.dress_ok(Vector3(at.x, 0.0, at.y)):
		return
	var x_axis: bool = absf(face.y) >= absf(face.x)
	var w: = _rng.randf_range(2.4, 3.4)
	var d: = _rng.randf_range(0.85, 1.15)
	var fp: = Vector2(w, d) if x_axis else Vector2(d, w)
	var rect: = Rect2(at.x - fp.x * 0.5, at.y - fp.y * 0.5, fp.x, fp.y)
	if not _arena.ground_free(rect, 0.6):
		return
	_arena.reserve(rect)

	_arena.add_box(Vector3(at.x, 0.0, at.y), Vector3(fp.x, COUNTER_H, fp.y), 
		_mat_timber, {"dress": false})
	hulls.append(rect)

	var basis: = Basis(Vector3.UP, 0.0 if x_axis else PI * 0.5)
	var base: = Vector3(at.x, 0.0, at.y)
	var o: = func(along: float, out: float, up: float) -> Vector3:
		return base + basis * Vector3(along, up, out)



	for i in _rng.randi_range(2, 4):
		var s: = _rng.randf_range(0.22, 0.4)
		_decor(o.call(_rng.randf_range( - w * 0.4, w * 0.4), 
			_rng.randf_range( - d * 0.25, d * 0.25), COUNTER_H + s * 0.5), 
			Vector3(s, s, s), basis, _mat_canvas if i % 2 == 0 else _mat_rust)


	var post_h: = 2.35
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_decor(o.call(sx * w * 0.46, sz * (d * 0.5 + 0.3), post_h * 0.5), 
				Vector3(0.09, post_h, 0.09), basis, _mat_timber)
	stalls += 1
	var sag: = deg_to_rad(_rng.randf_range(-9.0, 9.0))
	_decor(o.call(0.0, 0.1, post_h + 0.04), 
		Vector3(w * 1.02, 0.06, d * 2.0 + 0.6), 
		basis * Basis(Vector3.RIGHT, sag), _mat_canvas)










func _sandbags(at: Vector2) -> void :
	if not _arena.dress_ok(Vector3(at.x, 0.0, at.y)):
		return
	var q: = _rng.randi_range(0, 3)
	var dx: float = 1.0 if q < 2 else -1.0
	var dz: float = 1.0 if q % 2 == 0 else -1.0










	var back: = TownPlan.STREET_W * 0.5 - _rng.randf_range(0.3, 0.9)
	var c: = at + Vector2(dx, dz) * back






	var arm_a: = _rng.randf_range(2.6, 4.4)
	var arm_b: = _rng.randf_range(2.2, 3.8)
	var rect: = Rect2(minf(c.x, c.x + dx * arm_a) - 0.6, 
		minf(c.y, c.y + dz * arm_b) - 0.6, arm_a + 1.2, arm_b + 1.2)
	if not _arena.ground_free(rect, 0.4, true):
		return
	_arena.reserve(rect)

	_bag_run(Vector2(c.x + dx * arm_a * 0.5, c.y), Vector2(arm_a, 0.7))
	_bag_run(Vector2(c.x, c.y + dz * arm_b * 0.5), Vector2(0.7, arm_b))
	nests += 1
	bags_at.append(c)





func _bag_run(at: Vector2, fp: Vector2) -> void :
	_arena.add_box(Vector3(at.x, 0.0, at.y), Vector3(fp.x, BAG_H, fp.y), 
		_mat_bag, {"dress": false})

	var along_x: bool = fp.x >= fp.y
	var run: float = fp.x if along_x else fp.y
	var courses: = 3
	var bag: = 0.46
	for course in courses:
		var y: = (course + 0.5) * (BAG_H / float(courses))


		var phase: float = 0.0 if course % 2 == 0 else bag * 0.5
		var n: = int(floor((run - phase) / bag))
		for i in n:
			var u: = - run * 0.5 + phase + (i + 0.5) * bag
			var p: = Vector2(at.x + u, at.y) if along_x else Vector2(at.x, at.y + u)
			var s: = Vector3(bag * 0.92, BAG_H / float(courses) * 0.94, fp.y * 0.92)\
			if along_x else Vector3(fp.x * 0.92, BAG_H / float(courses) * 0.94, bag * 0.92)
			var mi: MeshInstance3D = _arena.add_decor(Vector3(p.x, y, p.y), s, 
				_mat_bag, Basis(Vector3.UP, _rng.randf_range(-0.06, 0.06)))
			mi.scale = Vector3(1.0, _rng.randf_range(0.92, 1.06), 1.0)




func _prop(at: Vector3, size: Vector3, basis: Basis, mat: Material) -> void :
	_arena.add_prop(at, size, mat, basis)


func _decor(at: Vector3, size: Vector3, basis: Basis, mat: Material) -> void :
	_arena.add_decor(at, size, mat, basis)


func _make_materials() -> void :
	_mat_body = _mat(Color(0.255, 0.267, 0.263), 0.72)





	_mat_burnt = _mat(Color(0.286, 0.259, 0.235), 0.94)
	_mat_rust = _mat(Color(0.36, 0.235, 0.155), 0.96)
	_mat_glass = _mat(Color(0.1, 0.118, 0.126), 0.28)
	_mat_glass.metallic = 0.15
	_mat_tyre = _mat(Color(0.088, 0.086, 0.088), 0.98)
	_mat_dark = _mat(Color(0.105, 0.098, 0.092), 0.99)
	_mat_steel = _mat(Color(0.322, 0.31, 0.294), 0.68)
	_mat_steel.metallic = 0.35
	_mat_canvas = _mat(Color(0.706, 0.639, 0.502), 0.94)
	_mat_timber = _mat(Color(0.404, 0.318, 0.224), 0.95)
	_mat_bag = _mat(Color(0.639, 0.596, 0.463), 0.97)






func _painted(c: Color) -> StandardMaterial3D:
	var k: = _rng.randf_range(0.82, 1.1)
	return _mat(Color(clampf(c.r * k, 0.0, 1.0), clampf(c.g * k, 0.0, 1.0), 
		clampf(c.b * k, 0.0, 1.0)), _rng.randf_range(0.7, 0.92))


func _mat(c: Color, rough: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = 0.0
	return m


func summary() -> String:
	if city:
		return "%d parked, %d wrecks, %d hulks, %d sandbag positions" % [
			parked, wrecks, hulks, nests]

	return "%d wrecks, %d stalls, %d hulks, %d sandbag positions%s" % [
		wrecks, stalls, hulks, nests, ", %d of the city's cars" % cars.count if cars != null else ""]
