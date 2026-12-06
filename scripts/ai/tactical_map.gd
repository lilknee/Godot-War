class_name TacticalMap
extends Node








const CELL: = 0.5
const CCELL: = 1.5





func _notification(what: int) -> void :
	if what == NOTIFICATION_PREDELETE:
		CampaignBuild.wait_out()
const HCELL: = 2.0




var N: = 84
var CN: = 28
var HN: = 42
var ORIGIN: = -21.0

const SOLDIER_RADIUS: = 0.45































const STEP_OVER: = 0.1























const VEHICLE_RADIUS: = 1.55





const VEHICLE_ROOM: = 3.4
const VEHICLE_ROOM_WEIGHT: = 2.6

const DANGER_WEIGHT: = 5.5
const DANGER_RANGE: = 30.0



const MAX_THREAT_CELLS: = 14



const DANGER_THREATS_PER_STEP: = 2
const DANGER_STEP_BUDGET_US: = 1500















const FIRE_WEIGHT: = 7.5


const HAZARD_WEIGHT: = 11.0
const FIRE_DECAY: = 0.085
const FIRE_CAP: = 2.4
const DECAY_INTERVAL: = 0.25





const WEIGHT_INTERVAL: = 0.3

const PUSH_ROWS: = 4
const IDLE_PUSH_US: = 1500



var idle_weights: = false
static var idle_push_on: = not UserArgs.args.has("--noidlepush")



static var long_partial_on: = not UserArgs.args.has("--nolongpartial")











static var small_hier_on: = not UserArgs.args.has("--oldsmallhier")








static var hull_partial_on: = not UserArgs.args.has("--nohullpartial")









static var route_copies: = not UserArgs.args.has("--sharedroutes")

var _push_row: = {}


var _row_hash: = {}



const WEIGHT_EPS: = 0.35










var grids: = {}
var _active: AStarGrid2D = null







var mass_pathing: = false

var water_detours: = false



func hier_kept() -> bool:
	return mass_pathing or big or (water_detours and small_hier_on)
var _coarse_grids: = {}
var _active_coarse: AStar2D = null


var _coarse_walkable: = PackedByteArray()


var _coarse_rep: = PackedFloat32Array()
var _coarse_links: = PackedInt32Array()




var _coarse_components: = PackedInt32Array()
var _active_team: = 0



const COARSE_CACHE_TTL_MS: = 900
const COARSE_CACHE_MAX: = 384




const COARSE_MIN_ROUTE: = HCELL * 0.9
const DIRECT_SAFE_RISK: = 0.45






const HIER_WEIGHT_CAP: = 1.0
var _coarse_cache: = {}





































const FINE_PER_FRAME: = 3
var fine_budget: = FINE_PER_FRAME


const VEH_PER_FRAME: = 2
var veh_budget: = VEH_PER_FRAME





















const FINE_BUDGET_US: = 1200
var fine_spent_us: = 0




var path_fine_worst_us: = 0
var path_fine_total_us: = 0


var want_exact: = false
var last_path_deferred: = false
var last_path_failed: = false
var last_path_ok: = false











var last_path_partial: = false


const PARTIAL_END_M: = 1.25

var path_direct: = 0
var path_coarse: = 0
var path_cache_hits: = 0
var path_fine: = 0
var path_local_repair: = 0
var path_exact_rescue: = 0
var path_defer: = 0
var path_coarse_rejects: = 0
var path_disconnected: = 0
var path_mass_direct: = 0
var path_mass_reject: = 0
var solid: = PackedByteArray()
var veh_solid: = PackedByteArray()





var veh_only: = PackedByteArray()








var block_mask: = PackedByteArray()











var inf_only: = PackedByteArray()




var clearance: = PackedFloat32Array()
var _veh_grid: AStarGrid2D = null






var veh_paths: = 0
var veh_fallbacks: = 0

var drivable: = 0.0
var sight_block: = PackedByteArray()
var danger: = {}








var hazard: = PackedFloat32Array()
var hazard_owner: = -1
var fire: = {}














var defilade: = PackedByteArray()



const DEFILADE_KEEP: = 0.15

var _bounds: = 19.9
var _dirty: = {}
var _applied: = {}
var _next_push: = {}
var _fire_t: = 0.0
var _boxes: Array[Dictionary] = []








var _danger_seen: = PackedInt32Array()
var _danger_sweep_id: = 0
var _danger_dx: = PackedInt32Array()
var _danger_dy: = PackedInt32Array()
var _danger_parent_dx: = PackedInt32Array()
var _danger_parent_dy: = PackedInt32Array()
var _danger_weight: = PackedFloat64Array()



var _danger_jobs: = {}
var _danger_job_order: Array[int] = []
var _danger_job_cursor: = 0























const BIG_BOUNDS: = 300.0
var big: = false


const MB: = 8
const SB: = 16





const CAP: = 4.5
var _mb_n: = 0


var _mb_near: = PackedByteArray()
var _sb_n: = 0



var _sb_solid: = PackedByteArray()
var _sb_tight: = PackedByteArray()


var _hier_node: = PackedInt32Array()
var _hull_node: = PackedInt32Array()

var build_ms: = {}



var path_window: = 0
var path_long: = 0
var path_partial: = 0
var path_leg_fix: = 0















func build(boxes: Array[Dictionary], bounds: float, carve: Array = [], 
		block: Array = []) -> void :
	var t_all: = Time.get_ticks_usec()
	build_ms.clear()
	_bounds = bounds
	_boxes = boxes
	big = bounds > BIG_BOUNDS
	ORIGIN = - (bounds + 1.2)
	var span: = - ORIGIN * 2.0
	N = int(ceil(span / CELL))
	CN = int(ceil(span / CCELL))
	HN = int(ceil(span / HCELL))
	danger.clear()
	fire.clear()
	grids.clear()
	_coarse_grids.clear()
	_coarse_cache.clear()
	_fine_cache.clear()
	_coarse_walkable.clear()
	_coarse_rep.clear()
	_coarse_links.clear()
	_coarse_components.clear()
	_dirty.clear()
	_applied.clear()
	_row_hash.clear()
	_push_row.clear()
	_next_push.clear()
	_danger_jobs.clear()
	_danger_job_order.clear()
	_danger_job_cursor = 0
	_danger_seen.clear()
	_danger_sweep_id = 0


	_ensure_danger_stencil()
	_active = null
	_fire_live.clear()
	_fire_seen.clear()
	_active_coarse = null
	_active_team = 0
	path_direct = 0
	path_coarse = 0
	path_cache_hits = 0
	path_fine = 0
	path_coarse_rejects = 0
	path_disconnected = 0
	path_mass_direct = 0
	path_mass_reject = 0
	_reset_big()
	solid.resize(N * N)
	solid.fill(0)
	hazard.resize(CN * CN)
	hazard.fill(0.0)
	defilade.resize(CN * CN)
	defilade.fill(0)
	sight_block.resize(CN * CN)
	sight_block.fill(0)

	if big:
		_init_solid_big()
	else:
		for j in N:
			for i in N:
				var p: = fine_to_world(i, j)
				if absf(p.x) > _bounds or absf(p.z) > _bounds:
					solid[j * N + i] = 1
	build_ms["solid"] = float(Time.get_ticks_usec() - t_all) * 0.001
	var t_stamp: = Time.get_ticks_usec()

	for b in boxes:
		if b.get("dead", false):
			continue
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		if s.y < STEP_OVER:
			continue



		if b.get("walk", true):
			_stamp_solid(c, s)
		if b.high:
			_stamp_sight(c, s)



















	veh_only = PackedByteArray()
	for r in block:
		if r is Dictionary and r.has("veh_only"):
			veh_only.resize(N * N)
			veh_only.fill(0)
			break
	block_mask = PackedByteArray()
	for r in block:
		if r is Rect2:
			block_mask.resize(N * N)
			block_mask.fill(0)
			break
	for r in block:
		if r is Rect2:
			_block(r)
		elif r is Dictionary and r.has("veh_only"):
			_block_veh(r.veh_only)
		elif r is Dictionary and r.has("band"):
			continue
		elif r is Dictionary and (r.has("cliff") or r.has("ramp_lane")):
			continue
		else:
			_block_oriented(r.at, r.basis, r.size)




	for c in carve:
		if c is Rect2:
			_carve(c)

		elif c is Dictionary and c.has("spine"):
			_carve_spine(c.spine)
		elif c is Dictionary and not c.get("shut", false):
			carve_lane(c.a, c.b, float(c.hw))

	for c in carve:
		if c is Dictionary and c.get("shut", false):
			shut_lane(c.a, c.b, float(c.hw))

	inf_only = PackedByteArray()
	for r in block:
		if r is Dictionary and r.has("band"):
			_block_band(r.band)


	_lanes = _ramp_lanes(block)
	for r in block:
		if r is Dictionary and r.has("cliff"):
			_block_cliff(r.cliff, float(r.hw), Rect2i(), r.get("hws", PackedFloat32Array()), _lanes_near(_lanes, r.rect))
	build_ms["stamp"] = float(Time.get_ticks_usec() - t_stamp) * 0.001

	_build_vehicle_grid()
	var t_grid: = Time.get_ticks_usec()
	if big:




		_coarse_grid_for(0)
		build_ms["inf_hier"] = float(Time.get_ticks_usec() - t_grid) * 0.001
	else:
		_active = _grid_for(0)
		build_ms["team_grid"] = float(Time.get_ticks_usec() - t_grid) * 0.001

		if water_detours and small_hier_on:
			var t_hier: = Time.get_ticks_usec()
			_coarse_grid_for(0)
			build_ms["inf_hier"] = float(Time.get_ticks_usec() - t_hier) * 0.001
	build_ms["total"] = float(Time.get_ticks_usec() - t_all) * 0.001
















func release_step() -> bool:
	if not grids.is_empty():
		var k = grids.keys()[0]
		if grids[k] == _active:
			_active = null
		grids.erase(k)
		return true
	_active = null
	if _veh_grid != null:
		_veh_grid = null
		return true
	if not _coarse_grids.is_empty():
		_coarse_grids.clear()
		_active_coarse = null
		return true
	if _hull_graph != null:
		_hull_graph = null
		return true
	if not solid.is_empty() or not clearance.is_empty():
		solid = PackedByteArray()
		clearance = PackedFloat32Array()
		veh_solid = PackedByteArray()
		return true
	return false


func _build_vehicle_grid() -> void :
	if big:
		_build_vehicle_grid_big()
		return
	var t0: = Time.get_ticks_usec()
	var n2: = N * N
	clearance.resize(n2)
	veh_solid.resize(n2)
	var far: = float(N) * CELL * 2.0
	var diag: = CELL * sqrt(2.0)

	if inf_only.size() == n2:
		for k in n2:
			clearance[k] = 0.0 if solid[k] == 1 and inf_only[k] == 0 else far
	else:
		for k in n2:
			clearance[k] = 0.0 if solid[k] == 1 else far


	for j in N:
		for i in N:
			var k: = j * N + i
			var d: = clearance[k]
			if d == 0.0:
				continue
			if i > 0:
				d = minf(d, clearance[k - 1] + CELL)
			if j > 0:
				d = minf(d, clearance[k - N] + CELL)
				if i > 0:
					d = minf(d, clearance[k - N - 1] + diag)
				if i < N - 1:
					d = minf(d, clearance[k - N + 1] + diag)
			clearance[k] = d


	for j in range(N - 1, -1, -1):
		for i in range(N - 1, -1, -1):
			var k: = j * N + i
			var d: = clearance[k]
			if d == 0.0:
				continue
			if i < N - 1:
				d = minf(d, clearance[k + 1] + CELL)
			if j < N - 1:
				d = minf(d, clearance[k + N] + CELL)
				if i > 0:
					d = minf(d, clearance[k + N - 1] + diag)
				if i < N - 1:
					d = minf(d, clearance[k + N + 1] + diag)
			clearance[k] = d

	var open: = 0
	var vo: = veh_only.size() == n2
	for k in n2:
		if clearance[k] < VEHICLE_RADIUS or (vo and veh_only[k] == 1):
			veh_solid[k] = 1
		else:
			veh_solid[k] = 0
			open += 1
	drivable = float(open) / float(maxi(n2, 1))
	build_ms["clearance"] = float(Time.get_ticks_usec() - t0) * 0.001
	var t_veh: = Time.get_ticks_usec()

	var g: = AStarGrid2D.new()
	g.region = Rect2i(0, 0, N, N)
	g.cell_size = Vector2(CELL, CELL)
	g.offset = Vector2(ORIGIN + CELL * 0.5, ORIGIN + CELL * 0.5)






	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.update()
	for j in N:
		for i in N:
			var k: = j * N + i
			if veh_solid[k] == 1:
				g.set_point_solid(Vector2i(i, j), true)
				continue
			var room: = clampf((VEHICLE_ROOM - clearance[k]) / VEHICLE_ROOM, 0.0, 1.0)
			if room > 0.01:
				g.set_point_weight_scale(Vector2i(i, j), 
					1.0 + VEHICLE_ROOM_WEIGHT * room * room)
	_veh_grid = g
	build_ms["veh_grid"] = float(Time.get_ticks_usec() - t_veh) * 0.001
	_build_hull_hierarchy()
	build_ms["hull_hier"] = hull_build_ms
































































func _block(r: Rect2, clip: = Rect2i()) -> void :
	var grown: = r.grow(SOLDIER_RADIUS)
	var i0: = clampi(int(floor((grown.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(ceil((grown.end.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(floor((grown.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(ceil((grown.end.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	if clip.size.x > 0:
		i0 = maxi(i0, clip.position.x)
		i1 = mini(i1, clip.end.x - 1)
		j0 = maxi(j0, clip.position.y)
		j1 = mini(j1, clip.end.y - 1)
		if i1 < i0 or j1 < j0:
			return
	if big:
		_mark(i0, j0, i1, j1)
	var masked: = block_mask.size() == solid.size()
	for j in range(j0, j1 + 1):
		var row: = j * N
		for i in range(i0, i1 + 1):
			solid[row + i] = 1
			if masked:
				block_mask[row + i] = 1






func close_to_hulls(r: Rect2) -> void :
	if solid.is_empty() or veh_solid.is_empty() or r.size.x <= 0.0 or r.size.y <= 0.0:
		return
	if veh_only.size() != N * N:
		veh_only.resize(N * N)
		veh_only.fill(0)
	_block_veh(r)
	var i0: = clampi(int(floor((r.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(ceil((r.end.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(floor((r.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(ceil((r.end.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	_rebuild_vehicle_region(i0, j0, i1, j1)




func _block_veh(r: Rect2, clip: = Rect2()) -> void :
	if veh_only.size() != N * N:
		return



	if clip.size.x > 0.0:
		r = r.intersection(clip)
		if r.size.x <= 0.0 or r.size.y <= 0.0:
			return
	var i0: = clampi(int(floor((r.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(ceil((r.end.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(floor((r.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(ceil((r.end.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	for j in range(j0, j1 + 1):
		var row: = j * N
		for i in range(i0, i1 + 1):
			veh_only[row + i] = 1





func _block_band(pts: PackedVector2Array, clip: = Rect2i()) -> void :
	if solid.is_empty() or pts.is_empty():
		return
	if inf_only.size() != solid.size():
		inf_only.resize(solid.size())
		inf_only.fill(0)
	var lo: = Vector2i(N, N)
	var hi: = Vector2i(-1, -1)
	var clipped: = clip.size.x > 0
	for p in pts:
		var i: = int(floor((p.x - ORIGIN) / CELL))
		var j: = int(floor((p.y - ORIGIN) / CELL))
		if i < 0 or j < 0 or i >= N or j >= N:
			continue
		if clipped and not clip.has_point(Vector2i(i, j)):
			continue
		var k: = j * N + i
		if solid[k] == 0:
			solid[k] = 1
			inf_only[k] = 1
		lo = Vector2i(mini(lo.x, i), mini(lo.y, j))
		hi = Vector2i(maxi(hi.x, i), maxi(hi.y, j))
	if big and hi.x >= 0:
		_mark(lo.x, lo.y, hi.x, hi.y)













func _block_cliff(pts: PackedVector2Array, hw: float, clip: = Rect2i(), hws: = PackedFloat32Array(), 
		lanes: Array = []) -> void :
	if solid.is_empty() or pts.size() < 2:
		return
	if block_mask.size() != solid.size():
		block_mask.resize(solid.size())
		block_mask.fill(0)
	var per: = hws.size() == pts.size()
	var reach: = hw + SOLDIER_RADIUS
	var r2: = reach * reach
	var clipped: = clip.size.x > 0
	for s in range(1, pts.size()):
		var a: = pts[s - 1]
		var b: = pts[s]
		if per:
			reach = maxf(hws[s - 1], hws[s]) + SOLDIER_RADIUS
			r2 = reach * reach
		var i0: = clampi(int(floor((minf(a.x, b.x) - reach - ORIGIN) / CELL - 0.5)), 0, N - 1)
		var i1: = clampi(int(ceil((maxf(a.x, b.x) + reach - ORIGIN) / CELL - 0.5)), 0, N - 1)
		var j0: = clampi(int(floor((minf(a.y, b.y) - reach - ORIGIN) / CELL - 0.5)), 0, N - 1)
		var j1: = clampi(int(ceil((maxf(a.y, b.y) + reach - ORIGIN) / CELL - 0.5)), 0, N - 1)
		if clipped:
			i0 = maxi(i0, clip.position.x)
			i1 = mini(i1, clip.end.x - 1)
			j0 = maxi(j0, clip.position.y)
			j1 = mini(j1, clip.end.y - 1)
			if i1 < i0 or j1 < j0:
				continue
		if big:
			_mark(i0, j0, i1, j1)
		for j in range(j0, j1 + 1):
			var row: = j * N
			var cy: = ORIGIN + (float(j) + 0.5) * CELL
			for i in range(i0, i1 + 1):
				var c: = Vector2(ORIGIN + (float(i) + 0.5) * CELL, cy)
				if c.distance_squared_to(Geometry2D.get_closest_point_to_segment(c, a, b)) <= r2:
					if not lanes.is_empty() and _in_lanes(c, lanes):
						continue
					solid[row + i] = 1
					block_mask[row + i] = 1



var _lanes: Array = []



static func _ramp_lanes(block: Array) -> Array:
	var out: Array = []
	for r in block:
		if r is Dictionary and r.has("ramp_lane"):
			var poly: PackedVector2Array = r.ramp_lane
			var box: = Rect2(poly[0], Vector2.ZERO)
			for q in poly:
				box = box.expand(q)
			out.append([poly, box])
	return out



static func _lanes_near(lanes: Array, rect: Rect2) -> Array:
	var out: Array = []
	for l: Array in lanes:
		if (l[1] as Rect2).grow(CELL).intersects(rect):
			out.append(l)
	return out



static func _in_lanes(c: Vector2, lanes: Array) -> bool:
	for l: Array in lanes:
		if (l[1] as Rect2).has_point(c) and Geometry2D.is_point_in_polygon(c, l[0]):
			return true
	return false





























func _block_oriented(at: Vector3, basis: Basis, size: Vector3) -> void :
	if solid.is_empty():
		return
	var r: = _oriented_bounds(at, basis, size).grow(SOLDIER_RADIUS + CELL)
	var i0: = clampi(int(floor((r.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(ceil((r.end.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(floor((r.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(ceil((r.end.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var inv: = Transform3D(basis, at).affine_inverse()
	var hx: = size.x * 0.5
	var hz: = size.z * 0.5
	if big:
		_mark(i0, j0, i1, j1)
	for j in range(j0, j1 + 1):
		var row: = j * N
		for i in range(i0, i1 + 1):
			var w: = fine_to_world(i, j)
			var l: Vector3 = inv * Vector3(w.x, 0.0, w.z)

			var dx: = maxf(absf(l.x) - hx, 0.0)
			var dz: = maxf(absf(l.z) - hz, 0.0)
			if dx * dx + dz * dz < SOLDIER_RADIUS * SOLDIER_RADIUS:
				solid[row + i] = 1




func _oriented_bounds(at: Vector3, basis: Basis, size: Vector3) -> Rect2:
	var ex: Vector3 = (basis * Vector3(size.x, 0.0, 0.0)).abs()
	var ez: Vector3 = (basis * Vector3(0.0, 0.0, size.z)).abs()
	var w: = ex.x + ez.x
	var h: = ex.z + ez.z
	return Rect2(at.x - w * 0.5, at.z - h * 0.5, w, h)
















func carve_lane(a: Vector3, b: Vector3, hw: float) -> void :
	if solid.is_empty():
		return
	var vo: = veh_only.size() == solid.size()
	var open: = maxf(hw - SOLDIER_RADIUS, CELL * 0.75)
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(open, open)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(open, open)
	var i0: = clampi(int(floor((lo.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(ceil((hi.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(floor((lo.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(ceil((hi.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var pa: = Vector2(a.x, a.z)
	var ab: = Vector2(b.x - a.x, b.z - a.z)
	var l2: = maxf(ab.length_squared(), 1e-06)
	var o2: = open * open
	for j in range(j0, j1 + 1):
		var row: = j * N
		for i in range(i0, i1 + 1):
			var p: = fine_to_world(i, j)
			if absf(p.x) > _bounds or absf(p.z) > _bounds:
				continue
			var q: = Vector2(p.x, p.z) - pa
			var t: = clampf(q.dot(ab) / l2, 0.0, 1.0)
			if (q - ab * t).length_squared() <= o2:
				solid[row + i] = 0
				if vo:
					veh_only[row + i] = 0











func shut_lane(a: Vector3, b: Vector3, hw: float) -> void :
	if solid.is_empty():
		return
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(hw, hw)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(hw, hw)
	var i0: = clampi(int(floor((lo.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(ceil((hi.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(floor((lo.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(ceil((hi.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var pa: = Vector2(a.x, a.z)
	var ab: = Vector2(b.x - a.x, b.z - a.z)
	var l2: = maxf(ab.length_squared(), 1e-06)
	var h2: = hw * hw
	for j in range(j0, j1 + 1):
		var row: = j * N
		for i in range(i0, i1 + 1):
			var p: = fine_to_world(i, j)
			if absf(p.x) > _bounds or absf(p.z) > _bounds:
				continue
			var q: = Vector2(p.x, p.z) - pa
			var t: = clampf(q.dot(ab) / l2, 0.0, 1.0)
			if (q - ab * t).length_squared() <= h2:
				solid[row + i] = 1


func _carve(r: Rect2) -> void :
	var inset: = r.grow( - SOLDIER_RADIUS)
	var i0: = 0
	var i1: = 0
	var j0: = 0
	var j1: = 0
	if inset.size.x >= 0.0:
		i0 = clampi(int(ceil((inset.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
		i1 = clampi(int(floor((inset.position.x + inset.size.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	else:
		i0 = _spine(r.position.x + r.size.x * 0.5)
		i1 = i0
	if inset.size.y >= 0.0:
		j0 = clampi(int(ceil((inset.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
		j1 = clampi(int(floor((inset.position.y + inset.size.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	else:
		j0 = _spine(r.position.y + r.size.y * 0.5)
		j1 = j0
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var p: = fine_to_world(i, j)
			if absf(p.x) > _bounds or absf(p.z) > _bounds:
				continue
			solid[j * N + i] = 0





func _spine(centre: float) -> int:
	return clampi(int(round((centre - ORIGIN) / CELL - 0.5)), 0, N - 1)





func _carve_spine(r: Rect2) -> void :
	_carve(r)
	if grids.is_empty() or solid.is_empty():
		return
	var inset: = r.grow( - SOLDIER_RADIUS)
	var i0: = 0
	var i1: = 0
	var j0: = 0
	var j1: = 0
	if inset.size.x >= 0.0:
		i0 = clampi(int(ceil((inset.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
		i1 = clampi(int(floor((inset.position.x + inset.size.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	else:
		i0 = _spine(r.position.x + r.size.x * 0.5)
		i1 = i0
	if inset.size.y >= 0.0:
		j0 = clampi(int(ceil((inset.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
		j1 = clampi(int(floor((inset.position.y + inset.size.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	else:
		j0 = _spine(r.position.y + r.size.y * 0.5)
		j1 = j0
	for g: AStarGrid2D in grids.values():
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				g.set_point_solid(Vector2i(i, j), solid[j * N + i] == 1)













func _rebuild_vehicle_region(i0: int, j0: int, i1: int, j1: int) -> void :
	if clearance.is_empty() or veh_solid.is_empty():
		return
	var pad: = int(ceil(VEHICLE_ROOM / CELL)) + 2
	var a0: = clampi(i0 - pad, 0, N - 1)
	var a1: = clampi(i1 + pad, 0, N - 1)
	var b0: = clampi(j0 - pad, 0, N - 1)
	var b1: = clampi(j1 + pad, 0, N - 1)
	var far: = float(N) * CELL * 2.0
	var diag: = CELL * sqrt(2.0)
	var vo: = veh_only.size() == N * N

	var io: = inf_only.size() == N * N
	for j in range(b0, b1 + 1):
		var row: = j * N
		for i in range(a0, a1 + 1):
			clearance[row + i] = 0.0 if solid[row + i] == 1\
			and not (io and inf_only[row + i] == 1) else far
	for j in range(b0, b1 + 1):
		var row: = j * N
		for i in range(a0, a1 + 1):
			var k: = row + i
			var d: = clearance[k]
			if d == 0.0:
				continue
			if i > 0:
				d = minf(d, clearance[k - 1] + CELL)
			if j > 0:
				d = minf(d, clearance[k - N] + CELL)
				if i > 0:
					d = minf(d, clearance[k - N - 1] + diag)
				if i < N - 1:
					d = minf(d, clearance[k - N + 1] + diag)
			clearance[k] = d
	for j in range(b1, b0 - 1, -1):
		var row: = j * N
		for i in range(a1, a0 - 1, -1):
			var k: = row + i
			var d: = clearance[k]
			if d == 0.0:
				continue
			if i < N - 1:
				d = minf(d, clearance[k + 1] + CELL)
			if j < N - 1:
				d = minf(d, clearance[k + N] + CELL)
				if i > 0:
					d = minf(d, clearance[k + N - 1] + diag)
				if i < N - 1:
					d = minf(d, clearance[k + N + 1] + diag)
			clearance[k] = d
	for j in range(b0, b1 + 1):
		var row: = j * N
		for i in range(a0, a1 + 1):
			var k: = row + i

			if big and clearance[k] > CAP:
				clearance[k] = CAP
			var blocked: = 1 if clearance[k] < VEHICLE_RADIUS else 0
			veh_solid[k] = blocked
			if _veh_grid == null:
				continue
			var c: = Vector2i(i, j)
			_veh_grid.set_point_solid(c, blocked == 1)
			if blocked == 1:
				continue
			var room: = clampf((VEHICLE_ROOM - clearance[k]) / VEHICLE_ROOM, 
				0.0, 1.0)
			_veh_grid.set_point_weight_scale(c, 
				1.0 + VEHICLE_ROOM_WEIGHT * room * room)


	if vo:
		for j in range(b0, b1 + 1):
			var row: = j * N
			for i in range(a0, a1 + 1):
				var k: = row + i
				if veh_only[k] == 1 and veh_solid[k] == 0:
					veh_solid[k] = 1
					if _veh_grid != null:
						_veh_grid.set_point_solid(Vector2i(i, j), true)
	_rebuild_hull_region(a0, b0, a1, b1)
































static var old_breach_scan: = UserArgs.args.has("--oldbreachscan")


var box_index: Arena = null


func open_rects(rects: Array, boxes: Array[Dictionary]) -> void :
	if rects.is_empty():
		return
	var r: = SOLDIER_RADIUS
	var changed: Array[Vector2i] = []
	var masked: = block_mask.size() == solid.size()
	var io: = inf_only.size() == solid.size()

	for rect: Rect2 in rects:


		var grown: = rect.grow(r)
		var i0: = clampi(int(ceil((grown.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
		var i1: = clampi(int(floor((grown.end.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
		var j0: = clampi(int(ceil((grown.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
		var j1: = clampi(int(floor((grown.end.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
		if i1 < i0 or j1 < j0:
			continue

		var candidates: Array[Dictionary] = []
		var candidates_ready: = false
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				var k: = j * N + i
				if solid[k] == 0:
					continue

				if masked and block_mask[k] == 1:
					continue

				if io and inf_only[k] == 1:
					continue
				var p: = fine_to_world(i, j)
				if absf(p.x) > _bounds or absf(p.z) > _bounds:
					continue
				if not candidates_ready:
					candidates = _breach_boxes(boxes, fine_to_world(i0, j0), 
						fine_to_world(i1, j1), r, false)
					candidates_ready = true
				if _still_solid(p, candidates, r):
					continue
				solid[k] = 0
				changed.append(Vector2i(i, j))

	if changed.is_empty():
		return


	for g: AStarGrid2D in grids.values():
		for cell in changed:
			g.set_point_solid(cell, false)







	if hier_kept():
		var lo: = fine_to_world(changed[0].x, changed[0].y)
		var hi: = lo
		for cell: Vector2i in changed:
			var w: = fine_to_world(cell.x, cell.y)
			lo.x = minf(lo.x, w.x)
			lo.z = minf(lo.z, w.z)
			hi.x = maxf(hi.x, w.x)
			hi.z = maxf(hi.z, w.z)
		var mid: = (lo + hi) * 0.5
		open_hierarchy_region(mid, maxf(hi.x - lo.x, hi.z - lo.z) * 0.5)

	_open_sight(rects, boxes)



func _still_solid(p: Vector3, boxes: Array[Dictionary], r: float) -> bool:
	for b in boxes:
		if b.get("dead", false) or not b.get("walk", true):
			continue
		var s: Vector3 = b.size
		if s.y < STEP_OVER:
			continue
		var c: Vector3 = b.center
		if absf(p.x - c.x) <= s.x * 0.5 + r and absf(p.z - c.z) <= s.z * 0.5 + r:
			return true
	return false










func _breach_boxes(boxes: Array[Dictionary], lo: Vector3, hi: Vector3, 
		padding: float, sight: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []



	if box_index != null and not old_breach_scan and is_same(boxes, box_index.boxes):
		var ids: = box_index.box_indices_in(Rect2(lo.x - padding, lo.z - padding, 
			hi.x - lo.x + padding * 2.0, hi.z - lo.z + padding * 2.0).grow(0.05))
		ids.sort()
		var last: = -1
		for i in ids:
			if i == last:
				continue
			last = i
			var bi: Dictionary = boxes[i]
			if bi.get("dead", false):
				continue
			if sight:
				if not bi.high:
					continue
			elif not bi.get("walk", true):
				continue
			var si: Vector3 = bi.size
			if si.y < (0.35 if sight else STEP_OVER):
				continue
			var ci: Vector3 = bi.center
			if absf(clampf(ci.x, lo.x, hi.x) - ci.x) > si.x * 0.5 + padding\
			or absf(clampf(ci.z, lo.z, hi.z) - ci.z) > si.z * 0.5 + padding:
				continue
			out.append(bi)
		return out
	for b in boxes:
		if b.get("dead", false):
			continue
		if sight:
			if not b.high:
				continue
		elif not b.get("walk", true):
			continue
		var s: Vector3 = b.size
		if s.y < (0.35 if sight else STEP_OVER):
			continue
		var c: Vector3 = b.center
		if absf(clampf(c.x, lo.x, hi.x) - c.x) > s.x * 0.5 + padding\
		or absf(clampf(c.z, lo.z, hi.z) - c.z) > s.z * 0.5 + padding:
			continue
		out.append(b)
	return out


























func dig_update(boxes: Array[Dictionary], carve: Array, region: Rect2, 
		block: Array = [], veh: = true) -> void :













	var grown: = region.grow(SOLDIER_RADIUS + CELL)
	var i0: = clampi(int(ceil((grown.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(floor((grown.end.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(ceil((grown.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(floor((grown.end.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	if i1 < i0 or j1 < j0:
		return

	for j in range(j0, j1 + 1):
		var row: = j * N
		for i in range(i0, i1 + 1):
			var p: = fine_to_world(i, j)
			solid[row + i] = 1 if (absf(p.x) > _bounds or absf(p.z) > _bounds) else 0





	if veh_only.size() != N * N:
		for r in block:
			if r is Dictionary and r.has("veh_only"):
				veh_only.resize(N * N)
				veh_only.fill(0)
				break
	if veh_only.size() == N * N:
		for j in range(j0, j1 + 1):
			var row: = j * N
			for i in range(i0, i1 + 1):
				veh_only[row + i] = 0

	if inf_only.size() == N * N:
		for j in range(j0, j1 + 1):
			var row: = j * N
			for i in range(i0, i1 + 1):
				inf_only[row + i] = 0





	var reach: = grown.grow(SOLDIER_RADIUS)
	for b in boxes:
		if b.get("dead", false):
			continue
		var s: Vector3 = b.size
		if s.y < STEP_OVER or not b.get("walk", true):
			continue
		var c: Vector3 = b.center
		if not reach.intersects(Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)):
			continue
		_stamp_solid(c, s)











	var patch: = Rect2i(i0, j0, i1 - i0 + 1, j1 - j0 + 1)
	for r in block:
		if r is Rect2:
			if grown.intersects((r as Rect2).grow(SOLDIER_RADIUS)):
				_block(r, patch)
		elif r is Dictionary and r.has("veh_only"):
			if grown.intersects(r.veh_only):
				_block_veh(r.veh_only, grown)
		elif r is Dictionary and r.has("band"):
			continue
		elif r is Dictionary and (r.has("cliff") or r.has("ramp_lane")):
			continue
		elif grown.intersects(_oriented_bounds(r.at, r.basis, r.size)):
			_block_oriented(r.at, r.basis, r.size)

	for c in carve:
		if c is Rect2:
			if grown.intersects(c):
				_carve(c)



		elif c is Dictionary and c.has("spine"):
			if grown.intersects(c.reach):
				_carve_spine(c.spine)
		elif c is Dictionary and not c.get("shut", false):
			var a: Vector3 = c.a
			var b2: Vector3 = c.b
			var pad: float = float(c.hw) + CELL
			var span: = Rect2(minf(a.x, b2.x) - pad, minf(a.z, b2.z) - pad, 
				absf(b2.x - a.x) + pad * 2.0, absf(b2.z - a.z) + pad * 2.0)
			if grown.intersects(span):
				carve_lane(a, b2, float(c.hw))

	for c in carve:
		if c is Dictionary and c.get("shut", false):
			var sa: Vector3 = c.a
			var sb: Vector3 = c.b
			var spad: float = float(c.hw) + CELL
			if grown.intersects(Rect2(minf(sa.x, sb.x) - spad, minf(sa.z, sb.z) - spad, 
					absf(sb.x - sa.x) + spad * 2.0, absf(sb.z - sa.z) + spad * 2.0)):
				shut_lane(sa, sb, float(c.hw))

	for r in block:
		if r is Dictionary and r.has("band") and grown.intersects(r.rect):
			_block_band(r.band, patch)

	for r in block:
		if r is Dictionary and r.has("cliff") and grown.intersects(r.rect):
			_block_cliff(r.cliff, float(r.hw), patch, r.get("hws", PackedFloat32Array()), _lanes_near(_lanes, r.rect))












	if veh:
		_rebuild_vehicle_region(i0, j0, i1, j1)



	for g: AStarGrid2D in grids.values():
		for j in range(j0, j1 + 1):
			var row: = j * N
			for i in range(i0, i1 + 1):
				g.set_point_solid(Vector2i(i, j), solid[row + i] == 1)






	if hier_kept():
		var lo: = fine_to_world(i0, j0)
		var hi: = fine_to_world(i1, j1)
		if big:



			var bpv: = SB / 4
			var h0: = world_to_hier(lo)
			var h1: = world_to_hier(hi)
			var s0: = Vector2i((h0.x / bpv) * bpv, (h0.y / bpv) * bpv)
			var s1: = Vector2i(mini((h1.x / bpv) * bpv + bpv - 1, HN - 1), 
				mini((h1.y / bpv) * bpv + bpv - 1, HN - 1))
			if _split_hier_blocks(s0.x, s0.y, s1.x, s1.y):
				lo = Vector3(ORIGIN + float(s0.x) * HCELL, 0.0, ORIGIN + float(s0.y) * HCELL)
				hi = Vector3(ORIGIN + float(s1.x + 1) * HCELL, 0.0, 
					ORIGIN + float(s1.y + 1) * HCELL)
		open_hierarchy_region((lo + hi) * 0.5, 
			maxf(hi.x - lo.x, hi.z - lo.z) * 0.5)






func rebuild_vehicle_patch(region: Rect2) -> void :
	var grown: = region.grow(SOLDIER_RADIUS + CELL)
	var i0: = clampi(int(ceil((grown.position.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(floor((grown.end.x - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(ceil((grown.position.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(floor((grown.end.y - ORIGIN) / CELL - 0.5)), 0, N - 1)
	if i1 < i0 or j1 < j0:
		return
	_rebuild_vehicle_region(i0, j0, i1, j1)





func _open_sight(rects: Array, boxes: Array[Dictionary]) -> void :
	for rect: Rect2 in rects:
		var i0: = clampi(int(floor((rect.position.x - ORIGIN) / CCELL)), 0, CN - 1)
		var i1: = clampi(int(floor((rect.end.x - ORIGIN) / CCELL)), 0, CN - 1)
		var j0: = clampi(int(floor((rect.position.y - ORIGIN) / CCELL)), 0, CN - 1)
		var j1: = clampi(int(floor((rect.end.y - ORIGIN) / CCELL)), 0, CN - 1)
		var candidates: Array[Dictionary] = []
		var candidates_ready: = false
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				if sight_block[j * CN + i] == 0:
					continue
				var p: = Vector3(ORIGIN + (i + 0.5) * CCELL, 0.0, 
					ORIGIN + (j + 0.5) * CCELL)
				if not candidates_ready:
					candidates = _breach_boxes(boxes, coarse_to_world(i0, j0), 
						coarse_to_world(i1, j1), 0.0, true)
					candidates_ready = true
				if _still_blocks_sight(p, candidates):
					continue
				sight_block[j * CN + i] = 0


func _still_blocks_sight(p: Vector3, boxes: Array[Dictionary]) -> bool:
	for b in boxes:




		if b.get("dead", false) or not b.high:
			continue
		var s: Vector3 = b.size
		if s.y < 0.35:
			continue
		var c: Vector3 = b.center
		if absf(p.x - c.x) <= s.x * 0.5 and absf(p.z - c.z) <= s.z * 0.5:
			return true
	return false




func _grid_for(team: int) -> AStarGrid2D:
	var g: AStarGrid2D = grids.get(team)
	if g != null:
		return g
	g = AStarGrid2D.new()
	g.region = Rect2i(0, 0, N, N)
	g.cell_size = Vector2(CELL, CELL)
	g.offset = Vector2(ORIGIN + CELL * 0.5, ORIGIN + CELL * 0.5)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.update()
	for j in N:
		for i in N:
			if solid[j * N + i] == 1:
				g.set_point_solid(Vector2i(i, j), true)
	grids[team] = g
	return g





func prepare_mass_pathing(_teams: int) -> void :
	mass_pathing = true
	_coarse_grid_for(0)


func _coarse_id(c: Vector2i) -> int:
	return c.y * HN + c.x







func _ensure_coarse_topology() -> void :
	if _coarse_walkable.size() == HN * HN:
		return
	if big:
		_ensure_coarse_topology_big()
		return
	_coarse_walkable.resize(HN * HN)
	_coarse_walkable.fill(0)
	_coarse_rep.resize(HN * HN * 2)
	_coarse_rep.fill(INF)
	_coarse_links.clear()
	for j in HN:
		for i in HN:
			var id: = j * HN + i




			var rep: = _hier_rep_for(i, j)
			if rep == Vector3.INF:
				continue
			_coarse_walkable[id] = 1
			_coarse_rep[id * 2] = rep.x
			_coarse_rep[id * 2 + 1] = rep.z

	var dirs: = [Vector2i(1, 0), Vector2i(0, 1), 
		Vector2i(1, 1), Vector2i(-1, 1)]
	for j in HN:
		for i in HN:
			var a: = Vector2i(i, j)
			var aid: = _coarse_id(a)
			if _coarse_walkable[aid] == 0:
				continue
			for d: Vector2i in dirs:
				var b: = a + d
				if b.x < 0 or b.y < 0 or b.x >= HN or b.y >= HN:
					continue
				var bid: = _coarse_id(b)
				if _coarse_walkable[bid] == 0:
					continue


				if d.x != 0 and d.y != 0:
					if _coarse_walkable[_coarse_id(Vector2i(a.x + d.x, a.y))] == 0\
					or _coarse_walkable[_coarse_id(Vector2i(a.x, a.y + d.y))] == 0:
						continue
				if not walk_clear(hier_to_world(a.x, a.y), 
						hier_to_world(b.x, b.y)):
					continue
				_coarse_links.append(aid)
				_coarse_links.append(bid)
	_build_coarse_components()





func _build_coarse_components() -> void :
	_comp_alias.clear()
	var count: = HN * HN
	var parent: = PackedInt32Array()
	parent.resize(count)
	parent.fill(-1)
	for id in count:
		if _coarse_walkable[id] == 1:
			parent[id] = id
	for k in range(0, _coarse_links.size(), 2):
		var a: = _coarse_union_root(parent, _coarse_links[k])
		var b: = _coarse_union_root(parent, _coarse_links[k + 1])
		if a != b:
			parent[b] = a

	_coarse_components.resize(count)
	_coarse_components.fill(-1)
	var labels: = {}
	var next_label: = 0
	for id in count:
		if parent[id] < 0:
			continue
		var root: = _coarse_union_root(parent, id)
		if not labels.has(root):
			labels[root] = next_label
			next_label += 1
		_coarse_components[id] = int(labels[root])











var _comp_alias: = {}


func _comp_root(label: int) -> int:
	var l: = label
	var guard: = 0
	while _comp_alias.has(l) and guard < 64:
		l = int(_comp_alias[l])
		guard += 1
	return l




func _comp_of(id: int) -> int:
	if _coarse_components.size() != HN * HN:
		return -1
	var l: = _coarse_components[id]
	return -1 if l < 0 else _comp_root(l)















func open_hierarchy_region(centre: Vector3, radius: float) -> void :

	if not hier_kept() or _coarse_walkable.size() != HN * HN:
		return
	var r: = maxf(radius, HCELL) + HCELL
	var lo: = world_to_hier(centre - Vector3(r, 0.0, r))
	var hi: = world_to_hier(centre + Vector3(r, 0.0, r))
	var i0: = maxi(lo.x - 1, 0)
	var i1: = mini(hi.x + 1, HN - 1)
	var j0: = maxi(lo.y - 1, 0)
	var j1: = mini(hi.y + 1, HN - 1)
	if i1 < i0 or j1 < j0:
		return

	var opened: Array[int] = []
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var id: = _coarse_id(Vector2i(i, j))
			if _coarse_walkable[id] == 1:
				continue
			var rep: = _hier_rep_for(i, j)
			if rep == Vector3.INF:
				continue
			_coarse_walkable[id] = 1
			_coarse_rep[id * 2] = rep.x
			_coarse_rep[id * 2 + 1] = rep.z
			if not _hier_node.is_empty():
				_hier_node[id] = id



				for g: AStar2D in _coarse_grids.values():
					if not g.has_point(id):
						g.add_point(id, Vector2(rep.x, rep.z), 1.0)
			opened.append(id)

	var dirs: = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), 
		Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]
	var added: = 0
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var a: = Vector2i(i, j)
			var aid: = _coarse_id(a)
			if _coarse_walkable[aid] == 0:
				continue
			for d: Vector2i in dirs:
				var b: = a + d
				if b.x < 0 or b.y < 0 or b.x >= HN or b.y >= HN:
					continue
				var bid: = _coarse_id(b)
				if bid <= aid or _coarse_walkable[bid] == 0:
					continue
				if d.x != 0 and d.y != 0:
					if _coarse_walkable[_coarse_id(Vector2i(a.x + d.x, a.y))] == 0\
					or _coarse_walkable[_coarse_id(Vector2i(a.x, a.y + d.y))] == 0:
						continue


				var pa: = _hier_pid(aid)
				var pb: = _hier_pid(bid)
				if pa == pb or _coarse_connected(pa, pb):
					continue
				if not walk_clear(hier_to_world(a.x, a.y), 
						hier_to_world(b.x, b.y)):
					continue
				_coarse_links.append(pa)
				_coarse_links.append(pb)
				_coarse_link_live(pa, pb, a, b)
				_merge_components(pa, pb)
				added += 1

	if added > 0 or not opened.is_empty():



		_coarse_cache.clear()
		_fine_cache.clear()


func _coarse_connected(aid: int, bid: int) -> bool:
	if _active_coarse != null and _active_coarse.has_point(aid)\
	and _active_coarse.has_point(bid):
		return _active_coarse.are_points_connected(aid, bid)
	return false



func _coarse_link_live(aid: int, bid: int, a: Vector2i, b: Vector2i) -> void :
	for g: AStar2D in _coarse_grids.values():
		if not g.has_point(aid):
			var pa: = hier_to_world(a.x, a.y)
			g.add_point(aid, Vector2(pa.x, pa.z), 1.0)
		if not g.has_point(bid):
			var pb: = hier_to_world(b.x, b.y)
			g.add_point(bid, Vector2(pb.x, pb.z), 1.0)
		g.connect_points(aid, bid, true)


func _merge_components(aid: int, bid: int) -> void :
	if _coarse_components.size() != HN * HN:
		return
	var la: = _coarse_components[aid]
	var lb: = _coarse_components[bid]
	if la < 0 or lb < 0:



		if la < 0 and lb >= 0:
			_coarse_components[aid] = lb
		elif lb < 0 and la >= 0:
			_coarse_components[bid] = la
		return
	var ra: = _comp_root(la)
	var rb: = _comp_root(lb)
	if ra != rb:
		_comp_alias[rb] = ra


func _coarse_union_root(parent: PackedInt32Array, at: int) -> int:
	var root: = at
	while parent[root] != root:
		root = parent[root]
	while parent[at] != at:
		var next: = parent[at]
		parent[at] = root
		at = next
	return root



func _coarse_grid_for(team: int) -> AStar2D:
	var g: AStar2D = _coarse_grids.get(team)
	if g != null:
		return g
	_ensure_coarse_topology()
	g = AStar2D.new()
	if big:


		for id in HN * HN:
			if _hier_node[id] == id:
				g.add_point(id, Vector2(_coarse_rep[id * 2], _coarse_rep[id * 2 + 1]), 1.0)
		for k in range(0, _coarse_links.size(), 2):
			g.connect_points(_coarse_links[k], _coarse_links[k + 1], true)
		_coarse_grids[team] = g
		return g
	g.reserve_space(HN * HN)
	var applied: PackedFloat32Array = _applied.get(team, PackedFloat32Array())
	var have_weights: = applied.size() == CN * CN
	for j in HN:
		for i in HN:
			var cell: = Vector2i(i, j)
			var id: = _coarse_id(cell)
			if _coarse_walkable[id] == 0:
				continue
			var p: = hier_to_world(i, j)
			var tc: = world_to_coarse(p)
			var weight: = clampf(applied[tc.y * CN + tc.x], 1.0, HIER_WEIGHT_CAP)\
			if have_weights else 1.0
			g.add_point(id, Vector2(p.x, p.z), weight)
	for k in range(0, _coarse_links.size(), 2):
		g.connect_points(_coarse_links[k], _coarse_links[k + 1], true)
	_coarse_grids[team] = g
	return g


func _set_hierarchy_field_weight(ci: int, cj: int, weight: float) -> void :
	if _active_coarse == null:
		return



	var i0: = maxi(int(floor(float(ci) * CCELL / HCELL)) - 1, 0)
	var i1: = mini(int(ceil(float(ci + 1) * CCELL / HCELL)) + 1, HN - 1)
	var j0: = maxi(int(floor(float(cj) * CCELL / HCELL)) - 1, 0)
	var j1: = mini(int(ceil(float(cj + 1) * CCELL / HCELL)) + 1, HN - 1)
	var wanted: = Vector2i(ci, cj)
	weight = minf(weight, HIER_WEIGHT_CAP)
	for hj in range(j0, j1 + 1):
		for hi in range(i0, i1 + 1):
			if world_to_coarse(hier_to_world(hi, hj)) != wanted:
				continue
			var id: = _coarse_id(Vector2i(hi, hj))
			if _active_coarse.has_point(id):
				_active_coarse.set_point_weight_scale(id, weight)

























func _stamp_solid(c: Vector3, s: Vector3) -> void :
	var r: = SOLDIER_RADIUS
	var i0: = clampi(int(ceil((c.x - s.x * 0.5 - r - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var i1: = clampi(int(floor((c.x + s.x * 0.5 + r - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j0: = clampi(int(ceil((c.z - s.z * 0.5 - r - ORIGIN) / CELL - 0.5)), 0, N - 1)
	var j1: = clampi(int(floor((c.z + s.z * 0.5 + r - ORIGIN) / CELL - 0.5)), 0, N - 1)
	if big:
		_mark(i0, j0, i1, j1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			solid[j * N + i] = 1


func _stamp_sight(c: Vector3, s: Vector3) -> void :
	var i0: = clampi(int(floor((c.x - s.x * 0.5 - ORIGIN) / CCELL)), 0, CN - 1)
	var i1: = clampi(int(floor((c.x + s.x * 0.5 - ORIGIN) / CCELL)), 0, CN - 1)
	var j0: = clampi(int(floor((c.z - s.z * 0.5 - ORIGIN) / CCELL)), 0, CN - 1)
	var j1: = clampi(int(floor((c.z + s.z * 0.5 - ORIGIN) / CCELL)), 0, CN - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			sight_block[j * CN + i] = 1




func fine_to_world(i: int, j: int) -> Vector3:
	return Vector3(ORIGIN + (i + 0.5) * CELL, 0.0, ORIGIN + (j + 0.5) * CELL)


func world_to_fine(p: Vector3) -> Vector2i:
	return Vector2i(
		clampi(int((p.x - ORIGIN) / CELL), 0, N - 1), 
		clampi(int((p.z - ORIGIN) / CELL), 0, N - 1))


func world_to_coarse(p: Vector3) -> Vector2i:
	return Vector2i(
		clampi(int((p.x - ORIGIN) / CCELL), 0, CN - 1), 
		clampi(int((p.z - ORIGIN) / CCELL), 0, CN - 1))


func coarse_to_world(i: int, j: int) -> Vector3:
	return Vector3(ORIGIN + (i + 0.5) * CCELL, 0.0, 
		ORIGIN + (j + 0.5) * CCELL)


func world_to_hier(p: Vector3) -> Vector2i:
	return Vector2i(
		clampi(int((p.x - ORIGIN) / HCELL), 0, HN - 1), 
		clampi(int((p.z - ORIGIN) / HCELL), 0, HN - 1))















func hier_to_world(i: int, j: int) -> Vector3:
	var id: = j * HN + i
	if _coarse_rep.size() == HN * HN * 2 and _coarse_rep[id * 2] < INF:
		return Vector3(_coarse_rep[id * 2], 0.0, _coarse_rep[id * 2 + 1])
	return Vector3(ORIGIN + (i + 0.5) * HCELL, 0.0, 
		ORIGIN + (j + 0.5) * HCELL)






const HIER_PROBES: = [Vector2(0.62, 0.0), Vector2(-0.62, 0.0), 
	Vector2(0.0, 0.62), Vector2(0.0, -0.62), 
	Vector2(0.62, 0.62), Vector2(-0.62, -0.62), 
	Vector2(0.62, -0.62), Vector2(-0.62, 0.62)]




func _hier_rep_for(i: int, j: int) -> Vector3:
	var c: = Vector3(ORIGIN + (i + 0.5) * HCELL, 0.0, ORIGIN + (j + 0.5) * HCELL)
	if not is_solid_world(c):
		return c
	for o: Vector2 in HIER_PROBES:
		var p: = c + Vector3(o.x, 0.0, o.y)
		if not is_solid_world(p):
			return p
	return Vector3.INF











func covers(p: Vector3) -> bool:
	return absf(p.x) <= _bounds and absf(p.z) <= _bounds


func is_solid_world(p: Vector3) -> bool:
	var c: = world_to_fine(p)
	return solid[c.y * N + c.x] == 1
























func nearest_free(p: Vector3) -> Vector2i:
	var c: = world_to_fine(p)
	if solid[c.y * N + c.x] == 0:
		return c
	var best: = c
	var best_d: = INF
	for r in range(1, 14):
		if float(r) >= best_d:
			break
		for dj in range( - r, r + 1):
			for di in range( - r, r + 1):
				if absi(di) != r and absi(dj) != r:
					continue
				var i: = c.x + di
				var j: = c.y + dj
				if i < 0 or j < 0 or i >= N or j >= N:
					continue
				if solid[j * N + i] == 1:
					continue
				var d: = sqrt(float(di * di + dj * dj))
				if d < best_d:
					best_d = d
					best = Vector2i(i, j)
	return best





















const SYNC_PATH_BUDGET_US: = 2500
var sync_spent_us: = 0
static var sync_ration_on: = not UserArgs.args.has("--nosyncration")









static var storey_via_on: = not UserArgs.args.has("--oldstoreyvia")
const VIA_ARRIVE: = 12.0


func _via_the_ways(from: Vector3, to: Vector3, first: PackedVector3Array) -> PackedVector3Array:
	var ts: TerraceSet = Terraces.cur
	if ts == null:
		return first
	var first_short: = _route_short
	var via: = ts.storey_waypoints(Vector2(from.x, from.z), Vector2(to.x, to.z))
	if via.is_empty():
		return first
	var built: = PackedVector3Array()
	var at: = from
	var whole: = true
	for k in via.size() + 1:
		var goal3: = to
		if k < via.size():
			goal3 = Vector3(via[k].x, ts.y_at(via[k]), via[k].y)
		var leg: = _find_path_inner(at, goal3)
		if leg.is_empty():
			whole = false
			break
		built.append_array(leg)
		var end: = leg[leg.size() - 1]
		if k < via.size() and Vector2(end.x - goal3.x, end.z - goal3.z).length() > VIA_ARRIVE:
			whole = false
			break
		at = end
	var d_old: = INF if first.is_empty() else Vector2(first[first.size() - 1].x - to.x, first[first.size() - 1].z - to.z).length()
	var d_new: = INF if built.is_empty() else Vector2(built[built.size() - 1].x - to.x, built[built.size() - 1].z - to.z).length()
	if d_new < d_old - 1.0:
		if not whole:
			_route_short = true
		return built
	_route_short = first_short
	return first


func find_path(from: Vector3, to: Vector3) -> PackedVector3Array:
	last_path_deferred = false
	var t0: = Time.get_ticks_usec()
	var out: = _find_path_inner(from, to)
	if storey_via_on and Terraces.on and (out.is_empty() or _route_short) and not last_path_deferred:
		out = _via_the_ways(from, to, out)
	sync_spent_us += Time.get_ticks_usec() - t0
	last_path_ok = not out.is_empty()
	last_path_failed = not last_path_ok and not last_path_deferred
	last_path_partial = last_path_ok and (_route_short or _buried(to))
	return out





var _route_short: = false







func _buried(to: Vector3) -> bool:
	if not covers(to) or not is_solid_world(to):
		return false
	var c: = nearest_free(to)
	var w: = fine_to_world(c.x, c.y)
	return Vector2(w.x - to.x, w.z - to.z).length() > PARTIAL_END_M


func _find_path_inner(from: Vector3, to: Vector3) -> PackedVector3Array:
	_route_short = false
	if mass_pathing:



		var direct_clear: = walk_clear(from, to)
		if direct_clear and route_risk(_active_team, from, to) <= DIRECT_SAFE_RISK:
			var direct: = PackedVector3Array()
			direct.append(to)
			path_direct += 1
			return direct


		if not want_exact and from.distance_to(to) >= COARSE_MIN_ROUTE:
			var quick: = _find_coarse_path(from, to)
			if not quick.is_empty():
				path_coarse += 1
				return quick
			path_coarse_rejects += 1


		if direct_clear:
			var fallback: = PackedVector3Array()
			fallback.append(to)
			path_mass_direct += 1
			return fallback






		if fine_budget > 0 and (fine_spent_us == 0\
		or fine_spent_us < FINE_BUDGET_US):
			fine_budget -= 1
			var t0: = Time.get_ticks_usec()
			var exact: = _find_fine_path(from, to)
			var cost: = Time.get_ticks_usec() - t0
			fine_spent_us += cost
			path_fine_total_us += cost
			path_fine_worst_us = maxi(path_fine_worst_us, cost)
			if not exact.is_empty():
				path_exact_rescue += 1
				return exact


			path_mass_reject += 1
			return PackedVector3Array()
		path_defer += 1
		last_path_deferred = true
		return PackedVector3Array()
	if big:
		return _find_big(from, to)
	return _find_fine_path(from, to)












const FINE_CACHE_TTL_MS: = 1500
const FINE_CACHE_MAX: = 320
var _fine_cache: = {}
















const FINE_KEY_BITS: = 12
const FINE_KEY_OFFSET: = 2048


static func fine_key(a: Vector3, b: Vector3) -> int:
	var m: = (1 << FINE_KEY_BITS) - 1
	var ax: = clampi(int(a.x) + FINE_KEY_OFFSET, 0, m)
	var az: = clampi(int(a.z) + FINE_KEY_OFFSET, 0, m)
	var bx: = clampi(int(b.x) + FINE_KEY_OFFSET, 0, m)
	var bz: = clampi(int(b.z) + FINE_KEY_OFFSET, 0, m)
	return (((((ax << FINE_KEY_BITS) | az) << FINE_KEY_BITS) | bx) << FINE_KEY_BITS) | bz




static func fine_key_10(a: Vector3, b: Vector3) -> int:
	var ax: = clampi(int(a.x) + 512, 0, 1023)
	var az: = clampi(int(a.z) + 512, 0, 1023)
	var bx: = clampi(int(b.x) + 512, 0, 1023)
	var bz: = clampi(int(b.z) + 512, 0, 1023)
	return (((((ax << 10) | az) << 10) | bx) << 10) | bz


func _fine_key(a: Vector3, b: Vector3) -> int:
	return fine_key(a, b)



func _find_fine_path(from: Vector3, to: Vector3) -> PackedVector3Array:
	if mass_pathing:
		var key: = _fine_key(from, to)
		var hit: Array = _fine_cache.get(key, [])
		if not hit.is_empty() and SimClock.ms() <= int(hit[0]):
			var cached: PackedVector3Array = hit[1]

			if cached.is_empty():
				path_cache_hits += 1
				return PackedVector3Array() if route_copies else cached



			if walk_clear(from, cached[0]):
				path_cache_hits += 1
				_route_short = hit.size() > 2 and bool(hit[2])
				return cached.duplicate() if route_copies else cached
	var out: = _find_fine_path_uncached(from, to)
	if mass_pathing:
		if _fine_cache.size() >= FINE_CACHE_MAX:
			_fine_cache.clear()
		_fine_cache[_fine_key(from, to)] = [
			SimClock.ms() + FINE_CACHE_TTL_MS, 
			out.duplicate() if route_copies else out, _route_short]
	return out



































const BOUND_MARGIN: = 40
const BOUND_SPAN: = 3
const BOUND_MIN: = 70
const BOUND_MAX: = 130
const BOUND_MIN_WIDE: = 140
const BOUND_MAX_WIDE: = 320
static var bound_search: = true
























static func search_half(a: Vector2i, b: Vector2i, wide: = false) -> int:
	var span: int = maxi(absi(a.x - b.x), absi(a.y - b.y))
	var half: int = clampi(span * BOUND_SPAN + BOUND_MARGIN, 
		BOUND_MIN_WIDE if wide else BOUND_MIN, 
		BOUND_MAX_WIDE if wide else BOUND_MAX)
	return maxi(half, span / 2 + BOUND_MARGIN)




func _bound_search(a: Vector2i, b: Vector2i, grid: AStarGrid2D = null, 
		blocked: PackedByteArray = PackedByteArray(), 
		wide: = false) -> PackedInt32Array:
	var closed: = PackedInt32Array()
	if not bound_search:
		return closed
	if grid == null:
		grid = _active
		blocked = solid
	var half: = search_half(a, b, wide)
	var cx: int = (a.x + b.x) / 2
	var cy: int = (a.y + b.y) / 2
	var x0: int = cx - half
	var x1: int = cx + half
	var y0: int = cy - half
	var y1: int = cy + half


	if x0 < 0 and x1 >= N and y0 < 0 and y1 >= N:
		return closed
	for x in range(maxi(x0, 0), mini(x1, N - 1) + 1):
		_close_cell(grid, blocked, x, y0, closed)
		_close_cell(grid, blocked, x, y1, closed)
	for y in range(maxi(y0, 0), mini(y1, N - 1) + 1):
		_close_cell(grid, blocked, x0, y, closed)
		_close_cell(grid, blocked, x1, y, closed)
	return closed


func _close_cell(grid: AStarGrid2D, blocked: PackedByteArray, x: int, y: int, 
		closed: PackedInt32Array) -> void :
	if x < 0 or y < 0 or x >= N or y >= N:
		return
	var k: = y * N + x
	if blocked[k] == 1:
		return
	closed.append(k)
	grid.set_point_solid(Vector2i(x, y), true)


func _release_bound(closed: PackedInt32Array, grid: AStarGrid2D = null) -> void :
	if grid == null:
		grid = _active
	for k in closed:
		grid.set_point_solid(Vector2i(k % N, k / N), false)




static var probe_fine: = false






static var probe_hull: = false


func _find_fine_path_uncached(from: Vector3, to: Vector3) -> PackedVector3Array:
	path_fine += 1
	_win_partial = false
	var a: = nearest_free(from)
	var b: = nearest_free(to)
	var out: = PackedVector3Array()
	if a == b:
		out.append(to)
		return out
	var flat: = PackedVector2Array()
	var ring_n: = 0
	var _t0: = 0
	if big:

		_t0 = Time.get_ticks_usec()
		flat = _window_fine(a, b)
	else:
		if _active == null:
			_active = _grid_for(0)
		_t0 = Time.get_ticks_usec()
















		var goal: = b
		if long_partial_on and _big_half(a, b) < 0:
			var t: = _toward(a, b)
			if t.x >= 0 and t != a and t != b:
				goal = t
				_win_partial = true
				path_partial += 1
		var ring: = _bound_search(a, goal)
		flat = _active.get_point_path(a, goal, true)
		_release_bound(ring)
		ring_n = ring.size()
		if _win_partial and not flat.is_empty():
			var end: = Vector3(flat[flat.size() - 1].x, 0.0, flat[flat.size() - 1].y)
			if end.distance_to(to) > from.distance_to(to) - 2.0:
				flat = PackedVector2Array()
	var _us: = Time.get_ticks_usec() - _t0
	if probe_fine and _us > 8000:
		print("[fine] %d us  a=%s b=%s  cells=%d  d=%.1fm  ring=%d"
			%[_us, a, b, flat.size(), from.distance_to(to), ring_n])
	if flat.size() == 0:
		return out














	var got_there: = true
	if not _win_partial:
		var fend: = flat[flat.size() - 1]
		var bw: = fine_to_world(b.x, b.y)
		got_there = absf(fend.x - bw.x) < 0.01 and absf(fend.y - bw.z) < 0.01
	_route_short = _win_partial or not got_there

	var pts: Array[Vector3] = []
	for v in flat:
		pts.append(Vector3(v.x, 0.0, v.y))

















	if not _win_partial and not is_solid_world(to):
		if got_there:
			pts[pts.size() - 1] = Vector3(to.x, 0.0, to.z)
		else:
			pts.append(Vector3(to.x, 0.0, to.z))

	var simplified: Array[Vector3] = []
	var anchor: = Vector3(from.x, 0.0, from.z)
	var idx: = 0
	var guard: = 0


	var legs: = maxi(128, pts.size() + 1) if big else 128
	while idx < pts.size() and guard < legs:
		guard += 1

		var j: = mini(idx + 20, pts.size() - 1)
		while j > idx:
			if walk_clear(anchor, pts[j]):
				break
			j -= 1
		simplified.append(pts[j])
		anchor = pts[j]
		if j >= pts.size() - 1:
			break
		idx = j + 1
	for p in simplified:
		out.append(p)
	return out


func _nearest_free_coarse(p: Vector3) -> Vector2i:
	var c: = world_to_hier(p)
	var start_solid: = is_solid_world(p)
	if _coarse_walkable[_coarse_id(c)] == 1 and (start_solid\
	or walk_clear(p, hier_to_world(c.x, c.y))):
		return c
	var best: = Vector2i(-1, -1)
	var best_d: = INF
	for r in range(1, 11):
		if float(r) >= best_d:
			break
		for dj in range( - r, r + 1):
			for di in range( - r, r + 1):
				if absi(di) != r and absi(dj) != r:
					continue
				var id: = Vector2i(c.x + di, c.y + dj)
				if id.x < 0 or id.y < 0 or id.x >= HN or id.y >= HN\
				or _coarse_walkable[_coarse_id(id)] == 0:
					continue
				if not start_solid and not walk_clear(p, hier_to_world(id.x, id.y)):
					continue
				var d: = sqrt(float(di * di + dj * dj))
				if d < best_d:
					best_d = d
					best = id
	return best


func _coarse_cache_key(a: Vector2i, b: Vector2i) -> int:


	return ((a.y * HN + a.x) * HN + b.y) * HN + b.x








func warm_coarse() -> void :
	_coarse_grid_for(0)








func warm_grids(teams: int) -> void :
	if big or mass_pathing:
		return
	for t in teams:
		_grid_for(t)







func coarse_route(from: Vector3, to: Vector3, _team: = 0) -> PackedVector3Array:
	var out: = PackedVector3Array()




	var g: = _coarse_grid_for(0)
	var a: = _nearest_free_coarse(from)
	var b: = _nearest_free_coarse(to)
	if a.x < 0 or b.x < 0 or a == b:
		return out
	var aid: = _coarse_id(a)
	var bid: = _coarse_id(b)
	if _coarse_components.size() == HN * HN and _comp_of(aid) != _comp_of(bid):
		return out

	aid = _hier_pid(aid)
	bid = _hier_pid(bid)
	if aid == bid:
		return out







	var flat: PackedVector2Array = g.get_point_path(aid, bid, false)
	if flat.is_empty():
		return out


	for i in range(0, flat.size(), 3):
		out.append(Vector3(flat[i].x, 0.0, flat[i].y))
	var last: = flat[flat.size() - 1]
	if out.is_empty() or out[out.size() - 1] != Vector3(last.x, 0.0, last.y):
		out.append(Vector3(last.x, 0.0, last.y))
	return out






func led_length(from: Vector3, to: Vector3) -> float:
	if _coarse_walkable.size() != HN * HN:
		return -1.0
	var p: = coarse_route(from, to)
	if p.size() < 2:
		return -1.0
	var sum: = 0.0
	for k in range(1, p.size()):
		sum += Vector2(p[k].x - p[k - 1].x, p[k].z - p[k - 1].z).length()
	return sum






func sight_clear(a: Vector3, b: Vector3) -> bool:
	if sight_block.size() != CN * CN:
		return true
	return _coarse_clear(world_to_coarse(a), world_to_coarse(b))


func _find_coarse_path(from: Vector3, to: Vector3) -> PackedVector3Array:
	if _active_coarse == null:
		_active_coarse = _coarse_grid_for(0)
	var a: = _nearest_free_coarse(from)
	var b: = _nearest_free_coarse(to)
	if a.x < 0 or b.x < 0:
		return PackedVector3Array()
	if a == b:
		return PackedVector3Array()
	var aid: = _coarse_id(a)
	var bid: = _coarse_id(b)
	var ca: = _comp_of(aid)
	if _coarse_components.size() == HN * HN and (ca < 0 or ca != _comp_of(bid)):
		path_disconnected += 1
		return PackedVector3Array()



	var pa: = _hier_pid(aid)
	var pb: = _hier_pid(bid)
	if pa == pb:
		return PackedVector3Array()
	var now: = SimClock.ms()
	var key: = _coarse_cache_key(a, b) if _hier_node.is_empty() else pa * HN * HN + pb
	var flat: = PackedVector2Array()
	var cached: Array = _coarse_cache.get(key, [])
	if not cached.is_empty() and now <= int(cached[0]):
		flat = cached[1]
		path_cache_hits += 1
	else:
		flat = _active_coarse.get_point_path(pa, pb, false)
		if flat.is_empty():
			return PackedVector3Array()


		var last: = Vector3(flat[flat.size() - 1].x, 0.0, flat[flat.size() - 1].y)
		if _hier_pid(_coarse_id(world_to_hier(last))) != pb:
			return PackedVector3Array()
		if _coarse_cache.size() >= COARSE_CACHE_MAX:
			_coarse_cache.clear()
		_coarse_cache[key] = [now + COARSE_CACHE_TTL_MS, flat]

	var pts: Array[Vector3] = []
	for v in flat:
		pts.append(Vector3(v.x, 0.0, v.y))
	if pts.is_empty():
		return PackedVector3Array()



	if not is_solid_world(to):
		pts[pts.size() - 1] = Vector3(to.x, 0.0, to.z)

	var out: = PackedVector3Array()
	var anchor: = Vector3(from.x, 0.0, from.z)
	var idx: = 0
	var guard: = 0

	var legs: = maxi(128, pts.size() + 1) if big else 128
	while idx < pts.size() and guard < legs:
		guard += 1
		var j: = mini(idx + 16, pts.size() - 1)
		while j >= idx and not walk_clear(anchor, pts[j]):
			j -= 1


		if j < idx:







			if idx == 0 and out.is_empty() and is_solid_world(from):
				out.append(pts[idx])
				anchor = pts[idx]
				idx += 1
				continue





			var via: = _sidestep(anchor, pts[idx])
			if via != Vector3.INF:
				path_local_repair += 1
				out.append(via)
				out.append(pts[idx])
				anchor = pts[idx]
				idx += 1
				continue



			if big:
				var fix: = _leg_fix(anchor, pts, idx)
				if fix.size() >= 2:
					var reached: = int(fix[fix.size() - 1].x)
					for m in fix.size() - 1:
						out.append(fix[m])
					anchor = fix[fix.size() - 2]
					idx = reached + 1
					if idx >= pts.size():
						break
					continue
			return PackedVector3Array()
		out.append(pts[j])
		anchor = pts[j]
		if j >= pts.size() - 1:
			break
		idx = j + 1
	return out






const SIDESTEP_OFFSETS: = [0.75, -0.75, 1.5, -1.5]





func _sidestep(a: Vector3, b: Vector3) -> Vector3:
	var d: = b - a
	d.y = 0.0
	var span: = d.length()
	if span < 0.05:
		return Vector3.INF
	var n: = Vector3( - d.z, 0.0, d.x) / span
	var mid: = a + d * 0.5
	for off: float in SIDESTEP_OFFSETS:
		var via: = mid + n * off
		if is_solid_world(via):
			continue
		if walk_clear(a, via) and walk_clear(via, b):
			return via
	return Vector3.INF


func path_telemetry() -> String:
	var big_s: = " big=win%d/long%d/part%d/legfix%d" % [path_window, path_long, 
		path_partial, path_leg_fix] if big else ""
	return big_s + " route=d%d/c%d(hit%d,fix%d)/f%d(x%d)/rej%d,disc%d,dir%d,defer%d,drop%d dg=%d" % [
		path_direct, path_coarse, path_cache_hits, path_local_repair, path_fine, 
		path_exact_rescue, path_coarse_rejects, path_disconnected, 
		path_mass_direct, path_defer, path_mass_reject, 
		pending_danger_threats()]\
		+ (" fine=%.1f/%.1fms(worst/total)" % [float(path_fine_worst_us) * 0.001, 
			float(path_fine_total_us) * 0.001] if path_fine > 0 else "")




func is_vehicle_blocked(p: Vector3) -> bool:
	if veh_solid.is_empty():
		return is_solid_world(p)
	var c: = world_to_fine(p)
	return veh_solid[c.y * N + c.x] == 1












static var veh_grid_off: = -1


static func use_vehicle_grid() -> bool:
	if veh_grid_off < 0:
		veh_grid_off = 1 if UserArgs.args.has("--novehgrid") else 0
	return veh_grid_off == 0





static var hull_hier_off: = -1


static func use_hull_hierarchy() -> bool:
	if hull_hier_off < 0:
		hull_hier_off = 1 if UserArgs.args.has("--nohullhier") else 0
	return hull_hier_off == 0



func room_at(p: Vector3) -> float:
	if clearance.is_empty():
		return VEHICLE_ROOM
	var c: = world_to_fine(p)
	return clearance[c.y * N + c.x]










func drive_clear(a: Vector3, b: Vector3) -> bool:

	if not use_vehicle_grid():
		return walk_clear(a, b)
	if veh_solid.is_empty():
		return walk_clear(a, b)
	return _hull_line_clear(a.x, a.z, b.x, b.z)






func _hull_line_clear(ax: float, az: float, bx: float, bz: float) -> bool:
	var dx: = bx - ax
	var dz: = bz - az
	var steps: = int(sqrt(dx * dx + dz * dz) / (CELL * 0.7)) + 1
	var sx: = dx / float(steps)
	var sz: = dz / float(steps)
	var px: = ax
	var pz: = az
	for s in steps + 1:
		var cx: = clampi(int((px - ORIGIN) / CELL), 0, N - 1)
		var cz: = clampi(int((pz - ORIGIN) / CELL), 0, N - 1)
		if veh_solid[cz * N + cx] == 1:
			return false
		px += sx
		pz += sz
	return true











static var old_hull_pull: = UserArgs.args.has("--oldhullpull")

func _hull_line_room(ax: float, az: float, bx: float, bz: float, 
		need: float) -> bool:
	var dx: = bx - ax
	var dz: = bz - az
	var steps: = int(sqrt(dx * dx + dz * dz) / (CELL * 0.7)) + 1
	var sx: = dx / float(steps)
	var sz: = dz / float(steps)
	var px: = ax
	var pz: = az
	var vs: = not old_hull_pull and veh_solid.size() == N * N
	for s in steps + 1:
		var cx: = clampi(int((px - ORIGIN) / CELL), 0, N - 1)
		var cz: = clampi(int((pz - ORIGIN) / CELL), 0, N - 1)
		if clearance[cz * N + cx] < need or (vs and veh_solid[cz * N + cx] == 1):
			return false
		px += sx
		pz += sz
	return true




func drive_reach(from: Vector3, dir: Vector3, max_d: float) -> float:
	if veh_solid.is_empty() or max_d <= 0.0:
		return max_d
	var d: = Vector3(dir.x, 0.0, dir.z)
	if d.length_squared() < 0.0001:
		return max_d
	d = d.normalized()






	var step: = CELL * 0.7
	var travelled: = 0.0
	var ox: = from.x
	var oz: = from.z
	var dx: = d.x
	var dz: = d.z
	var bound: = _bounds
	while travelled < max_d:
		travelled = minf(travelled + step, max_d)
		var px: = ox + dx * travelled
		var pz: = oz + dz * travelled
		if absf(px) > bound or absf(pz) > bound:
			return travelled
		var cx: = clampi(int((px - ORIGIN) / CELL), 0, N - 1)
		var cz: = clampi(int((pz - ORIGIN) / CELL), 0, N - 1)
		if veh_solid[cz * N + cx] == 1:
			return maxf(travelled - step, 0.0)
	return max_d









func nearest_free_vehicle(p: Vector3) -> Vector3:
	if veh_solid.is_empty():
		var c0: = nearest_free(p)
		var w0: = fine_to_world(c0.x, c0.y)
		return Vector3(w0.x, 0.0, w0.z)
	var c: = world_to_fine(p)
	if veh_solid[c.y * N + c.x] == 0:
		return Vector3(p.x, 0.0, p.z)



	for r in range(1, 44):
		var best: = Vector2i(-1, -1)
		var best_room: = -1.0
		for dj in range( - r, r + 1):
			for di in range( - r, r + 1):
				if absi(di) != r and absi(dj) != r:
					continue
				var i: = c.x + di
				var j: = c.y + dj
				if i < 0 or j < 0 or i >= N or j >= N:
					continue
				var k: = j * N + i
				if veh_solid[k] == 1:
					continue
				if clearance[k] > best_room:
					best_room = clearance[k]
					best = Vector2i(i, j)
		if best.x >= 0:
			var w: = fine_to_world(best.x, best.y)
			return Vector3(w.x, 0.0, w.z)
	return Vector3(p.x, 0.0, p.z)

























const VCELL_K: = 4
const VCELL: = CELL * VCELL_K

const HULL_PULL_MAX: = 48



const HULL_SNAP_RINGS: = 20

const HULL_REFUSE_MS: = 4000










const HULL_PULL_ROOM: = 1.0
const HULL_LINKS: = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 1)]
const HULL_RING: = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), 
	Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]


const RING_DX: Array[int] = [1, -1, 0, 0, 1, -1, 1, -1]
const RING_DY: Array[int] = [0, 0, 1, -1, 1, -1, -1, 1]
var VN: = 0
var _hull_graph: AStar2D = null
var _hull_rep: = PackedFloat32Array()
var _hull_room: = PackedFloat32Array()
var _hull_comp: = PackedInt32Array()
var _hull_alias: = {}
var _hull_next_label: = 0
var _hull_refused: = {}
var _hull_unreachable: = false





var _hull_miss: = &""



var _hull_exact_cells: = 0
var _hull_exact_reached: = false




var _hull_partial: = false


var _hull_refuge: = {}





var _hull_relabel_active: = false
var _hull_relabel_start: = -1
var _hull_relabel_queue: = PackedInt32Array()
var _hull_relabel_head: = 0
var _hull_relabel_mark: = PackedInt32Array()
var _hull_relabel_pass: = 0
var _hull_relabel_us: = 0
var _hull_relabel_slices: = 0

var hull_route_partial: = 0
var hull_relabels: = 0


var hull_routes: = 0
var hull_route_us: = 0
var hull_route_worst_us: = 0
var hull_route_misses: = 0
var hull_route_refused: = 0
var hull_build_ms: = 0.0


var hull_exact_n: = 0
var hull_exact_us: = 0
var hull_exact_worst_us: = 0


func hull_route_line() -> String:
	return ("hullroute=%d(miss%d,ref%d,part%d,fall%d) avg=%.2fms worst=%.2fms"
		+ " exact=%d(%.1fms,worst %.1f) relabel=%d build=%.0fms") % [
		hull_routes, hull_route_misses, hull_route_refused, hull_route_partial, 
		veh_fallbacks, 
		float(hull_route_us) * 0.001 / float(maxi(hull_routes, 1)), 
		float(hull_route_worst_us) * 0.001, hull_exact_n, 
		float(hull_exact_us) * 0.001, float(hull_exact_worst_us) * 0.001, 
		hull_relabels, hull_build_ms]









const ROAD_WEIGHT: = 0.6


const ROAD_LINE_IN: = 0.5
const ROAD_LINE_STEP: = 4.0


func _road_field() -> RoadField:
	return box_index.field if box_index != null else null



func hull_road_k(x: float, z: float) -> float:
	if not HullMotion.road_on:
		return 1.0
	var f: = _road_field()
	if f == null:
		return 1.0
	return ROAD_WEIGHT if f.distance_at(Vector3(x, 0.0, z)) < Vehicle.ROAD_NEAR else 1.0










const BLOCK_ROAD_FAR: = 23.0
const BLOCK_SPOTS: = [2, 6, 10, 14]


func _hull_block_spot(bi: int, bj: int) -> Vector3:
	var mid: = fine_to_world(bi * SB + SB / 2, bj * SB + SB / 2)
	var f: = _road_field()
	if not HullMotion.road_on or f == null or f.distance_at(mid) > BLOCK_ROAD_FAR:
		return mid
	var best: = mid
	var best_d: = Vehicle.ROAD_NEAR
	for oj: int in BLOCK_SPOTS:
		for oi: int in BLOCK_SPOTS:
			var w: = fine_to_world(mini(bi * SB + oi, N - 1), mini(bj * SB + oj, N - 1))
			var d: = f.distance_at(w)
			if d < best_d:
				best_d = d
				best = w
	return best



func hull_road_weights() -> void :
	if _hull_graph == null:
		return
	for id: int in _hull_graph.get_point_ids():
		var p: = _hull_graph.get_point_position(id)
		var room: = clampf((VEHICLE_ROOM - _hull_room[id]) / VEHICLE_ROOM, 0.0, 1.0) if id < _hull_room.size() else 0.0

		var k: = hull_road_k(p.x, p.y)
		_hull_graph.set_point_weight_scale(id, (1.0 + VEHICLE_ROOM_WEIGHT * room * room) * k)


func _build_hull_hierarchy() -> void :
	var t0: = Time.get_ticks_usec()
	_hull_graph = null
	_hull_refused.clear()
	_hull_refuge.clear()
	_hull_alias.clear()
	_hull_relabel_active = false
	_hull_relabel_mark = PackedInt32Array()
	if veh_solid.is_empty() or clearance.is_empty():
		return
	if big:
		_build_hull_hierarchy_big(t0)
		return
	VN = int(ceil(float(N) / float(VCELL_K)))
	var n2: = VN * VN
	_hull_rep.resize(n2 * 2)
	_hull_rep.fill(INF)
	_hull_room.resize(n2)
	_hull_room.fill(0.0)
	var g: = AStar2D.new()
	g.reserve_space(n2)
	for cj in VN:
		for ci in VN:
			_hull_place(g, ci, cj)
	var parent: = PackedInt32Array()
	parent.resize(n2)
	parent.fill(-1)
	for id in n2:
		if _hull_rep[id * 2] < INF:
			parent[id] = id
	for cj in VN:
		for ci in VN:
			var id: = cj * VN + ci
			if parent[id] < 0:
				continue
			for d: Vector2i in HULL_LINKS:
				var ni: = ci + d.x
				var nj: = cj + d.y
				if ni < 0 or nj < 0 or ni >= VN or nj >= VN:
					continue
				var nid: = nj * VN + ni
				if parent[nid] < 0 or not _hull_link_ok(id, nid):
					continue
				g.connect_points(id, nid, true)
				var ra: = _coarse_union_root(parent, id)
				var rb: = _coarse_union_root(parent, nid)
				if ra != rb:
					parent[rb] = ra
	_hull_comp.resize(n2)
	_hull_comp.fill(-1)
	var labels: = {}
	_hull_next_label = 0
	for id in n2:
		if parent[id] < 0:
			continue
		var root: = _coarse_union_root(parent, id)
		if not labels.has(root):
			labels[root] = _hull_next_label
			_hull_next_label += 1
		_hull_comp[id] = int(labels[root])
	_hull_graph = g
	hull_build_ms = float(Time.get_ticks_usec() - t0) * 0.001







func _hull_place(g: AStar2D, ci: int, cj: int) -> void :
	var id: = cj * VN + ci
	var i0: = ci * VCELL_K
	var j0: = cj * VCELL_K
	var mi: = mini(i0 + VCELL_K / 2, N - 1)
	var mj: = mini(j0 + VCELL_K / 2, N - 1)
	var best_k: = mj * N + mi
	var best: = clearance[best_k]
	if best < VEHICLE_ROOM:
		for j in range(j0, mini(j0 + VCELL_K, N)):
			var row: = j * N
			for i in range(i0, mini(i0 + VCELL_K, N)):
				var c: = clearance[row + i]
				if c > best:
					best = c
					best_k = row + i
	if best < VEHICLE_RADIUS or veh_solid[best_k] == 1:
		_hull_rep[id * 2] = INF
		_hull_room[id] = 0.0
		return
	var w: = fine_to_world(best_k % N, best_k / N)
	_hull_rep[id * 2] = w.x
	_hull_rep[id * 2 + 1] = w.z
	_hull_room[id] = best
	var room: = clampf((VEHICLE_ROOM - best) / VEHICLE_ROOM, 0.0, 1.0)

	g.add_point(id, Vector2(w.x, w.z), (1.0 + VEHICLE_ROOM_WEIGHT * room * room) * hull_road_k(w.x, w.z))










func _hull_link_ok(a: int, b: int) -> bool:
	var ax: = _hull_rep[a * 2]
	var az: = _hull_rep[a * 2 + 1]
	var bx: = _hull_rep[b * 2]
	var bz: = _hull_rep[b * 2 + 1]
	var d: = sqrt((bx - ax) * (bx - ax) + (bz - az) * (bz - az))
	var need: = VEHICLE_RADIUS * 1.08 + d * 0.55 + CELL
	if _hull_room[a] >= need and _hull_room[b] >= need:
		return true
	return _hull_line_clear(ax, az, bx, bz)


func _hull_comp_of(id: int) -> int:
	var l: = _hull_comp[id]
	if l < 0:
		return -1
	var guard: = 0
	while _hull_alias.has(l) and guard < 64:
		l = int(_hull_alias[l])
		guard += 1
	_hull_comp[id] = l
	return l





func _rebuild_hull_region(i0: int, j0: int, i1: int, j1: int) -> void :
	if _hull_graph == null:
		return
	var c0: = maxi(i0 / VCELL_K - 1, 0)
	var c1: = mini(i1 / VCELL_K + 1, VN - 1)
	var d0: = maxi(j0 / VCELL_K - 1, 0)
	var d1: = mini(j1 / VCELL_K + 1, VN - 1)
	if big:



		var bpv: = SB / VCELL_K
		c0 = (c0 / bpv) * bpv
		d0 = (d0 / bpv) * bpv
		c1 = mini((c1 / bpv) * bpv + bpv - 1, VN - 1)
		d1 = mini((d1 / bpv) * bpv + bpv - 1, VN - 1)
		for bj in range(d0 / bpv, d1 / bpv + 1):
			for bi in range(c0 / bpv, c1 / bpv + 1):
				_split_hull_block(bi, bj)
	for cj in range(d0, d1 + 1):
		for ci in range(c0, c1 + 1):
			var id: = cj * VN + ci
			if _hull_graph.has_point(id):
				_hull_graph.remove_point(id)
			_hull_place(_hull_graph, ci, cj)
			if not _hull_node.is_empty():
				_hull_node[id] = id if _hull_rep[id * 2] < INF else -1
			if _hull_rep[id * 2] >= INF:
				_hull_comp[id] = -1
			elif _hull_comp[id] < 0:
				_hull_comp[id] = _hull_next_label
				_hull_next_label += 1
	for cj in range(d0, d1 + 1):
		for ci in range(c0, c1 + 1):
			var id: = cj * VN + ci
			if _hull_rep[id * 2] >= INF:
				continue
			for d: Vector2i in HULL_RING:
				var ni: = ci + d.x
				var nj: = cj + d.y
				if ni < 0 or nj < 0 or ni >= VN or nj >= VN:
					continue
				var nid: = nj * VN + ni


				var nn: = _hull_pid(nid)
				if _hull_rep[nid * 2] >= INF\
				or _hull_graph.are_points_connected(id, nn):
					continue
				if not _hull_link_ok(id, nid):
					continue
				_hull_graph.connect_points(id, nn, true)
				var la: = _hull_comp_of(id)
				var lb: = _hull_comp_of(nid)
				if la != lb:
					_hull_alias[lb] = la
	_hull_refused.clear()
	_hull_refuge.clear()
	if _hull_relabel_active:


		var again: = _hull_relabel_start
		_hull_relabel_active = false
		if _hull_graph.has_point(again):
			_hull_relabel_begin(again)




func _hull_entry(p: Vector3, spots: = PackedVector3Array(), radii: = PackedFloat32Array()) -> int:
	var ci: = clampi(int((p.x - ORIGIN) / VCELL), 0, VN - 1)
	var cj: = clampi(int((p.z - ORIGIN) / VCELL), 0, VN - 1)
	for r in 3:
		var best: = -1
		var best_d: = INF
		for dj in range( - r, r + 1):
			for di in range( - r, r + 1):
				if maxi(absi(di), absi(dj)) != r:
					continue
				var i: = ci + di
				var j: = cj + dj
				if i < 0 or j < 0 or i >= VN or j >= VN:
					continue
				var id: = j * VN + i
				var x: = _hull_rep[id * 2]
				if x >= INF:
					continue
				var z: = _hull_rep[id * 2 + 1]

				if not spots.is_empty() and _in_spots(x, z, spots, radii):
					continue
				var d: = (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z)
				if d >= best_d or not _hull_line_clear(p.x, p.z, x, z):
					continue
				best = id
				best_d = d
		if best >= 0:
			return best
	return -1



func _hull_nearest_in(p: Vector3, comp: int) -> int:
	var ci: = clampi(int((p.x - ORIGIN) / VCELL), 0, VN - 1)
	var cj: = clampi(int((p.z - ORIGIN) / VCELL), 0, VN - 1)
	var best: = -1
	var best_d: = INF
	var found_at: = -1
	for r in HULL_SNAP_RINGS + 1:


		if found_at >= 0 and r > found_at + 1:
			break
		for dj in range( - r, r + 1):
			for di in range( - r, r + 1):
				if maxi(absi(di), absi(dj)) != r:
					continue
				var i: = ci + di
				var j: = cj + dj
				if i < 0 or j < 0 or i >= VN or j >= VN:
					continue
				var id: = j * VN + i
				if _hull_rep[id * 2] >= INF or _hull_comp_of(id) != comp:
					continue
				var x: = _hull_rep[id * 2]
				var z: = _hull_rep[id * 2 + 1]
				var d: = (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z)
				if d < best_d:
					best_d = d
					best = id
					if found_at < 0:
						found_at = r
	return best










func _find_hull_route(start: Vector3, goal: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	_hull_unreachable = false
	_hull_miss = &""
	_hull_partial = false
	var a: = _hull_entry(start)
	if a < 0:
		_hull_miss = &"entry"
		return out
	var ca: = _hull_comp_of(a)
	var b: = _hull_entry(goal)
	if b < 0 or _hull_comp_of(b) != ca:
		b = _hull_nearest_in(goal, ca)
		if b < 0:
			_hull_unreachable = true
			_hull_miss = &"unreach"
			return out
		goal = Vector3(_hull_rep[b * 2], 0.0, _hull_rep[b * 2 + 1])



	var na: = _hull_pid(a)
	var nb: = _hull_pid(b)
	if a == b or na == nb:
		out.append(goal)
		return out
	var key: = na * VN * VN + nb
	var now: = SimClock.ms()
	if _hull_refused.has(key) and now < int(_hull_refused[key]):
		hull_route_refused += 1
		_hull_miss = &"cache"
		if hull_partial_on and _hull_refuge.has(key):


			var rn: int = _hull_refuge[key]
			if rn != na and _hull_graph.has_point(rn):
				var pflat: = _hull_graph.get_point_path(na, rn)
				if pflat.size() >= 2:
					_hull_partial = true
					_hull_miss = &""
					hull_route_partial += 1
					return _hull_pull(start, pflat)
		return out
	var flat: = _hull_graph.get_point_path(na, nb, hull_partial_on)
	if flat.is_empty():
		hull_route_refused += 1
		_hull_miss = &"graph"
		if _hull_refused.size() > 256:
			_hull_refused.clear()
			_hull_refuge.clear()
		_hull_refused[key] = now + HULL_REFUSE_MS
		return out
	if flat[flat.size() - 1] != _hull_graph.get_point_position(nb):








		hull_route_refused += 1
		_hull_partial = true
		if _hull_refused.size() > 256:
			_hull_refused.clear()
			_hull_refuge.clear()
		_hull_refused[key] = now + HULL_REFUSE_MS
		_hull_refuge[key] = _hull_graph.get_closest_point(flat[flat.size() - 1])
		_hull_relabel_begin(na)
		if flat.size() < 2:

			_hull_miss = &"graph"
			return out
		hull_route_partial += 1
		return _hull_pull(start, flat)
	flat.append(Vector2(goal.x, goal.z))
	return _hull_pull(start, flat)




func _road_marks(flat: PackedVector2Array) -> PackedInt32Array:
	var out: = PackedInt32Array()
	out.resize(flat.size() + 1)
	var f: = _road_field()
	var n: = 0
	out[0] = 0
	for i in flat.size():
		if f.distance_at(Vector3(flat[i].x, 0.0, flat[i].y)) < Vehicle.ROAD_NEAR:
			n += 1
		out[i + 1] = n
	return out






func _road_pull_ok(road: PackedInt32Array, on_road: bool, at: int, j: int, ax: float, az: float, 
		flat: PackedVector2Array) -> bool:
	if road.is_empty():
		return true
	var lo: = maxi(at + 1, 0)
	var skips: = j > lo and road[j] - road[lo] > 0
	if not on_road and not skips:
		return true
	var f: = _road_field()
	var lim: = Vehicle.ROAD_NEAR - ROAD_LINE_IN
	var dx: = flat[j].x - ax
	var dz: = flat[j].y - az
	var steps: = int(sqrt(dx * dx + dz * dz) / ROAD_LINE_STEP) + 1
	for k in range(1, steps + 1):
		var tt: = float(k) / float(steps)
		if f.distance_at(Vector3(ax + dx * tt, 0.0, az + dz * tt)) >= lim:
			return false
	return true





func _hull_pull(start: Vector3, flat: PackedVector2Array) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var ax: = start.x
	var az: = start.z
	var at: = -1
	var last: = flat.size() - 1
	var need: = VEHICLE_RADIUS + HULL_PULL_ROOM



	var road: PackedInt32Array = _road_marks(flat) if HullMotion.road_on and _road_field() != null else PackedInt32Array()
	var rf: = _road_field()
	while at < last:
		var good: = at + 1
		var bad: = -1
		var span: = 2

		var on_road: = not road.is_empty() and rf.distance_at(Vector3(ax, 0.0, az)) < Vehicle.ROAD_NEAR
		while true:
			var j: = mini(at + span, last)
			if j <= good:
				break
			if _hull_line_room(ax, az, flat[j].x, flat[j].y, need) and _road_pull_ok(road, on_road, at, j, ax, az, flat):
				good = j
				if j == last or span >= HULL_PULL_MAX:
					break
				span = mini(span * 2, HULL_PULL_MAX)
			else:
				bad = j
				break
		if bad > 0:
			var lo: = good
			var hi: = bad
			while hi - lo > 1:
				var m: = (lo + hi) >> 1
				if _hull_line_room(ax, az, flat[m].x, flat[m].y, need) and _road_pull_ok(road, on_road, at, m, ax, az, flat):
					lo = m
				else:
					hi = m
			good = lo
		var w: = flat[good]
		out.append(Vector3(w.x, 0.0, w.y))
		ax = w.x
		az = w.y
		at = good
	return out









static var round_asks: = 0
static var round_found: = 0
static var round_points_max: = 0
static var round_us: = 0
static var round_worst_us: = 0


func hull_route_round(from: Vector3, to: Vector3, spots: PackedVector3Array, 
		radii: PackedFloat32Array) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if spots.is_empty() or not use_vehicle_grid() or not use_hull_hierarchy() or _hull_graph == null:
		return out
	var t0: = Time.get_ticks_usec()
	round_asks += 1
	var start: = nearest_free_vehicle(from)
	var goal: = nearest_free_vehicle(to)
	var a: = _hull_entry(start, spots, radii)
	var b: = _hull_entry(goal, spots, radii)
	if a >= 0 and b >= 0 and _hull_comp_of(a) == _hull_comp_of(b):
		var na: = _hull_pid(a)
		var nb: = _hull_pid(b)
		if na != nb and _hull_graph.has_point(na) and _hull_graph.has_point(nb):
			var off: = PackedInt32Array()
			for k in spots.size():
				var s: = spots[k]
				var rr: float = radii[k] if k < radii.size() else 0.0
				var c0: = clampi(int((s.x - rr - ORIGIN) / VCELL), 0, VN - 1)
				var c1: = clampi(int((s.x + rr - ORIGIN) / VCELL), 0, VN - 1)
				var d0: = clampi(int((s.z - rr - ORIGIN) / VCELL), 0, VN - 1)
				var d1: = clampi(int((s.z + rr - ORIGIN) / VCELL), 0, VN - 1)
				for cj in range(d0, d1 + 1):
					for ci in range(c0, c1 + 1):
						var id: = cj * VN + ci
						var x: = _hull_rep[id * 2]
						if x >= INF or id == na or id == nb or _hull_pid(id) != id or _hull_merged_at(id):
							continue
						var z: = _hull_rep[id * 2 + 1]
						if (x - s.x) * (x - s.x) + (z - s.z) * (z - s.z) >= rr * rr:
							continue
						if not _hull_graph.has_point(id) or _hull_graph.is_point_disabled(id):
							continue
						_hull_graph.set_point_disabled(id, true)
						off.append(id)
			var flat: = _hull_graph.get_point_path(na, nb, false)
			for id in off:
				_hull_graph.set_point_disabled(id, false)
			round_points_max = maxi(round_points_max, off.size())
			if not flat.is_empty() and flat[flat.size() - 1] == _hull_graph.get_point_position(nb):
				flat.append(Vector2(goal.x, goal.z))
				out = _hull_pull(start, flat)
				round_found += 1
	var us: = Time.get_ticks_usec() - t0
	round_us += us
	round_worst_us = maxi(round_worst_us, us)
	return out



static func _in_spots(x: float, z: float, spots: PackedVector3Array, radii: PackedFloat32Array) -> bool:
	for i in spots.size():
		var s: = spots[i]
		var r: float = radii[i] if i < radii.size() else 0.0
		if (x - s.x) * (x - s.x) + (z - s.z) * (z - s.z) < r * r:
			return true
	return false

















func find_vehicle_path(from: Vector3, to: Vector3) -> PackedVector3Array:





	veh_paths += 1
	if not use_vehicle_grid():
		return find_path(from, to)
	if _veh_grid == null and not big:
		veh_fallbacks += 1
		return find_path(from, to)
	var start: = nearest_free_vehicle(from)
	var goal: = nearest_free_vehicle(to)
	var hier_us: = 0
	if use_hull_hierarchy() and _hull_graph != null:
		var t0: = Time.get_ticks_usec()
		var quick: = _find_hull_route(start, goal)
		var us: = Time.get_ticks_usec() - t0
		hier_us = us
		hull_routes += 1
		hull_route_us += us
		hull_route_worst_us = maxi(hull_route_worst_us, us)
		if not quick.is_empty():
			if probe_hull and _hull_partial:
				_probe_hull_rescue(from, to, start, goal, hier_us)
			return quick





		if _hull_unreachable or (hull_partial_on
				and (_hull_miss == &"graph" or _hull_miss == &"cache")):
			veh_fallbacks += 1
			if probe_hull and not _hull_unreachable:
				_probe_hull_rescue(from, to, start, goal, hier_us)
			return find_path(from, to)
		hull_route_misses += 1
	var t1: = Time.get_ticks_usec()






	var wide: = not (hull_partial_on and _hull_miss == &"entry")
	var exact: = _find_vehicle_path_exact(from, to, start, goal, wide)
	var ex_us: = Time.get_ticks_usec() - t1
	hull_exact_n += 1
	hull_exact_us += ex_us
	hull_exact_worst_us = maxi(hull_exact_worst_us, ex_us)
	if probe_hull and ex_us > 2000:
		_probe_hull_print(from, to, start, goal, hier_us, ex_us, exact, wide)
	return exact




func _find_vehicle_path_exact(from: Vector3, to: Vector3, start: Vector3, 
		goal: Vector3, wide: = true) -> PackedVector3Array:
	var out: = PackedVector3Array()
	_hull_exact_cells = 0
	_hull_exact_reached = false
	var a: = world_to_fine(start)
	var b: = world_to_fine(goal)
	if a == b:
		out.append(goal)
		return out
	if veh_solid[a.y * N + a.x] == 1 or veh_solid[b.y * N + b.x] == 1:
		veh_fallbacks += 1
		_hull_exact_cells = -2
		return find_path(from, to)
	var flat: = PackedVector2Array()
	if big:


		flat = _window_hull(a, b, wide)
	else:








		if long_partial_on and _big_half(a, b) < 0:
			veh_fallbacks += 1
			_hull_exact_cells = -1
			return find_path(from, to)
		var vring: = _bound_search(a, b, _veh_grid, veh_solid, wide)
		flat = _veh_grid.get_point_path(a, b, true)
		_release_bound(vring, _veh_grid)
	_hull_exact_cells = flat.size()
	_hull_exact_reached = not flat.is_empty() and world_to_fine(
		Vector3(flat[flat.size() - 1].x, 0.0, flat[flat.size() - 1].y)) == b
	if flat.size() == 0:
		veh_fallbacks += 1
		return find_path(from, to)

	var pts: Array[Vector3] = []
	for v in flat:
		pts.append(Vector3(v.x, 0.0, v.y))
	pts[pts.size() - 1] = goal

	var anchor: = Vector3(from.x, 0.0, from.z)
	var idx: = 0
	var guard: = 0
	var legs: = maxi(256, pts.size() + 1) if big else 256
	while idx < pts.size() and guard < legs:
		guard += 1
		var j: = mini(idx + 24, pts.size() - 1)
		while j > idx:
			if drive_clear(anchor, pts[j]):
				break
			j -= 1
		out.append(pts[j])
		anchor = pts[j]
		if j >= pts.size() - 1:
			break
		idx = j + 1
	return out



func _probe_hull_print(from: Vector3, to: Vector3, start: Vector3, goal: Vector3, 
		hier_us: int, ex_us: int, exact: PackedVector3Array, wide: = true) -> void :
	var a: = world_to_fine(start)
	var b: = world_to_fine(goal)
	var span: int = maxi(absi(a.x - b.x), absi(a.y - b.y))
	var half: = search_half(a, b, wide)
	var ca: = -1
	var cb: = -1
	var ea: = _hull_entry(start)
	var eb: = _hull_entry(goal)
	if ea >= 0:
		ca = _hull_comp_of(ea)
	if eb >= 0:
		cb = _hull_comp_of(eb)
	var ab: = _probe_hull_weights(a, b)
	var ab_s: = "n/a"
	if ab.size() == 5:
		ab_s = "weighted=%d us(%d cells) flat=%d us(%d cells) restore=%d us" % [
			ab[0], ab[2], ab[1], ab[3], ab[4]]
	print(("[hullprobe] exact %d us  miss=%s partial=%s hier=%d us  a=%s b=%s span=%d cells (%.0f m)"
		+ " half=%d  cells=%d reached=%s legs=%d  comp a=%d b=%d  ring again: %s"
		+ "  from=(%.0f,%.0f) to=(%.0f,%.0f)") % [
		ex_us, String(_hull_miss), _hull_partial, hier_us, a, b, span, span * CELL, half, 
		_hull_exact_cells, _hull_exact_reached, exact.size(), ca, cb, ab_s, 
		from.x, from.z, to.x, to.z])





func _probe_hull_rescue(from: Vector3, to: Vector3, start: Vector3, goal: Vector3, 
		hier_us: int) -> void :
	var partial: = _hull_partial
	var miss: = _hull_miss
	var t1: = Time.get_ticks_usec()
	var exact: = _find_vehicle_path_exact(from, to, start, goal, true)
	var ex_us: = Time.get_ticks_usec() - t1
	_hull_partial = partial
	_hull_miss = miss
	_probe_hull_print(from, to, start, goal, hier_us, ex_us, exact, true)








func _probe_hull_weights(a: Vector2i, b: Vector2i) -> PackedInt32Array:
	var out: = PackedInt32Array()
	if big or _veh_grid == null:
		return out
	var half: = search_half(a, b, true)
	var rect: = _window_rect(a, b, half)
	var ring: = _bound_search(a, b, _veh_grid, veh_solid, true)
	var t0: = Time.get_ticks_usec()
	var wgt: = _veh_grid.get_point_path(a, b, true)
	var t1: = Time.get_ticks_usec()
	_veh_grid.fill_weight_scale_region(rect, 1.0)
	var t2: = Time.get_ticks_usec()
	var flat: = _veh_grid.get_point_path(a, b, true)
	var t3: = Time.get_ticks_usec()
	_release_bound(ring, _veh_grid)
	for j in range(rect.position.y, rect.end.y):
		var row: = j * N
		for i in range(rect.position.x, rect.end.x):
			var k: = row + i
			if veh_solid[k] == 1:
				continue
			var room: = clampf((VEHICLE_ROOM - clearance[k]) / VEHICLE_ROOM, 0.0, 1.0)
			if room > 0.01:
				_veh_grid.set_point_weight_scale(Vector2i(i, j), 
					1.0 + VEHICLE_ROOM_WEIGHT * room * room)
	var t4: = Time.get_ticks_usec()
	out.append(t1 - t0)
	out.append(t3 - t2)
	out.append(wgt.size())
	out.append(flat.size())
	out.append(t4 - t3)
	return out




func _hull_relabel_begin(from: int) -> void :
	if _hull_relabel_active and _hull_relabel_start == from:
		return
	_hull_relabel_active = true
	_hull_relabel_start = from
	_hull_relabel_queue = PackedInt32Array()
	_hull_relabel_queue.append(from)
	_hull_relabel_head = 0
	if _hull_relabel_mark.size() != VN * VN:
		_hull_relabel_mark = PackedInt32Array()
		_hull_relabel_mark.resize(VN * VN)
		_hull_relabel_mark.fill(0)
	_hull_relabel_pass += 1
	_hull_relabel_mark[from] = _hull_relabel_pass
	_hull_relabel_us = 0
	_hull_relabel_slices = 0



func hull_relabel_due() -> bool:
	return _hull_relabel_active



func _hull_merged_at(id: int) -> bool:
	if _hull_merged.is_empty() or _hull_node.is_empty():
		return false
	var bpv: = SB / VCELL_K
	return _hull_merged[((id / VN) / bpv) * _sb_n + (id % VN) / bpv] == 1






func step_hull_relabel(budget_us: int) -> bool:
	if not _hull_relabel_active or _hull_graph == null:
		_hull_relabel_active = false
		return true
	var t0: = Time.get_ticks_usec()
	var deadline: = t0 + budget_us
	var p: = _hull_relabel_pass
	var n: = 0
	while _hull_relabel_head < _hull_relabel_queue.size():
		var id: = _hull_relabel_queue[_hull_relabel_head]
		_hull_relabel_head += 1
		if _hull_graph.has_point(id):
			for nid in _hull_graph.get_point_connections(id):
				if _hull_relabel_mark[nid] != p:
					_hull_relabel_mark[nid] = p
					_hull_relabel_queue.append(nid)
		n += 1
		if (n & 63) == 0 and Time.get_ticks_usec() > deadline:
			break
	_hull_relabel_us += Time.get_ticks_usec() - t0
	_hull_relabel_slices += 1
	if _hull_relabel_head < _hull_relabel_queue.size():
		return false


	var lab: = _hull_next_label
	_hull_next_label += 1
	var cells: = 0
	var bpv: = SB / VCELL_K
	for id in _hull_relabel_queue:
		if _hull_merged_at(id):
			var ci0: = ((id % VN) / bpv) * bpv
			var cj0: = ((id / VN) / bpv) * bpv
			for cj in range(cj0, mini(cj0 + bpv, VN)):
				for ci in range(ci0, mini(ci0 + bpv, VN)):
					_hull_comp[cj * VN + ci] = lab
					cells += 1
		else:
			_hull_comp[id] = lab
			cells += 1
	_hull_relabel_active = false
	hull_relabels += 1
	if probe_hull or UserArgs.args.has("--log"):
		print("[hullrelabel] label %d: %d nodes, %d cells, %d slices, %.1f ms" % [
			lab, _hull_relabel_queue.size(), cells, _hull_relabel_slices, 
			float(_hull_relabel_us) * 0.001])
	_hull_relabel_queue = PackedInt32Array()
	return true



func walk_clear(a: Vector3, b: Vector3) -> bool:
	var d: = b - a
	d.y = 0.0
	var len: = d.length()
	if len < 0.001:
		return true
	var steps: = int(len / (CELL * 0.7)) + 1
	for s in range(1, steps + 1):
		var p: = a + d * (float(s) / float(steps))
		var c: = world_to_fine(p)
		if solid[c.y * N + c.x] == 1:
			return false
	return true





































func update_danger(team: int, threats: Array, focus: = Vector3.ZERO) -> void :
	if big:

		_danger_jobs.erase(team)
		_remove_danger_job(team)
		var buf: = _danger_buffer(team)
		var touched: PackedInt32Array = _danger_spare_touch[team]
		for tc in _unique_threat_cells(threats, focus):
			_accumulate_danger_threat_big(buf, touched, tc)
		_commit_danger_big(team, buf, touched)
		return
	var field: = _empty_danger_field()
	var unique: = _unique_threat_cells(threats, focus)
	for tc in unique:
		_accumulate_danger_threat(field, tc)
	_commit_danger(team, field)





func queue_danger_update(team: int, threats: Array, focus: = Vector3.ZERO) -> void :
	if big:


		var buf: = _danger_buffer(team)
		var touched: PackedInt32Array = _danger_spare_touch[team]
		var cells: = _unique_threat_cells(threats, focus)
		if cells.is_empty():
			_danger_jobs.erase(team)
			_remove_danger_job(team)
			_commit_danger_big(team, buf, touched)
			return
		_danger_jobs[team] = {"field": buf, "threats": cells, "next": 0, "touch": touched}
		if not _danger_job_order.has(team):
			_danger_job_order.append(team)
		return
	var field: = _empty_danger_field()
	var unique: = _unique_threat_cells(threats, focus)
	if unique.is_empty():
		_danger_jobs.erase(team)
		_remove_danger_job(team)
		_commit_danger(team, field)
		return
	_danger_jobs[team] = {"field": field, "threats": unique, "next": 0}
	if not _danger_job_order.has(team):
		_danger_job_order.append(team)






func step_danger_updates(max_threats: = DANGER_THREATS_PER_STEP, 
		budget_us: = DANGER_STEP_BUDGET_US) -> void :
	if _danger_job_order.is_empty() or max_threats <= 0:
		return
	var started: = Time.get_ticks_usec()
	var processed: = 0
	while processed < max_threats and not _danger_job_order.is_empty()\
	and Time.get_ticks_usec() - started < budget_us:
		if _danger_job_cursor >= _danger_job_order.size():
			_danger_job_cursor = 0
		var team: int = _danger_job_order[_danger_job_cursor]
		if not _danger_jobs.has(team):
			_danger_job_order.remove_at(_danger_job_cursor)
			continue
		var job: Dictionary = _danger_jobs[team]
		var cells: Array = job.threats
		var next: int = int(job.next)
		if next >= cells.size():
			if job.has("touch"):
				_commit_danger_big(team, job.field, job.touch)
			else:
				_commit_danger(team, job.field)
			_danger_jobs.erase(team)
			_danger_job_order.remove_at(_danger_job_cursor)
			continue
		var field: PackedFloat32Array = job.field

		if job.has("touch"):
			_accumulate_danger_threat_big(field, job.touch, cells[next])
		else:
			_accumulate_danger_threat(field, cells[next])
		next += 1
		processed += 1
		if next >= cells.size():
			if job.has("touch"):
				_commit_danger_big(team, field, job.touch)
			else:
				_commit_danger(team, field)
			_danger_jobs.erase(team)
			_danger_job_order.remove_at(_danger_job_cursor)
		else:
			job.field = field
			job.next = next
			_danger_jobs[team] = job
			_danger_job_cursor = (_danger_job_cursor + 1) % _danger_job_order.size()
	if _danger_job_order.is_empty():
		_danger_job_cursor = 0


func pending_danger_threats() -> int:
	var left: = 0
	for team in _danger_jobs:
		var job: Dictionary = _danger_jobs[team]
		left += maxi((job.threats as Array).size() - int(job.next), 0)
	return left


func _empty_danger_field() -> PackedFloat32Array:
	var field: = PackedFloat32Array()
	field.resize(CN * CN)
	field.fill(0.0)
	return field


func _commit_danger(team: int, field: PackedFloat32Array) -> void :
	danger[team] = field
	_dirty[team] = true


func _remove_danger_job(team: int) -> void :
	var at: = _danger_job_order.find(team)
	if at < 0:
		return
	_danger_job_order.remove_at(at)
	if at < _danger_job_cursor:
		_danger_job_cursor -= 1
	if _danger_job_order.is_empty():
		_danger_job_cursor = 0
	else:
		_danger_job_cursor = clampi(_danger_job_cursor, 0, 
			_danger_job_order.size() - 1)


func _accumulate_danger_threat(field: PackedFloat32Array, tc: Vector2i) -> void :
	_ensure_danger_stencil()
	if _danger_seen.size() != CN * CN:
		_danger_seen.resize(CN * CN)
		_danger_seen.fill(0)
		_danger_sweep_id = 0



	if _danger_sweep_id == 2147483647:
		_danger_seen.fill(0)
		_danger_sweep_id = 1
	else:
		_danger_sweep_id += 1
	var has_def: = defilade.size() == CN * CN
	var centre_k: = tc.y * CN + tc.x
	_danger_seen[centre_k] = _danger_sweep_id
	if sight_block[centre_k] == 0:
		field[centre_k] += DEFILADE_KEEP\
		if has_def and defilade[centre_k] == 1 else 1.0



	for n in _danger_dx.size():
		var i: = tc.x + _danger_dx[n]
		var j: = tc.y + _danger_dy[n]
		if i < 0 or j < 0 or i >= CN or j >= CN:
			continue
		var k: = j * CN + i
		var pi: = tc.x + _danger_parent_dx[n]
		var pj: = tc.y + _danger_parent_dy[n]
		var pk: = pj * CN + pi
		if _danger_seen[pk] != _danger_sweep_id or sight_block[pk] == 1:
			continue
		_danger_seen[k] = _danger_sweep_id
		var w: = _danger_weight[n]
		if w < 0.0 or sight_block[k] == 1:
			continue


		field[k] += w * DEFILADE_KEEP\
		if has_def and defilade[k] == 1 else w


func _ensure_danger_stencil() -> void :
	if not _danger_dx.is_empty():
		return
	var span: = int(ceil(DANGER_RANGE / CCELL))
	for r in range(1, span + 1):
		for dj in range( - r, r + 1):
			var only_edge: = absi(dj) == r
			for di in range( - r, r + 1):
				if not only_edge and absi(di) != r:
					continue
				var adi: = absi(di)
				var adj: = absi(dj)
				var parent_di: = di
				var parent_dj: = dj
				if adi >= adj:
					parent_di -= signi(di)
					parent_dj = int(round(float(dj) * float(adi - 1)\
					/ float(adi)))
				else:
					parent_dj -= signi(dj)
					parent_di = int(round(float(di) * float(adj - 1)\
					/ float(adj)))
				var px: = float(di) * CCELL
				var pz: = float(dj) * CCELL
				var d: = sqrt(px * px + pz * pz)
				var w: = 1.0 - d / DANGER_RANGE
				_danger_dx.append(di)
				_danger_dy.append(dj)
				_danger_parent_dx.append(parent_di)
				_danger_parent_dy.append(parent_dj)
				_danger_weight.append(-1.0 if d > DANGER_RANGE else w * w)









func _unique_threat_cells(threats: Array, focus: Vector3) -> Array[Vector2i]:
	var seen: = {}
	var out: Array[Vector2i] = []
	var scored: Array = []
	for t in threats:
		var tp: Vector3 = t
		var tc: = world_to_coarse(tp)
		var key: = tc.y * CN + tc.x
		if seen.has(key):
			continue
		seen[key] = true
		scored.append([focus.distance_squared_to(Vector3(tp.x, 0.0, tp.z)), tc])
	if scored.size() > MAX_THREAT_CELLS:
		scored.sort_custom( func(a, b): return a[0] < b[0])
		scored.resize(MAX_THREAT_CELLS)
	for e in scored:
		out.append(e[1])
	return out





func stamp_fire(team: int, at: Vector3, weight: = 1.0) -> void :
	var f: PackedFloat32Array = fire.get(team, PackedFloat32Array())
	if f.size() != CN * CN:
		f.resize(CN * CN)
		f.fill(0.0)
	var c: = world_to_coarse(at)
	var live: PackedInt32Array = _fire_live.get(team, PackedInt32Array())
	var seen: PackedByteArray = _fire_seen.get(team, PackedByteArray())
	if seen.size() != CN * CN:
		seen.resize(CN * CN)
		seen.fill(0)
	for dj: int in [-1, 0, 1]:
		for di: int in [-1, 0, 1]:
			var i: int = c.x + di
			var j: int = c.y + dj
			if i < 0 or j < 0 or i >= CN or j >= CN:
				continue
			var w: = weight * (1.0 if di == 0 and dj == 0 else 0.45)
			var k: = j * CN + i
			f[k] = minf(FIRE_CAP, f[k] + w)

			if seen[k] == 0:
				seen[k] = 1
				live.append(k)
	fire[team] = f
	_fire_live[team] = live
	_fire_seen[team] = seen
	_dirty[team] = true


























var _fire_live: = {}
var _fire_seen: = {}


func decay_fire(delta: float) -> void :
	_fire_t -= delta
	if _fire_t > 0.0:
		return
	var step: = DECAY_INTERVAL - minf(_fire_t, 0.0)
	_fire_t = DECAY_INTERVAL
	var k: = maxf(0.0, 1.0 - FIRE_DECAY * step * 10.0)
	for team in fire:
		var f: PackedFloat32Array = fire[team]
		var live: PackedInt32Array = _fire_live.get(team, PackedInt32Array())
		var seen: PackedByteArray = _fire_seen.get(team, PackedByteArray())
		if seen.size() != f.size():
			seen.resize(f.size())
			seen.fill(0)
		var kept: = PackedInt32Array()
		var any: = false
		for i in live:
			var v: = f[i]
			if v > 0.001:
				f[i] = v * k
				kept.append(i)
				any = true
			else:



				f[i] = 0.0
				seen[i] = 0
		fire[team] = f
		_fire_live[team] = kept
		_fire_seen[team] = seen
		if any:
			_dirty[team] = true


func fire_at_point(team: int, p: Vector3) -> float:
	var f: PackedFloat32Array = fire.get(team, PackedFloat32Array())
	if f.size() != CN * CN:
		return 0.0
	var c: = world_to_coarse(p)
	return f[c.y * CN + c.x]







func route_risk(team: int, a: Vector3, b: Vector3) -> float:
	var d: = b - a
	d.y = 0.0
	var len: = d.length()
	var steps: = clampi(int(len / CCELL) + 1, 1, 40)
	var worst: = 0.0
	for s in range(steps + 1):
		var p: = a + d * (float(s) / float(steps))
		worst = maxf(worst, exposure_at(team, p) + fire_at_point(team, p))
	return worst











func apply_weights(team: int) -> void :
	_active_team = team
	if mass_pathing:




		_active_coarse = _coarse_grid_for(0)
		return
	if big:

		_active_coarse = null




		if not idle_weights:
			_push_weights_big(team)
		return
	_active = _grid_for(team)
	_active_coarse = null


	if idle_weights:
		return
	if _push_due(team):
		_push_rows(team, 0, CN)




func _push_due(team: int) -> bool:
	if not _dirty.get(team, true):
		return false
	var now: = float(SimClock.ms()) * 0.001
	if now < float(_next_push.get(team, -1.0)):
		return false
	_next_push[team] = now + WEIGHT_INTERVAL
	_dirty[team] = false
	return true




func _push_rows(team: int, j0: int, j1: int) -> void :
	var g: AStarGrid2D = _grid_for(team)
	var field: PackedFloat32Array = danger.get(team, PackedFloat32Array())
	var heat: PackedFloat32Array = fire.get(team, PackedFloat32Array())
	var have_field: = field.size() == CN * CN
	var have_heat: = heat.size() == CN * CN
	var have_hazard: = hazard.size() == CN * CN




	var prev: PackedFloat32Array = _applied.get(team, PackedFloat32Array())
	_applied.erase(team)
	var fresh: = prev.size() != CN * CN
	if fresh:
		prev.resize(CN * CN)
		prev.fill(-1.0)





	var skip: = idle_weights
	var hashes: PackedInt64Array = _row_hash.get(team, PackedInt64Array())
	if skip:
		_row_hash.erase(team)
		if hashes.size() != CN:
			hashes.resize(CN)
			hashes.fill(0)
	var hazard_on: = have_hazard and team != hazard_owner

	var span: = int(CCELL / CELL)
	for j in range(j0, j1):
		if skip:
			var k0: = j * CN
			var h: = hash([field.slice(k0, k0 + CN) if have_field else null, 
				heat.slice(k0, k0 + CN) if have_heat else null, 
				hazard.slice(k0, k0 + CN) if hazard_on else null])
			if not fresh and h == hashes[j]:
				continue
			hashes[j] = h
		for i in CN:
			var k: = j * CN + i
			var w: = 1.0
			if have_field:
				w += minf(field[k], 3.0) * DANGER_WEIGHT
			if have_heat:
				w += minf(heat[k], FIRE_CAP) * FIRE_WEIGHT
			if have_hazard and team != hazard_owner:
				w += hazard[k] * HAZARD_WEIGHT
			if absf(w - prev[k]) < WEIGHT_EPS:
				continue
			prev[k] = w
			g.fill_weight_scale_region(
				Rect2i(i * span, j * span, span, span), w)
			_set_hierarchy_field_weight(i, j, w)
	_applied[team] = prev
	if skip:
		_row_hash[team] = hashes














func idle_push_weights(budget_us: int) -> bool:
	if not idle_weights or mass_pathing:
		return false
	var t0: = Time.get_ticks_usec()
	if big:
		return _idle_push_big(t0 + budget_us)
	if grids.is_empty():
		return false
	var did: = false
	for team in grids.keys():
		var row: int = int(_push_row.get(team, -1))
		if row < 0:
			if not _push_due(team):
				continue
			row = 0
		while row < CN:
			var j1: = mini(row + PUSH_ROWS, CN)
			_push_rows(team, row, j1)
			row = j1
			did = true
			if Time.get_ticks_usec() - t0 >= budget_us:
				break
		if row >= CN:
			_push_row.erase(team)
		else:
			_push_row[team] = row
			return did
	return did




func stamp_hazard(p: Vector3, w: float, radius: = 1.2) -> void :
	if hazard.size() != CN * CN:
		return
	var r: = int(ceil(radius / CCELL))
	var c: = world_to_coarse(p)
	for j in range(c.y - r, c.y + r + 1):
		for i in range(c.x - r, c.x + r + 1):
			if i < 0 or j < 0 or i >= CN or j >= CN:
				continue
			var k: = j * CN + i
			hazard[k] = maxf(hazard[k], w)
			if big:

				if _hazard_seen.size() != CN * CN:
					_hazard_seen.resize(CN * CN)
					_hazard_seen.fill(0)
				if _hazard_seen[k] == 0:
					_hazard_seen[k] = 1
					_hazard_live.append(k)
	for t in _dirty:
		_dirty[t] = true


func clear_hazard(owner: int) -> void :
	if hazard.size() == CN * CN:
		hazard.fill(0.0)
	if big:


		_hazard_live = PackedInt32Array()
		if _hazard_seen.size() == CN * CN:
			_hazard_seen.fill(0)
	hazard_owner = owner
	for t in _dirty:
		_dirty[t] = true
	for t in grids:
		_dirty[t] = true


func clear_defilade() -> void :
	if defilade.size() == CN * CN:
		defilade.fill(0)








func stamp_defilade(p: Vector3) -> void :
	if defilade.size() != CN * CN:
		return
	var c: = world_to_coarse(p)
	defilade[c.y * CN + c.x] = 1






func stamp_defilade_cells(cells: PackedInt32Array) -> void :
	if defilade.size() != CN * CN:
		return
	for c in cells:
		defilade[c] = 1


func exposure_at(team: int, p: Vector3) -> float:
	var field: PackedFloat32Array = danger.get(team, PackedFloat32Array())
	if field.size() != CN * CN:
		return 0.0
	var c: = world_to_coarse(p)
	return field[c.y * CN + c.x]


func _coarse_clear(a: Vector2i, b: Vector2i) -> bool:

	var x0: = a.x
	var y0: = a.y
	var dx: = absi(b.x - x0)
	var dy: = - absi(b.y - y0)
	var sx: = 1 if x0 < b.x else -1
	var sy: = 1 if y0 < b.y else -1
	var err: = dx + dy
	var guard: = 0


	var steps: = maxi(128, dx - dy + 2) if big else 128
	while guard < steps:
		guard += 1
		if x0 == b.x and y0 == b.y:
			return true
		if sight_block[y0 * CN + x0] == 1 and not (x0 == a.x and y0 == a.y):
			return false
		var e2: = err * 2
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy
	return true






func _reset_big() -> void :
	_hier_node = PackedInt32Array()
	_hull_node = PackedInt32Array()
	_mb_n = (N + MB - 1) / MB if big else 0
	_mb_near = PackedByteArray()
	if big:
		_mb_near.resize(_mb_n * _mb_n)
		_mb_near.fill(0)
	_sb_n = 0
	_sb_solid = PackedByteArray()
	_sb_tight = PackedByteArray()
	_hull_merged = PackedByteArray()
	_hier_merged = PackedByteArray()
	_hier_bn = 0
	_nonunit.clear()
	_danger_touch.clear()
	_danger_spare.clear()
	_danger_spare_touch.clear()
	_hazard_live = PackedInt32Array()
	_hazard_seen = PackedByteArray()
	_wmark = PackedInt32Array()
	_wmark_id = 0
	path_window = 0
	path_long = 0
	path_partial = 0
	path_leg_fix = 0












func _mark(i0: int, j0: int, i1: int, j1: int) -> void :
	if i1 < i0 or j1 < j0 or _mb_near.is_empty():
		return
	var b0: = maxi(i0 / MB - 1, 0)
	var b1: = mini(i1 / MB + 1, _mb_n - 1)
	var c0: = maxi(j0 / MB - 1, 0)
	var c1: = mini(j1 / MB + 1, _mb_n - 1)
	for bj in range(c0, c1 + 1):
		var row: = bj * _mb_n
		for bi in range(b0, b1 + 1):
			_mb_near[row + bi] = 1






func _init_solid_big() -> void :
	var col: = PackedByteArray()
	col.resize(N)
	for i in N:
		col[i] = 1 if absf(fine_to_world(i, 0).x) > _bounds else 0
	var ones: = PackedByteArray()
	ones.resize(N)
	ones.fill(1)
	solid.resize(0)
	for j in N:
		var out: = absf(fine_to_world(0, j).z) > _bounds
		solid.append_array(ones if out else col)
		if out:
			_mark(0, j, N - 1, j)
	for i in N:
		if col[i] == 1:
			_mark(i, 0, i, N - 1)



func _near_runs() -> Array:
	var out: Array = []
	for bj in _mb_n:
		var r: = PackedInt32Array()
		var bi: = 0
		var row: = bj * _mb_n
		while bi < _mb_n:
			if _mb_near[row + bi] == 0:
				bi += 1
				continue
			var s: = bi
			while bi < _mb_n and _mb_near[row + bi] == 1:
				bi += 1
			r.append(s * MB)
			r.append(mini(bi * MB, N))
		out.append(r)
	return out




















func _build_vehicle_grid_big() -> void :
	var t0: = Time.get_ticks_usec()
	var n2: = N * N
	clearance.resize(n2)
	clearance.fill(CAP)
	veh_solid.resize(n2)
	veh_solid.fill(0)
	_veh_grid = null
	_sb_n = (N + SB - 1) / SB
	_sb_solid.resize(_sb_n * _sb_n)
	_sb_solid.fill(0)
	_sb_tight.resize(_sb_n * _sb_n)
	_sb_tight.fill(0)
	var runs: = _near_runs()
	var far: = float(N) * CELL * 2.0
	var diag: = CELL * sqrt(2.0)
	var sbn: = _sb_n
	var last: = N - 1


	var io: = inf_only.size() == N * N
	for by in _mb_n:
		var r: PackedInt32Array = runs[by]
		if r.is_empty():
			continue
		var ja: = by * MB
		for j in range(ja, mini(ja + MB, N)):
			var row: = j * N
			var srow: = (j / SB) * sbn
			for q in range(0, r.size(), 2):
				for i in range(r[q], r[q + 1]):
					var k: = row + i
					if solid[k] == 1:
						_sb_solid[srow + i / SB] = 1
						if not (io and inf_only[k] == 1):
							clearance[k] = 0.0
							continue
					var d: = far
					if i > 0:
						d = minf(d, clearance[k - 1] + CELL)
					if j > 0:
						d = minf(d, clearance[k - N] + CELL)
						if i > 0:
							d = minf(d, clearance[k - N - 1] + diag)
						if i < last:
							d = minf(d, clearance[k - N + 1] + diag)
					clearance[k] = d
	for by in range(_mb_n - 1, -1, -1):
		var r: PackedInt32Array = runs[by]
		if r.is_empty():
			continue
		var ja: = by * MB
		for j in range(mini(ja + MB, N) - 1, ja - 1, -1):
			var row: = j * N
			var srow: = (j / SB) * sbn
			for q in range(r.size() - 2, -1, -2):
				for i in range(r[q + 1] - 1, r[q] - 1, -1):
					var k: = row + i
					var d: = clearance[k]
					if d == 0.0:
						veh_solid[k] = 1
						_sb_tight[srow + i / SB] = 1
						continue
					if i < last:
						d = minf(d, clearance[k + 1] + CELL)
					if j < last:
						d = minf(d, clearance[k + N] + CELL)
						if i > 0:
							d = minf(d, clearance[k + N - 1] + diag)
						if i < last:
							d = minf(d, clearance[k + N + 1] + diag)
					if d > CAP:
						d = CAP
					clearance[k] = d
					if d < VEHICLE_ROOM:
						_sb_tight[srow + i / SB] = 1
						if d < VEHICLE_RADIUS:
							veh_solid[k] = 1


	if veh_only.size() == n2:
		for k in n2:
			if veh_only[k] == 1:
				veh_solid[k] = 1
				_sb_tight[(k / N / SB) * sbn + (k % N) / SB] = 1
	drivable = float(n2 - veh_solid.count(1)) / float(maxi(n2, 1))
	build_ms["clearance"] = float(Time.get_ticks_usec() - t0) * 0.001
	_build_hull_hierarchy()
	build_ms["hull_hier"] = hull_build_ms


func _union(parent: PackedInt32Array, a: int, b: int) -> void :
	var ra: = _coarse_union_root(parent, a)
	var rb: = _coarse_union_root(parent, b)
	if ra != rb:
		parent[rb] = ra




func _hull_pid(id: int) -> int:
	return id if _hull_node.is_empty() else _hull_node[id]



var _hull_merged: = PackedByteArray()
















func _build_hull_hierarchy_big(t0: int) -> void :
	VN = int(ceil(float(N) / float(VCELL_K)))
	var n2: = VN * VN
	var bpv: = SB / VCELL_K
	var bn: = _sb_n
	_hull_rep.resize(n2 * 2)
	_hull_rep.fill(INF)
	_hull_room.resize(n2)
	_hull_room.fill(0.0)
	_hull_node.resize(n2)
	_hull_node.fill(-1)
	_hull_merged.resize(bn * bn)
	_hull_merged.fill(0)
	for bj in bn:
		for bi in bn:
			if _sb_tight[bj * bn + bi] == 0 and (bi + 1) * SB <= N and (bj + 1) * SB <= N:
				_hull_merged[bj * bn + bi] = 1
	var parent: = PackedInt32Array()
	parent.resize(n2)
	parent.fill(-1)
	var g: = AStar2D.new()
	for bj in bn:
		for bi in bn:
			var ci0: = bi * bpv
			var cj0: = bj * bpv
			if ci0 >= VN or cj0 >= VN:
				continue
			if _hull_merged[bj * bn + bi] == 1:
				var nid: = cj0 * VN + ci0

				var w: = _hull_block_spot(bi, bj)
				g.add_point(nid, Vector2(w.x, w.z), hull_road_k(w.x, w.z))
				parent[nid] = nid
				for cj in range(cj0, cj0 + bpv):
					for ci in range(ci0, ci0 + bpv):
						var id: = cj * VN + ci
						_hull_rep[id * 2] = w.x
						_hull_rep[id * 2 + 1] = w.z
						_hull_room[id] = CAP
						_hull_node[id] = nid
				continue
			for cj in range(cj0, mini(cj0 + bpv, VN)):
				for ci in range(ci0, mini(ci0 + bpv, VN)):
					_hull_place(g, ci, cj)
					var id: = cj * VN + ci
					if _hull_rep[id * 2] < INF:
						_hull_node[id] = id
						parent[id] = id
	var t_links: = Time.get_ticks_usec()
	build_ms["hull_points"] = float(t_links - t0) * 0.001
	for bj in bn:
		for bi in bn:
			var ci0: = bi * bpv
			var cj0: = bj * bpv
			if ci0 >= VN or cj0 >= VN:
				continue
			if _hull_merged[bj * bn + bi] == 1:
				var a: = cj0 * VN + ci0
				for d: Vector2i in HULL_LINKS:
					var nbi: = bi + d.x
					var nbj: = bj + d.y
					if nbi < 0 or nbj < 0 or nbi >= bn or nbj >= bn\
					or _hull_merged[nbj * bn + nbi] == 0:
						continue
					var b: = (nbj * bpv) * VN + nbi * bpv
					if d.x != 0 and d.y != 0 and (_hull_merged[bj * bn + nbi] == 0\
					or _hull_merged[nbj * bn + bi] == 0)\
					and not _hull_line_clear(_hull_rep[a * 2], _hull_rep[a * 2 + 1], 
							_hull_rep[b * 2], _hull_rep[b * 2 + 1]):
						continue
					g.connect_points(a, b, true)
					_union(parent, a, b)
				continue
			for cj in range(cj0, mini(cj0 + bpv, VN)):
				for ci in range(ci0, mini(ci0 + bpv, VN)):
					var id: = cj * VN + ci
					if _hull_rep[id * 2] >= INF:
						continue
					var ax: = _hull_rep[id * 2]
					var az: = _hull_rep[id * 2 + 1]
					var room_a: = _hull_room[id]


					var m0: = -1
					var m1: = -1
					var m2: = -1
					for n in 8:
						var dx: int = RING_DX[n]
						var dy: int = RING_DY[n]
						var ni: = ci + dx
						var nj: = cj + dy
						if ni < 0 or nj < 0 or ni >= VN or nj >= VN:
							continue
						var nid: = nj * VN + ni
						var bx: = _hull_rep[nid * 2]
						if bx >= INF:
							continue
						var target: = nid
						if _hull_merged[(nj / bpv) * bn + ni / bpv] == 1:
							target = _hull_node[nid]
							if target == m0 or target == m1 or target == m2:
								continue
							if m0 < 0:
								m0 = target
							elif m1 < 0:
								m1 = target
							else:
								m2 = target
						elif not (dy > 0 or (dy == 0 and dx > 0)):
							continue

						var bz: = _hull_rep[nid * 2 + 1]
						var d: = sqrt((bx - ax) * (bx - ax) + (bz - az) * (bz - az))
						var need: = VEHICLE_RADIUS * 1.08 + d * 0.55 + CELL
						if not (room_a >= need and _hull_room[nid] >= need)\
						and not _hull_line_clear(ax, az, bx, bz):
							continue
						g.connect_points(id, target, true)
						var ra: = id
						while parent[ra] != ra:
							parent[ra] = parent[parent[ra]]
							ra = parent[ra]
						var rb: = target
						while parent[rb] != rb:
							parent[rb] = parent[parent[rb]]
							rb = parent[rb]
						if ra != rb:
							parent[rb] = ra
	var t_labels: = Time.get_ticks_usec()
	build_ms["hull_links"] = float(t_labels - t_links) * 0.001
	_hull_comp.resize(n2)
	_hull_comp.fill(-1)
	var lab: = PackedInt32Array()
	lab.resize(n2)
	lab.fill(-1)
	var nlab: = PackedInt32Array()
	nlab.resize(n2)
	nlab.fill(-1)
	_hull_next_label = 0
	for id in n2:
		var node: = _hull_node[id]
		if node < 0:
			continue
		var l: = nlab[node]
		if l < 0:
			var r: = node
			while parent[r] != r:
				parent[r] = parent[parent[r]]
				r = parent[r]
			l = lab[r]
			if l < 0:
				l = _hull_next_label
				lab[r] = l
				_hull_next_label += 1
			nlab[node] = l
		_hull_comp[id] = l
	_hull_graph = g
	build_ms["hull_labels"] = float(Time.get_ticks_usec() - t_labels) * 0.001
	hull_build_ms = float(Time.get_ticks_usec() - t0) * 0.001







func _split_hull_block(bi: int, bj: int) -> void :
	var bn: = _sb_n
	if _hull_merged.is_empty() or bi < 0 or bj < 0 or bi >= bn or bj >= bn\
	or _hull_merged[bj * bn + bi] == 0:
		return
	_hull_merged[bj * bn + bi] = 0
	var bpv: = SB / VCELL_K
	var rep: = (bj * bpv) * VN + bi * bpv
	if _hull_graph.has_point(rep):
		_hull_graph.remove_point(rep)
	for cj in range(bj * bpv, bj * bpv + bpv):
		for ci in range(bi * bpv, bi * bpv + bpv):
			var id: = cj * VN + ci
			_hull_rep[id * 2] = INF
			_hull_node[id] = -1




func _hier_pid(id: int) -> int:
	return id if _hier_node.is_empty() else _hier_node[id]




var _hier_merged: = PackedByteArray()
var _hier_bn: = 0


func _hier_block_merged(bi: int, bj: int) -> bool:
	return bi >= 0 and bj >= 0 and bi < _hier_bn and bj < _hier_bn\
	and _hier_merged[bj * _hier_bn + bi] == 1






































func _ensure_coarse_topology_big() -> void :
	var ts: = Time.get_ticks_usec()
	var n2: = HN * HN
	var bpv: = SB / 4
	var bn: = _sb_n
	_hier_bn = (HN + bpv - 1) / bpv
	var hbn: = _hier_bn
	_coarse_walkable.resize(n2)
	_coarse_walkable.fill(0)
	_coarse_rep.resize(n2 * 2)
	_coarse_rep.fill(INF)
	_coarse_links.clear()
	_hier_node.resize(n2)
	_hier_node.fill(-1)
	_hier_merged.resize(hbn * hbn)
	_hier_merged.fill(0)
	for bj in hbn:
		for bi in hbn:
			if bi < bn and bj < bn and _sb_solid[bj * bn + bi] == 0\
			and (bi + 1) * SB <= N and (bj + 1) * SB <= N\
			and (bi + 1) * bpv <= HN and (bj + 1) * bpv <= HN:
				_hier_merged[bj * hbn + bi] = 1
	var parent: = PackedInt32Array()
	parent.resize(n2)
	parent.fill(-1)
	for bj in hbn:
		for bi in hbn:
			var i0: = bi * bpv
			var j0: = bj * bpv
			if _hier_merged[bj * hbn + bi] == 1:
				var nid: = j0 * HN + i0
				var w: = fine_to_world(bi * SB + SB / 2, bj * SB + SB / 2)
				parent[nid] = nid
				for j in range(j0, j0 + bpv):
					for i in range(i0, i0 + bpv):
						var id: = j * HN + i
						_coarse_walkable[id] = 1
						_coarse_rep[id * 2] = w.x
						_coarse_rep[id * 2 + 1] = w.z
						_hier_node[id] = nid
				continue
			for j in range(j0, mini(j0 + bpv, HN)):
				for i in range(i0, mini(i0 + bpv, HN)):
					var rep: = _hier_rep_for(i, j)
					if rep == Vector3.INF:
						continue
					var id: = j * HN + i
					_coarse_walkable[id] = 1
					_coarse_rep[id * 2] = rep.x
					_coarse_rep[id * 2 + 1] = rep.z
					_hier_node[id] = id
					parent[id] = id
	var tl: = Time.get_ticks_usec()
	build_ms["inf_points"] = float(tl - ts) * 0.001
	for bj in hbn:
		for bi in hbn:
			var i0: = bi * bpv
			var j0: = bj * bpv
			if _hier_merged[bj * hbn + bi] == 1:
				var a: = j0 * HN + i0
				for d: Vector2i in HULL_LINKS:
					if not _hier_block_merged(bi + d.x, bj + d.y):
						continue
					if d.x != 0 and d.y != 0 and ( not _hier_block_merged(bi + d.x, bj)\
					or not _hier_block_merged(bi, bj + d.y)):
						continue
					var b: = ((bj + d.y) * bpv) * HN + (bi + d.x) * bpv
					_coarse_links.append(a)
					_coarse_links.append(b)
					_union(parent, a, b)
				continue
			for j in range(j0, mini(j0 + bpv, HN)):
				for i in range(i0, mini(i0 + bpv, HN)):
					var aid: = j * HN + i
					if _coarse_walkable[aid] == 0:
						continue
					var ax: = _coarse_rep[aid * 2]
					var az: = _coarse_rep[aid * 2 + 1]
					var room_a: = clearance[clampi(int((az - ORIGIN) / CELL), 0, N - 1) * N\
					+ clampi(int((ax - ORIGIN) / CELL), 0, N - 1)]



					var t0: = -1
					var t1: = -1
					var t2: = -1
					for n in 8:
						var dx: int = RING_DX[n]
						var dy: int = RING_DY[n]
						var ni: = i + dx
						var nj: = j + dy
						if ni < 0 or nj < 0 or ni >= HN or nj >= HN:
							continue
						var bid: = nj * HN + ni
						if _coarse_walkable[bid] == 0:
							continue
						if dx != 0 and dy != 0 and (_coarse_walkable[j * HN + ni] == 0\
						or _coarse_walkable[nj * HN + i] == 0):
							continue
						var target: = bid
						if _hier_merged[(nj / bpv) * hbn + ni / bpv] == 1:
							target = _hier_node[bid]
							if target == t0 or target == t1 or target == t2:
								continue
							if t0 < 0:
								t0 = target
							elif t1 < 0:
								t1 = target
							else:
								t2 = target
						elif not (dy > 0 or (dy == 0 and dx > 0)):
							continue

						var bx: = _coarse_rep[bid * 2]
						var bz: = _coarse_rep[bid * 2 + 1]
						var need: = sqrt((bx - ax) * (bx - ax) + (bz - az) * (bz - az))\
						* 0.55 + 0.77
						if not (room_a > need and clearance[clampi(int((bz - ORIGIN) / CELL), 
								0, N - 1) * N + clampi(int((bx - ORIGIN) / CELL), 0, N - 1)] > need)\
								and not walk_clear(Vector3(ax, 0.0, az), Vector3(bx, 0.0, bz)):
							continue
						_coarse_links.append(aid)
						_coarse_links.append(target)

						var ra: = aid
						while parent[ra] != ra:
							parent[ra] = parent[parent[ra]]
							ra = parent[ra]
						var rb: = target
						while parent[rb] != rb:
							parent[rb] = parent[parent[rb]]
							rb = parent[rb]
						if ra != rb:
							parent[rb] = ra
	var tc: = Time.get_ticks_usec()
	build_ms["inf_links"] = float(tc - tl) * 0.001
	_comp_alias.clear()
	_coarse_components.resize(n2)
	_coarse_components.fill(-1)

	var lab: = PackedInt32Array()
	lab.resize(n2)
	lab.fill(-1)
	var nlab: = PackedInt32Array()
	nlab.resize(n2)
	nlab.fill(-1)
	var next_label: = 0
	for id in n2:
		var node: = _hier_node[id]
		if node < 0:
			continue
		var l: = nlab[node]
		if l < 0:
			var r: = node
			while parent[r] != r:
				parent[r] = parent[parent[r]]
				r = parent[r]
			l = lab[r]
			if l < 0:
				l = next_label
				lab[r] = l
				next_label += 1
			nlab[node] = l
		_coarse_components[id] = l
	build_ms["inf_labels"] = float(Time.get_ticks_usec() - tc) * 0.001








func _split_hier_blocks(i0: int, j0: int, i1: int, j1: int) -> bool:
	if _hier_merged.is_empty():
		return false
	var bpv: = SB / 4
	var any: = false
	for bj in range(maxi(j0 / bpv, 0), mini(j1 / bpv, _hier_bn - 1) + 1):
		for bi in range(maxi(i0 / bpv, 0), mini(i1 / bpv, _hier_bn - 1) + 1):
			if _hier_merged[bj * _hier_bn + bi] == 0:
				continue
			_hier_merged[bj * _hier_bn + bi] = 0
			any = true
			var rep: = (bj * bpv) * HN + bi * bpv
			for g: AStar2D in _coarse_grids.values():
				if g.has_point(rep):
					g.remove_point(rep)
			for j in range(bj * bpv, bj * bpv + bpv):
				for i in range(bi * bpv, bi * bpv + bpv):
					var id: = j * HN + i
					_coarse_walkable[id] = 0
					_coarse_rep[id * 2] = INF
					_hier_node[id] = -1
	if any:
		_coarse_cache.clear()
		_fine_cache.clear()
	return any






var _nonunit: = {}





var _danger_touch: = {}
var _danger_spare: = {}
var _danger_spare_touch: = {}

var _hazard_live: = PackedInt32Array()
var _hazard_seen: = PackedByteArray()

var _wmark: = PackedInt32Array()
var _wmark_id: = 0




func _danger_buffer(team: int) -> PackedFloat32Array:
	var f: PackedFloat32Array = _danger_spare.get(team, PackedFloat32Array())
	var t: PackedInt32Array = _danger_spare_touch.get(team, PackedInt32Array())
	if f.size() != CN * CN:
		f = PackedFloat32Array()
		f.resize(CN * CN)
		f.fill(0.0)
	else:
		for k in t:
			f[k] = 0.0
	_danger_spare[team] = f
	_danger_spare_touch[team] = PackedInt32Array()
	return f






func _accumulate_danger_threat_big(field: PackedFloat32Array, 
		touch: PackedInt32Array, tc: Vector2i) -> void :
	_ensure_danger_stencil()
	if _danger_seen.size() != CN * CN:
		_danger_seen.resize(CN * CN)
		_danger_seen.fill(0)
		_danger_sweep_id = 0
	if _danger_sweep_id == 2147483647:
		_danger_seen.fill(0)
		_danger_sweep_id = 1
	else:
		_danger_sweep_id += 1
	var has_def: = defilade.size() == CN * CN
	var centre_k: = tc.y * CN + tc.x
	_danger_seen[centre_k] = _danger_sweep_id
	if sight_block[centre_k] == 0:
		if field[centre_k] == 0.0:
			touch.append(centre_k)
		field[centre_k] += DEFILADE_KEEP\
		if has_def and defilade[centre_k] == 1 else 1.0
	for n in _danger_dx.size():
		var i: = tc.x + _danger_dx[n]
		var j: = tc.y + _danger_dy[n]
		if i < 0 or j < 0 or i >= CN or j >= CN:
			continue
		var k: = j * CN + i
		var pi: = tc.x + _danger_parent_dx[n]
		var pj: = tc.y + _danger_parent_dy[n]
		var pk: = pj * CN + pi
		if _danger_seen[pk] != _danger_sweep_id or sight_block[pk] == 1:
			continue
		_danger_seen[k] = _danger_sweep_id
		var w: = _danger_weight[n]
		if w < 0.0 or sight_block[k] == 1:
			continue
		if w > 0.0 and field[k] == 0.0:
			touch.append(k)
		field[k] += w * DEFILADE_KEEP\
		if has_def and defilade[k] == 1 else w



func _commit_danger_big(team: int, field: PackedFloat32Array, 
		touch: PackedInt32Array) -> void :
	var old: PackedFloat32Array = danger.get(team, PackedFloat32Array())
	var old_touch: PackedInt32Array = _danger_touch.get(team, PackedInt32Array())
	danger[team] = field
	_danger_touch[team] = touch
	if old.size() == CN * CN and not is_same(old, field):
		_danger_spare[team] = old
		_danger_spare_touch[team] = old_touch
	else:
		_danger_spare.erase(team)
		_danger_spare_touch.erase(team)
	_dirty[team] = true












func _push_weights_big(team: int) -> void :
	if not _dirty.get(team, true):
		return
	var now: = float(SimClock.ms()) * 0.001
	if now < float(_next_push.get(team, -1.0)):
		return
	_next_push[team] = now + WEIGHT_INTERVAL
	_dirty[team] = false
	var n2: = CN * CN
	var field: PackedFloat32Array = danger.get(team, PackedFloat32Array())
	var heat: PackedFloat32Array = fire.get(team, PackedFloat32Array())
	var have_field: = field.size() == n2
	var have_heat: = heat.size() == n2
	var have_hazard: = hazard.size() == n2 and team != hazard_owner
	var prev: PackedFloat32Array = _applied.get(team, PackedFloat32Array())
	if prev.size() != n2:
		prev = PackedFloat32Array()
		prev.resize(n2)
		prev.fill(1.0)
	if _wmark.size() != n2:
		_wmark.resize(n2)
		_wmark.fill(0)
		_wmark_id = 0
	if _wmark_id >= 2147483646:
		_wmark.fill(0)
		_wmark_id = 0
	_wmark_id += 1
	var stamp: = _wmark_id
	var empty: = PackedInt32Array()
	var keep: = PackedInt32Array()
	for src: PackedInt32Array in [_danger_touch.get(team, empty), 
			_fire_live.get(team, empty), _hazard_live if have_hazard else empty, 
			_nonunit.get(team, empty)]:
		for k in src:
			if _wmark[k] == stamp:
				continue
			_wmark[k] = stamp
			var w: = 1.0
			if have_field:
				w += minf(field[k], 3.0) * DANGER_WEIGHT
			if have_heat:
				w += minf(heat[k], FIRE_CAP) * FIRE_WEIGHT
			if have_hazard:
				w += hazard[k] * HAZARD_WEIGHT
			if absf(w - prev[k]) >= WEIGHT_EPS:
				prev[k] = w
			if prev[k] != 1.0:
				keep.append(k)
	keep.sort()
	_applied[team] = prev
	_nonunit[team] = keep









var _big_pass: = {}
var _big_pass_team: = -1


func _idle_push_big(deadline_us: int) -> bool:
	if _big_pass_team < 0:
		for team in _dirty.keys():
			if _push_due(team):
				_big_pass_team = team
				_big_pass = _big_pass_start(team)
				break
		if _big_pass_team < 0:
			return false
	if _big_pass_step(_big_pass_team, deadline_us):
		_big_pass_team = -1
		_big_pass = {}
	return true


func _big_pass_start(team: int) -> Dictionary:
	var n2: = CN * CN
	var prev: PackedFloat32Array = _applied.get(team, PackedFloat32Array())
	if prev.size() != n2:
		prev = PackedFloat32Array()
		prev.resize(n2)
		prev.fill(1.0)
	else:


		prev = prev.duplicate()
	if _wmark.size() != n2:
		_wmark.resize(n2)
		_wmark.fill(0)
		_wmark_id = 0
	if _wmark_id >= 2147483646:
		_wmark.fill(0)
		_wmark_id = 0
	_wmark_id += 1
	var have_hazard: = hazard.size() == n2 and team != hazard_owner
	var empty: = PackedInt32Array()
	return {
		"stamp": _wmark_id, 
		"srcs": [_danger_touch.get(team, empty), _fire_live.get(team, empty), 
			_hazard_live if have_hazard else empty, _nonunit.get(team, empty)], 
		"i": 0, "j": 0, 
		"prev": prev, "keep": PackedInt32Array(), 
		"field": danger.get(team, PackedFloat32Array()), 
		"heat": fire.get(team, PackedFloat32Array()), 
		"have_hazard": have_hazard, 
	}



func _big_pass_step(team: int, deadline_us: int) -> bool:
	var p: = _big_pass
	var n2: = CN * CN
	var field: PackedFloat32Array = p.field
	var heat: PackedFloat32Array = p.heat
	var have_field: = field.size() == n2
	var have_heat: = heat.size() == n2
	var have_hazard: bool = p.have_hazard
	var stamp: int = p.stamp
	var srcs: Array = p.srcs



	var prev: PackedFloat32Array = p.prev
	var keep: PackedInt32Array = p.keep
	p.erase("prev")
	p.erase("keep")
	var i: int = p.i
	var j: int = p.j
	var n: = 0
	var done: = false
	while true:
		if i >= srcs.size():
			done = true
			break
		var src: PackedInt32Array = srcs[i]
		if j >= src.size():
			i += 1
			j = 0
			continue
		var k: int = src[j]
		j += 1
		if _wmark[k] != stamp:
			_wmark[k] = stamp
			var w: = 1.0
			if have_field:
				w += minf(field[k], 3.0) * DANGER_WEIGHT
			if have_heat:
				w += minf(heat[k], FIRE_CAP) * FIRE_WEIGHT
			if have_hazard:
				w += hazard[k] * HAZARD_WEIGHT
			if absf(w - prev[k]) >= WEIGHT_EPS:
				prev[k] = w
			if prev[k] != 1.0:
				keep.append(k)
		n += 1
		if (n & 63) == 0 and Time.get_ticks_usec() >= deadline_us:
			break
	if done:
		keep.sort()
		_applied[team] = prev
		_nonunit[team] = keep
		return true
	p.prev = prev
	p.keep = keep
	p.i = i
	p.j = j
	return false









var _win: AStarGrid2D = null
var _win_veh: AStarGrid2D = null

var _win_partial: = false





var win_us: = PackedInt32Array([0, 0, 0, 0])


func _window_grid(veh: bool) -> AStarGrid2D:
	var g: AStarGrid2D = _win_veh if veh else _win
	if g == null:
		g = AStarGrid2D.new()
		g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		if veh:
			_win_veh = g
		else:
			_win = g
	g.cell_size = Vector2(CELL, CELL)
	g.offset = Vector2(ORIGIN + CELL * 0.5, ORIGIN + CELL * 0.5)
	return g




func _window_rect(a: Vector2i, b: Vector2i, half: int) -> Rect2i:
	var cx: int = (a.x + b.x) / 2
	var cy: int = (a.y + b.y) / 2
	var x0: = maxi(cx - half + 1, 0)
	var y0: = maxi(cy - half + 1, 0)
	var x1: = mini(cx + half - 1, N - 1)
	var y1: = mini(cy + half - 1, N - 1)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)





func _load_window(g: AStarGrid2D, rect: Rect2i, blocked: PackedByteArray) -> void :
	var t0: = Time.get_ticks_usec()
	g.region = rect
	if g.is_dirty():
		g.update()
	else:




		g.fill_solid_region(rect, false)
		g.fill_weight_scale_region(rect, 1.0)
	var t1: = Time.get_ticks_usec()
	win_us[0] = t1 - t0
	var x0: = rect.position.x
	var w: = rect.size.x
	for y in range(rect.position.y, rect.end.y):
		var row: = blocked.slice(y * N + x0, y * N + x0 + w)
		var x: = row.find(1)
		while x >= 0:
			var e: = row.find(0, x)
			if e < 0:
				e = w
			g.fill_solid_region(Rect2i(x0 + x, y, e - x, 1), true)
			if e >= w:
				break
			x = row.find(1, e)
	win_us[1] = Time.get_ticks_usec() - t1







func _weight_window(g: AStarGrid2D, rect: Rect2i, team: int) -> void :
	var t0: = Time.get_ticks_usec()
	_weight_window_inner(g, rect, team)
	win_us[2] = Time.get_ticks_usec() - t0


func _weight_window_inner(g: AStarGrid2D, rect: Rect2i, team: int) -> void :
	var prev: PackedFloat32Array = _applied.get(team, PackedFloat32Array())
	if prev.size() != CN * CN:
		return
	var span: = int(CCELL / CELL)
	var c0: = rect.position.x / span
	var c1: = (rect.end.x - 1) / span
	var d0: = rect.position.y / span
	var d1: = (rect.end.y - 1) / span
	if _nonunit.has(team):


		var list: PackedInt32Array = _nonunit[team]
		for cj in range(d0, d1 + 1):
			var lo: = list.bsearch(cj * CN + c0, true)
			var hi: = list.bsearch(cj * CN + c1, false)
			for q in range(lo, hi):
				var k: = list[q]
				g.fill_weight_scale_region(Rect2i((k - cj * CN) * span, cj * span, 
					span, span), prev[k])
		return
	for cj in range(d0, d1 + 1):
		for ci in range(c0, c1 + 1):
			var w: = prev[cj * CN + ci]
			if w != 1.0:
				g.fill_weight_scale_region(Rect2i(ci * span, cj * span, span, span), w)





func _room_window(g: AStarGrid2D, rect: Rect2i) -> void :
	for bj in range(rect.position.y / MB, (rect.end.y - 1) / MB + 1):
		for bi in range(rect.position.x / MB, (rect.end.x - 1) / MB + 1):
			if _mb_near[bj * _mb_n + bi] == 0:
				continue
			for j in range(maxi(bj * MB, rect.position.y), mini(bj * MB + MB, rect.end.y)):
				var row: = j * N
				for i in range(maxi(bi * MB, rect.position.x), mini(bi * MB + MB, rect.end.x)):
					var k: = row + i
					if veh_solid[k] == 1:
						continue
					var room: = clampf((VEHICLE_ROOM - clearance[k]) / VEHICLE_ROOM, 0.0, 1.0)
					if room > 0.01:
						g.set_point_weight_scale(Vector2i(i, j), 
							1.0 + VEHICLE_ROOM_WEIGHT * room * room)






func window_raw_path(a: Vector2i, b: Vector2i, team: int, half: int) -> PackedVector2Array:
	var g: = _window_grid(false)
	var rect: = _window_rect(a, b, half)
	_load_window(g, rect, solid)
	if team >= 0:
		_weight_window(g, rect, team)
	return g.get_point_path(a, b, true)






func _big_half(a: Vector2i, b: Vector2i, wide: = false) -> int:
	var span: int = maxi(absi(a.x - b.x), absi(a.y - b.y))
	var half: int = clampi(span * BOUND_SPAN + BOUND_MARGIN, 
		BOUND_MIN_WIDE if wide else BOUND_MIN, 
		BOUND_MAX_WIDE if wide else BOUND_MAX)
	return half if span / 2 + BOUND_MARGIN <= half else -1












func _window_fine(a: Vector2i, b: Vector2i) -> PackedVector2Array:
	_win_partial = false
	win_us.fill(0)
	var team: = -1 if mass_pathing else _active_team
	var half: = _big_half(a, b)
	var g: = _window_grid(false)
	if half >= 0:
		path_window += 1
		var rect: = _window_rect(a, b, half)
		_load_window(g, rect, solid)
		if team >= 0:
			_weight_window(g, rect, team)
		var ts: = Time.get_ticks_usec()
		var found: = g.get_point_path(a, b, true)
		win_us[3] = Time.get_ticks_usec() - ts
		return found
	path_partial += 1
	_win_partial = true
	var t: = _toward(a, b)
	var th: = _big_half(a, t)
	if th < 0 or t == a:
		return PackedVector2Array()
	var rect: = _window_rect(a, t, th)
	_load_window(g, rect, solid)
	if team >= 0:
		_weight_window(g, rect, team)
	var tsp: = Time.get_ticks_usec()
	var flat: = g.get_point_path(a, t, true)
	win_us[3] = Time.get_ticks_usec() - tsp
	if flat.is_empty():
		return flat
	var goal: = fine_to_world(b.x, b.y)
	var from_w: = fine_to_world(a.x, a.y)
	var end: = Vector3(flat[flat.size() - 1].x, 0.0, flat[flat.size() - 1].y)
	if end.distance_to(goal) > from_w.distance_to(goal) - 2.0:
		return PackedVector2Array()
	return flat





func _toward(a: Vector2i, b: Vector2i) -> Vector2i:
	var reach: = (BOUND_MAX - BOUND_MARGIN) * 2 - 2
	var span: int = maxi(absi(a.x - b.x), absi(a.y - b.y))
	var best: = Vector2i(-1, -1)
	if _coarse_walkable.size() == HN * HN:
		var ha: = _nearest_free_coarse(fine_to_world(a.x, a.y))
		var hb: = _nearest_free_coarse(fine_to_world(b.x, b.y))
		if ha.x >= 0 and hb.x >= 0:
			var ia: = _coarse_id(ha)
			var ib: = _coarse_id(hb)
			var pa: = _hier_pid(ia)
			var pb: = _hier_pid(ib)
			if pa != pb and _comp_of(ia) >= 0 and _comp_of(ia) == _comp_of(ib):
				var raw: = _coarse_grid_for(0).get_point_path(pa, pb, false)
				for v in raw:
					var c: = world_to_fine(Vector3(v.x, 0.0, v.y))
					if maxi(absi(c.x - a.x), absi(c.y - a.y)) > reach:
						break
					best = c
	if best.x < 0 or best == a:
		var f: = float(mini(reach, span)) / float(maxi(span, 1))
		best = Vector2i(a.x + int(round(float(b.x - a.x) * f)), 
			a.y + int(round(float(b.y - a.y) * f)))
	return nearest_free(fine_to_world(best.x, best.y))





func _window_hull(a: Vector2i, b: Vector2i, wide: = true) -> PackedVector2Array:
	var half: = _big_half(a, b, wide)
	if half < 0:
		return PackedVector2Array()
	var g: = _window_grid(true)
	var rect: = _window_rect(a, b, half)
	_load_window(g, rect, veh_solid)
	_room_window(g, rect)
	return g.get_point_path(a, b, true)





func _find_big(from: Vector3, to: Vector3) -> PackedVector3Array:
	if _big_half(nearest_free(from), nearest_free(to)) >= 0:
		return _find_fine_path(from, to)
	path_long += 1
	var quick: = _find_coarse_path(from, to)
	if not quick.is_empty():
		path_coarse += 1
		return quick
	path_coarse_rejects += 1
	return _find_fine_path(from, to)









func _leg_fix(from: Vector3, pts: Array[Vector3], idx: int) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if mass_pathing:
		if fine_budget <= 0 or (fine_spent_us > 0 and fine_spent_us >= FINE_BUDGET_US):
			return out
		fine_budget -= 1
	var t0: = Time.get_ticks_usec()
	var a: = nearest_free(from)
	for k in range(idx, mini(idx + 3, pts.size())):
		var b: = nearest_free(pts[k])
		if a == b:
			continue
		var half: = _big_half(a, b)
		if half < 0:
			break
		var g: = _window_grid(false)
		var rect: = _window_rect(a, b, half)
		_load_window(g, rect, solid)
		var flat: = g.get_point_path(a, b, true)
		if flat.is_empty() or world_to_fine(Vector3(flat[flat.size() - 1].x, 0.0, 
				flat[flat.size() - 1].y)) != b:
			continue
		var anchor: = Vector3(from.x, 0.0, from.z)
		var i: = 0
		while i < flat.size():
			var j: = mini(i + 20, flat.size() - 1)
			while j > i and not walk_clear(anchor, Vector3(flat[j].x, 0.0, flat[j].y)):
				j -= 1
			anchor = Vector3(flat[j].x, 0.0, flat[j].y)
			out.append(anchor)
			if j >= flat.size() - 1:
				break
			i = j + 1
		out.append(Vector3(float(k), INF, 0.0))
		path_leg_fix += 1
		break
	if mass_pathing:
		fine_spent_us += Time.get_ticks_usec() - t0
	return out
