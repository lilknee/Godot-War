class_name NetTosTest
extends RefCounted




















static var on: = UserArgs.args.has("--nettest-tos")


static var _t: = 0.0
static var _stage: = 0
static var _tos: Vehicle = null
static var host_fired: = 0
static var host_cooked: = false

static var _his: = false
static var joiner_planned: = false
static var _said: = PackedStringArray()

static var _seen: = false
static var _laid: = false
static var _min_rounds: = 99
static var _refill: = 0
static var _rockets: = {}
static var _cook: = false
static var _gone: = false
static var _emptied: = false
static var _sent: = false
static var _seen_ms: = 0



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta

	if _stage >= 1 and _stage <= 4 and ( not is_instance_valid(_tos) or (_tos.dead and _stage < 4)):
		_said.append("the TOS-1A was lost at step %d before its staging was done" % _stage)
		_stage = 9
		return
	match _stage:
		0:
			if _t < 5.0:
				return
			var none: Array[Vector3] = []
			var at: Vector3 = game._free_vehicle_spot(game._home(1) + game._inward(1) * 45.0, none)
			_tos = game.spawn_rts_vehicle(1, at, Vehicle.Kind.TOS)
			if _tos == null or not (_tos.launcher is TosLauncher):
				_said.append("no TOS-1A could be put down")
				_stage = 9
				return
			_tos.look_at(_tos.global_position + game._inward(1), Vector3.UP)
			_tos.cancel_orders()

			_tos.player = true
			_tos.hp = 100000.0
			_his = game.human_team(1)
			_stage = 1
			_t = 0.0
		1:
			if _t < 3.0:
				return
			var l1: = _tos.launcher as TosLauncher

			if _his:
				if l1.fired > 0 or l1.state != GradLauncher.State.IDLE:
					joiner_planned = true
					print("[nettest] host: the joiner's TOS plan taken, %d points" % l1.last_plan.size())
					_stage = 2
					_t = 0.0
					return
				if _t < 30.0:
					return
				print("[nettest] host: no plan from the joiner in 27 s; the host's own fired")
			if not l1.fire_plan(plan_points(game, _tos)):
				_said.append("the host's TOS refused its plan")
				_stage = 9
				return
			_stage = 2
			_t = 0.0
		2:
			var l: = _tos.launcher as TosLauncher
			if l.rounds > 0 and _t < 30.0:
				return
			host_fired = l.fired
			_stage = 3
			_t = 0.0
		3:

			if _t < 4.0:
				return
			var l: = _tos.launcher as TosLauncher
			_tos.cancel_orders()
			l.state = GradLauncher.State.IDLE
			l.rounds = TosLauncher.TOS_ROUNDS
			l._sync_noses()
			_stage = 4
			_t = 0.0
		4:
			if _t < 4.0:
				return
			_tos.hp = _tos.max_hp()
			_tos.take_blast(_tos.max_hp() * 4.0)
			host_cooked = _tos.dead and not _tos.visible
			print("[nettest] host: TOS-1A staged: %d fired, killed loaded (gone %s)"
				%[host_fired, str(host_cooked)])
			_stage = 5
			_t = 0.0
		5:
			if _t < 8.0:
				return
			_stage = 6





static func plan_points(game: Node, v: Vehicle) -> Array:
	var inward: Vector3 = game._inward(v.team)
	var side: = Vector3( - inward.z, 0.0, inward.x)
	var pts: Array = []
	for k in 3:
		pts.append_array(TosLauncher.around(v.global_position + inward * (75.0 + 10.0 * k)
			+ side * (-20.0 + 20.0 * k), 8))
	return pts



static func client_tick(game: Node) -> void :
	for c in game.get_children():
		if c is TosRocket and (c as TosRocket).net_cosmetic:
			_rockets[c.get_instance_id()] = true
		elif c is TosCookoff:
			_cook = true
	var any: = false
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.kind != Vehicle.Kind.TOS:
			continue
		any = true
		_seen = true
		var l: = v.launcher as TosLauncher
		if l == null:
			continue

		if _seen_ms == 0:
			_seen_ms = Time.get_ticks_msec()
		if not _sent and int(game.player_team) == v.team and l.rounds >= TosLauncher.TOS_ROUNDS\
		and Time.get_ticks_msec() - _seen_ms > 4000 and game.command != null:
			_sent = true
			game.command._commit_tos_plan(v, plan_points(game, v))
			print("[nettest] joiner: the TOS plan sent to the host")
		if l._elev > deg_to_rad(8.0):
			_laid = true
		_min_rounds = mini(_min_rounds, l.rounds)
		if l.rounds == 0:
			_emptied = true
		if _emptied:
			_refill = maxi(_refill, l.rounds)
		if v.dead and not v.visible:
			_gone = true
	if _seen and not any and _cook:
		_gone = true


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["tos_seen"] = _seen
	r["tos_laid"] = _laid
	r["tos_rockets"] = _rockets.size()
	r["tos_min_rounds"] = _min_rounds
	r["tos_refill"] = _refill
	r["tos_cook"] = _cook
	r["tos_gone"] = _gone
	r["tos_sent"] = _sent



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  TOS-1A: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 6:
		print("[nettest] SKIP  TOS-1A: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var lines: = [
		[bool(last.get("tos_seen", false)), "the joiner drew the TOS-1A"], 
		[bool(last.get("tos_laid", false)), "...its box laid for the plan"], 
		[int(last.get("tos_rockets", 0)) >= host_fired - 2, 
			"...its rockets in the air (%d drawn, host fired %d)" % [int(last.get("tos_rockets", 0)), host_fired]], 
		[int(last.get("tos_min_rounds", 99)) <= 2, 
			"...the noses gone from the box (fewest %d)" % int(last.get("tos_min_rounds", 99))], 
		[int(last.get("tos_refill", 0)) >= TosLauncher.TOS_ROUNDS - 2, 
			"...and back with the load (%d)" % int(last.get("tos_refill", 0))], 
		[host_cooked and bool(last.get("tos_cook", false)), "the cook-off drawn on the joiner"], 
		[bool(last.get("tos_gone", false)), "...and the hull gone there as on the host"], 
	]
	if _his:
		lines.push_front([bool(last.get("tos_sent", false)) and joiner_planned, 
			"THE JOINER'S TOS PLAN: sent by him, carried out on the host (sent %s, taken %s)"
			%[str(last.get("tos_sent", false)), str(joiner_planned)]])
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
