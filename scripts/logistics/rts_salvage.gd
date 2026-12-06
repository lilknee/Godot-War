class_name RtsSalvage
extends RefCounted









const EVERY: = 6.0

const NEAR_BASE: = 180.0
const SAFE_R: = 70.0


static var _next: = {}

static var staked: = 0



static func step(w, team: int, free: Array) -> int:
	if not Salvage.on or w == null or w.game == null:
		return 0
	var now: = float(SimClock.ms()) / 1000.0
	if now < float(_next.get(team, 0.0)):
		return 0
	_next[team] = now + EVERY
	var g = w.game
	var sv: = Salvage.of(g)
	var sn = g.get("supply")
	if sv == null or sn == null or sv.busy(team):
		return 0
	var bases: Array = []
	for f in sn.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			bases.append(f)
	if bases.is_empty():
		return 0

	var diggers: Array = []
	for v in g.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == Vehicle.Kind.EXCAVATOR and v.digger != null:
			diggers.append(v)
	var sappers = null
	var eng: Array = []
	for q in free:
		if not is_instance_valid(q):
			continue
		var es: Array = []
		for m in q.alive():
			if m.body != null and m.body.cls != null and m.body.cls.kind == SoldierClass.Kind.ENGINEER\
			and not m.suspended and not m.body.downed:
				es.append(m)
		if es.size() >= 2:
			sappers = q
			eng = es
			break
	if diggers.is_empty() and eng.is_empty():
		return 0
	var intel = w.cmd.intel(team) if w.cmd != null and w.cmd.has_method(&"intel") else []
	var best = null
	var best_d: = INF
	for v in g.vehicles:
		if not Salvage.can(g, v) or sv.active(v):
			continue
		var p: Vector3 = v.global_position
		var near: = INF
		for f in bases:
			near = minf(near, p.distance_to(f.global_position))
		if near > NEAR_BASE or near >= best_d:
			continue
		if w.cmd != null and w.cmd.threat_at(intel, p, SAFE_R) >= 1.0:
			continue
		best = v
		best_d = near
	if best == null:
		return 0
	if not sv.order(best, team, -1, eng, diggers, false):
		return 0
	staked += 1
	if sappers != null:
		free.erase(sappers)
		return 1
	return 0
