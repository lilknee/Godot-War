class_name TownPlan
extends RefCounted









































class Road:







	enum Kind{PATH, ALLEY, STREET, AVENUE, HIGHWAY}

	var a: Vector2
	var b: Vector2
	var width: float
	var highway: bool
	var kind: = Kind.STREET







	var link: = -1




	var reach: = 0.0




	var drawn: = true



	var mapped: = true

	func _init(from: Vector2, to: Vector2, w: float, hw: bool, id: = -1, 
			k: = Kind.STREET) -> void :
		a = from
		b = to
		width = w
		highway = hw
		link = id
		kind = Kind.HIGHWAY if hw and k == Kind.STREET else k



class Plot:
	var rect: Rect2
	var front: Vector2
	var town: = 0


	var reach: = 0.0
	var square: = false






	var park: = false






	var storeys: = 0



	var corner: = false





	var church: = false


	var block: = false


	var dress = null


var towns: Array[Vector3] = []
var radius: Array[float] = []
var roads: Array[Road] = []
var plots: Array[Plot] = []

var junctions: Array[Vector2] = []

var highways: = 0

var squares: Array[Vector3] = []



var city: = false



var parks: Array[Rect2] = []

var _rng: = RandomNumberGenerator.new()
var _half: = 84.0


var _town_half: = 84.0


var _small_plots: = false








var avoid: = Callable()




const STREET_W: = 5.8
const HIGHWAY_W: = 8.6










const VERGE: = STREET_W * 0.5 + 1.0







const BLOCK_MIN: = 8.0
const PLOT_MIN: = 10.5
const PLOT_MAX: = 23.0
















const TOWN_R_MAX: = 0.375
const TOWN_R_GROW: = 1.12













const SMALL_PLOT_SHARE: = 0.3






























const AVENUE_W: = HIGHWAY_W





const CITY_STREET_W: = 7.6




const ALLEY_W: = 3.8






const PATH_W: = 2.4





const PAVEMENT_W: = 2.3








const CITY_SETBACK: = 0.4















const CITY_BLOCKS_ACROSS: = 7.0
const CITY_BLOCK_MIN: = 34.0
const CITY_BLOCK_MAX: = 48.0



const CITY_PLOT_MAX: = 34.0
const CITY_PLOT_MIN: = 12.5



const CITY_REACH: = 0.9

const PARK_SHARE: = 0.11





















const CITY_SPAN_MIX: Array[float] = [0.72, 1.0, 1.52, 2.06]
const CITY_SPAN_ODDS: Array[float] = [0.22, 0.62, 0.88, 1.0]








const DOWNTOWN_F: = 0.36

















const GREAT_PARK_MAX: = 0.28

const GREAT_PARK_LONG_MAX: = 0.52


const GREAT_PARK_KEEP: = 26.0






func build(map_seed: int, half: float, town_count: = 3, 
		town_half: = 0.0) -> void :
	_rng.seed = map_seed ^ 28750
	_half = half
	_town_half = town_half if town_half > 0.0 else half
	_small_plots = true
	towns.clear()
	radius.clear()
	highways = 0
	roads.clear()
	plots.clear()
	junctions.clear()
	squares.clear()

	_place_towns(town_count)
	_lay_highways()
	for i in towns.size():
		_lay_town(i)














func build_city(map_seed: int, map_half: float) -> void :
	_rng.seed = map_seed ^ 3095
	_half = map_half
	_town_half = map_half
	_small_plots = false
	city = true
	towns.clear()
	radius.clear()
	highways = 0
	roads.clear()
	plots.clear()
	junctions.clear()
	squares.clear()
	parks.clear()

	var reach: = _half * CITY_REACH





	towns.append(Vector3.ZERO)
	radius.append(reach)

	var xs: = _city_lines(reach)
	var zs: = _city_lines(reach)
	var av_x: = _avenues(xs.size())
	var av_z: = _avenues(zs.size())






	var gp: = _great_park_cells(xs, zs)

	for i in xs.size():
		var w: float = AVENUE_W if av_x.has(i) else CITY_STREET_W
		var k: int = Road.Kind.AVENUE if av_x.has(i) else Road.Kind.STREET
		if _crosses_park(gp, i, true):



			var z0: float = zs[gp.position.y]
			var z1: float = zs[gp.end.y]
			if z0 > - reach + 1.0:
				roads.append(Road.new(Vector2(xs[i], - reach), 
					Vector2(xs[i], z0), w, false, -1, k))
			if z1 < reach - 1.0:
				roads.append(Road.new(Vector2(xs[i], z1), 
					Vector2(xs[i], reach), w, false, -1, k))
		else:
			roads.append(Road.new(Vector2(xs[i], - reach), Vector2(xs[i], reach), 
				w, false, -1, k))
	for j in zs.size():
		var w: float = AVENUE_W if av_z.has(j) else CITY_STREET_W
		var k: int = Road.Kind.AVENUE if av_z.has(j) else Road.Kind.STREET
		if _crosses_park(gp, j, false):
			var x0: float = xs[gp.position.x]
			var x1: float = xs[gp.end.x]
			if x0 > - reach + 1.0:
				roads.append(Road.new(Vector2( - reach, zs[j]), 
					Vector2(x0, zs[j]), w, false, -1, k))
			if x1 < reach - 1.0:
				roads.append(Road.new(Vector2(x1, zs[j]), 
					Vector2(reach, zs[j]), w, false, -1, k))
		else:
			roads.append(Road.new(Vector2( - reach, zs[j]), Vector2(reach, zs[j]), 
				w, false, -1, k))

	for i in xs.size():
		for j in zs.size():




			if _park_junction_gone(gp, i, j):
				continue
			junctions.append(Vector2(xs[i], zs[j]))














	_boulevards(reach)

	_cut_blocks(xs, zs, reach, gp)








func _city_lines(reach: float) -> PackedFloat32Array:
	var space: = _block_size(reach)
	var out: = PackedFloat32Array()
	var at: = - reach
	out.append(at)
	while true:
		at += space * _span_mul(at, reach)



		if at > reach - space * 0.45:
			break
		out.append(at)
	out.append(reach)
	return out



static func _block_size(reach: float) -> float:
	return clampf(reach * 2.0 / CITY_BLOCKS_ACROSS, CITY_BLOCK_MIN, 
		CITY_BLOCK_MAX)







func _span_mul(at: float, reach: float) -> float:
	var r: = _rng.randf()

	if absf(at) < reach * DOWNTOWN_F:
		r = minf(r, CITY_SPAN_ODDS[1] * 0.999)
	for k in CITY_SPAN_ODDS.size():
		if r <= CITY_SPAN_ODDS[k]:
			return CITY_SPAN_MIX[k] * _rng.randf_range(0.93, 1.09)
	return 1.0












func _great_park_cells(xs: PackedFloat32Array, 
		zs: PackedFloat32Array) -> Rect2i:
	var nx: = xs.size() - 1
	var nz: = zs.size() - 1
	if nx < 4 or nz < 4:
		return Rect2i()
	var span_x: float = xs[xs.size() - 1] - xs[0]
	var span_z: float = zs[zs.size() - 1] - zs[0]
	var long_z: bool = _rng.randf() < 0.5









	var want_short: = clampf(maxf(span_x, span_z) * 0.15, 34.0, 58.0)
	var want_long: = clampf(maxf(span_x, span_z) * 0.34, 90.0, 180.0)
	var want_x: float = want_short if long_z else want_long
	var want_z: float = want_long if long_z else want_short




	var cap_x: float = span_x * (GREAT_PARK_MAX if long_z else GREAT_PARK_LONG_MAX)
	var cap_z: float = span_z * (GREAT_PARK_LONG_MAX if long_z else GREAT_PARK_MAX)




	var best: = Rect2i()
	var best_score: = - INF
	for guard in 18:
		var i0: = _rng.randi_range(1, maxi(1, nx - 2))
		var j0: = _rng.randi_range(1, maxi(1, nz - 2))
		var wi: = _grow_to(xs, i0, nx - 1, want_x, cap_x)
		var hj: = _grow_to(zs, j0, nz - 1, want_z, cap_z)
		if wi < 1 or hj < 1 or wi * hj < 2:
			continue
		var rect: = Rect2(xs[i0], zs[j0], xs[i0 + wi] - xs[i0], 
			zs[j0 + hj] - zs[j0])
		if rect.size.x < want_short * 0.7 or rect.size.y < want_short * 0.7:
			continue






		if rect.grow(GREAT_PARK_KEEP).has_point(Vector2.ZERO):
			continue



		var off: float = rect.get_center().length() / maxf(span_x, span_z)
		var score: float = rect.get_area() - absf(off - 0.26) * 40000.0
		if score > best_score:
			best_score = score
			best = Rect2i(i0, j0, wi, hj)
	return best







static func _grow_to(lines: PackedFloat32Array, at: int, last: int, 
		want: float, cap: float) -> int:
	var n: = 0
	while at + n < last:
		var reach_m: float = lines[at + n + 1] - lines[at]
		if reach_m > cap:
			break
		n += 1
		if reach_m >= want:
			break
	if n > 0 and lines[at + n] - lines[at] > cap:
		n -= 1
	return n







func _crosses_park(gp: Rect2i, index: int, vertical: bool) -> bool:
	if gp.size.x <= 0:
		return false
	var lo: int = gp.position.x if vertical else gp.position.y
	var hi: int = gp.end.x if vertical else gp.end.y
	return index > lo and index < hi



func _park_junction_gone(gp: Rect2i, i: int, j: int) -> bool:
	if gp.size.x <= 0:
		return false
	var in_i: bool = i >= gp.position.x and i <= gp.end.x
	var in_j: bool = j >= gp.position.y and j <= gp.end.y
	return (_crosses_park(gp, i, true) and in_j) or (_crosses_park(gp, j, false) and in_i)



func _park_cell(gp: Rect2i, i: int, j: int) -> bool:
	if gp.size.x <= 0:
		return false
	return i >= gp.position.x and i < gp.end.x and j >= gp.position.y and j < gp.end.y








func _avenues(n: int) -> Dictionary:
	var out: = {}
	if n < 3:
		return out
	var mid: = int(round(float(n - 1) * 0.5))
	var k: = mid % 3
	while k < n:


		if k > 0 and k < n - 1:
			out[k] = true
		k += 3
	return out








func _boulevards(reach: float) -> void :
	var n: = 1 if _rng.randf() < 0.55 else 2
	for i in n:
		var t0: = _rng.randf_range(-0.7, 0.7) * reach
		var t1: = _rng.randf_range(-0.7, 0.7) * reach
		var from: Vector2
		var to: Vector2
		if (i + int(_rng.randf() * 2.0)) % 2 == 0:
			from = Vector2( - reach, t0)
			to = Vector2(reach, t1)
		else:
			from = Vector2(t0, - reach)
			to = Vector2(t1, reach)
		_curve(from, to, AVENUE_W, false, -1, Road.Kind.AVENUE)







func _cut_blocks(xs: PackedFloat32Array, zs: PackedFloat32Array, 
		reach: float, gp: = Rect2i()) -> void :




	_great_park(xs, zs, reach, gp)
	var blocks: Array[Rect2] = []
	for j in zs.size() - 1:
		for i in xs.size() - 1:
			if _park_cell(gp, i, j):
				continue
			var v_x: = _verge_at(xs[i], xs[i + 1], true)
			var v_z: = _verge_at(zs[j], zs[j + 1], false)
			var x0: float = xs[i] + v_x.x
			var x1: float = xs[i + 1] - v_x.y
			var z0: float = zs[j] + v_z.x
			var z1: float = zs[j + 1] - v_z.y
			if x1 - x0 < BLOCK_MIN or z1 - z0 < BLOCK_MIN:
				continue
			blocks.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	if blocks.is_empty():
		squares.append(Vector3.ZERO)
		return





	var best: = 0
	var best_d: = INF
	for k in blocks.size():
		var d: float = blocks[k].get_center().length_squared()
		if d < best_d:
			best_d = d
			best = k
	var sq: Vector2 = blocks[best].get_center()
	squares.append(Vector3(sq.x, 0.0, sq.y))

	for k in blocks.size():
		var block: Rect2 = blocks[k]
		var mid: = block.get_center()
		var reach_f: = clampf(mid.length() / maxf(reach, 1.0), 0.0, 1.4)

		if k == best:
			var pl: = Plot.new()
			pl.rect = block
			pl.front = Vector2.RIGHT
			pl.square = true
			plots.append(pl)
			continue









		if _rng.randf() < PARK_SHARE * clampf(0.65 + reach_f * 0.5, 0.5, 1.25):
			var pk: = Plot.new()
			pk.rect = block
			pk.front = Vector2.RIGHT
			pk.park = true
			pk.reach = reach_f
			plots.append(pk)
			parks.append(block)
			_park_paths(block)
			continue

		var pieces: Array[Rect2] = []











		var max_plot: = clampf(CITY_PLOT_MAX * (1.35 - reach_f * 0.85), 
			PLOT_MIN * 1.15, CITY_PLOT_MAX * 1.4)
		_subdivide_city(block, pieces, max_plot)
		for piece in pieces:
			var pl: = Plot.new()
			pl.rect = piece
			pl.front = _frontage(piece, block)
			pl.reach = clampf(piece.get_center().length() / maxf(reach, 1.0), 
				0.0, 1.4)
			pl.corner = _is_corner(piece, block)
			pl.storeys = _storeys(pl.reach, piece)
			plots.append(pl)









func _great_park(xs: PackedFloat32Array, zs: PackedFloat32Array, reach: float, 
		gp: Rect2i) -> void :
	if gp.size.x <= 0:
		return
	var i0: int = gp.position.x
	var j0: int = gp.position.y
	var i1: int = gp.end.x
	var j1: int = gp.end.y



	var v_x: = _verge_at(xs[i0], xs[i1], true)
	var v_z: = _verge_at(zs[j0], zs[j1], false)
	var x0: float = xs[i0] + v_x.x
	var x1: float = xs[i1] - v_x.y
	var z0: float = zs[j0] + v_z.x
	var z1: float = zs[j1] - v_z.y
	if x1 - x0 < BLOCK_MIN or z1 - z0 < BLOCK_MIN:
		return
	var rect: = Rect2(x0, z0, x1 - x0, z1 - z0)
	var pk: = Plot.new()
	pk.rect = rect
	pk.front = Vector2.RIGHT
	pk.park = true
	pk.reach = clampf(rect.get_center().length() / maxf(reach, 1.0), 0.0, 1.4)
	plots.append(pk)
	parks.append(rect)
	_park_paths(rect)








func _verge_at(line_a: float, line_b: float, vertical: bool) -> Vector2:
	return Vector2(_verge_for(_width_at(line_a, vertical)), 
		_verge_for(_width_at(line_b, vertical)))















func _width_at(line: float, vertical: bool) -> float:
	var best: = CITY_STREET_W
	for r in roads:
		if r.kind == Road.Kind.ALLEY:
			continue
		if vertical:
			if absf(r.a.x - r.b.x) < 0.01 and absf(r.a.x - line) < 0.01:
				best = maxf(best, r.width)
		elif absf(r.a.y - r.b.y) < 0.01 and absf(r.a.y - line) < 0.01:
			best = maxf(best, r.width)
	return best











static func _verge_for(w: float) -> float:
	return w * 0.5 + PAVEMENT_W * w / AVENUE_W + CITY_SETBACK









func _subdivide_city(block: Rect2, out: Array[Rect2], max_side: float) -> void :
	var deep: bool = minf(block.size.x, block.size.y) >= CITY_PLOT_MIN * 2.0 + ALLEY_W + 2.0
	if deep and _rng.randf() < 0.62:
		var along_x: bool = block.size.y >= block.size.x
		var half_w: float = ALLEY_W * 0.5 + 1.0
		if along_x:
			var cut: float = block.size.y * _rng.randf_range(0.42, 0.58)
			roads.append(Road.new(
				Vector2(block.position.x, block.position.y + cut), 
				Vector2(block.end.x, block.position.y + cut), 
				ALLEY_W, false, -1, Road.Kind.ALLEY))
			_subdivide(Rect2(block.position, 
				Vector2(block.size.x, cut - half_w)), out, max_side)
			_subdivide(Rect2(block.position + Vector2(0.0, cut + half_w), 
				Vector2(block.size.x, block.size.y - cut - half_w)), out, max_side)
		else:
			var cut: float = block.size.x * _rng.randf_range(0.42, 0.58)
			roads.append(Road.new(
				Vector2(block.position.x + cut, block.position.y), 
				Vector2(block.position.x + cut, block.end.y), 
				ALLEY_W, false, -1, Road.Kind.ALLEY))
			_subdivide(Rect2(block.position, 
				Vector2(cut - half_w, block.size.y)), out, max_side)
			_subdivide(Rect2(block.position + Vector2(cut + half_w, 0.0), 
				Vector2(block.size.x - cut - half_w, block.size.y)), out, max_side)
		return
	_subdivide(block, out, max_side)













func _park_paths(block: Rect2) -> void :
	var mid: = block.get_center()
	var inset: = block.grow(-1.6)
	if inset.size.x < 4.0 or inset.size.y < 4.0:
		return
	roads.append(Road.new(Vector2(inset.position.x, mid.y), 
		Vector2(inset.end.x, mid.y), PATH_W, false, -1, Road.Kind.PATH))
	roads.append(Road.new(Vector2(mid.x, inset.position.y), 
		Vector2(mid.x, inset.end.y), PATH_W, false, -1, Road.Kind.PATH))
	if _rng.randf() < 0.7:


		var flip: bool = _rng.randf() < 0.5
		var a: = Vector2(inset.position.x, inset.end.y if flip else inset.position.y)
		var b: = Vector2(inset.end.x, inset.position.y if flip else inset.end.y)
		_curve(a, b, PATH_W, false, -1, Road.Kind.PATH)








	var long_z: bool = inset.size.y >= inset.size.x
	var span: float = maxf(inset.size.x, inset.size.y)
	var extra: = clampi(int(span / 52.0) - 1, 0, 3)
	for e in extra:
		var f: float = 0.18 + 0.64 * (float(e) + 0.5) / float(extra)

		if absf(f - 0.5) < 0.09:
			continue
		if long_z:
			var z: float = lerpf(inset.position.y, inset.end.y, f)
			roads.append(Road.new(Vector2(inset.position.x, z), 
				Vector2(inset.end.x, z), PATH_W, false, -1, Road.Kind.PATH))
		else:
			var x: float = lerpf(inset.position.x, inset.end.x, f)
			roads.append(Road.new(Vector2(x, inset.position.y), 
				Vector2(x, inset.end.y), PATH_W, false, -1, Road.Kind.PATH))



func _is_corner(plot: Rect2, block: Rect2) -> bool:
	var e: = 0.35
	var on_x: bool = plot.position.x - block.position.x < e or block.end.x - plot.end.x < e
	var on_z: bool = plot.position.y - block.position.y < e or block.end.y - plot.end.y < e
	return on_x and on_z










func _storeys(reach_f: float, plot: Rect2) -> int:
	var thin: float = minf(plot.size.x, plot.size.y)
	var want: = 1
	if reach_f < 0.3:
		want = 3
	elif reach_f < 0.58:
		want = 2
	elif _rng.randf() < 0.3:
		want = 2
	if thin < 13.0:
		want = mini(want, 1)
	elif thin < 18.0:
		want = mini(want, 2)
	return want












func _place_towns(count: int) -> void :





	if count == 1:
		towns.append(Vector3.ZERO)
		radius.append(minf(_town_half * TOWN_R_MAX * TOWN_R_GROW, _half - 11.0))
		return
	var n: = maxi(count, 2)
	var phase: = _rng.randf() * TAU
	var reach: = _half * 0.54
	for i in n:
		var a: = phase + TAU * float(i) / float(n)





		var want_r: float = minf(_town_half * TOWN_R_MAX * TOWN_R_GROW, 
			_half - reach - 11.0)
		var here: = _dry_town(a, reach, want_r)
		towns.append(Vector3(here.x, 0.0, here.y))











		var gap: = reach * 2.0 * sin(PI / float(n))











		var town_r: = _town_half * TOWN_R_MAX * TOWN_R_GROW









		radius.append(minf(minf(town_r, gap * 0.42), _half - reach - 11.0))










func _dry_town(a: float, reach: float, r: float) -> Vector2:
	var want: = Vector2(cos(a) * reach, sin(a) * reach)
	if not avoid.is_valid() or avoid.call(want, r):
		return want
	for ring in 3:
		var rr: float = reach * (1.0 - 0.16 * float(ring))
		for k in 48:
			var d: = float((k + 1) / 2) * 0.075 * (1.0 if k % 2 == 0 else -1.0)
			var p: = Vector2(cos(a + d) * rr, sin(a + d) * rr)
			if avoid.call(p, r):
				return p
	return want
















func try_link_road(from: Vector2, to: Vector2, w: float, ok: Callable, 
		first: = -1) -> bool:
	var before: = roads.size()
	var id: = first if first >= 0 else highways
	_curve(from, to, w, true, id, Road.Kind.HIGHWAY)

	if roads.size() == before:
		return false
	for k in range(before, roads.size()):
		if not ok.call(roads[k].a, roads[k].b):
			roads.resize(before)
			return false
	if first < 0:
		highways += 1
	return true






func _lay_highways() -> void :
	for i in towns.size():
		for j in range(i + 1, towns.size()):
			_curve(Vector2(towns[i].x, towns[i].z), Vector2(towns[j].x, towns[j].z), 
				HIGHWAY_W, true, highways)
			highways += 1









func _curve(from: Vector2, to: Vector2, w: float, highway: bool, id: = -1, 
		kind_v: = Road.Kind.STREET) -> void :
	var d: = to - from
	var len: = d.length()
	if len < 4.0:
		return
	var n: = Vector2( - d.y, d.x) / len
	var steps: = maxi(3, int(len / 26.0))
	var sway: = _rng.randf_range(-1.0, 1.0) * minf(len * 0.13, 17.0)
	var sway2: = _rng.randf_range(-1.0, 1.0) * minf(len * 0.07, 9.0)
	var prev: = from
	for k in range(1, steps + 1):
		var t: = float(k) / float(steps)
		var bow: = sin(t * PI) * sway + sin(t * TAU) * sway2
		var p: = from + d * t + n * bow
		roads.append(Road.new(prev, p, w, highway, id, kind_v))
		prev = p




func _lay_town(idx: int) -> void :
	var c: = towns[idx]
	var r: float = radius[idx]
	var cx: = c.x
	var cz: = c.z
	var plot_start: = plots.size()

















	var rings: = 1 if _rng.randf() < 0.34 else 2
	var space_x: = r / (rings + _rng.randf_range(0.06, 0.32))
	var space_z: = r / (rings + _rng.randf_range(0.06, 0.32))
	var off_x: = _rng.randf_range(-0.5, 0.5) * space_x
	var off_z: = _rng.randf_range(-0.5, 0.5) * space_z

	var xs: = _grid_lines(cx, r, space_x, off_x)
	var zs: = _grid_lines(cz, r, space_z, off_z)
	if xs.size() < 2 or zs.size() < 2:

		xs = PackedFloat32Array([cx - r * 0.5, cx + r * 0.5])
		zs = PackedFloat32Array([cz - r * 0.5, cz + r * 0.5])

	for x in xs:
		var chord: = sqrt(maxf(r * r - (x - cx) * (x - cx), 0.0))
		if chord < 7.0:
			continue
		roads.append(Road.new(Vector2(x, cz - chord), Vector2(x, cz + chord), 
			STREET_W, false))
	for z in zs:
		var chord: = sqrt(maxf(r * r - (z - cz) * (z - cz), 0.0))
		if chord < 7.0:
			continue
		roads.append(Road.new(Vector2(cx - chord, z), Vector2(cx + chord, z), 
			STREET_W, false))

	for x in xs:
		for z in zs:
			if Vector2(x - cx, z - cz).length() < r * 0.95:
				junctions.append(Vector2(x, z))


	var blocks: Array[Rect2] = []
	for j in zs.size() - 1:
		for i in xs.size() - 1:
			var x0: float = xs[i] + VERGE
			var x1: float = xs[i + 1] - VERGE
			var z0: float = zs[j] + VERGE
			var z1: float = zs[j + 1] - VERGE





			if x1 - x0 < BLOCK_MIN or z1 - z0 < BLOCK_MIN:
				continue
			var rect: = Rect2(x0, z0, x1 - x0, z1 - z0)
			var mid: = rect.get_center()
			if Vector2(mid.x - cx, mid.y - cz).length() > r * 1.02:
				continue
			blocks.append(rect)
	if blocks.is_empty():
		squares.append(c)
		return






	var best: = 0
	var best_d: = INF
	for k in blocks.size():
		var mid: Vector2 = blocks[k].get_center()
		var d: = Vector2(mid.x - cx, mid.y - cz).length_squared()
		if d < best_d:
			best_d = d
			best = k
	var sq: Vector2 = blocks[best].get_center()
	squares.append(Vector3(sq.x, 0.0, sq.y))










	var block_side: = (space_x + space_z) * 0.5 - VERGE * 2.0
	var max_plot: = clampf(block_side * _rng.randf_range(0.5, 1.06), 
		PLOT_MIN * 1.25, PLOT_MAX * 1.5)
	for k in blocks.size():
		var block: Rect2 = blocks[k]
		if k == best:
			var p: = Plot.new()
			p.rect = block
			p.front = Vector2.RIGHT
			p.town = idx
			p.square = true
			plots.append(p)
			continue
		var pieces: Array[Rect2] = []
		_subdivide(block, pieces, max_plot)
		for piece in pieces:
			var p: = Plot.new()
			p.rect = piece
			p.front = _frontage(piece, block)
			p.town = idx
			var mid: = piece.get_center()
			p.reach = clampf(Vector2(mid.x - cx, mid.y - cz).length() / maxf(r, 1.0), 
				0.0, 1.4)
			plots.append(p)





	var church_plot: = -1
	var church_d: = INF
	for i in range(plot_start, plots.size()):
		var candidate: Plot = plots[i]
		if candidate.square or candidate.rect.size.x < 12.6\
		or candidate.rect.size.y < 11.6:
			continue
		if not rect_clear_of_roads(candidate.rect.grow(-1.3), 0.55):
			continue
		var d: = candidate.rect.get_center().distance_squared_to(sq)
		if d < church_d:
			church_d = d
			church_plot = i
	if church_plot >= 0:
		plots[church_plot].church = true









func _grid_lines(centre: float, r: float, space: float, offset: float) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	var n: = int(floor(r / space))
	var count: = n * 2
	if count < 1:
		return out
	var spans: = PackedFloat32Array()
	var total: = 0.0
	for k in count:


		var w: = _rng.randf_range(0.72, 1.34)

		if k > 0 and absf(w - spans[k - 1]) < 0.08:
			w = clampf(w + (0.16 if _rng.randf() < 0.5 else -0.16), 0.72, 1.34)
		spans.append(w)
		total += w
	var scale: = float(count) * space / maxf(total, 0.001)
	var at: = centre + offset - float(count) * space * 0.5
	out.append(at)
	for w in spans:
		at += w * scale
		out.append(at)
	return out








func _subdivide(rect: Rect2, out: Array[Rect2], max_side: float) -> void :
	var along_x: bool = rect.size.x >= rect.size.y
	var span: float = rect.size.x if along_x else rect.size.y
	if span <= max_side:








		if not _small_plots or span < PLOT_MIN * 2.0 + 1.6\
		or _rng.randf() >= SMALL_PLOT_SHARE:
			out.append(rect)
			return
	var cut: = span * _rng.randf_range(0.4, 0.6)
	if cut < PLOT_MIN or span - cut < PLOT_MIN:
		out.append(rect)
		return
	if along_x:
		_subdivide(Rect2(rect.position, Vector2(cut, rect.size.y)), out, max_side)
		_subdivide(Rect2(rect.position + Vector2(cut, 0.0), 
			Vector2(span - cut, rect.size.y)), out, max_side)
	else:
		_subdivide(Rect2(rect.position, Vector2(rect.size.x, cut)), out, max_side)
		_subdivide(Rect2(rect.position + Vector2(0.0, cut), 
			Vector2(rect.size.x, span - cut)), out, max_side)









func _frontage(plot: Rect2, block: Rect2) -> Vector2:
	var west: = plot.position.x - block.position.x
	var east: = block.end.x - plot.end.x
	var north: = plot.position.y - block.position.y
	var south: = block.end.y - plot.end.y
	var best: = west
	var dir: = Vector2.LEFT
	if east < best:
		best = east
		dir = Vector2.RIGHT
	if north < best:
		best = north
		dir = Vector2(0.0, -1.0)
	if south < best:
		best = south
		dir = Vector2(0.0, 1.0)
	return dir





var farm: FarmPlan = null








var _road_grid: = {}
var _road_indexed: = 0
var _road_max_w: = 0.0
const ROAD_GRID_M: = 32.0









func build_farmland(map_seed: int, map_half: float, style_v: int, data_only: = false) -> void :
	_half = map_half
	_town_half = map_half
	_small_plots = false
	city = false
	towns.clear()
	radius.clear()
	highways = 0
	roads.clear()
	plots.clear()
	junctions.clear()
	squares.clear()
	parks.clear()
	farm = FarmPlan.new()
	farm.no_textures = data_only
	farm.generate(map_seed, map_half, style_v)
	roads.assign(farm.roads)
	junctions.assign(farm.junctions)
	squares.assign(farm.squares)
	_index_roads()








func build_village(map_seed: int, map_half: float, style_v: int) -> void :
	_half = map_half
	_town_half = map_half
	_small_plots = false
	city = false
	towns.clear()
	radius.clear()
	highways = 0
	roads.clear()
	plots.clear()
	junctions.clear()
	squares.clear()
	parks.clear()
	var v: = VillagePlan.new()
	v.generate(map_seed, map_half, style_v)
	farm = v
	roads.assign(v.roads)
	junctions.assign(v.village_junctions)
	squares.assign(v.squares)
	plots.assign(v.plots)
	towns.append(Vector3(v.centre.x, 0.0, v.centre.y))
	radius.append(v.radius)
	highways = v.outs.size()
	_index_roads()






func adopt_from(job: Callable) -> void :
	adopt(job.call() as FarmPlan)


func adopt(fp: FarmPlan) -> void :
	_half = fp.half
	_town_half = fp.half
	_small_plots = false
	city = false
	towns.clear()
	radius.clear()
	highways = 0
	roads.clear()
	plots.clear()
	junctions.clear()
	squares.clear()
	parks.clear()
	farm = fp
	roads.assign(fp.roads)
	squares.assign(fp.squares)
	if fp is VillagePlan:
		var v: = fp as VillagePlan
		junctions.assign(v.village_junctions)
		plots.assign(v.plots)
		towns.append(Vector3(v.centre.x, 0.0, v.centre.y))
		radius.append(v.radius)
		highways = v.outs.size()
	else:
		junctions.assign(fp.junctions)
	_index_roads()




var villages: VillagesPlan = null








func build_villages(map_seed: int, map_half: float, team_count: = 2) -> void :
	_half = map_half
	_town_half = map_half
	_small_plots = false
	city = false
	towns.clear()
	radius.clear()
	highways = 0
	roads.clear()
	plots.clear()
	junctions.clear()
	squares.clear()
	parks.clear()
	farm = null
	var v: = VillagesPlan.new()
	v.generate(map_seed, map_half, team_count)
	villages = v
	roads.assign(v.roads)
	junctions.assign(v.junctions)
	highways = v.links
	for s in v.sites:
		towns.append(Vector3(s.centre.x, 0.0, s.centre.y))
		radius.append(s.radius)
		var sq: = s.square_centre()
		squares.append(Vector3(sq.x, 0.0, sq.y))
		var p: = Plot.new()
		p.rect = s.square
		p.front = Vector2.RIGHT
		p.town = s.index
		p.square = true
		plots.append(p)
	for c in v.compounds:
		var p: = Plot.new()
		p.rect = c.rect
		p.front = c.front
		p.town = c.site
		p.reach = c.reach
		p.storeys = c.storeys
		plots.append(p)
	_index_roads()


func _index_roads() -> void :
	_road_grid.clear()
	_road_max_w = 0.0
	for i in roads.size():
		var r: Road = roads[i]
		_road_max_w = maxf(_road_max_w, r.width)
		var lo: = Vector2i(floori(minf(r.a.x, r.b.x) / ROAD_GRID_M), 
			floori(minf(r.a.y, r.b.y) / ROAD_GRID_M))
		var hi: = Vector2i(floori(maxf(r.a.x, r.b.x) / ROAD_GRID_M), 
			floori(maxf(r.a.y, r.b.y) / ROAD_GRID_M))
		for cz in range(lo.y, hi.y + 1):
			for cx in range(lo.x, hi.x + 1):
				var c: = Vector2i(cx, cz)
				var ids: PackedInt32Array = _road_grid.get(c, PackedInt32Array())
				ids.append(i)
				_road_grid[c] = ids
	_road_indexed = roads.size()


func _indexed() -> bool:
	return _road_indexed > 0 and roads.size() >= _road_indexed





func distance_to_road(p: Vector2) -> float:
	var best: = INF
	if _indexed():



		var c: = Vector2i(floori(p.x / ROAD_GRID_M), floori(p.y / ROAD_GRID_M))
		for ring in 64:
			for cz in range(c.y - ring, c.y + ring + 1):
				for cx in range(c.x - ring, c.x + ring + 1):
					if maxi(absi(cx - c.x), absi(cz - c.y)) != ring:
						continue
					for i in _road_grid.get(Vector2i(cx, cz), PackedInt32Array()):
						var r: Road = roads[i]
						best = minf(best, _seg_distance(p, r.a, r.b))
			if best <= float(ring) * ROAD_GRID_M:
				break
		for i in range(_road_indexed, roads.size()):
			var r: Road = roads[i]
			best = minf(best, _seg_distance(p, r.a, r.b))
		return best
	for r in roads:
		best = minf(best, _seg_distance(p, r.a, r.b))
	return best















var _batch_on: = false
var _batch_grid: = {}
var _batch_max_w: = 0.0
var _batch_n: = -1
var _batch_hash: = 0


func batch_begin() -> void :
	var h: = roads.hash()
	if roads.size() != _batch_n or h != _batch_hash:
		_batch_grid.clear()
		_batch_max_w = 0.0
		for i in roads.size():
			var r: Road = roads[i]
			_batch_max_w = maxf(_batch_max_w, r.width)
			var lo: = Vector2i(floori(minf(r.a.x, r.b.x) / ROAD_GRID_M), 
				floori(minf(r.a.y, r.b.y) / ROAD_GRID_M))
			var hi: = Vector2i(floori(maxf(r.a.x, r.b.x) / ROAD_GRID_M), 
				floori(maxf(r.a.y, r.b.y) / ROAD_GRID_M))
			for cz in range(lo.y, hi.y + 1):
				for cx in range(lo.x, hi.x + 1):
					var c: = Vector2i(cx, cz)
					var ids: PackedInt32Array = _batch_grid.get(c, PackedInt32Array())
					ids.append(i)
					_batch_grid[c] = ids
		_batch_n = roads.size()
		_batch_hash = h
	_batch_on = true


func batch_end() -> void :
	_batch_on = false



func _batch_near(box: Rect2) -> PackedInt32Array:
	var lo: = Vector2i(floori(box.position.x / ROAD_GRID_M), floori(box.position.y / ROAD_GRID_M))
	var hi: = Vector2i(floori(box.end.x / ROAD_GRID_M), floori(box.end.y / ROAD_GRID_M))
	var out: = PackedInt32Array()
	for cz in range(lo.y, hi.y + 1):
		for cx in range(lo.x, hi.x + 1):
			out.append_array(_batch_grid.get(Vector2i(cx, cz), PackedInt32Array()))
	if out.size() > 1:
		out.sort()
		var w: = 1
		for k in range(1, out.size()):
			if out[k] != out[w - 1]:
				out[w] = out[k]
				w += 1
		out.resize(w)
	return out





func off_road(p: Vector2, pad: float, first: = 0) -> bool:
	if _batch_on:


		var reach: = _batch_max_w * 0.5 + maxf(pad, 0.0)
		var lo: = Vector2i(floori((p.x - reach) / ROAD_GRID_M), 
			floori((p.y - reach) / ROAD_GRID_M))
		var hi: = Vector2i(floori((p.x + reach) / ROAD_GRID_M), 
			floori((p.y + reach) / ROAD_GRID_M))
		for cz in range(lo.y, hi.y + 1):
			for cx in range(lo.x, hi.x + 1):
				for i in _batch_grid.get(Vector2i(cx, cz), PackedInt32Array()):
					if i < first:
						continue
					var r: Road = roads[i]
					if _seg_distance(p, r.a, r.b) < r.width * 0.5 + pad:
						return false
		return true
	if first > 0:
		for i in range(first, roads.size()):
			var r: Road = roads[i]
			if _seg_distance(p, r.a, r.b) < r.width * 0.5 + pad:
				return false
		return true
	if _indexed():


		var reach: = _road_max_w * 0.5 + maxf(pad, 0.0)
		var lo: = Vector2i(floori((p.x - reach) / ROAD_GRID_M), 
			floori((p.y - reach) / ROAD_GRID_M))
		var hi: = Vector2i(floori((p.x + reach) / ROAD_GRID_M), 
			floori((p.y + reach) / ROAD_GRID_M))
		for cz in range(lo.y, hi.y + 1):
			for cx in range(lo.x, hi.x + 1):
				for i in _road_grid.get(Vector2i(cx, cz), PackedInt32Array()):
					var r: Road = roads[i]
					if _seg_distance(p, r.a, r.b) < r.width * 0.5 + pad:
						return false
		for i in range(_road_indexed, roads.size()):
			var r: Road = roads[i]
			if _seg_distance(p, r.a, r.b) < r.width * 0.5 + pad:
				return false
		return true
	for r in roads:
		if _seg_distance(p, r.a, r.b) < r.width * 0.5 + pad:
			return false
	return true
















func rect_clear_of_roads(rect: Rect2, pad: float, first: = 0) -> bool:
	if _batch_on:


		for i in _batch_near(rect.grow(_batch_max_w * 0.5 + maxf(pad, 0.0))):
			if i >= first and _road_in_rect(roads[i], rect, pad):
				return false
		return true
	for i in range(first, roads.size()):
		if _road_in_rect(roads[i], rect, pad):
			return false
	return true


static func _road_in_rect(r: Road, rect: Rect2, pad: float) -> bool:
	var lim: float = r.width * 0.5 + pad
	var grown: = rect.grow(lim)
	var d: Vector2 = r.b - r.a
	var len: = d.length()
	var steps: = maxi(1, int(ceil(len / maxf(lim, 0.5))))
	for k in range(steps + 1):
		if grown.has_point(r.a + d * (float(k) / float(steps))):
			return true
	return false









func highway_point(link: int, t: float) -> Vector3:
	var total: = 0.0
	for r in roads:
		if r.link == link:
			total += r.a.distance_to(r.b)
	if total <= 0.0:
		return Vector3.INF
	var want: = total * clampf(t, 0.0, 1.0)
	var run: = 0.0
	for r in roads:
		if r.link != link:
			continue
		var l: = r.a.distance_to(r.b)
		if run + l >= want:
			var p: Vector2 = r.a.lerp(r.b, (want - run) / maxf(l, 1e-05))
			return Vector3(p.x, 0.0, p.y)
		run += l
	return Vector3.INF



func town_at(p: Vector2) -> int:
	for i in towns.size():
		if Vector2(p.x - towns[i].x, p.y - towns[i].z).length() < radius[i]:
			return i
	return -1


static func _seg_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return p.distance_to(a)
	var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func summary() -> String:
	var built: = 0
	for p in plots:
		if not p.square:
			built += 1
	if city:
		return "city: %d roads, %d plots, %d parks" % [roads.size(), built, 
			parks.size()]
	return "%d towns, %d roads, %d plots" % [towns.size(), roads.size(), built]
