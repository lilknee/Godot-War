class_name WallReach
extends RefCounted



































static var enabled: = not UserArgs.args.has("--nowallreach")


const REACH: = Vector2(2.2, 3.4)

const THREAT_MIN: = 4.0


const LEVEL: = 0.8

static var asked: = 0
static var taken: = 0
static var kept: = 0
static var none: = 0
static var by_kind: = {}

static var usec_total: = 0
static var usec_worst: = 0

static var rejected: = {}


static func _rej(k: String) -> void :
	TickCrew.count(rejected, k)




static func find(b: SoldierBrain, threat: Vector3, reach: float) -> CoverPoint:
	if b.cover == null or not b.cover.has_method("near"):
		return null
	if threat == Vector3.INF:
		_rej("no bearing")
		return null
	var s: Soldier = b.body
	var here: = s.global_position
	if Vector2(threat.x - here.x, threat.z - here.z).length() < THREAT_MIN:
		_rej("fire too close")
		return null
	var best: CoverPoint = null
	var best_d: = reach
	for p in b.cover.near(here, reach, s.team):
		if p == null or p == b.cp or p.carrier != null or not p.is_valid():
			continue
		if p.reserved_by != null and p.reserved_by != s:
			_rej("taken")
			continue
		if p.kind == CoverPoint.Kind.TRENCH or p.low or p.upper or p.window:
			_rej("dug, a window, a floor")
			continue
		if p.owner_team >= 0 and p.owner_team != s.team:
			_rej("theirs")
			continue

		if b.storey_veto(p):
			_rej("another storey")
			continue
		var d: = here.distance_to(p.position)
		if p.is_tree():


			p.orient(threat)
			d = Vector2(p.anchor.x - here.x, p.anchor.z - here.z).length() - p.trunk_r
		if absf(p.position.y - here.y) > LEVEL:
			_rej("another level")
			continue
		if d >= best_d:
			_rej("out of reach")
			continue
		if not hides(b, p, threat):
			_rej("seen from it")
			continue
		if not p.is_tree() and b.map != null and not b.map.walk_clear(here, p.position):
			_rej("no clear walk")
			continue

		if b.direct_on and (p.position.distance_to(b.order_at) >= b.order_radius
				or not SoldierBrain.DIRECT.wall_serves(b, p)):
			_rej("off his post")
			continue
		best = p
		best_d = d
	if best == null:
		_rej("nothing in the ring")
	return best








static func hides(b: SoldierBrain, p: CoverPoint, threat: Vector3) -> bool:
	if p == null or threat == Vector3.INF:
		return false
	return b._peek_hides(p, threat)







static func take(b: SoldierBrain, threat: Vector3, reach: float) -> bool:
	if not enabled:
		return false
	if not TickCrew.phase or TickCrew.tally(&"WallReach.asked"):
		asked += 1
	var t0: = Time.get_ticks_usec()
	var s: Soldier = b.body
	if b.cp != null and b.cp.carrier == null and b.state == SoldierBrain.State.MOVE_TO_COVER\
	and s.global_position.distance_to(b.cp.position) <= reach:
		if not TickCrew.phase or TickCrew.tally(&"WallReach.kept"):
			kept += 1
		_cost(t0)
		return true
	var p: = find(b, threat, reach)
	_cost(t0)
	if p == null:
		if not TickCrew.phase or TickCrew.tally(&"WallReach.none"):
			none += 1
		return false
	b._why = "wall-reach"
	b._take(p)
	if SoldierBrain.order_fights and b._order_fight():
		b._bound_cp = p
	b._path_to(p.position, Soldier.RUN_SPEED)
	b._cover_cd = SoldierBrain.COVER_COMMIT
	b._goto(SoldierBrain.State.MOVE_TO_COVER)
	if not TickCrew.phase or TickCrew.tally(&"WallReach.taken"):
		taken += 1
	var k: = "tree" if p.is_tree() else ("low" if p.kind == CoverPoint.Kind.LOW
		else ("corner" if p.lean_axis != Vector3.ZERO else "high"))
	TickCrew.count(by_kind, k)
	return true


static func _cost(t0: int) -> void :
	var us: = Time.get_ticks_usec() - t0
	if not TickCrew.phase or TickCrew.tally(&"WallReach.usec_total", us):
		usec_total += us
	if not TickCrew.phase:
		usec_worst = maxi(usec_worst, us)




static func census_line() -> String:
	var parts: = []
	for k in by_kind:
		parts.append("%s %d" % [k, by_kind[k]])
	var why: = []
	for k in rejected:
		why.append("%s %d" % [k, rejected[k]])
	return "reach[%d/%d kept %d none %d%s; cost %d us in all, worst %d; passed over: %s]" % [
		taken, asked, kept, none, (": " + " ".join(parts)) if not parts.is_empty() else "", 
		usec_total, usec_worst, ", ".join(why)]
