class_name RoofWalk
extends RefCounted










static var off: = UserArgs.args.has("--oldroofwalk")


static var old_things: = UserArgs.args.has("--olddeckwalk")

static var things_rounded: = 0

const CLEAR: = 0.5

const OUT: = 0.7

const DECK_IN: = 0.75




static func well_of(b) -> Rect2:
	if b == null or not b.has_upper or b.stair_line.size() < 4:
		return Rect2()


	var f: Vector3 = b.stair_line[1]
	var h: Vector3 = b.stair_line[2]
	if not (b.rect as Rect2).has_point(Vector2(f.x, f.z)):
		return Rect2()
	var ax: = Vector2(h.x - f.x, h.z - f.z)
	if ax.length() < 0.1:
		return Rect2()
	ax = ax.normalized()
	var a: = Vector2(f.x, f.z) - ax * 0.9
	var e: = Vector2(h.x, h.z) + ax * 0.05
	var side: = BuildingGen.STAIR_W * 0.6 + 0.28
	var r: = Rect2(Vector2(minf(a.x, e.x), minf(a.y, e.y)), Vector2.ZERO).expand(Vector2(maxf(a.x, e.x), maxf(a.y, e.y)))
	r = r.grow_individual(0.28, side, 0.28, side) if absf(ax.x) > 0.5 else r.grow_individual(side, 0.28, side, 0.28)
	return r.grow(CLEAR)









static func across(b, from: Vector3, to: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var w: = well_of(b)
	if off or _obstacles(b).is_empty():
		out.append(to)
		return out
	var y: float = b.upper_y
	var a: = Vector2(from.x, from.z)
	var z: = Vector2(to.x, to.z)



	if not BuildingGen.old_roof_places and w.has_point(z) and to.distance_to(b.stair_head) > 0.1:
		to = clear_of_well(b, to)
		z = Vector2(to.x, to.z)

	if not old_things:
		to = clear_of_things(b, to)
		z = Vector2(to.x, to.z)

	if w.size != Vector2.ZERO and w.has_point(a):
		var o: = _out_of(w, b)
		out.append(Vector3(o.x, y, o.y))
		a = o

	var into: = w.size != Vector2.ZERO and w.has_point(z)
	var z_walk: = _out_of(w, b) if into else z
	var round_by: = _route(b, a, z_walk)
	if round_by.size() > 0 and _obstacles(b).size() > (1 if w.size != Vector2.ZERO else 0):
		if not TickCrew.phase or TickCrew.tally(&"RoofWalk.things_rounded"):
			things_rounded += 1
	for c: Vector2 in round_by:
		out.append(Vector3(c.x, y, c.y))
	if into:
		out.append(Vector3(z_walk.x, y, z_walk.y))
	out.append(to)
	return out




static func clear_of_things(b, p: Vector3) -> Vector3:
	if old_things or not (b is BuildingGen.Building) or b.deck_things.is_empty():
		return p
	var q: = Vector2(p.x, p.z)
	var deck: = _deck(b)
	var w: = well_of(b)
	for t: Rect2 in _things(b):
		var k: = t.grow(BuildingGen.MAN_R)
		if not k.has_point(q):
			continue
		const E: = 0.05
		var best: = q
		var best_d: = INF
		for c: Vector2 in [Vector2(k.position.x - E, q.y), Vector2(k.end.x + E, q.y), Vector2(q.x, k.position.y - E), 
				Vector2(q.x, k.end.y + E)]:
			if not deck.has_point(c) or (w.size != Vector2.ZERO and w.has_point(c)) or _in_thing(b, c):
				continue
			var d: = c.distance_to(q)
			if d < best_d:
				best_d = d
				best = c
		return Vector3(best.x, p.y, best.y)
	return p


static func _in_thing(b, q: Vector2) -> bool:
	for t: Rect2 in _things(b):
		if t.grow(BuildingGen.MAN_R).has_point(q):
			return true
	return false




static func _things(b) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if old_things or not (b is BuildingGen.Building):
		return out
	var deck: = _deck(b)
	var w: = well_of(b)
	for t: Rect2 in b.deck_things:
		if not t.intersects(deck) or (w.size != Vector2.ZERO and t.intersects(w)):
			continue
		out.append(t)
	return out





static func _obstacles(b) -> Array:

	if not (b is BuildingGen.Building):
		var w0: = well_of(b)
		return [] if w0.size == Vector2.ZERO else [w0]
	if b.deck_walk.is_empty():
		var obs: Array[Rect2] = []
		var w: = well_of(b)
		if w.size != Vector2.ZERO:
			obs.append(w)
		for t: Rect2 in _things(b):
			obs.append(t.grow(CLEAR))
		var deck: = _deck(b)
		var corners: Array[Vector2] = []
		for o: Rect2 in obs:
			var k: = o.grow(0.05)
			for c: Vector2 in [k.position, Vector2(k.end.x, k.position.y), k.end, Vector2(k.position.x, k.end.y)]:
				if not deck.has_point(c):
					continue
				var inside: = false
				for o2: Rect2 in obs:
					if o2.grow(-0.02).has_point(c):
						inside = true
						break
				if not inside:
					corners.append(c)
		var seen: = PackedByteArray()
		seen.resize(corners.size() * corners.size())
		b.deck_walk = [obs, corners, seen]
	return b.deck_walk[0]






static func _route(b, a: Vector2, z: Vector2) -> Array:
	var obs: Array = _obstacles(b)
	if _leg_clear(obs, a, z, a, z) or not (b is BuildingGen.Building):
		return []
	var corners: Array = b.deck_walk[1]
	var seen: PackedByteArray = b.deck_walk[2]
	var m: = corners.size()

	var n: = m + 2
	var g: = PackedFloat32Array()
	g.resize(n)
	g.fill(INF)
	var prev: = PackedInt32Array()
	prev.resize(n)
	prev.fill(-1)
	var done: = PackedByteArray()
	done.resize(n)
	g[m] = 0.0
	var open: Array[int] = [m]
	while not open.is_empty():
		var bi: = 0
		var bf: = INF
		for j in open.size():
			var f: float = g[open[j]] + _pt(corners, open[j], m, a, z).distance_to(z)
			if f < bf:
				bf = f
				bi = j
		var u: int = open[bi]
		open.remove_at(bi)
		if u == m + 1:
			break
		if done[u] == 1:
			continue
		done[u] = 1
		var pu: Vector2 = _pt(corners, u, m, a, z)
		for v in n:
			if v == u or v == m or done[v] == 1:
				continue
			var pv: Vector2 = _pt(corners, v, m, a, z)
			var nd: float = g[u] + pu.distance_to(pv)
			if nd >= g[v]:
				continue
			var ok: = false
			if u < m and v < m:
				var key: = u * m + v
				if seen[key] == 0:
					var c: = 1 if _leg_clear(obs, pu, pv, a, z) else 2
					seen[key] = c
					seen[v * m + u] = c
				ok = seen[key] == 1
			else:
				ok = _leg_clear(obs, pu, pv, a, z)
			if not ok:
				continue
			g[v] = nd
			prev[v] = u
			if not open.has(v):
				open.append(v)
	if prev[m + 1] == -1:
		return []
	var out: Array = []
	var k: int = prev[m + 1]
	while k != m and k >= 0:
		out.push_front(corners[k])
		k = prev[k]
	return out


static func _pt(corners: Array, i: int, m: int, a: Vector2, z: Vector2) -> Vector2:
	if i < m:
		return corners[i]
	return a if i == m else z








static func _leg_clear(obs: Array, p: Vector2, q: Vector2, a: Vector2, z: Vector2) -> bool:
	for o: Rect2 in obs:
		var r: Rect2 = o
		var from_a: = (p == a or q == a) and o.has_point(a)
		var to_z: = (p == z or q == z) and o.has_point(z)
		if from_a or to_z:
			r = o.grow(BuildingGen.MAN_R - 0.02 - CLEAR)
			if (from_a and r.has_point(a)) or (to_z and r.has_point(z)):
				continue
		if _hits(p, q, r):
			return false
	return true




static func _hits(a: Vector2, b: Vector2, r: Rect2) -> bool:
	var lo: = r.position + Vector2(0.02, 0.02)
	var hi: = r.end - Vector2(0.02, 0.02)
	if hi.x <= lo.x or hi.y <= lo.y:
		return false
	var t0: = 0.0
	var t1: = 1.0
	var d: = b - a
	if absf(d.x) < 1e-06:
		if a.x <= lo.x or a.x >= hi.x:
			return false
	else:
		var ta: = (lo.x - a.x) / d.x
		var tb: = (hi.x - a.x) / d.x
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
		if t0 >= t1:
			return false
	if absf(d.y) < 1e-06:
		if a.y <= lo.y or a.y >= hi.y:
			return false
	else:
		var ta: = (lo.y - a.y) / d.y
		var tb: = (hi.y - a.y) / d.y
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
		if t0 >= t1:
			return false
	return true



static func in_well(b, p: Vector3) -> bool:
	return not off and well_of(b).has_point(Vector2(p.x, p.z))




static func clear_of_well(b, p: Vector3) -> Vector3:
	var w: = well_of(b)
	var q: = Vector2(p.x, p.z)
	if off or w.size == Vector2.ZERO or not w.has_point(q):
		return p
	var deck: = _deck(b)
	const E: = 0.05
	var best: = Vector2.INF
	var best_d: = INF
	for c: Vector2 in [Vector2(w.position.x - E, q.y), Vector2(w.end.x + E, q.y), Vector2(q.x, w.position.y - E), 
			Vector2(q.x, w.end.y + E)]:
		if not deck.has_point(c):
			continue
		var d: = c.distance_to(q)
		if d < best_d:
			best_d = d
			best = c
	if best == Vector2.INF:
		best = _out_of(w, b)
	return Vector3(best.x, b.upper_y, best.y)



static func from_head(b, dest: Vector3) -> PackedVector3Array:
	return across(b, b.stair_head, dest)



static func to_head(b, from: Vector3) -> PackedVector3Array:
	return across(b, from, b.stair_head)



static func _deck(b) -> Rect2:
	var r: Rect2 = b.upper_rect if (b.upper_rect as Rect2).size != Vector2.ZERO else b.rect
	return r.grow( - DECK_IN)



static func _out_of(w: Rect2, b) -> Vector2:
	var foot: = Vector2(b.stair_line[1].x, b.stair_line[1].z)
	var head: = Vector2(b.stair_line[2].x, b.stair_line[2].z)
	var ax: = head - foot
	if absf(ax.x) >= absf(ax.y):
		return Vector2(w.end.x + OUT if ax.x > 0.0 else w.position.x - OUT, head.y)
	return Vector2(head.x, w.end.y + OUT if ax.y > 0.0 else w.position.y - OUT)







static var old_take: = UserArgs.args.has("--oldhousetake")


static func roof_slots(b, free: Callable, n: int) -> Array:
	var out: Array = []
	if old_take or b == null or not b.has_upper or b.get("block") != null or n <= 0:
		return out
	var c: = Vector2(b.centre.x, b.centre.z)
	var all: Array = []
	for p in b.upper_slots:
		if p != null and free.call(p):
			all.append(p)
	if all.is_empty():
		return out
	all.sort_custom( func(x, y): return _bearing(x.position, c) < _bearing(y.position, c))

	var taken: = {}
	var k: = mini(n, all.size())
	for i in k:
		var j: = int(floor(float(i) * float(all.size()) / float(k)))
		out.append(all[j])
		taken[j] = true
	for j in all.size():
		if not taken.has(j):
			out.append(all[j])
	return out


static func _bearing(p: Vector3, c: Vector2) -> float:
	return atan2(p.z - c.y, p.x - c.x)
