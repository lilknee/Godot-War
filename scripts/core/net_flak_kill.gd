class_name NetFlakKill
extends NetPart






















enum Ev{KILL = 126}


const FLAK_INTERCEPT: = preload("res://scripts/weapons/flak_intercept.gd")

static var stage: = UserArgs.args.has("--nettest-flakprey")


static var seen: = [0, 0, 0]
static var ended: = [0, 0, 0]


var _t: = 5.0
var _staged: = false
var _gun = null
var _bmp = null
var _tank = null
var _clock: = 0.0
var _next: = [3.0, 1.5, 2.2]
var _fired: = [0, 0, 0]


func event_range() -> Vector2i:
	return Vector2i(Ev.KILL, Ev.KILL)


func reset_host() -> void :
	_t = 5.0
	_staged = false
	_gun = null
	_bmp = null
	_tank = null
	_clock = 0.0
	_next = [3.0, 1.5, 2.2]
	_fired = [0, 0, 0]


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	b.put_u32(int(ev[1]))
	b.put_u8(int(ev[2]))
	var at: Vector3 = ev[3]
	b.put_float(at.x)
	b.put_float(at.y)
	b.put_float(at.z)
	var d: Vector3 = ev[4]
	d = d.normalized() if d.length_squared() > 1e-08 else Vector3.DOWN
	b.put_half(d.x)
	b.put_half(d.y)
	b.put_half(d.z)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	var id: = b.get_u32()
	var what: = b.get_u8()
	var at: = Vector3(b.get_float(), b.get_float(), b.get_float())
	var d: = Vector3(b.get_half(), b.get_half(), b.get_half())
	return [code, id, what, at, d]


func apply_event(ev: Array) -> void :

	var what: = clampi(int(ev[2]) & 15, 0, 2)
	var take: = (int(ev[2]) >> 4) & 15
	seen[what] += 1
	if FLAK_INTERCEPT.net_kill(game, what, ev[3], ev[4], take) and what != FLAK_INTERCEPT.What.DRONE:
		ended[what] += 1
	var v = ng.obj(int(ev[1]))
	if v is Vehicle and is_instance_valid(v) and (v as Vehicle).aad is FlakGuns:
		((v as Vehicle).aad as FlakGuns).prey_kills += 1






func host_physics(delta: float) -> void :
	if not stage or game.get("arena") == null or (game.soldiers as Array).is_empty():
		return
	if not _staged:
		_t -= delta
		if _t <= 0.0:
			_staged = true
			_stage()
		return
	if _gun == null or not is_instance_valid(_gun) or _gun.dead:
		return
	_gun.hp = 1000000.0
	if _tank != null and is_instance_valid(_tank):
		_tank.hp = 1000000.0
	if _bmp != null and is_instance_valid(_bmp):
		_bmp.hp = 1000000.0
	var guns = (_gun as Vehicle).aad
	if guns is FlakGuns:
		(guns as FlakGuns).rounds = (guns as FlakGuns).max_rounds
	_clock += delta
	for w in 3:
		if _clock >= float(_next[w]):
			_next[w] = _clock + [7.0, 2.6, 4.5][w]
			_send(w)


func _stage() -> void :
	var home: Vector3 = game._home(0)
	var inward: Vector3 = game._inward(0)
	var at: Vector3 = game._free_vehicle_spot(home - inward * 10.0, [] as Array[Vector3])
	_gun = game.spawn_rts_vehicle(0, at, Vehicle.Kind.SAM)
	if _gun == null:
		print("[netflakprey] the staged Gepard could not be put down")
		return
	_gun.player = true
	_gun.hp = 1000000.0
	var side: = Vector3(inward.z, 0.0, - inward.x)
	_tank = game.spawn_rts_vehicle(0, game._free_vehicle_spot(at + side * 22.0, [at] as Array[Vector3]), 
		Vehicle.Kind.LEOPARD)
	if _tank != null:
		_tank.player = true
		_tank.hp = 1000000.0
	_bmp = game.spawn_rts_vehicle(1, game._free_vehicle_spot(at + inward * 150.0 + side * 40.0, 
		[at] as Array[Vector3]), Vehicle.Kind.BMP)
	if _bmp != null:
		_bmp.player = true
		_bmp.hp = 1000000.0
	print("[netflakprey] staged a Gepard at %v, a tank beside it, a BMP-3 150 m out" % at)




func _send(w: int) -> void :
	if _gun == null or not is_instance_valid(_gun):
		return
	var here: Vector3 = (_gun as Vehicle).global_position
	var inward: Vector3 = game._inward(0)
	var side: = Vector3(inward.z, 0.0, - inward.x)
	var tank_at: Vector3 = (_tank as Vehicle).global_position if _tank != null and is_instance_valid(_tank) else here
	match w:
		0:
			var a: = randf_range(-0.7, 0.7)
			var out: = (inward * cos(a) + side * sin(a)).normalized()
			var from: = here + out * 170.0
			from.y = game._deck_under(from + Vector3.UP * 40.0) + 11.0
			var d: = FPVDrone.new()
			game.add_child(d)
			d.launch(game, null, 1, from, tank_at, 11.0, _tank as Node3D)
			d.state = FPVDrone.State.TRANSIT
			game.register_drone(d)
		1:
			var to: = here + side * randf_range(-45.0, 45.0) + inward * randf_range(-30.0, 40.0)
			to.y = game._deck_under(to + Vector3.UP * 30.0)
			var from: = here + inward * 175.0 + side * randf_range(-30.0, 30.0)
			from.y = game._deck_under(from + Vector3.UP * 30.0) + 2.5
			var vel: = GradRocket.solve(from, to, deg_to_rad(40.0))
			if vel == Vector3.ZERO:
				return

			var r: GradRocket = TosRocket.new() if FLAK_INTERCEPT.tos_on and _fired[1] %2 == 1 else GradRocket.new()
			game.add_child(r)
			r.launch(game, null, 1, from, vel)
		2:
			if _bmp == null or not is_instance_valid(_bmp):
				return
			var from: Vector3 = (_bmp as Vehicle).global_position + Vector3.UP * 2.4
			var to: = tank_at + Vector3.UP * 1.2
			var r: = Rocket.new()
			r.armour = Vehicle.TOW_ARMOUR
			game.add_child(r)
			r.launch(game, _bmp, 1, from, Rocket.aim_dir(from, to, true), from.distance_to(to))
	_fired[w] += 1


func test_report(r: Dictionary) -> void :
	r["flakprey"] = {"seen": seen.duplicate(), "ended": ended.duplicate()}


func test_finish(last: Dictionary) -> int:
	var sent: Array = FLAK_INTERCEPT.net_sent
	if not stage and int(sent[0]) + int(sent[1]) + int(sent[2]) == 0:
		return 0
	var theirs: Dictionary = last.get("flakprey", {})
	var seen_j: Array = theirs.get("seen", [0, 0, 0])
	var ended_j: Array = theirs.get("ended", [0, 0, 0])
	var fails: = 0
	var names: = ["drones", "Grad rockets", "TOWs"]
	print("[netflakprey] host sent %s at the Gepard, it shot down %s" % [_fired, sent])
	for w in 3:

		var ok_k: = int(sent[w]) > 0 and int(seen_j[w]) >= int(sent[w]) - 1
		print("[nettest] %s  the Gepard's kills of %s on the joiner: %d of %d sent" % [
			"PASS" if ok_k else "FAIL", names[w], int(seen_j[w]), int(sent[w])])
		fails += 0 if ok_k else 1

	for w in [1, 2]:
		var ok_e: = int(seen_j[w]) > 0 and int(ended_j[w]) >= int(ceil(float(int(seen_j[w])) * 0.8))
		print("[nettest] %s  ...the joiner's own copies of those %s ended at the burst: %d of %d" % [
			"PASS" if ok_e else "FAIL", names[w], int(ended_j[w]), int(seen_j[w])])
		fails += 0 if ok_e else 1
	return fails
