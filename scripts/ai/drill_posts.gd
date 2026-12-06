class_name DrillPosts
extends RefCounted





























static var rescue_on: bool = not UserArgs.args.has("--olddrillrescue")
static var blind_on: bool = not UserArgs.args.has("--olddrillblind")


static var let_go: = 0




static func busy(b) -> bool:
	if not rescue_on or b == null:
		return false
	var st = b.get("state")
	return st != null and busy_state(int(st))



static func busy_state(s: int) -> bool:
	return rescue_on and (s == SoldierBrain.State.RESCUE_GO or s == SoldierBrain.State.RESCUE_DRAG\
	or s == SoldierBrain.State.RESCUE_HEAL or s == SoldierBrain.State.ROPE)




static func narrow(live: Array) -> Array:
	if not rescue_on:
		return live
	var rest: Array = []
	var off: Array = []
	for m in live:
		if busy(m):
			off.append(m)
		else:
			rest.append(m)
	if off.is_empty() or rest.is_empty():
		return live
	for m in off:
		if m.get("stack_at") != Vector3.INF or m.get("peek_through") != Vector3.INF:
			let_go += 1
		m.set("peek_post", Vector3.INF)
		m.set("peek_through", Vector3.INF)
		m.set("stack_at", Vector3.INF)
	return rest



static func down(b) -> void :
	if not blind_on or b == null:
		return
	var s = b.get("body")
	if s != null and is_instance_valid(s):
		s.blind_fire = false
