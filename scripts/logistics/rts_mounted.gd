class_name RtsMounted
extends RefCounted





















































const CARRIER_DRIVE: = preload("res://scripts/vehicles/carrier_drive.gd")
const RUSH: = preload("res://scripts/logistics/rts_trench_rush.gd")
const HULL_WALK_PATH: = "res://scripts/ai/hull_walk.gd"

static var on: bool = not UserArgs.args.has("--oldmounted")

static var loud: bool = UserArgs.args.has("--mountedlog")

enum St{FILL, READY, RUN, OUT, COVER, BACK, FERRY}
const ST_NAME: = ["FILL", "READY", "RUN", "OUT", "COVER", "BACK", "FERRY"]


const NO_RIDE: = [SoldierClass.Kind.MORTAR, SoldierClass.Kind.MORTAR_AMMO, SoldierClass.Kind.DRONE, 
	SoldierClass.Kind.MEDEVAC, SoldierClass.Kind.CREW, SoldierClass.Kind.PORTER, SoldierClass.Kind.MANPADS, 
	SoldierClass.Kind.ATGM, SoldierClass.Kind.ATGM_AMMO, SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER]

const RALLY_BACK: = 30.0
const RALLY_GAP: = 13.0

const RALLY_AT: = 14.0

const RIDER_REACH: = 360.0

const FILL_WAIT: = 45.0
const FILL_MAX: = 150.0
const READY_FLOOR: = 4

const MASS_WAIT: = 40.0


const GO_FEAS: = 0.45
const IDLE_GO: = 75.0
const IDLE_FEAS: = 0.18
const MAX_RUN: = 620.0


const MAX_RUN_FAR: = 1100.0

const LAUNCH_NEAR: = 260.0

const STOP_R: = 4.0
const STOP_FAR: = 12.0

const RUN_BASE: = 60.0
const RUN_SPEED: = 2.4

const RUN_MORE: = 30.0
const RUN_MORE_N: = 2
const STALL_M: = 3.0
const STALL_S: = 18.0

const HURT_OUT: = 0.35
const STALL_OUT: = 45.0
const OUT_EARLY: = 70.0


const HURT_GO: = 0.5
const HURT_DYING: = 0.15

const RETARGET_R: = 220.0


const TRENCH_NEAR: = 55.0

const SMOKE_ASK: = 175.0

const SMOKE_WAIT: = 70.0


const WALK_IN: = 9.0
const WALK_TAKE: = 12.0
const WALK_MAX: = 28.0







static var way_out_on: bool = not UserArgs.args.has("--oldwayout")
const LIGHT_OUT_S: = 6.0
const WALK_ARMOUR: = 16.0
const COVER_ARMOUR: = 12.0
const EXIT_BACK: = 14.0
const EXIT_S: = 10.0






static var safe_rally_on: bool = not UserArgs.args.has("--oldsaferally")
const RALLY_SAFE: = 110.0
const RALLY_STEP: = 60.0
const RALLY_STEPS: = 3
const RALLY_CALM: = 60.0




static var thin_hot_on: bool = not UserArgs.args.has("--oldthinhot")

const EXP_V2: = preload("res://scripts/logistics/exp_v2.gd")

const COVER_S: = 22.0
const COVER_BACK: = 38.0

const STORM_HOLD: = 45.0


const HOLD_TAKEN: = 180.0


const FERRY_MIN: = 150.0
const FERRY_PICK: = 120.0
const FERRY_DROP: = 15.0
const FERRY_SAFE: = 70.0
const FERRY_BOARD: = 30.0

const FERRY_IDLE: = 20.0

const BUY_SEATS: = 3



const SEATS_FULL: = 8
static var seat_cap_on: bool = not UserArgs.args.has("--oldseatcap")


const READY_MAX: = 180.0

const FILL_GIVE: = 300.0

const DECK_AGAIN: = 90.0




const DECK_SPARE: = 4
const DECK_MAX: = 2
const DECK_SHORT: = 6.0
const DECK_IDLE: = 45.0
const DECK_REACH: = 300.0

var cmd = null

var _teams: = {}

var _hulls: = {}

var _sqs: = {}

var _deck_dropped: = {}

var _ops: = {}
var _op_n: = 0

var stats: = {}
var _said: = {}


func setup(c) -> void :
	cmd = c


func _now() -> float:
	return cmd._now()


func _stat(team: int) -> Dictionary:
	if not stats.has(team):
		stats[team] = {"teams": 0, "assaults": 0, "launched_hulls": 0, "aboard_at_go": 0, "seats_at_go": 0, 
			"doors": 0, "doors_at": 0, "doors_short": 0, "men_out": 0, "ferries": 0, "ferry_men": 0, "smokes": 0, 
			"smoke_none": 0, "guards": 0, "rider_buys": 0, "back_loaded": 0, "retarget": 0, "mortar_buys": 0}
	return stats[team]


func holds_hull(v) -> bool:
	return on and v != null and is_instance_valid(v) and _hulls.has(v.get_instance_id())


func holds_squad(sq) -> bool:
	return on and sq != null and is_instance_valid(sq) and _sqs.has(sq.get_instance_id())




func held(team: int) -> Array:
	var out: Array = []
	if not on:
		return out
	for t: Dictionary in _teams.get(team, []):
		for sq in t.secs:
			if sq != null and is_instance_valid(sq) and not out.has(sq):
				out.append(sq)
		var fs = t.get("ferry")
		if fs != null and is_instance_valid(fs) and not out.has(fs):
			out.append(fs)
	for e: Dictionary in _storming:
		if int(e.team) == team and e.sq != null and is_instance_valid(e.sq) and not out.has(e.sq):
			out.append(e.sq)
	for op: Dictionary in _ops.get(team, []):
		var psq = (op.smoke as Dictionary).get("squad", null)
		if psq != null and is_instance_valid(psq) and not bool((op.smoke as Dictionary).get("laid", false)) and not out.has(psq):
			out.append(psq)
	return out


func teams_of(team: int) -> Array:
	return _teams.get(team, [])








func step(team: int, p: CommanderPersonality, free: Array) -> Array:
	if not on or cmd == null or cmd.game == null:
		return []
	var now: = _now()
	_adopt(team, now)
	var list: Array = _teams.get(team, [])
	var held: Array = []
	var rally_i: = 0
	for t: Dictionary in list.duplicate():
		var hv: Vehicle = t.v if t.v != null and is_instance_valid(t.v) else null
		if hv == null or hv.dead:
			_drop_team(team, t, "its hull lost")
			continue
		t.rally = _team_rally(team, t, rally_i)
		rally_i += 1
		match int(t.st):
			St.FILL, St.READY:
				_fill(team, p, t, free, now)
			St.RUN:
				_run(team, p, t, now)
			St.OUT:
				_out_step(team, t, now)
			St.COVER:
				_cover(team, t, now)
			St.BACK:
				_back(team, t, now)
			St.FERRY:
				_ferry_step(team, t, now)
		if t.v != null and is_instance_valid(t.v) and not (t.v as Vehicle).dead:
			cmd.armour.note_order(t.v)
	_adopt_decks(team, free, now)
	_plan(team, p, now)
	_ferry_pick(team, free, now)

	for op: Dictionary in (_ops.get(team, []) as Array).duplicate():
		var live: = false
		for t2: Dictionary in _teams.get(team, []):
			if int(t2.op) == int(op.id):
				live = true
				break
		if not live:
			(_ops[team] as Array).erase(op)
			continue
		var psq = (op.smoke as Dictionary).get("squad", null)
		if psq != null and is_instance_valid(psq) and not bool((op.smoke as Dictionary).get("laid", false)) and not held.has(psq):
			held.append(psq)

	for sq in _storm_tick(team, now):
		if not held.has(sq):
			held.append(sq)
	for t: Dictionary in _teams.get(team, []):
		for sq in t.secs:
			if sq != null and is_instance_valid(sq) and not held.has(sq):
				held.append(sq)
		var fsq = t.get("ferry")
		if fsq != null and is_instance_valid(fsq) and not held.has(fsq):
			held.append(fsq)
	_tell(team, now)
	return held



func _adopt(team: int, now: float) -> void :
	var list: Array = _teams.get(team, [])
	for v in cmd.game.vehicles:
		if not _carrier_ok(team, v) or _hulls.has(v.get_instance_id()):
			continue
		var t: = {"v": v, "id": v.get_instance_id(), "team": team, "st": St.FILL, "since": now, "made": now, 
			"secs": [], "rally": v.global_position, "goal": {}, "place": {}, "op": -1, "last_pos": v.global_position, 
			"last_move": now, "run_t": now, "run_max": 120.0, "out_t": - INF, "walk": false, "walk_t": - INF, 
			"ferry": null, "ferry_at": Vector3.INF, "idle_t": now, "why": "", "fill_t": now, "kind": _kind(v)}
		list.append(t)
		_hulls[v.get_instance_id()] = t
		_stat(team).teams += 1
		_say(team, "%s is a team: %d seats inside, %d on top" % [_kind(v), v.bay.inside_capacity(), v.bay.top_capacity()])
	_teams[team] = list




func _adopt_decks(team: int, free: Array, now: float) -> void :
	var list: Array = _teams.get(team, [])
	var decks: = 0
	for t: Dictionary in list.duplicate():
		if not bool(t.get("deck", false)):
			continue
		decks += 1
		if int(t.st) == St.FILL and (t.secs as Array).is_empty() and float(t.get("empty_t", -1.0)) >= 0.0\
		and now - float(t.empty_t) > DECK_IDLE:
			_drop_team(team, t, "nobody left over to ride its deck")
			decks -= 1
	if decks >= DECK_MAX:
		return
	var rally: = _rally(team, list.size())
	var spare: = 0
	var sizes: Array = []
	for sq in free:
		if _rider_ok(team, sq, rally) and _men(sq) <= 6:
			spare += _men(sq)
			sizes.append(_men(sq))
	if spare < DECK_SPARE:
		return
	var f = cmd.war.force if cmd.war != null else null
	if f == null:
		return
	for v in cmd.game.vehicles:
		if decks >= DECK_MAX:
			break
		if v == null or not is_instance_valid(v) or v.dead or v.player or int(v.team) != team or _hulls.has(v.get_instance_id()):
			continue
		if not v.is_tank() or v.bay == null or v.bay.top_capacity() <= 0 or v.pit != null:
			continue

		var fits: = 0
		for n: int in sizes:
			if n <= int(v.bay.top_capacity()):
				fits += n
		if fits < DECK_SPARE:
			continue
		if _now() - float(_deck_dropped.get(v.get_instance_id(), - INF)) < DECK_AGAIN:
			continue
		if v.hp < v.max_hp() * 0.6:
			continue
		if v.tactics != null and v.tactics.engaged():
			continue
		if v.global_position.distance_to(rally) > DECK_REACH:
			continue

		if not _tank_free(f, team, v):
			continue
		var t: = {"v": v, "id": v.get_instance_id(), "team": team, "st": St.FILL, "since": now, "made": now, 
			"secs": [], "rally": v.global_position, "goal": {}, "place": {}, "op": -1, "last_pos": v.global_position, 
			"last_move": now, "run_t": now, "run_max": 120.0, "out_t": - INF, "walk": false, "walk_t": - INF, 
			"ferry": null, "ferry_at": Vector3.INF, "idle_t": now, "why": "", "fill_t": now, "kind": _kind(v), 
			"deck": true}
		list.append(t)
		_hulls[v.get_instance_id()] = t
		decks += 1
		_stat(team).teams += 1
		_say(team, "%s is a deck team: %d men on its deck (%d left over after the carriers)" % [_kind(v), v.bay.top_capacity(), spare])
	_teams[team] = list




func _tank_free(f, team: int, v) -> bool:
	if f._hull_free(team, v):
		return true
	if cmd.ops != null and cmd.ops.holds_hull(v):
		return false
	if cmd.armour != null and cmd.armour.busy(v):
		return false
	for g: Dictionary in f._groups.get(f._k(team), []):
		if (g.hulls as Array).has(v):
			if int(g.phase) != RtsForce.Phase.FORM:
				return false
			(g.hulls as Array).erase(v)
			var roles: Dictionary = g.get("roles", {})
			roles.erase(v.get_instance_id())
			return true

	var pk: Dictionary = f._parked.get(f._k(team), {})
	if pk.has(v.get_instance_id()):
		pk.erase(v.get_instance_id())
		return true
	return false


func _carrier_ok(team: int, v) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or v.player or int(v.team) != team:
		return false
	if v.bay == null or v.heli != null or not v.is_transport() or v.is_logistics():
		return false
	if Ambulance.is_ambulance(v):
		return false
	if cmd.ops != null and cmd.ops.holds_hull(v):
		return false
	if cmd.armour != null and cmd.armour.busy(v):
		return false
	return v.bay.inside_capacity() + v.bay.top_capacity() > 0


static func _kind(v) -> String:
	return String(Vehicle.KIND_NAME[int(v.kind)]) if int(v.kind) < Vehicle.KIND_NAME.size() else "HULL"


func _drop_team(team: int, t: Dictionary, why: String) -> void :
	_release_riders(t, true)
	var fs = t.get("ferry")
	if fs != null and is_instance_valid(fs):
		fs.ride_on = false
		_sqs.erase(fs.get_instance_id())
	if bool(t.get("deck", false)):
		_deck_dropped[int(t.id)] = _now()
	_hulls.erase(int(t.id))
	(_teams.get(team, []) as Array).erase(t)
	if t.v != null and is_instance_valid(t.v):
		CARRIER_DRIVE.release(t.v)
	_say(team, "%s's team ends: %s" % [String(t.kind), why])



func _release_riders(t: Dictionary, unload: bool) -> void :
	var hv: Vehicle = t.v if t.v != null and is_instance_valid(t.v) else null
	for sq in t.secs:
		if sq != null and is_instance_valid(sq):
			sq.ride_on = false
			_sqs.erase(sq.get_instance_id())
	if hv != null and not hv.dead and hv.bay != null:
		if unload and hv.bay.aboard() > 0:
			hv.bay.unload(hv.global_position - hv.global_transform.basis.z * 10.0)
		hv.bay.release_claims()
	t.secs = []






func _seats(hv: Vehicle) -> int:
	return int(hv.bay.inside_capacity()) + int(hv.bay.top_capacity())


func _men(sq) -> int:
	return (sq.alive() as Array).size() if sq != null and is_instance_valid(sq) else 0


func _dealt(t: Dictionary) -> int:
	var n: = 0
	for sq in t.secs:
		n += _men(sq)
	return n


func _fill(team: int, p: CommanderPersonality, t: Dictionary, free: Array, now: float) -> void :
	var hv: Vehicle = t.v

	var keep: Array = []
	for sq in t.secs:
		if sq != null and is_instance_valid(sq) and _men(sq) > 0:
			keep.append(sq)
		elif sq != null and is_instance_valid(sq):
			sq.ride_on = false
			_sqs.erase(sq.get_instance_id())
	t.secs = keep


	var hurt: bool = _hurt(hv)
	if hurt and not (t.secs as Array).is_empty():
		_give_back(team, t, now, "too hurt to carry them")
	var seats: = _seats(hv)
	var dealt: = _dealt(t)

	if int(t.st) == St.FILL and now - float(t.since) > FILL_GIVE and hv.bay.aboard() < READY_FLOOR and not (t.secs as Array).is_empty():
		_give_back(team, t, now, "too few to go after %d s" % roundi(FILL_GIVE))
		return
	if int(t.st) == St.READY and int(t.op) < 0 and now - float(t.since) > READY_MAX:
		_give_back(team, t, now, "no position for it in %d s" % roundi(READY_MAX))
		return

	if dealt < seats and int(t.st) == St.FILL and not hurt:
		var got: = _deal(team, t, free, seats - dealt)
		if got > 0:
			t.fill_t = now
			dealt = _dealt(t)

	var rally: Vector3 = t.rally
	if Vector2(hv.global_position.x - rally.x, hv.global_position.z - rally.z).length() > RALLY_AT:
		_go(hv, rally)
	else:
		_hold(hv)

	for sq in t.secs:
		sq.ride_on = true
		for m in sq.alive():
			if m.body != null and is_instance_valid(m.body) and m.body.carrier != hv:
				hv.bay.order_aboard(m.body, true)
	var aboard: int = hv.bay.aboard()
	t["aboard"] = aboard
	if int(t.st) == St.FILL:
		var full: = aboard >= seats - 1
		var waited: = now - float(t.fill_t)
		var enough: = aboard >= maxi(READY_FLOOR + 2, int(ceil(float(seats) * 0.6))) and waited > FILL_WAIT\
		and aboard >= dealt
		var long: = aboard >= READY_FLOOR and now - float(t.since) > FILL_MAX
		if full or enough or long:
			t.st = St.READY
			t.since = now
			t.why = "full" if full else ("nobody more to come" if enough else "long enough")
			_say(team, "%s READY at the rally (%d,%d): %d aboard of %d seats (%d inside, %d on top), %s" % [String(t.kind), 
				roundi(rally.x), roundi(rally.z), aboard, seats, hv.bay.inside.size(), hv.bay.on_top.size(), String(t.why)])
	if dealt == 0:
		if float(t.get("empty_t", -1.0)) < 0.0:
			t["empty_t"] = now
	else:
		t["empty_t"] = -1.0






func _light(hv: Vehicle) -> bool:
	return MrapHull.SEATS.has(hv.kind)


func _hurt(hv: Vehicle) -> bool:
	return hv.hp < hv.max_hp() * HURT_GO or hv.tracks_dead



func _give_back(team: int, t: Dictionary, now: float, why: String) -> void :
	for sq in t.secs:
		if sq != null and is_instance_valid(sq):
			_put_out[sq.get_instance_id()] = now
	_release_riders(t, true)
	t.st = St.FILL
	t.since = now
	t.fill_t = now
	t.op = -1
	_say(team, "%s gives its men back: %s" % [String(t.kind), why])




func _deal(team: int, t: Dictionary, free: Array, want: int) -> int:
	var hv: Vehicle = t.v
	var rally: Vector3 = t.rally
	var cands: Array = []
	_no = {}
	for sq in free:
		if not _rider_ok(team, sq, rally):
			continue
		cands.append(sq)
	t["no"] = _no.duplicate()
	if cands.is_empty():
		return 0

	cands.sort_custom( func(a, b) -> bool:
		var da: float = (a.centre() as Vector3).distance_to(rally) - float(_men(a)) * 6.0
		var db: float = (b.centre() as Vector3).distance_to(rally) - float(_men(b)) * 6.0
		return da < db)
	var got: = 0
	for sq in cands:
		var n: = _men(sq)

		if n > want - got:
			continue
		(t.secs as Array).append(sq)
		_sqs[sq.get_instance_id()] = t
		free.erase(sq)
		sq.ride_on = true

		got += n
		_say(team, "%s takes %s (%d men) for its seats: %d of %d dealt" % [String(t.kind), String(sq.name), n, 
			_dealt(t), _seats(hv)])
		if got >= want:
			break
	return got



var _no: = {}


func _rider_ok(team: int, sq, rally: Vector3) -> bool:
	if sq == null or not is_instance_valid(sq) or int(sq.team) != team or _sqs.has(sq.get_instance_id()):
		return false
	var n: = _men(sq)
	if n < 2:
		return _nope("one man")
	if _now() - float(_put_out.get(sq.get_instance_id(), - INF)) < HOLD_TAKEN:
		return _nope("holding what it took")
	if not (sq.hulls as Array).is_empty():
		return _nope("its own hull")
	if RUSH._engaged(sq):
		return _nope("in a fight")
	if (sq.centre() as Vector3).distance_to(rally) > RIDER_REACH:
		return _nope("far")
	for m in sq.alive():
		var b = m.body
		if b == null or not is_instance_valid(b):
			return false
		if NO_RIDE.has(int(b.cls.kind)):
			return _nope("support kind")
		if b.carrier != null:
			return _nope("aboard something")
	if cmd.war != null and cmd.war.is_picket(team, sq):
		return _nope("a flag's picket")

	var f = cmd.war.force if cmd.war != null else null
	if f != null:
		for g: Dictionary in f._groups.get(f._k(team), []):
			if int(g.phase) != RtsForce.Phase.FORM and (g.secs as Array).has(sq):
				return _nope("in a group on its way")

	if int(sq.cmd) == Squad.Cmd.CAPTURE and (sq.centre() as Vector3).distance_to(sq.cmd_at) < 35.0:
		return _nope("taking a flag")
	return true


func _nope(why: String) -> bool:
	_no[why] = int(_no.get(why, 0)) + 1
	return false






func _plan(team: int, p: CommanderPersonality, now: float) -> void :

	for op: Dictionary in (_ops.get(team, []) as Array).duplicate():
		if String(op.get("stage", "GO")) != "PREP":
			continue
		op.teams = (op.teams as Array).filter( func(t) -> bool: return t.v != null and is_instance_valid(t.v)\
		and not (t.v as Vehicle).dead and int(t.op) == int(op.id))
		if (op.teams as Array).is_empty():
			(_ops[team] as Array).erase(op)
			continue
		_screen(team, op, false)
		var can: = _screen_can(team, op)
		var wait: float = float((op.smoke as Dictionary).get("wait", SMOKE_WAIT))
		if can or now - float(op.t0) > wait:
			_go_op(team, op, now, "its mortar in reach" if can else "no mortar in reach in %d s" % roundi(wait))
		else:
			_why(op.teams, "waiting at the rally for its mortar to come into reach")
	var ready: Array = []
	var filling: = false
	for t: Dictionary in _teams.get(team, []):
		if int(t.st) == St.READY and int(t.op) < 0:
			ready.append(t)
		elif int(t.st) == St.FILL and _seats(t.v) > 0 and int(t.get("aboard", 0)) * 2 >= _seats(t.v):
			filling = true
	if ready.is_empty():
		return
	ready.sort_custom( func(a, b) -> bool: return float(a.since) < float(b.since))
	var oldest: float = now - float(ready[0].since)

	if filling and ready.size() < 2 and oldest < MASS_WAIT:
		_why(ready, "waiting for the carrier filling beside it")
		return
	var lead: Dictionary = ready[0]
	var from: Vector3 = (lead.v as Vehicle).global_position
	var going: Array = []
	for t: Dictionary in ready:
		var hv0: Vehicle = t.v
		if hv0.hp < hv0.max_hp() * HURT_GO or hv0.tracks_dead:
			t.why = "too hurt to go"
			continue
		if hv0.global_position.distance_to(from) <= LAUNCH_NEAR:
			going.append(t)
	if going.is_empty():
		return
	var pick: = _choose(team, p, going, now, oldest)



	if pick.is_empty():
		pick = _with_attack(team, from)

		if not pick.is_empty() and thin_hot_on and _rockets_at(team, pick.get("at", from))\
		and not _smoke_can(team, pick.get("at", from)):
			var armoured: Array = going.filter( func(t2) -> bool: return not _light(t2.v))
			if armoured.is_empty():
				_said["nogo_%d" % team] = "his attack's objective has rockets believed and no mortar to screen it: no thin hull goes"
				pick = {}
			else:
				going = armoured
	if pick.is_empty():
		_why(ready, String(_said.get("nogo_%d" % team, "no position worth it yet")))
		return
	_launch(team, going, pick, now)



func _choose(team: int, p: CommanderPersonality, going: Array, now: float, waited: float, near: = Vector3.INF, 
		radius: = INF) -> Dictionary:
	var f = cmd.war.force if cmd.war != null else null
	if f == null or cmd.brain == null:
		return {}
	var squads: Array = []
	var hulls: Array = []
	var from: = Vector3.ZERO
	for t: Dictionary in going:
		hulls.append(t.v)
		from += (t.v as Vehicle).global_position
		for sq in t.secs:
			if sq != null and is_instance_valid(sq):
				squads.append(sq)
	from /= float(maxi(going.size(), 1))
	var avail: = RtsEstimator.mix_of(squads, hulls)
	var thin: = false
	if thin_hot_on:
		for t: Dictionary in going:
			if _light(t.v):
				thin = true
				break
	var cands: Array = f._targets(team, f._groups.get(f._k(team), []))
	cands.append_array(_open_points(team))

	var reaches: Array = [MAX_RUN]
	if near == Vector3.INF and waited > IDLE_GO:
		reaches.append(MAX_RUN_FAR)
	for reach: float in reaches:
		var best: = {}
		var best_s: = - INF
		var best_u: = {}
		for c: Dictionary in cands:
			var at: Vector3 = c.get("at", Vector3.INF)
			if at == Vector3.INF:
				continue
			var d: = Vector2(at.x - from.x, at.z - from.z).length()
			if d > reach:
				continue
			if near != Vector3.INF and Vector2(at.x - near.x, at.z - near.z).length() > radius:
				continue
			if thin and _rockets_at(team, at) and not _smoke_can(team, at):
				continue
			var u: Dictionary = cmd.brain._utility(team, {"target": c, "plan": RtsForce.Plan.ASSAULT, "score": 1.0}, avail)
			var s: float = float(u.score)
			if s > best_s:
				best_s = s
				best = c
				best_u = u
		if best.is_empty():
			_said["nogo_%d" % team] = "no position of theirs within %d m" % roundi(reach)
			continue
		var feas: float = float(best_u.get("feas", 0.0))
		if (near == Vector3.INF and feas < GO_FEAS and not (waited > IDLE_GO and feas >= IDLE_FEAS))\
		or (near != Vector3.INF and feas < IDLE_FEAS):
			_said["nogo_%d" % team] = "the best within %d m, %s, at odds %.2f (wants %.2f; %.2f after %d s)" % [roundi(reach), 
				_tname(best), feas, GO_FEAS, IDLE_FEAS, roundi(IDLE_GO)]
			continue
		var out: = best.duplicate()
		out["feas"] = feas
		return out
	return {}



func _with_attack(team: int, from: Vector3) -> Dictionary:
	var f = cmd.war.force if cmd.war != null else null
	if f == null:
		return {}
	var best: = {}
	var best_d: = INF
	for g: Dictionary in f._groups.get(f._k(team), []):
		if int(g.phase) != RtsForce.Phase.MOVE and int(g.phase) != RtsForce.Phase.ATTACK:
			continue
		var tg: Dictionary = g.get("target", {})
		var at: Vector3 = tg.get("at", Vector3.INF)
		if at == Vector3.INF:
			continue
		var k: = String(tg.get("kind", ""))
		if k != "struct" and k != "point" and k != "town" and k != "guns":
			continue
		var d: = Vector2(at.x - from.x, at.z - from.z).length()
		if d > MAX_RUN or d >= best_d:
			continue
		best_d = d
		best = tg.duplicate()
		best["with_group"] = int(g.id)
	if not best.is_empty():
		_stat(team)["with_attack"] = int(_stat(team).get("with_attack", 0)) + 1
	return best



func _open_points(team: int) -> Array:
	var out: Array = []
	var net = cmd.net
	if net == null or net.points == null:
		return out
	var i: = 0
	for pt in net.points.points:
		if int(pt.holder) < 0:
			out.append({"at": pt.at, "kind": "point", "ref": pt, "id": RtsForce.GROUND_ID - i, "d": 0.0, 
				"letter": String(pt.letter)})
		i += 1
	return out


static func _tname(c: Dictionary) -> String:
	var k: = String(c.get("kind", ""))
	var at: Vector3 = c.get("at", Vector3.ZERO)
	if k == "point":
		var pt = c.get("ref")
		var letter: = String(c.get("letter", ""))
		if letter == "" and pt != null and pt is Object and is_instance_valid(pt) and pt.get("letter") != null:
			letter = String(pt.letter)
		return "point %s (%d,%d)" % [letter, roundi(at.x), roundi(at.z)]
	if k == "struct":
		var r = c.get("ref")
		var w: = "their base"
		if r != null and is_instance_valid(r) and r is Facility:
			w = "their %s" % String(Facility.KIND_NAME[int((r as Facility).kind)]).to_lower()
		return "%s (%d,%d)" % [w, roundi(at.x), roundi(at.z)]
	return "%s (%d,%d)" % [k if k != "" else "a position", roundi(at.x), roundi(at.z)]




func _places_for(team: int, goal: Dictionary, from: Vector3, n: int) -> Array:
	var f = cmd.war.force
	var at: Vector3 = goal.at
	var half: float = RUSH._face_half(goal)
	var places: Array = RUSH._places(f, team, at, from, n, half)
	for pl: Dictionary in places:
		var c: Vector3 = pl.get("cell", at)
		if not bool(pl.get("pos", false)) and Vector2(c.x - at.x, c.z - at.z).length() > TRENCH_NEAR:
			places = []
			break
	if places.is_empty():
		places = RUSH._pos_places(f, at, from, n, half)
	if places.is_empty():
		var back: = Vector3(from.x - at.x, 0.0, from.z - at.z).normalized()
		places = [{"cell": Vector3(at.x, 0.0, at.z), "drop": at + back * (half + RUSH.POS_OFF), "back": back, "pos": true}]
	return places


func _launch(team: int, going: Array, goal: Dictionary, now: float) -> void :
	var at: Vector3 = goal.at
	var from: = Vector3.ZERO
	for t: Dictionary in going:
		from += (t.v as Vehicle).global_position
	from /= float(going.size())
	var places: Array = _places_for(team, goal, from, going.size())
	_op_n += 1
	var hot: = _rockets_at(team, at)
	var op: = {"id": _op_n, "team": team, "goal": goal, "at": at, "t0": now, "teams": going, "hot": hot, 
		"smoke": {"asked": false, "laid": false, "why": ""}, "from": from}
	var ops: Array = _ops.get(team, [])
	ops.append(op)
	_ops[team] = ops
	op["stage"] = "PREP"
	var i: = 0
	for t: Dictionary in going:
		var pl: Dictionary = places[mini(i, places.size() - 1)].duplicate()
		if i >= places.size():
			var back2: Vector3 = pl.back
			var perp: = Vector3( - back2.z, 0.0, back2.x)
			pl.drop = (pl.drop as Vector3) + perp * (RUSH.GAP * float(i - places.size() + 1))
		i += 1
		if bool(t.get("deck", false)):

			pl.drop = (pl.drop as Vector3) + (pl.back as Vector3) * DECK_SHORT
			pl.pos = true
		t.place = pl
		t.goal = goal
		t.op = int(op.id)
	_say(team, "ASSAULT %d planned on %s with %d carrier%s, %d m off%s%s" % [int(op.id), _tname(goal), going.size(), 
		"" if going.size() == 1 else "s", roundi(Vector2(at.x - from.x, at.z - from.z).length()), 
		", rockets believed there" if hot else "", 
		(", with F%d's attack" % int(goal.with_group)) if goal.has("with_group") else ""])

	_screen(team, op, false)
	if _screen_can(team, op) or not bool((op.smoke as Dictionary).get("walked", false)):
		_go_op(team, op, now, "its mortar in reach" if _screen_can(team, op) else "no mortar to walk up")



func _go_op(team: int, op: Dictionary, now: float, why: String) -> void :
	op.stage = "GO"
	op.t_go = now
	var going: Array = op.teams
	var goal: Dictionary = op.goal
	var at: Vector3 = op.at
	var hot: bool = bool(op.hot)
	var from: = Vector3.ZERO
	for t: Dictionary in going:
		from += (t.v as Vehicle).global_position
	from /= float(maxi(going.size(), 1))
	var words: = PackedStringArray()
	var aboard: = 0
	var seats: = 0
	for t: Dictionary in going:
		var hv: Vehicle = t.v
		var pl: Dictionary = t.place

		var on_board: Array = []
		for sq in t.secs:
			if sq == null or not is_instance_valid(sq):
				continue
			var in_it: = false
			for m in sq.alive():
				if m.body != null and m.body.carrier == hv:
					in_it = true
					break
			if in_it:
				on_board.append(sq)
			else:
				sq.ride_on = false
				_sqs.erase(sq.get_instance_id())
		t.secs = on_board
		hv.bay.release_claims()
		t.st = St.RUN
		t.since = now
		t.run_t = now
		t.last_pos = hv.global_position
		t.last_move = now
		t["hp_go"] = hv.hp
		t["more"] = 0
		var way: = Vector2(hv.global_position.x - (pl.drop as Vector3).x, hv.global_position.z - (pl.drop as Vector3).z).length()
		t.run_max = RUN_BASE + way / RUN_SPEED
		var drive = CARRIER_DRIVE.of(hv)
		if drive != null:
			drive.sq = t.secs[0] if not (t.secs as Array).is_empty() else null
			drive.active = true
			drive._for = pl.drop
			drive.rush_hot = hot
		_go(hv, pl.drop)
		aboard += hv.bay.aboard()
		seats += _seats(hv)
		words.append("%s %d/%d (%d on top)" % [String(t.kind), hv.bay.aboard(), _seats(hv), hv.bay.on_top.size()])
	var st: = _stat(team)
	st.assaults += 1
	st.launched_hulls += going.size()
	st.aboard_at_go += aboard
	st.seats_at_go += seats
	_say(team, "ASSAULT %d GOES on %s (%s): %d carrier%s, %d of %d aboard (%s), %d m from (%d,%d)%s" % [int(op.id), 
		_tname(goal), why, going.size(), "" if going.size() == 1 else "s", aboard, seats, ", ".join(words), 
		roundi(Vector2(at.x - from.x, at.z - from.z).length()), roundi(from.x), roundi(from.z), 
		", rockets believed there: weaving" if hot else ""])

	var near: = INF
	for t: Dictionary in going:
		var hv2: Vehicle = t.v
		near = minf(near, Vector2(hv2.global_position.x - (t.place.drop as Vector3).x, hv2.global_position.z - (t.place.drop as Vector3).z).length())
	if near <= SMOKE_ASK:
		_screen(team, op, true)


func _rockets_at(team: int, at: Vector3) -> bool:
	if cmd.brain == null:
		return false
	var d: Dictionary = cmd.brain.defence(team, at, 70.0, 0.0)
	var mix: Dictionary = d.get("mix", {})
	return float(mix.get(RtsEstimator.Role.AT, 0.0)) >= 0.5


func _op(team: int, id: int) -> Dictionary:
	for op: Dictionary in _ops.get(team, []):
		if int(op.id) == id:
			return op
	return {}






func _run(team: int, p: CommanderPersonality, t: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	var pl: Dictionary = t.place
	var to: Vector3 = pl.drop
	var gap: = Vector2(hv.global_position.x - to.x, hv.global_position.z - to.z).length()
	var op: = _op(team, int(t.op))
	var goal_at: Vector3 = (t.goal as Dictionary).get("at", to)
	var to_goal: = Vector2(hv.global_position.x - goal_at.x, hv.global_position.z - goal_at.z).length()

	if hv.global_position.distance_to(t.last_pos) >= STALL_M:
		t.last_pos = hv.global_position
		t.last_move = now

	if hv.bay.aboard() == 0:
		if bool(t.get("deck", false)) and not (t.secs as Array).is_empty():

			_say(team, "%s's deck riders are off %d m short: they go on behind it" % [String(t.kind), roundi(gap)])
			_doors(team, t, now)
			return
		_guard(team, t, "drove on empty: back to the rally")
		_to_back(team, t, now)
		return
	if _goal_gone(team, t):
		var nxt: = _choose(team, p, [t], now, INF, goal_at, RETARGET_R)
		if not nxt.is_empty() and _key(nxt) != _key(t.goal):
			_stat(team).retarget += 1
			_say(team, "%s's position %s is taken or gone: on to %s" % [String(t.kind), _tname(t.goal), _tname(nxt)])
			_relaunch(team, t, nxt, now)
			return
		_stat(team).back_loaded += 1
		_say(team, "%s's position %s is taken or gone, nothing near: back to the rally with its %d aboard" % [
			String(t.kind), _tname(t.goal), hv.bay.aboard()])
		_to_back(team, t, now)
		return


	var hp_go: float = float(t.get("hp_go", hv.max_hp()))
	var hit_now: bool = hv.hp < hv.max_hp() * HURT_OUT and hv.hp < hp_go - 1.0
	var dying: bool = hv.hp < hv.max_hp() * HURT_DYING or hv.tracks_dead
	var hurt: bool = dying or (hit_now and to_goal <= OUT_EARLY)
	var stalled: bool = now - float(t.last_move) > STALL_OUT
	var late: bool = now - float(t.run_t) > float(t.run_max)

	if late and not stalled and now - float(t.last_move) < 8.0 and int(t.get("more", 0)) < RUN_MORE_N:
		t["more"] = int(t.get("more", 0)) + 1
		t.run_max = float(t.run_max) + RUN_MORE
		late = false
	if hurt or stalled or late:
		var why: = ("dying" if dying else "hit") if hurt else ("stuck" if stalled else "too long on the way")
		if to_goal <= OUT_EARLY or dying:
			_guard(team, t, "%s %d m from its place, %d m from the position: out here" % [why, roundi(gap), roundi(to_goal)])
			_doors(team, t, now)
		else:
			_stat(team).back_loaded += 1
			_guard(team, t, "%s %d m from the position: back to the rally with its men aboard" % [why, roundi(to_goal)])
			_to_back(team, t, now)
		return

	if bool(t.get("deck", false)) and hv.tactics != null and hv.tactics.engaged() and hv.bay.aboard() > 0:
		_say(team, "%s meets armour %d m short: its riders down behind it" % [String(t.kind), roundi(gap)])
		_doors(team, t, now)
		return

	var there: bool = gap <= STOP_R or (gap <= STOP_FAR and not hv.has_orders())
	if there:
		_doors(team, t, now)
		return

	if not op.is_empty() and gap <= SMOKE_ASK:
		_screen(team, op, true)



	if now - float(t.last_move) > STALL_S and now - float(t.get("reorder_t", - INF)) > STALL_S * 0.5:
		hv.order_to(to + Vector3(randf_range(-2.0, 2.0), 0.0, randf_range(-2.0, 2.0)))
		t["reorder_t"] = now
	else:
		_go(hv, to)


func _key(c: Dictionary) -> String:
	return "%s:%d" % [String(c.get("kind", "")), int(c.get("id", 0))]



func _goal_gone(team: int, t: Dictionary) -> bool:
	var g: Dictionary = t.goal
	var k: = String(g.get("kind", ""))
	var r = g.get("ref")
	if k == "struct":
		if r == null or not is_instance_valid(r):
			return true
		if int(r.team) == team:
			return true
		if r.get("hp") != null and float(r.hp) <= 0.0:
			return true
		return false
	if k == "point":



		var pt = _point_of(g)
		return pt != null and int(pt.holder) == team and not pt.being_taken()
	if k == "town" and cmd.net != null and g.has("town"):
		var j: = int(g.town)
		if j >= 0 and j < (cmd.net.towns as Array).size():
			var tw = cmd.net.towns[j]
			return tw != null and tw.get("holder") != null and int(tw.holder) == team and not tw.being_taken()
	return false



func _point_of(g: Dictionary):
	var r = g.get("ref")
	if r != null and r is Object and is_instance_valid(r) and r.get("holder") != null:
		return r
	if cmd.net != null and cmd.net.points != null and g.has("point"):
		var i: = int(g.point)
		if i >= 0 and i < cmd.net.points.points.size():
			return cmd.net.points.points[i]
	return null


func _relaunch(team: int, t: Dictionary, goal: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	var places: Array = _places_for(team, goal, hv.global_position, 1)
	t.place = places[0]
	t.goal = goal
	t.run_t = now
	var way: = Vector2(hv.global_position.x - (t.place.drop as Vector3).x, hv.global_position.z - (t.place.drop as Vector3).z).length()
	t.run_max = RUN_BASE + way / RUN_SPEED
	var drive = CARRIER_DRIVE.of(hv)
	if drive != null:
		drive._for = t.place.drop
	_go(hv, t.place.drop)






func _doors(team: int, t: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	var pl: Dictionary = t.place
	var cell: Vector3 = pl.get("cell", hv.global_position)
	var goal_at: Vector3 = (t.goal as Dictionary).get("at", cell)
	var drive = CARRIER_DRIVE.of(hv)
	if drive != null:
		drive.rush_hot = false
	CARRIER_DRIVE.release(hv)
	hv.stop()
	var n: int = hv.bay.aboard()
	var gap: = Vector2(hv.global_position.x - (pl.drop as Vector3).x, hv.global_position.z - (pl.drop as Vector3).z).length()
	var to_goal: = Vector2(hv.global_position.x - goal_at.x, hv.global_position.z - goal_at.z).length()

	var own: = _own_ground(team, hv.global_position) and not _own_ground(team, goal_at)
	if n > 0:
		hv.bay.unload(cell)
	t["last_drop"] = {"job": "assault", "t": now}
	var st: = _stat(team)
	st.doors += 1
	st.men_out += n
	var half: float = RUSH._face_half(t.goal)
	if to_goal <= half + RUSH.POS_OFF + 14.0:
		st.doors_at += 1
	else:
		st.doors_short += 1
	t.st = St.OUT
	t.out_t = now
	t.walk = false
	t.walk_t = now
	_say(team, "%s DOORS on %s: %d out, %d m from its place, %d m from the position%s" % [String(t.kind), _tname(t.goal), 
		n, roundi(gap), roundi(to_goal), ", IN OUR OWN GROUND" if own else ""])
	if own:
		_guard(team, t, "its doors opened in our own ground")
	_storm(team, t)


func _out_step(team: int, t: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	var pl: Dictionary = t.place
	var trench: bool = not bool(pl.get("pos", false))

	for sq in t.secs:
		if sq == null or not is_instance_valid(sq):
			continue
		var still: = false
		for m in sq.alive():
			if m.body != null and m.body.carrier == hv:
				still = true
				break
		if not still:
			sq.ride_on = false

	if way_out_on:
		var op_o: = _op(team, int(t.op))
		var light: bool = _light(hv)
		if light or bool(op_o.get("hot", false)):
			if hv.bay.aboard() == 0 or now - float(t.out_t) > LIGHT_OUT_S:
				_storm(team, t)
				_say(team, "%s out of their fire, its men out (%s)" % [String(t.kind), "a thin hull" if light else "rockets believed"])
				_to_back(team, t, now)
			else:
				_hold(hv)
			return

	var hw = load(HULL_WALK_PATH)
	if not trench and not hv.tracks_dead and hv.hp >= hv.max_hp() * HURT_OUT and hw.can_cover(hv)\
	and now - float(t.out_t) <= (WALK_ARMOUR if way_out_on else WALK_MAX):
		if now - float(t.out_t) <= WALK_TAKE:
			var brains: Array = []
			for sq in t.secs:
				if sq != null and is_instance_valid(sq):
					for m in sq.alive():
						if m.body != null and is_instance_valid(m.body) and m.body.carrier == null and not m.body.downed\
						and m.hull_walk == null:
							brains.append(m)
			if not brains.is_empty():
				var w = hw.attach(cmd.game, hv, brains, false)
				if w != null and not bool(t.walk):
					t.walk = true
					_say(team, "%s's men walk in behind it: %d in its lee" % [String(t.kind), brains.size()])
		if bool(t.walk) and hv.hull_walk != null:
			var goal_at: Vector3 = (t.goal as Dictionary).get("at", hv.global_position)
			var back: Vector3 = pl.get("back", Vector3.ZERO)
			var in_at: Vector3 = (pl.drop as Vector3) - back * WALK_IN
			if Vector2(hv.global_position.x - in_at.x, hv.global_position.z - in_at.z).length() > 3.0\
			and Vector2(hv.global_position.x - goal_at.x, hv.global_position.z - goal_at.z).length() > RUSH._face_half(t.goal) + 6.0:
				_go(hv, in_at)
				_storm(team, t)
				return
	_end_walk(hv)
	_hold(hv)
	t.st = St.COVER
	t.since = now
	_storm(team, t)


func _end_walk(hv) -> void :
	if hv != null and is_instance_valid(hv) and hv.hull_walk != null:
		hv.hull_walk.end("the carrier's walk in over")



func _storm(team: int, t: Dictionary) -> void :
	var cell: Vector3 = (t.place as Dictionary).get("cell", (t.goal as Dictionary).get("at", Vector3.ZERO))
	var hv: Vehicle = t.v
	var taker = _base_taker(team, t.goal, t.secs)
	for sq in t.secs:
		if sq == null or not is_instance_valid(sq) or _men(sq) == 0 or sq == taker:
			continue

		var job: = _storm_job(t.goal, cell)
		if (sq.cmd == Squad.Cmd.ASSAULT or sq.cmd == Squad.Cmd.CAPTURE) and (sq.cmd_at as Vector3).distance_to(job.at) < 9.0:
			continue

		if hv != null and is_instance_valid(hv) and hv.hull_walk != null and int(t.st) == St.OUT:
			continue
		cmd._assign(sq, job)


func _cover(team: int, t: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	var op: = _op(team, int(t.op))
	var hot: bool = bool(op.get("hot", false))
	_storm(team, t)
	var empty: bool = hv.bay.aboard() == 0
	var stood: = now - float(t.out_t)
	if empty and (stood > (COVER_ARMOUR if way_out_on else COVER_S) or hot):

		_to_back(team, t, now)
	elif not empty and stood > COVER_S + 15.0:
		_guard(team, t, "%d men would not get out: put out" % hv.bay.aboard())
		hv.bay.unload((t.place as Dictionary).get("cell", hv.global_position))
	else:
		_hold(hv)


func _to_back(team: int, t: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	_end_walk(hv)
	CARRIER_DRIVE.release(hv)

	var out: Array = []
	var keep: Array = []
	for sq in t.secs:
		if sq == null or not is_instance_valid(sq):
			continue
		var aboard: = false
		for m in sq.alive():
			if m.body != null and m.body.carrier == hv:
				aboard = true
				break
		if aboard:
			keep.append(sq)
		else:
			out.append(sq)
	for sq in out:
		sq.ride_on = false
		_sqs.erase(sq.get_instance_id())
		_put_out[sq.get_instance_id()] = now
		_storming.append({"sq": sq, "team": team, "at": (t.place as Dictionary).get("cell", hv.global_position), 
			"until": now + STORM_HOLD, "goal": t.goal})
	t.secs = keep
	t.st = St.BACK
	t.since = now
	t.op = -1

	if way_out_on:
		var bk: Vector3 = (t.place as Dictionary).get("back", Vector3.ZERO)
		if bk == Vector3.ZERO:
			var ga: Vector3 = (t.goal as Dictionary).get("at", hv.global_position)
			bk = Vector3(hv.global_position.x - ga.x, 0.0, hv.global_position.z - ga.z)
			bk = bk.normalized() if bk.length_squared() > 1.0 else Vector3.ZERO
		if bk != Vector3.ZERO:
			t["exit_at"] = hv.global_position + bk * EXIT_BACK
			t["exit_t"] = now
			_go(hv, t.exit_at)
			return
	_go(hv, t.rally)




func _base_taker(team: int, goal: Dictionary, secs: Array):
	var gref = goal.get("ref")
	if gref == null or not is_instance_valid(gref) or not (gref is Fob) or int(gref.team) == team or cmd.war == null:
		return null
	var near: Array = []
	for sq in secs:
		if sq != null and is_instance_valid(sq) and _men(sq) > 0\
		and (sq.centre() as Vector3).distance_to((gref as Node3D).global_position) <= RtsForce.INTO_NEAR:
			near.append(sq)
	if near.is_empty():
		return null
	return cmd.war._taker(team, {"at": (gref as Node3D).global_position, "kind": "struct", "ref": gref, 
		"id": int(goal.get("id", 0))}, near)



var _storming: Array = []

var _put_out: = {}


func _storm_tick(team: int, now: float) -> Array:
	var held: Array = []
	for e: Dictionary in _storming.duplicate():
		if int(e.team) != team:
			continue
		var sq = e.sq
		e.until = EXP_V2.storm_until(team, e, now)
		if sq == null or not is_instance_valid(sq) or _men(sq) == 0 or now > float(e.until):
			_storming.erase(e)
			continue
		held.append(sq)
		var cell: Vector3 = e.at
		cell = EXP_V2.storm_cell(team, e.get("goal", {}), cell)
		if _base_taker(team, e.get("goal", {}), [sq]) == sq:
			continue
		var job: = _storm_job(e.get("goal", {}), cell)
		if not ((sq.cmd == Squad.Cmd.ASSAULT or sq.cmd == Squad.Cmd.CAPTURE) and (sq.cmd_at as Vector3).distance_to(job.at) < 9.0):
			cmd._assign(sq, job)
	return held





func _storm_job(goal: Dictionary, cell: Vector3) -> Dictionary:
	if String(goal.get("kind", "")) == "point":
		var pt = _point_of(goal)
		var at: Vector3 = pt.at if pt != null else goal.get("at", cell)
		return {"at": at, "task": RtsCommander.Task.CAPTURE, "score": 99.0, "ref": null, "ring": true}
	return {"at": cell, "task": RtsCommander.Task.STORM, "score": 99.0, "ref": null}


func _back(team: int, t: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	if hv.tracks_dead:
		if not (t.secs as Array).is_empty():
			_give_back(team, t, now, "its tracks gone on the way back")
		else:
			t.st = St.FILL
			t.since = now
		return
	if way_out_on and t.has("exit_at"):
		var ex: Vector3 = t.exit_at
		if now - float(t.get("exit_t", 0.0)) < EXIT_S and Vector2(hv.global_position.x - ex.x, hv.global_position.z - ex.z).length() > 4.0:
			_go(hv, ex)
			return
		t.erase("exit_at")
	var rally: Vector3 = t.rally
	if Vector2(hv.global_position.x - rally.x, hv.global_position.z - rally.z).length() <= RALLY_AT:
		t.st = St.FILL
		t.since = now
		t.fill_t = now
		_hold(hv)
		return
	_go(hv, rally)








func _screen(team: int, op: Dictionary, lay: bool) -> void :
	var sm: Dictionary = op.smoke
	if bool(sm.get("laid", false)):
		return
	var at: Vector3 = op.at
	var from: Vector3 = op.from
	var goal: Dictionary = op.goal
	var back: = Vector3(from.x - at.x, 0.0, from.z - at.z)
	if back.length_squared() < 1.0:
		return
	back = back.normalized()
	var cells: Array = (RUSH._cells(cmd.war.force, team, at) as Array).filter( func(q) -> bool:
		return Vector2(q.x - at.x, q.z - at.z).length() <= TRENCH_NEAR)
	var near: Vector3 = at
	var short: float = RUSH._face_half(goal) + 9.0
	if not cells.is_empty():
		var nd: = INF
		for q: Vector3 in cells:
			var d: = Vector2(q.x - from.x, q.z - from.z).length()
			if d < nd:
				nd = d
				near = q
		short = 12.0
	var spot: Vector3 = near + back * short
	var axis: = Vector3( - back.z, 0.0, back.x)
	var r: = clampf(10.0 + 5.0 * float((op.teams as Array).size()), MortarTeam.SHEAF_MIN, minf(MortarTeam.SHEAF_MAX, 24.0))
	sm["spot"] = spot
	sm["r"] = r
	var best: MortarTeam = null
	var best_d: = INF
	var walk: MortarTeam = null
	var walk_d: = INF

	var n_pairs: = 0
	var n_short: = 0
	var far_d: = INF
	for mt in _pairs(team):
		n_pairs += 1
		if mt.rounds < MortarSmoke.rounds_for(r):
			n_short += 1
			continue
		if mt.laying_smoke() or mt.standing():
			continue
		var d: float = MortarTeam._flat_dist(mt.gun_position(), spot)
		if d >= MortarBomb.MIN_RANGE and d <= MortarBomb.max_range() - 4.0:
			if d < best_d:
				best_d = d
				best = mt
		elif d > MortarBomb.max_range() - 4.0 and d < walk_d and d < 520.0:
			walk_d = d
			walk = mt
		elif d >= 520.0:
			far_d = minf(far_d, d)
	if lay:
		if best != null and best.smoke_mission(spot, r, axis):
			sm.laid = true
			sm.asked = true
			_stat(team).smokes += 1
			_say(team, "ASSAULT %d SMOKE: the pair %d m from the screen lays it, %d m wide, %d m short of %s" % [int(op.id), 
				roundi(best_d), roundi(r * 2.0), roundi(short), _tname(goal)])
			return
		if not bool(sm.get("none_said", false)):
			sm.none_said = true
			_stat(team).smoke_none += 1
			var why: = "his pairs busy firing or stood down"
			if walk != null:
				why = "no pair of ours in reach (%d m at the nearest)" % roundi(walk_d)
			elif n_pairs == 0:
				why = "no mortar team of his"
			elif n_short == n_pairs:
				why = "his %d pair%s short of the %d rounds a screen takes" % [n_pairs, "" if n_pairs == 1 else "s", MortarSmoke.rounds_for(r)]
			elif far_d < INF:
				why = "no pair within 520 m (the nearest %d m)" % roundi(far_d)
			_say(team, "ASSAULT %d no mortar smoke: %s; the carriers' own smoke at the doors" % [int(op.id), why])
		return

	if best == null and walk != null and not bool(sm.get("walked", false)):
		var fp: Vector3 = walk._firing_point(spot)
		if walk.brain1 != null and is_instance_valid(walk.brain1):
			sm["squad"] = walk.brain1.squad
			walk.brain1.take_order(fp, null, 6.0, true)
			if walk.brain2 != null and is_instance_valid(walk.brain2):
				walk.brain2.take_order(fp + Vector3(1.3, 0.0, 0.0), null, 6.0, true)
			sm.walked = true

			sm["wait"] = clampf(MortarTeam._flat_dist(walk.gun_position(), fp) / 1.6 + 15.0, 40.0, 150.0)
			_say(team, "ASSAULT %d: its mortar walked up %d m to lay the screen" % [int(op.id), roundi(MortarTeam._flat_dist(walk.gun_position(), fp))])



func _screen_can(team: int, op: Dictionary) -> bool:
	var sm: Dictionary = op.smoke
	if bool(sm.get("laid", false)):
		return true
	var spot: Vector3 = sm.get("spot", Vector3.INF)
	if spot == Vector3.INF:
		return false
	var r: float = float(sm.get("r", 16.0))
	for mt in _pairs(team):
		if mt.rounds < MortarSmoke.rounds_for(r) or mt.laying_smoke() or mt.standing():
			continue
		var d: float = MortarTeam._flat_dist(mt.gun_position(), spot)
		if d >= MortarBomb.MIN_RANGE and d <= MortarBomb.max_range() - 4.0 and mt.refusal(spot).is_empty():
			return true
	return false



func _pairs(team: int) -> Array:
	var out: Array = []
	var seen: = {}
	for sq in cmd._my_squads(team):
		if sq == null or not is_instance_valid(sq):
			continue
		for m in sq.alive():
			var b = m.body
			if b == null or not is_instance_valid(b) or b.get("mortar_team") == null:
				continue
			var mt = b.mortar_team
			if mt == null or not is_instance_valid(mt) or seen.has(mt.get_instance_id()):
				continue
			seen[mt.get_instance_id()] = true
			if mt._serviceable():
				out.append(mt)
	return out







func _ferry_pick(team: int, free: Array, now: float) -> void :
	for t: Dictionary in _teams.get(team, []):
		if int(t.st) != St.FILL or not (t.secs as Array).is_empty():
			continue
		if float(t.get("empty_t", -1.0)) < 0.0 or now - float(t.empty_t) < FERRY_IDLE:
			continue
		var hv: Vehicle = t.v
		if _hurt(hv):
			continue
		var best = null
		var best_d: = INF

		for sq in free:
			if sq == null or not is_instance_valid(sq) or int(sq.team) != team or _sqs.has(sq.get_instance_id()):
				continue
			if _men(sq) == 0 or _men(sq) > _seats(hv) or not (sq.hulls as Array).is_empty() or RUSH._engaged(sq):
				continue
			if not (sq.cmd == Squad.Cmd.MOVE or sq.cmd == Squad.Cmd.CAPTURE):
				continue
			var c: Vector3 = sq.centre()
			var dest: Vector3 = sq.cmd_at
			if Vector2(dest.x - c.x, dest.z - c.z).length() < FERRY_MIN:
				continue
			var d: = Vector2(c.x - hv.global_position.x, c.z - hv.global_position.z).length()
			if d > FERRY_PICK or d >= best_d:
				continue
			var any_aboard: = false
			var bad: = false
			for m in sq.alive():
				if m.body == null or not is_instance_valid(m.body) or m.body.carrier != null:
					any_aboard = true
				elif NO_RIDE.has(int(m.body.cls.kind)) and int(m.body.cls.kind) != SoldierClass.Kind.SPOTTER\
				and int(m.body.cls.kind) != SoldierClass.Kind.SNIPER:
					bad = true
			if any_aboard or bad:
				continue


			if _near_enemy(team, dest, FERRY_SAFE):
				continue
			best = sq
			best_d = d
		if best == null:
			continue
		free.erase(best)
		t.ferry = best
		t.ferry_t = now
		t.st = St.FERRY
		t.since = now
		t.ferry_stage = 0
		t["ferry_tries"] = 0
		_sqs[best.get_instance_id()] = t
		best.ride_on = true
		var dest0: Vector3 = best.cmd_at
		_say(team, "%s FERRY: takes %s (%d men) %d m to (%d,%d)" % [String(t.kind), String(best.name), _men(best), 
			roundi(Vector2(dest0.x - (best.centre() as Vector3).x, dest0.z - (best.centre() as Vector3).z).length()), 
			roundi(dest0.x), roundi(dest0.z)])


func _ferry_step(team: int, t: Dictionary, now: float) -> void :
	var hv: Vehicle = t.v
	var sq = t.ferry
	if sq == null or not is_instance_valid(sq) or _men(sq) == 0:
		_ferry_end(team, t, now, "its section gone")
		return
	var dest: Vector3 = sq.cmd_at
	if int(t.ferry_stage) == 0:

		var c: Vector3 = sq.centre()
		if hv.global_position.distance_to(c) > 22.0:
			_go(hv, c)
		else:
			_hold(hv)
		var men: = 0
		for m in sq.alive():
			men += 1
			if m.body != null and is_instance_valid(m.body) and m.body.carrier != hv:
				hv.bay.order_aboard(m.body, true)
		var in_n: int = hv.bay.aboard()
		if in_n >= men or (in_n > 0 and now - float(t.ferry_t) > FERRY_BOARD):
			t.ferry_stage = 1
			t.run_t = now
			t.last_pos = hv.global_position
			t.last_move = now
			hv.bay.release_claims()
			var way: = Vector2(hv.global_position.x - dest.x, hv.global_position.z - dest.z).length()
			t.run_max = RUN_BASE + way / RUN_SPEED
		elif now - float(t.ferry_t) > FERRY_BOARD * 2.0:
			_ferry_end(team, t, now, "they never got in")
		return

	if hv.bay.aboard() == 0:
		_ferry_end(team, t, now, "empty")
		return
	if hv.global_position.distance_to(t.last_pos) >= STALL_M:
		t.last_pos = hv.global_position
		t.last_move = now
	var gap: = Vector2(hv.global_position.x - dest.x, hv.global_position.z - dest.z).length()
	var stuck: bool = now - float(t.last_move) > STALL_OUT or now - float(t.run_t) > float(t.run_max)\
	or hv.tracks_dead or hv.hp < hv.max_hp() * HURT_OUT

	if stuck and not hv.tracks_dead and hv.hp >= hv.max_hp() * HURT_OUT and int(t.get("ferry_tries", 0)) < 2:
		t["ferry_tries"] = int(t.get("ferry_tries", 0)) + 1
		var map = cmd.game.map
		var alt: Vector3 = map.nearest_free_vehicle(dest) if map != null else dest
		hv.order_to(alt + Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0)))
		t.last_move = now
		t.run_t = now
		return
	if gap <= FERRY_DROP or (gap <= FERRY_DROP * 2.0 and not hv.has_orders()) or stuck:
		var own: = _own_ground(team, hv.global_position) and not _own_ground(team, dest)
		var n: int = hv.bay.aboard()
		hv.stop()
		hv.bay.unload(dest)
		t["last_drop"] = {"job": "ferry", "t": now}
		_stat(team).ferries += 1
		_stat(team).ferry_men += n
		_say(team, "%s FERRY put %s down %d m from (%d,%d)%s%s" % [String(t.kind), String(sq.name), roundi(gap), 
			roundi(dest.x), roundi(dest.z), " (stuck)" if stuck else "", ", IN OUR OWN GROUND" if own else ""])
		if own:
			_guard(team, t, "a ferry put its men down in our own ground short of where they were going")
		_ferry_end(team, t, now, "")
		return
	_go(hv, dest)


func _ferry_end(team: int, t: Dictionary, now: float, why: String) -> void :
	var sq = t.ferry
	if sq != null and is_instance_valid(sq):
		sq.ride_on = false
		_sqs.erase(sq.get_instance_id())
	var hv: Vehicle = t.v
	if hv != null and is_instance_valid(hv) and hv.bay != null:
		if hv.bay.aboard() > 0:
			hv.bay.unload(hv.global_position + hv.global_transform.basis.z * 6.0)
		hv.bay.release_claims()
	t.ferry = null
	t.st = St.BACK
	t.since = now
	t["empty_t"] = now
	if why != "":
		_say(team, "%s FERRY ends: %s" % [String(t.kind), why])









func support_spot(team: int, i: int) -> Vector3:
	var base: = _rally(team, 0)
	var enemy: = _enemy_centre(team)
	var away: = Vector3(base.x - enemy.x, 0.0, base.z - enemy.z) if enemy != Vector3.INF else Vector3.FORWARD
	away = away.normalized() if away.length_squared() > 1.0 else Vector3.FORWARD
	var perp: = Vector3( - away.z, 0.0, away.x)



	var at: Vector3 = base + away * 45.0 + perp * (30.0 + float(i) * 12.0)
	var map = cmd.game.map
	if map != null and (map.is_vehicle_blocked(at) or map.is_solid_world(at)):
		at = map.nearest_free_vehicle(at)
	return Vector3(at.x, 0.0, at.z)





func support_safe(team: int, at: Vector3, r: float) -> bool:
	if _near_enemy(team, at, r):
		return false
	var pic = cmd._pic(team)
	if pic == null:
		return true
	if float(pic.threat_at(at, r)) >= 1.0:
		return false
	for h: Dictionary in pic.hull_list():
		var hv = h.get("v")
		if hv == null or not is_instance_valid(hv) or (hv as Vehicle).dead:
			continue
		var hp: Vector3 = h.at
		if Vector2(hp.x - at.x, hp.z - at.z).length() < r * 1.5:
			return false
	return true



func _rally(team: int, i: int, more: = 0.0) -> Vector3:
	var net = cmd.net
	var enemy: = _enemy_centre(team)
	var best = null
	var best_d: = INF
	if net != null:
		for f in net.fobs:
			if not is_instance_valid(f) or int(f.team) != team or not bool(f.built):
				continue
			var d: float = (f.global_position as Vector3).distance_to(enemy) if enemy != Vector3.INF else 0.0
			if d < best_d:
				best_d = d
				best = f
	var base: Vector3 = (best.global_position if best != null else cmd._team_centre(team))
	var away: = Vector3(base.x - enemy.x, 0.0, base.z - enemy.z) if enemy != Vector3.INF else Vector3.FORWARD
	away = away.normalized() if away.length_squared() > 1.0 else Vector3.FORWARD
	var perp: = Vector3( - away.z, 0.0, away.x)
	var off: = float((i + 1) / 2) * RALLY_GAP * (1.0 if i % 2 == 1 else -1.0)
	var at: Vector3 = base + away * (RALLY_BACK + more) + perp * off
	var map = cmd.game.map
	if map != null and (map.is_vehicle_blocked(at) or map.is_solid_world(at)):
		at = map.nearest_free_vehicle(at)
	return Vector3(at.x, 0.0, at.z)



func _team_rally(team: int, t: Dictionary, i: int) -> Vector3:
	if not safe_rally_on:
		return _rally(team, i)
	var now: = _now()
	var step: int = int(t.get("rstep", 0))
	var at: = _rally(team, i, float(step) * RALLY_STEP)
	while step < RALLY_STEPS and not support_safe(team, at, RALLY_SAFE):
		step += 1
		at = _rally(team, i, float(step) * RALLY_STEP)
		t["rstep_t"] = now
	if step > 0 and now - float(t.get("rstep_t", - INF)) > RALLY_CALM:
		var nearer: = _rally(team, i, float(step - 1) * RALLY_STEP)
		if support_safe(team, nearer, RALLY_SAFE * 1.3):
			step -= 1
			at = nearer
			t["rstep_t"] = now
	if step != int(t.get("rstep", 0)):
		_say(team, "%s's rally %s, %d m behind its base" % [String(t.kind), "back" if step > int(t.get("rstep", 0)) else "forward", 
			roundi(RALLY_BACK + float(step) * RALLY_STEP)])
	t["rstep"] = step
	return at



func _smoke_can(team: int, at: Vector3) -> bool:
	for mt in _pairs(team):
		if mt.rounds >= MortarSmoke.rounds_for(20.0) and MortarTeam._flat_dist(mt.gun_position(), at) < 520.0:
			return true
	return false



func _enemy_centre(team: int) -> Vector3:
	var pic = cmd._pic(team)
	var sum: = Vector3.ZERO
	var n: = 0
	if pic != null:
		for id in pic.bases:
			var k: Dictionary = pic.bases[id]
			sum += k.at as Vector3
			n += 1
	if n == 0 and cmd.net != null:
		for f in cmd.net.fobs:
			if is_instance_valid(f) and int(f.team) != team and int(f.team) >= 0:
				sum += f.global_position
				n += 1
	return sum / float(n) if n > 0 else Vector3.INF


func _own_ground(team: int, at: Vector3) -> bool:
	var net = cmd.net
	if net == null:
		return false
	for f in net.fobs:
		if is_instance_valid(f) and int(f.team) == team and Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length() < 55.0:
			return true
	return false


func _near_enemy(team: int, at: Vector3, r: float) -> bool:
	var net = cmd.net
	if net == null:
		return false
	if net.points != null:
		for pt in net.points.points:
			if int(pt.holder) >= 0 and int(pt.holder) != team and Vector2(pt.at.x - at.x, pt.at.z - at.z).length() < r:
				return true
	for f in net.fobs:
		if is_instance_valid(f) and int(f.team) != team and int(f.team) >= 0\
		and Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length() < r:
			return true
	for f in net.facilities:
		if is_instance_valid(f) and int(f.team) != team and int(f.team) >= 0\
		and Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length() < r:
			return true
	return false






func _go(hv: Vehicle, at: Vector3) -> void :
	if hv.pit != null:
		hv.leave_pit(at)
	elif hv.dest == Vector3.INF or (hv.dest as Vector3).distance_to(at) > 4.0:
		if hv.global_position.distance_to(at) > 3.0:
			hv.order_to(at)
	cmd.armour.note_order(hv)


func _hold(hv: Vehicle) -> void :
	if hv.has_orders() and hv.dest != Vector3.INF and hv.global_position.distance_to(hv.dest) > 6.0\
	and hv.bay != null and hv.bay.aboard() < _seats(hv):
		hv.stop()
	cmd.armour.note_order(hv)








func next_buy(team: int, p: CommanderPersonality) -> Dictionary:
	if not on or cmd == null:
		return {}
	var f = cmd.war.force if cmd.war != null else null
	if f == null:
		return {}





	if not (_teams.get(team, []) as Array).is_empty() and cmd._class_count(team, SoldierClass.Kind.MORTAR) == 0\
	and cmd._queued_class(team, SoldierClass.Kind.MORTAR) == 0:
		var mu: int = SquadCards.unit_for(cmd.game, Facility.Kind.BARRACKS, SoldierClass.Kind.MORTAR)
		if cmd._can_produce(team, Facility.Kind.BARRACKS, mu)\
		and (cmd.war == null or cmd.war._men_ok(team, Facility.Kind.BARRACKS, mu))\
		and (cmd.net == null or cmd.net.has_force_room(team, 1.0)):
			_stat(team).mortar_buys += 1
			if _now() - float(_said.get("mbuy_%d" % team, - INF)) > 60.0:
				_said["mbuy_%d" % team] = _now()
				_say(team, "the screens' mortar section asked for: no mortar man of his standing")
			return {"trainer": Facility.Kind.BARRACKS, "unit": mu, "weight": 1.0}
	if f._queued(team, Facility.Kind.BARRACKS) > 0:
		return {}


	var gap: = 0
	for t: Dictionary in _teams.get(team, []):

		if int(t.st) != St.FILL or bool(t.get("deck", false)):
			continue
		if t.v == null or not is_instance_valid(t.v) or _hurt(t.v):
			continue
		gap = maxi(gap, _seats(t.v) - _dealt(t))
	if gap < BUY_SEATS:
		return {}

	var units: Array = []
	if SquadCards.rts_on(cmd.game):
		for card in [0, 1, 2, 9]:
			units.append(SquadCards.unit_of(card))
	else:
		units.append(SquadCards.unit_for(cmd.game, Facility.Kind.BARRACKS, SoldierClass.Kind.RIFLEMAN))
	for unit: int in units:
		if maxi(SquadCards.men_of_unit(unit), 1) > gap or not cmd._can_produce(team, Facility.Kind.BARRACKS, unit):
			continue

		if cmd.war != null and not cmd.war._men_ok(team, Facility.Kind.BARRACKS, unit):
			return {}
		if cmd.net != null and not cmd.net.has_force_room(team, 1.0):
			return {}
		_stat(team).rider_buys += 1
		return {"trainer": Facility.Kind.BARRACKS, "unit": unit, "weight": 1.0}
	return {}



func full_up(team: int) -> bool:
	return on and seat_cap_on and seats_wanted(team) >= SEATS_FULL




func carries(kind: int) -> bool:
	if kind < 0 or kind >= Vehicle.ROLE.size():
		return false
	return Vehicle.ROLE[kind] == Vehicle.Kind.APC or MrapHull.SEATS.has(kind)



func seats_wanted(team: int) -> int:
	var want: = 0
	for t: Dictionary in _teams.get(team, []):
		if t.v == null or not is_instance_valid(t.v) or bool(t.get("deck", false)) or _hurt(t.v):
			continue
		if int(t.st) == St.FILL:
			var g: = _seats(t.v) - _dealt(t)
			if g >= BUY_SEATS:
				want += g
	return want






func _why(list: Array, why: String) -> void :
	for t: Dictionary in list:
		t.why = why


func _guard(team: int, t: Dictionary, what: String) -> void :
	_stat(team).guards += 1
	PlayLog.note("MOUNTED", "%s GUARD %s: %s" % [PlayLog.side(team), String(t.kind), what])
	if loud:
		print("[mounted] %s GUARD %s: %s" % [PlayLog.side(team), String(t.kind), what])


func _say(team: int, s: String) -> void :
	PlayLog.note("MOUNTED", "%s %s" % [PlayLog.side(team), s])
	if loud:
		print("[mounted] %s %s" % [PlayLog.side(team), s])



func _tell(team: int, now: float) -> void :
	var k: = "tell_%d" % team
	if now - float(_said.get(k, - INF)) < (3.0 if loud else 60.0):
		return
	_said[k] = now
	var words: = PackedStringArray()
	for t: Dictionary in _teams.get(team, []):
		var hv: Vehicle = t.v
		if hv == null or not is_instance_valid(hv):
			continue
		var note: = ""
		if String(t.why) != "" and int(t.st) == St.READY:
			note = " (%s)" % String(t.why)
		elif int(t.st) == St.FILL and _dealt(t) < _seats(hv) and not (t.get("no", {}) as Dictionary).is_empty():
			var nw: = PackedStringArray()
			for why in (t.no as Dictionary):
				nw.append("%d %s" % [int(t.no[why]), String(why)])
			note = " (sections passed over: %s)" % ", ".join(nw)
		words.append("%s %s %d/%d%s" % [String(t.kind), ST_NAME[int(t.st)], hv.bay.aboard(), _seats(hv), note])
	if words.is_empty():
		return
	PlayLog.note("MOUNTED", "%s teams: %s" % [PlayLog.side(team), ", ".join(words)])
	if loud:
		print("[mounted] %s teams: %s" % [PlayLog.side(team), ", ".join(words)])



func summary(team: int) -> String:
	if not on:
		return ""
	var s: = _stat(team)
	var n: = {}
	for t: Dictionary in _teams.get(team, []):
		var w: String = ST_NAME[int(t.st)]
		n[w] = int(n.get(w, 0)) + 1
	var sw: = PackedStringArray()
	for w: String in n:
		sw.append("%s %d" % [w, int(n[w])])
	return "mounted[%s | assaults %d (%d/%d aboard) doors %d at %d short %d | out %d | smoke %d none %d | ferry %d | guards %d | rider asks %d | screen mortars %d]" % [
		" ".join(sw), int(s.assaults), int(s.aboard_at_go), int(s.seats_at_go), int(s.doors), int(s.doors_at), 
		int(s.doors_short), int(s.men_out), int(s.smokes), int(s.smoke_none), int(s.ferries), int(s.guards), 
		int(s.rider_buys), int(s.get("mortar_buys", 0))]
