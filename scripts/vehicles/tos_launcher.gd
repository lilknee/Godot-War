class_name TosLauncher
extends GradLauncher















































static var enabled: = not UserArgs.args.has("--notos")

static var _model: Resource = null





static func warm_model(game: Node) -> void :
	if not _model_wanted():
		return
	var t0: = Time.get_ticks_usec()
	_model = load(Vehicle.TOS_SCENE)
	if game != null and game.get("_log"):
		print("[tos] the TOS-1A's model made ready in %.0f ms" % (float(Time.get_ticks_usec() - t0) / 1000.0))




static func warm_model_side_by_side(game: Node) -> void :
	if not _model_wanted():
		return
	var t0: = Time.get_ticks_usec()
	var got: Array = await LoadSlices.load_side_by_side(PackedStringArray([Vehicle.TOS_SCENE]))
	if not got.is_empty():
		_model = got[0]
	if game != null and game.get("_log"):
		print("[tos] the TOS-1A's model made ready in %.0f ms, side by side" % (float(Time.get_ticks_usec() - t0) / 1000.0))



static func _model_wanted() -> bool:
	if _model != null or not enabled or UserArgs.args.has("--nohullwarm"):
		return false
	var wanted: = false
	for t in 2:
		if Faction.fields(Game.faction_of(t), Vehicle.Kind.TOS):
			wanted = true
	return wanted and ResourceLoader.exists(Vehicle.TOS_SCENE)


const TOS_ROUNDS: = 24

const TOS_CADENCE: = 0.32



const FIRE_ORDER: = [16, 23, 17, 22, 18, 21, 19, 20, 8, 15, 9, 14, 10, 13, 11, 12, 
	0, 7, 1, 6, 2, 5, 3, 4]


const MAX_POINTS: = TOS_ROUNDS



const TOS_TRAVERSE_RATE: = deg_to_rad(30.0)
const TOS_ELEV_RATE: = deg_to_rad(13.0)

const TOS_TRAVERSE_LIMIT: = deg_to_rad(40.0)


const TOS_ELEV_MIN: = deg_to_rad(10.0)
const TOS_ELEV_MAX: = deg_to_rad(42.0)

const TOS_REST_ELEV: = 0.0






const REACH_K: = 0.65
const MIN_K: = 1.12


static func tos_min_range() -> float:
	return RtsSettings.i().grad_min_range * MIN_K


static func tos_lay_max() -> float:
	return maxf(RtsSettings.i().grad_max_range * REACH_K, tos_min_range() + 1.0)





static func tos_max_range() -> float:
	if IndirectReach.tos > 0.0:
		return IndirectReach.tos
	return tos_lay_max() * IndirectReach.k * SkirmishBalance.tos_reach_k()



const POINT_SHEAF: = 6.0
const TOS_SHEAF_MAX: = 40.0


const TOS_AIM_ERROR: = 0.022
const TOS_SPREAD_ERROR: = 0.034

const TOS_AIM_ERROR_NOW: = 0.05
const TOS_SPREAD_ERROR_NOW: = 0.045


static func aim_error() -> float:
	return TOS_AIM_ERROR_NOW if TosRocket.cut_again else TOS_AIM_ERROR


static func spread_error() -> float:
	return TOS_SPREAD_ERROR_NOW if TosRocket.cut_again else TOS_SPREAD_ERROR




const BOX_LEN: = 4.0
const TOS_BLAST_PUFFS: = 20
const TOS_BLAST_SIZE: = 2.4
const TOS_BLAST_SPEED: = 12.0
const TOS_TUBE_PUFFS: = 12
const TOS_TUBE_SIZE: = 1.9
const TOS_TUBE_SPEED: = 17.0
const TOS_GROUND_PUFFS: = 15
const TOS_GROUND_SIZE: = 3.4
const TOS_GROUND_SPEED: = 3.8
const TOS_GROUND_SEATS: = 5




const TOS_REARM_CRATES: = 10.0
const TOS_REARM_TIME: = 45.0




const TOS_AUTO_CLUSTER: = 4
const TOS_AUTO_GAP: = 24.0
const TOS_AUTO_POINTS: = 3
const TOS_AUTO_LOOK: = 5.0


const TOS_AUTO_EACH: = 3
const AROUND_R: = 7.0



var plan: Array = []
var _point: = 0

var last_plan: Array = []

var _turret_node: Node3D = null
var _box: Node3D = null
var _tubes: Array[Marker3D] = []
var _noses: MultiMeshInstance3D = null
var _shown: = -1
var _applied: = Vector2(INF, INF)

var _load_full: = -1.0

var _warm: = false
var _kept: = false


func setup(v: Vehicle, g: Node, turret: Node3D) -> void :
	veh = v
	game = g
	rounds = TOS_ROUNDS
	_yaw = 0.0
	_elev = TOS_REST_ELEV
	_want_yaw = 0.0
	_want_elev = TOS_REST_ELEV
	_turret_node = turret
	_box = turret.get_node_or_null("Launcher") as Node3D if turret != null else null
	if _box == null:
		push_warning("TOS has no Turret/Launcher -- re-run tools/bake_armour.gd -- --only=tos")
		return
	for k in TOS_ROUNDS:
		var m: = _box.get_node_or_null("Tube%02d" % k) as Marker3D
		if m == null:
			push_warning("TOS launcher has no Tube%02d -- re-run tools/bake_armour.gd" % k)
			_tubes.clear()
			break
		_tubes.append(m)
	_muzzle = _box.get_node_or_null("Muzzle") as Marker3D
	_build_noses()
	_apply_lay()

	_warm = true
	TosCookoff.warm(g)




func emptied() -> void :
	rounds = 0
	plan.clear()
	_sync_noses()
	cool()



func cool() -> void :
	if not _warm:
		return
	_warm = false
	_kept = true
	TosCookoff.cool()




func _process(_delta: float) -> void :
	if _kept or not _warm:
		set_process(false)
		return
	TosCookoff.keep()
	_kept = TosCookoff.kept()


func _exit_tree() -> void :
	cool()





func _build_noses() -> void :
	var round_node: = _box.get_node_or_null("Round") as Node3D
	if round_node == null or _tubes.size() != TOS_ROUNDS:
		return
	var tmpl: = round_node.get_node_or_null("Mesh") as MeshInstance3D
	if tmpl == null or tmpl.mesh == null:
		return
	var base: = round_node.transform * tmpl.transform
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = tmpl.mesh
	mm.instance_count = TOS_ROUNDS
	var t0: = _tubes[0].position
	var lo: = Vector3(INF, INF, INF)
	var hi: = - lo
	for j in TOS_ROUNDS:
		var tube: = _tubes[int(FIRE_ORDER[TOS_ROUNDS - 1 - j])]
		var xf: = Transform3D(base.basis, base.origin + (tube.position - t0))
		mm.set_instance_transform(j, xf)
		lo = lo.min(tube.position)
		hi = hi.max(tube.position)


	mm.custom_aabb = AABB(lo - Vector3.ONE * 0.35, hi - lo + Vector3.ONE * 0.7)
	_noses = MultiMeshInstance3D.new()
	_noses.name = "Noses"
	_noses.multimesh = mm
	_noses.material_override = tmpl.material_override
	if _noses.material_override == null and tmpl.mesh.get_surface_count() > 0:
		_noses.material_override = tmpl.get_active_material(0)
	_noses.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box.add_child(_noses)
	round_node.visible = false
	_sync_noses()




func _sync_noses() -> void :
	if _noses == null:
		return
	var n: = rounds
	if state == State.REARM_LOAD and _load_full > 0.0 and _rearm_t > 0.0:
		var done: = clampf(1.0 - _rearm_t / _load_full, 0.0, 1.0)
		n = rounds + int(floor(done * float(TOS_ROUNDS - rounds)))
	n = clampi(n, 0, TOS_ROUNDS)
	if n == _shown:
		return
	_shown = n
	_noses.multimesh.visible_instance_count = n







func fire_plan(points: Array) -> bool:
	if veh == null or veh.dead or rounds <= 0 or points.is_empty():
		return false
	if _topping:
		_end_topup()
	if state == State.REARM_DRIVE or state == State.REARM_LOAD:
		return false
	plan.clear()
	for i in points.size():
		if plan.size() >= mini(rounds, MAX_POINTS):
			break
		var p = points[i]
		if p is Vector3 and refusal(p) == "":
			plan.append({"at": p, "n": 1, "r": POINT_SHEAF, "k": i})
	return _begin_plan()





func fire_mission(at: Vector3, radius: float, count: = 0, _standing: = false) -> bool:
	if veh == null or veh.dead or rounds <= 0:
		return false
	if _topping:
		_end_topup()
	if state == State.REARM_DRIVE or state == State.REARM_LOAD:
		return false
	if refusal(at) != "":
		return false
	plan.clear()
	plan.append({"at": at, "n": mini(rounds, TOS_ROUNDS if count <= 0 else count), 
		"r": clampf(radius, POINT_SHEAF, TOS_SHEAF_MAX), "k": -1})
	return _begin_plan()


func _begin_plan() -> bool:
	if plan.is_empty():
		return false
	last_plan = []
	for p in plan:
		last_plan.append((p as Dictionary).duplicate())
	missions += 1
	_return_to = veh.global_position
	_point = 0
	veh.stop()
	_begin_point()
	salvo_started.emit(target, sheaf)
	return true



func _begin_point() -> void :
	var p: Dictionary = plan[_point]
	target = p.at
	sheaf = float(p.r)
	owed = int(p.n)
	var d: = _flat_range(target)
	var e: = error_range(d, tos_lay_max()) * aim_error()
	var a: = randf() * TAU
	_bias = Vector3(cos(a), 0.0, sin(a)) * randf() * e
	state = State.LAYING
	_solve_lay()




func restand(_at: Vector3, _r: float) -> void :
	pass


func refusal(at: Vector3) -> String:
	if veh == null or veh.dead:
		return "GONE"
	if (state == State.REARM_DRIVE or state == State.REARM_LOAD) and not _topping:
		return "RE-ARMING"
	if rounds <= 0:
		return "NO ROUNDS"
	var d: = _flat_range(at)
	if d < tos_min_range():
		return "TOO CLOSE"
	if d > tos_max_range():
		return "OUT OF RANGE"
	return ""


func full_rounds() -> int:
	return TOS_ROUNDS


func round_gap() -> float:
	return TOS_CADENCE


func min_sheaf() -> float:
	return POINT_SHEAF


func max_sheaf() -> float:
	return TOS_SHEAF_MAX


func reach_min() -> float:
	return tos_min_range()


func reach_max() -> float:
	return tos_max_range()


func label() -> String:
	return "%d/%d" % [rounds, TOS_ROUNDS]



func plan_left() -> int:
	if state != State.LAYING and state != State.FIRING:
		return 0
	var n: = owed
	for i in range(_point + 1, plan.size()):
		n += int((plan[i] as Dictionary).n)
	return n






func owed_to(k: int) -> int:
	if state != State.LAYING and state != State.FIRING or k < 0:
		return 0
	if k < plan.size() and int((plan[k] as Dictionary).get("k", -1)) == k:
		return int((plan[k] as Dictionary).n)
	for i in mini(k, plan.size()):
		var d: Dictionary = plan[i]
		if int(d.get("k", -1)) == k:
			return int(d.n)
	return 0



func on_point() -> int:
	if (state != State.LAYING and state != State.FIRING) or _point >= plan.size():
		return -1
	return int((plan[_point] as Dictionary).get("k", -1))




func _physics_process(delta: float) -> void :
	if veh == null or game == null or veh.dead or veh.net_puppet:
		return
	_lay_toward(delta)
	if state != State.REARM_LOAD:
		_load_full = -1.0
	match state:
		State.IDLE:
			_tick_tos_idle(delta)
		State.LAYING:
			if _laid():
				state = State.FIRING
				_shot_t = 0.0
		State.FIRING:
			_tick_tos_firing(delta)
		State.STOWING:
			_stow_t -= delta
			if _stow_t <= 0.0:
				_want_yaw = 0.0
				_want_elev = TOS_REST_ELEV
				state = State.IDLE
		State.REARM_DRIVE:
			_tick_rearm_drive(delta)
		State.REARM_LOAD:
			_tick_tos_load(delta)
			_sync_noses()


func _tick_tos_idle(delta: float) -> void :
	_rest_t = maxf(0.0, _rest_t - delta)
	if rounds <= 0:
		_begin_rearm()
		return

	if _truck_topup(delta, TOS_ROUNDS, TOS_REARM_TIME):
		return


	if IndirectReach.waits(veh.team, veh.force, veh.player):
		return
	_look_t -= delta
	if _look_t > 0.0 or _rest_t > 0.0:
		return
	_look_t = TOS_AUTO_LOOK
	var pts: = auto_plan()
	if not pts.is_empty():
		fire_plan(pts)


func _tick_tos_firing(delta: float) -> void :

	if veh.has_orders():
		_end_tos_salvo()
		return
	_shot_t -= delta
	if _shot_t > 0.0:
		return
	_shot_t = TOS_CADENCE

	if _mask_holds(TOS_CADENCE):
		if _mask_gave_up():
			_end_tos_salvo()
		return
	if not _fire_tos():

		owed = 0
	else:
		owed -= 1
		rounds -= 1
		_sync_noses()

	if _point < plan.size():
		(plan[_point] as Dictionary).n = owed
	if rounds <= 0:
		_end_tos_salvo()
		return
	if owed <= 0:
		_point += 1
		if _point >= plan.size():
			_end_tos_salvo()
			return
		_begin_point()



func _centre_vel() -> Vector3:
	var from: = _tube_point()
	var elev: = GradRocket.elevation_for(_flat_range(target), tos_min_range(), tos_lay_max(), 
		TOS_ELEV_MIN, TOS_ELEV_MAX)
	return GradRocket.solve(from, target, elev)


func _end_tos_salvo() -> void :
	owed = 0
	masked_now = false
	_mask_t = 0.0
	plan.clear()
	veh.face_dir = Vector3.INF
	_rest_t = AUTO_REST
	salvo_finished.emit()
	if rounds <= 0:
		_begin_rearm()
		return
	state = State.STOWING
	_stow_t = STOW_DELAY


func _begin_rearm() -> void :
	super._begin_rearm()
	plan.clear()
	_want_yaw = 0.0
	_want_elev = TOS_REST_ELEV




func _tick_tos_load(delta: float) -> void :
	if _load_full < 0.0:
		if not _topping:
			_rearm_t = TOS_REARM_TIME
		_load_full = maxf(_rearm_t, 0.01)
	if _truck != null or _topping:
		_load_off_truck(delta, TOS_REARM_CRATES, TOS_ROUNDS)
		return
	var f: = _nearest_fob()
	if f != null and not f.reload_turn(self, TOS_REARM_CRATES):
		_rearm_t = TOS_REARM_TIME
		return
	_rearm_t -= delta
	if _rearm_t > 0.0:
		return
	if f != null:
		f.deliver( - TOS_REARM_CRATES)
		f.leave_reload_line(self)
	rounds = TOS_ROUNDS
	rearms += 1
	_rest_t = AUTO_REST
	state = State.IDLE
	if game.has_method("on_sound"):
		game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)
	_head_back()







func _solve_lay() -> void :
	var from: = veh.global_position
	var to: = target + _bias
	var flat: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	if flat.length_squared() < 0.01:
		return
	var world: = atan2( - flat.x, - flat.z)
	var off: = wrapf(world - veh.global_rotation.y, - PI, PI)
	if absf(off) > TOS_TRAVERSE_LIMIT:

		if veh.pit != null and is_instance_valid(veh.pit) and veh.pit_state != Vehicle.PitState.LEAVING:
			veh.leave_pit(Vector3.INF)
		veh.face_dir = flat.normalized()
		off = clampf(off, - TOS_TRAVERSE_LIMIT, TOS_TRAVERSE_LIMIT)
	else:
		veh.face_dir = Vector3.INF
	_want_yaw = off
	var elev: = GradRocket.elevation_for(flat.length(), tos_min_range(), tos_lay_max(), 
		TOS_ELEV_MIN, TOS_ELEV_MAX)
	_want_elev = clampf(elev, TOS_ELEV_MIN, TOS_ELEV_MAX)


func _lay_toward(delta: float) -> void :
	if state == State.LAYING or state == State.FIRING:
		_solve_lay()
	var ye: = wrapf(_want_yaw - _yaw, - PI, PI)
	_yaw = wrapf(_yaw + clampf(ye, - TOS_TRAVERSE_RATE * delta, TOS_TRAVERSE_RATE * delta), 
		- PI, PI)
	_elev = move_toward(_elev, _want_elev, TOS_ELEV_RATE * delta)
	_apply_lay()





func _apply_lay() -> void :
	var now: = Vector2(_yaw, _elev)
	if now == _applied:
		return
	_applied = now
	if _turret_node != null:
		_turret_node.rotation.y = _yaw
	if _box != null:
		_box.rotation.x = _elev
	_net_back(_elev - TOS_REST_ELEV)






func _aim_tos() -> Vector3:
	var a: = randf() * TAU
	var r: = sqrt(randf()) * sheaf
	var spot: = target + _bias + Vector3(cos(a) * r, 0.0, sin(a) * r)
	var e: = error_range(_flat_range(spot), tos_lay_max()) * spread_error()
	var a2: = randf() * TAU
	spot += Vector3(cos(a2), 0.0, sin(a2)) * randf() * e
	spot.y = _ground_y(spot)
	return spot


func _fire_tos() -> bool:
	var from: = _tube_point()
	var to: = _aim_tos()
	var d: = _flat_range(to)
	if d > tos_max_range() + sheaf + 10.0:
		return false
	var elev: = GradRocket.elevation_for(d, tos_min_range(), tos_lay_max(), 
		TOS_ELEV_MIN, TOS_ELEV_MAX)
	var vel: = GradRocket.solve(from, to, elev)
	if vel == Vector3.ZERO:
		return false
	var r: = TosRocket.new()
	game.add_child(r)
	r.launch(game, veh, veh.team, from, vel)
	fired += 1
	last_shot = {"from": from, "to": to, "vel": vel, "ms": SimClock.ms(), 
		"tof": GradRocket.paced_flight(vel, from.y - to.y)}
	if "rockets_fired" in game:
		game.rockets_fired += 1
	_launch_fx(from, vel.normalized())
	return true




func _launch_fx(from: Vector3, bore: Vector3) -> void :
	game.gun_flash(from, bore, 2.6)
	game.flash_light(from, Color(1.0, 0.72, 0.36), 9.0)


	if not Net.puppet():
		game.on_sound(null, veh.global_position, Game.Sfx.TOS_LAUNCH)
	_tos_blast(from, bore)



func _tube_point() -> Vector3:
	if _tubes.size() != TOS_ROUNDS:
		return veh.global_position + Vector3.UP * 2.6
	var k: = clampi(TOS_ROUNDS - rounds, 0, TOS_ROUNDS - 1)
	return _tubes[int(FIRE_ORDER[k])].global_position





func _tos_blast(from: Vector3, bore: Vector3) -> void :
	if not game.has_method("spawn_gun_smoke"):
		return
	var back: = - bore
	game.spawn_gun_smoke(from + back * BOX_LEN, back, TOS_BLAST_PUFFS, TOS_BLAST_SIZE, 
		TOS_BLAST_SPEED, BLAST_TINT)
	game.spawn_gun_smoke(from, bore, TOS_TUBE_PUFFS, TOS_TUBE_SIZE, TOS_TUBE_SPEED, BLAST_TINT)
	var flat: = Vector3(back.x, 0.0, back.z)
	flat = flat.normalized() if flat.length_squared() > 0.001 else veh.global_basis.z
	var p: = veh.global_position
	var seat: = Vector3(p.x, p.y + 0.3, p.z) + flat * (Vehicle.HULL[Vehicle.Kind.TOS].z * 0.45)
	for k in TOS_GROUND_SEATS:
		var f: = float(k)
		var fade: = f / float(maxi(TOS_GROUND_SEATS - 1, 1))
		game.spawn_gun_smoke(seat + flat * (0.6 + f * 2.8), 
			(flat + Vector3.UP * 0.22).normalized(), TOS_GROUND_PUFFS, 
			TOS_GROUND_SIZE * (1.0 - fade * 0.42), TOS_GROUND_SPEED * (1.0 - fade * 0.4), 
			BLAST_GROUND_TINT)







func net_fired(from: Vector3, vel: Vector3) -> void :
	if veh == null or game == null:
		return
	_launch_fx(from, vel.normalized() if vel.length_squared() > 1e-06 else Vector3.UP)




func net_rounds(n: int) -> void :
	rounds = clampi(n, 0, TOS_ROUNDS)
	_sync_noses()












func auto_plan() -> Array:
	var out: Array = []
	if game == null or game.get("soldiers") == null:
		return out

	var targets: Array = []
	if rounds > reserve_rounds:
		var lo: = tos_min_range()
		var hi: = tos_max_range()

		var pool: Array[Soldier] = []
		for s: Soldier in game.soldiers:
			if s.team == veh.team or s.dead or s.surrendered or s.stowed() or s.below\
			or s.concealed:
				continue
			var d: = _flat_range(s.global_position)
			if d >= lo - 12.0 and d <= hi + 12.0:
				pool.append(s)
		var knots: Array = []
		for s in pool:
			var d: = _flat_range(s.global_position)
			if d < lo or d > hi:
				continue
			var n: = 0
			for o in pool:
				if o.global_position.distance_squared_to(s.global_position) < 144.0:
					n += 1
			if n >= TOS_AUTO_CLUSTER:
				knots.append([n, s.global_position])
		knots.sort_custom( func(a, b) -> bool: return int(a[0]) > int(b[0]))

		for k in knots:
			var at: Vector3 = k[1]
			var clear: = true
			for t in targets:
				if (t[0] as Vector3).distance_to(at) < TOS_AUTO_GAP:
					clear = false
					break
			if not clear or not _known(at, 0.0)\
			or Surrender.holds_fire(game, veh.team, at, TosRocket.T_LETHAL + AROUND_R + 12.0):
				continue
			targets.append([at, clampi(int(k[0]) / TOS_AUTO_CLUSTER, 1, TOS_AUTO_EACH)])
			if targets.size() >= TOS_AUTO_POINTS:
				break
	if targets.is_empty():
		var fixed: = _tos_fixed()
		if fixed != Vector3.INF:
			targets.append([fixed, TOS_AUTO_EACH])
	for t in targets:
		out.append_array(around(t[0], int(t[1])))
	return out




static func around(at: Vector3, n: int, r: = AROUND_R) -> Array:
	var out: Array = [at]
	for i in range(1, n):
		var a: = 0.6 + TAU * float(i - 1) / float(maxi(n - 1, 1))
		out.append(at + Vector3(cos(a), 0.0, sin(a)) * r)
	return out




func _tos_fixed() -> Vector3:
	var net = game.get("supply")
	if net == null:
		return Vector3.INF
	var lo: = tos_min_range()
	var hi: = tos_max_range()
	var spots: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team != veh.team and f.built\
		and not f.being_taken_by(veh.team):
			spots.append(f.global_position)
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team != veh.team and fac.built:
			spots.append(fac.global_position)
	for op in Outpost.live:
		if OutpostFight.gun_target(game, op, veh.team):
			spots.append(op.centre)
	for at: Vector3 in spots:
		var d: = _flat_range(at)
		if d < lo or d > hi or not _known(at, STRUCT_PAD):
			continue
		if Surrender.holds_fire(game, veh.team, at, TosRocket.T_LETHAL + AROUND_R + 10.0):
			continue
		return at
	return Vector3.INF
