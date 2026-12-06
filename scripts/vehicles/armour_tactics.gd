class_name ArmourTactics
extends RefCounted



































































const DISCHARGERS: = preload("res://scripts/vehicles/smoke_dischargers.gd")

enum Mode{IDLE, ENGAGE, WITHDRAW}
enum Step{NONE, TO_FIRE, FIRING, SCOOT, HIDDEN}
enum Role{LINE, FLANK}

static var enabled: = not UserArgs.args.has("--notanktactics")
static var smoke_on: = not UserArgs.args.has("--notanksmoke")
static var log_on: = UserArgs.args.has("--log")




const THINK: = 0.4


const SIGHT: = 320.0






const MEMORY: = 45.0

const FRESH: = 3.0

const NEAR_SPOT: = 55.0

const LOOK_RAYS: = 2

const ENGAGE_MARGIN: = 60.0






const TANK_BAND: = Vector2(110.0, 200.0)

const TOW_BAND: = Vector2(90.0, 165.0)



const SEARCH_RINGS: = [0.0, 13.0, 26.0, 40.0]




const FLANK_RINGS: = [0.0, 22.0, 36.0, 50.0]


const BOUND: = 20.0


const BLIND_BOUND: = 3


const EMPTY_FOR: = 9.0
const SEARCH_BEARINGS: = 8


const SEARCH_RAYS: = 12

const HIDE_RAYS: = 4

const HIDE_REACH: = 30.0


const SEARCH_GAP: = 2.5
const FP_LIFE: = 20.0


const FP_DRIFT: = 18.0


const REVERSE_REACH: = 32.0


const SCOOT: = 15.0


const LEASH: = 70.0



const TRANSIT: = 150.0
const TRANSIT_TIME: = 20.0


const SPACING: = 16.0

const PREP: = 3.0

const CRIPPLED: = 0.35


const SMOKE_SALVOS: = 2
const SMOKE_OUT: = 17.0
const SMOKE_SPREAD: = 0.45
const SMOKE_GAP: = 25.0




const SMOKE_CAP: = 15


const RESERVE_NEAR: = 45.0

const RESERVE_FOR: = 1.5


const ROCKET_KEEP: = 62.0

const FLANK_TIME: = 40.0



static var stats: = {}
static var shot_ranges: Array[float] = []
static var shot_faces: Array[int] = []
static var _log_next: = 0.0



static var _search_frame: = -1

var v: Vehicle = null
var game: Node = null
var mode: = Mode.IDLE
var step: = Step.NONE
var role: = Role.LINE

var anchor: = Vector3.INF

var primary: Vehicle = null
var primary_pos: = Vector3.INF
var primary_dist: = INF

var fp: = Vector3.INF
var fp_los: = false
var hide: = Vector3.INF

var goal: = Vector3.INF
var smoke_left: = SMOKE_SALVOS
var face: = Vector3.INF

var _think_t: = 0.0
var _fp_t: = -1000000000.0
var _fp_for: = Vector3.INF
var _search_t: = -1000000000.0
var _last_fire: = Vector3.INF
var _fired_t: = -1000000000.0
var _smoke_t: = -1000000000.0
var _hp_prev: = -1.0
var _hit_t: = -1000000000.0
var _role_t: = -1000000000.0
var _role_since: = -1000000000.0
var _flank_side: = 0.0
var _transit_until: = -1000000000.0
var _look_i: = 0
var _owns_face: = false
var _sees: = false
var _seen_t: = -1000000000.0
var _step_t: = 0.0
var _threats: Array[Vehicle] = []
var _blind_n: = 0
var _face_on: Vehicle = null
var _danger: PackedFloat32Array = PackedFloat32Array()
var _near: Array = []


func setup(hull: Vehicle, g: Node) -> void :
	v = hull
	game = g

	_think_t = randf() * THINK
	if stats.is_empty():
		reset_stats()


static func reset_stats() -> void :
	stats = {"thinks": 0, "engaged": 0, "searches": 0, "search_us": 0, 
		"rays": 0, "fp": 0, "fp_blind": 0, "halts": 0, "scoots": 0, 
		"hides": 0, "flanks": 0, "smokes": 0, "withdraws": 0, "absorbed": 0, 
		"transits": 0, "unloads": 0, "shots": 0, "hull_shots": 0, 
		"hull_range_sum": 0.0, "standoffs": 0, "pits": 0}
	shot_ranges.clear()
	shot_faces.clear()





static func note_shot(shooter: Vehicle, target: Vehicle, d: float) -> void :
	if stats.is_empty():
		reset_stats()
	stats.hull_shots += 1
	stats.hull_range_sum += d
	if shot_ranges.size() < 4096:
		shot_ranges.append(d)
		shot_faces.append(target.facing_of(shooter.global_position))


func _now() -> float:
	var t = game.get("sim_time") if game != null else null
	return float(t) if t != null else float(SimClock.ms()) * 0.001




func tick(delta: float) -> void :
	_think_t -= delta
	if _think_t > 0.0:
		return
	_think_t = THINK
	_think()


func _think() -> void :
	var now: = _now()
	_log_tick(now)
	stats.thinks += 1
	if not _eligible():
		_stand_down()
		return
	if now < _transit_until:
		_release_face()
		return
	_look(now)
	_collect(now)
	if _threats.is_empty():
		if mode != Mode.IDLE:
			_disengage()
		return
	if mode == Mode.IDLE:
		_begin(now)
	_pick_primary(now)
	_note_damage(now)
	var was: = mode
	mode = Mode.WITHDRAW if v.hp < v.max_hp() * CRIPPLED else Mode.ENGAGE
	if mode == Mode.WITHDRAW and was != Mode.WITHDRAW:
		stats.withdraws += 1
		role = Role.LINE
	_update_role(now)
	_maybe_smoke(now)
	_set_face()
	if mode == Mode.WITHDRAW:
		_withdraw(now)
	elif not _duelling():
		_evade(now)
	else:
		_ranged(now)
		_fight(now)






func _ranged(now: float) -> void :
	if now - _hit_t > THINK * 1.5 or step == Step.SCOOT or v.duel_ready(0.0):
		return
	var to: = _scoot_point()
	if to == Vector3.INF:
		return
	stats.scoots += 1
	_go(to)
	_set_step(Step.SCOOT, now)







func _duelling() -> bool:
	if not v.has_duel_weapon():
		return false
	return v.is_tank() or v.duel_ready(PREP)





func _eligible() -> bool:
	if not enabled or v == null or not is_instance_valid(v) or v.dead:
		return false
	if v.player or v.net_puppet or v.heli != null or v.launcher != null or v.hull_direct != null:
		return false
	if v.attacking() or v.tracks_dead or v.railed or v.pit != null:
		return false
	if v.factory_departing():
		return false
	if v.crew != null and not v.crew.can_drive():
		return false

	if v.bay != null and not v.bay.inside.is_empty():
		return false
	return true


func engaged() -> bool:
	return mode != Mode.IDLE



func _stand_down() -> void :
	mode = Mode.IDLE
	step = Step.NONE
	role = Role.LINE
	_blind_n = 0
	_release_face()
	fp = Vector3.INF
	hide = Vector3.INF
	goal = Vector3.INF
	primary = null



func _disengage() -> void :
	var back: = anchor
	_stand_down()
	if back != Vector3.INF and v.global_position.distance_to(back) > 6.0:
		_go(back)
	goal = Vector3.INF


func _begin(now: float) -> void :
	stats.engaged += 1
	_hp_prev = v.hp
	_seen_t = now
	if anchor == Vector3.INF:
		anchor = v.dest if v.dest != Vector3.INF else v.global_position






	var team_ride: bool = not v.player and v.game != null and v.game.get("rts_commander") != null\
	and v.game.rts_commander.mounted != null and v.game.rts_commander.mounted.holds_hull(v)
	if v.bay != null and not v.bay.on_top.is_empty() and not team_ride:
		var toward: = v.global_position
		for h in _threats:
			toward = h.seen_at(v.team)
			break
		v.bay.unload(toward)
		stats.unloads += 1





func absorb(at: Vector3) -> bool:
	if not _eligible():
		return false
	if mode == Mode.IDLE:
		return _standoff(at)



	if not _duelling() and step != Step.SCOOT:
		return false
	var p: = Vector3(at.x, 0.0, at.z)
	var at_fight: = primary_pos != Vector3.INF\
	and p.distance_to(primary_pos) < v.duel_reach() + ENGAGE_MARGIN
	if v.global_position.distance_to(p) > TRANSIT and not at_fight:
		anchor = p
		_transit_until = _now() + TRANSIT_TIME
		stats.transits += 1
		_stand_down()
		return false
	anchor = p
	stats.absorbed += 1
	return true










func _standoff(at: Vector3) -> bool:
	if not v.is_tank():
		return false
	var p: = Vector3(at.x, 0.0, at.z)
	var men: Array = game.enemies_near_into(v.team, p, ROCKET_KEEP, _near)\
	if game.has_method("enemies_near_into") else []
	var c: = Vector3.ZERO
	var n: = 0
	for s in men:
		if s == null or not is_instance_valid(s) or s.dead or s.downed or s.rockets <= 0:
			continue
		if s.global_position.distance_to(p) < ROCKET_KEEP:
			c += s.global_position
			n += 1
	if n == 0:
		return false
	c /= float(n)


	var away: = v.global_position - c
	away.y = 0.0
	if away.length_squared() < 1.0:
		away = p - c
		away.y = 0.0
	if away.length_squared() < 1.0:
		return false
	away = away.normalized()
	var best: = Vector3.INF
	for k in range(1, 13):
		var q: = p + away * (8.0 * float(k))
		if not _drivable(q):
			continue
		best = q
		if not _rocket_near(q, ROCKET_KEEP):
			break
	if best == Vector3.INF:
		return false
	anchor = p
	stats.standoffs += 1
	_go(best)
	return true





func _look(now: float) -> void :
	var list: Array = game.vehicles
	var n: = list.size()
	if n == 0:
		return
	var here: = v.global_position
	var sight: = v.sight_point()

	if v._auto_hull != null and is_instance_valid(v._auto_hull)\
	and v._forced_aim != Vector3.INF:
		v._auto_hull.mark_seen(v.team, now)
	var rays: = 0
	for k in n:
		var i: = (_look_i + k) % n
		var h = list[i]
		if h == null or not is_instance_valid(h) or h.dead or h.team == v.team\
		or h.heli != null:
			continue
		var d: = here.distance_to(h.global_position)
		if d > SIGHT:
			continue
		if d < NEAR_SPOT:
			h.mark_seen(v.team, now)
			continue
		if now - h.seen_t(v.team) < 0.9:
			continue
		if rays >= LOOK_RAYS:
			break
		rays += 1
		_look_i = (i + 1) % n
		if v.sees_hull(sight, h):
			h.mark_seen(v.team, now)
	stats.rays += rays



func _collect(now: float) -> void :
	_threats.clear()
	_danger.clear()
	var here: = v.global_position
	var reach: = maxf(v.duel_reach(), NEAR_SPOT)




	var ref: = Vector3.ZERO
	if primary_pos != Vector3.INF:
		ref = primary_pos - here
		ref.y = 0.0
	if ref.length_squared() < 1.0:
		ref = - v.global_transform.basis.z
		ref.y = 0.0
	for h in game.vehicles:
		if h == null or not is_instance_valid(h) or h.dead or h.team == v.team\
		or h.heli != null or h.is_logistics() or h.is_battery():
			continue
		var base: = _kind_danger(h)
		if base <= 0.0:
			continue
		var age: float = now - h.seen_t(v.team)
		if age > MEMORY:
			continue
		var at: Vector3 = h.seen_at(v.team)
		var d: = here.distance_to(at)
		if d > reach + ENGAGE_MARGIN:
			continue
		var s: = base
		if _laid_on_us(h):
			s += 4.0
		var to_h: = at - here
		to_h.y = 0.0
		if to_h.length_squared() > 1.0 and ref.length_squared() > 0.01\
		and ref.angle_to(to_h) > Vehicle.FRONT_ARC:
			s += 2.0

		if h == primary:
			s += 1.5
		s += clampf(1.0 - d / reach, 0.0, 1.0) * 2.0
		if age > FRESH:
			s -= 1.5 + clampf(age / MEMORY, 0.0, 1.0) * 2.0
		var k: = _danger.size()
		while k > 0 and s > _danger[k - 1]:
			k -= 1
		_danger.insert(k, s)
		_threats.insert(k, h)




static func _kind_danger(h: Vehicle) -> float:
	if h.is_tank():
		return 10.0

	if h.kind == Vehicle.Kind.BRADLEY or (h.kind == Vehicle.Kind.BMP and h.bmp_guns != null):
		return 7.0
	if h.is_ifv():
		return 4.0
	return 0.0


func _laid_on_us(h: Vehicle) -> bool:
	return h._auto_hull == v or h.attack_hull == v or h._ifv_hull == v


func _pick_primary(now: float) -> void :
	var was: = primary
	primary = _threats[0]
	primary_pos = primary.seen_at(v.team)
	primary_dist = v.global_position.distance_to(primary_pos)
	if primary != was:
		_fp_t = -1000000000.0
		if role == Role.FLANK:
			role = Role.LINE


func _note_damage(now: float) -> void :
	if _hp_prev >= 0.0 and v.hp < _hp_prev - 1.0:
		_hit_t = now
	_hp_prev = v.hp





func _set_face() -> void :
	if not (v.kind in Vehicle.NEUTRAL_STEER):
		return

	var t: Vehicle = null
	if _face_on != null and is_instance_valid(_face_on) and not _face_on.dead\
	and _threats.has(_face_on) and (_laid_on_us(_face_on) or _face_on == primary):
		t = _face_on
	if t == null:
		for h in _threats:
			if _laid_on_us(h):
				t = h
				break
	if t == null:
		t = primary
	_face_on = t
	if t == null:
		return
	var d: Vector3 = t.seen_at(v.team) - v.global_position
	d.y = 0.0
	if d.length_squared() < 1.0:
		return
	face = d.normalized()
	v.face_dir = face
	_owns_face = true


func _release_face() -> void :
	if _owns_face and v != null and is_instance_valid(v) and v.face_dir == face:
		v.face_dir = Vector3.INF
	_owns_face = false





func moving_on() -> bool:
	return mode == Mode.ENGAGE and role == Role.FLANK and step == Step.TO_FIRE\
	and primary != null and is_instance_valid(primary)\
	and not _has_flank_on(primary)



func watch_point() -> Vector3:
	if mode == Mode.IDLE or primary == null or not is_instance_valid(primary):
		return Vector3.INF
	return primary_pos









func reserving() -> bool:
	return mode != Mode.IDLE and primary != null and is_instance_valid(primary)\
	and _now() - _seen_t < RESERVE_FOR




func _band() -> Vector2:
	if v.kind == Vehicle.Kind.BRADLEY or (v.kind == Vehicle.Kind.BMP and v.bmp_guns != null):


		return Vector2(TOW_BAND.x, TOW_BAND.y * Vehicle.tow_reach() / Vehicle.TOW_REACH)
	return TANK_BAND


func _set_step(s: int, now: float) -> void :
	step = s
	_step_t = now


func _fight(now: float) -> void :
	var loaded: = v.duel_ready(0.0)
	var ready: = v.duel_ready(PREP)
	_sees = v.sees_hull(v.sight_point(), primary)
	stats.rays += 1
	if _sees:
		_seen_t = now
		primary.mark_seen(v.team, now)
		primary_pos = primary.global_position
		primary_dist = v.global_position.distance_to(primary_pos)
	var reach: = v.duel_reach()



	var close: = primary.is_tank() and primary_dist < _band().x * 0.62\
	and not _has_flank_on(primary) and role != Role.FLANK and _laid_on_us(primary)
	match step:
		Step.SCOOT:
			if not v.has_orders() or now - _step_t > 9.0:
				_set_step(Step.HIDDEN, now)
				_halt()
		Step.FIRING:
			if close:
				_to_fire(now)
			elif not _sees and now - _seen_t > 1.6:
				_to_fire(now)
			else:
				_halt()
		Step.TO_FIRE:
			if _sees and loaded and primary_dist <= reach and not close\
			and not moving_on():
				_set_step(Step.FIRING, now)
				stats.halts += 1
				_halt()
			elif not v.has_orders():
				if _sees and primary_dist <= reach:
					_set_step(Step.FIRING, now)
					_halt()
				else:
					_to_fire(now)
			elif now - _fp_t > FP_LIFE or (_fp_for != Vector3.INF
					and _fp_for.distance_to(primary_pos) > FP_DRIFT):
				_to_fire(now)
		_:


			if loaded and _sees and primary_dist <= reach and not close:
				_set_step(Step.FIRING, now)
				stats.halts += 1
				_halt()
			elif ready:
				_to_fire(now)
			elif _sees and hide != Vector3.INF and now - _fired_t < 12.0\
			and v.global_position.distance_to(hide) > 4.0:

				_go(hide)
				_set_step(Step.SCOOT, now)
			else:
				_halt()




func _to_fire(now: float) -> void :
	var stale: = fp == Vector3.INF or now - _fp_t > FP_LIFE\
	or (_fp_for != Vector3.INF and _fp_for.distance_to(primary_pos) > FP_DRIFT)\
	or ( not v.has_orders() and v.global_position.distance_to(fp) < 4.0)\
	or ( not fp_los and now - _fp_t > SEARCH_GAP * 2.0)
	if stale and now - _search_t >= SEARCH_GAP:
		if Engine.get_physics_frames() == _search_frame:
			return
		_search_frame = Engine.get_physics_frames()
		_search(now)
	if fp == Vector3.INF:
		return
	if not fp_los and _sees and primary_dist <= v.duel_reach():
		_set_step(Step.FIRING, now)
		_halt()
		return
	var here: = v.global_position
	var far: = here.distance_to(fp)





	if not fp_los and primary_dist <= v.duel_reach() and _blind_n < BLIND_BOUND:
		_set_step(Step.HIDDEN, now)
		_halt()
		return

	if far > BOUND and fp.distance_to(primary_pos) <= here.distance_to(primary_pos)\
	and not _window(now):
		_set_step(Step.HIDDEN, now)
		_halt()
		return
	_set_step(Step.TO_FIRE, now)



	if fp_pit != null and is_instance_valid(fp_pit) and fp_pit.vacant()\
	and fp_pit.fits(v.kind):
		stats["pits"] = int(stats.get("pits", 0)) + 1
		v.enter_pit(fp_pit)
		fp_pit = null
		_stand_down()
		return
	if far < 3.0:
		if _sees:
			_set_step(Step.FIRING, now)
			_halt()
		return
	_go(fp)





func _window(now: float) -> bool:
	for h in _threats:
		if _laid_on_us(h) and now - h.fired_at > EMPTY_FOR:
			return false
	return true




func on_fired() -> void :
	if mode == Mode.IDLE or not _eligible():
		return
	var now: = _now()
	_fired_t = now
	_last_fire = v.global_position
	stats.shots += 1
	var to: = _scoot_point()
	if to == Vector3.INF:
		return
	if to == hide:
		stats.hides += 1
	stats.scoots += 1
	_go(to)
	_set_step(Step.SCOOT, now)





func _scoot_point() -> Vector3:
	var here: = v.global_position
	if hide != Vector3.INF and here.distance_to(hide) < HIDE_REACH:
		return hide
	var to: = primary_pos - here if primary_pos != Vector3.INF else - v.global_transform.basis.z
	to.y = 0.0
	if to.length_squared() < 0.01:
		return Vector3.INF
	to = to.normalized()
	var side: = Vector3( - to.z, 0.0, to.x)
	var first: = _flank_side if role == Role.FLANK and _flank_side != 0.0\
	else (1.0 if randf() < 0.5 else -1.0)
	for s in [first, - first]:
		var p: Vector3 = here - to * (SCOOT * 0.62) + side * (SCOOT * 0.78 * float(s))
		if _drivable(p) and _straight(here, p):
			return p
	var back: = here - to * (SCOOT * 0.8)
	if _drivable(back) and _straight(here, back):
		return back
	return Vector3.INF





func _withdraw(now: float) -> void :
	var here: = v.global_position
	var away: = here - primary_pos
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = v.global_transform.basis.z
		away.y = 0.0
	away = away.normalized()
	if primary_dist > _band().y + 40.0 and not _laid_on_us(primary):
		_halt()
		return
	if step == Step.SCOOT and v.has_orders() and now - _step_t < 8.0:
		return
	for a in [0.0, 0.5, -0.5, 1.0, -1.0]:
		var p: = here + away.rotated(Vector3.UP, a) * 24.0
		if _drivable(p) and _straight(here, p):
			_go(p)
			_set_step(Step.SCOOT, now)
			return
	_halt()






func _evade(now: float) -> void :
	var laid: = false
	for h in _threats:
		if h.is_tank() and _laid_on_us(h):
			laid = true
			break
	if not laid:
		if step != Step.NONE and not v.has_orders():
			step = Step.NONE
		_release_face()
		return
	if step == Step.SCOOT and v.has_orders() and now - _step_t < 8.0:
		return
	var to: = _scoot_point()
	if to != Vector3.INF:
		_go(to)
		_set_step(Step.SCOOT, now)
		stats.scoots += 1


func _halt() -> void :
	if v.has_orders():
		v._tactics_issuing = true
		v.stop()
		v._tactics_issuing = false
	goal = Vector3.INF


func _go(p: Vector3) -> void :
	if goal != Vector3.INF and goal.distance_to(p) < 2.0 and v.has_orders():
		return
	v._tactics_issuing = true
	v.reverse_reach = REVERSE_REACH
	v.order_to(p)
	v._tactics_issuing = false
	goal = p




func _drivable(p: Vector3) -> bool:
	var m: TacticalMap = v.map
	if m == null:
		return true
	if not m.covers(p):
		return false
	if game.arena != null:
		var keep: float = game.arena.half - 10.0
		if absf(p.x) > keep or absf(p.z) > keep:
			return false
	return m.drive_clear(p, p)


func _straight(a: Vector3, b: Vector3) -> bool:
	var m: TacticalMap = v.map
	return m == null or not m.covers(a) or not m.covers(b) or m.drive_clear(a, b)



static func _off_nose(h: Vehicle, p: Vector3) -> float:
	var nose: = - h.global_transform.basis.z
	nose.y = 0.0
	var to: = p - h.global_position
	to.y = 0.0
	if nose.length_squared() < 0.0001 or to.length_squared() < 0.0001:
		return 0.0
	return nose.normalized().angle_to(to.normalized())


func _has_flank_on(h: Vehicle) -> bool:
	return h != null and is_instance_valid(h)\
	and _off_nose(h, v.global_position) > Vehicle.FRONT_ARC











func _search(now: float) -> void :
	var t0: = Time.get_ticks_usec()
	stats.searches += 1
	_search_t = now
	_fp_t = now
	_fp_for = primary_pos
	fp = Vector3.INF
	fp_los = false
	hide = Vector3.INF
	var here: = v.global_position
	var pp: = primary_pos
	var reach: = v.duel_reach()
	var band: = _band()
	var pnose: = Vector3.ZERO
	if is_instance_valid(primary):
		pnose = - primary.global_transform.basis.z
		pnose.y = 0.0
		if pnose.length_squared() > 0.0001:
			pnose = pnose.normalized()
	var at_fight: = anchor == Vector3.INF\
	or anchor.distance_to(pp) < reach + ENGAGE_MARGIN

	var mates: Array[Vector3] = []
	for o in game.vehicles:
		if o == v or o == null or not is_instance_valid(o) or o.dead\
		or o.team != v.team or o.heli != null:
			continue
		if o.global_position.distance_to(here) > 120.0:
			continue
		mates.append(o.global_position)
		var ot: ArmourTactics = o.tactics
		if ot != null and ot.goal != Vector3.INF:
			mates.append(ot.goal)
	var others: Array[Vector3] = []
	for i in range(1, mini(_threats.size(), 3)):
		others.append(_threats[i].seen_at(v.team))
	var rings: Array = FLANK_RINGS if role == Role.FLANK else SEARCH_RINGS


	var widen: = 1.0 + 0.5 * float(mini(_blind_n, 2))
	var cands: Array[Vector3] = []
	var scores: PackedFloat32Array = PackedFloat32Array()
	for ri in rings.size():
		var r: float = float(rings[ri]) * widen
		var n: = 1 if r <= 0.01 else SEARCH_BEARINGS
		for k in n:
			var a: = TAU * (float(k) + 0.5 * float(ri % 2)) / float(n)
			var p: = here + Vector3(cos(a), 0.0, sin(a)) * r
			p.y = 0.0
			if r > 0.01 and not _drivable(p):
				continue
			var s: = _score(p, here, pp, reach, band, pnose, at_fight, mates, others)
			var at: = scores.size()
			while at > 0 and s > scores[at - 1]:
				at -= 1
			scores.insert(at, s)
			cands.insert(at, p)

	var rk: = mini(cands.size(), 10)
	for i in rk:
		if _rocket_near(cands[i], 62.0):
			scores[i] -= 6.0

	for i in range(1, rk):
		var j: = i
		while j > 0 and scores[j] > scores[j - 1]:
			var ts: = scores[j]
			scores[j] = scores[j - 1]
			scores[j - 1] = ts
			var tp: = cands[j]
			cands[j] = cands[j - 1]
			cands[j - 1] = tp
			j -= 1
	var sight_h: = v.sight_point().y - v.global_position.y



	fp_pit = null
	var pit_c: = _pit_seats(here, pp, reach, band, pnose, at_fight, mates, others)
	var rays: = 0
	for e in pit_c:
		if rays >= 3:
			break
		var tp: TankPit = e[0]
		var seat: Vector3 = e[1]
		if scores.size() > 0 and float(e[2]) < scores[0] - 4.0:
			continue
		rays += 1
		var eye: = Vector3(seat.x, tp.aim_y(v.kind) + 0.3, seat.z)
		if v.sees_hull(eye, primary):
			fp = seat
			fp_los = true
			fp_pit = tp
			break
	var blind: Array[Vector3] = []
	for i in cands.size():
		if fp_pit != null or rays >= SEARCH_RAYS:
			break
		var p: = cands[i]
		rays += 1
		if v.sees_hull(p + Vector3.UP * sight_h, primary):
			fp = p
			fp_los = true
			break
		blind.append(p)
	if fp == Vector3.INF and not cands.is_empty():
		fp = cands[0]
		stats.fp_blind += 1
		_blind_n += 1
	elif fp != Vector3.INF:
		stats.fp += 1
		_blind_n = 0


	if fp != Vector3.INF and fp_los:
		var best: = - INF
		for p in blind:
			var s: = _hide_score(p, fp, pp)
			if s > best:
				best = s
				hide = p
		if hide == Vector3.INF:
			var hr: = 0
			for i in cands.size():
				if hr >= HIDE_RAYS:
					break
				var p: = cands[i]
				if p == fp or p.distance_to(fp) > HIDE_REACH or p.distance_to(fp) < 6.0:
					continue
				hr += 1
				if not v.sees_hull(p + Vector3.UP * sight_h, primary):
					var s: = _hide_score(p, fp, pp)
					if s > best:
						best = s
						hide = p
			rays += hr
	stats.rays += rays
	stats.search_us += Time.get_ticks_usec() - t0




var fp_pit: TankPit = null


const PIT_BONUS: = 5.0

const PIT_REACH: = 90.0







func _pit_seats(here: Vector3, pp: Vector3, reach: float, band: Vector2, 
		pnose: Vector3, at_fight: bool, mates: Array[Vector3], 
		others: Array[Vector3]) -> Array:
	var out: Array = []
	if TankPit.old or game == null:
		return out
	var list = game.get("pits")
	if list == null or (list as Array).is_empty():
		return out
	for t: TankPit in list:
		if not is_instance_valid(t) or t.team != v.team or not t.built\
		or not t.vacant() or not t.fits(v.kind):
			continue
		var seat: = t.seat_point(v.kind)
		seat.y = 0.0
		if seat.distance_to(here) > PIT_REACH:
			continue
		var to: = pp - t.global_position
		to.y = 0.0
		if to.length_squared() < 1.0 or t.axis().angle_to(to) > deg_to_rad(60.0):
			continue
		if to.length() > reach:
			continue
		var sc: = _score(seat, here, pp, reach, band, pnose, at_fight, mates, others)\
		+ PIT_BONUS
		var at: = out.size()
		while at > 0 and sc > float(out[at - 1][2]):
			at -= 1
		out.insert(at, [t, seat, sc])
	return out


func _hide_score(p: Vector3, from: Vector3, pp: Vector3) -> float:
	var d: = p.distance_to(from)
	if d > HIDE_REACH or d < 5.0:
		return - INF
	var s: = - absf(d - 12.0) * 0.3

	s += clampf(p.distance_to(pp) - from.distance_to(pp), -10.0, 10.0) * 0.4
	return s


func _score(p: Vector3, here: Vector3, pp: Vector3, reach: float, band: Vector2, 
		pnose: Vector3, at_fight: bool, mates: Array[Vector3], 
		others: Array[Vector3]) -> float:
	var s: = 0.0
	var off: = p - pp
	off.y = 0.0
	var d: = off.length()
	if d > reach:
		s -= (d - reach) * 0.5 + 8.0
	elif d < band.x:
		s -= (band.x - d) * 0.3
	elif d > band.y:
		s -= (d - band.y) * 0.1


	if pnose != Vector3.ZERO and d > 0.5:
		var ang: = pnose.angle_to(off / d)
		var w: = 1.0 if role == Role.FLANK else 0.35
		if ang > Vehicle.FRONT_ARC:
			s += 6.0 * w
		if ang > Vehicle.REAR_ARC:
			s += 4.0 * w
		if role == Role.FLANK and _flank_side != 0.0:
			var side: = pnose.cross(off / d).y
			if signf(side) == signf(_flank_side):
				s += 2.0


	for o in others:
		var to_p: = pp - p
		to_p.y = 0.0
		var to_o: = o - p
		to_o.y = 0.0
		if to_p.length_squared() > 0.01 and to_o.length_squared() > 0.01\
		and to_p.angle_to(to_o) > Vehicle.FRONT_ARC:
			s -= 3.0
		if to_o.length() < band.x * 0.6:
			s -= 2.0
	s -= p.distance_to(here) * (0.03 if role == Role.FLANK else 0.07)
	if not at_fight:
		var over: = p.distance_to(anchor) - LEASH
		if over > 0.0:
			s -= over * 0.1
	for m in mates:
		var md: = p.distance_to(m)
		if md < SPACING:
			s -= (SPACING - md) * 0.4
	if _last_fire != Vector3.INF and p.distance_to(_last_fire) < 9.0:
		s -= 4.0
	return s


func _rocket_near(p: Vector3, r: float) -> bool:
	if not game.has_method("enemies_near_into"):
		return false
	var men: Array = game.enemies_near_into(v.team, p, r, _near)
	for s in men:
		if s == null or not is_instance_valid(s) or s.dead or s.downed:
			continue
		if s.rockets > 0 and s.global_position.distance_to(p) < r:
			return true
	return false






func _update_role(now: float) -> void :
	if now - _role_t < 2.0:
		return
	_role_t = now
	if role == Role.FLANK:
		if primary == null or now - _role_since > FLANK_TIME\
		or _has_flank_on(primary) or mode != Mode.ENGAGE:
			role = Role.LINE
			_fp_t = -1000000000.0
		return
	if mode != Mode.ENGAGE or primary == null or not primary.is_tank()\
	or v.hp < v.max_hp() * 0.5 or not v.is_tank():
		return


	if _has_flank_on(primary) or primary_dist > v.duel_reach():
		return
	var mates: = 0
	var best: Vehicle = v
	var best_off: = _off_nose(primary, v.global_position)
	for o in game.vehicles:
		if o == v or o == null or not is_instance_valid(o) or o.dead\
		or o.team != v.team or o.tactics == null:
			continue
		var ot: ArmourTactics = o.tactics
		if ot.mode != Mode.ENGAGE or ot.primary != primary:
			continue
		if ot.role == Role.FLANK:
			return
		mates += 1
		var off: = _off_nose(primary, o.global_position)
		if off > best_off + 0.01 or (absf(off - best_off) <= 0.01
				and o.get_instance_id() < best.get_instance_id()):
			best = o
			best_off = off
	if mates < 1 or best != v:
		return
	role = Role.FLANK
	_role_since = now
	var pn: = - primary.global_transform.basis.z
	pn.y = 0.0
	var off_v: = v.global_position - primary.global_position
	off_v.y = 0.0
	_flank_side = signf(pn.cross(off_v).y)
	if _flank_side == 0.0:
		_flank_side = 1.0
	_fp_t = -1000000000.0
	_search_t = -1000000000.0
	stats.flanks += 1






func _maybe_smoke(now: float) -> void :
	if not smoke_on or smoke_left <= 0 or now - _smoke_t < SMOKE_GAP:
		return
	var up = game.get("smokes")
	if up is Array and (up as Array).size() >= SMOKE_CAP:
		return
	if now - _hit_t > 2.0:
		return
	var laid: = 0
	for h in _threats:
		if _laid_on_us(h):
			laid += 1
	if laid == 0:
		return
	if v.hp >= v.max_hp() * 0.6 and laid < 2 and mode != Mode.WITHDRAW:
		return
	_fire_smoke(now)




static func salvo(g: Node, hull: Vehicle, to: Vector3) -> void :


	var takes: = SmokeCloud.deal_takes(3, hull.global_position) if not TroopBay.old_screen\
	else PackedInt32Array([-1, -1, -1])



	var pts: Array = []
	for k in 3:
		var p: = hull.global_position + to.rotated(Vector3.UP, float(k - 1) * SMOKE_SPREAD)\
		* SMOKE_OUT
		p.y = 0.0
		pts.append(p)
	if DISCHARGERS.old or DISCHARGERS.fire(g, hull, pts, takes) == 0:
		for k in 3:
			var p: Vector3 = pts[k]
			var c: = SmokeCloud.new()
			g.add_child(c)
			c.ignite(p, hull.team, takes[k])
			if g.has_method("register_smoke"):
				g.register_smoke(c)
			NetVehicles.smoked(g, p, hull.team, takes[k])
		if g.has_method("on_sound"):
			g.on_sound(null, hull.global_position, Game.Sfx.BOUNCE)


func _fire_smoke(now: float) -> void :
	smoke_left -= 1
	_smoke_t = now
	stats.smokes += 1
	var to: = face if face != Vector3.INF else - v.global_transform.basis.z
	to.y = 0.0
	if to.length_squared() < 0.01:
		return
	salvo(game, v, to.normalized())

	var p2: = _scoot_point()
	if p2 != Vector3.INF:
		_go(p2)
		_set_step(Step.SCOOT, now)





func _log_tick(now: float) -> void :
	if not log_on or now < _log_next:
		return
	_log_next = now + 10.0
	var eng: = 0
	var wd: = 0
	var fl: = 0
	for o in game.vehicles:
		if o == null or not is_instance_valid(o) or o.dead or o.tactics == null:
			continue
		var t: ArmourTactics = o.tactics
		if t.mode == Mode.ENGAGE:
			eng += 1
		elif t.mode == Mode.WITHDRAW:
			wd += 1
		if t.role == Role.FLANK:
			fl += 1
	print(summary(eng, wd, fl))


static func summary(eng: = -1, wd: = -1, fl: = -1) -> String:
	if stats.is_empty():
		reset_stats()
	var n: int = stats.hull_shots
	var med: = 0.0
	if not shot_ranges.is_empty():
		var s: = shot_ranges.duplicate()
		s.sort()
		med = s[s.size() / 2]
	var faces: = [0, 0, 0]
	for f in shot_faces:
		faces[clampi(f, 0, 2)] += 1
	var us: = float(stats.search_us) / maxf(float(stats.searches), 1.0)
	return ("[tanks] eng=%d wd=%d flank=%d hullshots=%d rng=%.0f/%.0f plate=%d/%d/%d"
		+ " fp=%d blind=%d scoot=%d hide=%d flanks=%d smoke=%d withdraw=%d"
		+ " absorb=%d transit=%d standoff=%d pits=%d search=%d@%.0fus") % [
		eng, wd, fl, n, float(stats.hull_range_sum) / maxf(float(n), 1.0), med, 
		faces[0], faces[1], faces[2], stats.fp, stats.fp_blind, stats.scoots, 
		stats.hides, stats.flanks, stats.smokes, stats.withdraws, stats.absorbed, 
		stats.transits, stats.standoffs, int(stats.get("pits", 0)), stats.searches, us]
