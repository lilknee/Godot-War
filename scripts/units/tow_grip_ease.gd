class_name TowGripEase
extends RefCounted












static var on: bool = not UserArgs.args.has("--notowgripease")

const MAX_V: = 1.8

const STALE: = 0.5



static func ease(s: Soldier, i: int, want: Vector3) -> Vector3:
	if not on or not want.is_finite():
		return want
	var now: int = Time.get_ticks_usec()
	var key: = StringName("tgrip%d" % i)
	var last: Vector3 = Vector3.INF
	var dt: = 0.0
	if s.has_meta(key):
		var e: Array = s.get_meta(key)
		dt = float(now - int(e[1])) / 1000000.0
		if dt <= STALE:
			last = e[0]
	if last == Vector3.INF:

		var hw = s._pose.hand_world if s._pose != null else null
		if hw != null and (hw as Array).size() > i and (hw[i] as Vector3) != Vector3.ZERO:
			last = hw[i]
			dt = 1.0 / 30.0
		else:
			s.set_meta(key, [want, now])
			return want
	var out: Vector3 = last.move_toward(want, MAX_V * clampf(dt, 0.0, 0.1))
	s.set_meta(key, [out, now])
	return out
