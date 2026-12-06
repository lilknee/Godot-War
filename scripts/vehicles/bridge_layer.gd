class_name BridgeLayer
extends Node






































enum State{CARRY, GOING, CREEP, BLADE, ARM_OUT, NEAR_LIFT, FAR_OUT, NEAR_OUT, 
	LAUNCH, LOWER, RELEASE, EMPTY, RELOAD_GOING, RELOADING}


const SCENE: = TankBridge.SCENE


const T_BLADE: = 1.6
const T_ARM: = 2.4
const T_NEAR_LIFT: = 1.6
const T_FAR_OUT: = 4.2
const T_NEAR_OUT: = 2.4
const T_LAUNCH: = 4.6
const T_LOWER: = 2.6
const T_RELEASE: = 1.8


const ARM_RUN: = 2.6
const ARM_RISE: = 0.3
const NEAR_LIFT: = 1.35
const BLADE_TURN: = 0.32

const NOSE_GAP: = 0.3


const AUTO_WAIT: = 4.0
const AUTO_EVERY: = 2.0

const RELOAD_COST: = 60.0
const T_RELOAD: = 14.0


const SEARCH: = 45.0

const CLEAR_OF_CROSSING: = 26.0

const GIVE_UP: = 75.0

const STAGE_BACK: = 7.0

static var auto_on: = not UserArgs.args.has("--nobridgeauto")

var vehicle: Vehicle = null
var game = null
var state: int = State.CARRY

var phase_t: = 0.0

var site: = {}



var _space: Node3D = null
var _arm: Node3D = null
var _blade: Node3D = null
var _boom: Node3D = null
var _near: Node3D = null
var _far: Node3D = null
var _rest: = {}

var _half_mats: = {}

var _nose: = 4.0
var _idle_t: = 0.0
var _auto_t: = 0.0
var _job_t: = 0.0
var _reload_at: Facility = null
var _bad: = {}

var by_order: = false

var laid: = 0
var last_bridge: TankBridge = null
var _issuing: = false


var _posed: = -1



static func scene_path(_f: int) -> String:
	return SCENE


static func ride_of(_f: int) -> Dictionary:
	return Vehicle.RIDE_TANK.get(Vehicle.Kind.LEOPARD, {})



static func label(_f: int) -> String:
	return "BRIDGE TANK"


func setup(v: Vehicle, g, model: Node3D) -> void :
	vehicle = v
	game = g
	_space = v._ride_body if v._ride_body != null else model
	_arm = _space.get_node_or_null("Turret") as Node3D
	if _arm != null:
		_blade = _arm.get_node_or_null("Blade") as Node3D
		_boom = _arm.get_node_or_null("Boom") as Node3D
		_near = _arm.get_node_or_null("BridgeHigh") as Node3D
		_far = _arm.get_node_or_null("BridgeLow") as Node3D
	for n in [_arm, _blade, _boom, _near, _far]:
		if n != null:
			_rest[n] = n.transform
	var gm: = TankBridge.geo()
	_nose = float(gm.get("nose", 4.0))
	_keep_mats()
	_apply_pose()



func _keep_mats() -> void :
	for pair in [[_near, "near"], [_far, "far"]]:
		var mi: = _mesh_of(pair[0])
		if mi == null:
			continue
		var mats: Array = []
		for s in mi.get_surface_override_material_count():
			mats.append(mi.get_surface_override_material(s))
		_half_mats[pair[1]] = mats


static func _mesh_of(n: Node3D) -> MeshInstance3D:
	if n == null:
		return null
	return n.get_node_or_null("Mesh") as MeshInstance3D



func has_bridge() -> bool:
	return state < State.RELEASE



func committed() -> bool:
	return state >= State.BLADE and state <= State.RELEASE




func _phase_len(st: int) -> float:
	match st:
		State.BLADE:
			return T_BLADE
		State.ARM_OUT:
			return T_ARM
		State.NEAR_LIFT:
			return T_NEAR_LIFT
		State.FAR_OUT:
			return T_FAR_OUT
		State.NEAR_OUT:
			return T_NEAR_OUT
		State.LAUNCH:
			return T_LAUNCH
		State.LOWER:
			return T_LOWER
		State.RELEASE:
			return T_RELEASE
		State.RELOADING:
			return T_RELOAD
	return 0.0




func _centre() -> Transform3D:
	var length: float = TankBridge.geo().get("length", TankBridge.LENGTH)
	return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, - (_nose + NOSE_GAP + length * 0.5)))




func _pose_of(st: int, k: float) -> Array:
	var gm: = TankBridge.geo()
	var e: = smoothstep(0.0, 1.0, clampf(k, 0.0, 1.0))
	var a0: Transform3D = _rest.get(_arm, Transform3D.IDENTITY)
	var a1: = Transform3D(a0.basis, a0.origin + Vector3(0.0, ARM_RISE, - ARM_RUN))
	var blade0: Transform3D = a0 * (_rest.get(_blade, Transform3D.IDENTITY) as Transform3D)
	var blade1: = blade0 * Transform3D(Basis(Vector3.RIGHT, BLADE_TURN), Vector3.ZERO)
	var boom0: Transform3D = a0 * (_rest.get(_boom, Transform3D.IDENTITY) as Transform3D)
	var boom1: = boom0 * Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3.ZERO)


	var n_rest: Transform3D = _rest.get(_near, Transform3D.IDENTITY)
	var f_rest: Transform3D = _rest.get(_far, Transform3D.IDENTITY)
	var c: = _centre()
	var n_laid: Transform3D = c * (gm.get("near", Transform3D.IDENTITY) as Transform3D)
	var f_laid: Transform3D = c * (gm.get("far", Transform3D.IDENTITY) as Transform3D)
	var f_on1: = a1 * f_rest
	var n_on1: = a1 * n_rest
	var h: = f_on1.origin.y - f_laid.origin.y
	var f_out: = Transform3D(f_laid.basis, f_laid.origin + Vector3(0.0, h, 0.0))
	var n_out: = Transform3D(n_laid.basis, n_laid.origin + Vector3(0.0, h, 0.0))
	var n_lift: = Transform3D(n_on1.basis, n_on1.origin + Vector3(0.0, NEAR_LIFT, 0.0))



	var launch: = n_on1.origin.z - n_out.origin.z
	var n_couple: = Transform3D(n_out.basis, n_out.origin + Vector3(0.0, 0.0, launch))
	var f_couple: = Transform3D(f_out.basis, f_out.origin + Vector3(0.0, 0.0, launch))
	match st:
		State.BLADE:
			return [a0, _lerp_xf(blade0, blade1, e), boom0, a0 * n_rest, a0 * f_rest]
		State.ARM_OUT:
			return [a0.interpolate_with(a1, e), blade1, boom0, 
				a0.interpolate_with(a1, e) * n_rest, a0.interpolate_with(a1, e) * f_rest]
		State.NEAR_LIFT:
			return [a1, blade1, _lerp_xf(boom0, boom1, e), _lerp_xf(n_on1, n_lift, e), f_on1]
		State.FAR_OUT:
			return [a1, blade1, boom1, n_lift, _lerp_xf(f_on1, f_couple, e)]
		State.NEAR_OUT:
			return [a1, blade1, _lerp_xf(boom1, boom0, e), _lerp_xf(n_lift, n_couple, e), 
				f_couple]
		State.LAUNCH:
			return [a1, blade1, boom0, _lerp_xf(n_couple, n_out, e), _lerp_xf(f_couple, f_out, e)]
		State.LOWER:
			var a2: = Transform3D(a1.basis, a1.origin - Vector3(0.0, ARM_RISE, 0.0))
			return [a1.interpolate_with(a2, e), blade1, boom0, _lerp_xf(n_out, n_laid, e), 
				_lerp_xf(f_out, f_laid, e)]
		State.RELEASE:
			return [a1.interpolate_with(a0, e), _lerp_xf(blade1, blade0, e), boom0, n_laid, 
				f_laid]
	return [a0, blade0, boom0, a0 * n_rest, a0 * f_rest]



static func _lerp_xf(a: Transform3D, b: Transform3D, t: float) -> Transform3D:
	return a.interpolate_with(b, t)


func _apply_pose() -> void :
	if _arm == null:
		return
	var len: = _phase_len(state)
	var p: = _pose_of(state, phase_t / len if len > 0.0 else 0.0)
	_arm.transform = p[0]

	var inv: = (p[0] as Transform3D).affine_inverse()
	if _blade != null:
		_blade.transform = inv * (p[1] as Transform3D)
	if _boom != null:
		_boom.transform = inv * (p[2] as Transform3D)
	if _near != null:
		_near.transform = inv * (p[3] as Transform3D)
	if _far != null:
		_far.transform = inv * (p[4] as Transform3D)





func order_lay(want: Vector3, ordered: = true) -> String:
	if Net.puppet():
		return "NOT HERE"
	if vehicle == null or vehicle.dead or vehicle.tracks_dead:
		return "OUT OF ACTION"
	if not has_bridge() or committed():
		return "NO BRIDGE ON BOARD" if not has_bridge() else "LAYING"
	var s: = site_near(game, want, vehicle.global_position, SEARCH if ordered else INF)
	if not bool(s.get("ok", false)):
		return String(s.get("why", "NO SITE"))

	var ax: Vector3 = s.axis
	s.stand = (s.near as Vector3) - ax * (_nose + NOSE_GAP)
	s.stage = (s.stand as Vector3) - ax * STAGE_BACK
	site = s
	by_order = ordered
	_go(State.GOING)
	_drive(site.stage)
	return ""




func on_order(_dest: Vector3) -> void :
	if _issuing:
		return
	if committed():
		vehicle.stop()
		return
	if state == State.GOING or state == State.CREEP:
		_go(State.CARRY)
		site = {}
	if state == State.RELOAD_GOING:
		_go(State.EMPTY)
	_idle_t = 0.0


func _drive(at: Vector3) -> void :
	_issuing = true
	vehicle.order_to(at)
	_issuing = false


func _rail(pts: PackedVector3Array) -> void :
	_issuing = true
	vehicle.follow_path(pts)
	_issuing = false


func _halt() -> void :
	_issuing = true
	vehicle.stop()
	_issuing = false


func _go(st: int) -> void :


	if st == State.BLADE and vehicle != null and vehicle.bay != null and not vehicle.bay.on_top.is_empty():
		vehicle.bay.release_claims()
		vehicle.bay.unload()
	state = st
	phase_t = 0.0
	_job_t = 0.0



func tick(delta: float) -> void :
	if vehicle == null or vehicle.dead:
		return
	phase_t += delta
	_job_t += delta
	match state:
		State.CARRY:
			_tick_idle(delta)
		State.GOING:
			if _job_t > GIVE_UP:
				_give_up()
			elif vehicle.global_position.distance_to(site.stage) < 3.5\
			or ( not vehicle.has_orders() and _job_t > 1.0):
				if vehicle.global_position.distance_to(site.stage) > 9.0:
					_give_up()
				else:
					_go(State.CREEP)
					_rail(PackedVector3Array([site.stage, site.stand]))
		State.CREEP:
			if _job_t > 20.0:
				_give_up()
			elif vehicle.global_position.distance_to(site.stand) < 0.9\
			or ( not vehicle.has_orders() and _job_t > 0.8):
				_halt()

				vehicle.global_basis = Basis.looking_at(site.axis, Vector3.UP)
				vehicle.global_position = Vector3(site.stand.x, vehicle.global_position.y, 
					site.stand.z)
				_go(State.BLADE)
		State.BLADE, State.ARM_OUT, State.NEAR_LIFT, State.FAR_OUT, State.NEAR_OUT, \
		State.LAUNCH, State.LOWER:
			_hold()
			if phase_t >= _phase_len(state):
				_go(state + 1)
				_phase_sound()
				if state == State.RELEASE:
					_release()
		State.RELEASE:
			_hold()
			if phase_t >= T_RELEASE:
				_go(State.EMPTY)

				var ax: Vector3 = site.get("axis", - vehicle.global_basis.z)
				_drive(vehicle.global_position - ax * 7.0)
				site = {}
		State.EMPTY:
			_tick_empty(delta)
		State.RELOAD_GOING:
			if _reload_at == null or not is_instance_valid(_reload_at) or _reload_at.hp <= 0.0:
				_go(State.EMPTY)
			elif vehicle.global_position.distance_to(_reload_point()) < 6.0:
				_halt()
				_go(State.RELOADING)
			elif not vehicle.has_orders() and _job_t > 2.0:
				_drive(_reload_point())
			elif _job_t > GIVE_UP * 2.0:
				_go(State.EMPTY)
		State.RELOADING:
			if phase_t >= T_RELOAD:
				_build_halves()
				_go(State.CARRY)
				_sound(Game.Sfx.RESUPPLY)
	if committed() or state != _posed:
		_apply_pose()
		_posed = state



func _phase_sound() -> void :
	if state == State.ARM_OUT or state == State.FAR_OUT or state == State.LAUNCH:
		_sound(Game.Sfx.RELOAD)
	elif state == State.NEAR_OUT or state == State.LOWER:
		_sound(Game.Sfx.BOUNCE)
	elif state == State.RELEASE:
		_sound(Game.Sfx.IMPACT)



func _hold() -> void :
	if vehicle.has_orders():
		_halt()


func _give_up() -> void :
	if not site.is_empty():
		_bad[Vector2i(roundi(site.at.x / 8.0), roundi(site.at.z / 8.0))] = \
		SimClock.ms()
	site = {}
	_halt()
	_go(State.CARRY)




func _release() -> void :
	var c: = _space.global_transform * _centre()
	var at: = Vector3(c.origin.x, 0.0, c.origin.z)
	var axis: = - c.basis.z
	axis.y = 0.0
	axis = axis.normalized()
	var sn = game.get("supply") if game != null else null
	var tb: TankBridge = null
	if sn != null and sn.has_method("lay_tank_bridge"):
		tb = sn.lay_tank_bridge(at, axis, vehicle.team, Game.faction_of(vehicle.team))
	else:
		tb = TankBridge.place(game, at, axis, vehicle.team, Game.faction_of(vehicle.team), 
			hand_over(at))
	last_bridge = tb
	laid += 1
	if game != null and game.get("_log"):
		print("[bridge] %s laid a bridge at (%.0f,%.0f) across %.0f m%s" % [vehicle.name, 
			at.x, at.z, float(site.get("gap", 0.0)), " (on its own)" if not by_order else ""])





func hand_over(at: Vector3) -> Array:
	if _space == null or not is_inside_tree():
		return []
	var c: = _space.global_transform * _centre()
	if Vector2(c.origin.x - at.x, c.origin.z - at.z).length() > 4.0:
		return []
	var out: Array = []
	for n in [_near, _far]:
		var mi: = _mesh_of(n)
		if mi == null:
			return []
		out.append(mi)
	return out




func _build_halves() -> void :
	var gm: = TankBridge.geo()
	for pair in [[_near, "near"], [_far, "far"]]:
		var n: Node3D = pair[0]
		if n == null or _mesh_of(n) != null:
			continue
		var mi: = MeshInstance3D.new()
		mi.name = "Mesh"
		mi.mesh = gm.get(String(pair[1]) + "_mesh")
		n.add_child(mi)
		var mats: Array = _half_mats.get(pair[1], [])
		for s in mats.size():
			if mats[s] != null:
				mi.set_surface_override_material(s, mats[s])


func _sound(kind: int) -> void :
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, vehicle.global_position, kind, false)



func _tick_idle(delta: float) -> void :
	if vehicle.has_orders():
		_idle_t = 0.0
		return
	_idle_t += delta
	_auto_t -= delta
	if not auto_on or _idle_t < AUTO_WAIT or _auto_t > 0.0:
		return
	_auto_t = AUTO_EVERY
	var sn = game.get("supply") if game != null else null
	if sn == null or not sn.has_method("water_cut_bases"):
		return
	for f in sn.water_cut_bases(vehicle.team):
		var want: Vector3 = (f as Fob).delivery_point()
		if order_lay(want, false) == "":
			if game.get("_log"):
				print("[bridge] %s goes to bridge the river for the base at (%.0f,%.0f)"
					%[vehicle.name, want.x, want.z])
			return



func _tick_empty(delta: float) -> void :
	_auto_t -= delta
	if not auto_on or _auto_t > 0.0 or vehicle.has_orders():
		return
	_auto_t = AUTO_EVERY
	var sn = game.get("supply") if game != null else null
	if sn == null:
		return
	var best: Facility = null
	var bd: = INF
	for fac in sn.facilities:
		if not is_instance_valid(fac) or fac.team != vehicle.team\
		or fac.kind != Facility.Kind.DOCKS or not fac.built or fac.hp <= 0.0:
			continue
		var d: float = fac.global_position.distance_to(vehicle.global_position)
		if d < bd:
			bd = d
			best = fac
	if best == null or sn.balance(vehicle.team) < RELOAD_COST:
		return
	if not sn.spend(vehicle.team, RELOAD_COST):
		return
	_reload_at = best
	_go(State.RELOAD_GOING)
	_drive(_reload_point())


func _reload_point() -> Vector3:
	if _reload_at == null or not is_instance_valid(_reload_at):
		return vehicle.global_position
	if _reload_at.has_method("docks_work_point"):
		return _reload_at.docks_work_point()
	return _reload_at.global_position
















static func site_near(g, want: Vector3, from: Vector3, reach: = SEARCH) -> Dictionary:
	var arena = g.get("arena") if g != null else null
	if arena == null or arena.water == null or arena.water.rivers.is_empty():
		return {"ok": false, "why": "NO RIVER"}
	var w: WaterNet = arena.water
	var mine: = w.land_at(Vector2(from.x, from.z))
	if mine < 0:
		return {"ok": false, "why": "IN THE WATER"}
	var want2: = Vector2(want.x, want.z)
	var half: float = float(TankBridge.geo().get("length", TankBridge.LENGTH)) * 0.5
	var why: = "TOO FAR FROM THE RIVER"
	var why_d: = INF
	var cands: Array = []
	for ri in w.rivers.size():
		var r: WaterNet.River = w.rivers[ri]
		for i in range(2, r.pts.size() - 2):
			var c: Vector2 = r.pts[i]
			var dc: = c.distance_to(want2)
			if reach < INF and dc > reach + 20.0:
				continue
			if absf(c.x) > arena.half - 30.0 or absf(c.y) > arena.half - 30.0:
				if dc < why_d:
					why = "TOO NEAR THE EDGE OF THE MAP"
					why_d = dc
				continue
			var acr: Vector2 = r.dir[i].orthogonal().normalized()
			var cr: = _crests(w, ri, i, c, acr)
			if cr.x < 0.0 or cr.y < 0.0:
				continue
			var gap: = cr.x + cr.y
			if gap * 0.5 + 1.2 > half:
				if dc < why_d:
					why = "TOO WIDE HERE"
					why_d = dc
				continue
			var mid: = c + acr * (cr.x - cr.y) * 0.5
			if reach < INF and mid.distance_to(want2) > reach:
				continue
			var ta: = mid - acr * half
			var tb: = mid + acr * half
			var la: = w.land_at(ta)
			var lb: = w.land_at(tb)
			if la < 0 or lb < 0 or la == lb:
				continue
			var axis: = acr
			var near: = ta
			var far: = tb
			if lb == mine:
				axis = - acr
				near = tb
				far = ta
			elif la != mine:
				if dc < why_d:
					why = "CANNOT REACH THIS BANK"
					why_d = dc
				continue

			var stand2: = near - axis * 4.3
			var stage2: = stand2 - axis * STAGE_BACK
			if w.ground_y(near) < WaterNet.LIP_Y - 0.004\
			or w.ground_y(far) < WaterNet.LIP_Y - 0.004\
			or w.edge_at(stage2) < WaterNet.HULL_KEEP + 1.0:
				continue
			cands.append([mid.distance_to(want2) + gap * 0.6, mid, axis, near, far, 
				stand2, stage2, gap, dc])
	cands.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
	for cd in cands:
		var mid: Vector2 = cd[1]
		var near: Vector2 = cd[3]
		var far: Vector2 = cd[4]
		var stand2: Vector2 = cd[5]
		var stage2: Vector2 = cd[6]
		var dc: float = cd[8]


		var crowded: = false
		for b in arena.bridges:
			if not is_instance_valid(b):
				continue
			if Vector2(b.origin.x, b.origin.z).distance_to(mid) < CLEAR_OF_CROSSING:
				crowded = true
				break
		if crowded:
			if dc < why_d:
				why = "TOO NEAR A CROSSING"
				why_d = dc
			continue
		if not _ground_clear(g, [near, far, stand2, stage2, mid]):
			if dc < why_d:
				why = "BLOCKED HERE"
				why_d = dc
			continue
		var axis: Vector2 = cd[2]
		return {"ok": true, "at": Vector3(mid.x, 0.0, mid.y), 
			"axis": Vector3(axis.x, 0.0, axis.y), 
			"near": Vector3(near.x, 0.0, near.y), "far": Vector3(far.x, 0.0, far.y), 
			"stand": Vector3(stand2.x, 0.0, stand2.y), 
			"stage": Vector3(stage2.x, 0.0, stage2.y), "gap": float(cd[7])}
	return {"ok": false, "why": why}






static var _crest_memo: = {}
static var _crest_net: = 0


static func _crests(w: WaterNet, ri: int, i: int, c: Vector2, acr: Vector2) -> Vector2:
	var id: = w.get_instance_id()
	if id != _crest_net:
		_crest_memo.clear()
		_crest_net = id
	var key: = ri * 65536 + i
	if _crest_memo.has(key):
		return _crest_memo[key]
	var cr: = Vector2(_crest(w, c, acr), _crest(w, c, - acr))
	_crest_memo[key] = cr
	return cr







func plan_at(want: Vector3) -> Dictionary:
	var s: = site_near(game, want, vehicle.global_position, SEARCH)
	if bool(s.get("ok", false)):
		s.stand = (s.near as Vector3) - (s.axis as Vector3) * (_nose + NOSE_GAP)
		return s
	var out: = square_across(game, want, vehicle.global_position)
	out["ok"] = false
	out["why"] = String(s.get("why", "NO SITE"))
	return out




static func square_across(g, want: Vector3, from: Vector3) -> Dictionary:
	var arena = g.get("arena") if g != null else null
	if arena == null or arena.water == null:
		return {}
	var want2: = Vector2(want.x, want.z)
	var best_d: = INF
	var c: = Vector2.ZERO
	var acr: = Vector2.ZERO
	for r: WaterNet.River in arena.water.rivers:
		for i in mini(r.pts.size(), r.dir.size()):
			var d: = r.pts[i].distance_squared_to(want2)
			if d < best_d:
				best_d = d
				c = r.pts[i]
				acr = r.dir[i].orthogonal().normalized()
	if best_d == INF:
		return {}
	if acr.dot(c - Vector2(from.x, from.z)) < 0.0:
		acr = - acr
	return {"at": Vector3(c.x, 0.0, c.y), "axis": Vector3(acr.x, 0.0, acr.y)}




func stand_frame(plan: Dictionary) -> Transform3D:
	var bridge: = Transform3D(Basis.looking_at(plan.axis, Vector3.UP), plan.at)
	return bridge * _centre().affine_inverse()




func ghost_parts() -> Array:
	var out: Array = []
	if _space == null:
		return out
	var inv: = _space.global_transform.affine_inverse()
	var stack: Array = [_space]
	while not stack.is_empty():
		var n: Node = stack.pop_back()


		if n == _near or n == _far or n is Skeleton3D:
			continue
		var mi: = n as MeshInstance3D
		if mi != null and mi.mesh != null and mi.skin == null and mi.is_visible_in_tree():
			out.append([mi.mesh, inv * mi.global_transform])
		for ch in n.get_children():
			stack.append(ch)
	return out




func status_words() -> String:
	match state:
		State.CARRY:
			return "BRIDGE ABOARD"
		State.GOING, State.CREEP:
			return "DRIVING TO THE RIVER TO LAY ITS BRIDGE"
		State.RELEASE:
			return "BRIDGE DOWN, BACKING OFF"
		State.EMPTY:
			return "NO BRIDGE, ANOTHER IS %d AT A DOCKS" % int(RELOAD_COST)
		State.RELOAD_GOING:
			return "GOING TO THE DOCKS FOR ANOTHER BRIDGE"
		State.RELOADING:
			return "TAKING ON A NEW BRIDGE"
	return "LAYING THE BRIDGE"





static func _crest(w: WaterNet, c: Vector2, dir: Vector2) -> float:
	var t: = 0.0


	var reach: = TankBridge.LENGTH
	var was_wet: = true


	var stride: = 2.0
	while t <= reach:
		var q: = c + dir * t
		var e: = w.edge_at(q)
		if e < 0.0 and not was_wet:
			return -1.0
		if e >= 0.0:
			was_wet = false
			if w.ground_y(q) >= WaterNet.LIP_Y - 0.004:
				var s: = maxf(t - stride + 0.5, 0.0)
				while s < t:
					var qs: = c + dir * s
					if w.edge_at(qs) >= 0.0 and w.ground_y(qs) >= WaterNet.LIP_Y - 0.004:
						return s
					s += 0.5
				return t
		t += stride
	return -1.0



static func _ground_clear(g, pts: Array) -> bool:
	var arena = g.get("arena")
	var sn = g.get("supply")
	for p: Vector2 in pts:
		var p3: = Vector3(p.x, 0.0, p.y)
		for b in arena.buildings:
			if not b.fallen and b.rect.grow(3.0).has_point(p):
				return false
		if sn != null:
			for f in sn.fobs:
				if is_instance_valid(f) and f.traffic_rect().grow(3.0).has_point(p):
					return false
			for fac in sn.facilities:
				if is_instance_valid(fac) and fac.footprint_rect().grow(3.0).has_point(p):
					return false
		if CapturePoints.ground_error(g, p3, 4.0) != "":
			return false
	return true




func net_pack(b: StreamPeerBuffer) -> void :
	b.put_u8(state)
	var len: = _phase_len(state)
	b.put_u8(clampi(roundi((phase_t / len if len > 0.0 else 0.0) * 255.0), 0, 255))


static func net_read(b: StreamPeerBuffer, into: Dictionary) -> void :
	into[&"bstate"] = b.get_u8()
	into[&"bk"] = float(b.get_u8()) / 255.0


func net_apply(a: Dictionary) -> void :
	var st: = int(a.get(&"bstate", state))
	if st != state:
		state = st
		if has_bridge():
			_build_halves()
	var len: = _phase_len(state)
	phase_t = float(a.get(&"bk", 0.0)) * len
	_apply_pose()



func net_tick(delta: float) -> void :
	if committed():
		var len: = _phase_len(state)
		phase_t = minf(phase_t + delta, len)
		_apply_pose()
