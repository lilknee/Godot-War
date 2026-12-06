class_name CityCars
extends Node3D

















































































const DIR: = "res://Assets/CityCars/"
const NAMES: Array[String] = ["car1", "car2", "car3"]
const SHADER: = "res://shaders/city_car.gdshader"

const REAL_EAST: = preload("res://scripts/world/real_east.gd")


static var old: = UserArgs.args.has("--oldcitycars")

static var alarms: = not UserArgs.args.has("--nocaralarm")

static var alarm_test: = UserArgs.args.has("--caralarmtest")


static var logging: = UserArgs.args.has("--log")

enum State{PARKED, WRECK, CRUSHED, GONE}



enum How{MARK, BURST, CRUSH, GONE}


const MAX: = 44
const GROUND_A_CAR: = 2400.0


const STOP_GAP: = Vector2(12.0, 40.0)
const SKIP: = 0.25
const PAIR: = 0.28
const PAIR_GAP: = Vector2(1.3, 2.8)


const VERGE_EVERY: = 95.0
const VERGE_OFF: = 1.0

const YARD_CHANCE: = 0.55
const YARD_OFF: = 0.45

const VAN_SHARE: = 0.22

const WRECK_SHARE: = 0.14

const ALARM_CHANCE: = 0.22
const ALARM_SECS: = Vector2(12.0, 20.0)
const ALARM_MAX: = 3
const QUIET_S: = 40.0
const QUIET_AFTER_S: = 30.0

const SHAKE: = 2.2

const HEAVY_ENERGY: = 7.0
const HEAVY_HITS: = 14


const ALARM_ZOOM: = Vector2(12.0, 26.0)
const ALARM_NEAR: = 30.0
const ALARM_STEM: = "car_alarm"


const FLAT_H: = 0.26
const FLAT_SPREAD: = Vector2(1.03, 1.1)
const CELL: = 4.0

static var _models: Array[Dictionary] = []
static var _models_state: = -1

var count: = 0
var at: = PackedVector3Array()
var yaw: = PackedFloat32Array()
var model: = PackedByteArray()
var paint: = PackedByteArray()
var state: = PackedByteArray()

var burn: = PackedByteArray()
var hits: = PackedInt32Array()
var box: = PackedInt32Array()
var rects: Array[Rect2] = []
var tall: = PackedFloat32Array()


var offered: = 0
var writes: = 0
var wrecked: = 0
var flattened: = 0
var alarms_started: = 0
var alarms_refused: = 0
var alarm_ticks: = 0

var alarm_log: Array = []

var _arena: Node = null
var _props: StreetProps = null
var _game: Node = null
var _rng: = RandomNumberGenerator.new()
var _winter: = false
var _upper: Array = []
var _slot: = PackedInt32Array()
var _quiet_until: = PackedInt64Array()
var _alarm_until: = PackedInt64Array()
var _mm: Array[MultiMesh] = []
var _cells: = {}


var _keep: Array = []
var _keep_rects: Array[Rect2] = []

var _sounding: Array = []
var _timer: Timer = null



static func use() -> bool:
	return not old and _load()


static func _load() -> bool:
	if _models_state >= 0:
		return _models_state == 1
	_models_state = 0
	var got: Array[Dictionary] = []
	for n in NAMES:
		var mp: = DIR + n + ".res"
		var pp: = DIR + n + "_albedo.png"
		var kp: = DIR + n + "_mask.png"
		if not ResourceLoader.exists(mp) or not ResourceLoader.exists(pp) or not ResourceLoader.exists(kp):
			push_warning("CityCars: %s is not baked (tools/blender/bake_city_cars.py, tools/bake_city_cars.gd); the scans stand in." % n)
			return false
		var mesh: = load(mp) as ArrayMesh
		if mesh == null or not mesh.has_meta("foot"):
			push_warning("CityCars: %s holds no measured car." % mp)
			return false
		got.append({"mesh": mesh, "foot": mesh.get_meta("foot") as Vector2, "height": float(mesh.get_meta("height")), 
			"lamps": mesh.get_meta("lamps", PackedVector3Array()), "paint": load(pp), "mask": load(kp), 
			"paints": (mesh.get_meta("colours", PackedStringArray()) as PackedStringArray).size()})
	_models = got
	_models_state = 1
	return true



static func release() -> void :
	_models.clear()
	_models_state = -1


static func model_count() -> int:
	return _models.size() if _load() else 0




static func spec(m: int) -> Dictionary:
	var d: Dictionary = _models[m]
	var f: Vector2 = d.foot
	return {"city_car": m, "src_len": f.x, "src_wide": f.y, "src_height": float(d.height), "src_floor": 0.0, 
		"mid_along": 0.0, "mid_across": 0.0, "turn": 0.0, "length": f.x, "lorry": m == 2}


static func mesh_of(m: int) -> ArrayMesh:
	return _models[m].mesh


static func lamps_of(m: int) -> PackedVector3Array:
	return _models[m].lamps



static func cap(area: float) -> int:
	return clampi(int(area / GROUND_A_CAR), 6, MAX)



static func block_city(arena) -> CityPlan:
	if arena == null:
		return null
	var plan = arena.get("plan")
	if plan == null:
		return null
	var f = plan.farm
	return f as CityPlan if f is CityPlan and not (f as CityPlan).as_town else null




static func wanted(arena) -> bool:
	return use() and (bool(arena.get("is_city")) or block_city(arena) != null or village_of(arena) != null)



static func village_of(arena) -> VillagePlan:
	if arena == null or not REAL_EAST.village_cars(arena):
		return null
	var plan = arena.get("plan")
	if plan == null or not (plan.farm is VillagePlan):
		return null
	return plan.farm as VillagePlan





func park(props: StreetProps, arena: Node, plan: TownPlan, map_seed: int) -> void :
	_props = props
	_arena = arena
	_rng.seed = map_seed ^ 1130459763
	_winter = int(arena.get("style")) == MatchConfig.Style.SNOW
	var spots: Array[Dictionary] = []
	var most: = 0
	_flag_ground(arena, plan)
	if bool(arena.get("is_city")):
		for r in plan.roads:
			_row(r, spots)
		var half: = float(arena.get("half"))
		most = cap(half * half * 4.0)
	elif village_of(arena) != null:
		_park_village(village_of(arena), plan, spots)
		_commit()
		return
	else:
		var cp: = block_city(arena)
		if cp == null:
			return
		var reach: = cp.radius * cp.radius
		for r in plan.roads:
			if r.kind == TownPlan.Road.Kind.PATH:
				if not r.drawn and ((r.a + r.b) * 0.5).distance_squared_to(cp.centre) < reach:
					_yard(r, spots)
			elif r.kind != TownPlan.Road.Kind.HIGHWAY\
			and ((r.a + r.b) * 0.5).distance_squared_to(cp.centre) < reach:
				_verge(r, spots)
		most = cap(PI * reach)
	offered = spots.size()



	var order: = PackedInt32Array()
	for i in spots.size():
		order.append(i)
	for i in range(order.size() - 1, 0, -1):
		var j: = _rng.randi_range(0, i)
		var t: = order[i]
		order[i] = order[j]
		order[j] = t
	var paths: Array = []
	for r in plan.roads:
		if r.kind == TownPlan.Road.Kind.PATH:
			paths.append(r)
	for i in order:
		if count >= most:
			break
		_park_one(spots[i], plan, paths)
	_commit()



func _flag_ground(arena: Node, plan: TownPlan) -> void :
	_keep.clear()
	_keep_rects.clear()
	var post: = CapturePost.FOOT_R + 2.0
	for f: Vector3 in arena.get("flags"):
		_keep.append([Vector2(f.x, f.z), post])
	var farm = plan.farm
	if farm is OneMapPlan:
		for s in (farm as OneMapPlan).flag_sites:
			_keep.append([s.at as Vector2, maxf(post, float(s.keep_r()) + 3.0)])
	if farm is CityPlan:
		var cp: = farm as CityPlan
		if CityAssault.on:

			for a in cp.flag_points():
				_keep.append([a, post])
		for room: Rect2 in cp.keep_off:
			_keep_rects.append(room)



func _row(r, spots: Array[Dictionary]) -> void :
	if r.kind == TownPlan.Road.Kind.PATH:
		return
	var d: Vector2 = r.b - r.a
	var run: = d.length()
	if run < 16.0:
		return
	var dir: = d / run

	if absf(dir.x) < 0.985 and absf(dir.y) < 0.985:
		return
	var side: = Vector2( - dir.y, dir.x)
	var x_axis: bool = absf(dir.x) >= absf(dir.y)
	var thinnest: = INF
	for m in _models.size():
		thinnest = minf(thinnest, (_models[m].foot as Vector2).y)
	var pad: = StreetProps.CAR_PAD
	var sides: Array = [-1.0, 1.0]
	if r.width - 2.0 * (thinnest + pad) < StreetProps.LANE_MIN:
		if r.width - (thinnest + pad) < StreetProps.LANE_MIN:
			return
		sides = [1.0 if _rng.randf() < 0.5 else -1.0]
	var rows: float = float(sides.size())
	var along: = _rng.randf_range(4.0, STOP_GAP.y)
	while along < run - 6.0:
		var n: = 2 if _rng.randf() < PAIR else 1
		var sgn: float = sides[_rng.randi() % sides.size()]
		var skip: = _rng.randf() < SKIP
		for k in n:
			var m: = _pick((r.width - rows * pad - StreetProps.LANE_MIN) / rows)
			var size: Vector2 = _models[m].foot
			if along + size.x > run - 4.0:
				break
			if not skip:
				var out: float = r.width * 0.5 - (size.y + pad) * 0.5 - 0.1
				_offer(spots, r.a + dir * (along + size.x * 0.5) + side * (sgn * out), m, x_axis, true)
				spots[spots.size() - 1]["road"] = r
			along += size.x + _rng.randf_range(PAIR_GAP.x, PAIR_GAP.y)
		along += _rng.randf_range(STOP_GAP.x, STOP_GAP.y)




func _verge(r, spots: Array[Dictionary]) -> void :
	var d: Vector2 = r.b - r.a
	var run: = d.length()
	if run < 7.0:
		return
	var dir: = d / run
	if absf(dir.x) < 0.985 and absf(dir.y) < 0.985:
		return
	var side: = Vector2( - dir.y, dir.x)
	var x_axis: bool = absf(dir.x) >= absf(dir.y)
	for sgn: float in [-1.0, 1.0]:
		if _rng.randf() >= run / VERGE_EVERY:
			continue
		var along: = _rng.randf_range(0.0, run)
		var n: = 2 if _rng.randf() < PAIR else 1
		for k in n:
			var m: = _pick(INF)
			var size: Vector2 = _models[m].foot
			var out: float = r.width * 0.5 + VERGE_OFF + size.y * 0.5
			_offer(spots, r.a + dir * along + side * (sgn * out), m, x_axis, false)
			along += size.x + _rng.randf_range(PAIR_GAP.x, PAIR_GAP.y)





func _yard(r, spots: Array[Dictionary]) -> void :
	if r.width < BlockGround.WALK_W - 0.05:
		return
	var d: Vector2 = r.b - r.a
	var run: = d.length()
	if run < 14.0:
		return
	var dir: = d / run
	if absf(dir.x) < 0.985 and absf(dir.y) < 0.985:
		return
	var side: = Vector2( - dir.y, dir.x)
	var x_axis: bool = absf(dir.x) >= absf(dir.y)
	var n: = (1 if _rng.randf() < YARD_CHANCE else 0) + (1 if run > 40.0 and _rng.randf() < 0.35 else 0)
	for k in n:
		var m: = _pick(INF)
		var size: Vector2 = _models[m].foot
		var along: = _rng.randf_range(size.x * 0.5 + 1.0, run - size.x * 0.5 - 1.0)
		var out: float = r.width * 0.5 + YARD_OFF + size.y * 0.5
		var first: = 1.0 if _rng.randf() < 0.5 else -1.0

		_offer(spots, r.a + dir * along + side * (first * out), m, x_axis, false, 
			r.a + dir * along - side * (first * out))



















const VILLAGE_REACH: = 0.58
const VILLAGE_EVERY: = 11.0
const VILLAGE_MOST: = Vector2i(5, 10)
const STREET_SHARE: = 0.5


const DRIVE_IN: = 0.9


const DRIVE_STEP: = 2.0
const DRIVE_STEPS: = 5
const FENCE_GAP: = 0.35

const GATE_CLEAR: = 0.6


func _park_village(v: VillagePlan, plan: TownPlan, spots: Array[Dictionary]) -> void :



	if EastTowns.active() and v is OneMapPlan:


		var towns: = _east_towns(v as OneMapPlan)
		var spots_of: Array = []
		for town: Array in towns:
			var own: Array[Dictionary] = []
			_village_spots(v, plan, own, town[0], float(town[1]) * EAST_REACH)
			offered += own.size()
			spots_of.append(own)
		var carry: = 0
		for pass_n in 2:
			for ti in towns.size():
				var want: int = (int(towns[ti][2]) if pass_n == 0 else 0) + carry
				if want <= 0:
					continue
				var before: = count
				_park_spots(spots_of[ti], want, plan)
				carry = want - (count - before)
		_tell_village()
		return
	_village_spots(v, plan, spots)
	offered = spots.size()
	var most: = clampi(roundi(v.radius / VILLAGE_EVERY), VILLAGE_MOST.x, VILLAGE_MOST.y)
	_park_spots(spots, most, plan)
	_tell_village()




const EAST_REACH: = 2.2




func _east_towns(p: OneMapPlan) -> Array:
	var out: Array = []
	var f = FrontStage.front
	var nat = f.nature if f != null else null
	var mid_cars: = 0
	if nat != null and FrontStage.sector >= 0:
		mid_cars = int(nat.town_of(FrontStage.sector).get("cars", 0))
	out.append([p.centre, p.radius, mid_cars])
	for st: Array in p.stamps:
		var sv: VillagePlan = st[0]
		var cars: = int(nat.town_of(int(st[2])).get("cars", 0)) if nat != null else 0
		out.append([(st[1] as Vector2) + sv.centre, sv.radius, cars])
	return out




func _park_spots(spots: Array[Dictionary], most: int, plan: TownPlan) -> void :
	var order: = PackedInt32Array()
	for i in spots.size():
		order.append(i)
	for i in range(order.size() - 1, 0, -1):
		var j: = _rng.randi_range(0, i)
		var t: = order[i]
		order[i] = order[j]
		order[j] = t
	var paths: Array = []
	for r in plan.roads:
		if r.kind == TownPlan.Road.Kind.PATH:
			paths.append(r)
	var yards: = {}
	var street: = 0
	var was: = count
	for i in order:
		if count - was >= most:
			break
		var s: Dictionary = spots[i]
		if yards.has(int(s.plot)):
			continue
		if bool(s.street) and street >= int(ceil(float(most) * STREET_SHARE)):
			continue
		var before: = count
		_park_one(s, plan, paths)
		if count > before:
			yards[int(s.plot)] = true
			if bool(s.street):
				street += 1
	streets_parked += street



var streets_parked: = 0



func _tell_village() -> void :
	var street: = streets_parked

	if logging:
		var h: = 0
		for i in count:
			h = hash([h, roundi(at[i].x * 100.0), roundi(at[i].z * 100.0), model[i], paint[i], burn[i]])
		print("[cars] the village parked %d (%d at the roadside) of %d spots: #%x" % [count, street, offered, h & 4294967295])




func _village_spots(v: VillagePlan, plan: TownPlan, spots: Array[Dictionary], at: = Vector2.INF, 
		radius: = -1.0) -> void :

	var mid: Vector2 = v.centre if at == Vector2.INF else at
	var reach: = (v.radius if radius <= 0.0 else radius) * VILLAGE_REACH
	for pi in v.plots.size():
		var p: TownPlan.Plot = v.plots[pi]
		var pd = p.dress
		if pd == null or p.square or p.park or int(pd.gate_kind) != PlotDress.Gate.VEHICLE:
			continue
		var gate: Vector2 = pd.gate_pos
		if gate.distance_to(mid) > reach:
			continue
		var front: = p.front

		var deep_x: bool = absf(front.x) > 0.5
		var along: = Vector2(0.0, 1.0) if deep_x else Vector2(1.0, 0.0)


		var m: = _pick(float(pd.gate_w) + 0.3)
		var size: Vector2 = _models[m].foot
		_offer(spots, gate - front * (DRIVE_IN + size.x * 0.5), m, deep_x, false)
		var ds: Dictionary = spots[spots.size() - 1]
		ds["plot"] = pi
		ds["street"] = false
		var alts: Array = []
		for k in range(1, DRIVE_STEPS + 1):
			alts.append(gate - front * (DRIVE_IN + DRIVE_STEP * float(k) + size.x * 0.5))
		ds["alts"] = alts


		if StreetProps.clear_roads():
			continue
		var m2: = _pick(INF)
		var size2: Vector2 = _models[m2].foot
		var first: = 1.0 if _rng.randf() < 0.5 else -1.0

		var off: = float(pd.gate_w) * 0.5 + GATE_CLEAR + size2.x * 0.5
		var s1: = _roadside(plan, gate + along * (first * off), front, along, size2)
		var s2: = _roadside(plan, gate - along * (first * off), front, along, size2)
		if s1.is_empty() and s2.is_empty():
			continue
		var side: Dictionary = s1 if not s1.is_empty() else s2
		var other: Vector2 = (s2.at as Vector2) if not s1.is_empty() and not s2.is_empty() else Vector2.INF
		_offer(spots, side.at, m2, not deep_x, true, other)
		var sp: Dictionary = spots[spots.size() - 1]
		sp["plot"] = pi
		sp["street"] = true
		sp["road"] = side.road


		sp["village"] = true

		sp["boxes"] = true




static func _same_street(q, r) -> bool:
	var dq: Vector2 = q.b - q.a
	var dr: Vector2 = r.b - r.a
	if dq.length_squared() < 0.0001 or dr.length_squared() < 0.0001:
		return false
	var nr: = dr.normalized()
	if absf(dq.normalized().dot(nr)) < 0.97:
		return false
	var across: = Vector2( - nr.y, nr.x)
	return absf((q.a - r.a).dot(across)) < 1.5 and absf((q.b - r.a).dot(across)) < 1.5



const ROADSIDE_IN: = 0.6
const ROADSIDE_MOST_IN: = 1.0









static func _roadside(plan: TownPlan, fence_pt: Vector2, front: Vector2, along: Vector2, size: Vector2) -> Dictionary:
	var best = null
	var best_d: = INF
	var best_c: = Vector2.ZERO
	var mains: Array = []
	for q in plan.roads:
		if q.kind == TownPlan.Road.Kind.PATH or q.highway:
			continue
		if float(q.width) < VillagePlan.MAIN_W - 0.05:
			continue
		var c: = Geometry2D.get_closest_point_to_segment(fence_pt, q.a, q.b)
		var d: = c.distance_to(fence_pt)
		if d < float(q.width) * 0.5 + VillagePlan.STREET_VERGE + 6.0:
			mains.append(q)
		if d < best_d and d < float(q.width) * 0.5 + VillagePlan.STREET_VERGE + 2.5:
			best = q
			best_d = d
			best_c = c
	if best == null:
		return {}

	var hw: = float(best.width) * 0.5
	var fence: = (fence_pt - best_c).dot( - front)
	if fence < hw + 0.2:
		return {}
	var mid: = minf(hw - ROADSIDE_IN + size.y * 0.5, fence - FENCE_GAP - size.y * 0.5)
	var at: = fence_pt + front * (fence - mid)

	var worst: = - INF
	for k: float in [-1.0, 1.0]:
		var corner: = at + along * (k * size.x * 0.5) + front * (size.y * 0.5)
		var near: = INF
		for q in mains:
			near = minf(near, Geometry2D.get_closest_point_to_segment(corner, q.a, q.b).distance_to(corner)
				- float(q.width) * 0.5 + hw)
		worst = maxf(worst, hw - near)
	if worst > ROADSIDE_MOST_IN:
		var ease: = worst - ROADSIDE_MOST_IN + 0.05
		if (fence - mid) - size.y * 0.5 - ease < FENCE_GAP - 0.01:
			return {}
		at -= front * ease
	return {"at": at, "road": best}


func _offer(spots: Array[Dictionary], p: Vector2, m: int, x_axis: bool, on_road: bool, either: = Vector2.INF) -> void :
	spots.append({"at": p, "model": m, "x_axis": x_axis, "flip": _rng.randf() < 0.5, "on_road": on_road, 
		"either": either, "paint": _rng.randi() % maxi(int(_models[m].paints), 1), 
		"wreck": _rng.randf() < WRECK_SHARE})




func _pick(room: float) -> int:
	if _rng.randf() < VAN_SHARE and (_models[2].foot as Vector2).y <= room:
		return 2
	return _rng.randi() % 2


func _park_one(s: Dictionary, plan: TownPlan, paths: Array) -> void :
	if _stand(s, s.at, plan, paths):
		return
	var other: Vector2 = s.either
	if other != Vector2.INF and _stand(s, other, plan, paths):
		return

	for alt: Vector2 in s.get("alts", []):
		if _stand(s, alt, plan, paths):
			return



var refused: = {}


func _no(why: StringName) -> bool:
	refused[why] = int(refused.get(why, 0)) + 1
	return false



func _stand(s: Dictionary, p: Vector2, plan: TownPlan, paths: Array) -> bool:
	for j in plan.junctions:
		if j.distance_squared_to(p) < StreetProps.CAR_JUNCTION * StreetProps.CAR_JUNCTION:
			return _no(&"junction")
	var m: int = s.model
	var sp: = spec(m)
	var size: = StreetProps.model_size(sp)
	var x_axis: bool = s.x_axis
	var fp: = Vector2(size.x, size.y) if x_axis else Vector2(size.y, size.x)
	var rect: = Rect2(p.x - fp.x * 0.5, p.y - fp.y * 0.5, fp.x, fp.y)

	for k: Array in _keep:
		if _rect_gap(rect, k[0] as Vector2) < float(k[1]):
			return _no(&"flag")
	for room in _keep_rects:
		if room.intersects(rect):
			return _no(&"room")


	for pr in paths:
		if TownPlan._road_in_rect(pr, rect, 0.25):
			return _no(&"path")


	if s.has("road"):
		for q in plan.roads:
			if q != s.road and q.kind != TownPlan.Road.Kind.PATH and TownPlan._road_in_rect(q, rect, 0.0)\
			and not (bool(s.get("village", false)) and _same_street(q, s.road)):
				return _no(&"other street")



	if ( not bool(s.on_road) or bool(s.get("boxes", false))) and _arena.has_method(&"_near_boxes"):
		var boxes_all: Array = _arena.get("boxes")
		for bi in _arena._near_boxes(Vector3(p.x, 0.0, p.y), maxf(fp.x, fp.y) * 0.5 + 0.6, boxes_all.size()):
			var o: Dictionary = boxes_all[bi]
			if bool(o.get("dead", false)) or bool(o.get("phantom", false)):
				continue
			var oc: Vector3 = o.center
			var os: Vector3 = o.size
			if Rect2(oc.x - os.x * 0.5, oc.z - os.z * 0.5, os.x, os.z).intersects(rect.grow(0.25)):
				return _no(&"solid")
	var turn: = 0.0 if x_axis else PI * 0.5
	if bool(s.flip):
		turn += PI
	var made: Dictionary = _props._place_vehicle(sp, p, x_axis, turn, Color.WHITE, bool(s.on_road))
	if made.is_empty():
		return _no(&"ground")
	var burnt: bool = s.wreck
	var i: = _add(m, int(s.paint), Vector3(p.x, 0.0, p.y), turn, made.rect as Rect2, int(made.box), 
		made.get("upper"), burnt)

	var boxes: Array = _arena.get("boxes")
	if int(made.box) >= 0 and int(made.box) < boxes.size():
		boxes[int(made.box)]["car"] = i
	if burnt:
		_props.wrecks += 1
	else:
		_props.parked += 1
	return true


func _add(m: int, layer: int, where: Vector3, turn: float, rect: Rect2, box_id: int, upper, burnt: bool) -> int:
	var i: = count
	count += 1
	at.append(where)
	yaw.append(turn)
	model.append(m)
	paint.append(layer)
	state.append(State.WRECK if burnt else State.PARKED)
	burn.append(1 if burnt else 0)
	hits.append(0)
	box.append(box_id)
	rects.append(rect)
	tall.append(float(_models[m].height))
	_upper.append(upper)
	_slot.append(0)
	_quiet_until.append(0)
	_alarm_until.append(0)
	return i




func parade(origin: Vector3, winter: bool) -> int:
	if not _load():
		return 0
	_winter = winter
	for m in _models.size():
		var foot: Vector2 = _models[m].foot
		for k in int(_models[m].paints):
			var p: = origin + Vector3(float(k) * 6.4, 0.0, float(m) * 4.4)
			_add(m, k, p, 0.0, Rect2(p.x - foot.x * 0.5, p.z - foot.y * 0.5, foot.x, foot.y), -1, null, false)
	_commit()
	return count








static func park_spots(props: StreetProps, arena: Node, spots: Array, seed_v: int) -> int:
	if props == null or spots.is_empty() or not use():
		return 0
	var cc: CityCars = props.cars
	if cc == null:
		cc = CityCars.new()
		cc.name = "CityCars"
		props.add_child(cc)
		props.cars = cc
		cc._props = props
		cc._arena = arena
		cc._winter = int(arena.get("style")) == MatchConfig.Style.SNOW
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ 1348563571
	var n: = 0
	for s: Array in spots:
		var m: = clampi(int(s[3]), 0, _models.size() - 1)
		var sp: = spec(m)
		var x_axis: bool = s[1]
		var turn: = (0.0 if x_axis else PI * 0.5) + (PI if bool(s[2]) else 0.0)
		var p: Vector2 = s[0]
		var made: Dictionary = props._place_vehicle(sp, p, x_axis, turn, Color.WHITE, true, false)
		if made.is_empty():
			continue
		var tint: = rng.randi() % maxi(int(_models[m].paints), 1)
		var i: = cc._add(m, tint, Vector3(p.x, 0.0, p.y), turn, made.rect as Rect2, int(made.box), made.get("upper"), false)
		var boxes: Array = arena.get("boxes")
		if int(made.box) >= 0 and int(made.box) < boxes.size():
			boxes[int(made.box)]["car"] = i
		props.parked += 1
		n += 1
	if n > 0:
		cc._recommit()
	return n



func _recommit() -> void :
	for ch in get_children():
		if ch is MultiMeshInstance3D and String(ch.name).begins_with("Cars"):
			remove_child(ch)
			ch.queue_free()
	_mm.clear()
	_cells.clear()
	_commit()



func _commit() -> void :
	var per: Array[int] = []
	for m in _models.size():
		per.append(0)
	for i in count:
		_slot[i] = per[model[i]]
		per[model[i]] += 1
	var shader: Shader = load(SHADER)
	for m in _models.size():
		if per[m] == 0:
			_mm.append(null)
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _models[m].mesh
		mm.instance_count = per[m]
		_mm.append(mm)
		var mat: = ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("paint", _models[m].paint)
		mat.set_shader_parameter("mask", _models[m].mask)
		mat.set_shader_parameter("snow_lie", 0.85 if _winter else 0.0)
		mat.set_shader_parameter("lamp_at", _models[m].lamps)
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Cars%d" % m
		mi.multimesh = mm
		mi.material_override = mat
		add_child(mi)
	for i in count:
		_write(i)
		var r: = rects[i].grow(0.3)
		for cx in range(floori(r.position.x / CELL), floori(r.end.x / CELL) + 1):
			for cz in range(floori(r.position.y / CELL), floori(r.end.y / CELL) + 1):
				var key: = _key(cx, cz)
				var list: PackedInt32Array = _cells.get(key, PackedInt32Array())
				list.append(i)
				_cells[key] = list


static func _key(cx: int, cz: int) -> int:
	return (cx + 8192) * 16384 + (cz + 8192)




func _write(i: int) -> void :
	var mm: = _mm[model[i]]
	if mm == null:
		return
	mm.set_instance_transform(_slot[i], instance_xf(i))
	mm.set_instance_custom_data(_slot[i], instance_data(i))
	writes += 1



func instance_xf(i: int) -> Transform3D:
	var b: = Basis(Vector3.UP, yaw[i])
	var o: = at[i]
	match int(state[i]):
		State.CRUSHED:
			b = b * Basis.from_scale(Vector3(FLAT_SPREAD.x, FLAT_H / float(_models[model[i]].height), FLAT_SPREAD.y))
		State.GONE:


			b = Basis.from_scale(Vector3.ONE * 0.0001)
			o = Vector3(o.x, -40.0, o.z)
	return Transform3D(b, o)




func instance_data(i: int) -> Color:
	var look: = float(burn[i])
	if state[i] == State.CRUSHED:
		look = 4.0 if burn[i] > 0 else 3.0
	return Color(float(paint[i]), look, 1.0 if _alarm_until[i] > 0 else 0.0, fposmod(float(i) * 0.6180339, 1.0))







func blast(where: Vector3, radius: float, power: float, ramming: = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if count == 0 or Net.puppet():
		return out
	var reach: = radius * StreetProps.CAR_BLAST
	var far: = radius * SHAKE + 3.0
	for i in count:
		var s: = int(state[i])
		if s == State.GONE or s == State.CRUSHED:
			continue
		var d: = at[i] - where
		d.y = 0.0
		var gap: = d.length()
		if gap > far:
			continue
		if ramming:

			if power < StreetProps.CAR_POWER or _rect_gap(rects[i], Vector2(where.x, where.z)) > radius * 0.85:
				continue
			out.append(_crush(i))
			continue
		if s != State.PARKED:
			continue

		var near: float = maxf(gap - (_models[model[i]].foot as Vector2).x * 0.42, 0.0)
		if power >= StreetProps.CAR_POWER and near <= reach:
			_wreck(i)
			out.append({"at": at[i], "box": -1, "rect": Rect2(), "car": i})
		elif near <= radius * SHAKE:
			_shaken(i)
	return out



func round_hit(to: Vector3, cls: SoldierClass) -> void :
	if Net.puppet():
		return
	var list = _cells.get(_key(floori(to.x / CELL), floori(to.z / CELL)))
	if list == null:
		return
	for i: int in list:
		if state[i] != State.PARKED or to.y > tall[i] + 0.2:
			continue
		if not rects[i].grow(0.15).has_point(Vector2(to.x, to.z)):
			continue

		if cls != null and (cls.heavy_gun or cls.muzzle_energy >= HEAVY_ENERGY):
			hits[i] += 1
			if hits[i] >= HEAVY_HITS:
				_wreck(i)
				_burst(i)
				return
		_shaken(i)
		return



func _wreck(i: int) -> void :
	if state[i] != State.PARKED:
		return
	state[i] = State.WRECK
	burn[i] = 2
	wrecked += 1
	_note(i, "burnt out")
	if _props != null:
		_props.burned += 1
	_alarm_off(i)
	_write(i)




func _burst(i: int) -> void :
	var g: = _game_node()
	if g == null:
		return
	var spray: int = g.car_burst_seed()


	var ng = g.get("net_game")
	var nested: bool = ng != null and int(ng.mute) > 0
	NetCityCars.tell_wreck(g, i, How.BURST if (spray >= 0 and nested) else How.MARK, maxi(spray, 0))
	if spray >= 0:
		g.car_burst(at[i], spray)



func burst(i: int) -> void :
	if i >= 0 and i < count:
		_burst(i)



func _crush(i: int) -> Dictionary:
	state[i] = State.CRUSHED
	flattened += 1
	_note(i, "flattened by a hull")
	_alarm_off(i)
	var id: = box[i]
	var rect: = _retire_hull(i)
	_write(i)
	var g: = _game_node()
	if g != null:
		NetCityCars.tell_wreck(g, i, How.CRUSH, 0)
	return {"at": at[i], "box": id, "rect": rect, "car": i, "crushed": true}



func _retire_hull(i: int) -> Rect2:
	var up = _upper[i]
	if up != null and is_instance_valid(up):
		(up as Node).queue_free()
	_upper[i] = null
	var rect: = Rect2()
	if box[i] >= 0 and _arena != null:
		rect = _arena.remove_box(box[i])
	return rect




func hull_gone(i: int) -> void :
	if i < 0 or i >= count or state[i] == State.CRUSHED or state[i] == State.GONE:
		return
	state[i] = State.GONE
	if logging:

		var who: = ""
		var st: = get_stack()
		for k in range(2, mini(st.size(), 5)):
			who += ("" if who == "" else " < ") + String(st[k].get("function", "?"))
		_note(i, "its hull killed (%s)" % who)
	_alarm_off(i)
	var up = _upper[i]
	if up != null and is_instance_valid(up):
		(up as Node).queue_free()
	_upper[i] = null
	_write(i)
	var g: = _game_node()
	if g != null:
		NetCityCars.tell_wreck(g, i, How.GONE, 0)




static func clear_round(game: Node, where: Vector3, r: float) -> int:
	var arena = game.get("arena") if game != null else null
	var props = arena.get("props") if arena != null and is_instance_valid(arena) else null
	var cars = props.get("cars") if props != null and is_instance_valid(props) else null
	if cars == null or not is_instance_valid(cars):
		return 0
	return (cars as CityCars)._clear_round(Vector2(where.x, where.z), r)


func _clear_round(c: Vector2, r: float) -> int:
	var went: = 0
	for i in count:
		if state[i] == State.GONE or state[i] == State.CRUSHED or _rect_gap(rects[i], c) > r:
			continue
		_retire_hull(i)
		if state[i] != State.GONE:
			hull_gone(i)
		went += 1
	return went


func _note(i: int, what: String) -> void :
	if logging:
		print("[cars] %s car %d (%s) at (%.0f, %.0f): %s" % ["joiner" if Net.puppet() else "host", i, 
			NAMES[model[i]], at[i].x, at[i].z, what])


static func _rect_gap(r: Rect2, p: Vector2) -> float:
	var dx: = maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0)
	var dy: = maxf(maxf(r.position.y - p.y, p.y - r.end.y), 0.0)
	return Vector2(dx, dy).length()





func _shaken(i: int) -> void :
	if not alarms or state[i] != State.PARKED or _alarm_until[i] > 0:
		return
	var now: = SimClock.ms()
	if not alarm_test:
		if now < _quiet_until[i]:
			return
		_quiet_until[i] = now + int(QUIET_S * 1000.0)
		if _rng.randf() >= ALARM_CHANCE:
			return
	if _sounding.size() >= ALARM_MAX:
		alarms_refused += 1
		return
	var secs: = _rng.randf_range(ALARM_SECS.x, ALARM_SECS.y)
	sound_alarm(i, secs)
	var g: = _game_node()
	if g != null:
		NetCityCars.tell_alarm(g, i, secs)



func sound_alarm(i: int, secs: float) -> void :
	if i < 0 or i >= count or state[i] != State.PARKED or _alarm_until[i] > 0 or secs <= 0.0:
		return
	var now: = SimClock.ms()
	_alarm_until[i] = now + int(secs * 1000.0)
	_quiet_until[i] = _alarm_until[i] + int(QUIET_AFTER_S * 1000.0)
	_sounding.append([i, -1])
	alarms_started += 1
	alarm_log.append([i, secs])
	_note(i, "its alarm sounds for %.1f s" % secs)
	_write(i)
	if _timer == null:
		_timer = Timer.new()
		_timer.wait_time = 1.0 / 15.0
		_timer.timeout.connect(_tick_alarms)
		add_child(_timer)
	if _timer.is_stopped():
		_timer.start()
	_tick_alarms()



func sounding() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for s in _sounding:
		out.append(int(s[0]))
	return out



func alarm_left(i: int) -> float:
	if i < 0 or i >= count or _alarm_until[i] <= 0:
		return 0.0
	return maxf(float(_alarm_until[i] - SimClock.ms()) / 1000.0, 0.0)


func _alarm_off(i: int) -> void :
	if _alarm_until[i] <= 0:
		return
	_alarm_until[i] = 0
	for k in range(_sounding.size() - 1, -1, -1):
		if int(_sounding[k][0]) == i:
			_bed_stop(int(_sounding[k][1]))
			_sounding.remove_at(k)
	if state[i] == State.PARKED:
		_write(i)




func _tick_alarms() -> void :
	alarm_ticks += 1
	var now: = SimClock.ms()
	var audio: = _audio()
	for k in range(_sounding.size() - 1, -1, -1):
		var i: = int(_sounding[k][0])
		if now >= _alarm_until[i]:
			_alarm_off(i)
			continue
		if audio == null:
			continue
		var db: = alarm_db(audio.zoom, audio.listener_at, at[i])
		var bed: = int(_sounding[k][1])
		if bed < 0 and db > -48.0:
			bed = audio.bed_start(ALARM_STEM)
			_sounding[k][1] = bed
		if bed >= 0:
			if db <= -58.0:
				audio.bed_stop(bed, 0.35)
				_sounding[k][1] = -1
			else:
				audio.bed_set(bed, at[i] + Vector3(0.0, 0.8, 0.0), db)
	if _sounding.is_empty() and _timer != null:
		_timer.stop()





static func alarm_db(zoom: float, listener: Vector3, where: Vector3) -> float:
	var z: = clampf((ALARM_ZOOM.y - zoom) / (ALARM_ZOOM.y - ALARM_ZOOM.x), 0.0, 1.0)
	var d: = Vector2(listener.x - where.x, listener.z - where.z).length()
	var near: = clampf((ALARM_NEAR - d) / (ALARM_NEAR * 0.5), 0.0, 1.0)
	var k: = z * near
	return -60.0 if k <= 0.001 else 20.0 * log(k) / log(10.0)


func _bed_stop(bed: int) -> void :
	if bed < 0:
		return
	var audio: = _audio()
	if audio != null:
		audio.bed_stop(bed, 0.25)


func _audio() -> Audio:
	var g: = _game_node()
	if g == null:
		return null
	var a = g.get("audio")
	return a as Audio if a != null and is_instance_valid(a) else null


func _game_node() -> Node:
	if _game != null and is_instance_valid(_game):
		return _game
	var n: = get_parent()
	while n != null and not (n is Game):
		n = n.get_parent()
	_game = n
	return _game


func _exit_tree() -> void :
	for s in _sounding:
		_bed_stop(int(s[1]))
	_sounding.clear()






func net_wreck(i: int, how: int, spray: int, silent: bool) -> void :
	if i < 0 or i >= count:
		return
	var g: = _game_node()
	if how == How.GONE:
		if state[i] == State.GONE or state[i] == State.CRUSHED:
			return
		var gid: = box[i]
		var grect: = _retire_hull(i)
		if state[i] != State.GONE:
			hull_gone(i)
		if g != null and grect.size.x > 0.0 and not silent:
			g._after_geometry_change(PackedInt32Array([gid]), [grect])
		return
	if how == How.CRUSH:
		if state[i] == State.CRUSHED or state[i] == State.GONE:
			return
		state[i] = State.CRUSHED
		flattened += 1
		_note(i, "flattened, the host's word")
		_alarm_off(i)
		var id: = box[i]
		var rect: = _retire_hull(i)
		_write(i)
		if g != null and rect.size.x > 0.0 and not silent:
			g._after_geometry_change(PackedInt32Array([id]), [rect])
		return
	_wreck(i)
	if how != How.BURST or g == null:
		return
	if silent:
		g._damage_terrain(at[i] + Vector3(0.0, 0.75, 0.0), 
			Game.CAR_BLAST_SIZE * g._explosion_preset.tier_size(ExplosionFX.Kind.VEHICLE), ExplosionFX.Kind.VEHICLE)
	else:
		g.car_burst(at[i], spray)



func states() -> PackedByteArray:
	return state.duplicate()




func changed() -> Array:
	var out: Array = []
	for i in count:
		match int(state[i]):
			State.WRECK:
				if burn[i] == 2:
					out.append([i, How.MARK])
			State.CRUSHED:
				if burn[i] == 2:
					out.append([i, How.MARK])
				out.append([i, How.CRUSH])
			State.GONE:
				out.append([i, How.GONE])
	return out



func fingerprint() -> int:
	var h: = count
	for i in count:
		h = hash([h, int(model[i]), int(paint[i]), roundi(at[i].x * 20.0), roundi(at[i].z * 20.0), 
			roundi(yaw[i] * 100.0), box[i]])
	return h


func summary() -> String:
	var tris: = 0
	var per: = PackedInt32Array()
	for m in _models.size():
		per.append(0)
	for i in count:
		per[model[i]] += 1
		tris += (_models[model[i]].mesh as ArrayMesh).surface_get_array_index_len(0) / 3
	return "%d cars of %d spots offered (%s a model), %d triangles in %d draws, %d wrecked, %d flattened, %d alarms" % [
		count, offered, str(per), tris, _mm.size() - _mm.count(null), wrecked, flattened, alarms_started]
