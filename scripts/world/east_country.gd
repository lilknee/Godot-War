class_name EastCountry
extends RefCounted
































static var old: bool = UserArgs.args.has("--oldeastcountry")



static func on() -> bool:
	return not old and EastTowns.active()












static var old_gen: bool = UserArgs.args.has("--oldgencountry")




static func country() -> bool:
	if on():
		return true
	var a = MapGen.active
	return not old and not old_gen and a != null and not bool(a.urban) and int(a.biome) != MapGen.Biome.DESERT



const WOODS_KEYS: = ["woods_every", "wood_at", "wood_share", "wood_r", "wood_two", "wood_spacing", "wood_keep_town"]


const AUTUMN_DIALS: = {"scales": [1100.0, 420.0, 170.0], "weights": [0.22, 0.46, 0.32], "contrast": 2.4, 
	"fizzle": [0.22, 0.62], "bias": 0.12}




static func dials() -> Dictionary:
	if on():
		return DIALS
	var a = MapGen.active
	if a != null and int(a.biome) == MapGen.Biome.AUTUMN:
		return AUTUMN_DIALS
	var d: = DIALS.duplicate()
	for k: String in WOODS_KEYS:
		d.erase(k)
	return d




static func grain() -> float:
	var a = MapGen.active
	if not on() and a != null and int(a.biome) == MapGen.Biome.AUTUMN:
		return MapGen.FIELD_GRAIN
	return GRAIN



const GRAIN: = 1.0


const WAVES: = [[3000.0, 0.22], [1550.0, 0.13], [780.0, 0.05]]

const BEARING: = Vector2(14.0, 34.0)


const ODDS: = [[1, 0.32], [2, 0.3], [3, 0.22], [5, 0.16]]







const DIALS: = {
	"scales": [1100.0, 420.0, 170.0], "weights": [0.22, 0.46, 0.32], "contrast": 2.9, 
	"fizzle": [0.2, 0.6], "bias": 0.1, 
	"skip": [0.62, 0.18], 
	"gap_every": 84.0, "gap_share": [0.72, 0.24], "gap_long": [6.0, 1.5], 
	"rows_at": [0.74, 0.94], "hedge_step": 1.45, 



	"woods_every": 420.0, "wood_at": 0.48, "wood_share": 0.8, "wood_r": [42.0, 105.0], "wood_two": 0.6, 
	"wood_spacing": 6.4, "wood_keep_town": 120.0, 
}



const THIN_SIZE: = 0.62




const BARE_MOST: = 480.0




const LONE: = 0.16


const COPSE_EVERY: = 500.0



const PATCH_EVERY: = 340.0
const PATCH_UNDER: = 0.3
const PATCH_SHARE: = 0.7
const PATCH_R: = Vector2(130.0, 210.0)
const PATCH_PEAK: = 0.62
const COPSE_APART: = 300.0
const COPSE_R: = Vector2(42.0, 72.0)



const FADE: = Vector2(10.0, 80.0)




static func fade(towns: Array, p: Vector2) -> float:
	var k: = 1.0
	for t: Dictionary in towns:
		var d: = p.distance_to(t.centre) - float(t.get("radius", 64.0))
		if d < FADE.y:
			k = minf(k, smoothstep(FADE.x, FADE.y, d))
	return k










const EDGE_K: = [0.17, 0.1]


const PULL: = 2.0




const APART: = [342.0, 300.0]



static func apart() -> float:
	return float(APART[EastTowns.k_of(MapGen.active.size) if MapGen.active != null else 0])



static func edge_keep(width: float) -> float:
	var k: = EastTowns.k_of(MapGen.active.size) if MapGen.active != null else 0
	return float(EDGE_K[k]) * width



static func pull(p: Vector2, mid: Vector2, width: float) -> float:
	var r: = p.distance_to(mid) / maxf(width * 0.5, 1.0)
	return PULL * r * r






const SHARES: = [[14, 8, 8, 6, 6, 5, 5], [12, 8, 7, 7, 6, 6, 5, 5, 4, 4]]


const CARS: = [12, 14]
const POLES: = [64, 76]



const ORCHARDS: = 0.4





const YARD_TREES: = [0.04, 0.3]
const STREET_TREES: = 0.6
const ORCHARD_JIT: = 1.7
const ORCHARD_FILL: = 0.62


const RING_HOUSES: = 9






const FIELDS: = {



	"farm_plough_cover": 0.62, "farm_sunflower_cover": 0.58, 
	"east_streak": 0.85, "east_streak_w": 3.4, "east_streak_len": 46.0, 
	"east_tram": 0.55, "east_tram_every": Vector2(18.0, 28.0), "east_tram_gauge": 1.8, "east_tram_w": 0.7, 
	"east_tram_share": 0.7, 
	"farm_edge_warp": 6.0, "farm_edge_rag": 0.6, "farm_headland": 6.0, 
}



static func make_warp(seed_v: int, extent: Vector2) -> FieldWarp:
	var w: = FieldWarp.new()


	var look = preload("res://scripts/world/map_gen_look.gd")
	w.setup(seed_v ^ 15996, extent, WAVES if (on() or not bool(look.linear())) else look.FIELD_WAVES)
	return w



static func bearing_of(rng: RandomNumberGenerator) -> float:
	return deg_to_rad(rng.randf_range(BEARING.x, BEARING.y) * (1.0 if rng.randf() < 0.5 else -1.0))
