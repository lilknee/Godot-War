class_name RiverRoads
extends RefCounted










































const CELL: = 2.4



const KEEP: = WaterNet.HULL_KEEP + 1.2


const NEAR: = 16.0
const NEAR_WEIGHT: = 1.6


const STUB: = 8.0



const LORRY_COLS: = 2



const DECK_LINK: = -2

const PULL_LOOK: = 6

var arena = null
var water: WaterNet = null
var half: = 0.0
var n: = 0
var origin: = 0.0

var base: = PackedByteArray()


var corr: = PackedInt32Array()
var grid: AStarGrid2D = null

var _opened: = {}
var _lane: = {}
var build_ms: = 0.0

var searches: = 0
var last_us: = 0










static var rock_on: = not UserArgs.args.has("--oldrockroads")


const LANE_OUT: = TerraceSet.EDGE_R + 4.0

var rock_cells: = 0









static var sea_on: bool = not UserArgs.args.has("--oldsearoads")



func setup(a) -> bool:
	arena = a
	water = a.water if a != null else null
	if water == null or (water.rivers.is_empty() and ( not sea_on or water.coast.is_empty())):
		return false
	var t0: = Time.get_ticks_usec()
	_make_grid(a)
	var edge: = half - 2.0
	for j in n:
		for i in n:
			var p: = pos_of(Vector2i(i, j))
			var e: = water.edge_at(p)
			if e < KEEP or absf(p.x) > edge or absf(p.y) > edge:
				base[j * n + i] = 1
				grid.set_point_solid(Vector2i(i, j), true)
			elif e < NEAR:
				grid.set_point_weight_scale(Vector2i(i, j), 
					1.0 + NEAR_WEIGHT * (NEAR - e) / (NEAR - KEEP))
	rock_cells = _close_rock()
	mark_roads(a)
	build_ms = float(Time.get_ticks_usec() - t0) * 0.001
	sync()
	return true




func setup_rock(a) -> bool:
	arena = a
	water = null
	if a == null or not rock_on or not Terraces.on or Terraces.cur == null:
		return false
	var t0: = Time.get_ticks_usec()
	_make_grid(a)
	var edge: = half - 2.0
	for j in n:
		for i in n:

			if i > 2 and i < n - 3 and j > 2 and j < n - 3:
				continue
			var p: = pos_of(Vector2i(i, j))
			if absf(p.x) > edge or absf(p.y) > edge:
				base[j * n + i] = 1
				grid.set_point_solid(Vector2i(i, j), true)
	rock_cells = _close_rock()
	mark_roads(a)
	build_ms = float(Time.get_ticks_usec() - t0) * 0.001
	sync()
	return true


func _make_grid(a) -> void :
	half = a.half
	n = int(ceil(half * 2.0 / CELL))
	origin = - float(n) * CELL * 0.5
	grid = AStarGrid2D.new()
	grid.region = Rect2i(0, 0, n, n)
	grid.cell_size = Vector2(CELL, CELL)
	grid.offset = Vector2(origin + CELL * 0.5, origin + CELL * 0.5)


	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	base.resize(n * n)
	base.fill(0)
	corr.resize(n * n)
	corr.fill(0)






func _close_rock() -> int:
	if not rock_on or not Terraces.on or Terraces.cur == null or grid == null:
		return 0
	var ts: TerraceSet = Terraces.cur

	var lane: = PackedByteArray()
	lane.resize(n * n)
	lane.fill(0)
	var boxes: Array[Rect2] = []
	for rp: TerraceSet.Ramp in ts.ramps:
		var box: = _ramp_box(rp)
		boxes.append(box)
		if rp.hw < TerraceSet.HULL_RAMP_HW or rp.terrace < 0 or rp.terrace >= ts.terraces.size()\
		or not ts.reachable(ts.terraces[rp.terrace]):
			continue
		var lo: = cell_of(box.position)
		var hi: = cell_of(box.end)
		for j in range(lo.y, hi.y + 1):
			for i in range(lo.x, hi.x + 1):
				if road_lane(rp, pos_of(Vector2i(i, j))):
					lane[j * n + i] = 1
	for t: TerraceSet.Terrace in ts.terraces:
		boxes.append(t.bounds.grow(TerraceSet.EDGE_R + CELL * 2.0))
	var seen: = PackedByteArray()
	seen.resize(n * n)
	seen.fill(0)
	var closed: = 0
	for b: Rect2 in boxes:
		var lo: = cell_of(b.position)
		var hi: = cell_of(b.end)
		for j in range(lo.y, hi.y + 1):
			for i in range(lo.x, hi.x + 1):
				var k: = j * n + i
				if seen[k] == 1:
					continue
				seen[k] = 1
				if base[k] == 1 or lane[k] == 1:
					continue
				if lorry_ground(ts, pos_of(Vector2i(i, j))):
					continue
				base[k] = 1
				grid.set_point_solid(Vector2i(i, j), true)
				closed += 1

	for t: TerraceSet.Terrace in ts.terraces:
		if ts.reachable(t):
			continue
		var lo: = cell_of(t.bounds.position)
		var hi: = cell_of(t.bounds.end)
		for j in range(lo.y, hi.y + 1):
			for i in range(lo.x, hi.x + 1):
				var k: = j * n + i
				if base[k] == 1 or lane[k] == 1:
					continue
				if Geometry2D.is_point_in_polygon(pos_of(Vector2i(i, j)), t.outline):
					base[k] = 1
					grid.set_point_solid(Vector2i(i, j), true)
					closed += 1
	return closed





static func lorry_ground(ts: TerraceSet, p: Vector2) -> bool:
	return ts.clear_at(p) or ts.top_roomy(p)




static func road_lane(rp: TerraceSet.Ramp, q: Vector2) -> bool:
	var v: = rp.v_of(q)
	if v > rp.run_perp + LANE_OUT or v < - LANE_OUT:
		return false
	if v >= 0.0:
		return absf(rp.u_of(q)) <= rp.half_at(clampf(rp.along(q), 0.0, rp.run)) - 1.0
	return absf((q - rp.head).dot(rp.t_ch)) <= rp.hw - 1.0






var _top_reach: = {}



func forget_tops() -> void :
	_top_reach.clear()




func top_reaches(t: TerraceSet.Terrace, p: Vector2, keep_off: Callable) -> bool:
	if grid == null or t == null:
		return true
	if not _top_reach.has(t.id):
		_top_reach[t.id] = _flood_top(t, keep_off.call() if keep_off.is_valid() else [])
	var row: Array = _top_reach[t.id]
	var box: Rect2i = row[0]
	var mark: PackedByteArray = row[1]
	var c: = cell_of(p)
	for dj in range(-1, 2):
		for di in range(-1, 2):
			var q: = c + Vector2i(di, dj)
			if box.has_point(q) and mark[(q.y - box.position.y) * box.size.x + (q.x - box.position.x)] == 1:
				return true
	return false


func _flood_top(t: TerraceSet.Terrace, keep_off: Array) -> Array:
	var ts: TerraceSet = Terraces.cur
	var lo: = cell_of(t.bounds.position - Vector2.ONE * (LANE_OUT + 6.0))
	var hi: = cell_of(t.bounds.end + Vector2.ONE * (LANE_OUT + 6.0))
	var box: = Rect2i(lo, hi - lo + Vector2i.ONE)
	var w: = box.size.x
	var h: = box.size.y
	var shut: = PackedByteArray()
	shut.resize(w * h)
	shut.fill(0)
	for j in h:
		for i in w:
			var k: = (lo.y + j) * n + (lo.x + i)
			if base[k] == 1 and corr[k] == 0:
				shut[j * w + i] = 1
	var world: = Rect2(pos_of(lo) - Vector2.ONE * CELL, Vector2(box.size) * CELL + Vector2.ONE * CELL * 2.0)
	for r: Rect2 in keep_off:
		if not r.intersects(world):
			continue
		var i0: = maxi(int(ceil((r.position.x - origin) / CELL - 0.5)), lo.x)
		var j0: = maxi(int(ceil((r.position.y - origin) / CELL - 0.5)), lo.y)
		var i1: = mini(int(floor((r.end.x - origin) / CELL - 0.5)), hi.x)
		var j1: = mini(int(floor((r.end.y - origin) / CELL - 0.5)), hi.y)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				shut[(j - lo.y) * w + (i - lo.x)] = 1
	var mark: = PackedByteArray()
	mark.resize(w * h)
	mark.fill(0)
	var todo: = PackedInt32Array()

	for ri: int in t.ramps:
		var rp: TerraceSet.Ramp = ts.ramps[ri]
		if rp.hw < TerraceSet.HULL_RAMP_HW:
			continue
		var rb: = _ramp_box(rp)
		var rlo: = cell_of(rb.position)
		var rhi: = cell_of(rb.end)
		for j in range(maxi(rlo.y, lo.y), mini(rhi.y, hi.y) + 1):
			for i in range(maxi(rlo.x, lo.x), mini(rhi.x, hi.x) + 1):
				var m: = (j - lo.y) * w + (i - lo.x)
				if shut[m] == 1 or mark[m] == 1:
					continue
				if road_lane(rp, pos_of(Vector2i(i, j))):
					mark[m] = 1
					todo.append(m)
	var at: = 0
	while at < todo.size():
		var m: = todo[at]
		at += 1
		var i: = m % w
		var j: = m / w
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var ni: = i + d.x
			var nj: = j + d.y
			if ni < 0 or nj < 0 or ni >= w or nj >= h:
				continue
			var nm: = nj * w + ni
			if shut[nm] == 1 or mark[nm] == 1:
				continue
			mark[nm] = 1
			todo.append(nm)
	return [box, mark]



static func _ramp_box(rp: TerraceSet.Ramp) -> Rect2:
	var r: = Rect2(rp.head, Vector2.ZERO)
	for q in rp.slot():
		r = r.expand(q)
	r = r.expand(rp.head - rp.n_out * LANE_OUT + rp.t_ch * rp.hw)
	r = r.expand(rp.head - rp.n_out * LANE_OUT - rp.t_ch * rp.hw)
	r = r.expand(rp.at(0.0, 0.0) + rp.n_out * LANE_OUT - rp.t_ch * rp.hw_foot)
	r = r.expand(rp.at(0.0, 0.0) + rp.n_out * LANE_OUT + rp.t_ch * rp.hw_foot)
	return r.grow(TerraceSet.EDGE_R + CELL * 2.0)









var road: = PackedByteArray()
var roads_marked: = 0


func mark_roads(a) -> void :
	road.resize(n * n)
	road.fill(0)
	roads_marked = 0
	if not SupplyNet.keep_to_roads or a == null or a.get("plan") == null or a.plan == null\
	or a.plan.get("roads") == null:
		return
	for r in a.plan.roads:
		if r == null:
			continue
		var w = r.get("width")
		if w != null and float(w) < SupplyNet.ROAD_MIN_W:
			continue
		var lk = r.get("link")
		if lk != null and int(lk) == DECK_LINK:
			continue
		var ra: Vector2 = r.a
		var rb: Vector2 = r.b
		var steps: = maxi(1, int(ceil(ra.distance_to(rb) / (CELL * 0.5))))
		for k in steps + 1:
			var p: = ra.lerp(rb, float(k) / float(steps))
			if not covers(p):
				continue
			var c: = cell_of(p)
			var idx: = c.y * n + c.x
			if road[idx] == 0:
				road[idx] = 1
				roads_marked += 1
	if roads_marked == 0:
		return
	var off: = 1.0 / SupplyNet.ROAD_K
	for j in n:
		for i in n:
			var idx: = j * n + i
			if road[idx] != 0 or base[idx] != 0:
				continue
			var id: = Vector2i(i, j)
			grid.set_point_weight_scale(id, grid.get_point_weight_scale(id) * off)



func on_road(p: Vector2) -> bool:
	if roads_marked == 0 or not covers(p):
		return false
	var c: = cell_of(p)
	return road[c.y * n + c.x] != 0





func road_line(a: Vector2, b: Vector2) -> bool:
	if roads_marked == 0:
		return true
	var ra: = on_road(a)
	var rb: = on_road(b)
	if not ra and not rb:
		return true
	if ra != rb:
		return a.distance_to(b) <= CELL * 5.0
	var steps: = int(ceil(a.distance_to(b) / CELL))
	for k in range(1, steps):
		if not on_road(a.lerp(b, float(k) / float(steps))):
			return false
	return true


func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(clampi(int(floor((p.x - origin) / CELL)), 0, n - 1), 
		clampi(int(floor((p.y - origin) / CELL)), 0, n - 1))


func pos_of(c: Vector2i) -> Vector2:
	return Vector2(origin + (float(c.x) + 0.5) * CELL, origin + (float(c.y) + 0.5) * CELL)



func covers(p: Vector2) -> bool:
	return p.x >= origin and p.y >= origin and p.x < origin + float(n) * CELL\
	and p.y < origin + float(n) * CELL






func dry_line(a: Vector2, b: Vector2) -> bool:
	var ca: = cell_of(a)
	var cb: = cell_of(b)
	var steps: = maxi(1, int(ceil(a.distance_to(b) / CELL)))
	for k in range(steps + 1):
		var c: = cell_of(a.lerp(b, float(k) / float(steps)))
		if c == ca or c == cb:
			continue
		var kk: = c.y * n + c.x
		if base[kk] == 1 and corr[kk] == 0:
			return false
	return true








static func lorry_lane(b) -> Vector2:
	if b == null or not is_instance_valid(b) or not bool(b.built):
		return Vector2(0.0, -1.0)
	if b.has_method("lorry_lane"):
		return b.lorry_lane()
	var cols: int = Bridge.COLS
	var rows: int = Bridge.ROWS
	var whole: = PackedByteArray()
	whole.resize(cols)
	whole.fill(1)
	for i in int(b.spans):
		if bool(b.span_state[i].down):
			return Vector2(0.0, -1.0)
		var hp: PackedFloat32Array = b.chunk_hp[i]
		for c in cols:
			if whole[c] == 0:
				continue
			for r in rows:
				if hp[r * cols + c] <= 0.0:
					whole[c] = 0
					break

	var best0: = -1
	var best1: = -1
	var c: = 0
	while c < cols:
		if whole[c] == 0:
			c += 1
			continue
		var c1: = c
		while c1 + 1 < cols and whole[c1 + 1] == 1:
			c1 += 1
		var better: = best0 < 0 or (c1 - c) > (best1 - best0)
		if not better and (c1 - c) == (best1 - best0):
			better = absf(float(c + c1) - float(cols - 1))\
			< absf(float(best0 + best1) - float(cols - 1))
		if better:
			best0 = c
			best1 = c1
		c = c1 + 1
	if best0 < 0 or best1 - best0 + 1 < LORRY_COLS:
		return Vector2(0.0, -1.0)
	var cw: = Bridge.LANE_W / float(cols)
	var lo: = - Bridge.LANE_W * 0.5 + float(best0) * cw
	var hi: = - Bridge.LANE_W * 0.5 + float(best1 + 1) * cw
	return Vector2((lo + hi) * 0.5, (hi - lo) * 0.5)



static func lorry_ok(b) -> bool:
	return lorry_lane(b).y > 0.0




func signature() -> String:
	var parts: = PackedStringArray()
	if arena == null:
		return ""
	for b in arena.bridges:
		var l: = lorry_lane(b)
		parts.append("%d:%d" % [roundi(l.x * 10.0), roundi(l.y * 10.0)])
	return ",".join(parts)




func sync() -> void :
	if grid == null or arena == null:
		return
	for bi in arena.bridges.size():
		var b = arena.bridges[bi]
		var lane: = lorry_lane(b)
		var had: Vector2 = _lane.get(bi, Vector2(0.0, -1.0))
		if had.is_equal_approx(lane):
			continue
		_close(bi)
		_lane[bi] = lane
		if lane.y > 0.0:
			_open(bi, b, lane)

	for bi in _opened.keys():
		if int(bi) >= arena.bridges.size():
			_close(int(bi))
			_lane.erase(bi)


func _open(bi: int, b, lane: Vector2) -> void :



	var reach: = float(b.ramp_end()) + STUB
	var a3: Vector3 = b.origin - b.ax * reach + b.sd * lane.x
	var b3: Vector3 = b.origin + b.ax * reach + b.sd * lane.x
	var a2: = Vector2(a3.x, a3.z)
	var b2: = Vector2(b3.x, b3.z)


	var hw: = maxf(lane.y, CELL * 0.9)
	var lo: = cell_of(Vector2(minf(a2.x, b2.x), minf(a2.y, b2.y)) - Vector2.ONE * hw)
	var hi: = cell_of(Vector2(maxf(a2.x, b2.x), maxf(a2.y, b2.y)) + Vector2.ONE * hw)
	var cells: = PackedInt32Array()
	for j in range(lo.y, hi.y + 1):
		for i in range(lo.x, hi.x + 1):
			var k: = j * n + i
			if base[k] == 0 or corr[k] != 0:
				continue
			var p: = pos_of(Vector2i(i, j))
			if Arena._closest_on(p, a2, b2).distance_to(p) > hw:
				continue
			corr[k] = bi + 1
			grid.set_point_solid(Vector2i(i, j), false)
			cells.append(k)
	_opened[bi] = cells


func _close(bi: int) -> void :
	var cells: PackedInt32Array = _opened.get(bi, PackedInt32Array())
	for k in cells:
		corr[k] = 0
		grid.set_point_solid(Vector2i(k % n, k / n), base[k] == 1)
	_opened.erase(bi)





func tip(b, s: float, off: float) -> Vector2:
	var foot: Vector3 = b.origin + b.ax * (s * float(b.ramp_end())) + b.sd * off
	var reach: = 0.0
	for k in range(1, int(STUB) + 1):
		var q: Vector3 = foot + b.ax * (s * float(k))
		var q2: = Vector2(q.x, q.z)
		if not covers(q2):
			break
		var c: = cell_of(q2)
		var kk: = c.y * n + c.x
		if base[kk] == 1 and corr[kk] == 0:
			break
		reach = float(k)
	var t: Vector3 = foot + b.ax * (s * reach)
	return Vector2(t.x, t.z)





func deck_line(b, s0: float, s1: float, off: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var pts: Array[Vector2] = [tip(b, s0, off)]
	for s_r in [[s0, b.ramp_end()], [s0, b.deck_end()], [s1, b.deck_end()], 
			[s1, b.ramp_end()]]:
		var q: Vector3 = b.origin + b.ax * (float(s_r[0]) * float(s_r[1])) + b.sd * off
		pts.append(Vector2(q.x, q.z))
	pts.append(tip(b, s1, off))
	for p in pts:
		if out.is_empty() or out[out.size() - 1].distance_to(p) > 0.05:
			out.append(p)
	return out






func _in_approach(b, s: float, p: Vector2) -> bool:
	var l: Vector2 = b.local(Vector3(p.x, 0.0, p.y))
	var along: = l.x * s
	return along >= float(b.ramp_end()) - CELL and along <= float(b.ramp_end()) + STUB + CELL * 1.5\
	and absf(l.y) <= float(b.deck_w) * 0.5 + 6.0



func bridge_at(p: Vector2):
	if arena == null:
		return null
	for b in arena.bridges:
		if is_instance_valid(b) and b.on_bridge(Vector3(p.x, 0.0, p.y)):
			return b
	return null










func route(from: Vector2, to: Vector2, keep_off: Array) -> Array:
	var out: Array = []
	if grid == null or not covers(from) or not covers(to):
		return out
	var t0: = Time.get_ticks_usec()
	sync()
	var stamped: = _stamp(keep_off)
	var a: = _free_near(from)
	var b: = _free_near(to)
	var ids: Array[Vector2i] = []
	if a.x >= 0 and b.x >= 0:
		ids = grid.get_id_path(a, b)
	_unstamp(stamped)
	searches += 1
	last_us = Time.get_ticks_usec() - t0
	if ids.is_empty():
		return out
	var run: = PackedVector2Array([from])
	var trim_b = null
	var trim_s: = 0.0


	var held: = PackedVector2Array()
	var i: = 0
	var m: = ids.size()
	while i < m:
		var k: = ids[i].y * n + ids[i].x
		var c: = corr[k]
		var p: = pos_of(ids[i])
		if c == 0:




			if trim_b != null and _in_approach(trim_b, trim_s, p):
				held.append(p)
				i += 1
				continue
			if trim_b != null and not held.is_empty()\
			and not sees(run[run.size() - 1], p, keep_off):
				run.append_array(held)
			held = PackedVector2Array()
			trim_b = null
			run.append(p)
			i += 1
			continue
		var j: = i
		while j + 1 < m and corr[ids[j + 1].y * n + ids[j + 1].x] == c:
			j += 1
		var br = arena.bridges[c - 1]
		var q: = pos_of(ids[j])
		var s0: = signf(br.local(Vector3(p.x, 0.0, p.y)).x)
		var s1: = signf(br.local(Vector3(q.x, 0.0, q.y)).x)
		if s0 == 0.0 or s1 == 0.0 or s0 == s1:

			for kk in range(i, j + 1):
				run.append(pos_of(ids[kk]))
			i = j + 1
			continue
		var lane: Vector2 = _lane.get(c - 1, lorry_lane(br))
		var deck: = deck_line(br, s0, s1, lane.x)








		while run.size() > 1 and _in_approach(br, s0, run[run.size() - 1])\
		and sees(run[run.size() - 2], deck[0], keep_off):
			run.remove_at(run.size() - 1)
		run.append(deck[0])
		out.append({"land": run})
		out.append({"deck": deck, "bridge": br})
		run = PackedVector2Array([deck[deck.size() - 1]])
		held = PackedVector2Array()
		trim_b = br
		trim_s = s1
		i = j + 1
	if trim_b != null and not held.is_empty()\
	and not sees(run[run.size() - 1], to, keep_off):
		run.append_array(held)
	run.append(to)
	out.append({"land": run})
	return out






func sees(a: Vector2, b: Vector2, keep_off: Array) -> bool:
	return dry_line(a, b) and SupplyNet._first_hit(a, b, keep_off) == null




func way_length(from: Vector2, to: Vector2, keep_off: Array) -> float:
	var legs: = route(from, to, keep_off)
	if legs.is_empty():
		return INF
	var d: = 0.0
	for leg: Dictionary in legs:
		var pts: PackedVector2Array = leg.get("land", leg.get("deck", PackedVector2Array()))
		for k in range(1, pts.size()):
			d += pts[k - 1].distance_to(pts[k])
	return d













func way_guess(from: Vector2, to: Vector2, tips: Array = []) -> float:
	var straight: = from.distance_to(to)
	if water == null:
		return straight
	var la: = water.land_at(from)
	var lb: = water.land_at(to)
	if la < 0 or lb < 0:
		return straight
	if la == lb and dry_line(from, to):
		return straight
	var t: Array = tips if not tips.is_empty() else crossing_tips()


	var pts: Array[Vector2] = [from, to]
	var land: Array[int] = [la, lb]
	for c: Array in t:
		pts.append(c[0])
		land.append(int(c[2]))
		pts.append(c[1])
		land.append(int(c[3]))
	var nn: = pts.size()
	var dist: Array[float] = []
	dist.resize(nn)
	dist.fill(INF)
	var done: Array[bool] = []
	done.resize(nn)
	done.fill(false)
	dist[0] = 0.0
	for _i in nn:
		var u: = -1
		for k in nn:
			if not done[k] and (u < 0 or dist[k] < dist[u]):
				u = k
		if u < 0 or dist[u] == INF:
			break
		if u == 1:
			return dist[1]
		done[u] = true
		for v in nn:
			if done[v]:
				continue
			var w: = INF
			if land[u] >= 0 and land[u] == land[v]:
				w = pts[u].distance_to(pts[v])

			if u >= 2 and v >= 2 and ((u - 2) >> 1) == ((v - 2) >> 1):
				w = minf(w, pts[u].distance_to(pts[v]))
			if dist[u] + w < dist[v]:
				dist[v] = dist[u] + w
	return dist[1]



func crossing_tips() -> Array:
	var out: Array = []
	if arena == null or water == null:
		return out
	for bi in arena.bridges.size():
		var b = arena.bridges[bi]
		var lane: Vector2 = _lane.get(bi, Vector2(0.0, -1.0))
		if lane.y <= 0.0 or not _opened.has(bi) or not is_instance_valid(b):
			continue
		var t0: = tip(b, -1.0, lane.x)
		var t1: = tip(b, 1.0, lane.x)
		out.append([t0, t1, water.land_at(t0), water.land_at(t1)])
	return out






static func pull(raw: PackedVector2Array, clear: Callable) -> PackedVector2Array:
	if raw.size() < 2:
		return raw
	var out: = PackedVector2Array([raw[0]])
	var anchor: = 0
	var last: = raw.size() - 1
	while anchor < last:
		var best: = -1
		var misses: = 0
		var j: = anchor + 1
		while j <= last:
			if clear.call(raw[anchor], raw[j]):
				best = j
				misses = 0
			else:
				misses += 1
				if misses > PULL_LOOK and best >= 0:
					break
			j += 1
		if best < 0:
			return PackedVector2Array()
		out.append(raw[best])
		anchor = best
	return out





func _stamp(rects: Array) -> Array:
	var out: Array = []
	for r: Rect2 in rects:
		var i0: = int(ceil((r.position.x - origin) / CELL - 0.5))
		var j0: = int(ceil((r.position.y - origin) / CELL - 0.5))
		var i1: = int(floor((r.end.x - origin) / CELL - 0.5))
		var j1: = int(floor((r.end.y - origin) / CELL - 0.5))
		i0 = maxi(i0, 0)
		j0 = maxi(j0, 0)
		i1 = mini(i1, n - 1)
		j1 = mini(j1, n - 1)
		if i1 < i0 or j1 < j0:
			continue
		var ri: = Rect2i(i0, j0, i1 - i0 + 1, j1 - j0 + 1)
		grid.fill_solid_region(ri, true)
		out.append(ri)
	return out



func _unstamp(regions: Array) -> void :
	for ri: Rect2i in regions:
		var wet: = false
		for j in range(ri.position.y, ri.end.y):
			for i in range(ri.position.x, ri.end.x):
				var k: = j * n + i
				if base[k] == 1 and corr[k] == 0:
					wet = true
					break
			if wet:
				break
		if not wet:
			grid.fill_solid_region(ri, false)
			continue
		for j in range(ri.position.y, ri.end.y):
			for i in range(ri.position.x, ri.end.x):
				var k: = j * n + i
				grid.set_point_solid(Vector2i(i, j), base[k] == 1 and corr[k] == 0)



func _free_near(p: Vector2) -> Vector2i:
	var c: = cell_of(p)
	if not grid.is_point_solid(c):
		return c
	var best: = Vector2i(-1, -1)
	var bd: = INF
	for r in range(1, 5):
		for dj in range( - r, r + 1):
			for di in range( - r, r + 1):
				if maxi(absi(di), absi(dj)) != r:
					continue
				var q: = Vector2i(c.x + di, c.y + dj)
				if q.x < 0 or q.y < 0 or q.x >= n or q.y >= n or grid.is_point_solid(q):
					continue
				var d: = pos_of(q).distance_squared_to(p)
				if d < bd:
					bd = d
					best = q
		if best.x >= 0:
			return best
	return best
