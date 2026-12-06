class_name MedicTent
extends Node




































































































static var _on: = -1


static func enabled() -> bool:
	if _on < 0:
		_on = 0 if UserArgs.args.has("--nomedictent") else 1
	return _on == 1








static func medics_tent_only() -> bool:
	return enabled()



static var _fast: = -1.0


static func clock() -> float:
	if _fast < 0.0:
		_fast = 6.0 if UserArgs.args.has("--medicfast") else 1.0
	return _fast



const HEAL_TIME: = 30.0
const RESTORE_TIME: = 60.0

const DISCHARGE_HP: = 0.55


const EVAC_RANGE: = 170.0
const SCAN_EVERY: = 0.5

const ENEMY_NEAR: = 11.0


const RUN_OUT: = 3.2
const WALK: = 1.6





const CARRY_SPEED: = GaitAnim.JOG_SPEED


const DRAG_SPEED: = 0.85
const LIMP_SPEED: = GaitAnim.LIMP_SPEED



const HELPER_RANGE: = 24.0
const HELPER_WAIT: = 14.0


const LAY_T: = 0.75
const LOAD_T: = 1.7
const LOAD_T_ALONE: = 2.6
const LIFT_T: = 1.0
const FOLD_T: = 1.1
const SLING_T: = 0.6



const KNEEL_OUT: = 0.62
const LAY_OFF: = 0.8


const BED_FEET: = 0.86

const DOOR_IN: = 2.4

const LITTER_TIME: = 45.0

const RACK: = 3

const TRAIL_LOOK: = 5.0





const KNEEL_WAIT: = 4.0
const STALL_T: = 12.0


const SLID_IN_T: = 4.0


const REFUSE_T: = 60.0





const LIP_LIFT_T: = 2.6


const LIP_ROLL_T: = LOAD_T * 0.8 + 0.1
const LIP_OUT: = 0.55
const LIP_STAND: = 0.55
const LIP_CLEAR: = 0.32


const LIP_ALONG: = [0.0, -1.1, 1.1, -1.31, 1.13]

const LIP_BEARINGS: = 16


enum Phase{OUTBOUND, LAY, LOAD, WAIT_HELPER, POSITION, LIFT, CARRY, ENTER, 
	EXIT, FOLD, SLING, GRIP, DRAG, PICKUP, RACK, LIP_DOWN, LIP_LIFT, LIP_CLIMB}



class Job:
	extends RefCounted
	var casualty: Soldier = null

	var a: SoldierBrain = null

	var b: SoldierBrain = null
	var b_helper: = false
	var stretcher: Stretcher = null
	var phase: = 0
	var t: = 0.0
	var alone: = false

	var dir: = Vector3.FORWARD
	var side: = Vector3.RIGHT
	var centre: = Vector3.ZERO
	var lay_xf: = Transform3D.IDENTITY
	var from_xf: = Transform3D.IDENTITY
	var routes: = {}
	var trail: = PackedVector3Array()
	var ghost_leg: = 0
	var wait: = 0.0


	var b_late: = false


	var best: = INF
	var stall: = 0.0


	var best_line: = INF
	var settle: = 0.0


	var out_dir: = Vector3.ZERO
	var out_t: = 0.0

	var site_centre: = Vector3.INF
	var site_dir: = Vector3.ZERO
	var blocked_right: = 0
	var blocked_left: = 0


	var trench: = false
	var lip_at: = Vector3.INF
	var lip_n: = Vector3.ZERO
	var lip_t: = 0.0


	var held: = false
	var held_t: = 0.0



class Walker:
	extends RefCounted
	var brain: SoldierBrain = null

	var home = null
	var fob: Fob = null
	var at: = Vector3.INF
	var phase: = 0
	var t: = 0.0
	var routes: = {}

	var whole: = false


var game: Node = null


var facility: Node = null

var post: = false
var team: = 0
var jobs: Array = []

var patients: Array = []
var walkers: Array = []

var rack: Array = []
var litter: Array = []

var admitted: = 0
var discharged: = 0
var restored: = 0

var healed: Array = []


var given_up: = 0
var carries_stalled: = 0

var _squad: Squad = null
var _scan_t: = 0.0


var _now: = 0.0
var _refused: = {}



var _idle_routes: = {}


func init(g: Node, f: Node) -> void :
	game = g
	facility = f
	post = f is TunnelAidPost
	team = f.team
	name = "MedicTent" if not post else "AidPost"

	if Net.puppet():
		return
	for i in (facility.BEDS if post else RACK):
		var st: = _new_stretcher()
		st.lay(_rack_xf(i))
		if post:

			st.set_meta("bed", i)
			TunnelNet.relayer(st, TunnelNet.LAYER)
		rack.append(st)



func _rack_size() -> int:
	return int(facility.BEDS) if post else RACK





func squad() -> Squad:
	if _squad == null or not is_instance_valid(_squad):
		_squad = Squad.new()
		_squad.name = "MedicalSection"
		_squad.team = team
		_squad.game = game
		_squad.medical = true
		_squad.objective = facility.door_point()
		add_child(_squad)
	return _squad



func take_man(brain: SoldierBrain) -> void :
	if brain == null:
		return
	facility.medics.append(brain)
	brain.lend_body()




func _physics_process(delta: float) -> void :
	if Net.puppet() or game == null or facility == null or not is_instance_valid(facility):
		return
	if not facility.built or facility.hp <= 0.0:
		return
	var prof: bool = game.has_method("_prof_begin")
	var t0: int = game._prof_begin() if prof else 0
	_now += delta
	_tick_medics(delta)
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = SCAN_EVERY
		_dispatch()
		if full_restore_on:
			_mend_walk_ins(SCAN_EVERY)


	if not jobs.is_empty():
		for job in jobs.duplicate():
			_tick_job(job, delta)
	if not patients.is_empty():
		_tick_patients(delta)
	if not walkers.is_empty():
		_tick_walkers(delta)
	if not litter.is_empty():
		_tick_litter(delta)
	if prof:
		game._prof_end(&"medic_tent", t0)




func _tick_medics(delta: float) -> void :
	var idle_i: = 0
	for m in facility.medics:
		if not _brain_ok(m):
			continue
		var s: Soldier = m.body
		if s.dead or s.downed:
			if m.suspended:
				m.suspended = false
			continue
		if s.evac_job != null:
			continue
		if not m.suspended:
			m.lend_body()
		_idle(m, idle_i, delta)
		idle_i += 1




func _idle(m: SoldierBrain, i: int, delta: float) -> void :
	var s: = m.body
	var spot: Vector3
	if post:
		spot = facility.idle_point(i)
	else:
		spot = facility.door_point() + Vector3(-1.25 + float(i) * 1.25, 0.0, 
			MedicTentVisual.AWN_D - 0.35 + (0.35 if i == 1 else 0.0))
	if _flat_dist(s.global_position, spot) > 0.7 or (post and s.below != TunnelNet.under_deck(spot)):
		_route(m, s, spot, WALK, delta, _idle_routes)
	else:
		_idle_routes.erase(s.get_instance_id())
		_stop(s)
		if post:
			s.face( - facility._dir)
		else:
			s.face(Vector3.BACK)
		s.set_stance(0.0)
		s.stop_aiming()




func _dispatch() -> void :
	for k in _refused.keys():
		if _now >= float(_refused[k]):
			_refused.erase(k)
	var idle: Array = []
	for m in facility.medics:
		if _brain_ok(m) and not m.body.dead and not m.body.downed\
		and m.body.evac_job == null and m.body.carrier == null:
			idle.append(m)
	if idle.is_empty():
		return

	if pair_up_on and idle.size() == 1:
		for j in jobs:
			if j.b == null and j.a != null and j.phase == Phase.OUTBOUND and not j.trench and _standing(j.a):
				_join(j, idle[0])
				return
	var c: = _pick_casualty(idle.size() >= 2)
	if c == null:
		return


	if _way_back_crosses(c) or (_in_channel(c.global_position) and _lip_for(c).is_empty()):
		_refused[c.get_instance_id()] = _now + REFUSE_T
		return
	idle.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(c.global_position)\
		< y.body.global_position.distance_squared_to(c.global_position))
	var job: = Job.new()
	job.casualty = c
	job.a = idle[0]
	if idle.size() >= 2:
		job.b = idle[1]
	_begin(job)




func _pick_casualty(pair: = true) -> Soldier:
	var door: Vector3 = facility.door_point()
	var best: Soldier = null
	var best_score: = INF
	for list in [game.soldiers, game.retired]:
		for s in list:
			if not is_instance_valid(s) or s.team != team:
				continue
			var score: = _casualty_score(s, door, pair)
			if score < best_score:
				best_score = score
				best = s
	return best


func _casualty_score(s: Soldier, door: Vector3, pair: = true) -> float:
	if s.evac_claim != null or s.evac_job != null or s.surrendered or s.carrier != null:
		return INF
	if _refused.has(s.get_instance_id()) and _now < float(_refused[s.get_instance_id()]):
		return INF
	if not s.dead:
		if not s.downed or s.retired:
			return INF

		if s.being_healed or s.being_dragged or is_instance_valid(s.rescue_holder):
			return INF




		if not _squads_yield(s):
			return INF
	else:
		if game.get("_sinking") != null and game._sinking.has(s):
			return INF

		if s.on_hull:
			return INF
	var p: = s.global_position


	if post:
		if not s.below:
			return INF
	elif p.y > 1.6 or p.y < -3.5:
		return INF


	var wn = game.arena.water if game.arena != null else null
	if wn != null and wn.depth_at(Vector2(p.x, p.z)) > WaterNet.WADE_DEPTH:
		return INF

	if not pair and _in_channel(p):
		return INF
	var d: = _flat_dist(door, p)
	if d > EVAC_RANGE:
		return INF
	for o in game.near(p, ENEMY_NEAR):
		if is_instance_valid(o) and o.team != team and not o.dead and not o.downed\
		and not o.surrendered and _flat_dist(o.global_position, p) < ENEMY_NEAR\
		and o.below == s.below:


			return INF

	return d * (1.35 if s.dead else 1.0)




func _squads_yield(s: Soldier) -> bool:
	if s.brain == null or not is_instance_valid(s.brain):
		return true
	for sq in game.squads:
		if sq == null or not is_instance_valid(sq) or sq.team != team:
			continue
		if not sq.rescuer.has(s.brain):
			continue
		if sq.player_rescue.has(s.brain):
			return false
		var r = sq.rescuer[s.brain]
		if r != null and is_instance_valid(r) and r.state != SoldierBrain.State.RESCUE_GO:
			return false
	return true


func _take_from_squads(s: Soldier) -> void :
	if s.brain == null or not is_instance_valid(s.brain):
		return
	for sq in game.squads:
		if sq != null and is_instance_valid(sq) and sq.team == team\
		and sq.rescuer.has(s.brain):
			sq.end_rescue(s.brain)


func _begin(job: Job) -> void :
	var c: = job.casualty
	_take_from_squads(c)
	c.evac_claim = self
	job.a.body.evac_job = job
	job.a.body.lip_refused = false
	if job.b != null:
		job.b.body.evac_job = job
		job.b.body.lip_refused = false
	job.stretcher = _take_stretcher()
	job.stretcher.fold = 0.0
	job.alone = job.b == null
	job.trench = job.b != null and _in_channel(c.global_position) and _plan_lip(job)
	jobs.append(job)
	if job.stretcher.mode == Stretcher.Mode.GROUND:

		_go(job, Phase.PICKUP)
	else:
		_in_hand(job)
		_go(job, Phase.OUTBOUND)











static var pair_up_on: = not UserArgs.args.has("--oldmedevacalone")

static var joined: = 0


func _join(job: Job, m: SoldierBrain) -> void :
	job.b = m
	job.b_helper = false
	job.alone = false
	m.body.evac_job = job
	m.body.lip_refused = false
	joined += 1


func _in_hand(job: Job) -> void :
	job.stretcher.mode = Stretcher.Mode.SIDE
	job.stretcher.holder_a = job.a.body
	job.stretcher.holder_b = null
	job.stretcher.back_mix = 1.0
	job.a.body.stretcher = job.stretcher
	job.a.body.stretcher_role = Soldier.StretcherRole.SIDE




func _tick_job(job: Job, delta: float) -> void :
	job.t += delta

	var c: = job.casualty
	if job.phase != Phase.EXIT and job.phase != Phase.RACK:
		if c == null or not is_instance_valid(c) or (c.retired and not c.dead)\
		or ( not c.dead and not c.downed) or c.surrendered\
		or (c.dead and game.get("_sinking") != null and game._sinking.has(c)):
			_end(job)
			return

	if job.a != null and not _standing(job.a):
		_bearer_lost(job, job.a)
		if not jobs.has(job):
			return
	if job.b != null and not _standing(job.b):
		_bearer_lost(job, job.b)
		if not jobs.has(job):
			return
	if job.a == null:
		_end(job)
		return


	if job.stretcher == null and job.phase in [Phase.LAY, Phase.FOLD, Phase.SLING, Phase.PICKUP, Phase.RACK]:
		_end(job)
		return
	match job.phase:
		Phase.OUTBOUND:
			_tick_outbound(job, delta)
		Phase.LAY:
			_tick_lay(job, delta)
		Phase.LOAD:
			_tick_load(job, delta)
		Phase.WAIT_HELPER:
			_tick_wait_helper(job, delta)
		Phase.POSITION:
			_tick_position(job, delta)
		Phase.LIFT:
			_tick_lift(job, delta)
		Phase.CARRY:
			_tick_carry(job, delta)
		Phase.ENTER:
			_tick_enter(job, delta)
		Phase.EXIT:
			_tick_exit(job, delta)
		Phase.FOLD:
			_tick_fold(job, delta)
		Phase.PICKUP:
			_tick_pickup(job, delta)
		Phase.RACK:
			_tick_rack(job, delta)
		Phase.SLING:
			_tick_sling(job, delta)
		Phase.GRIP:
			_tick_grip(job, delta)
		Phase.DRAG:
			_tick_drag(job, delta)
		Phase.LIP_DOWN:
			_tick_lip_down(job, delta)
		Phase.LIP_LIFT:
			_tick_lip_lift(job, delta)
		Phase.LIP_CLIMB:
			_tick_lip_climb(job, delta)


func _go(job: Job, phase: int) -> void :
	job.phase = phase
	job.t = 0.0
	job.wait = 0.0
	job.best = INF
	job.stall = 0.0
	job.best_line = INF
	job.settle = 0.0
	job.routes.clear()




func _plan_site(job: Job, delta: float) -> void :
	var c: = job.casualty
	var centre: = _body_centre(c)
	var dir: = _way_out(job, centre, delta)
	var right: = Vector3( - dir.z, 0.0, dir.x)
	var comer: = job.a.body.global_position
	var s: = -1.0 if (comer - centre).dot(right) > 0.0 else 1.0




	if _flat_dist(centre, job.site_centre) > 0.1 or dir.dot(job.site_dir) < 0.9995:
		job.site_centre = centre
		job.site_dir = dir
		job.blocked_right = _site_blocked(centre, dir, right)
		job.blocked_left = _site_blocked(centre, dir, - right)
	var here: = job.blocked_right if s > 0.0 else job.blocked_left
	var there: = job.blocked_left if s > 0.0 else job.blocked_right
	if here > there:
		s = - s
	job.dir = dir
	job.side = right * s
	job.centre = centre
	var lay: = centre + job.side * LAY_OFF
	lay.y = c.global_position.y
	job.lay_xf = Transform3D(Basis(Vector3.UP.cross(dir).normalized(), Vector3.UP, dir), lay)









func _way_out(job: Job, centre: Vector3, delta: float) -> Vector3:
	var straight: Vector3 = facility.door_point() - centre
	straight.y = 0.0
	straight = straight.normalized() if straight.length_squared() > 0.01 else Vector3.BACK
	job.out_t -= delta
	var map = game.get("map")
	if job.out_t <= 0.0 and map != null:
		job.out_t = 2.0
		map.apply_weights(team)
		var path: PackedVector3Array = map.find_path(centre, _door_approach())
		if map.last_path_deferred:
			job.out_t = 0.25
		elif not path.is_empty():
			var far: = centre
			for p in path:
				far = p
				if _flat_dist(p, centre) >= 3.0:
					break
			var d: = far - centre
			d.y = 0.0
			job.out_dir = d.normalized() if d.length() > 0.5 else Vector3.ZERO
	return job.out_dir if job.out_dir != Vector3.ZERO else straight





func _way_left(s: Soldier, goal: Vector3) -> float:
	if s.path_index >= s.path.size():
		return _flat_dist(s.global_position, goal)
	var d: = _flat_dist(s.global_position, s.path[s.path_index])
	for i in range(s.path_index, s.path.size() - 1):
		d += _flat_dist(s.path[i], s.path[i + 1])
	return d + _flat_dist(s.path[s.path.size() - 1], goal)




func _kneel_at(job: Job, along: float) -> Vector3:
	var p: = job.centre + job.dir * along - job.side * KNEEL_OUT
	p.y = job.casualty.global_position.y
	return _open_spot(p)





func _site_blocked(centre: Vector3, dir: Vector3, side: Vector3) -> int:
	var map = game.get("map")
	if map == null or map.solid.is_empty():
		return 0
	var lay: = centre + side * LAY_OFF
	var r: = _runs()
	var n: = 0
	for p: Vector3 in [lay, 
			lay + dir * (Stretcher.GRIP_Z + Stretcher.FRONT_GRIP_BACK), 
			lay - dir * (Stretcher.GRIP_Z + Stretcher.REAR_GRIP_FWD), 
			centre + dir * 0.3 - side * KNEEL_OUT, 
			centre - dir * 0.55 - side * KNEEL_OUT]:
		var c: Vector2i = map.world_to_fine(p)



		n += int(map.solid[c.y * map.N + c.x] != 0 or (r != null and r.sdf(p.x, p.z) < 0.3))
	return n





func _open_spot(p: Vector3) -> Vector3:
	var map = game.get("map")
	if map == null or map.solid.is_empty():
		return p


	var r: = _runs()
	var low: = p.y < - TrenchNet.DEPTH * 0.5
	var c: Vector2i = map.world_to_fine(p)
	if map.solid[c.y * map.N + c.x] == 0 and (r == null or _storey_ok(r, p, low)):
		return p
	var best: = p
	var best_d: = INF
	for dj in range(-3, 4):
		for di in range(-3, 4):
			var d: = Vector2(di, dj).length()
			if d >= best_d or not _roomy(map, c.x + di, c.y + dj):
				continue
			if r != null and not _storey_ok(r, map.fine_to_world(c.x + di, c.y + dj), low):
				continue
			best_d = d
			var w: Vector3 = map.fine_to_world(c.x + di, c.y + dj)
			best = Vector3(w.x, p.y, w.z)
	return best




static func _storey_ok(r: TrenchRuns, p: Vector3, low: bool) -> bool:
	var d: = r.sdf(p.x, p.z)
	return d < -0.3 if low else d >= 0.3


static func _roomy(map, i: int, j: int) -> bool:
	var n: int = map.N
	if i < 1 or j < 1 or i >= n - 1 or j >= n - 1:
		return false
	var sol: PackedByteArray = map.solid
	return sol[j * n + i] == 0 and sol[j * n + i - 1] == 0 and sol[j * n + i + 1] == 0\
	and sol[(j - 1) * n + i] == 0 and sol[(j + 1) * n + i] == 0




func _stalled(job: Job, d: float, delta: float) -> bool:
	if d < job.best - 0.5:
		job.best = d
		job.stall = 0.0
		return false
	job.stall += delta
	return job.stall > STALL_T


















static var stall_measure_on: bool = not UserArgs.args.has("--oldmedicstall")



func _walk_stalled(job: Job, s: Soldier, goal: Vector3, delta: float) -> bool:
	if not stall_measure_on:
		return _stalled(job, _way_left(s, goal), delta)
	var d: = _way_left(s, goal)
	if s.path_index < s.path.size():
		return _stalled(job, d, delta)
	if d < job.best_line - 0.5:
		job.best_line = d
		job.stall = 0.0
		return false
	job.stall += delta
	return job.stall > STALL_T





func _pair_loads(job: Job) -> bool:
	return job.b != null and not job.b_helper and not job.b_late




func _tick_pickup(job: Job, delta: float) -> void :
	var a: = job.a.body
	var st: = job.stretcher
	if job.b != null:
		if job.trench:
			_route(job.b, job.b.body, _lift_spot(job, -0.45), RUN_OUT, delta, job.routes)
		else:
			_plan_site(job, delta)
			_route(job.b, job.b.body, _kneel_at(job, -0.55), RUN_OUT, delta, job.routes)
	var beside: = st.rest.origin + st.rest.basis.x * 0.62
	if job.t < 8.0 and _flat_dist(a.global_position, beside) > 0.45\
	and st.holder_a == null:
		_route(job.a, a, beside, RUN_OUT, delta, job.routes, 0.4)
		return
	_stop(a)
	if st.holder_a == null:
		st.sling_from = st.rest
		st.holder_a = a
		job.wait = 0.0
		a.set_stance(0.5)
	job.wait += delta
	var u: = clampf(job.wait / 0.55, 0.0, 1.0)
	var e: = u * u * (3.0 - 2.0 * u)
	st.rest = st.sling_from.interpolate_with(Stretcher.side_xf(a.global_transform), e)
	if u >= 1.0:
		a.set_stance(0.0)
		_in_hand(job)
		_go(job, Phase.OUTBOUND)


func _tick_outbound(job: Job, delta: float) -> void :



	if not job.trench and _in_channel(job.casualty.global_position):
		if job.b == null or not _plan_lip(job):
			_give_up(job)
			return
		job.trench = true
		job.routes.clear()
	if job.trench:
		_tick_outbound_lip(job, delta)
		return
	_plan_site(job, delta)
	var a: = job.a.body
	var c: = job.casualty
	if job.alone:


		var head: = _kneel_at(job, -0.55)
		var to_him: = _flat_dist(a.global_position, c.global_position)
		if to_him > 2.4:
			if _walk_stalled(job, a, head, delta):
				_give_up(job)
				return
			_route(job.a, a, head, RUN_OUT, delta, job.routes)
			return
		_stop(a)
		var helper: = _find_helper(job)
		if helper != null:
			_lend_helper(job, helper)
			_go(job, Phase.LAY)
		else:
			_go(job, Phase.FOLD)
		return
	var ka: = _kneel_at(job, 0.3)
	var kb: = _kneel_at(job, -0.55)
	var a_d: = _flat_dist(a.global_position, ka)


	if a_d < 2.5:
		job.wait += delta
	var a_there: = a_d < 0.5 or job.wait > KNEEL_WAIT
	if not a_there:
		if _walk_stalled(job, a, ka, delta):
			_give_up(job)
			return
		_route(job.a, a, ka, RUN_OUT, delta, job.routes)
	else:
		_stop(a)
		a.face(job.side)
	if job.b != null:
		var b: = job.b.body
		if _flat_dist(b.global_position, kb) < 0.5:
			_stop(b)
			b.face(job.side)
			b.set_stance(0.6)
		else:
			_route(job.b, b, kb, RUN_OUT, delta, job.routes)
	if a_there:
		_go(job, Phase.LAY)




func _tick_lay(job: Job, delta: float) -> void :
	var a: = job.a.body
	var st: = job.stretcher
	a.face(job.side)
	a.set_stance(0.55)
	_stop(a)
	if job.b != null:
		if job.trench:
			_route(job.b, job.b.body, _lift_spot(job, -0.45), RUN_OUT, delta, job.routes)
		else:
			_hold_kneel(job, job.b.body, -0.55, delta)
	if job.t <= delta * 1.5:
		st.sling_from = Stretcher.side_xf(a.global_transform)
		st.mode = Stretcher.Mode.GROUND
		st.holder_a = null
		a.stretcher_role = Soldier.StretcherRole.LOAD
	var u: = clampf(job.t / LAY_T, 0.0, 1.0)
	var e: = u * u * (3.0 - 2.0 * u)
	var xf: = st.sling_from.interpolate_with(job.lay_xf, e)
	xf.origin.y += sin(PI * e) * 0.35
	st.rest = xf
	if not job.trench:
		_load_grips(job, 0.0)
	if u >= 1.0:
		st.lay(job.lay_xf)
		if job.trench:
			_go(job, Phase.LIP_DOWN)
			return
		if not _pair_loads(job):


			_go(job, Phase.LOAD)
		elif _flat_dist(job.b.body.global_position, _kneel_at(job, -0.55)) < 0.6:
			_go(job, Phase.LOAD)
		elif job.t > LAY_T + KNEEL_WAIT:


			job.b_late = true
			job.b.body.set_stance(0.0)
			_go(job, Phase.LOAD)






func _tick_outbound_lip(job: Job, delta: float) -> void :
	job.lip_t -= delta
	if job.lip_t <= 0.0:
		job.lip_t = 2.0

		if _flat_dist(_body_centre(job.casualty), job.centre) > 0.3 and not _plan_lip(job):
			_give_up(job)
			return
	var a: = job.a.body
	var from: = job.lay_xf.origin + job.lip_n * 0.62
	from.y = 0.0
	var a_there: = _flat_dist(a.global_position, from) < 0.5 and a.global_position.y > -0.5
	if not a_there:
		if _walk_stalled(job, a, from, delta):
			_give_up(job)
			return
		_route(job.a, a, from, RUN_OUT, delta, job.routes)
	else:
		_stop(a)
		a.face(job.side)
	if job.b != null:
		var b: = job.b.body
		var kb: = _lift_spot(job, -0.45)
		if _down_at(b, kb):
			_stop(b)
			b.face(job.lip_n)
			b.set_stance(0.35)
		else:
			_route(job.b, b, kb, RUN_OUT, delta, job.routes)
	if a_there:
		_go(job, Phase.LAY)




func _tick_lip_down(job: Job, delta: float) -> void :
	var a: = job.a.body
	if job.t <= delta * 1.5:
		a.stretcher_role = Soldier.StretcherRole.NONE
		a.load_target = null
		a.set_stance(0.0)
	if job.b == null:
		_give_up(job)
		return
	var b: = job.b.body
	var ka: = _lift_spot(job, 0.45)
	var kb: = _lift_spot(job, -0.45)
	var a_ok: = _down_at(a, ka)
	var b_ok: = _down_at(b, kb)


	if b_ok and not job.held:
		var cas: = job.casualty
		if cas.dead or cas.rescue_ready():
			if _take_hold(job) == null:
				_end(job)
				return
			job.held = true
			job.held_t = job.t
	if a_ok:
		_stop(a)
		a.face(job.lip_n)
		a.set_stance(0.35)
	else:
		if _walk_stalled(job, a, ka, delta):
			_give_up(job)
			return
		_route(job.a, a, ka, RUN_OUT, delta, job.routes)
	if b_ok:
		_stop(b)
		b.face(job.lip_n)
		b.set_stance(0.35)
	else:
		_route(job.b, b, kb, RUN_OUT, delta, job.routes)
	if a_ok and b_ok and job.held and job.t - job.held_t > LIP_ROLL_T:
		_go(job, Phase.LIP_LIFT)



func _tick_lip_lift(job: Job, delta: float) -> void :
	var a: = job.a.body
	var b: = job.b.body
	var st: = job.stretcher
	if job.t <= delta * 1.5:
		var c: = job.casualty
		if not job.held:
			if not c.dead and not c.rescue_ready():
				job.t = 0.0
				return
			c = _take_hold(job)
			if c == null:
				_end(job)
				return
			job.held = true
		job.from_xf = c.global_transform
		job.centre = _body_centre(c)
		for s in [a, b]:
			s.stretcher = st
			s.stretcher_role = Soldier.StretcherRole.LOAD
			s.load_target = c
		a.load_along = -0.35
		b.load_along = 0.45
	var u: = clampf(job.t / LIP_LIFT_T, 0.0, 1.0)
	for s in [a, b]:
		_stop(s)
		s.face(job.lip_n)

		s.set_stance(lerpf(0.62, 0.0, _ease(u / 0.35)))
	_lift_over(job, u)
	if u >= 1.0:
		var c: = job.casualty
		c.on_stretcher = st
		st.casualty = c
		_go(job, Phase.LIP_CLIMB)




func _tick_lip_climb(job: Job, delta: float) -> void :
	_place_on(job, 1.0)
	if job.t <= delta * 1.5:
		for m in [job.a, job.b]:
			var s: Soldier = m.body
			s.stretcher_role = Soldier.StretcherRole.NONE
			s.load_target = null
			s.set_stance(0.0)
	var done: = true
	for m in [job.a, job.b]:
		var s: Soldier = m.body
		var spot: = _stand_front(job) if m == job.a else _stand_rear(job)
		if s.global_position.y > -0.5 and not s.traversing_trench():
			if _flat_dist(s.global_position, spot) > 0.25:
				done = false
				_route(m, s, spot, WALK, delta, job.routes, 0.2)
			else:
				_stop(s)
				s.face(job.dir)
			continue
		done = false
		if s.traversing_trench():
			continue

		var under: = spot - job.lip_n * (LIP_OUT + 0.5)
		under.y = - TrenchNet.DEPTH
		if _flat_dist(s.global_position, under) > 0.35:
			_route(m, s, under, WALK, delta, job.routes, 0.3)
		else:
			_route(m, s, spot, WALK, delta, job.routes, 0.2)
	if done:
		_go(job, Phase.POSITION)
	elif job.t > STALL_T:
		_give_up(job)


static func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)







func _lift_over(job: Job, u: float) -> void :
	var c: = job.casualty
	var st: = job.stretcher
	if c == null or not is_instance_valid(c) or st == null:
		return
	var xf: = st.tick_xf()
	var yaw: = Basis.looking_at(xf.basis.z, Vector3.UP)
	var bed: = (xf * Vector3(0.0, Stretcher.BED_Y, 0.0)).y - xf.origin.y
	var n: = job.lip_n
	var t: = Vector3( - n.z, 0.0, n.x)
	var lip: = job.lip_at


	var m0: = job.from_xf.origin + job.from_xf.basis.z * BED_FEET
	var m1: = xf.origin
	var a0: = (m0 - lip).dot(n)
	var b0: = (m0 - lip).dot(t)
	var a1: = (m1 - lip).dot(n)
	var b1: = (m1 - lip).dot(t)
	var aa: float
	if u < 0.45:
		aa = lerpf(a0, minf(a0, -0.3), _ease(u / 0.45))
	elif u < 0.6:
		aa = minf(a0, -0.3)
	else:
		aa = lerpf(minf(a0, -0.3), a1, _ease((u - 0.6) / 0.4))
	var bb: = lerpf(b0, b1, _ease(u))
	var top: = xf.origin.y + LIP_CLEAR
	var y: float
	if u < 0.6:
		y = lerpf(job.from_xf.origin.y, top, _ease(u / 0.6))
	else:
		y = lerpf(top, xf.origin.y, _ease((u - 0.6) / 0.4))
	var q: = job.from_xf.basis.get_rotation_quaternion().slerp(
		yaw.get_rotation_quaternion(), _ease((u - 0.05) / 0.4))
	var b: = Basis(q)
	var mid: = lip + n * aa + t * bb

	var root: = mid - b.z * BED_FEET
	var k: = _ease((u - 0.6) / 0.4)
	c.global_transform = Transform3D(b, Vector3(root.x, y, root.z))
	c._fall.position.y = Soldier.DOWN_LIFT + bed * k





func _lift_spot(job: Job, along: float) -> Vector3:
	var p: = _body_centre(job.casualty) + job.dir * along - job.lip_n * LIP_STAND
	p.y = - TrenchNet.DEPTH
	var r: = _runs()
	if r != null:
		for i in 10:
			if r.sdf(p.x, p.z) < -0.35:
				break
			p += job.lip_n * 0.15
	return p




func _down_at(s: Soldier, p: Vector3) -> bool:
	return not s.traversing_trench() and s.global_position.y < - TrenchNet.DEPTH * 0.45\
	and _flat_dist(s.global_position, p) < 0.4




func _runs() -> TrenchRuns:
	if not Soldier.tow_lip_on or post or game == null:
		return null
	var tr = game.get("trench")
	return tr.runs if tr != null and tr.runs != null else null



func _in_channel(p: Vector3) -> bool:
	var r: = _runs()
	return r != null and p.y < - TrenchNet.DEPTH * 0.5 and p.y > - TrenchNet.DEPTH - 0.4\
	and r.sdf(p.x, p.z) < 0.25


static var _debug_lip: = UserArgs.args.has("--liptrace")






func _way_back_crosses(c: Soldier) -> bool:
	return _crosses_toward_door(c.global_position)



func _crosses_toward_door(from: Vector3) -> bool:
	var r: = _runs()
	if r == null:
		return false
	var a: = Vector2(from.x, from.z)
	var door: Vector3 = facility.door_point()
	var to: = Vector2(door.x, door.z) - a
	var total: = to.length()
	if total < 0.5:
		return false
	var dir: = to / total
	var t: = 0.0
	var out: = r.sdf(a.x, a.y) >= 0.0
	while t < total:
		var q: = a + dir * t
		var d: = r.sdf(q.x, q.y)
		if d < 0.0:
			if out:
				return true
			t += maxf( - d, 0.25)
		else:
			out = true
			t += maxf(d, 0.25)
	return false






func _lip_for(c: Soldier) -> Dictionary:
	var r: = _runs()
	if r == null or c == null or not is_instance_valid(c):
		return {}

	var key: = Vector2i(c.get_instance_id(), Engine.get_physics_frames())
	if key == _lip_key:
		return _lip_last
	_lip_key = key
	_lip_last = _lip_search(c, r)
	return _lip_last


var _lip_key: = Vector2i(-1, -1)
var _lip_last: = {}


func _lip_search(c: Soldier, r: TrenchRuns) -> Dictionary:
	var centre: = _body_centre(c)


	for _i in 10:
		var f: = r.sdf(centre.x, centre.z)
		if f < -0.25:
			break
		var g: = r.normal_at(centre.x, centre.z)
		if g == Vector2.ZERO:
			break
		centre -= Vector3(g.x, 0.0, g.y) * maxf(f + 0.3, 0.1)
	var door: Vector3 = facility.door_point()
	var to_door: = Vector3(door.x - centre.x, 0.0, door.z - centre.z)
	to_door = to_door.normalized() if to_door.length_squared() > 0.01 else Vector3.BACK
	var map = game.get("map")
	var tr = game.get("trench")



	var found: Array = []
	for k in LIP_BEARINGS:
		var ang: = TAU * float(k) / float(LIP_BEARINGS)
		var dir: = Vector3(cos(ang), 0.0, sin(ang))

		var d: = 0.0
		var hit: = false
		for _i in 12:
			var f: = r.sdf(centre.x + dir.x * d, centre.z + dir.z * d)
			if f >= 0.0:
				hit = true
				break
			d += maxf( - f, 0.05)
			if d > 2.8:
				break
		if not hit:
			continue
		var face: = centre + dir * d
		var g: = r.normal_at(face.x, face.z)
		if g == Vector2.ZERO:
			continue
		var n: = Vector3(g.x, 0.0, g.y)
		var t: = Vector3( - n.z, 0.0, n.x)
		if t.dot(to_door) < 0.0:
			t = - t
		var mid: = face + n * LIP_OUT
		var ok: = true
		var why: = ""
		for along: float in LIP_ALONG:
			var q: = mid + t * along
			if r.sdf(q.x, q.z) < 0.3:
				ok = false
				why = "channel %.1f" % along
				break
			if map != null and not map.solid.is_empty() and map.covers(q):
				var cc: Vector2i = map.world_to_fine(q)
				if map.solid[cc.y * map.N + cc.x] != 0:
					ok = false
					why = "solid %.1f" % along
					break
		if _debug_lip:
			print("[liptrace] k=%d d=%.2f n.door=%.2f ok=%s %s" % [k, d, n.dot(to_door), ok, why])
		if ok:
			found.append([d - 1.5 * n.dot(to_door), face, n, t, mid])
	found.sort_custom( func(x, y): return x[0] < y[0])
	for cand in found:
		var mid: Vector3 = cand[4]

		if _crosses_toward_door(mid):
			if _debug_lip:
				print("[liptrace] best refused: way home")
			continue
		var t: Vector3 = cand[3]
		var top: = 0.0
		if tr != null:
			for along: float in LIP_ALONG:
				top = maxf(top, float(tr.drawn_ground_y(mid + t * along)))
		mid.y = top
		var face: Vector3 = cand[1]
		return {"at": Vector3(face.x, 0.0, face.z), "n": cand[2], "t": t, 
			"lay": Transform3D(Basis(Vector3.UP.cross(t).normalized(), Vector3.UP, t), mid)}
	return {}



func _plan_lip(job: Job) -> bool:
	var lip: = _lip_for(job.casualty)
	if lip.is_empty():
		return false
	job.lip_at = lip.at
	job.lip_n = lip.n
	job.dir = lip.t

	job.side = - lip.n
	job.centre = _body_centre(job.casualty)
	job.lay_xf = lip.lay
	return true



func _tick_load(job: Job, delta: float) -> void :
	var a: = job.a.body
	var st: = job.stretcher
	var loaders: = 2 if _pair_loads(job) else 1
	var dur: = LOAD_T if loaders == 2 else LOAD_T_ALONE
	if job.t <= delta * 1.5 and _in_channel(job.casualty.global_position):


		_give_up(job, SLID_IN_T)
		return
	if job.t <= delta * 1.5:

		var cas: = job.casualty
		if not cas.dead and not cas.rescue_ready():
			job.t = 0.0
			_hold_kneel(job, a, 0.3 if loaders == 2 else -0.1, delta)
			return
		var c: = _take_hold(job)
		if c == null:
			_end(job)
			return
		job.from_xf = c.global_transform
		a.stretcher_role = Soldier.StretcherRole.LOAD
		if loaders == 2:
			job.b.body.stretcher = st
			job.b.body.stretcher_role = Soldier.StretcherRole.LOAD
	_hold_kneel(job, a, 0.3 if loaders == 2 else -0.1, delta)
	if loaders == 2:
		_hold_kneel(job, job.b.body, -0.55, delta)
	elif job.b != null:

		_route(job.b, job.b.body, _stand_rear(job), RUN_OUT, delta, job.routes)
	var u: = clampf(job.t / dur, 0.0, 1.0)
	var e: = u * u * (3.0 - 2.0 * u)
	_place_on(job, e)
	_load_grips(job, e)
	if u >= 1.0:
		var c: = job.casualty
		c.on_stretcher = st
		st.casualty = c
		if job.b == null:
			_go(job, Phase.WAIT_HELPER)
		elif (job.b_helper or job.b_late)\
		and _flat_dist(job.b.body.global_position, _stand_rear(job)) > 0.6:
			_go(job, Phase.WAIT_HELPER)
		else:
			_go(job, Phase.POSITION)


func _tick_wait_helper(job: Job, delta: float) -> void :
	var a: = job.a.body
	_place_on(job, 1.0)
	_hold_kneel(job, a, -0.1, delta)
	_load_grips(job, 1.0)
	if job.b == null or job.t > HELPER_WAIT:

		_to_drag(job, a, false)
		return
	var b: = job.b.body
	if _flat_dist(b.global_position, _stand_rear(job)) < 0.6:
		_go(job, Phase.POSITION)
	else:
		_route(job.b, b, _stand_rear(job), RUN_OUT, delta, job.routes)



func _tick_position(job: Job, delta: float) -> void :
	_place_on(job, 1.0)
	var a: = job.a.body
	var b: = job.b.body
	for s in [a, b]:
		if s.stretcher_role == Soldier.StretcherRole.LOAD:
			s.stretcher_role = Soldier.StretcherRole.NONE
			s.load_target = null
	var fa: = _stand_front(job)
	var fb: = _stand_rear(job)
	var ok_a: = _flat_dist(a.global_position, fa) < 0.25
	var ok_b: = _flat_dist(b.global_position, fb) < 0.25
	if ok_a:
		_stop(a)
		a.face(job.dir)
		a.set_stance(0.7)
	else:
		a.set_stance(0.0)
		_route(job.a, a, fa, WALK, delta, job.routes, 0.2)
	if ok_b:
		_stop(b)
		b.face(job.dir)
		b.set_stance(0.7)
	else:
		b.set_stance(0.0)
		_route(job.b, b, fb, WALK, delta, job.routes, 0.2)
	if ok_a and ok_b:
		_go(job, Phase.LIFT)
	elif job.t > 6.0:
		if _flat_dist(a.global_position, fa) < 1.0 and _flat_dist(b.global_position, fb) < 1.0:
			_go(job, Phase.LIFT)
		else:


			_to_drag(job, a, false)


func _stand_front(job: Job) -> Vector3:
	var p: = job.lay_xf.origin + job.dir * (Stretcher.GRIP_Z + Stretcher.FRONT_GRIP_BACK)
	return _open_spot(Vector3(p.x, job.lay_xf.origin.y, p.z))


func _stand_rear(job: Job) -> Vector3:
	var p: = job.lay_xf.origin - job.dir * (Stretcher.GRIP_Z + Stretcher.REAR_GRIP_FWD)
	return _open_spot(Vector3(p.x, job.lay_xf.origin.y, p.z))



func _tick_lift(job: Job, delta: float) -> void :
	var a: = job.a.body
	var b: = job.b.body
	var st: = job.stretcher
	if job.t <= delta * 1.5:


		a.face(job.dir)
		b.face(job.dir)
		st.mode = Stretcher.Mode.PAIR
		st.holder_a = a
		st.holder_b = b
		st.lift = 0.0
		a.stretcher = st
		b.stretcher = st
		a.stretcher_role = Soldier.StretcherRole.FRONT
		b.stretcher_role = Soldier.StretcherRole.REAR
		a.set_carry_gait()
		b.set_carry_gait()
		job.trail = PackedVector3Array([b.global_position, a.global_position])
	_stop(a)
	_stop(b)
	var u: = clampf(job.t / LIFT_T, 0.0, 1.0)
	var e: = u * u * (3.0 - 2.0 * u)
	st.lift = e
	a.set_stance(0.7 * (1.0 - e))
	b.set_stance(0.7 * (1.0 - e))
	_place_on(job, 1.0)
	if u >= 1.0:
		_go(job, Phase.CARRY)





func _tick_carry(job: Job, delta: float) -> void :
	var a: = job.a.body
	var b: = job.b.body
	var goal: = _door_approach()


	if a.lip_refused or b.lip_refused:
		a.lip_refused = false
		b.lip_refused = false
		_drop(job, job.stretcher.tick_xf())
		_give_up(job)
		return
	if _walk_stalled(job, a, goal, delta):


		carries_stalled += 1
		_to_drag(job, a, false)
		return
	a.set_stance(0.0)
	b.set_stance(0.0)
	_trail_push(job, a.global_position)
	var mark: = _trail_back(job, a.global_position, Stretcher.PAIR_GAP)
	var err: = _flat_dist(b.global_position, mark)
	var speed: = CARRY_SPEED
	if err > 0.5:
		speed *= clampf(1.0 - (err - 0.5) / 1.5, 0.0, 1.0)
	if _flat_dist(a.global_position, goal) < 0.7:
		_stop(a)
		if err < 0.4:
			_go(job, Phase.ENTER)
			job.ghost_leg = 0
	elif speed < 0.05:
		_stop(a)
	else:
		_route(job.a, a, goal, speed, delta, job.routes, 0.5)





	var steer: = _trail_follow(job, b.global_position, mark, 0.7)
	var ff: = Vector3.ZERO
	if speed > 0.05:
		var along: = steer - b.global_position
		along.y = 0.0
		ff = along.normalized() * a.velocity.length() if along.length() > 0.15 else a.velocity
	b.keep_station(steer, ff)
	var look: = a.global_position - b.global_position
	look.y = 0.0
	if look.length_squared() > 0.01:
		b.face(look.normalized())
	_place_on(job, 1.0)




func _tick_enter(job: Job, delta: float) -> void :
	if post:
		_admit_post(job)
		return
	var a: = job.a.body
	var door: Vector3 = facility.door_point()
	var pair: = job.b != null
	var depth: = Stretcher.PAIR_GAP + 1.0 if pair else DOOR_IN + 0.5
	var inside: = door + Vector3(0.0, 0.0, - depth)
	var line: = door + Vector3(0.0, 0.0, 1.2)
	if job.ghost_leg == 0 and a.ghost_at.x == INF:
		if _flat_dist(a.global_position, line) < 0.05:
			job.ghost_leg = 1
		else:
			_ghost(a, line, 0.9)
	if job.ghost_leg == 1 and a.ghost_at.x == INF:
		if _flat_dist(a.global_position, inside) < 0.05:
			job.ghost_leg = 2
		else:
			_ghost(a, inside, 1.0)
	if pair:
		var b: = job.b.body
		_trail_push(job, a.global_position)
		var mark: = _trail_back(job, a.global_position, Stretcher.PAIR_GAP)
		b.end_station()
		_ghost(b, mark, 1.3)
		var look: = a.global_position - b.global_position
		look.y = 0.0
		if look.length_squared() > 0.01:
			b.face(look.normalized())
		_place_on(job, 1.0)
		if b.global_position.z < door.z - 0.5:
			_admit(job)
		return
	_tow(job, delta, true)
	if not jobs.has(job):
		return
	var c: = job.casualty
	if c != null and is_instance_valid(c) and c.global_position.z < door.z - 0.4:
		_admit(job)



func _tick_exit(job: Job, _delta: float) -> void :
	var door: Vector3 = facility.door_point()
	var out: = door + Vector3(0.0, 0.0, 1.3)
	var done: = true
	for m in [job.a, job.b]:
		if m == null or not _brain_ok(m):
			continue
		var s: Soldier = m.body
		var spot: = out + Vector3(0.9 if m == job.b else -0.4, 0.0, 0.0)
		if _flat_dist(s.global_position, spot) > 0.05:
			done = false
			if s.ghost_at.x == INF:
				_ghost(s, spot, 1.2)
	if not done and job.t < 12.0:
		return
	if job.b != null:
		_release_man(job.b, job.b_helper)
		job.b = null
		job.b_helper = false
	if job.stretcher == null or rack.size() >= _rack_size():
		_end(job)
		return
	_go(job, Phase.RACK)


func _tick_rack(job: Job, delta: float) -> void :
	var a: = job.a.body
	var st: = job.stretcher
	var slot: = _rack_xf(rack.size())
	var beside: = slot.origin + slot.basis.x * 0.62
	if st.mode == Stretcher.Mode.SIDE:
		if job.t < 10.0 and _flat_dist(a.global_position, beside) > 0.45:
			_route(job.a, a, beside, WALK, delta, job.routes, 0.4)
			return
		_stop(a)
		st.sling_from = Stretcher.side_xf(a.global_transform)
		st.mode = Stretcher.Mode.GROUND
		st.holder_a = null
		a.stretcher = null
		a.stretcher_role = Soldier.StretcherRole.NONE
		a.set_stance(0.5)
		job.wait = 0.0
	job.wait += delta
	var u: = clampf(job.wait / 0.55, 0.0, 1.0)
	var e: = u * u * (3.0 - 2.0 * u)
	st.rest = st.sling_from.interpolate_with(slot, e)
	if u >= 1.0:
		a.set_stance(0.0)
		_end(job)



func _tick_fold(job: Job, delta: float) -> void :
	var a: = job.a.body
	var st: = job.stretcher
	_stop(a)
	a.set_stance(0.55)
	if job.t <= delta * 1.5:
		var fwd: = - a.global_transform.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3.FORWARD
		var right: = Vector3( - fwd.z, 0.0, fwd.x)
		var at: = a.global_position + right * 0.62 + fwd * 0.25
		at.y = a.global_position.y
		st.sling_from = Stretcher.side_xf(a.global_transform)
		job.lay_xf = Transform3D(Basis(Vector3.UP.cross(fwd).normalized(), Vector3.UP, fwd)
			* Basis(Vector3.UP, PI), at)
		st.mode = Stretcher.Mode.GROUND
		st.holder_a = null
		a.stretcher_role = Soldier.StretcherRole.FOLD
	var lay_u: = clampf(job.t / (LAY_T * 0.7), 0.0, 1.0)
	var fold_u: = clampf((job.t - LAY_T * 0.7) / FOLD_T, 0.0, 1.0)
	var e: = lay_u * lay_u * (3.0 - 2.0 * lay_u)
	var xf: = st.sling_from.interpolate_with(job.lay_xf, e)
	xf.origin.y += sin(PI * e) * 0.2
	st.rest = xf
	st.fold = fold_u * fold_u * (3.0 - 2.0 * fold_u)
	if fold_u >= 1.0:
		_go(job, Phase.SLING)



func _tick_sling(job: Job, delta: float) -> void :
	var a: = job.a.body
	var st: = job.stretcher
	_stop(a)
	if job.t <= delta * 1.5:
		st.sling_from = st.rest
		st.back_mix = 0.0
		st.mode = Stretcher.Mode.BACK
		st.holder_a = a
		a.stretcher = st
		a.stretcher_role = Soldier.StretcherRole.BACK
	var u: = clampf(job.t / SLING_T, 0.0, 1.0)
	a.set_stance(0.55 * (1.0 - u))
	st.back_mix = u
	if u >= 1.0:
		_go(job, Phase.GRIP)



func _tick_grip(job: Job, delta: float) -> void :
	var a: = job.a.body
	if job.t <= delta * 1.5:
		var c: = _take_hold(job)
		if c == null:
			_end(job)
			return
		if c.on_stretcher != null:
			c.on_stretcher = null
			if job.stretcher != null and job.stretcher.casualty == c:
				job.stretcher.casualty = null
			c._fall.position.y = Soldier.DOWN_LIFT
		c.set_drag_pose()
	var c: = job.casualty
	if c == null or not is_instance_valid(c):
		_end(job)
		return



	var shoulders: Vector3 = c.global_transform * c.rescue_anchor
	if Soldier.tow_trail_on:
		var station: = c.rescue_station()
		if _flat_dist(a.global_position, station) > 0.5 and job.t < 6.0:
			_route(job.a, a, station, WALK, delta, job.routes, 0.4)
			return
	elif _flat_dist(a.global_position, shoulders) > 1.3 and job.t < 6.0:
		_route(job.a, a, shoulders, WALK, delta, job.routes, 0.8)
		return
	_stop(a)
	if not c.rescue_ready():
		return
	c.rescue_holder = a
	a.drag_target = c
	c.being_dragged = true
	_go(job, Phase.DRAG)


func _tick_drag(job: Job, delta: float) -> void :
	var goal: = _door_approach()
	_tow(job, delta, false)
	if job.phase != Phase.DRAG or not jobs.has(job):
		return
	var a: = job.a.body

	if a.lip_refused:
		a.lip_refused = false
		a.release_hands()
		_give_up(job)
		return
	if _flat_dist(a.global_position, goal) < 0.9:
		_stop(a)
		_go(job, Phase.ENTER)
		job.ghost_leg = 0
		return
	if stall_measure_on and a.rescue_grip_busy() and job.settle < STALL_T:

		job.settle += delta
	elif _walk_stalled(job, a, goal, delta):
		a.release_hands()
		_give_up(job)
		return
	if not a.rescue_grip_busy():
		_route(job.a, a, goal, DRAG_SPEED, delta, job.routes, 0.6)





func _tow(job: Job, delta: float, ghost: bool) -> void :
	var a: = job.a.body
	var c: = job.casualty
	if c == null or not is_instance_valid(c) or c.dead or not c.downed:
		a.release_hands()
		_end(job)
		return
	a.set_lean(Vector3.ZERO, 0.0)
	a.set_stance(Soldier.DRAG_CROUCH)
	a.stop_aiming()
	if not c.rescue_ready():
		return
	c.rescue_holder = a
	a.drag_target = c
	c.being_dragged = true
	if a.rescue_grip_busy():
		_stop(a)


	if Soldier.tow_lip_on and a.traversing_trench():
		return
	var v: = a.velocity if not ghost else a._planar_velocity
	v.y = 0.0
	if v.length_squared() > 0.3 and not ghost:
		a.face( - v.normalized())
	elif ghost and v.length_squared() > 0.01:
		a.face( - v.normalized())
	var facing: = - a.global_transform.basis.z
	if Soldier.tow_trail_on:



		var want: = c.tow_plan(a.tow_hands(), delta)
		want.y = a.global_position.y
		if not ghost and job.a.has_method("_shorten_rope"):
			var shorter: Vector3 = job.a._shorten_rope(c, want)
			if shorter != Vector3.INF:
				want = shorter
		if not ghost and a.tow_slack(c) > 0.45:
			_stop(a)
		c.tow_apply(want, c.tow_ground(want, a.global_position.y), delta)
		return
	var axis: = c.global_transform.basis * c.rescue_axis
	if axis.length_squared() > 0.01:
		c.rotation.y += axis.signed_angle_to( - facing, Vector3.UP) * (1.0 - exp(-5.0 * delta))
	var grip: = a.global_position + facing * 0.6
	var offset: = c.global_transform.basis * c.rescue_anchor
	var p: = grip - Vector3(offset.x, 0.0, offset.z)
	p.y = a.global_position.y
	if not ghost and job.a.has_method("_shorten_rope"):
		var rope: Vector3 = job.a._shorten_rope(c, p)
		if rope != Vector3.INF:
			p = rope
	if not ghost and c.global_position.distance_to(p) > 0.45:
		_stop(a)
	c.global_position = c.global_position.move_toward(p, (Soldier.DRAG_SPEED + 2.5) * delta)








func _take_hold(job: Job) -> Soldier:
	var c: = job.casualty
	if c == null or not is_instance_valid(c):
		return null
	if c.dead:
		c = _swap_corpse(job)
		if c == null:
			return null
	c.evac_job = job
	c.evac_claim = self
	c.being_dragged = true
	c.rescue_holder = job.a.body
	c.stop_crawl()
	if c.lying_in_lie():
		c.release_lie(LOAD_T * 0.8)
		c._kill_fall_tween()
		var tw: = c.create_tween()
		c._fall_tween = tw
		tw.tween_property(c._fall, "quaternion", Soldier.FALL_SUPINE, LOAD_T * 0.8)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	elif c.shot_fall == Soldier.ShotFall.NONE:
		c.set_drag_pose()
	return c




func _swap_corpse(job: Job) -> Soldier:
	var dead: = job.casualty
	if not game.has_method("spawn_evac_body"):
		return null
	var s: Soldier = game.spawn_evac_body(dead, squad())
	if s == null:
		return null
	job.casualty = s
	return s



func _place_on(job: Job, e: float) -> void :
	var c: = job.casualty
	var st: = job.stretcher
	if c == null or not is_instance_valid(c) or st == null:
		return
	var xf: = st.tick_xf()

	var root: = xf * Vector3(0.0, 0.0, BED_FEET)
	var yaw: = Basis.looking_at(xf.basis.z, Vector3.UP)


	var ground: = job.a.body.global_position.y if job.a != null else c.global_position.y
	if st.mode == Stretcher.Mode.GROUND:
		ground = st.rest.origin.y
	var bed: = (xf * Vector3(0.0, Stretcher.BED_Y, 0.0)).y - ground
	if e >= 1.0:
		c.global_transform = Transform3D(yaw, Vector3(root.x, ground, root.z))
		c._fall.position.y = Soldier.DOWN_LIFT + bed
		return
	var from: = job.from_xf
	c.global_transform = Transform3D(Basis(from.basis.get_rotation_quaternion().slerp(
		yaw.get_rotation_quaternion(), e)), from.origin.lerp(Vector3(root.x, ground, root.z), e))
	c._fall.position.y = Soldier.DOWN_LIFT + bed * e + sin(PI * e) * 0.22





func _load_grips(job: Job, _e: float) -> void :
	var c: = job.casualty
	if job.a != null:
		var a: = job.a.body
		a.load_target = c
		a.load_along = -0.35 if _pair_loads(job) else 0.05
	if _pair_loads(job):
		var b: = job.b.body
		b.load_target = c
		b.load_along = 0.45


func _hold_kneel(job: Job, s: Soldier, along: float, delta: float) -> void :
	var spot: = _kneel_at(job, along)
	if _flat_dist(s.global_position, spot) > 0.35:
		var m: = s.brain
		if m != null:
			_route(m, s, spot, WALK, delta, job.routes, 0.25)
	else:
		_stop(s)
	s.face(job.side)
	s.set_stance(0.62)






func _bearer_lost(job: Job, lost: SoldierBrain) -> void :
	var lost_body: Soldier = lost.body if _brain_ok(lost) else null
	var survivor: SoldierBrain = job.b if lost == job.a else job.a
	var was_helper: = lost == job.b and job.b_helper
	_release_man(lost, was_helper)
	if lost == job.a:
		job.a = null
	else:
		job.b = null
		job.b_helper = false
	var loaded: = job.phase >= Phase.LOAD and job.phase <= Phase.CARRY\
	or (job.phase == Phase.ENTER and job.stretcher != null\
	and job.stretcher.casualty != null)

	var st: = job.stretcher
	if st != null and is_instance_valid(st):
		if st.mode == Stretcher.Mode.SIDE and st.holder_a == lost_body:
			_drop(job, st.tick_xf())
		elif st.mode == Stretcher.Mode.BACK and st.holder_a == lost_body:
			_drop(job, st.global_transform)
		elif st.mode == Stretcher.Mode.PAIR:
			_drop(job, st.tick_xf())
	if survivor == null or not _standing(survivor):
		_end(job)
		return
	job.a = survivor
	if job.b == survivor:
		job.b = null
	var sb: = survivor.body


	if job.phase == Phase.OUTBOUND:
		job.alone = true
		if st != null and job.stretcher == null:
			sb.stretcher = null
			sb.stretcher_role = Soldier.StretcherRole.NONE
		return
	if loaded or job.phase == Phase.LAY or job.phase == Phase.WAIT_HELPER\
	or job.phase == Phase.POSITION:
		_to_drag(job, sb, was_helper)
		return

	_end(job)




func _drop(job: Job, from: Transform3D) -> void :
	var st: = job.stretcher
	var flat: = from
	var fwd: = from.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.01:
		fwd = Vector3.FORWARD
	fwd = fwd.normalized()
	var ground: = job.casualty.global_position.y\
	if job.casualty != null and is_instance_valid(job.casualty) else from.origin.y
	flat = Transform3D(Basis(Vector3.UP.cross(fwd).normalized(), Vector3.UP, fwd), 
		Vector3(from.origin.x, ground, from.origin.z))
	st.fold = 0.0
	st.back_mix = 1.0
	for s in [st.holder_a, st.holder_b]:
		if s != null and is_instance_valid(s) and s.stretcher == st:
			s.stretcher = null
			s.stretcher_role = Soldier.StretcherRole.NONE
	st.lay(flat)
	if st.casualty != null and is_instance_valid(st.casualty):
		_place_on(job, 1.0)
	job.stretcher = null
	litter.append({"s": st, "t": LITTER_TIME})





func _to_drag(job: Job, s: Soldier, _helper: bool) -> void :
	var c: = job.casualty
	if c != null and is_instance_valid(c) and _in_channel(c.global_position):
		_give_up(job)
		return
	if job.stretcher != null and is_instance_valid(job.stretcher)\
	and job.stretcher.mode != Stretcher.Mode.GROUND:
		_drop(job, job.stretcher.tick_xf())
	elif job.stretcher != null and is_instance_valid(job.stretcher):
		litter.append({"s": job.stretcher, "t": LITTER_TIME})
		job.stretcher.casualty = null
		job.stretcher = null
	if c != null and is_instance_valid(c):
		if c.on_stretcher != null and c.downed and not c.dead:
			c._fall.position.y = Soldier.DOWN_LIFT
		c.on_stretcher = null



	if job.b != null:
		_release_man(job.b, job.b_helper)
		job.b = null
		job.b_helper = false
	job.b_late = false
	for st_s in [s]:
		st_s.stretcher = null
		st_s.stretcher_role = Soldier.StretcherRole.NONE
		st_s.clear_carry_gait()
		st_s.set_stance(0.0)
	job.alone = true
	_go(job, Phase.GRIP)







func admit_casualty(c: Soldier) -> void :
	if c == null or not is_instance_valid(c) or c.retired or c.dead:
		return
	patients.append({"kind": int(c.cls.kind), "t": HEAL_TIME / clock()})
	admitted += 1
	c.on_stretcher = null
	c.evac_job = null
	c.evac_claim = null
	game.unhook_soldier(c)
	c.vanish()




func admit_kind(kind: int) -> void :
	patients.append({"kind": kind, "t": HEAL_TIME / clock()})
	admitted += 1


func _admit(job: Job) -> void :
	var c: = job.casualty
	if c != null and is_instance_valid(c) and not c.retired:
		patients.append({"kind": int(c.cls.kind), "t": HEAL_TIME / clock(), "home": _home_squad(c)})
		admitted += 1
		c.on_stretcher = null
		c.evac_job = null
		c.evac_claim = null
		if job.a != null and _brain_ok(job.a) and job.a.body.drag_target == c:
			job.a.body.release_hands()
		if job.stretcher != null:
			job.stretcher.casualty = null
		game.unhook_soldier(c)
		c.vanish()
	job.casualty = null

	var st: = job.stretcher
	if st != null and is_instance_valid(st) and job.a != null:
		st.mode = Stretcher.Mode.SIDE
		st.holder_a = job.a.body
		st.holder_b = null
		st.lift = 0.0
		st.fold = 0.0
		st.back_mix = 1.0
		job.a.body.stretcher = st
		job.a.body.stretcher_role = Soldier.StretcherRole.SIDE
	elif job.a != null:
		job.a.body.stretcher_role = Soldier.StretcherRole.NONE
	if job.b != null:
		job.b.body.stretcher = null
		job.b.body.stretcher_role = Soldier.StretcherRole.NONE
	for m in [job.a, job.b]:
		if m != null and _brain_ok(m):
			m.body.clear_carry_gait()
			m.body.load_target = null



	for m in [job.a, job.b]:
		if m != null and _brain_ok(m):
			m.body.end_station()
			m.body.set_stance(0.0)
	_go(job, Phase.EXIT)
	_tick_exit(job, 0.0)





func _admit_post(job: Job) -> void :
	var c: = job.casualty
	var st: = job.stretcher
	if c == null or not is_instance_valid(c) or c.retired or st == null or not is_instance_valid(st):
		_end(job)
		return

	var bed: int = int(st.get_meta("bed", 0))
	st.holder_a = null
	st.holder_b = null
	st.lay(_rack_xf(bed))
	st.casualty = c
	_place_on(job, 1.0)
	c.on_stretcher = st
	c.evac_job = null
	c.being_healed = true
	if job.a != null and _brain_ok(job.a) and job.a.body.drag_target == c:
		job.a.body.release_hands()
	patients.append({"kind": int(c.cls.kind), "t": HEAL_TIME / clock(), "casualty": c, 
		"stretcher": st, "bed": bed})
	admitted += 1
	job.casualty = null
	job.stretcher = null
	for m in [job.a, job.b]:
		if m != null and _brain_ok(m):
			m.body.clear_carry_gait()
			m.body.load_target = null
	_end(job)





func _discharge_post(pt: Dictionary) -> void :
	var c = pt.get("casualty")
	var st = pt.get("stretcher")
	if c != null and is_instance_valid(c) and not c.retired:
		c.on_stretcher = null
		c.evac_claim = null
		c.being_healed = false
		if not c.dead:
			c.revive()
			c.hp = Soldier.MAX_HP
			c.down_count = 0
			c.clear_hurt_gait()
			discharged += 1
			restored += 1
			if c.brain != null and is_instance_valid(c.brain):
				healed.append(c.brain)
	if st != null and is_instance_valid(st):
		st.casualty = null
		st.holder_a = null
		st.holder_b = null
		st.fold = 0.0
		st.back_mix = 1.0
		st.lay(_rack_xf(int(pt.get("bed", 0))))
		rack.append(st)


func _tick_patients(delta: float) -> void :
	for p in patients.duplicate():
		p.t -= delta
		if post:
			var c = p.get("casualty")
			if c == null or not is_instance_valid(c) or c.retired or c.dead or p.t <= 0.0:
				patients.erase(p)
				_discharge_post(p)
			continue
		if p.t <= 0.0:
			patients.erase(p)
			_discharge(int(p.kind), p.get("home"))














static var rejoin_on: bool = not UserArgs.args.has("--oldtentrejoin")

static var rejoined: = 0



func _home_squad(c) -> Variant:
	if not rejoin_on or c == null or c.brain == null or not is_instance_valid(c.brain):
		return null
	var sq = c.brain.squad
	if sq == null or not is_instance_valid(sq) or not sq.formed:
		return null
	if game == null or not game.has_method("human_team") or not game.human_team(int(sq.team)):
		return null
	return sq


func _discharge(kind: int, home = null) -> void :
	if not game.has_method("_spawn_rts_man"):
		return
	var door: Vector3 = facility.door_point()
	var inside: = door + Vector3(0.0, 0.0, -1.4)
	if kind == SoldierClass.Kind.MEDEVAC:
		if facility.medic_count() < Facility.MEDICS_PER_TENT\
		and game.has_method("spawn_medevac"):
			var back: SoldierBrain = game.spawn_medevac(facility, inside)
			if back != null:
				discharged += 1
				restored += 1
				healed.append(back)
				back.body.global_position = Vector3(inside.x, door.y, inside.z)
				back.body.reset_physics_interpolation()
				_ghost(back.body, door + Vector3(0.0, 0.0, 1.3), 1.2)
				return
		kind = SoldierClass.Kind.RIFLEMAN
	var brain: SoldierBrain = game._spawn_rts_man(team, inside, kind)
	if brain == null:
		return
	discharged += 1
	healed.append(brain)
	var s: = brain.body

	if s.carried_crate != null:
		game.crates.erase(s.carried_crate)
		s.carried_crate.queue_free()
		s.carried_crate = null
	s.global_position = Vector3(inside.x, door.y, inside.z)
	s.reset_physics_interpolation()
	brain.lend_body()
	var w: = Walker.new()
	if full_restore_on:

		s.hp = Soldier.MAX_HP
		s.down_count = 0
		s.heal_wound_limp()
		s.clear_hurt_gait()
		w.whole = true
	else:
		s.hp = Soldier.MAX_HP * DISCHARGE_HP
		s.set_hurt_gait()



		s.start_wound_limp(INF)
	w.brain = brain
	w.home = home
	s.evac_job = w
	_ghost(s, door + Vector3(0.0, 0.0, MedicTentVisual.AWN_D + 0.8), 1.0)
	walkers.append(w)


func _tick_walkers(delta: float) -> void :
	for w in walkers.duplicate():
		var m: SoldierBrain = w.brain
		if not _brain_ok(m) or m.body.dead or m.body.downed:

			if _brain_ok(m):
				m.body.evac_job = null
				m.body.end_wound_limp()
				m.suspended = false
			walkers.erase(w)
			continue
		var s: = m.body
		w.t += delta
		match w.phase:
			0:
				if s.ghost_at.x == INF:

					if w.whole:
						_restore(w)
						walkers.erase(w)
						continue
					w.phase = 1
					w.t = 0.0
			1:
				if w.fob == null or not is_instance_valid(w.fob) or w.fob.hp <= 0.0:
					w.fob = _nearest_fob(s.global_position)
					w.at = w.fob.approach_point(s.global_position) if w.fob != null\
					else facility.spawn_point()
				if _flat_dist(s.global_position, w.at) < 1.2 or w.t > 240.0:
					_stop(s)
					w.phase = 2
					w.t = 0.0
				else:
					_route(m, s, w.at, LIMP_SPEED, delta, w.routes, 0.8)
			2:
				_stop(s)
				s.set_stance(0.35)
				if w.t >= RESTORE_TIME / clock():
					_restore(w)
					walkers.erase(w)



func _restore(w: Walker) -> void :
	var m: = w.brain
	var s: = m.body
	s.hp = Soldier.MAX_HP
	s.down_count = 0

	s.heal_wound_limp()
	s.clear_hurt_gait()
	s.set_stance(0.0)
	s.evac_job = null
	m.take_body_back()
	restored += 1

	var home = w.home
	if rejoin_on and home != null and is_instance_valid(home) and home.formed and int(home.team) == team\
	and m.squad != home and not home.alive().is_empty() and home.alive().size() < SquadBook.CAP:
		SquadBook.join(game, home, [m])
		if m.squad == home:
			rejoined += 1












static var full_restore_on: bool = not UserArgs.args.has("--oldtentheal")

const MEND_RANGE: = 12.0
const MEND_TIME: = 6.0

static var mended: = 0

var _mending: = {}



static func _hurt(s: Soldier) -> bool:
	return s.hp < Soldier.MAX_HP - 0.01 or s.limp_w > 0.0 or s.hit_limp > 0.0 or s._limp_hold > 0.0\
	or (s._hurt_gait and not s._hurt_clear_due) or s._hurt_gait_due




func _mend(s: Soldier) -> void :
	make_whole(s)
	mended += 1
	restored += 1




static func make_whole(s: Soldier) -> void :
	s.hp = Soldier.MAX_HP
	s.down_count = 0
	s.heal_wound_limp()
	s._hurt_gait_due = false
	if s.is_moving():
		s._hurt_clear_due = true
	else:
		s.clear_hurt_gait()




func _mend_walk_ins(dt: float) -> void :
	if post or not facility.has_method("supplied") or not facility.supplied():
		if not _mending.is_empty():
			_mending.clear()
		return
	var at: Vector3 = facility.global_position
	var seen: = {}
	for o in game.near(at, MEND_RANGE + 2.0):
		if not is_instance_valid(o) or not (o is Soldier):
			continue
		var s: Soldier = o
		if s.team != team or s.dead or s.downed or s.retired or s.surrendered or s.below\
		or s.carrier != null or s.on_stretcher != null or s.being_dragged or s.being_healed\
		or s.evac_job != null or s.evac_claim != null or s.stretcher_role != Soldier.StretcherRole.NONE\
		or s.rescue_holder != null:
			continue
		var b: SoldierBrain = s.brain
		if b == null or not is_instance_valid(b) or b.suspended or facility.medics.has(b):
			continue
		if _flat_dist(s.global_position, at) > MEND_RANGE or not _hurt(s) or s.under_fire():
			continue
		var id: = s.get_instance_id()
		var t: float = float(_mending.get(id, 0.0)) + dt
		if t >= MEND_TIME / clock():
			_mend(s)
			continue
		seen[id] = t
	_mending = seen


func _nearest_fob(from: Vector3) -> Fob:
	var net = game.get("supply")
	if net == null:
		return null
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if net.has_method("is_live") and not net.is_live(f):
			continue
		var d: = _flat_dist(from, f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best


func _door_approach() -> Vector3:
	if post:
		return facility.door_point()
	return facility.door_point() + Vector3(0.0, 0.0, MedicTentVisual.AWN_D + 0.6)






static var no_helpers: = false



func _find_helper(job: Job) -> SoldierBrain:
	if no_helpers:
		return null
	var at: = job.casualty.global_position
	var best: SoldierBrain = null
	var best_d: = HELPER_RANGE
	for o in game.near(at, HELPER_RANGE):
		if not is_instance_valid(o) or o.team != team or o.dead or o.downed\
		or o.surrendered or o.retired:
			continue
		var b: SoldierBrain = o.brain
		if b == null or not is_instance_valid(b) or b.suspended or o.evac_job != null:
			continue
		if o.carrier != null or o.in_melee or o.guarding != null\
		or o.mortar_team != null or o.drone_op != null:
			continue
		var k: int = o.cls.kind
		if k == SoldierClass.Kind.MEDEVAC or k == SoldierClass.Kind.MORTAR\
		or k == SoldierClass.Kind.MORTAR_AMMO or k == SoldierClass.Kind.DRONE\
		or k == SoldierClass.Kind.ATGM or k == SoldierClass.Kind.ATGM_AMMO\
		or SoldierClass.is_recon(k):
			continue
		if o.suppression > 0.35 or o.drag_target != null or o.heal_target != null:
			continue
		var st: int = b.state
		if st == SoldierBrain.State.RESCUE_GO or st == SoldierBrain.State.RESCUE_DRAG\
		or st == SoldierBrain.State.RESCUE_HEAL or st == SoldierBrain.State.ESCORT:
			continue




		if b.has_order() and not b.rescue_in_range(at):
			continue
		var d: = _flat_dist(o.global_position, at)
		if d < best_d:
			best_d = d
			best = b
	return best


func _lend_helper(job: Job, helper: SoldierBrain) -> void :
	helper.lend_body()
	helper.body.evac_job = job
	job.b = helper
	job.b_helper = true

	job.a.body.signal_to(SoldierPose.Sign.MOVE_UP, helper.body.global_position, true)


func _release_man(m: SoldierBrain, helper: bool) -> void :
	if not _brain_ok(m):
		return
	var s: = m.body
	if s.evac_job != null and not (s.evac_job is Walker):
		s.evac_job = null
	s.stretcher = null
	s.stretcher_role = Soldier.StretcherRole.NONE
	s.load_target = null
	s.ghost_at = Vector3.INF
	s.clear_carry_gait()
	if s.drag_target != null:
		s.release_hands()
	if not s.dead and not s.downed:
		s.end_station()
		s.halt()
		s.set_stance(0.0)
	if helper:
		if not s.dead and not s.downed:
			m.take_body_back()
		else:
			m.suspended = false


func _end(job: Job) -> void :
	_release_man(job.a, false)
	_release_man(job.b, job.b_helper)
	_let_go(job)
	var st: = job.stretcher
	if st != null and is_instance_valid(st):
		if st.casualty != null:
			st.casualty = null
		if job.phase == Phase.RACK or job.phase == Phase.EXIT or job.phase == Phase.PICKUP:
			_rack_stretcher(st)
		else:
			litter.append({"s": st, "t": LITTER_TIME})
	job.stretcher = null
	jobs.erase(job)




func _let_go(job: Job) -> void :
	var c: = job.casualty
	if c != null and is_instance_valid(c) and not c.retired:
		c.evac_claim = null
		c.evac_job = null
		c.on_stretcher = null
		if c.downed and not c.dead:
			c.being_dragged = false
			c._fall.position.y = Soldier.DOWN_LIFT
		if job.a != null and _brain_ok(job.a) and c.rescue_holder == job.a.body:
			c.rescue_holder = null
		elif c.rescue_holder != null and not is_instance_valid(c.rescue_holder):
			c.rescue_holder = null
	if job.stretcher != null and is_instance_valid(job.stretcher)\
	and job.stretcher.casualty == c:
		job.stretcher.casualty = null





func _give_up(job: Job, refuse: = REFUSE_T) -> void :
	given_up += 1
	var c: = job.casualty
	if c != null and is_instance_valid(c):
		_refused[c.get_instance_id()] = _now + refuse
	var st: = job.stretcher
	if job.phase == Phase.OUTBOUND and job.a != null and st != null and is_instance_valid(st)\
	and st.mode == Stretcher.Mode.SIDE and rack.size() < _rack_size():
		_let_go(job)
		job.casualty = null
		if job.b != null:
			_release_man(job.b, job.b_helper)
			job.b = null
			job.b_helper = false
		_go(job, Phase.RACK)
		return
	_end(job)


func _new_stretcher() -> Stretcher:
	var st: = Stretcher.new()
	st.team = team
	game.add_child(st)
	if "stretchers" in game:
		game.stretchers.append(st)
	return st


func _take_stretcher() -> Stretcher:
	while not rack.is_empty():
		var st = rack.pop_back()
		if is_instance_valid(st):
			return st
	return _new_stretcher()


func _rack_stretcher(st: Stretcher) -> void :
	st.holder_a = null
	st.holder_b = null
	st.casualty = null
	st.fold = 0.0
	st.back_mix = 1.0
	if rack.size() >= _rack_size():
		_free_stretcher(st)
		return
	st.lay(_rack_xf(int(st.get_meta("bed", rack.size())) if post else rack.size()))
	rack.append(st)



func _rack_xf(i: int) -> Transform3D:
	if post:
		return facility.bed_xf(i)
	var p: Vector3 = facility.door_point() + Vector3( - (MedicTentVisual.AWN_W * 0.5 + 0.75)
		- float(i) * 0.66, 0.0, 1.25)
	return Transform3D(Basis.IDENTITY, p)


func _tick_litter(delta: float) -> void :
	for l in litter.duplicate():
		l.t -= delta
		var st = l.s
		if not is_instance_valid(st):
			litter.erase(l)
			continue
		if l.t <= 0.0 and st.casualty == null:
			litter.erase(l)
			_free_stretcher(st)







func _hand_section_back() -> void :
	if _squad == null or not is_instance_valid(_squad):
		return

	if UserArgs.args.has("--nohandback"):
		return
	var live: Array = []
	for m in facility.medics:
		if _brain_ok(m) and not m.body.dead and m.squad == _squad:
			live.append(m)
	if live.is_empty() or game == null or not ("squads" in game):
		return
	var sq: = _squad
	_squad = null
	sq.medical = false
	sq.leader = live[0]
	var at: Vector3 = live[0].body.global_position
	sq.objective = game.default_objective(team, at)\
	if game.has_method("default_objective") else at
	sq.reparent(game)
	sq.name = "%s_Squad%d" % [Game.TEAM_NAME[team], game.squads.size()]
	if not game.squads.has(sq):
		game.squads.append(sq)


func _free_stretcher(st: Stretcher) -> void :
	if "stretchers" in game:
		game.stretchers.erase(st)
	st.queue_free()





func shutdown() -> void :
	for job in jobs.duplicate():
		_end(job)
	patients.clear()
	for w in walkers:
		if _brain_ok(w.brain):
			_restore(w)
	walkers.clear()
	for m in facility.medics:
		if _brain_ok(m) and not m.body.dead:
			m.body.evac_job = null
			m.suspended = false
	_hand_section_back()
	for st in rack + litter.map( func(l): return l.s):
		if is_instance_valid(st):
			_free_stretcher(st)
	rack.clear()
	litter.clear()


func _route(m: SoldierBrain, s: Soldier, to: Vector3, mps: float, delta: float, 
		routes: = {}, arrive: = 0.35) -> void :
	if _flat_dist(s.global_position, to) <= arrive:
		_stop(s)
		return
	var key: = s.get_instance_id()
	var r: Dictionary = routes.get(key, {})
	routes[key] = r
	var want: = mps / maxf(s.cls.move_scale * (1.0 - s.crouch_amount * 0.55), 0.2)
	r.t = float(r.get("t", 0.0)) - delta
	var goal: Vector3 = r.get("goal", Vector3.INF)


	if s.below != TunnelNet.under_deck(to):
		if goal.x == INF or goal.distance_to(to) > 0.6 or r.t <= 0.0 or not s.is_moving():
			if s.traversing_ladder():
				return
			m.errand_path(to, want)
			r.goal = to
			r.t = 2.5
		return
	if goal.x < INF and goal.distance_to(to) < 0.6 and s.is_moving() and r.t > 0.0:
		s.move_speed = want
		return
	if r.t > 0.0 and goal.x < INF and goal.distance_to(to) < 0.6:
		return
	var map = game.get("map")

	if s.below and game.get("tunnels") != null and game.tunnels.tmap != null:
		map = game.tunnels.tmap
	var path: = PackedVector3Array()
	if map != null:
		map.apply_weights(team)
		path = map.find_path(s.global_position, to)
		if path.is_empty():
			var deferred: = int(r.get("deferred", 0)) + 1
			r.deferred = deferred
			if map.last_path_deferred and deferred < 3:
				r.t = 0.25
				return
			path = PackedVector3Array([to])
	else:
		path.append(to)
	r.deferred = 0
	s.follow(path, want)
	r.goal = to
	r.t = 1.5


func _ghost(s: Soldier, to: Vector3, speed: float) -> void :
	s.halt()
	s.ghost_speed = speed


	s.ghost_at = Vector3(to.x, facility.door_point().y, to.z)


func _stop(s: Soldier) -> void :
	if s.is_moving():
		s.halt()


func _trail_push(job: Job, p: Vector3) -> void :


	if job.trail.is_empty() or _flat_dist(job.trail[job.trail.size() - 1], p) > 0.25:
		job.trail.append(p)
		if job.trail.size() > 48:
			job.trail = job.trail.slice(job.trail.size() - 32)



func _trail_back(job: Job, from: Vector3, dist: float) -> Vector3:
	var left: = dist
	var here: = from
	for i in range(job.trail.size() - 1, -1, -1):
		var p: Vector3 = job.trail[i]
		var seg: = _flat_dist(here, p)
		if seg >= left and seg > 0.0001:
			return here.lerp(p, left / seg)
		left -= seg
		here = p
	if job.trail.size() >= 2:
		var tail: = job.trail[0] - job.trail[1]
		tail.y = 0.0
		if tail.length_squared() > 0.0001:
			return here + tail.normalized() * left
	return here








func _trail_follow(job: Job, from: Vector3, mark: Vector3, ahead: float) -> Vector3:
	var tr: = job.trail
	var n: = tr.size()
	if n < 2:
		return mark

	var back: = 0.0
	var best_back: = Stretcher.PAIR_GAP
	var best_d: = INF
	var i: = n - 1
	while i > 0 and back < TRAIL_LOOK:
		var p1: = tr[i]
		var p0: = tr[i - 1]
		var seg: = Vector2(p0.x - p1.x, p0.z - p1.z)
		var len2: = seg.length_squared()
		var t: = 0.0
		if len2 > 1e-06:
			t = clampf(Vector2(from.x - p1.x, from.z - p1.z).dot(seg) / len2, 0.0, 1.0)
		var seg_len: = sqrt(len2)
		var qx: = p1.x + seg.x * t
		var qz: = p1.z + seg.y * t
		var d: = (qx - from.x) * (qx - from.x) + (qz - from.z) * (qz - from.z)
		if d < best_d:
			best_d = d
			best_back = back + t * seg_len
		back += seg_len
		i -= 1

	if best_back - ahead <= Stretcher.PAIR_GAP:
		return mark
	var want: = best_back - ahead

	back = 0.0
	i = n - 1
	while i > 0:
		var p1: = tr[i]
		var p0: = tr[i - 1]
		var seg_len: = Vector2(p0.x - p1.x, p0.z - p1.z).length()
		if back + seg_len >= want and seg_len > 1e-06:
			return p1.lerp(p0, (want - back) / seg_len)
		back += seg_len
		i -= 1
	return mark


func _body_centre(c: Soldier) -> Vector3:
	var p: = c.wound_point() if c.has_method("wound_point") else c.global_position
	return Vector3(p.x, c.global_position.y, p.z)


func _standing(m: SoldierBrain) -> bool:
	return _brain_ok(m) and not m.body.dead and not m.body.downed\
	and not m.body.surrendered


static func _brain_ok(m) -> bool:
	return m != null and is_instance_valid(m) and m.body != null\
	and is_instance_valid(m.body) and not m.body.retired


static func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()



func summary() -> String:
	var busy: = 0
	for m in facility.medics:
		if _brain_ok(m) and m.body.evac_job != null:
			busy += 1
	return "%d/%d jobs=%d in=%d out=%d fit=%d" % [busy, facility.medic_count(), 
		jobs.size(), patients.size(), discharged, restored]
