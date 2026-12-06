class_name NetDirectTest
extends RefCounted



















const DIRECT: = preload("res://scripts/ai/direct_control.gd")
static var on: = UserArgs.args.has("--nettest-direct")
const MEN: = 5
const START: = 48.0

const KIT: = Vector2i(3, 2)


static var _t: = 0.0
static var _staged: = false
static var _went0: = 0
static var _thrown0: = 0
static var _laid0: = 0

static var _ct: = 0.0
static var _step: = 0
static var _men: Array = []
static var _spots: = {}
static var _seen: = {"on": 0, "spots": 0, "job": 0, "cease": false, "nade": false, "off": false, "off_n": 0, "off_who": ""}
static var _nades0: = 0
static var _at: = Vector3.INF
static var _bounds0: = 0
static var _breaches0: = 0
static var _blown0: = 0
static var _pops0: = 0



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if _staged or _t < START - 4.0:
		return
	_staged = true
	_went0 = DIRECT.went
	_thrown0 = DIRECT.thrown
	_laid0 = DIRECT.laid
	_bounds0 = DirectBound.bounds
	_breaches0 = DirectBreach.breaches
	_blown0 = DirectBlow.blown
	_pops0 = HullDirect.pops
	var team: = 1 if UserArgs.args.has("--versus") else 0
	var home: Vector3 = game._home(team)


	var kinds: Array = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
		SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER]
	var sq = game._spawn_squad(team, game.squads.size(), home, kinds)


	var staged: Array = []
	if sq != null:
		staged.append_array(sq.members)
	for s in game.soldiers:
		if is_instance_valid(s) and s.team == team and s.brain != null and not staged.has(s.brain)\
		and s.cls != null and (s.cls.kind == SoldierClass.Kind.SNIPER or s.cls.kind == SoldierClass.Kind.SPOTTER)\
		and s.global_position.distance_to(home) < 40.0:
			staged.append(s.brain)
	for m in staged:
		m.body.grenades = KIT.x
		m.body.kit_nades = 0
		m.body.smokes = KIT.y

		m.body.hp = 100000.0

		if CampaignUnit.forces_of(team) > 1:
			m.body.force = 1
	print("[nettest] host: direct: a squad of %d for side %d at (%.0f, %.0f), the pair among them" % [
		staged.size(), team, home.x, home.z])



static func client_tick(game: Node, delta: float) -> void :
	_ct += delta
	var cl = game.command
	if cl == null or cl.spectating:
		return
	match _step:
		0:

			if _ct < START:
				return
			var mine: Array = []
			for s in game.soldiers:

				if is_instance_valid(s) and not s.dead and s.team == game.player_team and s.brain is SoldierBrain\
				and DIRECT.can(s.brain) and s.grenades == KIT.x and s.smokes == KIT.y:
					mine.append(s.brain)
				if mine.size() >= MEN:
					break
			if mine.is_empty():
				if _ct > START + 16.0:
					var why: = {}
					for s in game.soldiers:
						if not is_instance_valid(s) or s.team != game.player_team:
							continue
						var w: = "ok"
						if not (s.brain is SoldierBrain):
							w = "no brain"
						elif s.dead or s.downed or s.surrendered:
							w = "down"
						elif s.carrier != null:
							w = "aboard"
						elif s.brain.suspended:
							w = "suspended"
						elif s.brain.squad == null:
							w = "no squad"
						elif s.brain.squad.medical:
							w = "medical"
						elif s.grenades <= 0:
							w = "no grenades"
						elif not DIRECT.can(s.brain):
							w = "a team's"
						why[w] = int(why.get(w, 0)) + 1
					print("[nettest] child: direct: no men of ours to hold: side %d: %s" % [game.player_team, str(why)])
					_step = 99
				return
			_men = mine
			_nades0 = _nades()
			_hold(cl)
			cl.set_direct(true)
			_let_go(cl)
			print("[nettest] child: direct: the switch on for %d men" % _men.size())
			_step = 1
			_ct = 0.0
		1:
			if _ct < 3.0:
				return
			_seen.on = _count_on()

			var crew: = 0
			for m in _men:
				if is_instance_valid(m) and m.direct_on and m.body != null and is_instance_valid(m.body)\
				and DIRECT.crew_of(m.body) != null:
					crew += 1
			_seen["crew"] = crew
			var p: Vector3 = _men[0].body.global_position
			_at = _open(game, p + Vector3(9.0, 0.0, 7.0))

			_hold(cl)
			for e in cl._direct_plan(_at, Vector3.ZERO, _men):
				_spots[e[0]] = e[2]
			cl._order_men_to(_at)
			_let_go(cl)
			print("[nettest] child: direct: a right-click 11 m off, %d ghosts' spots sent" % _spots.size())
			_step = 2
			_ct = 0.0
		2:
			if _ct < 3.0:
				return
			var n: = 0
			for m in _men:
				if is_instance_valid(m) and _spots.has(m) and m.has_order()\
				and m.order_kind == SoldierBrain.OrderKind.DIRECT:
					var d: float = Vector2(m.order_at.x - _spots[m].x, m.order_at.z - _spots[m].z).length()
					if d < 0.6:
						n += 1
					else:
						print("[nettest] child: direct: %s's order at %s, his ghost at %s (%.1f m)" % [m.body.name, 
							str(m.order_at.snapped(Vector3.ONE * 0.1)), str(_spots[m].snapped(Vector3.ONE * 0.1)), d])
				else:
					print("[nettest] child: direct: %s: order %s kind %d under it %s" % [m.body.name if is_instance_valid(m) else "?", 
						str(m.has_order()) if is_instance_valid(m) else "?", int(m.order_kind) if is_instance_valid(m) else -1, 
						str(m.direct_on) if is_instance_valid(m) else "?"])
			_seen.spots = n
			var plan = cl.direct_plan_of()
			_hold(cl)
			var up: bool = plan.toggle(DIRECT.Kind.SUPPRESS)
			if up:
				plan.r = 9.0
				plan._commit_suppress(_at + Vector3(20.0, 0.0, 20.0))
			_let_go(cl)
			print("[nettest] child: direct: fire on a circle (the tool %s)" % ("up" if up else "refused"))
			_step = 3
			_ct = 0.0
		3:
			_seen.job = maxi(int(_seen.job), _jobs(DIRECT.Kind.SUPPRESS))
			if _ct < 4.0:
				return
			_hold(cl)
			cl._direct_cease_hand()
			_let_go(cl)
			print("[nettest] child: direct: cease fire")
			_step = 4
			_ct = 0.0
		4:
			if _ct < 2.5:
				return
			_seen.cease = _jobs(DIRECT.Kind.SUPPRESS) == 0
			var plan = cl.direct_plan_of()
			_hold(cl)
			var up: bool = plan.toggle(DIRECT.Kind.GRENADE)
			if up:
				plan._commit_throw(_men[0].body.global_position + Vector3(8.0, 0.0, -6.0))
			_let_go(cl)
			print("[nettest] child: direct: a grenade on a spot (the tool %s)" % ("up" if up else "refused"))
			_step = 5
			_ct = 0.0
		5:
			if _ct < 4.5:
				return
			_seen.nade = _nades() == _nades0 - 1
			_hold(cl)
			cl._give("direct_posture", [2])
			cl._give("direct_rule", [2])
			_let_go(cl)
			print("[nettest] child: direct: CROUCH and HOLD FIRE")
			_step = 10
			_ct = 0.0
		10:
			if _ct < 3.5:
				return
			var p_n: = 0
			var r_n: = 0
			for m in _men:
				if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
					p_n += 1 if m.body.posture == 2 else 0
					r_n += 1 if m.body.fire_rule == 2 else 0
			_seen["post"] = p_n
			_seen["rule"] = r_n
			_hold(cl)
			cl._give("direct_posture", [0])

			cl._give("direct_rule", [0])
			cl._give("direct_field", [_men[0].body.global_position + Vector3(14.0, 0.0, 6.0), 8.0])
			_let_go(cl)
			print("[nettest] child: direct: a FIELD OF FIRE")
			_step = 11
			_ct = 0.0
		11:
			if _ct < 3.0:
				return
			var f_n: = 0
			for m in _men:
				if is_instance_valid(m) and m.fof_r > 0.0 and m.fof_at != Vector3.INF:
					f_n += 1
			_seen["field"] = f_n
			_hold(cl)
			cl._give("direct_field_clear", [])
			cl._give("direct_bound", [_open(game, _men[0].body.global_position + Vector3(20.0, 0.0, 12.0)), Vector3(0.0, -1000.0, 0.0), 7.0])
			_let_go(cl)
			print("[nettest] child: direct: a BOUND")
			_step = 12
			_ct = 0.0
		12:
			if _ct < 8.0:
				return

			var near = null
			var best: = 1000000000.0
			for b in game.arena.buildings:
				if not (b is BuildingGen.Building) or b.fallen or b.get("block") != null:
					continue
				for h in DirectBreach.holes_of(b):
					if not h.door:
						var d: float = h.pos.distance_to(_men[0].body.global_position)
						if d < best:
							best = d
							near = h
			if near != null:
				_hold(cl)
				cl._give("direct_breach", [near.b, int(near.idx)])
				_let_go(cl)
				_at = near.pos + near.along * (near.w * 0.5 + 1.2) + Vector3.UP * 1.05
				_seen["wall_b"] = near.b
				_seen["wall_n"] = near.normal
			print("[nettest] child: direct: a BREACH of a window %.0f m off" % best)
			_step = 13
			_ct = 0.0
		13:
			for m in _men:
				if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
					_seen["toss"] = maxi(int(_seen.get("toss", 0)), int(m.body.toss_style))
			if _ct < 40.0:
				return
			if _seen.has("wall_b") and is_instance_valid(_seen["wall_b"]) and not _seen["wall_b"].fallen:
				_hold(cl)
				cl._give("direct_blow", [_seen["wall_b"], _at, _seen["wall_n"]])
				_let_go(cl)
			print("[nettest] child: direct: BLOW THE WALL")
			_seen.erase("wall_b")
			_step = 14
			_ct = 0.0
		14:
			if _ct < 30.0:
				return

			var hull = null
			for v in game.vehicles:
				if is_instance_valid(v) and v.team == game.player_team and HullDirect.can(v):
					hull = v
					break
			_seen["hull"] = hull != null
			if hull != null:
				var keep: Array = cl.selected_vehicles.duplicate()
				cl.selected_vehicles = [hull]
				cl._give("hull_direct", [true])
				cl._give("hull_pop", [])
				cl.selected_vehicles = keep
			print("[nettest] child: direct: a hull: %s" % ("switch and smoke" if hull != null else "none on this side"))

			var lens = cl.lens_of()
			lens.toggle()
			_step = 15
			_ct = 0.0
		15:
			if _ct < 3.0:
				return
			var the_lens = cl.lens_of()
			_seen["lens"] = the_lens.refreshes
			print("[nettest] child: direct: the lens read its field %d times, top %.2f" % [the_lens.refreshes, the_lens.seen_max])
			the_lens.toggle()
			_hold(cl)
			cl.set_direct(false)
			_let_go(cl)
			print("[nettest] child: direct: the switch off")
			_step = 6
			_ct = 0.0
		6:
			if _ct < 3.0:
				return
			_seen.off = _count_on() == 0
			_seen.off_n = _count_on()

			for m in _men:
				if is_instance_valid(m) and m.direct_on:
					_seen.off_who = "%s: dead %s down %s until %d now %d" % [m.body.name, str(m.body.dead), str(m.body.downed), 
						int(m.direct_until), Time.get_ticks_msec()]
			_step = 7



static var _was: Array = []


static func _hold(cl) -> void :
	_was = cl.selected_men.duplicate()
	cl.select_units(_men, [], false)


static func _let_go(cl) -> void :
	cl.select_units(_was, [], false)


static func _open(game: Node, p: Vector3) -> Vector3:
	if game.map != null and game.map.is_solid_world(p):
		var c: Vector2i = game.map.nearest_free(p)
		var q: Vector3 = game.map.fine_to_world(c.x, c.y)
		return Vector3(q.x, p.y, q.z)
	return p


static func _count_on() -> int:
	var n: = 0
	for m in _men:
		if is_instance_valid(m) and m.direct_on and m.body != null and is_instance_valid(m.body) and not m.body.dead and not m.body.downed:
			n += 1
	return n


static func _jobs(kind: int) -> int:
	var n: = 0
	for m in _men:
		if is_instance_valid(m) and m.direct_job != null and int(m.direct_job.kind) == kind:
			n += 1
	return n


static func _nades() -> int:
	var n: = 0
	for m in _men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
			n += int(m.body.grenades)
	return n


static func report(_game: Node, r: Dictionary) -> void :
	if not on:
		return
	r["direct"] = {"men": _men.size(), "step": _step, "on": int(_seen.on), "spots": int(_seen.spots), "crew": int(_seen.get("crew", 0)), 
		"job": int(_seen.job), "cease": bool(_seen.cease), "nade": bool(_seen.nade), "off": bool(_seen.off), 
		"off_n": int(_seen.off_n), "off_who": String(_seen.off_who), "post": int(_seen.get("post", 0)), "rule": int(_seen.get("rule", 0)), 
		"field": int(_seen.get("field", 0)), "toss": int(_seen.get("toss", 0)), "hull": bool(_seen.get("hull", false)), "lens": int(_seen.get("lens", 0))}


static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var d = last.get("direct")
	if not (d is Dictionary) or int(d.get("step", 0)) < 7:
		print("[nettest] SKIP  DIRECT CONTROL: the stage did not finish (%s) -- a longer --nettest=" % str(d))
		return 0
	var fails: = 0
	var n: = int(d.get("men", 0))
	fails += _check(n > 0 and int(d.on) == n, "the joiner's switch: %d of %d of its men under direct control, back on its screen"
		%[int(d.on), n])
	fails += _check(int(d.get("crew", 0)) >= 2, "...the sniper pair among them, a crew-served man taking it as any man does (%d of 2)" % int(d.get("crew", 0)))
	fails += _check(int(d.spots) == n, "its right-click: %d of %d men's orders on the very spots its ghosts showed" % [int(d.spots), n])
	fails += _check(DIRECT.went - _went0 >= n, "...which the host sent them to (%d)" % (DIRECT.went - _went0))
	fails += _check(int(d.job) > 0 and DIRECT.laid - _laid0 >= 1, 
		"its fire on a circle: laid on the host, on %d of its stand-ins" % int(d.job))
	fails += _check(bool(d.cease), "its CEASE FIRE: off them again")
	fails += _check(bool(d.nade) and DIRECT.thrown - _thrown0 >= 1, "its grenade: thrown on the host (%d), one less on its screen"
		%(DIRECT.thrown - _thrown0))
	fails += _check(int(d.get("post", 0)) >= n - 1 and int(d.get("rule", 0)) >= n - 1, "its CROUCH and HOLD FIRE: on the host, back on its screen (%d, %d of %d)" % [int(d.get("post", 0)), int(d.get("rule", 0)), n])
	fails += _check(int(d.get("field", 0)) >= n - 1, "its FIELD OF FIRE: back on its screen, for the fans (%d of %d)" % [int(d.get("field", 0)), n])
	fails += _check(DirectBound.bounds > _bounds0, "its BOUND: given on the host")
	fails += _check(DirectBreach.breaches > _breaches0, "its BREACH: given on the host")
	fails += _check(int(d.get("toss", 0)) > 0, "...and the toss's style reached its screen with the throw (%d)" % int(d.get("toss", 0)))
	fails += _check(DirectBlow.blown > _blown0, "its BLOW THE WALL: the charge went off on the host (%d)" % (DirectBlow.blown - _blown0))
	fails += _check(int(d.get("lens", 0)) > 0, "its LENS: up on its screen off its own side's field (%d reads)" % int(d.get("lens", 0)))
	if bool(d.get("hull", false)):
		fails += _check(HullDirect.pops > _pops0, "its hull's switch and smoke, on the host")
	fails += _check(bool(d.off), "its switch off: none under it (%d, %s)" % [int(d.get("off_n", 0)), String(d.get("off_who", ""))])
	return fails


static func _check(ok: bool, what: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", what])
	return 0 if ok else 1
