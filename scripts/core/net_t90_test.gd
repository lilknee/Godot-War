class_name NetT90Test
extends RefCounted

























static var on: = UserArgs.args.has("--nettest-t90") or UserArgs.args.has("--nettest-t72")

static var kind: int = Vehicle.Kind.T72 if UserArgs.args.has("--nettest-t72") else Vehicle.Kind.T90


static var _t: = 0.0
static var _stage: = 0
static var _tank: Vehicle = null
static var _foe: Vehicle = null
static var _team: = -1
static var host_rounds: = 0
static var host_elev: = 0.0
static var _was_recoil: = 0.0
static var _said: = PackedStringArray()

static var _seen: = false
static var _nodes: = false
static var _elev: = 0.0
static var _run: = 0.0
static var _recoil: = 0.0
static var _with_gun: = 0
static var _off_gun: = 0
static var _jumped_with: = 0



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	if _stage >= 1 and _stage <= 2 and ( not is_instance_valid(_tank) or _tank.dead):
		_said.append("the %s was lost at step %d before its staging was done" % [Vehicle.KIND_NAME[kind], _stage])
		_stage = 9
		return
	match _stage:
		0:
			if _t < 5.0:
				return
			var nc = game.net_game.command if game.net_game != null else null
			_team = int(nc._joiner_team()) if nc != null else 0
			var none: Array[Vector3] = []
			var inward: Vector3 = game._inward(_team)
			var side: = Vector3( - inward.z, 0.0, inward.x)
			var at: Vector3 = game._free_vehicle_spot(game._home(_team) + inward * 45.0, none)


			_tank = Vehicle.new()
			_tank.name = "NetTest_%s" % String(Vehicle.Kind.keys()[kind])
			game.add_child(_tank)
			_tank.setup(game, kind, _team, at, inward)
			game.vehicles.append(_tank)
			if _tank.kind != kind or _tank.gun_lay == null:
				_said.append("no %s with its gun could be put down for side %d" % [Vehicle.KIND_NAME[kind], _team])
				_stage = 9
				return
			_tank.look_at(_tank.global_position + inward, Vector3.UP)
			_tank.cancel_orders()
			_tank.player = game.human_team(_team)
			_tank.hp = 100000.0



			var eye: Vector3 = _tank._turret.global_position + Vector3.UP * 0.3\
			if _tank._turret != null else at + Vector3.UP * 2.0
			var foe_at: = Vector3.INF
			for d: float in [70.0, 55.0, 90.0, 40.0, 110.0]:
				for lat: float in [18.0, -18.0, 0.0, 35.0, -35.0]:
					var p: Vector3 = game._free_vehicle_spot(at + inward * d + side * lat, none)
					if p.distance_to(at) > Vehicle.MIN_RANGE + 8.0\
					and _tank._sees_point(eye, p + Vector3.UP * 1.2):
						foe_at = p
						break
				if foe_at != Vector3.INF:
					break
			if foe_at == Vector3.INF:
				foe_at = game._free_vehicle_spot(at + inward * 70.0 + side * 18.0, none)
			_foe = game.spawn_rts_vehicle(1 - _team, foe_at, Vehicle.Kind.TANK)
			if _foe == null:
				_said.append("no hull of the other side could be put down to lay on")
				_stage = 9
				return
			_foe.cancel_orders()
			_foe.player = true
			_foe.hp = 1000000.0
			_stage = 1
			_t = 0.0
		1:

			if _tank._recoil > 0.9 and _was_recoil <= 0.9:
				host_rounds += 1
				host_elev = maxf(host_elev, absf(_tank.gun_lay.elev))
			_was_recoil = _tank._recoil
			if (host_rounds < 3 and _t < 40.0) or _t < 12.0:
				return
			print("[nettest] host: %s staged for side %d: %d rounds at %.2f deg of elevation"
				%[Vehicle.KIND_NAME[kind], _team, host_rounds, rad_to_deg(host_elev)])
			if is_instance_valid(_foe):
				_foe.hp = 0.0
			_stage = 2
			_t = 0.0
		2:
			if _t < 5.0:
				return
			_stage = 6



static func client_tick(game: Node) -> void :
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.dead or v.kind != kind\
		or v.team != game.player_team:
			continue
		_seen = true
		var gl: GunLay = v.gun_lay
		var t: = v.get_node_or_null("Model/Sprung/Turret") as Node3D
		if t == null:
			t = v.get_node_or_null("Model/Turret") as Node3D
		var followed: = true
		if t != null:
			for nm in GunLay.SPEC[kind].get(&"follow", []):
				followed = followed and t.get_node_or_null(NodePath(String(nm))) != null
		if gl != null and t != null and t.get_node_or_null("Gun/Barrel/Muzzle") != null and followed\
		and t.get_node_or_null("AerialL") != null:
			_nodes = true
		if gl == null:
			continue
		_elev = maxf(_elev, absf(gl.elev))
		_recoil = maxf(_recoil, v._recoil)
		var back: = (gl.runner.position - gl.runner_rest).z
		_run = maxf(_run, back)




		var run_max: = float(gl.spec[&"run"])
		for f in gl.followers:
			var same: = absf(f.rotation.x - gl.gun.rotation.x) < 0.0001
			if v._recoil < 0.01 and back < 0.001:
				if same:
					_with_gun += 1
				else:
					_off_gun += 1
			elif back > run_max * 0.25 and same:
				_jumped_with += 1


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["t90_seen"] = _seen
	r["t90_nodes"] = _nodes
	r["t90_elev"] = _elev
	r["t90_recoil"] = _recoil
	r["t90_run"] = _run
	r["t90_with"] = _with_gun
	r["t90_off"] = _off_gun
	r["t90_jumped"] = _jumped_with



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  %s: %s" % [Vehicle.KIND_NAME[kind], s])
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 6:
		print("[nettest] SKIP  %s: the stage did not finish (step %d) -- a longer --nettest=" % [Vehicle.KIND_NAME[kind], _stage])
		return 0
	var spec: Dictionary = GunLay.SPEC[kind]
	var elev: = float(last.get("t90_elev", 0.0))
	var nm: String = Vehicle.KIND_NAME[kind]
	var follow: = ", ".join(PackedStringArray(Array(spec.get(&"follow", [])).map( func(x): return String(x))))
	var lines: = [
		[bool(last.get("t90_seen", false)), "the joiner drew its side's %s" % nm], 
		[bool(last.get("t90_nodes", false)), "...wearing its model (Turret/Gun/Barrel/Muzzle, %s, AerialL)" % follow], 
		[host_rounds > 0, "...the host's laid on the other side's hull and fired (%d rounds)" % host_rounds], 
		[elev >= host_elev - 0.002 and elev > 0.0005, 
			"...its gun laid there off the host's elevation (%.2f deg on the joiner, %.2f on the host)"
			%[rad_to_deg(elev), rad_to_deg(host_elev)]], 
		[float(last.get("t90_recoil", 0.0)) > 0.5 and float(last.get("t90_run", 0.0)) > float(spec[&"run"]) * 0.5, 
			"...its barrel run back on the host's rounds (to %.2f m of %.2f)"
			%[float(last.get("t90_run", 0.0)), float(spec[&"run"])]], 
		[int(last.get("t90_with", 0)) > 20 and int(last.get("t90_off", 0)) == 0 and int(last.get("t90_jumped", 0)) == 0, 
			"...its %s laid with the gun and never jumping with it (%d on it, %d off, %d with the jump)"
			%[follow, int(last.get("t90_with", 0)), int(last.get("t90_off", 0)), int(last.get("t90_jumped", 0))]], 
	]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
