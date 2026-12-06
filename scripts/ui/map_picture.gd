class_name MapPicture
extends RefCounted










static var PAPER: = [Color(0.905, 0.918, 0.928), Color(0.905, 0.895, 0.85), Color(0.925, 0.89, 0.815)]
static var HEIGHT: = [Color(0.8, 0.82, 0.84), Color(0.8, 0.79, 0.73), Color(0.84, 0.78, 0.68)]
static var WOOD: = [Color(0.59, 0.65, 0.6), Color(0.56, 0.6, 0.46), Color(0.7, 0.66, 0.52)]
static var TREE: = Color(0.41, 0.48, 0.42)
static var ROAD: = Color(0.47, 0.45, 0.42)
static var WATER: = Color(0.41, 0.53, 0.65)
static var ROCK: = Color(0.66, 0.66, 0.67)
static var ROCK_HATCH: = Color(0.52, 0.52, 0.54)
static var ROOF: = Color(0.26, 0.25, 0.25)
static var BLUE: = Color(0.2, 0.39, 0.68)
static var RED: = Color(0.71, 0.25, 0.19)

const RELIEF_N: = 96







static func _paint_edge(img: Image, s: MapGen.Settings, mr: Rect2, w: int, k: float, o: Vector2) -> void :
	var c0: = mr.get_center()
	var out_m: = InfantryCity.SHORE_OUT + (InfantryCity.CLIFF_OUT if s.ring == InfantryCity.Ring.CLIFFS else 0.0)
	var line: = InfantryCity.outline(mr.size.x * 0.5, s.seed, out_m, s.ring, s.size)
	var m: = line.size()
	var sea: = s.ring == InfantryCity.Ring.SEA
	for y in range(0, w, 2):
		var z: = o.y + (float(y) + 1.0) / k - c0.y
		var xs: = PackedFloat32Array()
		for e in m:
			var a: = line[e]
			var b: = line[(e + 1) % m]
			if (a.y <= z) != (b.y <= z):
				xs.append(a.x + (z - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var inside: = false
		var kk: = 0
		for x in range(0, w, 2):
			var xm: = o.x + (float(x) + 1.0) / k - c0.x
			while kk < xs.size() and xm >= xs[kk]:
				inside = not inside
				kk += 1
			if inside:
				continue
			var col: = WATER if sea else (ROCK_HATCH if (x + y) % 8 == 0 else ROCK)
			img.fill_rect(Rect2i(x, y, 2, 2), col)


static func paint(f: CampaignFront, s: MapGen.Settings, w: = 512, debug: = false, laid: Array = []) -> Image:
	var mr: = MapGen._map_rect_of(f, s)
	var o: = mr.position
	var k: = float(w) / mr.size.x
	var b: = clampi(s.biome, 0, 2)

	var n: = RELIEF_N
	var land: = Image.create(n, n, false, Image.FORMAT_RGB8)
	var rel: = PackedFloat32Array()
	rel.resize(n * n)
	for j in n:
		for i in n:
			var p: = o + Vector2((float(i) + 0.5) / float(n), (float(j) + 0.5) / float(n)) * mr.size
			rel[j * n + i] = MapGen.relief_at(s.seed, p)
	for j in n:
		for i in n:
			var r: = rel[j * n + i]
			var col: Color = (PAPER[b] as Color).lerp(HEIGHT[b], pow(clampf((r - 0.25) / 0.75, 0.0, 1.0), 1.3) * 0.9)
			var band: = floori(r / 0.09)
			if i > 0 and j > 0 and (floori(rel[j * n + i - 1] / 0.09) != band or floori(rel[(j - 1) * n + i] / 0.09) != band):
				col = col.darkened(0.06)
			land.set_pixel(i, j, col)
	land.resize(w, w, Image.INTERPOLATE_BILINEAR)
	var img: = land

	if f.nature != null:
		var wood_col: Color = WOOD[b]
		for wd in f.nature.woods:
			var rr: Rect2 = wd.rect
			if not rr.intersects(mr):
				continue
			var x0: = clampi(int((rr.position.x - o.x) * k), 0, w - 1)
			var x1: = clampi(int(ceil((rr.end.x - o.x) * k)), 0, w - 1)
			var y0: = clampi(int((rr.position.y - o.y) * k), 0, w - 1)
			var y1: = clampi(int(ceil((rr.end.y - o.y) * k)), 0, w - 1)
			for y in range(y0, y1 + 1, 2):
				for x in range(x0, x1 + 1, 2):
					var p: = o + Vector2(float(x) + 1.0, float(y) + 1.0) / k
					if wd.gap(p) < 0.0:
						img.fill_rect(Rect2i(x, y, 2, 2), wood_col)

	if f.terraces != null:
		for y in range(0, w, 2):
			for x in range(0, w, 2):
				var p: = o + Vector2(float(x) + 1.0, float(y) + 1.0) / k
				var lv: int = f.terraces.level_at(p)
				if lv > 0:
					var c: = ROCK.darkened(0.08 * float(lv - 1))
					if (x + y) % 8 == 0:
						c = ROCK_HATCH
					img.fill_rect(Rect2i(x, y, 2, 2), c)

	if f.river_net != null:
		for c in f.river_net.courses:
			var hw: = 10.0
			if c.hw.size() > 0:
				hw = c.hw[c.hw.size() / 2]
			_line(img, c.pts, k, o, Color(0.55, 0.25, 0.7) if debug and c.into >= 0 else WATER, maxi(2, roundi(hw * 2.0 * k)))


	if s.urban and s.ring != InfantryCity.Ring.OPEN and not InfantryCity.no_ring:
		_paint_edge(img, s, mr, w, k, o)

	var lines: Array = f.nature.roads if f.nature != null else f.roads
	var px: = maxi(2, roundi(7.0 * k))
	for line: PackedVector2Array in lines:
		_line(img, line, k, o, (PAPER[b] as Color).lightened(0.35), px + 2)
	for line: PackedVector2Array in lines:
		_line(img, line, k, o, ROAD, px)




	var lay: Array = laid if not laid.is_empty() else MapGen.layouts(f, s)
	var ground: Color = (PAPER[b] as Color).lightened(0.4)
	for l: Array in lay:
		var v: VillagePlan = l[0]
		var c: Vector2 = l[1]
		for pl: TownPlan.Plot in v.plots:
			_rect(img, Rect2(pl.rect.position + c, pl.rect.size).grow(7.0), o, k, ground)
		if v is CityPlan:
			for q: Rect2 in (v as CityPlan).quarters:
				_rect(img, Rect2(q.position + c, q.size).grow(6.0), o, k, ground)
	for l: Array in lay:
		var v: VillagePlan = l[0]
		var c: Vector2 = l[1]
		for st in v.streets:
			var pts: = PackedVector2Array()
			for q in st.pts:
				pts.append(q + c)
			_line(img, pts, k, o, ROAD.lightened(0.25), maxi(1, roundi((st.width as float) * k)))


		for door: Array in v.gate_doors:
			var ds = door[0]
			var end: int = int(door[1])
			var t: float = ds.lo if end == 0 else ds.hi
			var dirv: = -1.0 if end == 0 else 1.0
			var p0: Vector2 = ds.point(t)
			var dd: Vector2 = (ds.point(t + dirv * 3.0) - p0).normalized()
			var link: PackedVector2Array = v._join_curve(p0, dd, door[2] as Vector2, door[3] as Vector2)
			link.append(door[2] as Vector2)
			var lp: = PackedVector2Array()
			for q in link:
				lp.append(q + c)
			_line(img, lp, k, o, ROAD.lightened(0.25), maxi(1, roundi(6.0 * k)))
	for l: Array in lay:
		var v: VillagePlan = l[0]
		var c: Vector2 = l[1]
		for pl: TownPlan.Plot in v.plots:
			if pl.square:
				continue

			var hs: = Vector2(minf(pl.rect.size.x, 12.0), minf(pl.rect.size.y, 9.0))
			_rect(img, Rect2(pl.rect.get_center() + c - hs * 0.5, hs), o, k, ROOF, 2.0)
		if v is CityPlan:
			for site in (v as CityPlan).sites:
				_rect(img, Rect2(site.rect.position + c, site.rect.size), o, k, ROOF, 2.0)


			var all_works: Array = (v as CityPlan).industries.duplicate()
			if all_works.is_empty() and (v as CityPlan).industry != null:
				all_works.append((v as CityPlan).industry)
			for works: IndustrialTown.Layout in all_works:
				for hl in works.halls:
					_rect(img, Rect2(hl.rect.position + c, hl.rect.size), o, k, ROOF.darkened(0.12), 2.0)
				for tk in works.tanks:
					_rect(img, Rect2(tk.at + c - Vector2(tk.r, tk.r), Vector2(tk.r, tk.r) * 2.0), o, k, ROOF.lightened(0.2), 2.0)
				for sl in works.silos:
					_rect(img, Rect2(sl.rect.position + c, sl.rect.size), o, k, ROOF.lightened(0.1), 2.0)

	if debug and f.river_net != null:
		for x: Dictionary in f.river_net.crossings:
			var at: Vector2 = ((x.at as Vector2) - o) * k
			img.fill_rect(Rect2i(roundi(at.x) - 3, roundi(at.y) - 3, 6, 6), Color(0.9, 0.1, 0.1))

	for side in 2:
		var at: Vector2 = ((f.depots[side] as Vector2) - o) * k
		var sz: = maxf(5.0, 9.0 * float(w) / 512.0)
		_triangle(img, at, sz + 2.0, Color(0.97, 0.97, 0.96), side == 0)
		_triangle(img, at, sz, BLUE if side == 0 else RED, side == 0)
	return img



static func _road_bearing(c: Vector2, lines: Array) -> float:
	var best: = INF
	var ang: = 0.0
	for line: PackedVector2Array in lines:
		for m in range(1, line.size()):
			var cp: = Geometry2D.get_closest_point_to_segment(c, line[m - 1], line[m])
			var d: = cp.distance_to(c)
			if d < best:
				best = d
				ang = (line[m] - line[m - 1]).angle()
	return ang



static func _rect(img: Image, r: Rect2, o: Vector2, k: float, col: Color, least: = 1.0) -> void :
	var p: = (r.position - o) * k
	var sz: = r.size * k
	var w: = maxf(sz.x, least)
	var h: = maxf(sz.y, least)
	var at: = p + (sz - Vector2(w, h)) * 0.5
	img.fill_rect(Rect2i(roundi(at.x), roundi(at.y), maxi(1, roundi(w)), maxi(1, roundi(h))), col)



static func _disc(img: Image, at: Vector2, r: float, col: Color, a: float) -> void :
	var w: = img.get_width()
	var h: = img.get_height()
	for y in range(maxi(0, int(at.y - r)), mini(h, int(at.y + r) + 1)):
		for x in range(maxi(0, int(at.x - r)), mini(w, int(at.x + r) + 1)):
			var d: = Vector2(float(x) + 0.5, float(y) + 0.5).distance_to(at) / maxf(r, 0.5)
			if d >= 1.0:
				continue
			var t: = a * (1.0 - smoothstep(0.55, 1.0, d))
			img.set_pixel(x, y, img.get_pixel(x, y).lerp(col, t))



static func _block(img: Image, at: Vector2, u: Vector2, v: Vector2, a: float, b: float, col: Color) -> void :
	var w: = img.get_width()
	var h: = img.get_height()
	var ha: = maxf(a * 0.5, 0.8)
	var hb: = maxf(b * 0.5, 0.8)
	var reach: = int(ceil(maxf(ha, hb))) + 1
	for y in range(int(at.y) - reach, int(at.y) + reach + 1):
		if y < 0 or y >= h:
			continue
		for x in range(int(at.x) - reach, int(at.x) + reach + 1):
			if x < 0 or x >= w:
				continue
			var d: = Vector2(float(x) + 0.5, float(y) + 0.5) - at
			if absf(d.dot(u)) <= ha and absf(d.dot(v)) <= hb:
				img.set_pixel(x, y, col)


static func texture(img: Image) -> ImageTexture:
	var copy: = img.duplicate() as Image
	copy.generate_mipmaps()
	return ImageTexture.create_from_image(copy)


static func _line(img: Image, pts: PackedVector2Array, k: float, o: Vector2, col: Color, px: int) -> void :
	var w: = img.get_width()
	var h: = img.get_height()
	for i in range(1, pts.size()):
		var a: = (pts[i - 1] - o) * k
		var b: = (pts[i] - o) * k
		if (a.x < -8.0 and b.x < -8.0) or (a.y < -8.0 and b.y < -8.0) or (a.x > w + 8 and b.x > w + 8)\
		or (a.y > h + 8 and b.y > h + 8):
			continue
		var steps: = maxi(1, ceili(a.distance_to(b)))
		for q in steps + 1:
			var p: = a.lerp(b, float(q) / float(steps))
			img.fill_rect(Rect2i(roundi(p.x - float(px) * 0.5), roundi(p.y - float(px) * 0.5), px, px), col)


static func _triangle(img: Image, at: Vector2, sz: float, col: Color, up: bool) -> void :
	var rows: = int(sz * 1.6)
	for r in rows:
		var t: = float(r) / float(rows)
		var half: = sz * (t if up else 1.0 - t)
		var y: = at.y - sz * 0.8 + float(r)
		img.fill_rect(Rect2i(roundi(at.x - half), roundi(y), maxi(1, roundi(half * 2.0)), 1), col)


static func _hash(k: int) -> float:
	var x: = (k * 374761393) ^ (k >> 13)
	x = (x * 1274126177) & 2147483647
	return float(x % 100003) / 100003.0
