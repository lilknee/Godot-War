class_name NetSiloTest
extends RefCounted

















const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")

static var on: = UserArgs.args.has("--nettest-silo") or UserArgs.args.has("--nettest-silo=joiner")
static var joiner_buys: = UserArgs.args.has("--nettest-silo=joiner")


static var _wait: = 0.0
static var _staged: = false
static var _team: = -1
static var _silo: Node = null
static var armed: = 0
static var launched: = 0
static var aimed_by_joiner: = false
static var _was: = 0


static var _bought: = false
static var _aimed: = false
static var _seen: = {}
static var _sane: = true
static var _plate: = false
static var _own: = false
static var _red: = 0




static func _their(game: Node) -> int:
	return 1 if bool(game.human_team(1)) else 0




static func host_tick(game: Node, delta: float) -> void :
	var net = game.supply
	if net == null or game.arena == null:
		return
	if not _staged:
		_wait += delta
		if _wait < 4.0:
			return
		_staged = true
		_stage(game, net)
		return
	if _silo == null or not is_instance_valid(_silo) or _silo.silo == null:
		return
	var s = _silo.silo
	var st: = int(s.state)
	if st == NUKE_SILO.State.ARMED and _was != NUKE_SILO.State.ARMED:
		armed += 1
	if st == NUKE_SILO.State.SPENT and _was == NUKE_SILO.State.ARMED:
		launched += 1
	_was = st
	if joiner_buys and st == NUKE_SILO.State.ARMED and bool(s.target_set):
		var want: = _pick(game, _team)
		if (s.target as Vector3).distance_to(want) < 2.0:
			aimed_by_joiner = true


static func _stage(game: Node, net: Node) -> void :
	_team = _their(game)
	net.credit(_team, 12000.0)
	var base: Node3D = null
	for b in net.fobs:
		if is_instance_valid(b) and int(b.team) == _team and b.built and b.hp > 0.0:
			base = b
			break
	if base == null:
		var near: = Vector3.ZERO
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and int(s.team) == _team:
				near = s.global_position
				break
		base = net.build_fob(game._fob_site(near), _team)
		if base != null:
			base._raise()
	if base == null:
		print("[nettest] host: silo: no base for side %d to stand it by" % _team)
		return
	var lab = _raise(game, net, Facility.Kind.RESEARCH, base.global_position)
	_silo = _raise(game, net, Facility.Kind.SILO, base.global_position)
	if _silo == null or lab == null:
		print("[nettest] host: silo: nowhere by side %d's base for it" % _team)
		return
	if not joiner_buys:
		_silo.silo.set_target(_pick(game, _team))
		_silo.silo.arm()
	print("[nettest] host: a silo up for side %d at (%.0f, %.0f)%s" % [_team, 
		_silo.global_position.x, _silo.global_position.z, 
		", its nuke the joiner's to buy" if joiner_buys else ", armed"])


static func _raise(game: Node, net: Node, kind: int, c: Vector3) -> Node:
	for r: float in [26.0, 34.0, 42.0, 50.0, 60.0]:
		for k in 24:
			var p: = c + Vector3(cos(TAU * k / 24.0), 0.0, sin(TAU * k / 24.0)) * r
			p.y = 0.0
			if Facility.placement_error(game, p, _team, kind) != "":
				continue
			var f = net.build_facility(p, _team, kind)
			if f != null:
				f._raise()
				return f
	return null




static func _pick(game: Node, team: int) -> Vector3:
	var at: Vector3 = (game.inward_of(team) as Vector3) * 90.0
	return Vector3(at.x, 0.0, at.z)



static func child_tick(game: Node) -> void :
	var cmd = game.command
	if cmd == null:
		return
	var team: = int(cmd.team)
	if joiner_buys and not _bought and NUKE_SILO.armed_of(team) == null:
		var mine: = false
		for s in NUKE_SILO.live:
			if s != null and is_instance_valid(s.fac) and int(s.fac.team) == team:
				mine = true
		if mine and cmd.tool_available(CommandLayer.Tool.NUKE)\
		and cmd.tool_locked(CommandLayer.Tool.NUKE) == "":
			_bought = true
			cmd._sidebar_chose(CommandLayer.Tool.NUKE)
			print("[nettest] child: silo: the nuke bought through its own card")
	if joiner_buys and _bought and not _aimed and NUKE_SILO.armed_of(team) != null:
		_aimed = true
		cmd._commit_nuke(_pick(game, team))
		print("[nettest] child: silo: armed, its target picked through its own card")
	for s in NUKE_SILO.live:
		if s == null or not is_instance_valid(s.fac) or not bool(s.counting()):
			continue
		_seen[s.fac.get_instance_id()] = true
		if float(s.left) < 0.0 or float(s.left) > NUKE_SILO.countdown_s + 1.0:
			_sane = false
	var clock = cmd.get("_nuke_clock")
	if clock != null:
		for p: Array in clock.plates():
			if String(p[0]) == "launch":
				_plate = true
	var n: = NukeStrike.current()
	if n != null and int(n.delivery) == NukeStrike.Delivery.MISSILE and n.launch_from != Vector3.INF:
		for s in NUKE_SILO.live:
			if s != null and is_instance_valid(s.fac)\
			and (s.launch_point() as Vector3).distance_to(n.launch_from) < 1.0:
				var m = n.get("_missile")
				if m != null and is_instance_valid(m) and m.get("_mesh") != null:
					_own = true
		var red: = 0
		for c in game.smokes:
			if is_instance_valid(c) and (c.get("_tint") as Color).is_equal_approx(NukeStrike.RED_SMOKE)\
			and Vector2(c.seat.x - n.gz.x, c.seat.z - n.gz.z).length() < 8.0:
				red += 1
		_red = maxi(_red, red)


static func report(r: Dictionary) -> void :
	if not on:
		return
	r["silo_armed"] = _seen.size()
	r["silo_sane"] = 1 if _sane else 0
	r["silo_plate"] = 1 if _plate else 0
	r["silo_own"] = 1 if _own else 0
	r["silo_red"] = _red
	r["silo_bought"] = 1 if _bought else 0



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	if armed == 0:
		print("[nettest] FAIL  silo: never armed on the host (staged %s, the joiner bought %d)" % [
			str(_silo != null), int(last.get("silo_bought", 0))])
		return 1
	var ok: = int(last.get("silo_armed", 0)) >= armed and int(last.get("silo_sane", 0)) == 1\
	and int(last.get("silo_plate", 0)) == 1
	if launched > 0:
		ok = ok and int(last.get("silo_own", 0)) == 1 and int(last.get("silo_red", 0)) >= 2
	if joiner_buys:
		ok = ok and int(last.get("silo_bought", 0)) == 1 and aimed_by_joiner
	print("[nettest] %s  silo: host armed %d, launched %d%s; joiner saw %d armed (clock %s), its plate %s, a missile out of its own shaft %s, %d red smokes" % [
		"PASS" if ok else "FAIL", armed, launched, 
		(", the nuke bought and aimed by the joiner's card %s" % ("yes" if aimed_by_joiner else "NO")) if joiner_buys else "", 
		int(last.get("silo_armed", 0)), "sane" if int(last.get("silo_sane", 0)) == 1 else "OUT", 
		"yes" if int(last.get("silo_plate", 0)) == 1 else "NO", 
		"yes" if int(last.get("silo_own", 0)) == 1 else "NO", int(last.get("silo_red", 0))])
	return 0 if ok else 1
