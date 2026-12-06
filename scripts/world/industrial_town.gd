class_name IndustrialTown
extends RefCounted






































static var on: = false

const WORD: = "INDUSTRIAL TOWN"







static var offered: = not UserArgs.args.has("--noindustrial")


const BAY: = 6.0

const SPANS: = [30.0, 24.0, 18.0, 12.0]


const CUT_OVER: = 0.84
const BIG_OVER: = 1.0
const LEAVE: = 0.5
const PIECE_MIN: = 0.27

const ROAD_W: = 8.0
const LANE: = Vector2(11.0, 15.0)


const LANE_ROAD_W: = 5.6

const EDGE: = 2.5

const FLAG_ROOM: = 17.5

const SQUARE: = Vector2(46.0, 38.0)

enum Kind{WORKS, WAREHOUSE, FOUNDRY, DEPOT, BOILER}
enum Roof{GABLE, MONITOR, SAWTOOTH, FLAT}
enum Clad{BRICK, SHEET_RED, SHEET_PALE, SHEET_RUST, PANEL}
enum YardKind{STOCK, SCRAP, RAIL}




class Hall:
	var rect: = Rect2()


	var naves: = 1
	var span: = 24.0
	var kind: = Kind.WORKS
	var roof: = Roof.GABLE
	var clad: = Clad.BRICK
	var eave: = 9.0
	var seed: = 0



class Tank:
	var at: = Vector2.ZERO
	var r: = 6.0
	var h: = 9.0
	var dome: = false
	var seed: = 0



class Stack:
	var at: = Vector2.ZERO
	var h: = 36.0
	var seed: = 0



class Cooler:
	var at: = Vector2.ZERO

	var r: = 9.0
	var h: = 24.0
	var seed: = 0



class Silos:
	var rect: = Rect2()
	var along_x: = true
	var n: = 4
	var r: = 4.2
	var h: = 19.0
	var tower: = Rect2()
	var seed: = 0



class Rack:
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO
	var seed: = 0



class Rail:
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO
	var wagons: Array = []



class Fence:
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO



class Yard:
	var rect: = Rect2()
	var kind: = YardKind.STOCK
	var seed: = 0



class Layout:
	var centre: = Vector2.ZERO
	var radius: = 0.0
	var halls: Array[Hall] = []
	var tanks: Array[Tank] = []
	var bunds: Array[Rect2] = []
	var stacks: Array[Stack] = []
	var coolers: Array[Cooler] = []
	var silos: Array[Silos] = []
	var racks: Array[Rack] = []
	var rails: Array[Rail] = []
	var fences: Array[Fence] = []
	var yards: Array[Yard] = []

	var grounds: Array[Rect2] = []


	var lanes: Array = []


	func shift(o: Vector2) -> void :
		centre += o
		for h in halls:
			h.rect.position += o
		for t in tanks:
			t.at += o
		for k in bunds.size():
			bunds[k] = Rect2(bunds[k].position + o, bunds[k].size)
		for s in stacks:
			s.at += o
		for k in coolers:
			k.at += o
		for s in silos:
			s.rect.position += o
			s.tower.position += o
		for r in racks:
			r.a += o
			r.b += o
		for r in rails:
			r.a += o
			r.b += o
			for w: Array in r.wagons:
				w[0] = (w[0] as Vector2) + o
		for f in fences:
			f.a += o
			f.b += o
		for y in yards:
			y.rect.position += o
		for k in grounds.size():
			grounds[k] = Rect2(grounds[k].position + o, grounds[k].size)
		for ln: Array in lanes:
			ln[0] = (ln[0] as Vector2) + o
			ln[1] = (ln[1] as Vector2) + o

	func summary() -> String:
		var wagons: = 0
		for r in rails:
			wagons += r.wagons.size()
		return "works r %.0f m: %d sheds, %d tanks, %d stacks, %d cooling towers, %d silo batteries, %d pipe runs, %d tracks (%d wagons), %d yards, %d fence runs" % [
			radius, halls.size(), tanks.size(), stacks.size(), coolers.size(), silos.size(), racks.size(), rails.size(), wagons, 
			yards.size(), fences.size()]


	func fingerprint() -> int:
		var parts: = PackedStringArray()
		for h in halls:
			parts.append("h%d,%d,%d,%d,%d,%d,%d" % [roundi(h.rect.position.x * 10.0), roundi(h.rect.position.y * 10.0), 
				roundi(h.rect.size.x * 10.0), roundi(h.rect.size.y * 10.0), h.kind, h.roof, h.seed])
		for t in tanks:
			parts.append("t%d,%d,%d" % [roundi(t.at.x * 10.0), roundi(t.at.y * 10.0), roundi(t.r * 10.0)])
		for s in stacks:
			parts.append("s%d,%d,%d" % [roundi(s.at.x * 10.0), roundi(s.at.y * 10.0), roundi(s.h * 10.0)])
		for k in coolers:
			parts.append("k%d,%d,%d" % [roundi(k.at.x * 10.0), roundi(k.at.y * 10.0), roundi(k.h * 10.0)])
		for r in rails:
			parts.append("r%d,%d,%d,%d,%d" % [roundi(r.a.x * 10.0), roundi(r.a.y * 10.0), roundi(r.b.x * 10.0), 
				roundi(r.b.y * 10.0), r.wagons.size()])
		parts.append("%d,%d,%d,%d" % [silos.size(), racks.size(), fences.size(), yards.size()])
		return hash("|".join(parts))



static func sync(cfg: MatchConfig) -> void :
	on = cfg != null and bool(cfg.get("industrial_town"))



static func asked() -> bool:
	return UserArgs.args.has("--campaignstart=industrial")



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
	var L: = Layout.new()
	L.radius = P.radius
	P.industry = L
	P.industries.clear()
	P.industries.append(L)
	var r: = P.radius
	P.profile = 0
	var ax: = 0 if rng.randf() < 0.5 else 1
	if P.gen_shape and P.gen_axis >= 0:
		ax = P.gen_axis
	_outline(P, rng, ax)

	_flag_rooms(P)

	var off_min: = FLAG_ROOM + CityPlan.AVENUE_W * 0.5 + VillagePlan.STREET_VERGE + 3.0
	var m_at: = maxf(rng.randf_range(0.17, 0.25) * r, off_min) * (-1.0 if rng.randf() < 0.5 else 1.0)
	var m_span: = P._span(ax, m_at, 1.04)
	var main: = P._street(ax, m_at, m_span.x, m_span.y, CityPlan.AVENUE_W, true)
	_straight(main)
	var c_at: = maxf(rng.randf_range(0.17, 0.25) * r, off_min) * (-1.0 if rng.randf() < 0.5 else 1.0)
	var c_span: = P._span(1 - ax, c_at, 0.96)
	var cross: = P._street(1 - ax, c_at, c_span.x, c_span.y, CityPlan.CROSS_W, true)
	_straight(cross)
	var x: = P._meet(main, cross)
	P.village_junctions.append(x)

	var todo: Array = []
	var far: = r * 1.06
	for qu in 2:
		for qw in 2:
			var pc: = SovietCity.Piece.new()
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
		var pc: SovietCity.Piece = todo.pop_back()
		var halves: = _cut(P, pc, ax, rng)
		if halves.is_empty():
			pieces.append(pc)
		else:
			todo.append_array(halves)

	var qa: = 1.0 if P._along_of(main.axis, x) >= 0.0 else -1.0
	var qb: = 1.0 if main.at >= 0.0 else -1.0
	var sq: = P._corner(x, main, cross, qa, qb, SQUARE)
	var sq_plot: = TownPlan.Plot.new()
	sq_plot.rect = sq
	sq_plot.square = true
	sq_plot.park = true
	sq_plot.front = P._front_dir(main.axis, qb)
	P._add_plot(sq_plot, 0)
	P.square_at = sq.get_center()
	P.park = sq

	var grounds: Array = []
	for pc: SovietCity.Piece in pieces:
		var q: = SovietCity._ground(P, pc, ax)
		if q.size.x < 18.0 or q.size.y < 18.0:
			continue
		if q.intersects(sq.grow(3.0)):
			q = SovietCity._off(q, sq.grow(3.0))
		for room in P.keep_off:
			if q.size.x > 0.0 and q.intersects(room):
				q = SovietCity._off(q, room.grow(1.5))
		if q.size.x < 18.0 or q.size.y < 18.0:
			continue
		if not P._dry(q, 6.0):
			continue
		grounds.append([q, pc])
	grounds.sort_custom( func(a: Array, b: Array) -> bool:
		return _worth(a[0], r) > _worth(b[0], r))
	for g: Array in grounds:
		L.grounds.append(g[0] as Rect2)
	_programme(P, L, grounds, ax, rng)
	_pipes(P, L, main, cross, rng)
	_fences(P, L, grounds, ax, rng)
	for h in L.halls:
		SovietCity._occupy(P, h.rect.grow(2.0))
	for b in L.bunds:
		SovietCity._occupy(P, b.grow(1.0))
	for s in L.silos:
		SovietCity._occupy(P, s.rect.grow(1.5))
		SovietCity._occupy(P, s.tower.grow(1.0))
	for s in L.stacks:
		SovietCity._occupy(P, Rect2(s.at - Vector2(4.0, 4.0), Vector2(8.0, 8.0)))
	for k in L.coolers:
		SovietCity._occupy(P, Rect2(k.at - Vector2(k.r + 2.0, k.r + 2.0), Vector2(k.r + 2.0, k.r + 2.0) * 2.0))
	for y in L.yards:
		SovietCity._occupy(P, y.rect)
	SovietCity._yards_off_rooms(P)
	if not P.river.is_empty() or P.water != null:
		P._cross_river()



static func _worth(q: Rect2, r: float) -> float:
	return q.get_area() * (1.25 - 0.4 * clampf(q.get_center().length() / maxf(r, 1.0), 0.0, 1.0))




static func _outline(P: CityPlan, rng: RandomNumberGenerator, ax: int) -> void :
	P._shape = PackedFloat32Array()
	if P.gen_shape:
		P._make_shape(ax)
		return
	P._shape.resize(CityPlan.SHAPE_BINS)
	var ph: = [rng.randf() * TAU, rng.randf() * TAU]
	var side: = rng.randf_range(0.8, 0.86)
	var bay_a: = rng.randf() * TAU
	var bay_d: = rng.randf_range(0.05, 0.11)
	for k in CityPlan.SHAPE_BINS:
		var a: = TAU * float(k) / float(CityPlan.SHAPE_BINS)

		var sq: = side / maxf(absf(cos(a)), absf(sin(a)))
		var v: = minf(sq, 1.0) + 0.02 * sin(3.0 * a + float(ph[0])) + 0.015 * sin(5.0 * a + float(ph[1]))
		v -= bay_d * exp( - pow(angle_difference(a, bay_a) / 0.28, 2.0))
		P._shape[k] = clampf(v, 0.74, 1.0)



static func _straight(s: VillagePlan.Street) -> void :
	s.amp = 0.0
	var n: = maxi(s.pts.size(), 2)
	var pts: = PackedVector2Array()
	for k in n:
		pts.append(s.point(lerpf(s.lo, s.hi, float(k) / float(n - 1))))
	s.pts = pts



static func _flag_rooms(P: CityPlan) -> void :
	P.keep_off.clear()
	if not CityAssault.on:
		return

	for f: Vector2 in P.flag_points():
		P.keep_off.append(Rect2(f - Vector2(FLAG_ROOM, FLAG_ROOM), Vector2(FLAG_ROOM, FLAG_ROOM) * 2.0))



static func _cut(P: CityPlan, pc: SovietCity.Piece, ax: int, rng: RandomNumberGenerator) -> Array:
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
	if longest < r * BIG_OVER and rng.randf() < 0.16:
		return []
	var cut_u: = len_u >= len_w
	var lo: = u0 if cut_u else w0
	var hi: = u1 if cut_u else w1
	if hi - lo < r * PIECE_MIN * 2.0:
		return []
	var t: = lerpf(lo, hi, rng.randf_range(0.38, 0.62))
	t = clampf(t, lo + r * PIECE_MIN, hi - r * PIECE_MIN)

	var clear: = FLAG_ROOM + ROAD_W * 0.5 + VillagePlan.STREET_VERGE
	for room in P.keep_off:
		var f: = room.get_center()
		var fu: = f.x if ax == 0 else f.y
		var fw: = f.y if ax == 0 else f.x
		var f_along: = fu if cut_u else fw
		var f_across: = fw if cut_u else fu
		if f_across < (w0 if cut_u else u0) - FLAG_ROOM or f_across > (w1 if cut_u else u1) + FLAG_ROOM:
			continue
		if absf(t - f_along) < clear:
			t = f_along + clear * (1.0 if t >= f_along else -1.0)
			if t < lo + r * PIECE_MIN or t > hi - r * PIECE_MIN:
				return []
	var s_axis: = (1 - ax) if cut_u else ax
	var span: = P._span(s_axis, t, 0.98)
	var b_lo: VillagePlan.Street = pc.by[2] if cut_u else pc.by[0]
	var b_hi: VillagePlan.Street = pc.by[3] if cut_u else pc.by[1]
	var e_lo: float = span.x if b_lo == null else b_lo.across(t)
	var e_hi: float = span.y if b_hi == null else b_hi.across(t)
	if e_hi - e_lo < CityPlan.SHAPE_STREET_MIN:
		return []
	var s: = P._street(s_axis, t, e_lo, e_hi, ROAD_W, false)
	_straight(s)
	s.closed = [b_lo != null, b_hi != null]
	for b: VillagePlan.Street in [b_lo, b_hi]:
		if b != null:
			P.village_junctions.append(s.point(e_lo if b == b_lo else e_hi))
	var a: = SovietCity.Piece.new()
	var b2: = SovietCity.Piece.new()
	for h: SovietCity.Piece in [a, b2]:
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







static func _programme(P: CityPlan, L: Layout, grounds: Array, ax: int, rng: RandomNumberGenerator) -> void :
	var role: = {}


	var needs: = [["boiler", 28.0, 46.0], ["tanks", 26.0, 30.0], ["silos", 24.0, 44.0], ["offices", 20.0, 34.0], 
		["cooler", 24.0, 26.0]]
	if grounds.size() >= 8:
		needs.append(["offices", 20.0, 34.0])
	for need: Array in needs:
		var best: = -1
		var best_area: = INF
		for i in range(2, grounds.size()):
			if role.has(i):
				continue
			var q: Rect2 = grounds[i][0]
			if minf(q.size.x, q.size.y) < float(need[1]) or maxf(q.size.x, q.size.y) < float(need[2]):
				continue
			if q.get_area() < best_area:
				best_area = q.get_area()
				best = i
		if best >= 0:
			role[best] = need[0]
	var spur: = false
	for i in grounds.size():
		var q: Rect2 = grounds[i][0]



		if String(role.get(i, "sheds")) == "offices":
			P.quarters.append(q)
		match String(role.get(i, "sheds")):
			"boiler":
				_boiler(P, L, q, ax, rng)
			"cooler":
				_cooler_piece(P, L, q, ax, rng)
			"tanks":
				_tanks(P, L, q, ax, rng)
			"silos":
				_silos(P, L, q, ax, rng)
			"offices":
				_offices(P, L, q, rng)
			_:
				if _sheds(P, L, q, ax, rng, not spur, grounds[i][1]):
					spur = true

	if not spur:
		var best: Yard = null
		for y in L.yards:
			if maxf(y.rect.size.x, y.rect.size.y) >= 36.0 and minf(y.rect.size.x, y.rect.size.y) >= 9.0\
			and (best == null or y.rect.get_area() > best.rect.get_area()):
				best = y
		if best != null:
			var yx: = best.rect.size.x >= best.rect.size.y
			L.rails.append(_spur(P, best.rect.grow(EDGE), yx, (best.rect.size.x if yx else best.rect.size.y), 
				EDGE + (best.rect.size.y if yx else best.rect.size.x) * 0.5, rng))
			best.kind = YardKind.RAIL



static func _rest(P: CityPlan, L: Layout, r: Rect2, ax: int, rng: RandomNumberGenerator) -> void :
	if r.size.x < 8.0 or r.size.y < 8.0:
		return
	if minf(r.size.x, r.size.y) >= 23.0 and maxf(r.size.x, r.size.y) >= 36.0:
		_sheds(P, L, r, ax, rng, false)
	elif minf(r.size.x, r.size.y) >= PanelLayout.DEPTH + 7.0 and maxf(r.size.x, r.size.y) >= PanelLayout.SECTION_L + 8.0 and rng.randf() < 0.5:
		_offices(P, L, r.grow(-1.0), rng)
	else:
		_yard_in(L, r.grow(-1.0), rng, YardKind.SCRAP if rng.randf() < 0.5 else YardKind.STOCK)



static func _bays(room: float, lo: int, hi: int) -> int:
	return clampi(int(floor(room / BAY)), lo, hi)





static func _sheds(P: CityPlan, L: Layout, q: Rect2, _ax: int, rng: RandomNumberGenerator, spur_free: bool, 
		pc: SovietCity.Piece = null) -> bool:
	var long_x: = q.size.x >= q.size.y
	var long_len: = (q.size.x if long_x else q.size.y) - EDGE * 2.0
	var short_len: = (q.size.y if long_x else q.size.x) - EDGE * 2.0
	if short_len < 12.0 or long_len < BAY * 4.0:
		_yard_in(L, q.grow( - EDGE), rng, YardKind.SCRAP if rng.randf() < 0.5 else YardKind.STOCK)
		return false
	var lane: = rng.randf_range(LANE.x, LANE.y)

	var rows: Array = []
	var left: = short_len
	for _k in 4:
		var fit: Array = []
		for sp: float in SPANS:
			if sp <= left:
				fit.append(sp)
		if fit.is_empty():
			break
		var sp: float = fit[rng.randi() % mini(fit.size(), 2)]
		var naves: = clampi(int(floor(left / sp)), 1, 3)
		if naves > 1 and rng.randf() < 0.4:
			naves -= 1
		rows.append([naves, sp])
		left -= float(naves) * sp + lane
		if left < 12.0:
			break

	if spur_free and rows.size() == 1 and short_len >= 18.0 * 2.0 + lane:
		var sp_a: = 24.0 if short_len >= 24.0 + 18.0 + lane else 18.0
		var room_b: = short_len - sp_a - lane
		var sp_b: = 30.0 if room_b >= 30.0 else (24.0 if room_b >= 24.0 else 18.0)
		rows = [[1, sp_a], [clampi(int(floor(room_b / sp_b)), 1, 2), sp_b]]
	var used: = lane * float(rows.size() - 1)
	for rw: Array in rows:
		used += float(rw[0]) * float(rw[1])
	var slack: = maxf(short_len - used, 0.0)

	var ends: Array = []
	if long_len > 118.0 or (long_len > 96.0 and rng.randf() < 0.5):
		var gap: = rng.randf_range(14.0, 20.0)
		var first: = float(_bays((long_len - gap) * rng.randf_range(0.42, 0.6), 5, 18)) * BAY
		var second: = float(_bays(long_len - gap - first, 4, 18)) * BAY
		ends.append(Vector2(0.0, first))
		ends.append(Vector2(first + gap, second))
	else:
		var len: = float(_bays(long_len, 4, 19)) * BAY
		ends.append(Vector2(rng.randf_range(0.0, maxf(long_len - len, 0.0)), len))
	var kinds: = [Kind.WORKS, Kind.WORKS, Kind.WAREHOUSE, Kind.FOUNDRY, Kind.DEPOT]
	var across: = EDGE + slack * rng.randf_range(0.2, 0.8)
	var across0: = across
	var took_rail: = false
	for ri in rows.size():
		var naves: = int(rows[ri][0])
		var sp: = float(rows[ri][1])
		var width: = float(naves) * sp
		for e: Vector2 in ends:

			var len: = e.y
			var at: = e.x
			if rows.size() > 1 and len > BAY * 6.0 and rng.randf() < 0.4:
				var cut: = BAY * float(rng.randi_range(1, 2))
				len -= cut
				if rng.randf() < 0.5:
					at += cut
			var h: = Hall.new()
			h.rect = _along_rect(q, long_x, EDGE + at, len, across, width)
			h.naves = naves
			h.span = sp
			h.kind = kinds[rng.randi() % kinds.size()]
			h.seed = rng.randi() & 2147483647
			_deal_look(h, sp, rng)
			L.halls.append(h)

		if ri < rows.size() - 1:
			var lane_at: = across + width
			var railed: = false
			if spur_free and not took_rail and lane >= 10.0:
				L.rails.append(_spur(P, q, long_x, long_len, lane_at + lane * 0.5, rng))
				took_rail = true
				railed = true
			L.lanes.append([_along_pt(q, long_x, 0.0, lane_at + lane * 0.5), 
				_along_pt(q, long_x, long_len + EDGE * 2.0, lane_at + lane * 0.5), lane, railed])
			if not railed:
				_lane_road(P, q, long_x, lane_at + lane * 0.5, _ax, pc)
			across += width + lane

	if ends.size() == 2:
		var gap0: float = (ends[0] as Vector2).y
		var gap1: float = (ends[1] as Vector2).x
		_yard_in(L, _along_rect(q, long_x, EDGE + gap0 + 2.0, gap1 - gap0 - 4.0, EDGE, short_len), rng, YardKind.STOCK)


	var last: Array = rows[rows.size() - 1]
	var far: = across + float(last[0]) * float(last[1])
	if short_len + EDGE - far >= 9.0:
		_yard_in(L, _along_rect(q, long_x, EDGE, long_len, far + 2.5, short_len + EDGE - far - 2.5), rng, 
			YardKind.SCRAP if rng.randf() < 0.4 else YardKind.STOCK)
	if across0 - EDGE >= 9.0:
		_yard_in(L, _along_rect(q, long_x, EDGE, long_len, EDGE, across0 - EDGE - 2.5), rng, 
			YardKind.SCRAP if rng.randf() < 0.4 else YardKind.STOCK)
	if ends.size() == 1:
		var e0: Vector2 = ends[0]
		if e0.x >= 9.0:
			_yard_in(L, _along_rect(q, long_x, EDGE, e0.x - 2.5, across0, far - across0), rng, YardKind.STOCK)
		if long_len - e0.x - e0.y >= 9.0:
			_yard_in(L, _along_rect(q, long_x, EDGE + e0.x + e0.y + 2.5, long_len - e0.x - e0.y - 2.5, across0, far - across0), rng, 
				YardKind.SCRAP if rng.randf() < 0.5 else YardKind.STOCK)
	return took_rail





static func _lane_road(P: CityPlan, q: Rect2, long_x: bool, mid: float, ax: int, pc: SovietCity.Piece) -> void :
	var s_axis: = 0 if long_x else 1
	var at: = (q.position.y if long_x else q.position.x) + mid
	var lo: = q.position.x if long_x else q.position.y
	var hi: = q.end.x if long_x else q.end.y
	var b_lo: VillagePlan.Street = null
	var b_hi: VillagePlan.Street = null
	if pc != null:

		var along_u: = s_axis == ax
		b_lo = pc.by[0] if along_u else pc.by[2]
		b_hi = pc.by[1] if along_u else pc.by[3]
		if b_lo != null:
			lo = b_lo.across(at)
		if b_hi != null:
			hi = b_hi.across(at)
	if hi - lo < 14.0:
		return
	var s: = P._street(s_axis, at, lo, hi, LANE_ROAD_W, false)
	_straight(s)
	s.closed = [b_lo != null, b_hi != null]
	for b: VillagePlan.Street in [b_lo, b_hi]:
		if b != null:
			P.village_junctions.append(s.point(lo if b == b_lo else hi))




static func _spur(P: CityPlan, q: Rect2, long_x: bool, long_len: float, mid: float, rng: RandomNumberGenerator) -> Rail:
	var rail: = Rail.new()
	var c: = q.get_center()
	var out_lo: = (c.x if long_x else c.y) < 0.0
	var t0: = EDGE + 4.0
	var t1: = long_len + EDGE - 4.0

	var step: = 0.0
	while step < P.radius:
		var t: = (t0 - step - 4.0) if out_lo else (t1 + step + 4.0)
		var p: = _along_pt(q, long_x, t, mid)
		if p.length() > P._reach(p) * 0.99:
			break
		step += 4.0
	if out_lo:
		t0 -= step
	else:
		t1 += step
	rail.a = _along_pt(q, long_x, t0, mid)
	rail.b = _along_pt(q, long_x, t1, mid)
	_wagons(rail, rng, long_x)
	return rail




static func _along_rect(q: Rect2, long_x: bool, t: float, len: float, o: float, depth: float) -> Rect2:
	if long_x:
		return Rect2(q.position.x + t, q.position.y + o, len, depth)
	return Rect2(q.position.x + o, q.position.y + t, depth, len)


static func _along_pt(q: Rect2, long_x: bool, t: float, o: float) -> Vector2:
	if long_x:
		return Vector2(q.position.x + t, q.position.y + o)
	return Vector2(q.position.x + o, q.position.y + t)



static func _deal_look(h: Hall, span: float, rng: RandomNumberGenerator) -> void :
	var pick: = rng.randf()
	match h.kind:
		Kind.FOUNDRY:
			h.eave = rng.randf_range(11.0, 13.5)
			h.roof = Roof.MONITOR
			h.clad = Clad.BRICK if pick < 0.5 else (Clad.SHEET_RUST if pick < 0.8 else Clad.PANEL)
		Kind.WAREHOUSE:
			h.eave = rng.randf_range(6.5, 8.0)
			h.roof = Roof.GABLE if pick < 0.7 else Roof.FLAT
			h.clad = Clad.SHEET_PALE if pick < 0.4 else (Clad.SHEET_RED if pick < 0.7 else Clad.PANEL)
		Kind.DEPOT:
			h.eave = rng.randf_range(6.0, 7.5)
			h.roof = Roof.SAWTOOTH if pick < 0.45 else Roof.GABLE
			h.clad = Clad.BRICK if pick < 0.6 else Clad.SHEET_RED
		Kind.BOILER:
			h.eave = rng.randf_range(12.0, 14.0)
			h.roof = Roof.FLAT
			h.clad = Clad.BRICK
		_:
			h.eave = rng.randf_range(8.0, 10.5)
			h.roof = Roof.MONITOR if span >= 24.0 and pick < 0.6 else (Roof.SAWTOOTH if pick < 0.78 else Roof.GABLE)
			var sk: = rng.randf()
			h.clad = Clad.BRICK if sk < 0.42 else (Clad.SHEET_PALE if sk < 0.62 else (Clad.SHEET_RUST if sk < 0.8
				else (Clad.PANEL if sk < 0.92 else Clad.SHEET_RED)))



const WAGON_L: = 13.2
static func _wagons(rail: Rail, rng: RandomNumberGenerator, along_x: bool) -> void :
	var len: = rail.a.distance_to(rail.b)
	var t: = rng.randf_range(6.0, 20.0)
	while t < len - WAGON_L - 4.0:
		var n: = rng.randi_range(2, 5)
		for _i in n:
			if t > len - WAGON_L - 4.0:
				break
			var mid: = rail.a.lerp(rail.b, (t + WAGON_L * 0.5) / len)
			rail.wagons.append([mid, rng.randi() % 3, along_x])
			t += WAGON_L + 0.9
		t += rng.randf_range(14.0, 40.0)




static func _boiler(P: CityPlan, L: Layout, q: Rect2, ax: int, rng: RandomNumberGenerator) -> void :
	var long_x: = q.size.x >= q.size.y
	var long_len: = (q.size.x if long_x else q.size.y) - EDGE * 2.0
	var short_len: = (q.size.y if long_x else q.size.x) - EDGE * 2.0
	var span: = 24.0 if short_len >= 38.0 else 18.0
	var len: = float(_bays(minf(long_len * 0.55, 54.0), 4, 9)) * BAY
	var at_lo: = rng.randf() < 0.5
	var h: = Hall.new()
	h.rect = _along_rect(q, long_x, EDGE if at_lo else EDGE + long_len - len, len, EDGE, span)
	h.kind = Kind.BOILER
	h.naves = 1
	h.span = span
	h.seed = rng.randi() & 2147483647
	_deal_look(h, span, rng)
	L.halls.append(h)

	var n: = 3 if rng.randf() < 0.45 else 2
	var row_o: = EDGE + span + 8.0
	var beside: = short_len - span >= 14.0
	var start: = EDGE if at_lo else EDGE + long_len - len
	var apart: = minf(13.0, (len - 8.0) / float(n - 1))
	if apart < 8.5:
		n = 2
		apart = minf(13.0, len - 8.0)
	for i in n:
		var s: = Stack.new()
		if beside:
			s.at = _along_pt(q, long_x, start + 4.0 + float(i) * apart, row_o)
		else:
			var past: = (EDGE + len + 8.0 + float(i) * 13.0) if at_lo else (EDGE + long_len - len - 8.0 - float(i) * 13.0)
			if past < EDGE + 4.0 or past > EDGE + long_len - 4.0:
				continue
			s.at = _along_pt(q, long_x, past, EDGE + span * 0.5)
		s.h = rng.randf_range(30.0, 42.0)
		s.seed = rng.randi() & 2147483647
		L.stacks.append(s)

	var rest0: = (EDGE + len + (8.0 if beside else 8.0 + float(n) * 13.0)) if at_lo else EDGE
	var rest_len: = long_len - len - (8.0 if beside else 8.0 + float(n) * 13.0)
	var took: = 0.0
	if rest_len >= 28.0 and short_len >= 24.0:
		var k: = Cooler.new()
		k.r = clampf(short_len * 0.32, 8.0, 11.5)
		k.h = k.r * rng.randf_range(2.3, 2.7)
		k.seed = rng.randi() & 2147483647
		var kt: = (rest0 + k.r + 4.0) if at_lo else (EDGE + rest_len - k.r - 4.0)
		k.at = _along_pt(q, long_x, kt, EDGE + short_len * 0.5)
		L.coolers.append(k)
		took = k.r * 2.0 + 8.0
	if rest_len - took > 12.0:
		_rest(P, L, _along_rect(q, long_x, rest0 - EDGE + took, rest_len + EDGE - took, 0.0, short_len + EDGE * 2.0) if at_lo
			else _along_rect(q, long_x, 0.0, rest_len + EDGE - took, 0.0, short_len + EDGE * 2.0), ax, rng)





static func _cooler_piece(P: CityPlan, L: Layout, q: Rect2, ax: int, rng: RandomNumberGenerator) -> void :
	var long_x: = q.size.x >= q.size.y
	var long_len: = (q.size.x if long_x else q.size.y) - EDGE * 2.0
	var short_len: = (q.size.y if long_x else q.size.x) - EDGE * 2.0
	var r: = clampf(short_len * 0.36, 8.0, 12.0)
	var at_lo: = rng.randf() < 0.5
	var took: = 0.0
	for i in 2:
		if long_len - took < r * 2.0 + 3.0 or (i == 1 and rng.randf() < 0.35):
			break
		var k: = Cooler.new()
		k.r = r * (1.0 if i == 0 else rng.randf_range(0.86, 1.0))
		k.h = k.r * rng.randf_range(2.3, 2.7)
		k.seed = rng.randi() & 2147483647
		var t: = (EDGE + took + r + 1.5) if at_lo else (EDGE + long_len - took - r - 1.5)
		k.at = _along_pt(q, long_x, t, EDGE + short_len * 0.5)
		L.coolers.append(k)
		took += r * 2.0 + 5.0
	if long_len - took > 12.0:
		_rest(P, L, _along_rect(q, long_x, (took if at_lo else 0.0), long_len + EDGE * 2.0 - took, 0.0, short_len + EDGE * 2.0), 
			ax, rng)



static func _tanks(P: CityPlan, L: Layout, q: Rect2, ax: int, rng: RandomNumberGenerator) -> void :
	var bund: = q.grow( - EDGE)

	var long_x: = bund.size.x >= bund.size.y
	var most: = 64.0
	if (bund.size.x if long_x else bund.size.y) > most:
		var rest: = bund
		if long_x:
			rest = Rect2(bund.position.x + most + 4.0, bund.position.y, bund.size.x - most - 4.0, bund.size.y)
			bund.size.x = most
		else:
			rest = Rect2(bund.position.x, bund.position.y + most + 4.0, bund.size.x, bund.size.y - most - 4.0)
			bund.size.y = most
		_rest(P, L, rest.grow(EDGE - 0.5), ax, rng)
	L.bunds.append(bund)
	var r: = clampf(minf(bund.size.x, bund.size.y) * rng.randf_range(0.2, 0.28), 4.0, 8.5)
	var gap: = rng.randf_range(4.5, 7.0)

	var short: = minf(bund.size.x, bund.size.y)
	if short < 2.0 * (r + 2.0) + r * 2.0 + gap:
		r = clampf((short - 4.0 - gap) * 0.25, 3.0, r)
	var pitch: = r * 2.0 + gap
	var nx: = maxi(1, int(floor((bund.size.x - 2.0 * (r + 2.0)) / pitch)) + 1)
	var nz: = maxi(1, int(floor((bund.size.y - 2.0 * (r + 2.0)) / pitch)) + 1)
	var x0: = bund.position.x + (bund.size.x - float(nx - 1) * pitch) * 0.5
	var z0: = bund.position.y + (bund.size.y - float(nz - 1) * pitch) * 0.5
	var dome: = rng.randf() < 0.5
	var placed: Array = []
	for i in nx:
		for j in nz:
			if nx * nz > 3 and rng.randf() < 0.14:
				continue
			var t: = Tank.new()
			t.at = Vector2(x0 + float(i) * pitch, z0 + float(j) * pitch)
			t.r = r * rng.randf_range(0.86, 1.0)
			t.h = rng.randf_range(7.5, 11.5)
			t.dome = dome if rng.randf() < 0.8 else not dome
			t.seed = rng.randi() & 2147483647
			L.tanks.append(t)
			placed.append(t)

	if not placed.is_empty():
		var fit: = Rect2(placed[0].at, Vector2.ZERO)
		for t: Tank in placed:
			fit = fit.merge(Rect2(t.at - Vector2(t.r, t.r), Vector2(t.r, t.r) * 2.0))
		L.bunds[L.bunds.size() - 1] = fit.grow(3.2).intersection(bund)



static func _silos(P: CityPlan, L: Layout, q: Rect2, ax: int, rng: RandomNumberGenerator) -> void :
	var long_x: = q.size.x >= q.size.y
	var long_len: = (q.size.x if long_x else q.size.y) - EDGE * 2.0
	var short_len: = (q.size.y if long_x else q.size.x) - EDGE * 2.0
	var s: = Silos.new()
	s.along_x = long_x
	s.r = rng.randf_range(3.8, 4.6)
	s.h = rng.randf_range(17.0, 22.0)
	var tower_l: = 9.0
	s.n = clampi(int(floor((minf(long_len, 60.0) - tower_l - 3.0) / (s.r * 2.0))), 2, 6)
	var len: = float(s.n) * s.r * 2.0
	var depth: = s.r * 4.0
	var o: = EDGE + (short_len - depth) * rng.randf_range(0.15, 0.85)
	var t0: = EDGE + rng.randf_range(0.0, maxf(long_len - len - tower_l - 3.0, 0.0))
	var tower_lo: = rng.randf() < 0.5
	if tower_lo:
		s.tower = _along_rect(q, long_x, t0, tower_l, o + depth * 0.5 - 4.5, 9.0)
		s.rect = _along_rect(q, long_x, t0 + tower_l + 3.0, len, o, depth)
	else:
		s.rect = _along_rect(q, long_x, t0, len, o, depth)
		s.tower = _along_rect(q, long_x, t0 + len + 3.0, tower_l, o + depth * 0.5 - 4.5, 9.0)
	s.seed = rng.randi() & 2147483647
	L.silos.append(s)

	var side: = short_len - depth - (o - EDGE)
	if side > 12.0:
		_rest(P, L, _along_rect(q, long_x, 0.0, long_len + EDGE * 2.0, o + depth + 3.0, side - 3.0 + EDGE), ax, rng)
	if o - EDGE > 12.0:
		_rest(P, L, _along_rect(q, long_x, 0.0, long_len + EDGE * 2.0, 0.0, o - 3.0), ax, rng)




static func _offices(P: CityPlan, L: Layout, q: Rect2, rng: RandomNumberGenerator) -> void :
	var long_x: = q.size.x >= q.size.y
	var long_len: = q.size.x if long_x else q.size.y
	var short_len: = q.size.y if long_x else q.size.x
	var secs: = clampi(int(floor((long_len - 4.0) / PanelLayout.SECTION_L)), 1, 3)
	var storeys: = 2 if rng.randf() < 0.8 else 3
	var hi: = rng.randf() < 0.5
	var made: = 0
	if P._slab(q, long_x, secs, hi, rng.randf_range(0.1, 0.9), storeys):
		made += 1
	if short_len >= PanelLayout.DEPTH * 2.0 + 16.0 and rng.randf() < 0.7:
		if P._slab(q, long_x, maxi(1, secs - (1 if rng.randf() < 0.5 else 0)), not hi, rng.randf_range(0.1, 0.9), 2):
			made += 1
	elif long_len >= PanelLayout.SECTION_L * 2.0 + PanelLayout.DEPTH + 12.0 and rng.randf() < 0.5:
		if P._slab(q, not long_x, 1, rng.randf() < 0.5, 0.0 if hi else 1.0, 2):
			made += 1
	if made > 0:
		P.yards.append(q.grow(-4.0))
	else:
		_yard_in(L, q.grow( - EDGE), rng, YardKind.STOCK)


static func _yard(L: Layout, q: Rect2, rng: RandomNumberGenerator, kind: int) -> void :
	_yard_in(L, q.grow( - EDGE), rng, kind)


static func _yard_in(L: Layout, r: Rect2, rng: RandomNumberGenerator, kind: int) -> void :
	if r.size.x < 6.0 or r.size.y < 6.0:
		return
	var y: = Yard.new()
	y.rect = r
	y.kind = kind
	y.seed = rng.randi() & 2147483647
	L.yards.append(y)




static func _pipes(P: CityPlan, L: Layout, main: VillagePlan.Street, cross: VillagePlan.Street, 
		rng: RandomNumberGenerator) -> void :
	for s: VillagePlan.Street in [main, cross]:
		var side: = 1.0 if rng.randf() < 0.5 else -1.0

		if P.park.has_area():
			var pc: = P.park.get_center()
			var p_across: = pc.y if s.axis == 0 else pc.x
			side = -1.0 if p_across > s.at else 1.0
		var o: = s.at + side * (s.width * 0.5 + VillagePlan.STREET_VERGE + 1.6)
		var lo: = s.lo + (s.hi - s.lo) * rng.randf_range(0.06, 0.16)
		var hi: = s.hi - (s.hi - s.lo) * rng.randf_range(0.06, 0.16)
		var rk: = Rack.new()
		rk.a = Vector2(lo, o) if s.axis == 0 else Vector2(o, lo)
		rk.b = Vector2(hi, o) if s.axis == 0 else Vector2(o, hi)
		rk.seed = rng.randi() & 2147483647
		L.racks.append(rk)



static func _fences(_P: CityPlan, L: Layout, grounds: Array, ax: int, rng: RandomNumberGenerator) -> void :
	for g: Array in grounds:
		var q: Rect2 = g[0]
		var pc: SovietCity.Piece = g[1]
		for k in 4:
			if pc.by[k] != null:
				continue

			var along_u: = k >= 2
			var world_x: = (ax == 0) == along_u
			var lo: = q.position.x if world_x else q.position.y
			var hi: = q.end.x if world_x else q.end.y
			var at: float
			if world_x:
				at = q.position.y - 1.2 if k % 2 == 0 else q.end.y + 1.2
			else:
				at = q.position.x - 1.2 if k % 2 == 0 else q.end.x + 1.2
			var t: = lo + rng.randf_range(0.0, 8.0)
			while t < hi - 5.0:
				var run: = minf(rng.randf_range(10.0, 34.0), hi - t)
				if rng.randf() < 0.62:
					var f: = Fence.new()
					f.a = Vector2(t, at) if world_x else Vector2(at, t)
					f.b = Vector2(t + run, at) if world_x else Vector2(at, t + run)
					L.fences.append(f)
				t += run + rng.randf_range(4.0, 16.0)
