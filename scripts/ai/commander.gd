class_name Commander
extends Node






















const REPLAN: = 3.5


const INTEL_LIFE: = 26.0

const CONTEST_R: = 16.0


const AMBUSH_OFFSET: = 17.0
const AMBUSH_HOLD: = 40.0




const MIN_ASSAULT: = 2










const REACH_WEIGHT: = 0.8








const CONTEST_BONUS: = 1.9




const LOST_FLAG_BONUS: = 1.1











const FORTIFY_GAP: = 8.0
const FORTIFY_CELLS: = 5
const FORTIFY_RADIUS: = 11.0
const FORTIFY_BUDGET: = 150









const FORTIFY_OPEN: = 9




const FORTIFY_ARM: = 6
const FORTIFY_BOW: = 3




const FORTIFY_BAY_EVERY: = 3





const POST_SNAP: = 14.0





















const GARRISON_SHARE: = 0.34
const QUIET_FLAG: = 0.35
const RESERVE_PATIENCE: = 34.0

enum Task{HOLD_FLAG, ATTACK_FLAG, AMBUSH, SUPPORT}





enum Posture{ATTACK, DEFEND}

var op: Operation = null
var game: Node = null
var _t: = 0.0

var _plan: = {}



var _dig_t: = {}
var _dig_left: = {}
var _held_last: = {}





var _dig_plan: = {}


func setup(o: Operation) -> void :
	op = o
	game = o.game


func _physics_process(delta: float) -> void :
	if op == null or op.phase == Operation.Phase.OVER:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = REPLAN
	for team in game.cfg.teams:
		if team == 0 and not game.cfg.spectator:
			continue
		_plan_team(team)








func intel(team: int) -> Array:

	var now: = float(SimClock.ms()) * 0.001
	var by_id: = {}
	for sq in game.squads:
		if sq.team != team:
			continue
		for id in sq.known:
			var k: Dictionary = sq.known[id]
			var e = k.get("enemy")
			if e == null or not is_instance_valid(e) or e.dead:
				continue
			var prev = by_id.get(id)
			if prev == null or k.time > prev.time:
				by_id[id] = {"pos": k.pos, "time": k.time}

	var out: Array = []
	for id in by_id:
		var age: float = now - by_id[id].time
		if age > INTEL_LIFE:
			continue
		out.append({
			"pos": by_id[id].pos, 
			"time": by_id[id].time, 
			"age": age, 
			"conf": clampf(1.0 - age / INTEL_LIFE, 0.0, 1.0), 
		})
	return out





func _threat_at(picture: Array, p: Vector3, r: float) -> float:
	var n: = 0.0
	for c in picture:
		if Vector2(c.pos.x - p.x, c.pos.z - p.z).length() < r:
			n += c.conf
	return n


func _my_squads(team: int) -> Array:
	var out: Array = []
	for sq in game.squads:

		if sq.team == team and not sq.alive().is_empty() and not Vehicle.JEEP.rides_jeep(sq):
			out.append(sq)
	return out


func _strength_at(team: int, p: Vector3, r: float) -> int:
	var n: = 0
	for s in game.soldiers:
		if s.team != team or s.dead or s.downed:
			continue
		if Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length() < r:
			n += 1
	return n




func _plan_team(team: int) -> void :
	var all: = _my_squads(team)
	if all.is_empty():
		return








	var squads: Array = []
	for sq in all:
		if sq.breach != Squad.Breach.NONE and sq.breach_at != Vector3.INF:
			continue
		squads.append(sq)
	if squads.is_empty():
		return
	var picture: = intel(team)
	var flags: Array = op.conquest.flags




	var home: = Vector3.ZERO
	for sq in squads:
		home += sq.centre()
	home /= float(squads.size())



	var held_now: = {}
	for i in flags.size():
		if flags[i].owner == team:
			held_now[i] = true
	var lost: Dictionary = _held_last.get(team, {})
	_held_last[team] = held_now




	var jobs: Array = []
	for i in flags.size():
		var f = flags[i]
		var threat: = _threat_at(picture, f.position, CONTEST_R)
		var mine: = _strength_at(team, f.position, CONTEST_R)
		var score: = 0.0
		var task: = Task.ATTACK_FLAG

		if f.owner == team:


			task = Task.HOLD_FLAG
			score = 0.9 + threat * 1.5 - float(mine) * 0.45
			if threat <= 0.05:
				score = 0.35 - float(mine) * 0.5
		else:


			score = 1.7 - threat * 0.55
			if f.owner < 0:
				score += 0.55
			if lost.has(i):
				score += LOST_FLAG_BONUS




			if mine > 0:
				score += CONTEST_BONUS
				if threat > float(mine):
					score += 0.7
			if _is_building_flag(f.position):




				score += 0.45 if threat < 1.2 else -0.9



		var reach: float = home.distance_to(f.position) / maxf(game.arena.half, 1.0)
		score -= reach * REACH_WEIGHT

		jobs.append({"i": i, "flag": f, "score": score, "task": task, 
			"threat": threat, "mine": mine})

	jobs.sort_custom( func(a, b): return a.score > b.score)

	var free: = squads.duplicate()
	if _posture(team) == Posture.DEFEND:
		_defend_all(team, free, jobs, picture)
	else:
		_attack_all(team, free, jobs, picture)

	_fortify(team)
	_direct_armour(team, jobs, picture)
	_run_lifts(team, jobs)
	_consider_reinforcement(team, picture, jobs)









func _posture(team: int) -> int:
	for f in op.conquest.flags:
		if f.owner != team:
			return Posture.ATTACK
	return Posture.DEFEND








func _defend_all(team: int, free: Array, jobs: Array, picture: Array) -> void :
	var held: Array = []
	for j in jobs:
		if j.flag.owner == team:
			held.append(j)
	if held.is_empty():
		return





	var round_no: = 0
	while not free.is_empty() and round_no < 4:
		for j in held:
			if free.is_empty():
				break
			var sq = _nearest(free, j.flag.position)
			free.erase(sq)
			_assign(team, [sq], j, picture)
		round_no += 1

	for sq in free:
		_ambush(team, sq, picture)























func _attack_all(team: int, free: Array, jobs: Array, picture: Array) -> void :
	var targets: Array = []
	var defend: Array = []
	for j in jobs:
		if j.task == Task.ATTACK_FLAG:
			targets.append(j)
		else:
			defend.append(j)












	defend.sort_custom( func(a, b): return a.threat > b.threat)







	var share: int = int(float(free.size()) * GARRISON_SHARE)
	var can_spare: int = maxi(0, mini(defend.size(), share))
	for k in can_spare:
		if free.size() <= 1:
			break
		if defend[k].threat < QUIET_FLAG and defend[k].mine > 0:
			continue
		var j = defend[k]
		var sq = _nearest(free, j.flag.position)
		free.erase(sq)
		_assign(team, [sq], j, picture)

	if targets.is_empty():
		for sq in free:
			_ambush(team, sq, picture)
		return


	var fronts: = {}
	for j in targets:
		if free.is_empty():
			break
		var sq = _nearest(free, j.flag.position)
		free.erase(sq)
		fronts[j.i] = [sq]



	var pass_no: = 0
	while not free.is_empty() and pass_no < 3:
		for j in targets:
			if free.is_empty():
				break
			if not fronts.has(j.i):
				continue
			var want: int = MIN_ASSAULT
			if j.threat > 2.0:
				want += 1
			if j.threat > 4.0:
				want += 1
			if (fronts[j.i] as Array).size() >= want:
				continue
			var sq = _nearest(free, j.flag.position)
			free.erase(sq)
			(fronts[j.i] as Array).append(sq)
		pass_no += 1

	for j in targets:
		if fronts.has(j.i):
			_assign(team, fronts[j.i], j, picture)







	for sq in free:
		if _stale_ambush(sq) and not targets.is_empty():
			_assign(team, [sq], targets[0], picture)
		else:
			_ambush(team, sq, picture)






























const ARMOUR_POST: = 46.0
const CARRIER_POST: = 22.0



var _armour_order: = {}


func _direct_armour(team: int, jobs: Array, picture: Array) -> void :
	var hulls: Array = []
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player:
			continue
		if v.tracks_dead:
			continue



		if v.is_battery():
			continue
		hulls.append(v)
	if hulls.is_empty():
		return




	var main: Dictionary = {}
	for j in jobs:
		if j.task == Task.ATTACK_FLAG:
			main = j
			break
	if main.is_empty():


		for j in jobs:
			if j.task == Task.HOLD_FLAG:
				main = j
				break
	if main.is_empty():
		return

	var at: Vector3 = main.flag.position




	var from: = _threat_bearing(team, at) * -1.0
	if from.length_squared() < 0.01:
		from = Vector3.FORWARD

	for v in hulls:



		if _lift.has(v.get_instance_id()):
			continue
		var stand: float = CARRIER_POST if v.is_transport() else ARMOUR_POST
		var post: = at + from.normalized() * stand
		if game.map != null and game.map.covers(post):
			post = game.map.nearest_free_vehicle(post)
		v.order_to(Vector3(post.x, 0.0, post.z))
		_armour_order[v.get_instance_id()] = _now()




func commanded(v: Vehicle) -> bool:
	var t: float = _armour_order.get(v.get_instance_id(), -99.0)
	return _now() - t < REPLAN * 1.6


func _now() -> float:
	return float(SimClock.ms()) * 0.001



























enum Lift{GATHER, RUN}





const LIFT_MIN: = 78.0

const LIFT_PICKUP: = 26.0

const LIFT_DROP: = 14.0



const LIFT_TIMEOUT: = 55.0



const LIFT_ENOUGH: = 0.6


var _lift: = {}


func _run_lifts(team: int, jobs: Array) -> void :
	_advance_lifts(team)
	_maybe_start_lift(team, jobs)


func _advance_lifts(team: int) -> void :
	for id in _lift.keys():
		var st: Dictionary = _lift[id]
		var v: Vehicle = instance_from_id(id) as Vehicle
		var sq: Squad = st.squad

		if v == null or not is_instance_valid(v) or v.dead or v.tracks_dead\
		or v.team != team or sq == null or not is_instance_valid(sq)\
		or sq.alive().is_empty() or _now() - st.since > LIFT_TIMEOUT:
			if v != null and is_instance_valid(v) and v.bay != null:
				if v.bay.aboard() > 0:


					v.bay.unload(st.at)
				else:



					v.bay.release_claims()
			_lift.erase(id)
			continue

		match int(st.stage):
			Lift.GATHER:
				var here: Vector3 = sq.centre()
				v.order_to(here)
				_armour_order[id] = _now()
				if v.global_position.distance_to(here) > LIFT_PICKUP:
					continue



				for m in sq.alive():
					v.bay.order_aboard(m.body)
				var want: int = maxi(1, int(sq.alive().size() * LIFT_ENOUGH))
				if v.bay.aboard() >= want:
					st.stage = Lift.RUN
					st.since = _now()







					v.bay.release_claims()
			Lift.RUN:
				var drop: = _debus_point(st.at, v.global_position)
				v.order_to(drop)
				_armour_order[id] = _now()
				if v.global_position.distance_to(drop) <= LIFT_DROP:
					v.bay.unload(st.at)
					_lift.erase(id)






func _debus_point(objective: Vector3, from: Vector3) -> Vector3:
	var back: = from - objective
	back.y = 0.0
	if back.length() < 1.0:
		back = Vector3.FORWARD
	var p: = objective + back.normalized() * CARRIER_POST
	if game.map != null and game.map.covers(p):
		p = game.map.nearest_free_vehicle(p)
	return Vector3(p.x, 0.0, p.z)








func _maybe_start_lift(team: int, jobs: Array) -> void :
	var carrier: Vehicle = null
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.tracks_dead or v.player:
			continue
		if v.team != team or not v.is_transport():
			continue
		if _lift.has(v.get_instance_id()) or v.bay.aboard() > 0:
			continue
		carrier = v
		break
	if carrier == null:
		return

	var best: Squad = null
	var best_gain: = LIFT_MIN
	var best_at: = Vector3.INF
	for sq in _my_squads(team):
		if sq.in_contact() or sq.breach != Squad.Breach.NONE:
			continue
		if sq.objective == Vector3.ZERO:
			continue
		var here: Vector3 = sq.centre()
		var walk: float = here.distance_to(sq.objective)
		if walk < best_gain:
			continue



		if carrier.global_position.distance_to(here) > walk * 0.8:
			continue
		best_gain = walk
		best = sq
		best_at = sq.objective
	if best == null:
		return

	_lift[carrier.get_instance_id()] = {
		"squad": best, "stage": Lift.GATHER, "at": best_at, "since": _now(), 
	}





func _plan_side(sq: Squad) -> bool:
	var st = _plan.get(sq.get_instance_id(), {})
	return bool(st.get("side", sq.get_instance_id() % 2 == 0))


func _nearest(squads: Array, p: Vector3) -> Squad:
	var best: Squad = null
	var best_d: = 1000000000.0
	for sq in squads:
		var d: float = sq.centre().distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = sq
	return best






func _assign(team: int, squads: Array, job: Dictionary, picture: Array) -> void :
	var target: Vector3 = job.flag.position

	for idx in squads.size():
		var sq: Squad = squads[idx]
		var st = _plan.get(sq.get_instance_id(), {})
		_plan[sq.get_instance_id()] = {
			"task": job.task, "flag": job.i, "at": target, 
			"since": st.get("since", 0.0), "side": st.get("side", idx % 2 == 0), 
		}
		sq.objective = target

		if job.task == Task.HOLD_FLAG:







			if idx == 0:
				sq.cmd = Squad.Cmd.CAPTURE
				sq.cmd_at = target
			else:
				sq.cmd = Squad.Cmd.HOLD
				sq.cmd_at = _defensive_post(target, picture, idx)
			continue

		var b = _building_at(target)
		if b != null:
			_assault_building(sq, b, target, idx)
			continue














		if job.threat <= 0.25 or squads.size() == 1:
			sq.cmd = Squad.Cmd.CAPTURE
			sq.cmd_at = target
		elif idx == 0:
			sq.cmd = Squad.Cmd.SUPPRESS
			sq.cmd_at = target
		elif idx == 1:
			sq.cmd = Squad.Cmd.FLANK_L if _plan_side(sq) else Squad.Cmd.FLANK_R
			sq.cmd_at = target
		else:
			sq.cmd = Squad.Cmd.CAPTURE
			sq.cmd_at = target






func _defensive_post(flag: Vector3, picture: Array, idx: int) -> Vector3:
	var threat_dir: = Vector3.ZERO
	var w: = 0.0
	for c in picture:
		var d: float = Vector2(c.pos.x - flag.x, c.pos.z - flag.z).length()
		if d > 70.0:
			continue
		var dir: Vector3 = c.pos - flag
		dir.y = 0.0
		if dir.length() < 0.5:
			continue
		threat_dir += dir.normalized() * c.conf
		w += c.conf

	var post: Vector3
	if w < 0.05:
		var a: = TAU * (float(idx) / 3.0 + 0.11)
		post = flag + Vector3(cos(a), 0.0, sin(a)) * 9.0
	else:
		post = flag + threat_dir.normalized() * 11.0
	return _in_the_line(post)


















func _in_the_line(post: Vector3) -> Vector3:
	var trench: TrenchNet = game.trench
	if trench == null:
		return post


	if trench.runs != null and trench.runs.sdf(post.x, post.z) < POST_SNAP:
		var r: Vector2 = trench.runs.ridge_point(Vector2(post.x, post.z), POST_SNAP)
		if r != Vector2.INF and trench.runs.sdf(r.x, r.y) < -0.3:
			return Vector3(r.x, post.y, r.y)
	if trench.cells.is_empty():
		return post
	var c: Vector2i = trench.nearest_cell(post, POST_SNAP)
	if c == TrenchNet.NONE:
		return post
	var at: = trench.centre_of(c)



	return Vector3(at.x, post.y, at.z)










func _assault_building(sq: Squad, b, target: Vector3, idx: int) -> void :
	var from: Vector3 = sq.centre()



	if sq.block_clear != null and sq.block_clear.b == b:
		return
	var entries: Array = b.entries()
	if entries.is_empty():
		sq.cmd = Squad.Cmd.ASSAULT
		sq.cmd_at = target
		return






	if b.contains(from, -1.0):
		if sq.clear_block(b):
			return
		sq.breach_at = Vector3.INF
		sq.breach_into = Vector3.INF
		sq.cmd = Squad.Cmd.ASSAULT
		sq.cmd_at = target
		return




	var doors: Array = b.doors if not b.doors.is_empty() else entries
	var pick = doors[idx % doors.size()]
	if idx > 0 and doors.size() == 1:
		sq.cmd = Squad.Cmd.SUPPRESS
		sq.cmd_at = b.centre
		return

	var best = pick
	if idx == 0:
		var best_d: = 1000000000.0
		for o in doors:
			var d: float = from.distance_squared_to(o.stack_point())
			if d < best_d:
				best_d = d
				best = o

	sq.breach_at = best.stack_point()
	sq.breach_into = best.inside_point()
	sq.cmd = Squad.Cmd.ASSAULT
	sq.cmd_at = target













func _ambush(team: int, sq: Squad, picture: Array) -> void :
	var flags: Array = op.conquest.flags
	if flags.is_empty() or picture.is_empty():


		var f: = _loneliest_held(team)
		sq.cmd = Squad.Cmd.HOLD
		sq.cmd_at = f
		sq.objective = f
		return


	var best = picture[0]
	for c in picture:
		if c.age < best.age:
			best = c
	var goal: = Vector3.ZERO
	var best_d: = 1000000000.0
	for f in flags:
		if f.owner == team or f.owner < 0:
			var d: float = f.position.distance_to(best.pos)
			if d < best_d:
				best_d = d
				goal = f.position
	if best_d > 900.0:
		goal = flags[0].position

	var axis: Vector3 = goal - best.pos
	axis.y = 0.0
	if axis.length() < 1.0:
		axis = Vector3(1, 0, 0)
	axis = axis.normalized()
	var side: = Vector3( - axis.z, 0.0, axis.x)
	var s: = 1.0 if (sq.get_instance_id() % 2) == 0 else -1.0


	var at: Vector3 = best.pos + axis * (best_d * 0.62) + side * (AMBUSH_OFFSET * s)
	at.x = clampf(at.x, - game.arena.half + 4.0, game.arena.half - 4.0)
	at.z = clampf(at.z, - game.arena.half + 4.0, game.arena.half - 4.0)

	_plan[sq.get_instance_id()] = {
		"task": Task.AMBUSH, "flag": -1, "at": at, "since": op.clock, "side": s > 0.0, 
	}
	sq.objective = goal
	sq.cmd = Squad.Cmd.HOLD
	sq.cmd_at = at








func _stale_ambush(sq: Squad) -> bool:
	var st: Dictionary = _plan.get(sq.get_instance_id(), {})
	if int(st.get("task", -1)) != Task.AMBUSH:
		return false
	if sq.in_contact():
		return false
	return op.clock - float(st.get("since", op.clock)) > RESERVE_PATIENCE


func _loneliest_held(team: int) -> Vector3:
	var best: = Vector3.ZERO
	var best_d: = -1.0
	for f in op.conquest.flags:
		if f.owner != team:
			continue
		var d: = float(_strength_at(team, f.position, 24.0))
		if best_d < 0.0 or d < best_d:
			best_d = d
			best = f.position
	return best













































func _fortify(team: int) -> void :



	if not game.cfg.op_enemy_build:
		return
	var trench: TrenchNet = game.trench
	if trench == null or op.phase == Operation.Phase.OVER:
		return



	if not _dig_t.has(team):
		_dig_t[team] = op.clock + 60.0
		_dig_left[team] = FORTIFY_BUDGET
		return
	if op.clock < float(_dig_t[team]):
		return
	if int(_dig_left.get(team, 0)) <= 0:
		return

	var f = _flag_to_fortify(team)
	if f == null:



		_dig_t[team] = op.clock + 5.0
		return
	_dig_t[team] = op.clock + FORTIFY_GAP





	var open: = 0
	for c: Vector2i in trench.works:
		if int(trench.works[c].get("team", 0)) == team:
			open += 1
	if open >= FORTIFY_OPEN:
		return

	var plan: Dictionary = _position_for(team, f.position, trench)
	if plan.is_empty():
		return
	if plan.has("lines"):
		_stake_lines(team, plan, trench, open)
		_net_lines(team, plan, trench)
		return

	var cells: Array = plan.cells
	var laid: = 0
	while int(plan.next) < cells.size() and laid < FORTIFY_CELLS\
	and open + laid < FORTIFY_OPEN and int(_dig_left[team]) > 0:
		var c: Vector2i = cells[plan.next]
		plan.next = int(plan.next) + 1


		if trench.has(c) or trench.staked(c):
			continue
		if not trench.plan(c, team):
			continue
		laid += 1
		_dig_left[team] = int(_dig_left[team]) - 1

	if laid > 0 and game.get("_log"):










		print("[fortify] team %d staked %d (%d open, %d dug in %d piece(s), %d/%d design, %d left)"
			%[team, laid, open + laid, trench.cells.size(), 
				trench._components().size(), plan.next, cells.size(), 
				_dig_left[team]])










	var mid: Vector2i = plan.get("mid", TrenchNet.NONE)
	if mid != TrenchNet.NONE and trench.has(mid)\
	and trench.can_place_job(mid, TrenchNet.JOB_NET)\
	and int(_dig_left[team]) >= 5:
		if trench.plan_job(mid, TrenchNet.JOB_NET, team):
			_dig_left[team] = int(_dig_left[team]) - 5
















func _position_for(team: int, flag: Vector3, trench: TrenchNet) -> Dictionary:
	var key: = "%d:%s" % [team, trench.cell_of(flag)]
	var plan: Dictionary = _dig_plan.get(key, {})
	if plan.has("lines"):
		if int(plan.next) < (plan.lines as Array).size():
			return plan
	elif not plan.is_empty() and int(plan.next) < (plan.cells as Array).size():
		return plan
	if _hand_dug(trench):
		var lined: = _design_lines(team, flag, trench, key)
		if (lined.lines as Array).is_empty():
			_dig_t[team] = op.clock + FORTIFY_GAP * 3.0
			if game.get("_log"):
				print("[fortify] team %d found nowhere to dig around %v" % [team, flag])
			return {}
		_dig_plan[key] = lined
		return lined




	var link: Vector2i = trench.nearest_cell(flag, FORTIFY_RADIUS * 2.5)
	var built: = _design_position(team, flag, trench, link)
	if (built.cells as Array).is_empty():







		_dig_t[team] = op.clock + FORTIFY_GAP * 3.0
		if game.get("_log"):
			print("[fortify] team %d found nowhere to dig around %v" % [team, flag])
		return {}
	_dig_plan[key] = built











	var pieces: int = trench.pieces(built.cells)
	if pieces != 1:
		push_warning("[fortify] team %d designed %d sections in %d pieces around %v"
			%[team, (built.cells as Array).size(), pieces, flag]
			+ " -- a design must be one connected run")
	elif game.get("_log"):
		print("[fortify] team %d designed %d sections in %d piece(s) around %v"
			%[team, (built.cells as Array).size(), pieces, flag])
	return built





func _hand_dug(trench: TrenchNet) -> bool:
	return TrenchBrush.enabled and trench != null and trench.runs != null










func _design_lines(team: int, flag: Vector3, trench: TrenchNet, key: String) -> Dictionary:
	var dir: = _threat_bearing(team, flag)
	var side: = Vector3( - dir.z, 0.0, dir.x)
	var centre_at: Vector3 = flag + dir * FORTIFY_RADIUS
	var front: = Vector2(dir.x, dir.z).normalized()
	var raw: = PackedVector2Array()
	for k in range( - FORTIFY_ARM, FORTIFY_ARM + 1):
		var back: = float(FORTIFY_BOW) * pow(float(absi(k)) / float(FORTIFY_ARM), 2.0)
		var w: Vector3 = centre_at + side * (float(k) * TrenchNet.CELL)\
		- dir * (back * TrenchNet.CELL)
		raw.append(Vector2(w.x, w.z))
	var line: = TrenchBrush.lay_planned(raw, TrenchBrush.style_for(key), front, key)
	var lines: Array = TrenchBrush.cut_pieces(line, FrontWorks.Kind.FIRE, front, 1, 
		FORTIFY_CELLS)
	var mid: = Vector2.INF
	if line.size() >= 2:
		var arc: = TrenchBrush.arc_of(line)
		mid = TrenchBrush.point_at(line, arc, arc[arc.size() - 1] * 0.5, 0.0)
		var home: = Vector2(flag.x, flag.z) + front * (TrenchNet.CELL * 0.5)
		if mid.distance_to(home) > 4.0:
			var comms: = TrenchBrush.lay_planned(PackedVector2Array([mid, home]), 
				FrontWorks.Style.DRAWN, front, key + "c", true, false)
			lines.append_array(TrenchBrush.cut_pieces(comms, FrontWorks.Kind.COMMS, front, 
				0, FORTIFY_CELLS))
		var link: = _nearest_line(team, trench, Vector2(flag.x, flag.z), FORTIFY_RADIUS * 2.5)
		if link != Vector2.INF and link.distance_to(mid) > FORTIFY_RADIUS:
			var walk: = TrenchBrush.lay_planned(PackedVector2Array([mid, link]), 
				FrontWorks.Style.SNAKE, front, key + "l", true, true)
			lines.append_array(TrenchBrush.cut_pieces(walk, FrontWorks.Kind.COMMS, front, 
				0, FORTIFY_CELLS))
	return {"flag": flag, "dir": dir, "lines": lines, "next": 0, "mid": TrenchNet.NONE, 
		"key": key}




func _nearest_line(team: int, trench: TrenchNet, p: Vector2, reach: float) -> Vector2:
	var best: = Vector2.INF
	var best_d: = reach
	for id in trench.strokes:
		var st: TrenchNet.Stroke = trench.strokes[id]
		if st.team != team or not TrenchBrush.is_line(st.kind):
			continue
		for k in st.spans.size():
			if st.dug[k] != 1:
				continue
			var m: = st.mid(k)
			var d: = m.distance_to(p)
			if d < best_d:
				best_d = d
				best = m
	var c: Vector2i = trench.nearest_cell(Vector3(p.x, 0.0, p.y), best_d)
	if c != TrenchNet.NONE:
		var w: = trench.centre_of(c)
		best = Vector2(w.x, w.z)
	return best







func _stake_lines(team: int, plan: Dictionary, trench: TrenchNet, open: int) -> void :
	var lines: Array = plan.lines
	var laid: = 0
	while int(plan.next) < lines.size() and laid < FORTIFY_CELLS\
	and open + laid < FORTIFY_OPEN and int(_dig_left[team]) > 0:
		var ln: Dictionary = lines[int(plan.next)]

		var want: = TrenchBrush.sections(ln.pts as PackedVector2Array).size()
		if open + laid + want > FORTIFY_OPEN and open + laid > 0:
			break
		plan.next = int(plan.next) + 1
		for sub: PackedVector2Array in TrenchBrush.ok_stretches(ln.pts, int(ln.kind), 
				trench, trench.runs, trench.runs.half):
			var n: = TrenchBrush.sections(sub).size()
			if n > int(_dig_left[team]):
				break
			var sid: = trench.plan_stroke(sub, int(ln.kind), ln.front, team, 
				{"ai": String(plan.key)})
			if sid == 0:
				continue

			if not plan.has("ids"):
				plan["ids"] = []
			(plan.ids as Array).append(sid)
			laid += n
			_dig_left[team] = int(_dig_left[team]) - n
	if laid > 0 and game.get("_log"):
		print("[fortify] team %d staked %d sections (%d open, %d/%d of the design, %d left)"
			%[team, laid, open + laid, plan.next, lines.size(), _dig_left[team]])








func _net_lines(team: int, plan: Dictionary, trench: TrenchNet) -> void :
	var h = trench.line_handler(TrenchNet.JOB_NET)
	if h == null or not h.has_method("stake_run"):
		return
	var done: Dictionary = plan.get("netted", {})
	for sid in plan.get("ids", []):
		if done.has(sid):
			continue
		var st: TrenchNet.Stroke = trench.strokes.get(int(sid))
		if st == null or st.kind != FrontWorks.Kind.FIRE or st.spans.size() < 4:
			continue
		if st.dug_count() < st.spans.size() or int(_dig_left[team]) < 10:
			continue
		var k: = int(st.spans.size() / 2) - 1
		done[sid] = true
		plan["netted"] = done
		if h.owned(st.ri, k) or h.owned(st.ri, k + 1):
			continue
		if h.stake_run(st.ri, st.spans[k].x, st.spans[k + 1].y, team) != 0:
			_dig_left[team] = int(_dig_left[team]) - 10
		return























func _design_position(team: int, flag: Vector3, trench: TrenchNet, 
		link: Vector2i) -> Dictionary:
	var dir: = _threat_bearing(team, flag)
	var side: = Vector3( - dir.z, 0.0, dir.x)
	var centre_at: Vector3 = flag + dir * FORTIFY_RADIUS
	var mid: = trench.cell_of(centre_at)
	if not trench.passable(mid):
		mid = _nearest_diggable(trench, mid)
	if mid == TrenchNet.NONE:
		return {"flag": flag, "dir": dir, "cells": [] as Array, "next": 0, 
			"mid": TrenchNet.NONE}

	var seen: = {mid: true}
	var arms: = [[mid], [mid]]
	for a in 2:
		var s: = 1.0 if a == 0 else -1.0
		var cur: = mid
		for k in range(1, FORTIFY_ARM + 1):


			var back: = float(FORTIFY_BOW) * pow(float(k) / float(FORTIFY_ARM), 2.0)
			var want: Vector3 = centre_at + side * (s * float(k) * TrenchNet.CELL)\
			- dir * (back * TrenchNet.CELL)
			var leg: = trench.route(cur, trench.cell_of(want))
			if leg.is_empty():
				break
			for c: Vector2i in leg:
				if seen.has(c):
					continue
				seen[c] = true
				(arms[a] as Array).append(c)
			cur = leg[leg.size() - 1]


	var out: Array[Vector2i] = [mid]
	var i: = 1
	while i < (arms[0] as Array).size() or i < (arms[1] as Array).size():
		for a in 2:
			if i < (arms[a] as Array).size():
				out.append((arms[a] as Array)[i])
		i += 1


	var home: = trench.cell_of(flag + dir * (TrenchNet.CELL * 0.5))
	var comms: = trench.route(mid, home)
	for c: Vector2i in comms:
		if not seen.has(c):
			seen[c] = true
			out.append(c)





	if link != TrenchNet.NONE and not seen.has(link):
		for c: Vector2i in trench.route(mid, link):
			if not seen.has(c):
				seen[c] = true
				out.append(c)














	var step: = TrenchNet.DIRS[0]
	var best: = -1000000000.0
	for d: Vector2i in TrenchNet.DIRS:
		var dot: = dir.x * float(d.x) + dir.z * float(d.y)
		if dot > best:
			best = dot
			step = d
	var along: = 0
	for c: Vector2i in out.duplicate():
		along += 1
		if along % FORTIFY_BAY_EVERY != 0:
			continue
		var bay: Vector2i = c + step
		if seen.has(bay) or not trench.can_place(bay):
			continue
		seen[bay] = true
		out.append(bay)

	return {"flag": flag, "dir": dir, "cells": out, "next": 0, "mid": mid}





func _nearest_diggable(trench: TrenchNet, c: Vector2i) -> Vector2i:
	if trench.passable(c):
		return c
	for r in range(1, 4):
		for dx in range( - r, r + 1):
			for dy in range( - r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var n: = c + Vector2i(dx, dy)
				if trench.passable(n):
					return n
	return TrenchNet.NONE





func _flag_to_fortify(team: int):
	var picture: = intel(team)
	var best = null
	var best_score: = -1000000000.0
	for f in op.conquest.flags:
		if f.owner != team:
			continue
		if _strength_at(team, f.position, 26.0) < 2:
			continue
		var score: = _threat_at(picture, f.position, 60.0) * 2.0


		score += 0.4
		if score > best_score:
			best_score = score
			best = f
	return best





func _threat_bearing(team: int, at: Vector3) -> Vector3:
	var picture: = intel(team)
	var acc: = Vector3.ZERO
	var w: = 0.0
	for c in picture:
		var d: Vector3 = c.pos - at
		d.y = 0.0
		if d.length() < 1.0 or d.length() > 120.0:
			continue
		acc += d.normalized() * c.conf
		w += c.conf
	if w > 0.05 and acc.length() > 0.01:
		return acc.normalized()

	var best: = Vector3.ZERO
	var best_d: = 1000000000.0
	for f in op.conquest.flags:
		if f.owner == team:
			continue
		var d: float = at.distance_to(f.position)
		if d < best_d:
			best_d = d
			best = f.position - at
	best.y = 0.0
	if best.length() > 0.01:
		return best.normalized()


	var c: = - at
	c.y = 0.0
	return c.normalized() if c.length() > 0.01 else Vector3.FORWARD





















func _consider_reinforcement(team: int, picture: Array, jobs: Array) -> void :
	if not op.can_call(team):
		return

	var mine: = op.standing(team)
	var seen: = 0.0
	for c in picture:
		seen += c.conf

	var held: = op.held_by(team)
	var best_other: = 0
	for t in game.cfg.teams:
		if t != team:
			best_other = maxi(best_other, op.held_by(t))

	var urgent: bool = seen > float(mine) * 0.9 and seen > 2.0
	var behind: bool = held < best_other


	var thin: bool = _posture(team) == Posture.ATTACK and mine < 14

	if not (urgent or behind or thin):
		return
	var reserve: = float(game.cfg.op_tickets) * 0.2
	if op.tickets[team] < reserve and not urgent:
		return





	var at: Vector3 = jobs[0].flag.position if not jobs.is_empty() else Vector3.ZERO
	for j in jobs:
		if j.task == Task.HOLD_FLAG and j.threat > 1.0:
			at = j.flag.position
			break
	op.call_in(team, at)




func _building_at(p: Vector3):
	if game.arena == null:
		return null
	return game.arena.building_at(p)


func _is_building_flag(p: Vector3) -> bool:
	return _building_at(p) != null
