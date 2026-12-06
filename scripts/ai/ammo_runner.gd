class_name AmmoRunner
extends RefCounted






















static var on: bool = not UserArgs.args.has("--oldammotrips")

const RANGE: = 250.0

const HOLD_S: = 150.0

const DROP_R: = 8.0
const REPATH_MS: = 1000

const LONGER_S: = 30.0

static var runs: = 0
static var held: = 0
static var brought: = 0


static func _alive(br) -> bool:
	return br != null and is_instance_valid(br) and br.body != null and is_instance_valid(br.body)\
	and not br.body.dead and not br.body.downed and not br.body.surrendered



static func out(sq):
	if sq == null or not is_instance_valid(sq) or not sq.has_meta(&"ammo_runner"):
		return null
	var cur = sq.get_meta(&"ammo_runner")
	var since: = int(sq.get_meta(&"ammo_runner_ms", 0))
	if not _alive(cur) or SimClock.ms() - since > int(HOLD_S * 1000.0)\
	or not (cur.state == SoldierBrain.State.DRAW_AMMO or cur.state == SoldierBrain.State.DEPLOY_CRATE
			or cur.body.carried_crate != null):
		sq.remove_meta(&"ammo_runner")
		return null
	return cur




static func take(br) -> bool:
	if not on or br == null:
		return true
	var sq = br.squad
	if sq == null or not is_instance_valid(sq):
		return true
	var cur = out(sq)
	if cur != null and cur != br:
		held += 1
		return false
	if cur == null:
		runs += 1
		sq.set_meta(&"ammo_runner", br)
		sq.set_meta(&"ammo_runner_ms", SimClock.ms())
		sq.set_meta(&"ammo_runner_next", 0)
	return true






const ORDER_MIN: = 3
static func frees_order(br) -> bool:
	if not on or br == null or br.squad == null or not is_instance_valid(br.squad):
		return false
	return br.squad.alive().size() >= ORDER_MIN


static func longer() -> float:
	return LONGER_S if on else 0.0



static func needed(br) -> bool:
	if br == null or br.squad == null or not is_instance_valid(br.squad):
		return false
	for m in br.squad.alive():
		if m == br or not _alive(m) or m.body.carrier != null:
			continue
		if AmmoAura.short(m.body) and not AmmoAura.covers(m.body):
			return true
	return false



static func release(br) -> void :
	if br != null and br.squad != null and is_instance_valid(br.squad) and br.squad.has_meta(&"ammo_runner")\
	and br.squad.get_meta(&"ammo_runner") == br:
		br.squad.remove_meta(&"ammo_runner")



static func is_runner(br) -> bool:
	if not on or br == null or br.squad == null or not is_instance_valid(br.squad):
		return false
	return out(br.squad) == br



static func _home(br) -> Vector3:
	var sum: = Vector3.ZERO
	var n: = 0
	for m in br.squad.alive():
		if m == br or not _alive(m) or m.body.carrier != null:
			continue
		sum += m.body.global_position
		n += 1
	return sum / float(n) if n > 0 else Vector3.INF




static func carrying(br) -> bool:
	if not on or br == null or br.body == null or br.body.carried_crate == null or not is_runner(br):
		return false
	var sq = br.squad
	var home: = _home(br)
	var here: Vector3 = br.body.global_position
	if home == Vector3.INF or Vector2(home.x - here.x, home.z - here.z).length() <= DROP_R:
		brought += 1
		sq.remove_meta(&"ammo_runner")
		return false
	var now: = SimClock.ms()
	if now >= int(sq.get_meta(&"ammo_runner_next", 0)) or not br.body.is_moving():
		sq.set_meta(&"ammo_runner_next", now + REPATH_MS)
		br._path_to(home, Soldier.RUN_SPEED)
	return true
