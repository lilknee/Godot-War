class_name ExpGeneral
extends RefCounted






















const ID: = "experimental"

const PLAYER_ONE: = preload("res://scripts/logistics/player_one.gd")


static var off: bool = UserArgs.args.has("--noexpgen")




static func on(team: int) -> bool:
	if off:
		return false
	return String(GeneralRoster.seated(team).get("id", "")).begins_with(ID)








const KIT_ALL: = ["base_watch", "no_utility", "pairs_open", "blow_bleed", "careful_odds", "middle_section", 
	"middle_pull", "counter_more", "deep_refused", "keep_section", "finish_bleed", "middle_four", 


	"picket_full", "closer_behind", "thin_odds", "no_atgm_early", "frozen_flag", "flank_first", "retake", "standoff_b", 


	"fires_one_base", "barrage_first", "behind_push", "cheap_first", "fires_first", "storm_through", "strike_smaller", 

	"lead_real", 

	"his_opening", 

	"pinned_storm", 

	"digger_out", 

	"armour_push"]
static var _kits: Dictionary = _build_kits()


static func _parse_kit(words: String, base: Array) -> Array:
	var out: Array = base.duplicate()
	for w0: String in words.split(",", false):
		var w: = w0.strip_edges()
		if w == "all":
			out = KIT_ALL.duplicate()
		elif w == "none":
			out = []
		elif w.begins_with("-"):
			out.erase(w.substr(1))
		elif not out.has(w):
			out.append(w)
	return out


static func _build_kits() -> Dictionary:
	var arg: = ""
	for a: String in UserArgs.args:
		if a.begins_with("--expkit="):
			arg = a.substr(9)
	var out: = {}
	for id: String in GeneralRoster.ROSTER:
		if not id.begins_with(ID):
			continue
		var base: Array = (GeneralRoster.ROSTER[id] as Dictionary).get("kit", KIT_ALL)


		var head: = String((GeneralRoster.ROSTER[id] as Dictionary).get("head", ""))
		if head != "" and GeneralRoster.ROSTER.has(head):
			base = PLAYER_ONE.kit_of((GeneralRoster.ROSTER[head] as Dictionary).get("kit", KIT_ALL), base)
		out[id] = _parse_kit(arg, base) if arg != "" else base.duplicate()

		if UserArgs.args.has("--oldarmourpush"):
			(out[id] as Array).erase("armour_push")
	return out



static func has(team: int, what: String) -> bool:
	if not on(team):
		return false
	var k: Variant = _kits.get(String(GeneralRoster.seated(team).get("id", "")))
	return KIT_ALL.has(what) if k == null else (k as Array).has(what)



static func kit_of(team: int) -> Array:
	if not on(team):
		return []
	var k: Variant = _kits.get(String(GeneralRoster.seated(team).get("id", "")))
	return KIT_ALL.duplicate() if k == null else (k as Array).duplicate()



static func teams(cmd: Object) -> PackedInt32Array:
	var out: PackedInt32Array = []
	if cmd == null:
		return out
	var gens: Dictionary = cmd.get("generals") if cmd.get("generals") is Dictionary else {}
	for t: int in gens:
		if on(t):
			out.append(t)
	return out





static func skips_utility(team: int) -> bool:
	return has(team, "no_utility")






static func pairs_to_open(team: int, open_flag: bool, quiet: bool) -> bool:
	return has(team, "pairs_open") and open_flag and quiet






static func blow_ok(cmd: Object, team: int) -> bool:
	if not has(team, "blow_bleed"):
		return true
	var g: Object = cmd.get("game") if cmd != null else null
	var cq = RtsConquest.of(g) if g != null else null
	if cq == null:
		return true
	var foe: int = int(cmd.call("_enemy_of", team))
	var mine: int = int(cq.held(team))
	var theirs: int = int(cq.held(foe))
	if mine < theirs:
		return true
	if mine == theirs and team < cq.tickets.size() and foe < cq.tickets.size():
		return float(cq.tickets[team]) < float(cq.tickets[foe])
	return false







const AHEAD_K: = 1.7
const AHEAD_MIN: = 2.6
const LEVEL_K: = 1.25


const BEHIND_K1: = 0.78
const BEHIND_K2: = 0.62
const BEHIND_MIN: = 1.1






const THIN_MEN: = 3.0
const THIN_R: = 70.0
const FLAG_NEAR: = 40.0
static func odds_for(cmd: Object, team: int, plan: int, t: float, at: = Vector3.INF) -> float:
	if not has(team, "careful_odds") or plan == RtsForce.Plan.PROBE:
		return t
	if has(team, "thin_odds") and at != Vector3.INF and _thin_or_own_flag(cmd, team, at):
		return t
	var g: Object = cmd.get("game") if cmd != null else null
	var cq = RtsConquest.of(g) if g != null else null
	if cq == null:
		return t
	var foe: int = int(cmd.call("_enemy_of", team))
	var mine: int = int(cq.held(team))
	var theirs: int = int(cq.held(foe))
	if mine > theirs:


		if not lead_holds(cmd, team):
			return t
		return maxf(t * AHEAD_K, AHEAD_MIN)
	if mine == theirs and team < cq.tickets.size() and foe < cq.tickets.size()\
	and float(cq.tickets[team]) > float(cq.tickets[foe]) + 5.0:
		if has(team, "lead_real") and crushes(cmd, team):
			return t
		return t * LEVEL_K
	if mine < theirs and has(team, "behind_push"):
		return maxf(BEHIND_MIN, t * (BEHIND_K1 if theirs - mine == 1 else BEHIND_K2))
	return t










static func middle_section(war: Object, team: int, pt: Object) -> bool:
	if not has(team, "middle_section") or pt == null:
		return false
	if int(pt.get("holder")) == team:
		return false
	var cmd: Object = war.get("cmd")
	if cmd == null or (cmd.call("_my_squads", team) as Array).size() < 2:
		return false
	return _is_middle(war, team, pt)



static func section_for(war: Object, team: int, pt: Object, free: Array) -> Object:
	var force: Object = war.get("force")
	var best: Object = null
	var best_d: = INF
	for q in free:
		if q == null or not is_instance_valid(q):
			continue
		if (q.alive() as Array).size() < 4 or q.in_contact():
			continue
		if bool(war.call("is_picket", team, q)) or bool(war.call("is_scout", team, q)):
			continue
		if force != null and bool(force.call("out_with_group", q)):
			continue
		var d: float = (q.centre() as Vector3).distance_to(pt.at)
		if d < best_d:
			best_d = d
			best = q
	return best






const MIDDLE_PULL: = 3.0
static func middle_pull(war: Object, team: int, pt: Object) -> float:
	if not has(team, "middle_pull") or pt == null or int(pt.get("holder")) == team:
		return 0.0
	return MIDDLE_PULL if _is_middle(war, team, pt) else 0.0


static func _is_middle(war: Object, team: int, pt: Object) -> bool:
	var cmd: Object = war.get("cmd")
	var net: Object = war.get("net")
	if cmd == null or net == null or net.get("points") == null:
		return false
	var g0: Vector3 = cmd.call("_gate_of", team)
	var g1: Vector3 = cmd.call("_gate_of", cmd.call("_enemy_of", team))
	var mid: Vector3 = (g0 + g1) * 0.5
	var best: Object = null
	var best_k: = INF
	for q in net.points.points:
		var at: Vector3 = q.at
		var k: float = Vector2(at.x - mid.x, at.z - mid.z).length()
		if k < best_k:
			best_k = k
			best = q
	return best == pt






const COUNTER_MORE_R: = 260.0
static func counter_more(cmd: Object, team: int, avail: Array, pt: Object, have: Array, res: Object) -> Object:
	if not has(team, "counter_more") or pt == null:
		return null
	var war: Object = cmd.get("war")
	var best: Object = null
	var best_d: = COUNTER_MORE_R
	for sq in avail:
		if sq == res or have.has(sq) or (sq.alive() as Array).size() < 3 or sq.in_contact():
			continue
		if war != null and bool(war.call("is_picket", team, sq)):
			continue
		var d: float = (sq.centre() as Vector3).distance_to(pt.at)
		if d < best_d:
			best_d = d
			best = sq
	return best







const DEEP_KNOW: = 0.6
static func deep_k(cmd: Object, team: int, c: Dictionary, util: Dictionary) -> float:
	if not has(team, "deep_refused"):
		return 1.0
	var g: Object = cmd.get("game") if cmd != null else null
	var cq = RtsConquest.of(g) if g != null else null
	var net: Object = cmd.get("net") if cmd != null else null
	if cq == null or net == null or net.get("points") == null:
		return 1.0
	var t: Dictionary = c.get("target", {})
	if not t.has("at"):
		return 1.0
	var at: Vector3 = t.at
	var foe: int = int(cmd.call("_enemy_of", team))
	var gate: Vector3 = cmd.call("_gate_of", foe)
	var line: = INF
	for pt in net.points.points:
		var pa: Vector3 = pt.at
		if Vector2(pa.x - at.x, pa.z - at.z).length() < 40.0:
			return 1.0
		line = minf(line, Vector2(pa.x - gate.x, pa.z - gate.z).length())
	if Vector2(at.x - gate.x, at.z - gate.z).length() >= line * 0.95:
		return 1.0




	if has(team, "lead_real"):
		var known: bool = float(util.get("intel_raw", 0.0)) >= DEEP_KNOW
		if known and String(t.get("kind", "")) == "struct"\
		and float(cmd.call("threat_at", cmd.call("intel", team), at, THIN_R)) <= THIN_MEN:
			return 1.0
		if int(cq.held(team)) > int(cq.held(foe)) and not lead_holds(cmd, team):
			return 1.0 if known else 0.0
		if int(cq.held(team)) == int(cq.held(foe)) and crushes(cmd, team):
			return 1.0 if known else 0.0
	if int(cq.held(team)) >= int(cq.held(foe)):
		return 0.0
	return 1.0 if float(util.get("intel_raw", 0.0)) >= DEEP_KNOW else 0.0







static func keeps_section(team: int) -> bool:
	return has(team, "keep_section")







const FINISH_AT: = 30.0
static func closer_ok(cmd: Object, team: int) -> bool:
	if not has(team, "finish_bleed") and not has(team, "closer_behind"):
		return true
	var g: Object = cmd.get("game") if cmd != null else null
	var cq = RtsConquest.of(g) if g != null else null
	if cq == null:
		return true
	var foe: int = int(cmd.call("_enemy_of", team))
	if foe < cq.tickets.size() and float(cq.tickets[foe]) <= FINISH_AT:
		return true


	if has(team, "lead_real") and int(cq.held(team)) > int(cq.held(foe)) and not lead_holds(cmd, team):
		return true






	if has(team, "closer_behind"):
		return int(cq.held(team)) < int(cq.held(foe))
	return int(cq.held(team)) <= int(cq.held(foe))
















const LEAD_TICKETS: = 8.0
const CRUSH: = 2.0

const CRUSH_KNOWN: = 3.0

const LEAD_MEMO: = 1.0

static var _lead_memo: = {}




static func lead_holds(cmd: Object, team: int) -> bool:
	var g: Object = cmd.get("game") if cmd != null else null
	var cq = RtsConquest.of(g) if g != null else null
	if cq == null:
		return false
	var foe: int = int(cmd.call("_enemy_of", team))
	if int(cq.held(team)) <= int(cq.held(foe)):
		return false
	if not has(team, "lead_real"):
		return true
	if team < cq.tickets.size() and foe < cq.tickets.size()\
	and float(cq.tickets[team]) < float(cq.tickets[foe]) + LEAD_TICKETS:
		return false
	return not crushes(cmd, team)




static func crushes(cmd: Object, team: int) -> bool:
	if not has(team, "lead_real") or cmd == null:
		return false
	_same_match(cmd.get("game"))
	var now: float = float(cmd.call("_now"))
	var memo: Dictionary = _lead_memo.get(team, {})
	if not memo.is_empty() and now >= float(memo.t) and now - float(memo.t) < LEAD_MEMO:
		return bool(memo.crush)
	var out: = false
	var brain: Object = cmd.get("brain")
	var intel: Object = brain.get("intel") if brain != null else null
	if intel != null:
		var g: Object = cmd.get("game")
		var many: bool = g != null and int(g.cfg.teams) > 2
		var foe: int = int(cmd.call("_enemy_of", team))
		var seen: Dictionary = intel.call("mix_all", team, foe if many else -1)
		if RtsEstimator.count(seen) >= CRUSH_KNOWN:
			var theirs: float = RtsEstimator.men_equiv(seen) + float(brain.call("prior_men", team, foe if many else -1))
			var ours: float = RtsEstimator.men_equiv(brain.call("available", team))
			out = ours >= CRUSH * maxf(theirs, 1.0)
	_lead_memo[team] = {"t": now, "crush": out}
	return out



static func lead_summary(cmd: Object, team: int) -> String:
	if not has(team, "lead_real") or cmd == null:
		return ""
	var g: Object = cmd.get("game")
	var cq = RtsConquest.of(g) if g != null else null
	if cq == null:
		return ""
	var foe: int = int(cmd.call("_enemy_of", team))
	if team >= cq.tickets.size() or foe >= cq.tickets.size():
		return ""
	var word: = "level"
	if int(cq.held(team)) > int(cq.held(foe)):
		word = "holds" if lead_holds(cmd, team) else "pressed"
	elif int(cq.held(team)) < int(cq.held(foe)):
		word = "behind"
	return " lead[%s f%d/%d t%d/%d%s]" % [word, int(cq.held(team)), int(cq.held(foe)), roundi(float(cq.tickets[team])), 
		roundi(float(cq.tickets[foe])), " crush" if crushes(cmd, team) else ""]







const MIDDLE_FOUR: = 4
static func middle_four(war: Object, team: int, pt: Object, pool: Array) -> Object:
	if not has(team, "middle_four") or pt == null or int(pt.get("holder")) == team:
		return null
	if not _is_middle(war, team, pt):
		return null
	var cmd: Object = war.get("cmd")
	var mounted: Object = cmd.get("mounted") if cmd != null else null
	var force: Object = war.get("force")
	var src: Object = null
	var most: = 6
	for q in pool:
		if q == null or not is_instance_valid(q) or q.in_contact():
			continue
		if mounted != null and bool(mounted.call("holds_squad", q)):
			continue
		if force != null and bool(force.call("out_with_group", q)):
			continue
		var n: int = (q.alive() as Array).size()
		if n > most:
			most = n
			src = q
	if src == null:
		return null
	var at: Vector3 = pt.at
	var cands: Array = []
	for m in src.alive():
		if m == src.leader or m.suspended or m.body == null or m.body.stowed():
			continue
		if m.body.carrier != null:
			continue
		cands.append(m)
	if cands.size() < MIDDLE_FOUR:
		return null
	cands.sort_custom( func(a, b) -> bool:
		return a.body.global_position.distance_squared_to(at) < b.body.global_position.distance_squared_to(at))
	return war.call("party_of", team, cands.slice(0, MIDDLE_FOUR), at, 
		"four men sent to take the middle, point %s at (%d,%d)" % [String(pt.letter), roundi(at.x), roundi(at.z)])




static func _thin_or_own_flag(cmd: Object, team: int, at: Vector3) -> bool:
	var net: Object = cmd.get("net") if cmd != null else null
	if net == null or net.get("points") == null:
		return false
	for pt in net.points.points:
		var pa: Vector3 = pt.at
		if Vector2(pa.x - at.x, pa.z - at.z).length() > FLAG_NEAR:
			continue
		if int(pt.holder) == team:
			return true
		if int(pt.holder) >= 0:
			return float(cmd.call("threat_at", cmd.call("intel", team), pa, THIN_R)) <= THIN_MEN
		return false
	return false
















const FULL_MIN: = 4
const FULL_TO: = 6
const RELIEF_FAR: = 320.0


static func keeps_flag(team: int) -> bool:
	return has(team, "picket_full")






static func on_station(team: int, pt: Object) -> bool:
	return has(team, "picket_full") and pt != null and int(pt.holder) == team



static func picket_relief(war: Object, team: int, sq: Object, pt: Object, free: Array) -> int:
	if not has(team, "picket_full") or sq == null or pt == null or int(pt.holder) != team:
		return 0
	var have: int = (sq.alive() as Array).size()
	if have >= FULL_MIN:
		return 0
	var force: Object = war.get("force")
	var cmd: Object = war.get("cmd")
	var g: Object = war.get("game")
	if cmd == null or g == null:
		return 0
	var best: Object = null
	var best_d: = RELIEF_FAR
	for q in war.call("_unheld", free):
		if q == null or not is_instance_valid(q) or q == sq or q.in_contact():
			continue
		if bool(war.call("is_picket", team, q)) or bool(war.call("is_scout", team, q)):
			continue
		if force != null and bool(force.call("out_with_group", q)):
			continue
		if (q.alive() as Array).size() < 3:
			continue
		var d: float = (q.centre() as Vector3).distance_to(pt.at)
		if d < best_d:
			best_d = d
			best = q
	if best == null:
		return 0
	var cap: int = maxi(int(g.cfg.units_per_squad), FULL_TO)
	var men: Array = best.alive()
	var at: Vector3 = pt.at



	var has_eyes: = false
	for m0 in sq.alive():
		if m0.body != null and _long_eyes(m0.body):
			has_eyes = true
			break
	men.sort_custom( func(a, b) -> bool:
		if not has_eyes:
			var ea: bool = a.body != null and _long_eyes(a.body)
			var eb: bool = b.body != null and _long_eyes(b.body)
			if ea != eb:
				return ea
		return a.body.global_position.distance_squared_to(at) < b.body.global_position.distance_squared_to(at))
	var moved: = 0
	for m in men:
		if have + moved >= mini(FULL_TO, cap):
			break
		if m.suspended or m.body == null or m.body.stowed():
			continue
		g.call("transfer_man", m, sq)
		moved += 1
	if moved > 0:
		cmd._last_note[team] = "%d men to the picket on point %s, down to %d" % [moved, String(pt.letter), have]
		if (best.alive() as Array).is_empty():
			free.erase(best)
	return moved



static func _long_eyes(s: Object) -> bool:
	var k: int = int(s.cls.kind)
	return k == SoldierClass.Kind.LMG or k == SoldierClass.Kind.MARKSMAN or k == SoldierClass.Kind.SNIPER



static func picket_holds(cmd: Object, team: int, sq: Object) -> bool:
	if not has(team, "picket_full") or sq == null or cmd == null:
		return false
	var war: Object = cmd.get("war")
	var net: Object = cmd.get("net")
	if war == null or net == null or net.get("points") == null:
		return false
	for pt in net.points.points:
		if int(pt.holder) == team and war.call("picket_of", team, int(pt.index)) == sq:
			return true
	return false







static func skips_atgm(cmd: Object, team: int) -> bool:
	if not has(team, "no_atgm_early") or cmd == null:
		return false
	var net: Object = cmd.get("net")
	if net == null:
		return false
	return net.call("producer", team, Facility.Kind.FACTORY) == null










const FROZEN_S: = 30.0
const STORM_S: = 40.0
const STORM_GAP: = 30.0

static var _frozen: = {}


static func storms_flag(war: Object, team: int, sq: Object, pt: Object) -> bool:
	var frozen: = has(team, "frozen_flag")
	var pinned: = has(team, "pinned_storm")
	if not (frozen or pinned) or sq == null or pt == null:
		return false
	var cmd: Object = war.get("cmd")
	if cmd == null:
		return false
	_same_match(war.get("game"))
	var now: float = float(cmd.call("_now"))
	var per: Dictionary = _frozen.get(team, {})
	_frozen[team] = per
	var i: = int(pt.index)
	var st: Dictionary = per.get(i, {})
	per[i] = st
	if int(pt.holder) == team:
		st.clear()
		return false
	if st.has("until"):
		if float(st["until"]) > now:
			return true
		st.erase("until")
		st.erase("since")
		st["last"] = now
		return false
	var inside: = 0
	var r: float = float(pt.reach) + 2.0
	for m in sq.alive():
		if m.body == null:
			continue
		var p: Vector3 = m.body.global_position
		if Vector2(p.x - pt.at.x, p.z - pt.at.z).length() <= r:
			inside += 1
	var ct: float = float(pt.capture_t) if int(pt.capture_team) == team else 0.0
	if inside == 0:
		st.erase("since")
		st["ct"] = ct
		return pinned and _pinned(cmd, team, sq, pt, st, now)
	st.erase("pin_d")
	if not frozen:
		return false
	if not st.has("since") or ct > float(st.get("ct", 0.0)) + 0.05:
		st["since"] = now
	st["ct"] = ct
	if now - float(st["since"]) < FROZEN_S or now - float(st.get("last", -9999.0)) < STORM_GAP:
		return false
	st["until"] = now + STORM_S
	cmd.call("_assign", sq, {"at": pt.at, "task": RtsCommander.Task.STORM, "score": 99.0, "ref": null})
	cmd._plan[sq.get_instance_id()] = {"task": RtsCommander.Task.STORM, "at": pt.at, "since": now, "point": i}
	cmd._last_note[team] = "point %s will not turn with %d of ours on it: they storm it" % [String(pt.letter), inside]
	return true










const PIN_S: = 35.0
const PIN_GAIN: = 8.0
const PIN_R: = 60.0

const PIN_NEAR: = 80.0











const DIG_OUT_AGAIN_S: = 4.0

static var _dig_out: = {}

static var digger_outs_n: = 0


static func digger_out(cmd: Object, team: int) -> void :
	if not has(team, "digger_out") or cmd == null or not bool(cmd.call("staking_party", team)):
		return
	var net: Object = cmd.get("net")
	if net == null or RtsDigger.pads_wait(cmd, team):
		return
	_same_match(cmd.get("game"))
	var at: Vector3 = cmd.call("stake_point", team)
	if at == Vector3.INF:
		return
	var dg: Vehicle = null
	for v in net.call("digger_stakes", team):
		if dg == null or Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length()\
		< Vector2(dg.global_position.x - at.x, dg.global_position.z - at.z).length():
			dg = v
	if dg == null or Vector2(dg.global_position.x - at.x, dg.global_position.z - at.z).length() <= SupplyNet.STAKE_R * 0.6:
		return
	if dg.digger != null and float(dg.digger.get("_shy_t")) > 0.0:
		return
	var now: float = float(cmd.call("_now"))
	var st: Dictionary = _dig_out.get(team, {})
	var to: Variant = st.get("to")
	if to is Vector3 and Vector2((to as Vector3).x - at.x, (to as Vector3).z - at.z).length() < 4.0\
	and (dg.has_orders() or now - float(st.get("t", - INF)) < DIG_OUT_AGAIN_S):
		return
	dg.order_to(at)
	_dig_out[team] = {"to": at, "t": now}
	digger_outs_n += 1

static var pinned_n: = 0


static func _pinned(cmd: Object, team: int, sq: Object, pt: Object, st: Dictionary, now: float) -> bool:
	if not sq.in_contact():
		st.erase("pin_d")
		return false
	var c: Vector3 = sq.centre()
	var d: = Vector2(c.x - pt.at.x, c.z - pt.at.z).length()

	if d > PIN_NEAR:
		st.erase("pin_d")
		return false
	if not st.has("pin_d") or d < float(st["pin_d"]) - PIN_GAIN:
		st["pin_d"] = d
		st["pin_t"] = now
		return false
	if now - float(st["pin_t"]) < PIN_S or now - float(st.get("last", -9999.0)) < STORM_GAP:
		return false
	var intel = cmd.call("intel", team)
	var threat: float = maxf(float(cmd.call("threat_at", intel, c, PIN_R)), float(cmd.call("threat_at", intel, pt.at, PIN_R)))
	var n: int = (sq.alive() as Array).size()
	if float(n) < threat:
		return false
	st["until"] = now + STORM_S
	st.erase("pin_d")
	cmd.call("_assign", sq, {"at": pt.at, "task": RtsCommander.Task.STORM, "score": 99.0, "ref": null})
	cmd._plan[sq.get_instance_id()] = {"task": RtsCommander.Task.STORM, "at": pt.at, "since": now, "point": int(pt.index)}
	cmd._last_note[team] = "point %s: our party held %d m short of it in a fight: they storm it" % [String(pt.letter), roundi(d)]
	pinned_n += 1
	return true














const FLANK_OPENING_S: = 150.0
const FLANK_PENALTY: = 4.0
const WALK_K: = 1.15
const NEST_R: = 28.0
const NEST_STALL_M: = 57.0
const RACE_MARGIN_M: = 6.0
static func flank_pull(war: Object, team: int, pt: Object) -> float:
	if not has(team, "flank_first") or pt == null or int(pt.holder) >= 0:
		return 0.0
	var g: Object = war.get("game")
	var cq = RtsConquest.of(g) if g != null else null
	if cq == null or float(cq.get("_clock")) > FLANK_OPENING_S:
		return 0.0
	if not _is_middle(war, team, pt):
		return 0.0
	var cmd: Object = war.get("cmd")
	if cmd == null:
		return 0.0
	var mine: Vector3 = cmd.call("_gate_of", team)
	var theirs: Vector3 = cmd.call("_gate_of", cmd.call("_enemy_of", team))
	var dm: float = _walk_m(g, mine, pt.at)
	var dt: float = _walk_m(g, theirs, pt.at)
	if dm + RACE_MARGIN_M <= dt:
		return 0.0
	return - FLANK_PENALTY




static func _walk_m(g: Object, a: Vector3, b: Vector3) -> float:
	var d: = Vector2(b.x - a.x, b.z - a.z)
	var len_m: = d.length()
	var out: = len_m * WALK_K
	var nests: Variant = g.get("nests") if g != null else null
	if not (nests is Array) or len_m < 1.0:
		return out
	var dir: = d / len_m
	for n in nests:
		if n == null or not is_instance_valid(n) or not bool(n.get("neutral")) or bool(n.call("held")):
			continue
		var p: Vector3 = (n as Node3D).global_position
		var v: = Vector2(p.x - a.x, p.z - a.z)
		var along: = clampf(v.dot(dir), 0.0, len_m)
		if (v - dir * along).length() <= NEST_R:
			out += NEST_STALL_M
	return out








const RETAKE_S: = 150.0

static var _held_t: = {}



static func saw_flag(cmd: Object, team: int, pt: Object) -> void :
	if not has(team, "retake") or pt == null or cmd == null or int(pt.holder) != team:
		return
	_same_match(cmd.get("game"))
	var per: Dictionary = _held_t.get(team, {})
	_held_t[team] = per
	per[int(pt.index)] = float(cmd.call("_now"))



static func lost_lately(cmd: Object, team: int, pt: Object) -> bool:
	if not has(team, "retake") or pt == null or cmd == null or int(pt.holder) == team:
		return false
	var t: float = float((_held_t.get(team, {}) as Dictionary).get(int(pt.index), -9999.0))
	return float(cmd.call("_now")) - t < RETAKE_S




static var _match_id: = 0


static func _same_match(g: Object) -> void :
	var cq = RtsConquest.of(g) if g != null else null
	var id: int = cq.get_instance_id() if cq != null else 0
	if id != _match_id:
		_match_id = id
		_standoff.clear()
		_frozen.clear()
		_held_t.clear()
		_dig_out.clear()
		_lead_memo.clear()



static func standing_off(team: int, sq: Object) -> bool:
	if sq == null or not _standoff.has(team):
		return false
	var st: Dictionary = _standoff[team]
	return not bool(st.get("done", false)) and int(st.get("sq", -1)) == sq.get_instance_id()














const STANDOFF_M: = 85.0
const STANDOFF_OPENING_S: = 200.0
const STANDOFF_MAX_S: = 120.0
const STANDOFF_CLEAR: = 0.5
const STANDOFF_MEN: = 5
const STANDOFF_FROM: = 6
const STANDOFF_ON: = 25.0
const STANDOFF_EMPTY_S: = 25.0

static var _standoff: = {}



static func standoff_party(war: Object, team: int, pt: Object, pool: Array) -> Object:
	if not has(team, "standoff_b") or pt == null or int(pt.holder) == team:
		return null
	var g: Object = war.get("game")
	_same_match(g)
	if _standoff.has(team):
		return null
	var cq = RtsConquest.of(g) if g != null else null
	if cq == null or float(cq.get("_clock")) > STANDOFF_OPENING_S or not _is_middle(war, team, pt):
		return null
	var cmd: Object = war.get("cmd")
	if cmd == null:
		return null
	var mine: Vector3 = cmd.call("_gate_of", team)
	var theirs: Vector3 = cmd.call("_gate_of", cmd.call("_enemy_of", team))
	if _walk_m(g, mine, pt.at) + RACE_MARGIN_M <= _walk_m(g, theirs, pt.at):
		return null
	var force: Object = war.get("force")
	var mounted: Object = cmd.get("mounted")
	var src: Object = null
	var most: = STANDOFF_FROM - 1
	for q in pool:
		if q == null or not is_instance_valid(q) or q.in_contact():
			continue
		if bool(war.call("is_picket", team, q)) or bool(war.call("is_scout", team, q)):
			continue
		if force != null and bool(force.call("out_with_group", q)):
			continue
		if mounted != null and bool(mounted.call("holds_squad", q)):
			continue
		var n: int = (q.alive() as Array).size()
		if n > most:
			most = n
			src = q
	if src == null:
		return null
	var eyes: Array = []
	var rifles: Array = []
	for m in src.alive():
		if m == src.leader or m.suspended or m.body == null or m.body.stowed() or m.body.carrier != null:
			continue
		var k: int = int(m.body.cls.kind)
		if k == SoldierClass.Kind.LMG or k == SoldierClass.Kind.MARKSMAN or k == SoldierClass.Kind.SNIPER:
			eyes.append(m)
		elif k == SoldierClass.Kind.RIFLEMAN:
			rifles.append(m)
	if eyes.is_empty():
		return null
	var men: Array = eyes.slice(0, STANDOFF_MEN)
	for m in rifles:
		if men.size() >= STANDOFF_MEN:
			break
		men.append(m)
	if men.size() < 3:
		return null
	var sq: Object = war.call("party_of", team, men, pt.at, 
		"%d men to stand off point %s and shoot its pair, %d with long eyes" % [men.size(), String(pt.letter), eyes.size()])
	if sq != null:
		_standoff[team] = {"sq": sq.get_instance_id(), "pt": int(pt.index), "posted": -1.0, "done": false}
	return sq




static func standoff_order(war: Object, team: int, sq: Object, pt: Object) -> bool:
	if not has(team, "standoff_b") or sq == null or pt == null or not _standoff.has(team):
		return false
	var st: Dictionary = _standoff[team]
	if bool(st.get("done", false)) or int(st.get("sq", -1)) != sq.get_instance_id() or int(st.get("pt", -1)) != int(pt.index):
		return false
	var cmd: Object = war.get("cmd")
	if cmd == null or int(pt.holder) == team:
		st["done"] = true
		return false
	var now: float = float(cmd.call("_now"))
	var threat: float = float(cmd.call("threat_at", cmd.call("intel", team), pt.at, 40.0))
	var posted: float = float(st.get("posted", -1.0))
	if posted < 0.0:
		var mine: Vector3 = cmd.call("_gate_of", team)
		var d: = Vector3(mine.x - pt.at.x, 0.0, mine.z - pt.at.z)
		var at: Vector3 = pt.at + (d.normalized() * STANDOFF_M if d.length() > 1.0 else Vector3.ZERO)
		cmd.call("_assign", sq, {"at": at, "task": RtsCommander.Task.FIREBASE, "score": 99.0, "ref": null})
		cmd._plan[sq.get_instance_id()] = {"task": RtsCommander.Task.FIREBASE, "at": at, "since": now, "point": int(pt.index)}
		st["posted"] = now
		st["at"] = at
		return true





	var on_post: = false
	var at2: Vector3 = st.get("at", pt.at)
	for m in sq.alive():
		if m.body != null and Vector2(m.body.global_position.x - at2.x, m.body.global_position.z - at2.z).length() <= STANDOFF_ON:
			on_post = true
			break
	if threat >= STANDOFF_CLEAR:
		st["seen_them"] = true
		st.erase("clear_since")
	elif on_post and pt.sees(team):
		if not st.has("clear_since"):
			st["clear_since"] = now
	var go: = false
	var why: = ""
	if bool(st.get("seen_them", false)) and threat < STANDOFF_CLEAR and on_post:
		go = true
		why = "their pair gone"
	elif st.has("clear_since") and now - float(st["clear_since"]) >= STANDOFF_EMPTY_S:
		go = true
		why = "nobody of theirs came"
	elif now - posted > STANDOFF_MAX_S:
		go = true
		why = "still held at the stand-off's end"
	if go:
		st["done"] = true
		cmd._last_note[team] = "point %s: %s -- the stand-off walks on to take it" % [String(pt.letter), why]
		return false
	return true
