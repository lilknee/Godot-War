class_name RtsScout
extends RefCounted





























static var on: = not UserArgs.args.has("--noscout")


const FROM: = 120.0

const LOOK_NEAR: = 30.0

const CONTACT_R: = 70.0

const BACK_OFF: = 70.0
const BACK_FOR: = 25.0

const CONTACT_FOR: = 180.0

const DETOUR_R: = 110.0



const VIA_FOR: = 150.0
const LOOK_FOR: = 300.0

const ROUTE_STEP: = 25.0

const REMAKE_COOL: = 45.0

const CORE_OVER: = 2

const EDGE_IN: = 40.0

const FRESH: = 150.0

const AVOID_R: = 60.0
const AVOID_MEN: = 2.0

var cmd: RtsCommander = null
var war: RtsWar = null
var game: Node = null
var net: SupplyNet = null


var _scout: = {}

var _lost: = {}

var stats: = {}


func setup(w: RtsWar) -> void :
	war = w
	cmd = w.cmd
	game = w.game
	net = w.net


func _stat(team: int, k: String) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + 1
	stats[team] = st



func is_scout(team: int, sq) -> bool:
	var s: Dictionary = _scout.get(team, {})

	return s.has("sid") and sq != null and is_instance_valid(sq)\
	and sq.get_instance_id() == int(s.sid)



func _contact(sq, c: Vector3) -> bool:
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		if (k.pos as Vector3).distance_to(c) <= CONTACT_R:
			return true
	return false




func command(team: int, _p: CommanderPersonality, free: Array) -> int:
	if not on or cmd == null or cmd.brain == null or war == null:
		return 0
	var pairs: int = RtsSettings.i().ai_scout_pairs
	var s: Dictionary = _scout.get(team, {})
	var now: float = cmd._now()
	var sq = instance_from_id(int(s.get("sid", 0))) if not s.is_empty() else null
	if sq != null and ( not is_instance_valid(sq) or (sq.alive() as Array).is_empty()):
		_lost[team] = now
		_stat(team, "lost")

		_scout[team] = {"contacts": s.get("contacts", [])}
		s = _scout[team]
		sq = null
	if sq == null:





		if pairs <= 0 or cmd.economy == null or cmd.economy.match_t(team) < FROM\
		or now - float(_lost.get(team, - INF)) < REMAKE_COOL\
		or cmd._men(team) < RtsSettings.i().ai_core_men + CORE_OVER\
		or war.points_short(team) > 0:
			return 0
		var from: Vector3 = cmd._team_centre(team)
		var first: = _pick_look(team, from, s.get("contacts", []))
		if first == Vector3.INF:
			return 0
		var pool: Array = []
		for q in free:
			if is_instance_valid(q) and not (q.alive() as Array).is_empty()\
			and not war.is_picket(team, q)\
			and not (war.force != null and war.force.out_with_group(q)):
				pool.append(q)
		sq = war._detach_party(team, pool, first, "a pair out to look at (%d,%d)" % [
			roundi(first.x), roundi(first.z)], 5)
		if sq == null:
			return 0
		var via: = _detour(team, sq.centre(), first, s.get("contacts", []))
		s = {"sid": sq.get_instance_id(), "at": first, "via": via, "since": now, 
			"at_since": now, "via_since": now, "back_until": -1.0, "reroute": false, 
			"looks": 0, "contacts": s.get("contacts", [])}
		_scout[team] = s
		_order(sq, via if via != Vector3.INF else first)
	free.erase(sq)
	if war.force != null:
		war.force.release(sq)

	if cmd.empty_base != null and cmd.empty_base.holds(sq):
		s.at_since = now
		s.via_since = now
		return 1
	var at: Vector3 = s.at
	var c: Vector3 = sq.centre()
	var pic: RtsPicture = cmd._pic(team)
	_forget_contacts(s, now)
	if _contact(sq, c) and now > float(s.back_until):

		var home: Vector3 = cmd._team_centre(team)
		var d: = home - c
		d.y = 0.0
		var back: Vector3 = c + (d.normalized() if d.length() > 1.0 else Vector3.ZERO) * BACK_OFF
		s.back_until = now + BACK_FOR
		var cts: Array = s.get("contacts", [])
		cts.append({"at": c, "t": now})
		s.contacts = cts
		var nxt: = _pick_look(team, back, cts)
		if nxt != Vector3.INF:
			s.at = nxt
			s.at_since = now
		s.via = Vector3.INF
		s.reroute = true
		_order(sq, back)
		_stat(team, "contact")
		return 1
	if now < float(s.back_until):
		return 1
	if bool(s.get("reroute", false)):

		s.reroute = false
		s.via = _detour(team, c, at, s.get("contacts", []))
		s.via_since = now
		_order(sq, s.via if s.via != Vector3.INF else at)
		return 1
	var via: Vector3 = s.get("via", Vector3.INF)
	if via != Vector3.INF and (c.distance_to(via) <= LOOK_NEAR
			or now - float(s.get("via_since", now)) > VIA_FOR):
		via = Vector3.INF
		s.via = via
		_order(sq, at)
		return 1
	if via == Vector3.INF and now - float(s.get("at_since", now)) > LOOK_FOR:

		var other: = _pick_look(team, c, s.get("contacts", []), at)
		if other != Vector3.INF:
			s.at = other
			s.at_since = now
			s.via = _detour(team, c, other, s.get("contacts", []))
			s.via_since = now
			_stat(team, "given_up")
			_order(sq, s.via if s.via != Vector3.INF else other)
			return 1
	var seen: bool = c.distance_to(at) <= LOOK_NEAR or pic.known_point(at, 6.0)
	if seen:
		s.looks = int(s.looks) + 1
		_stat(team, "looks")
		var nxt2: = _pick_look(team, c, s.get("contacts", []))
		if nxt2 == Vector3.INF:
			return 1
		s.at = nxt2
		s.at_since = now
		s.via = _detour(team, c, nxt2, s.get("contacts", []))
		s.via_since = now
		_order(sq, s.via if s.via != Vector3.INF else nxt2)
		return 1
	var goal: Vector3 = via if via != Vector3.INF else at
	if (sq.cmd_at as Vector3).distance_to(goal) > 2.0 or int(sq.cmd) == Squad.Cmd.NONE:
		_order(sq, goal)
	return 1


func _order(sq, at: Vector3) -> void :
	cmd._assign(sq, {"at": at, "task": RtsCommander.Task.SCOUT, "score": 2.5, "ref": null})


func _forget_contacts(s: Dictionary, now: float) -> void :
	var cts: Array = s.get("contacts", [])
	var keep: Array = []
	for ct in cts:
		if now - float(ct.t) <= CONTACT_FOR:
			keep.append(ct)
	s.contacts = keep



func _contact_near(cts: Array, at: Vector3, r: float) -> bool:
	for ct in cts:
		if (ct.at as Vector3).distance_to(at) <= r:
			return true
	return false




func _route_block(team: int, from: Vector3, to: Vector3, cts: Array) -> Vector3:
	var intel: RtsIntel = cmd.brain.intel
	var d: = to - from
	d.y = 0.0
	var len: = d.length()
	if len < 1.0:
		return Vector3.INF
	var dir: = d / len
	var n: = int(ceil(len / ROUTE_STEP))
	for i in range(1, n + 1):
		var p: = from + dir * minf(float(i) * ROUTE_STEP, len)
		if p.distance_to(to) < LOOK_NEAR:
			break
		if float(intel.near(team, p, AVOID_R).n) >= AVOID_MEN or _contact_near(cts, p, AVOID_R):
			return p
	return Vector3.INF





func _detour(team: int, from: Vector3, to: Vector3, cts: Array) -> Vector3:
	var block: = _route_block(team, from, to, cts)
	if block == Vector3.INF:
		return Vector3.INF
	var intel: RtsIntel = cmd.brain.intel
	var d: = to - from
	d.y = 0.0
	if d.length() < 1.0:
		return Vector3.INF
	var dir: = d.normalized()
	var perp: = Vector3( - dir.z, 0.0, dir.x)
	var half: float = float(game.arena.half) - EDGE_IN
	var best: = Vector3.INF
	var best_n: = INF
	var order: Array = [1.0, -1.0] if cmd.brain._rand(team).randf() < 0.5 else [-1.0, 1.0]
	for sgn in order:
		var w: Vector3 = block + perp * (DETOUR_R * float(sgn))
		w.x = clampf(w.x, - half, half)
		w.z = clampf(w.z, - half, half)
		var n: float = float(intel.near(team, w, AVOID_R).n) + (2.0 if _contact_near(cts, w, AVOID_R) else 0.0)
		if n < best_n:
			best_n = n
			best = w
	if best != Vector3.INF:
		_stat(team, "detours")
	return best










func _pick_look(team: int, from: Vector3, cts: Array = [], not_this: = Vector3.INF) -> Vector3:
	var pic: RtsPicture = cmd._pic(team)
	var intel: RtsIntel = cmd.brain.intel
	var gate: Vector3 = cmd._gate_of(cmd._enemy_of(team))
	if gate == Vector3.INF:
		return Vector3.INF
	var cands: Array = [gate]
	for k in range(1, RtsWar.SWEEP_N + 1):
		cands.append(war._sweep_point(gate, k))
	for inf in pic.inferred:
		cands.append(inf.at)
	var ours: Vector3 = cmd._gate_of(team)
	var half: float = float(game.arena.half) - EDGE_IN
	var axis: = gate - ours
	axis.y = 0.0
	if axis.length() > 1.0:
		axis = axis.normalized()
		var mid: = (gate + ours) * 0.5
		for e in [Vector3(half, 0.0, 0.0), Vector3( - half, 0.0, 0.0), Vector3(0.0, 0.0, half), 
				Vector3(0.0, 0.0, - half)]:
			if (e - mid).dot(axis) > 0.0:
				cands.append(e)
		cands.append(mid + axis * (half * 0.5))
	var best: = Vector3.INF
	var best_s: = - INF
	for c: Vector3 in cands:
		if not_this != Vector3.INF and c.distance_to(not_this) < 1.0:
			continue
		var stale: float = intel.staleness(team, c)
		if stale < FRESH:
			continue
		if float(intel.near(team, c, AVOID_R).n) >= AVOID_MEN or _contact_near(cts, c, AVOID_R):
			continue
		var sc: float = minf(stale, 900.0) / 900.0 - from.distance_to(c) / 1200.0
		if not pic.explored_at(c):
			sc += 0.5
		if _route_block(team, from, c, cts) != Vector3.INF:
			sc -= 0.4
		if sc > best_s:
			best_s = sc
			best = c
	return best


func summary(team: int) -> String:
	var s: Dictionary = _scout.get(team, {})
	var st: Dictionary = stats.get(team, {})
	if (s.is_empty() or not s.has("sid")) and st.is_empty():
		return ""
	var where: = "-"
	if s.has("at"):
		where = "(%d,%d)" % [roundi((s.at as Vector3).x), roundi((s.at as Vector3).z)]
		var via: Vector3 = s.get("via", Vector3.INF)
		if via != Vector3.INF:
			where += " via (%d,%d)" % [roundi(via.x), roundi(via.z)]
	return " scout[%s looks=%d contact=%d detours=%d given_up=%d lost=%d]" % [where, 
		int(st.get("looks", 0)), int(st.get("contact", 0)), int(st.get("detours", 0)), 
		int(st.get("given_up", 0)), int(st.get("lost", 0))]
