class_name FieldGeneral
extends Node





































































































enum Phase{FORM, ADVANCE, ATTACK, REGROUP, DEFEND}


const RTS_RECON: = preload("res://scripts/logistics/rts_recon.gd")
const PHASE_NAME: = ["FORM", "ADVANCE", "ATTACK", "REGROUP", "DEFEND"]
enum Role{NONE, BOUND, WATCH, FIREBASE, FLANK, ASSAULT, RESERVE, HOLD, OWN}
const ROLE_NAME: = ["--", "BOUND", "WATCH", "FIREBASE", "FLANK", "ASSAULT", "RESERVE", 
	"HOLD", "OWN"]

static var enabled: = not UserArgs.args.has("--nosandboxgeneral")
static var log_on: = UserArgs.args.has("--log")




const THINK: = 1.25


const FORM_T: = 6.0





const SQUAD_MEN: = 8
const SQUAD_MIN: = 4


const SUPPORT_KINDS: = [SoldierClass.Kind.MORTAR, SoldierClass.Kind.MORTAR_AMMO, 
	SoldierClass.Kind.DRONE, SoldierClass.Kind.ATGM, SoldierClass.Kind.ATGM_AMMO]


const NOT_DEALT: = [SoldierClass.Kind.CREW, SoldierClass.Kind.PORTER, 

	SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER, 
	SoldierClass.Kind.MEDEVAC]






const TRAVEL_R: = 170.0



const BOUND: = 35.0


const STOP_SHORT: = 40.0


const BOUND_WAIT: = 4.0
const BOUND_MAX: = 60.0

const FRONTAGE: = 22.0

const TROOP_BACK: = 38.0


const TROOP_RESTEP: = 20.0

const TROOP_BOUND: = 60.0



const FRESH: = 10.0
const MEMORY: = 75.0

const CLUSTER_R: = 35.0




const ENGAGE_R: = 120.0






const FIREBASE_SPACING: = 24.0




const RELAY_REACH: = 70.0


const DANGER_CLOSE: = 35.0

const ARRIVE_R: = 12.0


const RETARGET: = 30.0
const FOLLOW_R: = 75.0

const CLEAR_T: = 14.0

const ASSAULT_AFTER: = 10.0

const FIX_FIRST: = 14.0



const REASSAULT: = 9.0









const HULL_POST: = 55.0
const CARRIER_POST: = 50.0
const HULL_SPREAD: = 16.0


const RESERVE_BACK: = 80.0
const SUPPORT_POST: = 100.0
const SUPPORT_NEAR: = 60.0
const SUPPORT_FAR: = 180.0

const MORTAR_GAP: = 18.0

const BREAK_SHARE: = 0.5


const ATTACK_STALL: = 150.0

const RELAY_R: = 60.0
const RELAY_FRESH: = 6.0




const RATIO_DEFEND: = 0.55
const RATIO_ATTACK: = 0.85

const PHASE_MIN: = 6.0

const REGROUP_T: = 8.0

const DEFEND_PROBE: = 45.0




const HALT_QUIET: = 8.0
const HALT_MAX: = 25.0

const WITHDRAW_DIST: = 40.0








const ORDER_BUDGET_US: = 1000
const DEFER: = 0.12

const SLOW_PASS_US: = 3000




const STORM_HOLD: = 25.0

const STORM_POST: = 11.0

const STORM_NEAR: = 30.0

const ROUTE_REACHED: = 32.0


const CROSS_NEAR: = 14.0


const EDGE_KEEP: = 10.0

const SAME_AT: = 10.0
const HULL_SAME: = 6.0






const PUSH_TRAVEL_R: = 120.0
const PUSH_BOUND: = 50.0
const PUSH_BOUND_WAIT: = 1.0
const PUSH_HALT_QUIET: = 3.0
const PUSH_HALT_MAX: = 6.0
const PUSH_FIX_FIRST: = 5.0
const PUSH_ASSAULT_AFTER: = 4.0
const PUSH_GO_ANYWAY: = 45.0
const PUSH_REASSAULT: = 3.0
const PUSH_BREAK_SHARE: = 0.2
const PUSH_STORM_HOLD: = 6.0
const PUSH_ATTACK_STALL: = 60.0
const PUSH_HULL_POST: = 30.0
const PUSH_CARRIER_POST: = 26.0
const PUSH_TROOP_BACK: = 12.0


class Front:
	extends RefCounted
	var team: = 0
	var enemy: = 1
	var squads: Array = []
	var support = null
	var troop: Array = []
	var home: = {}
	var lane: = {}
	var phase: = 0
	var phase_t: = 0.0
	var next_t: = 0.0
	var log_t: = 0.0

	var seen: = {}

	var looked: Array = []

	var bounding: = false
	var bound_group: = 0
	var bound_t: = 0.0
	var bound_done_t: = -1.0
	var bound_line: = INF
	var bound_n: = 0
	var troop_at: = Vector3.INF
	var troop_group: = 0
	var troop_t: = 0.0

	var attack_at: = Vector3.INF
	var back: = Vector3.BACK
	var attack_t: = 0.0
	var attack_peak: = 0.0
	var quiet_t: = 0.0
	var progress_t: = 0.0
	var progress_mark: = INF
	var roles: = {}
	var role_n: = -1
	var hooks: = {}
	var flank_in_t: = -1.0
	var fix_t: = -1.0
	var jobs: = {}
	var given: = {}
	var drove: = {}
	var posts: = {}
	var mortar_t: = {}
	var strong_t: = -1.0
	var ours_last: = -1.0
	var loss_t: = - INF
	var halt_t: = -1.0
	var why: = ""
	var ratio: = 1.0
	var ours: = 0.0
	var theirs: = 0.0

	var counts: = {}

	var holding_t: = -1.0


	var route: Array = []
	var route_i: = 0


var game: Node = null
var sides: = {}

var storm_at: = Vector3.INF


var group: = false

var skip_teams: Array = []



var search: Callable = Callable()


var hear_r: = INF


var keep_in: Callable = Callable()




var in_hand: = {}






var push: = false
var travel_r: = TRAVEL_R
var bound_d: = BOUND
var bound_wait: = BOUND_WAIT
var halt_quiet: = HALT_QUIET
var halt_max: = HALT_MAX
var fix_first: = FIX_FIRST
var assault_after: = ASSAULT_AFTER
var go_anyway: = 120.0
var reassault: = REASSAULT
var break_share: = BREAK_SHARE
var storm_hold: = STORM_HOLD
var attack_stall: = ATTACK_STALL
var hull_post: = HULL_POST
var carrier_post: = CARRIER_POST
var troop_back: = TROOP_BACK


var batteries: = {}
var _spent_us: = 0
var _held: = false



func push_on() -> void :
	push = true
	travel_r = PUSH_TRAVEL_R
	bound_d = PUSH_BOUND
	bound_wait = PUSH_BOUND_WAIT
	halt_quiet = PUSH_HALT_QUIET
	halt_max = PUSH_HALT_MAX
	fix_first = PUSH_FIX_FIRST
	assault_after = PUSH_ASSAULT_AFTER
	go_anyway = PUSH_GO_ANYWAY
	reassault = PUSH_REASSAULT
	break_share = PUSH_BREAK_SHARE
	storm_hold = PUSH_STORM_HOLD
	attack_stall = PUSH_ATTACK_STALL
	hull_post = PUSH_HULL_POST
	carrier_post = PUSH_CARRIER_POST
	troop_back = PUSH_TROOP_BACK


func _now() -> float:
	return float(SimClock.ms()) * 0.001



func setup(g: Node) -> void :
	game = g
	name = "FieldGeneral"
	for t in g.cfg.teams:
		if g.human_team(t) or skip_teams.has(t):
			continue
		var sd: = Front.new()
		sd.team = t
		sd.enemy = _enemy_of(t)
		sd.phase = Phase.FORM
		sd.phase_t = _now()
		sd.next_t = _now() + 0.4 + 0.35 * float(sides.size())
		sd.quiet_t = _now()
		sides[t] = sd
	for t in sides:
		_organise(sides[t])




func add_side(t: int) -> void :
	if sides.has(t) or game == null:
		return
	var sd: = Front.new()
	sd.team = t
	sd.enemy = _enemy_of(t)
	sd.phase = Phase.FORM
	sd.phase_t = _now()
	sd.next_t = _now() + 0.4
	sd.quiet_t = _now()
	sides[t] = sd
	skip_teams.erase(t)
	_organise(sd)


func drop_side(t: int) -> void :
	sides.erase(t)
	if not skip_teams.has(t):
		skip_teams.append(t)




func setup_group(g: Node, team: int, men: Array, hulls: Array, at: Vector3) -> void :
	game = g
	name = "FieldGeneral"
	group = true
	storm_at = _flat(at)
	var sd: = Front.new()
	sd.team = team
	sd.enemy = _enemy_of(team)
	sd.phase = Phase.FORM
	sd.phase_t = _now()
	sd.next_t = _now() + 0.4
	sd.quiet_t = _now()
	sides[team] = sd
	_form(sd, _dealable(sd, men), _free_hulls(sd, hulls))




func take_in(team: int, men: Array, hulls: Array) -> void :
	var sd: Front = sides.get(team)
	if sd == null:
		return
	var m: = _dealable(sd, men)
	var h: = _free_hulls(sd, hulls)
	if m.is_empty() and h.is_empty():
		return


	if m.size() < SQUAD_MIN and not _rifles(sd).is_empty():
		var rest: Array = []
		for b in m:
			if SUPPORT_KINDS.has(b.body.cls.kind):
				rest.append(b)
				continue
			var best = null
			var best_d: = 120.0
			for sq in _rifles(sd):
				if sq.alive().size() >= SquadBook.CAP:
					continue
				var d: = _dist(sq.centre(), b.body.global_position)
				if d < best_d:
					best_d = d
					best = sq
			if best != null:
				SquadBook.join(game, best, [b])
				_add(sd, &"joined")
			else:
				rest.append(b)
		m = rest
		if m.is_empty() and h.is_empty():
			return
	_form(sd, m, h)




func _dealable(sd: Front, men: Array) -> Array:
	var out: Array = []
	for b in men:
		if b == null or not is_instance_valid(b) or b.net_stub:
			continue
		var s = b.body
		if s == null or not is_instance_valid(s) or s.team != sd.team or s.dead\
		or s.downed or s.surrendered or s.carrier != null or NOT_DEALT.has(s.cls.kind):
			continue
		if b.squad != null and is_instance_valid(b.squad) and (b.squad.medical\
		or sd.squads.has(b.squad) or b.squad == sd.support):
			continue
		out.append(b)
	return out




func _free_hulls(sd: Front, hulls: Array) -> Array:
	var out: Array = []
	for v in hulls:
		if _fighting_hull(v) and v.team == sd.team and v.pit == null\
		and not sd.troop.has(v) and not sd.home.has(v.get_instance_id()):
			out.append(v)
	return out


func _enemy_of(t: int) -> int:
	for o in game.cfg.teams:
		if o != t:
			return o
	return 1 - t




func commanded(v) -> bool:
	if v == null or not is_instance_valid(v) or not sides.has(v.team):
		return false

	if group:
		var sd: Front = sides[v.team]
		return _fighting_hull(v) and (sd.troop.has(v) or sd.home.has(v.get_instance_id()))
	return _fighting_hull(v)




static func _fighting_hull(v) -> bool:
	return v != null and is_instance_valid(v) and not v.dead and v.heli == null\
	and not v.is_battery() and not v.is_logistics() and v.bridger == null



func idle_step(_budget_us: int) -> bool:
	if not enabled or game == null or game.get("arena") == null:
		return false
	var now: = _now()
	var ran: = false
	for t in sides:
		var sd: Front = sides[t]
		if now < sd.next_t:
			continue
		sd.next_t = now + THINK
		_think(sd, now)
		ran = true
		break
	return ran






func _organise(sd: Front) -> void :
	var men: Array = []
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != sd.team or s.dead or s.downed\
		or s.surrendered or s.carrier != null:
			continue
		var b = s.brain
		if b == null or not is_instance_valid(b) or b.net_stub:
			continue
		if b.squad != null and is_instance_valid(b.squad) and b.squad.medical:
			continue
		if NOT_DEALT.has(s.cls.kind):
			continue
		men.append(b)
	var hulls: Array = []
	for v in game.vehicles:
		if v.team == sd.team and _fighting_hull(v) and v.pit == null:
			hulls.append(v)
	_form(sd, men, hulls)





func _form(sd: Front, men: Array, hulls: Array) -> void :
	var sup: Array = []
	var rifles: Array = []
	for b in men:
		if SUPPORT_KINDS.has(b.body.cls.kind):
			sup.append(b)
		else:
			rifles.append(b)

	var c: = _mean_of(men, hulls)
	var ax: = _flat(_enemy_way(sd, c) - c)
	ax = ax.normalized() if ax.length_squared() > 1.0 else Vector3.FORWARD
	var lat: = Vector3( - ax.z, 0.0, ax.x)






	var n: = 0
	if not rifles.is_empty():
		n = clampi(roundi(float(rifles.size()) / float(SQUAD_MEN)), 1, 
			maxi(1, rifles.size() / SQUAD_MIN))
	var groups: Array = []
	for i in n:
		groups.append([])
	var by_kind: = {}
	for b in rifles:
		var k: int = b.body.cls.kind
		if not by_kind.has(k):
			by_kind[k] = []
		by_kind[k].append(b)
	var kinds: Array = by_kind.keys()
	kinds.sort_custom( func(a, b) -> bool:
		return (by_kind[a] as Array).size() < (by_kind[b] as Array).size())
	var cursor: = 0
	for k in kinds:
		var arr: Array = by_kind[k]
		arr.sort_custom( func(a, b) -> bool:
			return a.body.global_position.dot(lat) < b.body.global_position.dot(lat))
		for j in arr.size():
			groups[cursor % n].append(arr[j])
			cursor += 1
	for grp in groups:
		if grp.is_empty():
			continue
		var sq = SquadBook.form(game, sd.team, grp, [])
		if sq != null:
			sd.squads.append(sq)
	if not sup.is_empty():

		if sd.support != null and is_instance_valid(sd.support)\
		and not sd.support.alive().is_empty():
			SquadBook.join(game, sd.support, sup)
		else:
			sd.support = SquadBook.form(game, sd.team, sup, [])
	_add(sd, &"formed", sd.squads.size() + (1 if sd.support != null else 0))



	var free: = hulls.duplicate()
	for pass_i in 3:
		for sq in sd.squads:
			if _squad_hull(sd, sq) != null:
				continue
			var best = null
			var best_d: = INF
			for v in free:
				var fits: bool = (pass_i == 0 and v.is_transport())\
				or (pass_i == 1 and v.is_tank()) or pass_i == 2
				if not fits:
					continue
				var d: float = v.global_position.distance_squared_to(sq.centre())
				if d < best_d:
					best_d = d
					best = v
			if best != null:
				free.erase(best)
				SquadBook.attach_hull(game, sq, best)
				sd.home[best.get_instance_id()] = sq


				if sd.phase == Phase.ATTACK or sd.phase == Phase.DEFEND:
					SquadBook.detach_hull(game, best)
				_add(sd, &"attached")

	for v in free:
		if not sd.troop.has(v):
			sd.troop.append(v)
	_add(sd, &"troop", free.size())
	_lanes(sd, ax)
	_event(sd, "formed %d squads%s, %d hulls with them, %d in the troop" % [
		sd.squads.size(), " and a support squad" if sd.support != null else "", 
		sd.home.size(), sd.troop.size()])



func _squad_hull(sd: Front, sq):
	for id in sd.home:
		if sd.home[id] == sq:
			return instance_from_id(id)
	return null




func _lanes(sd: Front, ax: Vector3) -> void :
	var lat: = Vector3( - ax.z, 0.0, ax.x)
	var live: = _rifles(sd)
	live.sort_custom( func(a, b) -> bool:
		return (a.centre() as Vector3).dot(lat) < (b.centre() as Vector3).dot(lat))
	sd.lane.clear()
	for i in live.size():
		sd.lane[live[i].get_instance_id()] = float(i) - float(live.size() - 1) * 0.5



func _rifles(sd: Front) -> Array:
	var out: Array = []
	for sq in sd.squads:
		if is_instance_valid(sq) and not sq.alive().is_empty()\
		and (in_hand.is_empty() or not in_hand.has(sq.get_instance_id())):
			out.append(sq)
	return out



func _able(sd: Front) -> Array:
	var out: Array = []
	for sq in sd.squads:
		if is_instance_valid(sq) and sq.alive().size() >= 2\
		and (in_hand.is_empty() or not in_hand.has(sq.get_instance_id())):
			out.append(sq)
	return out




func _hulls_in_hand(sd: Front) -> Array:
	var out: Array = []
	for v in sd.troop:
		if _fighting_hull(v):
			out.append(v)
	if sd.phase == Phase.ATTACK or sd.phase == Phase.DEFEND:
		for id in sd.home:
			var v = instance_from_id(id)
			if _fighting_hull(v) and not out.has(v):
				out.append(v)
	return out



func _hand_hulls(sd: Front, to_squads: bool) -> void :
	for id in sd.home.keys():
		var v = instance_from_id(id)
		var sq = sd.home[id]
		if not _fighting_hull(v) or not is_instance_valid(sq):
			sd.home.erase(id)
			continue
		if not in_hand.is_empty() and in_hand.has(id):
			continue
		if to_squads:

			if sq.alive().is_empty():
				sd.home.erase(id)
				if not sd.troop.has(v):
					sd.troop.append(v)
				sd.drove.erase(id)
				continue
			SquadBook.attach_hull(game, sq, v)
		else:
			SquadBook.detach_hull(game, v)
		sd.drove.erase(id)




func _prune_home(sd: Front) -> void :
	for id in sd.home.keys():
		var v = instance_from_id(id)
		var sq = sd.home[id]
		if not _fighting_hull(v):
			sd.home.erase(id)
			continue
		if is_instance_valid(sq) and not sq.alive().is_empty():
			continue
		sd.home.erase(id)
		if is_instance_valid(sq):
			SquadBook.detach_hull(game, v)
		if not sd.troop.has(v):
			sd.troop.append(v)
		sd.drove.erase(id)
		sd.troop_at = Vector3.INF




func _picture(sd: Front, now: float) -> void :
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != sd.team:
			continue
		for id in sq.known:
			var k: Dictionary = sq.known[id]
			var e = k.enemy
			if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
				continue
			var rec = sd.seen.get(id)
			if rec == null or float(k.time) > float(rec.t):
				sd.seen[id] = {"e": e, "pos": k.pos, "t": float(k.time), "w": 1.0, 
					"hull": false}






	var ears: Array = _ears(sd) if hear_r < INF else []
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team == sd.team or v.heli != null\
		or v.is_logistics() or v.is_battery():
			continue
		if hear_r < INF and not _heard(ears, v.global_position):
			continue
		sd.seen[v.get_instance_id()] = {"e": v, "pos": _flat(v.global_position), "t": now, 
			"w": _hull_weight(v), "hull": true}
	for id in sd.seen.keys():
		var r: Dictionary = sd.seen[id]
		var e = r.e
		if not is_instance_valid(e) or e.dead or now - float(r.t) > MEMORY\
		or ( not bool(r.hull) and (e.downed or e.surrendered)):
			sd.seen.erase(id)




static func _hull_weight(v) -> float:
	if v.is_tank():
		return 5.0
	if v.is_ifv():
		return 3.5

	if v.is_apc():
		return 3.0
	if v.is_transport():
		return 2.5
	return 1.5





func _cluster(sd: Front, from: Vector3, reach: float, now: float, 
		memory: = false) -> Dictionary:
	var life: = MEMORY if memory else FRESH
	var seed_at: = Vector3.INF
	var best: = reach
	for id in sd.seen:
		var r: Dictionary = sd.seen[id]
		if now - float(r.t) > life:
			continue
		var d: = _dist(from, r.pos)
		if d < best:
			best = d
			seed_at = r.pos
	if seed_at == Vector3.INF:
		return {}


	var at: = seed_at
	var w: = 0.0
	var n: = 0
	for _pass in 2:
		var c: = Vector3.ZERO
		w = 0.0
		n = 0
		for id in sd.seen:
			var r: Dictionary = sd.seen[id]
			if now - float(r.t) > life or _dist(at, r.pos) > CLUSTER_R:
				continue
			var rw: = float(r.w)
			c += _flat(r.pos) * rw
			w += rw
			n += 1
		if w > 0.0:
			at = c / w
	return {"at": at, "w": w, "n": n}




func _fight_near(sd: Front, now: float) -> Dictionary:
	var ours: Array = []
	for sq in _rifles(sd):
		ours.append(sq.centre())
	for v in game.vehicles:
		if is_instance_valid(v) and v.team == sd.team and _fighting_hull(v)\
		and ( not group or sd.troop.has(v) or sd.home.has(v.get_instance_id())):
			ours.append(v.global_position)
	var best_d: = ENGAGE_R
	var from: = Vector3.INF
	for id in sd.seen:
		var r: Dictionary = sd.seen[id]
		if now - float(r.t) > FRESH:
			continue
		for p in ours:
			var d: = _dist(p, r.pos)
			if d < best_d:
				best_d = d
				from = r.pos
	if from == Vector3.INF:
		return {}
	return _cluster(sd, from, 1.0, now)




func _theirs(sd: Front) -> float:
	var w: = 0.0
	for id in sd.seen:
		w += float(sd.seen[id].w)
	return w


func _ours(sd: Front) -> float:
	var n: = 0.0
	for s in game.soldiers:
		if is_instance_valid(s) and s.team == sd.team and not s.dead and not s.downed\
		and not s.surrendered:
			n += 1.0
	for v in game.vehicles:
		if v.team == sd.team and _fighting_hull(v):
			n += _hull_weight(v)
	return n



func _centre(sd: Front) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for sq in _rifles(sd):
		c += sq.centre()
		n += 1
	if n == 0:
		for v in sd.troop:
			if _fighting_hull(v):
				c += v.global_position
				n += 1
	return _flat(c / float(n)) if n > 0 else Vector3.INF




func _objective(sd: Front, from: Vector3, now: float) -> Vector3:
	var o: = _objective_any(sd, from, now)
	if keep_in.is_valid() and o != Vector3.INF:
		return _ground(keep_in.call(o))
	return o


func _objective_any(sd: Front, from: Vector3, now: float) -> Vector3:


	if not sd.route.is_empty():
		return _route_point(sd, from)
	var cl: = _cluster(sd, from, 2000.0, now, true)
	if not cl.is_empty() and not _was_looked(sd, cl.at):
		return cl.at

	if storm_at != Vector3.INF:
		return storm_at

	if search.is_valid():
		return _ground(search.call(self, sd, from))
	var h: Vector3 = _flat(game._home(sd.enemy))
	if not _was_looked(sd, h):
		return h

	var k: = sd.looked.size()
	var r: float = float(game.arena.half) * 0.45
	var a: = TAU * float(k) / 5.0 + 0.6 * float(sd.team)
	return _ground(Vector3(cos(a) * r, 0.0, sin(a) * r))




func _route_point(sd: Front, from: Vector3) -> Vector3:
	sd.route_i = clampi(sd.route_i, 0, sd.route.size() - 1)
	while sd.route_i < sd.route.size() - 1 and from != Vector3.INF\
	and _dist(from, sd.route[sd.route_i]) < ROUTE_REACHED:
		_event(sd, "waypoint %d reached" % (sd.route_i + 1))
		sd.route_i += 1
		sd.bound_line = INF
		sd.bounding = false
	return _ground(sd.route[sd.route_i])




func _storm_of(sd: Front) -> Vector3:
	if not sd.route.is_empty() and sd.route_i >= sd.route.size() - 1:
		return _ground(sd.route[sd.route.size() - 1])
	return storm_at




func _enemy_way(sd: Front, from: Vector3) -> Vector3:
	if search.is_valid():
		return _ground(search.call(self, sd, from if from != Vector3.INF else Vector3.ZERO))
	return game._home(sd.enemy)



func _ears(sd: Front) -> Array:
	var out: Array = []
	for sq in game.squads:
		if is_instance_valid(sq) and sq.team == sd.team and not sq.alive().is_empty():
			out.append(sq.centre())
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == sd.team:
			out.append(v.global_position)
	return out


func _heard(ears: Array, at: Vector3) -> bool:
	for p: Vector3 in ears:
		if absf(p.x - at.x) < hear_r and absf(p.z - at.z) < hear_r\
		and Vector2(p.x - at.x, p.z - at.z).length() < hear_r:
			return true
	return false




func _looked(sd: Front, p: Vector3) -> void :
	sd.looked.append(_flat(p))
	while sd.looked.size() > 6:
		sd.looked.pop_front()


func _was_looked(sd: Front, p: Vector3) -> bool:
	for q: Vector3 in sd.looked:
		if _dist(p, q) < 40.0:
			return true
	return false




func _think(sd: Front, now: float) -> void :
	var t0: = Time.get_ticks_usec()
	_spent_us = 0
	_held = false
	_prune_home(sd)
	_picture(sd, now)
	var t_pic: = Time.get_ticks_usec() - t0
	var c: = _centre(sd)
	if c == Vector3.INF and (sd.support == null or not is_instance_valid(sd.support)
			or sd.support.alive().is_empty()):
		return
	sd.ours = _ours(sd)
	if sd.ours_last >= 0.0 and sd.ours < sd.ours_last - 0.5:
		sd.loss_t = now
	sd.ours_last = sd.ours
	sd.theirs = _theirs(sd)
	sd.ratio = sd.ours / maxf(sd.theirs, 0.5)
	var fight: = {} if c == Vector3.INF else _fight_near(sd, now)
	_posture(sd, fight, now)
	match sd.phase:
		Phase.FORM:
			if not fight.is_empty():
				_to_fight(sd, fight, now)
			elif now - sd.phase_t >= FORM_T or _all_firm(sd):
				_go(sd, Phase.ADVANCE, "formed up")
		Phase.ADVANCE:
			if not fight.is_empty():
				sd.halt_t = -1.0
				_to_fight(sd, fight, now)
			elif _halted(sd, c, now):
				pass
			else:
				_advance(sd, c, now)
		Phase.ATTACK:
			_attack(sd, now)
		Phase.REGROUP:
			if not fight.is_empty() and now - sd.phase_t > 2.0:
				_to_fight(sd, fight, now)
			else:
				_regroup(sd, now)
		Phase.DEFEND:
			_defend(sd, fight, now)
	var t_sup: = Time.get_ticks_usec()
	_support(sd, now)

	FieldBatteries.step(self, sd, now, batteries)

	RTS_RECON.field_step(game, sd.team, sd.seen, c, _enemy_way(sd, c), now)
	t_sup = Time.get_ticks_usec() - t_sup
	if _held:
		sd.next_t = now + DEFER
		_add(sd, &"deferred")
	var us: = Time.get_ticks_usec() - t0


	if log_on and us > SLOW_PASS_US:
		print("[general] %s slow pass %d us: picture %d, orders %d, support %d, the rest %d (%s)" % [
			Game.TEAM_NAME[sd.team % Game.TEAM_NAME.size()], us, t_pic, _spent_us, t_sup, 
			us - t_pic - _spent_us - t_sup, PHASE_NAME[sd.phase]])
	_add(sd, &"us", us)
	_add(sd, &"passes")
	if us > int(sd.counts.get(&"us_max", 0)):
		sd.counts[&"us_max"] = us
	if log_on and now - sd.log_t >= 10.0:
		sd.log_t = now
		print(summary(sd.team))



func _to_fight(sd: Front, fight: Dictionary, now: float) -> void :
	if sd.ratio < RATIO_DEFEND and not push:
		_go(sd, Phase.DEFEND, "contact, outnumbered %.2f" % sd.ratio)
		return
	_begin_attack(sd, fight.at, now)





func _posture(sd: Front, fight: Dictionary, now: float) -> void :
	if sd.ratio >= RATIO_ATTACK:
		if sd.strong_t < 0.0:
			sd.strong_t = now
	else:
		sd.strong_t = -1.0


	if sd.phase == Phase.ATTACK and sd.ratio < RATIO_DEFEND and not fight.is_empty()\
	and now - sd.phase_t > PHASE_MIN and _storm_of(sd) == Vector3.INF:
		_withdraw_all(sd, now)
		_go(sd, Phase.DEFEND, "outnumbered in the attack, %.2f" % sd.ratio)


func _go(sd: Front, p: int, why: String) -> void :
	if sd.phase == p:
		return
	var was: = sd.phase
	sd.phase = p
	sd.phase_t = _now()
	sd.why = why
	_add(sd, StringName("to_" + PHASE_NAME[p].to_lower()))


	var fighting_now: = p == Phase.ATTACK or p == Phase.DEFEND
	var fighting_was: = was == Phase.ATTACK or was == Phase.DEFEND
	if fighting_now != fighting_was:
		_hand_hulls(sd, not fighting_now)
	if p != Phase.ADVANCE:
		sd.bounding = false
		sd.bound_line = INF
	sd.troop_at = Vector3.INF


	for id in sd.jobs.keys():
		if not bool((sd.jobs[id] as Dictionary).get("back", false)):
			sd.jobs.erase(id)
	_event(sd, "%s -> %s: %s" % [PHASE_NAME[was], PHASE_NAME[p], why])





func _halted(sd: Front, c: Vector3, now: float) -> bool:
	if now - sd.loss_t > halt_quiet or (sd.halt_t >= 0.0 and now - sd.halt_t > halt_max):
		if sd.halt_t >= 0.0:
			_event(sd, "no more losses: on")
			sd.halt_t = -1.0
			sd.bound_line = INF
			sd.jobs.clear()
		return false
	if sd.halt_t < 0.0:
		sd.halt_t = now
		sd.jobs.clear()
		_add(sd, &"halts")
		_event(sd, "losing men to fire it cannot place: the squads go firm")
	for sq in _rifles(sd):
		var j: = _job(sd, sq, Role.HOLD, Vector3.INF)
		if j.at == Vector3.INF:
			j.at = _ground(sq.centre())
		_send(sd, sq, j, Squad.Cmd.HOLD, j.at)
	return true


func _all_firm(sd: Front) -> bool:
	for sq in _rifles(sd):
		if sq.cmd == Squad.Cmd.MOVE:
			return false
	return true










func _order(sd: Front, sq, c: int, at: Vector3, face: = Vector3.ZERO, 
		keep_posts: = false) -> bool:
	var id: int = sq.get_instance_id()
	if not in_hand.is_empty() and in_hand.has(id):
		return false
	var had: Dictionary = sd.given.get(id, {})
	if not had.is_empty() and int(had.c) == c and _dist(had.at, at) < SAME_AT:
		return false
	if _spent_us >= ORDER_BUDGET_US:
		_held = true
		return false
	var t0: = Time.get_ticks_usec()
	sd.given[id] = {"c": c, "at": at, "t": _now()}
	_add(sd, StringName("cmd_" + Squad.CMD_NAME[c].to_lower().replace(" ", "_")))
	match c:
		Squad.Cmd.MOVE:
			sq.order_move(at, face)
		Squad.Cmd.WITHDRAW:
			sq.order_move(at, face)
			sq.cmd = Squad.Cmd.WITHDRAW
		_:
			var firm_here: bool = sq.drill != null and sq.drill.firm\
			and _dist(sq.cmd_at, at) < ARRIVE_R * 1.5
			sq.breach = Squad.Breach.NONE
			sq.breach_at = Vector3.INF
			sq.breach_into = Vector3.INF
			sq.cmd = c
			sq.cmd_at = at
			sq.objective = at
			if not (keep_posts and firm_here):
				if sq.drill != null:
					sq.drill.firm = false
					sq.drill._end_ride(sq.drill.riding())
				sq.sent_alone.clear()
				for m in sq.alive():
					m.clear_order(true)
	_spent_us += Time.get_ticks_usec() - t0
	return true



func _reorder(sd: Front, sq) -> void :
	sd.given.erase(sq.get_instance_id())


func _drive(sd: Front, v, at: Vector3) -> void :
	var id: int = v.get_instance_id()
	if not in_hand.is_empty() and in_hand.has(id):
		return
	var had = sd.drove.get(id)
	if had != null and _dist(had, at) < HULL_SAME:
		return
	sd.drove[id] = at
	v.order_to(at)
	_add(sd, &"hull_orders")



func _job(sd: Front, sq, role: int, at: Vector3) -> Dictionary:
	var id: int = sq.get_instance_id()
	var j: Dictionary = sd.jobs.get(id, {})
	if j.is_empty() or int(j.role) != role or (at != Vector3.INF\
	and j.at != Vector3.INF and _dist(j.at, at) > RETARGET):
		j = {"role": role, "at": at, "stage": 0, "t": _now(), "fire": Vector3.INF}
		sd.jobs[id] = j
	return j





func _send(sd: Front, sq, j: Dictionary, c: int, at: Vector3, face: = Vector3.ZERO) -> void :
	if bool(j.get("sent", false)):
		return
	var had: Dictionary = sd.given.get(sq.get_instance_id(), {})
	var going: bool = not had.is_empty() and int(had.c) == c and _dist(had.at, at) < SAME_AT
	if _order(sd, sq, c, at, face) or going:
		j.sent = true
		j.t = _now()





func _arrived(sq, j: Dictionary) -> bool:
	if j.at != Vector3.INF and _dist(sq.centre(), j.at) < ARRIVE_R:
		return true
	if not bool(j.get("sent", false)):
		return false
	return sq.cmd == Squad.Cmd.HOLD or _now() - float(j.t) > BOUND_MAX




func _advance(sd: Front, c: Vector3, now: float) -> void :
	var o: = _objective(sd, c if c != Vector3.INF else Vector3.ZERO, now)
	var squads: = _rifles(sd)
	if squads.is_empty():
		_troop_alone(sd, o, now)
		return

	var storm: = _storm_of(sd)
	if storm != Vector3.INF and _dist(o, storm) < 1.0 and _dist(c, o) < STORM_NEAR:
		_occupy(sd, now)
		return
	sd.holding_t = -1.0
	var ax: = _flat(o - c)
	var dist: = ax.length()
	ax = ax.normalized() if dist > 1.0 else Vector3.FORWARD
	var lat: = Vector3( - ax.z, 0.0, ax.x)

	if dist < ARRIVE_R * 2.0:
		_looked(sd, o)
		_event(sd, "nobody at (%.0f, %.0f)" % [o.x, o.z])
		sd.bound_line = INF
		sd.bounding = false
		return
	if not sd.bounding and dist <= travel_r:
		sd.bounding = true
		sd.bound_line = INF
	if not sd.bounding:






		var stop: = o - ax * (travel_r * 0.8)
		for sq in squads:
			var lane: float = float(sd.lane.get(sq.get_instance_id(), 0.0))
			var aim: = _ground(stop + lat * lane * FRONTAGE)
			var j: = _job(sd, sq, Role.BOUND, Vector3.INF)
			var fresh: bool = int(j.stage) == 0 or _dist(j.get("aim", aim), aim) > 40.0
			if not fresh and _arrived(sq, j):


				fresh = _dist(_via_crossing(sq, aim), j.at) > ARRIVE_R
			if fresh:
				j.aim = aim
				j.at = _via_crossing(sq, aim)
				j.stage = 1
				j.sent = false
				_reorder(sd, sq)
				_add(sd, &"marches")
			_send(sd, sq, j, Squad.Cmd.MOVE, j.at, ax)
		_troop_follow(sd, c, ax, now)
		return

	var movers: Array = []
	var watchers: Array = []
	var ordered: = squads.duplicate()
	ordered.sort_custom( func(a, b) -> bool:
		return float(sd.lane.get(a.get_instance_id(), 0.0))\
		< float(sd.lane.get(b.get_instance_id(), 0.0)))
	for i in ordered.size():
		var grp: = i % 2 if ordered.size() > 1 else 0
		(movers if grp == sd.bound_group else watchers).append(ordered[i])
	if sd.bound_line == INF:

		var front: = INF
		for sq in squads:
			front = minf(front, _dist(sq.centre(), o))
		sd.bound_line = maxf(front - bound_d, STOP_SHORT) if front > STOP_SHORT + 5.0 else 0.0
		sd.bound_t = now
		sd.bound_done_t = -1.0
		sd.bound_n += 1
		_add(sd, &"bounds")


	var all_in: = true
	for sq in movers:
		var id: int = sq.get_instance_id()
		var j: Dictionary = sd.jobs.get(id, {})
		if j.is_empty() or int(j.role) != Role.BOUND or int(j.get("n", -1)) != sd.bound_n:
			var lane: float = float(sd.lane.get(id, 0.0))
			j = {"role": Role.BOUND, 
				"at": _via_crossing(sq, _ground(o - ax * sd.bound_line + lat * lane * FRONTAGE)), 
				"stage": 1, "t": now, "fire": Vector3.INF, "sent": false, "n": sd.bound_n}
			sd.jobs[id] = j
			_reorder(sd, sq)
		_send(sd, sq, j, Squad.Cmd.MOVE, j.at, ax)
		if not _arrived(sq, j):
			all_in = false
	for sq in watchers:


		var id: int = sq.get_instance_id()
		var j: Dictionary = sd.jobs.get(id, {})
		if j.is_empty() or int(j.role) != Role.WATCH or int(j.get("n", -1)) != sd.bound_n:
			j = {"role": Role.WATCH, "at": _ground(sq.centre()), "stage": 1, "t": now, 
				"fire": Vector3.INF, "sent": sq.cmd == Squad.Cmd.HOLD, "n": sd.bound_n}
			sd.jobs[id] = j
		_send(sd, sq, j, Squad.Cmd.MOVE, j.at, ax)
	if sd.bound_t < now:
		if all_in and sd.bound_done_t < 0.0:
			sd.bound_done_t = now
		if (sd.bound_done_t >= 0.0 and now - sd.bound_done_t >= bound_wait)\
		or now - sd.bound_t > BOUND_MAX:
			if sd.bound_line <= 0.0:

				_looked(sd, o)
				_event(sd, "looked at (%.0f, %.0f): nobody" % [o.x, o.z])
			sd.bound_group = 1 - sd.bound_group if squads.size() > 1 else 0
			sd.bound_line = INF
	_troop_follow(sd, c, ax, now)






func _occupy(sd: Front, now: float) -> void :
	if sd.holding_t < 0.0:
		sd.holding_t = now
		_add(sd, &"holds_town")
		_event(sd, "in the town's square with nobody to fight: holding it")
	var squads: = _rifles(sd)
	var n: = squads.size()
	for i in n:
		var sq = squads[i]
		var a: = TAU * float(i) / float(maxi(n, 1)) + 0.4
		var p: = _ground(_storm_of(sd) + Vector3(cos(a), 0.0, sin(a)) * (STORM_POST if n > 1 else 0.0))
		var j: = _job(sd, sq, Role.HOLD, p)
		_send(sd, sq, j, Squad.Cmd.HOLD, p)
	var c: = _centre(sd)
	if c != Vector3.INF:
		var ax: = _flat(_storm_of(sd) - c)
		ax = ax.normalized() if ax.length_squared() > 1.0 else Vector3.FORWARD
		_troop_follow(sd, c, ax, now)




func _troop_follow(sd: Front, c: Vector3, ax: Vector3, _now_t: float) -> void :
	var hulls: = _hulls_in_hand(sd)
	if hulls.is_empty():
		return
	if sd.troop_at != Vector3.INF and _dist(sd.troop_at, c) < TROOP_RESTEP:
		return
	sd.troop_at = c
	var lat: = Vector3( - ax.z, 0.0, ax.x)
	hulls.sort_custom( func(a, b) -> bool:
		return a.global_position.dot(lat) < b.global_position.dot(lat))
	var n: = hulls.size()
	for i in n:
		var off: = (float(i) - float(n - 1) * 0.5) * HULL_SPREAD
		_drive(sd, hulls[i], _vehicle_ground(c - ax * troop_back + lat * off))



func _troop_alone(sd: Front, o: Vector3, now: float) -> void :
	var hulls: = _hulls_in_hand(sd)
	if hulls.is_empty():
		return
	var c: = Vector3.ZERO
	for v in hulls:
		c += v.global_position
	c = _flat(c / float(hulls.size()))
	var ax: = _flat(o - c)
	var dist: = ax.length()
	if dist < ARRIVE_R * 2.0:
		_looked(sd, o)
		return
	ax = ax.normalized()
	var lat: = Vector3( - ax.z, 0.0, ax.x)
	if now - sd.troop_t < BOUND_MAX * 0.5 and sd.troop_at != Vector3.INF:
		var moving: = 0
		for v in hulls:
			if v.dest != Vector3.INF:
				moving += 1
		if moving > 0:
			return
	sd.troop_t = now
	sd.troop_at = c
	hulls.sort_custom( func(a, b) -> bool:
		return a.global_position.dot(lat) < b.global_position.dot(lat))
	var n: = hulls.size()
	var step: = minf(TROOP_BOUND, maxf(dist - STOP_SHORT * 1.5, 0.0))
	for i in n:
		if n > 1 and i % 2 != sd.troop_group:
			continue
		var off: = (float(i) - float(n - 1) * 0.5) * HULL_SPREAD
		_drive(sd, hulls[i], _vehicle_ground(c + ax * step + lat * off))
	sd.troop_group = 1 - sd.troop_group
	_add(sd, &"troop_bounds")




func _begin_attack(sd: Front, at: Vector3, now: float) -> void :
	var c: = _centre(sd)
	sd.attack_at = _flat(at)
	var b: = _flat((c if c != Vector3.INF else game._home(sd.team)) - at)
	sd.back = b.normalized() if b.length_squared() > 1.0 else _flat(game._home(sd.team) - at).normalized()
	if sd.back.length_squared() < 0.5:
		sd.back = Vector3.BACK
	sd.attack_t = now
	sd.attack_peak = sd.ours
	sd.quiet_t = now
	sd.progress_t = now
	sd.progress_mark = INF
	sd.roles.clear()
	sd.role_n = -1
	sd.hooks.clear()
	sd.jobs.clear()
	sd.posts.clear()
	sd.flank_in_t = -1.0
	sd.fix_t = -1.0
	_add(sd, &"attacks")
	_go(sd, Phase.ATTACK, "contact at (%.0f, %.0f), %.0f m off" % [at.x, at.z, 
		_dist(c, at) if c != Vector3.INF else 0.0])


func _attack(sd: Front, now: float) -> void :
	var t: = sd.attack_at

	var cl: = _cluster(sd, t, FOLLOW_R, now)
	if not cl.is_empty():
		sd.quiet_t = now
		if _dist(cl.at, t) > RETARGET:



			sd.attack_at = _flat(cl.at)
			t = sd.attack_at
			sd.posts.clear()
	elif now - sd.quiet_t > CLEAR_T and (_nearest_to(sd, t) < 45.0 or now - sd.attack_t > 60.0):
		_add(sd, &"taken")
		_looked(sd, t)
		_go(sd, Phase.REGROUP, "nobody left at (%.0f, %.0f)" % [t.x, t.z])
		return

	if sd.ours < sd.attack_peak * break_share and now - sd.phase_t > PHASE_MIN:
		_add(sd, &"broken")
		_withdraw_all(sd, now)
		_go(sd, Phase.DEFEND, "the attack is broken, %.0f of %.0f left" % [sd.ours, sd.attack_peak])
		return

	var w_there: float = float(cl.w) if not cl.is_empty() else 0.0
	var mark: float = w_there * 10.0 + _nearest_to(sd, t)
	if mark < sd.progress_mark - 5.0:
		sd.progress_mark = mark
		sd.progress_t = now
	elif now - sd.progress_t > attack_stall:
		_add(sd, &"stalls")
		sd.roles.clear()
		sd.role_n = -1
		sd.hooks.clear()
		sd.jobs.clear()
		sd.progress_t = now
		sd.progress_mark = INF
		_event(sd, "the attack is stuck: dealt again")
	_deal(sd, t, now)
	var perp: = Vector3( - sd.back.z, 0.0, sd.back.x)
	var hooking: = false
	for id in sd.hooks:
		var h: Dictionary = sd.hooks[id]
		if not bool(h.done):
			hooking = true
	var fb_k: = 0
	var as_k: = 0
	for sq in _rifles(sd):
		var role: int = int(sd.roles.get(sq.get_instance_id(), Role.HOLD))
		match role:
			Role.FIREBASE:
				_firebase(sd, sq, t, perp, fb_k, now)
				fb_k += 1
			Role.FLANK:
				_flank(sd, sq, t, now)
			Role.ASSAULT:
				_assault(sd, sq, t, perp, as_k, hooking, now)
				as_k += 1
			Role.OWN:
				_order(sd, sq, Squad.Cmd.NONE, t)
			Role.RESERVE:
				var p: = _ground(t + sd.back * RESERVE_BACK)
				var j: = _job(sd, sq, Role.RESERVE, p)
				if not bool(j.get("sent", false)):
					_send(sd, sq, j, Squad.Cmd.MOVE, _via_crossing(sq, j.at), - sd.back)
			_:

				var j: = _job(sd, sq, Role.HOLD, Vector3.INF)
				if j.at == Vector3.INF:
					j.at = _ground(sq.centre())
				_send(sd, sq, j, Squad.Cmd.HOLD, j.at)
	_post_hulls(sd, t, perp)
	_relay(sd, t, now)








func _deal(sd: Front, t: Vector3, now: float) -> void :
	var able: = _able(sd)
	if able.size() == sd.role_n:
		var gone: = false
		for sq in able:
			if not sd.roles.has(sq.get_instance_id()):
				gone = true
		if not gone:
			return
	sd.role_n = able.size()
	var keep: = sd.roles.duplicate()
	sd.roles.clear()
	for sq in _rifles(sd):
		sd.roles[sq.get_instance_id()] = Role.HOLD
	var n: = able.size()
	if n == 0:
		return
	var pool: = able.duplicate()
	if n == 1:



		sd.roles[pool[0].get_instance_id()] = Role.OWN
		return


	var fb_at: = t + sd.back * RtsCommander.FIREBASE_STANDOFF
	var fb = null
	var fb_d: = INF
	for sq in pool:
		var d: float = _dist(sq.centre(), t)
		if sq.in_contact() and d < fb_d:
			fb_d = d
			fb = sq
	if fb == null:
		fb = _nearest_sq(pool, fb_at)
	pool.erase(fb)
	sd.roles[fb.get_instance_id()] = Role.FIREBASE




	var flanks: = 2 if n >= 4 else 1
	var l: = _hook_point(sd, t, 1.0)
	var r: = _hook_point(sd, t, -1.0)
	var sides_open: Array = []
	if not l.is_empty():
		sides_open.append(1.0)
	if not r.is_empty():
		sides_open.append(-1.0)
	if sides_open.is_empty():
		sides_open.append(1.0)
	if flanks == 1 and sides_open.size() == 2:
		sides_open = [1.0 if float(l.cost) <= float(r.cost) else -1.0]
	var perp: = Vector3( - sd.back.z, 0.0, sd.back.x)
	for sgn: float in sides_open:
		if pool.is_empty() or flanks <= 0:
			break
		var sq = null
		for cand in pool:
			var h: Dictionary = sd.hooks.get(cand.get_instance_id(), {})
			if int(keep.get(cand.get_instance_id(), -1)) == Role.FLANK and not h.is_empty()\
			and is_equal_approx(float(h.sgn), sgn):
				sq = cand
				break
		if sq == null:


			var best_d: = INF
			for cand in pool:
				if cand.in_contact() and pool.size() > 1:
					continue
				var d: float = _dist(cand.centre(), t + perp * sgn * RtsCommander.FLANK_HINT)
				if d < best_d:
					best_d = d
					sq = cand
		if sq == null:
			break
		pool.erase(sq)
		flanks -= 1
		sd.roles[sq.get_instance_id()] = Role.FLANK
		if not sd.hooks.has(sq.get_instance_id())\
		or not is_equal_approx(float(sd.hooks[sq.get_instance_id()].sgn), sgn):
			sd.hooks.erase(sq.get_instance_id())
			sd.hooks[sq.get_instance_id()] = _new_hook(sd, sq, t, sgn, now)

	if n >= 5 and not pool.is_empty():
		var far = null
		var far_d: = -1.0
		for sq in pool:
			var d: float = _dist(sq.centre(), t)
			if d > far_d and not sq.in_contact():
				far_d = d
				far = sq
		if far != null:
			pool.erase(far)
			sd.roles[far.get_instance_id()] = Role.RESERVE

	for sq in pool:
		sd.roles[sq.get_instance_id()] = Role.ASSAULT
	var fl: = 0
	var asn: = 0
	for id in sd.roles:
		if int(sd.roles[id]) == Role.FLANK:
			fl += 1
		elif int(sd.roles[id]) == Role.ASSAULT:
			asn += 1
	_event(sd, "dealt the attack on (%.0f, %.0f): base of fire %s, %d round the flank, %d to go in%s" % [
		t.x, t.z, fb.name, fl, asn, ", a reserve" if n >= 5 else ""])


func _nearest_sq(pool: Array, to: Vector3):
	var best = null
	var best_d: = INF
	for sq in pool:
		var d: float = _dist(sq.centre(), to)
		if d < best_d:
			best_d = d
			best = sq
	return best



func _nearest_to(sd: Front, t: Vector3) -> float:
	var best: = INF
	for sq in _rifles(sd):
		best = minf(best, _dist(sq.centre(), t))
	return best




func _firebase(sd: Front, sq, t: Vector3, perp: Vector3, k: int, now: float) -> void :
	var side: = 0.0 if k == 0 else (1.0 if k % 2 == 1 else -1.0) * floorf(float(k + 1) * 0.5)
	var want: = _ground(t + sd.back * RtsCommander.FIREBASE_STANDOFF + perp * side * FIREBASE_SPACING)
	var j: = _job(sd, sq, Role.FIREBASE, want)
	var c: Vector3 = sq.centre()
	if int(j.stage) == 0:


		if sq.in_contact() or _arrived(sq, j):
			j.stage = 1
			j.fire = _ground(c)
		elif not bool(j.get("sent", false)):
			_send(sd, sq, j, Squad.Cmd.MOVE, _via_crossing(sq, want), - sd.back)
	if int(j.stage) == 1:
		if _order(sd, sq, Squad.Cmd.SUPPRESS, j.fire, Vector3.ZERO, true):
			_add(sd, &"firebases")
		if sd.fix_t < 0.0 and sq.in_contact():
			sd.fix_t = now




func _new_hook(sd: Front, sq, t: Vector3, sgn: float, now: float) -> Dictionary:
	var hp: = _hook_point(sd, t, sgn)
	var go: Vector3 = hp.get("at", Vector3.INF)
	var c: Vector3 = sq.centre()
	var due: = now
	var start_d: = 0.0
	if go != Vector3.INF:
		start_d = _dist(c, go)
		due += minf(start_d / RtsCommander.HOOK_PACE + RtsCommander.HOOK_SLACK, 
			RtsCommander.HOOK_WALK_MAX)
	_add(sd, &"hooks")
	return {"via": go, "sgn": sgn, "due": due, "best": start_d, "best_t": now, 
		"done": go == Vector3.INF, "fs": 0.0, "in_t": -1.0}





func _hook_point(sd: Front, t: Vector3, sgn: float) -> Dictionary:
	var side: = Vector3( - sd.back.z, 0.0, sd.back.x) * sgn
	var lim: float = float(game.arena.half) - 12.0
	var now: = _now()
	var best: = {}
	for w: float in RtsCommander.HOOK_WIDE:
		var p: Vector3 = t + side * w - sd.back * RtsCommander.HOOK_PAST
		if absf(p.x) > lim or absf(p.z) > lim:
			continue
		p = _ground(p)
		var cost: = w * 0.004
		for id in sd.seen:
			var r: Dictionary = sd.seen[id]
			if now - float(r.t) < MEMORY and _dist(p, r.pos) < 35.0:
				cost += float(r.w)
		if cost > RtsCommander.HOOK_THREAT:
			continue
		if best.is_empty() or cost < float(best.cost):
			best = {"at": p, "cost": cost}
	return best


func _flank(sd: Front, sq, t: Vector3, now: float) -> void :
	var id: int = sq.get_instance_id()
	var h: Dictionary = sd.hooks.get(id, {})
	if h.is_empty():
		h = _new_hook(sd, sq, t, 1.0, now)
		sd.hooks[id] = h
	var c: Vector3 = sq.centre()
	if not bool(h.done):
		var via: Vector3 = h.via
		var d: = _dist(c, via)
		if d < float(h.best) - RtsCommander.HOOK_PROGRESS:
			h.best = d
			h.best_t = now
		if d < RtsCommander.HOOK_REACHED or sq.in_contact() or now > float(h.due)\
		or now - float(h.best_t) > RtsCommander.HOOK_STALL:
			h.done = true
			_add(sd, &"hooks_round")
		else:



			var go: Vector3 = h.get("go", Vector3.INF)
			if go == Vector3.INF or _dist(c, go) < ARRIVE_R:
				go = _via_crossing(sq, via)
				h.go = go
			_order(sd, sq, Squad.Cmd.MOVE, go)
			return
	if is_zero_approx(float(h.fs)):

		var side: = Vector3( - sd.back.z, 0.0, sd.back.x) * float(h.sgn)
		var want: Vector3 = side if h.via == Vector3.INF else - sd.back
		h.fs = RtsCommander._flank_sign(c, t, want)
	var verb: = Squad.Cmd.FLANK_L if float(h.fs) > 0.0 else Squad.Cmd.FLANK_R
	if float(h.in_t) < 0.0:


		var had: Dictionary = sd.given.get(id, {})
		var told: bool = not had.is_empty() and int(had.c) == verb and _dist(had.at, t) < SAME_AT
		if not _order(sd, sq, verb, t) and not told:
			return
		h.in_t = now
		if sd.flank_in_t < 0.0:
			sd.flank_in_t = now
		_add(sd, &"flanks")
		_event(sd, "%s turns in round the %s" % [sq.name, "left" if verb == Squad.Cmd.FLANK_L else "right"])
		return


	if sq.cmd != Squad.Cmd.FLANK_L and sq.cmd != Squad.Cmd.FLANK_R:
		sd.roles[id] = Role.ASSAULT





func _assault(sd: Front, sq, t: Vector3, perp: Vector3, k: int, hooking: bool, 
		now: float) -> void :
	var fixed: bool = sd.fix_t >= 0.0 and now - sd.fix_t >= fix_first
	var flanked: bool = sd.flank_in_t >= 0.0 and now - sd.flank_in_t >= assault_after
	var any_flank: = false
	for id in sd.roles:
		if int(sd.roles[id]) == Role.FLANK:
			any_flank = true
	var go: bool = not hooking and (flanked or ( not any_flank and fixed)\
	or now - sd.attack_t > go_anyway)
	if not go:
		var side: = (1.0 if k % 2 == 0 else -1.0) * (floorf(float(k) * 0.5) + 1.0)
		var want: = _ground(t + sd.back * RtsCommander.FIREBASE_STANDOFF\
		+ perp * side * FIREBASE_SPACING)
		var j: = _job(sd, sq, Role.FIREBASE, want)
		if int(j.stage) == 0:
			if sq.in_contact() or _arrived(sq, j):
				j.stage = 1
				j.fire = _ground(sq.centre())
			elif not bool(j.get("sent", false)):
				_send(sd, sq, j, Squad.Cmd.MOVE, _via_crossing(sq, want), - sd.back)
		if int(j.stage) == 1:
			_order(sd, sq, Squad.Cmd.SUPPRESS, j.fire, Vector3.ZERO, true)
		return
	var j: = _job(sd, sq, Role.ASSAULT, t)
	var had: Dictionary = sd.given.get(sq.get_instance_id(), {})
	if sq.cmd != Squad.Cmd.ASSAULT and not had.is_empty()\
	and int(had.c) == Squad.Cmd.ASSAULT\
	and now - float(had.t) > Squad.ASSAULT_TIME + reassault:
		_reorder(sd, sq)
	if _order(sd, sq, Squad.Cmd.ASSAULT, t):
		_add(sd, &"assaults")
		if int(j.stage) == 0:
			j.stage = 1
			_event(sd, "%s goes in" % sq.name)




func _post_hulls(sd: Front, t: Vector3, perp: Vector3) -> void :
	var hulls: = _hulls_in_hand(sd)
	if hulls.is_empty():
		return
	hulls.sort_custom( func(a, b) -> bool:
		return a.global_position.dot(perp) < b.global_position.dot(perp))
	var key: = "%d,%d" % [roundi(t.x / 10.0), roundi(t.z / 10.0)]
	var n: = hulls.size()
	for i in n:
		var v = hulls[i]
		var id: int = v.get_instance_id()
		var p: Dictionary = sd.posts.get(id, {})
		if String(p.get("k", "")) != key:
			var r: = hull_post if v.is_tank() else carrier_post
			var off: = (float(i) - float(n - 1) * 0.5) * HULL_SPREAD
			p = {"k": key, "at": _vehicle_ground(t + sd.back * r + perp * off)}
			sd.posts[id] = p
		_drive(sd, v, p.at)





func _relay(sd: Front, t: Vector3, now: float) -> void :
	for sq in _rifles(sd):
		var role: int = int(sd.roles.get(sq.get_instance_id(), Role.HOLD))
		if role == Role.RESERVE:
			continue
		if role == Role.FLANK:
			var h: Dictionary = sd.hooks.get(sq.get_instance_id(), {})
			if h.is_empty() or not bool(h.done):
				continue
		if _dist(sq.centre(), t) > RELAY_REACH:
			continue
		var j: Dictionary = sd.jobs.get(sq.get_instance_id(), {})
		if not sq.in_contact() and role != Role.OWN and role != Role.FLANK\
		and (j.is_empty() or int(j.stage) < 1):
			continue
		for id in sd.seen:
			var r: Dictionary = sd.seen[id]
			if bool(r.hull) or now - float(r.t) > RELAY_FRESH or _dist(r.pos, t) > RELAY_R:
				continue
			if sq.known.has(id):
				continue
			sq.report_contact(r.e, r.pos, float(r.t), null)
			_add(sd, &"relayed")




func _withdraw_all(sd: Front, _now_t: float) -> void :
	var c: = _centre(sd)
	for sq in _rifles(sd):
		var sc: Vector3 = sq.centre()
		var away: = _flat(sc - (sd.attack_at if sd.attack_at != Vector3.INF else sc + sd.back))
		away = away.normalized() if away.length_squared() > 1.0 else sd.back
		var p: = _ground(sc + away * WITHDRAW_DIST)
		var j: = {"role": Role.HOLD, "at": p, "stage": 1, "t": _now(), "fire": p, 
			"sent": false, "back": true, "face": - away}
		sd.jobs[sq.get_instance_id()] = j
		_reorder(sd, sq)
		_send(sd, sq, j, Squad.Cmd.WITHDRAW, p, - away)
		_add(sd, &"withdraws")
	if c != Vector3.INF:
		sd.troop_at = Vector3.INF





func _defend(sd: Front, fight: Dictionary, now: float) -> void :
	var c: = _centre(sd)
	var threat: Vector3 = fight.at if not fight.is_empty() else sd.attack_at
	if not fight.is_empty():
		sd.quiet_t = now


	if _storm_of(sd) != Vector3.INF and now - sd.phase_t > storm_hold:
		_add(sd, &"storms")
		if not fight.is_empty():
			_begin_attack(sd, fight.at, now)
		else:
			_go(sd, Phase.ADVANCE, "held %ds: on to the town" % int(storm_hold))
		return
	if sd.strong_t >= 0.0 and now - sd.strong_t > 5.0 and now - sd.phase_t > PHASE_MIN:
		if not fight.is_empty():
			_begin_attack(sd, fight.at, now)
		else:
			_go(sd, Phase.ADVANCE, "the odds are back, %.2f" % sd.ratio)
		return
	if now - sd.quiet_t > DEFEND_PROBE:
		_go(sd, Phase.ADVANCE, "quiet for %ds: going to look" % int(DEFEND_PROBE))
		return
	for sq in _rifles(sd):
		var j: = _job(sd, sq, Role.HOLD, Vector3.INF)


		if bool(j.get("back", false)):
			_send(sd, sq, j, Squad.Cmd.WITHDRAW, j.at, j.get("face", Vector3.ZERO))
			continue



		if j.at == Vector3.INF:
			j.at = _ground(sq.centre())
		_send(sd, sq, j, Squad.Cmd.HOLD, j.at)
	if c != Vector3.INF and threat != Vector3.INF:
		var ax: = _flat(threat - c)
		ax = ax.normalized() if ax.length_squared() > 1.0 else - sd.back
		_troop_follow(sd, c, ax, now)




func _regroup(sd: Front, now: float) -> void :
	for sq in _rifles(sd):
		var j: = _job(sd, sq, Role.HOLD, Vector3.INF)
		if j.at == Vector3.INF:

			j.at = _ground(sq.centre())
			j.sent = sq.cmd == Squad.Cmd.HOLD
			_reorder(sd, sq)
		_send(sd, sq, j, Squad.Cmd.MOVE, j.at)
	if now - sd.phase_t < REGROUP_T:
		return
	_fold(sd)
	var c: = _centre(sd)
	if c != Vector3.INF:
		var ax: = _flat(_objective(sd, c, now) - c)
		if ax.length_squared() > 1.0:
			_lanes(sd, ax.normalized())
	sd.jobs.clear()
	_go(sd, Phase.ADVANCE, "regrouped")




func _fold(sd: Front) -> void :
	for sq in _rifles(sd):
		var live: Array = sq.alive()
		if live.size() != 1 or sq.casualties() > 0:
			continue
		var best = null
		var best_d: = 90.0
		for o in _rifles(sd):
			if o == sq or o.alive().size() >= SquadBook.CAP or o.alive().size() < 2:
				continue
			var d: = _dist(o.centre(), sq.centre())
			if d < best_d:
				best_d = d
				best = o
		if best != null:
			SquadBook.join(game, best, live)
			_add(sd, &"folded")






func _support(sd: Front, now: float) -> void :
	var sq = sd.support
	if sq == null or not is_instance_valid(sq) or sq.alive().is_empty():
		return
	if sd.phase == Phase.FORM:
		return
	var c: = _centre(sd)
	var t: = sd.attack_at if sd.phase == Phase.ATTACK else Vector3.INF
	var sc: Vector3 = sq.centre()
	if t != Vector3.INF:
		var d: = _dist(sc, t)
		if d > SUPPORT_FAR or d < SUPPORT_NEAR:
			var p: = _ground(t + sd.back * SUPPORT_POST)
			_order(sd, sq, Squad.Cmd.MOVE, p, - sd.back)
		_fires(sd, sq, t, now)
	elif c != Vector3.INF:
		var ax: = _flat(_objective(sd, c, now) - c)
		ax = ax.normalized() if ax.length_squared() > 1.0 else Vector3.FORWARD
		var p: = _ground(c - ax * (TROOP_BACK + 25.0))
		if _dist(sc, p) > TROOP_RESTEP * 1.5:
			_order(sd, sq, Squad.Cmd.MOVE, p, ax)
		if sd.phase == Phase.DEFEND:
			var cl: = _cluster(sd, c, ENGAGE_R, now)
			if not cl.is_empty():
				_fires(sd, sq, cl.at, now)


func _fires(sd: Front, sq, t: Vector3, now: float) -> void :
	var aim_hull: = Vector3.INF
	var aim_man: = Vector3.INF
	var best_man: = INF
	for id in sd.seen:
		var r: Dictionary = sd.seen[id]
		if now - float(r.t) > FRESH or _dist(r.pos, t) > FOLLOW_R:
			continue
		if bool(r.hull):
			aim_hull = r.pos
		else:
			var d: = _dist(r.pos, t)
			if d < best_man:
				best_man = d
				aim_man = r.pos
	var close: = _nearest_to(sd, t) < DANGER_CLOSE
	for m in sq.alive():
		var body: Soldier = m.body
		var id: int = body.get_instance_id()
		if body.cls.kind == SoldierClass.Kind.MORTAR and body.mortar_team != null:
			if close:
				continue
			var mt = body.mortar_team
			if now - float(sd.mortar_t.get(id, - INF)) < MORTAR_GAP:
				continue
			if mt.ready_to_fire() and not mt.busy() and String(mt.refusal(t)) == ""\
			and not Surrender.holds_fire(game, int(body.team), t, MortarTeam.SHEAF_MIN + MortarBomb.BLAST):
				if mt.fire_mission(t):
					sd.mortar_t[id] = now
					_add(sd, &"mortar_missions")
		elif body.cls.kind == SoldierClass.Kind.DRONE and body.drone_op != null:
			var aim: = aim_hull if aim_hull != Vector3.INF else aim_man
			var op = body.drone_op
			if aim != Vector3.INF and op.ready_to_launch() and not op.busy()\
			and not Surrender.holds_fire(game, int(body.team), aim, 26.0 + FPVDrone.BLAST)\
			and op.launch_at(aim, 26.0, true):
				_add(sd, &"drones")













func _via_crossing(sq, at: Vector3) -> Vector3:
	var arena = game.get("arena")
	if arena == null or arena.get("water") == null or arena.bridges.is_empty():
		return at
	var w: WaterNet = arena.water
	var c: Vector3 = sq.centre()
	var la: = w.land_at(Vector2(c.x, c.z))
	var lb: = w.land_at(Vector2(at.x, at.z))
	if la < 0 or lb < 0 or la == lb:
		return at
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.map == null:
		return at
	var chain: Array = L._crossing_chain(arena, w, la, lb, c, at)
	if chain.is_empty():
		return at
	var near: Vector3 = chain[0][0]
	var far: Vector3 = chain[0][1]
	return _flat(far if _dist(c, near) < CROSS_NEAR else near)



func _ground(p: Vector3) -> Vector3:
	var lim: float = float(game.arena.half) - EDGE_KEEP
	p = Vector3(clampf(p.x, - lim, lim), 0.0, clampf(p.z, - lim, lim))
	if game.map != null:
		var f: Vector2i = game.map.nearest_free(p)
		var w: Vector3 = game.map.fine_to_world(f.x, f.y)
		return Vector3(w.x, 0.0, w.z)
	return p



func _vehicle_ground(p: Vector3) -> Vector3:
	var lim: float = float(game.arena.half) - EDGE_KEEP
	p = Vector3(clampf(p.x, - lim, lim), 0.0, clampf(p.z, - lim, lim))
	if game.map != null and game.map.covers(p):
		return game.map.nearest_free_vehicle(p)
	return p


func _mean_of(men: Array, hulls: Array) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for b in men:
		c += b.body.global_position
		n += 1
	for v in hulls:
		c += v.global_position
		n += 1
	return _flat(c / float(n)) if n > 0 else Vector3.ZERO


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func _dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _add(sd: Front, k: StringName, n: = 1) -> void :
	sd.counts[k] = int(sd.counts.get(k, 0)) + n


func _event(sd: Front, text: String) -> void :
	if log_on:
		print("[general] %s %s" % [Game.TEAM_NAME[sd.team % Game.TEAM_NAME.size()], text])



func summary(team: int) -> String:
	var sd: Front = sides.get(team)
	if sd == null:
		return "[general] %s: none" % Game.TEAM_NAME[team % Game.TEAM_NAME.size()]
	var by: = {}
	for id in sd.roles:
		var nm: String = ROLE_NAME[int(sd.roles[id])]
		by[nm] = int(by.get(nm, 0)) + 1
	var men: = 0
	for sq in _rifles(sd):
		men += sq.alive().size()
	var tgt: = "-" if sd.attack_at == Vector3.INF\
	else "(%.0f,%.0f)" % [sd.attack_at.x, sd.attack_at.z]
	var passes: int = maxi(int(sd.counts.get(&"passes", 0)), 1)
	return "[general] %s %s %ds sq=%d(%d men) troop=%d ratio=%.2f (%.0f/%.0f) tgt=%s roles=%s us=%d/%d why=%s" % [
		Game.TEAM_NAME[sd.team % Game.TEAM_NAME.size()], PHASE_NAME[sd.phase], 
		int(_now() - sd.phase_t), _rifles(sd).size(), men, sd.troop.size(), 
		sd.ratio, sd.ours, sd.theirs, tgt, str(by), 
		int(sd.counts.get(&"us", 0)) / passes, int(sd.counts.get(&"us_max", 0)), sd.why]
