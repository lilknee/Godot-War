class_name VillagePlan
extends FarmPlan










































class Street:

	var axis: = 0
	var width: = 6.0
	var main: = false

	var lo: = 0.0
	var hi: = 0.0

	var at: = 0.0
	var amp: = 0.0
	var wl: = 150.0
	var ph: = 0.0
	var pts: = PackedVector2Array()


	var closed: = [false, false]


	func across(t: float) -> float:
		return at + amp * sin(TAU * t / wl + ph)


	func point(t: float) -> Vector2:
		return Vector2(t, across(t)) if axis == 0 else Vector2(across(t), t)




class Garden:
	var rect: = Rect2()

	var front: = Vector2.ZERO
	var kind: = 1

	var angle: = 0.0
	var tint: = 0.5

	var orchard: = false

	var plot: = -1





class Scars extends WarScars:
	var village: VillagePlan = null



	func _find_front() -> void :
		if village == null:
			return
		var lo: = - INF
		var hi: = INF
		for s in village._p_off:
			if s < 0.0:
				lo = maxf(lo, s)
			else:
				hi = minf(hi, s)
		_front_lo = lo if lo > - INF else - village.half
		_front_hi = hi if hi < INF else village.half



	func release() -> void :
		super.release()
		village = null

	func _crater(c: Vector2, r: float) -> void :
		if village != null and village.village_gap(c) < r * 1.65 + 6.0:
			return


		if village != null and village.point_sites != null\
		and village.point_sites.gap(c) < r * 1.65 + 2.0:
			return
		super._crater(c, r)




	func _extra() -> void :
		if village == null or village.point_sites == null:
			return
		for s: PointSites.Site in village.point_sites.sites:
			for e: Array in s.craters:
				super._crater(e[0], e[1])
			for e: Array in s.burns:
				super._burn_blob(e[0], e[1], e[2], e[3], e[4])
				burns += 1

	func _burn_blob(c: Vector2, along: Vector2, la: float, lb: float, peak: = 1.0) -> void :
		if village != null and village.village_gap(c) < la * 1.25 + 6.0:
			return
		if village != null and village.point_sites != null\
		and village.point_sites.gap(c) < la * 1.25:
			return
		super._burn_blob(c, along, la, lb, peak)

	func _rasterise_track(pts: PackedVector2Array) -> void :
		if village == null:
			super._rasterise_track(pts)
			return
		var run: = PackedVector2Array()
		for p in pts:
			if village.village_gap(p) < 6.0:
				if run.size() >= 3:
					super._rasterise_track(run)
				run = PackedVector2Array()
			else:
				run.append(p)
		if run.size() >= 3:
			super._rasterise_track(run)



const VILLAGE_F: = 0.3
const VILLAGE_R: = Vector2(68.0, 108.0)

const MAIN_W: = 6.0
const LANE_W: = 4.6

const OUT_W: = 6.4

var _out_w: = OUT_W



const OUT_STRAIGHT: = 18.0
const OUT_STEP: = 6.0
const OUT_TURN: = 0.034

const OUT_GAP_PAD: = 2.6

const STREET_VERGE: = 1.4

const WANDER_AMP: = Vector2(1.0, 3.0)
const WANDER_LEN: = Vector2(120.0, 200.0)


const FRONTAGE: = Vector2(15.5, 21.5)
const YARD_DEPTH: = Vector2(16.5, 20.5)
const YARD_MIN: = 14.5


const GARDEN_ROW: = Vector2(16.0, 32.0)
const GARDEN_JITTER: = 6.0
const GARDEN_MIN: = 8.0


const SQUARE_SIZE: = Vector2(26.0, 20.0)
const CHURCH_SIZE: = Vector2(24.0, 22.0)


const RING_OFF: = 7.0
const RING_W: = 4.0
const RING_SEGS: = 96


const FIELD_KEEP: = 10.0
const TRACK_KEEP: = 7.0
const TREE_KEEP: = 26.0

const BINS: = 90


const MAP_TEXEL: = 2.0


const GARDEN_EDGE_GAIN: = 4.5

const GARDEN_ODDS: = [[FarmPlan.Kind.PLOUGH, 0.55], [FarmPlan.Kind.STUBBLE, 0.12], 
	[FarmPlan.Kind.FALLOW, 0.33]]
const ORCHARD_SHARE: = 0.62




const STREET_STEP: = 20.0

const OUT_PIECE: = 4


const STREET_LINK: = 100
const GARDEN_CELL: = 16.0

const P_SPACING: = Vector2(170.0, 240.0)
const C_SPACING: = Vector2(190.0, 300.0)


const PRIMARY_KEEP: = Vector2(0.2, 0.3)
const CROSS_KEEP: = Vector2(0.16, 0.26)

const SIDE_FLAG_F: = 0.62


const SCAR_SEVERITY: = 0.5





static var backdrop: = false
const BACKDROP_RADIUS: = 46.0



























static var old_layout: = UserArgs.args.has("--oldtownlayout")


static var old_town_spawns: = UserArgs.args.has("--oldtownspawns")
static var park_on: = not UserArgs.args.has("--nopark")

const PARK_HALF: = 300.0

const PARK_LANE_MARGIN: = 0.5
const SPREAD_HALF: = 400.0
const SPREAD_R: = Vector2(68.0, 126.0)
const SPREAD_FRONTAGE: = Vector2(19.0, 27.0)

const SPREAD_GAP: = 0.32
const SPREAD_GAP_M: = Vector2(9.0, 21.0)

const SPREAD_LANE: = Vector2(56.0, 66.0)

const PARK_SIZE: = Vector2(56.0, 46.0)

var spread: = false

var park: = Rect2()

var centre: = Vector2.ZERO


var point_sites: PointSites = null
var radius: = 90.0
var streets: Array[Street] = []



var plots: Array = []
var gardens: Array[Garden] = []


var village_roads: Array = []
var village_junctions: Array[Vector2] = []
var square_at: = Vector2.ZERO

var outs: Array[PackedVector2Array] = []

var ring: = PackedVector2Array()

var out_cross: Array[Vector2] = []


var town_blocks: Array = []




var lighter: = {}
var lanes: = true
var orchard_share: = ORCHARD_SHARE
var blocks_want: = -1
var blocks_reach: = 0.0


var frontage: = Vector2.ZERO
var blocks_point_clear: = 0.0



var plots_max: = -1
var church_want: = true


var _vr: = PackedFloat32Array()

var _occupied: Array[Rect2] = []

var _plot_street: = PackedInt32Array()
var _garden_grid: = {}




func generate(map_seed: int, map_half: float, style_v: int) -> void :
	half = map_half
	style = style_v
	_rng.seed = map_seed ^ 334446

	if campaign_angle != INF and not backdrop:
		_generate_front(map_seed)
		return



	angle = deg_to_rad(_rng.randf_range(10.0, 26.0))\
	* (1.0 if _rng.randf() < 0.5 else -1.0)
	u = Vector2(cos(angle), sin(angle))
	n = Vector2( - u.y, u.x)
	_ext = half * (absf(u.x) + absf(u.y)) + 12.0
	lines.clear()
	roads.clear()
	junctions.clear()
	squares.clear()
	_road_gaps.clear()
	_free_segs.clear()
	spread = half >= SPREAD_HALF and not old_layout and not backdrop
	radius = clampf(half * VILLAGE_F, VILLAGE_R.x, SPREAD_R.y if spread else VILLAGE_R.y)
	if backdrop:
		radius = BACKDROP_RADIUS
	_lay_village()

	TownBlocks.plan(self, map_seed)
	_outline()
	_lay_primaries()
	_lay_crosses()
	_sow_fields()
	_lay_outs()
	_build_lines()
	_cut_road_gaps()
	_lay_tracks()
	_village_roads()
	_lay_park_paths()
	_lay_ring()
	_lay_field_tracks()
	_pick_squares()


	if backdrop:
		_bake_map()
		return
	works = VillageWorks.new()
	works.generate(self, map_seed)
	_bake_map()



	point_sites = PointSites.plan(self, map_seed)
	if point_sites != null:
		point_sites.patch_map(self)
	var sc: = Scars.new()
	sc.village = self
	sc.generate(self, map_seed, SCAR_SEVERITY)
	scars = sc

















var _front_park: = true

var _end_joined: = {}


const OUT_JOIN: = 26.0

const POINT_END_IN: = 4.0



func front_mode() -> bool:
	return _front


func _generate_front(map_seed: int) -> void :
	_front = true
	nature = campaign_nature
	_front_park = nature.town_park if nature != null else true
	if nature != null:
		_out_w = float(nature.dials.get("road_w", OUT_W))
	_em = 0.5
	angle = campaign_angle
	u = Vector2(cos(angle), sin(angle))
	n = Vector2( - u.y, u.x)
	warp = campaign_warp
	_ext = half * (absf(u.x) + absf(u.y)) + 12.0 + (warp.reach * 1.05 if warp != null else 0.0)
	var org: = origin if origin != Vector2.INF else campaign_next_origin
	if org == Vector2.INF:
		org = Vector2.ZERO
	_org = org
	_org_s = org.dot(n)
	_org_t = org.dot(u)
	lines.clear()
	roads.clear()
	junctions.clear()
	squares.clear()
	_road_gaps.clear()
	_free_segs.clear()
	_line_of.clear()
	_shares.clear()
	_end_joined.clear()
	woods.clear()
	front_roads.clear()
	spread = false
	radius = clampf(half * VILLAGE_F, VILLAGE_R.x, VILLAGE_R.y)

	if nature != null:
		FrontLighter.shape(self, nature.town_at(org))
	_lay_village()
	TownBlocks.plan(self, map_seed)


	if plots_max >= 0:
		_trim_houses(plots_max)
		_fit_radius()
	_outline()
	_after_village(map_seed)
	_lay_primaries_front()
	_lay_crosses_front()
	_sow_fields_front()
	_lay_outs_front()
	_split_runs = true
	super._build_lines()
	_cut_road_gaps()
	_lay_tracks()
	_village_roads()
	_lay_park_paths()
	_lay_street_runs()
	_lay_ring()
	_lay_field_tracks()
	_pick_squares()
	if nature != null:
		woods = nature.woods_near(Rect2(_org - Vector2(half, half), Vector2(half, half) * 2.0))
	for ln in lines:
		if ln.primary and ln.index < _p_g.size() and belts_wanted.has(_p_g[ln.index]):
			ln.belt = int(belts_wanted[_p_g[ln.index]])

	works = FrontWorks.new()
	works.generate(self, map_seed)
	if origin == Vector2.INF and not campaign_next_runs.is_empty():
		works.runs.append_array(campaign_next_runs)
	if not extra_runs.is_empty():
		works.runs.append_array(extra_runs)
	if not extra_runs.is_empty() or (origin == Vector2.INF and not campaign_next_runs.is_empty()):
		works.took_runs()

	_after_works(map_seed)
	if layout_only:
		return
	_bake_map()
	point_sites = PointSites.plan(self, map_seed)
	if point_sites != null:
		point_sites.patch_map(self)
	var sc: = Scars.new()
	sc.village = self
	sc.no_textures = no_textures

	sc.seeded = false
	sc.generate(self, map_seed, SCAR_SEVERITY)
	scars = sc




func _after_village(_map_seed: int) -> void :
	pass




func _after_works(_map_seed: int) -> void :
	pass



func _line_keep(p: Vector2) -> bool:
	return village_gap(p) > TREE_KEEP







func _lay_outs_front() -> void :
	outs.clear()
	if nature == null:
		_lay_outs()
		return
	var ends: Array = []
	for si in streets.size():
		var s: = streets[si]
		if not s.main:
			continue
		for end in 2:
			var t: = s.lo if end == 0 else s.hi
			var dirv: = -1.0 if end == 0 else 1.0
			var p: = s.point(t)
			ends.append([p, (s.point(t + dirv * 3.0) - p).normalized(), Vector2i(si, end)])
	var box: = Rect2(_org - Vector2(half, half), Vector2(half, half) * 2.0)
	for line in nature.roads_near(box.grow(24.0)):
		var pieces: Array[PackedVector2Array] = []
		var heads: Array = []
		var run: = PackedVector2Array()
		var start_v: = false
		var prev: = Vector2.INF
		var prev_map: = false
		var prev_v: = true
		for q in line:
			var p: = q - _org
			var ok_map: = _inside(p, _em)
			var ok_v: = village_gap(p) > OUT_JOIN
			if ok_map and ok_v:
				if run.is_empty():
					start_v = prev != Vector2.INF and prev_map and not prev_v
					if prev != Vector2.INF and not prev_map:
						run.append(_to_edge(p, prev))
				run.append(p)
			elif not run.is_empty():
				var end_v: = ok_map and not ok_v
				if not ok_map:
					run.append(_to_edge(prev, p))
				pieces.append(run)
				heads.append([start_v, end_v])
				run = PackedVector2Array()
			prev = p
			prev_map = ok_map
			prev_v = ok_v
		if run.size() >= 2:
			pieces.append(run)
			heads.append([start_v, false])
		for pi in pieces.size():
			var pts: PackedVector2Array = pieces[pi]
			if pts.size() < 2:
				continue
			var at_start: bool = heads[pi][0]
			var at_end: bool = heads[pi][1]
			if at_end and not at_start:
				pts.reverse()
				at_start = true
				at_end = false
			var out: = PackedVector2Array()
			if at_start:
				out.append_array(_join_street(ends, pts[0], (pts[1] - pts[0]).normalized()))
			out.append_array(pts)
			if at_end:
				var tail: = _join_street(ends, pts[pts.size() - 1], 
					(pts[pts.size() - 2] - pts[pts.size() - 1]).normalized())
				tail.reverse()
				out.append_array(tail)
			if out.size() >= 3:
				outs.append(out)
				front_roads.append(out)
	_lay_gate_links()



func _gated() -> bool:
	return gen_shape and gen_gate.size() >= 5 and bool(preload("res://scripts/world/map_gen_look.gd").beside())



func _gate_len(ax: int) -> float:
	var g: Vector2 = gen_gate[0]
	return absf(g.x if ax == 0 else g.y)



func _gate_side(ax: int) -> float:
	var g: Vector2 = gen_gate[0]
	return signf(g.y if ax == 0 else g.x)




func _gate_villages() -> Array:
	return [[self, Vector2.ZERO]] if _gated() else []





func _lay_gate_links() -> void :
	for gv: Array in _gate_villages():
		var v: VillagePlan = gv[0]
		var o: Vector2 = gv[1]
		for door: Array in v.gate_doors:
			var st: Street = door[0]
			var end: int = int(door[1])
			var si: = streets.find(st)
			if si < 0 or _end_joined.has(Vector2i(si, end)):
				continue
			var t: = st.lo if end == 0 else st.hi
			var dirv: = -1.0 if end == 0 else 1.0
			var p0: = st.point(t)
			var d: = (st.point(t + dirv * 3.0) - p0).normalized()
			var g: Vector2 = (door[2] as Vector2) + o
			if p0.distance_to(g) < 4.0:
				continue
			var link: = _join_curve(p0, d, g, door[3] as Vector2)
			link.append(g)
			outs.append(link)
			front_roads.append(link)
			_end_joined[Vector2i(si, end)] = true






func _join_street(ends: Array, r: Vector2, dout: Vector2) -> PackedVector2Array:
	var best: = -1
	var best_c: = INF



	var east: = EastTowns.active()
	for k in ends.size():
		var e: Array = ends[k]
		var p: Vector2 = e[0]
		var d: Vector2 = e[1]
		var to: = r - p
		var c: = to.length() + (1.0 - d.dot(to.normalized())) * 40.0
		if _end_joined.has(e[2]):
			c += 90.0
		if east and _through_yards(_join_curve(p, d, r, dout)):
			c += JOIN_THROUGH_YARDS
		if c < best_c:
			best_c = c
			best = k
	if best < 0:
		return PackedVector2Array()
	var e: Array = ends[best]
	_end_joined[e[2]] = true
	return _join_curve(e[0], e[1], r, dout)



const JOIN_THROUGH_YARDS: = 2000.0




func _join_curve(p0: Vector2, d: Vector2, r: Vector2, dout: Vector2) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var l: = p0.distance_to(r)
	var p1: Vector2 = p0 + d * maxf(l * 0.4, OUT_STRAIGHT)
	var p2: Vector2 = r - dout * l * 0.4
	var steps: = maxi(2, int(ceil(l / OUT_STEP)))
	for k in steps:
		var t: = float(k) / float(steps)
		var a: = 1.0 - t
		out.append(p0 * (a * a * a) + p1 * (3.0 * a * a * t) + p2 * (3.0 * a * t * t) + r * (t * t * t))
	return out



func _through_yards(pts: PackedVector2Array) -> bool:
	for q in pts:
		for o: Rect2 in _occupied:
			if o.grow(_out_w * 0.5 + 0.5).has_point(q):
				return true
	return false






func front_points() -> PackedVector2Array:
	var main: Street = null
	for s in streets:
		if s.main:
			main = s
			break
	if main == null:
		return PackedVector2Array([square_at])
	return PackedVector2Array([main.point(main.lo + POINT_END_IN), square_at, 
		main.point(main.hi - POINT_END_IN)])




static func layout_points(map_seed: int, map_half: float, park: = true, 
		town: = {}) -> PackedVector2Array:
	var v: = VillagePlan.new()
	v.half = map_half
	v._rng.seed = map_seed ^ 334446
	v._front = true
	v._front_park = park
	v.spread = false
	v.radius = clampf(map_half * VILLAGE_F, VILLAGE_R.x, VILLAGE_R.y)
	FrontLighter.shape(v, town)
	v._lay_village()
	return v.front_points()











var gen_shape: = false
var gen_axis: = -1
var gen_lobes: = PackedFloat32Array()




var gen_gate: Array = []
var gate_end: = -1



var gate_doors: Array = []


func _lay_village() -> void :
	streets.clear()
	plots.clear()
	gardens.clear()
	village_junctions.clear()
	_occupied.clear()
	_plot_street = PackedInt32Array()
	var r: = radius
	var ax: = 0 if _rng.randf() < 0.5 else 1
	if gen_shape and gen_axis >= 0:
		ax = gen_axis


	var ribbon: = (Autumn.on and _front) or gen_shape
	var long_k: = 1.72 if ribbon else 1.0


	var end_lo: = 1.0
	var end_hi: = 1.0
	var cross_at: = 0.0
	var cross_lo: = 1.0
	var cross_hi: = 1.0
	if gen_shape:
		long_k = _rng.randf_range(1.3, 1.7)
		end_lo = _rng.randf_range(0.7, 1.1)
		end_hi = _rng.randf_range(0.7, 1.1)
		cross_at = _rng.randf_range(-0.4, 0.4) * r
		cross_lo = _rng.randf_range(0.55, 1.25)
		cross_hi = _rng.randf_range(0.55, 1.25)


		if bool(preload("res://scripts/world/map_gen_look.gd").linear()):
			long_k = remap(long_k, 1.3, 1.7, preload("res://scripts/world/map_gen_look.gd").LONG_K.x, preload("res://scripts/world/map_gen_look.gd").LONG_K.y)
			cross_lo *= preload("res://scripts/world/map_gen_look.gd").CROSS_K
			cross_hi *= preload("res://scripts/world/map_gen_look.gd").CROSS_K
	var m_at: = _rng.randf_range(-5.0, 5.0)
	var m_lo: = - r * _rng.randf_range(0.95, 1.08) * long_k * end_lo
	var m_hi: = r * _rng.randf_range(0.95, 1.08) * long_k * end_hi

	if _gated():
		var reach: = minf(_gate_len(ax), r * float(preload("res://scripts/world/map_gen_look.gd").GATE_LEN))\
		- float(preload("res://scripts/world/map_gen_look.gd").GATE_END_IN)
		m_lo = maxf(m_lo, - reach)
		m_hi = minf(m_hi, reach)
	var main: = _street(ax, m_at, m_lo, m_hi, MAIN_W, true)
	var cross_k: = 0.62 if ribbon else 1.0
	var cross: = _street(1 - ax, _rng.randf_range(-6.0, 6.0) + cross_at, 
		- r * _rng.randf_range(0.78, 0.94) * cross_k * cross_lo, r * _rng.randf_range(0.78, 0.94) * cross_k * cross_hi, MAIN_W, true)
	var x: = _meet(main, cross)
	village_junctions.append(x)



	gate_end = -1
	gate_doors = []
	if _gated():
		var h1: bool = bool(gen_gate[3])
		var h2: bool = bool(gen_gate[4])
		gate_end = 0 if (h1 and not h2) else (1 if (h2 and not h1) else (0 if _rng.randf() < 0.5 else 1))
		var out_d: = (Vector2(1.0, 0.0) if ax == 0 else Vector2(0.0, 1.0)) * (1.0 if gate_end == 1 else -1.0)
		var to_road: = (Vector2(0.0, 1.0) if ax == 0 else Vector2(1.0, 0.0)) * _gate_side(ax)
		gate_doors = [[main, gate_end, gen_gate[gate_end], (out_d + to_road).normalized()]]
		if _rng.randf() < float(preload("res://scripts/world/map_gen_look.gd").GATE_T):
			var far_t: = main.hi if gate_end == 0 else main.lo
			var road_s: = _gate_side(ax)
			var mid_at: = main.across(far_t)
			var tee_road: Vector2 = preload("res://scripts/world/map_gen_look.gd").TEE_ROAD
			var tee_away: Vector2 = preload("res://scripts/world/map_gen_look.gd").TEE_AWAY
			var arm_road: = _rng.randf_range(tee_road.x, tee_road.y)
			var arm_away: = _rng.randf_range(tee_away.x, tee_away.y)
			var t_lo: = mid_at - (arm_road if road_s < 0.0 else arm_away)
			var t_hi: = mid_at + (arm_away if road_s < 0.0 else arm_road)
			var tee: = _street(1 - ax, far_t, t_lo, t_hi, LANE_W, false)

			tee.closed = [true, true]
			main.closed[1 - gate_end] = true



	for side: float in ([1.0, -1.0] if lanes else []):
		if _rng.randf() > (0.75 if side > 0.0 else 0.55):
			continue
		var off: = _rng.randf_range(44.0, 54.0)
		if spread:
			off = _rng.randf_range(SPREAD_LANE.x, SPREAD_LANE.y)
		var at: = main.at + side * off
		if at < cross.lo + 10.0 or at > cross.hi - 10.0:
			continue
		var along: = _along_of(main.axis, x)
		var lane: = _street(main.axis, at, along - r * _rng.randf_range(0.4, 0.76), 
			along + r * _rng.randf_range(0.4, 0.76), LANE_W, false)
		village_junctions.append(_meet(lane, cross))




	var qa: = -1.0 if _rng.randf() < 0.5 else 1.0
	var qb: = -1.0 if _rng.randf() < 0.5 else 1.0


	var with_park: = park_on and not old_layout and not backdrop\
	and (half >= PARK_HALF or (_front and _front_park))
	var sq: = _corner(x, main, cross, qa, qb, PARK_SIZE if with_park else SQUARE_SIZE)
	if with_park:
		_lane_past(sq, main, cross, qb)
	var sq_plot: = TownPlan.Plot.new()
	sq_plot.rect = sq
	sq_plot.square = true
	sq_plot.park = with_park
	sq_plot.front = _front_dir(main.axis, qb)
	_add_plot(sq_plot, 0)
	square_at = sq.get_center()
	park = sq if with_park else Rect2()
	var ch: = _corner(x, main, cross, - qa, qb, CHURCH_SIZE)
	if church_want and _rect_free(ch, 0):
		var ch_plot: = TownPlan.Plot.new()
		ch_plot.rect = ch
		ch_plot.church = true
		ch_plot.front = _front_dir(main.axis, qb)
		_add_plot(ch_plot, 0)


	for si in streets.size():
		for side: float in [-1.0, 1.0]:
			_plot_row(si, side)



	if plots_max >= 0:
		var want: = plots_max + (BLOCK_YARDS if blocks_want > 0 else 0)
		var yards: = 0
		for p: TownPlan.Plot in plots:
			if not (p.square or p.church):
				yards += 1
		if yards < want and _relaid < RELAY_MOST:
			_relaid += 1
			radius *= RELAY_GROW
			_lay_village()
			return
		_keep_plots(want, x)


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


			var gk: = (float(preload("res://scripts/world/map_gen_look.gd").GARDEN_K) if gen_shape and bool(preload("res://scripts/world/map_gen_look.gd").linear()) else (1.75 if ribbon else 1.0))
			row_depth[key] = _rng.randf_range(GARDEN_ROW.x, GARDEN_ROW.y) * gk
		var want: = float(row_depth[key]) + _rng.randf_range( - GARDEN_JITTER, GARDEN_JITTER)


		if _gated() and s.axis == streets[0].axis and side == _gate_side(s.axis):
			want = minf(want, float(preload("res://scripts/world/map_gen_look.gd").GATE_GARDEN))
		var ab: = _to_ab(s.axis, p.rect)
		var back: float = ab[3] if side > 0.0 else ab[2]
		var d: = want
		var g_rect: = Rect2()
		while d >= GARDEN_MIN:
			var b0: = back if side > 0.0 else back - d
			var b1: = back + d if side > 0.0 else back
			g_rect = _ab_rect(s.axis, float(ab[0]) + 0.3, float(ab[1]) - 0.3, b0, b1)
			if _rect_free(g_rect, -1):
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
		g.orchard = _rng.randf() < orchard_share
		gardens.append(g)
		_occupied.append(g_rect)







const KEEP_ON: = 9.0


func _keep_plots(n: int, x: Vector2) -> void :
	var houses: Array = []
	for i in plots.size():
		var p: TownPlan.Plot = plots[i]
		if p.square or p.church:
			continue
		houses.append([p.rect.get_center().distance_to(x), i])
	houses.sort_custom( func(a: Array, b: Array) -> bool:
		return float(a[0]) < float(b[0]) - 0.0001 or (absf(float(a[0]) - float(b[0])) <= 0.0001 and int(a[1]) < int(b[1])))
	var keep: = {}
	for k in mini(maxi(n, 0), houses.size()):
		keep[int(houses[k][1])] = true
	var kept: Array = []
	var kept_street: = PackedInt32Array()
	_occupied.clear()
	for i in plots.size():
		var p: TownPlan.Plot = plots[i]
		if not (p.square or p.church or keep.has(i)):
			continue
		kept.append(p)
		kept_street.append(_plot_street[i])
		_occupied.append(p.rect)
	plots = kept
	_plot_street = kept_street
	_fit_streets(x)



const BLOCK_YARDS: = 2

const RELAY_GROW: = 1.3
const RELAY_MOST: = 4
var _relaid: = 0





const FIT_LEAST: = 20.0


func _fit_radius() -> void :
	var far: = FIT_LEAST
	for p: TownPlan.Plot in plots:
		for q in [p.rect.position, p.rect.end, Vector2(p.rect.position.x, p.rect.end.y), Vector2(p.rect.end.x, p.rect.position.y)]:
			far = maxf(far, (q as Vector2).distance_to(centre))
	for b: CityPlan.Site in town_blocks:
		far = maxf(far, b.rect.get_center().distance_to(centre) + b.rect.size.length() * 0.5)
	radius = far
	for p: TownPlan.Plot in plots:
		p.reach = clampf(p.rect.get_center().distance_to(centre) / maxf(radius, 1.0), 0.0, 1.4)



func _fit_streets(x: Vector2) -> void :
	for si in streets.size():
		var s: = streets[si]
		var ax: = _along_of(s.axis, x)
		var lo: = ax - s.width
		var hi: = ax + s.width
		for i in plots.size():
			var p: TownPlan.Plot = plots[i]

			if _plot_street[i] != si and not ((p.square or p.church) and si == 1):
				continue
			var ab: = _to_ab(s.axis, p.rect)
			lo = minf(lo, float(ab[0]) - KEEP_ON)
			hi = maxf(hi, float(ab[1]) + KEEP_ON)
		lo = maxf(lo, s.lo)
		hi = minf(hi, s.hi)
		if hi - lo < 1.0 or (is_equal_approx(lo, s.lo) and is_equal_approx(hi, s.hi)):
			continue
		s.lo = lo
		s.hi = hi
		var pts: = PackedVector2Array()
		var n_pts: = maxi(2, int(ceil((hi - lo) / STREET_STEP)) + 1)
		for k in n_pts:
			pts.append(s.point(lerpf(lo, hi, float(k) / float(n_pts - 1))))
		s.pts = pts





func _trim_houses(n: int) -> void :
	var x: Vector2 = village_junctions[0] if not village_junctions.is_empty() else square_at
	var houses: Array = []
	for i in plots.size():
		var p: TownPlan.Plot = plots[i]
		if p.square or p.church or p.block:
			continue
		houses.append([p.rect.get_center().distance_to(x), i])
	if houses.size() <= maxi(n, 0):
		return
	houses.sort_custom( func(a: Array, b: Array) -> bool:
		return float(a[0]) > float(b[0]) + 0.0001 or (absf(float(a[0]) - float(b[0])) <= 0.0001 and int(a[1]) > int(b[1])))
	var drop: = {}
	for k in houses.size() - maxi(n, 0):
		drop[int(houses[k][1])] = true
	var remap: = {}
	var kept: Array = []
	var kept_street: = PackedInt32Array()
	for i in plots.size():
		if drop.has(i):
			continue
		remap[i] = kept.size()
		kept.append(plots[i])
		kept_street.append(_plot_street[i])
	plots = kept
	_plot_street = kept_street
	var kept_g: Array[Garden] = []
	for g in gardens:
		if g.plot >= 0 and not remap.has(g.plot):
			continue
		if g.plot >= 0:
			g.plot = int(remap[g.plot])
		kept_g.append(g)
	gardens = kept_g
	_occupied.clear()
	for p: TownPlan.Plot in plots:
		_occupied.append(p.rect)
	for g in gardens:
		_occupied.append(g.rect)
	_fit_streets(x)


func _street(axis: int, at: float, lo: float, hi: float, w: float, main: bool) -> Street:
	var s: = Street.new()
	s.axis = axis
	s.at = at
	s.lo = lo
	s.hi = hi
	s.width = w
	s.main = main
	s.amp = _rng.randf_range(WANDER_AMP.x, WANDER_AMP.y) * (1.0 if main else 0.6)
	s.wl = _rng.randf_range(WANDER_LEN.x, WANDER_LEN.y)
	s.ph = _rng.randf() * TAU
	var pts: = PackedVector2Array()
	var n_pts: = maxi(2, int(ceil((hi - lo) / STREET_STEP)) + 1)
	for k in n_pts:
		pts.append(s.point(lerpf(lo, hi, float(k) / float(n_pts - 1))))
	s.pts = pts
	streets.append(s)
	return s





func _meet(a: Street, b: Street) -> Vector2:
	var ta: = b.at
	for _i in 4:
		ta = b.across(a.across(ta))
	return a.point(ta)


func _along_of(axis: int, p: Vector2) -> float:
	return p.x if axis == 0 else p.y



func _ab_rect(axis: int, a0: float, a1: float, b0: float, b1: float) -> Rect2:
	if axis == 0:
		return Rect2(a0, b0, a1 - a0, b1 - b0)
	return Rect2(b0, a0, b1 - b0, a1 - a0)



func _to_ab(axis: int, r: Rect2) -> Array:
	if axis == 0:
		return [r.position.x, r.end.x, r.position.y, r.end.y]
	return [r.position.y, r.end.y, r.position.x, r.end.x]



func _front_dir(axis: int, side: float) -> Vector2:
	if axis == 0:
		return Vector2(0.0, - side)
	return Vector2( - side, 0.0)


func _side_of(axis: int, front: Vector2) -> float:
	return - front.y if axis == 0 else - front.x




func _across_line(s: Street, t0: float, t1: float, side: float) -> float:
	var ext: = - INF if side > 0.0 else INF
	var t: = t0
	while true:
		var c: = s.across(t)
		ext = maxf(ext, c) if side > 0.0 else minf(ext, c)
		if t >= t1:
			break
		t = minf(t + 2.0, t1)
	return ext + side * (s.width * 0.5 + STREET_VERGE)


func _band_rect(axis: int, t0: float, t1: float, line: float, side: float, depth: float) -> Rect2:
	if side > 0.0:
		return _ab_rect(axis, t0, t1, line, line + depth)
	return _ab_rect(axis, t0, t1, line - depth, line)





func _corner(x: Vector2, main: Street, cross: Street, qa: float, qb: float, 
		size: Vector2) -> Rect2:
	var a: = _along_of(main.axis, x) + qa * (cross.width * 0.5 + STREET_VERGE + 0.6)
	var rect: = Rect2()
	for _k in 16:
		var a1: = a + qa * size.x
		var line: = _across_line(main, minf(a, a1), maxf(a, a1), qb)
		var b1: = line + qb * size.y
		rect = _ab_rect(main.axis, minf(a, a1), maxf(a, a1), minf(line, b1), maxf(line, b1))
		if _clear_of_street(rect, cross):
			break
		a += qa * 0.7
	return rect











func _lane_past(park_r: Rect2, main: Street, cross: Street, side: float) -> void :
	var ab: = _to_ab(main.axis, park_r)
	var far: float = ab[3] if side > 0.0 else ab[2]
	var moved: = false
	for s in streets:
		if s.main or s.axis != main.axis or signf(s.at - main.at) != side:
			continue
		var t0: = maxf(float(ab[0]), s.lo)
		var t1: = minf(float(ab[1]), s.hi)
		if t1 < t0:
			continue

		var gap: = INF
		var steps: = maxi(1, int(ceil(t1 - t0)))
		for k in steps + 1:
			gap = minf(gap, (s.across(lerpf(t0, t1, float(k) / float(steps))) - far) * side)
		var clear: = gap - s.width * 0.5 - STREET_VERGE
		if clear >= 0.0:
			continue
		s.at += side * (PARK_LANE_MARGIN - clear)
		var n_pts: = s.pts.size()
		for k in n_pts:
			s.pts[k] = s.point(lerpf(s.lo, s.hi, float(k) / float(n_pts - 1)))
		if side > 0.0 and s.at > cross.hi - 10.0:
			_carry_on(cross, s.at + 10.0)
		elif side < 0.0 and s.at < cross.lo + 10.0:
			_carry_on(cross, s.at - 10.0)
		moved = true
	if moved:

		village_junctions.resize(1)
		for s in streets:
			if not s.main:
				village_junctions.append(_meet(s, cross))



func _carry_on(s: Street, t: float) -> void :
	if t > s.hi:
		var from: = s.hi
		var n: = maxi(1, int(ceil((t - from) / STREET_STEP)))
		for k in range(1, n + 1):
			s.pts.append(s.point(lerpf(from, t, float(k) / float(n))))
		s.hi = t
	elif t < s.lo:
		var from: = s.lo
		var n: = maxi(1, int(ceil((from - t) / STREET_STEP)))
		var head: = PackedVector2Array()
		for k in range(n, 0, -1):
			head.append(s.point(lerpf(from, t, float(k) / float(n))))
		head.append_array(s.pts)
		s.pts = head
		s.lo = t


func _add_plot(p: TownPlan.Plot, street: int) -> void :
	p.town = 0
	p.reach = clampf(p.rect.get_center().distance_to(centre) / maxf(radius, 1.0), 0.0, 1.4)
	plots.append(p)
	_plot_street.append(street)
	_occupied.append(p.rect)




func _plot_row(si: int, side: float) -> void :
	var s: = streets[si]
	var t: = s.lo + _rng.randf_range(1.5, 5.0)
	var fr: = SPREAD_FRONTAGE if spread else FRONTAGE
	if frontage != Vector2.ZERO:
		fr = frontage
	for _guard in 90:
		var f: = _rng.randf_range(fr.x, fr.y)
		var t1: = t + f
		if t1 > s.hi - 1.0:
			break
		var line: = _across_line(s, t, t1, side)
		var depth: = _rng.randf_range(YARD_DEPTH.x, YARD_DEPTH.y)
		var rect: = Rect2()
		while depth >= YARD_MIN:
			rect = _band_rect(s.axis, t, t1, line, side, depth)
			if _rect_free(rect, si):
				break
			depth -= 1.0
		if depth < YARD_MIN:
			t += 2.5
			continue
		var p: = TownPlan.Plot.new()
		p.rect = rect
		p.front = _front_dir(s.axis, side)
		p.corner = false
		_add_plot(p, si)

		t = t1 + _rng.randf_range(0.0, 1.0)


		if gen_shape and bool(preload("res://scripts/world/map_gen_look.gd").linear()):
			t += _rng.randf_range(float(preload("res://scripts/world/map_gen_look.gd").HOUSE_GAP.x), float(preload("res://scripts/world/map_gen_look.gd").HOUSE_GAP.y))

		if spread and _rng.randf() < SPREAD_GAP:
			t += _rng.randf_range(SPREAD_GAP_M.x, SPREAD_GAP_M.y)




static var old_plot_walk: bool = UserArgs.args.has("--oldplotwalk")


func _clear_of_street(rect: Rect2, s: Street) -> bool:
	var grown: = rect.grow(s.width * 0.5 + STREET_VERGE - 0.25)



	if not old_plot_walk and not s.pts.is_empty():
		var lo: = s.pts[0]
		var hi: = lo
		for q in s.pts:
			lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
			hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
		if not grown.intersects(Rect2(lo, hi - lo).grow(0.01), true):
			return true
	for i in s.pts.size() - 1:
		var a: = s.pts[i]
		var b: = s.pts[i + 1]
		var steps: = maxi(1, int(ceil(a.distance_to(b))))
		for k in steps + 1:
			if grown.has_point(a.lerp(b, float(k) / float(steps))):
				return false
	return true




func _rect_free(rect: Rect2, own: int) -> bool:
	var lim: = half - 24.0
	if rect.position.x < - lim or rect.end.x > lim or rect.position.y < - lim\
	or rect.end.y > lim:
		return false
	var probe: = rect.grow(-0.15)
	for o in _occupied:
		if probe.intersects(o):
			return false
	for si in streets.size():
		if si != own and not _clear_of_street(rect, streets[si]):
			return false
	return true









func _outline() -> void :
	_vr = PackedFloat32Array()
	_vr.resize(BINS)
	_vr.fill(0.0)
	for p: TownPlan.Plot in plots:
		_outline_rect(p.rect)
	for g in gardens:
		_outline_rect(g.rect)
	for s in streets:
		for q in s.pts:
			_outline_push(q)
	var floor_r: = radius * 0.35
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


func _outline_rect(r: Rect2) -> void :
	var corners: = [r.position, Vector2(r.end.x, r.position.y), r.end, 
		Vector2(r.position.x, r.end.y)]
	for k in 4:
		var a: Vector2 = corners[k]
		var b: Vector2 = corners[(k + 1) % 4]
		var steps: = maxi(1, int(ceil(a.distance_to(b) / 2.0)))
		for j in steps:
			_outline_push(a.lerp(b, float(j) / float(steps)))


func _outline_push(q: Vector2) -> void :
	var d: = q - centre
	var i: = clampi(int(floor((d.angle() + PI) / TAU * float(BINS))), 0, BINS - 1)
	_vr[i] = maxf(_vr[i], d.length())



func outline_at(th: float) -> float:
	var f: = (th + PI) / TAU * float(BINS) - 0.5
	var i0: = int(floor(f))
	var a: = f - float(i0)
	return lerpf(_vr[posmod(i0, BINS)], _vr[posmod(i0 + 1, BINS)], a)



func village_gap(p: Vector2) -> float:
	var d: = p - centre
	var l2: = d.length_squared()

	if l2 > 90000.0 and l2 > (radius * 3.2) * (radius * 3.2):
		return sqrt(l2) - radius * 2.2
	return sqrt(l2) - outline_at(d.angle())


func in_village(p: Vector2, margin: = 0.0) -> bool:
	return village_gap(p) < margin




func reach_along(dir: Vector2) -> float:
	var best: = 0.0
	for i in BINS:
		var th: = - PI + TAU * (float(i) + 0.5) / float(BINS)
		var a: = Vector2.from_angle(th).dot(dir)
		if a > 0.0:
			best = maxf(best, _vr[i] * a)
	return best + centre.dot(dir) + RING_OFF + RING_W






func _lay_primaries() -> void :
	_p_off = PackedFloat32Array()
	_p_w = PackedFloat32Array()
	_p_lut.clear()
	var offs: Array[float] = []
	for side: float in [-1.0, 1.0]:
		var s: = reach_along(n * side) + half * _rng.randf_range(PRIMARY_KEEP.x, 
			PRIMARY_KEEP.y)
		while s < _ext - 40.0:
			offs.append(s * side)
			s += _rng.randf_range(P_SPACING.x, P_SPACING.y)
	offs.sort()
	for s in offs:
		_p_off.append(s)
		_p_w.append(_rng.randf_range(PRIMARY_WIDTH.x, PRIMARY_WIDTH.y))
		_p_lut.append(_bend_lut(_rng.randf_range( - SLANT, SLANT), BEND, 0.0))




func _lay_crosses() -> void :
	_c_at.clear()
	_c_w.clear()
	_c_lut.clear()
	for k in _p_off.size() + 1:
		var lo: float = _p_off[k - 1] if k > 0 else - _ext
		var hi: float = _p_off[k] if k < _p_off.size() else _ext
		var mid: = (lo + hi) * 0.5
		var ts: Array[float] = []
		if lo < 0.0 and hi > 0.0:
			for side: float in [-1.0, 1.0]:
				var t: = reach_along(u * side) + half * _rng.randf_range(CROSS_KEEP.x, 
					CROSS_KEEP.y)
				while t < _ext - 40.0:
					if _rng.randf() >= CROSS_SKIP * 0.5:
						ts.append(t * side)
					t += _rng.randf_range(C_SPACING.x, C_SPACING.y)
		else:
			var t: = - _ext + _rng.randf_range(0.2, 1.0) * C_SPACING.x
			while t < _ext - 40.0:
				if _rng.randf() >= CROSS_SKIP:
					ts.append(t)
				t += _rng.randf_range(C_SPACING.x, C_SPACING.y)
		ts.sort()
		var at: = PackedFloat32Array()
		var ws: = PackedFloat32Array()
		var luts: Array = []
		for t in ts:
			at.append(t)
			ws.append(_rng.randf_range(CROSS_WIDTH.x, CROSS_WIDTH.y))
			luts.append(_bend_lut(_rng.randf_range( - CROSS_SLANT, CROSS_SLANT), 
				BEND * 0.7, mid))
		_c_at.append(at)
		_c_w.append(ws)
		_c_lut.append(luts)





func _lay_outs() -> void :
	outs.clear()
	for s in streets:
		if not s.main:
			continue
		for end in 2:
			var t: = s.lo if end == 0 else s.hi
			var dirv: = -1.0 if end == 0 else 1.0
			var p: = s.point(t)
			var d: = (s.point(t + dirv * 3.0) - p).normalized()
			var pts: = _road_out(p, d)
			if pts.size() >= 3:
				outs.append(pts)


func _road_out(from: Vector2, dir: Vector2) -> PackedVector2Array:
	var target: = u
	for c: Vector2 in [u, - u, n, - n]:
		if c.dot(dir) > target.dot(dir):
			target = c
	var h: = dir.angle()
	var ht: = target.angle()
	var sway: = 0.0
	var p: = from
	var pts: = PackedVector2Array([p])
	var walked: = 0.0
	for _guard in 400:
		if walked > OUT_STRAIGHT:
			h += clampf(wrapf(ht - h, - PI, PI), - OUT_TURN, OUT_TURN)
		sway = clampf(sway * 0.92 + _rng.randf_range(-0.014, 0.014), -0.05, 0.05)
		var q: = p + Vector2.from_angle(h + sway) * OUT_STEP
		if not _inside(q, EDGE):
			pts.append(_edge_point(p, q))
			break
		pts.append(q)
		p = q
		walked += OUT_STEP
	return pts


func _edge_point(inside_p: Vector2, outside_p: Vector2) -> Vector2:
	var a: = inside_p
	var b: = outside_p
	for _i in 12:
		var m: = (a + b) * 0.5
		if _inside(m, EDGE):
			a = m
		else:
			b = m
	return a




func _build_lines() -> void :
	for k in _p_off.size():
		var runs: Array[PackedVector2Array] = []
		var run: = PackedVector2Array()
		var t: = - _ext
		while t <= _ext:
			var p: = u * t + n * _prim_s(k, t)
			if _inside(p, EDGE) and village_gap(p) > TREE_KEEP:
				run.append(p)
			elif not run.is_empty():
				runs.append(run)
				run = PackedVector2Array()
			t += STEP
		if not run.is_empty():
			runs.append(run)
		for pts in runs:
			if pts.size() < 4:
				continue
			var ln: = FarmPlan.Line.new()
			ln.primary = true
			ln.index = k
			ln.width = _p_w[k]
			ln.pts = pts
			_measure(ln)
			var t0: = pts[0].dot(u)
			var t1: = pts[pts.size() - 1].dot(u)
			var g: = t0 + _rng.randf_range(0.3, 1.0) * GAP_RUN.x
			while g < t1 - 20.0:
				var gw: = _rng.randf_range(GAP_W.x, GAP_W.y)
				ln.gaps.append(Vector2(g - gw * 0.5, g + gw * 0.5))
				g += _rng.randf_range(GAP_RUN.x, GAP_RUN.y)
			lines.append(ln)

	for k in _c_at.size():
		for j in _c_at[k].size():
			var s0: = _cross_end(k, j, true, _track_off_p(k - 1) + ROAD_W)
			var s1: = _cross_end(k, j, false, _track_off_p(k) + ROAD_W)
			if s1 - s0 < 30.0:
				continue
			var best: = PackedVector2Array()
			var run: = PackedVector2Array()
			var s: = s0
			while s <= s1:
				var p: = u * _cross_t(k, j, s) + n * s
				if _inside(p, EDGE) and village_gap(p) > TREE_KEEP:
					run.append(p)
				else:
					if run.size() > best.size():
						best = run
					run = PackedVector2Array()
				s += STEP
			if run.size() > best.size():
				best = run
			if best.size() < 4:
				continue
			var ln: = FarmPlan.Line.new()
			ln.primary = false
			ln.index = k
			ln.cross = j
			ln.width = _c_w[k][j]
			ln.pts = best
			_measure(ln)
			if _rng.randf() < 0.55:
				var gs: = lerpf(best[0].dot(n), best[best.size() - 1].dot(n), 
					_rng.randf_range(0.25, 0.75))
				var gw: = _rng.randf_range(GAP_W.x, GAP_W.y)
				ln.gaps.append(Vector2(gs - gw * 0.5, gs + gw * 0.5))
			lines.append(ln)






func _cut_road_gaps() -> void :
	out_cross.clear()
	for pts in outs:
		_cut_gaps_along(pts, _out_w, OUT_GAP_PAD, out_cross)





func _track(points: PackedVector2Array) -> void :
	var dense: = PackedVector2Array()
	for i in points.size():
		var p: = points[i]
		if i > 0:
			var a: = points[i - 1]
			if village_gap(a) < TRACK_KEEP + 36.0 or village_gap(p) < TRACK_KEEP + 36.0:
				var steps: = maxi(1, int(ceil(a.distance_to(p) / 5.0)))
				for k in range(1, steps):
					dense.append(a.lerp(p, float(k) / float(steps)))
		dense.append(p)
	var prev: = Vector2.INF
	for p in dense:
		if not _inside(p, _em) or village_gap(p) < TRACK_KEEP:
			prev = Vector2.INF
			continue
		if prev != Vector2.INF:
			_road(prev, p)
		prev = p




func _village_roads() -> void :
	village_roads.clear()


	for si in streets.size():
		var s: = streets[si]
		for i in s.pts.size() - 1:
			_vroad(s.pts[i], s.pts[i + 1], s.width, false, STREET_LINK + si, 
				TownPlan.Road.Kind.STREET)
	for k in outs.size():
		var pts: = outs[k]
		var i: = 0
		while i < pts.size() - 1:
			var j: = mini(i + OUT_PIECE, pts.size() - 1)
			_vroad(pts[i], pts[j], _out_w, true, k, TownPlan.Road.Kind.HIGHWAY)
			i = j


	for s in streets:
		if s.main and not _front:
			continue
		for end in 2:
			if s.main and _end_joined.has(Vector2i(streets.find(s), end)):
				continue

			if s.closed[end]:
				continue
			var t: = s.lo if end == 0 else s.hi
			var dirv: = -1.0 if end == 0 else 1.0
			var prev: = s.point(t)
			var d: = (s.point(t + dirv * 2.0) - prev).normalized()
			for _step in 16:
				if village_gap(prev) >= RING_OFF:
					break
				var q: = prev + d * 4.0
				var blocked: = false
				for o in _occupied:
					if o.grow(-0.4).has_point(q):
						blocked = true
						break
				if blocked:
					break
				_vroad(prev, q, s.width, false, STREET_LINK + streets.find(s), 
					TownPlan.Road.Kind.STREET)
				prev = q






const PARK_PATH_W: = 2.4
const PARK_RING_R: = 8.5
var park_paths: Array = []


func _lay_park_paths() -> void :
	park_paths.clear()
	if park.size.x <= 0.0:
		return
	var c: = park.get_center()
	var ends: Array[Vector2] = [Vector2(park.position.x + 0.6, c.y), Vector2(park.end.x - 0.6, c.y), 
		Vector2(c.x, park.position.y + 0.6), Vector2(c.x, park.end.y - 0.6)]
	for e in ends:
		var d: = (c - e).normalized()
		var stop: = c - d * PARK_RING_R
		park_paths.append([e, stop])
	var segs: = 12
	for i in segs:
		var a0: = TAU * float(i) / float(segs)
		var a1: = TAU * float(i + 1) / float(segs)
		park_paths.append([c + Vector2.from_angle(a0) * PARK_RING_R, 
			c + Vector2.from_angle(a1) * PARK_RING_R])
	for pr: Array in park_paths:
		var rd: = TownPlan.Road.new(pr[0], pr[1], PARK_PATH_W, false, -1, TownPlan.Road.Kind.PATH)
		roads.append(rd)


func _vroad(a: Vector2, b: Vector2, w: float, hw: bool, link: int, kind: int) -> void :
	if a.distance_to(b) < 0.3:
		return
	var r: = TownPlan.Road.new(a, b, w, hw, link, kind)
	roads.append(r)
	village_roads.append(r)
	if hw:
		_free_segs.append([a, b, w * 0.5])




func _lay_ring() -> void :
	ring = PackedVector2Array()
	var ph: = _rng.randf() * TAU
	for i in RING_SEGS + 1:
		var th: = - PI + TAU * float(i) / float(RING_SEGS)
		var r: = outline_at(th) + RING_OFF + sin(th * 3.0 + ph) * 1.2
		ring.append(centre + Vector2.from_angle(th) * r)



	if no_ring():
		return
	for i in RING_SEGS:
		var a: = ring[i]
		var b: = ring[i + 1]
		if not _inside(a, _em) or not _inside(b, _em):
			continue
		var rd: = TownPlan.Road.new(a, b, RING_W, false, -1, TownPlan.Road.Kind.PATH)
		rd.reach = ROAD_REACH
		roads.append(rd)








const STREET_RUN_MOST: = 700.0


func _lay_street_runs() -> void :
	if not bool(preload("res://scripts/world/map_gen_look.gd").linear()):
		return
	var first: = roads.size()
	var wn = get("water")
	for si in streets.size():
		var s: = streets[si]
		if not s.main:
			continue
		for end in 2:
			if _end_joined.has(Vector2i(si, end)):
				continue
			var t: = s.lo if end == 0 else s.hi
			var dirv: = -1.0 if end == 0 else 1.0
			var p0: = s.point(t)
			if _near_other_road(p0, 9.0, STREET_LINK + si, first):
				continue
			var d: = (p0 - s.point(t - dirv * 3.0)).normalized()
			var pts: = PackedVector2Array([p0])
			var p: = p0
			var ok: = false
			var run: = 0.0
			while run < STREET_RUN_MOST:
				var nq: = p + d * 5.0
				run += 5.0
				if not _inside(nq, _em):
					ok = true
					break
				if wn != null and not wn.clear(nq, 6.0):
					break
				pts.append(nq)
				p = nq
				if run > 15.0:
					if _near_other_road(nq, 3.0, STREET_LINK + si, first):
						ok = true
						break
					_classify(nq)
					if _band < 4.0:
						ok = true
						break
			if not ok or pts.size() < 2:
				continue
			for i in pts.size() - 1:
				_road(pts[i], pts[i + 1])
				_free_segs.append([pts[i], pts[i + 1], ROAD_W * 0.5])



func _near_other_road(p: Vector2, d: float, own: int, upto: int) -> bool:
	for i in mini(upto, roads.size()):
		var r: TownPlan.Road = roads[i]
		if r.link == own:
			continue
		if TownPlan._seg_distance(p, r.a, r.b) < d + r.width * 0.5:
			return true
	return false





func no_ring() -> bool:
	return gen_shape and bool(preload("res://scripts/world/map_gen_look.gd").linear())


func _ring_len() -> float:
	var l: = 0.0
	for i in ring.size() - 1:
		l += ring[i].distance_to(ring[i + 1])
	return l




func _lay_field_tracks() -> void :
	var first: = roads.size()
	for q in 4:

		if _rng.randf() > (float(preload("res://scripts/world/map_gen_look.gd").TRACK_SHARE) if no_ring() else 0.65):
			continue
		var th: = - PI * 0.75 + PI * 0.5 * float(q) + _rng.randf_range(-0.28, 0.28)
		var dir: = Vector2.from_angle(th)
		var ax: = u if absf(dir.dot(u)) > absf(dir.dot(n)) else n
		if ax.dot(dir) < 0.0:
			ax = - ax
		var start: = centre + dir * (outline_at(th) + RING_OFF)
		var pts: = PackedVector2Array([start])
		var p: = start
		var ok: = false
		for _step in 90:
			var nq: = p + ax * 5.0
			if not _inside(nq, _em):


				ok = pts.size() > 6 and not _front
				break
			_classify(nq)
			if _band < 4.0:
				break
			pts.append(nq)
			p = nq
			if pts.size() > 5 and _near_road(nq, 3.0, first):
				ok = true
				break
		if not ok:
			continue
		for i in pts.size() - 1:
			_road(pts[i], pts[i + 1])
			_free_segs.append([pts[i], pts[i + 1], ROAD_W * 0.5])



func _near_road(p: Vector2, d: float, upto: int) -> bool:
	for i in mini(upto, roads.size()):
		var r: TownPlan.Road = roads[i]
		if TownPlan._seg_distance(p, r.a, r.b) < d + r.width * 0.5:
			return true
	return false









const SQUARE_TOWN_KEEP: = 20.0


func _pick_squares() -> void :
	squares.clear()
	squares.append(Vector3(square_at.x, 0.0, square_at.y))
	for side: float in [-1.0, 1.0]:
		var want: = n * (side * SIDE_FLAG_F * half)
		var floor_s: = reach_along(n * side) + 30.0
		var best: = want
		var gap: = INF
		var cands: Array[Vector2] = []
		cands.append_array(out_cross)
		cands.append_array(junctions)



		var east: = EastTowns.active()
		for c in cands:
			if c.dot(n) * side < floor_s or not _inside(c, 40.0):
				continue
			if east and village_gap(c) < SQUARE_TOWN_KEEP:
				continue
			var d: = c.distance_to(want)
			if d < gap:
				gap = d
				best = c
		if east:
			for _k in 30:
				if village_gap(best) >= SQUARE_TOWN_KEEP or not _inside(best + n * side * 10.0, 40.0):
					break
				best += n * side * 10.0
		squares.append(Vector3(best.x, 0.0, best.y))




func spawn_for(team: int, teams: int) -> Vector3:
	if teams != 2:
		return Vector3.INF
	var sgn: = -1.0 if team == 0 else 1.0
	var reach: = (half - 30.0) / maxf(absf(n.x), absf(n.y))
	var floor_s: = reach_along(n * sgn) + 30.0
	if old_town_spawns:
		var p0: = _spawn_search(sgn, reach, floor_s, reach, 0.0, false)
		if p0 != Vector3.INF:
			return p0
		var base0: = n * (reach * sgn)
		return Vector3(base0.x, 0.0, base0.y)










	var q: = square_at.dot(n)
	var across: = square_at.dot(u)
	var near_sgn: = 1.0 if q >= 0.0 else -1.0
	var near_floor: = reach_along(n * near_sgn) + 30.0
	var near_p: = _spawn_search(near_sgn, reach, near_floor, reach, across, false)
	if near_p == Vector3.INF:
		var nb: = n * (reach * near_sgn)
		near_p = Vector3(nb.x, 0.0, nb.y)
	if sgn == near_sgn:
		return near_p


	var target: = Vector2(near_p.x, near_p.z).distance_to(square_at)
	var ideal: = clampf(target - absf(q), floor_s + 12.0, reach)
	var best: = Vector3.INF
	var gap: = INF
	for k in 17:
		var s: = ideal + float((k + 1) >> 1) * 12.0 * (-1.0 if k % 2 == 1 else 1.0)
		if s > reach + 0.01 or s <= floor_s:
			continue
		var p: = _strip_point(sgn, s, across)
		if p == Vector3.INF:
			continue
		var g: = absf(Vector2(p.x, p.z).distance_to(square_at) - target)
		if g < gap:
			gap = g
			best = p
			if gap < 4.0:
				break
	if best != Vector3.INF:
		return best
	var p2: = _spawn_search(sgn, reach, floor_s, reach, across, false)
	if p2 != Vector3.INF:
		return p2
	var base: = n * (reach * sgn)
	return Vector3(base.x, 0.0, base.y)





func _spawn_search(sgn: float, s0: float, floor_s: float, reach: float, across: float, 
		_both_ways: bool) -> Vector3:
	var s: = minf(s0, reach)
	while s > floor_s:
		var p: = _strip_point(sgn, s, across)
		if p != Vector3.INF:
			return p
		s -= 12.0
	return Vector3.INF




func _strip_point(sgn: float, s: float, across: float) -> Vector3:
	for step in 50:
		var off: = across + float((step + 1) >> 1) * 14.0 * (1.0 if step % 2 == 0 else -1.0)
		var p: = n * (s * sgn) + u * off
		if not _inside(p, 24.0) or edge_at(Vector3(p.x, 0.0, p.y)) <= 14.0:
			continue
		if float(nearest_out(p)[2]) < 18.0:
			continue
		return Vector3(p.x, 0.0, p.y)
	return Vector3.INF




func _index_gardens() -> void :
	_garden_grid.clear()
	for gi in gardens.size():
		var r: = gardens[gi].rect
		for cz in range(floori(r.position.y / GARDEN_CELL), floori(r.end.y / GARDEN_CELL) + 1):
			for cx in range(floori(r.position.x / GARDEN_CELL), 
					floori(r.end.x / GARDEN_CELL) + 1):
				var key: = Vector2i(cx, cz)
				var ids: PackedInt32Array = _garden_grid.get(key, PackedInt32Array())
				ids.append(gi)
				_garden_grid[key] = ids



func garden_at(p: Vector2) -> Garden:
	var key: = Vector2i(floori(p.x / GARDEN_CELL), floori(p.y / GARDEN_CELL))
	var ids: PackedInt32Array = _garden_grid.get(key, PackedInt32Array())
	for gi in ids:
		var g: = gardens[gi]
		if g.rect.has_point(p):
			return g
	return null


static func _inset(r: Rect2, p: Vector2) -> float:
	return minf(minf(p.x - r.position.x, r.end.x - p.x), 
		minf(p.y - r.position.y, r.end.y - p.y))










var _coarse: = PackedByteArray()
var _coarse_px: = 0
var coarse_from: = INF


func _bake_map() -> void :
	if old_field_edge:
		_bake_map_old()
		return
	_index_gardens()
	map_px = int(ceil(half * 2.0 / MAP_TEXEL))
	var m: = half * 2.0 / float(map_px)




	var lin: = PackedByteArray()
	if not _coarse.is_empty():
		var cimg: = Image.create_from_data(_coarse_px, _coarse_px, false, Image.FORMAT_RGBA8, 
			_coarse)
		var near: = cimg.duplicate() as Image
		near.resize(map_px, map_px, Image.INTERPOLATE_NEAREST)
		map_bytes = near.get_data()
		cimg.resize(map_px, map_px, Image.INTERPOLATE_BILINEAR)
		lin = cimg.get_data()
	else:
		map_bytes = PackedByteArray()
		map_bytes.resize(map_px * map_px * 4)
	var free_d: = _rasterise_free(m)
	var nat: = _front and nature != null
	var fizzles: = nat and _any_fizzle()
	var wood_box: = Rect2()
	for w: FrontNature.Wood in woods:
		var r: = Rect2(w.rect.position - _org, w.rect.size).grow(WOOD_MARGIN + 16.0)
		wood_box = r if wood_box.size == Vector2.ZERO else wood_box.merge(r)
	var deep: = FIELD_KEEP - EDGE_BIAS
	var i: = 0
	for iz in map_px:
		var wz: = - half + (float(iz) + 0.5) * m
		for ix in map_px:
			var p: = Vector2( - half + (float(ix) + 0.5) * m, wz)
			var vg: = village_gap(p)
			if vg > coarse_from:
				map_bytes[i + 3] = lin[i + 3]
				i += 4
				continue
			var g: Garden = null
			if vg < FIELD_KEEP:
				g = garden_at(p)
			if g != null:
				map_bytes[i] = g.kind
				map_bytes[i + 1] = int(fposmod(g.angle, PI) / PI * 255.0)
				map_bytes[i + 2] = int(g.tint * 255.0)
				map_bytes[i + 3] = enc_edge(_inset(g.rect, p) * GARDEN_EDGE_GAIN)
				i += 4
				continue
			if vg < deep:

				map_bytes[i] = FarmPlan.Kind.NONE
				map_bytes[i + 1] = 0
				map_bytes[i + 2] = 127
				map_bytes[i + 3] = 0
				i += 4
				continue
			var f: = _classify_nat(p) if fizzles else _classify(p)
			var fe: = _edge
			var fb: = _band
			if nat and wood_box.has_point(p):
				var wg: = wood_gap(p)
				if wg < INF:
					fb = minf(fb, wg)
					fe = minf(fe, wg - WOOD_MARGIN)
			fe = minf(fe, fb - BAND_GAP)




			var rd: float = free_d[iz * map_px + ix]
			fe = minf(minf(fe, vg - FIELD_KEEP), rd - FIELD_MARGIN)
			fb = maxf(fb, maxf(TREE_KEEP - vg, 0.5 - rd))
			_texel_kind(f, fe, fb)
			map_bytes[i] = _tk
			map_bytes[i + 1] = int(fposmod(f.angle, PI) / PI * 255.0)
			map_bytes[i + 2] = int(f.tint * 255.0)
			map_bytes[i + 3] = enc_edge(_te)
			i += 4


	if no_textures:
		return
	var img: = Image.create_from_data(map_px, map_px, false, Image.FORMAT_RGBA8, 
		map_bytes)
	texture = ImageTexture.create_from_image(img)




func _bake_map_old() -> void :
	_index_gardens()
	map_px = int(ceil(half * 2.0 / MAP_TEXEL))
	map_bytes = PackedByteArray()
	map_bytes.resize(map_px * map_px * 4)
	var m: = half * 2.0 / float(map_px)
	var free_d: = _rasterise_free(m)

	var nat: = _front and nature != null
	var fizzles: = nat and _any_fizzle()
	var wood_box: = Rect2()
	for w: FrontNature.Wood in woods:
		var r: = Rect2(w.rect.position - _org, w.rect.size).grow(WOOD_MARGIN + 16.0)
		wood_box = r if wood_box.size == Vector2.ZERO else wood_box.merge(r)
	var i: = 0
	for iz in map_px:
		var wz: = - half + (float(iz) + 0.5) * m
		for ix in map_px:
			var wx: = - half + (float(ix) + 0.5) * m
			var p: = Vector2(wx, wz)
			var vg: = village_gap(p)
			if vg > coarse_from:
				var ci: = (clampi(int((wz + half) / (half * 2.0) * float(_coarse_px)), 0, _coarse_px - 1) * _coarse_px
					+ clampi(int((wx + half) / (half * 2.0) * float(_coarse_px)), 0, _coarse_px - 1)) * 4
				map_bytes[i] = _coarse[ci]
				map_bytes[i + 1] = _coarse[ci + 1]
				map_bytes[i + 2] = _coarse[ci + 2]
				map_bytes[i + 3] = _coarse[ci + 3]
				i += 4
				continue
			var rd: float = free_d[iz * map_px + ix]
			var kind: int = FarmPlan.Kind.NONE
			var ang: = 0.0
			var tint: = 0.5
			var edge: = 0.0
			if vg < FIELD_KEEP:
				var g: = garden_at(p)
				if g != null:
					kind = g.kind
					ang = g.angle
					tint = g.tint
					edge = _inset(g.rect, p) * GARDEN_EDGE_GAIN
			else:
				var f: = _classify(p)
				ang = f.angle
				tint = f.tint
				var fe: = _edge
				var fb: = _band
				var in_wood: = false
				if nat and wood_box.has_point(p):
					var wg: = wood_gap(p)
					if wg < INF:
						in_wood = wg < 0.0
						fb = minf(fb, wg)
						fe = minf(fe, wg - WOOD_MARGIN)



				var gone: FarmPlan.Line = null
				if fe < 0.0 and fizzles and not in_wood and vg > TREE_KEEP and rd > 0.5:
					gone = _fizzled_at(p)
				if gone != null:
					var off: = absf(_line_off(gone, p))
					if off >= BALK:
						kind = f.kind
						edge = maxf(minf((off - BALK) * BALK_GAIN, vg - FIELD_KEEP), 0.0)
				elif fe < 0.0:
					if fb < 0.0 and vg > TREE_KEEP:
						kind = FarmPlan.Kind.HEDGE


						if nat and not in_wood and _open_band(p):
							kind = FarmPlan.Kind.FALLOW
				elif rd > 0.5:

					kind = f.kind
					edge = minf(minf(fe, vg - FIELD_KEEP), rd - FIELD_MARGIN)
			map_bytes[i] = kind
			map_bytes[i + 1] = int(fposmod(ang, PI) / PI * 255.0)
			map_bytes[i + 2] = int(tint * 255.0)
			map_bytes[i + 3] = int(clampf(edge, 0.0, EDGE_RANGE) * 4.0)
			i += 4


	if no_textures:
		return
	var img: = Image.create_from_data(map_px, map_px, false, Image.FORMAT_RGBA8, 
		map_bytes)
	texture = ImageTexture.create_from_image(img)





func side_lines(side: float) -> Array:
	var out: Array = []
	for ln in lines:
		if not ln.primary or ln.pts.size() < 8:
			continue
		var s: = ln.pts[ln.pts.size() / 2].dot(n)
		if s * side > 0.0:
			out.append([absf(s), ln])
	out.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var lns: Array = []
	for e: Array in out:
		lns.append(e[1])
	return lns



func along(ln: FarmPlan.Line, p: Vector2) -> float:
	var best: = INF
	var at: = 0.0
	for i in ln.pts.size() - 1:
		var a: = ln.pts[i]
		var ab: = ln.pts[i + 1] - a
		var l2: = maxf(ab.length_squared(), 1e-06)
		var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		var d: = p.distance_squared_to(a + ab * t)
		if d < best:
			best = d
			at = ln.arc[i] + sqrt(l2) * t
	return at



func out_along(ln: FarmPlan.Line) -> float:
	var list: Array = _road_gaps.get(ln, [])
	if list.is_empty():
		return -1.0
	var g: Vector2 = list[0]
	var x: = (g.x + g.y) * 0.5
	var p: = _pt(x, _prim_s(ln.index, x)) if ln.primary\
	else _pt(_cross_t(ln.index, ln.cross, x), x)
	return along(ln, p)




func nearest_out(p: Vector2) -> Array:
	var best: = INF
	var at: = Vector2.INF
	var dir: = Vector2.ZERO
	for pts in outs:
		for i in pts.size() - 1:
			var a: = pts[i]
			var ab: = pts[i + 1] - a
			var l2: = maxf(ab.length_squared(), 1e-06)
			var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
			var q: = a + ab * t
			var d: = p.distance_squared_to(q)
			if d < best:
				best = d
				at = q
				dir = ab / sqrt(l2)
	return [at, dir, sqrt(best)]




func field_clear(p: Vector2, margin: float) -> bool:
	if village_gap(p) < FIELD_KEEP + margin:
		return false
	_classify(p)
	return _edge >= margin



func road_distance(p: Vector2) -> float:
	var best: = INF
	for r: TownPlan.Road in roads:
		if p.x < minf(r.a.x, r.b.x) - best or p.x > maxf(r.a.x, r.b.x) + best\
		or p.y < minf(r.a.y, r.b.y) - best or p.y > maxf(r.a.y, r.b.y) + best:
			continue
		best = minf(best, TownPlan._seg_distance(p, r.a, r.b) - r.width * 0.5)
	return best




func summary() -> String:
	var yards: = 0
	for p: TownPlan.Plot in plots:
		if not p.square and not p.church:
			yards += 1
	return "village: %d yards, %d gardens, %d streets, %d roads out, back lane %.0f m, radius %.0f m%s%s%s · %s"\
	%[yards, gardens.size(), streets.size(), outs.size(), _ring_len(), radius, 
		", spread" if spread else "", (", park %.0fx%.0f m" % [park.size.x, park.size.y])
			if park.size.x > 0.0 else "", 
		(", %d panel blocks" % town_blocks.size()) if not town_blocks.is_empty() else "", 
		super.summary()]




func plan_image() -> Image:
	var img: = super.plan_image()
	var f: = float(map_px) / (half * 2.0)
	var put: = func(p: Vector2, c: Color) -> void :
		var ix: = int((p.x + half) * f)
		var iz: = int((p.y + half) * f)
		if ix >= 0 and iz >= 0 and ix < map_px and iz < map_px:
			img.set_pixel(ix, iz, c)
	for r: TownPlan.Road in roads:
		var len: = r.a.distance_to(r.b)
		var steps: = maxi(1, int(len * f * 2.0))
		var c: = Color(0.8, 0.76, 0.68) if r.kind == TownPlan.Road.Kind.PATH\
		else Color(0.96, 0.95, 0.92)
		for k in steps + 1:
			put.call(r.a.lerp(r.b, float(k) / float(steps)), c)
	for p: TownPlan.Plot in plots:
		var c: = Color(0.36, 0.25, 0.2)
		if p.park:
			c = Color(0.35, 0.75, 0.4)
		elif p.square:
			c = Color(0.95, 0.85, 0.35)
		elif p.church:
			c = Color(0.55, 0.22, 0.6)
		var r: = p.rect
		var x: = r.position.x
		while x <= r.end.x:
			put.call(Vector2(x, r.position.y), c)
			put.call(Vector2(x, r.end.y), c)
			x += 0.5 / f
		var z: = r.position.y
		while z <= r.end.y:
			put.call(Vector2(r.position.x, z), c)
			put.call(Vector2(r.end.x, z), c)
			z += 0.5 / f
	if works != null:
		for run: FrontWorks.Run in works.runs:
			for q in run.pts:
				put.call(q, Color(0.85, 0.12, 0.1))
	for sq in squares:
		for dz in range(-2, 3):
			for dx in range(-2, 3):
				put.call(Vector2(sq.x, sq.z) + Vector2(dx, dz) / f, Color(1.0, 0.85, 0.1))
	return img
