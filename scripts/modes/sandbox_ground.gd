class_name SandboxGround
extends RefCounted













































enum Ground{TOWNS, FARMS, CITY, FRONT, AUTUMN, DESERT, VILLAGES, DESERT_RIVER, GENERATED, SOVIET, INDUSTRIAL, REAL_EAST, CAPITAL, 
	REAL_AUTUMN}

const ID: = ["towns", "farms", "city", "front", "autumn", "desert", "villages", "desertriver", "generated", "soviet", 
	"industrial", "realeast", "capital", "realautumn"]
const NAME: = ["TOWNS AND TRENCHES", "SNOW FARMS", "CITY ASSAULT", "FRONTLINE ASSAULT", "AUTUMN", 
	"DESERT", "VILLAGES", "DESERT RIVER", "MAP GENERATOR", SovietCity.WORD, IndustrialTown.WORD, 
	"EASTERN FRONT VILLAGE", "THE CAPITAL", "REALISTIC AUTUMN"]


const PICTURE: = ["res://Assets/UI/maps/towns_winter.png", "res://Assets/UI/maps/snow_farms.png", 
	"res://Assets/UI/maps/city_assault.jpg", "res://Assets/UI/maps/onemap_snow.jpg", 
	"res://Assets/UI/maps/onemap_autumn.jpg", "res://Assets/UI/maps/onemap_desert.jpg", 
	"res://Assets/UI/maps/villages.png", "res://Assets/UI/maps/onemap_desert_river.jpg", "", 
	"res://Assets/UI/maps/soviet_city.jpg", "res://Assets/UI/maps/industrial_town.jpg", 


	"res://Assets/UI/maps/realeast_village.jpg", 

	"res://Assets/UI/maps/onemap_realeast.jpg", 

	"res://Assets/UI/maps/onemap_autumn.jpg"]

const NOTE: = ["Winter. A village in its trenches.", "Winter. Open farmland cut by tree lines.", 
	"Winter. The city and its outskirts, 1.7 km across.", 
	"Winter. The city, four towns and the country between, 2.2 km across.", 
	"Autumn. The city, small towns, woods and ravines, 2.2 km across.", 
	"Desert. The city, four towns, cliffs and their passes, 2.2 km across.", 
	"Desert. Villages across open ground.", 
	"Desert. The city in its river, four rivers and their bridges, 2.2 km across.", "A map made for this match off its rows.", 
	"Winter. A natural city and its outskirts, 1.7 km across.", 
	"Winter. A works town and its outskirts, 1.7 km across.", 
	"Winter. A village as it really looks, in its trenches.", 
	"Winter. The capital and its parliament, four villages and a works round it, 2.2 km across.", 
	"Autumn. The autumn front as it really looks, its grass photographed, 2.2 km across."]

const ORDER: = [Ground.CITY, Ground.SOVIET, Ground.INDUSTRIAL, Ground.FRONT, Ground.CAPITAL, Ground.AUTUMN, Ground.REAL_AUTUMN, 
	Ground.DESERT, 
	Ground.DESERT_RIVER, Ground.TOWNS, Ground.REAL_EAST, Ground.FARMS]






const SIZES: = {Ground.TOWNS: ["SMALL", "MEDIUM", "LARGE"], Ground.FARMS: ["MEDIUM", "LARGE", "HUGE"], 
	Ground.REAL_EAST: ["SMALLEST", "SMALL", "MEDIUM", "LARGE", "EXTRA LARGE"]}
const REAL_EAST_OLD_SIZES: = ["SMALL", "MEDIUM", "LARGE"]


const ACROSS: = {Ground.TOWNS: [460, 600, 860], Ground.FARMS: [560, 920, 1472], 
	Ground.REAL_EAST: [460, 600, 860, 1680, 2240]}

const SIZE_FIRST: = {Ground.TOWNS: 1, Ground.FARMS: 1, Ground.REAL_EAST: 1}

const FRONT_SEED: = 4242


const MAP_DOOR: = preload("res://scripts/world/map_door.gd")


static var _staged: = false


static var _rts: = false

static var _conquest: = false

static var _classic: = false




static func offered(g: int) -> bool:
	if g == Ground.GENERATED:
		return not MapGen.off
	if g == Ground.DESERT:
		return DesertMap.offered()
	if g == Ground.DESERT_RIVER:
		return DesertRiver.offered()



	if g == Ground.INDUSTRIAL:
		return IndustrialTown.offered

	if g == Ground.CAPITAL:
		return bool(preload("res://scripts/world/capital.gd").offered)

	if g == Ground.REAL_AUTUMN:
		return bool(preload("res://scripts/world/real_autumn.gd").offered)



	if g == Ground.AUTUMN:
		return not bool(preload("res://scripts/world/real_autumn.gd").offered)
	return g >= 0 and g < ID.size() and g != Ground.VILLAGES



static func shown() -> Array:
	var out: Array = []
	for g in ORDER:
		if offered(g):
			out.append(g)
	return out



static func is_front(g: int) -> bool:
	return g == Ground.CITY or g == Ground.FRONT or g == Ground.AUTUMN or g == Ground.DESERT\
	or g == Ground.DESERT_RIVER or g == Ground.GENERATED or g == Ground.SOVIET or g == Ground.INDUSTRIAL\
	or g == Ground.CAPITAL or g == Ground.REAL_AUTUMN


static func sizes(g: int) -> Array:
	if g == Ground.REAL_EAST and not EastTowns.offered:
		return REAL_EAST_OLD_SIZES
	return SIZES.get(g, [])


static func first_size(g: int) -> int:
	return int(SIZE_FIRST.get(g, 0))


static func id_of(g: int) -> String:
	return String(ID[clampi(g, 0, ID.size() - 1)])



static func from_id(s: String) -> int:
	return ID.find(s)




static func configure(c: MatchConfig, g: int, size: int) -> void :
	c.sandbox_ground = g
	c.autumn = g == Ground.AUTUMN or g == Ground.REAL_AUTUMN

	c.real_autumn = g == Ground.REAL_AUTUMN
	c.desert_map = g == Ground.DESERT or g == Ground.DESERT_RIVER
	c.desert_river = g == Ground.DESERT_RIVER


	c.city_assault = g == Ground.CITY or g == Ground.SOVIET or g == Ground.INDUSTRIAL
	c.soviet_city = g == Ground.SOVIET
	c.industrial_town = g == Ground.INDUSTRIAL

	c.real_east = g == Ground.REAL_EAST


	c.capital = g == Ground.CAPITAL
	if c.capital:
		c.real_east = true






	if g == Ground.REAL_EAST:
		c.mapgen = ""
	if g == Ground.REAL_EAST and EastTowns.is_step(size):
		var seed_v: = c.map_seed
		if seed_v == 0:
			for a: String in UserArgs.args:
				if a.begins_with("--mapseed="):
					seed_v = int(a.substr(10))
		c.mapgen = EastTowns.code_for(size, seed_v if seed_v != 0 else MapGen.fresh_seed())
		c.sandbox_ground = Ground.GENERATED
		MAP_DOOR.ground(c, MapGen.Biome.WINTER)
		c.real_east = true
		c.village_size = size
		return
	match g:
		Ground.FARMS:
			c.layout = MatchConfig.Layout.FARMLAND
			c.style = MatchConfig.Style.SNOW
			c.farm_size = clampi(size, 0, MatchConfig.FARM_SIZES.size() - 1)
		Ground.CITY, Ground.FRONT, Ground.SOVIET, Ground.INDUSTRIAL, Ground.CAPITAL:
			c.layout = MatchConfig.Layout.TOWNS
			c.style = MatchConfig.Style.SNOW
			c.farm_size = 0
		Ground.AUTUMN, Ground.REAL_AUTUMN:
			c.layout = MatchConfig.Layout.TOWNS
			c.style = MatchConfig.Style.GRASS
			c.farm_size = 0
		Ground.DESERT, Ground.DESERT_RIVER:
			c.layout = MatchConfig.Layout.TOWNS
			c.style = MatchConfig.Style.DESERT
			c.farm_size = 0
		Ground.GENERATED:

			var gs: = MapGen.from_code(c.mapgen)
			MAP_DOOR.ground(c, gs.biome if gs != null else MapGen.Biome.WINTER)
		Ground.VILLAGES:

			c.layout = MatchConfig.Layout.VILLAGES
			c.style = MatchConfig.Style.DESERT
			c.villages_size = 0
		_:
			c.layout = MatchConfig.Layout.TOWNS
			c.style = MatchConfig.Style.SNOW
			c.village_size = clampi(size, 0, MatchConfig.VILLAGE_SIZES.size() - 1)





static func apply(g, cfg: MatchConfig) -> void :
	if cfg == null or not _fronted(cfg) or cfg.backdrop\
	or not is_front(int(cfg.sandbox_ground)):
		return
	var gr: = int(cfg.sandbox_ground)
	FrontStage.front = null
	FrontStage.sector = -1
	FarmPlan.campaign_warp = null


	if gr == Ground.GENERATED:
		MAP_DOOR.open(cfg, "ground")
	else:
		MAP_DOOR.close()
	OneMapFront.on = true
	CityAssault.on = gr == Ground.CITY or gr == Ground.SOVIET or gr == Ground.INDUSTRIAL


	SovietCity.on = gr == Ground.SOVIET

	IndustrialTown.on = gr == Ground.INDUSTRIAL

	preload("res://scripts/world/capital.gd").on = gr == Ground.CAPITAL
	Autumn.on = gr == Ground.AUTUMN or gr == Ground.REAL_AUTUMN
	DesertMap.on = gr == Ground.DESERT or gr == Ground.DESERT_RIVER
	DesertRiver.on = gr == Ground.DESERT_RIVER
	_staged = true
	_rts = cfg.mode == MatchConfig.Mode.RTS

	OneMapFront.skirmish_small = _rts and (gr == Ground.DESERT or gr == Ground.DESERT_RIVER)


	_classic = _rts and RtsConquest.classic(cfg)
	_conquest = _rts and RtsConquest.on(cfg) and not _classic

	OneMapFront.third_start = _rts and cfg.three_sided() and Game.three_sides_on

	OneMapFront.starts_wanted = int(cfg.teams) if OneMapFront.third_start else 2
	if gr == Ground.GENERATED and MapGen.active != null:
		MAP_DOOR.season(MapGen.active)
		FrontStage.stage(g, cfg, "onemap", MapGen.active.seed, 0, CampaignFront.SECTOR * 0.5)
	else:
		FrontStage.stage(g, cfg, "onemap", FRONT_SEED, 0, CampaignFront.SECTOR * 0.5)

	Arena.next_spawns = rts_spawns(cfg) if cfg.mode == MatchConfig.Mode.RTS else []





static func sync(cfg: MatchConfig) -> void :
	if not _staged or (cfg != null and _fronted(cfg) and not cfg.backdrop
			and is_front(int(cfg.sandbox_ground))):
		return
	_staged = false
	_rts = false
	_conquest = false
	_classic = false
	MAP_DOOR.close()
	OneMapFront.skirmish_small = false
	OneMapFront.third_start = false
	OneMapFront.starts_wanted = 2
	OneMapFront.on = false
	Arena.next_spawns = []
	FrontStage.front = null
	FrontStage.sector = -1
	FarmPlan.campaign_angle = INF
	FarmPlan.campaign_warp = null
	FarmPlan.campaign_next_origin = Vector2.INF
	FarmPlan.campaign_next_runs = []
	FarmPlan.campaign_nature = null
	Arena.next_plan = Callable()
	if cfg != null:
		cfg.campaign_half = 0.0



static func campaign_reach(cfg: MatchConfig) -> bool:
	return cfg != null and _fronted(cfg) and not cfg.backdrop\
	and is_front(int(cfg.sandbox_ground))






static func _fronted(cfg: MatchConfig) -> bool:
	return fronted_mode(cfg.mode)






static func fronted_mode(mode: int) -> bool:
	if mode == MatchConfig.Mode.ROYALE and RoyaleRules.on:
		return true
	return mode == MatchConfig.Mode.SANDBOX or mode == MatchConfig.Mode.HUNT\
	or mode == MatchConfig.Mode.RTS\
	or (mode == MatchConfig.Mode.STUDIO and not _no_studio_fronts)



static var _no_studio_fronts: bool = UserArgs.args.has("--nostudiofronts")



static func rts_front(cfg: MatchConfig) -> bool:
	return cfg != null and cfg.mode == MatchConfig.Mode.RTS and not cfg.backdrop\
	and is_front(int(cfg.sandbox_ground))




static func rts_staged() -> bool:
	return _staged and _rts



static func conquest_staged() -> bool:
	return _staged and _rts and _conquest



static func classic_staged() -> bool:
	return _staged and _rts and _classic




const RTS_EDGE_IN: = 150.0






static func rts_spawns(cfg: MatchConfig) -> Array:
	var f = FrontStage.front
	if f == null or FrontStage.sector < 0 or cfg == null or cfg.campaign_half <= 0.0:
		return []
	var centre: Vector2 = f.sectors[FrontStage.sector].centre
	var lim: float = cfg.campaign_half - RTS_EDGE_IN
	var out: Array = []
	for side in mini((f.depots as Array).size(), maxi(int(cfg.teams), 2)):
		var l: Vector2 = (f.depots[side] as Vector2) - centre
		out.append(Vector3(clampf(l.x, - lim, lim), 0.0, clampf(l.y, - lim, lim)))
	return out



static func size_words(g: int, size: int) -> String:
	var names: = sizes(g)
	if names.is_empty():
		return ""
	var i: = clampi(size, 0, names.size() - 1)
	return "%s  %d M" % [String(names[i]), int((ACROSS[g] as Array)[i])]
