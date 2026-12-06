class_name SovietCity
extends RefCounted




































static var on: = false

const WORD: = "SOVIET CITY"


const CAPITAL: = preload("res://scripts/world/capital.gd")



const CUT_OVER: = 0.62
const BIG_OVER: = 0.84
const LEAVE: = 0.39

const PIECE_MIN: = 0.21

const CLUSTER: = 70.0
const TWO_ROWS: = 112.0


const INFILL: = 0.8



const CORE_F: = 0.8
const MID_F: = 0.88


const FLAG_ROOM: = 17.5


const BLOCKS: = 20.0



static func sync(cfg: MatchConfig) -> void :
	on = cfg != null and bool(cfg.get("soviet_city"))




class Piece:
	var u0: = 0.0
	var u1: = 0.0
	var w0: = 0.0
	var w1: = 0.0
	var by: Array = [null, null, null, null]



static func asked() -> bool:
	return UserArgs.args.has("--campaignstart=soviet")



static func lay(P: CityPlan) -> void :
	var rng: RandomNumberGenerator = P._rng
	P.radius = CityPlan.radius_for(P.half)
	P.streets.clear()
	P.plots.clear()
	P.gardens.clear()
	P.village_junctions.clear()
	P._occupied.clear()
	P._plot_street = PackedInt32Array()
	P.sites.clear()
	P.yards.clear()
	P.quarters.clear()
	P.bridges_at.clear()
	P.keep_off.clear()
	var r: = P.radius
	P.profile = rng.randi() % 3
	var ax: = 0 if rng.randf() < 0.5 else 1
	if P.gen_shape and P.gen_axis >= 0:
		ax = P.gen_axis
	_outline(P, rng)


	var cap: Array = CAPITAL.lay_city(P, rng) if CAPITAL.on else []
	if not cap.is_empty():
		ax = int(cap[0])


	var m_at: = rng.randf_range(0.17, 0.24) * r * (-1.0 if rng.randf() < 0.5 else 1.0)
	if not cap.is_empty():
		m_at = float(cap[1])
	var m_span: = P._span(ax, m_at, 1.04)
	var main: = P._street(ax, m_at, m_span.x, m_span.y, CityPlan.AVENUE_W, true)
	_bend(main, rng.randf_range(0.032, 0.055) * r if cap.is_empty() else float(cap[4]), rng.randf_range(2.3, 3.3) * r, rng)
	var c_at: = rng.randf_range(0.16, 0.24) * r * (-1.0 if rng.randf() < 0.5 else 1.0)
	if not cap.is_empty():
		c_at = float(cap[2])
	var c_span: = P._span(1 - ax, c_at, 0.96)

	if not cap.is_empty():
		c_span = Vector2(m_at, c_span.y) if float(cap[3]) < 0.0 else Vector2(c_span.x, m_at)
	var cross: = P._street(1 - ax, c_at, c_span.x, c_span.y, CityPlan.CROSS_W, true)
	if cap.is_empty():
		_bend(cross, rng.randf_range(0.02, 0.04) * r, rng.randf_range(2.0, 3.0) * r, rng)
	else:
		P._straighten(cross, 0.0)
		cross.closed = [float(cap[3]) < 0.0, float(cap[3]) > 0.0]
	var x: = P._meet(main, cross)
	P.village_junctions.append(x)

	var todo: Array = []
	var far: = r * 1.06
	if not cap.is_empty():


		var below: = float(cap[3]) < 0.0
		var pp: = Piece.new()
		pp.u0 = - far
		pp.u1 = far
		pp.w0 = - far if below else main.at
		pp.w1 = main.at if below else far
		pp.by = [null, null, null if below else main, main if below else null]
		todo.append(pp)
		for qu in 2:
			var pc: = Piece.new()
			pc.u0 = - far if qu == 0 else cross.at
			pc.u1 = cross.at if qu == 0 else far
			pc.w0 = main.at if below else - far
			pc.w1 = far if below else main.at
			pc.by = [null if qu == 0 else cross, cross if qu == 0 else null, 
				main if below else null, null if below else main]
			todo.append(pc)
	else:
		for qu in 2:
			for qw in 2:
				var pc: = Piece.new()
				pc.u0 = - far if qu == 0 else cross.at
				pc.u1 = cross.at if qu == 0 else far
				pc.w0 = - far if qw == 0 else main.at
				pc.w1 = main.at if qw == 0 else far
				pc.by = [null if qu == 0 else cross, cross if qu == 0 else null, 
					null if qw == 0 else main, main if qw == 0 else null]
				todo.append(pc)
	var pieces: Array = []
	var guard: = 0
	while not todo.is_empty() and guard < 64:
		guard += 1
		var pc: Piece = todo.pop_back()
		var halves: = _cut(P, pc, ax, rng)
		if halves.is_empty():
			pieces.append(pc)
		else:
			todo.append_array(halves)



	var sq: = Rect2()
	if not cap.is_empty():


		CAPITAL.lay_forecourt(P, main, c_at, float(cap[3]))
		sq = P.parl_ground
	else:
		var qa: = 1.0 if P._along_of(main.axis, x) >= 0.0 else -1.0
		var qb: = 1.0 if main.at >= 0.0 else -1.0
		rng.randf()
		rng.randf()
		sq = P._corner(x, main, cross, qa, qb, CityPlan.SQUARE)
		var sq_plot: = TownPlan.Plot.new()
		sq_plot.rect = sq
		sq_plot.square = true
		sq_plot.park = true
		sq_plot.front = P._front_dir(main.axis, qb)
		P._add_plot(sq_plot, 0)
		P.square_at = sq.get_center()
		P.park = sq
	_flag_rooms(P)
	if not cap.is_empty():
		P.keep_off.append(P.parl_ground)

	var clusters: Array[Rect2] = []
	for pc: Piece in pieces:
		var q: = _ground(P, pc, ax)
		if q.size.x < 20.0 or q.size.y < 20.0:
			continue
		if q.intersects(sq.grow(3.0)):
			q = _off(q, sq.grow(3.0))
			if q.size.x < 20.0 or q.size.y < 20.0:
				continue
		if not P._dry(q, 6.0):
			continue



		_fill(P, q, x if cap.is_empty() else Vector2.ZERO, rng, clusters)
	_top_up(P, clusters, rng)
	_yards_off_rooms(P)



	var taken: = P._occupied.size()
	P._occupied.append_array(P.keep_off)
	for si in P.streets.size():
		for side: float in [-1.0, 1.0]:
			P._plot_row(si, side)
	P._old_town_plots_only()
	P._gardens()
	for k in P.keep_off.size():
		P._occupied.remove_at(taken)
	if not P.river.is_empty() or P.water != null:
		P._cross_river()




static func _outline(P: CityPlan, rng: RandomNumberGenerator) -> void :
	P._shape = PackedFloat32Array()
	if P.gen_shape:
		P._make_shape(P.gen_axis if P.gen_axis >= 0 else 0)
		return
	P._shape.resize(CityPlan.SHAPE_BINS)
	var ph: = [rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU]
	var bay_a: = rng.randf() * TAU
	var bay_b: = bay_a + rng.randf_range(1.6, 4.4)
	var bay_d: = [rng.randf_range(0.07, 0.12), rng.randf_range(0.04, 0.09)]
	for k in CityPlan.SHAPE_BINS:
		var a: = TAU * float(k) / float(CityPlan.SHAPE_BINS)
		var v: = 0.975 + 0.03 * sin(2.0 * a + float(ph[0])) + 0.025 * sin(3.0 * a + float(ph[1]))\
		+ 0.015 * sin(5.0 * a + float(ph[2]))
		v -= float(bay_d[0]) * exp( - pow(angle_difference(a, bay_a) / 0.3, 2.0))
		v -= float(bay_d[1]) * exp( - pow(angle_difference(a, bay_b) / 0.26, 2.0))
		P._shape[k] = clampf(v, 0.8, 1.0)



static func _bend(s: VillagePlan.Street, amp: float, wl: float, rng: RandomNumberGenerator) -> void :
	s.amp = amp
	s.wl = wl
	s.ph = rng.randf() * TAU
	var n: = maxi(s.pts.size(), int(ceil((s.hi - s.lo) / 12.0)) + 1)
	var pts: = PackedVector2Array()
	for k in n:
		pts.append(s.point(lerpf(s.lo, s.hi, float(k) / float(maxi(n - 1, 1)))))
	s.pts = pts



static func _cut(P: CityPlan, pc: Piece, ax: int, rng: RandomNumberGenerator) -> Array:
	var r: = P.radius

	var mid_u: = (maxf(pc.u0, - r) + minf(pc.u1, r)) * 0.5
	var mid_w: = (maxf(pc.w0, - r) + minf(pc.w1, r)) * 0.5
	var su: = P._span(ax, mid_w, 0.98)
	var sw: = P._span(1 - ax, mid_u, 0.98)
	var u0: = maxf(pc.u0, su.x) if pc.by[0] == null else pc.u0
	var u1: = minf(pc.u1, su.y) if pc.by[1] == null else pc.u1
	var w0: = maxf(pc.w0, sw.x) if pc.by[2] == null else pc.w0
	var w1: = minf(pc.w1, sw.y) if pc.by[3] == null else pc.w1
	var len_u: = u1 - u0
	var len_w: = w1 - w0
	var longest: = maxf(len_u, len_w)
	if longest < r * LEAVE:
		return []
	if longest < r * CUT_OVER and rng.randf() < 0.5:
		return []
	if longest < r * BIG_OVER and rng.randf() < 0.14:
		return []

	var cut_u: = len_u >= len_w
	var lo: = u0 if cut_u else w0
	var hi: = u1 if cut_u else w1
	if hi - lo < r * PIECE_MIN * 2.0:
		return []
	var t: = lerpf(lo, hi, rng.randf_range(0.36, 0.64))
	t = clampf(t, lo + r * PIECE_MIN, hi - r * PIECE_MIN)


	for f: Vector2 in P.flag_points():
		var fu: = f.x if ax == 0 else f.y
		var fw: = f.y if ax == 0 else f.x
		var f_along: = fu if cut_u else fw
		var f_across: = fw if cut_u else fu
		if f_across < (w0 if cut_u else u0) - FLAG_ROOM or f_across > (w1 if cut_u else u1) + FLAG_ROOM:
			continue
		if absf(t - f_along) < FLAG_ROOM + CityPlan.GRID_W:
			t = f_along + (FLAG_ROOM + CityPlan.GRID_W) * (1.0 if t >= f_along else -1.0)
			if t < lo + r * PIECE_MIN or t > hi - r * PIECE_MIN:
				return []

	if CAPITAL.on:
		var tc: float = CAPITAL.cut_clear(P, (1 - ax) if cut_u else ax, t, lo, hi, r * PIECE_MIN)
		if is_nan(tc):
			return []
		t = tc


	var s_axis: = (1 - ax) if cut_u else ax
	var span: = P._span(s_axis, t, 0.98)
	var b_lo: VillagePlan.Street = pc.by[2] if cut_u else pc.by[0]
	var b_hi: VillagePlan.Street = pc.by[3] if cut_u else pc.by[1]
	var e_lo: float = span.x if b_lo == null else b_lo.across(t)
	var e_hi: float = span.y if b_hi == null else b_hi.across(t)
	if e_hi - e_lo < CityPlan.SHAPE_STREET_MIN:
		return []
	var s: = P._street(s_axis, t, e_lo, e_hi, CityPlan.GRID_W, false)
	P._straighten(s, 1.2)
	s.closed = [b_lo != null, b_hi != null]
	for b: VillagePlan.Street in [b_lo, b_hi]:
		if b != null:
			P.village_junctions.append(s.point(e_lo if b == b_lo else e_hi))
	var a: = Piece.new()
	var b2: = Piece.new()
	for h: Piece in [a, b2]:
		h.u0 = pc.u0
		h.u1 = pc.u1
		h.w0 = pc.w0
		h.w1 = pc.w1
		h.by = pc.by.duplicate()
	if cut_u:
		a.u1 = t
		a.by[1] = s
		b2.u0 = t
		b2.by[0] = s
	else:
		a.w1 = t
		a.by[3] = s
		b2.w0 = t
		b2.by[2] = s
	return [a, b2]




static func _ground(P: CityPlan, pc: Piece, ax: int) -> Rect2:
	var e: = [pc.u0, pc.u1, pc.w0, pc.w1]
	for k in 4:
		var s: VillagePlan.Street = pc.by[k]
		if s == null:
			continue
		var back: = s.width * 0.5 + VillagePlan.STREET_VERGE + CityPlan.SETBACK + absf(s.amp)

		e[k] = s.at + (back if k % 2 == 0 else - back)
	var q: = _rect(ax, float(e[0]), float(e[1]), float(e[2]), float(e[3]))

	for _step in 60:
		var out_any: = false
		for k in 4:
			if pc.by[k] != null:
				continue
			var ab: = _uw(ax, q)
			var corners: = [Vector2(float(ab[0]), float(ab[2])), Vector2(float(ab[0]), float(ab[3])), 
				Vector2(float(ab[1]), float(ab[2])), Vector2(float(ab[1]), float(ab[3]))]
			var out_here: = false
			for c: Vector2 in corners:
				var on_side: bool = (k == 0 and c.x == float(ab[0])) or (k == 1 and c.x == float(ab[1]))\
				or (k == 2 and c.y == float(ab[2])) or (k == 3 and c.y == float(ab[3]))
				if not on_side:
					continue
				var wp: = Vector2(c.x, c.y) if ax == 0 else Vector2(c.y, c.x)
				if wp.length() > P._reach(wp) * 0.97:
					out_here = true
			if out_here:
				out_any = true
				ab[k] = float(ab[k]) + (4.0 if k % 2 == 0 else -4.0)
				q = _rect(ax, float(ab[0]), float(ab[1]), float(ab[2]), float(ab[3]))
				if q.size.x < 12.0 or q.size.y < 12.0:
					return Rect2()
		if not out_any:
			break
	return q








static func _flag_rooms(P: CityPlan) -> void :
	P.keep_off.clear()

	for f: Vector2 in P.flag_points():
		P.keep_off.append(Rect2(f - Vector2(FLAG_ROOM, FLAG_ROOM), Vector2(FLAG_ROOM, FLAG_ROOM) * 2.0))



static func _rect(ax: int, u0: float, u1: float, w0: float, w1: float) -> Rect2:
	if u1 <= u0 or w1 <= w0:
		return Rect2()
	if ax == 0:
		return Rect2(u0, w0, u1 - u0, w1 - w0)
	return Rect2(w0, u0, w1 - w0, u1 - u0)



static func _uw(ax: int, q: Rect2) -> Array:
	if ax == 0:
		return [q.position.x, q.end.x, q.position.y, q.end.y]
	return [q.position.y, q.end.y, q.position.x, q.end.x]



static func _off(q: Rect2, keep_off: Rect2) -> Rect2:
	var best: = Rect2()
	var cands: = [
		Rect2(q.position.x, q.position.y, keep_off.position.x - q.position.x, q.size.y), 
		Rect2(keep_off.end.x, q.position.y, q.end.x - keep_off.end.x, q.size.y), 
		Rect2(q.position.x, q.position.y, q.size.x, keep_off.position.y - q.position.y), 
		Rect2(q.position.x, keep_off.end.y, q.size.x, q.end.y - keep_off.end.y), 
	]
	for c: Rect2 in cands:
		if c.size.x > 0.0 and c.size.y > 0.0 and c.get_area() > best.get_area():
			best = c
	return best








static func _fill(P: CityPlan, q: Rect2, x: Vector2, rng: RandomNumberGenerator, clusters: Array[Rect2]) -> void :
	var long_x: = q.size.x >= q.size.y
	var long_len: = q.size.x if long_x else q.size.y
	var short_len: = q.size.y if long_x else q.size.x
	var gap: = CityPlan.BLOCK_GAP * 2.0
	var n_long: = clampi(int(round(long_len / CLUSTER)), 1, 3)
	var n_short: = 2 if short_len >= TWO_ROWS else 1
	var subs: Array[Rect2] = []
	var cuts_l: = _shares(long_len, n_long, gap, rng)
	var cuts_s: = _shares(short_len, n_short, gap, rng)
	for a: Vector2 in cuts_l:
		for b: Vector2 in cuts_s:
			subs.append(Rect2(q.position.x + a.x, q.position.y + b.x, a.y, b.y) if long_x
				else Rect2(q.position.x + b.x, q.position.y + a.x, b.y, a.y))
	var open: = rng.randi() % subs.size() if subs.size() >= 3 and rng.randf() < 0.3 else -1
	for k in subs.size():
		var sub: = subs[k]
		var c: = sub.get_center()
		var rr: = P._reach(c)
		var d: = c.distance_to(x)
		if d < rr * CORE_F:
			if k == open:
				P.yards.append(sub.grow(-2.0))
				_occupy(P, sub)
				continue
			P.quarters.append(sub)
			P._microdistrict(sub, d / rr)
			_one_more(P, sub, rng, false)
			clusters.append(sub)
			_occupy(P, sub)
		elif d < rr * MID_F:
			P.quarters.append(sub)
			P._low_blocks(sub)
			_occupy(P, sub)






static func _one_more(P: CityPlan, sub: Rect2, rng: RandomNumberGenerator, another: bool) -> bool:
	var want: = 3 if minf(sub.size.x, sub.size.y) >= 52.0 and rng.randf() < INFILL else 2
	var have: = 0
	for s in P.sites:
		if s.rect.intersects(sub):
			have += 1

	if another:
		want = have + 1
	if have >= want:
		return false
	var tries: Array = []
	for along_x: bool in [true, false]:
		for edge_hi: bool in [false, true]:
			for at: float in [0.0, 1.0, 0.5]:
				tries.append([along_x, edge_hi, at])

	for i in range(tries.size() - 1, 0, -1):
		var j: = rng.randi() % (i + 1)
		var t: Array = tries[i]
		tries[i] = tries[j]
		tries[j] = t
	for t: Array in tries:
		var room: = (sub.size.x if bool(t[0]) else sub.size.y) - 2.0
		var most: = clampi(int(floor(room / PanelLayout.SECTION_L)), 1, 2)
		for secs in range(most, 0, -1):
			if P._slab(sub, bool(t[0]), secs, bool(t[1]), float(t[2]), 5 if rng.randf() < 0.5 else 4):
				have += 1
				break
		if have >= want:
			return true
	return false






static func _top_up(P: CityPlan, clusters: Array[Rect2], rng: RandomNumberGenerator) -> void :
	var target: = int(round(BLOCKS * pow(P.radius / 176.0, 2.0)))
	var order: = clusters.duplicate()
	order.sort_custom( func(a: Rect2, b: Rect2) -> bool: return a.get_area() > b.get_area())
	for _pass in 2:
		for sub: Rect2 in order:
			if P.sites.size() >= target:
				return
			_one_more(P, sub, rng, true)




static func _occupy(P: CityPlan, sub: Rect2) -> void :
	var parts: Array[Rect2] = [sub]
	for room in P.keep_off:
		var next: Array[Rect2] = []
		for q in parts:
			if not q.intersects(room):
				next.append(q)
				continue
			var cut: Rect2 = q.intersection(room)
			for c: Rect2 in [Rect2(q.position.x, q.position.y, cut.position.x - q.position.x, q.size.y), 
					Rect2(cut.end.x, q.position.y, q.end.x - cut.end.x, q.size.y), 
					Rect2(cut.position.x, q.position.y, cut.size.x, cut.position.y - q.position.y), 
					Rect2(cut.position.x, cut.end.y, cut.size.x, q.end.y - cut.end.y)]:
				if c.size.x > 0.05 and c.size.y > 0.05:
					next.append(c)
		parts = next
	P._occupied.append_array(parts)




static func _yards_off_rooms(P: CityPlan) -> void :
	var kept: Array[Rect2] = []
	for y in P.yards:
		var q: = y
		for room in P.keep_off:
			if q.size.x > 0.0 and q.intersects(room):
				q = _off(q, room.grow(1.0))

		if q.size.x > 1.0 and q.size.y > 1.0:
			kept.append(q)
	P.yards = kept



static func _shares(length: float, n: int, gap: float, rng: RandomNumberGenerator) -> Array[Vector2]:
	var w: Array = []
	var total: = 0.0
	for _k in n:
		var sh: = rng.randf_range(0.8, 1.25)
		w.append(sh)
		total += sh
	var out: Array[Vector2] = []
	var usable: = length - gap * float(n - 1)
	var at: = 0.0
	for k in n:
		var len: = usable * float(w[k]) / total
		out.append(Vector2(at, len))
		at += len + gap
	return out
