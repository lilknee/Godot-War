class_name RtsOps
extends RefCounted




































































































































enum Kind{RECON, AIR_ASSAULT, ROAD_RAID, COUNTER, ESCORT, DECOY, HUNT, AMBUSH, 
	ROAD_GUARD, RESCUE, TUNNEL_CLEAR, TUNNEL_AMBUSH, TUNNEL_RAID, TUNNEL_MOVE}


const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")

const EXP_GEN: = preload("res://scripts/logistics/exp_general.gd")

const DECK_MOUNT: = preload("res://scripts/vehicles/deck_mount.gd")

const RTS_BEHIND: = preload("res://scripts/logistics/rts_behind.gd")
const KIND_NAME: = ["RECON", "AIR_ASSAULT", "ROAD_RAID", "COUNTER", "ESCORT", "DECOY", 
	"HUNT", "AMBUSH", "ROAD_GUARD", "RESCUE", "TUNNEL_CLEAR", "TUNNEL_AMBUSH", "TUNNEL_RAID", 
	"TUNNEL_MOVE"]
enum Phase{MOUNT, GO, LOOK, WAIT, KILL, HOME, COLLECT, ASSAULT, CONVERGE, SHADOW, DONE, 
	MUSTER, ENTER, CLEAR, LIE, STRIKE, DESCEND}
const PHASE_NAME: = ["MOUNT", "GO", "LOOK", "WAIT", "KILL", "HOME", "COLLECT", 
	"ASSAULT", "CONVERGE", "SHADOW", "DONE", "MUSTER", "ENTER", "CLEAR", "LIE", "STRIKE", 
	"DESCEND"]


const RIDERS: = 2



const RUNNER_LEG: = 40.0

const RUNNER_FROM: = 4



const RECON_COOL: = 60.0

const MOUNT_TIMEOUT: = 25.0

const LOOK_DWELL: = 12.0
const LOOK_NEAR: = 30.0

const RAID_WAIT: = 90.0
const RAID_KILL: = 30.0
const RAID_LOS: = 90.0

const HULL_FLEE: = 4
const HULL_FLEE_R: = 60.0

const COUNTER_LIFE: = 75.0




static var counter_gate_on: = not UserArgs.args.has("--oldcounter")







static var haul_guard_on: = not UserArgs.args.has("--oldhaulguard")
const COUNTER_LOST_LIFE: = 180.0
const COUNTER_LOST_R: = 60.0

var _counter_lost: = {}
var counters_held: = {}




const HUNT_LIFE: = 240.0
const HUNT_LOST: = 60.0
const HUNT_COOL: = 40.0
const HUNT_ROAD_R: = 90.0
const HUNT_BASE_R: = 140.0

const HUNT_SECTIONS: = 2
var _hunt_t: = {}
const HIT_LIFE: = 45.0

const ESCORT_LIFE: = 180.0








const GUARD_LOSS: = 240.0
const GUARD_LOSS_R: = 60.0
const GUARD_ARMOUR_R: = 120.0
const GUARD_KEEP_R: = 160.0
const GUARD_CONF: = 0.35
const GUARD_HOLD: = 90.0
const GUARD_MIN: = 120.0
const GUARD_MOVE: = 80.0
const GUARD_BREAK: = 0.4
const GUARD_MEN: = 3
const GUARD_POSTS_PER_PASS: = 2


var guard_secs: = {}
var guards_posted: = {}


const AIR_ASSAULT_HOLD: = 90.0
const AIR_MIN_MEN: = 5


const DROP_PAST: = 30.0
const DROP_CLEAR: = 36.0
const DROP_THREAT: = 0.8

const MAX_BASE: = 2


const WITHDRAW_HOLD: = 20.0
const WITHDRAW_CLEAR: = 10.0
const WITHDRAW_AGAIN: = 60.0
const WITHDRAW_MAX: = 120.0

const WITHDRAW_MIN_PEAK: = 3

const HOUSE_LIFE: = 480.0
const HOUSE_MEN: = 4
const HOUSE_REACH: = 100.0








const CLEAR_MEN: = 6
const CLEAR_STANDOFF: = 26.0







const MUSTER_NEAR: = 30.0
const MUSTER_TIMEOUT: = 75.0
const ENTER_TIMEOUT: = 70.0
const CLEAR_BREAK: = 0.45
const CLEAR_LIFE: = 320.0
const CLEAR_AGAIN: = 240.0
const CLEAR_REACH: = 260.0


const CLEAR_PER_CELL: = 2
const CLEAR_FRONT: = 3





const AMBUSH_MEN: = 4
const AMBUSH_NEAR: = 40.0
const AMBUSH_WAIT: = 240.0
const AMBUSH_TRIGGER: = 26.0
const AMBUSH_CONTACTS: = 2
const AMBUSH_HOLD: = 45.0


const RAID_MEN: = 5
const RAID_REACH: = 80.0
const RAID_HOLD: = 70.0


const RAIDS_TWO_AT: = 4








static var rescue_raid_on: = not UserArgs.args.has("--norescueraid")
const RESCUE_SEEN: = 180.0
const RESCUE_WORTH: = 4
const RESCUE_MIN_MEN: = 3
const RESCUE_REACH: = 320.0
const RESCUE_LIFE: = 150.0
const RESCUE_NEAR: = 30.0











const MOVE_IN_R: = 60.0
const MOVE_OUT_R: = 70.0
const MOVE_WORTH: = 90.0
const MOVE_SAVES: = 1.1
const MOVE_MEN: = 3

const TUNNEL_BREAK: = 0.5



const LIE_MEN: = 3





const LIE_SLOTS: = 3

const LIE_GAP: = 0.9
const LIE_NEAR: = 9.0
const LIE_REACH: = 26.0
const LIE_IDEAL: = 17.0


const LIE_QUIET: = 30.0


const LIE_WAIT: = 240.0
const LIE_TOTAL: = 420.0


const LIE_FIGHT_QUIET: = 15.0
const LIE_FIGHT_MAX: = 150.0


const LIE_AGAIN: = 0.6

const LIE_LAID: = 0.7


const LIE_POSTS_PER_PASS: = 2

const LIE_EVERY: = 15.0


const LIE_SPARE: = 2


const LIE_SETTLE: = 6.0
const LEG_TIMEOUT: = 240.0


const TUNNEL_RALLY_R: = 60.0

var cmd: RtsCommander = null
var game: Node = null
var net: SupplyNet = null


var _ops: = {}

var _reserve: = {}

var _peak: = {}

var _wd: = {}

var _rallied: = {}

var _houses: = {}

var _hits: = {}

var _recon_t: = {}

var _cleared: = {}

var _wd_hatch: = {}


var tunnel_parties: = 0
var tunnel_men_down: = 0
var ambushes_sprung: = 0
var raids_up: = 0

var rescues_up: = 0
var rescued_men: = 0

var lie_laid: = 0
var lie_sprung: = 0

var _lie_t: = {}

var _rng: = {}
var _started: = 0
var _finished: = 0
var _wd_n: = 0
var _houses_n: = 0
var _by_kind: = {}




func _k(team: int) -> int:
	var f: = SupplyNet.ordering_force
	return team if f < 1 or net == null or not net.split(team) else team + 2 * f


func setup(c: RtsCommander) -> void :
	cmd = c
	game = c.game
	net = c.net





func withdrawals(team: int, p: CommanderPersonality, free: Array) -> Array:
	var held: Array = []
	var now: = _now()
	var mine: = cmd._my_squads(team)
	for sq in free.duplicate():
		if sq.player:
			continue
		var sid: int = sq.get_instance_id()
		var alive: int = sq.alive().size()
		if _wd.has(sid):
			var w: Dictionary = _wd[sid]
			if sq.in_contact():
				w.clear_since = now
			var keep: bool = now - float(w.since) < WITHDRAW_HOLD\
			or now - float(w.clear_since) < WITHDRAW_CLEAR
			if keep and now - float(w.since) < WITHDRAW_MAX and alive > 0:
				sq.cmd = Squad.Cmd.WITHDRAW
				sq.cmd_at = w.rally
				sq.objective = w.rally
				_wd[sid] = w
				held.append(sq)
				continue
			_wd.erase(sid)
			_rallied[sid] = now
			_peak[sid] = alive
			continue
		_peak[sid] = maxi(int(_peak.get(sid, alive)), alive)
		if p.withdraw_at <= 0.0 or mine.size() < 2:
			continue
		if now - float(_rallied.get(sid, -9999.0)) < WITHDRAW_AGAIN:
			continue
		if not sq.in_contact():
			continue
		var peak: int = int(_peak[sid])
		if peak < WITHDRAW_MIN_PEAK or alive <= 0:
			continue
		if float(alive) >= p.withdraw_at * float(peak):
			continue
		if EXP_GEN.picket_holds(cmd, team, sq):
			continue
		var rally: = _rally_point(team, sq)
		_wd[sid] = {"since": now, "clear_since": now, "rally": rally}
		sq.cmd = Squad.Cmd.WITHDRAW
		sq.cmd_at = rally
		sq.objective = rally
		cmd._plan[sid] = {"task": RtsCommander.Task.WITHDRAW, "at": rally, "since": now}
		cmd._last_note[team] = "a section at %d of %d breaks contact%s" % [alive, peak, 
			" into a hatch" if _wd_hatch.has(sid) else ""]
		_wd_n += 1
		held.append(sq)
	for sq in held:
		_tunnel_withdraw(sq)
	return held









func _tunnel_withdraw(sq) -> void :
	var sid: int = sq.get_instance_id()
	var e = _wd_hatch.get(sid)
	if e == null:
		return
	if not is_instance_valid(e) or not e.built:
		_wd_hatch.erase(sid)
		return
	var tn = game.get("tunnels")
	if tn == null:
		return
	var head: Vector3 = e.surface_point()
	var floor_at: Vector3 = _floor_in(tn, e)



	var room: int = tn.capacity_for(e)
	for m in sq.alive():
		var b: Soldier = m.body
		if b.below or (m.has_order() and tn.below(m.order_at)):
			room -= 1
	var i: = 0
	for m in sq.alive():
		if room <= 0:
			break
		var b: Soldier = m.body
		if b.below or b.traversing_ladder():
			continue
		if Vector2(b.global_position.x - head.x, b.global_position.z - head.z).length() > 7.0:
			continue
		if m.has_order() and tn.below(m.order_at):
			continue
		m.take_order(_channel_spot(tn, floor_at, i, e.ladder_foot()), null, 3.0, true)
		i += 1
		room -= 1



func _floor_in(tn, e) -> Vector3:
	var fp: Vector3 = e.floor_point()
	var away: Vector3 = fp - e.ladder_foot()
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.0001 else Vector3.BACK
	return tn.nearest_channel_point(fp + away * 2.2, 0.4)






func _channel_spot(tn, at: Vector3, i: int, away_from: = Vector3.INF) -> Vector3:
	if i == 0:
		return at
	var c: Vector2i = tn.cell_near(at)
	if c == TrenchNet.NONE:
		return at
	var along: = Vector3.ZERO
	var best: = - INF
	for d: Vector2i in TrenchNet.DIRS:
		if not tn.has(c + d):
			continue
		var dir: = Vector3(float(d.x), 0.0, float(d.y))
		var sc: float = 0.0
		if away_from != Vector3.INF:
			var to: = at + dir * TrenchNet.CELL
			sc = Vector2(to.x - away_from.x, to.z - away_from.z).length()
		if sc > best:
			best = sc
			along = dir
	if along == Vector3.ZERO:
		return at
	var across: = Vector3( - along.z, 0.0, along.x)
	var p: Vector3 = at + along * float((i + 1) / 2) * 1.4\
	+ across * (0.55 if i % 2 == 0 else -0.55)
	return tn.nearest_channel_point(p, 0.4)





func _rally_point(team: int, sq) -> Vector3:
	var here: Vector3 = sq.centre()
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(here)
		if d < best_d:
			best_d = d
			best = f
	var sid: int = sq.get_instance_id()
	_wd_hatch.erase(sid)


	var e = _nearest_hatch(team, here, TUNNEL_RALLY_R, false)
	if e != null and not sq.centre_below():
		var hd: float = Vector2(e.surface_point().x - here.x, e.surface_point().z - here.z).length()
		if hd < best_d:
			_wd_hatch[sid] = e
			return e.surface_point()
	if best != null:
		return cmd._garrison_point(team, best)
	return cmd._gate_of(team)





func _nearest_hatch(team: int, from: Vector3, r: float, joined: = false):
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn):
		return null
	var best = null
	var best_d: = r
	for e in tn.entrances:
		if not is_instance_valid(e) or not e.built or e.team != team:
			continue
		var d: float = Vector2(e.surface_point().x - from.x, e.surface_point().z - from.z).length()
		if d >= best_d:
			continue
		if joined and _other_hatch(tn, e) == null:
			continue
		best_d = d
		best = e
	return best




func _other_hatch(tn, e, toward: = Vector3.INF):
	var best = null
	var best_d: = INF
	for o in tn.entrances:
		if o == e or not is_instance_valid(o) or not o.built or o.team != e.team:
			continue
		if tn.cell_route(e.cell, o.cell).is_empty():
			continue
		var d: float = 0.0 if toward == Vector3.INF\
		else Vector2(o.surface_point().x - toward.x, o.surface_point().z - toward.z).length()
		if d < best_d:
			best_d = d
			best = o
	return best



func _standing(team: int, p: CommanderPersonality, free: Array, held: Array) -> void :
	var now: = _now()




	if cmd.war != null:
		_reserve.erase(_k(team))
		for sid in _houses.keys():
			var hsq = instance_from_id(sid)
			if hsq == null or not is_instance_valid(hsq):
				_houses.erase(sid)
				continue
			if hsq.team != team:
				continue
			_houses.erase(sid)
			for m in hsq.alive():
				m.clear_order()
		return


	RtsOutposts.standing(self, team, free, held)

	var res = _reserve.get(_k(team))
	if res != null and ( not is_instance_valid(res) or res.alive().is_empty()):
		_reserve.erase(_k(team))
		res = null
	var rear: = _rear_base(team)



	if res == null and p.reserve_at > 0 and free.size() >= maxi(p.reserve_at, 3)\
	and rear != null:

		var best = null
		var best_d: = INF
		for sq in free:
			if sq.in_contact():
				continue
			var d: float = (sq.centre() as Vector3).distance_to(rear.global_position)
			if d < best_d:
				best_d = d
				best = sq
		if best != null:
			_reserve[_k(team)] = best
			res = best
			cmd._last_note[team] = "a section held in reserve"
	if res != null and free.has(res):
		if rear == null:
			_reserve.erase(_k(team))
		else:
			var at: = cmd._garrison_point(team, rear)
			res.cmd = Squad.Cmd.MOVE
			res.cmd_at = at
			res.objective = at
			cmd._plan[res.get_instance_id()] = {"task": RtsCommander.Task.RESERVE, 
				"at": at, "since": now}
			held.append(res)

	for sid in _houses.keys():
		var h: Dictionary = _houses[sid]
		var sq = instance_from_id(sid)
		var b = h.building
		if sq == null or not is_instance_valid(sq) or sq.alive().size() < 2\
		or b == null or b.fallen or now - float(h.since) > HOUSE_LIFE:
			_houses.erase(sid)
			if sq != null and is_instance_valid(sq):
				for m in sq.alive():
					m.clear_order()
			continue
		if free.has(sq):
			sq.cmd = Squad.Cmd.HOLD
			sq.cmd_at = b.centre
			held.append(sq)
	if not p.houses or cmd.ground == null:
		return
	var pic: = cmd._pic(team)
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var taken: = false
		for sid in _houses:
			if _houses[sid].base == f:
				taken = true
				break
		if taken:
			continue
		var b = cmd.ground.house_for(team, f, pic)
		if b == null:
			continue
		var best = null
		var best_d: = HOUSE_REACH
		for sq in free:
			if held.has(sq) or sq.in_contact() or sq.alive().size() < HOUSE_MEN:
				continue
			var d: float = (sq.centre() as Vector3).distance_to(b.centre)
			if d < best_d:
				best_d = d
				best = sq
		if best == null:
			continue
		_garrison_house(team, best, b)
		_houses[best.get_instance_id()] = {"building": b, "since": now, "base": f}
		cmd._plan[best.get_instance_id()] = {"task": RtsCommander.Task.HOUSE, 
			"at": b.centre, "since": now}
		cmd._last_note[team] = "a section put into a house astride the approach"
		_houses_n += 1
		held.append(best)



func _rear_base(team: int) -> Fob:
	var gate: = cmd._gate_of(team)
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(gate)
		if d < best_d:
			best_d = d
			best = f
	return best






func _garrison_house(team: int, sq, b, fortify: = true) -> void :




	if b.get("block") != null and not BLOCK_TAKE.old:
		_take_block(team, sq, b)
		return
	var t0: = Time.get_ticks_usec()
	var slots: = _window_slots(team, sq, b)
	var doors: = _door_spots(team, b)
	var t1: = Time.get_ticks_usec()
	var men: Array = sq.alive().duplicate()
	var to: Vector3 = b.centre
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(to)\
		< y.body.global_position.distance_squared_to(to))

	var roof: = RoofWalk.roof_slots(b, func(p): return p.reserved_by == null or not is_instance_valid(p.reserved_by)\
	or men.has(p.reserved_by), men.size())
	var spare: = 0
	for m in men:
		if not roof.is_empty():
			var up: CoverPoint = roof.pop_front()
			m.hold_building(b, up.position, up)
		elif not slots.is_empty():
			var slot: CoverPoint = slots.pop_front()
			m.hold_building(b, slot.position, slot)
		elif not doors.is_empty():
			m.hold_building(b, doors.pop_front(), null)
		else:
			m.hold_building(b, _spare_spot(b, spare), null)
			spare += 1
	var t2: = Time.get_ticks_usec()
	sq.cmd = Squad.Cmd.HOLD
	sq.cmd_at = b.centre
	sq.objective = b.centre







	if fortify and game.has_method("fortify_building") and (game.supply == null
			or game.supply.spend(team, float(CommandLayer.FORTIFY_COST))):
		game.fortify_building(b, team)
	var t3: = Time.get_ticks_usec()
	if t3 - t0 > 20000:
		print("[ops] slow garrison order: slots %d ms, orders %d ms, fortify %d ms" % [
			(t1 - t0) / 1000, (t2 - t1) / 1000, (t3 - t2) / 1000])






func _take_block(team: int, sq, b) -> void :
	var blk = b.block
	var men: Array = sq.alive().duplicate()
	var bodies: Array = []
	for m in men:
		bodies.append(m.body)
	var mid: Vector3 = blk.building.centre
	var at: = mid
	if game.map != null:
		var reach: float = maxf(blk.layout.rect.size.x, blk.layout.rect.size.y) * 0.5 + 14.0
		var best: = - INF
		for i in 8:
			var a: = TAU * float(i) / 8.0
			var p: = mid + Vector3(cos(a), 0.0, sin(a)) * reach
			var e: float = game.map.exposure_at(team, p)
			if e > best:
				best = e
				at = p
	var slots: Array = BLOCK_TAKE.slots(blk, men.size(), bodies, BlockView.NONE, at)
	var to: Vector3 = blk.layout.entrance_out(0)
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(to)\
		< y.body.global_position.distance_squared_to(to))
	var spare: = 0
	for m in men:
		if not slots.is_empty():
			var slot: CoverPoint = slots.pop_front()
			m.hold_building(b, slot.position, slot)
		else:
			var s: int = spare % blk.layout.sections.size()
			m.hold_building(b, blk.layout.hall_point(s, maxi(blk.storeys - 1, 1)), null)
			spare += 1
	sq.cmd = Squad.Cmd.HOLD
	sq.cmd_at = mid
	sq.objective = mid








func _garrison_some(_team: int, sq, b, n: int) -> int:
	var men: Array = sq.alive().duplicate()
	var to: Vector3 = b.centre
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(to)\
		< y.body.global_position.distance_squared_to(to))
	var inside: = 0
	var sent: = 0
	var k: = 0
	for m in men:
		if m.get("order_house") == b:
			inside += 1
			k += 1
			continue
		if sent >= n:
			continue



		var spot: = _spare_spot(b, k)
		var slot: CoverPoint = null
		if b is FobBunker and FobBunker.place_on:
			var rows: Array = (b as FobBunker).place([m], sq.centre())
			if not rows.is_empty():
				spot = rows[0][2]
				slot = rows[0][1]
		m.hold_building(b, spot, slot)
		k += 1
		sent += 1
		inside += 1
	sq.cmd = Squad.Cmd.HOLD
	sq.cmd_at = b.centre
	sq.objective = b.centre
	return inside


func _window_slots(team: int, sq, b) -> Array:
	var slots: Array = []
	if game.cover == null:
		return slots
	var wins: = {}
	var reach: = maxf(b.rect.size.x, b.rect.size.y) * 0.75 + 6.0
	for p: CoverPoint in game.cover.near(b.centre, reach, team):
		if not p.window or p.upper:
			continue
		if not b.contains(p.position):
			continue
		if p.reserved_by != null and is_instance_valid(p.reserved_by):
			var ours: = false
			for m in sq.alive():
				if m.body == p.reserved_by:
					ours = true
					break
			if not ours:
				continue
		if game.map != null and game.map.is_solid_world(p.position):
			continue
		if not wins.has(p.source_box):
			var outside: Vector3 = p.position - p.normal * 5.0
			var threat: = 0.0
			if game.map != null:
				threat = game.map.exposure_at(team, outside)
			wins[p.source_box] = {"at": p.position, "threat": threat, "slots": []}
		wins[p.source_box]["slots"].append(p)
	var taken: Array[Vector3] = []
	while not wins.is_empty():
		var best_key = null
		var best: = -1000000000.0
		for k in wins:
			var w: Dictionary = wins[k]
			var sc: float = w["threat"] * 5.0
			for t in taken:
				var d: float = t.distance_to(w["at"])
				if d < 6.5:
					sc -= (6.5 - d) * 0.9
			if sc > best:
				best = sc
				best_key = k
		var w2: Dictionary = wins[best_key]
		taken.append(w2["at"])
		slots.append_array(w2["slots"])
		wins.erase(best_key)
	return slots


func _door_spots(team: int, b) -> Array:
	var out: Array = []
	for o in b.doors:
		var score: = 0.0
		if game.map != null:
			score = game.map.exposure_at(team, o.pos + o.normal * 5.0)
		out.append([score, o])
	out.sort_custom( func(x, y): return x[0] > y[0])
	var spots: Array = []
	for e in out:
		var o = e[1]
		var along: = Vector3( - o.normal.z, 0.0, o.normal.x)
		for k in 2:
			var side: = (float(k) - 0.5) * 1.35
			spots.append(o.inside_point() + along * side)
	return spots


func _spare_spot(b, i: int) -> Vector3:

	if b is FobBunker:
		return (b as FobBunker).ground_spot(i)
	if i == 0:
		return b.centre
	var ring: = int(floor(sqrt(float(i) * 1.4) + 1.0))
	var a: = TAU * float(i) * 0.618034
	return b.centre + Vector3(cos(a), 0.0, sin(a)) * 2.3 * float(ring)






func tick(team: int, p: CommanderPersonality, jobs: Array, free: Array) -> Array:
	var held: Array = []
	_advance(team, p)
	for op in _ops.get(_k(team), []):
		for sq in op.squads:
			if is_instance_valid(sq) and not sq.alive().is_empty() and free.has(sq):
				held.append(sq)
	_standing(team, p, free, held)






	var avail: Array = []




	var force: RtsForce = cmd.war.force if cmd.war != null and cmd.brain != null\
	else null
	for sq in free:
		if not held.has(sq) and not (cmd.war != null and cmd.war.is_picket(team, sq))\
		and not (cmd.war != null and cmd.war.is_scout(team, sq))\
		and not (force != null and force.holds_section(sq)):
			avail.append(sq)




	var digging: Array = []
	for sq in avail:
		var st: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
		if bool(st.get("tunnel", false)) and int(st.get("task", -1)) == RtsCommander.Task.DIG:
			digging.append(sq)
	var started: = _start(team, p, jobs, avail, digging)
	if not started.is_empty():
		for sq in started.squads:
			if not held.has(sq):
				held.append(sq)
	return held



func holds_hull(v: Vehicle) -> bool:
	for gk in _ops:
		for op in _ops[gk]:
			if op.get("hull") == v:
				return true
	return false


func note_hit(f: Fob, from: Vector3, _amount: float) -> void :
	_hits[f.team] = {"fob": f, "from": from, "when": _now()}


func running(team: int, kind: int) -> bool:
	for op in _ops.get(_k(team), []):
		if int(op.kind) == kind:
			return true
	return false




func _start(team: int, p: CommanderPersonality, jobs: Array, avail: Array, 
		digging: Array = []) -> Dictionary:
	var mine: Array = _ops.get(_k(team), [])
	var cap: int = MAX_BASE + avail.size() / 3





	var brain_on: bool = cmd.brain != null





	var budget: = true
	if brain_on:
		cap = mini(cap, maxi(RtsSettings.i().ai_max_ops - 1, 1))
		var held: = 0
		for op in mine:
			held += (op.squads as Array).size()
		var total: int = maxi(cmd._my_squads(team).size(), 1)
		budget = mine.size() < maxi(RtsSettings.i().ai_max_ops - 1, 1)\
		and float(held) < ceil(RtsSettings.i().ai_support_cap * float(total))
		if float(held) >= ceil(RtsSettings.i().ai_support_cap * float(total)):
			cap = mini(cap, mine.size())


		if cmd.war != null and cmd.war.force != null and cmd.war.force.short_of(team) > 0:
			cap = mini(cap, mine.size())
	var cands: Array = []





	var rest: Array = avail
	if not digging.is_empty():
		rest = []
		for sq in avail:
			if not digging.has(sq):
				rest.append(sq)
	var counter: = _counter_candidate(team, p, rest if not rest.is_empty() else avail)
	if not counter.is_empty():
		cands.append(counter)

	avail = rest








	var clear: = _clear_candidate(team, p, avail)

	var hunt: = _hunt_candidate(team, p, avail)


	var guard: = {}
	var road_esc: = {}
	if RtsOpponent.guard_on() and budget:
		guard = _guard_candidate(team, p, avail)
		if guard.is_empty() and not cmd.opponent(team).losses_since(GUARD_LOSS).is_empty():
			road_esc = _escort_candidate(team, p, avail)




	if budget and mine.size() < MAX_BASE + avail.size() / 3:
		var rescue: = _rescue_candidate(team, p, avail)
		if not rescue.is_empty():
			cands.append(rescue)
	if mine.size() < cap:
		var recon: = _recon_candidate(team, p, avail)
		if not recon.is_empty():
			cands.append(recon)
		var air: = _air_candidate(team, p, avail)
		if not air.is_empty():
			cands.append(air)
		var raid: = _raid_candidate(team, p, avail)
		if not raid.is_empty():
			cands.append(raid)
		var esc: = _escort_candidate(team, p, avail)
		if not esc.is_empty():
			cands.append(esc)
		var amb: = _ambush_candidate(team, p, avail)
		if not amb.is_empty():
			cands.append(amb)
		var lie: = _lie_up_candidate(team, p, avail)
		if not lie.is_empty():
			cands.append(lie)
		var raid2: = _tunnel_raid_candidate(team, p, avail)
		if not raid2.is_empty():
			cands.append(raid2)
	if cands.is_empty() and clear.is_empty() and hunt.is_empty() and guard.is_empty()\
	and road_esc.is_empty():
		return {}



	if brain_on:
		var dct: Dictionary = cmd.brain.doctrine(team)
		for c in cands:
			match int(c.kind):
				Kind.ROAD_RAID:
					c.score = float(c.score) * RtsSettings.i().ai_w_logistics * float(dct.raids)
				Kind.AMBUSH, Kind.TUNNEL_RAID, Kind.TUNNEL_AMBUSH:
					c.score = float(c.score) * float(dct.raids)
				Kind.AIR_ASSAULT:
					c.score = float(c.score) * float(dct.fires)

	var pick: Dictionary = {}
	if not counter.is_empty():
		pick = counter
	elif not hunt.is_empty():
		pick = hunt
	elif not clear.is_empty():
		pick = clear
	elif not guard.is_empty():
		pick = guard
	elif not road_esc.is_empty():
		pick = road_esc
	else:
		pick = _draw(team, p, cands)
	if pick.is_empty():
		return {}



	if brain_on and cmd.war != null and cmd.war.force != null\
	and int(pick.kind) in [Kind.COUNTER, Kind.HUNT]\
	and cmd.war.force.answer(team, pick.at, String(pick.get("note", KIND_NAME[int(pick.kind)]))):
		return {}
	if bool(pick.get("lent", false)) and cmd.war != null and cmd.war.force != null:
		cmd.war.force.take_hull(pick.hull)
	var op: = _launch(team, p, pick)
	if op.is_empty():
		return {}
	mine.append(op)
	_ops[_k(team)] = mine
	_started += 1
	_by_kind[KIND_NAME[int(op.kind)]] = int(_by_kind.get(KIND_NAME[int(op.kind)], 0)) + 1
	cmd._last_note[team] = String(op.get("note", KIND_NAME[int(op.kind)]))
	return op



func _draw(team: int, p: CommanderPersonality, cands: Array) -> Dictionary:
	var rng: RandomNumberGenerator = _rng.get(team)
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.seed = int(game.cfg.map_seed) * 31 + team * 7 + 5
		_rng[team] = rng
	var t: float = maxf(p.temperature, 0.05)
	var best: = - INF
	for c in cands:
		best = maxf(best, float(c.score))
	var weights: Array = []
	var total: = 0.0
	for c in cands:
		var w: float = exp((float(c.score) - best) / t)
		weights.append(w)
		total += w
	var r: float = rng.randf() * total
	for i in cands.size():
		r -= float(weights[i])
		if r <= 0.0:
			return cands[i]
	return cands[cands.size() - 1]




func _being_taken(team: int) -> Fob:
	if net == null:
		return null
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and f.capture_team >= 0 and f.capture_team != team\
		and f.capture_t > 0.0:
			return f
	return null







func _town_being_taken(team: int):
	if net == null:
		return null
	for t in net.towns:
		if int(t.holder) == team and t.being_taken() and t.sees(team):
			return t
	return null





func _town_counter(team: int, p: CommanderPersonality, avail: Array, t) -> Dictionary:
	var squads: Array = []
	var res = _reserve.get(_k(team))
	if res != null and is_instance_valid(res) and not res.alive().is_empty():
		squads.append(res)
	var best = null
	var best_d: = INF
	for sq in avail:
		if sq == res:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(t.at)
		if d < best_d:
			best_d = d
			best = sq
	if best != null:
		squads.append(best)
	if squads.is_empty():
		return {}
	return {"kind": Kind.COUNTER, "score": 3.0 * p.op_counter
		* cmd.opponent(team).prior("COUNTER", Vector3.INF), "at": t.at, "fob": null, 
		"town": int(t.index), "squads": squads, "axis": Vector3.INF, 
		"note": "counter-attack: the %s is being taken, %d sections at its square" % [
			net.town_word().to_lower(), squads.size()]}




func _advance_town_counter(team: int, op: Dictionary, now: float) -> bool:
	var i: = int(op.get("town", -1))
	if net == null or i < 0 or i >= net.towns.size():
		op.result = -1
		return true
	var t = net.towns[i]
	var live: Array = []
	for sq in op.squads:
		if is_instance_valid(sq) and not sq.alive().is_empty():
			live.append(sq)
	if int(t.holder) != team or live.is_empty():
		op.result = -1
		return true
	var taking: bool = t.being_taken()
	if now - float(op.since) > COUNTER_LIFE or ( not taking and now - float(op.since) > 20.0):
		op.result = 0 if taking else 1
		return true
	for sq in live:
		_order(sq, Squad.Cmd.ASSAULT, t.at, RtsCommander.Task.COUNTER)
	return false








func _point_under_attack(team: int):
	if net == null or net.points == null or cmd.war == null:
		return null
	var intel: = cmd.intel(team)
	for pt in net.points.points:
		if int(pt.holder) != team:
			continue
		if pt.being_taken() and pt.sees(team):
			return pt
		var sq = cmd.war.picket_of(team, int(pt.index))
		if sq != null and sq.in_contact()\
		and cmd.threat_at(intel, pt.at, POINT_FIGHT_R) >= POINT_FIGHT:
			return pt
	return null




const POINT_FIGHT: = 1.0
const POINT_FIGHT_R: = 45.0





func _point_counter(team: int, p: CommanderPersonality, avail: Array, pt) -> Dictionary:
	var squads: Array = []
	var res = _reserve.get(_k(team))
	if res != null and is_instance_valid(res) and not res.alive().is_empty():
		squads.append(res)
	var best = null
	var best_d: = INF
	for sq in avail:
		if sq == res or cmd.war.is_picket(team, sq) or (sq.alive() as Array).size() < 3:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(pt.at)
		if d < best_d:
			best_d = d
			best = sq
	if best != null:
		squads.append(best)

	var more = EXP_GEN.counter_more(cmd, team, avail, pt, squads, res)
	if more != null:
		squads.append(more)
	if squads.is_empty():
		return {}
	return {"kind": Kind.COUNTER, "score": 3.0 * p.op_counter
		* cmd.opponent(team).prior("COUNTER", Vector3.INF), "at": pt.at, "fob": null, 
		"point": int(pt.index), "squads": squads, "axis": Vector3.INF, 
		"note": "counter-attack: point %s under attack, %d sections at its flag" % [
			String(pt.letter), squads.size()]}





func _advance_point_counter(team: int, op: Dictionary, now: float) -> bool:
	var i: = int(op.get("point", -1))
	if net == null or net.points == null or i < 0 or i >= net.points.points.size():
		op.result = -1
		return true
	var pt = net.points.points[i]
	var live: Array = []
	for sq in op.squads:
		if is_instance_valid(sq) and not sq.alive().is_empty():
			live.append(sq)
	if int(pt.holder) != team or live.is_empty():
		op.result = -1
		return true
	var hot: bool = pt.being_taken()\
	or cmd.threat_at(cmd.intel(team), pt.at, POINT_FIGHT_R) >= POINT_FIGHT
	if now - float(op.since) > COUNTER_LIFE or ( not hot and now - float(op.since) > 20.0):
		op.result = 0 if hot else 1
		return true
	for sq in live:
		if sq.cmd != Squad.Cmd.ASSAULT or (sq.cmd_at as Vector3).distance_to(pt.at) > 1.0:
			_order(sq, Squad.Cmd.ASSAULT, pt.at, RtsCommander.Task.COUNTER)
	return false


func _counter_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_counter <= 0.0 or running(team, Kind.COUNTER):
		return {}
	var pic: = cmd._pic(team)
	var f: Fob = null





	var taken: Fob = _being_taken(team)
	if taken != null:
		f = taken



	if taken == null:
		var town = _town_being_taken(team)
		if town != null:
			return _town_counter(team, p, avail, town)


		var point = _point_under_attack(team)
		if point != null:
			var pc: = _point_counter(team, p, avail, point)
			if not pc.is_empty():
				return pc
	var hit: Dictionary = _hits.get(team, {})
	if f == null and not hit.is_empty() and _now() - float(hit. when ) < HIT_LIFE:
		var hf = hit.get("fob")

		if hf != null and is_instance_valid(hf) and (hf as Fob).hp > 0.0\
		and (hf as Fob).team == team:
			f = hf
	if f == null:
		f = pic.attack_forming()
	if f == null:
		return {}

	var sum: = Vector3.ZERO
	var n: = 0
	for c in pic.contact_list():
		if (c.pos as Vector3).distance_to(f.global_position) < 130.0:
			sum += c.pos
			n += 1








	if n == 0 and taken == null:
		return {}
	var at: Vector3 = sum / float(n) if n > 0 else taken.global_position
	var squads: Array = []
	var res = _reserve.get(_k(team))
	if res != null and is_instance_valid(res) and not res.alive().is_empty():
		squads.append(res)
	var best = null



	var best_d: = 220.0 if taken == null else INF
	for sq in avail:
		if sq == res:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(at)
		if d < best_d:
			best_d = d
			best = sq
	if best != null:
		squads.append(best)
	if squads.is_empty():
		return {}







	if taken == null and not _counter_odds_ok(team, squads, at):
		return {}
	var axis: = at - f.global_position
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	return {"kind": Kind.COUNTER, "score": 3.0 * p.op_counter
		* cmd.opponent(team).prior("COUNTER", axis), "at": at, "fob": f, 
		"squads": squads, "axis": axis, 
		"note": "counter-attack: %s hit, %d sections at the attackers" % [
			"base" if n == 0 else "base", squads.size()]}






func _counter_odds_ok(team: int, squads: Array, at: Vector3) -> bool:
	if not counter_gate_on or cmd.brain == null:
		return true
	var now: = _now()
	for e in _counter_lost.get(team, []):
		if now - float(e. when ) < COUNTER_LOST_LIFE\
		and (e.at as Vector3).distance_to(at) < COUNTER_LOST_R:
			counters_held[team] = int(counters_held.get(team, 0)) + 1
			cmd.brain._stat(team, "counter_held")
			return false
	var mix: = RtsEstimator.mix_of(squads, [])
	var def: Dictionary = cmd.brain.defence(team, at, 70.0, 0.25)
	var r: = RtsEstimator.ratio(mix, def.mix, def.fort, def.unc)
	if r < RtsSettings.i().ai_counter_odds:
		counters_held[team] = int(counters_held.get(team, 0)) + 1
		cmd.brain._stat(team, "counter_held")
		return false
	return true


func _note_counter_lost(team: int, at: Vector3) -> void :
	if not counter_gate_on:
		return
	var l: Array = _counter_lost.get(team, [])
	l.append({"at": at, "when": _now()})
	while l.size() > 8:
		l.pop_front()
	_counter_lost[team] = l


func _recon_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_recon <= 0.0 or running(team, Kind.RECON):
		return {}
	if _now() - float(_recon_t.get(team, -9999.0)) < RECON_COOL:
		return {}
	var pic: = cmd._pic(team)
	var look: = Vector3.INF
	var why: = ""
	var blind: = pic.bases.is_empty()
	var stale: = pic.stale_bases()
	if not stale.is_empty():
		look = stale[0]
		why = "a base not seen for a while"
	elif blind:
		look = cmd._scout_point(team)
		why = "nothing of theirs seen yet"
	elif not pic.inferred.is_empty():
		look = pic.inferred[0].at
		why = "a shed inferred: " + String(pic.inferred[0].why)
	if look == Vector3.INF:
		return {}
	var hull: = _free_hull(team, Vehicle.Kind.TECHNICAL, Vehicle.Kind.JEEP)
	if hull == null:


		if cmd.air != null and cmd.air.idle_aircraft(team) != null:
			cmd.air.request_look(team, look)
			return {}


		if cmd.armour != null and cmd.armour.force != null:
			return {}
		var runner = _runner_from(team, avail, look)
		if runner == null:
			return {}
		return {"kind": Kind.RECON, "score": 1.2 * p.op_recon * (1.6 if blind else 1.0), 
			"at": look, "hull": null, "riders": [], "squads": [], "runner": runner, 
			"axis": Vector3.INF, "note": "a runner sent to look: " + why}
	var riders: = _riders_near(team, hull, avail, RIDERS)
	return {"kind": Kind.RECON, "score": 1.2 * p.op_recon * (1.6 if blind else 1.0), 
		"at": look, "hull": hull, "riders": riders, "squads": [], 
		"axis": Vector3.INF, "note": "recon in force: " + why}




func _runner_from(team: int, avail: Array, look: Vector3):
	var best = null
	var best_d: = INF
	for sq in avail:
		if sq.in_contact() or sq.alive().size() < RUNNER_FROM:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(look)
		if d < best_d:
			best_d = d
			best = sq
	if best == null:
		return null
	for m in best.alive():
		if m == best.leader:
			continue


		if m.has_order() and ( not m.get("build_ordered") or m.get("order_house") != null):
			continue
		var k: int = m.body.cls.kind
		if k != SoldierClass.Kind.RIFLEMAN and k != SoldierClass.Kind.LMG:
			continue
		return m
	return null


func _air_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_air_assault <= 0.0 or cmd.air == null or running(team, Kind.AIR_ASSAULT):
		return {}


	if cmd.armour != null and cmd.armour.force != null:
		return {}
	var pic: = cmd._pic(team)

	var heli: = cmd.air.idle_lifter(team)
	if heli == null:


		if not pic.sheds.is_empty() or not pic.bases.is_empty():
			cmd.air.recall(team)
		return {}

	var target: = Vector3.INF
	var ref = null
	var worth: = 0.0
	var what: = ""
	var order: = [Facility.Kind.HELIPAD, Facility.Kind.FACTORY, 
		Facility.Kind.RESEARCH, Facility.Kind.BARRACKS]
	for want in order:
		for id in pic.sheds:
			var m: Dictionary = pic.sheds[id]
			if int(m.kind) == want:
				target = m.at
				ref = instance_from_id(id)
				worth = 2.2
				what = Facility.KIND_NAME[want].to_lower()
				break
		if target != Vector3.INF:
			break
	if target == Vector3.INF:
		var cut: = pic.believed_articulation()
		for id in pic.bases:
			var m2: Dictionary = pic.bases[id]
			var w: = 1.9 if cut.has(id) else 1.6
			if w > worth:
				worth = w
				target = m2.at
				ref = instance_from_id(id)
				what = "their base"
	if target == Vector3.INF:
		for h in pic.hull_list(true):
			target = h.at
			ref = h.get("v")
			worth = 1.7
			what = "their battery"
			break
	if target == Vector3.INF:
		return {}

	var sum: = Vector3.ZERO
	var n: = 0
	for c in pic.contact_list():
		if (c.pos as Vector3).distance_to(target) < 80.0:
			sum += c.pos
			n += 1
	var away: = Vector3.INF
	if n > 0:
		away = target - sum / float(n)
	else:
		away = target - cmd._gate_of(team)
	away.y = 0.0
	if away.length_squared() < 1.0:
		return {}
	away = away.normalized()
	var drop: = target + away * DROP_PAST
	var half: float = game.arena.half - 10.0
	drop.x = clampf(drop.x, - half, half)
	drop.z = clampf(drop.z, - half, half)
	if game.map != null and game.map.covers(drop):
		drop = game.map.nearest_free_vehicle(drop)
	if pic.threat_at(drop, DROP_CLEAR) > DROP_THREAT:
		return {}

	var best = null
	var best_d: = INF
	for sq in avail:
		if sq.in_contact() or sq.alive().size() < AIR_MIN_MEN:
			continue
		if cmd.air.lifting(sq):
			continue
		var d: float = (sq.centre() as Vector3).distance_to(heli.global_position)
		if d < best_d:
			best_d = d
			best = sq
	if best == null:
		return {}
	var axis: = target - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var score: float = worth * p.op_air_assault * cmd.opponent(team).prior("AIR_ASSAULT", axis)
	if int(pic.composition().get(SoldierClass.Kind.ROCKET, 0)) >= 2:
		score *= 0.55

	var last: Dictionary = cmd._last_attack.get(team, {})
	if not last.is_empty() and _now() - float(last.get("seen", -999.0)) < 20.0\
	and (last.get("at", Vector3.INF) as Vector3).distance_to(target) < 60.0:
		score += 0.6
	return {"kind": Kind.AIR_ASSAULT, "score": score, "at": target, "drop": drop, 
		"ref": ref, "heli": heli, "squads": [best], "axis": axis, 
		"note": "air assault on %s, drop %.0f m behind it" % [what, DROP_PAST]}


func _raid_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_road_raid <= 0.0 or running(team, Kind.ROAD_RAID) or cmd.ground == null:
		return {}
	var pic: = cmd._pic(team)
	if pic.bases.is_empty():
		return {}
	var hull: = _free_hull(team, Vehicle.Kind.TECHNICAL)
	if hull == null:
		hull = _free_ifv(team)


	var lent: = false
	if hull == null and cmd.war != null and cmd.war.force != null:
		hull = cmd.war.force.lendable_hull(team)
		lent = hull != null
	if hull == null:
		return {}
	var foe: = cmd._enemy_of(team)
	var gate: = cmd._gate_of(foe)
	var b: = Vector3.INF
	var best_d: = INF
	for id in pic.bases:
		var d: float = (pic.bases[id].at as Vector3).distance_to(gate)
		if d < best_d:
			best_d = d
			b = pic.bases[id].at
	if b == Vector3.INF or best_d < 50.0:
		return {}
	var amb: = cmd.ground.road_ambush(gate, b)
	if amb.is_empty():
		return {}
	var riders: = _riders_near(team, hull, avail, RIDERS)
	var axis: = (amb.watch as Vector3) - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var score: float = 1.4 * p.op_road_raid * cmd.opponent(team).prior("ROAD_RAID", axis)

	score *= RTS_BEHIND.raid_k(cmd, team)
	if cmd.opponent(team).has("TURTLE"):
		score += 0.4
	return {"kind": Kind.ROAD_RAID, "score": score, "at": amb.watch, "post": amb.post, 
		"hull": hull, "riders": riders, "squads": [], "axis": axis, "lent": lent, 
		"note": "road raid: a technical off their road home"}






func _raider_at(team: int) -> Dictionary:
	var pic: = cmd._pic(team)
	var now: = _now()
	var paths: Array = []
	var bases: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0:
			bases.append(f.global_position)
			if f.built:
				var hp: = net.haul_path(f)
				if hp.size() >= 2:
					paths.append(hp)
	var best: = {}
	for h in pic.hull_list():
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead\
		or (v as Vehicle).is_soft_skin() or bool(h.get("heli", false)):
			continue
		var at: Vector3 = h.at
		var near: = false
		for b: Vector3 in bases:
			if b.distance_to(at) < HUNT_BASE_R:
				near = true
				break
		if not near:
			for hp in paths:
				if RtsCommander._near_path(at, hp, HUNT_ROAD_R):
					near = true
					break
		if near and (best.is_empty() or float(h. when ) > float(best. when )):
			best = {"at": at, "prey": v, "when": float(h. when )}
	if not best.is_empty():
		return best
	var r: = cmd.opponent(team).raider(90.0)
	if r.is_empty():
		return {}
	var prey = r.get("v")
	if prey != null and ( not is_instance_valid(prey) or (prey is Vehicle and (prey as Vehicle).dead)):
		prey = null
	return {"at": r.at, "prey": prey, "when": float(r. when )}




func _free_armour(team: int) -> Vehicle:
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.tracks_dead or v.team != team or v.player:
			continue
		if v.is_soft_skin() or v.heli != null or v.is_battery():
			continue
		if Vehicle.ROLE[v.kind] != Vehicle.Kind.TANK and not v.is_ifv() and not v.is_apc():
			continue
		if holds_hull(v) or v.pit != null or _grouped(v):
			continue
		if v.bay != null and v.bay.aboard() > 0:
			continue
		return v
	return null






func _hunt_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if not RtsCommander.answer_on or running(team, Kind.HUNT):
		return {}
	var r: = _raider_at(team)
	if r.is_empty():
		return {}

	var last: = float(_hunt_t.get(team, -9999.0))
	if _now() - last < HUNT_COOL and float(r. when ) <= last:
		return {}
	var at: Vector3 = r.at
	var scored: Array = []
	for sq in avail:
		if not is_instance_valid(sq) or sq.alive().is_empty() or sq.in_contact():
			continue
		var rockets: = 0
		for m in sq.alive():
			if m.body != null and m.body.cls != null\
			and m.body.cls.kind == SoldierClass.Kind.ROCKET:
				rockets += 1
		var d: float = (sq.centre() as Vector3).distance_to(at)
		if d > 420.0:
			continue
		scored.append([float(rockets) * 2.0 - d / 120.0, sq, rockets])
	scored.sort_custom( func(a, b) -> bool: return float(a[0]) > float(b[0]))
	var squads: Array = []
	var rk: = 0
	for e in scored:
		if squads.size() >= HUNT_SECTIONS:
			break

		if squads.size() == 1 and rk > 0:
			break
		squads.append(e[1])
		rk += int(e[2])
	var hull: = _free_armour(team)
	if squads.is_empty() and hull == null:
		return {}




	var prey = r.get("prey")
	var armoured: bool = prey != null and is_instance_valid(prey) and prey is Vehicle
	if armoured and rk == 0 and hull == null:
		return {}
	var axis: = at - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	return {"kind": Kind.HUNT, "score": 3.0, "at": at, "squads": squads, "hull": hull, 
		"prey": r.get("prey"), "axis": axis, 
		"note": "hunt: a raider on our road at (%d,%d) -- %d sections, %d rockets%s" % [
			roundi(at.x), roundi(at.z), squads.size(), rk, ", a hull" if hull != null else ""]}





func _advance_hunt(team: int, op: Dictionary, now: float) -> bool:
	var live: Array = []
	for sq in op.squads:
		if is_instance_valid(sq) and not sq.alive().is_empty():
			live.append(sq)
	var hull = op.get("hull")
	if hull != null and ( not is_instance_valid(hull) or (hull as Vehicle).dead
			or (hull as Vehicle).tracks_dead):
		hull = null
		op.hull = null
	var prey = op.get("prey")
	if prey != null and ( not is_instance_valid(prey) or (prey is Vehicle and (prey as Vehicle).dead)):
		op.result = 1
		_hunt_t[team] = now
		return true
	if live.is_empty() and hull == null:
		op.result = -1
		_hunt_t[team] = now
		return true
	var r: = _raider_at(team)
	if not r.is_empty() and float(r. when ) > float(op.get("seen_t", op.started)) - 1.0:
		op.at = r.at
		op.seen_t = maxf(float(r. when ), float(op.get("seen_t", op.started)))
		if r.get("prey") != null:
			op.prey = r.prey
	if now - float(op.started) > HUNT_LIFE\
	or now - float(op.get("seen_t", op.started)) > HUNT_LOST:
		op.result = 0
		_hunt_t[team] = now
		return true
	for sq in live:
		_order(sq, Squad.Cmd.ASSAULT, op.at, RtsCommander.Task.HUNT)
	if hull != null:
		cmd.armour.note_order(hull)
		if (hull as Vehicle).global_position.distance_to(op.at) > 20.0:
			(hull as Vehicle).order_to(op.at)
	return false


func _escort_candidate(team: int, p: CommanderPersonality, _avail: Array) -> Dictionary:
	if p.op_escort <= 0.0 or running(team, Kind.ESCORT):
		return {}



	var guard: = RtsOpponent.guard_on()
	var hurt: bool = guard and not cmd.opponent(team).losses_since(GUARD_LOSS).is_empty()
	if not cmd.opponent(team).has("RAIDER") and not hurt:
		return {}
	var lorry: = _nearest_lorry(team, cmd._gate_of(team))
	if lorry == null:
		return {}



	if guard and _armour_on_roads(team):
		var tank: = _free_armour(team)
		if tank == null or Vehicle.ROLE[tank.kind] != Vehicle.Kind.TANK:
			return {}
		return {"kind": Kind.ESCORT, "score": 1.0 * p.op_escort, "at": lorry.global_position, 
			"hull": tank, "riders": [], "squads": [], "axis": Vector3.INF, "lent": false, 
			"note": "escort: a tank with our lorries, their armour is on the road"}
	var hull: = _free_hull(team, Vehicle.Kind.TECHNICAL)
	if hull == null:
		hull = _free_ifv(team)



	var lent: = false
	if hull == null and guard:
		hull = _free_armour(team)
	if hull == null and guard and cmd.war != null and cmd.war.force != null:
		hull = cmd.war.force.lendable_hull(team)
		lent = hull != null
	if hull == null:
		return {}
	return {"kind": Kind.ESCORT, "score": 1.0 * p.op_escort, "at": lorry.global_position, 
		"hull": hull, "riders": [], "squads": [], "axis": Vector3.INF, "lent": lent, 
		"note": "escort: our lorries are dying on the road"}






func _armour_on_roads(team: int) -> bool:
	for s in _road_hot_spots(team, GUARD_ARMOUR_R):
		if bool(s.get("armour", false)):
			return true
	return false







func _road_hot_spots(team: int, armour_r: float) -> Array:
	var paths: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			var hp: = net.haul_path(f)
			if hp.size() >= 2:
				paths.append(hp)
	if paths.is_empty():
		return []
	var opp: RtsOpponent = cmd.opponent(team)
	var their_gate: = cmd._gate_of(cmd._enemy_of(team))
	var out: Array = []
	for e in opp.losses_since(GUARD_LOSS):
		var at: Vector3 = e.at
		var best_path: = PackedVector3Array()
		var best_d: = INF
		for hp: PackedVector3Array in paths:
			var d: = RtsIntel._path_dist(at, hp)
			if d < best_d:
				best_d = d
				best_path = hp
		if best_d > GUARD_LOSS_R:
			continue
		var toward: = their_gate
		var hull: = false



		if e.has("hull"):
			hull = bool(e.hull)
			if (e.get("toward", Vector3.INF) as Vector3) != Vector3.INF:
				toward = e.toward
		else:
			for r in opp.raiders:
				if absf(float(r. when ) - float(e. when )) < 1.0:
					toward = r.at
					hull = bool(r.get("hull", false))
					break
		out.append({"at": at, "path": best_path, "toward": toward, "when": float(e. when ), 
			"armour": hull, "why": "a lorry lost at (%d,%d)" % [roundi(at.x), roundi(at.z)]})
	if cmd.brain != null:
		var R: = RtsEstimator.Role
		for hp: PackedVector3Array in paths:
			var near: = cmd.brain.intel.hulls_near(team, hp, armour_r, GUARD_CONF, 
				[R.TANK, R.IFV, R.ARTY])
			if int(near.n) <= 0:
				continue
			var dup: = false
			for s in out:
				if (s.at as Vector3).distance_to(near.at) < 1.0:
					dup = true
					break
			if not dup:
				out.append({"at": near.at, "path": hp, "toward": near.at, "when": _now(), 
					"armour": true, 
					"why": "their armour near our road at (%d,%d)" % [roundi(near.at.x), 
						roundi(near.at.z)]})




	if out.is_empty() and cmd.book != null and their_gate != Vector3.INF\
	and cmd.book.lesson_due(team, "roads", RtsCommander.RTS_BOOK.ROADS_LEAD):
		var best_at: = Vector3.INF
		var best_hp: = PackedVector3Array()
		var best_gd: = INF
		for hp: PackedVector3Array in paths:

			for i in range(1, hp.size() - 1):
				var gd: float = hp[i].distance_to(their_gate)
				if gd < best_gd:
					best_gd = gd
					best_at = hp[i]
					best_hp = hp
		if best_at != Vector3.INF:
			out.append({"at": best_at, "path": best_hp, "toward": their_gate, "when": _now(), 
				"armour": true, "why": "raiders expected on our road by now (the book)"})
	return out




func _guard_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	var want: int = RtsSettings.i().ai_road_guard
	if want <= 0 or cmd.ground == null:
		return {}
	var have: Array = []
	for op in _ops.get(_k(team), []):
		if int(op.kind) == Kind.ROAD_GUARD:
			have.append(op)
	if have.size() >= want:
		return {}


	for spot in _road_hot_spots(team, GUARD_ARMOUR_R):
		var taken: = false
		for op in have:
			if (op.watch as Vector3).distance_to(spot.at) < GUARD_MOVE:
				taken = true
				break
		if taken:
			continue







		var sq = _guard_section(team, avail, spot.at, bool(spot.get("armour", false)))


		if sq == null and haul_guard_on and bool(spot.get("armour", false))\
		and cmd.war != null and cmd.war.force != null:
			sq = cmd.war.force.lend_rocket_section(team)
		if sq == null:
			continue
		var site: = cmd.ground.road_guard_post(spot.path, spot.at, spot.toward, team)
		if site.is_empty():
			continue
		return _guard_op(team, spot, sq, site)
	return {}


func _guard_op(team: int, spot: Dictionary, sq, site: Dictionary) -> Dictionary:
	var axis: Vector3 = (site.post as Vector3) - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	return {"kind": Kind.ROAD_GUARD, "score": 2.0, "at": site.post, "watch": site.watch, 
		"squads": [sq], "axis": axis, "why": spot.why, "armour": bool(spot.get("armour", false)), 
		"note": "road guard: a section on DEFEND over our road -- %s" % String(spot.why)}




func _guard_section(team: int, avail: Array, at: Vector3, need_rockets: = false):
	var best = null
	var best_sc: = - INF
	for sq in avail:
		if not is_instance_valid(sq) or sq.in_contact() or sq.centre_below():
			continue
		var men: Array = sq.alive()
		if men.size() < GUARD_MEN:
			continue
		var task: = int((cmd._plan.get(sq.get_instance_id(), {}) as Dictionary).get("task", -1))
		if task == RtsCommander.Task.DIG or task == RtsCommander.Task.SCOUT:
			continue
		var rockets: = _rockets(sq)
		if need_rockets and rockets == 0:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(at)
		if d > 420.0:
			continue
		var sc: = float(rockets) * 2.0 - d / 120.0
		if sc > best_sc:
			best_sc = sc
			best = sq
	return best



func _rockets(sq) -> int:
	var n: = 0
	for m in sq.alive():
		if m.body != null and m.body.cls != null and m.body.cls.kind == SoldierClass.Kind.ROCKET:
			n += 1
	return n






func _advance_guard(team: int, op: Dictionary, now: float) -> bool:
	var men: = _op_men(op)
	if men.is_empty():
		op.result = -1
		return true
	if men.size() < int(ceil(float(op.peak) * GUARD_BREAK)):
		return _guard_end(team, op, men, -1, "the road guard is broken: %d men left" % men.size())


	for sq in op.squads:
		if is_instance_valid(sq) and _wd.has(sq.get_instance_id()):
			return _guard_end(team, op, men, -1, "the road guard breaks contact")
	var dt: = clampf(now - float(op.get("tick_t", now)), 0.0, 30.0)
	op.tick_t = now
	if int(op.phase) == Phase.WAIT and int(op.get("posted_n", 0)) > 0:
		op.posted_s = float(op.posted_s) + dt
		guard_secs[team] = float(guard_secs.get(team, 0.0)) + dt
	var rpg: = 0
	for sq in op.squads:
		if is_instance_valid(sq):
			rpg += _rockets(sq)
	var elsewhere: = {}
	for s in _road_hot_spots(team, GUARD_KEEP_R):
		var d: float = (s.at as Vector3).distance_to(op.watch)
		if d <= GUARD_KEEP_R:
			op.hot_t = now
		elif elsewhere.is_empty() and d > GUARD_MOVE\
		and not (bool(s.get("armour", false)) and rpg == 0):
			var other: = false
			for o in _ops.get(_k(team), []):
				if o != op and int(o.kind) == Kind.ROAD_GUARD\
				and (o.watch as Vector3).distance_to(s.at) < GUARD_MOVE:
					other = true
					break
			if not other:
				elsewhere = s
	if now - float(op.hot_t) > GUARD_HOLD and now - float(op.started) > GUARD_MIN:
		if not elsewhere.is_empty() and cmd.ground != null:
			var site: = cmd.ground.road_guard_post(elsewhere.path, elsewhere.at, 
				elsewhere.toward, team)
			if not site.is_empty():
				_guard_unpost(men)
				op.at = site.post
				op.watch = site.watch
				op.hot_t = now
				op.started = now
				op.phase = Phase.GO
				op.since = now
				op.why = elsewhere.why
				for sq in op.squads:
					if is_instance_valid(sq):
						_order(sq, Squad.Cmd.MOVE, op.at, RtsCommander.Task.GARRISON)
				cmd._last_note[team] = "road guard: moved on -- %s" % String(elsewhere.why)
				return false
		return _guard_end(team, op, men, 1, "the road guard comes in: the road is quiet")
	var posted: = _guard_post(op, men)
	op.posted_n = posted
	if int(op.phase) == Phase.GO:
		if posted >= maxi(int(ceil(float(men.size()) * LIE_LAID)), 1)\
		or now - float(op.since) > LEG_TIMEOUT:
			op.phase = Phase.WAIT
			op.since = now
			for sq in op.squads:
				if is_instance_valid(sq):
					sq.cmd = Squad.Cmd.HOLD
					sq.cmd_at = op.at
					sq.objective = op.at
			cmd._last_note[team] = "road guard: %d men on DEFEND over our road" % posted
	return false





func _guard_post(op: Dictionary, men: Array) -> int:
	var at: Vector3 = op.at
	var posted: = 0
	var sent: = 0
	var slots: Array = []
	if game.cover != null:
		for c: CoverPoint in game.cover.near(at, SoldierBrain.DEFEND_RADIUS + 4.0, 
				int(op.team)):

			if c.carrier == null and c.is_valid() and not TunnelNet.under_deck(c.position)\
			and _flat(c.position, at) <= SoldierBrain.DEFEND_RADIUS + 4.0:
				slots.append(c)
		slots.sort_custom( func(x, y) -> bool:
			return at.distance_squared_to(x.position) < at.distance_squared_to(y.position))
	var i: = 0
	for m in men:



		if m.defending() and _flat(m.order_at, at) < SoldierBrain.DEFEND_RADIUS + 6.0:
			posted += 1
			continue
		if sent >= GUARD_POSTS_PER_PASS or m.suspended or m.body.downed\
		or m.build_ordered or m.get("gun_run") != null:
			continue
		if _flat(m.body.global_position, at) > RtsCommander.LINE_NEAR:
			continue
		var slot: CoverPoint = null
		while i < slots.size() and slot == null:
			var c: CoverPoint = slots[i]
			i += 1
			if c.reserved_by == null or not is_instance_valid(c.reserved_by)\
			or c.reserved_by == m.body:
				slot = c
		if slot != null:
			m.take_order(slot.position, slot, SoldierBrain.DEFEND_RADIUS)
		else:
			var a: = TAU * float(posted + sent) / 6.0
			var spot: = at + Vector3(cos(a), 0.0, sin(a)) * 3.0
			if game.map != null and game.map.covers(spot) and game.map.is_solid_world(spot):
				spot = at
			m.take_order(spot, null, SoldierBrain.DEFEND_RADIUS)


		if haul_guard_on and bool(op.get("armour", false)):
			m.set_stance(cmd.post_stance(int(op.team), at, m))
		else:
			m.set_stance(SoldierBrain.Stance.DEFEND)
		sent += 1
		posted += 1
	return posted


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()




func _guard_unpost(men: Array) -> void :
	for m in men:
		if SoldierBrain.posts(m.stance):
			m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
		if m.has_order() and not m.build_ordered:
			m.clear_order()


func _guard_end(team: int, op: Dictionary, men: Array, result: int, note: String) -> bool:
	op.result = result
	_guard_unpost(men)
	cmd._last_note[team] = "%s (%ds on its post)" % [note, roundi(float(op.get("posted_s", 0.0)))]
	return true








func _rescue_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if not rescue_raid_on or not PrisonerPens.enabled or p.op_counter <= 0.0\
	or running(team, Kind.RESCUE):
		return {}
	var sur = game.get("surrender")
	if sur == null or sur.pens == null:
		return {}
	var best: PrisonerPens.Pen = null
	var best_w: = 0
	var best_officer: = false
	var best_held: Array = []
	for pp in sur.pens.pens:
		var pen: PrisonerPens.Pen = pp
		if pen.team == team or pen.members.is_empty()\
		or sur._clock - float(pen.seen_t.get(team, - INF)) > RESCUE_SEEN:
			continue
		var w: = 0
		var officer: = false
		var held: Array = []
		for c in _ours_in(pen, team):
			var mw: = PrisonerPens.worth_of((c as Surrender.Captive).man.record)
			w += mw
			officer = officer or mw >= PrisonerPens.OFFICER_WORTH
			held.append((c as Surrender.Captive).man.get_instance_id())
		if held.is_empty() or (w < RESCUE_WORTH and not officer) or w <= best_w:
			continue
		best = pen
		best_w = w
		best_officer = officer
		best_held = held
	if best == null:
		return {}
	var squads: = _rescue_party(team, avail, best.at)
	if squads.is_empty():
		return {}
	var axis: = best.at - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var score: float = (1.0 + 0.25 * float(best_w)) * p.op_counter\
	* cmd.opponent(team).prior("RESCUE", axis)
	return {"kind": Kind.RESCUE, "score": score, "at": best.at, "pen": best.id, 
		"held0": best_held, "squads": squads, "axis": axis, 
		"note": "rescue: their pen holds %d of ours%s, %d section%s to cut them loose" % [
			best_held.size(), ", an officer among them" if best_officer else "", 
			squads.size(), "" if squads.size() == 1 else "s"]}





func _rescue_party(team: int, avail: Array, at: Vector3) -> Array:
	var near: Array = []
	for sq in avail:
		if (sq.alive() as Array).size() < RESCUE_MIN_MEN:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(at)
		if d <= RESCUE_REACH:
			near.append([d, sq])
	if near.is_empty():
		return []
	near.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	var one: Array = [near[0][1]]
	if _rescue_odds_ok(team, one, at, near.size() == 1):
		return one
	if near.size() < 2:
		return []
	var two: Array = [near[0][1], near[1][1]]
	return two if _rescue_odds_ok(team, two, at, true) else []






func _rescue_odds_ok(team: int, squads: Array, at: Vector3, count: bool) -> bool:
	if cmd.brain == null:
		return true
	var now: = _now()
	for e in _counter_lost.get(team, []):
		if now - float(e. when ) < COUNTER_LOST_LIFE\
		and (e.at as Vector3).distance_to(at) < COUNTER_LOST_R:
			if count:
				cmd.brain._stat(team, "rescue_held")
			return false
	var mix: = RtsEstimator.mix_of(squads, [])
	var def: Dictionary = cmd.brain.defence(team, at, 70.0, 0.25)
	if RtsEstimator.ratio(mix, def.mix, def.fort, def.unc) < RtsSettings.i().ai_rescue_odds:
		if count:
			cmd.brain._stat(team, "rescue_held")
		return false
	return true







func _advance_rescue(team: int, op: Dictionary, now: float) -> bool:
	var sur = game.get("surrender")
	var pen: = _pen_by_id(sur, int(op.get("pen", -1)))
	var live: Array = []
	var live_men: = 0
	for sq in op.squads:
		if is_instance_valid(sq) and not sq.alive().is_empty():
			live.append(sq)
			live_men += (sq.alive() as Array).size()
	var freed: = _rescue_freed(op)
	var bled: bool = int(op.get("men0", 0)) > 0 and float(live_men) < 0.6 * float(op.men0)
	var ours: = _ours_in(pen, team)
	var over: = live.is_empty() or bled or ours.is_empty() or now - float(op.since) > RESCUE_LIFE
	if over:
		op.result = 1 if freed > 0 else (-1 if live.is_empty() or bled else 0)
		if int(op.result) < 0:
			_note_counter_lost(team, op.at)
		rescued_men += freed
		print("[ops] %s rescue over: %d of %d cut loose, %s" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], 
			freed, (op.held0 as Array).size(), "broken" if live.is_empty() or bled
			else ("the pen empty" if ours.is_empty() else "out of time")])
		return true
	for sq in live:
		if sq.cmd != Squad.Cmd.ASSAULT or (sq.cmd_at as Vector3).distance_to(pen.at) > 1.0:
			_order(sq, Squad.Cmd.ASSAULT, pen.at, RtsCommander.Task.COUNTER)
	if sur._danger_near(team, pen.at, PrisonerPens.RAID_R) == Vector3.INF:
		_send_cutters(sur, live, ours, pen.at)
	return false





func _send_cutters(sur, live: Array, ours: Array, at: Vector3) -> void :
	var men: Array = []
	for sq in live:
		for b in sq.alive():
			var o: Soldier = b.body
			if o != null and o.global_position.distance_to(at) <= RESCUE_NEAR and sur._can_free(o):
				men.append(o)
	for c in ours:
		if men.is_empty():
			return
		var cap: Surrender.Captive = c

		if cap.freer != null or cap.freeing\
		or sur._clock - cap.unreachable_t < Surrender.UNREACHABLE_FOR:
			continue
		var best = null
		var best_d: = INF
		for o: Soldier in men:
			var d: float = o.global_position.distance_to(cap.man.global_position)
			if d < best_d:
				best_d = d
				best = o
		if best != null and sur.send_freer(cap.man, (best as Soldier).brain):
			men.erase(best)



func _pen_by_id(sur, id: int) -> PrisonerPens.Pen:
	if sur == null or sur.pens == null:
		return null
	for p in sur.pens.pens:
		if (p as PrisonerPens.Pen).id == id:
			return p
	return null



func _ours_in(pen: PrisonerPens.Pen, team: int) -> Array:
	var out: Array = []
	if pen == null:
		return out
	for c in pen.members:
		var cap: Surrender.Captive = c
		var m: Soldier = cap.man
		if not cap.done and m != null and is_instance_valid(m) and not m.dead and m.team == team:
			out.append(cap)
	return out




func _rescue_freed(op: Dictionary) -> int:
	var n: = 0
	for id in op.get("held0", []):
		var m = instance_from_id(int(id))
		if m != null and is_instance_valid(m) and m is Soldier and not m.dead\
		and not m.surrendered and not m.has_meta(&"pow_rear") and m.is_inside_tree():
			n += 1
	return n


func _launch(team: int, _p: CommanderPersonality, c: Dictionary) -> Dictionary:
	var now: = _now()
	var op: = {"kind": c.kind, "phase": Phase.MOUNT, "since": now, "started": now, 
		"team": team, "at": c.at, "axis": c.get("axis", Vector3.INF), 
		"squads": c.get("squads", []), "hull": c.get("hull"), "heli": c.get("heli"), 
		"riders": c.get("riders", []), "note": c.get("note", ""), "result": 0, 
		"ref": c.get("ref"), "post": c.get("post", Vector3.INF), 
		"drop": c.get("drop", Vector3.INF), "fob": c.get("fob"), 
		"town": int(c.get("town", -1)), "point": int(c.get("point", -1)), 
		"seen_before": cmd._pic(team).bases.size() + cmd._pic(team).sheds.size()}
	match int(c.kind):
		Kind.COUNTER:
			op.phase = Phase.CONVERGE
			var m0: = 0
			for sq in op.squads:
				_order(sq, Squad.Cmd.ASSAULT, op.at, RtsCommander.Task.COUNTER)
				m0 += (sq.alive() as Array).size()
			op["men0"] = m0
			if _reserve.get(_k(team)) in op.squads:
				_reserve.erase(_k(team))
			if cmd.air != null:
				cmd.air.request_run(team, op.at)
		Kind.RECON, Kind.ROAD_RAID:
			op.runner = c.get("runner")
			if op.hull == null and op.runner != null:
				op.phase = Phase.GO
				op.legs = 0
				_runner_leg(op)
			else:
				op.phase = Phase.MOUNT
				_mount(team, op)
		Kind.AIR_ASSAULT:
			op.phase = Phase.COLLECT
			var sq = op.squads[0]





			_order(sq, Squad.Cmd.MOVE, _pickup_spot(op.heli, sq), RtsCommander.Task.AIR)
			if not cmd.air.start_lift(team, op.heli, sq, op.at, op.drop):
				return {}
		Kind.ESCORT:
			op.phase = Phase.SHADOW
		Kind.RESCUE:
			op.phase = Phase.CONVERGE
			op.pen = int(c.get("pen", -1))
			op.held0 = c.get("held0", [])
			var m0: = 0
			for sq in op.squads:
				_order(sq, Squad.Cmd.ASSAULT, op.at, RtsCommander.Task.COUNTER)
				m0 += (sq.alive() as Array).size()
			op["men0"] = m0
			if _reserve.get(_k(team)) in op.squads:
				_reserve.erase(_k(team))
			rescues_up += 1
		Kind.ROAD_GUARD:


			op.phase = Phase.GO
			op.watch = c.get("watch", op.at)
			op.hot_t = now
			op.tick_t = now
			op.peak = 0
			op.posted_s = 0.0
			op.why = c.get("why", "")
			for sq in op.squads:
				op.peak += sq.alive().size()
				for m in sq.alive():
					if SoldierBrain.posts(m.stance):
						m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
					if m.has_order() and not m.build_ordered:
						m.clear_order()
				_order(sq, Squad.Cmd.MOVE, op.at, RtsCommander.Task.GARRISON)
			guards_posted[team] = int(guards_posted.get(team, 0)) + 1
		Kind.AMBUSH:



			op.phase = Phase.GO
			op.since = _sim()
			op.started = _sim()
			op.watch = c.get("watch", op.at)
			op.slots = c.get("slots", [])
			op.peak = 0
			op.quiet_t = _sim()
			for sq in op.squads:
				op.peak += sq.alive().size()
				for m in sq.alive():
					if not m.build_ordered:
						m.clear_order()
				_order(sq, Squad.Cmd.MOVE, op.at, RtsCommander.Task.AMBUSH)
			lie_laid += 1
		Kind.HUNT:
			op.phase = Phase.CONVERGE
			op.seen_t = now
			op.prey = c.get("prey")
			for sq in op.squads:
				for m in sq.alive():
					m.clear_order()
				_order(sq, Squad.Cmd.ASSAULT, op.at, RtsCommander.Task.HUNT)
			if op.hull != null and is_instance_valid(op.hull):
				cmd.armour.note_order(op.hull)
				(op.hull as Vehicle).order_to(op.at)
		Kind.TUNNEL_CLEAR, Kind.TUNNEL_AMBUSH, Kind.TUNNEL_RAID, Kind.TUNNEL_MOVE:
			op.job = c.get("job", {})





			op.phase = Phase.MUSTER
			op.since = _sim()
			op.started = _sim()
			op.hatch = c.get("hatch")
			op.exit = c.get("exit")
			op.rally = c.get("rally", Vector3.INF)
			op.peak = 0
			op.lookout = null
			op.sprung = false


			var far: = 0.0
			for sq in op.squads:
				op.peak += sq.alive().size()
				far = maxf(far, (sq.centre() as Vector3).distance_to(op.rally))




				for m in sq.alive():
					m.clear_order()
				_order(sq, Squad.Cmd.MOVE, op.rally, RtsCommander.Task.MUSTER)
			op.muster_by = _sim() + MUSTER_TIMEOUT + far / 1.2
			tunnel_parties += 1
	return op


func _order(sq, verb: int, at: Vector3, task: int) -> void :
	sq.cmd = verb
	sq.cmd_at = at
	sq.objective = at
	cmd._plan[sq.get_instance_id()] = {"task": task, "at": at, "since": _now()}




func _advance(team: int, _p: CommanderPersonality) -> void :
	var mine: Array = _ops.get(_k(team), [])
	var now: = _now()
	for op in mine.duplicate():
		var done: = false
		match int(op.kind):
			Kind.COUNTER:
				done = _advance_counter(team, op, now)
			Kind.RECON:
				if op.get("hull") == null:
					done = _advance_runner(team, op, now)
				else:
					done = _advance_hull_op(team, op, now, false)
			Kind.ROAD_RAID:
				done = _advance_hull_op(team, op, now, true)
			Kind.AIR_ASSAULT:
				done = _advance_air(team, op, now)
			Kind.ESCORT:
				done = _advance_escort(team, op, now)
			Kind.HUNT:
				done = _advance_hunt(team, op, now)
			Kind.ROAD_GUARD:
				done = _advance_guard(team, op, now)
			Kind.RESCUE:
				done = _advance_rescue(team, op, now)
			Kind.AMBUSH:
				done = _advance_lie_up(team, op, _sim())
			Kind.TUNNEL_CLEAR:
				done = _advance_clear(team, op, _sim())
			Kind.TUNNEL_AMBUSH, Kind.TUNNEL_RAID, Kind.TUNNEL_MOVE:
				done = _advance_tunnel_strike(team, op, _sim())
		if done:
			mine.erase(op)
			_finished += 1
			cmd.opponent(team).record(KIND_NAME[int(op.kind)], op.axis, int(op.result))



			if int(op.kind) == Kind.RECON and int(op.result) <= 0\
			and cmd._pic(team).bases.is_empty():
				cmd._scout_bearing[team] = int(cmd._scout_bearing.get(team, 0)) + 1
				_recon_t[team] = _now()
	_ops[_k(team)] = mine


func _advance_counter(team: int, op: Dictionary, now: float) -> bool:

	if int(op.get("town", -1)) >= 0:
		return _advance_town_counter(team, op, now)

	if int(op.get("point", -1)) >= 0:
		return _advance_point_counter(team, op, now)



	var f = op.get("fob")
	if f == null or not is_instance_valid(f):
		op.result = -1
		return true
	var pic: = cmd._pic(team)
	var live: Array = []
	for sq in op.squads:
		if is_instance_valid(sq) and not sq.alive().is_empty():
			live.append(sq)
	if live.is_empty() or f == null or not is_instance_valid(f):
		op.result = -1
		_note_counter_lost(team, op.at)
		return true
	var near: = 0
	for c in pic.contact_list():
		if (c.pos as Vector3).distance_to(f.global_position) < 130.0:
			near += 1




	var live_men: = 0
	for sq in live:
		live_men += (sq.alive() as Array).size()
	var bled: bool = counter_gate_on and int(op.get("men0", 0)) > 0\
	and float(live_men) < 0.6 * float(op.get("men0", 0))
	if now - float(op.since) > COUNTER_LIFE or (near == 0 and now - float(op.since) > 20.0)\
	or bled:
		op.result = -1 if bled else (1 if f.hp > 0.0 and near == 0 else 0)
		if bled:
			_note_counter_lost(team, op.at)
		return true
	if f.hp <= 0.0:
		op.result = -1
		return true
	for sq in live:
		_order(sq, Squad.Cmd.ASSAULT, op.at, RtsCommander.Task.COUNTER)
	return false



func _advance_hull_op(team: int, op: Dictionary, now: float, raid: bool) -> bool:
	var hull = op.get("hull")
	if hull == null or not is_instance_valid(hull):
		op.result = -1
		return true
	var v: Vehicle = hull
	if v.dead or v.tracks_dead:
		op.result = -1
		return true
	cmd.armour.note_order(v)
	var pic: = cmd._pic(team)
	var here: Vector3 = v.global_position
	var threats: = 0
	for c in pic.contact_list():
		if (c.pos as Vector3).distance_to(here) < HULL_FLEE_R:
			threats += 1
	var hurt: bool = v.hp < v.max_hp() * 0.5
	match int(op.phase):
		Phase.MOUNT:
			var aboard: int = v.bay.aboard() if v.bay != null else 0
			var want: int = (op.riders as Array).size()
			if aboard >= want or want == 0 or now - float(op.since) > MOUNT_TIMEOUT:
				if v.bay != null:
					v.bay.release_claims()
				op.phase = Phase.GO
				op.since = now
				v.order_to(op.post if raid else op.at)
			else:
				var centre: = Vector3.ZERO
				var n: = 0
				for m in op.riders:
					if is_instance_valid(m) and not m.body.dead and m.body.carrier == null:
						v.bay.order_aboard(m.body)
						centre += m.body.global_position
						n += 1
				if n > 0:
					v.order_to(centre / float(n))
		Phase.GO:
			var goal: Vector3 = op.post if raid else op.at
			if threats >= HULL_FLEE or hurt:
				_go_home(team, op, v, -1 if hurt else 0)
			elif Vector2(goal.x - here.x, goal.z - here.z).length() <= LOOK_NEAR:
				op.phase = Phase.WAIT if raid else Phase.LOOK
				op.since = now
				if not raid:
					v.stop()
			elif not v.has_orders() and now - float(op.since) > 6.0:
				v.order_to(goal)
			elif now - float(op.since) > 150.0:
				_go_home(team, op, v, 0)
		Phase.LOOK:
			if threats >= HULL_FLEE or hurt or now - float(op.since) > LOOK_DWELL:
				var seen_now: int = pic.bases.size() + pic.sheds.size()
				_go_home(team, op, v, 1 if seen_now > int(op.seen_before) else 0)
		Phase.WAIT:
			if threats >= HULL_FLEE or hurt:
				_go_home(team, op, v, -1 if hurt else 0)
			elif now - float(op.since) > RAID_WAIT:
				_go_home(team, op, v, 0)
			else:
				var lorry: = _known_lorry_near(team, here, RAID_LOS)
				if lorry != null and v.attack(lorry):
					op.phase = Phase.KILL
					op.since = now
					op.target = lorry
		Phase.KILL:
			var t = op.get("target")
			var dead: bool = t == null or not is_instance_valid(t) or (t as Vehicle).dead
			if dead:
				_go_home(team, op, v, 1)
			elif threats >= HULL_FLEE or hurt or now - float(op.since) > RAID_KILL:
				_go_home(team, op, v, -1 if hurt else 0)
		Phase.HOME:
			var home: Vector3 = op.get("home", cmd._gate_of(team))
			if Vector2(home.x - here.x, home.z - here.z).length() <= 22.0\
			or now - float(op.since) > 120.0:
				if v.bay != null and v.bay.aboard() > 0:
					v.bay.unload(here)
				return true
			elif not v.has_orders():
				v.order_to(home)
	return false




func _advance_runner(team: int, op: Dictionary, now: float) -> bool:
	var m = op.get("runner")
	if m == null or not is_instance_valid(m) or m.body == null\
	or not is_instance_valid(m.body) or m.body.dead or m.body.downed:
		op.result = -1
		return true
	var here: Vector3 = m.body.global_position
	var pic: = cmd._pic(team)
	match int(op.phase):
		Phase.GO:
			var d: float = here.distance_to(op.at)
			var seen_now: int = pic.bases.size() + pic.sheds.size()
			if seen_now > int(op.seen_before) or d <= LOOK_NEAR:
				op.phase = Phase.LOOK
				op.since = now
				m.clear_order()
			elif m.has_target() or m.in_danger():

				op.phase = Phase.HOME
				op.since = now
				op.result = 1 if seen_now > int(op.seen_before) else 0
				_runner_leg(op)
			elif now - float(op.since) > 240.0:
				op.phase = Phase.HOME
				op.since = now
				op.result = 0
				_runner_leg(op)
			else:
				_runner_leg(op)
		Phase.LOOK:
			if now - float(op.since) > LOOK_DWELL or m.has_target() or m.in_danger():
				var seen_now: int = pic.bases.size() + pic.sheds.size()
				op.result = 1 if seen_now > int(op.seen_before) else 0
				op.phase = Phase.HOME
				op.since = now
				_runner_leg(op)
		Phase.HOME:
			var home: Vector3 = _runner_home(team)
			if here.distance_to(home) <= 20.0 or now - float(op.since) > 240.0:
				m.clear_order()
				return true
			_runner_leg(op)
	return false




func _runner_leg(op: Dictionary) -> void :
	var m = op.get("runner")
	if m == null or not is_instance_valid(m) or m.body == null:
		return
	var here: Vector3 = m.body.global_position
	var goal: Vector3 = op.at if int(op.phase) != Phase.HOME else _runner_home(int(op.team))
	var to: = goal - here
	to.y = 0.0
	var step: Vector3 = goal if to.length() <= RUNNER_LEG else here + to.normalized() * RUNNER_LEG
	if game.map != null and game.map.covers(step) and game.map.is_solid_world(step):
		step = game.map.nearest_free_vehicle(step)
	m.take_order(Vector3(step.x, 0.0, step.z), null, 4.0)
	op.legs = int(op.get("legs", 0)) + 1


func _runner_home(team: int) -> Vector3:
	var f: = _rear_base(team)
	if f == null:
		return cmd._gate_of(team)


	return f.approach_point(cmd._gate_of(team)) if Fob.fix_on() else f.global_position


func _go_home(team: int, op: Dictionary, v: Vehicle, result: int) -> void :
	op.phase = Phase.HOME
	op.since = _now()
	op.result = result
	v.clear_attack()
	var f: = _rear_base(team)
	var home: Vector3 = cmd._gate_of(team)
	if f != null:


		home = f.approach_point(v.global_position, Fob.HULL_CLEAR) if Fob.fix_on()\
		else f.global_position
	op.home = home
	v.order_to(home)


func _advance_air(team: int, op: Dictionary, now: float) -> bool:
	var sq = op.squads[0]
	var h = op.get("heli")
	var heli: Vehicle = h if h != null and is_instance_valid(h) else null
	if sq == null or not is_instance_valid(sq) or sq.alive().is_empty():
		op.result = -1
		return true
	match int(op.phase):
		Phase.COLLECT:
			var stage: int = cmd.air.lift_stage(heli) if heli != null else -1
			if stage == RtsAir.Lift.DROP or stage == RtsAir.Lift.DONE:
				_order(sq, Squad.Cmd.ASSAULT, op.at, RtsCommander.Task.AIR)
				if stage == RtsAir.Lift.DONE:
					op.phase = Phase.ASSAULT
					op.since = now
			elif stage == RtsAir.Lift.ABORTED or stage < 0:

				var any_aboard: bool = heli != null and is_instance_valid(heli)\
				and heli.bay != null and heli.bay.aboard() > 0
				if any_aboard:
					return false
				op.result = 0
				for m in sq.alive():
					m.clear_order()
				return true
			else:

				var spot: = _pickup_spot(heli, sq)
				sq.cmd = Squad.Cmd.MOVE
				sq.cmd_at = spot
				sq.objective = spot
			if now - float(op.started) > RtsAir.LIFT_TIMEOUT + 20.0:
				op.result = 0
				return true
		Phase.ASSAULT:
			_order(sq, Squad.Cmd.ASSAULT, op.at, RtsCommander.Task.AIR)
			var ref = op.get("ref")
			var killed: bool = ref != null and ( not is_instance_valid(ref)\
			or (ref.get("hp") != null and float(ref.get("hp")) <= 0.0)\
			or (ref.get("dead") != null and bool(ref.get("dead"))))
			if killed:
				op.result = 1
				return true
			if now - float(op.since) > AIR_ASSAULT_HOLD:
				op.result = 0
				return true
	return false




func _pickup_spot(heli, sq) -> Vector3:
	if heli != null and is_instance_valid(heli) and heli.heli != null:
		var spot: Vector3 = heli.heli.pickup_spot()
		return Vector3(spot.x, 0.0, spot.z)
	return sq.centre()


func _advance_escort(team: int, op: Dictionary, now: float) -> bool:
	var hull = op.get("hull")
	if hull == null or not is_instance_valid(hull):
		op.result = -1
		return true
	var v: Vehicle = hull
	if v.dead or v.tracks_dead:
		op.result = -1
		return true
	cmd.armour.note_order(v)
	if now - float(op.started) > ESCORT_LIFE:
		op.result = 0
		return true
	var lorry: = _nearest_lorry(team, v.global_position)
	if lorry == null:
		op.result = 0
		return true
	var d: float = v.global_position.distance_to(lorry.global_position)
	if d > 14.0:
		v.order_to(lorry.global_position)
	return false







func _clear_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_tunnel_clear <= 0.0 or running(team, Kind.TUNNEL_CLEAR):
		return {}
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn) or not TunnelNet.enabled:
		return {}
	var pic: = cmd._pic(team)
	var centre: = cmd._team_centre(team)
	var now: = _sim()
	var target: Dictionary = {}
	for h in pic.hatch_list(centre):
		var e = h.get("e")
		if e == null or not is_instance_valid(e) or not e.built:
			continue
		if now - float(_cleared.get(e.get_instance_id(), -9999.0)) < CLEAR_AGAIN:
			continue


		if pic.threat_at(e.surface_point(), 24.0) > 1.5:
			continue
		target = h
		break
	if target.is_empty():
		return {}
	var e = target.e
	var head: Vector3 = e.surface_point()


	var pool: Array = []
	for sq in avail:
		if sq.in_contact() or sq.centre_below():
			continue
		var d: float = (sq.centre() as Vector3).distance_to(head)
		if d > CLEAR_REACH:
			continue
		pool.append([d, sq])
	if pool.is_empty():
		return {}
	pool.sort_custom( func(a, b): return a[0] < b[0])
	var squads: Array = []
	var men: = 0
	for pr in pool:
		var sq = pr[1]
		if sq.alive().size() >= CLEAR_MEN:
			squads = [sq]
			men = sq.alive().size()
			break
		squads.append(sq)
		men += sq.alive().size()
		if men >= CLEAR_MEN or squads.size() >= 2:
			break
	if men < CLEAR_MEN and squads.size() < 2:
		return {}
	if men < 4:
		return {}

	var back: Vector3 = cmd._gate_of(team) - head
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 1.0 else Vector3.BACK
	var rally: Vector3 = head + back * CLEAR_STANDOFF
	if game.map != null and game.map.covers(rally):
		rally = game.map.nearest_free_vehicle(rally)
	var axis: Vector3 = head - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var score: float = 1.5 * p.op_tunnel_clear * cmd.opponent(team).prior("TUNNEL_CLEAR", axis)

	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built\
		and f.global_position.distance_to(head) < 120.0:
			score += 0.6
			break
	if pic.walked.is_empty():
		score += 0.3
	return {"kind": Kind.TUNNEL_CLEAR, "score": score, "at": head, "hatch": e, 
		"rally": rally, "squads": squads, "axis": axis, 
		"note": "tunnel clearing party: %d men in %d sections mustering %.0f m off a hatch of theirs%s" % [
			men, squads.size(), CLEAR_STANDOFF, " (a cellar)" if bool(target.get("cellar", false)) else ""]}






func _ambush_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_tunnel_raid <= 0.0 or running(team, Kind.TUNNEL_AMBUSH):
		return {}
	if not Faction.can_tunnel(Game.faction_of(team)):
		return {}
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn) or not TunnelNet.enabled:
		return {}
	var pic: = cmd._pic(team)
	var best_exit = null
	var best_home = null
	var best_score: = 0.0
	var why: = ""
	for e in tn.entrances:
		if not is_instance_valid(e) or not e.built or e.team != team:
			continue
		var home = _other_hatch(tn, e, cmd._gate_of(team))
		if home == null:
			continue
		var head: Vector3 = e.surface_point()

		var to_gate: float = head.distance_to(cmd._gate_of(team))
		if to_gate <= home.surface_point().distance_to(cmd._gate_of(team)):
			continue
		var sc: = 0.0
		var w: = ""
		if cmd.ground != null:
			for f: Fob in net.fobs:
				if not is_instance_valid(f) or f.team != team or not f.built:
					continue
				var corr: Dictionary = cmd.ground.corridors(team, f, pic)
				if corr.is_empty():
					continue
				var defile: Vector3 = corr.get("defile", Vector3.INF)
				if defile != Vector3.INF and defile.distance_to(head) < AMBUSH_NEAR:
					sc = maxf(sc, 1.2)
					w = "on the approach to a base of ours"
				for en in corr.get("entries", []):
					if (en as Vector3).distance_to(head) < AMBUSH_NEAR:
						sc = maxf(sc, 1.0)
						if w == "":
							w = "where they enter our ground"
		var heat: float = pic.heat_near(head, AMBUSH_NEAR)
		if heat > 0.4:
			sc = maxf(sc, 0.8 + minf(heat, 2.0) * 0.3)
			if w == "":
				w = "where their men have been"


		if pic.threat_at(head, 20.0) > 1.0:
			continue
		if sc > best_score:
			best_score = sc
			best_exit = e
			best_home = home
			why = w
	if best_exit == null:
		return {}
	var sq = _party(avail, best_home.surface_point(), AMBUSH_MEN)
	if sq == null:
		return {}
	var axis: Vector3 = best_exit.surface_point() - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var score: float = best_score * p.op_tunnel_raid * cmd.opponent(team).prior("TUNNEL_AMBUSH", axis)
	return {"kind": Kind.TUNNEL_AMBUSH, "score": score, "at": best_exit.surface_point(), 
		"hatch": best_home, "exit": best_exit, "rally": _rally_at(best_home), 
		"squads": [sq], "axis": axis, 
		"note": "tunnel ambush: a section to lie under an exit %s" % why}









func _lie_up_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_ambush <= 0.0 or running(team, Kind.AMBUSH)\
	or not SoldierBrain.stances_on\
	or not SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
		return {}



	if avail.size() < LIE_SPARE\
	or (cmd.war != null and cmd.war.points_short(team) > 0):
		return {}
	var now: = _sim()
	if now - float(_lie_t.get(team, -1000000000.0)) < LIE_EVERY:
		return {}
	_lie_t[team] = now
	var pic: = cmd._pic(team)
	var foe: = cmd._enemy_of(team)
	var anchors: Array = []
	if cmd.ground != null:
		for f: Fob in net.fobs:
			if not is_instance_valid(f) or f.team != team or not f.built:
				continue
			var corr: Dictionary = cmd.ground.corridors(team, f, pic)
			if corr.is_empty():
				continue
			var defile: Vector3 = corr.get("defile", Vector3.INF)
			if defile != Vector3.INF:
				anchors.append([defile, 1.2, "on the approach to a base of ours"])
			for en in corr.get("entries", []):
				anchors.append([en as Vector3, 1.0, "where they come into our ground"])
	if net.points != null:
		var their_gate: = cmd._gate_of(foe)
		for pt in net.points.points:
			if int(pt.holder) != team:
				continue
			var d: Vector3 = their_gate - (pt.at as Vector3)
			d.y = 0.0
			if d.length_squared() < 1.0:
				continue
			anchors.append([(pt.at as Vector3) + d.normalized() * 24.0, 1.1, 
				"on the way to point %s" % String(pt.letter)])
	if cmd.ground != null and not pic.bases.is_empty():
		var gate: = cmd._gate_of(foe)
		var b: = Vector3.INF
		var best_d: = INF
		for id in pic.bases:
			var bd: float = (pic.bases[id].at as Vector3).distance_to(gate)
			if bd < best_d:
				best_d = bd
				b = pic.bases[id].at
		if b != Vector3.INF and best_d > 50.0:
			var road: = cmd.ground.road_ambush(gate, b)
			if not road.is_empty():
				anchors.append([road.watch as Vector3, 0.9, "beside their road"])

	var scored: Array = []
	for a in anchors:
		var at: Vector3 = a[0]
		if pic.threat_at(at, LIE_QUIET) > 0.0:
			continue
		var w: float = float(a[1]) + minf(pic.heat_near(at, 40.0), 2.0) * 0.3
		scored.append([at, w, a[2]])
	if scored.is_empty():
		return {}
	scored.sort_custom( func(x, y) -> bool: return float(x[1]) > float(y[1]))
	var best: Dictionary = {}
	var best_sc: = 0.0
	var why: = ""
	for i in mini(scored.size(), 3):
		var site: = _lie_up_site(team, scored[i][0])
		if site.is_empty():
			continue
		var sc: float = float(scored[i][1]) * minf(float(site.n), 6.0) / 4.0
		if sc > best_sc:
			best_sc = sc
			best = site
			best.watch = scored[i][0]
			why = scored[i][2]
	if best.is_empty():
		return {}
	var sq = _party(avail, best.at, LIE_MEN)
	if sq == null:
		return {}
	var axis: Vector3 = (best.at as Vector3) - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var score: float = best_sc * p.op_ambush * cmd.opponent(team).prior("AMBUSH", axis)
	return {"kind": Kind.AMBUSH, "score": score, "at": best.at, "watch": best.watch, 
		"slots": best.slots, "squads": [sq], "axis": axis, 
		"note": "ambush: a section lies up in cover %s" % why}







func _lie_up_site(team: int, watch: Vector3) -> Dictionary:
	if game.cover == null:
		return {}
	var cand: Array = []
	for c: CoverPoint in game.cover.near(watch, LIE_REACH, team):
		if c.carrier != null or not c.is_valid() or TunnelNet.under_deck(c.position):
			continue
		if c.reserved_by != null and is_instance_valid(c.reserved_by):
			continue
		var to: = watch - c.position
		to.y = 0.0
		var d: = to.length()
		if d < LIE_NEAR or d > LIE_REACH:
			continue
		var face: = Vector3( - c.normal.x, 0.0, - c.normal.z)
		if face.length_squared() > 0.01 and face.normalized().dot(to / d) < 0.25:
			continue
		cand.append(c)
		if cand.size() >= 80:
			break
	var r2: = SoldierBrain.DEFEND_RADIUS * SoldierBrain.DEFEND_RADIUS
	var best: CoverPoint = null
	var best_n: = 0
	var best_sc: = - INF
	for a: CoverPoint in cand:
		var n: = 0
		for b: CoverPoint in cand:
			if a.position.distance_squared_to(b.position) < r2:
				n += 1
		if n < LIE_SLOTS:
			continue
		var d: = Vector2(a.position.x - watch.x, a.position.z - watch.z).length()
		var sc: = minf(float(n), 6.0) - absf(d - LIE_IDEAL) * 0.08
		if sc > best_sc:
			best_sc = sc
			best = a
			best_n = n
	if best == null:
		return _lie_up_trees(watch)
	var near: Array = []
	for b: CoverPoint in cand:
		if best.position.distance_squared_to(b.position) < r2:
			near.append(b)
	near.sort_custom( func(x, y) -> bool:
		return best.position.distance_squared_to(x.position)\
		< best.position.distance_squared_to(y.position))




	var slots: Array = []
	for b: CoverPoint in near:
		var clash: = false
		for t: CoverPoint in slots:
			if Vector2(b.position.x - t.position.x, b.position.z - t.position.z).length()\
			< LIE_GAP:
				clash = true
				break
		if not clash:
			slots.append(b)
	if slots.size() < LIE_SLOTS:
		return _lie_up_trees(watch)
	return {"at": best.position, "slots": slots, "n": slots.size()}










func _lie_up_trees(watch: Vector3) -> Dictionary:
	var ar = game.get("arena")
	if ar == null or ar.growth == null:
		return {}
	var trees: Array = []
	for t in ar.growth.trees_near(watch, LIE_REACH):
		if float(t.d) < LIE_NEAR or float(t.crown) < 1.2 or not SoldierBrain.hides(t.id):
			continue
		trees.append(t)
		if trees.size() >= 60:
			break
	var r2: = SoldierBrain.DEFEND_RADIUS * SoldierBrain.DEFEND_RADIUS
	var best = null
	var best_sc: = - INF
	var best_n: = 0
	for a in trees:
		var n: = 0
		for b in trees:
			if (a.p as Vector3).distance_squared_to(b.p) < r2:
				n += 1
		if n < LIE_SLOTS:
			continue
		var sc: = minf(float(n), 6.0) - absf(float(a.d) - LIE_IDEAL) * 0.08
		if sc > best_sc:
			best_sc = sc
			best = a
			best_n = n
	if best == null:
		return {}
	var spots: Array = []
	for b in trees:
		var p: Vector3 = b.p
		if p.distance_squared_to(best.p) >= r2:
			continue
		var back: = p - watch
		back.y = 0.0
		back = back.normalized() if back.length_squared() > 0.01 else Vector3.FORWARD
		var spot: = p + back * minf(1.0, float(b.crown) * 0.5)
		if game.map != null and game.map.is_solid_world(spot):
			continue
		spots.append(spot)
	if spots.size() < LIE_SLOTS:
		return {}
	var at: Vector3 = best.p
	spots.sort_custom( func(x, y) -> bool:
		return at.distance_squared_to(x) < at.distance_squared_to(y))
	return {"at": spots[0], "slots": spots, "n": best_n}







func _advance_lie_up(team: int, op: Dictionary, now: float) -> bool:
	var men: = _op_men(op)
	if men.is_empty():
		op.result = -1
		return true
	var sq = op.squads[0]
	var alive: = men.size()
	if alive < int(ceil(float(op.peak) * TUNNEL_BREAK)):
		return _lie_up_end(team, op, men, -1, "the ambush is broken: %d men left" % alive)
	if now - float(op.started) > LIE_TOTAL and int(op.phase) != Phase.KILL:
		return _lie_up_end(team, op, men, 1 if bool(op.get("sprung", false)) else 0, 
			"the ambush comes off its posts")
	match int(op.phase):
		Phase.GO:
			var posted: = _lie_post(op, men)

			if _lie_sprung(team, op, men, now):
				return false



			if posted >= maxi(int(ceil(float(alive) * LIE_LAID)), 1)\
			or now - float(op.since) > LEG_TIMEOUT:
				op.phase = Phase.LIE
				op.since = now
				sq.cmd = Squad.Cmd.HOLD
				sq.cmd_at = op.at
				sq.objective = op.at
				cmd._last_note[team] = "ambush: %d men lie up in cover" % posted
		Phase.LIE:

			_lie_post(op, men)
			if _lie_sprung(team, op, men, now):
				return false
			if now - float(op.since) > LIE_WAIT:


				var worked: = bool(op.get("sprung", false))
				return _lie_up_end(team, op, men, 1 if worked else 0, 
					"the ambush comes off its posts" if worked\
					else "the ambush comes in: nothing came")
		Phase.KILL:
			var seen: = false
			for m in men:
				if m.target_visible():
					seen = true
					break
			if seen:
				op.quiet_t = now




			var laid: = true
			for m in men:
				if m.ambush_sprung():
					laid = false
					break
			var quiet: bool = now - float(op.quiet_t) > LIE_FIGHT_QUIET
			var whole: bool = alive >= int(ceil(float(op.peak) * LIE_AGAIN))\
			and now - float(op.started) < LIE_TOTAL
			if quiet and laid and whole:
				op.phase = Phase.LIE
				op.since = now
				cmd._last_note[team] = "ambush: %d men lie up again" % alive
			elif (quiet and not whole) or now - float(op.since) > LIE_FIGHT_MAX:
				return _lie_up_end(team, op, men, 1, "the ambush comes off its posts")
	return false





func _lie_post(op: Dictionary, men: Array) -> int:
	var posted: = 0
	var sent: = 0
	var slots: Array = op.slots
	for m in men:
		if m.ambushing() and m.order_at.distance_to(op.at) < LIE_REACH:
			posted += 1
			continue
		if sent >= LIE_POSTS_PER_PASS or m.suspended or m.body.downed\
		or m.build_ordered or m.get("gun_run") != null:
			continue
		if m.body.global_position.distance_to(op.at) > RtsCommander.LINE_NEAR:
			continue
		var slot: CoverPoint = null
		var spot: = Vector3.INF
		while not slots.is_empty() and slot == null and spot == Vector3.INF:
			var c = slots.pop_front()
			if c is Vector3:
				spot = c
			elif c is CoverPoint and c.is_valid() and (c.reserved_by == null
					or not is_instance_valid(c.reserved_by) or c.reserved_by == m.body):
				slot = c
		if slot != null:
			m.take_order(slot.position, slot, SoldierBrain.DEFEND_RADIUS, true)
		elif spot != Vector3.INF:
			m.take_order(spot, null, SoldierBrain.DEFEND_RADIUS, true)
		else:
			m.take_order(op.at, null, SoldierBrain.DEFEND_RADIUS)
		m.set_stance(SoldierBrain.Stance.AMBUSH)
		sent += 1
		posted += 1
	return posted



func _lie_sprung(team: int, op: Dictionary, men: Array, now: float) -> bool:
	for m in men:
		if m.ambush_sprung():
			op.phase = Phase.KILL
			op.since = now
			op.quiet_t = now
			op.sprung = true
			lie_sprung += 1
			cmd._last_note[team] = "AMBUSH SPRUNG: %d men open up" % men.size()
			return true
	return false




func _lie_up_end(team: int, op: Dictionary, men: Array, result: int, note: String) -> bool:
	op.result = result


	for m in men:
		if m.stance == SoldierBrain.Stance.AMBUSH:
			m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
		if m.has_order() and not m.build_ordered:
			m.clear_order()
	cmd._last_note[team] = note
	return true






func _tunnel_raid_candidate(team: int, p: CommanderPersonality, avail: Array) -> Dictionary:
	if p.op_tunnel_raid <= 0.0:
		return {}
	var raids: = 0
	var busy_exits: Array = []
	for op in _ops.get(_k(team), []):
		if int(op.kind) == Kind.TUNNEL_RAID:
			raids += 1
		if int(op.kind) == Kind.TUNNEL_RAID or int(op.kind) == Kind.TUNNEL_AMBUSH\
		or int(op.kind) == Kind.TUNNEL_MOVE:
			busy_exits.append(op.get("exit"))
	if raids >= (2 if cmd._my_squads(team).size() >= RAIDS_TWO_AT else 1):
		return {}
	if not Faction.can_tunnel(Game.faction_of(team)):
		return {}
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn) or not TunnelNet.enabled:
		return {}
	var pic: = cmd._pic(team)
	var targets: Array = []




	for t in net.towns:
		if int(t.holder) == team:
			continue
		targets.append([Vector3(t.at.x, 0.0, t.at.z), 2.4, "the %s" % net.town_word().to_lower(), 0, 
			int(t.index)])
	for id in pic.sheds:
		targets.append([pic.sheds[id].at, 2.0, "their " + Facility.KIND_NAME[int(pic.sheds[id].kind)].to_lower(), id])
	for id in pic.bases:
		targets.append([pic.bases[id].at, 1.6, "their base", id])
	for id in pic.works:
		targets.append([pic.works[id].at, 1.1, "their " + String(pic.works[id].kind), id])
	if targets.is_empty():
		return {}
	var best_exit = null
	var best_home = null
	var best_t: Array = []
	var best_score: = 0.0
	for e in tn.entrances:
		if not is_instance_valid(e) or not e.built or e.team != team or busy_exits.has(e):
			continue
		var home = _other_hatch(tn, e, cmd._gate_of(team))
		if home == null:
			continue
		var head: Vector3 = e.surface_point()
		for t in targets:
			var d: float = (t[0] as Vector3).distance_to(head)
			if d > RAID_REACH:
				continue
			var sc: float = float(t[1]) * (1.0 - d / RAID_REACH * 0.4)
			if sc > best_score:
				best_score = sc
				best_exit = e
				best_home = home
				best_t = t
	if best_exit == null:
		return {}
	var sq = _party(avail, best_home.surface_point(), RAID_MEN)
	if sq == null:
		return {}
	var axis: Vector3 = (best_t[0] as Vector3) - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var score: float = best_score * p.op_tunnel_raid * cmd.opponent(team).prior("TUNNEL_RAID", axis)

	var last: Dictionary = cmd._last_attack.get(team, {})
	var flank: bool = not last.is_empty() and _now() - float(last.get("seen", -999.0)) < 30.0\
	and (last.get("at", Vector3.INF) as Vector3).distance_to(best_t[0]) < 70.0
	if flank:
		score += 0.8
	return {"kind": Kind.TUNNEL_RAID, "score": score, "at": best_t[0], "hatch": best_home, 
		"exit": best_exit, "rally": _rally_at(best_home), "squads": [sq], "axis": axis, 
		"ref": instance_from_id(int(best_t[3])) if int(best_t[3]) != 0 else null, 
		"town": int(best_t[4]) if best_t.size() > 4 else -1, 
		"note": "%s out of a tunnel on %s, %.0f m from an exit of ours" % [
			"the flank" if flank else "a raid", String(best_t[2]), 
			(best_t[0] as Vector3).distance_to(best_exit.surface_point())]}



var tunnel_moves_done: = 0







func through_tunnel(sq, job: Dictionary) -> bool:
	if sq == null or not is_instance_valid(sq) or game == null:
		return false
	var team: int = sq.team
	if not Faction.can_tunnel(Game.faction_of(team)):
		return false
	var p: = cmd.effective(team)
	if p == null or p.op_tunnel_raid <= 0.0:
		return false
	var task: int = int(job.get("task", -1))
	if task != RtsCommander.Task.CAPTURE and task != RtsCommander.Task.GARRISON\
	and task != RtsCommander.Task.SCREEN and task != RtsCommander.Task.INTERDICT:
		return false
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn) or not TunnelNet.enabled:
		return false
	var at: Vector3 = job.get("at", Vector3.INF)
	if at == Vector3.INF or tn.below(at):
		return false
	if sq.in_contact() or sq.centre_below() or (sq.alive() as Array).size() < MOVE_MEN:
		return false
	if cmd.war != null and cmd.war.force != null and cmd.war.force.holds_section(sq):
		return false
	for op in _ops.get(_k(team), []):
		if (op.squads as Array).has(sq):
			return false
	var here: Vector3 = sq.centre()
	var d_deck: = Vector2(here.x - at.x, here.z - at.z).length()
	if d_deck < MOVE_WORTH:
		return false
	var home = _nearest_hatch(team, here, MOVE_IN_R, true)
	if home == null:
		return false
	var ex = _other_hatch(tn, home, at)
	if ex == null:
		return false
	var out_d: = Vector2(ex.surface_point().x - at.x, ex.surface_point().z - at.z).length()
	if out_d > MOVE_OUT_R:
		return false
	for op in _ops.get(_k(team), []):
		if op.get("exit") == ex and int(op.kind) == Kind.TUNNEL_MOVE:
			return false
	var in_d: = Vector2(here.x - home.surface_point().x, here.z - home.surface_point().z).length()
	var along: float = float(tn.cell_route(home.cell, ex.cell).size()) * TrenchNet.CELL * TunnelNet.TUNNEL_METRE
	if in_d + along + out_d > d_deck * MOVE_SAVES:
		return false
	var axis: Vector3 = at - cmd._gate_of(team)
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 1.0 else Vector3.INF
	var c: = {"kind": Kind.TUNNEL_MOVE, "score": 1.0, "at": at, "hatch": home, "exit": ex, 
		"rally": _rally_at(home), "squads": [sq], "axis": axis, "job": job.duplicate(), 
		"note": "a section walks the tunnel to %s %.0f m off (%.0f m on the deck)" % [
			RtsCommander.TASK_NAME[task] if task < RtsCommander.TASK_NAME.size() else str(task), 
			out_d, d_deck]}
	var op: = _launch(team, p, c)
	if op.is_empty():
		return false
	var mine: Array = _ops.get(_k(team), [])
	mine.append(op)
	_ops[_k(team)] = mine
	_started += 1
	_by_kind[KIND_NAME[int(op.kind)]] = int(_by_kind.get(KIND_NAME[int(op.kind)], 0)) + 1
	cmd._last_note[team] = String(op.get("note", ""))
	return true




func _party(avail: Array, near: Vector3, n: int):
	var best = null
	var best_d: = INF
	for sq in avail:
		if sq.in_contact() or sq.alive().size() < n or sq.centre_below():
			continue
		var d: float = (sq.centre() as Vector3).distance_to(near)
		if d < best_d:
			best_d = d
			best = sq
	return best




func _rally_at(e) -> Vector3:
	var head: Vector3 = e.surface_point()
	var out: Vector3 = head - e.global_position
	out.y = 0.0
	out = out.normalized() if out.length_squared() > 0.0001 else Vector3.FORWARD
	var at: Vector3 = head + out * 6.0
	if game.map != null and game.map.covers(at):
		at = game.map.nearest_free_vehicle(at)
	return at



func _op_men(op: Dictionary) -> Array:
	var out: Array = []
	for sq in op.squads:
		if is_instance_valid(sq):
			out.append_array(sq.alive())
	return out



func _men_near(men: Array, at: Vector3, r: float) -> int:
	var n: = 0
	var below: bool = TunnelNet.under_deck(at)
	for m in men:
		var b: Soldier = m.body
		if b.below != below:
			continue
		if Vector2(b.global_position.x - at.x, b.global_position.z - at.z).length() <= r:
			n += 1
	return n






func _order_below(team: int, men: Array, cells: Array) -> void :
	var tn = game.get("tunnels")
	if tn == null or cells.is_empty():
		return
	var taken: Array[Vector3] = []
	var k: = 0
	for m in men:
		var c: Vector2i = cells[(k / CLEAR_PER_CELL) % cells.size()]
		var at: Vector3 = tn.centre_of(c)
		if m.has_order() and tn.below(m.order_at) and tn.cell_of(m.order_at) == c:
			k += 1
			continue
		var slot: CoverPoint = null
		var best: = -1000000000.0
		for cp: CoverPoint in tn.cover.near(at, TrenchNet.CELL * 0.9, team):
			if cp.reserved_by != null and is_instance_valid(cp.reserved_by) and cp.reserved_by != m.body:
				continue
			var sc: float = - cp.position.distance_to(at)
			for t in taken:
				if t.distance_to(cp.position) < 1.2:
					sc -= 3.0
			if sc > best:
				best = sc
				slot = cp
		if slot != null:
			taken.append(slot.position)
			m.take_order(slot.position, slot, SoldierBrain.ORDER_COVER_RADIUS, true)
		else:
			var p: Vector3 = _channel_spot(tn, at, k % CLEAR_PER_CELL)
			taken.append(p)
			m.take_order(p, null, SoldierBrain.ORDER_COVER_RADIUS, true)
		k += 1
	tunnel_men_down = maxi(tunnel_men_down, 0)



func _order_up(men: Array, e) -> void :
	var head: Vector3 = e.surface_point()
	var out: Vector3 = head - e.global_position
	out.y = 0.0
	out = out.normalized() if out.length_squared() > 0.0001 else Vector3.FORWARD
	var at: Vector3 = head + out * 4.0
	var i: = 0
	for m in men:
		if not m.body.below and not m.body.traversing_ladder():
			continue
		var p: Vector3 = at
		if i > 0:
			var ring: = int(floor(sqrt(float(i) * 1.4) + 1.0))
			var a: = TAU * float(i) * 0.618034
			p = at + Vector3(cos(a), 0.0, sin(a)) * 2.4 * float(ring)
		if game.map != null and game.map.covers(p) and game.map.is_solid_world(p):
			p = game.map.nearest_free_vehicle(p)
		m.take_order(Vector3(p.x, 0.0, p.z), null, SoldierBrain.ORDER_COVER_RADIUS, true)
		i += 1






func _advance_clear(team: int, op: Dictionary, now: float) -> bool:
	var e = op.get("hatch")
	var tn = game.get("tunnels")
	if e == null or not is_instance_valid(e) or tn == null:
		op.result = 0
		return true
	var men: = _op_men(op)
	if men.is_empty():
		op.result = -1
		_cleared[e.get_instance_id()] = now
		return true
	var pic: = cmd._pic(team)
	var alive: = men.size()
	var broken: bool = alive < int(ceil(float(op.peak) * CLEAR_BREAK))
	for sq in op.squads:
		if is_instance_valid(sq):
			sq.cmd = Squad.Cmd.HOLD
			sq.cmd_at = e.surface_point()
			sq.objective = e.surface_point()
	match int(op.phase):
		Phase.MUSTER:
			var there: = _men_near(men, op.rally, MUSTER_NEAR)
			var want: int = mini(CLEAR_MEN, alive)




			var centres_near: = true
			for sq in op.squads:
				if is_instance_valid(sq) and not sq.alive().is_empty()\
				and (sq.centre() as Vector3).distance_to(op.rally) > MUSTER_NEAR * 1.5:
					centres_near = false
			if there >= want or (centres_near and there >= mini(alive, 3))\
			or now > float(op.get("muster_by", op.since + MUSTER_TIMEOUT)):
				if not e.built:
					op.result = 0
					return true
				op.phase = Phase.ENTER
				op.since = now


				var first: Array = _cells_in(tn, e, CLEAR_FRONT)
				_order_below(team, men, first)
				cmd._last_note[team] = "the clearing party of %d goes down the hatch" % alive
			else:
				for sq in op.squads:
					if is_instance_valid(sq):
						sq.cmd = Squad.Cmd.MOVE
						sq.cmd_at = op.rally
						sq.objective = op.rally
		Phase.ENTER:
			var down: = 0
			for m in men:
				if m.body.below:
					down += 1
			tunnel_men_down = maxi(tunnel_men_down, down)
			if broken:
				op.result = -1
				op.phase = Phase.HOME
				op.since = now
				_order_up(men, e)
			elif down >= maxi(alive / 2, 1) or now - float(op.since) > ENTER_TIMEOUT:
				op.phase = Phase.CLEAR
				op.since = now
				op.went = now
			elif not e.built:
				op.result = 0
				op.phase = Phase.HOME
				op.since = now
				_order_up(men, e)
		Phase.CLEAR:
			if broken:
				op.result = -1
				op.phase = Phase.HOME
				op.since = now
				_order_up(men, e)
				cmd._last_note[team] = "the clearing party is broken below: up and out"
				return false
			if now - float(op.since) > CLEAR_LIFE:
				op.result = 0
				op.phase = Phase.HOME
				op.since = now
				_order_up(men, e)
				return false
			var front: Array = pic.tunnel_frontier(tn)


			var reach: Array = []
			for c in front:
				if not tn.cell_route(e.cell, c).is_empty():
					reach.append(c)
			if reach.is_empty():
				if pic.walked.is_empty() and now - float(op.since) < 30.0:
					return false
				op.result = 1
				op.phase = Phase.HOME
				op.since = now
				_order_up(men, e)
				cmd._last_note[team] = "the tunnel is cleared to its ends (%d cells walked): the party comes up" % pic.walked.size()
				return false


			var centre: = Vector3.ZERO
			var n: = 0
			for m in men:
				if m.body.below:
					centre += m.body.global_position
					n += 1
			if n > 0:
				centre /= float(n)
			else:
				centre = e.floor_point()
			reach.sort_custom( func(a, b):
				return tn.centre_of(a).distance_squared_to(centre) < tn.centre_of(b).distance_squared_to(centre))
			var take: Array = reach.slice(0, mini(CLEAR_FRONT, reach.size()))
			_order_below(team, men, take)
		Phase.HOME:
			var up: = 0
			for m in men:
				if not m.body.below and not m.body.traversing_ladder():
					up += 1
			if up >= alive or now - float(op.since) > LEG_TIMEOUT:
				for m in men:
					m.clear_order()
				_cleared[e.get_instance_id()] = now
				return true
			_order_up(men, e)
	return false



func _cells_in(tn, e, n: int) -> Array:
	var out: Array = []
	var seen: = {e.cell: true}
	var queue: Array = [e.cell]
	while not queue.is_empty() and out.size() < n:
		var c: Vector2i = queue.pop_front()
		for d: Vector2i in TrenchNet.DIRS:
			var nc: Vector2i = c + d
			if seen.has(nc) or not tn.has(nc):
				continue
			seen[nc] = true
			out.append(nc)
			queue.append(nc)
			if out.size() >= n:
				break
	if out.is_empty():
		out.append(e.cell)
	return out




func _cells_under(tn, ex, n: int) -> Array:
	return _cells_in(tn, ex, n)





func _advance_tunnel_strike(team: int, op: Dictionary, now: float) -> bool:
	var home = op.get("hatch")
	var ex = op.get("exit")
	var tn = game.get("tunnels")
	if home == null or ex == null or tn == null or not is_instance_valid(home)\
	or not is_instance_valid(ex) or not home.built or not ex.built:
		op.result = 0
		return true
	var men: = _op_men(op)
	if men.is_empty():
		op.result = -1
		return true
	var sq = op.squads[0]
	var pic: = cmd._pic(team)
	var alive: = men.size()
	var broken: bool = alive < int(ceil(float(op.peak) * TUNNEL_BREAK))
	var ambush: bool = int(op.kind) == Kind.TUNNEL_AMBUSH
	var task: int = RtsCommander.Task.RAID
	match int(op.phase):
		Phase.MUSTER:
			sq.cmd = Squad.Cmd.MOVE
			sq.cmd_at = op.rally
			sq.objective = op.rally
			var there: = _men_near(men, op.rally, MUSTER_NEAR)
			var centre_near: bool = (sq.centre() as Vector3).distance_to(op.rally) < MUSTER_NEAR * 1.5
			if there >= mini(alive, 3) or centre_near\
			or now > float(op.get("muster_by", op.since + MUSTER_TIMEOUT)):
				op.phase = Phase.ENTER
				op.since = now
				sq.cmd = Squad.Cmd.HOLD
				sq.cmd_at = home.surface_point()
				sq.objective = sq.cmd_at



				var party: Array = men.duplicate()
				if ambush:
					var look = _pick_lookout(sq, men)
					if look != null:
						op.lookout = look
						party.erase(look)
						_post_lookout(team, look, ex)
				_order_below(team, party, _cells_under(tn, ex, CLEAR_FRONT))
				cmd._last_note[team] = "%s: %d men go down the hatch for the %.0f m walk to the exit" % [
					"ambush" if ambush else "tunnel raid", party.size(), 
					float(tn.cell_route(home.cell, ex.cell).size()) * TrenchNet.CELL]
		Phase.ENTER:
			sq.cmd = Squad.Cmd.HOLD
			sq.cmd_at = home.surface_point()
			sq.objective = sq.cmd_at
			var party: = _party_men(op, men)
			var under: = _men_near(party, ex.floor_point(), TrenchNet.CELL * (CLEAR_FRONT + 1.5))
			var down: = 0
			for m in party:
				if m.body.below:
					down += 1
			tunnel_men_down = maxi(tunnel_men_down, down)
			if broken:
				return _tunnel_abort(op, men, home, now, -1)
			if under >= maxi(int(ceil(float(party.size()) * 0.7)), 1)\
			or now - float(op.since) > LEG_TIMEOUT:
				op.phase = Phase.LIE
				op.since = now
				cmd._last_note[team] = "%d men lie under the exit" % under
			else:

				_order_below(team, party, _cells_under(tn, ex, CLEAR_FRONT))
		Phase.LIE:
			sq.cmd = Squad.Cmd.HOLD
			sq.cmd_at = home.surface_point()
			sq.objective = sq.cmd_at
			if broken:
				return _tunnel_abort(op, men, home, now, -1)
			var party: = _party_men(op, men)
			var go: = false
			if ambush:
				var look = op.get("lookout")
				var look_ok: bool = look != null and is_instance_valid(look) and look.body != null\
				and is_instance_valid(look.body) and not look.body.dead and not look.body.downed
				if not look_ok:

					var next = _pick_lookout(sq, party)
					if next == null or now - float(op.since) > AMBUSH_WAIT:
						return _tunnel_abort(op, men, home, now, 0)
					op.lookout = next
					party.erase(next)
					_post_lookout(team, next, ex)
				var head: Vector3 = ex.surface_point()
				var near: float = pic.threat_at(head, AMBUSH_TRIGGER)
				var hull_near: = false
				for h in pic.hull_list():
					if (h.at as Vector3).distance_to(head) < AMBUSH_TRIGGER:
						hull_near = true
				go = now - float(op.since) > LIE_SETTLE\
				and (near >= float(AMBUSH_CONTACTS) or hull_near)
				if not go and now - float(op.since) > AMBUSH_WAIT:
					return _tunnel_abort(op, men, home, now, 0)
			else:
				go = now - float(op.since) > LIE_SETTLE
			if go:
				op.phase = Phase.STRIKE
				op.since = now
				op.sprung = true
				if ambush:
					ambushes_sprung += 1
				else:
					raids_up += 1
				_order_up(party, ex)
				var look2 = op.get("lookout")
				if look2 != null and is_instance_valid(look2):
					if look2.stance == SoldierBrain.Stance.AMBUSH:
						look2.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
					look2.clear_order()
				cmd._last_note[team] = "%s: %d men come up out of the exit" % [
					"AMBUSH SPRUNG" if ambush else "the raid", party.size()]
		Phase.STRIKE:
			var party: = _party_men(op, men)
			var up: = 0
			for m in party:
				if not m.body.below and not m.body.traversing_ladder():
					up += 1



			if int(op.kind) == Kind.TUNNEL_MOVE:
				if up >= maxi(int(ceil(float(party.size()) * 0.6)), 1)\
				or now - float(op.since) > LEG_TIMEOUT:
					op.result = 1
					for m in party:
						m.clear_order()
					var job: Dictionary = op.get("job", {})
					if not job.is_empty():
						job.walked = true
						cmd._assign(sq, job)
					cmd._last_note[team] = "up out of the tunnel %.0f m from its job: the section goes on" % [
						(sq.centre() as Vector3).distance_to(op.at)]
					tunnel_moves_done += 1
					return true
				_order_up(party, ex)
				return false
			var hold: float = AMBUSH_HOLD if ambush else RAID_HOLD
			if int(op.get("town", -1)) >= 0:
				hold = maxf(hold, RtsSettings.i().capture_time + 60.0)


			var ref0 = op.get("ref")
			if ref0 is Fob and is_instance_valid(ref0):
				hold = maxf(hold, SupplyNet.base_capture_time() + RAID_HOLD)
			if broken or now - float(op.since) > hold + 20.0:
				return _tunnel_descend(op, men, ex, home, now, 1 if not broken else -1)
			if up >= maxi(int(ceil(float(party.size()) * 0.6)), 1):


				if not bool(op.get("assaulting", false)):
					op.assaulting = true
					op.up_at = now
					for m in party:
						if not m.body.below:
							m.clear_order()
				var at: Vector3 = op.at
				if ambush:
					var sum: = Vector3.ZERO
					var n: = 0
					for c in pic.contact_list():
						if (c.pos as Vector3).distance_to(ex.surface_point()) < AMBUSH_TRIGGER * 1.6:
							sum += c.pos
							n += 1
					if n > 0:
						at = sum / float(n)
					else:
						at = ex.surface_point()
				_order(sq, Squad.Cmd.ASSAULT, at, task)
				var ref = op.get("ref")
				var killed: bool = ref != null and ( not is_instance_valid(ref)\
				or (ref.get("hp") != null and float(ref.get("hp")) <= 0.0))



				if ref is Fob and is_instance_valid(ref) and ref.team == team:
					op.result = 1
					op.phase = Phase.HOME
					op.since = now
					cmd._last_note[team] = "their base taken out of the tunnel: the party holds it"
					for m in party:
						m.clear_order()
					return true




				var town_i: int = int(op.get("town", -1))
				if town_i >= 0 and town_i < net.towns.size():
					var tw = net.towns[town_i]
					if int(tw.holder) == team:
						op.result = 1
						op.phase = Phase.HOME
						op.since = now
						cmd._last_note[team] = "the %s taken out of the tunnel: the party holds it" % net.town_word().to_lower()
						for m in party:
							m.clear_order()
						return true
					hold = maxf(hold, RtsSettings.i().capture_time + 60.0)
				if now - float(op.get("up_at", now)) > hold or ( not ambush and killed):
					return _tunnel_descend(op, men, ex, home, now, 1)
			else:
				_order_up(party, ex)
		Phase.DESCEND:

			sq.cmd = Squad.Cmd.HOLD
			sq.cmd_at = home.surface_point()
			sq.objective = sq.cmd_at
			var under: = _men_near(men, home.floor_point(), TrenchNet.CELL * (CLEAR_FRONT + 1.5))
			if under >= alive or now - float(op.since) > LEG_TIMEOUT:
				op.phase = Phase.HOME
				op.since = now
				_order_up(men, home)
			else:
				_order_below(team, men, _cells_in(tn, home, CLEAR_FRONT))
		Phase.HOME:
			var up: = 0
			for m in men:
				if not m.body.below and not m.body.traversing_ladder():
					up += 1
			if up >= alive or now - float(op.since) > LEG_TIMEOUT:
				for m in men:
					m.clear_order()
				return true
			_order_up(men, home)
	return false



func _party_men(op: Dictionary, men: Array) -> Array:
	var look = op.get("lookout")
	if look == null:
		return men
	var out: Array = []
	for m in men:
		if m != look:
			out.append(m)
	return out






func _tunnel_descend(op: Dictionary, men: Array, ex, home, now: float, result: int) -> bool:
	op.result = result
	op.phase = Phase.DESCEND
	op.since = now
	var tn = game.get("tunnels")
	_order_below(int(op.team), men, _cells_in(tn, home, CLEAR_FRONT))
	cmd._last_note[int(op.team)] = "the party goes back to ground and home along the tunnel"
	return false



func _tunnel_abort(op: Dictionary, men: Array, home, now: float, result: int) -> bool:
	op.result = result
	op.phase = Phase.HOME
	op.since = now

	for m in men:
		if m.stance == SoldierBrain.Stance.AMBUSH:
			m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
	_order_up(men, home)
	return false



func _pick_lookout(sq, men: Array):
	for m in men:
		if m == sq.leader:
			continue
		var k: int = m.body.cls.kind
		if k == SoldierClass.Kind.RIFLEMAN or k == SoldierClass.Kind.LMG:
			return m
	for m in men:
		if m != sq.leader:
			return m
	return null




func _post_lookout(team: int, m, ex) -> void :
	var head: Vector3 = ex.surface_point()
	var best: CoverPoint = null
	var best_sc: = -1000000000.0
	if game.cover != null:
		for cp: CoverPoint in game.cover.near(head, 8.0, team):
			if cp.upper or cp.position.y < -0.5:
				continue
			if cp.reserved_by != null and is_instance_valid(cp.reserved_by) and cp.reserved_by != m.body:
				continue
			var d: float = Vector2(cp.position.x - head.x, cp.position.z - head.z).length()
			if d < 2.2:
				continue
			var sc: float = - d * 0.4
			if game.map != null:
				sc -= game.map.exposure_at(team, cp.position) * 1.5
			if sc > best_sc:
				best_sc = sc
				best = cp
	if best != null:
		m.take_order(best.position, best, 3.0, true)
	else:
		var out: Vector3 = head - ex.global_position
		out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.0001 else Vector3.FORWARD
		m.take_order(head + out * 3.5, null, 3.0, true)



	if SoldierBrain.stances_on\
	and SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
		m.set_stance(SoldierBrain.Stance.AMBUSH)







func _free_hull(team: int, kind: int, prefer: = -1) -> Vehicle:
	var first: Vehicle = null
	for v: Vehicle in game.vehicles:

		if not is_instance_valid(v) or v.dead or v.tracks_dead or v.team != team\
		or v.player or Vehicle.ROLE[v.kind] != Vehicle.ROLE[kind]:
			continue
		if holds_hull(v) or v.pit != null or _grouped(v):
			continue
		if prefer < 0 or v.kind == prefer:
			return v
		if first == null:
			first = v
	return first



func _grouped(v: Vehicle) -> bool:
	var f = cmd.armour.force if cmd != null and cmd.armour != null else null

	if cmd != null and cmd.mounted != null and cmd.mounted.holds_hull(v):
		return true
	return f != null and f.in_group(v)


func _free_ifv(team: int) -> Vehicle:
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.tracks_dead or v.team != team\
		or v.player or not (v.is_ifv() or v.is_apc()):
			continue
		if holds_hull(v) or v.pit != null or _grouped(v):
			continue
		if v.bay != null and v.bay.aboard() > 0:
			continue
		return v
	return null




func _riders_near(team: int, hull: Vehicle, avail: Array, n: int) -> Array:
	var out: Array = []
	if hull.bay == null or hull.bay.top_capacity() <= 0:
		return out
	var best = null
	var best_d: = 90.0
	for sq in avail:
		if sq.in_contact() or sq.alive().size() < 4:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(hull.global_position)
		if d < best_d:
			best_d = d
			best = sq
	if best == null:
		return out
	var men: Array = best.alive().duplicate()




	if DECK_MOUNT.only(hull):
		men = men.filter( func(m): return m != null and is_instance_valid(m) and DECK_MOUNT.launcher(m.body))
	men.sort_custom( func(a, b):
		var ra: int = 1 if a.body.cls.kind == SoldierClass.Kind.ROCKET else 0
		var rb: int = 1 if b.body.cls.kind == SoldierClass.Kind.ROCKET else 0
		return ra > rb)
	for m in men:
		if out.size() >= mini(n, hull.bay.top_capacity()):
			break
		if m == best.leader:
			continue
		out.append(m)
	return out


func _mount(team: int, op: Dictionary) -> void :
	var v: Vehicle = op.hull
	if v == null or not is_instance_valid(v):
		return
	cmd.armour.note_order(v)
	if (op.riders as Array).is_empty():
		op.phase = Phase.GO
		v.order_to(op.post if int(op.kind) == Kind.ROAD_RAID else op.at)
		return
	for m in op.riders:
		if is_instance_valid(m) and not m.body.dead:
			v.bay.order_aboard(m.body)



func _known_lorry_near(team: int, at: Vector3, r: float) -> Vehicle:
	var pic: = cmd._pic(team)
	var best: Vehicle = null
	var best_d: = r
	for h in pic.hull_list():
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead:
			continue
		if not (v as Vehicle).is_soft_skin():
			continue
		var d: float = (v as Vehicle).global_position.distance_to(at)
		if d < best_d:
			best_d = d
			best = v
	return best



func _nearest_lorry(team: int, to: Vector3) -> Vehicle:
	var best: Vehicle = null
	var best_d: = INF
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or not v.is_soft_skin():
			continue
		var d: float = v.global_position.distance_to(to)
		if d < best_d:
			best_d = d
			best = v
	return best


func _now() -> float:
	return float(SimClock.ms()) * 0.001






func _sim() -> float:
	if game != null and game.get("sim_time") != null:
		return float(game.sim_time)
	return float(Engine.get_physics_frames()) / float(Engine.physics_ticks_per_second)



func summary(team: int) -> String:
	var parts: Array = []
	for op in _ops.get(_k(team), []):
		var clock: float = _sim() if int(op.kind) >= Kind.TUNNEL_CLEAR\
		or int(op.kind) == Kind.AMBUSH else _now()
		parts.append("%s:%s@%.0fs" % [KIND_NAME[int(op.kind)], 
			PHASE_NAME[int(op.phase)], clock - float(op.since)])
	var s: = "ops={%s}" % " ".join(parts)
	if _reserve.has(_k(team)):
		s += " res=1"
	var wd: = 0
	for sid in _wd:
		var sq = instance_from_id(sid)
		if sq != null and is_instance_valid(sq) and sq.team == team:
			wd += 1
	if wd > 0:
		s += " wd=%d" % wd
	var houses: = 0
	for sid in _houses:
		var sq = instance_from_id(sid)
		if sq != null and is_instance_valid(sq) and sq.team == team:
			houses += 1
	if houses > 0:
		s += " house=%d" % houses
	if _started > 0 or _wd_n > 0:
		s += " ran=%d/%d wds=%d %s" % [_finished, _started, _wd_n, str(_by_kind)]
	if tunnel_parties > 0:
		s += " tunnel=parties:%d down:%d ambush:%d raid:%d" % [tunnel_parties, 
			tunnel_men_down, ambushes_sprung, raids_up]
	if lie_laid > 0:
		s += " lie=laid:%d sprung:%d" % [lie_laid, lie_sprung]

	if int(guards_posted.get(team, 0)) > 0:
		s += " guard=%d/%ds" % [int(guards_posted[team]), roundi(float(guard_secs.get(team, 0.0)))]


	var amb: = 0
	var hid: = 0
	for u in game.soldiers:
		if not is_instance_valid(u) or u.team != team or u.dead:
			continue
		var br = u.brain
		if br != null and is_instance_valid(br) and br.stance == SoldierBrain.Stance.AMBUSH:
			amb += 1
			if u.concealed:
				hid += 1
	if amb > 0:
		s += " amb=%d hid=%d" % [amb, hid]
	return s
