class_name ExpV2
extends RefCounted































static var off: bool = UserArgs.args.has("--nov2kit")
const EXP: = preload("res://scripts/logistics/exp_general.gd")


static func _has(team: int, what: String) -> bool:
	return not off and EXP.has(team, what)



static func grad_bases(team: int) -> int:
	return 1 if _has(team, "fires_one_base") else 2



static func tos_bases(team: int, min_bases: int) -> int:
	return 1 if _has(team, "fires_one_base") else min_bases







const TOS_EARLIEST: = 420.0
const TOS_LATEST: = 1080.0


const TOS_LATEST_PUSH: = 720.0
static func tos_time_ok(cmd: Object, team: int) -> bool:
	if not _has(team, "fires_one_base") or cmd == null:
		return true
	var game: Object = cmd.get("game")
	_match(game)
	if not _tos_at.has(team):
		var r: = RandomNumberGenerator.new()
		var ms: int = int(game.cfg.map_seed) if game != null and game.get("cfg") != null else 0
		r.seed = ms * 977 + team * 31 + 11
		var latest: float = TOS_LATEST_PUSH if _has(team, "armour_push") else TOS_LATEST
		_tos_at[team] = r.randf_range(TOS_EARLIEST, latest)
		var at: int = int(_tos_at[team])
		print("[v2] side %d's TOS not before %d:%02d" % [team, at / 60, at % 60])
	var eco: Object = cmd.get("economy")
	var t: float = float(eco.call("match_t", team)) if eco != null else 0.0
	return t >= float(_tos_at[team])








const HOLD_FOR_TOS: = -2
static func fires_role(cmd: Object, team: int, p: Object) -> int:
	if not _has(team, "fires_first") or cmd == null or p == null:
		return -1


	var gk: int = int(cmd.call("battery_unit", team))
	var grads: int = _grads(cmd, team, gk) if gk >= 0 else 0
	var grad_ok: bool = gk >= 0 and int(cmd.call("_bases", team)) >= grad_bases(team)\
	and bool(cmd.call("_can_produce", team, Facility.Kind.FACTORY, gk))\
	and bool(cmd.call("_unit_allowed", team, Facility.Kind.FACTORY, gk))
	if grad_ok and grads == 0 and int(p.get("wants_grads")) > 0:
		return gk
	if RtsTos.want(cmd, team) > RtsTos.have(cmd, team)\
	and bool(cmd.call("_can_produce", team, Facility.Kind.FACTORY, Vehicle.Kind.TOS))\
	and bool(cmd.call("_unit_allowed", team, Facility.Kind.FACTORY, Vehicle.Kind.TOS)):
		return HOLD_FOR_TOS
	if grad_ok and int(p.get("wants_grads")) > grads:
		return gk
	return -1



static func _grads(cmd: Object, team: int, gk: int) -> int:
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == gk:
			n += 1
	for fac: Facility in cmd.net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			n += fac.queue.count(gk)
	return n



const STORM_THROUGH_MAX: = 240.0



static func _their_base(team: int, goal: Dictionary):
	var r = goal.get("ref")
	if r == null or not is_instance_valid(r) or not (r is Fob) or int(r.team) == team:
		return null
	return r




static func storm_until(team: int, e: Dictionary, now: float) -> float:
	var until: = float(e.get("until", 0.0))
	if not _has(team, "storm_through") or _their_base(team, e.get("goal", {})) == null:
		return until
	if not e.has("doors_t"):
		e["doors_t"] = until - 45.0
	return maxf(until, minf(now + 6.0, float(e.doors_t) + STORM_THROUGH_MAX))




static func storm_cell(team: int, goal: Dictionary, cell: Vector3) -> Vector3:
	if not _has(team, "storm_through"):
		return cell
	var b = _their_base(team, goal)
	return (b as Node3D).global_position if b != null else cell



static func no_tank_yet(cmd: Object, team: int) -> bool:
	return _has(team, "cheap_first") and cmd != null and int(cmd.call("_bases", team)) <= 1





const BARRAGE_DEF: = 3.0

const BARRAGE_MAX: = 60.0

const BARRAGE_LAND: = 18.0

const WORKS_R: = 60.0
const POINTS: = 3

const FORGET: = 240.0

const GRAD_SAFE: = 46.0


static var _req: = {}

static var _tos_at: = {}
static var _game_id: = 0

static var stats: = {}


static func _stat(team: int, k: String) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + 1
	stats[team] = st




static func _sim(game: Object) -> float:
	if game != null and game.get("sim_time") != null:
		return float(game.sim_time)
	return float(Engine.get_physics_frames()) / float(Engine.physics_ticks_per_second)


static func _match(game: Object) -> void :
	var gid: int = game.get_instance_id() if game != null else 0
	if gid != _game_id:
		_game_id = gid
		for t in _req:
			for k in (_req[t] as Dictionary):
				_free_guns((_req[t] as Dictionary)[k])
		_req.clear()
		stats.clear()
		_tos_at.clear()



static func barrage_holds(cmd: Object, team: int, g: Dictionary, _now: float) -> bool:
	if not _has(team, "barrage_first") or cmd == null:
		return false
	_match(cmd.get("game"))
	var now: = _sim(cmd.get("game"))
	var tgt: Dictionary = g.get("target", {})
	if tgt.is_empty() or not tgt.has("at") or float(tgt.get("d", 0.0)) < BARRAGE_DEF:
		return false
	var by: Dictionary = _req.get(team, {})
	var key: = int(g.get("id", 0))
	var r: Dictionary = by.get(key, {})
	if r.is_empty():
		var at: Vector3 = tgt.at
		if not _any_battery(cmd.get("game"), team, at):
			return false
		r = {"at": at, "pts": [], "t0": now, "fired": {}, "last": -1.0, "done": false, "held": []}
		by[key] = r
		_req[team] = by
		_hold_guns(cmd.get("game"), team, r)
		_stat(team, "asked")
		print("[barrage] F%d holds at its line: its guns on (%d,%d), defence %.0f" % [key, roundi(at.x), roundi(at.z), 
			float(tgt.get("d", 0.0))])
		return true
	if bool(r.done):
		return false
	var fired: Dictionary = r.fired
	var waited: = now - float(r.t0)
	if waited > BARRAGE_MAX:
		return _go(r, key, team, "%d gun(s) fired in %.0f s, the rest not ready" % [fired.size(), waited])
	if not fired.is_empty() and now - float(r.last) >= BARRAGE_LAND\
	and not _ready_unfired(cmd.get("game"), team, r):
		return _go(r, key, team, "%d gun(s) fired, the last %.0f s ago" % [fired.size(), now - float(r.last)])
	if fired.is_empty() and not _any_battery(cmd.get("game"), team, r.at):
		return _go(r, key, team, "nothing of ours reaches it now")
	return true


static func _go(r: Dictionary, key: int, team: int, why: String) -> bool:
	r.done = true
	_free_guns(r)
	_stat(team, "went")
	print("[barrage] F%d goes in: %s" % [key, why])
	return false






static func _hold_guns(game: Object, team: int, r: Dictionary) -> void :
	if game == null:
		return
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player or v.launcher == null\
		or not v.is_battery() or v.launcher is ScudLauncher or v.launcher is TosLauncher:
			continue
		if not _reaches(v, r.at):
			continue
		(r.held as Array).append([weakref(v.launcher), bool(v.launcher.called_only)])
		v.launcher.called_only = true


static func _free_guns(r: Dictionary) -> void :
	for e in r.get("held", []):
		var l = (e[0] as WeakRef).get_ref()
		if l != null and is_instance_valid(l):
			l.called_only = bool(e[1])
	r.held = []





const STRIKE_K: = 0.5
static func strike_k(team: int, k: float) -> float:
	return STRIKE_K if _has(team, "strike_smaller") else k



static func barrage_fire(fires: Object, v: Vehicle, team: int, _now: float) -> bool:
	if off or fires == null or v == null or v.launcher == null:
		return false
	_match(fires.get("game"))
	var now: = _sim(fires.get("game"))
	var by: Dictionary = _req.get(team, {})
	if by.is_empty():
		return false
	var vid: int = v.get_instance_id()
	for key in by.keys():
		var r: Dictionary = by[key]
		if now - float(r.t0) > FORGET:
			_free_guns(r)
			by.erase(key)
			continue
		if bool(r.done) or (r.fired as Dictionary).has(vid):
			continue
		if _fire_one(fires, v, team, r, now):
			(r.fired as Dictionary)[vid] = now
			r.last = now
			_stat(team, "fired")
			print("[barrage] F%d: %s fired on (%d,%d)" % [int(key), String(Vehicle.KIND_NAME[v.kind]) if v.kind >= 0\
			and v.kind < Vehicle.KIND_NAME.size() else "battery", roundi((r.at as Vector3).x), roundi((r.at as Vector3).z)])
			return true
	return false




static func _points(fires: Object, team: int, r: Dictionary) -> Array:
	if not (r.pts as Array).is_empty():
		return r.pts
	var at: Vector3 = r.at
	var pts: Array = []
	var bk: Vector3 = fires._bunker_near(team, at)
	pts.append(bk if bk != Vector3.INF else at)
	var pic = (fires.get("pictures") as Dictionary).get(team) if fires.get("pictures") != null else null
	if pic != null and pic.get("works") != null:
		var near: Array = []
		for id in pic.works:
			var w: Dictionary = pic.works[id]
			if int(w.get("team", team)) == team or not w.has("at"):
				continue
			var d: float = (w.at as Vector3).distance_to(at)
			if d <= WORKS_R:
				near.append([d, w.at])
		near.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
		for e in near:
			if pts.size() >= POINTS:
				break
			var p: Vector3 = e[1]
			var apart: = true
			for q: Vector3 in pts:
				if q.distance_to(p) < 18.0:
					apart = false
			if apart:
				pts.append(p)
	r.pts = pts
	return pts


static func _fire_one(fires: Object, v: Vehicle, team: int, r: Dictionary, now: float) -> bool:
	var pts: = _points(fires, team, r)
	if pts.is_empty():
		return false
	if v.launcher is TosLauncher:
		var l: = v.launcher as TosLauncher
		if not l.ready() or l.rounds <= l.reserve_rounds:
			return false
		var aim: Array = []
		for t: Vector3 in pts:
			for p: Vector3 in TosLauncher.around(t, RtsTos.PER_TARGET):
				if RtsTos._clear(p, l, fires, team):
					aim.append(p)
		return not aim.is_empty() and l.fire_plan(aim)
	if v.launcher is ScudLauncher:
		return false

	if not v.launcher.ready():
		return false
	for p: Vector3 in pts:
		if v.launcher.refusal(p) != "":
			continue
		if float(fires._nearest_friendly_distance(team, p)) < GRAD_SAFE:
			continue
		HowitzerFuze.general(v.launcher, p, false)
		if v.launcher.fire_mission(p, GradLauncher.SHEAF_MIN * 1.5):
			return true
		HowitzerFuze.drop(v.launcher)
	return false



static func _any_battery(game: Object, team: int, at: Vector3) -> bool:
	if game == null:
		return false
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player or v.launcher == null\
		or not v.is_battery() or v.launcher is ScudLauncher:
			continue
		if _reaches(v, at):
			return true
	return false



static func _ready_unfired(game: Object, team: int, r: Dictionary) -> bool:
	if game == null:
		return false
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player or v.launcher == null\
		or not v.is_battery() or v.launcher is ScudLauncher:
			continue
		if (r.fired as Dictionary).has(v.get_instance_id()) or not v.launcher.ready():
			continue
		if _reaches(v, r.at):
			return true
	return false




const LASTING: = ["OUT OF RANGE", "TOO CLOSE", "OFF ITS ARC", "GONE", "NO CREW"]
static func _reaches(v: Vehicle, at: Vector3) -> bool:
	return not LASTING.has(String(v.launcher.refusal(at)))



static func summary(team: int) -> String:
	var st: Dictionary = stats.get(team, {})
	return "barrage=%d/%d/%d" % [int(st.get("asked", 0)), int(st.get("fired", 0)), int(st.get("went", 0))]
