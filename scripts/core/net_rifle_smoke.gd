class_name NetRifleSmoke
extends NetPart












var _stage: = UserArgs.args.has("--nettest-riflesmoke")




var _vstage: = UserArgs.args.has("--nettest-vehiclesmoke")
var _hull: Vehicle = null
var _vfired: = 0
var _vnext: = 0
var _men: Array[Soldier] = []
var _fired: = 0
var _join_t0: = -1
var _cam_next: = 0



func _first_man() -> Soldier:
	var best: Soldier = null
	var best_id: = 1 << 62
	for o in game.soldiers:
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s == null or s.dead or s.downed or s.below or s.stowed() or s.on_hull:
			continue
		var id: = ng.id_of(s)
		if id >= 0 and id < best_id:
			best_id = id
			best = s
	return best


func host_physics(_delta: float) -> void :
	if _vstage and ng._test_t0 >= 0:
		_stage_vehicle()
	if not _stage or ng._test_t0 < 0:
		return
	var el: = Time.get_ticks_msec() - ng._test_t0
	if el < 6000 or el > 16000:
		return
	if _men.is_empty():
		var first: = _first_man()
		if first == null:
			return
		var near: Array = []
		for o in game.soldiers:
			if not is_instance_valid(o):
				continue
			var s: = o as Soldier
			if s == null or s.dead or s.downed or s.below or s.stowed() or s.on_hull or s.on_gun != null\
			or s.global_position.distance_to(first.global_position) > 25.0:
				continue
			near.append([ng.id_of(s), s])
		near.sort_custom( func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
		for e: Array in near:
			if _men.size() >= 3:
				break
			_men.append(e[1])
		print("[nettest] host: %d men fire for the rifle smoke, the first at %s" % [_men.size(), first.global_position])
	for s in _men:
		if not is_instance_valid(s) or s.dead or s.downed:
			continue
		if s.ammo < 8:
			s.ammo = s.cls.mag_size
		var before: = s.ammo
		var fwd: = - s.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() < 0.01:
			fwd = Vector3.FORWARD
		s.fire_at(s.global_position + fwd.normalized() * 40.0 + Vector3.UP * 1.4, 0.3)
		if s.ammo < before:
			_fired += 1



func _stage_vehicle() -> void :
	var now: = Time.get_ticks_msec()
	var el: = now - ng._test_t0
	if el < 6000 or el > 16000 or now < _vnext:
		return
	if _hull == null:
		var first: = _first_man()
		if first == null:
			return
		var at: Vector3 = game._free_vehicle_spot(first.global_position + Vector3(6.0, 0.0, 6.0), [])
		_hull = Vehicle.new()
		_hull.name = "NetTestBradley"
		game.add_child(_hull)
		_hull.setup(game, Vehicle.Kind.BRADLEY, first.team, at, Vector3(0.707, 0.0, -0.707))
		game.vehicles.append(_hull)
		print("[nettest] host: a Bradley fires for the vehicles' smoke at %s" % at)
		_vnext = now + 1500
		return
	if not is_instance_valid(_hull) or _hull._mg == null:
		return

	var b: = (_vfired / 4) % 4
	_hull._mg_yaw = deg_to_rad(90.0 * float(b))
	_hull._mg.rotation.y = _hull._mg_yaw
	var m: = _hull._mg_muzzle
	var o: Vector3 = m.global_position if m != null else _hull.global_position + Vector3.UP * 2.2
	var fwd: Vector3 = - m.global_transform.basis.z if m != null else Vector3.FORWARD
	_hull._mg_cd = 0.0
	_hull._ifv_fire(o + fwd * 60.0)
	_vfired += 1
	_vnext = now + (250 if _vfired % 4 != 0 else 1200)


func client_physics(_rt: int) -> void :
	if not _stage and not _vstage:
		return
	var now: = Time.get_ticks_msec()
	if _join_t0 < 0:
		_join_t0 = now
	if now - _join_t0 < 3000 or now - _join_t0 > 40000 or now < _cam_next:
		return
	_cam_next = now + 500
	var first: = _first_man()
	if first == null:
		return
	game._zoom_to = 20.0
	game._cam_zoom = 20.0
	game.look_at_ground(first.global_position)
	game._apply_camera()


func test_report(r: Dictionary) -> void :
	r["rifle_smoke"] = RifleBlastFX.test_line(game)


func test_finish(last: Dictionary) -> int:
	var here: = RifleBlastFX.test_line(game)
	var there: Array = last.get("rifle_smoke", [])
	var shots: = int(last.get("shots", 0))
	var drawn: = int(there[0]) if not there.is_empty() else -1
	var dealt: Array = there.slice(2) if there.size() > 2 else []
	var every: = not dealt.is_empty()
	for v: Variant in dealt:
		if int(v) <= 0:
			every = false
	var ok: = true
	if _vstage:
		ok = not here.is_empty() and not there.is_empty() and _vfired >= 8 and drawn >= 6
	elif _stage:
		ok = not here.is_empty() and not there.is_empty() and _fired >= 10 and drawn >= 5 and (drawn < 8 or every)
	elif not here.is_empty():


		ok = not there.is_empty() and (drawn > 0 or shots < 100)
	print("[nettest] %s  THE RIFLE'S OWN SMOKE: the joiner drew %s puffs off %d rounds it replayed, its bag dealt %s%s; the host %s" % [
		"PASS" if ok else "FAIL", str(drawn) if drawn >= 0 else "no batch,", shots, str(dealt), 
		(" (the host's staged men fired %d)" % _fired if _stage else "")
			+ (" (the host's staged Bradley fired %d)" % _vfired if _vstage else ""), 
		"drew %d" % int(here[0]) if not here.is_empty() else "has no batch"])
	return 0 if ok else 1
