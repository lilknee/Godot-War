class_name AssaultPlay
extends RefCounted





























































static var on: bool = not UserArgs.args.has("--noassaultplays")

static var only_team: int = _only_team()









enum Play{DEFAULT, AUTO, ASSAULT, PINCER, LINE, SMOKE, TRENCH, BREACH, BUNKER, CREEP, RUSH, SUPPORT, 
	FLANK_L, FLANK_R}
const NAME: = ["DEFAULT ASSAULT", "AUTO", "SQUAD ASSAULT", "PINCER", "FRONTAL ASSAULT", "SMOKE ASSAULT", 
	"TRENCH ASSAULT", "HOUSE ASSAULT", "BUNKER ASSAULT", "INFILTRATE", "ASSAULT THROUGH", "SUPPORT BY FIRE", 
	"SQUAD ASSAULT, ROUND THE LEFT", "SQUAD ASSAULT, ROUND THE RIGHT"]
const KEY: = ["default", "auto", "assault", "pincer", "line", "smoke", "trench", "breach", "bunker", "creep", 
	"rush", "support", "flank_l", "flank_r"]

const PICKS: = 12



static func card_of(p: int) -> int:
	return Play.ASSAULT if (p == Play.FLANK_L or p == Play.FLANK_R) else p


enum Phase{NONE, SUPPRESS, SCREEN, MOVE, CLOSE, GRENADE, THROUGH, FOLLOW, CONSOLIDATE, FIGHT, BACK}
const PHASE_NAME: = ["--", "WIN THE FIREFIGHT", "SMOKE OUT", "ROUND THE FLANK", "RUSHES", 
	"GRENADES", "ASSAULT THROUGH", "THE BASE COMES THROUGH", "ALL-ROUND WATCH", "FIGHTING THROUGH", 
	"FALLING BACK"]


const MIN_MEN: = 3




















const FIRE_TEAM: = preload("res://scripts/ai/fire_team.gd")
const LAY_EVERY: = 3.2



const LAY_EVERY_NOW: = 1.6
const LAY_SECS: = 5.0
const LAY_R: = 1.6
const LIFT_R: = 12.0



const SUPPRESS_MIN: = 4.0
const SUPPRESS_MAX: = 22.0
const GO_PINNED: = 0.3









const GO_PINNED_EVEN: = 0.45
const GO_PINNED_FEWER: = 0.6
var _not_won: = false



const CASUALTY_HOLD: = 14.0


const FLANK_ANGLE: = 80.0
const PINCER_ANGLE: = 62.0


const AP_NEAR: = 28.0
const AP_FAR: = 40.0

const WIDE_MIN: = 46.0
const WIDE_MAX: = 95.0

const HOP: = 13.0
const HOP_MAX_S: = 7.5

const HOP_FIRE: = 2.2


const ASSAULT_R: = 13.5

const THROW_R: = 12.5
const BUMP_IN: = 11.0

const GRENADE_S: = 3.4

const GRENADE_MAX: = 2
const GRENADE_ALL: = 5
const GRENADE_SAFE: = 9.0


const FIGHT_MAX: = 32.0

const TAKEN_R: = 27.0


const LOA_D: = 17.0

const LANE: = 5.0
const THROUGH_MAX: = 26.0
const FOLLOW_MAX: = 22.0
const CONSOLIDATE_S: = 7.0

const REST: = 5.0

const RUSH_R: = 30.0
const MOVE_LEG_MAX: = 40.0

const LEG_TURN: = 13.0

var sq: Squad = null







var pick: int = Play.DEFAULT

var picked: = false
static var ai_default: bool = UserArgs.args.has("--aidefaultassault")

var play: int = Play.AUTO
var phase: int = Phase.NONE
var since: = 0.0
var began: = 0.0


var obj: = Vector3.ZERO
var from: = Vector3.ZERO
var away: = Vector3.FORWARD

var elem: = {}

var routes: = {}

var dir_in: = {}

var lane: = {}

var spot: = {}

var moving: = {}


var groups: Array = []
var turn: = 0
var _hop_t: = 0.0
var _hop_end: = -99.0
var _hopping: = false
var _nades: = 0
var _rest_until: = -99.0
var _fo0 = null
var _cmd0: = 0
var _at0: = Vector3.ZERO
var _why: = ""

var _failed: = 0

static var begun: = {}
static var ended: = {}



static var log_on: bool = UserArgs.args.has("--assaultlog")




static var said_on: bool = UserArgs.args.has("--playlog")


func _mine() -> bool:
	var g = sq.game
	return g != null and g.command != null and int(sq.team) == int(g.command.team)


func _log(text: String, main: = false) -> void :
	if log_on or (main and said_on and _mine()):
		print("[play] %7.1f %s t%d  %s" % [_now() - began, sq.name, sq.team, text])
	if main and playlog_on and PlayLog.on and _mine():
		PlayLog.note("PLAY", "%s  %s" % [_tag(), text])








static var playlog_on: bool = not UserArgs.args.has("--noplaylines")



func _tag() -> String:
	return ("squad %d" % int(sq.callsign)) if int(sq.callsign) > 0 else String(sq.name)


func _mid_of(men: Array) -> Vector3:
	var c: = Vector3.ZERO
	if men.is_empty():
		return c
	for m in men:
		c += m.body.global_position
	return c / float(men.size())



func _rel(p: Vector3) -> String:
	var v: = p - obj
	return "(%+.0f, %.0f)" % [v.dot(Vector3(away.z, 0.0, - away.x)), v.dot(away)]


static func _only_team() -> int:
	for a: String in UserArgs.args:
		if a.begins_with("--assaultplays-team="):
			return int(a.substr(20))
	return -1


func _init(owner: Squad) -> void :
	sq = owner
	pick = _side_default()










const PLAYER_ODDS: = 1.25
static var player_odds_on: bool = not UserArgs.args.has("--oldplayerodds")



func _go_odds() -> float:
	if not player_odds_on or sq == null:
		return 2.0
	var fo = sq.field_order
	if fo == null or fo.kind != FieldOrder.Kind.ATTACK:
		return 2.0
	var g = sq.game
	if g == null or not is_instance_valid(g) or not g.has_method("human_team") or not g.human_team(int(sq.team)):
		return 2.0
	return PLAYER_ODDS





















static var forward_on: bool = not UserArgs.args.has("--oldforward")

const FWD_LOOK: = 1.6

const FWD_MIN_R: = 16.0



func _players_attack() -> bool:
	if sq == null:
		return false
	var fo = sq.field_order
	if fo == null or fo.kind != FieldOrder.Kind.ATTACK:
		return false
	var g = sq.game
	return g != null and is_instance_valid(g) and g.has_method("human_team") and g.human_team(int(sq.team))







const TAKE_GRACE: = 2.5
var _take_fo = null
var _take_t: = -99.0


func holds_take() -> bool:
	if not _pushes() or phase != Phase.NONE or _ordered_house() == null:
		return false
	if sq.field_order != _take_fo:
		_take_fo = sq.field_order
		_take_t = _now()
	return _now() - _take_t < TAKE_GRACE and _house_first(sq.alive())



func _pushes() -> bool:
	return forward_on and modern_on and _players_attack()



func _out_cap() -> float:
	if not _pushes():
		return INF
	return maxf(Vector2(from.x - obj.x, from.z - obj.z).length(), FWD_MIN_R)


func _side_default() -> int:
	if ai_default or sq == null:
		return Play.DEFAULT
	var g = sq.game
	if g != null and is_instance_valid(g) and g.has_method("human_team") and not g.human_team(int(sq.team)):
		return Play.AUTO
	return Play.DEFAULT


func _now() -> float:
	return float(SimClock.ms()) * 0.001


func active() -> bool:
	return phase != Phase.NONE










static var rescue_wait_on: bool = not UserArgs.args.has("--assaultrescue")



var _waited: = {}


func casualty_waits(m) -> void :
	if m == null or not is_instance_valid(m):
		return
	var id: int = m.get_instance_id()
	if _waited.has(id):
		return
	_waited[id] = true
	_say_as(_boss(), &"ap_down_wait")


func rifles_stay() -> bool:
	return modern_on and rescue_wait_on and (phase == Phase.SCREEN or phase == Phase.MOVE or phase == Phase.CLOSE
		or phase == Phase.GRENADE or phase == Phase.THROUGH or phase == Phase.FIGHT)


func play_name() -> String:
	if phase == Phase.NONE:
		return ""
	return NAME[card_of(play)] if pick != Play.AUTO else "AUTO: " + NAME[card_of(play)]






const WAIT_WORDS: = {
	"far": "CLOSING UP", 
	"they are coming on": "THEY ARE COMING ON", 
	"outnumbered": "OUTNUMBERED", 
	"pushing": "PUSHING ON", 
	"party pushing": "PUSHING ON", 
	"weak": "TOO FEW MEN", 
}


func waiting() -> String:
	if phase != Phase.NONE:
		return ""
	if _why == "called off" and _now() < _rest_until:
		return "ATTACK CALLED OFF"
	return String(WAIT_WORDS.get(_no_why.get_slice(",", 0).get_slice(" (", 0), ""))


func phase_name() -> String:
	if play == Play.SUPPORT and phase == Phase.SUPPRESS:
		return "LAYING FIRE"
	if phase == Phase.SUPPRESS and _not_won:
		return "CALLED OFF: HOLDING" if _called > 0 else "OUTGUNNED: HOLDING"
	if phase == Phase.MOVE and _ap_hold >= 0.0:
		return "OUTGUNNED: HOLDING"
	if _breaching and phase == Phase.CLOSE:
		return "AT THE DOOR: " + String(Squad.BREACH_NAME[sq.breach])
	if _rolling and phase == Phase.THROUGH:
		return "ALONG THE TRENCH"
	if phase == Phase.MOVE and play == Play.CREEP:
		return "WORKING FORWARD"
	if phase == Phase.MOVE and play == Play.BREACH:
		return "ROUND TO THE DOOR"
	if phase == Phase.MOVE and play == Play.TRENCH:
		return "ROUND TO ITS END"
	return PHASE_NAME[phase]







func speaks() -> bool:
	if not on or not modern_on or sq == null or pick == Play.DEFAULT:
		return false
	if phase != Phase.NONE:
		return true
	var c: int = sq.cmd
	var fo = sq.field_order
	return c == Squad.Cmd.FLANK_L or c == Squad.Cmd.FLANK_R\
	or (c == Squad.Cmd.MOVE and fo != null and fo.kind == FieldOrder.Kind.ATTACK and sq.attack_moving())\
	or (c == Squad.Cmd.ASSAULT and sq.breach_at == Vector3.INF)


func shown() -> int:
	return card_of(play) if phase != Phase.NONE else -1


func element_of(m) -> int:
	return int(elem.get(m, 0))



func stage_marks() -> Array:
	var out: Array = []
	for m in moving:
		if spot.has(m):
			out.append(spot[m])
	return out



func loa_line() -> Array:
	if phase < Phase.CLOSE or not dir_in.has(1) or play == Play.TRENCH or play == Play.BREACH:
		return []
	var d: Vector3 = dir_in[1]
	var c: Vector3 = obj + d * LOA_D
	var across: = Vector3( - d.z, 0.0, d.x)
	return [c - across * 16.0, c + across * 16.0]







var _aps: = {}

var net_view: = {}


func _note_aps() -> void :
	_aps.clear()
	for e in routes:
		var pts: Array = routes[e]
		if not pts.is_empty():
			_aps[e] = pts[pts.size() - 1]







func plan_view() -> Dictionary:
	if not net_view.is_empty():
		return net_view
	if phase == Phase.NONE or sq == null:
		return {}
	var els: = {}
	var base: Array = []
	for m in elem:
		if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body) or m.body.dead or m.body.downed:
			continue
		var e: = int(elem[m])
		if e == 0:
			base.append(m.body)
		else:
			if not els.has(e):
				els[e] = []
			(els[e] as Array).append(m.body)
	var out: Array = []
	var es: Array = els.keys()
	es.sort()
	for e in es:
		var way: Array = (routes.get(e, []) as Array).duplicate() if phase <= Phase.MOVE else []
		out.append([int(e), els[e], way, _aps.get(e, Vector3.INF)])
	var v: = {"key": plan_key(), "play": play, "phase": phase, "obj": obj, "els": out, "base": base}
	if play == Play.BREACH and _door != null:
		v["door"] = [_door.stack_point(), _door.inside_point()]
	if play == Play.TRENCH and dir_in.has(1):
		v["trench"] = [_trench_end, dir_in[1], _trench_len]
	var l: = loa_line()
	if not l.is_empty():
		v["loa"] = l
	return v



func plan_key() -> int:
	return (int(began * 10.0) * 31 + play) & 1073741823


func set_pick(p: int) -> void :
	p = clampi(p, 0, Play.size() - 1)
	picked = true
	if p == pick:
		return
	pick = p

	if phase != Phase.NONE:
		_replan = true


var _replan: = false


var _fixed: = 0.0
var _route_cache: = {}


var pick_hold_ms: = 0






func step(live: Array) -> bool:
	if not on or sq == null or (only_team >= 0 and sq.team != only_team):
		if phase != Phase.NONE:
			_end(live, "off")
		return false
	_note_known()
	if phase == Phase.NONE:
		if not _may_begin(live):
			return false
		_begin(live)
		if phase == Phase.NONE:
			return false
	elif _new_order() or live.size() < 2:
		_end(live, "order" if live.size() >= 2 else "spent")
		return false
	elif _replan:
		_replan = false
		_end(live, "repick")
		if not _may_begin(live, true):
			return false
		_begin(live)
		if phase == Phase.NONE:
			return false
	_prune(live)
	_run(live)
	if phase == Phase.NONE:
		return false
	_apply(live)
	return true














const COMING_EVERY: = 1.6
const COMING_M: = 2.4
const COMING_HOLD: = 10.0
const MOVED_M: = 25.0
var _seen_at: = {}
var _seen_prev: = {}
var _seen_t: = -99.0
var _coming_until: = -99.0
var _two_looks: = false

var _seen_fresh: = {}


func _coming_on() -> bool:
	var now: = _now()
	if now - _seen_t >= COMING_EVERY:
		var c: Vector3 = sq.centre()
		var looked: = 0
		var coming: = 0
		var next: = {}
		var next_seen: = {}
		var looked_any: = 0
		var fresh: bool = now - _seen_t < COMING_EVERY * 2.5
		for id in sq.known:
			var k: Dictionary = sq.known[id]
			var e = k.enemy
			if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
				continue
			var q: Vector3 = k.pos
			next[id] = q

			var seen_now: bool = now - float(k.get("time", now)) < COMING_EVERY * 1.5
			if seen_now:
				next_seen[id] = true
			if fresh and _seen_at.has(id):
				var was: Vector3 = _seen_at[id]
				looked_any += 1


				if modern_on and not (seen_now and _seen_fresh.has(id)):
					continue
				looked += 1
				var near_by: = Vector2(was.x - c.x, was.z - c.z).length() - Vector2(q.x - c.x, q.z - c.z).length()




				var walked: = true
				if modern_on:
					walked = false
					if _seen_prev.has(id):
						var before: Vector3 = _seen_prev[id]


						walked = Vector2(before.x - c.x, before.z - c.z).length() - Vector2(q.x - c.x, q.z - c.z).length() > COMING_M * 2.5
				if near_by > COMING_M and walked:
					coming += 1
					if log_on:
						_log("coming? one of theirs %.1f m nearer in %.1f s: known %s -> %s, he is at %s, %s" % [
							near_by, now - _seen_t, 
							_rel(was), _rel(q), _rel(e.global_position), "moving" if e.is_moving() else "still"])

		_seen_prev = _seen_at if fresh else {}
		_seen_at = next
		_seen_fresh = next_seen
		_seen_t = now
		if looked > 0 and coming * 2 >= looked:
			_coming_until = now + COMING_HOLD

		_two_looks = looked_any > 0
	return now < _coming_until



func _may_begin(live: Array, again: = false) -> bool:
	far = false

	if pick == Play.DEFAULT:
		return _no("default")
	if live.size() < MIN_MEN or sq.medical:
		return _no("few")


	if sq.fights_along_trench(live):
		return _no("along its own trench")
	if not again and _now() < _rest_until:
		return _no("rest")


	if _failed > 0 and pick != Play.SUPPORT and (live.size() < 4 or _ours(live, _enemy_middle()) < _strength_at(_enemy_middle()) * 2):
		return _no("weak")

	var no_contact: bool = sq.focus == null or not is_instance_valid(sq.focus) or not sq.in_contact()
	var house_first: bool = no_contact and _house_first(live)
	if no_contact and not house_first:
		return _no("no contact")




	var held_line: bool = sq.garrison
	if held_line and modern_on:
		var c0: Vector3 = sq.centre()
		held_line = Vector2(c0.x - sq.cmd_at.x, c0.z - sq.cmd_at.z).length() < GARRISON_R
	if sq.breach != Squad.Breach.NONE or sq.block_clear != null or held_line:
		return _no("breach or garrison")




	var c: int = sq.cmd
	var fo = sq.field_order






	var house_named: bool = _pushes() and c == Squad.Cmd.MOVE and (pick == Play.AUTO or pick == Play.BREACH)\
	and _ordered_house() != null
	var attacking: bool = c == Squad.Cmd.FLANK_L or c == Squad.Cmd.FLANK_R\
	or (c == Squad.Cmd.MOVE and fo != null and fo.kind == FieldOrder.Kind.ATTACK and sq.attack_moving())\
	or (c == Squad.Cmd.ASSAULT and sq.breach_at == Vector3.INF) or house_named
	if not attacking:
		return _no("not an attack (cmd %d)" % int(c))

	if sq.formed and sq.drill != null and sq.drill.pushing() and not house_named:
		return _no("pushing")
	if not sq.formed and sq.field_order != null and sq.field_order.pushing():
		return _no("party pushing")

	if _posted(live):
		return _no("posted")

	if _coming_on() and pick != Play.SUPPORT:
		return _no("they are coming on")



	if not _two_looks and not house_first:
		return _no("no contact")



	if not modern_on and pick == Play.AUTO and _strength_at(_enemy_middle()) >= live.size():
		return _no("outnumbered (%d of theirs known)" % _strength_at(_enemy_middle()))


	var c0: Vector3 = sq.centre()
	var e0: = _enemy_middle()
	if house_first:
		var oh = _ordered_house()
		e0 = Vector3(oh.centre.x, 0.0, oh.centre.z)
	var d0: = Vector2(c0.x - e0.x, c0.z - e0.z).length()
	if d0 > FAR_R:


		far = true
		return _no("far, %d m" % (int(d0 / 5.0) * 5))

	if ( not house_first and sq.focus.below) or sq.centre_below():
		return _no("below")
	return true



var _no_why: = ""






var far: = false


func _no(why: String) -> bool:
	if why != "no contact" and why != "rest":


		if (log_on and why != _no_why) or ( not log_on and said_on and _mine()\
		and why.get_slice(",", 0) != _no_why.get_slice(",", 0)):
			print("[play]         %s t%d  no play: %s" % [sq.name, sq.team, why])


		if playlog_on and PlayLog.on and why != "default" and _mine()\
		and why.get_slice(",", 0) != _no_why.get_slice(",", 0):
			PlayLog.note("PLAY", "%s  no play: %s" % [_tag(), why])
	_no_why = why
	return false


func _posted(live: Array) -> bool:
	var n: = 0
	for m in live:
		if m.has_order() or m.defending():
			n += 1
	return n * 2 >= live.size()



func _new_order() -> bool:
	if sq.field_order != _fo0:



		if _fo0 != null and sq.field_order == null and phase >= Phase.THROUGH\
		and sq.cmd == Squad.Cmd.HOLD:
			_fo0 = null
			_cmd0 = sq.cmd
			_at0 = sq.cmd_at
			return false
		return true
	if _fo0 != null:
		return false
	return sq.cmd != _cmd0 or sq.cmd_at.distance_to(_at0) > 4.0


func _begin(live: Array) -> void :
	var now: = _now()
	from = sq.centre()
	obj = _enemy_middle()

	if (sq.focus == null or not is_instance_valid(sq.focus) or not sq.in_contact()) and _house_first(live):
		var oh = _ordered_house()
		obj = Vector3(oh.centre.x, 0.0, oh.centre.z)
	var v: = from - obj
	v.y = 0.0
	if v.length() < 3.0:
		return
	away = v.normalized()
	elem.clear()
	routes.clear()
	dir_in.clear()
	lane.clear()
	spot.clear()
	moving.clear()
	groups.clear()
	turn = 0
	_hopping = false
	_hop_end = -99.0
	_nades = 0
	_fought = false
	_pre_fight = false
	_not_won = false
	_stuck = 0
	_met.clear()
	_smoke_due = false
	_fo0 = sq.field_order
	_cmd0 = sq.cmd
	_at0 = sq.cmd_at
	began = now
	_passed = Vector3.INF
	_passed_e = -1
	_passed_two = false
	_elem_start = 0
	_elem_men = []
	_gren_retry = false
	_bay_t = -1
	_support_mt = null
	_ap_hold = -1.0
	_close_known = 0
	_passed_by.clear()
	_called = 0
	_sup_called = false
	_friends_t = -99.0
	_way_pops = 0
	_friends_said = false
	_said_fire = false
	_gun_seen = false
	_side = 0.0
	_far_hold = false
	_fixed = sq._enemy_fixed()
	_route_cache.clear()
	play = _resolve(live)
	sq.garrison = false
	if not _plan(live):

		_rest_until = now + REST
		return
	_note_aps()
	_to(Phase.SUPPRESS)
	begun[NAME[play]] = int(begun.get(NAME[play], 0)) + 1
	_log_plan(live, "BEGIN")
	_begin_up(live)
	if modern_on and not _quiet_begin:
		_say_plan(live)
	_quiet_begin = false


func _to(p: int) -> void :
	if (log_on or said_on or (playlog_on and PlayLog.on and _mine())) and p != phase:
		_log("%s -> %s after %.1f s; their heads %.2f down, %d of theirs up, %d of ours laying fire" % [PHASE_NAME[phase], 
			PHASE_NAME[p], _now() - since, _fixed, _enemy_up(), _laying], true)
	phase = p
	since = _now()
	_say_phase(p)



func _end(live: Array, why: String) -> void :
	_why = why
	ended[why] = int(ended.get(why, 0)) + 1
	_log("END (%s) in %s" % [why, PHASE_NAME[phase]], true)
	_lift_support(true)
	if why == "spent" or why == "held" or why == "called off":
		_failed += 1
	elif why == "done":
		_failed = 0
	phase = Phase.NONE
	moving.clear()
	spot.clear()
	_up.clear()
	_post.clear()
	_band.clear()
	_fwd_base.clear()
	_end_leg = false
	sq.bounding = false
	sq.bound_bare = false
	if _breaching:

		_breaching = false
		sq._clear_peek(live)
		sq._hand_back_pushed(live)
		for m in live:
			if m.order_posted:
				m.clear_order()
		sq.breach = Squad.Breach.NONE
		sq.breach_at = Vector3.INF
		sq.breach_into = Vector3.INF
	_rolling = false
	_rest_until = _now() + (REST * 4.0 if (why == "spent" or why == "held" or why == "called off") else REST)
	for m in live:
		sq.orders[m] = Squad.Order.FOLLOW


		if m.direct_job != null and m.direct_job.kind == SoldierBrain.DIRECT.Kind.SUPPRESS\
		and m.direct_job.end_t < INF:
			SoldierBrain.DIRECT.end_job(m)
	if sq.plan != Squad.Plan.ADVANCE:
		sq.plan = Squad.Plan.FIX if sq.in_contact() else Squad.Plan.ADVANCE
		sq._plan_at = _now()
		if sq.plan == Squad.Plan.FIX:
			for m in live:
				sq.orders[m] = Squad.Order.BASE_OF_FIRE



func _prune(live: Array) -> void :
	for d: Dictionary in [elem, lane, spot, moving, _up, _post, _band, _fwd_base]:
		for m in d.keys():
			if not live.has(m):
				d.erase(m)
	for m in live:
		if not elem.has(m):

			elem[m] = 0
	for gi in groups.size():
		var g: Array = groups[gi]
		for i in range(g.size() - 1, -1, -1):
			if not live.has(g[i]):
				g.remove_at(i)



func _apply(live: Array) -> void :


	if _breaching:
		for m in live:
			if int(elem.get(m, 0)) == 0:
				sq.orders[m] = Squad.Order.BASE_OF_FIRE
		return
	var any: = false
	var mid: = Vector3.ZERO
	var n: = 0
	for m in live:
		var goes: bool = (moving.has(m) or _up.has(m)) and spot.has(m) and not m.has_order()



		if _post.has(m):
			if goes or not spot.has(m) or m.has_order():
				_post.erase(m)
			else:
				sq.orders[m] = Squad.Order.MANOEUVRE
				continue
		sq.orders[m] = Squad.Order.MANOEUVRE if goes else Squad.Order.BASE_OF_FIRE
		if goes:
			any = true
			mid += spot[m]
			n += 1

			if m.direct_job != null and m.direct_job.kind == SoldierBrain.DIRECT.Kind.SUPPRESS\
			and m.direct_job.end_t < INF:
				SoldierBrain.DIRECT.end_job(m)


	var want: int = Squad.Plan.FLANK if (any or phase == Phase.CLOSE or _rolling) else Squad.Plan.FIX
	if sq.plan != want:
		sq.plan = want
		sq._plan_at = _now()
	if n > 0:
		sq.flank_stage = mid / float(n)
		var lat: = (sq.flank_stage - from).dot(Vector3(away.z, 0.0, - away.x))
		sq.flank_side = 1.0 if lat >= 0.0 else -1.0
	sq.objective = obj






func _enemy_middle() -> Vector3:


	if sq.focus == null or not is_instance_valid(sq.focus):
		return obj
	var f: Vector3 = sq.focus.global_position
	var c: = Vector3.ZERO
	var n: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var p: Vector3 = k.pos
		if Vector2(p.x - f.x, p.z - f.z).length() < 24.0:
			c += p
			n += 1
	if n == 0:
		return Vector3(f.x, 0.0, f.z)
	c /= float(n)
	return Vector3(c.x, 0.0, c.z)


func _enemy_up() -> int:
	var n: = 0
	for id in sq.known:
		var e = sq.known[id].enemy
		if is_instance_valid(e) and not e.dead and not e.downed and not e.surrendered:
			n += 1
	return n



func _enemy_near(p: Vector3, r: float) -> int:
	var n: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var q: Vector3 = k.pos
		if Vector2(q.x - p.x, q.z - p.z).length() < r:
			n += 1
	return n


func _smokes(live: Array) -> int:
	var n: = 0
	for m in live:
		if m.body.smokes > 0 and not m.body.is_leader:
			n += 1
	return n




func _resolve(live: Array) -> int:
	var p: = pick

	if p == Play.AUTO and sq.cmd == Squad.Cmd.FLANK_L:
		p = Play.FLANK_L
	elif p == Play.AUTO and sq.cmd == Squad.Cmd.FLANK_R:
		p = Play.FLANK_R
	if p == Play.AUTO:
		p = _estimate(live)
	var n: = live.size()

	if p == Play.ASSAULT:
		p = _best_flank()
	if p == Play.BUNKER and (n < 4 or _their_gun() == Vector3.INF):
		p = _best_flank()
	if (p == Play.PINCER and n < 6) or ((p == Play.FLANK_L or p == Play.FLANK_R) and n < 4):
		p = Play.LINE if n < 4 else _best_flank()
	if p == Play.SMOKE and _smokes(live) == 0:
		p = Play.LINE

	if p == Play.TRENCH and _trench_line().is_empty():
		p = _best_flank()
	if p == Play.BREACH and _enemy_house() == null:
		p = _best_flank()
	if (p == Play.TRENCH or p == Play.BREACH or p == Play.CREEP) and n < 4:
		p = Play.LINE
	return p




static var keep_play_on: bool = not UserArgs.args.has("--oldreplan")



func _estimate(live: Array) -> int:
	var n: = live.size()
	var d: = Vector2(from.x - obj.x, from.z - obj.z).length()
	var theirs: = maxi(_strength(), 1)

	if n >= 4 and _enemy_house() != null:
		return Play.BREACH
	if n >= 4 and _enemy_in_trench() and not _trench_line().is_empty():
		return Play.TRENCH

	if modern_on and n >= 4 and _gun_dug():
		return Play.BUNKER

	if d < RUSH_R and n >= theirs * 2:
		return Play.RUSH


	if modern_on and _strength() >= _ours(live):
		return Play.SUPPORT
	if n < 4:
		return Play.LINE
	var l: = _route(LEFT, FLANK_ANGLE)
	var r: = _route(RIGHT, FLANK_ANGLE)
	var lk: bool = l.ok
	var rk: bool = r.ok
	if not lk and not rk:
		return Play.SMOKE if _smokes(live) >= 2 and d < Squad.SCREEN_MAX_RANGE else Play.LINE





	if lk and rk and n >= PINCER_AUTO_MEN and float(l.expo) < EXPO_HIDDEN and float(r.expo) < EXPO_HIDDEN:
		return Play.PINCER
	var best: Dictionary = l if (lk and ( not rk or float(l.score) >= float(r.score))) else r

	if float(best.expo) > EXPO_BARE and _smokes(live) >= 2 and d < Squad.SCREEN_MAX_RANGE:
		return Play.SMOKE
	return Play.FLANK_L if best == l else Play.FLANK_R



const GARRISON_R: = 32.0

const PINCER_AUTO_MEN: = 10


const EXPO_HIDDEN: = 1.2
const EXPO_BARE: = 3.4



var _far_hold: = false

var _nw_t: = 0.0
var _nw_n: = 0
const OUTGUN_MAX: = 90.0
const OUTGUN_LOST: = 2

var _side: = 0.0


func _best_flank() -> int:
	var l: = _route(LEFT, FLANK_ANGLE)
	var r: = _route(RIGHT, FLANK_ANGLE)



	if modern_on and _side == LEFT and bool(l.ok):
		return Play.FLANK_L
	if modern_on and _side == RIGHT and bool(r.ok):
		return Play.FLANK_R
	if bool(l.ok) and ( not bool(r.ok) or float(l.score) >= float(r.score)):
		_side = LEFT
		return Play.FLANK_L
	if bool(r.ok):
		_side = RIGHT
		return Play.FLANK_R
	return Play.LINE











static var trench_pick_on: bool = not UserArgs.args.has("--oldtrenchpick")
const TRENCH_KNOWN_R: = 24.0
const TRENCH_POST_R: = 2.5


func _enemy_in_trench() -> bool:
	var f = sq.focus
	var one: bool = f != null and is_instance_valid(f) and f.brain != null and f.brain.in_trench()
	if one or not trench_pick_on:
		return one
	var g = sq.game
	if g == null or g.get("trench") == null:
		return false
	var fo = sq.field_order
	if fo != null and fo.kind == FieldOrder.Kind.ATTACK and fo.goal == FieldOrder.Goal.TRENCH:
		return true
	var near: = 0
	var dug: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var p: Vector3 = k.pos
		if Vector2(p.x - obj.x, p.z - obj.z).length() > TRENCH_KNOWN_R:
			continue
		near += 1
		if g.trench.contains_point(p) or _dug_near(p, TRENCH_POST_R) != p:
			dug += 1
	return dug >= 2 and dug * 2 >= near



func _unseen(live: Array) -> bool:
	if sq.casualties() > 0:
		return false
	for m in live:
		if m.body.suppression > 0.08 or m.body.under_fire():
			return false
	return true






















static var house_pick_on: bool = not UserArgs.args.has("--oldhousepick")



func _ordered_house():
	if not house_pick_on:
		return null
	var fo = sq.field_order
	if fo == null or fo.kind != FieldOrder.Kind.ATTACK or fo.goal != FieldOrder.Goal.HOUSE:
		return null
	var t = fo.target
	if t == null or not (t is BuildingGen.Building) or t.fallen\
	or ((t.doors as Array).is_empty() and (t.entries() as Array).is_empty()):
		return null
	return t




static var house_first_on: bool = not UserArgs.args.has("--oldhousefirst")


func _house_first(live: Array) -> bool:
	return house_first_on and modern_on and (pick == Play.AUTO or pick == Play.BREACH) and live.size() >= 4\
	and _ordered_house() != null



func _enemy_house():
	var g = sq.game
	if g == null or g.arena == null:
		return null
	var oh = _ordered_house()
	if oh != null:
		return oh
	var count: = {}
	var up: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		up += 1
		var b = g.arena.building_at(k.pos, 0.6)



		if b != null and not b.fallen and _seen_prev.has(id)\
		and g.arena.building_at(_seen_prev[id], 0.6) == b:
			count[b] = int(count.get(b, 0)) + 1
	var best = null
	var best_n: = 0
	for b in count:
		if int(count[b]) > best_n:
			best_n = int(count[b])
			best = b


	if best == null or best_n * 3 < up * 2:
		return null
	if (best.doors as Array).is_empty() and (best.entries() as Array).is_empty():
		return null
	return best




func _trench_line() -> Dictionary:
	var g = sq.game
	if g == null or g.cover == null:
		return {}
	var pts: Array = []
	for cp: CoverPoint in g.cover.near(obj, TRENCH_R, sq.team):
		if cp.kind == CoverPoint.Kind.TRENCH\
		and Vector2(cp.position.x - obj.x, cp.position.z - obj.z).length() < TRENCH_R:
			pts.append(cp.position)
	if pts.size() < 4:
		return {}
	var mean: = Vector3.ZERO
	for p: Vector3 in pts:
		mean += p
	mean /= float(pts.size())
	var sxx: = 0.0
	var szz: = 0.0
	var sxz: = 0.0
	for p: Vector3 in pts:
		var dx: = p.x - mean.x
		var dz: = p.z - mean.z
		sxx += dx * dx
		szz += dz * dz
		sxz += dx * dz
	var ang: = 0.5 * atan2(2.0 * sxz, sxx - szz)
	var axis: = Vector3(cos(ang), 0.0, sin(ang))
	var lo: = INF
	var hi: = - INF
	for p: Vector3 in pts:
		var d: = (p - mean).dot(axis)
		lo = minf(lo, d)
		hi = maxf(hi, d)
	if hi - lo < 10.0:
		return {}
	mean.y = 0.0
	return {"axis": axis, "a": mean + axis * lo, "b": mean + axis * hi, "mid": mean, "len": hi - lo, 
		"posts": pts}



func _dug_near(p: Vector3, r: = 5.0) -> Vector3:
	var g = sq.game
	if g == null or g.cover == null:
		return p
	var best: = p
	var best_d: = r
	for cp: CoverPoint in g.cover.near(p, r, sq.team):
		if cp.kind != CoverPoint.Kind.TRENCH:
			continue
		var d: = Vector2(cp.position.x - p.x, cp.position.z - p.z).length()
		if d < best_d:
			best_d = d
			best = cp.position
	return best



const LEFT: = -1.0
const RIGHT: = 1.0



func _seen_from(p: Vector3) -> int:
	var g = sq.game
	var n: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var q: Vector3 = k.pos
		if g.map.sight_clear(Vector3(q.x, 1.5, q.z), Vector3(p.x, 1.2, p.z)):
			n += 1
	return n








func _route(side: float, deg: float, ap_extra: = -1.0) -> Dictionary:
	var key: = "%d:%d:%d" % [int(side), int(deg), int(ap_extra)]
	if _route_cache.has(key):
		return _route_cache[key]
	var out: = {"ok": false, "pts": [], "expo": 99.0, "cover": 0, "score": -99.0, "side": side, "seen": 99}
	_route_cache[key] = out
	var g = sq.game
	if g == null or g.map == null:
		return out
	var d0: = Vector2(from.x - obj.x, from.z - obj.z).length()
	var ap_r: = clampf(d0 * 0.45, AP_NEAR, AP_FAR)
	if ap_extra >= 0.0:
		ap_r = AP_NEAR + ap_extra
	var wide: = clampf(d0 * 0.85, WIDE_MIN, WIDE_MAX)


	var cap: = _out_cap()
	var r_lo: = AP_NEAR + 8.0
	var ap_lo: = AP_NEAR - 6.0
	if cap < INF:
		ap_r = minf(ap_r, cap)
		r_lo = minf(r_lo, cap * 0.7)
		ap_lo = minf(ap_lo, cap * 0.6)
	var half: float = g.arena.half if g.arena != null and "half" in g.arena else 150.0
	var pts: Array = []
	var expo: = 0.0
	var cover: = 0
	var seen: = 0
	var last: = from


	var steps: = [[deg * 0.42, minf(maxf(wide, minf(d0, WIDE_MAX)), cap)], [deg * 0.84, minf(wide, cap)]]
	for st in steps:
		var a: = deg_to_rad(float(st[0])) * side
		var dir: = away.rotated(Vector3.UP, a)
		var best: = Vector3.INF
		var best_k: = INF
		var best_seen: = 0
		for dr: float in [0.0, -9.0, 10.0, 20.0, 30.0]:
			var r: float = float(st[1]) + dr
			if r < r_lo or r > minf(WIDE_MAX + 20.0, cap + 0.5):
				continue
			var p: Vector3 = obj + dir * r
			if absf(p.x) > half - 9.0 or absf(p.z) > half - 9.0:
				continue
			var q: = _free(p)

			if Vector2(q.x - p.x, q.z - p.z).length() > 12.0:
				continue
			var sn: = _seen_from(q)
			var k: float = float(sn) * 2.0 + float(g.map.exposure_at(sq.team, q)) + absf(dr) * 0.03\
			+ last.distance_to(q) * 0.012
			if k < best_k:
				best_k = k
				best = q
				best_seen = sn
		if best == Vector3.INF:
			return out
		for k2 in range(1, 4):
			expo += g.map.exposure_at(sq.team, last.lerp(best, float(k2) / 3.0))
		seen += best_seen
		pts.append(best)
		last = best

	var ap: = Vector3.INF
	var ap_k: = - INF
	for da: float in [0.0, -12.0, 10.0]:
		for dr: float in [0.0, 6.0, 12.0]:
			if ap_r + dr > cap + 0.5:
				continue
			var a: = deg_to_rad(deg + da) * side
			var p: Vector3 = obj + away.rotated(Vector3.UP, a) * (ap_r + dr)
			if absf(p.x) > half - 9.0 or absf(p.z) > half - 9.0:
				continue
			var q: = _free(p)
			if Vector2(q.x - p.x, q.z - p.z).length() > 9.0:
				continue
			if Vector2(q.x - obj.x, q.z - obj.z).length() < ap_lo:
				continue
			var cn: = 0
			for cp: CoverPoint in g.cover.near(q, 8.0, sq.team):
				if cp.position.distance_to(q) < 8.0 and (cp.reserved_by == null or not is_instance_valid(cp.reserved_by)):
					cn += 1
			var k: float = float(mini(cn, 8)) * 0.5 - absf(da) * 0.04 - dr * 0.05\
			- float(g.map.exposure_at(sq.team, q)) * 0.5
			if k > ap_k:
				ap_k = k
				ap = q
				cover = cn
	if ap == Vector3.INF:
		return out
	for k3 in range(1, 4):
		expo += g.map.exposure_at(sq.team, last.lerp(ap, float(k3) / 3.0))
	pts.append(ap)

	var got: = rad_to_deg(acos(clampf((ap - obj).normalized().dot(away), -1.0, 1.0)))
	if got < deg * 0.55 and deg > 20.0:
		return out
	out.ok = true
	out.pts = pts
	out.expo = expo / 3.0
	out.cover = cover
	out.seen = seen
	out.score = float(mini(cover, 14)) * 0.5 - expo * 0.63 - float(seen) * 0.9
	return out




func _route_to(ap: Vector3, out_r: = 0.0) -> Dictionary:
	var out: = {"ok": false, "pts": [], "expo": 99.0, "cover": 0, "score": -99.0, "side": RIGHT}
	var g = sq.game
	if g == null or g.map == null:
		return out
	var v: = ap - obj
	v.y = 0.0
	if v.length() < 1.0:
		return out
	var w: = v.normalized()
	var a: = atan2(w.x * away.z - w.z * away.x, away.dot(w))
	var side: = RIGHT if a >= 0.0 else LEFT
	var deg: = absf(rad_to_deg(a))
	var d0: = Vector2(from.x - obj.x, from.z - obj.z).length()
	var wide: = clampf(d0 * 0.85, WIDE_MIN, WIDE_MAX)
	var pts: Array = []
	var expo: = 0.0
	var cover: = 0
	var half: float = g.arena.half if g.arena != null and "half" in g.arena else 150.0
	var last: = from
	var steps: Array = []

	if deg > 35.0:
		steps.append([deg * 0.42, maxf(wide, minf(d0, WIDE_MAX))])
		steps.append([minf(deg * 0.84, deg - 8.0), maxf(wide * 0.8, v.length() + 8.0)])

	var cap: = _out_cap()
	if cap < INF:
		for st: Array in steps:
			st[1] = maxf(minf(float(st[1]), cap), v.length() + 4.0)
	for st in steps:
		var dir: = away.rotated(Vector3.UP, deg_to_rad(float(st[0])) * side)
		var p: Vector3 = obj + dir * float(st[1])

		if out_r > 0.0:
			var far: float = float(st[1])
			var tries: = 0

			var clear_r: float = out_r + (9.0 if pts.is_empty() else 0.0)
			while tries < 7 and _enemy_near(p, clear_r) > 0:
				far += 5.0
				p = obj + dir * far
				tries += 1
		p.x = clampf(p.x, - half + 9.0, half - 9.0)
		p.z = clampf(p.z, - half + 9.0, half - 9.0)
		var q: = _free(p)
		if Vector2(q.x - p.x, q.z - p.z).length() > 14.0:
			return out
		for k in range(1, 4):
			expo += g.map.exposure_at(sq.team, last.lerp(q, float(k) / 3.0))
		for cp: CoverPoint in g.cover.near(q, 8.0, sq.team):
			if cp.position.distance_to(q) < 8.0:
				cover += 1
		pts.append(q)
		last = q
	var end: = _free(ap)
	if Vector2(end.x - ap.x, end.z - ap.z).length() > 9.0:
		return out
	for k in range(1, 4):
		expo += g.map.exposure_at(sq.team, last.lerp(end, float(k) / 3.0))
	pts.append(end)
	out.ok = true
	out.pts = pts
	out.side = side
	out.expo = expo / float(pts.size())
	out.cover = cover
	out.score = float(mini(cover, 14)) * 0.5 - expo * 0.63
	return out




func _plan(live: Array) -> bool:
	_house = null
	_door = null
	_breaching = false
	_rolling = false
	_leg_n.clear()
	_leg_t.clear()
	_leg_max.clear()
	_start_at.clear()
	_stagger.clear()
	_dashed.clear()
	_cor.clear()
	_hold_until.clear()
	match play:
		Play.FLANK_L, Play.FLANK_R:
			return _plan_flank(live, LEFT if play == Play.FLANK_L else RIGHT)
		Play.PINCER:
			return _plan_pincer(live)
		Play.TRENCH:
			return _plan_trench(live)
		Play.BREACH:
			return _plan_breach(live)
		Play.CREEP:
			return _plan_creep(live)
		Play.RUSH:
			return _plan_rush(live)
		Play.BUNKER:
			return _plan_bunker(live)
		Play.SUPPORT:
			return _plan_support(live)
	return _plan_line(live)



func _plan_fallback(live: Array) -> bool:
	play = _best_flank()
	if play == Play.LINE:
		return _plan_line(live)
	return _plan_flank(live, LEFT if play == Play.FLANK_L else RIGHT)





func _split_two(live: Array) -> void :
	var go: = -1
	if Squad.fire_teams_on and sq.team_count >= 2:
		var best: = INF
		for i in sq.team_count:
			var men: Array = sq.team_men(i, live)
			if men.size() < 2:
				continue
			var h: = 0.0
			for m in men:
				h += sq._hold_score(m)
			h /= float(men.size())
			if h < best:
				best = h
				go = i
		if go >= 0 and live.size() - sq.team_men(go, live).size() < Squad.BASE_MIN:
			go = -1
	if go >= 0:
		for m in live:
			elem[m] = 1 if sq.team_index(m) == go else 0
		if guns_base_on:
			_guns_to_base(live)
		return
	var ranked: = live.duplicate()
	ranked.sort_custom( func(a, b): return sq._hold_score(a) > sq._hold_score(b))
	var base_n: = maxi(Squad.BASE_MIN, int(ceil(float(ranked.size()) * 0.5)))
	for i in ranked.size():
		elem[ranked[i]] = 0 if i < base_n else 1











static var guns_base_on: bool = not UserArgs.args.has("--oldgunsplit")


func _guns_to_base(live: Array) -> void :
	var going: Array = []
	var holding: Array = []
	for m in live:
		if int(elem.get(m, 0)) == 1:
			if _long_gun(m):
				going.append(m)
		elif not _long_gun(m) and not m.body.is_leader and m.body.cls.kind == SoldierClass.Kind.RIFLEMAN:
			holding.append(m)
	if going.is_empty() or holding.is_empty():
		return
	going.sort_custom( func(a, b): return sq._hold_score(a) > sq._hold_score(b))
	holding.sort_custom( func(a, b): return sq._hold_score(a) < sq._hold_score(b))
	var n: = mini(going.size(), holding.size())
	var said: Array = []
	for i in n:
		elem[going[i]] = 0
		elem[holding[i]] = 1
		said.append(SoldierClass.NAME[going[i].body.cls.kind])
	_log("the long guns stay with the base: %s change places with %d of its rifles" % [", ".join(said), n])


func _long_gun(m) -> bool:
	var k: int = m.body.cls.kind
	return k == SoldierClass.Kind.LMG or k == SoldierClass.Kind.MARKSMAN or k == SoldierClass.Kind.SUPPORT\
	or k == SoldierClass.Kind.ROCKET


func _men_of(e: int, live: Array) -> Array:
	var out: Array = []
	for m in live:
		if int(elem.get(m, 0)) == e:
			out.append(m)
	return out




func _deal_lanes(men: Array, dir: Vector3) -> void :
	var across: = Vector3( - dir.z, 0.0, dir.x)
	var sorted: = men.duplicate()
	sorted.sort_custom( func(a, b):
		return a.body.global_position.dot(across) < b.body.global_position.dot(across))
	for i in sorted.size():
		lane[sorted[i]] = (float(i) - float(sorted.size() - 1) * 0.5) * LANE










const ELEM_MAX: = 3


func _trim_element(live: Array) -> void :
	if not modern_on or live.size() > 9:
		return
	var go: = _men_of(1, live)
	while go.size() > ELEM_MAX:
		var pick = go[0]
		for m in go:
			if sq._hold_score(m) > sq._hold_score(pick):
				pick = m
		elem[pick] = 0
		go.erase(pick)


func _plan_flank(live: Array, side: float) -> bool:
	var r: = _route(side, FLANK_ANGLE)
	if not bool(r.ok):

		r = _route( - side, FLANK_ANGLE)
		if not bool(r.ok):
			play = Play.LINE
			return _plan_line(live)
		if pick == Play.AUTO or pick == Play.TRENCH or pick == Play.ASSAULT or pick == Play.BUNKER:
			play = Play.FLANK_L if - side == LEFT else Play.FLANK_R
		else:
			play = Play.LINE
			return _plan_line(live)
	_split_two(live)
	_trim_element(live)
	var go: = _men_of(1, live)
	if go.size() < 2 or _men_of(0, live).size() < 1:
		play = Play.LINE
		return _plan_line(live)
	var pts: Array = r.pts
	routes[1] = pts.duplicate()
	var ap: Vector3 = pts[pts.size() - 1]
	var d: = obj - ap
	d.y = 0.0
	dir_in[1] = d.normalized()
	dir_in[0] = - away
	_deal_lanes(go, dir_in[1])
	_deal_lanes(_men_of(0, live), - away)

	groups = _pairs(go, dir_in[1])
	return true







func _plan_bunker(live: Array) -> bool:
	var gun: = _their_gun()
	if gun == Vector3.INF:
		return _plan_fallback(live)
	obj = Vector3(gun.x, obj.y, gun.z)
	var v: = from - obj
	v.y = 0.0
	if v.length() > 3.0:
		away = v.normalized()
	_route_cache.clear()
	var side: = LEFT if _best_flank() == Play.FLANK_L else RIGHT
	var r: = _route(side, FLANK_ANGLE)
	if not bool(r.ok):
		r = _route( - side, FLANK_ANGLE)
		if not bool(r.ok):
			play = Play.LINE
			return _plan_line(live)
	_split_two(live)
	var go: = _men_of(1, live)
	var want: = 2 if live.size() < 9 else 3
	while go.size() > want:
		var out = go[0]
		for m in go:
			if int(m.body.nades_all()) < int(out.body.nades_all()) or (int(m.body.nades_all()) == int(out.body.nades_all())\
			and sq._hold_score(m) > sq._hold_score(out)):
				out = m
		elem[out] = 0
		go.erase(out)
	if go.size() < 2 or _men_of(0, live).is_empty():
		play = Play.LINE
		return _plan_line(live)
	var pts: Array = r.pts
	routes[1] = pts.duplicate()
	var ap: Vector3 = pts[pts.size() - 1]
	var d: = obj - ap
	d.y = 0.0
	dir_in[1] = d.normalized()
	dir_in[0] = - away
	_deal_lanes(go, dir_in[1])
	_deal_lanes(_men_of(0, live), - away)
	groups = [go]
	return true



func _gun_dug() -> bool:
	var g = sq.game
	if g == null:
		return false
	for nst in g.nests:
		if not is_instance_valid(nst) or nst.gunner == null or not is_instance_valid(nst.gunner):
			continue
		for id in sq.known:
			var k: Dictionary = sq.known[id]
			if k.enemy == nst.gunner and not nst.gunner.dead and not nst.gunner.downed:
				return true
	return false







func _plan_support(live: Array) -> bool:
	for m in live:
		elem[m] = 0
	dir_in[0] = - away
	_deal_lanes(live, - away)
	groups.clear()
	return true


var _sup_called: = false


func _run_support(live: Array, held: float) -> void :
	if _beaten():
		_end(live, "done")
		return
	_not_won = true
	if not _sup_called and _up.is_empty():
		_sup_called = true
		_call_support(live)
	if pick == Play.AUTO and held > 6.0 and int(held / 4.0) != int((held - Squad.PLAN_INTERVAL) / 4.0)\
	and _strength() < _ours(live):
		_say_as(_boss(), &"ap_numbers")
		_end(live, "numbers")








const FRIENDS_R: = 90.0
var _friends_n: = 0
var _friends_t: = -99.0


func _ours(live: Array, p: = Vector3.INF) -> int:
	if not modern_on:
		return live.size()
	var now: = _now()
	if now - _friends_t > 1.5:
		_friends_t = now
		_friends_n = 0
		if p == Vector3.INF:
			p = obj
		var g = sq.game
		if g != null:
			for s in g.soldiers:
				if not is_instance_valid(s) or int(s.team) != int(sq.team) or s.dead or s.downed or s.surrendered:
					continue
				var b = s.brain
				if b == null or b.squad == null or b.squad == sq or not is_instance_valid(b.squad):
					continue
				if Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length() > FRIENDS_R:
					continue
				if b.squad.in_contact():
					_friends_n += 1
		_friends_n = mini(_friends_n, live.size() * 2)
		if _friends_n > 0 and not _friends_said and _not_won and phase == Phase.SUPPRESS:
			_friends_said = true
			_say_as(_boss(), &"ap_friends")
	return live.size() + _friends_n


func _rocket_the_gun(live: Array) -> void :
	var gun: = _their_gun()
	if gun == Vector3.INF:
		return
	for m in _men_of(0, live):
		var b = m.body
		if b != null and int(b.rockets) > 0 and not b.firing_rpg and b.start_rocket(gun + Vector3.UP * 0.6):
			_log("a rocket at their gun", true)
			_say_as(m, &"ap_rocket")
			return


func _plan_pincer(live: Array) -> bool:
	var l: = _route(LEFT, PINCER_ANGLE)
	var r: = _route(RIGHT, PINCER_ANGLE)
	if not bool(l.ok) or not bool(r.ok):
		play = _best_flank()
		if play == Play.LINE:
			return _plan_line(live)
		return _plan_flank(live, LEFT if play == Play.FLANK_L else RIGHT)

	var ranked: = live.duplicate()
	ranked.sort_custom( func(a, b): return sq._hold_score(a) > sq._hold_score(b))


	var base_n: = 3 if ranked.size() >= 9 else 2
	if modern_on:
		base_n = maxi(2, ranked.size() - (4 if ranked.size() < 10 else 6))
	var rest: Array = []
	for i in ranked.size():
		if i < base_n:
			elem[ranked[i]] = 0
		else:
			rest.append(ranked[i])

	var to_right: = Vector3(away.z, 0.0, - away.x)
	rest.sort_custom( func(a, b):
		return a.body.global_position.dot(to_right) < b.body.global_position.dot(to_right))
	var half_n: = int(ceil(float(rest.size()) * 0.5))
	for i in rest.size():
		elem[rest[i]] = 1 if i < half_n else 2
	for e in [1, 2]:
		var pts: Array = (l.pts if e == 1 else r.pts)
		routes[e] = pts.duplicate()
		var ap: Vector3 = pts[pts.size() - 1]
		var d: = obj - ap
		d.y = 0.0
		dir_in[e] = d.normalized()
		_deal_lanes(_men_of(e, live), dir_in[e])
	dir_in[0] = - away
	_deal_lanes(_men_of(0, live), - away)
	groups = [_men_of(1, live), _men_of(2, live)]
	return true




func _plan_line(live: Array) -> bool:
	for m in live:
		elem[m] = 1
	dir_in[1] = - away
	dir_in[0] = - away
	_deal_lanes(live, - away)
	groups.clear()
	if Squad.fire_teams_on and sq.team_count >= 2:
		for i in sq.team_count:
			var men: Array = sq.team_men(i, live)
			if not men.is_empty():
				groups.append(men)
	if groups.size() < 2:
		groups = _halves(live, - away)
	return groups.size() >= 1


func _plan_rush(live: Array) -> bool:

	var ranked: = live.duplicate()
	ranked.sort_custom( func(a, b): return sq._hold_score(a) > sq._hold_score(b))
	for i in ranked.size():
		elem[ranked[i]] = 0 if (i == 0 and ranked.size() >= 4) else 1
	dir_in[1] = - away
	dir_in[0] = - away
	_deal_lanes(_men_of(1, live), - away)
	_deal_lanes(_men_of(0, live), - away)
	groups = [_men_of(1, live)]
	return true






const TRENCH_R: = 34.0
const TRENCH_OFF: = 12.0

const BAY: = 8.0
const ROLL_MAX: = 55.0

var _trench_in: = false


const ENTRY_GAP: = 13.0

const TRENCH_NADES: = 6
var _trench_end: = Vector3.ZERO
var _trench_len: = 0.0
var _rolling: = false
var _quiet_t: = -1.0





func _plan_trench(live: Array) -> bool:
	var tl: = _trench_line()
	if tl.is_empty():
		return _plan_fallback(live)
	var axis: Vector3 = tl.axis
	var mid: Vector3 = tl.mid
	var across: = Vector3( - axis.z, 0.0, axis.x)
	var lo: = ((tl.a as Vector3) - mid).dot(axis)
	var hi: = ((tl.b as Vector3) - mid).dot(axis)


	var t_lo: = INF
	var t_hi: = - INF
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var rel: Vector3 = (k.pos as Vector3) - mid
		rel.y = 0.0
		var t: = rel.dot(axis)
		if absf(rel.dot(across)) > 10.0 or t < lo - 6.0 or t > hi + 6.0:
			continue
		t_lo = minf(t_lo, t)
		t_hi = maxf(t_hi, t)
	if t_lo == INF:
		t_lo = 0.0
		t_hi = 0.0
	var best: = {}
	var best_k: = - INF
	var best_t: = 0.0
	var best_sgn: = 1.0
	var best_in: = false
	for sgn: float in [-1.0, 1.0]:
		var end_t: = lo if sgn < 0.0 else hi


		var entry_t: = (t_lo if sgn < 0.0 else t_hi) + sgn * ENTRY_GAP
		var inside: = (entry_t - end_t) * sgn <= -1.0
		if not inside:
			entry_t = end_t + sgn * minf((entry_t - end_t) * sgn, TRENCH_OFF)



		var r: = _route_to(mid + axis * entry_t)
		if not bool(r.ok):
			continue

		var k2: = float(r.score) + (1.5 if inside else 0.0)
		if k2 > best_k:
			best_k = k2
			best = r
			best_t = entry_t
			best_sgn = sgn
			best_in = inside
	if best.is_empty():
		return _plan_fallback(live)
	_split_two(live)
	_fit_element(live)
	var go: = _men_of(1, live)
	if go.size() < 2 or _men_of(0, live).is_empty():
		play = Play.LINE
		return _plan_line(live)
	routes[1] = (best.pts as Array).duplicate()
	dir_in[1] = - axis * best_sgn
	dir_in[0] = - away
	_trench_end = mid + axis * best_t
	_trench_len = absf((lo if best_sgn > 0.0 else hi) - best_t)
	_trench_in = best_in
	_deal_lanes(go, dir_in[1])
	_deal_lanes(_men_of(0, live), - away)
	groups = _pairs(go, dir_in[1])
	_log("the trench: %d m of it, theirs along %d m; in %s, %d m from the nearest of them, %d m of it to clear" % [
		int(hi - lo), int(t_hi - t_lo), "by a bay of it" if best_in else "off its end", int(ENTRY_GAP), int(_trench_len)])
	return true







func _fit_element(live: Array) -> void :
	if not modern_on:
		return
	var base: = _men_of(0, live)
	for m in _men_of(1, live):
		var b = m.body
		if b == null or b.cls == null:
			continue
		var misfit: bool = b.cls.kind == SoldierClass.Kind.MEDIC\
		or (SoldierClass.kit_on and smoke_on and b.smokes <= 0)
		if not misfit:
			continue
		for k in base:
			var kb = k.body
			if kb == null or kb.cls == null or kb.is_leader or k.has_order() or (SoldierClass.kit_on and kb.smokes <= 0):
				continue
			var kind: int = kb.cls.kind
			if kind != SoldierClass.Kind.RIFLEMAN and kind != SoldierClass.Kind.SUPPORT and kind != SoldierClass.Kind.ROCKET:
				continue
			elem[m] = 0
			elem[k] = 1
			base.erase(k)
			break




func _dug_free(p: Vector3, r: float, taken: Array) -> Vector3:
	var g = sq.game
	var best: = p
	if g != null and g.cover != null:
		var best_d: = r
		for cp: CoverPoint in g.cover.near(p, r, sq.team):
			if cp.kind != CoverPoint.Kind.TRENCH or not cp.is_valid():
				continue
			if cp.reserved_by != null and is_instance_valid(cp.reserved_by):
				continue
			var d: = Vector2(cp.position.x - p.x, cp.position.z - p.z).length()
			if d >= best_d:
				continue
			var clash: = false
			for t: Vector3 in taken:
				if t.distance_to(cp.position) < 1.4:
					clash = true
					break


			if not clash and modern_on:
				for fq: Vector3 in _friends_at():
					if fq.distance_to(cp.position) < SPREAD:
						clash = true
						break
			if clash:
				continue
			best_d = d
			best = cp.position
	taken.append(best)
	return best




var _house = null
var _door = null
var _breaching: = false

const DOOR_OFF: = 6.0




const DOOR_OFF_FWD: = 15.0





func _plan_breach(live: Array) -> bool:
	var b = _enemy_house()
	if b == null:
		return _plan_fallback(live)
	var doors: Array = b.doors if not (b.doors as Array).is_empty() else b.entries()
	if doors.is_empty():
		return _plan_fallback(live)
	_split_two(live)
	var go: = _men_of(1, live)
	if go.size() < 2 or _men_of(0, live).is_empty():
		play = Play.LINE
		return _plan_line(live)
	var mid: = Vector3.ZERO
	for m in go:
		mid += m.body.global_position
	mid /= float(go.size())
	var best = null
	var best_k: = - INF
	var best_r: = {}
	for o in doors:
		var nrm: Vector3 = o.normal
		nrm.y = 0.0
		nrm = nrm.normalized()
		var r: = _route_to(o.stack_point() + nrm * (DOOR_OFF_FWD if _pushes() else DOOR_OFF))
		if not bool(r.ok):
			continue


		var k: = - absf(nrm.dot(away)) * 12.0 - (nrm.dot(away) * 4.0 if nrm.dot(away) > 0.0 else 0.0)\
		- mid.distance_to(o.stack_point()) * 0.08 + float(r.score) * 0.5
		if k > best_k:
			best_k = k
			best = o
			best_r = r
	if best == null:
		return _plan_fallback(live)
	_house = b
	_door = best
	routes[1] = (best_r.pts as Array).duplicate()
	var d: Vector3 = best.inside_point() - best.stack_point()
	d.y = 0.0
	dir_in[1] = d.normalized()
	dir_in[0] = - away
	_deal_lanes(go, dir_in[1])
	_deal_lanes(_men_of(0, live), - away)
	groups = [go]
	return true





const CREEP_STAGGER: = 9.0








func _plan_creep(live: Array) -> bool:
	var best_play: = _best_flank()
	if best_play == Play.LINE:
		return _plan_line(live)
	var r: = _route(LEFT if best_play == Play.FLANK_L else RIGHT, FLANK_ANGLE)
	if not bool(r.ok):
		return _plan_line(live)
	var to_right: = Vector3(away.z, 0.0, - away.x)
	var sorted: = live.duplicate()

	var sgn: = -1.0 if best_play == Play.FLANK_L else 1.0
	sorted.sort_custom( func(a, b):
		return a.body.global_position.dot(to_right) * sgn > b.body.global_position.dot(to_right) * sgn)

	var gun = null
	var gun_h: = - INF
	for m in sorted:
		var h: float = sq._hold_score(m)
		if h > gun_h:
			gun_h = h
			gun = m
	var rest: Array = []
	for m in sorted:
		if m != gun:
			rest.append(m)
	var mate = null
	var mate_d: = INF
	for m in rest:
		var d: float = m.body.global_position.distance_to(gun.body.global_position)
		if d < mate_d:
			mate_d = d
			mate = m
	if rest.size() >= 5:
		rest.erase(mate)
		elem[mate] = 0
	elem[gun] = 0
	var pairs: Array = []
	var i: = 0
	while i < rest.size():
		var take: = 2 if rest.size() - i != 3 else 3
		pairs.append(rest.slice(i, i + take))
		i += take
	if pairs.is_empty():
		return _plan_line(live)
	groups.clear()
	var pts: Array = r.pts
	var ap: Vector3 = pts[pts.size() - 1]
	var d_in: = obj - ap
	d_in.y = 0.0
	d_in = d_in.normalized()
	for j in pairs.size():
		var e: = j + 1
		for m in pairs[j]:
			elem[m] = e
		routes[e] = pts.duplicate()
		dir_in[e] = d_in
		_stagger[e] = float(j) * CREEP_STAGGER
		groups.append(pairs[j])

	var all: Array = []
	for g: Array in pairs:
		all.append_array(g)
	_deal_lanes(all, d_in)
	dir_in[0] = - away
	_deal_lanes(_men_of(0, live), - away)
	return true



func _pairs(men: Array, dir: Vector3) -> Array:
	var across: = Vector3( - dir.z, 0.0, dir.x)
	var sorted: = men.duplicate()
	sorted.sort_custom( func(a, b):
		return a.body.global_position.dot(across) < b.body.global_position.dot(across))
	if sorted.size() <= 3:

		return [sorted.slice(0, 1), sorted.slice(1)] if sorted.size() == 3 else [sorted]
	var a: Array = []
	var b: Array = []
	for i in sorted.size():

		if (i / 2) % 2 == 0:
			a.append(sorted[i])
		else:
			b.append(sorted[i])
	return [a, b]


func _halves(men: Array, dir: Vector3) -> Array:
	var across: = Vector3( - dir.z, 0.0, dir.x)
	var sorted: = men.duplicate()
	sorted.sort_custom( func(a, b):
		return a.body.global_position.dot(across) < b.body.global_position.dot(across))
	var a: Array = []
	var b: Array = []
	for i in sorted.size():
		if i % 2 == 0:
			a.append(sorted[i])
		else:
			b.append(sorted[i])
	return [a, b] if not b.is_empty() else [a]




func _run(live: Array) -> void :
	var now: = _now()
	var held: = now - since


	_fixed = lerpf(_fixed, sq._enemy_fixed(), 0.4)


	for id in sq.known:
		if not _met.has(id):
			_met[id] = sq.known[id].enemy
	_lay_base(live, now)
	_lift_support(false)
	if play == Play.BUNKER and modern_on:
		var gun_up: bool = _their_gun() != Vector3.INF
		if _gun_seen and not gun_up:
			_say_as(_base_voice(live), &"ap_gun_down")
		_gun_seen = gun_up




	if modern_on and _elem_start >= 2 and phase != Phase.BACK and phase != Phase.SUPPRESS and phase != Phase.FOLLOW\
	and phase != Phase.CONSOLIDATE and not _breaching and not _rolling and not _beaten()\
	and _elem_up() * 2 <= _elem_start\
	and maxi(_enemy_near(obj, 40.0), _ever_near(obj, 40.0)) >= _assaulting(live).size():
		_call_off(live, "half the element down")
		return


	match phase:
		Phase.SUPPRESS:
			moving.clear()
			_run_up(live, now)
			if modern_on and _far_hold:
				_break_step(live, now)


			sq.bounding = not _up.is_empty()


			sq.bound_bare = sq.bounding and _band.is_empty()


			if _push_off(live, now):
				return
			if sq.bounding:
				return

			held = now - since



			if _coming_on() and play != Play.SUPPORT and _called == 0:
				_say_as(_boss(), &"ap_coming")
				_end(live, "came on")
				return




			if modern_on and _not_won and _called == 0 and not _far_hold and play != Play.SUPPORT\
			and (now - _nw_t > OUTGUN_MAX or _nw_n - live.size() >= OUTGUN_LOST)\
			and (play == Play.TRENCH or play == Play.BUNKER or _enemy_in_trench() or _gun_dug()):
				_far_hold = true
				_log("outgunned by men who are dug in (%d s, %d lost to it): out of their reach, until another squad is in it" % [
					int(now - _nw_t), _nw_n - live.size()], true)
				_say_as(_boss(), &"ap_break")
				_begin_up(live, true)
				_break_smoke(live, now)
				return


			if modern_on and _far_hold:
				if int(held * 0.5) != int((held - Squad.PLAN_INTERVAL) * 0.5)\
				and _ours(live) >= maxi(_strength(), 1) * 2 and _friends_n > 0:
					_far_hold = false
					_log("another squad of ours is in the fight: back up to its line", true)
					_say_as(_boss(), &"ap_friends")
					_begin_up(live)
				return
			if held > 1.0 and int(held * 1.25) != int((held - Squad.PLAN_INTERVAL) * 1.25):
				_reestimate(live)
				if phase == Phase.NONE:
					return
			if play == Play.SUPPORT:
				_run_support(live, held)
				return
			if _fire_won(live, held):
				_not_won = false
				_step_off(live)
			elif not _not_won and held >= SUPPRESS_MAX * _tempo(live):
				_not_won = true
				_nw_t = now
				_nw_n = live.size()
				_log("the firefight is not won (%d of ours, %d of theirs up, their heads %.2f down): holding" % [
					live.size(), _enemy_up(), _fixed], true)

				if modern_on:
					_begin_up(live, true)
					_say_as(_boss(), &"ap_hold")

					_call_support(live)
					if not _up.is_empty():
						_say_as(_boss(), &"ap_online", {}, 3.2)
		Phase.SCREEN:
			moving.clear()

			if held > SCREEN_BUILD:
				_begin_close(live)
		Phase.MOVE:

			if not _up.is_empty():
				_run_up(live, now)
			_run_move(live, held)
		Phase.CLOSE:
			if _breaching:
				_run_breach(live, held)
			elif modern_on and play != Play.TRENCH and play != Play.RUSH and _strength() > _close_known\
			and not _may_close(live):


				_call_off(live, "more of them than it knew")
			else:
				_run_close(live, held)
		Phase.GRENADE:
			moving.clear()
			if _gren_retry:
				for th: Array in _throw_targets(live):
					if _nades < _g_all() and th[0].body.start_throw(th[1]):
						_nades += 1
						_last_nade_t = _now()
						_gren_retry = false
						since = now
						_log("the grenade, at the second asking (%d in this play)" % _nades)
						break
				if _gren_retry and held < 3.0:
					return
				_gren_retry = false

			if modern_on and not _volley2 and held > 1.5:
				_volley2 = true
				var more: = 0
				for th: Array in _throw_targets(live):
					if more >= _g_volley() or _nades >= _g_all():
						break
					if th[0].body.start_throw(th[1]):
						more += 1
						_nades += 1
						_last_nade_t = _now()
				if more > 0:



					since = now
					held = 0.0
					_log("a second volley: %d more (%d in this play)" % [more, _nades])
			if held > GRENADE_S or _enemy_near(obj, TAKEN_R) == 0:


				if _enemy_near(obj, TAKEN_R) > 0 and not _fought and play != Play.TRENCH:
					_fought = true
					_pre_fight = true
					_to(Phase.FIGHT)
				else:
					_begin_through(live)
		Phase.FIGHT:
			_run_fight(live, held)
		Phase.BACK:
			_run_back(live, held)
		Phase.THROUGH:
			_run_through(live, held)
		Phase.FOLLOW:
			_run_follow(live, held)
		Phase.CONSOLIDATE:
			if held > CONSOLIDATE_S or sq.in_contact() and _enemy_near(obj, 40.0) > 0 and held > 2.0:
				_finish(live)


const SCREEN_BUILD: = 4.0


var _lay_t: = -99.0

var _laying: = 0
var _met: = {}





func _beaten() -> bool:
	if _met.is_empty():
		return false
	for id in _met:
		var e = _met[id]
		if is_instance_valid(e) and not e.dead and not e.downed and not e.surrendered:
			return false
	return true








const THROUGH_FROM: = 32.0


func _beaten_near(live: Array) -> bool:
	return _beaten() and _nearest_gap(_assaulting(live)) <= THROUGH_FROM



static var lays: = 0
static var lifts: = 0



func going(m) -> bool:
	return phase != Phase.NONE and (moving.has(m) or _up.has(m))





var _fr_at: Array = []
var _fr_t: = -99.0


func _friends_at() -> Array:
	var now: = _now()
	if now - _fr_t < 1.0:
		return _fr_at
	_fr_t = now
	_fr_at = []
	var g = sq.game
	if g == null:
		return _fr_at
	for s in g.soldiers:
		if not is_instance_valid(s) or int(s.team) != int(sq.team) or s.dead:
			continue
		var b = s.brain
		if b == null or b.squad == sq:
			continue
		if Vector2(s.global_position.x - obj.x, s.global_position.z - obj.z).length() < 115.0:
			_fr_at.append(s.global_position)
	return _fr_at


func _lay_base(live: Array, now: float) -> void :
	if phase == Phase.CONSOLIDATE or phase == Phase.FOLLOW or _breaching and phase != Phase.CLOSE:
		return
	if now - _lay_t < (LAY_EVERY_NOW if modern_on else LAY_EVERY) or not SoldierBrain.DIRECT.on:
		return

	if modern_on and _far_hold:
		return
	_lay_t = now

	var targets: Array = []
	var lifted: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var p: Vector3 = k.pos
		var on_him: = false
		for m in live:
			if m.body.global_position.distance_to(p) < LIFT_R:
				on_him = true
				break
		if not on_him and modern_on:

			for q: Vector3 in _friends_at():
				if q.distance_to(p) < LIFT_R:
					on_him = true
					break
		if on_him:
			lifted += 1
			continue





		targets.append(Vector3(p.x, maxf(p.y, 0.0), p.z))
	if lifted > 0:
		lifts += lifted
		_say_as(_base_voice(live), &"ap_lift")


	targets = FIRE_TEAM.play_marks(self, sq, live, targets)
	if targets.is_empty():
		return

	if play == Play.BUNKER:
		var gun: = _their_gun()
		for tg: Vector3 in targets:
			if gun != Vector3.INF and Vector2(tg.x - gun.x, tg.z - gun.z).length() < 1.5:
				targets = [tg]
				break
	var probe: = SoldierBrain.DIRECT.Job.new()
	var i: = 0
	var laid: = 0
	for m in live:
		if moving.has(m) or _up.has(m) or m.has_order() or m.direct_job != null:
			continue
		var s = m.body
		if s == null or s.is_moving() or s.dry() or m.fire_saving() or s.reloading or s.throwing:
			continue





		if m.has_target() and m.target_visible():
			continue
		if m.state != SoldierBrain.State.IN_COVER and m.state != SoldierBrain.State.PEEK\
		and m.state != SoldierBrain.State.PRONE\
		and not (_post.has(m) and (m.state == SoldierBrain.State.ADVANCE or m.state == SoldierBrain.State.MANOEUVRE)):
			continue

		for j in targets.size():
			var at: Vector3 = targets[(i + j) % targets.size()]
			probe.at = at
			if not SoldierBrain.DIRECT._has_line(m, probe):
				continue
			if SoldierBrain.DIRECT.lay_fire([m], at, LAY_R, LAY_SECS) > 0:
				laid += 1
			break
		i += 1
	if laid > 0:
		lays += 1
		if not _said_fire:
			_said_fire = true
			_say_as(_base_voice(live), &"ap_fire", {}, 0.6)
	_laying = 0
	for m in live:
		if m.direct_job != null and m.direct_job.kind == SoldierBrain.DIRECT.Kind.SUPPRESS:
			_laying += 1












const SPREAD: = 4.0
const WAY_GAP: = 6.0





func _cover_spot(p: Vector3, r: float, taken: Array, max_d: = INF, strict: = false) -> Vector3:
	var g = sq.game
	var q: = _free(p)
	if g == null or g.cover == null:
		return Vector3.INF if strict else q
	var best: = Vector3.INF if strict else q
	var best_d: = r
	for cp: CoverPoint in g.cover.near(p, r, sq.team):
		if cp.upper or cp.position.y < -0.5 or not cp.is_valid():
			continue

		if max_d < INF and Vector2(cp.position.x - obj.x, cp.position.z - obj.z).length() > max_d:
			continue
		if cp.reserved_by != null and is_instance_valid(cp.reserved_by):
			continue
		var to_e: = obj - cp.position
		to_e.y = 0.0

		if to_e.length() < 1.0 or cp.normal.dot(to_e.normalized()) > -0.3:
			continue
		var d: = Vector2(cp.position.x - p.x, cp.position.z - p.z).length()
		if d >= best_d:
			continue
		var clash: = false
		for t: Vector3 in taken:
			if t.distance_to(cp.position) < (SPREAD if modern_on else 1.6):
				clash = true
				break
		if clash:
			continue
		best_d = d
		best = Vector3(cp.position.x, 0.0, cp.position.z)
	if best != Vector3.INF:
		taken.append(best)
	return best


func _log_plan(live: Array, word: String) -> void :
	if not (log_on or (said_on and _mine())):
		return
	var parts: = PackedStringArray()
	for e in [0, 1, 2, 3, 4]:
		var men: = _men_of(e, live)
		if not men.is_empty():
			var way: = ""
			if routes.has(e):
				for p: Vector3 in routes[e]:
					way += " " + _rel(p)
			parts.append("e%d x%d at %s%s" % [e, men.size(), _rel(_mid_of(men)), (" way" + way) if way != "" else ""])
	_log("%s %s (pick %s): %d m from them, %d of theirs known; %s" % [word, NAME[play], NAME[pick], 
		int(Vector2(from.x - obj.x, from.z - obj.z).length()), _enemy_up(), "; ".join(parts)], true)






func _reestimate(live: Array) -> void :
	var o: = _enemy_middle()
	if Vector2(o.x - obj.x, o.z - obj.z).length() < 6.0:



		var n2: = live.size()
		if not (trench_pick_on and modern_on and pick == Play.AUTO and n2 >= 4
				and play != Play.TRENCH and play != Play.BREACH and play != Play.BUNKER
				and (_enemy_house() != null or (_enemy_in_trench() and not _trench_line().is_empty()))):
			return
	var keep: = since
	var was: = play
	_route_cache.clear()
	obj = o
	var v: = from - obj
	v.y = 0.0
	if v.length() < 3.0:
		return
	away = v.normalized()
	elem.clear()
	routes.clear()
	dir_in.clear()
	lane.clear()
	groups.clear()
	play = _resolve(live)





	if modern_on and keep_play_on and pick == Play.AUTO and play != was and was != Play.AUTO\
	and play != Play.BREACH and play != Play.TRENCH and play != Play.BUNKER:
		play = was
	if not _plan(live):
		play = was
		_end(live, "noplan")
		return
	since = keep
	_note_aps()
	if play != was:
		_log_plan(live, "AGAIN, AS")


		_say_plan(live)

	if not (modern_on and _called > 0):
		_begin_up(live, modern_on and _not_won)












const BASE_R_WAS: = 70.0









static var BASE_R: float = 60.0 if UserArgs.args.has("--baser60") else BASE_R_WAS






func _base_r() -> float:
	if play == Play.TRENCH or play == Play.BUNKER or _enemy_in_trench() or _gun_dug():
		return maxf(BASE_R, BASE_R_WAS)
	return BASE_R

const HOLD_R: = 96.0
const UP_COVER: = 8.0
const UP_MAX: = 12.0
const FAR_UP_MAX: = 30.0
const FAR_R: = 104.0
var _up: = {}
var _up_t: = -99.0

















static var band_on: bool = UserArgs.args.has("--bandbase")
const BAND_SEEN: = 2.0
const BAND_REACH: = 1.5
const BAND_BACK: = 16.0


const BAND_PAST: = 4.0
var _post: = {}
var _band: = {}
static var band_places: = 0



var _fwd_base: = {}






static var long_stays_on: bool = not UserArgs.args.has("--oldlongline")
const LONG_SEES: = 1.0
static var long_stays: = 0





func _their_eyes() -> Array:
	var out: Array = []
	var seen: = {}
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or e.cls == null:
			continue
		seen[id] = true
		var p: Vector3 = k.pos
		if Vector2(p.x - obj.x, p.z - obj.z).length() <= 45.0:
			out.append([p, _sees(e)])
	for id in _met:
		var e = _met[id]
		if seen.has(id) or not is_instance_valid(e) or e.dead or e.downed or e.surrendered or e.cls == null:
			continue
		var p: Vector3 = e.global_position
		if Vector2(p.x - obj.x, p.z - obj.z).length() <= 45.0:
			out.append([p, _sees(e)])
	return out





func _sees(e) -> float:
	var k: float = SoldierBrain.TRENCH_REST.reach_k(e)
	if SoldierBrain.TRENCH_REST.reach_on and e.brain != null and e.brain.in_trench():
		k = maxf(k, SoldierBrain.TRENCH_REST.REACH)
	var see: float = e.cls.sight_range * k
	if e.brain != null:
		see *= maxf(e.brain.roof_k, 1.0)
	return see



func _reach_of(m) -> float:
	return maxf(Soldier.MUZZLE_RANGE, m.body.cls.sight_range + SoldierBrain.TRENCH_REST.ROUND_PAST)



func _unseen_near(q: Vector3, eyes: Array) -> float:
	var near: = INF
	for ey: Array in eyes:
		var at: Vector3 = ey[0]
		var d: = Vector2(q.x - at.x, q.z - at.z).length()
		if d <= float(ey[1]) + BAND_SEEN:
			return -1.0
		near = minf(near, d)
	return near




func _band_place(m, p: Vector3, eyes: Array) -> Vector3:
	var reach: = _reach_of(m) - BAND_REACH
	for i in int(BAND_BACK * 2.0) + 1:
		var q: = p + away * (float(i) * 0.5)
		var near: = _unseen_near(q, eyes)
		if near < 0.0:
			continue
		return q if near <= reach else Vector3.INF
	return Vector3.INF


func _begin_up(live: Array, all: = false) -> void :
	for m in _up.keys():
		spot.erase(m)
	_up.clear()

	var held: = {}
	for m in _post.keys():
		if spot.has(m):
			held[m] = spot[m]
			spot.erase(m)
	_post.clear()
	_band.clear()
	_fwd_base.clear()
	var eyes: Array = []
	var eyes_long: Array = []
	if modern_on and (band_on or long_stays_on) and not (all and _far_hold)\
	and (play == Play.TRENCH or play == Play.BUNKER or _enemy_in_trench() or _gun_dug()):
		eyes_long = _their_eyes()
		if band_on:
			eyes = eyes_long
		if not long_stays_on:
			eyes_long = []
	var taken: Array = []
	var across: = Vector3( - away.z, 0.0, away.x)
	var n_of: = {}
	for m in live:






		var e: = int(elem.get(m, 0))
		var goes_round: bool = routes.has(e)
		if (goes_round and not all) or m.has_order() or m.body == null:
			continue
		var q: Vector3 = m.body.global_position
		var v: = Vector3(q.x - obj.x, 0.0, q.z - obj.z)
		var d: = v.length()






		var holding: bool = modern_on and all and _far_hold
		var banded: = false
		if holding:
			if d >= HOLD_R - 4.0:
				continue
		else:

			if not eyes_long.is_empty():
				var near_l: = _unseen_near(q, eyes_long)
				if near_l >= 0.0 and m.body.cls.sight_range >= near_l + LONG_SEES and _reach_of(m) >= near_l + BAND_REACH:
					long_stays += 1
					continue
			if not eyes.is_empty():


				var near: = _unseen_near(q, eyes)
				if near >= 0.0 and near <= _reach_of(m) - BAND_REACH:
					if held.has(m):
						spot[m] = held[m]
						_post[m] = true
					continue
				banded = true

			if not banded and d <= _base_r() + 2.0 and not (all and _called > 0 and d < BACK_MIN):



				if _pushes() and not all and not goes_round and d > 4.0:
					var fwd: = Vector3(obj.x - q.x, 0.0, obj.z - q.z).normalized() * 2.0
					var c: = _cover_spot(Vector3(q.x + fwd.x, 0.0, q.z + fwd.z), UP_COVER, taken, d + 0.5, true)
					if c != Vector3.INF:
						spot[m] = c
						_up[m] = true
						_fwd_base[m] = true
					if log_on:
						_log("forward first: %s of the base %.0f m out, %s" % [SoldierClass.NAME[m.body.cls.kind], d, 
							("cover %.1f m from him, %.0f m out" % [Vector2(c.x - q.x, c.z - q.z).length(), 
							Vector2(c.x - obj.x, c.z - obj.z).length()]) if c != Vector3.INF else "no cover in front: his own"])
				continue
		if modern_on:
			var lat: = float(lane.get(m, 0.0))
			if goes_round:
				var way: Array = routes[e]
				var wing: = 1.0
				if not way.is_empty():
					wing = 1.0 if ((way[0] as Vector3) - obj).dot(across) >= 0.0 else -1.0
				var k: = int(n_of.get(e, 0))
				n_of[e] = k + 1
				lat = wing * (10.0 + SPREAD * float(k))
			var place: Vector3 = obj + away * (HOLD_R if holding else _base_r() - 3.0) + across * lat
			var bp: Vector3 = _band_place(m, place, eyes) if banded else Vector3.INF
			if bp != Vector3.INF:

				bp = _free(bp)
				taken.append(bp)
				var to: = Vector3(bp.x - q.x, 0.0, bp.z - q.z)
				spot[m] = bp + (to.normalized() * BAND_PAST if to.length() > 0.6 else Vector3.ZERO)
				_band[m] = true
				band_places += 1
			elif banded and d <= _base_r() + 2.0 and not (all and _called > 0 and d < BACK_MIN):

				continue
			else:
				spot[m] = _cover_spot(place, UP_COVER, taken)
		else:
			spot[m] = _cover_spot(obj + v / d * (_base_r() - 3.0), UP_COVER, taken)
		_up[m] = true
	_up_t = _now()
	if not _up.is_empty():
		if modern_on and all and _far_hold:
			_log("the line it holds on: %d men to %d m out, where their fire does not reach" % [_up.size(), int(HOLD_R)])
		elif not _band.is_empty():
			var far_see: = 0.0
			for ey: Array in eyes:
				far_see = maxf(far_see, float(ey[1]))
			_log("the base stands where they cannot see it: %d men to places past their %d m of sight and inside a round's %d (%d on the old line)" % [
				_band.size(), int(far_see), int(Soldier.MUZZLE_RANGE), _up.size() - _band.size()], true)
		else:
			_log("the base comes up to where its fire reaches: %d men to inside %d m" % [_up.size(), int(_base_r())])


func _run_up(live: Array, now: float) -> void :
	if _up.is_empty():
		return
	for m in _up.keys():


		var done: bool = not live.has(m) or not spot.has(m) or m.has_order()\
		or now - _up_t > (FAR_UP_MAX if (modern_on and _far_hold) else UP_MAX)
		if not done:
			var q: Vector3 = m.body.global_position
			var to: Vector3 = spot[m]
			var d: = Vector2(q.x - to.x, q.z - to.z).length()
			var down: bool = m.state == SoldierBrain.State.IN_COVER or m.state == SoldierBrain.State.PEEK\
			or m.state == SoldierBrain.State.PRONE
			done = d < 3.0 or (down and d < UP_COVER and now - _up_t > 2.0)

			if _band.has(m) and not done:
				done = d < BAND_PAST + 2.5 and not m.body.is_moving()
		if done:
			_up.erase(m)
			if (_band.has(m) or _fwd_base.has(m)) and live.has(m) and spot.has(m) and not m.has_order():
				_post[m] = true
			else:
				spot.erase(m)
	if _up.is_empty():

		if phase == Phase.SUPPRESS:
			since = now
		if log_on:
			var far_n: = 0
			for m in _men_of(0, live):
				var q: Vector3 = m.body.global_position
				if Vector2(q.x - obj.x, q.z - obj.z).length() > _base_r() + 6.0:
					far_n += 1
			_log("the base is up after %.1f s (%d of it still outside %d m)" % [now - _up_t, far_n, int(_base_r())])




func _fire_won(live: Array, held: float) -> bool:
	if play == Play.SUPPORT:
		return false
	if modern_on and _far_hold:
		return false
	if held < SUPPRESS_MIN * _tempo(live):
		return false


	if play == Play.BREACH and _met.is_empty() and _strength() == 0 and _ordered_house() != null:
		return held >= SUPPRESS_MIN

	if sq.awaiting_rescue() and held < CASUALTY_HOLD:
		return false
	if not (sq._base_established() or sq._base_down()) and held < SUPPRESS_MAX * 0.5:
		return false
	if _beaten():
		return true



	var odds: = float(_ours(live)) / float(maxi(_strength(), 1))


	var go: = _go_odds()
	if modern_on and _called > 0 and odds < go:
		return false

	if modern_on and _called >= 2 and _friends_n == 0:
		return false
	var need: = GO_PINNED if odds >= go else (GO_PINNED_EVEN if odds >= 1.0 else GO_PINNED_FEWER)
	if _fixed >= need:
		return true



	if modern_on and play == Play.TRENCH:
		return false



	return held >= SUPPRESS_MAX * _tempo(live) and odds >= go




func _tempo(live: Array) -> float:
	var odds: = float(_ours(live)) / float(maxi(_strength(), 1))
	return clampf(1.5 - odds * 0.25, 0.5, 1.0)










func _door_go(live: Array) -> bool:
	if _met.is_empty() and _strength() == 0:
		return true
	if _beaten():
		return true
	var odds: = float(_ours(live)) / float(maxi(_strength(), 1))
	var go: = _go_odds()
	var need: = GO_PINNED if odds >= go else (GO_PINNED_EVEN if odds >= 1.0 else GO_PINNED_FEWER)
	return _fixed >= need






func _push_off(live: Array, now: float) -> bool:
	if not _pushes() or play == Play.TRENCH or play == Play.SUPPORT or _called > 0 or _far_hold:
		return false

	if _coming_on():
		_say_as(_boss(), &"ap_coming")
		_end(live, "came on")
		return true
	if now - began < FWD_LOOK:
		return true

	_reestimate(live)
	if phase == Phase.NONE:
		return true
	if play == Play.TRENCH or play == Play.SUPPORT:
		return false
	_not_won = false
	_log("forward first: the team goes as the plan is made, %.1f s on (%d of the base still coming up, their heads %.2f down)" % [
		now - began, _up.size(), _fixed], true)
	_step_off(live)
	return true


func _step_off(live: Array) -> void :
	_elem_men = _assaulting(live)
	_elem_start = _elem_men.size()
	_end_leg = false
	if play != Play.RUSH:
		_say_as(_boss(), &"ap_go")
		_say_as(_lead_of(live), &"ap_moving", {}, 1.6)
	if play != Play.RUSH:
		_call_support(live)
	if play == Play.BUNKER:
		_rocket_the_gun(live)
	match play:
		Play.RUSH:
			_begin_grenade(live)
		Play.SMOKE:



			_smoke_due = true
			_begin_close(live)
		Play.LINE:
			_begin_close(live)
		_:






			_to(Phase.MOVE)
			var now: = _now()
			for e in _stagger:
				_start_at[e] = now + float(_stagger[e])


var _leg_n: = {}
var _leg_t: = {}
var _leg_max: = {}
var _start_at: = {}
var _stagger: = {}



func _leg_for(e: int, men: Array) -> void :
	var pts: Array = routes[e]
	if pts.is_empty() or men.is_empty():
		return
	var p: Vector3 = pts[0]
	var mid: = Vector3.ZERO
	for m in men:
		mid += m.body.global_position
	mid /= float(men.size())
	var leg: = p - mid
	leg.y = 0.0
	var ld: = leg.normalized() if leg.length() > 1.0 else (dir_in[e] as Vector3)
	var across: = Vector3( - ld.z, 0.0, ld.x)

	if pts.size() == 1:
		var di: Vector3 = dir_in[e]
		across = Vector3( - di.z, 0.0, di.x)
	var taken: Array = []
	var n: = 0
	if modern_on and pts.size() > 1:

		men = men.duplicate()
		men.sort_custom( func(x, y):
			return x.body.global_position.distance_squared_to(p) < y.body.global_position.distance_squared_to(p))
	for m in men:
		var l: float = float(lane.get(m, 0.0)) * (1.0 if pts.size() == 1 else 0.55)
		if pts.size() == 1 and play == Play.TRENCH and _trench_in:

			spot[m] = _dug_free(p - (dir_in[e] as Vector3) * (float(n) * 2.6), 6.0, taken)
		else:


			if pts.size() == 1:
				spot[m] = _cover_spot(p + across * l, 5.5, taken)
			elif modern_on:
				spot[m] = _free(p + across * (1.5 if n % 2 == 0 else -1.5) - ld * (float(n) * WAY_GAP))
			else:
				spot[m] = _free(p + across * l)
		moving[m] = true
		n += 1














const COR_SIGHT: = 60.0


const COR_STEP_WAS: = 14.0




static var cor_step: float = COR_STEP_WAS if UserArgs.args.has("--oldcorstep") else 10.0
const COR_THROW: = 16.0
const COR_MAX: = 4
const COR_SAME: = 5.0
const COR_TRIES: = 5
const COR_END: = 9.0

var _cor: = {}
static var corridors: = 0


func _corridor(e: int, men: Array, now: float, ap: Vector3) -> bool:
	if not _cor.has(e):
		_cor[e] = {"n": 0, "from": Vector3.INF, "off": false}
	var c: Dictionary = _cor[e]
	if bool(c.off) or now < float(_hold_until.get(e, 0.0)):
		return false
	var lead = null
	var ld: = INF
	var have: = 0
	for m in men:
		var q: Vector3 = m.body.global_position
		var d: = Vector2(q.x - ap.x, q.z - ap.z).length()
		if d < ld:
			ld = d
			lead = m
		if m.body.smokes > 0 and not m.body.is_leader:
			have += 1
	if lead == null:
		return false
	if have == 0 or int(c.n) >= COR_MAX or ld < COR_END:
		c.off = true
		return false
	var lp: Vector3 = lead.body.global_position
	var want: = false
	if int(c.n) == 0:


		var out: = COR_THROW + cor_step * float(mini(have, COR_MAX) - 1) + 3.0
		want = ld <= out and (_enemy_near(lp, COR_SIGHT) > 0 or ld <= DASH_AT)
	else:
		var f: Vector3 = c.from
		want = Vector2(lp.x - f.x, lp.z - f.z).length() >= cor_step
	if not want:
		return false
	var to_ap: = ap - lp
	to_ap.y = 0.0
	var aim: = lp + to_ap.normalized() * minf(to_ap.length(), COR_THROW)
	if _pop_smoke(men, now, _trench_end, true, aim, true):
		c.n = int(c.n) + 1
		c.from = lp
		c["miss"] = 0
		if int(c.n) == 1:
			corridors += 1
		_say_as(lead, &"ap_corridor" if int(c.n) == 1 else &"ap_corridor_next")
		_hold_until[e] = now + DASH_WAIT
		for m in men:
			moving.erase(m)
		_log("the corridor: canister %d, the lead man %d m from the assault position (%d of the element carry one)" % [
			int(c.n), int(ld), have - 1], true)
		return true



	c["miss"] = int(c.get("miss", 0)) + 1
	if int(c.miss) > COR_TRIES:
		c.off = true
		return false
	_hold_until[e] = now + 0.9
	for m in men:
		moving.erase(m)
	return true






const POP_EVERY: = 16.0
const DASH_WAIT: = 3.0



const DASH_AT: = 31.0
var _pop_t: = -99.0
var _dashed: = {}
var _hold_until: = {}
static var pops: = 0






static var smoke_aware_on: bool = not UserArgs.args.has("--oldsmokeaware")
const SMOKE_HOLDS: = 6.0






static var hidden_up_on: bool = UserArgs.args.has("--hiddenup")
const HIDDEN_FOR: = 2.0


func hidden_now(m) -> bool:
	if not hidden_up_on or sq == null or sq.game == null or m == null or m.body == null or phase == Phase.NONE:
		return false
	return SmokeCloud.line_cover_left(sq.game.smokes, m.body.global_position + Vector3.UP * 1.2, 
		obj + Vector3.UP * 1.2) >= HIDDEN_FOR


func _pop_smoke(men: Array, now: float, toward: = Vector3.INF, forced: = false, aim: = Vector3.INF, corridor: = false) -> bool:
	if men.is_empty() or ( not forced and now - _pop_t < (POP_EVERY_NOW if modern_on else POP_EVERY)):
		return false
	if modern_on and (sq.game == null or sq.game.smokes.size() >= SMOKE_CAP):
		return false
	var down: = 0
	for m in men:
		if m._mnv_pinned or m.body.suppression > 0.6:
			down += 1



	if not forced and (down == 0 or down * 2 < men.size()):
		return false
	if toward == Vector3.INF:
		toward = obj
	var best = null
	var best_d: = INF
	for m in men:
		var b = m.body
		if b.smokes <= 0 or b.throwing or b.is_leader or b.downed or b.dead:
			continue
		var d: float = Vector2(b.global_position.x - toward.x, b.global_position.z - toward.z).length()
		if d < best_d:
			best_d = d
			best = m
	if best == null:
		_pop_t = now
		return false
	var from3: Vector3 = best.body.global_position
	var dir: = toward - from3
	dir.y = 0.0
	var dist: = dir.length()
	if dist < 14.0:
		return false
	var reach: float = Grenade.max_range( - Soldier.THROW_RELEASE_H, SmokeGrenade.cap()) * 0.9
	var at: = from3 + dir.normalized() * minf(dist * 0.5, reach)

	if aim != Vector3.INF:
		var to_aim: = aim - from3
		to_aim.y = 0.0
		at = from3 + to_aim.normalized() * minf(to_aim.length(), reach)


	at.y = maxf(toward.y, 0.0)



	if modern_on and aim == Vector3.INF and not _smoke_spares_base(at):
		_pop_t = now
		return false
	if modern_on and not forced:
		if _way_pops >= WAY_POPS:
			return false
		_way_pops += 1



	if modern_on and corridor:
		for c in sq.game.smokes:
			if is_instance_valid(c) and c.live and Vector2(c.seat.x - at.x, c.seat.z - at.z).length() < COR_SAME\
			and ( not smoke_aware_on or c.cover_left() >= SMOKE_HOLDS):
				return false
	elif modern_on and (SmokeCloud.line_cover_left(sq.game.smokes, from3 + Vector3.UP * 1.2, toward + Vector3.UP * 1.2) >= SMOKE_HOLDS
			if smoke_aware_on else sq.game.smoke_blocks(from3 + Vector3.UP * 1.2, toward + Vector3.UP * 1.2)):
		_pop_t = now
		return false
	if best.body.start_throw(at, null, true):
		_pop_t = now
		pops += 1
		if not corridor:
			_say_as(best, &"ap_smoke")
		_log("smoke out from the element%s (%d of %d down)" % [(" for its corridor" if corridor else " for its dash") if forced else " under fire", down, men.size()], true)
		return true
	return false




const STRAGGLE: = 22.0


func _with_lead(men: Array, p: Vector3) -> Array:
	var lead = null
	var best: = INF
	for m in men:
		var q: Vector3 = m.body.global_position
		var d: = Vector2(q.x - p.x, q.z - p.z).length()
		if d < best:
			best = d
			lead = m
	var out: Array = []
	if lead == null:
		return out
	var lp: Vector3 = lead.body.global_position
	for m in men:
		var q: Vector3 = m.body.global_position
		if Vector2(q.x - lp.x, q.z - lp.z).length() <= STRAGGLE:
			out.append(m)
	return out




func _men_line(men: Array) -> String:
	var parts: = PackedStringArray()
	for m in men:
		parts.append("%s %s s%.2f%s%s %s" % [String(SoldierClass.NAME[int(m.body.cls.kind)]).left(3), m.state_name(), 
			m.body.suppression, " P" if m.body.is_prone() else "", " pin" if m._mnv_pinned else "", 
			_rel(m.body.global_position)])
	return "; ".join(parts)



func _lead_dist(men: Array, p: Vector3) -> float:
	var best: = INF
	for m in men:
		var q: Vector3 = m.body.global_position
		best = minf(best, Vector2(q.x - p.x, q.z - p.z).length())
	return best



func _lead_near(men: Array, p: Vector3, r: float) -> bool:
	for m in men:
		var q: Vector3 = m.body.global_position
		if Vector2(q.x - p.x, q.z - p.z).length() < r:
			return true
	return false


func _free(p: Vector3) -> Vector3:
	var g = sq.game
	if g == null or g.map == null:
		return p
	var f: Vector2i = g.map.nearest_free(p)
	var w: Vector3 = g.map.fine_to_world(f.x, f.y)
	return Vector3(w.x, 0.0, w.z)



func _there(men: Array, tol: float) -> bool:
	var n: = 0
	var there: = 0
	for m in men:
		if not spot.has(m) or m.has_order():
			continue
		n += 1
		var p: Vector3 = spot[m]
		var q: Vector3 = m.body.global_position
		var d: = Vector2(p.x - q.x, p.z - q.z).length()
		var settled: bool = m.state == SoldierBrain.State.IN_COVER\
		or m.state == SoldierBrain.State.PEEK or m.state == SoldierBrain.State.PRONE
		if d < tol or (settled and d < tol * 2.3):
			there += 1
	return n == 0 or there >= maxi(1, int(ceil(float(n) * 0.6)))






func _run_move(live: Array, _held: float) -> void :
	var now: = _now()
	var any: = false
	var left: = false



	if modern_on:
		var last_leg: = true
		for e in routes:
			if (routes[e] as Array).size() > 1:
				last_leg = false
		sq.bounding = last_leg
		sq.bound_bare = last_leg

	if _beaten_near(live) and play != Play.BREACH and play != Play.TRENCH:
		_begin_through(live)
		return


	if play != Play.BREACH and play != Play.TRENCH\
	and int(_held / 2.4) != int((_held - Squad.PLAN_INTERVAL) / 2.4):
		var o: = _enemy_middle()
		if Vector2(o.x - obj.x, o.z - obj.z).length() > MOVED_M:
			_say_as(_boss(), &"ap_moved")
			_end(live, "moved")
			return
	if log_on and int(_held / 6.0) != int((_held - Squad.PLAN_INTERVAL) / 6.0):
		_log("on the way: %s" % _men_line(_assaulting(live)))
	var end_leg: = false
	for e in routes.keys():
		var men: = _men_of(int(e), live)
		if men.is_empty():
			routes.erase(e)
			continue
		any = true
		var pts: Array = routes[e]

		if pts.size() <= 1 and (play == Play.TRENCH or play == Play.BUNKER):
			end_leg = true
		if pts.is_empty():
			continue
		left = true
		if now < float(_start_at.get(e, 0.0)):
			continue
		_pop_smoke(men, now)



		if play == Play.TRENCH and pts.size() == 1 and modern_on and smoke_on and SoldierClass.kit_on:

			if _corridor(int(e), men, now, pts[0]):
				continue
		elif play == Play.TRENCH and pts.size() == 1 and not _dashed.has(e)\
		and _lead_dist(men, _trench_end) < DASH_AT:
			_dashed[e] = true


			if _pop_smoke(men, now, _trench_end, true, pts[0]):
				_hold_until[e] = now + DASH_WAIT
				for m in men:
					moving.erase(m)
				continue
		if now < float(_hold_until.get(e, 0.0)):
			continue
		if _hold_until.has(e):

			_hold_until.erase(e)
			_leg_n.erase(e)
		if int(_leg_n.get(e, -1)) != pts.size():
			_leg_for(int(e), men)
			_leg_n[e] = pts.size()
			_leg_t[e] = now



			_leg_max[e] = maxf(MOVE_LEG_MAX, _lead_dist(men, pts[0]) / 3.2 + 6.0) if modern_on else MOVE_LEG_MAX
			_log("e%d leg to %s from %s (%d left)" % [int(e), _rel(pts[0]), _rel(_mid_of(men)), pts.size()])
			continue
		var done: bool = _there(men, 7.0) if pts.size() == 1 else _lead_near(men, pts[0], LEG_TURN)
		if done or now - float(_leg_t.get(e, now)) > float(_leg_max.get(e, MOVE_LEG_MAX)):
			if log_on:
				_log("e%d leg %s after %.1f s at %s: %s" % [int(e), "done" if done else "TIMED OUT", 
					now - float(_leg_t.get(e, now)), _rel(_mid_of(men)), _men_line(men)])



			if not done or pts.size() == 1:
				var keep: = _with_lead(men, pts[0])
				for m in men:
					if not keep.has(m):
						elem[m] = 0
						moving.erase(m)
						spot.erase(m)
						for g: Array in groups:
							g.erase(m)
				men = keep
				if men.size() < 2:
					for m in men:
						elem[m] = 0
						moving.erase(m)
						spot.erase(m)
					routes.erase(e)
					_log("e%d could not get round: back to the base" % int(e), true)
					continue
			if pts.size() > 1:

				if _passed_e != -1 and _passed_e != int(e):
					_passed_two = true
				_passed_e = int(e)
				_passed = pts[0]
				_passed_by[int(e)] = pts[0]
			pts.remove_at(0)
			if pts.is_empty():
				for m in men:
					moving.erase(m)
	_end_leg = end_leg
	if not any or routes.is_empty():
		if modern_on and not any and live.size() >= 2:
			_call_off(live, "the element is gone")
		else:
			_end(live, "spent" if not any else "held")
		return
	if not left:



		if play == Play.BREACH and _door != null and _pushes() and not _door_go(live):
			var st0: = _strength()
			if _ap_hold < 0.0:
				_ap_hold = now
				_ap_strength = st0
				_log("at the door's assault position, the fire not won yet (%d of ours, %d of theirs known up, their heads %.2f down): it holds and fires" % [
					live.size(), _enemy_up(), _fixed], true)
			else:
				if st0 < _ap_strength:
					_ap_hold = now
				_ap_strength = st0
				if now - _ap_hold > AP_HOLD_MAX:
					_call_off(live, "the numbers are not there")
		elif play == Play.BREACH and _door != null:
			_begin_breach(live)
		elif modern_on and play != Play.TRENCH and not _may_close(live):



			var st: = _strength()
			if _ap_hold < 0.0:
				_ap_hold = now
				_ap_strength = st
				_log("no go at the assault position: %d of ours, %d of theirs known up, their heads %.2f down; it holds there and fires" % [
					live.size(), _enemy_up(), _fixed], true)
				_say_as(_lead_of(live), &"ap_nogo", {"N": str(_strength())})
			else:



				if st < _ap_strength:
					_ap_hold = now
				_ap_strength = st
				if now - _ap_hold > AP_HOLD_MAX:
					_call_off(live, "the numbers are not there")
		else:
			_begin_close(live)



func _begin_close(live: Array) -> void :
	_to(Phase.CLOSE)
	moving.clear()
	_ap_hold = -1.0
	_close_known = _strength()
	_close_best = _nearest_gap(_assaulting(live))
	_close_best_t = _now()
	_hopping = false
	_hop_end = _now() - HOP_FIRE
	turn = 0

	var any: = false
	for g: Array in groups:
		if not g.is_empty():
			any = true
	if not any:
		groups = [_assaulting(live)]







	if modern_on and smoke_on and play != Play.SMOKE and play != Play.RUSH and play != Play.TRENCH and _fixed < SMOKE_HEADS\
	and _enemy_up() > 0 and _nearest_gap(_assaulting(live)) > ASSAULT_R + 8.0\
	and _pop_smoke(_assaulting(live), _now(), obj, true):
		_hop_end = _now() - HOP_FIRE + 3.0
		_say_as(_boss(), &"ap_smoke_wait", {}, 0.9)
	if _nearest_gap(_assaulting(live)) <= ASSAULT_R + 1.0\
	or (play == Play.TRENCH and not _throw_targets(live).is_empty()):
		_begin_grenade(live)






func _begin_breach(live: Array) -> void :
	_to(Phase.CLOSE)
	moving.clear()
	_breaching = true
	sq.bounding = false
	sq.breach = Squad.Breach.NONE
	sq.breach_at = _door.stack_point()
	sq.breach_into = _door.inside_point()


func _run_breach(live: Array, held: float) -> void :
	var go: = _assaulting(live)
	if go.is_empty():
		_end(live, "spent")
		return



	var drilling: bool = sq.breach_at != Vector3.INF and sq._do_breach(go) if clear_kept else sq._do_breach(go)
	if drilling and (held < BREACH_MAX or (clear_kept and sq.block_clear != null)):
		return

	_breaching = false
	sq._hand_back_pushed(live)
	var base: = _men_of(0, live)
	if base.is_empty():
		_to(Phase.CONSOLIDATE)
		return
	_to(Phase.FOLLOW)
	var sp: Vector3 = _door.stack_point()
	var nrm: Vector3 = _door.normal
	nrm.y = 0.0
	nrm = nrm.normalized()
	var across: = Vector3( - nrm.z, 0.0, nrm.x)
	for m in base:
		spot[m] = _free(sp + nrm * 2.5 + across * float(lane.get(m, 0.0)) * 0.6)
		moving[m] = true


const BREACH_MAX: = 75.0

static var clear_kept: bool = not UserArgs.args.has("--oldbreachmax")



func _assaulting(live: Array) -> Array:
	var out: Array = []
	for m in live:
		if int(elem.get(m, 0)) != 0:
			out.append(m)
	return out



func _nearest_gap(men: Array) -> float:
	var best: = INF
	for m in men:
		var q: Vector3 = m.body.global_position
		best = minf(best, Vector2(q.x - obj.x, q.z - obj.z).length())
	return best


func _run_close(live: Array, held: float) -> void :
	var now: = _now()
	sq.bounding = true
	sq.bound_bare = true


	if _beaten_near(live):
		_begin_through(live)
		return





	if modern_on:
		var gap_now: = _nearest_gap(_assaulting(live))
		if gap_now < _close_best - 6.0:
			_close_best = gap_now
			_close_best_t = now
		elif now - _close_best_t > CLOSE_STALL:
			_call_off(live, "the rushes are not getting forward")
			return
	if held > 1.0 and _nades < _g_all() and not _throw_targets(live).is_empty():
		_begin_grenade(live)
		return
	if _hopping:
		var g: Array = groups[turn] if turn < groups.size() else []
		if g.is_empty() or _there(g, 4.5) or now - _hop_t > HOP_MAX_S:
			_hopping = false
			_hop_end = now
			moving.clear()
			turn = (turn + 1) % maxi(groups.size(), 1)
			if _nearest_gap(_assaulting(live)) <= ASSAULT_R + 1.5:
				_begin_grenade(live)
		return
	if _smoke_due and _try_screen(live):
		return

	var screened: bool = play == Play.SMOKE and not _smoke_due and now < _screened_until


	var waited: = now - _hop_end
	if waited < (0.6 if screened else HOP_FIRE * _tempo(live)):
		return
	if not screened and _fixed < GO_PINNED * 0.7 and waited < HOP_FIRE * 2.5 and _enemy_up() > 0:
		return

	for i in groups.size():
		var g: Array = groups[turn]
		if not _free_men(g).is_empty():
			break
		turn = (turn + 1) % groups.size()
	var go: Array = _free_men(groups[turn] if turn < groups.size() else [])
	if screened:
		go = _free_men(_assaulting(live))
	if go.is_empty():
		if held > 20.0:
			_begin_grenade(live)
		return
	_hopping = true
	_hop_t = now
	moving.clear()
	_log("rush: group %d (%d men) from %s, waited %.1f s, heads %.2f" % [turn, go.size(), _rel(_mid_of(go)), waited, 
		_fixed])
	_say_as(go[0] if not go.is_empty() else null, &"ap_rush")
	var taken: Array = []
	for m in go:
		var e: = int(elem.get(m, 1))
		var d: Vector3 = dir_in.get(e, - away)
		var across: = Vector3( - d.z, 0.0, d.x)
		var q: Vector3 = m.body.global_position

		var along: = (q - obj).dot(d)
		var gap: = - along
		var step: = minf(HOP * (1.7 if screened else 1.0), maxf(gap - ASSAULT_R + 2.0, 0.0))


		var to: = obj + d * (along + step) + across * float(lane.get(m, 0.0))
		var back: = 0.0
		while back < step and _nearest_enemy(to - d * back) < THROW_R:
			back += 2.0
		step -= back
		if step < 2.0:
			continue
		spot[m] = _cover_spot(obj + d * (along + step) + across * float(lane.get(m, 0.0)), 4.5, taken)
		moving[m] = true
	if moving.is_empty():
		_hopping = false
		_stuck += 1

		if _stuck >= maxi(groups.size(), 1):
			_begin_grenade(live)
		else:
			turn = (turn + 1) % maxi(groups.size(), 1)
	else:
		_stuck = 0


var _stuck: = 0






const SMOKE_AT: = 44.0
const SMOKE_LASTS: = 20.0
var _smoke_due: = false
var _screened_until: = -99.0


func _try_screen(live: Array) -> bool:
	var men: = _free_men(_assaulting(live))
	if men.is_empty() or _nearest_gap(men) > SMOKE_AT:
		return false
	_smoke_due = false
	men.sort_custom( func(a, b):
		return a.body.global_position.distance_squared_to(obj) < b.body.global_position.distance_squared_to(obj))
	var reach: float = Grenade.max_range( - Soldier.THROW_RELEASE_H, SmokeGrenade.cap()) * 0.92
	var n: = 0
	for m in men:
		var b = m.body
		if n >= (SCREEN_N if (modern_on and smoke_on) else Squad.SCREEN_MAX) or b.smokes <= 0 or b.throwing or b.is_leader:
			continue
		var from3: Vector3 = b.global_position
		var dir: = obj - from3
		dir.y = 0.0
		var dist: = dir.length()
		if dist < 16.0:
			continue
		var at: = from3 + dir.normalized() * minf(dist * 0.6, reach)
		at.y = obj.y
		if b.start_throw(at, null, true):
			n += 1
	_log("the screen: %d canisters out, the nearest man %d m from them" % [n, int(_nearest_gap(men))], true)
	if n == 0:
		return false
	_to(Phase.SCREEN)
	moving.clear()
	_hopping = false
	_screened_until = _now() + SCREEN_BUILD + SMOKE_LASTS
	return true



func _nearest_enemy(p: Vector3) -> float:
	var best: = INF
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var q: Vector3 = k.pos
		best = minf(best, Vector2(q.x - p.x, q.z - p.z).length())
	return best





func bump_reach() -> float:
	if (phase == Phase.CLOSE or phase == Phase.THROUGH or phase == Phase.BACK) and not _breaching and not _rolling:
		return BUMP_IN
	if endfight_on and modern_on and phase == Phase.MOVE and _end_leg:
		return BUMP_END
	return SoldierBrain.BUMP_R












static var endfight_on: bool = not UserArgs.args.has("--oldendbump")
const BUMP_END: = 34.0
var _end_leg: = false


func _free_men(g: Array) -> Array:
	var out: Array = []
	for m in g:
		if is_instance_valid(m) and m.body != null and not m.body.dead and not m.body.downed\
		and not m.has_order() and not sq.rescuer.values().has(m) and not sq.escort.has(m):
			out.append(m)
	return out













static var smoke_on: bool = not UserArgs.args.has("--noassaultsmoke")
const POP_EVERY_NOW: = 12.0

const WAY_POPS: = 2
var _way_pops: = 0

const SMOKE_OFF_LINE: = 9.0
const SMOKE_HEADS: = 0.5
const SMOKE_CAP: = 14
const SCREEN_N: = 5
var _volley2: = false


func _smoke_spares_base(at: Vector3) -> bool:
	for m in _men_of(0, sq.alive()):
		if m.body == null:
			continue
		var a: Vector3 = m.body.global_position
		var ab: = Vector2(obj.x - a.x, obj.z - a.z)
		var ap: = Vector2(at.x - a.x, at.z - a.z)
		var t: = clampf(ap.dot(ab) / maxf(ab.length_squared(), 0.01), 0.0, 1.0)
		if (ap - ab * t).length() < SMOKE_OFF_LINE:
			return false
	return true




const NADE_CLEAR: = 3.9
var _last_nade_t: = -99.0


func _nades_landed() -> bool:
	return not modern_on or _now() - _last_nade_t > NADE_CLEAR


func _g_volley() -> int:
	return 4 if modern_on else GRENADE_MAX


func _g_all() -> int:
	return 14 if modern_on else GRENADE_ALL


func _g_trench() -> int:
	return 16 if modern_on else TRENCH_NADES





var _quiet_begin: = false
var _friends_said: = false
var _said_fire: = false
var _gun_seen: = false


func _boss():
	if sq.leader != null and is_instance_valid(sq.leader) and sq.leader.body != null and not sq.leader.body.dead\
	and not sq.leader.body.downed:
		return sq.leader
	var men: Array = sq.alive()
	return men[0] if not men.is_empty() else null


func _lead_of(live: Array):
	var men: = _assaulting(live)
	var best = null
	var best_d: = INF
	for m in men:
		if m == sq.leader or m.body == null:
			continue
		var d: float = m.body.global_position.distance_squared_to(obj)
		if d < best_d:
			best_d = d
			best = m
	if best != null:
		return best
	return men[0] if not men.is_empty() else null


func _base_voice(live: Array):
	for m in _men_of(0, live):
		if m != sq.leader:
			return m
	return null


func _say_plan(live: Array) -> void :
	var bank: StringName = &"ap_plan_assault"
	var fill: = {}
	match play:
		Play.FLANK_L, Play.FLANK_R:
			fill["SIDE"] = "LEFT" if play == Play.FLANK_L else "RIGHT"
		Play.PINCER:
			bank = &"ap_plan_pincer"
		Play.LINE:
			bank = &"ap_plan_line"
		Play.SMOKE:
			bank = &"ap_plan_smoke"
		Play.TRENCH:
			bank = &"ap_plan_trench"
		Play.BREACH:
			bank = &"ap_plan_house"
		Play.BUNKER:
			bank = &"ap_plan_bunker"
		Play.CREEP:
			bank = &"ap_plan_creep"
		Play.RUSH:
			bank = &"ap_plan_rush"
		Play.SUPPORT:
			bank = &"ap_plan_support"
	_say_as(_boss(), bank, fill, 0.2)
	_say_as(_base_voice(live) if play == Play.SUPPORT else _lead_of(live), &"ap_ack", {}, 2.6)



func _say_phase(p: int) -> void :
	if not modern_on or sq == null:
		return
	var live: Array = sq.alive()
	match p:
		Phase.CLOSE:
			if play != Play.LINE and play != Play.SMOKE:
				_say_as(_lead_of(live), &"ap_set")
		Phase.GRENADE:
			_say_as(_lead_of(live), &"ap_edge" if play == Play.TRENCH else &"ap_frags")
		Phase.FIGHT:
			if _pre_fight:
				_say_as(_lead_of(live), &"ap_fight")
		Phase.THROUGH:
			if _rolling:
				_say_as(_lead_of(live), &"ap_in", {}, 0.3)
			else:
				_say_as(_lead_of(live), &"ap_through")
				_say_as(_base_voice(live), &"ap_lift", {}, 1.4)
		Phase.CONSOLIDATE:
			_say_as(_boss(), &"ap_taken", {}, 0.3)
			var other = _base_voice(live)
			_say_as(other if other != null else _lead_of(live), &"ap_taken_ack", {}, 2.8)
		Phase.BACK:
			_say_as(_boss(), &"ap_back")
			_say_as(_lead_of(live), &"ap_back_ack", {}, 1.6)



func _say_as(who, bank: StringName, fill: = {}, after: = 0.0) -> void :
	if not modern_on or who == null or sq.game == null:
		return
	var talk = sq.game.get("squad_talk")
	if talk != null and talk.has_method("assault_line"):
		talk.assault_line(who.body if who is SoldierBrain else who, bank, fill, after)


func _throw_targets(live: Array) -> Array:
	var out: Array = []

	var men: Array = live if modern_on else _assaulting(live)
	var used: = {}
	var places: Array = []
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		places.append(k.pos)
	if modern_on:





		for id in _ever:
			if sq.known.has(id):
				continue
			var e2 = _ever[id]
			if not is_instance_valid(e2) or e2.dead or e2.downed or e2.surrendered:
				continue
			places.append(_ever_at[id])
		if play == Play.TRENCH and dir_in.has(1):
			var along: Vector3 = dir_in[1]
			for far: float in [BAY * 0.9, BAY * 1.7]:
				places.append(_trench_end + along * far)
		places = places + places
	for t: Vector3 in places:
		var safe: = true
		for m in live:
			if m.body.global_position.distance_to(t) < GRENADE_SAFE:
				safe = false
				break
		if not safe:
			continue
		var best = null
		var best_d: = INF
		for m in men:
			if used.has(m) or m.body.nades_all() <= 0 or m.body.throwing or m.has_order()\
			or m.body.downed or m.body.dead:
				continue
			var d: float = m.body.global_position.distance_squared_to(t)
			if d < best_d and m.body.can_throw_to(t):
				best_d = d
				best = m
		if best != null:
			used[best] = true
			out.append([best, t])
	return out



func _begin_grenade(live: Array) -> void :
	_to(Phase.GRENADE)
	_volley2 = false
	moving.clear()
	_hopping = false
	sq.bounding = false
	sq.bound_bare = false
	var threw: = 0
	var throws: = _throw_targets(live)
	for th: Array in throws:
		if threw >= _g_volley() or _nades >= _g_all():
			break
		if th[0].body.start_throw(th[1]):
			threw += 1
			_nades += 1
			_last_nade_t = _now()
	_log("grenades: %d thrown of %d that could be (%d in this play)" % [threw, throws.size(), _nades], true)
	if threw > 0:
		_say_as(throws[0][0], &"ap_frag", {}, 0.5)



	_gren_retry = modern_on and threw == 0 and not throws.is_empty()
	if _gren_retry:
		return
	if threw == 0:





		if _enemy_near(obj, TAKEN_R) > 0 and not _fought and play != Play.TRENCH and play != Play.RUSH:
			_fought = true
			_pre_fight = true
			_to(Phase.FIGHT)
		else:
			_begin_through(live)



func _begin_through(live: Array) -> void :
	_pre_fight = false
	if play == Play.TRENCH:
		_begin_roll(live)
		return
	_to(Phase.THROUGH)
	moving.clear()


	sq.bounding = modern_on
	sq.bound_bare = modern_on
	_call_assault()
	for m in _assaulting(live):
		var e: = int(elem.get(m, 1))
		var d: Vector3 = dir_in.get(e, - away)
		var across: = Vector3( - d.z, 0.0, d.x)
		spot[m] = _free(obj + d * LOA_D + across * float(lane.get(m, 0.0)))
		moving[m] = true





func _call_assault() -> void :
	if sq.leader != null and is_instance_valid(sq.leader):
		sq.tell(sq.leader, SoldierPose.Sign.RALLY)
	var talk = sq.game.get("squad_talk") if sq.game != null else null
	if talk != null:
		talk.plan(sq, Squad.Plan.FLANK, Squad.Plan.ASSAULT)





func _begin_roll(live: Array) -> void :
	_rolling = true
	_to(Phase.THROUGH)
	moving.clear()
	_hopping = false
	_hop_end = _now() - HOP_FIRE
	_quiet_t = -1.0
	turn = 0
	sq.garrison = true
	sq.bounding = true
	sq.bound_bare = false
	_call_assault()



func _along_trench(p: Vector3) -> float:
	return (p - _trench_end).dot(dir_in.get(1, - away))


func _run_roll(live: Array, held: float) -> void :
	var now: = _now()
	var men: = _assaulting(live)
	if men.is_empty():



		if modern_on and live.size() >= 2:
			_call_off(live, "the element is gone")
		else:
			_end(live, "spent")
		return
	sq.garrison = true
	sq.bounding = true
	var d: Vector3 = dir_in.get(1, - away)
	var front: = - INF
	for m in men:
		front = maxf(front, _along_trench(m.body.global_position))

	var theirs: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var a: = _along_trench(k.pos)
		if a > -6.0 and a < _trench_len + 6.0 and absf((k.pos - _trench_end).dot(Vector3( - d.z, 0.0, d.x))) < 12.0:
			theirs += 1
	if theirs == 0:
		if _quiet_t < 0.0:
			_quiet_t = now
	else:
		_quiet_t = -1.0
	var quiet: bool = _quiet_t >= 0.0 and now - _quiet_t > 5.0 and front > _trench_len * 0.35
	if front >= _trench_len - 5.0 or quiet or held > ROLL_MAX:
		_rolling = false
		_hopping = false
		moving.clear()
		sq.bounding = false
		var base: = _men_of(0, live)
		if base.is_empty():
			_to(Phase.CONSOLIDATE)
			return


		_to(Phase.FOLLOW)
		for m in base:
			var q: Vector3 = m.body.global_position
			var a: = clampf(_along_trench(q), 3.0, _trench_len - 3.0)
			spot[m] = _dug_near(_trench_end + d * a, 9.0)
			moving[m] = true
		return
	if _hopping:
		var g: Array = groups[turn] if turn < groups.size() else []
		if g.is_empty() or _there(g, 3.5) or now - _hop_t > HOP_MAX_S:
			_hopping = false
			_hop_end = now
			_say_as(g[0] if not g.is_empty() else null, &"ap_bay")
			moving.clear()
			turn = (turn + 1) % maxi(groups.size(), 1)
		return
	if now - _hop_end < HOP_FIRE:
		return

	if _nades < _g_trench():
		for id in sq.known:
			var k: Dictionary = sq.known[id]
			var e = k.enemy
			if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
				continue
			var a: = _along_trench(k.pos)
			if a < front + 5.0 or a > front + 22.0:
				continue
			var safe: = true
			for m in live:
				if m.body.global_position.distance_to(k.pos) < GRENADE_SAFE - 4.0:
					safe = false
					break
			if not safe:
				continue
			for m in men:
				if m.body.nades_all() > 0 and not m.body.throwing and not m.has_order()\
				and m.body.can_throw_to(k.pos) and m.body.start_throw(k.pos):
					_nades += 1
					_last_nade_t = _now()
					_hop_end = now + 1.2
					return
	for i in groups.size():
		if not _free_men(groups[turn]).is_empty():
			break
		turn = (turn + 1) % groups.size()
	var go: Array = _free_men(groups[turn] if turn < groups.size() else [])
	if go.is_empty():
		return



	if modern_on and _nades < _g_trench() and _bay_t != turn * 1000 + int(maxf(front, 0.0) / BAY):
		_bay_t = turn * 1000 + int(maxf(front, 0.0) / BAY)
		var ahead: Vector3 = _dug_near(_trench_end + d * minf(maxf(front, 0.0) + BAY + 2.0, _trench_len - 1.0), 6.0)
		var clear: = true
		for m in live:
			if m.body.global_position.distance_to(ahead) < GRENADE_SAFE - 3.0:
				clear = false
				break
		if clear:
			for m in go:
				if m.body.nades_all() > 0 and not m.body.throwing and m.body.can_throw_to(ahead)\
				and m.body.start_throw(ahead):
					_nades += 1
					_last_nade_t = _now()
					_hop_end = now + 1.6
					_log("a grenade round the next bend (%d in this play)" % _nades)
					_say_as(m, &"ap_bend")
					return
	_hopping = true
	_hop_t = now
	moving.clear()
	var k2: = 0
	for m in go:

		var a: = clampf(maxf(front, 0.0) + BAY - float(k2) * 3.0, 2.0, _trench_len - 2.0)
		spot[m] = _dug_near(_trench_end + d * a, 6.0)
		moving[m] = true
		k2 += 1


func _run_through(live: Array, held: float) -> void :
	if _rolling:
		_run_roll(live, held)
		return
	var men: = _assaulting(live)
	if men.is_empty():



		if modern_on and live.size() >= 2:
			_call_off(live, "the element is gone")
		else:
			_end(live, "spent")
		return
	if _there(men, 5.0) or held > THROUGH_MAX:


		if _enemy_near(obj, TAKEN_R) > 0:
			_to(Phase.FIGHT)
			moving.clear()
			return

		var base: = _men_of(0, live)
		if base.is_empty():
			_to(Phase.CONSOLIDATE)
			return
		_to(Phase.FOLLOW)


		for m in base:
			var d: Vector3 = dir_in.get(0, - away)
			var across: = Vector3( - d.z, 0.0, d.x)
			spot[m] = _free(obj + d * (LOA_D * 0.55) + across * float(lane.get(m, 0.0)))
			moving[m] = true













const BACK_MIN: = 55.0
const BACK_MAX: = 24.0
var _elem_start: = 0

var _passed: = Vector3.INF
var _passed_e: = -1
var _passed_two: = false


var _elem_men: Array = []
var _bay_t: = -1











const AP_HOLD_MAX: = 30.0

const CLOSE_STALL: = 28.0
var _close_best: = INF
var _close_best_t: = 0.0
var _ap_hold: = -1.0
var _ap_strength: = 0
var _close_known: = 0

var _passed_by: = {}















const STRENGTH_R: = 45.0
var _ever: = {}
var _ever_at: = {}

var _called: = 0


func _note_known() -> void :
	if not modern_on or pick == Play.DEFAULT:
		return
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		_ever[id] = k.enemy
		_ever_at[id] = k.pos


func _ever_near(p: Vector3, r: float) -> int:
	var n: = 0
	var gone: Array = []
	for id in _ever:
		var e = _ever[id]
		if not is_instance_valid(e) or e.dead:
			gone.append(id)
			continue
		if e.downed or e.surrendered:
			continue
		var q: Vector3 = _ever_at[id]
		if Vector2(q.x - p.x, q.z - p.z).length() <= r:
			n += 1
	for id in gone:
		_ever.erase(id)
		_ever_at.erase(id)
	return n


func _strength() -> int:
	return _strength_at(obj)


func _strength_at(p: Vector3) -> int:
	if not modern_on:
		return _enemy_up()
	return maxi(_enemy_up(), _ever_near(p, STRENGTH_R))


func _may_close(live: Array) -> bool:
	if _beaten():
		return true
	var odds: = float(_ours(live)) / float(maxi(_strength(), 1))
	if odds >= _go_odds():
		return true
	return _fixed >= (GO_PINNED_EVEN if odds >= 1.0 else GO_PINNED_FEWER)


func _elem_up() -> int:
	var n: = 0
	for m in _elem_men:
		if is_instance_valid(m) and m.body != null and not m.body.dead and not m.body.downed:
			n += 1
	return n


func _may_go_in(live: Array) -> bool:





	var up: = _enemy_near(obj, TAKEN_R)
	if modern_on:
		up = maxi(up, _ever_near(obj, TAKEN_R))
	return up == 0 or _fixed >= FIGHT_HEADS\
	or (_assaulting(live).size() >= up and float(_ours(live)) >= float(up) * _go_odds())


















static var breaksmoke_on: bool = UserArgs.args.has("--breaksmoke")
const BREAK_N: = 3
const BREAK_GAP: = 8.0
const BREAK_FOR: = 6.0
const BREAK_NEAR: = 30.0
var _break_until: = -99.0
var _break_from: Array = []
static var break_pops: = 0


func _break_smoke(live: Array, now: float) -> void :
	if not (modern_on and breaksmoke_on and smoke_on):
		return
	_break_until = now + BREAK_FOR
	_break_from.clear()
	_break_step(live, now)


func _break_step(live: Array, now: float) -> void :
	if now > _break_until or _break_from.size() >= BREAK_N or not (modern_on and breaksmoke_on and smoke_on):
		return
	var g = sq.game
	if g == null or g.smokes.size() >= SMOKE_CAP:
		return
	var reach: float = Grenade.max_range( - Soldier.THROW_RELEASE_H, SmokeGrenade.cap()) * 0.9

	var men: Array = []
	for m in live:
		var b = m.body
		if b == null or b.smokes <= 0 or b.throwing or b.is_leader or b.downed or b.dead or m.has_order():
			continue
		men.append(m)
	men.sort_custom( func(a, b):
		return a.body.global_position.distance_squared_to(obj) < b.body.global_position.distance_squared_to(obj))
	for m in men:
		if _break_from.size() >= BREAK_N:
			break
		var p: Vector3 = m.body.global_position
		var dir: = obj - p
		dir.y = 0.0
		var dist: = dir.length()

		if dist < BREAK_NEAR or dist > HOLD_R - 6.0:
			continue
		var taken: = false
		for q: Vector3 in _break_from:
			if Vector2(q.x - p.x, q.z - p.z).length() < BREAK_GAP:
				taken = true
				break
		if taken:
			continue
		if SmokeCloud.line_cover_left(g.smokes, p + Vector3.UP * 1.2, obj + Vector3.UP * 1.2) >= SMOKE_HOLDS:
			continue
		var at: = p + dir.normalized() * minf(dist * 0.5, reach)
		at.y = maxf(obj.y, 0.0)
		if m.body.start_throw(at, null, true):
			_break_from.append(p)
			pops += 1
			break_pops += 1
			if _break_from.size() == 1:
				_say_as(m, &"ap_smoke")
			_log("smoke out to break contact: canister %d, from %d m" % [_break_from.size(), int(dist)], true)


func _call_off(live: Array, why: String) -> void :
	_log("CALLED OFF (%s): %d of the element's %d left, %d of theirs known up, their heads %.2f down" % [why, 
		_assaulting(live).size(), _elem_start, _enemy_up(), _fixed], true)
	_to(Phase.BACK)
	moving.clear()
	_hopping = false
	_pre_fight = false
	var base: = _men_of(0, live)
	var back: Array = _assaulting(live) if not base.is_empty() else live.duplicate()
	_pop_smoke(back, _now(), obj, true)

	if modern_on and smoke_on and not base.is_empty():
		_pop_smoke(base, _now(), obj, true)
	var rally: Vector3 = _mid_of(base) if not base.is_empty() else from
	var taken: Array = []
	var k_of: = {}
	var n_of: = {}
	for m in back:
		if not m.has_order():
			var e0: = int(elem.get(m, 0))
			n_of[e0] = int(n_of.get(e0, 0)) + 1
	for m in back:
		if m.has_order():
			continue


		var e: = int(elem.get(m, 0))
		var r: Vector3 = rally
		if _passed_by.has(e) and not base.is_empty():
			r = _passed_by[e]
		var v: = r - obj
		v.y = 0.0
		var out: Vector3 = v.normalized() if v.length() > 1.0 else away
		if v.length() < BACK_MIN:
			r = obj + out * BACK_MIN
		var across: = Vector3( - out.z, 0.0, out.x)
		var k: = int(k_of.get(e, 0))
		k_of[e] = k + 1
		var side: = (float(k) - float(int(n_of.get(e, 1)) - 1) * 0.5) * LANE
		spot[m] = _cover_spot(r + across * side + out * 4.0, 8.0, taken)
		moving[m] = true


func _run_back(live: Array, held: float) -> void :
	sq.bounding = true
	sq.bound_bare = true
	var men: Array = []
	for m in live:
		if moving.has(m):
			men.append(m)
	if men.is_empty() or _there(men, 6.0) or held > BACK_MAX:






		if modern_on:
			var n: = _called + 1
			_quiet_begin = true
			_begin(live)
			if phase == Phase.SUPPRESS:
				_called = n
				_not_won = true
				_far_hold = pick == Play.TRENCH or pick == Play.BUNKER or play == Play.TRENCH or play == Play.BUNKER\
				or _enemy_in_trench() or _gun_dug()
				_begin_up(live, true)
				if _far_hold:
					_break_smoke(live, _now())
				_say_as(_boss(), &"ap_rally", {}, 0.8)
				_failed += 1
				ended["called off"] = int(ended.get("called off", 0)) + 1
				_log("back on its line: it holds there and fights on by fire (%d of ours, %d of theirs met there and not seen to fall)" % [
					live.size(), _strength()], true)
				return
		_end(live, "called off")













static var support_on: bool = not UserArgs.args.has("--noassaultsupport")



static var modern_on: bool = not UserArgs.args.has("--oldassaultdrill")
const SUPPORT_SAFE: = 60.0
const SUPPORT_LIFT: = 48.0
var _support_mt = null
static var support_calls: = 0


func _ours_within(p: Vector3, r: float) -> bool:
	var g = sq.game
	if g == null:
		return false
	for s in g.soldiers:
		if is_instance_valid(s) and int(s.team) == int(sq.team) and not s.dead\
		and Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length() < r:
			return true
	return false




func _their_gun() -> Vector3:
	var best: = Vector3.INF
	var best_k: = INF
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var q: Vector3 = k.pos
		var d: = Vector2(q.x - obj.x, q.z - obj.z).length()
		if d > 40.0:
			continue
		var kk: = d - (100.0 if e.cls != null and e.cls.has_bipod else 0.0)
		if kk < best_k:
			best_k = kk
			best = q
	return best


func _call_support(_live: Array) -> void :
	var g = sq.game
	if not support_on or not modern_on or g == null or Net.puppet():
		return
	if log_on:
		var said: = PackedStringArray()
		for mt in g.mortars:
			if mt != null and is_instance_valid(mt):
				said.append("t%d busy=%s refusal='%s' ready=%s auto=%s waits=%s" % [int(mt.team), str(mt.busy()), 
					String(mt.refusal(obj)), str(mt.ready_to_fire()), str(mt.auto_enabled), str(mt.waits())])
		_log("support asked: ours within %d m of them %s; mortar teams: %s" % [int(SUPPORT_SAFE), 
			str(_ours_within(obj, SUPPORT_SAFE)), "; ".join(said) if not said.is_empty() else "none"])
	if _ours_within(obj, SUPPORT_SAFE):
		return
	if not Surrender.holds_fire(g, sq.team, obj, MortarTeam.SHEAF_MIN * 1.4 + MortarBomb.BLAST):
		for mt in g.mortars:
			if mt == null or not is_instance_valid(mt) or int(mt.team) != int(sq.team) or mt.busy()\
			or String(mt.refusal(obj)) != "":
				continue
			if mt.attack_automatically(obj):
				_support_mt = mt
				support_calls += 1
				_log("the side's mortars on their position", true)
				_say_as(_boss(), &"ap_mortar", {}, 0.9)
				break
	var gun: = _their_gun()
	if log_on:
		var ops: = PackedStringArray()
		for s in g.soldiers:
			if is_instance_valid(s) and int(s.team) == int(sq.team) and s.cls != null and s.cls.kind == SoldierClass.Kind.DRONE:
				ops.append("op=%s ready=%s busy=%s" % [str(s.drone_op != null), str(s.drone_op.ready_to_launch()) if s.drone_op != null else "-", 
					str(s.drone_op.busy()) if s.drone_op != null else "-"])
		_log("support asked: their gun %s; drone men: %s" % ["known" if gun != Vector3.INF else "not known", 
			"; ".join(ops) if not ops.is_empty() else "none"])
	if gun == Vector3.INF or Surrender.holds_fire(g, sq.team, gun, 26.0 + FPVDrone.BLAST):
		return
	for s in g.soldiers:
		if not is_instance_valid(s) or int(s.team) != int(sq.team) or s.dead or s.downed\
		or s.cls == null or s.cls.kind != SoldierClass.Kind.DRONE or s.drone_op == null:
			continue
		var op = s.drone_op
		if op.ready_to_launch() and not op.busy() and op.launch_at(gun, 26.0, true):
			support_calls += 1
			_log("a drone of the side's onto their gun", true)
			_say_as(_boss(), &"ap_drone", {}, 1.4)
			break




func _lift_support(now: bool) -> void :
	var g = sq.game
	if not modern_on or g == null or Net.puppet() or phase == Phase.NONE\
	or (phase == Phase.SUPPRESS and play != Play.SUPPORT):
		return





	var near: = false
	var asked: = false
	for mt in g.mortars:
		if mt == null or not is_instance_valid(mt) or int(mt.team) != int(sq.team) or not mt.busy()\
		or mt.standing() or not mt.ceasable():
			continue
		var tg: Vector3 = mt.target
		if Vector2(tg.x - obj.x, tg.z - obj.z).length() > 40.0:
			continue
		if not asked:
			asked = true
			near = now or _ours_within(obj, SUPPORT_LIFT)
		if near:
			mt.cease()
			_log("the mortars cease: ours are within %d m of where they fall" % int(SUPPORT_LIFT), true)
			_say_as(_boss(), &"ap_cease")
	if now:
		_support_mt = null













const FIGHT_FIRST: = 10.0
const FIGHT_HEADS: = 0.8
var _fought: = false
var _pre_fight: = false
var _gren_retry: = false





func _run_fight(live: Array, held: float) -> void :
	moving.clear()
	if _enemy_near(obj, TAKEN_R) == 0 and _nades_landed():
		_begin_through(live)
		return
	if _nades < _g_all() and int(held * 1.25) != int((held - Squad.PLAN_INTERVAL) * 1.25):
		var threw: = 0
		for th: Array in _throw_targets(live):
			if threw >= (2 if modern_on else 1) or _nades >= _g_all():
				break
			if th[0].body.start_throw(th[1]):
				threw += 1
				_nades += 1
				_last_nade_t = _now()
		if threw > 0:
			_log("a grenade in the fight on the position (%d in this play)" % _nades)
	if _pre_fight:


		if _fixed >= FIGHT_HEADS and held > 2.0 and _nades_landed():
			_begin_through(live)
		elif held > FIGHT_FIRST:



			if not modern_on or (_may_go_in(live) and _nades_landed()):
				_begin_through(live)
			elif held > FIGHT_MAX or _fixed < GO_PINNED_EVEN:


				_call_off(live, "they are still up on it")
		return
	if held > FIGHT_MAX:
		if modern_on:
			_call_off(live, "held on the position")
		else:
			_end(live, "held")


func _run_follow(live: Array, held: float) -> void :
	if _there(_men_of(0, live), 5.0) or held > FOLLOW_MAX:
		_to(Phase.CONSOLIDATE)





func _finish(live: Array) -> void :
	var fo = sq.field_order
	var was: = play
	_end(live, "done")
	if fo == null or not is_instance_valid(sq) or fo != sq.field_order or fo.kind != FieldOrder.Kind.ATTACK:
		return
	if Vector2(obj.x - fo.at.x, obj.z - fo.at.z).length() > 34.0:
		return
	if fo.goal == FieldOrder.Goal.GROUND and not fo._enemy_near(fo.at, FieldOrder.CLEAR_R):
		fo.finish(true)
	elif fo.goal == FieldOrder.Goal.TRENCH and was == Play.TRENCH\
	and not fo._enemy_near(fo.at, FieldOrder.TRENCH_CLEAR_R):
		fo.finish(true)

		sq.cmd_at = _dug_near(sq.centre(), 12.0)
		sq.objective = sq.cmd_at
