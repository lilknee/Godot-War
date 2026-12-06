class_name OneMapPlan
extends CityPlan

















var stamps: Array = []

var city_sector: = -1
var flag_sites: Array = []


var airfield_sites: Array = []
var _air_front: CampaignFront = null

var terraces: TerraceSet = null

static var rock_raster_on: bool = not UserArgs.args.has("--oldflagrock")


var hamlets: DesertHamlets = null


var _roads_only_towns: = false




func stamp_towns(front: CampaignFront, i: int) -> void :
	stamps.clear()
	city_sector = i
	_air_front = front
	RoyaleMap.towns.clear()
	var round_city: bool = Royale.on and not RoyaleMap.plain() and not DesertMap.on
	var round_n: = 0
	for j: int in front.towns():
		if j != i and not front.is_city(j):
			round_n += 1
	var round_k: = 0
	var round_a: = 0.0
	for j: int in front.towns():


		if j == i or (front.is_city(j) and MapGen.active == null\
		and not (_capital_on() and bool(front.sectors[j].industrial))):
			continue
		var t: Dictionary = front.nature.town_of(j)
		var was = t.get("park", null)
		t["park"] = false
		var v: = front.plan_for(j, CampaignFront.Purpose.LAYOUT) as VillagePlan
		if was != null:
			t["park"] = was
		else:
			t.erase("park")
		if v != null:
			var town_at: Vector2 = front.centre_of(j) - front.centre_of(i)
			if round_city:
				if round_k == 0:
					round_a = town_at.angle()
				town_at = RoyaleMap.town_place(town_at, round_k, round_n, v.radius, round_a)
				round_k += 1
			elif Royale.on and DesertMap.on and not RoyaleMap.plain() and town_at.length() < RoyaleMap.DESERT_TOWNS_R:
				RoyaleMap.towns.append([town_at, v.radius])
			stamps.append([v, town_at, j])



static func _capital_on() -> bool:
	return bool(preload("res://scripts/world/capital.gd").on)




func _after_village(_map_seed: int) -> void :
	for st: Array in stamps:
		var v: VillagePlan = st[0]
		var o: Vector2 = st[1]
		var s0: = streets.size()
		var p0: = plots.size()
		for s: Street in v.streets:
			_shift_street(s, o)
			streets.append(s)
		for k in v.plots.size():
			var p: TownPlan.Plot = v.plots[k]
			p.rect.position += o
			p.reach = clampf(p.rect.get_center().distance_to(o) / maxf(v.radius, 1.0), 0.0, 1.4)
			plots.append(p)
			_plot_street.append(v._plot_street[k] + s0)
			_occupied.append(p.rect)
		for g: Garden in v.gardens:
			g.rect.position += o
			g.plot += p0
			gardens.append(g)
			_occupied.append(g.rect)
		for b: CityPlan.Site in v.town_blocks:
			b.rect.position += o
			town_blocks.append(b)
		for jn: Vector2 in v.village_junctions:
			village_junctions.append(jn + o)


		if v is CityPlan:
			var cv: = v as CityPlan
			for cs in cv.sites:
				cs.rect.position += o
				sites.append(cs)
				_occupied.append(cs.rect)
			for yr: Rect2 in cv.yards:
				yards.append(Rect2(yr.position + o, yr.size))
			for q: Rect2 in cv.quarters:
				quarters.append(Rect2(q.position + o, q.size))
			for q: Rect2 in cv.infill:
				infill.append(Rect2(q.position + o, q.size))


			if cv.industry != null:
				var works: IndustrialTown.Layout = cv.industry
				works.shift(o)
				industries.append(works)
				for hl in works.halls:
					_occupied.append(hl.rect.grow(2.0))
				for bd: Rect2 in works.bunds:
					_occupied.append(bd)
				for sl in works.silos:
					_occupied.append(sl.rect.grow(1.5))
					_occupied.append(sl.tower.grow(1.0))
				for yd in works.yards:
					_occupied.append(yd.rect)







	if terraces != null and rock_raster_on:
		terraces.build_raster(half + 6.0)

	hamlets = null
	if terraces != null and not terraces.hamlets.is_empty() and not DesertHamlets.off:
		var lines: Array = []
		if nature != null:
			for line in nature.roads_near(Rect2(_org - Vector2(half, half), Vector2(half, half) * 2.0).grow(60.0)):
				var l2: = PackedVector2Array()
				for q in line:
					l2.append(q - _org)
				lines.append(l2)


		terraces.build_raster(half + 6.0)
		hamlets = DesertHamlets.layout(terraces.hamlets, terraces, lines, river, river_hw, half)
		for c in hamlets.vp.compounds:
			_occupied.append(c.rect)
		for g in hamlets.vp.gardens:
			_occupied.append(g.rect)
		for s in hamlets.vp.sites:
			_occupied.append(s.square)

		if Royale.on and not RoyaleMap.plain():
			for st in terraces.hamlets:
				if (st.centre as Vector2).length() < RoyaleMap.DESERT_TOWNS_R:
					RoyaleMap.towns.append([st.centre, st.radius])






func _after_works(map_seed: int) -> void :
	if hamlets != null:
		for rd: TownPlan.Road in hamlets.roads():
			roads.append(rd)


	preload("res://scripts/world/map_gen_look.gd").join_ends(self)
	flag_sites = OneMapFlags.lay(self, map_seed)

	EastTowns.dress_works(works, map_seed)

	if _air_front != null and city_sector >= 0:
		airfield_sites = Airfield.lay(self, _air_front, _air_front.centre_of(city_sector))



func _lay_outs_front() -> void :
	_roads_only_towns = true
	super._lay_outs_front()
	_roads_only_towns = false



static func _shift_street(s: Street, o: Vector2) -> void :
	var along: = o.x if s.axis == 0 else o.y
	var across: = o.y if s.axis == 0 else o.x
	s.lo += along
	s.hi += along
	s.at += across
	s.ph -= TAU * along / maxf(s.wl, 0.001)
	for k in s.pts.size():
		s.pts[k] += o





func village_gap(p: Vector2) -> float:
	var g: = super.village_gap(p)

	if _roads_only_towns and _gated():
		g = INF
	if hamlets != null and not _roads_only_towns:
		g = minf(g, hamlets.gap(p))
	for st: Array in stamps:
		var v: VillagePlan = st[0]


		if _roads_only_towns and v._gated():
			continue
		var d: Vector2 = p - (st[1] as Vector2)
		var l2: = d.length_squared()
		var r3: = v.radius * 3.2
		if l2 > 90000.0 and l2 > r3 * r3:
			g = minf(g, sqrt(l2) - v.radius * 2.2)
		else:
			g = minf(g, v.village_gap(d))
	return g




func _gate_villages() -> Array:
	var out: Array = super._gate_villages()
	for st: Array in stamps:
		var v: VillagePlan = st[0]
		if v._gated():
			out.append([v, st[1]])
	return out



func _lay_ring() -> void :
	super._lay_ring()
	for st: Array in stamps:
		var v: VillagePlan = st[0]
		var o: Vector2 = st[1]


		if EastTowns.active() and v.plots_max >= 0 and v.plots_max < EastTowns.ring_houses():
			continue

		if v.no_ring():
			continue
		for k in v.ring.size() - 1:
			var a: = v.ring[k] + o
			var b: = v.ring[k + 1] + o
			if not _inside(a, _em) or not _inside(b, _em):
				continue
			var rd: = TownPlan.Road.new(a, b, RING_W, false, -1, TownPlan.Road.Kind.PATH)
			rd.reach = ROAD_REACH
			roads.append(rd)






func _bake_map() -> void :
	map_px = int(ceil(half * 2.0 / FIELD_TEXEL))
	map_bytes = PackedByteArray()
	map_bytes.resize(map_px * map_px * 4)
	_bake_natural(half * 2.0 / float(map_px))
	_coarse = map_bytes
	_coarse_px = map_px
	coarse_from = TREE_KEEP + 34.0
	super._bake_map()
	_coarse = PackedByteArray()


func release() -> void :
	for st: Array in stamps:
		(st[0] as VillagePlan).release()
	stamps.clear()
	super.release()


func summary() -> String:
	return "one map: %s + %d towns%s" % [ super.summary(), stamps.size(), 
		(" + " + hamlets.summary()) if hamlets != null else ""]
