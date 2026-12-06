class_name FrontNature
extends RefCounted













































const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")


const DICE: = 39550

const ROAD_STEP: = 12.0

const BINS: = 32



class Wood:
	var id: = 0
	var centre: = Vector2.ZERO

	var blobs: Array = []
	var rect: = Rect2()

	var thick: = 0.5

	var seed: = 0


	func gap(p: Vector2) -> float:
		var best: = INF
		for b: Array in blobs:
			var c: Vector2 = b[0]
			var r: PackedFloat32Array = b[1]
			var d: = p - c
			var f: = (d.angle() + PI) / TAU * float(BINS) - 0.5
			var i0: = int(floor(f))
			var a: = f - float(i0)
			var reach: = lerpf(r[posmod(i0, BINS)], r[posmod(i0 + 1, BINS)], a)
			best = minf(best, d.length() - reach)
		return best


	func outlines() -> Array[PackedVector2Array]:
		var out: Array[PackedVector2Array] = []
		for b: Array in blobs:
			var c: Vector2 = b[0]
			var r: PackedFloat32Array = b[1]
			var poly: = PackedVector2Array()
			for i in BINS:
				var th: = - PI + TAU * (float(i) + 0.5) / float(BINS)
				poly.append(c + Vector2.from_angle(th) * r[i])
			out.append(poly)
		return out


var seed: = 0
var extent: = Vector2.ZERO

var scales: = PackedFloat32Array([1500.0, 560.0, 180.0])
var weights: = PackedFloat32Array([0.5, 0.32, 0.18])
var contrast: = 2.4
var bias: = 0.0
var _grids: Array[PackedFloat32Array] = []
var _gw: = PackedInt32Array()

const RIVER_CELL: = 80.0
var river_boost: = 0.22
var river_reach: = 220.0
var _river: = PackedFloat32Array()
var _rw: = 0
var _rh: = 0


var fizzle: = Vector2(0.1, 0.46)

var open_under: = 0.09
var woods: Array[Wood] = []
var _woods_of: = {}

var towns: Array[Dictionary] = []


var lowlands: Array = []
var _town_of: = {}
var roads: Array[PackedVector2Array] = []
var _road_rects: Array[Rect2] = []

var town_park: = true
var wood_spacing: = 8.5
var wood_trees_max: = 900
var dials: = {}


var _east_fade: = false


var _east_patches: = {}




func generate(front: CampaignFront, d: Dictionary) -> void :
	dials = d
	seed = front.seed
	extent = front.extent()
	if d.has("scales"):
		scales = PackedFloat32Array(d.scales)
	if d.has("weights"):
		weights = PackedFloat32Array(d.weights)
	contrast = float(d.get("contrast", contrast))
	bias = float(d.get("bias", bias))
	river_boost = float(d.get("river_boost", river_boost))
	river_reach = float(d.get("river_reach", river_reach))
	if d.has("fizzle"):
		fizzle = Vector2(float(d.fizzle[0]), float(d.fizzle[1]))
	open_under = float(d.get("open_under", open_under))
	town_park = bool(d.get("town_park", town_park))
	wood_spacing = float(d.get("wood_spacing", wood_spacing))
	wood_trees_max = int(d.get("wood_trees_max", wood_trees_max))
	_lay_grids()
	_lay_river_grid(front)
	towns.clear()
	_town_of.clear()
	for sc in front.sectors:
		if sc.town == "":
			continue
		_town_of[sc.i] = towns.size()

		var r: = clampf(CampaignFront.SECTOR * 0.5 * VillagePlan.VILLAGE_F, VillagePlan.VILLAGE_R.x, 
			VillagePlan.VILLAGE_R.y)
		if sc.city:
			r = CityPlan.radius_for(CampaignFront.SECTOR * 0.5)

			if InfantryCity.active():
				r = InfantryCity.town_radius()
		towns.append({"sector": sc.i, "centre": sc.centre, "name": sc.town, "radius": r, 
			"city": sc.city, "industrial": sc.city and sc.industrial})

	if front.gen >= 4:
		FrontLighter.deal(self)


		EastTowns.deal(self, front)



	var east: bool = EAST_COUNTRY.country()


	if east:
		_lay_east_patches()
	_east_fade = east
	_lay_woods(front)
	if _east_fade:
		_lay_east_copses(front)




	if Autumn.on and not bool(preload("res://scripts/world/map_gen_look.gd").balkas()):
		_lay_ravines(front)





func lay_water_woods(front: CampaignFront) -> void :
	_lay_balkas(front)
	_lay_river_woods(front)




func smooth_roads(front: CampaignFront) -> void :
	roads.clear()
	_road_rects.clear()
	for line in front.roads:
		var fine: = smooth(line, ROAD_STEP)
		roads.append(fine)
		var r: = Rect2(fine[0], Vector2.ZERO)
		for q in fine:
			r = r.expand(q)
		_road_rects.append(r)






func h01(a: int, b: = 0, c: = 0, e: = 0) -> float:
	var h: = hash(Vector4i(seed ^ (DICE * 7919) ^ (a * 73856093), b, c, e * 19349663))
	return float(h & 2147483647) / 2147483647.0


func _lay_grids() -> void :
	_grids.clear()
	_gw = PackedInt32Array()
	for o in scales.size():
		var s: = scales[o]
		var w: = int(ceil(extent.x / s)) + 3
		var h: = int(ceil(extent.y / s)) + 3
		var g: = PackedFloat32Array()
		g.resize(w * h)
		for iy in h:
			for ix in w:
				g[iy * w + ix] = h01(11 + o, ix, iy)
		_grids.append(g)
		_gw.append(w)


func _lay_river_grid(front: CampaignFront) -> void :
	_rw = int(ceil(extent.x / RIVER_CELL)) + 2
	_rh = int(ceil(extent.y / RIVER_CELL)) + 2
	_river = PackedFloat32Array()
	_river.resize(_rw * _rh)
	if river_boost <= 0.0:
		return
	var cells: = int(ceil(river_reach / RIVER_CELL))
	for rv in front.rivers:
		for q: Vector2 in (rv.pts as PackedVector2Array):
			var cx: = int(round(q.x / RIVER_CELL))
			var cy: = int(round(q.y / RIVER_CELL))
			for dy in range( - cells, cells + 1):
				for dx in range( - cells, cells + 1):
					var x: = cx + dx
					var y: = cy + dy
					if x < 0 or y < 0 or x >= _rw or y >= _rh:
						continue
					var dist: = Vector2(float(x) * RIVER_CELL, float(y) * RIVER_CELL).distance_to(q)
					var v: = clampf(1.0 - dist / river_reach, 0.0, 1.0)
					if v > _river[y * _rw + x]:
						_river[y * _rw + x] = v


static func _smooth01(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)


func _grid_at(o: int, p: Vector2) -> float:
	var s: = scales[o]
	var w: = _gw[o]
	var g: PackedFloat32Array = _grids[o]
	var h: = g.size() / w
	var fx: = clampf(p.x / s + 1.0, 0.0, float(w - 2))
	var fy: = clampf(p.y / s + 1.0, 0.0, float(h - 2))
	var ix: = mini(int(fx), w - 2)
	var iy: = mini(int(fy), h - 2)
	var ax: = _smooth01(fx - float(ix))
	var ay: = _smooth01(fy - float(iy))
	var i: = iy * w + ix
	return lerpf(lerpf(g[i], g[i + 1], ax), lerpf(g[i + w], g[i + w + 1], ax), ay)



func density_at(p: Vector2) -> float:
	var v: = 0.0
	var tw: = 0.0
	for o in _grids.size():
		v += _grid_at(o, p) * weights[o]
		tw += weights[o]
	v = (v / maxf(tw, 0.001) - 0.5) * contrast + 0.5 + bias
	if river_boost > 0.0 and _rw > 1:
		var fx: = clampf(p.x / RIVER_CELL, 0.0, float(_rw - 2))
		var fy: = clampf(p.y / RIVER_CELL, 0.0, float(_rh - 2))
		var ix: = mini(int(fx), _rw - 2)
		var iy: = mini(int(fy), _rh - 2)
		var ax: = fx - float(ix)
		var ay: = fy - float(iy)
		var i: = iy * _rw + ix
		v += river_boost * lerpf(lerpf(_river[i], _river[i + 1], ax), 
			lerpf(_river[i + _rw], _river[i + _rw + 1], ax), ay)



	if DesertMap.on:
		var o: = DesertMap.oasis(self, p) / DesertMap.OASIS_K
		v = clampf(v, 0.0, 1.0) * o + o * DesertMap.OASIS_LIFT

	if _east_fade:
		v = maxf(clampf(v, 0.0, 1.0), _patch_at(p)) * EAST_COUNTRY.fade(towns, p)
	return clampf(v, 0.0, 1.0)



func keep_share(d: float) -> float:
	return clampf(_smooth01(clampf((d - fizzle.x) / maxf(fizzle.y - fizzle.x, 0.001), 0.0, 1.0)), 0.0, 1.0)







func keeps(p: Vector2, salt: = 0, lift: = 0.0) -> bool:
	var share: = keep_share(density_at(p) + lift)


	if _east_fade and salt == 0 and share < EAST_COUNTRY.LONE:
		share = maxf(share, EAST_COUNTRY.LONE * EAST_COUNTRY.fade(towns, p))
	if share >= 1.0:
		return true
	if share <= 0.0:
		return false
	return h01(31 + salt, roundi(p.x * 2.0), roundi(p.y * 2.0)) < share




func _lay_woods(front: CampaignFront) -> void :
	woods.clear()
	_woods_of.clear()
	var every: = float(dials.get("woods_every", 720.0))
	var wood_at: = float(dials.get("wood_at", 0.7))
	var share: = float(dials.get("wood_share", 0.85))
	var rr: Array = dials.get("wood_r", [42.0, 120.0])
	var two: = float(dials.get("wood_two", 0.4))
	var keep_town: = float(dials.get("wood_keep_town", 175.0))
	var keep_river: = float(dials.get("wood_keep_river", 36.0))
	var keep_depot: = float(dials.get("wood_keep_depot", 260.0))



	var keeps: = PackedFloat32Array()
	for t in towns:
		keeps.append(maxf(keep_town, float(t.radius) * 1.3 + 40.0) if front.gen >= 4 else keep_town)
	var nx: = int(ceil(extent.x / every))
	var ny: = int(ceil(extent.y / every))
	for iy in ny:
		for ix in nx:
			var c: = Vector2((float(ix) + 0.5 + (h01(41, ix, iy) - 0.5) * 0.7) * every, 
				(float(iy) + 0.5 + (h01(42, ix, iy) - 0.5) * 0.7) * every)
			if c.x < 30.0 or c.y < 30.0 or c.x > extent.x - 30.0 or c.y > extent.y - 30.0:
				continue
			var dd: = density_at(c)
			if dd < wood_at or h01(43, ix, iy) > share:
				continue
			var k: = _smooth01(clampf((dd - wood_at) / maxf(1.0 - wood_at, 0.01), 0.0, 1.0))
			var big: = lerpf(float(rr[0]), float(rr[1]), k) * (0.8 + 0.4 * h01(44, ix, iy))

			var room: = INF
			for ti in towns.size():
				room = minf(room, c.distance_to(towns[ti].centre) - keeps[ti])
			for dp in front.depots:
				room = minf(room, c.distance_to(dp) - keep_depot)
			for rv in front.rivers:
				for q: Vector2 in (rv.pts as PackedVector2Array):
					if absf(q.y - c.y) < big * 1.6 + keep_river + 40.0:
						room = minf(room, c.distance_to(q) - keep_river - float(rv.get("w", 9.6)) * 1.5)
			var w: = Wood.new()
			w.id = woods.size()
			w.centre = c
			w.thick = dd
			w.seed = absi(hash(Vector3i(seed ^ DICE, ix, iy)))
			var r0: = minf(big, room / 1.45)
			if r0 < float(rr[0]) * 0.7:
				continue
			w.blobs.append([c, _blob(ix, iy, 0, r0)])

			if h01(45, ix, iy) < two:
				var dir: = Vector2.from_angle(h01(46, ix, iy) * TAU)
				var c2: = c + dir * r0 * lerpf(0.75, 1.05, h01(47, ix, iy))
				var room2: = INF
				for ti in towns.size():
					room2 = minf(room2, c2.distance_to(towns[ti].centre) - keeps[ti])
				for dp in front.depots:
					room2 = minf(room2, c2.distance_to(dp) - keep_depot)
				for rv in front.rivers:
					for q: Vector2 in (rv.pts as PackedVector2Array):
						if absf(q.y - c2.y) < r0 * 1.6 + keep_river + 40.0:
							room2 = minf(room2, c2.distance_to(q) - keep_river - float(rv.get("w", 9.6)) * 1.5)
				var r2: = minf(r0 * lerpf(0.5, 0.75, h01(48, ix, iy)), room2 / 1.45)
				if r2 > float(rr[0]) * 0.5:
					w.blobs.append([c2, _blob(ix, iy, 1, r2)])
			var rect: = Rect2(c, Vector2.ZERO)
			for b: Array in w.blobs:
				var reach: = 0.0
				for v in (b[1] as PackedFloat32Array):
					reach = maxf(reach, v)
				rect = rect.merge(Rect2((b[0] as Vector2) - Vector2(reach, reach), Vector2(reach, reach) * 2.0))
			w.rect = rect
			woods.append(w)
			for si in _sectors_touching(front, rect.grow(4.0)):
				var list: PackedInt32Array = _woods_of.get(si, PackedInt32Array())
				list.append(w.id)
				_woods_of[si] = list







func _lay_ravines(front: CampaignFront) -> void :
	var count: = int(dials.get("ravines", 0))
	var rr: Array = dials.get("ravine_r", [12.0, 26.0])
	var ll: Array = dials.get("ravine_len", [420.0, 980.0])
	for k in count:
		var start: = Vector2(lerpf(120.0, extent.x - 120.0, h01(81, k)), lerpf(120.0, extent.y - 120.0, h01(82, k)))
		if _room_at(front, start, 40.0) < 0.0:
			continue
		var bearing: = h01(83, k) * TAU
		var r0: = lerpf(float(rr[0]), float(rr[1]), h01(84, k))
		var length: = lerpf(float(ll[0]), float(ll[1]), h01(85, k))
		_ravine_arm(front, start, bearing, r0, length, k * 16, 0)




func _ravine_arm(front: CampaignFront, from: Vector2, bearing: float, r0: float, length: float, id: int, 
		depth: int) -> void :
	var p: = from
	var run: = 0.0
	var step: = 0
	var w: Wood = null
	var th: = bearing
	while run < length:
		var f: = run / length

		var r: = r0 * lerpf(0.5, 1.0, sin(f * PI)) * lerpf(0.8, 1.2, h01(86, id, step))
		var room: = _room_at(front, p, r)
		if room < 0.0 or p.x < 0.0 or p.y < 0.0 or p.x > extent.x or p.y > extent.y:
			break
		if w == null or w.blobs.size() >= 5:
			if w != null:
				_file_wood(front, w)
			w = Wood.new()
			w.id = woods.size()
			w.centre = p
			w.thick = 0.55 + 0.35 * h01(87, id, step)
			w.seed = absi(hash(Vector3i(seed ^ DICE, 9000 + id, step)))
			woods.append(w)
		w.blobs.append([p, _blob(id + 500, step, depth, r)])

		if depth < 1 and step > 2 and h01(88, id, step) < 0.09 and f < 0.85:
			var side: = 1.0 if h01(89, id, step) < 0.5 else -1.0
			_ravine_arm(front, p, th + side * lerpf(0.6, 1.25, h01(90, id, step)), r * 0.72, 
				length * lerpf(0.22, 0.42, h01(91, id, step)), id * 7 + step + 1, depth + 1)
		var stride: = r * 1.05
		run += stride
		step += 1
		th += (h01(92, id, step) - 0.5) * 0.7 + sin(run * 0.006 + float(id)) * 0.07
		p += Vector2.from_angle(th) * stride
	if w != null:
		_file_wood(front, w)







func _lay_balkas(front: CampaignFront) -> void :
	var look = preload("res://scripts/world/map_gen_look.gd")
	var a = MapGen.active
	var size_i: int = clampi(int(a.size), 0, 2) if a != null else 1
	var count: int = int(look.BALKAS[size_i])
	var mr: Rect2 = OneMapFront.map_rect(front)
	var land_seed: int = int(a.seed) if a != null else seed
	var made: = 0


	if bool(look.lowlands()) and front.has_meta(&"lowlands"):
		var w0: = woods.size()
		lowlands = front.get_meta(&"lowlands")
		_lay_lowland_woods(front, lowlands, mr)
		if UserArgs.args.has("--balkalog"):
			var blobs: = 0
			for wi in range(w0, woods.size()):
				blobs += (woods[wi].blobs as Array).size()
			print("[lowlands] woods: %d of %d gullies, %d blobs" % [woods.size() - w0, (front.get_meta(&"lowlands") as Array).size(), blobs])
		return


	if bool(look.beside()):
		var by_towns: = _lay_town_balkas(front, land_seed, mr)
		count = maxi(2, count - by_towns)


	var cells: = size_i + 3
	var heads: Array = []
	var inner: = mr.grow(-80.0)
	for cj in cells:
		for ci in cells:
			var best: = Vector2.INF
			var best_h: = -1.0
			for t in 12:
				var q: = inner.position + Vector2((float(ci) + h01(181, cj * 31 + ci, t)) / float(cells) * inner.size.x, 
					(float(cj) + h01(182, cj * 31 + ci, t)) / float(cells) * inner.size.y)
				if _room_at(front, q, 40.0) < 0.0:
					continue
				if front.river_net != null and not front.river_net.clear(q, 60.0):
					continue
				var hq: = MapGen.relief_at(land_seed, q)
				if hq > best_h:
					best_h = hq
					best = q
			if best != Vector2.INF and best_h >= float(look.BALKA_FROM):
				heads.append([best_h, best, cj * 31 + ci])
	heads.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	for hd: Array in heads:
		if made >= count:
			break
		var k: int = int(hd[2])
		var start: Vector2 = hd[1]
		var br: Vector2 = look.BALKA_R
		var bl: Vector2 = look.BALKA_LEN
		var w0: = woods.size()
		_balka_arm(front, start, lerpf(br.x, br.y, h01(184, k)), lerpf(bl.x, bl.y, h01(185, k)), 7000 + k * 16, 0, 
			land_seed, mr, false)
		made += 1
		if UserArgs.args.has("--log") or UserArgs.args.has("--balkalog"):
			var blobs: = 0
			for wi in range(w0, woods.size()):
				blobs += (woods[wi].blobs as Array).size()
			print("[balkas] %d from (%.0f, %.0f) at height %.2f: %d blobs in %d woods" % [made, start.x, start.y, 
				MapGen.relief_at(land_seed, start), blobs, woods.size() - w0])






func _lay_river_woods(front: CampaignFront) -> void :
	var net = front.river_net
	if net == null:
		return
	var look = preload("res://scripts/world/map_gen_look.gd")
	var mr: = OneMapFront.map_rect(front).grow(-12.0)
	var offs: Vector2 = look.RIVER_WOOD_OFF
	var rads: Vector2 = look.RIVER_WOOD_R
	var share: = float(look.RIVER_WOOD_SHARE)
	var keep_x: = float(look.RIVER_WOOD_BRIDGE)
	var id: = 0
	for c in net.courses:
		var pts: PackedVector2Array = c.pts
		var hws: PackedFloat32Array = c.hw
		for side: float in [-1.0, 1.0]:
			id += 1
			var w: Wood = null
			var run: = 0.0
			for k in range(1, pts.size()):
				var a: = pts[k - 1]
				var b: = pts[k]
				var seg: = a.distance_to(b)
				if seg < 0.5:
					continue
				var nrm: = Vector2( - (b - a).y, (b - a).x) / seg * side
				var hw: float = hws[mini(k, hws.size() - 1)] if hws.size() > 0 else 10.0
				var steps: = maxi(1, int(seg / 12.0))
				for i in steps:
					run += seg / float(steps)
					var q: = a.lerp(b, float(i) / float(steps))
					var r: = lerpf(rads.x, rads.y, h01(303, id, int(run / 12.0)))
					var p: = q + nrm * (hw + lerpf(offs.x, offs.y, h01(302, id, int(run / 30.0))))
					var open: = h01(301, id, int(run / 90.0)) >= share or not mr.has_point(p) or _room_at(front, p, r) < 0.0
					if not open:
						for x: Dictionary in net.crossings:
							if (x.at as Vector2).distance_to(p) < keep_x + r:
								open = true
								break
					if not open and not net.clear(p, r * 0.5 + 2.0):
						open = true
					if not open and front.terraces != null and front.terraces.rock_near(p, r):
						open = true
					if open:
						if w != null:
							_file_wood(front, w)
							w = null
						continue
					if w == null or w.blobs.size() >= 6:
						if w != null:
							_file_wood(front, w)
						w = Wood.new()
						w.id = woods.size()
						w.centre = p
						w.thick = 0.65 + 0.25 * h01(304, id, k)
						w.seed = absi(hash(Vector3i(seed ^ DICE, 13000 + id, k)))
						woods.append(w)
					w.blobs.append([p, _blob(9000 + id, w.blobs.size() + k * 7, 0, r)])
			if w != null:
				_file_wood(front, w)



func _downhill(land_seed: int, p: Vector2, fallback: float, up: = false) -> float:
	const D: = 45.0
	var gx: = MapGen.relief_at(land_seed, p + Vector2(D, 0.0)) - MapGen.relief_at(land_seed, p - Vector2(D, 0.0))
	var gy: = MapGen.relief_at(land_seed, p + Vector2(0.0, D)) - MapGen.relief_at(land_seed, p - Vector2(0.0, D))
	if absf(gx) + absf(gy) < 0.0005:
		return fallback
	return atan2(gy, gx) if up else atan2( - gy, - gx)



func _balka_arm(front: CampaignFront, from: Vector2, r0: float, length: float, id: int, depth: int, land_seed: int, 
		mr: Rect2, up: bool, own: = {}) -> void :
	var look = preload("res://scripts/world/map_gen_look.gd")
	var p: = from
	var run: = 0.0
	var step: = 0
	var w: Wood = null
	var th: = _downhill(land_seed, p, h01(183, id) * TAU, up)
	while run < length:
		var f: = run / length

		var r: = r0 * lerpf(0.45, 1.0, (f if not up else 1.0 - f)) * lerpf(0.8, 1.2, h01(186, id, step))
		if _room_town(front, p, r, own) < 0.0 or not mr.grow(-24.0).has_point(p):
			break
		if front.river_net != null and not front.river_net.clear(p, r * 0.6):
			break

		if front.terraces != null and front.terraces.rock_near(p, r):
			break
		if w == null or w.blobs.size() >= 5:
			if w != null:
				_file_wood(front, w)
			w = Wood.new()
			w.id = woods.size()
			w.centre = p
			w.thick = 0.6 + 0.3 * h01(187, id, step)
			w.seed = absi(hash(Vector3i(seed ^ DICE, 11000 + id, step)))
			woods.append(w)
		w.blobs.append([p, _blob(id + 700, step, depth, r)])

		if depth < 1 and step > 2 and f < 0.8 and h01(188, id, step) < float(look.BALKA_ARM):
			var side: = 1.0 if h01(189, id, step) < 0.5 else -1.0
			var fl: Vector2 = look.BALKA_FINGER
			_balka_arm(front, p, r * 0.6, lerpf(fl.x, fl.y, h01(190, id, step)), id * 7 + step + 1, depth + 1, 
				land_seed, mr, true, own)
		var stride: = r * 1.05
		run += stride
		step += 1
		var want: = _downhill(land_seed, p, th, up)
		th = lerp_angle(th, want, 0.3) + (h01(192, id, step) - 0.5) * 0.45
		p += Vector2.from_angle(th) * stride
	if w != null:
		_file_wood(front, w)







func _lay_lowland_woods(front: CampaignFront, lines: Array, mr: Rect2) -> void :
	var look = preload("res://scripts/world/map_gen_look.gd")
	var rr: Vector2 = look.LOWLAND_R
	var gap: = float(look.LOWLAND_GAP)
	var net = front.river_net
	for li in lines.size():
		var src: PackedVector2Array = lines[li][0]
		var rank: = int(lines[li][1])
		var pts: PackedVector2Array = MapGen._resample(src, 6.0)
		if pts.size() < 2:
			continue
		var total: = 6.0 * float(pts.size() - 1)
		var r0: = lerpf(rr.x, rr.y, h01(196, li)) * (1.0 if rank == 0 else (0.72 if rank == 1 else 0.55))
		var w: Wood = null
		var next: = 0.0
		for k in pts.size():
			var d: = 6.0 * float(k)
			if d < next:
				continue
			var p: = pts[k]
			var f: = d / maxf(total, 1.0)
			var r: = r0 * lerpf(1.0, 0.45, f) * lerpf(0.85, 1.15, h01(198, li, k))
			next = d + r * 1.05
			var open: = h01(197, li, int(d / 60.0)) < gap or not mr.grow(-24.0).has_point(p) or _room_lowland(front, p, r) < 0.0
			if not open and net != null and not net.clear(p, r * 0.5 + 1.0):
				open = true
			if not open and front.terraces != null and front.terraces.rock_near(p, r):
				open = true
			if open:
				if w != null:
					_file_wood(front, w)
					w = null
				continue
			if w == null or w.blobs.size() >= 5:
				if w != null:
					_file_wood(front, w)
				w = Wood.new()
				w.id = woods.size()
				w.centre = p

				var thk: Vector2 = look.LOWLAND_THICK
				w.thick = lerpf(thk.x, thk.y, h01(199, li, k))
				w.seed = absi(hash(Vector3i(seed ^ DICE, 15000 + li, k)))
				woods.append(w)
			w.blobs.append([p, _blob(16000 + li, k, rank, r)])
		if w != null:
			_file_wood(front, w)




func _room_lowland(front: CampaignFront, p: Vector2, r: float) -> float:
	var room: = INF
	for t in towns:
		if bool((t as Dictionary).get("city", false)):
			room = minf(room, p.distance_to(t.centre) - (float(t.radius) * 1.25 + 30.0) - r)
		elif (t as Dictionary).has("gen_gate"):
			room = minf(room, _town_box_gap(t, p) - r)
		else:
			room = minf(room, p.distance_to(t.centre) - (float(t.radius) * 1.2 + 30.0) - r)
	for dp in front.depots:
		room = minf(room, p.distance_to(dp) - float(dials.get("wood_keep_depot", 260.0)) - r)
	return room








func _lay_town_balkas(front: CampaignFront, land_seed: int, mr: Rect2) -> int:
	var look = preload("res://scripts/world/map_gen_look.gd")
	var made: = 0
	for t: Dictionary in towns:
		if not t.has("gen_gate") or front.is_city(int(t.sector)):
			continue
		var g1: Vector2 = t.gen_gate[0]
		var g2: Vector2 = t.gen_gate[1]
		var c: Vector2 = t.centre
		var ax: = (g2 - g1).normalized()
		var road_n: = ((g1 + g2) * 0.5).normalized()
		var len_m: = (g2 - g1).length() * 0.5
		var sec: = int(t.sector)
		for f: float in [0.0, -0.45, 0.45, -0.8, 0.8]:
			var head: = c + ax * (f * len_m) - road_n * float(look.TOWN_BALKA_FAR)
			if not mr.grow(-60.0).has_point(head) or _room_town(front, head, 12.0, t) < 0.0:
				continue
			if front.river_net != null and not front.river_net.clear(head, 40.0):
				continue
			if front.terraces != null and front.terraces.rock_near(head, 20.0):
				continue
			if Vector2.from_angle(_downhill(land_seed, head, ( - road_n).angle())).dot( - road_n) < -0.1:
				continue
			var br: Vector2 = look.BALKA_R
			var bl: Vector2 = look.TOWN_BALKA_LEN
			var w0: = woods.size()
			_balka_arm(front, head, lerpf(br.x, br.y, h01(194, sec)), lerpf(bl.x, bl.y, h01(195, sec)), 9000 + sec * 16, 0, 
				land_seed, mr, false, t)
			if woods.size() == w0:
				continue
			made += 1
			if UserArgs.args.has("--log") or UserArgs.args.has("--balkalog"):
				print("[balkas] town %s's from (%.0f, %.0f): %d woods" % [String(t.get("name", "?")), head.x, head.y, 
					woods.size() - w0])
			break
	return made




func _room_town(front: CampaignFront, p: Vector2, r: float, own: Dictionary) -> float:
	if own.is_empty():
		return _room_at(front, p, r)
	var room: = INF
	for t in towns:
		if is_same(t, own):
			room = minf(room, _town_box_gap(t, p) - r)
			continue
		room = minf(room, p.distance_to(t.centre) - maxf(float(dials.get("wood_keep_town", 175.0)), 
			float(t.radius) * 1.3 + 40.0) - r)
	for dp in front.depots:
		room = minf(room, p.distance_to(dp) - float(dials.get("wood_keep_depot", 260.0)) - r)
	return room




func _town_box_gap(t: Dictionary, p: Vector2) -> float:
	var look = preload("res://scripts/world/map_gen_look.gd")
	var g1: Vector2 = t.gen_gate[0]
	var g2: Vector2 = t.gen_gate[1]
	var mid: = (g1 + g2) * 0.5
	var ax: = (g2 - g1).normalized()
	var road_n: = mid.normalized()
	var d: = p - (t.centre as Vector2)
	var dx: = absf(d.dot(ax)) - ((g2 - g1).length() * 0.5 + float(look.TOWN_BALKA_KEEP_END))
	var b: = d.dot(road_n)
	var dy: = maxf(b - mid.length(), - float(look.TOWN_BALKA_KEEP_FAR) - b)
	if dx <= 0.0 and dy <= 0.0:
		return maxf(dx, dy)
	return Vector2(maxf(dx, 0.0), maxf(dy, 0.0)).length()


func _room_at(front: CampaignFront, p: Vector2, r: float) -> float:
	var room: = INF
	for t in towns:
		room = minf(room, p.distance_to(t.centre) - maxf(float(dials.get("wood_keep_town", 175.0)), 
			float(t.radius) * 1.3 + 40.0) - r)
	for dp in front.depots:
		room = minf(room, p.distance_to(dp) - float(dials.get("wood_keep_depot", 260.0)) - r)
	return room



func _file_wood(front: CampaignFront, w: Wood) -> void :
	var rect: = Rect2(w.centre, Vector2.ZERO)
	for b: Array in w.blobs:
		var reach: = 0.0
		for v in (b[1] as PackedFloat32Array):
			reach = maxf(reach, v)
		rect = rect.merge(Rect2((b[0] as Vector2) - Vector2(reach, reach), Vector2(reach, reach) * 2.0))
	w.rect = rect
	for si in _sectors_touching(front, rect.grow(4.0)):
		var list: PackedInt32Array = _woods_of.get(si, PackedInt32Array())
		list.append(w.id)
		_woods_of[si] = list








func _lay_east_patches() -> void :
	_east_patches.clear()
	var every: float = EAST_COUNTRY.PATCH_EVERY
	var rr: Vector2 = EAST_COUNTRY.PATCH_R
	var nx: = int(ceil(extent.x / every)) + 1
	var ny: = int(ceil(extent.y / every)) + 1
	for iy in ny:
		for ix in nx:
			var c: = Vector2((float(ix) + 0.5 + (h01(151, ix, iy) - 0.5) * 0.7) * every, 
				(float(iy) + 0.5 + (h01(152, ix, iy) - 0.5) * 0.7) * every)
			if density_at(c) >= EAST_COUNTRY.PATCH_UNDER or h01(153, ix, iy) > EAST_COUNTRY.PATCH_SHARE:
				continue
			_east_patches[Vector2i(ix, iy)] = [c, lerpf(rr.x, rr.y, h01(154, ix, iy))]



func _patch_at(p: Vector2) -> float:
	if _east_patches.is_empty():
		return 0.0
	var every: float = EAST_COUNTRY.PATCH_EVERY
	var ix: = int(floor(p.x / every))
	var iy: = int(floor(p.y / every))
	var best: = 0.0
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var e = _east_patches.get(Vector2i(ix + dx, iy + dy))
			if e == null:
				continue
			var r: float = e[1]
			var d: = p.distance_to(e[0])
			if d < r:
				best = maxf(best, EAST_COUNTRY.PATCH_PEAK * smoothstep(r, r * 0.45, d))
	return best







func _lay_east_copses(front: CampaignFront) -> void :
	var every: float = EAST_COUNTRY.COPSE_EVERY
	var apart: float = EAST_COUNTRY.COPSE_APART
	var rr: Vector2 = EAST_COUNTRY.COPSE_R
	var keep_depot: = float(dials.get("wood_keep_depot", 260.0))
	var nx: = int(ceil(extent.x / every))
	var ny: = int(ceil(extent.y / every))
	for iy in ny:
		for ix in nx:
			var c: = Vector2((float(ix) + 0.5 + (h01(141, ix, iy) - 0.5) * 0.6) * every, 
				(float(iy) + 0.5 + (h01(142, ix, iy) - 0.5) * 0.6) * every)
			if c.x < 60.0 or c.y < 60.0 or c.x > extent.x - 60.0 or c.y > extent.y - 60.0:
				continue
			if keep_share(density_at(c)) > 0.0 or wood_gap(c, apart) < apart:
				continue
			var room: = INF
			for t in towns:
				room = minf(room, c.distance_to(t.centre) - (float(t.radius) * 1.3 + 40.0))
			for dp in front.depots:
				room = minf(room, c.distance_to(dp) - keep_depot)
			var r0: = minf(lerpf(rr.x, rr.y, h01(143, ix, iy)), room / 1.45)
			if r0 < rr.x * 0.9:
				continue
			var w: = Wood.new()
			w.id = woods.size()
			w.centre = c
			w.thick = 0.6
			w.seed = absi(hash(Vector3i(seed ^ DICE, ix + 7919, iy + 104729)))
			w.blobs.append([c, _blob(ix + 503, iy + 509, 0, r0)])
			if h01(144, ix, iy) < 0.5:
				var c2: = c + Vector2.from_angle(h01(145, ix, iy) * TAU) * r0 * lerpf(0.75, 1.0, h01(146, ix, iy))
				w.blobs.append([c2, _blob(ix + 503, iy + 509, 1, r0 * lerpf(0.5, 0.7, h01(147, ix, iy)))])
			woods.append(w)
			_file_wood(front, w)




func _blob(ix: int, iy: int, k: int, r: float) -> PackedFloat32Array:
	var ph: = [h01(51, ix, iy, k) * TAU, h01(52, ix, iy, k) * TAU, h01(53, ix, iy, k) * TAU]
	var raw: = PackedFloat32Array()
	raw.resize(BINS)
	for i in BINS:
		var th: = - PI + TAU * (float(i) + 0.5) / float(BINS)
		raw[i] = 1.0 + 0.26 * sin(th * 2.0 + ph[0]) + 0.16 * sin(th * 3.0 + ph[1])\
		+ 0.09 * sin(th * 5.0 + ph[2]) + (h01(54, ix * 64 + i, iy, k) - 0.5) * 0.22
	var out: = PackedFloat32Array()
	out.resize(BINS)
	for i in BINS:
		out[i] = r * maxf(0.45, (raw[posmod(i - 1, BINS)] + raw[i] * 2.0 + raw[posmod(i + 1, BINS)]) * 0.25)
	return out


func _sectors_touching(front: CampaignFront, r: Rect2) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var c0: = clampi(int(floor(r.position.x / CampaignFront.SECTOR)), 0, front.cols - 1)
	var c1: = clampi(int(floor(r.end.x / CampaignFront.SECTOR)), 0, front.cols - 1)
	var r0: = clampi(int(floor(r.position.y / CampaignFront.SECTOR)), 0, front.rows - 1)
	var r1: = clampi(int(floor(r.end.y / CampaignFront.SECTOR)), 0, front.rows - 1)
	for rr in range(r0, r1 + 1):
		for cc in range(c0, c1 + 1):
			out.append(front.sector_index(cc, rr))
	return out







const WOOD_EDGE: = 14.0
const WOOD_CLUMP: = 34.0




func _clump_at(p: Vector2) -> float:
	var fx: = p.x / WOOD_CLUMP
	var fy: = p.y / WOOD_CLUMP
	var ix: = floori(fx)
	var iy: = floori(fy)
	var ax: = _smooth01(fx - float(ix))
	var ay: = _smooth01(fy - float(iy))
	return lerpf(lerpf(h01(75, ix, iy), h01(75, ix + 1, iy), ax), 
		lerpf(h01(75, ix, iy + 1), h01(75, ix + 1, iy + 1), ax), ay)


func wood_trees(w: Wood, r: Rect2) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var rr: = r.intersection(w.rect)
	if rr.size.x <= 0.0 or rr.size.y <= 0.0:
		return out
	var s: = wood_spacing
	for cy in range(floori(rr.position.y / s), ceili(rr.end.y / s)):
		for cx in range(floori(rr.position.x / s), ceili(rr.end.x / s)):
			var p: = Vector2((float(cx) + 0.5 + (h01(71, cx, cy) - 0.5) * 0.85) * s, 
				(float(cy) + 0.5 + (h01(72, cx, cy) - 0.5) * 0.85) * s)
			if not r.has_point(p):
				continue
			var g: = w.gap(p)
			if g > 0.0:
				continue



			var clump: = _smooth01(clampf((_clump_at(p) - 0.28) / 0.44, 0.0, 1.0)) * 0.86 + 0.14
			var edge: = clampf( - g / WOOD_EDGE + 0.2, 0.2, 1.0)
			if h01(73, cx, cy) > clump * edge:
				continue
			out.append(p)
	return out






func wood_share(p: Vector2, g: float) -> float:
	if g > 0.0:
		return 0.0
	var clump: = _smooth01(clampf((_clump_at(p) - 0.28) / 0.44, 0.0, 1.0)) * 0.86 + 0.14
	var edge: = clampf( - g / WOOD_EDGE + 0.2, 0.2, 1.0)
	return clump * edge



func woods_in(i: int) -> Array[Wood]:
	var out: Array[Wood] = []
	for wi in (_woods_of.get(i, PackedInt32Array()) as PackedInt32Array):
		out.append(woods[wi])
	return out



func woods_near(r: Rect2) -> Array[Wood]:
	var out: Array[Wood] = []
	for w in woods:
		if w.rect.intersects(r):
			out.append(w)
	return out




func wood_gap(p: Vector2, within: = 300.0) -> float:
	var best: = INF
	for w in woods:
		if not w.rect.grow(within).has_point(p):
			continue
		best = minf(best, w.gap(p))
	return best





func town_of(i: int) -> Dictionary:
	return towns[int(_town_of[i])] if _town_of.has(i) else {}



func town_at(p: Vector2) -> Dictionary:
	for t: Dictionary in towns:
		if (t.centre as Vector2).distance_squared_to(p) < 1.0:
			return t
	return {}





func roads_near(r: Rect2) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for k in roads.size():
		if _road_rects[k].grow(2.0).intersects(r):
			out.append(roads[k])
	return out







func lay_town_roads(front: CampaignFront) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var step: = float(dials.get("town_road_step", 240.0))
	var wander: = float(dials.get("town_road_wander", 45.0))
	var loop_m: = float(dials.get("town_loop_m", 2400.0))
	var link_max: = float(dials.get("town_link_max", 4200.0))
	if towns.is_empty():
		return out

	var ladder: = PackedVector2Array()
	for line in front.roads:
		ladder.append_array(line)
	var made: = {}

	for ti in towns.size():
		var c: Vector2 = towns[ti].centre
		var best: = Vector2.INF
		var best_d: = INF
		for q in ladder:
			var d: = q.distance_to(c)
			if d < best_d:
				best_d = d
				best = q
		if best_d > 60.0 and best != Vector2.INF:
			out.append(_wander_road(front, c, best, step, wander, 100 + ti))


	var n: = towns.size()
	var inside: = PackedByteArray()
	inside.resize(n)
	inside[0] = 1
	for _k in n - 1:
		var bi: = -1
		var bj: = -1
		var bd: = INF
		for i in n:
			if inside[i] == 0:
				continue
			for j in n:
				if inside[j] == 1:
					continue
				var d: = (towns[i].centre as Vector2).distance_to(towns[j].centre)
				if d < bd:
					bd = d
					bi = i
					bj = j
		if bj < 0:
			break
		inside[bj] = 1
		if bd <= link_max:
			made[Vector2i(mini(bi, bj), maxi(bi, bj))] = true
	for i in n:
		var bj: = -1
		var bd: = INF
		for j in n:
			if j == i:
				continue
			var d: = (towns[i].centre as Vector2).distance_to(towns[j].centre)
			if d < bd:
				bd = d
				bj = j
		if bj >= 0 and bd <= loop_m:
			made[Vector2i(mini(i, bj), maxi(i, bj))] = true
	var keys: = made.keys()
	keys.sort()
	for key: Vector2i in keys:
		out.append(_wander_road(front, towns[key.x].centre, towns[key.y].centre, step, wander, 
			1000 + key.x * 97 + key.y))
	return out





func road_between(front: CampaignFront, a: Vector2, b: Vector2, wander_k: float, salt: int) -> PackedVector2Array:
	var step: = float(dials.get("town_road_step", 240.0))
	var wander: = float(dials.get("town_road_wander", 45.0)) * wander_k
	return _wander_road(front, a, b, step, wander, salt)





func _wander_road(front: CampaignFront, a: Vector2, b: Vector2, step: float, wander: float, 
		salt: int) -> PackedVector2Array:
	var pts: = PackedVector2Array([a])
	var len: = a.distance_to(b)
	var segs: = maxi(1, int(round(len / step)))
	var dir: = (b - a) / maxf(len, 0.001)
	var side: = Vector2( - dir.y, dir.x)
	var ph: = h01(61, salt) * TAU
	var ph2: = h01(62, salt) * TAU
	for k in range(1, segs):
		var f: = float(k) / float(segs)

		var env: = sin(f * PI)
		var off: = (sin(f * PI * 2.0 + ph) * 0.65 + sin(f * PI * 5.0 + ph2) * 0.35) * wander * env
		var q: = a.lerp(b, f) + side * off
		for t in towns:
			var c: Vector2 = t.centre

			if c.distance_to(a) < 1.0 or c.distance_to(b) < 1.0 or _gate_end(t, a) or _gate_end(t, b):
				continue
			var d: = q.distance_to(c)
			if d < 230.0:
				var away: = (q - c).normalized() if d > 0.1 else side
				q = c + away * 230.0
		q.x = clampf(q.x, 4.0, extent.x - 4.0)
		q.y = clampf(q.y, 4.0, extent.y - 4.0)
		pts.append(q)
	pts.append(b)
	return pts




static func _gate_end(t: Dictionary, p: Vector2) -> bool:
	var g = t.get("gen_gate")
	if g == null:
		return false
	var c: Vector2 = t.centre
	return (c + (g[0] as Vector2)).distance_to(p) < 1.0 or (c + (g[1] as Vector2)).distance_to(p) < 1.0




static func smooth(line: PackedVector2Array, step: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var n: = line.size()
	if n < 2:
		return line.duplicate()
	for i in n - 1:
		var p0: = line[maxi(i - 1, 0)]
		var p1: = line[i]
		var p2: = line[i + 1]
		var p3: = line[mini(i + 2, n - 1)]
		var segs: = maxi(1, int(ceil(p1.distance_to(p2) / step)))
		for k in segs:
			var t: = float(k) / float(segs)
			var t2: = t * t
			var t3: = t2 * t
			out.append(0.5 * ((2.0 * p1) + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
				+ (3.0 * p1 - p0 - 3.0 * p2 + p3) * t3))
	out.append(line[n - 1])
	return out


func summary() -> String:
	var area: = 0.0
	for w in woods:
		for b: Array in w.blobs:
			var r: = 0.0
			for v in (b[1] as PackedFloat32Array):
				r += v
			r /= float(BINS)
			area += PI * r * r
	return "nature: %d woods (%.2f km2), %d towns, %d roads" % [woods.size(), area / 1000000.0, towns.size(), 
		roads.size()]
