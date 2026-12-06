class_name TowJoin
extends RefCounted













































static var on: bool = not UserArgs.args.has("--olddragjoin")





const BRING: = 2.6


const NO_GRIP: = 0.7


const LATE: = 1.5
const LEAVE: = 1.0

const STALE: = 0.6

const REST_Y: = 0.14

const PIN_PACE: = 9.0

const FAR: = 3.2


static var rejoins: = 0
static var rebased: = 0



var c: = Vector3.INF
var u: = Vector3.ZERO
var t: = 0.0



static func held_by_hands(s: Soldier) -> bool:
	return on and s.net_puppet and is_instance_valid(s.rescue_holder)\
	and not (is_instance_valid(s.rope_by) and s.rescue_holder == s.rope_by)




func begin(s: Soldier, doll: Ragdoll) -> void :
	var sl: = doll.at(Ragdoll.SH_L)
	var sr: = doll.at(Ragdoll.SH_R)
	var mid: = (sl + sr) * 0.5
	c = Vector3(mid.x, 0.0, mid.z)
	u = _line(s, doll)
	t = 0.0
	if not held_by_hands(s):
		return
	var hands: = s.rescue_holder.tow_hands()
	var gap: = Vector3(hands.x - mid.x, 0.0, hands.z - mid.z)
	if gap.length() > FAR:
		doll.shift(gap)
		c = Vector3(hands.x, 0.0, hands.z)
		rejoins += 1



func _line(s: Soldier, doll: Ragdoll) -> Vector3:
	var mid: = (doll.at(Ragdoll.SH_L) + doll.at(Ragdoll.SH_R)) * 0.5
	var d: = mid - doll.at(Ragdoll.HIPS)
	d.y = 0.0
	if d.length_squared() > 0.01:
		return d.normalized()
	if is_instance_valid(s.rescue_holder):
		var z: = s.rescue_holder.global_transform.basis.z
		z.y = 0.0
		if z.length_squared() > 0.0001:
			return z.normalized()
	return u if u != Vector3.ZERO else Vector3.BACK




func hold(s: Soldier, doll: Ragdoll, y: float, delta: float) -> Vector3:
	if c == Vector3.INF:
		begin(s, doll)
	var hands: = s.rescue_holder.tow_hands()
	c = c.move_toward(Vector3(hands.x, 0.0, hands.z), BRING * delta)
	var want: = _line(s, doll)
	if u == Vector3.ZERO:
		u = want
	else:
		u = u.slerp(want, 1.0 - exp(-8.0 * delta)).normalized()
	return Vector3(c.x, y, c.z)












func grip(s: Soldier, doll: Ragdoll, g: float, delta: float) -> float:
	t += delta
	var holder: Soldier = s.rescue_holder
	if t < NO_GRIP and holder._grip_t == INF:
		return 0.0
	if t > LATE and held_by_hands(s):
		var hands: = holder.tow_hands()
		var mid: = (doll.at(Ragdoll.SH_L) + doll.at(Ragdoll.SH_R)) * 0.5
		if Vector2(hands.x - mid.x, hands.z - mid.z).length() > LEAVE:
			return 1.0
	return g




static func keep_place(sh0: PackedVector3Array, sl: Vector3, sr: Vector3, deck_y: float) -> PackedVector3Array:
	if sh0.size() < 2:
		return sh0
	var mid0: = (sh0[0] + sh0[1]) * 0.5
	var mid: = (sl + sr) * 0.5
	if Vector2(mid.x - mid0.x, mid.z - mid0.z).length() <= STALE:
		return sh0
	rebased += 1
	return PackedVector3Array([Vector3(sl.x, deck_y + REST_Y, sl.z), Vector3(sr.x, deck_y + REST_Y, sr.z)])



static func paced(from: Vector3, want: Vector3, delta: float) -> Vector3:
	return from.move_toward(want, PIN_PACE * delta)
