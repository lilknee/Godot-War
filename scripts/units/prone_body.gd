class_name ProneBody
extends RefCounted






















































enum Phase{UP, GOING_DOWN, DOWN, GETTING_UP}



enum Posture{PRONE, RECLINED}
enum Move{NONE, CRAWL, BACK, CREEP}
enum Style{KNEEL, CROUCH, COMBAT, DIVE, SPRINT}
enum Exit{CROUCH, KNEEL, RUSH}




const CRAWL_RATE: = Vector2(0.96, 1.1)
const CRAWL_URGENT: = 1.3


const CRAWL_TURN: = 0.5

const CRAWL_STOP_TURN: = 1.05

const CRAWL_ARRIVE: = 0.42


const CHEST_ALONG: = 0.42


const TURN_MIN: = 0.42

const ACT_IN: = 0.16
const ACT_OUT: = 0.24
const ACT_X: = 0.2








const JOIN_STRETCH: = 1.5
const JOIN_MIN: = 0.12

const UP_FADE: = 0.34





const RUSH_RATE: = Vector2(1.0, 1.1)


const UP_COPY_FROM: = 0.06




const MIN_DOWN: = Vector2(1.6, 2.6)


const RELOAD_SLOW: = 1.45

const ROOM_AHEAD: = 1.05
const ROOM_BEHIND: = 0.95

const ROLL_ROOM: = 1.45



const RECLINE_SWING: = 1.6
const RECLINE_SWING_MAX: = 1.3

const RECLINE_TURN_MIN: = 0.3

const LOW_AT: = 0.45











const PANIC_RATE: = 0.34
const PANIC_ROLL_RATE: = 0.3
const PANIC_RATE_MAX: = 1.5
var panic: = 0.0

var s: Soldier = null
var phase: = Phase.UP
var posture: = Posture.PRONE
var move: = Move.NONE


var tree: = 0.0

var clip: FluidTake = null
var clip_phase: = 0.0
var slot: = 0

var fade_clip: FluidTake = null
var fade_phase: = 0.0

var xf: = 1.0

var act_w: = 0.0

var low: = 0.0

var carry: = ProneAnim.Carry.BOTH

var lean: = 0.0
var lean_axis: = Vector3.ZERO

var _act_role: = -1


var wounded_rate: = 1.0
var _act_rate: = 1.0
var _act_fast: = 1.0
var _act_knee: = 1.0
var _act_end: = 1.0
var _act_in: = ACT_IN
var _act_out: = ACT_OUT
var _act_w_to: = 0.0
var _act_prev: = 0.0
var _act_yaw_k: = 1.0


var _act_travel_k: = 1.0
var _act_then: = ""
var _xf_time: = ACT_X
var _fade_rate: = 0.0
var _fade_loop: = false
var _style: = Style.KNEEL
var _exit: = Exit.CROUCH
var _momentum: = Vector3.ZERO
var _decel: = 7.0


var _plant: = 0.0
var _drop_t: = 0.0
var _turn_down: = 0.0





const DROP_SLEW_RISE: = 0.15
var _slew_rate: = 0.0
var _down_t: = 0.0
var _min_down: = 2.0
var _seq: = 0
var _name_hash: = 0
var _pending_down: = false

var _pending_recline: = false
var _pending_wait: = 0
var _tick_dt: = 1.0 / 60.0
var _pending_urgency: = 0.0
var _pending_face: = Vector3.ZERO
var _crawl_rate: = 1.0
var _crawl_urgency: = 0.0
var _crawl_entry: = 0.0
var _stop_match: = 0.0
var _back_style: = Move.BACK
var _reload_total: = 1.0
var _threw: = false
var _throw_release: = 0.62
var _settle_shuffle: = false
var _hit_cd: = 0.0
var _lean_to: = 0.0
var _resume_after_turn: = false
var _stopping: = false



var lean_slide: = Soldier.PRONE_LEAN_SLIDE
var _lean_prev: = 0.0

var rolls: = 0


func _init(body: Soldier) -> void :
	s = body
	_name_hash = absi(hash(String(body.name)))
	_deal_man()
	var crawl: = ProneAnim.take("crawl")
	var idle: = ProneAnim.take("idle")
	var stop: = ProneAnim.take("crawl_stop")
	if crawl != null and idle != null:
		_crawl_entry = crawl.best_phase(idle.feature_at(0.0))
	if crawl != null and stop != null:
		_stop_match = crawl.best_phase(stop.feature_at(0.0))
	var thr: = ProneAnim.take("throw")
	if thr != null:
		_throw_release = release_phase(thr)



func _deal(k: int) -> float:
	var h: = absi(hash([_name_hash, _seq, k]))
	return float(h % 10007) / 10006.0


func _deal_man() -> void :
	var h: = _name_hash
	_crawl_rate = lerpf(CRAWL_RATE.x, CRAWL_RATE.y, float(h % 997) / 996.0)
	_back_style = Move.CREEP if (h / 7) % 3 == 0 else Move.BACK
	_min_down = lerpf(MIN_DOWN.x, MIN_DOWN.y, float((h / 13) % 101) / 100.0)




static func release_phase(c: FluidTake) -> float:
	var best: = 0.6
	var top: = - INF
	for k in FluidTake.SAMPLES:
		var p: = float(k) / float(FluidTake.SAMPLES - 1)
		if p < 0.3 or p > 0.9:
			continue
		var y: = c.hand_at(1, p).y
		if y > top:
			top = y
			best = p
	return clampf(best + 0.035, 0.0, 0.95)






func active() -> bool:
	return phase != Phase.UP or _pending_down


func lying() -> bool:
	return phase == Phase.DOWN



func settled() -> bool:
	return phase == Phase.DOWN and move == Move.NONE\
	and (clip == null or act_w < 0.05 or _act_role == ProneAnim.Role.SHUFFLE
		or _act_role == ProneAnim.Role.RECLINED)


func can_fire() -> bool:
	if phase != Phase.DOWN or move != Move.NONE or s.throwing:
		return false
	if clip == null or act_w < 0.25 or _act_role == ProneAnim.Role.RECLINED:
		return true
	return _act_role == ProneAnim.Role.SHUFFLE and act_w < 0.6


func can_aim() -> bool:
	return phase == Phase.DOWN and move == Move.NONE and not s.reloading\
	and (clip == null or act_w < 0.6 or _act_role == ProneAnim.Role.SHUFFLE
		or _act_role == ProneAnim.Role.RECLINED)



func reclined() -> bool:
	return posture == Posture.RECLINED and phase != Phase.UP


func crawling() -> bool:
	return phase == Phase.DOWN and move != Move.NONE







func on_route() -> bool:
	return phase == Phase.DOWN and (move != Move.NONE
		or (_resume_after_turn and s.path_index < s.path.size()))


func rolling() -> bool:
	return clip != null and _act_role == ProneAnim.Role.ROLL and act_w > 0.05


func down_for() -> float:
	return _down_t if phase == Phase.DOWN else 0.0



func may_rise() -> bool:
	return phase == Phase.DOWN and _down_t >= _min_down








func room_to_lie(f: Vector3) -> bool:
	var flat: = Vector3(f.x, 0.0, f.z)
	if flat.length_squared() < 0.0001:
		return false
	flat = flat.normalized()
	var space: = s.get_world_3d().direct_space_state
	var o: = s.global_position + Vector3.UP * 0.22
	for pair in [[flat, ROOM_AHEAD], [ - flat, ROOM_BEHIND]]:
		var q: = PhysicsRayQueryParameters3D.create(o, 
			o + (pair[0] as Vector3) * float(pair[1]), Soldier.LAYER_WORLD, [s.get_rid()])
		q.collide_with_areas = false
		if not space.intersect_ray(q).is_empty():
			return false
	return s.prone_ground_ok(flat)











func lie_facing(want: Vector3) -> Vector3:
	var f: = Vector3(want.x, 0.0, want.z)
	if f.length_squared() < 0.0001:
		f = - s.global_transform.basis.z
		f.y = 0.0
	if f.length_squared() < 0.0001:
		f = Vector3.FORWARD
	f = f.normalized()
	var others: Array = []
	if s.game != null and s.game.has_method("near"):
		others = s.game.near(s.global_position, BODY_AHEAD + BODY_BEHIND + 1.0)
	var best: = Vector3.ZERO
	var best_clear: = -1.0
	_lunge = 0.0
	for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.57, -1.57]:
		var g: Vector3 = f.rotated(Vector3.UP, a)
		if not room_to_lie(g):
			continue
		var c: = _clearance_at(s.global_position, g, others)
		if c >= BODY_CLEAR:
			return g
		if c > best_clear:
			best_clear = c
			best = g
	if others.is_empty() or best == Vector3.ZERO:
		return best


	var lunge_to: = Vector3.ZERO
	for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.57, -1.57]:
		var g: Vector3 = f.rotated(Vector3.UP, a)
		if not _room_ahead(g, LUNGE + ROOM_AHEAD)\
		or not s.prone_ground_ok(g, s.global_position + g * LUNGE):
			continue
		var c: = _clearance_at(s.global_position + g * LUNGE, g, others)
		if c > best_clear + 0.1:
			best_clear = c
			lunge_to = g
			if c >= BODY_CLEAR:
				break
	if lunge_to != Vector3.ZERO:
		_lunge = LUNGE
		if not TickCrew.phase or TickCrew.tally(&"ProneBody.lunges"):
			lunges += 1
		return lunge_to



	if best_clear < CROWD_MIN:
		if not TickCrew.phase or TickCrew.tally(&"ProneBody.crowd_refusals"):
			crowd_refusals += 1
		return Vector3.ZERO
	if best_clear < BODY_CLEAR:
		if not TickCrew.phase or TickCrew.tally(&"ProneBody.tight"):
			tight += 1
	return best



const LUNGE: = 0.9
var _lunge: = 0.0

static var lunges: = 0
static var crowd_refusals: = 0
static var tight: = 0


func _room_ahead(f: Vector3, dist: float) -> bool:
	var o: = s.global_position + Vector3.UP * 0.22
	var q: = PhysicsRayQueryParameters3D.create(o, o + f * dist, Soldier.LAYER_WORLD, 
		[s.get_rid()])
	q.collide_with_areas = false
	return s.get_world_3d().direct_space_state.intersect_ray(q).is_empty()




const BODY_AHEAD: = 0.95
const BODY_BEHIND: = 0.8


const BODY_CLEAR: = 0.55


const CROWD_MIN: = 0.3




func lying_axis() -> Vector3:
	if _pending_down and _pending_face != Vector3.ZERO:
		return _pending_face
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD


func _clearance_at(p: Vector3, f: Vector3, others: Array) -> float:
	var a: = Vector2(p.x, p.z) - Vector2(f.x, f.z) * BODY_BEHIND
	var b: = Vector2(p.x, p.z) + Vector2(f.x, f.z) * BODY_AHEAD
	var best: = INF
	for o in others:
		if o == s or not is_instance_valid(o) or not (o is Soldier):
			continue
		var m: Soldier = o
		if m.below != s.below or m.carrier != null:
			continue
		var q: = Vector2(m.global_position.x, m.global_position.z)
		if q.distance_squared_to(Vector2(p.x, p.z)) > 9.0:
			continue
		var d: float
		var down: = m.dead or m.downed or (m.prone != null and m.prone.active())
		if down:


			var mf: = m.prone.lying_axis() if m.prone != null and m.prone.active()\
			else - m.global_transform.basis.z
			var mf2: = Vector2(mf.x, mf.z)
			mf2 = mf2.normalized() if mf2.length_squared() > 0.0001 else Vector2(0, -1)
			d = _seg_seg(a, b, q - mf2 * BODY_BEHIND, q + mf2 * BODY_AHEAD)
		else:
			d = _point_seg(q, a, b)
		best = minf(best, d)
	return best


static func _point_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return p.distance_to(a)
	return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))


static func _seg_seg(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> float:
	var r: = b - a
	var q: = d - c
	var den: = r.cross(q)
	if absf(den) > 1e-06:
		var t: = (c - a).cross(q) / den
		var u: = (c - a).cross(r) / den
		if t >= 0.0 and t <= 1.0 and u >= 0.0 and u <= 1.0:
			return 0.0
	return minf(minf(_point_seg(a, c, d), _point_seg(b, c, d)), 
		minf(_point_seg(c, a, b), _point_seg(d, a, b)))



func right() -> Vector3:
	var r: = s.global_transform.basis.x
	r.y = 0.0
	return r.normalized() if r.length_squared() > 0.0001 else Vector3.RIGHT


func room_to_roll(side: int) -> bool:
	var dir: = right() * float(side)
	var fwd: = - s.global_transform.basis.z
	fwd.y = 0.0
	var space: = s.get_world_3d().direct_space_state
	for along: float in [-0.5, 0.2, 0.7]:
		var o: Vector3 = s.global_position + Vector3.UP * 0.22 + fwd * along
		var q: = PhysicsRayQueryParameters3D.create(o, o + dir * ROLL_ROOM, 
			Soldier.LAYER_WORLD, [s.get_rid()])
		q.collide_with_areas = false
		if not space.intersect_ray(q).is_empty():
			return false


	return s.prone_ground_ok(fwd, s.global_position + dir * ROLL_TRAVEL)



const ROLL_TRAVEL: = 1.15







func go_down(urgency: float, face: = Vector3.ZERO) -> bool:
	if phase == Phase.DOWN or phase == Phase.GOING_DOWN or _pending_down:
		return true
	if not ProneAnim.ready() or not s.may_go_prone():
		return false
	var want: = face if face != Vector3.ZERO else - s.global_transform.basis.z
	var f: = lie_facing(want)
	if f == Vector3.ZERO:
		return false
	if phase == Phase.GETTING_UP:


		_up_now()
	_pending_down = true
	_pending_wait = 0
	_pending_urgency = clampf(urgency, 0.0, 1.0)
	_pending_face = f
	if s._pose != null and s._anim_on:
		s._pose.request_snapshot()
	return true












func go_recline(face: Vector3, urgency: = 0.8, turn: = 0.0) -> bool:
	if not ProneAnim.can_recline() or posture == Posture.RECLINED and phase != Phase.UP:
		return phase == Phase.GOING_DOWN or phase == Phase.DOWN
	var f: = Vector3(face.x, 0.0, face.z)
	if f.length_squared() < 0.0001:
		return false
	f = f.normalized()
	if phase == Phase.DOWN:


		if move != Move.NONE or s.reloading or s.throwing or rolling():
			return false
		var c: = ProneAnim.take("prone_recline")
		if c == null:
			return false
		_seq += 1
		posture = Posture.RECLINED
		phase = Phase.GOING_DOWN
		_lean_to = 0.0


		s.desired_facing = f
		_turn_down = 0.0
		_start_act(c, 0.0, _panicked(lerpf(1.02, 1.16, _deal(50)) + urgency * 0.12, 
			PANIC_RATE), "reclined", 0.12)


		_act_yaw_k = 1.0
		if turn > 0.0 and c.yaw_total > 0.1:
			_act_yaw_k = clampf(turn / c.yaw_total, RECLINE_TURN_MIN, 1.0)
		return true
	if phase != Phase.UP or _pending_down or not s.may_go_prone():
		return false

	if not _room_ahead(f, 1.0) or not _room_ahead( - f, 0.9) or not s.prone_ground_ok(f):
		return false
	_pending_down = true
	_pending_recline = true
	_pending_wait = 0
	_pending_urgency = clampf(urgency, 0.0, 1.0)
	_pending_face = f
	if s._pose != null and s._anim_on:
		s._pose.request_snapshot()
	return true


func _begin_recline(urgency: float, face: Vector3, faded: bool) -> void :
	_seq += 1

	var right_leg: = _deal(51) >= 0.5
	var key: = "recline_r" if right_leg else "recline"
	if s.crouch_amount < 0.45:
		key = "recline_stand_r" if right_leg else "recline_stand"
	var c: = ProneAnim.take(key)
	if c == null:
		c = ProneAnim.take("recline")
	if c == null:
		return
	_style = Style.COMBAT
	posture = Posture.RECLINED
	var v: = Vector3(s._planar_velocity.x, 0.0, s._planar_velocity.z)



	_momentum = v * lerpf(0.35, 0.6, panic)
	_decel = lerpf(9.0, 6.0, panic)
	_plant = 0.0
	_turn_down = 4.5
	_drop_t = 0.0
	s.halt()
	s.stop_aiming()
	s.desired_facing = face
	_end_freeze()
	phase = Phase.GOING_DOWN
	move = Move.NONE
	tree = 1.0
	_clear_slots()


	_start_act(c, lerpf(0.0, 0.06, _deal(52)) + 0.08 * panic, 
		_panicked(lerpf(0.94, 1.08, _deal(53)) + urgency * 0.1, PANIC_RATE), "reclined", 0.0)
	_turn_down = 4.5 * (1.0 + 0.5 * panic)
	act_w = 1.0
	xf = 1.0
	low = maxf(low, 0.15)
	_settle_shuffle = false
	_down_t = 0.0
	rolls = 0
	if faded and s._pose != null:
		s._pose.start_snapshot_fade(lerpf(0.14, 0.2, _deal(54)) * (1.0 - 0.25 * panic), 
			true, true, true, SoldierPose.SNAP_SMOOTH)
	s.on_prone_change(true)




func _panicked(rate: float, by: float) -> float:
	if panic <= 0.0:
		return rate
	return maxf(rate, minf(rate * (1.0 + by * clampf(panic, 0.0, 1.0)), PANIC_RATE_MAX))




static func _join(t: float) -> float:
	return maxf(t * JOIN_STRETCH, JOIN_MIN) if BodyTempo.joins_on else t





static func ease_w(w: float) -> float:
	return smoothstep(0.0, 1.0, w) if BodyTempo.joins_on else w



func _settle_reclined() -> void :
	_finish_down()
	posture = Posture.RECLINED
	s.desired_facing = - s.global_transform.basis.z
	var idle: = ProneAnim.take("recline_idle")
	if idle == null:
		_act_w_to = 0.0
		return
	_start_act(idle, _deal(55), lerpf(0.9, 1.1, _deal(56)), "", 0.16)




func get_up(urgency: = 0.4, run: = false) -> void :
	if ProneTactics.log_on and _pending_down and phase == Phase.UP:
		var st: = get_stack()
		var who: = []
		for i in range(1, mini(st.size(), 6)):
			who.append("%s:%d" % [str(st[i].function), int(st[i].line)])
		print("[pronelog] %s BODY drop called off before it began, by %s" % [s.name, 
			" < ".join(who)])
	_pending_down = false
	_landing_path = PackedVector3Array()
	if phase == Phase.UP:
		panic = 0.0
	if phase == Phase.UP or phase == Phase.GETTING_UP:
		return
	if ProneTactics.log_on:
		var st: = get_stack()
		var who: = []
		for i in range(1, mini(st.size(), 5)):
			who.append("%s:%d" % [str(st[i].function), int(st[i].line)])
		print("[pronelog] %s BODY get_up urg %.2f run %s by %s" % [s.name, urgency, 
			run, " < ".join(who)])
	if phase == Phase.GOING_DOWN:
		_finish_down()
	_halt_move()
	_lean_to = 0.0
	_seq += 1
	if posture == Posture.RECLINED:

		var rc: = ProneAnim.take("recline_up")
		_exit = Exit.CROUCH
		if rc == null:
			_up_now()
			return
		phase = Phase.GETTING_UP
		_start_act(rc, 0.0, lerpf(1.0, 1.14, _deal(57)) + urgency * 0.25, "up", 0.12)
		return
	var key: = "to_crouch"
	var rate: = 1.0
	var end_at: = 1.0
	if run and urgency > 0.45:
		_exit = Exit.RUSH
		rate = lerpf(RUSH_RATE.x, RUSH_RATE.y, _deal(1)) if BodyTempo.joins_on\
		else lerpf(1.42, 1.62, _deal(1))
		end_at = lerpf(0.76, 0.82, _deal(2))
	else:
		_exit = Exit.KNEEL if _deal(3) < 0.5 else Exit.CROUCH
		key = "to_kneel" if _exit == Exit.KNEEL else "to_crouch"
		rate = lerpf(1.0, 1.14, _deal(4)) + urgency * 0.22
	var c: = ProneAnim.take(key)
	if c == null:
		_up_now()
		return
	phase = Phase.GETTING_UP
	_start_act(c, 0.0, rate, "up", 0.14)
	_act_end = end_at




func crawl(p: PackedVector3Array, urgency: = 0.3, back: = false) -> void :
	if phase != Phase.DOWN or p.is_empty() or posture == Posture.RECLINED:
		return
	_crawl_urgency = clampf(urgency, 0.0, 1.0)
	var want: = _back_style if back else Move.CRAWL
	if not back:



		var dir: = _leg_dir(p)
		var f: = - s.global_transform.basis.z
		f.y = 0.0
		if dir != Vector3.ZERO and f.length_squared() > 0.0001\
		and absf(f.normalized().signed_angle_to(dir, Vector3.UP)) > CRAWL_STOP_TURN:
			if move != Move.NONE:
				_stop_move()
			s.path = p
			s.path_index = 0
			s.desired_facing = dir
			_resume_after_turn = true
			return
	s.path = p
	s.path_index = 0


	_resume_after_turn = false
	if move == want and not _stopping:
		return
	_stopping = false
	_start_move(want)




func _leg_dir(p: PackedVector3Array) -> Vector3:
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	var chest: = s.global_position + (f.normalized() * CHEST_ALONG if f.length_squared() > 0.0001 else Vector3.ZERO)
	for w: Vector3 in p:
		var to: = w - chest
		to.y = 0.0
		if to.length() > 0.6:
			return to.normalized()
	return Vector3.ZERO


func stop_crawl() -> void :
	_landing_path = PackedVector3Array()
	if move != Move.NONE:
		_stop_move()




var _landing_path: = PackedVector3Array()
var _landing_urgency: = 0.3


func landing_pending() -> bool:
	return not _landing_path.is_empty()


func crawl_on_landing(p: PackedVector3Array, urgency: = 0.3) -> void :
	_landing_path = p
	_landing_urgency = clampf(urgency, 0.0, 1.0)




func roll(side: int, urgency: = 0.5) -> bool:
	if phase != Phase.DOWN or move != Move.NONE or s.reloading or s.throwing\
	or posture == Posture.RECLINED:
		return false
	if clip != null and act_w > 0.05 and _act_role != ProneAnim.Role.SHUFFLE:
		return false
	if not room_to_roll(side):
		return false
	_seq += 1
	var fast: = urgency > 0.5 or _deal(5) < 0.35 or panic > 0.3
	var key: = ("roll_r" if side > 0 else "roll_l") + ("_fast" if fast else "")
	var c: = ProneAnim.take(key)
	if c == null:
		return false
	rolls += 1


	_start_act(c, 0.0, _panicked(lerpf(0.96, 1.12, _deal(6)) + (0.1 if fast else 0.0), 
		PANIC_ROLL_RATE), "idle", ACT_IN * (1.0 - 0.4 * panic))
	if panic > 0.0:
		_act_out = ACT_OUT * (1.0 - 0.4 * panic)
	return true







const ROLL_BACK_AT: = 0.5

func roll_from_back(side: int) -> bool:
	var c: = ProneAnim.take(("roll_r" if side > 0 else "roll_l") + "_fast")
	if c == null or phase != Phase.DOWN:
		return false
	_seq += 1
	rolls += 1
	_start_act(c, ROLL_BACK_AT, lerpf(0.85, 0.95, _deal(6)) * wounded_rate, "idle", 0.0)
	return true



func on_hit() -> void :
	if phase != Phase.DOWN or _hit_cd > 0.0 or posture == Posture.RECLINED:
		return
	if clip != null and act_w > 0.3 and (_act_role == ProneAnim.Role.ROLL
			or _act_role == ProneAnim.Role.THROW or _act_role == ProneAnim.Role.UP
			or _act_role == ProneAnim.Role.DOWN or _act_role == ProneAnim.Role.HIT):
		return
	var c: = ProneAnim.take("hit")
	if c == null:
		return
	if move != Move.NONE:
		_halt_move()
	_seq += 1
	_hit_cd = 0.9
	_start_act(c, 0.0, lerpf(1.0, 1.18, _deal(7)), "idle", 0.07)



func set_lean(axis: Vector3, amount: float) -> void :
	if posture == Posture.RECLINED:
		_lean_to = 0.0
		return
	if amount > 0.001 and axis.length_squared() > 0.001:
		lean_axis = axis.normalized()
	var side: = 0.0
	if lean_axis != Vector3.ZERO:
		side = signf(lean_axis.dot(right()))
		if side == 0.0:
			side = 1.0
	_lean_to = clampf(amount, 0.0, 1.0) * side





func tick(delta: float) -> void :




	if Soldier.tick_fold and phase == Phase.UP and not _pending_down and clip == null\
	and fade_clip == null and lean == 0.0 and low == 0.0 and _hit_cd <= 0.0:
		_tick_dt = delta
		return
	_tick_dt = delta
	_hit_cd = maxf(0.0, _hit_cd - delta)
	if _pending_down:
		_pending_wait += 1
		var copied: bool = s._pose == null or not s._anim_on or s._pose.snap_ready
		if copied or _pending_wait > 4:
			_pending_down = false
			if _pending_recline:
				_pending_recline = false
				_begin_recline(_pending_urgency, _pending_face, copied and s._anim_on)
			else:
				_begin_down(_pending_urgency, _pending_face, copied and s._anim_on)
	if freeze_guard and clip == null\
	and (phase == Phase.GOING_DOWN or phase == Phase.GETTING_UP):
		_stranded()
	if phase == Phase.DOWN:
		_down_t += delta
		if not _landing_path.is_empty() and (clip == null or act_w < 0.3):
			var lp: = _landing_path
			_landing_path = PackedVector3Array()
			crawl(lp, _landing_urgency, false)
		_tick_down_acts()
		resume_if_turned()
	lean = move_toward(lean, _lean_to if settled() else 0.0, delta / 0.35)
	_advance_acts(delta)
	_advance_low(delta)




	if phase == Phase.GETTING_UP and clip != null and s._pose != null and s._anim_on\
	and clip_phase >= _act_end - UP_COPY_FROM - _act_rate * delta * 2.0:
		s._pose.request_snapshot()




func _tick_down_acts() -> void :
	if posture == Posture.RECLINED:


		var rf: = - s.global_transform.basis.z
		rf.y = 0.0
		var rw: = s.desired_facing
		rw.y = 0.0
		if rw.length_squared() > 0.0001 and rf.length_squared() > 0.0001:
			var ra: = rf.normalized().signed_angle_to(rw.normalized(), Vector3.UP)
			if absf(ra) > TURN_MIN and absf(ra) < RECLINE_SWING_MAX:
				s.rotate_y(clampf(ra, - RECLINE_SWING * _tick_dt, RECLINE_SWING * _tick_dt))
		return
	var free: = move == Move.NONE and (clip == null or act_w < 0.05
		or _act_role == ProneAnim.Role.SHUFFLE or _act_role == ProneAnim.Role.FIRE)


	if s.reloading and free and _act_role != ProneAnim.Role.RELOAD:
		var c: = ProneAnim.take("reload")
		if c != null:
			_reload_total = maxf(s._reload_t, 0.4)
			_start_act(c, 0.0, 1.0, "idle", 0.2)
			_act_out = 0.3
			return


	if s.throwing and _act_role != ProneAnim.Role.THROW and move == Move.NONE:
		var t: = ProneAnim.take("throw")
		if t == null:
			s._release_grenade()
			s.throwing = false
			return
		_seq += 1
		_threw = false
		_start_act(t, 0.04, lerpf(1.18, 1.32, _deal(8)), "idle", 0.12)
		return
	if not free:
		return

	if s.jammed():
		return

	var f: = - s.global_transform.basis.z
	f.y = 0.0
	var want: = s.desired_facing
	want.y = 0.0
	if want.length_squared() > 0.0001 and f.length_squared() > 0.0001:
		var ang: = f.normalized().signed_angle_to(want.normalized(), Vector3.UP)
		if absf(ang) > TURN_MIN:
			_turn(ang)
			return
	if _settle_shuffle:
		_settle_shuffle = false
		var sh: = ProneAnim.take("shuffle_l" if _deal(9) < 0.5 else "shuffle_r")
		if sh != null:
			_start_act(sh, 0.0, lerpf(1.05, 1.3, _deal(10)), "idle")





func _turn(ang: float) -> void :
	var c: = ProneAnim.take("turn_l" if ang > 0.0 else "turn_r")
	if c == null or absf(c.yaw_total) < 0.1:
		s.rotate_y(clampf(ang, -0.4, 0.4))
		return
	_seq += 1



	var per: = absf(c.yaw_total) * 1.2
	var n: = maxi(1, ceili(absf(ang) / per))

	var hurry: = 1.0 + (0.18 * _crawl_urgency if _resume_after_turn else 0.0)

	_start_act(c, 0.0, _panicked(minf(lerpf(1.0, 1.16, _deal(11)) * hurry, GaitAnim.RETIME_MAX), 
		PANIC_RATE), "idle", 0.1)
	_act_yaw_k = clampf(absf(ang) / float(n) / absf(c.yaw_total), 0.62, 1.28)




func _begin_down(urgency: float, face: Vector3, faded: bool) -> void :
	_seq += 1
	var speed: = Vector2(s._planar_velocity.x, s._planar_velocity.z).length()
	var crouched: = s.crouch_amount > 0.6
	var key: = "from_kneel"
	var entry: = 0.0
	var rate: = 1.0
	var fast: = 1.0
	var knee: = 1.0
	var fade: = 0.42
	_decel = 7.0
	_turn_down = 2.6
	_plant = 0.0

	if speed > 3.4 - 1.2 * panic and urgency > 0.82 and _deal(20) < 0.45 + 0.4 * panic:
		_style = Style.DIVE
	elif speed > 3.0:
		_style = Style.SPRINT
	elif speed > 2.0 or urgency > 0.7 or _lunge > 0.0:
		_style = Style.COMBAT
	elif crouched and speed < 1.6:
		_style = Style.CROUCH
	else:
		_style = Style.KNEEL
	match _style:
		Style.KNEEL:
			entry = lerpf(0.0, 0.1, _deal(21))
			rate = lerpf(1.06, 1.22, _deal(22)) + urgency * 0.12
			fade = lerpf(0.4, 0.5, _deal(23))
			_decel = 5.0
		Style.CROUCH:
			key = "from_crouch"
			entry = lerpf(0.0, 0.08, _deal(24))
			rate = lerpf(1.04, 1.24, _deal(25)) + urgency * 0.12
			fade = lerpf(0.26, 0.36, _deal(26))
			_decel = 6.0
		Style.COMBAT:




			entry = lerpf(0.14, 0.24, _deal(27))
			rate = lerpf(1.04, 1.16, _deal(28))
			fast = lerpf(1.28, 1.52, _deal(29))
			knee = lerpf(0.72, 0.78, _deal(30))
			fade = lerpf(0.3, 0.38, _deal(31))
			_decel = lerpf(5.6, 7.4, _deal(32))
			_turn_down = 3.2
		Style.SPRINT:







			entry = lerpf(0.2, 0.27, _deal(39))
			rate = lerpf(1.06, 1.16, _deal(40))
			fast = lerpf(1.42, 1.62, _deal(41))
			knee = lerpf(0.7, 0.76, _deal(42))
			fade = lerpf(0.26, 0.32, _deal(43))
			_plant = lerpf(0.15, 0.22, _deal(44))
			_decel = lerpf(6.4, 8.0, _deal(45))
			_turn_down = 3.0
		Style.DIVE:
			entry = lerpf(0.3, 0.36, _deal(33))
			rate = lerpf(1.04, 1.12, _deal(34))
			fast = lerpf(1.66, 1.9, _deal(35))
			knee = 0.78
			fade = lerpf(0.22, 0.26, _deal(36))
			_plant = lerpf(0.08, 0.12, _deal(46))
			_decel = lerpf(5.2, 6.2, _deal(37))
			_turn_down = 4.0





	var travel_k: = 1.0
	var authored: = false
	if ProneAnim.take("run_dive") != null and ProneAnim.take("step_down") != null:
		match _style:
			Style.SPRINT, Style.DIVE:
				authored = true
				key = "run_dive"
				var dive: = _style == Style.DIVE
				entry = lerpf(0.04, 0.1, _deal(60)) if dive else lerpf(0.0, 0.05, _deal(60))
				rate = lerpf(1.08, 1.18, _deal(61)) if dive else lerpf(0.97, 1.08, _deal(61))
				fade = lerpf(0.12, 0.16, _deal(62)) if dive else lerpf(0.14, 0.19, _deal(62))


				travel_k = clampf(speed / 4.1, 0.8, 1.2) * (1.08 if dive else 1.0)
				_turn_down = 3.4
			Style.COMBAT:
				authored = true
				if speed > 1.6:
					key = "run_dive"
					entry = lerpf(0.0, 0.06, _deal(63))
					rate = lerpf(0.88, 0.98, _deal(64))
					fade = lerpf(0.16, 0.22, _deal(65))
					travel_k = clampf(speed / 4.1, 0.42, 0.9)
				else:
					key = "step_down"
					entry = lerpf(0.0, 0.06, _deal(63))
					rate = lerpf(1.12, 1.28, _deal(64))
					fade = lerpf(0.18, 0.24, _deal(65))
				_turn_down = 3.2
			Style.KNEEL:
				authored = true
				key = "step_down"
				entry = lerpf(0.0, 0.05, _deal(66))
				rate = lerpf(0.94, 1.08, _deal(67)) + urgency * 0.16
				fade = lerpf(0.2, 0.28, _deal(68))
		if authored:

			fast = 1.0
			knee = 1.0
			_plant = 0.0


	if panic > 0.0:
		entry = minf(entry + 0.08 * panic, 0.4)
		rate = _panicked(rate, PANIC_RATE)
		fade *= 1.0 - 0.3 * panic
		_turn_down *= 1.0 + 0.6 * panic
	var c: = ProneAnim.take(key)
	if c == null:
		return



	var v: = Vector3(s._planar_velocity.x, 0.0, s._planar_velocity.z)
	if authored:
		_momentum = v * (0.12 if _style == Style.SPRINT or _style == Style.DIVE else 0.0)
		_decel = 6.0
	else:
		_momentum = v * (0.95 if _style == Style.SPRINT or _style == Style.DIVE
			else (0.85 if _style == Style.COMBAT else 0.6))


	if _lunge > 0.0:
		var need: = sqrt(2.0 * _decel * _lunge)
		var along: = _momentum.dot(face)
		if along < need:
			_momentum += face * (need - maxf(along, 0.0))
		_lunge = 0.0
	_drop_t = 0.0
	s.halt()
	s.stop_aiming()
	s.desired_facing = face
	_end_freeze()
	phase = Phase.GOING_DOWN
	move = Move.NONE
	tree = 1.0

	_clear_slots()
	_start_act(c, entry, rate, "down", 0.0)
	act_w = 1.0
	xf = 1.0
	_act_fast = fast
	_act_knee = knee
	_act_travel_k = travel_k
	low = maxf(low, 0.15)
	_settle_shuffle = _deal(38) < 0.35
	_down_t = 0.0
	rolls = 0



	if faded and s._pose != null:
		s._pose.start_snapshot_fade(fade, true, true, true, SoldierPose.SNAP_SMOOTH)
	s.on_prone_change(true)


func _finish_down() -> void :
	phase = Phase.DOWN
	_down_t = 0.0
	_momentum = Vector3.ZERO
	low = 1.0
	s.set_prone_capsule(true)





func _up_now() -> void :
	phase = Phase.UP
	posture = Posture.PRONE
	panic = 0.0
	tree = 0.0
	_clear_slots()
	low = 0.0
	move = Move.NONE
	_lean_to = 0.0
	lean = 0.0
	s.set_prone_capsule(false)
	s.on_prone_change(false)




func _finish_up() -> void :
	var faded: bool = s._pose != null and s._anim_on and s._pose.snap_fresh()
	_up_now()
	var c: = 1.0 if _exit != Exit.RUSH else 0.55
	s.set_crouch_now(c)
	if faded:
		s._pose.start_snapshot_fade(UP_FADE if _exit != Exit.RUSH else 0.22, 
			true, true, true, SoldierPose.SNAP_SMOOTH)




func _clear_slots() -> void :
	clip = null
	fade_clip = null
	act_w = 0.0
	xf = 1.0
	_act_w_to = 0.0
	_act_role = -1
	_act_then = ""
	_stopping = false
	carry = ProneAnim.Carry.BOTH





func _start_act(c: FluidTake, at: float, rate: float, then: String, ramp: = ACT_IN) -> void :
	if clip != null and act_w > 0.02:
		fade_clip = clip
		fade_phase = clip_phase
		_fade_loop = _act_role == ProneAnim.Role.LOOP
		_fade_rate = _act_rate * (_act_fast if clip_phase < _act_knee else 1.0)
		slot = 1 - slot
		xf = 0.0
		_xf_time = maxf(ramp, 0.06) if ramp > 0.0 else ACT_X
	else:
		fade_clip = null
		xf = 1.0
	clip = c
	clip_phase = at
	_act_prev = at
	_act_rate = rate / maxf(c.length, 0.05)
	_act_fast = 1.0
	_act_knee = 1.0
	_act_end = 1.0
	_act_role = ProneAnim.role_of(c.key)
	_act_then = then
	_act_yaw_k = 1.0
	_act_travel_k = 1.0
	_act_in = maxf(ramp, 0.0)
	_act_out = ACT_OUT
	_act_w_to = 1.0
	if ramp <= 0.0:
		act_w = 1.0
	carry = ProneAnim.carry_of(c.key)


func _advance_acts(delta: float) -> void :


	if fade_clip != null:
		xf = minf(1.0, xf + delta / maxf(_join(_xf_time), 0.01))
		if _fade_loop:
			fade_phase = fposmod(fade_phase + _fade_rate * delta, 1.0)
		else:
			fade_phase = minf(1.0, fade_phase + _fade_rate * delta)
		if xf >= 1.0:
			fade_clip = null
	if clip == null:
		return
	if _act_w_to > act_w:
		act_w = minf(_act_w_to, act_w + delta / maxf(_join(_act_in), 0.01))
	elif _act_w_to < act_w:
		act_w = maxf(_act_w_to, act_w - delta / maxf(_join(_act_out), 0.01))
		if act_w <= 0.0:
			_clear_slots()
			return
	if _act_w_to <= 0.0:
		return
	if _act_role == ProneAnim.Role.LOOP or _act_role == ProneAnim.Role.RECLINED:
		clip_phase = fposmod(clip_phase + _act_rate * delta, 1.0)
		return
	if _act_role == ProneAnim.Role.RELOAD:
		var left: float = s._reload_t if s.reloading else 0.0
		clip_phase = clampf(1.0 - left / maxf(_reload_total, 0.01), 0.0, 1.0)
	else:
		var k: = _act_fast if clip_phase < _act_knee else 1.0
		clip_phase = minf(_act_end, clip_phase + _act_rate * k * delta)
	if _act_role == ProneAnim.Role.THROW and not _threw and clip_phase >= _throw_release:
		_threw = true
		if s.throwing:
			s._release_grenade()
	if clip_phase >= _act_end - 0.0001:
		_act_done()


func _act_done() -> void :
	var then: = _act_then
	_act_then = ""
	match then:
		"down":
			_finish_down()
			_act_w_to = 0.0
		"up":
			if s._pose != null and s._anim_on and not s._pose.snap_fresh():


				s._pose.request_snapshot()
				_act_then = "up_wait"
				return
			_finish_up()
		"up_wait":
			_finish_up()
		"reclined":
			_settle_reclined()
		"crawl_stop", "back_stop":
			move = Move.NONE
			_stopping = false
			_act_w_to = 0.0
		"back_start":
			var b: = ProneAnim.take("crawl_back")
			if b != null:

				_start_act(b, 0.0, _crawl_rate, "", 0.0)
				fade_clip = null
				xf = 1.0
		_:
			if _act_role == ProneAnim.Role.THROW:
				s.throwing = false
			_act_w_to = 0.0


func _advance_low(delta: float) -> void :
	var want: = 0.0
	match phase:
		Phase.DOWN:
			want = 1.0
		Phase.GOING_DOWN, Phase.GETTING_UP:
			if clip != null:

				var h: = clip.head_at(clip_phase) * Soldier.MODEL_SCALE
				want = clampf(1.0 - (h - 0.32) / 1.25, 0.0, 1.0)
	low = move_toward(low, want, delta / 0.12)
	if phase == Phase.GOING_DOWN and low >= LOW_AT:
		s.set_prone_capsule(true)




func _start_move(m: int) -> void :
	_seq += 1
	move = m
	_stopping = false
	match m:
		Move.CRAWL:
			var c: = ProneAnim.take("crawl")
			if c == null:
				move = Move.NONE
				return
			var rate: = _crawl_rate * lerpf(1.0, CRAWL_URGENT, _crawl_urgency) * wounded_rate
			_start_act(c, _crawl_entry, rate, "", 0.3)
		Move.BACK:
			var st: = ProneAnim.take("back_start")
			if st != null:
				_start_act(st, 0.0, _crawl_rate, "back_start", 0.12)
			else:
				var b: = ProneAnim.take("crawl_back")
				if b == null:
					move = Move.NONE
					return
				_start_act(b, 0.0, _crawl_rate, "", 0.3)
		Move.CREEP:
			var c2: = ProneAnim.take("creep_back")
			if c2 == null:
				move = Move.NONE
				return
			_start_act(c2, 0.0, _crawl_rate, "", 0.3)





func _stop_move() -> void :
	if _stopping:
		return
	match move:
		Move.CRAWL:
			var st: = ProneAnim.take("crawl_stop")
			if st == null or clip == null or _act_role != ProneAnim.Role.LOOP:
				_halt_move()
				return
			_stopping = true
			var ahead: = fposmod(_stop_match - clip_phase, 1.0)
			if ahead / maxf(_act_rate, 0.01) < 0.45:
				_act_then = "stop_on_match"
				return
			_swap_to_stop(st)
		Move.BACK:
			var bs: = ProneAnim.take("back_stop")
			if bs == null or clip == null or _act_role != ProneAnim.Role.LOOP:
				_halt_move()
				return
			_stopping = true
			if (1.0 - clip_phase) / maxf(_act_rate, 0.01) < 0.5:
				_act_then = "stop_on_wrap"
				return
			_swap_to_stop(bs)
		_:
			_halt_move()


func _swap_to_stop(st: FluidTake) -> void :
	var then: = "crawl_stop" if st.key == "crawl_stop" else "back_stop"
	_start_act(st, 0.0, lerpf(1.0, 1.12, _deal(12)), then, ACT_X)
	_stopping = true



func _halt_move() -> void :
	move = Move.NONE
	_stopping = false
	if clip != null and _act_role == ProneAnim.Role.LOOP:
		_act_w_to = 0.0
		_act_out = 0.3
	s.path.clear()
	s.path_index = 0


func _check_matched_stop() -> void :
	if clip == null:
		return
	if _act_then == "stop_on_match":
		var d: = fposmod(clip_phase - _stop_match, 1.0)
		if d < 0.04 or d > 0.985:
			var st: = ProneAnim.take("crawl_stop")
			if st != null:
				_start_act(st, 0.0, lerpf(1.0, 1.12, _deal(12)), "crawl_stop", 0.0)
				fade_clip = null
				xf = 1.0
	elif _act_then == "stop_on_wrap":
		if clip_phase < 0.04:
			var bs: = ProneAnim.take("back_stop")
			if bs != null:
				_start_act(bs, 0.0, lerpf(1.0, 1.12, _deal(12)), "back_stop", 0.0)
				fade_clip = null
				xf = 1.0





static var still_step: bool = not UserArgs.args.has("--oldproneslide")

static var still_steps: = 0


static func count_still() -> void :
	if not TickCrew.phase or TickCrew.tally(&"ProneBody.still_steps"):
		still_steps += 1





func advance(delta: float) -> bool:
	if phase == Phase.UP:
		if _pending_down:

			s._planar_velocity = s._planar_velocity.move_toward(Vector3.ZERO, 6.0 * delta)
		return false
	var v: = Vector3.ZERO
	var basis: = s.global_transform.basis
	var fwd: = - basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD
	match phase:
		Phase.GOING_DOWN:
			if _drop_t <= 0.0:
				_slew_rate = 0.0
			_drop_t += delta
			var sp: = _momentum.length()
			if sp > 0.0 and _drop_t > _plant:
				sp = maxf(0.0, sp - _decel * delta)
				_momentum = _momentum.normalized() * sp if sp > 0.0 else Vector3.ZERO
			v = _momentum


			if clip_phase < 0.8:
				if BodyTempo.joins_on:
					_slew_eased(s.desired_facing, _turn_down, delta)
				else:
					_slew(s.desired_facing, _turn_down * delta)
		Phase.DOWN:
			_check_matched_stop()
			if move != Move.NONE and _act_role == ProneAnim.Role.LOOP:
				v = _crawl_step(delta, fwd)



			var dl: = lean - _lean_prev
			if absf(dl) > 1e-05 and delta > 0.0:
				v += right() * (dl * lean_slide / delta)

	if clip != null and _act_role != ProneAnim.Role.LOOP and _act_role != ProneAnim.Role.RECLINED\
	and _act_w_to > 0.0 and delta > 0.0:
		var d: = clip.travel_at(clip_phase) - clip.travel_at(_act_prev)
		d.y = 0.0
		if d.length_squared() > 1e-10:
			v += basis * FluidTake.to_body(d) * _act_travel_k / delta
		if clip.unyaw:
			var dy: = (clip.yaw_at(clip_phase) - clip.yaw_at(_act_prev)) * _act_yaw_k
			if absf(dy) > 1e-06:
				s.rotate_y(dy)
	_act_prev = clip_phase if clip != null else 0.0
	_lean_prev = lean
	s._planar_velocity = Vector3(v.x, 0.0, v.z)




	if still_step and v.x == 0.0 and v.z == 0.0 and s.is_on_floor():

		if s.crew_ticked and TickCrew.phase:
			TickCrew.note(ProneBody.count_still)
		else:
			still_steps += 1
		s._stationary_floor_step(delta)
		return true
	s._idle_slide_t = 0.0
	s.velocity.x = v.x
	s.velocity.z = v.z
	if s.is_on_floor():
		s.velocity.y = -1.0
	else:
		s.velocity.y -= 18.0 * delta

	if still_step:
		s._slide_lod()
	else:
		s.move_and_slide()
	return true


func _slew(want: Vector3, step: float) -> void :
	var w: = Vector3(want.x, 0.0, want.z)
	if w.length_squared() < 0.0001:
		return
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return
	var ang: = f.normalized().signed_angle_to(w.normalized(), Vector3.UP)
	s.rotate_y(clampf(ang, - step, step))




func _slew_eased(want: Vector3, top: float, delta: float) -> void :
	var w: = Vector3(want.x, 0.0, want.z)
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	if top <= 0.0 or w.length_squared() < 0.0001 or f.length_squared() < 0.0001:
		_slew_rate = 0.0
		return
	var ang: = f.normalized().signed_angle_to(w.normalized(), Vector3.UP)
	var acc: = top / DROP_SLEW_RISE
	_slew_rate = move_toward(_slew_rate, 
		signf(ang) * minf(top, sqrt(2.0 * acc * absf(ang))), acc * delta)
	var turn: = _slew_rate * delta
	if signf(turn) == signf(ang) and absf(turn) >= absf(ang):
		turn = ang
		_slew_rate = 0.0
	s.rotate_y(turn)





func _crawl_step(delta: float, fwd: Vector3) -> Vector3:
	if clip == null:
		return Vector3.ZERO
	var back: = move != Move.CRAWL
	var heading: = fwd if not back else - fwd
	var sp: = clip.travel_m * Soldier.MODEL_SCALE * _act_rate * act_w
	if _stopping:
		return heading * sp
	var chest: = s.global_position + heading * (CHEST_ALONG if not back else 0.6)
	while s.path_index < s.path.size():
		var tgt: Vector3 = s.path[s.path_index]
		var to: = tgt - chest
		to.y = 0.0
		var last: = s.path_index == s.path.size() - 1
		if to.length() < (CRAWL_ARRIVE if last else 0.6):
			s.path_index += 1
			continue
		var dir: = to.normalized()
		var ang: = heading.signed_angle_to(dir, Vector3.UP)
		if back:


			s.rotate_y(clampf(ang, - CRAWL_TURN * 0.7 * delta, CRAWL_TURN * 0.7 * delta))
			return heading * sp
		if absf(ang) > CRAWL_STOP_TURN:


			s.desired_facing = dir
			_resume_after_turn = true
			_stopping = true
			var st: = ProneAnim.take("crawl_stop")
			if st != null:
				_swap_to_stop(st)
			else:
				move = Move.NONE
				_act_w_to = 0.0
			return heading * sp
		s.rotate_y(clampf(ang, - CRAWL_TURN * delta, CRAWL_TURN * delta))
		return heading * sp
	_stop_move()
	return heading * sp



func resume_if_turned() -> void :
	if not _resume_after_turn or move != Move.NONE:
		return
	if clip != null and act_w > 0.05:
		return
	if s.path_index >= s.path.size():
		_resume_after_turn = false
		return
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	var to: Vector3 = s.path[s.path_index] - s.global_position
	to.y = 0.0
	if to.length_squared() < 0.0001 or f.length_squared() < 0.0001:
		return
	if absf(f.normalized().signed_angle_to(to.normalized(), Vector3.UP)) < TURN_MIN:
		_resume_after_turn = false
		_start_move(Move.CRAWL)










func enter_lying(rate: float) -> void :
	_pending_down = false
	_pending_recline = false
	posture = Posture.PRONE
	phase = Phase.DOWN
	tree = 1.0
	move = Move.NONE
	_stopping = false
	_resume_after_turn = false
	_landing_path = PackedVector3Array()
	_clear_slots()
	low = 1.0
	lean = 0.0
	_lean_to = 0.0
	_down_t = 0.0
	_momentum = Vector3.ZERO
	wounded_rate = rate
	s.set_prone_capsule(true)


func reset() -> void :
	wounded_rate = 1.0
	_pending_down = false
	_pending_recline = false
	posture = Posture.PRONE
	panic = 0.0
	_landing_path = PackedVector3Array()
	phase = Phase.UP
	tree = 0.0
	move = Move.NONE
	_clear_slots()
	low = 0.0
	lean = 0.0
	_lean_to = 0.0
	_momentum = Vector3.ZERO
	_resume_after_turn = false
	s.set_prone_capsule(false)






func from_wire(p_phase: int, p_tree: float, c_idx: int, c_phase: float, 
		f_idx: int, f_phase: float, p_slot: int, p_xf: float, p_w: float, 
		p_lean: float, p_low: float) -> void :
	phase = p_phase
	tree = p_tree
	clip = ProneAnim.clip_at(c_idx)
	clip_phase = c_phase
	fade_clip = ProneAnim.clip_at(f_idx)
	fade_phase = f_phase
	slot = p_slot
	xf = p_xf
	act_w = p_w
	lean = p_lean
	low = p_low
	carry = ProneAnim.carry_of(clip.key) if clip != null else ProneAnim.Carry.BOTH
	_act_role = ProneAnim.role_of(clip.key) if clip != null else -1


	posture = Posture.RECLINED if _act_role == ProneAnim.Role.RECLINE\
	or _act_role == ProneAnim.Role.RECLINED or _act_role == ProneAnim.Role.RECLINE_UP\
	else Posture.PRONE













var frozen: = false

func go_wounded() -> void :
	if ProneTactics.log_on and active():
		var st: = get_stack()
		var who: = []
		for i in range(1, mini(st.size(), 4)):
			who.append("%s:%d" % [str(st[i].function), int(st[i].line)])
		print("[pronelog] %s BODY taken off the deck by %s" % [s.name, " < ".join(who)])
	_pending_down = false
	_pending_recline = false
	_landing_path = PackedVector3Array()
	phase = Phase.UP
	posture = Posture.PRONE
	panic = 0.0
	move = Move.NONE
	_momentum = Vector3.ZERO
	_resume_after_turn = false
	_stopping = false
	_lean_to = lean
	fade_clip = null
	xf = 1.0
	s.set_prone_capsule(false)
	frozen = tree > 0.0
	if not s._anim_on:
		release()














static var freeze_guard: = not UserArgs.args.has("--oldpronefreeze")

static var stranded: = 0


static var began_frozen: = 0


func _end_freeze() -> void :
	if frozen:
		if not TickCrew.phase or TickCrew.tally(&"ProneBody.began_frozen"):
			began_frozen += 1
	if freeze_guard:
		frozen = false




func _stranded() -> void :
	if not TickCrew.phase or TickCrew.tally(&"ProneBody.stranded"):
		stranded += 1
	if ProneTactics.log_on:
		print("[pronelog] %s BODY %s with no act: let up" % [s.name, Phase.keys()[phase]])
	_up_now()






func release() -> void :
	if freeze_guard and phase != Phase.UP:
		frozen = false
		return
	frozen = false
	tree = 0.0
	_clear_slots()
	low = 0.0
	lean = 0.0
	_lean_to = 0.0
