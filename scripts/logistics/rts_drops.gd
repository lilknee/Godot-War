class_name RtsDrops
extends RefCounted
















static var old_pick: bool = UserArgs.args.has("--olddroppick")


const SENDS: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.SUPPORT, 
	SoldierClass.Kind.ROCKET]

const TAKEN_COST: = 1.3


const MAX_PARTIES: = 3
const AGAIN_S: = 30.0


static var _taker: = {}

static var _sent: = {}



static func is_taker(team: int, q) -> bool:
	if old_pick or q == null or not is_instance_valid(q):
		return false
	var was: Dictionary = _taker.get(team, {})
	return not was.is_empty() and int(was.get("sid", 0)) == q.get_instance_id()



static func _let_go(w, team: int, free: Array) -> void :
	var was: Dictionary = _taker.get(team, {})
	var o = instance_from_id(int(was.get("sid", 0)))
	if o != null and is_instance_valid(o) and o is Squad and String(o.name).contains("_Party") and (free.has(o) or not old_pick):
		w._rejoin(team, o)
	_taker.erase(team)
	_sent.erase(team)



static func _spare_men(q, at: Vector3) -> Array:
	var rifles: Array = []
	var others: Array = []
	for m in q.alive():
		if m == q.leader or m.suspended or m.body == null or m.body.stowed() or m.body.downed or m.body.below or m.body.surrendered:
			continue
		if m.body.cls == null or not SENDS.has(m.body.cls.kind):
			continue
		if m.body.cls.kind == SoldierClass.Kind.RIFLEMAN:
			rifles.append(m)
		else:
			others.append(m)
	var near: = func(a, b) -> bool:
		return a.body.global_position.distance_squared_to(at) < b.body.global_position.distance_squared_to(at)
	rifles.sort_custom(near)
	others.sort_custom(near)
	return rifles + others



static func _pair(w, team: int, at: Vector3, value: int):
	var best = null
	var best_d: = INF
	for q in w.cmd._my_squads(team):
		if not is_instance_valid(q) or q.in_contact() or w.is_scout(team, q) or q.centre_below()\
		or (RtsForce.gather_fix and w.stuck_out(q)) or is_taker(team, q):
			continue

		var with_group: bool = w.force != null and w.force.out_with_group(q)
		var n: int = (q.alive() as Array).size()
		if n < (RtsForce.SECTION_MIN_MEN + 2 if with_group else 3) or (_spare_men(q, at) as Array).size() < 2:
			continue
		var dist: float = (q.centre() as Vector3).distance_to(at)
		if with_group or w.is_picket(team, q):
			dist *= TAKEN_COST
		if dist < best_d:
			best_d = dist
			best = q
	if best == null:
		return null
	var men: Array = _spare_men(best, at)
	var eq0: float = RtsEstimator.men_equiv(RtsEstimator.mix_of([best], []))
	var party = w.party_of(team, [men[0], men[1]], at, "two men sent for the supply drop at (%d,%d), +%d" % [roundi(at.x), roundi(at.z), value])

	if w.force != null and w.force.out_with_group(best):
		w.force.men_called_off(team, best, 2, eq0 - RtsEstimator.men_equiv(RtsEstimator.mix_of([best], [])))
	return party



static func _sender(w, team: int, free: Array, d):
	var at: Vector3 = d.at
	var loose: Array = w._unheld(free)
	if old_pick:

		if loose.size() >= 2:
			return w.cmd._nearest(loose, at)
		var pool: Array = []
		for q in free:
			if is_instance_valid(q) and not w.is_picket(team, q) and not (w.force != null and w.force.holds_section(q))\
			and not (q.alive() as Array).is_empty():
				pool.append(q)
		return w._detach_party(team, pool, at, "two men sent for the supply drop at (%d,%d)" % [roundi(at.x), roundi(at.z)], 2)
	var sent: Dictionary = _sent.get(team, {})
	var sent_n: int = int(sent.get("n", 0)) if int(sent.get("drop", -1)) == int(d.id) else 0
	if sent_n >= MAX_PARTIES or (sent_n > 0 and w.cmd._now() - float(sent.get("t", -9999.0)) < AGAIN_S):
		return null
	var sq = null
	var calm: Array = []
	for q in loose:
		if not q.in_contact() and not w.is_picket(team, q):
			calm.append(q)

	if loose.size() >= 2 and not calm.is_empty():
		sq = w.cmd._nearest(calm, at)
	if sq == null:
		sq = _pair(w, team, at, int(d.value))

	if sq == null and not calm.is_empty() and (w.cmd._my_squads(team) as Array).size() >= 2:
		sq = w.cmd._nearest(calm, at)
	if sq != null:
		_sent[team] = {"drop": int(d.id), "n": sent_n + 1, "t": w.cmd._now()}
	return sq



static func step(w, team: int, free: Array) -> int:
	var sd = SupplyDrops.i
	var d = sd.wanted_by(team) if sd != null and is_instance_valid(sd) else null
	if d == null:
		_let_go(w, team, free)
		return 0
	var at: Vector3 = d.at
	var sq = null
	var was: Dictionary = _taker.get(team, {})
	if int(was.get("drop", -1)) == int(d.id):
		var o = instance_from_id(int(was.get("sid", 0)))
		if o != null and is_instance_valid(o) and not (o.alive() as Array).is_empty()\
		and (old_pick or not (RtsForce.gather_fix and w.stuck_out(o))):
			if free.has(o):
				sq = o
			elif not old_pick:


				return 0
	if sq == null:
		sq = _sender(w, team, free, d)
	if sq == null:
		_taker.erase(team)
		return 0
	free.erase(sq)
	if w.force != null:
		w.force.release(sq)
	var sid: int = sq.get_instance_id()
	var st: Dictionary = w.cmd._plan.get(sid, {})
	var same: bool = int(st.get("drop", -1)) == int(d.id) and int(st.get("task", -1)) == RtsCommander.Task.CAPTURE
	var going: bool = same and sq.cmd == Squad.Cmd.CAPTURE and (sq.cmd_at as Vector3).distance_to(at) < 1.0
	if not going:
		for m in sq.alive():
			if SoldierBrain.posts(m.stance):
				m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
			if m.has_order():
				m.clear_order()
		w.cmd._assign(sq, {"at": at, "task": RtsCommander.Task.CAPTURE, "score": 99.0, "ref": null, "ring": true})
	w.cmd._plan[sid] = {"task": RtsCommander.Task.CAPTURE, "at": at, 
		"since": float(st.get("since", w.cmd._now())) if same else w.cmd._now(), "drop": int(d.id)}
	if not same:
		w._note[team] = "going for the supply drop at (%d,%d), +%d" % [roundi(at.x), roundi(at.z), int(d.value)]
		w.cmd._last_note[team] = String(w._note[team])
	_taker[team] = {"sid": sid, "drop": int(d.id)}
	return 1
