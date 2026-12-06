class_name DesertTownDress
extends RefCounted
























static var old: = UserArgs.args.has("--olddeserttowns")

var dv: DesertVillages = null
var arena = null
var plan: VillagePlan = null
var houses: = 0
var ruins: = 0
var shops: = 0
var stores: = 0
var refused: = 0
var colonnades: = 0

var hamlet_houses: = 0
var hamlet_yards: = 0

var top_villages: = 0

var towns: Array = []
var _colonnade_done: = {}


func begin(a, v: VillagePlan, map_seed: int) -> void :
	arena = a
	plan = v
	dv = DesertVillages.new()
	dv.name = "DesertTowns"
	a.add_child(dv)
	dv.begin(a)
	a.desert = dv
	towns.clear()
	for k in RoofTerrace.tally:
		RoofTerrace.tally[k] = 0
	RoofTerrace.none_at.clear()
	_colonnade_done.clear()

	towns.append([Vector2.ZERO, float(v.radius), DesertMap.Kind.CONCRETE])
	var stamps = v.get("stamps")
	if stamps is Array:
		var k: = 0
		for st: Array in stamps:
			var tv: VillagePlan = st[0]
			towns.append([st[1] as Vector2, float(tv.radius), DesertMap.town_kind(map_seed, k)])
			k += 1
	elif not (v is CityPlan):

		towns[0][2] = DesertMap.town_kind(map_seed, 0)



func town_of(p: TownPlan.Plot) -> int:
	var c: = p.rect.get_center()
	var best: = 0
	var best_d: = INF
	for k in towns.size():
		var t: Array = towns[k]
		var d: = c.distance_to(t[0]) / maxf(float(t[1]), 1.0)
		if d < best_d:
			best_d = d
			best = k
	return best



func yard(p: TownPlan.Plot, seed_v: int) -> void :
	var ti: = town_of(p)
	var kind: = int(towns[ti][2])
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var c: = VillagesPlan.Compound.new()
	c.rect = p.rect
	c.front = p.front
	c.seed_v = seed_v & 2147483647
	c.reach = p.reach

	if kind == DesertMap.Kind.RUIN and not _colonnade_done.has(ti) and p.reach < 0.75\
	and minf(p.rect.size.x, p.rect.size.y) >= 15.0:
		_colonnade_done[ti] = true
		if _colonnade(p, rng):
			colonnades += 1
			return
	var ruin_k: float = float(DesertMap.RUIN_SHARE[kind]) * (0.6 + 0.8 * clampf(p.reach, 0.0, 1.0))
	var shop_k: float = float(DesertMap.SHOP_SHARE[kind]) * clampf(1.6 - p.reach, 0.3, 1.6)
	var u: = rng.randf()
	if u < ruin_k:
		c.kind = VillagesPlan.Kind.RUIN
	elif u < ruin_k + 0.05:
		c.kind = VillagesPlan.Kind.STORE
	else:
		c.kind = VillagesPlan.Kind.SHOP if rng.randf() < shop_k else VillagesPlan.Kind.HOUSE
	if c.kind == VillagesPlan.Kind.HOUSE or c.kind == VillagesPlan.Kind.SHOP:
		c.house = house_in(c, rng)
		if c.house.size == Vector2.ZERO:
			c.kind = VillagesPlan.Kind.RUIN
	match c.kind:
		VillagesPlan.Kind.RUIN:
			dv._clutter_placed.clear()
			dv._ruin_compound(c, rng)
			arena.reserve(c.rect)
			ruins += 1
		VillagesPlan.Kind.STORE:
			dv._clutter_placed.clear()
			dv._store_compound(c, rng)
			arena.reserve(c.rect)
			stores += 1
		_:
			await _house_compound(c, rng, kind)




func _house_compound(c: VillagesPlan.Compound, rng: RandomNumberGenerator, kind: int) -> void :
	dv._clutter_placed.clear()
	var h: = c.house
	var built: = false
	var centre: = Vector3(h.get_center().x, 0.0, h.get_center().y)
	if arena.building_fits(centre, h.size, false):
		arena.next_house_look = DesertMap.house_look(kind, c.seed_v, c.rect)
		await arena.spawn_building(centre, h.size, c.seed_v, arena.front_face(c.front), 0)
		arena.next_house_look = {}
		dv._clutter_placed.append_array(RoofTerrace.take_laid())
		houses += 1
		built = true
	else:
		refused += 1
	var hh: = rng.randf_range(DesertVillages.COURT_H.x, DesertVillages.COURT_H.y)
	dv._perimeter(c.rect, h if built else Rect2(), c.front, hh, DesertVillages.COURT_T, 
		MudWalls.Kind.COMPOUND, rng, false)
	var gate: Vector2 = dv.gate_at
	var court: = DesertVillages._courtyard(c.rect, h if built else Rect2(), c.front)
	if court.size.x > 3.0 and court.size.y > 3.0:
		var left: Rect2 = dv._side_room(court, h if built else Rect2(), gate, rng)
		if built and rng.randf() < 0.7:
			dv._porch(h, court, rng)
		dv._yard_clutter(left, gate, rng, rng.randi_range(2, 5))
		dv.plantable.append([left, 1, gate])
	if c.kind == VillagesPlan.Kind.SHOP:
		dv._shop_front(c, rng)
		shops += 1
	arena.reserve(c.rect)




static func house_in(c: VillagesPlan.Compound, rng: RandomNumberGenerator) -> Rect2:
	var r: = c.rect
	var along_x: = c.front.y != 0.0
	var width: = r.size.x if along_x else r.size.y
	var depth: = r.size.y if along_x else r.size.x
	var hd: = clampf(depth * rng.randf_range(VillagesPlan.HOUSE_DEPTH.x, VillagesPlan.HOUSE_DEPTH.y), 
		VillagesPlan.HOUSE_MIN.y, VillagesPlan.HOUSE_MAX.y)


	if depth - hd < 7.0:
		hd = depth - 7.0
	var hw: = width
	if rng.randf() < 0.4:
		hw = maxf(width * rng.randf_range(0.62, 0.82), VillagesPlan.HOUSE_MIN.x + 0.5)
	hw = minf(minf(hw, VillagesPlan.HOUSE_MAX.x), width - 1.2)
	if hw < VillagesPlan.HOUSE_MIN.x or hd < VillagesPlan.HOUSE_MIN.y:
		return Rect2()
	var w0: = 0.6 if rng.randf() < 0.5 else width - hw - 0.6
	c.house_front = false
	if along_x:
		var back_z: = r.position.y if c.front.y > 0.0 else r.end.y - hd
		return Rect2(r.position.x + w0, back_z, hw, hd)
	var back_x: = r.position.x if c.front.x > 0.0 else r.end.x - hd
	return Rect2(back_x, r.position.y + w0, hd, hw)







func _colonnade(p: TownPlan.Plot, rng: RandomNumberGenerator) -> bool:
	var r: = p.rect.grow(-2.0)
	if r.size.x < 12.0 or r.size.y < 12.0:
		return false
	var along_x: = r.size.x >= r.size.y
	var length: = r.size.x if along_x else r.size.y
	var width: = r.size.y if along_x else r.size.x
	var n: = clampi(int(length / 4.2), 3, 7)
	var gap: = length / float(n)
	var mat: Material = arena.stone_material()
	var rows: = [width * 0.22, width * 0.78]
	for row: float in rows:
		var last_h: = -1.0
		var last_at: = Vector3.INF
		for i in n:
			var s: = (float(i) + 0.5) * gap
			var at: = Vector3(r.position.x + s, 0.0, r.position.y + row) if along_x\
			else Vector3(r.position.x + row, 0.0, r.position.y + s)
			if rng.randf() < 0.18:

				arena.add_box(at, Vector3(1.1, rng.randf_range(0.5, 1.0), 1.1), mat, {})
				last_h = -1.0
				last_at = Vector3.INF
				continue
			var h: = rng.randf_range(3.6, 5.6)
			arena.add_box(at, Vector3(1.05, h, 1.05), mat, {})

			if last_h > 3.4 and h > 3.4 and rng.randf() < 0.72:
				var mid: = (at + last_at) * 0.5
				var low: = minf(h, last_h)
				var span: = at.distance_to(last_at) + 1.0
				var sz: = Vector3(span, 0.62, 1.05) if along_x else Vector3(1.05, 0.62, span)
				arena.add_box(Vector3(mid.x, low - 0.05, mid.z), sz, mat, {"walk": false, "slots": false})
			last_h = h
			last_at = at

	var back: = r.position.y + width - 0.4 if along_x else r.position.x + width - 0.4
	var x: = 0.0
	while x < length - 1.0:
		var l: = minf(rng.randf_range(2.0, 5.0), length - x)
		if rng.randf() < 0.6:
			var c: = Vector3(r.position.x + x + l * 0.5, 0.0, back) if along_x\
			else Vector3(back, 0.0, r.position.y + x + l * 0.5)
			var sz: = Vector3(l, rng.randf_range(1.0, 3.2), 0.8) if along_x else Vector3(0.8, rng.randf_range(1.0, 3.2), l)
			arena.add_box(c, sz, mat, {})
		x += l + rng.randf_range(0.6, 2.0)
	for _k in rng.randi_range(2, 4):
		var q: = Vector2(rng.randf_range(r.position.x + 2.0, r.end.x - 2.0), rng.randf_range(r.position.y + 2.0, r.end.y - 2.0))
		var l: = rng.randf_range(1.6, 2.8)
		var dir: = Vector2.RIGHT if rng.randf() < 0.5 else Vector2.DOWN
		dv.walls.add_run(q - dir * (l * 0.5), q + dir * (l * 0.5), rng.randf_range(0.45, 0.8), rng.randf_range(1.0, 1.6), 
			MudWalls.Kind.RUIN, rng.randi(), 0.9, true, true, 0.0, 0.0, true, true)
	arena.reserve(p.rect)
	return true




func gardens(v: VillagePlan, map_seed: int) -> void :
	var k: = 0
	for g in v.gardens:
		var vg: = VillagesPlan.Garden.new()
		vg.rect = g.rect
		vg.gate = g.front
		vg.seed_v = (map_seed ^ (k * 7919 + 27181)) & 2147483647
		dv._garden(vg)
		k += 1








func hamlets(v: VillagePlan, cut: bool) -> void :
	var h = v.get("hamlets")
	if not (h is DesertHamlets) or (h as DesertHamlets).vp == null:
		return
	var hp: = h as DesertHamlets
	var vp: VillagesPlan = hp.vp
	for s in vp.sites:
		arena.reserve(s.square)



	await _hamlet_items(hp, -1, cut)
	var plain_dv: = dv
	for si in vp.sites.size():
		var gy: float = hp.ground_y(vp.sites[si].centre)
		if gy <= 0.0:
			continue
		var mark: Dictionary = arena.lift_mark()
		var top_dv: = DesertVillages.new()
		top_dv.name = "DesertTopVillage%d" % si
		arena.add_child(top_dv)
		top_dv.begin(arena)
		dv = top_dv
		await _hamlet_items(hp, si, cut)
		top_dv.finish()
		dv = plain_dv
		arena.lift_since(mark, gy, [top_dv])
		arena.desert_tops.append(top_dv)
		top_villages += 1

	if top_villages > 0:
		print("[hill-villages] %d tops raised: %d houses, %d volumes, sum %d; %d plaster and wall meshes from their own ground" % [
			top_villages, int(arena.lifted["houses"]), int(arena.lifted["boxes"]), int(arena.lifted["sum"]), 
			int(arena.lifted["plastered"])])

	RoofBridge.build(arena, hp)




func _hamlet_items(hp: DesertHamlets, only: int, cut: bool) -> void :
	var vp: VillagesPlan = hp.vp
	for ci in vp.compounds.size():
		var c: VillagesPlan.Compound = vp.compounds[ci]
		if not _ours(hp, c.rect.get_center(), c.site, only):
			continue
		if cut:
			await CampaignBuild.point(&"v_yards", VillageDress.HOUSE_US)
		var rng: = RandomNumberGenerator.new()
		rng.seed = c.seed_v
		dv._clutter_placed.clear()
		hamlet_yards += 1
		match c.kind:
			VillagesPlan.Kind.HOUSE, VillagesPlan.Kind.SHOP:
				await _hamlet_house(c, rng, hp.gaps_for(ci))
			VillagesPlan.Kind.RUIN:
				dv._ruin_compound(c, rng)
				ruins += 1
			VillagesPlan.Kind.PEN:
				dv._perimeter(c.rect, Rect2(), c.front, rng.randf_range(DesertVillages.LOW_H.x, DesertVillages.LOW_H.y), 
					DesertVillages.LOW_T, MudWalls.Kind.PEN, rng, true)
				dv._pen_shelter(c.rect.grow(-1.2), dv.gate_at, rng)
				dv.plantable.append([c.rect.grow(-1.0), 1, dv.gate_at])
			VillagesPlan.Kind.STORE:
				dv._store_compound(c, rng)
				stores += 1
		arena.reserve(c.rect)
	var sd: = vp.sites.size() * 7919
	for g in vp.gardens:
		if _ours(hp, g.rect.get_center(), g.site, only):
			dv._garden(g)
	for i in vp.wells.size():
		if _ours(hp, vp.wells[i], -1, only):
			dv._well(vp.wells[i], sd + i)
	for i in vp.stalls.size():
		if _ours(hp, vp.stalls[i][0], -1, only):
			dv._stall(vp.stalls[i][0], vp.stalls[i][1], sd ^ (i * 977))




func _ours(hp: DesertHamlets, p: Vector2, site: int, only: int) -> bool:
	if only < 0:
		return hp.ground_y(p) <= 0.0
	if site >= 0:
		return site == only
	var st = hp.vp.sites[only]
	return p.distance_to(st.centre) <= float(st.radius) * 1.4





func _hamlet_house(c: VillagesPlan.Compound, rng: RandomNumberGenerator, gaps: Array = []) -> void :
	var h: = c.house
	var built: = false
	var centre: = Vector3(h.get_center().x, 0.0, h.get_center().y)
	if h.size.x > 0.0 and arena.building_fits(centre, h.size, false):
		arena.next_house_look = DesertHamlets.house_look(c.seed_v, c.rect, gaps)
		await arena.spawn_building(centre, h.size, c.seed_v & 2147483647, arena.front_face(c.front), c.storeys)
		arena.next_house_look = {}
		dv._clutter_placed.append_array(RoofTerrace.take_laid())
		houses += 1
		hamlet_houses += 1
		built = true
	else:
		refused += 1
	var hh: = rng.randf_range(DesertVillages.COURT_H.x, DesertVillages.COURT_H.y)
	dv._perimeter(c.rect, h if built else Rect2(), c.front, hh, DesertVillages.COURT_T, 
		MudWalls.Kind.COMPOUND, rng, false)
	var gate: Vector2 = dv.gate_at
	var court: = DesertVillages._courtyard(c.rect, h if built else Rect2(), c.front)
	if court.size.x > 3.0 and court.size.y > 3.0:
		var left: Rect2 = dv._side_room(court, h if built else Rect2(), gate, rng)
		if built and rng.randf() < 0.82:
			dv._porch(h, court, rng)
		dv._yard_clutter(left, gate, rng, rng.randi_range(2, 6))
		dv.plantable.append([left, 1, gate])
	if c.kind == VillagesPlan.Kind.SHOP or (c.house_front and rng.randf() < 0.45):
		dv._shop_front(c, rng)
		shops += 1












static var infill_off: = UserArgs.args.has("--nocityinfill")


const INFILL_CLEAR: = 4.5
const INFILL_CLEAR_YARD: = 7.0


const INFILL_W: = Vector2(13.0, 19.0)
const INFILL_D: = Vector2(16.5, 21.0)

const INFILL_GAP: = 1.4

const INFILL_SKIP: = 0.22

const GARDEN_SHARE: = 0.16


const INFILL_TRIES: = 60
const INFILL_MID: = 3

const MARKET: = Vector2(25.0, 17.0)
var infill_houses: = 0
var infill_gardens: = 0
var market_stalls: = 0

var infill_ruins: = 0
var infill_stores: = 0
var infill_refused: = 0


func infill(v: VillagePlan, map_seed: int, cut: bool) -> void :
	if infill_off or not (v is CityPlan):
		return
	var cp: = v as CityPlan
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 127260
	var blocked: Array[Rect2] = []
	for st: CityPlan.Site in cp.sites:
		blocked.append(site_clear(st))
	if cp.park.size.x > 0.0:
		blocked.append(cp.park.grow(3.0))
	var qs: Array = cp.quarters.duplicate()
	qs.sort_custom( func(a: Rect2, b: Rect2) -> bool:
		return a.get_center().distance_to(cp.square_at) < b.get_center().distance_to(cp.square_at))

	for q: Rect2 in qs:
		var lot: = _market_lot(q, blocked, cp)
		if not lot.is_empty():
			_market(lot[0], lot[1], rng)
			blocked.append((lot[0] as Rect2).grow(INFILL_GAP))
			cp.infill.append(lot[0])
			break
	var n: = 0
	var lots: Array = []
	for q: Rect2 in qs:
		for side in 4:
			var along_z: = side < 2
			var len: float = q.size.y if along_z else q.size.x
			var t: = rng.randf_range(0.5, 2.5)
			while t < len - INFILL_W.x:
				var w: = minf(rng.randf_range(INFILL_W.x, INFILL_W.y), len - t)
				var d: = rng.randf_range(INFILL_D.x, INFILL_D.y)
				var r: = _edge_rect(q, side, t, w, d)
				var ok: = r.size.x > 0.0 and q.grow(0.01).encloses(r)
				if ok:
					for b: Rect2 in blocked:
						if b.intersects(r):
							ok = false
							break
				if not ok:
					t += 2.0
					continue
				blocked.append(r.grow(INFILL_GAP))
				t += w + INFILL_GAP
				if rng.randf() < INFILL_SKIP:
					continue
				lots.append([r, _edge_front(side)])

		var mid: = 0
		for k in INFILL_TRIES:
			if mid >= INFILL_MID:
				break
			var w: = rng.randf_range(INFILL_W.x, INFILL_W.y)
			var d: = rng.randf_range(INFILL_D.x, INFILL_D.y)
			var at: = q.position + Vector2(rng.randf() * q.size.x, rng.randf() * q.size.y)
			var dx: = minf(at.x - q.position.x, q.end.x - at.x)
			var dz: = minf(at.y - q.position.y, q.end.y - at.y)
			var side: = (0 if at.x - q.position.x < q.end.x - at.x else 1) if dx < dz\
			else (2 if at.y - q.position.y < q.end.y - at.y else 3)
			var r: = Rect2(at - Vector2(d, w) * 0.5, Vector2(d, w)) if side < 2 else Rect2(at - Vector2(w, d) * 0.5, Vector2(w, d))
			if not q.grow(0.01).encloses(r):
				continue
			var free: = true
			for b: Rect2 in blocked:
				if b.intersects(r):
					free = false
					break
			if not free:
				continue
			blocked.append(r.grow(INFILL_GAP))
			lots.append([r, _edge_front(side)])
			mid += 1

	for e: Array in lots:
		var r: Rect2 = e[0]
		var front: Vector2 = e[1]
		if cut:
			await CampaignBuild.point(&"v_yards", VillageDress.HOUSE_US)
		cp.infill.append(r)
		n += 1
		if rng.randf() < GARDEN_SHARE:
			var g: = VillagesPlan.Garden.new()
			g.rect = r.grow(-0.4)
			g.gate = front
			g.seed_v = (map_seed ^ (n * 7919 + 27182)) & 2147483647
			dv._garden(g)
			infill_gardens += 1
			continue
		var pl: = TownPlan.Plot.new()
		pl.rect = r
		pl.front = front
		pl.reach = clampf(r.get_center().distance_to(cp.square_at) / maxf(cp.radius, 1.0), 0.0, 1.0)
		var before: = [houses, ruins, stores, refused]
		await yard(pl, (map_seed ^ 20983) + 977 * n)
		infill_houses += houses - int(before[0])
		infill_ruins += ruins - int(before[1])
		infill_stores += stores - int(before[2])
		infill_refused += refused - int(before[3])


static func site_clear(st: CityPlan.Site) -> Rect2:
	var r: = st.rect.grow(INFILL_CLEAR)
	var extra: = INFILL_CLEAR_YARD - INFILL_CLEAR
	var long_x: = st.rect.size.x >= st.rect.size.y
	if long_x:
		return r.grow_individual(0.0, extra if st.yard_lo else 0.0, 0.0, 0.0 if st.yard_lo else extra)
	return r.grow_individual(extra if st.yard_lo else 0.0, 0.0, 0.0 if st.yard_lo else extra, 0.0)




static func _edge_rect(q: Rect2, side: int, t: float, w: float, d: float) -> Rect2:
	match side:
		0:
			return Rect2(q.position.x, q.position.y + t, d, w)
		1:
			return Rect2(q.end.x - d, q.position.y + t, d, w)
		2:
			return Rect2(q.position.x + t, q.position.y, w, d)
		3:
			return Rect2(q.position.x + t, q.end.y - d, w, d)
	return Rect2()



static func _edge_front(side: int) -> Vector2:
	return [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)][side]




func _market_lot(q: Rect2, blocked: Array[Rect2], cp: CityPlan) -> Array:
	var c: = q.get_center()
	var to_sq: = cp.square_at - c
	var order: = [0, 1, 2, 3]
	order.sort_custom( func(a: int, b: int) -> bool:
		return _edge_front(a).dot(to_sq) > _edge_front(b).dot(to_sq))
	for side: int in order:
		var along_z: bool = side < 2
		var len: float = q.size.y if along_z else q.size.x
		var t: = 1.0
		while t < len - MARKET.x:
			var r: = _edge_rect(q, side, t, MARKET.x, MARKET.y)
			var free: = q.grow(0.01).encloses(r)
			for b: Rect2 in blocked:
				if free and b.intersects(r):
					free = false
			if free:
				return [r, side]
			t += 2.0
	return []




func _market(lot: Rect2, side: int, rng: RandomNumberGenerator) -> void :
	var along_z: = side < 2
	var len: float = lot.size.y if along_z else lot.size.x
	var deep: float = lot.size.x if along_z else lot.size.y
	var lo: = lot.position.y if along_z else lot.position.x
	var c: = lot.get_center()
	var n: = maxi(3, int(floor((len - 2.0) / 4.4)))


	var nrm: = Vector2(1, 0) if along_z else Vector2(0, 1)
	for row in 2:
		var off: = (deep * 0.5 - 3.4) * (1.0 if row == 0 else -1.0)
		var ru: = Vector2( - nrm.y, nrm.x) if row == 0 else Vector2(nrm.y, - nrm.x)
		for k in n:
			if rng.randf() < 0.1:
				continue
			var a: = lo + 1.0 + (float(k) + 0.5) * (len - 2.0) / float(n)
			var at: = Vector2(c.x + off, a) if along_z else Vector2(a, c.y + off)
			dv._stall(at, ru, rng.randi())
			market_stalls += 1
	for k in rng.randi_range(3, 6):
		var p: = lot.position + Vector2(rng.randf_range(1.0, lot.size.x - 1.0), rng.randf_range(1.0, lot.size.y - 1.0))
		if absf((p - c).dot(Vector2(1, 0) if along_z else Vector2(0, 1))) < 1.6:
			continue
		dv._prop([&"crate", &"barrel", &"crate", &"gas_bottle"][rng.randi() % 4], p, rng.randf() * TAU)
	arena.reserve(lot)



func finish() -> void :
	dv.finish()


func summary() -> String:
	return "desert towns: %d houses (%d refused), %d shops, %d ruins, %d stores, %d colonnades; the villages' %d yards, %d houses (%d villages on tops), %d bridges (%d refused); roof stairs outside %s; the city filled in: %d houses (%d ruins, %d stores, %d refused), %d gardens, a market of %d stalls" % [
		houses, refused, shops, ruins, stores, colonnades, hamlet_yards, hamlet_houses, top_villages, RoofBridge.built, 
		RoofBridge.refused, str(RoofTerrace.tally), infill_houses, infill_ruins, infill_stores, infill_refused, 
		infill_gardens, market_stalls]
