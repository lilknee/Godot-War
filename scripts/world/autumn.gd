class_name Autumn
extends RefCounted
















static var on: = false

static var no_overgrowth: = UserArgs.args.has("--noovergrowth")




static func sync(cfg: MatchConfig) -> void :
	on = cfg != null and bool(cfg.get("autumn"))







static func offered() -> bool:
	return not UserArgs.args.has("--noautumnmap")







static var old_camo: = UserArgs.args.has("--oldautumncamo")


static func plain_kit() -> bool:
	return on and not old_camo



static func campaign_style() -> int:

	if DesertMap.on:
		return MatchConfig.Style.DESERT
	return MatchConfig.Style.GRASS if on else MatchConfig.Style.SNOW







static func light(sun: DirectionalLight3D, fill: DirectionalLight3D, env: Environment) -> void :


	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.light_energy = 2.1
	fill.light_color = Color(0.98, 0.88, 0.74)
	fill.light_energy = 0.18
	env.ambient_light_color = Color(0.62, 0.68, 0.8)
	env.ambient_light_energy = 0.92
	env.background_color = Color(0.8, 0.79, 0.75)
	env.adjustment_contrast = 1.03
	env.adjustment_saturation = 0.94





const GROUND: = {


	"settle_amount": 1.0, 
	"settle_trod": 0.0, 
	"settle_wear": 1.0, 
	"settle_wear_reach": 3.3, 
	"settle_dirt_tint": Color(0.28, 0.23, 0.165), 
	"settle_mud_tint": Color(0.13, 0.11, 0.08), 
	"settle_dirt_cover": 0.72, 
	"settle_dirt_scale": 0.55, 
	"settle_dirt_reach": 2.9, 
	"settle_chips": 0.0, 
	"settle_stones": 0.34, 

	"settle_path_sweep": 0.95, 
	"settle_path_prints": 0.0, 
	"settle_path_w": 0.8, 
	"settle_path_soft": 0.5, 
	"settle_path_wobble": 0.5, 
	"settle_chip_tint": Color(0.5, 0.48, 0.44), 
	"settle_ao": 0.75, 
	"settle_ao_reach": 0.8, 


	"canopy_lush_tint": Color(0.94, 1.08, 0.9), 
	"canopy_dry_tint": Color(1.44, 1.16, 0.9), 
	"canopy_short": 0.0, 
	"canopy_one": 1.0, 

	"canopy_macro_blend": Vector2(0.04, 0.052), 

	"canopy_dry": 0.4, 
	"canopy_dry_soft": 0.15, 
	"canopy_dry_scale": 0.031, 
	"canopy_flowers": 0.0, 

	"canopy_rank_height": 0.45, 
	"canopy_rank_shadow": 0.08, 
	"canopy_rank_relief": 0.14, 
	"deck_warmth": 0.0, 


	"hum_amount": 0.0, 
	"canopy_wind": 0.0, 
	"mid_strength": 0.0, 

	"crater_soil_dark": Color(0.085, 0.066, 0.052), 
	"crater_soil_mid": Color(0.285, 0.215, 0.158), 


	"crater_soil_dry": Color(0.6, 0.53, 0.42), 
	"crater_plate_relief": 1.0, 


	"crater_dust": 0.75, 
	"crater_dust_tint": Vector3(0.9, 0.68, 0.45), 


	"road_tint": Color(1.0, 1.0, 1.0), 
	"road_dust": 1.0, 
	"road_dust_col": Color(0.585, 0.525, 0.43), 
	"road_rut_col": Color(0.36, 0.31, 0.25), 
	"road_half_w": 3.2, 
	"road_soft": 1.5, 
	"road_wobble": 0.95, 
	"road_wobble_scale": 0.085, 
	"rut_at": 2.15, 
	"rut_width": 0.46, 
	"rut_depth": 0.38, 
	"rut_many": 0.75, 
	"rut_step": 0.62, 
	"road_crown": 0.25, 
	"road_sweeps": 0.97, 
	"rut_relief": 0.55, 
	"rut_sink": 0.4, 
	"rut_lip": 0.1, 
	"rut_lip_at": 1.6, 
	"road_berm": 0.0, 
	"road_shoulder_keep": 0.5, 
	"road_track_keep": 0.45, 
}








const LIFT: = {
	"canopy_lush_tint": Color(1.05, 1.12, 1.0), 
	"canopy_dry_tint": Color(1.5, 1.26, 1.0), 
	"deck_saturation": 0.92, 
	"canopy_shade": 0.55, 
	"canopy_relief": 1.2, 
	"canopy_ao": 0.85, 
	"deck_brightness": 0.97, 
}
static var old_ground: = UserArgs.args.has("--oldautumnground")





const FIELD_EDGE: = {"farm_edge_warp": 10.0, "farm_edge_patch": 0.85, "farm_edge_patch_reach": 26.0, 
	"farm_headland": 8.0}
static var old_plough_edge: = UserArgs.args.has("--oldploughedge")





const PLOUGH: = {"farm_plough_weeds": 1.0, "farm_plough_mottle": 0.9, "farm_plough_clods": 1.6, "farm_edge_rag": 1.0}
static var old_plough_look: = UserArgs.args.has("--oldploughlook")



const FARM: = {

	"farm_plough_cover": 0.03, 
	"farm_plough_tint": Color(0.94, 0.96, 1.0), 
	"farm_plough_relief": 1.5, 
	"farm_plough_crest": 0.22, 
	"farm_hues": 1.0, 
	"farm_streak": 0.13, 
	"farm_plough_a": Color(0.25, 0.2, 0.165), 
	"farm_plough_b": Color(0.41, 0.31, 0.235), 
	"farm_stubble_a": Color(1.56, 1.34, 0.86), 
	"farm_stubble_b": Color(1.86, 1.52, 0.86), 
	"farm_fallow_a": Color(1.02, 0.94, 0.68), 
	"farm_fallow_b": Color(1.28, 1.04, 0.66), 
	"farm_shoots_a": Color(0.66, 1.16, 0.46), 
	"farm_shoots_b": Color(0.52, 1.04, 0.38), 

	"farm_stubble_cover": 0.9, 
	"farm_stubble_tint": Color(1.0, 1.0, 1.0), 
	"farm_stubble_dark": 0.3, 
	"farm_swath": 0.22, 
	"farm_swath_w": 8.0, 

	"farm_shoots_cover": 0.86, 
	"farm_shoots_tint": Color(0.86, 1.04, 0.74), 

	"farm_fallow_cover": 0.88, 
	"farm_fallow_tint": Color(1.0, 1.0, 1.0), 
	"farm_sunflower_tint": Color(0.72, 0.62, 0.5), 

	"farm_hedge_cover": 0.55, 
	"farm_hedge_tint": Color(0.86, 0.72, 0.56), 
	"farm_vary": 0.26, 
}






const WAVES: = [[3300.0, 0.27], [1900.0, 0.15], [950.0, 0.05]]

const BEARING: = Vector2(18.0, 38.0)






const DIALS: = {
	"woods_every": 640.0, "wood_at": 0.56, "wood_share": 0.85, "wood_r": [60.0, 190.0], "wood_two": 0.6, 

	"wood_trees_max": 2400, "wood_spacing": 8.6, 
	"town_road_wander": 58.0, "town_road_step": 210.0, "road_w": 5.6, 
	"ravines": 5, "ravine_r": [10.0, 21.0], "ravine_len": [380.0, 820.0], 






	"rows_at": [0.8, 0.97], "hedge_step": 2.05, 
	"gap_share": [0.88, 0.42], "gap_long": [6.0, 2.0], 
}
static var old_hedges: = UserArgs.args.has("--oldautumnhedges")

const HEDGE_KEYS: = ["rows_at", "hedge_step", "gap_share", "gap_long"]



static func dials() -> Dictionary:
	if not old_hedges:
		return DIALS
	var d: = DIALS.duplicate()
	for k in HEDGE_KEYS:
		d.erase(k)
	return d





const PAL: = {"tuft_per": 70.0}
const RANK_BAND: = Vector2(0.36, 0.74)



static func make_warp(seed_v: int, extent: Vector2) -> FieldWarp:
	var w: = FieldWarp.new()
	w.setup(seed_v, extent, WAVES)
	return w



static func bearing_of(rng: RandomNumberGenerator) -> float:
	return deg_to_rad(rng.randf_range(BEARING.x, BEARING.y) * (1.0 if rng.randf() < 0.5 else -1.0))







const TREES: = {
	&"line": [&"a_birch", &"a_birch", &"a_lime", &"a_alder", &"a_poplar", &"a_fir", &"a_birch", &"a_maple", &"a_alder", 
		&"a_birch", &"a_lime", &"a_oak", &"a_poplar"], 
	&"street": [&"a_lime", &"a_maple", &"a_lime_s", &"a_birch"], 
	&"yard": [&"a_lime_s", &"a_birch_s", &"a_maple_s", &"a_orchard", &"a_fir_s", &"a_birch_s", &"a_maple", &"a_orchard"], 
	&"edge": [&"a_alder", &"a_birch", &"a_maple_s", &"a_fir_s", &"a_lime_s", &"a_alder", &"a_birch_s", &"a_maple", &"a_oak"], 
	&"orchard": [&"a_orchard"], 
	&"grove": [&"a_birch", &"a_maple", &"a_fir", &"a_birch", &"a_alder", &"a_lime", &"a_fir", &"a_oak", &"a_birch"], 
	&"park": [&"a_lime", &"a_maple", &"a_birch", &"a_fir", &"a_oak", &"a_lime_s"], 
	&"lone": [&"a_oak", &"a_maple", &"a_lime"], 
	&"under": [&"w_shrub"], 
}



const SWAP: = {
	&"oak": [&"a_oak", &"a_birch", &"a_maple", &"a_birch"], 
	&"ash": [&"a_birch", &"a_lime", &"a_alder", &"a_birch", &"a_oak", &"a_fir"], 
	&"willow": [&"a_alder", &"a_birch", &"a_alder", &"a_birch", &"a_fir"], 
	&"young_lime": [&"a_birch_s", &"a_lime_s", &"a_birch_s", &"a_fir_s"], 
	&"young_ash": [&"a_birch_s", &"a_maple_s", &"a_birch_s", &"a_alder"], 
	&"poplar": [&"a_poplar", &"a_birch"], 
	&"linden": [&"a_lime"], 
	&"maple": [&"a_maple"], 
	&"hornbeam": [&"a_oak", &"a_lime"], 
	&"birch": [&"a_birch"], 
}











const BARE_HAND: Array = [&"a_bare", &"a_bare", &"a_bare", &"a_thin", &"a_thin", &"dead_tree", &"dead_tree_b", 
	&"dead_tree_c", &"dead_tree_d", &"dead_conifer", &"dead_conifer_b", &"snag", &"snag"]
const BARE_K: = 2.4

static var bare_on: = not UserArgs.args.has("--noautumnbare")

const BARE_SETS: = ["abare"]



static func species_at(id: StringName, p: Vector3) -> StringName:
	var list: Array = SWAP.get(id, [])
	if list.is_empty() or not TerrainProps.impostor_drawn(MatchConfig.Style.GRASS, list[0]):
		return id
	var pick: StringName = list[absi(hash(Vector2i(roundi(p.x * 4.0) + 311, roundi(p.z * 4.0) - 977))) % list.size()]
	return pick if TerrainProps.impostor_drawn(MatchConfig.Style.GRASS, pick) else list[0]





const ROOFS: Array = [
	{"roof": Color(0.34, 0.335, 0.31), "rust": Color(0.21, 0.17, 0.13), "rust_cover": 0.34, "snow": 0.0}, 
	{"roof": Color(0.245, 0.24, 0.22), "rust": Color(0.18, 0.14, 0.1), "rust_cover": 0.3, "snow": 0.0}, 
	{"roof": Color(0.4, 0.385, 0.35), "rust": Color(0.24, 0.18, 0.13), "rust_cover": 0.38, "snow": 0.0}, 
	{"roof": Color(0.215, 0.185, 0.155), "rust": Color(0.17, 0.11, 0.075), "rust_cover": 0.4, "snow": 0.0}, 
	{"roof": Color(0.3, 0.27, 0.225), "rust": Color(0.2, 0.15, 0.1), "rust_cover": 0.32, "snow": 0.0}, 
	{"roof": Color(0.29, 0.205, 0.155), "rust": Color(0.2, 0.12, 0.08), "rust_cover": 0.46, "snow": 0.0}, 
	{"roof": Color(0.205, 0.235, 0.2), "rust": Color(0.17, 0.14, 0.09), "rust_cover": 0.26, "snow": 0.0}, 
]
const WALLS: Array = [Color(0.46, 0.44, 0.4), Color(0.41, 0.385, 0.335), Color(0.37, 0.37, 0.35), 
	Color(0.43, 0.405, 0.35), Color(0.35, 0.32, 0.275), Color(0.39, 0.4, 0.36), Color(0.31, 0.28, 0.245)]
const JOINERY: Array = [
	[Color(0.145, 0.115, 0.09), Color(0.235, 0.19, 0.145), 0.46], 
	[Color(0.23, 0.215, 0.19), Color(0.34, 0.32, 0.285), 0.3], 
	[Color(0.2, 0.225, 0.215), Color(0.31, 0.335, 0.32), 0.14], 
	[Color(0.255, 0.17, 0.125), Color(0.36, 0.255, 0.195), 0.1], 
]
const FENCES: Array = [Color(0.27, 0.25, 0.22), Color(0.33, 0.3, 0.26), Color(0.21, 0.19, 0.16), 
	Color(0.39, 0.36, 0.31), Color(0.25, 0.21, 0.17)]






const GREEN_SHARE: = 0.34
const GREEN_SWING: = 0.22
const GREEN_CYCLE: = 520.0


static func green_at(p: Vector3) -> float:
	var a: = sin(p.x / GREEN_CYCLE * TAU + 1.3) * sin(p.z / (GREEN_CYCLE * 1.37) * TAU + 0.4)
	return clampf(GREEN_SHARE + GREEN_SWING * a, 0.06, 0.7)





const TURNED_TONES: Array[Color] = [Color(0.76, 1.02, 0.72), Color(0.94, 1.08, 0.82), Color(1.04, 1.12, 0.86), 
	Color(1.04, 1.1, 0.9), Color(1.04, 1.02, 0.88), Color(1.02, 0.9, 0.78)]
const GREEN_TONES: Array[Color] = [Color(0.84, 0.94, 0.86), Color(0.96, 1.0, 0.9), Color(1.04, 1.04, 0.82), 
	Color(1.16, 1.06, 0.68)]


static func tone_of(p: Vector3, green: bool) -> Color:
	var list: = GREEN_TONES if green else TURNED_TONES
	var h: = absi(hash(Vector2i(roundi(p.x * 8.0) - 2203, roundi(p.z * 8.0) + 7717)))
	var t: = float(h % 4096) / 4096.0 * float(list.size() - 1)
	var i: = mini(int(t), list.size() - 2)
	return list[i].lerp(list[i + 1], t - float(i))




const FOOT_VALUE: = 0.6

const FOOT_CONTACT: = 0.7
static var foot_mound: = UserArgs.args.has("--footmound")





const TREE_LOOK: = {"shade": 0.62, "ao": 0.74, "tint": Color(1.0, 1.0, 1.0), "scale": 1.0, 
	"layer_alpha": 1.0, "back": 0.3, "up": 0.15, "plane": 0.4, "dither": 1.0, "alpha_mip": 0.0, "dapple": 2.6, "sky": 1.35}
const LOOK: = {
	"aoak": TREE_LOOK, "amaple": TREE_LOOK, "alime": TREE_LOOK, "abirch": TREE_LOOK, "aalder": TREE_LOOK, 
	"apoplar": TREE_LOOK, "afir": TREE_LOOK, "abare": TREE_LOOK, "athin": TREE_LOOK, 
	"ashrub": {"shade": 0.62, "ao": 0.68, "tint": Color(1.0, 1.0, 1.0), "scale": 1.0, "plane": 0.2, 
		"layer_alpha": 1.0, "dither": 1.0, "alpha_mip": 0.15, "dapple": 0.8, "sky": 1.35}, 

	"tallgrass": {"tint": Color(1.18, 1.02, 0.78), "tint_dry": Color(1.14, 1.02, 0.86)}, 
	"bush": {"tint": Color(1.04, 0.8, 0.5)}, 
}






const NEAR_GRADE: = {
	"aoak": Vector2(0.92, 0.58), "abirch": Vector2(0.75, 0.69), "amaple": Vector2(0.92, 0.64), 
	"aalder": Vector2(0.92, 0.68), "alime": Vector2(0.95, 0.88), "apoplar": Vector2(0.85, 0.65), 
	"athin": Vector2(0.93, 0.81), 
}



const NEAR_GREEN: = Vector2(0.68, 0.8)
const NEAR_GRADE_OLD: = {
	"aoak": Vector2(0.92, 0.82), "abirch": Vector2(0.66, 0.72), "amaple": Vector2(0.88, 0.8), 
	"aalder": Vector2(0.78, 0.84), "alime": Vector2(0.62, 0.68), "apoplar": Vector2(0.66, 0.7), 
}
static var old_near_grade: = UserArgs.args.has("--oldneargrade")


const NO_NEAR: = ["abare"]


static func near_grade(set_name: String, green: = false) -> Vector2:
	if old_near_grade:
		return NEAR_GRADE_OLD.get(set_name, Vector2.ONE)
	if not NEAR_GRADE.has(set_name):
		return Vector2.ONE
	var g: Vector2 = NEAR_GRADE[set_name]
	return g * NEAR_GREEN if green else g



const LEAF: = {
	&"a_oak": Color(0.52, 0.31, 0.11), &"a_maple": Color(0.7, 0.36, 0.09), &"a_lime": Color(0.72, 0.58, 0.16), 
	&"a_birch": Color(0.78, 0.66, 0.17), &"a_alder": Color(0.42, 0.4, 0.14), &"a_poplar": Color(0.76, 0.6, 0.14), 
	&"a_birch_s": Color(0.78, 0.66, 0.17), &"a_maple_s": Color(0.7, 0.36, 0.09), &"a_lime_s": Color(0.72, 0.58, 0.16), 
	&"a_orchard": Color(0.55, 0.4, 0.14), 
	&"a_fir": Color(0.2, 0.26, 0.14), &"a_fir_s": Color(0.2, 0.26, 0.14), 
	&"a_bare": Color(0.3, 0.26, 0.21), &"a_thin": Color(0.62, 0.44, 0.15), 
}






const KIND_ODDS: = [[FarmPlan.Kind.STUBBLE, 0.36], [FarmPlan.Kind.SHOOTS, 0.24], 
	[FarmPlan.Kind.FALLOW, 0.22], [FarmPlan.Kind.PLOUGH, 0.14], [FarmPlan.Kind.SUNFLOWER, 0.04]]
