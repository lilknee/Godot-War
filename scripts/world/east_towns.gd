class_name EastTowns
extends RefCounted







































const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")

static var off: bool = UserArgs.args.has("--noeasttowns")



static var offered: bool = not off and ( not OS.has_feature("template") or UserArgs.args.has("--easttowns"))


const STEP_LARGE: = 3
const STEP_XL: = 4

const WORD: = ["LARGE", "EXTRA LARGE"]


const GEN_SIZE: = [1, 2]
const CROP: = [0.6, 0.8]

const TOWNS: = [7, 10]

const BUILDINGS: = 28
const HOUSES: = 26
const CARS: = 8


const POLES: = 40
const POLE_REACH: = 90.0


const SHARES: = [[8, 4, 4, 3, 3, 2, 2], [5, 3, 3, 3, 2, 2, 2, 2, 2, 2]]


const RADIUS: = Vector2(30.0, 8.0)

const ORCHARDS: = 0.62

const RING_HOUSES: = 5






static func shares_for(k: int) -> Array:
	return (EAST_COUNTRY.SHARES if not EAST_COUNTRY.old else SHARES)[clampi(k, 0, 1)]



static func houses_total(k: int) -> int:
	var n: = 0
	for v: int in shares_for(k):
		n += v
	return n



static func buildings_total(k: int) -> int:
	return houses_total(k) + BUILDINGS - HOUSES



static func cars_total(k: int) -> int:
	return int(EAST_COUNTRY.CARS[clampi(k, 0, 1)]) if not EAST_COUNTRY.old else CARS


static func poles_total(k: int) -> int:
	return int(EAST_COUNTRY.POLES[clampi(k, 0, 1)]) if not EAST_COUNTRY.old else POLES


static func orchard_share() -> float:
	return EAST_COUNTRY.ORCHARDS if not EAST_COUNTRY.old else ORCHARDS



static func ring_houses() -> int:
	return EAST_COUNTRY.RING_HOUSES if not EAST_COUNTRY.old else RING_HOUSES


static func on(s) -> bool:
	return not off and s != null and bool(s.get("east"))



static func active() -> bool:
	return on(MapGen.active)



static func is_step(step: int) -> bool:
	return offered and (step == STEP_LARGE or step == STEP_XL)



static func k_of(gen_size: int) -> int:
	return clampi(gen_size - 1, 0, 1)



static func crop(gen_size: int) -> float:
	return float(CROP[k_of(gen_size)])



static func across_km(k: int) -> float:
	return 2.8 * float(CROP[clampi(k, 0, 1)])



static func settings_for(step: int, seed_v: int) -> MapGen.Settings:
	var s: = MapGen.Settings.new()
	s.east = true
	s.size = int(GEN_SIZE[1 if step >= STEP_XL else 0])
	s.seed = (absi(seed_v) % 60466175) + 1
	s.fit()
	return s



static func code_for(step: int, seed_v: int) -> String:
	return settings_for(step, seed_v).code()



static func radius_for(houses: int) -> float:
	return RADIUS.x + RADIUS.y * float(houses)




const ROLL_TRIES: = 24



static func half_of(c: Vector2, d0: Vector2, d1: Vector2) -> int:
	return 0 if c.distance_to(d0) <= c.distance_to(d1) else 1





static func line_town(places: Array, d0: Vector2, d1: Vector2) -> int:
	if places.size() % 2 == 0:
		return -1
	var best: = -1
	var bl: = INF
	for e: Array in places:
		var c: Vector2 = e[1]
		var lean: = absf(c.distance_to(d0) - c.distance_to(d1))
		if lean < bl - 0.01 or (absf(lean - bl) <= 0.01 and int(e[0]) < best):
			bl = lean
			best = int(e[0])
	return best




static func halves_problem(f) -> String:
	var mid: int = OneMapFront.centre_sector(f)
	var places: Array = []
	for i: int in f.towns():
		if i != mid:
			places.append([i, f.centre_of(i)])
	var line: = line_town(places, f.depots[0], f.depots[1])
	var n: = [0, 0]
	for e: Array in places:
		if int(e[0]) == line:
			continue
		n[half_of(e[1], f.depots[0], f.depots[1])] += 1
	if int(n[0]) != int(n[1]):
		return "the sides' halves hold %d and %d towns" % [int(n[0]), int(n[1])]
	return ""







static func deal(nat: FrontNature, front) -> void :
	if nat == null or front == null or not active():
		return
	var k: = k_of(MapGen.active.size)
	var shares: Array = shares_for(k)
	var houses_in: = houses_total(k)
	var cars_in: = cars_total(k)
	var mid: int = OneMapFront.centre_sector(front)
	var d0: Vector2 = front.depots[0]
	var d1: Vector2 = front.depots[1]
	var first_t: Dictionary = {}
	var line: Array = []
	var halves: Array = [[], []]
	var places: Array = []
	for t: Dictionary in nat.towns:
		if not bool(t.get("city", false)) and int(t.sector) != mid:
			places.append([int(t.sector), t.centre])
	var line_s: = line_town(places, d0, d1)
	for t: Dictionary in nat.towns:
		if bool(t.get("city", false)):
			continue
		if int(t.sector) == mid:
			first_t = t
			continue
		var c: Vector2 = t.centre
		var lean: = absf(c.distance_to(d0) - c.distance_to(d1))
		if int(t.sector) == line_s:
			line.append([lean, int(t.sector), t])
		else:
			halves[half_of(c, d0, d1)].append([lean, int(t.sector), t])
	var by_lean: = func(a: Array, b: Array) -> bool:
		return float(a[0]) < float(b[0]) - 0.01 or (absf(float(a[0]) - float(b[0])) <= 0.01 and int(a[1]) < int(b[1]))
	line.sort_custom(by_lean)
	(halves[0] as Array).sort_custom(by_lean)
	(halves[1] as Array).sort_custom(by_lean)


	var groups: Array = []
	for e: Array in line:
		groups.append([e[2]])
	var np: = mini((halves[0] as Array).size(), (halves[1] as Array).size())
	for i in np:
		groups.append([halves[0][i][2], halves[1][i][2]])
	for h in 2:
		for i in range(np, (halves[h] as Array).size()):
			groups.append([halves[h][i][2]])
	var ranked: Array = []
	var dealt: Array = []
	var at: = 0
	if not first_t.is_empty():
		ranked.append(first_t)
		dealt.append(int(shares[0]) if not shares.is_empty() else 2)
		at = 1
	for g: Array in groups:

		var size_v: int = int(shares[at]) if at < shares.size() else 2
		for t: Dictionary in g:
			ranked.append(t)
			dealt.append(size_v)
		at += g.size()

	var sum: = 0
	for v: int in dealt:
		sum += v
	if not dealt.is_empty():
		dealt[0] = maxi(int(dealt[0]) + houses_in - sum, 2)
	var cars_left: = cars_in
	var rest: Array = []
	for r in ranked.size():
		var t: Dictionary = ranked[r]
		var houses: int = int(dealt[r])
		var first: = r == 0 and not first_t.is_empty()
		t["houses"] = houses
		t["church"] = first
		t["park"] = first
		t["blocks"] = 1 if first else 0
		t["radius"] = radius_for(houses)
		t["orchards"] = orchard_share()


		t.erase("yard_trees")
		t.erase("street_trees")
		t.erase("edge_trees")

		if EAST_COUNTRY.on():
			t["yard_trees"] = EAST_COUNTRY.YARD_TREES
			t["street_trees"] = EAST_COUNTRY.STREET_TREES


		var q: = float(cars_in) * float(houses) / float(houses_in)
		t["cars"] = int(floor(q))
		cars_left -= int(floor(q))
		rest.append([q - floor(q), r, t])
	rest.sort_custom( func(a: Array, b: Array) -> bool:
		return float(a[0]) > float(b[0]) + 1e-06 or (absf(float(a[0]) - float(b[0])) <= 1e-06 and int(a[1]) < int(b[1])))
	for e: Array in rest:
		if cars_left <= 0:
			break
		var t: Dictionary = e[2]
		t["cars"] = int(t["cars"]) + 1
		cars_left -= 1



static func houses_of(town: Dictionary) -> int:
	return int(town.get("houses", -1))








static func dress_works(w: FrontWorks, map_seed: int) -> void :
	if w == null or not active():
		return
	if RealEast.no_front_guns():
		w.nest_sites.clear()
	if not RealEast.position_nets():
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 20023
	for r: FrontWorks.Run in w.runs:
		if r.kind != FrontWorks.Kind.FIRE or r.closed or r.pts.size() < 3:
			continue
		if rng.randf() > VillageWorks.NET_SHARE:
			continue
		var total: = 0.0
		for k in r.pts.size() - 1:
			total += r.pts[k].distance_to(r.pts[k + 1])
		var span: = rng.randf_range(VillageWorks.NET_LEN.x, VillageWorks.NET_LEN.y)
		if total < span + 5.0:
			continue
		var from: = rng.randf_range(2.5, total - span - 2.5)
		var line: = VillageWorks._stretch_of(r.pts, from, from + span)
		if line.size() >= 2:
			w.net_lines.append(line)





static func poles_for(p: OneMapPlan) -> Array:
	var out: Array = []
	var f = FrontStage.front
	var nat = f.nature if f != null else null
	if nat == null or FrontStage.sector < 0:
		return out
	var towns: Array = [[p.centre, EastTowns.houses_of(nat.town_of(FrontStage.sector))]]
	for st: Array in p.stamps:
		towns.append([(st[1] as Vector2) + (st[0] as VillagePlan).centre, EastTowns.houses_of(nat.town_of(int(st[2])))])
	var k: = k_of(MapGen.active.size) if MapGen.active != null else 0
	var poles_in: = poles_total(k)
	var houses_in: = houses_total(k)
	var left: = poles_in
	var rest: Array = []
	for ti in towns.size():
		var q: = float(poles_in) * float(maxi(int(towns[ti][1]), 0)) / float(houses_in)
		out.append([towns[ti][0], int(floor(q))])
		left -= int(floor(q))
		rest.append([q - floor(q), ti])
	rest.sort_custom( func(a: Array, b: Array) -> bool:
		return float(a[0]) > float(b[0]) + 1e-06 or (absf(float(a[0]) - float(b[0])) <= 1e-06 and int(a[1]) < int(b[1])))
	for e: Array in rest:
		if left <= 0:
			break
		out[int(e[1])][1] = int(out[int(e[1])][1]) + 1
		left -= 1
	return out
