class_name ControlGroups
extends RefCounted



































static var on: bool = not UserArgs.args.has("--oldctrlgroup")

const HULL_GROUPS: = preload("res://scripts/core/hull_groups.gd")


const REFUSED: = 0
const MADE: = 1
const ONE_SQUAD: = 2


static var _squads: = {}
static var _men: = {}
static var _tidied: = 0

static var made: = 0
static var renumbered: = 0
static var swapped: = 0
static var refused: = 0
static var joined: = 0



static func active() -> bool:
	return on and HULL_GROUPS.on



static func clear() -> void :
	_squads.clear()
	_men.clear()
	HULL_GROUPS.hold_set([])







static func take(cl, n: int) -> int:
	var p: = _held_parts(cl)
	var sqs: Array = p[0]
	var loose: Array = p[1]
	var hulls: Array = p[2]

	var remote: bool = cl.net_held is Array
	if sqs.size() == 1 and loose.is_empty() and hulls.is_empty():
		if not remote:

			_forget(n)
			_leave(sqs[0])
			_tidy()
			_list_again(cl)
		if not Net.puppet():
			_make_room(cl, n, sqs[0])
		renumbered += 1
		return ONE_SQUAD
	if remote:
		refused += 1
		return REFUSED
	if not put(n, sqs, loose, hulls):
		return REFUSED
	cl._say(RadioChatter.Act.SELECT)
	if PlayLog.on:
		if sqs.is_empty() and loose.is_empty():
			PlayLog.note("SQUAD", "vehicle group %d now %d hulls" % [n, HULL_GROUPS.of_number(n).size()])
		else:
			PlayLog.note("SQUAD", "group %d now %d squads, %d men, %d hulls: nobody moved" % [n, sqs.size(), 
				loose.size(), hulls.size()])
	_list_again(cl)
	_on_map(cl, n, sqs, loose, hulls)
	return MADE




static func _held_parts(cl) -> Array:
	cl._prune_selection()
	var sqs: Array = cl.held_squads()
	var loose: Array = []
	for m in cl.selected_men:
		if m != null and is_instance_valid(m) and not sqs.has(m.squad):
			loose.append(m)
	var hulls: Array = []
	for v in cl.selected_vehicles:
		if v == null or not is_instance_valid(v) or v.dead:
			continue
		var hsq = SquadBook.squad_of_hull(cl.game, v)
		if hsq == null or not sqs.has(hsq):
			hulls.append(v)
	return [sqs, loose, hulls]




static func put(n: int, squads: Array, men: Array, hulls: Array) -> bool:
	if n < 1:
		return false
	var sq_in: Array = []
	for s in squads:
		if _live(s) and not sq_in.has(s):
			sq_in.append(s)
	var men_in: Array = []
	for m in men:
		if _live(m) and not men_in.has(m):
			men_in.append(m)
	var hull_in: Array = []
	for v in hulls:
		if v != null and is_instance_valid(v) and not v.dead and not hull_in.has(v):
			hull_in.append(v)
	if sq_in.is_empty() and men_in.is_empty() and hull_in.is_empty():
		return false
	for k in _squads.keys():
		var had: Array = _squads[k]
		for s in sq_in:
			had.erase(s)
	for k in _men.keys():
		var had_m: Array = _men[k]
		for m in men_in:
			had_m.erase(m)
	_squads[n] = sq_in
	_men[n] = men_in
	if hull_in.is_empty():
		HULL_GROUPS.drop(n)
	else:
		HULL_GROUPS.assign(n, hull_in)
	_tidy()
	made += 1
	return true



static func _forget(n: int) -> void :
	_squads.erase(n)
	_men.erase(n)
	HULL_GROUPS.drop(n)



static func _leave(sq) -> void :
	for k in _squads.keys():
		var had: Array = _squads[k]
		had.erase(sq)


static func _list_again(cl) -> void :
	if cl.get("_unit_roster") != null:
		cl._unit_roster.set("_t", 0.0)



static func _live(x) -> bool:
	if x == null or not is_instance_valid(x):
		return false
	if x is Squad:
		return x.formed and not x.alive().is_empty()
	if x is SoldierBrain:
		var b = x.body
		return b != null and is_instance_valid(b) and not b.dead and not b.surrendered
	return false



static func _tidy() -> void :
	for d: Dictionary in [_squads, _men]:
		for k in d.keys():
			var list: Array = d[k]
			for i in range(list.size() - 1, -1, -1):
				if not _live(list[i]):
					list.remove_at(i)
			if list.is_empty():
				d.erase(k)
	var nums: Array = []
	for k in _squads.keys():
		nums.append(int(k))
	for k in _men.keys():
		if not nums.has(int(k)):
			nums.append(int(k))
	HULL_GROUPS.hold_set(nums)



static func of_number(n: int) -> Dictionary:
	_tidy()
	var s: Array = _squads.get(n, [])
	var m: Array = _men.get(n, [])
	return {"squads": s.duplicate(), "men": m.duplicate(), "hulls": HULL_GROUPS.of_number(n).duplicate()}



static func numbers() -> Array:
	_tidy()
	return HULL_GROUPS.numbers()




static func number_of_squad(sq) -> int:
	if sq == null or not is_instance_valid(sq):
		return 0
	for k in _squads:
		var list: Array = _squads[k]
		if list.has(sq):
			return int(k)
	if _men.is_empty() or sq.formed:
		return 0
	var live: Array = sq.alive()
	if live.is_empty():
		return 0
	for k in _men:
		var list_m: Array = _men[k]
		var all: = true
		for m in live:
			if not list_m.has(m):
				all = false
				break
		if all:
			return int(k)
	return 0




static func key_of_squad(sq) -> int:
	if not on or (_squads.is_empty() and _men.is_empty()):
		return -1

	var now: = Time.get_ticks_msec()
	if now - _tidied > 1000 or now < _tidied:
		_tidied = now
		_tidy()
	var g: = number_of_squad(sq)
	if g > 0:
		return HULL_GROUPS.key_of(g)
	var own: int = int(sq.callsign) if sq.formed else 0
	if own > 0 and (_squads.has(own) or _men.has(own)):
		return 0
	return -1







static func press(cl, n: int, additive: bool) -> bool:
	if _squads.is_empty() and _men.is_empty():
		return false
	var g: = of_number(n)
	var squads: Array = g.squads
	var men: Array = g.men
	var hulls: Array = g.hulls
	if squads.is_empty() and men.is_empty():
		return false
	var now: = Time.get_ticks_msec()
	var twice: bool = now - int(cl._squad_tap.get(n, -100000)) < int(cl.SQUAD_TAP_MS)
	cl._squad_tap[n] = now
	if not squads.is_empty() or not hulls.is_empty():
		cl.hold_units(squads, hulls, additive, 0 if twice else -1)
	elif not additive:
		cl.squad_held = false
		cl.build_mode = false
		cl._drop_fob()
		cl.selected_men.clear()
		cl.selected_vehicles.clear()
		cl._held_with.clear()
	for m in men:
		if not cl.selected_men.has(m):
			cl.selected_men.append(m)
	if squads.is_empty() and hulls.is_empty():
		cl._say(RadioChatter.Act.SELECT)
		cl._follow_selection()
		if twice and cl.game != null and cl.game.has_method("look_at_ground"):
			var first = men[0]
			cl.game.look_at_ground(first.body.global_position)
	return true







static func _make_room(cl, n: int, one) -> void :
	var game = cl.game
	var team: = int(one.team)
	var nf: int = SquadNumbers.force_of(one)
	var other = SquadNumbers.of_number(game, team, n, nf)
	if other == null or other == one:
		return
	var old: = int(one.callsign)
	var give: = 0
	if old >= 1 and old <= SquadBook.NUMBERS and old != n:
		give = old
	else:
		for k in range(1, SquadBook.NUMBERS + 1):
			if k != n and SquadNumbers.of_number(game, team, k, nf) == null:
				give = k
				break
	other.callsign = give
	swapped += 1
	if give > 0:
		cl._group_on_map(give, other)
	if PlayLog.on:
		PlayLog.note("SQUAD", "squad %d is squad %d now: its number went to the squad held" % [n, give])






static func joins(cl) -> bool:
	var p: = _held_parts(cl)
	var sqs: Array = p[0]
	var loose: Array = p[1]
	var hulls: Array = p[2]
	return sqs.size() == 1 and ( not loose.is_empty() or not hulls.is_empty())





static func join_held(cl) -> bool:
	var p: = _held_parts(cl)
	var sqs: Array = p[0]
	if sqs.size() != 1:
		return false
	var one = sqs[0]
	var game = cl.game
	var come: Array = SquadBook._eligible(game, int(one.team), p[1])
	var live: Array = one.alive()
	var room: int = maxi(int(SquadBook.MECH_SQUAD.cap(one)) - live.size(), 0)
	var left: = maxi(come.size() - room, 0)
	if come.size() > room:
		var L = one.leader
		var at: Vector3 = L.body.global_position if L != null and is_instance_valid(L) and L.body != null\
		else one.centre()
		come = SquadBook._nearest(come, at, room)
	var hulls_was: int = (one.hulls as Array).size()
	SquadBook.join(game, one, come, p[2])
	var hulls_in: int = (one.hulls as Array).size() - hulls_was
	if come.is_empty() and hulls_in <= 0:
		return false
	joined += 1
	if not (cl.net_held is Array):
		cl._hold_squad(one, false)
		cl._say(RadioChatter.Act.SELECT)
	if PlayLog.on:
		PlayLog.note("SQUAD", "squad %d took in %d men and %d hulls (CREATE SQUAD)%s" % [int(one.callsign), 
			come.size(), hulls_in, ", full: %d held left out" % left if left > 0 else ""])
	return true






static func _on_map(cl, n: int, squads: Array, men: Array, hulls: Array) -> void :
	var game = cl.game
	var c = game.get("campaign") if game != null else null
	if c == null or not CampaignGroups.sync_on or not OneMapFront.on or c.war == null or not c.has_method("submit"):
		return
	var bodies: Array = []
	for sq in squads:
		for m in sq.alive():
			bodies.append(m.body)
		for v in sq.hulls:
			bodies.append(v)
	for m in men:
		bodies.append(m.body)
	for v in hulls:
		bodies.append(v)
	var ids: Array = []
	for b in bodies:
		if b != null and is_instance_valid(b) and b.has_meta(&"campaign_unit"):
			var id: = int(b.get_meta(&"campaign_unit"))
			if not ids.has(id):
				ids.append(id)
	if not ids.is_empty():
		c.submit("group", {"num": n, "units": ids, "from_battle": true})
