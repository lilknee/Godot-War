class_name IedField
extends Node3D




















const IED: = preload("res://scripts/weapons/ied.gd")
const MARKS: = preload("res://scripts/ui/ied_marks.gd")

const SPACING: = 3.0

const MEN_PAD: = 1.6

const HULL_NEAR: = 16.0



const SEND_AFTER: = 6.0
const SEND_EVERY: = 20.0
const SEND_R: = 60.0

const SPOT_EVERY: = 0.25





const SET_OFF_BASE: = 0.8
const SET_OFF_PER: = 2.2
const SET_OFF_MIN: = 1.6
const SET_OFF_MAX: = 5.5


static var enabled: = not UserArgs.args.has("--noied")
static var log_on: = UserArgs.args.has("--log") or UserArgs.args.has("--iedlog")

static var spot_on: = not UserArgs.args.has("--noiedspot")


var bombs: = {}

var pending: = {}

var stamp: = 0
var game: Node = null
var _next_id: = 1

var _last: = {}
var _spot_t: = 0.0
var _prune_t: = 0.0
var _rng: = RandomNumberGenerator.new()
var _restamp: = false


var staked_n: = 0

var staked_by: = {}
var planted_n: = 0
var blown_n: = {}
var found_n: = 0

var sent_n: = 0

var last_blast: Array = []




static var _cur: IedField = null
static var _none_arena: = 0



static var busy: = false



static func of(g, make: = false) -> IedField:
	if g == null or not is_instance_valid(g):
		return null
	var arena = g.get("arena")
	if arena == null or not is_instance_valid(arena):
		return null
	if _cur != null and is_instance_valid(_cur) and _cur.game == g and _cur.get_parent() == arena:
		return _cur
	if not make and _none_arena == arena.get_instance_id():
		return null
	var f = arena.get_node_or_null("IedField")
	if f != null:
		_cur = f as IedField
		return _cur
	if not make:
		_none_arena = arena.get_instance_id()
		return null
	var nf: = IedField.new()
	nf.name = "IedField"
	nf.game = g
	nf._rng.seed = hash([int(g.get("map_seed")) if g.get("map_seed") != null else 0, 493])
	arena.add_child(nf)
	_cur = nf
	_none_arena = 0
	return nf



static func live(g) -> bool:
	if not busy:
		return false
	var f: = of(g)
	return f != null and ( not f.bombs.is_empty() or not f.pending.is_empty())





static func place_error(g, at: Vector3, to: Vector3, team: int) -> String:
	if g == null or g.get("map") == null or g.get("arena") == null:
		return "NO GROUND HERE"
	var map = g.map
	if not map.covers(at) or not map.covers(to):
		return "OFF THE MAP"
	var arena = g.arena
	if map.is_solid_world(at):
		return "NO ROOM HERE"
	if arena.building_at(at, 0.25) != null:
		return "INSIDE A HOUSE"
	if arena.get("water") != null and arena.water != null and arena.water.has_method("wet")\
	and (arena.water.wet(Vector2(at.x, at.z), 0.4) or arena.water.wet(Vector2(to.x, to.z), 0.2)):
		return "IN THE WATER"
	if Terraces.on and (Terraces.rock_near(at, 0.6) or Terraces.crosses_face(at, to)):
		return "ON THE ROCK"
	var tn = g.get("trench")
	if tn != null:
		var c: Vector2i = tn.cell_of(at)
		if tn.cells.has(c):
			return "IN A TRENCH"
		if tn.works.has(c):
			return "WORK ALREADY HERE"

	var d: = Vector3(to.x - at.x, 0.0, to.z - at.z)
	var n: = maxi(int(ceil(d.length() / 0.5)), 1)
	for i in range(1, n + 1):
		var p: = at + d * (float(i) / float(n))
		if arena.building_at(p, 0.1) != null:
			return "THE WIRE RUNS INTO A HOUSE"
	if map.is_solid_world(to):
		return "NO GROUND FOR ITS PEG"
	var f: = of(g)
	if f != null:
		for b in f.bombs.values():
			if (b as Ied).global_position_or_at().distance_to(at) < SPACING:
				return "TOO CLOSE TO ANOTHER"
		for e: Dictionary in f.pending.values():
			if (e.at as Vector3).distance_to(at) < SPACING:
				return "TOO CLOSE TO ANOTHER"
	return ""




static func stake(g, team: int, at: Vector3, to: Vector3, look: int, yaw: float) -> int:
	if Net.puppet():
		return -1
	var at0: = Vector3(at.x, Terraces.y_at(at) if Terraces.on else 0.0, at.z)
	var to0: = Vector3(to.x, at0.y, to.z)
	if place_error(g, at0, to0, team) != "":
		return -1
	var tn = g.get("trench")
	if tn == null:
		return -1
	var f: = of(g, true)
	if f == null:
		return -1
	var id: = f._next_id
	var c: Vector2i = tn.cell_of(at0)
	if not tn.plan_job(c, TrenchNet.JOB_IED, team, {"ied": id, "crew": 1}, true):
		return -1
	f._next_id += 1
	f.pending[id] = {"team": team, "at": at0, "to": to0, "look": clampi(look, 0, IedLooks.FILE.size() - 1), 
		"yaw": yaw, "cell": c, "t": float(SimClock.ms()) * 0.001, "sent": -1000000000.0}
	busy = true
	f.staked_n += 1
	f.staked_by[team] = int(f.staked_by.get(team, 0)) + 1
	f.stamp += 1
	f._marks_for(team)
	if log_on:
		print("[ied] STAKED #%d side %d at %s, its wire %.1f m, as %s" % [id, team, _where(at0), 
			Vector2(to0.x - at0.x, to0.z - at0.z).length(), IedLooks.FILE[clampi(look, 0, 5)]])
	PlayLog.note("IED", "staked #%d of side %d at %s" % [id, team, _where(at0)])
	return id



static func planted_job(g, meta: Dictionary) -> void :
	if Net.puppet():
		return
	var f: = of(g)
	if f == null:
		return
	var id: = int(meta.get("ied", 0))
	if not f.pending.has(id):
		return
	var e: Dictionary = f.pending[id]
	f.pending.erase(id)
	f._plant(id, e)



func _plant(id: int, e: Dictionary) -> Ied:
	var b: Ied = IED.new()
	b.setup(game, id, int(e.team), e.at, int(e.look), float(e.yaw), e.to)
	b.planted_ms = SimClock.ms()
	add_child(b)
	bombs[id] = b
	busy = true
	planted_n += 1
	stamp += 1
	_marks_for(b.team)
	if log_on:
		print("[ied] PLANTED #%d side %d at %s as %s" % [id, b.team, _where(b.global_position), IedLooks.FILE[b.look]])
	PlayLog.note("IED", "planted #%d of side %d at %s" % [id, b.team, _where(b.global_position)])
	return b




func _marks_for(team: int) -> void :
	var cmd = game.get("command") if game != null else null
	if cmd != null and is_instance_valid(cmd) and int(game.get("player_team")) == team and not bool(cmd.get("spectating")):
		MARKS.ensure(cmd)



static func unstake(g, id: int) -> bool:
	var f: = of(g)
	if f == null or not f.pending.has(id):
		return false
	f.pending.erase(id)
	f.stamp += 1
	return true



static func staked_on(g, c: Vector2i) -> int:
	var tn = g.get("trench") if g != null else null
	if tn == null or not tn.works.has(c):
		return 0
	var meta: Dictionary = tn.works[c].get("meta", {})
	if String(meta.get("job", "")) != TrenchNet.JOB_IED:
		return 0
	return int(meta.get("ied", 0))



static func plant_now(g, team: int, at: Vector3, to: Vector3, look: int, yaw: = 0.0) -> Ied:
	var f: = of(g, true)
	if f == null:
		return null
	var id: = f._next_id
	f._next_id += 1
	var at0: = Vector3(at.x, Terraces.y_at(at) if Terraces.on else 0.0, at.z)
	return f._plant(id, {"team": team, "at": at0, "to": Vector3(to.x, at0.y, to.z), "look": look, "yaw": yaw})





static func detonate(g, id: int, by_team: int) -> bool:
	var f: = of(g)
	if f == null or not f.bombs.has(id):
		return false
	var b: Ied = f.bombs[id]
	if b.team != by_team or b.blown:
		return false
	b.set_off("detonator", 0.0)
	if log_on:
		print("[ied] DETONATE #%d by side %d" % [id, by_team])
	return true



static func round_through(g, from: Vector3, to: Vector3) -> void :
	if not busy:
		return
	var f: = of(g)
	if f == null or f.bombs.is_empty():
		return
	for b in f.bombs.values():
		if (b as Ied).round_hits(from, to):
			(b as Ied).set_off("round", 0.03)



static func blast_near(g, at: Vector3, size: float) -> void :
	if not busy:
		return
	var f: = of(g)
	if f == null or f.bombs.is_empty() or Net.puppet():
		return
	var r: = clampf(SET_OFF_BASE + SET_OFF_PER * size, SET_OFF_MIN, SET_OFF_MAX)
	for b in f.bombs.values():
		var bi: = b as Ied
		if bi.blown or bi.fuse == 0.0:
			continue
		var d: = bi.centre().distance_to(at)
		if d < r:
			bi.set_off("blast", 0.06 + 0.1 * f._rng.randf())
			if log_on:
				print("[ied] #%d set off by a blast of size %.2f %.1f m from it" % [bi.id, size, d])





static func tick_of(g, delta: float) -> void :
	var f: = of(g)
	if f != null:
		f.tick(delta)


func tick(delta: float) -> void :
	if Net.puppet() or game == null:
		return
	_prune_t -= delta
	if _prune_t <= 0.0:
		_prune_t = 1.0
		_prune_pending()
		_tend()
	if bombs.is_empty():
		_last.clear()
		if pending.is_empty():
			busy = false
		return
	_spot_t -= delta
	var spot_now: = _spot_t <= 0.0
	if spot_now:
		_spot_t = SPOT_EVERY
	var seen: = {}
	var gone: Array = []

	var hulls: Array = []
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead or v.heli != null:
			continue
		var vp: Vector3 = v.global_position
		hulls.append([v, vp.x, vp.z])
	for id in bombs:
		var b: Ied = bombs[id]
		if b.blown or not is_instance_valid(b):
			gone.append(id)
			continue
		if b.fuse >= 0.0:
			b.fuse -= delta
			if b.fuse <= 0.0:
				gone.append(id)
			continue
		var mid: = b.mid

		var trip: = b.half + MEN_PAD
		var trip2: = trip * trip
		var reach: = maxf(trip, Ied.SPOT_RANGE) if spot_now else trip
		var reach2: = reach * reach
		for s in game.near(mid, reach):
			var p: Vector3 = s.global_position
			var dx: = p.x - mid.x
			var dz: = p.z - mid.z
			var d2: = dx * dx + dz * dz
			if d2 > reach2 or not b.catches(s):
				continue
			if d2 <= trip2:
				var key: int = s.get_instance_id()
				seen[key] = p
				if b.step_catches(_last.get(key, Vector3.INF), p):
					b.set_off("wire")
					break
			if spot_now:
				_spot(b, s, true)
		if b.fuse >= 0.0:
			continue
		for h: Array in hulls:
			if absf(float(h[1]) - mid.x) > HULL_NEAR or absf(float(h[2]) - mid.z) > HULL_NEAR:
				continue
			var v = h[0]
			if int(v.team) == b.team or not is_instance_valid(v) or v.dead:
				continue
			if b.hull_catches(v):
				b.set_off("crush")
				break
	_last = seen
	for id in gone:
		_explode(id)
	if _restamp:
		_restamp = false
		var tn = game.get("trench")
		if tn != null:
			tn.stamp_fields()



func _explode(id) -> void :
	if not bombs.has(id):
		return
	var b: Ied = bombs[id]
	bombs.erase(id)
	stamp += 1
	if not is_instance_valid(b) or b.blown:
		return
	var why: = b.cause if b.cause != "" else "detonator"
	blown_n[why] = int(blown_n.get(why, 0)) + 1
	last_blast = [b.centre(), b.team, why]
	if b.spotted != 0:
		_restamp = true
	if log_on:
		print("[ied] BLOWN #%d side %d at %s: %s" % [b.id, b.team, _where(b.global_position), why])
	PlayLog.note("IED", "#%d of side %d went up at %s (%s)" % [b.id, b.team, _where(b.global_position), why])
	b.go_off()



func _spot(b: Ied, s, _now: bool) -> void :
	if not spot_on:
		return
	var bit: = 1 << clampi(int(s.team), 0, 7)
	if b.spotted & bit:
		return
	var at: = b.global_position_or_at()
	var d: = Ied.seg_dist(Vector2(s.global_position.x, s.global_position.z), b.a2, b.b2)
	d = minf(d, Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length())
	if d > Ied.SPOT_RANGE:
		return
	var chance: = TrenchNet.MINE_SPOT_CHANCE * Ied.SPOT_K * SPOT_EVERY * (1.0 - clampf(d / Ied.SPOT_RANGE, 0.0, 0.9))
	if _rng.randf() >= chance:
		return
	var space: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(s.eye_position(), at + Vector3.UP * 0.25, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	if not space.intersect_ray(q).is_empty():
		return
	b.spotted |= bit
	found_n += 1
	stamp += 1
	_stamp_one(b)
	if log_on:
		print("[ied] FOUND #%d of side %d by %s of side %d" % [b.id, b.team, String(s.name), int(s.team)])
	PlayLog.note("IED", "#%d of side %d found by side %d" % [b.id, b.team, int(s.team)])



func _tend() -> void :
	if pending.is_empty():
		return
	var tn = game.get("trench")
	if tn == null:
		return
	var now: = float(SimClock.ms()) * 0.001
	for id in pending:
		var e: Dictionary = pending[id]
		var c: Vector2i = e.cell
		if not tn.works.has(c) or not (tn.works[c].get("crew", []) as Array).is_empty():
			continue
		if now - float(e.get("t", now)) < SEND_AFTER or now - float(e.get("sent", -1000000000.0)) < SEND_EVERY:
			continue
		e["sent"] = now
		var best = null
		var bd: = SEND_R
		var holding: = not bool(game.call("human_team", int(e.team))) if game.has_method("human_team") else false
		for s in game.near(e.at, SEND_R):
			if not _idle_hand(s, int(e.team), holding):
				continue
			var d: float = (s.global_position - (e.at as Vector3)).length()
			if d < bd:
				bd = d
				best = s
		if best != null:
			best.brain.order_build_at(tn.centre_of(c))
			sent_n += 1
			if log_on:
				print("[ied] #%d nobody on it: %s sent from %.0f m" % [int(id), String(best.name), bd])
		elif log_on:
			print("[ied] #%d nobody on it, and no man of side %d idle within %.0f m" % [int(id), int(e.team), SEND_R])







const HOLD_R: = 4.0
static func _idle_hand(s, team: int, holding: = false) -> bool:
	if s == null or not is_instance_valid(s) or s.dead or s.downed or int(s.team) != team or bool(s.get("below")):
		return false
	var br = s.brain
	if br == null or not is_instance_valid(br) or not br.can_dig():
		return false
	if bool(br.get("build_ordered")) or bool(s.get("digging")):
		return false
	var dc = br.get("dig_cell")
	if dc != null and (dc as Vector2i).x > -9000:
		return false
	if not br.has_order():
		return true
	if not holding or int(br.get("order_kind")) != SoldierBrain.OrderKind.MOVE:
		return false
	var at = br.get("order_at")
	return at is Vector3 and (at as Vector3) != Vector3.INF and (s.global_position - (at as Vector3)).length() < HOLD_R



func _prune_pending() -> void :
	if pending.is_empty():
		return
	var tn = game.get("trench")
	var drop: Array = []
	for id in pending:
		var c: Vector2i = pending[id].cell
		if tn == null or staked_on(game, c) != int(id):
			drop.append(id)
	for id in drop:
		pending.erase(id)
		stamp += 1





static func found_by(g, team: int) -> Array:
	var out: Array = []
	var f: = of(g)
	if f == null:
		return out
	var bit: = 1 << clampi(team, 0, 7)
	for b in f.bombs.values():
		var bi: = b as Ied
		if bi.team != team and (bi.spotted & bit) != 0 and not bi.blown:
			out.append(bi.centre())
	return out



static func stamp_found(g) -> void :
	var f: = of(g)
	if f == null or g.get("map") == null:
		return
	for b in f.bombs.values():
		if (b as Ied).spotted != 0 and not (b as Ied).blown:
			f._stamp_one(b)


func _stamp_one(b: Ied) -> void :
	if game == null or game.get("map") == null:
		return
	var a: = b.wire_a()
	game.map.stamp_hazard(b.global_position_or_at(), 1.6, 1.0)
	var d: = b.wire_to - a
	var n: = maxi(int(ceil(Vector2(d.x, d.z).length() / 1.2)), 1)
	for i in n + 1:
		game.map.stamp_hazard(a + d * (float(i) / float(n)), 1.6, 0.8)




func _exit_tree() -> void :
	if _cur == self:
		_cur = null
	busy = false
	IedLooks.clear()
	Ied.clear_cache()


static func _where(p: Vector3) -> String:
	return "(%d, %d)" % [roundi(p.x), roundi(p.z)]
