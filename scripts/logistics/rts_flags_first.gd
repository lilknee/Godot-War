class_name RtsFlagsFirst
extends RefCounted



























const STRAT: = preload("res://scripts/logistics/general_strategy.gd")

const EXP_GEN: = preload("res://scripts/logistics/exp_general.gd")


const PARTY_MEN: = 4

const SPLIT_FROM: = 7


static func on(p: CommanderPersonality) -> bool:
	return STRAT.w(p, &"flags_first", 0.0) >= 0.5



static func want(p: CommanderPersonality, want_n: int, n_points: int) -> int:
	return n_points if on(p) else want_n





static func party(war, team: int, pt, free: Array):
	var force = war.force
	var best = null
	for held_ok: bool in [false, true]:
		var best_d: = INF
		for q in free:
			if q == null or not is_instance_valid(q):
				continue
			if (q.alive() as Array).size() < PARTY_MEN or q.in_contact():
				continue
			if war.is_picket(team, q) or war.is_scout(team, q):
				continue
			if force != null:
				if force.out_with_group(q) or ( not held_ok and force.holds_section(q)):
					continue
			var d: float = (q.centre() as Vector3).distance_to(pt.at)
			if d < best_d:
				best_d = d
				best = q
		if best != null:
			break
	if best != null:
		STRAT.note(war.cmd, team, "flag_parties")
		return best
	return _half(war, team, pt)




static func _half(war, team: int, pt):

	if not (war._pickets.get(team, {}) as Dictionary).is_empty():
		return null
	var src = null
	var most: = SPLIT_FROM - 1
	for q in war.cmd._my_squads(team):
		if q == null or not is_instance_valid(q) or q.in_contact() or war.is_picket(team, q):
			continue
		if war.force != null and war.force.out_with_group(q):
			continue
		var n: int = (q.alive() as Array).size()
		if n > most:
			most = n
			src = q
	if src == null:
		return null
	var at: Vector3 = pt.at
	var cands: Array = []
	for m in src.alive():
		if m == src.leader or m.suspended or m.body == null or m.body.stowed():
			continue
		cands.append(m)
	var take: int = mini(cands.size(), most / 2)
	if take < PARTY_MEN - 1:
		return null
	cands.sort_custom( func(a, b) -> bool:
		return a.body.global_position.distance_squared_to(at) < b.body.global_position.distance_squared_to(at))
	STRAT.note(war.cmd, team, "flag_parties")
	return war.party_of(team, cands.slice(0, take), at, 
		"%d men sent to take point %s at (%d,%d)" % [take, String(pt.letter), roundi(at.x), roundi(at.z)])




static func blow(cmd, team: int) -> bool:
	if cmd == null or not on(STRAT.of(cmd, team)):
		return false
	if not EXP_GEN.blow_ok(cmd, team):
		return false
	var net = cmd.net
	if net == null or net.points == null:
		return false
	var foe: int = cmd._enemy_of(team)
	for pt in net.points.points:
		if int(pt.holder) == foe:
			return true
	return false







static func hold_stake(cmd, team: int) -> bool:
	if cmd == null or not on(STRAT.of(cmd, team)):
		return false
	var net = cmd.net
	if net == null:
		return false
	for fac in net.facilities:
		if is_instance_valid(fac) and int(fac.team) == team and int(fac.kind) == Facility.Kind.BARRACKS and bool(fac.built):
			return false
	return true
