class_name NetM113Test
extends RefCounted
















const HG: = preload("res://scripts/vehicles/hatch_gunner.gd")

static var on: = UserArgs.args.has("--nettest-m113")


static var _t: = 0.0
static var _stage: = 0
static var _apc: Vehicle = null
static var host_ducked: = false
static var host_death: = -1
static var host_takes: = PackedInt32Array()
static var _said: = PackedStringArray()

static var _ducked_seen: = false
static var _death_seen: = -1


static var _takes_seen: = PackedInt32Array()



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 5.0:
				return
			var none: Array[Vector3] = []
			var at: Vector3 = game._free_vehicle_spot(game._home(0) + game._inward(0) * 45.0, none)
			_apc = game.spawn_rts_vehicle(0, at, Vehicle.Kind.APC)
			if _apc == null or _apc.hatch == null:
				_said.append("no M113 with a gunner could be put down (%s)" % (
					"no hull" if _apc == null else "no gunner"))
				_stage = 9
				return
			_apc.hp = 100000.0
			_apc.cancel_orders()
			_stage = 1
			_t = 0.0
		1:

			if _t < 3.0:
				return
			_apc.hatch.fear = 1.3
			if _apc.hatch.state == HG.DUCK or _apc.hatch.state == HG.BLIND:
				host_ducked = true
			if _t > 7.0:
				_apc.hatch.fear = 0.0
				_stage = 2
				_t = 0.0
		2:

			if _t < 4.0:
				return
			_apc.hatch._killed(_apc.hatch.head_point())
			_apc.hatch.state = HG.SLUMP
			host_death = _apc.hatch.state
			_stage = 3
			_t = 0.0
		3:
			if _t < 2.0:
				return
			var n0: int = game.smokes.size()
			_apc.bay._lay_screen( - _apc.global_transform.basis.z)
			_stage = 4
			_t = 0.0
			print("[nettest] host: M113 staged: ducked %s, death %s, a screen laid (%d smokes before)"
				%[str(host_ducked), HG.STATE_NAME[host_death], n0])
		4:

			if _t < 6.0:
				return
			host_takes = _takes(game)
			_stage = 5



static func _takes(game: Node) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var seats: Array = []
	for c in game.smokes:
		if is_instance_valid(c) and c.take >= 0:
			seats.append([c.seat.x, c.seat.z, c.take])
	seats.sort()
	for s in seats:
		out.append(int(s[2]))
	return out



static func client_tick(game: Node) -> void :
	if _takes_seen.size() < 3:
		var t: = _takes(game)
		if t.size() >= 3:
			_takes_seen = t
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.hatch == null:
			continue
		var st: int = v.hatch.state
		if st == HG.DUCK or st == HG.BLIND:
			_ducked_seen = true
		if st == HG.SLUMP or st == HG.FALLEN:
			_death_seen = st


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["m113_ducked"] = _ducked_seen
	r["m113_death"] = _death_seen
	r["m113_takes"] = Array(_takes_seen)



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  M113: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  M113: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var ok_d: = host_ducked and bool(last.get("m113_ducked", false))
	print("[nettest] %s  the M113's gunner ducked on the joiner as on the host (host %s, joiner %s)" % [
		"PASS" if ok_d else "FAIL", str(host_ducked), str(last.get("m113_ducked", false))])
	fails += 0 if ok_d else 1
	var jd: = int(last.get("m113_death", -1))
	var ok_k: = jd == host_death
	print("[nettest] %s  ...and died the same death (host %s, joiner %s)" % [
		"PASS" if ok_k else "FAIL", HG.STATE_NAME[host_death] if host_death >= 0 else "-", 
		HG.STATE_NAME[jd] if jd >= 0 else "-"])
	fails += 0 if ok_k else 1
	var jt: Array = last.get("m113_takes", [])
	var distinct: = host_takes.size() >= 3 and host_takes[0] != host_takes[1]\
	and host_takes[1] != host_takes[2] and host_takes[0] != host_takes[2]
	var same: = jt.size() == host_takes.size()
	if same:
		for i in jt.size():
			same = same and int(jt[i]) == host_takes[i]
	var ok_s: = distinct and same
	print("[nettest] %s  the screen's three smokes: three takes %s on the host, %s on the joiner" % [
		"PASS" if ok_s else "FAIL", str(Array(host_takes)), str(jt)])
	fails += 0 if ok_s else 1
	return fails
