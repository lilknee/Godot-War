class_name Squad
extends Node


const ROPE_RESCUE: = preload("res://scripts/ai/rope_rescue.gd")


const ESCORT_COVER: = preload("res://scripts/ai/escort_cover.gd")






















const SQUAD_DRILL: = preload("res://scripts/ai/squad_drill.gd")
const SQUAD_FORMATION: = preload("res://scripts/ai/squad_formation.gd")

const FIELD_ORDER: = preload("res://scripts/ai/field_order.gd")

const FAR_FIRE: = preload("res://scripts/ai/far_fire.gd")

const RESCUE_RANGE: = 32.0


const HEAL_TIME: = 11.5




const FEAR_SUPPRESSION: = 0.46
const CALM_SUPPRESSION: = 0.22


const GREENLIGHT_SUPPRESSION: = 0.4


const ESCORT_MAX: = 2







const ESCORT_RANGE: = 13.0





const ESCORT_DROP: = 19.0












const ORDER_DETOUR: = 1.7





const ESCORT_BESIDE: = 0.62
const ESCORT_LEAD: = 0.25
const ESCORT_OUTER: = 1.65









const ESCORT_CLOSE: = 4.6






















const COVER_SUPPRESS_BONUS: = 1.65









static var escorts_enabled: = true











static var order_veto: = false
const RADIO_DELAY: = 0.28
const KNOWN_TTL: = 9.0




const STOREY_ANY: = -1
const STOREY_DECK: = 0
const STOREY_BELOW: = 1
const ROLE_INTERVAL: = 2.5
const STALL_TIME: = 5.0





const MASS_COORD_HZ: = 8.0
const MASS_COORD_INTERVAL: = 1.0 / MASS_COORD_HZ





static func _coord_interval() -> float:
	var hz: float = RtsSettings.i().squad_hz
	return MASS_COORD_INTERVAL if hz == MASS_COORD_HZ else 1.0 / maxf(hz, 0.5)



































enum Cmd{NONE, MOVE, HOLD, SUPPRESS, FLANK_L, FLANK_R, ASSAULT, CAPTURE, WITHDRAW}

const CMD_NAME: = ["--", "MOVE", "HOLD", "SUPPRESS", "FLANK L", "FLANK R", 
	"ASSAULT", "CAPTURE", "WITHDRAW"]















const CAPTURE_CLOSE: = 30.0











const CAPTURE_RING: = 7.0
const CAPTURE_LEASH: = 9.0

const CAPTURE_SPACING: = 2.4



const POST_INTERVAL: = 2.5








const TRENCH_TAKEN: = 9.0








static func storming(c: int) -> bool:
	return c == Cmd.ASSAULT or c == Cmd.FLANK_L or c == Cmd.FLANK_R












func garrison_for(c: int, at: Vector3, from: Vector3) -> bool:
	if game == null or game.trench == null:
		return false
	if not game.trench.contains_point(at):
		return false
	if c == Cmd.HOLD or c == Cmd.SUPPRESS:
		return true





	if formed and c == Cmd.MOVE:
		return game.trench.near_dug(from, TRENCH_TAKEN)
	return storming(c) and game.trench.near_dug(from, TRENCH_TAKEN)



var cmd: int = Cmd.NONE
var cmd_at: = Vector3.ZERO


var force_rescue: = false










var garrison: = false


var player: = false




var ride_on: = false







var formed: = false

var callsign: = 0

var formation: int = SQUAD_FORMATION.Shape.AUTO

var hulls: Array = []


var bond: = 0.0
var fight_xp: = 0.0

var chosen_leader = null


var _lent_leader = null

var drill: SQUAD_DRILL = null






var sent_alone: = {}



var field_order = null



var waypoints: Array = []
var _wp_popping: = false




var road_way: = PackedVector3Array()
var _road_setting: = false





var standing: = 0



var ammo_auto: = true
var ammo_save: = false
var ammo_rev: = 0

var ammo_hold: = 0


var standing_until: = 0

var area_fire_t: = 0.0



const COHESION_AT: = [0.0, 60.0, 240.0, 600.0, 1200.0]
const COHESION_NAME: = ["RAW", "FORMED", "DRILLED", "SEASONED", "HARDENED"]


const RADIO_DELAY_HARD: = 0.1
const KNOWN_TTL_HARD: = 14.0
const GREENLIGHT_HARD: = 0.32

static var cohesion_on: = not UserArgs.args.has("--nocohesion")





var breach_at: = Vector3.INF
var breach_into: = Vector3.INF



var struck_at: = Vector3.INF







enum Breach{NONE, APPROACH, STACK, PEEK, FRAG, ENTRY, INSIDE}

const BREACH_NAME: = ["--", "APPROACH", "STACK", "PEEK", "FRAG", "ENTRY", "INSIDE"]








const STACK_RANGE: = 13.0






const STACK_MEN: = 1

const CLOSE_IN: = 26.0
const STACK_TIME: = 16.0
const PEEK_TIME: = 2.1
const FRAG_WAIT: = 3.2
const ENTRY_TIME: = 7.0








const APPROACH_TIME: = 150.0

var breach: int = Breach.NONE




const BLOCK_CLEAR: = preload("res://scripts/ai/block_clear.gd")



const DOOR_BOWL: = preload("res://scripts/ai/door_bowl.gd")

const GARRISON_HUNT: = preload("res://scripts/ai/garrison_hunt.gd")

const FIRE_TEAM: = preload("res://scripts/ai/fire_team.gd")
const HOUSE_CLEAR: = preload("res://scripts/ai/house_clear.gd")
var block_clear = null




























static var perch_on: bool = not UserArgs.args.has("--noperch")

const PERCH_KEEP: = 150.0

const PERCH_UP: = 2.2
const PERCH_GUNS: = 2
const PERCH_LAY_EVERY: = 4.0
const PERCH_LAY_SECS: = 6.5
const PERCH_LAY_R: = 1.6
const PERCH_SMOKE_WAIT: = 2.8
const PERCH_SMOKE_AGAIN: = 45.0

const PERCH_SMOKE_MIN: = 12.0

const PERCH_RUN: = 20.0

const PERCH_WALL_FOOT: = 4.5

var perches: = {}
var _perch_lay_t: = -99.0
var _perch_men: Array = []
var _perch_smoke_t: = -99.0
var _perch_smoke_try: = -99.0
var _screen_exact: = false

static var perch_kept: = 0
static var perch_lays: = 0
static var perch_smokes: = 0
static var perch_waits: = 0
static var perch_moves: = 0

static var perch_smoke_hidden: = 0

static var smoke_real_on: bool = not UserArgs.args.has("--oldperchsmoke")
const PERCH_SMOKE_WAIT_MAX: = 8.0

const PERCH_SMOKE_RUN: = 14.0
var _perch_run_until: = -99.0
const PERCH_SMOKE_NEED: = 3.0
var _perch_smoke_wait: = false
var _perch_smoke_a: = Vector3.INF
var _perch_smoke_b: = Vector3.INF

static var perch_rays: = 0







static var entry_push_on: bool = not UserArgs.args.has("--oldentry")
var _pushed: = false

const ENTRY_TRIES: = 3
var _entry_tries: = 0



const STACK_TIME_FIGHT: = 8.0

var return_fire_t: = - INF





var _breach_since: = 0.0
var _breach_from: = Vector3.ZERO


enum Plan{ADVANCE, FIX, FLANK, ASSAULT, RECOVER}

enum Order{FOLLOW, BASE_OF_FIRE, MANOEUVRE}

const PLAN_NAME: = ["ADVANCE", "FIX", "FLANK", "ASSAULT", "RECOVER"]
const PLAN_INTERVAL: = 0.8




const FIX_MIN: = 3.5






const ASSAULT_TIME: = 9.0



const BASE_SHARE: = 0.4
const BASE_MIN: = 2




































static var council_on: = not UserArgs.args.has("--nocouncil")

const CQB_SPLIT_R: = 28.0
const CQB_ELEMENT: = 2

const RIPE_MIN: = 8.0



const RIPE_STALL: = 16.0



const RIPE_PINNED: = 0.35
enum Verdict{GO, SWITCH, WAIT}


const B_PROPOSE: = 2.6
const B_OBJECT: = 2.3
const B_DECIDE: = 2.0
const B_SAYAGAIN: = 1.3
const B_REPEAT: = 1.6


const OBJECT_GAP: = 0.6


const EXPOSED_ROUTE: = 3.0

const COUNCIL_WAIT: = 7.0

const SAY_AGAIN_SUPPRESSION: = 0.45
const SAY_AGAIN_FAR: = 16.0

var council: = {}

var councils: = 0
var verdicts: = [0, 0, 0]
var _council_wait_until: = - INF
var _waited: = 0

var leader: SoldierBrain = null
var game: Node = null
var plan: int = Plan.ADVANCE




const ASSAULT_PLAY: = preload("res://scripts/ai/assault_play.gd")
var assault = null
var orders: = {}
var flank_side: = 1.0
var flank_stage: = Vector3.ZERO
var _plan_t: = 0.0


var _plan_at: = -99.0





var enemy_pinned: = 0.0

var suppressing: = {}

var team: = 0


var medical: = false
var objective: = Vector3.ZERO
var members: Array = []
var known: = {}



var far_dir: = Vector3.ZERO
var far_at: = -1000000000.0



var _known_ids: Array[int] = []
var focus: Soldier = null


var rescuer: = {}







var escort: = {}



var player_rescue: = {}


var rope_wanted: = {}





var _inbox: = {}
var _deliver_ids: Array = []













var _movers: = {}



const MOVER_LEASE: = 9.0
var _role_t: = 0.0
var _contact_since: = -1.0
var _mass_coord_t: = -1.0
var _mass_coord_accum: = 0.0

static var freed_contacts: = 0


var _post_t: = -99.0
var _posted: = false


func _physics_process(delta: float) -> void :
	var _qt: int = game._prof_begin() if game != null and game.has_method("_prof_begin") else 0
	_tick_squad(delta)
	if _qt > 0:
		game._prof_end(&"squad", _qt)




var _md_acc: = 0.0
var _md_dt: = 0.0
var _md_gen: = -1




func _md_tick(delta: float) -> float:
	var k: float = MindDials.rate[MindDials.Part.SQUAD]
	MindDials.asked[MindDials.Part.SQUAD] += 1
	if k >= 1.0:
		return delta
	if _md_gen != MindDials.gen:
		_md_gen = MindDials.gen
		_md_acc = float(get_instance_id() % 97) / 97.0
		_md_dt = 0.0
	_md_dt += delta
	_md_acc += k
	if _md_acc < 1.0:
		return -1.0
	_md_acc -= 1.0
	var d: = minf(_md_dt, MindDials.MAX_DT)
	_md_dt = 0.0
	return d


func _tick_squad(delta: float) -> void :
	_pin_tick = false
	if medical:
		return
	if game != null and game.has_method("large_battle_ai")\
	and game.large_battle_ai():
		_mass_coord_accum += delta
		if _mass_coord_t < 0.0:
			var phase: = float(get_instance_id() % 29) / 29.0
			_mass_coord_t = _coord_interval() * phase



		_mass_coord_t -= delta if not MindDials.on else delta * MindDials.rate[MindDials.Part.SQUAD]
		if _mass_coord_t > 0.0:
			return

		if MindDials.on and MindDials.off(MindDials.Part.SQUAD):
			return



		delta = _mass_coord_accum if not MindDials.on else minf(_mass_coord_accum, MindDials.MAX_DT)
		_mass_coord_accum = 0.0
		_mass_coord_t += _coord_interval()
		if _mass_coord_t <= 0.0:
			_mass_coord_t = _coord_interval()
	elif MindDials.on:

		delta = _md_tick(delta)
		if delta < 0.0:
			return
	if MindDials.on:
		MindDials.runs[MindDials.Part.SQUAD] += 1
	var now: = _now()

	var _sp: bool = game != null and game.get(&"_prof_on") == true
	var _st: int = Time.get_ticks_usec() if _sp else 0



	_deliver_ids.clear()
	for id in _inbox:
		var m: Dictionary = _inbox[id]
		if now >= float(m.at):
			_deliver_ids.append(id)
	for id in _deliver_ids:
		var m: Dictionary = _inbox[id]

		if not is_instance_valid(m.enemy):
			_inbox.erase(id)
			continue
		var prev: Dictionary = known.get(id, {})
		if prev.is_empty() or float(m.time) >= float(prev.get("time", -1.0)):
			if prev.is_empty():
				_known_ids.append(id)
			known[id] = {"enemy": m.enemy, "pos": m.pos, "time": m.time}
			if perch_on:
				_note_perch(id, m.enemy, m.pos, float(m.time))
		_inbox.erase(id)
	var _s2: int = _st
	if _sp:
		_s2 = _step_done(&"sqr_deliver", _s2)






	var ttl: = known_ttl()
	for id in known.keys():
		var k: Dictionary = known[id]
		var e = k.enemy
		if not is_instance_valid(e):



			freed_contacts += 1
			if freed_contacts <= 5:
				print("[squad] %s (team %d, %d men, in roster %s) dropped a freed contact %d at t=%.1f" % [
					name, team, members.size(), str(game != null and game.squads.has(self)), id, now])
			known.erase(id)
			_known_ids.erase(id)
		elif e.dead or e.downed or now - k.time > ttl:
			known.erase(id)
			_known_ids.erase(id)


	if far_n >= 0 and now > far_until:
		far_n = -1
	if in_contact():
		contact_last = now
	if not in_contact():
		_contact_since = -1.0
	elif _contact_since < 0.0:
		_contact_since = now

	if not perches.is_empty():
		for id in perches.keys():
			var pe: Dictionary = perches[id]
			var pm = pe.enemy
			if not is_instance_valid(pm) or pm.dead or pm.downed or pm.surrendered or now - float(pe.time) > PERCH_KEEP:
				perches.erase(id)

	if _sp:
		_st = _step_done(&"sq_radio", _st)

	_pin_tick = pinned_once
	_pin_frame = Engine.get_physics_frames()
	_pin_ready = false

	if not pin_gauge_quiet or (game is Game and (game as Game)._log):
		_track_enemy_suppression(delta)
	if _sp:
		_st = _step_done(&"sq_supp", _st)

	_role_t -= delta
	if _role_t <= 0.0:
		_role_t = ROLE_INTERVAL
		_assign_roles()
	if _sp:
		_s2 = _step_done(&"sqa_roles", _st)
	_assign_rescues()
	if _sp:
		_s2 = _step_done(&"sqa_rescue", _s2)
	ROPE_RESCUE.assign(self)
	if _sp:
		_s2 = _step_done(&"sqa_rope", _s2)
	_assign_escorts()
	if _sp:
		_s2 = _step_done(&"sqa_escort", _s2)
	_assign_covering_fire()
	if _sp:
		_s2 = _step_done(&"sqa_cover", _s2)
	_assign_inheritance()
	_pin_tick = false
	if _sp:
		_step_done(&"sqa_inherit", _s2)
		_st = _step_done(&"sq_assign", _st)
	_pick_tactic()
	_bound_restart()
	if _sp:
		_st = _step_done(&"sq_tactic", _st)
	_command(delta)
	if _sp:
		_st = _step_done(&"sq_command", _st)

	_there_step(delta)


	if drill == null:
		drill = SQUAD_DRILL.new(self)
	drill.tick(delta)
	if _sp:
		_step_done(&"sq_drill", _st)



func _step_done(key: StringName, t0: int) -> int:
	var t: = Time.get_ticks_usec()
	game._prof[key] = int(game._prof.get(key, 0)) + t - t0
	game._prof_frame[key] = int(game._prof_frame.get(key, 0)) + t - t0
	return t





func cohesion_level() -> int:
	if not cohesion_on:
		return 0
	var lvl: = 0
	for i in COHESION_AT.size():
		if bond >= float(COHESION_AT[i]):
			lvl = i
	return lvl



func cohesion_progress() -> float:
	var lvl: = cohesion_level()
	if lvl >= COHESION_AT.size() - 1:
		return 1.0
	var a: float = COHESION_AT[lvl]
	var b: float = COHESION_AT[lvl + 1]
	return clampf((bond - a) / maxf(b - a, 1.0), 0.0, 1.0)


func _cohesion_k() -> float:
	return float(cohesion_level()) / float(COHESION_AT.size() - 1)



func radio_delay() -> float:
	return lerpf(RADIO_DELAY, RADIO_DELAY_HARD, _cohesion_k())



func known_ttl() -> float:
	return lerpf(KNOWN_TTL, KNOWN_TTL_HARD, _cohesion_k())




func greenlight() -> float:
	return lerpf(GREENLIGHT_SUPPRESSION, GREENLIGHT_HARD, _cohesion_k())






func order_move(at: Vector3, face: = Vector3.ZERO) -> void :
	if not _wp_popping:
		waypoints.clear()
	if not _road_setting:
		road_way = PackedVector3Array()
	cmd = Cmd.MOVE
	cmd_at = at
	objective = at
	garrison = false
	breach_at = Vector3.INF
	breach_into = Vector3.INF
	breach = Breach.NONE
	block_clear = null
	if drill == null:
		drill = SQUAD_DRILL.new(self)
	drill.begin_move(at, face)





func order_move_by(at: Vector3, road: PackedVector3Array) -> void :
	_road_setting = true
	road_way = road
	order_move(at)
	_road_setting = false






static var work_on: = not UserArgs.args.has("--oldsquadbuild")














func order_work(at: Vector3) -> void :
	waypoints.clear()
	if field_order != null and is_instance_valid(field_order):
		field_order.let_squad_go()
	cmd = Cmd.HOLD
	cmd_at = at
	objective = at
	garrison = false
	breach_at = Vector3.INF
	breach_into = Vector3.INF
	breach = Breach.NONE
	block_clear = null


	_posted = false

	sent_alone.clear()
	if drill == null:
		drill = SQUAD_DRILL.new(self)
	drill.begin_work(at)








func end_move_by_hand() -> void :
	waypoints.clear()
	if field_order != null and is_instance_valid(field_order):
		field_order.let_squad_go()
	var at: = cmd_at
	var L = leader
	if L != null and is_instance_valid(L) and L.has_order() and not L.suspended and not away(L):
		at = L.order_at
	else:
		for m in alive():
			if m.has_order() and not m.suspended and not away(m):
				at = m.order_at
				break
	cmd = Cmd.HOLD
	cmd_at = at
	objective = at
	if drill == null:
		drill = SQUAD_DRILL.new(self)
	drill.end_by_hand()




func send_alone(m) -> void :
	if formed and m != null and is_instance_valid(m) and m.squad == self:
		sent_alone[m] = true



func away(m) -> bool:
	if not is_instance_valid(m) or m.squad != self:
		return false

	return m.direct_on or ( not sent_alone.is_empty() and sent_alone.has(m))




func attack_moving() -> bool:



	if SoldierBrain.orders_on:
		return field_order != null and field_order.fights()
	var L = leader
	if L == null or not is_instance_valid(L):
		return true
	return L.stance == SoldierBrain.Stance.ATTACK_MOVE


func report_contact(enemy: Soldier, pos: Vector3, t: float, _by) -> void :

	if TickCrew.phase:
		TickCrew.note(report_contact.bind(enemy, pos, t, _by))
		return
	if enemy == null or not is_instance_valid(enemy) or enemy.dead:
		return
	var id: = enemy.get_instance_id()



	if _inbox.has(id):
		var pending: Dictionary = _inbox[id]
		if t >= float(pending.time):
			pending.enemy = enemy
			pending.pos = pos
			pending.time = t
		return




	if known.has(id):
		var current: Dictionary = known[id]
		if t - float(current.time) < 0.5\
		and pos.distance_squared_to(current.pos) < 0.25:
			return






	if _by != null and not known.has(id):
		tell(_by, SoldierPose.Sign.ENEMY_AHEAD, enemy.chest_position(), true)

		var talk = game.get("squad_talk") if game != null else null
		if talk != null:
			talk.contact(self, _by, enemy, pos)
	_inbox[id] = {
		"enemy": enemy, 
		"pos": pos, "time": t, "at": _now() + radio_delay(), 
	}





func contact_ids() -> Array[int]:
	if _known_ids.size() != known.size():
		_known_ids.clear()
		for id in known:
			_known_ids.append(id)
	return _known_ids


func threat_positions(storey: = STOREY_ANY) -> Array:
	var out: Array = []
	for id in known:
		var pos: Vector3 = known[id].pos
		if storey == STOREY_ANY or _on_storey(pos, storey):
			out.append(pos)

	for id in perches:
		if not known.has(id) and storey != STOREY_BELOW:
			out.append(perches[id].pos)

	if storey != STOREY_BELOW or not TunnelNet.wall:
		out.append_array(armour_positions())
	return out





static func _on_storey(pos: Vector3, storey: int) -> bool:
	return not TunnelNet.wall or TunnelNet.under_deck(pos) == (storey == STOREY_BELOW)

















func recent_threats(within: float, storey: = STOREY_ANY) -> Array:
	var out: Array = []
	var now: = _now()
	for id in known:
		var k: Dictionary = known[id]
		if now - k.time <= within\
		and (storey == STOREY_ANY or _on_storey(k.pos, storey)):
			out.append(k.pos)
	if storey != STOREY_BELOW or not TunnelNet.wall:
		out.append_array(armour_positions())
	return out




















func armour_positions() -> Array:
	var out: Array = []
	if game == null:
		return out
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team == team:
			continue













		if v.is_logistics():
			continue





		if v.is_battery():
			continue
		out.append(v.global_position + Vector3.UP * 1.5)
	return out


func alive() -> Array:
	var out: Array = []
	var prune: = false
	for m in members:


		if not is_instance_valid(m):
			prune = true
			continue




		if not m.body.dead and not m.body.downed and not m.body.surrendered:
			out.append(m)
	if prune:
		forget(null)
	return out














func _command(delta: float) -> void :
	_plan_t -= delta
	if _plan_t > 0.0:
		return
	_plan_t = PLAN_INTERVAL
	var was: = plan
	_decide()




	if plan != was and leader != null and is_instance_valid(leader) and game != null:
		game.on_sound(leader.body, leader.body.global_position, Game.Sfx.RADIO)
	_announce(was)


	if plan != was and game != null:
		var talk = game.get("squad_talk")
		if talk != null:
			talk.plan(self, was, plan)













func _announce(was_plan: int) -> void :
	if leader == null or not is_instance_valid(leader):
		return
	var live: = alive()
	if live.is_empty():
		return




	for m in live:
		var now_o: int = orders.get(m, Order.FOLLOW)
		var then_o: int = _orders_said.get(m, -1)
		if now_o == then_o:
			continue
		_orders_said[m] = now_o
		if m == leader:
			continue
		if now_o == Order.BASE_OF_FIRE and in_contact():
			if tell(leader, SoldierPose.Sign.SUPPRESS, _at_man(m), true):
				return
		elif now_o == Order.MANOEUVRE:



			var side: int = SoldierPose.Sign.MOVE_UP if bounding\
			else SoldierPose.Sign.FLANK_LEFT if flank_side > 0.0\
			else SoldierPose.Sign.FLANK_RIGHT
			if tell(leader, side, _at_man(m), true):
				return

	if plan == was_plan:
		return


	match plan:
		Plan.RECOVER:


			var cas = _first_casualty()
			if cas != null:
				if tell(leader, SoldierPose.Sign.CASUALTY, _at_man(cas), true):
					return
		Plan.FIX:


			if tell(leader, SoldierPose.Sign.HALT):
				return
		Plan.ASSAULT:
			if focus != null and tell(leader, SoldierPose.Sign.RALLY):
				return
		Plan.ADVANCE:

			if not in_contact() and tell(leader, SoldierPose.Sign.WEDGE):
				return


func _first_casualty():
	for m in members:
		if m.body.downed and not m.body.dead:
			return m
	return null



func _decide() -> void :
	if leader == null or not is_instance_valid(leader)\
	or leader.body.dead or leader.body.downed or leader.body.surrendered:
		_promote_leader()
	elif formed and (leader.suspended or away(leader)):





		_lent_leader = leader
		_promote_leader()
	elif formed and _lent_leader != null and _lent_back():

		_lent_leader = null
		_promote_leader()
	var live: = alive()
	if live.is_empty():
		return
	if bounding and plan != Plan.FLANK:
		bounding = false
		TickCrew.count(bounds_cut, PLAN_NAME[plan])



	if field_order != null:
		field_order.step(live)
		live = alive()
		if live.is_empty():
			return





	if ASSAULT_PLAY.on:
		if assault == null:
			assault = ASSAULT_PLAY.new(self)
		if assault.step(live):
			_cut_council(&"order")
			return

	if cmd != Cmd.NONE and _obey(live):
		_cut_council(&"order")
		return

	if focus == null or not in_contact():
		_cut_council(&"lost")
		if plan != Plan.ADVANCE:
			_plan_at = _now()
		plan = Plan.ADVANCE
		for m in live:
			orders[m] = Order.FOLLOW
		return



	if casualties() > 0 and needs_covering_fire():
		_cut_council(&"casualty")
		if plan != Plan.RECOVER:
			_plan_at = _now()
		plan = Plan.RECOVER
		for m in live:
			orders[m] = Order.BASE_OF_FIRE
		return

	var was: = plan
	match plan:
		Plan.ADVANCE, Plan.RECOVER:
			_open_flank(live)
		Plan.FIX:



			if _team_bound_due() and _begin_bound(live):
				pass












			elif _base_established() and _flank_due() and not _holds_its_trench(live)\
			and not _council_holds(live):
				plan = Plan.FLANK





				call_screen(_screen_focus())
		Plan.FLANK:
			if bounding:



				if _bound_arrived() or _manoeuvre_spent()\
				or _now() - _plan_at > BOUND_MAX:
					_end_bound(live)
			elif _manoeuvre_arrived():
				plan = Plan.ASSAULT




				call_screen(_screen_focus())
			elif _manoeuvre_spent():
				_open_flank(live)
		Plan.ASSAULT:
			if not in_contact():
				plan = Plan.ADVANCE
			elif _now() - _plan_at > ASSAULT_TIME:




				plan = Plan.FIX
				for m in live:
					orders[m] = Order.BASE_OF_FIRE
	if plan != was:
		_plan_at = _now()
	if plan != Plan.FIX:
		_waited = 0









func _obey(live: Array) -> bool:
	if cmd != Cmd.MOVE and bounding:
		bounding = false
		TickCrew.count(bounds_cut, "cmd " + CMD_NAME[cmd])




	if cmd != Cmd.ASSAULT or breach_at == Vector3.INF:
		breach = Breach.NONE
	if cmd != Cmd.ASSAULT:
		block_clear = null






	if cmd != Cmd.CAPTURE and _posted:
		_posted = false
		for m in live:
			m.clear_order()





















	garrison = garrison_for(cmd, cmd_at, centre())



	GARRISON_HUNT.tick(self, live)


	if preload("res://scripts/ai/cqb_home.gd").kept_tick(self, live):
		return true
















	if awaiting_rescue()\
	and cmd != Cmd.ASSAULT and cmd != Cmd.MOVE and cmd != Cmd.CAPTURE\
	and cmd != Cmd.WITHDRAW:
		return false

	match cmd:
		Cmd.WITHDRAW:
			objective = cmd_at




			if plan != Plan.RECOVER:
				_plan_at = _now()
			plan = Plan.RECOVER
			for m in live:
				orders[m] = Order.FOLLOW
			if centre().distance_to(cmd_at) < 6.0:
				cmd = Cmd.HOLD
			return true

		Cmd.MOVE:
			objective = cmd_at














			if formed and in_contact() and attack_moving()\
			and not (SQUAD_DRILL.fight_on and SQUAD_DRILL.formations_on
					and (drill == null or drill.pushing())):
				return false


			if not formed and field_order != null and in_contact() and attack_moving()\
			and not field_order.pushing():
				return false
			if plan != Plan.ADVANCE:
				_plan_at = _now()
			plan = Plan.ADVANCE
			for m in live:
				orders[m] = Order.FOLLOW




			if formed and SQUAD_DRILL.formations_on:
				return true
			if centre().distance_to(cmd_at) < 5.0:
				cmd = Cmd.HOLD
			return true

		Cmd.HOLD, Cmd.SUPPRESS:
			objective = cmd_at
			if plan != Plan.FIX:
				_plan_at = _now()
			plan = Plan.FIX
			for m in live:
				orders[m] = Order.BASE_OF_FIRE
			if cmd == Cmd.SUPPRESS:
				SoldierBrain.DIRECT.firebase_tick(self, live)
			return true

		Cmd.FLANK_L, Cmd.FLANK_R:
			objective = cmd_at














			if (plan != Plan.FIX and plan != Plan.FLANK and plan != Plan.ASSAULT)\
			or (plan == Plan.FIX and not _flank_split_off() and _manoeuvre_spent()):
				_open_flank(live)
			flank_side = 1.0 if cmd == Cmd.FLANK_L else -1.0
			flank_stage = _staging_point(flank_side)
			match plan:
				Plan.FIX:
					if _base_established() and _now() - _plan_at > FIX_MIN:
						plan = Plan.FLANK
						_plan_at = _now()
				Plan.FLANK:
					if _manoeuvre_arrived():
						plan = Plan.ASSAULT
						_plan_at = _now()
					elif _manoeuvre_spent():
						cmd = Cmd.HOLD
				Plan.ASSAULT:
					if _now() - _plan_at > ASSAULT_TIME:
						cmd = Cmd.HOLD
			return true

		Cmd.CAPTURE:
			objective = cmd_at




			if _nearest_dist(live, cmd_at) > CAPTURE_CLOSE:
				if _posted:
					_posted = false
					for m in live:
						m.clear_order()
				if plan != Plan.ADVANCE:
					_plan_at = _now()
				plan = Plan.ADVANCE
				for m in live:
					orders[m] = Order.FOLLOW
				return true




			if plan != Plan.FIX:
				_plan_at = _now()
			plan = Plan.FIX
			for m in live:
				orders[m] = Order.BASE_OF_FIRE
			_post_on_point(live)
			return true

		Cmd.ASSAULT:


			if breach_at != Vector3.INF and _do_breach(live):
				return true
			objective = cmd_at
			if plan != Plan.ASSAULT and fire_teams_on and team_count >= 2\
			and _split_by_team(live, false):
				_plan_at = _now()
			elif plan != Plan.ASSAULT:
				_plan_at = _now()
				var base_n: = maxi(BASE_MIN, int(round(live.size() * BASE_SHARE)))
				var ranked: = live.duplicate()
				ranked.sort_custom( func(a, b): return _hold_score(a) > _hold_score(b))
				for i in ranked.size():
					orders[ranked[i]] = Order.BASE_OF_FIRE if i < base_n\
					else Order.MANOEUVRE
			plan = Plan.ASSAULT
			if _now() - _plan_at > ASSAULT_TIME:
				cmd = Cmd.HOLD
			return true

	return false
















func _post_on_point(live: Array) -> void :
	if _now() - _post_t < POST_INTERVAL:
		return
	_post_t = _now()
	_posted = true



	var need: Array = []
	var taken: Array[Vector3] = []
	for m in live:
		if m.has_order() and Vector2(m.order_at.x - cmd_at.x, 
				m.order_at.z - cmd_at.z).length() <= CAPTURE_RING + 0.6:
			taken.append(m.order_at)
			continue
		need.append(m)
	if need.is_empty():
		return



	need.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(cmd_at)\
		< y.body.global_position.distance_squared_to(cmd_at))

	var slots: Array = []
	if game != null and game.cover != null:
		for p: CoverPoint in game.cover.near(cmd_at, CAPTURE_RING, team):
			if p.reserved_by != null and is_instance_valid(p.reserved_by):
				continue


			if p.upper:
				continue
			if Vector2(p.position.x - cmd_at.x, 
					p.position.z - cmd_at.z).length() > CAPTURE_RING:
				continue
			slots.append(p)

	var open: = 0
	for m in need:
		var best: CoverPoint = null
		var best_score: = -1000000000.0
		for p: CoverPoint in slots:
			var score: float = - m.body.global_position.distance_to(p.position) * 0.2


			for t in taken:
				var d: = t.distance_to(p.position)
				if d < 2.4:
					score -= (2.4 - d) * 2.0
			if score > best_score:
				best_score = score
				best = p
		if best != null:
			slots.erase(best)
			taken.append(best.position)
			m.take_order(best.position, best, CAPTURE_LEASH)
			continue



		var at: = _open_ring_spot(open)
		open += 1
		taken.append(at)
		m.take_order(at, null, CAPTURE_LEASH)





func _open_ring_spot(i: int) -> Vector3:
	if i == 0:
		return cmd_at
	var a: = TAU * float(i) * 0.618034
	var r: = minf(CAPTURE_SPACING * sqrt(float(i)), CAPTURE_RING - 0.6)
	return cmd_at + Vector3(cos(a) * r, 0.0, sin(a) * r)





func _note_perch(id: int, enemy, pos: Vector3, t: float) -> void :
	if game == null or game.get("arena") == null or game.arena == null:
		return
	var high: = false
	var b = game.arena.building_at(pos, 0.5)
	if b != null and not b.fallen:
		var blk = b.get("block")
		if blk != null:
			high = int(blk.storey_of(pos)) >= 1
		else:
			high = b.upstairs(pos)
	if not high:
		perches.erase(id)
		return
	if not perches.has(id):
		perch_kept += 1
	perches[id] = {"enemy": enemy, "pos": pos, "time": t}






static func perch_eye(perch: Vector3, at: Vector3) -> Vector3:
	var d: = Vector3(at.x - perch.x, 0.0, at.z - perch.z)
	var l: = d.length()
	return perch + Vector3.UP * 1.5 + (d / l * 0.45 if l > 0.01 else Vector3.ZERO)



func perch_positions() -> Array:
	var out: Array = []
	for id in perches:
		out.append(perches[id].pos)
	return out



func _perch_near(to: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: = INF
	for id in perches:
		var p: Vector3 = perches[id].pos
		var d: = Vector2(p.x - to.x, p.z - to.z).length_squared()
		if d < best_d:
			best_d = d
			best = p
	return best



func _perch_line(from: Vector3, to: Vector3) -> bool:
	if game == null or not game.is_inside_tree():
		return false
	perch_rays += 1
	var q: = PhysicsRayQueryParameters3D.create(perch_eye(from, to), to, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	return game.get_world_3d().direct_space_state.intersect_ray(q).is_empty()




func _perch_over(p: Vector3) -> bool:
	for id in perches:
		var pe: Vector3 = perches[id].pos
		if pe.y - p.y <= PERCH_UP:
			continue
		if _perch_line(pe, p + Vector3.UP * 0.4) or _perch_line(pe, p + Vector3.UP * 1.1):
			return true
		for a in 4:
			var off: = Vector3(cos(float(a) * PI * 0.5), 0.0, sin(float(a) * PI * 0.5)) * 2.0
			if _perch_line(pe, p + off + Vector3.UP * 1.1):
				return true
	return false



func _perch_sees(from: Vector3, m) -> bool:
	if m == null or not is_instance_valid(m) or m.body == null:
		return false
	var chest: Vector3 = m.body.chest_position()
	return m._clear(m.body.get_world_3d().direct_space_state, perch_eye(from, chest), chest)





func _cover_the_perch(live: Array) -> Array:
	if not perch_on or perches.is_empty() or live.size() < 5 or breach_at == Vector3.INF:
		_perch_men.clear()
		return _perch_men
	var now: = _now()
	if now < _perch_lay_t:

		for i in range(_perch_men.size() - 1, -1, -1):
			if not live.has(_perch_men[i]):
				_perch_men.remove_at(i)
		return _perch_men
	_perch_lay_t = now + PERCH_LAY_EVERY
	var at: = _perch_near(breach_at)
	if at == Vector3.INF:
		_perch_men.clear()
		return _perch_men

	var ranked: = live.duplicate()
	ranked.sort_custom( func(a, b):
		var ka: float = a.body.global_position.distance_squared_to(breach_at) + (1000000.0 if _perch_men.has(a) else 0.0)
		var kb: float = b.body.global_position.distance_squared_to(breach_at) + (1000000.0 if _perch_men.has(b) else 0.0)
		return ka > kb)
	var pick: Array = []
	var aim: = at + Vector3.UP * 1.2
	for m in ranked:
		if pick.size() >= PERCH_GUNS:
			break
		if m.body == null or m.body.dead or m.body.downed or m.direct_on or m.body.carrier != null:
			continue

		if block_clear != null and block_clear.blk.graph.locate(m.body.global_position).x >= 0:
			continue


		if m.cp == null or (m.state != SoldierBrain.State.IN_COVER and m.state != SoldierBrain.State.PEEK)\
		or m.body.global_position.distance_to(m.cp.position) > 1.6 or m._under_a_perch():
			continue
		if not m._clear(m.body.get_world_3d().direct_space_state, m.cp.exposed_eye(), aim):
			continue
		pick.append(m)
	_perch_men = pick
	if not pick.is_empty():
		perch_lays += SoldierBrain.DIRECT.lay_fire(pick, at, PERCH_LAY_R, PERCH_LAY_SECS)
	return _perch_men




func _smoke_the_crossing(live: Array, cross: = false) -> bool:

	if not perch_on or (perches.is_empty() and not cross) or breach_at == Vector3.INF:
		return false
	var now: = _now()
	if smoke_real_on:




		if _perch_smoke_wait:
			var since: = now - _perch_smoke_t
			var hidden: bool = since >= PERCH_SMOKE_WAIT and game != null and game.get("smokes") != null\
			and SmokeCloud.line_cover_left(game.smokes, _perch_smoke_a, _perch_smoke_b) >= PERCH_SMOKE_NEED
			if not hidden and since < PERCH_SMOKE_WAIT_MAX:
				return true
			_perch_smoke_wait = false
			if hidden:
				perch_smoke_hidden += 1


			_perch_run_until = now + PERCH_SMOKE_RUN
			return false
	elif now - _perch_smoke_t < PERCH_SMOKE_WAIT:
		return true
	if now - _perch_smoke_t < PERCH_SMOKE_AGAIN or now - _perch_smoke_try < 1.0:
		return false
	_perch_smoke_try = now
	var at: = _perch_near(breach_at)
	if at == Vector3.INF and not cross:
		return false

	var seen: Array = []
	var mid: = Vector3.ZERO
	if cross:

		for m in _cross_team:
			if live.has(m):
				seen.append(m)
				mid += m.body.global_position
		if at == Vector3.INF:
			at = breach_at + Vector3.UP * 0.3
		if seen.is_empty():
			return false
	else:
		for m in live:
			var p: Vector3 = m.body.global_position
			if Vector2(p.x - breach_at.x, p.z - breach_at.z).length() < PERCH_WALL_FOOT:
				continue
			if _perch_sees(at, m):
				seen.append(m)
				mid += p
		if seen.size() < 2:
			return false
	mid /= float(seen.size())

	if Vector2(mid.x - breach_at.x, mid.z - breach_at.z).length() < PERCH_SMOKE_MIN:
		return false
	var carrier = null
	var best: = INF
	for m in live:
		if m.body.smokes <= 0 or m.body.is_leader or m.body.throwing or m.direct_on:
			continue
		var d: float = m.body.global_position.distance_squared_to(mid)
		if d < best:
			best = d
			carrier = m
	if carrier == null:
		return false


	var to: = breach_at - mid
	to.y = 0.0
	var dist: = to.length()


	var drop: = mid + (to / maxf(dist, 0.01)) * (clampf(dist * 0.5, 2.0, 12.0) if smoke_real_on else clampf(dist * 0.45, 2.0, 7.0))

	if cross:
		drop = mid + (to / maxf(dist, 0.01)) * clampf(dist * 0.5, 2.0, 20.0)
	drop.y = mid.y
	screen_at = drop
	screen_axis = Vector3( - to.z, 0.0, to.x).normalized() if dist > 0.01 else Vector3.RIGHT
	_screen_since = now
	_screen_last = now
	_screen_slots.clear()
	_screen_slots[carrier] = 0.0
	_screen_exact = true
	_perch_smoke_t = now

	_perch_smoke_b = (mid + breach_at) * 0.5 + Vector3.UP * 1.2


	if cross:
		_perch_smoke_b = mid + Vector3.UP * 1.2
	_perch_smoke_a = perch_eye(at, _perch_smoke_b)
	_perch_smoke_wait = true
	perch_smokes += 1
	return true





















static var stair_drill_on: bool = not UserArgs.args.has("--oldstairdrill")

const STAIR_LEAD_R: = 14.0
enum Stair{GATHER, FRAG1, STEP, FRAG2, GO}
const STAIR_GATHER: = 10.0

const STAIR_FUSE: = 5.0

const STAIR_FUSE2: = 2.4

static var stair_burst_on: bool = not UserArgs.args.has("--oldstairgo")
const STAIR_STEP: = 4.0
const STAIR_LOOK: = 1.2
static var stair_drills: = 0
static var stair_frags: = 0
static var stair_holds: = 0
var _stair_id: = -1
var _stair_ph: = 0
var _stair_t: = 0.0
var _stair_lead = null
var _stair_sent: = {}


static var stair_path_on: bool = not UserArgs.args.has("--oldstairlead")
const STAIR_GATHER_MAX: = 24.0
var _stair_gather: = 10.0

static var stair_try_on: bool = not UserArgs.args.has("--oldstairtoss")
const STAIR_TRY: = 4.0
var _stair_try_t: = -1.0
const STAIR_RESEND: = 1.2
var _stair_short_t: = -1.0
var _stair_resends: = 0
const STAIR_NEAR_R: = 2.2
var _stair_late: = 0
var _stair_last_pace: = false








static var stair_stand_on: bool = not UserArgs.args.has("--oldstairstand")
static var stair_stands: = 0

const STAIR_STAND_R: = 1.0
var _stair_stand: = {}
var _stair_stand_id: = -2



func _stair_arc_place(pl: Dictionary) -> Dictionary:
	if game == null or game.get("map") == null or game.map == null:
		return {}
	var base: Vector3 = pl.from
	var marks: Array = pl.t1
	if marks.is_empty():
		return {}
	var up: Vector3 = (marks[0] as Vector3) - base
	up.y = 0.0
	if up.length() < 0.2:
		return {}
	var d: Vector3 = up.normalized()
	var side: = Vector3( - d.z, 0.0, d.x)
	var space = get_tree().root.get_world_3d().direct_space_state
	for back: float in [0.0, 0.7, 1.4]:
		for off: float in [0.0, 0.6, -0.6]:
			var at: Vector3 = base - d * back + side * off
			if game.map.is_solid_world(at):
				continue
			for to: Vector3 in marks:
				var dir: = Vector3(to.x - at.x, 0.0, to.z - at.z)
				if dir.length() < 0.3:
					continue
				dir = dir.normalized()
				for toss: bool in [bool(pl.toss), not bool(pl.toss)]:
					var hand: Vector3 = at + Vector3.UP * Soldier.TOSS_RELEASE_H + dir * Soldier.TOSS_RELEASE_OUT if toss\
					else at + Vector3.UP * Soldier.THROW_RELEASE_H + dir * Soldier.THROW_RELEASE_OUT
					if not Grenade.can_reach(hand, to, Grenade.THROW_CAP):
						continue
					var land: Vector3 = Grenade.predict_throw(space, hand, to, Grenade.THROW_CAP)
					if land != Vector3.INF and land.distance_to(to) <= Grenade.THROW_ACCURACY and absf(land.y - to.y) < 1.0:
						stair_stands += 1
						return {"at": at, "to": to, "toss": toss}
	return {}



func _stair_send_near(m, at: Vector3) -> void :
	if _stair_sent.has(m) and (_stair_sent[m] as Vector3).distance_to(at) < 0.3:
		return
	_stair_sent[m] = at
	m.take_order(at, null, 0.4, true, SoldierBrain.OrderKind.MOVE)



func _walk_len(a: Vector3, b: Vector3) -> float:
	var flat: float = Vector2(a.x - b.x, a.z - b.z).length()
	if game == null or game.get("map") == null or game.map == null:
		return flat
	var path: PackedVector3Array = game.map.find_path(a, b)
	if path.is_empty():
		return flat * 1.5
	var d: float = Vector2(a.x - path[0].x, a.z - path[0].z).length()
	for i in range(1, path.size()):
		d += Vector2(path[i].x - path[i - 1].x, path[i].z - path[i - 1].z).length()
	return maxf(d, flat)


func _stair_man_ok(m) -> bool:
	return m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead\
	and not m.body.downed and not m.direct_on



func _stair_release(live: Array) -> void :
	_stair_id = -1
	_stair_lead = null
	_stair_sent.clear()
	for m in live:
		if m != null and is_instance_valid(m) and m.body != null:
			m.body.stair_hold = Vector3.INF


func _stair_send(m, at: Vector3) -> void :
	if _stair_sent.has(m) and (_stair_sent[m] as Vector3).distance_to(at) < 0.4:
		return
	_stair_sent[m] = at
	m.take_order(at, null, 2.5, true, SoldierBrain.OrderKind.MOVE)



func _stair_throw(m, places: Array, toss: bool, frame: Vector3) -> bool:
	var s = m.body
	if s.grenades <= 0 or s.throwing:
		return false
	for at: Vector3 in places:
		if toss:
			s.toss_style = Soldier.TossStyle.CORNER
			s.toss_frame = frame
		var arc: bool = s.can_throw_to(at)
		if arc and s.start_throw(at):
			stair_frags += 1
			_frag_note(m, "THROWS up the stair (%s)" % ("underhand" if toss else "overhand"), at)
			return true
		_frag_note(m, ("the stair: his body refused the %s" if arc else "the stair: no arc for the %s from where he stands")\
		%("toss" if toss else "throw"), at)
		if toss:
			s.toss_style = Soldier.TossStyle.NONE
			s.toss_frame = Vector3.ZERO
	return false


func _do_stair(live: Array) -> bool:
	var now: = _now()
	var pl: Dictionary = block_clear.stair_plan()
	var id: int = int(block_clear.steps) * 7919 + int(block_clear.get_instance_id() % 100003)
	if _stair_id != id:
		_stair_release(live)
		_stair_id = id
		_stair_ph = Stair.GATHER
		_stair_t = now
		_stair_try_t = -1.0
		_stair_short_t = -1.0
		_stair_resends = 0
		_stair_late = 0
		_stair_last_pace = false
		_pushed = false
		stair_drills += 1
	objective = breach_at
	plan = Plan.FIX
	var on_rail: bool = pl.hold != Vector3.INF

	if not _stair_man_ok(_stair_lead):
		_stair_lead = null
		var near: Array = live.filter( func(m): return _stair_man_ok(m))





		var walk: = {}
		for m in near:
			walk[m] = _walk_len(m.body.global_position, breach_at) if stair_path_on\
			else m.body.global_position.distance_to(breach_at)
		near.sort_custom( func(x, y): return float(walk[x]) < float(walk[y]))


		for i in mini(3, near.size()):
			if int(near[i].body.grenades) > 0:
				_stair_lead = near[i]
				break



		if _stair_lead == null:
			for i in range(3, near.size()):
				if int(near[i].body.grenades) > 0\
				and near[i].body.global_position.distance_to(breach_at) < STAIR_LEAD_R:
					_stair_lead = near[i]
					break
		if _stair_lead == null and not near.is_empty():
			_stair_lead = near[0]
		if _stair_lead == null:
			_stair_release(live)
			_enter_stage(Breach.ENTRY)
			return true

		_stair_gather = clampf(float(walk.get(_stair_lead, 0.0)) / 3.0 + 3.0, STAIR_GATHER, STAIR_GATHER_MAX)\
		if stair_path_on else STAIR_GATHER
		if _stair_ph > Stair.GATHER:

			_stair_ph = Stair.GO
	var lead = _stair_lead
	var lb = lead.body

	var posts: Array = block_clear.stack_posts(self)
	var behind: Array = block_clear.stack_behind(self)
	var pi: = 0
	for m in live:
		orders[m] = Order.BASE_OF_FIRE
		if m == lead or not _stair_man_ok(m):
			continue
		var spot: Vector3 = breach_at
		if pi < posts.size():
			spot = posts[pi]
		elif pi - posts.size() < behind.size():
			spot = behind[pi - posts.size()]
		elif behind.size() >= 2:

			var j: int = pi - posts.size() - behind.size()
			var along: Vector3 = (behind[0] as Vector3) - (behind[1] as Vector3)
			along.y = 0.0
			along = along.normalized()
			spot = (behind[j % 2] as Vector3) + along * (1.0 if j % 2 == 0 else -1.0) * 1.1 * float(j / 2 + 1)
		pi += 1
		if _stair_ph < Stair.GO:
			_stair_send(m, spot)

	if on_rail and _stair_ph < Stair.GO:
		lb.stair_hold = pl.hold2 if _stair_ph >= Stair.STEP else pl.hold
		lb.stair_hold_until = SimClock.ms() + 2600
	match _stair_ph:
		Stair.GATHER:
			if on_rail:
				_stair_send(lead, (pl.t1 as Array)[0])
				if _stair_t == now:
					stair_holds += 1
			else:

				if stair_stand_on and _stair_stand_id != _stair_id:
					_stair_stand_id = _stair_id
					_stair_stand = _stair_arc_place(pl)




				var short_pt: Vector3 = _stair_stand.at if not _stair_stand.is_empty() else (pl.from as Vector3)
				var short_d: float = Vector2(lb.global_position.x - short_pt.x, lb.global_position.z - short_pt.z).length()
				if stair_try_on and short_d > STAIR_STAND_R and not lb.is_moving():
					if _stair_short_t < 0.0:
						_stair_short_t = now
					elif now - _stair_short_t > STAIR_RESEND:
						_stair_sent.erase(lead)
						_stair_short_t = -1.0
						if _stair_resends < 2:
							_stair_resends += 1
							_stair_gather = minf(_stair_gather + 4.0, STAIR_GATHER_MAX)
				else:
					_stair_short_t = -1.0
				if not _stair_stand.is_empty():
					_stair_send_near(lead, _stair_stand.at)
				else:
					_stair_send(lead, pl.from)

			var from_pt: = Vector3.INF
			var from_d: = INF
			if not on_rail:
				from_pt = _stair_stand.at if not _stair_stand.is_empty() else (pl.from as Vector3)
				from_d = Vector2(lb.global_position.x - from_pt.x, lb.global_position.z - from_pt.z).length()





			var there: bool = StairWalk.held(lb) if on_rail else from_d < (STAIR_STAND_R if not _stair_stand.is_empty() else 1.3)
			if not on_rail and not there and stair_try_on and from_d < STAIR_NEAR_R and not lb.is_moving():
				there = true
			if not on_rail and not there and stair_try_on and from_d < 3.0 and now - _stair_t > _stair_gather and _stair_late < 2:
				_stair_late += 1
				_stair_gather = minf(_stair_gather + 2.0, STAIR_GATHER_MAX)
			if frag_trace and not on_rail:
				_frag_note(lead, "the stair: %.1f m from %s, %s (gather %.0f of %.0f s)" % [from_d, 
					"the place the arc is from" if not _stair_stand.is_empty() else "the plan's stand (no place has the arc)", 
					"moving" if lb.is_moving() else "still", now - _stair_t, _stair_gather], from_pt)
			if there or now - _stair_t > _stair_gather:





				if there and stair_try_on and _stair_try_t < 0.0:
					_stair_try_t = now
				var t1: Array = pl.t1
				var first_toss: bool = bool(pl.toss)
				if not on_rail and not _stair_stand.is_empty():

					t1 = [_stair_stand.to] + (pl.t1 as Array)
					first_toss = bool(_stair_stand.toss)


				var thrown: bool = there and (on_rail or not lb.is_moving()) and (_stair_throw(lead, t1, first_toss, pl.frame)\
				or ( not on_rail and _stair_throw(lead, t1, not first_toss, pl.frame if not first_toss else Vector3.ZERO)))
				if not on_rail and there and not thrown and stair_try_on and lb.grenades > 0 and now - _stair_try_t < STAIR_TRY:



					if from_d > 0.4 and not lb.is_moving() and not _stair_last_pace:
						_stair_last_pace = true
						_stair_sent.erase(lead)
					_stair_send_near(lead, from_pt)
					return true

				_stair_ph = Stair.FRAG1 if there else Stair.GO
				_stair_t = now

				if there and not thrown:

					_stair_ph = Stair.STEP if on_rail and lb.grenades > 0 else Stair.GO
					_stair_t = now - (STAIR_FUSE - STAIR_LOOK if _stair_ph == Stair.GO else 0.0)
		Stair.FRAG1:
			if now - _stair_t > STAIR_FUSE:
				_stair_ph = Stair.STEP if on_rail and lb.grenades > 0 and not (pl.t2 as Array).is_empty() else Stair.GO
				_stair_t = now
		Stair.STEP:

			if StairWalk.held(lb):
				_stair_ph = Stair.FRAG2 if _stair_throw(lead, pl.t2, bool(pl.toss), pl.frame) else Stair.GO
				_stair_t = now
			elif now - _stair_t > STAIR_STEP:
				_stair_ph = Stair.GO
				_stair_t = now
		Stair.FRAG2:






			var up_now: bool = now - _stair_t > STAIR_FUSE2
			if up_now and stair_burst_on and now - _stair_t < STAIR_FUSE and _own_nade_near(lb.global_position):
				up_now = false
			if up_now:
				_stair_ph = Stair.GO
				_stair_t = now
	if _stair_ph == Stair.GO:
		_stair_release(live)
		_enter_stage(Breach.ENTRY)
	return true















func _do_breach(live: Array) -> bool:


	GARRISON_HUNT.note(self)

	preload("res://scripts/ai/cqb_entry.gd").pump(self, live)


	preload("res://scripts/ai/cqb_kick.gd").tick(self, live)


	if breach == Breach.NONE and _blow_asked != breach_at and game != null and game.arena != null:
		_blow_asked = breach_at
		var cmd = game.get("command")
		if cmd != null and cmd.team != team:
			var bb = game.arena.building_at(breach_at, 2.0)
			if bb != null and DirectBlow.general_try(self, bb, live, breach_into if breach_into != Vector3.INF else cmd_at):
				return false
	if breach == Breach.NONE:
		breach = Breach.APPROACH
		_breach_since = _now()
		_breach_from = centre()
		_pushed = false
		_entry_tries = 0
		_cross_reset()

	var el: = _now() - _breach_since
	var into: Vector3 = breach_into if breach_into != Vector3.INF else cmd_at

	var watch: Array = _cover_the_perch(live)
	if not watch.is_empty():
		var rest: Array = []
		for m in live:
			if watch.has(m):
				orders[m] = Order.BASE_OF_FIRE
			else:
				rest.append(m)
		if rest.size() >= 2:
			live = rest



	live = FIRE_TEAM.split(self, live, into)


	live = preload("res://scripts/ai/drill_posts.gd").narrow(live)


	if block_clear != null and breach == Breach.ENTRY:
		into = block_clear.entry_goal()

	if block_clear != null and stair_drill_on and breach != Breach.ENTRY and breach != Breach.INSIDE\
	and block_clear.hot_stair():
		if _do_stair(live):
			return true
	elif _stair_id != -1:
		_stair_release(live)



	if _cross_support:
		if block_clear == null and (breach == Breach.STACK or breach == Breach.PEEK or breach == Breach.FRAG):
			_cross_lay(_stack_pair(live).slice(STACK_TEAM), into)
		else:
			_cross_support = false

	match breach:
		Breach.APPROACH:
			objective = breach_at
			plan = Plan.ADVANCE


			if crossing_on and block_clear == null and _do_crossing(live, into):
				return true



			if block_clear != null and entry_push_on and not _pushed:

				_push_men(live, breach_at, breach_at * 2.0 - into if block_clear is HOUSE_CLEAR else into, true)









			var close: bool = _nearest_dist(live, breach_at) < CLOSE_IN

			var smoke_wait: bool = block_clear == null and _smoke_the_crossing(live)


			var run_r: float = PERCH_RUN if perch_on and not perches.is_empty() and block_clear == null else -1.0
			var smoke_run: bool = smoke_real_on and block_clear == null and _now() < _perch_run_until
			for m in live:
				var hurry: bool = close or smoke_run or (run_r > 0.0 and m.body.global_position.distance_to(breach_at) < run_r)
				orders[m] = Order.BASE_OF_FIRE if smoke_wait else (Order.MANOEUVRE if hurry else Order.FOLLOW)
			if smoke_wait:
				plan = Plan.FIX
				return true
			if _at_the_door(live):
				_hand_back_pushed(live)
				_enter_stage(Breach.STACK)
			elif el > _approach_cap():











				if approach_fail_on and block_clear == null and _nearest_dist(live, breach_at) > APPROACH_FAIL_R:
					approach_fails += 1
					PlayLog.note("CLEAR", "%s never reached the door in %.0f s: it holds where it is" % [name, el])
					_hand_back_pushed(live)
					breach_at = Vector3.INF
					breach_into = Vector3.INF
					breach = Breach.NONE
					cmd = Cmd.HOLD
					cmd_at = centre()
					objective = cmd_at
					return false
				_enter_stage(Breach.INSIDE)
			return true

		Breach.STACK:










			objective = _stack_wait()






			plan = Plan.ADVANCE
			_post_stack(live)



			if frag_first_on and block_clear == null and _held_inside(into):


				var by_door: = 0
				for m in live:
					if m.body.global_position.distance_to(breach_at) < STACK_NEAR:
						by_door += 1
				if by_door > 0 and _wall_t < 0.0:
					_wall_t = _now()
				if not _frag_out and by_door > 0 and _throw_in(live, into):
					_frag_out = true
					_frag_t = _now()
					_frag_first_t = _frag_t
					_frags_thrown = 1
					first_frags += 1
				if _frag_out or (_wall_t >= 0.0 and (_stack_formed(live) or _now() - _wall_t > STACK_HELD))\
				or el > _stack_cap():
					var out: = _frag_out
					var out_t: = _frag_t
					peeks_skipped += 1
					_enter_stage(Breach.FRAG)
					_frag_out = out
					_frag_t = out_t
				return true



			if preload("res://scripts/ai/cqb_kick.gd").bang_pending(self):
				var out2: = _frag_out
				var out2_t: = _frag_t
				peeks_skipped += 1
				_enter_stage(Breach.FRAG)
				_frag_out = out2
				_frag_t = out2_t
				return true
			var cap: = _stack_cap()
			if cap > STACK_TIME_FIGHT:
				for m in live:
					if m.has_target():
						cap = STACK_TIME_FIGHT
						break
			if _stack_formed(live) or el > cap:
				_enter_stage(Breach.PEEK)
			return true

		Breach.PEEK:
			objective = _stack_wait()
			plan = Plan.FIX
			_hold_peek(live, into)
			if el > _peek_time():
				_clear_peek(live)


				var seen: = _enemy_inside(into)


				if not seen and block_clear == null and _held_inside(into):
					seen = true
					held_frags += 1



				if block_clear != null and not seen and String(block_clear.step.get("kind", "")) == "room"\
				and not bool(block_clear.step.get("deep", false)):
					if block_clear.advance(self, live, _now()):
						_enter_stage(Breach.APPROACH)
					else:
						_end_clear()
					return true


				var bang_out: bool = preload("res://scripts/ai/cqb_kick.gd").bang_pending(self)


				var out_keep: = _frag_out
				var out_t_keep: = _frag_t
				_enter_stage(Breach.FRAG if (seen and _can_frag(live, into)) or bang_out
					else Breach.ENTRY)
				if bang_out:
					_frag_out = out_keep
					_frag_t = out_t_keep
			return true

		Breach.FRAG:
			objective = _stack_wait()
			plan = Plan.FIX
			_hold_peek(live, into)
			if frag_try_on:





				var duds: int = _frag_duds()
				if duds > 0:
					_frags_thrown = maxi(_frags_thrown - duds, 0)
					if _frags_thrown == 0:
						_frag_out = false


				var held_door: bool = frag_first_on and together_on and block_clear == null and _held_inside(into)
				var f_door: Dictionary = _door_frame() if held_door else {}
				var first_ok: bool = el < FRAG_TRY\
				or (held_door and (_team_up_t < 0.0 or _now() - _team_up_t < LAST_ASK_S
					or (_thrower != null and _now() - _thrower_t < THROWER_WAIT)))
				if not _frag_out and first_ok and _frag_bys.is_empty() and _throw_in(live, into):
					_frag_out = true
					_frag_t = _now()
					if _frag_first_t <= 0.0:
						_frag_first_t = _frag_t
					_frags_thrown += 1









				if held_door and DOOR_BOWL.pair(self, live, into):
					return true
				if held_door:
					var by_door: = 0
					var want_up: int = mini(STACK_READY, live.size())

					var pl_set: Dictionary = f_door.get("places", {}) if team_set_on else {}
					var team_n: = 0
					for m in live:
						if pl_set.has(m):
							team_n += 1
					if team_n > 0:
						want_up = mini(want_up, team_n)
						for m in live:
							if pl_set.has(m) and not m.body.is_moving()\
							and m.body.global_position.distance_to(pl_set[m] as Vector3) < TEAM_SET_R:
								by_door += 1
					else:
						for m in live:
							if m.body.global_position.distance_to(breach_at) < STACK_NEAR:
								by_door += 1
					var late: bool = _frag_first_t > 0.0 and _now() - _frag_first_t > TEAM_WAIT
					var team_up: bool = by_door >= want_up
					if _team_up_t < 0.0 and (team_up or late or el > FRAG_TRY + TEAM_WAIT):
						_team_up_t = _now()
					var in_hand: bool = not _frag_bys.is_empty()

					if thrower_on and _thrower_t < 0.0 and _frags_thrown == 0 and not in_hand and _team_up_t >= 0.0\
					and _now() - _team_up_t > THROWER_AFTER and not f_door.is_empty():
						if not _post_thrower(live, f_door):
							_thrower_t = _now() - THROWER_WAIT
					var thrower_due: bool = _thrower != null and _frags_thrown == 0 and _now() - _thrower_t < THROWER_WAIT\
					and live.has(_thrower)
					if thrower_due:
						orders[_thrower] = Order.MANOEUVRE
						_thrower.peek_post = Vector3.INF
						_thrower.peek_through = Vector3.INF
						_thrower.stack_at = _thrower_at
					var asking: bool = (_team_up_t >= 0.0 and _now() - _team_up_t < LAST_ASK_S) or thrower_due


					if preload("res://scripts/ai/cqb_kick.gd").bang_done(self):
						asking = false
						if _team_up_t < 0.0:
							_team_up_t = _now()
					if _frags_thrown >= 1 and _frags_thrown < FIRST_FRAGS and not in_hand and asking\
					and _throw_in(live, into):

						_frags_thrown += 1
						_frag_t = _now()
					if _team_up_t >= 0.0 and not asking and _frag_bys.is_empty() and not _own_nade_near(into):
						if team_up:
							entries_together += 1
						else:
							entries_short += 1
						_clear_peek(live)
						_enter_stage(Breach.ENTRY)
					elif el > FRAG_CAP:
						entries_short += 1
						_clear_peek(live)
						_enter_stage(Breach.ENTRY)
					return true
				elif frag_first_on and _frag_out and block_clear == null and _frags_thrown < FIRST_FRAGS\
				and _now() - _frag_t < SECOND_FRAG_S and _held_inside(into) and _throw_in(live, into):

					_frags_thrown += 1
					_frag_t = _now()


				var still_out: bool = burst_wait_on and _now() - _frag_t < FRAG_WAIT + BURST_SLACK\
				and ( not _frag_bys.is_empty() or _own_nade_near(into))
				if (_frag_out and _now() - _frag_t > FRAG_WAIT and not still_out)\
				or ( not _frag_out and el > FRAG_TRY):
					_clear_peek(live)
					_enter_stage(Breach.ENTRY)
				return true
			if el < 0.35:
				_throw_in(live, into)
			if el > FRAG_WAIT:
				_clear_peek(live)
				_enter_stage(Breach.ENTRY)
			return true

		Breach.ENTRY:


			DOOR_BOWL.fast(self)


			objective = into
			plan = Plan.ASSAULT
			for m in live:
				orders[m] = Order.MANOEUVRE

			if entry_push_on and not _pushed:


				if not (corners_on and _push_corners(live, into)):
					_push_men(live, into, breach_at, false)
			if not _entry_wave.is_empty():
				_send_wave(live, into)
			if el > _entry_cap() or _mostly_inside(into):
				_entry_wave.clear()
				_enter_stage(Breach.INSIDE)
			return true



	_hand_back_pushed(live)
	if block_clear == null and BLOCK_CLEAR.on and game != null and game.arena != null:
		var bb = game.arena.building_at(into, 0.5)
		if bb != null and bb.get("block") != null and not bb.fallen:




			if not _mostly_inside(into) and _entry_tries < ENTRY_TRIES:
				_entry_tries += 1
				_enter_stage(Breach.ENTRY)
				return true
			block_clear = BLOCK_CLEAR.make(bb, into, _now())
			PlayLog.note("CLEAR", "%s is in %s: clearing it" % [name, str(bb.block.name)])


	if block_clear == null and HOUSE_CLEAR.on and game != null and game.arena != null:
		var hb = game.arena.building_at(into, 0.5)
		if HOUSE_CLEAR.fits(hb) and HOUSE_CLEAR.make(hb, into, _now()).held_any(self):
			var n_in: = 0
			for m in live:
				if hb.contains(m.body.global_position):
					n_in += 1


			if n_in < mini(2, live.size()) and _entry_tries < ENTRY_TRIES:
				_entry_tries += 1
				_enter_stage(Breach.ENTRY)
				return true
			var hc = HOUSE_CLEAR.make(hb, into, _now())
			if n_in > 0 and hc.advance(self, live, _now()):
				block_clear = hc
				HOUSE_CLEAR.begun += 1
				PlayLog.note("CLEAR", "%s is in the house: clearing it (%s)" % [name, hc.describe()])
				_enter_stage(Breach.APPROACH)
				return true
	if block_clear != null:
		if block_clear.advance(self, live, _now()):
			_enter_stage(Breach.APPROACH)
		else:
			_end_clear()
		return true


	if game != null and game.arena != null:
		preload("res://scripts/ai/cqb_home.gd").kept_begin(self, game.arena.building_at(into, 0.5))
	breach_at = Vector3.INF
	breach_into = Vector3.INF
	breach = Breach.NONE
	return false




func _stack_range() -> float:
	return BLOCK_CLEAR.DOOR_R if block_clear != null else STACK_RANGE


func _approach_cap() -> float:
	return BLOCK_CLEAR.APPROACH_CAP if block_clear != null else APPROACH_TIME


func _stack_cap() -> float:

	return (block_clear.stack_cap() if block_clear != null else STACK_TIME) * preload("res://scripts/ai/cqb_dials.gd").stack_k


func _peek_time() -> float:

	return (block_clear.peek_s() if block_clear != null else PEEK_TIME) * preload("res://scripts/ai/cqb_dials.gd").peek_k


func _entry_cap() -> float:
	return block_clear.entry_cap() if block_clear != null else ENTRY_TIME







func _push_men(live: Array, at: Vector3, from: Vector3, back: bool) -> void :
	_pushed = true
	var out: = from - at
	out.y = 0.0
	if out.length() < 0.05:
		out = Vector3(1, 0, 0)
	out = out.normalized()
	var side: = Vector3( - out.z, 0.0, out.x)



	var spots: Array = [] if back else _entry_spots(at, live.size())
	var i: = 0
	for m in live:
		if m.direct_on or m.body == null:
			continue
		var row: = float(i / 3)
		var spot: Vector3 = spots[i] if i < spots.size() else\
		at + side * (float(i % 3) - 1.0) * 0.8 + out * (row * 0.9 if back else - row * 0.7)
		m.take_order(spot, null, 2.5, true, SoldierBrain.OrderKind.MOVE)
		i += 1






func _entry_spots(into: Vector3, n: int) -> Array:
	if game == null or game.arena == null:
		return []
	var bb = game.arena.building_at(into, 0.5)
	if bb == null or bb.get("block") == null:
		return []
	var blk = bb.block
	var L = blk.layout
	var loc: Vector3i = blk.graph.locate(into)
	if loc.x < 0 or loc.z < 0:
		return []
	var s: int = loc.x
	var kk: int = loc.y
	var room: int = loc.z
	var y: float = L.floor_y(kk)
	var out: Array = []
	if room == PanelLayout.Room.HALL:
		var q: Vector2 = L.to_local(into)
		var mid_v: float = (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5
		for j in n:
			var sg: = 1.0 if j % 2 == 0 else -1.0
			var u: float = clampf(q.x + sg * 0.9 * float((j + 1) / 2), 0.8, L.length - 0.8)
			out.append(L.to_world(u, mid_v + (0.5 if j % 4 < 2 else -0.5), y))
		return out
	if not blk.graph._door.has(room):
		return []
	var d: Array = blk.graph._door[room]
	var mid: Vector2 = d[0]
	var room_side: float = signf((d[1] as Vector2).y - mid.y)
	var rr: Rect2 = (L.room_rect(s, room) as Rect2).grow(-0.6)
	var half: float = (PanelLayout.DOOR_GROUND if kk == 0 else PanelLayout.DOOR_UP) * 0.5
	var u_door: float = L.sections[s].u0 + mid.x
	var row: = 0
	var j: = 0
	while out.size() < n and row < 4:
		var sg: = 1.0 if j % 2 == 0 else -1.0
		var off: float = half + 0.55 + 0.75 * float(j / 2)
		var u: float = u_door + sg * off
		var v: float = mid.y + room_side * (0.55 + 1.1 * float(row))
		j += 1
		if u < rr.position.x or u > rr.end.x:
			if j >= 6:
				row += 1
				j = 0
			continue
		out.append(L.to_world(u, clampf(v, rr.position.y, rr.end.y), y))
		if j >= 6:
			row += 1
			j = 0
	return out





















static var corners_on: bool = not UserArgs.args.has("--oldentryknot")
static var corner_entries: = 0
static var wave_entries: = 0

static var one_door_on: bool = not UserArgs.args.has("--oldanydoor")
static var other_door_places: = 0
const ONE_DOOR_SLACK: = 1.5
const CORNER_WALL: = 0.8
const CORNER_DOOR: = 1.1

const ENTRY_SIDE: = 1.9
const ENTRY_DEEP: = 2.0
const CORNER_R: = 1.5
const ENTRY_FOLLOW_S: = 1.4

var _entry_wave: Array = []
var _entry_wave_t: = 0.0




func _corner_spots(into: Vector3, n: int) -> Array:
	if game == null or game.get("arena") == null or game.arena == null or breach_at == Vector3.INF:
		return []
	var b = game.arena.building_at(into, 0.5)
	if b == null or b.fallen or b.get("block") != null or b.get("hall") != null:
		return []

	if b.has_upper and into.y > float(b.upper_y) - 0.6:
		return []
	var room = null
	var q: = Vector2(into.x, into.z)
	for r in b.rooms:
		if (r.rect as Rect2).grow(0.2).has_point(q):
			room = r
			break
	if room == null:
		return []


	var rr: Rect2 = preload("res://scripts/ai/cqb_home.gd").room_inset(room.rect as Rect2, CORNER_WALL)
	if rr.size.x < 1.2 or rr.size.y < 1.2:
		return []
	var din: = into - breach_at
	din.y = 0.0
	if din.length() < 0.05:
		return []


	var rc: Rect2 = room.rect
	var ox: float = maxf(rc.position.x - breach_at.x, breach_at.x - rc.end.x)
	var oz: float = maxf(rc.position.y - breach_at.z, breach_at.z - rc.end.y)
	var along_x: bool = absf(din.x) >= absf(din.z)
	var sgn: float = signf(din.x) if along_x else signf(din.z)
	if ox > 0.0 or oz > 0.0:
		along_x = ox >= oz
		if along_x:
			sgn = 1.0 if breach_at.x < rc.position.x else -1.0
		else:
			sgn = 1.0 if breach_at.z < rc.position.y else -1.0
	if sgn == 0.0:
		sgn = 1.0
	var depth: float = rr.size.x if along_x else rr.size.y
	var t_lo: float = rr.position.y if along_x else rr.position.x
	var t_hi: float = rr.end.y if along_x else rr.end.x
	var t_door: float = clampf(breach_at.z if along_x else breach_at.x, t_lo, t_hi)
	var frame: = [along_x, sgn, rr, into.y]

	var far_hi: bool = (t_hi - t_door) >= (t_door - t_lo)
	var sa: float = 1.0 if far_hi else -1.0





	var deep: float = minf(depth, ENTRY_DEEP)
	var cand: Array = [[0.0, t_door + sa * ENTRY_SIDE], [0.0, t_door - sa * ENTRY_SIDE], 
		[deep, t_door + sa * CORNER_DOOR], [deep, t_door - sa * CORNER_DOOR]]

	for row in 2:
		for j in 3:
			for sg: float in [sa, - sa]:
				cand.append([0.9 * float(row) + 0.1, t_door + sg * (ENTRY_SIDE + 0.9 * float(j + 1))])
	var out: Array = []
	for c: Array in cand:
		if out.size() >= n:
			break
		var t: float = c[1]

		t = preload("res://scripts/ai/cqb_home.gd").along_wall(t, t_lo, t_hi)

		if absf(t - t_door) < CORNER_DOOR - 0.01 or t < t_lo - 0.01 or t > t_hi + 0.01:
			continue
		var pt: = _room_place(frame, float(c[0]), t)

		var tries: = 0
		while tries < 4 and game.map != null and game.map.is_solid_world(pt):
			tries += 1
			pt = pt.move_toward(Vector3(room.centre.x, pt.y, room.centre.z), 0.45)
		if game.map != null and game.map.is_solid_world(pt):
			continue

		pt = preload("res://scripts/ai/cqb_home.gd").fit_place(game, pt, Vector3(room.centre.x, pt.y, room.centre.z))
		var clash: = false
		for o: Vector3 in out:
			if o.distance_to(pt) < 0.7:
				clash = true
				break
		if not clash:
			out.append(pt)
	return out



func _room_place(frame: Array, d: float, t: float) -> Vector3:
	var along_x: bool = frame[0]
	var sgn: float = frame[1]
	var rr: Rect2 = frame[2]
	var y: float = frame[3]
	if along_x:
		var x: float = (rr.position.x + d) if sgn > 0.0 else (rr.end.x - d)
		return Vector3(clampf(x, rr.position.x, rr.end.x), y, clampf(t, rr.position.y, rr.end.y))
	var z: float = (rr.position.y + d) if sgn > 0.0 else (rr.end.y - d)
	return Vector3(clampf(t, rr.position.x, rr.end.x), y, clampf(z, rr.position.y, rr.end.y))



func _push_corners(live: Array, into: Vector3) -> bool:
	var ranked: Array = _stack_pair(live)
	var spots: Array = _corner_spots(into, ranked.size())
	if spots.size() < mini(2, ranked.size()):
		return false
	_pushed = true
	corner_entries += 1
	_entry_wave.clear()
	_entry_wave_t = _now() + ENTRY_FOLLOW_S





	var f: = _door_frame()
	var door_in: = Vector3.INF
	if one_door_on and block_clear == null and not f.is_empty():
		door_in = (f.c as Vector3) - (f.out as Vector3) * 1.1
	var left: Array = spots.duplicate()

	var from_door: = {}
	var i: = 0
	for m in ranked:
		if m.direct_on or m.body == null:
			continue
		var spot: Vector3 = left[0] if not left.is_empty() else into
		if i < STACK_TEAM and door_in != Vector3.INF:
			var here: Vector3 = m.body.global_position
			for cand: Vector3 in left:
				if not from_door.has(cand):
					from_door[cand] = _walk_len(door_in, cand)
				var via: float = here.distance_to(door_in) + float(from_door[cand])
				if _walk_len(here, cand) >= via - ONE_DOOR_SLACK:
					spot = cand
					break
				other_door_places += 1
		left.erase(spot)


		if i < STACK_TEAM:
			preload("res://scripts/ai/cqb_entry.gd").mark(self, m, spot, door_in)
		if i > 0 and i < STACK_TEAM and preload("res://scripts/ai/cqb_entry.gd").later(self, m, spot, CORNER_R, i):
			i += 1
			continue
		if i < STACK_TEAM:
			m.take_order(spot, null, CORNER_R, true, SoldierBrain.OrderKind.MOVE)
		else:
			_entry_wave.append([m, spot])
		i += 1
	return true



func _send_wave(live: Array, into: Vector3) -> void :
	var b = game.arena.building_at(into, 0.5) if game != null and game.get("arena") != null and game.arena != null else null
	var team_in: = 0
	if b != null:
		for m in live:
			if not _in_wave(m) and b.contains(m.body.global_position):
				team_in += 1
	if _now() < _entry_wave_t and team_in < 2:
		for pair: Array in _entry_wave:
			if live.has(pair[0]):
				orders[pair[0]] = Order.BASE_OF_FIRE
		return
	wave_entries += 1
	for pair: Array in _entry_wave:
		var m = pair[0]
		if not live.has(m) or m.direct_on or m.body == null:
			continue
		orders[m] = Order.MANOEUVRE
		m.take_order(pair[1], null, CORNER_R, true, SoldierBrain.OrderKind.MOVE)
	_entry_wave.clear()


func _in_wave(m) -> bool:
	for pair: Array in _entry_wave:
		if pair[0] == m:
			return true
	return false



func _hand_back_pushed(live: Array) -> void :
	if not _pushed:
		return
	_pushed = false
	for m in live:
		if m.order_direct and m.order_posted and not m.direct_on and m.has_order():
			m.clear_order(true)




var _held_b: Array = []
var _held_b_t: = -9.0


func held_buildings() -> Array:
	var now: = _now()
	if now - _held_b_t < 1.0:
		return _held_b
	_held_b_t = now
	_held_b = []
	if game == null or game.get("arena") == null or game.arena == null:
		return _held_b
	var pts: Array = []
	for id in known:
		pts.append(known[id].pos)
	for id in perches:
		pts.append(perches[id].pos)
	for p: Vector3 in pts:
		var b = game.arena.building_at(p, 0.5)
		if b != null and not _held_b.has(b):
			_held_b.append(b)
	return _held_b


static var clear_kept_on: bool = not UserArgs.args.has("--oldclearrestart")
static var clears_kept: = 0




static var clear_again_on: bool = not UserArgs.args.has("--oldclearend")
static var clears_again: = 0
const CLEAR_RETRIES: = 3
var _clear_retries: = 0



func _end_clear() -> void :
	if clear_again_on and block_clear.b != null and block_clear.b.get("block") != null\
	and (block_clear.ended == "swept" or block_clear.ended == "roof")\
	and _clear_retries < CLEAR_RETRIES and BLOCK_CLEAR.floors_on and block_clear.held_any(self):
		var was = block_clear
		_clear_retries += 1
		block_clear = null
		breach_at = Vector3.INF
		if clear_block(was.b):
			clears_again += 1
			PlayLog.note("CLEAR", "%s: nowhere to go next (%s) and %s is still held: the clear again from where it stands (%d of %d)" % [
				name, was.ended, str(was.b.block.name), _clear_retries, CLEAR_RETRIES])
			return
		block_clear = was
	_clear_retries = 0


	if block_clear.b != null and block_clear.b.get("block") == null:
		preload("res://scripts/ai/cqb_home.gd").kept_begin(self, block_clear.b)
	var at: Vector3 = block_clear.last_go()
	PlayLog.note("CLEAR", "%s done (%s): %d doorways, %d rooms, %d storeys, %.0f s" % [name, 
		block_clear.ended, block_clear.steps, block_clear.rooms_cleared, block_clear.storeys_taken, 
		_now() - block_clear.since])
	_clear_done_b = block_clear.b
	_clear_done_t = _now()
	block_clear = null
	breach_at = Vector3.INF
	breach_into = Vector3.INF
	breach = Breach.NONE
	cmd = Cmd.HOLD
	cmd_at = at
	objective = at





var _clear_done_b = null
var _clear_done_t: = - INF
const CLEAR_AGAIN: = 180.0


var kept_b = null
var kept_t: = - INF
var kept_look: = - INF
var kept_tries: = 0




func clear_block(b) -> bool:

	if b != null and b.get("block") == null:
		return _clear_house(b)
	if not BLOCK_CLEAR.on or b == null or b.get("block") == null or b.fallen:
		return false



	if clear_kept_on and block_clear != null and block_clear.b == b and breach_at != Vector3.INF and cmd == Cmd.ASSAULT:
		clears_kept += 1
		return true
	var live: = alive()
	if live.size() < preload("res://scripts/ai/room_sense.gd").min_for(b, self):
		return false
	var at: Vector3 = leader.body.global_position if leader != null and is_instance_valid(leader)\
	and leader.body != null else centre()
	if b == _clear_done_b and _now() - _clear_done_t < CLEAR_AGAIN:


		if not BLOCK_CLEAR.floors_on or not BLOCK_CLEAR.make(b, at, _now()).held_any(self):
			return false
	cmd = Cmd.ASSAULT
	block_clear = BLOCK_CLEAR.make(b, at, _now())
	if not block_clear.advance(self, live, _now()):
		block_clear = null
		return false
	breach = Breach.APPROACH
	_breach_since = _now()
	_breach_from = at
	_pushed = false
	cmd_at = breach_into
	objective = breach_at
	PlayLog.note("CLEAR", "%s clears %s from inside" % [name, str(b.block.name)])
	return true




func _clear_house(b) -> bool:
	if not HOUSE_CLEAR.on or not HOUSE_CLEAR.fits(b):
		return false
	var live: = alive()

	if live.size() < preload("res://scripts/ai/cqb_home.gd").clear_min():
		return false
	var at: Vector3 = leader.body.global_position if leader != null and is_instance_valid(leader)\
	and leader.body != null else centre()
	var hc = HOUSE_CLEAR.make(b, at, _now())
	if not hc.advance(self, live, _now()):
		return false
	cmd = Cmd.ASSAULT
	block_clear = hc
	HOUSE_CLEAR.begun += 1
	breach = Breach.APPROACH
	_breach_since = _now()
	_breach_from = at
	_pushed = false
	cmd_at = breach_into
	objective = breach_at
	PlayLog.note("CLEAR", "%s clears the house from inside (%s)" % [name, hc.describe()])
	return true



func _at_the_door(live: Array) -> bool:
	var n: = 0
	var within: = _stack_range()
	for m in live:
		if m.body.global_position.distance_to(breach_at) < within:
			n += 1
			if n >= mini(STACK_MEN, live.size()):
				return true
	return false


func _nearest_dist(live: Array, to: Vector3) -> float:
	var best: = 1000000000.0
	for m in live:
		best = minf(best, m.body.global_position.distance_to(to))
	return best



static var approach_fail_on: bool = not UserArgs.args.has("--oldapproachfail")

const APPROACH_FAIL_R: = 9.0
static var approach_fails: = 0




















static var crossing_on: bool = not UserArgs.args.has("--oldcrossing")
enum Cross{NONE, SET, GO}

const CROSS_STALL: = 10.0
const CROSS_GAIN: = 2.0


const CROSS_MAX: = 35.0

const CROSS_SET: = 4.0

const CROSS_GO: = 24.0
const CROSS_TRIES: = 2

const CROSS_AT: = 2.0
const CROSS_REST: = 8.0
const CROSS_LAY_EVERY: = 3.5
const CROSS_LAY_SECS: = 5.0
const CROSS_LAY_R: = 1.6

const CROSS_KNOWN_OLD: = 30.0
var _cross: int = Cross.NONE
var _cross_t: = -99.0
var _cross_go_t: = -99.0
var _cross_first_t: = -1.0
var _cross_best: = INF
var _cross_best_t: = -99.0
var _cross_lay_t: = -99.0
var _cross_team: Array = []
var _cross_places: = {}
var _cross_tries: = 0

var _cross_support: = false

static var crossings: = 0
static var cross_made: = 0
static var cross_failed: = 0
static var cross_lays: = 0
static var cross_waits: = 0





static var storey_hold_on: bool = not UserArgs.args.has("--oldstoreyhold")
const STOREY_HOLD: = 75.0
var contact_last: = -99.0


func fought_lately() -> bool:
	if in_contact() or (storey_hold_on and _now() - contact_last < STOREY_HOLD):
		return true



	return storey_hold_on and cmd == Cmd.HOLD and _clear_done_b != null and _now() - _clear_done_t < CLEAR_AGAIN



static var storey_rescue_on: bool = not UserArgs.args.has("--oldstairrescue")
static var storey_rescues_held: = 0



func _stair_apart(h, m) -> bool:
	if not fought_lately() or game == null or game.get("arena") == null or game.arena == null:
		return false
	var hp: Vector3 = h.body.global_position
	var mp: Vector3 = m.body.global_position
	if absf(hp.y - mp.y) <= SoldierBrain.STOREY_GAP:
		return false
	var b = game.arena.building_at(mp, 0.5)
	if b == null:
		b = game.arena.building_at(hp, 0.5)
	return b != null and not b.fallen



func rush_on() -> bool:
	return _cross == Cross.GO and breach == Breach.APPROACH



func cross_busy() -> bool:
	return crossing_on and (_cross != Cross.NONE or _cross_support) and breach_at != Vector3.INF


func _cross_reset() -> void :
	_cross_told = false
	_cross_seen = {}
	_cross_seen_b = null
	_cross_alive_n = -1
	_cross_loss_t = -99.0
	_cross = Cross.NONE
	_cross_best = INF
	_cross_best_t = _now()
	_cross_team = []
	_cross_places = {}
	_cross_tries = 0
	_cross_support = false




func _cross_held(into: Vector3) -> bool:
	if game == null or game.get("arena") == null or game.arena == null:
		return false
	var b = game.arena.building_at(into, 0.6)
	if b == null:
		return false
	return held_buildings().has(b) or _held_inside(into)














const CROSS_QUIET: = 1
const CROSS_FRESH: = 8.0

const CROSS_PATIENCE: = 20.0

const CROSS_SEEN_S: = 90.0
const CROSS_ODDS: = 2.0
static var cross_refused: = 0
static var cross_odds_no: = 0

var _cross_seen: = {}
var _cross_seen_b = null
var _cross_told: = false
var _cross_alive_n: = -1
var _cross_loss_t: = -99.0


func _cross_quiet(into: Vector3) -> bool:
	if game == null or game.get("arena") == null or game.arena == null:
		return false
	var b = game.arena.building_at(into, 0.6)
	var now: = _now()
	var n: = 0
	for id in known:
		var k: Dictionary = known[id]
		if now - float(k.time) > CROSS_FRESH:
			continue
		var e = k.enemy
		if e == null or not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		if b != null and game.arena.building_at(k.pos, 0.5) == b:
			n += 1
	if n <= CROSS_QUIET:
		return true

	var up: Array = alive()
	var heads_down: = 0
	for m in up:
		if m.body != null and m.body.suppression > CALM_SUPPRESSION:
			heads_down += 1
	if heads_down <= CROSS_QUIET and now - _cross_loss_t > CROSS_FRESH:
		return true
	if not _cross_told:
		_cross_told = true
		cross_refused += 1
		PlayLog.note("CLEAR", "%s: the building's fire is heavy (%d of theirs seen in it): it fires back from the cover it has first" % [
			name, n])
	return false




func _cross_see(into: Vector3) -> void :
	if game == null or game.get("arena") == null or game.arena == null:
		return
	var b = game.arena.building_at(into, 0.6)
	if b != _cross_seen_b:
		_cross_seen_b = b
		_cross_seen = {}
	if b == null:
		return
	var now: = _now()
	for id in known:
		var k: Dictionary = known[id]
		if game.arena.building_at(k.pos, 0.5) == b:
			_cross_seen[id] = now
	for id in perches:
		if game.arena.building_at(perches[id].pos, 0.5) == b:
			_cross_seen[id] = maxf(float(_cross_seen.get(id, -99.0)), float(perches[id].time))
	for id in _cross_seen.keys():
		if now - float(_cross_seen[id]) > CROSS_SEEN_S:
			_cross_seen.erase(id)




func _cross_odds(into: Vector3) -> bool:
	var ours: = 0
	if game != null and game.get("squads") != null:
		for sq in game.squads:
			if sq == null or not is_instance_valid(sq) or sq.team != team or sq.breach_at == Vector3.INF:
				continue
			if sq == self or sq.breach_at.distance_to(breach_at) < 40.0:
				ours += sq.alive().size()
	else:
		ours = alive().size()
	if float(ours) >= float(_cross_seen.size()) * CROSS_ODDS:
		return true
	if not _cross_told:
		_cross_told = true
		cross_odds_no += 1
		PlayLog.note("CLEAR", "%s: %d of theirs seen in the building and %d of ours on it: too few to rush it, it fights from the cover it has" % [
			name, _cross_seen.size(), ours])
	return false




func _cross_marks(into: Vector3) -> Array:
	var out: Array = []
	if game == null or game.get("arena") == null or game.arena == null:
		return out
	var b = game.arena.building_at(into, 0.6)
	var now: = _now()
	for id in perches:
		var pp: Vector3 = perches[id].pos
		if b == null or game.arena.building_at(pp, 0.5) == b:
			out.append(pp + Vector3.UP * 1.3)
	for id in known:
		var k: Dictionary = known[id]
		if now - float(k.time) > CROSS_KNOWN_OLD:
			continue
		var kp: Vector3 = k.pos
		if b != null and game.arena.building_at(kp, 0.5) == b:
			var dup: = false
			for q: Vector3 in out:
				if q.distance_to(kp + Vector3.UP * 1.3) < 1.5:
					dup = true
					break
			if not dup:
				out.append(kp + Vector3.UP * 1.3)
	if breach_at != Vector3.INF:
		out.append(breach_at + Vector3.UP * 1.2)
	return out




func _cross_lay(support: Array, into: Vector3) -> void :
	var now: = _now()
	if now < _cross_lay_t or support.is_empty() or game == null or not game.is_inside_tree():
		return
	_cross_lay_t = now + CROSS_LAY_EVERY
	var marks: = _cross_marks(into)
	if marks.is_empty():
		return
	var i: = 0
	for m in support:
		i += 1
		if m.body == null or m.body.dead or m.body.downed or m.direct_on or m.body.carrier != null:
			continue
		if m.has_target() and m.target_visible():
			continue
		if m.cp == null or (m.state != SoldierBrain.State.IN_COVER and m.state != SoldierBrain.State.PEEK):
			continue
		var space: PhysicsDirectSpaceState3D = m.body.get_world_3d().direct_space_state
		var eye: Vector3 = m.cp.exposed_eye()
		for j in marks.size():
			var mk: Vector3 = marks[(i + j) % marks.size()]
			if m._clear(space, eye, mk):
				cross_lays += SoldierBrain.DIRECT.lay_fire([m], mk, CROSS_LAY_R, CROSS_LAY_SECS)
				break



func _do_crossing(live: Array, into: Vector3) -> bool:
	var now: = _now()


	if _cross == Cross.NONE and assault != null and assault.active():
		return false
	var near: = _nearest_dist(live, breach_at)

	var up_n: int = alive().size()
	if _cross_alive_n >= 0 and up_n < _cross_alive_n:
		_cross_loss_t = now
	_cross_alive_n = up_n
	if _cross == Cross.NONE:
		if near < _cross_best - CROSS_GAIN:
			_cross_best = near
			_cross_best_t = now

		if near <= CROSS_MAX:
			_cross_see(into)
		if near <= STACK_RANGE or near > CROSS_MAX or _cross_tries >= CROSS_TRIES\
		or now - _cross_best_t < CROSS_STALL or not _cross_held(into):
			return false







		if not _cross_odds(into):
			return false
		var quiet: bool = _cross_quiet(into)
		if not quiet and ( not player or now - _cross_best_t < CROSS_STALL + CROSS_PATIENCE):
			return false
		_cross = Cross.SET
		_cross_t = now
		_cross_tries += 1
		_cross_lay_t = -99.0
		crossings += 1

		var ranked: = _stack_pair(live)
		_cross_team = ranked.slice(0, mini(STACK_TEAM, ranked.size()))
		_cross_places = {}
		var f: = _door_frame()
		var posts: Array = _stack_posts() + _stack_behind()
		for j in _cross_team.size():
			var tm = _cross_team[j]
			if not f.is_empty() and f.has("places") and (f.places as Dictionary).has(tm):
				_cross_places[tm] = f.places[tm]
			elif j < posts.size():
				_cross_places[tm] = posts[j]
			else:
				_cross_places[tm] = breach_at
		PlayLog.note("CLEAR", "%s: the way to the door is under fire (%.0f m): %d fire on the windows, %d go for the wall" % [
			name, near, live.size() - _cross_team.size(), _cross_team.size()])

	var team: Array = []
	for m in _cross_team:
		if live.has(m):
			team.append(m)
	var support: Array = []
	for m in live:
		if not team.has(m):
			support.append(m)
	if team.is_empty():
		_cross_end(live, false)
		return false
	plan = Plan.FIX
	_cross_lay(support, into)
	for m in support:
		orders[m] = Order.BASE_OF_FIRE
	if _cross == Cross.SET:
		for m in team:
			orders[m] = Order.BASE_OF_FIRE

		var smoke_wait: bool = _smoke_the_crossing(live, true)
		if smoke_wait or now - _cross_t < CROSS_SET:
			return true
		_cross = Cross.GO
		_cross_go_t = now
		_cross_first_t = -1.0



	var at_wall: = 0
	for m in team:
		orders[m] = Order.MANOEUVRE
		if m.direct_on or m.body == null or m.body.carrier != null:
			continue
		var to: Vector3 = _cross_places.get(m, breach_at)
		var off: float = Vector2(m.body.global_position.x - to.x, m.body.global_position.z - to.z).length()
		if off < CROSS_AT:
			at_wall += 1



		m.stack_at = to
		m.peek_post = Vector3.INF
	if at_wall > 0 and _cross_first_t < 0.0:
		_cross_first_t = now
	if at_wall >= team.size() or (at_wall > 0 and now - _cross_first_t > CROSS_REST):
		_cross_end(live, true)
		_enter_stage(Breach.STACK)
		return true
	if at_wall == 0 and now - _cross_go_t > CROSS_GO:
		_cross_end(live, false)
		return false
	return true




func _cross_end(live: Array, made: bool) -> void :

	for m in _cross_team:
		if is_instance_valid(m):
			m.stack_at = Vector3.INF
	_cross = Cross.NONE
	_cross_team = []
	_cross_places = {}
	_cross_best = _nearest_dist(live, breach_at) if not live.is_empty() else INF
	_cross_best_t = _now()
	if made:
		cross_made += 1
		_cross_support = true
	else:
		cross_failed += 1
		PlayLog.note("CLEAR", "%s: the rush for the wall did not get there" % name)



static var frag_try_on: bool = not UserArgs.args.has("--oldfragonce")
const FRAG_TRY: = 2.6
var _frag_out: = false
var _frag_t: = 0.0











static var frag_first_on: bool = not UserArgs.args.has("--olddoortiming")
const STACK_HELD: = 5.0

const STACK_NEAR: = 4.5
var _wall_t: = -1.0
const FIRST_FRAGS: = 2
const SECOND_FRAG_S: = 1.5
static var first_frags: = 0
static var peeks_skipped: = 0
var _frags_thrown: = 0







static var together_on: bool = not UserArgs.args.has("--oldentryalone")
const STACK_READY: = 3
const TEAM_WAIT: = 6.0







static var team_set_on: bool = not UserArgs.args.has("--oldteamnear")
const TEAM_SET_R: = 0.9

const LAST_ASK_S: = 1.5
const FRAG_CAP: = 14.0
var _frag_first_t: = 0.0
var _team_up_t: = -1.0





static var burst_wait_on: bool = not UserArgs.args.has("--oldburstwait")
const NADE_NEAR: = 14.0
const BURST_SLACK: = 3.0


func _own_nade_near(at: Vector3) -> bool:
	if not burst_wait_on or game == null or game.get("grenades") == null:
		return false
	for gr in game.grenades:
		if not is_instance_valid(gr) or not (gr is Grenade):
			continue
		if not gr.live or not gr.lethal or int(gr.team) != int(team):
			continue
		if (gr as Node3D).global_position.distance_to(at) < NADE_NEAR:
			return true
	return false
static var entries_together: = 0
static var entries_short: = 0







static var door_stand_on: bool = not UserArgs.args.has("--olddoorprone")
const DOOR_STAND_R: = 9.0


func door_holds(p: Vector3) -> bool:
	if not door_stand_on:
		return false
	var st: int = breach
	if st < int(Breach.STACK) or st > int(Breach.ENTRY):
		return false
	var at: Vector3 = breach_at
	if at == Vector3.INF:
		return false
	var dx: float = p.x - at.x
	var dz: float = p.z - at.z
	return dx * dx + dz * dz < DOOR_STAND_R * DOOR_STAND_R







static var door_rescue_on: bool = not UserArgs.args.has("--olddoorrescue")
static var door_waits: = 0


func _enter_stage(s: int) -> void :
	if s == Breach.FRAG:
		_frag_out = false
	if s == Breach.APPROACH or s == Breach.STACK:
		_frags_thrown = 0
		_wall_t = -1.0
		_frag_first_t = 0.0
		_team_up_t = -1.0
		_frag_bys.clear()
		_toss_duds.clear()
		_dud_at.clear()
		_thrower = null
		_thrower_at = Vector3.INF
		_thrower_t = -1.0
	breach = s
	_breach_since = _now()
	_plan_at = _now()
	if game != null and leader != null and is_instance_valid(leader):
		game.on_sound(leader.body, leader.body.global_position, Game.Sfx.RADIO)

















static var wall_stack_on: bool = not UserArgs.args.has("--oldstack")
const STACK_OFF: = 0.92
const STACK_JAMB: = 0.3
const STACK_GAP: = 0.95


const WINDOW_ARM: = 2.4
const WINDOW_REACH: = 9.5

const HELD_R: = 8.0
var _door_key: = Vector3.INF
var _door: = {}

static var file_stacks: = 0
static var window_frags: = 0
static var held_frags: = 0
static var jamb_frags: = 0





func _door_frame() -> Dictionary:
	if _door_key == breach_at:
		return _door
	_door_key = breach_at
	_door = {}
	if not wall_stack_on or block_clear != null or breach_at == Vector3.INF or game == null\
	or game.get("arena") == null or game.arena == null:
		return _door
	var into: Vector3 = breach_into if breach_into != Vector3.INF else cmd_at
	var b = game.arena.building_at(into, 0.6)


	if b == null or b.fallen or (b.get("hall") != null and not shed_stack_on):
		return _door
	var best = null
	var best_d: = 2.8
	var doors: Array = b.doors if not (b.doors as Array).is_empty() else b.entries()
	for o in doors:
		var d: = Vector2(o.pos.x - breach_at.x, o.pos.z - breach_at.z).length()
		if d < best_d:
			best_d = d
			best = o
	if best == null:
		return _door
	var out: Vector3 = best.normal
	out.y = 0.0
	if out.length() < 0.5:
		return _door
	out = out.normalized()
	var side0: = Vector3( - out.z, 0.0, out.x)
	var half: = 1.2
	if int(best.head_id) >= 0 and int(best.head_id) < game.arena.boxes.size():
		var hs: Vector3 = game.arena.boxes[int(best.head_id)].size
		half = maxf(hs.x, hs.z) * 0.5
	var c: = Vector3(best.pos.x, breach_at.y, best.pos.z)

	var sg: = 1.0 if (centre() - c).dot(side0) >= 0.0 else -1.0
	var first: = half + STACK_JAMB + STACK_GAP + 0.6
	var near: = [INF, INF]
	for o in b.windows:
		var rel: Vector3 = Vector3(o.pos.x, c.y, o.pos.z) - c
		if absf(rel.dot(out)) > 0.8:
			continue
		var along: = rel.dot(side0)
		var idx: = 0 if along > 0.0 else 1
		near[idx] = minf(near[idx], absf(along) - BuildingGen.WINDOW_W * 0.5)
	var mine: = 0 if sg > 0.0 else 1
	if float(near[mine]) < first and float(near[1 - mine]) >= first:
		sg = - sg
	var side: = side0 * sg

	var n: = 0
	for i in 8:
		var q: = c + side * (half + STACK_JAMB + STACK_GAP * float(i)) + out * STACK_OFF
		if game.get("map") == null or game.map == null or game.map.is_solid_world(q)\
		or (game.arena.building_at(q, 0.0) != null):
			break
		n += 1
	if n < 2:
		return _door


	var nb: = 0
	var other: = 1 if sg > 0.0 else 0
	if float(near[other]) >= first:
		for i in 8:
			var qb: = c - side * (half + STACK_JAMB + STACK_GAP * float(i)) + out * STACK_OFF
			if game.map.is_solid_world(qb) or game.arena.building_at(qb, 0.0) != null:
				break
			nb += 1
	_door = {"c": c, "out": out, "side": side, "half": half, "b": b, "n": n, "nb": nb}
	file_stacks += 1
	return _door



func _file_place(f: Dictionary, i: int) -> Vector3:
	var k: int = mini(i, int(f.n) - 1)
	var back: float = maxf(float(i - k), 0.0) * 0.5
	return (f.c as Vector3) + (f.side as Vector3) * (float(f.half) + STACK_JAMB + STACK_GAP * float(k))\
	+ (f.out as Vector3) * (STACK_OFF + back)



func _door_hole(f: Dictionary):
	if f.has("hole"):
		return f.hole
	var got = null
	for h in DirectBreach.holes_of(f.b):
		if h.door and int(h.storey) == 0 and Vector2(h.pos.x - (f.c as Vector3).x, h.pos.z - (f.c as Vector3).z).length() < 1.2:
			got = h
			break
	f["hole"] = got
	return got



func _file_place_b(f: Dictionary, i: int) -> Vector3:
	return (f.c as Vector3) - (f.side as Vector3) * (float(f.half) + STACK_JAMB + STACK_GAP * float(i))\
	+ (f.out as Vector3) * STACK_OFF



















static var team_stack_on: bool = not UserArgs.args.has("--oldfile")
static var shed_stack_on: bool = not UserArgs.args.has("--oldshedstack")
const STACK_TEAM: = 4

const STACK_REST_GAP: = 2
static var team_stacks: = 0
static var split_stacks: = 0





func _stack_order(ranked: Array, f: Dictionary) -> Array:
	var team: Array = f.get("team", [])
	var keep: bool = not team.is_empty() and team.size() == mini(STACK_TEAM, ranked.size())
	for m in team:
		if not ranked.has(m):
			keep = false
	if not keep:






		var need_not: Array = []
		var would_cross: Array = []
		var nb_room: int = int(f.get("nb", 0))
		for m in ranked:
			var relc: Vector3 = m.body.global_position - (f.c as Vector3)
			if relc.dot(f.side as Vector3) < -0.4 and nb_room < 2:
				would_cross.append(m)
			else:
				need_not.append(m)
		var four: Array = (need_not + would_cross).slice(0, mini(STACK_TEAM, ranked.size()))
		var a_side: Array = []
		var b_side: Array = []
		for m in four:
			var rel: Vector3 = m.body.global_position - (f.c as Vector3)



			if int(f.get("nb", 0)) >= 2 and rel.dot(f.side as Vector3) < -0.4 and b_side.size() < int(f.get("nb", 0)):
				b_side.append(m)
			else:
				a_side.append(m)
		if a_side.is_empty():

			a_side = b_side
			b_side = []
			f["side"] = - (f.side as Vector3)
			f["n"] = int(f.get("nb", 2))
			f["nb"] = 0
		var split: bool = not b_side.is_empty()
		team = [a_side[0]]
		if split:
			team.append(b_side[0])
		for j in range(1, a_side.size()):
			team.append(a_side[j])
		for j in range(1, b_side.size()):
			team.append(b_side[j])
		var places: = {}
		for j in a_side.size():
			places[a_side[j]] = _file_place(f, j)
		for j in b_side.size():
			places[b_side[j]] = _file_place_b(f, j)
		f["team"] = team
		f["places"] = places
		f["split"] = split
		team_stacks += 1
		if split:
			split_stacks += 1






	var extra: Dictionary = f.get("extra", {})
	var used: = [0, 0, 0]
	for m in extra:
		if ranked.has(m):
			used[int(extra[m][1])] += 1
	var on_a: = 0
	var on_b: = 0
	var pl: Dictionary = f.get("places", {})
	for m in team:
		if pl.has(m):
			if ((pl[m] as Vector3) - (f.c as Vector3)).dot(f.side as Vector3) > 0.0:
				on_a += 1
			else:
				on_b += 1
	for m in ranked:
		if team.has(m) or extra.has(m):
			continue
		var rel2: Vector3 = m.body.global_position - (f.c as Vector3)
		var b_first: bool = rel2.dot(f.side as Vector3) < 0.0
		for pass_i in 2:
			var use_b: bool = b_first if pass_i == 0 else not b_first

			if pass_i == 1:
				break

			var idx: int = (on_b if use_b else on_a) + STACK_REST_GAP + int(used[1 if use_b else 0]) * 2
			if idx < int(f.get("nb" if use_b else "n", 0)):
				extra[m] = [_file_place_b(f, idx) if use_b else _file_place(f, idx), 1 if use_b else 0]
				used[1 if use_b else 0] += 1


	if window_man_on and not f.has("wpost"):
		f["wpost"] = {}
		var into_w: Vector3 = breach_into if breach_into != Vector3.INF else cmd_at
		if _held_inside(into_w):
			var post: Dictionary = _window_post(f, into_w)
			if not post.is_empty():
				var wm = null
				var wm_d: = INF
				for m in ranked:
					if team.has(m) or m.body.grenades <= 0 or m.direct_on:
						continue
					var dd: float = m.body.global_position.distance_to(post.at)
					if dd < wm_d:
						wm_d = dd
						wm = m
				if wm != null:
					f["wpost"] = post
					f["wman"] = wm
					extra[wm] = [post.at, 2]
					window_men += 1
	f["extra"] = extra
	var out: Array = team.duplicate()
	for m in ranked:
		if not team.has(m):
			out.append(m)
	return out












static var window_man_on: bool = UserArgs.args.has("--windowman")
static var window_men: = 0
static var window_man_frags: = 0

const WINDOW_SIDE: = 0.55
const WINDOW_OFF: = 0.75

const WINDOW_WALK: = 18.0



func _window_post(f: Dictionary, into: Vector3) -> Dictionary:
	if game == null or game.get("map") == null or game.map == null:
		return {}
	var b = f.b
	var c: Vector3 = f.c
	var out: Vector3 = f.out

	var room = null
	for r in b.rooms:
		if (r.rect as Rect2).grow(0.2).has_point(Vector2(into.x, into.z)):
			room = r
			break
	var best: = {}
	var best_d: = WINDOW_WALK
	var from: Vector3 = centre()
	for o in b.windows:
		var n: Vector3 = o.normal
		n.y = 0.0
		if n.length() < 0.5:
			continue
		n = n.normalized()

		if n.dot(out) > 0.7:
			continue
		var wc: = Vector3(o.pos.x, c.y, o.pos.z)
		if room != null and not (room.rect as Rect2).grow(0.5).has_point(Vector2(wc.x - n.x * 0.9, wc.z - n.z * 0.9)):
			continue
		var along: = Vector3( - n.z, 0.0, n.x)
		for sg: float in [1.0, -1.0]:
			var at: Vector3 = wc + along * sg * (BuildingGen.WINDOW_W * 0.5 + WINDOW_SIDE) + n * WINDOW_OFF
			if game.map.is_solid_world(at) or game.arena.building_at(at, 0.0) != null:
				continue
			var d: float = from.distance_to(at)
			if d < best_d:
				best_d = d
				best = {"at": at, "win": o}
	return best





func _held_inside(into: Vector3) -> bool:



	if DOOR_BOWL.held_any(self, into):
		return true
	if not wall_stack_on or game == null or game.get("soldiers") == null:
		return false
	var b = game.arena.building_at(into, 0.6) if game.get("arena") != null and game.arena != null else null
	for e in game.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == team:
			continue
		var p: Vector3 = e.global_position
		if absf(p.y - into.y) > 1.6 or Vector2(p.x - into.x, p.z - into.z).length() > HELD_R:
			continue
		if b == null or b.contains(p):
			return true
	return false






func _stack_wait() -> Vector3:
	var f: = _door_frame()
	if not f.is_empty():
		return _file_place(f, 4)
	var out: = (breach_at - breach_into)
	out.y = 0.0
	if out.length() < 0.05:
		out = Vector3(1, 0, 0)
	out = out.normalized()
	var side: = Vector3( - out.z, 0.0, out.x)
	var c: = centre() - breach_at
	var sg: = 1.0 if c.dot(side) >= 0.0 else -1.0


	return breach_at + side * sg * 2.3 + out * 0.25



func _stack_posts() -> Array:
	if block_clear != null:
		return block_clear.stack_posts(self)

	var f: = _door_frame()
	if not f.is_empty():
		var tm: Array = f.get("team", [])
		if team_stack_on and tm.size() >= 2 and f.has("places"):
			return [f.places[tm[0]], f.places[tm[1]]]
		return [_file_place(f, 0), _file_place(f, 1)]
	var out: = (breach_at - breach_into)
	out.y = 0.0
	if out.length() < 0.05:
		out = Vector3(1, 0, 0)
	out = out.normalized()
	var side: = Vector3( - out.z, 0.0, out.x)
	var at: = breach_at
	return [at + side * 1.15, at - side * 1.15]




func _stack_pair(live: Array) -> Array:
	var ranked: = live.duplicate()
	ranked.sort_custom( func(a, b):
		return a.body.global_position.distance_squared_to(breach_at)\
		< b.body.global_position.distance_squared_to(breach_at))
	if team_stack_on and block_clear == null:
		var f: = _door_frame()
		if not f.is_empty():
			return _stack_order(ranked, f)
	return ranked






func _post_stack(live: Array) -> void :
	var posts: = _stack_posts()
	var ranked: = _stack_pair(live)
	var behind: = _stack_behind()
	for i in ranked.size():
		var m = ranked[i]
		if i < 2:
			orders[m] = Order.BASE_OF_FIRE
			m.peek_post = posts[i]
			m.peek_through = breach_into
			m.peek_side = _lean_to_door(posts[i], breach_into, i == 0)
			m.stack_at = Vector3.INF
		else:



			orders[m] = Order.MANOEUVRE
			m.peek_post = Vector3.INF
			m.peek_through = Vector3.INF
			m.stack_at = behind[i - 2] if i - 2 < behind.size()\
			and SQUAD_DRILL.fx_on else Vector3.INF


			if team_stack_on and block_clear == null and i >= STACK_TEAM and not _door_frame().is_empty():
				var ex: Dictionary = _door_frame().get("extra", {})
				if ex.has(m):
					m.stack_at = ex[m][0]
				else:
					orders[m] = Order.BASE_OF_FIRE
					m.stack_at = Vector3.INF

			if _cross_support and block_clear == null and i >= STACK_TEAM:
				orders[m] = Order.BASE_OF_FIRE
				m.stack_at = Vector3.INF




func _stack_behind() -> Array:
	if block_clear != null:
		return block_clear.stack_behind(self)

	var f: = _door_frame()
	if not f.is_empty():
		if team_stack_on:

			var tm: Array = f.get("team", [])
			var out4: Array = []
			for j in range(2, tm.size()):
				out4.append(f.places[tm[j]])
			return out4
		return [_file_place(f, 2), _file_place(f, 3), _file_place(f, 4), _file_place(f, 5), _file_place(f, 6), 
			_file_place(f, 7)]
	var out: = (breach_at - breach_into)
	out.y = 0.0
	if out.length() < 0.05:
		out = Vector3(1, 0, 0)
	out = out.normalized()
	var side: = Vector3( - out.z, 0.0, out.x)
	var at: = breach_at
	return [at + side * 1.95 + out * 0.15, at - side * 1.95 + out * 0.15]




func _lean_to_door(post: Vector3, through: Vector3, old: bool) -> bool:
	var f: = _door_frame()
	if f.is_empty():
		return old
	var to: = through - post
	to.y = 0.0
	if to.length() < 0.05:
		return old
	to = to.normalized()
	return Vector3( - to.z, 0.0, to.x).dot( - (f.side as Vector3)) > 0.0


func _stack_formed(live: Array) -> bool:
	var posts: = _stack_posts()
	var ranked: = _stack_pair(live)
	var n: = mini(2, ranked.size())
	for i in n:
		if ranked[i].body.global_position.distance_to(posts[i]) > 1.8:
			return false



	var last: int = ranked.size()
	if team_stack_on and block_clear == null and not _door_frame().is_empty():
		last = mini(last, STACK_TEAM)


	elif block_clear != null and block_clear.get_script() == HOUSE_CLEAR and preload("res://scripts/ai/cqb_home.gd").pair_on:
		last = mini(last, preload("res://scripts/ai/cqb_home.gd").PAIR_STACK)
	for i in range(2, last):
		var m = ranked[i]
		if m.stack_at != Vector3.INF and m.body.global_position.distance_to(m.stack_at) > 1.6:
			return false
	return n > 0





func _hold_peek(live: Array, into: Vector3) -> void :
	var posts: = _stack_posts()
	var ranked: = _stack_pair(live)
	for i in ranked.size():
		var m = ranked[i]
		orders[m] = Order.BASE_OF_FIRE
		if i < 2:
			m.peek_through = into
			m.peek_post = posts[i]
			m.peek_side = _lean_to_door(posts[i], into, i == 0)
		else:
			m.peek_through = Vector3.INF
			m.peek_post = Vector3.INF


func _clear_peek(live: Array) -> void :
	for m in live:
		m.peek_through = Vector3.INF
		m.peek_post = Vector3.INF
		m.stack_at = Vector3.INF




func _enemy_inside(into: Vector3) -> bool:
	var now: = _now()


	if block_clear != null:
		return block_clear.enemy_near(self, into, now)
	for id in known:
		var k: Dictionary = known[id]
		if now - k.time > 8.0:
			continue
		if k.pos.distance_to(into) < 9.0:
			return true
	return false


func _can_frag(live: Array, into: Vector3) -> bool:


	if block_clear != null and DOOR_BOWL.on and bool(block_clear.step.get("heard", false)):
		for m in live:
			if m.body.nades_ready() > 0 and not m.body.throwing:
				return true
	var at: = _frag_point(into)
	for m in live:
		if m.body.grenades > 0 and not m.body.throwing and m.body.can_throw_to(at):
			return true

	return not _door_frame().is_empty() and _held_inside(into)





func _frag_point(into: Vector3) -> Vector3:

	if block_clear != null:
		return block_clear.frag_point(self, into, breach_at, _now())
	return into + (into - breach_at).normalized() * 1.2



static var frag_trace: bool = UserArgs.args.has("--fragtrace")
static var _frag_traced: = 0


func _frag_note(m, why: String, at: Vector3) -> void :
	if not frag_trace or _frag_traced >= 60:
		return
	_frag_traced += 1
	print("[fragtrace] %.1f s %s man %d, %.1f m from the room's point: %s (grenades %d, stage %s)" % [_now(), name, 
		members.find(m), m.body.global_position.distance_to(at), why, m.body.grenades, Breach.keys()[breach]])



func _throw_in(live: Array, into: Vector3) -> bool:


	if DOOR_BOWL.hold_first(self, live):
		return false


	if preload("res://scripts/ai/cqb_home.gd").door_shut(self):
		return false
	var was: Array = []
	for m in live:
		if m.body != null and m.body.throwing:
			was.append(m)
	if not _throw_in_how(live, into):
		return false

	for m in live:
		if m.body != null and m.body.throwing and not was.has(m):
			_frag_bys.append([m, int(m.body.nades_all())])
			break
	return true








static var dud_check_on: bool = not UserArgs.args.has("--oldfragcount")

const JAMB_AT: = 0.8
static var frag_duds: = 0
var _frag_bys: Array = []
var _toss_duds: Array = []
var _dud_at: = {}












static var hole_throw_on: bool = not UserArgs.args.has("--oldholethrow")

const DUD_PLACE: = 0.6
static var door_frags: = 0
static var hole_asks_no_arc: = 0













static var hole_aim_on: bool = not UserArgs.args.has("--oldholeaim")
const AIM_INSET: = 0.35
const AIM_OUT: = 0.15


const AIM_FRAME_REACH: = 1.1
static var aim_tosses: = 0



func _hole_aim(stand: Vector3, hole) -> Vector3:
	var along: Vector3 = hole.along
	var n: Vector3 = hole.normal
	var rel: = Vector3(stand.x - float(hole.pos.x), 0.0, stand.z - float(hole.pos.z))
	var span: float = maxf(float(hole.w) * 0.5 - AIM_INSET, 0.1)
	return Vector3(float(hole.pos.x), stand.y, float(hole.pos.z)) + along * clampf(rel.dot(along), - span, span) + n * AIM_OUT




func _hole_hand(stand: Vector3, hole) -> Vector3:
	var aim: Vector3 = _hole_aim(stand, hole)
	var d: = Vector3(aim.x - stand.x, 0.0, aim.z - stand.z)
	var dir: Vector3 = d.normalized() if d.length_squared() > 0.01 else - (hole.normal as Vector3)
	var flat: float = Vector2(float(hole.pos.x) - stand.x, float(hole.pos.z) - stand.z).length()
	if DirectBreach.tosses(flat, hole):
		return stand + Vector3.UP * Soldier.TOSS_RELEASE_H + dir * Soldier.TOSS_RELEASE_OUT
	return stand + Vector3.UP * Soldier.THROW_RELEASE_H + dir * Soldier.THROW_RELEASE_OUT





func _arc_from(space, stand: Vector3, hole) -> bool:

	if hole_aim_on:
		var hand: Vector3 = _hole_hand(stand, hole)
		return DirectBreach.arc_through(space, hand, hole, Grenade.THROW_CAP, 
			DirectBreach.need(hand.distance_to(hole.middle()))) != Vector3.ZERO
	var h1: Vector3 = DirectBreach.hand_at(stand, hole)
	if DirectBreach.arc_through(space, h1, hole, Grenade.THROW_CAP, DirectBreach.need(h1.distance_to(hole.middle()))) == Vector3.ZERO:
		return false
	var to: Vector3 = hole.inside(2.3)
	var d: = Vector3(to.x - stand.x, 0.0, to.z - stand.z)
	var dir: Vector3 = d.normalized() if d.length_squared() > 0.01 else - (hole.normal as Vector3)
	var flat: float = Vector2(hole.pos.x - stand.x, hole.pos.z - stand.z).length()
	var h2: Vector3 = stand + Vector3.UP * Soldier.TOSS_RELEASE_H + dir * Soldier.TOSS_RELEASE_OUT\
	if DirectBreach.tosses(flat, hole) else stand + Vector3.UP * Soldier.THROW_RELEASE_H + dir * Soldier.THROW_RELEASE_OUT
	return DirectBreach.arc_through(space, h2, hole, Grenade.THROW_CAP, DirectBreach.need(h2.distance_to(hole.middle()))) != Vector3.ZERO











static var thrower_on: bool = UserArgs.args.has("--thrower")
static var throwers_posted: = 0
const THROWER_AFTER: = 1.0
const THROWER_WAIT: = 6.5
var _thrower = null
var _thrower_at: = Vector3.INF
var _thrower_t: = -1.0



func _thrower_stand(hole, sg: float, y: float) -> Vector3:
	if game == null or game.get("map") == null or game.map == null or game.get("arena") == null:
		return Vector3.INF
	var space = get_tree().root.get_world_3d().direct_space_state
	var along: Vector3 = hole.along
	var n: Vector3 = hole.normal
	var base: = Vector3(hole.pos.x, y, hole.pos.z)

	for a_off: float in [1.0, 0.6, 0.2, -0.2]:
		for out: float in [1.4, 2.0, 2.6, 3.2]:
			var at: Vector3 = base + along * sg * (float(hole.w) * 0.5 + a_off) + n * out
			if game.map.is_solid_world(at) or game.arena.building_at(at, 0.0) != null:
				continue
			if _arc_from(space, at, hole):
				return at
	return Vector3.INF



func _post_thrower(live: Array, f: Dictionary) -> bool:
	var hole = _door_hole(f)
	if hole == null:
		return false
	var tm: Array = f.get("team", [])
	var jambs: Array = [tm[0]] if not tm.is_empty() else []
	if bool(f.get("split", false)) and tm.size() > 1:
		jambs.append(tm[1])
	var best = null
	var best_at: = Vector3.INF
	var best_d: = INF
	for pass_i in 2:
		for m in live:
			if m.body == null or m.body.grenades <= 0 or m.direct_on or m.body.throwing:
				continue

			if (pass_i == 0) == jambs.has(m):
				continue
			var rel: Vector3 = m.body.global_position - (hole.pos as Vector3)
			if rel.length() > 9.0:
				continue
			var sg: = 1.0 if rel.dot(hole.along as Vector3) >= 0.0 else -1.0
			var key: String = "tstand+" if sg > 0.0 else "tstand-"
			if not f.has(key):
				f[key] = _thrower_stand(hole, sg, breach_at.y)
			var at: Vector3 = f[key]
			if at == Vector3.INF:
				_frag_note(m, "no stand on his side of the door has the arc", hole.inside(2.3))
				continue
			var d: float = m.body.global_position.distance_to(at)
			if d < best_d:
				best_d = d
				best = m
				best_at = at
		if best != null:
			break
	if best == null:
		return false
	_thrower = best
	_thrower_at = best_at
	_thrower_t = _now()
	throwers_posted += 1
	_frag_note(best, "STEPS OUT to the stand for his throw", best_at)
	return true



func _hole_at(b, at: Vector3, door: bool):
	for h in DirectBreach.holes_of(b):
		if bool(h.door) == door and int(h.storey) == 0\
		and Vector2(h.pos.x - at.x, h.pos.z - at.z).length() < 0.9:
			return h
	return null



func _hole_throw(m, hole, reach: float) -> bool:
	var sb = m.body
	if sb == null or sb.grenades <= 0 or sb.throwing or sb.downed or sb.dead:
		return false
	if _dud_at.has(m) and sb.global_position.distance_to(_dud_at[m]) < DUD_PLACE:
		return false
	var flat: = Vector3(hole.pos.x, sb.global_position.y, hole.pos.z)
	var rel: Vector3 = sb.global_position - flat
	rel.y = 0.0

	if rel.length() > reach or rel.dot(hole.normal as Vector3) < 0.2:
		return false
	if sb.is_moving():
		_frag_note(m, "in reach of the %s but on the move" % ("door" if hole.door else "window"), hole.inside(2.3))
		return false

	if hole_aim_on and sb.prone != null and sb.prone.active():
		_frag_note(m, "in reach of the %s but lying down" % ("door" if hole.door else "window"), hole.inside(2.3))
		return false





	var style: int = Soldier.TossStyle.SHORT if DirectBreach.tosses(rel.length(), hole) else Soldier.TossStyle.NONE
	var space = sb.get_world_3d().direct_space_state
	if not _arc_from(space, sb.global_position, hole):
		hole_asks_no_arc += 1
		_frag_note(m, "no arc through the %s that clears its frame from %.1f m out, %.1f m along" % ["door" if hole.door else "window", 
			rel.dot(hole.normal as Vector3), rel.dot(hole.along as Vector3)], hole.inside(2.3))
		return false

	var at: Vector3 = hole.inside(2.3)
	var frame: = Vector3.ZERO
	if hole_aim_on:
		at = _hole_aim(sb.global_position, hole)
		if style == Soldier.TossStyle.SHORT and bool(hole.door):
			var right: Vector3 = ( - (hole.normal as Vector3)).cross(Vector3.UP).normalized()
			var lat: float = rel.dot(right)
			var edge: float = float(hole.w) * 0.5
			if lat < - edge and lat > - (edge + AIM_FRAME_REACH) and rel.dot(hole.normal as Vector3) < AIM_FRAME_REACH:
				style = Soldier.TossStyle.CORNER
				frame = (hole.pos as Vector3) - right * (edge + 0.06) + (hole.normal as Vector3) * 0.03 + Vector3.UP * 1.3
	sb.toss_style = style
	sb.toss_frame = frame
	sb.throw_through = hole
	sb.throw_pin = true
	var to_at: = Vector3(at.x - sb.global_position.x, 0.0, at.z - sb.global_position.z)
	if hole_aim_on and to_at.length() > 0.05:
		sb.face(to_at.normalized())
	elif rel.length() > 0.05:
		sb.face( - rel.normalized())
	if sb.start_throw(at):
		if hole_aim_on:
			aim_tosses += 1
		return true
	sb.toss_style = Soldier.TossStyle.NONE
	sb.toss_frame = Vector3.ZERO
	sb.throw_through = null
	sb.throw_pin = false
	return false


func _frag_duds() -> int:
	if not dud_check_on or _frag_bys.is_empty():
		return 0
	var duds: = 0
	var keep: Array = []
	for pair: Array in _frag_bys:
		var m = pair[0]
		if not is_instance_valid(m) or m.body == null or m.body.dead or m.body.downed:



			if preload("res://scripts/ai/cqb_kick.gd").storm_on and is_instance_valid(m) and m.body != null\
			and int(m.body.nades_all()) >= int(pair[1]):
				duds += 1
			continue
		if m.body.throwing:
			keep.append(pair)
			continue
		if int(m.body.nades_all()) >= int(pair[1]):
			duds += 1

			if not _toss_duds.has(m):
				_toss_duds.append(m)


			_dud_at[m] = m.body.global_position
	_frag_bys = keep
	frag_duds += duds
	return duds


func _throw_in_how(live: Array, into: Vector3) -> bool:


	var f: = _door_frame()



	if hole_throw_on and not f.is_empty() and block_clear == null:



		if _frags_thrown == 0:
			var bowl_h = _door_hole(f)
			var bowler = DOOR_BOWL.at_hole(self, live, f, bowl_h)
			if bowler != null:
				door_frags += 1
				_frag_note(bowler, "BOWLS it low through the door", bowl_h.inside(2.3))
				return true
		var c0: Vector3 = f.c
		var out0: Vector3 = f.out
		var side_a: = Vector3( - out0.z, 0.0, out0.x)
		var wp0: Dictionary = f.get("wpost", {})
		var wman0 = f.get("wman")
		if window_man_on and not wp0.is_empty() and wman0 != null and live.has(wman0):
			var wh = _hole_at(f.b, wp0.win.pos, false)
			if wh != null and _hole_throw(wman0, wh, WINDOW_ARM + 0.6):
				window_frags += 1
				window_man_frags += 1
				_frag_note(wman0, "THROWS through his window on another wall", wh.inside(2.3))
				return true
		for o in f.b.windows:
			var wc0: = Vector3(o.pos.x, c0.y, o.pos.z)
			var rel0: Vector3 = wc0 - c0
			if absf(rel0.dot(out0)) > 0.8 or absf(rel0.dot(side_a)) > WINDOW_REACH:
				continue
			var oh = _hole_at(f.b, o.pos, false)
			if oh == null:
				continue
			for m in live:

				if m.peek_post != Vector3.INF and m.peek_post.distance_to(_file_place(f, 0)) < 0.3:
					continue
				if _hole_throw(m, oh, WINDOW_ARM + 0.6):
					window_frags += 1
					_frag_note(m, "THROWS through a window", oh.inside(2.3))
					return true
		var dh = _door_hole(f)
		if dh != null:


			var bowler2 = DOOR_BOWL.at_hole(self, live, f, dh)
			if bowler2 != null:
				door_frags += 1
				_frag_note(bowler2, "BOWLS it low through the door", dh.inside(2.3))
				return true
			var order: Array = []

			if _thrower != null and live.has(_thrower):
				order.append(_thrower)
			for m in f.get("team", []):
				if live.has(m) and not order.has(m):
					order.append(m)
			var others: Array = live.filter( func(m): return not order.has(m))
			others.sort_custom( func(x, y): return x.body.global_position.distance_squared_to(dh.pos)\
			< y.body.global_position.distance_squared_to(dh.pos))
			for m in order + others:
				if _hole_throw(m, dh, ROOM_THROW_R):
					door_frags += 1
					_frag_note(m, "THROWS through the door", dh.inside(2.3))
					return true
	if not f.is_empty():
		var c: Vector3 = f.c
		var out: Vector3 = f.out
		var side0: = Vector3( - out.z, 0.0, out.x)

		var wp: Dictionary = f.get("wpost", {})
		var wman = f.get("wman")
		if window_man_on and not wp.is_empty() and wman != null and live.has(wman) and wman.body.grenades > 0\
		and not wman.body.throwing:
			var wn: Vector3 = wp.win.normal
			wn.y = 0.0
			wn = wn.normalized()
			var wc2: = Vector3(wp.win.pos.x, c.y, wp.win.pos.z)
			var fr: Vector3 = wman.body.global_position - wc2
			fr.y = 0.0
			if fr.dot(wn) > 0.15 and fr.length() <= WINDOW_ARM:
				var al: = Vector3( - wn.z, 0.0, wn.x)
				var sgn2: = 1.0 if fr.dot(al) >= 0.0 else -1.0
				var tgt: = wc2 - wn * 2.4 - al * sgn2 * 1.2
				tgt.y = into.y
				if _lands_in(wman, tgt) and wman.body.start_throw(tgt):
					window_frags += 1
					window_man_frags += 1
					_frag_note(wman, "THROWS through his window on another wall", tgt)
					return true
		for o in f.b.windows:
			var wc: = Vector3(o.pos.x, c.y, o.pos.z)
			var rel: Vector3 = wc - c
			if absf(rel.dot(out)) > 0.8 or absf(rel.dot(side0)) > WINDOW_REACH:
				continue
			for m in live:

				if m.body.grenades <= 0 or m.body.throwing\
				or (m.peek_post != Vector3.INF and m.peek_post.distance_to(_file_place(f, 0)) < 0.3):
					continue
				var from: Vector3 = m.body.global_position - wc
				from.y = 0.0
				if from.dot(out) < 0.15 or from.length() > WINDOW_ARM:
					continue
				var sgn: = 1.0 if from.dot(side0) >= 0.0 else -1.0
				var target: = wc - out * 2.4 - side0 * sgn * 1.2
				target.y = into.y
				if _lands_in(m, target) and m.body.start_throw(target):
					window_frags += 1
					_frag_note(m, "THROWS through a window", target)
					return true




		var hole = _door_hole(f)
		if hole != null:
			var right: Vector3 = ( - (hole.normal as Vector3)).cross(Vector3.UP).normalized()
			var tm: Array = f.get("team", [])
			var jambs: Array = []
			if not tm.is_empty():
				jambs.append(tm[0])
				if bool(f.get("split", false)) and tm.size() > 1:
					jambs.append(tm[1])
			else:
				for m in live:
					if m.peek_post != Vector3.INF and m.peek_post.distance_to(_file_place(f, 0)) < 0.5:
						jambs.append(m)


			var pl_j: Dictionary = f.get("places", {})
			jambs = jambs.filter( func(m): return live.has(m) and m.body.global_position.distance_to(hole.pos) < 3.2\
			and ( not dud_check_on or ( not m.body.is_moving()\
			and ( not pl_j.has(m) or m.body.global_position.distance_to(pl_j[m]) < JAMB_AT))))
			jambs.sort_custom( func(x, y): return (x.body.global_position - (hole.pos as Vector3)).dot(right)\
			< (y.body.global_position - (hole.pos as Vector3)).dot(right))
			for m in jambs:
				var sb = m.body
				if sb.grenades <= 0 or sb.throwing or _toss_duds.has(m):
					continue
				var sgn: = -1.0 if (sb.global_position - (hole.pos as Vector3)).dot(right) < 0.0 else 1.0
				sb.toss_style = Soldier.TossStyle.CORNER
				sb.toss_frame = (hole.pos as Vector3) + right * sgn * (float(hole.w) * 0.5 + 0.06)\
				+ (hole.normal as Vector3) * 0.03 + Vector3.UP * 1.3
				sb.throw_through = hole
				sb.throw_pin = true
				if sb.start_throw(hole.inside(2.4)):
					jamb_frags += 1
					_frag_note(m, "TOSSES round the frame", hole.inside(2.4))
					return true
				_frag_note(m, "at the jamb, his body refused the toss", hole.inside(2.4))
				sb.toss_style = Soldier.TossStyle.NONE
				sb.toss_frame = Vector3.ZERO
				sb.throw_through = null
				sb.throw_pin = false


	if block_clear != null:
		var bowler3 = DOOR_BOWL.at_step(self, live, into, _frag_point(into))
		if bowler3 != null:
			_frag_note(bowler3, "BOWLS it low through the inner doorway", into)
			return true
	var at: = _frag_point(into)
	for m in live:



		if m.body.grenades <= 0 or m.body.throwing\
		or (m.peek_through != Vector3.INF and block_clear == null and not (frag_first_on and breach == Breach.STACK)):
			_frag_note(m, "none to throw" if m.body.grenades <= 0 else ("throwing" if m.body.throwing else "he is the man on the frame"), at)
			continue







		if _dud_at.has(m) and m.body.global_position.distance_to(_dud_at[m]) < DUD_PLACE:
			_frag_note(m, "his last throw from here never left his hand", at)
			continue
		if room_throw_on and block_clear == null and breach != Breach.NONE\
		and (m.body.global_position.distance_to(at) > ROOM_THROW_R or m.body.is_moving()):
			_frag_note(m, "too far from the room or on the move: no throw from the yard", at)
			continue
		if not _lands_in(m, at):
			_frag_note(m, "no arc that lands in the room from where he stands", at)
			continue
		if m.body.start_throw(at):
			_frag_note(m, "THROWS into the room", at)
			return true
		_frag_note(m, "his body refused the throw (ducking, prone, his gun in his hands' way)", at)
	return false






static var room_throw_on: bool = not UserArgs.args.has("--oldroomthrow")
static var throws_refused_outside: = 0

const ROOM_THROW_R: = 8.0


func _lands_in(m, at: Vector3) -> bool:
	var land: Vector3 = m.body.predict_throw(at)
	if land == Vector3.INF or land.distance_to(at) > Grenade.THROW_ACCURACY:
		return false
	if not room_throw_on or block_clear != null or game == null or game.get("arena") == null or game.arena == null:
		return true
	var bb = game.arena.building_at(at, 0.6)
	if bb == null or bb.contains(land, -0.25):
		return true
	throws_refused_outside += 1
	return false


func _mostly_inside(into: Vector3) -> bool:

	if block_clear != null:
		return block_clear.arrived(alive(), into)
	if game == null or game.arena == null:
		return false
	var b = game.arena.building_at(into)
	if b == null:
		return centre().distance_to(into) < 3.0
	var n: = 0
	var live: = alive()
	for m in live:
		if b.contains(m.body.global_position):
			n += 1




	return live.size() > 0 and n >= maxi(1, int(ceil(live.size() * 0.4)))
























static var commit_on: bool = not UserArgs.args.has("--oldtrenchcommit")

static var flanks_kept: = 0























static var trench_bound_on: bool = not UserArgs.args.has("--oldtrenchbound")
const TRENCH_BOUND_M: = 14.0
const TRENCH_BOUND_SHORT: = 12.0









static var trench_bounds: = 0
static var trench_kept: = 0
var _fat_at: = -99.0
var _fat: = false
var _fat_enemy: = Vector3.INF
var _fat_sys: = -1



func fights_along_trench(live: Array) -> bool:
	if not trench_bound_on or game == null or game.get("trench") == null or game.trench.runs == null:
		return false
	var now: = _now()
	if now - _fat_at < 0.5:
		return _fat
	_fat_at = now
	_fat = false
	_fat_enemy = Vector3.INF
	_fat_sys = -1
	var n: = 0
	var at: = Vector3.ZERO
	var total: = 0
	for m in live:
		if not is_instance_valid(m) or m.body == null:
			continue
		total += 1
		if m.in_trench():
			n += 1
			at = m.body.global_position
	if total == 0 or n * 2 < total:
		return false
	var runs: TrenchRuns = game.trench.runs
	var sys: int = runs.system_at(Vector2(at.x, at.z))
	if sys < 0:
		return false

	var c: = centre()
	var best: = INF
	for id in known:
		var k: Dictionary = known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var p: Vector3 = k.pos
		if p.y > 0.6 or runs.system_at(Vector2(p.x, p.z)) != sys:
			continue
		var d: = _flat_d(c, p)
		if d < best:
			best = d
			_fat_enemy = p
	if _fat_enemy == Vector3.INF:
		return false
	_fat_sys = sys
	_fat = true
	return true




func _trench_bound_stage(go: int, live: Array) -> Vector3:
	var runs: TrenchRuns = game.trench.runs

	var from: = Vector3.INF
	var from_d: = INF
	for m in team_men(go, live):
		if not is_instance_valid(m) or m.body == null or not m.in_trench():
			continue
		var d: = _flat_d(m.body.global_position, _fat_enemy)
		if d < from_d:
			from_d = d
			from = m.body.global_position
	if from == Vector3.INF:
		return Vector3.INF
	var way: PackedVector3Array = runs.route(Vector3(from.x, - TrenchNet.DEPTH, from.z), 
		Vector3(_fat_enemy.x, - TrenchNet.DEPTH, _fat_enemy.z), team)
	if way.is_empty():
		return Vector3.INF
	var length: = 0.0
	var prev: = from
	for q in way:
		length += _flat_d(prev, q)
		prev = q
	var go_m: = minf(TRENCH_BOUND_M, length - TRENCH_BOUND_SHORT)
	if go_m < 3.0:
		return Vector3.INF
	var left: = go_m
	prev = from
	var stage: = from
	for q in way:
		var leg: = _flat_d(prev, q)
		if leg >= left:
			stage = prev.lerp(q, left / maxf(leg, 0.001))
			left = 0.0
			break
		left -= leg
		prev = q
		stage = q
	_stage_bare = false
	if not TickCrew.phase or TickCrew.tally(&"Squad.trench_bounds"):
		trench_bounds += 1
	return Vector3(stage.x, - TrenchNet.DEPTH, stage.z)


func _holds_its_trench(live: Array) -> bool:

	if commit_on and fights_along_trench(live):
		if not TickCrew.phase or TickCrew.tally(&"Squad.trench_kept"):
			trench_kept += 1
		return true
	if not commit_on or cmd == Cmd.ASSAULT or cmd == Cmd.FLANK_L or cmd == Cmd.FLANK_R:
		return false
	var n: = 0
	for m in live:
		if is_instance_valid(m) and m.body != null and m.in_trench():
			n += 1
	return n * 2 >= live.size()


func _open_flank(live: Array) -> void :
	var kept: = live.size() >= 3 and _holds_its_trench(live)
	if kept:
		if not TickCrew.phase or TickCrew.tally(&"Squad.flanks_kept"):
			flanks_kept += 1
	if live.size() < 3 or kept:


		plan = Plan.FIX
		for m in live:
			orders[m] = Order.BASE_OF_FIRE
		return

	flank_side = _pick_side()
	flank_stage = _staging_point(flank_side)

	_plan_at = _now()
	_split(live)
	plan = Plan.FIX





func _split(live: Array) -> void :
	if fire_teams_on and team_count >= 2 and _split_by_team(live):
		return
	var base_n: = maxi(BASE_MIN, int(round(live.size() * BASE_SHARE)))





	if SoldierBrain.cqb_on and focus != null and is_instance_valid(focus)\
	and centre().distance_to(focus.global_position) < CQB_SPLIT_R:
		base_n = maxi(base_n, live.size() - CQB_ELEMENT)
	var ranked: = live.duplicate()
	ranked.sort_custom( func(a, b): return _hold_score(a) > _hold_score(b))
	for i in ranked.size():
		orders[ranked[i]] = Order.BASE_OF_FIRE if i < base_n else Order.MANOEUVRE



func _hold_score(m) -> float:
	var c: SoldierClass = m.body.cls
	var s: = 0.0

	s += c.suppressor_score() * 2.6
	if c.kind == SoldierClass.Kind.LMG:
		s += 4.0
	elif c.kind == SoldierClass.Kind.MARKSMAN:
		s += 2.2
	elif c.kind == SoldierClass.Kind.MEDIC:
		s -= 1.6


	s += (1.0 - c.move_scale) * 6.0


	if focus != null:
		var d: float = m.body.global_position.distance_to(focus.global_position)
		s += clampf(2.4 - d * 0.06, -1.2, 2.4)

	if m.body.dry():
		s -= 5.0
	return s






func _pick_side() -> float:
	if focus == null or game == null:
		return flank_side
	var c: = centre()
	var to: = focus.global_position - c
	to.y = 0.0
	if to.length_squared() < 0.01:
		return flank_side
	to = to.normalized()
	var right: = Vector3( - to.z, 0.0, to.x)

	var best: = flank_side
	var best_score: = -1000000000.0
	for s in [-1.0, 1.0]:
		var score: float = _side_terms(s, c, right)["total"]

		if s == flank_side:
			score += 1.5
		if score > best_score:
			best_score = score
			best = s
	return best





func _side_terms(s: float, c: Vector3, right: Vector3) -> Dictionary:
	var stage: = _staging_point(s)
	var near: = 0
	for p: CoverPoint in game.cover.near(stage, 8.0, team):
		if p.position.distance_to(stage) < 8.0:
			near += 1
	var cover_n: = mini(near, 14)
	var expo: = 0.0
	var steps: = 5
	for k in range(1, steps + 1):
		expo += game.map.exposure_at(team, c.lerp(stage, float(k) / float(steps)))


	var front: = (c - focus.global_position).normalized().dot(right * s)
	return {"stage": stage, "cover": cover_n, "expo": expo, "front": front, 
		"total": cover_n * 0.55 - expo * 1.9 + front * 2.4}





func _flank_due() -> bool:
	var held: = _now() - _plan_at
	if not council_on:
		return held > FIX_MIN
	if held < RIPE_MIN:
		return false
	return held >= RIPE_STALL or _enemy_fixed() >= RIPE_PINNED




func _enemy_fixed() -> float:
	var n: = 0
	var sum: = 0.0
	for id in known:
		var e = known[id].enemy
		if not is_instance_valid(e) or e.dead or e.downed:
			continue
		sum += float(e.suppression)
		n += 1
	return sum / float(n) if n > 0 else 0.0





func _council_holds(live: Array) -> bool:
	if not council_on:
		return false
	var now: = _now()
	if now < _council_wait_until:
		return true
	if council.is_empty():
		if _manoeuvre_spent():


			if live.size() < 3:
				return false
			_split(live)
		_open_council(live)
		if council.is_empty():
			return false
	if now < float(council["end"]):
		return true
	var v: = int(council["verdict"])
	verdicts[v] += 1
	if v == Verdict.WAIT:
		_waited += 1
		_council_wait_until = now + COUNCIL_WAIT
		council = {}
		return true
	flank_side = float(council["final"])
	flank_stage = _staging_point(flank_side)
	council = {}
	return false




func _open_council(live: Array) -> void :
	if focus == null or not is_instance_valid(focus) or game == null\
	or game.get("cover") == null or game.get("map") == null:
		return
	var c: = centre()
	var to: = focus.global_position - c
	to.y = 0.0
	if to.length_squared() < 0.01:
		return
	to = to.normalized()
	var right: = Vector3( - to.z, 0.0, to.x)



	var element: Array = []
	for m in live:
		if orders.get(m, Order.FOLLOW) == Order.MANOEUVRE and not m.has_order():
			element.append(m)
	if element.is_empty():
		return
	var prop: = flank_side
	var tp: = _side_terms(prop, c, right)
	var ta: = _side_terms( - prop, c, right)
	var gap: float = float(ta["total"]) - float(tp["total"])
	var n: = councils
	councils += 1
	var seed: = get_instance_id()
	var stage_p: Vector3 = tp["stage"]
	element.sort_custom( func(a, b):
		return a.body.global_position.distance_to(stage_p) < b.body.global_position.distance_to(stage_p))
	var lead = element[0]
	var mate = element[1] if element.size() > 1 else null


	var objector = null
	var why: = &""
	if gap > OBJECT_GAP and SquadTalk.roll(seed, n, 1) < clampf(0.35 + gap * 0.22, 0.0, 0.92):
		var d_cover: = (float(ta["cover"]) - float(tp["cover"])) * 0.55
		var d_open: = (float(tp["expo"]) - float(ta["expo"])) * 1.9
		var d_near: = (float(ta["front"]) - float(tp["front"])) * 2.4
		why = &"cover"
		if d_open >= d_cover and d_open >= d_near:
			why = &"open"
		elif d_near > d_cover:
			why = &"near"
		var best_k: = - INF
		for m in element:
			var k: float = m.aggression - m.discipline * 0.5 + SquadTalk.roll(seed, n, m.get_instance_id() % 97) * 0.3
			if k > best_k:
				best_k = k
				objector = m
	elif float(tp["expo"]) > EXPOSED_ROUTE and _enemy_fixed() < RIPE_PINNED\
	and SquadTalk.roll(seed, n, 2) < 0.4:
		why = &"both"
		var low: = INF
		for m in element:
			if m.discipline < low:
				low = m.discipline
				objector = m
	var verdict: = Verdict.GO
	if objector != null:
		if why == &"both":
			if _waited == 0 and SquadTalk.roll(seed, n, 3) < 0.65:
				verdict = Verdict.WAIT
		else:
			var steady: float = leader.discipline if leader != null and is_instance_valid(leader) else 0.6
			var p: = clampf(0.3 + gap * 0.22 + (objector.aggression - steady) * 0.3, 0.1, 0.88)
			if SquadTalk.roll(seed, n, 4) < p:
				verdict = Verdict.SWITCH

	var confused = null
	if verdict != Verdict.WAIT and leader != null and is_instance_valid(leader) and lead != leader:
		var far: bool = lead.body.global_position.distance_to(leader.body.global_position) > SAY_AGAIN_FAR
		if lead.body.suppression > SAY_AGAIN_SUPPRESSION\
		or (far and SquadTalk.roll(seed, n, 5) < 0.5):
			confused = lead
	var beats: = {"propose": 0.0}
	var t: = B_PROPOSE
	if objector != null:
		beats["object"] = t
		t += B_OBJECT
		beats["decide"] = t
		t += B_DECIDE
	if confused != null:
		beats["sayagain"] = t
		t += B_SAYAGAIN
		beats["repeat"] = t
		t += B_REPEAT
	var now: = _now()
	council = {"n": n, "at": now, "end": now + t, "side": prop, 
		"final": - prop if verdict == Verdict.SWITCH else prop, "verdict": verdict, 
		"why": why, "gap": gap, "lead": lead, "mate": mate, "objector": objector, 
		"confused": confused, "beats": beats, 
		"stage_p": tp["stage"], "stage_a": ta["stage"], "cover_p": tp["cover"], 
		"cover_a": ta["cover"], "expo_p": tp["expo"], "expo_a": ta["expo"]}
	var talk = game.get("squad_talk")
	if talk != null:
		talk.council(self, council)




func _cut_council(why: StringName) -> void :
	_council_wait_until = - INF
	_waited = 0
	if council.is_empty():
		return
	council = {}
	var talk = game.get("squad_talk") if game != null else null
	if talk != null:
		talk.council_cut(self, why)





func _staging_point(side: float) -> Vector3:
	if focus == null:
		return centre()
	var c: = centre()
	var e: = focus.global_position
	var to: = e - c
	to.y = 0.0
	var dist: = maxf(to.length(), 6.0)
	to = to.normalized() if to.length_squared() > 0.01 else Vector3.FORWARD
	var out: = Vector3( - to.z, 0.0, to.x) * side
	var wide: = clampf(dist * 0.8, 8.0, 20.0)
	var p: = e - to * (dist * 0.3) + out * wide

	if field_order != null and field_order.kind == FIELD_ORDER.Kind.SECURE:
		p = field_order._inside(p)
	if game != null and game.map != null:
		var f: Vector2i = game.map.nearest_free(p)
		var w: Vector3 = game.map.fine_to_world(f.x, f.y)
		p = Vector3(w.x, 0.0, w.z)
	return p




func _base_established() -> bool:
	for m in alive():
		if orders.get(m, Order.FOLLOW) != Order.BASE_OF_FIRE:
			continue




		if m.state == SoldierBrain.State.IN_COVER\
		or m.state == SoldierBrain.State.PEEK\
		or m.state == SoldierBrain.State.SALLY:
			return true
	return false


func _manoeuvre_arrived() -> bool:
	var n: = 0
	var there: = 0
	for m in alive():
		if orders.get(m, Order.FOLLOW) != Order.MANOEUVRE:
			continue
		n += 1
		var d: float = m.body.global_position.distance_to(flank_stage)


		if d < 6.0 or (d < SoldierBrain.BUMP_ARRIVE and m.engaged_on_flank()):
			there += 1
	return n > 0 and there >= maxi(1, int(ceil(float(n) * 0.6)))





static var _no_split: = -1


static func _flank_split_off() -> bool:
	if _no_split < 0:
		_no_split = 1 if UserArgs.args.has("--noflanksplit") else 0
	return _no_split == 1


func _manoeuvre_spent() -> bool:
	for m in alive():
		if orders.get(m, Order.FOLLOW) == Order.MANOEUVRE:
			return false
	return true










func _lent_back() -> bool:
	var m = _lent_leader
	if not is_instance_valid(m) or not alive().has(m):
		return true
	if m.suspended or away(m):
		return false
	if leader == null or not is_instance_valid(leader)\
	or leader == m or leader.body == null or m.body == null:
		return true
	if drill != null:
		return drill.with_squad(m, REJOIN_NEAR)
	var a: Vector3 = m.body.global_position
	var b: Vector3 = leader.body.global_position
	return Vector2(a.x - b.x, a.z - b.z).length() <= REJOIN_NEAR



const REJOIN_NEAR: = 16.0





func _promote_leader() -> void :
	var best: SoldierBrain = null



	var pick = chosen_leader
	if pick != null and is_instance_valid(pick) and members.has(pick)\
	and alive().has(pick) and not (formed and (pick.suspended or pick == _lent_leader
			or away(pick))):
		best = pick
	else:
		if pick == null or not is_instance_valid(pick) or not alive().has(pick):
			chosen_leader = null
		for m in alive():


			if formed and (m.suspended or m == _lent_leader or away(m)):
				continue
			if best == null or (_outranks_lot(m, best) if formed else _outranks(m, best)):
				best = m
		if best == null:
			for m in alive():
				if best == null or (_outranks_lot(m, best) if formed else _outranks(m, best)):
					best = m
	if leader == best:
		return
	var had: bool = leader != null and is_instance_valid(leader)
	if had:
		leader.body.set_leader(false)
	leader = best
	if leader != null:


		leader.body.set_leader(true)
		if game != null:
			game.on_sound(leader.body, leader.body.global_position, Game.Sfx.RADIO)


		if had or formed:
			if formed:
				_plan_t = maxf(_plan_t, 2.2)
			var talk = game.get("squad_talk") if game != null else null
			if talk != null:
				talk.drill_line(leader.body, &"sq_lead")






static func _outranks_lot(a: SoldierBrain, b: SoldierBrain) -> bool:
	var ga: int = a.body.record.grade if a.body != null and a.body.record != null else 0
	var gb: int = b.body.record.grade if b.body != null and b.body.record != null else 0
	if ga != gb:
		return ga > gb
	return a.lot > b.lot




func make_leader(m) -> bool:
	if m == null or not is_instance_valid(m) or not alive().has(m):
		return false
	chosen_leader = m
	if leader == m:
		return true
	if leader != null and is_instance_valid(leader):
		leader.body.set_leader(false)
	leader = m
	m.body.set_leader(true)
	if drill != null:
		drill._deal_key = 0
	var talk = game.get("squad_talk") if game != null else null
	if talk != null:
		talk.drill_line(m.body, &"sq_lead")
	return true





static func _outranks(a: SoldierBrain, b: SoldierBrain) -> bool:
	var ga: int = a.body.record.grade if a.body != null and a.body.record != null else 0
	var gb: int = b.body.record.grade if b.body != null and b.body.record != null else 0
	if ga != gb:
		return ga > gb
	return a.discipline > b.discipline


func order_of(who) -> int:
	return orders.get(who, Order.FOLLOW)





func bump_reach() -> float:
	if assault != null and assault.phase != 0:
		return assault.bump_reach()
	return SoldierBrain.BUMP_R





func stage_for(m) -> Vector3:
	if assault != null and assault.phase != 0 and assault.spot.has(m):
		return assault.spot[m]
	return flank_stage





func set_play(i: int) -> void :
	if not ASSAULT_PLAY.on:
		return
	if assault == null:
		assault = ASSAULT_PLAY.new(self)
	assault.set_pick(i)


func set_play_named(key: String) -> void :
	var i: int = ASSAULT_PLAY.KEY.find(key.to_lower())
	if i >= 0:
		set_play(i)


func plan_name() -> String:
	return PLAN_NAME[plan]


func centre() -> Vector3:
	var live: = alive()
	if live.is_empty():
		return objective
	var c: = Vector3.ZERO
	for m in live:
		c += m.body.global_position
	return c / float(live.size())










func marching() -> bool:
	if player:
		return false
	if not _walks_to(cmd) or there():
		return false
	return centre().distance_to(cmd_at) > CAPTURE_CLOSE


static func _walks_to(c: int) -> bool:
	return c == Cmd.CAPTURE or c == Cmd.ASSAULT or c == Cmd.MOVE\
	or c == Cmd.FLANK_L or c == Cmd.FLANK_R or c == Cmd.WITHDRAW
















static var there_latch: = not UserArgs.args.has("--oldhandback")



const THERE_SAME: = 10.0
const THERE_FAR: = 60.0
var _there_at: = Vector3.INF
var _there_t: = 0.0




func there() -> bool:
	return _there_at != Vector3.INF\
	and Vector2(_there_at.x - cmd_at.x, _there_at.z - cmd_at.z).length() <= THERE_SAME





func _there_step(delta: float) -> void :
	_there_t -= delta
	if not there_latch or _there_t > 0.0 or not _walks_to(cmd):
		return
	_there_t = 0.25
	var c: = centre()
	var off: = Vector2(c.x - cmd_at.x, c.z - cmd_at.z).length()
	if _there_at != Vector3.INF:
		if there() and off <= THERE_FAR:
			return
		_there_at = Vector3.INF
	var near: = off <= CAPTURE_CLOSE
	if not near and leader != null and is_instance_valid(leader) and leader.body != null:
		var lp: Vector3 = leader.body.global_position
		near = Vector2(lp.x - cmd_at.x, lp.z - cmd_at.z).length() <= CAPTURE_CLOSE
	if near:
		_there_at = cmd_at





func centre_below() -> bool:
	var down: = 0
	var n: = 0
	for m in alive():
		n += 1
		if m.body.below:
			down += 1
	return n > 0 and down * 2 > n




func forget(who: Soldier) -> void :
	for i in range(members.size() - 1, -1, -1):
		var m = members[i]
		if not is_instance_valid(m) or m.body == who:
			members.remove_at(i)
			end_rescue(m)
			end_rescue(my_casualty(m))
			if escort.has(m):
				_drop_escort(m)
			orders.erase(m)
			suppressing.erase(m)
			_movers.erase(m)
			_team.erase(m)
			_team_order.erase(m)
			if leader == m:
				leader = null









func threat_pinned(at: Vector3) -> float:
	if pinned_fast:
		if _pin_tick and _pin_frame == Engine.get_physics_frames():
			return _threat_pinned_shared(at)
		return _threat_pinned_fast(at)
	var live: = alive()
	if live.is_empty():
		return 1.0
	var space: PhysicsDirectSpaceState3D = live[0].body.get_world_3d().direct_space_state
	var worst: = 1.0
	var exposed: = false
	for id in known:
		var e = known[id].enemy
		if not is_instance_valid(e) or e.dead or e.downed:
			continue
		var q: = PhysicsRayQueryParameters3D.create(
			e.eye_position(), at + Vector3.UP * 0.5, Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		if not space.intersect_ray(q).is_empty():
			continue





		if _smoke_between(e.eye_position(), at + Vector3.UP * 0.5):
			continue
		exposed = true
		worst = minf(worst, e.suppression)
	return 1.0 if not exposed else worst










static var pinned_fast: bool = not UserArgs.args.has("--oldpinned")

static var pinned_rays: = 0
static var pinned_asked: = 0
var _pin_e: Array = []
var _pin_s: = PackedFloat64Array()


func _threat_pinned_fast(at: Vector3) -> float:
	var live: = alive()
	if live.is_empty():
		return 1.0
	_pin_e.clear()
	_pin_s.clear()
	for id in known:
		var e = known[id].enemy
		if not is_instance_valid(e) or e.dead or e.downed:
			continue
		var sup: float = e.suppression

		if sup >= 1.0:
			continue
		_pin_e.append(e)
		_pin_s.append(sup)
	var n: = _pin_s.size()
	if not TickCrew.phase or TickCrew.tally(&"Squad.pinned_asked", n):
		pinned_asked += n
	if n == 0:
		return 1.0
	var space: PhysicsDirectSpaceState3D = live[0].body.get_world_3d().direct_space_state
	var to: = at + Vector3.UP * 0.5


	var order: = _pin_s.duplicate()
	order.sort()
	for sup in order:
		var i: = _pin_s.find(sup)
		if i < 0:
			continue
		var e = _pin_e[i]
		_pin_s[i] = 2.0
		if not TickCrew.phase or TickCrew.tally(&"Squad.pinned_rays"):
			pinned_rays += 1
		var q: = PhysicsRayQueryParameters3D.create(e.eye_position(), to, Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		if not space.intersect_ray(q).is_empty():
			continue
		if _smoke_between(e.eye_position(), to):
			continue
		return sup
	return 1.0











static var pinned_once: bool = not UserArgs.args.has("--oldpinnedeach")

static var pinned_verify: = false

static var pinned_shared: = 0
static var pinned_memo: = 0
static var pinned_wrong: = 0
var _pin_tick: = false
var _pin_frame: = -1
var _pin_ready: = false
var _pin_live: = false
var _pin_known_n: = -1
var _pin_members_n: = -1
var _pin_n: = 0
var _pin_oe: Array = []
var _pin_os: = PackedFloat64Array()
var _pin_space: PhysicsDirectSpaceState3D = null
var _pin_memo: = {}


func _pin_prepare() -> void :
	_pin_ready = true
	_pin_memo.clear()
	_pin_oe.clear()
	_pin_os.clear()
	_pin_n = 0
	var live: = alive()
	_pin_known_n = known.size()
	_pin_members_n = members.size()
	_pin_live = not live.is_empty()
	if not _pin_live:
		return
	_pin_e.clear()
	_pin_s.clear()
	for id in known:
		var e = known[id].enemy
		if not is_instance_valid(e) or e.dead or e.downed:
			continue
		var sup: float = e.suppression
		if sup >= 1.0:
			continue
		_pin_e.append(e)
		_pin_s.append(sup)
	_pin_n = _pin_s.size()
	if _pin_n == 0:
		return
	_pin_space = live[0].body.get_world_3d().direct_space_state

	var order: = _pin_s.duplicate()
	order.sort()
	for sup in order:
		var i: = _pin_s.find(sup)
		if i < 0:
			continue
		_pin_oe.append(_pin_e[i])
		_pin_os.append(sup)
		_pin_s[i] = 2.0


func _threat_pinned_shared(at: Vector3) -> float:
	if not _pin_ready or _pin_known_n != known.size() or _pin_members_n != members.size():
		_pin_prepare()
	if not _pin_live:
		return 1.0
	if not TickCrew.phase or TickCrew.tally(&"Squad.pinned_asked", _pin_n):
		pinned_asked += _pin_n
	if _pin_n == 0:
		return 1.0
	if not TickCrew.phase or TickCrew.tally(&"Squad.pinned_shared"):
		pinned_shared += 1
	var out: = 1.0
	if _pin_memo.has(at):
		out = _pin_memo[at]
		if not TickCrew.phase or TickCrew.tally(&"Squad.pinned_memo"):
			pinned_memo += 1
	else:
		var to: = at + Vector3.UP * 0.5
		for k in _pin_oe.size():
			var e = _pin_oe[k]

			if not is_instance_valid(e) or e.dead or e.downed:
				continue
			if not TickCrew.phase or TickCrew.tally(&"Squad.pinned_rays"):
				pinned_rays += 1
			var q: = PhysicsRayQueryParameters3D.create(e.eye_position(), to, Soldier.LAYER_WORLD)
			q.collide_with_areas = false
			if not _pin_space.intersect_ray(q).is_empty():
				continue
			if _smoke_between(e.eye_position(), to):
				continue
			out = _pin_os[k]
			break
		_pin_memo[at] = out
	if pinned_verify:
		var plain: = _threat_pinned_fast(at)
		if plain != out:
			pinned_wrong += 1
	return out


func _smoke_between(a: Vector3, b: Vector3) -> bool:
	return game != null and game.has_method("smoke_blocks") and game.smoke_blocks(a, b)











static var pin_gauge_quiet: bool = not SpeedSwitch.old("pingauge")



func _track_enemy_suppression(delta: float) -> void :
	var worst: = 1.0
	for m in members:
		if m.body.downed and not m.body.dead:
			worst = minf(worst, threat_pinned(m.body.global_position))
	enemy_pinned = lerpf(enemy_pinned, worst, clampf(delta * 2.5, 0.0, 1.0))



















func needs_covering_fire() -> bool:
	if not in_contact():
		return false
	for c in rescuer:
		if is_instance_valid(c) and c.body.downed and not c.body.dead:
			return true
	for m in members:
		if m.body.downed and not m.body.dead:
			return true
	return false









func awaiting_rescue() -> bool:
	for m in members:

		if m.body.downed and not m.body.dead and not rescuer.has(m)\
		and m.body.evac_claim == null and not ROPE_RESCUE.roped(m):
			return true
	return false





func _assign_covering_fire() -> void :
	suppressing.clear()
	var live: = alive()
	if not needs_covering_fire():




		for m in live:
			m.body.suppress_gain = 1.0
		return
	var busy: = {}
	for c in rescuer:
		busy[rescuer[c]] = true

	ROPE_RESCUE.add_busy(self, busy)
	for m in live:




		if not busy.has(m):
			suppressing[m] = true

		m.body.suppress_gain = ESCORT_COVER.gain(self, m) if suppressing.has(m) else 1.0





func wants_suppression(who) -> bool:












	if who != null and who.fire_saving():
		return false
	if cmd == Cmd.SUPPRESS:
		return true
	if suppressing.has(who):
		return true



	if who != null and who.ammo_band == SoldierBrain.Ammo.STEADY:
		return orders.get(who, Order.FOLLOW) == Order.BASE_OF_FIRE\
		and (plan == Plan.FLANK or plan == Plan.ASSAULT)\
		and _movers_out()
	return orders.get(who, Order.FOLLOW) == Order.BASE_OF_FIRE\
	and (plan == Plan.FIX or plan == Plan.FLANK or plan == Plan.ASSAULT)




func _movers_out() -> bool:
	for m in members:
		if is_instance_valid(m) and _movers.has(m):
			return true
	return false











func _assign_rescues() -> void :
	for c in rescuer.keys():
		var r = rescuer[c]
		if c == null or r == null or not is_instance_valid(c) or not is_instance_valid(r):
			end_rescue(c)
		elif c.body.dead or not c.body.downed or r.body.dead or r.body.downed:


			if (r.body.dead or r.body.downed) and not c.body.dead and c.body.downed:
				ROPE_RESCUE.rescuer_hit(self, c, r)
			end_rescue(c)


		elif r.state == SoldierBrain.State.RESCUE_GO and not player_rescue.has(c)\
		and preload("res://scripts/ai/cqb_home.gd").room_first(self, c):
			preload("res://scripts/ai/cqb_home.gd").stats["room_called_off"] += 1
			rescuer.erase(c)
		elif r.body.suppression > FEAR_SUPPRESSION\
		and r.state == SoldierBrain.State.RESCUE_GO\
		and not player_rescue.has(c):






			rescuer.erase(c)

	for m in rescue_smoke.keys():
		if not is_instance_valid(m) or m.body.dead or not m.body.downed:
			rescue_smoke.erase(m)

	var able: = alive()
	if able.size() < 2:
		return

	var busy: = {}
	for c in rescuer:
		busy[rescuer[c]] = true


	ROPE_RESCUE.add_hauling(self, busy)

	for m in members:
		if m.body.dead or not m.body.downed or rescuer.has(m):
			continue

		if ROPE_RESCUE.holds(self, m):
			continue





		if _claimed_elsewhere(m):
			continue


		if assault != null and assault.rifles_stay() and not force_rescue and not player_rescue.has(m):
			assault.casualty_waits(m)
			continue



		if perch_on and not perches.is_empty() and (breach_at != Vector3.INF or block_clear != null)\
		and not force_rescue and not player_rescue.has(m) and _perch_over(m.body.global_position):
			perch_waits += 1
			continue




		if cross_busy() and not force_rescue and not player_rescue.has(m):
			cross_waits += 1
			continue


		if door_rescue_on and block_clear == null and breach >= int(Breach.STACK) and breach <= int(Breach.ENTRY)\
		and not force_rescue and not player_rescue.has(m):
			door_waits += 1
			continue


		if preload("res://scripts/ai/cqb_home.gd").room_first(self, m) and not force_rescue and not player_rescue.has(m):
			preload("res://scripts/ai/cqb_home.gd").stats["room_waits"] += 1
			continue




		if m.body.evac_claim != null:
			if rescue_smoke_on and not rescue_smoke.has(m) and _rescue_exposed(m):
				call_rescue_smoke(m, null, false)
			continue
















		var seen: = threat_pinned(m.body.global_position)
		if rescue_smoke_on:

			var exposed: bool = seen >= 1.0 and _rescue_exposed(m)
			var waits: = (seen < 1.0 or (rescue_smoke_wait_on and exposed)) and not force_rescue
			if not rescue_smoke_pending(m) and (seen < 1.0 or exposed):
				call_rescue_smoke(m, _likely_rescuer(m, able, busy), waits)
			else:
				_rehand_rescue_smoke(m)
			if not force_rescue and rescue_smoke_holds(m, waits):
				continue




		if not force_rescue and seen < greenlight():
			continue





		var best = null
		var best_d: = INF
		for h in able:
			if busy.has(h) or h.body.carrier != null or h.body.in_melee or h.body.guarding != null\
			or h.body.suppression > CALM_SUPPRESSION:
				continue


			if h.suspended or h.body.evac_job != null:
				continue






			if not h.rescue_in_range(m.body.global_position):
				continue





			if storey_rescue_on and not force_rescue and not player_rescue.has(m) and _stair_apart(h, m):
				storey_rescues_held += 1
				continue
			if h.body.cls.kind == SoldierClass.Kind.LMG and able.size() > 2:
				continue
			var d: float = h.body.global_position.distance_to(m.body.global_position)
			d *= h.body.cls.heal_scale







			if d >= RESCUE_RANGE:
				continue
			var rank: = d * (ORDER_DETOUR if h.has_order() else 1.0)


			if assault != null and assault.going(h):
				rank += 40.0
			if rank < best_d:
				best_d = rank
				best = h
		if best != null and busy.size() < able.size() - 1:
			rescuer[m] = best
			busy[best] = true





			if focus != null:
				tell(best, SoldierPose.Sign.COVER_ME, focus.chest_position(), true)





func _assign_escorts() -> void :
	if not escorts_enabled:
		for e in escort.keys():
			_drop_escort(e)
		return




	if FAR_FIRE.section_fresh(self):
		for e in escort.keys():
			_drop_escort(e)
		return

	for e in escort.keys():
		var c = escort[e]
		if e == null or c == null or not is_instance_valid(e) or not is_instance_valid(c):
			_drop_escort(e)
			continue
		var r = rescuer.get(c)
















		if not _escortable(c, r) or e.body.dead or e.body.downed\
		or e.body.in_melee or e.body.carrier != null\
		or e.body.guarding != null or e.body.surrendered\
		or not _may_leave_post(e, c)\
		or my_casualty(e) != null:
			_drop_escort(e)
			continue




		if e.body.global_position.distance_to(r.body.global_position) > ESCORT_DROP:
			_drop_escort(e)

	var able: = alive()





	var budget: = maxi(0, able.size() - rescuer.size() - 1)
	for e in escort.keys():
		if escort.size() > budget:
			_drop_escort(e)
	if budget == 0:
		return

	var taken: = {}
	for e in escort:
		taken[e] = true
	for c in rescuer:
		taken[rescuer[c]] = true

	for c in rescuer:
		var r = rescuer[c]
		if not _escortable(c, r):
			continue
		var have: = 0
		var sides: = {}
		for e in escort:
			if escort[e] == c:
				have += 1
				sides[e.escort_side()] = true
		while have < ESCORT_MAX and escort.size() < budget:
			var best = null
			var best_d: = INF
			for h in able:
				if taken.has(h) or h.body.in_melee or h.body.carrier != null\
				or h.body.guarding != null or h.body.reloading or h.body.ammo <= 0 or h.husbanding():
					continue
				if h.suspended or h.body.evac_job != null:
					continue

				if storey_rescue_on and _stair_apart(h, r):
					continue
				if not _may_leave_post(h, c):
					continue
				if my_casualty(h) != null:
					continue



				if h.body.suppression > CALM_SUPPRESSION:
					continue




				if h.body.cls.kind == SoldierClass.Kind.LMG and able.size() > 3:
					continue



				var d: float = h.body.global_position.distance_to(r.body.global_position)
				if d >= ESCORT_RANGE:
					continue
				var rank: = d * (ORDER_DETOUR if h.has_order() else 1.0)
				if rank < best_d:
					best_d = rank
					best = h
			if best == null:
				break
			escort[best] = c

			best._escort_side = 1 if not sides.has(1) else -1
			sides[best._escort_side] = true

			ESCORT_COVER.call_smoke(self, best, c)
			best._think_t = 0.0
			taken[best] = true
			have += 1







func _may_leave_post(h, c) -> bool:


	if assault != null and assault.going(h):
		return false
	return h.rescue_in_range(c.body.global_position)




func _escortable(c, r) -> bool:
	if c == null or r == null or not is_instance_valid(c) or not is_instance_valid(r):
		return false
	if c.body.dead or not c.body.downed:
		return false
	if r.body.dead or r.body.downed or r.body.carrier != null or r.body.in_melee or r.body.blast_helpless()\
	or r.body.surrendered or r.body.guarding != null:
		return false
	return r.state == SoldierBrain.State.RESCUE_GO\
	or r.state == SoldierBrain.State.RESCUE_DRAG\
	or r.state == SoldierBrain.State.RESCUE_HEAL



func my_escort_of(who):
	return escort.get(who)




func fetching(casualty) -> bool:
	return rescuer.has(casualty) or _claimed_elsewhere(casualty) or ROPE_RESCUE.roped(casualty)



func _claimed_elsewhere(casualty) -> bool:
	if game == null:
		return false
	for sq in game.squads:
		if sq == self or sq.team != team:
			continue
		if sq.rescuer.has(casualty):
			return true
	return false





















var _blow_asked: = Vector3.INF


func order_rescue(medic, casualty) -> bool:
	if medic == null or casualty == null or medic == casualty:
		return false
	if not is_instance_valid(medic) or not is_instance_valid(casualty):
		return false
	if medic.body.dead or medic.body.downed or medic.body.carrier != null:
		return false
	if casualty.body.dead or not casualty.body.downed:
		return false
	if rescuer.has(casualty) or _claimed_elsewhere(casualty):
		return false
	if my_casualty(medic) != null:
		return false
	for c in rescuer:
		if rescuer[c] == medic:
			return false





	medic.clear_order(true)
	rescuer[casualty] = medic
	player_rescue[casualty] = true


	if rescue_smoke_on and _rescue_exposed(casualty):
		call_rescue_smoke(casualty, medic, false)
	return true



func my_casualty(who):
	for c in rescuer:
		if rescuer[c] == who:
			return c
	return null


func _drop_escort(e) -> void :
	escort.erase(e)
	if is_instance_valid(e) and is_instance_valid(e.body):
		e.body.escort_touch = null
		e.body.end_station()


		e.body.drag_mate_out()
		if e.state == SoldierBrain.State.ESCORT:
			e._goto(SoldierBrain.State.ADVANCE)


func end_rescue(casualty) -> void :

	if TickCrew.phase:
		TickCrew.note(end_rescue.bind(casualty))
		return
	var r = rescuer.get(casualty)
	if is_instance_valid(r) and is_instance_valid(r.body):
		r.body.release_hands()
	if is_instance_valid(casualty) and is_instance_valid(casualty.body)\
	and (casualty.body.rescue_holder == null or (is_instance_valid(r)
			and casualty.body.rescue_holder == r.body)):
		casualty.body.being_dragged = false
		casualty.body.being_healed = false
		casualty.body.rescue_holder = null
	rescuer.erase(casualty)
	player_rescue.erase(casualty)
	for e in escort.keys():
		if escort[e] == casualty:
			_drop_escort(e)


func casualties() -> int:
	var n: = 0
	for m in members:
		if m.body.downed and not m.body.dead:
			n += 1
	return n










var far_n: = -1
var far_until: = - INF


func in_contact() -> bool:
	return not known.is_empty() and (far_n < 0 or known.size() != far_n)










func wants_crate(who) -> bool:
	if who.body.suppression >= CALM_SUPPRESSION:
		return false










	for m in alive():
		if m == who:
			continue
		if m.body.dry() or (m.body.spare_mags <= 2 if SoldierClass.old_mags
				else m.body.spare_mags * 2 <= m.body.cls.mags):
			return true
	return (who.body.spare_mags <= 3 if SoldierClass.old_mags
		else who.body.spare_mags < who.body.cls.mags) or ammo_state() < 0.45





func ammo_state() -> float:
	var have: = 0.0
	var full: = 0.0
	for m in alive():
		have += float(m.body.ammo + m.body.spare_mags * m.body.cls.mag_size)
		full += float(m.body.cls.total_rounds())
	return have / maxf(full, 1.0)




func request_move(who) -> bool:









	if orders.get(who, Order.FOLLOW) == Order.MANOEUVRE and plan == Plan.FLANK:
		return true

	if who.has_order():
		return true


	if bounding and plan == Plan.FLANK:
		return false
	if _movers.has(who):
		return true
	var live: = alive().size()
	var budget: = live
	if in_contact():
		budget = maxi(1, int(floor(float(live) * 0.4)))
	else:
		budget = maxi(2, int(ceil(float(live) * 0.6)))

	var now: = _now()
	for k in _movers.keys():
		if k.body.dead or k.state == SoldierBrain.State.IN_COVER\
		or k.state == SoldierBrain.State.PEEK\
		or k.state == SoldierBrain.State.LAST_STAND\
		or k.state == SoldierBrain.State.PRONE\
		or now - float(_movers[k]) > MOVER_LEASE:
			_movers.erase(k)










	if _bound_next == who and _now() - _bound_at < BOUND_TIMEOUT:
		_bound_next = null
		_movers[who] = _now()
		return true
	if _bound_next != null and _now() - _bound_at >= BOUND_TIMEOUT:
		_bound_next = null

	if _movers.size() >= budget:
		return false
	_movers[who] = _now()
	return true


func release_move(who) -> void :

	if TickCrew.phase:
		TickCrew.note(release_move.bind(who))
		return
	_movers.erase(who)




func _assign_roles() -> void :
	var live: = alive()
	if live.is_empty():
		return


	var centre: = Vector3.ZERO
	for m in live:
		centre += m.body.global_position
	centre /= float(live.size())

	focus = null
	var best: = 1000000000.0
	for id in known:
		var k: Dictionary = known[id]
		var d: float = centre.distance_to(k.pos)
		if k.enemy != null and not k.enemy.dead and not k.enemy.surrendered\
		and d < best:
			best = d
			focus = k.enemy



	if fire_teams_on:
		_keep_teams()
	if focus == null or fire_teams_on:
		return


	live.sort_custom( func(a, b):
		return a.body.global_position.distance_to(focus.global_position)\
		< b.body.global_position.distance_to(focus.global_position))







	_element.clear()
	for i in live.size():
		_element[live[i]] = i % 2




func wants_flank(who) -> bool:
	return plan == Plan.ASSAULT\
	and orders.get(who, Order.FOLLOW) == Order.MANOEUVRE



func flank_bearing(_who) -> Vector3:
	if focus == null:
		return Vector3.FORWARD
	var to: = focus.global_position - centre()
	to.y = 0.0
	if to.length_squared() < 0.01:
		return Vector3.FORWARD
	to = to.normalized()
	return Vector3( - to.z, 0.0, to.x) * flank_side


































static var fire_teams_on: = not UserArgs.args.has("--nofireteams")
const TEAM_SPLIT_AT: = 5
const TEAM_MERGE_AT: = 3
const TEAM_THREE_AT: = 10
const TEAM_THREE_OFF: = 8
const REBALANCE_FROM: = 3
const REBALANCE_HOLD: = 3.0


const TEAM_SUPPORT_R: = 40.0
const TEAM_NAME: = ["ALPHA", "BRAVO", "CHARLIE", "DELTA"]


const TEAM_DEAL: = [SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.MEDIC, SoldierClass.Kind.MANPADS, 
	SoldierClass.Kind.ENGINEER, SoldierClass.Kind.SUPPORT]
var team_count: = 1
var team_leaders: Array = []
var _team: = {}
var _team_order: = {}
var _unbalanced_since: = -1.0
static var teams_dealt: = 0




func team_index(br) -> int:
	if not fire_teams_on:
		return int(_element.get(br, -1))

	if Net.puppet():
		return int(_team.get(br, -1))
	if not _team.has(br):
		if br == null or not is_instance_valid(br) or not members.has(br):
			return -1
		if _team.is_empty():
			_keep_teams()
		else:
			_take_into_team(br, alive())
	return int(_team.get(br, -1))



func team_men(i: int, live: Array = []) -> Array:
	var out: Array = []
	for m in (live if not live.is_empty() else alive()):
		if int(_team.get(m, -1)) == i:
			out.append(m)
	return out



static func teams_for(n: int, now: int) -> int:
	if now <= 1:
		if n < TEAM_SPLIT_AT:
			return 1
		return 2 if n < TEAM_THREE_AT else 3
	if n <= TEAM_MERGE_AT:
		return 1
	if now == 2:
		return 3 if n >= TEAM_THREE_AT else 2
	return 2 if n <= TEAM_THREE_OFF else 3



static func team_sizes(n: int, k: int) -> Array[int]:
	var out: Array[int] = []
	for i in k:
		out.append(n / k + (1 if i < n % k else 0))
	return out


func _keep_teams() -> void :
	for m in _team.keys():
		if not is_instance_valid(m) or not members.has(m):
			_team.erase(m)
			_team_order.erase(m)
	var live: = alive()
	if live.is_empty():
		return


	var kept: = 0
	for m in members:
		if is_instance_valid(m) and m.body != null and not m.body.dead\
		and not m.body.surrendered:
			kept += 1
	var k: = teams_for(kept, team_count)
	var dealt: = false
	for m in live:
		if _team.has(m):
			dealt = true
			break
	if k != team_count or not dealt:
		_deal_teams(live, k)
	else:
		for m in live:
			if not _team.has(m):
				_take_into_team(m, live)
		_rebalance(live)
	_lead_teams(live)
	_element.clear()
	for m in live:
		_element[m] = int(_team.get(m, 0)) if team_count >= 2\
		else int(_team_order.get(m, 0)) % 2


func _deal_teams(live: Array, k: int) -> void :
	if not TickCrew.phase or TickCrew.tally(&"Squad.teams_dealt"):
		teams_dealt += 1
	team_count = k
	_unbalanced_since = -1.0
	var ldr = leader if leader != null and is_instance_valid(leader) and live.has(leader) else null
	var d: = deal_men(live, k, ldr)
	_team = d.team
	_team_order = d.order






static func deal_men(live: Array, k: int, ldr) -> Dictionary:
	var team: = {}
	var order: = {}
	var room: Array[int] = team_sizes(live.size(), k)
	var n_in: Array[int] = []
	var special: Array[int] = []
	for i in k:
		n_in.append(0)
		special.append(0)
	var put: = func(m, i: int) -> void :
		team[m] = i
		order[m] = n_in[i]
		n_in[i] += 1
		room[i] -= 1


	var of_kind: = {}
	var left: Array = live.duplicate()
	if ldr != null and left.has(ldr):
		put.call(ldr, 0)
		left.erase(ldr)
		if ldr.body.cls != null and TEAM_DEAL.has(int(ldr.body.cls.kind)):
			special[0] += 1
			of_kind[int(ldr.body.cls.kind)] = {0: 1}
	for kind in TEAM_DEAL:
		var got: Dictionary = of_kind.get(int(kind), {})
		for m in left.duplicate():
			if m.body.cls == null or int(m.body.cls.kind) != int(kind):
				continue
			var best: = -1
			for i in k:
				if room[i] <= 0:
					continue
				if best < 0 or int(got.get(i, 0)) < int(got.get(best, 0))\
				or (int(got.get(i, 0)) == int(got.get(best, 0)) and special[i] < special[best]):
					best = i
			if best < 0:
				break
			put.call(m, best)
			special[best] += 1
			got[best] = int(got.get(best, 0)) + 1
			left.erase(m)


	while not left.is_empty():
		var sum: Array = []
		for i in k:
			sum.append(Vector3.ZERO)
		for m in team:
			sum[int(team[m])] += m.body.global_position
		var mids: Array = []
		for i in k:
			mids.append(sum[i] / float(n_in[i]) if n_in[i] > 0 else Vector3.INF)
		var empty: = -1
		for i in k:
			if room[i] > 0 and n_in[i] == 0:
				empty = i
				break
		if empty >= 0:
			var far = left[0]
			var far_d: = -1.0
			for m in left:
				var d: = INF
				for i in k:
					if mids[i] != Vector3.INF:
						d = minf(d, _flat_d(m.body.global_position, mids[i]))
				if d == INF:
					d = 0.0
				if d > far_d:
					far_d = d
					far = m
			put.call(far, empty)
			left.erase(far)
			continue
		var bm = null
		var bi: = -1
		var bd: = INF
		for m in left:
			for i in k:
				if room[i] <= 0:
					continue
				var d: = _flat_d(m.body.global_position, mids[i])
				if d < bd:
					bd = d
					bm = m
					bi = i
		if bm == null:
			break
		put.call(bm, bi)
		left.erase(bm)
	return {"team": team, "order": order}



func _team_mids(k: int) -> Array:
	var sum: Array = []
	var n: Array[int] = []
	for i in k:
		sum.append(Vector3.ZERO)
		n.append(0)
	for m in _team:
		if not is_instance_valid(m) or m.body == null or m.body.dead or m.body.downed:
			continue
		var i: = int(_team[m])
		if i < 0 or i >= k:
			continue
		sum[i] += m.body.global_position
		n[i] += 1
	var out: Array = []
	for i in k:
		out.append(sum[i] / float(n[i]) if n[i] > 0 else Vector3.INF)
	return out




func _take_into_team(m, live: Array) -> void :
	var count: Array[int] = []
	count.resize(maxi(team_count, 1))
	count.fill(0)
	for o in live:
		var i: = int(_team.get(o, -1))
		if i >= 0 and i < count.size():
			count[i] += 1
	var mids: = _team_mids(count.size())
	var best: = 0
	for i in count.size():
		if count[i] < count[best] or (count[i] == count[best] and mids[i] != Vector3.INF
				and mids[best] != Vector3.INF
				and _flat_d(m.body.global_position, mids[i]) < _flat_d(m.body.global_position, mids[best])):
			best = i
	var n: = 0
	for o in _team:
		if int(_team[o]) == best:
			n += 1
	_team[m] = best
	_team_order[m] = n




func _rebalance(live: Array) -> void :
	if team_count < 2:
		_unbalanced_since = -1.0
		return
	var count: Array[int] = []
	count.resize(team_count)
	count.fill(0)
	for m in live:
		var i: = int(_team.get(m, -1))
		if i >= 0 and i < team_count:
			count[i] += 1
	var lo: = 0
	var hi: = 0
	for i in team_count:
		if count[i] < count[lo]:
			lo = i
		if count[i] > count[hi]:
			hi = i
	if count[lo] > 1 or count[hi] < REBALANCE_FROM:
		_unbalanced_since = -1.0
		return
	if _unbalanced_since < 0.0:
		_unbalanced_since = _now()
		return
	if _now() - _unbalanced_since < REBALANCE_HOLD:
		return
	_unbalanced_since = -1.0
	var mids: = _team_mids(team_count)
	var to: Vector3 = mids[lo] if mids[lo] != Vector3.INF else centre()
	var pick = null
	var pick_d: = INF
	for m in live:
		if int(_team.get(m, -1)) != hi or m == leader or m.has_order():
			continue
		var d: = _flat_d(m.body.global_position, to)
		if d < pick_d:
			pick_d = d
			pick = m
	if pick != null:
		_team[pick] = lo
		_team_order[pick] = count[lo]


func _lead_teams(live: Array) -> void :
	team_leaders.resize(team_count)
	for i in team_count:
		var best = null
		for m in live:
			if int(_team.get(m, -1)) != i:
				continue
			if m == leader:
				best = m
				break
			if best == null or _outranks_lot(m, best):
				best = m
		team_leaders[i] = best








func _split_by_team(live: Array, close_in: = true) -> bool:
	var hold: Array[float] = []
	var stage_d: Array[float] = []
	var free: Array[int] = []
	var n: Array[int] = []
	for i in team_count:
		hold.append(0.0)
		stage_d.append(0.0)
		free.append(0)
		n.append(0)
	for m in live:
		var i: = team_index(m)
		if i < 0 or i >= team_count:
			continue
		n[i] += 1
		hold[i] += _hold_score(m)
		stage_d[i] += _flat_d(m.body.global_position, flank_stage)
		if not m.has_order():
			free[i] += 1
	var go: = -1
	var go_k: = - INF
	for i in team_count:
		if free[i] < 2:
			continue
		var k: = - hold[i] / float(n[i]) - 0.06 * stage_d[i] / float(n[i])
		if k > go_k:
			go_k = k
			go = i
	if go < 0 or live.size() - n[go] < BASE_MIN:
		return false
	var pair: = {}
	if close_in and SoldierBrain.cqb_on and focus != null and is_instance_valid(focus)\
	and centre().distance_to(focus.global_position) < CQB_SPLIT_R:
		var mine: Array = []
		for m in live:
			if team_index(m) == go and not m.has_order():
				mine.append(m)
		mine.sort_custom( func(a, b): return _hold_score(a) < _hold_score(b))
		for j in mini(CQB_ELEMENT, mine.size()):
			pair[mine[j]] = true
	for m in live:
		var goes: bool = team_index(m) == go and (pair.is_empty() or pair.has(m))
		orders[m] = Order.MANOEUVRE if goes else Order.BASE_OF_FIRE
	return true
























static var team_bounds_on: = not UserArgs.args.has("--noteambounds")
const BOUND_CLOSE: = 28.0
const BOUND_FIX: = 3.0
const BOUND_FIX_MAX: = 8.0
const BOUND_PINNED: = 0.25
const BOUND_NEAR: = 8.0
const BOUND_FAR: = 24.0
const BOUND_ENEMY: = 15.0
const BOUND_ACROSS: = 11.0
const BOUND_MAX: = 14.0

const BOUND_RETRY: = 4.0
var _bound_try_t: = -99.0
var bounding: = false
var _bound_team: = -1
var _bound_end_t: = -99.0
static var bounds_begun: = 0
static var bounds_set: = 0

static var bounds_cut: = {}











static var bare_bounds_on: = not UserArgs.args.has("--oldbarebounds")

var bound_bare: = false
var _stage_bare: = false
static var bounds_bare: = 0


func _team_bound_due() -> bool:
	if not (fire_teams_on and team_bounds_on) or team_count < 2 or bounding:
		return false
	if not attack_moving() or focus == null or not is_instance_valid(focus):
		return false
	if _flat_d(centre(), focus.global_position) < BOUND_CLOSE:
		return false
	if not _base_established() and not (bare_bounds_on and _base_down()):
		return false



	var held: = _now() - _plan_at
	return held >= BOUND_FIX and (_enemy_fixed() >= BOUND_PINNED or held >= BOUND_FIX_MAX)




func _base_down() -> bool:
	for m in alive():
		if orders.get(m, Order.FOLLOW) != Order.BASE_OF_FIRE or not m.has_target():
			continue
		if m.state == SoldierBrain.State.PRONE or m.state == SoldierBrain.State.LAST_STAND:
			return true
	return false


func _begin_bound(live: Array) -> bool:
	if _now() - _bound_try_t < BOUND_RETRY:
		return false
	var go: = _next_bound_team(live)
	if go < 0:
		_bound_try_t = _now()
		return false
	var stage: = _bound_stage(go, live)
	if stage == Vector3.INF:
		_bound_try_t = _now()
		return false
	flank_stage = stage
	var lat: = (stage - centre()).dot(Vector3( - _advance_bearing().z, 0.0, _advance_bearing().x))
	flank_side = 1.0 if lat >= 0.0 else -1.0
	for m in live:
		orders[m] = Order.MANOEUVRE if team_index(m) == go and not m.has_order()\
		else Order.BASE_OF_FIRE
	bounding = true
	bound_bare = _stage_bare
	if bound_bare:
		if not TickCrew.phase or TickCrew.tally(&"Squad.bounds_bare"):
			bounds_bare += 1
	_bound_team = go
	plan = Plan.FLANK
	if not TickCrew.phase or TickCrew.tally(&"Squad.bounds_begun"):
		bounds_begun += 1
	return true


func _end_bound(live: Array) -> void :
	bounding = false
	bound_bare = false
	_bound_end_t = _now()
	if not TickCrew.phase or TickCrew.tally(&"Squad.bounds_set"):
		bounds_set += 1


	_open_flank(live)
	if plan != Plan.FIX:
		plan = Plan.FIX
		for m in live:
			orders[m] = Order.BASE_OF_FIRE





const BOUND_AT: = 8.0
const BOUND_NEAR_COVER: = 14.0


func _bound_arrived() -> bool:
	var n: = 0
	var there: = 0
	for m in alive():
		if orders.get(m, Order.FOLLOW) != Order.MANOEUVRE:
			continue
		n += 1
		var d: float = _flat_d(m.body.global_position, flank_stage)
		var settled: bool = m.state == SoldierBrain.State.IN_COVER\
		or m.state == SoldierBrain.State.PEEK or m.state == SoldierBrain.State.PRONE
		if d < BOUND_AT or (settled and d < BOUND_NEAR_COVER):
			there += 1
	return n > 0 and there >= maxi(1, int(ceil(float(n) * 0.6)))




func _next_bound_team(live: Array) -> int:
	var fwd: = _advance_bearing()
	var free: Array[int] = []
	var along: Array[float] = []
	var n: Array[int] = []
	for i in team_count:
		free.append(0)
		along.append(0.0)
		n.append(0)
	for m in live:
		var t: = team_index(m)
		if t < 0 or t >= team_count:
			continue
		n[t] += 1
		along[t] += m.body.global_position.dot(fwd)
		if not m.has_order():
			free[t] += 1
	var best: = -1
	var best_k: = INF
	for t in team_count:
		if free[t] < 2:
			continue
		var k: = along[t] / float(n[t]) + (1000.0 if t == _bound_team else 0.0)
		if k < best_k:
			best_k = k
			best = t
	return best





func _bound_stage(go: int, live: Array) -> Vector3:
	if game == null or game.map == null or game.cover == null:
		return Vector3.INF

	if fights_along_trench(live):
		return _trench_bound_stage(go, live)
	var fwd: = _advance_bearing()
	var right: = Vector3( - fwd.z, 0.0, fwd.x)
	var mids: = _team_mids(team_count)
	var from: Vector3 = mids[go] if mids[go] != Vector3.INF else centre()
	var front: = - INF
	var rest: = Vector3.ZERO
	var rn: = 0
	for i in team_count:
		if mids[i] == Vector3.INF:
			continue
		front = maxf(front, (mids[i] as Vector3).dot(fwd))
		if i != go:
			rest += mids[i]
			rn += 1
	if rn > 0:
		rest /= float(rn)
	else:
		rest = from
	var base_line: float = front if front > - INF else from.dot(fwd)
	var threats: = threat_positions()
	var foc: Vector3 = focus.global_position if focus != null and is_instance_valid(focus)\
	else Vector3.INF
	var tm_n: = team_men(go, live).size()

	var stop_at: = INF
	if objective != Vector3.ZERO and (objective - from).dot(fwd) > 0.0:
		stop_at = objective.dot(fwd) + 4.0
	var best: = Vector3.INF
	var best_k: = - INF
	_stage_bare = false


	for bare: bool in ([false, true] if bare_bounds_on and attack_moving() else [false]):
		if best != Vector3.INF:
			break


		for along: float in [0.0, BOUND_NEAR, (BOUND_NEAR + BOUND_FAR) * 0.5, BOUND_FAR]:
			for side: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				if along == 0.0 and side == 0.0:
					continue

				if bare and along < BOUND_NEAR:
					continue


				if along < BOUND_NEAR and assault != null and assault.far:
					continue
				var p: Vector3 = from + fwd * (base_line - from.dot(fwd) + along)\
				+ right * side * BOUND_ACROSS
				if field_order != null and field_order.kind == FIELD_ORDER.Kind.SECURE:
					p = field_order._inside(p)
				var f: Vector2i = game.map.nearest_free(p)
				var w: Vector3 = game.map.fine_to_world(f.x, f.y)
				p = Vector3(w.x, 0.0, w.z)
				if p.dot(fwd) > stop_at:
					continue
				var near_e: = INF
				for q in threats:
					near_e = minf(near_e, _flat_d(p, q))
				if near_e < BOUND_ENEMY:
					continue
				var cover_n: = 0
				for cp: CoverPoint in game.cover.near(p, 7.0, team):
					if cp.is_valid() and cp.position.distance_to(p) < 7.0\
					and (cp.reserved_by == null or not is_instance_valid(cp.reserved_by)):
						cover_n += 1
				if cover_n < mini(2, tm_n) and not bare:
					continue
				var expo: = 0.0
				for k in range(1, 5):
					expo += game.map.exposure_at(team, from.lerp(p, float(k) / 4.0))
				var gain: = (p - from).dot(fwd)
				var apart: = _flat_d(p, rest)
				var k: = float(mini(cover_n, tm_n + 2)) * 0.55 - expo * 1.9 + gain * 0.06\
				+ minf(absf((p - rest).dot(right)), 14.0) * 0.07\
				- maxf(apart - TEAM_SUPPORT_R, 0.0) * 0.2

				if foc != Vector3.INF and rn > 0 and _crosses(from, p, rest, foc):
					k -= 2.5

				if rn > 0 and game.map.sight_clear(rest + Vector3.UP * 1.5, p + Vector3.UP * 1.5):
					k += 0.8
				if k > best_k:
					best_k = k
					best = p
					_stage_bare = bare
	return best



static func _crosses(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> bool:
	var o1: = _turn(a, b, c)
	var o2: = _turn(a, b, d)
	var o3: = _turn(c, d, a)
	var o4: = _turn(c, d, b)
	return o1 * o2 < 0.0 and o3 * o4 < 0.0


static func _turn(a: Vector3, b: Vector3, c: Vector3) -> float:
	return (b.x - a.x) * (c.z - a.z) - (b.z - a.z) * (c.x - a.x)


static func _flat_d(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

















const LEGACY_RANGE: = 26.0


const LEGACY_PINNED: = 0.34


var heir: = {}


func _assign_inheritance() -> void :

	for b in heir.keys():
		var h = heir[b]
		if b == null or not is_instance_valid(b) or h == null or not is_instance_valid(h):
			heir.erase(b)
		elif b.salvage_cls == null or h.body.dead or h.body.downed or h.has_order():
			heir.erase(b)

	var live: = alive()
	if live.size() < 2:
		return

	if casualties() > 0:
		return

	var busy: = {}
	for b in heir:
		busy[heir[b]] = true
	for c in rescuer:
		busy[rescuer[c]] = true

	var centre_p: = centre()
	for m in members:
		var b: Soldier = m.body
		if not b.dead or b.salvage_cls == null or heir.has(b):
			continue
		if centre_p.distance_to(b.global_position) > LEGACY_RANGE:
			continue


		if threat_pinned(b.global_position) < LEGACY_PINNED:
			continue




		var best = null
		var best_score: = 1000000000.0
		for h in live:
			if busy.has(h) or h.has_order():
				continue
			if h.body.suppression > CALM_SUPPRESSION:
				continue

			if h.body.cls.legacy_value() >= b.salvage_cls.legacy_value():
				continue
			var d: float = h.body.global_position.distance_to(b.global_position)


			if h.body.cls.kind == SoldierClass.Kind.MEDIC:
				d += 40.0
			if d < best_score:
				best_score = d
				best = h
		if best != null:
			heir[b] = best
			busy[best] = true



func my_legacy(who):
	for b in heir:
		if heir[b] == who:
			return b
	return null


func end_legacy(who) -> void :
	for b in heir.keys():
		if heir[b] == who:
			heir.erase(b)















































const SCREEN_FRACTION: = 0.64



const SCREEN_SPACING: = 9.4




const SCREEN_MAX: = 3



const SCREEN_LIFE: = 8.0



const SCREEN_COOLDOWN: = 30.0



const SCREEN_MIN_RANGE: = 13.0
const SCREEN_MAX_RANGE: = 72.0


var screen_at: = Vector3.INF


var screen_axis: = Vector3.RIGHT
var _screen_since: = -99.0
var _screen_last: = -99.0
var _screen_slots: = {}






func _screen_focus() -> Vector3:
	var t: = threat_positions()
	if t.is_empty():
		return focus.global_position if focus != null\
		and is_instance_valid(focus) else Vector3.INF
	var c: = Vector3.ZERO
	for p in t:
		c += p
	return c / float(t.size())










func call_screen(toward: Vector3) -> bool:
	var now: = _now()
	if now - _screen_last < SCREEN_COOLDOWN:
		return false





	if assault != null and assault.speaks():
		return false
	if toward == Vector3.INF:
		return false
	var here: = centre()
	var d: = toward - here
	d.y = 0.0
	var dist: = d.length()
	if dist < SCREEN_MIN_RANGE or dist > SCREEN_MAX_RANGE:
		return false

	var carriers: Array = []
	for m in alive():



		if m.body.smokes > 0 and not m.body.is_leader:
			carriers.append(m)


	if _mortar_screen(here, d, dist, carriers, now):
		return true
	if carriers.is_empty():
		return false

	screen_at = toward
	_screen_exact = false
	screen_axis = Vector3( - d.z, 0.0, d.x).normalized()
	_screen_since = now
	_screen_last = now
	_screen_slots.clear()



	var n: int = mini(carriers.size(), SCREEN_MAX)
	carriers.sort_custom( func(a, b):
		return a.body.global_position.distance_squared_to(here)\
		< b.body.global_position.distance_squared_to(here))
	var order: = [0.0, -1.0, 1.0]
	for i in n:
		_screen_slots[carriers[i]] = order[i]
	tell(leader, SoldierPose.Sign.ENEMY_AHEAD, toward, false)
	return true



static var mortar_screens: = 0






func _mortar_screen(here: Vector3, d: Vector3, dist: float, carriers: Array, now: float) -> bool:
	if not MortarSmoke.call_on or game == null or dist < 0.01:
		return false
	var reach: = Grenade.max_range( - Soldier.THROW_RELEASE_H, SmokeGrenade.cap()) * 0.94
	if not carriers.is_empty() and dist * SCREEN_FRACTION <= reach:
		return false
	var lead: Soldier = leader.body if leader != null and is_instance_valid(leader)\
	and is_instance_valid(leader.body) else null
	var at: Vector3 = here + d / dist * (dist * SCREEN_FRACTION)
	if not MortarSmoke.answer(game, team, int(lead.force) if lead != null else 0, at, 
			Vector3( - d.z, 0.0, d.x) / dist):
		return false
	_screen_last = now
	mortar_screens += 1
	if lead != null:
		tell(leader, SoldierPose.Sign.ENEMY_AHEAD, at, false)
	return true









func _screen_drop(who) -> void :
	_screen_slots.erase(who)


func screen_task(who) -> Vector3:
	if screen_at == Vector3.INF or not _screen_slots.has(who):
		return Vector3.INF

	if _now() - _screen_since > SCREEN_LIFE:
		if TickCrew.phase:
			TickCrew.note(_end_screen)
		else:
			_end_screen()
		return Vector3.INF
	if who.body.smokes <= 0:
		if TickCrew.phase:
			TickCrew.note(_screen_drop.bind(who))
		else:
			_screen_slots.erase(who)
		return Vector3.INF

	var from: Vector3 = who.body.global_position
	var d: = screen_at - from
	d.y = 0.0
	var dist: = d.length()
	if dist < 1.0:
		return Vector3.INF
	var dir: = d / dist



	var reach: = Grenade.max_range( - Soldier.THROW_RELEASE_H, SmokeGrenade.cap()) * 0.94

	if _screen_exact:
		var onto: Vector3 = from + dir * minf(dist, reach)
		onto.y = screen_at.y
		return onto
	var along: = minf(dist * SCREEN_FRACTION, reach)
	var at: Vector3 = from + dir * along\
	+ screen_axis * (float(_screen_slots[who]) * SCREEN_SPACING)
	at.y = screen_at.y
	return at





func screen_thrown(who) -> void :

	if TickCrew.phase:
		TickCrew.note(screen_thrown.bind(who))
		return
	_screen_slots.erase(who)
	if _screen_slots.is_empty():
		screen_at = Vector3.INF


func _end_screen() -> void :
	screen_at = Vector3.INF
	_screen_exact = false
	_screen_slots.clear()





























static var rescue_smoke_on: = not UserArgs.args.has("--norescuesmoke")







static var rescue_smoke_wait_on: = not UserArgs.args.has("--oldrescuesmokewait")



const RESCUE_SMOKE_OUT: = 6.5


const RESCUE_SMOKE_OUT_MIN: = 3.5
const RESCUE_SMOKE_OUT_SHARE: = 0.55


const RESCUE_SMOKE_RANGE: = Vector2(9.0, 90.0)

const RESCUE_SMOKE_LIFE: = 6.0


const RESCUE_SMOKE_WAIT: = 5.0

const RESCUE_SMOKE_AGAIN: = 24.0

const RESCUE_SMOKE_BLEED: = 14.0


const RESCUE_SMOKE_THROW_HOLD: = 2.6

const RESCUE_SMOKE_REHAND: = 2.0


const RESCUE_SMOKE_QUIET: = 20.0


var rescue_smoke: = {}


var escort_smoke: = {}
var escort_smokes_called: = 0
var escort_smokes_thrown: = 0

var rescue_smokes_called: = 0
var rescue_smokes_thrown: = 0











func call_rescue_smoke(m, prefer = null, wait: = true, skip = null) -> bool:
	if not rescue_smoke_on or not is_instance_valid(m):
		return false
	var c: Soldier = m.body
	var now: = _now()
	var had = rescue_smoke.get(m)
	if had != null and now - float(had.since) < RESCUE_SMOKE_AGAIN:
		return false
	if wait and c.bleed_limit() - c.downed_t < RESCUE_SMOKE_BLEED:
		return false
	var danger: = _rescue_danger(m, true)
	if danger == Vector3.INF:
		return false
	var to: = danger - c.global_position
	to.y = 0.0
	var dist: = to.length()
	if dist < RESCUE_SMOKE_RANGE.x or dist > RESCUE_SMOKE_RANGE.y:
		return false





	var near_out: = minf(RESCUE_SMOKE_OUT_MIN, dist * RESCUE_SMOKE_OUT_SHARE)
	var far_out: = maxf(near_out, dist * RESCUE_SMOKE_OUT_SHARE)
	var pick: = _smoke_thrower(c.global_position, to / dist, near_out, far_out, prefer, skip)
	if pick.is_empty():
		return false
	var by = pick[0]
	var at: Vector3 = pick[1]
	rescue_smoke[m] = {"at": at, "danger": danger, "by": by, "since": now, 
		"thrown": - INF, "wait": wait}
	rescue_smokes_called += 1

	tell(by, SoldierPose.Sign.ENEMY_AHEAD, danger, true)
	return true





func rescue_smoke_pending(m) -> bool:
	var s = rescue_smoke.get(m)
	if s == null:
		return false
	var now: = _now()
	if is_inf(float(s.thrown)):
		var by = s.by
		if not is_instance_valid(by) or by.body.dead or by.body.downed\
		or by.body.smokes <= 0:
			return false
		return now - float(s.since) <= RESCUE_SMOKE_LIFE
	return now - float(s.thrown) <= RESCUE_SMOKE_WAIT








func rescue_smoke_holds(m, waits: bool) -> bool:
	var s = rescue_smoke.get(m)
	if s == null:
		return false
	if waits:
		return rescue_smoke_pending(m)
	if not is_inf(float(s.thrown)):
		return false
	var by = s.by
	if not is_instance_valid(by) or by.body.dead or by.body.downed or by.body.smokes <= 0:
		return false
	return _now() - float(s.since) <= RESCUE_SMOKE_THROW_HOLD








func _rescue_exposed(m) -> bool:
	if not is_instance_valid(m):
		return false
	var c: Soldier = m.body
	if not in_contact() and c.downed_t > RESCUE_SMOKE_QUIET:
		return false
	var danger: = _rescue_danger(m, true)
	if danger == Vector3.INF:
		return false
	var at: = c.global_position + Vector3.UP * 0.5
	var d: = Vector2(danger.x - at.x, danger.z - at.z).length()
	if d < RESCUE_SMOKE_RANGE.x or d > RESCUE_SMOKE_RANGE.y:
		return false
	var world: = c.get_world_3d()
	if world == null:
		return false
	var q: = PhysicsRayQueryParameters3D.create(danger, at, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	if not world.direct_space_state.intersect_ray(q).is_empty():
		return false
	return not _smoke_between(danger, at)






func _rehand_rescue_smoke(m) -> void :
	var s = rescue_smoke.get(m)
	if s == null or not is_inf(float(s.thrown)) or bool(s.get("rehanded", false)):
		return
	if _now() - float(s.since) < RESCUE_SMOKE_REHAND:
		return
	s.rehanded = true
	var c: Soldier = m.body
	var to: Vector3 = s.danger - c.global_position
	to.y = 0.0
	var dist: = to.length()
	if dist < 0.1:
		return
	var near_out: = minf(RESCUE_SMOKE_OUT_MIN, dist * RESCUE_SMOKE_OUT_SHARE)
	var far_out: = maxf(near_out, dist * RESCUE_SMOKE_OUT_SHARE)
	var was = s.by
	s.by = null
	var pick: = _smoke_thrower(c.global_position, to / dist, near_out, far_out, null, was)
	if pick.is_empty():
		s.by = was
		return
	s.by = pick[0]
	s.at = pick[1]
	s.since = _now()



func rescue_smoke_task(who) -> Vector3:
	var now: = _now()
	for m in rescue_smoke:
		var s = rescue_smoke[m]
		if s.by == who and is_inf(float(s.thrown))\
		and now - float(s.since) <= RESCUE_SMOKE_LIFE:
			return s.at



	return ESCORT_COVER.task(self, who)



func rescue_smoke_thrown(who) -> void :

	if TickCrew.phase:
		TickCrew.note(rescue_smoke_thrown.bind(who))
		return
	var now: = _now()
	for m in rescue_smoke:
		var s = rescue_smoke[m]

		if s.by == who and is_inf(float(s.thrown)) and now - float(s.since) <= RESCUE_SMOKE_LIFE:
			s.thrown = now
			rescue_smokes_thrown += 1
			return

	ESCORT_COVER.thrown(self, who)












static var danger_fast: bool = not UserArgs.args.has("--oldrescuedanger")
static var danger_rays: = 0
var _dg_s: = PackedFloat64Array()
var _dg_eye: = PackedVector3Array()


func _rescue_danger(m, any: = false) -> Vector3:
	if danger_fast:
		return _rescue_danger_fast(m, any)
	return _rescue_danger_old(m, any)


func _rescue_danger_fast(m, any: bool) -> Vector3:
	var c: Soldier = m.body
	var at: = c.global_position + Vector3.UP * 0.5
	var world: = c.get_world_3d()
	var space: PhysicsDirectSpaceState3D = world.direct_space_state if world != null else null
	var best: = Vector3.INF
	if space != null:
		_dg_s.clear()
		_dg_eye.clear()
		for id in known:
			var e = known[id].enemy
			if not is_instance_valid(e) or e.dead or e.downed:
				continue
			var eye: Vector3 = e.eye_position()
			_dg_eye.append(eye)
			_dg_s.append(float(e.suppression) + eye.distance_to(at) * 0.004)
		if not _dg_s.is_empty():
			var order: = _dg_s.duplicate()
			order.sort()
			for sc in order:
				var i: = _dg_s.find(sc)
				if i < 0:
					continue
				_dg_s[i] = INF
				var eye2: = _dg_eye[i]
				if not TickCrew.phase or TickCrew.tally(&"Squad.danger_rays"):
					danger_rays += 1
				var q: = PhysicsRayQueryParameters3D.create(eye2, at, Soldier.LAYER_WORLD)
				q.collide_with_areas = false
				if not space.intersect_ray(q).is_empty() or _smoke_between(eye2, at):
					continue
				best = eye2
				break
	if best == Vector3.INF and c.downed_from != Vector3.INF:
		best = c.downed_from
	if best == Vector3.INF and any:
		var near_d: = INF
		for id in known:
			var p: Vector3 = known[id].pos
			var dd: = p.distance_squared_to(at)
			if dd < near_d:
				near_d = dd
				best = p + Vector3.UP * 1.5
	return best


func _rescue_danger_old(m, any: = false) -> Vector3:
	var c: Soldier = m.body
	var at: = c.global_position + Vector3.UP * 0.5
	var world: = c.get_world_3d()
	var space: PhysicsDirectSpaceState3D = world.direct_space_state if world != null else null
	var best: = Vector3.INF
	var best_s: = INF
	if space != null:
		for id in known:
			var e = known[id].enemy
			if not is_instance_valid(e) or e.dead or e.downed:
				continue
			var eye: Vector3 = e.eye_position()
			var q: = PhysicsRayQueryParameters3D.create(eye, at, Soldier.LAYER_WORLD)
			q.collide_with_areas = false
			if not space.intersect_ray(q).is_empty() or _smoke_between(eye, at):
				continue
			var s: float = e.suppression + eye.distance_to(at) * 0.004
			if s < best_s:
				best_s = s
				best = eye
	if best == Vector3.INF and c.downed_from != Vector3.INF:
		best = c.downed_from
	if best == Vector3.INF and any:
		var near_d: = INF
		for id in known:
			var p: Vector3 = known[id].pos
			var dd: = p.distance_squared_to(at)
			if dd < near_d:
				near_d = dd
				best = p + Vector3.UP * 1.5
	return best







func _smoke_thrower(from: Vector3, dir: Vector3, lo: float, hi: float, prefer, skip = null) -> Array:
	var reach: = Grenade.max_range( - Soldier.THROW_RELEASE_H, SmokeGrenade.cap()) * 0.94
	var point_for: = func(h) -> Vector3:
		if not is_instance_valid(h) or h.body.smokes <= 0 or h.body.throwing\
		or h.suspended or h.body.evac_job != null or h.body.carrier != null\
		or h._obeying()\
		or h.body.suppression > SoldierBrain.SMOKE_SUPPRESSION:



			return Vector3.INF
		var p: Vector3 = h.body.global_position
		var best: = Vector3.INF
		var best_off: = INF
		for k in 9:
			var out: = lerpf(lo, hi, float(k) / 8.0)
			var at: = from + dir * out
			at.y = from.y
			if Vector2(at.x - p.x, at.z - p.z).length() > reach:
				continue
			var off: = absf(out - RESCUE_SMOKE_OUT)
			if off < best_off:
				best_off = off
				best = at
		return best
	if prefer != null:
		var mine: Vector3 = point_for.call(prefer)
		if mine != Vector3.INF:
			return [prefer, mine]
	var who = null
	var who_at: = Vector3.INF
	var who_d: = INF
	for h in alive():
		if h == skip:
			continue
		var at: Vector3 = point_for.call(h)
		if at == Vector3.INF:
			continue
		var d: float = h.body.global_position.distance_to(at)
		if d < who_d:
			who_d = d
			who = h
			who_at = at
	return [] if who == null else [who, who_at]





func _likely_rescuer(m, able: Array, busy: Dictionary):
	var best = null
	var best_d: = INF
	for h in able:
		if busy.has(h) or h.body.suppression > CALM_SUPPRESSION:
			continue
		var d: float = h.body.global_position.distance_to(m.body.global_position)
		if d < best_d:
			best_d = d
			best = h
	return best


const SQUAD_SIGNS: = preload("res://scripts/ai/squad_signs.gd")
const SIG_GAP: = 2.4
const SIG_SQUAD_GAP: = 0.6

var _sig_at: = {}
var _sig_last: = -99.0
var _orders_said: = {}




func tell(from, kind: int, at: = Vector3.ZERO, directed: = false) -> bool:
	if from == null or not is_instance_valid(from):
		return false
	if from.body.dead or from.body.downed or from.body.signalling():
		return false
	var now: = _now()
	if now - _sig_last < SIG_SQUAD_GAP:
		return false
	if now - float(_sig_at.get(from, -99.0)) < SIG_GAP:
		return false
	from.body.signal_to(kind, at, directed)

	if directed and kind >= SoldierPose.Sign.SUPPRESS and kind <= SoldierPose.Sign.MOVE_UP:
		SQUAD_SIGNS.told(self, from, at)
	_sig_at[from] = now
	_sig_last = now
	return true




func _at_man(m) -> Vector3:
	return m.body.global_position + Vector3.UP * 1.15






























enum Tactic{SUCCESSIVE, LEAPFROG, PEEL}

var tactic: int = Tactic.SUCCESSIVE



var _bound_next = null
var _bound_at: = -99.0

var _element: = {}

const BOUND_TIMEOUT: = 5.5




const BOUND_RESTART: = 2.5
var _bound_idle: = -99.0







func report_set(who) -> void :
	if who == null or plan == Plan.ADVANCE and not in_contact():
		return


	if not in_contact():
		return
	var nxt = _next_bounder(who)
	if nxt == null:
		return



	if not tell(who, SoldierPose.Sign.MOVE_UP, _at_man(nxt), true):
		return
	_bound_next = nxt
	_bound_at = _now()





func _advance_bearing() -> Vector3:
	var c: = centre()
	var to: = objective - c
	if focus != null and to.length_squared() < 9.0:
		to = focus.global_position - c
	to.y = 0.0
	if to.length_squared() < 0.01:
		return Vector3.FORWARD
	return to.normalized()


func _bound_eligible(m, who) -> bool:
	if m == who or _movers.has(m):
		return false


	if m.has_order() or m.body.being_dragged:
		return false
	if rescuer.has(m) or rescuer.values().has(m):
		return false
	return true


func _next_bounder(who):
	var fwd: = _advance_bearing()
	var here: Vector3 = who.body.global_position
	var best = null
	var best_k: = -1000000000.0

	for m in alive():
		if not _bound_eligible(m, who):
			continue


		var back: float = (here - m.body.global_position).dot(fwd)
		var k: = 0.0
		match tactic:
			Tactic.SUCCESSIVE:
				if back <= 0.5:
					continue
				k = back
			Tactic.LEAPFROG:

				if _element.get(m, 0) == _element.get(who, 0):
					continue
				k = back
			Tactic.PEEL:


				if focus == null:
					k = - back
				else:
					k = - m.body.global_position.distance_to(focus.global_position)
		if k > best_k:
			best_k = k
			best = m
	return best





func _pick_tactic() -> void :
	if plan == Plan.RECOVER or cmd == Cmd.NONE and _withdrawing():
		tactic = Tactic.PEEL
		return
	tactic = Tactic.LEAPFROG if alive().size() >= 4 else Tactic.SUCCESSIVE




func _withdrawing() -> bool:
	var live: = alive()
	if live.size() < 2:
		return false
	var n: = 0
	for m in live:
		if m.state == SoldierBrain.State.WITHDRAW:
			n += 1
	return float(n) / float(live.size()) >= 0.4




func _bound_restart() -> void :
	if not in_contact() or _bound_next != null or not _movers.is_empty():
		_bound_idle = _now()
		return
	if _now() - _bound_idle < BOUND_RESTART:
		return
	_bound_idle = _now()
	var fwd: = _advance_bearing()
	var lead = null
	var lead_k: = -1000000000.0
	for m in alive():
		var k: float = m.body.global_position.dot(fwd)
		if k > lead_k:
			lead_k = k
			lead = m
	if lead != null:
		report_set(lead)


func _now() -> float:
	return float(SimClock.ms()) * 0.001
