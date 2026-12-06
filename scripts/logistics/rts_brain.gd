class_name RtsBrain
extends RefCounted















































static var on: = not UserArgs.args.has("--oldcommander")









static var danger_men_on: = not UserArgs.args.has("--olddangermen")
static var air_answer_on: = not UserArgs.args.has("--oldairanswer")
static var rest_won_on: = not UserArgs.args.has("--oldrest")







static var ammo_brain_on: = not UserArgs.args.has("--oldammobrain")







static var prior_bound_on: = not UserArgs.args.has("--oldprior")
static var press_on: = not UserArgs.args.has("--oldpress")

const DANGER_PAD_R: = 50.0


const FIGHT_WINDOW: = 120.0
const BIG_FIGHT: = 8

const TILT_TIME: = 120.0


const PUSH_FAIL: = 1.5

const PUSH_THREAT: = 3.0

const PRIOR_CONF: = 0.3


const OVERWHELM: = 2.0

var cmd: RtsCommander = null
var game: Node = null
var net: SupplyNet = null
var intel: RtsIntel = null
var danger: RtsDanger = null



const RTS_CLOSER: = preload("res://scripts/logistics/rts_closer.gd")
var closer = null

const RTS_BEHIND: = preload("res://scripts/logistics/rts_behind.gd")

const GEN_ADAPT: = preload("res://scripts/logistics/general_adapt.gd")

const EXP_GEN: = preload("res://scripts/logistics/exp_general.gd")

var _main: = {}
var _cool: = {}
var _tilt: = {}
var _events: = {}
var _handled: = {}
var _rethink: = {}
var _rng: = {}
var _deaths: = {}
var _kills: = {}

var _kills_total: = {}
var _rest_until: = {}
var _counter: = {}
var _exploit: = {}
var _pushes: = {}
var _explain: = {}
var _hull_hp: = {}
var _last_think: = {}
var _last_fight: = {}
var _armour_barked: = {}

var _t0: = {}













static var at_floor_on: = not UserArgs.args.has("--oldatfloor")

const SIGN_HIT_LIFE: = 300.0

const SIGN_SEEN_LIFE: = 600.0


const SIGN_HIT_CLEAR: = 110.0


const AT_SHARE: = 0.14
const AT_SHARE_HULL: = 0.03
const AT_SHARE_MAX: = 0.3

var _their_armour: = {}

var _unseen_hit: = {}

var _hit_read: = {}


var _lorry_watch: = {}

var _looked: = {}

var stats: = {}


func setup(c: RtsCommander) -> void :
	cmd = c
	game = c.game
	net = c.net
	intel = RtsIntel.new()
	intel.setup(c)
	danger = RtsDanger.new()
	danger.setup(c)
	if RTS_CLOSER.on:
		closer = RTS_CLOSER.new()
		closer.setup(self)


func _now() -> float:
	return cmd._now()



func closing(team: int) -> bool:
	return closer != null and closer.closing(team)


func _stat(team: int, k: String, n: = 1) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + n
	stats[team] = st


func _rand(team: int) -> RandomNumberGenerator:
	var r: RandomNumberGenerator = _rng.get(team)
	if r == null:
		r = RandomNumberGenerator.new()
		r.seed = int(game.cfg.map_seed) * 131 + team * 17 + 3 if game != null else team
		_rng[team] = r
	return r






func update(team: int) -> void :
	var p: = cmd.general(team)
	apply_dials(p, team)
	intel.update(team)
	danger.update(team)
	_track_hulls(team)
	_track_lives(team)
	_track_pushes(team)
	_notice(team)
	_director(team)
	_armour_alert(team)
	_track_armour_sign(team)




func apply_dials(p: CommanderPersonality, team: int) -> void :
	var s: = RtsSettings.i()
	p.replan = clampf(s.ai_think_every, 0.5, 30.0)
	p.expand_gap = s.ai_expand_gap
	p.core_men = s.ai_core_men
	p.form_max = s.ai_mass_wait
	p.wave_break = clampf(1.0 - s.ai_abort_losses, 0.05, 0.95)
	var d: = doctrine(team)
	p.force_size = maxf(float(d.mass), 0.3)









func doctrine(team: int) -> Dictionary:
	var s: = RtsSettings.i()
	var f: = Game.faction_of(team)
	var d: = {"name": "combined arms", "care": 1.0, "fires": 1.0, "armour": 1.0, 
		"mass": 1.0, "raids": 1.0, "tunnels": 1.0, "tech": 1.0, "exploit": 1.0, 
		"set_piece": 1.0}
	match f:
		Faction.Kind.BLUE:
			d.name = "combined arms"
			d.care = s.ai_blue_care
			d.fires = s.ai_blue_fires
		Faction.Kind.RED:
			d.name = "armoured fist"
			d.armour = s.ai_red_armour
			d.mass = s.ai_red_mass
			d.exploit = 1.3
		Faction.Kind.REBELS:
			d.name = "guerrilla"
			d.raids = s.ai_reb_raids
			d.tunnels = s.ai_reb_tunnels
			d.tech = s.ai_reb_technicals

			d.set_piece = 1.3


	if preload("res://scripts/modes/infantry_mode.gd").on:
		d.armour = float(d.armour) * 0.5
		if f == Faction.Kind.RED:
			d.name = "massed infantry"
	return d



func armour_share(team: int) -> float:
	var s: = RtsSettings.i()
	var d: = doctrine(team)
	var f: float = 1.0 + 0.3 * (float(d.armour) - 1.0) + 0.1 * (float(d.tech) - 1.0)

	if preload("res://scripts/modes/infantry_mode.gd").on:
		f *= 0.5
	return clampf(s.ai_armour_share * f, 0.0, 0.8)



func plan_weight(team: int, plan: int) -> float:
	var d: = doctrine(team)
	match plan:
		RtsForce.Plan.RAID:
			return float(d.raids)
		RtsForce.Plan.ARMOUR:
			return float(d.armour)
		RtsForce.Plan.AIRBORNE, RtsForce.Plan.COMBINED:
			return float(d.fires)
	return 1.0





func threshold(team: int, plan: int, at: = Vector3.INF) -> float:
	var s: = RtsSettings.i()
	var d: = doctrine(team)
	if plan == RtsForce.Plan.PROBE:
		return 0.0
	var t: float = s.ai_raid_ratio if plan == RtsForce.Plan.RAID else s.ai_attack_ratio
	t *= float(d.care)
	if plan == RtsForce.Plan.ASSAULT or plan == RtsForce.Plan.COMBINED\
	or plan == RtsForce.Plan.ARMOUR:
		t *= float(d.set_piece)
	var now: = _now()
	var tl: Dictionary = _tilt.get(team, {})
	if not tl.is_empty() and now < float(tl.until):
		t += float(tl.d)
	var dirk: float = clampf(RtsSettings.i().ai_director, 0.0, 1.0)
	if now < float(_rest_until.get(team, -1.0)):
		t += 0.3 * dirk
	elif _quiet(team):
		t -= 0.2 * dirk
	if now < float(_exploit.get(team, -1.0)):
		t *= 1.0 - 0.15 * s.ai_exploit * float(d.exploit)
	var cw: Dictionary = _counter.get(team, {})
	if not cw.is_empty() and now < float(cw.until) and at != Vector3.INF\
	and (cw.at as Vector3).distance_to(at) < 260.0:
		t *= 1.0 - 0.2 * s.ai_counterattack
	if losing(team):
		t = minf(t, s.ai_desperate_ratio)
	t = EXP_GEN.odds_for(cmd, team, plan, t, at)
	return maxf(t, 0.6)








static var rival_on: bool = not UserArgs.args.has("--oldlosingsum")



func losing(team: int) -> bool:
	var many: bool = rival_on and game != null and int(game.cfg.teams) > 2
	var ours: = 0
	var theirs: = 0
	var by: = {}
	if net.points != null:
		for pt in net.points.points:
			var h: = int(pt.holder)
			if h == team:
				ours += 1
			elif h >= 0:
				theirs += 1
				if many:
					by[h] = int(by.get(h, 0)) + 1
	if many:
		theirs = 0
		for h in by:
			theirs = maxi(theirs, int(by[h]))
	if theirs >= ours + 2:
		return true
	var pic: RtsPicture = cmd._pic(team)
	var their_bases: = 0
	var bases_by: = {}
	for bid in pic.bases:
		var b = instance_from_id(bid)
		if b != null and is_instance_valid(b) and float(b.hp) > 0.0 and int(b.team) != team:
			their_bases += 1
			if many:
				bases_by[int(b.team)] = int(bases_by.get(int(b.team), 0)) + 1
	if many:
		their_bases = 0
		for h in bases_by:
			their_bases = maxi(their_bases, int(bases_by[h]))
	return cmd._bases(team) <= 1 and their_bases >= 3




func defence(team: int, at: Vector3, r: = 70.0, share: = 0.25) -> Dictionary:
	var nb: = intel.near(team, at, r)
	var mix: Dictionary = (nb.mix as Dictionary).duplicate()
	if float(nb.conf) < PRIOR_CONF:
		RtsEstimator.add(mix, RtsEstimator.Role.INF, prior_men(team, _owner_at(team, at)) * share
			* (1.0 - float(nb.conf) / PRIOR_CONF))









	var pad: = 0.0
	if danger_men_on and danger != null:
		pad = danger.deaths_within(team, at, DANGER_PAD_R) * RtsSettings.i().ai_danger_men
		var ours: float = RtsEstimator.men_equiv(RtsEstimator.mix_of(cmd._my_squads(team), 
			_fighting_hulls(team)))
		pad = minf(pad, maxf(ours * 1.5, 6.0))
		if pad >= 0.5:
			RtsEstimator.add(mix, RtsEstimator.Role.INF, pad)
	nb["pad"] = pad
	nb.mix = mix
	return nb





static func _prior_share(t: Dictionary) -> float:
	match String(t.get("kind", "")):
		"gate", "sweep":
			return 0.6
		"struct":
			if bool(t.get("last", false)):
				return 0.5
			return 0.25 if bool(t.get("shed", false)) else 0.35
		"point", "town", "guns":
			return 0.2
	return 0.25













func prior_men(team: int, of: = -1) -> float:
	var many: bool = prior_rival_on and game != null and int(game.cfg.teams) > 2
	if many:
		return _prior_of(team, of)
	var ours: float = RtsEstimator.men_equiv(RtsEstimator.mix_of(cmd._my_squads(team), 
		_fighting_hulls(team)))
	var known: float = RtsEstimator.men_equiv(intel.mix_all(team))
	var raw: float = ours * 0.9 - known









	if prior_bound_on and cmd.economy != null:
		var bought: int = cmd.economy.units_bought(team)
		var could: float = (8.0 + float(bought)) * maxf(RtsSettings.i().ai_prior_scale, 0.0)\
		- float(_kills_total.get(team, 0)) - known
		raw = minf(raw, could)
	return maxf(raw, 0.0)


static var prior_rival_on: bool = not UserArgs.args.has("--oldpriorsum")

const OWNER_R: = 200.0

const PRIOR_MEMO: = 0.5

var _prior_memo: = {}

var _kills_by: = {}




func _prior_of(team: int, of: int) -> float:
	var now: = _now()
	var memo: Dictionary = _prior_memo.get(team, {})
	if memo.is_empty() or now - float(memo.t) > PRIOR_MEMO or now < float(memo.t):
		memo = {"t": now, "by": {}, "ours": RtsEstimator.men_equiv(RtsEstimator.mix_of(cmd._my_squads(team), 
			_fighting_hulls(team)))}
		_prior_memo[team] = memo
	if of < 0:
		var most: = 0.0
		for t in int(game.cfg.teams):
			if t != team and not ThreeSides.is_out(t):
				most = maxf(most, _prior_of(team, t))
		return most
	var by: Dictionary = memo.by
	if by.has(of):
		return float(by[of])
	var known: float = RtsEstimator.men_equiv(intel.mix_all(team, of))
	var raw: float = float(memo.ours) * 0.9 - known
	if prior_bound_on and cmd.economy != null:
		var could: float = (8.0 + float(cmd.economy.units_bought(team))) * maxf(RtsSettings.i().ai_prior_scale, 0.0)\
		- float((_kills_by.get(team, {}) as Dictionary).get(of, 0)) - known
		raw = minf(raw, could)
	raw = maxf(raw, 0.0)
	by[of] = raw
	return raw





func _owner_at(team: int, at: Vector3) -> int:
	if not prior_rival_on or game == null or int(game.cfg.teams) <= 2:
		return -1
	var pic: RtsPicture = cmd._pic(team)
	if pic == null:
		return -1
	var best: = -1
	var best_d: = OWNER_R
	for bid in pic.bases:
		var b = instance_from_id(bid)
		if b != null and is_instance_valid(b) and int(b.team) != team and float(b.hp) > 0.0:
			var d: float = (b.global_position as Vector3).distance_to(at)
			if d < best_d:
				best_d = d
				best = int(b.team)
	for id in pic.rule_bases:
		var rb: Dictionary = pic.rule_bases[id]
		var rt: = int(rb.get("team", -1))
		if rt >= 0 and rt != team:
			var d2: float = (rb.at as Vector3).distance_to(at)
			if d2 < best_d:
				best_d = d2
				best = rt
	return best


func _fighting_hulls(team: int) -> Array:
	var out: Array = []
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and not v.is_logistics():
			out.append(v)
	return out



func available(team: int) -> Dictionary:
	var mix: = RtsEstimator.mix_of(cmd._my_squads(team), _fighting_hulls(team))
	var keep: float = 1.0 - clampf(RtsSettings.i().ai_reserve, 0.0, 0.8)
	for r in mix:
		mix[r] = float(mix[r]) * keep
	return mix





func size(team: int, plan: int, target: Dictionary) -> Dictionary:
	var s: = RtsSettings.i()
	var avail: = available(team)
	var have: float = RtsEstimator.men_equiv(avail)
	var lo: float = float(s.ai_min_group)
	if plan == RtsForce.Plan.PROBE:
		return {"men": 5, "min": 3, "ratio": 0.0}
	if plan == RtsForce.Plan.RAID:
		lo = maxf(lo * 0.6, 4.0)
	var at: Vector3 = target.at
	var def: = defence(team, at, 70.0, _prior_share(target))
	var want: = threshold(team, plan, at)
	var k: = RtsEstimator.scale_for(avail, def.mix, float(def.fort), float(def.unc), want)
	var need: float = have * k * (1.0 + s.ai_size_margin) * float(doctrine(team).mass)
	if is_inf(k):
		need = have
	var men: = clampf(maxf(need, lo), lo, maxf(have, lo))
	return {"men": roundi(men), "min": roundi(minf(lo, men)), 
		"ratio": RtsEstimator.ratio(avail, def.mix, def.fort, def.unc)}




func gate(team: int, g: Dictionary, gathered: float) -> Dictionary:
	var s: = RtsSettings.i()
	var plan: = int(g.plan)
	var tgt: Dictionary = g.target
	if plan == RtsForce.Plan.PROBE:
		return {"go": not (g.secs as Array).is_empty(), "why": "a look", "ratio": 0.0}
	var mix: = RtsEstimator.mix_of(g.secs, g.hulls)
	var def: = defence(team, tgt.at, 70.0, _prior_share(tgt))
	var r: = RtsEstimator.ratio(mix, def.mix, def.fort, def.unc)
	var want: = threshold(team, plan, tgt.at)
	var men: float = RtsEstimator.men_equiv(mix)
	var lo: float = float(s.ai_min_group) * (0.6 if plan == RtsForce.Plan.RAID else 1.0)
	g["ratio"] = r
	if men < minf(lo, float(g.get("men_want", lo))) - 0.01:
		return {"go": false, "why": "too few (%d of %d)" % [roundi(men), roundi(lo)], "ratio": r}

	if carriers_with_men_on and _carriers_empty_handed(g):
		return {"go": false, "why": "its carriers have nobody to carry", "ratio": r}
	if gathered < s.ai_gather:
		return {"go": false, "why": "gathering %d%%" % roundi(gathered * 100.0), "ratio": r}
	if r >= want:
		_stat(team, "gate_go")
		return {"go": true, "why": ("odds %.1f of %.1f" % [r, want]) if not is_inf(r)
			else "nobody believed there", "ratio": r}
	return {"go": false, "why": "odds %.2f of %.2f" % [r, want], "ratio": r}










static var carriers_with_men_on: bool = not UserArgs.args.has("--oldemptycarriers")


func _carriers_empty_handed(g: Dictionary) -> bool:
	if not RtsTrenchRush.foundation_on or int(g.plan) == RtsForce.Plan.PROBE:
		return false
	var carriers: = 0
	for v in g.hulls:
		if not is_instance_valid(v):
			continue
		if not (v as Vehicle).is_transport():
			return false
		carriers += 1
	if carriers == 0:
		return false
	var men: = 0
	for sq in g.secs:
		if sq != null and is_instance_valid(sq):
			men += (sq.alive() as Array).size()
	return men < RtsForce.SECTION_MIN_MEN



func abort(team: int, g: Dictionary) -> String:
	var s: = RtsSettings.i()
	var mix: = RtsEstimator.mix_of(g.secs, g.hulls)
	var now_men: float = RtsEstimator.men_equiv(mix)
	var peak: float = maxf(float(g.get("peak_eq", 0.0)), now_men)
	g["peak_eq"] = peak
	if peak > 0.0 and now_men < peak * (1.0 - s.ai_abort_losses):


		return "down to %d of %d" % [roundi(now_men), roundi(peak)]
	if int(g.plan) == RtsForce.Plan.PROBE:
		return ""

	var c: = Vector3.ZERO
	var n: = 0
	for sq in g.secs:
		c += sq.centre() as Vector3
		n += 1
	if n == 0:
		return ""
	c /= float(n)
	var nb: = intel.near(team, c, 80.0)
	var seen: Dictionary = {}
	for r in (nb.mix as Dictionary):
		seen[r] = float(nb.mix[r])
	if RtsEstimator.count(seen) < 2.0:
		return ""
	var ratio: = RtsEstimator.ratio(mix, seen, float(nb.fort), 0.0)
	if ratio < s.ai_abort_ratio:
		return "outgunned (%.2f)" % ratio
	return ""







func choose(team: int, p: CommanderPersonality, cands: Array) -> Dictionary:
	var s: = RtsSettings.i()
	var now: = _now()
	_last_think[team] = now
	var cool: Dictionary = _cool.get(team, {})
	var main: Dictionary = _main.get(team, {})
	var rows: Array = []
	var avail: = available(team)
	for c: Dictionary in cands:
		var u: = _utility(team, c, avail)
		var key: = _key(c)
		var score: float = float(u.score)
		score *= EXP_GEN.deep_k(cmd, team, c, u)

		if now < float(cool.get(key, -1.0)):
			score *= 0.5
		if not main.is_empty() and String(main.key) == key:
			var age: = now - float(main.since)
			var commit: float = maxf(s.ai_commit, 1.0)
			score += s.ai_momentum * clampf(1.0 - age / commit, 0.0, 1.0)
		rows.append({"c": c, "u": u, "key": key, "score": score})
	rows.sort_custom( func(a, b): return float(a.score) > float(b.score))
	if rows.is_empty():
		_explain[team] = "nothing to choose from"
		return {}
	var best: Dictionary = rows[0]


	if not main.is_empty() and String(main.key) != String(best.key)\
	and not bool(_rethink.get(team, false)):
		var cur: = {}
		for r: Dictionary in rows:
			if String(r.key) == String(main.key):
				cur = r
				break
		var age2: = now - float(main.since)
		if not cur.is_empty() and age2 < s.ai_commit\
		and float(best.score) < float(cur.score) * s.ai_switch:
			best = cur
	_rethink[team] = false
	var c0: Dictionary = best.c
	var u0: Dictionary = best.u
	_explain[team] = _explain_rows(rows, best)
	if float(best.score) <= 0.02:

		var ip0: = _idle_pick(team, rows)
		if not ip0.is_empty():
			return ip0
		_stat(team, "build_up")
		_explain[team] = "build up: " + String(_explain[team])
		return {}
	var plan: = int(c0.plan)



	var looked: Dictionary = _looked.get(team, {})




	if plan != RtsForce.Plan.PROBE and float(u0.intel_raw) < s.ai_recon_below\
	and not (float(u0.feas_raw) >= OVERWHELM and _outnumbers(team))\
	and now - float(looked.get(String(best.key), - INF)) > s.ai_rescout:
		c0 = {"plan": RtsForce.Plan.PROBE, "target": c0.target, "score": c0.score}
		looked[String(best.key)] = now
		_looked[team] = looked
		_stat(team, "recon_first")
		_explain[team] = "look first: " + String(_explain[team])


	elif plan != RtsForce.Plan.PROBE and float(u0.feas_raw) < 0.85:

		var ip1: = _idle_pick(team, rows)
		if not ip1.is_empty():
			return ip1
		_stat(team, "build_up")
		_explain[team] = "build up (odds %.2f): %s" % [float(u0.feas_raw), String(_explain[team])]
		return {}
	if main.is_empty() or String(main.key) != String(best.key):
		_stat(team, "switch")
		_main[team] = {"key": best.key, "since": now, "plan": int(c0.plan)}
	return c0




func _idle_pick(team: int, rows: Array) -> Dictionary:
	var bh = RTS_BEHIND.of(self)
	if bh == null or not bh.idle_now(team):
		return {}
	var ip: Dictionary = bh.idle_pick(team, rows)
	if ip.is_empty():
		return {}
	_stat(team, "idle_pick")
	var f = cmd.war.force if cmd != null and cmd.war != null else null
	_explain[team] = "idle %ds, so %s: %s" % [roundi(bh.idle_for(f, team)), RtsForce.PLAN_NAME[int(ip.plan)], 
		String(_explain.get(team, ""))]
	_main[team] = {"key": _key(ip), "since": _now(), "plan": int(ip.plan)}
	return ip





static func _key(c: Dictionary) -> String:
	var t: Dictionary = c.target
	var at: Vector3 = t.at
	var cell: = 10.0 if String(t.get("kind", "")) == "struct" else 60.0
	return "%d:%d,%d" % [int(t.get("id", 0)), roundi(at.x / cell), roundi(at.z / cell)]







func _outnumbers(team: int) -> bool:
	var seen: = intel.mix_all(team)
	if RtsEstimator.count(seen) < 3.0:
		return false
	return RtsEstimator.men_equiv(available(team)) >= 2.5 * RtsEstimator.men_equiv(seen)



func points_held(team: int) -> int:
	var n: = 0
	if net != null and net.points != null:
		for pt in net.points.points:
			if int(pt.holder) == team:
				n += 1
	return n



func _utility(team: int, c: Dictionary, avail: Dictionary) -> Dictionary:
	var s: = RtsSettings.i()
	var t: Dictionary = c.target
	var at: Vector3 = t.at
	var plan: = int(c.plan)
	var kind: = String(t.get("kind", ""))

	var v: = 0.5
	if kind == "point":
		v = 0.7 * s.ai_w_points
		if SupplyNet.manpower_enabled()\
		and net.men(team) < net.men_max(team) * 0.5 and points_held(team) < 2:
			v *= 1.8
		if net.points != null:
			var behind: = 0
			for pt in net.points.points:
				if int(pt.holder) >= 0 and int(pt.holder) != team:
					behind += 1
			v += 0.1 * float(behind) * s.ai_w_points
	elif kind == "town":
		v = 0.6 * s.ai_w_points
	elif kind == "guns":




		v = 0.75 * s.ai_w_bases * RTS_BEHIND.guns_k(self, team)
	elif kind == "struct":
		v = 0.6 * s.ai_w_bases




		if SupplyNet.manpower_enabled()\
		and net.men(team) < net.men_max(team) * 0.5 and points_held(team) < 2:
			v *= 0.55
		if bool(t.get("shed", false)):
			v += 0.15 * s.ai_w_bases
		if bool(t.get("cut", false)):
			v += 0.25 * s.ai_w_bases
		if bool(t.get("last", false)):
			v += 0.4 * s.ai_w_bases
	else:
		v = 0.45 * s.ai_w_bases
	var cw: Dictionary = _counter.get(team, {})
	if not cw.is_empty() and _now() < float(cw.until)\
	and (cw.at as Vector3).distance_to(at) < 260.0:
		v *= s.ai_w_counter
	v = clampf(v, 0.0, 1.5)

	var def: = defence(team, at, 70.0, _prior_share(t))
	var r: = RtsEstimator.ratio(avail, def.mix, def.fort, def.unc)
	var want: = maxf(threshold(team, plan, at), 0.01)
	var x: float = (r / want) if not is_inf(r) else 3.0
	if plan == RtsForce.Plan.PROBE:
		x = 2.0
	var feas: = 1.0 / (1.0 + exp(-5.0 * (x - 1.0)))

	var home: Vector3 = cmd._team_centre(team)
	var dist: = Vector2(at.x - home.x, at.z - home.z).length()
	var dg: = danger.along(team, home, at)
	var expo: float = 1.0 / (1.0 + pow(dist / 650.0, 2.0))\
	/ (1.0 + s.ai_danger_avoid * float(dg.sum) * 0.05)

	var intel_q: float = clampf(float(def.conf), 0.0, 1.0)
	var iq: = 0.35 + 0.65 * intel_q

	var pool: = 1.0
	if SupplyNet.manpower_enabled():
		pool = clampf(net.men(team) / maxf(net.men_max(team), 1.0), 0.0, 1.0)
	var res: = 0.45 + 0.55 * clampf((pool + clampf(net.balance(team) / 300.0, 0.0, 1.0)) * 0.5, 
		0.0, 1.0)

	var pres: = 0.9 if losing(team) else 0.6
	var cons: = [v, feas, expo, iq, res, pres]
	var prod: = 1.0
	var mod: = 1.0 - 1.0 / float(cons.size())
	for x2 in cons:
		var sc: float = clampf(float(x2), 0.0, 1.5)
		var makeup: float = (1.0 - minf(sc, 1.0)) * mod
		prod *= sc + makeup * sc
	var w: float = plan_weight(team, plan) * maxf(float(c.get("score", 1.0)), 0.0)
	return {"score": prod * w, "v": v, "feas": feas, "feas_raw": x, "expo": expo, 
		"intel": iq, "intel_raw": intel_q, "res": res, "ratio": r, "want": want}


func _explain_rows(rows: Array, best: Dictionary) -> String:
	var parts: = PackedStringArray()
	for i in mini(rows.size(), 3):
		var r: Dictionary = rows[i]
		var c: Dictionary = r.c
		var u: Dictionary = r.u
		parts.append("%s%s %s %.2f (val %.2f odds %s/%.2f intel %.2f)" % [
			"*" if r == best else "", RtsForce.PLAN_NAME[int(c.plan)], 
			_tname(c.target), float(r.score), float(u.v), 
			("%.2f" % float(u.ratio)) if not is_inf(float(u.ratio)) else "inf", 
			float(u.want), float(u.intel_raw)])
	return " | ".join(parts)


static func _tname(t: Dictionary) -> String:
	var k: = String(t.get("kind", ""))
	if k == "point":
		return "point " + String(t.get("letter", "?"))
	if k == "town":
		return "town"
	if k == "struct":
		return "shed" if bool(t.get("shed", false)) else "base"
	return k if k != "" else "ground"






func group_ended(team: int, g: Dictionary, why: String) -> void :
	GEN_ADAPT.group_ended(cmd, team, g, why)
	var s: = RtsSettings.i()

	if closer != null:
		closer.ended(team, g, why)





	var defeat: bool = why.begins_with("broken") or why.begins_with("pulled back")
	var muster: bool = why.begins_with("not strong enough") or why.begins_with("never formed")
	if not defeat and not muster:
		return
	var key: = _key({"target": g.target})
	var cool: Dictionary = _cool.get(team, {})
	cool[key] = _now() + (s.ai_cooldown if defeat else minf(s.ai_cooldown, 20.0))
	_cool[team] = cool
	_stat(team, "failed" if defeat else "unmustered")
	if defeat:
		var kind: = cmd.general(team).archetype if cmd.general(team).kind\
		== CommanderPersonality.Kind.ANY else cmd.general(team).kind
		var careful: bool = kind == CommanderPersonality.Kind.TURTLE\
		or kind == CommanderPersonality.Kind.BALANCED
		_tilt[team] = {"until": _now() + TILT_TIME, "d": s.ai_tilt * (1.0 if careful else -1.0)}
		_rethink[team] = true



func note_taken(team: int, _g: Dictionary) -> void :
	GEN_ADAPT.group_took(cmd, team, _g)
	_exploit[team] = _now() + maxf(RtsSettings.i().ai_counter_window, 0.0)\
	* clampf(RtsSettings.i().ai_exploit, 0.0, 1.0)
	_stat(team, "taken")
	_rethink[team] = true






func note_event(team: int, what: String, at: = Vector3.INF) -> void :
	var s: = RtsSettings.i()
	var lo: = minf(s.ai_react_min, s.ai_react_max)
	var hi: = maxf(s.ai_react_min, s.ai_react_max)
	var q: Array = _events.get(team, [])
	for e in q:
		if String(e.what) == what and (e.at as Vector3).distance_to(at) < 40.0:
			return
	q.append({"what": what, "at": at, "due": _now() + _rand(team).randf_range(lo, hi)})
	_events[team] = q


func _notice(team: int) -> void :
	var now: = _now()
	var q: Array = _events.get(team, [])
	if q.is_empty():
		return
	var h: Array = _handled.get(team, [])
	while not h.is_empty() and now - float(h[0]) > 10.0:
		h.pop_front()
	var keep: Array = []
	for e in q:
		if float(e.due) > now or h.size() >= maxi(RtsSettings.i().ai_attention, 1):
			keep.append(e)
			continue
		h.append(now)
		_rethink[team] = true
		_stat(team, "noticed")
	_events[team] = keep
	_handled[team] = h






func note_death(who) -> void :
	if who == null or not is_instance_valid(who) or game == null:
		return
	var at: Vector3 = who.global_position
	var now: = _now()
	for team in game.cfg.teams:
		if not cmd.pictures.has(team):
			continue
		if int(who.team) == team:
			var nb: = intel.near(team, at, 60.0)
			danger.note_death(team, at, float(nb.n) > 0.0 and float(nb.conf) > 0.5)
			var dl: Array = _deaths.get(team, [])
			dl.append({"t": now, "at": at})
			_deaths[team] = dl
			_last_fight[team] = now
		elif cmd._pic(team).known_point(at, 30.0):
			var kl: Array = _kills.get(team, [])
			kl.append({"t": now, "at": at})
			_kills[team] = kl
			_kills_total[team] = int(_kills_total.get(team, 0)) + 1
			var kb: Dictionary = _kills_by.get(team, {})
			kb[int(who.team)] = int(kb.get(int(who.team), 0)) + 1
			_kills_by[team] = kb
			_last_fight[team] = now













const BURN_LIFE: = 120.0
const BURN_WINDOW: = 300.0
static var burn_on: = not UserArgs.args.has("--noburn")

var _born: = {}
var _burns: = {}


func _track_lives(team: int) -> void :
	var now: = _now()
	var born: Dictionary = _born.get(team, {})
	var seen: = {}
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.kind == Vehicle.Kind.TRUCK:
			continue
		var id: = v.get_instance_id()
		if v.dead:
			if born.has(id):
				_burnt(team, born[id], now)
				born.erase(id)
			continue
		seen[id] = true
		if not born.has(id):
			born[id] = {"role": int(Vehicle.ROLE[v.kind]), "t": now}

	for id in born.keys():
		if not seen.has(id):
			_burnt(team, born[id], now)
			born.erase(id)
	_born[team] = born
	var l: Array = _burns.get(team, [])
	while not l.is_empty() and now - float(l[0].t) > BURN_WINDOW:
		l.pop_front()
	_burns[team] = l


func _burnt(team: int, b: Dictionary, now: float) -> void :
	if now - float(b.t) > BURN_LIFE:
		return
	var l: Array = _burns.get(team, [])
	l.append({"role": int(b.role), "t": now})
	_burns[team] = l



func burned(team: int, kind: int) -> bool:
	if not burn_on or kind < 0 or kind >= Vehicle.ROLE.size():
		return false
	var role: = int(Vehicle.ROLE[kind])
	var now: = _now()
	var n: = 0
	for e in _burns.get(team, []):
		if int(e.role) == role and now - float(e.t) <= BURN_WINDOW:
			n += 1
	return n >= 2



func burned_summary(team: int) -> String:
	var parts: = PackedStringArray()
	for k in [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.GRAD, Vehicle.Kind.TECHNICAL, 
			Vehicle.Kind.ARTILLERY, Vehicle.Kind.HIND, Vehicle.Kind.AMMO, Vehicle.Kind.RADAR, 
			Vehicle.Kind.SAM]:

		if burned(team, k):
			parts.append(String(Vehicle.KIND_NAME[k]).to_lower())
	return ("burned " + ",".join(parts)) if not parts.is_empty() else ""




func _track_hulls(team: int) -> void :
	var hp: Dictionary = _hull_hp.get(team, {})
	var seen: = {}
	var guard: = RtsOpponent.guard_on()
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team != team:
			continue
		if v.is_logistics():


			if guard and (v.kind == Vehicle.Kind.TRUCK or v.kind == Vehicle.Kind.AMMO):
				_watch_lorry(team, v)
			continue
		var id: = v.get_instance_id()
		seen[id] = true
		var now_hp: float = 0.0 if v.dead else float(v.hp)
		var was: float = float(hp.get(id, now_hp))
		if was > 0.0 and now_hp < was * 0.7:
			var nb: = intel.near(team, v.global_position, 90.0)
			danger.stamp(team, v.global_position, 2.0 if float(nb.n) == 0.0 else 0.8)

			if float(nb.n) == 0.0:
				_unseen_hit[team] = _now()
		hp[id] = now_hp
	for id in hp.keys():
		if not seen.has(id):
			hp.erase(id)
	_hull_hp[team] = hp
	if guard:
		_track_lorries(team)



func _watch_lorry(team: int, v: Vehicle) -> void :
	if not v.dead:
		return
	var w: Dictionary = _lorry_watch.get(team, {})
	var id: = v.get_instance_id()
	if not w.has(id):
		w[id] = {"at": v.global_position, "t": _now(), "kind": v.kind, "done": false, "v": v}
	_lorry_watch[team] = w








func _track_lorries(team: int) -> void :
	var w: Dictionary = _lorry_watch.get(team, {})
	if w.is_empty():
		return
	var now: = _now()
	var opp: RtsOpponent = cmd.opponent(team)
	for id in w.keys():
		var e: Dictionary = w[id]
		if not bool(e.done) and now - float(e.t) >= 1.5:
			e.done = true
			if int(e.kind) == Vehicle.Kind.TRUCK:
				if not opp.counted(int(id)):
					var v = e.get("v")
					cmd.note_lorry_lost(team, e.at, 
						v if v != null and is_instance_valid(v) else null, int(id))
			else:
				note_hull_lost(team, e.at)



		if bool(e.done) and not is_instance_valid(e.get("v")):
			w.erase(id)
	_lorry_watch[team] = w




func note_hull_lost(team: int, at: Vector3) -> void :
	var nb: = intel.near(team, at, 90.0)
	danger.stamp(team, at, 2.0 if float(nb.n) == 0.0 else 0.8)





func _track_armour_sign(team: int) -> void :
	if not at_floor_on:
		return
	var pic: RtsPicture = cmd._pic(team)
	var now: = _now()








	var why: = ""
	for id in pic.sheds:
		if int(pic.sheds[id].get("kind", -1)) == Facility.Kind.FACTORY:
			why = "their factory seen"
	for id in pic.hulls:
		var h: Dictionary = pic.hulls[id]
		var k: = int(h.get("kind", -1))
		if why == "" and not bool(h.get("heli", false)) and not (k in [Vehicle.Kind.TRUCK, 
				Vehicle.Kind.AMMO, Vehicle.Kind.RADAR, Vehicle.Kind.SAM, Vehicle.Kind.BRIDGE, Vehicle.Kind.EXCAVATOR]):
			why = "a hull of theirs seen"
	if why != "":
		_their_armour[team] = {"t": now, "why": why}

	if cmd.ops != null:
		var hit: Dictionary = cmd.ops._hits.get(team, {})
		if not hit.is_empty() and float(hit. when ) > float(_hit_read.get(team, -1.0)):
			_hit_read[team] = float(hit. when )
			var from: Vector3 = hit.from
			if from != Vector3.INF and pic.threat_at(from, SIGN_HIT_CLEAR) < 0.5:
				_unseen_hit[team] = float(hit. when )




func armour_sign(team: int) -> bool:
	if not at_floor_on or not RtsCommander.answer_on:
		return false
	var now: = _now()
	if now - float((_their_armour.get(team, {}) as Dictionary).get("t", - INF)) <= SIGN_SEEN_LIFE\
	or now - float(_unseen_hit.get(team, - INF)) <= SIGN_HIT_LIFE:
		return true




	return cmd.book != null and cmd.book.lesson_due(team, "armour", RtsCommander.RTS_BOOK.ARMOUR_LEAD)






const PRESSURE_LOSS: = 240.0
const PRESSURE_HOLD: = 60.0
var _pressure: = {}


func supply_pressure(team: int) -> bool:
	if not RtsOpponent.guard_on():
		return false
	var now: = _now()



	var on: bool = net.lorries_lost(team) > 0\
	or not cmd.opponent(team).losses_since(PRESSURE_LOSS).is_empty()
	if on:
		_pressure[team] = now
	return now - float(_pressure.get(team, - INF)) <= PRESSURE_HOLD












func air_answer(team: int) -> bool:
	if not air_answer_on or RtsSettings.i().ai_air_answer <= 0.0:
		return false
	if not Faction.fields_role(Game.faction_of(team), Vehicle.Kind.HIND):
		return false
	if burned(team, Vehicle.Kind.HIND):
		return false
	return _air_wanted(team)



func _air_wanted(team: int) -> bool:
	var R: = RtsEstimator.Role
	if intel.believed(team, [R.AA_HULL, R.AA_MAN]) >= 0.5:
		return false
	var tanks: float = intel.believed(team, [R.TANK])
	var armour: float = tanks + intel.believed(team, [R.IFV, R.ARTY])
	var ours: int = cmd._tanks(team)
	var heavy: bool = cmd.opponent(team).has("ARMOUR_HEAVY") or tanks >= float(ours) + 2.0
	return heavy and armour >= 3.0




func armour_believed(team: int) -> float:
	var m: = intel.mix_all(team)
	var R: = RtsEstimator.Role
	return float(m.get(R.TANK, 0.0)) + float(m.get(R.IFV, 0.0))\
	+ 0.5 * float(m.get(R.ARTY, 0.0))


func _recent(list: Array, at: Vector3, r: float, window: float) -> int:
	var now: = _now()
	var n: = 0
	for e in list:
		if now - float(e.t) <= window and (e.at as Vector3).distance_to(at) <= r:
			n += 1
	return n


func _prune(team: int) -> void :
	var now: = _now()
	for d in [_deaths, _kills]:
		var l: Array = d.get(team, [])
		while not l.is_empty() and now - float(l[0].t) > FIGHT_WINDOW * 2.0:
			l.pop_front()
		d[team] = l





func _track_pushes(team: int) -> void :
	_prune(team)
	var pic: RtsPicture = cmd._pic(team)
	var places: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0:
			places.append(f.global_position)
	if net.points != null:
		for pt in net.points.points:
			if int(pt.holder) == team:
				places.append(pt.at)
	var pushes: Dictionary = _pushes.get(team, {})
	var now: = _now()
	for at: Vector3 in places:
		var key: = "%d,%d" % [roundi(at.x), roundi(at.z)]
		var th: float = pic.threat_at(at, 90.0)
		var ps: Dictionary = pushes.get(key, {})
		if th >= PUSH_THREAT:
			if ps.is_empty():
				note_event(team, "push", at)
			pushes[key] = {"t": now, "peak": maxf(th, float(ps.get("peak", 0.0)))}
		elif not ps.is_empty() and now - float(ps.t) > 8.0:
			pushes.erase(key)
			var theirs: = _recent(_kills.get(team, []), at, 140.0, FIGHT_WINDOW)
			var ours: = _recent(_deaths.get(team, []), at, 140.0, FIGHT_WINDOW)
			if theirs >= 3 and float(theirs) >= float(ours) * PUSH_FAIL\
			and RtsSettings.i().ai_counterattack > 0.01:
				_counter[team] = {"until": now + RtsSettings.i().ai_counter_window, "at": at}
				_stat(team, "counter_window")
				note_event(team, "their push failed", at)
	_pushes[team] = pushes




func _director(team: int) -> void :
	var s: = RtsSettings.i()
	if s.ai_director <= 0.01:
		return
	var now: = _now()
	var lost: int = (_deaths.get(team, []) as Array).filter(
		func(e): return now - float(e.t) <= FIGHT_WINDOW).size()
	var killed: int = (_kills.get(team, []) as Array).filter(
		func(e): return now - float(e.t) <= FIGHT_WINDOW).size()
	if lost + killed >= BIG_FIGHT and now - float(_last_fight.get(team, now)) > 20.0\
	and now >= float(_rest_until.get(team, -1.0)):





		if rest_won_on and (killed < lost or losing(team)):
			_stat(team, "no_rest")
		elif press_on and (killed >= 2 * lost or _outnumbers(team)):





			_stat(team, "pressed")
		else:
			_rest_until[team] = now + s.ai_rest * s.ai_director
			_stat(team, "rest")


func _quiet(team: int) -> bool:
	if not _t0.has(team):
		_t0[team] = _now()
	var last: = float(_last_fight.get(team, float(_t0[team])))
	return _now() - last >= RtsSettings.i().ai_quiet_push



func _armour_alert(team: int) -> void :
	var tanks: = intel.believed(team, [RtsEstimator.Role.TANK, RtsEstimator.Role.IFV])
	var had: float = float(_armour_barked.get(team, 0.0))
	if tanks >= 1.0 and tanks > had + 0.9:
		note_event(team, "armour", Vector3.INF)
		var best = null
		for sq in cmd._my_squads(team):
			if sq.in_contact():
				best = sq
				break
		if best != null:
			bark(team, best, &"cmd_armour")
	_armour_barked[team] = maxf(tanks, had * 0.98)






func infantry_mix(team: int, p: CommanderPersonality) -> Array:
	var s: = RtsSettings.i()
	var base: Array = p.infantry_mix.duplicate()
	while base.size() < SoldierClass.Kind.size():
		base.append(0.0)

	base[SoldierClass.Kind.ROCKET] = maxf(float(base[SoldierClass.Kind.ROCKET]), 0.12)
	base[SoldierClass.Kind.MARKSMAN] = maxf(float(base[SoldierClass.Kind.MARKSMAN]), 0.15)


	base[SoldierClass.Kind.MANPADS] = maxf(float(base[SoldierClass.Kind.MANPADS]), 0.04)
	var d: = doctrine(team)
	base[SoldierClass.Kind.DRONE] = float(base[SoldierClass.Kind.DRONE]) * float(d.fires)
	base[SoldierClass.Kind.MARKSMAN] = float(base[SoldierClass.Kind.MARKSMAN])\
	* (0.5 + 0.5 * float(d.fires))
	var threat: = intel.mix_all(team)
	var tn: = RtsEstimator.count(threat)
	var out: Array = []
	for k in base.size():
		var w: float = float(base[k])
		if w > 0.0 and tn >= 1.0 and s.ai_counter > 0.0:
			var role: = RtsEstimator.role_of_class(k)
			var cv: = 0.0
			for e in threat:
				cv += float(threat[e]) / tn * RtsEstimator.mult(role, int(e))\
				* float(RtsEstimator.DPS[role])
			w *= pow(clampf(cv, 0.25, 3.5), s.ai_counter)
		out.append(w)



	var k_at: = SoldierClass.Kind.ROCKET
	if armour_sign(team) and k_at < out.size() and float(out[k_at]) > 0.0:
		var share: = clampf(AT_SHARE + AT_SHARE_HULL * armour_believed(team), AT_SHARE, 
			AT_SHARE_MAX)
		var rest: = 0.0
		for k in out.size():
			if k != k_at:
				rest += float(out[k])
		var floor_w: = rest * share / (1.0 - share)
		if float(out[k_at]) < floor_w:
			out[k_at] = floor_w
	return out




func armour_mix(team: int, p: CommanderPersonality) -> Array:
	var s: = RtsSettings.i()
	var base: Array = p.armour_mix.duplicate()
	var d: = doctrine(team)
	if base.size() > Vehicle.Kind.TANK:
		base[Vehicle.Kind.TANK] = float(base[Vehicle.Kind.TANK]) * float(d.armour)
	if base.size() > Vehicle.Kind.APC:
		base[Vehicle.Kind.APC] = float(base[Vehicle.Kind.APC]) * (0.5 + 0.5 * float(d.armour))
	if base.size() > Vehicle.Kind.TECHNICAL:
		base[Vehicle.Kind.TECHNICAL] = maxf(float(base[Vehicle.Kind.TECHNICAL]), 0.1)\
		* float(d.tech)
	for k in [Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY]:
		if base.size() > k:
			base[k] = float(base[k]) * float(d.fires)
	var threat: = intel.mix_all(team)
	var tn: = RtsEstimator.count(threat)
	var out: Array = []
	for k in base.size():
		var w: float = float(base[k])
		if w > 0.0 and tn >= 1.0 and s.ai_counter > 0.0:
			var role: = RtsEstimator.role_of_hull(k)

			if k == Vehicle.Kind.TECHNICAL:
				role = RtsEstimator.role_of_hull(Faction.hull_for(Game.faction_of(team), k, 0, true))
			var cv: = 0.0
			for e in threat:
				cv += float(threat[e]) / tn * RtsEstimator.mult(role, int(e))\
				* float(RtsEstimator.DPS[role]) / 3.0
			w *= pow(clampf(cv, 0.25, 3.5), s.ai_counter)
		out.append(w)
	return out







func bark(team: int, sq, bank: StringName) -> void :
	if game == null or game.get("squad_talk") == null or game.squad_talk == null:
		return
	if _rand(team).randf() > clampf(RtsSettings.i().ai_barks, 0.0, 1.0):
		return
	game.squad_talk.commander(sq, bank)





func explain(team: int) -> String:
	return String(_explain.get(team, "-"))


func summary(team: int) -> String:
	var st: Dictionary = stats.get(team, {})
	var parts: = PackedStringArray()
	for k in ["switch", "gate_go", "build_up", "recon_first", "failed", "taken", 
			"noticed", "counter_window", "rest", "no_rest", "pressed", "counter_held", "guns", 
			"ground_stall", "fires_held", "answer_on", "preserving"]:
		if int(st.get(k, 0)) > 0:
			parts.append("%s=%d" % [k, int(st[k])])
	var now: = _now()
	var flags: = PackedStringArray()
	if now < float(_rest_until.get(team, -1.0)):
		flags.append("resting")
	if _quiet(team):
		flags.append("quiet")
	if losing(team):
		flags.append("losing")
	var cw: Dictionary = _counter.get(team, {})
	if not cw.is_empty() and now < float(cw.until):
		flags.append("counter")
	if now < float(_exploit.get(team, -1.0)):
		flags.append("exploit")
	if air_answer(team):
		flags.append("air")
	var tl: Dictionary = _tilt.get(team, {})
	if not tl.is_empty() and now < float(tl.until):
		flags.append("tilt%+.1f" % float(tl.d))
	var bs: = burned_summary(team)
	if bs != "":
		flags.append(bs)
	return "brain[%s | %s | %s | danger %d | prior %d | %s]" % [String(doctrine(team).name), 
		" ".join(parts), " ".join(flags), danger.cells(team), roundi(prior_men(team)), 
		intel.summary(team)]
