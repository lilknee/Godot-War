class_name NetFlak
extends NetPart



















const EV: = 255

static var stage: = UserArgs.args.has("--nettest-flak") or UserArgs.args.has("--nettest-flakground")


static var ground_stage: = UserArgs.args.has("--nettest-flakground")


static var sent: = 0
static var seen: = 0
static var live_rounds: = 0

var _t: = 5.0
var _staged: = false
var _gun = null
var _hind = null

var _hover: = Vector3.INF


func event_range() -> Vector2i:
	return Vector2i(EV, EV)


func reset_host() -> void :
	_t = 5.0
	_staged = false
	_gun = null
	_hind = null



static func count_round(g: Node) -> void :
	if not Net.tells() or g == null:
		return
	var ng = g.get("net_game")
	if ng != null and ng.is_live():
		live_rounds += 1



static func burst(g: Node, v: Vehicle, n0: int, n1: int, seed: int, cd1: float) -> void :
	if g == null or v == null or not Net.tells():
		return
	var ng = g.get("net_game")
	if ng == null or not ng.is_live():
		return
	var id: int = ng.assign_id(v)
	if id == 0:
		return
	ng.rec([EV, id, clampi(n0, 0, 255), clampi(n1, 0, 255), seed, cd1])
	sent += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	b.put_u32(int(ev[1]))
	b.put_u8(int(ev[2]))
	b.put_u8(int(ev[3]))
	b.put_u32(int(ev[4]) & 4294967295)
	b.put_half(float(ev[5]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	return [code, b.get_u32(), b.get_u8(), b.get_u8(), b.get_u32(), b.get_half()]


func apply_event(ev: Array) -> void :
	var v = ng.obj(int(ev[1]))
	if v == null or not is_instance_valid(v) or not (v is Vehicle):
		return
	var guns = (v as Vehicle).aad
	if guns is FlakGuns:
		(guns as FlakGuns).net_burst(int(ev[2]), int(ev[3]), int(ev[4]), float(ev[5]))
		seen += 1





func host_physics(delta: float) -> void :
	if not stage or game.get("arena") == null or (game.soldiers as Array).is_empty():
		return
	if _staged:
		if _hind != null and is_instance_valid(_hind) and not _hind.dead:
			_hind.hp = 1000000.0


			if _hover != Vector3.INF and not _hind.heli.has_orders():
				_hind.heli.order_to(_hover)
		return
	_t -= delta
	if _t > 0.0:
		return
	_staged = true
	var home: Vector3 = game._home(0)
	var inward: Vector3 = game._inward(0)
	var at: Vector3 = game._free_vehicle_spot(home - inward * 10.0, [] as Array[Vector3])
	_gun = game.spawn_rts_vehicle(0, at, Vehicle.Kind.SAM)
	if _gun == null:
		print("[netflak] the staged Gepard could not be put down")
		return
	_gun.player = true
	_gun.hp = 1000000.0
	if ground_stage:
		var men_at: Vector3 = _clear_spot(at, inward)
		game.spawn_squad_card(1, men_at, CommandLayer.Tool.SQ_RIFLES)
		for s in game.soldiers:
			if is_instance_valid(s) and s.team == 1 and not s.dead and s.global_position.distance_to(men_at) < 25.0\
			and s.brain != null:
				s.brain.suspended = true
		print("[netflak] staged a Gepard at %v and a section of RED's held at %v" % [at, men_at])
		return
	var hover: Vector3 = at + inward * 130.0
	_hover = hover
	_hind = game.spawn_helicopter(1, hover + inward * 60.0)
	if _hind != null:
		_hind.player = true
		_hind.hp = 1000000.0
		_hind.heli._look_t = 1000000000.0
		_hind.heli.target_hull = null
		_hind.heli.target_man = null
		_hind.heli.order_to(hover)
	print("[netflak] staged a Gepard at %v and a Hind to hover at %v" % [at, hover])





func _clear_spot(at: Vector3, inward: Vector3) -> Vector3:
	var space: = game.get_world_3d().direct_space_state
	var eye: Vector3 = at + Vector3.UP * 3.2
	for deg: float in [0.0, 30.0, -30.0, 60.0, -60.0, 90.0, -90.0, 120.0, -120.0, 150.0, -150.0, 180.0]:
		var p: Vector3 = game._free_spot(at + inward.rotated(Vector3.UP, deg_to_rad(deg)) * 60.0)
		var q: = PhysicsRayQueryParameters3D.create(eye, p + Vector3.UP * 1.2)
		q.exclude = [_gun.get_rid()]
		if space.intersect_ray(q).is_empty():
			return p
	return game._free_spot(at + inward * 60.0)


func test_report(r: Dictionary) -> void :
	var drawn: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and v.aad is FlakGuns:
			drawn += (v.aad as FlakGuns).cosmetic_rounds()
	r["flak"] = {"seen": seen, "drawn": drawn}


func test_finish(last: Dictionary) -> int:
	if not stage and sent == 0:
		return 0
	var theirs: Dictionary = last.get("flak", {})
	var fired: = live_rounds
	var seen_j: = int(theirs.get("seen", 0))
	var drawn_j: = int(theirs.get("drawn", 0))
	var fails: = 0

	var ok_b: = sent > 0 and seen_j >= sent - 2
	print("[nettest] %s  the Gepard's bursts on the joiner: %d of %d sent" % [
		"PASS" if ok_b else "FAIL", seen_j, sent])
	fails += 0 if ok_b else 1


	var ok_r: = fired > 0 and drawn_j >= int(float(fired) * 0.85) - 30 and drawn_j <= fired + 30
	print("[nettest] %s  the Gepard's rounds drawn on the joiner: %d for the host's %d fired while it was in" % [
		"PASS" if ok_r else "FAIL", drawn_j, fired])
	fails += 0 if ok_r else 1
	return fails
