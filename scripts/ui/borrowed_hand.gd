class_name BorrowedHand
extends RefCounted
















const DIRECT: = preload("res://scripts/ai/direct_control.gd")


const MIN_S: = 0.5
const MAX_S: = 16.0


static var loans: Array = []

static var taken: = 0
static var given_back: = 0


static func _now() -> float:
	return float(Time.get_ticks_msec()) * 0.001



static func throw_with(cl, kind: int, at: Vector3) -> bool:
	var m = CommandRows.borrowed(cl, kind, at)
	if m == null:
		return false
	DIRECT.set_on(m, true)
	if not m.direct_on:
		return false
	if not DIRECT.give_throw([m], kind, at):
		DIRECT.set_on(m, false)
		return false
	loans.append([weakref(m), _now(), Vector3.INF])
	taken += 1
	return true


static func on_loan(m) -> bool:
	for e in loans:
		if (e[0] as WeakRef).get_ref() == m:
			return true
	return false



static func among(men: Array) -> Array:
	var out: Array = []
	if loans.is_empty():
		return out
	for m in men:
		if on_loan(m):
			out.append(m)
	return out



static func then_go(men: Array, at: Vector3) -> void :
	for e in loans:
		if men.has((e[0] as WeakRef).get_ref()):
			e[2] = at



static func forget(men: Array) -> void :
	if loans.is_empty():
		return
	for i in range(loans.size() - 1, -1, -1):
		if men.has((loans[i][0] as WeakRef).get_ref()):
			loans.remove_at(i)



static func tick() -> void :
	if loans.is_empty():
		return
	var now: = _now()
	for i in range(loans.size() - 1, -1, -1):
		var m = (loans[i][0] as WeakRef).get_ref()
		if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body) or m.body.dead:
			loans.remove_at(i)
			continue
		var age: float = now - float(loans[i][1])
		if age < MIN_S:
			continue
		if age < MAX_S and (m.direct_job != null or m.body.throwing):
			continue
		var to: Vector3 = loans[i][2]
		loans.remove_at(i)
		if m.direct_on:
			DIRECT.set_on(m, false)
		given_back += 1


		if to != Vector3.INF and not m.body.downed and (m.squad == null or not is_instance_valid(m.squad) or not m.squad.formed):
			m.take_order(to, null, SoldierBrain.ORDER_COVER_RADIUS, true)
