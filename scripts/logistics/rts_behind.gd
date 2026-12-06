class_name RtsBehind
extends RefCounted






























static var blow_on: bool = not UserArgs.args.has("--oldlosinghold") and RtsAirTask.round2()
static var airborne_fit_on: bool = not UserArgs.args.has("--oldairbornefit") and RtsAirTask.round2()
static var idle_watch_on: bool = not UserArgs.args.has("--oldidlearmy") and RtsAirTask.round2()
static var raids_on: bool = not UserArgs.args.has("--oldbehindraids") and RtsAirTask.round2()


const BAR_K: = 0.5
const FLAG_K: = 0.7

const IDLE_S: = 60.0
const IDLE_MEN: = 8
const IDLE_HULLS: = 2

const IDLE_FEAS: = 0.85

const RAID_K: = 1.5
const GUNS_K: = 1.33


var _busy: = {}

var _idle: = {}
var idle_picks: = 0
var blows: = 0
var looks: = 0



static func of(brain) -> RtsBehind:
	if brain == null:
		return null
	if not (brain as Object).has_meta(&"rts_behind"):
		(brain as Object).set_meta(&"rts_behind", RtsBehind.new())
	return (brain as Object).get_meta(&"rts_behind") as RtsBehind






func best_behind(closer, team: int, force: RtsForce, groups: Array, mix: Dictionary) -> Dictionary:
	var brain: RtsBrain = closer.brain
	var cmd = closer.cmd
	var net: SupplyNet = closer.net
	var out: = {"ok": false}
	if brain == null or cmd == null or net == null or force == null:
		return out
	var foe: int = cmd._enemy_of(team)
	var cands: Array = []
	for t: Dictionary in force._structs(team, [] if RtsCloser.taken_ok_on else groups, false):
		if bool(t.get("shed", false)) or not (t.get("ref") is Fob):
			continue
		var f: = t.ref as Fob
		if int(f.team) != foe or net.is_main_fob(f):
			continue
		cands.append([t, 1.0])
	for t: Dictionary in force._ground(team, []):
		if String(t.get("kind", "")) != "point":
			continue
		var pt = force._ground_obj(t)
		if pt == null or int(pt.holder) != foe:
			continue
		cands.append([t, FLAG_K])
	var best_d: = INF
	var top: = -1.0
	for c: Array in cands:
		var t: Dictionary = c[0]
		var at: Vector3 = t.at
		var plan: int = RtsForce.Plan.RAID if (String(t.get("kind", "")) == "point" and float(t.get("d", 0.0)) < 3.0)\
		else RtsForce.Plan.ASSAULT
		var def: Dictionary = brain.defence(team, at, 70.0, RtsBrain._prior_share(t))
		var r: float = RtsEstimator.ratio(mix, def.mix, float(def.fort), float(def.unc))
		var want: float = brain.threshold(team, plan, at)
		var rr: float = 99.0 if is_inf(r) else r
		if rr >= want:
			var d: float = force._from_front(team, at) * float(c[1])
			if d < best_d:
				best_d = d
				out = {"ok": true, "target": t, "ratio": r, "want": want, "plan": plan}
		elif not bool(out.ok) and rr > top:
			top = rr
			out = {"ok": false, "target": t, "ratio": r, "want": want, "plan": plan}
	return out






static func lifter_to_hand(cmd, team: int) -> bool:
	if cmd == null or cmd.air == null or cmd.game == null:
		return false
	var wait: float = maxf(RtsSettings.i().ai_mass_wait, 20.0) * 0.5
	for v: Vehicle in cmd.game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player or v.heli == null:
			continue
		if not cmd.air.can_lift(v) or v.heli.down() or v.heli.damaged():
			continue
		if v.hp < v.max_hp() * Helicopter.HURT_HOME:
			continue
		if cmd.air.idle(v):
			return true
		var left: float = float(v.heli.rearm_left())
		if not v.heli.airborne() and left > 0.0 and left <= wait:
			return true
	return false






static var needs_fit_on: bool = not UserArgs.args.has("--oldneedsfit") and RtsAirTask.round2()


static func armour_to_hand(force: RtsForce, team: int, n: int) -> bool:
	if force == null:
		return false
	var have: = int(force._loose_roles(team).get("armour", 0))
	if have >= n:
		return true

	return have + force._queued(team, Facility.Kind.FACTORY) >= n






func idle_due(force: RtsForce, team: int, groups: Array) -> bool:
	_idle[team] = false
	if not idle_watch_on or force == null or force.cmd == null:
		return false
	var now: float = force.cmd._now()
	var k: int = force._k(team)
	var busy: = false
	for g: Dictionary in groups:
		if int(g.plan) != RtsForce.Plan.PROBE:
			busy = true
			break
	if not busy and force.cmd.ops != null:
		for kind: int in _offensive():
			if force.cmd.ops.running(team, kind):
				busy = true
				break
	if busy or not _busy.has(k):
		_busy[k] = now
		return false
	if now - float(_busy[k]) < IDLE_S:
		return false
	var men: int = int(force.cmd._men(team)) - (int(force.war.picket_men(team)) if force.war != null else 0)
	var hulls: = 0
	for v: Vehicle in force.game.vehicles:
		if force._hull_free(team, v):
			hulls += 1
	var due: bool = men >= IDLE_MEN or hulls >= IDLE_HULLS
	_idle[team] = due
	return due


func idle_now(team: int) -> bool:
	return idle_watch_on and bool(_idle.get(team, false))



func idle_for(force: RtsForce, team: int) -> float:
	if force == null or force.cmd == null:
		return 0.0
	var k: int = force._k(team)
	if not _busy.has(k):
		return 0.0
	return maxf(float(force.cmd._now()) - float(_busy[k]), 0.0)




func idle_pick(team: int, rows: Array) -> Dictionary:
	for r: Dictionary in rows:
		var c: Dictionary = r.c
		if int(c.plan) == RtsForce.Plan.PROBE:
			continue
		if float((r.u as Dictionary).get("feas_raw", 0.0)) >= IDLE_FEAS:
			idle_picks += 1
			return c
	var best: = {}
	var best_v: = -1.0
	for r: Dictionary in rows:
		var v: float = float((r.u as Dictionary).get("v", 0.0))
		if v > best_v:
			best_v = v
			best = r.c
	if best.is_empty():
		return {}
	looks += 1
	_idle[team] = false
	return {"plan": RtsForce.Plan.PROBE, "target": best.target, "score": float(best.get("score", 1.0))}


static func _offensive() -> Array:
	return [RtsOps.Kind.ROAD_RAID, RtsOps.Kind.HUNT, RtsOps.Kind.COUNTER, RtsOps.Kind.AIR_ASSAULT, 
		RtsOps.Kind.RESCUE, RtsOps.Kind.TUNNEL_RAID]





static func raid_k(cmd, team: int) -> float:
	if not raids_on or cmd == null or cmd.brain == null:
		return 1.0
	return RAID_K if cmd.brain.losing(team) else 1.0



static func guns_k(brain, team: int) -> float:
	if not raids_on or brain == null:
		return 1.0
	return GUNS_K if brain.losing(team) else 1.0



func summary(force: RtsForce, team: int) -> String:
	if not (blow_on or idle_watch_on):
		return ""
	return " behind[idle %ds picks=%d looks=%d blows=%d]" % [roundi(idle_for(force, team)), idle_picks, looks, blows]
