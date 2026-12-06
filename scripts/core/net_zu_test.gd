class_name NetZuTest
extends RefCounted




















static var on: = UserArgs.args.has("--nettest-zu")


static var _t: = 0.0
static var _stage: = 0
static var _hull: Vehicle = null
static var _foe: Soldier = null
static var _team: = -1
static var host_rounds: = 0
static var host_pitch: = 0.0
static var host_swing: = 0.0
static var _yaw0: = 0.0
static var _said: = PackedStringArray()

static var _seen: = false
static var _nodes: = false
static var _gunner: = false
static var _pitch: = 0.0
static var _swing: = 0.0
static var _jyaw0: = INF
static var _recoiled: = false
static var _shots0: = -1
static var _claimed0: = -1



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	if _stage >= 1 and _stage <= 3 and ( not is_instance_valid(_hull) or _hull.dead):
		_said.append("the technical was lost at step %d before its staging was done" % _stage)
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
			var at: Vector3 = game._free_vehicle_spot(game._home(_team) + inward * 40.0, none)


			_hull = Vehicle.new()
			_hull.name = "NetTest_ZU"
			game.add_child(_hull)
			_hull.setup(game, Vehicle.Kind.TECHNICAL, _team, at, inward)
			game.vehicles.append(_hull)
			if _hull.zu == null:
				_said.append("no ZU-23 pickup could be put down for side %d" % _team)
				_stage = 9
				return
			_hull.look_at(_hull.global_position + inward, Vector3.UP)
			_hull.cancel_orders()
			_hull.player = game.human_team(_team)
			_hull.hp = 100000.0
			_yaw0 = _hull._mg_yaw
			_foe = _man(game, at - inward * 22.0)
			_stage = 1
			_t = 0.0
		1, 2:
			if is_instance_valid(_foe):
				_hull.attack_man = _foe
			host_pitch = maxf(host_pitch, _hull._mg_pitch)
			host_swing = maxf(host_swing, absf(wrapf(_hull._mg_yaw - _yaw0, - PI, PI)))
			if _t < 9.0:
				return
			host_rounds = _hull._mg_rounds
			if is_instance_valid(_foe):
				_foe.hp = 0.0
			if _stage == 1:

				_foe = _man(game, _hull.global_position - _hull.global_transform.basis.z * 26.0)
				_stage = 2
			else:
				_hull.attack_man = null
				print("[nettest] host: ZU-23 pickup staged for side %d: %d rounds, swung %.0f deg, guns up to %.1f deg"
					%[_team, host_rounds, rad_to_deg(host_swing), rad_to_deg(host_pitch)])
				_stage = 3
			_t = 0.0
		3:
			if _t < 4.0:
				return
			_stage = 6


static func _man(game: Node, at: Vector3) -> Soldier:
	var b = game.spawn_rts_infantry(1 - _team, at, SoldierClass.Kind.RIFLEMAN)
	if b == null:
		_said.append("no man of the other side could be put down at %v" % at)
		return null
	b.body.hp = 100000.0
	return b.body



static func client_tick(game: Node) -> void :
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.dead or v.kind != Vehicle.Kind.TECHNICAL\
		or v.team != game.player_team or v.zu == null:
			continue
		var zu = v.zu
		_seen = true
		if _shots0 < 0:
			_shots0 = Vehicle.ZU.shots_drawn
			_claimed0 = Vehicle.ZU.claimed
		if zu.turret.get_node_or_null("Gun/BarrelL/Muzzle") != null and zu.turret.get_node_or_null("Gun/BarrelR/Muzzle") != null:
			_nodes = true
		if zu.gunner != null and zu.gunner.visible and zu.gunner._pose != null and zu.gunner._pose.gun_w > 0.9:
			_gunner = true
		if is_inf(_jyaw0):
			_jyaw0 = v._mg_yaw
		_swing = maxf(_swing, absf(wrapf(v._mg_yaw - _jyaw0, - PI, PI)))
		_pitch = maxf(_pitch, v._mg_pitch)
		for g in zu.barrels.size():
			if (zu.barrels[g] as Node3D).position.distance_to(zu._barrel_rest[g]) > Vehicle.ZU.RECOIL_M * 0.3:
				_recoiled = true


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["zu_seen"] = _seen
	r["zu_nodes"] = _nodes
	r["zu_gunner"] = _gunner
	r["zu_swing"] = _swing
	r["zu_pitch"] = _pitch
	r["zu_recoil"] = _recoiled
	r["zu_shots"] = Vehicle.ZU.shots_drawn - maxi(_shots0, 0)
	r["zu_claimed"] = Vehicle.ZU.claimed - maxi(_claimed0, 0)
	r["zu_wheel"] = Vehicle.ZU.wheel_turned



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  ZU-23: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 6:
		print("[nettest] SKIP  ZU-23: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var swing: = float(last.get("zu_swing", 0.0))
	var pitch: = float(last.get("zu_pitch", 0.0))
	var lines: = [
		[bool(last.get("zu_seen", false)), "the joiner drew its side's technical"], 
		[bool(last.get("zu_nodes", false)) and bool(last.get("zu_gunner", false)), 
			"...wearing the ZU-23 (Turret/Gun/BarrelL, BarrelR), its gunner in the seat with his hands on the gun"], 
		[host_rounds > 0, "...the host's swung onto the other side's men and fired (%d rounds)" % host_rounds], 
		[swing > host_swing * 0.85 and swing > deg_to_rad(60.0), 
			"...the mount swung as the host's (%.0f deg on the joiner, %.0f on the host)" % [rad_to_deg(swing), rad_to_deg(host_swing)]], 
		[pitch > host_pitch - deg_to_rad(1.0) and pitch >= Vehicle.ZU.CAB_ELEV - deg_to_rad(1.0), 
			"...the guns up over the cab as the host's (%.1f deg on the joiner, %.1f on the host)" % [rad_to_deg(pitch), 
				rad_to_deg(host_pitch)]], 
		[int(last.get("zu_shots", 0)) > host_rounds and bool(last.get("zu_recoil", false)), 
			"...both guns firing off the host's flash, the barrels run back (%d flames for the host's %d rounds)"
			%[int(last.get("zu_shots", 0)), host_rounds]], 
		[int(last.get("zu_claimed", 0)) > 0, "...its rounds drawn by the mount, not as a generic flash (%d)" % int(last.get("zu_claimed", 0))], 
		[float(last.get("zu_wheel", 0.0)) > 0.0, "...the handwheels turned with the gun"], 
	]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
