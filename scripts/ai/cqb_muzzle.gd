class_name CqbMuzzle
extends RefCounted
























static var on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--oldcqbmuzzle")

const CQB_DIALS: = preload("res://scripts/ai/cqb_dials.gd")


const AHEAD: = 3.5


const DOOR_LOOK: = 7.0
const DOOR_PASS: = 0.9
const BEYOND: = 2.5


const SLICE_IN: = 1.5

const STACK_R: = 2.6
const STACK_IN: = 1.0

const RUN_TURN_DEG: = 60.0
const RUN_V: = 3.0

const CHEST: = 1.25

const EVERY: = 0.2

const LOW: = 0.6

const META: = &"cqb_muzzle"


static func _now() -> float:
	return float(SimClock.ms()) * 0.001




static func act(br: SoldierBrain, delta: float) -> bool:
	if not on or br == null:
		return false
	var s: Soldier = br.body
	if s == null or s.dead or s.downed or not s.is_moving() or s.is_prone() or s.crouch_amount > LOW:
		return false
	if s.drag_target != null or s.carrying or s.stairs != null:
		return false
	var here: Vector3 = s.global_position
	var now: float = _now()
	var held: Array = br.get_meta(META, []) as Array
	var pt: = Vector3.INF
	if held.size() == 2 and now < float(held[1]):
		pt = held[0]
	else:
		var b: BuildingGen.Building = CqbHome.building_of(br.game, here, CqbHome.AT_PAD)
		if b != null:


			pt = _threat_ahead(s, b, b.contains(here, 0.3))
		br.set_meta(META, [pt, now + EVERY])
	if pt == Vector3.INF:
		return false
	var f: = Vector3(pt.x - here.x, 0.0, pt.z - here.z)
	if f.length() < 0.6:
		return false
	var v: = Vector3(s._planar_velocity.x, 0.0, s._planar_velocity.z)
	if v.length() > RUN_V and rad_to_deg(v.angle_to(f)) > RUN_TURN_DEG:


		var fwd: Vector3 = v.normalized()
		pt = here + fwd * AHEAD
		f = fwd * AHEAD
	s.face(f.normalized())
	s.aim(Vector3(pt.x, here.y + CHEST, pt.z), delta)
	return true




static func _threat_ahead(s: Soldier, b: BuildingGen.Building, inside: bool) -> Vector3:
	var path: PackedVector3Array = s.path
	var i: int = s.path_index
	if i >= path.size():
		return Vector3.INF
	var at: Vector3 = s.global_position
	var gone: float = 0.0
	var ahead: = Vector3.INF
	while i < path.size() and gone < CQB_DIALS.muzzle_look:
		var nxt: Vector3 = path[i]
		var leg: float = Vector2(nxt.x - at.x, nxt.z - at.z).length()
		var found: PackedVector3Array = _door_on(b, at, nxt)
		if found.size() == 2:
			var door: Vector3 = found[0]
			var to_door: float = Vector2(door.x - s.global_position.x, door.z - s.global_position.z).length()
			var way: = Vector3(nxt.x - at.x, 0.0, nxt.z - at.z)
			if to_door > DOOR_PASS:

				var dn: Vector3 = found[1]
				if way.dot(dn) < 0.0:
					dn = - dn
				return door + dn * SLICE_IN
			if way.length_squared() > 0.0001:
				return door + way.normalized() * BEYOND
		if ahead == Vector3.INF and gone + leg >= AHEAD and leg > 0.001:
			var k: float = (AHEAD - gone) / leg
			ahead = at + (nxt - at) * k
		gone += leg
		at = nxt
		i += 1

	var end: Vector3 = path[path.size() - 1]
	var post: Vector3 = _door_by(b, end, s.global_position)
	if post != Vector3.INF:
		return post
	if not inside:
		return Vector3.INF
	if ahead == Vector3.INF:
		if Vector2(end.x - s.global_position.x, end.z - s.global_position.z).length() > 1.0:
			ahead = end
	return ahead




static func _door_by(b: BuildingGen.Building, end: Vector3, from: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: float = STACK_R
	for o: BuildingGen.Opening in b.openings:
		if not o.is_door:
			continue
		var d: float = Vector2(end.x - o.pos.x, end.z - o.pos.z).length()
		if d >= best_d:
			continue
		var n: = Vector2(o.normal.x, o.normal.z)
		if n.length_squared() < 0.0001:
			continue
		n = n.normalized()
		var side: float = Vector2(from.x - o.pos.x, from.z - o.pos.z).dot(n)

		if side * Vector2(end.x - o.pos.x, end.z - o.pos.z).dot(n) <= 0.0:
			continue
		if Vector2(from.x - o.pos.x, from.z - o.pos.z).length() <= d + 0.3:
			continue
		var into: float = - STACK_IN if side >= 0.0 else STACK_IN
		best_d = d
		best = Vector3(o.pos.x + n.x * into, end.y, o.pos.z + n.y * into)
	return best




static func _door_on(b: BuildingGen.Building, a: Vector3, c: Vector3) -> PackedVector3Array:
	for o: BuildingGen.Opening in b.openings:
		if not o.is_door:
			continue
		var n: = Vector2(o.normal.x, o.normal.z)
		if n.length_squared() < 0.0001:
			continue
		n = n.normalized()
		var sa: float = Vector2(a.x - o.pos.x, a.z - o.pos.z).dot(n)
		var sc: float = Vector2(c.x - o.pos.x, c.z - o.pos.z).dot(n)
		if sa * sc >= 0.0:
			continue
		var t: float = sa / (sa - sc)
		var x: Vector3 = a + (c - a) * t
		var lat: float = absf(Vector2(x.x - o.pos.x, x.z - o.pos.z).dot(Vector2( - n.y, n.x)))
		if lat <= o.width() * 0.5 + 0.3:
			var out: = PackedVector3Array()
			out.append(Vector3(o.pos.x, x.y, o.pos.z))
			out.append(Vector3(n.x, 0.0, n.y))
			return out
	return PackedVector3Array()
