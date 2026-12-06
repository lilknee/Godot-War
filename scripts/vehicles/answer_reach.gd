class_name AnswerReach
extends RefCounted




















static var on: bool = not UserArgs.args.has("--oldanswerreach")

const K: = 1.3
const FRESH: = 15.0

static var answers: = 0




static func of(me: Vehicle, h: Vehicle, plain: float) -> float:
	if not on or me == null or h == null or not is_instance_valid(h) or not me.is_tank():
		return plain
	var g = me.game
	var now_v = g.get("sim_time") if g != null else null
	var now: float = float(now_v) if now_v != null else float(SimClock.ms()) * 0.001
	if now - float(h.fired_at) > FRESH:
		return plain
	return plain * K
