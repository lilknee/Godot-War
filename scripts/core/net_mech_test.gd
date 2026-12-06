extends RefCounted




















const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")
const DISCHARGERS: = preload("res://scripts/vehicles/smoke_dischargers.gd")
const ROOF_ROCKETS: = preload("res://scripts/vehicles/roof_rockets.gd")

static var on: = UserArgs.args.has("--nettest-mechsquad")


static var _t: = 0.0
static var _stage: = 0
static var _v: Vehicle = null
static var _foe: Vehicle = null
static var _fired0: = 0
static var host_aboard: = 0
static var host_roof: = 0
static var host_fired: = 0
static var host_takes: = PackedInt32Array()
static var _said: = PackedStringArray()

static var _aboard_seen: = 0
static var _roof_seen: = 0
static var _rpg_seen: = false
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
			_v = MECH_SQUAD.spawn(game, 0, at, null, MECH_SQUAD.SIZE)
			if _v == null:
				_said.append("no mechanised squad could be put down")
				_stage = 9
				return
			_v.hp = 100000.0
			_v.cancel_orders()
			_stage = 1
			_t = 0.0
		1:

			if _t < 4.0:
				return
			host_aboard = _v.bay.aboard()
			host_roof = _v.bay.on_top.size()
			var side: = _v.global_transform.basis.x
			side.y = 0.0
			var none: Array[Vector3] = []
			var k: = Faction.hull_for(Game.faction_of(1), Vehicle.Kind.APC)
			_foe = game.spawn_rts_vehicle(1, game._free_vehicle_spot(_v.global_position
				+ side.normalized() * 45.0, none), k)
			if _foe != null:
				_foe.hp = 100000.0
				_foe.cancel_orders()
			_fired0 = ROOF_ROCKETS.fired
			_stage = 2
			_t = 0.0
		2:
			if _foe != null and is_instance_valid(_foe):
				_foe.hp = maxf(_foe.hp, 1000.0)
			if ROOF_ROCKETS.fired == _fired0 and _t < 16.0:
				return
			host_fired = ROOF_ROCKETS.fired - _fired0

			var fwd: = - _v.global_transform.basis.z
			fwd.y = 0.0
			var pts: Array = DISCHARGERS.wall(_v.global_position, fwd.normalized())
			DISCHARGERS.fire(game, _v, pts, SmokeCloud.deal_takes(pts.size(), _v.global_position))
			_stage = 3
			_t = 0.0
		3:

			if _t < 6.0:
				return
			host_takes = _takes(game)
			_v.bay.unload( - _v.global_transform.basis.z)
			print("[nettest] host: mech squad staged: %d aboard, %d on the roof, %d rockets off the roof, takes %s"
				%[host_aboard, host_roof, host_fired, str(Array(host_takes))])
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
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.bay == null or v.team != 0:
			continue
		if not v.is_transport():
			continue
		_aboard_seen = maxi(_aboard_seen, int(v.net_aboard))
	var roof: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.team != 0:
			continue
		if s.on_hull and s.carrier != null:
			roof += 1
			if s.firing_rpg:
				_rpg_seen = true
	_roof_seen = maxi(_roof_seen, roof)
	if _takes_seen.size() < 3:
		var t: = _takes(game)
		if t.size() >= 3:
			_takes_seen = t


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["mech_aboard"] = _aboard_seen
	r["mech_roof"] = _roof_seen
	r["mech_rpg"] = _rpg_seen
	r["mech_takes"] = Array(_takes_seen)



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  mech squad: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  mech squad: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var ja: = int(last.get("mech_aboard", 0))
	var ok_a: = host_aboard == MECH_SQUAD.SIZE and ja == host_aboard
	print("[nettest] %s  the mechanised squad's fourteen aboard on the joiner as on the host (host %d, joiner %d)" % [
		"PASS" if ok_a else "FAIL", host_aboard, ja])
	fails += 0 if ok_a else 1
	var jr: = int(last.get("mech_roof", 0))
	var ok_r: = host_roof == 4 and jr == host_roof
	print("[nettest] %s  ...the four on the roof (host %d, joiner %d)" % ["PASS" if ok_r else "FAIL", host_roof, jr])
	fails += 0 if ok_r else 1
	if host_fired > 0:
		var ok_f: = bool(last.get("mech_rpg", false))
		print("[nettest] %s  ...a rocket man up with his launcher on the joiner's roof (host fired %d)" % [
			"PASS" if ok_f else "FAIL", host_fired])
		fails += 0 if ok_f else 1
	else:
		print("[nettest] SKIP  the roof's rocket: the host's riders fired none at the staged hull")
	var jt: Array = last.get("mech_takes", [])
	var same: = jt.size() == host_takes.size() and host_takes.size() >= 3
	if same:
		for i in jt.size():
			same = same and int(jt[i]) == host_takes[i]
	print("[nettest] %s  the wall out of its launchers: takes %s on the host, %s on the joiner" % [
		"PASS" if same else "FAIL", str(Array(host_takes)), str(jt)])
	fails += 0 if same else 1
	return fails
