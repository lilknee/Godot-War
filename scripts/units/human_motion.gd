class_name HumanMotion
extends RefCounted













































const PUSH_OFF: = 6.0

const TOP_ACCEL: = 2.2

const BRAKE: = 8.0


const LATERAL: = 7.5





const GRIP: = 8.8

const PIVOT_SPEED: = 0.9


const PIVOT_RATE: = 10.0


const TURN_FREE: = deg_to_rad(28.0)
const TURN_STOP: = deg_to_rad(130.0)


const ARRIVE_DECEL: = 3.8








const ARRIVE_FLOOR: = 1.3

const CORNER_DECEL: = 5.0


const SNAP_SPEED: = 1e-06
const SNAP_ANGLE: = 1e-06



const STATION_GAIN: = 1.6



const TURN_TOP: = 7.5

const TURN_TOP_RUN: = 3.5


const TURN_ACCEL: = 30.0
const TURN_BRAKE: = 60.0


const TURN_GAIN: = 9.0






static func turn_speed_share(err: float) -> float:
	return 1.0 - smoothstep(TURN_FREE, TURN_STOP, absf(err))








static func step(v: Vector3, target: Vector3, top: float, delta: float, 
		push: = 1.0, gain: = 1.0) -> Vector3:



	if v.x == target.x and v.z == target.z:
		return Vector3(target.x, 0.0, target.z)
	return step_full(v, target, top, delta, push, gain)




static func step_full(v: Vector3, target: Vector3, top: float, delta: float, 
		push: = 1.0, gain: = 1.0) -> Vector3:
	var s: = Vector2(v.x, v.z).length()
	var st: = Vector2(target.x, target.z).length()
	var dir: = Vector3(v.x, 0.0, v.z) / s if s > 0.0005 else Vector3.ZERO
	var tdir: = Vector3(target.x, 0.0, target.z) / st if st > 0.0005 else dir
	if dir == Vector3.ZERO:
		dir = tdir
	if dir == Vector3.ZERO:
		return Vector3.ZERO
	var err: = 0.0
	if st > 0.0005:
		err = dir.signed_angle_to(tdir, Vector3.UP)

	var goal: = st * turn_speed_share(err)

	var along: = 0.0
	var ns: = s
	if goal > s:
		along = minf(lerpf(PUSH_OFF, TOP_ACCEL, clampf(s / maxf(top, 0.5), 0.0, 1.0))
			* push * gain, (goal - s) / maxf(delta, 0.0001))
		ns = s + along * delta
	else:
		along = minf(BRAKE * gain, (s - goal) / maxf(delta, 0.0001))
		ns = s - along * delta


	var w: = PIVOT_RATE * gain
	if s > PIVOT_SPEED:
		var side: = minf(LATERAL, sqrt(maxf(GRIP * GRIP - along * along / (gain * gain), 0.0)))
		w = minf(w, side * gain / s)



	if absf(ns - st) < SNAP_SPEED and absf(err) < SNAP_ANGLE:
		return Vector3(target.x, 0.0, target.z)
	dir = dir.rotated(Vector3.UP, clampf(err, - w * delta, w * delta))
	return dir * ns





static func arrival_cap(dist: float) -> float:
	return sqrt(ARRIVE_FLOOR * ARRIVE_FLOOR + 2.0 * ARRIVE_DECEL * maxf(dist, 0.0))







static func corner_cap(angle: float, switch: float, dist: float) -> float:
	var half: = absf(angle) * 0.5
	if half < 0.02:
		return INF
	var radius: = switch / tan(minf(half, 1.52))
	var through: = sqrt(LATERAL * maxf(radius, 0.02))
	return sqrt(through * through + 2.0 * CORNER_DECEL * maxf(dist, 0.0))










static func yaw_step(err: float, rate: float, speed: float, delta: float) -> Vector2:
	var top: = lerpf(TURN_TOP, TURN_TOP_RUN, smoothstep(1.5, 4.5, speed))
	var mag: = absf(err)
	var want: = signf(err) * minf(top, minf(TURN_GAIN * mag, 
		sqrt(2.0 * TURN_BRAKE * mag) * 0.9))




	var braking: = absf(want) < absf(rate)\
	or (rate != 0.0 and signf(want) != signf(rate))
	rate = move_toward(rate, want, (TURN_BRAKE if braking else TURN_ACCEL) * delta)
	var turn: = rate * delta
	if signf(turn) == signf(err) and absf(turn) > mag:
		turn = err
		rate = 0.0
	return Vector2(turn, rate)
