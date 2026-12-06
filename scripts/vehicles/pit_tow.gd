class_name PitTow
extends RefCounted


























const MUZZLE: = 2.62
const TRAIL: = 3.35
const HOOK: = 2.77


const WALL_ROOM: = 0.35
const PUSH: = 0.7


const BAY: = 11.0

const ARC: = deg_to_rad(30.0)


const MARK_WIDE: = 14.0
const MARK_BACK: = 3.0
const ROLL: = 4.0

const STAGE_ROOM: = 1.5

const LINE_NOSE: = deg_to_rad(5.0)
const LINE_LAT: = 0.5
const LINE_GUN: = deg_to_rad(7.0)


const FAR_LAT: = 1.5
const FAR_NOSE: = deg_to_rad(20.0)

const TO_PIT: = deg_to_rad(130.0)
const TRIES: = 3
const ROLL_MAX: = 9.0
const ROLL_SPEED: = 1.6
const LOOK: = 6.0


const BACK_DECK: = 2.2
const BACK_LEAN: = 0.25
const BACK_LEAN_MAX: = 0.25
const BACK_MAX: = 34.0

const OUT_SPEED: = 1.9

const RAIL_RATE: = 1.8
const RAIL_LAT: = 1.8
const RAIL_NOSE: = 0.92

var v: Vehicle = null
var pit: TankPit = null
var _legs: Array[Vector3] = []
var _leg: = -1
var _tries: = 0


func _init(veh: Vehicle) -> void :
	v = veh



static func rig_kind(kind: int) -> bool:
	return kind == Vehicle.Kind.ARTILLERY and M35Truck.on



static func is_rig(veh: Vehicle) -> bool:
	if not rig_kind(veh.kind) or not (veh.launcher is HowitzerLauncher):
		return false
	var r: HowitzerRig = (veh.launcher as HowitzerLauncher).rig
	return r != null and r.valid()





static func seat_z(p: TankPit) -> float:
	return p.bay_len * 0.5 - WALL_ROOM - MUZZLE - PUSH - TRAIL - HOOK



static func stage_z(p: TankPit) -> float:
	return p.ramp_top_z() - STAGE_ROOM - MUZZLE - TRAIL - HOOK



static func exit_z(p: TankPit) -> float:
	return p.ramp_top_z() - 1.0 - TRAIL - HOOK





func begin(p: TankPit) -> void :
	pit = p
	_tries = 0
	_set_off()


func _set_off() -> void :
	_leg = -1
	_legs = _plan_legs()
	v._pit_step = Vehicle.PitStep.STAGE
	v._pit_step_t = 0.0
	stage_next()


func _plan_legs() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var a: = pit.axis()

	var side: = pit.global_transform.basis.x.normalized()
	var l: = pit.to_pit(Vector3(v.global_position.x, 0.0, v.global_position.z))
	var zr: = pit.ramp_top_z()
	var nose: = - v.global_transform.basis.z
	nose.y = 0.0
	var map = v.map
	var end: = pit.axis_point(pit.stage_z(v.kind) - ROLL)
	var end_z: float = pit.to_pit(end).z



	if not (l.z < zr - 1.0 and l.z > end_z + 2.0 and nose.normalized().dot( - a) > 0.55):
		var s: = 1.0 if l.x >= 0.0 else -1.0
		var found: = false
		for wide: float in [MARK_WIDE, MARK_WIDE * 0.7]:
			for sd: float in [s, - s]:
				var m: Vector3 = pit.axis_point(zr - MARK_BACK) + side * sd * wide
				if map == null or (map.covers(m) and not map.is_vehicle_blocked(m)):
					out.append(Vector3(m.x, 0.0, m.z))
					found = true
					break
			if found:
				break
	if map != null and map.covers(end) and map.is_vehicle_blocked(end):
		end = map.nearest_free_vehicle(end)
	out.append(Vector3(end.x, 0.0, end.z))
	return out




func stage_next() -> void :
	_leg += 1
	if _leg >= _legs.size():
		v.reverse_reach = Vehicle.REVERSE_MAX
		v._pit_step = Vehicle.PitStep.ALIGN
		v._pit_step_t = 0.0
		return
	var at: = _legs[_leg]
	v.dest = Vector3(at.x, 0.0, at.z)
	v._unrail()
	v._owe_plan()
	v.reverse_reach = 0.0



func _off_line() -> Vector3:
	var l: = pit.to_pit(Vector3(v.global_position.x, 0.0, v.global_position.z))
	var r: = _rig()
	var gun: = 0.0
	if r != null:
		var ah: = r.ahead()
		gun = absf(ah.signed_angle_to(pit.axis(), Vector3.UP))
	return Vector3(v._bearing( - pit.axis()), l.x, gun)


func _rig() -> HowitzerRig:
	return (v.launcher as HowitzerLauncher).rig if v.launcher is HowitzerLauncher else null



func tick_in(delta: float) -> void :
	v._pit_step_t += delta
	var here: = v.global_position
	var l: = pit.to_pit(Vector3(here.x, 0.0, here.z))
	var seat: = pit.seat_z(v.kind)
	match v._pit_step:
		Vehicle.PitStep.ALIGN:
			var off: = _off_line()
			var straight: = absf(off.x) <= LINE_NOSE and absf(off.y) <= LINE_LAT and off.z <= LINE_GUN


			if not straight and (absf(off.x) > TO_PIT or (v._pit_step_t > ROLL_MAX and (absf(off.y) > FAR_LAT or absf(off.x) > FAR_NOSE))):
				_tries += 1
				if _tries < TRIES:
					_set_off()
				else:
					PlayLog.note("REFUSED", "TANK PIT  NO ROOM TO BACK IN")
					v.leave_pit(Vector3.INF)
				return
			if straight or v._pit_step_t > ROLL_MAX:
				v._speed = move_toward(v._speed, 0.0, Vehicle.BRAKE[v.kind] * delta)
				if absf(v._speed) < 0.05:
					v._pit_step = Vehicle.PitStep.WAIT
					v._pit_step_t = 0.0
					pit.evict(v)
			else:
				var to: = pit.axis_point(l.z - LOOK) - here
				to.y = 0.0
				var err: = v._bearing(to)
				v.rotate_y(clampf(err * 1.6, -1.0, 1.0) * Vehicle.TURN_RATE[v.kind] * delta)
				v._speed = move_toward(v._speed, ROLL_SPEED, Vehicle.ACCEL[v.kind] * delta)
		Vehicle.PitStep.WAIT:
			v._speed = move_toward(v._speed, 0.0, Vehicle.BRAKE[v.kind] * delta)
			if pit.men_in_hole(v.team) == 0 or v._pit_step_t > Vehicle.PIT_WAIT_MAX or not TankPit.evict_on:
				v._pit_step = Vehicle.PitStep.CREEP
				v._pit_step_t = 0.0

				v.collision_mask = 0
				v._pit_slots(false)
		Vehicle.PitStep.CREEP:
			v.collision_mask = 0
			var left: = seat - l.z
			if left <= 0.03 or v._pit_step_t > BACK_MAX:
				if pit.in_hole(here):
					v._speed = 0.0
					v._seat_in_pit()
				else:
					v.leave_pit(Vector3.INF)
				return

			var side: = pit.global_transform.basis.x.normalized()
			var to2: = - pit.axis() + side * clampf(l.x * BACK_LEAN, - BACK_LEAN_MAX, BACK_LEAN_MAX)
			var err2: = v._bearing(to2)
			v.rotate_y(clampf(err2 * 2.0, -1.0, 1.0) * Vehicle.TURN_RATE[v.kind] * delta)
			var pace: = BACK_DECK if l.z + TRAIL + HOOK + MUZZLE < pit.ramp_top_z() - 0.2 else Vehicle.PIT_IN_SPEED
			var want: = minf(pace, sqrt(2.0 * Vehicle.PIT_IN_BRAKE * maxf(left, 0.0)))
			if want < 0.12:
				want = 0.12
			v._speed = move_toward(v._speed, - want, (Vehicle.ACCEL[v.kind] * 0.5 if - v._speed < want
				else Vehicle.BRAKE[v.kind] * 0.5) * delta)
		_:
			return
	_write_velocity()


func _write_velocity() -> void :
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	v.velocity = fwd.normalized() * v._speed
	if absf(v._speed) > 0.001:
		v._slide_lod()
	v.global_position.y = 0.0






func tick_out(delta: float) -> void :
	v._pit_step_t += delta
	v._pit_out_t -= delta
	match v._pit_step:
		Vehicle.PitStep.PAUSE:
			v._speed = 0.0
			v.velocity = Vector3.ZERO
			if v._pit_step_t >= Vehicle.PIT_PAUSE:
				v._pit_step = Vehicle.PitStep.REVERSE
				v._pit_step_t = 0.0
			return
		Vehicle.PitStep.REVERSE:
			var here: = v.global_position
			var l: = pit.to_pit(Vector3(here.x, 0.0, here.z))
			if l.z <= pit.exit_z(v.kind) or v._pit_out_t <= 0.0:
				v._speed = 0.0
				v.velocity = Vector3.ZERO
				v._clear_pit()
				return
			var to: = pit.axis_point(l.z - LOOK) - here
			to.y = 0.0
			var err: = v._bearing(to)
			v.rotate_y(clampf(err * 1.6, -0.6, 0.6) * Vehicle.TURN_RATE[v.kind] * delta)
			v._speed = move_toward(v._speed, OUT_SPEED, Vehicle.ACCEL[v.kind] * 0.6 * delta)
		_:
			v._pit_step = Vehicle.PitStep.PAUSE
			return
	_write_velocity()






static func rail_dir(veh: Vehicle) -> Vector3:
	var g = veh.game
	var pits = g.get("pits") if g != null else null
	if pits == null or (pits as Array).is_empty():
		return Vector3.ZERO
	var nose: = - veh.global_transform.basis.z
	nose.y = 0.0
	nose = nose.normalized()
	var at: = Vector3(veh.global_position.x, 0.0, veh.global_position.z)
	for p: TankPit in pits:
		if not is_instance_valid(p) or not p.built or p.released or p.team != veh.team:
			continue
		var a: = p.axis()
		if nose.dot( - a) < RAIL_NOSE:
			continue
		var l: = p.to_pit(at)
		if absf(l.x) > RAIL_LAT or l.z > p.bay_len * 0.5 or l.z < p.stage_z(veh.kind) - ROLL - 3.0:
			continue
		return - a
	return Vector3.ZERO





static func in_pit(veh: Vehicle) -> bool:
	if veh.pit == null or not is_instance_valid(veh.pit) or not is_rig(veh):
		return false
	return veh.pit_state == Vehicle.PitState.IN or (veh.pit_state == Vehicle.PitState.ENTERING
		and veh._pit_step != Vehicle.PitStep.STAGE)



static func busy(veh: Vehicle) -> bool:
	if veh.pit == null or not is_instance_valid(veh.pit):
		return false
	return veh.pit_state == Vehicle.PitState.LEAVING or (veh.pit_state == Vehicle.PitState.ENTERING
		and veh._pit_step != Vehicle.PitStep.STAGE)



static func _axis_yaw(p: TankPit) -> float:
	var a: = p.axis()
	return atan2( - a.x, - a.z)




static func off_arc(veh: Vehicle, at: Vector3) -> bool:
	if TankPit.old_fit or not is_rig(veh):
		return false
	var p: TankPit = veh._pose_pit() if veh.net_puppet else (veh.pit if in_pit(veh) else null)
	if p == null or not is_instance_valid(p):
		return false
	var r: HowitzerRig = (veh.launcher as HowitzerLauncher).rig
	var flat: = at - r.axle
	var want: = atan2( - flat.x, - flat.z)
	return absf(wrapf(want - _axis_yaw(p), - PI, PI)) > ARC




static func clamp_bearing(veh: Vehicle, bearing: float) -> float:
	if not in_pit(veh) or TankPit.old_fit:
		return bearing
	var ax: = _axis_yaw(veh.pit)
	return wrapf(ax + clampf(wrapf(bearing - ax, - PI, PI), - ARC, ARC), - PI, PI)




static func out_point(veh: Vehicle, at: Vector3, lo: float, hi: float) -> Vector3:
	var p: TankPit = veh.pit
	var map = veh.map
	var a: = p.axis()
	var side: = Vector3( - a.z, 0.0, a.x)
	var base: = p.ramp_top_z() - TRAIL - HOOK - MUZZLE - 4.0
	for off: Vector2 in [Vector2(0.0, 0.0), Vector2(0.0, -8.0), Vector2(14.0, -2.0), Vector2(-14.0, -2.0), Vector2(0.0, -18.0), 
			Vector2(24.0, -6.0), Vector2(-24.0, -6.0)]:
		var q: Vector3 = p.axis_point(base + off.y) + side * off.x
		if map != null and ( not map.covers(q) or map.is_vehicle_blocked(q)):
			continue
		var d: = Vector2(at.x - q.x, at.z - q.z).length()
		if d >= lo and d <= hi:
			return Vector3(q.x, 0.0, q.z)
	return Vector3.INF
