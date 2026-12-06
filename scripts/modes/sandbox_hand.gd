class_name SandboxHand
extends RefCounted

























const TEAM: = 4
const TEAM_R: = 2.6

const SECTION: = 8

const LANE: = 7.0
const HULL_GAP: = 9.0
const HULL_AHEAD: = 9.0

const SCATTER_MIN: = 6.0
const TRIES: = 14

const SCATTER_MORE: = 5

var sb: Sandbox = null

var left: Array = []


func setup(s: Sandbox) -> void :
	sb = s
	var cfg: MatchConfig = sb.game.cfg
	while cfg.sandbox_by_hand.size() < cfg.teams:
		cfg.sandbox_by_hand.append(false)
	for t in cfg.teams:

		left.append(Army.new() if cfg.sandbox_spawn(t) != Vector3.INF else cfg.sandbox_army(t).duplicate_army())


func by_hand(t: int) -> bool:
	var a: Array = sb.game.cfg.sandbox_by_hand
	return t >= 0 and t < a.size() and bool(a[t])


func _mark(t: int) -> void :
	var a: Array = sb.game.cfg.sandbox_by_hand
	while a.size() <= t:
		a.append(false)
	a[t] = true



func left_of(t: int, card: Dictionary) -> int:
	if t < 0 or t >= left.size():
		return 0
	var a: Army = left[t]
	return int(a.hulls[int(card.hull)]) if int(card.hull) >= 0 else int(a.men[int(card.kind)])


func left_men(t: int) -> int:
	return (left[t] as Army).total_men() if t >= 0 and t < left.size() else 0


func left_hulls(t: int) -> int:
	return (left[t] as Army).total_hulls() if t >= 0 and t < left.size() else 0


func any_left(t: int) -> bool:
	return left_men(t) + left_hulls(t) > 0



func placed_whole(t: int) -> void :
	if t >= 0 and t < left.size():
		left[t] = Army.new()





func drop(t: int, card: Dictionary, at: Vector3, n: int) -> Array:
	n = maxi(n, 1)
	var made: Array = []
	if int(card.hull) >= 0:
		var taken: = _hull_spots()
		var face: = _face(t, at)
		var lat: = Vector3( - face.z, 0.0, face.x)
		for i in n:
			var p: = at + lat * ((float(i) - float(n - 1) * 0.5) * HULL_GAP)
			var v: = _hull(t, int(card.hull), p, face, taken)
			if v != null:
				made.append(v)
				taken.append(Vector3(v.global_position.x, 0.0, v.global_position.z))
	else:
		var kinds: = _kinds_of(card, n)
		var secs: = _chunks(kinds, SECTION, int(card.men))
		var face: = _face(t, at)
		var lat: = Vector3( - face.z, 0.0, face.x)
		for i in secs.size():
			var p: = at + lat * ((float(i) - float(secs.size() - 1) * 0.5) * LANE)
			made.append_array(_section(t, secs[i], p, face))
	_take(t, card, n)
	_landed(t, made)
	return made







func squad(t: int, picks: Array, at: Vector3) -> Array:
	var kinds: Array = []
	for p in picks:
		if p is Array and (p as Array).size() == 2 and p[0] is Dictionary and int(p[0].get("hull", 0)) < 0:
			kinds.append_array(_kinds_of(p[0], maxi(int(p[1]), 0)))
	if kinds.is_empty():
		return []
	kinds = kinds.slice(0, SquadBook.CAP)
	var made: = _section(t, kinds, at, _face(t, at))
	for p in picks:
		if p is Array and (p as Array).size() == 2 and p[0] is Dictionary and int(p[0].get("hull", 0)) < 0:
			_take(t, p[0], maxi(int(p[1]), 0))
	_landed(t, made)
	return made







func preset(t: int, def: int, at: Vector3) -> Array:
	var kinds: = SandboxSquadCards.roster(sb.game, t, def)
	if kinds.is_empty():
		return []

	var sf: = String(CampaignBook.i().unit(def).get("id", "")) == SpecialForces.BOOK_ID
	SpecialForces.making = sf
	var made: = _section(t, kinds, at, _face(t, at))
	SpecialForces.making = false
	SandboxSquadCards.make(sb.game, _squad_of(made), def)
	take_kinds(t, kinds)
	_landed(t, made)
	return made




func take_kinds(t: int, kinds: Array) -> void :
	var count: = {}
	for k in kinds:
		if Army.PAIRED.values().has(int(k)):
			continue
		count[int(k)] = int(count.get(int(k), 0)) + 1
	for k in count:
		_take(t, {"kind": int(k), "hull": -1}, int(count[k]))



static func _squad_of(men: Array) -> Squad:
	for s in men:
		if is_instance_valid(s) and s is Soldier and (s as Soldier).brain != null\
		and is_instance_valid((s as Soldier).brain) and (s as Soldier).brain.squad != null:
			return (s as Soldier).brain.squad
	return null




func drop_rest(t: int, at: Vector3) -> Array:
	var a: Army = left[t]
	var made: Array = []
	var face: = _face(t, at)
	var lat: = Vector3( - face.z, 0.0, face.x)
	var kinds: = MatchConfig.force_kinds(a.men)
	var n: = ceili(float(kinds.size()) / float(SECTION))
	var secs: Array = []
	for i in n:
		secs.append([])
	for i in kinds.size():
		(secs[i % maxi(n, 1)] as Array).append(kinds[i])
	for i in secs.size():
		var p: = at + lat * ((float(i) - float(secs.size() - 1) * 0.5) * LANE)
		made.append_array(_section(t, secs[i], p, face))
	var rows: = _hull_rows(a)
	var taken: = _hull_spots()
	for i in rows.size():
		var p: = at + face * HULL_AHEAD + lat * ((float(i) - float(rows.size() - 1) * 0.5) * HULL_GAP)
		var v: = _hull(t, int(rows[i]), p, face, taken)
		if v != null:
			made.append(v)
			taken.append(Vector3(v.global_position.x, 0.0, v.global_position.z))
	left[t] = Army.new()
	_landed(t, made)
	return made




func scatter(t: int, card: Dictionary, c: Vector3, r: float) -> Array:
	r = maxf(r, SCATTER_MIN)
	var kinds: Array = []
	var rows: Array = []
	if card.is_empty():
		var a: Army = left[t]
		kinds = MatchConfig.force_kinds(a.men)
		rows = _hull_rows(a)
		left[t] = Army.new()
	else:
		var n: = left_of(t, card)
		n = n if n > 0 else SCATTER_MORE
		if int(card.hull) >= 0:
			for _i in n:
				rows.append(int(card.hull))
		else:
			kinds = _kinds_of(card, n)
		_take(t, card, n)
	var made: Array = []
	var rng: = RandomNumberGenerator.new()
	rng.randomize()
	var per: = maxi(TEAM, 1)
	var teams: = _chunks(kinds, per, int(card.get("men", 1)) if not card.is_empty() else 1)
	var used: Array[Vector3] = []
	for grp in teams:
		var p: = _open_spot(t, c, r, rng, used, 4.0)
		used.append(p)
		made.append_array(_section(t, grp, p, _face(t, p), TEAM_R))
	var taken: = _hull_spots()
	for row in rows:
		var p: = _open_spot(t, c, r, rng, used, 9.0)
		used.append(p)
		var v: = _hull(t, int(row), p, _face(t, p), taken)
		if v != null:
			made.append(v)
			taken.append(Vector3(v.global_position.x, 0.0, v.global_position.z))
	_landed(t, made)
	return made



func remove(list: Array) -> void :
	var g: Game = sb.game
	for u in list:
		if not is_instance_valid(u):
			continue
		var t: int = int(u.team)
		if t < 0 or t >= left.size():
			continue
		_mark(t)
		var a: Army = left[t]
		(sb.units[t] as Array).erase(u)
		sb.selected.erase(u)
		if u is Soldier:
			var s: = u as Soldier
			var k: int = s.cls.kind if s.cls != null else -1

			if k >= 0 and k < a.men.size() and not Army.PAIRED.values().has(k):
				a.set_men(k, int(a.men[k]) + 1)
			var sq: Squad = s.brain.squad if s.brain != null and is_instance_valid(s.brain) else null
			g.unhook_soldier(s)
			s.visible = false
			s.queue_free()
			if sq != null and is_instance_valid(sq):
				var anyone: = false
				for m in sq.members:
					if is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and m.body != s:
						anyone = true
						break
				if not anyone:
					g.squads.erase(sq)
					(sb._squads[t] as Array).erase(sq)
					sq.queue_free()
		elif u is Vehicle:
			var v: = u as Vehicle
			var row: = Army.hull_index(v.kind)
			if row >= 0:
				a.set_hulls(row, int(a.hulls[row]) + 1)

			if v.is_jeep() and v.bay != null:
				for s: Soldier in v.bay.on_top.duplicate():
					if not is_instance_valid(s):
						continue
					var sq: Squad = s.brain.squad if s.brain != null and is_instance_valid(s.brain) else null
					v.bay.release_now(s)
					g.unhook_soldier(s)
					s.visible = false
					s.queue_free()
					if sq != null and is_instance_valid(sq) and sq.has_meta(&"jeep_team"):
						g.squads.erase(sq)
						(sb._squads[t] as Array).erase(sq)
						sq.queue_free()
			g.vehicles.erase(v)
			v.visible = false
			v.queue_free()
	for t in sb.game.cfg.teams:
		_recentre(t)






func replay(t: int) -> Array:
	var poses: Array = sb.game.cfg.sandbox_pose(t)
	var made: Array = []
	var taken: = _hull_spots()
	var i: = 0
	while i < poses.size():
		var p = poses[i]
		if not (p is Array) or (p as Array).size() < 4:
			i += 1
			continue
		var tag: = String(p[0])
		var at: = Vector3(float(p[1]), 0.0, float(p[2]))
		var yaw: = float(p[3])
		var face: = Vector3( - sin(yaw), 0.0, - cos(yaw))
		if tag.begins_with("v"):
			var row: = Army.hull_index(int(tag.substr(1)))
			var v: = _hull(t, row, at, face, taken) if row >= 0 else null
			if v != null:
				made.append(v)
				taken.append(at)
			i += 1
			continue

		var sec: int = int(p[4]) if (p as Array).size() > 4 else -1

		var book_id: String = String(p[5]) if (p as Array).size() > 5 else ""
		var kinds: Array = []
		var j: = i
		while j < poses.size():
			var q = poses[j]
			if not (q is Array) or (q as Array).size() < 4 or not String(q[0]).begins_with("s"):
				break
			if j > i and (sec < 0 or ((q as Array).size() > 4 and int(q[4]) != sec)):
				break
			kinds.append(int(String(q[0]).substr(1)))
			j += 1
		var men: = _section(t, kinds, at, face, 0.0)
		if book_id != "":
			var def: = CampaignBook.i().unit_index(book_id)
			if def >= 0:
				SandboxSquadCards.make(sb.game, _squad_of(men), def)
		made.append_array(men)
		i = j
	_mark(t)
	return made





static func _kinds_of(card: Dictionary, n: int) -> Array:
	var k: int = int(card.kind)
	var out: Array = []
	for _i in n:
		out.append(k)
		if Army.PAIRED.has(k):
			out.append(Army.PAIRED[k])
	return out



static func _chunks(kinds: Array, per: int, men: int) -> Array:
	var step: = maxi(men, 1)
	var take: = maxi(per / step, 1) * step
	var out: Array = []
	var i: = 0
	while i < kinds.size():
		out.append(kinds.slice(i, mini(i + take, kinds.size())))
		i += take
	return out



static func _hull_rows(a: Army) -> Array:
	var out: Array = []
	for i in a.hulls.size():
		for _j in maxi(int(a.hulls[i]), 0):
			out.append(i)
	return out




func _section(t: int, kinds: Array, at: Vector3, face: Vector3, spread: = -1.0) -> Array:
	if kinds.is_empty():
		return []
	var g: Game = sb.game
	var st: Dictionary = g._spawn_squad_begin(t, g.squads.size(), at, kinds)
	st.lane = 0.0
	st.inward = face
	st.side = Vector3( - face.z, 0.0, face.x)
	var s0: = g.soldiers.size()
	for i in int(st.men):
		g._spawn_squad_man(st, i)
	var sq: Squad = g._spawn_squad_end(st)
	var men: Array = []
	for i in range(s0, g.soldiers.size()):
		men.append(g.soldiers[i])
	if spread > 0.0:
		for k in men.size():
			var a: = TAU * float(k) / float(maxi(men.size(), 1)) + randf() * 0.6
			var p: = at + Vector3(cos(a), 0.0, sin(a)) * spread * (0.45 + 0.55 * randf())
			sb._set_pose(men[k], p, atan2( - face.x, - face.z))
	else:
		for s in men:
			sb._set_pose(s, s.global_position, atan2( - face.x, - face.z))
	sb._settle(men)
	if sq != null:
		(sb._squads[t] as Array).append(sq)
	g.sandbox_hold(men + ([sq] if sq != null else []), true)
	return men




func _hull(t: int, row: int, at: Vector3, face: Vector3, taken: Array[Vector3]) -> Vehicle:
	if row < 0 or row >= Army.HULL_KIND.size():
		return null
	var g: Game = sb.game
	var k: int = Army.HULL_KIND[row]
	var lim: float = g.arena.half - Sandbox.EDGE_HULL
	at = Vector3(clampf(at.x, - lim, lim), 0.0, clampf(at.z, - lim, lim))
	var v: Vehicle = null
	if k == Vehicle.Kind.HIND or k == Vehicle.Kind.BLACKHAWK:
		v = g.spawn_helicopter(t, at, face, -1 if k == Vehicle.Kind.HIND else k)
	else:
		v = Vehicle.new()
		v.name = "%s_%s%d" % [Game.TEAM_NAME[t % Game.TEAM_NAME.size()], Vehicle.KIND_NAME[k], 
			g.vehicles.size()]
		g.add_child(v)
		var spot: Vector3 = g._free_vehicle_spot(at, taken)
		v.setup(g, k, t, spot, face)
		v.player = false
		g.vehicles.append(v)
	if v == null:
		return null
	g.sandbox_hold([v], true)


	if v.is_jeep():
		var sq: Squad = Vehicle.JEEP.crew_up(v, g)
		if sq != null:
			g.sandbox_hold([sq], true)
			(sb._squads[t] as Array).append(sq)
	return v



func _face(t: int, at: Vector3) -> Vector3:
	var foe: Vector3 = sb._enemy_point(t)
	var d: = Vector3(foe.x - at.x, 0.0, foe.z - at.z)
	if d.length_squared() < 4.0:
		d = Vector3( - at.x, 0.0, - at.z)
	return d.normalized() if d.length_squared() > 0.01 else Vector3.FORWARD



func _hull_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for v in sb.game.vehicles:
		if is_instance_valid(v) and not v.dead:
			out.append(Vector3(v.global_position.x, 0.0, v.global_position.z))
	return out



func _open_spot(t: int, c: Vector3, r: float, rng: RandomNumberGenerator, used: Array[Vector3], 
		apart: float) -> Vector3:
	var g: Game = sb.game
	var lim: float = g.arena.half - Sandbox.EDGE_KEEP
	var best: = c
	var best_d: = -1.0
	for _i in TRIES:
		var a: = rng.randf() * TAU
		var d: = r * sqrt(rng.randf())
		var p: = Vector3(clampf(c.x + cos(a) * d, - lim, lim), 0.0, clampf(c.z + sin(a) * d, - lim, lim))
		if g.map != null and g.map.is_solid_world(p):
			continue
		var w = g.arena.get("water")
		if w != null and w.wet(Vector2(p.x, p.z), 2.0):
			continue
		var near: = INF
		for q in used:
			near = minf(near, p.distance_to(q))
		if near >= apart:
			return p
		if near > best_d:
			best_d = near
			best = p
	return best




func _take(t: int, card: Dictionary, n: int) -> void :

	if sb.fighting():
		return
	var a: Army = left[t]
	var have: = left_of(t, card)
	var past: = maxi(n - have, 0)
	if int(card.hull) >= 0:
		a.set_hulls(int(card.hull), maxi(have - n, 0))
	else:
		a.set_men(int(card.kind), maxi(have - n, 0))
	if past > 0:
		_grow(t, card, past)


func _grow(t: int, card: Dictionary, n: int) -> void :
	var cfg: MatchConfig = sb.game.cfg
	while cfg.sandbox_armies.size() <= t:
		cfg.sandbox_armies.append(null)
	if not (cfg.sandbox_armies[t] is Army):
		cfg.sandbox_armies[t] = cfg.sandbox_army(t).duplicate_army()
	var a: Army = cfg.sandbox_armies[t]
	if int(card.hull) >= 0:
		a.set_hulls(int(card.hull), int(a.hulls[int(card.hull)]) + n)
	else:
		a.set_men(int(card.kind), int(a.men[int(card.kind)]) + n)











static var lift_fix: bool = not UserArgs.args.has("--oldhandlift")

static var put_back: = 0



func _landed(t: int, made: Array) -> void :
	(sb.units[t] as Array).append_array(made)

	if sb.fighting():
		return
	_mark(t)

	if lift_fix and bool(sb._lifted[t]):
		sb._put_back(t)
		put_back += 1
	sb._lifted[t] = false
	sb._turned[t] = true
	_recentre(t)




func _recentre(t: int) -> void :
	var live: = Sandbox._live(sb.units[t])
	var cfg: MatchConfig = sb.game.cfg
	if live.is_empty():
		if not bool(sb._lifted[t]):
			cfg.set_sandbox_spawn(t, Vector3.INF)
		return
	cfg.set_sandbox_spawn(t, Sandbox._middle(live))
	sb.apply()
