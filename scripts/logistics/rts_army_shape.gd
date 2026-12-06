class_name RtsArmyShape
extends RefCounted
































































static var on: bool = not UserArgs.args.has("--oldarmyshape")





static var free_men_on: bool = not UserArgs.args.has("--oldfreemen")





static var gunship_fund_on: bool = not UserArgs.args.has("--oldgunshipfund")
const AIR_GROUND_HULLS: = 3

const INFANTRY_FREE_K: = 2.5
const INFANTRY_HULL_K: = 3.0

const CREW_OVER: = 3

const TEAM_MEN: = 3

const LINE_A_BATTERY: = 2
const INFANTRY_MODE: = preload("res://scripts/modes/infantry_mode.gd")

const RTS_STRIKE: = preload("res://scripts/logistics/rts_strike_plan.gd")

const EXP_V2: = preload("res://scripts/logistics/exp_v2.gd")

const ARMOUR_PUSH: = preload("res://scripts/logistics/armour_push.gd")


var eco = null
var cmd: RtsCommander = null
var war: RtsWar = null
var net: SupplyNet = null
var game: Node = null


var _jar: = {}

var bought: = {}

var _last_air: = {}


func setup(e) -> void :
	eco = e
	cmd = e.cmd
	war = e.war
	net = e.net
	game = e.game



func applies(_team: int) -> bool:
	if not on or cmd == null or net == null or game == null:
		return false
	if net.has_method(&"campaign_rules") and bool(net.campaign_rules()):
		return false
	return SkirmishBalance.on



func seats(team: int) -> int:
	return maxi(int(net.forces_of(team)), 1) if net != null else 1




func men_per_hull(team: int) -> float:
	var s: = RtsSettings.i()
	var m: float = maxf(s.ai_men_per_hull, 0.0)
	if cmd != null and cmd.brain != null:
		var d: Dictionary = cmd.brain.doctrine(team)
		m /= maxf(1.0 + 0.3 * (float(d.get("armour", 1.0)) - 1.0) + 0.1 * (float(d.get("tech", 1.0)) - 1.0), 0.5)
	if INFANTRY_MODE.on:
		m *= INFANTRY_HULL_K

	return m * _men_share(team)



func men_free(team: int) -> float:
	var f: float = maxf(float(RtsSettings.i().ai_men_free), 0.0) * float(seats(team))
	if INFANTRY_MODE.on:
		f *= INFANTRY_FREE_K

	return f * maxf(_men_share(team), 1.0)



func _men_share(team: int) -> float:
	return maxf(float(Faction.manpower(Game.faction_of(team)).z), 0.1)




func hulls(team: int) -> int:
	var n: int = cmd._hulls(team)
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			for k: int in fac.queue:
				if _fighting(k):
					n += 1
	if cmd._by_radar(team):
		n += int(net.pending_calls(team))
	return n



static func _fighting(k: int) -> bool:
	if k == SupplyNet.MECH_UNIT:
		return true
	return k >= 0 and k < Vehicle.ROLE.size() and not (k in [Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, 
		Vehicle.Kind.RADAR, Vehicle.Kind.BRIDGE, Vehicle.Kind.EXCAVATOR])



func men(team: int) -> int:
	var n: int = cmd._men(team)
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.BARRACKS:
			for k: int in fac.queue:
				n += maxi(SupplyNet.men_for(Facility.Kind.BARRACKS, k), 0)
	return n



func men_allowed(team: int) -> int:
	return int(round(men_free(team) + men_per_hull(team) * float(hulls(team))))






func infantry_ok(team: int) -> bool:
	if not applies(team):
		return true
	if men_room(team) < TEAM_MEN:
		return false
	var crew: = crew_kept(team)
	return crew <= 0 or not SupplyNet.manpower_enabled() or net.has_men(team, crew + CREW_OVER)





func men_room(team: int) -> int:
	if not applies(team):
		return 1 << 20
	return maxi(men_allowed(team) - men(team), 0)



func crew_kept(team: int) -> int:
	var j: Dictionary = _jar.get(team, {})
	if j.is_empty() or not applies(team):
		return 0
	return maxi(SupplyNet.men_for(int(j.get("trainer", Facility.Kind.FACTORY)), int(j.get("kind", -1))), 0)





func free_men(team: int) -> bool:
	return free_men_on and applies(team) and seats(team) >= 2 and float(men(team)) < men_free(team)




func takes_gunship(team: int) -> bool:
	return gunship_fund_on and applies(team) and seats(team) >= 2



func ground_hulls(team: int) -> int:
	return _count_roles(team, [RtsEstimator.Role.TANK, RtsEstimator.Role.IFV, RtsEstimator.Role.TECH, 
		RtsEstimator.Role.ARTY])




func _air_due(team: int) -> bool:
	if not takes_gunship(team) or bool(_last_air.get(team, false)):
		return false
	if net.facility_count(team, Facility.Kind.HELIPAD) <= 0 or net.hinds_over_pads(team):
		return false
	if ground_hulls(team) < AIR_GROUND_HULLS:
		return false
	return cmd._can_produce(team, Facility.Kind.HELIPAD, cmd.pad_aircraft(team))




func can(team: int) -> bool:
	if INFANTRY_MODE.on:
		return false
	var by_radar: bool = cmd._by_radar(team)
	if net.producer(team, Facility.Kind.FACTORY) == null and not (by_radar and net.radar_of(team) != null):
		return false
	if not net.has_force_room(team, RtsSettings.i().hull_cap_weight):
		return false
	var want: = int(floor(float(cmd._bases(team)) * RtsCommander.HULLS_PER_BASE))
	return hulls(team) < want or cmd.tank_short(team) > 0



func owes(team: int) -> bool:
	if not applies(team) or not can(team):
		return false
	return float(men(team)) > men_per_hull(team) * float(hulls(team))



func role_hull(team: int, role: int) -> int:
	if role < 0:
		return -1

	if role == ARMOUR_PUSH.ROLE_TOS:
		return Vehicle.Kind.TOS
	var ap_ifv: int = ARMOUR_PUSH.ifv_for(team, role)
	if ap_ifv >= 0:
		return ap_ifv
	var of_role: = 0
	if role < Vehicle.ROLE.size():
		for v: Vehicle in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.team == team and Vehicle.ROLE[v.kind] == Vehicle.ROLE[role]:
				of_role += 1
		if Vehicle.ROLE[role] == Vehicle.Kind.APC and game.has_method(&"carrier_turn"):
			of_role = int(game.carrier_turn(team))
	return int(game.rts_hull_kind(role, team, of_role, true)) if game.has_method(&"rts_hull_kind") else role



func _aim(team: int, p: CommanderPersonality) -> int:


	if RTS_STRIKE.on and cmd.air != null and cmd.air.strike().jar_due(team):
		return RTS_STRIKE.ROLE

	if _air_due(team):
		return Vehicle.Kind.HIND


	var ap: int = ARMOUR_PUSH.aim(self, cmd, team, p)
	if ap != ARMOUR_PUSH.PASS:
		return ap



	var fr: int = EXP_V2.fires_role(cmd, team, p)
	if fr >= 0:
		return fr
	if fr == EXP_V2.HOLD_FOR_TOS:
		return -1

	if cmd.tank_short(team) > 0 and cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK)\
	and not EXP_V2.no_tank_yet(cmd, team):
		var tanks: int = int(cmd.tank_want(team)) - int(cmd.tank_short(team))
		if tanks < hulls(team) - tanks:
			return Vehicle.Kind.TANK
	var mix: Array = (cmd.brain.armour_mix(team, p) if cmd.brain != null else p.armour_mix).duplicate()
	if mix.size() > Vehicle.Kind.TANK:
		mix[Vehicle.Kind.TANK] = 0.0

	if cmd.mounted != null and cmd.mounted.full_up(team):
		for k in mix.size():
			if float(mix[k]) > 0.0 and cmd.mounted.carries(role_hull(team, k)):
				mix[k] = 0.0


	if _line(team) < LINE_A_BATTERY * (_batteries(team) + 1):
		for k: int in [Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY]:
			if mix.size() > k:
				mix[k] = 0.0
	var role: int = cmd._pick_weighted(team, mix, Facility.Kind.FACTORY)
	if role >= 0:
		return role

	if cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK):
		return Vehicle.Kind.TANK
	return -1




func _line(team: int) -> int:
	return _count_roles(team, [RtsEstimator.Role.TANK, RtsEstimator.Role.IFV, RtsEstimator.Role.TECH])


func _batteries(team: int) -> int:
	return _count_roles(team, [RtsEstimator.Role.ARTY])


func _count_roles(team: int, roles: Array) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind != Vehicle.Kind.UGV\
		and RtsEstimator.role_of_hull(v.kind) in roles:
			n += 1
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			for k: int in fac.queue:
				if k == SupplyNet.MECH_UNIT:
					n += 1 if RtsEstimator.Role.IFV in roles else 0
				elif k >= 0 and k < Vehicle.ROLE.size() and k != Vehicle.Kind.UGV and RtsEstimator.role_of_hull(k) in roles:
					n += 1
	return n





func wants_factory(team: int) -> bool:
	if not applies(team) or INFANTRY_MODE.on:
		return false
	return men(team) >= men_allowed(team)



func _priced(team: int, role: int) -> Dictionary:

	if role == RTS_STRIKE.ROLE:
		if cmd.air == null or not cmd.air.strike().jar_due(team):
			return {}
		var sc: float = cmd._unit_cost(Facility.Kind.HELIPAD, SupplyNet.AIRSTRIKE_UNIT, team)
		if sc <= 0.0:
			return {}
		return {"role": role, "kind": SupplyNet.AIRSTRIKE_UNIT, "cost": sc, "trainer": Facility.Kind.HELIPAD}

	if role == Vehicle.Kind.HIND and takes_gunship(team):
		var ak: int = cmd.pad_aircraft(team)
		if net.hinds_over_pads(team) or not cmd._can_produce(team, Facility.Kind.HELIPAD, ak):
			return {}
		var ac: float = cmd._unit_cost(Facility.Kind.HELIPAD, ak, team)
		if ac <= 0.0:
			return {}
		return {"role": role, "kind": ak, "cost": ac, "trainer": Facility.Kind.HELIPAD}

	if role == ARMOUR_PUSH.ROLE_TOS:
		return ARMOUR_PUSH.tos_priced(cmd, team)
	var kind: = role_hull(team, role)
	if kind < 0 or not cmd._unit_allowed(team, Facility.Kind.FACTORY, kind):
		return {}
	var cost: float = cmd._unit_cost(Facility.Kind.FACTORY, kind, team)
	if cost <= 0.0:
		return {}
	return {"role": role, "kind": kind, "cost": cost}





func step(team: int, p: CommanderPersonality, hold: float, income: float, tech_filling: = false) -> Dictionary:
	var out: = {"did": "", "hold": 0.0}
	if not owes(team):
		_jar.erase(team)
		return out
	var j: Dictionary = _jar.get(team, {})
	var role: int = int(j.get("role", -1))

	if role >= 0 and cmd.mounted != null and cmd.mounted.full_up(team) and cmd.mounted.carries(role_hull(team, role)):
		role = -1
	if role < 0:
		role = _aim(team, p)
	var pr: = _priced(team, role)
	if pr.is_empty():

		_jar.erase(team)
		return out
	var now: float = cmd._now()
	if j.is_empty():
		j = {"v": 0.0, "t": now}
	j["role"] = role
	j["kind"] = int(pr.kind)
	j["cost"] = float(pr.cost)
	j["trainer"] = int(pr.get("trainer", Facility.Kind.FACTORY))
	var dt: = clampf(now - float(j.t), 0.0, 30.0)
	j.t = now

	var share: float = clampf(ARMOUR_PUSH.share(team, RtsSettings.i().ai_hull_share), 0.0, 1.0)\
	* (0.5 if tech_filling else 1.0)
	j.v = minf(float(j.v) + maxf(income, 0.0) * dt * share, float(pr.cost))
	_jar[team] = j

	var trainer: int = int(pr.get("trainer", Facility.Kind.FACTORY))
	if net.balance(team) >= float(pr.cost) + hold\
	and net.has_men(team, SupplyNet.men_for(trainer, int(pr.kind))):
		var ordered: = false

		if bool(pr.get("by_name", false)):
			ordered = ARMOUR_PUSH.order_by_name(cmd, team, pr, hold)
		else:
			ordered = cmd._order_unit(team, trainer, int(pr.kind), hold) if trainer == Facility.Kind.HELIPAD\
			else cmd._order_armour(team, p, hold, false, role)
		if ordered:

			_last_air[team] = trainer == Facility.Kind.HELIPAD and int(pr.kind) != SupplyNet.AIRSTRIKE_UNIT
			if int(pr.kind) == SupplyNet.AIRSTRIKE_UNIT and cmd.air != null:
				cmd.air.strike().buys += 1
			_jar.erase(team)
			bought[team] = int(bought.get(team, 0)) + 1
			out.did = "hull"
			return out
	out.hold = float(j.v)
	return out



const NO_ORDER: = 1000000000000.0


const FULL_HOLD: = 120.0
const FULL_CYCLE: = 180.0











func full_first(team: int, p: CommanderPersonality, bank_floor: float, income: float, tech_filling: = false) -> String:
	if not ARMOUR_PUSH.on(team) or not applies(team):
		return ""
	step(team, p, NO_ORDER, income, tech_filling)
	var j: Dictionary = _jar.get(team, {})
	if j.is_empty() or float(j.get("v", 0.0)) < float(j.get("cost", INF)) - 0.5:
		return ""
	if int(j.get("trainer", Facility.Kind.FACTORY)) != Facility.Kind.FACTORY or net.fobs_owned(team) < 2:
		return ""
	var role: int = int(j.get("role", -1))
	var kind: int = int(j.get("kind", -1))
	if kind < 0 or (cmd.mounted != null and cmd.mounted.full_up(team) and cmd.mounted.carries(kind)):
		return ""
	if not cmd._can_produce(team, Facility.Kind.FACTORY, kind):
		return ""
	var pr: = _priced(team, role)
	if pr.is_empty():
		return ""



	var now: float = cmd._now()
	if not j.has("full_t"):
		j["full_t"] = now
	var held: bool = fmod(now - float(j.full_t), FULL_CYCLE) < FULL_HOLD
	if net.balance(team) < float(pr.cost) + bank_floor\
	or not net.has_men(team, SupplyNet.men_for(Facility.Kind.FACTORY, kind)):
		return "save:the %s" % String(Vehicle.KIND_NAME[kind]) if held else ""
	var ordered: bool = ARMOUR_PUSH.order_by_name(cmd, team, pr, bank_floor) if bool(pr.get("by_name", false))\
	else cmd._order_armour(team, p, bank_floor, false, role)
	if not ordered:
		return ""
	_last_air[team] = false
	_jar.erase(team)
	bought[team] = int(bought.get(team, 0)) + 1
	return "hull"






func held(team: int) -> float:
	if not applies(team):
		return 0.0
	return float((_jar.get(team, {}) as Dictionary).get("v", 0.0))



func summary(team: int) -> String:
	if not applies(team):
		return ""
	var j: Dictionary = _jar.get(team, {})
	var jar: = ""
	if not j.is_empty():
		var k: int = int(j.get("kind", -1))
		jar = " | jar %d/%d %s" % [roundi(float(j.get("v", 0.0))), roundi(float(j.get("cost", 0.0))), 
			"STRIKE" if k == SupplyNet.AIRSTRIKE_UNIT else (String(Vehicle.KIND_NAME[k]) if k >= 0\
			and k < Vehicle.KIND_NAME.size() else "?")]

	return " shape[men %d/%d hulls %d%s]%s" % [men(team), men_allowed(team), hulls(team), jar, 
		ARMOUR_PUSH.summary(cmd, team)]
