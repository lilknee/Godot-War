class_name DirectGetHim
extends RefCounted










const DIRECT: = preload("res://scripts/ai/direct_control.gd")

static var sent: = 0



static func start(men: Array, cas) -> bool:
	if cas == null or not is_instance_valid(cas) or cas.body == null or not is_instance_valid(cas.body)\
	or cas.body.dead or not cas.body.downed:
		return false
	var live: Array = DIRECT.men_of(men)
	var at: Vector3 = cas.body.global_position
	live.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(at) < y.body.global_position.distance_squared_to(at))
	for m in live:
		if m == cas or m.body.carrier != null or m.squad == null or not is_instance_valid(m.squad):
			continue
		var home: Vector3 = m.order_at if m.has_order() else m.body.global_position
		DIRECT.leave_op(m)
		m.direct_job = null

		if m.squad.rescuer.has(cas) and m.squad.rescuer[cas] != m:
			m.squad.end_rescue(cas)
		var op: = Op.new()
		op.man = m
		op.cas = cas
		op.home = home
		m.direct_op = op
		DIRECT.hand += 1
		var ok: bool = m.squad.order_rescue(m, cas)
		DIRECT.hand -= 1
		if not ok:
			m.direct_op = null
			continue
		m._goto(SoldierBrain.State.RESCUE_GO)
		if not TickCrew.phase or TickCrew.tally(&"DirectGetHim.sent"):
			sent += 1
		return true
	return false



class Op:
	extends RefCounted
	var man = null
	var cas = null

	var home: = Vector3.INF

	func pulse() -> void :
		pass

	func leave(m) -> void :
		if m != man:
			return
		man = null
		if m.direct_op == self:
			m.direct_op = null
		if cas != null and is_instance_valid(cas) and m.squad != null and is_instance_valid(m.squad)\
		and m.squad.my_casualty(m) == cas:
			m.squad.end_rescue(cas)

	func _gone() -> bool:
		return cas == null or not is_instance_valid(cas) or cas.body == null or not is_instance_valid(cas.body)\
		or cas.body.dead or not cas.body.downed

	func _finish(b) -> void :
		man = null
		b.direct_op = null
		if home != Vector3.INF and SoldierBrain.DIRECT.can(b):
			SoldierBrain.DIRECT.send(b, home, null, true)

	func think(b) -> bool:
		if b != man:
			return false
		if _gone() or b.squad == null or not is_instance_valid(b.squad) or b.squad.my_casualty(b) != cas:
			_finish(b)
			return false
		if b.state != SoldierBrain.State.RESCUE_GO and b.state != SoldierBrain.State.RESCUE_DRAG\
		and b.state != SoldierBrain.State.RESCUE_HEAL:
			b._goto(SoldierBrain.State.RESCUE_GO)
		b._think_rescue(cas)
		return true
