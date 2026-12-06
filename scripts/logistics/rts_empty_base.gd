class_name RtsEmptyBase
extends RefCounted








































static var on: bool = not UserArgs.args.has("--oldemptybase")
static var talk: bool = UserArgs.args.has("--emptybaselog")









static var rush_on: bool = not UserArgs.args.has("--oldfobrush")
const RUSH_NEAR: = 900.0

const RUSH_PACE: = 1.3

const VIA_R: = 75.0
const VIA_REACHED: = 25.0

const VIA_BEARINGS: = [1.22, -1.22, 1.92, -1.92]



const NEAR: = 120.0


const EMPTY_R: = 60.0

const EMPTY_THREAT: = 0.5

const LOST_S: = 150.0

const AGAIN_S: = 45.0


const FRESH_S: = 30.0

const LIVE_MS: = 30000



const HELD_AGAIN_S: = 120.0

const SWEEP_AFTER: = 12.0


const JOB_MAX_S: = 300.0




const POST_FAR: = 150.0
static func can_wait(task: int, to_post: = 0.0) -> bool:
	match task:
		RtsCommander.Task.SCREEN, RtsCommander.Task.FEINT, RtsCommander.Task.SCOUT, RtsCommander.Task.MUSTER, \
		RtsCommander.Task.RESERVE, RtsCommander.Task.INTERDICT, RtsCommander.Task.REARM:
			return true
		RtsCommander.Task.GARRISON:
			return to_post > POST_FAR
	return false



static func _to_post(sq, st: Dictionary) -> float:
	var at = st.get("at")
	if not (at is Vector3) or not (at as Vector3).is_finite():
		return 0.0
	return (sq.centre() as Vector3).distance_to(at as Vector3)

const RIFLES: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.MARKSMAN, 
	SoldierClass.Kind.SUPPORT, SoldierClass.Kind.ROCKET]

const NOT_THEIRS: = [SoldierClass.Kind.MORTAR, SoldierClass.Kind.MORTAR_AMMO, SoldierClass.Kind.CREW, 
	SoldierClass.Kind.PORTER, SoldierClass.Kind.MEDEVAC, SoldierClass.Kind.DRONE, SoldierClass.Kind.ATGM, 
	SoldierClass.Kind.ATGM_AMMO]

var cmd = null

var _jobs: = {}

var _cool: = {}

var sent: = {}
var took: = {}


var _live_ms: = PackedInt64Array()


func setup(c) -> void :
	cmd = c
	_live_ms.resize(16)
	_live_ms.fill(0)





func live(team: int) -> bool:
	if not on or team < 0 or team >= _live_ms.size():
		return false
	var t: int = _live_ms[team]
	return t > 0 and SimClock.ms() - t < LIVE_MS



func holds(sq) -> bool:
	if not on or sq == null or not is_instance_valid(sq):
		return false
	var sid: int = sq.get_instance_id()
	for k in _jobs:
		for id in _jobs[k]:
			if int((_jobs[k][id] as Dictionary).get("sid", 0)) == sid:
				return true
	return false





func keep(team: int, free: Array) -> Array:
	var out: Array = []
	if not on or cmd == null or cmd.war == null or cmd.net == null:
		return out
	var k: int = cmd._gk(team)
	var mine: Dictionary = _jobs.get(k, {})
	if mine.is_empty():
		return out
	var cool: Dictionary = _cool.get(k, {})
	var now: float = cmd._now()
	var pic: RtsPicture = cmd._pic(team)
	var contacts: Array = pic.contact_list() if pic != null else []
	for id in mine.keys():
		var job: Dictionary = mine[id]
		var b = instance_from_id(int(id))
		var sq = instance_from_id(int(job.get("sid", 0)))
		if b == null or not is_instance_valid(b) or not (b is Fob) or float((b as Fob).hp) <= 0.0:
			mine.erase(id)
			continue
		var f: Fob = b
		if int(f.team) == team:
			took[team] = int(took.get(team, 0)) + 1
			_say(team, "their base at (%d,%d) is ours" % [roundi(f.global_position.x), roundi(f.global_position.z)])
			mine.erase(id)
			continue
		if sq == null or not is_instance_valid(sq) or (sq.alive() as Array).is_empty() or int(sq.team) != team\
		or not free.has(sq):
			mine.erase(id)
			continue
		var inside: bool = _inside(f, sq)


		if not inside and not _empty(pic, contacts, f):
			cool[id] = now + HELD_AGAIN_S
			_say(team, "their base at (%d,%d) is held after all: %s let go" % [roundi(f.global_position.x), 
				roundi(f.global_position.z), String(sq.name)])
			mine.erase(id)
			continue
		if not inside and sq.in_contact():
			cool[id] = now + HELD_AGAIN_S
			mine.erase(id)
			continue

		var lost: float = float(job.get("lost", LOST_S))
		var job_max: float = maxf(JOB_MAX_S, lost + JOB_MAX_S - LOST_S)
		if now - float(job.get("since", now)) > job_max:
			cool[id] = now + HELD_AGAIN_S
			_say(team, "%s has not taken their base at (%d,%d) in %d s: let go" % [String(sq.name), 
				roundi(f.global_position.x), roundi(f.global_position.z), int(job_max)])
			mine.erase(id)
			continue
		if not inside and now - float(job.get("since", now)) > lost:
			cool[id] = now + AGAIN_S
			_say(team, "%s did not get into their base at (%d,%d) in %d s: let go" % [String(sq.name), 
				roundi(f.global_position.x), roundi(f.global_position.z), int(lost)])
			mine.erase(id)
			continue
		_order(team, f, sq, job, now, inside)
		out.append(sq)
	_jobs[k] = mine
	_cool[k] = cool
	return out




func find(team: int) -> int:
	if not on or cmd == null or cmd.war == null or cmd.net == null:
		return 0
	if team >= 0 and team < _live_ms.size():
		_live_ms[team] = SimClock.ms()
	var pic: RtsPicture = cmd._pic(team)
	if pic == null or pic.bases.is_empty():
		return 0
	var net: SupplyNet = cmd.net
	var k: int = cmd._gk(team)
	var mine: Dictionary = _jobs.get(k, {})
	var cool: Dictionary = _cool.get(k, {})
	var now: float = cmd._now()
	var contacts: Array = pic.contact_list()
	var squads: Array = []
	var asked: = false
	var busy: = {}
	for id in mine:
		busy[int((mine[id] as Dictionary).get("sid", 0))] = true
	var n: = 0

	var rush: bool = rush_on and ExpGeneral.on(team)
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team == team or f.team < 0 or not f.built or f.hp <= 0.0\
		or f.invulnerable or f.post:
			continue
		var id: int = f.get_instance_id()
		if mine.has(id) or not pic.bases.has(id) or now < float(cool.get(id, - INF)):
			continue

		if now - float((pic.bases[id] as Dictionary).get("when", - INF)) > FRESH_S:
			continue
		var at: Vector3 = f.global_position
		if not _empty(pic, contacts, f):
			if talk:
				print("[emptybase] %s: their base at (%d,%d) is not empty by its picture" % [
					Game.TEAM_NAME[team], roundi(at.x), roundi(at.z)])
			continue
		if not asked:
			squads = cmd._my_squads(team)
			asked = true
		var best = null
		var best_d: = RUSH_NEAR if rush else NEAR
		for sq in squads:
			if busy.has(sq.get_instance_id()) or not _spare(team, sq):
				continue
			var d: float = (sq.centre() as Vector3).distance_to(at)
			if d < best_d:
				best_d = d
				best = sq
		if best == null:
			if talk:
				var near: = PackedStringArray()
				for sq in squads:
					var dn: float = (sq.centre() as Vector3).distance_to(at)
					if dn < NEAR * 2.0:
						near.append("%s %dm %s" % [String(sq.name), roundi(dn), _why_not(team, sq)])
				print("[emptybase] %s: their base at (%d,%d) reads empty, no section within %d m to spare [%s]" % [
					Game.TEAM_NAME[team], roundi(at.x), roundi(at.z), int(RUSH_NEAR if rush else NEAR), "; ".join(near)])
			continue
		var sid: int = best.get_instance_id()
		busy[sid] = true
		var was: Dictionary = cmd._plan.get(sid, {})
		var job: = {"sid": sid, "since": now, "dfd": -1.0}
		var how: = "walks into"
		if rush:
			job["lost"] = LOST_S + best_d / RUSH_PACE
			var via: Vector3 = _flank_via(team, f, best, contacts)
			if via != Vector3.INF:
				job["via"] = via
				job["via_until"] = now + (best as Object).centre().distance_to(via) / RUSH_PACE + 40.0
				how = "rushes round the flank (by (%d,%d)) into" % [roundi(via.x), roundi(via.z)]
			else:
				how = "rushes %d m into" % roundi(best_d)
		mine[id] = job
		if cmd.war.force != null:
			cmd.war.force.release(best)
		sent[team] = int(sent.get(team, 0)) + 1
		var note: = "%s (%d men, off %s) %s their base at (%d,%d): nobody home" % [String(best.name), 
			(best.alive() as Array).size(), _task_name(int(was.get("task", -1))), how, roundi(at.x), roundi(at.z)]
		cmd._last_note[team] = note
		print("[emptybase] %s %s %s" % [cmd.war._clock(), Game.TEAM_NAME[team], note])
		_order(team, f, best, job, now, false)
		n += 1
	_jobs[k] = mine
	return n




func _order(team: int, f: Fob, sq, job: Dictionary, now: float, inside: bool) -> void :
	var sid: int = sq.get_instance_id()
	var at: Vector3 = f.global_position
	if inside and f.contested:
		if float(job.get("dfd", -1.0)) < 0.0:
			job["dfd"] = now
		if now - float(job.dfd) >= SWEEP_AFTER:
			sq.cmd = Squad.Cmd.ASSAULT
			sq.cmd_at = at
			sq.objective = at
			cmd._plan[sid] = {"task": RtsCommander.Task.STORM, "at": at, "since": float(job.get("since", now)), 
				"ref": f}
			job.erase("plan")
			return
	else:
		job["dfd"] = -1.0


	if job.has("via") and not inside:
		var via: Vector3 = job.via
		if (sq.centre() as Vector3).distance_to(via) > VIA_REACHED and now < float(job.get("via_until", INF)):
			cmd._assign(sq, {"at": via, "task": RtsCommander.Task.CAPTURE, "score": 99.0, "ref": f})
			return
		job.erase("via")
		_say(team, "%s is round their base's flank at (%d,%d): in" % [String(sq.name), roundi(via.x), roundi(via.z)])

	if job.has("plan"):
		cmd._plan[sid] = job.plan
	var taker = cmd.war._taker(team, {"at": at, "kind": "struct", "ref": f, "id": f.get_instance_id()}, [sq])
	if taker == null:

		cmd.war._off_own_targets(sq)
		cmd._assign(sq, {"at": at, "task": RtsCommander.Task.CAPTURE, "score": 99.0, "ref": f})
	job["plan"] = cmd._plan.get(sid, {})





func _flank_via(team: int, f: Fob, sq, contacts: Array) -> Vector3:
	if cmd.war.force == null or cmd.brain == null or cmd.game == null or cmd.game.arena == null:
		return Vector3.INF
	var at: Vector3 = f.global_position
	var from: Vector3 = sq.centre()
	var back: = Vector3(from.x - at.x, 0.0, from.z - at.z)
	if back.length() < VIA_R * 1.6:
		return Vector3.INF
	back = back.normalized()
	var half: float = float(cmd.game.arena.half)
	var dg: RtsDanger = cmd.brain.danger
	var avoid: float = RtsSettings.i().ai_danger_avoid
	var best: = Vector3.INF
	var best_c: = INF
	for a: float in VIA_BEARINGS:
		var raw: Vector3 = at + back.rotated(Vector3.UP, a) * VIA_R
		if absf(raw.x) > half - RtsFlank.EDGE or absf(raw.z) > half - RtsFlank.EDGE:
			continue
		var place: Vector3 = cmd.war.force._free(raw)
		if place.distance_to(raw) > 30.0:
			continue
		var c: float = RtsFlank._cost(dg, cmd, contacts, team, from, place, at, avoid)
		if c < best_c:
			best_c = c
			best = place
	return best




func _empty(pic: RtsPicture, contacts: Array, f: Fob) -> bool:
	var at: Vector3 = f.global_position
	if cmd.threat_at(contacts, at, EMPTY_R) >= EMPTY_THREAT:
		return false
	if pic != null:
		for hid in pic.hulls:
			var h: Dictionary = pic.hulls[hid]
			var v = h.get("v")

			if v == null or not is_instance_valid(v) or (v as Vehicle).dead or (v as Vehicle).is_logistics():
				continue
			if (h.at as Vector3).distance_to(at) <= EMPTY_R:
				return false
	return true



static func _inside(f: Fob, sq) -> bool:
	for m in sq.alive():
		if m.body != null and is_instance_valid(m.body) and f.in_capture_zone(m.body.global_position):
			return true
	return false



func _spare(team: int, sq) -> bool:
	if sq == null or not is_instance_valid(sq) or sq.in_contact():
		return false
	var st: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
	if not can_wait(int(st.get("task", -1)), _to_post(sq, st)):
		return false
	if cmd.war.is_picket(team, sq):
		return false
	if cmd.war.force != null and cmd.war.force.out_with_group(sq):
		return false
	if cmd.mounted != null and cmd.mounted.holds_squad(sq):
		return false
	if HowitzerCrew.hides_squad(sq):
		return false
	if cmd.ops != null:
		for op in cmd.ops._ops.get(cmd.ops._k(team), []):
			if (op.squads as Array).has(sq):
				return false
	var rifles: = 0
	for m in sq.alive():
		if m.body == null or not is_instance_valid(m.body):
			continue
		var kind: int = int(m.body.cls.kind)
		if NOT_THEIRS.has(kind) or m.body.carrier != null or m.body.stowed():
			return false
		if RIFLES.has(kind) and not m.suspended:
			rifles += 1
	return rifles >= 1



func _why_not(team: int, sq) -> String:
	if sq == null or not is_instance_valid(sq):
		return "gone"
	if sq.in_contact():
		return "in contact"
	var st: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
	if not can_wait(int(st.get("task", -1)), _to_post(sq, st)):
		return "on %s" % _task_name(int(st.get("task", -1)))
	if cmd.war.is_picket(team, sq):
		return "a picket"
	if cmd.war.force != null and cmd.war.force.out_with_group(sq):
		return "out with a group"
	if cmd.mounted != null and cmd.mounted.holds_squad(sq):
		return "mounted"
	return "an operation's, a crew, or no rifleman" if not _spare(team, sq) else "free"


static func _task_name(t: int) -> String:
	var names: Array = RtsCommander.Task.keys()
	return String(names[t]).to_lower() if t >= 0 and t < names.size() else "nothing"


func _say(team: int, what: String) -> void :
	cmd._last_note[team] = what
	print("[emptybase] %s %s %s" % [cmd.war._clock(), Game.TEAM_NAME[team], what])



func summary(team: int) -> String:
	if not on:
		return ""
	var s: int = int(sent.get(team, 0))
	var t: int = int(took.get(team, 0))
	var live: = 0
	for k in _jobs:
		for id in _jobs[k]:
			var o = instance_from_id(int((_jobs[k][id] as Dictionary).get("sid", 0)))
			if o != null and is_instance_valid(o) and int(o.team) == team:
				live += 1
	if s == 0 and live == 0:
		return ""
	return "empty_base[in %d | sent %d taken %d]" % [live, s, t]
