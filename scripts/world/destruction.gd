class_name DestructionField
extends RefCounted










































const FIELD_N: = 256


const FIELD_N_BIG: = 512

const CELL_MAX: = 1.2

static var big_field: = not UserArgs.args.has("--nobigfield")










const REACH: = 6.0


const BREACH_AT: = 0.55












static var paged_on: = not UserArgs.args.has("--oldfield")

const TILE: = 32.0
const CELLS: = 64


const MAX_LAYERS: = 2048


const WANT_PAD: = 4.0

var texture: ImageTexture
var half: = 21.0

var side: = FIELD_N

var paged: = false
var page_texture: ImageTexture = null
var cells_texture: Texture2DArray = null
var layers: = 0

var _img: Image
var _cell: = 1.0
var _dirty: = false



var _mats: Array[ShaderMaterial] = []
var _live: = false
var _grid: = 1
var _page: = PackedByteArray()
var _page_img: Image = null
var _page_dirty: = false
var _want: = PackedByteArray()
var _layer_of: = PackedInt32Array()
var _cell_imgs: Array[Image] = []
var _cells_dirty: = {}




func setup(half_extent: float, boxes: Array = [], keep: Array = []) -> void :
	half = maxf(half_extent, 1.0)
	side = FIELD_N
	if big_field and half * 2.0 / float(FIELD_N) > CELL_MAX:
		side = FIELD_N_BIG
	_cell = half * 2.0 / float(side)
	paged = paged_on and big_field and _cell > CELL_MAX
	_live = false
	_dirty = false
	if not paged:
		_img = Image.create(side, side, false, Image.FORMAT_RGBAH)
		_img.fill(Color(0, 0, 0, 0))
		texture = ImageTexture.create_from_image(_img)
		return

	_img = null
	var blank: = Image.create(1, 1, false, Image.FORMAT_RGBAH)
	blank.fill(Color(0, 0, 0, 0))
	texture = ImageTexture.create_from_image(blank)
	_cell = TILE / float(CELLS)
	_grid = maxi(int(ceil(half * 2.0 / TILE)), 1)
	_page = PackedByteArray()
	_page.resize(_grid * _grid * 2)
	_page.fill(0)
	_page_img = Image.create_from_data(_grid, _grid, false, Image.FORMAT_RG8, _page)
	page_texture = ImageTexture.create_from_image(_page_img)
	_page_dirty = false
	_layer_of = PackedInt32Array()
	_layer_of.resize(_grid * _grid)
	_layer_of.fill(-1)
	_want = PackedByteArray()
	_want.resize(_grid * _grid)
	_want.fill(0)
	for b in boxes:
		if not (b is Dictionary) or b.get("dead", false) or not b.get("dress", true) or b.get("edge", false):
			continue
		var c: Vector3 = b["center"]
		var s: Vector3 = b["size"]
		var t0: = _tile_i(c.x - s.x * 0.5 - WANT_PAD)
		var t1: = _tile_i(c.x + s.x * 0.5 + WANT_PAD)
		var u0: = _tile_i(c.z - s.z * 0.5 - WANT_PAD)
		var u1: = _tile_i(c.z + s.z * 0.5 + WANT_PAD)
		for tz in range(u0, u1 + 1):
			for tx in range(t0, t1 + 1):
				_want[tz * _grid + tx] = 1
	for r: Rect2 in keep:
		for tz in range(_tile_i(r.position.y - WANT_PAD), _tile_i(r.end.y + WANT_PAD) + 1):
			for tx in range(_tile_i(r.position.x - WANT_PAD), _tile_i(r.end.x + WANT_PAD) + 1):
				_want[tz * _grid + tx] = 1
	layers = 0
	var want: = 0
	for v in _want:
		want += v
	var blank_l: = _blank_layer()
	var first: Array[Image] = []
	for l in clampi(want, 1, MAX_LAYERS):
		first.append(blank_l)
	_cell_imgs.clear()
	_cell_imgs.resize(first.size())
	cells_texture = Texture2DArray.new()
	cells_texture.create_from_images(first)
	_cells_dirty.clear()


func _blank_layer() -> Image:
	var im: = Image.create(CELLS, CELLS, false, Image.FORMAT_RGBAH)
	im.fill(Color(0, 0, 0, 0))
	return im



func _tile_i(v: float) -> int:
	return clampi(int(floor((v + half) / TILE)), 0, _grid - 1)



func _layer(pi: int) -> int:
	var l: = _layer_of[pi]
	if l >= 0:
		return l
	if _want[pi] == 0 or layers >= _cell_imgs.size():
		return -1
	l = layers
	layers += 1
	_cell_imgs[l] = _blank_layer()
	_layer_of[pi] = l
	_page[pi * 2] = (l + 1) & 255
	_page[pi * 2 + 1] = ((l + 1) >> 8) & 255
	_page_dirty = true
	return l




func bind(mat: ShaderMaterial, core: = false) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("destr_map", texture)
	mat.set_shader_parameter("destr_half", half)
	mat.set_shader_parameter("destr_core", 1.0 if core else 0.0)
	mat.set_shader_parameter("destr_active", 1.0 if _live else 0.0)


	mat.set_shader_parameter("destr_rollover", _rollover)
	_bind_pages(mat)
	_mats.append(mat)



func _bind_pages(mat: ShaderMaterial) -> void :
	mat.set_shader_parameter("destr_paged", 1.0 if paged else 0.0)
	if not paged:
		return
	mat.set_shader_parameter("destr_page", page_texture)
	mat.set_shader_parameter("destr_cells", cells_texture)
	mat.set_shader_parameter("destr_tile", TILE)
	mat.set_shader_parameter("destr_grid", float(_grid))
	mat.set_shader_parameter("destr_cells_n", float(CELLS))





func bind_inert(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("destr_map", texture)
	mat.set_shader_parameter("destr_half", half)
	mat.set_shader_parameter("destr_core", 0.0)
	mat.set_shader_parameter("destr_active", 0.0)
	_bind_pages(mat)



































func damage(at: Vector3, radius: float, power: = 1.0, breach_r: = 0.0, 
		delay: = 0.0, throw: = 1.0) -> void :
	if radius <= 0.0 or (_img == null and not paged):
		return
	if defer:
		_queue.append([0, at, radius, power, breach_r, _now() + maxf(delay, 0.0), throw])
		return
	_do_damage(at, radius, power, breach_r, _now() + maxf(delay, 0.0), throw)


func _do_damage(at: Vector3, radius: float, power: float, breach_r: float, now: float, throw: float) -> void :
	var t0: = Time.get_ticks_usec()
	var r2: = radius * radius
	for w: Array in _windows(at.x - radius, at.z - radius, at.x + radius, at.z + radius):
		var img: Image = w[0]
		var ox: float = w[1]
		var oz: float = w[2]
		for j in range(int(w[5]), int(w[6]) + 1):
			for i in range(int(w[3]), int(w[4]) + 1):
				var wx: = ox + (float(i) + 0.5) * _cell
				var wz: = oz + (float(j) + 0.5) * _cell
				var dx: = wx - at.x
				var dz: = wz - at.z
				var d2: = dx * dx + dz * dz
				if d2 > r2:
					continue




				var d: = sqrt(d2)
				var t: = d / radius
				var s: = clampf(power * (1.0 - t * t) * 1.15, 0.0, 1.0)


				if d > breach_r:
					s = minf(s, BREACH_AT - 0.03)
				if s <= 0.02:
					continue
				var old: = img.get_pixel(i, j)
				if old.g >= s and old.r > 0.0:
					continue
				var dir: = Vector2(dx, dz)
				if dir.length_squared() < 0.0001:
					dir = Vector2(1, 0)


				dir = dir.normalized() * clampf(throw, 0.05, 1.0)
				img.set_pixel(i, j, Color(now, s, dir.x * 0.5 + 0.5, dir.y * 0.5 + 0.5))
				stamp_cells += 1
		_touched(w)
	_dirty = true
	stamp_us += Time.get_ticks_usec() - t0





static var carve_draw: = not UserArgs.args.has("--nocarvedraw")
const CARVE_GROW: = 0.45
const CARVE_END: = 0.1

static var stamp_us: = 0
static var stamp_cells: = 0






static var defer_on: = not UserArgs.args.has("--nofielddefer")
const PUMP_US: = 1500
var defer: = false
var _queue: Array = []
var _qhead: = 0



func pump(budget_us: int) -> bool:
	if _qhead >= _queue.size():
		return false
	var t0: = Time.get_ticks_usec()
	while _qhead < _queue.size():
		var e: Array = _queue[_qhead]
		_qhead += 1
		if int(e[0]) == 0:
			_do_damage(e[1], e[2], e[3], e[4], e[5], e[6])
		else:
			_do_rect(e[1], e[2], e[3], e[4], e[5], e[6])
		if Time.get_ticks_usec() - t0 >= budget_us:
			break
	if _qhead >= _queue.size():
		_queue.clear()
		_qhead = 0
	return true


func pending() -> int:
	return _queue.size() - _qhead



func settle() -> void :
	pump(1 << 30)










func breach_rect(r: Rect2, from: Vector3, throw: = 1.0, wave_reach: = 0.0, wave_span: = 0.0) -> void :
	if not carve_draw or r.size.x <= 0.0 or r.size.y <= 0.0 or (_img == null and not paged):
		return
	if defer:
		_queue.append([1, r, from, throw, wave_reach, wave_span, _now()])
		return
	_do_rect(r, from, throw, wave_reach, wave_span, _now())


func _do_rect(r: Rect2, from: Vector3, throw: float, wave_reach: float, wave_span: float, now: float) -> void :
	var long_x: = r.size.x >= r.size.y
	var g: = r.grow_individual(CARVE_END, CARVE_GROW, CARVE_END, CARVE_GROW) if long_x\
	else r.grow_individual(CARVE_GROW, CARVE_END, CARVE_GROW, CARVE_END)
	var t0: = Time.get_ticks_usec()
	var x1: = g.position.x + g.size.x
	var z1: = g.position.y + g.size.y
	for w: Array in _windows(g.position.x, g.position.y, x1, z1):
		var img: Image = w[0]
		var ox: float = w[1]
		var oz: float = w[2]
		for j in range(int(w[5]), int(w[6]) + 1):
			var cz0: = oz + float(j) * _cell
			if cz0 > z1 or cz0 + _cell < g.position.y:
				continue
			for i in range(int(w[3]), int(w[4]) + 1):
				var cx0: = ox + float(i) * _cell
				if cx0 > x1 or cx0 + _cell < g.position.x:
					continue
				var wx: = cx0 + _cell * 0.5
				var wz: = cz0 + _cell * 0.5
				var at: = now
				if wave_reach > 0.0:
					at += wave_span * clampf(Vector2(wx - from.x, wz - from.z).length() / wave_reach, 0.0, 1.0)
				var old: = img.get_pixel(i, j)
				if old.r > 0.0 and old.g > BREACH_AT and old.r <= at:


					if old.g < 1.0:
						img.set_pixel(i, j, Color(old.r, 1.0, old.b, old.a))
					continue
				var dir: = Vector2(wx - from.x, wz - from.z)
				if dir.length_squared() < 0.0001:
					dir = Vector2(1, 0)
				dir = dir.normalized() * clampf(throw, 0.05, 1.0)
				img.set_pixel(i, j, Color(at, 1.0, dir.x * 0.5 + 0.5, dir.y * 0.5 + 0.5))
				stamp_cells += 1
		_touched(w)
	_dirty = true
	stamp_us += Time.get_ticks_usec() - t0








func damage_ring(at: Vector3, r0: float, r1: float, power: float, when : Callable, 
		throw: = 1.0) -> void :
	if r1 <= r0 or (_img == null and not paged):
		return
	var now: = _now()
	var a2: = r0 * r0
	var b2: = r1 * r1
	for w: Array in _windows(at.x - r1, at.z - r1, at.x + r1, at.z + r1):
		var img: Image = w[0]
		var ox: float = w[1]
		var oz: float = w[2]
		for j in range(int(w[5]), int(w[6]) + 1):
			var wz: = oz + (float(j) + 0.5) * _cell
			var dz: = wz - at.z
			var rest: = b2 - dz * dz
			if rest <= 0.0:
				continue
			for i in range(int(w[3]), int(w[4]) + 1):
				var wx: = ox + (float(i) + 0.5) * _cell
				var dx: = wx - at.x
				var d2: = dx * dx + dz * dz
				if d2 < a2 or d2 > b2:
					continue
				var d: = sqrt(d2)
				var s: = clampf(power, 0.0, 1.0)
				var old: = img.get_pixel(i, j)
				if old.g >= s and old.r > 0.0:
					continue
				var dir: = Vector2(dx, dz)
				if dir.length_squared() < 0.0001:
					dir = Vector2(1, 0)
				dir = dir.normalized() * clampf(throw, 0.05, 1.0)
				img.set_pixel(i, j, Color(now + maxf(float( when .call(d)), 0.0), s, 
					dir.x * 0.5 + 0.5, dir.y * 0.5 + 0.5))
		_touched(w)
	_dirty = true





func _windows(x0: float, z0: float, x1: float, z1: float) -> Array:
	var out: Array = []
	if not paged:
		out.append([_img, - half, - half, 
			_clampi_cell(int(floor((x0 + half) / _cell))), _clampi_cell(int(ceil((x1 + half) / _cell))), 
			_clampi_cell(int(floor((z0 + half) / _cell))), _clampi_cell(int(ceil((z1 + half) / _cell))), -1])
		return out
	if x1 < - half or z1 < - half or x0 > half or z0 > half:
		return out
	for tz in range(_tile_i(z0), _tile_i(z1) + 1):
		for tx in range(_tile_i(x0), _tile_i(x1) + 1):
			var l: = _layer(tz * _grid + tx)
			if l < 0:
				continue
			var ox: = - half + float(tx) * TILE
			var oz: = - half + float(tz) * TILE
			out.append([_cell_imgs[l], ox, oz, 
				clampi(int(floor((x0 - ox) / _cell)), 0, CELLS - 1), clampi(int(ceil((x1 - ox) / _cell)), 0, CELLS - 1), 
				clampi(int(floor((z0 - oz) / _cell)), 0, CELLS - 1), clampi(int(ceil((z1 - oz) / _cell)), 0, CELLS - 1), l])
	return out


func _touched(w: Array) -> void :
	if int(w[7]) >= 0:
		_cells_dirty[int(w[7])] = true




func flush() -> void :
	if not _dirty or texture == null:
		return
	_dirty = false
	if paged:
		for l: int in _cells_dirty:
			cells_texture.update_layer(_cell_imgs[l], l)
		_cells_dirty.clear()
		if _page_dirty:
			_page_dirty = false
			_page_img.set_data(_grid, _grid, false, Image.FORMAT_RG8, _page)
			page_texture.update(_page_img)
	else:
		texture.update(_img)
	if _live:
		return



	_live = true
	for m in _mats:
		m.set_shader_parameter("destr_active", 1.0)




func live() -> bool:
	return _live


































static var _clock: = 0.0



static var _rollover: = 3600.0



static func advance_clock(delta: float) -> void :
	_clock = fposmod(_clock + delta, _rollover)




static func install_clock(host: Node) -> void :
	if host == null or not is_instance_valid(host):
		return
	_rollover = maxf(float(ProjectSettings.get_setting(
		"rendering/limits/time/time_rollover_secs", 3600.0)), 1.0)
	for c in host.get_children():
		if c is Ticker:
			return
	host.add_child(Ticker.new())








class Ticker extends Node:
	func _init() -> void :
		name = "DestructionClock"
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_priority = -1000

	func _process(delta: float) -> void :
		DestructionField.advance_clock(delta)






func _now() -> float:
	return _clock


func _clampi_cell(v: int) -> int:
	return clampi(v, 0, side - 1)




func strength_at(p: Vector2) -> float:
	settle()
	if paged:
		if absf(p.x) > half or absf(p.y) > half:
			return 0.0
		var tx: = _tile_i(p.x)
		var tz: = _tile_i(p.y)
		var l: = _layer_of[tz * _grid + tx]
		if l < 0:
			return 0.0
		var i: = clampi(int(floor((p.x + half - float(tx) * TILE) / _cell)), 0, CELLS - 1)
		var j: = clampi(int(floor((p.y + half - float(tz) * TILE) / _cell)), 0, CELLS - 1)
		return _cell_imgs[l].get_pixel(i, j).g
	if _img == null:
		return 0.0
	var i2: = _clampi_cell(int(floor((p.x + half) / _cell)))
	var j2: = _clampi_cell(int(floor((p.y + half) / _cell)))
	return _img.get_pixel(i2, j2).g


func cell_at(_p: Vector2) -> float:
	return _cell






func stamp_at(p: Vector2, at: Vector3, radius: float, power: float) -> float:
	if radius <= 0.0:
		return 0.0
	var cc: = Vector2.ZERO
	if paged:
		if absf(p.x) > half or absf(p.y) > half:
			return 0.0
		var tx: = _tile_i(p.x)
		var tz: = _tile_i(p.y)
		if _want[tz * _grid + tx] == 0:
			return 0.0
		var ox: = - half + float(tx) * TILE
		var oz: = - half + float(tz) * TILE
		cc = Vector2(ox + (float(clampi(int(floor((p.x - ox) / _cell)), 0, CELLS - 1)) + 0.5) * _cell, 
			oz + (float(clampi(int(floor((p.y - oz) / _cell)), 0, CELLS - 1)) + 0.5) * _cell)
	elif _img != null:
		cc = Vector2( - half + (float(_clampi_cell(int(floor((p.x + half) / _cell)))) + 0.5) * _cell, 
			- half + (float(_clampi_cell(int(floor((p.y + half) / _cell)))) + 0.5) * _cell)
	else:
		return 0.0
	var d: = cc.distance_to(Vector2(at.x, at.z))
	if d > radius:
		return 0.0
	var t: = d / radius
	return clampf(power * (1.0 - t * t) * 1.15, 0.0, 1.0)


func describe() -> String:
	if paged:
		var want: = 0
		for v in _want:
			want += v
		return "pages of %d m, %d cells a side: %d of %d kept for masonry, %d made" % [int(TILE), CELLS, want, 
			_grid * _grid, layers]
	return "one texture %d x %d" % [side, side]
