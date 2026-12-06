class_name MenCap
extends RefCounted

































const DEMO: = 120


static var _lim: = -1


static var _frame: = PackedInt64Array([-1, -1, -1, -1])
static var _men: = PackedInt32Array([0, 0, 0, 0])



static func limit() -> int:
	if _lim < 0:
		_lim = _read()
	return _lim


static func _read() -> int:
	if UserArgs.args.has("--nomencap"):
		return 0
	for a: String in UserArgs.args:
		if a.begins_with("--mencap="):
			return maxi(int(a.substr(9)), 0)
	return DEMO if DemoFront.on else 0


static func on() -> bool:
	return limit() > 0



static func set_limit(n: int) -> void :
	_lim = maxi(n, 0)
	_frame.fill(-1)




static func soldiers_of(trainer: int, unit: int) -> int:
	match trainer:
		Facility.Kind.BARRACKS, Facility.Kind.MEDIC_TENT:
			return SupplyNet.men_for(trainer, unit)
		Facility.Kind.FACTORY:
			if unit == SupplyNet.MECH_UNIT:
				return SupplyNet.MECH_SQUAD.SIZE
			if unit == Vehicle.Kind.JEEP:
				return Vehicle.JEEP.TEAM.size()
	return 0



static func soldiers_of_tool(t: int) -> int:
	if t == CommandLayer.Tool.SQ_SF:
		return SpecialForces.MEN
	if t < 0 or t >= CommandLayer.TOOL_TRAINER.size():
		return 0
	var trainer: = int(CommandLayer.TOOL_TRAINER[t])
	if trainer < 0:
		return 0
	return soldiers_of(trainer, int(CommandLayer.TOOL_UNIT[t]))



static func used(net, team: int, fresh: = false) -> int:
	if net == null:
		return 0

	var keep: bool = team >= 0 and team < _frame.size() and OS.get_thread_caller_id() == OS.get_main_thread_id()
	var f: = Engine.get_physics_frames()
	if keep and not fresh and _frame[team] == f:
		return _men[team]
	var n: = _count(net, team)
	if keep:
		_frame[team] = f
		_men[team] = n
	return n


static func _count(net, team: int) -> int:
	var n: = 0
	var g = net.game
	if g != null and is_instance_valid(g):
		for s: Soldier in g.soldiers:


			if s != null and is_instance_valid(s) and s.team == team and not s.dead and not s.cuffed:
				n += 1

		for sq: Squad in g.squads:
			if sq != null and is_instance_valid(sq) and sq.team == team and sq.has_meta(&"mech_owed"):
				n += (sq.get_meta(&"mech_owed") as Array).size()

	for fac in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.hp > 0.0:
			for u in fac.queue:
				n += soldiers_of(int(fac.kind), int(u))
	for q in net.quarters(team):
		if is_instance_valid(q):
			for u in q.queue:
				n += soldiers_of(Facility.Kind.BARRACKS, int(u))

	var pd = ParaDrop.i
	if pd != null and is_instance_valid(pd):
		n += int(pd.men_up(team))

	for p in Outpost.live:
		if p == null or not is_instance_valid(p) or int(p.team) != team or bool(p.ruin) or p.runners == null:
			continue
		var r = p.runners
		n += int(r.get("_owed"))
		if r.medics != null:
			n += int(r.medics.get("_owed"))
		if r.garrison != null:
			var owed: Array = r.garrison.get("_owed")
			for role in owed.size():
				n += int(owed[role]) * int(r.garrison.men_cost(role))
	return n




static func room(net, team: int, men: int, fresh: = false) -> bool:
	if not on() or men <= 0:
		return true
	var ok: bool = used(net, team, fresh) + men <= limit()
	if fresh:
		forget(team)
	return ok





static func left(net, team: int) -> int:
	if not on():
		return 1 << 20
	return maxi(limit() - used(net, team), 0)



static func forget(team: = -1) -> void :
	if OS.get_thread_caller_id() != OS.get_main_thread_id():
		return
	if team < 0 or team >= _frame.size():
		_frame.fill(-1)
	else:
		_frame[team] = -1






static func room_for(net, team: int, weight: float) -> bool:
	if weight <= 0.0 or weight >= RtsSettings.i().hull_cap_weight:
		return true
	return room(net, team, 1)



static func words(net, team: int) -> String:
	return "UNIT CAP %d/%d" % [mini(used(net, team), 999), limit()]
