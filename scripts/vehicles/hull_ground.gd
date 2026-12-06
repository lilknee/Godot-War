extends RefCounted
















static var old: bool = UserArgs.args.has("--oldhullspot")



const PAD: = 4.2

const PASSES: = 6







static func out_of_buildings(g, at: Vector3) -> Vector3:
	if old or g == null:
		return at
	var arena = g.get("arena")
	var mp = g.get("map")
	if arena == null or not is_instance_valid(arena):
		return at
	for _pass in PASSES:
		var b = arena.building_at(at, PAD)
		if b == null:
			return at
		var exits: Array[Vector3] = []
		for q in _past_edges(b, at):
			if mp != null:
				var f: Vector3 = mp.nearest_free_vehicle(q)
				q = Vector3(f.x, at.y, f.z)
			exits.append(q)
		var tight: = Vector3.INF
		for q in exits:
			if arena.building_at(q, PAD) == null:
				return q
			if tight == Vector3.INF and arena.building_at(q, 1.0) == null:
				tight = q
		if tight != Vector3.INF:
			return tight
		at = exits[0]
	return at



static func in_building(g, at: Vector3, pad: = 0.0) -> bool:
	var arena = g.get("arena") if g != null else null
	return arena != null and is_instance_valid(arena) and arena.building_at(at, pad) != null




static func _past_edges(b, at: Vector3) -> Array[Vector3]:
	var r: Rect2 = (b.rect as Rect2).grow(PAD + 0.6)
	var x: = at.x
	var z: = at.z
	var ways: = [[x - r.position.x, Vector3(r.position.x, at.y, z)], 
		[r.end.x - x, Vector3(r.end.x, at.y, z)], 
		[z - r.position.y, Vector3(x, at.y, r.position.y)], 
		[r.end.y - z, Vector3(x, at.y, r.end.y)]]
	ways.sort_custom( func(a, c): return float(a[0]) < float(c[0]))
	var out: Array[Vector3] = []
	for w in ways:
		out.append(w[1])
	return out
