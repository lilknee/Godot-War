class_name NetBm13Test
extends RefCounted

















static var on: = UserArgs.args.has("--nettest-bm13")


static var _t: = 0.0
static var _stage: = 0
static var _bm: Vehicle = null
static var _side: = -1
static var host_fired: = 0
static var host_heading: = 0.0
static var host_rise: = 0.0
static var _said: = PackedStringArray()

static var _seen: = false
static var _model: = false
static var _laid: = false
static var _heading: = 0.0
static var _rise: = 0.0
static var _full: = 0
static var _empty: = 99
static var _screw_off: = 0.0
static var _rockets: = {}



static func bore_of(v: Vehicle) -> Vector3:
	if v == null or v.launcher == null:
		return Vector3.ZERO
	var c: = v.launcher.get("_cradle") as Node3D
	if c == null or not c.is_inside_tree():
		return Vector3.ZERO
	return - c.global_transform.basis.z.normalized()


static func _heading_of(b: Vector3) -> float:
	return rad_to_deg(atan2(b.x, b.z))


static func _rise_of(b: Vector3) -> float:
	return rad_to_deg(asin(clampf(b.y, -1.0, 1.0)))



static func _shown(l: Bm13Launcher) -> int:
	var n: = 0
	for r in l._rockets:
		if r.visible:
			n += 1
	return n



static func _screw_gap(l: Bm13Launcher) -> float:
	if l._screw == null or l._screw_head == null or l._cradle == null:
		return 0.0
	var end_now: Vector3 = l._screw.position + l._screw.basis * l._screw_rest
	return end_now.distance_to(l._cradle.transform * l._screw_head.position)



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	if _stage >= 1 and _stage <= 2 and ( not is_instance_valid(_bm) or _bm.dead):
		_said.append("the BM-13 was lost at step %d before its staging was done" % _stage)
		_stage = 9
		return
	match _stage:
		0:
			if _t < 5.0:
				return
			for t in 2:
				if Game.faction_of(t) == Faction.Kind.REBELS:
					_side = t
			if _side < 0:
				_said.append("no REBELS side to stage on (run with --faction=rebels or --enemy=rebels)")
				_stage = 9
				return
			var none: Array[Vector3] = []
			var at: Vector3 = game._free_vehicle_spot(game._home(_side) + game._inward(_side) * 45.0, none)
			_bm = game.spawn_rts_vehicle(_side, at, Vehicle.Kind.BM13)
			if _bm == null or not (_bm.launcher is Bm13Launcher):
				_said.append("no BM-13 could be put down")
				_stage = 9
				return
			_bm.look_at(_bm.global_position + game._inward(_side), Vector3.UP)
			_bm.cancel_orders()

			_bm.player = true
			_bm.hp = 100000.0
			_stage = 1
			_t = 0.0
		1:
			if _t < 3.0:
				return
			var reach: = clampf(Bm13Launcher.bm_max_range() * 0.6, Bm13Launcher.bm_min_range() + 10.0, 
				Bm13Launcher.bm_max_range() - 10.0)
			var to: Vector3 = _bm.global_position - _bm.global_transform.basis.z * reach
			if not _bm.launcher.fire_mission(to, GradLauncher.SHEAF_MIN):
				_said.append("the host's BM-13 refused its mission: %s" % _bm.launcher.refusal(to))
				_stage = 9
				return
			_stage = 2
			_t = 0.0
		2:
			var l: = _bm.launcher as Bm13Launcher
			if l.state == GradLauncher.State.FIRING:
				var b: = bore_of(_bm)
				if b != Vector3.ZERO:
					host_heading = _heading_of(b)
					host_rise = _rise_of(b)
			if l.fired < Bm13Launcher.BM_ROUNDS and l.state != GradLauncher.State.REARM_DRIVE and _t < 40.0:
				return
			host_fired = l.fired
			print("[nettest] host: BM-13 staged: %d fired, laid at heading %.1f, rise %.1f deg"
				%[host_fired, host_heading, host_rise])
			_stage = 3
			_t = 0.0
		3:
			if _t < 6.0:
				return
			_stage = 6



static func client_tick(game: Node) -> void :
	for c in game.get_children():
		if c is GradRocket and not (c is TosRocket) and (c as GradRocket).net_cosmetic:
			_rockets[c.get_instance_id()] = true
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.kind != Vehicle.Kind.BM13:
			continue
		_seen = true
		var model: = v.get_node_or_null("Model") as Node3D
		if model != null and model.get_node_or_null("Body/Rack/Cradle/Rail0") != null\
		and model.get_node_or_null("Body/Rack/Cradle/Rocket0") != null:
			_model = true
		if not (v.launcher is Bm13Launcher):
			continue
		var l: = v.launcher as Bm13Launcher
		var shown: = _shown(l)
		_full = maxi(_full, shown)

		if _full >= Bm13Launcher.BM_ROUNDS and l.rounds == 0:
			_empty = mini(_empty, shown)
		_screw_off = maxf(_screw_off, _screw_gap(l))
		var b: = bore_of(v)
		if b == Vector3.ZERO:
			continue
		var up: = _rise_of(b)
		if up > 18.0 and ( not _laid or up > _rise):
			_laid = true
			_heading = _heading_of(b)
			_rise = up


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["bm13_seen"] = _seen
	r["bm13_model"] = _model
	r["bm13_laid"] = _laid
	r["bm13_heading"] = _heading
	r["bm13_rise"] = _rise
	r["bm13_full"] = _full
	r["bm13_empty"] = _empty
	r["bm13_screw"] = _screw_off
	r["bm13_rockets"] = _rockets.size()



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  BM-13: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 6:
		print("[nettest] SKIP  BM-13: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var dh: = absf(wrapf(float(last.get("bm13_heading", 999.0)) - host_heading, -180.0, 180.0))
	var dr: = absf(float(last.get("bm13_rise", 999.0)) - host_rise)
	var lines: = [
		[bool(last.get("bm13_seen", false)), "the joiner drew the BM-13"], 
		[bool(last.get("bm13_model", false)), "...wearing its own model (the rails' noses and rockets)"], 
		[bool(last.get("bm13_laid", false)) and dh < 4.0 and dr < 3.0, 
			"...its rails laid as the host's (heading %.1f vs %.1f, rise %.1f vs %.1f deg)"
			%[float(last.get("bm13_heading", 0.0)), host_heading, float(last.get("bm13_rise", 0.0)), host_rise]], 
		[float(last.get("bm13_screw", 9.0)) < 0.02, "...the elevating screw on its head as they rose (%.3f m off at most)"
			%float(last.get("bm13_screw", 9.0))], 
		[int(last.get("bm13_full", 0)) == Bm13Launcher.BM_ROUNDS and int(last.get("bm13_empty", 99)) == 0, 
			"...seven rockets on its rails before the salvo, none after it (%d, %d)"
			%[int(last.get("bm13_full", 0)), int(last.get("bm13_empty", 99))]], 
		[int(last.get("bm13_rockets", 0)) >= host_fired - 1, 
			"...its rockets in the air (%d drawn, host fired %d)" % [int(last.get("bm13_rockets", 0)), host_fired]], 
	]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
