class_name MapDoor
extends RefCounted






































const WORD: = "MAP GENERATOR"






static var front_on: bool = not UserArgs.args.has("--nofrontgen")

static var opened_by: = ""




static func configure(cfg: MatchConfig, code: String) -> MapGen.Settings:
	var gs: = MapGen.from_code(code)
	if gs == null or cfg == null:
		return null
	cfg.mapgen = gs.code()
	ground(cfg, gs.biome)
	return gs



static func ground(cfg: MatchConfig, biome: int) -> void :
	cfg.layout = MatchConfig.Layout.TOWNS
	cfg.style = [MatchConfig.Style.SNOW, MatchConfig.Style.GRASS, MatchConfig.Style.DESERT][clampi(biome, 0, 2)]
	cfg.autumn = biome == MapGen.Biome.AUTUMN
	cfg.desert_map = biome == MapGen.Biome.DESERT
	cfg.desert_river = false
	cfg.farm_size = 0


	preload("res://scripts/world/map_gen_look.gd").config(cfg, MapGen.from_code(String(cfg.mapgen)))



static func fresh(from: MapGen.Settings = null) -> MapGen.Settings:
	return MapGen.roll(from if from != null else MapGen.default_settings()).settings




static func preview(s: MapGen.Settings, stations: Array = []) -> Dictionary:
	var was: Dictionary = MapGen.lane
	MapGen.lane = {"stations": stations} if not stations.is_empty() else {}
	var got: Dictionary = MapGen.roll(s)
	MapGen.lane = was
	return got






static func open(cfg: MatchConfig, who: = "", exact: = false) -> MapGen.Settings:
	var code: = String(cfg.mapgen) if cfg != null else ""
	var rows: MapGen.Settings = MapGen.from_code(code) if code != "" else null
	MapGen.active = rows if exact else MapGen.played(rows)
	opened_by = who if MapGen.active != null else ""
	return MapGen.active



static func season(gs: MapGen.Settings) -> void :
	if gs == null:
		return
	Autumn.on = gs.biome == MapGen.Biome.AUTUMN
	DesertMap.on = gs.biome == MapGen.Biome.DESERT



static func lane(stations: Array) -> void :
	MapGen.lane = {"stations": stations} if not stations.is_empty() else {}



static func close() -> void :
	MapGen.active = null
	opened_by = ""



static func close_for(who: String) -> void :
	if opened_by == who:
		close()



static func playing() -> bool:
	return MapGen.active != null
