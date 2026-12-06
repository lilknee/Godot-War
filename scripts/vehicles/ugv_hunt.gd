class_name UgvHunt
extends RefCounted



















static var enabled: bool = not UserArgs.args.has("--nougvhunt")

const LOOK: = 1.2
const HUNT_R: = 190.0
const TRAIL: = 22.0
const MIN_VALUE: = 4.0
const KNOT_R: = 12.0
const MAN_V: = 1.4

const KNOT_SEEDS: = 12


const HULL_V: = {Vehicle.Kind.TANK: 10.0, Vehicle.Kind.APC: 7.0, Vehicle.Kind.GRAD: 8.0, Vehicle.Kind.ARTILLERY: 8.0, 
	Vehicle.Kind.TECHNICAL: 5.0, Vehicle.Kind.SAM: 6.0, Vehicle.Kind.BRIDGE: 5.0, Vehicle.Kind.AMMO: 4.0, 
	Vehicle.Kind.TRUCK: 3.0, Vehicle.Kind.RADAR: 6.0, Vehicle.Kind.EXCAVATOR: 3.0, Vehicle.Kind.BM13: 8.0}

const HULL_PAD: = 3.0
const KNOT_HIT: = 7.0
const HOLD_MAX: = 8.0
const GIVE_UP: = 14.0

const SKIP_S: = 30.0
const SAFE_MARGIN: = 6.0

var v: Vehicle = null
var _look_t: = 0.0

var _target: Node3D = null
var _knot: = false
var _aim: = Vector3.INF
var _sent: = Vector3.INF
var _best_d: = INF
var _stall: = 0.0
var _hold: = 0.0
var _skip: = {}


static var stats: = {}


static func _stat(team: int, k: String, n: = 1) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + n
	stats[team] = st


func _init(hull: Vehicle) -> void :
	v = hull
	_look_t = randf() * LOOK



static func drives(hull: Vehicle) -> bool:
	if not enabled or hull == null or hull.dead or hull.net_puppet or hull.game == null:
		return false
	var g = hull.game
	return g.has_method("human_team") and not bool(g.human_team(hull.team))



func tick(delta: float) -> void :
	if _target != null:
		_track(delta)
		if v.dead:
			return
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = LOOK
	_look()




func _look() -> void :
	var g = v.game
	_stat(v.team, "looks")
	var now: = SimClock.ms() * 0.001
	for id in _skip.keys():
		if float(_skip[id]) < now:
			_skip.erase(id)
	var here: = v.global_position
	var best: Node3D = null
	var best_knot: = false
	var best_at: = Vector3.INF

	var cands: Array = []
	for o in g.vehicles:
		if not is_instance_valid(o) or o.dead or o.team == v.team or o.heli != null:
			continue
		var role: int = Vehicle.ROLE[o.kind]
		if not HULL_V.has(role):
			continue
		var d: float = here.distance_to(o.global_position)
		if d > HUNT_R:
			continue
		var val: float = float(HULL_V[role]) + MAN_V * _men_round(o.global_position, Vehicle.UGV_HULL.LETHAL, v.team)
		cands.append([val / (1.0 + d / 80.0), o, val, false, o.global_position])



	var men: Array = []
	var hr2: = HUNT_R * HUNT_R
	for s in g.soldiers:
		if not _live_enemy(s):
			continue
		var d2: float = s.global_position.distance_squared_to(here)
		if d2 > hr2:
			continue
		men.append([d2, s])
	men.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	for i in mini(men.size(), KNOT_SEEDS):
		var s: Soldier = men[i][1]
		var c: = Vector3.ZERO
		var n: = 0
		for o in g.near(s.global_position, KNOT_R):
			if _live_enemy(o) and o.global_position.distance_to(s.global_position) <= KNOT_R:
				c += o.global_position
				n += 1
		if n <= 0:
			continue
		c /= float(n)
		var val: = MAN_V * float(n)
		var d: = here.distance_to(c)
		cands.append([val / (1.0 + d / 80.0), s, val, true, c])
	cands.sort_custom( func(a, b): return float(a[0]) > float(b[0]))
	for cd in cands:
		if float(cd[2]) < MIN_VALUE:
			continue
		var o: Node3D = cd[1]
		if _skip.has(o.get_instance_id()):
			continue
		if not _seen(cd[4], not bool(cd[3])):
			continue
		best = o
		best_knot = bool(cd[3])
		best_at = cd[4]
		break
	if best == null:
		_target = null
		_lurk()
		return
	if best != _target:
		_stat(v.team, "goes")
		_best_d = INF
		_stall = 0.0
		_hold = 0.0
		_sent = Vector3.INF
	_target = best
	_knot = best_knot
	_aim = best_at



func _live_enemy(s) -> bool:
	return s is Soldier and not s.dead and s.team != v.team and s.team >= 0 and not s.downed\
	and not s.surrendered and not s.stowed() and not s.below



func _men_round(at: Vector3, r: float, ours: int) -> float:
	var n: = 0
	for s in v.game.near(at, r):
		if s is Soldier and not s.dead and s.team != ours and s.team >= 0 and not s.surrendered\
		and s.global_position.distance_to(at) <= r:
			n += 1
	return float(n)




func _seen(at: Vector3, hull: bool) -> bool:
	var g = v.game
	for s in g.soldiers:
		if s.team != v.team or s.dead or s.downed or s.surrendered or s.stowed():
			continue
		var rr: float = float(s.cls.sight_range)
		if hull:
			rr = minf(rr + 10.0, FogOfWar.HULL_SIGHT)
		if s.global_position.distance_squared_to(at) <= rr * rr:
			return true
	for o in g.vehicles:
		if not is_instance_valid(o) or o.team != v.team or o.dead:
			continue
		if o.global_position.distance_squared_to(at) <= FogOfWar.HULL_SIGHT * FogOfWar.HULL_SIGHT:
			return true
	return false



func _lurk() -> void :
	var g = v.game
	var here: = v.global_position
	var best: Squad = null
	var best_d: = INF
	for sq in g.squads:
		if not is_instance_valid(sq) or sq.team != v.team:
			continue
		var live: Array = sq.alive()
		if live.is_empty():
			continue
		var d: = here.distance_to(sq.centre())
		if d < best_d:
			best_d = d
			best = sq
	if best == null:
		return
	var c: = best.centre()
	var back: = here - c
	back.y = 0.0
	if back.length() < 0.5:
		return
	var at: = c + back.normalized() * TRAIL
	if best_d <= TRAIL + 10.0:
		return
	if _sent == Vector3.INF or _sent.distance_to(at) > 10.0:
		_sent = at
		v.order_to(at)
		_stat(v.team, "lurks")




func _track(delta: float) -> void :
	if not is_instance_valid(_target) or bool(_target.get("dead"))\
	or (_target is Soldier and not _live_enemy(_target)):
		_target = null
		_look_t = 0.0
		return
	var at: Vector3 = _aim if _knot else _target.global_position
	if not _knot:
		_aim = at
	var here: = v.global_position
	var d: = Vector2(at.x - here.x, at.z - here.z).length()
	var close: = KNOT_HIT if _knot else (float(Vehicle.HULL[(_target as Vehicle).kind].z) * 0.5 + HULL_PAD)
	if d <= close:
		if Vehicle.UGV_HULL.spares_friends(v, v.game.near(here, Vehicle.UGV_HULL.LETHAL + SAFE_MARGIN), SAFE_MARGIN):
			_stat(v.team, "blown")
			Vehicle.UGV_HULL.detonate(v)
			return

		if _hold == 0.0:
			_stat(v.team, "holds")
			v.stop()
		_hold += delta
		if _hold > HOLD_MAX:
			_give_up()
		return
	_hold = 0.0
	if d < _best_d - 1.0:
		_best_d = d
		_stall = 0.0
	else:
		_stall += delta
		if _stall > GIVE_UP:
			_give_up()
			return
	if _sent == Vector3.INF or _sent.distance_to(at) > 5.0:
		_sent = at
		v.order_to(at)


func _give_up() -> void :
	if is_instance_valid(_target):
		_skip[_target.get_instance_id()] = SimClock.ms() * 0.001 + SKIP_S
	_target = null
	_sent = Vector3.INF
	_look_t = 0.0
