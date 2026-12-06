extends RefCounted























static var on: = UserArgs.args.has("--nettest-ugv")


static var _t: = 0.0
static var _stage: = 0
static var _mine: Vehicle = null
static var _his: Vehicle = null

static var _his_made: = false
static var _start: = Vector3.INF
static var host_moved: = 0.0
static var host_blown: = false
static var host_his_blown: = false

static var _shot: Vehicle = null
static var _shot_made: = false
static var _cooks0: = 0
static var host_shot_dead: = false
static var _said: = PackedStringArray()

static var _seen: = {}
static var _sent: = false
static var _his_seen_ms: = 0



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 5.0:
				return
			if not Faction.fields(Game.faction_of(0), Vehicle.Kind.UGV):
				_said.append("side 0 is %s, which fields no land drone: run it with --faction=rebels"
					%Faction.NAME[Game.faction_of(0)])
				_stage = 9
				return
			var none: Array[Vector3] = []





			var at: Vector3 = game._free_vehicle_spot(game._home(0) + game._inward(0) * 80.0, none)
			_mine = game.spawn_rts_vehicle(0, at, Vehicle.Kind.UGV)
			if _mine == null:
				_said.append("no land drone could be put down")
				_stage = 9
				return
			_mine.player = true
			_mine.cancel_orders()

			if game.human_team(1) and Faction.fields(Game.faction_of(1), Vehicle.Kind.UGV):
				var at1: Vector3 = game._free_vehicle_spot(game._home(1) + game._inward(1) * 65.0, none)
				_his = game.spawn_rts_vehicle(1, at1, Vehicle.Kind.UGV)
				if is_instance_valid(_his):
					_his_made = true
					_his.player = true
					_his.cancel_orders()
			_stage = 1
			_t = 0.0
		1:
			if _t < 3.0:
				return
			if not is_instance_valid(_mine) or _mine.dead:
				_said.append("the host's land drone was lost before it drove")
				_stage = 9
				return
			_start = _mine.global_position
			_mine.order_to(_mine.global_position + game._inward(0) * 30.0)
			if _his_made and is_instance_valid(_his):
				_his.order_to(_his.global_position + game._inward(1) * 30.0)
			_stage = 2
			_t = 0.0
		2:
			if is_instance_valid(_mine) and not _mine.dead:
				host_moved = maxf(host_moved, _flat(_mine.global_position, _start))
			if _t < 8.0:
				return
			host_blown = is_instance_valid(_mine) and not _mine.dead and Vehicle.UGV_HULL.detonate(_mine)
			print("[nettest] host: land drone drove %.1f m and was blown: %s" % [host_moved, str(host_blown)])
			_stage = 3
			_t = 0.0
		3:

			if _his_made:
				if not is_instance_valid(_his) or _his.dead:
					host_his_blown = Vehicle.UGV_HULL.detonations >= 2
					print("[nettest] host: the joiner's land drone went up (%s)" % str(host_his_blown))
					_stage = 4
					_t = 0.0
					return
				if _t < 30.0:
					return
				print("[nettest] host: no DETONATE from the joiner in 30 s")
			if _t > 4.0:
				_stage = 4
				_t = 0.0
		4:



			if not _shot_made:
				_shot_made = true
				var none: Array[Vector3] = []
				var at: Vector3 = game._free_vehicle_spot(game._home(0) + game._inward(0) * 95.0, none)
				_shot = game.spawn_rts_vehicle(0, at, Vehicle.Kind.UGV)
				if not is_instance_valid(_shot):
					_said.append("no land drone could be put down to be shot")
					_stage = 9
					return
				_shot.player = true
				_shot.cancel_orders()
				_cooks0 = Vehicle.UGV_HULL.cookoffs
				_t = 0.0
				return
			if not is_instance_valid(_shot) or _shot.dead:

				if _t > 4.0:
					host_shot_dead = Vehicle.UGV_HULL.cookoffs > _cooks0
					print("[nettest] host: land drone shot with %d rifle rounds, its bombs set off: %s" % [
						int(Vehicle.UGV_HULL.ROUND_HITS), str(host_shot_dead)])
					_stage = 5
				return
			if _t < 3.0:
				return
			var from: Vector3 = _shot.global_position - game._inward(0) * 30.0 + Vector3.UP
			for i in int(Vehicle.UGV_HULL.ROUND_HITS):
				Vehicle.UGV_HULL.round_hit(_shot, 1.0, from, null)
			_t = 0.0



static func client_tick(game: Node) -> void :
	var here: = {}
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.kind != Vehicle.Kind.UGV:
			continue
		var id: int = v.get_instance_id()
		here[id] = true
		var e: Dictionary = _seen.get(id, {"team": v.team, "start": v.global_position, "moved": 0.0, 
			"whips": 0, "lamp": false, "gone": false})
		e.moved = maxf(float(e.moved), _flat(v.global_position, e.start))
		e.whips = maxi(int(e.whips), v.aerials.whips.size() if v.aerials != null else 0)
		e.lamp = bool(e.lamp) or (v.ugv != null and v.ugv._lamp != null)
		if v.dead or not v.visible:
			e.gone = true
		_seen[id] = e


		if not _sent and v.team == 1 and int(game.player_team) == 1 and not v.dead and game.command != null:
			if _his_seen_ms == 0:
				_his_seen_ms = Time.get_ticks_msec()
			elif Time.get_ticks_msec() - _his_seen_ms > 14000:
				_sent = true
				game.command.selected_vehicles = [v]
				game.command.ugv_card_press()
				print("[nettest] joiner: DETONATE pressed on his land drone")

	for id in _seen:
		if not here.has(id):
			(_seen[id] as Dictionary).gone = true


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	var n: = 0
	var moved: = 0.0
	var whips: = 0
	var lamp: = false
	var gone: = 0
	for id in _seen:
		var e: Dictionary = _seen[id]
		n += 1
		moved = maxf(moved, float(e.moved))
		whips = maxi(whips, int(e.whips))
		lamp = lamp or bool(e.lamp)
		if bool(e.gone):
			gone += 1
	r["ugv_seen"] = n
	r["ugv_moved"] = moved
	r["ugv_whips"] = whips
	r["ugv_lamp"] = lamp
	r["ugv_gone"] = gone
	r["ugv_blasts"] = Vehicle.UGV_HULL.blasts_drawn
	r["ugv_deaths"] = Vehicle.UGV_HULL.deaths_drawn
	r["ugv_vanished"] = Vehicle.UGV_HULL.vanished
	r["ugv_sent"] = _sent



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  land drone: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  land drone: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var want: = 2 if _his_made else 1
	var lines: = [
		[int(last.get("ugv_seen", 0)) >= want, "the joiner drew the land drone%s (%d)" % ["s" if want > 1 else "", 
			int(last.get("ugv_seen", 0))]], 
		[int(last.get("ugv_whips", 0)) == 3 and bool(last.get("ugv_lamp", false)), 
			"...its three whips and its lamp, each screen's own"], 
		[host_moved > 15.0 and float(last.get("ugv_moved", 0.0)) > 15.0, 
			"...driven off: %.1f m there, %.1f on the host" % [float(last.get("ugv_moved", 0.0)), host_moved]], 
		[host_blown and int(last.get("ugv_blasts", 0)) >= 1, 
			"...blown on the host, its blast drawn there at its own size (%d)" % int(last.get("ugv_blasts", 0))], 
		[int(last.get("ugv_gone", 0)) >= 1 and int(last.get("ugv_vanished", 0)) >= 1, 
			"...and nothing left of it there (%d gone)" % int(last.get("ugv_gone", 0))], 
	]
	if _his_made:
		lines.append([bool(last.get("ugv_sent", false)) and host_his_blown, 
			"the joiner's DETONATE carried out on the host (sent %s, blown %s)" % [str(last.get("ugv_sent", false)), 
			str(host_his_blown)]])

	lines.append([host_shot_dead and int(last.get("ugv_deaths", 0)) >= 1
		and int(last.get("ugv_gone", 0)) >= want + 1, 
		"a land drone shot dead on the host: its bombs drawn there at a kill's size (%d), gone (%d of %d)" % [
		int(last.get("ugv_deaths", 0)), int(last.get("ugv_gone", 0)), int(last.get("ugv_seen", 0))]])
	for l in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		fails += 0 if bool(l[0]) else 1
	return fails


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
