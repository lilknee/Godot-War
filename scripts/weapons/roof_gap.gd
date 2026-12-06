class_name RoofGap
extends RefCounted























static var on: = not UserArgs.args.has("--olddronegap")


const REACH: = 7.5
const STEP: = 1.1

const CLEAR: = 0.42


const LOOK_UP: = 12.0
const IN_Y: = 0.7

const ABOVE: = 3.0


const FINE: = 0.37

const COST: = 6.0

const CACHE_S: = 1.0
const CACHE_MOVE: = 0.5


const LINE_UP_GAIN: = 1.6
const DESCENT: = 6.5
const IN_SPEED: = 14.0

const SETTLE: = 3.0



const OVER: = 0.7
const OUT: = 1.6

static var asks: = 0
static var ask_usec: = 0





static func find(game, space: PhysicsDirectSpaceState3D, s: Soldier) -> Array:
	if not on or game == null or game.arena == null or space == null:
		return []
	var now: = SimClock.ms()
	if s.has_meta(&"roof_gap"):
		var c: Array = s.get_meta(&"roof_gap")
		if now - int(c[0]) < int(CACHE_S * 1000.0)\
		and (c[1] as Vector3).distance_to(s.global_position) < CACHE_MOVE:
			return c[2]
	var t0: = Time.get_ticks_usec()
	var out: = _find(game, space, s)
	asks += 1
	ask_usec += Time.get_ticks_usec() - t0
	s.set_meta(&"roof_gap", [now, s.global_position, out])
	return out


static func _find(game, space: PhysicsDirectSpaceState3D, s: Soldier) -> Array:
	var b = game.arena.building_at(s.global_position)
	if b == null or b.fallen:
		return []
	var chest: = s.chest_position()
	var c: = Vector2(chest.x, chest.z)
	var pts: Array = []
	var n: = int(ceil(REACH / STEP))
	for i in range( - n, n + 1):
		for j in range( - n, n + 1):
			var p: = c + Vector2(float(i), float(j)) * STEP
			if p.distance_to(c) > REACH or not _over(b, p):
				continue
			pts.append(p)
	pts.sort_custom( func(a: Vector2, z: Vector2) -> bool: return a.distance_squared_to(c) < z.distance_squared_to(c))
	for p: Vector2 in pts:
		if not _open(space, p, chest.y, 0.0):
			continue




		var subs: Array = []
		for i in range(-1, 2):
			for j in range(-1, 2):
				subs.append(p + Vector2(float(i), float(j)) * FINE)
		subs.sort_custom( func(a: Vector2, z: Vector2) -> bool: return a.distance_squared_to(c) < z.distance_squared_to(c))
		for q: Vector2 in subs:
			if q != p and not _open(space, q, chest.y, 0.0):
				continue
			var inside: = Vector3(q.x, chest.y + IN_Y, q.y)
			if not _clear(space, inside, chest):
				continue
			if not (_open(space, q, chest.y, CLEAR) and _open(space, q, chest.y, - CLEAR)):
				continue
			return [Vector3(q.x, _roof_line(space, q, chest.y) + ABOVE, q.y), inside]
	return []



static func _over(b, p: Vector2) -> bool:
	for w: Rect2 in b.wings:
		if w.grow(0.3).has_point(p):
			return true
	return false





static func _open(space: PhysicsDirectSpaceState3D, p: Vector2, y: float, off: float) -> bool:
	var offs: Array = [Vector2.ZERO] if off == 0.0 else [Vector2(off, 0.0), Vector2(0.0, off)]
	for o: Vector2 in offs:
		var q: = PhysicsRayQueryParameters3D.create(
			Vector3(p.x + o.x, y + LOOK_UP, p.y + o.y), 
			Vector3(p.x + o.x, y + IN_Y - 0.2, p.y + o.y), 
			Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
		q.collide_with_areas = false
		if not space.intersect_ray(q).is_empty():
			return false
	return true



static func _clear(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> bool:
	var q: = PhysicsRayQueryParameters3D.create(a, b, Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
	q.collide_with_areas = false
	return space.intersect_ray(q).is_empty()




static func _roof_line(space: PhysicsDirectSpaceState3D, p: Vector2, y: float) -> float:
	var top: = y + 2.2
	for o: Vector2 in [Vector2(1.5, 0.0), Vector2(-1.5, 0.0), Vector2(0.0, 1.5), Vector2(0.0, -1.5)]:
		var q: = PhysicsRayQueryParameters3D.create(
			Vector3(p.x + o.x, y + LOOK_UP, p.y + o.y), 
			Vector3(p.x + o.x, y, p.y + o.y), Soldier.LAYER_ROOF | Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		var h: = space.intersect_ray(q)
		if not h.is_empty():
			top = maxf(top, (h.position as Vector3).y)
	return top







static func steer(pos: Vector3, way: Array, aim: Vector3, down: bool) -> Array:
	var up: Vector3 = way[0]
	var inside: Vector3 = way[1]
	var flat: = Vector2(up.x - pos.x, up.z - pos.z)
	if pos.y > inside.y + 0.35:
		var f: = flat.length()
		if down and f > OUT:
			down = false
		elif not down and f <= OVER:
			down = true
		if down:
			return [Vector3(flat.x, 0.0, flat.y) * 4.0 + Vector3.DOWN * DESCENT, true]





		var speed: = clampf(f * LINE_UP_GAIN, 2.5, FPVDrone.DIVE_SPEED)
		var h: = Vector3(flat.x, 0.0, flat.y).normalized() * speed if f > 0.01 else Vector3.ZERO
		h *= 1.0 - 0.8 * clampf((up.y - pos.y) / 3.0, 0.0, 1.0)
		return [h + Vector3.UP * clampf((up.y - pos.y) * 2.0, - SETTLE, 9.0), false]

	var to: = aim - pos
	return [to.normalized() * IN_SPEED if to.length_squared() > 0.0001 else Vector3.ZERO, down]
