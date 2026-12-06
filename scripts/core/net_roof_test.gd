class_name NetRoofTest
extends RefCounted



















static var on: = UserArgs.args.has("--nettest-mortarroof")


static var _t: = 0.0
static var _stage: = 0
static var _room: = Vector3.INF
static var _tank: Node = null
static var _rounds: = 0
static var _next: = 0.0
static var tank_dead: = false
static var _man: Node = null
static var _drone: Node = null
static var drone_ends: = PackedStringArray()
static var grad_roof: = false
static var _grad_hits0: = 0
static var _said: = PackedStringArray()



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null or game.map == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 6.0:
				return
			_stage = 1
			_room = _room_spot(game)
			if _room == Vector3.INF:
				_said.append("no room under a roof on this map")
				_stage = 4
				return
			print("[nettest] host: mortar roof: two bombs at a room under a roof at (%.1f, %.1f)" % [_room.x, _room.z])
			_fire_bomb(game, _room)
			_next = _t + 9.0
		1:
			if _t < _next:
				return
			_fire_bomb(game, _room)
			_next = _t + 9.0
			_stage = 2
		2:
			if _t < _next:
				return
			var c: = _open_spot(game)
			if c == Vector3.INF:
				_said.append("no open ground for the tank")
				_stage = 4
				return
			_tank = game.spawn_rts_vehicle(1, c, Vehicle.Kind.T90)
			if _tank == null:
				_said.append("no tank")
				_stage = 4
				return
			(_tank as Vehicle).cancel_orders()
			(_tank as Vehicle).set_physics_process(false)
			print("[nettest] host: mortar roof: a T-90 of side 1 at (%.1f, %.1f) for the Grads" % [c.x, c.z])
			_next = _t + 3.0
			_stage = 3
		3:
			if _t < _next:
				return
			var v: = _tank as Vehicle
			if v == null or not is_instance_valid(v) or v.dead or _rounds >= 6:
				tank_dead = v == null or not is_instance_valid(v) or v.dead
				print("[nettest] host: mortar roof: the Grads are over (%d rockets, the tank %s), %d roof pieces brought in" % [
					_rounds, "dead" if tank_dead else "alive", RoofStrike.hits])
				_stage = 5
				_next = _t + 3.0
				return
			var box: Vector3 = Vehicle.HULL[v.kind]
			var top: Vector3 = v.global_position + Vector3.UP * box.y\
			+ v.global_transform.basis.z * (box.z * (0.35 - 0.3 * float(_rounds % 3)))
			_fire_grad(game, top)
			_rounds += 1
			_next = _t + 7.0
		5, 6:


			_hold_man()
			if _t < _next:
				return
			if _drone != null and is_instance_valid(_drone):
				return
			if _stage == 5:
				var p: = _room_spot(game, _room)
				if p == Vector3.INF:
					_said.append("no second room under a roof for the drones")
					_stage = 4
					return
				var sq = game._spawn_squad(0, game.squads.size(), p, [SoldierClass.Kind.RIFLEMAN])
				if sq == null or sq.members.is_empty():
					_said.append("no man for the drones")
					_stage = 4
					return
				_man = sq.members[0].body
				(_man as Soldier).brain.suspended = true
				(_man as Soldier).set_meta(&"held_at", p)
				print("[nettest] host: mortar roof: a man of side 0 at (%.1f, %.1f) under a roof, a drone sent at him" % [p.x, p.z])
				_drone = _send_drone(game, p, _man)
				_stage = 6
				_next = _t + 1.0
				return
			if drone_ends.size() < 2:
				if _man == null or not is_instance_valid(_man) or (_man as Soldier).dead:
					_said.append("the man under the roof was gone before the second drone")
					_stage = 4
					return
				print("[nettest] host: mortar roof: a second drone sent at him, the roof now open over him")
				_drone = _send_drone(game, (_man as Node3D).global_position, _man)
				_next = _t + 1.0
				return
			print("[nettest] host: mortar roof: the drones ended %s, %d roof pieces brought in" % [
				",".join(drone_ends), RoofStrike.hits])

			var p3: = _grad_room(game, [_room, 
				(_man as Node3D).global_position if is_instance_valid(_man) else Vector3.INF])
			if p3 != Vector3.INF:
				_grad_hits0 = RoofStrike.hits
				print("[nettest] host: mortar roof: a Grad at a room under a roof at (%.1f, %.1f)" % [p3.x, p3.z])
				_fire_grad_at_room(game, p3)

				_next = _t + 15.0
				_stage = 7
			else:
				_said.append("no third room under a roof for the Grad")
				_stage = 4
		7:
			if _t < _next:
				return
			grad_roof = RoofStrike.hits > _grad_hits0
			print("[nettest] host: mortar roof: the Grad %s, %d roof pieces brought in" % [
				"brought a roof piece in" if grad_roof else "brought nothing in", RoofStrike.hits])
			_stage = 4


static func _fire_bomb(game: Node, at: Vector3) -> void :
	var flat: = Vector3(at.x, 0.0, at.z)
	var away: = flat.normalized() if flat.length_squared() > 1.0 else Vector3.FORWARD
	var from: Vector3 = at + away * 110.0 + Vector3.UP
	var bomb: = MortarBomb.new()
	bomb.name = "NetRoofBomb"
	game.add_child(bomb)
	bomb.launch(game, null, 1, from, MortarBomb.solve(from, at))





static func _send_drone(game: Node, at: Vector3, who: Node) -> Node:
	var d: = FPVDrone.new()
	d.name = "NetRoofDrone"
	game.add_child(d)
	var was: = [FPVDrone.shoot_on, FPVDrone.dodge_on]
	FPVDrone.shoot_on = false
	FPVDrone.dodge_on = false
	var flat: = Vector3(at.x, 0.0, at.z)
	var away: = flat.normalized() if flat.length_squared() > 1.0 else Vector3.FORWARD
	if who != null:
		d.launch(game, null, 1, at + away * 6.0 + Vector3.UP * 16.0, flat, FPVDrone.COMMIT * 2.0, who)
	else:
		d.launch(game, null, 1, at + away * 9.0 + Vector3.UP * 11.0, flat, 14.0, null)
		d.state = FPVDrone.State.HUNT
	FPVDrone.shoot_on = was[0]
	FPVDrone.dodge_on = was[1]
	game.register_drone(d)
	d.finished.connect( func(x: FPVDrone) -> void :
		drone_ends.append(x.ended_by))
	return d


static func _hold_man() -> void :
	if _man == null or not is_instance_valid(_man) or (_man as Soldier).dead:
		return
	var p: Vector3 = (_man as Node3D).get_meta(&"held_at", (_man as Node3D).global_position)
	(_man as Node3D).global_position = Vector3(p.x, (_man as Node3D).global_position.y, p.z)
	(_man as Soldier).velocity = Vector3.ZERO


static func _fire_grad_at_room(game: Node, p: Vector3) -> void :
	var flat: = Vector3(p.x, 0.0, p.z)
	var away: = flat.normalized() if flat.length_squared() > 1.0 else Vector3.FORWARD
	var from: Vector3 = p + away * 120.0 + Vector3.UP * 2.0
	var r: = GradRocket.new()
	r.name = "NetRoofGrad"
	game.add_child(r)
	r.launch(game, null, 0, from, GradRocket.solve(from, p, deg_to_rad(GRAD_ARC)))


static func _fire_grad(game: Node, at: Vector3) -> void :
	var flat: = Vector3(at.x, 0.0, at.z)
	var away: = flat.normalized() if flat.length_squared() > 1.0 else Vector3.FORWARD
	var from: Vector3 = at + away * 120.0 + Vector3.UP * 2.0
	var r: = GradRocket.new()
	r.name = "NetRoofGrad"
	game.add_child(r)
	r.launch(game, null, 0, from, GradRocket.solve(from, at, deg_to_rad(40.0)))





const GRAD_ARC: = 78.0






static func _grad_room(game: Node, avoid: Array) -> Vector3:
	var space: PhysicsDirectSpaceState3D = game.arena.get_world_3d().direct_space_state
	var e: = deg_to_rad(GRAD_ARC)
	var best: = Vector3.INF
	var bd: = INF
	for b in game.arena.buildings:
		if b == null or b.fallen or b.rooms.is_empty():
			continue
		for r in b.rooms:
			var c: Vector3 = r.centre
			if c.y > 1.0:
				continue
			var p: = Vector3(c.x, 0.0, c.z)
			var d: = Vector2(p.x, p.z).length()
			if d >= bd or game.map.is_solid_world(p) or not game.map.covers(p):
				continue
			var near: = false
			for a: Vector3 in avoid:
				if a != Vector3.INF and p.distance_to(a) < 15.0:
					near = true
			if near:
				continue
			var flat: = Vector3(p.x, 0.0, p.z)
			var away: = flat.normalized() if flat.length_squared() > 1.0 else Vector3.FORWARD
			var q: = PhysicsRayQueryParameters3D.create(p + (away * cos(e) + Vector3.UP * sin(e)) * 14.0, 
				p, Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
			q.collide_with_areas = false
			var h: = space.intersect_ray(q)
			if h.is_empty() or (h.position as Vector3).y - p.y < 2.4:
				continue
			for n in RoofStrike._pieces(b):
				if n.get_meta("roof_body") == h.get("collider"):
					bd = d
					best = p
					break
	return best




static func _room_spot(game: Node, not_near: = Vector3.INF) -> Vector3:
	var space: PhysicsDirectSpaceState3D = game.arena.get_world_3d().direct_space_state
	var best: = Vector3.INF
	var bd: = INF
	for b in game.arena.buildings:
		if b == null or b.fallen or b.rooms.is_empty():
			continue
		for r in b.rooms:
			var c: Vector3 = r.centre
			if c.y > 1.0:
				continue
			var p: = Vector3(c.x, 0.0, c.z)
			if game.map.is_solid_world(p) or not game.map.covers(p):
				continue
			if not FPVDrone.under_roof(space, p + Vector3.UP * 1.3):
				continue
			if not_near != Vector3.INF and p.distance_to(not_near) < 15.0:
				continue
			var d: = Vector2(p.x, p.z).length()
			if d < bd:
				bd = d
				best = p
	return best



static func _open_spot(game: Node) -> Vector3:
	for r in range(20, 220, 6):
		var steps: = maxi(4, r / 3)
		for i in steps:
			var a: = TAU * float(i) / float(steps)
			var c: = Vector3(cos(a), 0.0, sin(a)) * float(r)
			var ok: = true
			for dx in range(-8, 9, 2):
				for dz in range(-8, 9, 2):
					var p: = c + Vector3(float(dx), 0.0, float(dz))
					if game.map.is_solid_world(p) or not game.map.covers(p)\
					or game.arena.building_at(p) != null:
						ok = false
						break
				if not ok:
					break
			if ok:
				return c
	return Vector3.INF




static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	var dead: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and v.kind == Vehicle.Kind.T90 and v.team == 1 and v.dead:
			dead += 1
	r["mr_dead"] = dead
	r["mr_roofs"] = RoofStrike.net_hits



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  mortar roof: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails


	var applied: = int(last.get("mr_roofs", -1))
	var ok: = RoofStrike.hits >= 1 and applied >= 1 and applied >= RoofStrike.hits - 1\
	and applied <= RoofStrike.hits
	print("[nettest] %s  mortar roof: the host brought in %d roof piece(s) under its bombs, the joiner %d" % [
		"PASS" if ok else "FAIL", RoofStrike.hits, applied])
	fails += 0 if ok else 1
	var jd: = int(last.get("mr_dead", -1))
	var ok2: = tank_dead and jd >= 1
	print("[nettest] %s  Grads on a tank: dead on the host after %d rockets %s, and on the joiner %s" % [
		"PASS" if ok2 else "FAIL", _rounds, "yes" if tank_dead else "NO", "yes" if jd >= 1 else "NO"])
	fails += 0 if ok2 else 1
	var ok4: = grad_roof
	print("[nettest] %s  a Grad on a house's roof brought a piece in on the host: %s (the joiner's count is the line above)" % [
		"PASS" if ok4 else "FAIL", "yes" if grad_roof else "NO"])
	fails += 0 if ok4 else 1

	var ok3: = drone_ends.size() >= 2 and drone_ends[0] == "roof" and drone_ends[1] == "strike"
	print("[nettest] %s  drones at a man under a roof: the first ended '%s', the one after it '%s' (want roof, then strike)" % [
		"PASS" if ok3 else "FAIL", drone_ends[0] if drone_ends.size() > 0 else "-", 
		drone_ends[1] if drone_ends.size() > 1 else "-"])
	fails += 0 if ok3 else 1
	return fails
