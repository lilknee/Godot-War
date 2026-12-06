class_name RtsDigger
extends RefCounted













const BACKLOG: = 7
const BACKLOG_S: = 45.0
const MEN_FIRST: = 8

const SECOND_RICH: = 2.2

const FIRST_RICH: = 4.0


static var _since: = {}









static var pads_first: bool = not UserArgs.args.has("--olddiggerjar")



static func pads_wait(cmd, team: int) -> bool:
	var net = cmd.net
	if net == null:
		return false
	for f in net.fobs:
		if is_instance_valid(f) and f.team == team and not f.built and f.hp > 0.0 and not f.post:
			return true
	for fac in net.facilities:
		if is_instance_valid(fac) and fac.team == team and not fac.built:
			return true
	return false



static func answer(cmd, team: int, floor_supply: float, t: float) -> bool:
	if not DiggerWork.enabled:
		return false
	var want: = RtsSettings.i().ai_diggers
	if want <= 0:
		return false
	var net: SupplyNet = cmd.net
	var game = cmd.game
	var have: = owned(game, net, team)
	var price: = net.unit_price(team, CommandLayer.Tool.EXCAVATOR)
	if have >= want:
		_since.erase(team)
		return false
	if cmd._men(team) < MEN_FIRST or not net.has_men(team, SupplyNet.men_for_tool(CommandLayer.Tool.EXCAVATOR)):
		return false
	if have == 0:
		_since.erase(team)






		var rich: float = 1.0 if pads_first and pads_wait(cmd, team) else FIRST_RICH
		if net.producer(team, Facility.Kind.FACTORY) == null and net.balance(team) < price * rich + floor_supply:
			return false
		return _buy(cmd, net, team, floor_supply)

	var open: = 0
	if game.trench != null:
		for c: Vector2i in game.trench.works:
			if int(game.trench.works[c].get("team", -1)) == team and DiggerWork.takes_kind(game.trench, c):
				open += 1
	if open < BACKLOG:
		_since.erase(team)
		return false
	if not _since.has(team):
		_since[team] = t
		return false
	if t - float(_since[team]) < BACKLOG_S:
		return false
	if net.balance(team) < price * SECOND_RICH + floor_supply:
		return false
	return _buy(cmd, net, team, floor_supply)



static func owned(game, net: SupplyNet, team: int) -> int:
	var n: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.is_digger():
			n += 1
	for f in net.fobs:
		if is_instance_valid(f) and f.team == team and f.digger_train_t >= 0.0:
			n += 1
	for fac in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			n += fac.queue.count(Vehicle.Kind.EXCAVATOR)
	return n


static func _buy(cmd, net: SupplyNet, team: int, floor_supply: float) -> bool:
	if net.producer(team, Facility.Kind.FACTORY) != null:
		return cmd._order_unit(team, Facility.Kind.FACTORY, Vehicle.Kind.EXCAVATOR, floor_supply)
	if net.balance(team) < net.unit_price(team, CommandLayer.Tool.EXCAVATOR) + floor_supply:
		return false
	return DiggerBook.buy(net, team, net.ammo_truck_base(team)) != null
