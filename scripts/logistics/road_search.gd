class_name RoadSearch
extends RefCounted






















const CELL: = 20.0


class Grid:

	var cells: = {}
	var rects: = 0



static func grid_of(bx: PackedFloat64Array) -> Grid:
	var g: = Grid.new()
	var n: = bx.size() / 4
	g.rects = n
	for i in n:
		var cx0: = int(floor(bx[i * 4] / CELL))
		var cx1: = int(floor(bx[i * 4 + 1] / CELL))
		var cy0: = int(floor(bx[i * 4 + 2] / CELL))
		var cy1: = int(floor(bx[i * 4 + 3] / CELL))
		for cx in range(cx0, cx1 + 1):
			for cy in range(cy0, cy1 + 1):
				var key: = (cx + 32768) * 65536 + (cy + 32768)

				var l: PackedInt32Array = g.cells.get(key, PackedInt32Array())
				l.append(i)
				g.cells[key] = l
	return g



static func _hit_one(k: int, bx: PackedFloat64Array, fx: float, fy: float, dx: float, dy: float, 
		flat_x: bool, flat_y: bool) -> bool:
	var x0: = bx[k]
	var x1: = bx[k + 1]
	var y0: = bx[k + 2]
	var y1: = bx[k + 3]
	var enter: = 0.0
	var leave: = 1.0
	if flat_x:
		if fx < x0 or fx > x1:
			return false
	else:
		var a: = (x0 - fx) / dx
		var b: = (x1 - fx) / dx
		enter = maxf(enter, minf(a, b))
		leave = minf(leave, maxf(a, b))
		if enter > leave:
			return false
	if flat_y:
		if fy < y0 or fy > y1:
			return false
	else:
		var a: = (y0 - fy) / dy
		var b: = (y1 - fy) / dy
		enter = maxf(enter, minf(a, b))
		leave = minf(leave, maxf(a, b))
		if enter > leave:
			return false
	return true








const REACH: = 0.01

static func hits(from: Vector2, to: Vector2, bx: PackedFloat64Array, g: Grid) -> bool:
	var d: = to - from
	var dx: float = d.x
	var dy: float = d.y
	var fx: float = from.x
	var fy: float = from.y
	var flat_x: = absf(dx) < 1e-06
	var flat_y: = absf(dy) < 1e-06
	var tx: float = to.x
	var ty: float = to.y


	if not from.is_finite() or not to.is_finite():
		return true
	if g == null or absf(tx - fx) > CELL * 4096.0 or absf(ty - fy) > CELL * 4096.0:
		var k: = 0
		var n: = bx.size()
		while k < n:
			if _hit_one(k, bx, fx, fy, dx, dy, flat_x, flat_y):
				return true
			k += 4
		return false
	var lo_x: = minf(fx, tx)
	var hi_x: = maxf(fx, tx)
	var cx0: = int(floor(lo_x / CELL))
	var cx1: = int(floor(hi_x / CELL))
	var cy0: = int(floor((minf(fy, ty) - REACH) / CELL))
	var cy1: = int(floor((maxf(fy, ty) + REACH) / CELL))
	var cells: Dictionary = g.cells
	if flat_x or cx0 == cx1:
		for cx in range(cx0, cx1 + 1):
			for cy in range(cy0, cy1 + 1):
				var l = cells.get((cx + 32768) * 65536 + (cy + 32768))
				if l == null:
					continue
				for i: int in (l as PackedInt32Array):
					if _hit_one(i * 4, bx, fx, fy, dx, dy, flat_x, flat_y):
						return true
		return false

	var step: = 1 if tx >= fx else -1
	var cx: = cx0 if step > 0 else cx1
	var last: = cx1 if step > 0 else cx0
	var slope: = dy / dx
	while true:
		var xa: = maxf(float(cx) * CELL, lo_x)
		var xb: = minf(float(cx + 1) * CELL, hi_x)
		var ya: = fy + (xa - fx) * slope
		var yb: = fy + (xb - fx) * slope
		var ry0: = maxi(int(floor((minf(ya, yb) - REACH) / CELL)), cy0)
		var ry1: = mini(int(floor((maxf(ya, yb) + REACH) / CELL)), cy1)
		for cy in range(ry0, ry1 + 1):
			var l = cells.get((cx + 32768) * 65536 + (cy + 32768))
			if l == null:
				continue
			for i: int in (l as PackedInt32Array):
				if _hit_one(i * 4, bx, fx, fy, dx, dy, flat_x, flat_y):
					return true
		if cx == last:
			break
		cx += step
	return false



static func inside_any(p: Vector2, houses: Array, g: Grid) -> bool:
	var l = g.cells.get((int(floor(float(p.x) / CELL)) + 32768) * 65536 + (int(floor(float(p.y) / CELL)) + 32768))
	if l == null:
		return false
	for i: int in (l as PackedInt32Array):
		if (houses[i] as Rect2).has_point(p):
			return true
	return false



class Heap:
	var k: = PackedFloat64Array()
	var p: = PackedInt64Array()
	var v: = PackedInt32Array()
	var n: = 0
	var out_k: = 0.0
	var out_p: = 0
	var out_v: = 0

	func push(cost: float, place: int, what: int) -> void :
		if n >= k.size():
			var grow: = maxi(64, k.size())
			k.resize(k.size() + grow)
			p.resize(p.size() + grow)
			v.resize(v.size() + grow)
		var i: = n
		n += 1
		while i > 0:
			var up: = (i - 1) >> 1
			var uk: = k[up]
			if uk < cost or (uk == cost and p[up] <= place):
				break
			k[i] = uk
			p[i] = p[up]
			v[i] = v[up]
			i = up
		k[i] = cost
		p[i] = place
		v[i] = what

	func pop() -> void :
		out_k = k[0]
		out_p = p[0]
		out_v = v[0]
		n -= 1
		if n <= 0:
			return
		var cost: = k[n]
		var place: = p[n]
		var what: = v[n]
		var i: = 0
		while true:
			var c: = i * 2 + 1
			if c >= n:
				break
			if c + 1 < n and (k[c + 1] < k[c] or (k[c + 1] == k[c] and p[c + 1] < p[c])):
				c += 1
			var ck: = k[c]
			if cost < ck or (cost == ck and place <= p[c]):
				break
			k[i] = ck
			p[i] = p[c]
			v[i] = v[c]
			i = c
		k[i] = cost
		p[i] = place
		v[i] = what






static func way(pts: PackedVector2Array, adj: Array, starts: Array, ends: Array, from: Vector2, to: Vector2, 
		bx: PackedFloat64Array, g: Grid, road_join: float, road_k: float, guard_max: int = 6000) -> Array:
	if not from.is_finite() or not to.is_finite():
		nowhere += 1
		return [PackedVector2Array(), INF]
	var box: = Rect2(from, Vector2.ZERO).expand(to).grow(road_join)
	var n: = pts.size()
	var cost: = PackedFloat64Array()
	cost.resize(n)
	cost.fill(INF)
	var prev: = PackedInt32Array()
	prev.resize(n)
	prev.fill(-1)
	var done: = PackedByteArray()
	done.resize(n)

	var first: = PackedInt32Array()
	first.resize(n)
	first.fill(-1)
	var later: = {}
	var heap: = Heap.new()
	var seq: = 0
	for s in starts:
		var sv: = int(s[0])
		cost[sv] = float(s[1])
		prev[sv] = -1
		if first[sv] < 0:
			first[sv] = seq
		else:
			if not later.has(sv):
				later[sv] = PackedInt32Array()
			var ls: PackedInt32Array = later[sv]
			ls.append(seq)
			later[sv] = ls
		seq += 1
		heap.push(cost[sv], first[sv], sv)
	var end_cost: = {}
	for e in ends:
		end_cost[int(e[0])] = float(e[1])
	var best_total: = INF
	var best_end: = -1
	var guard: = 0
	while guard < guard_max:


		var got: = false
		var v: = -1
		while heap.n > 0:
			heap.pop()
			v = heap.out_v
			if v < 0:
				got = true
				break
			if done[v] == 0 and heap.out_k == cost[v]:
				got = true
				break
		if not got:
			break
		guard += 1
		if v < 0:
			continue
		done[v] = 1
		var cv: = cost[v]
		if later.has(v):
			for lp: int in (later[v] as PackedInt32Array):
				heap.push(cv, lp, -1)
		if cv >= best_total:
			break
		if end_cost.has(v) and cv + float(end_cost[v]) < best_total:
			best_total = cv + float(end_cost[v])
			best_end = v
		for e in adj[v]:
			var j: int = e[0]
			if done[j] != 0 or not box.has_point(pts[j]):
				continue
			var c: = cv + float(e[1]) * road_k
			if c >= cost[j]:
				continue
			if hits(pts[v], pts[j], bx, g):
				continue
			cost[j] = c
			prev[j] = v
			if first[j] < 0:
				first[j] = seq
			else:
				if not later.has(j):
					later[j] = PackedInt32Array()
				var lj: PackedInt32Array = later[j]
				lj.append(seq)
				later[j] = lj
			seq += 1
			heap.push(c, first[j], j)
	if best_end < 0:
		return [PackedVector2Array(), INF]
	var chain: = PackedVector2Array()
	var at: = best_end
	while at >= 0:
		chain.append(pts[at])
		at = prev[at]
	chain.reverse()
	return [chain, best_total]























const BOUNDS: = [[1.02, 6.0], [1.06, 14.0], [1.15, 30.0], [1.4, 60.0], [2.0, 120.0]]
const MARGIN: = 0.25

static var stat_taken: = 0
static var stat_legs: = 0
static var stat_tries: = 0
static var stat_nodes: = 0






const MEMO_MAX: = 48

static var nowhere: = 0
static var memo_on: = true
static var memo_hits: = 0
static var _memo: = {}
static var _memo_lock: = Mutex.new()


static func across(from: Vector2, to: Vector2, houses: Array, bx: PackedFloat64Array) -> Array:




	if not from.is_finite() or not to.is_finite():
		nowhere += 1
		return [false, PackedVector2Array()]
	var key: = hash(from) ^ (hash(to) * 31) ^ (bx.size() * 131)
	if memo_on:
		_memo_lock.lock()
		var m = _memo.get(key)
		_memo_lock.unlock()
		if m != null and (m[0] as Vector2) == from and (m[1] as Vector2) == to and (m[2] as PackedFloat64Array) == bx:
			memo_hits += 1
			return [bool(m[3]), (m[4] as PackedVector2Array).duplicate()]
	var r: = _across(from, to, houses, bx)
	if memo_on:
		_memo_lock.lock()
		if _memo.size() >= MEMO_MAX:
			_memo.clear()
		_memo[key] = [from, to, bx, bool(r[0]), (r[1] as PackedVector2Array).duplicate()]
		_memo_lock.unlock()
	return r


static func _across(from: Vector2, to: Vector2, houses: Array, bx: PackedFloat64Array) -> Array:
	var g: = grid_of(bx)
	stat_taken = 0
	stat_legs = 0
	stat_tries = 0
	stat_nodes = 0
	if not hits(from, to, bx, g):
		return [true, PackedVector2Array([to])]

	if inside_any(from, houses, g) or inside_any(to, houses, g):
		return [false, PackedVector2Array()]
	var corners: = PackedVector2Array()
	for rect: Rect2 in houses:
		var r: = rect.grow(0.35)
		for p: Vector2 in [r.position, Vector2(r.end.x, r.position.y), 
				r.end, Vector2(r.position.x, r.end.y)]:
			if not inside_any(p, houses, g):
				corners.append(p)
	var straight: = from.distance_to(to)
	for k in BOUNDS.size() + 1:
		stat_tries += 1
		var bound: = INF
		if k < BOUNDS.size():
			bound = straight * float(BOUNDS[k][0]) + float(BOUNDS[k][1])
		var r: Array = _across_lazy(from, to, corners, bx, g, bound)
		if bool(r[0]):
			return [true, r[1]]
	return [false, PackedVector2Array()]



static func _across_lazy(from: Vector2, to: Vector2, corners: PackedVector2Array, bx: PackedFloat64Array, 
		g: Grid, bound: float) -> Array:
	var pts: = PackedVector2Array([from, to])
	if is_inf(bound):
		pts.append_array(corners)
	else:
		for p: Vector2 in corners:
			if from.distance_to(p) + p.distance_to(to) <= bound + MARGIN:
				pts.append(p)
	var count: = pts.size()
	stat_nodes = count
	var limit: = bound + MARGIN

	var ahead: = PackedFloat32Array()
	var taken_at: = PackedFloat32Array()
	var offer: = PackedFloat32Array()
	var offer_by: = PackedInt32Array()
	var previous: = PackedInt32Array()
	var done: = PackedByteArray()
	ahead.resize(count)
	taken_at.resize(count)
	taken_at.fill(INF)
	offer.resize(count)
	offer.fill(INF)
	offer_by.resize(count)
	offer_by.fill(-1)
	previous.resize(count)
	previous.fill(-1)
	done.resize(count)
	for i in count:
		ahead[i] = pts[i].distance_to(to)
	var taken: = PackedInt32Array()
	var blocked: = {}
	var heap: = Heap.new()
	offer[0] = 0.0
	heap.push(float(offer[0]) + float(ahead[0]), 0, 0)
	var found: = false
	while heap.n > 0:
		heap.pop()
		var m: = heap.out_v


		if done[m] != 0 or heap.out_k != float(offer[m]) + float(ahead[m]):
			continue
		var by: = offer_by[m]
		if by >= 0:
			stat_legs += 1
			if hits(pts[by], pts[m], bx, g):
				blocked[by * count + m] = true

				var best: = INF
				var best_by: = -1
				var pm: = pts[m]
				for s in taken:
					var c: = float(taken_at[s]) + pts[s].distance_to(pm)
					if c < best and not blocked.has(s * count + m):
						best = c
						best_by = s
				if best_by >= 0 and best + float(ahead[m]) <= limit:
					offer[m] = best
					offer_by[m] = best_by
					heap.push(float(offer[m]) + float(ahead[m]), m, m)
				else:
					offer[m] = INF
					offer_by[m] = -1
				continue
		done[m] = 1
		taken_at[m] = offer[m]
		previous[m] = by
		taken.append(m)
		stat_taken += 1
		if m == 1:
			found = true
			break
		var at: = pts[m]
		var here: = float(taken_at[m])
		for i in range(1, count):
			if done[i] != 0:
				continue
			var c: = here + at.distance_to(pts[i])
			if c >= float(offer[i]) or c + float(ahead[i]) > limit:
				continue
			offer[i] = c
			offer_by[i] = m
			heap.push(float(offer[i]) + float(ahead[i]), i, i)
	if not found:
		return [false, PackedVector2Array(), INF]
	var out: = PackedVector2Array()
	var at1: = 1
	while at1 > 0:
		out.append(pts[at1])
		at1 = previous[at1]
	out.reverse()
	return [true, out, float(taken_at[1])]
