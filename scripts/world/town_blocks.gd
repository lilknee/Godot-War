class_name TownBlocks
extends RefCounted































static var enabled: = not UserArgs.args.has("--notownblocks")


const NONE: = 0.34
const ONE: = 0.4

const FOUR: = 0.45

const REACH: = 0.62

const SIDE_IN: = 1.4


const SET_BACK: = Vector2(2.4, 5.2)

const BACK_IN: = 1.5

const APART: = 40.0

const POINT_CLEAR: = 16.0

const NEIGHBOUR: = 2.0




static func plan(v: VillagePlan, map_seed: int) -> void :
	v.town_blocks.clear()


	var east_mid: = v is CityPlan and (v as CityPlan).as_town and EastTowns.active()
	if not enabled or VillagePlan.backdrop or (v is CityPlan and not east_mid):
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 504076
	var roll: = rng.randf()
	var want: = 0 if roll < NONE else (1 if roll < NONE + ONE else 2)

	if v.blocks_want >= 0:
		want = v.blocks_want

	if GenRuins.active():
		want = GenRuins.blocks_for(rng)
	if want == 0:
		return
	var garden_of: = {}
	for g: VillagePlan.Garden in v.gardens:
		garden_of[g.plot] = g

	var rows: = {}
	for i in v.plots.size():
		var p: TownPlan.Plot = v.plots[i]
		if p.square or p.church or p.park:
			continue
		var si: int = v._plot_street[i]
		var s: VillagePlan.Street = v.streets[si]
		var key: int = si * 2 + (1 if v._side_of(s.axis, p.front) > 0.0 else 0)
		if not rows.has(key):
			rows[key] = []
		(rows[key] as Array).append(i)
	var cands: Array = []
	for key: int in rows:
		var row: Array = rows[key]
		var axis: int = v.streets[key >> 1].axis
		var side: float = 1.0 if key % 2 == 1 else -1.0
		row.sort_custom( func(x: int, y: int) -> bool:
			return float(v._to_ab(axis, (v.plots[x] as TownPlan.Plot).rect)[0])\
			< float(v._to_ab(axis, (v.plots[y] as TownPlan.Plot).rect)[0]))
		for k in row.size():
			var run: = PackedInt32Array([int(row[k])])
			_consider(v, run, axis, side, garden_of, rng, cands)
			if k + 1 < row.size():
				var a1: float = float(v._to_ab(axis, (v.plots[int(row[k])] as TownPlan.Plot).rect)[1])
				var b0: float = float(v._to_ab(axis, (v.plots[int(row[k + 1])] as TownPlan.Plot).rect)[0])
				if b0 - a1 <= NEIGHBOUR:
					run.append(int(row[k + 1]))
					_consider(v, run, axis, side, garden_of, rng, cands)


					if v.blocks_want > 0:
						_consider(v, run, axis, side, garden_of, rng, cands, 1)

	cands.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var taken: = {}
	for c: Array in cands:
		if v.town_blocks.size() >= want:
			break
		var run: PackedInt32Array = c[1]
		var r: Rect2 = c[2]
		var clash: = false
		for i in run:
			if taken.has(i):
				clash = true
		for s: CityPlan.Site in v.town_blocks:
			if s.rect.get_center().distance_to(r.get_center()) < APART:
				clash = true
		if clash:
			continue
		for i in run:
			taken[i] = true
			(v.plots[i] as TownPlan.Plot).block = true
		var site: = CityPlan.Site.new()
		site.rect = r
		site.storeys = 4 if rng.randf() < FOUR else 3
		if GenRuins.active():
			site.storeys = GenRuins.storeys_for(rng)
		site.yard_lo = bool(c[3])
		site.seed = rng.randi() & 2147483647
		v.town_blocks.append(site)





static func _consider(v: VillagePlan, run: PackedInt32Array, axis: int, side: float, 
		garden_of: Dictionary, rng: RandomNumberGenerator, out: Array, sections: = 0) -> void :
	var secs: = sections if sections > 0 else run.size()
	var len: = PanelLayout.length_of(secs)
	var t: = PanelLayout.FACADE_T
	var a0: = INF
	var a1: = - INF


	var line: = - INF if side > 0.0 else INF
	var room: = INF
	for i in run:
		var p: TownPlan.Plot = v.plots[i]
		var ab: Array = v._to_ab(axis, p.rect)
		a0 = minf(a0, float(ab[0]))
		a1 = maxf(a1, float(ab[1]))
		line = maxf(line, float(ab[2])) if side > 0.0 else minf(line, float(ab[3]))
	for i in run:
		var p: TownPlan.Plot = v.plots[i]
		var ab: Array = v._to_ab(axis, p.rect)
		var back: float = float(ab[3]) if side > 0.0 else float(ab[2])
		if garden_of.has(i):
			var gab: Array = v._to_ab(axis, (garden_of[i] as VillagePlan.Garden).rect)
			back = maxf(back, float(gab[3])) if side > 0.0 else minf(back, float(gab[2]))
		room = minf(room, (back - line) * side)
	var spare: = (a1 - a0) - 2.0 * (SIDE_IN + t) - len
	var deep: = room - BACK_IN - t - PanelLayout.DEPTH
	if spare < 0.0 or deep < SET_BACK.x:
		return
	var set_back: = lerpf(SET_BACK.x, minf(SET_BACK.y, deep), rng.randf_range(0.5, 1.0))

	var u0: = a0 + SIDE_IN + t + spare * rng.randf_range(0.35, 0.65)
	var b_near: = line + side * set_back
	var b_far: = b_near + side * PanelLayout.DEPTH
	var r: = v._ab_rect(axis, u0, u0 + len, minf(b_near, b_far), maxf(b_near, b_far))
	var reach: = v.radius * (v.blocks_reach if v.blocks_reach > 0.0 else REACH)
	if r.get_center().distance_to(v.square_at) > reach:
		return
	var keep: = r.grow(t)
	var lim: = v.half - 24.0
	if keep.position.x < - lim or keep.end.x > lim or keep.position.y < - lim or keep.end.y > lim:
		return
	for s: VillagePlan.Street in v.streets:
		if not v._clear_of_street(keep, s):
			return
	var probe: = keep.grow(0.5)
	for i in v.plots.size():
		if not run.has(i) and probe.intersects((v.plots[i] as TownPlan.Plot).rect):
			return
	for g: VillagePlan.Garden in v.gardens:
		if not run.has(g.plot) and probe.intersects(g.rect):
			return
	var pts: = v.front_points()
	if pts.size() == 3:
		for k: int in [0, 2]:
			var q: Vector2 = pts[k]
			if (q.clamp(keep.position, keep.end) - q).length() < (v.blocks_point_clear\
			if v.blocks_point_clear > 0.0 else POINT_CLEAR):
				return
	var score: = r.get_center().distance_to(v.square_at) / maxf(reach, 1.0)\
	+ rng.randf() * 0.6


	if GenRuins.active() and secs >= 2:
		score -= 0.4


	var mine: = run.duplicate()
	if secs < run.size():
		mine = PackedInt32Array()
		var near: = r.grow(t + SIDE_IN)
		for i in run:
			if (v.plots[i] as TownPlan.Plot).rect.intersects(near) or (garden_of.has(i)
					and (garden_of[i] as VillagePlan.Garden).rect.intersects(near)):
				mine.append(i)


	out.append([score, mine, r, side > 0.0])





static func raise_all(arena: Arena, v: VillagePlan) -> void :
	if v.town_blocks.is_empty():
		return
	var t0: = Time.get_ticks_usec()
	var cut: = CampaignBuild.timing
	var was: = BuildingGen.slice_ok
	BuildingGen.slice_ok = cut and CampaignBuild.slicing
	var raised: = 0
	var made: = PackedStringArray()
	for s: CityPlan.Site in v.town_blocks:
		var c: = s.rect.get_center()
		if not arena.building_fits(Vector3(c.x, 0.0, c.y), s.rect.size, false):
			for p: TownPlan.Plot in v.plots:
				if p.block and p.rect.intersects(s.rect):
					p.block = false
			continue

		await arena.raise_block(s.rect, s.storeys, s.seed, s.yard_lo, GenRuins.wreck_for(s.seed) if GenRuins.active() else 0.0)
		raised += 1
		made.append("%dx%d at %.0f,%.0f" % [int(round(maxf(s.rect.size.x, s.rect.size.y) / PanelLayout.SECTION_L)), 
			s.storeys, c.x, c.y])
		if cut:
			await CampaignBuild.point(&"town_block")
	BuildingGen.slice_ok = was
	print("[town] %d of %d panel blocks raised (sections x storeys: %s) in %.0f ms" % [raised, 
		v.town_blocks.size(), ", ".join(made), (Time.get_ticks_usec() - t0) / 1000.0])
