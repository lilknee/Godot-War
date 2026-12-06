class_name BloodField
extends RefCounted




























































enum Kind{POOL = 0, SPATTER = 1, DRIPS = 2, SMEAR = 3}



static var current: BloodField = null

const TILE: = 16.0



const CELLS: = 16
const CELL: = TILE / CELLS


const SLOTS: = 8


const BLOCKS: = 255
const ROWS: = 64
const PRIM_LAYERS: = 32
const MAX_PRIMS: = ROWS * PRIM_LAYERS


const FLUSH_INTERVAL: = 0.1


const KEEP: = [3.0, 1.0, 1.0, 2.0]

var half: = 21.0
var page_texture: ImageTexture = null
var cells_texture: Texture2DArray = null
var prims_texture: Texture2DArray = null

var count: = 0
var evicted: = 0
var written: = 0

var _grid: = 1
var _page: = PackedByteArray()
var _page_img: Image = null
var _page_dirty: = false
var _tile_block: = {}
var _block_tile: = PackedInt32Array()
var _block_order: Array[int] = []
var _free_blocks: Array[int] = []
var _cell_ids: = PackedInt32Array()
var _cell_imgs: Array[Image] = []
var _cells_dirty: = {}
var _prim_imgs: Array[Image] = []
var _prims_dirty: = {}
var _kind: = PackedInt32Array()
var _t0: = PackedFloat32Array()
var _cells_of: Array[PackedInt32Array] = []
var _box: Array[Rect2] = []
var _next: = 0
var _mats: Array[ShaderMaterial] = []
var _snow: Array[float] = []
var _live: = false
var _shown: = true
var _flush_t: = 0.0



var _rng: = RandomNumberGenerator.new()


func setup(half_extent: float) -> void :
	half = maxf(half_extent, 1.0)
	_grid = maxi(int(ceil(half * 2.0 / TILE)), 1)
	_rng.seed = 25482170381
	_page = PackedByteArray()
	_page.resize(_grid * _grid)
	_page.fill(0)
	_page_img = Image.create_from_data(_grid, _grid, false, Image.FORMAT_R8, _page)
	page_texture = ImageTexture.create_from_image(_page_img)
	_tile_block.clear()
	_block_tile = PackedInt32Array()
	_block_tile.resize(BLOCKS)
	_block_tile.fill(-1)
	_block_order.clear()
	_free_blocks.clear()
	for l in range(BLOCKS - 1, -1, -1):
		_free_blocks.append(l)
	_cell_ids = PackedInt32Array()
	_cell_ids.resize(BLOCKS * CELLS * CELLS * SLOTS)
	_cell_ids.fill(0)
	_cell_imgs.clear()
	for l in BLOCKS:
		_cell_imgs.append(Image.create(CELLS * 2, CELLS, false, Image.FORMAT_RGBAH))
	cells_texture = Texture2DArray.new()
	cells_texture.create_from_images(_cell_imgs)
	_prim_imgs.clear()
	for l in PRIM_LAYERS:
		_prim_imgs.append(Image.create(3, ROWS, false, Image.FORMAT_RGBAF))
	prims_texture = Texture2DArray.new()
	prims_texture.create_from_images(_prim_imgs)
	_kind = PackedInt32Array()
	_kind.resize(MAX_PRIMS)
	_kind.fill(-1)
	_t0 = PackedFloat32Array()
	_t0.resize(MAX_PRIMS)
	_cells_of.clear()
	_box.clear()
	for i in MAX_PRIMS:
		_cells_of.append(PackedInt32Array())
		_box.append(Rect2())
	_next = 0
	count = 0
	evicted = 0
	written = 0
	_cells_dirty.clear()
	_prims_dirty.clear()
	_page_dirty = false
	_live = false
	_flush_t = 0.0






func apply_to(mat: ShaderMaterial, snow: = 0.0) -> void :
	if mat == null or page_texture == null:
		return
	mat.set_shader_parameter("blood_page", page_texture)
	mat.set_shader_parameter("blood_cells", cells_texture)
	mat.set_shader_parameter("blood_prims", prims_texture)
	mat.set_shader_parameter("blood_half", half)
	mat.set_shader_parameter("blood_tile", TILE)
	mat.set_shader_parameter("blood_grid", float(_grid))
	mat.set_shader_parameter("blood_snow", snow)
	mat.set_shader_parameter("blood_on", 1.0 if _live and _shown else 0.0)

	mat.set_shader_parameter("blood_organic", 0.0 if Blood.old else 1.0)
	mat.set_shader_parameter("blood_spatter_more", 0.0 if Blood.old_spatter else 1.0)
	if not _mats.has(mat):
		_mats.append(mat)
		_snow.append(snow)




func set_shown(on: bool) -> void :
	_shown = on
	for m in _mats:
		if is_instance_valid(m):
			m.set_shader_parameter("blood_on", 1.0 if _live and _shown else 0.0)


func shown() -> bool:
	return _shown


func live() -> bool:
	return _live










func add_pool(at: Vector3, axis: Vector2, aspect: float, rmax: float, t0: float, 
		spread: = 0.0, run: = Vector2.ZERO) -> int:
	var a: = axis.normalized() if axis.length_squared() > 1e-06 else Vector2(1.0, 0.0)
	var asp: = maxf(aspect, 1.0)
	var idx: = _alloc()
	put(idx, Kind.POOL, 
		Vector4(at.x, at.z, at.x + a.x * asp, at.z + a.y * asp), 
		Vector4(rmax, t0, float(Kind.POOL) + _rng.randf() * 0.98, at.y), 
		Vector4(0.0, maxf(spread, 0.0), run.x, run.y))
	return idx



func stop(idx: int, t_stop: float) -> void :
	if idx < 0 or idx >= MAX_PRIMS or _kind[idx] != Kind.POOL:
		return
	var img: = _prim_imgs[idx / ROWS]
	var row: = idx % ROWS
	var c: = img.get_pixel(2, row)
	if c.r > 0.0:
		return
	c.r = t_stop
	img.set_pixel(2, row, c)
	_prims_dirty[idx / ROWS] = true
	written += 1




func grow_to(idx: int, rmax: float) -> void :
	var d: = data(idx)
	if d.is_empty() or int(d[0]) != Kind.POOL:
		return
	var b: Vector4 = d[2]
	if rmax <= b.x:
		return
	b.x = rmax
	put(idx, Kind.POOL, d[1], b, d[3])




func add_spatter(at: Vector3, dir: Vector2, reach: float, amount: float, t0: float) -> int:
	var f: = dir.normalized() if dir.length_squared() > 1e-06 else Vector2(1.0, 0.0)
	var idx: = _alloc()
	put(idx, Kind.SPATTER, 
		Vector4(at.x, at.z, at.x + f.x * reach, at.z + f.y * reach), 
		Vector4(0.0, t0, float(Kind.SPATTER) + _rng.randf() * 0.98, at.y), 
		Vector4(0.0, clampf(amount, 0.0, 1.0), 0.0, 0.0))
	return idx






func add_trail(kind: int, a: Vector3, b: Vector3, width: float, amt_a: float, 
		amt_b: float, t0: float, along: = 0.0, seed: = -1.0) -> int:
	var idx: = _alloc()
	var sd: = seed if seed >= 0.0 else _rng.randf()
	put(idx, kind, 
		Vector4(a.x, a.z, b.x, b.z), 
		Vector4(width, t0, float(kind) + clampf(sd, 0.0, 1.0) * 0.98, (a.y + b.y) * 0.5), 
		Vector4(0.0, clampf(amt_a, 0.0, 1.0), clampf(amt_b, 0.0, 1.0), along))
	return idx




func extend(idx: int, b: Vector3, amt_b: float) -> void :
	if idx < 0 or idx >= MAX_PRIMS or _kind[idx] < Kind.DRIPS:
		return
	var img: = _prim_imgs[idx / ROWS]
	var row: = idx % ROWS
	var a: = img.get_pixel(0, row)
	var c: = img.get_pixel(2, row)
	put(idx, _kind[idx], Vector4(a.r, a.g, b.x, b.z), _color_v(img.get_pixel(1, row)), 
		Vector4(c.r, c.g, clampf(amt_b, 0.0, 1.0), c.a))





func put(idx: int, kind: int, a: Vector4, b: Vector4, c: Vector4) -> void :
	if _page_img == null or idx < 0 or idx >= MAX_PRIMS:
		return




	if _kind[idx] >= 0 and absf(_t0[idx] - b.y) > 0.5:
		_remove(idx)
	if _kind[idx] < 0:
		count += 1
	_kind[idx] = kind
	_t0[idx] = b.y
	var layer: = idx / ROWS
	var row: = idx % ROWS
	var img: = _prim_imgs[layer]
	img.set_pixel(0, row, Color(a.x, a.y, a.z, a.w))
	img.set_pixel(1, row, Color(b.x, b.y, b.z, b.w))
	img.set_pixel(2, row, Color(c.x, c.y, c.z, c.w))
	_prims_dirty[layer] = true
	_register(idx, _bounds(kind, a, b, c), _reach(kind, a, b, c))
	written += 1



func data(idx: int) -> Array:
	if idx < 0 or idx >= MAX_PRIMS or _kind[idx] < 0:
		return []
	var img: = _prim_imgs[idx / ROWS]
	var row: = idx % ROWS
	return [_kind[idx], _color_v(img.get_pixel(0, row)), _color_v(img.get_pixel(1, row)), 
		_color_v(img.get_pixel(2, row))]


func live_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for i in MAX_PRIMS:
		if _kind[i] >= 0:
			out.append(i)
	return out


func kind_of(idx: int) -> int:
	return _kind[idx] if idx >= 0 and idx < MAX_PRIMS else -1




func flush(delta: float) -> void :
	_flush_t -= delta
	if _flush_t > 0.0:
		return
	if _prims_dirty.is_empty() and _cells_dirty.is_empty() and not _page_dirty:
		return
	_flush_t = FLUSH_INTERVAL
	for l: int in _prims_dirty:
		prims_texture.update_layer(_prim_imgs[l], l)
	_prims_dirty.clear()
	for l: int in _cells_dirty:
		cells_texture.update_layer(_cell_imgs[l], l)
	_cells_dirty.clear()
	if _page_dirty:
		_page_dirty = false
		_page_img.set_data(_grid, _grid, false, Image.FORMAT_R8, _page)
		page_texture.update(_page_img)
	if not _live:


		_live = true
		set_shown(_shown)







func ids_at(at: Vector3) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var t: = _tile_of(at.x, at.z)
	if t < 0 or not _tile_block.has(t):
		return out
	var l: int = _tile_block[t]
	var tx: = t % _grid
	var tz: = t / _grid
	var cx: = clampi(int((at.x + half - tx * TILE) / CELL), 0, CELLS - 1)
	var cz: = clampi(int((at.z + half - tz * TILE) / CELL), 0, CELLS - 1)
	var base: = ((l * CELLS + cz) * CELLS + cx) * SLOTS
	for s in SLOTS:
		if _cell_ids[base + s] > 0:
			out.append(_cell_ids[base + s] - 1)
	return out


func blocks_used() -> int:
	return _tile_block.size()




func _alloc() -> int:
	var idx: = _next
	_next = (_next + 1) % MAX_PRIMS
	if _kind[idx] >= 0:
		_remove(idx)
	return idx


func _remove(idx: int) -> void :
	for key in _cells_of[idx]:
		_clear_slot(key, idx)
	_cells_of[idx] = PackedInt32Array()
	_kind[idx] = -1
	count -= 1






func _bounds(kind: int, a: Vector4, b: Vector4, c: Vector4) -> Rect2:
	var p: = Vector2(a.x, a.y)
	var q: = Vector2(a.z, a.w)
	match kind:
		Kind.POOL:
			var asp: = maxf((q - p).length(), 1.0)
			if Blood.old:
				var r0: = (b.x * 1.5 + 0.3) * asp + 0.05
				return Rect2(p - Vector2(r0, r0), Vector2(r0, r0) * 2.0)

			var r: = b.x * (1.0 + 0.8 * asp) + maxf(c.y, 0.0) + 0.08
			var box: = Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0)
			var run: = Vector2(c.z, c.w)
			if run.length_squared() > 0.0001:
				var rt: = 0.31 * b.x + 0.12
				box = box.merge(Rect2(p + run - Vector2(rt, rt), Vector2(rt, rt) * 2.0))
			return box
		Kind.SPATTER:

			var reach: = (q - p).length()
			var box: = Rect2(p, Vector2.ZERO).expand(q)
			return box.grow(maxf(0.45, 0.3 + 0.5 * reach) + 0.02)
		Kind.DRIPS:
			var box: = Rect2(p, Vector2.ZERO).expand(q)
			return box.grow(b.x + 0.08)
		_:


			var box: = Rect2(p, Vector2.ZERO).expand(q)
			return box.grow(0.65 * b.x + 0.2)





func _reach(kind: int, a: Vector4, b: Vector4, c: Vector4) -> Array:
	if kind != Kind.POOL or Blood.old:
		return []
	var p: = Vector2(a.x, a.y)
	var asp: = maxf((Vector2(a.z, a.w) - p).length(), 1.0)
	return [p, b.x * (1.0 + 0.8 * asp) + maxf(c.y, 0.0) + 0.08, p + Vector2(c.z, c.w), 
		0.31 * b.x + 0.12]





func _cell_in(gx: int, gz: int, reach: Array) -> bool:
	var lo: = Vector2(gx * CELL - half, gz * CELL - half)
	var hi: = lo + Vector2(CELL, CELL)
	var cen: Vector2 = reach[0]
	var near: = cen.clamp(lo, hi)
	if near.distance_to(cen) <= float(reach[1]):
		return true
	var tip: Vector2 = reach[2]
	if tip.distance_squared_to(cen) < 1e-06:
		return false


	var mid: = (lo + hi) * 0.5
	var seg: = Geometry2D.get_closest_point_to_segment(mid, cen, tip)
	return (seg.clamp(lo, hi)).distance_to(seg) <= float(reach[3]) + 0.71 * CELL


func _register(idx: int, box: Rect2, reach: Array = []) -> void :
	_box[idx] = box
	var keys: = _cells_of[idx]
	var x0: = box.position.x
	var z0: = box.position.y
	var x1: = box.end.x
	var z1: = box.end.y
	var c0x: = int(floor((x0 + half) / CELL))
	var c1x: = int(floor((x1 + half) / CELL))
	var c0z: = int(floor((z0 + half) / CELL))
	var c1z: = int(floor((z1 + half) / CELL))
	var lim: = _grid * CELLS - 1
	c0x = clampi(c0x, 0, lim)
	c1x = clampi(c1x, 0, lim)
	c0z = clampi(c0z, 0, lim)
	c1z = clampi(c1z, 0, lim)
	for gz in range(c0z, c1z + 1):
		for gx in range(c0x, c1x + 1):
			if not reach.is_empty() and not _cell_in(gx, gz, reach):
				continue
			var tile: = (gz / CELLS) * _grid + (gx / CELLS)
			var l: = _block_for(tile)
			if l < 0:
				continue
			var key: = (l * CELLS + (gz % CELLS)) * CELLS + (gx % CELLS)
			if keys.has(key):
				continue
			if _insert(key, idx):
				keys.append(key)
	_cells_of[idx] = keys


func _insert(key: int, idx: int) -> bool:
	var base: = key * SLOTS
	var worst: = -1
	var worst_keep: = INF
	for s in SLOTS:
		var id: = _cell_ids[base + s]
		if id == 0:
			_cell_ids[base + s] = idx + 1
			_write_cell(key)
			return true
		var other: = id - 1
		var keep: float = KEEP[clampi(_kind[other], 0, 3)] * 100000.0 + _t0[other]
		if keep < worst_keep:
			worst_keep = keep
			worst = s
	var mine: float = KEEP[clampi(_kind[idx], 0, 3)] * 100000.0 + _t0[idx]
	if worst < 0 or mine < worst_keep:
		evicted += 1
		return false
	var gone: = _cell_ids[base + worst] - 1
	var gk: = _cells_of[gone]
	var at: = gk.find(key)
	if at >= 0:
		gk.remove_at(at)
		_cells_of[gone] = gk
	_cell_ids[base + worst] = idx + 1
	_write_cell(key)
	evicted += 1
	return true


func _clear_slot(key: int, idx: int) -> void :
	var base: = key * SLOTS
	for s in SLOTS:
		if _cell_ids[base + s] == idx + 1:
			_cell_ids[base + s] = 0
			_write_cell(key)
			return


func _write_cell(key: int) -> void :
	var l: = key / (CELLS * CELLS)
	var r: = key % (CELLS * CELLS)
	var base: = key * SLOTS
	var x: = (r % CELLS) * 2
	_cell_imgs[l].set_pixel(x, r / CELLS, Color(float(_cell_ids[base]), 
		float(_cell_ids[base + 1]), float(_cell_ids[base + 2]), float(_cell_ids[base + 3])))
	_cell_imgs[l].set_pixel(x + 1, r / CELLS, Color(float(_cell_ids[base + 4]), 
		float(_cell_ids[base + 5]), float(_cell_ids[base + 6]), float(_cell_ids[base + 7])))
	_cells_dirty[l] = true


func _block_for(tile: int) -> int:
	if _tile_block.has(tile):
		return _tile_block[tile]
	if _free_blocks.is_empty():
		_drop_block(_block_order.pop_front())
	if _free_blocks.is_empty():
		return -1
	var l: int = _free_blocks.pop_back()
	_tile_block[tile] = l
	_block_tile[l] = tile
	_block_order.append(l)
	_page[tile] = l + 1
	_page_dirty = true
	return l





func _drop_block(l: int) -> void :
	var tile: = _block_tile[l]
	if tile < 0:
		return
	for c in CELLS * CELLS:
		var key: = l * CELLS * CELLS + c
		for s in SLOTS:
			var id: = _cell_ids[key * SLOTS + s]
			if id > 0:
				var gk: = _cells_of[id - 1]
				var at: = gk.find(key)
				if at >= 0:
					gk.remove_at(at)
					_cells_of[id - 1] = gk
				_cell_ids[key * SLOTS + s] = 0
		_write_cell(key)
	_tile_block.erase(tile)
	_block_tile[l] = -1
	_page[tile] = 0
	_page_dirty = true
	_free_blocks.append(l)


func _tile_of(x: float, z: float) -> int:
	var tx: = int(floor((x + half) / TILE))
	var tz: = int(floor((z + half) / TILE))
	if tx < 0 or tz < 0 or tx >= _grid or tz >= _grid:
		return -1
	return tz * _grid + tx


static func _color_v(c: Color) -> Vector4:
	return Vector4(c.r, c.g, c.b, c.a)
