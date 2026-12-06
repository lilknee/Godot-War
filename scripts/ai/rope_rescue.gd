class_name RopeRescue
extends RefCounted


























































const ROPE_TAKE: = preload("res://scripts/units/rope_take.gd")
const ROPE_BODY: = preload("res://scripts/units/rope_body.gd")

static var enabled: = not UserArgs.args.has("--norope")
static var all: = UserArgs.args.has("--ropetest") or UserArgs.args.has("--ropetest=all")
static var log_on: = UserArgs.args.has("--ropelog")







static var end_fix: = not UserArgs.args.has("--oldropeend")



















static var haul_on: = not UserArgs.args.has("--oldropehaul")
static var grab_on: = not UserArgs.args.has("--oldropegrab")
static var when_on: = not UserArgs.args.has("--oldropewhen")






















static var who_on: = not UserArgs.args.has("--oldropewho")
static var lost_on: = not UserArgs.args.has("--oldropelost")
static var nerve_on: = not UserArgs.args.has("--oldropenerve")
static var post_on: = not UserArgs.args.has("--oldropepost")
static var prone_on: = not UserArgs.args.has("--oldropeprone")
const NERVE: = 0.4


const GO_STALL: = 5.0
const GO_MAX: = 30.0
const GO_GAIN: = 0.3


const OTHER_COST: = 3.0

const LOST_MS: = 4000


const SHUN_MS: = 20000

static var _shun: = {}


const HAUL_GAIN: = 1.45

const HAUL_EASE: = 0.45

const ONTO_LEN: = 1.5

const SLACK_FLOW: = 0.35

const DOWN_IN: = 0.6

const LIP_IN: = 2.8

const APART: = 2.0

const HEAD_AWAY: = -0.2



const FLOOR_A: = 0.75
const PAST_EDGE: = 0.45
const FLOOR_WAIT: = 1.5



const INTO_ROOM: = 1.3




const THROW_MAX: = 24.0
const THROW_MIN: = 4.0


const MAN_RANGE: = 15.0

const POSTS_MAX: = 56



const COVER_SOLID: = 40.0
const COVER_SMOKE: = 0.0


const SMOKE_BACK: = 8.0

const NEAR: = 8.0
const NEAR_COST: = 1.5

const WALK_COST: = 0.3








const POST_DIST_COST: = 0.6


const STOOD_CHEST: = 1.3

const OVERSHOOT: = 1.15


const ERR_ACROSS: = 0.55
const ERR_SHORT: = 0.85
const ERR_LONG: = 0.35


const GRAB_REACH: = 1.0
const CRAWL_REACH: = 2.4

const THROWS: = 2

const HELP_GAP: = 0.95
const HELP_MAX: = 3

const HELP_RANGE: = 16.0

static var help_max: = HELP_MAX


const ARM: = 0.5

const ARRIVE: = 1.6


const STALL_T: = 3.0


const SLIDE_TURNS: Array[float] = [0.6, -0.6, 1.1, -1.1]

const SLIDE_ACROSS: Array[float] = [0.2, -0.2, 0.4, -0.4]

const REPLANS: = 2


const IN_AFTER: = 1.5
const IN_CHEST: = 0.25

const JOB_MAX: = 80.0


const WAIT_MAX: = 10.0

const SHAKEN: = 0.46

const SLACK: = 0.7


const FLIGHT_PER_M: = 0.05
const FLIGHT: = Vector2(0.55, 1.6)
const ARC: = 0.2

const THROWS_FAR: = 3

enum Stage{GO, THROW, FLIGHT, GRAB, TURN, PULL, DONE, FAIL}
const STAGE_NAME: = ["GO", "THROW", "FLIGHT", "GRAB", "TURN", "PULL", "DONE", "FAIL"]


class Job extends RefCounted:
	var squad: Squad = null

	var c = null
	var lead = null
	var helpers: Array = []
	var post: = Vector3.INF

	var u: = Vector3.FORWARD
	var face: = Vector3.RIGHT
	var side: = 1.0
	var stage: = Stage.GO
	var stage_t: = 0.0
	var clock: = 0.0
	var throws: = 0
	var aim: = Vector3.INF

	var armed: = false
	var released_at: = -1.0
	var flight: = 1.0
	var grab_at: = Vector3.INF
	var crawl_t: = -1.0
	var live: = 0.0

	var pull_from: = Vector3.INF
	var stall: = 0.0

	var held: = ""
	var smoke_at: = - INF
	var danger: = Vector3.INF
	var why: = ""

	var pace: = 0.0
	var slack: = 0.0
	var off: = INF

	var floor_a: = 0.0
	var at_floor: = 0.0
	var into: = false

	var saw_hidden: = false

	var seen_ms: = 0
	var helper_seen: = {}

	var go_best: = INF
	var go_best_t: = 0.0

	func pullers() -> Array:
		var out: = []
		if _ok(lead):
			out.append(lead)
		for h in helpers:
			if _ok(h):
				out.append(h)
		return out

	static func _ok(b) -> bool:
		return b != null and is_instance_valid(b) and is_instance_valid(b.body)\
		and not b.body.dead and not b.body.downed


static var _jobs: Array = []
static var _of: = {}

static var _replans: = {}

static var _next_plan: = {}
const PLAN_EVERY_MS: = 700


static var wanted_n: = 0
static var started: = 0
static var thrown: = 0
static var grabbed: = 0
static var crawled: = 0
static var missed: = 0
static var pulled_in: = 0
static var failed: = 0
static var joined: = 0
static var metres: = 0.0

static var from_other: = 0


static func line() -> String:
	return "[rope] wanted %d  jobs %d (%d by another section)  thrown %d  grabbed %d (crawled %d)  missed %d  in %d  failed %d  joined %d  hauled %.1f m" % [
		wanted_n, started, from_other, thrown, grabbed, crawled, missed, pulled_in, failed, joined, metres]


static func _say(j: Job, what: String) -> void :
	if log_on:
		var who: = String(j.lead.body.name) if Job._ok(j.lead) else "-"
		var cas: = String(j.c.body.name) if j.c != null and is_instance_valid(j.c) else "-"
		print("[ropelog] %.1f %s -> %s  %s  %s" % [j.clock, who, cas, STAGE_NAME[j.stage], what])



static func job_of(b):
	var j = _of.get(b)
	if j != null and _jobs.has(j):
		return j
	if j != null:
		_of.erase(b)
	return null



static func roped(cb) -> bool:
	for j in _jobs:


		if j.c == cb and j.stage <= Stage.DONE:
			return true
	return false






static func rescuer_hit(sq: Squad, cb, rb) -> void :
	if not enabled or not ROPE_TAKE.ready() or sq == null:
		return
	var now: = SimClock.ms()
	if cb != null and is_instance_valid(cb) and cb.body.downed and not cb.body.dead:
		if not sq.rope_wanted.has(cb):
			wanted_n += 1
		sq.rope_wanted[cb] = now

	if rb != null and is_instance_valid(rb) and rb.body.downed and not rb.body.dead\
	and cb != null and is_instance_valid(cb)\
	and rb.body.global_position.distance_to(cb.body.global_position) < 12.0:
		var rsq: Squad = rb.squad
		if rsq != null:
			if not rsq.rope_wanted.has(rb):
				wanted_n += 1
			rsq.rope_wanted[rb] = now



static func _beside_a_rope(m) -> bool:
	var at: Vector3 = m.body.global_position
	for j in _jobs:
		if j.c == m or j.c == null or not is_instance_valid(j.c) or j.stage >= Stage.DONE:
			continue
		var o: Vector3 = j.c.body.global_position
		if Vector2(o.x - at.x, o.z - at.z).length() < APART:
			return true
	return false




static func holds(sq: Squad, m) -> bool:
	if not enabled or sq == null:
		return false
	if all and not sq.rope_wanted.has(m) and m.body.downed and not m.body.dead:
		sq.rope_wanted[m] = SimClock.ms()
		wanted_n += 1
	if not sq.rope_wanted.has(m):
		return false

	if roped(m) or (when_on and _beside_a_rope(m)):
		sq.rope_wanted[m] = SimClock.ms()
		return true

	if SimClock.ms() - int(sq.rope_wanted[m]) > int(WAIT_MAX * 1000.0) and not all:
		sq.rope_wanted.erase(m)
		return false
	return true




static func assign(sq: Squad) -> void :
	if not enabled:
		return
	_prune()





	if end_fix and not _jobs.is_empty():
		for j in _jobs.duplicate():
			if j.squad == sq and not Job._ok(j.lead):
				_end(j, Stage.DONE if j.stage == Stage.DONE else Stage.FAIL, "the thrower is down")




	if lost_on and not _jobs.is_empty():
		var now_ms: = SimClock.ms()
		for j in _jobs.duplicate():
			if j.squad != sq or not Job._ok(j.lead) or j.stage > Stage.DONE:
				continue
			for h in j.helpers.duplicate():
				if now_ms - int(j.helper_seen.get(h, now_ms)) > LOST_MS:
					_say(j, "%s is not on the line: off it" % (String(h.body.name) if Job._ok(h) else "-"))
					_drop_helper(j, h)
			if now_ms - j.seen_ms > LOST_MS:
				var cb = j.c
				var was_in: bool = j.stage == Stage.DONE
				_shun[j.lead] = now_ms + SHUN_MS
				_end(j, Stage.DONE if was_in else Stage.FAIL, "the thrower is not on it")
				if not was_in and cb != null and is_instance_valid(cb) and cb.body.downed and not cb.body.dead:
					sq.rope_wanted[cb] = now_ms


	var crossing: bool = sq.cross_busy()
	for m in sq.rope_wanted.keys():
		if not is_instance_valid(m) or m.body.dead or not m.body.downed:
			sq.rope_wanted.erase(m)
			continue
		if roped(m) or crossing:
			continue



		if when_on and _beside_a_rope(m):
			continue


		if not m.body.rescue_ready():
			continue

		var due: = int(_next_plan.get(m, 0))
		if SimClock.ms() < due:
			continue
		_next_plan[m] = SimClock.ms() + PLAN_EVERY_MS


		if m.body.being_healed or m.body.evac_job != null\
		or (m.body.being_dragged and m.body.rope_by == null):
			continue


		if Squad.rescue_smoke_on and not sq.rescue_smoke_pending(m) and sq._rescue_exposed(m):
			sq.call_rescue_smoke(m, null, false)
		var plan: = plan_for(sq, m)
		if plan.is_empty():
			continue
		_start(sq, m, plan)
	for j in _jobs.duplicate():
		if j.squad == sq:
			_man_the_line(j)



static func _prune() -> void :
	for j in _jobs.duplicate():
		if not is_instance_valid(j.squad) or j.c == null or not is_instance_valid(j.c)\
		or j.lead == null or not is_instance_valid(j.lead):
			_jobs.erase(j)
			for b in [j.lead] + j.helpers:
				_of.erase(b)
	if _next_plan.size() > 64:
		for k in _next_plan.keys():
			if not is_instance_valid(k):
				_next_plan.erase(k)
	if _replans.size() > 64:
		for k in _replans.keys():
			if not is_instance_valid(k):
				_replans.erase(k)
	if _shun.size() > 32:
		var now_ms: = SimClock.ms()
		for k in _shun.keys():
			if not is_instance_valid(k) or now_ms >= int(_shun[k]):
				_shun.erase(k)


static func _start(sq: Squad, m, plan: Dictionary) -> void :
	var j: = Job.new()
	j.squad = sq
	j.c = m
	j.lead = plan.man
	j.post = plan.post
	j.u = plan.u
	j.side = plan.side
	j.face = plan.face
	j.danger = plan.danger
	j.seen_ms = SimClock.ms()
	_jobs.append(j)
	_of[j.lead] = j
	started += 1
	if j.lead.squad != sq:
		from_other += 1

	if prone_on and j.lead.body.is_prone():
		j.lead.body.get_up_from_prone(0.8, true)

	m.body.rope_by = j.lead.body
	_talk(j, &"rope_call", j.lead)
	_say(j, "post %s, %.1f m to him" % [str(j.post), j.post.distance_to(m.body.global_position)])




static func plan_for(sq: Squad, m) -> Dictionary:
	var c: Soldier = m.body
	var cp: = c.global_position
	var danger: Vector3 = sq._rescue_danger(m, true)
	var busy: = {}
	for k in sq.rescuer:
		busy[sq.rescuer[k]] = true
	for e in sq.escort:
		busy[e] = true
	var able: Array = []
	for h in sq.alive():
		if h == m or not _free(h, busy) or not h.rescue_in_range(cp):
			continue


		if Squad.storey_rescue_on and sq._stair_apart(h, m):
			continue
		var hp: Vector3 = h.body.global_position
		if Vector2(hp.x - cp.x, hp.z - cp.z).length() > THROW_MAX + MAN_RANGE:
			continue
		able.append(h)




	if who_on and m.game != null and m.game.has_method("near"):
		var busy_of: = {}
		for o in m.game.near(cp, THROW_MAX + MAN_RANGE):
			var s: = o as Soldier
			if s == null or s.team != c.team or s.dead or s.downed:
				continue
			var h = s.brain
			if h == null or h.squad == sq or h.squad == null or not is_instance_valid(h.squad) or h.net_stub:
				continue
			if h.order_posted and h.has_order():
				continue
			var hsq: Squad = h.squad
			if not busy_of.has(hsq):
				busy_of[hsq] = _busy_of(hsq)
			if not _free(h, busy_of[hsq]) or not h.rescue_in_range(cp):
				continue
			if Squad.storey_rescue_on and hsq._stair_apart(h, m):
				continue
			if hsq.alive().size() < 3:
				continue
			able.append(h)
	if able.is_empty():
		return {}
	var space: PhysicsDirectSpaceState3D = null
	if c.get_world_3d() != null:
		space = c.get_world_3d().direct_space_state



	var cand: Array = []
	var slot: = {}

	var own: = {}
	for h in able:
		cand.append(h.body.global_position)
		own[cand.size() - 1] = h
		if h.cp != null and h.cp.is_valid() and not h.cp.upper and not h.cp.window\
		and h.cp.carrier == null:
			cand.append(h.cp.position)
			slot[cand.size() - 1] = true
			own[cand.size() - 1] = h
	if m.cover != null:
		var pts: Array = m.cover.near(cp, THROW_MAX, c.team)
		pts.sort_custom( func(x, y): return x.position.distance_squared_to(cp)\
		< y.position.distance_squared_to(cp))
		for p in pts:
			if cand.size() >= POSTS_MAX:
				break

			if p.upper or p.window or p.carrier != null or p.reserved_by != null:
				continue
			cand.append(p.position)
			slot[cand.size() - 1] = true
	var best: = {}
	var best_s: = - INF
	for i in cand.size():
		var post: Vector3 = cand[i]
		var ps: = _post_score(post, c, danger, space, m.map, m.game, slot.has(i))
		if ps == - INF:
			continue
		for h in able:

			if post_on and own.has(i) and own[i] != h:
				continue
			var hp: Vector3 = h.body.global_position
			var walk: = Vector2(post.x - hp.x, post.z - hp.z).length()
			if walk > MAN_RANGE:
				continue
			var s: = ps - walk * WALK_COST

			if h.body.cls != null and h.body.cls.kind == SoldierClass.Kind.LMG:
				s -= 4.0

			if h.squad != sq:
				s -= OTHER_COST
			if s > best_s:
				best_s = s
				best = {"man": h, "post": post, "score": s}
	if best.is_empty():
		return {}
	var post: Vector3 = best.post
	var u: = Vector3(cp.x - post.x, 0.0, cp.z - post.z).normalized()


	var face: = Vector3.UP.cross(u)
	var side: = 1.0
	if danger != Vector3.INF and face.dot(danger - post) > 0.0:
		face = - face
		side = -1.0
	best["u"] = u
	best["face"] = face
	best["side"] = side
	best["danger"] = danger
	return best



static func _busy_of(q: Squad) -> Dictionary:
	var busy: = {}
	for k in q.rescuer:
		busy[q.rescuer[k]] = true
	for e in q.escort:
		busy[e] = true
	return busy


static func _free(h, busy: Dictionary) -> bool:
	if h == null or not is_instance_valid(h) or busy.has(h):
		return false
	var b: Soldier = h.body
	if b.dead or b.downed or b.carrier != null or b.in_melee or b.guarding != null\
	or b.surrendered or b.blast_helpless() or b.drowning():
		return false

	if b.is_prone() and not (prone_on and b.prone_settled()):
		return false
	if h.suspended or b.evac_job != null or b.drone_op != null or b.stretcher != null\
	or b.on_stretcher != null or b.ladder != Soldier.Ladder.NONE:
		return false
	if b.suppression > SHAKEN:
		return false

	if lost_on and not _shun.is_empty() and SimClock.ms() < int(_shun.get(h, 0)):
		return false
	if job_of(h) != null or h.squad == null or h.squad.my_casualty(h) != null\
	or h.squad.my_escort_of(h) != null:
		return false
	if b.hand_up_to != null or b.rope_to != null:
		return false
	return true










static func _post_score(post: Vector3, c: Soldier, danger: Vector3, 
		space: PhysicsDirectSpaceState3D, map: TacticalMap, game, is_slot: bool) -> float:
	var cp: = c.global_position
	var d: = Vector2(cp.x - post.x, cp.z - post.z).length()
	if d < THROW_MIN or d > THROW_MAX:
		return - INF
	var runs: TrenchRuns = null
	if game != null and game.get("trench") != null and game.trench.runs != null:
		runs = game.trench.runs
	var trenched: = runs != null and post.y < cp.y - 0.6 and runs.sdf(post.x, post.z) < -0.2
	if not trenched and absf(post.y - cp.y) > 0.6:
		return - INF
	if map != null and map.covers(post) and map.is_solid_world(post):
		return - INF
	var u: = Vector3(cp.x - post.x, 0.0, cp.z - post.z) / maxf(d, 0.01)
	if trenched:
		if not _line_to_trench(cp, post, map, runs):
			return - INF
	elif map != null:
		if not map.walk_clear(cp, post):
			return - INF
		var step: = post + u * 0.85
		if map.covers(step) and map.is_solid_world(step):
			return - INF
	var s: = 0.0
	if trenched:
		s += COVER_SOLID
	elif danger != Vector3.INF:
		var eye: = Vector3(danger.x, maxf(danger.y, cp.y) + 1.4, danger.z)
		var chest: = post + Vector3.UP * STOOD_CHEST
		var hidden: = false
		if space != null:
			var q: = PhysicsRayQueryParameters3D.create(eye, chest, Soldier.LAYER_WORLD)
			q.collide_with_areas = false
			hidden = not space.intersect_ray(q).is_empty()
		if hidden:
			s += COVER_SOLID
		elif d >= SMOKE_BACK and game != null and game.has_method("smoke_blocks")\
		and game.smoke_blocks(eye, chest):
			s += COVER_SMOKE
		else:
			return - INF
	elif is_slot:
		s += COVER_SMOKE
		if map != null:
			s -= map.exposure_at(c.team, post) * 2.0
	else:
		return - INF

	return s - maxf(NEAR - d, 0.0) * NEAR_COST - maxf(d - NEAR, 0.0) * POST_DIST_COST




static func _line_to_trench(cp: Vector3, post: Vector3, map: TacticalMap, runs: TrenchRuns) -> bool:
	var a: = Vector2(cp.x, cp.z)
	var b: = Vector2(post.x, post.z)
	var total: = (b - a).length()
	if total < 0.5:
		return false
	var dir: = (b - a) / total
	var lip: = -1.0
	var t: = 0.0
	while t < total:
		var q: = a + dir * t
		if runs.sdf(q.x, q.y) < 0.0:
			lip = t
			break
		t += 0.2
	if lip < 0.0:
		return false
	if map != null and lip > 0.5:
		var deck: = cp + Vector3(dir.x, 0.0, dir.y) * (lip - 0.3)
		if not map.walk_clear(cp, deck):
			return false
	return runs._clear(a + dir * minf(lip + 0.4, total), b, 0.2)




static func _man_the_line(j: Job) -> void :
	for h in j.helpers.duplicate():
		if not Job._ok(h) or h.suspended:
			_drop_helper(j, h)
	if j.stage < Stage.GRAB or j.stage >= Stage.DONE or not Job._ok(j.lead):
		return
	if j.helpers.size() >= help_max or j.lead.game == null:
		return
	var busy: = {}
	for k in j.squad.rescuer:
		busy[j.squad.rescuer[k]] = true
	for e in j.squad.escort:
		busy[e] = true

	var shooters: = 0
	for a in j.squad.alive():
		if job_of(a) == null and not busy.has(a):
			shooters += 1
	var near_men: Array = j.lead.game.near(j.post, HELP_RANGE)\
	if j.lead.game.has_method("near") else []
	var best = null
	var best_d: = INF
	for o in near_men:
		var s: = o as Soldier
		if s == null or s.team != j.lead.body.team or s.dead or s.downed:
			continue
		var b = s.brain
		if b == null or not _free(b, busy) or b.net_stub:
			continue

		if Squad.storey_rescue_on and b.squad != null and is_instance_valid(b.squad) and j.lead != null\
		and is_instance_valid(j.lead) and b.squad._stair_apart(b, j.lead):
			continue
		if b.squad == j.squad and shooters <= 2:
			continue



		if b.order_posted and b.has_order():
			continue
		if not b.rescue_in_range(j.post):
			continue
		var d: = s.global_position.distance_to(j.post)
		if d < best_d:
			best_d = d
			best = b
	if best == null:
		return
	j.helpers.append(best)
	j.helper_seen[best] = SimClock.ms()
	_of[best] = j
	joined += 1
	if prone_on and best.body.is_prone():
		best.body.get_up_from_prone(0.8, true)
	_talk(j, &"rope_join", best, 0.4)
	_say(j, "%s joins the line (%d on it)" % [String(best.body.name), j.helpers.size() + 1])





static func leave(b, j: Job, why: = "the player sent the thrower elsewhere") -> void :
	if b != j.lead:
		_drop_helper(j, b)
		return
	_end(j, Stage.FAIL, why)
	if j.c != null and is_instance_valid(j.c) and j.c.body.downed and not j.c.body.dead:
		j.squad.rope_wanted[j.c] = SimClock.ms()


static func _drop_helper(j: Job, h) -> void :
	j.helpers.erase(h)
	j.helper_seen.erase(h)
	if _of.get(h) == j:
		_of.erase(h)
	if h != null and is_instance_valid(h) and is_instance_valid(h.body):
		h.body.rope_stop()




static func add_busy(sq: Squad, busy: Dictionary) -> void :
	for j in _jobs:
		for b in j.pullers():
			if j.squad == sq or (who_on and b.squad == sq):
				busy[b] = true







static func add_hauling(sq: Squad, busy: Dictionary) -> void :
	if not end_fix:
		return
	for j in _jobs:
		for b in j.pullers():
			if b.squad == sq:
				busy[b] = true





static func think(b, j: Job) -> void :
	if b != j.lead:
		_think_helper(b, j)
		return
	var c: Soldier = j.c.body if j.c != null and is_instance_valid(j.c) else null
	if c == null or c.dead or not c.downed or j.clock > JOB_MAX:
		_end(j, Stage.FAIL, "casualty gone, up, or out of time")
		return
	if not Job._ok(j.lead):
		_end(j, Stage.FAIL, "the thrower is down")
		return
	match j.stage:
		Stage.GO:
			var at: = j.post
			var here: Vector3 = b.body.global_position
			var dist: = Vector2(here.x - at.x, here.z - at.z).length()
			if dist > 0.5:
				if not b.body.is_moving() or b._repath_t <= 0.0:
					b._repath_t = 0.7
					b._path_to(at, Soldier.RUN_SPEED)

				if post_on:
					if dist < j.go_best - GO_GAIN:
						j.go_best = dist
						j.go_best_t = j.stage_t
					if j.stage_t - j.go_best_t > GO_STALL or j.stage_t > GO_MAX:
						_say(j, "%.1f m short of the post, no nearer for %.1f s" % [dist, j.stage_t - j.go_best_t])
						_end(j, Stage.FAIL, "never reached the post")
				elif j.stage_t > 14.0:
					_end(j, Stage.FAIL, "never reached the post")
				return
			b.body.halt()
			_stage(j, Stage.THROW)
		Stage.TURN:
			pass



static func _think_helper(b, j: Job) -> void :
	if j.stage >= Stage.DONE:
		_drop_helper(j, b)
		return
	var k: = j.helpers.find(b) + 1
	var spot: = help_spot(j, k)
	var here: Vector3 = b.body.global_position
	if Vector2(here.x - spot.x, here.z - spot.z).length() > 0.45:
		if b.body.rope_body != null and b.body.rope_body.hauling():
			b.body.rope_let_go()
		if not b.body.is_moving() or b._repath_t <= 0.0:
			b._repath_t = 0.6
			b._path_to(spot, Soldier.RUN_SPEED)




static func help_spot(j: Job, k: int) -> Vector3:
	var at: = j.post - j.u * (HELP_GAP * float(k))

	var g = j.lead.game if Job._ok(j.lead) else null
	if g != null and g.get("trench") != null and g.trench.runs != null\
	and j.post.y < -0.5 and g.trench.runs.sdf(j.post.x, j.post.z) < 0.0:
		var runs: TrenchRuns = g.trench.runs
		if runs.sdf(at.x, at.z) > -0.25:
			for dir: Vector3 in [j.face, - j.face, - j.u]:
				var q: = j.post + dir * (HELP_GAP * float(k))
				if runs.sdf(q.x, q.z) < -0.25:
					return Vector3(q.x, j.post.y, q.z)
		return Vector3(at.x, j.post.y, at.z)
	var map: TacticalMap = j.lead.map if Job._ok(j.lead) else null
	if map != null and map.covers(at) and map.is_solid_world(at):

		for off: float in [0.45, -0.45]:
			var a2: = at + j.face * off
			if not map.is_solid_world(a2):
				return a2
	return at





static func act(b, j: Job, delta: float) -> void :
	var body: Soldier = b.body
	body.set_lean(Vector3.ZERO, 0.0)
	body.stop_aiming()
	if b != j.lead:

		j.helper_seen[b] = SimClock.ms()
		_act_helper(b, j, delta)
		return
	j.seen_ms = SimClock.ms()
	j.clock += delta
	j.stage_t += delta
	var c: Soldier = j.c.body if j.c != null and is_instance_valid(j.c) else null
	if c == null or c.dead or not c.downed:
		return

	if prone_on and body.is_prone():
		body.get_up_from_prone(0.8, j.stage == Stage.GO)
		return
	match j.stage:
		Stage.GO:
			body.set_stance(0.0)
			if body.is_moving():
				b._act_moving(delta)
			else:
				body.face(j.u)
		Stage.THROW:
			body.halt()
			body.set_stance(0.0)
			body.face(j.u)
			var f: = - body.global_transform.basis.z
			f.y = 0.0
			if not j.armed and body.rope_act == 0 and f.normalized().dot(j.u) > 0.94:
				_throw(j)
			elif j.armed and body.rope_body != null and body.rope_body.released():
				j.armed = false
				j.released_at = j.clock
				_stage(j, Stage.FLIGHT)
				thrown += 1
		Stage.FLIGHT:
			body.halt()
			body.face(j.u)
			if j.clock - j.released_at >= j.flight:
				_landed(j)
		Stage.GRAB:
			body.halt()
			body.face(j.u)
			_act_grab(j, delta)
		Stage.TURN:
			body.halt()
			body.set_stance(0.0)
			body.face(j.face)
			var f: = - body.global_transform.basis.z
			f.y = 0.0


			var turned: bool = f.normalized().dot(j.face) > (0.9 if grab_on else 0.97)
			var free: bool = body.rope_body != null and (body.rope_body.act == ROPE_BODY.Act.NONE if grab_on
				else not body.rope_body.busy())
			if free and turned:
				body.rope_take(c, j.side, ROPE_BODY.rate_for(j.pullers().size()))
				_stage(j, Stage.PULL)
				j.pull_from = c.global_position
				_talk(j, &"rope_pull", j.lead)
				_talk(j, &"rope_cover", _coverer(j), 1.1)

				var g: = body.rope_grip()
				var hd: = c.rope_hands_at()
				j.live = Vector2(hd.x - g.x, hd.z - g.z).length() + SLACK
				j.slack = SLACK_FLOW if grab_on else SLACK
				j.pace = 0.0
				j.off = INF
				j.floor_a = _floor_along(j)
				j.at_floor = 0.0
		Stage.PULL:
			body.halt()
			body.face(j.face)
			if c.transport_pose_ready():
				_haul(j, delta)
			else:
				_held(j, "his body not ready")
		Stage.DONE:
			body.halt()
			if body.rope_body == null or not body.rope_body.busy():
				_hand_over(j)


static func _act_helper(b, j: Job, delta: float) -> void :
	var body: Soldier = b.body

	if prone_on and body.is_prone():
		body.get_up_from_prone(0.8, true)
		return
	body.set_stance(0.0)
	var k: = j.helpers.find(b) + 1
	var spot: = help_spot(j, k)
	var here: = body.global_position
	if Vector2(here.x - spot.x, here.z - spot.z).length() > 0.45:
		if body.is_moving():
			b._act_moving(delta)
		return
	body.halt()
	body.face(j.face)
	if j.stage != Stage.PULL or not Job._ok(j.lead):
		return
	var f: = - body.global_transform.basis.z
	f.y = 0.0
	var on: = body.rope_body != null and body.rope_body.hauling()
	if not on and (body.rope_body == null or not body.rope_body.busy())\
	and f.normalized().dot(j.face) > 0.97:


		var n: = j.pullers().size()
		body.rope_take(j.c.body, j.side, ROPE_BODY.rate_for(n), j.lead.body, 
			float(k) / float(maxi(n, 2)))

		var r: = ROPE_BODY.rate_for(n)
		for p in j.pullers():
			if p.body.rope_body != null:
				p.body.rope_body.rate = r




static func _stage(j: Job, s: int) -> void :
	j.stage = s
	j.stage_t = 0.0
	_say(j, "")



static func _throw(j: Job) -> void :
	var body: Soldier = j.lead.body
	var c: Soldier = j.c.body
	var cp: = c.lying_chest() if c.has_method("lying_chest") else c.global_position
	var to: = Vector3(cp.x - j.post.x, 0.0, cp.z - j.post.z)
	var d: = to.length()
	var u: = to / maxf(d, 0.01)
	var across: = Vector3( - u.z, 0.0, u.x)
	var h: = absi(hash(String(body.name) + ":rope" + str(j.throws)))
	var a: = float(h % 1000) / 1000.0 * 2.0 - 1.0
	var bb: = float((h / 1000) % 1000) / 1000.0



	var scale: = clampf(d / 10.0, 0.5, 1.6) * (1.0 + body.suppression * (NERVE if nerve_on else 1.0))
	var along: = OVERSHOOT + (lerpf( - ERR_SHORT, ERR_LONG, bb) * scale)
	var aim: = cp + u * along + across * (a * ERR_ACROSS * scale)
	var reach: = minf(d + OVERSHOOT + 0.8, THROW_MAX + 1.5)
	var flat: = Vector3(aim.x - j.post.x, 0.0, aim.z - j.post.z)
	if flat.length() > reach:
		aim = j.post + flat.normalized() * reach
	aim.y = c.global_position.y
	j.aim = aim
	j.armed = true
	j.throws += 1
	j.flight = flight_time(Vector2(aim.x - j.post.x, aim.z - j.post.z).length())
	body.rope_throw(c, aim)
	_talk(j, &"rope_throw", j.lead)


	if Squad.rescue_smoke_on and j.clock - j.smoke_at > Squad.RESCUE_SMOKE_AGAIN:
		if j.squad.call_rescue_smoke(j.c, null, false, j.lead):
			j.smoke_at = j.clock
	j.squad.tell(j.lead, SoldierPose.Sign.COVER_ME, j.danger if j.danger != Vector3.INF\
	else c.global_position, true)
	_say(j, "throw %d at %s" % [j.throws, str(aim)])


static func flight_time(dist: float) -> float:
	return clampf(dist * FLIGHT_PER_M + 0.3, FLIGHT.x, FLIGHT.y)




static func coil_at(a: Vector3, b: Vector3, s: float, T: float) -> Vector3:
	var u: = clampf(s / maxf(T, 0.01), 0.0, 1.0)
	var flat: = Vector2(b.x - a.x, b.z - a.z).length()
	var p: = a.lerp(b, u)
	p.y += 4.0 * (ARC * flat + 0.4) * u * (1.0 - u)
	return p




static func _landed(j: Job) -> void :
	var c: Soldier = j.c.body
	var chest: = c.lying_chest()
	var a: = Vector3(j.post.x, c.global_position.y, j.post.z)
	var b: = j.aim
	var ab: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var t: = clampf(Vector3(chest.x - a.x, 0.0, chest.z - a.z).dot(ab) / maxf(ab.length_squared(), 0.0001), 
		0.0, 1.0)
	var near: = a + ab * t
	near.y = c.global_position.y
	var gap: = Vector2(near.x - chest.x, near.z - chest.z).length()
	j.grab_at = near
	if gap <= GRAB_REACH:
		c.rope_grab_begin(near, j.lead.body)
		_stage(j, Stage.GRAB)
		_say(j, "in reach, %.2f m" % gap)
		return
	if gap <= CRAWL_REACH:

		var to: = near + (Vector3(chest.x - near.x, 0.0, chest.z - near.z).normalized() * 0.55)
		if c.start_crawl(to):
			j.crawl_t = 0.0
			crawled += 1
			_stage(j, Stage.GRAB)
			_say(j, "short by %.2f m, he crawls to it" % gap)
			return
	missed += 1
	_say(j, "out of his reach by %.2f m" % gap)
	_again(j)



static func _again(j: Job) -> void :
	var far: = Vector2(j.aim.x - j.post.x, j.aim.z - j.post.z).length() > 12.0
	if j.throws >= (THROWS_FAR if far else THROWS):
		_end(j, Stage.FAIL, "missed %d times" % j.throws)
		return

	j.lead.body.rope_recoil()
	_talk(j, &"rope_again", j.lead)
	_stage(j, Stage.THROW)


static func _act_grab(j: Job, delta: float) -> void :
	var c: Soldier = j.c.body
	if j.crawl_t >= 0.0:
		j.crawl_t += delta
		if c.crawling and j.crawl_t < 8.0:
			return
		j.crawl_t = -1.0
		var chest: = c.lying_chest()
		if Vector2(j.grab_at.x - chest.x, j.grab_at.z - chest.z).length() > GRAB_REACH + 0.25:
			missed += 1
			_say(j, "never got to it")
			_again(j)
			return
		c.rope_grab_begin(j.grab_at, j.lead.body)
		return



	var holding: bool = c.rope_grab_t >= 0.0 if grab_on else c.rope_hold >= 1.0
	if holding and (j.lead.body.rope_body == null or j.lead.body.rope_act == 0):
		grabbed += 1
		_stage(j, Stage.TURN)








static func _haul(j: Job, delta: float) -> void :
	if not haul_on:
		_haul_was(j, delta)
		return
	var lead: Soldier = j.lead.body
	var c: Soldier = j.c.body
	var pulled: = 0.0
	for pb in j.pullers():
		pulled = maxf(pulled, pb.body.rope_stroke)

	if c.rope_hold < 0.95:
		pulled = 0.0
	pulled *= HAUL_GAIN

	lead.rope_pulled += pulled
	var h: = lead.rope_grip()
	var g: = c.rope_hands_at()
	var d: = Vector2(g.x - h.x, g.z - h.z).length()
	var sh: = c.global_transform * c.rescue_anchor
	var near_post: bool = Vector2(sh.x - lead.global_position.x, sh.z - lead.global_position.z).length() < ARRIVE\
	or d < 0.45






	if near_post and _down_in(j, c):
		_arrive(j, "under the post")
		return
	if log_on and not j.saw_hidden and _in_cover(j, c):
		j.saw_hidden = true
		_say(j, "out of the danger's sight %.1f m from the thrower: hauled on (before, the haul ended here)"
			%Vector2(sh.x - lead.global_position.x, sh.z - lead.global_position.z).length())
	var k: = 1.0 - exp( - delta / HAUL_EASE)
	j.pace = lerpf(j.pace, pulled / maxf(delta, 0.0001), k)
	var step: = j.pace * delta

	if j.slack > 0.0:
		var take: = minf(j.slack, step)
		j.slack -= take
		step -= take
		if j.slack > 0.0:
			return
	if step <= 1e-05:
		return
	c.rescue_holder = lead
	c.being_dragged = true


	var u: = Vector3(j.u.x, 0.0, j.u.z)
	var across: = Vector3( - u.z, 0.0, u.x)
	var rel: = Vector3(sh.x - j.post.x, 0.0, sh.z - j.post.z)
	var along: = rel.dot(u)
	if j.off == INF:
		j.off = rel.dot(across)
	j.off *= exp( - step / ONTO_LEN)



	if along <= j.floor_a + 0.05:
		j.at_floor += delta
		if j.at_floor > FLOOR_WAIT:
			_arrive(j, "as near the post as he goes")
			return
	var to_a: = maxf(along - step, j.floor_a)
	var want_sh: = Vector3(j.post.x + u.x * to_a + across.x * j.off, sh.y, 
		j.post.z + u.z * to_a + across.z * j.off)





	var ub: = c.global_transform.basis * c.rescue_axis
	ub.y = 0.0
	var to_post: = Vector3(j.post.x - sh.x, 0.0, j.post.z - sh.z)
	var to_p: Vector3
	if ub.length_squared() > 0.0001 and to_post.length_squared() > 0.0001\
	and ub.normalized().dot(to_post.normalized()) < HEAD_AWAY:
		var tail: = Vector3(sh.x, sh.y, sh.z) - ub.normalized() * Soldier.TOW_TRAIL
		to_p = c.tow_plan(tail + to_post.normalized() * (Soldier.TOW_TRAIL + step), delta)
	else:
		to_p = c.rope_tow_plan(want_sh, delta)
	var ok: = _tow_clear(j, c, to_p)
	if not ok:


		var a: = c.global_transform * c.rescue_anchor
		var mv: = Vector3(want_sh.x - a.x, 0.0, want_sh.z - a.z)
		for ang: float in SLIDE_TURNS:
			to_p = c.rope_tow_plan(a + mv.rotated(Vector3.UP, ang), delta)
			if _tow_clear(j, c, to_p):
				ok = true
				break
		if not ok:

			var main: = c.rope_tow_plan(want_sh, delta)
			for kk: float in SLIDE_ACROSS:
				to_p = main + across * kk
				if _tow_clear(j, c, to_p):
					ok = true
					break
	if not ok:
		j.stall += delta
		j.pace = 0.0
		_held(j, "a wall in the way at (%.1f, %.1f)" % [to_p.x, to_p.z])
		if j.stall > STALL_T:

			if j.post.y < -0.5 and Vector2(sh.x - lead.global_position.x, sh.z - lead.global_position.z).length() < LIP_IN:
				_arrive(j, "at the trench's lip, the slide in barred")
				return
			_end(j, Stage.FAIL, "a wall in the way")

			var tries: = int(_replans.get(j.c, 0))
			if tries < REPLANS and j.c != null and is_instance_valid(j.c)\
			and j.c.body.downed and not j.c.body.dead:
				_replans[j.c] = tries + 1
				j.squad.rope_wanted[j.c] = SimClock.ms()
		return
	j.stall = 0.0
	_held(j, "")
	var men: = j.pullers()
	if pulled > 0.0 and not men.is_empty():
		_talk(j, &"rope_heave", men[int(j.clock / 4.5) % men.size()])
	var before: = c.global_position
	c.tow_apply(to_p, c.tow_ground(to_p, c.global_position.y), delta)
	metres += Vector2(c.global_position.x - before.x, c.global_position.z - before.z).length()

	if Squad.rescue_smoke_on and j.clock - j.smoke_at > Squad.RESCUE_SMOKE_AGAIN\
	and j.squad._rescue_exposed(j.c):
		if j.squad.call_rescue_smoke(j.c, null, false, j.lead):
			j.smoke_at = j.clock





static func _arrive(j: Job, why: String) -> void :
	var c: Soldier = j.c.body
	if log_on and Job._ok(j.lead):
		var at: = c.global_transform * c.rescue_anchor
		var lp: Vector3 = j.lead.body.global_position
		_say(j, "in: %s, his shoulders %.1f m from the thrower" % [why, Vector2(at.x - lp.x, at.z - lp.z).length()])
	for pb in j.pullers():
		if pb == j.lead:
			pb.body.rope_stop()
		else:
			pb.body.rope_let_go()
	c.being_dragged = false
	pulled_in += 1
	_stage(j, Stage.DONE)
	_talk(j, &"rope_in", j.lead)





static func _floor_along(j: Job) -> float:
	j.into = false
	if j.post.y > -0.5 or not Job._ok(j.lead):
		return FLOOR_A
	var g = j.lead.game
	if g == null or g.get(&"trench") == null or g.trench.runs == null:
		return FLOOR_A
	var runs: TrenchRuns = g.trench.runs
	var a: = 0.0
	while a < 4.0:
		var p: = j.post + j.u * a
		if runs.sdf(p.x, p.z) >= 0.0:
			if a - PAST_EDGE >= INTO_ROOM:
				j.into = true
				return a - PAST_EDGE
			return FLOOR_A
		a += 0.1
	return FLOOR_A



static func _down_in(j: Job, c: Soldier) -> bool:
	if j.post.y > -0.5 or not j.into:
		return true
	return c.global_position.y < j.post.y + DOWN_IN




static func _haul_was(j: Job, delta: float) -> void :
	var lead: Soldier = j.lead.body
	var c: Soldier = j.c.body
	var pulled: = 0.0
	for pb in j.pullers():
		pulled = maxf(pulled, pb.body.rope_stroke)

	lead.rope_pulled += pulled
	var h: = lead.rope_grip()
	var g: = c.rope_hands_at()
	var to: = Vector3(g.x - h.x, 0.0, g.z - h.z)
	var d: = to.length()


	var sh: = c.global_transform * c.rescue_anchor
	if Vector2(sh.x - lead.global_position.x, sh.z - lead.global_position.z).length() < ARRIVE\
	or d < 0.45 or _in_cover(j, c):
		for pb in j.pullers():
			pb.body.rope_let_go()
		c.being_dragged = false
		pulled_in += 1
		_stage(j, Stage.DONE)
		_talk(j, &"rope_in", j.lead)
		return
	if d < 0.05:
		_held(j, "his hands at the grip")
		return
	var dir: = to / d
	j.live = maxf(j.live - pulled, 0.3)
	if j.live >= d:


		return
	c.rescue_holder = lead
	c.being_dragged = true
	var want_g: = h + dir * j.live
	var want_sh: = want_g - dir * ARM





	var along: = maxf((want_sh - j.post).dot(j.u), 0.0)
	want_sh = Vector3(j.post.x + j.u.x * along, want_sh.y, j.post.z + j.u.z * along)
	var to_p: = c.rope_tow_plan(want_sh, delta)
	var ok: = _tow_clear(j, c, to_p)
	if not ok:


		var a: = c.global_transform * c.rescue_anchor
		var mv: = Vector3(want_sh.x - a.x, 0.0, want_sh.z - a.z)
		for ang: float in SLIDE_TURNS:
			to_p = c.rope_tow_plan(a + mv.rotated(Vector3.UP, ang), delta)
			if _tow_clear(j, c, to_p):
				ok = true
				break
		if not ok:

			var main: = c.rope_tow_plan(want_sh, delta)
			var across: = Vector3( - dir.z, 0.0, dir.x)
			for k: float in SLIDE_ACROSS:
				to_p = main + across * k
				if _tow_clear(j, c, to_p):
					ok = true
					break
	if not ok:
		j.stall += delta
		j.live = d
		if log_on and j.held == "":
			var map: TacticalMap = j.lead.map
			var sh2: = c.global_transform * c.rescue_anchor
			var ax: = c.global_transform.basis * c.rescue_axis
			_say(j, "blocked: origin (%.2f, %.2f) shoulders (%.2f, %.2f) axis (%.2f, %.2f) want_sh (%.2f, %.2f) to_p (%.2f, %.2f) solid_here %s solid_to %s clear %s" % [
				c.global_position.x, c.global_position.z, sh2.x, sh2.z, ax.x, ax.z, 
				want_sh.x, want_sh.z, to_p.x, to_p.z, 
				str(map.is_solid_world(c.global_position)) if map != null else "-", 
				str(map.is_solid_world(to_p)) if map != null else "-", 
				str(map.walk_clear(c.global_position, to_p)) if map != null else "-"])
		_held(j, "a wall in the way at (%.1f, %.1f)" % [to_p.x, to_p.z])
		if j.stall > STALL_T:
			_end(j, Stage.FAIL, "a wall in the way")



			var tries: = int(_replans.get(j.c, 0))
			if tries < REPLANS and j.c != null and is_instance_valid(j.c)\
			and j.c.body.downed and not j.c.body.dead:
				_replans[j.c] = tries + 1
				j.squad.rope_wanted[j.c] = SimClock.ms()
		return
	j.stall = 0.0
	_held(j, "")


	var men: = j.pullers()
	if pulled > 0.0 and not men.is_empty():
		_talk(j, &"rope_heave", men[int(j.clock / 4.5) % men.size()])
	var before: = c.global_position
	c.tow_apply(to_p, c.tow_ground(to_p, c.global_position.y), delta)
	metres += Vector2(c.global_position.x - before.x, c.global_position.z - before.z).length()

	if Squad.rescue_smoke_on and j.clock - j.smoke_at > Squad.RESCUE_SMOKE_AGAIN\
	and j.squad._rescue_exposed(j.c):
		if j.squad.call_rescue_smoke(j.c, null, false, j.lead):
			j.smoke_at = j.clock




static func _talk(j: Job, bank: StringName, b, after: = 0.0) -> void :
	if not Job._ok(b) or b.game == null:
		return
	var t = b.game.get("squad_talk")
	if t == null:
		return
	var about: Soldier = j.c.body if j.c != null and is_instance_valid(j.c) else null
	t.rope_line(b.body, bank, about, after)




static func _coverer(j: Job):
	var best = null
	var best_d: = INF
	for a in j.squad.alive():
		if job_of(a) != null or a.body.downed:
			continue
		if a.state != SoldierBrain.State.IN_COVER and a.state != SoldierBrain.State.PEEK:
			continue
		var d: float = a.body.global_position.distance_to(j.post)
		if d < best_d and d < 30.0:
			best_d = d
			best = a
	return best






static func _in_cover(j: Job, c: Soldier) -> bool:
	if j.danger == Vector3.INF or j.pull_from == Vector3.INF:
		return false
	if Vector2(c.global_position.x - j.pull_from.x, c.global_position.z - j.pull_from.z).length() < IN_AFTER:
		return false
	var space: = c.get_world_3d().direct_space_state if c.get_world_3d() != null else null
	if space == null:
		return false
	var eye: = Vector3(j.danger.x, maxf(j.danger.y, c.global_position.y) + 1.4, j.danger.z)
	var at: = c.lying_chest() + Vector3.UP * IN_CHEST
	var q: = PhysicsRayQueryParameters3D.create(eye, at, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	return not space.intersect_ray(q).is_empty()



static func _tow_clear(j: Job, c: Soldier, to_p: Vector3) -> bool:
	var map: TacticalMap = j.lead.map
	if map == null:
		return true
	if map.covers(to_p) and map.is_solid_world(to_p):
		return false
	return _at_lip(j, to_p) or map.walk_clear(c.global_position, to_p)



static func _held(j: Job, why: String) -> void :
	if why == j.held:
		return
	j.held = why
	_say(j, ("held: " + why) if why != "" else "coming in")




static func _at_lip(j: Job, p: Vector3) -> bool:
	if j.post.y > -0.5:
		return false
	var g = j.lead.game if Job._ok(j.lead) else null
	if g == null or g.get("trench") == null or g.trench.runs == null:
		return false
	return g.trench.runs.sdf(p.x, p.z) < 1.2




static func _hand_over(j: Job) -> void :
	var c: Soldier = j.c.body
	var lead = j.lead
	_end(j, Stage.DONE, "in; treated by the thrower")
	if c == null or c.dead or not c.downed or not Job._ok(lead):
		return
	if j.squad.rescuer.has(j.c) or lead.squad == null:
		return
	lead.squad.rescuer[j.c] = lead
	lead._begin_treatment(c)




static func _end(j: Job, how: int, why: String) -> void :
	j.stage = how
	j.why = why
	if how == Stage.FAIL:
		failed += 1
		var thrower_hit: bool = not Job._ok(j.lead) and j.c != null and is_instance_valid(j.c)\
		and j.c.body.downed and not j.c.body.dead
		if thrower_hit:

			j.squad.rope_wanted[j.c] = SimClock.ms()
		else:

			j.squad.rope_wanted.erase(j.c)
	else:
		j.squad.rope_wanted.erase(j.c)
	_say(j, why)
	_jobs.erase(j)
	for b in [j.lead] + j.helpers:
		if _of.get(b) == j:
			_of.erase(b)
		if b != null and is_instance_valid(b) and is_instance_valid(b.body):
			b.body.rope_let_go()
	if j.c != null and is_instance_valid(j.c) and is_instance_valid(j.c.body):
		j.c.body.rope_drop()
