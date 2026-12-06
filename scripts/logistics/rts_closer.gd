class_name RtsCloser
extends RefCounted




































































static var on: = not UserArgs.args.has("--nocloser")

const RTS_BEHIND: = preload("res://scripts/logistics/rts_behind.gd")

const EXP_GEN: = preload("res://scripts/logistics/exp_general.gd")

const FLAGS_FIRST: = preload("res://scripts/logistics/rts_flags_first.gd")



const HOLD_PASSES: = 2
const STREAK_LIFE: = 14.0

const COOL: = 150.0

const MORE: = 1.3

const COOL_MUSTER: = 30.0

const REINFORCE_MEN: = 8
const REINFORCE_GAP: = 40.0

const GUARD_FROM: = 4



const HOME_SHARE: = 0.35
const HOME_R: = 90.0
const HOME_HOLD: = 4.0






static var sides_bar_on: bool = not UserArgs.args.has("--oldclosebar")
const SIDES_BAR_LEAST: = 0.5








static var seen_only_on: bool = not UserArgs.args.has("--oldcloseblind")







static var taken_ok_on: bool = not UserArgs.args.has("--oldclosetaken")

var brain: RtsBrain = null
var cmd = null
var game: Node = null
var net: SupplyNet = null

var _st: = {}


func setup(b: RtsBrain) -> void :
	brain = b
	cmd = b.cmd
	game = b.game
	net = b.net


func _state(k: int, team: int) -> Dictionary:
	if not _st.has(k):


		var floor0: float = cmd.book.finish_floor() if cmd.book != null else 0.0
		_st[k] = {"team": team, "on": false, "streak": 0, "seen": - INF, "since": -1.0, 
			"why": "-", "fails": 0, "cool": - INF, "floor": floor0, "launched": 0, "taken": 0, 
			"joined": 0, "join_t": - INF, "odds": 0.0, "want": 0.0, "army": 0.0, "all": 0.0, "target": {}}
	return _st[k]



func tally(team: int) -> Dictionary:
	var out: = {"went": 0, "taken": 0, "fails": 0, "floor": 0.0}
	for k in _st:
		var st: Dictionary = _st[k]
		if int(st.team) != team:
			continue
		out.went = int(out.went) + int(st.launched)
		out.taken = int(out.taken) + int(st.taken)
		out.fails = int(out.fails) + int(st.fails)
		out.floor = maxf(float(out.floor), float(st.floor))
	return out



func closing(team: int) -> bool:
	for k in _st:
		var st: Dictionary = _st[k]
		if int(st.team) == team and bool(st.on):
			return true
	return false



func is_on(team: int, force: RtsForce) -> bool:
	if not on or force == null:
		return false
	var k: = force._k(team)
	return _st.has(k) and bool((_st[k] as Dictionary).on)


static func _is_close(g: Dictionary) -> bool:
	return bool(g.get("close", false))





func update(team: int, force: RtsForce, loose: Array) -> bool:
	if not on or brain == null or force == null:
		return false
	var s: = RtsSettings.i()
	var k: = force._k(team)
	var st: = _state(k, team)
	if s.ai_close < 0.5:
		st.on = false
		st.why = "dial off"
		return false
	var now: float = cmd._now()
	var groups: Array = force._groups.get(k, [])

	for g: Dictionary in groups:
		if _is_close(g):
			st.on = true
			return true
	st.on = false
	if now < float(st.cool):
		st.why = "cooling %d s" % int(float(st.cool) - now)
		st.streak = 0
		return false
	if not EXP_GEN.closer_ok(cmd, team):
		st.why = "ahead on the flags: the bleed finishes them"
		st.streak = 0
		return false



	var behind: bool = brain.losing(team)
	st["behind"] = behind
	if behind and not RTS_BEHIND.blow_on:
		st.why = "losing: it holds what it has"
		st.streak = 0
		return false






	var answering: = {}
	var hulls: Array = []
	for g: Dictionary in groups:
		if g.has("answer"):
			for sq in g.secs:
				if is_instance_valid(sq):
					answering[sq.get_instance_id()] = true
		else:
			for v in g.hulls:
				if is_instance_valid(v) and not (v as Vehicle).dead:
					hulls.append(v)
	var secs: Array = []
	for sq in loose:
		if sq == null or not is_instance_valid(sq) or answering.has(sq.get_instance_id()):
			continue
		if (sq.alive() as Array).size() < RtsForce.SECTION_MIN_MEN:
			continue
		secs.append(sq)
	for v: Vehicle in game.vehicles:
		if force._hull_free(team, v):
			hulls.append(v)
	var mix: = RtsEstimator.mix_of(secs, hulls)
	var eq: float = RtsEstimator.men_equiv(mix)
	st.army = eq




	var home: float = _home_threat(team)
	if is_inf(home) or home >= HOME_SHARE * maxf(eq, 1.0):
		st.why = "a base of its own is under attack"
		st.streak = 0
		return false






	var all_eq: float = RtsEstimator.men_equiv(RtsEstimator.mix_of(cmd._my_squads(team), 
		brain._fighting_hulls(team)))
	if force.war != null:
		all_eq -= float(force.war.picket_men(team))
	st["all"] = all_eq
	var need: float = maxf(float(s.ai_close_men) * _sides_k() * (RTS_BEHIND.BAR_K if behind else 1.0), float(st.floor))

	var flag_first: bool = not behind and FLAGS_FIRST.blow(cmd, team)
	var need_full: float = need
	if flag_first:
		need = maxf(need * RTS_BEHIND.BAR_K, float(st.floor))
	if eq < need or secs.is_empty():
		st.why = "army %d of %d" % [roundi(eq), roundi(need)]
		st.streak = 0
		return false
	var t: Dictionary = RTS_BEHIND.of(brain).best_behind(self, team, force, groups, mix) if behind\
	else _best(team, force, groups, mix)
	st["flag"] = false
	if flag_first:
		var tf: Dictionary = RTS_BEHIND.of(brain).best_behind(self, team, force, groups, mix)
		if bool(tf.get("ok", false)):
			t = tf
			st["flag"] = true
		elif eq < need_full:
			st.why = "army %d of %d (no flag of theirs it has the odds on)" % [roundi(eq), roundi(need_full)]
			st.streak = 0
			return false
	st.odds = float(t.get("ratio", 0.0))
	st.want = float(t.get("want", 0.0))
	if not bool(t.get("ok", false)):
		st.why = "no base it has the odds on (%s of %.1f)" % [_odds(float(st.odds)), 
			float(st.want)] if t.has("target") else "no base of theirs known"
		if behind:
			st.why = "behind: " + String(st.why).replace("no base", "no flag or forward base")
		st.streak = 0
		return false
	st.target = t.target

	if now - float(st.seen) > STREAK_LIFE:
		st.streak = 0
	st.seen = now
	st.streak = int(st.streak) + 1
	if int(st.streak) < HOLD_PASSES:
		st.why = "odds %s of %.1f: looking again" % [_odds(float(st.odds)), float(st.want)]
		return false
	st.on = true
	st.since = now
	st.why = "%d go of %d, odds %s of %.1f" % [roundi(eq), roundi(all_eq), _odds(float(st.odds)), 
		float(st.want)]
	if behind:
		st.why = "behind: " + String(st.why)
		RTS_BEHIND.of(brain).blows += 1
	return true


static func _odds(r: float) -> String:
	return "inf" if is_inf(r) else "%.1f" % r



func _sides_k() -> float:
	if not sides_bar_on or game == null or int(game.cfg.teams) <= 2:
		return 1.0
	var in_n: = 0
	for t in int(game.cfg.teams):
		if not ThreeSides.is_out(t):
			in_n += 1
	return clampf(2.0 / float(maxi(in_n, 2)), SIDES_BAR_LEAST, 1.0)








static var keep_on: bool = not UserArgs.args.has("--oldcloseanswer")


func home_pressed(team: int, mix: Dictionary) -> bool:
	if not keep_on:
		return true
	var home: float = _home_threat(team)
	return is_inf(home) or home >= HOME_SHARE * maxf(RtsEstimator.men_equiv(mix), 1.0)




func _home_threat(team: int) -> float:
	if cmd.ops != null and cmd.ops._being_taken(team) != null:
		return INF
	var worst: = 0.0
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			worst = maxf(worst, RtsEstimator.men_equiv(
				brain.intel.near(team, f.global_position, HOME_R).mix))
	return worst




func _best(team: int, force: RtsForce, groups: Array, mix: Dictionary) -> Dictionary:
	var out: = {"ok": false}
	var best_d: = INF
	var top: = -1.0

	var foe: int = cmd._enemy_of(team)

	var blind_ok: bool = not seen_only_on or game == null or int(game.cfg.teams) <= 2


	for t: Dictionary in force._structs(team, [] if taken_ok_on else groups, blind_ok):

		if bool(t.get("shed", false)) or not (t.get("ref") is Fob):
			continue
		if int((t.ref as Fob).team) != foe:
			continue
		var def: Dictionary = brain.defence(team, t.at, 70.0, RtsBrain._prior_share(t))
		var r: float = RtsEstimator.ratio(mix, def.mix, float(def.fort), float(def.unc))
		var want: float = brain.threshold(team, RtsForce.Plan.ASSAULT, t.at)
		var rr: float = 99.0 if is_inf(r) else r
		if rr >= want:
			var d: float = force._from_front(team, t.at)
			if d < best_d:
				best_d = d
				out = {"ok": true, "target": t, "ratio": r, "want": want}
		elif not bool(out.ok) and rr > top:
			top = rr
			out = {"ok": false, "target": t, "ratio": r, "want": want}
	return out




func pick(team: int, force: RtsForce, groups: Array) -> Dictionary:
	if not is_on(team, force):
		return {}
	for g: Dictionary in groups:
		if _is_close(g):
			return {"busy": true}
	var st: Dictionary = _st[force._k(team)]
	var t: Dictionary = st.target
	if t.is_empty() or not force._target_alive(team, t):
		return {}
	var plan: int = RtsForce.Plan.ASSAULT
	if not force._loose_roles(team).is_empty():
		plan = RtsForce.Plan.COMBINED

	if bool(st.get("behind", false)) and RtsForce._is_ground(t):
		plan = RtsForce.Plan.RAID if float(t.get("d", 0.0)) < 3.0 else RtsForce.Plan.ASSAULT
	if bool(st.get("flag", false)) and RtsForce._is_ground(t):
		plan = RtsForce.Plan.RAID if float(t.get("d", 0.0)) < 3.0 else RtsForce.Plan.ASSAULT
	return {"plan": plan, "target": t}




func shape(team: int, force: RtsForce, comp: Dictionary, pool_men: int) -> void :
	var lo: int = maxi(RtsSettings.i().ai_min_group, 8)
	comp.men = maxi(pool_men, lo)
	comp.min = mini(lo, int(comp.men))
	var loose: Dictionary = force._loose_roles(team)
	var want: Dictionary = comp.want
	for r in ["armour", "carrier", "tech"]:
		want[r] = int(loose.get(r, 0))
	want["sec"] = maxi(2, int(ceil(float(comp.men) / float(RtsForce.SECTION_MEN))))
	want["mortar"] = mini(cmd._class_count(team, SoldierClass.Kind.MORTAR), 3)
	want["drone"] = mini(cmd._class_count(team, SoldierClass.Kind.DRONE), 3)
	want["gun"] = 1 if cmd._batteries(team) > 0 else 0
	want["hind"] = 1 if force._hind_count(team) > 0 else 0
	comp.need = {"sec": 2}
	var st: Dictionary = _st.get(force._k(team), {})
	if not st.is_empty():
		st.launched = int(st.launched) + 1





func reinforce(team: int, force: RtsForce, groups: Array, here: Dictionary, free: Array) -> void :
	if not is_on(team, force):
		return
	var g: = {}
	for og: Dictionary in groups:
		if _is_close(og) and int(og.phase) != RtsForce.Phase.FORM:
			g = og
			break
	if g.is_empty():
		return
	var st: Dictionary = _st[force._k(team)]
	var now: float = cmd._now()
	if now - float(st.join_t) < REINFORCE_GAP:
		return
	if _home_threat(team) >= HOME_HOLD:
		return
	var bar: float = cmd.effective(team).attack_ammo
	var take: Array = []
	var men: = 0
	for sq in free:
		if sq == null or not is_instance_valid(sq) or force.holds_section(sq):
			continue
		var n: int = (sq.alive() as Array).size()
		if n < RtsForce.SECTION_MIN_MEN or sq.in_contact() or sq.ammo_state() < bar:
			continue
		if force.war != null and force.war.stuck_out(sq):
			continue
		take.append(sq)
		men += n
	if men < REINFORCE_MEN:
		return
	var present: Array = here.get(int(g.id), [])
	for sq in take:
		free.erase(sq)
		(g.secs as Array).append(sq)
		present.append(sq)
	here[int(g.id)] = present
	var roles: Dictionary = g.get("roles", {})
	for v: Vehicle in game.vehicles:
		if not force._hull_free(team, v):
			continue
		var r: = "armour"
		if Vehicle.ROLE[v.kind] == Vehicle.Kind.TECHNICAL or v.is_mrap() or v.is_jeep():
			r = "tech"
		elif v.is_transport():
			r = "carrier"
		(g.hulls as Array).append(v)
		roles[v.get_instance_id()] = r
	g["roles"] = roles
	st.joined = int(st.joined) + men
	st.join_t = now
	force._event(team, "F%d %s: %d more men follow it to %s" % [int(g.id), 
		RtsForce.PLAN_NAME[int(g.plan)], men, force._tname(g.target)])




func next(team: int, force: RtsForce, g: Dictionary) -> Dictionary:
	if not on or not _is_close(g):
		return {}
	var k: = force._k(team)
	var others: Array = []
	for og: Dictionary in force._groups.get(k, []):
		if int(og.id) != int(g.id):
			others.append(og)
	var mix: = RtsEstimator.mix_of(g.secs, g.hulls)
	var from: Vector3 = force._centre(g)
	var best: = {}
	var best_d: = INF
	var foe: int = cmd._enemy_of(team)
	for t: Dictionary in force._structs(team, others, true):
		if bool(t.get("shed", false)) or not (t.get("ref") is Fob):
			continue
		if int((t.ref as Fob).team) != foe:
			continue
		if int(t.get("id", 0)) == int((g.target as Dictionary).get("id", 0)):
			continue
		var def: Dictionary = brain.defence(team, t.at, 70.0, RtsBrain._prior_share(t))
		var r: float = RtsEstimator.ratio(mix, def.mix, float(def.fort), float(def.unc))
		if not is_inf(r) and r < brain.threshold(team, RtsForce.Plan.ASSAULT, t.at):
			continue
		var d: float = from.distance_to(t.at)
		if d < best_d:
			best_d = d
			best = t
	if not best.is_empty() and _st.has(k):
		(_st[k] as Dictionary).taken = int((_st[k] as Dictionary).taken) + 1
	return best




func ended(team: int, g: Dictionary, why: String) -> void :
	if not _is_close(g) or cmd.war == null or cmd.war.force == null:
		return
	var st: = _state(cmd.war.force._k(team), team)
	var now: float = cmd._now()
	st.on = false
	st.streak = 0


	var defeat: bool = why.begins_with("broken") or why.begins_with("pulled back")
	var muster: bool = why.begins_with("not strong enough") or why.begins_with("never formed")\
	or why.begins_with("its target went") or why.begins_with("stalled")\
	or why.begins_with("its sections stood still")
	if defeat:
		st.fails = int(st.fails) + 1
		st.cool = now + COOL
		var had: float = maxf(float(g.get("peak_eq", 0.0)), float(g.get("peak", 0)))
		st.floor = maxf(float(st.floor), had * MORE)
		st.why = "failed (%s): next wants %d" % [why.get_slice(",", 0), roundi(float(st.floor))]
	elif muster:
		st.cool = now + COOL_MUSTER
		st.why = "stood down (%s)" % why.get_slice(":", 0).get_slice(",", 0)
	else:
		st.why = "done: %s" % why.get_slice(",", 0)



func summary(team: int) -> String:
	if not on:
		return ""
	var parts: = PackedStringArray()
	for k in _st:
		var st: Dictionary = _st[k]
		if int(st.team) != team:
			continue
		var s: = "%s %s" % ["ON" if bool(st.on) else "off", String(st.why)]
		var tg: Dictionary = st.target
		if bool(st.on) and not tg.is_empty():
			var at: Vector3 = tg.at
			s += " ->(%d,%d)" % [roundi(at.x), roundi(at.z)]
		s += " | army %d/%d went=%d taken=%d failed=%d joined=%d" % [roundi(float(st.army)), 
			roundi(float(st.get("all", 0.0))), int(st.launched), int(st.taken), int(st.fails), 
			int(st.joined)]
		parts.append(s)
	return "finish[%s]" % (" || ".join(parts) if not parts.is_empty() else "-")
