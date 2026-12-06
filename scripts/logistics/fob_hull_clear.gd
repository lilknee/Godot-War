class_name FobHullClear
extends RefCounted









static var on: bool = not UserArgs.args.has("--oldfobhull")


const REACH: = 60.0
const RING: = 2.0
const BEARINGS: = 16

const ROOM: = 0.6

const CRAWL: = 7.0

static var cleared: = 0




static func clear(game: Node, at: Vector3, rects: Array[Rect2], reach: float) -> void :
	if not on or game == null or not ("vehicles" in game) or rects.is_empty():
		return
	var map = game.get("map")
	var outline: Rect2 = rects[0]
	for q: Rect2 in rects:
		outline = outline.merge(q)
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.heli != null or not v.is_inside_tree():
			continue
		var p: = v.global_position
		if Vector2(p.x - at.x, p.z - at.z).length() > reach:
			continue
		var box: Vector3 = Vehicle.HULL[v.kind]
		if not outline.grow(box.x * 0.5).has_point(Vector2(p.x, p.z)):
			continue
		var out: = _ground(p, outline, map, Vector2(box.x, box.z).length() * 0.5 + ROOM)
		if out == Vector3.INF:
			continue
		var told: Vector3 = v.order_point() if v.has_orders() else Vector3.INF
		v.stop()
		var tw: = v.create_tween()
		tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tw.tween_property(v, "global_position", out, maxf(p.distance_to(out) / CRAWL, 0.2))
		if told != Vector3.INF:
			tw.tween_callback( func() -> void :
				if is_instance_valid(v) and not v.dead and not v.has_orders():
					v.order_to(told))
		cleared += 1



static func _ground(p: Vector3, outline: Rect2, map, rad: float) -> Vector3:
	var r: = RING
	while r <= REACH:
		for k in BEARINGS:
			var a: = TAU * float(k) / float(BEARINGS)
			var c: = Vector2(p.x + cos(a) * r, p.z + sin(a) * r)
			if outline.grow(rad).has_point(c) or not _open(c, map, rad):
				continue
			return Vector3(c.x, p.y, c.y)
		r += RING
	return Vector3.INF


static func _open(c: Vector2, map, rad: float) -> bool:
	if map == null:
		return true
	for off: Vector2 in [Vector2.ZERO, Vector2(rad, 0.0), Vector2( - rad, 0.0), Vector2(0.0, rad), Vector2(0.0, - rad)]:
		var at: = Vector3(c.x + off.x, 0.0, c.y + off.y)
		if not map.covers(at) or map.is_solid_world(at):
			return false
	return true
