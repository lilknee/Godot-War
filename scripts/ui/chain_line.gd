class_name ChainLine
extends RefCounted










static var on: = not UserArgs.args.has("--oldchainline")




static var look_new: = not UserArgs.args.has("--oldchaingreen") and not UserArgs.args.has("--oldhud")



static func ink(live: bool, gold: Color) -> Color:
	return Color(gold, 0.8) if live else Color(0.62, 0.62, 0.66, 0.4)





static var UNDER: = Color(0.0, 0.0, 0.0, 0.55)
const DROP: = Vector3(0.0, 0.22, 0.0)



static func under(im: ImmediateMesh, pts: PackedVector3Array) -> void :
	im.surface_set_color(UNDER)
	for i in range(1, pts.size()):
		im.surface_add_vertex(pts[i - 1] - DROP)
		im.surface_add_vertex(pts[i] - DROP)



const STEP: = 3.0
const LIFT: = 0.4


static var _cache: = {}



static func points(game: Node, f: Node3D, roads: Array, target: Vector3) -> PackedVector3Array:
	var id: = f.get_instance_id()
	var hit = _cache.get(id)
	if hit != null and is_same(hit[0], roads) and int(hit[1]) == roads.size():
		return hit[2]
	var pts: = PackedVector3Array()

	pts.append(FobHouse.chain_end(f) + Vector3.UP * LIFT)
	for r in roads:
		var a: Vector2 = r.a
		var b: Vector2 = r.b
		var deck: bool = int(r.link) == RiverRoads.DECK_LINK
		var cut: = deck
		if not cut and Terraces.on and Terraces.cur != null:
			cut = not (Terraces.cur.clear_at(a) and Terraces.cur.clear_at(b) and Terraces.cur.clear_at((a + b) * 0.5))
		if pts.size() == 1 or pts[pts.size() - 1].distance_to(_at(game, a)) > 0.5:
			pts.append(_at(game, a))
		var n: = maxi(1, int(ceil(a.distance_to(b) / STEP))) if cut else 1
		for i in range(1, n + 1):
			pts.append(_at(game, a.lerp(b, float(i) / float(n))))
	pts.append(target + Vector3.UP * LIFT)
	pts = _simplify(pts)
	_cache[id] = [roads, roads.size(), pts]
	return pts




const TURN: = 0.035
static func _simplify(pts: PackedVector3Array) -> PackedVector3Array:
	if pts.size() < 3:
		return pts
	var out: = PackedVector3Array([pts[0]])
	for i in range(1, pts.size() - 1):
		var a: = out[out.size() - 1]
		var b: = pts[i]
		var c: = pts[i + 1]
		if absf(b.y - a.y) < 0.05 and absf(c.y - b.y) < 0.05:
			var u: = Vector2(b.x - a.x, b.z - a.z)
			var w: = Vector2(c.x - b.x, c.z - b.z)
			if u.length_squared() > 0.0001 and w.length_squared() > 0.0001 and absf(u.angle_to(w)) < TURN:
				continue
		out.append(b)
	out.append(pts[pts.size() - 1])
	return out



static func _at(game: Node, p: Vector2) -> Vector3:
	var q: = Vector3(p.x, 0.0, p.y)
	var y: = Terraces.y_at(q)
	if game != null and game.has_method("bridge_ride_y"):
		y = maxf(y, float(game.bridge_ride_y(q)))
	return Vector3(p.x, y + LIFT, p.y)




static func forget(id: int) -> void :
	_cache.erase(id)
