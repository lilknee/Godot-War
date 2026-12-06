class_name Surrender
extends RefCounted


























































































































































































































































const SCAN_EVERY: = 0.25
const EVAL_BUDGET: = 8
const DT_MAX: = 3.0
const SWEEP_EVERY: = 10.0

const EMPTY: Array = []



const THINK_EVERY: = 0.1





const W_SUPP: = 0.9

const FALLEN_R: = 11.0
const W_FALLEN: = 0.4
const FALLEN_CAP: = 3

const W_WOUNDS: = 0.9
const WOUND_FROM: = 0.8

const W_AMMO: = 0.9






const THREAT_R: = 34.0
const W_ODDS: = 0.25
const ODDS_CAP: = 4.0


const W_ARC: = 0.9
const ARC_FROM: = 1.22
const ARC_FULL: = 3.49

const W_LOSSES: = 0.6
const LOSS_FROM: = 0.34

const W_ARMOUR: = 0.5
const ARMOUR_R: = 40.0


const THREAT_CONF: = 0.3






const CLOSE_R: = 18.0
const CLOSE_EACH: = 0.35
const CLOSE_CAP: = 5




const FAR_R: = SoldierBrain.HEAR_RANGE
const FAR_EACH: = 0.1
const FAR_CAP: = 4
const CUT_HALF: = 0.61







const HELP_SHAKEN: = 0.5

const HULL_SUPPORT: = 0.6
const HULL_R: = 45.0



const RESOLVE_BASE: = 0.5
const RESOLVE_DISCIPLINE: = 0.9
const LEADER_RESOLVE: = 0.3




















const TOLERANCE: = 0.6
const SUPPORT_EASE: = 2.0
const RECOVER_FIGHT: = 0.03
const RECOVER_CALM: = 0.15

const BREAK_AT: = 8.0












const FLANK_ARC: = 1.92
const ENCIRCLED: = 3.93
const TRAPPED_HP: = 0.3
const PANIC_R: = 10.0







const CUT_COMPANY: = 2
const HURT_COMPANY: = 1
const PANIC_COMPANY: = 2


const SURRENDER_TO: = 2


const FLIGHT_LOCK: = 14.0
const AFTER_FLIGHT: = 0.35



const GIVE_UP_AGAIN: = true


const MATES_R: = 14.0
const GROUP_SHARE: = 0.5
const GROUP_MAX: = 2



static var old_giveup: = UserArgs.args.has("--oldgiveup")







static var k_reach: = 1.0
static var r_threat: = THREAT_R
static var r_panic: = PANIC_R
static var r_captor: = CAPTOR_R
static var r_clear: = WAIT_CLEAR
static var r_danger: = WAIT_DANGER_R




const W_CLOSE: = 1.0
const CLOSE_SHOCK_R: = 15.0
static var r_shock: = CLOSE_SHOCK_R







const HELP_NEAR_K: = 2.0
const HELP_NEAR_R: = 25.0




const REBREAK_UNDER: = 0.75




















static var fights_out: = not UserArgs.args.has("--oldfightson")
const PINNED_SUP: = 0.85




const CAPTOR_R: = 42.0
const MAX_GUARDS_PER_SQUAD: = 2
const MIN_LEFT_FIGHTING: = 1




const LEADER_LAST: = 60.0


const APPROACH_MAX: = 40.0





const WAIT_TIMEOUT: = 45.0
const WAIT_CLEAR: = 18.0












const RESCUE_R: = 7.0

const OWN_SECTION_R: = 40.0
static var rescue_on: = not UserArgs.args.has("--norescueprisoners")

static var hold_fire_on: = not UserArgs.args.has("--noholdfire")



static var _held_now: = 0












const UNTIE_AT: = 1.3
const UNTIE_TIME: = 1.4


const UNTIE_MAX: = 15.0


const FREER_DRIFT: = 3.0




const FREER_STALL: = 20.0
const UNREACHABLE_FOR: = 30.0
const FREER_REORDER: = 1.0
const FREER_AI_AFTER: = 2.0




const WAIT_DANGER_R: = 55.0
const WAIT_STOP_R: = 35.0
const WAIT_QUIET: = 6.0
const DANGER_EVERY: = 0.5
const DANGER_SEEN: = 8.0
const WAIT_COVER_R: = 9.0
const WAIT_COVER_FAR: = 14.0


const DANGER_SLACK: = 15.0


const WALL_WALK_MAX: = 12.0
const GUARD_SPOT_IN: = 0.7
const GUARD_SPOT_OUT: = 1.5
static var waits: = not UserArgs.args.has("--nocaptorwait")



static var clear_first: = not UserArgs.args.has("--noclearfirst")
const HELD_OFF_KEEP: = 3.0



static var carriers_on: = not UserArgs.args.has("--nopowcarriers")
const CARRIER_R: = 260.0
const CARRIER_STILL: = 0.3

static var escort_stop_on: = not UserArgs.args.has("--noescortstop")



const APPROACH_RUN: = 2.4
const APPROACH_SLOW_AT: = 7.0



const CUFF_STAND: = 0.95
const CUFF_TIME: = 2.2
const CUFF_AT: = 0.5



const ESCORT_GAP: = 2.2
const ESCORT_WAIT: = 5.0



const LEG: = 45.0

const REPATH: = 5.0


const REAR_WALK: = 48.0
const REAR_STEP: = 20.0
const REAR_EXTEND_MAX: = 3
const SAFE_CLEAR: = 24.0

const BASE_STANDOFF: = 9.5


const ARRIVE_R: = 2.6
const CONVERT_TIME: = 1.8





const STUCK_T: = 12.0
const STUCK_GIVE_UP: = 3
const MARCH_MAX: = 200.0



static var enabled: = true



static var always: = false










enum Phase{HANDS_UP, APPROACH, CUFF, MARCH, CONVERT, DESCEND, HOLD, WAIT, PEN, COLUMN, RIDE, WALK}
const PHASE_NAME: = ["HANDS UP", "APPROACH", "CUFF", "MARCH", "CONVERT", "DESCEND", "HOLD", "WAIT", 
	"PEN", "COLUMN", "RIDE", "WALK"]



const HOLD_GAP: = 1.7





const DESCEND_MAX: = 40.0


const REPLAN_HOLD: = 12.0

const JOIN_HOLD_R: = 4.0


class Captive extends RefCounted:
	var man: Soldier = null
	var captor: Soldier = null
	var phase: = Phase.HANDS_UP

	var t: = 0.0
	var total: = 0.0
	var dest: = Vector3.INF
	var home: = Vector3.INF
	var base: Node = null
	var extended: = 0
	var leg_to: = Vector3.INF
	var path_t: = 0.0
	var goal: = Vector3.INF


	var cap_goal: = Vector3.INF
	var cap_path_t: = 0.0


	var wedge_pos: = {}
	var wedge_t: = {}
	var best_d: = INF
	var stuck_t: = 0.0
	var stuck_n: = 0
	var deferred: = 0
	var done: = false
	var think: = 0.0
	var acc: = 0.0

	var kept: = false


	var hold_below: = false
	var hatch: Node = null
	var hold_at: = Vector3.INF




	var keeps: = false
	var hold_check_t: = 0.0



	var loud_at: = - INF
	var threat: = Vector3.INF
	var danger_t: = 0.0
	var wait_slot: CoverPoint = null
	var wait_at: = Vector3.INF
	var guard_at: = Vector3.INF
	var waited: = 0.0




	var freer: Soldier = null
	var freer_at: = Vector3.INF
	var freer_t: = 0.0
	var freeing: = false
	var free_t: = 0.0
	var untie_t: = 0.0




	var pen:
		get:
			return _pen_w.get_ref() if _pen_w != null else null
		set(v):
			_pen_w = weakref(v) if v != null else null
	var _pen_w: WeakRef = null
	var march_max: = 0.0


	var ride = null

	var asked: = false
	var ask_t: = 0.0
	var answered_t: = -1.0



	var freer_best: = INF
	var freer_stall: = 0.0
	var unreachable_t: = - INF

	var held_off_at: = - INF





	var parked: = false
	var forced: = false
	var cap_serial: = -1
	var recuff: = false



	var walk_team: = -1
	var walk_wait: = false
	var walk_t: = 0.0
	var walk_quiet: = false


var game: Node = null
var captives: Array = []

var pens: PrisonerPens = null

var walk = null


var held_total: = 0



static var keeps_prisoners: = not UserArgs.args.has("--rebelsturn")






static func keeper(team: int) -> bool:
	return keeps_prisoners and Faction.can_tunnel(Game.faction_of(team))






var gave: = 0
var fled: = 0
var cuffed: = 0
var converted: = 0
var released: = 0


var rescued: = 0
var last_rescue_gap: = -1.0


var taken: = 0



var held_offs: = 0
var stopped: = 0
var resumed: = 0
var to_carrier: = 0
var stale: = 0






var broke: = 0
var breaks: = {}

var fought: = 0









static var resolve_k: = {}
var routing: = {}



var _despair: = {}
var _seen_at: = {}
var _locked: = {}

var _ran: = {}



var _at_edge: = {}
var _fallen: = {}
var _fallen_at: = -1.0
var _cursor: = 0
var _sweep_t: = SWEEP_EVERY
var _last_why: = ""
var _room: = {}
var _scan_t: = 0.0

var _prescanned: = false
var _clock: = 0.0
var _buf: Array = []

var _dbuf: Array = []
var _dsq: Array = []


func _init(in_game: Node) -> void :
	game = in_game
	pens = PrisonerPens.new(self)
	walk = PrisonerWalk.new(self)


func clear() -> void :
	if pens != null:
		pens.clear()
	if walk != null:
		walk.clear()
	captives.clear()
	_held_now = 0
	routing.clear()


	resolve_k = {}
	_despair.clear()
	_seen_at.clear()
	_locked.clear()
	_ran.clear()
	_at_edge.clear()
	_fallen.clear()
	_fallen_at = -1.0
	_cursor = 0


	old_giveup = UserArgs.args.has("--oldgiveup")
	fights_out = not UserArgs.args.has("--oldfightson")
	k_reach = 1.0 if old_giveup else maxf(SoldierClass.reach_scale, 0.1)
	r_threat = THREAT_R * k_reach
	r_panic = PANIC_R * k_reach
	r_captor = CAPTOR_R * k_reach
	r_clear = WAIT_CLEAR * k_reach
	r_danger = WAIT_DANGER_R * k_reach
	r_shock = CLOSE_SHOCK_R * k_reach



func held_count() -> int:
	var n: = 0
	for c in captives:
		if (c as Captive).phase == Phase.HOLD:
			n += 1
	return n


func line() -> String:
	var held: = 0
	var waiting: = 0
	var marching: = 0
	var down: = 0
	var freeing: = 0
	var walking: = 0
	for c in captives:
		held += 1
		if (c as Captive).captor == null:
			waiting += 1
		if (c as Captive).phase == Phase.MARCH:
			marching += 1
		if (c as Captive).phase == Phase.WAIT:
			down += 1
		if (c as Captive).freer != null:
			freeing += 1
		if (c as Captive).phase == Phase.WALK:
			walking += 1


	var shaken: = 0
	for id in _despair:
		if float(_despair[id]) >= BREAK_AT * 0.5:
			shaken += 1
	return "[surrender] gave=%d fled=%d cuffed=%d converted=%d released=%d rescued=%d held=%d waiting=%d marching=%d shaken=%d wait=%d freeing=%d broke=%d heldoff=%d stopped=%d resumed=%d carrier=%d stale=%d walking=%d takenin=%d fought=%d" % [
		gave, fled, cuffed, converted, released, rescued, held, waiting, marching, shaken, 
		down, freeing, broke, held_offs, stopped, resumed, to_carrier, stale, walking, 
		int(walk.taken_in) if walk != null else 0, fought]




func seed(s: Soldier, d: float) -> void :
	if s == null or not is_instance_valid(s) or d <= 0.0:
		return
	var id: = s.get_instance_id()
	_despair[id] = maxf(float(_despair.get(id, 0.0)), minf(d, BREAK_AT * 0.85))



func despair_of(s: Soldier) -> float:
	if s == null or not is_instance_valid(s):
		return 0.0
	return float(_despair.get(s.get_instance_id(), 0.0))








func held_near(team: int, p: Vector3, r: float) -> bool:
	if captives.is_empty():
		return false
	var r2: = r * r
	for c in captives:
		var cap: Captive = c
		var m: = cap.man

		if cap.done or m == null or not is_instance_valid(m) or m.dead or m.team != team or m.below:
			continue
		var q: = m.global_position
		var dx: = q.x - p.x
		var dz: = q.z - p.z
		if dx * dx + dz * dz <= r2:
			return true
	return false




static func holds_fire(game: Node, team: int, p: Vector3, r: float) -> bool:
	if _held_now == 0 or not hold_fire_on or game == null:
		return false
	var s = game.get("surrender")
	return s != null and (s as Surrender).held_near(team, p, r)









func keep(s: Soldier) -> void :
	for c in captives:
		if (c as Captive).man == s and not (c as Captive).done:
			(c as Captive).kept = true


func record_of(s: Soldier) -> Captive:
	for c in captives:
		if (c as Captive).man == s:
			return c
	return null




func tick(delta: float) -> void :
	if game == null:
		return
	_clock += delta
	_held_now = captives.size()
	if not captives.is_empty():
		for i in range(captives.size() - 1, -1, -1):
			var c: Captive = captives[i]
			_tick_captive(c, delta)
			if c.done:



				_end_wait(c)
				_drop_freer(c)
				captives.remove_at(i)


	if pens != null and pens.busy():
		var tp: int = game._prof_begin() if game.has_method("_prof_begin") else 0
		pens.tick(delta)
		if game.has_method("_prof_end"):
			game._prof_end(&"prisoner_pens", tp)
	if not enabled:
		return
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = SCAN_EVERY
		if _prescanned:
			_prescanned = false
		else:
			var t0: int = game._prof_begin() if game.has_method("_prof_begin") else 0
			_scan()
			if game.has_method("_prof_end"):
				game._prof_end(&"surrender_scan", t0)







func prescan(next_delta: float) -> bool:
	if game == null or not enabled or _prescanned:
		return false
	if _scan_t - next_delta > 0.0:
		return false
	_prescanned = true
	_clock += next_delta
	_scan()
	_clock -= next_delta
	return true




func _scan() -> void :
	var all: Array = game.get("soldiers")
	if all == null or all.is_empty():
		return
	_room.clear()




	for c in captives:
		var cap: Captive = c

		if cap.captor == null and not cap.done and not cap.freeing and cap.phase != Phase.RIDE:


			if not PrisonerPens.penned(cap):
				_assign_captor(cap)
			if cap.captor == null and cap.freer == null:
				_send_ai_freer(cap)







	var n: = all.size()
	if _cursor >= n:
		_cursor = 0
	var budget: = EVAL_BUDGET
	var looked: = 0
	while looked < n and budget > 0:
		var s: Soldier = all[_cursor]
		_cursor = (_cursor + 1) % n
		looked += 1
		if s.dead or s.downed or s.surrendered or s.retired:
			continue
		var id: = s.get_instance_id()
		var dt: = clampf(_clock - float(_seen_at.get(id, _clock)), 0.0, DT_MAX)
		_seen_at[id] = _clock
		var why: = _refusal(s)

		if why == "calm" or why == "cqb":

			_relax(id, dt)
			continue
		if why != "":
			continue
		budget -= 1
		_judge(s, id, dt)

	_sweep_t -= SCAN_EVERY
	if _sweep_t <= 0.0:
		_sweep_t = SWEEP_EVERY
		_forget_the_gone()



func _judge(s: Soldier, id: int, dt: float) -> void :
	var a: = assess(s)
	if Royale.on and game.royale != null and not game.royale.may_give_up(s, a):
		_relax(id, dt)
		return
	var rate: float = a["net"]

	if rate > 0.0 and s.post_steady > 1.0:
		rate /= s.post_steady



	if float(_locked.get(id, -1.0)) > _clock:
		rate = - RECOVER_FIGHT
	var d: float = float(_despair.get(id, 0.0)) + rate * dt
	if d <= 0.0:
		_despair.erase(id)
		_at_edge.erase(id)
		return
	if Royale.on and d >= BREAK_AT * Royale.BREAK_K:
		_break(s, id, a)
		return
	if d < BREAK_AT:
		_despair[id] = d
		if d < BREAK_AT * REBREAK_UNDER and not _at_edge.is_empty():
			_at_edge.erase(id)
		return
	_break(s, id, a)


func _relax(id: int, dt: float) -> void :
	if not _despair.has(id):
		return
	var d: float = float(_despair[id]) - RECOVER_CALM * dt
	if d <= 0.0:
		_despair.erase(id)
		_at_edge.erase(id)
	else:
		_despair[id] = d
		if d < BREAK_AT * REBREAK_UNDER and not _at_edge.is_empty():
			_at_edge.erase(id)






func _break(s: Soldier, id: int, a: Dictionary) -> void :
	var b = s.brain
	var trap: = String(a["trap"])


	var fresh: = not _at_edge.has(id)
	if fresh:
		broke += 1



	var fights: = bool(a.get("fights", false))
	var again: = GIVE_UP_AGAIN and _ran.has(id) and int(a["close"]) <= GROUP_MAX\
	and int(a["far"]) == 0 and not fights
	if bool(a["can_give_up"]) and ((trap != "" and not fights) or always or again or (Royale.on and int(a["close"]) >= 1)):

		_tally("gave up" if fresh else "gave up from the edge")
		_despair.erase(id)
		_last_why = words(a)
		if trap == "" and again and not old_giveup:
			_last_why += "  (he ran before)"
		_give_up(s)
		return





	if trap == "" and a["from"] != Vector3.INF and not b.has_order():
		fled += 1
		_ran[id] = true
		_despair[id] = BREAK_AT * AFTER_FLIGHT
		_locked[id] = _clock + FLIGHT_LOCK
		if fresh:
			_say_break(s, "ran", "ran", a)
		else:
			_say_break(s, "ran from the edge", 
				"ran after %.0f s at the edge" % (_clock - float(_at_edge[id])), a)
		_at_edge.erase(id)
		b.flee_from(a["from"])
		return




	_despair[id] = BREAK_AT
	if not fresh:
		return
	_at_edge[id] = _clock

	if trap != "" and fights and bool(a["can_give_up"]):
		fought += 1
		_say_break(s, "fights it out", "fights it out (%s): he can still fight" % trap, a)
	elif trap != "":
		_say_break(s, "trapped", "trapped (%s) with nobody near enough to give up to" % trap, a)
	elif a["from"] == Vector3.INF:
		_say_break(s, "nothing known", "held: nothing he knows of to run from", a)
	else:
		_say_break(s, "held under an order", "held at the edge under an order", a)






func _say_break(s: Soldier, key: String, what: String, a: Dictionary) -> void :
	_tally(key)
	if old_giveup:
		return
	print("[surrender] %s %s broke at (%.0f, %.0f): %s  %s" % [_side(s), SoldierClass.TAG[s.cls.kind], 
		s.global_position.x, s.global_position.z, what, words(a)])


func _tally(key: String) -> void :
	breaks[key] = int(breaks.get(key, 0)) + 1





func assess(s: Soldier) -> Dictionary:
	var a: = {
		"why": "gone", "despair": 0.0, "net": - INF, "stress": 0.0, "support": 0.0, 
		"resolve": 0.0, "gain": 0.0, "t_sup": 0.0, "fallen": 0, "t_fallen": 0.0, "t_wounds": 0.0, 
		"t_ammo": 0.0, "enemies": 0, "t_odds": 0.0, "arc": 0.0, "t_arc": 0.0, 
		"lost": 0.0, "t_losses": 0.0, "t_armour": 0.0, "close": 0, "mid": 0, "far": 0, 
		"cut": 0, "spent": 0, "shaken": 0, "far_all": 0, "hull": false, "trap": "", 
		"can_give_up": false, 
		"from": Vector3.INF, "closest": INF, "hp": 1.0, "seen": 0, 


		"t_close": 0.0, "near": 0, "nearest": INF, 


		"can_fight": false, "fights": false, 
	}
	if s == null or not is_instance_valid(s):
		return a
	a["why"] = _refusal(s)
	a["despair"] = float(_despair.get(s.get_instance_id(), 0.0))
	var b = s.brain
	if b == null or not is_instance_valid(b):
		return a
	var p: = s.global_position
	var now: float = b._now()




	var bearings: = PackedFloat32Array()
	var eb: = PackedFloat32Array()
	var ed: = PackedFloat32Array()
	var centre: = Vector3.ZERO
	var centre_far: = Vector3.ZERO
	var closest: = INF
	var nearest: = INF
	var far2: = FAR_R * FAR_R

	var t2: = r_threat * r_threat
	for id in b.contacts:
		var c = b.contacts[id]

		if not is_instance_valid(c.enemy):
			continue
		var e: Soldier = c.enemy
		if e.dead or e.downed or e.surrendered or e.stowed():
			continue
		if c.confidence(now) < THREAT_CONF:
			continue
		var v: Vector3 = c.last_pos - p
		v.y = 0.0
		var l2: = v.length_squared()
		if l2 > far2 or l2 < 0.01:
			continue
		var ang: = atan2(v.x, v.z)
		var l: = sqrt(l2)
		eb.append(ang)
		ed.append(l)
		nearest = minf(nearest, l)
		centre_far += c.last_pos
		if l2 <= t2:
			bearings.append(ang)
			centre += c.last_pos
			closest = minf(closest, l)
	var enemies: = bearings.size()











	var close: = 0
	var mid: = 0
	var far: = 0
	var cut: = 0
	var spent: = 0
	var shaken: = 0
	var close2: = CLOSE_R * CLOSE_R







	var hpf: = clampf(s.hp / Soldier.MAX_HP, 0.0, 1.0)
	var close_shape: = hpf < TRAPPED_HP or closest < r_panic
	var near: = 0
	var near_r: = minf(maxf(HELP_NEAR_K * closest, HELP_NEAR_R), FAR_R)
	var near2: = near_r * near_r
	for o: Soldier in game.friends_near_into(s.team, p, FAR_R, _buf):
		if o == s or o.dead or o.downed or o.surrendered or o.retired:
			continue
		var w: = o.global_position - p
		w.y = 0.0
		var l2: = w.length_squared()
		if l2 > far2:
			continue
		if l2 <= t2:
			mid += 1
		if l2 <= close2:
			close += 1
			continue
		if far >= FAR_CAP:
			if close_shape and near == 0 and l2 <= near2\
			and not _cut_off(atan2(w.x, w.z), sqrt(l2), eb, ed) and _help_state(o) == 0:
				near += 1
			continue
		if _cut_off(atan2(w.x, w.z), sqrt(l2), eb, ed):
			cut += 1
			continue
		match _help_state(o):
			2: spent += 1
			1: shaken += 1
			_:
				far += 1
				if l2 <= near2:
					near += 1



	var hull: = false
	var armour: = false
	for veh in game.vehicles:
		if not is_instance_valid(veh) or veh.dead or veh.is_soft_skin():
			continue


		if s.below and TunnelNet.wall:
			break
		var d2: float = veh.global_position.distance_squared_to(p)
		if veh.team == s.team:
			hull = hull or d2 <= HULL_R * HULL_R
		elif not veh.is_battery():
			armour = armour or d2 <= ARMOUR_R * ARMOUR_R


	var lost: = 0.0
	var sq = b.squad
	var leader: = false
	if sq != null and is_instance_valid(sq):
		leader = sq.leader == b
		var total: = 0
		var down: = 0
		for m in sq.members:
			if m == null or not is_instance_valid(m) or m.body == null\
			or not is_instance_valid(m.body):
				continue
			total += 1
			if m.body.dead or m.body.downed or m.body.surrendered or m.body.retired:
				down += 1
		if total > 1:
			lost = float(down) / float(total)

	if _fallen_at != _clock:
		_build_fallen()
	var fallen: = _fallen_near(p, _fallen.get(s.team, {}))

	var t_sup: = W_SUPP * clampf(s.suppression, 0.0, 1.0)
	var t_fallen: = W_FALLEN * float(mini(fallen, FALLEN_CAP))
	var t_wounds: = W_WOUNDS * clampf((WOUND_FROM - hpf) / WOUND_FROM, 0.0, 1.0)
	var t_ammo: = 0.0
	var band: int = b.ammo_band
	if band == SoldierBrain.Ammo.DRY:
		t_ammo = W_AMMO
	elif band == SoldierBrain.Ammo.CRITICAL:
		t_ammo = W_AMMO * 0.55
	var t_odds: = W_ODDS * clampf(float(enemies - mid - 1), 0.0, ODDS_CAP)
	var arc: = arc_of(bearings)
	var t_arc: = W_ARC * clampf((arc - ARC_FROM) / (ARC_FULL - ARC_FROM), 0.0, 1.0)
	var t_losses: = W_LOSSES * clampf((lost - LOSS_FROM) / (1.0 - LOSS_FROM), 0.0, 1.0)
	var t_armour: = W_ARMOUR if armour else 0.0

	var t_close: = 0.0
	if not old_giveup and closest < r_shock:
		t_close = W_CLOSE * clampf((r_shock - closest) / r_shock, 0.0, 1.0)
	var stress: = t_sup + t_fallen + t_wounds + t_ammo + t_odds + t_arc + t_losses + t_armour\
	+ t_close
	var support: = CLOSE_EACH * float(mini(close, CLOSE_CAP))\
	+ FAR_EACH * float(mini(far, FAR_CAP)) + (HULL_SUPPORT if hull else 0.0)
	var resolve: = RESOLVE_BASE + RESOLVE_DISCIPLINE * float(b.discipline)\
	+ (LEADER_RESOLVE if leader else 0.0)
	if not resolve_k.is_empty():
		resolve *= float(resolve_k.get(s.team, 1.0))




	var trap: = trap_of(arc, close, far, hpf, closest, CUT_COMPANY, HURT_COMPANY, PANIC_COMPANY, 
		r_panic, true, -1 if old_giveup else near)


	if trap == "" and far == 0 and not routing.is_empty() and routing.has(s.get_instance_id())\
	and _exit_cut(p, routing[s.get_instance_id()], eb, ed):
		trap = "way back cut"

	a["t_sup"] = t_sup
	a["fallen"] = fallen
	a["t_fallen"] = t_fallen
	a["t_wounds"] = t_wounds
	a["t_ammo"] = t_ammo
	a["enemies"] = enemies
	a["t_odds"] = t_odds
	a["arc"] = arc
	a["t_arc"] = t_arc
	a["lost"] = lost
	a["t_losses"] = t_losses
	a["t_armour"] = t_armour
	a["close"] = close
	a["mid"] = mid
	a["far"] = far
	a["cut"] = cut
	a["spent"] = spent
	a["shaken"] = shaken
	a["far_all"] = far + spent + shaken
	a["hull"] = hull
	a["stress"] = stress
	a["support"] = support
	a["resolve"] = resolve
	var gain: = rate_of(stress, support, resolve)
	a["gain"] = gain
	a["net"] = gain - RECOVER_FIGHT
	a["trap"] = trap
	a["closest"] = closest
	a["hp"] = hpf
	a["seen"] = eb.size()
	a["t_close"] = t_close
	a["near"] = near
	a["nearest"] = nearest
	a["can_give_up"] = enemies >= SURRENDER_TO or (enemies > 0 and closest < r_panic)



	var can_fight: = fights_on(s)
	a["can_fight"] = can_fight
	a["fights"] = fights_out and can_fight and not (trap == "surrounded" and s.suppression >= PINNED_SUP)
	if enemies > 0:
		a["from"] = centre / float(enemies)
	elif not eb.is_empty():
		a["from"] = centre_far / float(eb.size())
	return a







static func rate_of(stress: float, support: float, resolve: float, 
		tol: = TOLERANCE, ease: = SUPPORT_EASE) -> float:
	return maxf(stress - tol, 0.0) / ((1.0 + ease * maxf(support, 0.0)) * maxf(resolve, 0.3))





















static func trap_of(arc: float, close: int, far: int, hp: float, closest: float, 
		cut: = CUT_COMPANY, hurt: = HURT_COMPANY, panic: = PANIC_COMPANY, 
		panic_r: = PANIC_R, veto: = true, near: = -1) -> String:
	var near_help: = far if near < 0 else mini(near, far)
	if veto and near_help > 0:
		return ""
	if not veto or far == 0:
		if arc >= ENCIRCLED:
			return "surrounded"
		if arc >= FLANK_ARC and far == 0 and close <= cut:
			return "cut off"
	if hp < TRAPPED_HP and close <= hurt:
		return "wounded"
	if closest < panic_r and close <= panic:
		return "point-blank"
	return ""







func _help_state(o: Soldier) -> int:
	var oid: = o.get_instance_id()
	if float(_locked.get(oid, -1.0)) > _clock or ( not routing.is_empty() and routing.has(oid)):
		return 2
	var ob = o.brain
	if ob != null and is_instance_valid(ob) and bool(ob._pinned):
		return 2
	if float(_despair.get(oid, 0.0)) >= BREAK_AT * HELP_SHAKEN:
		return 1
	return 0





static func fights_on(s: Soldier) -> bool:
	if s == null or not is_instance_valid(s) or s.dead or s.downed:
		return false
	var b = s.brain
	if b == null or not is_instance_valid(b):
		return false
	if int(b.ammo_band) >= SoldierBrain.Ammo.CRITICAL:
		return false
	return s.hp / Soldier.MAX_HP >= TRAPPED_HP




static func _exit_cut(p: Vector3, exit: Vector3, eb: PackedFloat32Array, ed: PackedFloat32Array) -> bool:
	var v: = exit - p
	v.y = 0.0
	if v.length_squared() < 4.0:
		return false
	return _cut_off(atan2(v.x, v.z), v.length(), eb, ed)





static func _cut_off(ang: float, dist: float, eb: PackedFloat32Array, 
		ed: PackedFloat32Array) -> bool:
	for i in eb.size():
		if ed[i] < dist and absf(wrapf(eb[i] - ang, - PI, PI)) < CUT_HALF:
			return true
	return false




func _build_fallen() -> void :
	_fallen_at = _clock
	_fallen.clear()
	for s: Soldier in game.soldiers:
		if not (s.dead or s.downed) or s.retired:
			continue
		var g: Dictionary = _fallen.get(s.team, {})
		if g.is_empty():
			_fallen[s.team] = g
		var k: = _cell(s.global_position)
		if not g.has(k):
			g[k] = []
		(g[k] as Array).append(s.global_position)


func _forget_the_gone() -> void :
	for d: Dictionary in [_despair, _seen_at, _locked, _ran, _at_edge]:
		for id in d.keys():
			if not is_instance_id_valid(id):
				d.erase(id)
	for id in _locked.keys():
		if float(_locked[id]) <= _clock:
			_locked.erase(id)


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / FALLEN_R)), int(floor(p.z / FALLEN_R)))



func _refusal(s: Soldier) -> String:
	if s == null or not is_instance_valid(s):
		return "gone"
	if s.dead or s.downed or s.surrendered or s.retired:
		return "down"
	if s.guarding != null:
		return "guarding"
	if s.in_melee:
		return "brawl"
	if s.carrier != null:
		return "aboard"
	if s.blast_helpless():
		return "thrown"
	if s.vaulting() or s.diving() or s.throwing or s.cover_entry_active():
		return "mid-act"
	var b = s.brain
	if b == null or not is_instance_valid(b) or b.suspended:
		return "no-brain"

	if b.direct_on:
		return "direct"


	if preload("res://scripts/ai/cqb_home.gd").no_surrender(s):
		return "cqb"


	var k: int = s.cls.kind
	if k == SoldierClass.Kind.MORTAR or k == SoldierClass.Kind.MORTAR_AMMO:
		return "mortar"

	if k == SoldierClass.Kind.ATGM or k == SoldierClass.Kind.ATGM_AMMO:
		return "atgm"


	if SoldierClass.is_recon(k):
		return "recon"





	if s.suppression < 0.15 and not b.in_danger():
		return "calm"
	return ""



func _fallen_near(p: Vector3, fallen: Dictionary) -> int:
	var r2: = FALLEN_R * FALLEN_R
	var ck: = _cell(p)
	var n: = 0
	for dz in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var bucket: Array = fallen.get(Vector2i(ck.x + dx, ck.y + dz), EMPTY)
			for q: Vector3 in bucket:
				if q.distance_squared_to(p) <= r2:
					n += 1
	return n





func explain(s: Soldier) -> String:
	return words(assess(s))



static func words(a: Dictionary) -> String:
	var why: String = a["why"]
	var closest: float = a["closest"]
	return ("may=%s despair=%.1f/%.1f rate=%+.2f | stress %.2f: sup %.2f fallen %d=%.2f wounds %.2f "\
	+ "ammo %.2f odds %dv%d=%.2f arc %.0fdeg=%.2f lost %.0f%%=%.2f armour %.2f close-in %s=%.2f | support %.2f: "\
	+ "close %d far %d (near %d) cut %d spent %d shaken %d hull %s | resolve %.2f | trap=%s to=%s canfight=%s fights=%s") % [
		("yes" if why == "" else why), float(a["despair"]), BREAK_AT, float(a["net"]), 
		float(a["stress"]), float(a["t_sup"]), int(a["fallen"]), float(a["t_fallen"]), 
		float(a["t_wounds"]), float(a["t_ammo"]), int(a["enemies"]), int(a["mid"]) + 1, float(a["t_odds"]), 
		rad_to_deg(float(a["arc"])), float(a["t_arc"]), float(a["lost"]) * 100.0, 
		float(a["t_losses"]), float(a["t_armour"]), 
		("-" if closest == INF else "%.0fm" % closest), float(a.get("t_close", 0.0)), 
		float(a["support"]), int(a["close"]), 
		int(a["far"]), int(a.get("near", 0)), int(a["cut"]), int(a["spent"]), int(a["shaken"]), 
		str(a["hull"]), float(a["resolve"]), 
		("-" if String(a["trap"]) == "" else String(a["trap"])), str(a["can_give_up"]), 
		("yes" if bool(a.get("can_fight", false)) else "no"), ("yes" if bool(a.get("fights", false)) else "no")]









static func arc_of(bearings: PackedFloat32Array) -> float:
	if bearings.size() < 2:
		return 0.0
	var a: = bearings.duplicate()
	a.sort()
	var widest: = 0.0
	for i in a.size():
		var nxt: float = a[(i + 1) % a.size()] + (TAU if i == a.size() - 1 else 0.0)
		widest = maxf(widest, nxt - a[i])
	return TAU - widest



static func surrounded(bearings: PackedFloat32Array) -> bool:
	return arc_of(bearings) >= FLANK_ARC



func _mates_near(s: Soldier) -> Array:
	var out: Array = []
	var p: = s.global_position
	var r2: = MATES_R * MATES_R
	for o: Soldier in game.near(p, MATES_R):
		if o == s or o.team != s.team or o.dead or o.downed or o.surrendered:
			continue
		if o.global_position.distance_squared_to(p) <= r2:
			out.append(o)
	return out






func _give_up(s: Soldier) -> void :
	var group: Array = [s]
	for o in _mates_near(s):
		if group.size() > GROUP_MAX:
			break
		if _refusal(o) != "":
			continue

		if fights_out and fights_on(o):
			continue
		if float(_despair.get(o.get_instance_id(), 0.0)) >= BREAK_AT * GROUP_SHARE:
			group.append(o)
	for m in group:
		_take(m)



func force(s: Soldier) -> bool:
	if s == null or not is_instance_valid(s) or s.surrendered or s.dead or s.downed:
		return false
	_take(s)
	return s.surrendered


func _take(m: Soldier) -> void :




	if m.surrendered or m.dead or m.downed or m.in_melee or m.carrier != null\
	or m.blast_helpless():
		return




	for x in captives:
		var old: Captive = x
		if not old.done and old.man == m:
			_retire_record(old)
	m.surrender_now()
	if not m.surrendered:
		return
	if m.brain != null and is_instance_valid(m.brain):
		m.brain.lend_body()


		m.brain.contacts.clear()
	var c: = Captive.new()
	c.man = m
	c.think = randf() * THINK_EVERY
	captives.append(c)
	gave += 1
	_despair.erase(m.get_instance_id())


	_at_edge.erase(m.get_instance_id())




	var id: = m.get_instance_id()
	var gone: = {id: true}
	for o: Soldier in game.soldiers:
		if o.team != m.team and o.brain != null and is_instance_valid(o.brain):
			o.brain.forget_soldiers(gone)
	for sq in game.squads:
		if sq.team == m.team:
			continue
		sq.known.erase(id)
		if sq.focus == m:
			sq.focus = null
	print("[surrender] %s %s gave up at (%.0f, %.0f)%s" % [
		Game.TEAM_NAME[m.team % Game.TEAM_NAME.size()], 
		SoldierClass.TAG[m.cls.kind], m.global_position.x, m.global_position.z, 
		("" if _last_why == "" else "  " + _last_why)])
	_last_why = ""
	_assign_captor(c)






func _retire_record(c: Captive) -> void :
	if not PrisonerPens.penned(c):
		_free_guard(c.captor)
	elif c.pen != null:
		(c.pen.members as Array).erase(c)
	_drop_freer(c)
	_end_wait(c)
	c.captor = null
	c.ride = null
	c.done = true
	stale += 1




func _assign_captor(c: Captive) -> void :
	var mv = c.man
	if mv == null or not is_instance_valid(mv):
		return
	var m: Soldier = mv
	if m.dead or m.downed or m.retired or not m.surrendered:
		return

	if c.parked:
		return




	if PrisonerWalk.enabled and not Royale.on:
		if c.phase == Phase.WALK or c.walk_wait:
			return
		var who: = _gave_up_to(c)
		if who != null:
			walk.begin(c, who)
		return
	var p: = m.global_position
	var best: Soldier = null
	var best_s: = INF

	for o: Soldier in game.enemies_near_into(m.team, p, r_captor, _buf):
		if not _can_guard(o):
			continue
		var d: = o.global_position.distance_to(p)
		if d > r_captor:
			continue
		var score: = d
		if o.brain.get("_target") == m or o.aiming and o.aim_point.distance_to(p) < 2.5:
			score -= 12.0
		if o.brain.has_order():
			score += 8.0




		if _leads(o):
			score += LEADER_LAST * k_reach
		if score < best_s:
			best_s = score
			best = o
	if best == null:
		return

	if clear_first and _hold_off(c, best):
		return
	_set_captor(c, best)





func _gave_up_to(c: Captive) -> Soldier:
	var m: = c.man
	var p: = m.global_position
	var best: Soldier = null
	var best_s: = INF
	for o: Soldier in game.enemies_near_into(m.team, p, r_captor, _buf):
		if o.dead or o.downed or o.surrendered or o.retired or o.stowed() or o.below != m.below:
			continue
		var d: = o.global_position.distance_to(p)
		if d > r_captor:
			continue
		var score: = d
		if o.brain != null and is_instance_valid(o.brain) and (o.brain.get("_target") == m\
		or o.aiming and o.aim_point.distance_to(p) < 2.5):
			score -= 12.0
		if score < best_s:
			best_s = score
			best = o
	return best




func _set_captor(c: Captive, best: Soldier) -> void :
	var m: = c.man
	var p: = m.global_position
	c.captor = best
	m.captor = best
	best.guarding = m
	taken += 1
	if best.brain.squad != null:
		_room.erase(best.brain.squad)


	var fo = best.brain.get("field_order")
	if fo != null and is_instance_valid(fo) and fo.has_method("release"):
		fo.release(best.brain)
	best.brain.lend_body()
	best.set_guard_gait()
	c.cap_serial = int(best.brain.direct_serial)
	c.goal = Vector3.INF
	c.path_t = 0.0
	c.deferred = 0
	c.t = 0.0
	c.phase = Phase.MARCH if m.cuffed else Phase.APPROACH
	if Royale.on:
		c.phase = Phase.APPROACH
	if c.phase == Phase.MARCH and c.dest == Vector3.INF:
		_plan_destination(c)
	print("[surrender] %s %s is taken by %s %s, %.0f m off%s" % [
		_side(m), SoldierClass.TAG[m.cls.kind], _side(best), 
		SoldierClass.TAG[best.cls.kind], best.global_position.distance_to(p), 
		(" after %.0f s with his hands up" % c.total) if clear_first and c.total > 1.0 else ""])


	if c.phase == Phase.MARCH and _must_wait(c):
		_begin_wait(c)







func _hold_off(c: Captive, o: Soldier) -> bool:
	if c.forced:
		return false
	var p: = c.man.global_position
	var at: = _danger_near(o.team, p, r_danger)
	if at == Vector3.INF:
		at = _under_fire(o, false)
	if at != Vector3.INF:
		c.loud_at = _clock
		c.threat = at
	if _clock - c.loud_at >= WAIT_QUIET:
		return false
	if _clock - c.held_off_at > HELD_OFF_KEEP:
		held_offs += 1
		print("[surrender] %s holds off taking %s %s: %s" % [_side(o), _side(c.man), 
			SoldierClass.TAG[c.man.cls.kind], "fighting %.0f m off" % _flat(c.threat, p)
				if c.threat != Vector3.INF else "under fire"])
	c.held_off_at = _clock
	return true


static func _side(s: Soldier) -> String:
	return Game.TEAM_NAME[s.team % Game.TEAM_NAME.size()]



static func _leads(o: Soldier) -> bool:
	var b = o.brain
	if b == null or not is_instance_valid(b):
		return false
	var sq = b.squad
	return sq != null and is_instance_valid(sq) and sq.leader == b and sq.alive().size() > 1




func _can_guard(o: Soldier, by_hand: = false) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	if o.dead or o.downed or o.surrendered or o.retired or o.guarding != null:
		return false
	if o.in_melee or o.carrier != null or o.blast_helpless()\
	or o.vaulting() or o.diving() or o.throwing or o.digging:
		return false
	var b = o.brain
	if b == null or not is_instance_valid(b) or b.suspended:
		return false
	if b.direct_on and not by_hand:
		return false
	var k: int = o.cls.kind
	if k == SoldierClass.Kind.DRONE or k == SoldierClass.Kind.MORTAR\
	or k == SoldierClass.Kind.MORTAR_AMMO:
		return false
	var st: int = b.state
	if st == SoldierBrain.State.RESCUE_GO or st == SoldierBrain.State.RESCUE_DRAG\
	or st == SoldierBrain.State.RESCUE_HEAL or st == SoldierBrain.State.ESCORT:
		return false
	var sq = b.squad
	if not by_hand and sq != null and not _squad_has_room(sq):
		return false
	return true





func _squad_has_room(sq) -> bool:
	var got = _room.get(sq)
	if got == null:
		var live: Array = sq.alive()
		var guards: = 0
		for mb in live:
			if mb.body.guarding != null:
				guards += 1
		got = guards < MAX_GUARDS_PER_SQUAD\
		and live.size() - guards - 1 >= MIN_LEFT_FIGHTING
		_room[sq] = got
	return got


func _captor_ok(c: Captive) -> bool:
	var o: = c.captor


	return o != null and is_instance_valid(o) and not o.dead and not o.downed\
	and not o.blast_helpless() and o.guarding == c.man and not o.in_melee



func _free_guard(guard) -> void :



	if guard == null or not is_instance_valid(guard):
		return
	var o: = guard as Soldier
	if o == null:
		return
	o.guarding = null
	o.clear_guard_gait()
	o.stop_aiming()
	o.end_station()
	o.halt()

	o.set_stance(0.0)
	if not o.dead and o.brain != null and is_instance_valid(o.brain):
		o.brain.take_body_back()



func _captor_why(c: Captive) -> String:
	var o: = c.captor
	if o == null or not is_instance_valid(o):
		return "gone"
	if o.dead:
		return "killed"
	if o.downed:
		return "down"
	if o.blast_helpless():
		return "thrown"
	if o.in_melee:
		return "jumped"
	if o.guarding != c.man:
		return "reassigned"
	return "?"


func _lose_captor(c: Captive, why: = "") -> void :
	if Royale.on and game.royale != null:
		game.royale.note_captor_lost(c.man)
	if why != "" and c.man != null and is_instance_valid(c.man):
		print("[surrender] %s %s lost his guard (%s)" % [
			_side(c.man), SoldierClass.TAG[c.man.cls.kind], why])
	_end_wait(c)
	_free_guard(c.captor)
	c.captor = null
	if c.man != null and is_instance_valid(c.man):
		c.man.captor = null
		c.man.halt()

		c.man.set_stance(0.0)
	c.phase = Phase.HANDS_UP
	c.t = 0.0




func _tick_captive(c: Captive, delta: float) -> void :


	if c.done:
		return



	var mv = c.man
	if mv == null or not is_instance_valid(mv) or mv.retired:
		if not PrisonerPens.penned(c):
			_free_guard(c.captor)
		c.done = true
		return
	var m: Soldier = mv


	if not m.surrendered:
		_retire_record(c)
		return
	if m.dead or m.downed:



		_end(c, false)
		return


	if c.phase == Phase.RIDE:
		c.t += delta
		var rv = c.ride
		if rv == null or not is_instance_valid(rv):
			_ride_lost(c)
		return
	var penned: = PrisonerPens.penned(c)


	if not penned and c.captor != null and not _captor_ok(c):
		_lose_captor(c, _captor_why(c))

	if escort_stop_on and not penned and c.captor != null and _ordered_away(c):
		stop_escort(c)
	c.t += delta
	c.total += delta
	c.acc += delta
	_hold_aim(c, delta)
	c.think -= delta
	if c.think > 0.0:
		return
	c.think = THINK_EVERY
	var dt: = c.acc
	c.acc = 0.0
	if c.captor != null and not penned:
		_tick_danger(c, dt)
	if c.freer != null:
		_tick_freer(c, dt)
		if c.done:
			return
	match c.phase:
		Phase.PEN, Phase.COLUMN:


			if c.captor == null and c.freer == null and _try_rescue(c):
				return
			if not c.done and c.freer == null:
				pens.tick_member(c, dt)
		Phase.HANDS_UP:
			_tick_hands_up(c, dt)
		Phase.WALK:

			walk.tick(c, dt)
			if not c.done and c.phase == Phase.WALK and c.leg_to != Vector3.INF:
				_watch_wedge(c, m, c.leg_to, dt)
		Phase.APPROACH:
			_tick_approach(c, dt)
			if c.captor != null:
				_watch_wedge(c, c.captor, c.goal, dt)
		Phase.CUFF:
			_tick_cuff(c, dt)
		Phase.MARCH:
			_tick_march(c, dt)
			_watch_wedge(c, m, c.leg_to, dt)
			if c.captor != null and c.cap_goal != Vector3.INF:
				_watch_wedge(c, c.captor, c.cap_goal, dt)
		Phase.CONVERT:
			_tick_convert(c, dt)
		Phase.DESCEND:
			_tick_descend(c, dt)
		Phase.HOLD:
			_tick_hold(c, dt)
		Phase.WAIT:
			_tick_wait(c, dt)
			if c.wait_at != Vector3.INF:
				_watch_wedge(c, m, c.wait_at, dt)





const WEDGE_FOR: = 1.1
const WEDGE_MOVE_M: = 0.35













func _watch_wedge(c: Captive, who: Soldier, goal: Vector3, dt: float) -> void :
	var id: = who.get_instance_id()
	if goal == Vector3.INF or not who.is_moving() or who.traversing_trench()\
	or who.keeping_station():
		c.wedge_pos[id] = who.global_position
		c.wedge_t[id] = 0.0
		return
	var last: Vector3 = c.wedge_pos.get(id, Vector3.INF)
	if last == Vector3.INF or who.global_position.distance_to(last) >= WEDGE_MOVE_M:
		c.wedge_pos[id] = who.global_position
		c.wedge_t[id] = 0.0
		return
	c.wedge_t[id] = float(c.wedge_t.get(id, 0.0)) + dt
	if float(c.wedge_t[id]) < WEDGE_FOR:
		return
	c.wedge_t[id] = 0.0
	c.wedge_pos[id] = who.global_position
	var want: = who.move_speed if who.move_speed > 0.05\
	else GaitAnim.GUARD_SPEED / maxf(who.cls.move_scale, 0.3)
	var tr = game.get("trench")
	if tr != null and tr.runs != null and tr.runs.contains(who.global_position):
		var runs: TrenchRuns = tr.runs
		var here: = Vector2(who.global_position.x, who.global_position.z)
		var node: int = runs._gnearest(here, 3.0, true)
		if node >= 0:
			var q: Vector2 = runs._gp[node]
			var centre: = Vector3(q.x, - TrenchRuns.DEPTH, q.y)
			var tail: PackedVector3Array = runs.route(centre, goal)
			if tail.is_empty():
				tail = PackedVector3Array([goal])
			tail.insert(0, centre)
			who.follow(tail, want)
			return
	who.follow(PackedVector3Array([goal]), want)






func _hold_aim(c: Captive, delta: float) -> void :
	var cap: = c.captor

	if cap == null or c.phase == Phase.HANDS_UP or PrisonerPens.penned(c):
		return
	if c.phase == Phase.CONVERT and c.t >= CONVERT_TIME * 0.45:
		if cap.aiming:
			cap.stop_aiming()
		return
	cap.aim(c.man.chest_position(), delta, true)


func _tick_hands_up(c: Captive, dt: = 0.0) -> void :
	c.man.halt()


	if c.freer != null:
		return
	if c.captor == null and _try_rescue(c):
		return


	if c.walk_wait:
		c.t = 0.0
		if walk.hull_rescue(c):
			return
		walk.replan(c, dt)
		return


	if c.parked:
		c.t = 0.0
		return

	if _clock - c.held_off_at < HELD_OFF_KEEP:
		c.t = minf(c.t, WAIT_TIMEOUT * 0.6)
	if c.captor != null or c.t < WAIT_TIMEOUT:
		return


	for o: Soldier in game.enemies_near_into(c.man.team, c.man.global_position, 
			r_clear, _buf):
		if not o.dead and not o.downed and not o.surrendered\
		and o.global_position.distance_to(c.man.global_position) < r_clear:
			c.t = WAIT_TIMEOUT * 0.6
			return
	_end(c, true)





func _ordered_away(c: Captive) -> bool:
	var ph: = c.phase
	if ph != Phase.APPROACH and ph != Phase.CUFF and ph != Phase.MARCH and ph != Phase.WAIT:
		return false
	var cap: = c.captor
	if c.cap_serial < 0 or cap.brain == null or not is_instance_valid(cap.brain)\
	or int(cap.brain.direct_serial) == c.cap_serial:
		return false
	return game.has_method("human_team") and game.human_team(cap.team)





func stop_escort(c: Captive) -> void :
	var m: = c.man
	var cap: = c.captor
	print("[surrender] %s %s let %s %s stand where he was: his player's order" % [_side(cap), 
		SoldierClass.TAG[cap.cls.kind], _side(m), SoldierClass.TAG[m.cls.kind]])
	_end_wait(c)


	cap.end_station()
	_free_guard(cap)
	c.captor = null
	c.cap_serial = -1
	c.forced = false
	c.ride = null
	c.pen = null
	c.dest = Vector3.INF
	c.leg_to = Vector3.INF
	c.goal = Vector3.INF
	c.cap_goal = Vector3.INF
	c.phase = Phase.HANDS_UP
	c.t = 0.0
	c.parked = true
	m.captor = null
	m.halt()
	m.set_stance(0.0)

	if m.cuffed:
		m.cuffed = false
		c.recuff = true
	stopped += 1







func take_by(pr: Soldier, who) -> bool:
	if not escort_stop_on or pr == null or not is_instance_valid(pr) or who == null\
	or not is_instance_valid(who):
		return false
	var c: = record_of(pr)
	if c == null or c.done or c.captor != null or c.freeing or c.phase != Phase.HANDS_UP\
	or PrisonerPens.penned(c) or not pr.surrendered or pr.dead or pr.downed or pr.retired:
		return false
	var ov = who.get("body")
	if ov == null or not is_instance_valid(ov):
		return false
	var o: Soldier = ov
	if o.team == pr.team or o.below != pr.below or not _can_guard(o, true):
		return false
	c.parked = false
	c.forced = true
	resumed += 1
	print("[surrender] %s %s sent by his player to take %s %s, %.0f m off" % [_side(o), 
		SoldierClass.TAG[o.cls.kind], _side(pr), SoldierClass.TAG[pr.cls.kind], 
		_flat(o.global_position, pr.global_position)])
	_set_captor(c, o)
	return true







static func takeable(pr, seen: = true) -> bool:


	if PrisonerWalk.enabled and not Royale.on:
		return false
	if not escort_stop_on or pr == null or not is_instance_valid(pr) or not (pr is Soldier):
		return false
	var s: Soldier = pr
	if not s.surrendered or s.dead or s.downed or s.retired or s.penned or (seen and not s.visible):
		return false
	if s.stowed() or (s.carrier != null and is_instance_valid(s.carrier)):
		return false
	return s.captor == null or not is_instance_valid(s.captor)




func _ride_lost(c: Captive) -> void :
	var m: = c.man
	c.ride = null
	m.carrier = null
	m.on_hull = false
	m.set_bay_hidden(false)
	m.collision_layer = Soldier.LAYER_SOLDIER
	m.collision_mask = Soldier.BODY_MASK
	m.global_position = _free(m.global_position)
	m.reset_physics_interpolation()
	c.phase = Phase.HANDS_UP
	c.t = 0.0
	c.leg_to = Vector3.INF
	c.dest = Vector3.INF
	print("[surrender] %s %s out of a hull that went from under him" % [_side(m), 
		SoldierClass.TAG[m.cls.kind]])




func _try_rescue(c: Captive) -> bool:
	if not rescue_on or c.kept:
		return false
	var m: = c.man
	if m == null or not is_instance_valid(m) or m.dead or m.downed:
		return false
	var best: Soldier = null
	var best_d: = RESCUE_R
	for o: Soldier in game.friends_near_into(m.team, m.global_position, RESCUE_R, _buf):
		if o == m or o.dead or o.downed or o.surrendered or o.retired or o.stowed()\
		or o.below != m.below:
			continue


		if o.brain == null or not is_instance_valid(o.brain) or o.brain.suspended:
			continue


		if not _can_free(o):
			continue
		var d: = _flat(o.global_position, m.global_position)
		if d < best_d:
			best_d = d
			best = o
	if best == null:
		return false
	c.freer = best
	c.freer_at = Vector3.INF
	c.freer_best = INF
	c.freer_stall = 0.0
	_start_freeing(c)
	return true




func _cut_loose(c: Captive, by: Soldier) -> void :
	var m: = c.man

	var pen = c.pen if PrisonerPens.penned(c) else null
	if pen != null and pens != null:
		pens.note_freed(pen, m, by, PrisonerPens.Freed.RAID)
	rescued += 1
	last_rescue_gap = _flat(by.global_position, m.global_position)
	var own = m.brain.squad if m.brain != null and is_instance_valid(m.brain) else null
	var theirs = by.brain.squad if by.brain != null and is_instance_valid(by.brain) else null
	print("[surrender] %s %s rescued by %s %s, %.1f m off%s" % [_side(m), 
		SoldierClass.TAG[m.cls.kind], _side(by), SoldierClass.TAG[by.cls.kind], 
		_flat(by.global_position, m.global_position), " in the tunnel" if m.below else ""])
	_end(c, true)

	if theirs != null and is_instance_valid(theirs) and theirs != own\
	and m.brain != null and is_instance_valid(m.brain):
		var own_near: bool = own != null and is_instance_valid(own)\
		and not (own.alive() as Array).is_empty()\
		and (own.centre() as Vector3).distance_to(m.global_position) < OWN_SECTION_R
		if not own_near and game.has_method("transfer_man"):
			game.transfer_man(m.brain, theirs)











func send_freer(pr: Soldier, who) -> bool:
	if not rescue_on or pr == null or not is_instance_valid(pr) or who == null\
	or not is_instance_valid(who):
		return false
	var c: = record_of(pr)
	var o: Soldier = who.body
	if c == null or c.done or c.freeing or o == null or not is_instance_valid(o) or o == pr\
	or o.team != pr.team or o.dead or o.downed or o.surrendered or o.retired\
	or o.carrier != null or who.suspended or o.guarding != null:
		return false
	if c.freer != null and c.freer != o:
		_drop_freer(c)
	c.freer = o
	c.freer_t = FREER_REORDER
	c.freer_best = INF
	c.freer_stall = 0.0
	_order_freer(c)
	print("[surrender] %s %s is sent for the prisoner, %.0f m off" % [_side(o), 
		SoldierClass.TAG[o.cls.kind], _flat(o.global_position, pr.global_position)])
	return true





func _order_freer(c: Captive) -> void :
	var o: = c.freer
	c.freer_at = c.man.global_position
	o.brain.take_order(c.freer_at, null, RESCUE_R - 2.0, true)




func _tick_freer(c: Captive, delta: float) -> void :
	var o: = c.freer
	var m: = c.man
	if o == null or not is_instance_valid(o) or o.dead or o.downed or o.surrendered\
	or o.retired or o.brain == null or not is_instance_valid(o.brain):
		_drop_freer(c)
		return
	if c.freeing:
		if c.captor != null:


			_stop_freeing(c)
			return
		_untie(c, delta)
		return
	var b = o.brain


	if b.suspended or c.freer_at == Vector3.INF or not b.has_order()\
	or b.order_at.distance_to(c.freer_at) > 0.6:
		c.freer_at = Vector3.INF
		_drop_freer(c)
		return
	c.freer_t -= delta
	if c.freer_t <= 0.0 and _flat(c.freer_at, m.global_position) > FREER_DRIFT:
		c.freer_t = FREER_REORDER
		_order_freer(c)
	var gap: = _flat(o.global_position, m.global_position)
	if gap < c.freer_best - 1.0:
		c.freer_best = gap
		c.freer_stall = 0.0
	else:
		c.freer_stall += delta
	if gap > RESCUE_R and c.freer_stall >= FREER_STALL:
		print("[surrender] %s %s cannot reach the prisoner, %.0f m off" % [_side(o), 
			SoldierClass.TAG[o.cls.kind], gap])
		c.unreachable_t = _clock
		var talk = game.get("squad_talk")
		if talk != null:
			talk.pen_line(o, &"cant_reach")
		_drop_freer(c)
		return
	if c.captor == null and o.below == m.below and gap <= RESCUE_R:
		_start_freeing(c)




func _start_freeing(c: Captive) -> void :
	var o: = c.freer
	o.brain.lend_body()
	c.freeing = true
	c.free_t = 0.0
	c.untie_t = 0.0
	c.goal = Vector3.INF
	c.path_t = 0.0


func _stop_freeing(c: Captive) -> void :
	var o: = c.freer
	c.freeing = false
	c.untie_t = 0.0
	if c.freer_at == Vector3.INF:
		_drop_freer(c)
		return
	if o != null and is_instance_valid(o) and not o.dead and o.brain != null\
	and is_instance_valid(o.brain):
		o.halt()
		o.brain.take_body_back()




func _untie(c: Captive, delta: float) -> void :
	var o: = c.freer
	var m: = c.man
	m.halt()
	c.free_t += delta
	if c.free_t > UNTIE_MAX:
		print("[surrender] the man sent to cut him loose could not reach him")
		_drop_freer(c)
		return
	var to: = m.global_position - o.global_position
	to.y = 0.0
	var d: = to.length()
	var dir: = to / d if d > 0.01 else Vector3.FORWARD
	if d > UNTIE_AT + 0.3 or not _same_level(m, o):
		c.untie_t = 0.0
		var spot: = _beside(m, m.global_position - dir * UNTIE_AT * 0.8)
		var speed: = APPROACH_RUN if d > APPROACH_SLOW_AT else GaitAnim.GUARD_SPEED
		_route(o, spot, speed, c, delta, 1.0, o)
		return
	o.halt()
	o.face(dir)
	m.face(dir)
	c.untie_t += delta
	if c.untie_t >= UNTIE_TIME:
		_cut_loose(c, o)






func _drop_freer(c: Captive) -> void :
	var o: = c.freer
	var lent: = c.freeing
	var at: = c.freer_at
	c.freer = null
	c.freer_at = Vector3.INF
	c.freeing = false
	c.untie_t = 0.0
	if o == null or not is_instance_valid(o) or o.brain == null or not is_instance_valid(o.brain):
		return
	var b = o.brain
	if at != Vector3.INF and b.has_order() and b.order_at.distance_to(at) < 0.6:
		b.clear_order()
	if lent and not o.dead:
		o.halt()
		b.take_body_back()









func _send_ai_freer(c: Captive) -> void :
	if not rescue_on or c.kept or game == null or not game.has_method("human_team"):
		return
	var m: = c.man
	if m == null or not is_instance_valid(m) or m.dead or m.downed or c.t < FREER_AI_AFTER\
	or game.human_team(m.team):
		return

	if _danger_near(m.team, m.global_position, r_danger) != Vector3.INF:
		return

	if _clock - c.unreachable_t < UNREACHABLE_FOR:
		return
	var best: Soldier = null
	var best_d: = r_captor
	for o: Soldier in game.friends_near_into(m.team, m.global_position, r_captor, _buf):
		if o == m or o.below != m.below or not _can_free(o):
			continue
		var d: = _flat(o.global_position, m.global_position)
		if d < best_d:
			best_d = d
			best = o
	if best != null:
		send_freer(m, best.brain)





func _can_free(o: Soldier) -> bool:
	if o == null or not is_instance_valid(o) or o.dead or o.downed or o.surrendered\
	or o.retired or o.guarding != null:
		return false
	if o.in_melee or o.carrier != null or o.stowed() or o.blast_helpless()\
	or o.vaulting() or o.diving() or o.throwing or o.digging:
		return false
	var b = o.brain
	if b == null or not is_instance_valid(b) or b.suspended or b._obeying():
		return false
	var k: int = o.cls.kind
	if k == SoldierClass.Kind.DRONE or k == SoldierClass.Kind.MORTAR\
	or k == SoldierClass.Kind.MORTAR_AMMO:
		return false
	var st: int = b.state
	if st == SoldierBrain.State.RESCUE_GO or st == SoldierBrain.State.RESCUE_DRAG\
	or st == SoldierBrain.State.RESCUE_HEAL or st == SoldierBrain.State.ESCORT:
		return false
	for x in captives:
		if (x as Captive).freer == o:
			return false
	return true


func _tick_approach(c: Captive, delta: float) -> void :
	var m: = c.man
	var cap: = c.captor
	m.halt()
	var to: = cap.global_position - m.global_position
	to.y = 0.0
	var d: = to.length()
	var dir: = to / d if d > 0.01 else Vector3.FORWARD



	m.face( - dir if d < 6.0 else dir)
	cap.face( - dir)





	if d <= CUFF_STAND + 0.3 and _same_level(m, cap):
		cap.halt()
		c.phase = Phase.CUFF
		c.t = 0.0
		return
	if c.t > APPROACH_MAX * k_reach:
		_lose_captor(c, "could not reach him")
		return
	var spot: = _beside(m, m.global_position + dir * CUFF_STAND)
	var speed: = APPROACH_RUN if d > APPROACH_SLOW_AT else GaitAnim.GUARD_SPEED
	_route(cap, spot, speed, c, delta, 1.5, m)


func _tick_cuff(c: Captive, delta: float) -> void :
	var m: = c.man
	var cap: = c.captor
	m.halt()
	cap.halt()
	var to: = m.global_position - cap.global_position
	to.y = 0.0
	if to.length() > 2.6 or not _same_level(m, cap):
		c.phase = Phase.APPROACH
		c.t = 0.0
		return
	if to.length_squared() > 0.0001:
		cap.face(to)
		m.face(to)
	if c.t >= CUFF_TIME * CUFF_AT and not m.cuffed:
		m.cuff_now()

		if not c.recuff:
			cuffed += 1
		c.recuff = false
	if c.t >= CUFF_TIME:
		if Royale.on:
			c.forced = false
			c.phase = Phase.CONVERT
			c.t = 0.0
			return

		c.forced = false
		if c.dest == Vector3.INF:
			_plan_destination(c)
		c.phase = Phase.MARCH
		c.t = 0.0
		c.leg_to = Vector3.INF
		c.best_d = INF
		c.stuck_t = 0.0
		print("[surrender] %s %s cuffed; marched %.0f m to %s" % [
			_side(m), SoldierClass.TAG[m.cls.kind], 
			m.global_position.distance_to(c.dest), 
			("a %s standing by" % Vehicle.KIND_NAME[c.ride.kind]) if c.ride != null
				else ("a pen" if c.pen != null else ("a base" if c.base != null else "the rear"))])


		if _must_wait(c):
			_begin_wait(c)


func _tick_march(c: Captive, delta: float) -> void :
	var m: = c.man
	var cap: = c.captor


	if c.ride != null and not _carrier_waits(c.ride, cap.team, c, false):
		c.ride = null
		c.leg_to = Vector3.INF
		_plan_destination(c)
	var here: = m.global_position
	var to_dest: = c.dest - here
	to_dest.y = 0.0
	var dd: = to_dest.length()

	if dd <= ARRIVE_R:


		var rv = c.ride
		if rv != null and is_instance_valid(rv) and not rv.dead:
			var hold = Vehicle.UTILITY.hold_for(rv)
			if hold != null:
				m.halt()
				hold.board_captive(c)
				return

			if c.pen != null:
				c.ride = null
				c.dest = c.pen.at
				c.leg_to = Vector3.INF
				return
		c.ride = null
		if c.hold_below:
			m.halt()
			cap.halt()
			cap.end_station()
			c.leg_to = Vector3.INF
			c.cap_goal = Vector3.INF
			if not m.below:

				c.phase = Phase.DESCEND
			else:

				c.phase = Phase.HOLD
				held_total += 1
				_join_hold(c)
				print("[surrender] %s %s held in the tunnel at %v by %s" % [_side(m), 
					SoldierClass.TAG[m.cls.kind], m.global_position.round(), _side(cap)])
			c.t = 0.0
			return

		if c.pen != null:
			m.halt()
			pens.hand_in(c, c.pen)
			return
		if c.base == null and c.extended < REAR_EXTEND_MAX and not _safe(c):
			c.extended += 1
			var v: = c.home - here
			v.y = 0.0
			if v.length() > 4.0:
				c.dest = _free(here + v.normalized() * minf(REAR_STEP, v.length()))
				c.leg_to = Vector3.INF
				return
		m.halt()
		cap.halt()
		cap.end_station()


		if c.keeps:
			c.phase = Phase.HOLD
			held_total += 1
			c.hold_check_t = 0.0
			print("[surrender] %s %s held on the deck by %s (no tunnel yet)" % [_side(m), 
				SoldierClass.TAG[m.cls.kind], _side(cap)])
		else:
			c.phase = Phase.CONVERT
		c.t = 0.0
		return

	var gap: = cap.global_position.distance_to(here)
	if gap > ESCORT_WAIT:



		m.halt()
		c.leg_to = Vector3.INF
	else:
		c.path_t -= delta
		if c.leg_to == Vector3.INF or not m.is_moving() or c.path_t <= 0.0:
			var leg: = c.dest if dd <= LEG else here + to_dest / dd * LEG
			var p: = _path(here, leg, c, m)
			if not p.is_empty():
				m.follow(p, GaitAnim.GUARD_SPEED / maxf(m.cls.move_scale, 0.3))
				c.leg_to = leg
			c.path_t = REPATH if not p.is_empty() else 0.4
		if m.path_index < m.path.size():
			var nxt: Vector3 = m.path[m.path_index] - here
			nxt.y = 0.0
			if nxt.length_squared() > 0.01:
				m.face(nxt)








	var travel: = m.velocity
	travel.y = 0.0
	var fwd: = travel.normalized() if travel.length_squared() > 0.04 else Vector3.ZERO
	if fwd == Vector3.ZERO:
		var back: = here - cap.global_position
		back.y = 0.0
		fwd = back.normalized() if back.length_squared() > 0.0001 else Vector3.FORWARD
	var mark: = _mark_behind(cap, m, here - fwd * ESCORT_GAP)
	if _guard_follows(cap, mark, m):
		if cap.keeping_station():
			cap.end_station()
		_route_guard(cap, mark, GaitAnim.GUARD_SPEED, c, delta, 1.2, m)
	else:
		c.cap_goal = Vector3.INF
		cap.keep_station(mark, travel)
	var look: = here - cap.global_position
	look.y = 0.0
	if look.length_squared() > 0.0001:
		cap.face(look)

	if dd < c.best_d - 1.0:
		c.best_d = dd
		c.stuck_t = 0.0
	elif gap <= ESCORT_WAIT:
		c.stuck_t += delta
	if c.stuck_t > STUCK_T:
		c.stuck_t = 0.0
		c.stuck_n += 1
		c.leg_to = Vector3.INF
	if c.stuck_n >= STUCK_GIVE_UP or c.t > maxf(MARCH_MAX, c.march_max):
		m.halt()
		cap.halt()
		cap.end_station()


		if c.pen != null and not c.hold_below and not c.keeps:
			c.pen = pens.field_pen(c)
			pens.hand_in(c, c.pen)
			return



		c.phase = Phase.HOLD if c.hold_below or c.keeps else Phase.CONVERT
		if c.hold_below or c.keeps:
			held_total += 1
		c.t = 0.0








func _tick_danger(c: Captive, delta: float) -> void :
	if not waits:
		return
	c.danger_t -= delta
	if c.danger_t > 0.0:
		return
	c.danger_t = DANGER_EVERY
	var ph: = c.phase
	if ph != Phase.APPROACH and ph != Phase.CUFF and ph != Phase.WAIT and ph != Phase.MARCH:
		return



	var walking_up: = clear_first and ph == Phase.APPROACH and not c.forced
	if _probe_danger(c, ph == Phase.MARCH or walking_up):
		if ph == Phase.MARCH:
			_begin_wait(c)
		elif walking_up:
			c.held_off_at = _clock
			_lose_captor(c, "the fight came back")





func _probe_danger(c: Captive, near: bool) -> bool:
	var m: = c.man
	var cap: = c.captor
	if cap == null or m.below:
		return false
	var at: = _danger_near(cap.team, m.global_position, WAIT_STOP_R if near else r_danger)
	if at == Vector3.INF:
		at = _under_fire(cap, not near)
	if at == Vector3.INF:
		return false
	c.loud_at = _clock
	c.threat = at
	return true




func _must_wait(c: Captive) -> bool:
	if not waits or c.captor == null or c.man.below:
		return false
	return _probe_danger(c, false) or _clock - c.loud_at < WAIT_QUIET













func _danger_near(team: int, p: Vector3, reach: float) -> Vector3:
	var sum: = Vector3.ZERO
	var n: = 0
	var r2: = reach * reach
	_dsq.clear()
	for sq in game.squads:
		if sq.team == team and not sq.known.is_empty():
			_dsq.append(sq)
	if not _dsq.is_empty():
		for e: Soldier in game.enemies_near_into(team, p, reach + DANGER_SLACK, _dbuf):
			if e.dead or e.downed or e.surrendered or e.retired:
				continue
			var id: = e.get_instance_id()
			for sq in _dsq:
				var k = sq.known.get(id)
				if k == null or sq._now() - float(k.time) > DANGER_SEEN:
					continue
				var q: Vector3 = k.pos
				if Vector2(q.x - p.x, q.z - p.z).length_squared() <= r2:
					sum += q
					n += 1
					break
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team == team or v.is_logistics():
			continue
		var q: Vector3 = v.global_position
		if Vector2(q.x - p.x, q.z - p.z).length_squared() <= r2:
			sum += q
			n += 1
	return sum / float(n) if n > 0 else Vector3.INF





func _under_fire(cap: Soldier, heard: bool) -> Vector3:
	var b = cap.brain
	if b == null or not is_instance_valid(b):
		return Vector3.INF
	var now: float = b._now()
	var p: = cap.global_position
	if now - float(b._last_hurt_at) < SoldierBrain.DANGER_MEMORY:
		return b._hurt_from
	var from: Vector3 = p + b._heard_dir * 30.0 if b._heard_dir != Vector3.ZERO else p
	if cap.suppression > SoldierBrain.DANGER_SUPPRESSION:
		return from
	if heard and now - float(b._heard_at) < SoldierBrain.DANGER_HEARD:
		return from
	return Vector3.INF





func _begin_wait(c: Captive) -> void :
	var m: = c.man
	var cap: = c.captor
	c.phase = Phase.WAIT
	c.t = 0.0
	c.leg_to = Vector3.INF
	c.goal = Vector3.INF
	c.cap_goal = Vector3.INF
	c.path_t = 0.0
	c.cap_path_t = 0.0
	m.halt()
	cap.end_station()
	cap.halt()
	_end_wait(c)
	var here: = m.global_position
	var away: = Vector3.ZERO
	if c.threat != Vector3.INF:
		away = Vector3(here.x - c.threat.x, 0.0, here.z - c.threat.z)
		away = away.normalized() if away.length_squared() > 0.01 else Vector3.ZERO
	var slot: = _wait_cover(c)
	if slot != null:
		slot.reserved_by = m
		c.wait_slot = slot
		c.wait_at = slot.position

		var along: = slot.normal.cross(Vector3.UP)
		along.y = 0.0
		along = along.normalized() if along.length_squared() > 0.01 else Vector3.RIGHT
		c.guard_at = _free(slot.position + along * 1.15)
		if _flat(c.guard_at, slot.position + along * 1.15) > 0.4:
			c.guard_at = _free(slot.position - along * 1.15)
	else:
		c.wait_at = Vector3.INF


		c.guard_at = _free(here + away * 1.6) if away != Vector3.ZERO else cap.global_position
	print("[surrender] %s %s waits with his prisoner: %s, %s" % [_side(cap), 
		SoldierClass.TAG[cap.cls.kind], 
		"fighting %.0f m off" % _flat(c.threat, here) if c.threat != Vector3.INF else "under fire", 
		"into cover %.1f m off" % _flat(c.wait_at, here) if c.wait_at != Vector3.INF else "down where they are"])




func _tick_wait(c: Captive, delta: float) -> void :
	var m: = c.man
	var cap: = c.captor
	if cap == null:
		return
	c.waited += delta
	if _clock - c.loud_at >= WAIT_QUIET:
		_end_wait(c)
		c.phase = Phase.MARCH
		c.t = 0.0
		c.leg_to = Vector3.INF
		c.goal = Vector3.INF
		c.cap_goal = Vector3.INF
		c.best_d = INF
		c.stuck_t = 0.0
		print("[surrender] %s %s sets off with his prisoner after %.0f s down" % [
			_side(cap), SoldierClass.TAG[cap.cls.kind], c.waited])
		return
	var here: = m.global_position



	if c.wait_at != Vector3.INF and (_flat(here, c.wait_at) <= 0.6 or c.t > WALL_WALK_MAX):
		c.wait_at = Vector3.INF
		c.leg_to = Vector3.INF
	var walking: = c.wait_at != Vector3.INF
	if walking:
		m.set_stance(0.0)
		c.path_t -= delta
		if c.leg_to != c.wait_at or not m.is_moving() or c.path_t <= 0.0:
			var p: = _path(here, c.wait_at, c, m)
			if not p.is_empty():
				m.follow(p, GaitAnim.GUARD_SPEED / maxf(m.cls.move_scale, 0.3))
				c.leg_to = c.wait_at
			c.path_t = REPATH if not p.is_empty() else 0.4
	else:
		m.halt()
		m.set_stance(1.0)



	if c.t > WALL_WALK_MAX and _flat(cap.global_position, c.guard_at) > GUARD_SPOT_IN:
		c.guard_at = cap.global_position
	var gd: = _flat(cap.global_position, c.guard_at)
	if gd > (GUARD_SPOT_OUT if cap.crouch_target > 0.5 else GUARD_SPOT_IN):
		cap.set_stance(0.0)
		_route_guard(cap, c.guard_at, GaitAnim.GUARD_SPEED, c, delta, 0.8, cap)
	else:
		cap.halt()
		c.cap_goal = Vector3.INF
		if not walking:
			cap.set_stance(1.0)


	var look: = m.global_position - cap.global_position
	look.y = 0.0
	if look.length_squared() > 0.0001:
		cap.face(look.normalized())
		if not walking:
			m.face( - look.normalized())



func _end_wait(c: Captive) -> void :
	if c.wait_slot != null and c.wait_slot.reserved_by == c.man:
		c.wait_slot.reserved_by = null
	c.wait_slot = null
	c.wait_at = Vector3.INF
	c.guard_at = Vector3.INF
	if c.phase == Phase.WAIT:
		if c.man != null and is_instance_valid(c.man):
			c.man.set_stance(0.0)
		if c.captor != null and is_instance_valid(c.captor):
			c.captor.set_stance(0.0)








func _wait_cover(c: Captive) -> CoverPoint:
	var m: = c.man
	var th: = c.threat
	var cover = game.get("cover")
	if th == Vector3.INF or cover == null:
		return null
	var p: = m.global_position
	var tr = game.get("trench")
	if tr != null and p.y < -0.3 and tr.contains_point(p):
		return null
	var best: CoverPoint = null
	var best_d: = WAIT_COVER_R
	for q in cover.near(p, WAIT_COVER_R, c.captor.team):
		var cp: CoverPoint = q
		if cp.carrier != null or not cp.is_valid()\
		or (cp.reserved_by != null and is_instance_valid(cp.reserved_by)):
			continue
		if absf(cp.position.y - p.y) > 0.6:
			continue
		var d: = _flat(cp.position, p)
		if d >= best_d:
			continue
		var to_t: = Vector3(th.x - cp.position.x, 0.0, th.z - cp.position.z)
		if to_t.length_squared() < 1.0 or to_t.normalized().dot( - cp.normal) < 0.5:
			continue
		if _flat(cp.position, th) < WAIT_COVER_FAR:
			continue
		best = cp
		best_d = d
	return best


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()







func _tick_descend(c: Captive, delta: float) -> void :
	var m: = c.man
	var cap: = c.captor
	var e = c.hatch
	if cap == null or e == null or not is_instance_valid(e) or not e.built:
		c.phase = Phase.HANDS_UP
		c.t = 0.0
		return
	if c.t > DESCEND_MAX:




		m.halt()
		cap.halt()
		var hold: = _hold_cell(cap.team, game.get("tunnels"))
		if hold != TrenchNet.NONE:
			c.hold_at = game.tunnels.nearest_channel_point(game.tunnels.centre_of(hold), 0.5)
		c.t = 0.0
		return
	var foot: Vector3 = e.ladder_foot()
	var head: Vector3 = e.surface_point()

	if not m.below:
		if not m.traversing_ladder() and not m.is_moving():
			m.follow(PackedVector3Array([foot]), GaitAnim.GUARD_SPEED / maxf(m.cls.move_scale, 0.3))
	elif not m.traversing_ladder():
		m.halt()


	if not cap.below:
		if m.below and not m.traversing_ladder():
			if not cap.traversing_ladder() and not cap.is_moving():
				cap.follow(PackedVector3Array([foot]), GaitAnim.GUARD_SPEED / maxf(cap.cls.move_scale, 0.3))
		elif not cap.traversing_ladder():
			var flat: = Vector2(cap.global_position.x - head.x, cap.global_position.z - head.z).length()
			if flat > 2.6:
				_route_guard(cap, head, GaitAnim.GUARD_SPEED, c, delta, 1.0, m)
			else:
				cap.halt()
				var look: = m.global_position - cap.global_position
				look.y = 0.0
				if look.length_squared() > 0.01:
					cap.face(look.normalized())
	elif not cap.traversing_ladder():
		cap.halt()
	if m.below and cap.below and not m.traversing_ladder() and not cap.traversing_ladder():

		c.dest = c.hold_at
		c.leg_to = Vector3.INF
		c.goal = Vector3.INF
		c.cap_goal = Vector3.INF
		c.best_d = INF
		c.stuck_t = 0.0
		c.stuck_n = 0
		c.phase = Phase.MARCH
		c.t = 0.0




func _tick_hold(c: Captive, delta: float) -> void :
	var m: = c.man
	var cap: = c.captor
	m.halt()
	m.set_stance(1.0)
	if cap == null:
		c.phase = Phase.HANDS_UP
		c.t = 0.0
		return




	if c.keeps and not m.below:
		c.hold_check_t -= delta
		if c.hold_check_t <= 0.0:
			c.hold_check_t = REPLAN_HOLD
			var was_below: = c.hold_below
			_plan_destination(c)
			if c.hold_below:
				m.set_stance(0.0)
				c.phase = Phase.MARCH
				c.t = 0.0
				c.leg_to = Vector3.INF
				c.best_d = INF
				c.stuck_t = 0.0
				c.stuck_n = 0
				if not was_below:
					print("[surrender] %s %s held on the deck is taken to the tunnel by %s" % [
						_side(m), SoldierClass.TAG[m.cls.kind], _side(cap)])
				return
	var to: = m.global_position - cap.global_position
	to.y = 0.0
	var d: = to.length()
	if d > HOLD_GAP + 0.8 and not cap.is_moving():
		cap.follow(PackedVector3Array([m.global_position - to.normalized() * HOLD_GAP]), 
			GaitAnim.GUARD_SPEED / maxf(cap.cls.move_scale, 0.3))
	elif d <= HOLD_GAP + 0.8:
		cap.halt()
	if d > 0.01:
		cap.face(to.normalized())
		m.face( - to.normalized())




func _join_hold(c: Captive) -> void :
	for o in captives:
		if o == c or o.phase != Phase.HOLD or o.captor == null or not is_instance_valid(o.captor)\
		or o.captor.dead or o.captor == c.captor or o.captor.team != c.captor.team:
			continue
		if o.man.global_position.distance_to(c.man.global_position) > JOIN_HOLD_R:
			continue
		var old: = c.captor
		_free_guard(old)
		c.captor = o.captor
		c.man.captor = o.captor
		print("[surrender] the prisoner is handed to the guard already holding one")
		return


func _tick_convert(c: Captive, delta: float) -> void :
	var m: = c.man
	var cap: = c.captor
	m.halt()
	if cap == null:


		c.phase = Phase.HANDS_UP
		return
	cap.halt()
	var to: = m.global_position - cap.global_position
	to.y = 0.0
	if to.length_squared() > 0.0001:
		cap.face(to)



	if c.t >= CONVERT_TIME:
		_convert(c)


func _convert(c: Captive) -> void :
	var m: = c.man
	var cap: = c.captor
	if Royale.on and game.royale != null and game.royale.turn(m, cap, self, c):
		converted += 1
		return
	var team: = cap.team
	var sq = cap.brain.squad if cap.brain != null and is_instance_valid(cap.brain) else null
	var at: = m.global_position
	var from_team: = m.team
	var kind: String = SoldierClass.TAG[m.cls.kind]
	_free_guard(cap)
	c.captor = null
	c.done = true
	var brain = game.convert_prisoner(m, team, sq)
	converted += 1
	if brain != null and is_instance_valid(brain):
		game.on_sound(brain.body, at, Game.Sfx.RADIO)
		var sup = game.get("supply")
		if sup != null and is_instance_valid(sup):
			sup.announce(at + Vector3.UP * 1.0, 
				[["+1", "RECRUIT", DeliveryTally.COL_AMMO]])
	print("[surrender] %s %s turned to %s after %.0f s%s" % [
		Game.TEAM_NAME[from_team % Game.TEAM_NAME.size()], kind, 
		Game.TEAM_NAME[team % Game.TEAM_NAME.size()], c.total, 
		" at a base" if c.base != null else ""])




func finish_turn(c: Captive, keep: bool) -> void :
	_free_guard(c.captor)
	c.captor = null
	c.done = true
	var m: = c.man
	if keep and m != null and is_instance_valid(m):
		m.release_captivity(true)
		if m.brain != null and is_instance_valid(m.brain):
			m.brain.take_body_back()
		_despair.erase(m.get_instance_id())
		_locked[m.get_instance_id()] = _clock + FLIGHT_LOCK * 4.0



func _end(c: Captive, rearm: bool) -> void :

	if not PrisonerPens.penned(c):
		_free_guard(c.captor)
	c.captor = null
	c.done = true
	var m: = c.man
	if m == null or not is_instance_valid(m):
		return


	if rearm:
		for k in [&"pow_by", &"pow_fob", &"pow_rear", &"pow_leave"]:
			if m.has_meta(k):
				m.remove_meta(k)
	m.release_captivity(rearm)
	if not m.dead and m.brain != null and is_instance_valid(m.brain):
		m.brain.take_body_back()
	released += 1




	var id: = m.get_instance_id()
	_despair.erase(id)
	_locked[id] = _clock + FLIGHT_LOCK * 4.0





func _plan_destination(c: Captive) -> void :
	var team: = c.captor.team
	var p: = c.man.global_position
	c.base = null
	c.extended = 0
	c.hold_below = false


	var tn = game.get("tunnels")
	c.keeps = keeper(team)
	if tn != null and is_instance_valid(tn) and TunnelNet.enabled\
	and Faction.can_tunnel(Game.faction_of(team)):
		var hold: = _hold_cell(team, tn)
		if hold != TrenchNet.NONE:
			var e = tn.entrance_for(hold, p)
			if e != null and is_instance_valid(e) and e.built:
				c.hold_below = true
				c.hatch = e
				c.hold_at = tn.nearest_channel_point(tn.centre_of(hold), 0.5)
				c.home = e.surface_point()
				c.dest = e.surface_point()
				if c.man.below:
					c.dest = c.hold_at
				return



	c.pen = null
	c.ride = null
	if PrisonerPens.enabled and pens != null and not c.keeps:
		var pen = pens.pen_for(team, p)
		c.pen = pen
		c.base = pen.base
		c.home = pen.at
		c.dest = pen.at
		c.march_max = p.distance_to(pen.at) / GaitAnim.GUARD_SPEED * 1.6 + 60.0



		if carriers_on:
			var v = _standby_carrier(team, p, minf(p.distance_to(pen.at), CARRIER_R * k_reach), c)
			if v != null:
				c.ride = v
				c.dest = Vehicle.UTILITY.foot_of(v)
				c.march_max = p.distance_to(c.dest) / GaitAnim.GUARD_SPEED * 1.6 + 60.0
				to_carrier += 1
		return
	var cfg = game.get("cfg")
	var sup = game.get("supply")
	if sup != null and is_instance_valid(sup) and cfg != null\
	and cfg.has_supply_economy():
		var best = null
		var bd: = INF
		for f in sup.fobs:
			if not is_instance_valid(f) or f.team != team or not f.built:
				continue
			var d: float = f.global_position.distance_to(p)
			if d < bd:
				bd = d
				best = f
		if best != null:
			var fp: Vector3 = best.global_position
			var away: = p - fp
			away.y = 0.0
			away = away.normalized() if away.length_squared() > 0.01 else Vector3.FORWARD
			c.base = best
			c.home = fp
			c.dest = _free(fp + away * BASE_STANDOFF)
			return
	var home: Vector3 = game._home(team)
	c.home = home
	var v: = home - p
	v.y = 0.0
	var d: = v.length()
	c.dest = _free(home if d < REAR_WALK else p + v / d * REAR_WALK)






func _standby_carrier(team: int, p: Vector3, reach: float, c: Captive):
	if not Vehicle.UTILITY.enabled:
		return null
	var best = null
	var best_d: = reach
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.team != team:
			continue
		var d: = _flat(v.global_position, p)
		if d >= best_d or not _carrier_waits(v, team, c, true):
			continue
		best = v
		best_d = d
	return best







func _carrier_waits(v, team: int, c: Captive, ask_danger: bool) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or v.team != team or v.net_puppet:
		return false
	if not v.is_transport() or v.bay == null or v.tracks_dead or v.factory_departing():
		return false


	var own = SquadBook.squad_of_hull(game, v)
	if own != null:
		var cap = c.captor
		if cap == null or not is_instance_valid(cap) or cap.brain == null\
		or not is_instance_valid(cap.brain) or cap.brain.squad != own:
			return false
	var u = v.utility
	var met: bool = u != null and (u.coming as Array).has(c)
	if not met and (absf(float(v._speed)) > CARRIER_STILL or v.has_orders()):
		return false
	var n: int = (u.prisoners as Array).size() if u != null else 0
	for x in captives:
		var o: Captive = x
		if o != c and not o.done and o.ride == v and o.phase != Phase.RIDE:
			n += 1
	if n >= Vehicle.UTILITY.PRISONERS_MAX:
		return false
	return not ask_danger or _danger_near(team, v.global_position, WAIT_STOP_R) == Vector3.INF




func _hold_cell(team: int, tn) -> Vector2i:
	var best: = TrenchNet.NONE
	var best_d: = -1
	var heads: Array = []
	for e in tn.entrances:
		if is_instance_valid(e) and e.built and e.team == team:
			heads.append(e.cell)
	if heads.is_empty():
		return best


	var depth: = {}
	var queue: Array = []
	for h in heads:
		if tn.has(h):
			depth[h] = 0
			queue.append(h)
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		var d: int = depth[c]
		if d > best_d and int(tn.cells[c].team) == team:

			var fix = tn.fixture_at(c)
			if not heads.has(c) and (fix == null or fix is TunnelCharge or fix is TunnelTrap):
				best_d = d
				best = c
		for dir: Vector2i in TrenchNet.DIRS:
			var n: Vector2i = c + dir
			if tn.has(n) and not depth.has(n):
				depth[n] = d + 1
				queue.append(n)



	if best == TrenchNet.NONE:
		for h in heads:
			if tn.has(h) and int(tn.cells[h].team) == team:
				return h
	return best



func _safe(c: Captive) -> bool:
	var m: = c.man
	var p: = m.global_position
	for o: Soldier in game.enemies_near_into(c.captor.team, p, SAFE_CLEAR, _buf):
		if o == m or o.dead or o.downed or o.surrendered or o.retired:
			continue
		if o.global_position.distance_to(p) < SAFE_CLEAR:
			return false
	return true



func _free(p: Vector3) -> Vector3:
	var map = game.get("map")
	if map == null:
		return p
	if TunnelNet.under_deck(p) and game.get("tunnels") != null:
		return game.tunnels.nearest_channel_point(p, 0.5)
	var cell: Vector2i = map.nearest_free(p)
	var w: Vector3 = map.fine_to_world(cell.x, cell.y)
	return Vector3(w.x, p.y, w.z)






func _path(from: Vector3, to: Vector3, c: Captive, who: Soldier = null) -> PackedVector3Array:
	var map = game.get("map")
	var out: = PackedVector3Array()
	if map == null:
		out.append(to)
		return out


	if TunnelNet.under_deck(from) and game.get("tunnels") != null and game.tunnels.tmap != null:
		out = game.tunnels.tmap.find_path(from, to)
		if out.is_empty():
			out.append(to)
		c.deferred = 0
		return out






	var tr = game.get("trench")
	if who != null and who.brain != null and is_instance_valid(who.brain)\
	and tr != null and tr.runs != null:
		var tp: PackedVector3Array = tr.runs.route(from, to)
		if not tp.is_empty():
			c.deferred = 0
			return tp
		var gated: Dictionary = who.brain._gated_path(tr.runs, from, to)
		if bool(gated.get("deferred", false)):
			c.deferred += 1
			if c.deferred < 3:
				return out
		var gp: PackedVector3Array = gated.get("path", PackedVector3Array())
		if not gp.is_empty():
			c.deferred = 0
			return gp
	out = map.find_path(from, to)
	if out.is_empty():
		c.deferred += 1
		if map.last_path_deferred and c.deferred < 3:
			return out
		out = PackedVector3Array([to])
	c.deferred = 0
	return out







static var roof_route_on: bool = not UserArgs.args.has("--oldcaptiveroof")


func _off_the_roof(who: Soldier, to: Vector3, speed: float) -> bool:
	if not roof_route_on or who == null or not is_instance_valid(who) or who.brain == null\
	or not is_instance_valid(who.brain):
		return false
	if who.global_position.y < 1.8 and who.stairs == null:
		return false
	who.brain.errand_path(to, speed)
	return true






func _route(who: Soldier, to: Vector3, speed: float, c: Captive, delta: float, 
		moved: = 1.2, walker: Soldier = null) -> void :
	c.path_t -= delta
	var want: = speed / maxf(who.cls.move_scale, 0.3)
	who.move_speed = want
	if c.path_t > 0.0:
		return
	if c.goal != Vector3.INF and c.goal.distance_to(to) < moved and who.is_moving():
		return
	if _off_the_roof(who, to, want):
		c.path_t = 1.5
		c.goal = to
		return
	var p: = _path(who.global_position, to, c, walker if walker != null else who)
	c.path_t = 0.4 if p.is_empty() else 1.0
	if p.is_empty():
		return
	who.follow(p, want)
	c.goal = to




func _route_guard(who: Soldier, to: Vector3, speed: float, c: Captive, delta: float, 
		moved: = 1.2, walker: Soldier = null) -> void :
	c.cap_path_t -= delta
	var want: = speed / maxf(who.cls.move_scale, 0.3)
	who.move_speed = want
	if c.cap_path_t > 0.0:
		return
	if c.cap_goal != Vector3.INF and c.cap_goal.distance_to(to) < moved and who.is_moving():
		return
	if _off_the_roof(who, to, want):
		c.cap_path_t = 1.5
		c.cap_goal = to
		return
	var p: = _path(who.global_position, to, c, walker if walker != null else who)
	c.cap_path_t = 0.4 if p.is_empty() else 1.0
	if p.is_empty():
		return
	who.follow(p, want)
	c.cap_goal = to





func _guard_follows(cap: Soldier, mark: Vector3, m: Soldier) -> bool:
	if not _same_level(m, cap):
		return true
	var tr = game.get("trench")
	if tr != null and tr.has_method(&"traversal_between") and tr.has_channels():
		var inside: bool = cap.global_position.y < -0.1 and tr.contains_point(cap.global_position)
		if not tr.traversal_between(cap.global_position, mark, inside).is_empty():
			return true
	var map = game.get("map")
	if cap.below and game.get("tunnels") != null and game.tunnels.tmap != null:
		map = game.tunnels.tmap
	if map != null and map.has_method(&"walk_clear")\
	and cap.global_position.distance_to(mark) > 1.0\
	and not map.walk_clear(cap.global_position, mark):
		return true
	return false









func _beside(m: Soldier, spot: Vector3) -> Vector3:
	var tr = game.get("trench")
	if tr == null or tr.runs == null or not tr.runs.contains(m.global_position):
		return spot
	if tr.runs.contains(Vector3(spot.x, m.global_position.y, spot.z)):
		return Vector3(spot.x, m.global_position.y, spot.z)
	return m.global_position





func _mark_behind(cap: Soldier, m: Soldier, mark: Vector3) -> Vector3:
	var tr = game.get("trench")
	if tr == null or tr.runs == null or not tr.runs.contains(m.global_position):
		return mark
	var floor_mark: = Vector3(mark.x, m.global_position.y, mark.z)
	if tr.runs.contains(floor_mark):
		return floor_mark
	if not tr.runs.contains(cap.global_position):
		return mark
	var r: PackedVector3Array = tr.runs.route(cap.global_position, m.global_position)
	if r.is_empty():
		return mark

	var left: = ESCORT_GAP
	var p: Vector3 = m.global_position
	for i in range(r.size() - 1, -1, -1):
		var q: Vector3 = r[i] if i < r.size() - 1 else m.global_position
		var prev: Vector3 = r[i - 1] if i > 0 else cap.global_position
		var seg: = q - prev
		seg.y = 0.0
		var len: = seg.length()
		if len >= left:
			p = q - seg.normalized() * left
			p.y = m.global_position.y
			return p
		left -= len
		p = prev
	return p





static func _same_level(a: Soldier, b: Soldier) -> bool:
	return absf(a.global_position.y - b.global_position.y) < 0.6
