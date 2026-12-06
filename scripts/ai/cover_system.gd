class_name CoverSystem
extends Node









const STANDOFF: = 0.66
const END_INSET: = 0.55

const LOW_SPACING: = 1.35
const SOLDIER_RADIUS: = 0.42









const WINDOW_PAIR: = 0.385


const SMALL_WINDOW_HALF: = 0.6
const REAL_EAST: = preload("res://scripts/world/real_east.gd")
const REAL_AUTUMN: = preload("res://scripts/world/real_autumn.gd")


















const WINDOW_STANDOFF: = 0.72




const BIN: = 8.0

var points: Array[CoverPoint] = []















var moving: Array[CoverPoint] = []

var _solids: Array[Dictionary] = []
var _solid_at: = {}
var _solid_at_n: = -1
var _bounds: = 19.9




var _bins: = {}



var _cur_box: = -1



var _cur_window: = Vector3.ZERO


var _scope: Array[Dictionary] = []
var _scoped: = false


static var scoped_rebuild: = true













const SOLID_BIN: = 8.0






static var old_walk: bool = UserArgs.args.has("--oldcoverwalk")
const SCOPE_CELL: = 32.0

const WALK_OVER: = 400
var _of_box: = {}
var _scope_grid: = {}
var _scope_grid_ok: = false
var _trench_solids: Array = []
static var bucket_solids: = true
var _solid_bins: = {}
var _solid_bins_ok: = false















func generate(boxes: Array[Dictionary], bounds: float, extra: Array = [], 
		extra_points: Array = [], sliced: = false) -> void :
	points.clear()
	_dug_at = -1
	_solids.clear()
	_bins.clear()
	_of_box.clear()
	_scope_grid_ok = false
	_bounds = bounds

	for b in boxes + extra:
		if b.get("dead", false):
			continue
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		_solids.append({
			"id": b.get("id", -1), 



			"trench": b.get("trench", false), 
			"min": Vector2(c.x - s.x * 0.5, c.z - s.z * 0.5), 
			"max": Vector2(c.x + s.x * 0.5, c.z + s.z * 0.5), 
		})
	_bin_solids()

	var k: = 0
	for b in boxes + extra:
		if b.get("dead", false) or b.size.y < 0.5 or not b.get("slots", true):
			continue
		_generate_for_box(b)
		k += 1
		if sliced and k % 200 == 0:
			await CampaignBuild.point(&"cover")

	for p: CoverPoint in extra_points:
		points.append(p)
	if sliced:
		await CampaignBuild.point(&"cover")

	_dedupe()

	if not old_walk:
		_scope_build()






static var old_box_scan: = UserArgs.args.has("--oldbreachscan")




















func rebuild_boxes(all_boxes: Array[Dictionary], ids: PackedInt32Array) -> Array:
	if ids.is_empty():
		return []
	var touched: = {}
	for id in ids:
		touched[id] = true












	var hit: Array[Dictionary] = []






	var direct: = not old_box_scan and not touched.has(-1)
	if direct:
		var order: Array = touched.keys()
		order.sort()
		for id in order:
			var i: int = id
			if i < 0 or i >= all_boxes.size() or int(all_boxes[i].get("id", -1)) != i:
				direct = false
				break
			hit.append(all_boxes[i])
	if not direct:
		hit.clear()
		for b in all_boxes:
			if touched.has(b.get("id", -1)):
				hit.append(b)








	if _solid_at_n != _solids.size():
		_reindex_solids()


	_solid_bins_ok = false
	for id in touched:
		if int(id) < 0:
			continue
		var si: int = _solid_at.get(id, -1)
		if si >= 0:
			var s: Dictionary = _solids[si]
			s.min = Vector2(INF, INF)
			s.max = Vector2( - INF, - INF)
	for b in hit:
		var id: int = b.get("id", -1)
		var si: int = _solid_at.get(id, -1) if id >= 0 else -1
		if si >= 0:
			_set_solid(_solids[si], b)
			_grid_add(_solids[si])
		elif not b.get("dead", false):
			var e: = {"id": id, "min": Vector2.ZERO, "max": Vector2.ZERO}
			_set_solid(e, b)
			if id >= 0:
				_solid_at[id] = _solids.size()
			_solids.append(e)
			_solid_at_n = _solids.size()
			_grid_add(e)

	var dropped: Array = []

	var by_box: bool = not old_walk and _binned == points.size() and not touched.has(-1)
	if by_box:
		for id in touched:
			var of = _of_box.get(id)
			if of != null:
				dropped.append_array(of)
		if dropped.size() > WALK_OVER:
			by_box = false
			dropped.clear()
	if by_box:
		for p: CoverPoint in dropped:
			_unbin(p)
			_take_out(p)
	else:
		var kept: Array[CoverPoint] = []
		for p in points:
			if touched.has(p.source_box):
				dropped.append(p)
			else:
				kept.append(p)
		points = kept
		for p: CoverPoint in dropped:
			_unbin(p)

	var fresh: = points.size()
	_scope_to(hit)
	for b in hit:
		if b.get("dead", false) or b.size.y < 0.5 or not b.get("slots", true):
			continue
		_generate_for_box(b)
	_scoped = false
	_scope.clear()






	for i in range(fresh, points.size()):
		_bin(points[i])
		points[i].list_at = i
	return dropped



func _take_out(p: CoverPoint) -> void :
	var from: int = mini(p.list_at, points.size() - 1)
	var i: int = points.rfind(p, from) if from >= 0 else -1
	if i < 0:
		i = points.find(p)
	if i >= 0:
		points.remove_at(i)




func _grid_add(s: Dictionary) -> void :

	if not _scope_grid_ok or s.get("trench", false):
		return
	var lo: Vector2 = s.min
	var hi: Vector2 = s.max
	if lo.x > hi.x or lo.y > hi.y:
		return
	var x0: = int(floor(lo.x / SCOPE_CELL))
	var x1: = int(floor(hi.x / SCOPE_CELL))
	var z0: = int(floor(lo.y / SCOPE_CELL))
	var z1: = int(floor(hi.y / SCOPE_CELL))
	var had: Variant = s.get("g")
	for cz in range(z0, z1 + 1):
		for cx in range(x0, x1 + 1):
			if had != null and cx >= (had as Rect2i).position.x and cx < (had as Rect2i).end.x\
			and cz >= (had as Rect2i).position.y and cz < (had as Rect2i).end.y:
				continue
			var k: = Vector2i(cx, cz)
			if not _scope_grid.has(k):
				_scope_grid[k] = []
			(_scope_grid[k] as Array).append(s)
	var now: = Rect2i(x0, z0, x1 - x0 + 1, z1 - z0 + 1)
	s["g"] = (had as Rect2i).merge(now) if had != null else now


func _scope_build() -> void :
	_scope_grid.clear()
	_trench_solids.clear()
	_scope_grid_ok = true
	for s: Dictionary in _solids:
		if s.get("trench", false):
			_trench_solids.append(s)
		else:
			s.erase("g")
			_grid_add(s)








func set_solids(hit: Array[Dictionary]) -> void :
	if hit.is_empty():
		return
	if _solid_at_n != _solids.size():
		_reindex_solids()
	_solid_bins_ok = false
	for b in hit:
		var id: int = b.get("id", -1)
		var si: int = _solid_at.get(id, -1) if id >= 0 else -1
		if si >= 0:
			_set_solid(_solids[si], b)
			_grid_add(_solids[si])
		elif not b.get("dead", false):
			var e: = {"id": id, "min": Vector2.ZERO, "max": Vector2.ZERO}
			_set_solid(e, b)
			if id >= 0:
				_solid_at[id] = _solids.size()
			_solids.append(e)
			_solid_at_n = _solids.size()
			_grid_add(e)


func _set_solid(s: Dictionary, b: Dictionary) -> void :
	if b.get("dead", false):


		s.min = Vector2(INF, INF)
		s.max = Vector2( - INF, - INF)
		return
	var c: Vector3 = b.center
	var sz: Vector3 = b.size
	s.min = Vector2(c.x - sz.x * 0.5, c.z - sz.z * 0.5)
	s.max = Vector2(c.x + sz.x * 0.5, c.z + sz.z * 0.5)


func _generate_for_box(b: Dictionary) -> void :
	var c: Vector3 = b.center
	var s: Vector3 = b.size
	var high: bool = b.high
	_cur_box = b.get("id", -1)
	_cur_window = b.get("window", Vector3.ZERO)



	if b.get("tree", false):
		_tree_slot(b)
		return

	var faces: = [
		{"n": Vector3(1, 0, 0), "t": Vector3(0, 0, 1), "d": s.x * 0.5, "w": s.z * 0.5}, 
		{"n": Vector3(-1, 0, 0), "t": Vector3(0, 0, 1), "d": s.x * 0.5, "w": s.z * 0.5}, 
		{"n": Vector3(0, 0, 1), "t": Vector3(1, 0, 0), "d": s.z * 0.5, "w": s.x * 0.5}, 
		{"n": Vector3(0, 0, -1), "t": Vector3(1, 0, 0), "d": s.z * 0.5, "w": s.x * 0.5}, 
	]



	var gy: float = c.y if b.get("lift", false) else 0.0
	for f in faces:
		var n: Vector3 = f.n
		var t: Vector3 = f.t
		var depth: float = f.d
		var half_w: float = f.w
		var base: = Vector3(c.x, gy, c.z) + n * (depth + STANDOFF)

		if high:























			var wall_top: float = Arena.box_aabb(b).end.y
			var corner: = Vector3(c.x, wall_top, c.z) + n * depth
			var thick: = depth * 2.0
			var lateral: float = half_w - END_INSET
			if lateral >= 0.25:

				_try_add(base + t * lateral, n, CoverPoint.Kind.HIGH, t, half_w, 
					wall_top, corner + t * half_w, thick)
				_try_add(base - t * lateral, n, CoverPoint.Kind.HIGH, - t, half_w, 
					wall_top, corner - t * half_w, thick)
			else:

				_try_add(base, n, CoverPoint.Kind.HIGH, t, half_w, 
					wall_top, corner + t * half_w, thick)
		else:





			var top: float = Arena.box_aabb(b).end.y
			var thick: = depth * 2.0














			if _cur_window.length_squared() > 0.5 and n.dot(_cur_window) > 0.7:
				var u: = minf(WINDOW_PAIR, maxf(half_w - 0.28, 0.16))






				var sill: = Vector3(c.x, gy, c.z) + n * (depth + WINDOW_STANDOFF)




				if half_w < SMALL_WINDOW_HALF and VillageDress.photoreal() and bool(b.get("vh_sill", false)):
					_try_add(sill, n, CoverPoint.Kind.LOW, Vector3.ZERO, 
						half_w, top, Vector3.INF, thick, WINDOW_STANDOFF)
					continue
				_try_add(sill + t * u, n, CoverPoint.Kind.LOW, Vector3.ZERO, 
					half_w, top, Vector3.INF, thick, WINDOW_STANDOFF)
				_try_add(sill - t * u, n, CoverPoint.Kind.LOW, Vector3.ZERO, 
					half_w, top, Vector3.INF, thick, WINDOW_STANDOFF)
				continue
			var span: = half_w * 2.0 - 0.7
			var count: = maxi(1, int(floor(span / LOW_SPACING)) + 1)
			if count == 1:
				_try_add(base, n, CoverPoint.Kind.LOW, Vector3.ZERO, half_w, top, 
					Vector3.INF, thick)
			else:
				var usable: = half_w - 0.35
				for i in count:
					var u: = lerpf( - usable, usable, float(i) / float(count - 1))
					_try_add(base + t * u, n, CoverPoint.Kind.LOW, Vector3.ZERO, 
						half_w, top, Vector3.INF, thick)






func _tree_slot(b: Dictionary) -> void :
	var c: Vector3 = b.center
	var s: Vector3 = b.size
	if absf(c.x) > _bounds or absf(c.z) > _bounds:
		return
	var cp: = CoverPoint.new()
	cp.kind = CoverPoint.Kind.HIGH
	cp.anchor = Vector3(c.x, c.y if b.get("lift", false) else 0.0, c.z)
	cp.trunk_r = s.x * 0.5
	cp.trunk_top = Arena.box_aabb(b).end.y
	cp.half_width = cp.trunk_r
	cp.source_box = _cur_box
	cp.orient(cp.anchor - Vector3(1.0, 0.0, 0.0))
	points.append(cp)






func add_static(pts: Array) -> void :
	for p: CoverPoint in pts:
		points.append(p)
		_bin(p)




func remove_static(pts: Array) -> int:
	if pts.is_empty():
		return 0
	var gone: = {}
	for p: CoverPoint in pts:
		gone[p] = true
		p.reserved_by = null
	var kept: Array[CoverPoint] = []
	var n: = 0
	for p in points:
		if gone.has(p):
			n += 1
			_unbin(p)
		else:
			kept.append(p)
	points = kept
	return n


func _try_add(pos: Vector3, normal: Vector3, kind: int, lean: Vector3, hw: float, 
		top: = INF, edge: = Vector3.INF, thick: = INF, standoff: = STANDOFF) -> void :
	if absf(pos.x) > _bounds or absf(pos.z) > _bounds:
		return
	if _blocked(pos):
		return


	if kind == CoverPoint.Kind.HIGH and _blocked(pos + lean * CoverPoint.STEP_OUT):
		return

	var cp: = CoverPoint.new()
	cp.position = pos
	cp.normal = normal
	cp.kind = kind
	cp.lean_axis = lean
	cp.half_width = hw
	cp.source_box = _cur_box




	cp.window = _cur_window.length_squared() > 0.5




	if top < INF:
		var face_top: = Vector3(pos.x, top, pos.z) - normal * standoff


		cp.set_mass_slab(face_top, thick)
		cp.mass_edge = edge
		if kind != CoverPoint.Kind.HIGH:
			cp.brace_at = face_top
			cp.mount_at = cp.brace_at
	points.append(cp)


func _blocked(p: Vector3) -> bool:
	var r: = SOLDIER_RADIUS
	if not _scoped and _solid_bins_ok:
		var near: PackedInt32Array = _solid_bins.get(Vector2i(
			int(floor(p.x / SOLID_BIN)), int(floor(p.z / SOLID_BIN))), PackedInt32Array())
		for i in near:
			var s: Dictionary = _solids[i]
			if p.x > s.min.x - r and p.x < s.max.x + r and p.z > s.min.y - r and p.z < s.max.y + r:
				return true
		return false
	for s in (_scope if _scoped else _solids):
		if p.x > s.min.x - r and p.x < s.max.x + r and p.z > s.min.y - r and p.z < s.max.y + r:
			return true
	return false







func _bin_solids() -> void :
	_solid_bins.clear()
	_solid_bins_ok = false
	if not bucket_solids:
		return
	var r: = SOLDIER_RADIUS
	for i in _solids.size():
		var s: Dictionary = _solids[i]
		var lo: Vector2 = s.min
		var hi: Vector2 = s.max
		if lo.x > hi.x or lo.y > hi.y:
			continue
		var x0: = int(floor((lo.x - r) / SOLID_BIN))
		var x1: = int(floor((hi.x + r) / SOLID_BIN))
		var z0: = int(floor((lo.y - r) / SOLID_BIN))
		var z1: = int(floor((hi.y + r) / SOLID_BIN))
		for bz in range(z0, z1 + 1):
			for bx in range(x0, x1 + 1):
				var k: = Vector2i(bx, bz)
				var list: PackedInt32Array = _solid_bins.get(k, PackedInt32Array())
				list.append(i)
				_solid_bins[k] = list
	_solid_bins_ok = true













func _scope_to(hit: Array[Dictionary]) -> void :
	_scoped = false
	_scope.clear()
	if not scoped_rebuild:
		return
	var zone: = Rect2()
	var any: = false
	for b in hit:
		if b.get("dead", false) or b.size.y < 0.5 or not b.get("slots", true):
			continue
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		var foot: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)
		zone = zone.merge(foot) if any else foot
		any = true
	if not any:
		return
	zone = zone.grow(maxf(STANDOFF, CoverPoint.STEP_OUT) + SOLDIER_RADIUS + 1.0)
	if not old_walk:
		if not _scope_grid_ok:
			_scope_build()
		for cz in range(int(floor(zone.position.y / SCOPE_CELL)), int(floor(zone.end.y / SCOPE_CELL)) + 1):
			for cx in range(int(floor(zone.position.x / SCOPE_CELL)), int(floor(zone.end.x / SCOPE_CELL)) + 1):
				var list: Variant = _scope_grid.get(Vector2i(cx, cz))
				if list != null:
					_scope_within(list, zone)
		_scope_within(_trench_solids, zone)
		_scoped = true
		return
	for s in _solids:
		var lo: Vector2 = s.min
		var hi: Vector2 = s.max
		if hi.x < zone.position.x or lo.x > zone.end.x\
		or hi.y < zone.position.y or lo.y > zone.end.y:
			continue
		_scope.append(s)
	_scoped = true


func _scope_within(list: Array, zone: Rect2) -> void :
	for s: Dictionary in list:
		var lo: Vector2 = s.min
		var hi: Vector2 = s.max
		if hi.x < zone.position.x or lo.x > zone.end.x or hi.y < zone.position.y or lo.y > zone.end.y:
			continue
		_scope.append(s)








func _dedupe() -> void :
	var kept: Array[CoverPoint] = []
	var grid: = {}
	for p in points:
		var c: = Vector2i(int(floor(p.position.x)), int(floor(p.position.z)))
		var dup: = false
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var list: Variant = grid.get(Vector2i(c.x + dx, c.y + dz))
				if list == null:
					continue
				for k: CoverPoint in list:
					if k.position.distance_squared_to(p.position) < 0.55 * 0.55\
					and k.normal.dot(p.normal) > 0.9\
					and k.lean_axis.dot(p.lean_axis) > 0.5:
						dup = true
						break
				if dup:
					break
			if dup:
				break
		if dup:
			continue
		kept.append(p)
		if not grid.has(c):
			grid[c] = []
		(grid[c] as Array).append(p)
	points = kept
	_index()























func update_trench(boxes: Array, pts: Array) -> void :
	_solid_bins_ok = false


	var n_s: = _solids.size()
	var k_s: = _trench_solids.size()
	var solids_block: bool = dug_block_on and not old_walk and _scope_grid_ok and k_s <= n_s and _solid_at_n == n_s
	if solids_block and k_s > 0:
		solids_block = is_same(_solids[n_s - k_s], _trench_solids[0]) and is_same(_solids[n_s - 1], _trench_solids[k_s - 1])

	var ids: = false
	if solids_block:
		for e0: Dictionary in _trench_solids:
			if int(e0.id) >= 0:
				ids = true
		_solids.resize(n_s - k_s)
	else:
		for i in range(_solids.size() - 1, -1, -1):
			if _solids[i].get("trench", false):
				_solids.remove_at(i)
	_trench_solids.clear()
	for b in boxes:
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		var e: = {
			"id": b.get("id", -1), "trench": true, 
			"min": Vector2(c.x - s.x * 0.5, c.z - s.z * 0.5), 
			"max": Vector2(c.x + s.x * 0.5, c.z + s.z * 0.5), 
		}
		if int(e.id) >= 0:
			ids = true
		_solids.append(e)
		_trench_solids.append(e)

	var kept: Array[CoverPoint] = []
	var dropped: Array[CoverPoint] = []
	var was_n: = points.size()

	var k_p: = _dug_list.size()
	var tail_from: = _dug_at + k_p
	var points_block: bool = dug_block_on and _dug_at >= 0 and tail_from <= was_n
	if points_block:
		if k_p > 0:
			points_block = points[_dug_at] == _dug_list[0] and points[tail_from - 1] == _dug_list[k_p - 1]
		else:

			points_block = _dug_at > 0 and points[_dug_at - 1] == _dug_prev







	if not points_block and dug_find_on and dug_block_on and _dug_at >= 0 and was_n > 0:
		var at: = -1
		if k_p > 0:
			at = points.rfind(_dug_list[0], mini(_dug_at, was_n - 1))
			if at >= 0 and (at + k_p > was_n or points[at + k_p - 1] != _dug_list[k_p - 1]):
				at = -1
		elif _dug_prev != null and _dug_at > 0:

			at = points.rfind(_dug_prev, mini(_dug_at - 1, was_n - 1)) + 1
			if at <= 0:
				at = -1
		if at >= 0:
			_dug_at = at
			tail_from = at + k_p
			points_block = true
			dug_block_found += 1
	if points_block:
		dropped.assign(_dug_list)

		for i in range(tail_from, was_n):
			var q: CoverPoint = points[i]
			if q.position.y > -0.5:
				kept.append(q)
			else:
				dropped.append(q)


		points.resize(_dug_at)
		points.append_array(kept)
		for p: CoverPoint in pts:
			points.append(p)
		dug_block_used += 1
	else:
		for p in points:




			if p.position.y > -0.5:
				kept.append(p)
			else:
				dropped.append(p)
		dug_block_walked += 1
		for p: CoverPoint in pts:
			kept.append(p)
		points = kept
	_dug_at = points.size() - pts.size()
	_dug_list = pts.duplicate()
	_dug_prev = points[_dug_at - 1] if _dug_at > 0 else null










	var whole: = _old_refile()
	if not whole and _binned != was_n:
		whole = true
		refile_whole_short += 1
	if not whole and not _unbin_all(dropped):
		whole = true
		refile_whole_unbin += 1
	if whole:
		_index()
		return
	for p: CoverPoint in pts:
		_bin(p)

	if solids_block and not ids:
		_solid_at_n = _solids.size()
	else:
		_reindex_solids()













static var dug_block_on: bool = not UserArgs.args.has("--oldtrenchwalk")
var _dug_at: = -1
var _dug_list: Array = []
var _dug_prev: CoverPoint = null

static var dug_block_used: = 0
static var dug_block_walked: = 0


static var dug_find_on: bool = not SpeedSwitch.old("dugfind")


static var dug_block_found: = 0
static var refile_whole_short: = 0
static var refile_whole_unbin: = 0




func _unbin_all(list: Array[CoverPoint]) -> bool:
	for p: CoverPoint in list:
		if not _unbin(p):
			return false
	return true




var _binned: = 0



static var _old_refile_flag: = -1


static func _old_refile() -> bool:
	if _old_refile_flag < 0:
		_old_refile_flag = 1 if UserArgs.args.has("--oldrebuildnear") else 0
	return _old_refile_flag == 1


func _index() -> void :
	_bins.clear()
	_of_box.clear()
	_binned = 0
	for p in points:
		_bin(p)
	for i in points.size():
		points[i].list_at = i
	_reindex_solids()






static func _bin_key(p: CoverPoint) -> Vector2i:



	var at: Vector3 = p.anchor if p.anchor.x < INF else p.position
	return Vector2i(int(floor(at.x / BIN)), int(floor(at.z / BIN)))


func _bin(p: CoverPoint) -> void :
	var k: = _bin_key(p)
	if not _bins.has(k):
		_bins[k] = []
	(_bins[k] as Array).append(p)
	_binned += 1
	p.list_at = points.size() - 1
	var sb: int = p.source_box
	if sb != -1:
		if not _of_box.has(sb):
			_of_box[sb] = []
		(_of_box[sb] as Array).append(p)



func _unbin(p: CoverPoint) -> bool:
	var k: = _bin_key(p)
	var arr: Array = _bins.get(k, [])
	var i: = arr.find(p)
	if i >= 0:
		arr.remove_at(i)
		_binned -= 1
		var of: Variant = _of_box.get(p.source_box)
		if of != null:
			(of as Array).erase(p)
		return true
	return false






func _reindex_solids() -> void :
	_solid_at.clear()
	for i in _solids.size():
		var id: = int(_solids[i].id)
		if id >= 0:
			_solid_at[id] = i
	_solid_at_n = _solids.size()










func near(at: Vector3, radius: float, team: = -1) -> Array:
	var out: Array = []
	var r: = int(ceil(radius / BIN))
	var cx: = int(floor(at.x / BIN))
	var cz: = int(floor(at.z / BIN))
	for dz in range( - r, r + 1):
		for dx in range( - r, r + 1):
			var k: = Vector2i(cx + dx, cz + dz)
			if _bins.has(k):
				out.append_array(_bins[k])


	var r2: = (radius + BIN) * (radius + BIN)
	for p in moving:
		if team >= 0 and p.owner_team >= 0 and p.owner_team != team:
			continue
		if p.position.distance_squared_to(at) < r2:
			out.append(p)
	if Royale.line_r >= 0.0:
		return Royale.in_line(out, at, radius)
	return out




func attach(who: Node, slots: Array, team: = -1) -> void :
	for p: CoverPoint in slots:
		p.carrier = who
		p.owner_team = team
		moving.append(p)




func detach(who: Node) -> void :
	var kept: Array[CoverPoint] = []
	for p in moving:
		if p.carrier == who:
			p.reserved_by = null
		else:
			kept.append(p)
	moving = kept


func release_all_for(who: Node) -> void :

	if TickCrew.phase:
		TickCrew.note(release_all_for.bind(who))
		return



	if old_scan:
		for p in points:
			if p.reserved_by == who:
				p.reserved_by = null
				p.last_released_at = _now()
		for p in moving:
			if p.reserved_by == who:
				p.reserved_by = null
				p.last_released_at = _now()
		return
	if who == null or not is_instance_valid(who):
		return
	var held = CoverPoint.held_by.get(who.get_instance_id())
	if held == null:
		return
	var now: = _now()
	for p in (held as Array).duplicate():
		p.reserved_by = null
		p.last_released_at = now


static var old_scan: bool = UserArgs.args.has("--oldcoverscan")


func _now() -> float:
	return float(SimClock.ms()) * 0.001
