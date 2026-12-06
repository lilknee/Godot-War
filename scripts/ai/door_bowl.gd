class_name DoorBowl
extends RefCounted







































static var on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--olddoorbowl")
static var pair_on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--olddoorbowl")\
and not UserArgs.args.has("--olddoorpair")
static var held_on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--olddoorbowl")\
and not UserArgs.args.has("--olddoorheld")






static var team_first_on: bool = UserArgs.args.has("--doorteamfirst")
static var log_on: = UserArgs.args.has("--doorbowllog")
static var stats: = {"asked": 0, "bowled": 0, "second": 0, "inner": 0, "no_man": 0, "no_arc": 0, "refused": 0, 
	"team_waits": 0, "entries": 0, "held_far": 0}

const CQB_KICK: = preload("res://scripts/ai/cqb_kick.gd")

const REACH: = 2.6
const FRONT: = 0.8

const IN_LINE: = 10.0



const IN: = Vector2(1.8, 3.2)
const MAX_DEG: = 55.0
const DEEP_MIN: = 1.4

const DEEP_IN: = 4.2
const APART: = 1.0


const TEAM_N: = 3
const FILE_NEAR: = 3.2
const TEAM_WAIT: = 5.0

const PAIR_S: = 1.7

const ALONE_S: = 2.0

const META: = &"door_bowl"



const FAST_THINK: = 0.15


static func _now() -> float:
	return float(SimClock.ms()) * 0.001




static func _can(sq: Squad, m: SoldierBrain, dc: Vector3, dn: Vector3, half_w: = 0.5) -> float:
	if m == null or m.body == null or m.direct_on:
		return INF
	var b: Soldier = m.body
	if b.dead or b.downed or b.throwing or b.dk_act != null or b.nades_ready() <= 0:
		return INF
	if b.prone != null and b.prone.active():
		return INF
	var p: Vector3 = b.global_position
	if absf(p.y - dc.y) > 1.2 or (p - dc).dot(dn) < 0.1:
		return INF

	if sq._dud_at.has(m) and p.distance_to(sq._dud_at[m]) < Squad.DUD_PLACE:
		return INF
	var front: Vector3 = dc + dn * FRONT
	var d: = Vector2(p.x - front.x, p.z - front.z).length()
	if d > REACH:
		return INF

	var along: = Vector3( - dn.z, 0.0, dn.x)
	if absf((p - dc).dot(along)) < half_w:
		d += IN_LINE
	return d





static func _aim(sq: Squad, s: Soldier, dc: Vector3, dn: Vector3, want: Vector3, avoid: Vector3) -> Vector3:
	var here: Vector3 = s.global_position
	var into_dir: = Vector3( - dn.x, 0.0, - dn.z).normalized()
	var to: = Vector3(dc.x - here.x, 0.0, dc.z - here.z)
	to = to.normalized() if to.length() > 0.2 else into_dir
	var ang: = to.signed_angle_to(into_dir, Vector3.UP)
	var lim: = deg_to_rad(MAX_DEG)
	if absf(ang) > lim:
		to = into_dir.rotated(Vector3.UP, - signf(ang) * lim)
	var ang0: = to.signed_angle_to(into_dir, Vector3.UP)
	var depth: = randf_range(IN.x, IN.y)
	var door: = {"centre": dc, "normal": dn}


	if want.x < INF and absf(want.y - dc.y) < 1.6:
		var w0: = Vector3(want.x, dc.y, want.z)
		if (dc - w0).dot(dn) >= DEEP_MIN and (avoid.x == INF or Vector2(w0.x - avoid.x, w0.z - avoid.z).length() >= APART)\
		and CQB_KICK._clear_to(s, w0):
			return w0
	var tries: Array = []
	for k: float in [1.0, 0.7, 0.4, 0.0]:
		var dir: Vector3 = to.rotated(Vector3.UP, ang0 * (1.0 - k))
		for dd: float in [depth, DEEP_IN, 3.0, 2.4, 1.8]:
			var c0: Vector3 = CQB_KICK._in_room(sq, door, dc + dir * dd)
			var c: = Vector3(c0.x, dc.y, c0.z)
			var deep: float = (dc - c).dot(dn)
			if deep < DEEP_MIN:
				continue
			if avoid.x < INF and Vector2(c.x - avoid.x, c.z - avoid.z).length() < APART:
				continue
			tries.append([deep, c])
	tries.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	var asked: = 0
	for t: Array in tries:
		asked += 1
		if asked > 8:
			break
		var c2: Vector3 = t[1]
		if CQB_KICK._clear_to(s, c2):
			return c2
	return Vector3.INF






static func throw(sq: Squad, men: Array, dc: Vector3, dn: Vector3, want: = Vector3.INF, half_w: = 0.5) -> SoldierBrain:
	if not on or sq == null or dn.length_squared() < 0.0001:
		return null
	stats["asked"] = int(stats["asked"]) + 1
	var now: = _now()
	var avoid: = Vector3.INF
	var last: Array = sq.get_meta(META, []) as Array
	if last.size() == 3 and (last[0] as Vector3).distance_to(dc) < 1.0 and now - float(last[2]) < 4.0:
		avoid = last[1]
	var cands: Array = []
	for mv in men:
		var m: SoldierBrain = mv
		var d: = _can(sq, m, dc, dn, half_w)
		if d < INF:
			cands.append([d, m])
	if cands.is_empty():
		stats["no_man"] = int(stats["no_man"]) + 1
		if log_on:
			print("[doorbowl] %s: nobody beside the door at %s with a grenade and his feet" % [sq.name, str(dc.snapped(Vector3.ONE * 0.1))])
		return null
	cands.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
	for c: Array in cands:
		var m: SoldierBrain = c[1]
		var s: Soldier = m.body
		var at: = _aim(sq, s, dc, dn, want, avoid)
		if at.x == INF:
			stats["no_arc"] = int(stats["no_arc"]) + 1
			if log_on:
				print("[doorbowl] %s %s: no clear arc from the low hand, %.2f m from the door's front" % [sq.name, s.name, fmod(float(c[0]), IN_LINE)])
			continue

		s.halt()
		CQB_KICK._clean_hand(s)
		s.cqb_door_throw = true
		if not s.start_throw(at):
			s.cqb_door_throw = false
			stats["refused"] = int(stats["refused"]) + 1
			continue
		sq.set_meta(META, [dc, at, now])
		stats["bowled"] = int(stats["bowled"]) + 1
		if log_on:
			var into_dir: = Vector3( - dn.x, 0.0, - dn.z).normalized()
			var aim_dir: = Vector3(at.x - dc.x, 0.0, at.z - dc.z).normalized()
			print("[doorbowl] %s %s bowls: %.2f m from the door's front%s, aimed %.1f m in at %.0f deg off straight in" % [
				sq.name, s.name, fmod(float(c[0]), IN_LINE), " (in its line)" if float(c[0]) >= IN_LINE else "", (dc - at).dot(dn), 
				rad_to_deg(absf(aim_dir.signed_angle_to(into_dir, Vector3.UP)))])
		return m
	return null




static func at_hole(sq: Squad, live: Array, f: Dictionary, hole) -> SoldierBrain:
	if not on or hole == null or not bool(hole.door):
		return null
	var n: Vector3 = hole.normal
	n.y = 0.0
	if n.length_squared() < 0.0001:
		return null
	n = n.normalized()
	var order: Array = []
	for m in f.get("team", []):
		if live.has(m):
			order.append(m)
	for m in live:
		if not order.has(m):
			order.append(m)
	var c: Vector3 = hole.pos
	var feet_y: float = float(f.c.y) if f.has("c") else c.y
	return throw(sq, order, Vector3(c.x, feet_y, c.z), n, _want(sq, Vector3(c.x, feet_y, c.z), n), float(hole.w) * 0.5)




static func at_step(sq: Squad, live: Array, into: Vector3, want: Vector3) -> SoldierBrain:
	if not on or not inner_on or sq.block_clear == null or sq.breach_at == Vector3.INF:
		return null
	var st: Dictionary = sq.block_clear.step
	var kind: = String(st.get("kind", ""))
	if kind != "room" and kind != "door":
		return null
	var at: Vector3 = sq.breach_at
	var dir: = Vector3(into.x - at.x, 0.0, into.z - at.z)
	if dir.length() < 0.3:
		return null
	dir = dir.normalized()
	var dc: Vector3
	if st.has("c"):
		var c: Vector3 = st.c
		dc = Vector3(c.x, at.y, c.z)
	else:

		dc = at + dir * ((PanelLayout.HALL_V - PanelLayout.YARD_V) * 0.5 if kind == "room" else 1.2)
	var m: = throw(sq, live, dc, - dir, want, float(st.get("w", 1.0)) * 0.5)
	if m != null:
		stats["inner"] = int(stats["inner"]) + 1
	return m



static func _want(sq: Squad, dc: Vector3, dn: Vector3) -> Vector3:
	var best: = INF
	var pick: = Vector3.INF
	var now: = sq._now()
	for id in sq.known:
		var kn = sq.known[id]
		if not (kn is Dictionary) or not kn.has("pos") or now - float(kn.get("time", - INF)) > 8.0:
			continue
		var p: Vector3 = kn.pos
		if absf(p.y - dc.y) > 1.6:
			continue
		var depth: = (dc - p).dot(dn)
		var d: = Vector2(p.x - dc.x, p.z - dc.z).length()
		if depth >= DEEP_MIN and d < 7.0 and d < best:
			best = d
			pick = p
	return pick



static func _held_near(sq: Squad, into: Vector3) -> bool:
	if sq.game == null or sq.game.get("soldiers") == null:
		return false
	var b = sq.game.arena.building_at(into, 0.6) if sq.game.get("arena") != null and sq.game.arena != null else null
	for e in sq.game.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		var p: Vector3 = e.global_position
		if absf(p.y - into.y) > 1.6 or Vector2(p.x - into.x, p.z - into.z).length() > Squad.HELD_R:
			continue
		if b == null or b.contains(p):
			return true
	return false





static func held_any(sq: Squad, into: Vector3) -> bool:
	if not held_on or sq == null or sq.block_clear != null or sq.game == null or sq.game.get("soldiers") == null:
		return false
	if sq.game.get("arena") == null or sq.game.arena == null:
		return false
	var b = sq.game.arena.building_at(into, 0.6)
	if b == null:
		return false
	for e in sq.game.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		var p: Vector3 = e.global_position
		if absf(p.y - into.y) <= 1.6 and b.contains(p):
			return true
	return false



static func _by_door(sq: Squad, live: Array) -> int:
	var n: = 0
	for mv in live:
		if mv != null and mv.body != null and (mv.body.global_position as Vector3).distance_to(sq.breach_at) < FILE_NEAR:
			n += 1
	return n





static func hold_first(sq: Squad, live: Array) -> bool:
	if not team_first_on or not pair_on or sq == null or sq.block_clear != null or sq.breach_at == Vector3.INF:
		return false
	if sq._frags_thrown > 0 or sq._frag_out or sq.has_meta(&"cqb_kick"):
		return false
	var b: = int(sq.breach)
	if b != Squad.Breach.STACK and b != Squad.Breach.FRAG:
		return false
	if sq._wall_t < 0.0 or sq._now() - sq._wall_t > TEAM_WAIT:
		return false
	if _by_door(sq, live) >= mini(TEAM_N, live.size()):
		return false
	stats["team_waits"] = int(stats["team_waits"]) + 1
	return true






static func pair(sq: Squad, live: Array, into: Vector3) -> bool:
	if pair_on and sq != null and (sq._frag_out or sq._frags_thrown > 0):
		fast(sq)
	if not pair_on or sq == null or sq.block_clear != null or sq._frags_thrown <= 0 or sq._frag_first_t <= 0.0:
		return false
	if sq.has_meta(&"cqb_kick"):
		return false
	var now: = sq._now()
	var since: = now - sq._frag_first_t
	var asking: = since < PAIR_S and sq._frags_thrown < Squad.FIRST_FRAGS

	if asking and not _held_near(sq, into):
		asking = false
		if sq._frags_thrown == 1 and not sq.has_meta(&"door_bowl_far"):
			sq.set_meta(&"door_bowl_far", now)
			stats["held_far"] = int(stats["held_far"]) + 1
	if asking and sq._throw_in(live, into):
		sq._frags_thrown += 1
		sq._frag_t = now
		stats["second"] = int(stats["second"]) + 1
		return true
	if sq._team_up_t < 0.0:
		sq._team_up_t = now


	var two_up: bool = _by_door(sq, live) >= mini(2, live.size()) or since > Grenade.FUSE + PAIR_S + ALONE_S
	if not asking and two_up and sq._frag_bys.is_empty() and not sq._own_nade_near(into):
		if _by_door(sq, live) >= mini(Squad.STACK_READY, live.size()):
			Squad.entries_together += 1
		else:
			Squad.entries_short += 1
		stats["entries"] = int(stats["entries"]) + 1
		sq._clear_peek(live)
		sq._enter_stage(Squad.Breach.ENTRY)
	elif now - sq._breach_since > Squad.FRAG_CAP:
		Squad.entries_short += 1
		sq._clear_peek(live)
		sq._enter_stage(Squad.Breach.ENTRY)
	return true






static var fast_inner_on: = UserArgs.args.has("--doorfastinner")


static var inner_on: = not UserArgs.args.has("--olddoorinner")


static func fast(sq: Squad) -> void :
	if pair_on and sq != null and (sq.block_clear == null or fast_inner_on):
		sq._plan_t = minf(sq._plan_t, FAST_THINK)
