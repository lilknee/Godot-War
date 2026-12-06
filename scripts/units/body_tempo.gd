class_name BodyTempo
extends RefCounted






































static var on: = not UserArgs.args.has("--oldtempo")

static var turn_on: = on and not UserArgs.args.has("--oldturn")


static var goals_on: = on and not UserArgs.args.has("--oldgoals")

static var face_gate_on: = on and not UserArgs.args.has("--nofacegate")

static var joins_on: = on and not UserArgs.args.has("--oldjoins")



const TOP_CALM: = deg_to_rad(130.0)
const ACCEL_CALM: = 4.5
const BRAKE_CALM: = 5.5
const GAIN_CALM: = 4.5


const TOP_ALERT: = deg_to_rad(185.0)
const ACCEL_ALERT: = 7.0
const BRAKE_ALERT: = 8.0
const GAIN_ALERT: = 6.0


const TOP_RUN: = deg_to_rad(150.0)



const GATHER: = 0.4



const LEAD_MAX: = deg_to_rad(24.0)



const LEAD_BRAKE: = 7.0



const REACT_ANGLE: = deg_to_rad(50.0)

const REACT_SAME: = deg_to_rad(35.0)

const REACT_ALERT: = 0.22
const REACT_CALM: = 0.38




const FIRE_ARC: = deg_to_rad(38.0)






static func yaw_step(err: float, rate: float, speed: float, delta: float, 
		alert: float) -> Vector2:
	var top: = lerpf(TOP_CALM, TOP_ALERT, alert)
	top = lerpf(top, minf(top, TOP_RUN), smoothstep(1.5, 4.5, speed))
	var acc: = lerpf(ACCEL_CALM, ACCEL_ALERT, alert)
	var brake: = lerpf(BRAKE_CALM, BRAKE_ALERT, alert)
	var gain: = lerpf(GAIN_CALM, GAIN_ALERT, alert)
	var mag: = absf(err)
	var want: = signf(err) * minf(top, minf(gain * mag, sqrt(2.0 * brake * mag) * 0.9))
	var braking: = absf(want) < absf(rate)\
	or (rate != 0.0 and signf(want) != signf(rate))
	var a: = brake
	if not braking:

		a = acc * minf(1.0, GATHER + (1.0 - GATHER) * 2.0 * absf(rate) / maxf(top, 0.01))
	rate = move_toward(rate, want, a * delta)
	var turn: = rate * delta
	if signf(turn) == signf(err) and absf(turn) > mag:
		turn = err
		rate = 0.0
	return Vector2(turn, rate)



static func lead(rate: float) -> float:
	return signf(rate) * minf(LEAD_MAX, rate * rate / (2.0 * LEAD_BRAKE))






static func react(want: Vector3, held: Vector3, pend: Dictionary, alert: float) -> Vector3:
	var frame: = Engine.get_physics_frames()
	var w: = Vector3(want.x, 0.0, want.z)
	var h: = Vector3(held.x, 0.0, held.z)
	if w.length_squared() < 1e-06 or h.length_squared() < 1e-06:
		pend.clear()
		return want
	if absf(h.signed_angle_to(w, Vector3.UP)) <= REACT_ANGLE:
		pend.clear()
		return want
	var dt: = 1.0 / float(Engine.physics_ticks_per_second)
	var p: Vector3 = pend.get("dir", Vector3.ZERO)


	if p == Vector3.ZERO or frame - int(pend.get("frame", -100)) > 3\
	or absf(p.signed_angle_to(w, Vector3.UP)) > REACT_SAME:
		pend["dir"] = w
		pend["t"] = 0.0
	else:
		pend["dir"] = w
		pend["t"] = float(pend.get("t", 0.0)) + dt
	pend["frame"] = frame
	if float(pend.t) >= lerpf(REACT_CALM, REACT_ALERT, alert):
		pend.clear()
		return want
	return held



static func faces(body_fwd: Vector3, from: Vector3, at: Vector3) -> bool:
	var to: = Vector3(at.x - from.x, 0.0, at.z - from.z)
	var f: = Vector3(body_fwd.x, 0.0, body_fwd.z)
	if to.length_squared() < 0.25 or f.length_squared() < 1e-06:
		return true
	return absf(f.signed_angle_to(to, Vector3.UP)) <= FIRE_ARC
