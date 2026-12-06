class_name FlakIntercept
extends RefCounted
















































enum What{DRONE, GRAD, TOW}
const WHAT_NAME: = ["drone", "grad", "tow"]

static var on: = not UserArgs.args.has("--noflakprey")





const RADIUS: = [0.32, 0.45, 0.36]

const LOOK: = 0.15




const LOCKS: = [0.3, 0.2, 0.15]


const TRACK_K: = 0.25

const GRAD_DEFEND: = 160.0

const TOW_DEFEND: = 80.0

const TOW_PAST: = 10.0

const DRONE_FIRST: = 90.0






static var air_first_on: bool = not UserArgs.args.has("--oldflakorder")

static var share_on: bool = not UserArgs.args.has("--oldflakshare")
static var tos_on: bool = not UserArgs.args.has("--oldflaktos")








static var link_on: bool = not UserArgs.args.has("--oldflaklink")
const LINK_REACH: = 300.0
const LINK_LOCK_K: = 0.5
const LINK_ERR_K: = 0.5
























static var strike_on: bool = not UserArgs.args.has("--oldflakstrike")
const STRIKE_LOCK: = 0.12



static var STRIKE_ERR_K: float = _arg_f("--strikeerr=", 0.3)
const ENGAGE_MIN: = 0.5
const END_PAD: = 0.1

const FOLLOW_STEP: = 0.1


const STRIKE_FOLLOW: = 0.3
const STRIKE_CEASE: = 0.15

const STRIKE_SPEED: = 55.0
const SCOUT_REACH: = 150.0

const WEIGHT: = [1.0, 0.7, 0.5]



const RANK: = [0, 1, 2]



const TURN_K: = 0.75


const COAST: = 0.6

const RAYS: = 3


static var tally: = {"drone": 0, "grad": 0, "tow": 0}

const NET_EV: = 126
static var net_sent: = [0, 0, 0]


static var test_usec: = 0
static var test_ticks: = 0

static var _cache_frame: = -1
static var _guns_frame: = -1
static var _guns: = {}

const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")
static var _cache: = {}
static var _ray: = PhysicsRayQueryParameters3D.new()


static func _arg_f(prefix: String, dflt: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return float(a.substr(prefix.length()))
	return dflt



static func what(t: Variant) -> int:
	if t == null or not is_instance_valid(t):
		return -1
	if t is FPVDrone:
		return What.DRONE

	if t is SCOUT_DRONE:
		return What.DRONE
	if t is GradRocket:
		return -1 if t is TosRocket and not tos_on else What.GRAD
	if t is Rocket:
		return What.TOW if (t as Rocket).tow else -1
	return -1


static func is_prey(t: Variant) -> bool:
	return what(t) >= 0



static func alive(t: Variant) -> bool:
	match what(t):
		What.DRONE:
			if t is SCOUT_DRONE:
				var sd: ScoutDrone = t
				return sd.live and not sd.net_puppet and sd.is_inside_tree()
			var d: = t as FPVDrone
			return d.live and not d.net_puppet and d.is_inside_tree()
		What.GRAD:
			var g: = t as GradRocket
			return g.live and not g.net_cosmetic and g.is_inside_tree()
		What.TOW:
			var r: = t as Rocket
			return r.live and not r.net_cosmetic and r.is_inside_tree()
	return false



static func hostile(t: Variant, team: int) -> bool:
	return on and alive(t) and int(t.get("team")) != team


static func centre(t: Variant) -> Vector3:
	return (t as Node3D).global_position



static func velocity(t: Variant) -> Vector3:
	match what(t):
		What.DRONE:
			if t is SCOUT_DRONE:
				var sd: ScoutDrone = t
				return sd.velocity_now()
			return (t as FPVDrone).velocity_now()
		What.GRAD:
			return (t as GradRocket)._vel
		What.TOW:
			return (t as Rocket)._vel
	return Vector3.ZERO



static func all(g: Node, team: int) -> Array:
	var f: = Engine.get_physics_frames()
	if f != _cache_frame:
		_cache_frame = f
		_cache.clear()
	if _cache.has(team):
		return _cache[team]
	var out: Array = []
	if on and g != null:
		var ds = g.get("drones")
		if ds != null:
			for d in ds:
				if hostile(d, team):
					out.append(d)
		for d in SCOUT_DRONE.live_all:
			if hostile(d, team):
				out.append(d)
		for r in GradRocket.live_rounds:
			if hostile(r, team):
				out.append(r)
		for r in Rocket.live_rockets:
			if hostile(r, team):
				out.append(r)
	_cache[team] = out
	return out




static func threat(t: Variant, here: Vector3) -> bool:
	match what(t):
		What.DRONE:

			return not (air_first_on and t is SCOUT_DRONE) or here.distance_to(centre(t)) <= SCOUT_REACH
		What.GRAD:
			var gr: = t as GradRocket
			var v: = gr._vel
			if v.y >= 0.0:
				return false
			var p: = gr.global_position
			var g: = maxf(gr._g, 0.1)
			var drop: = maxf(p.y - here.y, 0.0)
			var tf: = (v.y + sqrt(v.y * v.y + 2.0 * g * drop)) / g
			if tf < 0.0:
				tf = 0.0
			var land: = Vector2(p.x + v.x * tf - here.x, p.z + v.z * tf - here.z)
			return land.length() <= GRAD_DEFEND
		What.TOW:
			var v: = velocity(t)
			var sp: = v.length()
			if sp < 1.0:
				return false
			var dir: = v / sp
			var rel: = here - centre(t)
			var along: = rel.dot(dir)
			if along < - TOW_PAST:
				return false
			return (rel - dir * along).length() <= TOW_DEFEND
	return false



static func urgent(t: Variant, here: Vector3) -> bool:
	var w: = what(t)
	if w == What.GRAD or w == What.TOW:
		return true
	return w == What.DRONE and not (air_first_on and t is SCOUT_DRONE) and here.distance_to(centre(t)) <= DRONE_FIRST


static func score(t: Variant, here: Vector3) -> float:
	var w: = what(t)
	return here.distance_to(centre(t)) * (float(WEIGHT[w]) if w >= 0 else 1.0)\
	* (2.5 if air_first_on and t is SCOUT_DRONE else 1.0)




static func strike_score(fol: float) -> float:
	return minf(fol, 60.0) * STRIKE_SPEED * float(WEIGHT[What.GRAD])






static func time_followable(guns: FlakGuns, t: Variant) -> float:
	var gr: = t as GradRocket
	if gr == null:
		return 0.0
	var left: = time_left(t, guns.veh.global_position)
	if left == INF:
		return INF
	var eye: = guns.tracker().global_position
	var p: = gr.global_position
	var v: = gr._vel
	var g: = gr._g
	var trav: = float(guns.spec["traverse"]) * TURN_K
	var rise: = float(guns.spec["elev_rate"]) * TURN_K
	var top: = float(guns.spec["elev_max"])
	var near2: = float(guns.spec["min_range"]) * float(guns.spec["min_range"])
	var tau: = 0.0
	while tau < left:
		var pp: = p + v * tau + Vector3(0.0, -0.5 * g * tau * tau, 0.0)
		var vv: = v + Vector3(0.0, - g * tau, 0.0)
		var r: = pp - eye
		var flat2: = r.x * r.x + r.z * r.z
		var all2: = flat2 + r.y * r.y
		if all2 < near2 or flat2 < 1.0:
			return tau
		var flat: = sqrt(flat2)
		if absf(r.z * vv.x - r.x * vv.z) / flat2 > trav\
		or absf(flat * vv.y - r.y * (r.x * vv.x + r.z * vv.z) / flat) / all2 > rise or atan2(r.y, flat) > top:
			return tau
		tau += FOLLOW_STEP
	return left




static func time_left(t: Variant, here: Vector3) -> float:
	var gr: = t as GradRocket
	if gr == null:
		return INF
	var v: = gr._vel
	if v.y >= 0.0:
		return INF
	var g: = maxf(gr._g, 0.1)
	var drop: = maxf(gr.global_position.y - here.y, 0.0)
	return maxf((v.y + sqrt(v.y * v.y + 2.0 * g * drop)) / g, 0.0)




static func lay_time(guns: FlakGuns, t: Variant) -> float:
	var to: = centre(t) - guns._pivot_world()
	var want_yaw: = wrapf(atan2( - to.x, - to.z) - guns._hull_yaw(), - PI, PI)
	var want_pitch: = atan2(to.y, Vector2(to.x, to.z).length())
	return maxf(absf(wrapf(want_yaw - guns._yaw, - PI, PI)) / maxf(float(guns.spec["traverse"]), 0.1), 
		absf(want_pitch - guns._pitch) / maxf(float(guns.spec["elev_rate"]), 0.1))



static func lock_for(t: Variant) -> float:
	var w: = what(t)
	if w < 0:
		return float(LOCKS[0])
	if strike_on and w == What.GRAD:
		return STRIKE_LOCK
	return float(LOCKS[w])






static func strike_slack(guns: FlakGuns, t: Variant, fol: = -1.0) -> float:
	if fol < 0.0:
		fol = time_followable(guns, t)
	if fol == INF:
		return INF
	var lock: = lock_for(t) * (LINK_LOCK_K if linked(guns) else 1.0)
	if guns.target == t:
		lock = maxf(lock - guns._lock_t, 0.0)
	var fly: = FlakShells.flight_time(guns._pivot_world().distance_to(centre(t)), float(guns.spec.get("v0", 340.0)), 
		float(guns.spec.get("drag", 0.2)))
	if fly == INF:
		return -1.0
	var wait: = maxf(guns._next_ok - guns._clock, 0.0)
	return fol - END_PAD - (wait + lay_time(guns, t) + lock + fly + ENGAGE_MIN)




static func layable(guns: FlakGuns, t: Variant) -> bool:
	var r: = centre(t) - guns.tracker().global_position
	var v: = velocity(t)
	var flat2: = r.x * r.x + r.z * r.z
	var all2: = flat2 + r.y * r.y
	if flat2 < 1.0 or all2 < 1.0:
		return false
	var round_rate: = absf(r.z * v.x - r.x * v.z) / flat2
	var flat: = sqrt(flat2)
	var up_rate: = absf(flat * v.y - r.y * (r.x * v.x + r.z * v.z) / flat) / all2
	return round_rate <= float(guns.spec["traverse"]) * TURN_K and up_rate <= float(guns.spec["elev_rate"]) * TURN_K





static func pick(guns: FlakGuns, strict: = false, skip: Variant = null) -> Variant:
	var veh: = guns.veh
	var here: = veh.global_position
	var reach: = float(guns.spec["reach"])
	var near_r: = float(guns.spec["min_range"])
	var cands: Array = []
	var late: Array = []
	for t in all(guns.game, veh.team):
		if skip != null and t == skip:
			continue
		var d: = here.distance_to(centre(t))
		if d > reach or d < near_r or not threat(t, here) or not layable(guns, t):
			continue



		if strike_on and what(t) == What.GRAD:
			var fol: = time_followable(guns, t)
			if t != guns.target and strike_slack(guns, t, fol) < 0.0:
				late.append([strike_score(fol), t])
				continue
			cands.append([strike_score(fol), t])
			continue
		cands.append([score(t, here), t])
	if cands.is_empty() and not strict:
		cands = late
	if cands.is_empty():
		return null
	cands.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var eye: = guns.tracker().global_position


	if share_on:
		var free: Array = []
		var held: Array = []
		for c in cands:
			if held_by_other(guns, c[1]):
				held.append(c)
			else:
				free.append(c)
		for k in mini(free.size(), RAYS):
			var t = free[k][1]
			if sees(veh, eye, centre(t)):
				return t
		for k in mini(held.size(), RAYS):
			var t = held[k][1]
			if sees(veh, eye, centre(t)):
				return t
		return null
	for k in mini(cands.size(), RAYS):
		var t = cands[k][1]
		if sees(veh, eye, centre(t)):
			return t
	return null




static func side_guns(g: Node, team: int) -> Array:
	var f: = Engine.get_physics_frames()
	if f != _guns_frame:
		_guns_frame = f
		_guns.clear()
	if _guns.has(team):
		return _guns[team]
	var out: Array = []
	var vs = g.get("vehicles") if g != null else null
	if vs != null:
		for v in vs:
			if is_instance_valid(v) and not v.dead and v.team == team and v.aad is FlakGuns:
				out.append(v.aad)
	_guns[team] = out
	return out



static func linked(guns) -> bool:
	if not link_on or guns == null or guns.veh == null or not is_instance_valid(guns.veh):
		return false
	var here: Vector3 = guns.veh.global_position
	for o in side_guns(guns.game, guns.veh.team):
		if o == guns or not is_instance_valid(o) or o.veh == null or not is_instance_valid(o.veh) or o.veh.dead:
			continue
		if o.veh.global_position.distance_to(here) <= LINK_REACH:
			return true
	return false




static func held_by_other(guns, t) -> bool:
	if t == null or guns == null:
		return false
	var mine: bool = guns.target == t
	for o in side_guns(guns.game, guns.veh.team):

		if o == guns or not is_instance_valid(o) or o.target != t:
			continue
		if not mine:
			return true
		if int(o.prey_took) < int(guns.prey_took) or (int(o.prey_took) == int(guns.prey_took)\
		and o.get_instance_id() < guns.get_instance_id()):
			return true
	return false




static func still(guns: FlakGuns, t: Variant) -> bool:
	var veh: = guns.veh
	var here: = veh.global_position
	var d: = here.distance_to(centre(t))
	if d > float(guns.spec["reach"]) or d < float(guns.spec["min_range"]) or not threat(t, here)\
	or not layable(guns, t):
		return false
	if sees(veh, guns.tracker().global_position, centre(t)):
		guns.prey_seen = guns.clock()
		return true
	return guns.clock() - guns.prey_seen < COAST



static func sees(veh: Vehicle, eye: Vector3, at: Vector3) -> bool:
	if veh == null or not veh.is_inside_tree():
		return false
	_ray.from = eye
	_ray.to = at
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	_ray.exclude = [veh.get_rid()]
	return veh.get_world_3d().direct_space_state.intersect_ray(_ray).is_empty()






class Near:
	var t: Array = []
	var c: = PackedVector3Array()
	var v: = PackedVector3Array()
	var r: = PackedFloat32Array()
	var hit_at: = Vector3.ZERO
	var n: = 0


	var box: = AABB()




static func near(g: Node, team: int, box: AABB, delta: float) -> Near:
	var out: = Near.new()
	if not on or g == null:
		return out
	for t in all(g, team):
		if not alive(t):
			continue
		var c: = centre(t)
		var v: = velocity(t)
		var w: = what(t)
		var pad: = v.length() * delta + float(RADIUS[w]) + 0.5
		if not box.grow(pad).has_point(c):
			continue
		out.t.append(t)
		out.c.append(c)
		out.v.append(v)
		out.r.append(float(RADIUS[w]))
		var around: = AABB(c, Vector3.ZERO).grow(pad)
		out.box = around if out.t.size() == 1 else out.box.merge(around)
	out.n = out.t.size()
	if out.n > 0:
		out.box = out.box.grow(FlakShells.SHELL_REACH * delta + 0.5)
	return out





static func strike(nr: Near, a: Vector3, b: Vector3, delta: float) -> int:
	var best: = -1
	var best_u: = INF
	var s: = b - a
	var mid: = (a + b) * 0.5
	var half: = s.length() * 0.5
	for j in nr.n:
		var r: = nr.r[j]
		if r < 0.0:
			continue
		var c1: = nr.c[j]
		var step: = nr.v[j] * delta

		var reach: = half + step.length() + r
		if mid.distance_squared_to(c1) > reach * reach:
			continue
		var d0: = a - (c1 - step)
		var dd: = (b - c1) - d0
		var l2: = dd.length_squared()
		var u: = 0.0
		if l2 > 1e-09:
			u = clampf( - d0.dot(dd) / l2, 0.0, 1.0)
		var m: = d0 + dd * u
		if m.length_squared() <= r * r and u < best_u:
			best_u = u
			best = j
	if best >= 0:
		nr.hit_at = a + s * best_u
	return best




static func kill(g: Node, nr: Near, j: int, at: Vector3, vel: Vector3, by: Node) -> void :
	var t = nr.t[j]
	nr.r[j] = -1.0
	var w: = what(t)
	if w < 0 or not alive(t):
		return
	var take: = 0
	match w:
		What.DRONE:
			if t is SCOUT_DRONE:
				var sd: ScoutDrone = t
				sd.flak_hit(vel)
			else:
				(t as FPVDrone).flak_hit(vel)
		What.GRAD:

			take = ShellAirburst.next_take() if ShellAirburst.shot_on else 0
			(t as GradRocket).shot_down(at, take)
		What.TOW:
			(t as Rocket).intercepted(at)
	tally[WHAT_NAME[w]] += 1
	if by is FlakGuns:
		(by as FlakGuns).prey_kills += 1
	elif by is Vehicle and (by as Vehicle).aad is FlakGuns:
		((by as Vehicle).aad as FlakGuns).prey_kills += 1
	if FlakGuns.debug:
		print("[flak] %s shot down a %s at %v" % [(by as Node).name if by is Node and is_instance_valid(by) else "?", 
			WHAT_NAME[w], at.round()])
	_net_send(g, by, w, at, vel, take)





static func _net_send(g: Node, by: Node, w: int, at: Vector3, dir: Vector3, take: = 0) -> void :
	if g == null or not Net.tells():
		return
	var ng = g.get("net_game")
	if ng == null or not ng.is_live():
		return
	var id: = 0
	if by != null and is_instance_valid(by):
		id = int(ng.assign_id(by))

	ng.rec([NET_EV, id, clampi(w, 0, 2) | (clampi(take, 0, 15) << 4), at, dir])
	net_sent[clampi(w, 0, 2)] += 1




static func net_kill(g: Node, w: int, at: Vector3, vel: Vector3, take: = 0) -> bool:
	if g == null:
		return false
	var sh: = FlakShells.of(g)
	if sh != null:
		sh.burst_on(at, vel)
	match w:
		What.GRAD:
			var best: GradRocket = null
			var best_d: = 12.0
			for r in GradRocket.live_rounds:
				if not is_instance_valid(r) or not r.live or (r is TosRocket and not tos_on):
					continue
				var d: = r.global_position.distance_to(at)
				if d < best_d:
					best_d = d
					best = r
			if best != null:
				best.shot_down(at, take)
				return true

			if ShellAirburst.shot_on:
				ShellAirburst.shot_down(g, at, vel, take, false)
			else:
				GradRocket.air_burst(g, at, vel)
			return false
		What.TOW:
			var best: Rocket = null
			var best_d: = 8.0
			for r in Rocket.live_rockets:
				if not is_instance_valid(r) or not r.live:
					continue
				var d: = r.global_position.distance_to(at) - (2.0 if r.tow else 0.0)
				if d < best_d:
					best_d = d
					best = r
			if best != null:
				best.intercepted(at)
				return true
			Rocket.intercept_burst(g, at, -1)
			return false
	return true
