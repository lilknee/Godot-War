class_name DiggerBook
extends RefCounted












static func error(net: SupplyNet, team: int, f: Fob) -> String:
	if not DiggerWork.enabled:
		return "NOT IN THIS BUILD"
	if f == null or not is_instance_valid(f) or f.hp <= 0.0:
		return "NEEDS A BASE"
	if f.team != team:
		return "NOT OUR BASE"
	if not f.built:
		return "BASE NOT FINISHED"
	if f.digger_train_t >= 0.0:
		return "DIGGER TRAINING  %ds" % int(ceil(maxf(f.ammo_train_cycle() - f.digger_train_t, 0.0)))
	if net.balance(team) < net.unit_price(team, CommandLayer.Tool.EXCAVATOR):
		return "NOT ENOUGH SUPPLY"
	if not net.has_men(team, SupplyNet.men_for_tool(CommandLayer.Tool.EXCAVATOR)):
		return net.no_men_words(team, SupplyNet.men_for_tool(CommandLayer.Tool.EXCAVATOR))
	if not net.has_force_room(team, CommandLayer._cap_weight(CommandLayer.Tool.EXCAVATOR)):
		return "UNIT CAP REACHED"
	return ""



static func buy(net: SupplyNet, team: int, f: Fob) -> Fob:
	if f == null:
		f = net.ammo_truck_base(team)
	if error(net, team, f) != "":
		return null

	var price: = net.unit_price(team, CommandLayer.Tool.EXCAVATOR)
	var id: = f.get_instance_id()
	net._digger_force[id] = net.force_of(team)
	net._digger_paid[id] = price
	net.spend(team, price)
	net.spend_men(team, SupplyNet.men_for_tool(CommandLayer.Tool.EXCAVATOR))
	f.digger_train_t = 0.0
	return f



static func tick(net: SupplyNet) -> void :
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.digger_train_t < 0.0 or f.hp <= 0.0:
			continue
		if f.digger_train_t < f.ammo_train_cycle():
			continue
		f.digger_train_t = -1.0
		deliver(net, f)


static func deliver(net: SupplyNet, f: Fob) -> Vehicle:
	var toward: Vector3 = f.global_position - Vector3(f.global_position.x, 0.0, f.global_position.z).normalized() * 30.0
	var at: Vector3 = f.approach_point(toward, Fob.HULL_CLEAR)
	var was: = SupplyNet.ordering_force
	var bf: = int(net._digger_force.get(f.get_instance_id(), -1))
	if bf >= 0:
		SupplyNet.ordering_force = bf
	var v: Vehicle = net.game.spawn_rts_vehicle(f.team, at, Vehicle.Kind.EXCAVATOR)
	SupplyNet.ordering_force = was
	return v



static func cancel(net: SupplyNet, team: int) -> Vector2:
	var best: Fob = null
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or f.digger_train_t < 0.0:
			continue
		if best == null or f.digger_train_t < best.digger_train_t:
			best = f
	if best == null:
		return Vector2(-1.0, -1.0)
	best.digger_train_t = -1.0
	var id: = best.get_instance_id()
	var paid: = float(net._digger_paid.get(id, RtsSettings.cost(CommandLayer.Tool.EXCAVATOR)))
	var fo: = int(net._digger_force.get(id, -1))
	net._digger_paid.erase(id)
	net._digger_force.erase(id)
	net.credit(team, paid, fo)
	var m: = SupplyNet.men_for_tool(CommandLayer.Tool.EXCAVATOR)
	net.credit_men(team, float(m), fo)
	return Vector2(paid, float(m))



static func lock_words(net: SupplyNet, team: int, f: Fob) -> String:
	if not DiggerWork.enabled:
		return "NOT IN THIS BUILD"
	var m: = SupplyNet.men_for_tool(CommandLayer.Tool.EXCAVATOR)
	if not net.has_men(team, m):
		return net.no_men_words(team, m)
	if net.producer(team, Facility.Kind.FACTORY) != null:
		return ""
	if net.fob_count(team) <= 0:
		return "NEEDS A BASE"
	var why: = error(net, team, f if f != null else net.ammo_truck_base(team))
	return "" if why == "NOT ENOUGH SUPPLY" else why



static func queue_into(net: SupplyNet, team: int, out: Dictionary) -> void :
	for f in net.fobs:
		if not is_instance_valid(f) or f.team != team or f.digger_train_t < 0.0:
			continue
		out.count = int(out.count) + 1
		var c: = float(f.ammo_train_cycle())
		var p: = clampf(float(f.digger_train_t) / maxf(c, 0.1), 0.0, 1.0)
		if not bool(out.front) or p > float(out.progress) + 0.0001:
			out.front = true
			out.progress = p
			var live: = bool(net.is_live(f))
			out.running = live
			out.seconds = int(ceil(maxf(c - float(f.digger_train_t), 0.0)))
			out["rate"] = 1.0 / c if live and c > 0.0 else 0.0
