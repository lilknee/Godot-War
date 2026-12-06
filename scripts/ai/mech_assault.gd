extends RefCounted









































static var on: = UserArgs.args.has("--mechsquads") and not UserArgs.args.has("--nomechassault")


const SWING: = deg_to_rad(55.0)
const ARC: = 9

const MARGIN: = 14.0

const THREATS: = 4
const THREAT_NEAR: = 140.0

const EYE: = 1.45
const HULL_MID: = 1.3

const SBF_SIDE: = 24.0



const STEP: = 6.0
const AHEAD: = 9.0
const BREAK: = 30.0

const OPEN_COVER: = 3
const LANE: = 10.0

static var drops: = 0
static var covered_drops: = 0
static var shields: = 0
static var supports: = 0



static func standoff() -> float:
	return maxf(SoldierBrain.ARMOUR_SHOT_RANGE + MARGIN, 
		SoldierBrain.SIGHT_RANGE * SoldierClass.reach_scale + 6.0)




static func threats(sq, at: Vector3) -> Array:
	var pts: Array = []
	if sq == null or not is_instance_valid(sq):
		return pts
	for id in sq.known:
		var p: Vector3 = (sq.known[id] as Dictionary).get("pos", Vector3.INF)
		if p != Vector3.INF and Vector2(p.x - at.x, p.z - at.z).length() < THREAT_NEAR:
			pts.append(p)
	for p: Vector3 in sq.armour_positions():
		if Vector2(p.x - at.x, p.z - at.z).length() < THREAT_NEAR:
			pts.append(p)
	pts.sort_custom( func(a: Vector3, b: Vector3) -> bool:
		return Vector2(a.x - at.x, a.z - at.z).length_squared() < Vector2(b.x - at.x, b.z - at.z).length_squared())
	if pts.size() > THREATS:
		pts.resize(THREATS)
	return pts



static func centre_of(pts: Array) -> Vector3:
	if pts.is_empty():
		return Vector3.INF
	var c: = Vector3.ZERO
	for p: Vector3 in pts:
		c += p
	return Vector3(c.x / float(pts.size()), 0.0, c.z / float(pts.size()))






static func drop_point(game: Node, from: Vector3, at: Vector3, pts: Array) -> Vector3:
	if not on or game == null or pts.is_empty():
		return Vector3.INF
	var t: = centre_of(pts)
	var back: = Vector3(from.x - t.x, 0.0, from.z - t.z)
	var r0: = standoff()
	if back.length() <= r0 + 4.0:
		return Vector3.INF
	back = back.normalized()
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var best: = Vector3.INF
	var best_s: = - INF
	var hid_best: = 0.0
	for i in ARC:
		var ang: = lerpf( - SWING, SWING, float(i) / float(ARC - 1))
		for rr in [r0, r0 + 14.0]:
			var p: Vector3 = t + back.rotated(Vector3.UP, ang) * float(rr)
			p.y = 0.0
			if not _ground_ok(game, p):
				continue
			var hid: = hidden(space, p, pts)
			var s: = hid * 10.0 - absf(ang) * 1.6 - p.distance_to(from) / 40.0
			if s > best_s:
				best_s = s
				best = p
				hid_best = hid
	if best == Vector3.INF:
		return Vector3.INF
	drops += 1
	if hid_best >= 0.99:
		covered_drops += 1
	return _free(game, best)



static func hidden(space: PhysicsDirectSpaceState3D, p: Vector3, pts: Array) -> float:
	if pts.is_empty():
		return 1.0
	var n: = 0
	for e: Vector3 in pts:
		var q: = PhysicsRayQueryParameters3D.create(Vector3(e.x, EYE, e.z), Vector3(p.x, HULL_MID, p.z), 
			Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		var hit: = space.intersect_ray(q)

		if not hit.is_empty() and Vector3(hit.position).distance_to(Vector3(p.x, HULL_MID, p.z)) > 2.5:
			n += 1
	return float(n) / float(pts.size())





static func support_post(game: Node, drop: Vector3, pts: Array, side: = 0.0) -> Vector3:
	if not on or game == null or pts.is_empty():
		return Vector3.INF
	var t: = centre_of(pts)
	var back: = Vector3(drop.x - t.x, 0.0, drop.z - t.z)
	if back.length() < 1.0:
		return Vector3.INF
	back = back.normalized()
	var perp: = Vector3( - back.z, 0.0, back.x)
	var r0: = maxf(standoff(), Vector2(drop.x - t.x, drop.z - t.z).length())
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var best: = Vector3.INF
	var best_s: = - INF
	for sd in ([side] if side != 0.0 else [1.0, -1.0]):
		for k in [1.0, 0.6, 1.4]:
			var p: Vector3 = t + back * r0 + perp * float(sd) * SBF_SIDE * float(k)
			p.y = 0.0
			if not _ground_ok(game, p):
				continue
			var sees: = 1.0 - hidden(space, p, pts)
			var s: = sees * 10.0 - p.distance_to(drop) / 30.0
			if s > best_s:
				best_s = s
				best = p
	supports += 1 if best != Vector3.INF else 0
	return _free(game, best) if best != Vector3.INF else Vector3.INF




static func open_ground(game: Node, team: int, a: Vector3, b: Vector3) -> bool:
	var cover = game.get("cover") if game != null else null
	if cover == null:
		return true
	var seen: = {}
	for k in 4:
		var p: = a.lerp(b, (float(k) + 0.5) / 4.0)
		for cp in cover.near(p, LANE, team):
			if cp != null and cp.get("carrier") == null:
				seen[cp.get_instance_id()] = true
				if seen.size() >= OPEN_COVER:
					return false
	return true






static func shield_point(sq, v: Vehicle, t: Vector3) -> Vector3:
	if not on or sq == null or v == null or t == Vector3.INF:
		return Vector3.INF
	var lead: = Vector3.INF
	var lead_d: = INF
	for m in sq.alive():
		if m.body == null or m.body.downed or m.body.carrier != null:
			continue
		var d: = Vector2(m.body.global_position.x - t.x, m.body.global_position.z - t.z).length()
		if d < lead_d:
			lead_d = d
			lead = m.body.global_position
	if lead == Vector3.INF:
		return Vector3.INF
	var hp: = v.global_position
	var hd: = Vector2(hp.x - t.x, hp.z - t.z).length()
	if hd <= BREAK + 2.0:
		return Vector3.INF

	if lead_d - hd > AHEAD:
		return Vector3.INF
	var to: = Vector3(t.x - hp.x, 0.0, t.z - hp.z).normalized()
	var p: = hp + to * minf(STEP, hd - BREAK)
	p.y = 0.0
	shields += 1
	return p


static func _ground_ok(game: Node, p: Vector3) -> bool:
	var map = game.get("map")
	if map != null and (map.is_solid_world(p) or map.is_vehicle_blocked(p)):
		return false
	var arena = game.get("arena")
	var w = arena.get("water") if arena != null else null
	if w != null and w.wet(Vector2(p.x, p.z), 3.0):
		return false
	return true


static func _free(game: Node, p: Vector3) -> Vector3:
	var map = game.get("map")
	if map != null and map.covers(p) and map.is_vehicle_blocked(p):
		p = map.nearest_free_vehicle(p)
	return Vector3(p.x, 0.0, p.z)
