class_name ParaDrop
extends Node






















static var i: ParaDrop = null


const ALT: = 135.0
const LEAD: = 12.0

const EXIT_GAP: = 0.7
const EXIT_K: = 0.55

const LIFE_S: = 110.0

const FIGURE_KEEP_S: = 2.0

const WIND_CALM: = 0.6
const WIND_HARD: = 2.4

const SPOT_STEP: = 6.0
const SPOT_IN: = 2.5

const TEST_AT: = 4.0


class Stick:
	extends RefCounted
	var id: = 0
	var team: = 0
	var force: = -1
	var at: = Vector3.ZERO
	var bearing: = 0.0
	var t0: = 0.0
	var faction: = 0
	var looks: = PackedInt32Array()
	var spots: Array[Vector3] = []
	var names: = PackedStringArray()

	var exited: = 0
	var exit_t0: = -1.0
	var release0: = Vector3.ZERO
	var dir: = Vector3.FORWARD
	var chutes: Array = []

	var down_mask: = 0
	var local_down: = 0
	var down_t: = {}

	var squad: Squad = null
	var men: Array = []
	var joined: = false
	var all_down_t: = -1.0

	var front_def: = -1
	var figures_gone: = false

	func n() -> int:
		return spots.size()

	func all_down() -> bool:
		return n() > 0 and down_mask == (1 << n()) - 1


var game = null

var clock: = 0.0
var shop = self
var drop: RoyaleDrop = null
var sticks: Array[Stick] = []
var _serial: = 0
var _landing: = {}
var _test_done: = false

var dealt: = 0
var seen_n: = 0
var men_down: = 0
var men_woken: = 0
var figures_made: = 0
var figures_dropped: = 0
var refused: = {}

var miss_max: = 0.0


static func wanted(g) -> bool:
	if not SpecialForces.on or g == null or g.get("cfg") == null or bool(g.get("_menu_backdrop")):
		return false
	if Hunt.on or Royale.on:
		return false
	if bool(g.cfg.backdrop):
		return false


	return g.cfg.mode == MatchConfig.Mode.RTS or g.cfg.mode == MatchConfig.Mode.CAMPAIGN or SpecialForces.frontlines(g)



static func round_start(g) -> void :
	if i != null and is_instance_valid(i):
		i.queue_free()
		i = null

	RtsSpecialForces.reset()
	FrontSf.reset()
	if not wanted(g):
		return
	var p: = ParaDrop.new()
	p.game = g
	p.name = "ParaDrop"
	i = p
	g.add_child(p)



static func ensure(g) -> ParaDrop:
	if i != null and is_instance_valid(i) and i.game == g:
		return i
	round_start(g)
	return i if i != null and is_instance_valid(i) else null



static func home_of(g, team: int) -> Vector3:
	var sn = g.get("supply") if g != null else null
	if sn != null and sn.get("gates") != null and team >= 0 and team < sn.gates.size() and sn.gates[team] != Vector3.INF:
		return sn.gates[team]
	var half: float = float(g.arena.half) if g != null and g.get("arena") != null and g.arena != null else 600.0
	var inward: Vector3 = g._inward(team) if g != null and g.has_method(&"_inward") else Vector3(0.0, 0.0, -1.0)
	return - inward * half



static func price_for(g, team: int) -> float:
	if SpecialForces.frontlines(g):
		var d: = SpecialForces.book_def()
		return float((d.get("cost", {}) as Dictionary).get("supply", 0))
	var sn = g.get("supply") if g != null else null
	if sn != null:
		return float(sn.unit_price(team, CommandLayer.Tool.SQ_SF))
	return float(CommandLayer.TOOL_COST[CommandLayer.Tool.SQ_SF])


func _ready() -> void :
	drop = RoyaleDrop.new()
	drop.setup(self)
	add_child(drop)
	var span: float = float(game.arena.half) + 300.0 if game.arena != null else 2400.0
	for mi: MultiMeshInstance3D in [drop._mm, drop._mm_low]:
		mi.custom_aabb = AABB(Vector3( - span, -30.0, - span), Vector3(span * 2.0, 500.0, span * 2.0))


func _exit_tree() -> void :

	for st in sticks:
		for k in st.men.size():
			if st.down_mask & (1 << k):
				continue
			var s = st.men[k]
			if s != null and is_instance_valid(s) and not game.soldiers.has(s):
				s.queue_free()
		if st.squad != null and is_instance_valid(st.squad) and not game.squads.has(st.squad):
			st.squad.queue_free()
	if i == self:
		i = null



func sky_top() -> float:
	var top: = drop.sky_top() if drop != null else 0.0
	for st in sticks:
		if st.exit_t0 < 0.0 and clock - st.t0 < LEAD + 2.0:
			top = maxf(top, ALT + 8.0)
		for c in st.chutes:
			if c != null and is_instance_valid(c):
				top = maxf(top, (c as ParaCanopy).top_y())
	return top



func busy(team: int, force: = -1) -> bool:
	for st in sticks:
		if st.team == team and (force < 0 or st.force < 0 or st.force == force) and not st.all_down():
			return true
	return false



func men_up(team: int) -> int:
	var n: = 0
	for st in sticks:
		if st.team == team:
			for k in st.n():
				if not (st.down_mask & (1 << k)):
					n += 1
	return n


func _physics_process(delta: float) -> void :
	clock += delta
	if game == null or game.arena == null:
		return
	var tp: int = game._prof_begin()
	_tick(delta)
	game._prof_end(&"para_drop", tp)



func _tick(delta: float) -> void :
	if SpecialForces.test_fast and not _test_done and not Net.puppet() and clock >= TEST_AT and _net_ready(delta):
		_test_done = true
		_test_call()
	if not Net.puppet() and SpecialForces.frontlines(game):
		FrontSf.drain(game)
	for k in range(sticks.size() - 1, -1, -1):
		var st: = sticks[k]
		_door(st)
		if Net.puppet():
			_figures(st)
		elif st.front_def >= 0 and st.all_down() and not st.figures_gone and clock - st.all_down_t > 20.0:

			figures_down(st.id)
		if clock - st.t0 > LIFE_S and st.all_down():
			sticks.remove_at(k)
	if not _landing.is_empty():
		_tick_landings(delta)








func call_down(team: int, force: int, at: Vector3, free: = false, from_reserve: = false, front_def: = -1) -> String:
	if Net.puppet():
		return "THE HOST CALLS IT"
	if not SpecialForces.side_has(team):
		return "NO SPECIAL FORCES"
	var pd: = self
	if pd.busy(team, force) or SpecialForces.live_team(game, team, force) != null\
	or ( not from_reserve and SpecialForces.frontlines(game) and FrontSf.waiting(game, team, force)):
		return "ONE TEAM AT A TIME"
	at = Vector3(at.x, 0.0, at.z)
	var why: = SpecialForces.why_not(game, team, at)
	if why != "":
		refused[why] = int(refused.get(why, 0)) + 1
		return why
	var spots: = _spots(at, SpecialForces.MEN)
	if spots.size() < SpecialForces.MEN:
		refused["NO OPEN GROUND"] = int(refused.get("NO OPEN GROUND", 0)) + 1
		return "NO OPEN GROUND THERE"
	var sn = game.get("supply")
	var cost: = price_for(game, team)
	var pay: = Vector2i(force, force)
	var mfo: = -1
	var men: = SpecialForces.MEN
	if not free and sn != null and not SpecialForces.frontlines(game):

		if MenCap.on() and not MenCap.room(sn, team, men, true):
			return MenCap.words(sn, team)


		if SupplyNet.manpower_enabled() and not sn.has_men(team, men):
			return "NOT ENOUGH MEN"
		pay = sn._unit_payer(team, cost) if force < 0 else Vector2i(sn.force_of(team, force), sn.force_of(team, force))
		if sn.balance(team, pay.x) < cost:
			return "NOT ENOUGH SUPPLY"
		if sn.split(team) and SupplyNet.manpower_enabled():
			mfo = pay.y if pay.y >= 0 else pay.x
			if not sn.has_men(team, men, mfo):
				if pay.x == SupplyNet.SIDE and sn.has_men(team, men, SupplyNet.SIDE):
					mfo = SupplyNet.SIDE
				else:
					return "NOT ENOUGH MEN"
		if not sn.spend(team, cost, pay.x):
			return "NOT ENOUGH SUPPLY"
		if SupplyNet.manpower_enabled():
			sn.spend_men(team, men, mfo)
	_serial += 1
	var from: Vector3 = home_of(game, team)
	var d: = at - from
	d.y = 0.0
	if d.length() < 1.0:
		d = Vector3(1.0, 0.0, 0.0)
	var bearing: = atan2(d.z, d.x) + randf_range(-0.2, 0.2)


	var made: Dictionary = _figures_of(team, spots) if front_def >= 0 else _spawn_stowed(team, pay.y, at, spots)
	if made.is_empty():
		return "NO MEN TO SEND"
	dealt += 1
	var stick: = start(_serial, team, pay.y if front_def < 0 else force, at, bearing, int(made.faction), made.looks, spots, 
		made.names, 0.0)
	stick.front_def = front_def
	stick.squad = made.get("squad")
	stick.men = made.get("men", [])
	if PlayLog.on:
		PlayLog.note("SF", "%s's special forces called on %.0f,%.0f (%d supply)" % [PlayLog.side(team), at.x, at.z, 
			0 if free else int(cost)])
	return ""



func _spots(at: Vector3, n: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var ring: = 0
	var tries: = 0
	while out.size() < n and ring < 7 and tries < 90:
		var r: = SPOT_IN + SPOT_STEP * float(ring)
		var m: = maxi(1, int(TAU * r / SPOT_STEP))
		var a0: = float(ring) * 0.9 + float(_serial) * 0.61
		for k in m:
			if out.size() >= n:
				break
			tries += 1
			var a: = a0 + TAU * float(k) / float(m)
			var q: = at + Vector3(cos(a) * r, 0.0, sin(a) * r)
			var p: Vector3 = HuntSpawns.open_ground(game, q) if game.get("map") != null else Vector3(q.x, 0.0, q.z)
			if p == Vector3.INF or SpecialForces._flat(p, at) > SpecialForces.ZONE_R + SPOT_STEP * 2.0\
			or not ParaCanopy.clear_ground(game, p, 3.5, 6.0):
				continue
			var near: = false
			for o in out:
				if SpecialForces._flat(o, p) < SPOT_STEP * 0.7:
					near = true
					break
			if not near:
				out.append(Vector3(p.x, _ground_y(p), p.z))
		ring += 1
	return out


func _ground_y(p: Vector3) -> float:
	if game.has_method(&"ground_height"):
		return float(game.ground_height(p))
	return p.y





func _spawn_stowed(team: int, force: int, at: Vector3, spots: Array[Vector3]) -> Dictionary:
	var kinds: Array = SquadCards.roster_for(game, team, SquadCards.SF_CARD)
	if kinds.is_empty():
		return {}
	kinds = kinds.slice(0, spots.size())
	var sn = game.get("supply")
	var was_f: = -1
	if sn != null and sn.get("ordering_force") != null:
		was_f = int(sn.ordering_force)
		sn.ordering_force = force
	var st: Dictionary = game._spawn_squad_begin(team, game.squads.size(), at, kinds)
	var sq: Squad = st.sq
	var men: Array = []
	var inward: = Vector3( - at.x, 0.0, - at.z).normalized() if Vector2(at.x, at.z).length() > 1.0 else Vector3.FORWARD
	SpecialForces.making = true
	for k in kinds.size():
		var lead: = k == 0
		var s: Soldier = game._make_soldier(team, "%s_sf%d_%d" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], _serial, k], 
			spots[k], inward, SoldierClass.make(int(kinds[k])), lead)
		s.record = SpecialForces.record_for(game, team, int(kinds[k]))
		var brain: SoldierBrain = game._attach_brain(s, sq)
		if lead:
			sq.leader = brain
		SpecialForces.dress(s)
		men.append(s)
	SpecialForces.making = false
	sq = game._spawn_squad_end(st)
	if sn != null and sn.get("ordering_force") != null:
		sn.ordering_force = was_f
	sq.player = game.human_team(team)
	sq.objective = at
	SpecialForces.mark(sq)


	game.squads.erase(sq)
	sq.process_mode = Node.PROCESS_MODE_DISABLED
	var looks: = PackedInt32Array()
	var names: = PackedStringArray()
	for s: Soldier in men:
		looks.append(int(s.look))
		names.append(String(s.name))
		_stow(s)
	return {"squad": sq, "men": men, "looks": looks, "names": names, "faction": Game.faction_of(team)}




func _figures_of(team: int, spots: Array[Vector3]) -> Dictionary:
	var f: = Game.faction_of(team)
	var looks: = PackedInt32Array()
	var names: = PackedStringArray()
	for k in spots.size():
		looks.append(Faction.deal_look(f, false, false))
		names.append("")
	return {"looks": looks, "names": names, "faction": f}


func _stow(s: Soldier) -> void :
	game.soldiers.erase(s)
	s.process_mode = Node.PROCESS_MODE_DISABLED
	s.visible = false
	s.collision_layer = 0
	s.collision_mask = 0
	s.global_position = Vector3(s.global_position.x, -30.0, s.global_position.z)





func start(id: int, team: int, force: int, at: Vector3, bearing: float, faction: int, looks: PackedInt32Array, 
		spots: Array[Vector3], names: PackedStringArray, age: float, down_mask: = 0) -> Stick:
	var st: = Stick.new()
	st.id = id
	st.team = team
	st.force = force
	st.at = at
	st.bearing = bearing
	st.faction = faction
	st.looks = looks
	st.spots = spots
	st.names = names
	st.t0 = clock - age
	st.down_mask = down_mask
	st.dir = Vector3(cos(bearing), 0.0, sin(bearing))
	st.chutes.resize(spots.size())
	sticks.append(st)
	seen_n += 1


	var half_stick: = float(spots.size() - 1) * 0.5 * EXIT_GAP * RoyaleDrop.PLANE_SPEED
	var throw: = ParaCanopy.throw_of(st.dir * RoyaleDrop.PLANE_SPEED * EXIT_K, _wind())
	st.release0 = at - st.dir * half_stick - throw
	if age < LEAD:
		drop.send_flight(st.release0, bearing, LEAD - age, func(_p: Vector3, _d: Vector3) -> void : _door_open(st), ALT)
	else:
		st.exit_t0 = st.t0 + LEAD
	return st


func _door_open(st: Stick) -> void :
	if st.exit_t0 < 0.0:
		st.exit_t0 = clock



func _door(st: Stick) -> void :
	if st.exit_t0 < 0.0:
		return
	while st.exited < st.n() and clock >= st.exit_t0 + float(st.exited) * EXIT_GAP:
		var k: = st.exited
		st.exited += 1
		var age: = clock - (st.exit_t0 + float(k) * EXIT_GAP)
		_jump(st, k, age)


func _jump(st: Stick, k: int, age: float) -> void :
	var p: = st.release0 + st.dir * RoyaleDrop.PLANE_SPEED * (float(k) * EXIT_GAP) + Vector3.UP * (ALT + st.spots[k].y)
	var c: = ParaCanopy.new()
	c.name = "Sf%d_%d" % [st.id, k]
	c.game = game
	c.sheet = ParaCanopy.sheet_for(game)
	c.hold_r = ParaCanopy.HOLD_R + ParaCanopy.HOLD_STEP * float(k)
	c.hold_dir = 1.0 if (st.id % 2) == 0 else -1.0
	var host_man: Soldier = null
	if not Net.puppet() and k < st.men.size() and st.men[k] != null and is_instance_valid(st.men[k]):
		host_man = st.men[k]
	add_child(c)
	if host_man != null:
		c.carry(host_man)
	elif not (st.down_mask & (1 << k)):
		c.carry_figure(st.faction, int(st.looks[k]) if k < st.looks.size() else 0)
		if c.figure != null:
			figures_made += 1
	c.landed.connect( func(ch: ParaCanopy) -> void : _down(st, k, ch))
	st.chutes[k] = c
	var seed: = st.id * 7919 + k * 31 + st.team

	if st.down_mask & (1 << k) and Net.puppet():
		c.place_down(st.spots[k], _wind(), seed)
		st.local_down |= 1 << k
		return
	c._trace = SpecialForces.test_fast and UserArgs.args.has("--sftrace") and k == st.n() - 1
	c.start(p, st.dir * RoyaleDrop.PLANE_SPEED * EXIT_K, st.spots[k], _wind(), seed, age)



func _down(st: Stick, k: int, c: ParaCanopy) -> void :
	if st.local_down & (1 << k):
		return
	st.local_down |= 1 << k
	st.down_t[k] = clock
	if c != null:
		miss_max = maxf(miss_max, SpecialForces._flat(c.down_at, st.spots[k]))
		if SpecialForces.test_fast:
			print("[sf] man %d of stick %d down %.1f s after the call, %.1f m off his place" % [k, st.id, clock - st.t0, 
				SpecialForces._flat(c.down_at, st.spots[k])])
	if Net.puppet():
		return
	st.down_mask |= 1 << k
	men_down += 1
	var s: = c.release_body() if c != null else null
	if s == null and k < st.men.size():
		s = st.men[k]
	if s != null and is_instance_valid(s):

		var at: Vector3 = c.down_at if c != null else st.spots[k]
		if SpecialForces._flat(at, st.spots[k]) > 2.5:
			at = st.spots[k]
		_wake(st, k, s, at, c)
	if st.all_down():
		st.all_down_t = clock
		if st.front_def >= 0:
			FrontSf.landed(game, st)
		if PlayLog.on:
			PlayLog.note("SF", "%s's special forces are down at %.0f,%.0f" % [PlayLog.side(st.team), st.at.x, st.at.z])




func _wake(st: Stick, k: int, s: Soldier, at: Vector3, c: ParaCanopy) -> void :
	RoyaleDrop.unhang(s)
	s.process_mode = Node.PROCESS_MODE_INHERIT
	s.visible = true
	s.collision_layer = Soldier.LAYER_SOLDIER
	s.collision_mask = Soldier.BODY_MASK
	var yaw: float = c.yaw if c != null else atan2( - st.dir.x, - st.dir.z)
	s.global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, _ground_y(at), at.z))
	s.velocity = Vector3.ZERO
	s.desired_facing = - s.global_transform.basis.z
	s.reset_physics_interpolation()
	if not game.soldiers.has(s):
		game.soldiers.append(s)
	men_woken += 1
	if not st.joined and st.squad != null and is_instance_valid(st.squad):
		st.joined = true
		st.squad.process_mode = Node.PROCESS_MODE_INHERIT
		if not game.squads.has(st.squad):
			game.squads.append(st.squad)
		SquadCards.made(game, st.squad, CommandLayer.Tool.SQ_SF, st.at, st.at)
		SpecialForces.mark(st.squad)
		st.squad.objective = st.at
	land_take(s, st.id + k)



func land_take(s: Soldier, pick: int) -> void :
	var clips: = Soldier.ride_clips()
	var key: String = RideAnim.DROPS[1 + (pick % 2)]
	if s.brain != null:
		s.brain.suspended = true
	_landing[s] = {"t": 0.0, "clip": clips.get(key, null)}



func figures_down(id: int) -> void :
	var st: = of(id)
	if st == null or st.figures_gone:
		return
	st.figures_gone = true
	for c in st.chutes:
		if c != null and is_instance_valid(c) and (c as ParaCanopy).figure != null:
			(c as ParaCanopy).drop_figure()
			figures_dropped += 1




func _tick_landings(delta: float) -> void :
	for s in _landing.keys():
		if not is_instance_valid(s) or s.dead:
			_landing.erase(s)
			continue
		var e: Dictionary = _landing[s]
		e.t = float(e.t) + delta
		var u: float = float(e.t) / RoyaleDrop.LAND_S
		var clip = e.clip
		if u >= 1.0 or clip == null:
			s.ride_clip = null
			s.ride_weight = 0.0
			_landing.erase(s)
			if s.brain != null and is_instance_valid(s.brain):
				s.brain.suspended = false
			continue
		s.ride_clip = clip
		s.ride_phase = clampf(u, 0.0, 1.0)
		var w: float = minf(u / 0.2, (1.0 - u) / 0.2)
		s.ride_weight = clampf(w * w * (3.0 - 2.0 * clampf(w, 0.0, 1.0)), 0.0, 1.0) if w < 1.0 else 1.0




func _figures(st: Stick) -> void :
	for k in st.n():
		var c = st.chutes[k] if k < st.chutes.size() else null
		if c == null or not is_instance_valid(c) or (c as ParaCanopy).figure == null:
			continue
		if not (st.local_down & (1 << k)) or not (st.down_mask & (1 << k)):
			continue
		var here: = false
		if k < st.names.size():
			var copy = game.get_node_or_null(NodePath("%s_n" % st.names[k]))
			here = copy != null and is_instance_valid(copy) and (copy as Node3D).visible
		var since: = clock - float(st.down_t.get(k, clock))
		if here or since >= FIGURE_KEEP_S:
			(c as ParaCanopy).drop_figure()
			figures_dropped += 1


func _wind() -> Vector3:
	var w: = Weather.dir()
	var k: = lerpf(WIND_CALM, WIND_HARD, clampf(Weather.strength, 0.0, 1.0))
	return Vector3(w.x, 0.0, w.y) * k


func of(id: int) -> Stick:
	for st in sticks:
		if st.id == id:
			return st
	return null



func net_state(list: Array) -> void :
	for e: Dictionary in list:
		var st: = of(int(e.id))
		if st == null:
			if float(e.age) < LIFE_S - 5.0:
				st = start(int(e.id), int(e.team), int(e.force), e.at as Vector3, float(e.bearing), int(e.faction), 
					e.looks as PackedInt32Array, e.spots as Array[Vector3], e.names as PackedStringArray, float(e.age), 
					int(e.down))
			continue
		st.down_mask |= int(e.down)




var _net_wait: = 0.0




func _net_ready(delta: float) -> bool:
	if Net.role != Net.Role.HOST or game.get("net_game") == null or game.net_game == null:
		return true
	if not game.net_game.is_live():
		_net_wait = 0.0
		return false
	_net_wait += delta
	return _net_wait >= 4.0



func _test_call() -> void :
	var team: int = int(game.player_team) if game.get("player_team") is int else 0
	var at: = test_point(team)
	if at == Vector3.INF:
		print("[sf] TEST no point for side %d" % team)
		return
	var why: = call_down(team, -1, at, true)
	print("[sf] TEST call side %d at %.0f,%.0f: %s" % [team, at.x, at.z, "on its way" if why == "" else why])



func test_point(team: int) -> Vector3:
	var from: = Vector3.INF
	for a: Vector3 in SpecialForces.bases(game, team):
		if from == Vector3.INF or a.length() < from.length():
			from = a
	if from == Vector3.INF:
		from = home_of(game, team)
	var toward: = - from
	toward.y = 0.0
	toward = toward.normalized() if toward.length() > 1.0 else Vector3.FORWARD
	for k in 14:
		var q: = from + toward * (60.0 + 25.0 * float(k))
		q = Vector3(q.x, 0.0, q.z)
		if SpecialForces.why_not(game, team, q) == "" and _spots(q, SpecialForces.MEN).size() >= SpecialForces.MEN:
			return q
	return Vector3.INF
