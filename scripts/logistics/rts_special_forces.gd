class_name RtsSpecialForces
extends RefCounted




















const AFTER_S: = 300.0

const ARMY_MEN: = 16

const RICH_K: = 1.3

const AGAIN_S: = 150.0

const SHORT_M: = 70.0

const SAFE_R: = 45.0

const FRESH_S: = 40.0

const HOLD_S: = 300.0
const LAST_MEN: = 2


static var _job: = {}

static var _gone: = {}

static var calls: = {}
static var last_why: = {}



static func answer(cmd, team: int, floor_supply: float) -> bool:
	if not SpecialForces.side_has(team) or cmd == null:
		return false
	var game = cmd.game
	var net = cmd.net
	if game == null or net == null or not SquadCards.rts_on(game):
		return false
	var unit: = SquadCards.unit_of(SquadCards.SF_CARD)
	if not bool(cmd._unit_allowed(team, Facility.Kind.BARRACKS, unit)):
		return _no(team, "not allowed")
	var now: float = cmd._now()
	if SpecialForces.busy(game, team, -1):
		return false
	if _job.has(team):

		_job.erase(team)
		_gone[team] = now

	var round_t: = float(game.get("_round_t")) if game.get("_round_t") != null else now
	if round_t < AFTER_S:
		return _no(team, "too early")
	if now - float(_gone.get(team, - INF)) < AGAIN_S:
		return _no(team, "the last one just lost")
	if net.producer(team, Facility.Kind.BARRACKS, false) == null:
		return _no(team, "no barracks working")
	if int(cmd._men(team)) < ARMY_MEN:
		return _no(team, "army too small")
	var cost: = ParaDrop.price_for(game, team)
	if net.balance(team) < cost * RICH_K + floor_supply:
		return _no(team, "not rich enough")
	var pd: = ParaDrop.ensure(game)
	if pd == null:
		return false
	var job: = pick(cmd, team, pd)
	if job.is_empty():
		return _no(team, "nothing worth it in reach")
	var why: = pd.call_down(team, -1, job.zone)
	if why != "":
		return _no(team, why)
	job["t"] = now
	_job[team] = job
	calls[team] = int(calls.get(team, 0)) + 1
	last_why.erase(team)
	var note: = "special forces called down by %s %s (%d,%d)" % ["the point" if job.kind == "point" else "their base", 
		String(job.get("name", "")), roundi(job.at.x), roundi(job.at.z)]
	if cmd.get("_last_note") is Dictionary:
		cmd._last_note[team] = note
	if PlayLog.on:
		PlayLog.note("SF", "%s's general: %s" % [PlayLog.side(team), note])
	return true


static func _no(team: int, why: String) -> bool:
	last_why[team] = why
	return false



static func pick(cmd, team: int, pd: ParaDrop) -> Dictionary:
	var game = cmd.game
	var net = cmd.net
	var bases: = SpecialForces.bases(game, team)
	if bases.is_empty():
		return {}
	var pic = cmd._pic(team)
	var best: = {}
	var best_score: = - INF
	var pts = net.get("points")
	if pts != null and pts.get("points") != null:
		for p in pts.points:
			if p.holder == team and not (p.being_taken() and p.capture_team != team):
				continue
			var score: = 1.0
			if p.holder >= 0 and p.holder != team:
				score = 3.0
			elif p.being_taken() and p.capture_team != team:
				score = 2.5
			var zone: = _zone_for(game, team, pd, pic, p.at, bases)
			if zone == Vector3.INF:
				continue
			score -= _nearest(bases, p.at) / 600.0
			if score > best_score:
				best_score = score
				best = {"at": p.at, "zone": zone, "kind": "point", "name": String(p.letter), "ref": p}
	if pic != null and pic.get("bases") is Dictionary:
		for id in pic.bases:
			var e: Dictionary = pic.bases[id]
			if int(e.get("team", -1)) == team:
				continue
			var f = instance_from_id(int(id))
			if f == null or not is_instance_valid(f) or float(f.get("hp")) <= 0.0:
				continue
			var at: Vector3 = e.get("at", (f as Node3D).global_position)
			var zone: = _zone_for(game, team, pd, pic, at, bases)
			if zone == Vector3.INF:
				continue
			var score: = 1.6 - _nearest(bases, at) / 600.0
			if score > best_score:
				best_score = score
				best = {"at": at, "zone": zone, "kind": "base", "name": "", "ref": f}
	return best





static func _zone_for(game, team: int, pd: ParaDrop, pic, at: Vector3, bases: Array) -> Vector3:
	var home: Vector3 = bases[0]
	for b: Vector3 in bases:
		if SpecialForces._flat(b, at) < SpecialForces._flat(home, at):
			home = b
	var back: = Vector3(home.x - at.x, 0.0, home.z - at.z)
	if back.length() < 1.0:
		return Vector3.INF
	back = back.normalized()
	var side: = Vector3( - back.z, 0.0, back.x)
	for short: float in [SHORT_M, SHORT_M + 35.0, SHORT_M - 25.0, SHORT_M + 70.0]:
		for lat: float in [0.0, 30.0, -30.0]:
			var z: = at + back * short + side * lat
			z = Vector3(z.x, 0.0, z.z)
			if SpecialForces.why_not(game, team, z) != "":
				continue
			if not _safe(pic, z):
				continue
			if pd._spots(z, SpecialForces.MEN).size() < SpecialForces.MEN:
				continue
			return z
	return Vector3.INF



static func _safe(pic, z: Vector3) -> bool:
	if pic == null or not (pic.get("contacts") is Dictionary):
		return true
	var now: = float(SimClock.ms()) / 1000.0
	for id in pic.contacts:
		var c: Dictionary = pic.contacts[id]
		var pos = c.get("pos", null)
		if not (pos is Vector3):
			continue
		var t: = float(c.get("time", now))
		if now - t > FRESH_S:
			continue
		if SpecialForces._flat(pos as Vector3, z) < SAFE_R:
			return false
	return true


static func _nearest(bases: Array, at: Vector3) -> float:
	var best: = INF
	for b: Vector3 in bases:
		best = minf(best, SpecialForces._flat(b, at))
	return best



static func step(w, team: int, free: Array) -> int:
	if not _job.has(team):
		return 0
	var job: Dictionary = _job[team]
	var sq: Squad = SpecialForces.live_team(w.cmd.game, team, -1)
	if sq == null or not free.has(sq):
		return 0
	var now: float = w.cmd._now()
	var left: = (sq.alive() as Array).size()
	var done: = left <= LAST_MEN or now - float(job.get("t", now)) > HOLD_S
	var ref = job.get("ref")
	if String(job.kind) == "point":
		if ref != null and int(ref.holder) == team and not ref.being_taken():
			done = true
	elif ref == null or not is_instance_valid(ref) or float(ref.get("hp")) <= 0.0:
		done = true
	if done:
		job["ref"] = null
		job["done"] = true
		return 0
	if bool(job.get("done", false)):
		return 0
	free.erase(sq)
	if w.force != null:
		w.force.release(sq)
	var sid: int = sq.get_instance_id()
	var at: Vector3 = job.at
	var task: int = RtsCommander.Task.CAPTURE if String(job.kind) == "point" else RtsCommander.Task.RAID
	var st: Dictionary = w.cmd._plan.get(sid, {})
	var same: bool = int(st.get("task", -1)) == task and (st.get("at", Vector3.INF) as Vector3).distance_to(at) < 1.0
	if not same:
		for m in sq.alive():
			if SoldierBrain.posts(m.stance):
				m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
			if m.has_order():
				m.clear_order()
		w.cmd._assign(sq, {"at": at, "task": task, "score": 99.0, "ref": null, "ring": task == RtsCommander.Task.CAPTURE})
		w.cmd._plan[sid] = {"task": task, "at": at, "since": now, "sf": true}
		w._note[team] = "special forces on %s (%d,%d)" % ["the point" if task == RtsCommander.Task.CAPTURE else "their base", 
			roundi(at.x), roundi(at.z)]
		w.cmd._last_note[team] = String(w._note[team])
	return 1



static func reset() -> void :
	_job.clear()
	_gone.clear()
	calls.clear()
	last_why.clear()
