class_name NetPitTest
extends RefCounted


















static var on: = UserArgs.args.has("--nettest-pithulls")


static var _t: = 0.0
static var _stage: = 0
static var _gun: Vehicle = null
static var _grad: Vehicle = null
static var _pit0: TankPit = null
static var _pit1: TankPit = null
static var _pit2: TankPit = null
static var _pit3: TankPit = null
static var _sam: Vehicle = null
static var host_sam_roll: = 0.0


static var _pit4: TankPit = null
static var _kub: Vehicle = null
static var host_kub_roll: = 0.0
static var _pit5: TankPit = null
static var _tall: Vehicle = null
static var _digger: Vehicle = null
static var _r0: = 0
static var _f1: = 0
static var _said: = PackedStringArray()
static var host_axle: = Vector3.INF
static var host_yaw: = 0.0
static var host_roll: = 0.0
static var host_ridge: = 0.0
static var host_bay: = 0.0
static var host_dug: = 0.0

static var _lorry_low: = 0.0
static var _grad_low: = 0.0
static var _gun_low: = 0.0
static var _gun_lat: = 0.0
static var _gun_seen: = false
static var _gun_axle: = Vector3.INF
static var _gun_yaw: = 0.0
static var _roll_top: = 0.0
static var _sam_low: = 0.0
static var _sam_seen: = false
static var _sam_roll_top: = 0.0
static var _sam_roll_last: = 1.0
static var _kub_low: = 0.0
static var _kub_seen: = false
static var _kub_roll_top: = 0.0
static var _kub_roll_last: = 1.0
static var _tall_low: = 0.0
static var _tall_seen: = false
static var _tall_roll_last: = 0.0
static var _ridge: = 0.0
static var _bay: = 0.0
static var _built: = 0




const APART: = 45.0


static func _dig(game: Node, team: int, away: Array = []) -> TankPit:
	var home: Vector3 = game._home(team)
	var inward: Vector3 = game._inward(team)
	var y: = TankPit.snap_yaw(atan2(inward.x, inward.z))
	for rr: float in [46.0, 62.0, 80.0, 100.0, 125.0, 150.0]:
		for k in 15:
			var at: Vector3 = home + inward * rr + inward.rotated(Vector3.UP, PI * 0.5) * (float(k) - 7.0) * 10.0
			var near: = false
			for q: TankPit in away:
				if is_instance_valid(q) and q.global_position.distance_to(at) < APART:
					near = true
			if near or TankPit.placement_error(game, at, team, y) != "":
				continue
			var p: TankPit = game.build_tank_pit(at, team, y)
			if p != null:
				return p
	return null


static func _hull(game: Node, team: int, kind: int, p: TankPit) -> Vehicle:
	var none: Array[Vector3] = []
	var at: Vector3 = game._free_vehicle_spot(p.axis_point(p.ramp_top_z() - 28.0), none)
	var v: Vehicle = game.spawn_rts_vehicle(team, at, kind)
	if v != null:
		v.cancel_orders()

		v.player = true
		v.hp = 100000.0
	return v



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 5.0:
				return
			_pit0 = _dig(game, 0)
			_pit1 = _dig(game, 1)
			if _pit0 == null or _pit1 == null:
				_said.append("no ground took a pit")
				_stage = 9
				return
			_pit0.finish_now()
			_pit1.finish_now()
			_gun = _hull(game, 0, Vehicle.Kind.ARTILLERY, _pit0)
			_grad = _hull(game, 1, Vehicle.Kind.GRAD, _pit1)
			_pit3 = _dig(game, 0, [_pit0, _pit1])
			if _pit3 == null:
				_said.append("no ground took the Gepard's pit")
				_stage = 9
				return
			_pit3.finish_now()
			_sam = _hull(game, 0, Vehicle.Kind.SAM, _pit3)
			_pit4 = _dig(game, 1, [_pit0, _pit1, _pit3])
			_pit5 = _dig(game, 0, [_pit0, _pit1, _pit3, _pit4])
			if _pit4 == null or _pit5 == null:
				_said.append("no ground took the Kub's or the bridge tank's pit")
				_stage = 9
				return
			_pit4.finish_now()
			_pit5.finish_now()
			_kub = _hull(game, 1, Vehicle.Kind.SAM, _pit4)
			_tall = _hull(game, 0, Vehicle.Kind.BRIDGE, _pit5)
			_stage = 1
			_t = 0.0
		1:
			if _t < 2.0:
				return
			if _gun == null or _grad == null or not _pit0.fits(_gun.kind) or not _pit1.fits(_grad.kind):
				_said.append("the hulls were not made, or did not fit: %s / %s" % [str(_gun), str(_grad)])
				_stage = 9
				return
			if _sam == null or _sam.aad == null or not _pit3.fits(_sam.kind):
				_said.append("the Gepard was not made, or did not fit: %s (%s)" % [str(_sam), _pit3.fit_error(Vehicle.Kind.SAM)])
				_stage = 9
				return
			_gun.enter_pit(_pit0)
			_grad.enter_pit(_pit1)
			_sam.enter_pit(_pit3)
			if _kub == null or _kub.aad == null or not _pit4.fits(_kub.kind) or _tall == null or not _pit5.fits(_tall.kind):
				_said.append("the Kub or the bridge tank was not made, or did not fit: %s %s (%s / %s)" % [str(_kub), str(_tall), 
					_pit4.fit_error(Vehicle.Kind.SAM), _pit5.fit_error(Vehicle.Kind.BRIDGE)])
				_stage = 9
				return
			_kub.enter_pit(_pit4)
			_tall.enter_pit(_pit5)
			_stage = 2
			_t = 0.0
		2:
			if not (_gun.hull_down() and _grad.hull_down() and _sam.hull_down() and _kub.hull_down() and _tall.hull_down()):
				if _t > 120.0:
					_said.append("not seated in 120 s: gun %s step %d, Grad %s step %d, Gepard %s step %d" % [str(_gun.hull_down()), _gun._pit_step, 
						str(_grad.hull_down()), _grad._pit_step, str(_sam.hull_down()), _sam._pit_step]
						+ "; the Kub %s step %d, the bridge tank %s step %d" % [str(_kub.hull_down()), _kub._pit_step, str(_tall.hull_down()), _tall._pit_step])
					_stage = 9
				return
			print("[nettest] host: all five seated at %.0f s" % _t)
			var lc: HowitzerLauncher = _gun.launcher
			var at: = lc.rig.axle + _pit0.axis().rotated(Vector3.UP, 0.15) * minf(lc.heavy_max_range() - 25.0, 300.0)
			_r0 = lc.rounds
			if not lc.order_mission(Vector3(at.x, 0.0, at.z), 22.0, false):
				_said.append("the gun refused its circle: %s" % lc.refusal(at))
			var gl: GradLauncher = _grad.launcher
			var to: = _grad.global_position + _pit1.axis().rotated(Vector3.UP, 0.2) * clampf(120.0, GradLauncher.min_range() + 10.0, GradLauncher.max_range() - 10.0)
			if not gl.fire_mission(Vector3(to.x, 0.0, to.z), GradLauncher.SHEAF_MIN):
				_said.append("the Grad refused its mission: %s" % gl.refusal(to))
			_stage = 3
			_t = 0.0
		3:
			host_roll = maxf(host_roll, _pit1.net_roll)

			if is_instance_valid(_sam) and _sam.aad != null:
				if _t < 9.0:
					_sam.aad._pitch = deg_to_rad(40.0)
					_sam.aad._idle_t = 0.0
					host_sam_roll = maxf(host_sam_roll, _pit3.net_roll)
				else:
					_sam.aad._pitch = float(_sam.aad.spec.get("travel_elev", AirDefence.TRAVEL_ELEV))
			if is_instance_valid(_kub) and _kub.aad != null:
				if _t < 9.0:
					_kub.aad._pitch = deg_to_rad(20.0)
					_kub.aad._idle_t = 0.0
					host_kub_roll = maxf(host_kub_roll, _pit4.net_roll)
				else:
					_kub.aad._pitch = float(_kub.aad.spec.get("travel_elev", AirDefence.TRAVEL_ELEV))
					_kub.aad._idle_t = 0.0
			var lc: HowitzerLauncher = _gun.launcher
			if (lc.rounds >= _r0 and _t < 70.0) or _t < 18.0:
				return


			if lc.rounds > 0:
				lc._end_heavy_mission()
			host_axle = lc.rig.axle
			host_yaw = lc.rig.yaw
			host_ridge = _pit0.net_ridge()
			host_bay = _pit0.bay_len
			print("[nettest] host: the gun fired from its pit (%d left), axle %v, yaw %.2f; the Grad's net drawn back %.2f" % [lc.rounds, host_axle, host_yaw, host_roll])
			_pit2 = _dig(game, 0, [_pit0, _pit1, _pit3, _pit4, _pit5])
			if _pit2 == null:
				_said.append("no ground took the digger's pit")
				_stage = 9
				return
			var none: Array[Vector3] = []
			_digger = game.spawn_rts_vehicle(0, game._free_vehicle_spot(_pit2.global_position + game._inward(0) * -22.0, none), Vehicle.Kind.EXCAVATOR)
			if _digger == null or _digger.digger == null:
				_said.append("no digger")
				_stage = 9
				return
			_digger.hp = 100000.0
			_digger.player = true
			_stage = 4
			_t = 0.0
		4:
			if _t < 1.0:
				return
			_digger.digger.order_work(_pit2.site_cells[0])
			_stage = 5
			_t = 0.0
		5:
			if not _pit2.built and _t < 60.0:
				return
			host_dug = _t
			print("[nettest] host: the digger raised its pit in %.1f s: %s" % [_t, str(_pit2.built)])
			_stage = 6
			_t = 0.0
		6:
			if _t < 6.0:
				return
			_stage = 7



	if _stage >= 4 and _stage < 9 and is_instance_valid(_gun) and _gun.pit != null and _gun.launcher is HowitzerLauncher:
		var lg: HowitzerLauncher = _gun.launcher
		if lg.rig != null and lg.rig.valid():
			host_axle = lg.rig.axle
			host_yaw = lg.rig.yaw



static func client_tick(game: Node) -> void :
	var built: = 0
	for p: TankPit in game.pits:
		if is_instance_valid(p) and p.built:
			built += 1
			if p.team == 0:
				_ridge = p.net_ridge()
				_bay = p.bay_len
	_built = maxi(_built, built)
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet:
			continue
		if v.kind == Vehicle.Kind.GRAD:
			var gp: TankPit = v._pose_pit()
			if gp != null:
				_grad_low = minf(_grad_low, v.global_position.y)
				_roll_top = maxf(_roll_top, gp.net_roll)
		elif v.kind == Vehicle.Kind.SAM:
			var sp: TankPit = v._pose_pit()
			if sp != null and v.team == 0:
				_sam_seen = true
				_sam_low = minf(_sam_low, v.global_position.y)
				_sam_roll_top = maxf(_sam_roll_top, sp.net_roll)
				_sam_roll_last = sp.net_roll
			elif sp != null:
				_kub_seen = true
				_kub_low = minf(_kub_low, v.global_position.y)
				_kub_roll_top = maxf(_kub_roll_top, sp.net_roll)
				_kub_roll_last = sp.net_roll
		elif v.kind == Vehicle.Kind.BRIDGE:
			var bp: TankPit = v._pose_pit()
			if bp != null:
				_tall_seen = true
				_tall_low = minf(_tall_low, v.global_position.y)
				_tall_roll_last = bp.net_roll
		elif v.kind == Vehicle.Kind.ARTILLERY and v.launcher is HowitzerLauncher:
			var r: HowitzerRig = (v.launcher as HowitzerLauncher).rig
			if r == null or not r.valid():
				continue
			var p: TankPit = v._pose_pit()
			if p != null:
				_gun_seen = true
				_lorry_low = minf(_lorry_low, v.global_position.y)
				_gun_low = minf(_gun_low, r.axle.y)

				_gun_lat = maxf(_gun_lat, absf(p.to_pit(r.axle).x))
				_gun_axle = r.axle
				_gun_yaw = r.yaw


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["pith_low"] = [_lorry_low, _grad_low, _gun_low, _gun_lat]
	r["pith_axle"] = [_gun_axle.x if _gun_axle != Vector3.INF else 1000000.0, _gun_axle.z if _gun_axle != Vector3.INF else 1000000.0, _gun_yaw]
	r["pith_roll"] = _roll_top
	r["pith_ridge"] = [_ridge, _bay]
	r["pith_built"] = _built
	r["pith_seen"] = _gun_seen
	r["pith_sam"] = [_sam_seen, _sam_low, _sam_roll_top, _sam_roll_last]
	r["pith_kub"] = [_kub_seen, _kub_low, _kub_roll_top, _kub_roll_last]
	r["pith_tall"] = [_tall_seen, _tall_low, _tall_roll_last]



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  pit hulls: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 7:
		print("[nettest] SKIP  pit hulls: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var low: Array = last.get("pith_low", [0.0, 0.0, 0.0, 99.0])
	var ax: Array = last.get("pith_axle", [1000000.0, 1000000.0, 9.0])
	var rg: Array = last.get("pith_ridge", [0.0, 0.0])
	var off: = Vector2(float(ax[0]) - host_axle.x, float(ax[1]) - host_axle.z).length()
	var sam: Array = last.get("pith_sam", [false, 0.0, 0.0, 1.0])
	var kub: Array = last.get("pith_kub", [false, 0.0, 0.0, 1.0])
	var tall: Array = last.get("pith_tall", [false, 0.0, 0.0])
	var lines: = [
		[bool(kub[0]) and float(kub[1]) < -0.8, "the joiner's Kub down in its pit: y %.2f" % float(kub[1])], 
		[float(kub[2]) > 0.9, "...its net drawn back on the joiner's screen as its rails came up: %.2f (host %.2f)" % [float(kub[2]), host_kub_roll]], 
		[float(kub[3]) < 0.05, "...and over it again as they went down: %.2f" % float(kub[3])], 
		[bool(tall[0]) and float(tall[1]) < -0.9, "the joiner's bridge tank down in its pit: y %.2f" % float(tall[1])], 
		[float(tall[2]) > 0.99, "...its net drawn back on the joiner's screen while it is in, its bridge through any cloth: %.2f" % float(tall[2])], 
		[bool(sam[0]) and float(sam[1]) < -0.9, "the joiner's Gepard down in its pit: y %.2f" % float(sam[1])], 
		[float(sam[2]) > 0.9, "...its net drawn back on the joiner's screen as its guns came up: %.2f (host %.2f)" % [float(sam[2]), host_sam_roll]], 
		[float(sam[3]) < 0.05, "...and over it again as they went down: %.2f" % float(sam[3])], 
		[bool(last.get("pith_seen", false)) and float(low[0]) < -0.9, "the joiner's M119 lorry down in its pit: y %.2f" % float(low[0])], 
		[float(low[1]) < -0.8, "...the Grad down in its own: y %.2f" % float(low[1])], 
		[float(low[2]) < -0.9, "...the gun on the floor: y %.2f" % float(low[2])], 
		[float(low[3]) < 0.6, "...on the line down the ramp on the joiner's own tow: %.2f m off at the worst" % float(low[3])], 
		[off < 0.6, "...and down where the host's is: %.2f m off" % off], 
		[absf(wrapf(float(ax[2]) - host_yaw, - PI, PI)) < 0.1, "...laid as the host's: yaw %.2f vs %.2f" % [float(ax[2]), host_yaw]], 
		[float(last.get("pith_roll", 0.0)) > 0.9, "the Grad's net drawn back on the joiner's screen as its launcher rose: %.2f (host %.2f)" % [float(last.get("pith_roll", 0.0)), host_roll]], 
		[absf(float(rg[0]) - host_ridge) < 0.01 and absf(float(rg[1]) - host_bay) < 0.01, "the pit's bay and net the host's: bay %.2f vs %.2f, ridge %.2f vs %.2f" % [float(rg[1]), host_bay, float(rg[0]), host_ridge]], 
		[int(last.get("pith_built", 0)) >= 6, "the digger's pit raised on the joiner: %d pits up (the gun's, the Grad's, the Gepard's, the Kub's, the bridge tank's and it)" % int(last.get("pith_built", 0))], 
		[host_dug < 40.0, "...in %.1f s" % host_dug], 
	]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
