class_name Arena
extends Node3D



























const HIGH: = 2.75
const LOW: = 1.2
const PILLAR: = 3.25
const WALL_T: = 0.9



const LATTICE: = 9.4
const FOOTPRINT: = 6.2











const COUNTRY_LOOSE_WHEEL: = 20
const COUNTRY_LOOSE_STRIDE: = 7




const COUNTRY_LOOSE_NEAR: = 0.8
const COUNTRY_LOOSE_FAR: = 0.04




const TOWN_CORE_SCALE: = 1.08
const TOWN_SKIRT_SCALE: = 1.55














const COUNTRY_EDGE_RATE: = 0.78
const COUNTRY_NEAR_RATE: = 0.34
const COUNTRY_FAR_RATE: = 0.017
const COUNTRY_FADE: = 40.0



const OPEN_COVER: = 0.4




const PARK_WALL_H: = 1.05
const PARK_WALL_T: = 0.42
const PARK_COPE_T: = 0.12

const SPAWN_CLEAR: = 8.0
const FLAG_CLEAR: = 5.4




const ROAD_CLEAR: = 5.6














const HIGH_AT: = 1.7

const WATER_MARGIN: = 7.5

const COL_FLOOR: = Color(0.855, 0.824, 0.733)
const COL_WALL: = Color(0.545, 0.549, 0.553)
const COL_WALL_2: = Color(0.592, 0.588, 0.573)
const COL_PILLAR: = Color(0.635, 0.635, 0.627)
const COL_LOW: = Color(0.616, 0.596, 0.549)


var boxes: Array[Dictionary] = []


var shape_changes: = 0




var style: int = MatchConfig.Style.PROTOTYPE




var skin: GroundStyle = null


var plan: TownPlan = null


var field: RoadField = null


var city_streets: CityStreets = null


var tracks: TrackField = null




var craters: CraterField = null






var settle: SettleField = null


var blood: BloodField = null



var way: WayField = null



var cleared: Array[Dictionary] = []



static var corridor_cull: = true
var props: StreetProps = null


var city_props: CityProps = null



var is_city: = false




var water: WaterNet = null
var bridges: Array[Bridge] = []
var is_rivers: = false



var parks: Array[Rect2] = []

var growth: TerrainProps = null


var grass_skirt: GrassSkirt = null


var wall_foot: WallFoot = null


var far: FarGround = null




static var old_edge: = UserArgs.args.has("--oldedge")




var yards: = 0




const TOWNS: = 3





static var town_count_override: = 0








var bare_country: = false



const BARE_TOWN_SCALE: = 1.1





var edge_spawns: = false


var half: = 21.0


var town_half: = 21.0

var spawns: Array[Vector3] = []

var flags: Array[Vector3] = []



var buildings: Array = []





var frames: Array[BuildingFrame] = []



var upper_slots: Array = []




var blocks: Array = []


var halls: Array = []

var ind_yards: Array = []



var _no_build: Array[Rect2] = []




var _deck_rects: Array = []


static var dress_slices_on: bool = not SpeedSwitch.old("dressstep")


const DRESS_SLICE: = 512
const DRESS_TAKE: = 8

static var dress_slices_begun: = 0
static var dress_slices_paid: = 0


static var floor_keep_on: bool = not SpeedSwitch.old("floorbody")

var _floor_shapes: = {}
var _floor_body_id: = 0

static var floor_shapes_kept: = 0
static var floor_shapes_made: = 0
static var floor_shapes_gone: = 0







const BOX_TOUGHNESS: = 2.6



const BLAST_PEN: = 1.4









const WEAR_FLOOR: = 0.15







const WEAR_RATE: = 0.18


const MIN_STUB: = 0.7


const MIN_BITE: = 0.4




const MAX_CARVE_H: = 4.2

static var old_far_piece: = UserArgs.args.has("--oldfarpiece")

var _rng: = RandomNumberGenerator.new()



var _fixed_scope: = false
var _phase: = Vector3.ZERO
var _density_scale: = 1.0

var _density_clump: = 0.0
var _mat_wall: StandardMaterial3D
var _mat_wall2: StandardMaterial3D
var _mat_pillar: StandardMaterial3D
var _mat_low: StandardMaterial3D





















func build(map_seed: int, scale_m: float, teams: int, flag_count: = 3, 
		map_style: = MatchConfig.Style.PROTOTYPE, density: = 1.0, 
		building_rate: = 0.0, clump: = 0.0, urban: = false, 
		town_m: = 0.0, rivers: = false, farmland: = false, village: = false, 
		villages: = false) -> void :
	half = maxf(scale_m, 16.0)
	build_ms.clear()
	_bt_us = Time.get_ticks_usec()
	_bt_waited = CampaignBuild.waited_us
	town_half = maxf(town_m, 16.0) if town_m > 0.0 else half
	is_city = urban and building_rate > 0.0


	if InfantryCity.active() and InfantryCity.ring() == InfantryCity.Ring.SEA and building_rate > 0.0:
		WaterNet.next_coast = InfantryCity.coast(half, MapGen.active.seed if MapGen.active != null else map_seed)

	is_rivers = (rivers or WaterNet.next_course.size() >= 2 or not WaterNet.next_net.is_empty()\
	or not WaterNet.next_coast.is_empty()) and building_rate > 0.0

	if not is_rivers and not WaterNet.next_net.is_empty():
		WaterNet.next_net = []
		DesertRiverBattle.disarm()
	is_farmland = farmland and building_rate > 0.0
	is_village = village and is_farmland
	is_villages = villages and building_rate > 0.0 and not is_farmland and not is_city
	_density_scale = density
	_density_clump = clampf(clump, 0.0, 1.0)
	style = map_style



	SnowCap.reset()
	_rng.seed = map_seed
	_phase = Vector3(_rng.randf() * TAU, _rng.randf() * TAU, _rng.randf() * TAU)
	boxes.clear()
	parks.clear()
	field_keep.clear()

	RoofTerrace.things.clear()
	RoofTerrace.laid_rects.clear()
	RoofTerrace.stair_ground.clear()
	RoofBridge.clear()
	cleared.clear()





	for b in bridges:
		if is_instance_valid(b):
			b.get_parent().remove_child(b)
			b.queue_free()
	bridges.clear()
	wanted_bridges.clear()
	if water != null and is_instance_valid(water):
		water.get_parent().remove_child(water)
		water.queue_free()
	water = null

	if far != null and is_instance_valid(far):
		far.get_parent().remove_child(far)
		far.queue_free()
	far = null
	spawns.clear()
	flags.clear()
	buildings.clear()




	frames.clear()
	upper_slots.clear()
	blocks.clear()
	halls.clear()
	ind_yards.clear()
	_no_build.clear()






	way = WayField.new()
	way.setup(half)

	if MatchConfig.is_dressed(style):
		skin = GroundStyle.new()
		skin.name = "Skin"
		skin.style = style




		skin.urban = is_city



		skin.farm = is_farmland


		skin.villages = is_villages

		skin.desert_map = DesertMap.on and int(style) == MatchConfig.Style.DESERT\
		and not UserArgs.args.has("--olddesertlook")
		add_child(skin)



		skin.way = way

	_make_materials()
	_bt("materials")
	if CampaignBuild.timing:
		await _cut(&"a_materials")


















	if is_rivers:
		water = WaterNet.new()
		water.name = "Water"


		water.open_edge = not old_edge
		add_child(water)
		await water.generate(map_seed, half, style)

	_bt("water")
	if CampaignBuild.timing:
		await _cut(&"a_water")
	if building_rate > 0.0:
		plan = TownPlan.new()
		if is_farmland:





			if next_plan.is_valid():




				var job: = next_plan
				next_plan = Callable()
				var pl: = plan
				if CampaignBuild.slicing:
					await CampaignBuild.on_worker(pl.adopt_from.bind(job), &"plan")
				else:
					pl.adopt_from(job)
				plan.farm.make_textures()
				is_village = plan.farm is VillagePlan
			elif is_village:
				ColdCode.alone(ColdCode.FARM_PLAN, plan.build_village.bind(map_seed, half, style))
			elif CampaignBuild.slicing:



				var pl: = plan
				var ms: = map_seed
				var hh: = half
				var st: = style



				await CampaignBuild.on_worker( func() -> void : ColdCode.alone(ColdCode.FARM_PLAN, 
					pl.build_farmland.bind(ms, hh, st, true)), &"plan")
				plan.farm.make_textures()
			else:
				ColdCode.alone(ColdCode.FARM_PLAN, plan.build_farmland.bind(map_seed, half, style))
		elif is_city:
			plan.build_city(map_seed, half)
		elif is_villages:


			plan.build_villages(map_seed, half, teams)
		else:
			plan.avoid = _dry_site if water != null else Callable()
			plan.build(map_seed, half, 
				town_count_override if town_count_override > 0 else TOWNS, town_half)
		_bt("plan")
		if CampaignBuild.timing:
			await _cut(&"a_plan")
		if water != null:
			await _site_bridges(map_seed)
		_bt("bridges")
		if CampaignBuild.timing:
			await _cut(&"a_bridges")


		_adopt_terraces()
		if Terraces.on:
			HillSites.fit_roads(plan.roads, Terraces.cur)
		field = RoadField.new()


		if CampaignBuild.slicing:

			var fl: = field
			var rd: Array = plan.roads
			var hh: = half
			var cap: = 1536 if is_farmland else -1
			await CampaignBuild.on_worker( func() -> void : fl.bake_data(rd, hh, cap), &"roads")
			field.upload()
		else:
			field.bake(plan.roads, half, 1536 if is_farmland else -1)



		if RoadUse.wanted(self):
			var ru: = RoadUse.new()
			var rrd: Array = plan.roads
			var rhh: = half
			if CampaignBuild.slicing:
				await CampaignBuild.on_worker( func() -> void : ru.lay(rrd, rhh), &"roads")
			else:
				ru.lay(rrd, rhh)
			ru.upload()
			field.use = ru



		city_streets = null
		if CityStreets.wanted(self):
			var cs: = CityStreets.new()
			var crd: Array = plan.roads
			var cat: Vector2 = (plan.farm as CityPlan).centre
			var crad: float = (plan.farm as CityPlan).radius
			if CampaignBuild.slicing:
				await CampaignBuild.on_worker( func() -> void : cs.lay(crd, cat, crad), &"roads")
			else:
				cs.lay(crd, cat, crad)
			cs.upload()
			city_streets = cs


		if Terraces.on and not Terraces.cur.tracks.is_empty():
			field.hill = field.texture_of(HillSites.track_roads(Terraces.cur))
			field.hill_look = HillSites.track_look(skin)
		parks.assign(plan.parks)
		_bt("roads")
		if CampaignBuild.timing:
			await _cut(&"a_roads")



	if building_rate <= 0.0:
		_adopt_terraces()











	if runs != null:
		runs.free()
		runs = null
	if TrenchRuns.enabled:
		var w: = FrontWorks.new()
		if is_farmland and plan != null and plan.farm != null and plan.farm.works != null:
			w = plan.farm.works


		if water != null:
			w.runs = preload("res://scripts/world/dry_runs.gd").keep_dry(w.runs, water)

		if Terraces.on:
			w.runs = Terraces.keep_off(w.runs)
		runs = TrenchRuns.new()
		runs.name = "TrenchRuns"
		add_child(runs)
		runs.build(w, half, map_seed, style)
		if water != null:
			runs.water = water.deck_holes()

	_bt("runs")
	if CampaignBuild.timing:
		await _cut(&"a_runs")

	if LoadSlices.active:
		await _make_floor()
	else:
		_make_floor()

	if Terraces.on:
		terraces = Terraces.new()
		add_child(terraces)
		await terraces.build(self)
	_place_spawns(teams)
	_place_flags(flag_count)
	_make_perimeter()
	_bt("floor")
	if CampaignBuild.timing:
		await _cut(&"a_floor")


	if is_farmland and plan != null and plan.farm != null and plan.farm.works != null:
		_lay_rocks(plan.farm.works.rock_sites)



	if is_village and plan != null and plan.farm is VillagePlan\
	and (plan.farm as VillagePlan).point_sites != null:
		await _lay_point_sites((plan.farm as VillagePlan).point_sites, map_seed)
	_bt("rocks")
	if CampaignBuild.timing:
		await _cut(&"a_rocks")


	if is_villages:
		_build_desert_villages(map_seed)
	elif building_rate > 0.0 and not is_farmland:
		if LoadSlices.active:
			await _build_towns(building_rate, map_seed)
		else:
			_build_towns(building_rate, map_seed)
		if not bare_country:
			_waysides()
	elif is_village:
		await _build_village(map_seed)


	if not blocks.is_empty():
		await BlockGround.lay_all(self)

	RoofTerrace.commit(self)
	_bt("buildings")
	if CampaignBuild.timing:
		await _cut(&"a_buildings")






	if not bare_country and not is_farmland and not is_villages:
		_make_interior()
	_bt("interior")
	if CampaignBuild.timing:
		await _cut(&"a_interior")
	if plan != null and ( not is_farmland or is_village):
		props = StreetProps.new()
		props.name = "StreetProps"


		props.village = is_village or is_villages
		add_child(props)
		props.scatter(self, plan, map_seed)
		if CampaignBuild.timing:
			await _cut(&"a_streetprops")












		city_props = CityProps.new()
		city_props.name = "CityProps"
		city_props.village = not is_city
		add_child(city_props)
		city_props.place(self, plan, map_seed)

	if not Parliament.all.is_empty():
		preload("res://scripts/world/capital.gd").after_props(self)

	_bt("props")
	if CampaignBuild.timing:
		await _cut(&"a_props")




	if skin != null:


		skin.road = field




		if water != null or bare_country:
			skin.dry = func(p: Vector3) -> bool:
				return dress_ok(p)\
				and (water == null or not water.wet(Vector2(p.x, p.z), 1.2))\
				and not _on_a_bridge(Vector2(p.x, p.z))

		skin.wall_stones = _mud_stones()
		skin.field_keep = field_keep
		await skin.build(boxes, half, map_seed)


		if desert != null:
			desert.bind_field()
		for d in desert_tops:
			if is_instance_valid(d):
				d.bind_field()

		if terraces != null and is_instance_valid(terraces):
			terraces.bind_stone(skin)
		way.bind(skin.mat_stone)
		way.bind(skin.mat_core)



		way.bind(skin.mat_sand)
		way.bind_inert(skin.mat_ground)

		if skin.mat_skirt != null:
			way.bind_inert(skin.mat_skirt)
		_bt("skin")
		if CampaignBuild.timing:
			await _cut(&"a_skin")






		growth = TerrainProps.new()
		growth.name = "TerrainProps"
		growth.style = style
		add_child(growth)
		await growth.scatter(self, map_seed)



		if Autumn.on and skin.mat_skirt != null:
			wall_foot = WallFoot.new()
			wall_foot.name = "WallFoot"
			add_child(wall_foot)
			await wall_foot.build(self, skin.mat_skirt)
		elif skin.mat_skirt != null:
			grass_skirt = GrassSkirt.new()
			grass_skirt.name = "GrassSkirt"
			add_child(grass_skirt)
			grass_skirt.build(self, skin.mat_skirt)



		if GRASS_BLADES.wanted(skin):
			if UserArgs.args.has("--oldgrassblades"):
				grass_blades = GRASS_BLADES_V1.new()
			else:
				grass_blades = GRASS_BLADES.new()
			grass_blades.name = "GrassBlades"
			add_child(grass_blades)
			grass_blades.setup(self, skin)

	_bt("planting")
	if CampaignBuild.timing:
		await _cut(&"a_planting")




	if water != null:
		await water.plant_banks(self, bridges)


		if CampaignBuild.slicing and not WaterNet.old_build:
			var wn: = water
			await CampaignBuild.on_worker( func() -> void : ColdCode.alone(WaterNet.WATER_KEY, wn.prepare_blocks), 
				&"water_blocks")
	_bt("banks")
	if CampaignBuild.timing:
		await _cut(&"a_banks")


	if not old_edge:
		_retire_edge()
		far = FarGround.new()
		far.name = "FarGround"
		add_child(far)
		far.build(self)
	_bt("edge")
	if CampaignBuild.timing:
		await _cut(&"a_edge")












const BRIDGES_WANT: = 4
const BRIDGES_MIN: = 3







func _dry_site(centre: Vector2, radius: float) -> bool:
	if water == null:
		return true
	if not water.wet(centre, radius * 0.9 + WATER_MARGIN):
		return true
	return false









func _site_bridges(map_seed: int) -> void :
	if water == null or plan == null:
		return


	if DesertRiverBattle.armed():
		DesertRiverBattle.site_bridges(self, map_seed)
		return




	if campaign_bridges or not next_bridges.is_empty():
		var want: Array = next_bridges
		next_bridges = []
		campaign_bridges = false
		await _site_wanted(want, map_seed)
		return
	var gap: = half * 0.42
	var sites: = water.crossing_sites(gap)





	while sites.size() < BRIDGES_MIN and gap > half * 0.1:
		gap *= 0.62
		sites = water.crossing_sites(gap)
	if sites.is_empty():
		return

	var scored: Array = []
	for site: Dictionary in sites:
		scored.append({"site": site, "score": _crossing_worth(site)})
	scored.sort_custom( func(a, b): return float(a.score) > float(b.score))

	var taken: Array[Vector2] = []
	var on_main: = 0
	for row: Dictionary in scored:
		if bridges.size() >= BRIDGES_WANT:
			break
		var site: Dictionary = row.site
		var too_near: = false
		for t in taken:
			if t.distance_to(site.at) < gap * 0.85:
				too_near = true
				break
		if too_near:
			continue
		if _raise_bridge(site, map_seed, on_main, taken):
			if not _is_fork(site):
				on_main += 1





	var fork_has: = false
	for b in bridges:
		if b.kind == Bridge.Kind.ARCH and _is_fork_at(Vector2(b.origin.x, b.origin.z)):
			fork_has = true
	if not fork_has:
		for row: Dictionary in scored:
			var site: Dictionary = row.site
			if not _is_fork(site):
				continue
			var clear: = true
			for t in taken:
				if t.distance_to(site.at) < 40.0:
					clear = false
					break
			if clear and _raise_bridge(site, map_seed, on_main, taken):
				break
	await _river_roads_sliced()





static var next_bridges: Array = []


static var campaign_bridges: = false



static var next_plan: = Callable()



static var next_spawns: Array = []


var wanted_bridges: Array = []


func _site_wanted(want: Array, map_seed: int) -> void :
	wanted_bridges.clear()
	var sites: = water.crossing_sites(14.0)

	if CampaignBuild.timing:
		await CampaignBuild.point(&"bridge_sites")
	var taken: Array[Vector2] = []
	var on_main: = 0
	for w in want:
		var best: = {}
		var best_d: = 60.0
		for site: Dictionary in sites:
			var d: = (site.at as Vector2).distance_to(w)
			if d < best_d:
				var clear: = true
				for t in taken:
					if t.distance_to(site.at) < 30.0:
						clear = false
						break
				if clear:
					best_d = d
					best = site
		var n0: = bridges.size()
		if not best.is_empty() and _raise_bridge(best, map_seed, on_main, taken):
			on_main += 1
		wanted_bridges.append(bridges[bridges.size() - 1] if bridges.size() > n0 else null)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"bridge_raise")
	await _river_roads_sliced()



func _is_fork(site: Dictionary) -> bool:
	var ri: = int(site.get("river", 0))
	return ri >= 0 and ri < water.rivers.size() and water.rivers[ri].from >= 0


func _is_fork_at(p: Vector2) -> bool:
	for ri in water.rivers.size():
		var r: WaterNet.River = water.rivers[ri]
		if r.from < 0:
			continue
		for q in r.pts:
			if q.distance_to(p) < 3.0:
				return true
	return false





func _raise_bridge(site: Dictionary, map_seed: int, on_main: int, 
		taken: Array[Vector2], kind: = -1) -> bool:
	var at: Vector2 = site.at
	var b: = Bridge.new()
	b.name = "Bridge%d" % bridges.size()
	add_child(b)

	var want: = kind if kind >= 0 else (Bridge.Kind.ARCH if _is_fork(site)\
	else (Bridge.Kind.BEAM if on_main % 2 == 0 else Bridge.Kind.ARCH))
	if not b.build(self, water, at, site.dir, float(site.hw), 
			map_seed ^ (35613 + bridges.size() * 977), want):


		remove_child(b)
		b.queue_free()
		return false
	bridges.append(b)



	for fr: Rect2 in b.footprint_rects():
		_no_build.append(fr)
	taken.append(at)


	return true










func _crossing_worth(site: Dictionary) -> float:
	var at: Vector2 = site.at
	var best: = 0.0
	for i in plan.towns.size():
		for j in range(i + 1, plan.towns.size()):
			var a: = Vector2(plan.towns[i].x, plan.towns[i].z)
			var b: = Vector2(plan.towns[j].x, plan.towns[j].z)



			if not _opposite_banks(a, b):
				continue
			var mid: = (a + b) * 0.5
			var reach: = maxf(a.distance_to(b), 1.0)

			var near: = 1.0 - clampf(at.distance_to(mid) / reach, 0.0, 1.0)
			best = maxf(best, near)
	return best * 2.4 + (1.0 - clampf(float(site.hw) / WaterNet.HW_MOUTH, 0.0, 1.0))








func _opposite_banks(a: Vector2, b: Vector2) -> bool:
	if water == null:
		return false
	var n: = maxi(8, int(a.distance_to(b) / 6.0))
	for k in range(1, n):
		if water.wet(a.lerp(b, float(k) / float(n)), -1.0):
			return true
	return false




















const ROAD_WATER_KEEP: = 10.4
const BRIDGE_STUB: = 10.0








func _river_roads_sliced() -> void :
	if CampaignBuild.slicing and not WaterNet.old_build:
		await CampaignBuild.on_worker( func() -> void : ColdCode.alone(ColdCode.FARM_PLAN, _river_roads), 
			&"river_roads")
	else:
		_river_roads()


func _river_roads() -> void :
	if plan == null or water == null:
		return
	var dry: = func(a: Vector2, b: Vector2) -> bool:
		return _road_dry(a, b)

	var drop: = {}
	for r: TownPlan.Road in plan.roads:
		if r.link >= 0 and not drop.has(r.link) and not _road_dry(r.a, r.b):
			drop[r.link] = true
	var ends: = {}
	var keep: Array[TownPlan.Road] = []
	for r: TownPlan.Road in plan.roads:
		if r.link >= 0 and drop.has(r.link):
			if not ends.has(r.link):
				ends[r.link] = [r.a, r.b]
			else:
				ends[r.link][1] = r.b
			continue
		if r.link < 0 and not _road_dry(r.a, r.b):
			continue
		keep.append(r)
	plan.roads = keep

	var links: Array = ends.keys()
	links.sort()
	for link in links:
		var a: Vector2 = ends[link][0]
		var b: Vector2 = ends[link][1]
		if water.land_at(a) < 0 or water.land_at(a) != water.land_at(b):
			continue
		var laid: = false
		for attempt in 4:
			if plan.try_link_road(a, b, TownPlan.HIGHWAY_W, dry, int(link)):
				laid = true
				break

		if not laid:
			_lay_land_road(a, b, ROAD_WATER_KEEP, int(link))
	_join_bridges(dry)



func _road_dry(a: Vector2, b: Vector2, keep: = ROAD_WATER_KEEP) -> bool:
	var n: = maxi(1, int(ceil(a.distance_to(b) / 2.5)))
	for k in range(n + 1):
		if water.edge_at(a.lerp(b, float(k) / float(n))) < keep:
			return false
	return true



func _join_bridges(_dry: Callable) -> void :




	var stubs: Array = []
	for b in bridges:
		for s: float in [-1.0, 1.0]:
			var e3: Vector3 = b.origin + b.ax * (s * b.deck_end())
			var reach: float = b.ramp_end() + 1.0
			for k in range(2, int(BRIDGE_STUB) + 1):
				var q3: Vector3 = b.origin + b.ax * (s * (b.ramp_end() + float(k)))
				if water.edge_at(Vector2(q3.x, q3.z)) < ROAD_WATER_KEEP:
					break
				reach = b.ramp_end() + float(k)
			var t3: Vector3 = b.origin + b.ax * (s * reach)
			var e: = Vector2(e3.x, e3.z)
			var t: = Vector2(t3.x, t3.z)
			var id: = plan.highways
			plan.highways += 1
			var rd: = TownPlan.Road.new(e, t, TownPlan.HIGHWAY_W, true, id, 
				TownPlan.Road.Kind.HIGHWAY)
			plan.roads.append(rd)
			stubs.append({"tip": t, "road": rd, "id": id})



	for st: Dictionary in stubs:
		var tip: Vector2 = st.tip
		var land: = water.land_at(tip)
		if land < 0:
			continue
		var cands: Array = []
		var joined: = false
		for r: TownPlan.Road in plan.roads:
			if r == st.road:
				continue
			var q: = _nearest_dry_on(tip, r.a, r.b, land)
			if q == Vector2.INF:
				continue
			var d: = tip.distance_to(q)
			if d < 6.0:


				if d > 0.5:
					plan.roads.append(TownPlan.Road.new(tip, q, TownPlan.HIGHWAY_W, true, 
						int(st.id), TownPlan.Road.Kind.HIGHWAY))
				joined = true
				break
			cands.append([d, q])
		if joined:
			continue
		for tw: Vector3 in plan.towns:
			var q: = Vector2(tw.x, tw.z)
			if water.land_at(q) == land:
				cands.append([tip.distance_to(q) + 25.0, q])
		cands.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
		var laid: = false
		for c: Array in cands.slice(0, 8):
			var to: Vector2 = c[1]
			var keep: = _join_keep(tip, to)
			var ok: = func(a: Vector2, b: Vector2) -> bool:
				return _road_dry_between(a, b, keep, tip, to)
			for attempt in 3:
				if plan.try_link_road(tip, to, TownPlan.HIGHWAY_W, ok, int(st.id)):
					laid = true
					break
			if laid:
				break

		if not laid:
			for c: Array in cands.slice(0, 4):
				if _lay_land_road(tip, c[1], _join_keep(tip, c[1]), int(st.id)):
					break





func _join_keep(a: Vector2, b: Vector2) -> float:
	return maxf(WaterNet.HULL_KEEP + 0.7, minf(ROAD_WATER_KEEP, 
		minf(water.edge_at(a), water.edge_at(b)) - 0.5))




func _road_dry_between(a: Vector2, b: Vector2, keep: float, from: Vector2, 
		to: Vector2) -> bool:
	var n: = maxi(1, int(ceil(a.distance_to(b) / 2.5)))
	for k in range(n + 1):
		var q: = a.lerp(b, float(k) / float(n))
		if q.distance_to(from) < 3.0 or q.distance_to(to) < 3.0:
			continue
		if water.edge_at(q) < keep:
			return false
	return true




func _lay_land_road(a: Vector2, b: Vector2, keep: float, id: int) -> bool:
	var path: = water.land_path(a, b, keep)
	if path.size() < 2:
		return false
	for k in range(path.size() - 1):
		plan.roads.append(TownPlan.Road.new(path[k], path[k + 1], TownPlan.HIGHWAY_W, 
			true, id, TownPlan.Road.Kind.HIGHWAY))
	return true




func _nearest_dry_on(p: Vector2, a: Vector2, b: Vector2, land: int) -> Vector2:
	var best: = Vector2.INF
	var bd: = INF
	var n: = maxi(1, int(ceil(a.distance_to(b) / 2.0)))
	for k in range(n + 1):
		var q: = a.lerp(b, float(k) / float(n))
		var d: = p.distance_squared_to(q)
		if d >= bd:
			continue
		if water.land_at(q) != land or water.edge_at(q) < ROAD_WATER_KEEP * 0.7:
			continue
		bd = d
		best = q
	return best


static func _closest_on(p: Vector2, a: Vector2, b: Vector2) -> Vector2:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return a
	return a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0)






var is_farmland: = false


var is_village: = false

var village: VillageDress = null


var is_villages: = false

var desert: DesertVillages = null

var desert_tops: Array = []


var field_keep: Array[Rect2] = []



const GRASS_BLADES: = preload("res://scripts/world/grass_blades.gd")
const GRASS_BLADES_V1: = preload("res://scripts/world/grass_blades_v1.gd")
var grass_blades = null
var terraces: Terraces = null


var next_house_look: = {}

var runs: TrenchRuns = null












func _place_spawns(teams: int) -> void :

	if next_spawns.size() >= maxi(teams, 1):
		for t in maxi(teams, 1):
			var q: Vector3 = next_spawns[t]
			spawns.append(Vector3(q.x, 0.0, q.z))
		next_spawns = []
		return
	next_spawns = []
	var r: = half - 3.4
	var phase: = _rng.randf() * TAU
	if is_farmland and plan != null and plan.farm != null and teams == 2:
		for t in 2:
			spawns.append(plan.farm.edge_spawn(t, 2) if edge_spawns and not is_village
				else plan.farm.spawn_for(t, 2))
		return


	if is_villages and plan != null and plan.villages != null\
	and plan.villages.spawns.size() >= maxi(teams, 1):
		for t in maxi(teams, 1):
			spawns.append(plan.villages.spawn_for(t))
		return
	for t in maxi(teams, 1):
		var a: = phase + TAU * float(t) / float(maxi(teams, 1))
		spawns.append(_dry_spawn(a, r))












func _dry_spawn(a: float, r: float) -> Vector3:
	var want: = Vector3(cos(a) * r, 0.0, sin(a) * r)
	if water == null:
		return want
	for k in 96:


		var d: = float((k + 1) / 2) * 0.045 * (1.0 if k % 2 == 0 else -1.0)
		var p: = Vector3(cos(a + d) * r, 0.0, sin(a + d) * r)
		if not water.wet(Vector2(p.x, p.z), SPAWN_CLEAR + WATER_MARGIN):
			return p
	return want









func _place_flags(count: = 3) -> void :
	if plan != null:
		_place_town_flags(count)
		return
	var a: = _rng.randf() * TAU
	var dir: = Vector3(cos(a), 0.0, sin(a))
	var reach: = half * 0.54
	flags.append( - dir * reach)
	flags.append(Vector3.ZERO)
	flags.append(dir * reach)

	var extra: = maxi(count - 3, 0)
	if extra <= 0:
		return


	var side: = Vector3( - dir.z, 0.0, dir.x)
	var out: = half * 0.48
	for i in extra:
		var s: = 1.0 if i % 2 == 0 else -1.0
		var along: = (0.3 if i < 2 else -0.3) * reach * (1.0 if i % 4 < 2 else -1.0)
		flags.append(side * (out * s) + dir * along)













func _place_town_flags(count: int) -> void :
	for c in plan.squares:



		if MapGen.active != null and not flags.is_empty() and _blocked(c, 6.0):
			c = _dry_near(c)
		flags.append(c)



	if is_villages:
		return

	if flags.size() >= count:
		flags.resize(count)












	var spots: Array[Vector3] = []
	for t in [0.5, 0.34, 0.66]:
		for link in plan.highways:
			var p: = plan.highway_point(link, t)
			if p != Vector3.INF:
				spots.append(p)




	var gen: = MapGen.active != null
	for m in spots:
		if flags.size() >= count:
			break
		var clear: = not (gen and _blocked(m, 6.0))
		for f in flags:
			if f.distance_to(m) < half * 0.22:
				clear = false
				break
		if clear:
			flags.append(m)

	while flags.size() < count:

		var a: = TAU * float(flags.size()) / float(count)
		var at: = Vector3(cos(a), 0.0, sin(a)) * (half * 0.3)
		if gen:

			var found: = false
			for turn: float in [0.0, 0.35, -0.35, 0.7, -0.7, 1.2, -1.2, 2.0, -2.0, PI]:
				for k: float in [0.3, 0.38, 0.22, 0.46, 0.16]:
					var q: = Vector3(cos(a + turn), 0.0, sin(a + turn)) * (half * k)
					if not _blocked(q, 6.0):
						at = q
						found = true
						break
				if found:
					break
		flags.append(at)
	flags.resize(count)



func _dry_near(p: Vector3) -> Vector3:
	var r: = 10.0
	while r <= 200.0:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var q: = p + Vector3(cos(a), 0.0, sin(a)) * r
			if absf(q.x) < half - 30.0 and absf(q.z) < half - 30.0 and not _blocked(q, 6.0):
				return q
		r += 10.0
	return p


func _blocked(p: Vector3, pad: float) -> bool:
	if water != null and water.wet(Vector2(p.x, p.z), WATER_MARGIN + pad):
		return true
	if Terraces.on and Terraces.rock_near(p, pad + 0.5):
		return true








	if field != null and field.distance_at(p) < ROAD_CLEAR + pad:
		return true
	for s in spawns:
		if Vector2(p.x - s.x, p.z - s.z).length() < SPAWN_CLEAR + pad:
			return true
	for f in flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < FLAG_CLEAR + pad:
			return true
	for r: Rect2 in _no_build:
		if r.grow(pad + 1.6).has_point(Vector2(p.x, p.z)):
			return true
	return false












const B_MIN: = Vector2(10.0, 9.0)










const B_MAX: = Vector2(24.0, 20.0)



const SETBACK_FRONT: = 2.7
const SETBACK_SIDE: = 1.3











const SETBACK_CITY: = 0.5
const SETBACK_CITY_FRONT: = 0.9



const UPPER_RATE: = 0.45


const UPPER_RATE_CITY: = 0.8

const B_MAX_CITY: = Vector2(38.0, 30.0)












func _building_fits(c: Vector3, s: Vector2, on_flag: bool) -> bool:
	if absf(c.x) + s.x * 0.5 > half - 6.0 or absf(c.z) + s.y * 0.5 > half - 6.0:
		return false
	var r: = Rect2(c.x - s.x * 0.5, c.z - s.y * 0.5, s.x, s.y)

	if plan != null and not plan.rect_clear_of_roads(r, 0.55):
		return false
	for sp in spawns:
		if r.grow(SPAWN_CLEAR).has_point(Vector2(sp.x, sp.z)):
			return false
	if not on_flag:
		for f in flags:
			if r.grow(FLAG_CLEAR).has_point(Vector2(f.x, f.z)):
				return false
	var apart: = SETBACK_SIDE if plan != null else 7.0
	for other: Rect2 in _no_build:
		if r.grow(apart).intersects(other):
			return false
	return true









func _build_towns(rate: float, map_seed: int) -> void :
	var n: = 0
	for i in plan.plots.size():
		var p: TownPlan.Plot = plan.plots[i]








		if water != null and not water.rect_dry(p.rect, WATER_MARGIN):
			continue
		if p.square:



			_no_build.append(p.rect)
			continue






		if p.park:
			_no_build.append(p.rect)
			_park(p)
			continue




		if p.church:
			var church_inner: = p.rect.grow( - SETBACK_SIDE)
			if church_inner.size.x >= B_MIN.x and church_inner.size.y >= B_MIN.y:
				_plot_building(p, church_inner, map_seed + 977 * (n + 1), true)
				n += 1
			else:
				_yard(p)
				yards += 1
			continue













		var built: = clampf(1.15 - p.reach * 0.55, 0.3, 0.98)\
		* clampf(0.55 + rate * 0.6, 0.0, 1.0)
		if is_city:
			built = clampf(1.06 - p.reach * 0.14, 0.72, 0.99)
		if _rng.randf() > built:



			if _rng.randf() < 0.58:
				_yard(p)
				yards += 1
			continue







		var solid: = clampf(1.0 - p.reach * 0.62, 0.14, 0.94)
		if is_city:


			solid = clampf(0.9 - p.reach * 0.2, 0.62, 0.92)
		var inner: = p.rect.grow( - (SETBACK_CITY if is_city else SETBACK_SIDE))
		if _rng.randf() < solid and inner.size.x >= B_MIN.x and inner.size.y >= B_MIN.y:
			_plot_building(p, inner, map_seed + 977 * (n + 1))
			n += 1
		else:
			_yard(p)
			yards += 1


		if LoadSlices.active:
			await CampaignBuild.point(&"town_plot")














func _waysides() -> void :
	for f in flags:


		if plan.town_at(Vector2(f.x, f.z)) >= 0:
			continue







		var n: = _rng.randi_range(3, 5)
		var phase: = _rng.randf() * TAU
		for i in n:
			var a: = phase + TAU * float(i) / float(n) + _rng.randf_range(-0.24, 0.24)





			var s: = Vector2(_rng.randf_range(10.5, 16.0), _rng.randf_range(9.5, 14.0))







			var d: = s.length() * 0.5 + TownPlan.HIGHWAY_W * 0.5 + 2.5\
			+ _rng.randf_range(0.0, 7.0)
			var c: = Vector2(f.x + cos(a) * d, f.z + sin(a) * d)
			var p: = TownPlan.Plot.new()
			p.rect = Rect2(c.x - s.x * 0.5, c.y - s.y * 0.5, s.x, s.y)

			var inward: = (Vector2(f.x, f.z) - c).normalized()
			p.front = Vector2(signf(inward.x), 0.0) if absf(inward.x) > absf(inward.y)\
			else Vector2(0.0, signf(inward.y))
			p.reach = 0.9
			_yard(p)
			yards += 1



func _plot_building(p: TownPlan.Plot, inner: Rect2, seed_v: int, 
		church: = false) -> void :





	var r: = inner
	var back: float = (SETBACK_CITY_FRONT - SETBACK_CITY) if is_city\
	else (SETBACK_FRONT - SETBACK_SIDE)
	if p.front.x != 0.0:
		r = Rect2(r.position.x + (back if p.front.x < 0.0 else 0.0), r.position.y, 
			maxf(r.size.x - back, B_MIN.x), r.size.y)
	else:
		r = Rect2(r.position.x, r.position.y + (back if p.front.y < 0.0 else 0.0), 
			r.size.x, maxf(r.size.y - back, B_MIN.y))













	var cap: Vector2 = B_MAX_CITY if is_city else B_MAX
	var s: = Vector2(minf(r.size.x, cap.x), minf(r.size.y, cap.y))
	var mid: = r.get_center()
	var c: = Vector3(mid.x, 0.0, mid.y)
	if not _building_fits(c, s, church):
		_yard(p)
		yards += 1
		return






	if is_city and city_blocks and not church and p.storeys >= 2\
	and maxf(s.x, s.y) >= PanelLayout.SECTION_L + 0.5\
	and minf(s.x, s.y) >= PanelLayout.DEPTH + PanelLayout.FACADE_T + 0.4\
	and _rng.randf() < CITY_BLOCK_SHARE:

		var long_x: = s.x >= s.y
		var yard_lo: = (p.front.y > 0.0) if long_x else (p.front.x > 0.0)
		raise_block(Rect2(mid - s * 0.5, s), 4 if _rng.randf() < 0.4 else 5, seed_v, yard_lo)
		return
	_spawn_building(c, s, seed_v, _front_face(p.front), p.storeys, church)



var block_top: = 0.0




const CITY_BLOCK_SHARE: = 0.7
static var city_blocks: = UserArgs.args.has("--cityblocks")




func _front_face(front: Vector2) -> int:
	if front.x < -0.5:
		return 2
	if front.x > 0.5:
		return 3
	return 0 if front.y < 0.0 else 1






func _build_village(map_seed: int) -> void :
	if plan == null or not (plan.farm is VillagePlan):
		return
	if village != null and is_instance_valid(village):
		village.free()
	village = VillageDress.new()
	village.name = "Village"
	add_child(village)



	await TownBlocks.raise_all(self, plan.farm as VillagePlan)
	await village.build(self, plan.farm as VillagePlan, map_seed)

	if plan.farm is CityPlan:
		await CityDress.build(self, plan.farm as CityPlan, map_seed)

		preload("res://scripts/world/capital.gd").raise_on(self, plan.farm as CityPlan, map_seed)


		if not (plan.farm as CityPlan).industries.is_empty():
			await IndustrialDress.build(self, plan.farm as CityPlan, map_seed)


	build_ms["houses"] = village.house_ms
	for k in village.phase_ms:
		build_ms["v_" + String(k)] = village.phase_ms[k]





func _build_desert_villages(map_seed: int) -> void :
	if plan == null or plan.villages == null:
		return
	if desert != null and is_instance_valid(desert):
		desert.free()
	desert = DesertVillages.new()
	desert.name = "Villages"
	add_child(desert)
	desert.build(self, plan.villages, map_seed)
	build_ms["houses"] = desert.house_ms




func _adopt_terraces() -> void :
	if terraces != null and is_instance_valid(terraces):
		terraces.free()
	terraces = null
	var ts: TerraceSet = null
	if plan != null and plan.farm != null and plan.farm.get("terraces") != null:
		ts = plan.farm.get("terraces")
	elif InfantryCity.active() and InfantryCity.ring() == InfantryCity.Ring.CLIFFS:

		ts = InfantryCity.cliffs(half, MapGen.active.seed if MapGen.active != null else 4242)
	elif Terraces.staged:
		ts = TerraceSet.stage(half)
	Terraces.adopt(ts, half)


	if Terraces.on and ts.sites.is_empty() and ts.tracks.is_empty() and not ts.has_meta(&"no_sites"):
		var lines: Array = []
		if plan != null:
			for rd in plan.roads:
				lines.append(PackedVector2Array([rd.a, rd.b]))
		HillSites.lay(ts, lines, 4242)




var lifted: = {"houses": 0, "boxes": 0, "sum": 0, "plastered": 0}



func lift_mark() -> Dictionary:
	return {"boxes": boxes.size(), "buildings": buildings.size()}








func lift_since(mark: Dictionary, dy: float, nodes: Array = []) -> void :
	if dy == 0.0:
		return
	var up: = Vector3(0.0, dy, 0.0)
	var done: = {}
	var lift: = func(n) -> void :
		if n != null and is_instance_valid(n) and n is Node3D and not done.has(n.get_instance_id()):
			(n as Node3D).position += up
			done[n.get_instance_id()] = true



			for key in [&"prop_body", &"roof_body"]:
				if (n as Node).has_meta(key):
					var pb = (n as Node).get_meta(key)
					if pb is Node3D and is_instance_valid(pb) and not done.has(pb.get_instance_id()):
						(pb as Node3D).position += up
						done[pb.get_instance_id()] = true
	for i in range(int(mark.buildings), buildings.size()):
		var bd = buildings[i]
		if bd == null:
			continue
		for n in bd.parts:
			lift.call(n)
			_base_y(n, dy)
		bd.lift_by(dy)
		lifted["houses"] += 1
		lifted["sum"] += roundi(bd.centre.y * 20.0) * 13 + roundi(bd.upper_y * 20.0) * 17
	for i in range(int(mark.boxes), boxes.size()):
		var b: Dictionary = boxes[i]
		b["center"] = (b["center"] as Vector3) + up
		b["lift"] = true
		var c: Vector3 = b["center"]
		lifted["boxes"] += 1
		lifted["sum"] += roundi(c.x * 20.0) * 3 + roundi(c.y * 20.0) * 7 + roundi(c.z * 20.0) * 11
		lift.call(b.get("body"))
		lift.call(b.get("mesh"))
		for sk in b.get("skins", []):
			if sk is Dictionary:
				lift.call(sk.get("mesh"))
	for n in nodes:
		lift.call(n)
		_base_y(n, dy)



func _mud_stones() -> Array:
	var out: Array = []
	var builders: Array = desert_tops.duplicate()
	builders.push_front(desert)
	for dv in builders:
		if dv != null and is_instance_valid(dv) and (dv as DesertVillages).walls != null:
			out.append_array((dv as DesertVillages).walls.wall_stones())
	return out





static var old_base_y: = UserArgs.args.has("--oldbasey")


func _base_y(n, dy: float, depth: = 0) -> void :
	if old_base_y or n == null or not is_instance_valid(n) or depth > 6:
		return
	if n is GeometryInstance3D and _plastered(n):
		(n as GeometryInstance3D).set_instance_shader_parameter(&"base_y", dy)
		lifted["plastered"] += 1
	for c in (n as Node).get_children():
		_base_y(c, dy, depth + 1)


static func _plastered(g: GeometryInstance3D) -> bool:
	var mats: Array = [g.material_override]
	if g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
		var mi: = g as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			mats.append(mi.get_surface_override_material(s))
			mats.append(mi.mesh.surface_get_material(s))
	for m in mats:
		if m is ShaderMaterial and (m as ShaderMaterial).shader != null\
		and ((m as ShaderMaterial).shader.resource_path.ends_with("village_plaster.gdshader")
				or (m as ShaderMaterial).shader.resource_path.ends_with("mud_wall.gdshader")
				or (m as ShaderMaterial).shader.resource_path.ends_with("mud_wall_cut.gdshader")
				or (m as ShaderMaterial).shader.resource_path.ends_with("mud_wall_cut_shadow.gdshader")):
			return true
	return false




func spawn_building(c: Vector3, s: Vector2, seed_v: int, front: = -1, storeys: = 0, 
		church: = false) -> void :
	await _spawn_building(c, s, seed_v, front, storeys, church)






func raise_block(r: Rect2, storeys: int, seed_v: int, yard_lo: = true, wreck: = 0.0, mall: = false) -> PanelBlock:
	var L: = PanelLayout.make(r, storeys, seed_v, yard_lo)

	if mall:
		L.as_mall()
	var pb: = PanelBlock.new()
	add_child(pb)
	await pb.raise(self, L, style, wreck)
	blocks.append(pb)
	buildings.append(pb.building)
	frames.append(null)


	block_top = maxf(block_top, L.roof_y() + L.hut_h() + 2.0)
	var keep: = L.rect.grow(PanelLayout.FACADE_T)
	_no_build.append(keep)
	if way != null:
		way.keep.append(keep)
	upper_slots.append_array(pb.slots)



	if skin != null and _planting_ready():
		_recull_planting_within(keep)
	return pb




func raise_hall(h: IndustrialTown.Hall) -> IndHall:
	var hall: = IndHall.new()
	add_child(hall)
	hall.raise(self, h, style)
	halls.append(hall)
	buildings.append(hall.building)
	frames.append(null)
	block_top = maxf(block_top, hall.top_y() + 2.0)
	var keep: = h.rect.grow(0.4)
	_no_build.append(keep)
	if way != null:
		way.keep.append(keep)
	if skin != null and _planting_ready():
		_recull_planting_within(keep)
	return hall


func building_fits(c: Vector3, s: Vector2, on_flag: = false) -> bool:
	return _building_fits(c, s, on_flag)




func fit_refusal(c: Vector3, s: Vector2) -> String:
	if absf(c.x) + s.x * 0.5 > half - 6.0 or absf(c.z) + s.y * 0.5 > half - 6.0:
		return "off the map"
	var r: = Rect2(c.x - s.x * 0.5, c.z - s.y * 0.5, s.x, s.y)
	if plan != null and not plan.rect_clear_of_roads(r, 0.55):
		return "a road"
	for sp in spawns:
		if r.grow(SPAWN_CLEAR).has_point(Vector2(sp.x, sp.z)):
			return "a start at %.0f, %.0f" % [sp.x, sp.z]
	for f in flags:
		if r.grow(FLAG_CLEAR).has_point(Vector2(f.x, f.z)):
			return "a flag at %.0f, %.0f" % [f.x, f.z]
	var apart: = SETBACK_SIDE if plan != null else 7.0
	for other: Rect2 in _no_build:
		if r.grow(apart).intersects(other):
			return "ground kept at %.0f, %.0f (%.0f x %.0f)" % [other.position.x, other.position.y, other.size.x, other.size.y]
	return ""


func front_face(front: Vector2) -> int:
	return _front_face(front)


func _spawn_building(c: Vector3, s: Vector2, seed_v: int, front: = -1, 
		storeys: = 0, church: = false, farm: = false, barn: = false) -> void :
	var gen: = BuildingGen.new()
	gen.farm = farm

	gen.barn = barn












	_fixed_scope = true
	gen.storeys = storeys
	gen.church = church







	gen.look = next_house_look.duplicate()
	var b = await gen.generate(self, c, s, seed_v, 
		UPPER_RATE_CITY if is_city else UPPER_RATE, front)
	_fixed_scope = false
	buildings.append(b)

	if barn:
		Barn.report(gen, b)



	frames.append(gen.frame)
	_no_build.append(b.rect)










	if way != null:
		way.keep.append(b.rect.grow(BuildingGen.WALL_T))




	upper_slots.append_array(b.upper_slots)



























func _park(p: TownPlan.Plot) -> void :
	var r: = p.rect.grow(-0.5)
	if r.size.x < 8.0 or r.size.y < 8.0:
		return




	var h: = PARK_WALL_H
	for side in 4:
		var along_x: bool = side < 2
		var run: float = r.size.x if along_x else r.size.y





		var arms: = _wall_runs(run, _rng.randf_range(0.62, 0.88))
		var at: = 0.0
		var piece: = 0
		for l in arms:
			var gap: bool = piece % 2 == 1
			piece += 1
			if gap or l < 1.4:
				at += l
				continue
			var c: Vector3
			var sz: Vector3
			if along_x:
				var z: float = r.position.y if side == 0 else r.end.y
				c = Vector3(r.position.x + at + l * 0.5, 0.0, z)
				sz = Vector3(l, h, PARK_WALL_T)
			else:
				var x: float = r.position.x if side == 2 else r.end.x
				c = Vector3(x, 0.0, r.position.y + at + l * 0.5)
				sz = Vector3(PARK_WALL_T, h, l)
			at += l
			var foot: = Rect2(c.x - sz.x * 0.5, c.z - sz.z * 0.5, sz.x, sz.z)



			if plan != null and not plan.rect_clear_of_roads(foot, 0.4):
				continue
			_add_box(c, sz, _mat_low, {"dress": false})




			add_decor(Vector3(c.x, h * 0.5, c.z), sz, _mat_low)
			add_decor(Vector3(c.x, h + PARK_COPE_T * 0.5, c.z), 
				Vector3(sz.x + 0.1, PARK_COPE_T, sz.z + 0.1), _mat_pillar)











	var mid: = r.get_center()
	var long_z: bool = r.size.y >= r.size.x
	var span: float = maxf(r.size.x, r.size.y)
	var n: = clampi(int(span / 42.0), 1, 4)
	for i in n:
		var f: float = (float(i) + 0.5) / float(n)
		var at: = mid
		var off: float = (_rng.randf() - 0.5) * minf(r.size.x, r.size.y) * 0.22
		if long_z:
			at = Vector2(mid.x + off, lerpf(r.position.y, r.end.y, f))
		else:
			at = Vector2(lerpf(r.position.x, r.end.x, f), mid.y + off)
		_park_feature(Vector3(at.x, 0.0, at.y), r)










func _park_feature(c: Vector3, within: Rect2) -> void :
	var span: float = minf(within.size.x, within.size.y)
	if span < 12.0:
		return
	var kind: = _rng.randi() % 3
	if kind == 0:



		var w: = _rng.randf_range(2.2, 3.2)
		_add_box(c, Vector3(w, LOW * 0.92, w), _mat_pillar, {"dress": false})
		add_decor(c + Vector3(0.0, LOW * 0.46, 0.0), 
			Vector3(w, LOW * 0.92, w), _mat_pillar)
		add_decor(c + Vector3(0.0, LOW * 0.92 + 0.85, 0.0), 
			Vector3(w * 0.3, 1.7, w * 0.3), _mat_wall2)
		return


	var rad: float = clampf(span * 0.16, 2.4, 4.6)
	var n: = 8
	for i in n:
		var a: = TAU * float(i) / float(n) + _rng.randf_range(-0.06, 0.06)
		var at: = c + Vector3(cos(a) * rad, 0.0, sin(a) * rad)
		_add_box(at, Vector3(0.85, LOW, 0.85), _mat_pillar, {"dress": false})
		add_decor(at + Vector3(0.0, LOW * 0.5, 0.0), 
			Vector3(0.85, LOW, 0.85), _mat_pillar)
	if kind == 1:



		add_decor(c + Vector3(0.0, LOW + 0.26, 0.0), 
			Vector3(rad * 2.3, 0.22, rad * 2.3), _mat_pillar)








func _wall_runs(run: float, decay: float) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	var holes: = 1 if decay < 0.45 else (2 if decay < 0.72 else 3)
	var pieces: = holes + 1



	var weights: = PackedFloat32Array()
	var sum: = 0.0
	for i in pieces:
		var w: = _rng.randf_range(0.6, 1.6)
		weights.append(w)
		sum += w
	var wall_frac: = clampf(1.0 - decay * 0.55, 0.35, 0.92)
	var wall_total: = run * wall_frac
	var gap_total: = run - wall_total
	for i in pieces:
		out.append(wall_total * weights[i] / sum)
		if i < holes:
			out.append(gap_total / float(holes) * _rng.randf_range(0.7, 1.3))


	var total: = 0.0
	for v in out:
		total += v
	var k: = run / maxf(total, 0.001)
	for i in out.size():
		out[i] *= k
	return out









func _yard(p: TownPlan.Plot) -> void :



	var thin: float = minf(p.rect.size.x, p.rect.size.y)
	var inset: = clampf(_rng.randf_range(1.4, 3.0), 0.35, maxf((thin - 5.6) * 0.5, 0.35))
	var r: = p.rect.grow( - inset)
	if r.size.x < 5.0 or r.size.y < 5.0:
		return
	if not _clear_for_ruin(r):
		return
	var gate: = _front_face(p.front)
	for side in 4:
		var tall: bool = _rng.randf() < 0.55
		var h: = (HIGH if tall else LOW) * _rng.randf_range(0.88, 1.02)
		var mat: = _mat_wall if tall else _mat_low
		var along_x: bool = side < 2
		var run: float = r.size.x if along_x else r.size.y



		var arms: = PackedFloat32Array([run])
		if side == gate and run > 6.0 and _rng.randf() < 0.85:
			var door: = _rng.randf_range(2.6, 3.6)
			var lead: = (run - door) * _rng.randf_range(0.32, 0.68)
			arms = PackedFloat32Array([lead, - door, run - door - lead])
		var at: = 0.0
		for l in arms:
			if l < 0.0:
				at += - l
				continue
			if l < 0.6:
				at += l
				continue
			if along_x:
				var z: float = r.position.y if side == 0 else r.end.y
				_add_box(Vector3(r.position.x + at + l * 0.5, 0.0, z), 
					Vector3(l, h, WALL_T), mat)
			else:
				var x: float = r.position.x if side == 2 else r.end.x
				_add_box(Vector3(x, 0.0, r.position.y + at + l * 0.5), 
					Vector3(WALL_T, h, l), mat)
			at += l
	if _rng.randf() < 0.5:
		var c: = r.get_center()
		_add_box(Vector3(c.x, 0.0, c.y), 
			Vector3(_rng.randf_range(1.2, 2.4), LOW, _rng.randf_range(1.2, 2.2)), 
			_mat_low)
	_no_build.append(r)







func ground_free(r: Rect2, pad: float, on_road: = false) -> bool:
	if absf(r.position.x) > half - 3.0 or absf(r.end.x) > half - 3.0\
	or absf(r.position.y) > half - 3.0 or absf(r.end.y) > half - 3.0:
		return false

	if Terraces.on and Terraces.rect_on_rock(r, pad + 0.5):
		return false




	if water != null and not water.rect_dry(r.grow(pad), WATER_MARGIN):
		return false
	if not on_road and plan != null and not plan.rect_clear_of_roads(r, pad):
		return false
	for sp in spawns:
		if r.grow(SPAWN_CLEAR).has_point(Vector2(sp.x, sp.z)):
			return false
	for other: Rect2 in _no_build:
		if not r.grow(pad).intersects(other):
			continue












		if _is_park(other) and other.grow(-0.8).encloses(r):
			continue
		return false
	return true



func _is_park(r: Rect2) -> bool:
	for pk in parks:
		if pk == r:
			return true
	return false





















func bank_free(r: Rect2, pad: float) -> bool:
	if absf(r.position.x) > half - 3.0 or absf(r.end.x) > half - 3.0\
	or absf(r.position.y) > half - 3.0 or absf(r.end.y) > half - 3.0:
		return false
	if plan != null and not plan.rect_clear_of_roads(r, pad):
		return false
	for sp in spawns:
		if r.grow(SPAWN_CLEAR).has_point(Vector2(sp.x, sp.z)):
			return false
	for other: Rect2 in _no_build:
		if r.grow(pad).intersects(other):
			return false
	return true




func reserve(r: Rect2) -> void :
	_no_build.append(r)




func _clear_for_ruin(r: Rect2) -> bool:
	if water != null and not water.rect_dry(r, WATER_MARGIN):
		return false
	if absf(r.position.x) > half - 3.0 or absf(r.end.x) > half - 3.0\
	or absf(r.position.y) > half - 3.0 or absf(r.end.y) > half - 3.0:
		return false
	if plan != null and not plan.rect_clear_of_roads(r, 0.8):
		return false
	for sp in spawns:
		if r.grow(SPAWN_CLEAR).has_point(Vector2(sp.x, sp.z)):
			return false
	for other: Rect2 in _no_build:
		if r.grow(1.4).intersects(other):
			return false
	return true












func building_at(p: Vector3, pad: = 0.0) -> BuildingGen.Building:
	for b in buildings:




		if b.fallen:
			continue
		if b.contains(p, pad):
			return b
	return null










func _make_interior() -> void :
	var cells: = int(floor((half * 2.0 - 4.0) / LATTICE))
	var span: = cells * LATTICE
	var base: = - span * 0.5 + LATTICE * 0.5

	for cj in cells:
		for ci in cells:
			var c: = Vector3(base + ci * LATTICE, 0.0, base + cj * LATTICE)

			var room: = (LATTICE - FOOTPRINT) * 0.5
			c += Vector3(_rng.randf_range( - room, room), 0.0, _rng.randf_range( - room, room))
			if _blocked(c, 1.0):
				continue





			if _rng.randf() > _density(c):
				continue
			_draw_structure(c)






	var loose: = int(cells * cells * 0.5 * _density_scale
		* lerpf(1.0, 0.35, _density_clump))
	var open_seen: = 0
	for _i in loose:
		var p: = Vector3(_rng.randf_range( - half + 5.0, half - 5.0), 0.0, 
			_rng.randf_range( - half + 5.0, half - 5.0))
		if _blocked(p, 0.0):
			continue
		var s: = _rng.randf_range(1.5, 2.6)
		var size: = Vector3(s, LOW, _rng.randf_range(1.2, 2.4))



		var keep: = _keep_loose_cover(open_seen, p)
		if _is_open_country(p):
			open_seen += 1
		if not keep:
			continue
		_add_box(p, size, _mat_low)




func in_town(p: Vector3) -> bool:
	if plan == null:
		return true
	for i in plan.towns.size():
		var t: Vector3 = plan.towns[i]
		if Vector2(p.x - t.x, p.z - t.z).length()\
		< float(plan.radius[i]) * BARE_TOWN_SCALE:
			return true
	return false







func dress_ok(p: Vector3) -> bool:

	if Terraces.on and Terraces.rock_near(p, 0.8):
		return false
	return not bare_country or in_town(p)















static var release_on: bool = not UserArgs.args.has("--oldpiecefree")

static var released: = 0



static func release_piece(mi: MeshInstance3D) -> bool:
	if mi == null:
		return false
	var any: = false
	for i in mi.get_surface_override_material_count():
		if mi.get_surface_override_material(i) != null:
			mi.set_surface_override_material(i, null)
			any = true
	return any



func release_pieces() -> int:
	var n: = 0
	for c in get_children():
		if c is MeshInstance3D and release_piece(c as MeshInstance3D):
			n += 1
	released = n
	return n




func _notification(what: int) -> void :
	if what == NOTIFICATION_PREDELETE and release_on:
		release_pieces()
	if what == NOTIFICATION_PREDELETE and plan != null and plan.farm != null:
		plan.farm.release()





var build_ms: = {}
var _bt_us: = 0
var _bt_waited: = 0


func _bt(phase: String) -> void :
	var now: = Time.get_ticks_usec()


	var waited: = CampaignBuild.waited_us - _bt_waited
	build_ms[phase] = float(build_ms.get(phase, 0.0)) + (now - _bt_us - waited) / 1000.0
	_bt_us = now
	_bt_waited = CampaignBuild.waited_us




func _cut(part: StringName) -> void :
	await CampaignBuild.point(part)
	_bt_us = Time.get_ticks_usec()
	_bt_waited = CampaignBuild.waited_us




func _is_open_country(p: Vector3) -> bool:
	if plan == null or is_city or plan.towns.is_empty():
		return false
	for i in plan.towns.size():
		var t: Vector3 = plan.towns[i]
		var r: float = plan.radius[i]
		if Vector2(p.x - t.x, p.z - t.z).length() < r * TOWN_SKIRT_SCALE:
			return false
	return true









func _keep_loose_cover(candidate: int, p: Vector3) -> bool:
	if not _is_open_country(p):
		return true
	var wheel: = float((candidate * COUNTRY_LOOSE_STRIDE) % COUNTRY_LOOSE_WHEEL)\
	/ float(COUNTRY_LOOSE_WHEEL)
	return wheel < _loose_keep(p) * _open_cut(p)












func _open_cut(p: Vector3) -> float:
	if town_half >= half - 0.5:
		return 1.0
	if not _is_open_country(p):
		return 1.0
	return clampf(RtsSettings.i().open_cover, 0.0, 1.0)






func _loose_keep(p: Vector3) -> float:
	var rate: = _country_rate(p)
	var f: = clampf((COUNTRY_NEAR_RATE - rate)
		/ maxf(COUNTRY_NEAR_RATE - COUNTRY_FAR_RATE, 0.001), 0.0, 1.0)
	return lerpf(COUNTRY_LOOSE_NEAR, COUNTRY_LOOSE_FAR, f)




func _density(p: Vector3) -> float:
	var a: = sin(p.x * 0.055 + _phase.x) * cos(p.z * 0.048 + _phase.y)
	var b: = sin((p.x + p.z) * 0.031 + _phase.z)
	var raw: = clampf(0.62 + 0.34 * a + 0.2 * b, 0.22, 1.0)














	var shaped: = raw * raw * (3.0 - 2.0 * raw)
	var d: = lerpf(raw, shaped * shaped, _density_clump) * _density_scale
	if plan == null:
		return d





	for i in plan.towns.size():
		var t: Vector3 = plan.towns[i]
		var r: float = plan.radius[i]
		var dist: = Vector2(p.x - t.x, p.z - t.z).length()
		if dist < r * TOWN_CORE_SCALE:
			return 0.0
	return d * _country_rate(p) * _sprawl_thin(p) * _open_cut(p)

























func _country_rate(p: Vector3) -> float:
	if plan == null or plan.towns.is_empty():
		return COUNTRY_NEAR_RATE



	var best: = INF
	var best_r: = 1.0
	for i in plan.towns.size():
		var t: Vector3 = plan.towns[i]
		var r: float = maxf(float(plan.radius[i]), 1.0)
		var dist: = Vector2(p.x - t.x, p.z - t.z).length()
		if dist - r * TOWN_SKIRT_SCALE < best - best_r * TOWN_SKIRT_SCALE:
			best = dist
			best_r = r


	var core: = best_r * TOWN_CORE_SCALE
	var skirt: = best_r * TOWN_SKIRT_SCALE
	if best < skirt:
		var g: = smoothstep(0.0, 1.0, 
			clampf((best - core) / maxf(skirt - core, 0.001), 0.0, 1.0))
		return lerpf(COUNTRY_EDGE_RATE, COUNTRY_NEAR_RATE, g)
	var f: = smoothstep(0.0, 1.0, clampf((best - skirt) / COUNTRY_FADE, 0.0, 1.0))
	return lerpf(COUNTRY_NEAR_RATE, COUNTRY_FAR_RATE, f)















func _sprawl_thin(p: Vector3) -> float:
	if town_half >= half - 0.5:
		return 1.0







	var inner: = half * 0.54
	if plan != null:
		for i in plan.towns.size():
			var t: Vector3 = plan.towns[i]
			inner = maxf(inner, 
				Vector2(t.x, t.z).length() + float(plan.radius[i]) * TOWN_SKIRT_SCALE)
	if inner >= half:
		return 1.0
	var dist: = Vector2(p.x, p.z).length()
	if dist <= inner:
		return 1.0
	var f: = clampf((dist - inner) / maxf(half - inner, 1.0), 0.0, 1.0)
	return lerpf(1.0, 1.0 - clampf(RtsSettings.i().sprawl_thinning, 0.0, 1.0), f)


func _draw_structure(c: Vector3) -> void :
	var quarter: = _rng.randi_range(0, 3) * PI * 0.5
	match _rng.randi_range(0, 5):
		0: _compound(c, quarter)
		1: _l_wall(c, quarter)
		2: _long_wall(c, quarter)
		3: _bunker(c, quarter)
		4: _crate_cluster(c)
		_: _split_wall(c, quarter)




func _compound(c: Vector3, rot: float) -> void :
	var w: = _rng.randf_range(4.4, FOOTPRINT)
	var arm: = w * 0.42
	for i in 4:
		var a: = rot + i * PI * 0.5
		var n: = Vector3(cos(a), 0.0, sin(a))
		var t: = Vector3( - n.z, 0.0, n.x)
		var tall: bool = i % 2 == 0 or _rng.randf() < 0.5
		_wall_along(c + n * (w * 0.5), t, arm, HIGH if tall else LOW, 
			_mat_wall2 if tall else _mat_low)
	if _rng.randf() < 0.5:
		_add_box(c, Vector3(1.3, PILLAR, 1.3), _mat_pillar)


func _l_wall(c: Vector3, rot: float) -> void :
	var n: = Vector3(cos(rot), 0.0, sin(rot))
	var t: = Vector3( - n.z, 0.0, n.x)
	var a: = _rng.randf_range(2.6, FOOTPRINT * 0.5)
	var b: = _rng.randf_range(2.6, FOOTPRINT * 0.5)
	_wall_along(c, t, a, HIGH, _mat_wall)
	_wall_along(c + t * (a * 0.5 - WALL_T * 0.5) + n * (b * 0.5), n, b, HIGH, _mat_wall)
	_add_box(c + t * (a * 0.5), Vector3(1.25, PILLAR, 1.25), _mat_pillar)


func _long_wall(c: Vector3, rot: float) -> void :
	var t: = Vector3(cos(rot), 0.0, sin(rot))
	var len: = _rng.randf_range(4.5, FOOTPRINT)
	_wall_along(c, t, len, HIGH, _mat_wall)
	_add_box(c + t * (len * 0.5), Vector3(1.25, PILLAR, 1.25), _mat_pillar)
	if _rng.randf() < 0.6:
		var n: = Vector3( - t.z, 0.0, t.x)
		_add_box(c + n * _rng.randf_range(2.0, 2.8), 
			Vector3(2.2, LOW, 1.4), _mat_low)




func _bunker(c: Vector3, rot: float) -> void :
	var w: = _rng.randf_range(3.6, 5.2)
	for i in 4:
		var a: = rot + i * PI * 0.5
		var n: = Vector3(cos(a), 0.0, sin(a))
		var t: = Vector3( - n.z, 0.0, n.x)
		var tall: bool = i == 0
		_wall_along(c + n * (w * 0.5), t, w * 0.82, HIGH if tall else LOW, 
			_mat_wall2 if tall else _mat_low)


func _crate_cluster(c: Vector3) -> void :
	for i in _rng.randi_range(3, 6):
		var p: = c + Vector3(_rng.randf_range(-2.4, 2.4), 0.0, _rng.randf_range(-2.4, 2.4))
		var tall: bool = _rng.randf() < 0.22
		_add_box(p, Vector3(_rng.randf_range(1.3, 2.3), 
			HIGH if tall else LOW, _rng.randf_range(1.3, 2.3)), 
			_mat_wall2 if tall else _mat_low)




func _split_wall(c: Vector3, rot: float) -> void :
	var t: = Vector3(cos(rot), 0.0, sin(rot))
	var arm: = _rng.randf_range(1.8, 2.6)
	var gap: = _rng.randf_range(1.4, 2.2)
	for s in [-1.0, 1.0]:
		_wall_along(c + t * s * (gap * 0.5 + arm * 0.5), t, arm, HIGH, _mat_wall)
		_add_box(c + t * s * (gap * 0.5), Vector3(1.2, PILLAR, 1.2), _mat_pillar)





func _wall_along(c: Vector3, t: Vector3, len: float, h: float, mat: Material) -> void :
	var along_x: bool = absf(t.x) > absf(t.z)
	var size: = Vector3(len, h, WALL_T) if along_x else Vector3(WALL_T, h, len)
	_add_box(c, size, mat)






















func _make_perimeter() -> void :
	var d: = half - WALL_T * 0.5
	var opts: = {"fixed": true} if old_edge\
	else {"fixed": true, "edge": true, "body": false}


	for s in [-1.0, 1.0]:
		for axis in 2:
			var runs: = maxi(3, int(half / 7.0))
			var seg: = (half * 2.0) / float(runs)
			for k in runs:
				if _rng.randf() < 0.22 and k > 0 and k < runs - 1:
					continue
				var o: = - half + seg * (k + 0.5)
				var c: = Vector3(o, 0.0, s * d) if axis == 0 else Vector3(s * d, 0.0, o)





				if water != null and water.wet(Vector2(c.x, c.z), -0.5):
					continue
				var size: = Vector3(seg, HIGH, WALL_T) if axis == 0\
				else Vector3(WALL_T, HIGH, seg)




				_add_box(c, size, _mat_wall, opts)

	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(Vector3(sx * (half - 0.95), 0, sz * (half - 0.95)), 
				Vector3(1.9, PILLAR, 1.9), _mat_pillar, opts)




func _retire_edge() -> void :
	for b in boxes:
		if b.get("edge", false) and not b.get("dead", false):
			_kill_box(b)































func open_perimeter(at: Vector3, width: float) -> int:
	var went: = 0
	for i in range(boxes.size() - 1, -1, -1):
		var b: Dictionary = boxes[i]
		if b.get("dead", false) or not b.get("fixed", false):
			continue
		var c: Vector3 = b.center




		var edge: = maxf(absf(c.x), absf(c.z))
		if edge < half - 2.5:
			continue
		if Vector2(c.x - at.x, c.z - at.z).length() > width:
			continue
		went += 1
		if not BuildingGen.old_house:
			_kill_box(b)
			continue

		if b.has("body") and is_instance_valid(b.body):
			b.body.queue_free()
		if b.has("mesh") and is_instance_valid(b.mesh):
			b.mesh.queue_free()
		boxes.remove_at(i)
	if BuildingGen.old_house:
		for i in boxes.size():
			boxes[i].id = i
	return went

































func clear_way(pts: PackedVector2Array, width: float, skip: Array = [], 
		owe: RaiseOwed = null) -> Rect2:
	cleared.clear()
	if way == null or pts.size() < 2:
		return Rect2()
	var first_seg: = way.segs.size()






	var touched: = way.add(pts, width, skip, owe == null)

	var reach: = width * 0.5
	var killed: Array[Dictionary] = []
	for i in _boxes_along(pts, reach):
		var b: Dictionary = boxes[i]
		if b.dead or b.get("fixed", false):
			continue
		var c: Vector3 = b.center
		var s: Vector3 = b.size


		if not _near_polyline(Vector2(c.x, c.z), pts, reach
				+ maxf(s.x, s.z) * 0.5):
			continue
		if _footprint_gap(b, pts) > reach:
			continue
		if WayField.excluded(Vector2(c.x, c.z), skip):
			continue










		if building_at(c, BuildingGen.WALL_T) != null:
			continue
		killed.append(b)
	if owe != null:
		var feet: Array[Rect2] = []
		for b in killed:
			var c: Vector3 = b.center
			var s: Vector3 = b.size
			var foot: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)
			touched = _grow_rect(touched, Vector2(c.x, c.z), maxf(s.x, s.z))
			cleared.append({"id": int(b.get("id", -1)), "rect": foot})
			feet.append(foot)
			_kill_box(b)
		var job: = {"first": first_seg, "last": way.segs.size(), "skip": skip, 
			"feet": feet, "pts": pts, "reach": reach, "rest": true}
		owe.owe(&"owe_way", _pay_way.bind(job))
		owe.owe(&"owe_dress", _pay_way_dress.bind(job))
		owe.owe(&"owe_cull", _pay_way_cull.bind(job))
		return touched
	if killed.is_empty() and touched.size == Vector2.ZERO:
		return Rect2()



	var owned: = _owned_nodes()

	for b in killed:
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		var foot: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)



		way.cut(foot.grow(0.35))
		touched = _grow_rect(touched, Vector2(c.x, c.z), maxf(s.x, s.z))

		cleared.append({"id": int(b.get("id", -1)), "rect": foot})
		_kill_box(b)
	way.flush()

	_free_dressing(pts, reach, skip, owned)





	if (CampaignBuild.skip_world_rebuild or OneRebuild.owed) and not _planting_ready():
		return touched
	if corridor_cull and _planting_ready():
		_cull_planting_along(way.segs.slice(first_seg))
	else:
		_cull_planting()
	return touched




func _owned_nodes() -> Dictionary:
	var owned: = {}
	for b in boxes:
		if b.get("body") != null and is_instance_valid(b.body):
			owned[(b.body as Node).get_instance_id()] = true
		if b.get("mesh") != null and is_instance_valid(b.mesh):
			owned[(b.mesh as Node).get_instance_id()] = true
	return owned






func _pay_way(job: Dictionary) -> void :
	if way == null:
		job.rest = false
		return
	var touched: = way.stamp_segs(int(job.first), int(job.last), job.skip)
	var feet: Array[Rect2] = job.feet
	if feet.is_empty() and touched.size == Vector2.ZERO:
		job.rest = false
		return
	for foot: Rect2 in feet:
		way.cut(foot.grow(0.35))
	way.flush()




func _pay_way_dress(job: Dictionary) -> bool:
	if not bool(job.rest):
		return true
	if not dress_slices_on:
		_free_dressing(job.pts, float(job.reach), job.skip, _owned_nodes())
		return true
	return _dress_slice(job)















func _dress_slice(job: Dictionary) -> bool:
	var until: int = RaiseOwed.until_us
	var pts: PackedVector2Array = job.pts
	var reach: = float(job.reach)
	if not job.has("kids"):
		var lo0: = pts[0]
		var hi0: = pts[0]
		for q in pts:
			lo0 = Vector2(minf(lo0.x, q.x), minf(lo0.y, q.y))
			hi0 = Vector2(maxf(hi0.x, q.x), maxf(hi0.y, q.y))
		job["lo"] = lo0 - Vector2(reach, reach)
		job["hi"] = hi0 + Vector2(reach, reach)
		job["kids"] = get_children()
		job["kid_at"] = 0
		job["cand"] = []
		job["owned"] = {}
		job["box_at"] = 0
		dress_slices_begun += 1
	dress_slices_paid += 1
	var kids: Array = job.kids
	var cand: Array = job.cand
	var lo: Vector2 = job.lo
	var hi: Vector2 = job.hi
	var i: int = job.kid_at
	var n: = kids.size()
	while i < n:
		var stop: = mini(i + DRESS_SLICE, n)
		while i < stop:
			var c: Variant = kids[i]
			i += 1
			if not is_instance_valid(c):
				continue
			var node: = c as Node3D
			if node == null:
				continue
			var at: Vector3 = node.position
			if at.x < lo.x or at.x > hi.x or at.z < lo.y or at.z > hi.y:
				continue
			if node.name in ["Deck", "Plinth", "FloorBody", "Skin", "StreetProps", 
					"TerrainProps", "Floor", "Ground"]:
				continue
			if at.is_zero_approx():
				continue
			var p: = Vector2(at.x, at.z)
			if WayField.excluded(p, job.skip):
				continue
			if not _near_polyline(p, pts, reach):
				continue
			cand.append(node)
		if i < n and Time.get_ticks_usec() >= until:
			job["kid_at"] = i
			return false
	job["kid_at"] = i
	if not cand.is_empty():
		var owned: Dictionary = job.owned
		var j: int = job.box_at
		while j < boxes.size():
			var stop_b: = mini(j + DRESS_SLICE, boxes.size())
			while j < stop_b:
				var b: Dictionary = boxes[j]
				j += 1
				if b.get("body") != null and is_instance_valid(b.body):
					owned[(b.body as Node).get_instance_id()] = true
				if b.get("mesh") != null and is_instance_valid(b.mesh):
					owned[(b.mesh as Node).get_instance_id()] = true
			if j < boxes.size() and Time.get_ticks_usec() >= until:
				job["box_at"] = j
				return false
		job["box_at"] = j
		var collect: Variant = job.get("collect")
		var k: int = job.get("take_at", 0)
		while k < cand.size():
			var stop_c: = mini(k + DRESS_TAKE, cand.size())
			while k < stop_c:
				var c: Variant = cand[k]
				k += 1
				if not is_instance_valid(c):
					continue
				var node: = c as Node3D
				if owned.has(node.get_instance_id()):
					continue
				if building_at(Vector3(node.position.x, 0.0, node.position.z), BuildingGen.WALL_T + 0.6) != null:
					continue
				if collect != null:
					(collect as Array).append(node)
				else:
					node.queue_free()
			if k < cand.size() and Time.get_ticks_usec() >= until:
				job["take_at"] = k
				return false

	job.erase("kids")
	job.erase("cand")
	job.erase("owned")
	return true



func _pay_way_cull(job: Dictionary) -> void :
	if not bool(job.rest) or way == null:
		return
	if corridor_cull and _planting_ready():
		_cull_planting_along(way.segs.slice(int(job.first), int(job.last)))
	else:
		_cull_planting()









func _boxes_along(pts: PackedVector2Array, reach: float) -> PackedInt32Array:
	var n: = boxes.size()
	var seen: = PackedByteArray()
	seen.resize(n)
	seen.fill(0)
	var out: = PackedInt32Array()
	for k in range(pts.size() - 1):
		var a: = pts[k]
		var b: = pts[k + 1]
		var mid: = (a + b) * 0.5
		var half_span: = maxf(absf(b.x - a.x), absf(b.y - a.y)) * 0.5
		for i in _near_boxes(Vector3(mid.x, 0.0, mid.y), half_span + reach, n):
			if seen[i] == 0:
				seen[i] = 1
				out.append(i)
	out.sort()
	return out










func _free_dressing(pts: PackedVector2Array, reach: float, skip: Array, 
		owned: Dictionary) -> void :


	var lo: = pts[0]
	var hi: = pts[0]
	for p in pts:
		lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
		hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))
	lo -= Vector2(reach, reach)
	hi += Vector2(reach, reach)
	for child in get_children():
		var n: = child as Node3D
		if n == null:
			continue
		if n.position.x < lo.x or n.position.x > hi.x\
		or n.position.z < lo.y or n.position.z > hi.y:
			continue
		if owned.has(n.get_instance_id()):
			continue



		if n.name in ["Deck", "Plinth", "FloorBody", "Skin", "StreetProps", 
				"TerrainProps", "Floor", "Ground"]:
			continue








		if n.position.is_zero_approx():
			continue
		var p: = Vector2(n.position.x, n.position.z)
		if WayField.excluded(p, skip):
			continue
		if not _near_polyline(p, pts, reach):
			continue




		if building_at(Vector3(p.x, 0.0, p.y), BuildingGen.WALL_T + 0.6) != null:
			continue
		n.queue_free()










func _cull_planting() -> void :
	if skin == null:
		return
	var keep: = _planting_keep(_deck_rects)
	skin.cull_shrubs(keep)
	if growth != null:
		growth.cull(keep)
















func _cull_planting_along(segs: Array) -> void :
	if skin == null or segs.is_empty():
		return
	var ring: = _planting_ring()
	for s in segs:
		var one: = [s]
		var a: Vector2 = s.a
		var b: Vector2 = s.b
		var area: = Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), 
			Vector2(absf(b.x - a.x), absf(b.y - a.y))).grow(
				float(s.w) * 0.5 + PLANT_REACH + 0.1)
		var reject: = func(p: Vector3) -> bool:
			for o: Vector2 in ring:
				if WayField.covers_among(Vector2(p.x + o.x, p.z + o.y), one):
					return true
			return false
		skin.cull_shrubs_within(area, reject)
		if growth != null:
			growth.cull_within(area, reject)
	skin.cull_shrubs_flush()














func _recull_planting_within(region: Rect2) -> void :
	var area: = region.grow(PLANT_REACH + 0.1)
	var near: = area.grow(PLANT_REACH + 0.1)
	var rects: Array = []
	for r: Rect2 in _deck_rects:
		if r.intersects(near, true):
			rects.append(r)
	var segs: Array = []
	if way != null:
		for s in way.segs:
			var box: = Rect2(s.a as Vector2, Vector2.ZERO).expand(s.b as Vector2)
			if box.grow(float(s.w) * 0.5).intersects(near, true):
				segs.append(s)
	var keep: = _planting_keep(rects, segs)
	skin.recull_shrubs_within(area, keep)
	if growth != null:
		growth.recull_within(area, keep)
	skin.cull_shrubs_flush()






func _planting_ready() -> bool:
	return skin != null and skin.shrubs_culled()\
	and (growth == null or growth.culled())





const PLANT_REACH: = 0.9


static func _planting_ring() -> Array[Vector2]:
	var ring: Array[Vector2] = [Vector2.ZERO]
	for i in 8:
		var a: = TAU * float(i) / 8.0
		ring.append(Vector2(cos(a), sin(a)) * PLANT_REACH)
	return ring


static func _grow_rect(r: Rect2, at: Vector2, pad: float) -> Rect2:
	var one: = Rect2(at - Vector2(pad, pad), Vector2(pad, pad) * 2.0)
	return one if r.size == Vector2.ZERO else r.merge(one)



static func _near_polyline(p: Vector2, pts: PackedVector2Array, reach: float) -> bool:
	var r2: = reach * reach
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var ab: Vector2 = pts[i + 1] - a
		var l2: = maxf(ab.length_squared(), 1e-06)
		var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		if p.distance_squared_to(a + ab * t) <= r2:
			return true
	return false







func _footprint_gap(b: Dictionary, pts: PackedVector2Array) -> float:
	var c: Vector3 = b.center
	var s: Vector3 = b.size
	var lo: = Vector2(c.x - s.x * 0.5, c.z - s.z * 0.5)
	var hi: = Vector2(c.x + s.x * 0.5, c.z + s.z * 0.5)
	var best: = INF
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b2: Vector2 = pts[i + 1]
		var steps: = maxi(1, int(ceil(a.distance_to(b2) / 0.8)))
		for k in range(steps + 1):
			var p: = a.lerp(b2, float(k) / float(steps))
			var dx: = maxf(maxf(lo.x - p.x, p.x - hi.x), 0.0)
			var dz: = maxf(maxf(lo.y - p.y, p.y - hi.y), 0.0)
			best = minf(best, sqrt(dx * dx + dz * dz))
			if best <= 0.0:
				return 0.0
	return best














func perimeter_clear(at: Vector3, width: float) -> bool:
	for b in boxes:
		if b.get("dead", false) or not b.get("fixed", false):
			continue
		var c: Vector3 = b.center
		if maxf(absf(c.x), absf(c.z)) < half - 2.5:
			continue
		if Vector2(c.x - at.x, c.z - at.z).length() <= width * 0.5:
			return false
	return true


func _make_materials() -> void :
	_mat_wall = _concrete(COL_WALL)
	_mat_wall2 = _concrete(COL_WALL_2)
	_mat_pillar = _concrete(COL_PILLAR)
	_mat_low = _concrete(COL_LOW)


func _concrete(c: Color) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.92
	m.metallic = 0.0

	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	return m




var _deck_mat: Material = null

var _bank_mat: ShaderMaterial = null

var _lip_mat: ShaderMaterial = null

const DECK_T: = 0.7
const PLINTH_LIP: = 1.2


func _make_floor() -> void :
	if skin != null:
		skin.make_ground(self, half, ExplosionFX.DECAL_LAYER)
		_deck_mat = skin.mat_ground








		if water != null and is_instance_valid(water):
			_bank_mat = (skin.mat_ground as ShaderMaterial).duplicate()
			water.set_bank_material(_bank_mat)
			way.bind_inert(_bank_mat)





			_lip_mat = Bridge.lip_material(_bank_mat) if not bridges.is_empty() else null
			for b in bridges:
				if is_instance_valid(b):
					b.set_ground_material(_bank_mat, _lip_mat)
	else:
		_deck_mat = _floor_material()




	if field != null and _deck_mat is ShaderMaterial:
		field.apply_to(_deck_mat)
		if _bank_mat != null:
			field.apply_to(_bank_mat)
		if _lip_mat != null:
			field.apply_to(_lip_mat)


		if skin != null and skin.mat_skirt != null:
			field.apply_to(skin.mat_skirt)




	if plan != null and plan.farm != null:
		for m in deck_materials():
			if m is ShaderMaterial:
				plan.farm.apply_to(m)

				if plan.farm.scars != null:
					plan.farm.scars.apply_to(m)

				CityStreets.apply_to(m, self)




	if runs != null:
		for m in deck_materials():
			if m is ShaderMaterial:
				runs.apply_to(m)



	tracks = TrackField.new()
	tracks.setup(half)





	for m in deck_materials():
		tracks.apply_to(m)









	craters = CraterField.new()
	craters.setup(half)
	for m in deck_materials():
		craters.apply_to(m)










	settle = SettleField.new()
	settle.setup(half)
	for m in deck_materials():
		settle.apply_to(m)





	blood = BloodField.new()
	blood.setup(half)
	BloodField.current = blood
	for m in deck_materials():
		blood.apply_to(m, 1.0 if Game.winter else 0.0)
	if runs != null and runs.get("_mat") != null:
		blood.apply_to(runs.get("_mat"))



	if LoadSlices.active:
		await set_deck([Rect2( - half, - half, half * 2.0, half * 2.0)])
	else:
		set_deck([Rect2( - half, - half, half * 2.0, half * 2.0)])

















func ground_material() -> ShaderMaterial:
	return _deck_mat as ShaderMaterial if _deck_mat is ShaderMaterial else null




























func _planting_keep(rects: Array, segs = null) -> Callable:
	var keep: = rects
	var ring: = _planting_ring()
	var graded: WayField = way
	var dug: TrenchRuns = runs


	var wn: WaterNet = water

	var in_blocks: Array[Rect2] = []
	for blk in blocks:
		if is_instance_valid(blk):
			in_blocks.append((blk.layout.rect as Rect2).grow(1.2))

	for hl in halls:
		if is_instance_valid(hl):
			in_blocks.append((hl.rect as Rect2).grow(1.0))


	var gm: = get_parent()
	if gm != null and gm.get("tunnels") != null and gm.tunnels != null:
		for e in gm.tunnels.entrances:
			if is_instance_valid(e) and e.built and not e.trench:
				var ep: Vector3 = e.global_position
				in_blocks.append(Rect2(ep.x - TunnelEntrance.CLEAR_M * 0.5, ep.z - TunnelEntrance.CLEAR_M * 0.5, 
					TunnelEntrance.CLEAR_M, TunnelEntrance.CLEAR_M))
	return func(p: Vector3) -> bool:
		for r: Rect2 in in_blocks:
			if r.has_point(Vector2(p.x, p.z)):
				return false




		if wn != null:
			var e: = wn.edge_at(Vector2(p.x, p.z))
			if e < WaterNet.HOLE_PAD + 1.5:
				var gy: = wn.ground_y(Vector2(p.x, p.z))
				if e > 0.25 and absf(p.y + 0.02 - gy) < 0.12 and gy < -0.04:
					return graded == null or not graded.covers(Vector2(p.x, p.z))
		for o: Vector2 in ring:
			var q: = Vector2(p.x + o.x, p.z + o.y)

			if dug != null and dug.sdf(q.x, q.y) < 0.6:
				return false
			if graded != null and (graded.covers(q) if segs == null
					else WayField.covers_among(q, segs)):
				return false
			var on: = false
			for r: Rect2 in keep:
				if r.has_point(q):
					on = true
					break
			if not on:
				return false
		return true








var _prof_ok: = -1


func _pb() -> int:
	if _prof_ok < 0:
		var p: = get_parent()
		_prof_ok = 1 if p != null and p.has_method("_prof_begin") else 0
	return get_parent()._prof_begin() if _prof_ok == 1 else 0


func _pe(key: StringName, t0: int) -> void :
	if _prof_ok == 1:
		get_parent()._prof_end(key, t0)


func set_deck(rects: Array, region: = Rect2(), net: TrenchNet = null) -> void :
	var tf: = _pb()



	var tiles: DeckTiles = null
	if DeckTiles.on and net != null:
		tiles = get_node_or_null(^"Deck") as DeckTiles
	for n in ["Deck", "Plinth", "FloorBody"]:
		var old: = get_node_or_null(NodePath(n))

		if old != null and old != tiles and not (floor_keep_on and n == "FloorBody"):
			old.free()
	_pe(&"deck_free", tf)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"deck_free")











	_deck_rects = rects.duplicate()
	var tcu: = _pb()
	if skin != null:
		if region.size != Vector2.ZERO and corridor_cull and _planting_ready():
			_recull_planting_within(region)
		else:
			var on_deck: = _planting_keep(_deck_rects)
			await skin.cull_shrubs(on_deck)



			if growth != null:
				await growth.cull(on_deck)
	_pe(&"deck_cull", tcu)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"deck_cull")

	var deck: Node3D = tiles
	if DeckTiles.on and net != null:
		if tiles == null:
			tiles = DeckTiles.new()
			tiles.name = "Deck"
			add_child(tiles)
		deck = tiles
	else:
		deck = Node3D.new()
		deck.name = "Deck"
		add_child(deck)








	var body: StaticBody3D = null
	if floor_keep_on:
		body = get_node_or_null(^"FloorBody") as StaticBody3D
		if body != null and body.get_instance_id() != _floor_body_id:

			body.free()
			body = null
	if body == null:
		body = StaticBody3D.new()
		body.name = "FloorBody"
		body.collision_layer = 1
		body.collision_mask = 0
		add_child(body)
		_floor_shapes = {}

		_floor_body_id = body.get_instance_id() if floor_keep_on else 0
	var floor_seen: = {}



	var laid: Array = runs.minus_tiles(rects) if runs != null else rects

	var own_tiles: Array = runs._holes if runs != null else []
	if runs != null:






		var tru: = _pb()
		runs.lay_deck(_deck_mat)
		_pe(&"deck_runs", tru)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"deck_runs")
	var tbx: = _pb()
	if tiles != null:


		tiles.lay(net, own_tiles, _deck_mat, ExplosionFX.DECAL_LAYER)
	for r: Rect2 in laid:



		if (r.size.x < 0.01 or r.size.y < 0.01) and not FaceFix.old:
			continue
		var c: = Vector3(r.position.x + r.size.x * 0.5, 0.0, 
			r.position.y + r.size.y * 0.5)
		var s: = Vector3(r.size.x, DECK_T, r.size.y)


		if tiles == null:
			var mi: = MeshInstance3D.new()
			var bm: = BoxMesh.new()
			bm.size = s
			mi.mesh = bm
			mi.position = c - Vector3(0, DECK_T * 0.5, 0)
			mi.material_override = _deck_mat



			mi.layers |= ExplosionFX.DECAL_LAYER
			deck.add_child(mi)

		if floor_keep_on:
			floor_seen[r] = true
			var had: Variant = _floor_shapes.get(r)
			if had != null and is_instance_valid(had):
				floor_shapes_kept += 1
				continue
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = s
		cs.shape = bs
		cs.position = c - Vector3(0, DECK_T * 0.5, 0)
		body.add_child(cs)
		if floor_keep_on:
			_floor_shapes[r] = cs
			floor_shapes_made += 1
	if floor_keep_on:

		for key: Rect2 in _floor_shapes.keys():
			if not floor_seen.has(key):
				var gone: Variant = _floor_shapes[key]
				_floor_shapes.erase(key)
				if gone != null and is_instance_valid(gone):
					(gone as Node).free()
				floor_shapes_gone += 1
	_pe(&"deck_boxes", tbx)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"deck_boxes")

	var tpl: = _pb()
	_make_plinth()
	_pe(&"deck_plinth", tpl)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"deck_plinth")



























func settle_ground(structure_boxes: Array, weight: = 1.0, dirt: = 0.0) -> void :
	if settle == null:
		return
	for b in structure_boxes:
		if typeof(b) != TYPE_DICTIONARY or bool(b.get("dead", false)):
			continue
		var c: Vector3 = b.get("center", Vector3.ZERO)
		var sz: Vector3 = b.get("size", Vector3.ZERO)





		settle.stamp_rect(c, Vector2(sz.x, sz.z) * 0.5, weight, dirt)


func deck_materials() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	if skin != null:



		for m in [skin.mat_ground, skin.mat_sand, _bank_mat, _lip_mat, skin.mat_skirt]:
			if m != null:
				out.append(m)
	elif _deck_mat is ShaderMaterial:
		out.append(_deck_mat as ShaderMaterial)

	if grass_blades != null and is_instance_valid(grass_blades):
		for bm: ShaderMaterial in grass_blades.blade_materials():
			out.append(bm)


	if terraces != null and is_instance_valid(terraces) and terraces.ground_mat != null:
		out.append(terraces.ground_mat)
	return out






func bind_deck_fields(m: ShaderMaterial) -> void :
	if m == null:
		return
	if field != null:
		field.apply_to(m)
	if plan != null and plan.farm != null:
		plan.farm.apply_to(m)
		if plan.farm.scars != null:
			plan.farm.scars.apply_to(m)
		CityStreets.apply_to(m, self)
	if runs != null:
		runs.apply_to(m)
	if tracks != null:
		tracks.apply_to(m)
	if craters != null:
		craters.apply_to(m)
	if settle != null:
		settle.apply_to(m)
	if blood != null:
		blood.apply_to(m, 1.0 if Game.winter else 0.0)


func _make_plinth() -> void :


	if not old_edge:
		return
	var plinth: = Node3D.new()
	plinth.name = "Plinth"
	add_child(plinth)




	var mat: Material = skin.plinth_material() if skin != null\
	else _concrete(COL_FLOOR.darkened(0.3))
	var o: = half + PLINTH_LIP * 0.5
	for axis in 2:
		for s in [-1.0, 1.0]:
			var run: = half * 2.0 + (PLINTH_LIP * 2.0 if axis == 0 else 0.0)




			var pieces: Array[Vector2] = [Vector2( - run * 0.5, run * 0.5)]
			if water != null:
				pieces.clear()
				var from: = - run * 0.5
				var t: = from
				var inside: = false
				while t <= run * 0.5 + 0.01:
					var q: = Vector2(t, s * half) if axis == 0 else Vector2(s * half, t)
					var cut: = water.edge_at(q) < WaterNet.HOLE_PAD
					if cut and not inside:
						if t - from > 0.5:
							pieces.append(Vector2(from, t))
						inside = true
					elif not cut and inside:
						from = t
						inside = false
					t += 1.0
				if not inside and run * 0.5 - from > 0.5:
					pieces.append(Vector2(from, run * 0.5))
			for pc: Vector2 in pieces:
				var len: = pc.y - pc.x
				var mid: = (pc.x + pc.y) * 0.5
				var mi: = MeshInstance3D.new()
				var bm: = BoxMesh.new()
				bm.size = Vector3(len, DECK_T, PLINTH_LIP) if axis == 0\
				else Vector3(PLINTH_LIP, DECK_T, len)
				mi.mesh = bm
				mi.position = Vector3(mid, - DECK_T * 0.5, s * o) if axis == 0\
				else Vector3(s * o, - DECK_T * 0.5, mid)
				mi.material_override = mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				plinth.add_child(mi)


func _floor_material() -> ShaderMaterial:
	var sh: = Shader.new()
	sh.code = "\nshader_type spatial;\nrender_mode diffuse_lambert, specular_disabled;\n\nuniform vec3 base_col : source_color = vec3(0.855, 0.824, 0.733);\nuniform vec3 line_col : source_color = vec3(0.66, 0.63, 0.55);\nuniform float tile = 3.0;\nuniform float line_w = 0.022;\n\n// The same distance field the desert ground reads -- see `road_field.gd`. The\n// prototype style has no textures to blend, so the track is drawn as a tone\n// with the grid suppressed inside it: the grid is the prototype's stand-in for\n// paving, and a road is where the paving stops.\nuniform sampler2D road_sdf : hint_default_white, filter_linear, repeat_disable;\nuniform float road_range = 26.0;\nuniform float map_half = 84.0;\nuniform float road_half_w = 4.3;\nuniform float road_soft = 2.6;\nuniform float road_wobble = 1.7;\nuniform vec3 road_col : source_color = vec3(0.74, 0.69, 0.60);\n\nvarying vec3 world_pos;\n\nvoid vertex() {\n\tworld_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;\n}\n\nfloat rhash(vec2 p) {\n\tvec3 p3 = fract(vec3(p.xyx) * 0.1031);\n\tp3 += dot(p3, p3.yzx + 33.33);\n\treturn fract((p3.x + p3.y) * p3.z);\n}\n\nfloat rnoise(vec2 p) {\n\tvec2 i = floor(p);\n\tvec2 f = p - i;\n\tf = f * f * (3.0 - 2.0 * f);\n\treturn mix(mix(rhash(i), rhash(i + vec2(1.0, 0.0)), f.x),\n\t\t\tmix(rhash(i + vec2(0.0, 1.0)), rhash(i + vec2(1.0, 1.0)), f.x), f.y);\n}\n\nfloat grid_line(vec2 p, float w) {\n\tvec2 g = abs(fract(p / tile - 0.5) - 0.5) * tile;\n\tvec2 fw = fwidth(p) + 0.0001;\n\tvec2 l = smoothstep(vec2(w) + fw, vec2(w), g);\n\treturn max(l.x, l.y);\n}\n\nvoid fragment() {\n\tvec2 p = world_pos.xz;\n\tfloat major = grid_line(p, line_w * 2.2);\n\tfloat minor = grid_line(p * 3.0, line_w * 2.0) * 0.35;\n\t// gentle large-scale mottling so the deck is not a dead flat colour\n\tfloat n = sin(p.x * 0.21) * sin(p.y * 0.17) * 0.5 + sin(p.x * 0.06 + p.y * 0.08) * 0.5;\n\tvec3 c = base_col * (1.0 + n * 0.028);\n\tc = mix(c, line_col, clamp(major + minor, 0.0, 1.0) * 0.85);\n\n\tfloat road_d = texture(road_sdf, world_pos.xz / (map_half * 2.0) + 0.5).r\n\t\t\t* road_range;\n\troad_d += (rnoise(world_pos.xz * 0.55) - 0.5) * 2.0 * road_wobble;\n\tfloat road = smoothstep(road_half_w + road_soft, road_half_w - road_soft * 0.35,\n\t\t\troad_d);\n\tfloat rut = exp(-pow((road_d - 1.15) / 0.4, 2.0));\n\tc = mix(c, road_col * (1.0 - rut * 0.14), road);\n\n\t// only tint the top face; sides stay plain\n\tc = mix(base_col * 0.82, c, step(0.5, NORMAL.y));\n\tALBEDO = c;\n\tROUGHNESS = 0.95;\n}\n"






































































	var mat: = ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("base_col", COL_FLOOR)
	mat.set_shader_parameter("line_col", COL_FLOOR.darkened(0.24))
	return mat
















func _add_box(base_center: Vector3, size: Vector3, mat: Material, 
		opts: Dictionary = {}) -> int:

	if absf(base_center.x) + size.x * 0.5 > half + 0.6\
	or absf(base_center.z) + size.z * 0.5 > half + 0.6:
		return -1

	var walk: bool = opts.get("walk", true)
	var slots: bool = opts.get("slots", true)










	var dress: bool = opts.get("dress", true)
	var centre: = base_center + Vector3(0, size.y * 0.5, 0)














	if opts.get("phantom", false):
		var pid: = boxes.size()
		boxes.append({
			"id": pid, 
			"center": base_center, 
			"size": size, 
			"high": false, 






			"walk": opts.get("walk", true), 
			"slots": false, 
			"dress": false, 
			"dead": false, 




			"fixed": true, 
			"frail": false, 
			"rammable": false, 







			"phantom": true, 
			"window": Vector3.ZERO, 
			"dry": Vector3.ZERO, 
			"hp": 1.0, 
			"body": null, 
			"mesh": null, 
			"skins": [], 
		})
		return pid









	var mi: MeshInstance3D = null

	var edge: bool = opts.get("edge", false)




	var plain: bool = skin != null and dress and not edge and opts.get("plain", false) and mat != null
	if (skin == null and dress and not edge) or plain:
		mi = box_mesh_instance(size, centre)
		mi.material_override = mat
		add_child(mi)






	var body: StaticBody3D = null
	if opts.get("body", true):
		body = StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = centre
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		body.add_child(cs)
		add_child(body)















	var id: = boxes.size()
	boxes.append({
		"id": id, 
		"center": base_center, 
		"size": size, 
		"high": size.y > HIGH_AT and opts.get("sight", true), 
		"walk": walk, 
		"slots": slots, 
		"dress": dress, 

		"lift": opts.get("lift", false), 
		"dead": false, 







		"fixed": opts.get("fixed", false)
			or (_fixed_scope and not opts.get("frail", false)), 




		"frail": opts.get("frail", false), 



		"rammable": opts.get("rammable", false), 











		"window": opts.get("window", Vector3.ZERO), 














		"dry": opts.get("dry", Vector3.ZERO), 

		"mud": opts.get("mud", false), 
		"hp": 1.0, 
		"body": body, 
		"mesh": mi, 





		"skins": [], 
	})


	if edge:
		boxes[id]["edge"] = true

	if plain:
		boxes[id]["plain"] = true
		plain_boxes += 1


	if not dress and mat != null:
		boxes[id]["stuff"] = mat
	if opts.has("as_thick"):
		boxes[id]["as_thick"] = float(opts["as_thick"])


	if grass_skirt != null:
		grass_skirt.add_box(boxes[id])
	return id



































const BOX_CELL: = 14.0



var _box_cells: = {}






var _box_index_n: = 0






































static func box_aabb(b: Dictionary) -> AABB:
	var c: Vector3 = b["center"]
	var s: Vector3 = b["size"]
	return AABB(Vector3(c.x - s.x * 0.5, c.y, c.z - s.z * 0.5), s)




















func index_now() -> void :
	if boxes.size() != _box_index_n:
		_near_boxes(Vector3.ZERO, 0.0, 0)


func solids_near(at: Vector3, radius: float, min_h: = 0.25) -> Array:
	var out: Array = []
	for i in _near_boxes(at, radius, boxes.size()):
		var b: Dictionary = boxes[i]
		if b.get("dead", false):
			continue
		var sz: Vector3 = b["size"]
		if sz.y < min_h or sz.x < 0.05 or sz.z < 0.05:
			continue













		var base: Vector3 = b["center"]
		var c: = Vector3(base.x, base.y + sz.y * 0.5, base.z)


		if Vector3(c.x - at.x, 0.0, c.z - at.z).length()\
		- maxf(sz.x, sz.z) * 0.5 > radius:
			continue
		if at.y > c.y + sz.y * 0.5 + radius or at.y < c.y - sz.y * 0.5 - radius:
			continue
		out.append(box_aabb(b))
	return out


func _near_boxes(at: Vector3, radius: float, n: int) -> PackedInt32Array:
	if boxes.size() < _box_index_n:
		_box_cells.clear()
		_box_index_n = 0
	if boxes.size() > _box_index_n:
		_index_boxes(_box_index_n, boxes.size())
	var out: = PackedInt32Array()
	var c0: = int(floor((at.x - radius) / BOX_CELL))
	var c1: = int(floor((at.x + radius) / BOX_CELL))
	var d0: = int(floor((at.z - radius) / BOX_CELL))
	var d1: = int(floor((at.z + radius) / BOX_CELL))
	for cx in range(c0, c1 + 1):
		for cz in range(d0, d1 + 1):
			for i in _box_cells.get(Vector2i(cx, cz), PackedInt32Array()) as PackedInt32Array:
				if i < n:
					out.append(i)
	return out





func box_indices_in(r: Rect2) -> PackedInt32Array:
	if boxes.size() < _box_index_n:
		_box_cells.clear()
		_box_index_n = 0
	if boxes.size() > _box_index_n:
		_index_boxes(_box_index_n, boxes.size())
	var out: = PackedInt32Array()
	var c0: = int(floor(r.position.x / BOX_CELL))
	var c1: = int(floor(r.end.x / BOX_CELL))
	var d0: = int(floor(r.position.y / BOX_CELL))
	var d1: = int(floor(r.end.y / BOX_CELL))
	for cx in range(c0, c1 + 1):
		for cz in range(d0, d1 + 1):
			var bucket = _box_cells.get(Vector2i(cx, cz))
			if bucket != null:
				out.append_array(bucket)
	return out








func _index_boxes(from: int, to: int) -> void :
	for i in range(from, to):
		var b: Dictionary = boxes[i]
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		var c0: = int(floor((c.x - s.x * 0.5) / BOX_CELL))
		var c1: = int(floor((c.x + s.x * 0.5) / BOX_CELL))
		var d0: = int(floor((c.z - s.z * 0.5) / BOX_CELL))
		var d1: = int(floor((c.z + s.z * 0.5) / BOX_CELL))
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				var k: = Vector2i(cx, cz)
				var bucket: PackedInt32Array = _box_cells.get(k, PackedInt32Array())
				bucket.append(i)
				_box_cells[k] = bucket
	_box_index_n = to


func damage_sphere(at: Vector3, radius: float, power: = 1.0, 
		ramming: = false, min_breach_width: = 0.0) -> Dictionary:
	var dirty: = PackedInt32Array()
	var splits: Array[Vector2i] = []
	var opened: Array[Rect2] = []


	var carve: Array[Rect2] = []

	var plain_cuts: Array = []

	var furniture_cuts: Array = []
	var breach_r: = 0.0



	var n: = boxes.size()














	for i in _near_boxes(at, radius, n):
		var b: Dictionary = boxes[i]
		if b.dead or b.fixed:
			continue
		var s: Vector3 = b.size
		var c: Vector3 = b.center




		if not b.get("dress", true):


			var ram_it: bool = ramming and b.get("rammable", false)
			var break_it: bool = not ramming and b.get("breaks", false)
			if not ram_it and not break_it:
				continue
			var dx: = maxf(absf(at.x - c.x) - s.x * 0.5, 0.0)
			var dz: = maxf(absf(at.z - c.z) - s.z * 0.5, 0.0)
			var dy: = maxf(maxf(c.y - at.y, at.y - (c.y + s.y)), 0.0)
			var reach: = radius if ram_it else radius * FURNITURE_REACH
			if dx * dx + dy * dy + dz * dz > reach * reach:
				continue
			dirty.append(b.id)
			opened.append(Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, 
				s.x, s.z))
			if ram_it:
				breach_r = maxf(breach_r, radius)
			if b.get("breaks", false):
				furniture_cuts.append({"at": c + Vector3(0.0, s.y * 0.5, 0.0), "s": s})
			_kill_box(b)
			continue












		if b.size.y > MAX_CARVE_H and not b.get("frail", false):
			continue

		var long_x: bool = s.x >= s.z
		var run: float = s.x if long_x else s.z
		var thick: float = s.z if long_x else s.x
		var run_c: float = c.x if long_x else c.z
		var run_p: float = at.x if long_x else at.z





		var d_perp: = maxf(absf((at.z if long_x else at.x)
			- (c.z if long_x else c.x)) - thick * 0.5, 0.0)
		var d_y: = maxf(maxf(c.y - at.y, at.y - (c.y + s.y)), 0.0)
		var rem: = radius * radius - d_perp * d_perp - d_y * d_y
		if rem <= 0.0:
			continue
		var ext: = sqrt(rem)


		var lo: = run_c - run * 0.5
		var hi: = run_c + run * 0.5
		var hit0: = maxf(run_p - ext, lo)
		var hit1: = minf(run_p + ext, hi)
		if hit1 <= hit0:
			continue



		var cover: = (hit1 - hit0) / maxf(run, 0.01)
		b.hp = maxf(b.hp - power * cover * WEAR_RATE, 0.0)










		var resist: float = float(b.get("as_thick", thick)) * BOX_TOUGHNESS * maxf(b.hp, WEAR_FLOOR)\
		* float(b.get("armour", 1.0))
		var pen: = power * BLAST_PEN
		if pen <= resist:
			continue










		var bite: = maxf(clampf(1.0 - resist / pen, 0.0, 1.0), MIN_BITE)
		var cut_half: = ext * bite




		if ramming and min_breach_width > 0.0:
			cut_half = maxf(cut_half, minf(min_breach_width * 0.5, ext))
		var cut0: = maxf(run_p - cut_half, lo)
		var cut1: = minf(run_p + cut_half, hi)
		if cut1 - cut0 < 0.25:
			continue

		breach_r = maxf(breach_r, ext * bite)
		opened.append(_run_rect(long_x, cut0, cut1, c, thick))
		carve.append(opened[opened.size() - 1])


		var is_plain: bool = b.get("plain", false)
		if is_plain:
			var cut_mid: = (cut0 + cut1) * 0.5

			plain_cuts.append({
				"at": Vector3(cut_mid, c.y + s.y * 0.5, c.z) if long_x else Vector3(c.x, c.y + s.y * 0.5, cut_mid), 
				"n": Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0), "w": cut1 - cut0, "h": s.y, 
				"wood": HOUSE_INSIDE.wooden(b)})

		var left: = cut0 - lo
		var right: = hi - cut1
		var keep_l: = left >= MIN_STUB
		var keep_r: = right >= MIN_STUB





		if keep_l and keep_r and b.get("carved", false):
			if left >= right:
				keep_r = false
			else:
				keep_l = false
		if not keep_l:
			opened.append(_run_rect(long_x, lo, cut0, c, thick))
			carve.append(opened[opened.size() - 1])
		if not keep_r:
			opened.append(_run_rect(long_x, cut1, hi, c, thick))
			carve.append(opened[opened.size() - 1])

		dirty.append(b.id)
		if not keep_l and not keep_r:
			_kill_box(b)
			continue
		if keep_l and keep_r:





			var was_hi: bool = b.get("cut_hi", false)
			_resize_box(b, long_x, lo, cut0)
			var nb: = _clone_box(b, long_x, cut1, hi)
			dirty.append(nb.id)
			splits.append(Vector2i(b.id, nb.id))
			if is_plain:

				b["cut_hi"] = true
				nb["cut_lo"] = true
				if was_hi:
					nb["cut_hi"] = true
				_plain_edges(b)
				_plain_edges(nb)
		elif keep_l:
			_resize_box(b, long_x, lo, cut0)
			if is_plain:
				b["cut_hi"] = true
				_plain_edges(b)
		else:
			_resize_box(b, long_x, cut1, hi)
			if is_plain:
				b["cut_lo"] = true
				_plain_edges(b)

	return {"breach_r": breach_r, "dirty": dirty, "opened": opened, 
		"splits": splits, "carve": carve, "plain": plain_cuts, "furniture": furniture_cuts}





func _plain_edges(b: Dictionary) -> void :
	var keep: Array = []
	for sk in b.get("skins", []):
		if sk.get("ragged", false):
			var m = sk.mesh
			if is_instance_valid(m):
				m.queue_free()
		else:
			keep.append(sk)
	b.skins = keep
	if b.dead:
		return
	for end: int in [-1, 1]:
		if not b.get("cut_lo" if end < 0 else "cut_hi", false):
			continue
		var mi: MeshInstance3D = HOUSE_INSIDE.ragged_end(self, b, end)
		(b.skins as Array).append({"mesh": mi, "off": mi.position - (b.center as Vector3), "ragged": true})



const HOUSE_INSIDE: = preload("res://scripts/world/house_inside.gd")




































func collapse_building(b, frame: BuildingFrame, rng: RandomNumberGenerator, 
		rubble_mat: Material = null, 
		region: = Rect2(-1000000000.0, -1000000000.0, 2000000000.0, 2000000000.0)) -> Dictionary:
	var dirty: = PackedInt32Array()
	var opened: Array[Rect2] = []
	if frame == null:
		return {"dirty": dirty, "opened": opened}

	for id in frame.owned:
		if id < 0 or id >= boxes.size():
			continue
		var bx: Dictionary = boxes[id]
		if bx.dead:
			continue
		var sz: Vector3 = bx.size
		var ce: Vector3 = bx.center
		var foot: = Rect2(ce.x - sz.x * 0.5, ce.z - sz.z * 0.5, sz.x, sz.z)
		var cut: = foot.intersection(region)
		if cut.size.x <= 0.01 or cut.size.y <= 0.01:
			continue
		var long_x: bool = sz.x >= sz.z
		var run: float = sz.x if long_x else sz.z
		var gone: float = cut.size.x if long_x else cut.size.y
		if gone < run - MIN_STUB:



			var lo: float = (foot.position.x if long_x else foot.position.y)
			var hi: float = lo + run
			var clo: float = (cut.position.x if long_x else cut.position.y)
			var chi: float = clo + gone
			opened.append(_run_rect(long_x, clo, chi, ce, 
				sz.z if long_x else sz.x))
			dirty.append(id)
			if clo - lo >= hi - chi:
				_resize_box(bx, long_x, lo, clo)
			else:
				_resize_box(bx, long_x, chi, hi)
			continue
		opened.append(foot)
		dirty.append(id)
		_kill_box(bx)















	var keep: Array = []
	var gone_slots: Array = []
	for cp in b.upper_slots:
		if region.has_point(Vector2(cp.position.x, cp.position.z)):
			gone_slots.append(cp)
	for cp in upper_slots:
		if not (cp in gone_slots):
			keep.append(cp)
	upper_slots = keep
	for cp in gone_slots:
		b.upper_slots.erase(cp)



	var rubble: = _rubble_pile(b, frame, rng, rubble_mat, region)
	dirty.append_array(rubble)
	return {"dirty": dirty, "opened": opened, "rubble": rubble}















func _rubble_pile(b, frame: BuildingFrame, rng: RandomNumberGenerator, 
		mat: Material, region: Rect2) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var m: Material = mat if mat != null else stone_material()




	var heap: bool = HOUSE_RUBBLE.on()
	var piles: Array = []
	for w in frame.wings:
		var r: Rect2 = (w as Rect2).intersection(region).grow(-0.9)
		if r.size.x < 1.5 or r.size.y < 1.5:
			continue
		var n: = clampi(int(r.get_area() / 40.0), 1, 7)
		for i in n:



			var sz: = Vector3(rng.randf_range(1.8, 3.6), rng.randf_range(0.75, 1.25), 
				rng.randf_range(1.8, 3.6))
			var at: = Vector3(
				rng.randf_range(r.position.x + sz.x * 0.5, 
					r.position.x + r.size.x - sz.x * 0.5), 
				0.0, 
				rng.randf_range(r.position.y + sz.z * 0.5, 
					r.position.y + r.size.y - sz.z * 0.5))
			var id: = _add_box(at, sz, m, 
				{"dress": false, "rammable": true})
			if id < 0:
				continue
			out.append(id)




			var tilt: = Basis(Vector3.UP, rng.randf_range(-0.5, 0.5))\
			* Basis(Vector3.RIGHT, rng.randf_range(-0.13, 0.13))
			if heap:
				piles.append([at, sz])
				continue
			var mi: = add_decor(at + Vector3(0, sz.y * 0.5 - 0.12, 0), sz, m, tilt)
			frame.debris.append(mi)


	out.append_array(VHOUSE_RUIN.ruin(self, b, frame, region))
	if heap:
		var hm: = HOUSE_RUBBLE.build(self, b, frame.wings, region, piles, style)
		if hm != null:
			frame.debris.append(hm)
	return out



const HOUSE_RUBBLE: = preload("res://scripts/world/house_rubble.gd")
const VHOUSE_RUIN: = preload("res://scripts/world/village_house.gd")



func _run_rect(long_x: bool, a: float, bb: float, c: Vector3, thick: float) -> Rect2:
	if long_x:
		return Rect2(a, c.z - thick * 0.5, bb - a, thick)
	return Rect2(c.x - thick * 0.5, a, thick, bb - a)




func _resize_box(b: Dictionary, long_x: bool, a: float, bb: float) -> void :
	var s: Vector3 = b.size
	var c: Vector3 = b.center
	var mid: = (a + bb) * 0.5
	var len: = bb - a
	b.size = Vector3(len, s.y, s.z) if long_x else Vector3(s.x, s.y, len)
	b.center = Vector3(mid, c.y, c.z) if long_x else Vector3(c.x, c.y, mid)


	_reshape(b)



func _clone_box(src: Dictionary, long_x: bool, a: float, bb: float) -> Dictionary:
	var mid: = (a + bb) * 0.5
	var len: = bb - a
	var s: Vector3 = src.size
	var c: Vector3 = src.center
	var size: = Vector3(len, s.y, s.z) if long_x else Vector3(s.x, s.y, len)
	var base: = Vector3(mid, c.y, c.z) if long_x else Vector3(c.x, c.y, mid)
	var centre: = base + Vector3(0, size.y * 0.5, 0)

	var body: = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = centre
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.add_child(cs)
	add_child(body)

	var mi: MeshInstance3D = null
	if src.mesh != null:
		mi = box_mesh_instance(size, centre)
		mi.material_override = (src.mesh as MeshInstance3D).material_override
		add_child(mi)





	var skins: Array = []
	for sk in src.get("skins", []):
		var raw = sk.mesh
		if not is_instance_valid(raw):
			continue
		var sm: = raw as MeshInstance3D


		if not is_box_mesh(sm):
			continue
		var copy: = box_mesh_instance(box_mesh_size(sm), base + (sk.off as Vector3))
		copy.material_override = sm.material_override
		copy.cast_shadow = sm.cast_shadow
		add_child(copy)


		if sm.has_meta(&"skin_list"):
			var lst = sm.get_meta(&"skin_list")
			copy.visible = sm.visible
			copy.set_meta(&"skin_list", lst)

			if sm.has_meta(&"room_face"):
				copy.set_meta(&"room_face", sm.get_meta(&"room_face"))
			(lst as Array).append(copy)
		var far: = {"mesh": copy, "off": sk.off}
		if sk.has("past"):
			far["past"] = sk["past"]
			far["ends"] = sk["ends"]
		skins.append(far)

	var nb: = {
		"id": boxes.size(), 
		"center": base, 
		"size": size, 
		"high": size.y > HIGH_AT, 
		"walk": src.walk, 
		"slots": src.slots, 
		"dress": src.dress, 
		"dead": false, 


		"fixed": old_far_piece, 
		"carved": not old_far_piece, 
		"frail": src.get("frail", false), 
		"rammable": src.get("rammable", false), 
		"window": src.get("window", Vector3.ZERO), 
		"dry": src.get("dry", Vector3.ZERO), 
		"mud": src.get("mud", false), 
		"hp": src.hp, 
		"body": body, 
		"mesh": mi, 
		"skins": skins, 
	}
	if src.get("plain", false):
		nb["plain"] = true
	if src.has("as_thick"):
		nb["as_thick"] = src["as_thick"]
	boxes.append(nb)
	_reshape_skins(nb)
	return nb



func _reshape(b: Dictionary) -> void :
	shape_changes += 1
	var size: Vector3 = b.size
	var centre: Vector3 = b.center + Vector3(0, size.y * 0.5, 0)
	b.high = size.y > HIGH_AT and b.high
	var body: StaticBody3D = b.body
	if body != null and is_instance_valid(body):
		body.position = centre
		var cs: = body.get_child(0) as CollisionShape3D
		if cs != null:
			(cs.shape as BoxShape3D).size = size
	var mi: MeshInstance3D = b.mesh
	if mi != null and is_instance_valid(mi):
		mi.position = centre
		set_box_mesh_size(mi, size)
	_reshape_skins(b)




func _reshape_skins(b: Dictionary) -> void :
	var skins: Array = b.get("skins", [])
	if skins.is_empty():
		return
	var size: Vector3 = b.size
	var long_x: bool = size.x >= size.z
	for sk in skins:




		var m = sk.mesh
		if not is_instance_valid(m):
			continue
		var smi: = m as MeshInstance3D
		if not is_box_mesh(smi):
			continue
		var s: = box_mesh_size(smi)
		var run: float = size.x if long_x else size.z
		var at: Vector3 = b.center + (sk.off as Vector3)

		if sk.has("past"):
			var past: Vector2 = sk["past"]
			var ends: Vector2 = sk["ends"]
			var mid: float = b.center.x if long_x else b.center.z
			if absf(mid - run * 0.5 - ends.x) > 0.02:
				past.x = 0.0
			if absf(mid + run * 0.5 - ends.y) > 0.02:
				past.y = 0.0
			run += past.x + past.y
			at += (Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)) * ((past.y - past.x) * 0.5)
		set_box_mesh_size(smi, Vector3(run, s.y, s.z) if long_x else Vector3(s.x, s.y, run))
		m.position = at




func _kill_box(b: Dictionary) -> void :
	b.dead = true
	shape_changes += 1


	if b.has("car") and props != null and is_instance_valid(props) and props.cars != null:
		props.cars.hull_gone(int(b.car))

	if grass_skirt != null:
		grass_skirt.box_dead(b)
	b.high = false
	b.slots = false
	b.walk = true
	b.size = Vector3.ZERO















	var body = b.get("body")
	if body != null and is_instance_valid(body):
		(body as Node).queue_free()
	b.body = null








	var shape = b.get("shape")
	if shape != null and is_instance_valid(shape):
		(shape as Node).queue_free()
	b.erase("shape")
	var mi = b.get("mesh")
	if mi != null and is_instance_valid(mi):
		(mi as Node).queue_free()
	b.mesh = null
	for sk in b.get("skins", []):
		var m = sk.mesh
		if m != null and is_instance_valid(m):
			(m as Node).queue_free()
	b.skins = []



















func _on_a_bridge(p: Vector2) -> bool:
	for b in bridges:
		if is_instance_valid(b) and b.on_bridge(Vector3(p.x, 0.0, p.y)):
			return true
	return false


























func blocked_by_fixed(a: Vector3, b: Vector3, half_w: float, 
		allow_buildings: = false) -> bool:


















	if water != null:
		var span: = Vector2(b.x - a.x, b.z - a.z)
		var len: = span.length()
		if len > 0.01:
			var steps: = maxi(2, int(ceil(len / maxf(half_w, 1.0))))
			for i in steps + 1:
				var p: = Vector2(a.x, a.z).lerp(Vector2(b.x, b.z), 
					float(i) / float(steps))


				if water.edge_at(p) < WaterNet.HULL_KEEP and not _on_a_bridge(p):
					return true
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(half_w, half_w)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(half_w, half_w)
	if _old_doze():
		return _blocked_by_fixed_old(a, b, half_w, allow_buildings, lo, hi)







	var pa: = Vector2(a.x, a.z)
	var pb: = Vector2(b.x, b.z)
	for i in _doze_candidates(a, b, half_w * 2.0):
		var box: Dictionary = boxes[i]
		if box.dead or not box.get("fixed", false):
			continue




		if box.get("fence", false) or box.get("stone", false):
			continue
		var c: Vector3 = box.center
		var sz: Vector3 = box.size


		if c.y + sz.y * 0.5 < 0.45:
			continue
		var bl: = Vector2(c.x - sz.x * 0.5 - half_w, c.z - sz.z * 0.5 - half_w)
		var bh: = Vector2(c.x + sz.x * 0.5 + half_w, c.z + sz.z * 0.5 + half_w)

		if bh.x < lo.x or bl.x > hi.x or bh.y < lo.y or bl.y > hi.y:
			continue
		if not _seg_hits_rect(pa, pb, bl, bh):
			continue




		if allow_buildings and not box.get("fob", false)\
		and building_at(c, BuildingGen.WALL_T) != null:
			continue
		return true
	return false




func _blocked_by_fixed_old(a: Vector3, b: Vector3, half_w: float, allow_buildings: bool, 
		lo: Vector2, hi: Vector2) -> bool:
	for box: Dictionary in boxes:
		if box.dead or not box.get("fixed", false):
			continue
		if box.get("fence", false) or box.get("stone", false):
			continue
		var c: Vector3 = box.center
		var sz: Vector3 = box.size
		if allow_buildings and not box.get("fob", false)\
		and building_at(c, BuildingGen.WALL_T) != null:
			continue
		if c.y + sz.y * 0.5 < 0.45:
			continue
		var bl: = Vector2(c.x - sz.x * 0.5 - half_w, c.z - sz.z * 0.5 - half_w)
		var bh: = Vector2(c.x + sz.x * 0.5 + half_w, c.z + sz.z * 0.5 + half_w)
		if bh.x < lo.x or bl.x > hi.x or bh.y < lo.y or bl.y > hi.y:
			continue
		if _seg_hits_rect(Vector2(a.x, a.z), Vector2(b.x, b.z), bl, bh):
			return true
	return false







func _doze_candidates(a: Vector3, b: Vector3, reach: float) -> PackedInt32Array:
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(reach, reach)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(reach, reach)
	var ids: = box_indices_in(Rect2(lo, hi - lo))
	ids.sort()
	var out: = PackedInt32Array()
	var last: = -1
	for i in ids:
		if i != last:
			out.append(i)
			last = i
	return out




static var _old_doze_flag: = -1


static func _old_doze() -> bool:
	if _old_doze_flag < 0:
		_old_doze_flag = 1 if UserArgs.args.has("--olddozeveto") else 0
	return _old_doze_flag == 1








func boxes_crossed(a: Vector3, b: Vector3, half_w: float, cap: int) -> int:
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(half_w, half_w)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(half_w, half_w)
	var n: = 0
	var pa: = Vector2(a.x, a.z)
	var pb: = Vector2(b.x, b.z)
	var old: = _old_doze()
	var ids: = PackedInt32Array() if old else _doze_candidates(a, b, half_w * 2.0)
	var count: = boxes.size() if old else ids.size()
	for k in count:
		var box: Dictionary = boxes[k] if old else boxes[ids[k]]
		if box.dead:
			continue
		var c: Vector3 = box.center
		var sz: Vector3 = box.size
		if sz.y < 0.45:
			continue
		var bl: = Vector2(c.x - sz.x * 0.5 - half_w, c.z - sz.z * 0.5 - half_w)
		var bh: = Vector2(c.x + sz.x * 0.5 + half_w, c.z + sz.z * 0.5 + half_w)
		if bh.x < lo.x or bl.x > hi.x or bh.y < lo.y or bl.y > hi.y:
			continue
		if _seg_hits_rect(pa, pb, bl, bh):
			n += 1
			if n >= cap:
				return n
	return n








func line_crosses_building(a: Vector3, b: Vector3, half_w: float) -> bool:
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(half_w, half_w)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(half_w, half_w)
	for bld in buildings:
		if bld.fallen:
			continue
		var r: Rect2 = bld.rect.grow(half_w)
		if r.end.x < lo.x or r.position.x > hi.x or r.end.y < lo.y or r.position.y > hi.y:
			continue
		if _seg_hits_rect(Vector2(a.x, a.z), Vector2(b.x, b.z), r.position, r.end):
			return true
	return false











const VAULT_TOP_MAX: = 1.3



















const VAULT_TOP_MIN: = 0.62




const VAULT_BASE_MAX: = 0.3









const VAULT_HEADROOM: = 2.1
static var window_vault_on: = not UserArgs.args.has("--oldwindowvault")





































func vault_crossing(from: Vector3, to: Vector3, half_w: float, 
		max_depth: float, standoff: float) -> Dictionary:
	var seg: = Vector2(to.x - from.x, to.z - from.z)
	var run: = seg.length()
	if run < 0.6:
		return {}
	var a: = Vector2(from.x, from.z)
	var b: = Vector2(to.x, to.z)
	var hit: = -1
	var top: = 0.0
	var span: = Vector2.ZERO
	var mid: = (from + to) * 0.5
	for i in _near_boxes(mid, run * 0.5 + 2.0, boxes.size()):



		if i == hit:
			continue
		var box: Dictionary = boxes[i]
		if box.dead or box.get("phantom", false):
			continue
		var c: Vector3 = box.center
		var s: Vector3 = box.size
		if s.x < 0.02 or s.z < 0.02 or s.y < 0.02:
			continue
		var lo: = Vector2(c.x - s.x * 0.5 - half_w, c.z - s.z * 0.5 - half_w)
		var hi: = Vector2(c.x + s.x * 0.5 + half_w, c.z + s.z * 0.5 + half_w)
		if not _seg_hits_rect(a, b, lo, hi):
			continue
		var box_top: float = c.y + s.y

		if box_top < VAULT_TOP_MIN:
			continue

		if window_vault_on and not bool(box.get("walk", true)) and c.y >= VAULT_HEADROOM:
			continue


		if box_top > VAULT_TOP_MAX or c.y > VAULT_BASE_MAX or hit >= 0:
			return {}


		var t: = _seg_rect_span(a, b, 
			Vector2(c.x - s.x * 0.5, c.z - s.z * 0.5), 
			Vector2(c.x + s.x * 0.5, c.z + s.z * 0.5))
		if t.x > t.y:


			continue
		hit = i
		top = box_top
		span = t



	var trunk: Dictionary = growth.log_crossing(from, to, half_w) if growth != null else {}
	if not trunk.is_empty():
		if trunk.has("two") or hit >= 0:
			return {}
		top = float(trunk.top)
		span = trunk.span
	elif hit < 0:
		return {}



	if span.x <= 0.02:
		return {}
	var depth: = run * (span.y - span.x)
	if depth > max_depth:
		return {}
	var step: = to - from
	step.y = 0.0
	var dir: = (step / run) if run > 0.0001 else Vector3.FORWARD
	var entry: = from + step * span.x
	var exit_at: = from + step * span.y
	return {
		"box": hit, 
		"log": trunk.get("log", {}), 
		"top": top, 
		"depth": depth, 
		"dir": dir, 
		"entry": entry, 
		"exit": exit_at, 
		"takeoff": entry - dir * standoff, 
		"landing": exit_at + dir * standoff, 
	}




static func _seg_rect_span(p: Vector2, q: Vector2, lo: Vector2, 
		hi: Vector2) -> Vector2:
	var d: = q - p
	var t0: = 0.0
	var t1: = 1.0
	for ax in 2:
		if absf(d[ax]) < 1e-05:
			if p[ax] < lo[ax] or p[ax] > hi[ax]:
				return Vector2(1.0, 0.0)
			continue
		var ta: float = (lo[ax] - p[ax]) / d[ax]
		var tb: float = (hi[ax] - p[ax]) / d[ax]
		if ta > tb:
			var sw: = ta
			ta = tb
			tb = sw
		t0 = maxf(t0, ta)
		t1 = minf(t1, tb)
		if t0 > t1:
			return Vector2(1.0, 0.0)
	return Vector2(t0, t1)



static func _seg_hits_rect(p: Vector2, q: Vector2, lo: Vector2, 
		hi: Vector2) -> bool:
	var d: = q - p
	var t0: = 0.0
	var t1: = 1.0
	for ax in 2:
		if absf(d[ax]) < 1e-05:
			if p[ax] < lo[ax] or p[ax] > hi[ax]:
				return false
			continue
		var ta: float = (lo[ax] - p[ax]) / d[ax]
		var tb: float = (hi[ax] - p[ax]) / d[ax]
		if ta > tb:
			var sw: = ta
			ta = tb
			tb = sw
		t0 = maxf(t0, ta)
		t1 = minf(t1, tb)
		if t0 > t1:
			return false
	return true


func remove_box(id: int) -> Rect2:
	if id < 0 or id >= boxes.size():
		return Rect2()
	var b: Dictionary = boxes[id]
	if b.dead:
		return Rect2()
	var c: Vector3 = b.center
	var sz: Vector3 = b.size
	_kill_box(b)
	return Rect2(c.x - sz.x * 0.5, c.z - sz.z * 0.5, sz.x, sz.z)













static var shared_box_mesh: bool = not UserArgs.args.has("--oldboxmesh")
static var _unit_box: BoxMesh = null


















static var piece_sort_layer: bool = not UserArgs.args.has("--oldsortlayer")


const PIECE_SORT_OFFSET: = 8000.0



static func unit_box() -> BoxMesh:
	if _unit_box == null:
		_unit_box = BoxMesh.new()
		_unit_box.size = Vector3.ONE
	return _unit_box





static func box_mesh_instance(size: Vector3, centre: Vector3, 
		basis: = Basis.IDENTITY) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	if shared_box_mesh:
		mi.mesh = unit_box()
		mi.transform = Transform3D(basis.scaled_local(size.max(Vector3(0.001, 0.001, 0.001))), centre)
		if piece_sort_layer:
			mi.sorting_offset = PIECE_SORT_OFFSET
	else:
		var bm: = BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.transform = Transform3D(basis, centre)
	return mi




static func is_box_mesh(mi: MeshInstance3D) -> bool:
	return mi != null and mi.mesh != null and (mi.mesh == _unit_box or mi.mesh is BoxMesh)



static func box_mesh_size(mi: MeshInstance3D) -> Vector3:
	if _unit_box != null and mi.mesh == _unit_box:
		return mi.transform.basis.get_scale()
	var bm: = mi.mesh as BoxMesh
	return bm.size if bm != null else mi.transform.basis.get_scale()



static func set_box_mesh_size(mi: MeshInstance3D, size: Vector3) -> void :
	if _unit_box != null and mi.mesh == _unit_box:
		var b: = mi.transform.basis.orthonormalized()
		mi.transform = Transform3D(b.scaled_local(size.max(Vector3(0.001, 0.001, 0.001))), 
			mi.transform.origin)
		return
	var bm: = mi.mesh as BoxMesh
	if bm != null:
		bm.size = size






func add_box(base_center: Vector3, size: Vector3, mat: Material, 
		opts: Dictionary = {}) -> int:
	return _add_box(base_center, size, mat, opts)
























func add_prop(centre: Vector3, size: Vector3, mat: Material, 
		basis: = Basis.IDENTITY) -> MeshInstance3D:


	var mi: = box_mesh_instance(size, centre, basis)
	mi.material_override = mat
	add_child(mi)

	var body: = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.transform = Transform3D(basis, centre)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.add_child(cs)
	add_child(body)








	mi.set_meta("prop_body", body)
	return mi

























func attach_skin(id: int, mi: MeshInstance3D, off: Vector3, past: = Vector2.ZERO) -> void :
	if id < 0 or id >= boxes.size() or mi == null:
		return
	var sk: = {"mesh": mi, "off": off}
	if past != Vector2.ZERO:
		var c: Vector3 = boxes[id].center
		var z: Vector3 = boxes[id].size
		var at: float = c.x if z.x >= z.z else c.z
		var half: float = (z.x if z.x >= z.z else z.z) * 0.5
		sk["past"] = past
		sk["ends"] = Vector2(at - half, at + half)
	(boxes[id].skins as Array).append(sk)



	mi.set_meta("skin_of", id)






func add_collider(centre: Vector3, size: Vector3, basis: = Basis.IDENTITY) -> StaticBody3D:
	var body: = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.transform = Transform3D(basis, centre)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.add_child(cs)
	add_child(body)
	return body















static var roof_bodies_built: = 0

const FURNITURE_REACH: = 0.75

static var plain_boxes: = 0
static var roof_body_usec: = 0




func add_roof_body(xform: Transform3D, size: Vector3, 
		shape: Shape3D = null) -> StaticBody3D:
	var t0: = Time.get_ticks_usec()
	var body: = StaticBody3D.new()
	body.collision_layer = Soldier.LAYER_ROOF
	body.collision_mask = 0
	body.transform = xform
	var cs: = CollisionShape3D.new()
	if shape != null:
		cs.shape = shape
	else:
		var bs: = BoxShape3D.new()
		bs.size = size
		cs.shape = bs
	body.add_child(cs)
	add_child(body)
	roof_bodies_built += 1
	roof_body_usec += Time.get_ticks_usec() - t0
	return body










func add_decor(centre: Vector3, size: Vector3, mat: Material, 
		basis: = Basis.IDENTITY, _shared: = true) -> MeshInstance3D:
	var mi: = box_mesh_instance(size, centre, basis)
	mi.material_override = mat
	add_child(mi)
	return mi


















func add_mesh(mesh: Mesh, xform: Transform3D) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = xform
	add_child(mi)
	return mi















func stone_material() -> Material:
	return skin.mat_stone if skin != null else _mat_wall








func plan_summary() -> String:
	if plan == null:
		return ""
	var out: = "%s -- %d buildings, %d yards" % [
		plan.summary(), buildings.size(), yards]
	if water != null:




		var up: = 0
		var tot: = 0
		for b in bridges:
			var t: = b.tally()
			up += t.x
			tot += t.y
		out += " · %s, %d bridges (%d/%d spans)" % [water.summary(), 
			bridges.size(), up, tot]


	if desert != null and (plan == null or plan.villages == null):
		out += " · desert towns: " + desert.summary()
	elif desert != null:
		out += " · " + plan.villages.summary() + " · " + desert.summary()
		var at: = PackedStringArray()
		for s in plan.villages.sites:
			at.append("%s(%d,%d r%d)" % ["h" if s.hamlet else "v", roundi(s.centre.x), 
				roundi(s.centre.y), roundi(s.radius)])
		out += " · at " + " ".join(at)
	if props != null:
		out += " · " + props.summary()
	if city_props != null:
		out += " · " + city_props.summary()

	if village != null and village.park != null and village.park.market != null:
		out += " · " + village.park.market.summary()
	if growth != null:
		out += " · " + growth.summary()
	if grass_skirt != null:
		out += " · " + grass_skirt.summary()
	return out


func wall_material(variant: = 0) -> Material:
	return [_mat_wall, _mat_wall2, _mat_pillar, _mat_low][variant % 4]








func _lay_rocks(sites: Array) -> void :
	var meshes: Array[Mesh] = []
	for i in 4:
		var path: = "res://Assets/river rocks/lowpoly/boulder_%d.res" % i
		if ResourceLoader.exists(path):
			var m: = load(path) as Mesh
			if m != null:
				meshes.append(m)
	if meshes.is_empty() or sites.is_empty():
		return
	var mat: = _rock_mat()
	var xfs: Array = []
	for i in meshes.size():
		xfs.append([])
	var rng: = RandomNumberGenerator.new()
	rng.seed = 388816 + sites.size()
	for s: Array in sites:
		var p: Vector2 = s[0]
		var size: float = s[1]


		if Terraces.on and not Terraces.cur.clear_at(p):
			continue

		if water != null and not water.rect_dry(Rect2(p - Vector2(size, size) * 0.5, Vector2(size, size)), 2.0):
			continue
		if add_box(Vector3(p.x, 0.0, p.y), Vector3(size * 0.9, size * 0.62, size * 0.8), 
				null, {"dress": false, "fixed": true}) < 0:
			continue
		for k in 1 + rng.randi() % 3:
			var sz: = size if k == 0 else size * rng.randf_range(0.35, 0.6)
			var off: = Vector2.ZERO if k == 0\
			else Vector2.from_angle(rng.randf() * TAU) * size * 0.55


			var b: = Basis(Vector3.UP, rng.randf() * TAU)\
			* Basis(Vector3(1, 0, 0), rng.randf_range(-0.12, 0.12))\
			* Basis.from_scale(Vector3(sz, sz * 1.8, sz))
			(xfs[rng.randi() % meshes.size()] as Array).append(
				Transform3D(b, Vector3(p.x + off.x, -0.08 * sz, p.y + off.y)))
	for i in meshes.size():
		var list: Array = xfs[i]
		if list.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[i]
		mm.instance_count = list.size()
		for k in list.size():
			mm.set_instance_transform(k, list[k])

		mm.custom_aabb = AABB(Vector3( - half, -2.0, - half), Vector3(half * 2.0, 8.0, half * 2.0))
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Rocks%d" % i
		mi.multimesh = mm
		mi.material_override = mat
		add_child(mi)




func _rock_mat() -> ShaderMaterial:
	var mat: = ShaderMaterial.new()
	mat.shader = load("res://shaders/river_rock.gdshader")
	if style == MatchConfig.Style.SNOW:
		mat.set_shader_parameter("rock_colour", Color(0.4, 0.39, 0.37))
		mat.set_shader_parameter("rock_shade", Color(0.21, 0.2, 0.2))
		mat.set_shader_parameter("sand_colour", Color(0.93, 0.95, 0.98))
		mat.set_shader_parameter("sand_catch", 0.85)
		mat.set_shader_parameter("sand_face", 0.55)
	return mat






func _site_rock_mat() -> ShaderMaterial:
	var mat: = _rock_mat()
	if style == MatchConfig.Style.SNOW:
		mat.set_shader_parameter("rock_colour", Color(0.68, 0.67, 0.65))
		mat.set_shader_parameter("rock_shade", Color(0.43, 0.43, 0.44))
		mat.set_shader_parameter("sand_catch", 1.0)
		mat.set_shader_parameter("sand_face", 0.88)
		mat.set_shader_parameter("sand_patchy", 0.3)
	return mat















func _lay_point_sites(ps: PointSites, map_seed: int) -> void :
	var sets: Array = []
	for kind: String in ["slab", "boulder"]:
		var list: Array[Mesh] = []
		for i in 4:
			var path: = "res://Assets/river rocks/lowpoly/%s_%d.res" % [kind, i]
			if ResourceLoader.exists(path):
				var m: = load(path) as Mesh
				if m != null:
					list.append(m)
		sets.append(list)
	var meshes: Array[Mesh] = []
	meshes.append_array(sets[0])
	meshes.append_array(sets[1])
	var xfs: = {}
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 388823
	for st: Array in ps.rocks:
		var p: Vector2 = st[0]
		var size: float = st[1]
		var yaw: float = st[2]
		var height: float = st[3]
		var pool: Array = sets[0] if bool(st[4]) and not (sets[0] as Array).is_empty()\
		else sets[1]
		if pool.is_empty():
			continue
		var mesh: Mesh = pool[rng.randi() % pool.size()]
		var bb: = mesh.get_aabb()
		var sy: = height / maxf(bb.size.y * 0.875, 0.01)
		var ex: = bb.size.x * size
		var ez: = bb.size.z * size
		var c: = absf(cos(yaw))
		var sn: = absf(sin(yaw))
		if add_box(Vector3(p.x, 0.0, p.y), Vector3(c * ex + sn * ez, height, sn * ex + c * ez), 
				null, {"dress": false, "fixed": true}) < 0:
			continue
		var b: = Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(size, sy, size))
		var y: = - (bb.position.y + bb.size.y * 0.125) * sy
		var k: = meshes.find(mesh)
		if not xfs.has(k):
			xfs[k] = []
		(xfs[k] as Array).append(Transform3D(b, Vector3(p.x, y, p.y)))
	if CampaignBuild.timing:
		await CampaignBuild.point(&"a_sites")
	var mat: = _site_rock_mat()
	for k: int in xfs:
		var list: Array = xfs[k]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[k]
		mm.instance_count = list.size()
		for j in list.size():
			mm.set_instance_transform(j, list[j])
		mm.custom_aabb = AABB(Vector3( - half, -2.0, - half), Vector3(half * 2.0, 8.0, half * 2.0))
		var mi: = MultiMeshInstance3D.new()
		mi.name = "SiteRocks%d" % k
		mi.multimesh = mm
		mi.material_override = mat
		add_child(mi)
	for s: PointSites.Site in ps.sites:


		if s.kind == PointSites.Kind.TOWN or s.kind == PointSites.Kind.STREET:
			continue
		if CampaignBuild.timing:
			await CampaignBuild.point(&"a_sites")
		if s.house.size.x > 0.0:
			var hc: = s.house.get_center()
			var c3: = Vector3(hc.x, 0.0, hc.y)
			if _building_fits(c3, s.house.size, false):

				_spawn_building(c3, s.house.size, map_seed ^ (roundi(hc.x) * 7919
					+ roundi(hc.y) * 31), _front_face(s.house_front), 0, false, 
					PointSites.look)



		if s.barn.size.x > 0.0:
			var bc: = s.barn.get_center()
			var b3: = Vector3(bc.x, 0.0, bc.y)
			if Barn.on and PointSites.look and _building_fits(b3, s.barn.size, false):
				s.barn_raised = true
				_spawn_building(b3, s.barn.size, map_seed ^ (roundi(bc.x) * 6151 + roundi(bc.y) * 37 + 47694), 
					_front_face(s.barn_front), 0, false, false, true)
			else:
				reserve(s.barn)
		var f: = CapturePost.FOOT_R + 0.5
		reserve(Rect2(s.at - Vector2(f, f), Vector2(f, f) * 2.0))
