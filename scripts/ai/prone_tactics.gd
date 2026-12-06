class_name ProneTactics
extends RefCounted














































const CREW_CALL_BACK: = preload("res://scripts/ai/crew_call_back.gd")
const RUSH_COVER: = 6.0

const CRAWL_MAX: = 14.0

const RUSH_MAX: = 28.0

const INCOMING_RADII: = 2.4

const INCOMING_HOLD: = Vector2(3.4, 7.0)

const CALM: = 0.22
const CALM_FOR: = Vector2(1.8, 3.6)


const UP_COOL: = 2.4

const ENEMY_CLOSE: = 7.0

const FIRE_POS_RANGE: = 22.0

const MAX_ROLLS: = 3
const ROLL_GAP: = 3.5



const ROLL_AFTER: = 1
const ROLL_HEARD: = 2.0


const BLIND_GIVE_UP: = 4.5



const NO_COVER_COOL: = 14.0


const CRAWL_SPEED: = 0.3


const BACK_CRAWL_ANGLE: = 1.9
const BACK_CRAWL_MAX: = 6.0



const CRAWL_STALL: = 9.0

const RUSH_MIN: = 2.5





const ORDER_DOWN: = Vector2(2.4, 4.4)
const ORDER_DOWN_MAX: = 5.0

const PLAY_DOWN: = 1.0
const ORDER_RISE_SUP: = 0.75


const ORDER_CRAWL_MAX: = 4.0


const WHY: = ["", "INCOMING", "PINNED", "NO COVER", "FIRE POSITION", "HIDING", "CORNER", 
	"SURPRISED", "CLOSE CONTACT", "SNIPER"]


enum Why{NONE, INCOMING, PINNED, NO_COVER, FIRE_POSITION, HIDING, CORNER, SURPRISED, CLOSE, 
	SNIPER}









const RECLINE_RANGE: = Vector2(13.0, 24.0)
const SURPRISE_T: = 2.0


const SURPRISE_CALM: = 3.0


const SURPRISE_ARC: = 1.4


const RECLINE_SPEED: = 3.0



const BEHIND_RANGE: = 20.0
const BEHIND_ARC: = 2.0




const RECLINE_LOST: = 1.6
const RECLINE_FAR: = 26.0
const RECLINE_HOLD: = 1.8


const RECLINE_PINNED: = 0.5






















static var close_on: = not UserArgs.args.has("--noclosefight")
const CLOSE_RANGE: = Vector2(8.0, 12.0)




const CLOSE_BACK_ARC: = 1.9
const CLOSE_SLIDE_COS: = 0.6


const CLOSE_COVER_RUN: = 5.0








const CLOSE_FLIP_L: = 1.05
const CLOSE_FLIP_R: = 1.66





const CLOSE_POINT_BLANK: = 3.0

const PANIC_FAR: = 9.5
const PANIC_NEAR: = 3.0

const CLOSE_CLEAR: = 18.0
const CLOSE_CALM: = 2.0

const CLOSE_ROLL_GAP: = Vector2(0.7, 1.5)
const CLOSE_ROLLS: = 6

const CLOSE_RETRY: = 1.6



static var enabled: = not UserArgs.args.has("--noproneai")







static var cover_first: = not UserArgs.args.has("--oldpronecover")


const INCOMING_COVER_RADII: = 1.25

const CORNER_PRONE_SUP: = 0.8

const RUSH_COVER_FIRST: = 10.0

static var log_on: = UserArgs.args.has("--pronelog")


static var drops: = {}

static var drops_in_cover: = 0





static var drops_by_wall: = {}
static var crawls: = 0
static var crawls_arrived: = 0
static var crawls_stuck: = 0
static var crawls_cut: = 0
static var corner_deals: = 0
static var corner_kneels: = 0
static var corner_prones: = 0
static var corner_rollouts: = 0
static var rushes: = 0

static var order_rushes: = 0
static var rolls: = 0
static var rises: = 0
static var prone_shots: = 0
static var reclines: = 0


static var surprise_seen: = 0
static var surprise_calm: = 0
static var surprise_fast: = 0
static var surprise_blocked: = 0
static var surprise_dealt_no: = 0
static var recline_behind: = 0
static var recline_ups: = 0




static var close_seen: = 0
static var close_covered: = 0
static var close_stood: = 0
static var close_backs: = 0
static var close_bellies: = 0
static var close_no_room: = 0
static var close_joined: = 0
static var close_rolls: = 0
static var close_turned: = 0
static var close_panics: = 0
static var close_over: = 0
static var close_point_blank: = 0

var b: SoldierBrain = null
var s: Soldier = null

var why: = Why.NONE


var _drop_at: = 0.58


var _wall_reach: = 2.8
var _rush_len: = 3.6
var _order_down: = 3.4
var _crawl_bias: = 0.6
var _roll_bias: = 0.45
var _lie_bias: = 0.5
var _low_bias: = 0.3
var _hold: = 5.0
var _calm_for: = 2.4


var _incoming_until: = -99.0


var _incoming_close_until: = -99.0



var _far_until: = -99.0
var _far_news: = -99.0
var _near_t: = -99.0
var _hurt_t: = -99.0
var _up_t: = -99.0



var _held_t: = -99.0
var _held_pos: = Vector3.INF
var _held_kind: = -1
var _calm_t: = 0.0
var _blind_t: = 0.0
var _rush_t: = -1.0
var _crawl_cp: CoverPoint = null
var _crawl_back: = false
var _crawl_tried: = -99.0
var _crawl_best: = INF


var _still_until: = -99.0
var _crawl_best_t: = 0.0
var _rush_tried: = -99.0
var _last_roll: = -99.0
var _bursts: = 0
var _recline_bias: = 0.4
var _recline_range: = 15.0

var _close_range: = 11.0
var _close_stand: = 0.15
var _close_back: = 0.5
var _jumpy: = 0.9
var _close_gap: = 1.1

var _close_tried: = -99.0
var _close_clear_t: = 0.0
var _close_side: = 0
var _close_d: = INF
var _surprise_tried: = -99.0
var _behind_tried: = -99.0
var _reclined_at: = -99.0
var _engaged: = false
var _calm_before: = 99.0
var _engaged_end: = -99.0
var _seq: = 0
var _name_hash: = 0


func _init(brain: SoldierBrain) -> void :
	b = brain
	s = brain.body
	_name_hash = absi(hash(String(s.name) + "prone"))
	_deal_man()


func _d(k: int) -> float:
	return float(absi(hash([_name_hash, k])) % 10007) / 10006.0


func _deal_man() -> void :
	var steady: = b.discipline


	_drop_at = lerpf(0.4, 0.66, _d(1)) + (steady - 0.6) * 0.15
	_wall_reach = lerpf(WallReach.REACH.x, WallReach.REACH.y, _d(12))
	_rush_len = lerpf(2.6, 4.6, _d(2))
	_crawl_bias = lerpf(0.35, 0.85, _d(3))
	_roll_bias = lerpf(0.2, 0.7, _d(4))
	_lie_bias = lerpf(0.25, 0.8, _d(5))
	_low_bias = lerpf(0.15, 0.55, _d(6))
	_hold = lerpf(INCOMING_HOLD.x, INCOMING_HOLD.y, _d(7))
	_calm_for = lerpf(CALM_FOR.x, CALM_FOR.y, _d(8))
	_recline_bias = lerpf(0.15, 0.6, _d(9))
	_recline_range = lerpf(RECLINE_RANGE.x, RECLINE_RANGE.y, _d(10))
	_order_down = lerpf(ORDER_DOWN.x, ORDER_DOWN.y, _d(11))
	_close_range = lerpf(CLOSE_RANGE.x, CLOSE_RANGE.y, _d(20))
	_close_stand = lerpf(0.04, 0.28, _d(21))
	_close_back = lerpf(0.45, 0.9, _d(22))

	_jumpy = clampf(lerpf(0.8, 1.0, _d(23)) + (0.6 - steady) * 0.25, 0.6, 1.0)
	_close_gap = lerpf(CLOSE_ROLL_GAP.x, CLOSE_ROLL_GAP.y, _d(24))


func _now() -> float:
	return b._now()


func _log(what: String) -> void :
	if log_on:
		print("[pronelog] %7.2f %s %s sup %.2f state %s phase %d %s" % [_now(), s.name, 
			what, s.suppression, b.state_name(), s.prone.phase if s.prone != null else -1, 
			s.global_position.snapped(Vector3(0.1, 0.1, 0.1))])






func on_blast(at: Vector3, d: float, radius: float) -> void :
	if not enabled or s.dead or s.downed:
		return
	if d > radius * INCOMING_RADII + 2.0:
		return
	_incoming_until = maxf(_incoming_until, _now() + _hold)
	if d <= radius * INCOMING_COVER_RADII + 1.0:
		_incoming_close_until = maxf(_incoming_close_until, _now() + _hold)


func on_near_miss() -> void :
	_near_t = _now()






func on_far_fire(hold: float) -> bool:
	if not enabled or s.dead or s.downed:
		return false
	var now: = _now()
	_far_until = maxf(_far_until, now + hold)
	_far_news = now
	return _may_drop()



func _far_held(now: float) -> bool:
	return now < _far_until and not b._obeying()







const FLEE_LOW: = 0.6
const FLEE_CRAWL: = 4.0

func crawl_away(threat_at: Vector3) -> bool:
	var p: = s.prone
	if not enabled or p == null or not p.lying() or s.suppression < FLEE_LOW\
	or threat_at == Vector3.INF:
		return false
	var away: = s.global_position - threat_at
	away.y = 0.0
	if away.length_squared() < 0.01:
		return false
	away = away.normalized()
	var to: = s.global_position + away * FLEE_CRAWL
	if b.map != null and not b.map.walk_clear(s.global_position, to):
		return false
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	var back: = f.length_squared() > 0.0001 and f.normalized().dot(away) < -0.3
	_crawl_cp = null
	s.prone_crawl(PackedVector3Array([to]), 1.0, back)
	why = Why.PINNED
	_log("BROKE: crawls %s away" % ("back" if back else "on"))
	return true









const GRENADE_ROLL: = 2.6
var _grenade_seen: Grenade = null

func grenade_near(g: Grenade, d: float) -> bool:
	var p: = s.prone
	if not enabled or p == null or not p.active():
		return false
	var away: = s.global_position - g.global_position
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.0004 else - s.global_transform.basis.z
	_incoming_until = maxf(_incoming_until, _now() + _hold)
	if p.phase == ProneBody.Phase.GETTING_UP:

		p.panic = 0.0
		if s.go_prone(0.95, away):
			why = Why.INCOMING
			_log("GRENADE %.1f m: back down" % d)
		return true
	if p.phase != ProneBody.Phase.DOWN:
		return true
	if g == _grenade_seen:
		return true
	_grenade_seen = g
	why = Why.INCOMING if why == Why.NONE else why
	if p.crawling():
		var f: = - s.global_transform.basis.z
		f.y = 0.0
		var heading: = f if p.move == ProneBody.Move.CRAWL else - f
		if heading.dot( - away) > 0.0:
			p.stop_crawl()
			_log("GRENADE %.1f m: stops crawling at it" % d)
		return true
	if d < GRENADE_ROLL:
		var side: = 1 if away.dot(p.right()) > 0.0 else -1
		if p.roll(side, 1.0):
			_last_roll = _now()
			if not TickCrew.phase or TickCrew.tally(&"ProneTactics.rolls"):
				rolls += 1
			_log("GRENADE %.1f m: rolls away" % d)
			return true
	_log("GRENADE %.1f m: flat" % d)
	return true




func on_dive_landed() -> void :
	if not enabled:
		return
	_incoming_until = maxf(_incoming_until, _now() + _hold)
	if why == Why.NONE:
		why = Why.INCOMING
	_log("DIVE landed flat")


func on_hurt() -> void :
	_hurt_t = _now()






func think() -> bool:
	if not enabled or s.prone == null:
		return false


	var now_t: = _now()
	if b.has_target():
		if not _engaged:
			_calm_before = now_t - _engaged_end
		_engaged = true
	else:
		if _engaged:
			_engaged_end = now_t
		_engaged = false
	var down: = s.is_prone()
	if not down:
		if _crawl_cp != null:


			_log("CRAWL cut short (%s)" % b.state_name())
			if not TickCrew.phase or TickCrew.tally(&"ProneTactics.crawls_cut"):
				crawls_cut += 1
			_crawl_cp = null
		if b.state == SoldierBrain.State.PRONE:

			why = Why.NONE
			_crawl_cp = null
			b._goto(SoldierBrain.State.ADVANCE)
			b._advance_hold = 0.0
		if _rush_t >= 0.0:
			_rush_t += b.think_dt
		if b.cp != null and (b.state == SoldierBrain.State.IN_COVER
				or b.state == SoldierBrain.State.PEEK):
			_held_t = now_t
			_held_pos = b.cp.position
			_held_kind = b.cp.kind
		return _consider_down()


	if why == Why.CORNER and (b.state == SoldierBrain.State.IN_COVER
			or b.state == SoldierBrain.State.PEEK):
		return false


	if CREW_CALL_BACK.up_to_dig(b):
		if now_t - _up_t > 1.5:
			_up(0.6, false)
		return false
	if b.state != SoldierBrain.State.PRONE:
		b._goto(SoldierBrain.State.PRONE)
	_think_down()
	return true




func _may_drop() -> bool:
	if s.posture != 0 and not SoldierBrain.DIRECT_STANCE.may_drop(s):
		return false

	if b.direct_op != null:
		return false


	var sq: Squad = b.squad
	if sq != null and sq.door_holds(s.global_position):
		return false
	if b.in_trench() or b.garrisoned() or b.holds_a_house() or b.below:
		return false
	var st: = b.state
	if st in [SoldierBrain.State.RESCUE_GO, SoldierBrain.State.RESCUE_DRAG, 
			SoldierBrain.State.RESCUE_HEAL, SoldierBrain.State.ESCORT, 
			SoldierBrain.State.DIG, SoldierBrain.State.REPAIR, 
			SoldierBrain.State.CREW_UP, SoldierBrain.State.DEPLOY_CRATE, 
			SoldierBrain.State.SALLY]:
		return false
	if s.throwing or s.firing_rpg:
		return false
	return s.may_go_prone()


func _consider_down() -> bool:

	if b.direct_on and b._obeying():
		return false
	if not _may_drop():
		return false
	var now: = _now()
	var incoming: = now < _incoming_until
	var hurt: = now - _hurt_t < 1.5
	var st: = b.state
	var moving: = st in [SoldierBrain.State.ADVANCE, SoldierBrain.State.MOVE_TO_COVER, 
		SoldierBrain.State.REPOSITION, SoldierBrain.State.MANOEUVRE, 
		SoldierBrain.State.WITHDRAW]
	var in_cover: = st == SoldierBrain.State.IN_COVER or st == SoldierBrain.State.PEEK


	var close: Array = _close_enemy(_close_range) if close_on and not incoming else []
	var close_now: = not close.is_empty() and now - _close_tried > CLOSE_RETRY\
	and (now - _up_t >= UP_COOL or float(close[1]) < PANIC_NEAR + 1.5 or _close_fresh(close[0]))

	if now - _up_t < UP_COOL and not incoming and not hurt and not close_now\
	and now - _far_news > 1.0:
		return false





	var move_rush: = false
	if b._obeying() and not incoming and not b._order_fight():
		if not b.move_rush():
			return false
		move_rush = true

	if close_now and not move_rush and _close_down(close[0], float(close[1]), now, in_cover):
		return true


	if close.is_empty() and not in_cover and not incoming and not move_rush\
	and now - _surprise_tried > 2.0:
		var sd: = _surprise_dir(now)
		if sd != Vector3.ZERO:
			_surprise_tried = now
			s.prone.panic = 0.0
			if _deal_now(16) >= _recline_bias:
				if not TickCrew.phase or TickCrew.tally(&"ProneTactics.surprise_dealt_no"):
					surprise_dealt_no += 1
			elif s.go_recline(sd, 0.92):
				if not TickCrew.phase or TickCrew.tally(&"ProneTactics.reclines"):
					reclines += 1
				_reclined_at = now
				_went_down(Why.SURPRISED)
				return true
			else:
				if not TickCrew.phase or TickCrew.tally(&"ProneTactics.surprise_blocked"):
					surprise_blocked += 1
	var w: = Why.NONE
	var urgency: = 0.5
	var sup: = s.suppression

	var close_blast: = now < _incoming_close_until if cover_first else incoming
	if incoming and (moving or st == SoldierBrain.State.LAST_STAND
			or (in_cover and close_blast and b.cp != null and b.cp.kind == CoverPoint.Kind.LOW)):
		w = Why.INCOMING
		urgency = 0.92
	elif _far_held(now) and (moving or st == SoldierBrain.State.LAST_STAND):


		w = Why.SNIPER
		urgency = 0.85
	elif moving and _under_fire(now, sup) and not _cover_close():
		w = Why.PINNED
		urgency = clampf(0.55 + sup * 0.45, 0.0, 1.0)
	elif moving and _rush_t >= _rush_len and _under_fire(now, sup * 1.35)\
	and not _cover_close():

		w = Why.PINNED
		urgency = 0.8
	elif st == SoldierBrain.State.LAST_STAND and b.open_knee() and _under_fire(now, sup):


		w = Why.PINNED
		urgency = clampf(0.55 + sup * 0.45, 0.0, 1.0)
	elif st == SoldierBrain.State.LAST_STAND and now > _still_until:
		w = Why.NO_COVER
		urgency = 0.55
	elif now > _still_until and _wants_fire_position(moving):
		w = Why.FIRE_POSITION
		urgency = 0.25
	elif b.ambushing() and b.cp == null and not s.is_moving() and not b.has_target():
		w = Why.HIDING
		urgency = 0.1


	if w != Why.NONE and w != Why.INCOMING and w != Why.HIDING and preload("res://scripts/ai/cqb_home.gd").feet_inside(s):
		_still_until = now + UP_COOL
		return false
	if w == Why.NONE or (move_rush and w != Why.PINNED):
		return false




	if w != Why.HIDING and not in_cover and not move_rush\
	and WallReach.take(b, b._threat_bearing(), _wall_reach):
		_log("WALL instead of %s: %s %.1f m off (%s)" % [WHY[w], 
			_kind_name(b.cp) if b.cp != null else "?", 
			s.global_position.distance_to(b.cp.position) if b.cp != null else 0.0, b._why])
		return false


	if b.direct_on and (w == Why.FIRE_POSITION or w == Why.NO_COVER) and not SoldierBrain.DIRECT.may_lie(b):
		_still_until = now + UP_COOL
		return false
	s.prone.panic = 0.0
	if not s.go_prone(urgency, _lie_toward()):
		return false
	_went_down(w)
	return true





func _surprise_dir(now: float) -> Vector3:
	if not b.has_target() or b._target == null or not is_instance_valid(b._target):
		return Vector3.ZERO
	var c = b.contacts.get(b._target.get_instance_id())
	if c == null or not c.visible or now - float(c.first_seen) > SURPRISE_T:
		return Vector3.ZERO
	var to: Vector3 = b._target.global_position - s.global_position
	to.y = 0.0
	var d: = to.length()
	if d < 2.5 or d > _recline_range:
		return Vector3.ZERO
	var fwd: = - s.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001 or fwd.normalized().angle_to(to / d) > SURPRISE_ARC:
		return Vector3.ZERO
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.surprise_seen"):
		surprise_seen += 1
	if _calm_before < SURPRISE_CALM:
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.surprise_calm"):
			surprise_calm += 1
		return Vector3.ZERO

	if preload("res://scripts/ai/cqb_home.gd").feet_inside(s):
		return Vector3.ZERO
	if Vector2(s._planar_velocity.x, s._planar_velocity.z).length() > RECLINE_SPEED:
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.surprise_fast"):
			surprise_fast += 1
		return Vector3.ZERO
	return to / d






func _close_enemy(r: float) -> Array:
	var best: Soldier = null
	var best_d: = r
	var here: = s.global_position
	for k in b.contacts:
		var c = b.contacts[k]
		if c == null or not c.visible:
			continue
		var e: Soldier = c.enemy
		if e == null or not is_instance_valid(e) or e.dead or e.downed or e.surrendered\
		or e.below != s.below:
			continue
		var d: = here.distance_to(e.global_position)
		if d < best_d:
			best_d = d
			best = e
	return [] if best == null else [best, best_d]



func _close_fresh(e: Soldier) -> bool:
	var c = b.contacts.get(e.get_instance_id())
	return c != null and _now() - float(c.first_seen) < SURPRISE_T




func _panic_at(d: float) -> float:
	return clampf((PANIC_FAR - d) / (PANIC_FAR - PANIC_NEAR), 0.0, 1.0) * _jumpy





func _close_down(e: Soldier, d: float, now: float, in_cover: bool) -> bool:

	if preload("res://scripts/ai/cqb_home.gd").feet_inside(s):
		_close_tried = now
		return false
	_close_tried = now
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_seen"):
		close_seen += 1
	var to: = e.global_position - s.global_position
	to.y = 0.0
	if to.length_squared() < 0.0001:
		return false
	to = to.normalized()





	if b.cp != null and ((in_cover and WallReach.enabled)
			or (b.cp.protection_from(e.global_position) >= 0.25 and (in_cover
				or (b.state == SoldierBrain.State.MOVE_TO_COVER
					and s.global_position.distance_to(b.cp.position) < CLOSE_COVER_RUN)))):
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_covered"):
			close_covered += 1
		return false
	var panic: = _panic_at(d)

	if _deal_now(30) < _close_stand * (1.0 - 0.6 * panic):
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_stood"):
			close_stood += 1
		_log("CLOSE %.1f m: on his feet" % d)
		return false
	var urgency: = lerpf(0.82, 1.0, panic)
	var fwd: = - s.global_transform.basis.z
	fwd.y = 0.0
	var front: = fwd.length_squared() > 0.0001 and fwd.normalized().angle_to(to) < CLOSE_BACK_ARC
	var v: = Vector3(s._planar_velocity.x, 0.0, s._planar_velocity.z)
	var speed: = v.length()

	var sits: = speed < RECLINE_SPEED or v.normalized().dot(to) > CLOSE_SLIDE_COS
	s.prone.panic = panic
	var point_blank: = d < CLOSE_POINT_BLANK
	if front and sits and (point_blank or _deal_now(31) < _close_back):
		if s.go_recline(to, urgency):
			if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_backs"):
				close_backs += 1
			_close_went(d, panic)
			_reclined_at = now
			_log("CLOSE %.1f m: back onto his shoulders, panic %.2f" % [d, panic])
			return true
	if point_blank:
		s.prone.panic = 0.0
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_point_blank"):
			close_point_blank += 1
		_log("CLOSE %.1f m: point blank, on his feet" % d)
		return false
	if s.go_prone(urgency, to):
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_bellies"):
			close_bellies += 1
		_close_went(d, panic)
		_log("CLOSE %.1f m: down on his belly, panic %.2f" % [d, panic])
		return true
	s.prone.panic = 0.0
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_no_room"):
		close_no_room += 1
	return false


func _close_went(d: float, panic: float) -> void :
	_close_d = d
	_close_clear_t = 0.0
	_close_side = 0
	if panic > 0.5:
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_panics"):
			close_panics += 1
	_went_down(Why.CLOSE)







func _think_close(now: float) -> bool:
	var p: = s.prone
	var close: = _close_enemy(CLOSE_CLEAR)
	if close.is_empty():
		if why == Why.CLOSE:
			_close_clear_t += b.think_dt
			if _close_clear_t >= CLOSE_CALM:

				why = Why.PINNED
				p.panic = 0.0
				if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_over"):
					close_over += 1
				_log("CLOSE over: nobody close")
			return true
		return false
	_close_clear_t = 0.0
	var e: Soldier = close[0]
	var d: float = close[1]


	if why != Why.CLOSE:
		if d > _close_range:
			return false
		why = Why.CLOSE
		_close_side = 0
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_joined"):
			close_joined += 1
		_log("CLOSE %.1f m: lying already, fights him from here" % d)
	_close_d = d
	p.panic = maxf(_panic_at(d), p.panic * 0.85)
	var to: = e.global_position - s.global_position
	to.y = 0.0
	if to.length_squared() < 0.0001:
		return true
	to = to.normalized()
	if not p.settled() or s.reloading or s.throwing:
		return true


	var fwd: = - s.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() > 0.0001 and now - _behind_tried > 1.2:
		var ang: = fwd.normalized().signed_angle_to(to, Vector3.UP)
		if ang > CLOSE_FLIP_L or ang < - CLOSE_FLIP_R:
			_behind_tried = now
			if s.go_recline(to, lerpf(0.85, 1.0, p.panic), maxf(ang, 0.0)):
				if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_turned"):
					close_turned += 1
				_reclined_at = now
				_log("CLOSE %.1f m: %.0f deg round, over onto his back" % [d, rad_to_deg(ang)])
				return true

	var gap: = _close_gap * lerpf(1.0, 0.6, p.panic)
	if _bursts >= 1 and p.rolls < CLOSE_ROLLS and now - _last_roll > gap:
		_close_roll(p)
	return true




func _close_roll(p: ProneBody) -> void :
	var side: = _close_side
	if side == 0:
		side = 1 if _deal_now(32) < 0.5 else -1
	elif _deal_now(33) < 0.35:
		side = - side
	if not p.roll(side, 1.0):
		side = - side
		if not p.roll(side, 1.0):
			return
	_close_side = side
	_last_roll = _now()
	_bursts = 0
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.rolls"):
		rolls += 1
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.close_rolls"):
		close_rolls += 1
	_log("CLOSE %.1f m: rolls %s, panic %.2f" % [_close_d, "right" if side > 0 else "left", 
		p.panic])


func _under_fire(now: float, sup: float) -> bool:
	return sup >= _drop_at\
	or (now - _near_t < 0.9 and sup >= _drop_at * 0.55)\
	or now - _hurt_t < 1.2




func _cover_close() -> bool:
	if b.cp == null:
		return false
	var d: = s.global_position.distance_to(b.cp.position)
	return d <= (RUSH_COVER_FIRST if cover_first else RUSH_COVER)




func _wants_fire_position(_moving: bool) -> bool:
	if s.is_moving():
		return false



	if b.state in [SoldierBrain.State.RESUPPLY, SoldierBrain.State.DEPLOY_CRATE, 
			SoldierBrain.State.FETCH_CRATE, SoldierBrain.State.SCAVENGE, 
			SoldierBrain.State.DRAW_AMMO, SoldierBrain.State.WITHDRAW]:
		return false
	if b.cp != null or not b.has_target():
		return false
	var d: = s.global_position.distance_to(b._target_pos)
	if d < FIRE_POS_RANGE:
		return false



	if s.cls.has_bipod or s.cls.kind == SoldierClass.Kind.MARKSMAN:
		return true
	if b.defending() and b.cp == null:
		return true
	return _lie_bias > 0.55 and b.state == SoldierBrain.State.LAST_STAND



func _lie_toward() -> Vector3:
	if b.has_target():
		return b._flat_dir(s.global_position, b._target_pos)




	var t: = b._threat_bearing()
	if t != Vector3.INF:
		return b._flat_dir(s.global_position, t)
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	return f


func _went_down(w: int) -> void :
	why = w


	b._path_pending_dest = Vector3.INF
	_calm_t = 0.0
	_blind_t = 0.0
	_bursts = 0
	_rush_t = -1.0
	_crawl_cp = null
	var key: String = WHY[w]
	TickCrew.count(drops, key)


	if b.state == SoldierBrain.State.IN_COVER or b.state == SoldierBrain.State.PEEK:
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.drops_in_cover"):
			drops_in_cover += 1
	_log("DOWN " + key + " " + _wall_readout())

	if b.cp != null and b.state != SoldierBrain.State.IN_COVER\
	and b.state != SoldierBrain.State.PEEK:
		b.cover.release_all_for(s)
		b.cp = null
	b.squad.release_move(b)
	b._goto(SoldierBrain.State.PRONE)


	if b.squad.in_contact():
		b.squad.report_set(b)






func _wall_readout() -> String:
	var now: = _now()
	var st: = b.state
	var held: = b.cp != null and (st == SoldierBrain.State.IN_COVER
		or st == SoldierBrain.State.PEEK)
	var parts: = []
	var bucket: = "open"
	if held:
		parts.append("AT %s %.1fm" % [_kind_name(b.cp), s.global_position.distance_to(b.cp.position)])
		bucket = "at"
	elif b.cp != null and b.cp.carrier == null and st == SoldierBrain.State.MOVE_TO_COVER\
	and s.global_position.distance_to(b.cp.position) <= WallReach.REACH.y:
		parts.append("SHORT of %s %.1fm" % [_kind_name(b.cp), s.global_position.distance_to(b.cp.position)])
		bucket = "short"
	elif _held_t > 0.0 and now - _held_t < 4.0 and s.global_position.distance_to(_held_pos) < 6.0:
		parts.append("LEFT %s %.1fs ago %.1fm off" % [_kind_word(_held_kind), now - _held_t, 
			s.global_position.distance_to(_held_pos)])
		bucket = "left"
	var best: CoverPoint = null
	var bd: = 2.5
	for p in b.cover.near(s.global_position, 2.5):
		if p.carrier != null or p == b.cp:
			continue
		var d: float = p.position.distance_to(s.global_position)
		if d < bd:
			bd = d
			best = p
	if best != null:
		var free: = best.reserved_by == null or best.reserved_by == s
		var hid: = free and WallReach.hides(b, best, b._threat_bearing())
		parts.append("near %s %.1fm %s%s" % [_kind_name(best), bd, "free" if free else "taken", 
			" hiding" if hid else ""])
		if bucket == "open":
			bucket = "near" if hid else "beside"
	if parts.is_empty():
		parts.append("OPEN")
	TickCrew.count(drops_by_wall, bucket)
	return " ".join(parts) + " why=%s" % b._why


func _kind_name(cp: CoverPoint) -> String:
	if cp.is_tree():
		return "TREE"
	return _kind_word(cp.kind) + ("-corner" if cp.lean_axis != Vector3.ZERO else "")


static func _kind_word(kind: int) -> String:
	return ["HIGH", "LOW", "TRENCH"][kind] if kind >= 0 and kind < 3 else "?"




func _think_down() -> void :
	var p: = s.prone
	if not p.lying():
		return
	var now: = _now()
	var sup: = s.suppression
	var incoming: = now < _incoming_until


	if not incoming and not (b.direct_on and b._obeying()) and preload("res://scripts/ai/cqb_home.gd").up_inside(s):
		_log("UP again inside after %.1f s" % p.down_for())
		_up(0.9, false)
		return





	if b.direct_on and b._obeying():

		if SoldierBrain.DIRECT_STANCE.may_rise(s):
			_up(0.75, true)
		return
	if b.has_order() and b._obeying() and not incoming:
		if not b._order_fight() and not b.move_rush():
			_up(0.75, true)
			return
		var lain: = p.down_for()
		if not b._order_stopping() and p.may_rise()\
		and ((lain >= _order_down and sup < ORDER_RISE_SUP) or lain >= ORDER_DOWN_MAX):
			_log("UP the order's rush after %.1f s" % lain)
			if not TickCrew.phase or TickCrew.tally(&"ProneTactics.order_rushes"):
				order_rushes += 1
			_up(0.75, true)
			_rush_t = 0.0
			return






	if b.squad != null and is_instance_valid(b.squad) and b.squad.assault != null\
	and b.squad.assault.going(b) and not incoming and not b.has_order():
		var lain_p: = p.down_for()



		if p.may_rise() and ((lain_p >= PLAY_DOWN and (sup < ORDER_RISE_SUP or b.squad.assault.hidden_now(b))) or lain_p >= ORDER_DOWN_MAX):
			_log("UP the play's rush after %.1f s" % lain_p)
			_up(0.75, true)
			_rush_t = 0.0
			return

	if p.reclined():
		_think_reclined(now)
		return

	if close_on and _think_close(now):
		return

	if b.has_target() and now - _behind_tried > 3.0 and p.settled() and not s.reloading:
		var bd: = _behind_dir()
		if bd != Vector3.ZERO:
			_behind_tried = now
			if _deal_now(17) < _recline_bias + 0.25 and s.go_recline(bd, 0.9):
				if not TickCrew.phase or TickCrew.tally(&"ProneTactics.recline_behind"):
					recline_behind += 1
				_reclined_at = now
				_log("RECLINE from prone, a man behind him")
				return


	if not close_on and _enemy_close():
		_up(0.95, false)
		return

	if _crawl_cp != null:
		_think_crawl(now, sup)
		return




	if now - _near_t < ROLL_HEARD and _bursts >= ROLL_AFTER and p.rolls < MAX_ROLLS\
	and now - _last_roll > ROLL_GAP and p.settled():
		if _deal_now(12) < _roll_bias:
			_roll(sup)
			if now - _last_roll < 0.01:
				return
		else:
			_bursts = 0
	var far: = _far_held(now)
	var calm: = sup < CALM and not incoming and not far and now - _near_t > 2.5\
	and now - _hurt_t > 3.0
	_calm_t = _calm_t + b.think_dt if calm else 0.0
	if why == Why.FIRE_POSITION or why == Why.HIDING or why == Why.NO_COVER:






		if not b.has_target() and _calm_t > _calm_for * 2.0 and p.may_rise():


			_still_until = now + NO_COVER_COOL
			_up(0.3, false)
		elif b.has_target() and _blind_t > (SoldierBrain.DIRECT.NO_SHOT * 2.0 if b.direct_on else BLIND_GIVE_UP)\
		and not incoming and p.may_rise():
			_still_until = now + NO_COVER_COOL
			_up(0.5, false)
		return
	if _calm_t >= _calm_for and p.may_rise():


		_still_until = now + NO_COVER_COOL * 0.5
		_up(0.4, false)
		return

	if (sup >= 0.4 or incoming or far) and now - _crawl_tried > 2.0 and p.settled():
		_crawl_tried = now
		if _deal_now(11) < _crawl_bias and _start_crawl():
			return

	if sup < 0.5 and not incoming and not far and p.may_rise() and now - _rush_tried > 1.5:
		_rush_tried = now
		if _start_rush():
			return





func _think_reclined(now: float) -> void :
	var p: = s.prone


	if p.down_for() < RECLINE_HOLD or not p.may_rise():
		return
	var why_up: = ""
	if not b.has_target() or ( not b.target_visible()
			and now - b._target_last_seen() > RECLINE_LOST):
		why_up = "nobody to shoot"
	elif s.global_position.distance_to(b._target_pos) > RECLINE_FAR:
		why_up = "too far"
	elif _beyond_swing():
		why_up = "round past his swing"
	elif s.needs_reload() or s.ammo <= 0:
		why_up = "dry"
	if why_up == "":
		return




	if s.suppression >= RECLINE_PINNED and (why_up == "nobody to shoot" or why_up == "too far"):
		return
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.recline_ups"):
		recline_ups += 1
	_log("UP off his back (%s)" % why_up)
	_still_until = now + NO_COVER_COOL * 0.5
	_up(0.6, false)



func _beyond_swing() -> bool:
	var to: = b._target_pos - s.global_position
	to.y = 0.0
	var fwd: = - s.global_transform.basis.z
	fwd.y = 0.0
	if to.length_squared() < 0.01 or fwd.length_squared() < 0.0001:
		return false
	return fwd.normalized().angle_to(to.normalized()) > ProneBody.RECLINE_SWING_MAX + 0.15



func _behind_dir() -> Vector3:
	if b._target == null or not is_instance_valid(b._target) or not b.target_visible():
		return Vector3.ZERO
	var to: Vector3 = b._target.global_position - s.global_position
	to.y = 0.0
	var d: = to.length()
	if d < 2.0 or d > BEHIND_RANGE:
		return Vector3.ZERO
	var fwd: = - s.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001 or fwd.normalized().angle_to(to / d) < BEHIND_ARC:
		return Vector3.ZERO
	return to / d




func _deal_now(k: int) -> float:
	_seq += 1
	return float(absi(hash([_name_hash, _seq, k])) % 10007) / 10006.0


func _enemy_close() -> bool:
	if not b.has_target() or b._target == null or not is_instance_valid(b._target):
		return false
	return s.global_position.distance_to(b._target.global_position) < ENEMY_CLOSE








func stop_here() -> bool:
	if s.prone == null or s.prone.active() or not _may_drop():
		return false
	s.prone.panic = 0.0
	if not s.go_prone(0.6, _lie_toward()):
		return false
	_went_down(Why.NO_COVER)
	return true


func begin_rush() -> void :
	_up_t = _now()
	_rush_t = 0.0


func _up(urgency: float, run: bool) -> void :

	if s.posture != 0 and not SoldierBrain.DIRECT_STANCE.may_rise(s):
		return
	_up_t = _now()
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.rises"):
		rises += 1
	_log("UP urg %.2f run %s" % [urgency, run])
	why = Why.NONE
	_crawl_cp = null
	s.get_up_from_prone(urgency, run)


func _roll(sup: float) -> void :
	var side: = 1 if _deal_now(13) < 0.5 else -1
	if not s.prone.roll(side, sup):
		if not s.prone.roll( - side, sup):
			return
	_last_roll = _now()
	_bursts = 0
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.rolls"):
		rolls += 1



func _start_crawl() -> bool:
	var p: = b._best_cover(b.has_target(), false)
	if p == null:
		return false
	var d: = s.global_position.distance_to(p.position)


	var reach: = ORDER_CRAWL_MAX if b._order_fight() or b.move_rush() else CRAWL_MAX
	if d > reach or d < 0.8:
		return false
	b._take(p)
	_crawl_cp = p
	_crawl_best = d
	_crawl_best_t = _now()
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.crawls"):
		crawls += 1



	var f: = - s.global_transform.basis.z
	f.y = 0.0
	var to: = p.position - s.global_position
	to.y = 0.0
	_crawl_back = d <= BACK_CRAWL_MAX and f.length_squared() > 0.0001\
	and to.length_squared() > 0.0001\
	and absf(f.normalized().signed_angle_to(to.normalized(), Vector3.UP)) > BACK_CRAWL_ANGLE
	_crawl_path(p.position)
	_log("CRAWL %s to %.1f m" % ["back" if _crawl_back else "on", d])
	return true




func _crawl_path(at: Vector3) -> void :
	if _crawl_back:



		s.prone_crawl(PackedVector3Array([at]), clampf(s.suppression * 1.3, 0.0, 1.0), true)
	elif b.map != null and b.map.walk_clear(s.global_position, at):




		s.prone_crawl(PackedVector3Array([at]), clampf(s.suppression * 1.3, 0.0, 1.0), false)
	else:
		b._path_to(at, CRAWL_SPEED)


func _think_crawl(now: float, sup: float) -> void :
	var p: = s.prone
	if _crawl_cp == null or not _crawl_cp.is_valid():
		_log("CRAWL lost its slot")
		_crawl_cp = null
		return
	var d: = s.global_position.distance_to(_crawl_cp.position)
	if d < _crawl_best - 0.25:
		_crawl_best = d
		_crawl_best_t = now
	var stalled: = now - _crawl_best_t > CRAWL_STALL

	if p.on_route() and not stalled:
		return
	if d < 1.1:
		_log("CRAWL arrived")


		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.crawls_arrived"):
			crawls_arrived += 1
		var cpk: = _crawl_cp
		_crawl_cp = null
		if sup > 0.8 and cpk.kind == CoverPoint.Kind.LOW:
			why = Why.PINNED
			return
		_up_t = now
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.rises"):
			rises += 1
		why = Why.NONE
		s.get_up_from_prone(0.5, false)
		b.cp = cpk
		b._goto(SoldierBrain.State.MOVE_TO_COVER)
		return
	if stalled:


		_log("CRAWL stuck %.1f m short, given up" % d)
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.crawls_stuck"):
			crawls_stuck += 1
		p.stop_crawl()
		if b.cp == _crawl_cp and _crawl_cp.reserved_by == s:
			_crawl_cp.reserved_by = null
			b.cp = null
		_crawl_cp = null
		_crawl_tried = now
		return

	if now - _crawl_tried > 3.0:
		_crawl_tried = now
		_log("CRAWL stopped %.1f m short, asking again (path %d/%d)" % [d, 
			s.path_index, s.path.size()])
		_crawl_path(_crawl_cp.position)





func _start_rush() -> bool:
	if not b.squad.request_move(b):
		return false
	var p: = b._best_cover(b.has_target(), false)
	if p == null:
		b.squad.release_move(b)
		return false
	var d: = s.global_position.distance_to(p.position)
	if d > RUSH_MAX:
		b.squad.release_move(b)
		return false
	if d < RUSH_MIN:

		b.squad.release_move(b)
		return _start_crawl()
	b._take(p)
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.rushes"):
		rushes += 1
	_log("RUSH to %.1f m" % d)
	_rush_t = 0.0
	_up_t = _now()
	why = Why.NONE
	b._path_to(p.position, Soldier.RUN_SPEED)
	b._goto(SoldierBrain.State.MOVE_TO_COVER)
	return true





func act(delta: float) -> void :
	var p: = s.prone
	if p == null or not p.lying() or p.crawling() or p.rolling():
		s.stop_aiming()
		return





	if _crawl_cp != null:
		s.stop_aiming()
		return
	if b.direct_job != null and SoldierBrain.DIRECT.act_prone(b, delta):
		return
	s.set_lean(Vector3.ZERO, 0.0)

	var back: = p.reclined()
	if s.needs_reload() and not back:
		s.start_reload()
	if not b.has_target():
		s.stop_aiming()
		if s.ammo < s.cls.mag_size * 0.4 and not s.reloading and not back:
			s.start_reload()
		_blind_t = 0.0
		return
	_fire(delta)




func _fire(delta: float) -> void :
	var p: = s.prone


	var aim_at: Vector3 = b._target_pos + Vector3.UP * 0.9
	if b._target != null and is_instance_valid(b._target) and not b._target.dead\
	and b.target_visible():
		aim_at = b._target.chest_position()
	s.face(b._flat_dir(s.global_position, b._target_pos))
	if not p.can_aim():
		s.stop_aiming()
		return
	var live: = b._live_shot(aim_at)
	s.aim(aim_at, delta, live)
	_blind_t = 0.0 if live else _blind_t + delta
	if not live or not s.can_fire():
		return
	if b._burst_pause > 0.0:
		return
	if b._burst_left <= 0:
		b._burst_left = SoldierBrain.FIGHT.pair(b, b._afford_burst(int(lerpf(float(s.cls.burst_lo), float(s.cls.burst_hi) * 1.3, 
			_deal_now(14)))))
		if b._burst_left <= 0:
			return
	if not b.target_visible():
		if b.eyes_only():
			return
		var window: = 6.5 if b.squad.wants_suppression(b) else 2.5
		if _now() - b._target_last_seen() > window:
			return

	if SoldierBrain.FIGHT.aim_held(b, delta):
		return
	s.fire_at(aim_at)
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.prone_shots"):
		prone_shots += 1
	b._burst_left -= 1
	if b._burst_left <= 0:
		_bursts += 1


		b._burst_pause = SoldierBrain.FIGHT.pair_gap(b, lerpf(0.22, 0.6, _deal_now(15)) * (1.4 - b.discipline))













enum Corner{STAND, KNEEL, PRONE}

const KNEEL_PEEK: = 0.9

const CORNER_REDEAL: = 14.0


const ROLL_W: = 1.25

const CORNER_LEAN: = 0.7

var _corner_cp: CoverPoint = null
var _corner: = Corner.STAND
var _corner_t: = -99.0
var _corner_out: = false



static var corner_asks: = 0

func corner_posture() -> int:
	var cp: = b.cp
	if not TickCrew.phase or TickCrew.tally(&"ProneTactics.corner_asks"):
		corner_asks += 1


	if cp != null and cp.low:
		_corner_cp = cp
		_corner = Corner.KNEEL
		return Corner.KNEEL
	if not enabled or cp == null or cp.kind != CoverPoint.Kind.HIGH or cp.upper\
	or cp.window or cp.carrier != null:
		return Corner.STAND
	var now: = _now()
	if cp != _corner_cp or (now - _corner_t > CORNER_REDEAL and not s.is_prone()):
		if not TickCrew.phase or TickCrew.tally(&"ProneTactics.corner_deals"):
			corner_deals += 1
		_corner_cp = cp
		_corner_t = now
		_corner_out = false
		_corner = _deal_corner(cp)
		if _corner == Corner.KNEEL:
			if not TickCrew.phase or TickCrew.tally(&"ProneTactics.corner_kneels"):
				corner_kneels += 1
		elif _corner == Corner.PRONE:
			if not TickCrew.phase or TickCrew.tally(&"ProneTactics.corner_prones"):
				corner_prones += 1
	return _corner


func _deal_corner(cp: CoverPoint) -> int:
	var mate_high: = false
	for m in b.squad.alive():
		if m == b or m.cp == null or m.cp == cp:
			continue
		if m.cp.kind == CoverPoint.Kind.HIGH and m.cp.position.distance_to(cp.position) < 2.2\
		and m.cp.lean_axis.dot(cp.lean_axis) > 0.5\
		and (m.prone_ai == null or m.prone_ai._corner == Corner.STAND):
			mate_high = true
			break
	var low: = _low_bias + (0.4 if mate_high else 0.0) + s.suppression * 0.35
	if cp.is_tree():
		return Corner.KNEEL if _deal_now(21) < low else Corner.STAND
	var prone_ok: = s.prone != null and _corner_room(cp)





	var contact: = b.has_target() or s.suppression > 0.3
	if cover_first:





		if prone_ok and contact and (s.cls.has_bipod
				or (s.suppression > CORNER_PRONE_SUP and not WallReach.enabled)):
			return Corner.PRONE
	elif prone_ok and contact and (s.cls.has_bipod or s.suppression > 0.55
			or (mate_high and _deal_now(22) < 0.6) or _deal_now(24) < _low_bias * 0.5):
		return Corner.PRONE
	return Corner.KNEEL if _deal_now(23) < low else Corner.STAND




const KNEEL_BLIND: = 1.4
var _kneel_blind: = 0.0


func peek_seen(live: bool, delta: float) -> void :
	if _corner != Corner.KNEEL or (b.cp != null and b.cp.low):
		_kneel_blind = 0.0
		return
	_kneel_blind = 0.0 if live else _kneel_blind + delta
	if _kneel_blind > KNEEL_BLIND:
		_corner = Corner.STAND
		_kneel_blind = 0.0




func _corner_in(cp: CoverPoint) -> Vector3:
	var back: = maxf(0.0, ProneBody.ROOM_AHEAD + 0.2 - CoverSystem.STANDOFF)
	return cp.position + cp.normal * back + cp.lean_axis * (cp.step + 0.2 - ROLL_W)


func _corner_room(cp: CoverPoint) -> bool:
	if s.prone == null:
		return false
	var space: = s.get_world_3d().direct_space_state
	var a: = _corner_in(cp) + Vector3.UP * 0.22

	var q: = PhysicsRayQueryParameters3D.create(a, a + cp.lean_axis * (ROLL_W + 0.2), 
		Soldier.LAYER_WORLD, [s.get_rid()])
	q.collide_with_areas = false
	return space.intersect_ray(q).is_empty()





func act_corner(delta: float, peeking: bool) -> bool:
	var cp: = b.cp
	if cp == null or s.prone == null:
		return false
	var p: = s.prone
	var face: = - cp.normal
	face.y = 0.0
	if not s.is_prone():
		var at: = _corner_in(cp)
		if s.global_position.distance_to(at) > 0.35:
			if not s.is_moving():
				s.follow(PackedVector3Array([at]), Soldier.STRAFE_SPEED)
			s.set_stance(0.8)
			s.stop_aiming()
			return true
		p.panic = 0.0
		if not s.go_prone(0.35, face):
			_corner = Corner.KNEEL
			return false
		why = Why.CORNER
		TickCrew.count(drops, "CORNER")
		_log("DOWN CORNER")
		_corner_out = false
		return true
	why = Why.CORNER
	if not p.lying():
		s.stop_aiming()
		return true
	var out_side: = 1 if cp.lean_axis.dot(p.right()) >= 0.0 else -1
	if p.rolling():
		s.stop_aiming()
		b._exposed_t = 0.0
		return true
	if peeking and not _corner_out and p.settled():
		if p.roll(out_side, 0.75):
			_corner_out = true
			b._exposed_t = 0.0
			if not TickCrew.phase or TickCrew.tally(&"ProneTactics.corner_rollouts"):
				corner_rollouts += 1
			_log("CORNER rolls out")
		else:
			_corner = Corner.KNEEL
			s.get_up_from_prone(0.5, false)
		return true
	if not peeking and _corner_out and p.settled():
		if p.roll( - out_side, 0.6):
			_corner_out = false
		return true
	if peeking and _corner_out:

		p.set_lean(cp.lean_axis, CORNER_LEAN)
		_fire(delta)
	else:
		p.set_lean(Vector3.ZERO, 0.0)
		s.stop_aiming()
		s.face(face)
	return true




static func census_line() -> String:
	var parts: = []
	for k in WHY:
		if k != "" and drops.has(k):
			parts.append("%s %d" % [k.to_lower().replace(" ", "_"), drops[k]])
	return ("drops[%s] in cover %d wall[at %d short %d left %d near %d beside %d open %d] %s crawls %d/%d stuck %d cut %d rushes %d rolls %d rises %d shots %d"
		+ " corner[%d dealt: kneel %d prone %d out %d] crowd[lunge %d tight %d refused %d]"
		+ " recline[surprised %d behind %d up %d seen %d calm %d fast %d dealt-no %d room %d]"
		+ " freeze[began %d stranded %d]"
		+ " close[seen %d wall %d feet %d back %d belly %d room %d blank %d joined %d rolls %d turned %d panic %d over %d]") % [
		" ".join(parts), drops_in_cover, int(drops_by_wall.get("at", 0)), int(drops_by_wall.get("short", 0)), 
		int(drops_by_wall.get("left", 0)), 
		int(drops_by_wall.get("near", 0)), int(drops_by_wall.get("beside", 0)), 
		int(drops_by_wall.get("open", 0)), WallReach.census_line(), 
		crawls_arrived, crawls, crawls_stuck, crawls_cut, rushes, rolls, 
		rises, prone_shots, corner_deals, corner_kneels, corner_prones, corner_rollouts, 
		ProneBody.lunges, ProneBody.tight, ProneBody.crowd_refusals, 
		reclines, recline_behind, recline_ups, surprise_seen, surprise_calm, surprise_fast, 
		surprise_dealt_no, surprise_blocked, ProneBody.began_frozen, ProneBody.stranded, 
		close_seen, close_covered, close_stood, close_backs, close_bellies, close_no_room, 
		close_point_blank, close_joined, close_rolls, close_turned, close_panics, close_over]
