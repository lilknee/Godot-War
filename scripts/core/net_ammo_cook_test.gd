class_name NetAmmoCookTest
extends RefCounted


















const AC: = preload("res://scripts/fx/ammo_cookoff.gd")

static var on: = UserArgs.args.has("--nettest-ammocook")


static var _t: = 0.0
static var _stage: = 0
static var _team: = 0
static var _base: Fob = null
static var _truck: Vehicle = null
static var host_base: Array = []
static var host_truck: Array = []
static var host_rockets: = 0
static var _r0: = 0
static var _said: = PackedStringArray()

static var _seen_n: = 0
static var _j_base: Array = []
static var _j_truck: Array = []
static var _j_rockets: = {}
static var _j_fired0: = -1
static var _j_fired: = 0



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null or game.supply == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 6.0:
				return
			_team = int(game.player_team)
			var sn: SupplyNet = game.supply
			sn.credit(_team, 20000.0)
			var at: Vector3 = game._fob_site(game._home(_team) + game._inward(_team) * 90.0)
			var f: Fob = sn.build_fob(at, _team, true) if at != Vector3.INF else null
			if f == null:
				_said.append("no base could be staked for side %d" % _team)
				_stage = 9
				return
			if not f.built:
				var done: = [f.site_cell]
				NetWorks.root(game, game.trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])
			_base = f
			_stage = 1
			_t = 0.0
		1:
			if _t < 1.0:
				return
			if not is_instance_valid(_base) or not _base.built:
				_said.append("the staged base never stood")
				_stage = 9
				return

			_base.ammo = Fob.ammo_max()
			_stage = 2
			_t = 0.0
		2:
			if _t < 3.0:
				return
			var n0: int = AC.begun.size()
			_r0 = AC.rockets_fired
			_base.take_blast(_base.max_hp() * 20.0)
			host_base = AC.begun.back() if AC.begun.size() > n0 else []
			print("[nettest] host: ammo cook-off: the full base destroyed (%s)" % _say(host_base))
			_stage = 3
			_t = 0.0
		3:
			if _t < 9.0:
				return
			host_rockets = AC.rockets_fired - _r0
			var none: Array[Vector3] = []
			var spot: Vector3 = game._free_vehicle_spot(game._home(_team) + game._inward(_team) * 40.0, none)
			_truck = game.spawn_rts_vehicle(_team, spot, Vehicle.Kind.AMMO)
			if _truck == null or _truck.ammo == null:
				_said.append("no ammunition truck could be put down")
				_stage = 9
				return
			_truck.cancel_orders()
			_truck.player = true
			_stage = 4
			_t = 0.0
		4:
			if _t < 3.0:
				return
			_truck.ammo.stock = AmmoTruck.stock_max()
			var n1: int = AC.begun.size()
			_truck.take_blast(_truck.max_hp() * 6.0)
			host_truck = AC.begun.back() if AC.begun.size() > n1 else []
			print("[nettest] host: ammo cook-off: the full truck killed (%s)" % _say(host_truck))
			_stage = 5
			_t = 0.0
		5:
			if _t < 8.0:
				return
			_stage = 6


static func _say(b: Array) -> String:
	if b.is_empty():
		return "nothing went up"
	return "fill %.2f, %d pops, %d rockets, %d rounds, %d waves, %d bursts, seed %d" % [float(b[1]), int(b[2]), int(b[3]), 
		int(b[4]), int(b[5]), int(b[8]), int(b[7])]



static func client_tick(game: Node) -> void :
	if _j_fired0 < 0:
		_j_fired0 = AC.rockets_fired
	_j_fired = AC.rockets_fired - _j_fired0
	while _seen_n < AC.begun.size():
		var b: Array = AC.begun[_seen_n]
		_seen_n += 1
		if bool(b[6]):
			continue
		if int(b[0]) == AC.From.BASE and _j_base.is_empty():
			_j_base = b.duplicate()
		elif int(b[0]) == AC.From.TRUCK and _j_truck.is_empty():
			_j_truck = b.duplicate()
	for r in GradRocket.live_rounds:
		if is_instance_valid(r) and r.net_cosmetic and not _j_base.is_empty():
			_j_rockets[r.get_instance_id()] = true


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["ac_base"] = _j_base
	r["ac_truck"] = _j_truck
	r["ac_rockets"] = _j_rockets.size()
	r["ac_fired"] = _j_fired



static func _same(h: Array, j: Array) -> bool:
	if h.size() < 9 or j.size() < 9:
		return false
	if absf(float(h[1]) - float(j[1])) > 0.001:
		return false
	for k in [2, 3, 4, 5, 7, 8]:
		if int(h[k]) != int(j[k]):
			return false
	return true



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  ammo cook-off: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 6:
		print("[nettest] SKIP  ammo cook-off: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var jb: Array = last.get("ac_base", [])
	var jt: Array = last.get("ac_truck", [])
	var lines: Array = []
	if not AC.enabled:
		lines = [
			[host_base.is_empty() and host_truck.is_empty(), "control (--noammocook): nothing went up on the host"], 
			[jb.is_empty() and jt.is_empty(), "control: nothing went up on the joiner"], 
		]
	else:
		lines = [
			[ not host_base.is_empty(), "ammo cook-off: the full base went up on the host (%s)" % _say(host_base)], 
			[_same(host_base, jb), "...and on the joiner off the replayed loss, the host's deal (%s)" % _say(jb)], 
			[int(last.get("ac_rockets", 0)) >= host_rockets - 2, 
				"...its rockets in the air there (%d drawn, the host fired %d)" % [int(last.get("ac_rockets", 0)), host_rockets]], 
			[ not host_truck.is_empty(), "ammo cook-off: the full truck went up on the host (%s)" % _say(host_truck)], 
			[_same(host_truck, jt), "...and on the joiner off the death's ac, the host's deal (%s)" % _say(jt)], 
			[int(last.get("ac_fired", 0)) == 0, "...and the joiner fired nothing of its own (%d)" % int(last.get("ac_fired", 0))], 
		]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
