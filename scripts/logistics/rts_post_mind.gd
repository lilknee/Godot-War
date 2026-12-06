class_name RtsPostMind
extends RefCounted









































static var on: bool = not UserArgs.args.has("--nopostmind")
static var layout_on: bool = on and not UserArgs.args.has("--oldpostsites")


const OG: = preload("res://scripts/logistics/outpost_garrison.gd")

const MAN_EVERY_MS: = 4000

const FORWARD: Array = [[0, 2, 2.0, 4.0], [1, 1, 2.5, 5.0], [2, 1, 2.6, 7.0], [3, 1, 3.0, 8.0]]
const BEHIND: Array = [[0, 1, 2.2, 5.0]]
const HOLD_REACH: = 130.0
const HOLD_MEN: = 3
const BEHIND_REACH: = 240.0
const BEHIND_MEN: = 5
const BEHIND_LIFE: = 420.0
const VIEW_BEARINGS: Array[float] = [-0.9, -0.6, -0.3, 0.0, 0.3, 0.6, 0.9]
const VIEW_STEPS: Array[float] = [45.0, 80.0, 115.0]


static var _manned: = {}

static var _behind: = {}

static var trained: = [0, 0, 0, 0]
static var held_n: = 0
static var behind_n: = 0
static var retake_n: = 0
static var sited_n: = 0
static var moved_n: = 0


static func reset() -> void :
	_manned.clear()
	_behind.clear()





static func man(g: Node, net: SupplyNet, team: int) -> void :
	if not on or not OG.on or g == null or net == null:
		return
	var now: = SimClock.ms()
	if now - int(_manned.get(team, -1000000)) < MAN_EVERY_MS:
		return
	_manned[team] = now
	var mine: Array = []
	for o in Outpost.live:
		if o != null and o.game == g and o.team == team and not o.ruin and o.built and o.fob != null and o.runners != null\
		and OutpostFight.connected(o):
			mine.append(o)
	if mine.is_empty():
		return
	var spare: = 99.0
	if SupplyNet.manpower_enabled():
		spare = float(net.men(team))
	var purse: = float(net.balance(team))

	var ef: = TrenchBrush.enemy_front(g.get("arena"), team)
	var ahead: = Vector3(ef.x, 0.0, ef.y)
	mine.sort_custom( func(a: Outpost, b: Outpost) -> bool:
		return a.centre.dot(ahead) > b.centre.dot(ahead))
	for i in mine.size():
		var o2: Outpost = mine[i]

		if int(o2.runners.count()) < 2:
			continue
		var gr = o2.runners.garrison_of()
		if gr == null:
			continue
		var wants: Array = FORWARD if i == 0 else BEHIND
		for w: Array in wants:
			var role: = int(w[0])
			if int(gr.count(role)) >= int(w[1]):
				continue
			if spare < float(w[3]) or purse < float(OG.price(role)) * float(w[2]):
				continue
			if String(gr.can_buy(role)) != "":
				continue
			if bool(gr.buy(role)):
				trained[role] = int(trained[role]) + 1
			return





static func _nearest(free: Array, held: Array, at: Vector3, reach: float, men: int):
	var best = null
	var best_d: = reach
	for sq in free:
		if held.has(sq) or sq.in_contact() or sq.alive().size() < men:
			continue
		var d: float = (sq.centre() as Vector3).distance_to(at)
		if d < best_d:
			best_d = d
			best = sq
	return best






static func standing(ops: RtsOps, team: int, free: Array, held: Array, seen: Dictionary, posted: Dictionary) -> void :
	if not on or not OutpostFight.take_on or ops == null or ops.cmd == null or ops.game == null:
		return
	var g: Node = ops.game
	var now: float = ops.cmd._now()
	for o in Outpost.live:
		if o == null or o.game != g or o.ruin or o.fob == null or not o.built:
			continue
		var oid: int = o.get_instance_id()

		if o.team != team:
			if int(o.get_meta(&"op_from", -1)) == team and not seen.has(oid):
				seen[oid] = o.centre
				retake_n += 1
			continue
		if not o.has_meta(&"op_cut"):
			_behind.erase(oid)
			continue

		var has: = false
		for sid in posted.keys():
			var h: Dictionary = posted[sid]
			if h.get("post") == o and int(h.get("team", -1)) == team:
				has = true
		if not has:
			var hold = _nearest(free, held, o.centre, HOLD_REACH, HOLD_MEN)
			if hold != null:
				posted[hold.get_instance_id()] = {"post": o, "since": now, "team": team}
				hold.cmd = Squad.Cmd.HOLD
				hold.cmd_at = o.centre
				ops.cmd._plan[hold.get_instance_id()] = {"task": RtsCommander.Task.GARRISON, "at": o.centre, "since": now}
				ops.cmd._last_note[team] = "a section holds the outpost it took"
				held.append(hold)
				held_n += 1

		var base: Fob = o.link.to if o.link != null else null
		if base == null or not is_instance_valid(base) or base.hp <= 0.0 or not base.built or base.team == team:
			continue
		var rec: Dictionary = _behind.get(oid, {})
		var sq = instance_from_id(int(rec.get("sid", 0))) if not rec.is_empty() else null
		if sq != null and ( not is_instance_valid(sq) or sq.alive().size() < 3 or not free.has(sq) or held.has(sq)
				or now - float(rec.get("since", now)) > BEHIND_LIFE):
			sq = null
			_behind.erase(oid)
			rec = {}
		if sq == null:
			sq = _nearest(free, held, base.global_position, BEHIND_REACH, BEHIND_MEN)
			if sq == null:
				continue
		var taker = ops.cmd.war._taker(team, {"ref": base}, [sq]) if ops.cmd.war != null else null
		if taker == null:

			sq.cmd = Squad.Cmd.ASSAULT
			sq.cmd_at = base.global_position
			sq.objective = base.global_position
			ops.cmd._plan[sq.get_instance_id()] = {"task": RtsCommander.Task.STORM, "at": base.global_position, "since": now}
		if rec.is_empty():
			_behind[oid] = {"sid": sq.get_instance_id(), "since": now, "team": team}
			behind_n += 1
			ops.cmd._last_note[team] = "a section sent for the base behind the outpost it took"
		if not held.has(sq):
			held.append(sq)






static func pick_site(g: Node, out: Vector3, cands: Array) -> Vector3:
	if cands.is_empty():
		return Vector3.INF
	var mp = g.get("map") if g != null else null
	if not layout_on or cands.size() == 1 or mp == null or not mp.has_method("sight_clear"):
		return cands[0]
	var best: = 0
	var best_s: = - INF
	for i in cands.size():

		var s: = view(mp, cands[i], out) - 0.02 * float(i)
		if s > best_s:
			best_s = s
			best = i
	sited_n += 1
	if best != 0:
		moved_n += 1
	return cands[best]




static func view(mp, p: Vector3, out: Vector3) -> float:
	var o: = Vector3(out.x, 0.0, out.z)
	if o.length_squared() < 0.0001:
		return 0.0
	o = o.normalized()
	var eye: = Vector3(p.x, 1.5, p.z)
	var score: = 0.0
	for a: float in VIEW_BEARINGS:
		var d: = o.rotated(Vector3.UP, a)
		var w: = 1.0 if absf(a) < 0.45 else 0.7
		for r: float in VIEW_STEPS:
			if not bool(mp.sight_clear(eye, Vector3(p.x + d.x * r, 1.5, p.z + d.z * r))):
				break
			score += w
	return score



static func words() -> String:
	return " garrison=%d/%d/%d/%d took-held=%d base-behind=%d retake=%d sited=%d(%d moved)" % [int(trained[0]), int(trained[1]), 
		int(trained[2]), int(trained[3]), held_n, behind_n, retake_n, sited_n, moved_n]
