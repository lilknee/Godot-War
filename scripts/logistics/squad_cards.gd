class_name SquadCards
extends RefCounted

























































const UNIT_BASE: = 220

const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")

const CARDS: = ["rifles", "mg", "at", "recon", "engineers", "manpads", "mortar", "snipers", "atgm", "support", "sf"]
const N: = 11

const SF_CARD: = 10

const SUPPORT_CARD: = 9


const ATGM_CARD: = 8


const CYCLE_CAP: = 60.0


const DOOR_OUT: = 7.0

const MEN_TOOLS: = [CommandLayer.Tool.RIFLEMAN, CommandLayer.Tool.GUNNER, CommandLayer.Tool.MEDIC, 
	CommandLayer.Tool.MARKSMAN, CommandLayer.Tool.DRONE, CommandLayer.Tool.ROCKET, 
	CommandLayer.Tool.ENGINEER, CommandLayer.Tool.MORTAR, CommandLayer.Tool.ATGM, 
	CommandLayer.Tool.MANPADS, CommandLayer.Tool.RECON]


const CARRIER_OF: = {
	SoldierClass.Kind.RIFLEMAN: 0, SoldierClass.Kind.LMG: 1, SoldierClass.Kind.MARKSMAN: 0, 
	SoldierClass.Kind.SUPPORT: 1, SoldierClass.Kind.ROCKET: 2, SoldierClass.Kind.DRONE: 3, 
	SoldierClass.Kind.MORTAR: 6, SoldierClass.Kind.MORTAR_AMMO: 6, SoldierClass.Kind.ENGINEER: 4, 
	SoldierClass.Kind.MANPADS: 5, SoldierClass.Kind.ATGM: ATGM_CARD, SoldierClass.Kind.ATGM_AMMO: ATGM_CARD, 
	SoldierClass.Kind.SNIPER: 7, SoldierClass.Kind.SPOTTER: 7}

const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")
const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")


static var on: = not UserArgs.args.has("--oldrecruit")


static var spawned: Array = []






static func rts_on(game: Node) -> bool:
	if not on or game == null:
		return false
	var c = game.get("cfg")
	if c == null or int(c.get("mode")) != MatchConfig.Mode.RTS:
		return false
	return game.get("supply") != null


static func tool_of(i: int) -> int:
	if i == SF_CARD:
		return CommandLayer.Tool.SQ_SF
	if i == SUPPORT_CARD:
		return CommandLayer.Tool.SQ_SUPPORT
	return CommandLayer.Tool.SQ_ATGM if i == ATGM_CARD else CommandLayer.Tool.SQ_RIFLES + i



static func is_card(t: int) -> bool:
	return (t >= CommandLayer.Tool.SQ_RIFLES and t <= CommandLayer.Tool.SQ_SNIPERS)\
	or t == CommandLayer.Tool.SQ_ATGM or t == CommandLayer.Tool.SQ_SUPPORT or t == CommandLayer.Tool.SQ_SF



static func index_of_tool(t: int) -> int:
	if t == CommandLayer.Tool.SQ_ATGM:
		return ATGM_CARD
	if t == CommandLayer.Tool.SQ_SUPPORT:
		return SUPPORT_CARD
	if t == CommandLayer.Tool.SQ_SF:
		return SF_CARD
	return t - CommandLayer.Tool.SQ_RIFLES if is_card(t) else -1


static func unit_of(i: int) -> int:
	return UNIT_BASE + i


static func is_unit(unit: int) -> bool:
	return unit >= UNIT_BASE and unit < UNIT_BASE + N



static func index_of_unit(unit: int) -> int:
	return unit - UNIT_BASE if is_unit(unit) else -1


static func tool_of_unit(unit: int) -> int:
	var i: = index_of_unit(unit)
	return tool_of(i) if i >= 0 else -1



static func def(i: int) -> Dictionary:
	if i < 0 or i >= N:
		return {}
	var bk: = CampaignBook.i()
	var idx: = bk.unit_index(String(CARDS[i]))
	return bk.unit(idx) if idx >= 0 else {}



static func book_men(i: int) -> PackedInt32Array:
	return def(i).get("men_i", PackedInt32Array())



static func men_of(i: int) -> int:
	return book_men(i).size()



static func men_of_unit(unit: int) -> int:
	var i: = index_of_unit(unit)
	return men_of(i) if i >= 0 else 0




static func kind_count(unit: int, kind: int) -> int:
	var i: = index_of_unit(unit)
	if i < 0:
		return 0
	var n: = 0
	for k in book_men(i):
		if int(k) == kind:
			n += 1
	return n








static func kind_price(kind: int) -> int:
	var c: Array = CommandLayer.TOOL_COST
	var rifle: = int(c[CommandLayer.Tool.RIFLEMAN])
	match kind:
		SoldierClass.Kind.LMG:
			return int(c[CommandLayer.Tool.GUNNER])
		SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.SNIPER:
			return int(c[CommandLayer.Tool.MARKSMAN])
		SoldierClass.Kind.MEDIC:
			return int(c[CommandLayer.Tool.MEDIC])
		SoldierClass.Kind.ROCKET:
			return int(c[CommandLayer.Tool.ROCKET])
		SoldierClass.Kind.DRONE:
			return int(c[CommandLayer.Tool.DRONE])
		SoldierClass.Kind.MORTAR:
			return maxi(int(c[CommandLayer.Tool.MORTAR]) - rifle, rifle)
		SoldierClass.Kind.ENGINEER:
			return int(c[CommandLayer.Tool.ENGINEER])
		SoldierClass.Kind.MANPADS:
			return int(c[CommandLayer.Tool.MANPADS])
		SoldierClass.Kind.ATGM:
			return int(c[CommandLayer.Tool.ATGM]) / 2
		SoldierClass.Kind.MEDEVAC:
			return int(c[CommandLayer.Tool.MEDEVAC])
	return rifle



const HAND_PRICED: = ["rifles", "recon", "engineers", "manpads", "mortar", "snipers", "sf"]




static func book_price(i: int) -> int:




	if i >= 0 and i < CARDS.size() and HAND_PRICED.has(String(CARDS[i])):
		return int(CommandLayer.TOOL_COST[tool_of(i)])



	if i >= 0 and i < CARDS.size() and String(CARDS[i]) == "snipers":
		return int(CommandLayer.TOOL_COST[CommandLayer.Tool.RECON])

	if i == SF_CARD:
		return book_price(0) * SpecialForces.PRICE_K


	if i >= 0 and i < CARDS.size() and String(CARDS[i]) == "manpads":
		return roundi(float(CommandLayer.TOOL_COST[CommandLayer.Tool.MANPADS]) * 1.5 / 5.0) * 5


	if i == ATGM_CARD:
		return int(CommandLayer.TOOL_COST[CommandLayer.Tool.SQ_ATGM])
	var sum: = 0
	for k in book_men(i):
		sum += kind_price(int(k))


	if i == SUPPORT_CARD:
		return roundi(float(kind_price(SoldierClass.Kind.RIFLEMAN) * book_men(i).size()) * SupportSquad.PRICE_K / 5.0) * 5
	return roundi(float(sum) / 5.0) * 5




static func cycle_factor(unit: int) -> float:
	var i: = index_of_unit(unit)
	if i < 0:
		return 1.0
	var base: float = Facility.CYCLE[Facility.Kind.BARRACKS]
	var f: = minf(float(maxi(men_of(i), 1)), CYCLE_CAP / maxf(base, 0.01))


	if i == 0:
		f *= SkirmishBalance.rifle_build_k()
	return f






static func side_fields(f: int, kind: int) -> bool:
	match kind:
		SoldierClass.Kind.MANPADS:
			return bool(Faction.MANPADS[clampi(f, 0, Faction.MANPADS.size() - 1)])
		SoldierClass.Kind.ATGM, SoldierClass.Kind.ATGM_AMMO:
			return bool(ATGM_TEAM.enabled)
		SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER:
			return bool(RECON_TEAM.enabled)
	return true




static func card_for_side(t: int, f: int) -> bool:
	match t:
		CommandLayer.Tool.SQ_MANPADS:
			return side_fields(f, SoldierClass.Kind.MANPADS)
		CommandLayer.Tool.SQ_ATGM:
			return side_fields(f, SoldierClass.Kind.ATGM)
		CommandLayer.Tool.SQ_SNIPERS:
			return side_fields(f, SoldierClass.Kind.SNIPER)

		CommandLayer.Tool.SQ_SUPPORT:
			return SupportSquad.on

		CommandLayer.Tool.SQ_SF:
			return SpecialForces.on and f != Faction.Kind.REBELS
	return true






static func hides(t: int, game: Node, team: int) -> bool:
	var squads: = rts_on(game)
	if is_card(t):
		if not squads:
			return true

		if not has_roster(index_of_tool(t)):
			return true
		return not card_for_side(t, Game.faction_of(team))
	return squads and t in MEN_TOOLS

















static var empty_guard_on: bool = not UserArgs.args.has("--oldemptysquad")

static var refunded: Array = []
static var _empty_said: = {}




static func has_roster(i: int) -> bool:
	return not empty_guard_on or men_of(i) > 0



static func came_empty(net: Object, who: Object, unit: int) -> void :
	if not empty_guard_on or net == null or who == null or not is_instance_valid(who):
		return
	var lp = who.get("last_paid")
	var paid: Vector2 = lp if lp is Vector2 else Vector2(-1.0, -1.0)
	var lf = who.get("last_force")
	var force: int = int(lf) if lf != null and int(lf) >= 0 else -1
	var team: = int(who.get("team"))
	if paid.x > 0.0 and net.has_method(&"credit"):
		net.call(&"credit", team, paid.x, force)
	if paid.y > 0.0 and net.has_method(&"credit_men"):
		net.call(&"credit_men", team, paid.y)
	refunded.append({"team": team, "unit": unit, "supply": paid.x, "men": paid.y})
	var i: = index_of_unit(unit)
	if _empty_said.has(i):
		return
	_empty_said[i] = true
	push_error("SquadCards: the squad card '%s' was paid for and put nobody on the map (its roster reads %d men; they are read from Assets/Campaign/book/units.json). %d supply and %d men handed back." % [
		String(CARDS[i]) if i >= 0 and i < CARDS.size() else str(unit), men_of(i), int(maxf(paid.x, 0.0)), int(maxf(paid.y, 0.0))])





static func roster_for(game: Node, team: int, i: int) -> Array:
	var out: Array = []
	var f: = Game.faction_of(team)
	var net = game.get("supply") if game != null else null
	var teched: bool = net == null or not net.has_method(&"tech_open") or bool(net.tech_open(team))\
	or Defend.on
	var drones: = true
	var c = game.get("cfg") if game != null else null
	if c != null and c.get("drones") != null:
		drones = bool(c.get("drones"))
	for k in book_men(i):
		var kind: = int(k)
		if not side_fields(f, kind) or (kind == SoldierClass.Kind.DRONE and not drones)\
		or (kind == SoldierClass.Kind.MARKSMAN and not teched):
			kind = SoldierClass.Kind.RIFLEMAN
		out.append(kind)
	return out




static func men_line(game: Node, team: int, t: int) -> String:
	var i: = index_of_tool(t)
	if i < 0:
		return ""
	var men: = roster_for(game, team, i)
	if men.is_empty():
		return ""
	var order: Array = []
	var count: = {}
	for k in men:
		if not count.has(k):
			order.append(k)
		count[k] = int(count.get(k, 0)) + 1
	var parts: = PackedStringArray()
	parts.append("%d MEN" % men.size())
	for k in order:
		var tag: String = SoldierClass.TAG[int(k)] if int(k) >= 0 and int(k) < SoldierClass.TAG.size()\
		else "?"
		parts.append(("%d %s" % [int(count[k]), tag]) if int(count[k]) > 1 else tag)
	return " · ".join(parts)











static func made(game: Node, sq: Squad, tool: int, at: Vector3, rally: = Vector3.INF) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	var i: = index_of_tool(tool)
	sq.set_meta(&"card", i)

	if tool == CommandLayer.Tool.SQ_SUPPORT:
		SupportSquad.dress(sq)

	if tool == CommandLayer.Tool.SQ_SF:
		SpecialForces.mark(sq)
	spawned.append({"team": sq.team, "tool": tool, "men": sq.alive().size(), 
		"formed": false, "callsign": 0, "force": SupplyNet.squad_force(sq)})
	if tool == CommandLayer.Tool.SQ_SNIPERS:
		return
	var human: bool = game.human_team(sq.team) if game.has_method(&"human_team") else false
	if human:


		SquadBook.make_whole(game, sq)
	else:
		SquadBook._lead_by_rank(sq)

		preload("res://scripts/ai/squad_refill.gd").note(sq)
	var last: Dictionary = spawned[spawned.size() - 1]
	last["formed"] = sq.formed
	last["callsign"] = sq.callsign
	if not human:
		return
	var to: Vector3 = rally if rally != Vector3.INF else at + Vector3(0.0, 0.0, DOOR_OUT)
	sq.order_move(to, Vector3(0.0, 0.0, 1.0))




static func standing(game: Node, team: int) -> Dictionary:
	var out: = {}
	if game == null:
		return out
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != team or not sq.has_meta(&"card")\
		or (sq.alive() as Array).is_empty():
			continue
		var i: = int(sq.get_meta(&"card"))
		out[i] = int(out.get(i, 0)) + 1
	var net = game.get("supply")
	if net != null:
		for fac in net.facilities:
			if not is_instance_valid(fac) or fac.team != team or fac.kind != Facility.Kind.BARRACKS:
				continue
			for u in fac.queue:
				var i: = index_of_unit(int(u))
				if i >= 0:
					out[i] = int(out.get(i, 0)) + 1
	return out








static func unit_for(game: Node, trainer: int, unit: int) -> int:
	if trainer != Facility.Kind.BARRACKS or is_unit(unit) or not rts_on(game):
		return unit
	if CARRIER_OF.has(unit):
		return UNIT_BASE + int(CARRIER_OF[unit])
	return unit










static func squad_mix(mix: Array) -> Array:
	return [_w(mix, SoldierClass.Kind.RIFLEMAN) + _w(mix, SoldierClass.Kind.MEDIC)
			+ 0.5 * _w(mix, SoldierClass.Kind.MARKSMAN), 
		(0.5 if SoldierClass.old_rifle_squad else 1.0) * _w(mix, SoldierClass.Kind.LMG), 
		_w(mix, SoldierClass.Kind.ROCKET)]


static func _w(mix: Array, k: int) -> float:
	return float(mix[k]) if k >= 0 and k < mix.size() else 0.0











static func general_pick(cmd, team: int, mix: Array, budget: float, pool: = INF, quick: = false) -> int:
	if cmd == null or cmd.game == null:
		return -1
	var w: = squad_mix(mix)
	var allowed: Array = [false, false, false]
	var total: = 0.0
	for i in 3:
		allowed[i] = float(w[i]) > 0.0\
		and bool(cmd._unit_allowed(team, Facility.Kind.BARRACKS, UNIT_BASE + i))
		if allowed[i]:
			total += float(w[i])
	if total <= 0.0:
		return -1
	var have: = standing(cmd.game, team)
	var n: = 0.0
	for i in 3:
		n += float(have.get(i, 0))
	var best: = -1
	var best_gap: = - INF
	var best_men: = 1 << 20
	for i in 3:
		if not allowed[i]:
			continue
		var cost: float = cmd._unit_cost(Facility.Kind.BARRACKS, UNIT_BASE + i, team)
		if cost <= 0.0 or cost > budget or float(men_of(i)) > pool + 0.0001:
			continue
		var gap: float = float(w[i]) / total * (n + 1.0) - float(have.get(i, 0))
		if quick:
			var m: = men_of(i)
			if m < best_men or (m == best_men and gap > best_gap):
				best_men = m
				best_gap = gap
				best = i
		elif gap > best_gap:
			best_gap = gap
			best = i
	return UNIT_BASE + best if best >= 0 else -1
