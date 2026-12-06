class_name TrenchFit
extends RefCounted






























static var old: bool = UserArgs.args.has("--oldtrenchfit")


const CELL: = 1.0

const WINDOW: = 16.0


const LONGER_K: = 2.4
const LONGER_M: = 26.0




const PREVIEW_ASKS: = 500


const CLEAR: = 0.3
const LEG_CLEAR: = 0.08


const END_MOVE: = 7.0

const MERGE: = 6.0

const ROUND_FROM: = 2.0


const DAMP_PAD: = 3.5
const DAMP_RAMP: = 3.0


const OVER_NEAR: = 1.0
const OVER_SHARE: = 0.8

const ASK_GRAIN: = 8.0





class Ground:
	var runs: TrenchRuns
	var net: TrenchNet
	var team: = 0


	var _cells: = {}
	var _stamp: = Vector2i(-1, -1)


	var _asked: = {}
	var misses: = 0

	func _init(n: TrenchNet, side: int) -> void :
		net = n
		runs = n.runs
		team = side

	func refresh() -> void :
		var st: = Vector2i(net.works.size(), net._stroke_next)
		if st == _stamp:
			return
		_stamp = st
		_cells.clear()
		for id: int in net.strokes:
			var s: TrenchNet.Stroke = net.strokes[id]
			if s.team != team:
				continue
			var hw: = TrenchBrush.width_of(s.kind) * 0.5
			if not TrenchBrush.is_line(s.kind):
				if net.works.has(TrenchNet.section_key(id, 0)):
					var c: = s.mid(0)
					_file(c, c, hw, TrenchNet.section_key(id, 0))
				continue
			for k in s.spans.size():
				var key: = TrenchNet.section_key(id, k)
				if not net.works.has(key):
					continue
				var pts: = TrenchBrush.piece(s.line, s.arc, s.spans[k].x, s.spans[k].y)
				for i in pts.size() - 1:
					_file(pts[i], pts[i + 1], hw, key)



	func _file(a: Vector2, b: Vector2, hw: float, key: Vector2i) -> void :
		var rec: = [a, b, hw, key]
		var pad: = TrenchRuns.BAND + hw
		var lo: = Vector2i(floori((minf(a.x, b.x) - pad) / 4.0), floori((minf(a.y, b.y) - pad) / 4.0))
		var hi: = Vector2i(floori((maxf(a.x, b.x) + pad) / 4.0), floori((maxf(a.y, b.y) + pad) / 4.0))
		for cz in range(lo.y, hi.y + 1):
			for cx in range(lo.x, hi.x + 1):
				var k: = Vector2i(cx, cz)
				if not _cells.has(k):
					_cells[k] = []
				(_cells[k] as Array).append(rec)



	func blocked_at(w: Vector3, r: float) -> bool:


		var k: = Vector3i(roundi(w.x * ASK_GRAIN), roundi(w.z * ASK_GRAIN), roundi(r * 50.0))
		var was = _asked.get(k)
		if was != null:
			return was
		misses += 1
		var b: bool = net.blocked_at(w, r)
		_asked[k] = b
		return b




	func staked_near(p: Vector2, reach: float) -> Vector2i:
		refresh()
		var best: = TrenchNet.NONE
		var best_d: = reach
		var list = _cells.get(Vector2i(floori(p.x / 4.0), floori(p.y / 4.0)))
		if list == null:
			return best
		for rec: Array in list:
			var d: = FrontWorks._seg_dist(p, rec[0], rec[1]) - float(rec[2]) * 0.5
			if d < best_d:
				best_d = d
				best = rec[3]
		return best



	func staked_sdf(x: float, z: float) -> float:
		var best: = TrenchRuns.BAND
		var list = _cells.get(Vector2i(floori(x / 4.0), floori(z / 4.0)))
		if list == null:
			return best
		var p: = Vector2(x, z)
		for rec: Array in list:
			var d: = FrontWorks._seg_dist(p, rec[0], rec[1]) - float(rec[2])
			if d < best:
				best = d
		return best

	func sdf(x: float, z: float) -> float:
		var d: = runs.sdf(x, z)
		return d if _cells.is_empty() else minf(d, staked_sdf(x, z))

	func normal_at(x: float, z: float) -> Vector2:
		var e: = TrenchRuns.RES * 0.5
		var g: = Vector2(sdf(x + e, z) - sdf(x - e, z), sdf(x, z + e) - sdf(x, z - e))
		return g.normalized() if g.length_squared() > 1e-10 else Vector2.ZERO



	func ridge_point(p: Vector2, reach: float) -> Vector2:
		var dug: = runs.sdf(p.x, p.y)
		var st: = staked_sdf(p.x, p.y)
		if minf(dug, st) >= reach:
			return Vector2.INF
		if dug <= st:
			return runs.ridge_point(p, reach)

		var best: = Vector2.INF
		var best_d: = INF
		var list = _cells.get(Vector2i(floori(p.x / 4.0), floori(p.y / 4.0)))
		if list == null:
			return best
		for rec: Array in list:
			var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, rec[0], rec[1])
			var d: = q.distance_squared_to(p)
			if d < best_d:
				best_d = d
				best = q
		return best


var net: TrenchNet
var runs: TrenchRuns
var ground: Ground
var kind: = FrontWorks.Kind.FIRE
var half: = 0.0
var hw: = 0.0


var _memo: = {}
var _memo_stamp: = -1


var _ways: = {}

var last_ms: = {}
var passes: = 0

var _asks: = -1

var out_of_asks: = false


func _init(n: TrenchNet, side: = 0) -> void :
	net = n
	runs = n.runs
	ground = Ground.new(n, side)
	half = n.half



func begin() -> void :
	_memo.clear()
	_ways.clear()
	ground._asked.clear()
	ground._stamp = Vector2i(-1, -1)


func _ground_stamp() -> int:
	var a = net.game.get("arena") if net.game != null else null
	var boxes: = 0
	var b: = 0
	if a != null:
		boxes = (a.boxes as Array).size()
		var bl = a.get("buildings")
		b = (bl as Array).size() if bl != null else 0
		var w = a.get("way")
		if w != null:
			boxes += (w.segs as Array).size() * 7919
	return hash([boxes, b, net.carves.size(), net.holes.size(), kind, ground._stamp])




func _clear_at(p: Vector2, extra: float) -> bool:
	if absf(p.x) > half - TrenchBrush.EDGE or absf(p.y) > half - TrenchBrush.EDGE:
		return false
	return not ground.blocked_at(Vector3(p.x, 0.0, p.y), hw + 0.15 + extra)



func _band_at(p: Vector2) -> bool:
	var d: = ground.sdf(p.x, p.y)
	return d > hw - 0.3 and d - hw < TrenchBrush.EARTH



func _cell_ok(c: Vector2i) -> bool:
	var was = _memo.get(c)
	if was != null:
		return was
	if _asks == 0:
		out_of_asks = true
		return false
	if _asks > 0:
		_asks -= 1
	var p: = Vector2(float(c.x) + 0.5, float(c.y) + 0.5) * CELL
	var ok: = _clear_at(p, CLEAR) and not _band_at(p)
	_memo[c] = ok
	return ok


static func _cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / CELL), floori(p.y / CELL))


static func _centre(c: Vector2i) -> Vector2:
	return Vector2(float(c.x) + 0.5, float(c.y) + 0.5) * CELL






func _search(a: Vector2, b: Vector2, along: PackedVector2Array) -> PackedVector2Array:
	var key: = Vector4i(roundi(a.x * 2.0), roundi(a.y * 2.0), roundi(b.x * 2.0), roundi(b.y * 2.0))
	var known = _ways.get(key)
	if known != null:
		var kept: PackedVector2Array = known
		if kept.is_empty():
			return kept
		var out: = kept.duplicate()
		out[0] = a
		out[out.size() - 1] = b
		return out
	var way: = _search_now(a, b, along)

	if not out_of_asks:
		_ways[key] = way
	return way


func _search_now(a: Vector2, b: Vector2, along: PackedVector2Array) -> PackedVector2Array:
	var box: = Rect2(a, Vector2.ZERO).expand(b)
	for q in along:
		box = box.expand(q)
	box = box.grow(WINDOW)
	var s: = _cell_of(a)
	var t: = _cell_of(b)
	var chord: = a.distance_to(b)
	var limit: = maxf(chord * LONGER_K, chord + LONGER_M)
	var g: = {s: 0.0}
	var came: = {}
	var closed: = {}
	var hk: = PackedFloat32Array([chord])
	var hv: Array[Vector2i] = [s]
	var nb: = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), 
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
	var found: = false


	var free_r: = 3.0
	while not hv.is_empty():
		var u: Vector2i = hv[0]
		var last: = hv.size() - 1
		hk[0] = hk[last]
		hv[0] = hv[last]
		hk.resize(last)
		hv.resize(last)
		var i: = 0
		while true:
			var l: = i * 2 + 1
			if l >= last:
				break
			var m: = l
			if l + 1 < last and hk[l + 1] < hk[l]:
				m = l + 1
			if hk[i] <= hk[m]:
				break
			var tk: = hk[i]
			hk[i] = hk[m]
			hk[m] = tk
			var tv: Vector2i = hv[i]
			hv[i] = hv[m]
			hv[m] = tv
			i = m
		if closed.has(u):
			continue
		if u == t:
			found = true
			break
		closed[u] = true
		var gu: float = g[u]
		var up: = _centre(u)
		for d: Vector2i in nb:
			var v: Vector2i = u + d
			if closed.has(v):
				continue
			var vp: = _centre(v)
			if not box.has_point(vp):
				continue
			var near_end: = vp.distance_to(a) < free_r or vp.distance_to(b) < free_r
			if v != t:
				if near_end:
					if not _clear_at(vp, CLEAR):
						continue
				elif not _cell_ok(v):
					continue
			var step: = up.distance_to(vp)

			if d.x != 0 and d.y != 0:
				if not _cell_ok(Vector2i(u.x + d.x, u.y)) and not near_end:
					continue
				if not _cell_ok(Vector2i(u.x, u.y + d.y)) and not near_end:
					continue
			var stray: = FrontWorks._seg_dist(vp, a, b)
			var ng: = gu + step * (1.0 + 0.035 * stray)
			if ng > limit * 1.6:
				continue
			if ng < float(g.get(v, INF)):
				g[v] = ng
				came[v] = u
				hk.append(ng + vp.distance_to(b))
				hv.append(v)
				var j: = hv.size() - 1
				while j > 0:
					var p: = (j - 1) >> 1
					if hk[p] <= hk[j]:
						break
					var tk2: = hk[p]
					hk[p] = hk[j]
					hk[j] = tk2
					var tv2: Vector2i = hv[p]
					hv[p] = hv[j]
					hv[j] = tv2
					j = p
	if not found:
		return PackedVector2Array()
	var cells: Array[Vector2i] = [t]
	var c: = t
	while c != s:
		c = came[c]
		cells.append(c)
	cells.reverse()
	var path: = PackedVector2Array([a])
	for k in range(1, cells.size() - 1):
		path.append(_centre(cells[k]))
	path.append(b)
	path = _pull(path)
	if TrenchBrush.length_of(path) > limit:
		return PackedVector2Array()
	return path




func _pull(path: PackedVector2Array) -> PackedVector2Array:
	if path.size() < 3:
		return path
	var out: = PackedVector2Array([path[0]])
	var i: = 0
	while i < path.size() - 1:
		var j: = path.size() - 1
		while j > i + 1 and not _leg_clear(path[i], path[j]):
			j -= 1
		out.append(path[j])
		i = j
	return out


func _leg_clear(a: Vector2, b: Vector2) -> bool:
	var n: = maxi(1, int(ceil(a.distance_to(b) / 0.5)))
	for k in range(1, n):
		var p: = a.lerp(b, float(k) / float(n))
		if not _clear_at(p, LEG_CLEAR):
			return false
		if _band_at(p) and p.distance_to(a) > 2.5 and p.distance_to(b) > 2.5:
			return false
	return true





func _free_near(p: Vector2, reach: float, toward: Vector2) -> Vector2:
	if _clear_at(p, CLEAR):
		return p
	var best: = Vector2.INF
	var best_c: = INF
	var r: = 1.0
	while r <= reach:
		for k in 10:
			var a: = TAU * float(k) / 10.0
			var q: = p + Vector2(cos(a), sin(a)) * r
			var cost: = r + q.distance_to(toward)
			if cost < best_c and _clear_at(q, CLEAR):
				best = q
				best_c = cost
		r += 1.0
	return best






func _route(pts: PackedVector2Array, bad: PackedByteArray, keep_ends: Vector2i) -> PackedVector2Array:
	var n: = pts.size()
	if n < 2:
		return pts
	var runs_bad: Array[Vector2i] = []
	var i: = 0
	while i < n:
		if bad[i] == 0:
			i += 1
			continue
		var j: = i
		while j + 1 < n and bad[j + 1] != 0:
			j += 1
		if not runs_bad.is_empty():
			var prev: Vector2i = runs_bad[runs_bad.size() - 1]
			if pts[prev.y].distance_to(pts[i]) < MERGE:
				runs_bad[runs_bad.size() - 1] = Vector2i(prev.x, j)
				i = j + 1
				continue
		runs_bad.append(Vector2i(i, j))
		i = j + 1
	if runs_bad.is_empty():
		return pts
	var out: = PackedVector2Array()
	var at: = 0
	for r: Vector2i in runs_bad:

		var ia: = r.x - 1
		while ia > at and ia > 0 and pts[ia].distance_to(pts[r.x]) < ROUND_FROM:
			ia -= 1
		var ib: = r.y + 1
		while ib < n - 1 and pts[ib].distance_to(pts[r.y]) < ROUND_FROM:
			ib += 1
		var a: = pts[ia] if ia >= 0 else Vector2.INF
		var b: = pts[ib] if ib < n else Vector2.INF
		if ia < 0 and keep_ends.x == 0:
			a = _free_near(pts[0], END_MOVE, b if b != Vector2.INF else pts[n - 1])
		if ib >= n and keep_ends.y == 0:
			b = _free_near(pts[n - 1], END_MOVE, a if a != Vector2.INF else pts[0])
		var stretch: = pts.slice(r.x, r.y + 1)
		var way: = PackedVector2Array()
		if a != Vector2.INF and b != Vector2.INF:
			way = _search(a, b, stretch)
		if way.is_empty():

			for k in range(at, mini(r.y + 1, n)):
				out.append(pts[k])
			at = mini(r.y + 1, n)
			continue
		for k in range(at, maxi(ia, 0)):
			out.append(pts[k])
		for q in way:
			if out.is_empty() or out[out.size() - 1].distance_to(q) > 0.05:
				out.append(q)
		at = mini(ib + 1, n)
	for k in range(at, n):
		if out.is_empty() or out[out.size() - 1].distance_to(pts[k]) > 0.05:
			out.append(pts[k])
	return out





func _bad_of(pts: PackedVector2Array, eased_a: bool, eased_b: bool) -> PackedByteArray:
	var n: = pts.size()
	var out: = PackedByteArray()
	out.resize(n)
	var arc: = TrenchBrush.arc_of(pts)
	var total: float = arc[n - 1] if n > 0 else 0.0
	var near: = TrenchBrush.TAPER + TrenchBrush.SNAP
	for i in n:
		var p: = pts[i]
		if not _clear_at(p, 0.0):
			out[i] = 1
			continue
		if (eased_a and arc[i] < near) or (eased_b and total - arc[i] < near):
			continue
		var d: = ground.sdf(p.x, p.y)
		if d > hw - 0.3 and d - hw < TrenchBrush.EARTH:
			var t: = (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var g: = ground.normal_at(p.x, p.y)
			if g == Vector2.ZERO or absf(t.dot(g)) < 0.5:
				out[i] = 1
	return out




func why_at(p: Vector2, flag: int) -> String:
	match flag:
		TrenchBrush.Bad.EDGE:
			return "MAP EDGE"
		TrenchBrush.Bad.SELF:
			return "TOO TIGHT"
		TrenchBrush.Bad.BLADE:
			return "TOO CLOSE"
		TrenchBrush.Bad.ALONG:
			return ""
	var r: = hw + 0.15
	var w: = Vector3(p.x, 0.0, p.y)
	for h: Rect2 in net.holes:
		if h.grow(r).has_point(p):
			return "WATER"
	if net.game == null or net.game.get("arena") == null:
		return "BLOCKED"
	var a = net.game.arena
	if net._on_way(w, r):
		return "ROAD"
	if net._on_point(w, r):
		return "CAPTURE POINT"
	if net._carve_near(w, r):
		return "PIT"
	if Terraces.on and Terraces.rock_near(w, r):
		return "ROCK"
	if a.has_method("building_at") and a.building_at(w) != null:
		return "HOUSE"
	if a.has_method("building_at") and a.building_at(w, r + 0.6) != null:
		return "HOUSE"
	var net_game = net.game
	if net_game.get("supply") != null:
		for f in net_game.supply.fobs:
			if is_instance_valid(f) and (f.global_position as Vector3).distance_to(w) < Fob.PAD:
				return "BASE"
	return "BLOCKED"








func fit(raw: PackedVector2Array, style: int, front: Vector2, in_kind: int, preview: = false) -> Dictionary:
	kind = in_kind
	hw = TrenchBrush.width_of(kind) * 0.5
	ground.refresh()
	var st: = _ground_stamp()
	if st != _memo_stamp:
		_memo_stamp = st
		_memo.clear()
		_ways.clear()
		ground._asked.clear()
	_asks = PREVIEW_ASKS if preview else -1
	out_of_asks = false
	var clamped: = raw.duplicate()
	var lim: = half - TrenchBrush.EDGE - 0.2
	for i in clamped.size():
		clamped[i] = Vector2(clampf(clamped[i].x, - lim, lim), clampf(clamped[i].y, - lim, lim))
	var t0: = Time.get_ticks_usec()
	var miss0: = ground.misses
	passes = 0
	var made: = TrenchBrush.prepare(clamped, ground)
	made.flags = PackedByteArray()
	made.keep = PackedByteArray()
	made.lines = []
	made.gaps = []
	made.done = true
	if not bool(made.ok):
		return made
	var stroke: PackedVector2Array = made.stroke
	var ea: bool = made.snap_a != Vector2.INF
	var eb: bool = made.snap_b != Vector2.INF
	var ring: bool = made.ring
	var rng: = TrenchBrush.seeded(stroke)
	var t1: = Time.get_ticks_usec()



	if _over_a_channel(clamped):
		made.line = TrenchBrush.lay_line(stroke, style, front, rng, made.snap_a, made.snap_b)
		made.dense = TrenchBrush.dense(made.line)
		var fl: = PackedByteArray()
		fl.resize((made.dense as PackedVector2Array).size())
		fl.fill(TrenchBrush.Bad.ALONG)
		made.flags = fl
		var kp: = PackedByteArray()
		kp.resize(fl.size())
		made.keep = kp
		return made

	var bad_s: = _bad_of(stroke, ea, eb)
	if _any(bad_s):
		var routed: = _route(stroke, bad_s, Vector2i(1 if ea else 0, 1 if eb else 0))
		routed = TrenchBrush.resample(routed, TrenchBrush.STEP)
		if routed.size() >= 2:
			stroke = routed
			made.stroke = stroke
	var t2: = Time.get_ticks_usec()
	var seed_state: = rng.state
	var line: = TrenchBrush.lay_line(stroke, style, front, rng, made.snap_a, made.snap_b)
	var t3: = Time.get_ticks_usec()



	var laid: = {"line": line, "ea": ea, "eb": eb}
	_settle(laid)
	if not TrenchBrush.all_ok(laid.flags) and style != FrontWorks.Style.DRAWN:
		var zones: = _damp_zones(stroke, laid.dense, laid.flags)
		if not zones.is_empty():
			var again_rng: = RandomNumberGenerator.new()
			again_rng.seed = rng.seed
			again_rng.state = seed_state
			laid.line = TrenchBrush.lay_line(stroke, style, front, again_rng, made.snap_a, made.snap_b, 
				_damper.bind(zones))
			_settle(laid)
	line = laid.line
	var dense: PackedVector2Array = laid.dense
	var flags: PackedByteArray = laid.flags
	var t4: = Time.get_ticks_usec()
	made.line = line
	made.dense = dense
	made.flags = flags
	_pieces(made, dense, flags, ea, eb)
	made.done = not out_of_asks
	last_ms = {"prepare": (t1 - t0) * 0.001, "route": (t2 - t1) * 0.001, "lay": (t3 - t2) * 0.001, 
		"check": (t4 - t3) * 0.001, "pieces": (Time.get_ticks_usec() - t4) * 0.001, 
		"misses": ground.misses - miss0, "points": dense.size(), "passes": passes}

	made.ring = ring and (made.lines as Array).size() == 1
	return made






const PLANNED_ASKS: = 300


static func planned(pts: PackedVector2Array, dense: PackedVector2Array, flags: PackedByteArray, 
		in_kind: int, n: TrenchNet, keep_a: = true, keep_b: = true) -> PackedVector2Array:
	if old or n == null or n.runs == null or dense.size() < 2 or flags.size() != dense.size():
		return PackedVector2Array()
	var bad: = _refusals(flags)
	if not _any(bad):
		return PackedVector2Array()
	var f: = TrenchFit.new(n, -1)
	f.kind = in_kind
	f.hw = TrenchBrush.width_of(in_kind) * 0.5
	f.ground.refresh()
	f._asks = PLANNED_ASKS
	var again: = f._route(dense, bad, Vector2i(1 if keep_a else 0, 1 if keep_b else 0))
	if again.size() < 2 or again == dense:
		return PackedVector2Array()
	return CommandLayer._corners(again)



func _settle(laid: Dictionary) -> void :
	var ea: bool = laid.ea
	var eb: bool = laid.eb
	var keep_ends: = Vector2i(1 if ea else 0, 1 if eb else 0)
	var dense: = TrenchBrush.dense(laid.line)
	var flags: = TrenchBrush.check_line(dense, kind, ground, ground, half, ea, eb)
	passes += 1
	var was: = INF
	for _pass in 2:
		var bad: = _refusals(flags)
		var now_bad: = float(bad.count(1))


		if now_bad == 0.0 or now_bad >= was:
			break
		was = now_bad
		var again: = _route(dense, bad, keep_ends)
		if again.size() < 2 or again == dense:
			break
		laid.line = CommandLayer._corners(again)
		dense = TrenchBrush.dense(laid.line)
		flags = TrenchBrush.check_line(dense, kind, ground, ground, half, ea, eb)
		passes += 1
	laid.dense = dense
	laid.flags = flags





func _damp_zones(stroke: PackedVector2Array, dense: PackedVector2Array, flags: PackedByteArray) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var arc: = TrenchBrush.arc_of(stroke)
	var i: = 0
	var n: = dense.size()
	while i < n:
		if flags[i] == TrenchBrush.Bad.OK or flags[i] == TrenchBrush.Bad.ALONG:
			i += 1
			continue

		var p: = dense[i]
		var best: = 0.0
		var best_d: = INF
		var best_k: = 0
		for k in stroke.size():
			var d: = stroke[k].distance_squared_to(p)
			if d < best_d:
				best_d = d
				best = arc[k]
				best_k = k


		if not _clear_at(stroke[best_k], 0.0):
			i += 2
			continue
		if not out.is_empty() and best - DAMP_PAD <= out[out.size() - 1].y:
			out[out.size() - 1].y = maxf(out[out.size() - 1].y, best + DAMP_PAD)
		else:
			out.append(Vector2(best - DAMP_PAD, best + DAMP_PAD))

		i += 2
	return out




func _damper(d: float, zones: PackedVector2Array) -> float:
	var k: = 1.0
	for z in zones:
		if d >= z.x and d <= z.y:
			return 0.0
		var off: = z.x - d if d < z.x else d - z.y
		if off < DAMP_RAMP:
			k = minf(k, off / DAMP_RAMP)
	return k



func _over_a_channel(raw: PackedVector2Array) -> bool:
	var n: = raw.size()
	if n < 4:
		return false
	var total: = (n + 1) / 2
	var far_max: = int(float(total) * (1.0 - OVER_SHARE))
	var far: = 0
	var i: = 0
	while i < n:
		if ground.sdf(raw[i].x, raw[i].y) >= OVER_NEAR:
			far += 1

			if far > far_max:
				return false
		i += 2
	return true





static func _refusals(flags: PackedByteArray) -> PackedByteArray:
	var out: = PackedByteArray()
	out.resize(flags.size())
	for i in flags.size():
		var f: int = flags[i]
		out[i] = 1 if f == TrenchBrush.Bad.BUILT or f == TrenchBrush.Bad.EDGE or f == TrenchBrush.Bad.BLADE else 0
	return out


static func _any(a: PackedByteArray) -> bool:
	for v in a:
		if v != 0:
			return true
	return false




func _pieces(made: Dictionary, dense: PackedVector2Array, flags: PackedByteArray, ea: bool, eb: bool) -> void :
	var n: = dense.size()
	var keep: = PackedByteArray()
	keep.resize(n)
	made.keep = keep
	if n < 2:
		return
	var lines: Array = made.lines
	if TrenchBrush.all_ok(flags):
		keep.fill(1)
		made.keep = keep
		lines.append(made.line)
		return
	var last: = n - 1
	for r: Vector2i in TrenchBrush.ok_runs(flags, dense):


		var a: = r.x
		var b: = r.y
		var joined_a: = a > 0 and flags[a - 1] == TrenchBrush.Bad.ALONG
		var joined_b: = b < last and flags[b + 1] == TrenchBrush.Bad.ALONG
		if joined_a:
			a = maxi(a - 3, 0)
		if joined_b:
			b = mini(b + 3, last)
		_take(dense, a, b, (ea and a == 0) or joined_a, (eb and b == last) or joined_b, 1, lines, keep)
	made.keep = keep


	var gaps: Array = made.gaps
	var i: = 0
	while i < n:
		if keep[i] == 1:
			i += 1
			continue
		var j: = i
		while j + 1 < n and keep[j + 1] == 0:
			j += 1
		var mid: = (i + j) / 2
		var f: int = flags[mid]
		if f == TrenchBrush.Bad.OK:

			for k in range(i, j + 1):
				if flags[k] != TrenchBrush.Bad.OK:
					f = flags[k]
					mid = k
					break
		if f != TrenchBrush.Bad.ALONG and f != TrenchBrush.Bad.OK:
			gaps.append({"at": dense[mid], "why": why_at(dense[mid], f), "a": i, "b": j})
		i = j + 1


func _take(dense: PackedVector2Array, a: int, b: int, ea: bool, eb: bool, tries: int, 
		lines: Array, keep: PackedByteArray) -> void :
	var piece: = dense.slice(a, b + 1)
	var flags: = TrenchBrush.check_line(piece, kind, ground, ground, half, ea, eb)
	if TrenchBrush.all_ok(flags):
		lines.append(CommandLayer._corners(piece))
		for i in range(a, b + 1):
			keep[i] = 1
		return
	if tries <= 0:
		return
	var tail: = piece.size() - 1
	for r: Vector2i in TrenchBrush.ok_runs(flags, piece):
		_take(dense, a + r.x, a + r.y, ea and r.x == 0, eb and r.y == tail, tries - 1, lines, keep)
