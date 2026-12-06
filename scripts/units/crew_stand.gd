class_name CrewStand
extends RefCounted

















static var on: bool = not UserArgs.args.has("--oldcrewstand")


const GIVE_UP_S: = 1.0

const PROGRESS: = 0.04

const MOVED_SQ: = 0.25

const SHOVED: = 1.0

const BEARINGS: Array[float] = [0.0, 40.0, -40.0, 80.0, -80.0, 120.0, -120.0, 180.0]

const WAIST: = 0.5

const LEVEL: = 0.6

const CLOSE_UPS: = 2

const WALK_IN_S: = 20.0


const CAP_MID: = 0.86


static var given: = 0
static var moved: = 0
static var sent_round: = 0




static func stop_short(watch: Dictionary, m: Node, at: Vector3, d: float) -> bool:
	if not on:
		return false
	var now: = Engine.get_physics_frames()
	var w = watch.get(m)
	if w == null:
		watch[m] = {"at": at, "best": d, "t": now, "out": false, "last": now}
		return false


	if (w.at as Vector3).distance_squared_to(at) > MOVED_SQ or now - int(w.last) > 2:
		w.at = at
		w.best = d
		w.t = now
		w.out = false
		w.last = now
		return false
	w.last = now
	if w.out:
		if d <= float(w.best) + SHOVED:
			return true
		w.out = false
		w.best = d
		w.t = now
		return false
	if d < float(w.best) - PROGRESS:
		w.best = d
		w.t = now
		return false
	if float(now - int(w.t)) > GIVE_UP_S * float(Engine.physics_ticks_per_second):
		w.out = true
		if not TickCrew.phase or TickCrew.tally(&"CrewStand.given"):
			given += 1
		return true
	return false



static func walled(m: Soldier, to: Vector3) -> bool:
	if not on or not m.is_inside_tree():
		return false

	var a: = m.global_position + Vector3.UP * WAIST
	var b: = to + Vector3.UP * WAIST
	return not m.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, Soldier.LAYER_WORLD)).is_empty()





static func site(m: Soldier, bore: Vector3, ahead: float) -> Vector3:
	var here: = m.global_position
	var first: = here + bore * ahead
	if not on or m._cap == null or not m.is_inside_tree():
		return first
	var dss: = m.get_world_3d().direct_space_state
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = m._cap.shape
	q.collision_mask = Soldier.LAYER_WORLD
	var y: = deg_to_rad(MortarEmplacement.VIEW_YAW)
	var flank: = Vector3.UP.cross(bore).normalized()
	if flank.dot(Vector3( - sin(y), 0.0, - cos(y))) < 0.0:
		flank = - flank
	var loader: = bore * MortarEmplacement.LOADER_OUT + flank * MortarEmplacement.LOADER_SIDE
	var observer: = - bore * MortarEmplacement.GUNNER_BACK + flank * MortarEmplacement.GUNNER_SIDE
	var foot: = _top_y(dss, here)
	for deg: float in BEARINGS:
		var at: = here + bore.rotated(Vector3.UP, deg_to_rad(deg)) * ahead
		if _open_ground(dss, q, here, foot, at, here.y)\
		and _open_ground(dss, q, here, foot, at + observer, here.y)\
		and _open_ground(dss, q, at, foot, at + loader, here.y):
			if deg != 0.0:
				if not TickCrew.phase or TickCrew.tally(&"CrewStand.moved"):
					moved += 1
			return at

	for deg: float in BEARINGS:
		var at: = here + bore.rotated(Vector3.UP, deg_to_rad(deg)) * ahead
		if _open_ground(dss, q, here, foot, at, here.y):
			if deg != 0.0:
				if not TickCrew.phase or TickCrew.tally(&"CrewStand.moved"):
					moved += 1
			return at
	return first


static func _blocked(dss: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, y: float) -> bool:
	return not dss.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(a.x, y + WAIST, a.z), Vector3(b.x, y + WAIST, b.z), 
		Soldier.LAYER_WORLD)).is_empty()


static func _top_y(dss: PhysicsDirectSpaceState3D, at: Vector3) -> float:
	var hit: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, 60.0, at.z), Vector3(at.x, -8.0, at.z), 
		Soldier.LAYER_WORLD))
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


static func _open_ground(dss: PhysicsDirectSpaceState3D, q: PhysicsShapeQueryParameters3D, from: Vector3, foot: float, p: Vector3, 
		y: float) -> bool:
	if _blocked(dss, from, p, y):
		return false
	var top: = _top_y(dss, p)
	if absf(top - foot) > LEVEL:
		return false

	q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, top + CAP_MID + SpotFree.CLEAR, p.z))
	return dss.intersect_shape(q, 1).is_empty()
