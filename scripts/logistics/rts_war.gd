class_name RtsWar
extends RefCounted





























































const RTS_RECON: = preload("res://scripts/logistics/rts_recon.gd")

const RTS_SHED: = preload("res://scripts/logistics/rts_shed_site.gd")

const FLAGS_FIRST: = preload("res://scripts/logistics/rts_flags_first.gd")

const RTS_PROF: = preload("res://scripts/logistics/rts_prof.gd")

const EXP_BASE_WATCH: = preload("res://scripts/logistics/exp_base_watch.gd")
const EXP_GEN: = preload("res://scripts/logistics/exp_general.gd")
const KINDS: = ["army", "ground", "industry", "works", "tunnels"]

const WAVE_WEAK: = 5

const ARRIVED: = 45.0

const SWEEP_R: = 110.0
const SWEEP_N: = 6


const ENV_CAP: = 1.25

const WORKS_CAP: = 150.0


const TUNNEL_CAP: = 180.0



const TUNNEL_WEIGHT: = 1.6

const ORDERS_PER_PASS: = 3

const HULL_MEN: = 4

var cmd: RtsCommander = null
var game: Node = null
var net: SupplyNet = null




var _env: = {}
var _paid: = {}
var _obj: = {}
var _wave: = {}
var _sweep: = {}
var _note: = {}
var _army: = {}

var _work_party: = {}

var _road_held: = {}

var _pad_crew: = {}


var force: RtsForce = null


func setup(c: RtsCommander) -> void :
	cmd = c
	game = c.game
	net = c.net
	if not UserArgs.args.has("--noforce"):
		force = RtsForce.new()
		force.setup(self)
		if cmd.armour != null:
			cmd.armour.force = force




func attack_jobs(team: int) -> Array:
	if force != null:
		return force.attack_jobs(team)
	var j: = attack_job(team)
	return [] if j.is_empty() else [j]




func _unheld(free: Array) -> Array:
	if force == null or not pressure:
		return _loose(free)
	var out: Array = []
	for sq in free:
		if not force.holds_section(sq) and not (RtsForce.gather_fix and stuck_out(sq))\
		and not is_scout(int(sq.team), sq):
			out.append(sq)
	return out








func _not_closing(team: int, pool: Array, at: = Vector3.INF) -> Array:
	if force == null or not RtsForce.gather_fix:
		return pool

	var asm: Vector3 = force.forming_assembly(team)
	if at != Vector3.INF and asm != Vector3.INF\
	and Vector2(at.x - asm.x, at.z - asm.z).length() < RtsForce.GATHER_R * 2.0:
		return pool
	var out: Array = []
	for sq in pool:
		if not force.closing(team, sq):
			out.append(sq)
	return out if not out.is_empty() else pool










const PAD_CREW_MEN: = 4
const PAD_CREW_NEAR: = 60.0


func _pad_section(team: int, pool: Array, at: Vector3):
	var nearest = cmd._nearest(pool, at)
	if not pad_crew_on or nearest == null:
		return nearest
	var big: Array = []
	for q in pool:
		if (q.alive() as Array).size() >= PAD_CREW_MEN and not q.in_contact():
			big.append(q)
	var sq = cmd._nearest(big, at)
	if sq == null or sq == nearest:
		return nearest
	var d_big: float = (sq.centre() as Vector3).distance_to(at)
	var d_near: float = (nearest.centre() as Vector3).distance_to(at)
	return nearest if d_near + PAD_CREW_NEAR < d_big else sq






func _loose(free: Array) -> Array:
	if force == null:
		return free
	var out: Array = []
	for sq in free:


		if not force.out_with_group(sq)\
		and not _is_town_taker(int(sq.team), sq)\
		and not RtsDrops.is_taker(int(sq.team), sq)\
		and not (RtsForce.gather_fix and stuck_out(sq))\
		and not is_scout(int(sq.team), sq):
			out.append(sq)
	return out





func envelopes(team: int, p: CommanderPersonality) -> Dictionary:


	if cmd.economy != null:
		return cmd.economy.envelopes(team)
	var e: Dictionary = _env.get(team, {})
	if e.is_empty():
		e = {"army": 0.0, "ground": 0.0, "industry": 0.0, "works": 0.0, "tunnels": 0.0}
		_env[team] = e
	elif not e.has("tunnels"):
		e["tunnels"] = 0.0
	var bal: float = net.balance(team)
	var total: = 0.0
	for k in KINDS:
		total += float(e[k])
	var sh: = _shares(team, p)
	if total > bal + 0.01:
		var f: float = bal / total if total > 0.0 else 0.0
		for k in KINDS:
			e[k] = float(e[k]) * f
	elif bal > total + 0.01:
		var extra: = bal - total
		for k in KINDS:
			e[k] = float(e[k]) + extra * float(sh[k])



	var sink: = "industry" if _teching(team, p) and float(sh.industry) > 0.0 else "army"



	if sink == "industry" and float(e.army) > 0.0:
		e.industry = float(e.industry) + float(e.army)
		e.army = 0.0
	for k in ["ground", "industry", "works", "tunnels"]:
		var open_k: bool = float(sh[k]) > 0.0







		var held: = false
		if k == "ground" and not open_k and not cmd.at_ceiling(team, p):
			held = true
		if k == sink:
			continue


		var cap: float = _cap(team, p, k) if open_k\
		else (net.fob_price(team) if held else 0.0)
		if float(e[k]) > cap:
			e[sink] = float(e[sink]) + float(e[k]) - cap
			e[k] = cap
	return e




func _shares(team: int, p: CommanderPersonality) -> Dictionary:






	var army_open: bool = (net.has_force_room(team, 1.0) and net.has_men(team, 1))\
	or ((net.producer(team, Facility.Kind.FACTORY) != null
			or (cmd._by_radar(team) and net.radar_of(team) != null))
		and net.has_force_room(team, RtsSettings.i().hull_cap_weight)
		and net.has_men(team, 2))





	var early: bool = cmd._bases(team) < maxi(p.early_bases, 1)




	if not _ground_open(team, p):
		early = false


	var teching: = _teching(team, p)
	if teching:
		army_open = false
	var w: = {
		"army": maxf(p.share_army, 0.0) * (0.5 if early else 1.0) if army_open else 0.0, 



		"ground": maxf(p.share_ground, 0.0) * (3.0 if early else 1.0)
			if _ground_open(team, p) or _lorry_open(team) else 0.0, 
		"industry": maxf(p.share_industry, 0.0) * (2.0 if teching else 1.0)
			if _next_industry(team, p) >= 0 or cmd._wants_radar(team, p) else 0.0, 







		"works": maxf(p.share_works, 0.0) * ((0.5 if p.share_works >= 0.25 else 0.0)
				if teching else 1.0)
			if net.facility_count(team, Facility.Kind.BARRACKS) > 0 else 0.0, 


		"tunnels": maxf(p.tunnel_share, 0.0) * TUNNEL_WEIGHT
			if _tunnels_open(team, p) else 0.0, 
	}








	if pressure and army_open and float(w.army) > 0.0:
		var hard: bool = _home_threatened(team) and cmd._men(team) < _core(p)
		var spill: bool = SupplyNet.manpower_enabled()\
		and net.men(team) >= net.men_max(team) - 1.0
		if hard or spill:
			for k in ["ground", "industry", "works", "tunnels"]:
				w[k] = float(w[k]) * (0.15 if hard else 0.5)
	var sum: = 0.0
	for k in KINDS:
		sum += float(w[k])
	if sum <= 0.0:
		return {"army": 1.0, "ground": 0.0, "industry": 0.0, "works": 0.0, "tunnels": 0.0}
	for k in KINDS:
		w[k] = float(w[k]) / sum
	return w


func _cap(team: int, p: CommanderPersonality, k: String) -> float:
	match k:
		"ground":



			var wants_base: bool = not cmd.at_ceiling(team, p)
			return ((net.fob_price(team) if wants_base else 0.0)
				+ RtsSettings.i().truck_cost) * ENV_CAP
		"industry":
			if cmd._wants_radar(team, p):
				return RtsSettings.cost(CommandLayer.Tool.RADAR) * ENV_CAP
			var ind: = _next_industry(team, p)
			return float(Facility.cost(ind)) * ENV_CAP if ind >= 0 else 0.0
		"works":
			return WORKS_CAP
		"tunnels":
			return TUNNEL_CAP
	return INF
























static var tech_drive: = not UserArgs.args.has("--notechdrive")




static var crew_pay_on: = not UserArgs.args.has("--oldcrewkeep")
static var pad_crew_on: = not UserArgs.args.has("--oldpadcrew")





static var quiet_picket_on: = not UserArgs.args.has("--oldquietpicket")








static var picket_thin_on: = not UserArgs.args.has("--oldpicketsize")
const PICKET_KEEP: = 2















static var pressure: = not UserArgs.args.has("--nopressure")
























static func _core(p: CommanderPersonality) -> int:
	return p.core_men if pressure else p.core_men_before



func _teching(team: int, p: CommanderPersonality) -> bool:


	if not tech_drive or p == null or cmd.economy != null:
		return false
	if cmd._men(team) < _core(p) or _home_threatened(team):
		return false
	if cmd._wants_radar(team, p):
		return true





	if not cmd._may_build(team, Facility.Kind.FACTORY):
		return false


	if net.facility_count(team, Facility.Kind.FACTORY) == 0:
		return _next_industry(team, p) == Facility.Kind.FACTORY\
		or (cmd._staking(team, Facility.Kind.FACTORY) and not pressure)
	if _tanks_behind_research(team) and cmd._may_build(team, Facility.Kind.RESEARCH)\
	and net.facility_count(team, Facility.Kind.RESEARCH) == 0:
		return _next_industry(team, p) == Facility.Kind.RESEARCH\
		or (cmd._staking(team, Facility.Kind.RESEARCH) and not pressure)
	return false








func _raising_tech(team: int, p: CommanderPersonality) -> bool:
	if not pressure or not tech_drive or p == null or cmd.economy != null:
		return false
	if cmd._men(team) < _core(p) or _home_threatened(team):
		return false
	if not cmd._may_build(team, Facility.Kind.FACTORY):
		return false
	if net.facility_count(team, Facility.Kind.FACTORY) == 0:
		return cmd._staking(team, Facility.Kind.FACTORY)
	if _tanks_behind_research(team) and cmd._may_build(team, Facility.Kind.RESEARCH)\
	and net.facility_count(team, Facility.Kind.RESEARCH) == 0:
		return cmd._staking(team, Facility.Kind.RESEARCH)
	return false








const CREW_RESERVE: = 8

const CORE_OVER: = 4


func _crew_reserve(team: int, tanks: = true) -> int:
	if not tech_drive or not SupplyNet.manpower_enabled():
		return 0





	var fac: bool = net.facility_count(team, Facility.Kind.FACTORY) > 0\
	or (pressure and cmd._staking(team, Facility.Kind.FACTORY))\
	or (cmd._by_radar(team) and net.radar_of(team) != null)
	if not fac or ( not pressure and _tanks_behind_research(team)
			and net.facility_count(team, Facility.Kind.RESEARCH) == 0):
		return 0






	if crew_pay_on and cmd._men(team) < RtsSettings.i().ai_core_men + CORE_OVER:
		return 0
	var want: = int(floor(float(cmd._bases(team)) * RtsCommander.HULLS_PER_BASE))

	var most: int = RtsSettings.i().ai_crew_keep if cmd.economy != null else CREW_RESERVE


	var crew: = maxi(SupplyNet.men_for(Facility.Kind.FACTORY, 
		Vehicle.team_kind(Vehicle.Kind.TANK, team)), 1)
	var short: = maxi(want - cmd._hulls(team), 0)




	if tanks:
		short = maxi(short, cmd.tank_short(team))








	if crew_pay_on and short > 0 and cmd.economy != null:
		var floor_v: float = maxf(RtsSettings.i().ai_bank_floor, 0.0)


		var cost: float = cmd.tank_cost(team)\
		if cmd.tank_short(team) > 0 and cmd.tank_in_reach(team, floor_v)\
		else cmd._unit_cost(Facility.Kind.FACTORY, Vehicle.Kind.APC, team)
		if cost > 0.0 and not cmd.economy._within(team, cost, floor_v, 
				maxf(cmd.income_rate(team), 0.05), 2.0):
			return 0
		short = mini(short, 2 if net.balance(team) >= cost * 2.0 + floor_v else 1)
	return mini(short * crew, most)





func _men_ok(team: int, trainer: int, unit: int, tanks: = true) -> bool:
	var m: = SupplyNet.men_for(trainer, unit)
	if tech_drive and (trainer == Facility.Kind.BARRACKS or trainer == Facility.Kind.MEDIC_TENT):
		return _infantry_ok(team, m, tanks)
	return net.has_men(team, m)



func _infantry_ok(team: int, n: = 1, tanks: = true) -> bool:
	return net.has_men(team, n + _crew_reserve(team, tanks))




func _tanks_behind_research(team: int) -> bool:
	var f: = Game.faction_of(team)
	if Faction.calls_in(f, Vehicle.Kind.TANK):
		return false
	var t: = cmd._unit_tool(Facility.Kind.FACTORY, Vehicle.Kind.TANK)
	return t >= 0 and bool(CommandLayer.TOOL_TECH[t])




func _home_threatened(team: int) -> bool:
	var pic: RtsPicture = cmd._pic(team)
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0\
		and pic.threat_at(f.global_position, 70.0) >= 2.0:
			return true
	return false




func _tunnels_open(team: int, p: CommanderPersonality) -> bool:
	if not Faction.can_tunnel(Game.faction_of(team)) or p.tunnel_share <= 0.0:
		return false
	if net.facility_count(team, Facility.Kind.BARRACKS) <= 0:
		return false
	return cmd.tunnel == null or cmd.tunnel.open(team)





func _ground_open(team: int, p: CommanderPersonality) -> bool:
	if cmd.at_ceiling(team, p):
		return false
	return cmd._now() - float(cmd._expand_blocked.get(team, -9999.0))\
	>= RtsCommander.EXPAND_RETRY



func _lorry_open(team: int) -> bool:
	return (cmd._bases(team) >= 2 or net.lorries_lost(team) > 0) and net.lorry_wanted(team)








func _next_industry(team: int, p: CommanderPersonality) -> int:
	var bases: int = cmd._bases(team)
	if bases <= 0:
		return -1
	var bar: = net.facility_count(team, Facility.Kind.BARRACKS)
	var fac: = net.facility_count(team, Facility.Kind.FACTORY)
	var res: = net.facility_count(team, Facility.Kind.RESEARCH)
	var pad: = net.facility_count(team, Facility.Kind.HELIPAD)
	var med: = net.facility_count(team, Facility.Kind.MEDIC_TENT)




	var f_ok: = cmd._may_build(team, Facility.Kind.FACTORY)
	var want: = -1
	if bar < 1:
		want = Facility.Kind.BARRACKS




	elif fac < 1 and bases >= maxi(mini(p.factory_at_bases, 2) if tech_drive
			else p.factory_at_bases, 1) and f_ok:
		want = Facility.Kind.FACTORY
	elif res < 1 and bases >= maxi(p.research_at_bases, 1)\
	and cmd._may_build(team, Facility.Kind.RESEARCH):
		want = Facility.Kind.RESEARCH
	elif med < 1 and MedicTent.enabled() and p.medic_tent_at_bases > 0\
	and bases >= p.medic_tent_at_bases:
		want = Facility.Kind.MEDIC_TENT
	elif pad < 1 and p.wants_helipad and bases >= p.helipad_at_bases\
	and cmd._may_build(team, Facility.Kind.HELIPAD):
		want = Facility.Kind.HELIPAD
	elif bar < maxi(1, int(ceil(float(bases) * p.barracks_per_base))):
		want = Facility.Kind.BARRACKS
	elif fac < int(ceil(float(bases) * p.factory_per_base)) and f_ok:
		want = Facility.Kind.FACTORY
	elif _sheds_short(team, p, Facility.Kind.BARRACKS, bar, bases):
		want = Facility.Kind.BARRACKS
	elif f_ok and _sheds_short(team, p, Facility.Kind.FACTORY, fac, bases):
		want = Facility.Kind.FACTORY
	if want >= 0 and cmd._staking(team, want):
		return -1
	return want












func _sheds_short(team: int, p: CommanderPersonality, kind: int, have: int, 
		bases: int) -> bool:
	if not SupplyNet.prod_bonus_on or have < 1 or have >= bases + 1:
		return false
	var shed: = net.producer(team, kind)
	if shed == null or shed.queued() < cmd.QUEUE_MAX:
		return false
	return net.balance(team) >= float(Facility.cost(kind)) * 2.0 + p.reserve



func _pay(team: int, e: Dictionary, k: String, buy: Callable) -> bool:
	var before: float = net.balance(team)
	var ok: bool = bool(buy.call())
	var spent: float = before - net.balance(team)
	if spent > 0.0:
		e[k] = maxf(float(e[k]) - spent, 0.0)
		var paid: Dictionary = _paid.get(team, {})
		paid[k] = float(paid.get(k, 0.0)) + spent
		_paid[team] = paid
	return ok



func took(team: int, k: String, amount: float) -> void :
	if cmd.economy != null:
		cmd.economy.took(team, k, amount)
		return
	var e: Dictionary = _env.get(team, {})
	if e.is_empty() or amount <= 0.0:
		return
	e[k] = maxf(float(e[k]) - amount, 0.0)
	var paid: Dictionary = _paid.get(team, {})
	paid[k] = float(paid.get(k, 0.0)) + amount
	_paid[team] = paid



func spend(team: int, picture: Array, p: CommanderPersonality) -> String:

	if cmd.economy != null:
		return cmd.economy.spend(team, picture, p)
	var e: = envelopes(team, p)


	cmd._advance_stake(team)



	if cmd._replace_losses(team, p):
		return "men"
	if cmd._open_first_base(team, picture, p):
		return "first base"
	if cmd._first_barracks(team, p):
		return "first barracks"
	if cmd._relink(team, picture, p):
		return "relink"



	if cmd._restore_lorry(team):
		return "lorry back"
	if cmd._answer_armour(team, p):
		return "rpg"
	var did: = ""


	if cmd._wants_radar(team, p)\
	and float(e.industry) >= RtsSettings.cost(CommandLayer.Tool.RADAR):
		if _pay(team, e, "industry", func() -> bool: return cmd._order_radar(team, 0.0)):
			did = "radar truck"
	var ind: = _next_industry(team, p)
	if ind >= 0 and float(e.industry) >= float(Facility.cost(ind)):
		var at: Vector3 = cmd._facility_site(team, ind)
		if at != Vector3.INF and _pay(team, e, "industry", 
				func() -> bool: return net.build_facility(at, team, ind) != null):
			did = String(Facility.KIND_NAME[ind]).to_lower()


	var pads_at_once: int = 2 if cmd._bases(team) < maxi(p.early_bases, 1) else 1


	var pads: int = cmd._unbuilt(team) + (1 if cmd.staking_party(team) else 0)


	if cmd.at_ceiling(team, p):
		cmd._last_why[team] = "at its base ceiling (%d of %d)" % [net.fobs_owned(team), 
			cmd.ceiling(team, p)]
	elif not _ground_open(team, p):
		cmd._last_why[team] = "ground shut (refused %.0f s ago)" % [
			cmd._now() - float(cmd._expand_blocked.get(team, -9999.0))]
	elif cmd.staking_party(team):
		cmd._last_why[team] = "a party walking out to the site"
	elif pads >= pads_at_once:
		cmd._last_why[team] = "%d pads being dug" % cmd._unbuilt(team)
	elif float(e.ground) < net.fob_price(team):
		cmd._last_why[team] = "ground envelope %.0f of %.0f" % [float(e.ground), 
			net.fob_price(team)]
	elif cmd._now() - float(cmd._last_expand.get(team, -9999.0)) < p.expand_gap:
		cmd._last_why[team] = "too soon (%.0f of %.0f s)" % [
			cmd._now() - float(cmd._last_expand.get(team, -9999.0)), p.expand_gap]
	if _ground_open(team, p) and pads < pads_at_once and not cmd.staking_party(team)\
	and float(e.ground) >= net.fob_price(team)\
	and cmd._now() - float(cmd._last_expand.get(team, -9999.0)) >= p.expand_gap:
		var site: Dictionary = cmd._best_site(team, picture, p, true)
		if site.has("at"):
			var at2: Vector3 = site.at
			if _pay(team, e, "ground", func() -> bool:
					cmd._start_base(team, at2)
					return true) and did == "":
				did = "expand"
		else:
			cmd._expand_blocked[team] = cmd._now()


	elif cmd._consider_leap(team, picture, p) and did == "":
		did = "leapfrog"





	var keep_base: = 0.0
	if _ground_open(team, p) and not cmd.staking_party(team)\
	and cmd._unbuilt(team) == 0:
		keep_base = net.fob_price(team)


	var hot: = false





	var keep_lorry: float = 0.0 if (RtsCommander.answer_on and net.lorries_lost(team) > 0)\
	else keep_base
	if (cmd._bases(team) >= 2 or net.lorries_lost(team) > 0) and net.lorry_wanted(team)\
	and float(e.ground) >= RtsSettings.i().truck_cost + keep_lorry:
		var tb: = net.truck_base(team)
		hot = cmd.road_hot(team, tb)
		if hot:
			if not bool(_road_held.get(team, false)):
				cmd.lorries_held[team] = int(cmd.lorries_held.get(team, 0)) + 1
				cmd._last_note[team] = "no lorry down the road to (%d,%d): it is theirs" % [
					roundi(tb.global_position.x), roundi(tb.global_position.z)]
		else:
			_pay(team, e, "ground", func() -> bool: return net.buy_truck(team))
	_road_held[team] = hot



	if float(e.ground) >= RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK) + keep_base:
		_pay(team, e, "ground", func() -> bool: return cmd._order_ammo_truck(team))


	var n: = 0



	if _teching(team, p):
		n = ORDERS_PER_PASS
	var raising: = _raising_tech(team, p)

	var armour_first: bool = pressure and not raising and cmd.armour_short(team)
	while n < ORDERS_PER_PASS:
		var hold: float = maxf(net.balance(team) - float(e.army), 0.0)
		var ok: = false




		var fb: Dictionary = force.next_buy(team, p) if force != null else {}
		if fb.has("trainer") and net.has_force_room(team, float(fb.get("weight", 1.0)))\
		and _men_ok(team, int(fb.trainer), int(fb.unit)):
			ok = _pay(team, e, "army", func() -> bool:
				return cmd._order_unit(team, int(fb.trainer), int(fb.unit), hold))
			if not ok and float(e.army) < cmd._unit_cost(int(fb.trainer), int(fb.unit), team):
				break
		elif fb.has("infantry") and not armour_first and net.has_force_room(team, 1.0)\
		and (_infantry_ok(team) if tech_drive else net.has_men(team, 1)):
			ok = _pay(team, e, "army", func() -> bool:
				return cmd._order_infantry(team, p, false, hold))
		if ok:
			n += 1
			continue

		if raising:
			break

		if armour_first:
			ok = _pay(team, e, "army", func() -> bool:
				return cmd._order_armour(team, p, hold, true))
			if ok:
				n += 1
				armour_first = cmd.armour_short(team)
				continue
			if float(e.army) < cmd.tank_cost(team):
				break
		var want: Dictionary = cmd._specialist_want(team, p)
		if not want.is_empty() and _men_ok(team, int(want.trainer), int(want.unit)):
			ok = _pay(team, e, "army", func() -> bool:
				return cmd._order_unit(team, int(want.trainer), int(want.unit), hold))
		if not ok:
			ok = _pay(team, e, "army", func() -> bool:
				return cmd._order_armour(team, p, hold))
		if not ok and net.has_force_room(team, 1.0)\
		and (_infantry_ok(team) if tech_drive else net.has_men(team, 1)):
			ok = _pay(team, e, "army", func() -> bool:
				return cmd._order_infantry(team, p, false, hold))
		if not ok:
			break
		n += 1
	if n > 0 and did == "":
		did = "units"
	return did if did != "" else "saving"











func _detach_party(team: int, pool: Array, at: Vector3, note: = "", smallest: = 5, off_groups: = false, any_hands: = false):
	var src = null
	var most: = smallest
	for q in pool:
		var n: int = (q.alive() as Array).size()


		if cmd.mounted != null and cmd.mounted.holds_squad(q):
			continue

		if off_groups and is_picket(team, q):
			continue
		if n > most and not q.in_contact() and (off_groups or not (force != null and force.out_with_group(q)))\
		and not (RtsForce.gather_fix and stuck_out(q)):
			most = n
			src = q
	if src == null:
		return null
	var cands: Array = []
	for m in src.alive():
		if m == src.leader or m.suspended or m.body == null or m.body.stowed():
			continue
		if m.body != null and m.body.carrier != null:
			continue
		if m.body.cls == null:
			continue


		if m.body.cls.kind != SoldierClass.Kind.RIFLEMAN and not (any_hands and PAD_HANDS.has(int(m.body.cls.kind))):
			continue
		cands.append(m)
	if cands.size() < 2:
		return null
	cands.sort_custom( func(a, b) -> bool:
		var ra: bool = int(a.body.cls.kind) == SoldierClass.Kind.RIFLEMAN
		var rb: bool = int(b.body.cls.kind) == SoldierClass.Kind.RIFLEMAN
		if ra != rb:
			return ra
		return a.body.global_position.distance_squared_to(at)\
		< b.body.global_position.distance_squared_to(at))
	return party_of(team, [cands[0], cands[1]], at, note if note != ""\
	else "two men of a section sent ahead to stake a base at (%d,%d)" % [
		roundi(at.x), roundi(at.z)])



func party_of(team: int, men: Array, at: Vector3, note: String):
	var sq: = Squad.new()
	sq.name = "%s_Party%d" % [Game.TEAM_NAME[team], game.squads.size()]
	sq.team = team
	sq.game = game
	game.add_child(sq)
	game.squads.append(sq)
	sq.objective = at
	for m in men:
		game.transfer_man(m, sq)
	cmd._last_note[team] = note
	return sq




func pad_crew_of(pad):
	if pad == null or not is_instance_valid(pad):
		return null
	var sq = _pad_crew.get((pad as Node).get_instance_id())
	return sq if sq != null and is_instance_valid(sq) else null









func _keeps_other(sq) -> bool:
	if SupplyNet.ordering_force < 0 or sq == null or not is_instance_valid(sq)\
	or not net.split(int(sq.team)) or (sq.alive() as Array).is_empty()\
	or SupplyNet.squad_force(sq) == SupplyNet.ordering_force:
		return false
	return not (force != null and force.out_with_group(sq)) and not sq.in_contact()\
	and not (RtsForce.gather_fix and stuck_out(sq))



func _other_digs_face(team: int) -> bool:
	if SupplyNet.ordering_force < 0 or not net.split(team):
		return false
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != team:
			continue
		var st: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
		if bool(st.get("tunnel", false)) and int(st.get("task", -1)) == RtsCommander.Task.DIG\
		and _keeps_other(sq):
			return true
	return false


func _party_section(team: int, free: Array, face: Vector3):
	for sq in free:
		var st: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
		if bool(st.get("tunnel", false)) and int(st.get("task", -1)) == RtsCommander.Task.DIG\
		and not (sq.alive() as Array).is_empty():
			return sq





	var pool: = _loose(free)
	if pool.is_empty():
		pool = free
	var at: Vector3 = cmd.tunnel.dig_rally(team, face)







	var calm: Array = []
	for sq in pool:
		if not sq.in_contact():
			calm.append(sq)
	if calm.is_empty():
		return null
	var full: Array = []
	for sq in calm:
		if (sq.alive() as Array).size() >= RtsTunnel.PARTY + 2:
			full.append(sq)
	if not full.is_empty():
		return cmd._nearest(full, at)
	return cmd._nearest(calm, at)







func command(team: int, p: CommanderPersonality, free: Array) -> int:
	var committed: = 0





	var pool0: Array = free.duplicate()


	for sq in _watch_still(team):
		_let_go(team, sq)

		if (sq.alive() as Array).is_empty():
			free.erase(sq)
	var pickets: Array = _picket_squads(team, free)
	for sq in pickets:
		free.erase(sq)


	if cmd.scout != null:
		committed += cmd.scout.command(team, p, free)


	committed += RTS_RECON.command(cmd, team, free)
	RTS_PROF.mark(&"war.recon")




	var closing: bool = force != null and cmd.brain != null and cmd.brain.closer != null\
	and cmd.brain.closer.update(team, force, free)
	RTS_PROF.mark(&"war.closer")


	var pads: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and not f.built and f.hp > 0.0:
			pads.append(f)
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and not fac.built:
			pads.append(fac)

	RTS_SHED.pad_order(pads)












	var face: = Vector3.INF
	if cmd.tunnel != null and Faction.can_tunnel(Game.faction_of(team)):
		face = cmd.tunnel.dig_point(team)
	var party_dealt: = face == Vector3.INF or _other_digs_face(team)
	for i in pads.size() + 1:
		if not party_dealt and (i >= 1 or pads.is_empty()):
			var psq = _party_section(team, free, face)
			if psq != null:
				free.erase(psq)
				if force != null:
					force.release(psq)
				cmd._assign(psq, {"at": face, "task": RtsCommander.Task.DIG, "score": 2.9, 
					"ref": null, "tunnel": true, "rally": cmd.tunnel.dig_rally(team, face)})
				committed += 1
			party_dealt = true
		if i >= pads.size():
			break
		var pad = pads[i]






		var pid: int = (pad as Node).get_instance_id()
		var sq = _pad_crew.get(pid) if pressure else null
		if _keeps_other(sq):
			continue
		if sq != null and ( not is_instance_valid(sq) or not free.has(sq)
				or (sq.alive() as Array).is_empty() or sq.in_contact()
				or (force != null and force.out_with_group(sq))):
			sq = null
		if sq == null:
			sq = _pad_section(team, _not_closing(team, _loose(free), 
				(pad as Node3D).global_position), (pad as Node3D).global_position)

		if sq == null and pad_pair_on:
			var pp: Vector3 = (pad as Node3D).global_position
			sq = _detach_party(team, cmd._my_squads(team), pp, "two men off the attack to dig the %s at (%d,%d)" % [
				"base" if pad is Fob else Facility.KIND_NAME[int(pad.kind)].to_lower(), roundi(pp.x), roundi(pp.z)], 
				PAD_PAIR_FROM - 1, true, true)
			if sq != null:
				free.append(sq)
				pad_pairs_n += 1
		if sq == null:
			if pad_log:
				print("[pads] %s %.0f pad %d of %d %s at (%.0f,%.0f): NO SECTION (free %d)" % [Game.TEAM_NAME[team], cmd._now(), 
					i + 1, pads.size(), "base" if pad is Fob else Facility.KIND_NAME[int(pad.kind)], 
					(pad as Node3D).global_position.x, (pad as Node3D).global_position.z, free.size()])
			break
		if pad_log:
			print("[pads] %s %.0f pad %d of %d %s at (%.0f,%.0f): %d men, %.0f m off" % [Game.TEAM_NAME[team], cmd._now(), 
				i + 1, pads.size(), "base" if pad is Fob else Facility.KIND_NAME[int(pad.kind)], 
				(pad as Node3D).global_position.x, (pad as Node3D).global_position.z, (sq.alive() as Array).size(), 
				(sq.centre() as Vector3).distance_to((pad as Node3D).global_position)])
		_pad_crew[pid] = sq
		free.erase(sq)
		if force != null:
			force.release(sq)
		cmd._assign(sq, {"at": (pad as Node3D).global_position, 
			"task": RtsCommander.Task.DIG, "score": 3.0, "ref": pad})
		committed += 1



	var stake_at: Vector3 = cmd.stake_point(team)
	if stake_at != Vector3.INF and not _keeps_other((cmd._stakes[team] as Dictionary).get("sq")):






		var st: Dictionary = cmd._stakes[team]
		var ssq = st.get("sq")
		if ssq == null or not is_instance_valid(ssq) or not free.has(ssq)\
		or (ssq.alive() as Array).is_empty()\
		or (force != null and force.out_with_group(ssq))\
		or (RtsForce.gather_fix and stuck_out(ssq)):
			var pool: = _loose(free)


			var on_way: Array = []
			if RtsForce.gather_fix and force != null:
				var other: Array = []
				for q in pool:
					if force.closing(team, q):
						on_way.append(q)
					else:
						other.append(q)
				pool = other
			var calm: Array = []
			for q in pool:
				if not q.in_contact():
					calm.append(q)
			ssq = cmd._nearest(calm if not calm.is_empty() else pool, stake_at)





			if ssq == null:
				ssq = _detach_party(team, cmd._my_squads(team), stake_at)
				if ssq != null:
					free.append(ssq)
			if ssq == null and not on_way.is_empty():
				ssq = cmd._nearest(on_way, stake_at)
			st["sq"] = ssq
		if ssq != null:
			free.erase(ssq)
			if force != null:
				force.release(ssq)







			cmd._assign(ssq, {"at": stake_at, "task": RtsCommander.Task.SCOUT, 
				"score": 3.0, "ref": null})
			committed += 1


	RTS_PROF.mark(&"war.pads")
	committed += RtsDrops.step(self, team, free)

	committed += RtsSpecialForces.step(self, team, free)

	committed += RtsSalvage.step(self, team, free)
	RTS_PROF.mark(&"war.drops")








	var army_first: bool = force != null and cmd.brain != null





	var points_first: bool = army_first and not closing\
	and (int(points_held(team)[0]) < 2 or (SupplyNet.manpower_enabled()
		and net.men(team) < net.men_max(team) * BINDING_SHARE))
	if points_first:
		committed += _points_plan(team, p, free, pickets, pool0)





	var towns_first: bool = army_first and not closing and _towns_behind(team)
	if towns_first:
		committed += _town_step(team, free)
	RTS_PROF.mark(&"war.points")
	if army_first:
		var last: = _front_base(team)
		if last != null and cmd._bases(team) == 1 and _enemy_force_seen(team):
			var g1 = cmd._nearest(_loose(free), last.global_position)
			if g1 != null:
				free.erase(g1)
				force.release(g1)
				cmd._assign(g1, {"at": cmd._garrison_point(team, last), 
					"task": RtsCommander.Task.GARRISON, "score": 1.0, "ref": last})
				committed += 1




		elif closing and cmd._bases(team) >= 2:
			var gk: int = force._k(team)
			var rear: Fob = _rear_base(team)
			var g2 = _close_guard.get(gk)
			if g2 != null and ( not is_instance_valid(g2) or not free.has(g2)
					or (g2.alive() as Array).is_empty() or force.out_with_group(g2)):
				g2 = null
			if g2 == null and rear != null and _loose(free).size() >= RtsBrain.RTS_CLOSER.GUARD_FROM:
				var unheld: Array = []
				for q in _loose(free):
					if not force.holds_section(q):
						unheld.append(q)
				g2 = cmd._nearest(unheld, rear.global_position)
			_close_guard[gk] = g2
			if g2 != null and rear != null:
				free.erase(g2)
				force.release(g2)
				cmd._assign(g2, {"at": cmd._garrison_point(team, rear), 
					"task": RtsCommander.Task.GARRISON, "score": 1.0, "ref": rear})
				committed += 1
		committed += force.command(team, p, free)
		RTS_PROF.mark(&"war.force")





	var work_at: Vector3 = cmd.engineer.work_point(team) if cmd.engineer != null\
	else Vector3.INF




	var short: int = force.short_of(team) if force != null and pressure else 0
	if work_at != Vector3.INF and free.size() >= 2 + short and not closing:
		var wsq = _work_party.get(team)
		if wsq == null or not is_instance_valid(wsq) or not free.has(wsq)\
		or (wsq.alive() as Array).is_empty() or wsq.in_contact()\
		or (force != null and force.out_with_group(wsq)):
			wsq = null


			if not cmd.engineer.work_manned(team, work_at):
				var calm2: Array = []
				for q in _loose(free):
					if not q.in_contact() and (q.alive() as Array).size() >= 3:
						calm2.append(q)
				wsq = cmd._nearest(calm2, work_at)
			_work_party[team] = wsq
		if wsq != null:
			free.erase(wsq)
			if force != null:
				force.release(wsq)
			cmd._assign(wsq, {"at": work_at, "task": RtsCommander.Task.DIG, 
				"score": 2.4, "ref": null})
			committed += 1
	else:
		_work_party.erase(team)

	var home: = _front_base(team)
	var guard_n: = int(floor(float(cmd._bases(team)) * p.guard_per_base))





	if not _enemy_force_seen(team):
		guard_n = 0




	elif cmd._bases(team) == 1:
		guard_n = maxi(guard_n, 1)




	if cmd.brain != null and _enemy_force_seen(team)\
	and (force == null or force.short_of(team) == 0):
		guard_n = maxi(guard_n, int(floor(RtsSettings.i().ai_reserve
			* float(cmd._my_squads(team).size()))))
	if home != null:
		for i in guard_n:
			var g = cmd._nearest(_loose(free), home.global_position)
			if g == null:
				break
			free.erase(g)
			if force != null:
				force.release(g)
			cmd._assign(g, {"at": cmd._garrison_point(team, home), 
				"task": RtsCommander.Task.GARRISON, "score": 1.0, "ref": home})
			committed += 1






	committed += EXP_BASE_WATCH.step(self, team, free, home)
	RTS_PROF.mark(&"war.guards")
	if not towns_first:
		committed += _town_step(team, free)


	if not points_first:
		committed += _points_plan(team, p, free, pickets, pool0)
	RTS_PROF.mark(&"war.points")



	if force != null:
		if not army_first:
			committed += force.command(team, p, free)
		var mt: Dictionary = force.main_target(team)
		if not mt.is_empty():
			_obj[team] = mt
		var gmen: = 0
		var gsec: = 0
		for gs in cmd._my_squads(team):
			if force.holds_section(gs):
				gsec += 1
				gmen += (gs.alive() as Array).size()
		_army[team] = [gsec, gmen, gmen]
		return committed

	var army: Array = free.duplicate()
	var men: = 0
	for sq in army:
		men += (sq.alive() as Array).size()
	var strength: = men + HULL_MEN * _fighting_hulls(team)
	var obj: = _objective(team, army)
	var w: Dictionary = _wave.get(team, {"on": false, "peak": 0, "since": 0.0})
	var weak: bool = String(obj.kind) == "struct"\
	and cmd.threat_at(cmd.intel(team), obj.at, 45.0) < 1.0
	if not bool(w.on):
		if not army.is_empty() and (strength >= p.wave_men or (weak and men >= WAVE_WEAK)):
			var mem: = {}
			for sq in army:
				mem[sq.get_instance_id()] = (sq.alive() as Array).size()
			w = {"on": true, "peak": strength, "since": cmd._now(), "members": mem}
			_note[team] = "wave: %d sections, %d men at %s" % [army.size(), men, 
				_obj_name(obj)]
			cmd._last_note[team] = String(_note[team])
	else:








		var mem: Dictionary = w.get("members", {})
		for sq in army:
			var sid: int = sq.get_instance_id()
			mem[sid] = maxi(int(mem.get(sid, 0)), (sq.alive() as Array).size())
		w.members = mem
		var left: = 0
		var peak: = 0
		for sid in mem:
			peak += int(mem[sid])
			var o = instance_from_id(int(sid))
			if o != null and is_instance_valid(o):
				left += (o.alive() as Array).size()
		w.peak = peak
		if left < int(round(float(peak) * p.wave_break)) or army.is_empty():
			w.on = false
			_note[team] = "wave broken at %d of %d -- home to rebuild" % [left, peak]
			cmd._last_note[team] = String(_note[team])
	_wave[team] = w
	_army[team] = [army.size(), men, strength]
	if not bool(w.on):


		return committed


	var job: = {"at": obj.at, "task": RtsCommander.Task.RAID, "score": 99.0, 
		"ref": obj.get("ref")}
	var pool: Array = army.duplicate()
	if String(obj.kind) == "struct" and not weak and pool.size() >= p.assault_sections:
		cmd._deliberate_attack(team, p, [job], pool)
















	var kind: = String(obj.kind)
	var n: = pool.size()









	var taker = _taker(team, obj, pool) if kind == "struct" and weak else null
	for i in n:
		var sq = pool[i]
		if taker != null and sq == taker:
			continue
		if taker != null:
			cmd._assign(sq, {"at": _post(team, sq, obj, i, n), 
				"task": RtsCommander.Task.SCOUT, "score": 99.0, "ref": null})
		elif kind == "struct" and weak:
			cmd._assign(sq, {"at": _post(team, sq, obj, i, n), 
				"task": RtsCommander.Task.DEMOLISH, "score": 99.0, 
				"ref": obj.get("ref")})
		elif kind == "gate" or kind == "sweep" or kind == "town":

			cmd._assign(sq, {"at": _post(team, sq, obj, i, n), 
				"task": RtsCommander.Task.SCOUT, "score": 99.0, "ref": null})
		else:
			cmd._assign(sq, job)
	for sq in army:
		free.erase(sq)
	committed += army.size()
	return committed








const TOWN_PULL: = 0.35


const TOWN_THREAT_MAX: = 2.0


var _town_taker: = {}



func _towns_behind(team: int) -> bool:
	if net == null or net.towns.is_empty():
		return false
	var held: = {}
	for t in net.towns:
		var h: = int(t.holder)
		if h >= 0:
			held[h] = int(held.get(h, 0)) + 1
	var ours: = int(held.get(team, 0))
	if ours == 0:
		return true
	for h in held:
		if int(h) != team and int(held[h]) > ours:
			return true
	return false







func _town_objective(team: int, here: Vector3, half: float, 
		max_threat: = INF) -> Dictionary:
	if net == null:
		return {}
	var best: = {}
	var best_s: = - INF


	var posted: = {}
	if net.points != null:
		for pt in net.points.points:
			if int(pt.town) >= 0:
				posted[int(pt.town)] = true
	var contacts: Array = cmd.intel(team)
	for t in net.towns:
		if int(t.holder) == team or posted.has(int(t.index)):
			continue



		var threat: float = _point_threat(team, contacts, t.at)
		if threat >= max_threat:
			continue
		var s: float = - here.distance_to(t.at) / half + TOWN_PULL - threat * 0.15
		if s > best_s:
			best_s = s
			best = {"at": t.at, "kind": "town", "ref": null, "id": -1 - int(t.index), 
				"town": int(t.index), "score": s}
	return best















func _town_step(team: int, free: Array) -> int:
	if net == null or net.towns.is_empty():
		_town_taker.erase(team)
		return 0
	var half: float = maxf(float(game.arena.half), 1.0)
	var tb: = _town_objective(team, cmd._team_centre(team), half, TOWN_THREAT_MAX)
	if tb.is_empty():



		var was0: Dictionary = _town_taker.get(team, {})
		var done = instance_from_id(int(was0.get("sid", 0)))
		var ti0: = int(was0.get("town", -1))
		if done != null and is_instance_valid(done) and done is Squad\
		and String(done.name).contains("_Party") and free.has(done)\
		and ti0 >= 0 and ti0 < net.towns.size() and int(net.towns[ti0].holder) == team:
			_rejoin(team, done)
		_town_taker.erase(team)
		return 0
	var ti: = int(tb.town)
	var at: Vector3 = tb.at
	var sq = null
	var was: Dictionary = _town_taker.get(team, {})


	if int(was.get("town", -1)) == ti or not was.is_empty():
		var o = instance_from_id(int(was.get("sid", 0)))






		if o != null and is_instance_valid(o) and free.has(o)\
		and not (o.alive() as Array).is_empty()\
		and not (force != null and force.out_with_group(o))\
		and not (pressure and force != null and force.holds_section(o))\
		and not (RtsForce.gather_fix and stuck_out(o)):
			sq = o
	if sq == null:
		var loose: = _unheld(free)


		if loose.size() >= 2:
			sq = cmd._nearest(loose, at)
		else:




			var pool: Array = []
			for q in free:
				if is_instance_valid(q) and not is_picket(team, q)\
				and not (force != null and force.holds_section(q))\
				and not (q.alive() as Array).is_empty():
					pool.append(q)
			sq = _detach_party(team, pool, at, "two men sent to take the %s at (%d,%d)" % [
				net.town_word().to_lower(), roundi(at.x), roundi(at.z)], 2)
		if sq == null:
			_town_taker.erase(team)
			return 0
	free.erase(sq)
	if force != null:
		force.release(sq)
	var sid: int = sq.get_instance_id()
	var st: Dictionary = cmd._plan.get(sid, {})
	var same: bool = int(st.get("task", -1)) == RtsCommander.Task.CAPTURE\
	and int(st.get("town", -1)) == ti


	var going: bool = same and (sq.cmd == Squad.Cmd.MOVE or sq.cmd == Squad.Cmd.HOLD
		or sq.cmd == Squad.Cmd.CAPTURE)\
		and (sq.cmd_at as Vector3).distance_to(at) < 1.0
	if not going:








		for m in sq.alive():
			if SoldierBrain.posts(m.stance):
				m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
			if m.has_order():
				m.clear_order()
		cmd._assign(sq, {"at": at, "task": RtsCommander.Task.CAPTURE, 
			"score": 99.0, "ref": null, "ring": true})
	cmd._plan[sid] = {"task": RtsCommander.Task.CAPTURE, "at": at, 
		"since": float(st.get("since", cmd._now())) if same else cmd._now(), 
		"town": ti}
	if not same:
		_note[team] = "taking the %s at (%d,%d)" % [net.town_word().to_lower(), 
			roundi(at.x), roundi(at.z)]
		cmd._last_note[team] = String(_note[team])
	_town_taker[team] = {"sid": sid, "town": ti}
	return 1







const POINT_PULL: = 0.45





var _pickets: = {}




const PICKET_MEN: = 12


const BINDING_SHARE: = 0.5



const PAIR_THREAT: = 0.5

const TIGHT_MEN: = 6.0





const PAIR_MEN: = 12

static var first_party_on: bool = not UserArgs.args.has("--oldfirstparty")

const FIRST_PARTY_MEN: = 4
















static var party_sections_on: bool = UserArgs.args.has("--partysections")






const OWN_PULL: = 0.25
static var own_point_on: bool = not UserArgs.args.has("--oldownpoint")




const PAIR_COOL: = 90.0


var _party_lost: = {}



const PICKET_AWAY: = 120.0










const HOT_R: = 90.0
const HOT_TIME: = 180.0
const QUIET_TIME: = 45.0


var _theirs_at: = {}
var _quiet: = {}

var _away: = {}



const HOLD_KEEP: = 0.4
const GOING_KEEP: = 0.2





func _picket_squads(team: int, free: Array) -> Array:
	var out: Array = []
	var mine: Dictionary = _pickets.get(team, {})
	for k in mine.keys():
		var o = instance_from_id(int(mine[k]))
		if o == null or not is_instance_valid(o) or (o.alive() as Array).is_empty():
			mine.erase(k)
			var lost: Dictionary = _party_lost.get(team, {})
			lost[int(k)] = cmd._now()
			_party_lost[team] = lost
			continue
		if free.has(o) and not (force != null and force.out_with_group(o)):
			out.append(o)
	return out







func _rejoin(team: int, sq) -> void :
	var men: Array = sq.alive()
	if men.is_empty():
		return
	var cap: int = maxi(int(game.cfg.units_per_squad), 1)
	var at: Vector3 = sq.centre()
	var best = null
	for pool in [force.forming_sections(team) if force != null else [], cmd._my_squads(team)]:
		var best_d: = INF
		for q in pool:
			if q == sq or not is_instance_valid(q) or is_picket(team, q) or q.in_contact():
				continue
			var n: int = (q.alive() as Array).size()
			if n < RtsForce.SECTION_MIN_MEN or n + men.size() > cap:
				continue
			var d: float = (q.centre() as Vector3).distance_to(at)
			if d < best_d:
				best_d = d
				best = q
		if best != null:
			break
	if best == null:
		return
	for m in men:
		game.transfer_man(m, best)
	cmd._last_note[team] = "the picket off a quiet point back to its section"





func _thin_picket(team: int, sq, pt):
	var men: Array = sq.alive()
	if men.size() <= PICKET_KEEP:
		return null
	var at: Vector3 = pt.at
	var cands: Array = []
	for m in men:
		if m == sq.leader or m.suspended or m.body == null or m.body.stowed():
			continue
		cands.append(m)
	if cands.size() < PICKET_KEEP:
		return null
	cands.sort_custom( func(a, b) -> bool:
		return a.body.global_position.distance_squared_to(at)\
		< b.body.global_position.distance_squared_to(at))
	return party_of(team, cands.slice(0, PICKET_KEEP), at, 
		"the picket on a quiet point down to %d, the rest back to the army" % PICKET_KEEP)





func point_quiet(team: int, pt) -> bool:
	if int(pt.holder) != team or pt.being_taken():
		return false
	var i: = int(pt.index)
	var now: float = cmd._now()
	if now - float((_theirs_at.get(team, {}) as Dictionary).get(i, -9999.0)) < HOT_TIME:
		return false
	if now - float((_party_lost.get(team, {}) as Dictionary).get(i, -9999.0)) < HOT_TIME:
		return false
	return cmd.threat_at(cmd.intel(team), pt.at, HOT_R) < PAIR_THREAT




func _point_hot(team: int, pt, intel: Array, theirs_any: bool, now: float) -> bool:
	if theirs_any or pt.being_taken():
		return true
	var i: = int(pt.index)
	if now - float((_theirs_at.get(team, {}) as Dictionary).get(i, -9999.0)) < HOT_TIME:
		return true
	if now - float((_party_lost.get(team, {}) as Dictionary).get(i, -9999.0)) < HOT_TIME:
		return true
	return cmd.threat_at(intel, pt.at, HOT_R) >= PAIR_THREAT



func picket_of(team: int, i: int):
	var mine: Dictionary = _pickets.get(team, {})
	if not mine.has(i):
		return null
	var o = instance_from_id(int(mine[i]))
	if o == null or not is_instance_valid(o) or (o.alive() as Array).is_empty():
		return null
	return o


func is_picket(team: int, sq) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false




	if _is_town_taker(team, sq) or RtsDrops.is_taker(team, sq):
		return true
	var id: int = sq.get_instance_id()
	var mine: Dictionary = _pickets.get(team, {})
	for k in mine:
		if int(mine[k]) == id:
			return true
	return false




func _quiet_picket_keeps(team: int) -> bool:
	return quiet_picket_on and cmd._men(team) >= RtsSettings.i().ai_core_men + CORE_OVER



func is_scout(team: int, sq) -> bool:
	return cmd.scout != null and cmd.scout.is_scout(team, sq)




func picket_men(team: int) -> int:
	var n: = 0
	var mine: Dictionary = _pickets.get(team, {})
	for k in mine:
		var o = instance_from_id(int(mine[k]))
		if o != null and is_instance_valid(o):
			n += (o.alive() as Array).size()
	return n




func men_tight(team: int) -> bool:
	if net == null or not SupplyNet.manpower_enabled():
		return false
	return net.men(team) < TIGHT_MEN




func points_held(team: int) -> Array:
	var ours: = 0
	var theirs: = 0
	if net != null and net.points != null:
		for pt in net.points.points:
			if int(pt.holder) == team:
				ours += 1
			elif int(pt.holder) >= 0:
				theirs += 1
	return [ours, theirs]






func point_pull(team: int) -> float:
	var h: = points_held(team)
	var extra: = 0.0
	if int(h[1]) > int(h[0]):
		extra += 0.25
	if men_tight(team):
		extra += 0.15


	var cq: = RtsConquest.of(game)
	if cq != null:
		extra += cq.ai_pull(team)
	return extra




const WORTH_PULL: = 0.3

































func _points_plan(team: int, p: CommanderPersonality, free: Array, pickets: Array, 
		pool0: Array) -> int:
	var pts = net.points if net != null else null
	if pts == null or pts.points.is_empty():
		_pickets.erase(team)
		return 0
	var mine: Dictionary = _pickets.get(team, {})
	_pickets[team] = mine
	var intel = cmd.intel(team)
	var half: float = maxf(float(game.arena.half), 1.0)
	var here: Vector3 = cmd._team_centre(team)
	var h: = points_held(team)







	var binding: bool = SupplyNet.manpower_enabled()\
	and net.men(team) < net.men_max(team) * BINDING_SHARE
	var behind: bool = int(h[1]) > int(h[0])
	var want_n: = 1 + cmd._men(team) / PICKET_MEN
	if binding:
		want_n += 1
	if men_tight(team):
		want_n += 1
	if behind:
		want_n += 1


	var cq: = RtsConquest.of(game)
	if cq != null:
		want_n = maxi(want_n, cq.want_flags(team))
	want_n = clampi(want_n, 1, pts.points.size())
	want_n = FLAGS_FIRST.want(p, want_n, pts.points.size())




	var open_n: = 0
	for opt in pts.points:
		if int(opt.holder) < 0:
			open_n += 1
	want_n = preload("res://scripts/logistics/general_push.gd").flags_wanted(team, want_n, int(h[0]), open_n)




	var wait_group: bool = force != null and force.short_of(team) > 0\
	and not binding and not behind\
	and not (cq != null and (cq.bleed[clampi(team, 0, cq.bleed.size() - 1)] > 0.0 or cq.held(team) < cq.want_flags(team)))
	if FLAGS_FIRST.on(p):
		wait_group = false
	var now: float = cmd._now()
	var theirs_at: Dictionary = _theirs_at.get(team, {})
	_theirs_at[team] = theirs_at
	var quiet: Dictionary = _quiet.get(team, {})
	_quiet[team] = quiet
	for pt in pts.points:
		if int(pt.holder) >= 0 and int(pt.holder) != team:
			theirs_at[int(pt.index)] = now
	var own_first: bool = own_point_on and int(game.cfg.teams) > 2 and int(h[0]) == 0\
	and CapturePoints.three_sided(game)
	var ranked: Array = []
	for pt in pts.points:
		EXP_GEN.saw_flag(cmd, team, pt)
		var i: = int(pt.index)
		var ours: bool = int(pt.holder) == team


		if preload("res://scripts/logistics/general_push.gd").leaves_to_attack(team, int(pt.holder)):
			continue
		var threat: float = _point_threat(team, intel, pt.at)






		if not ours and threat >= TOWN_THREAT_MAX and ( not mine.has(i)
				or not (_picket_on(mine[i], pt) or _party_presses(team, mine[i], pt, threat))):
			continue


		if not mine.has(i) and force != null and force.targets_point(team, i):
			continue


		if ours and not _point_hot(team, pt, intel, int(h[1]) > 0, now):
			if not quiet.has(i):
				quiet[i] = now


			var keep: bool = mine.has(i) and _quiet_picket_keeps(team)
			if mine.has(i) and FLAGS_FIRST.on(p):
				keep = true
			if EXP_GEN.keeps_flag(team):
				keep = true
			if mine.has(i) and EXP_GEN.keeps_section(team):
				keep = true
			if not keep and not (mine.has(i) and now - float(quiet[i]) < QUIET_TIME):
				continue
		else:
			quiet.erase(i)
		var sc: float = - here.distance_to(pt.at) / half + POINT_PULL - threat * 0.15


		sc += WORTH_PULL * (float(pts.worth(pt, team)) - 1.0)




		if int(pt.town) >= 0:
			sc += TOWN_PULL
		if ours:
			sc += HOLD_KEEP
		if mine.has(i):
			sc += GOING_KEEP

		if own_first and _own_point(team, pt):
			sc += OWN_PULL
		sc += EXP_GEN.flank_pull(self, team, pt)
		sc += EXP_GEN.middle_pull(self, team, pt)
		ranked.append([sc, pt, threat])
	ranked.sort_custom( func(a, b) -> bool: return float(a[0]) > float(b[0]))
	var wanted: = {}
	for k in mini(want_n, ranked.size()):
		wanted[int((ranked[k][1]).index)] = ranked[k]

	for i in mine.keys():
		if wanted.has(int(i)):
			continue
		var o = instance_from_id(int(mine[i]))
		mine.erase(i)
		if o != null and is_instance_valid(o) and pickets.has(o):

			var j: = _redirect(team, o, int(i), wanted, mine) if int(h[0]) == 0 else -1
			if j >= 0:
				mine[j] = o.get_instance_id()
				continue
			cmd._release_line(o)
			pickets.erase(o)
			_rejoin(team, o)
			if not (o.alive() as Array).is_empty():
				free.append(o)
	var committed: = 0
	var made: = false
	for i in wanted:
		var e: Array = wanted[i]
		var pt = e[1]
		var sq = null
		if mine.has(i):
			var o = instance_from_id(int(mine[i]))
			if o != null and is_instance_valid(o) and pickets.has(o):
				sq = o



		var away: Dictionary = _away.get(team, {})
		if sq != null or not mine.has(i):
			away.erase(i)
		elif not away.has(i):
			away[i] = cmd._now()
		elif cmd._now() - float(away[i]) > PICKET_AWAY:
			mine.erase(i)
			away.erase(i)
		_away[team] = away
		if sq == null and mine.has(i):
			continue
		if sq == null:
			if made or (wait_group and not mine.is_empty()):
				continue
			sq = _point_party(team, p, pt, float(e[2]), free, pool0)
			if sq == null:
				continue
			made = true
			mine[i] = sq.get_instance_id()
			free.erase(sq)
			if force != null:
				force.release(sq)

		if not EXP_GEN.standing_off(team, sq) and not EXP_GEN.on_station(team, pt) and _stuck_party(team, sq, pt):
			mine.erase(i)
			if pickets.has(sq):
				cmd._release_line(sq)
				pickets.erase(sq)
			_rejoin(team, sq)
			if not (sq.alive() as Array).is_empty():
				free.append(sq)
			continue
		EXP_GEN.picket_relief(self, team, sq, pt, free)

		if picket_thin_on and quiet.has(i) and now - float(quiet[i]) >= QUIET_TIME and not EXP_GEN.keeps_section(team):
			var kept = _thin_picket(team, sq, pt)
			if kept != null:
				mine[i] = kept.get_instance_id()
				pickets.erase(sq)
				cmd._release_line(sq)
				if (sq.alive() as Array).size() >= RtsForce.SECTION_MIN_MEN:
					free.append(sq)
				else:
					_rejoin(team, sq)
				sq = kept
		if EXP_GEN.standoff_order(self, team, sq, pt):
			committed += 1
			continue
		if EXP_GEN.storms_flag(self, team, sq, pt):
			committed += 1
			continue
		_order_picket(team, sq, pt)
		committed += 1
	_short[team] = maxi(wanted.size() - committed, 0)
	return committed








var _short: = {}


func points_short(team: int) -> int:
	return int(_short.get(team, 0))








func _point_party(team: int, p: CommanderPersonality, pt, threat: float, free: Array, 
		pool0: Array):


	var open_flag: bool = int(pt.holder) < 0 or int(pt.holder) == team\
	or pt.sees(team)
	var lost_t: float = float((_party_lost.get(team, {}) as Dictionary).get(
		int(pt.index), -9999.0))




	var opened: bool = cmd._bases(team) >= 2 or cmd._men(team) >= PAIR_MEN\
	or (cmd._bases(team) >= 1 and not _ground_open(team, p))

	if RtsConquest.of(game) != null:
		opened = true








	elif first_party_on and int(points_held(team)[0]) == 0\
	and (party_sections_on or (_pickets.get(team, {}) as Dictionary).is_empty()):
		opened = false

	var stand = EXP_GEN.standoff_party(self, team, pt, pool0)
	if stand != null:
		return stand
	if not (_pickets.get(team, {}) as Dictionary).has(int(pt.index)) and cmd._now() - lost_t >= PAIR_COOL:
		var mid4 = EXP_GEN.middle_four(self, team, pt, pool0)
		if mid4 != null:
			return mid4
	if EXP_GEN.middle_section(self, team, pt) and cmd._now() - lost_t >= PAIR_COOL:
		var mid_party = EXP_GEN.section_for(self, team, pt, free)
		if mid_party != null:
			return mid_party
	if FLAGS_FIRST.on(p) and EXP_GEN.keeps_flag(team) and int(pt.holder) == team:
		return FLAGS_FIRST.party(self, team, pt, free)
	if FLAGS_FIRST.on(p) and EXP_GEN.lost_lately(cmd, team, pt):
		return FLAGS_FIRST.party(self, team, pt, free)
	if FLAGS_FIRST.on(p) and not EXP_GEN.pairs_to_open(team, open_flag, threat < PAIR_THREAT):
		return FLAGS_FIRST.party(self, team, pt, free) if cmd._now() - lost_t >= PAIR_COOL else null
	if threat < PAIR_THREAT and open_flag and cmd._now() - lost_t >= PAIR_COOL and opened:






		var binds: bool = cmd.brain != null\
		and SupplyNet.manpower_enabled() and net.men(team) < net.men_max(team) * BINDING_SHARE
		var pool: Array = []
		for q in pool0:
			if is_instance_valid(q) and not (q.alive() as Array).is_empty()\
			and not is_picket(team, q) and not is_scout(team, q)\
			and not (force != null and (force.out_with_group(q) if binds
					else force.holds_section(q))):
				pool.append(q)




		var pair = _detach_party(team, pool, pt.at, 
			"two men sent to take point %s at (%d,%d)" % [String(pt.letter), 
				roundi(pt.at.x), roundi(pt.at.z)], 2 if binds else 5)
		if pair != null:
			return pair
	var loose: = _unheld(free)
	if loose.size() < 2:
		return null
	var calm: Array = []
	for q in loose:
		if not q.in_contact() and not is_picket(team, q) and not _is_town_taker(team, q):
			calm.append(q)



	if first_party_on and RtsConquest.of(game) == null and int(points_held(team)[0]) == 0\
	and (party_sections_on or (_pickets.get(team, {}) as Dictionary).is_empty()):
		var big = null
		var big_n: = 0
		for q in calm:
			var n: int = (q.alive() as Array).size()
			if n > big_n:
				big = q
				big_n = n
		if big != null and big_n >= FIRST_PARTY_MEN:
			return big
	return cmd._nearest(calm, pt.at)




func _own_point(team: int, pt) -> bool:
	var sp: Array = game.arena.spawns
	if team < 0 or team >= sp.size():
		return false
	var at: Vector3 = pt.at
	var mine: = Vector2(at.x - (sp[team] as Vector3).x, at.z - (sp[team] as Vector3).z).length()
	for u in mini(sp.size(), int(game.cfg.teams)):
		if u == team or ThreeSides.is_out(u):
			continue
		if Vector2(at.x - (sp[u] as Vector3).x, at.z - (sp[u] as Vector3).z).length() < mine * CapturePoints.HOME_CLEAR:
			return false
	return true




func _is_town_taker(team: int, q) -> bool:
	var tt: Dictionary = _town_taker.get(team, {})
	return not tt.is_empty() and q != null and is_instance_valid(q)\
	and int(tt.get("sid", 0)) == q.get_instance_id()






func _order_picket(team: int, sq, pt) -> void :
	var sid: int = sq.get_instance_id()
	var i: = int(pt.index)
	var st: Dictionary = cmd._plan.get(sid, {})
	var same: bool = int(st.get("task", -1)) == RtsCommander.Task.CAPTURE\
	and int(st.get("point", -1)) == i
	var going: bool = same and sq.cmd == Squad.Cmd.CAPTURE\
	and (sq.cmd_at as Vector3).distance_to(pt.at) < 1.0
	if not going:



		for m in sq.alive():
			if SoldierBrain.posts(m.stance):
				m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
			if m.has_order():
				m.clear_order()
		cmd._assign(sq, {"at": pt.at, "task": RtsCommander.Task.CAPTURE, 
			"score": 99.0, "ref": null, "ring": true})
	var line: = _defend_ring(sq, pt)
	cmd._plan[sid] = {"task": RtsCommander.Task.CAPTURE, "at": pt.at, 
		"since": float(st.get("since", cmd._now())) if same else cmd._now(), 
		"point": i, "line": line, "line_ref": null}
	if not same:
		_note[team] = "%s point %s at (%d,%d) with %d men" % [
			"holding" if int(pt.holder) == team else "taking", String(pt.letter), 
			roundi(pt.at.x), roundi(pt.at.z), (sq.alive() as Array).size()]
		cmd._last_note[team] = String(_note[team])













const STUCK_TIME: = 60.0
const STUCK_GAIN: = 10.0
const STUCK_MOVE: = 20.0

var _stuck: = {}




func _point_threat(team: int, contacts: Array, at: Vector3) -> float:
	var t: float = cmd.threat_at(contacts, at, 40.0)
	if RtsIntel.post_memory and cmd.brain != null:
		t = maxf(t, RtsEstimator.men_equiv(cmd.brain.intel.near(team, at, 40.0).mix))
	return t









static var party_press_on: bool = UserArgs.args.has("--partypress")
const PRESS_ODDS: = 2.0
const PRESS_KEEP: = 1.3

var _pressed: = {}


func _party_presses(team: int, id, pt, threat: float) -> bool:
	if not party_press_on:
		return false
	var o = instance_from_id(int(id))
	if o == null or not is_instance_valid(o):
		return false
	var n: int = (o.alive() as Array).size()


	var pressing: bool = int(_pressed.get(int(id), -1)) == int(pt.index)
	if n < FIRST_PARTY_MEN or float(n) < threat * (PRESS_KEEP if pressing else PRESS_ODDS):
		if pressing:
			_pressed.erase(int(id))
		return false
	if int(_pressed.get(int(id), -1)) != int(pt.index):
		_pressed[int(id)] = int(pt.index)
		if UserArgs.args.has("--log"):
			print("[points] %s's party of %d presses on to %s: %.1f known there" % [
				Game.TEAM_NAME[clampi(team, 0, Game.TEAM_NAME.size() - 1)], n, String(pt.letter), threat])
	return true








static var party_redirect_on: bool = UserArgs.args.has("--partyredirect")


func _redirect(team: int, o, from_i: int, wanted: Dictionary, mine: Dictionary) -> int:
	if not party_redirect_on or (o.alive() as Array).size() < FIRST_PARTY_MEN:
		return -1
	var here: Vector3 = o.centre()
	var best: = -1
	var best_d: = INF
	for j in wanted:
		if mine.has(j):
			continue
		var d: float = here.distance_to((wanted[j][1]).at)
		if d < best_d:
			best_d = d
			best = int(j)
	if best >= 0 and UserArgs.args.has("--log"):
		var pts = net.points.points
		print("[points] %s's party of %d, called off %s, goes for %s (%d m)" % [
			Game.TEAM_NAME[clampi(team, 0, Game.TEAM_NAME.size() - 1)], (o.alive() as Array).size(), 
			String(pts[from_i].letter) if from_i >= 0 and from_i < pts.size() else "?", 
			String((wanted[best][1]).letter), roundi(best_d)])
	return best



func _picket_on(id, pt) -> bool:
	var o = instance_from_id(int(id))
	return o != null and is_instance_valid(o)\
	and (o.centre() as Vector3).distance_to(pt.at) <= Squad.CAPTURE_CLOSE











static var far_contact_on: bool = not UserArgs.args.has("--oldfarcontact")
const CONTACT_NEAR: = 90.0
const CONTACT_FLAG: = 60.0
const FAR_STUCK_TIME: = 15.0

var far_walked: = 0

var far_marked: = 0



const FAR_MARK_S: = 5.0





func _far_mark(sq, flag: Vector3, d: float) -> void :
	sq.far_n = -1
	if not far_contact_on or d <= Squad.CAPTURE_CLOSE or sq.known.is_empty() or _held_by_contact(sq, flag):
		return
	sq.far_n = sq.known.size()
	sq.far_until = sq._now() + FAR_MARK_S
	far_marked += 1



func _held_by_contact(sq, flag: Vector3) -> bool:
	if not sq.in_contact():
		return false
	if not far_contact_on:
		return true
	var c: Vector3 = sq.centre()
	for k in sq.known:
		var e: Dictionary = sq.known[k]
		if not e.has("pos"):
			continue
		var p: Vector3 = e.pos
		if c.distance_to(p) <= CONTACT_NEAR or flag.distance_to(p) <= CONTACT_FLAG:
			return true
	for m in sq.alive():
		if m.body != null and is_instance_valid(m.body) and float(m.body.suppression) >= Squad.CALM_SUPPRESSION:
			return true
	return false


func _stuck_party(team: int, sq, pt) -> bool:
	for k in _stuck.keys():
		if not is_instance_id_valid(int(k)):
			_stuck.erase(k)
	var sid: int = sq.get_instance_id()
	var now: float = cmd._now()
	var c: Vector3 = sq.centre()
	var d: float = c.distance_to(pt.at)
	_far_mark(sq, pt.at, d)
	var e: Dictionary = _stuck.get(sid, {})
	if d <= Squad.CAPTURE_CLOSE or e.is_empty() or int(e.get("point", -1)) != int(pt.index):
		_stuck[sid] = {"point": int(pt.index), "best": d, "pos": c, "t": now, "kicked": false}
		return false


	if _held_by_contact(sq, pt.at) or d < float(e.best) - STUCK_GAIN\
	or c.distance_to(e.pos) > STUCK_MOVE:
		e.best = minf(float(e.best), d)
		e.pos = c
		e.t = now
		return false
	var far: bool = far_contact_on and sq.in_contact()
	var stuck_wait: float = FAR_STUCK_TIME if far else STUCK_TIME
	if now - float(e.t) < stuck_wait:
		return false
	if bool(e.kicked):
		_stuck.erase(sid)
		_note[team] = "point %s's party stuck %dm off -- back to the army" % [
			String(pt.letter), roundi(d)]
		cmd._last_note[team] = String(_note[team])
		return true
	e.kicked = true
	e.t = now
	for m in sq.alive():
		if m.dig_cell != SoldierBrain.NO_CELL:
			m.stop_digging()
		if SoldierBrain.posts(m.stance):
			m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)



		var from: Vector3 = m.body.global_position
		var dir: = Vector3(pt.at.x - from.x, 0.0, pt.at.z - from.z)
		var stop: Vector3 = pt.at - dir.normalized() * (Squad.CAPTURE_CLOSE * 0.6)\
		if dir.length() > Squad.CAPTURE_CLOSE else pt.at
		m.take_order(stop, null, 6.0)
	if far:
		far_walked += 1
	_note[team] = "point %s's party stood %dm off for %ds%s -- walked on" % [
		String(pt.letter), roundi(d), int(stuck_wait), " with nothing of theirs near" if far else ""]
	cmd._last_note[team] = String(_note[team])
	return false










func _defend_ring(sq, pt) -> bool:
	if not SoldierBrain.stances_on:
		return false
	var any: = false
	for m in sq.alive():
		if not m.has_order() or m.build_ordered:
			continue
		if Vector2(m.order_at.x - pt.at.x, m.order_at.z - pt.at.z).length()\
		> Squad.CAPTURE_RING + 0.6:
			continue
		any = true
		if not SoldierBrain.posts(m.stance):
			m.set_stance(cmd.post_stance(int(sq.team), pt.at))
	return any
























const STILL_GAIN: = 10.0
const STILL_MOVE: = 20.0


var _still: = {}




var _stuck_out: = {}
var _let_n: = {}

static var stuck_log: = UserArgs.args.has("--stucklog")

static var pad_log: = UserArgs.args.has("--padlog")








static var pad_pair_on: = not UserArgs.args.has("--oldpadpair")


const PAD_PAIR_FROM: = 4
const PAD_HANDS: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.SUPPORT, 
	SoldierClass.Kind.ROCKET, SoldierClass.Kind.ENGINEER]

static var pad_pairs_n: = 0


var stuck_seen: = {}
var stuck_let: = {}




func stuck_out(sq) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false
	var t = _stuck_out.get(sq.get_instance_id())
	if t == null:
		return false
	return _still_now() - float(t) < _out_for(sq.get_instance_id())



func _out_for(sid: int) -> float:
	var n: int = clampi(int(_let_n.get(sid, 1)), 1, 4)
	return maxf(RtsSettings.i().ai_stuck_wait, 10.0) * float(1 << (n - 1))





func _still_now() -> float:
	return force._sim() if force != null else cmd._now()




func _watch_still(team: int) -> Array:
	var out: Array = []
	var act: bool = RtsForce.gather_fix
	if not act and not still_stat:
		return out
	var now: float = _still_now()
	var wait: float = maxf(RtsSettings.i().ai_stuck_wait, 10.0)
	for k in _still.keys():
		if not is_instance_id_valid(int(k)):
			_still.erase(k)
	for k in _stuck_out.keys():
		if not is_instance_id_valid(int(k)) or now - float(_stuck_out[k]) > _out_for(int(k)) * 2.0:
			_stuck_out.erase(k)
	for k in _let_n.keys():
		if not is_instance_id_valid(int(k)):
			_let_n.erase(k)
	var asm: Vector3 = force.forming_assembly(team) if force != null else Vector3.INF
	var walking: = {}
	var forming: Array = force.forming_sections(team) if force != null else []
	for sq in cmd._my_squads(team):
		var sid: int = sq.get_instance_id()





		var owner: = "" if not Squad._walks_to(int(sq.cmd)) or (sq.alive() as Array).is_empty()\
		or sq.centre_below() else _still_owner(team, sq, forming)
		if owner == "":
			_still.erase(sid)
			continue
		var goal: Vector3 = sq.cmd_at
		var c: Vector3 = sq.centre()
		var d: = Vector2(c.x - goal.x, c.z - goal.z).length()


		if d <= Squad.CAPTURE_CLOSE or (owner == "group" and asm != Vector3.INF
				and Vector2(c.x - asm.x, c.z - asm.z).length() <= RtsForce.GATHER_R):
			_still.erase(sid)
			continue
		walking[sid] = true
		var e: Dictionary = _still.get(sid, {})
		if e.is_empty()\
		or Vector2((e.at as Vector3).x - goal.x, (e.at as Vector3).z - goal.z).length()\
		> Squad.THERE_SAME:
			_still[sid] = {"team": team, "at": goal, "best": d, "pos": c, "t": now, "k": -1.0, 
				"d": d, "n": (sq.alive() as Array).size()}
			continue
		e.d = d
		e.n = (sq.alive() as Array).size()
		if sq.in_contact() or d < float(e.best) - STILL_GAIN\
		or c.distance_to(e.pos as Vector3) > STILL_MOVE:
			e.best = minf(float(e.best), d)
			e.pos = c
			e.t = now
			e.k = -1.0
			continue
		if not act or now - float(e.t) < wait:
			continue


		if float(e.k) >= 0.0 and now - float(e.k) < wait:
			continue
		e.k = now
		var who: = _still_job(team, sq)
		stuck_seen[team] = int(stuck_seen.get(team, 0)) + 1
		print("[stuck] %s %s %s (%d men, %s) %dm off its point, still for %ds -- let go" % [
			_clock(), Game.TEAM_NAME[team], sq.name, (sq.alive() as Array).size(), who, 
			roundi(d), roundi(now - float(e.t))])
		if stuck_log:
			_dump_still(sq)
		_unstick(sq)
		_stuck_out[sid] = now
		_let_n[sid] = int(_let_n.get(sid, 0)) + 1
		stuck_let[team] = int(stuck_let.get(team, 0)) + 1
		out.append(sq)
	if still_stat:
		_still_stat(team, now, walking)
	return out







static var still_stat: = UserArgs.args.has("--stillstat")
var _stat_t: = {}


func _still_stat(team: int, now: float, walking: Dictionary) -> void :
	if now - float(_stat_t.get(team, - INF)) < 60.0:
		return
	_stat_t[team] = now
	var n: = 0
	var s60: = 0
	var s300: = 0
	var m300: = 0
	var closed: = 0.0
	var paired: = 0
	for sid in walking:
		var e: Dictionary = _still.get(sid, {})
		if e.is_empty():
			continue
		n += 1
		var age: float = now - float(e.t)
		if age >= 60.0:
			s60 += 1
		if age >= 300.0:
			s300 += 1
			m300 += int(e.n)
		if e.has("d_stat"):
			closed += float(e.d_stat) - float(e.d)
			paired += 1
		e.d_stat = e.d
	print("[stillstat] %s %s dealt=%d still60=%d still300=%d men300=%d closed=%.1f m/min" % [
		_clock(), Game.TEAM_NAME[team], n, s60, s300, m300, 
		closed / float(paired) if paired > 0 else 0.0])






func _let_go(team: int, sq) -> void :
	if force != null:
		force.drop_section(team, sq, "it stood still")
	var sk: Dictionary = cmd._stakes.get(team, {})
	if sk.get("sq") == sq:
		sk["sq"] = null
	for pid in _pad_crew.keys():
		if _pad_crew[pid] == sq:
			_pad_crew.erase(pid)
	if _work_party.get(team) == sq:
		_work_party.erase(team)
	if _is_town_taker(team, sq):
		_town_taker.erase(team)



	if String(sq.name).contains("_Party"):
		_rejoin(team, sq)






func _still_owner(team: int, sq, forming: Array) -> String:
	var task: = int((cmd._plan.get(sq.get_instance_id(), {}) as Dictionary).get("task", -1))
	var T: = RtsCommander.Task
	if forming.has(sq) and task == T.MUSTER:
		return "group"
	var sk: Dictionary = cmd._stakes.get(team, {})
	if sk.get("sq") == sq and (task == T.SCOUT or task == T.DIG):
		return "stake"
	if task == T.DIG:
		for pid in _pad_crew:
			if _pad_crew[pid] == sq:
				var pad = instance_from_id(int(pid))
				if pad != null and is_instance_valid(pad) and not bool(pad.built):
					return "pad"
		if _work_party.get(team) == sq:
			return "work"
	if task == T.CAPTURE and _is_town_taker(team, sq):
		return "town"
	if task == T.CAPTURE and RtsDrops.is_taker(team, sq):
		return "drop"
	return ""



func _still_job(team: int, sq) -> String:
	var st: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
	var task: = "-"
	if st.has("task"):
		task = String(RtsCommander.TASK_NAME[int(st.task)])
	if force != null and force.holds_section(sq):
		return "%s, a battle group's" % task
	var sk: Dictionary = cmd._stakes.get(team, {})
	if sk.get("sq") == sq:
		return "%s, the stake walk" % task
	for pid in _pad_crew:
		if _pad_crew[pid] == sq:
			return "%s, a pad's crew" % task
	if _is_town_taker(team, sq):
		return "%s, the town step's" % task
	return task





func _unstick(sq) -> void :
	for m in sq.alive():
		if m.suspended or m.body == null or m.body.downed or m.body.carrier != null:
			continue
		if m.dig_cell != SoldierBrain.NO_CELL:
			m.stop_digging()
		if SoldierBrain.posts(m.stance):
			m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
		if m.has_order():
			m.clear_order()
		m._advance_hold = 0.0
		m._force_repath = true




func _dump_still(sq) -> void :
	var dr = sq.drill
	print("[stuck]   squad cmd %s plan %s at (%d,%d) leader %s garrison %s drill %s" % [
		Squad.CMD_NAME[int(sq.cmd)] if int(sq.cmd) < Squad.CMD_NAME.size() else str(sq.cmd), 
		sq.plan_name(), roundi((sq.cmd_at as Vector3).x), roundi((sq.cmd_at as Vector3).z), 
		sq.leader.body.name if sq.leader != null and is_instance_valid(sq.leader) else "-", 
		str(sq.garrison), "-" if dr == null else "march %s firm %s ride %d" % [
			str(dr.marching()), str(dr.firm), int(dr.ride)]])
	for m in sq.alive():
		var b = m.body
		var p: Vector3 = b.global_position
		var solid: = false
		if m.map != null and m.map.covers(p):
			solid = m.map.is_solid_world(p)
		print("[stuck]   %s %s (%.1f,%.1f,%.1f) %s why=%s order=%s/%s house=%s build=%s dig=%s stance=%d susp=%s cp=%s moving=%s path=%d/%d pend=%s goal=%s fails=%d hold=%.1f garr=%s trench=%s gun=%s walks=%s solid=%s v=%.2f" % [
			b.name, SoldierClass.Kind.keys()[b.cls.kind], p.x, p.y, p.z, m.state_name(), m._why, 
			str(m.has_order()), "-" if m.order_at == Vector3.INF else "%dm" % roundi(p.distance_to(m.order_at)), 
			"-" if m.order_house == null else str(m.order_house.get_class()), 
			str(m.build_ordered), str(m.dig_cell != SoldierBrain.NO_CELL), int(m.stance), 
			str(m.suspended), str(m.cp != null), str(b.is_moving()), int(b.path_index), b.path.size(), 
			str(m._path_pending_dest != Vector3.INF), 
			"-" if m._path_goal == Vector3.INF else "%dm" % roundi(p.distance_to(m._path_goal)), 
			int(m._path_fail_streak), float(m._advance_hold), str(m.garrisoned()), str(m.in_trench()), 
			str(b.on_gun != null), str(dr != null and dr.walks(m)), str(solid), b.velocity.length()])


func _clock() -> String:
	var t: = int(cmd._now()) if cmd != null else 0
	if force != null:
		t = int(force._sim())
	return "%d:%02d" % [t / 60, t % 60]






func points_summary(team: int) -> String:
	if net == null or net.points == null:
		return ""
	var mine: Dictionary = _pickets.get(team, {})
	var parts: = PackedStringArray()
	for i in mine:
		var o = instance_from_id(int(mine[i]))
		if o == null or not is_instance_valid(o) or int(i) >= net.points.points.size():
			continue
		var pt = net.points.points[int(i)]
		var st: Dictionary = cmd._plan.get(o.get_instance_id(), {})
		var w: = "go"
		if int(st.get("point", -1)) != int(i):
			w = "op"
		elif int(pt.holder) == team:
			w = "hold"
		parts.append("%s:%s%d" % [String(pt.letter), w, (o.alive() as Array).size()])
	var cqs: = ""
	var cq: = RtsConquest.of(game)
	if cq != null:
		cqs = " " + cq.summary(team)
	return " pk=" + (",".join(parts) if not parts.is_empty() else "-") + cqs








func _taker(team: int, obj: Dictionary, pool: Array):
	var f = obj.get("ref")
	if f == null or not is_instance_valid(f) or not (f is Fob):
		return null
	var base: Fob = f

	if base.built and base.hesco != null and base.team != team and cmd.ops != null:
		return _hesco_taker(team, base, pool)

	if SoldierBrain.struct_take_on and base.built and base.house != null and base.team != team:
		return _house_taker(team, base, pool)

	if not base.built or (base.bunker == null and base.dug == null) or base.team == team\
	or cmd.ops == null:
		return null
	var pick = null
	for sq in pool:
		var was: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
		if int(was.get("task", -1)) == RtsCommander.Task.CAPTURE\
		and was.get("ref") == base and not (sq.alive() as Array).is_empty():
			pick = sq
			break
	var fresh: bool = pick == null
	if fresh:
		pick = cmd._nearest(pool, base.global_position)
		if pick == null:
			return null
	var id: int = pick.get_instance_id()
	var st: Dictionary = cmd._plan.get(id, {})
	_off_own_targets(pick)
	if bool(st.get("in", false)):
		return pick














	const TAKER_NEAR: = 80.0
	var near: bool = (pick.centre() as Vector3).distance_to(base.global_position) < TAKER_NEAR
	var all_in: = false
	if near:
		var inside: int = cmd.ops._garrison_some(team, pick, 
			base.dug if base.dug != null else base.bunker, 1)
		all_in = inside >= (pick.alive() as Array).size()
	else:


		cmd._assign(pick, {"at": base.approach_point(pick.centre()) if Fob.fix_on()\
		else base.global_position, "task": RtsCommander.Task.CAPTURE, 
			"score": 99.0, "ref": base})
	cmd._plan[id] = {"task": RtsCommander.Task.CAPTURE, "at": base.global_position, 
		"since": float(st.get("since", cmd._now())), "ref": base, "in": all_in}
	if not fresh:
		return pick
	_note[team] = "taking their base at (%d,%d)" % [roundi(base.global_position.x), 
		roundi(base.global_position.z)]
	cmd._last_note[team] = String(_note[team])
	return pick







func _house_taker(team: int, base: Fob, pool: Array):
	var pick = null
	for sq in pool:
		var was: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
		if int(was.get("task", -1)) == RtsCommander.Task.CAPTURE\
		and was.get("ref") == base and not (sq.alive() as Array).is_empty():
			pick = sq
			break
	var fresh: bool = pick == null
	if fresh:
		pick = cmd._nearest(pool, base.global_position)
		if pick == null:
			return null
	var id: int = pick.get_instance_id()
	var st: Dictionary = cmd._plan.get(id, {})
	_off_own_targets(pick)
	cmd._assign(pick, {"at": base.global_position, "task": RtsCommander.Task.CAPTURE, "score": 99.0, "ref": base})
	cmd._plan[id] = {"task": RtsCommander.Task.CAPTURE, "at": base.global_position, 
		"since": float(st.get("since", cmd._now())), "ref": base, "in": base.in_capture_zone(pick.centre())}
	if fresh:
		_note[team] = "taking their base in the house at (%d,%d)" % [roundi(base.global_position.x), 
			roundi(base.global_position.z)]
		cmd._last_note[team] = String(_note[team])
	return pick






func _off_own_targets(sq) -> void :
	if not SoldierBrain.struct_take_on or sq == null or not is_instance_valid(sq):
		return
	for m in sq.alive():
		if m != null and bool(m._struct_auto) and m.attack_wall != null:
			m.clear_order(true)





func _hesco_taker(team: int, base: Fob, pool: Array):
	var pick = null
	for sq in pool:
		var was: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
		if int(was.get("task", -1)) == RtsCommander.Task.CAPTURE\
		and was.get("ref") == base and not (sq.alive() as Array).is_empty():
			pick = sq
			break
	var fresh: bool = pick == null
	if fresh:
		pick = cmd._nearest(pool, base.global_position)
		if pick == null:
			return null
	var id: int = pick.get_instance_id()
	var st: Dictionary = cmd._plan.get(id, {})
	_off_own_targets(pick)
	var inside: Vector3 = base.hesco.issue_point(pick.centre())
	cmd._assign(pick, {"at": inside, "task": RtsCommander.Task.CAPTURE, "score": 99.0, "ref": base})
	cmd._plan[id] = {"task": RtsCommander.Task.CAPTURE, "at": base.global_position, 
		"since": float(st.get("since", cmd._now())), "ref": base, "in": base.hesco.contains(pick.centre(), 0.0)}
	if fresh:
		_note[team] = "taking their base at (%d,%d)" % [roundi(base.global_position.x), 
			roundi(base.global_position.z)]
		cmd._last_note[team] = String(_note[team])
	return pick




const STAND_OFF: = 24.0




var _posts: = {}










func _post(team: int, sq, obj: Dictionary, i: int, n: int) -> Vector3:
	var posts: Dictionary = _posts.get(team, {})
	var at0: Vector3 = obj.at
	var key: = "%s@%d,%d" % [String(obj.kind), roundi(at0.x), roundi(at0.z)]
	var sid: int = sq.get_instance_id()
	var have: Dictionary = posts.get(sid, {})
	if String(have.get("key", "")) == key:
		return have.at
	var at: = _stand_off(at0, sq.centre(), i, n)
	posts[sid] = {"key": key, "at": at}
	_posts[team] = posts
	return at




const RING_TRIES: = 4














func _stand_off(at: Vector3, from: Vector3, i: int, n: int) -> Vector3:
	var d: = from - at
	d.y = 0.0
	d = d.normalized() if d.length_squared() > 1.0 else Vector3.FORWARD
	var base_a: = atan2(d.z, d.x)
	var step: float = TAU / float(maxi(n, 1))
	var first: = Vector3.INF
	for k in RING_TRIES:
		var a: float = base_a + step * float(i) + (float(k) - 1.5) * 0.35
		var p: Vector3 = at + Vector3(cos(a), 0.0, sin(a)) * STAND_OFF
		if game.map == null:
			return p
		var fc: Vector2i = game.map.nearest_free(p)
		var fw: Vector3 = game.map.fine_to_world(fc.x, fc.y)
		p = Vector3(fw.x, 0.0, fw.z)
		if first == Vector3.INF:
			first = p
		var face: Vector3 = at + (p - at).normalized() * (STAND_OFF * 0.45)
		if game.map.walk_clear(p, face):
			return p
	return first



func attack_job(team: int) -> Dictionary:
	var w: Dictionary = _wave.get(team, {})
	var o: Dictionary = _obj.get(team, {})


	if not bool(w.get("on", false)) or o.is_empty()\
	or String(o.get("kind", "")) == "town":
		return {}
	return {"at": o.at, "task": RtsCommander.Task.RAID, "score": 99.0, 
		"ref": o.get("ref")}


func _fighting_hulls(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team:
			continue
		if v.is_logistics() or v.heli != null:
			continue
		if cmd.ops != null and cmd.ops.holds_hull(v):
			continue
		n += 1
	return n







func _enemy_force_seen(team: int) -> bool:
	var pic: RtsPicture = cmd._pic(team)
	if not pic.composition().is_empty():
		return true
	for k in pic.hull_kinds():
		if int(k) != Vehicle.Kind.TRUCK:
			return true
	return false





var _close_guard: = {}



func _rear_base(team: int) -> Fob:
	var gate: Vector3 = cmd._gate_of(team)
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(gate) if gate != Vector3.INF else 0.0
		if d < best_d:
			best_d = d
			best = f
	return best


func _front_base(team: int) -> Fob:
	var gate: Vector3 = cmd._gate_of(cmd._enemy_of(team))
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(gate)
		if d < best_d:
			best_d = d
			best = f
	return best






func _objective(team: int, army: Array) -> Dictionary:
	var pic: RtsPicture = cmd._pic(team)
	var cur: Dictionary = _obj.get(team, {})
	var here: Vector3 = _centre(army) if not army.is_empty() else cmd._team_centre(team)

	if String(cur.get("kind", "")) == "town" and net != null:
		var ti: = int(cur.get("town", -1))
		if ti >= 0 and ti < net.towns.size() and int(net.towns[ti].holder) != team:
			return cur
	if String(cur.get("kind", "")) == "struct":
		var r = cur.get("ref")
		var id: int = int(cur.get("id", 0))


		if r != null and is_instance_valid(r) and float(r.hp) > 0.0\
		and int(r.team) != team\
		and (pic.bases.has(id) or pic.sheds.has(id)):
			return cur
	var half: float = maxf(float(game.arena.half), 1.0)
	var cut: Dictionary = pic.believed_articulation()



	var theirs: = 0
	for bid in pic.bases:
		var b = instance_from_id(bid)
		if b != null and is_instance_valid(b) and float(b.hp) > 0.0\
		and int(b.team) != team:
			theirs += 1
	var best: = {}
	var best_s: = - INF



	var full: bool = cmd.at_ceiling(team)
	for table: Dictionary in [pic.bases, pic.sheds]:
		for id in table:
			var m: Dictionary = table[id]
			if int(m.team) == team:
				continue
			var o = instance_from_id(id)
			if o == null or not is_instance_valid(o) or float(o.hp) <= 0.0:
				continue
			var s: float = - here.distance_to(m.at) / half
			s -= cmd.threat_at(cmd.intel(team), m.at, 40.0) * 0.15
			if cut.has(id):
				s += 0.4
			if table == pic.sheds:
				s += 0.25
			elif theirs == 1 and RtsConquest.of(game) == null:

				s += 0.6
			if full and table == pic.bases:
				s += RtsCommander.CEILING_TAKE
			if s > best_s:
				best_s = s
				best = {"at": m.at, "kind": "struct", "ref": o, "id": int(id)}



	var tb: = _town_objective(team, here, half)
	if not tb.is_empty() and float(tb.score) > best_s:
		best_s = float(tb.score)
		best = tb
	if not best.is_empty():
		if int(cur.get("id", -1)) != int(best.id):
			_note[team] = "objective: %s" % _obj_name(best)
		_obj[team] = best
		return best

	var gate: Vector3 = cmd._gate_of(cmd._enemy_of(team))
	var k: int = int(_sweep.get(team, 0))
	var at: = _sweep_point(gate, k)
	if String(cur.get("kind", "")) in ["gate", "sweep"] and here.distance_to(at) < ARRIVED:
		k += 1
		_sweep[team] = k
		at = _sweep_point(gate, k)
	var o2: = {"at": at, "kind": "gate" if k == 0 else "sweep", "ref": null, "id": 0}
	_obj[team] = o2
	return o2


func _sweep_point(gate: Vector3, k: int) -> Vector3:
	if k <= 0:
		return gate
	var a: float = TAU * float((k - 1) % SWEEP_N) / float(SWEEP_N)
	var at: Vector3 = gate + Vector3(cos(a), 0.0, sin(a)) * SWEEP_R
	var lim: float = float(game.arena.half) - 14.0
	return Vector3(clampf(at.x, - lim, lim), 0.0, clampf(at.z, - lim, lim))


func _centre(sections: Array) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for sq in sections:
		c += sq.centre() as Vector3
		n += 1
	return c / float(n) if n > 0 else Vector3.ZERO


func _obj_name(o: Dictionary) -> String:
	var at: Vector3 = o.get("at", Vector3.ZERO)
	var what: = "their ground"
	match String(o.get("kind", "")):
		"struct":
			what = "their structure"
		"sweep":
			what = "a sweep round their gate"
		"gate":
			what = "their gate"
		"town":
			what = ("the %s" % net.town_word().to_lower()) if net != null else "a town"
	return "%s at (%d,%d)" % [what, roundi(at.x), roundi(at.z)]






func summary(team: int) -> String:
	var e: Dictionary = _env.get(team, {})
	var o: Dictionary = _obj.get(team, {})
	var w: Dictionary = _wave.get(team, {})
	var a: Array = _army.get(team, [0, 0, 0])
	var at: Vector3 = o.get("at", Vector3.ZERO)
	var tun: = "/%.0f" % float(e.get("tunnels", 0.0)) if float(e.get("tunnels", 0.0)) > 0.0\
	or Faction.can_tunnel(Game.faction_of(team)) else ""
	if force != null:

		var still: = " still=%d/%d" % [int(stuck_seen.get(team, 0)), int(stuck_let.get(team, 0))]\
		if RtsForce.gather_fix else ""
		return "war[env=%.0f/%.0f/%.0f/%.0f%s grouped=%dsq/%dmen%s] %s" % [
			float(e.get("army", 0.0)), float(e.get("ground", 0.0)), 
			float(e.get("industry", 0.0)), float(e.get("works", 0.0)), tun, 
			int(a[0]), int(a[1]), still, force.summary(team)]
	return "war[env=%.0f/%.0f/%.0f/%.0f%s obj=%s@(%d,%d) wave=%s army=%dsq/%dmen str=%d peak=%d]" % [
		float(e.get("army", 0.0)), float(e.get("ground", 0.0)), 
		float(e.get("industry", 0.0)), float(e.get("works", 0.0)), tun, 
		String(o.get("kind", "-")), roundi(at.x), roundi(at.z), 
		"ON" if bool(w.get("on", false)) else "gather", int(a[0]), int(a[1]), 
		int(a[2]), int(w.get("peak", 0))]
