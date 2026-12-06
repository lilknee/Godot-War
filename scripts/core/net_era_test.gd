class_name NetEraTest
extends NetPart





















static var stage: = UserArgs.args.has("--nettest-era")

const STAGE_AFTER: = 3.0
const EVERY: = 2.2

const ROUNDS: = [[2, 12.0, false], [12, -18.0, false], [8, 20.0, true], [1, 0.0, false], 
	[9, 25.0, false], [5, -10.0, true]]


const ROUNDS2: = [[Vector2(0.5, 0.6), 8.0, false], [Vector2(0.2, 0.25), -12.0, true], 
	[Vector2(0.8, 0.6), 15.0, false]]

const SECOND: = [[1, Vehicle.Kind.BMP], [0, Vehicle.Kind.BRADLEY], [1, Vehicle.Kind.BTR], [0, Vehicle.Kind.LEOPARD]]

var _t: = STAGE_AFTER
var _fired: = 0
var _tank = null
var _fired2: = 0
var _second = null
var _why: = ""


func host_physics(delta: float) -> void :
	if not stage or _fired2 >= ROUNDS2.size() or ng._test_reports < 1 or game.get("arena") == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = EVERY
	if _fired >= ROUNDS.size():
		_second_round()
		return
	if _tank == null or not is_instance_valid(_tank) or _tank.dead:
		_tank = _stage_tank()
		if _tank == null:
			_fired = ROUNDS.size()
			return
		_t = 1.0
		return
	var v: Vehicle = _tank
	var h: Array = ROUNDS[_fired]
	v.hp = v.max_hp()
	v._deflections = -12
	var block: int = h[0]
	var target: Vector3 = ReactiveArmour.in_world(v, block)[0]
	var nose: = - v.global_transform.basis.z
	nose.y = 0.0
	nose = nose.normalized().rotated(Vector3.UP, deg_to_rad(float(h[1])))
	var from: = target + nose * 30.0 + Vector3.UP * 1.2
	var d: = (target - from).normalized()
	var enemy: = 1 - v.team
	if h[2]:
		var rk: = Rocket.new()
		game.add_child(rk)
		rk.launch(game, null, enemy, from, d, from.distance_to(target))
	else:
		var sh: = Shell.new()
		game.add_child(sh)
		sh.launch(game, null, enemy, from, d)
	_fired += 1
	print("[nettest] host: round %d of %d (%s) into the T-90's %s" % [_fired, ROUNDS.size(), 
		"rocket" if h[2] else "shell", "block %d" % block])



func _second_round() -> void :
	if _second == null or not is_instance_valid(_second) or _second.dead:
		_second = _stage_second()
		if _second == null:
			_fired2 = ROUNDS2.size()
		else:
			_t = 1.0
		return
	var v: Vehicle = _second
	var h: Array = ROUNDS2[_fired2]
	v.hp = v.max_hp()
	v._deflections = -12
	var box: Vector3 = Vehicle.HULL[v.kind]
	var f: Vector2 = h[0]
	var target: = v.global_transform * Vector3((f.x - 0.5) * box.x, f.y * box.y, - box.z * 0.5 + 0.05)
	var nose: = - v.global_transform.basis.z
	nose.y = 0.0
	nose = nose.normalized().rotated(Vector3.UP, deg_to_rad(float(h[1])))
	var from: = target + nose * 30.0 + Vector3.UP * 0.6
	var d: = (target - from).normalized()
	var enemy: = 1 - v.team
	if h[2]:
		var rk: = Rocket.new()
		game.add_child(rk)
		rk.launch(game, null, enemy, from, d, from.distance_to(target))
	else:
		var sh: = Shell.new()
		game.add_child(sh)
		sh.launch(game, null, enemy, from, d)
	_fired2 += 1
	print("[nettest] host: round %d of %d (%s) into the %s's front" % [_fired2, ROUNDS2.size(), 
		"rocket" if h[2] else "shell", Vehicle.KIND_NAME[v.kind]])



func _stage_second() -> Vehicle:
	for pair: Array in SECOND:
		var p: Vector3 = game._free_vehicle_spot(Vector3(0.0, 0.0, 45.0), [])
		var v: Vehicle = game.spawn_rts_vehicle(int(pair[0]), p, int(pair[1]))
		if v == null:
			continue
		if not ReactiveArmour.is_generic(v.kind):
			game.vehicles.erase(v)
			v.queue_free()
			continue
		v.stop()
		v.set_physics_process(false)
		print("[nettest] host: a %s of side %d put at %s for the reactive armour" % [Vehicle.KIND_NAME[v.kind], 
			v.team, str(v.global_position.round())])
		return v
	print("[nettest] host: no generic hull could be put on the map")
	return null



func _stage_tank() -> Vehicle:
	for team in [1, 0]:
		var p: Vector3 = game._free_vehicle_spot(Vector3.ZERO, [])
		var v: Vehicle = game.spawn_rts_vehicle(team, p, Vehicle.Kind.T90)
		if v == null:
			continue
		if v.kind != Vehicle.Kind.T90:
			game.vehicles.erase(v)
			v.queue_free()
			continue
		v.stop()
		v.set_physics_process(false)
		print("[nettest] host: a T-90 of side %d put at %s for the reactive armour" % [team, str(v.global_position.round())])
		return v
	_why = "no T-90 could be put on the map"
	print("[nettest] host: %s" % _why)
	return null


func _spent() -> Array:
	var out: Array = []
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and ReactiveArmour.has_blocks(v.kind) and v.era_spent != 0:
			out.append([int(ng.id_of(v)), int(v.era_spent)])
	return out


func test_report(r: Dictionary) -> void :
	r["era_spent"] = _spent()
	r["era_fired"] = ReactiveArmour.fired
	var fx = game.get("era_fx")
	r["era_drawn"] = int(fx.fired) if fx != null else -1


func test_finish(last: Dictionary) -> int:
	var mine: = _spent()
	var theirs: = {}
	for e in last.get("era_spent", []):
		if e is Array and (e as Array).size() >= 2:
			theirs[int(e[0])] = int(e[1])
	if mine.is_empty() and theirs.is_empty():
		print("[nettest] SKIP  the reactive armour: no block went off on either screen (--nettest-era stages some)%s" % (
			"" if _why == "" else ": " + _why))
		return 0
	var fails: = 0
	var same: = 0
	var bad: Array = []
	var blocks: = 0
	for e: Array in mine:
		var id: int = e[0]
		var m: int = e[1]
		blocks += _bits(m)
		if theirs.get(id, -1) == m:
			same += 1
		else:
			bad.append("hull %d host %s joiner %s" % [id, _list(m), _list(int(theirs.get(id, 0)))])
	var ok: = same == mine.size() and theirs.size() == mine.size()
	print("[nettest] %s  the reactive armour: the joiner fired the host's blocks on %d of %d hulls (%d blocks)%s" % [
		"PASS" if ok else "FAIL", same, mine.size(), blocks, "" if bad.is_empty() else ": " + "; ".join(PackedStringArray(bad.slice(0, 4)))])
	if not ok:
		fails += 1
	var drawn: = int(last.get("era_drawn", -1))
	var fired: = int(last.get("era_fired", 0))
	var drew_ok: = drawn == fired and fired >= blocks
	print("[nettest] %s  the reactive armour: the joiner drew every block it fired (%d drawn, %d fired, the host's %d)" % [
		"PASS" if drew_ok else "FAIL", drawn, fired, blocks])
	if not drew_ok:
		fails += 1
	if stage:
		var total: = ROUNDS.size() + ROUNDS2.size()
		var all: = _fired + _fired2 >= total and blocks >= total - 1
		print("[nettest] %s  the reactive armour: %d of %d staged rounds fired (a T-90, then a generic hull), %d blocks went off on the host" % [
			"PASS" if all else "FAIL", _fired + _fired2, total, blocks])
		if not all:
			fails += 1
	return fails


static func _bits(m: int) -> int:
	var n: = 0
	while m != 0:
		n += m & 1
		m >>= 1
	return n


static func _list(m: int) -> String:
	var out: Array = []
	for i in 32:
		if m & (1 << i):
			out.append(str(i))
	return "[" + ",".join(PackedStringArray(out)) + "]"
