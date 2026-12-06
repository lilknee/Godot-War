class_name ConquestSites
extends RefCounted






























const APART: = 120.0
const OFF_START: = 160.0

const HOME_HALF: = 400.0

const HOME_OUT: = 0.3
const HOME_ACROSS: = 0.12



static func compass(v: Vector2) -> String:
	var ns: = "NORTH" if v.y < 0.0 else "SOUTH"
	var ew: = "WEST" if v.x < 0.0 else "EAST"

	if minf(absf(v.x), absf(v.y)) > 0.5 * maxf(absf(v.x), absf(v.y)):
		return ns + ew
	return ns if absf(v.y) >= absf(v.x) else ew






static func front_want(p: OneMapPlan) -> Array:
	var want: Array = []
	var f = FrontStage.front
	var starts: = _starts(p)


	if InfantryCity.active():
		want = InfantryCity.flag_rows(p, p.city_sector)
		if starts.size() == 2:
			want = trim(want, func(r: Array) -> Vector2: return r[0] as Vector2, starts[0], starts[1], 
				RtsConquest.flags_wanted())
		_letter(want, starts)
		return want
	if CityAssault.on:


		var pts: = p.assault_points()
		for i in pts.size():
			var q: Vector2 = pts[i]
			var w: = "CITY SQUARE" if q.length() < 30.0 else "CITY " + compass(q)
			want.append([q, "", p.city_sector, 0 if i < 3 else -1, w])
	elif DesertMap.on:
		want.append([p.square_at, "", p.city_sector, 0, "CITY SQUARE"])
	else:

		var city: = p.front_points()
		for i in mini(city.size(), 3):
			var q: Vector2 = city[i]
			var w: = "CITY SQUARE" if q.distance_to(p.square_at) < 12.0 else "CITY " + compass(q)
			want.append([q, "", p.city_sector, 0, w])
	if not CityAssault.on:
		for k in p.stamps.size():
			var st: Array = p.stamps[k]
			var v: VillagePlan = st[0]
			var name: = ""
			if f != null and int(st[2]) >= 0 and int(st[2]) < f.sectors.size():
				name = String(f.sectors[int(st[2])].town).to_upper()
			want.append([v.square_at + (st[1] as Vector2), "", int(st[2]), 1 + k, name])


	if DesertMap.on and not CityAssault.on and starts.size() == 2:
		for e: Array in _extras(p, starts, want):

			want.append([e[0], "", p.city_sector, -1, String(e[1]), true])

	if starts.size() == 2:
		want = trim(want, func(r: Array) -> Vector2: return r[0] as Vector2, starts[0], starts[1], 
			RtsConquest.flags_wanted())
	_letter(want, starts)
	return want



static func _starts(p: OneMapPlan) -> Array:
	var f = FrontStage.front
	if f == null or FrontStage.sector < 0:
		return []
	var c: Vector2 = f.sectors[FrontStage.sector].centre
	return [(f.depots[0] as Vector2) - c, (f.depots[1] as Vector2) - c]



static func _clear(p: OneMapPlan, q: Vector2, starts: Array, taken: Array) -> bool:
	var lim: = p.half - OneMapFlags.EDGE_IN - 20.0
	if absf(q.x) > lim or absf(q.y) > lim:
		return false
	for s: Vector2 in starts:
		if q.distance_to(s) < OFF_START:
			return false

	for t: Vector2 in taken:
		if q.distance_to(t) < APART + OneMapFlags.SLIDE:
			return false
	return true



static func _off_way(starts: Array, side: int, q: Vector2) -> float:
	var s: Vector2 = starts[side]
	return q.distance_to(Geometry2D.get_closest_point_to_segment(q, s, Vector2.ZERO))



static func _ours(starts: Array, side: int, q: Vector2) -> bool:
	return q.distance_to(starts[side]) < q.distance_to(starts[1 - side])



const W_BRIDGE: = 1.3
const W_PASS: = 1.15
const W_HILL: = 0.75
const W_HAMLET: = 0.6






static func _extras(p: OneMapPlan, starts: Array, want: Array) -> Array:
	var taken: Array = []
	var home: = [0.0, 0.0]
	for w: Array in want:
		var q: Vector2 = w[0]
		taken.append(q)

		if int(w[3]) == 0:
			continue
		var d0: = q.distance_to(starts[0])
		var d1: = q.distance_to(starts[1])
		if d0 < d1:
			home[0] += d0
		else:
			home[1] += d1
	var c0: = _cands(p, starts, 0, taken)
	var c1: = _cands(p, starts, 1, taken)
	var best: Array = []
	var best_s: = - INF
	for a: Array in c0 + [[]]:
		for b: Array in c1 + [[]]:
			if a.is_empty() and b.is_empty():
				continue
			if not a.is_empty() and not b.is_empty() and (a[0] as Vector2).distance_to(b[0]) < APART:
				continue
			var s: = 0.0
			var walk: = [float(home[0]), float(home[1])]
			for k in 2:
				var e: Array = a if k == 0 else b
				if e.is_empty():
					s -= 2.0
					continue
				s += float(e[2]) - _off_way(starts, k, e[0]) / 400.0
				walk[k] += (e[0] as Vector2).distance_to(starts[k])
			s -= absf(float(walk[0]) - float(walk[1])) / 600.0
			if s > best_s:
				best_s = s
				best = [a, b]
	var out: Array = []
	for e: Array in best:
		if not e.is_empty():
			out.append([e[0], e[1]])
	if UserArgs.args.has("--log"):
		var desc: = func(c: Array) -> String:
			var t: = ""
			for e: Array in c:
				t += " %s(%d,%d)%.2f" % [String(e[1]).split(" ")[1], roundi((e[0] as Vector2).x), roundi((e[0] as Vector2).y), 
					float(e[2])]
			return t
		print("[conquest] extras: walks %.0f / %.0f; side 0:%s; side 1:%s" % [float(home[0]), float(home[1]), 
			desc.call(c0), desc.call(c1)])
	return out



static func _cands(p: OneMapPlan, starts: Array, side: int, taken: Array) -> Array:
	var out: Array = []
	var ts: TerraceSet = p.terraces


	if DesertRiver.on and p.water != null:
		for x: Array in DesertRiverBattle.next_crossings:
			var at: Vector2 = x[0]
			var flow: Vector2 = (x[1] as Vector2).normalized() if (x[1] is Vector2) else Vector2.ZERO
			if flow == Vector2.ZERO or not _ours(starts, side, at):
				continue
			var dir: = Vector2( - flow.y, flow.x)
			var way: = dir if (at + dir).length() > (at - dir).length() else - dir
			var q: = at
			var dry: = false
			for k in 40:
				q = at + way * float(k) * 2.0
				if p.water.clear(q, CapturePost.FOOT_R + 6.0):
					dry = true
					break
			if not dry:
				continue
			q += way * 10.0
			if _clear(p, q, starts, taken):
				out.append([q, compass(at) + " BRIDGE", W_BRIDGE])
	if ts == null:
		return out


	for ps: Dictionary in ts.passes:
		var mid: Vector2 = ps.at
		var hw: = float(ps.get("hw", 0.0))
		var tng: Vector2 = (ps.get("along", Vector2.ZERO) as Vector2).normalized()
		var offs: Array = [0.0]
		if hw > 60.0 and tng != Vector2.ZERO:
			offs.append_array([hw * 0.45, - hw * 0.45, hw - 30.0, 30.0 - hw])
		for o: float in offs:
			var at: Vector2 = mid + tng * o
			if _ours(starts, side, at) and _clear(p, at, starts, taken):
				out.append([at, compass(mid) + " PASS", W_PASS - absf(o) / maxf(hw, 1.0) * 0.2])


	for r in ts.ramps:
		if r.terrace < 0 or r.terrace >= ts.terraces.size():
			continue
		var t = ts.terraces[r.terrace]
		if int(t.level) != 1:
			continue
		var at: Vector2 = r.mouth - (r.axis as Vector2) * 14.0
		if _ours(starts, side, at) and _clear(p, at, starts, taken):
			var big: = clampf(sqrt((t.bounds as Rect2).get_area()) / 250.0, 0.0, 0.3)
			out.append([at, compass(at) + " HILL", W_HILL + big])

	for h in ts.hamlets:
		if int(h.top) >= 0:
			continue
		var at: Vector2 = h.centre
		if _ours(starts, side, at) and _clear(p, at, starts, taken):
			out.append([at, compass(at) + " HAMLET", W_HAMLET])
	return out






const MID_LEAN: = 0.12








static func trim(rows: Array, pos_of: Callable, s0: Vector2, s1: Vector2, n: int) -> Array:
	if n <= 0 or rows.size() <= n:
		return rows
	var mid: Array = []
	var halves: Array = [[], []]
	for i in rows.size():
		var q: Vector2 = pos_of.call(rows[i])
		var d0: = q.distance_to(s0)
		var d1: = q.distance_to(s1)
		var lean: = (d0 - d1) / maxf(d0 + d1, 1.0)
		var row: Array = rows[i]

		var e: = {"i": i, "lean": absf(lean), "own": d0 if lean < 0.0 else d1, 
			"marked": row.size() > 5 and row[5] is bool and bool(row[5])}
		if absf(lean) < MID_LEAN:
			mid.append(e)
		else:
			(halves[0 if lean < 0.0 else 1] as Array).append(e)
	var by_lean: = func(a: Dictionary, b: Dictionary) -> bool: return float(a.lean) < float(b.lean)
	mid.sort_custom(by_lean)
	var k: = mini(mid.size(), n)
	if (n - k) % 2 == 1:
		if k > 0:
			k -= 1
		else:

			var best_s: = -1
			var best_j: = -1
			for s in 2:
				for j in (halves[s] as Array).size():
					if best_s < 0 or float(halves[s][j].lean) < float(halves[best_s][best_j].lean):
						best_s = s
						best_j = j
			if best_s >= 0:
				mid.append(halves[best_s][best_j])
				(halves[best_s] as Array).remove_at(best_j)
				k = 1
	var keep: Array = []
	for j in k:
		keep.append(int(mid[j].i))
	while keep.size() + 2 <= n and not (halves[0] as Array).is_empty() and not (halves[1] as Array).is_empty():
		var pa: = -1
		var pb: = -1
		var cost: = INF
		for a in (halves[0] as Array).size():
			for b in (halves[1] as Array).size():
				var ea: Dictionary = halves[0][a]
				var eb: Dictionary = halves[1][b]
				var c: = absf(float(ea.own) - float(eb.own))
				if bool(ea.marked) and bool(eb.marked):
					c -= 100000.0
				if c < cost:
					cost = c
					pa = a
					pb = b
		keep.append(int(halves[0][pa].i))
		keep.append(int(halves[1][pb].i))
		(halves[0] as Array).remove_at(pa)
		(halves[1] as Array).remove_at(pb)

	var rest: Array = []
	for j in range(k, mid.size()):
		rest.append(mid[j])
	rest.append_array(halves[0])
	rest.append_array(halves[1])
	rest.sort_custom(by_lean)
	for e: Dictionary in rest:
		if keep.size() >= n:
			break
		keep.append(int(e.i))
	keep.sort()
	var out: Array = []
	for i: int in keep:
		out.append(rows[i])
	return out


static func _letter(want: Array, starts: Array) -> void :
	var along: = Vector2(0.0, -1.0)
	if starts.size() == 2:
		var d: Vector2 = (starts[1] as Vector2) - (starts[0] as Vector2)
		if d.length() > 1.0:
			along = d.normalized()
	want.sort_custom( func(x: Array, y: Array) -> bool:
		var ax: float = (x[0] as Vector2).dot(along)
		var ay: float = (y[0] as Vector2).dot(along)
		return ax < ay if absf(ax - ay) > 0.5 else (x[0] as Vector2).x < (y[0] as Vector2).x)
	for k in want.size():
		want[k][1] = String(CapturePoints.VILLAGE_LETTERS[mini(k, CapturePoints.VILLAGE_LETTERS.size() - 1)])







static func name_front(p: OneMapPlan, want: Array) -> void :
	var f = FrontStage.front
	for w: Array in want:
		if w.size() > 4:
			continue
		var q: Vector2 = w[0]
		var name: = ""
		if int(w[3]) == 0:
			if CityAssault.on:
				name = "CITY SQUARE" if q.length() < 30.0 else "CITY " + compass(q)
			else:
				name = "CITY SQUARE" if q.distance_to(p.square_at) < 12.0 else "CITY " + compass(q)
		elif f != null and int(w[2]) >= 0 and int(w[2]) < f.sectors.size():
			name = String(f.sectors[int(w[2])].town).to_upper()
		w.append(name)






static func named(g: Node, rows: Array) -> Array:
	if CapturePoints.plan_sites(g) == null or bool(g.arena.get("is_villages")):
		return rows
	var pad: = [-1, -1, 0.0]
	var out: Array = []
	for e: Array in rows:
		var row: Array = e.duplicate()
		while row.size() < 5:
			row.append(pad[row.size() - 2])
		var w: = ""
		var kind: = int(row[3])
		if kind == PointSites.Kind.TRENCH:
			w = "THE TRENCHES"
		elif kind == PointSites.Kind.ROCKS:
			w = "THE FARM"
		elif int(row[2]) >= 0:
			w = "THE VILLAGE"
		row.append(-1.0)
		row.append(w)
		out.append(row)
	return out






static func plain_sites(g: Node) -> Array:
	var sp: Array = g.arena.spawns
	if sp.size() < 2 or bool(g.arena.get("is_villages")):
		return []
	var base: = CapturePoints.site(g, true)
	if base.is_empty():
		return []
	var a: Vector3 = sp[0]
	var b: Vector3 = sp[1]
	a.y = 0.0
	b.y = 0.0
	var along: = b - a
	var dist: = along.length()
	if dist < 60.0:
		return base
	along /= dist
	var across: = Vector3( - along.z, 0.0, along.x)
	var out: Array = []
	var taken: Array = []
	var ps: = CapturePoints.plan_sites(g)
	for e: Array in base:


		var row: Array = e.duplicate()
		if row.size() < 3:
			row.append(-1)
		if row.size() < 4:
			row.append(-1)
		if row.size() < 5:
			row.append(0.0)
		if row.size() < 6:
			row.append(float(CapturePoints.PLACE_REACH.get(int(row[3]), CapturePoints.REACH)))
		var w: = ""
		if ps != null and row.size() > 3:
			match int(row[3]):
				PointSites.Kind.TRENCH:
					w = "THE TRENCHES"
				PointSites.Kind.ROCKS:
					w = "THE FARM"
			if int(row[2]) >= 0 and w == "":
				w = "THE VILLAGE"
		row.append(w)
		out.append(row)
		taken.append(row[0])




	var n_want: = RtsConquest.flags_wanted()
	var homes: = float(g.arena.half) >= HOME_HALF if n_want <= 0 else n_want >= RtsConquest.FLAGS_TWO
	if homes:
		for side in 2:
			var s: Vector3 = a if side == 0 else b
			var to: = along if side == 0 else - along
			var side_across: = across if side == 0 else - across
			var ideal: Vector3 = s + to * dist * HOME_OUT + side_across * dist * HOME_ACROSS
			var q: = _plain_ground(g, ideal, side_across, taken)
			if q == Vector3.INF:
				continue
			taken.append(q)
			out.append([q, "", -1, -1, 0.0, CapturePoints.REACH, ""])
	if n_want > 0:
		out = trim(out, func(r: Array) -> Vector2: return Vector2((r[0] as Vector3).x, (r[0] as Vector3).z), 
			Vector2(a.x, a.z), Vector2(b.x, b.z), n_want)


	out.sort_custom( func(x: Array, y: Array) -> bool:
		var ax: float = (x[0] as Vector3).dot(along)
		var ay: float = (y[0] as Vector3).dot(along)
		if absf(ax - ay) > 30.0:
			return ax < ay
		return (x[0] as Vector3).dot(across) < (y[0] as Vector3).dot(across))
	for k in out.size():
		out[k][1] = String(CapturePoints.VILLAGE_LETTERS[mini(k, CapturePoints.VILLAGE_LETTERS.size() - 1)])
	return out



static func _plain_ground(g: Node, ideal: Vector3, across: Vector3, taken: Array) -> Vector3:
	for strict: bool in [true, false]:
		for k in 40:
			for sgn: float in ([1.0] if k == 0 else [1.0, -1.0]):
				var q: Vector3 = ideal + across * float(k) * 3.0 * sgn
				if _far(q, taken) and CapturePoints._ok(g, q, taken, strict):
					return q
		for ring in range(1, 10):
			for j in 12:
				var ang: = TAU * float(j) / 12.0
				var q: Vector3 = ideal + Vector3(sin(ang), 0.0, cos(ang)) * float(ring) * 8.0
				if _far(q, taken) and CapturePoints._ok(g, q, taken, strict):
					return q
	return Vector3.INF


static func _far(q: Vector3, taken: Array) -> bool:
	for t: Vector3 in taken:
		if q.distance_to(t) < APART * 0.6:
			return false
	return true
