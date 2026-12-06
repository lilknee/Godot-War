class_name HuntSpawns
extends RefCounted













const EDGE_K: = 0.16

const APART_MIN: = 800.0
const APART_MAX: = 1300.0

const TRIES: = 72

const PLAYER_APART: = 46.0

const OPEN_R: = 9.0







const RING_K: = 0.62
const RING_TRIES: = [[0.0, 1.0], [0.08, 0.92], [-0.08, 1.06], [0.15, 0.84], [-0.15, 1.12], [0.22, 0.76], [-0.22, 0.7], 
	[0.3, 0.9], [-0.3, 0.6]]


static func teams(g: Node, rng: RandomNumberGenerator, n: int, c: Vector2, r: float) -> Array:
	var out: Array = []
	var a0: = rng.randf() * TAU
	for k in n:
		var a: = a0 + TAU * float(k) / float(maxi(n, 1)) + rng.randf_range(-0.12, 0.12)
		var at: = Vector3.INF
		for t: Array in RING_TRIES:
			var b: float = a + float(t[0])
			var d: float = r * RING_K * float(t[1])
			var q: = open_ground(g, Vector3(c.x + cos(b) * d, 0.0, c.y + sin(b) * d))
			if q != Vector3.INF:
				at = q
				break
		if at == Vector3.INF:
			var b2: float = a
			at = Vector3(c.x + cos(b2) * r * RING_K, 0.0, c.y + sin(b2) * r * RING_K)
		out.append(at)
	return out



static func sides(g: Node, rng: RandomNumberGenerator) -> Array:
	var half: = float(g.arena.half)
	var span: = half * (1.0 - EDGE_K)
	var good: Array[Vector3] = []
	for _i in TRIES:
		var p: = Vector3(rng.randf_range( - span, span), 0.0, rng.randf_range( - span, span))
		var q: = open_ground(g, p)
		if q != Vector3.INF:
			good.append(q)
	if good.size() < 2:

		var a: Vector3 = g.arena.spawns[0]
		var b: Vector3 = g.arena.spawns[1 % g.arena.spawns.size()]
		return [a, b]
	var first: Vector3 = good[rng.randi() % good.size()]
	var band: Array[Vector3] = []
	var best: = first
	var best_off: = INF
	for q in good:
		var d: = Vector2(q.x - first.x, q.z - first.z).length()
		if d >= APART_MIN and d <= APART_MAX:
			band.append(q)
		var off: = maxf(APART_MIN - d, d - APART_MAX)
		if off < best_off:
			best_off = off
			best = q
	var second: Vector3 = band[rng.randi() % band.size()] if not band.is_empty() else best
	return [first, second] if rng.randf() < 0.5 else [second, first]




static func players(g: Node, at: Vector3, n: int, mid: = Vector2.ZERO) -> Array:
	var out: Array = []
	if n <= 0:
		return out
	var inward: = Vector3(mid.x - at.x, 0.0, mid.y - at.z)
	inward = inward.normalized() if inward.length_squared() > 1.0 else Vector3.FORWARD
	var across: = Vector3( - inward.z, 0.0, inward.x)
	for k in n:
		var off: = (float(k) - float(n - 1) * 0.5) * PLAYER_APART
		var p: = at + across * off
		var q: = open_ground(g, p)
		out.append(q if q != Vector3.INF else p)
	return out




static func open_ground(g: Node, p: Vector3) -> Vector3:
	if g.map == null or not g.map.covers(p):
		return Vector3.INF
	var placed: Array[Vector3] = []
	var q: Vector3 = g._free_vehicle_spot(p, placed)
	if Vector2(q.x - p.x, q.z - p.z).length() > OPEN_R:
		return Vector3.INF
	var w = g.arena.get("water")
	if w != null and w.wet(Vector2(q.x, q.z), 12.0):
		return Vector3.INF
	if Terraces.on and Terraces.off_rock(q).distance_to(q) > 1.0:
		return Vector3.INF
	return Vector3(q.x, 0.0, q.z)
