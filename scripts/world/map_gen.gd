class_name MapGen
extends RefCounted





































const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")


const MAPGEN_LOOK: = preload("res://scripts/world/map_gen_look.gd")

enum Biome{WINTER, AUTUMN, DESERT}
const BIOME_WORD: = ["WINTER", "AUTUMN", "DESERT"]
const BIOME_KEY: = "WAD"
enum Size{SMALL, MEDIUM, LARGE}
const SIZE_WORD: = ["SMALL", "MEDIUM", "LARGE"]

const SIZE_CROP: = [0.4, 0.52, 0.8]

const MAX_TOWNS: = [3, 5, 8]
const MAX_CITIES: = [1, 1, 2]



const MAX_WORKS: = [1, 1, 2]
const MAX_BIG: = [1, 2, 3]
const MAX_RIVERS: = [1, 2, 2]


const ROOM: = [4.5, 7.5, 13.0]
const CITY_ROOM: = 2.5
const RIVERS_WORD: = ["NONE", "ONE", "TWO"]
const HIGH_WORD: = ["NONE", "SOME", "LOTS"]
const WOODS_WORD: = ["FEW", "SOME", "MANY"]
enum Starts{FACING, ACROSS, ANY}
const STARTS_WORD: = ["FACING", "ACROSS", "ANY"]
const STARTS_KEY: = "FXR"

const VERSION: = 1


const DICE_LAND: = 6733
const DICE_WATER: = 14974
const DICE_PLACES: = 39959
const DICE_STARTS: = 23079
const DICE_ROADS: = 16557

const DICE_GATES: = 27262

const DICE_LOWLANDS: = 31505
const DICE_ROLL: = 7919


const LAND_SCALES: = [1400.0, 700.0, 350.0, 175.0]
const LAND_WEIGHTS: = [0.5, 0.27, 0.15, 0.08]



const WATER_CELL: = 40.0
const WATER_CLIMB: = 46.0
const WATER_RAIL_KEEP: = 300.0
const WATER_CITY_KEEP: = 70.0
const WATER_OUT: = 150.0

const WATER_EDGE_RUN: = 200.0
const WATER_EDGE_SHARE: = 0.18
const WATER_HW: = Vector2(9.0, 11.6)
const WATER_HW_DESERT: = Vector2(8.2, 10.8)
const TRIBUTARY_HW: = Vector2(7.0, 8.6)


const TRIB_BAND: = 260.0
const TRIB_MOUTH_FREE: = 170.0

const MEANDER: = Vector2(9.0, 18.0)
const MEANDER_WL: = Vector2(420.0, 640.0)

const RAIL_IN: = 168.0



const TOWN_R: = 64.0
const CITY_R: = 176.0
const EDGE_KEEP: = 120.0
const CORNER_KEEP_K: = 0.3
const RAIL_KEEP: = 330.0
const WATER_KEEP: = 46.0
const APART: = 470.0
const APART_MIN: = 300.0
const CITY_APART: = 620.0

const PLACE_STEP: = 40.0



const ROAD_CROSS_K: = 0.7
const LOOP_MAX: = 1050.0

const JUNCTION_KEEP: = 130.0


const ROAD_CELL: = 40.0
const ROAD_CLIMB: = 70.0
const ROAD_WATER: = 34.0
const ROAD_BANK: = 95.0


const ROAD_WET: = 30.0
const ROAD_BANK_COST: = 7.0
const ROAD_WOOD: = 2.5
const ROAD_TOWN_KEEP: = 150.0
const ROAD_TOWN_COST: = 9.0
const ROAD_SIMPLIFY: = 15.0
const ROAD_OUTSIDE: = 60.0


const SITE_REACH: = 160.0
const SITE_OUT: = 34.0


const SITE_RUN: = 100.0
const SITE_APART: = 120.0




const SITE_EDGE: = 110.0
const SITE_RUN_EDGE: = 30.0


const SITE_JUNCTION: = 210.0
const SITE_DETOUR: = 2.2
static var old_edge_sites: = UserArgs.args.has("--oldedgesites")

static var tell_roads: = UserArgs.args.has("--mgroads")

const ROAD_NOISE: = 1.6
const ROAD_NOISE_SCALE: = 260.0

const FAIR_K: = 1.18



class Settings:
	var size: = Size.MEDIUM
	var biome: = Biome.WINTER
	var cities: = 1

	var industrial: = 0
	var towns: = 4
	var rivers: = 1
	var high: = 1
	var woods: = 1
	var starts: = Starts.FACING
	var seed: = 1


	var urban: = false


	var ring: = 0



	var wild: = false



	var east: = false


	var time: = 0


	var ground: = 0


	func big() -> int:
		return cities + industrial

	func duplicate() -> Settings:
		var s: = Settings.new()
		s.size = size
		s.biome = biome
		s.cities = cities
		s.industrial = industrial
		s.towns = towns
		s.rivers = rivers
		s.high = high
		s.woods = woods
		s.starts = starts
		s.seed = seed
		s.urban = urban
		s.ring = ring
		s.wild = wild
		s.east = east
		s.time = time
		s.ground = ground
		return s


	func fit() -> void :
		size = clampi(size, 0, 2)
		biome = clampi(biome, 0, 2)
		cities = clampi(cities, 0, int(MAX_CITIES[size]))
		industrial = clampi(industrial, 0, mini(int(MAX_WORKS[size]), int(MAX_BIG[size]) - cities))

		if not MapGen.works_offered:
			industrial = 0
		towns = clampi(towns, 0, mini(int(MAX_TOWNS[size]), int(floor(float(ROOM[size]) - CITY_ROOM * float(big()) + 0.001))))
		rivers = clampi(rivers, 0, int(MAX_RIVERS[size]))
		high = clampi(high, 0, 2)
		woods = clampi(woods, 0, 2)
		starts = clampi(starts, 0, 2)
		seed = clampi(seed, 1, 60466175)

		ring = clampi(ring, 0, 2) if urban else 0
		if urban:
			cities = 1
			industrial = 0
			towns = 0
			rivers = 0
			high = 0
			woods = 0
			starts = Starts.FACING
			wild = false



		if wild:
			size = maxi(size, Size.MEDIUM)
			cities = 1
			industrial = 1 if MapGen.works_offered else 0
			towns = mini(towns, 2)
			rivers = 0
			high = 0
			starts = Starts.FACING



		if EastTowns.on(self):
			urban = false
			wild = false
			ring = 0
			biome = Biome.WINTER
			size = clampi(size, 1, 2)
			cities = 0
			industrial = 0
			towns = int(EastTowns.TOWNS[EastTowns.k_of(size)])
			rivers = 0
			high = 0
			starts = Starts.FACING
		else:

			east = false


		time = clampi(time, 0, 1) if not urban else 0
		ground = clampi(ground, 0, 1) if (biome == Biome.WINTER and not east and not urban) else 0
		if big() + towns == 0:
			towns = 1




	func code() -> String:

		if urban:
			return "%s%dU%s-%s" % [BIOME_KEY[biome], size + 1, InfantryCity.RING_KEY[clampi(ring, 0, 2)], 
				MapGen.base36(seed)]
		var places: = "%dC%dT" % [cities, towns] if industrial == 0 else "%dC%dI%dT" % [cities, industrial, towns]

		return "%s%d-%s-R%dH%dW%d-%s%s%s%s-%s" % [BIOME_KEY[biome], size + 1, places, rivers, high, woods, 
			STARTS_KEY[starts], "W" if wild else ("E" if east else ""), "D" if time == 1 else "", 
			"C" if ground == 1 else "", MapGen.base36(seed)]

	func summary() -> String:
		if urban:
			return "%s · %.1f km · %s%s" % [String(BIOME_WORD[biome]).capitalize(), InfantryCity.across_km(size), 
				InfantryCity.SUMMARY, String(InfantryCity.RING_SUMMARY[clampi(ring, 0, 2)])]

		if east:
			return "Winter · %.1f km · Eastern Front Village, %s · %d towns" % [EastTowns.across_km(EastTowns.k_of(size)), 
				String(EastTowns.WORD[EastTowns.k_of(size)]).to_lower(), towns]
		var works: = "" if industrial == 0 else " · %d industrial town%s" % [industrial, "" if industrial == 1 else "s"]
		var water: = "no river" if rivers == 0 else ("%d river%s" % [rivers, "" if rivers == 1 else "s"])
		if wild:
			water = "wild hills and a river on its west"
		return "%s · %.1f km · %d %s%s · %d %s · %s%s" % [String(BIOME_WORD[biome]).capitalize(), 2.8 * float(SIZE_CROP[size]), 
			cities, "city" if cities == 1 else "cities", works, towns, "town" if towns == 1 else "towns", water, 
			" · dusk" if time == 1 else ""]



static func from_code(code: String) -> Settings:

	var ru: = RegEx.new()
	ru.compile("^([WAD])([123])U([SC]?)-([0-9A-Z]{1,6})$")
	var mu: = ru.search(code.strip_edges().to_upper())
	if mu != null:
		var su: = Settings.new()
		su.urban = true
		su.biome = BIOME_KEY.find(mu.get_string(1))
		su.size = int(mu.get_string(2)) - 1
		su.ring = maxi(0, InfantryCity.RING_KEY.find(mu.get_string(3)))
		su.seed = from36(mu.get_string(4))
		su.fit()
		return su
	var re: = RegEx.new()


	re.compile("^([WAD])([123])-(\\d)C(?:(\\d)I)?(\\d{1,2})T-R(\\d)H(\\d)W(\\d)-([FXR])([WE]?)(D?)(C?)-([0-9A-Z]{1,6})$")
	var m: = re.search(code.strip_edges().to_upper())
	if m == null:
		return null
	var s: = Settings.new()
	s.biome = BIOME_KEY.find(m.get_string(1))
	s.size = int(m.get_string(2)) - 1
	s.cities = int(m.get_string(3))
	s.industrial = int(m.get_string(4)) if m.get_string(4) != "" else 0
	s.towns = int(m.get_string(5))
	s.rivers = int(m.get_string(6))
	s.high = int(m.get_string(7))
	s.woods = int(m.get_string(8))
	s.starts = STARTS_KEY.find(m.get_string(9))
	s.wild = m.get_string(10) == "W"
	s.east = m.get_string(10) == "E"
	s.time = 1 if m.get_string(11) == "D" else 0
	s.ground = 1 if m.get_string(12) == "C" else 0
	s.seed = from36(m.get_string(13))
	s.fit()
	return s


static func base36(n: int) -> String:
	const DIGITS: = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	var v: = maxi(n, 0)
	var out: = ""
	while true:
		out = DIGITS[v % 36] + out
		v /= 36
		if v == 0:
			break
	return out


static func from36(t: String) -> int:
	const DIGITS: = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	var v: = 0
	for ch in t:
		v = v * 36 + maxi(DIGITS.find(ch), 0)
	return v






static var works_offered: = not UserArgs.args.has("--noindustrial")


const ROW_NAMES: = ["Size", "Biome", "Cities", "Industry", "Towns", "Rivers", "Hills", "Woods", "Starts", "Ground", "Time"]
static var ROW_IDS: Array = _make_ids()
static var ROWS: Array = _make_rows()



static func _make_ids() -> Array:
	var ids: = [0, 1, 2, 3, 4, 5, 6, 7, 8] if UserArgs.args.has("--oldgenlook") else [0, 1, 9, 10, 2, 3, 4, 5, 6, 7, 8]
	if UserArgs.args.has("--noindustrial"):
		ids.erase(3)
	return ids


static func _make_rows() -> Array:
	var rows: Array = []
	for id: int in _make_ids():
		rows.append(ROW_NAMES[id])
	return rows



static func _row_id(row: int) -> int:
	return int(ROW_IDS[row]) if row >= 0 and row < ROW_IDS.size() else -1




static func row_steps(s: Settings, row: int) -> bool:
	if _row_id(row) == 9:
		return s != null and s.biome == Biome.WINTER and not s.east and not s.urban
	return true




static func default_settings() -> Settings:
	var s: = Settings.new()
	s.seed = fresh_seed()
	s.fit()
	return s



static func row_value(s: Settings, row: int) -> String:
	match _row_id(row):
		0:
			return String(SIZE_WORD[s.size])
		1:
			return String(BIOME_WORD[s.biome])
		2:
			return str(s.cities)
		3:
			return str(s.industrial)
		4:
			return str(s.towns)
		5:
			return String(RIVERS_WORD[s.rivers])
		6:
			return String(HIGH_WORD[s.high])
		7:
			return String(WOODS_WORD[s.woods]) if s.biome != Biome.DESERT else "PALMS"
		8:
			return String(STARTS_WORD[s.starts])
		9:
			return MAPGEN_LOOK.ground_word(s)
		10:
			return MAPGEN_LOOK.time_word(s)
	return ""




static func step_row(s: Settings, row: int) -> Settings:
	var t: = s.duplicate()
	match _row_id(row):
		0:
			t.size = (t.size + 1) % 3
		1:
			t.biome = (t.biome + 1) % 3
		2:
			t.cities = (t.cities + 1) % (int(MAX_CITIES[t.size]) + 1)
		3:
			var most_w: = mini(int(MAX_WORKS[t.size]), int(MAX_BIG[t.size]) - t.cities)
			t.industrial = (t.industrial + 1) % (maxi(most_w, 0) + 1)
		4:
			var most: = mini(int(MAX_TOWNS[t.size]), int(floor(float(ROOM[t.size]) - CITY_ROOM * float(t.big()) + 0.001)))
			t.towns = (t.towns + 1) % (most + 1)
		5:
			t.rivers = (t.rivers + 1) % (int(MAX_RIVERS[t.size]) + 1)
		6:
			t.high = (t.high + 1) % 3
		7:
			t.woods = (t.woods + 1) % 3
		8:
			t.starts = (t.starts + 1) % 3
		9:
			t.ground = (t.ground + 1) % 2
		10:
			t.time = (t.time + 1) % 2
	t.fit()
	return t



static func name_of(f: CampaignFront) -> String:
	var first: = ""
	for i: int in f.towns():
		if f.is_city(i):
			return String(f.sectors[i].town)
		if first == "":
			first = String(f.sectors[i].town)
	return first if first != "" else "THE FIELDS"



static func fresh_seed() -> int:
	return (randi() % 60466174) + 1





static var active: Settings = null

static var off: bool = UserArgs.args.has("--nomapgen")


static var _courses: Array = []
static var _into: Array = []
static var _salt: = 0

static var _wild_ci: = -1


static var _net: DesertRiver.Waters = null

static var _map: = Rect2()


static var _lowlands: Array = []
static var _low_cells: = {}



static var lane: Dictionary = {}
static var old_lane_roads: = UserArgs.args.has("--oldlaneroads")



static func crop() -> float:

	if active != null and active.urban:
		return float(InfantryCity.CROP[clampi(active.size, 0, 2)])

	if EastTowns.on(active):
		return EastTowns.crop(active.size)
	return float(SIZE_CROP[clampi(active.size, 0, 2)]) if active != null else 1.0






static func front_for(s: Settings) -> CampaignFront:
	var was: = _switches()
	_set_switches(s)
	var f: = CampaignFront.new()
	f.generate(s.seed, 0)
	_restore(was)
	return f






static func shape_places(front, nature: FrontNature) -> void :
	if nature == null:
		return
	for t: Dictionary in nature.towns:
		var c: Vector2 = t.centre
		var r: = float(t.get("radius", TOWN_R))

		if t.has("gen_gate"):
			var gax: Vector2 = ((t.gen_gate[1] as Vector2) - (t.gen_gate[0] as Vector2)).normalized()
			t["gen_lobes"] = PackedFloat32Array()
			t["gen_axis"] = 0 if absf(gax.x) >= absf(gax.y) else 1
			t["gen_bearing"] = gax.angle()
			continue
		var lobes: = PackedFloat32Array()
		for line: PackedVector2Array in nature.roads:
			var n: = line.size()
			if n < 2:
				continue
			for end in 2:
				var e: = line[0] if end == 0 else line[n - 1]
				if e.distance_to(c) > 40.0:
					continue
				var out: = e
				for k in n:
					var q: = line[k] if end == 0 else line[n - 1 - k]
					if q.distance_to(c) >= r * 1.2:
						out = q
						break
				if out.distance_to(c) < 10.0:
					continue
				var a: = (out - c).angle()
				var fresh: = true
				for l in lobes:
					if absf(angle_difference(a, l)) < 0.45:
						fresh = false
				if fresh:
					lobes.append(a)
		t["gen_lobes"] = lobes
		var axis_a: = lobes[0] if lobes.size() > 0 else (0.0 if _h01(int(front.seed), DICE_PLACES, 50, int(t.sector)) < 0.5 else PI * 0.5)
		var best: = -1.0
		for i in lobes.size():
			for j in range(i + 1, lobes.size()):
				var score: = PI - absf(angle_difference(lobes[i], lobes[j] + PI))
				if score > best:
					best = score
					axis_a = lobes[i]
		t["gen_axis"] = 0 if absf(cos(axis_a)) >= absf(sin(axis_a)) else 1


		t["gen_bearing"] = axis_a





static func layouts(front: CampaignFront, s: Settings) -> Array:
	var was: = _switches()
	_set_switches(s)
	var out: Array = []
	var ci: int = OneMapFront.centre_sector(front)
	for i: int in front.towns():
		var city: = front.is_city(i)
		var v: VillagePlan = CityPlan.new() if city else VillagePlan.new()
		v.half = OneMapFront.half() if i == ci else CampaignFront.SECTOR * 0.5
		v._rng.seed = int(front.sectors[i].seed) ^ 334446
		v._front = true
		v._front_park = front.nature.town_park if front.nature != null else true
		v.spread = false
		if not city:
			v.radius = clampf(v.half * VillagePlan.VILLAGE_F, VillagePlan.VILLAGE_R.x, VillagePlan.VILLAGE_R.y)
		FrontLighter.shape(v, front.nature.town_of(i) if front.nature != null else {})
		v._lay_village()


		if v.plots_max >= 0:
			TownBlocks.plan(v, int(front.sectors[i].seed))
			v._trim_houses(v.plots_max)
			v._fit_radius()
		out.append([v, front.centre_of(i), city])
	_restore(was)
	return out


static func _switches() -> Array:
	return [active, OneMapFront.on, Autumn.on, DesertMap.on, DesertRiver.on, CityAssault.on, Royale.on, 
		OneMapFront.skirmish_small, SovietCity.on, IndustrialTown.on, bool(preload("res://scripts/world/capital.gd").on)]


static func _restore(was: Array) -> void :
	active = was[0]
	OneMapFront.on = was[1]
	Autumn.on = was[2]
	DesertMap.on = was[3]
	DesertRiver.on = was[4]
	CityAssault.on = was[5]
	Royale.on = was[6]
	OneMapFront.skirmish_small = was[7]
	SovietCity.on = was[8]
	IndustrialTown.on = was[9]
	preload("res://scripts/world/capital.gd").on = was[10]



static func _set_switches(s: Settings) -> void :
	active = s
	OneMapFront.on = true
	Autumn.on = s.biome == Biome.AUTUMN
	DesertMap.on = s.biome == Biome.DESERT
	DesertRiver.on = false
	CityAssault.on = false
	Royale.on = false
	OneMapFront.skirmish_small = false

	SovietCity.on = false
	IndustrialTown.on = false
	preload("res://scripts/world/capital.gd").on = false




static func roll(s: Settings, tries: = 12) -> Dictionary:
	var best: Dictionary = {}
	for k in tries:
		var t: = s.duplicate()
		t.seed = ((s.seed - 1 + k * DICE_ROLL) % 60466175) + 1
		var f: = front_for(t)
		var problems: = check(f, t)
		if problems.is_empty():
			return {"settings": t, "front": f, "problems": problems, "tries": k + 1}
		if best.is_empty() or problems.size() < (best.problems as Array).size():
			best = {"settings": t, "front": f, "problems": problems, "tries": k + 1}
	best["tries"] = tries
	return best






static var raw: = UserArgs.args.has("--mapgenraw")

static func played(s: Settings) -> Settings:
	if s == null or raw or off:
		return s

	var got: = roll(s, EastTowns.ROLL_TRIES if EastTowns.on(s) else 12)
	var t: Settings = got.settings
	if t.seed != s.seed:
		print("[mapgen] %s does not pass its check as it reads; played as %s" % [s.code(), t.code()])
	return t





static func relief_at(seed: int, p: Vector2) -> float:
	var v: = 0.0
	for o in LAND_SCALES.size():
		v += float(LAND_WEIGHTS[o]) * _vnoise(p / float(LAND_SCALES[o]), seed ^ (DICE_LAND + o * 131))
	return clampf((v - 0.18) / 0.64, 0.0, 1.0)


static func _vnoise(q: Vector2, salt: int) -> float:
	var ix: = int(floor(q.x))
	var iy: = int(floor(q.y))
	var fx: = q.x - float(ix)
	var fy: = q.y - float(iy)
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a: = _h01(salt, ix, iy)
	var b: = _h01(salt, ix + 1, iy)
	var c: = _h01(salt, ix, iy + 1)
	var d: = _h01(salt, ix + 1, iy + 1)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)



static func _h01(a: int, b: = 0, c: = 0, d: = 0) -> float:
	var h: = hash(Vector4i(a, b, c, d))
	return float(h & 2147483647) / 2147483647.0






static func place_towns(front, rng: RandomNumberGenerator) -> void :
	var s: = active
	for sc in front.sectors:
		sc.town = ""
		sc.city = false
	_courses = []
	_into = []
	_salt = 0
	_wild_ci = -1
	var mr: Rect2 = OneMapFront.map_rect(front)
	_lay_depots(front, s, mr)
	_lay_courses(front, s, mr)
	_net = _build_net(front)


	_lowlands = []
	_low_cells = {}
	if bool(MAPGEN_LOOK.lowlands()):
		_lay_lowlands(front, s, mr)
	front.set_meta(&"lowlands", _lowlands.duplicate())
	if UserArgs.args.has("--balkalog"):
		var total: = 0.0
		for ll: Array in _lowlands:
			var pl: PackedVector2Array = ll[0]
			for m in range(1, pl.size()):
				total += pl[m - 1].distance_to(pl[m])
		print("[lowlands] %s: %d gullies, %.0f m, off %d rivers (on %s)" % [s.code(), _lowlands.size(), total, _courses.size(), 
			str(MAPGEN_LOOK.lowlands())])
	_place(front, s, mr, rng)




static func _lay_depots(front, s: Settings, mr: Rect2) -> void :
	var w: = mr.size.x
	var lo: = mr.position
	var hi: = mr.end
	var kind: = s.starts
	if kind == Starts.ANY:
		kind = Starts.FACING if _h01(s.seed, DICE_STARTS, 1) < 0.5 else Starts.ACROSS
	var sh: = (_h01(s.seed, DICE_STARTS, 2) * 2.0 - 1.0) * (0.17 if s.starts != Starts.ANY else 0.26)
	if not lane.is_empty():
		kind = Starts.FACING
		sh = 0.0

	if s.urban:
		kind = Starts.FACING
		sh = 0.0

	if WildFlank.on(s):
		kind = Starts.FACING
		sh = 0.0
	var y0: = hi.y - RAIL_IN
	var y1: = lo.y + RAIL_IN
	if kind == Starts.FACING:
		front.depots[0] = Vector2(mr.get_center().x + sh * w, y0)
		front.depots[1] = Vector2(mr.get_center().x - sh * w, y1)
	else:
		var flip: = _h01(s.seed, DICE_STARTS, 3) < 0.5
		var off: = w * (0.24 + 0.06 * absf(sh))
		front.depots[0] = Vector2((lo.x + off) if flip else (hi.x - off), y0)
		front.depots[1] = Vector2((hi.x - off) if flip else (lo.x + off), y1)





static func _lay_courses(front, s: Settings, mr: Rect2) -> void :

	if WildFlank.on(s):
		_courses.append(WildFlank.course(mr, s.seed))
		_into.append(-1)
		_wild_ci = _courses.size() - 1
		return
	if s.rivers <= 0:
		return
	var city: = mr.get_center() if s.cities > 0 or s.towns > 0 else Vector2.INF
	var g: = _Grid.new(mr.grow(WATER_CELL * 2.0), WATER_CELL)
	for j in g.h:
		for i in g.w:
			var p: = g.at(i, j)
			var r: = relief_at(s.seed, p)
			var c: = 1.0 + WATER_CLIMB * r * r
			for d: Vector2 in front.depots:
				var dd: = p.distance_to(d)
				if dd < WATER_RAIL_KEEP:
					c += 400.0 * (1.0 - dd / WATER_RAIL_KEEP) + 40.0
			if city != Vector2.INF:
				var dc: = p.distance_to(city)
				var keep: = CITY_R + WATER_CITY_KEEP
				if dc < keep:
					c += 300.0 * (1.0 - dc / keep) + 60.0


				if not old_edge_sites and dc < (CITY_R if s.big() > 0 else TOWN_R) + 20.0 + WATER_HW.y + MEANDER.y\
				+ WATER_CELL * 0.75:
					c += 3000.0



			c += _edge_run_cost(p, mr)
			g.cost[j * g.w + i] = c


	var across: = _h01(s.seed, DICE_WATER, 1) < 0.5 and s.rivers < 2
	var main: = _course_edge_to_edge(g, mr, across, s.seed, 0)
	if main.size() < 2:
		return
	_courses.append(main)
	_into.append(-1)
	if s.rivers >= 2:
		var trib: = _tributary(g, mr, main, false, s.seed, front.depots)
		if trib.size() >= 2:
			_courses.append(trib)
			_into.append(0)




static func _edge_run_cost(p: Vector2, mr: Rect2) -> float:
	if old_edge_sites:
		return 0.0


	var band: = maxf(WATER_EDGE_RUN, mr.size.x * WATER_EDGE_SHARE)
	var de: = _edge_d(p, mr)
	if de >= band:
		return 0.0
	return 160.0 * clampf((band - maxf(de, 0.0)) / (band * 0.5), 0.0, 1.0) + (200.0 if de < 0.0 else 0.0)




static func _course_edge_to_edge(g: _Grid, mr: Rect2, across: bool, seed: int, salt: int) -> PackedVector2Array:
	var starts: Array[int] = []
	var goals: = {}
	var band: = Vector2(0.38, 0.62) if across else Vector2(0.28, 0.72)
	if across:
		for j in g.h:
			var t: = (g.at(0, j).y - mr.position.y) / mr.size.y
			if t > band.x and t < band.y:
				starts.append(j * g.w)
				goals[j * g.w + g.w - 1] = true
	else:
		for i in g.w:
			var t: = (g.at(i, 0).x - mr.position.x) / mr.size.x
			if t > band.x and t < band.y:
				starts.append(i)
				goals[(g.h - 1) * g.w + i] = true
	if starts.is_empty():
		return PackedVector2Array()

	var best: = starts[0]
	var bv: = INF
	for k in starts:
		var v: float = g.cost[k] + _h01(seed, DICE_WATER, 10 + salt, k) * 6.0
		if v < bv:
			bv = v
			best = k
	var path: = g.cheapest(best, goals)
	return _shape_course(g, path, mr, seed, salt)





static func _tributary(g: _Grid, mr: Rect2, main: PackedVector2Array, from_ns: bool, seed: int, 
		depots: Array) -> PackedVector2Array:
	var starts: Array[int] = []
	var top: = _h01(seed, DICE_WATER, 20) < 0.5

	var mid_main: Vector2 = main[main.size() / 2]
	if not from_ns:
		top = (mid_main.x - mr.position.x) > (mr.end.x - mid_main.x)
	else:
		top = (mid_main.y - mr.position.y) > (mr.end.y - mid_main.y)
	if from_ns:
		var j: = 0 if top else g.h - 1
		for i in g.w:
			var t: = (g.at(i, j).x - mr.position.x) / mr.size.x
			if t > 0.25 and t < 0.75:
				starts.append(j * g.w + i)
	else:
		var i: = 0 if top else g.w - 1
		for j in g.h:
			var t: = (g.at(i, j).y - mr.position.y) / mr.size.y
			if t > 0.3 and t < 0.7:
				starts.append(j * g.w + i)
	var inside: Array[int] = []
	for k in main.size():
		if mr.grow(-120.0).has_point(main[k]):
			inside.append(k)
	if inside.size() < 10 or starts.is_empty():
		return PackedVector2Array()
	var opts: Array[Vector2] = []
	for q in range(int(inside.size() * 0.3), int(inside.size() * 0.7)):
		var p: Vector2 = main[inside[q]]
		var off: = true
		for d: Vector2 in depots:
			if p.distance_to(d) < 380.0:
				off = false
		if off:
			opts.append(p)
	if opts.is_empty():
		return PackedVector2Array()
	var mouth: Vector2 = opts[int(_h01(seed, DICE_WATER, 22) * opts.size()) % opts.size()]
	var gc: = g.cell_of(mouth)
	if gc < 0:
		return PackedVector2Array()
	var goals: = {gc: true}
	var dry: Array[int] = []
	for k in starts:

		if g.cost[k] - _edge_run_cost(g.at(k % g.w, k / g.w), mr) < 40.0:
			dry.append(k)
	if dry.is_empty():
		return PackedVector2Array()
	var keep_cost: = g.cost.duplicate()
	for j in g.h:
		for i in g.w:
			var c: = g.at(i, j)
			if c.distance_to(mouth) < TRIB_MOUTH_FREE:
				continue
			var dm: = INF
			for k in range(0, main.size(), 4):
				dm = minf(dm, c.distance_to(main[k]))
			if dm < TRIB_BAND:
				g.cost[j * g.w + i] += 260.0 * (1.0 - dm / TRIB_BAND) + 20.0
	var src: int = dry[int(_h01(seed, DICE_WATER, 21) * dry.size()) % dry.size()]
	var path: = g.cheapest(src, goals)
	g.cost = keep_cost
	if path.size() < 4:
		return PackedVector2Array()
	var shaped: = _shape_course(g, path, mr, seed, 1)

	var end: = shaped[shaped.size() - 1]
	var near: = main[0]
	for q in main:
		if q.distance_squared_to(end) < near.distance_squared_to(end):
			near = q
	if near.distance_to(end) > 1.0:
		shaped.append(near)
	return shaped




static func _shape_course(g: _Grid, path: PackedInt32Array, mr: Rect2, seed: int, salt: int) -> PackedVector2Array:
	var pts: = PackedVector2Array()
	for k in range(0, path.size(), 3):
		pts.append(g.at(path[k] %g.w, path[k] / g.w))
	if path.size() > 0 and (path.size() - 1) % 3 != 0:
		pts.append(g.at(path[path.size() - 1] %g.w, path[path.size() - 1] / g.w))
	if pts.size() < 2:
		return PackedVector2Array()
	pts = FrontNature.smooth(_chaikin(_chaikin(_chaikin(pts))), 40.0)

	var amp: = lerpf(MEANDER.x, MEANDER.y, _h01(seed, DICE_WATER, 30 + salt))
	var wl: = lerpf(MEANDER_WL.x, MEANDER_WL.y, _h01(seed, DICE_WATER, 31 + salt))
	var ph: = _h01(seed, DICE_WATER, 32 + salt) * TAU
	var total: = 0.0
	var out: = PackedVector2Array([pts[0]])
	for k in range(1, pts.size()):
		total += pts[k].distance_to(pts[k - 1])
	var run: = 0.0
	for k in range(1, pts.size() - 1):
		run += pts[k].distance_to(pts[k - 1])
		var d: = (pts[k + 1] - pts[k - 1]).normalized()
		var n: = Vector2( - d.y, d.x)
		var env: = clampf(minf(run, total - run) / 200.0, 0.0, 1.0)
		out.append(pts[k] + n * sin(run / wl * TAU + ph) * amp * env)
	out.append(pts[pts.size() - 1])

	out = _extend_out(out, mr)
	return out


static func _extend_out(pts: PackedVector2Array, mr: Rect2) -> PackedVector2Array:
	var out: = pts.duplicate()
	for end in 2:
		var i: = 0 if end == 0 else out.size() - 1
		var j: = 1 if end == 0 else out.size() - 2
		if mr.grow(-30.0).has_point(out[i]):
			continue
		var d: = (out[i] - out[j]).normalized()
		var tip: = out[i] + d * WATER_OUT
		if end == 0:
			out.insert(0, tip)
		else:
			out.append(tip)
	return out


static func _chaikin(pts: PackedVector2Array) -> PackedVector2Array:
	if pts.size() < 3:
		return pts
	var out: = PackedVector2Array([pts[0]])
	for k in pts.size() - 1:
		out.append(pts[k].lerp(pts[k + 1], 0.25))
		out.append(pts[k].lerp(pts[k + 1], 0.75))
	out.append(pts[pts.size() - 1])
	return out











static func _lay_lowlands(front, s: Settings, mr: Rect2) -> void :
	var inner: = mr.grow(-30.0)
	var size_i: = clampi(int(s.size), 0, 2)
	var every: = float(MAPGEN_LOOK.LOWLAND_EVERY)
	var len_r: Vector2 = MAPGEN_LOOK.LOWLAND_LEN
	var id: = 0
	for ci in _courses.size():
		if ci == _wild_ci:
			continue
		var pts: = _resample(_courses[ci], 20.0)
		var next: = every * lerpf(0.35, 1.0, _h01(s.seed, DICE_LOWLANDS, ci, 1))
		var run: = 0.0
		for k in range(1, pts.size() - 1):
			run += pts[k - 1].distance_to(pts[k])
			if run < next:
				continue
			run = 0.0
			id += 1
			next = every * lerpf(0.7, 1.3, _h01(s.seed, DICE_LOWLANDS, id, 2))
			var tan: = (pts[k + 1] - pts[k - 1]).normalized()
			var side: = 1.0 if _h01(s.seed, DICE_LOWLANDS, id, 3) < 0.5 else -1.0
			var nrm: = Vector2( - tan.y, tan.x) * side
			var root: = pts[k] + nrm * (WATER_HW.y + 22.0)
			if not inner.has_point(root) or water_d(root) < 8.0:
				continue
			_grow_lowland(s, root, nrm.angle(), lerpf(len_r.x, len_r.y, _h01(s.seed, DICE_LOWLANDS, id, 4)), inner, id, 0, -1)

	var want_edge: = int(MAPGEN_LOOK.LOWLAND_EDGE_ROOTS[size_i])
	if _lowlands.size() < want_edge:
		var cand: Array = []
		var perim: = 2.0 * (inner.size.x + inner.size.y)
		var t: = 0.0
		while t < perim:
			var q: = _on_rect(inner, t)
			cand.append([relief_at(s.seed, q), q, t])
			t += 80.0
		cand.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		var roots: Array[Vector2] = []
		for c: Array in cand:
			if roots.size() >= want_edge - _lowlands.size():
				break
			var q: Vector2 = c[1]
			var far: = true
			for rq in roots:
				if rq.distance_to(q) < 500.0:
					far = false
			if not far or water_d(q) < 60.0:
				continue
			roots.append(q)
			id += 1
			var inward: = (inner.get_center() - q).normalized()
			_grow_lowland(s, q + inward * 20.0, inward.angle(), lerpf(len_r.x, len_r.y, _h01(s.seed, DICE_LOWLANDS, id, 4)), 
				inner, id, 0, -1)






static func _grow_lowland(s: Settings, from: Vector2, th0: float, length: float, inner: Rect2, id: int, rank: int, 
		parent: int) -> void :
	var step: = float(MAPGEN_LOOK.LOWLAND_STEP)
	var merge: = float(MAPGEN_LOOK.LOWLAND_MERGE)
	var line: = PackedVector2Array([from])
	var p: = from
	var th: = th0
	var run: = 0.0
	var k: = 0
	var joined: = false


	var out_m: = float(MAPGEN_LOOK.LOWLAND_OUT)
	var away: = Vector2.from_angle(th0)
	while run < length:
		var g: = _uphill(s.seed, p)
		var pull: = 0.08 if run < out_m else 0.3
		if g.length() > 0.0003:
			var want: = g.angle()

			if rank == 0 and Vector2.from_angle(want).dot(away) < -0.2:
				want = th0
			th = lerp_angle(th, want, pull)
		th += (_h01(s.seed, DICE_LOWLANDS, id * 101 + k, 5) - 0.5) * 0.5
		var q: = p + Vector2.from_angle(th) * step
		k += 1
		run += step
		if not inner.has_point(q):
			break
		if run > out_m and water_d(q) < 15.0:
			break

		if q.distance_to(inner.get_center()) < float(MAPGEN_LOOK.LOWLAND_MIDDLE_KEEP):
			break


		var knot: = false
		for m in range(0, line.size() - 4):
			if line[m].distance_to(q) < step * 1.8:
				knot = true
				break
		if knot:
			break
		if run > 80.0:
			var hit: = _lowland_near(q, merge, parent)
			if hit != Vector2.INF:
				line.append(hit)
				joined = true
				break
		line.append(q)
		p = q
	if line.size() < 4:
		return
	_lowlands.append([line, rank])
	var me: = _lowlands.size() - 1
	for m in range(0, line.size(), 2):
		_low_file(line[m], me)
	if rank >= 2 or joined and line.size() < 8:
		return

	var fe: = maxi(2, int(float(MAPGEN_LOOK.LOWLAND_FORK_EVERY) / step))
	var fl: Vector2 = MAPGEN_LOOK.LOWLAND_FORK_LEN
	var chance: = float(MAPGEN_LOOK.LOWLAND_FORK) * (1.0 if rank == 0 else 0.4)
	var j: = fe


	while j < int(float(line.size()) * 0.65):
		if _h01(s.seed, DICE_LOWLANDS, id * 37 + j, 6) < chance:
			var side: = 1.0 if _h01(s.seed, DICE_LOWLANDS, id * 37 + j, 7) < 0.5 else -1.0
			var dirv: = (line[j + 1] - line[j]).angle() + side * lerpf(0.65, 1.15, _h01(s.seed, DICE_LOWLANDS, id * 37 + j, 8))
			_grow_lowland(s, line[j], dirv, run * lerpf(fl.x, fl.y, _h01(s.seed, DICE_LOWLANDS, id * 37 + j, 9)), inner, 
				id * 7 + j + 1, rank + 1, me)
		j += fe + int(_h01(s.seed, DICE_LOWLANDS, id * 37 + j, 10) * float(fe))



static func _uphill(seed: int, p: Vector2) -> Vector2:
	const D: = 45.0
	return Vector2(relief_at(seed, p + Vector2(D, 0.0)) - relief_at(seed, p - Vector2(D, 0.0)), 
		relief_at(seed, p + Vector2(0.0, D)) - relief_at(seed, p - Vector2(0.0, D)))


static func _low_file(p: Vector2, li: int) -> void :
	var c: = Vector2i(int(floor(p.x / 100.0)), int(floor(p.y / 100.0)))
	if not _low_cells.has(c):
		_low_cells[c] = []
	(_low_cells[c] as Array).append([p, li])



static func _lowland_near(p: Vector2, r: float, but: int) -> Vector2:
	var c: = Vector2i(int(floor(p.x / 100.0)), int(floor(p.y / 100.0)))
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			for e: Array in _low_cells.get(c + Vector2i(dx, dy), []):
				if int(e[1]) != but and (e[0] as Vector2).distance_to(p) < r:
					return e[0]
	return Vector2.INF



static func lowland_d(p: Vector2) -> float:
	var c: = Vector2i(int(floor(p.x / 100.0)), int(floor(p.y / 100.0)))
	var best: = INF
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			for e: Array in _low_cells.get(c + Vector2i(dx, dy), []):
				best = minf(best, (e[0] as Vector2).distance_to(p))
	return best



static func _resample(line: PackedVector2Array, step: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	if line.size() < 2:
		return line.duplicate()
	out.append(line[0])
	var carry: = 0.0
	for k in range(1, line.size()):
		var a: = line[k - 1]
		var b: = line[k]
		var l: = a.distance_to(b)
		var t: = step - carry
		while t <= l:
			out.append(a.lerp(b, t / l))
			t += step
		carry = l - (t - step)
	if out[out.size() - 1].distance_to(line[line.size() - 1]) > 1.0:
		out.append(line[line.size() - 1])
	return out



static func _on_rect(r: Rect2, t: float) -> Vector2:
	var w: = r.size.x
	var h: = r.size.y
	if t < w:
		return r.position + Vector2(t, 0.0)
	if t < w + h:
		return r.position + Vector2(w, t - w)
	if t < 2.0 * w + h:
		return r.position + Vector2(w - (t - w - h), h)
	return r.position + Vector2(0.0, h - (t - 2.0 * w - h))


static func water_d(p: Vector2) -> float:
	var best: = INF
	for c: PackedVector2Array in _courses:
		for k in range(1, c.size()):
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, c[k - 1], c[k])))
	return best - WATER_HW.y if best < INF else INF






static func _place(front, s: Settings, mr: Rect2, rng: RandomNumberGenerator) -> void :
	if not lane.is_empty():
		_place_lane(front, s, rng)
		return
	var used: = {}
	var taken: Array = []
	var ci: int = OneMapFront.centre_sector(front)
	var k: = minf(1.0, mr.size.x / 2240.0)
	var apart: = maxf(APART * k, APART_MIN)


	if EAST_COUNTRY.on():
		apart = EAST_COUNTRY.apart()
	var city_apart: = maxf(CITY_APART * k, CITY_R + APART_MIN)
	var mid: = mr.get_center()
	var axis: Vector2 = (front.depots[0] - front.depots[1]).normalized()

	var want_cities: = s.big()
	var plain_left: = s.cities

	var town_mid: = s.big() == 0 and s.towns > 0 and ci >= 0




	var aside: = Vector2.INF
	var aside_side: = 0.0
	if bool(MAPGEN_LOOK.city_aside()) and s.big() > 0 and s.towns > 0 and ci >= 0:
		var got: = _aside_spot(front, s, mr, ci)
		if not got.is_empty():
			aside = got.at
			aside_side = float(got.side)
			town_mid = true
	if town_mid:
		_name_place(front, ci, false, used, rng)
		front.sectors[ci].centre = Vector2((float(front.sectors[ci].c) + 0.5) * CampaignFront.SECTOR, 
			(float(front.sectors[ci].r) + 0.5) * CampaignFront.SECTOR)
		taken.append([front.sectors[ci].centre, false, ci])
	if want_cities > 0 and ci >= 0 and aside != Vector2.INF:
		var ai: int = front.sector_index(int(floor(aside.x / CampaignFront.SECTOR)), int(floor(aside.y / CampaignFront.SECTOR)))
		_take(front, {"sector": ai, "at": aside}, true, used, taken, rng)
		front.sectors[ai].industrial = plain_left <= 0
		plain_left -= 1
		want_cities -= 1


		if want_cities > 0:
			var got2: = _aside_spot(front, s, mr, ci, - aside_side)
			if not got2.is_empty() and (got2.at as Vector2).distance_to(aside) >= CITY_APART * minf(1.0, mr.size.x / 2240.0):
				var a2: Vector2 = got2.at
				var ai2: int = front.sector_index(int(floor(a2.x / CampaignFront.SECTOR)), int(floor(a2.y / CampaignFront.SECTOR)))
				if ai2 != ai:
					_take(front, {"sector": ai2, "at": a2}, true, used, taken, rng)
					front.sectors[ai2].industrial = plain_left <= 0
					plain_left -= 1
					want_cities -= 1
	elif want_cities > 0 and ci >= 0:
		_name_place(front, ci, true, used, rng)
		front.sectors[ci].centre = Vector2((float(front.sectors[ci].c) + 0.5) * CampaignFront.SECTOR, 
			(float(front.sectors[ci].r) + 0.5) * CampaignFront.SECTOR)
		taken.append([front.sectors[ci].centre, true, ci])
		front.sectors[ci].industrial = plain_left <= 0
		plain_left -= 1
		want_cities -= 1

	if WildFlank.on(s) and want_cities > 0 and s.industrial > 0:
		var wat: = WildFlank.works_at(mr)
		var wi: int = front.sector_index(int(wat.x / CampaignFront.SECTOR), int(wat.y / CampaignFront.SECTOR))
		if wi >= 0 and wi != ci and front.sectors[wi].town == "":
			_take(front, {"sector": wi, "at": wat}, true, used, taken, rng)
			front.sectors[wi].industrial = true
			plain_left -= 1
			want_cities -= 1

	var cand_t: Array = []
	var cand_c: Array = []
	for sc in front.sectors:
		if sc.i == ci and s.big() > 0:
			continue


		var room_of: Array = taken if bool(MAPGEN_LOOK.lowlands()) else []
		var bt: = _best_spot(front, s, sc, mr, false, sc.i == ci, room_of)
		if not bt.is_empty():
			cand_t.append(bt)
		if want_cities > 0 and sc.i != ci:
			var bc: = _best_spot(front, s, sc, mr, true, false, room_of)
			if not bc.is_empty():
				cand_c.append(bc)
	for _n in want_cities:

		var pick: = _pick(cand_c, taken, city_apart, true, -1, axis, mid, front.depots[0], -1.0, front.depots[1])
		if pick.is_empty():
			break
		_take(front, pick, true, used, taken, rng)
		front.sectors[int(pick.sector)].industrial = plain_left <= 0
		plain_left -= 1
	var side: = 0 if _h01(s.seed, DICE_PLACES, 1) < 0.5 else 1
	var even: = -1.0
	for n in (s.towns - 1 if town_mid else s.towns):
		var home: Vector2 = front.depots[side]

		var left: = s.towns - 1 if town_mid else s.towns
		var odd: = left % 2 == 1 and n == left - 1
		var other: Vector2 = front.depots[1 - side] if odd else Vector2.INF
		var pick: Dictionary = {}
		var gap: = apart

		if EAST_COUNTRY.on():
			pick = _east_pick(front, cand_t, taken, apart, side, axis, mid, home, even, other, odd)
		while pick.is_empty() and gap >= APART_MIN * 0.999:
			if not odd:
				pick = _pick(cand_t, taken, gap, false, side, axis, mid, home, even)
			if pick.is_empty():
				pick = _pick(cand_t, taken, gap, false, -1, axis, mid, home, -1.0 if odd else even, other)
			if pick.is_empty():
				gap *= 0.88
		if pick.is_empty():
			break
		_take(front, pick, false, used, taken, rng)

		even = (pick.at as Vector2).distance_to(home) if even < 0.0 else -1.0
		side = 1 - side






static func _aside_spot(front, s: Settings, mr: Rect2, ci: int, only: = 0.0) -> Dictionary:
	var d0: Vector2 = front.depots[0]
	var d1: Vector2 = front.depots[1]
	var axis: = (d1 - d0).normalized()
	var perp: = Vector2( - axis.y, axis.x)
	var mid: = (d0 + d1) * 0.5
	var keep: = CITY_R + EDGE_KEEP * clampf(mr.size.x / 2240.0, 0.6, 1.0)
	var room: = mr.grow( - keep)
	var k: Vector2 = MAPGEN_LOOK.CITY_ASIDE
	var first: = 1.0 if _h01(s.seed, DICE_PLACES, 77) < 0.5 else -1.0
	var sides: Array = [first, - first] if only == 0.0 else [only]
	for side: float in sides:
		var reach: = 0.0
		while room.has_point(mid + perp * side * (reach + 10.0)):
			reach += 10.0
		if reach < 60.0:
			continue
		var f: = lerpf(k.x, k.y, _h01(s.seed, DICE_PLACES, 78))
		while f >= 0.45:

			if reach * f < float(MAPGEN_LOOK.CITY_ASIDE_MIN):
				break
			var p: = mid + perp * side * reach * f
			var si: int = front.sector_index(int(floor(p.x / CampaignFront.SECTOR)), int(floor(p.y / CampaignFront.SECTOR)))

			if si >= 0 and si != ci and water_d(p) >= CITY_R + WATER_KEEP and lowland_d(p) >= CITY_R + 25.0:
				return {"at": p, "side": side}
			f -= 0.05
	return {}









const EAST_FLOOR: = 279.0


static func _east_pick(front, cand: Array, taken: Array, apart: float, side: int, axis: Vector2, mid: Vector2, 
		home: Vector2, even: float, other: Vector2, odd: bool) -> Dictionary:
	var inner: Array = []
	for c: Dictionary in cand:
		var sc = front.sectors[int(c.sector)]
		if int(sc.c) > 0 and int(sc.r) > 0 and int(sc.c) < OneMapFront.GRID - 1 and int(sc.r) < OneMapFront.GRID - 1:
			inner.append(c)


	var tries: Array = [[inner, false], [cand, false]] if odd else [[inner, true], [cand, true], [inner, false], [cand, false]]
	for t: Array in tries:
		var gap: = apart
		while true:
			var pick: Dictionary = {}
			if bool(t[1]):
				pick = _pick(t[0], taken, gap, false, side, axis, mid, home, even)
			else:
				pick = _pick(t[0], taken, gap, false, -1, axis, mid, home, -1.0 if odd else even, other)
			if not pick.is_empty():
				return pick
			if gap <= EAST_FLOOR:
				break
			gap = maxf(gap * 0.88, EAST_FLOOR)
	return {}





static func _place_lane(front, s: Settings, rng: RandomNumberGenerator) -> void :
	var used: = {}
	var taken: Array = []
	var ci: int = OneMapFront.centre_sector(front)
	var a: Vector2 = front.depots[1]
	var b: Vector2 = front.depots[0]
	var left: = s.towns
	for st in lane.get("stations", []):
		var at: = a.lerp(b, clampf(float(st), 0.05, 0.95))
		var i: int = front.sector_index(int(at.x / CampaignFront.SECTOR), int(at.y / CampaignFront.SECTOR))
		if i < 0 or front.sectors[i].town != "":
			continue
		var city: bool = s.cities > 0 and i == ci
		if not city and left <= 0:
			continue
		if i == ci:
			at = Vector2((float(front.sectors[ci].c) + 0.5) * CampaignFront.SECTOR, 
				(float(front.sectors[ci].r) + 0.5) * CampaignFront.SECTOR)
		_take(front, {"sector": i, "at": at}, city, used, taken, rng)
		if not city:
			left -= 1



static func _best_spot(front, s: Settings, sc, mr: Rect2, city: bool, middle_only: = false, room_of: Array = []) -> Dictionary:
	var r: = CITY_R if city else TOWN_R
	var cell: = Rect2(Vector2(float(sc.c), float(sc.r)) * CampaignFront.SECTOR, Vector2.ONE * CampaignFront.SECTOR)
	var keep: = r + EDGE_KEEP * clampf(mr.size.x / 2240.0, 0.6, 1.0)


	var east: bool = EAST_COUNTRY.on()
	if east:
		keep = maxf(keep, EAST_COUNTRY.edge_keep(mr.size.x))
	var inner: = cell.grow( - r * 0.5).intersection(mr.grow( - keep))

	if middle_only:
		inner = Rect2(cell.get_center() - Vector2.ONE * PLACE_STEP * 0.5, Vector2.ONE * PLACE_STEP)
	if inner.size.x <= 1.0 or inner.size.y <= 1.0:
		return {}
	var corner: = CORNER_KEEP_K * mr.size.x
	var best: Dictionary = {}
	var bs: = - INF
	var y: = inner.position.y + PLACE_STEP * 0.5
	while y < inner.end.y:
		var x: = inner.position.x + PLACE_STEP * 0.5
		while x < inner.end.x:
			var p: = Vector2(x, y)
			x += PLACE_STEP
			if _near_corner(p, mr, corner):
				continue
			var off_rail: = true
			for d: Vector2 in front.depots:
				if p.distance_to(d) < RAIL_KEEP * clampf(mr.size.x / 2240.0, 0.62, 1.0):
					off_rail = false
			if not off_rail:
				continue
			var wd: = water_d(p)
			if wd < r + WATER_KEEP:
				continue


			var cramped: = false
			for t: Array in room_of:
				var need: = APART_MIN * 0.95
				if bool(t[1]) or city:
					need = CITY_R + TOWN_R + 160.0
				if p.distance_to(t[0]) < need:
					cramped = true
					break
			if cramped:
				continue

			if WildFlank.on(s) and WildFlank.closed_front(mr, s.seed, p, r + 60.0):
				continue



			if east and not middle_only and p.distance_to(mr.get_center()) < EAST_COUNTRY.apart():
				continue
			var sc_v: = _score(s, p, wd, r)

			if east:
				sc_v -= EAST_COUNTRY.pull(p, mr.get_center(), mr.size.x)
			if sc_v > bs:
				bs = sc_v
				best = {"sector": sc.i, "at": p, "score": sc_v}
		y += PLACE_STEP
	return best


static func _near_corner(p: Vector2, mr: Rect2, keep: float) -> bool:
	for c in [mr.position, Vector2(mr.end.x, mr.position.y), Vector2(mr.position.x, mr.end.y), mr.end]:
		if p.distance_to(c) < keep:
			return true
	return false




static func _score(s: Settings, p: Vector2, wd: float, r: float) -> float:
	var rel: = relief_at(s.seed, p)
	var grad: = absf(relief_at(s.seed, p + Vector2(60, 0)) - rel) + absf(relief_at(s.seed, p + Vector2(0, 60)) - rel)
	var v: = 1.0 - clampf(grad * 9.0, 0.0, 1.0) - 0.7 * absf(rel - 0.4)
	if wd < INF:
		var near: = wd - (r + 110.0)
		v += 0.8 * exp( - (near * near) / (2.0 * 120.0 * 120.0))

	if not _lowlands.is_empty():
		var ld: = lowland_d(p)
		if ld < r * float(MAPGEN_LOOK.TOWN_LOWLAND_ON):
			v -= 2.0
		elif ld < INF:
			var off: = ld - (r + float(MAPGEN_LOOK.TOWN_LOWLAND_AT))
			var sp: = float(MAPGEN_LOOK.TOWN_LOWLAND_SPREAD)
			v += float(MAPGEN_LOOK.TOWN_LOWLAND_K) * exp( - (off * off) / (2.0 * sp * sp))
	v += _h01(s.seed, DICE_PLACES, int(p.x), int(p.y)) * 0.35
	return v




static func _pick(cand: Array, taken: Array, apart: float, city: bool, side: int, axis: Vector2, 
		mid: Vector2, home: Vector2, even: float, other: = Vector2.INF) -> Dictionary:
	var best: Dictionary = {}
	var bs: = - INF
	for c: Dictionary in cand:
		var p: Vector2 = c.at
		var ok: = true
		for t: Array in taken:
			if int(t[2]) == int(c.sector):
				ok = false
				break
			var need: = apart
			if bool(t[1]) or city:
				need = maxf(apart, CITY_R + TOWN_R + 160.0)
			if p.distance_to(t[0]) < need:
				ok = false
				break
		if not ok:
			continue
		var on: = (p - mid).dot(axis)
		if side == 0 and on < -1.0:
			continue
		if side == 1 and on > 1.0:
			continue
		var v: float = c.score
		if city:
			v -= p.distance_to(mid) / 900.0

		if even >= 0.0 and home != Vector2.INF:
			v -= absf(p.distance_to(home) - even) / 110.0
		if other != Vector2.INF and home != Vector2.INF:


			v -= absf(p.distance_to(home) - p.distance_to(other)) / (40.0 if EastTowns.active() else 160.0)
		if v > bs:
			bs = v
			best = c
	return best


static func _take(front, pick: Dictionary, city: bool, used: Dictionary, taken: Array, rng: RandomNumberGenerator) -> void :
	var i: int = pick.sector
	_name_place(front, i, city, used, rng)
	front.sectors[i].centre = pick.at
	taken.append([pick.at, city, i])


static func _name_place(front, i: int, city: bool, used: Dictionary, rng: RandomNumberGenerator) -> void :
	var name: = ""
	for _try in 12:
		name = CampaignFront.TOWN_HEAD[rng.randi() % CampaignFront.TOWN_HEAD.size()]\
		+ CampaignFront.TOWN_TAIL[rng.randi() % CampaignFront.TOWN_TAIL.size()]
		if DesertMap.on:
			name = DesertMap.town_name(rng)
		if not used.has(name):
			break
	used[name] = true
	front.sectors[i].town = name
	front.sectors[i].city = city
	front.sectors[i].industrial = false









static func lay_roads(front, nature: FrontNature) -> Array[PackedVector2Array]:
	_map = front.map_rect()
	var nodes: Array[Vector2] = []
	var is_city: Array[bool] = []
	for i: int in front.towns():
		nodes.append(front.centre_of(i))
		is_city.append(front.is_city(i))
	var n: = nodes.size()

	var plan: Array = []
	var joined: = {}
	var mid: Vector2 = (front.depots[0] + front.depots[1]) * 0.5





	var strip: bool = not lane.is_empty() and not old_lane_roads




	var steppe: bool = bool(MAPGEN_LOOK.linear()) and not strip

	for side in 2:
		var home: Vector2 = front.depots[side]
		var best: = -1
		var bd: = INF
		for k in n:



			var d: = (home.distance_to(nodes[k]) if _courses.is_empty() or old_edge_sites else _join_cost(home, nodes[k]))\
			* (0.8 if is_city[k] else 1.0)
			if d < bd:
				bd = d
				best = k
		if best < 0:
			continue
		plan.append([home, nodes[best], 0.6])


		if steppe:
			var rear: = _out_past_edge(home, front.map_rect(), front.extent())
			if _crossings(home, rear) == 0:
				plan.append([home, rear, 0.4])
		var axis: Vector2 = (front.depots[side] - front.depots[1 - side]).normalized()
		var b2: = -1
		var bd2: = INF
		for k in n:
			if k == best or (nodes[k] - mid).dot(axis) < 0.0:
				continue
			var d: = home.distance_to(nodes[k]) if _courses.is_empty() or old_edge_sites else _join_cost(home, nodes[k])
			if d < bd2:
				bd2 = d
				b2 = k
		if b2 >= 0 and not strip and not steppe:
			plan.append([home, nodes[b2], 1.1])

	if n >= 2:
		var in_tree: = {0: true}
		while in_tree.size() < n:
			var ba: = -1
			var bb: = -1
			var bc: = INF
			for a: int in in_tree:
				for b in n:
					if in_tree.has(b):
						continue
					var c: = _join_cost(nodes[a], nodes[b])
					if c < bc:
						bc = c
						ba = a
						bb = b
			if bb < 0:
				break
			in_tree[bb] = true
			joined[Vector2i(mini(ba, bb), maxi(ba, bb))] = true
			plan.append([nodes[ba], nodes[bb], 1.3])

		var reach: = LOOP_MAX * maxf(0.6, float(front.map_rect().size.x) / 2240.0)
		var spare: Array = []
		for a in (0 if strip else n):
			for b in range(a + 1, n):
				if joined.has(Vector2i(a, b)):
					continue
				var len: = nodes[a].distance_to(nodes[b])
				if len < reach and _crossings(nodes[a], nodes[b]) <= 1:
					spare.append([len, a, b])
		spare.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))


		var deg: = {}
		for key: Vector2i in joined:
			deg[key.x] = int(deg.get(key.x, 0)) + 1
			deg[key.y] = int(deg.get(key.y, 0)) + 1
		var loops_left: = 1 if steppe else mini(spare.size(), maxi(1, n / 3))
		for k in spare.size():
			if loops_left <= 0:
				break
			var sp: Array = spare[k]
			if steppe and (int(deg.get(int(sp[1]), 0)) > 1 or int(deg.get(int(sp[2]), 0)) > 1):
				continue
			loops_left -= 1
			joined[Vector2i(int(sp[1]), int(sp[2]))] = true
			plan.append([nodes[sp[1]], nodes[sp[2]], 1.4])


	if steppe:
		_steppe_network(plan, nodes, front)
		_country_roads(plan, front)
		plan = _through_towns(plan, nodes)

	var mr: Rect2 = front.map_rect()
	var e: Vector2 = front.extent()


	var has_out: = false
	if steppe:
		for j: Array in plan:
			if not mr.has_point(j[0]) or not mr.has_point(j[1]):
				has_out = true
	if n > 0 and not (steppe and has_out):
		var bk: = 0
		var bd: = INF
		for k in n:
			var d: = _edge_d(nodes[k], mr)
			if d < bd:
				bd = d
				bk = k
		var out_to: = _out_past_edge(nodes[bk], mr, e)


		if not old_edge_sites and _crossings(nodes[bk], out_to) > 0:
			var best_to: = Vector2.INF
			var best_k: = -1
			var best_d: = INF
			for k in n:
				var to2: = _out_dry(nodes[k], mr, e)
				if to2 != Vector2.INF and nodes[k].distance_to(to2) < best_d:
					best_d = nodes[k].distance_to(to2)
					best_to = to2
					best_k = k
			if best_k >= 0:
				bk = best_k
				out_to = best_to
		if strip:


			var rh: Vector2 = front.depots[1]
			plan.append([rh, _out_past_edge(rh, mr, e), 1.0])
		else:
			plan.append([nodes[bk], out_to, 1.0])


			if steppe:
				var by_edge: Array = []
				for k in n:
					if k != bk:
						by_edge.append([_edge_d(nodes[k], mr), k])
				by_edge.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
				var more: = int(MAPGEN_LOOK.EDGE_ROADS[clampi(int(active.size), 0, 2)]) if active != null else 1
				for be: Array in by_edge:
					if more <= 0 or float(be[0]) > mr.size.x * 0.3:
						break
					var to3: = _out_past_edge(nodes[int(be[1])], mr, e)
					if _crossings(nodes[int(be[1])], to3) > 0:
						continue
					plan.append([nodes[int(be[1])], to3, 1.0])
					more -= 1

	var ends: Array[Vector2] = nodes.duplicate()
	ends.append(front.depots[0])
	ends.append(front.depots[1])
	for ci in _courses.size():

		var need: = 0 if ci == _wild_ci else need_for(_courses[ci], int(_into[ci]), ends, mr)
		var have: = 0
		for j: Array in plan:
			have += _crossings_of(ci, j[0], j[1]) % 2
		var guard: = 0
		var overs: = 0
		while have < need and guard < 4:
			guard += 1
			var best: Array = []
			var bc: = INF
			for a in ends.size():
				for b in range(a + 1, ends.size()):
					if a >= n and b >= n:
						continue
					if _crossings_of(ci, ends[a], ends[b]) % 2 == 0 or _planned(plan, ends[a], ends[b])\
					or _near_junction(ends[a], ends[b]):
						continue
					var c: = _join_cost(ends[a], ends[b])
					if c < bc:
						bc = c
						best = [ends[a], ends[b]]
			if not best.is_empty():
				plan.append([best[0], best[1], 1.2])
				have += 1
				continue

			if not old_edge_sites:
				var legs: = _road_across(ci, ends, mr, e, overs)
				overs += 1
				if legs.is_empty():
					break
				for leg: Array in legs:
					plan.append([leg[0], leg[1], 1.0])
				have += 1
				continue
			var far: = _road_over(ci, ends, mr, e)
			if far.is_empty():
				break
			plan.append([far[0], far[1], 1.0])
			have += 1



	if steppe and bool(MAPGEN_LOOK.beside()) and nature != null:
		_gate_plan(plan, nodes, is_city, front, nature)


	var g: = _road_grid(front, nature, mr.grow(240.0).intersection(Rect2(Vector2.ZERO, e)), mr)
	var out: Array[PackedVector2Array] = []
	var salt: = 3000
	for j: Array in plan:

		var line: = _steppe_line(front, nature, j[0], j[1], float(j[2]), salt) if steppe else PackedVector2Array()
		if line.size() < 2:
			line = _lay_join(g, j[0], j[1])
		if tell_roads:
			print("[mgroads] join %d (%.0f, %.0f) -> (%.0f, %.0f): %d points%s" % [out.size(), (j[0] as Vector2).x, (j[0] as Vector2).y, 
				(j[1] as Vector2).x, (j[1] as Vector2).y, line.size(), "" if line.size() >= 2 else "  NOT LAID"])
		if line.size() < 2:


			if not _courses.is_empty() and not old_edge_sites:
				salt += 1
				continue
			line = nature.road_between(front, j[0], j[1], float(j[2]), salt)
		out.append(line)
		salt += 1




	if steppe and nature != null:
		_join_strays(front, nature, g, out, nodes, salt)
	return out








static func _join_strays(front, nature: FrontNature, g: _Grid, out: Array[PackedVector2Array], nodes: Array[Vector2], 
		salt: int) -> void :
	var anchors: Array = []
	for k in nodes.size():
		var spots: Array[Vector2] = [nodes[k]]
		var t: Dictionary = nature.town_at(nodes[k])
		if t.has("gen_gate"):
			spots.append(nodes[k] + (t.gen_gate[0] as Vector2))
			spots.append(nodes[k] + (t.gen_gate[1] as Vector2))
		anchors.append(spots)
	for side in 2:
		var ds: Array[Vector2] = [front.depots[side]]
		anchors.append(ds)
	for _round in 8:
		var n: = out.size()
		if n == 0:
			return
		var parent: = PackedInt32Array()
		parent.resize(n)
		for i in n:
			parent[i] = i
		for a in n:
			for b in range(a + 1, n):
				if _lines_meet(out[a], out[b]):
					var ra: = _root(parent, a)
					var rb: = _root(parent, b)
					if ra != rb:
						parent[ra] = rb
		var comp: Array[int] = []
		for spots: Array[Vector2] in anchors:
			var on: = -1
			for i in n:
				var line: PackedVector2Array = out[i]
				if line.size() < 2:
					continue
				for sp in spots:
					if line[0].distance_to(sp) < 40.0 or line[line.size() - 1].distance_to(sp) < 40.0:
						on = _root(parent, i)
						break
				if on >= 0:
					break
			comp.append(on)
		var count: = {}
		for c in comp:
			if c >= 0:
				count[c] = int(count.get(c, 0)) + 1
		var main: = -1
		var most: = -1
		for c in count:
			if int(count[c]) > most:
				most = int(count[c])
				main = int(c)
		var joined: = 0
		for ai in anchors.size():
			if comp[ai] == main and main >= 0:
				continue
			var pairs: Array = []
			for sp: Vector2 in anchors[ai]:
				for bi in anchors.size():
					if comp[bi] != main or main < 0:
						continue
					for tp: Vector2 in anchors[bi]:
						pairs.append([sp.distance_to(tp), sp, tp])
			pairs.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
			for pk in mini(4, pairs.size()):
				var from: Vector2 = pairs[pk][1]
				var to: Vector2 = pairs[pk][2]
				var line: = _steppe_line(front, nature, from, to, 1.0, salt)
				if line.size() < 2:
					line = _lay_join(g, from, to)
				salt += 1
				if line.size() >= 2:
					out.append(line)
					joined += 1
					if tell_roads:
						print("[mgroads] a stray joined: (%.0f, %.0f) -> (%.0f, %.0f)" % [from.x, from.y, to.x, to.y])
					break

			if joined > 0:
				break
		if joined == 0:
			return












static func _gate_plan(plan: Array, nodes: Array[Vector2], is_city: Array[bool], front, nature: FrontNature) -> void :
	var secs: Array[int] = front.towns()
	var mr: Rect2 = front.map_rect()
	for t: Dictionary in nature.towns:
		t.erase("gen_gate")
	for k in nodes.size():
		var c: = nodes[k]
		var dirs: Array[Vector2] = []
		for j: Array in plan:
			if (j[0] as Vector2) == c and (j[1] as Vector2) != c:
				dirs.append(((j[1] as Vector2) - c).normalized())
			elif (j[1] as Vector2) == c and (j[0] as Vector2) != c:
				dirs.append(((j[0] as Vector2) - c).normalized())
		if dirs.is_empty():
			continue

		var line: = dirs[0]
		var best: = -2.0
		for a in dirs.size():
			for b in range(a + 1, dirs.size()):
				var sc: = - dirs[a].dot(dirs[b])
				if sc > best:
					best = sc
					line = (dirs[a] - dirs[b]).normalized()
		var ax: = Vector2(1.0, 0.0) if absf(line.x) >= absf(line.y) else Vector2(0.0, 1.0)
		var nrm: = Vector2( - ax.y, ax.x)


		var m: = Vector2.ZERO
		for dv in dirs:
			m += dv
		var side: = signf(m.dot(nrm))
		if absf(m.dot(nrm)) < 0.2:
			side = 1.0 if _h01(int(front.seed), DICE_GATES, int(secs[k]), 0) < 0.5 else -1.0


		var ok: = true
		var far: = false
		for dv in dirs:
			if dv.dot(nrm * side) < -0.35:
				if absf(dv.dot(ax)) < 0.6:
					ok = false
				else:
					far = true
		if not ok:
			continue
		var t: Dictionary = nature.town_of(secs[k])
		if t.is_empty():
			continue

		var len_m: = float(MAPGEN_LOOK.CITY_GATE_LEN) if is_city[k] else float(t.get("radius", TOWN_R)) * float(MAPGEN_LOOK.GATE_LEN)
		if far:
			len_m += float(MAPGEN_LOOK.GATE_FAR_PAST)
		var off_m: = float(MAPGEN_LOOK.CITY_GATE_M) if is_city[k] else float(MAPGEN_LOOK.GATE_M)
		var g1: = c - ax * len_m + nrm * side * off_m
		var g2: = c + ax * len_m + nrm * side * off_m
		if not mr.grow(-30.0).has_point(g1) or not mr.grow(-30.0).has_point(g2)\
		or _crossings(c, g1) > 0 or _crossings(c, g2) > 0 or _crossings(g1, g2) > 0:
			continue

		var wet: = false
		for gk in 5:
			if water_d(g1.lerp(g2, float(gk) / 4.0)) < float(MAPGEN_LOOK.GATE_WATER):
				wet = true
		if wet:
			continue
		var to1: = 0
		var to2: = 0
		for j: Array in plan:
			for en in 2:
				if (j[en] as Vector2) != c:
					continue
				var other: Vector2 = j[1 - en]
				if (other - c).dot(ax) < 0.0:
					j[en] = g1
					to1 += 1
				else:
					j[en] = g2
					to2 += 1
		if to1 > 0 and to2 > 0:
			plan.append([g1, g2, 0.0])
		t["gen_gate"] = [g1 - c, g2 - c, side, to1 > 0, to2 > 0]











static func _steppe_network(plan: Array, nodes: Array[Vector2], front) -> void :
	var n: = nodes.size()
	if n == 0:
		return
	var mr: Rect2 = front.map_rect()
	var e: Vector2 = front.extent()
	var mid: = mr.get_center()
	var hub: = 0
	var hub_d: = INF
	for k in n:
		var d: float = nodes[k].distance_to(mid) * (0.6 if front.is_city(front.towns()[k]) else 1.0)

		if front.is_city(front.towns()[k]) and bool(MAPGEN_LOOK.city_aside()):
			d -= 100000.0
		if d < hub_d:
			hub_d = d
			hub = k
	var hp: Vector2 = nodes[hub]
	var spread: = deg_to_rad(float(MAPGEN_LOOK.HIGHWAY_SPREAD))
	for side in 4:
		var to: = _edge_out(hp, side, mr, e)
		var dir_a: = (to - hp).angle()
		var taken: = false
		for other: Vector2 in _ends_at(plan, hp):
			if absf(angle_difference(dir_a, (other - hp).angle())) < spread:
				taken = true
		if not taken and _crossings(hp, to) <= 1:
			plan.append([hp, to, 0.5])
	var on_spread: = deg_to_rad(float(MAPGEN_LOOK.ON_SPREAD))
	for k in n:
		var ends: = _ends_at(plan, nodes[k])
		if ends.size() != 1:
			continue
		var away: = (nodes[k] - (ends[0] as Vector2)).normalized()
		var best: = -1
		var best_d: = INF
		for q in n:
			if q == k:
				continue
			var v: Vector2 = nodes[q] - nodes[k]
			if v.length() < 60.0 or absf(angle_difference(v.angle(), away.angle())) > on_spread:
				continue
			if v.length() < best_d and v.length() < mr.size.x * 0.7 and _crossings(nodes[k], nodes[q]) <= 1:
				best_d = v.length()
				best = q
		if best >= 0:
			plan.append([nodes[k], nodes[best], 1.0])
			continue
		var out: = _edge_along(nodes[k], away, mr, e)
		if out != Vector2.INF and _crossings(nodes[k], out) == 0:
			plan.append([nodes[k], out, 0.8])







static func _country_roads(plan: Array, front) -> void :
	var mr: Rect2 = front.map_rect()
	var e: Vector2 = front.extent()
	var want: = int(MAPGEN_LOOK.COUNTRY_ROADS[clampi(int(active.size), 0, 2)]) if active != null else 1
	var sd: = int(front.seed)
	for r in want:
		var best: Array = []
		var best_score: = - INF
		for k in 24:
			var side: = int(_h01(sd, DICE_ROADS + 17, r, k) * 2.0)
			var fa: = lerpf(0.15, 0.85, _h01(sd, DICE_ROADS + 18, r, k))
			var fb: = lerpf(0.15, 0.85, _h01(sd, DICE_ROADS + 19, r, k))
			var a: = Vector2.ZERO
			var b: = Vector2.ZERO
			if side == 0:
				a = Vector2(mr.position.x - 60.0, mr.position.y + mr.size.y * fa)
				b = Vector2(mr.end.x + 60.0, mr.position.y + mr.size.y * fb)
			else:
				a = Vector2(mr.position.x + mr.size.x * fa, mr.position.y - 60.0)
				b = Vector2(mr.position.x + mr.size.x * fb, mr.end.y + 60.0)
			a = a.clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))
			b = b.clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))
			if _crossings(a, b) > 1 or water_d(a) < 70.0 or water_d(b) < 70.0:
				continue

			var score: = 0.0
			for t in 9:
				var q: = a.lerp(b, (float(t) + 0.5) / 9.0)
				var near: = INF
				for j: Array in plan:
					near = minf(near, Geometry2D.get_closest_point_to_segment(q, j[0], j[1]).distance_to(q))
				score += minf(near, 600.0)
			if score > best_score:
				best_score = score
				best = [a, b]
		if not best.is_empty():
			plan.append([best[0], best[1], 0.7])



static func _ends_at(plan: Array, p: Vector2) -> Array:
	var out: Array = []
	for j: Array in plan:
		if (j[0] as Vector2).distance_to(p) < 1.0:
			out.append(j[1])
		elif (j[1] as Vector2).distance_to(p) < 1.0:
			out.append(j[0])
	return out




static func _edge_out(p: Vector2, side: int, mr: Rect2, e: Vector2) -> Vector2:
	var to: = Vector2(mr.position.x - 60.0, p.y)
	var along: = Vector2(0, 1)
	match side:
		1:
			to = Vector2(mr.end.x + 60.0, p.y)
		2:
			to = Vector2(p.x, mr.position.y - 60.0)
			along = Vector2(1, 0)
		3:
			to = Vector2(p.x, mr.end.y + 60.0)
			along = Vector2(1, 0)
	to = to.clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))
	for k in 24:
		if water_d(to) > 70.0:
			break
		var dirn: = 1.0 if k % 2 == 0 else -1.0
		to = (to + along * dirn * 40.0 * float(k + 1)).clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))
	return to



static func _edge_along(p: Vector2, dirv: Vector2, mr: Rect2, e: Vector2) -> Vector2:
	if dirv.length_squared() < 0.0001:
		return Vector2.INF
	var t: = INF
	if dirv.x > 0.0001:
		t = minf(t, (mr.end.x - p.x) / dirv.x)
	elif dirv.x < -0.0001:
		t = minf(t, (mr.position.x - p.x) / dirv.x)
	if dirv.y > 0.0001:
		t = minf(t, (mr.end.y - p.y) / dirv.y)
	elif dirv.y < -0.0001:
		t = minf(t, (mr.position.y - p.y) / dirv.y)
	if t == INF or t < 0.0:
		return Vector2.INF
	var to: = (p + dirv * (t + 60.0)).clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))
	return to if water_d(to) > 40.0 else Vector2.INF




static func _through_towns(plan: Array, nodes: Array[Vector2]) -> Array:
	var out: Array = []
	var have: = {}
	for j: Array in plan:
		var a: Vector2 = j[0]
		var b: Vector2 = j[1]
		var ab: = b - a
		var l2: = ab.length_squared()
		var on: Array = []
		if l2 > 1.0:
			for q: Vector2 in nodes:
				if q.distance_to(a) < 30.0 or q.distance_to(b) < 30.0:
					continue
				var t: = (q - a).dot(ab) / l2
				if t < 0.12 or t > 0.88:
					continue
				if (a + ab * t).distance_to(q) <= float(MAPGEN_LOOK.THROUGH_M):
					on.append([t, q])
		on.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		var pts: Array[Vector2] = [a]
		for o: Array in on:
			pts.append(o[1])
		pts.append(b)
		for k in range(1, pts.size()):
			var key: = "%d,%d|%d,%d" % [roundi(minf(pts[k - 1].x, pts[k].x)), roundi(pts[k - 1].y if pts[k - 1].x <= pts[k].x else pts[k].y), 
				roundi(maxf(pts[k - 1].x, pts[k].x)), roundi(pts[k].y if pts[k - 1].x <= pts[k].x else pts[k - 1].y)]
			if have.has(key):
				continue
			have[key] = true
			out.append([pts[k - 1], pts[k], j[2]])
	return out





static func _steppe_line(front, nature: FrontNature, a: Vector2, b: Vector2, wander_k: float, salt: int) -> PackedVector2Array:
	if nature == null or _crossings(a, b) > 0:
		return PackedVector2Array()


	var line: = PackedVector2Array()
	if wander_k > 0.0 and bool(MAPGEN_LOOK.lattice_roads()):
		line = _lattice_line(front, nature, a, b, salt)
	if line.size() < 2:
		line = nature.road_between(front, a, b, wander_k, salt)
	if line.size() < 2:
		return PackedVector2Array()
	var wn = front.get("river_net")
	if wn != null:
		for k in range(1, line.size()):
			var p0: = line[k - 1]
			var p1: = line[k]
			var steps: = maxi(1, int(ceil(p0.distance_to(p1) / 12.0)))
			for i in steps + 1:
				if not wn.clear(p0.lerp(p1, float(i) / float(steps)), 16.0):
					return PackedVector2Array()
	return line









static func _lattice_line(front, nature: FrontNature, a: Vector2, b: Vector2, salt: int) -> PackedVector2Array:
	var ang: = _lattice_angle(int(front.seed))
	var u: = Vector2.from_angle(ang)
	var n: = Vector2( - u.y, u.x)
	var d: = b - a
	var du: = d.dot(u)
	var dn: = d.dot(n)
	var off: = atan2(absf(dn), absf(du))
	var slack: = deg_to_rad(float(MAPGEN_LOOK.LATTICE_SLACK))
	if off < slack or PI * 0.5 - off < slack:
		return _legs([a, b])


	var snap: = deg_to_rad(float(MAPGEN_LOOK.LATTICE_SNAP))
	if off >= snap and PI * 0.5 - off >= snap:
		return PackedVector2Array()
	var along_u: = absf(du) >= absf(dn)
	var major: = u * du if along_u else n * dn
	var minor: = n * dn if along_u else u * du
	var tries: Array = []
	var first_major: = _h01(int(front.seed), DICE_ROADS, salt, 12) < 0.5
	tries.append([a, a + (major if first_major else minor), b])
	tries.append([a, a + (minor if first_major else major), b])
	for corners: Array in tries:


		var dry: = true
		for ci in range(1, corners.size()):
			if _crossings(corners[ci - 1], corners[ci]) > 0:
				dry = false
		if not dry:
			continue
		var pts: = _legs(corners)
		if _lattice_clear(nature, pts, a, b):
			return pts
	return PackedVector2Array()





static func _lattice_angle(seed: int) -> float:
	var bearing: = RandomNumberGenerator.new()
	bearing.seed = seed ^ 45986
	var a: = deg_to_rad(bearing.randf_range(-14.0, 14.0))
	if (Autumn.on or DesertMap.on) and not bool(EAST_COUNTRY.country()):
		a = Autumn.bearing_of(bearing)
	elif bool(EAST_COUNTRY.country()):
		a = EAST_COUNTRY.bearing_of(bearing)
	return a



static func _legs(corners: Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for k in range(1, corners.size()):
		var p0: Vector2 = corners[k - 1]
		var p1: Vector2 = corners[k]
		var n_pts: = maxi(1, int(ceil(p0.distance_to(p1) / 40.0)))
		for i in n_pts:
			out.append(p0.lerp(p1, float(i) / float(n_pts)))
	out.append(corners[corners.size() - 1])
	return out




static func _lattice_clear(nature: FrontNature, pts: PackedVector2Array, a: Vector2, b: Vector2) -> bool:
	for t: Dictionary in nature.towns:
		var c: Vector2 = t.centre
		if c.distance_to(a) < 1.0 or c.distance_to(b) < 1.0 or FrontNature._gate_end(t, a) or FrontNature._gate_end(t, b):
			continue
		for q in pts:
			if q.distance_to(c) < 230.0:
				return false
	for q in pts:
		if not _map.grow(400.0).has_point(q):
			return false
		if water_d(q) < float(MAPGEN_LOOK.LATTICE_WATER):
			return false
	return true






static func _lay_join(g: _Grid, a: Vector2, b: Vector2) -> PackedVector2Array:





	var dry: = not _courses.is_empty() and not old_edge_sites
	var sites: Array = []
	for ci in _courses.size():
		var hits: = _hits_of(ci, a, b)
		if hits.size() % 2 == 0:
			continue
		var site: = _crossing_site(ci, hits, a, b)
		if tell_roads:
			print("[mgroads]   course %d met %d time(s): %s" % [ci, hits.size(), 
				("a crossing at (%.0f, %.0f), %.2f of the way" % [(site.at as Vector2).x, (site.at as Vector2).y, float(site.t)]) if not site.is_empty() else "no crossing"])
		if not site.is_empty():
			sites.append(site)
		elif dry:
			_unplan(sites)
			return PackedVector2Array()
	if sites.is_empty():
		return _route(g, a, b, dry)
	sites.sort_custom( func(x: Dictionary, y: Dictionary) -> bool: return float(x.t) < float(y.t))


	if dry:
		for k in range(1, sites.size()):
			if (sites[k].at as Vector2).distance_to(sites[k - 1].at) < SITE_RUN * 2.0 + 80.0:
				_unplan(sites)
				return PackedVector2Array()
	var out: = PackedVector2Array()
	var from: = a
	for site: Dictionary in sites:
		var leg: = _route(g, from, site.near_run, dry)
		if leg.size() < 2 and dry:
			_unplan(sites)
			return PackedVector2Array()
		if leg.size() < 2:
			leg = PackedVector2Array([from, site.near_run])
		for k in leg.size():
			if out.is_empty() or out[out.size() - 1].distance_to(leg[k]) > 1.0:
				out.append(leg[k])


		out.append(site.near_out)
		out.append(site.near)
		out.append(site.at)
		out.append(site.far)
		out.append(site.far_out)
		out.append(site.far_run)
		from = site.far_run
	var last: = _route(g, from, b, dry)
	if last.size() < 2 and dry:
		_unplan(sites)
		return PackedVector2Array()
	if last.size() < 2:
		last = PackedVector2Array([from, b])
	for k in range(1, last.size()):
		out.append(last[k])
	return out




static func _unplan(sites: Array) -> void :
	if _net == null:
		return
	for site: Dictionary in sites:
		for k in range(_net.crossings.size() - 1, -1, -1):
			if (_net.crossings[k].at as Vector2).distance_to(site.at) < 1.0:
				_net.crossings.remove_at(k)
				break



static func _hits_of(ci: int, a: Vector2, b: Vector2) -> Array:
	var out: Array = []
	var c: PackedVector2Array = _courses[ci]
	var len: = maxf(a.distance_to(b), 0.001)
	for k in range(1, c.size()):
		var x = Geometry2D.segment_intersects_segment(a, b, c[k - 1], c[k])
		if x != null:
			out.append({"at": x, "seg": k, "t": a.distance_to(x) / len})
	return out





static func _crossing_site(ci: int, hits: Array, from: Vector2, to: = Vector2.INF) -> Dictionary:
	if _net == null or ci >= _net.courses.size():
		return {}
	var c: DesertRiver.Course = _net.courses[ci]


	var order: Array = hits.duplicate()
	order.sort_custom( func(x: Dictionary, y: Dictionary) -> bool:
		return absf(float(x.t) - 0.5) < absf(float(y.t) - 0.5))
	for hit: Dictionary in order:
		var at: Vector2 = hit.at
		var j: = 3
		var jd: = INF
		for k in range(3, c.pts.size() - 3):
			var dk: = c.pts[k].distance_squared_to(at)
			if dk < jd:
				jd = dk
				j = k
		var got: = _site_ok(ci, DesertRiver._site_for(_net, ci, j, at), from)
		if got.is_empty():
			continue
		got["t"] = float(hit.t)
		_net.crossings.append({"at": got.at, "dir": got.dir, "course": ci, "road": -1, "hw": got.hw})
		return got



	if old_edge_sites or to == Vector2.INF:
		return {}
	var best: Dictionary = {}
	var bc: = INF
	var seen: = {}
	for s in range(4, c.pts.size() - 4, 10):
		var site: = DesertRiver._site_for(_net, ci, s, c.pts[s])
		if site.is_empty() or seen.has(int(site.station)):
			continue
		seen[int(site.station)] = true
		var got: = _site_ok(ci, site, from)
		if got.is_empty():
			continue
		var cost: = from.distance_to(got.at) + (got.at as Vector2).distance_to(to)
		if cost < bc:
			bc = cost
			best = got
	if best.is_empty() or bc > from.distance_to(to) * SITE_DETOUR + 300.0:
		return {}
	best["t"] = clampf(((best.at as Vector2) - from).dot(to - from) / maxf((to - from).length_squared(), 1.0), 0.0, 1.0)
	_net.crossings.append({"at": best.at, "dir": best.dir, "course": ci, "road": -1, "hw": best.hw})
	return best






static func _site_ok(ci: int, site: Dictionary, from: Vector2) -> Dictionary:
	if site.is_empty():
		return {}
	var p: Vector2 = site.at

	for x: Dictionary in _net.crossings:
		if int(x.course) == ci and (x.at as Vector2).distance_to(p) < SITE_APART:
			return {}
	var n: Vector2 = (site.dir as Vector2).orthogonal()
	if (p - from).dot(n) < 0.0:
		n = - n
	var hw: = float(site.hw)
	if not old_edge_sites:
		if _map.size.x > 0.0 and ( not _map.grow( - SITE_EDGE).has_point(p)
				or not _map.grow( - SITE_RUN_EDGE).has_point(p - n * (hw + SITE_RUN))
				or not _map.grow( - SITE_RUN_EDGE).has_point(p + n * (hw + SITE_RUN))):
			return {}


		if _crossings(p - n * (hw + SITE_RUN), p + n * (hw + SITE_RUN)) != 1:
			return {}

		for k in _courses.size():
			if int(_into[k]) >= 0 and (_courses[k][_courses[k].size() - 1] as Vector2).distance_to(p) < SITE_JUNCTION:
				return {}
	return {"near": p - n * (hw + SITE_OUT), "far": p + n * (hw + SITE_OUT), 
		"near_out": p - n * (hw + SITE_OUT + 12.0), "far_out": p + n * (hw + SITE_OUT + 12.0), 
		"near_run": p - n * (hw + SITE_RUN), "far_run": p + n * (hw + SITE_RUN), 
		"at": p, "dir": site.dir, "hw": hw, "t": 0.5}





static func _road_grid(front, nature: FrontNature, r: Rect2, mr: Rect2) -> _Grid:
	var g: = _Grid.new(r, ROAD_CELL)
	var places: Array[Vector2] = []
	for i: int in front.towns():
		places.append(front.centre_of(i))
	var seed: int = int(front.seed)
	for j in g.h:
		for i in g.w:
			var p: = g.at(i, j)
			var rel: = relief_at(seed, p)
			var grad: = absf(relief_at(seed, p + Vector2(ROAD_CELL, 0)) - rel)\
			+ absf(relief_at(seed, p + Vector2(0, ROAD_CELL)) - rel)

			var climb_k: float = float(MAPGEN_LOOK.ROAD_CLIMB_K) if bool(MAPGEN_LOOK.linear()) else 1.0
			var c: = 1.0 + (ROAD_CLIMB * grad + 2.0 * rel) * climb_k\
			+ ROAD_NOISE * (MAPGEN_LOOK.ROAD_NOISE_K if bool(MAPGEN_LOOK.linear()) else 1.0)\
			* _vnoise(p / ROAD_NOISE_SCALE, seed ^ DICE_ROADS)

			if not mr.has_point(p):
				c += ROAD_OUTSIDE
				g.shut[j * g.w + i] = 2

			if active != null and WildFlank.on(active) and WildFlank.closed_front(mr, active.seed, p, 46.0):
				c += 4000.0
				g.shut[j * g.w + i] = 1
			var wd: = INF
			for course: PackedVector2Array in _courses:
				for k in range(1, course.size()):
					wd = minf(wd, p.distance_to(Geometry2D.get_closest_point_to_segment(p, course[k - 1], course[k])))
			if wd < WATER_HW.y + ROAD_WET:
				c += ROAD_WATER
				g.shut[j * g.w + i] = 1
			elif wd < ROAD_BANK:
				c += ROAD_BANK_COST * (1.0 - (wd - WATER_HW.y) / (ROAD_BANK - WATER_HW.y))
			if nature != null:
				for w in nature.woods:
					if w.rect.grow(10.0).has_point(p) and w.gap(p) < 0.0:
						c += ROAD_WOOD
						break
			for q in places:
				var dq: = p.distance_to(q)
				if dq < ROAD_TOWN_KEEP:
					c += ROAD_TOWN_COST * (1.0 - dq / ROAD_TOWN_KEEP)
			g.cost[j * g.w + i] = c
	return g




static func _route(g: _Grid, a: Vector2, b: Vector2, dry: = false) -> PackedVector2Array:
	var ca: = g.cell_of(a)
	var cb: = g.cell_of(b)
	if ca < 0 or cb < 0:
		return PackedVector2Array()

	var path: = g.route(ca, cb, [a, b], dry)
	if path.is_empty() and dry:
		return PackedVector2Array()
	if path.size() < 2:
		return PackedVector2Array([a, b])
	var pts: = PackedVector2Array([a])
	for k in range(1, path.size() - 1):
		pts.append(g.at(path[k] %g.w, path[k] / g.w))
	pts.append(b)
	return _simplify(pts, ROAD_SIMPLIFY)



static func _simplify(pts: PackedVector2Array, tol: float) -> PackedVector2Array:
	if pts.size() < 3:
		return pts
	var keep: = PackedByteArray()
	keep.resize(pts.size())
	keep[0] = 1
	keep[pts.size() - 1] = 1
	var stack: Array[Vector2i] = [Vector2i(0, pts.size() - 1)]
	while not stack.is_empty():
		var seg: Vector2i = stack.pop_back()
		var far: = -1
		var fd: = tol
		for k in range(seg.x + 1, seg.y):
			var d: = pts[k].distance_to(Geometry2D.get_closest_point_to_segment(pts[k], pts[seg.x], pts[seg.y]))
			if d > fd:
				fd = d
				far = k
		if far >= 0:
			keep[far] = 1
			stack.append(Vector2i(seg.x, far))
			stack.append(Vector2i(far, seg.y))
	var out: = PackedVector2Array()
	for k in pts.size():
		if keep[k] == 1:
			out.append(pts[k])
	return out


static func _edge_d(p: Vector2, mr: Rect2) -> float:
	return minf(minf(p.x - mr.position.x, mr.end.x - p.x), minf(p.y - mr.position.y, mr.end.y - p.y))



static func _out_past_edge(p: Vector2, mr: Rect2, e: Vector2) -> Vector2:
	var dx: = minf(p.x - mr.position.x, mr.end.x - p.x)
	var dy: = minf(p.y - mr.position.y, mr.end.y - p.y)
	var to: = Vector2(mr.position.x - 60.0 if p.x - mr.position.x < mr.end.x - p.x else mr.end.x + 60.0, p.y)\
	if dx < dy else Vector2(p.x, mr.position.y - 60.0 if p.y - mr.position.y < mr.end.y - p.y else mr.end.y + 60.0)
	if to.distance_to(p) > 1.0:
		to += Vector2(to.y - p.y, to.x - p.x).normalized() * 120.0
	to = to.clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))

	var along: = Vector2(0, 1) if dx < dy else Vector2(1, 0)
	for k in 24:
		if water_d(to) > 70.0:
			break
		var dirn: = 1.0 if k % 2 == 0 else -1.0
		to = (to + along * dirn * 40.0 * float(k + 1)).clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))
	return to





static func _out_dry(p: Vector2, mr: Rect2, e: Vector2) -> Vector2:
	var best: = Vector2.INF
	var bd: = INF
	for side in 4:
		var base: = Vector2(mr.position.x - 60.0, p.y)
		var along: = Vector2(0, 1)
		match side:
			1:
				base = Vector2(mr.end.x + 60.0, p.y)
			2:
				base = Vector2(p.x, mr.position.y - 60.0)
				along = Vector2(1, 0)
			3:
				base = Vector2(p.x, mr.end.y + 60.0)
				along = Vector2(1, 0)
		for off: float in [120.0, -120.0, 0.0, 240.0, -240.0, 360.0, -360.0, 480.0, -480.0]:
			var to: = (base + along * off).clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))

			var run: = to.y if side < 2 else to.x
			var lo: = mr.position.y if side < 2 else mr.position.x
			var hi: = mr.end.y if side < 2 else mr.end.x
			if mr.grow(20.0).has_point(to) or run < lo + 160.0 or run > hi - 160.0:
				continue
			if water_d(to) < 70.0 or _crossings(p, to) > 0:
				continue
			var d: = p.distance_to(to)
			if d < bd:
				bd = d
				best = to
	return best



static func _planned(plan: Array, a: Vector2, b: Vector2) -> bool:
	for j: Array in plan:
		if ((j[0] as Vector2).distance_to(a) < 1.0 and (j[1] as Vector2).distance_to(b) < 1.0)\
		or ((j[0] as Vector2).distance_to(b) < 1.0 and (j[1] as Vector2).distance_to(a) < 1.0):
			return true
	return false




static func _road_over(ci: int, ends: Array[Vector2], mr: Rect2, e: Vector2) -> Array:
	var c: PackedVector2Array = _courses[ci]
	if c.size() < 4:
		return []
	var inside: Array[int] = []
	var mouth: = c[c.size() - 1] if int(_into[ci]) >= 0 else Vector2.INF
	for k in c.size():
		if mr.grow(-80.0).has_point(c[k]) and (mouth == Vector2.INF or c[k].distance_to(mouth) > JUNCTION_KEEP * 1.6):
			inside.append(k)
	if inside.is_empty():
		return []
	var mid_i: int = inside[inside.size() / 2]
	var at: = c[mid_i]
	var best: = Vector2.INF
	for q in ends:
		if best == Vector2.INF or q.distance_to(at) < best.distance_to(at):
			best = q
	if best == Vector2.INF:
		return []

	var dir: = (at - best).normalized()
	var to: = at + dir * 40.0
	while mr.has_point(to):
		to += dir * 40.0
	return [best, to.clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))]






static func _road_across(ci: int, ends: Array[Vector2], mr: Rect2, e: Vector2, nth: int) -> Array:
	var c: PackedVector2Array = _courses[ci]
	if c.size() < 4:
		return []
	var inside: Array[int] = []
	var mouth: = c[c.size() - 1] if int(_into[ci]) >= 0 else Vector2.INF
	for k in range(1, c.size() - 1):
		if not mr.grow( - (SITE_EDGE + 50.0)).has_point(c[k]) or (mouth != Vector2.INF and c[k].distance_to(mouth) <= JUNCTION_KEEP * 1.6):
			continue

		var by_mouth: = false
		for k2 in _courses.size():
			if int(_into[k2]) >= 0 and (_courses[k2][_courses[k2].size() - 1] as Vector2).distance_to(c[k]) < SITE_JUNCTION + 120.0:
				by_mouth = true
		if not by_mouth:
			inside.append(k)
	if inside.is_empty():
		return []
	var share: float = [0.5, 0.22, 0.78, 0.36, 0.64][nth % 5]
	var mid_i: int = inside[clampi(int(float(inside.size()) * share), 0, inside.size() - 1)]
	var at: = c[mid_i]
	var best: = Vector2.INF
	for q in ends:
		if best == Vector2.INF or q.distance_to(at) < best.distance_to(at):
			best = q
	if best == Vector2.INF:
		return []

	var along: = (c[mid_i + 1] - c[mid_i - 1]).normalized()
	var n: = along.orthogonal()
	if (at - best).dot(n) < 0.0:
		n = - n
	var over: = at + n * (WATER_HW.y + SITE_RUN + 12.0)
	if not mr.grow(-40.0).has_point(over) or water_d(over) < 60.0 or _crossings_of(ci, best, over) % 2 == 0:
		return []
	var out: Array = [[best, over]]
	var exit: = _out_dry(over, mr, e)
	if exit != Vector2.INF:
		out.append([over, exit])
	return out







const SLIVER: = 0.06
static func need_for(course: PackedVector2Array, into: int, ends: Array, mr: Rect2) -> int:
	if into >= 0:
		return 1
	if old_edge_sites or course.size() < 2:
		return 2
	var ref: = mr.get_center()
	const G: = 14
	var odd: = 0
	for j in G:
		for i in G:
			odd += _parity(course, ref, mr.position + Vector2((float(i) + 0.5) / float(G), (float(j) + 0.5) / float(G)) * mr.size)
	var total: = G * G
	var small_odd: = odd * 2 < total
	for q: Vector2 in ends:
		if (_parity(course, ref, q) == 1) == small_odd:
			return 2
	return 0 if float(mini(odd, total - odd)) / float(total) < SLIVER else 1




static func _parity(course: PackedVector2Array, a: Vector2, b: Vector2) -> int:
	var n: = 0
	for k in range(1, course.size()):
		if Geometry2D.segment_intersects_segment(a, b, course[k - 1], course[k]) != null:
			n += 1
	return n % 2



static func _join_cost(a: Vector2, b: Vector2) -> float:
	return a.distance_to(b) * (1.0 + ROAD_CROSS_K * float(_crossings(a, b))) * (4.0 if _near_junction(a, b) else 1.0)




static func _near_junction(a: Vector2, b: Vector2) -> bool:
	for k in _courses.size():
		if int(_into[k]) < 0:
			continue
		var c: PackedVector2Array = _courses[k]
		var j: = c[c.size() - 1]
		if j.distance_to(Geometry2D.get_closest_point_to_segment(j, a, b)) < JUNCTION_KEEP:
			return true
	return false



static func _crossings_of(ci: int, a: Vector2, b: Vector2) -> int:
	var n: = 0
	var c: PackedVector2Array = _courses[ci]
	for k in range(1, c.size()):
		if Geometry2D.segment_intersects_segment(a, b, c[k - 1], c[k]) != null:
			n += 1
	return n



static func _crossings(a: Vector2, b: Vector2) -> int:
	var n: = 0
	for c: PackedVector2Array in _courses:
		for k in range(1, c.size()):
			if Geometry2D.segment_intersects_segment(a, b, c[k - 1], c[k]) != null:
				n += 1
	return n






static func lay_water(front, nature: FrontNature) -> DesertRiver.Waters:
	if _net == null:
		return null
	var net: = _net
	net.crossings.clear()
	if nature != null:
		DesertRiver._fit_roads(front, nature, net)
		if old_edge_sites:
			DesertRiver._link_arms(front, nature, net)
		else:
			_link_wanted(front, nature, net)
	return net






static func _link_wanted(front, nature: FrontNature, net: DesertRiver.Waters) -> void :
	var mr: Rect2 = front.map_rect()
	var ends: Array = []
	for i: int in front.towns():
		ends.append(front.centre_of(i))
	ends.append(front.depots[0])
	ends.append(front.depots[1])
	var road_pts: = PackedVector2Array()
	for line: PackedVector2Array in nature.roads:
		road_pts.append_array(line)
	for ci in mini(net.courses.size(), _courses.size()):
		var need: = 0 if ci == _wild_ci else need_for(_courses[ci], int(_into[ci]), ends, mr)
		for _k in need:
			var have: = 0
			for x: Dictionary in net.crossings:
				if int(x.course) == ci:
					have += 1
			if have >= need or not DesertRiver._link_over(front, nature, net, ci, road_pts, SITE_EDGE):
				break
			road_pts.append_array(nature.roads[nature.roads.size() - 1])




static func _build_net(front) -> DesertRiver.Waters:
	if _courses.is_empty():
		return null
	var net: = DesertRiver.Waters.new()
	var desert: = active != null and active.biome == Biome.DESERT
	for k in _courses.size():
		var c: = DesertRiver.Course.new()
		c.kind = DesertRiver.Kind.ARM
		c.pts = DesertRiver._resample(_courses[k], DesertRiver.STEP)
		var span: Vector2 = TRIBUTARY_HW if int(_into[k]) >= 0 else (WATER_HW_DESERT if desert else WATER_HW)
		var m: = c.pts.size()
		for q in m:
			c.hw.append(lerpf(span.x, span.y, float(q) / float(maxi(m - 1, 1))))
		c.from = -1
		c.into = int(_into[k])
		net.courses.append(c)
		if c.into >= 0:
			net.junctions.append(c.pts[m - 1])
	net.city = front.centre_of(OneMapFront.centre_sector(front))
	net.city_r = CITY_R if active != null and active.big() > 0 else 0.0
	net.index()
	return net



static func dials() -> Dictionary:
	if active == null or active.biome == Biome.DESERT:
		return {}






	var d: = {}
	if not old_hedges:
		d = {"skip": [0.16, 0.02], "gap_share": [0.5, 0.18], "gap_long": [3.2, 1.2]}
	match active.woods:
		0:
			d.merge({"woods_every": 900.0, "wood_share": 0.5, "wood_trees_max": 300}, true)
			if old_hedges:
				d.merge({"gap_share": [0.85, 0.4], "skip": [0.7, 0.2]}, true)
			else:

				d.merge({"skip": [0.3, 0.05], "gap_share": [0.64, 0.28]}, true)
		2:
			d.merge({"woods_every": 470.0, "wood_share": 0.95, "wood_trees_max": 700}, true)
	return d





const FIELD_GRAIN: = 0.64
static var old_hedges: = UserArgs.args.has("--oldgenhedges")

static func grain() -> float:
	if active == null or old_hedges or active.biome == Biome.DESERT:
		return 1.0


	if EAST_COUNTRY.country():
		return EAST_COUNTRY.grain()
	return FIELD_GRAIN






static func check(f: CampaignFront, s: Settings, keep_lay: = false) -> Array[String]:
	var bad: Array[String] = []
	var mr: = _map_rect_of(f, s)
	var places: Array = []
	for i: int in f.towns():
		places.append([f.centre_of(i), f.is_city(i), f.sectors[i].town])
	var got_c: = 0
	var got_t: = 0
	for p: Array in places:
		if bool(p[1]):
			got_c += 1
		else:
			got_t += 1
	if got_c != s.big():
		bad.append("cities and works: %d of %d" % [got_c, s.big()])
	if got_t != s.towns:
		bad.append("towns: %d of %d" % [got_t, s.towns])
	var got_r: int = f.river_net.courses.size() if f.river_net != null else 0

	var wild: = WildFlank.on(s)
	var want_r: int = s.rivers + (1 if wild else 0)
	if got_r != want_r:
		bad.append("rivers: %d of %d" % [got_r, want_r])
	if wild and (f.terraces == null or not f.terraces.has_meta(&"wild") or f.terraces.terraces.size() < 2):
		bad.append("the wild flank's hills not laid")
	var corner: = CORNER_KEEP_K * mr.size.x
	for p: Array in places:
		var at: Vector2 = p[0]
		var r: = CITY_R if bool(p[1]) else TOWN_R
		if not mr.grow( - (r + 60.0)).has_point(at):
			bad.append("%s too near the map's edge" % p[2])
		if not bool(p[1]) and _near_corner(at, mr, corner * 0.9):
			bad.append("%s in a corner" % p[2])
		if f.river_net != null and f.river_net.edge_d(at, 400.0) < r + 20.0:
			bad.append("%s on the water" % p[2])
		if wild and WildFlank.closed_front(mr, s.seed, at, r + 20.0):
			bad.append("%s in the wild flank" % p[2])
		if f.terraces != null and f.terraces.y_at(at) > 0.1:
			bad.append("%s on the high ground" % p[2])
		for q: Array in places:
			if q == p:
				continue
			if at.distance_to(q[0]) < APART_MIN * 0.9:
				bad.append("%s and %s too close" % [p[2], q[2]])
	for side in 2:
		var d: Vector2 = f.depots[side]
		if not mr.grow(-60.0).has_point(d):
			bad.append("railhead %d off the map" % side)
		if f.river_net != null and f.river_net.edge_d(d, 400.0) < 90.0:
			bad.append("railhead %d on the water" % side)
		if f.terraces != null and f.terraces.y_at(d) > 0.1:
			bad.append("railhead %d on the high ground" % side)



	if f.terraces != null and not f.terraces.has_meta(&"wild"):
		for t in f.terraces.terraces:
			if t.ramps.is_empty():
				bad.append("a top with no way up")
				break

	if f.river_net != null and not old_edge_sites:
		for x: Dictionary in f.river_net.crossings:
			if not mr.grow( - (SITE_EDGE - 30.0)).has_point(x.at):
				bad.append("a crossing at the map's edge (%.0f, %.0f)" % [(x.at as Vector2).x, (x.at as Vector2).y])
				break

	bad.append_array(_roads_join(f, places))

	if f.river_net != null:
		var ends: Array = []
		for p: Array in places:
			ends.append(p[0])
		ends.append(f.depots[0])
		ends.append(f.depots[1])
		bad.append_array(_water_crossed(f, mr, ends, (f.river_net.courses.size() - 1) if wild else -1))


	if EastTowns.on(s):
		var hp: = EastTowns.halves_problem(f)
		if hp != "":
			bad.append(hp)

	if places.size() >= 2 and lane.is_empty():
		var kk: = clampi(places.size() / 2, 1, 2)
		var w: Array[float] = []
		for side in 2:
			var ds: Array[float] = []
			for p: Array in places:
				ds.append((f.depots[side] as Vector2).distance_to(p[0]))
			ds.sort()
			w.append(ds[0] + (ds[1] if kk > 1 else 0.0))
		if maxf(w[0], w[1]) > FAIR_K * minf(w[0], w[1]) + 120.0:
			bad.append("unfair: the sides' nearest places %.0f m against %.0f m" % [w[0], w[1]])



	if s != null and s.urban and not InfantryCity.no_floors:
		var laid: = layouts(f, s)
		for e: Array in laid:
			if bool(e[2]):
				bad.append_array(InfantryCity.plan_problems(e[0] as CityPlan, s))
		if keep_lay:
			_laid_code = s.code()
			_laid = laid
	return bad



static var _laid_code: = ""
static var _laid: Array = []

static func laid_for(f: CampaignFront, s: Settings) -> Array:

	var got: Array = _laid if s != null and s.code() == _laid_code else []
	_laid = []
	_laid_code = ""
	return got if not got.is_empty() else layouts(f, s)


static func _map_rect_of(f: CampaignFront, s: Settings) -> Rect2:
	var was: = [active, OneMapFront.on]
	active = s
	OneMapFront.on = true
	var mr: Rect2 = OneMapFront.map_rect(f)
	active = was[0]
	OneMapFront.on = was[1]
	return mr




static func _roads_join(f: CampaignFront, places: Array) -> Array[String]:
	var bad: Array[String] = []
	var lines: Array = f.nature.roads if f.nature != null else f.roads
	var n: = lines.size()
	if n == 0:
		return ["no roads"]
	var parent: = PackedInt32Array()
	parent.resize(n)
	for k in n:
		parent[k] = k
	for a in n:
		for b in range(a + 1, n):
			if _lines_meet(lines[a], lines[b]):
				var ra: = _root(parent, a)
				var rb: = _root(parent, b)
				if ra != rb:
					parent[ra] = rb
	var where: Array = []
	for p: Array in places:
		where.append([p[0], String(p[2])])
	for side in 2:
		where.append([f.depots[side], "railhead %d" % side])
	var root: = -1
	for wp: Array in where:
		var at: Vector2 = wp[0]

		var spots: Array[Vector2] = [at]
		var rec: Dictionary = f.nature.town_at(at) if f.nature != null else {}
		if rec.has("gen_gate"):
			spots.append(at + (rec.gen_gate[0] as Vector2))
			spots.append(at + (rec.gen_gate[1] as Vector2))
		var on: = -1
		for k in n:
			var line: PackedVector2Array = lines[k]
			if line.size() == 0:
				continue
			for sp: Vector2 in spots:
				if line[0].distance_to(sp) < 40.0 or line[line.size() - 1].distance_to(sp) < 40.0:
					on = _root(parent, k)
					break
			if on >= 0:
				break
		if on < 0:
			bad.append("%s on no road" % wp[1])
			continue
		if root < 0:
			root = on
		elif on != root:
			bad.append("%s on a road that never joins the rest" % wp[1])
	return bad


static func _root(parent: PackedInt32Array, x: int) -> int:
	var r: = x
	while parent[r] != r:
		r = parent[r]
	return r



static func _lines_meet(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	if a.size() < 2 or b.size() < 2:
		return false
	for q in [a[0], a[a.size() - 1]]:
		for k in range(1, b.size()):
			if (q as Vector2).distance_to(Geometry2D.get_closest_point_to_segment(q, b[k - 1], b[k])) < 30.0:
				return true
	for q in [b[0], b[b.size() - 1]]:
		for k in range(1, a.size()):
			if (q as Vector2).distance_to(Geometry2D.get_closest_point_to_segment(q, a[k - 1], a[k])) < 30.0:
				return true
	return false



static func _water_crossed(f: CampaignFront, mr: Rect2, ends: Array, wild_ci: = -1) -> Array[String]:
	var bad: Array[String] = []
	var net: DesertRiver.Waters = f.river_net
	var lines: Array = f.nature.roads if f.nature != null else f.roads
	var per: = {}
	for x: Dictionary in net.crossings:
		per[int(x.course)] = int(per.get(int(x.course), 0)) + 1
	for ri in lines.size():
		var line: PackedVector2Array = lines[ri]
		for k in range(1, line.size()):
			var mid: = line[k - 1].lerp(line[k], 0.5)
			if net.edge_d(mid, 60.0) >= 0.0:
				continue
			var on_bridge: = false
			for x: Dictionary in net.crossings:
				if (x.at as Vector2).distance_to(mid) < 40.0:
					on_bridge = true
					break
			if not on_bridge:
				bad.append("road %d in the water at (%.0f, %.0f) with no bridge" % [ri, mid.x, mid.y])
				break
	for ci in net.courses.size():

		var thin: = PackedVector2Array()
		var pts: PackedVector2Array = net.courses[ci].pts
		for k in range(0, pts.size(), 8):
			thin.append(pts[k])
		if pts.size() > 0 and (pts.size() - 1) % 8 != 0:
			thin.append(pts[pts.size() - 1])
		var need: = need_for(thin, int(net.courses[ci].into), ends, mr)

		if ci == wild_ci:
			if int(per.get(ci, 0)) > 0:
				bad.append("the wild flank's river crossed %d time(s)" % int(per.get(ci, 0)))
			continue
		if int(per.get(ci, 0)) < need:
			bad.append("river %d crossed %d time(s) of %d" % [ci, int(per.get(ci, 0)), need])
	return bad





class _Grid:
	var org: = Vector2.ZERO
	var cell: = 40.0
	var w: = 0
	var h: = 0
	var cost: = PackedFloat32Array()


	var shut: = PackedByteArray()

	func _init(r: Rect2, c: float) -> void :
		org = r.position
		cell = c
		w = maxi(2, int(ceil(r.size.x / c)))
		h = maxi(2, int(ceil(r.size.y / c)))
		cost.resize(w * h)
		shut.resize(w * h)
		shut.fill(0)

	func at(i: int, j: int) -> Vector2:
		return org + Vector2((float(i) + 0.5) * cell, (float(j) + 0.5) * cell)

	func cell_of(p: Vector2) -> int:
		var i: = int(floor((p.x - org.x) / cell))
		var j: = int(floor((p.y - org.y) / cell))
		if i < 0 or j < 0 or i >= w or j >= h:
			return -1
		return j * w + i


	func cheapest(src: int, goals: Dictionary) -> PackedInt32Array:
		var n: = w * h
		var dist: = PackedFloat32Array()
		dist.resize(n)
		dist.fill(INF)
		var prev: = PackedInt32Array()
		prev.resize(n)
		prev.fill(-1)
		var heap_d: = PackedFloat32Array()
		var heap_i: = PackedInt32Array()
		dist[src] = 0.0
		_push(heap_d, heap_i, 0.0, src)
		var end: = -1
		const DI: = [1, -1, 0, 0, 1, 1, -1, -1]
		const DJ: = [0, 0, 1, -1, 1, -1, 1, -1]
		while heap_i.size() > 0:
			var d: = heap_d[0]
			var u: = heap_i[0]
			_pop(heap_d, heap_i)
			if d > dist[u]:
				continue
			if goals.has(u):
				end = u
				break
			var ui: = u % w
			var uj: = u / w
			for k in 8:
				var vi: int = ui + int(DI[k])
				var vj: int = uj + int(DJ[k])
				if vi < 0 or vj < 0 or vi >= w or vj >= h:
					continue
				var v: = vj * w + vi
				var step: = 1.0 if k < 4 else 1.4142
				var nd: = d + step * 0.5 * (cost[u] + cost[v])
				if nd < dist[v]:
					dist[v] = nd
					prev[v] = u
					_push(heap_d, heap_i, nd, v)
		var out: = PackedInt32Array()
		if end < 0:
			return out
		var c: = end
		while c >= 0:
			out.append(c)
			c = prev[c]
		out.reverse()
		return out




	func route(src: int, dst: int, free: Array, dry: = false) -> PackedInt32Array:
		var n: = w * h
		var dist: = PackedFloat32Array()
		dist.resize(n)
		dist.fill(INF)
		var prev: = PackedInt32Array()
		prev.resize(n)
		prev.fill(-1)
		var heap_d: = PackedFloat32Array()
		var heap_i: = PackedInt32Array()
		var di: = dst % w
		var dj: = dst / w
		var free_c: = {}
		for q: Vector2 in free:
			var c0: = cell_of(q)
			if c0 < 0:
				continue
			for ddj in range(-2, 3):
				for ddi in range(-2, 3):
					var ci2: = c0 % w + ddi
					var cj2: = c0 / w + ddj
					if ci2 >= 0 and cj2 >= 0 and ci2 < w and cj2 < h:
						free_c[cj2 * w + ci2] = true
		dist[src] = 0.0
		_push(heap_d, heap_i, Vector2(src % w - di, src / w - dj).length(), src)
		const DI: = [1, -1, 0, 0, 1, 1, -1, -1]
		const DJ: = [0, 0, 1, -1, 1, -1, 1, -1]
		while heap_i.size() > 0:
			var u: = heap_i[0]
			_pop(heap_d, heap_i)
			if u == dst:
				break
			var ui: = u % w
			var uj: = u / w
			var du: = dist[u]
			var cu: = 1.0 if free_c.has(u) else cost[u]
			for k in 8:
				var vi: int = ui + int(DI[k])
				var vj: int = uj + int(DJ[k])
				if vi < 0 or vj < 0 or vi >= w or vj >= h:
					continue
				var v: = vj * w + vi


				if dry and ((shut[v] == 1 and v != dst) or (shut[v] == 2 and not free_c.has(v))):
					continue
				var cv: = 1.0 if free_c.has(v) else cost[v]
				var nd: = du + (1.0 if k < 4 else 1.4142) * 0.5 * (cu + cv)
				if nd < dist[v]:
					dist[v] = nd
					prev[v] = u
					_push(heap_d, heap_i, nd + Vector2(vi - di, vj - dj).length(), v)
		var out: = PackedInt32Array()
		if prev[dst] < 0 and dst != src:
			return out
		var c: = dst
		while c >= 0:
			out.append(c)
			c = prev[c]
		out.reverse()
		return out

	func _push(hd: PackedFloat32Array, hi: PackedInt32Array, d: float, i: int) -> void :
		hd.append(d)
		hi.append(i)
		var k: = hd.size() - 1
		while k > 0:
			var p: = (k - 1) / 2
			if hd[p] <= hd[k]:
				break
			var td: = hd[p]
			hd[p] = hd[k]
			hd[k] = td
			var ti: = hi[p]
			hi[p] = hi[k]
			hi[k] = ti
			k = p

	func _pop(hd: PackedFloat32Array, hi: PackedInt32Array) -> void :
		var last: = hd.size() - 1
		hd[0] = hd[last]
		hi[0] = hi[last]
		hd.resize(last)
		hi.resize(last)
		var k: = 0
		var n: = last
		while true:
			var l: = k * 2 + 1
			var r: = l + 1
			var m: = k
			if l < n and hd[l] < hd[m]:
				m = l
			if r < n and hd[r] < hd[m]:
				m = r
			if m == k:
				break
			var td: = hd[m]
			hd[m] = hd[k]
			hd[k] = td
			var ti: = hi[m]
			hi[m] = hi[k]
			hi[k] = ti
			k = m
