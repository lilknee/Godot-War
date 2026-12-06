class_name CityPlan
extends VillagePlan




































const CITY_F: = 0.54
const CITY_R: = Vector2(122.0, 176.0)
const AVENUE_W: = 10.0
const CROSS_W: = 9.0
const GRID_W: = 7.0



const GRID_STEP: = Vector2(0.37, 0.42)
const CORE_F: = 0.72
const MID_F: = 0.88

const SETBACK: = 3.0

const BLOCK_GAP: = 6.0
const SQUARE: = Vector2(66.0, 54.0)


const ASSAULT_MIDDLE: = 0.58
const ASSAULT_FLANK: = Vector2(0.56, 0.86)

class Site:

	var rect: = Rect2()
	var storeys: = 5

	var yard_lo: = true
	var seed: = 0


	var mall: = false

var sites: Array[Site] = []


var keep_off: Array[Rect2] = []



var as_town: = false

var yards: Array[Rect2] = []

var profile: = 0



var war_level: = 0.5


var river: = PackedVector2Array()
var river_hw: = 0.0
var bridges_at: Array = []



var water: DesertRiver.Waters = null


const WATER_PAD: = 9.0

var quarters: Array[Rect2] = []


var infill: Array[Rect2] = []




var industrial: = false
var industry = null
var industries: Array = []



var parl_at: = Vector2.INF
var parl_face: = 0
var parl_compound: = Rect2()
var parl_forecourt: = Rect2()
var parl_ground: = Rect2()
var parl_flag: = Vector2.INF
var parl_gate: = Vector2.INF

const CAPITAL: = preload("res://scripts/world/capital.gd")



static func radius_for(map_half: float) -> float:
	return clampf(map_half * CITY_F, CITY_R.x, CITY_R.y)





func assault_points() -> PackedVector2Array:


	var c: = Vector2.ZERO
	var r: = radius
	var wide: = r * ASSAULT_MIDDLE
	var flank: = Vector2(r * ASSAULT_FLANK.x, r * ASSAULT_FLANK.y)
	return PackedVector2Array([c + Vector2( - wide, 0.0), c, c + Vector2(wide, 0.0), 
		c + Vector2( - flank.x, - flank.y), c + Vector2(flank.x, - flank.y), 
		c + Vector2( - flank.x, flank.y), c + Vector2(flank.x, flank.y)])












static var rts_city_flags: bool = not UserArgs.args.has("--oldcityflags")


const RTS_OUT_F: = 0.8



static func rts_flags_here() -> bool:
	return rts_city_flags and CityAssault.on and SandboxGround.rts_staged()\
	and not SandboxGround.conquest_staged()




static func rts_along() -> Vector2:
	var f = FrontStage.front
	if f != null and (f.depots as Array).size() >= 2:
		var d: Vector2 = (f.depots[1] as Vector2) - (f.depots[0] as Vector2)
		if d.length() > 1.0:
			return d.normalized()
	return Vector2(0.0, -1.0)



func rts_flag_points() -> PackedVector2Array:
	var a: = rts_along() * radius * RTS_OUT_F
	return PackedVector2Array([ - a, Vector2.ZERO, a])




func flag_points() -> PackedVector2Array:

	if CAPITAL.on:
		return PackedVector2Array()
	return rts_flag_points() if rts_flags_here() else assault_points()





func _rts_rooms(room: float) -> void :
	keep_off.clear()
	if not rts_flags_here():
		return
	for f: Vector2 in rts_flag_points():
		keep_off.append(Rect2(f - Vector2(room, room), Vector2(room, room) * 2.0))




static func layout_points_city(map_seed: int, map_half: float, river_v: = PackedVector2Array(), 
		hw: = 0.0, town: = {}) -> PackedVector2Array:
	var v: = CityPlan.new()
	FrontLighter.shape(v, town)
	v.half = map_half
	v._rng.seed = map_seed ^ 334446
	v._front = true
	v._front_park = true
	v.spread = false
	v.river = river_v
	v.river_hw = hw
	v._lay_village()
	return v.assault_points() if CityAssault.on else v.front_points()




static func layout_bridges(map_seed: int, map_half: float, river_v: PackedVector2Array, 
		hw: float) -> Array:
	if river_v.size() < 2:
		return []
	var v: = CityPlan.new()
	v.half = map_half
	v._rng.seed = map_seed ^ 334446
	v._front = true
	v._front_park = true
	v.spread = false
	v.river = river_v
	v.river_hw = hw
	v._lay_village()
	return v.bridges_at


func _lay_village() -> void :
	if as_town:
		super._lay_village()
		return

	if InfantryCity.active():
		InfantryCity.lay(self)
		return


	industry = null
	industries.clear()
	if industrial or IndustrialTown.on:
		IndustrialTown.lay(self)
		return

	if CAPITAL.on:
		SovietCity.lay(self)
		return







	var ladder: bool = gen_shape and bool(preload("res://scripts/world/map_gen_look.gd").beside())
	if (SovietCity.on or preload("res://scripts/world/map_gen_look.gd").city_natural()) and not ladder:
		SovietCity.lay(self)
		return
	radius = radius_for(half)
	streets.clear()
	plots.clear()
	gardens.clear()
	village_junctions.clear()
	_occupied.clear()
	_plot_street = PackedInt32Array()
	sites.clear()
	yards.clear()
	quarters.clear()
	bridges_at.clear()

	_rts_rooms(SovietCity.FLAG_ROOM)
	var r: = radius
	profile = _rng.randi() % 3
	var ax: = 0 if _rng.randf() < 0.5 else 1

	if gen_shape and gen_axis >= 0:
		ax = gen_axis

	gate_doors = []
	if ladder and _gated():
		ax = 1 - gen_axis
	_shape = PackedFloat32Array()


	if gen_shape and not ladder:
		_make_shape(ax)
	var m_span: = _span(ax, 0.0, 1.04)
	var main: = _street(ax, _rng.randf_range(-2.0, 2.0), m_span.x, m_span.y, AVENUE_W, true)
	_straighten(main, 0.5)
	var c_span: = _span(1 - ax, 0.0, 0.94)
	var cross: = _street(1 - ax, _rng.randf_range(-2.0, 2.0), c_span.x, c_span.y, CROSS_W, true)
	_straighten(cross, 0.5)
	var x: = _meet(main, cross)
	village_junctions.append(x)




	var step_a: = r * _rng.randf_range(GRID_STEP.x, GRID_STEP.y)
	if ladder:
		step_a = r * float(preload("res://scripts/world/map_gen_look.gd").LADDER_RAIL)
	var off_a: = _grid_offsets(main.at, step_a, r * 0.92)
	var step_b: = r * _rng.randf_range(GRID_STEP.x, GRID_STEP.y)
	if ladder:
		step_b = r * float(preload("res://scripts/world/map_gen_look.gd").LADDER_RUNG)
	var off_b: = _grid_offsets(cross.at, step_b, r * 0.92)
	var rails: Array = [main]
	for o in off_a:
		if absf(o - main.at) < 1.0:
			continue
		var sp: = _span(ax, o, 0.98)
		if gen_shape and sp.y - sp.x < SHAPE_STREET_MIN:
			continue
		var s: = _street(ax, o, sp.x, sp.y, GRID_W, false)
		_straighten(s, 0.8)
		rails.append(s)


	if ladder and _gated():
		var side: = _gate_side(gen_axis)
		var dm: float = ((gen_gate[0] as Vector2) + (gen_gate[1] as Vector2)).length() * 0.5
		var reach_g: = _gate_len(gen_axis) - 10.0
		var out_d: = (Vector2(1.0, 0.0) if ax == 0 else Vector2(0.0, 1.0)) * side
		for rs: Street in rails:
			var e: = 1 if side > 0.0 else 0
			var te: = rs.hi if e == 1 else rs.lo
			var along: = rs.across(te)
			if absf(along) > reach_g:
				continue
			var foot: = Vector2(side * dm, along) if ax == 0 else Vector2(along, side * dm)
			gate_doors.append([rs, e, foot, out_d])


	var rail_lo: Street = main
	var rail_hi: Street = main
	for rs: Street in rails:
		if rs.at < rail_lo.at:
			rail_lo = rs
		if rs.at > rail_hi.at:
			rail_hi = rs
	var rungs: Array = [cross]
	if ladder and UserArgs.args.has("--ladderlog"):
		print("[ladder] r %.0f ax %d rails %s off_b %s" % [r, ax, str(rails.map( func(rs: Street) -> String:
			return "%.0f[%.0f..%.0f]" % [rs.at, rs.lo, rs.hi])), str(off_b.map( func(v: float) -> int: return int(v)))])
	for o in off_b:
		if absf(o - cross.at) < 1.0:
			continue
		var sp: = _span(1 - ax, o, 0.98)
		if ladder and rail_lo != rail_hi:
			if o < maxf(rail_lo.lo, rail_hi.lo) + 6.0 or o > minf(rail_lo.hi, rail_hi.hi) - 6.0:
				if UserArgs.args.has("--ladderlog"):
					print("[ladder] rung at %.0f outside the rails" % o)
				continue
			sp = Vector2(rail_lo.across(o), rail_hi.across(o))
		if gen_shape and sp.y - sp.x < SHAPE_STREET_MIN:
			continue
		var s: = _street(1 - ax, o, sp.x, sp.y, GRID_W, false)
		_straighten(s, 0.8)
		if ladder:
			s.closed = [rail_lo != rail_hi, rail_lo != rail_hi]
		rungs.append(s)


	if ladder and rungs.size() >= 2:
		var o_lo: = INF
		var o_hi: = - INF
		for rg: Street in rungs:
			o_lo = minf(o_lo, rg.at)
			o_hi = maxf(o_hi, rg.at)
		for rs: Street in rails:
			if rs == main:
				continue
			var lo: = maxf(rs.lo, o_lo - float(preload("res://scripts/world/map_gen_look.gd").LADDER_PAST))
			var hi: = minf(rs.hi, o_hi + float(preload("res://scripts/world/map_gen_look.gd").LADDER_PAST))
			if hi - lo < 10.0:
				continue
			rs.lo = lo
			rs.hi = hi

			rs.closed = [true, true]
			var pts: = PackedVector2Array()
			var n_pts: = maxi(2, int(ceil((hi - lo) / STREET_STEP)) + 1)
			for k in n_pts:
				pts.append(rs.point(lerpf(lo, hi, float(k) / float(n_pts - 1))))
			rs.pts = pts
	for s in streets:
		if s != main and s != cross:
			var other: = cross if s.axis == main.axis else main
			village_junctions.append(_meet(s, other))

	var qa: = -1.0 if _rng.randf() < 0.5 else 1.0
	var qb: = -1.0 if _rng.randf() < 0.5 else 1.0
	var sq: = _corner(x, main, cross, qa, qb, SQUARE)
	var sq_plot: = TownPlan.Plot.new()
	sq_plot.rect = sq
	sq_plot.square = true
	sq_plot.park = true
	sq_plot.front = _front_dir(main.axis, qb)
	_add_plot(sq_plot, 0)
	square_at = sq.get_center()
	park = sq


	var la: Array = off_a.duplicate()
	var lb: Array = off_b.duplicate()

	if ladder:
		la = rails.map( func(rs: Street) -> float: return rs.at)
		lb = rungs.map( func(rs: Street) -> float: return rs.at)
	la.sort()
	lb.sort()
	for i in range(la.size() - 1):
		for j in range(lb.size() - 1):
			var a0: float = float(la[i]) + _half_w(la[i], main) + STREET_VERGE + SETBACK
			var a1: float = float(la[i + 1]) - _half_w(la[i + 1], main) - STREET_VERGE - SETBACK
			var b0: float = float(lb[j]) + _half_w(lb[j], cross) + STREET_VERGE + SETBACK
			var b1: float = float(lb[j + 1]) - _half_w(lb[j + 1], cross) - STREET_VERGE - SETBACK
			if a1 - a0 < 20.0 or b1 - b0 < 20.0:
				continue

			var q: = _quarter_rect(ax, a0, a1, b0, b1)
			var d: = q.get_center().distance_to(x)
			if q.intersects(sq.grow(2.0)):
				continue
			if not _dry(q, 6.0):
				continue
			if ( not gen_shape and _far_corner(q, x) > r * 0.98) or (gen_shape and not _quarter_in(q)):
				continue

			var rr: = _reach(q.get_center())
			if d < rr * CORE_F:
				quarters.append(q)
				_microdistrict(q, d / rr)
				_occupied.append(q)
			elif d < rr * MID_F:
				quarters.append(q)
				_low_blocks(q)
				_occupied.append(q)

	for si in streets.size():
		for side: float in [-1.0, 1.0]:
			_plot_row(si, side)
	_old_town_plots_only()
	_gardens()
	if not river.is_empty() or water != null:
		_cross_river()







const SHAPE_BINS: = 72

const SHAPE_STREET_MIN: = 44.0
var _shape: = PackedFloat32Array()




func _make_shape(ax: int) -> void :
	_shape.resize(SHAPE_BINS)
	var ph: = [_rng.randf() * TAU, _rng.randf() * TAU, _rng.randf() * TAU]
	var squash: = _rng.randf_range(0.62, 0.8)
	var bay_a: = _rng.randf() * TAU
	var bay_b: = bay_a + _rng.randf_range(1.5, 4.6)
	var bay_d: = [_rng.randf_range(0.14, 0.26), _rng.randf_range(0.1, 0.22)]
	for k in SHAPE_BINS:
		var a: = TAU * float(k) / float(SHAPE_BINS)
		var along: = cos(a) if ax == 0 else sin(a)
		var across: = sin(a) if ax == 0 else cos(a)
		var v: = 1.0 / sqrt(along * along + (across / squash) * (across / squash))
		v *= 0.93 + 0.06 * sin(2.0 * a + float(ph[0])) + 0.05 * sin(3.0 * a + float(ph[1])) + 0.035 * sin(5.0 * a + float(ph[2]))
		for l in gen_lobes:
			v += 0.24 * exp( - pow(angle_difference(a, l) / 0.3, 2.0))
		v -= float(bay_d[0]) * exp( - pow(angle_difference(a, bay_a) / 0.36, 2.0))
		v -= float(bay_d[1]) * exp( - pow(angle_difference(a, bay_b) / 0.3, 2.0))
		_shape[k] = clampf(v, 0.46, 1.0)



func _reach(p: Vector2) -> float:
	if _shape.is_empty():
		return radius
	var f: = fposmod(p.angle(), TAU) / TAU * float(SHAPE_BINS)
	var i: = int(f) % SHAPE_BINS
	return radius * lerpf(_shape[i], _shape[(i + 1) % SHAPE_BINS], f - floor(f))




func _span(axis: int, o: float, k: float) -> Vector2:
	if _shape.is_empty():
		var ext: = sqrt(maxf(radius * radius - o * o, 0.0)) * k
		return Vector2( - ext, ext)
	var foot: = Vector2(0.0, o) if axis == 0 else Vector2(o, 0.0)
	if foot.length() > _reach(foot) * k:
		return Vector2.ZERO
	var out: = Vector2.ZERO
	for sgn: float in [-1.0, 1.0]:
		var t: = 0.0
		while t < radius * 1.3:
			t += 3.0
			var p: = Vector2(t * sgn, o) if axis == 0 else Vector2(o, t * sgn)
			if p.length() > _reach(p) * k:
				break
			if sgn < 0.0:
				out.x = - t
			else:
				out.y = t
	return out



func _quarter_in(q: Rect2) -> bool:
	for c in [q.position, Vector2(q.end.x, q.position.y), Vector2(q.position.x, q.end.y), q.end]:
		if (c as Vector2).length() > _reach(c) * 0.98:
			return false
	return true


func _grid_offsets(at: float, step: float, reach: float) -> Array:
	var out: = [at]
	for side in [-1.0, 1.0]:
		var o: float = at + side * step * _rng.randf_range(0.96, 1.04)
		while absf(o) < reach:
			out.append(o)
			o += side * step * _rng.randf_range(0.96, 1.04)
	return out


func _half_w(at: float, avenue: Street) -> float:
	return avenue.width * 0.5 if absf(at - avenue.at) < 1.0 else GRID_W * 0.5




func _quarter_rect(ax: int, a0: float, a1: float, b0: float, b1: float) -> Rect2:


	if ax == 0:
		return Rect2(b0, a0, b1 - b0, a1 - a0)
	return Rect2(a0, b0, a1 - a0, b1 - b0)


func _far_corner(q: Rect2, c: Vector2) -> float:
	var m: = 0.0
	for p in [q.position, Vector2(q.end.x, q.position.y), q.end, Vector2(q.position.x, q.end.y)]:
		m = maxf(m, (p as Vector2).distance_to(c))
	return m




func _straighten(s: Street, amp: float) -> void :
	s.amp = _rng.randf_range(0.0, amp)
	var n_pts: = s.pts.size()
	for k in n_pts:
		s.pts[k] = s.point(lerpf(s.lo, s.hi, float(k) / float(maxi(n_pts - 1, 1))))










func _microdistrict(q: Rect2, reach: float) -> void :
	var depth: = PanelLayout.DEPTH + PanelLayout.FACADE_T
	var tall: = _tall_here(reach)

	var pair_x: = q.size.y >= depth * 2.0 + 14.0
	var pair_z: = q.size.x >= depth * 2.0 + 14.0
	var ell: = minf(q.size.x, q.size.y) >= depth + BLOCK_GAP + 1.0 + PanelLayout.SECTION_L
	var long_len: = maxf(q.size.x, q.size.y)
	var pick: = _rng.randf()
	if long_len >= depth * 3.0 + 30.0 and minf(q.size.x, q.size.y) >= PanelLayout.SECTION_L * 2.0\
	and pick < 0.2:
		_comb(q, tall)
	elif pick < 0.38 and (pair_x or pair_z):
		_pair(q, pair_x and ( not pair_z or _rng.randf() < 0.5), tall)
	elif pick < 0.72 and ell:
		_ell(q, tall)
	else:
		_slab_and_tower(q, tall)



func _secs_on(q: Rect2, along_x: bool) -> int:
	return clampi(int(floor(((q.size.x if along_x else q.size.y) - 2.0) / PanelLayout.SECTION_L)), 1, 6)





func _slab(q: Rect2, along_x: bool, secs: int, edge_hi: bool, at: float, storeys: int) -> bool:
	var len: = PanelLayout.length_of(secs)
	var depth: = PanelLayout.DEPTH
	var t: = PanelLayout.FACADE_T * 0.5
	var r: = Rect2()
	if along_x:
		var x0: = q.position.x + t + maxf(q.size.x - len - 2.0 * t, 0.0) * clampf(at, 0.0, 1.0)
		var y0: = (q.end.y - depth - t) if edge_hi else (q.position.y + t)
		r = Rect2(x0, y0, len, depth)
	else:
		var y0: = q.position.y + t + maxf(q.size.y - len - 2.0 * t, 0.0) * clampf(at, 0.0, 1.0)
		var x0: = (q.end.x - depth - t) if edge_hi else (q.position.x + t)
		r = Rect2(x0, y0, depth, len)


	return _add_site(r, storeys, edge_hi)



func _pair(q: Rect2, along_x: bool, tall: int) -> void :
	var depth: = PanelLayout.DEPTH + PanelLayout.FACADE_T
	var n: = _secs_on(q, along_x)
	var n1: = maxi(n - (1 if _rng.randf() < 0.35 else 0), 1)
	_slab(q, along_x, n, false, _rng.randf_range(0.15, 0.85), tall)
	_slab(q, along_x, n1, true, _rng.randf_range(0.15, 0.85), tall if _rng.randf() < 0.6 else 5)
	yards.append(_court(q, along_x, depth))




func _ell(q: Rect2, tall: int) -> void :
	var depth: = PanelLayout.DEPTH + PanelLayout.FACADE_T
	var cx_hi: = _rng.randf() < 0.5
	var cz_hi: = _rng.randf() < 0.5
	var long_x: = _rng.randf() < 0.5
	var n: = _secs_on(q, long_x)
	if n >= 3 and _rng.randf() < 0.3:
		n -= 1

	if long_x:
		_slab(q, true, n, cz_hi, 1.0 if cx_hi else 0.0, tall)
	else:
		_slab(q, false, n, cx_hi, 1.0 if cz_hi else 0.0, tall)

	var room: = (q.size.y if long_x else q.size.x) - depth - BLOCK_GAP - 1.0
	var m: = clampi(int(floor(room / PanelLayout.SECTION_L)), 0, 3)
	if m >= 1:
		if long_x:
			_slab(q, false, m, cx_hi, 0.0 if cz_hi else 1.0, 5)
		else:
			_slab(q, true, m, cz_hi, 0.0 if cx_hi else 1.0, 5)
	yards.append(q.grow(-2.0))





func _slab_and_tower(q: Rect2, tall: int) -> void :
	var depth: = PanelLayout.DEPTH + PanelLayout.FACADE_T
	var along_x: = _rng.randf() < 0.5
	var edge_hi: = _rng.randf() < 0.5
	_slab(q, along_x, _secs_on(q, along_x), edge_hi, _rng.randf_range(0.2, 0.8), 5)
	var tw: = tall if tall >= 8 else 5

	var room: = (q.size.y if along_x else q.size.x) - depth - BLOCK_GAP - 1.0
	var m: = clampi(int(floor(room / PanelLayout.SECTION_L)), 0, 2)
	if tw >= 8 and _rng.randf() < 0.6:
		m = mini(m, 1)
	if m >= 1:
		_slab(q, not along_x, m, _rng.randf() < 0.5, 0.0 if edge_hi else 1.0, tw)
	yards.append(q.grow( - depth * 0.5))



func _comb(q: Rect2, tall: int) -> void :
	var depth: = PanelLayout.DEPTH + PanelLayout.FACADE_T
	var long_x: = q.size.x >= q.size.y
	var long_len: = q.size.x if long_x else q.size.y
	var short_len: = q.size.y if long_x else q.size.x
	var across_secs: = clampi(int(floor((short_len - 2.0) / PanelLayout.SECTION_L)), 1, 4)
	var n: = clampi(int(floor((long_len + 18.0) / (depth + 18.0))), 2, 4)
	var pitch: = (long_len - depth) / float(maxi(n - 1, 1))
	for k in n:
		var r: = Rect2()
		var len: = PanelLayout.length_of(across_secs)
		if long_x:
			r = Rect2(q.position.x + pitch * float(k), q.position.y + (short_len - len) * 0.5, depth - 0.3, len)
		else:
			r = Rect2(q.position.x + (short_len - len) * 0.5, q.position.y + pitch * float(k), len, depth - 0.3)
		_add_site(r, tall if k == 0 else 5, k % 2 == 0)
	yards.append(q.grow(-2.0))


func _tall_here(reach: float) -> int:
	match profile:
		1:
			return 9 if reach < 0.34 else 5
		2:
			return 9 if reach < 0.5 and _rng.randf() < 0.7 else 5
	return 5 if _rng.randf() < 0.85 else 4


func _add_site(r: Rect2, storeys: int, yard_lo: bool) -> bool:

	for k in keep_off:
		if r.intersects(k):
			return false
	var grown: = r.grow(BLOCK_GAP * 0.5)
	for s in sites:
		if s.rect.grow(BLOCK_GAP * 0.5).intersects(grown):
			return false
	if not _dry(r, 8.0):
		return false
	var s: = Site.new()
	s.rect = r
	s.storeys = storeys
	s.yard_lo = yard_lo
	s.seed = _rng.randi() & 2147483647
	sites.append(s)
	return true



func _court(q: Rect2, long_x: bool, depth: float) -> Rect2:
	if long_x:
		return Rect2(q.position.x, q.position.y + depth + 1.0, q.size.x, q.size.y - depth * 2.0 - 2.0)
	return Rect2(q.position.x + depth + 1.0, q.position.y, q.size.x - depth * 2.0 - 2.0, q.size.y)



func _low_blocks(q: Rect2) -> void :

	var long_x: = (q.size.x >= q.size.y) if _rng.randf() < 0.55 else (q.size.x < q.size.y)
	var long_len: = q.size.x if long_x else q.size.y
	var secs: = clampi(int(floor((long_len - 4.0) / PanelLayout.SECTION_L)), 1, 3)
	if _rng.randf() < 0.35:
		secs = maxi(1, secs - 1)
	var storeys: = 3 if _rng.randf() < 0.5 else 4
	var hi: = _rng.randf() < 0.5
	_slab(q, long_x, secs, hi, _rng.randf_range(0.2, 0.8), storeys)
	if _rng.randf() < 0.45 and (q.size.y if long_x else q.size.x) >= PanelLayout.DEPTH * 2.0 + 14.0:
		_slab(q, long_x, maxi(1, secs - 1), not hi, _rng.randf_range(0.2, 0.8), storeys)
	yards.append(q.grow(-4.0))




func _old_town_plots_only() -> void :
	var keep: Array = []
	var keep_street: = PackedInt32Array()
	for i in plots.size():
		var p: TownPlan.Plot = plots[i]
		if not (p.square or p.church):
			if p.rect.get_center().distance_to(square_at) < radius * CORE_F * 0.9:
				continue
			if not _dry(p.rect, 4.0):
				continue
		keep.append(p)
		keep_street.append(_plot_street[i])
	plots = keep
	_plot_street = keep_street



func _gardens() -> void :
	var row_depth: = {}
	for i in plots.size():
		var p: TownPlan.Plot = plots[i]
		if p.square or p.church:
			continue
		var si: int = _plot_street[i]
		var s: = streets[si]
		var side: = _side_of(s.axis, p.front)
		var key: = si * 2 + (1 if side > 0.0 else 0)
		if not row_depth.has(key):
			row_depth[key] = _rng.randf_range(GARDEN_ROW.x, GARDEN_ROW.y) * 0.7
		var want: = float(row_depth[key]) + _rng.randf_range( - GARDEN_JITTER, GARDEN_JITTER) * 0.6
		var ab: = _to_ab(s.axis, p.rect)
		var back: float = ab[3] if side > 0.0 else ab[2]
		var d: = want
		var g_rect: = Rect2()
		while d >= GARDEN_MIN:
			var b0: = back if side > 0.0 else back - d
			var b1: = back + d if side > 0.0 else back
			g_rect = _ab_rect(s.axis, float(ab[0]) + 0.3, float(ab[1]) - 0.3, b0, b1)
			if _rect_free(g_rect, -1) and _dry(g_rect, 3.0):
				break
			d -= 1.0
		if d < GARDEN_MIN:
			continue
		var g: = Garden.new()
		g.rect = g_rect
		g.front = p.front
		g.plot = i
		g.kind = _pick_kind(GARDEN_ODDS)
		g.angle = (PI * 0.5 if s.axis == 0 else 0.0) + _rng.randf_range(-0.03, 0.03)
		g.tint = _rng.randf()
		g.orchard = _rng.randf() < ORCHARD_SHARE
		gardens.append(g)
		_occupied.append(g_rect)





func _dry(r: Rect2, pad: float) -> bool:
	if water != null:
		return water.rect_clear(r, pad + WATER_PAD)
	if river.size() < 2:
		return true
	var reach: = river_hw + pad
	var c: = r.get_center()
	var half_diag: = r.size.length() * 0.5
	for k in range(1, river.size()):
		var a: = river[k - 1]
		var b: = river[k]
		var p: = Geometry2D.get_closest_point_to_segment(c, a, b)
		if p.distance_to(c) > half_diag + reach:
			continue
		if r.grow(reach).has_point(p):
			return false

		if Geometry2D.segment_intersects_segment(a, b, r.position, r.end) != null\
		or Geometry2D.segment_intersects_segment(a, b, Vector2(r.end.x, r.position.y), 
				Vector2(r.position.x, r.end.y)) != null:
			return false
	return true



func _cross_river() -> void :

	var line: = river
	if water != null:
		line = PackedVector2Array()
		for c in water.courses:
			if c.kind == DesertRiver.Kind.CITY:
				line = c.pts
	for s in streets:
		for i in range(1, s.pts.size()):
			for k in range(1, line.size()):
				var x = Geometry2D.segment_intersects_segment(s.pts[i - 1], s.pts[i], line[k - 1], line[k])
				if x == null:
					continue
				var dup: = false
				for bb in bridges_at:
					if (bb[0] as Vector2).distance_to(x) < 30.0:
						dup = true
				if dup or ( not s.main and _rng.randf() < 0.4):
					continue
				bridges_at.append([x, (line[k] - line[k - 1]).normalized(), s.main])





func _outline() -> void :
	if as_town:
		super._outline()
		return
	_vr = PackedFloat32Array()
	_vr.resize(BINS)
	_vr.fill(0.0)
	for p: TownPlan.Plot in plots:
		_outline_rect(p.rect)
	for g in gardens:
		_outline_rect(g.rect)
	for q in quarters:
		_outline_rect(q)
	for s in sites:
		_outline_rect(s.rect.grow(6.0))
	for s in streets:
		for q in s.pts:
			_outline_push(q)
	var floor_r: = radius * 0.5
	for i in BINS:
		_vr[i] = maxf(_vr[i], floor_r)
	var dil: = PackedFloat32Array()
	dil.resize(BINS)
	for i in BINS:
		var m: = 0.0
		for k in range(-2, 3):
			m = maxf(m, _vr[posmod(i + k, BINS)])
		dil[i] = m
	for _pass in 3:
		var soft: = dil.duplicate()
		for i in BINS:
			soft[i] = maxf(dil[i], (dil[posmod(i - 1, BINS)] + dil[i] * 2.0
				+ dil[posmod(i + 1, BINS)]) * 0.25)
		dil = soft
	_vr = dil


func summary() -> String:
	if as_town:
		return "town r %.0f m (a generated map's middle): %d houses, %d gardens, %d streets" % [radius, plots.size(), 
			gardens.size(), streets.size()]
	var tall: = 0
	for s in sites:
		if s.storeys >= 8:
			tall += 1
	return "city r %.0f m, profile %d: %d blocks (%d tall), %d quarters, %d houses, %d gardens, %d streets, %d bridges" % [
		radius, profile, sites.size(), tall, quarters.size(), plots.size(), gardens.size(), 
		streets.size(), bridges_at.size()]
