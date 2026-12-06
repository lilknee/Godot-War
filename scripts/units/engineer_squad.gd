class_name EngineerSquad
extends RefCounted













































static var on: bool = not UserArgs.args.has("--noengineers")

static var trace: bool = UserArgs.args.has("--engtrace")


const MEND_K: = 3.0

const REACH: = 60.0

const LOOK: = 2.0

const CLEAR: = 60.0
const ARMOUR_CLEAR: = 140.0

const STILL: = 0.6

const AT_POST: = 14.0

const FIGHT_WAIT: = 15.0

const GIVE_UP: = 150.0
const REFUSE_FOR: = 45.0


const BOARD_BELOW: = 0.75
const BOARD_MAX: = 3
const PICK_REACH: = 220.0


static var begun: = 0
static var finished: = 0
static var given_up: = 0
static var walked_back: = 0
static var board_staked: = 0
static var picked: = 0
static var squad_orders: = 0



static func is_one(sq) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false
	var n: = 0
	var e: = 0
	for m in sq.alive():
		if m == null or m.body == null or m.body.cls == null:
			continue
		n += 1
		if int(m.body.cls.kind) == SoldierClass.Kind.ENGINEER:
			e += 1
	return n > 0 and e * 2 >= n



static func hands_k(s) -> float:
	if not on or s == null or not is_instance_valid(s) or s.cls == null:
		return 1.0
	return MEND_K if int(s.cls.kind) == SoldierClass.Kind.ENGINEER else 1.0



static func hands_k_for(kind: int) -> float:
	return MEND_K if on and kind == SoldierClass.Kind.ENGINEER else 1.0



static func mend_work(meta: Dictionary) -> bool:
	return on and meta.has("repair") and not meta.has("salvage")





static func tick(sq, drill) -> void :
	if not on or sq == null or not is_instance_valid(sq) or sq.game == null or sq.medical:
		return
	var game: Node = sq.game
	var now: = _clock(game)
	if now < float(sq.get_meta(&"eng_next", -1.0)):
		return
	sq.set_meta(&"eng_next", now + LOOK)
	if sq.has_meta(&"eng_job"):
		_tend(sq, sq.get_meta(&"eng_job"), game)
		return
	if not _free(sq, drill, game):
		return
	_look(sq, game)



static func _clock(game) -> float:
	return float(game.get("sim_time")) if game != null and game.get("sim_time") != null else 0.0



static func _free(sq, drill, game) -> bool:
	if not is_one(sq):
		return false

	var rc = game.get("rts_commander")
	if rc != null and is_instance_valid(rc) and not bool(sq.player) and rc.runs(int(sq.team)):
		return false
	if drill != null and (drill.riding() or drill.marching()):
		return false
	var c: = int(sq.cmd)
	if c != Squad.Cmd.NONE and c != Squad.Cmd.HOLD and c != Squad.Cmd.MOVE:
		return false
	if bool(sq.garrison) or bool(sq.get("ride_on")):
		return false
	if sq.field_order != null and is_instance_valid(sq.field_order):
		return false
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null or L.body.dead or L.body.downed:
		return false
	if L.body.carrier != null or L.holds_a_house():
		return false
	if c != Squad.Cmd.NONE and L.body.global_position.distance_to(sq.cmd_at) > AT_POST:
		return false

	for m in sq.alive():
		if m.has_target() or float(m.body.suppression) > 0.25:
			return false
	return true



static func _look(sq, game) -> void :
	var jobs: = RepairJobs.of(game)
	if jobs == null:
		return
	var L = sq.leader
	var post: Vector3 = sq.cmd_at if int(sq.cmd) != Squad.Cmd.NONE else L.body.global_position
	var refused: Dictionary = sq.get_meta(&"eng_refused", {})
	var now: = _clock(game)
	var best = null
	var best_d: = REACH
	for t in wants(game, int(sq.team)):
		var at: Vector3 = (t as Node3D).global_position
		var d: = Vector2(at.x - post.x, at.z - post.z).length()
		if d >= best_d:
			continue
		if now < float(refused.get(t.get_instance_id(), -1.0)):
			continue
		if _enemy_near(sq, at):
			continue
		best = t
		best_d = d
	if best != null:
		_begin(sq, best, post, jobs, game)




static func wants(game, team: int) -> Array:
	var out: Array = []
	var sn = game.get("supply")
	if sn != null:
		for f in sn.fobs:
			if is_instance_valid(f) and int(f.team) == team and RepairJobs.needs(f):
				out.append(f)
		for s in sn.facilities:
			if is_instance_valid(s) and int(s.team) == team and RepairJobs.needs(s):
				out.append(s)
	for v in game.vehicles:
		if is_instance_valid(v) and int(v.team) == team and RepairJobs.needs(v) and standing(v, game):
			out.append(v)
	return out



static func standing(v, game) -> bool:
	if v == null or not is_instance_valid(v) or v.dead:
		return false
	if not bool(v.tracks_dead):
		if Vector2(v.velocity.x, v.velocity.z).length() > STILL:
			return false
		if v.dest != Vector3.INF and Vector2(v.dest.x - v.global_position.x, v.dest.z - v.global_position.z).length() > 4.0:
			return false
	if int(v.hit_by_ms) > 0 and SimClock.ms() - int(v.hit_by_ms) < int(FIGHT_WAIT * 1000.0):
		return false
	if game != null and game.get("sim_time") != null and float(game.sim_time) - float(v.fired_at) < FIGHT_WAIT:
		return false
	return true



static func _enemy_near(sq, at: Vector3) -> bool:
	var r2: = CLEAR * CLEAR
	for id in sq.known:
		var p: Vector3 = (sq.known[id] as Dictionary).get("pos", Vector3.INF)
		if p != Vector3.INF and Vector2(p.x - at.x, p.z - at.z).length_squared() < r2:
			return true
	var a2: = ARMOUR_CLEAR * ARMOUR_CLEAR
	for p: Vector3 in sq.armour_positions():
		if Vector2(p.x - at.x, p.z - at.z).length_squared() < a2:
			return true
	return false


static func _begin(sq, t, post: Vector3, jobs: RepairJobs, game) -> void :
	var fresh: = not jobs.active(t)
	if jobs.start(t, int(sq.team)) == TrenchNet.NONE:
		_refuse(sq, t, game)
		return
	var at: = jobs.order_point(t)
	put_on(sq, at)

	sq.set_meta(&"eng_job", {"t": t, "id": t.get_instance_id(), "at": at, "post": post, "fresh": fresh, 
		"since": _clock(game), "cmd": int(sq.cmd), "cmd_at": sq.cmd_at})
	begun += 1
	if trace:
		print("[engineers] side %d squad %s: %s at %.0f m begun (%.0f%% whole), back to (%.0f, %.0f) after" % [int(sq.team), 
			str(sq.get("callsign")), _what(t), (sq.leader.body.global_position as Vector3).distance_to(at), 
			RepairJobs.hp_of(t) / maxf(RepairJobs.max_hp_of(t), 1.0) * 100.0, post.x, post.z])




static func put_on(sq, at: Vector3, whole: = true) -> void :
	if whole and Squad.work_on:
		sq.order_work(at)
	for m in sq.alive():
		if m.body == null or m.body.carrier != null or m.body.downed:
			continue
		if m.build_ordered and (m.build_job_at as Vector3).distance_to(at) < 0.5:
			continue
		m.order_build_at(at)



static func _tend(sq, job: Dictionary, game) -> void :
	var jobs: = RepairJobs.of(game)
	var t = job.get("t")
	var at: Vector3 = job.at
	var held: bool = int(sq.cmd) == int(job.get("cmd", -1))\
	and (sq.cmd_at as Vector3).distance_to(job.get("cmd_at", Vector3.INF)) < 1.0
	if not held or jobs == null:

		sq.remove_meta(&"eng_job")
		if jobs != null and bool(job.fresh) and is_instance_valid(t) and jobs.active(t) and not _others_on(sq, at, game):
			jobs.cancel(t)
		if trace:
			print("[engineers] side %d squad %s: ordered elsewhere, the repair of %s left" % [int(sq.team), 
				str(sq.get("callsign")), _what(t) if is_instance_valid(t) else "a thing gone"])
		return
	if is_instance_valid(t) and jobs.active(t):
		if _enemy_near(sq, at) or _clock(game) - float(job.since) > GIVE_UP:
			given_up += 1
			if trace:
				print("[engineers] side %d squad %s: %s given up (%s)" % [int(sq.team), str(sq.get("callsign")), _what(t), 
					"the enemy near" if _enemy_near(sq, at) else "too long at it"])
			_refuse(sq, t, game)
			jobs.cancel(t)
			_back(sq, job)
			return

		put_on(sq, at, false)
		return

	if is_instance_valid(t) and RepairJobs.needs(t) and not _enemy_near(sq, at)\
	and ( not (t is Vehicle) or standing(t, game)):
		var fresh: = not jobs.active(t)
		if jobs.start(t, int(sq.team)) != TrenchNet.NONE:
			job.at = jobs.order_point(t)
			job.fresh = fresh
			put_on(sq, job.at)
			job.cmd = int(sq.cmd)
			job.cmd_at = sq.cmd_at
			sq.set_meta(&"eng_job", job)
			return
	finished += 1
	if trace:
		print("[engineers] side %d squad %s: %s %s" % [int(sq.team), str(sq.get("callsign")), 
			_what(t) if is_instance_valid(t) else "the thing", "mended" if is_instance_valid(t) and not RepairJobs.needs(t) else "gone"])
	_back(sq, job)



static func _back(sq, job: Dictionary) -> void :
	sq.remove_meta(&"eng_job")
	var post: Vector3 = job.get("post", Vector3.INF)
	if post == Vector3.INF or not is_instance_valid(sq):
		return
	sq.order_move(post)
	walked_back += 1
	if trace:
		print("[engineers] side %d squad %s: back to (%.0f, %.0f)" % [int(sq.team), str(sq.get("callsign")), post.x, post.z])



static func _others_on(sq, at: Vector3, game) -> bool:
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.brain == null or not is_instance_valid(s.brain):
			continue
		var br = s.brain
		if br.squad == sq or not br.build_ordered:
			continue
		if (br.build_job_at as Vector3).distance_to(at) < 0.5:
			return true
	return false


static func _refuse(sq, t, game) -> void :
	var refused: Dictionary = sq.get_meta(&"eng_refused", {})
	var now: = _clock(game)
	for id in refused.keys():
		if float(refused[id]) < now:
			refused.erase(id)
	refused[t.get_instance_id()] = now + REFUSE_FOR
	sq.set_meta(&"eng_refused", refused)


static func _what(t) -> String:
	if t is Fob:
		return "the base"
	if t is Facility:
		return "the %s" % String(Facility.Kind.keys()[int((t as Facility).kind)]).to_lower()
	if t is Vehicle:
		return "the hull %s" % str((t as Vehicle).name)
	return "it"







static func squad_mends(held: Array, v) -> bool:
	if not on or v == null or not is_instance_valid(v) or not RepairJobs.needs(v):
		return false

	if v.crew != null and (v.crew.wants(VehicleCrew.DRIVER) or v.crew.wants(VehicleCrew.GUNNER)):
		return false
	var n: = 0
	for m in held:
		if is_instance_valid(m) and m.body != null and not m.body.dead and m.body.cls != null\
		and int(m.body.cls.kind) == SoldierClass.Kind.ENGINEER:
			n += 1
			if n >= 2:
				return true
	return false






static func board_jobs(rc, team: int, picture: Array, jobs: Array) -> void :
	if not on or rc == null:
		return
	var game = rc.game
	var mend: = RepairJobs.of(game)
	if mend == null:
		return
	var n: = 0
	for v in game.vehicles:
		if n >= BOARD_MAX:
			break
		if not is_instance_valid(v) or int(v.team) != team or v.dead or v.heli != null or v.is_logistics():
			continue
		if float(v.hp) >= v.max_hp() * BOARD_BELOW or not RepairJobs.needs(v) or not standing(v, game):
			continue
		if rc.threat_at(picture, v.global_position, 34.0) > 0.1:
			continue
		if mend.start(v, team) == TrenchNet.NONE:
			continue
		jobs.append({"at": mend.order_point(v), "task": RtsCommander.Task.DIG, 
			"score": 2.0 + (1.0 - float(v.hp) / maxf(v.max_hp(), 1.0)), "ref": null})
		n += 1
		board_staked += 1




static func pick(rc, free: Array, j: Dictionary):
	if not on or rc == null or free.is_empty() or int(j.get("task", -1)) != RtsCommander.Task.DIG:
		return null
	var at: Vector3 = j.get("at", Vector3.INF)
	if at == Vector3.INF or not _mend_site(rc.game, at):
		return null
	var best = null
	var best_d: = PICK_REACH
	for sq in free:
		if not is_instance_valid(sq) or not is_one(sq):
			continue
		var d: float = (sq.centre() as Vector3).distance_to(at)
		if d < best_d:
			best_d = d
			best = sq
	if best != null:
		picked += 1
	return best



static func _mend_site(game, at: Vector3) -> bool:
	var tr = game.get("trench") if game != null else null
	if tr == null:
		return false
	var c: Vector2i = tr.cell_of(at)
	if not tr.staked(c):
		return false
	return mend_work(tr.works[c].get("meta", {}))
