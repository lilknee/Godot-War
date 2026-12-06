class_name StartBase
extends RefCounted


































const AHEAD: = 26.0
const BESIDE: = 22.0

const RINGS: Array[float] = [0.0, 5.0, 10.0, 16.0, 22.0, 30.0, 40.0, 52.0, 66.0, 84.0, 104.0, 128.0, 156.0]
const RING_STEPS: = 16

const STAND_OFF_ROAD: = 9.0


const CONSOLE_SHIFT: = 8.0

const OPENING_NEAR: = 24.0

const INTRO_ZOOM: = 36.0

const NEAR_HOME: = 260.0



const TREE_KEEP: = 15.0
const TRENCH_KEEP: = 17.0
const TREE_WEIGHT: = 6
const TRENCH_WEIGHT: = 12
const RING_WEIGHT: = 0.15


const STAGES_ITS_OWN: Array[String] = ["--fobtest", "--medictest", "--ammotest", "--dumptest", "--tunneltest"]


static var sites: = {}






static var wide_site_on: bool = not UserArgs.args.has("--oldstartsite")


const WIDE_WANTS: Array[Vector2] = [Vector2(1.5, 0.0), Vector2(-1.0, 0.0), Vector2(1.0, - AHEAD), Vector2(0.5, 0.0), 
	Vector2(1.0, 120.0), Vector2(0.0, 160.0), Vector2(1.0, -110.0), Vector2(2.0, 60.0), Vector2(-1.5, 60.0)]

static var owed: = false



static func enabled() -> bool:
	var a: PackedStringArray = UserArgs.args
	if a.has("--nostartfob"):
		return false
	if a.has("--startfob"):
		return true
	for s in a:
		for flag: String in STAGES_ITS_OWN:
			if s.begins_with(flag):
				return false
	var loop: = Engine.get_main_loop()
	return loop == null or loop.get_script() == null




static func wanted(g) -> bool:
	if not enabled() or g == null or g.cfg == null or g.cfg.mode != MatchConfig.Mode.RTS:
		return false
	if g.supply == null or not is_instance_valid(g.supply) or g.arena == null:
		return false
	return not (Hunt.on or Royale.on or g.campaign != null or g.sandbox != null or g._menu_backdrop)




static func lay(g) -> void :
	sites.clear()
	owed = false
	if Net.puppet() or not wanted(g):
		return
	var ng = g.get("net_game")
	if ng != null and is_instance_valid(ng) and ng.flags_host_due:
		owed = true
		return
	var net: SupplyNet = g.supply
	for team in g.cfg.teams:
		if team >= g.arena.spawns.size():
			continue

		var forces: = 1 if UserArgs.args.has("--oldforcestart") else maxi(net.forces_of(team), 1)
		for force in forces:

			if net.fobs_owned(team) <= force:
				_raise_one(g, net, team, force, forces)

	if Game.opening_hold:
		for sq in g.squads:
			if is_instance_valid(sq) and sq.player:
				sq.objective = g._opening_stand(sq.team, SupplyNet.squad_force(sq))


static func _raise_one(g, net: SupplyNet, team: int, force: int, forces: int) -> void :
	var t0: = Time.get_ticks_usec()

	HescoFob.placing_main = true
	var at: = _site(g, net, team, force, forces)
	HescoFob.placing_main = false
	var site_ms: = float(Time.get_ticks_usec() - t0) / 1000.0
	if at == Vector3.INF:
		push_warning("[startbase] no ground for team %d force %d's base near %v" % [team, force, g._home(team)])
		return
	SupplyNet.ordering_force = force if forces > 1 else -1
	var price: = net.fob_price(team)
	net.credit(team, price)
	net.link_to_gate = true


	OgHq.begin()
	var f: Fob = net.build_fob(at, team, true)
	OgHq.end()
	net.link_to_gate = false
	if f == null:
		net.spend(team, price)
		SupplyNet.ordering_force = -1
		push_warning("[startbase] team %d force %d's base was refused at %v" % [team, force, at])
		return
	SupplyNet.ordering_force = -1
	f.set_meta("paid", 0.0)
	if not f.built:
		g._medic_finish(f.site_cell, f)
	sites[Vector2i(team, force)] = at
	_raise_digger(g, f, team, force, forces)
	if g.get("_log"):
		print("[startbase] %s force %d: a base raised at (%.0f, %.0f), %.0f m from its start, its ground found in %.1f ms, up in %.1f ms" % [
			Game.TEAM_NAME[team % Game.TEAM_NAME.size()], force, at.x, at.z, at.distance_to(g._home(team)), site_ms, 
			float(Time.get_ticks_usec() - t0) / 1000.0 - site_ms])




static func _raise_digger(g, f: Fob, team: int, force: int, forces: int) -> void :
	if not DiggerWork.enabled:
		return
	var at: Vector3 = f.approach_point(g._home(team) + forward(g, team) * 200.0, Fob.HULL_CLEAR)
	SupplyNet.ordering_force = force if forces > 1 else -1
	var v: Vehicle = g.spawn_rts_vehicle(team, at, Vehicle.Kind.EXCAVATOR)
	SupplyNet.ordering_force = -1
	if v != null and g.get("_log"):
		print("[startbase] %s force %d: its digger at (%.0f, %.0f)" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], force, 
			at.x, at.z])




static func intro_at(g, at: Vector3) -> Vector3:
	if not wanted(g):
		return at
	var f: = _own_base(g)
	if f == null:
		return at

	var far: = Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length()
	var mid: = at.lerp(f.global_position, maxf(0.5, 1.0 - OPENING_NEAR / maxf(far, 1.0))) + _screen_right() * CONSOLE_SHIFT
	return Vector3(mid.x, 0.0, mid.z)



static func _screen_right() -> Vector3:
	return Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(Game.DEFAULT_CAM_YAW))




static func _own_base(g) -> Fob:
	var team: int = g.player_team
	var home: Vector3 = g._home(team)
	var net: SupplyNet = g.supply
	var mine: Array[Fob] = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.global_position.distance_to(home) < NEAR_HOME:
			mine.append(f)
	if mine.is_empty():
		return null
	var fwd: = forward(g, team)
	var across: = Vector3( - fwd.z, 0.0, fwd.x)
	var by_lane: = func(a: Fob, b: Fob) -> bool:
		return (a.global_position - home).dot(across) < (b.global_position - home).dot(across)
	mine.sort_custom(by_lane)
	if maxi(net.forces_of(team), 1) > 1:
		return mine[clampi(int(g.player_force), 0, mine.size() - 1)]
	return mine[0]



static func forward(g, team: int) -> Vector3:
	var home: Vector3 = g._home(team)
	var ahead: Vector3 = g.default_objective(team, home) - home
	ahead.y = 0.0
	return ahead.normalized() if ahead.length_squared() > 1.0 else g._inward(team)





static func _site(g, net: SupplyNet, team: int, force: int, forces: int) -> Vector3:
	var fwd: = forward(g, team)
	var across: = Vector3( - fwd.z, 0.0, fwd.x)

	var side: = -1.0 if across.dot(_screen_right()) > 0.0 else 1.0
	var lane: = side * BESIDE if forces <= 1\
	else (float(force) - float(forces - 1) * 0.5) * (net.start_lane() + 2.0)
	var want: Vector3 = g._home(team) + fwd * AHEAD + across * lane
	var at: = _site_near(g, net, team, want, fwd, across)
	if at != Vector3.INF or not wide_site_on:
		return at

	for w: Vector2 in WIDE_WANTS:
		var lw: float = lane * w.x if absf(lane) > 1.0 else BESIDE * w.x * side
		at = _site_near(g, net, team, g._home(team) + fwd * (AHEAD + w.y) + across * lw, fwd, across)
		if at != Vector3.INF:
			push_warning("[startbase] team %d force %d's base: no ground by its lane, stood at %v instead" % [team, force, at])
			return at
	return Vector3.INF




static func _site_near(g, net: SupplyNet, team: int, want: Vector3, fwd: Vector3, across: Vector3) -> Vector3:
	var first: = Vector3.INF
	var best: = Vector3.INF
	var best_score: = INF
	for r: float in RINGS:
		var steps: = 1 if r <= 0.0 else RING_STEPS
		for k in steps:
			var a: = TAU * float(k) / float(steps)
			var p: = want + (across * cos(a) + fwd * sin(a)) * r
			p.y = 0.0
			if net.placement_error(p, team, true) != "":
				continue
			if first == Vector3.INF:
				first = p
			var mess: = _clutter(g, net, team, p)
			var score: = float(mess) + r * RING_WEIGHT
			if score >= best_score:
				continue
			if not _road_home(net, team, p):
				continue
			if mess == 0:
				return p
			best = p
			best_score = score
	return best if best != Vector3.INF else first





static func _clutter(g, net: SupplyNet, team: int, at: Vector3) -> int:
	var mess: = 0
	var ar: Arena = g.arena
	var apron: = net._apron_at(at, team)
	if ar.growth != null:
		mess += ar.growth.trees_near(at, TREE_KEEP).size() * TREE_WEIGHT
		mess += ar.growth.trees_near(apron, TREE_KEEP * 0.5).size() * TREE_WEIGHT
	var tr = g.trench
	if tr != null and (tr.near_dug(at, TRENCH_KEEP) or tr.near_dug(apron, TRENCH_KEEP * 0.5)):
		mess += TRENCH_WEIGHT

	var m = g.map
	if m != null:
		var ground: Rect2 = net.base_ground(at, team)
		var a: Vector2i = m.world_to_fine(Vector3(ground.position.x, 0.0, ground.position.y))
		var b: Vector2i = m.world_to_fine(Vector3(ground.end.x, 0.0, ground.end.y))
		for j in range(a.y, b.y + 1):
			for i in range(a.x, b.x + 1):
				if m.solid[j * m.N + i] != 0:
					mess += 1
	return mess



static func _road_home(net: SupplyNet, team: int, at: Vector3) -> bool:
	if team >= net.gates.size() or net.gates[team] == Vector3.INF:
		return true
	var apron: = net._apron_at(at, team)
	var gate: Vector3 = net.gates[team]
	return not net._road_between(Vector2(apron.x, apron.z), Vector2(gate.x, gate.z), SupplyNet.ROAD_W).is_empty()




static func stand(g, team: int, force: int) -> Vector3:
	var key: = Vector2i(team, maxi(force, 0))
	if not sites.has(key):
		return Vector3.INF
	var at: Vector3 = sites[key]
	var fwd: = forward(g, team)
	var across: = Vector3( - fwd.z, 0.0, fwd.x)
	var inner: = -1.0 if (at - g._home(team)).dot(across) >= 0.0 else 1.0
	var ahead: = Game.OPENING_WALK - AHEAD
	var tries: Array[Vector3] = [at + fwd * ahead + across * (inner * BESIDE), 
		at + fwd * ahead - across * (inner * BESIDE), 
		at + fwd * (Fob.pad_for(true) * 0.5 + ahead)]
	var net: SupplyNet = g.supply
	for p: Vector3 in tries:
		if net.off_supply_road(p, STAND_OFF_ROAD):
			return g._free_spot(p)
	return g._free_spot(tries[0])
