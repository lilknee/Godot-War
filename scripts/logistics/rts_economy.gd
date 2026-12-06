class_name RtsEconomy
extends RefCounted
















































const RTS_RECON: = preload("res://scripts/logistics/rts_recon.gd")

const RTS_PROF: = preload("res://scripts/logistics/rts_prof.gd")

const RTS_TOS: = preload("res://scripts/logistics/rts_tos.gd")

const RTS_UGV: = preload("res://scripts/logistics/rts_ugv.gd")

const RTS_IED: = preload("res://scripts/logistics/rts_ied.gd")

const RTS_MINES: = preload("res://scripts/logistics/rts_mines.gd")

const RTS_SCUD: = preload("res://scripts/logistics/rts_scud.gd")

const UTILITY: = preload("res://scripts/vehicles/utility_vehicle.gd")

const EXP_GEN: = preload("res://scripts/logistics/exp_general.gd")


const RTS_SHAPE: = preload("res://scripts/logistics/rts_army_shape.gd")


const FRONT_PLAN: = preload("res://scripts/logistics/rts_front_plan.gd")
const FLAGS_FIRST: = preload("res://scripts/logistics/rts_flags_first.gd")

const RTS_CARDS: = preload("res://scripts/logistics/rts_cards.gd")

const RTS_SHED: = preload("res://scripts/logistics/rts_shed_site.gd")

const EXP_OPENING: = preload("res://scripts/logistics/exp_opening.gd")
const ORDERS_PER_PASS: = 3

const ALLOW_CAP: = 220.0









static var dead_pool_on: = not UserArgs.args.has("--olddeadpool")
const DEAD_RATE: = 1.5
const DEAD_FROM: = 480.0

var cmd: RtsCommander = null
var war: RtsWar = null
var net: SupplyNet = null
var game: Node = null


var _t0: = {}

var _allow: = {}

var saving: = {}

var bought: = {}


var _jar: = {}

var shape = RTS_SHAPE.new()

var sheds = RTS_SHED.new()
const MIDGAME_STAGE: = preload("res://scripts/modes/midgame_stage.gd")


func setup(w: RtsWar) -> void :
	war = w
	cmd = w.cmd
	net = w.net
	game = w.game
	shape.setup(self)
	sheds.setup(self)


func match_t(team: int) -> float:
	if not _t0.has(team):
		_t0[team] = cmd._now()

	return cmd._now() - float(_t0[team]) + MIDGAME_STAGE.gained_s


func _count(team: int, what: String) -> void :
	var b: Dictionary = bought.get(team, {})
	b[what] = int(b.get(what, 0)) + 1
	bought[team] = b






func envelopes(team: int) -> Dictionary:
	_accrue(team)
	var a: Dictionary = _allow.get(team, {})
	return {"army": 0.0, "ground": 0.0, "industry": 0.0, 
		"works": float(a.get("works", 0.0)), "tunnels": float(a.get("tunnels", 0.0))}


func took(team: int, k: String, amount: float) -> void :
	var a: Dictionary = _allow.get(team, {})
	if a.has(k):
		a[k] = maxf(float(a[k]) - amount, 0.0)


func _accrue(team: int) -> void :
	var now: = cmd._now()
	var a: Dictionary = _allow.get(team, {"works": 0.0, "tunnels": 0.0, "t": now})
	var dt: = maxf(now - float(a.t), 0.0)
	a.t = now
	var s: = RtsSettings.i()
	var inc: float = cmd.income_rate(team) * dt * maxf(s.ai_works_share, 0.0)

	var tun: = 0.0
	if Faction.can_tunnel(Game.faction_of(team)) and cmd.general(team).tunnel_share > 0.0:
		tun = clampf(0.45 * maxf(s.ai_reb_tunnels, 0.0), 0.0, 0.85)
	a.works = minf(float(a.works) + inc * (1.0 - tun), ALLOW_CAP)
	a.tunnels = minf(float(a.tunnels) + inc * tun, ALLOW_CAP)
	_allow[team] = a














static var rearm_hold_on: bool = not UserArgs.args.has("--oldrearmhold")
const REARM_HOLD_S: = 45.0

var _rearm_ask: = {}

var _aside: = {}



func spend(team: int, picture: Array, p: CommanderPersonality) -> String:
	var out: = _spend_pass(team, picture, p)
	_put_back(team)

	pass_said[team] = [int((pass_said.get(team, [0, ""]) as Array)[0]) + 1, out]
	return out



var pass_said: = {}




func _rearm_hold(team: int) -> String:
	var now: float = cmd._now()
	var asks: Dictionary = _rearm_ask.get(team, {})
	var seen: = {}
	var owners: = {}
	var whole: = ""
	var hot: = -1
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.heli == null or not v.heli.rearm_short:
			continue
		var id: = v.get_instance_id()
		var f: int = net.force_of(team, maxi(int(v.force), 0))
		var h: Helicopter = v.heli
		if net.balance(team, f) >= h.rearm_cost() and h.state == Helicopter.State.GROUNDED and h._at_pad():
			h._rearm_t = 0.0
			h._pay_rearm()
			if not h.rearm_short:
				continue
		seen[id] = true
		if not asks.has(id):
			asks[id] = now
		if now - float(asks[id]) > REARM_HOLD_S:
			continue
		if hot < 0:
			hot = 1 if war._home_threatened(team) else 0
		if hot == 1:
			continue
		if f < 0:
			whole = "the Hind's re-arm"
		else:
			owners[f] = true
	for id in asks.keys():
		if not seen.has(id):
			asks.erase(id)
	_rearm_ask[team] = asks
	if whole != "":
		return whole
	for f in owners:
		_set_aside(team, int(f))
	if not owners.is_empty():
		saving[team] = "the Hind's re-arm (its seat)"
	return ""



func _set_aside(team: int, f: int) -> void :
	var p: Array = net.purses_of(team)
	if f < 0 or f >= p.size():
		return
	var amt: float = maxf(float(p[f]), 0.0)
	if amt <= 0.0:
		return
	p[f] = 0.0
	net.supply[team] = net.supply[team] - amt
	var a: Array = _aside.get(team, [])
	a.append([f, amt])
	_aside[team] = a


func _put_back(team: int) -> void :
	var a: Array = _aside.get(team, [])
	if a.is_empty():
		return
	_aside.erase(team)
	var p: Array = net.purses_of(team)
	for e: Array in a:
		var f: = int(e[0])
		if f < p.size():
			p[f] = float(p[f]) + float(e[1])
		net.supply[team] = net.supply[team] + float(e[1])


func _spend_pass(team: int, picture: Array, p: CommanderPersonality) -> String:
	var s: = RtsSettings.i()
	var t: = match_t(team)
	_accrue(team)
	cmd._advance_stake(team)

	if cmd._replace_losses(team, p):
		return "men"

	if cmd.hq_home != null and cmd.hq_home.step(team):
		_count(team, "base")
		return "hq back"
	if cmd._open_first_base(team, picture, p):
		_count(team, "base")
		return "first base"
	if cmd._first_barracks(team, p):
		return "first barracks"
	if cmd._relink(team, picture, p):
		return "relink"
	if cmd._restore_lorry(team):
		return "lorry back"
	if cmd._answer_armour(team, p):
		return "rpg"


	if not EXP_GEN.skips_atgm(cmd, team) and RtsAtgm.answer(cmd, team):
		return "atgm"


	if cmd._answer_tank(team, p):
		return "tank"






	RTS_PROF.mark(&"spend.answers")
	var thrift: bool = cmd.brain != null
	if thrift and cmd._answer_air(team):
		return "anti-air"




	if thrift and ( not rearm_hold_on or net.forces_of(team) < 2):
		for v: Vehicle in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.team == team and v.heli != null\
			and v.heli.rearm_short:
				return _save(team, "the Hind's re-arm")


	if thrift and rearm_hold_on and net.forces_of(team) >= 2:
		var rh: = _rearm_hold(team)
		if rh != "":
			return _save(team, rh)
	var floor: float = maxf(s.ai_bank_floor, 0.0)

	if cmd.staking_party(team):
		floor += net.fob_price(team)
	var income: float = maxf(cmd.income_rate(team), 0.05)
	var did: = PackedStringArray()
	saving.erase(team)

	var hob: String = EXP_OPENING.barracks(self, team, p, floor, income)
	if hob.begins_with("save:"):
		return _save(team, hob.trim_prefix("save:"))
	if hob != "":
		did.append(hob)
	var men: int = cmd._men(team) - war.picket_men(team)


	if men < s.ai_min_men and not EXP_OPENING.holds_men(self, team, cmd._men(team)):
		if cmd._order_infantry(team, p, false, floor * 0.5):
			did.append("men")

	if s.ai_lorry_rush >= 0.5:
		var r: = _lorries(team, floor, income)
		if r == "save":
			return _save(team, "a lorry")
		if r != "":
			did.append(r)



	var ff: String = shape.full_first(team, p, floor, income, _jar.has(team))
	if ff.begins_with("save:"):
		return _save(team, ff.trim_prefix("save:"))
	if ff != "":
		_count(team, "unit")
		did.append(ff)







	var hull_held: float = shape.held(team)

	var shed_held: float = sheds.held(team)

	sheds.step(team)

	var dig_floor: float = floor + hull_held + shed_held
	if RtsDigger.pads_first and RtsDigger.owned(cmd.game, cmd.net, team) == 0 and RtsDigger.pads_wait(cmd, team):
		dig_floor = floor + shed_held
	if RtsDigger.answer(cmd, team, dig_floor, t):
		_count(team, "digger")
		did.append("digger")

	elif RtsSupport.answer(cmd, team, floor + hull_held + shed_held, t):
		_count(team, "support")
		did.append("support")

	if Ambulance.ai_answer(cmd, team, floor + hull_held + shed_held):
		_count(team, "ambulance")
		did.append("ambulance")
	var rb: = _bridge(team, floor, income)
	RTS_PROF.mark(&"spend.early")
	if rb.begins_with("save:"):
		return _save(team, rb.trim_prefix("save:"))
	if rb != "":
		did.append(rb)




	if net.fobs_owned(team) < 2:
		var r0: = _ground(team, picture, p, floor, income, 3.0)
		RTS_PROF.mark(&"spend.ground")
		if r0.begins_with("save:"):
			return _save(team, r0.trim_prefix("save:"))
		if r0 != "":
			did.append(r0)




	var all_men: int = cmd._men(team)

	if all_men < s.ai_core_men and not EXP_OPENING.holds_men(self, team, all_men):
		if cmd._order_infantry(team, p, false, floor):
			did.append("core")






	if cmd.book != null and all_men >= s.ai_core_men and not shape.applies(team):
		var rh: String = cmd.book.hulls_answer(team, p, floor, income)
		if rh == "save":
			return _save(team, "a hull")
		if rh != "":
			did.append(rh)




	if all_men >= s.ai_core_men:
		RTS_PROF.mark(&"spend.core")
		var rf: = _forward_barracks(team, p, floor)
		RTS_PROF.mark(&"spend.fwd_shed")
		if rf != "":
			did.append(rf)

	if all_men >= s.ai_core_men:
		var r2: = _tech(team, p, t, floor, income)
		RTS_PROF.mark(&"spend.tech")
		if r2.begins_with("save:"):
			return _save(team, r2.trim_prefix("save:"))
		if r2.begins_with("hold:"):
			floor += _fill_jar(team, r2.trim_prefix("hold:"), income, _due_cost)
			saving[team] = r2.trim_prefix("hold:")
		else:
			_jar.erase(team)
			if r2 != "":
				did.append(r2)


	if thrift:
		var rg: = _gunship(team, floor, income)
		if rg == "save":
			return _save(team, "the Hind")
		if rg != "":
			did.append(rg)

	RTS_PROF.mark(&"spend.mid")
	var r3: = _ground(team, picture, p, floor, income)
	RTS_PROF.mark(&"spend.ground")
	if r3.begins_with("save:"):
		return _save(team, r3.trim_prefix("save:"))
	if r3 != "":
		did.append(r3)

	if s.ai_lorry_rush < 0.5:
		var r4: = _lorries(team, floor, income)
		if r4 != "" and r4 != "save":
			did.append(r4)



	var army_hold: = floor
	if net.fobs_owned(team) < 2 and not cmd.staking_party(team):
		army_hold += net.fob_price(team)
	RTS_PROF.mark(&"spend.lorries")


	if RTS_CARDS.tent_first(self, team, p, army_hold):
		_count(team, "medic tent")
		did.append("medic tent")



	var sh: Dictionary = shape.step(team, p, army_hold, income, _jar.has(team))
	if String(sh.did) != "":
		_count(team, "unit")
		did.append(String(sh.did))
	var hull_jar: float = float(sh.hold)


	var n: = 0 if EXP_OPENING.holds_men(self, team, cmd._men(team)) else _army(team, p, army_hold, hull_jar)
	RTS_PROF.mark(&"spend.army")
	if n > 0:
		did.append("units")
	army_hold += hull_jar
	floor += hull_jar


	if RTS_RECON.answer(cmd, team, army_hold):
		did.append("recon")



	if RTS_TOS.answer(cmd, team, army_hold):
		did.append("tos")


	if RTS_UGV.answer(cmd, team, army_hold):
		did.append("land drone")



	if RTS_IED.answer(cmd, team, army_hold):
		did.append("ied")


	if RTS_MINES.answer(cmd, team, army_hold):
		did.append("mine")


	if RTS_SCUD.answer(cmd, team, army_hold):
		did.append("scud")


	if RtsSpecialForces.answer(cmd, team, army_hold):
		did.append("special forces")



	if not EXP_GEN.skips_utility(team) and UTILITY.answer(cmd, team, army_hold):
		did.append("utility")

	if String(saving.get(team, "")) == "a tank":
		did.append("saving for a tank")
		return " ".join(did)

	var r5: = _extras(team, p, floor)
	if r5 != "":
		did.append(r5)
	return " ".join(did) if not did.is_empty() else "saving"









func _fill_jar(team: int, what: String, income: float, cost: float) -> float:
	var now: = cmd._now()

	what = RTS_SHED.jar_key(what)
	var j: Dictionary = _jar.get(team, {})
	if String(j.get("what", "")) != what:
		j = {"what": what, "v": 0.0, "t": now}
	var dt: = clampf(now - float(j.t), 0.0, 30.0)
	j.t = now
	j.v = minf(float(j.v) + income * dt * clampf(RtsSettings.i().ai_tech_share, 0.0, 1.0), 
		cost)
	_jar[team] = j
	return float(j.v)



var _due_cost: = 0.0


func _save(team: int, what: String) -> String:
	saving[team] = what
	return "saving for %s" % what




func _within(team: int, cost: float, floor: float, income: float, mul: = 1.0) -> bool:
	var short: = cost + floor - net.balance(team)
	if short <= 0.0:
		return true
	return short / income <= RtsSettings.i().ai_save_horizon * mul


func _lorries(team: int, floor: float, income: float) -> String:
	var bought_n: = 0





	var own_lost: bool = RtsOpponent.guard_on() and net.lorries_lost(team) > 0
	for i in 2:
		var tb: = net.truck_base(team)
		if tb == null or cmd.road_hot(team, tb):
			break
		var cost: float = RtsSettings.i().truck_cost
		if net.balance(team) < cost + floor:
			if bought_n == 0 and _within(team, cost, floor, income, 
					3.0 if own_lost and net.own_lorry_lost(tb) else 1.0):
				return "save"
			break
		if not net.buy_truck(team, tb):
			break
		bought_n += 1
		_count(team, "lorry")
	return "lorry" if bought_n > 0 else ""




func _tech(team: int, p: CommanderPersonality, t: float, floor: float, income: float) -> String:
	var s: = RtsSettings.i()
	if net.facility_count(team, Facility.Kind.BARRACKS) == 0:
		return ""

	if cmd._by_radar(team):
		if net.radar_of(team) == null and RtsCommander.ai_radar:
			var rc: float = RtsSettings.cost(CommandLayer.Tool.RADAR)

			if _due(t, s.ai_factory_by, rc, income) or shape.wants_factory(team):
				if net.balance(team) >= rc + floor:
					if cmd._order_radar(team, floor):
						_count(team, "radar")
						return "radar truck"
				else:
					_due_cost = rc
					return "hold:the radar truck"
		return ""
	var kinds: = [[Facility.Kind.FACTORY, s.ai_factory_by], 
		[Facility.Kind.RESEARCH, s.ai_research_by], 
		[Facility.Kind.HELIPAD, s.ai_helipad_by]]
	for kv in kinds:
		var kind: int = int(kv[0])
		var by: float = float(kv[1])
		if not cmd._may_build(team, kind):
			continue
		if (net.facility_count(team, kind) > 0 and not (kind == Facility.Kind.HELIPAD
				and _second_pad(team, p))) or cmd._staking(team, kind):
			continue

		if kind != Facility.Kind.FACTORY\
		and net.facility_count(team, Facility.Kind.FACTORY) == 0\
		and not cmd._staking(team, Facility.Kind.FACTORY):
			return ""
		if kind == Facility.Kind.RESEARCH and not war._tanks_behind_research(team):
			continue


		if kind == Facility.Kind.HELIPAD and not net.tech_open(team):
			continue
		if kind == Facility.Kind.HELIPAD and ( not p.wants_helipad
				or not Faction.fields_role(Game.faction_of(team), Vehicle.Kind.HIND)):
			continue









		var air: bool = kind == Facility.Kind.HELIPAD and cmd.brain != null\
		and net.facility_count(team, Facility.Kind.HELIPAD) == 0 and cmd.brain.air_answer(team)
		if kind == Facility.Kind.HELIPAD and not air and RtsOpponent.guard_on()\
		and cmd.brain != null and cmd.brain.supply_pressure(team):
			continue
		var cost: float = float(Facility.cost(kind))
		if air:
			by = minf(by, t)


		if kind == Facility.Kind.FACTORY and shape.wants_factory(team):
			by = minf(by, t)
		var due_now: = _due(t, by, cost, income)

		if kind == Facility.Kind.FACTORY:
			due_now = sheds.factory_due(team, due_now)
		if not due_now:
			return ""




		if kind == Facility.Kind.FACTORY and _forward_dig(team):
			_due_cost = cost
			return "hold:the factory (for the forward base)"
		if net.balance(team) >= cost + floor:
			if cmd._place_facility(team, kind, p):
				_count(team, String(Facility.KIND_NAME[kind]).to_lower())
				return String(Facility.KIND_NAME[kind]).to_lower()
			return ""





		_due_cost = cost
		return "hold:the %s%s" % [String(Facility.KIND_NAME[kind]).to_lower(), 
			" (their armour)" if air else ""]
	return ""



static func _due(t: float, by: float, cost: float, income: float) -> bool:
	return t >= by - cost / maxf(income, 0.05)


func _ground(team: int, picture: Array, p: CommanderPersonality, floor: float, 
		income: float, horizon: = 1.0) -> String:
	var s: = RtsSettings.i()

	FRONT_PLAN.give_up_stalled(cmd, team)
	if cmd.staking_party(team) or cmd._unbuilt(team) > 0:
		return ""
	if FLAGS_FIRST.hold_stake(cmd, team):
		return ""
	if pool_dead(team) and net.fobs_owned(team) >= 2:
		return ""
	if cmd.at_ceiling(team, p):
		return ""
	var target: int = maxi(int(round(float(cmd.ceiling(team, p)) * s.ai_base_target)), 1)
	if net.fobs_owned(team) >= target:
		return ""
	if cmd._now() - float(cmd._last_expand.get(team, -9999.0)) < s.ai_expand_gap:
		return ""
	if cmd._now() - float(cmd._expand_blocked.get(team, -9999.0)) < RtsCommander.EXPAND_RETRY:
		return ""

	if FRONT_PLAN.full(cmd, team):
		return ""

	if FRONT_PLAN.waits(cmd, team):
		return ""
	var price: float = net.fob_price(team)
	if net.balance(team) < price + floor:
		if _within(team, price, floor, income, horizon):
			return "save:the next base"
		return ""
	var site: Dictionary = cmd._best_site(team, picture, p, true)
	if not site.has("at"):
		cmd._expand_blocked[team] = cmd._now()
		FRONT_PLAN.note_refused(cmd, team)
		return ""
	cmd._start_base(team, site.at)
	_count(team, "base")
	return "expand"





func _army(team: int, p: CommanderPersonality, floor: float, jar: = 0.0) -> int:
	var s: = RtsSettings.i()
	var n: = 0
	var force: RtsForce = war.force
	var pool_full: bool = SupplyNet.manpower_enabled()\
	and net.men(team) >= net.men_max(team) * s.ai_pool_spend
	var hold: = floor + jar

	var men_jar: float = 0.0 if shape.free_men(team) else jar
	var men_hold: = floor + men_jar
	while n < ORDERS_PER_PASS:
		var ok: = false

		var fb: Dictionary = force.next_buy(team, p) if force != null else {}





		if fb.has("trainer") and int(fb.trainer) == Facility.Kind.FACTORY\
		and int(fb.unit) != Vehicle.Kind.TANK and cmd.tank_short(team) > 0\
		and cmd.tank_in_reach(team, hold):
			fb = {}

		if fb.has("trainer") and int(fb.trainer) == Facility.Kind.BARRACKS and not shape.infantry_ok(team):
			fb = {}
		if fb.has("trainer") and net.has_force_room(team, float(fb.get("weight", 1.0)))\
		and war._men_ok(team, int(fb.trainer), int(fb.unit)):
			ok = cmd._order_unit(team, int(fb.trainer), int(fb.unit), 
				men_hold if int(fb.trainer) == Facility.Kind.BARRACKS else hold)

		if not ok and armour_short(team):
			ok = cmd._order_armour(team, p, hold, cmd.armour_short(team))




			if not ok and _tank_due(team, hold):
				saving[team] = "a tank"
				break
		if not ok:
			var want: Dictionary = cmd._specialist_want(team, p)
			if not want.is_empty() and war._men_ok(team, int(want.trainer), int(want.unit)):

				var spec_hold: float = RTS_CARDS.spec_hold(self, team, want, men_hold, hold, floor)
				ok = cmd._order_unit(team, int(want.trainer), int(want.unit), spec_hold)
				if ok and spec_hold < (men_hold if int(want.trainer) == Facility.Kind.BARRACKS else hold) - 0.01:
					RTS_CARDS.spec_bought(self, team)

		if not ok and net.has_force_room(team, 1.0) and war._infantry_ok(team) and shape.infantry_ok(team):

			ok = cmd._order_infantry(team, p, false, floor * (0.5 if pool_full else 1.0) + men_jar, shape.men_room(team))
		if not ok:
			break
		n += 1
		_count(team, "unit")
	return n





func _tank_due(team: int, hold: float) -> bool:
	if not RtsCommander.tank_want_on or cmd.tank_short(team) <= 0\
	or not cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK):
		return false


	if cmd.brain != null and cmd.brain.air_answer(team)\
	and (net.facility_count(team, Facility.Kind.HELIPAD) == 0
			or not net.hinds_over_pads(team)):
		return false
	var crew: int = SupplyNet.men_for(Facility.Kind.FACTORY, 
		Vehicle.team_kind(Vehicle.Kind.TANK, team))
	var cost: float = cmd.tank_cost(team)
	if cost <= 0.0 or not net.has_men(team, crew) or net.balance(team) >= cost + hold:
		return false
	return _within(team, cost, hold, maxf(cmd.income_rate(team), 0.05))



func armour_short(team: int) -> bool:
	if net.producer(team, Facility.Kind.FACTORY) == null\
	and not (cmd._by_radar(team) and net.radar_of(team) != null):
		return false


	if cmd.tank_short(team) > 0:
		return true
	var hulls: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and not v.is_logistics():
			hulls += 1
	var men: int = cmd._men(team)
	var h: float = float(hulls * RtsForce.HULL_MEN)
	var share: float = h / maxf(h + float(men), 1.0)
	return share < cmd.brain.armour_share(team)








func _bridge(team: int, floor: float, income: float) -> String:
	var s: = RtsSettings.i()
	if s.ai_bridge_tanks <= 0 or not DocksVisual.enabled() or not BridgeLayer.auto_on:
		return ""
	if not Faction.fields(Game.faction_of(team), Vehicle.Kind.BRIDGE):
		return ""
	if net.water_cut_bases(team).is_empty():
		return ""
	if cmd.bridge_tanks(team) >= s.ai_bridge_tanks:
		return ""
	if net.facility_count(team, Facility.Kind.DOCKS) <= 0:
		if cmd._staking(team, Facility.Kind.DOCKS):
			return ""
		var dc: = float(Facility.cost(Facility.Kind.DOCKS))
		if net.balance(team) < dc + floor:
			return "save:a docks" if _within(team, dc, floor, income) else ""
		var at: Vector3 = cmd._docks_site(team)
		if at != Vector3.INF and net.build_facility(at, team, Facility.Kind.DOCKS) != null:
			_count(team, "docks")
			return "docks"
		return ""
	var cost: float = cmd._unit_cost(Facility.Kind.FACTORY, Vehicle.Kind.BRIDGE, team)
	if net.balance(team) < cost + floor:
		return "save:a bridge tank" if _within(team, cost, floor, income) else ""
	if cmd._order_unit(team, Facility.Kind.FACTORY, Vehicle.Kind.BRIDGE, floor):
		_count(team, "bridge tank")
		return "bridge tank"
	return ""







func _second_pad(team: int, p: CommanderPersonality) -> bool:
	if net.facility_count(team, Facility.Kind.HELIPAD) != 1 or cmd.air == null:
		return false
	if p.plan_air < 1.0 or not cmd.air.separate_lift(team):
		return false
	return cmd.air.gunships(team) > 0 and cmd.air.lifters(team) == 0






func _gunship(team: int, floor: float, income: float) -> String:
	if net.facility_count(team, Facility.Kind.HELIPAD) == 0 or net.hinds_over_pads(team):
		return ""

	if shape.takes_gunship(team):
		return ""
	var unit: int = cmd.pad_aircraft(team)
	if not cmd._can_produce(team, Facility.Kind.HELIPAD, unit):
		return ""
	var cost: float = cmd._unit_cost(Facility.Kind.HELIPAD, unit, team)
	if net.balance(team) < cost + floor:
		return "save" if _within(team, cost, floor, income) else ""
	if not net.has_men(team, SupplyNet.men_for(Facility.Kind.HELIPAD, unit)):
		return ""
	if cmd._order_unit(team, Facility.Kind.HELIPAD, unit, floor):
		var said: = "hind" if unit == Vehicle.Kind.HIND else String(Vehicle.KIND_NAME[unit]).to_lower()
		_count(team, said)
		return said
	return ""










func _forward_barracks(team: int, p: CommanderPersonality, floor: float) -> String:
	if not RtsCommander.sheds_forward or RtsSettings.i().ai_forward_sheds <= 0.0:
		return ""
	if net.facility_count(team, Facility.Kind.BARRACKS) == 0:
		return ""
	if pool_dead(team):
		return ""
	var work: = _working(team, Facility.Kind.BARRACKS)
	if work.size() >= maxi(RtsSettings.i().ai_barracks_max, 1)\
	or cmd._staking(team, Facility.Kind.BARRACKS)\
	or cmd._now() < float(_hub_retry.get(team, -1.0)):
		return ""
	var hub: = cmd.forward_hub(team)
	if hub == null:
		return ""
	var at: = cmd._hub_proj(team, hub.global_position)
	for f: Facility in work:
		if (at - cmd._hub_proj(team, f.global_position)) * _run(team)\
		< RtsSettings.i().ai_forward_gain:
			return ""
	if net.balance(team) < float(Facility.cost(Facility.Kind.BARRACKS)) + floor + p.reserve:
		return ""
	if not cmd._place_facility(team, Facility.Kind.BARRACKS, p, hub):
		_hub_retry[team] = cmd._now() + HUB_RETRY
		return ""
	_count(team, "forward barracks")
	return "forward barracks"



const HUB_RETRY: = 60.0


const TENT_WAIT: = 120.0

var _hub_retry: = {}
var _two_bases: = {}





func _working(team: int, kind: int) -> Array:
	var out: Array = []
	for f: Facility in net.facilities:
		if is_instance_valid(f) and f.team == team and f.kind == kind and f.built\
		and f.hp > 0.0 and f.supplied():
			out.append(f)
	return out





func _tent_behind(team: int) -> bool:
	if not RtsCommander.sheds_forward or RtsSettings.i().ai_forward_sheds <= 0.0:
		return false
	var tents: = _working(team, Facility.Kind.MEDIC_TENT)
	if tents.is_empty() or tents.size() >= 2 or not _hub_ahead(team)\
	or cmd._now() < float(_hub_retry.get(team, -1.0)):
		return false
	var hub: = cmd.forward_hub(team)
	if hub == null:
		return false
	for f: Facility in tents:
		if f.global_position.distance_to(hub.global_position) < MedicTent.EVAC_RANGE * 0.8:
			return false
	return true



func _hub_ahead(team: int) -> bool:
	var hub: = cmd.forward_hub(team)
	if hub == null:
		return false
	var at: = cmd._hub_proj(team, hub.global_position)
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0 and f != hub\
		and cmd._hub_proj(team, f.global_position) < at - 0.05:
			return true
	return false









func _hub_forward(team: int) -> bool:
	if not RtsCommander.sheds_forward or RtsSettings.i().ai_forward_sheds <= 0.0:
		return true
	if _hub_ahead(team):
		return true
	if cmd._bases(team) < 2:
		_two_bases.erase(team)
		return false
	if not _two_bases.has(team):
		_two_bases[team] = cmd._now()
	return cmd._now() - float(_two_bases[team]) >= TENT_WAIT and not cmd._hub_rival.has(team)





const FACTORY_WAIT: = 150.0
var _dig_since: = {}


func _forward_dig(team: int) -> bool:
	if not RtsCommander.sheds_forward or RtsSettings.i().ai_forward_sheds <= 0.0:
		return false


	var hub: = cmd.forward_hub(team)
	if hub == null:
		return false
	var ahead: = cmd._hub_proj(team, hub.global_position)
	var digging: = false
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or f.hp <= 0.0 or f == hub\
		or cmd._hub_proj(team, f.global_position) <= ahead + 0.05:
			continue
		if not f.built or (net.is_live(f) and not cmd.base_contested(team, f)):
			digging = true
			break
	if not digging:
		_dig_since.erase(team)
		return false
	if not _dig_since.has(team):
		_dig_since[team] = cmd._now()
	return cmd._now() - float(_dig_since[team]) < FACTORY_WAIT



func _run(team: int) -> float:
	var d: = cmd._enemy_ground(team) - cmd._gate_of(team)
	d.y = 0.0
	return d.length()


func _extras(team: int, p: CommanderPersonality, floor: float) -> String:
	var s: = RtsSettings.i()

	if pool_dead(team):
		return ""

	if net.balance(team) >= RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK) + floor:
		if cmd._order_ammo_truck(team):
			_count(team, "ammo truck")
			return "ammo truck"



	var fwd_tents: = RtsCommander.sheds_forward and s.ai_forward_sheds > 0.0
	var no_tent: bool = _working(team, Facility.Kind.MEDIC_TENT).is_empty() if fwd_tents\
	else net.facility_count(team, Facility.Kind.MEDIC_TENT) == 0
	var second: = not no_tent and _tent_behind(team)
	if MedicTent.enabled() and p.medic_tent_at_bases > 0\
	and ((no_tent and _hub_forward(team)) or second)\
	and not cmd._staking(team, Facility.Kind.MEDIC_TENT)\
	and cmd._bases(team) >= 2\
	and net.balance(team) >= float(Facility.cost(Facility.Kind.MEDIC_TENT)) + floor:
		if cmd._place_facility(team, Facility.Kind.MEDIC_TENT, p, 
				cmd.forward_hub(team) if second else null):
			_count(team, "medic tent")
			return "medic tent"
		if second:
			_hub_retry[team] = cmd._now() + HUB_RETRY



	var nk = cmd.nuke_ai
	if nk != null and nk.silo_wanted(team, match_t(team))\
	and not cmd._staking(team, Facility.Kind.SILO):
		if cmd._place_facility(team, Facility.Kind.SILO, p):
			_count(team, "missile silo")
			return "missile silo"




	return ""





func units_bought(team: int) -> int:
	return int((bought.get(team, {}) as Dictionary).get("unit", 0))



func pool_dead(team: int) -> bool:
	if not dead_pool_on or not SupplyNet.manpower_enabled() or net == null:
		return false
	if match_t(team) < DEAD_FROM:
		return false
	return net.men(team) < 1.0 and net.men_rate(team) <= DEAD_RATE


func summary(team: int) -> String:
	var b: Dictionary = bought.get(team, {})
	var parts: = PackedStringArray()
	for k in b:
		parts.append("%s %d" % [k, int(b[k])])
	var sv: = String(saving.get(team, ""))
	var j: Dictionary = _jar.get(team, {})
	var jar: = (" jar %d" % roundi(float(j.v))) if not j.is_empty() else ""


	var tw: int = cmd.tank_want(team) if cmd != null else 0
	var tk: = ""
	if tw > 0:
		tk = " | tanks %d/%d keep %d" % [tw - cmd.tank_short(team), tw, 
			war._crew_reserve(team) if war != null else 0]

	var crates: = ""
	if cmd != null:
		var tb: Array = cmd.thin_bases(team, cmd.general(team))
		if int(tb[1]) > 0:
			crates = " | crates thin %d/%d" % [int(tb[0]), int(tb[1])]
	return "eco[%s%s%s%s%s%s]%s" % [" ".join(parts), (" | saving for " + sv) if sv != "" else "", 
		jar, tk, crates, (" | pool dead" if pool_dead(team) else "") + sheds.summary(team), shape.summary(team)]
