class_name NetRepairTest
extends RefCounted










static var on: = UserArgs.args.has("--nettest-repair")
const STAGE: = 24.0

const ASK: = 30.0


static var _t: = 0.0
static var _hull: Vehicle = null
static var _hp0: = 0.0
static var _job_seen: = false
static var _hired: = 0
static var _first_t: = -1.0
static var _said_t: = -100.0

static var _ct: = 0.0
static var _asked: = false
static var _menu_up: = false
static var _menu_fix: = false
static var _held: = 0
static var _hull_id_hp: = 0.0
static var _hp_first: = -1.0
static var _hp_last: = -1.0
static var _ack_seen: = false


static func _their_side(game: Node) -> int:

	if game.get("net_game") != null and game.net_game.get("command") != null:
		return 1 - int(game.command.team) if UserArgs.args.has("--nettest-repair-other") else int(game.command.team)
	return 0


static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if _hull == null and _t >= STAGE:
		var team: = _their_side(game)
		var near: Soldier = null
		for s: Soldier in game.soldiers:
			if s.team == team and not s.dead and s.brain != null and not s.stowed():
				near = s
				break
		if near == null:
			return
		var none: Array[Vector3] = []
		var at: Vector3 = game._free_vehicle_spot(near.global_position + Vector3(6.0, 0.0, 6.0), none)
		_hull = game.spawn_rts_vehicle(team, at, Vehicle.Kind.LEOPARD)
		if _hull == null:
			print("[nettest] repair: no hull")
			return
		_hull.hp = _hull.max_hp() * 0.07
		_hull.stop()

		for k in 3:
			var br = game.spawn_rts_infantry(team, game._free_spot(at + Vector3(7.0 + float(k), 0.0, 4.0)), SoldierClass.Kind.RIFLEMAN)
			if br != null and br.body != null:
				br.body.force = near.force
		_hp0 = _hull.hp
		print("[nettest] repair: a Leopard of side %d at %.0f %%, by the side's men at %s" % [team, 100.0 * _hull.hp / _hull.max_hp(), str(at)])
	if _hull != null and is_instance_valid(_hull):
		var jobs: = RepairJobs.of(game)
		if jobs != null and not jobs._job_of(_hull).is_empty():
			_job_seen = true
		var n: = 0
		var said: = PackedStringArray()
		for s: Soldier in game.soldiers:
			if s.team == _hull.team and s.brain != null and s.brain.build_ordered:
				n += 1
				said.append("%s %s cell %s %.1f m off, order %.1f m off it, force %d" % [s.name, s.brain.state_name(), str(s.brain.dig_cell), 
					s.global_position.distance_to(_hull.global_position), s.brain.order_at.distance_to(_hull.global_position), int(s.force)])
		_hired = maxi(_hired, n)
		if n > 0 and _first_t < 0.0:
			_first_t = _t
		if n > 0 and _t - _said_t >= 4.0:
			_said_t = _t
			var jobs2: = RepairJobs.of(game)
			var job: Dictionary = jobs2._job_of(_hull) if jobs2 != null else {}
			var w = game.trench.works.get(job.get("cell", Vector2i(-9999, -9999))) if not job.is_empty() else null
			print("[nettest] repair: %.0f s: hp %.0f; job %s; work %s; %s" % [_t, _hull.hp, str(job.get("cell", "none")), 
				(str(w.get("done", -1.0)) + " team " + str(w.get("team", -1)) + " force " + str(w.get("force", "-")) + " meta " + str((w.get("meta", {}) as Dictionary).keys())) if w != null else "gone", 
				" | ".join(said)])


static func client_tick(game: Node) -> void :
	var delta: float = game.get_physics_process_delta_time()
	_ct += delta
	var cmd = game.command
	if cmd == null:
		return
	var v: Vehicle = null
	for h: Vehicle in game.vehicles:
		if is_instance_valid(h) and not h.dead and h.team == cmd.team and h.kind == Vehicle.Kind.LEOPARD and float(h.hp) < h.max_hp() * 0.5:
			v = h
			break
	if v == null:
		return
	if _hp_first < 0.0:
		_hp_first = float(v.hp)
	_hp_last = float(v.hp)
	if _asked or _ct < ASK:
		return
	_asked = true

	var near: Array = []
	for s: Soldier in game.soldiers:
		if s.team == cmd.team and not s.dead and s.brain != null and not s.stowed()\
		and s.global_position.distance_to(v.global_position) < 40.0:
			near.append(s)
	near.sort_custom( func(a, b) -> bool: return a.global_position.distance_to(v.global_position) < b.global_position.distance_to(v.global_position))
	var men: Array = []
	for s in near:
		if men.size() < 5:
			men.append(s.brain)
	cmd.selected_men = men
	_held = men.size()
	var r: bool = cmd._offer_ride(v)
	_menu_up = r and cmd._ride_menu.visible
	_menu_fix = cmd._ride_menu._fix.visible
	print("[nettest] repair: the joiner holds %d, the right-click's menu %s, REPAIR on it %s" % [_held, str(_menu_up), str(_menu_fix)])
	cmd._ride_menu.visible = false
	cmd._ride_chose(RideMenu.Choice.REPAIR)


static func report(_game: Node, r: Dictionary) -> void :
	if on:
		r["rep"] = [_held, _menu_up, _menu_fix, _hp_first, _hp_last]


static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	if _hull == null:
		print("[nettest] SKIP  repair: the stage did not run")
		return 0
	var r: Array = last.get("rep", [0, false, false, -1.0, -1.0])
	var hp_now: float = float(_hull.hp) if is_instance_valid(_hull) else -1.0
	var lines: = [
		[int(r[0]) > 0 and bool(r[1]), "repair: a joiner's right-click on the damaged Leopard opens the menu (%d men held)" % int(r[0])], 
		[bool(r[2]), "repair: REPAIR is on it"], 
		[_job_seen, "repair: its REPAIR staked the job on the host"], 
		[_hired > 0, "repair: %d men of its on the job" % _hired], 
		[hp_now > _hp0 + 1.0, "repair: the hull is mending on the host: %.0f from %.0f of %.0f" % [hp_now, _hp0, float(_hull.max_hp()) if is_instance_valid(_hull) else 0.0]], 
		[float(r[4]) > float(r[3]) + 1.0, "repair: and on the joiner's screen: %.0f from %.0f" % [float(r[4]), float(r[3])]], 
	]
	var fails: = 0
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
