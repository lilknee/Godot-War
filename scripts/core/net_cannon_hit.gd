class_name NetCannonHit
extends NetPart




















enum Ev{HIT = 127}


const CANNON_HIT_FX: = preload("res://scripts/fx/cannon_hit_fx.gd")

static var stage: = UserArgs.args.has("--nettest-cannonhit")

static var drawn: = [0, 0]


const ROUNDS: = 36
const EVERY: = 0.35


var _t: = 4.0
var _staged: = false
var _bmp = null
var _tank = null
var _hind = null
var _hover: = Vector3.INF
var _clock: = 0.0
var _next: = 0.0
var _shot: = 0

var _fired: = [0, 0, 0]
var _quiet0: = 0
var _struck0: = 0
var _sent0: = [0, 0]


func event_range() -> Vector2i:
	return Vector2i(Ev.HIT, Ev.HIT)


func reset_host() -> void :
	_t = 4.0
	_staged = false
	_bmp = null
	_tank = null
	_hind = null
	_hover = Vector3.INF
	_clock = 0.0
	_next = 0.0
	_shot = 0
	_fired = [0, 0, 0]


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	var at: Vector3 = ev[1]
	b.put_float(at.x)
	b.put_float(at.y)
	b.put_float(at.z)
	for k in [2, 3]:
		var d: Vector3 = ev[k]
		d = d.normalized() if d.length_squared() > 1e-08 else Vector3.UP
		b.put_half(d.x)
		b.put_half(d.y)
		b.put_half(d.z)
	b.put_u8(clampi(int(round(float(ev[4]) * 100.0)), 0, 255))
	b.put_u8(1 if bool(ev[5]) else 0)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	var at: = Vector3(b.get_float(), b.get_float(), b.get_float())
	var d: = Vector3(b.get_half(), b.get_half(), b.get_half())
	var n: = Vector3(b.get_half(), b.get_half(), b.get_half())
	var size: = float(b.get_u8()) / 100.0
	var air: = b.get_u8() != 0
	return [code, at, d, n, size, air]


func apply_event(ev: Array) -> void :
	var at: Vector3 = ev[1]
	var air: = bool(ev[5])
	drawn[1 if air else 0] += 1
	if not CANNON_HIT_FX.on:
		return
	var deck: float = game._deck_under(at)
	CANNON_HIT_FX.of(game).hit(at, ev[2], ev[3], float(ev[4]), deck, air)






func host_physics(delta: float) -> void :
	if not stage or game.get("arena") == null or ng._test_reports < 1:
		return
	if not _staged:
		_t -= delta
		if _t <= 0.0:
			_staged = true
			_stage()
		return
	for v in [_bmp, _tank, _hind]:
		if v != null and is_instance_valid(v) and not v.dead:
			v.hp = 1000000.0
	if _hind != null and is_instance_valid(_hind) and not _hind.dead and _hover != Vector3.INF\
	and not _hind.heli.has_orders():
		_hind.heli.order_to(_hover)
	if _bmp == null or not is_instance_valid(_bmp) or _bmp.dead or _shot >= ROUNDS:
		return
	_clock += delta
	if _clock < _next:
		return
	_next = _clock + EVERY
	_fire(_shot % 3)
	_shot += 1


func _stage() -> void :
	var home: Vector3 = game._home(0)
	var inward: Vector3 = game._inward(0)
	var side: = Vector3(inward.z, 0.0, - inward.x)
	var at: Vector3 = game._free_vehicle_spot(home - inward * 10.0, [] as Array[Vector3])
	_tank = game.spawn_rts_vehicle(0, at, Vehicle.Kind.LEOPARD)
	if _tank == null:
		print("[netcannonhit] the staged Leopard could not be put down")
		return
	_tank.player = true
	_tank.hp = 1000000.0
	_bmp = game.spawn_rts_vehicle(1, game._free_vehicle_spot(at + inward * 60.0 + side * 12.0, [at] as Array[Vector3]), 
		Vehicle.Kind.BMP)
	if _bmp != null:
		_bmp.player = true
		_bmp.hp = 1000000.0
	_hover = at + side * 30.0 + inward * 15.0
	_hind = game.spawn_helicopter(0, _hover - inward * 40.0)
	if _hind != null:
		_hind.player = true
		_hind.hp = 1000000.0
		_hind.heli._look_t = 1000000000.0
		_hind.heli.target_hull = null
		_hind.heli.target_man = null
		_hind.heli.order_to(_hover)
	_quiet0 = CannonShell.quiet_misses
	_struck0 = ng.sent_struck
	_sent0 = CANNON_HIT_FX.net_sent.duplicate()
	print("[netcannonhit] staged a Leopard at %v, a BMP-3 of RED's 60 m out, a Hind to hover at %v" % [at, _hover])



func _fire(w: int) -> void :
	var from: Vector3 = (_bmp as Vehicle).global_position + Vector3.UP * 2.3
	var to: = Vector3.INF
	match w:
		0:
			if _tank != null and is_instance_valid(_tank):
				to = (_tank as Vehicle).global_position + Vector3.UP * 1.2
		_:
			if _hind != null and is_instance_valid(_hind) and not _hind.dead and AirTarget.alive(_hind):
				to = (_hind as Vehicle).air_centre()
				if w == 2:
					to += Vector3.DOWN * 7.0
	if to == Vector3.INF:
		return
	var sh: = CannonShell.new()
	sh.at_air = w != 0
	game.add_child(sh)
	sh.launch(game, _bmp, 1, from, (to - from).normalized())
	_fired[w] += 1


func test_report(r: Dictionary) -> void :
	r["cannonhit"] = {"drawn": drawn.duplicate(), "struck": ng.applied_struck}


func test_finish(last: Dictionary) -> int:
	var sent: Array = CANNON_HIT_FX.net_sent
	if not stage and int(sent[0]) + int(sent[1]) == 0:
		return 0
	var theirs: Dictionary = last.get("cannonhit", {})
	var drawn_j: Array = theirs.get("drawn", [0, 0])
	var struck_j: = int(theirs.get("struck", 0))
	var fails: = 0
	print("[netcannonhit] host fired %s [tank, Hind, short of the Hind]; hits sent %s [hull, air], struck blasts %d, short rounds ended quiet %d"
		%[_fired, sent, ng.sent_struck, CannonShell.quiet_misses - _quiet0])
	var names: = ["a hull", "an aircraft"]
	for k in 2:


		if not stage and int(sent[k]) == 0:
			continue

		var ok: = int(sent[k]) > 0 and int(drawn_j[k]) >= int(sent[k]) - 1
		print("[nettest] %s  the cannon's flash and fountain on %s drawn on the joiner: %d of %d sent" % [
			"PASS" if ok else "FAIL", names[k], int(drawn_j[k]), int(sent[k])])
		fails += 0 if ok else 1

	if stage or ng.sent_struck > 0:
		var ok_s: = ng.sent_struck > 0 and struck_j >= ng.sent_struck - 1
		print("[nettest] %s  the struck blasts (on the hull, on the aircraft, never on the ground) on the joiner: %d of %d sent"
			%["PASS" if ok_s else "FAIL", struck_j, ng.sent_struck])
		fails += 0 if ok_s else 1

	if stage:
		var quiet: = CannonShell.quiet_misses - _quiet0
		var ok_q: = int(_fired[2]) > 0 and quiet >= int(ceil(float(int(_fired[2])) * 0.6))
		print("[nettest] %s  the rounds laid on the Hind 7 m short of it ended quiet in the ground: %d of %d" % [
			"PASS" if ok_q else "FAIL", quiet, int(_fired[2])])
		fails += 0 if ok_q else 1
	return fails
