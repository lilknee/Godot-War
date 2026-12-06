extends Node









































static var enabled: = not UserArgs.args.has("--noutilityjobs")

const GEN_STRATEGY: = preload("res://scripts/logistics/general_strategy.gd")







static var _held: Array = []


static func warm(game: Node) -> void :
	if not _held.is_empty() or UserArgs.args.has("--nohullwarm"):
		return
	var t0: = Time.get_ticks_usec()
	for p: String in _warm_paths():
		if ResourceLoader.exists(p):
			var r: = load(p)
			if r != null:
				_held.append(r)
	if game.get("_log"):
		print("[utility] the utility vehicles' models made ready (%d) in %.0f ms" % [_held.size(), 
			float(Time.get_ticks_usec() - t0) / 1000.0])





static func warm_side_by_side(game: Node) -> void :
	if not _held.is_empty() or UserArgs.args.has("--nohullwarm"):
		return
	var t0: = Time.get_ticks_usec()
	_held.append_array( await LoadSlices.load_side_by_side(_warm_paths()))
	if game.get("_log"):
		print("[utility] the utility vehicles' models made ready (%d) in %.0f ms, side by side" % [_held.size(), 
			float(Time.get_ticks_usec() - t0) / 1000.0])



static func _warm_paths() -> PackedStringArray:
	var paths: = {}
	for team in 2:
		var k: = Faction.utility_kind(Game.faction_of(team))
		paths[Vehicle.MTLB_SCENE if k == Vehicle.Kind.MTLB else Vehicle.APC_SCENE] = true

		var f: = Game.faction_of(team)
		if Faction.fields(f, Vehicle.Kind.KOZAK):
			paths[Vehicle.KOZAK_SCENE] = true
		if Faction.fields(f, Vehicle.Kind.MAXXPRO):
			paths[Vehicle.MAXXPRO_SCENE] = true

		if Faction.fields(f, Vehicle.Kind.STRYKER):
			paths[Vehicle.BTR_SCENE if Faction.apc_kind(f) == Vehicle.Kind.BTR else Vehicle.STRYKER_SCENE] = true
		if Faction.fields(f, Vehicle.Kind.BMP):
			paths[Vehicle.BMP_SCENE] = true
	return PackedStringArray(paths.keys())


const SCAN_EVERY: = 1.0
const REACH: = 120.0


static var reach: float = REACH

const NEAR_LOAD: = 28.0

const STAND_OFF: = 6.5

const BEARER_R: = 34.0
const ENEMY_NEAR: = 14.0







const ENEMY_CARE: = 45.0
static var care_on: bool = not UserArgs.args.has("--oldutilitycare")

const WOUNDED_MAX: = 4
const PRISONERS_MAX: = 6


const RIDE_WORTH: = 35.0

const RUN_OUT: = 3.2
const DRAG: = 0.85


const GIVE_UP: = 60.0
const COOL: = 45.0

const DELIVER_NEAR: = 11.0

const STATION_BACK: = 55.0
const STATION_EVERY: = 20.0

enum Job{IDLE, CASUALTY, PRISONERS, DELIVER, STATION}
const JOB_NAME: = ["IDLE", "CASUALTY", "PRISONERS", "DELIVER", "STATION"]
enum Bear{NONE, GO, GRIP, DRAG, UP, OUT}

var veh: Vehicle = null
var game: Node = null
var job: = Job.IDLE
var job_t: = 0.0

var wounded: Array[Soldier] = []
var prisoners: Array = []

var target: Soldier = null
var bearer: SoldierBrain = null
var bear: = Bear.NONE
var bear_t: = 0.0

var coming: Array = []




var prisoners_only: = false
const STANDBY_T: = 8.0
const QUIET_R: = 80.0
var _still_t: = 0.0
var _post: = Vector3.INF

var _ordered: = Vector3.INF
var _pick_at: = Vector3.INF
var _scan_t: = 0.0
var _station_t: = 0.0
var _cool: = {}
var _routes: = {}
var _no_bearer_t: = 0.0

var fetched: = 0
var admitted: = 0
var revived: = 0
var carried: = 0
var gave_up: = 0


func setup(v: Vehicle, g: Node) -> void :
	veh = v
	game = g
	name = "Utility"




func tick(delta: float) -> void :
	if veh == null or veh.dead or veh.net_puppet or not enabled:
		return
	job_t += delta
	_hold_aboard()
	if job != Job.IDLE and job != Job.STATION and _overridden():
		_drop_job("a person's order")
		return
	match job:
		Job.IDLE:
			_scan(delta)
		Job.STATION:
			if _overridden():
				job = Job.IDLE
			_scan(delta)
		Job.CASUALTY:
			_tick_casualty(delta)
		Job.PRISONERS:
			_tick_prisoners(delta)
		Job.DELIVER:
			_tick_deliver(delta)




func _overridden() -> bool:
	if not veh.has_orders():
		return false
	return _ordered == Vector3.INF or veh.dest.distance_to(_ordered) > 3.0



func _free() -> bool:
	if veh.has_orders() and _overridden():
		return false

	if veh.pit != null:
		return false
	if veh.bay == null or not veh.bay.inside.is_empty() or not veh.bay.on_top.is_empty()\
	or veh.bay.has_claims():
		return false
	if veh.tracks_dead or veh.factory_departing():
		return false
	for sq in game.squads:
		if is_instance_valid(sq) and sq.team == veh.team and (sq.hulls as Array).has(veh):
			return false
	return true


func _order(to: Vector3) -> void :
	_ordered = to
	veh.order_to(to)


func _now() -> float:
	return float(SimClock.ms()) * 0.001




func _scan(delta: float) -> void :

	if prisoners_only:
		_still_t = _still_t + delta if absf(veh._speed) < 0.3 and not veh.has_orders() else 0.0
	_scan_t -= delta
	if _scan_t > 0.0:
		return
	_scan_t = SCAN_EVERY
	if prisoners_only:
		_scan_held()
		return
	if not _free():
		return
	if wounded.size() < WOUNDED_MAX:
		var c: = _pick_casualty(veh.global_position, reach)
		if c != null:
			_begin_casualty(c)
			return
	if prisoners.size() < PRISONERS_MAX:
		var caps: = _pick_captives()
		if not caps.is_empty():
			_begin_prisoners(caps)
			return
	if not wounded.is_empty() or not prisoners.is_empty():
		_begin_deliver()
		return
	if not veh.player:
		_station_t -= SCAN_EVERY
		if _station_t <= 0.0:
			_station_t = STATION_EVERY
			_station()




func _scan_held() -> void :
	if not prisoners.is_empty():
		if _free_for_prisoners():
			_post = veh.global_position
			_begin_deliver()
		return
	if _post == Vector3.INF or job != Job.IDLE:
		return
	var back: = _post
	_post = Vector3.INF
	if veh.global_position.distance_to(back) > 8.0 and not veh.has_orders():
		job = Job.STATION
		_order(_open_near(back))





func _free_for_prisoners() -> bool:
	if veh.has_orders() and _overridden():
		return false
	if veh.bay == null or not veh.bay.inside.is_empty() or not veh.bay.on_top.is_empty()\
	or veh.bay.has_claims():
		return false
	if veh.tracks_dead or veh.factory_departing():
		return false


	var sur = game.get("surrender")
	if sur != null and sur._danger_near(veh.team, veh.global_position, QUIET_R) != Vector3.INF:
		_still_t = 0.0
		return false
	return _still_t >= STANDBY_T






static func hold_for(v):
	if v == null or not is_instance_valid(v) or v.dead or v.net_puppet or not enabled:
		return null
	if v.utility != null:
		return v.utility
	if not v.is_transport() or v.bay == null:
		return null
	var u = Vehicle.UTILITY.new()
	u.prisoners_only = true
	v.add_child(u)
	u.setup(v, v.game)
	v.utility = u
	print("[utility] %s %s holds prisoners for its side" % [Game.TEAM_NAME[v.team % Game.TEAM_NAME.size()], 
		Vehicle.KIND_NAME[v.kind]])
	return u




static func foot_of(v) -> Vector3:
	var g: Dictionary = v.bay.gangway()
	return v.bay._gang_at(float(g["foot"]) + 0.3, 0.0)




func _pick_casualty(from: Vector3, reach: float) -> Soldier:
	var best: Soldier = null
	var best_d: = INF
	var now: = _now()
	var wn = game.arena.water if game.get("arena") != null and game.arena != null else null
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.team != veh.team or s.dead or not s.downed or s.retired:
			continue
		if s.carrier != null or s.surrendered or s.below or s.on_hull:
			continue
		if s.evac_claim != null or s.evac_job != null or s.being_healed or s.being_dragged\
		or is_instance_valid(s.rescue_holder):
			continue
		var id: = s.get_instance_id()
		if _cool.has(id) and now < float(_cool[id]):
			continue
		var p: = s.global_position


		if p.y > 1.6 or p.y < -0.6:
			continue
		if wn != null and wn.depth_at(Vector2(p.x, p.z)) > WaterNet.WADE_DEPTH:
			continue
		var d: = Vector2(p.x - from.x, p.z - from.z).length()
		if d > reach or d >= best_d:
			continue
		if _enemy_near(p, ENEMY_CARE if care_on else ENEMY_NEAR):
			continue
		best = s
		best_d = d

	if care_on and best != null and _pick_bearer(best) == null:
		_cool[best.get_instance_id()] = now + 12.0
		return null
	return best


func _enemy_near(p: Vector3, r: float) -> bool:
	for o: Soldier in game.near(p, r):
		if is_instance_valid(o) and o.team != veh.team and not o.dead and not o.downed\
		and not o.surrendered and not o.below:
			return true
	return false



func _threat_from(p: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: = 90.0
	for o: Soldier in game.near(p, 90.0):
		if not is_instance_valid(o) or o.team == veh.team or o.dead or o.downed or o.surrendered:
			continue
		var d: = o.global_position.distance_to(p)
		if d < best_d:
			best_d = d
			best = o.global_position
	return best




func _safe_dir(p: Vector3) -> Vector3:
	var t: = _threat_from(p)
	var d: = Vector3.ZERO
	if t != Vector3.INF:
		d = p - t
	else:
		var home: = _home_point(p)
		d = home - p
	d.y = 0.0
	if d.length_squared() < 0.01:
		d = veh.global_position - p
		d.y = 0.0
	return d.normalized() if d.length_squared() > 0.01 else Vector3.BACK


func _home_point(from: Vector3) -> Vector3:
	var f: = _nearest_fob(from)
	if f != null:
		return f.global_position
	if game.has_method("_home"):
		return game._home(veh.team)
	return veh.global_position




func _begin_casualty(c: Soldier) -> void :
	target = c
	c.evac_claim = self
	bear = Bear.NONE
	bear_t = 0.0
	_no_bearer_t = 0.0
	job = Job.CASUALTY
	job_t = 0.0
	var away: = _safe_dir(c.global_position)
	_pick_at = _open_near(c.global_position + away * STAND_OFF)
	if veh.global_position.distance_to(c.global_position) > STAND_OFF + 4.0:
		_order(_pick_at)



func _open_near(p: Vector3) -> Vector3:
	var map = game.get("map")
	if map == null or not map.has_method("nearest_free_vehicle"):
		return p
	var q: Vector3 = map.nearest_free_vehicle(p)
	return q if q != Vector3.INF else p


func _tick_casualty(delta: float) -> void :
	var c: = target
	if c == null or not is_instance_valid(c) or c.dead or not c.downed or c.retired\
	or c.carrier != null:
		_end_casualty(false)
		return
	if job_t > GIVE_UP + 30.0:
		_end_casualty(true)
		return
	if bear == Bear.NONE:

		if care_on and _enemy_near(c.global_position, ENEMY_CARE):
			_end_casualty(true)
			return

		if veh.has_orders() and veh.global_position.distance_to(c.global_position) > STAND_OFF + 3.5:
			return
		if absf(veh._speed) > 0.3:
			return
		veh.bay.door_want = 1.0
		veh.bay._door_hold = maxf(veh.bay._door_hold, 2.0)
		var b: = _pick_bearer(c)
		if b == null:
			_no_bearer_t += delta
			if _no_bearer_t > 15.0:
				_end_casualty(true)
			return
		bearer = b
		b.lend_body()
		b.body.evac_job = self
		bear = Bear.GO
		bear_t = 0.0
		return
	if bearer == null or not _brain_ok(bearer) or bearer.body.dead or bearer.body.downed:
		_bearer_lost()
		return
	bear_t += delta
	veh.bay.door_want = 1.0
	veh.bay._door_hold = maxf(veh.bay._door_hold, 2.0)
	var a: = bearer.body
	match bear:
		Bear.GO:
			var station: = c.rescue_station()
			if _flat(a.global_position, station) > 0.5 and bear_t < 25.0:
				_route(bearer, station, RUN_OUT, delta, 0.4)
				return
			_stop(a)
			_take_hold(c, a)
			bear = Bear.GRIP
			bear_t = 0.0
		Bear.GRIP:
			if a.rescue_grip_busy() or not c.rescue_ready():
				if bear_t > 6.0:
					_bearer_lost()
				return
			c.rescue_holder = a
			a.drag_target = c
			c.being_dragged = true
			bear = Bear.DRAG
			bear_t = 0.0
		Bear.DRAG:
			var foot: = _foot()
			_tow(a, c, delta, false)
			if _flat(a.global_position, foot) < 0.8:
				_stop(a)
				bear = Bear.UP
				bear_t = 0.0
				return
			if bear_t > GIVE_UP:
				_bearer_lost()
				return
			if not a.rescue_grip_busy():
				_route(bearer, foot, DRAG, delta, 0.6)
		Bear.UP:



			var g: Dictionary = veh.bay.gangway()
			a.set_stance(maxf(Soldier.DRAG_CROUCH, float(g["stoop"])))
			var deep: = 0.45 if bool(g["ramp"]) else 0.05
			var inside: = veh.bay._gang_at(float(g["plane"]) - deep, float(g["floor"]))
			var sill: = veh.bay._gang_at(float(g["plane"]) + 0.15, float(g["sill"]))
			var to: = sill if _flat(a.global_position, sill) > 0.25 and bear_t < 4.0 else inside
			a.ghost_speed = DRAG
			a.ghost_at = to
			_tow(a, c, delta, true)
			var lp: Vector3 = veh.global_transform.affine_inverse() * a.global_position
			if lp.z < float(g["plane"]) - deep + 0.15 or bear_t > 9.0:
				_stow_wounded(c)
				a.release_hands()
				a.ghost_at = Vector3.INF
				bear = Bear.OUT
				bear_t = 0.0
		Bear.OUT:
			a.ghost_speed = 1.4
			var out: = veh.bay._gang_at(float(veh.bay.gangway()["foot"]) + 1.2, 0.0)
			if bear_t < 0.1:
				a.ghost_at = out
			if _flat(a.global_position, out) < 0.3 or bear_t > 6.0:
				_release_bearer()

				var next: = _pick_casualty(veh.global_position, NEAR_LOAD)\
				if wounded.size() < WOUNDED_MAX else null
				if next != null:
					_begin_casualty(next)
				else:
					target = null
					_begin_deliver()



func _pick_bearer(c: Soldier) -> SoldierBrain:
	var best: SoldierBrain = null
	var best_score: = INF
	for o: Soldier in game.near(c.global_position, BEARER_R):
		if not is_instance_valid(o) or o.team != veh.team or o.dead or o.downed or o.retired:
			continue
		if o.brain == null or o.brain.suspended or o.carrier != null or o.surrendered:
			continue
		if o.evac_job != null or o.drag_target != null or o.stretcher != null or o.below:
			continue
		if o.carried_crate != null or o.firing_rpg or o.cuffed or o.guarding != null:
			continue
		if o.brain.has_method("has_order") and o.brain.has_order() and o.brain.get("order_direct"):
			continue
		if o.suppression > 0.7:
			continue
		var d: = o.global_position.distance_to(c.global_position)
		if o.cls.kind == SoldierClass.Kind.MEDIC:
			d -= 12.0
		if d < best_score:
			best_score = d
			best = o.brain
	return best



func _take_hold(c: Soldier, a: Soldier) -> void :
	c.evac_job = self
	c.evac_claim = self
	c.being_dragged = true
	c.rescue_holder = a
	c.stop_crawl()
	if c.lying_in_lie():
		c.release_lie(1.2)
	elif c.shot_fall == Soldier.ShotFall.NONE:
		c.set_drag_pose()
	a.set_lean(Vector3.ZERO, 0.0)
	a.set_stance(Soldier.DRAG_CROUCH)
	a.stop_aiming()




func _tow(a: Soldier, c: Soldier, delta: float, ghost: bool) -> void :
	a.set_stance(Soldier.DRAG_CROUCH)
	a.stop_aiming()
	if not c.rescue_ready():
		return
	c.rescue_holder = a
	a.drag_target = c
	c.being_dragged = true
	var v: = a.velocity if not ghost else a._planar_velocity
	v.y = 0.0
	if v.length_squared() > (0.01 if ghost else 0.3):
		a.face( - v.normalized())
	if Soldier.tow_trail_on:
		var want: = c.tow_plan(a.tow_hands(), delta)
		want.y = a.global_position.y
		if not ghost and a.tow_slack(c) > 0.45:
			_stop(a)
		c.tow_apply(want, c.tow_ground(want, a.global_position.y), delta)
		return
	var facing: = - a.global_transform.basis.z
	var grip: = a.global_position + facing * 0.6
	var offset: = c.global_transform.basis * c.rescue_anchor
	var p: = grip - Vector3(offset.x, 0.0, offset.z)
	p.y = a.global_position.y
	c.global_position = c.global_position.move_toward(p, (Soldier.DRAG_SPEED + 2.5) * delta)



func _stow_wounded(c: Soldier) -> void :
	c.being_dragged = false
	c.rescue_holder = null
	c.carrier = veh
	c.on_hull = false
	c.set_bay_hidden(true)
	c.collision_layer = 0
	c.collision_mask = 0
	c.evac_job = self
	c.evac_claim = self
	if c.brain != null:
		c.brain.suspended = true
	wounded.append(c)
	fetched += 1
	_cool.erase(c.get_instance_id())
	target = null
	print("[utility] %s %s took a %s aboard (%d wounded)" % [Game.TEAM_NAME[veh.team], 
		Vehicle.KIND_NAME[veh.kind], SoldierClass.TAG[c.cls.kind], wounded.size()])


func _bearer_lost() -> void :
	var c: = target
	if c != null and is_instance_valid(c) and c.carrier == null:
		c.being_dragged = false
		c.rescue_holder = null
		c.evac_job = null
		c.evac_claim = null
		_cool[c.get_instance_id()] = _now() + 8.0
	_release_bearer()
	target = null
	bear = Bear.NONE
	job = Job.IDLE
	_ordered = Vector3.INF


func _release_bearer() -> void :
	var m: = bearer
	bearer = null
	bear = Bear.NONE
	if not _brain_ok(m):
		return
	var s: = m.body
	s.ghost_at = Vector3.INF
	if s.evac_job == self:
		s.evac_job = null
	if s.drag_target != null:
		s.release_hands()
	if not s.dead and not s.downed:
		s.halt()
		s.set_stance(0.0)
		m.take_body_back()
	else:
		m.suspended = false


func _end_casualty(cool: bool) -> void :
	var c: = target
	if c != null and is_instance_valid(c) and c.carrier == null:
		if c.evac_claim == self:
			c.evac_claim = null
		if c.evac_job == self:
			c.evac_job = null
		if cool:
			_cool[c.get_instance_id()] = _now() + COOL
			gave_up += 1
	_release_bearer()
	target = null
	job = Job.IDLE
	_ordered = Vector3.INF
	if veh.has_orders() and not _overridden():
		veh.stop()






func _pick_captives() -> Array:
	var sur = game.get("surrender")
	if sur == null:
		return []
	var first = null
	var first_d: = INF
	for c in sur.captives:
		if not _ride_able(c):
			continue
		var d: float = veh.global_position.distance_to(c.man.global_position)
		if d < reach and d < first_d:
			first = c
			first_d = d
	if first == null:
		return []
	var out: = [first]
	for c in sur.captives:
		if c != first and _ride_able(c) and out.size() < PRISONERS_MAX - prisoners.size()\
		and c.man.global_position.distance_to(first.man.global_position) < 22.0:
			out.append(c)
	return out


func _ride_able(c) -> bool:
	if c == null or c.done:
		return false
	if c.phase != Surrender.Phase.MARCH or c.pen == null or c.hold_below or c.keeps:
		return false
	if c.get("ride") != null:
		return false
	var m: Soldier = c.man
	var cap: Soldier = c.captor
	if m == null or not is_instance_valid(m) or m.dead or m.downed or m.below:
		return false
	if cap == null or not is_instance_valid(cap) or cap.team != veh.team:
		return false
	var id: = m.get_instance_id()
	if _cool.has(id) and _now() < float(_cool[id]):
		return false
	return m.global_position.distance_to(c.dest) > RIDE_WORTH


func _begin_prisoners(caps: Array) -> void :
	coming = caps
	job = Job.PRISONERS
	job_t = 0.0
	var c = caps[0]
	var m: Soldier = c.man
	var way: Vector3 = c.dest - m.global_position
	way.y = 0.0
	way = way.normalized() if way.length_squared() > 0.01 else _safe_dir(m.global_position)
	_pick_at = _open_near(m.global_position + way * 9.0)
	_order(_pick_at)


func _tick_prisoners(_delta: float) -> void :
	for c in coming.duplicate():
		if c == null or c.done or c.man == null or not is_instance_valid(c.man) or c.man.dead\
		or (c.phase != Surrender.Phase.MARCH and c.phase != Surrender.Phase.WAIT
					and c.phase != Surrender.Phase.RIDE):
			coming.erase(c)
			if c != null and c.get("ride") == veh:
				c.ride = null
	if coming.is_empty():
		job = Job.IDLE
		_ordered = Vector3.INF
		if not prisoners.is_empty():
			_begin_deliver()
		return
	if job_t > GIVE_UP:
		for c in coming:
			if c.get("ride") == veh and c.phase != Surrender.Phase.RIDE:
				c.ride = null
				c.leg_to = Vector3.INF
				_plan_back(c)
				_cool[c.man.get_instance_id()] = _now() + COOL
		coming.clear()
		gave_up += 1
		job = Job.IDLE
		_ordered = Vector3.INF
		return
	if veh.has_orders() or absf(veh._speed) > 0.3:
		return
	veh.bay.door_want = 1.0
	veh.bay._door_hold = maxf(veh.bay._door_hold, 2.0)
	var foot: = _foot()
	for c in coming:
		if c.get("ride") == null:

			c.ride = veh
			c.dest = foot
			c.leg_to = Vector3.INF
	var waiting: = false
	for c in coming:
		if c.phase != Surrender.Phase.RIDE:
			waiting = true
	if not waiting:
		coming.clear()
		job = Job.IDLE
		_ordered = Vector3.INF
		_begin_deliver()




func board_captive(c) -> void :
	var sur = game.get("surrender")
	var m: Soldier = c.man
	var cap: Soldier = c.captor
	c.phase = Surrender.Phase.RIDE
	c.t = 0.0
	m.halt()
	if cap != null and is_instance_valid(cap) and sur != null:
		cap.end_station()
		cap.halt()
		sur._free_guard(cap)
	c.captor = null
	m.captor = null
	veh.bay.walk_in_extra(m, _stow_prisoner.bind(c))


func _stow_prisoner(m: Soldier, c) -> void :
	m.carrier = veh
	m.set_bay_hidden(true)
	m.collision_layer = 0
	m.collision_mask = 0
	prisoners.append(c)
	print("[utility] %s %s took a prisoner aboard (%d held)" % [Game.TEAM_NAME[veh.team], 
		Vehicle.KIND_NAME[veh.kind], prisoners.size()])



func _plan_back(c) -> void :
	var sur = game.get("surrender")
	if sur != null and c.pen != null:
		c.dest = c.pen.at
		c.leg_to = Vector3.INF




func _begin_deliver() -> void :
	job = Job.DELIVER
	job_t = 0.0
	var to: = _deliver_point()
	if to == Vector3.INF:
		return
	_pick_at = _open_near(to)
	_order(_pick_at)




func _deliver_point() -> Vector3:
	if not wounded.is_empty():
		var tent: = _tent()
		if tent != null:
			return tent.door_point()
		return _home_point(veh.global_position)
	if not prisoners.is_empty():
		var c = prisoners[0]
		if c.pen != null:
			return c.pen.at
		return _home_point(veh.global_position)
	return Vector3.INF


func _tick_deliver(_delta: float) -> void :
	if wounded.is_empty() and prisoners.is_empty():
		job = Job.IDLE
		_ordered = Vector3.INF
		return
	var to: = _deliver_point()
	if to == Vector3.INF:
		return
	if veh.global_position.distance_to(to) > DELIVER_NEAR:
		if not veh.has_orders():
			if job_t > GIVE_UP * 3.0:

				to = veh.global_position
			else:
				_pick_at = _open_near(to)
				_order(_pick_at)
				return
		else:
			return
	if absf(veh._speed) > 0.3:
		return
	veh.bay.door_want = 1.0
	veh.bay._door_hold = maxf(veh.bay._door_hold, 3.0)
	if veh.bay.door < TroopBay.DOOR_CLEAR:
		return
	if not wounded.is_empty():
		_unload_wounded()
		return
	_unload_prisoners()


func _unload_wounded() -> void :
	var tent: = _tent()
	var foot: = _foot()
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized()
	var across: = Vector3( - back.z, 0.0, back.x)
	var i: = 0
	for c in wounded.duplicate():
		wounded.erase(c)
		if not is_instance_valid(c) or c.retired:
			continue
		if tent != null and tent.medic_tent != null and not c.dead:

			c.carrier = null
			c.evac_job = null
			c.evac_claim = null
			tent.medic_tent.admit_casualty(c)
			admitted += 1
			continue

		_lay_out(c, foot + back * (0.6 + float(i / 2) * 1.1) + across * (float(i % 2) - 0.5) * 1.3)
		if not c.dead:
			c.revive()
			revived += 1
		i += 1
	print("[utility] %s %s delivered its wounded (%s)" % [Game.TEAM_NAME[veh.team], 
		Vehicle.KIND_NAME[veh.kind], "the tent" if tent != null else "brought round"])



func _lay_out(c: Soldier, at: Vector3) -> void :
	c.carrier = null
	c.on_hull = false
	c.set_bay_hidden(false)
	c.collision_layer = Soldier.LAYER_SOLDIER
	c.collision_mask = Soldier.BODY_MASK
	c.evac_job = null
	c.evac_claim = null

	c.global_position = Terraces.ground_on(at, veh.global_position) if veh != null else Vector3(at.x, 0.0, at.z)
	c.reset_physics_interpolation()
	if c.brain != null:
		c.brain.suspended = false


func _unload_prisoners() -> void :
	var sur = game.get("surrender")
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized()
	var across: = Vector3( - back.z, 0.0, back.x)
	var foot: = _foot()
	var i: = 0
	for c in prisoners.duplicate():
		prisoners.erase(c)
		var m: Soldier = c.man
		if m == null or not is_instance_valid(m) or m.retired:
			continue
		var to: = foot + back * (1.2 + float(i / 2) * 1.0) + across * (float(i % 2) - 0.5) * 1.4
		m.carrier = null
		m.collision_layer = Soldier.LAYER_SOLDIER
		m.collision_mask = Soldier.BODY_MASK
		veh.bay.walk_out_extra(m, to, _hand_in.bind(c))
		i += 1


func _hand_in(m: Soldier, c) -> void :
	var sur = game.get("surrender")
	c.ride = null
	m.set_bay_hidden(false)
	if sur == null or sur.pens == null:
		return
	var pen = c.pen
	if pen == null or not sur.pens.pens.has(pen):
		pen = sur.pens.pen_for(veh.team, m.global_position)
	c.phase = Surrender.Phase.MARCH
	sur.pens.hand_in(c, pen)
	carried += 1





func _hold_aboard() -> void :
	if wounded.is_empty() and prisoners.is_empty():
		return
	var p: = veh.global_position
	for c in wounded:
		if is_instance_valid(c):
			c.global_position = p
	for c in prisoners:
		var m: Soldier = c.man
		if m != null and is_instance_valid(m) and m.carrier == veh:
			m.global_position = p




func on_hull_killed() -> void :
	_release_bearer()
	var foot: = veh.global_position + veh.global_transform.basis.z * (Vehicle.HULL[veh.kind].z * 0.5 + 1.2)
	var i: = 0
	for c in wounded.duplicate():
		if is_instance_valid(c) and not c.retired:
			_lay_out(c, foot + Vector3(float(i % 3) - 1.0, 0.0, float(i / 3)) * 1.2)
		i += 1
	wounded.clear()
	for c in prisoners.duplicate():
		var m: Soldier = c.man
		if m != null and is_instance_valid(m) and not m.retired:
			_lay_out(m, foot + Vector3(float(i % 3) - 1.0, 0.0, float(i / 3)) * 1.2)
			c.ride = null
			c.phase = Surrender.Phase.MARCH
			c.leg_to = Vector3.INF
		i += 1
	prisoners.clear()
	for c in coming:
		if c != null and c.get("ride") == veh:
			c.ride = null
			_plan_back(c)
	coming.clear()
	job = Job.IDLE


func _drop_job(why: String) -> void :
	if job == Job.CASUALTY:
		_end_casualty(false)
	elif job == Job.PRISONERS:
		for c in coming:
			if c != null and c.get("ride") == veh and c.phase != Surrender.Phase.RIDE:
				c.ride = null
				_plan_back(c)
		coming.clear()
	job = Job.IDLE
	_ordered = Vector3.INF

	_post = Vector3.INF
	_still_t = 0.0
	print("[utility] %s %s errand called off (%s)" % [Game.TEAM_NAME[veh.team], 
		Vehicle.KIND_NAME[veh.kind], why])








static var support_post_on: bool = not UserArgs.args.has("--oldsupportpost")
const STATION_STAY: = 40.0


func _station() -> void :




	if support_post_on and Ambulance.is_ambulance(veh):
		return
	var sum: = Vector3.ZERO
	var n: = 0
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != veh.team:
			continue
		for b in sq.alive():
			if b != null and is_instance_valid(b) and b.body != null:
				if support_post_on and b.body.carrier != null:
					continue
				sum += b.body.global_position
				n += 1
	if n < 4:
		return
	var mid: = sum / float(n)
	var home: = _home_point(mid)
	var back: = home - mid
	back.y = 0.0
	if back.length() < 5.0:
		return
	var at: = mid + back.normalized() * minf(STATION_BACK, back.length() * 0.6)
	at = _open_near(at)
	if veh.global_position.distance_to(at) < (STATION_STAY if support_post_on else 15.0):
		return
	job = Job.STATION
	_order(at)




static func want(cmd, team: int) -> int:
	var g = cmd.game
	var men: = 0
	var down: = 0
	for s: Soldier in g.soldiers:
		if is_instance_valid(s) and s.team == team and not s.dead and not s.retired:
			men += 1
			if s.downed:
				down += 1
	if men < 14:
		return 0
	return 2 if men >= 40 or down >= 3 else 1


static func have(cmd, team: int) -> int:
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.is_utility():
			n += 1

	var net = cmd.get("net")
	if net != null:
		for f: Facility in net.facilities:
			if is_instance_valid(f) and f.team == team and f.kind == Facility.Kind.FACTORY:
				n += f.queue.count(Vehicle.Kind.APC)
	return n



static func answer(cmd, team: int, hold: float) -> bool:
	if not enabled or cmd == null:
		return false
	if not Faction.fields(Game.faction_of(team), Vehicle.Kind.APC):
		return false
	var w: = want(cmd, team)
	var h: = have(cmd, team)
	if w <= h:
		return false

	if not GEN_STRATEGY.medic_ok(cmd, team, "utility", h):
		return false
	if not cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.APC):
		return false
	if not cmd._order_unit(team, Facility.Kind.FACTORY, Vehicle.Kind.APC, 
			hold + float(cmd._lorry_hold(team))):
		return false
	GEN_STRATEGY.medic_bought(cmd, team, "utility")
	var notes = cmd.get("_last_note")
	if notes is Dictionary:
		notes[team] = "a utility vehicle for the wounded, the prisoners and the rounds: %d of %d"\
		%[h + 1, w]
	return true





func _foot() -> Vector3:
	return foot_of(veh)


func _tent() -> Node:
	var net = game.get("supply")
	if net == null:
		return null
	var best: Node = null
	var best_d: = INF
	for f in net.facilities:
		if not is_instance_valid(f) or f.team != veh.team or f.kind != Facility.Kind.MEDIC_TENT:
			continue
		if not f.built or f.hp <= 0.0 or f.get("medic_tent") == null:
			continue
		var d: float = veh.global_position.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best


func _nearest_fob(from: Vector3) -> Fob:
	var net = game.get("supply")
	if net == null:
		return null
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built or f.hp <= 0.0:
			continue
		var d: = from.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best


func _route(m: SoldierBrain, to: Vector3, mps: float, delta: float, arrive: = 0.35) -> void :
	var s: = m.body
	if _flat(s.global_position, to) <= arrive:
		_stop(s)
		return
	var key: = s.get_instance_id()
	var r: Dictionary = _routes.get(key, {})
	_routes[key] = r
	var speed: = mps / maxf(s.cls.move_scale * (1.0 - s.crouch_amount * 0.55), 0.2)
	r.t = float(r.get("t", 0.0)) - delta
	var goal: Vector3 = r.get("goal", Vector3.INF)
	if goal.x < INF and goal.distance_to(to) < 0.6 and s.is_moving() and r.t > 0.0:
		s.move_speed = speed
		return
	if r.t > 0.0 and goal.x < INF and goal.distance_to(to) < 0.6:
		return
	var map = game.get("map")
	var path: = PackedVector3Array()
	if map != null:
		map.apply_weights(veh.team)
		path = map.find_path(s.global_position, to)
	if path.is_empty():
		path.append(to)
	s.follow(path, speed)
	r.goal = to
	r.t = 1.5


static func _stop(s: Soldier) -> void :
	if s.is_moving():
		s.halt()


static func _brain_ok(m) -> bool:
	return m != null and is_instance_valid(m) and m.body != null\
	and is_instance_valid(m.body) and not m.body.retired


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()



func summary() -> String:
	return "%s w%d p%d fetched=%d admitted=%d revived=%d carried=%d" % [JOB_NAME[job], 
		wounded.size(), prisoners.size(), fetched, admitted, revived, carried]
