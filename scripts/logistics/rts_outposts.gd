class_name RtsOutposts
extends RefCounted




















































static var on: bool = not UserArgs.args.has("--nooutpostgeneral")


static var post_log: bool = UserArgs.args.has("--postlog")
static var _why: = {}


static func _say(team: int, why: String) -> bool:
	if post_log and String(_why.get(team, "")) != why:
		_why[team] = why
		print("[posts] %s %d: %s" % [Game.TEAM_NAME[clampi(team, 0, Game.TEAM_NAME.size() - 1)], Time.get_ticks_msec() / 1000, why])
	return false


const POST_MIND: = preload("res://scripts/logistics/rts_post_mind.gd")

const GEN_STRATEGY: = preload("res://scripts/logistics/general_strategy.gd")


const FRONT_PLAN: = preload("res://scripts/logistics/rts_front_plan.gd")
const RICH: = 2.2
const MEN_FIRST: = 14
const STAKE_EVERY_MS: = 45000
const MAN_EVERY_MS: = 3000
const HOLD_REACH: = 130.0
const HOLD_MEN: = 4
const STORM_REACH: = 170.0
const STORM_MEN: = 5
const SEE_R: = 60.0
const POST_LIFE: = 600.0

const LINE_BACK: = 10.0
const LINE_BOW: = 5.0


static var _last: = {}
static var _manned: = {}

static var _posted: = {}

static var _storm: = {}

static var _seen: = {}

static var built_n: = 0
static var chained_n: = 0
static var runners_n: = 0
static var medics_n: = 0
static var posted_n: = 0
static var storm_n: = 0
static var lines_n: = 0
static var relief_n: = 0


static func reset() -> void :
	_last.clear()
	_manned.clear()
	_posted.clear()
	_storm.clear()
	_seen.clear()
	POST_MIND.reset()
	FRONT_PLAN.reset()





static func plan(eng: RtsEngineer, team: int) -> void :
	if not on or not Outpost.on or not OutpostRunners.on or eng == null or eng.net == null or eng.game == null:
		return
	var g: Node = eng.game
	_man(g, eng.net, team)

	POST_MIND.man(g, eng.net, team)

	if GEN_STRATEGY.w_of(g.get("rts_commander"), team, &"post_appetite", 1.0) <= 0.0:
		return
	var bases: Array = []
	for f in eng.net.fobs:
		if is_instance_valid(f) and f.team == team and OutpostLink.feeds(f) and f.outpost == null:
			bases.append(f)
	if bases.is_empty():
		_say(team, "no forward base standing to feed a post")
		return
	var men: = 0
	for s in g.soldiers:
		if is_instance_valid(s) and s.team == team and not s.dead and not s.downed:
			men += 1
	if men < MEN_FIRST:
		_say(team, "%d men, under %d" % [men, MEN_FIRST])
		return
	var ef: = TrenchBrush.enemy_front(g.arena, team)
	var ahead: = Vector3(ef.x, 0.0, ef.y)

	bases.sort_custom( func(a: Fob, b: Fob) -> bool:
		return a.global_position.dot(ahead) > b.global_position.dot(ahead))
	var mine: Dictionary = eng._positions.get(team, {})
	for f in bases:
		var rec: Dictionary = mine.get(f.get_instance_id(), {})
		var out: Vector3 = rec.get("out", ahead)
		if answer(eng, team, f, out if out.length_squared() > 0.01 else ahead):
			return



static func answer(eng: RtsEngineer, team: int, f: Fob, out: Vector3) -> bool:
	var g: Node = eng.game
	var net: SupplyNet = eng.net
	var now: = SimClock.ms()

	var appetite: float = GEN_STRATEGY.w_of(g.get("rts_commander"), team, &"post_appetite", 1.0)
	if appetite < 1.0 and now - int(_last.get(team, -1000000)) < int(float(STAKE_EVERY_MS) / maxf(appetite, 0.05)):
		return false
	if now - int(_last.get(team, -1000000)) < STAKE_EVERY_MS:
		return false
	var cost: = RtsSettings.cost(CommandLayer.Tool.OUTPOST)
	if net.balance(team) < cost * RICH:
		return _say(team, "bank %d under %d" % [roundi(net.balance(team)), roundi(cost * RICH)])
	if SupplyNet.manpower_enabled() and net.men(team) < 2.0:
		return _say(team, "manpower %.1f" % net.men(team))

	var mine: Array = []
	for o in Outpost.live:
		if o == null or o.game != g or o.team != team or o.ruin or o.fob == null:
			continue
		if not o.built:
			return _say(team, "a post of its own still going up")
		mine.append(o)
	var site: = Vector3.INF
	var from: Fob = null
	var chained: = false

	var plan_on: bool = FRONT_PLAN.stands(g, net, team)
	if plan_on:
		out = FRONT_PLAN.forward(g, net, team)
	_line(eng, team, f, out)
	var fed: = OutpostLink.posts_of(g, f)
	if fed < OutpostLink.PER_BASE:
		site = _site(net, g, team, f, out, fed)
		from = f
	else:
		for o in mine:
			if o.link == null or o.link.to != f or not OutpostFight.connected(o) or o.fob.ammo < 4.0:
				continue
			if OutpostLink.posts_of(g, o.fob) >= 1:
				continue
			site = _site_off(net, g, team, o, out)
			if site != Vector3.INF:
				from = o.fob
				chained = true
				break
	if site == Vector3.INF or from == null:
		return _say(team, "no ground for a post off the base at (%d,%d) (posts fed %d, plan %s)" % [roundi(f.global_position.x), roundi(f.global_position.z), fed, str(plan_on)])
	var front: = Vector2(out.x, out.z)
	front = front.normalized() if front.length_squared() > 1e-06 else Vector2(0.0, 1.0)
	if plan_on:
		var pf: Vector2 = FRONT_PLAN.post_front(g, net, team, site)
		if pf.length_squared() > 1e-06:
			front = pf
	var made = net.build_outpost(site, team, front, from)
	if made == null:
		return _say(team, "the network refused a post at (%d,%d)" % [roundi(site.x), roundi(site.z)])
	_say(team, "staked one at (%d,%d)" % [roundi(site.x), roundi(site.z)])
	_last[team] = now
	eng._count(team, "post", 1)
	built_n += 1
	if chained:
		chained_n += 1
	return true



static func _line(eng: RtsEngineer, team: int, f: Fob, out: Vector3) -> void :
	if not eng._hand_dug():
		return
	var two: Array = []
	for o in Outpost.live:
		if o != null and o.game == eng.game and o.team == team and o.link != null and o.link.to == f\
		and OutpostFight.connected(o):
			two.append(o)
	if two.size() < 2:
		return
	var key: = "op%d_line" % f.get_instance_id()
	var have: Dictionary = (eng._designs.get(team, {}) as Dictionary).get(key, {})
	if eng._finished(have):
		return
	var a: Outpost = two[0]
	var b: Outpost = two[1]
	var d: Dictionary = eng._sdesign(team, key, func() -> Array: return _draw_line(a, b, out, key))
	if have.is_empty():
		lines_n += 1
	eng._stake_sdesign(team, d, 120.0)




static func _draw_line(a: Outpost, b: Outpost, out: Vector3, key: String) -> Array:
	var pieces: Array = []
	var front: = Vector2(out.x, out.z).normalized()
	var la: = a.link.length()
	var lb: = b.link.length()
	var pa: = a.link.point(maxf(la - LINE_BACK, la * 0.5))
	var pb: = b.link.point(maxf(lb - LINE_BACK, lb * 0.5))
	if pa.distance_to(pb) < 14.0 or pa.distance_to(pb) > 150.0:
		return pieces
	var mid: = (pa + pb) * 0.5 + front * LINE_BOW
	var line: = TrenchBrush.lay_planned(PackedVector2Array([pa, mid, pb]), FrontWorks.Style.ZIGZAG, front, key, true, true)
	if line.size() < 2:
		return pieces
	pieces.append_array(TrenchBrush.cut_pieces(line, FrontWorks.Kind.FIRE, front, 1, RtsEngineer.PIECE_SECTIONS))
	var arc: = TrenchBrush.arc_of(line)
	var total: = arc[arc.size() - 1]
	for i in 2:
		var start: = TrenchBrush.point_at(line, arc, total * (0.34 + 0.32 * float(i)), 0.0)
		var pit: = start + front * RtsEngineer.PIT_OUT
		var sap: = TrenchBrush.lay_planned(PackedVector2Array([start, pit]), FrontWorks.Style.DRAWN, front, 
			key + "s%d" % i, true, true)
		if sap.size() < 2:
			continue
		pieces.append_array(TrenchBrush.cut_pieces(sap, FrontWorks.Kind.SAP, front, 0, RtsEngineer.PIECE_SECTIONS))
		pieces.append({"pts": TrenchBrush.pit_ring(pit), "kind": FrontWorks.Kind.PIT, "front": front, "ids": []})
	return pieces



static func _hot(g: Node, team: int, p: Vector3) -> bool:
	if not g.has_method("near"):
		return false
	var around: Array = g.call("near", p, 45.0)
	var foe: Soldier = null
	for x in around:
		if x == null or not is_instance_valid(x):
			continue
		var s: Soldier = x
		if s.team != team and not s.dead and not s.downed and not s.surrendered:
			foe = s
			break
	if foe == null:
		return false
	var by: Array = g.call("near", foe.global_position, SEE_R)
	for x in by:
		if x == null or not is_instance_valid(x):
			continue
		var s2: Soldier = x
		if s2.team == team and not s2.dead and not s2.downed:
			return true
	return false




static func _site(net: SupplyNet, g: Node, team: int, f: Fob, out: Vector3, k: int) -> Vector3:

	if FRONT_PLAN.stands(g, net, team):
		return FRONT_PLAN.post_site(g, net, team, f)
	var o: = Vector3(out.x, 0.0, out.z)
	if o.length_squared() < 0.01:
		return Vector3.INF
	o = o.normalized()
	var side: = 1.0 if (k == 0) == (f.get_instance_id() % 2 == 0) else -1.0
	var cands: Array = []
	for d: float in [86.0, 74.0, 98.0, 62.0, 110.0, 50.0]:
		for a: float in [0.42, 0.26, 0.6, 0.1]:
			var p: = f.global_position + o.rotated(Vector3.UP, a * side) * d
			p.y = 0.0
			if net.outpost_error(p, team) != "":
				continue
			if OutpostLink.why_not(g, p, team, f) != "":
				continue
			if _hot(g, team, p):
				continue


			if not POST_MIND.layout_on:
				return p
			cands.append(p)
	return POST_MIND.pick_site(g, o, cands)



static func _site_off(net: SupplyNet, g: Node, team: int, post: Outpost, out: Vector3) -> Vector3:

	if FRONT_PLAN.stands(g, net, team):
		return FRONT_PLAN.chain_site(g, net, team, post)
	var o: = Vector3(out.x, 0.0, out.z)
	if o.length_squared() < 0.01 or post == null or post.fob == null:
		return Vector3.INF
	o = o.normalized()
	for d: float in [70.0, 58.0, 84.0, 46.0, 98.0]:
		for a: float in [0.0, 0.22, -0.22, 0.45, -0.45]:
			var p: = post.centre + o.rotated(Vector3.UP, a) * d
			p.y = 0.0
			if net.outpost_error(p, team) != "":
				continue
			if OutpostLink.why_not(g, p, team, post.fob) != "":
				continue
			if _hot(g, team, p):
				continue
			return p
	return Vector3.INF




static func _man(g: Node, net: SupplyNet, team: int) -> void :
	var now: = SimClock.ms()
	if now - int(_manned.get(team, -1000000)) < MAN_EVERY_MS:
		return
	_manned[team] = now
	var spare: = 99.0
	if SupplyNet.manpower_enabled():
		spare = net.men(team)
	for o in Outpost.live:
		if o == null or o.game != g or o.team != team or o.ruin or o.fob == null or o.runners == null:
			continue
		var r = o.runners
		var through: bool = o.link != null and o.link.done()
		var want: = 1
		if through:
			want = 3 if spare >= 10.0 else 2
		if int(r.count()) < want and String(r.can_buy()) == "":
			if bool(r.buy()):
				runners_n += 1
			return
		if o.built and through and int(r.count()) >= 2:
			var md = r.medevacs()
			if md != null and int(md.count()) == 0 and net.balance(team) >= float(md.price()) * 3.0\
			and String(md.can_buy()) == "":
				if bool(md.buy()):
					medics_n += 1
				return





static func _see(g: Node, team: int) -> Dictionary:
	var known: Dictionary = _seen.get(team, {})
	for id in known.keys():
		var o = instance_from_id(id)
		if o == null or o.ruin or o.fob == null or o.team == team:
			known.erase(id)
	if g.has_method("near"):
		for o in Outpost.live:
			if o == null or o.game != g or o.team == team or o.ruin or o.fob == null or not o.built:
				continue
			var id: int = o.get_instance_id()
			if known.has(id):
				continue
			var around: Array = g.call("near", o.centre, SEE_R)
			for x in around:
				if x == null or not is_instance_valid(x):
					continue
				var s: Soldier = x
				if s.team == team and not s.dead and not s.downed and not s.surrendered:
					known[id] = o.centre
					break
	_seen[team] = known
	return known




static func standing(ops: RtsOps, team: int, free: Array, held: Array) -> void :
	if not on or not Outpost.on or ops == null or ops.cmd == null or ops.game == null:
		return
	var g: Node = ops.game
	var now: float = ops.cmd._now()

	var taken: = {}
	for sid in _posted.keys():
		var h: Dictionary = _posted[sid]
		var sq = instance_from_id(sid)
		var o = h.get("post")
		if sq == null or not is_instance_valid(sq) or sq.team != team and int(h.get("team", team)) == team:
			if sq == null or not is_instance_valid(sq):
				_posted.erase(sid)
			continue
		if int(h.get("team", -1)) != team:
			continue
		if sq.alive().size() < 2 or o == null or o.ruin or o.fob == null or now - float(h.since) > POST_LIFE:
			_posted.erase(sid)
			for m in sq.alive():
				m.clear_order()
			continue
		taken[o.get_instance_id()] = true
		if free.has(sq) and not held.has(sq):
			sq.cmd = Squad.Cmd.HOLD
			sq.cmd_at = o.centre
			held.append(sq)

	var storming: = false
	for sid in _storm.keys():
		var h2: Dictionary = _storm[sid]
		if int(h2.get("team", -1)) != team:
			continue
		var sq2 = instance_from_id(sid)
		var o2 = instance_from_id(int(h2.id))
		if sq2 == null or not is_instance_valid(sq2) or sq2.alive().size() < 3 or o2 == null or o2.ruin\
		or o2.fob == null or o2.team == team or now - float(h2.since) > 240.0:
			_storm.erase(sid)
			continue
		storming = true
		if free.has(sq2) and not held.has(sq2):
			sq2.cmd = Squad.Cmd.ASSAULT
			sq2.cmd_at = h2.at
			sq2.objective = h2.at
			held.append(sq2)


	var known_mine: Dictionary = _seen.get(team, {})
	POST_MIND.standing(ops, team, free, held, known_mine, _posted)
	_seen[team] = known_mine
	var left: = 0
	for sq3 in free:
		if not held.has(sq3):
			left += 1
	if left < 1:
		return

	var mine: Array = []
	for o3 in Outpost.live:
		if o3 != null and o3.game == g and o3.team == team and OutpostFight.connected(o3):
			mine.append(o3)
	for o6 in mine:
		if left < 1:
			break
		if taken.has(o6.get_instance_id()) or o6.runners == null or not bool(o6.runners.alert()):
			continue
		var aid = _nearest(free, held, o6.centre, HOLD_REACH, HOLD_MEN - 1)
		if aid == null:
			continue
		_posted[aid.get_instance_id()] = {"post": o6, "since": now, "team": team}
		taken[o6.get_instance_id()] = true
		aid.cmd = Squad.Cmd.HOLD
		aid.cmd_at = o6.centre
		ops.cmd._plan[aid.get_instance_id()] = {"task": RtsCommander.Task.COUNTER, "at": o6.centre, "since": now}
		ops.cmd._last_note[team] = "a section sent to its outpost under attack"
		held.append(aid)
		relief_n += 1
		left -= 1

	if left < 3:
		return

	var gate: Vector3 = ops.cmd._gate_of(team)
	var want = null
	var want_d: = -1.0
	for o4 in mine:
		if taken.has(o4.get_instance_id()):
			continue
		var d: float = (o4.centre as Vector3).distance_to(gate)
		if d > want_d:
			want_d = d
			want = o4
	if want != null and taken.is_empty():
		var best = _nearest(free, held, want.centre, HOLD_REACH, HOLD_MEN)
		if best != null:
			_posted[best.get_instance_id()] = {"post": want, "since": now, "team": team}
			best.cmd = Squad.Cmd.HOLD
			best.cmd_at = want.centre
			ops.cmd._plan[best.get_instance_id()] = {"task": RtsCommander.Task.GARRISON, "at": want.centre, "since": now}
			ops.cmd._last_note[team] = "a section put into its outpost"
			held.append(best)
			posted_n += 1
			left -= 1
	if left < 3 or storming:
		return

	var known: = _see(g, team)
	if known.is_empty():
		return
	var target_id: = 0
	var target_at: = Vector3.INF
	var target_d: = STORM_REACH
	for id in known:
		var at: Vector3 = known[id]
		var near: = INF
		for o5 in mine:
			near = minf(near, (o5.centre as Vector3).distance_to(at))
		for f in ops.net.fobs:
			if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
				near = minf(near, f.global_position.distance_to(at))
		if near < target_d:
			target_d = near
			target_id = int(id)
			target_at = at
	if target_id == 0:
		return
	var stormer = _nearest(free, held, target_at, STORM_REACH, STORM_MEN)
	if stormer == null:
		return
	_storm[stormer.get_instance_id()] = {"at": target_at, "since": now, "id": target_id, "team": team}
	stormer.cmd = Squad.Cmd.ASSAULT
	stormer.cmd_at = target_at
	stormer.objective = target_at
	ops.cmd._plan[stormer.get_instance_id()] = {"task": RtsCommander.Task.STORM, "at": target_at, "since": now}
	ops.cmd._last_note[team] = "a section sent to storm their outpost"
	held.append(stormer)
	storm_n += 1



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



static func words() -> String:
	return "posts built=%d chained=%d lines=%d runners=%d medevacs=%d held=%d relieved=%d stormed=%d" % [built_n, chained_n, 
		lines_n, runners_n, medics_n, posted_n, relief_n, storm_n] + POST_MIND.words() + FRONT_PLAN.words()
