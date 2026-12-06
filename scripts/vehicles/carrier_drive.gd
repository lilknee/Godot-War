extends RefCounted


































static var on: = UserArgs.args.has("--mechsquads") and not UserArgs.args.has("--nocarrierweave")

const DISCHARGERS: = preload("res://scripts/vehicles/smoke_dischargers.gd")
const MECH_ASSAULT: = preload("res://scripts/ai/mech_assault.gd")


const AMP: = 6.5
const PERIOD: = Vector2(3.2, 5.4)
const SPEED_LO: = 0.62
const SPEED_EVERY: = Vector2(1.6, 3.0)


const TANK_REACH: = 230.0
const LAST_STRETCH: = 150.0
const ON_MARGIN: = 20.0
const OFF_MARGIN: = 40.0

const SWERVE_T: = 0.9
const SWERVE_AMP: = 11.0
const SWERVE_LOOK: = 95.0
const SWERVE_CONE: = deg_to_rad(12.0)

const FADE_NEAR: = 40.0
const ARRIVE_CALM: = 12.0

const DETOUR: = 0.6
const STAGE_OFF: = [45.0, -45.0, 80.0, -80.0, 120.0, -120.0]
const STAGE_NEAR: = 14.0
const LANE_SAMPLES: = 5
const EYE: = 1.45
const HULL_MID: = 1.3

const SCREEN_LEAD: = 5.5
const SCREEN_NEAR: = 22.0

const THINK: = 0.35


static var weaves: = 0
static var swerves: = 0
static var detours: = 0
static var walls: = 0

var v: Vehicle = null
var sq = null
var active: = false
var weaving: = false
var _t: = 0.0
var _period: = 4.0
var _phase: = 0.0
var _speed: = 1.0
var _speed_want: = 1.0
var _speed_t: = 0.0
var _swerve_until: = -1000000000.0
var _swerve_side: = 1.0
var _swerve_k: = 1.0
var _seen: = {}
var _think_t: = 0.0
var _look_t: = 0.0

var _for: = Vector3.INF
var _stage: = Vector3.INF
var _plan_t: = -1000000000.0
var _staged: = false
var _screened_for: = Vector3.INF

var rush_hot: = false



static func of(hull: Vehicle) -> RefCounted:
	if hull == null or not is_instance_valid(hull):
		return null
	if hull.carrier_drive == null:
		var d = load("res://scripts/vehicles/carrier_drive.gd").new()
		d.v = hull
		d._period = randf_range(PERIOD.x, PERIOD.y)
		d._phase = randf() * TAU
		hull.carrier_drive = d
	return hull.carrier_drive



static func engage(hull: Vehicle, squad) -> void :
	if not on or hull == null or not is_instance_valid(hull):
		return
	var d = of(hull)
	if d == null:
		return
	d.sq = squad
	d.active = true



static func release(hull: Vehicle) -> void :
	if hull == null or not is_instance_valid(hull) or hull.carrier_drive == null:
		return
	var d = hull.carrier_drive
	d.active = false
	d.weaving = false
	d.sq = null
	d._for = Vector3.INF
	d._stage = Vector3.INF
	d._staged = false
	d._screened_for = Vector3.INF





static var road_trace: bool = UserArgs.args.has("--roadtrace")


static func drive_to(hull: Vehicle, drop: Vector3, squad) -> void :
	if hull == null or not is_instance_valid(hull) or drop == Vector3.INF:
		return
	if not on:
		hull.order_to(drop)
		return
	engage(hull, squad)
	var d = of(hull)


	if squad != null and is_instance_valid(squad) and squad.get("road_way") != null\
	and not (squad.road_way as PackedVector3Array).is_empty():
		var rw: PackedVector3Array = squad.road_way
		var end: Vector3 = rw[rw.size() - 1]
		if Vector2(end.x - drop.x, end.z - drop.z).length() < 20.0:
			d._for = drop
			d._stage = Vector3.INF
			if hull.dest == Vector3.INF or (hull.dest as Vector3).distance_to(end) > 3.0\
			or not hull.on_road_run():
				hull.order_along(rw)
				if road_trace:
					print("[roadwin] drive_to: %s given the road, %d pts, %s" % [Vehicle.KIND_NAME[hull.kind], rw.size(), 
						"on the run" if hull.on_road_run() else "REFUSED (dest %s)" % str(hull.dest)])
			return
		elif road_trace:
			print("[roadwin] drive_to: the road's end %.0f m from the drop: the straight way" % Vector2(end.x - drop.x, end.z - drop.z).length())
	var now: = float(SimClock.ms()) * 0.001
	var flat: = Vector2(hull.global_position.x - drop.x, hull.global_position.z - drop.z).length()



	if d._for == Vector3.INF or d._for.distance_to(drop) > 40.0:
		d._plan_t = now
		d._stage = Vector3.INF
		if not d._staged and flat > 70.0:
			d._stage = d._hidden_stage(drop)
			if d._stage != Vector3.INF:
				d._staged = true
				detours += 1
	d._for = drop
	if d._stage != Vector3.INF and Vector2(hull.global_position.x - d._stage.x, 
			hull.global_position.z - d._stage.z).length() < STAGE_NEAR:
		d._stage = Vector3.INF
	if d._stage != Vector3.INF:
		if hull.dest == Vector3.INF or (hull.dest as Vector3).distance_to(d._stage) > 3.0:
			hull.order_via(d._stage, drop)
	elif hull.dest == Vector3.INF or (hull.dest as Vector3).distance_to(drop) > 3.0:
		hull.order_to(drop)





static func screen_ahead(game: Node, hull: Vehicle, drop: Vector3, pts: Array) -> bool:
	if not on or DISCHARGERS.old or hull == null or not is_instance_valid(hull) or hull.dead\
	or hull.bay == null or pts.is_empty() or drop == Vector3.INF:
		return false
	var d = of(hull)
	if d._screened_for != Vector3.INF and d._screened_for.distance_to(drop) < 20.0:
		return false
	var sp: = maxf(Vector3(hull.velocity.x, 0.0, hull.velocity.z).length(), 2.0)
	var gap: = Vector2(hull.global_position.x - drop.x, hull.global_position.z - drop.z).length()
	if gap > maxf(SCREEN_NEAR, sp * SCREEN_LEAD):
		return false
	var t: Vector3 = MECH_ASSAULT.centre_of(pts)
	var bearing: = Vector3(t.x - drop.x, 0.0, t.z - drop.z)
	if bearing.length_squared() < 1.0:
		return false
	var wall: Array = DISCHARGERS.wall(drop, bearing.normalized())
	if DISCHARGERS.fire(game, hull, wall, SmokeCloud.deal_takes(wall.size(), drop)) <= 0:
		return false
	d._screened_for = drop
	hull.bay.screened_at = float(SimClock.ms()) * 0.001
	walls += 1
	return true





func steer(aim: Vector3, delta: float) -> Vector3:
	if not active or v == null:
		return aim
	_t += delta
	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = 0.1
		_watch()
	_think_t -= delta
	if _think_t <= 0.0:
		_think_t = THINK
		_think()
	var now: = float(SimClock.ms()) * 0.001
	var swerving: = now < _swerve_until
	if not weaving and not swerving:
		_speed = move_toward(_speed, 1.0, delta)
		return aim
	var way: = aim - v.global_position
	way.y = 0.0
	if way.length_squared() < 0.25:
		return aim
	way = way.normalized()
	var side: = Vector3( - way.z, 0.0, way.x)
	var off: = 0.0
	if swerving:
		off = _swerve_side * SWERVE_AMP
		_speed = move_toward(_speed, _swerve_k, delta * 2.5)
	else:
		off = sin(_phase + _t * TAU / _period) * AMP
		_speed_t -= delta
		if _speed_t <= 0.0:
			_speed_t = randf_range(SPEED_EVERY.x, SPEED_EVERY.y)
			_speed_want = randf_range(SPEED_LO, 1.0)
		_speed = move_toward(_speed, _speed_want, delta * 0.6)


	var gap: = Vector2(v.global_position.x - v.dest.x, v.global_position.z - v.dest.z).length()\
	if v.dest != Vector3.INF else INF
	if not swerving:
		off *= clampf((gap - ARRIVE_CALM) / (FADE_NEAR - ARRIVE_CALM), 0.0, 1.0)
		if gap < FADE_NEAR:
			_speed = move_toward(_speed, 1.0, delta)
	var p: = aim + side * off

	if v.map != null and (v.map.is_vehicle_blocked(p) or v.map.is_solid_world(p)):
		return aim
	return p



func speed_k() -> float:
	if not active:
		return 1.0
	return clampf(_speed, 0.3, 1.0)




func _think() -> void :
	if sq == null or not is_instance_valid(sq):
		weaving = false
		return
	var here: = v.global_position
	var margin: = OFF_MARGIN if weaving else ON_MARGIN
	var hot: = false
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.get("enemy")
		var p: Vector3 = k.get("pos", Vector3.INF)
		if p == Vector3.INF:
			continue
		var reach: = 0.0
		if e != null and is_instance_valid(e) and e is Soldier:
			if e.dead or e.downed or e.surrendered:
				continue
			if e.rockets > 0:
				reach = SoldierBrain.ARMOUR_SHOT_RANGE
			elif e.cls != null and e.cls.kind == SoldierClass.Kind.ATGM:
				reach = TANK_REACH
		if reach <= 0.0:
			continue
		if Vector2(p.x - here.x, p.z - here.z).length() < reach + margin:
			hot = true
			break
	if not hot:
		for p: Vector3 in sq.armour_positions():
			if Vector2(p.x - here.x, p.z - here.z).length() < TANK_REACH + margin:
				hot = true
				break

	if not hot and _for != Vector3.INF:
		var gap: = Vector2(here.x - _for.x, here.z - _for.z).length()
		if gap < LAST_STRETCH + margin and gap > 12.0\
		and not MECH_ASSAULT.threats(sq, _for).is_empty():
			hot = true
	if hot and not weaving:
		weaves += 1
	weaving = hot
	if rush_hot and _for != Vector3.INF and not weaving:
		weaves += 1
		weaving = true
	elif rush_hot and _for != Vector3.INF:
		weaving = true



func _watch() -> void :
	var here: = v.global_position + Vector3.UP * 1.2
	for r in Rocket.live_rockets:
		if r == null or not is_instance_valid(r) or r.team == v.team:
			continue
		var id: = r.get_instance_id()
		if _seen.has(id):
			continue
		var rp: Vector3 = r.global_position
		var to: = here - rp
		var dist: = to.length()
		if dist > SWERVE_LOOK or dist < 4.0:
			continue
		var rv: Vector3 = r._vel
		if rv.length_squared() < 1.0 or rv.angle_to(to) > SWERVE_CONE:
			continue

		if not _sees(rp):
			continue
		_seen[id] = true

		var across: = Vector3( - rv.z, 0.0, rv.x).normalized()
		var going: = Vector3(v.velocity.x, 0.0, v.velocity.z)
		_swerve_side = 1.0 if going.dot(across) >= 0.0 else -1.0
		_swerve_k = 0.35 if going.length() > 4.0 else 1.0
		_swerve_until = float(SimClock.ms()) * 0.001 + SWERVE_T
		swerves += 1
	if _seen.size() > 64:
		_seen.clear()


func _sees(p: Vector3) -> bool:
	var space: = v.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(v.global_position + Vector3.UP * 2.0, p, 
		Soldier.LAYER_WORLD, [v.get_rid()])
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	return hit.is_empty() or Vector3(hit.position).distance_to(p) < 2.0







func _hidden_stage(drop: Vector3) -> Vector3:
	if sq == null or not is_instance_valid(sq) or v.game == null:
		return Vector3.INF
	var pts: Array = MECH_ASSAULT.threats(sq, drop)
	if pts.is_empty():
		return Vector3.INF
	var space: PhysicsDirectSpaceState3D = v.get_world_3d().direct_space_state
	var from: = v.global_position
	var straight: = _seen_share(space, from, drop, pts)
	if straight < 0.34:
		return Vector3.INF
	var mid: = from.lerp(drop, 0.5)
	var line: = Vector3(drop.x - from.x, 0.0, drop.z - from.z)
	var long: = line.length()
	if long < 1.0:
		return Vector3.INF
	var side: = Vector3( - line.z, 0.0, line.x) / long
	var best: = Vector3.INF
	var best_s: = straight - 0.15
	for off in STAGE_OFF:
		var p: Vector3 = mid + side * float(off)
		p.y = 0.0
		if v.map != null and ( not v.map.covers(p) or v.map.is_vehicle_blocked(p)\
		or v.map.is_solid_world(p)):
			continue
		var extra: = (from.distance_to(p) + p.distance_to(drop)) / long - 1.0
		if extra > DETOUR:
			continue
		var s: = (_seen_share(space, from, p, pts) + _seen_share(space, p, drop, pts)) * 0.5\
		+ extra * 0.25
		if s < best_s:
			best_s = s
			best = p
	return best




static func _seen_share(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, pts: Array) -> float:
	var seen: = 0
	var n: = 0
	for i in LANE_SAMPLES:
		var p: = a.lerp(b, (float(i) + 0.5) / float(LANE_SAMPLES))
		var hull: = Vector3(p.x, HULL_MID, p.z)
		for e: Vector3 in pts:
			n += 1
			var q: = PhysicsRayQueryParameters3D.create(Vector3(e.x, EYE, e.z), hull, Soldier.LAYER_WORLD)
			q.collide_with_areas = false
			var hit: = space.intersect_ray(q)
			if hit.is_empty() or Vector3(hit.position).distance_to(hull) < 2.5:
				seen += 1
	return float(seen) / float(maxi(n, 1))
