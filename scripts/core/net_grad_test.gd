class_name NetGradTest
extends RefCounted



















static var on: = UserArgs.args.has("--nettest-grad")


static var _t: = 0.0
static var _stage: = 0
static var _grad: Vehicle = null
static var host_fired: = 0

static var host_heading: = 0.0
static var host_rise: = 0.0
static var _said: = PackedStringArray()

static var _seen: = false
static var _tornado: = false
static var _laid: = false
static var _heading: = 0.0
static var _rise: = 0.0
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



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	if _stage >= 1 and _stage <= 2 and ( not is_instance_valid(_grad) or _grad.dead):
		_said.append("the Grad was lost at step %d before its staging was done" % _stage)
		_stage = 9
		return
	match _stage:
		0:
			if _t < 5.0:
				return
			var none: Array[Vector3] = []
			var at: Vector3 = game._free_vehicle_spot(game._home(1) + game._inward(1) * 45.0, none)
			_grad = game.spawn_rts_vehicle(1, at, Vehicle.Kind.GRAD)
			if _grad == null or not (_grad.launcher is GradLauncher) or _grad.launcher is TosLauncher:
				_said.append("no Grad could be put down")
				_stage = 9
				return
			_grad.look_at(_grad.global_position + game._inward(1), Vector3.UP)
			_grad.cancel_orders()

			_grad.player = true
			_grad.hp = 100000.0
			_stage = 1
			_t = 0.0
		1:
			if _t < 3.0:
				return
			var inward: Vector3 = game._inward(1)
			var side: = Vector3( - inward.z, 0.0, inward.x)
			var reach: = clampf(90.0, GradLauncher.min_range() + 10.0, GradLauncher.max_range() - 10.0)
			var to: Vector3 = _grad.global_position + inward * reach + side * 25.0
			if not _grad.launcher.fire_mission(to, GradLauncher.SHEAF_MIN):
				_said.append("the host's Grad refused its mission: %s" % _grad.launcher.refusal(to))
				_stage = 9
				return
			_stage = 2
			_t = 0.0
		2:
			var l: = _grad.launcher as GradLauncher
			if l.state == GradLauncher.State.FIRING:
				var b: = bore_of(_grad)
				if b != Vector3.ZERO:
					host_heading = _heading_of(b)
					host_rise = _rise_of(b)
			if l.fired < GradLauncher.ROUNDS and l.state != GradLauncher.State.REARM_DRIVE and _t < 40.0:
				return
			host_fired = l.fired
			print("[nettest] host: Grad staged: %d fired, laid at heading %.1f, rise %.1f deg"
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
		if not is_instance_valid(v) or not v.net_puppet or v.kind != Vehicle.Kind.GRAD:
			continue
		_seen = true
		var model: = v.get_node_or_null("Model") as Node3D
		if model != null and model.get_node_or_null("Body/Rack/Cradle/Muzzle") != null:
			_tornado = true
		var b: = bore_of(v)
		if b == Vector3.ZERO:
			continue


		var up: = _rise_of(b)
		if up > 20.0 and ( not _laid or up > _rise):
			_laid = true
			_heading = _heading_of(b)
			_rise = up


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["grad_seen"] = _seen
	r["grad_tornado"] = _tornado
	r["grad_laid"] = _laid
	r["grad_heading"] = _heading
	r["grad_rise"] = _rise
	r["grad_rockets"] = _rockets.size()



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  Grad: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 6:
		print("[nettest] SKIP  Grad: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var dh: = absf(wrapf(float(last.get("grad_heading", 999.0)) - host_heading, -180.0, 180.0))
	var dr: = absf(float(last.get("grad_rise", 999.0)) - host_rise)
	var lines: = [
		[bool(last.get("grad_seen", false)), "the joiner drew the Grad"], 
		[bool(last.get("grad_tornado", false)), "...wearing the Tornado-G (Body/Rack/Cradle/Muzzle)"], 
		[bool(last.get("grad_laid", false)) and dh < 4.0 and dr < 3.0, 
			"...its rack laid as the host's (heading %.1f vs %.1f, rise %.1f vs %.1f deg)"
			%[float(last.get("grad_heading", 0.0)), host_heading, float(last.get("grad_rise", 0.0)), host_rise]], 
		[int(last.get("grad_rockets", 0)) >= host_fired - 3, 
			"...its rockets in the air (%d drawn, host fired %d)" % [int(last.get("grad_rockets", 0)), host_fired]], 
	]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
