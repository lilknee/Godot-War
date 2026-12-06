class_name DirectControl
extends RefCounted













































enum Kind{SMOKE, GRENADE, SUPPRESS}


const HOLD_R: = 3.5

const ARRIVE: = 0.7

const BACK_AFTER: = 7.0


const LEASH_SLACK: = 0.6
const LEASH_WAIT: = 2.5



const NO_SHOT: = 1.2
const CALM: = 0.2

const PRONE_EYE: = 0.32

const STALLS: = 40

const STRIDE_R: = 4.5


const NEAR: = 2.0
const NEAR_WAIT: = 1.5

const SUPPRESS_MIN_R: = 3.0
const SUPPRESS_MAX_R: = 26.0
const SUPPRESS_R: = 7.0

const SELF_R: = 22.0

const LINE_ASK: = 0.5
const LINE_WAIT: = 1.2

const LINE_STEP: = 8.0
const CLOSE_R: = 14.0

const THROW_TRUE: = 1.1

const THROW_GIVE_UP: = 12.0


const GAP: = Vector2(0.28, 0.8)
const DUCK: = Vector2(0.5, 1.3)

const SHAKEN: = 0.42

const WILD: = 1.2

const BLOCKED: = 0.5
const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")

static var on: bool = not UserArgs.args.has("--nodirect")


static var gunner_on_gun: bool = not UserArgs.args.has("--oldgunnerblind")


static var hand: = 0


static var went: = 0
static var thrown: = 0
static var laid: = 0



class Job:
	extends RefCounted
	var kind: = 0
	var at: = Vector3.INF
	var r: = 0.0

	var walking: = false
	var given: = 0.0

	var out: = false

	var point: = Vector3.INF

	var last: = Vector3.INF
	var dir: = 0.0
	var down: = false
	var until: = 0.0
	var line_t: = 0.0
	var no_line: = 0.0
	var line: = true

	var end_t: = INF

	var blocked_t: = 0.0

	var stay: = false


static func _now() -> float:
	return SimClock.ms() * 0.001









static func can(m) -> bool:
	if not on or m == null or not is_instance_valid(m) or not (m is SoldierBrain) or m.body == null\
	or not is_instance_valid(m.body):
		return false
	var s = m.body
	if s.dead or s.downed or s.surrendered or s.carrier != null:
		return false

	if m.suspended and not m.net_stub and crew_of(s) == null:
		return false
	var sq = m.squad
	return sq != null and is_instance_valid(sq) and not sq.medical



static func crew_of(s):
	if s == null or not is_instance_valid(s):
		return null
	for k in [&"mortar_team", &"atgm_team", &"recon_team", &"drone_op"]:
		var t = s.get(k)
		if t != null and is_instance_valid(t):
			return t
	return null






static func _crew_let_go(m) -> void :
	var s = m.body
	for k in [&"mortar_team", &"atgm_team"]:
		var t = s.get(k)
		if t != null and is_instance_valid(t) and t.has_method("heard_order"):
			t.heard_order(m)




static func release_crew(brains: Array) -> void :
	for b in brains:
		if b != null and is_instance_valid(b) and b is SoldierBrain and b.direct_on:
			_let_go(b)



static func any_held(brains: Array) -> bool:
	for b in brains:
		if b != null and is_instance_valid(b) and b is SoldierBrain and b.direct_on:
			return true
	return false



static func men_of(men: Array) -> Array:
	var out: Array = []
	if not on:
		return out
	for m in men:
		if m != null and is_instance_valid(m) and m is SoldierBrain and m.direct_on and can(m):
			out.append(m)
	return out




static func set_on(m, turn_on: bool) -> void :
	if m == null or not is_instance_valid(m) or m.net_stub:
		return
	if turn_on == m.direct_on or (turn_on and not can(m)):
		return
	if turn_on:
		_take(m)
	else:
		_let_go(m)


static func _take(m) -> void :

	if m.field_order != null and is_instance_valid(m.field_order):
		m.field_order.release(m)
	m.clear_attack()
	var walking: bool = m._obeying() and m.has_order()
	m.direct_on = true
	m.stance = SoldierBrain.Stance.DEFEND
	m.body.concealed = false
	m._sprung = false
	m.direct_job = null
	m.waypoints.clear()
	if walking:
		m.order_kind = SoldierBrain.OrderKind.DIRECT
		m.order_radius = HOLD_R
		m.order_posted = true
		m.order_house = null
		_crew_let_go(m)
		return
	stand_at_feet(m)
	_crew_let_go(m)



static func stand_at_feet(m) -> void :
	var s = m.body
	if m.cp != null and is_instance_valid(m.cp) and m.cp.carrier == null\
	and (m.state == SoldierBrain.State.IN_COVER or m.state == SoldierBrain.State.PEEK):
		m._own_word = true
		m.take_order(m.cp.position, m.cp, HOLD_R, false, SoldierBrain.OrderKind.DIRECT)
		m._own_word = false
	else:
		if s.is_moving():
			s.halt()

		if m.cp != null and is_instance_valid(m.cp) and s.global_position.distance_to(m.cp.position) > 1.0:
			if m.cp.reserved_by == s:
				m.cp.reserved_by = null
				m.cp.last_released_at = m._now()
			m.cp = null
			if m.state == SoldierBrain.State.MOVE_TO_COVER or m.state == SoldierBrain.State.REPOSITION:
				m._goto(SoldierBrain.State.ADVANCE)
		m._path_pending_dest = Vector3.INF
		m._own_word = true
		m.hold_here()
		m._own_word = false
	m.order_radius = HOLD_R
	m.order_kind = SoldierBrain.OrderKind.DIRECT
	m.order_posted = true
	m.order_direct = false
	m._direct_arrived = true


static func _let_go(m) -> void :
	leave_op(m)
	m.direct_on = false
	m.direct_job = null
	SoldierBrain.DIRECT_STANCE.reset(m)

	var rt = m.body.get("recon_team")
	var hidden: bool = rt != null and is_instance_valid(rt) and bool(rt.get("stealth")) and bool(rt.get("_posted"))
	m.stance = SoldierBrain.Stance.DEFEND if hidden else SoldierBrain.Stance.ATTACK_MOVE
	m.body.blind_fire = false
	m._stop_area_fire()
	if m.order_kind == SoldierBrain.OrderKind.DIRECT:
		m.order_kind = SoldierBrain.OrderKind.MOVE
		m.order_radius = SoldierBrain.ORDER_COVER_RADIUS
	var sq = m.squad
	if sq != null and is_instance_valid(sq) and sq.formed:
		sq.sent_alone.erase(m)
		if sq.standing == STANDING_DIRECT:
			sq.standing = 0



const STANDING_DIRECT: = 4





static func set_squad(sq, turn_on: bool) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	sq.standing = STANDING_DIRECT if turn_on else 0
	if turn_on:
		for m in sq.alive():
			m.clear_attack()
		sq.order_work(sq.centre())
		for m in sq.alive():
			set_on(m, true)
		return
	_off_members(sq)
	sq.standing = 0




static func _off_members(sq) -> void :
	for m in sq.members:
		if is_instance_valid(m):
			set_on(m, false)



static func holds(sq) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false
	for m in sq.alive():
		if m.direct_on:
			return true
	return false



static func release_squad(sq) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	_off_members(sq)
	if sq.standing == STANDING_DIRECT:
		sq.standing = 0





static func snapshot(men: Array) -> Dictionary:
	var out: = {}
	if not on:
		return out
	for m in men:
		if m != null and is_instance_valid(m) and m is SoldierBrain and m.direct_on and m.body != null:
			out[m] = CommandLayer._order_sig(m)
	return out




static func settle(before: Dictionary) -> void :
	for m in before:
		if not is_instance_valid(m) or not m.direct_on or m.body == null or not is_instance_valid(m.body):
			continue
		if before[m] == CommandLayer._order_sig(m) or m.direct_op != null:
			continue
		if not m.has_order() or m.order_kind != SoldierBrain.OrderKind.DIRECT or m.field_order != null:
			_let_go(m)



static func leave_op(m) -> void :
	if m != null and is_instance_valid(m) and m.direct_op != null:
		m.direct_op.leave(m)
		m.direct_op = null




static func send(m, spot: Vector3, slot, of_drill: = false) -> void :
	if m == null or not is_instance_valid(m) or m.net_stub or not m.direct_on:
		return
	if not of_drill:
		leave_op(m)
	if slot != null and ( not is_instance_valid(slot) or not slot.is_valid() or slot.carrier != null
			or (slot.reserved_by != null and is_instance_valid(slot.reserved_by) and slot.reserved_by != m.body)):
		slot = null
	m.direct_job = null
	m._stop_area_fire()
	m.clear_attack()
	var to: Vector3 = slot.position if slot != null else spot
	m.take_order(to, slot, HOLD_R, true, SoldierBrain.OrderKind.DIRECT)
	if not TickCrew.phase or TickCrew.tally(&"DirectControl.went"):
		went += 1



static func send_into(m, b, spot: Vector3, slot) -> void :
	if m == null or not is_instance_valid(m) or m.net_stub or not m.direct_on:
		return
	if slot != null and ( not is_instance_valid(slot) or not slot.is_valid() or slot.carrier != null
			or (slot.reserved_by != null and is_instance_valid(slot.reserved_by) and slot.reserved_by != m.body)):
		slot = null
	m.direct_job = null
	m._stop_area_fire()
	m.clear_attack()
	m.hold_building(b, slot.position if slot != null else spot, slot, true)
	if not TickCrew.phase or TickCrew.tally(&"DirectControl.went"):
		went += 1




static func thrower(men: Array, kind: int, at: Vector3):
	var best = null
	var best_d: = INF
	var reach: = arm_reach(0.0, kind == Kind.SMOKE)
	for m in men_of(men):
		var s = m.body
		if (s.grenades if kind == Kind.GRENADE else s.smokes) <= 0:
			continue
		if m.direct_job != null and m.direct_job.kind != Kind.SUPPRESS:
			continue



		if m.direct_op != null or s.drag_target != null or s.heal_target != null:
			continue
		var d: float = Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length()
		var go: = maxf(d - reach, 0.0) + d * 0.02
		if go < best_d:
			best_d = go
			best = m
	return best



static func give_throw(men: Array, kind: int, at: Vector3) -> bool:
	if kind != Kind.SMOKE and kind != Kind.GRENADE:
		return false
	var m = thrower(men, kind, at)
	if m == null:
		return false
	var j: = Job.new()
	j.kind = kind
	j.at = at
	j.given = _now()
	m._stop_area_fire()
	m.direct_job = j
	return true



static func give_suppress(men: Array, at: Vector3, r: float) -> bool:
	var any: = false
	var c: = Vector3(at.x, at.y, at.z)
	r = clampf(r, SUPPRESS_MIN_R, SUPPRESS_MAX_R)
	for m in men_of(men):
		if m.body.dry():
			continue

		if m._obeying():
			stand_at_feet(m)
		start_suppress(m, c, r)
		any = true
	if any:
		if not TickCrew.phase or TickCrew.tally(&"DirectControl.laid"):
			laid += 1
	return any


static func start_suppress(m, at: Vector3, r: float, end_t: = INF) -> void :
	var j: = Job.new()
	j.kind = Kind.SUPPRESS
	j.at = at
	j.r = r
	j.given = _now()
	j.end_t = end_t
	j.until = 0.0
	m._stop_area_fire()
	m.direct_job = j
	m._burst_left = 0
	m._burst_pause = randf_range(0.0, 0.35)



static func cease(men: Array) -> bool:
	var any: = false
	var first = null
	for m in men:
		if m != null and is_instance_valid(m) and m.direct_job != null\
		and m.direct_job.kind == Kind.SUPPRESS:
			end_job(m)
			any = true
			if first == null:
				first = m


	if first != null and first.game != null and is_instance_valid(first.game) and first.body != null\
	and is_instance_valid(first.body):
		var sqt = first.game.get("squad_talk")
		if sqt != null:
			sqt.cease_line(first.body)
	return any



static func suppressing(men: Array):
	for m in men:
		if m != null and is_instance_valid(m) and m.direct_job != null\
		and m.direct_job.kind == Kind.SUPPRESS:
			return m.direct_job
	return null


static func end_job(m) -> void :
	m.direct_job = null
	m._stop_area_fire()

	if m.state == SoldierBrain.State.LAST_STAND:
		m._goto(SoldierBrain.State.ADVANCE)
		m._advance_hold = 0.0
	elif m.state == SoldierBrain.State.PEEK and m.cp != null:
		m._goto(SoldierBrain.State.IN_COVER)





static func lay_fire(men: Array, at: Vector3, r: float, secs: float) -> int:
	var n: = 0
	var end: = _now() + secs
	for m in men:
		if m == null or not is_instance_valid(m) or not (m is SoldierBrain) or m.direct_job != null\
		or m.body == null or m.body.dead or m.body.downed or m.body.carrier != null or m.suspended:
			continue
		start_suppress(m, at, r, end)
		n += 1
	return n







static var firebase_on: bool = not UserArgs.args.has("--nofirebasearea")
const FIREBASE_EVERY: = 11.0
const FIREBASE_SECS: = 6.0
const FIREBASE_R: = 6.0
const FIREBASE_OLD: = 25.0
const FIREBASE_REACH: = 85.0
static var firebase_lays: = 0


static func firebase_tick(sq, live: Array) -> void :
	if not on or not firebase_on or sq.player or sq.cmd != Squad.Cmd.SUPPRESS:
		return
	var now: float = sq._now()
	if now < sq.area_fire_t:
		return
	var c: Vector3 = sq.centre()
	var sum: = Vector3.ZERO
	var n: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or now - float(k.time) > FIREBASE_OLD:
			continue
		var p: Vector3 = k.pos
		if Vector2(p.x - c.x, p.z - c.z).length() > FIREBASE_REACH:
			continue
		sum += p
		n += 1
	if n == 0:
		return
	var at: Vector3 = sum / float(n)
	at.y = 0.0
	sq.area_fire_t = now + FIREBASE_EVERY
	var men: Array = []
	var probe: = Job.new()
	probe.at = at
	for m in live:
		var s = m.body
		if s == null or s.is_moving() or s.dry() or m.fire_saving() or m.has_order() and m._obeying():
			continue
		if m.has_target() and m.target_visible():
			continue
		if m.state != SoldierBrain.State.IN_COVER and m.state != SoldierBrain.State.PEEK:
			continue
		if m.cp == null or s.is_prone() or not _has_line(m, probe):
			continue
		men.append(m)
	if lay_fire(men, at, FIREBASE_R, FIREBASE_SECS) > 0:
		if not TickCrew.phase or TickCrew.tally(&"DirectControl.firebase_lays"):
			firebase_lays += 1






static func arm_reach(dy: float, smoke: = false) -> float:
	return Grenade.max_range(dy - Soldier.THROW_RELEASE_H, SmokeGrenade.cap() if smoke else Grenade.THROW_CAP) * 0.94



static func throw_true(s, at: Vector3, smoke: = false) -> bool:
	var land: Vector3 = s.predict_throw(at, SmokeGrenade.cap() if smoke else Grenade.THROW_CAP)
	return land != Vector3.INF and land.distance_to(at) <= THROW_TRUE



static func throw_stand(from: Vector3, at: Vector3, smoke: = false) -> Vector3:
	var d: = Vector3(at.x - from.x, 0.0, at.z - from.z)
	var reach: = arm_reach(at.y - from.y, smoke) * 0.9
	if d.length() <= reach:
		return from
	return Vector3(at.x, from.y, at.z) - d.normalized() * reach






static func think_job(b) -> bool:
	var j = b.direct_job
	if j == null:
		return false
	if j.kind == Kind.SUPPRESS:
		return _think_suppress(b, j)
	return _think_throw(b, j)


static func _think_throw(b, j) -> bool:
	var s = b.body
	if j.out:
		if s.throwing:
			return true
		b.direct_job = null

		if j.walking:
			stand_at_feet(b)
		return false
	var has: int = s.grenades if j.kind == Kind.GRENADE else s.smokes
	if has <= 0:
		b.direct_job = null
		return false
	if s.throwing:
		return true
	var now: = _now()

	if now - j.given > THROW_GIVE_UP * 2.5:
		b.direct_job = null
		return false
	var true_arc: bool = throw_true(s, j.at, j.kind == Kind.SMOKE)

	if not true_arc and now - j.given > THROW_GIVE_UP:
		if Grenade.can_reach(s.throw_release_point(j.at), j.at, SmokeGrenade.cap() if j.kind == Kind.SMOKE else Grenade.THROW_CAP):
			true_arc = true
		else:
			b.direct_job = null
			return false
	if true_arc:
		if s.is_moving():
			s.halt()
		b._path_pending_dest = Vector3.INF
		s.face(b._flat_dir(s.global_position, j.at))
		var smoke: bool = j.kind == Kind.SMOKE
		s.toss_style = Soldier.TossStyle.NONE
		s.throw_pin = true
		if s.start_throw(j.at, null, smoke):
			j.out = true
			b.order_direct = false
			if not TickCrew.phase or TickCrew.tally(&"DirectControl.thrown"):
				thrown += 1
			if b.squad != null and is_instance_valid(b.squad) and b.squad.has_method("tell"):
				b.squad.tell(b, SoldierPose.Sign.ENEMY_AHEAD, j.at, true)
			return true
		s.throw_pin = false
		return true

	if not j.walking or not s.is_moving():
		j.walking = true
		var here: Vector3 = s.global_position
		var stand: = throw_stand(here, j.at, j.kind == Kind.SMOKE)

		if Vector2(stand.x - here.x, stand.z - here.z).length() < 1.0:
			var way: Vector3 = Vector3(j.at.x - here.x, 0.0, j.at.z - here.z)
			stand = here + way.normalized() * minf(way.length() * 0.5, 4.0)
		b.take_order(stand, null, HOLD_R, true, SoldierBrain.OrderKind.DIRECT)
		b.direct_job = j
	return false



static func round_reach(s) -> float:
	var reach: float = maxf(Soldier.MUZZLE_RANGE, s.cls.sight_range + TRENCH_REST.ROUND_PAST)
	if s.brain != null and s.brain.roof_k > 1.0:
		reach = maxf(reach, s.cls.sight_range * s.brain.roof_k + TRENCH_REST.ROUND_PAST)
	return reach


static func _think_suppress(b, j) -> bool:
	var s = b.body
	var now: = _now()
	if now >= j.end_t or s.dry():
		end_job(b)
		return false
	if s.needs_reload():
		s.start_reload()

	if j.end_t < INF and b.has_target() and b.target_visible():
		end_job(b)
		return false
	var here: Vector3 = s.global_position
	var flat: = Vector2(j.at.x - here.x, j.at.z - here.z).length()

	j.line_t -= b.think_dt
	if j.line_t <= 0.0:
		j.line_t = LINE_ASK
		j.line = _has_line(b, j)
	var far: bool = flat > round_reach(s) - 2.0
	if (far or not j.line) and flat > CLOSE_R:
		j.no_line += b.think_dt
	else:
		j.no_line = 0.0
	if j.walking:

		if not far and (j.line or flat <= CLOSE_R):
			if j.end_t == INF:
				stand_at_feet(b)
			else:
				s.halt()
			j.walking = false
		elif not s.is_moving() and b._path_pending_dest == Vector3.INF:
			_go_up(b, j, here)
		return false if b._obeying() else true
	if j.no_line > LINE_WAIT and j.end_t == INF:

		j.no_line = 0.0
		j.walking = true
		_go_up(b, j, here)
		return false

	if s.is_moving():
		return true
	if b.direct_on and b.has_order() and b.cp == null and s.global_position.distance_to(b.order_at) > HOLD_R\
	and b._path_pending_dest == Vector3.INF:
		b._force_repath = true
		b._path_to(b.order_at, Soldier.RUN_SPEED)
		return true
	_set_state(b, j, now)
	return true


static func _go_up(b, j, here: Vector3) -> void :
	if j.stay:
		return
	var way: = Vector3(j.at.x - here.x, 0.0, j.at.z - here.z)
	var d: = way.length()
	if d < 0.5:
		return
	var step: = minf(maxf(LINE_STEP, d - round_reach(b.body) + 4.0), d - CLOSE_R + 1.0)
	var to: Vector3 = here + way / d * maxf(step, 3.0)
	if b.map != null and b.map.is_solid_world(to):
		var c: Vector2i = b.map.nearest_free(to)
		var q: Vector3 = b.map.fine_to_world(c.x, c.y)
		to = Vector3(q.x, here.y, q.z)
	var job = b.direct_job
	if b.direct_on:
		b.take_order(to, null, HOLD_R, true, SoldierBrain.OrderKind.DIRECT)
		b.direct_job = job
	else:
		b._path_to(to, Soldier.RUN_SPEED)



static func _has_line(b, j) -> bool:
	var s = b.body
	var at: Vector3 = Vector3(j.at.x, j.at.y + 1.1, j.at.z)
	if b.cp != null and not s.is_prone():
		return b._can_engage_from(b.fight_slot(), at)
	var space = s.get_world_3d().direct_space_state
	return b._clear(space, s.eye_position(), at)




static func _set_state(b, j, now: float) -> void :
	var s = b.body
	if s.is_prone():
		if b.state != SoldierBrain.State.PRONE:
			b._goto(SoldierBrain.State.PRONE)
		return
	if b.cp == null:

		if s.suppression > SHAKEN and b.prone_ai != null and s.may_go_prone():
			s.prone.panic = 0.0
			if s.go_prone(0.6, b._flat_dir(s.global_position, j.at)):
				b.prone_ai._went_down(ProneTactics.Why.PINNED)
				b._goto(SoldierBrain.State.PRONE)
				return
		if b.state != SoldierBrain.State.LAST_STAND:
			b._goto(SoldierBrain.State.LAST_STAND)
		return





	if s.suppression > SHAKEN and not (gunner_on_gun and s.cls.has_bipod) and _blind_over(b, j):
		return
	if s.blind_fire:
		b._stop_area_fire()
	if j.down:
		if now >= j.until:
			j.down = false
			b._goto(SoldierBrain.State.PEEK)
		elif b.state != SoldierBrain.State.IN_COVER:
			b._goto(SoldierBrain.State.IN_COVER)
		return
	if b.state != SoldierBrain.State.PEEK:
		b._goto(SoldierBrain.State.PEEK)




static func _blind_over(b, j) -> bool:
	var s = b.body
	if j.point == Vector3.INF:
		j.point = _lay(j)
	var at: Vector3 = j.point
	if b._side_blind(b.cp) or b.cp.low:
		s.set_lean(b.cp.lean_axis, SoldierBrain.TREE_BLIND_LEAN)
	if not b._clear(s.get_world_3d().direct_space_state, s.blind_muzzle(at), at):
		return false
	if b.state != SoldierBrain.State.IN_COVER:
		b._goto(SoldierBrain.State.IN_COVER)

	if SoldierBrain.BLIND_BODY_SCRIPT.burst_fired_on:
		s.blind_aim = at
	s.blind_fire = true
	s.blind_aim = at
	b._blind_hold = SoldierBrain.BLIND_HOLD

	SoldierBrain.BLIND_TACTICS.hold_burst(b)
	s.face(b._flat_dir(s.global_position, at))
	if b._burst_pause <= 0.0 and not b._blind_burst_live:
		var burst: Vector2 = SoldierBrain.blind_burst(s.cls, b.discipline, b.patience)
		b._burst_left = maxi(int(burst.x), 1)
		b._blind_breath = burst.y
		b._blind_burst_live = true
		j.point = Vector3.INF
	return true





static func _burst(s) -> int:
	return maxi(int(round(lerpf(float(s.cls.burst_lo), float(s.cls.burst_hi), randf()))), 1)






static func _lay(j) -> Vector3:
	var h: float = j.at.y + randf_range(0.6, 1.4)
	if j.last == Vector3.INF:
		var a: = randf() * TAU
		var d: float = (randf() * 0.5 + randf() * 0.5) * j.r
		j.dir = randf() * TAU
		j.last = Vector3(j.at.x + cos(a) * d, h, j.at.z + sin(a) * d)
		return j.last
	j.dir += randf_range(-0.7, 0.7)
	var step: = Vector2(cos(j.dir), sin(j.dir)) * randf_range(1.0, 1.65)
	var next: = Vector2(j.last.x + step.x, j.last.z + step.y)
	var mid: = Vector2(j.at.x, j.at.z)
	if next.distance_to(mid) > j.r:
		j.dir = (mid - Vector2(j.last.x, j.last.z)).angle() + randf_range(-0.6, 0.6)
		next = Vector2(j.last.x, j.last.z) + Vector2(cos(j.dir), sin(j.dir)) * 1.5
	j.last = Vector3(next.x, h, next.y)
	return j.last




static func aim_of(b) -> Vector3:
	var j = b.direct_job
	if j == null or j.kind != Kind.SUPPRESS:
		return Vector3.INF
	if b.has_target() and b.target_visible() and b._target != null and is_instance_valid(b._target):
		var p: Vector3 = b._target.global_position
		var inside: float = Vector2(p.x - j.at.x, p.z - j.at.z).length()
		if inside <= j.r + 2.0 or b.body.global_position.distance_to(p) <= SELF_R:
			return b._target.chest_position()
	if j.point == Vector3.INF:
		j.point = _lay(j)
	return j.point



static func area_round(b) -> bool:
	return b.direct_job != null and b.direct_job.kind == Kind.SUPPRESS



static func fired(b) -> void :
	var j = b.direct_job
	if j == null or j.kind != Kind.SUPPRESS:
		return
	b._burst_left -= 1
	if b._burst_left > 0:
		return
	b._burst_pause = randf_range(GAP.x, GAP.y)
	j.point = Vector3.INF
	if b.cp != null and not b.body.is_prone():
		j.down = true
		j.until = _now() + randf_range(DUCK.x, DUCK.y) * (1.0 + b.body.suppression)
		b._goto(SoldierBrain.State.IN_COVER)






static func trigger(b, aim: Vector3, live: bool) -> void :
	var s = b.body
	var j = b.direct_job
	if j != null:
		if live:
			j.blocked_t = 0.0
		elif j.blocked_t <= 0.0:
			j.blocked_t = _now()
		elif _now() - j.blocked_t > BLOCKED:
			j.blocked_t = 0.0
			j.point = Vector3.INF
			j.last = Vector3.INF
	if not live or not s.can_fire() or b._burst_pause > 0.0:
		return
	if b._burst_left <= 0:
		b._burst_left = _burst(s)

	var at_man: bool = b.has_target() and b.target_visible() and b._target != null\
	and is_instance_valid(b._target) and aim.distance_to(b._target.chest_position()) < 0.5

	var before: int = s._rounds_out
	s.fire_at(aim, 1.0 if at_man else WILD)
	if s._rounds_out != before:
		fired(b)





static func hold_burst(b, at: Vector3) -> void :
	if b._burst_pause > 0.0:
		return
	if b._burst_left <= 0:
		b._burst_left = b._afford_burst(_burst(b.body))
		if b._burst_left <= 0:
			return
	var before: int = b.body._rounds_out
	b.body.fire_at(at)
	if b.body._rounds_out != before:
		b._burst_left -= 1
		if b._burst_left <= 0:
			b._burst_pause = randf_range(GAP.x, GAP.y) * (1.4 - b.discipline)



static func act_open(b, delta: float) -> bool:
	if not area_round(b):
		return false
	var s = b.body
	var aim: = aim_of(b)
	if aim == Vector3.INF:
		return false
	s.set_stance(SoldierBrain.FORMATION_KNEEL)
	s.set_lean(Vector3.ZERO, 0.0)
	s.face(b._flat_dir(s.global_position, aim))
	s.aim(aim, delta, true)
	trigger(b, aim, b._clear(s.get_world_3d().direct_space_state, s.eye_position(), aim))
	return true



static func act_prone(b, delta: float) -> bool:
	if not area_round(b):
		return false
	var s = b.body
	var p = s.prone
	var aim: = aim_of(b)
	if aim == Vector3.INF:
		return false
	s.set_lean(Vector3.ZERO, 0.0)
	if s.needs_reload() and not p.reclined():
		s.start_reload()
	s.face(b._flat_dir(s.global_position, aim))
	if not p.can_aim():
		s.stop_aiming()
		return true
	var live: bool = b._clear(s.get_world_3d().direct_space_state, s.eye_position(), aim)
	s.aim(aim, delta, live)
	trigger(b, aim, live)
	return true







static func wall_serves(b, slot, on_it: = false) -> bool:
	if slot == null or not b.has_target() or not b.target_visible():
		return true
	if b.body.suppression > (CALM if on_it else SHAKEN):
		return true
	return b._can_engage_from(slot, b._target_pos)




static func may_lie(b) -> bool:
	if not b.has_target() or not b.target_visible() or b._target == null or not is_instance_valid(b._target):
		return true
	var s = b.body
	return b._clear(s.get_world_3d().direct_space_state, s.global_position + Vector3.UP * PRONE_EYE, b._target.chest_position())




static func wall_tick(b) -> bool:
	if wall_serves(b, b.cp, true):
		b.direct_no_shot = 0.0
		return false
	b.direct_no_shot += b.think_dt
	if b.direct_no_shot < NO_SHOT:
		return false
	b.direct_no_shot = 0.0
	if b.cp.reserved_by == b.body:
		b.cp.reserved_by = null
		b.cp.last_released_at = b._now()
	b.cp = null
	b._why = "no-shot"
	b._goto(SoldierBrain.State.ADVANCE)
	b._advance_hold = 0.0
	return true





static func in_stride(b, slot) -> bool:
	var at: Vector3 = b.body.global_position
	if absf(slot.position.y - at.y) > 0.7:
		return false

	if Vector2(slot.position.x - at.x, slot.position.z - at.z).length() > STRIDE_R:
		return false



	var g = b.game
	if g != null and g.get("arena") != null:
		if g.arena.building_at(slot.position, 0.0) != g.arena.building_at(at, 0.0):
			return false
		var over = BlockRoute.block_over(g, at)
		if over != BlockRoute.block_over(g, slot.position):
			return false
		if over != null and over.storey_of(at) != over.storey_of(slot.position):
			return false
	return b.map == null or b.map.walk_clear(at, slot.position)




static func hold_tick(b) -> bool:
	if not b.direct_on or b._obeying() or not b.has_order():
		return false
	if b.body.global_position.distance_to(b.order_at) <= ARRIVE + 0.4:
		return false
	if b._no_target_t < BACK_AFTER or b.in_danger():
		return false
	b._no_target_t = 0.0
	_send_back(b)
	return true





static func leash_tick(b) -> bool:
	if b._obeying() or not b.has_order() or not can(b):
		b.direct_off_t = 0.0
		return false

	if b.state == SoldierBrain.State.MOVE_TO_COVER and b.cp != null and is_instance_valid(b.cp)\
	and b.cp.position.distance_to(b.order_at) <= maxf(b.order_radius, HOLD_R) + LEASH_SLACK:
		b.direct_off_t = 0.0
		return false
	if b.body.global_position.distance_to(b.order_at) <= maxf(b.order_radius, HOLD_R) + LEASH_SLACK:
		b.direct_off_t = 0.0
		return false
	b.direct_off_t += b.think_dt
	if b.direct_off_t < LEASH_WAIT or b.body.throwing:
		return false
	b.direct_off_t = 0.0
	_send_back(b)
	return true






static func _send_back(b) -> void :
	var here: Vector3 = b.body.global_position
	var routed: bool = b.map != null and (absf(b.order_at.y - here.y) > 0.7 or not b.map.walk_clear(here, b.order_at))


	if routed and b._direct_arrived:
		b._why = "post-moved"
		stand_at_feet(b)
		return
	if routed:
		b._why = "journey-again"
		b._direct_stalls = 0
	b.order_direct = true
	b._order_slot = null
	if b.cp != null and b.cp.reserved_by == b.body:
		b.cp.reserved_by = null
		b.cp.last_released_at = b._now()
	b.cp = null
	b._force_repath = true
	b._path_to(b.order_at, Soldier.RUN_SPEED)
	b._goto(SoldierBrain.State.ADVANCE)



static func word(b) -> String:
	if _now() - b._no_line_at < 3.0:
		return "NO LINE"
	var j = b.direct_job
	if j != null:
		if j.kind == Kind.SUPPRESS:
			return "SUPPRESSING"
		return "THROWING"
	if b._obeying():
		return "MOVING"
	return "HOLDING"



static func line() -> String:
	return "[direct] went=%d thrown=%d laid=%d firebase=%d" % [went, thrown, laid, firebase_lays]
