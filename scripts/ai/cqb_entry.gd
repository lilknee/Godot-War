class_name CqbEntry
extends RefCounted
















static var on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--oldcqbentry")

const CQB_DIALS: = preload("res://scripts/ai/cqb_dials.gd")

const GAP: = 0.45
const META: = &"cqb_entry_q"

const STALE: = 3.0
static var stats: = {"queued": 0, "sent": 0, "dropped": 0, "marked": 0, "sector_ticks": 0}






static var sector_on: bool = on and not UserArgs.args.has("--oldcqbsector")
const SECTOR_META: = &"cqb_sector"
const SECTOR_S: = 7.0
const SECTOR_PAST: = 2.5
const SECTOR_NEAR: = 0.9











static var wait_on: bool = on and UserArgs.args.has("--cqbwait") and not UserArgs.args.has("--oldcqbwait")
const WAIT_META: = &"cqb_entry_wait"

const HOLD_R: = 2.2










static var frame_fire_on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--oldcqbframefire")
const FRAME_FIRE_R: = 14.0


static func _now() -> float:
	return float(SimClock.ms()) * 0.001




static func frame_fire(b: SoldierBrain, delta: float) -> bool:
	if not frame_fire_on or b == null or b.body == null:
		return false
	if not b.target_visible() or b._target == null or not is_instance_valid(b._target) or b._target.dead:
		return false
	var me: Soldier = b.body
	var t: Soldier = b._target
	var chest: Vector3 = t.chest_position()
	if me.global_position.distance_to(chest) > FRAME_FIRE_R:
		return false
	var f: = Vector3(chest.x - me.global_position.x, 0.0, chest.z - me.global_position.z)
	if f.length() < 0.2:
		return false
	me.face(f.normalized(), true)
	me.aim(chest, delta)
	b._try_hipfire(delta, chest)
	if not TickCrew.phase:
		stats["frame_fire"] = int(stats.get("frame_fire", 0)) + 1
	return true




static func later(sq: Squad, m: SoldierBrain, spot: Vector3, radius: float, k: int) -> bool:
	if not on or sq == null or m == null or k <= 0:
		return false
	var q: Array = sq.get_meta(META, [])

	if k == 1:
		q = []
	q.append([m, spot, _now() + CQB_DIALS.entry_gap * float(k), radius])
	sq.set_meta(META, q)
	stats["queued"] = int(stats["queued"]) + 1




	if wait_on and _door_d(sq, m) <= CQB_DIALS.hold_r and not _in_mouth(sq, m):
		var door_pt: = Vector3.INF
		if m.has_meta(SECTOR_META):
			var mk: Array = m.get_meta(SECTOR_META) as Array
			if mk.size() > 2:
				door_pt = mk[2]
		m.set_meta(WAIT_META, [door_pt, _now() + CQB_DIALS.entry_gap * float(k) + 0.5])
	return true




static func _door_d(sq: Squad, m: SoldierBrain) -> float:
	if m.body == null or sq.breach_at == Vector3.INF or sq.breach_into == Vector3.INF:
		return INF
	var c: Vector3 = (sq.breach_at + sq.breach_into) * 0.5
	var p: Vector3 = m.body.global_position
	return Vector2(p.x - c.x, p.z - c.z).length()





static func _in_mouth(sq: Squad, m: SoldierBrain) -> bool:
	if m.body == null or sq.breach_at == Vector3.INF or sq.breach_into == Vector3.INF:
		return false
	var c: Vector3 = (sq.breach_at + sq.breach_into) * 0.5
	var n: = Vector3(sq.breach_at.x - sq.breach_into.x, 0.0, sq.breach_at.z - sq.breach_into.z)
	if n.length() < 0.2:
		return false
	n = n.normalized()
	var p: Vector3 = m.body.global_position
	var rel: = Vector3(p.x - c.x, 0.0, p.z - c.z)
	var o_out: float = rel.dot(n)
	var o_lat: float = absf(rel.dot(Vector3( - n.z, 0.0, n.x)))

	return o_out > -0.6 and o_out < 1.6 and o_lat < 0.8





static func wait_act(b: SoldierBrain, delta: float) -> bool:
	if not wait_on or b == null or not b.has_meta(WAIT_META):
		return false
	var w: Array = b.get_meta(WAIT_META) as Array
	var me: Soldier = b.body
	if w.size() < 2 or _now() > float(w[1]) or b.direct_on or me == null or me.dead or me.downed:
		b.remove_meta(WAIT_META)
		return false

	if me.dk_act != null or me.throwing or me.drag_target != null or me.carrying or me.stairs != null:
		return false
	if me.is_moving():
		me.halt()
	me.set_lean(Vector3.ZERO, 0.0)
	if frame_fire(b, delta):
		return true
	var door_pt: Vector3 = w[0]
	if door_pt.x < INF:
		var here: Vector3 = me.global_position
		var f: = Vector3(door_pt.x - here.x, 0.0, door_pt.z - here.z)
		if f.length() > 0.6:
			me.face(f.normalized(), true)
			me.aim(Vector3(door_pt.x, here.y + 1.25, door_pt.z), delta)
	if not TickCrew.phase:
		stats["wait_ticks"] = int(stats.get("wait_ticks", 0)) + 1
	return true




static func mark(sq: Squad, m: SoldierBrain, spot: Vector3, door_in: Vector3) -> void :
	if not sector_on or m == null:
		return
	var room_mid: Vector3 = spot
	var b: BuildingGen.Building = preload("res://scripts/ai/cqb_home.gd").building_of(sq.game, spot, 0.3)
	if b != null:
		for r: BuildingGen.Room in b.rooms:
			if r.contains(spot):
				room_mid = Vector3(r.centre.x, spot.y, r.centre.z)
				break
	var from: Vector3 = door_in if door_in.x < INF else m.body.global_position
	m.set_meta(SECTOR_META, [spot, room_mid, from, _now() + SECTOR_S])
	stats["marked"] = int(stats["marked"]) + 1




static func sector_act(b: SoldierBrain, delta: float) -> bool:
	if not sector_on or b == null or not b.has_meta(SECTOR_META):
		return false
	var mk: Array = b.get_meta(SECTOR_META)
	if _now() > float(mk[3]):
		return false
	var me: Soldier = b.body
	var here: Vector3 = me.global_position
	var spot: Vector3 = mk[0]
	var room_mid: Vector3 = mk[1]
	var from: Vector3 = mk[2]
	var aim_pt: Vector3
	if Vector2(here.x - spot.x, here.z - spot.z).length() <= SECTOR_NEAR:
		aim_pt = room_mid
	else:
		var on_dir: Vector3 = spot - from
		on_dir.y = 0.0
		if on_dir.length() < 0.1:
			on_dir = spot - here
			on_dir.y = 0.0
		aim_pt = spot + on_dir.normalized() * SECTOR_PAST
	var d: Vector3 = aim_pt - here
	d.y = 0.0
	if d.length() < 0.3:
		return false
	me.face(d.normalized())
	me.aim(Vector3(aim_pt.x, here.y + 1.2, aim_pt.z), delta)
	if not TickCrew.phase:
		stats["sector_ticks"] = int(stats["sector_ticks"]) + 1
	return true



static func pump(sq: Squad, live: Array) -> void :
	if not on or sq == null or not sq.has_meta(META):
		return
	var q: Array = sq.get_meta(META)
	if q.is_empty():
		return
	var now: = _now()
	var keep: Array = []
	for e: Array in q:

		if not is_instance_valid(e[0]):
			stats["dropped"] = int(stats["dropped"]) + 1
			continue
		var m: SoldierBrain = e[0]
		if m.body == null or m.body.dead or m.body.downed or not live.has(m) or m.direct_on:
			stats["dropped"] = int(stats["dropped"]) + 1
			continue
		if now > float(e[2]) + STALE:
			stats["dropped"] = int(stats["dropped"]) + 1
			continue
		if now < float(e[2]):
			keep.append(e)
			continue
		if m.has_meta(WAIT_META):
			m.remove_meta(WAIT_META)
		m.take_order(e[1], null, float(e[3]), true, SoldierBrain.OrderKind.MOVE)
		stats["sent"] = int(stats["sent"]) + 1
	sq.set_meta(META, keep)
