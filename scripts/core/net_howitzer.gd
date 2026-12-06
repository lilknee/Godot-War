class_name NetHowitzer
extends NetPart





















enum K{GUN = 38}

const TAIL_MS: = 1500

static var stage: = UserArgs.args.has("--nettest-howitzer")





static var orders_stage: = UserArgs.args.has("--nettest-gunorders") or UserArgs.args.has("--nettest-gununit")\
or UserArgs.args.has("--nettest-gunair")




static var air_stage: = UserArgs.args.has("--nettest-gunair")




static var unit_stage: = UserArgs.args.has("--nettest-gununit")
var _ord_hull = null
var _unit_seen: = false
var _unit_rounds: = 0
var _unit_hits: = 0
var _ord_gun = null
var _ord_staged: = false
var _ord_from: = Vector3.INF
var _ord_asked: = false
var _ord_id: = 0
var _ord_shots0: = 0
var _ord_at0: = Vector3.INF
var _ord_wait: = 0.0
var _ord_words: = ""

var _ord_card: = false


var _active: = {}
var _t: = 4.0
var _staged: = false
var _gun = null
var _said: = false

var _state: = {}
var _usec: = 0


func kinds() -> Array[int]:
	return [K.GUN]


func reset_host() -> void :
	_active.clear()
	_t = 4.0
	_staged = false
	_gun = null
	_said = false


func reset_client() -> void :
	_state.clear()
	_usec = 0




func host_pack(b: StreamPeerBuffer) -> int:
	if not M35Truck.on:
		return 0
	var n: = 0
	var now: = Time.get_ticks_msec()
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or not (v.launcher is HowitzerLauncher):
			continue
		var L: HowitzerLauncher = v.launcher
		var c: HowitzerCrew = L.crew
		if c == null or L.rig == null or not L.rig.valid():
			continue
		var id: int = ng.assign_id(v)
		if c.ph != HowitzerCrew.Ph.RIDING:
			_active[id] = now
		elif now - int(_active.get(id, -100000)) > TAIL_MS:
			continue
		b.put_u32(id)
		b.put_u8(K.GUN)
		b.put_u8(c.ph)
		b.put_half(minf(c.t, 600.0))
		b.put_u8(c.ld)
		b.put_half(minf(c.lt, 600.0))
		b.put_u8(c.gn)
		b.put_half(minf(c.gt, 600.0))
		b.put_u8((1 if c.loaded else 0) | (2 if c.holding else 0))
		b.put_float(L.rig.axle.x)
		b.put_float(L.rig.axle.y)
		b.put_float(L.rig.axle.z)
		b.put_half(L.rig.yaw)
		b.put_half(L.rig.trail)


		b.put_half(L.rig.elev)
		b.put_half(L.rig.traverse)
		for i in 2:
			var m = c.men[i]
			var mid: = 0
			if m != null and is_instance_valid(m) and not m.dead:
				mid = ng.assign_id(m)
			b.put_u32(mid)
		n += 1
	return n



func host_physics(delta: float) -> void :
	if orders_stage:
		_stage_for_order(delta)
	if not stage or not M35Truck.on or game.get("arena") == null or (game.soldiers as Array).is_empty():
		return
	if not _staged:
		_t -= delta
		if _t > 0.0:
			return
		_staged = true


		var at: Vector3 = game._home(0) - game._inward(0) * 18.0
		_gun = game.spawn_rts_vehicle(0, at, Vehicle.Kind.ARTILLERY)
		if _gun != null and _gun.launcher is HowitzerLauncher:
			_gun.hp = 100000.0
			(_gun.launcher as HowitzerLauncher).deploy()
			print("[nethowitzer] staged a howitzer at %v" % at)
		return
	if _gun == null or not is_instance_valid(_gun) or not (_gun.launcher is HowitzerLauncher):
		return
	var L: HowitzerLauncher = _gun.launcher

	if L.crew != null:
		for m in L.crew.men:
			if m != null and is_instance_valid(m) and not m.dead:
				m.hp = maxf(m.hp, Soldier.MAX_HP)
	if L._stance == HeavyArtilleryLauncher.Stance.DEPLOYED and L.state == GradLauncher.State.IDLE\
	and L.fired == 0 and L.missions == 0:

		var d: = (HeavyArtilleryLauncher.heavy_min_range() + HeavyArtilleryLauncher.heavy_max_range()) * 0.5
		var to: Vector3 = L.rig.axle + game._inward(0) * d
		var at: = Vector3(to.x, 0.0, to.z)
		if not L.fire_mission(at, 60.0) and not _said:
			_said = true
			print("[nethowitzer] the staged mission was refused: %s (%.0f m from the gun, %.0f from the truck; reach %.0f-%.0f)"
				%[L.refusal(at), d, Vector2(at.x - _gun.global_position.x, at.z - _gun.global_position.z).length(), 
				HeavyArtilleryLauncher.heavy_min_range(), HeavyArtilleryLauncher.heavy_max_range()])
		elif L.missions > 0:
			print("[nethowitzer] a mission %.0f m out" % d)



func _stage_for_order(delta: float) -> void :
	if not M35Truck.on or game.get("arena") == null or (game.soldiers as Array).is_empty():
		return
	if not _ord_staged:



		var t0: int = int(ng.get("_test_t0")) if ng.get("_test_t0") != null else -1
		if t0 < 0 or Time.get_ticks_msec() - t0 < 15000:
			return
		_ord_staged = true
		var inward: Vector3 = game._inward(0)

		var at: Vector3 = game._home(0) - inward * 26.0 + Vector3(inward.z, 0.0, - inward.x) * 100.0
		_ord_gun = game.spawn_rts_vehicle(0, at, Vehicle.Kind.ARTILLERY)
		if _ord_gun != null and is_instance_valid(_ord_gun) and _ord_gun.launcher is HowitzerLauncher:
			_ord_gun.hp = 100000.0
			_ord_gun.player = true
			_ord_from = _ord_gun.global_position
			print("[nethowitzer] a howitzer on its wheels at %v for the joiner's order" % at)

			if unit_stage:
				var h_at: Vector3 = game._free_spot(at + inward * 150.0)
				_ord_hull = game.spawn_rts_vehicle(1, h_at, Vehicle.Kind.TANK)
				if _ord_hull != null and is_instance_valid(_ord_hull):
					_ord_hull.hp = 1000000.0
					_ord_hull.player = true
					print("[nethowitzer] a RED hull standing at %v for the joiner's click" % h_at)
		return
	if _ord_gun == null or not is_instance_valid(_ord_gun) or not (_ord_gun.launcher is HowitzerLauncher):
		return
	var L: HowitzerLauncher = _ord_gun.launcher
	if L.crew != null:
		for m in L.crew.men:
			if m != null and is_instance_valid(m) and not m.dead:
				m.hp = maxf(m.hp, Soldier.MAX_HP)

	if unit_stage:
		if _ord_hull != null and is_instance_valid(_ord_hull):
			_ord_hull.hp = maxf(float(_ord_hull.hp), 1000000.0)
			if L.zero.unit == _ord_hull:
				_unit_seen = true
				_unit_rounds = maxi(_unit_rounds, L.zero.rounds)
				_unit_hits = maxi(_unit_hits, L.zero.hits)

		if L.fired >= 4 and (L.state == GradLauncher.State.LAYING or L.state == GradLauncher.State.FIRING):
			L.clear_mission()
			L._end_heavy_mission()
		return


	if L.fired >= 2 and (L.state == GradLauncher.State.LAYING or L.state == GradLauncher.State.FIRING):
		L.clear_mission()
		L._end_heavy_mission()



func _order_from_joiner(dt: float) -> void :
	if _ord_asked:
		if not _ord_card and _ord_id > 0:
			var og = ng.obj(_ord_id)
			if og != null and is_instance_valid(og) and og is Vehicle and (og as Vehicle).launcher is HowitzerLauncher:
				_ord_card = String(((og as Vehicle).launcher as HowitzerLauncher).label()).contains("MOVING INTO RANGE")
		return
	var cl = game.get("command")
	if cl == null or cl.spectating:
		return
	var gun: Vehicle = null
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and int(v.team) == int(cl.team) and v.launcher is HowitzerLauncher:
			gun = v
	if gun == null:
		return
	_ord_wait += dt
	if _ord_wait < 3.0:
		return
	_ord_asked = true
	var L: HowitzerLauncher = gun.launcher
	_ord_id = int(ng.id_of(gun))
	_ord_shots0 = L.net_shots
	_ord_at0 = gun.global_position
	var reach: = HeavyArtilleryLauncher.heavy_max_range()

	var to: Vector3 = gun.global_position + (game._inward(0) as Vector3) * (minf(reach * 0.7, 364.0) if air_stage else reach * 1.15)
	var at: = Vector3(to.x, 0.0, to.z)
	cl.selected_men = []
	cl.selected_vehicles = [gun]
	cl._aiming = null

	if air_stage:
		cl.air_card_press()
	else:
		cl.fire_card_press()

	if unit_stage:
		var hull: Vehicle = null
		var best: = INF
		for v in game.vehicles:
			if is_instance_valid(v) and not v.dead and int(v.team) != int(cl.team) and v.heli == null:
				var dd: = v.global_position.distance_to(gun.global_position)
				if dd < best:
					best = dd
					hull = v
		if cl._aiming != null and hull != null:
			_ord_words = "a hull of theirs %.0f m off" % best
			cl._commit_fire_unit(hull.global_position)
		else:
			_ord_words = "no hull of theirs on this screen" if hull == null else "the card did not open"
		print("[nettest] child: its M119 held, FIRE MISSION, a click on a hull of theirs: %s" % _ord_words)
		return
	if cl._aiming != null:
		_ord_words = "'%s' '%s'" % [cl._aim_refusal(cl._aiming, at), cl._aim_note(cl._aiming, at)]
		cl._commit_fire_mission(at)
	else:
		_ord_words = "the card did not open the circle"
	print("[nettest] child: its M119 held, FIRE MISSION, a circle %.0f m off (reach %.0f): %s"
		%[Vector2(at.x - gun.global_position.x, at.z - gun.global_position.z).length(), reach, _ord_words])



func _judge_order(last: Dictionary) -> int:
	var e = last.get("gunorder")
	if unit_stage:
		return _judge_unit(e)
	if air_stage:
		return _judge_air(e, last.get("airbursts"))
	if not (e is Array) or (e as Array).size() < 4 or not bool(e[0]):
		print("[nettest] FAIL  the joiner's FIRE MISSION past the M119's reach: never given (%s)" % str(e))
		return 1
	var fails: = 0
	var host_fired: = 0
	var moved: = 0.0
	if _ord_gun != null and is_instance_valid(_ord_gun) and _ord_gun.launcher is HowitzerLauncher:
		host_fired = (_ord_gun.launcher as HowitzerLauncher).fired
		moved = Vector2(_ord_gun.global_position.x - _ord_from.x, _ord_gun.global_position.z - _ord_from.z).length()
	var ok: = host_fired >= 1 and moved >= 15.0
	print("[nettest] %s  the joiner's FIRE MISSION past the M119's reach, on the host: towed %.0f m into reach, %d fired"
		%["PASS" if ok else "FAIL", moved, host_fired])
	if not ok:
		fails += 1
	var ok2: = int(e[2]) >= 1 and float(e[3]) >= 15.0
	print("[nettest] %s  ...and on the joiner's screen: towed %.0f m, %d of its shots drawn (%s)"
		%["PASS" if ok2 else "FAIL", float(e[3]), int(e[2]), String(e[4]) if (e as Array).size() > 4 else ""])
	if not ok2:
		fails += 1
	var card: bool = (e as Array).size() > 5 and bool(e[5])
	print("[nettest] %s  ...and the joiner's card said MOVING INTO RANGE while its truck was under way"
		%("PASS" if card else "FAIL"))
	if not card:
		fails += 1
	return fails




func _judge_air(e, theirs) -> int:
	if not (e is Array) or (e as Array).size() < 4 or not bool(e[0]):
		print("[nettest] FAIL  the joiner's AIRBURST on its M119: never given (%s)" % str(e))
		return 1
	var fails: = 0
	var air_fired: = 0
	if _ord_gun != null and is_instance_valid(_ord_gun) and _ord_gun.launcher is HowitzerLauncher:
		air_fired = (_ord_gun.launcher as HowitzerLauncher).air_fired
	var mine: = _air_report()
	var ok: = air_fired >= 1 and int(mine[0]) >= 1\
	and absf(float(mine[2]) - ShellAirburst.height(maxi(int(mine[4]), 0))) < 0.5
	print("[nettest] %s  the joiner's AIRBURST on its M119, on the host: %d rounds fuzed AIRBURST, %d gone off in the air, the last %.2f m over the ground (its take's %.2f), the takes %s"
		%["PASS" if ok else "FAIL", air_fired, int(mine[0]), float(mine[2]), ShellAirburst.height(maxi(int(mine[4]), 0)), 
			str(mine[5])])
	if not ok:
		fails += 1
	if not (theirs is Array) or (theirs as Array).size() < 4:
		print("[nettest] FAIL  ...the joiner sent no airbursts (%s)" % str(theirs))
		return fails + 1
	var t: Array = theirs
	var n_ok: = int(t[0]) >= int(mine[0]) - 1 and int(t[0]) >= 1
	var off: = Vector2(float(t[1].x) - float(mine[1].x), float(t[1].z) - float(mine[1].z)).length()\
	if t[1] is Vector3 and mine[1] is Vector3 else 999.0
	var same_takes: bool = t.size() > 5 and mine.size() > 5 and t[5] == mine[5]
	var ok2: = n_ok and absf(float(t[2]) - ShellAirburst.height(maxi(int(t[4]), 0))) < 0.5 and off < 8.0\
	and int(t[3]) == int(mine[3]) and same_takes
	print("[nettest] %s  ...and on the joiner's screen: %d bursts in the air (the host's %d), the last %.2f m over the ground, %.1f m from the host's, drawn with the plate %d times (the host %d), the takes %s (the host %s)"
		%["PASS" if ok2 else "FAIL", int(t[0]), int(mine[0]), float(t[2]), off, int(t[3]), int(mine[3]), 
			str(t[5]) if t.size() > 5 else "-", str(mine[5])])
	if not ok2:
		fails += 1
	return fails




static func _air_report() -> Array:
	var n: = ShellAirburst.plated + ShellAirburst.balled
	var takes: Array = []
	for e: Array in ShellAirburst.last:
		takes.append(int(e[4]) if e.size() > 4 else -1)
	if ShellAirburst.last.is_empty():
		return [n, Vector3.INF, -1.0, ShellAirburst.plated, -1, takes]
	var l: Array = ShellAirburst.last[ShellAirburst.last.size() - 1]
	return [n, l[0], (l[0] as Vector3).y - (l[1] as Vector3).y, ShellAirburst.plated, int(l[4]) if l.size() > 4 else -1, 
		takes]




func _judge_unit(e) -> int:
	if not (e is Array) or (e as Array).size() < 4 or not bool(e[0]):
		print("[nettest] FAIL  the joiner's click on a hull of theirs: never given (%s)" % str(e))
		return 1
	var fails: = 0
	var ok: = _unit_seen and _unit_rounds >= 3 and _unit_hits >= 1
	print("[nettest] %s  the joiner's click on a hull of theirs, on the host: the gun laid on it %s, %d rounds at it, %d on it"
		%["PASS" if ok else "FAIL", str(_unit_seen), _unit_rounds, _unit_hits])
	if not ok:
		fails += 1
	var ok2: = int(e[2]) >= 3
	print("[nettest] %s  ...and on the joiner's screen: %d of its shots drawn (%s)" % ["PASS" if ok2 else "FAIL", int(e[2]), 
		String(e[4]) if (e as Array).size() > 4 else ""])
	if not ok2:
		fails += 1
	return fails




func client_unpack(kind: int, id: int, _t2: int, b: StreamPeerBuffer) -> void :
	if kind != K.GUN:
		return
	var d: = {}
	d["ph"] = b.get_u8()
	d["t"] = b.get_half()
	d["ld"] = b.get_u8()
	d["lt"] = b.get_half()
	d["gn"] = b.get_u8()
	d["gt"] = b.get_half()
	var fl: = b.get_u8()
	d["loaded"] = (fl & 1) != 0
	d["holding"] = (fl & 2) != 0
	var x: = b.get_float()
	var y: = b.get_float()
	var z: = b.get_float()
	d["axle"] = Vector3(x, y, z)
	d["yaw"] = b.get_half()
	d["trail"] = b.get_half()
	d["elev"] = b.get_half()
	d["trav"] = b.get_half()
	d["m0"] = b.get_u32()
	d["m1"] = b.get_u32()
	_state[id] = d



func client_physics(_rt: int) -> void :
	var now: = Time.get_ticks_usec()
	var dt: = clampf(float(now - _usec) * 1e-06, 0.0, 0.1) if _usec > 0 else 0.0
	_usec = now
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or not (v.launcher is HowitzerLauncher):
			continue
		var L: HowitzerLauncher = v.launcher
		if L.crew == null or L.rig == null:
			continue
		var id: int = ng.id_of(v)
		var d: Dictionary = _state.get(id, {})
		if d.is_empty():
			d = {"ph": HowitzerCrew.Ph.RIDING, "t": 0.0}
			_state[id] = d
		else:
			for k in ["t", "lt", "gt"]:
				if d.has(k):
					d[k] = float(d[k]) + dt
		var m0: = int(d.get("m0", 0))
		var m1: = int(d.get("m1", 0))
		var a = ng.obj(m0) if m0 > 0 else null
		var bb = ng.obj(m1) if m1 > 0 else null
		L.crew.net_apply(d, a, bb, dt)
	if orders_stage:
		_order_from_joiner(dt)




func test_report(r: Dictionary) -> void :
	var guns: Array = []
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or not (v.launcher is HowitzerLauncher):
			continue
		var L: HowitzerLauncher = v.launcher
		var bound: = 0
		if L.crew != null:
			for m in L.crew.men:
				if m != null and is_instance_valid(m) and m.has_meta(&"howitzer"):
					bound += 1
		guns.append([int(ng.id_of(v)), int(L.crew.ph) if L.crew != null else -1, L.net_shots, bound, 
			float(L.rig.trail) if L.rig != null else 0.0])
	r["howitzers"] = guns

	if orders_stage:
		var shots: = 0
		var moved: = 0.0
		var g = ng.obj(_ord_id) if _ord_id > 0 else null
		if g != null and is_instance_valid(g) and g is Vehicle and (g as Vehicle).launcher is HowitzerLauncher:
			shots = ((g as Vehicle).launcher as HowitzerLauncher).net_shots - _ord_shots0
			var p: Vector3 = (g as Vehicle).global_position
			moved = Vector2(p.x - _ord_at0.x, p.z - _ord_at0.z).length() if _ord_at0 != Vector3.INF else 0.0
		r["gunorder"] = [_ord_asked, _ord_id, shots, moved, _ord_words, _ord_card]

		if air_stage:
			r["airbursts"] = _air_report()


func test_finish(last: Dictionary) -> int:
	var theirs: = {}
	for e in last.get("howitzers", []):
		if e is Array and (e as Array).size() >= 5:
			theirs[int(e[0])] = e
	var mine: Array = []
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.launcher is HowitzerLauncher:
			mine.append(v)
	if mine.is_empty() and theirs.is_empty():
		print("[nettest] SKIP  the howitzer: none on either screen (--howitzer --nettest-howitzer stages one)")
		return 0
	var fails: = 0
	if orders_stage:
		fails += _judge_order(last)
	for v in mine:
		var L: HowitzerLauncher = v.launcher
		var id: int = ng.id_of(v)
		var e = theirs.get(id)
		if e == null:
			print("[nettest] FAIL  the howitzer %s is not on the joiner's screen" % v.name)
			fails += 1
			continue
		var host_ph: int = L.crew.ph
		var same: bool = int(e[1]) == host_ph or (host_ph == HowitzerCrew.Ph.SERVING and int(e[1]) >= HowitzerCrew.Ph.LAY)
		print("[nettest] %s  the howitzer's drill on the joiner: %s (host %s)" % ["PASS" if same else "FAIL", 
			HowitzerCrew.Ph.keys()[clampi(int(e[1]), 0, HowitzerCrew.Ph.size() - 1)], HowitzerCrew.Ph.keys()[host_ph]])
		if not same:
			fails += 1
		var men: = 0
		for m in L.crew.men:
			if m != null and is_instance_valid(m) and not m.dead:
				men += 1
		var ok_men: = int(e[3]) == men
		print("[nettest] %s  its men bound to their drill on the joiner: %d of %d" % ["PASS" if ok_men else "FAIL", 
			int(e[3]), men])
		if not ok_men:
			fails += 1
		var ok_shots: = int(e[2]) >= L.fired - 1
		print("[nettest] %s  its shots drawn on the joiner: %d of the host's %d" % ["PASS" if ok_shots else "FAIL", 
			int(e[2]), L.fired])
		if not ok_shots:
			fails += 1
	return fails
