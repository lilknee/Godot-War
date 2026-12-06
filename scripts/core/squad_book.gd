class_name SquadBook
extends RefCounted


















const NUMBERS: = 10




const CAP: = 12



static var cap_on: = not UserArgs.args.has("--oldsquadpick")

const SQUAD_DRILL: = preload("res://scripts/ai/squad_drill.gd")

const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")

const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")

const SQUAD_REFILL: = preload("res://scripts/ai/squad_refill.gd")







static func form(game: Node, team: int, men: Array, hulls: Array = [], 
		number: = 0) -> Squad:
	var take: = _eligible(game, team, men)
	if take.is_empty():
		return null
	if cap_on and take.size() > CAP:
		take = _around_lead(take, CAP)

	var nf: int = SQUAD_NUMBERS.force_of_men(team, take)
	var n: = number if number > 0 and SQUAD_NUMBERS.of_number(game, team, number, nf) == null\
	else SQUAD_NUMBERS.free_number(game, team, nf)
	var sq: = Squad.new()
	sq.name = "%s_Squad_%d" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], n]
	sq.team = team
	sq.game = game
	sq.player = game.human_team(team) if game.has_method("human_team") else true
	sq.formed = true
	sq.callsign = n


	sq.standing = 0
	sq.standing_until = 0

	if take.all( func(m): return m.direct_on):
		sq.standing = SoldierBrain.DIRECT.STANDING_DIRECT
	sq.objective = (take[0] as SoldierBrain).body.global_position
	game.add_child(sq)
	game.squads.append(sq)
	_bring_in(game, sq, take)
	for v in hulls:
		attach_hull(game, sq, v)
	_lead_by_rank(sq)
	_form_up(sq)

	SQUAD_REFILL.note(sq)
	return sq










static func make_whole(game: Node, sq: Squad, want: = 0) -> int:
	if game == null or sq == null or not is_instance_valid(sq):
		return 0
	var nf: int = SQUAD_NUMBERS.force_of(sq)
	var n: = want if want > 0 and SQUAD_NUMBERS.of_number(game, sq.team, want, nf) == null\
	else SQUAD_NUMBERS.free_number(game, sq.team, nf)
	sq.name = "%s_Squad_%d" % [Game.TEAM_NAME[sq.team % Game.TEAM_NAME.size()], n]
	sq.player = game.human_team(sq.team) if game.has_method("human_team") else true
	sq.formed = true
	sq.callsign = n
	sq.standing = 0
	sq.standing_until = 0
	var live: = sq.alive()
	if not live.is_empty() and live.all( func(m): return m.direct_on):
		sq.standing = SoldierBrain.DIRECT.STANDING_DIRECT
	if sq.drill == null:
		sq.drill = SQUAD_DRILL.new(sq)
	_lead_by_rank(sq)
	SQUAD_REFILL.note(sq)
	return n





static func form_all(game: Node, team: int, men: Array, hulls: Array = []) -> Array:
	var take: = _eligible(game, team, men)
	if take.is_empty():
		return []
	if not cap_on:
		var one: = form(game, team, take, hulls)
		return [one] if one != null else []
	var made: Array = []
	for grp in _split(take, CAP):
		var sq: = form(game, team, grp)
		if sq != null:
			made.append(sq)
	for v in hulls:
		if not is_instance_valid(v) or not (v is Vehicle):
			continue
		var best: Squad = null
		var best_d: = INF
		for sq in made:
			var d: float = (v as Vehicle).global_position.distance_squared_to(sq.centre())
			if d < best_d:
				best_d = d
				best = sq
		if best != null:
			attach_hull(game, best, v)
	return made



static func join(game: Node, sq: Squad, men: Array, hulls: Array = []) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	var take: = _eligible(game, sq.team, men)
	_bring_in(game, sq, take)
	for v in hulls:
		attach_hull(game, sq, v)
	if sq.leader == null or not is_instance_valid(sq.leader)\
	or not sq.alive().has(sq.leader):
		_lead_by_rank(sq)



	if sq.drill == null:
		sq.drill = SQUAD_DRILL.new(sq)
	sq.drill.take_in(take)
	SQUAD_REFILL.note(sq)









static func assign(game: Node, team: int, number: int, men: Array, 
		hulls: Array, whole: Array = []) -> Squad:


	var sq: = SQUAD_NUMBERS.of_number(game, team, number, SQUAD_NUMBERS.force_of_men(team, men + hulls))
	if not cap_on:
		if sq == null:
			if men.is_empty():

				return null
			return form(game, team, men, hulls, number)
		join(game, sq, men, hulls)
		return sq
	var take: = _eligible(game, team, men)
	if sq == null:
		if take.is_empty():

			return null

		if whole.size() == 1 and _all_of(take, whole[0]):
			var one: Squad = whole[0]
			one.callsign = number

			if one.has_meta(&"premade"):
				one.remove_meta(&"premade")





			if not one.formed:
				one.formed = true
				one.player = game.human_team(team) if game.has_method("human_team") else true
				if one.drill == null:
					one.drill = SQUAD_DRILL.new(one)
				if one.leader == null or not is_instance_valid(one.leader):
					_lead_by_rank(one)
			for v in hulls:
				attach_hull(game, one, v)
			return one
		return form(game, team, take, hulls, number)
	if sq.has_meta(&"premade"):
		sq.remove_meta(&"premade")
	var come: Array = []
	for m in take:
		if m.squad != sq:
			come.append(m)

	var room: = maxi(MECH_SQUAD.cap(sq) - sq.alive().size(), 0)
	if come.size() > room:
		var L = sq.leader
		var at: Vector3 = L.body.global_position if L != null and is_instance_valid(L)\
		and L.body != null else sq.centre()
		come = _nearest(come, at, room)
	join(game, sq, come, hulls)
	return sq






static func disband(game: Node, sq: Squad) -> void :
	if sq == null or not is_instance_valid(sq) or not sq.formed:
		return
	sq.formed = false
	sq.callsign = 0
	sq.standing = 0
	sq.chosen_leader = null
	sq.hulls.clear()
	sq.sent_alone.clear()
	if sq.drill != null:
		sq.drill._end_ride(false)
		sq.drill.firm = false
	if sq.cmd == Squad.Cmd.MOVE:
		sq.cmd = Squad.Cmd.HOLD
	if not old_disband and game != null:
		_shed_stragglers(game, sq)
	if not cap_on or game == null or game.get("cfg") == null:
		return
	var live: = sq.alive()
	var size: int = maxi(int(game.cfg.units_per_squad), 1)
	if live.size() <= size:
		return
	var groups: = _split(live, size)
	var keep: Array = groups[0]
	for grp in groups:
		if grp.has(sq.leader):
			keep = grp
	for grp in groups:
		if grp != keep:
			_section(game, sq, grp)









static var old_disband: = UserArgs.args.has("--olddisband")

static var old_shed_cap: = UserArgs.args.has("--oldshedcap")
const STRAGGLE: = 25.0
const STRAGGLE_TOGETHER: = 12.0

static var shed: = 0

static func _shed_stragglers(game: Node, sq: Squad) -> void :
	var live: = sq.alive()
	if live.size() < 2:
		return
	var at: = Vector3.ZERO
	var lead = sq.leader
	if lead != null and is_instance_valid(lead) and lead.body != null and not lead.body.dead and live.has(lead):
		at = lead.body.global_position
	else:
		for m in live:
			at += m.body.global_position
		at /= float(live.size())
	var out: Array = []
	for m in live:
		var d: Vector3 = m.body.global_position - at
		d.y = 0.0
		if d.length() > STRAGGLE:
			out.append(m)
	if out.is_empty() or out.size() == live.size():
		return

	while not out.is_empty():
		var grp: Array = [out.pop_back()]
		var grew: = true
		while grew:
			grew = false
			for i in range(out.size() - 1, -1, -1):
				for g2 in grp:
					if out[i].body.global_position.distance_to(g2.body.global_position) < STRAGGLE_TOGETHER:
						grp.append(out[i])
						out.remove_at(i)
						grew = true
						break
		shed += grp.size()




		var most: int = grp.size()
		if cap_on and not old_shed_cap and game.get("cfg") != null:
			most = maxi(int(game.cfg.units_per_squad), 1)
		for part in _split(grp, most):
			_section(game, sq, part)





static func _section(game: Node, from: Squad, men: Array) -> Squad:
	var sec: = Squad.new()
	sec.name = "%s_Section%d" % [Game.TEAM_NAME[from.team % Game.TEAM_NAME.size()], 
		game.squads.size()]
	sec.team = from.team
	sec.game = game
	sec.player = from.player
	var c: = Vector3.ZERO
	for m in men:
		c += m.body.global_position
	c /= float(maxi(men.size(), 1))
	sec.objective = c
	sec.cmd = Squad.Cmd.HOLD
	sec.cmd_at = c
	game.add_child(sec)
	game.squads.append(sec)
	var best: SoldierBrain = null
	for m in men:
		if best == null or Squad._outranks(m, best):
			best = m
	for m in men:
		if m.body != null and m.body.is_leader:
			m.body.set_leader(false)
		game.transfer_man(m, sec)
	if best != null:
		sec.leader = best
		best.body.set_leader(true)
	return sec



static func attach_hull(game: Node, sq: Squad, v) -> void :
	if v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead\
	or sq == null or v.team != sq.team or v.is_soft_skin():
		return
	var had: = squad_of_hull(game, v)
	if had == sq:
		return
	if had != null:
		had.hulls.erase(v)
	sq.hulls.append(v)


static func detach_hull(game: Node, v) -> void :
	var had: = squad_of_hull(game, v)
	if had != null:
		had.hulls.erase(v)


static func squad_of_hull(game: Node, v) -> Squad:
	if game == null or v == null:
		return null
	for sq in game.squads:
		if is_instance_valid(sq) and sq.formed and sq.hulls.has(v):
			return sq
	return null



static func of_number(game: Node, team: int, n: int) -> Squad:
	if game == null or n <= 0:
		return null
	for sq in game.squads:
		if is_instance_valid(sq) and sq.formed and sq.team == team\
		and sq.callsign == n and not sq.alive().is_empty():
			return sq
	return null


static func free_number(game: Node, team: int) -> int:
	for n in range(1, NUMBERS + 1):
		if of_number(game, team, n) == null:
			return n
	return 0



static func squads_of(game: Node, team: int) -> Array:
	var out: Array = []
	if game == null:
		return out
	for sq in game.squads:
		if is_instance_valid(sq) and sq.formed and sq.team == team\
		and not sq.alive().is_empty():
			out.append(sq)
	out.sort_custom( func(a, b) -> bool:
		var na: int = a.callsign if a.callsign > 0 else 99
		var nb: int = b.callsign if b.callsign > 0 else 99
		return na < nb)
	return out


static func _nobody_down(sq: Squad) -> bool:
	for m in sq.members:
		if is_instance_valid(m) and m.body != null and m.body.downed and not m.body.dead:
			return false
	return true






static func _eligible(game: Node, team: int, men: Array) -> Array:
	var out: Array = []
	for m in men:
		if m == null or not is_instance_valid(m) or not (m is SoldierBrain):
			continue
		var b: Soldier = m.body
		if b == null or b.dead or b.downed or b.surrendered or b.team != team:
			continue
		if m.squad != null and is_instance_valid(m.squad) and m.squad.medical:
			continue
		if b.carrier != null and is_instance_valid(b.carrier) and b.carrier.heli != null:
			continue
		if not out.has(m):
			out.append(m)
	return out



static func _around_lead(men: Array, n: int) -> Array:
	var lead: SoldierBrain = null
	for m in men:
		if lead == null or Squad._outranks_lot(m, lead):
			lead = m
	return _nearest(men, lead.body.global_position, n)



static func _nearest(men: Array, at: Vector3, n: int) -> Array:
	var by: = men.duplicate()
	by.sort_custom( func(a, b) -> bool:
		return a.body.global_position.distance_squared_to(at)\
		< b.body.global_position.distance_squared_to(at))
	return by.slice(0, maxi(n, 0))





static func _split(men: Array, most: int) -> Array:
	var n: = men.size()
	var k: = int(ceil(float(n) / float(maxi(most, 1))))
	if k <= 1:
		return [men]
	var c: = Vector3.ZERO
	for m in men:
		c += m.body.global_position
	c /= float(n)
	var sxx: = 0.0
	var szz: = 0.0
	var sxz: = 0.0
	for m in men:
		var d: Vector3 = m.body.global_position - c
		sxx += d.x * d.x
		szz += d.z * d.z
		sxz += d.x * d.z
	var ang: = 0.5 * atan2(2.0 * sxz, sxx - szz)
	var axis: = Vector3(cos(ang), 0.0, sin(ang))
	var by: = men.duplicate()
	by.sort_custom( func(a, b) -> bool:
		return (a.body.global_position - c).dot(axis) < (b.body.global_position - c).dot(axis))
	var out: Array = []
	var at: = 0
	for i in k:
		var size: = int(float(n - at) / float(k - i))
		out.append(by.slice(at, at + size))
		at += size
	return out


static func _all_of(men: Array, sq: Squad) -> bool:
	for m in men:
		if m.squad != sq:
			return false
	return true


static func _bring_in(game: Node, sq: Squad, men: Array) -> void :
	for m in men:
		if m.squad == sq:
			continue
		if m.body != null and m.body.is_leader:
			m.body.set_leader(false)
		game.transfer_man(m, sq)
		m.served = 0.0

		m.clear_order(true)


static func _lead_by_rank(sq: Squad) -> void :
	var best: SoldierBrain = null
	for m in sq.alive():
		if best == null or Squad._outranks_lot(m, best):
			best = m
	if best == null:
		return
	for m in sq.alive():
		if m != best and m.body.is_leader:
			m.body.set_leader(false)
	sq.leader = best
	best.body.set_leader(true)



static func _form_up(sq: Squad) -> void :
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return
	var f: Vector3 = - L.body.global_transform.basis.z
	f.y = 0.0
	sq.order_move(L.body.global_position, f)
