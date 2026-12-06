class_name RtsSupport
extends RefCounted








const MOST: = 2
const BACKLOG: = 7
const BACKLOG_S: = 45.0


static var _since: = {}



static func answer(cmd, team: int, floor_supply: float, t: float) -> bool:
	if not SupportSquad.on or cmd == null:
		return false
	var game = cmd.game
	var net: SupplyNet = cmd.net
	if game == null or net == null or game.get("trench") == null or not SquadCards.rts_on(game):
		return false
	var unit: = SquadCards.unit_of(SquadCards.SUPPORT_CARD)
	if not bool(cmd._unit_allowed(team, Facility.Kind.BARRACKS, unit)):
		return false
	if owned(game, net, team) >= MOST:
		_since.erase(team)
		return false
	var open: = 0
	for c: Vector2i in game.trench.works:
		if int(game.trench.works[c].get("team", -1)) == team and not game.trench.works[c].has("owed"):
			open += 1
	if open < BACKLOG:
		_since.erase(team)
		return false
	if not _since.has(team):
		_since[team] = t
		return false
	if t - float(_since[team]) < BACKLOG_S:
		return false

	if DiggerWork.enabled and net.balance(team) >= net.unit_price(team, CommandLayer.Tool.EXCAVATOR) * RtsDigger.SECOND_RICH\
	+ floor_supply:
		return false
	var cost: float = cmd._unit_cost(Facility.Kind.BARRACKS, unit, team)
	if cost <= 0.0 or net.balance(team) < cost + floor_supply:
		return false
	_since.erase(team)
	return bool(cmd._order_unit(team, Facility.Kind.BARRACKS, unit, floor_supply))



static func owned(game, net, team: int) -> int:
	var n: = 0
	for sq in game.squads:
		if is_instance_valid(sq) and sq.team == team and sq.has_meta(&"support") and not sq.alive().is_empty():
			n += 1
	var unit: = SquadCards.unit_of(SquadCards.SUPPORT_CARD)
	for fac in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.BARRACKS:
			n += (fac.queue as Array).count(unit)
	return n
