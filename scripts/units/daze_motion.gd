class_name DazeMotion
extends RefCounted












































































const SEED_SPAN: = 1000.0


const ONSET: = 0.55


const SLUMP_DIP: = 0.035
const SLUMP_SPINE: = deg_to_rad(11.0)
const SLUMP_HEAD: = deg_to_rad(13.0)




const HIP_H: = 0.95



const SWAY_SIDE: = 0.075
const SWAY_FORE: = 0.035
const SWAY_HZ: = 0.31
const SWAY_HZ2: = 0.83
const HEAD_LEVEL: = 0.5
const LOOK_YAW: = deg_to_rad(11.0)
const LOOK_HZ: = 0.19





const TRIP_SLOT: = 2.2
const TRIP_CHANCE: = 0.7
const TRIP_FALL: = 0.32
const TRIP_CATCH: = 0.95
const TRIP_SIDE: = 0.1
const TRIP_FORE: = 0.05
const TRIP_DIP: = 0.065


const STEP_OUT: = 0.17
const STEP_FORE: = 0.1
const STEP_LIFT: = 0.07


const DRIFT: = deg_to_rad(7.0)
const DRIFT_HZ: = 0.15
const VEER: = deg_to_rad(24.0)
const VEER_LAG: = 0.18
const HESITATE: = 0.28
const SURGE: = 0.35




const HAND_SLOT: = 3.4
const HAND_CHANCE: = 0.32
const HAND_HOLD: = Vector2(1.1, 2.0)
const HAND_IN: = 0.45
const HAND_OUT: = 0.6




const RISE_STEP: = 1.6


const RISE_BLEND: = 0.6




static func noise(x: float) -> float:
	var i: = floorf(x)
	var f: = x - i
	var u: = f * f * f * (f * (f * 6.0 - 15.0) + 10.0)
	return lerpf((_hash(i) * 2.0 - 1.0) * f, 
		(_hash(i + 1.0) * 2.0 - 1.0) * (f - 1.0), u) * 2.0



static func _hash(i: float) -> float:
	var x: = sin(i * 127.1 + 311.7) * 43758.5453
	return x - floorf(x)




static func balance(c: float) -> Vector2:
	return Vector2(
		0.72 * noise(c * SWAY_HZ + 3.7) + 0.28 * noise(c * SWAY_HZ2 + 19.1), 
		0.72 * noise(c * SWAY_HZ * 0.87 + 41.3) + 0.28 * noise(c * SWAY_HZ2 * 1.13 + 63.9))





static func stumble(c: float) -> Vector3:
	var su: = _trip_u(c)
	var shape: = _trip_shape(su.y)
	if shape <= 0.0:
		return Vector3.ZERO
	var d: = _trip_dir(su.x)
	return Vector3(d.x, d.length(), d.y) * shape








static func trip_step(c: float) -> Vector3:
	var su: = _trip_u(c)
	var u: = su.y
	var out_a: = TRIP_FALL * 0.45
	var in_a: = TRIP_FALL + TRIP_CATCH * 0.55
	var in_b: = TRIP_FALL + TRIP_CATCH * 0.85
	if u <= out_a or u >= in_b:
		return Vector3.ZERO
	var k: = 1.0
	var lift: = 0.0
	if u < TRIP_FALL:
		var p: = (u - out_a) / (TRIP_FALL - out_a)
		k = p * p * (3.0 - 2.0 * p)
		lift = sin(PI * p)
	elif u > in_a:
		var p: = (u - in_a) / (in_b - in_a)
		k = 1.0 - p * p * (3.0 - 2.0 * p)
		lift = sin(PI * p)
	var d: = _trip_dir(su.x)
	return Vector3(d.x * STEP_OUT * k, STEP_LIFT * lift, d.y * STEP_FORE * k)




static func _trip_u(c: float) -> Vector2:
	var s: = floorf(c / TRIP_SLOT)
	if _hash(s * 1.37 + 5.1) >= TRIP_CHANCE:
		return Vector2(s, -1.0)
	return Vector2(s, c - s * TRIP_SLOT
		- _hash(s * 2.91 + 8.3) * (TRIP_SLOT - TRIP_FALL - TRIP_CATCH))






static func _trip_dir(s: float) -> Vector2:
	var side: = 1.0 if _hash(s * 4.17 + 2.9) < 0.5 else -1.0
	var ang: = lerpf(deg_to_rad(35.0), deg_to_rad(115.0), _hash(s * 5.73 + 1.3))
	var size: = lerpf(0.55, 1.0, _hash(s * 7.11 + 6.7))
	return Vector2(sin(ang) * side, cos(ang)) * size




static func _trip_shape(u: float) -> float:
	if u <= 0.0 or u >= TRIP_FALL + TRIP_CATCH:
		return 0.0
	if u < TRIP_FALL:
		var x: = u / TRIP_FALL
		return x * x * (3.0 - 2.0 * x)
	var y: = (u - TRIP_FALL) / TRIP_CATCH
	return 1.0 - y * y * y * (y * (y * 6.0 - 15.0) + 10.0)



static func hand(c: float) -> float:
	var s: = floorf(c / HAND_SLOT)
	if _hash(s * 3.33 + 7.7) >= HAND_CHANCE:
		return 0.0
	var hold: = lerpf(HAND_HOLD.x, HAND_HOLD.y, _hash(s * 6.07 + 2.2))
	var span: = HAND_IN + hold + HAND_OUT
	var u: = c - s * HAND_SLOT - _hash(s * 8.41 + 4.6) * maxf(HAND_SLOT - span, 0.0)
	if u <= 0.0 or u >= span:
		return 0.0
	if u < HAND_IN:
		var x: = u / HAND_IN
		return x * x * (3.0 - 2.0 * x)
	if u > HAND_IN + hold:
		var y: = (u - HAND_IN - hold) / HAND_OUT
		return 1.0 - y * y * (3.0 - 2.0 * y)
	return 1.0



static func look(c: float) -> float:
	return noise(c * LOOK_HZ + 131.7)




static func heading(c: float, w: float) -> float:
	return (DRIFT * noise(c * DRIFT_HZ + 57.3) + VEER * stumble(c - VEER_LAG).x) * w





static func pace(c: float, w: float) -> float:
	var check: = clampf(noise(c * 0.29 + 211.9) * 2.4 - 0.35, 0.0, 1.0)
	var trip: = stumble(c - VEER_LAG)
	return clampf(1.0 - (HESITATE * check - SURGE * trip.z) * w, 0.5, 1.35)
