class_name LorryPoint
extends RefCounted

































static var on: bool = not UserArgs.args.has("--nolorrypoint")


const END_M: = 45.0
const END_GAP: = 20.0

const SLOT_EVERY: = 2

static var carried: = 0
static var refused: = 0



static func may(v: Vehicle) -> bool:
	if not _steady(v) or v.factory_departing() or v.off_run or v.hull_direct != null or v.player or v.fuel_dry:
		return false


	if v.tactics != null or v.launcher != null or v.hull_ammo != null or v.ammo != null or v.radar != null\
	or v.crates != null or v.utility != null or v.hatch != null or v.jeep != null or v.ugv != null\
	or v.zu != null or v.aad != null or v.bridger != null or v.digger != null or v.carrier_drive != null:
		return false
	return v._to_end() > END_M + END_GAP




static func _steady(v: Vehicle) -> bool:
	return v.railed and not v.dead and not v.tracks_dead and v.dest != Vector3.INF and v._uturn_t <= 0.0\
	and v._shuffle_t <= 0.0 and not v._reversing and v.pit == null and v._route.size() >= 2 and not v.plan_owed\
	and v.hull_walk == null\
	and (v.bay == null or not v.bay.holds_vehicle()) and (v.crew == null or v.crew.can_drive())



static func ready(v: Vehicle) -> bool:
	if not on or not _steady(v):
		v._pt_left = -1.0
		refused += 1
		return false

	if v._pt_left < 0.0 or (Engine.get_physics_frames() + v.get_instance_id()) % 16 == 0:
		v._pt_left = v._to_end()
	if v._pt_left <= END_M:
		v._pt_left = -1.0
		refused += 1
		return false
	return true




static func tick(v: Vehicle, delta: float) -> void :
	var g = v.game
	var t: int = g._prof_begin()
	carried += 1
	var k: int = v.kind
	var before: Vector3 = v.global_position
	var xf: Transform3D = v.global_transform

	v._road_t -= delta
	if v._road_t <= 0.0:
		v._road_t = Vehicle.ROAD_EVERY
		v._road_k = v._road_factor()
	v._yield_t = maxf(0.0, v._yield_t - delta)
	v._hold_t = 0.0
	var want: = 0.0
	var steer: = 0.0
	var to: Vector3 = v._current_leg() - before
	to.y = 0.0
	var gap: = to.length()
	if not v._arrived(gap):
		var pto: Vector3 = v._pursuit_point() - before
		pto.y = 0.0
		var ang: float = v._bearing(pto)
		steer = clampf(ang / Vehicle.STEER_FULL, -1.0, 1.0)
		if absf(ang) > Vehicle.PIVOT_ARC:
			want = Vehicle.TOP_SPEED[k] * (0.0 if k in Vehicle.NEUTRAL_STEER else 0.28)
		else:
			want = v.top_speed() * (1.0 - 0.45 * absf(ang) / Vehicle.PIVOT_ARC)
			want = minf(want, v._approach_speed(gap))
			want = minf(want, v._corner_speed(pto.length(), ang))
		steer = clampf(steer + v._rail_correction(), -1.0, 1.0)
		if gap > v._arrive_r():
			want = maxf(want, Vehicle.RAIL_MIN_SPEED)

	if not v.railed:
		v._pt_left = -1.0
		g._prof_end(&"veh_point", t)
		return
	var rate: float = Vehicle.ACCEL[k] if absf(want) > absf(v._speed) else Vehicle.BRAKE[k]
	v._speed = move_toward(v._speed, want * (0.0 if v.fuel_dry else v.mobility), rate * delta)
	var moving: = clampf(absf(v._speed) / maxf(Vehicle.TOP_SPEED[k], 0.01), 0.0, 1.0)
	var turn: float = lerpf(Vehicle.PIVOT_RATE[k], Vehicle.TURN_RATE[k], moving)
	if v._speed < 0.0:
		turn = - turn
	if absf(steer) > 0.001:
		xf.basis = Basis(Vector3.UP, steer * turn * delta) * xf.basis
	var fwd: = - xf.basis.z
	fwd.y = 0.0
	var vel: = fwd.normalized() * v._speed
	v.velocity = vel

	var at: = Vector3(before.x + vel.x * delta, 0.0, before.z + vel.z * delta)

	var route: PackedVector3Array = v._route
	var i: = mini(maxi(v._leg, 1), route.size() - 1)
	var a: Vector3 = route[i - 1]
	var b: Vector3 = route[i]
	var ab: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var l2: = ab.length_squared()
	if l2 >= 1e-06:
		var ap: = Vector3(at.x - a.x, 0.0, at.z - a.z)
		var on_road: = a + ab * clampf(ap.dot(ab) / l2, 0.0, 1.0)
		var off: = Vector3(at.x - on_road.x, 0.0, at.z - on_road.z)
		var d: = off.length()
		if d > Vehicle.RAIL_MAX_OFF and d >= 0.001:
			at -= off / d * minf(Vehicle.RAIL_PULL * delta, d - Vehicle.RAIL_MAX_OFF)
	xf.origin = at
	v.global_transform = xf

	if Terraces.on:
		v._keep_off_faces(before)
	var step: = before.distance_to(v.global_position)
	v.odometer += step
	v._pt_left -= step
	if step > 0.0001:
		v._lay_tracks(before)
		v._crush(before)
	v._stall_t = 0.0
	v._snag_t = 0.0
	v._ram_t = 0.0


	v._pt_n += 1
	if v._pt_n >= SLOT_EVERY:
		v._pt_n = 0
		v._publish_slots(delta * float(SLOT_EVERY))
		v._shove()
	if v._shake_t >= 0.0 or v._coat_loss > 0.0:
		v._tick_coat(delta)

	v._ride_end(delta)
	g._prof_end(&"veh_point", t)
