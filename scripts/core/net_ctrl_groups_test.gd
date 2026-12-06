class_name NetCtrlGroupsTest
extends RefCounted





















const CONTROL_GROUPS: = preload("res://scripts/core/control_groups.gd")

static var on: = UserArgs.args.has("--nettest-ctrlgroups")
const STAGE: = 24.0


static var _t: = 0.0
static var _staged: = false
static var _made: Array = []
static var _hulls: Array = []
static var _book: = {}
static var _moved_max: = 0
static var _given_max: = 0
static var _attached: = false
static var _let_go: = false
static var _three: = false

static var _step: = 0
static var _at: = 0
static var _a = null
static var _b = null
static var _h1 = null
static var _h2 = null
static var _seen: = {}



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if not _staged:
		if _t >= STAGE:
			_staged = true
			_stage(game)
		return
	var moved: = 0
	for m in _book:
		if is_instance_valid(m):
			if m.body != null and is_instance_valid(m.body):
				m.body.hp = maxf(m.body.hp, 100000.0)
			if m.squad != _book[m]:
				moved += 1
	_moved_max = maxi(_moved_max, moved)



	var given: = 0
	for sq in _made:
		if is_instance_valid(sq) and sq.formed:
			given += (sq.hulls as Array).size()
	_given_max = maxi(_given_max, given)
	if given > 0:
		_attached = true
	elif _attached:
		_let_go = true
	for sq in _made:
		if is_instance_valid(sq) and int(sq.callsign) == 9:
			_three = true


static func _stage(game: Node) -> void :
	var nc = game.net_game.command if game.get("net_game") != null else null
	if nc == null:
		print("[nettest] ctrl groups: no command part to ask for the joiner's side")
		return
	var team: int = nc._joiner_team()
	var force: int = nc._joiner_force()
	var near: Soldier = null
	for s: Soldier in game.soldiers:
		if s.team == team and not s.dead and s.brain != null and not s.stowed()\
		and (CampaignUnit.forces_of(team) < 2 or int(s.force) == force):
			near = s
			break
	if near == null:
		print("[nettest] ctrl groups: nobody of side %d force %d to stage beside" % [team, force])
		return
	var home: Vector3 = near.global_position
	var inward: = - Vector3(home.x, 0.0, home.z)
	inward = inward.normalized() if inward.length_squared() > 1.0 else Vector3.FORWARD
	var side: = inward.cross(Vector3.UP).normalized()
	for k in 2:
		var brains: Array = []
		var at: Vector3 = game._free_spot(home + inward * 18.0 + side * (12.0 * float(k) - 6.0))
		for j in 3:
			var b = game._spawn_rts_man(team, at + side * 1.6 * float(j), SoldierClass.Kind.RIFLEMAN)
			if b == null or not (b is SoldierBrain):
				continue
			b.body.force = force
			brains.append(b)
		var sq = SquadBook.form(game, team, brains)
		if sq != null:
			_made.append(sq)
			for m in sq.alive():
				_book[m] = sq
	var none: Array[Vector3] = []
	for k in 2:
		var hat: Vector3 = game._free_vehicle_spot(home + inward * 34.0 + side * (18.0 * float(k) - 9.0), none)
		var v: Vehicle = game.spawn_rts_vehicle(team, hat, Vehicle.Kind.LEOPARD)
		if v != null:
			v.force = force
			v.stop()
			_hulls.append(v)
			none.append(hat)
	print("[nettest] host: ctrl groups: %d squads of three and %d Leopards for side %d force %d at %s" % [_made.size(), 
		_hulls.size(), team, force, str(home.snapped(Vector3.ONE))])


static func _key(cl, n: int, ctrl: bool) -> void :
	var e: = InputEventKey.new()
	e.keycode = (KEY_0 + n) as Key
	e.ctrl_pressed = ctrl
	e.pressed = true
	cl._squad_key(e)


static func _hold(cl, squads: Array, hulls: Array) -> void :
	cl.selected_men.clear()
	cl.selected_vehicles.clear()
	cl._held_with.clear()
	cl.squad_held = false
	for sq in squads:
		cl._hold_squad(sq, true)
	for v in hulls:
		if not cl.selected_vehicles.has(v):
			cl.selected_vehicles.append(v)



static func client_tick(game: Node) -> void :
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl) or cl.spectating:
		return
	var now: = Time.get_ticks_msec()
	if _step == 0:

		var team: = int(cl.team)
		var threes: Array = []
		for sq in SquadNumbers.squads_of(game, team, SquadNumbers.list_force(team, int(cl.force))):
			if sq.alive().size() == 3:
				threes.append(sq)
		if threes.size() < 2:
			return
		_a = threes[threes.size() - 2]
		_b = threes[threes.size() - 1]
		var at: Vector3 = _a.centre()


		var leos: Array = []
		for v: Vehicle in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.team == team and v.heli == null and cl._mine(v)\
			and SquadBook.squad_of_hull(game, v) == null and not v.is_soft_skin()\
			and v.global_position.distance_to(at) < 80.0:
				leos.append(v)
		if leos.size() < 2:
			return
		leos.sort_custom( func(x, y) -> bool:
			return x.global_position.distance_squared_to(at) < y.global_position.distance_squared_to(at))
		_h1 = leos[0]
		_h2 = leos[1]
		_step = 1
		_at = now
		return
	if not is_instance_valid(_a) or not is_instance_valid(_b) or not is_instance_valid(_h1) or not is_instance_valid(_h2):
		return
	match _step:
		1:
			if now - _at < 3000:
				return
			_hold(cl, [_a, _b], [_h1, _h2])
			_seen["sixes"] = [_a.alive().size(), _b.alive().size()]
			_key(cl, 7, true)
			var g: Dictionary = CONTROL_GROUPS.of_number(7)
			_seen["group"] = [(g.squads as Array).size(), (g.men as Array).size(), (g.hulls as Array).size()]
			print("[nettest] child: ctrl groups: Ctrl+7 with its two squads and two Leopards held, through the command layer")
			_step = 2
			_at = now
		2:
			if now - _at < 6000:
				return
			_hold(cl, [], [])
			_key(cl, 7, false)
			_seen["again"] = [cl.selected_men.size(), cl.selected_vehicles.size()]
			_seen["after7"] = [_a.alive().size(), _b.alive().size(), (_a.hulls as Array).size() + (_b.hulls as Array).size()]
			_hold(cl, [_a], [_h1])
			_seen["create"] = bool(cl.create_squad())
			print("[nettest] child: ctrl groups: CREATE SQUAD with one squad whole and a Leopard held")
			_step = 3
			_at = now
		3:
			if (_a.hulls as Array).has(_h1):
				_seen["attach_seen"] = true
			if not bool(_seen.get("attach_seen", false)) and now - _at < 12000:
				return
			_seen["detach"] = bool(cl.detach_hull(_h1))
			print("[nettest] child: ctrl groups: DETACH on that Leopard")
			_step = 4
			_at = now
		4:
			if bool(_seen.get("attach_seen", false)) and not (_a.hulls as Array).has(_h1):
				_seen["detach_seen"] = true
			if not bool(_seen.get("detach_seen", false)) and now - _at < 12000:
				return
			_hold(cl, [_b], [])
			_key(cl, 9, true)
			print("[nettest] child: ctrl groups: Ctrl+9 with its second squad held alone")
			_step = 5
			_at = now
		5:
			_seen["three_seen"] = int(_b.callsign) == 9
			_seen["end"] = [_a.alive().size(), _b.alive().size()]


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["ctrl_groups"] = _seen



static func finish(_game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	if _made.size() < 2 or _hulls.size() < 2:
		print("[nettest] SKIP  ctrl groups: the stage did not run")
		return 0
	var s: Dictionary = last.get("ctrl_groups", {})
	var grp: Array = s.get("group", [0, 0, 0])
	var again: Array = s.get("again", [0, 0])
	var plain: bool = CONTROL_GROUPS.active()
	var lines: = [
		[_moved_max == 0 and _given_max <= 1, 
			"ctrl groups: the joiner's Ctrl+7 with two squads and two Leopards held moved nobody on the host and gave no squad a hull (most men out of their squad %d, most hulls given %d: the one CREATE SQUAD gives)" % [
				_moved_max, _given_max]], 
		[ not plain or (int(grp[0]) == 2 and int(grp[2]) == 2 and int(again[0]) == 6 and int(again[1]) == 2), 
			"ctrl groups: on the joiner's screen group 7 is its own, two squads and two hulls, and the key holds them again (group %s, held again %s)" % [
				str(grp), str(again)]], 
		[_attached and bool(s.get("attach_seen", false)), 
			"ctrl groups: the joiner's CREATE SQUAD with one squad whole and a Leopard: the hull is the squad's on the host (%s) and on its screen (%s)" % [
				str(_attached), str(s.get("attach_seen", false))]], 
		[_let_go and bool(s.get("detach_seen", false)), 
			"ctrl groups: the joiner's DETACH: the hull is no squad's on the host (%s) and on its screen (%s)" % [str(_let_go), 
				str(s.get("detach_seen", false))]], 
		[_three and bool(s.get("three_seen", false)), 
			"ctrl groups: the joiner's Ctrl+9 with one squad alone: it is squad 9 on the host (%s) and on its screen (%s)" % [
				str(_three), str(s.get("three_seen", false))]], 
	]
	var fails: = 0
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
