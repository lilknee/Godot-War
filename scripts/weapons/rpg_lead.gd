extends RefCounted
















static var on: = not UserArgs.args.has("--norpglead")


const JUDGE: = 0.2
const JUDGE_MAX: = 0.45

const STILL: = 0.8

static var led: = 0





static func lead(from: Vector3, v: Vehicle, at: Vector3) -> Vector3:
	if not on or v == null or not is_instance_valid(v) or v.heli != null:
		return at
	var vel: = Vector3(v.velocity.x, 0.0, v.velocity.z)
	if vel.length() < STILL:
		return at
	led += 1
	return lead_judged(from, v, at, judge())




static func judge() -> float:
	return clampf(1.0 + randfn(0.0, JUDGE), 1.0 - JUDGE_MAX, 1.0 + JUDGE_MAX)




static func lead_judged(from: Vector3, v: Vehicle, at: Vector3, judge_k: float) -> Vector3:
	if not on or v == null or not is_instance_valid(v) or v.heli != null:
		return at
	var vel: = Vector3(v.velocity.x, 0.0, v.velocity.z)
	if vel.length() < STILL:
		return at
	var t: = Rocket.flight_time(from.distance_to(at))

	var p: = at + vel * t
	t = Rocket.flight_time(from.distance_to(p))
	return at + vel * t * judge_k
