extends RefCounted



















static var on: = UserArgs.args.has("--nettest-jeep")


static var _t: = 0.0
static var _stage: = 0
static var _jeep: Vehicle = null
static var _foe: Soldier = null
static var host_kind: = -1
static var host_aboard: = 0
static var host_poses: = PackedInt32Array()
static var host_fired: = 0
static var host_moved: = 0.0
static var _start: = Vector3.INF
static var _said: = PackedStringArray()

static var _kind_seen: = -1
static var _driver_seen: = false
static var _riders_seen: = 0
static var _poses_seen: = {}
static var _aiming_seen: = 0
static var _moved_seen: = 0.0
static var _aboard_moving: = 0
static var _start_seen: = Vector3.INF



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 5.0:
				return
			if not Faction.fields(Game.faction_of(0), Vehicle.Kind.JEEP):
				_said.append("side 0 is %s, which fields no jeep: run it with --faction=rebels"
					%Faction.NAME[Game.faction_of(0)])
				_stage = 9
				return
			var none: Array[Vector3] = []
			var at: Vector3 = game._free_vehicle_spot(game._home(0) + game._inward(0) * 45.0, none)
			_jeep = game.spawn_rts_vehicle(0, at, Vehicle.Kind.JEEP)
			if _jeep == null or _jeep.bay == null:
				_said.append("no jeep could be put down")
				_stage = 9
				return
			_jeep.hp = 100000.0
			_jeep.cancel_orders()
			for s in _jeep.bay.on_top:
				s.hp = 100000.0
			var nose: = - _jeep.global_transform.basis.z
			nose.y = 0.0
			nose = nose.normalized()
			var right: = Vector3( - nose.z, 0.0, nose.x)
			var foe: SoldierBrain = game.spawn_rts_infantry(1, at + nose * 30.0 + right * 16.0, 
				SoldierClass.Kind.RIFLEMAN)
			if foe != null:
				foe.body.hp = 100000.0
				foe.suspended = true
				_foe = foe.body
			_stage = 1
			_t = 0.0
		1:
			if not is_instance_valid(_jeep):
				_said.append("the jeep went")
				_stage = 9
				return
			host_kind = _jeep.kind
			host_aboard = maxi(host_aboard, _jeep.bay.on_top.size())
			for s in _jeep.bay.on_top:
				if is_instance_valid(s) and s.fired_ms > 0 and SimClock.ms() - s.fired_ms < 500:
					host_fired += 1
			if _t < 8.0:
				return
			host_poses.clear()
			for s in _jeep.bay.on_top:
				host_poses.append(int(s.ride_pose))

			if is_instance_valid(_foe):
				_foe.global_position += Vector3.DOWN * 40.0
				_foe.visible = false
			var left: = _jeep.global_transform.basis.x * -1.0
			left.y = 0.0
			_start = _jeep.global_position
			_jeep.order_to(_jeep.global_position + left.normalized() * 40.0)
			_stage = 2
			_t = 0.0
		2:
			if is_instance_valid(_jeep):
				host_moved = maxf(host_moved, _flat(_jeep.global_position, _start))
			if _t < 12.0:
				return
			print("[nettest] host: jeep staged: kind %s, %d aboard, poses %s, fired %d ticks, drove %.1f m"
				%[Vehicle.KIND_NAME[host_kind] if host_kind >= 0 else "-", host_aboard, str(host_poses), 
					host_fired, host_moved])
			_stage = 5



static func client_tick(game: Node) -> void :
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.dead or not v.is_jeep():
			continue
		_kind_seen = v.kind
		if v.jeep != null and v.jeep.driver != null and is_instance_valid(v.jeep.driver)\
		and v.jeep.driver.visible:
			_driver_seen = true
		var aboard: = 0
		var poses: = {}
		var aiming: = 0
		for s in game.soldiers:
			if not is_instance_valid(s) or s.dead or s.carrier != v:
				continue
			aboard += 1
			poses[int(s.ride_pose)] = int(poses.get(int(s.ride_pose), 0)) + 1
			if s.aiming:
				aiming += 1
		_riders_seen = maxi(_riders_seen, aboard)
		for k in poses:
			_poses_seen[k] = maxi(int(_poses_seen.get(k, 0)), int(poses[k]))
		_aiming_seen = maxi(_aiming_seen, aiming)
		if _start_seen == Vector3.INF:
			_start_seen = v.global_position
		var d: = _flat(v.global_position, _start_seen)
		if d > _moved_seen:
			_moved_seen = d
			if d > 10.0:
				_aboard_moving = maxi(_aboard_moving, aboard)


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["jp_kind"] = _kind_seen
	r["jp_driver"] = _driver_seen
	r["jp_riders"] = _riders_seen
	r["jp_seat"] = int(_poses_seen.get(Soldier.Ride.SEAT, 0))
	r["jp_stand"] = int(_poses_seen.get(Soldier.Ride.STAND, 0))
	r["jp_aiming"] = _aiming_seen
	r["jp_moved"] = _moved_seen
	r["jp_moving_aboard"] = _aboard_moving
	r["jp_puffs"] = Vehicle.JEEP.puffs
	r["jp_turned"] = Vehicle.JEEP.turned



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  jeep: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  jeep: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var jk: = int(last.get("jp_kind", -2))
	var ok: = host_kind == Vehicle.Kind.JEEP and jk == host_kind
	print("[nettest] %s  the jeep drawn as the host's: kind %d there, %d on the host" % [_p(ok), jk, host_kind])
	fails += 0 if ok else 1
	ok = bool(last.get("jp_driver", false))
	print("[nettest] %s  ...its driver at the wheel on the joiner" % _p(ok))
	fails += 0 if ok else 1
	var jr: = int(last.get("jp_riders", 0))
	ok = host_aboard == Vehicle.JEEP.TEAM.size() and jr == host_aboard
	print("[nettest] %s  ...its three aboard: %d there, %d on the host" % [_p(ok), jr, host_aboard])
	fails += 0 if ok else 1
	var js: = int(last.get("jp_seat", 0))
	var jst: = int(last.get("jp_stand", 0))
	ok = js == 1 and jst == 2
	print("[nettest] %s  ...the passenger sat and two standing in the bed: %d sat, %d standing there (host %s)"
		%[_p(ok), js, jst, str(host_poses)])
	fails += 0 if ok else 1
	var ja: = int(last.get("jp_aiming", 0))
	ok = host_fired > 0 and ja >= 1
	print("[nettest] %s  ...firing from it: %d ticks of rounds on the host, %d aiming at once there"
		%[_p(ok), host_fired, ja])
	fails += 0 if ok else 1
	var jm: = float(last.get("jp_moved", 0.0))
	var jo: = int(last.get("jp_moving_aboard", 0))
	ok = host_moved > 25.0 and jm > 25.0 and jo == host_aboard
	print("[nettest] %s  ...driven off with them aboard: %.1f m there (%d aboard on the move), %.1f on the host"
		%[_p(ok), jm, jo, host_moved])
	fails += 0 if ok else 1
	var jt: = float(last.get("jp_turned", 0.0))
	var jp: = int(last.get("jp_puffs", 0))
	ok = jt > 0.05 and (jp > 0 or not Vehicle.JEEP.smoke_on)
	print("[nettest] %s  ...its wheel turned (to %.2f rad) and its smoke out of the back (%d puffs) there"
		%[_p(ok), jt, jp])
	fails += 0 if ok else 1
	return fails


static func _p(ok: bool) -> String:
	return "PASS" if ok else "FAIL"


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
