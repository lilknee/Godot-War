class_name TerrainProps
extends Node3D
























































const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")

const DIR: = "res://Assets/Terrain props/lowpoly/"
const GRASS_DIR: = "res://Assets/Grass terrain props/lowpoly/"



var style: int = MatchConfig.Style.DESERT













static func _temperate(style_v: int) -> bool:
	return style_v == MatchConfig.Style.GRASS or style_v == MatchConfig.Style.SNOW


static func dir_for(style_v: int) -> String:
	return GRASS_DIR if _temperate(style_v) else DIR


static func catalogue(style_v: int) -> Dictionary:
	return GRASS_CATALOG if _temperate(style_v) else CATALOG












const CATALOG: = {




	&"saguaro": {
		"file": "cactus_0.res", 
		"size": Vector3(0.857, 3.923, 0.936), "fit_m": 3.6, 
	}, 
	&"saguaro_b": {
		"file": "cactus_2.res", 
		"size": Vector3(0.864, 3.63, 0.712), "fit_m": 3.35, 
	}, 
	&"saguaro_young": {
		"file": "cactus_3.res", 
		"size": Vector3(0.868, 2.824, 0.607), "fit_m": 2.6, 
	}, 
	&"cactus_column": {
		"file": "cactus_5.res", 
		"size": Vector3(0.546, 2.649, 0.609), "fit_m": 2.4, 
	}, 
	&"cholla": {
		"file": "cactus_1.res", 
		"size": Vector3(0.74, 1.764, 0.843), "fit_m": 1.65, 
	}, 
	&"cholla_small": {
		"file": "cactus_7.res", 
		"size": Vector3(0.513, 1.333, 0.527), "fit_m": 1.2, 
	}, 
	&"prickly_pear": {
		"file": "cactus_4.res", 
		"size": Vector3(0.73, 0.426, 0.62), "fit_m": 0.45, 
	}, 
	&"prickly_pear_b": {
		"file": "cactus_8.res", 
		"size": Vector3(0.379, 0.996, 0.394), "fit_m": 0.9, 
	}, 


	&"creosote": {
		"file": "shrub_0.res", 
		"size": Vector3(2.782, 1.166, 1.484), "fit_m": 1.1, 
	}, 
	&"creosote_b": {
		"file": "shrub_1.res", 
		"size": Vector3(2.845, 1.215, 1.43), "fit_m": 1.15, 
	}, 
	&"yucca": {
		"file": "shrub_2.res", 
		"size": Vector3(1.964, 0.785, 2.005), "fit_m": 0.8, 
	}, 
	&"agave": {
		"file": "shrub_3.res", 
		"size": Vector3(0.936, 0.617, 0.875), "fit_m": 0.6, 
	}, 
	&"ocotillo": {





		"file": "shrub_4.res", 
		"size": Vector3(0.779, 1.01, 0.769), "fit_m": 1.9, 
	}, 
	&"bush_small": {
		"file": "shrub_5.res", 
		"size": Vector3(0.753, 0.687, 0.786), "fit_m": 0.65, 
	}, 
	&"agave_small": {
		"file": "shrub_6.res", 
		"size": Vector3(0.752, 0.437, 0.719), "fit_m": 0.45, 
	}, 



























	&"date_palm_a": {
		"file": "date_palm_a.res", "far_fronds": true, 
		"size": Vector3(10.165, 16.494, 9.1), "fit_m": 10.5, 
		"trunk": Vector2(0.28, 7.0), "girth": true, "lean": 4.0, 
		"bark_r": 0.132, "foot": 1.0, 
	}, 
	&"date_palm_b": {
		"file": "date_palm_b.res", "far_fronds": true, 
		"size": Vector3(9.126, 16.104, 10.419), "fit_m": 10.0, 
		"trunk": Vector2(0.28, 6.6), "girth": true, "lean": 3.0, 
		"bark_r": 0.137, "foot": 1.0, 
	}, 
	&"date_palm_c": {
		"file": "date_palm_c.res", "far_fronds": true, 
		"size": Vector3(10.081, 17.72, 10.253), "fit_m": 11.0, 
		"trunk": Vector2(0.28, 7.2), "girth": true, "lean": 4.0, 
		"bark_r": 0.141, "foot": 1.0, 
	}, 
	&"date_palm_d": {
		"file": "date_palm_d.res", "far_fronds": true, 
		"size": Vector3(10.146, 23.391, 10.579), "fit_m": 13.0, 
		"trunk": Vector2(0.28, 8.8), "girth": true, "lean": 3.0, 
		"bark_r": 0.142, "foot": 1.0, 
	}, 
	&"date_palm_e": {
		"file": "date_palm_e.res", "far_fronds": true, 
		"size": Vector3(9.714, 18.334, 10.271), "fit_m": 11.5, 
		"trunk": Vector2(0.28, 7.6), "girth": true, "lean": 2.5, 
		"bark_r": 0.145, "foot": 1.15, 
	}, 
	&"date_palm_f": {
		"file": "date_palm_f.res", "far_fronds": true, 
		"size": Vector3(11.366, 14.638, 10.363), "fit_m": 9.5, 
		"trunk": Vector2(0.28, 6.0), "girth": true, "lean": 2.0, 
		"bark_r": 0.152, "foot": 1.35, 
	}, 
	&"date_palm_g": {
		"file": "date_palm_g.res", "far_fronds": true, 
		"size": Vector3(11.518, 21.814, 9.602), "fit_m": 12.5, 
		"trunk": Vector2(0.28, 8.2), "girth": true, "lean": 2.5, 
		"bark_r": 0.152, "foot": 1.15, 
	}, 
	&"date_palm_young_a": {
		"file": "date_palm_young_a.res", "far_fronds": true, 
		"size": Vector3(9.503, 8.586, 10.184), "fit_m": 4.2, 
		"trunk": Vector2(0.18, 1.4), "shared": true, "lean": 5.0, 
		"bark_r": 0.092, "foot": 0.75, 
	}, 
	&"date_palm_young_b": {
		"file": "date_palm_young_b.res", "far_fronds": true, 
		"size": Vector3(9.205, 7.088, 10.241), "fit_m": 3.4, 
		"trunk": Vector2(0.16, 1.0), "shared": true, "lean": 5.0, 
		"bark_r": 0.072, "foot": 0.75, 
	}, 
	&"date_palm_young_c": {
		"file": "date_palm_young_c.res", "far_fronds": true, 
		"size": Vector3(9.812, 9.104, 9.248), "fit_m": 4.6, 
		"trunk": Vector2(0.18, 1.6), "shared": true, "lean": 5.0, 
		"bark_r": 0.082, "foot": 0.75, 
	}, 





	&"palm": {
		"file": "date_palm_c.res", "kind": "palm", 
		"size": Vector3(10.081, 17.72, 10.253), "fit_m": 11.0, 
		"trunk": Vector2(0.28, 7.2), 
	}, 
	&"oasis_palm": {
		"file": "date_palm_c.res", "kind": "oasis", 
		"size": Vector3(10.081, 17.72, 10.253), "fit_m": 11.0, 
		"trunk": Vector2(0.28, 7.2), 
	}, 
	&"young_palm": {
		"file": "date_palm_young_a.res", "kind": "young", 
		"size": Vector3(9.503, 8.586, 10.184), "fit_m": 4.2, 
		"trunk": Vector2(0.18, 1.4), "shared": true, 
	}, 





	&"palm_foot": {
		"file": "date_palm_foot.res", "with": "palms", 
		"size": Vector3(3.407, 0.109, 3.078), "fit_m": 0.109, 
	}, 
	&"elm": {
		"file": "elm.res", 
		"size": Vector3(22.95, 22.314, 20.17), "fit_m": 6.5, 
		"trunk": Vector2(0.35, 2.4), 
	}, 






	&"oasis_bush": {
		"file": "wood_16.res", "dir": GRASS_DIR, 
		"size": Vector3(5.444, 4.54, 5.159), "fit_m": 1.7, 
		"tint": Color(1.25, 0.98, 0.78), "dull": 0.22, "bright": 2.6, 
	}, 
	&"oasis_bramble": {
		"file": "wood_11.res", "dir": GRASS_DIR, 
		"size": Vector3(7.701, 5.248, 7.471), "fit_m": 1.9, 
		"tint": Color(1.18, 0.93, 0.74), "dull": 0.22, "bright": 2.6, 
	}, 
	&"oasis_thicket": {
		"file": "wood_9.res", "dir": GRASS_DIR, 
		"size": Vector3(8.031, 6.439, 8.53), "fit_m": 2.4, 
		"tint": Color(1.12, 0.88, 0.7), "dull": 0.25, "bright": 2.6, 
	}, 
}






























const GRASS_CATALOG: = {




	&"linden": {
		"file": "linden.res", 
		"size": Vector3(13.922, 20.359, 14.536), "fit_m": 11.0, 
		"trunk": Vector2(0.32, 3.0), 
	}, 
	&"maple": {


		"file": "maple.res", 
		"size": Vector3(111.835, 144.023, 116.617), "fit_m": 10.0, 
		"trunk": Vector2(0.3, 3.0), 
	}, 
	&"poplar": {
		"file": "wood_0.res", 
		"size": Vector3(12.782, 21.624, 12.01), "fit_m": 12.0, 
		"trunk": Vector2(0.3, 3.0), 
	}, 
	&"oak": {
		"file": "wood_1.res", 
		"size": Vector3(9.799, 22.151, 10.145), "fit_m": 11.0, 
		"trunk": Vector2(0.32, 3.0), 
	}, 





	&"birch": {
		"file": "wood_5.res", 
		"size": Vector3(8.952, 18.953, 8.386), "fit_m": 10.0, 
		"trunk": Vector2(0.22, 2.8), 
	}, 
	&"ash": {
		"file": "wood_3.res", 
		"size": Vector3(9.141, 17.184, 9.71), "fit_m": 9.5, 
		"trunk": Vector2(0.26, 2.8), 
	}, 
	&"willow": {
		"file": "wood_2.res", 
		"size": Vector3(10.867, 14.808, 9.145), "fit_m": 8.5, 
		"trunk": Vector2(0.28, 2.4), 
	}, 
	&"hornbeam": {
		"file": "wood_4.res", 
		"size": Vector3(9.451, 16.202, 9.097), "fit_m": 9.0, 
		"trunk": Vector2(0.24, 2.6), 
	}, 
	&"young_ash": {



		"file": "wood_6.res", 
		"size": Vector3(9.217, 14.32, 7.962), "fit_m": 8.0, 
	}, 
	&"young_lime": {
		"file": "wood_7.res", 
		"size": Vector3(8.519, 14.156, 8.545), "fit_m": 8.0, 
	}, 





	&"dead_tree": {
		"file": "deadtree_0.res", 
		"size": Vector3(19.557, 37.068, 23.979), "fit_m": 10.0, 
		"trunk": Vector2(0.34, 3.0), 
	}, 
	&"dead_tree_b": {
		"file": "deadtree_1.res", 
		"size": Vector3(13.687, 40.346, 15.974), "fit_m": 11.0, 
		"trunk": Vector2(0.3, 3.0), 
	}, 
	&"dead_tree_c": {
		"file": "deadtree_2.res", 
		"size": Vector3(14.247, 37.303, 14.616), "fit_m": 9.5, 
		"trunk": Vector2(0.32, 3.0), 
	}, 
	&"dead_tree_d": {
		"file": "deadtree_3.res", 
		"size": Vector3(7.585, 34.608, 13.222), "fit_m": 9.0, 
		"trunk": Vector2(0.26, 2.8), 
	}, 
	&"dead_conifer": {





		"file": "wood_10.res", 
		"size": Vector3(7.927, 16.185, 8.163), "fit_m": 10.0, 
		"trunk": Vector2(0.24, 3.0), 
	}, 
	&"dead_conifer_b": {
		"file": "conifer_0.res", 
		"size": Vector3(7.927, 16.097, 8.163), "fit_m": 9.0, 
		"trunk": Vector2(0.24, 3.0), 
	}, 
	&"snag": {


		"file": "wood_24.res", 
		"size": Vector3(1.421, 13.507, 1.335), "fit_m": 9.0, 
		"trunk": Vector2(0.22, 3.0), 
	}, 
	&"pole": {
		"file": "wood_18.res", 
		"size": Vector3(4.162, 9.773, 2.996), "fit_m": 5.0, 
	}, 
	&"pole_b": {
		"file": "conifer_6.res", 
		"size": Vector3(4.162, 9.641, 2.996), "fit_m": 4.6, 
	}, 








	&"thicket": {
		"file": "wood_8.res", 
		"size": Vector3(8.202, 7.925, 8.595), "fit_m": 3.2, 
	}, 
	&"thicket_b": {
		"file": "wood_9.res", 
		"size": Vector3(8.031, 6.439, 8.53), "fit_m": 2.8, 
	}, 
	&"bramble": {
		"file": "wood_11.res", 
		"size": Vector3(7.701, 5.248, 7.471), "fit_m": 2.2, 
	}, 
	&"scrub_bush": {
		"file": "wood_16.res", 
		"size": Vector3(5.444, 4.54, 5.159), "fit_m": 1.7, 
	}, 
	&"sapling": {
		"file": "wood_17.res", 
		"size": Vector3(3.75, 4.611, 4.821), "fit_m": 2.4, 
	}, 







	&"log": {
		"file": "wood_22.res", 
		"size": Vector3(7.59, 0.777, 0.78), "fit_m": 0.6, 
	}, 
	&"brash": {
		"file": "wood_23.res", 
		"size": Vector3(6.916, 0.785, 0.744), "fit_m": 0.55, 
	}, 
	&"slash": {
		"file": "conifer_3.res", 
		"size": Vector3(5.879, 0.777, 5.275), "fit_m": 0.5, 
	}, 



	&"bale": {
		"file": "", 
		"size": Vector3(1.5, 1.5, 1.25), "fit_m": 1.5, 
	}, 











	&"w_oak": {"file": "", "size": Vector3(17.0, 17.4, 17.0), "fit_m": 17.4, 
		"trunk": Vector2(0.42, 3.0), "true_size": true}, 
	&"w_lime": {"file": "", "size": Vector3(7.5, 12.5, 7.5), "fit_m": 12.5, 
		"trunk": Vector2(0.3, 3.0), "true_size": true}, 
	&"w_spruce": {"file": "", "size": Vector3(5.0, 15.0, 5.0), "fit_m": 15.0, 
		"trunk": Vector2(0.24, 3.0), "true_size": true}, 



	&"w_lime_s": {"file": "", "size": Vector3(4.5, 7.5, 4.5), "fit_m": 7.5, 
		"trunk": Vector2(0.19, 2.2)}, 
	&"w_spruce_s": {"file": "", "size": Vector3(3.0, 7.0, 3.0), "fit_m": 7.0, 
		"trunk": Vector2(0.16, 2.0)}, 



	&"a_oak": {"file": "", "size": Vector3(15.0, 17.5, 15.0), "fit_m": 17.5, 
		"trunk": Vector2(0.42, 3.0), "true_size": true}, 
	&"a_maple": {"file": "", "size": Vector3(14.0, 16.5, 14.0), "fit_m": 16.5, 
		"trunk": Vector2(0.34, 3.0), "true_size": true}, 
	&"a_lime": {"file": "", "size": Vector3(14.5, 16.0, 14.5), "fit_m": 16.0, 
		"trunk": Vector2(0.34, 3.0), "true_size": true}, 
	&"a_birch": {"file": "", "size": Vector3(9.5, 13.5, 9.5), "fit_m": 13.5, 
		"trunk": Vector2(0.2, 3.0), "true_size": true}, 
	&"a_alder": {"file": "", "size": Vector3(10.0, 14.0, 10.0), "fit_m": 14.0, 
		"trunk": Vector2(0.24, 3.0), "true_size": true}, 
	&"a_poplar": {"file": "", "size": Vector3(6.0, 18.0, 6.0), "fit_m": 18.0, 
		"trunk": Vector2(0.3, 3.0), "true_size": true}, 

	&"a_birch_s": {"file": "", "size": Vector3(4.5, 7.0, 4.5), "fit_m": 7.0, 
		"trunk": Vector2(0.14, 2.0)}, 
	&"a_maple_s": {"file": "", "size": Vector3(5.0, 7.5, 5.0), "fit_m": 7.5, 
		"trunk": Vector2(0.18, 2.2)}, 
	&"a_lime_s": {"file": "", "size": Vector3(5.0, 8.0, 5.0), "fit_m": 8.0, 
		"trunk": Vector2(0.19, 2.2)}, 
	&"a_orchard": {"file": "", "size": Vector3(5.5, 5.4, 5.5), "fit_m": 5.4, 
		"trunk": Vector2(0.15, 1.3)}, 

	&"a_fir": {"file": "", "size": Vector3(6.0, 16.0, 6.0), "fit_m": 16.0, 
		"trunk": Vector2(0.26, 3.0)}, 
	&"a_fir_s": {"file": "", "size": Vector3(3.5, 8.5, 3.5), "fit_m": 8.5, 
		"trunk": Vector2(0.16, 2.0)}, 


	&"a_bare": {"file": "", "size": Vector3(11.0, 15.5, 11.0), "fit_m": 15.5, 
		"trunk": Vector2(0.32, 3.0), "true_size": true}, 
	&"a_thin": {"file": "", "size": Vector3(11.0, 15.5, 11.0), "fit_m": 15.5, 
		"trunk": Vector2(0.32, 3.0), "true_size": true}, 
	&"w_orchard": {"file": "", "size": Vector3(5.5, 5.4, 5.5), "fit_m": 5.4, 
		"trunk": Vector2(0.16, 1.6)}, 



	&"w_shrub": {"file": "", "size": Vector3(3.0, 2.6, 3.0), "fit_m": 2.6}, 
	&"grass_low": {"file": "", "size": Vector3(1.0, 1.0, 1.0), "fit_m": 0.38}, 
	&"grass_mid": {"file": "", "size": Vector3(1.0, 1.0, 1.0), "fit_m": 0.85}, 
	&"grass_tall": {"file": "", "size": Vector3(1.0, 1.0, 1.0), "fit_m": 1.3}, 
	&"weeds": {
		"file": "wood_19.res", 
		"size": Vector3(3.525, 3.395, 3.496), "fit_m": 1.0, 
	}, 
}





const SCRUB: = [&"creosote", &"creosote_b", &"yucca", &"agave", &"ocotillo", 
	&"bush_small", &"agave_small"]
const CACTUS: = [&"saguaro", &"saguaro_b", &"saguaro_young", &"cactus_column", 
	&"cholla", &"cholla_small", &"prickly_pear", &"prickly_pear_b"]























const GRASS_SCRUB: = [&"weeds"]




const GRASS_MARK: = [&"thicket", &"thicket_b", &"bramble", &"scrub_bush", 
	&"sapling"]






const SNOW_SCRUB: = [&"log", &"brash", &"slash", &"weeds"]
const SNOW_MARK: = [&"thicket", &"thicket_b", &"bramble", &"scrub_bush", 
	&"sapling", &"pole", &"pole_b", &"snag"]












const GRASS_GROVE: = [&"ash", &"ash", &"willow", &"willow", &"young_lime", 
	&"young_lime", &"young_ash", &"birch", &"hornbeam", &"dead_tree"]





const GRASS_LONE: = [&"linden", &"maple", &"poplar", &"oak"]




const SCRUB_PER: = 105.0
const CACTUS_PER: = 620.0

const GROVE_PER: = 11000.0
const GROVE_MIN: = 3
const GROVE_MAX: = 7
const TREE_PER: = 14000.0













const LAYERS: = {
	MatchConfig.Style.DESERT: {
		"scrub": SCRUB_PER, "mark": CACTUS_PER, 
		"grove": GROVE_PER, "grove_n": Vector2i(GROVE_MIN, GROVE_MAX), 
		"lone": TREE_PER, 
	}, 
	MatchConfig.Style.GRASS: {




		"scrub": 440.0, 





		"mark": 640.0, 




		"grove": 1500.0, "grove_n": Vector2i(4, 9), 


		"lone": 5200.0, 
	}, 







	MatchConfig.Style.SNOW: {
		"scrub": 320.0, 
		"mark": 1100.0, 
		"grove": 2600.0, "grove_n": Vector2i(3, 8), 
		"lone": 5200.0, 
	}, 
}


func _cat() -> Dictionary:
	return catalogue(style)


func _dir() -> String:
	return dir_for(style)


func _layers() -> Dictionary:
	return LAYERS.get(style, LAYERS[MatchConfig.Style.DESERT])




func _scrub_list() -> Array:
	if style == MatchConfig.Style.SNOW:
		return SNOW_SCRUB
	return GRASS_SCRUB if _temperate(style) else SCRUB


func _mark_list() -> Array:
	if style == MatchConfig.Style.SNOW:
		return SNOW_MARK
	return GRASS_MARK if _temperate(style) else CACTUS




const ROAD_KEEP: = 4.5

const ROAD_KEEP_BIG: = 7.5


const DRIFT_GATE: = 0.42


const DRIFT_SCALE: = 34.0

var _rng: = RandomNumberGenerator.new()
var _arena: Node = null
var _drift: = FastNoiseLite.new()





var _placed: = {}



var _all: = {}

var _nodes: = {}



const RENDER_CHUNK_M: = 48.0

class PlantChunk:
	var node: MultiMeshInstance3D

	var originals: = PackedInt32Array()

	var inverse: = PackedInt32Array()
	var buffer: = PackedFloat32Array()
	var visible: = 0
	var dirty: = false

var scrub: = 0
var cacti: = 0
var trees: = 0
var felled: = 0








var _standing: Array[Dictionary] = []




var _gone: = {}



var _keep: Callable = Callable()




var _culled: = {}



var _cleared: Array[Rect2] = []




var _cells: = {}


const BLAST_CELL: = 18.0









var _slot_for_original: = {}
var _chunk_for_original: = {}

var _falling: Array[Dictionary] = []


var _dirty: = {}



var blast_fx: TreeBlast = null


var _sway: = {}









static var planting_on: = true





var render_only: = false


static var twin_skip: = {}


func scatter(arena: Node, map_seed: int) -> void :
	if not planting_on:
		return
	_arena = arena


	winter_mats.clear()
	TreeBlast.begin_map()
	_sway.clear()
	_standing.clear()
	_tree_cells.clear()
	_tree_cells_n = -1
	_gone.clear()
	_low_jobs.clear()
	low_taken = 0
	low_done = 0
	_culled.clear()
	_cells.clear()
	_slot_for_original.clear()
	_chunk_for_original.clear()
	_dirty.clear()
	_falling.clear()
	_keep = Callable()
	_rng.seed = map_seed ^ 40465
	_arena_seed = map_seed
	_drift.seed = map_seed ^ 11269
	_drift.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_drift.frequency = 1.0 / DRIFT_SCALE
	_drift.fractal_octaves = 3

	var half: float = arena.half
	var area: = half * half * 4.0
	var lay: = _layers()
	_bake_solids()

	var farm: FarmPlan = null
	if _arena.plan != null:
		farm = _arena.plan.farm
	if farm != null:



		_hedging = true


		if farm.nature != null:




			if not DesertMap.on:
				await _hedgerows_natural(farm)
			await _front_woods(farm)


			WildFlank.plant(self)
		else:
			await _hedgerows(farm)

		if farm is VillagePlan:


			if _arena.get("desert") != null and is_instance_valid(_arena.desert)\
			and String(_arena.desert.name) == "DesertTowns":
				_desert_yards(_arena.desert)



				if farm is CityPlan and city_palms:
					var kept_p: = _rng.state
					_street_palms(farm as CityPlan)
					if young_palms:
						_city_courts(farm as CityPlan)
						_city_pockets(farm as CityPlan)
					_rng.state = kept_p


				var kept: = _rng.state
				for d in _arena.get("desert_tops"):
					if is_instance_valid(d):
						_desert_yards(d, (d as Node3D).position.y)
				_rng.state = kept
			else:
				await _village(farm as VillagePlan)
		_hedging = false
	elif _arena.plan != null and _arena.plan.villages != null\
	and _arena.get("desert") != null:


		_villages(_arena.plan.villages, _arena.desert)
	else:
		_layer(_scrub_list(), int(area / float(lay["scrub"])), ROAD_KEEP, true)
		_layer(_mark_list(), int(area / float(lay["mark"])), ROAD_KEEP_BIG, false)
		_groves(int(area / float(lay["grove"])))
		_lone_trees(int(area / float(lay["lone"])))
		if style == MatchConfig.Style.GRASS:
			_tree_lines()
			_woods(int(area / WOOD_PER))
			_thickets(int(area / THICKET_PER))
			_bales(int(area / BALE_ROW_PER))
			_tall_grass()
			_wall_fringe()
		if _temperate(style) or style == MatchConfig.Style.SNOW:
			_bank_thickets()
		_parks()

	if Terraces.on and Terraces.cur != null and not Terraces.cur.sites.is_empty():
		_ruin_scrub(Terraces.cur)



	if CampaignBuild.timing:
		await CampaignBuild.point(&"plant_lay")
	for id in _placed:
		var t_mm: = Time.get_ticks_usec()
		_build_multimesh(id)
		if CampaignBuild.timing:

			var mm_ms: = float(Time.get_ticks_usec() - t_mm) / 1000.0
			if mm_ms > 40.0:
				print("[trees] %s's planting made in %.0f ms (its first in this process?)" % [String(id), mm_ms])
			await CampaignBuild.point(&"plant_mm")

	_build_feet()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"plant_feet")

	await _build_near()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"plant_near")

	_build_fall()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"plant_fall")

	if not _sway.is_empty() and not render_only:
		blast_fx = TreeBlast.new()
		blast_fx.name = "TreeBlast"
		add_child(blast_fx)
		blast_fx.setup(self, map_seed)

	for a: String in UserArgs.args:
		if a.begins_with("--treefalltest") and trees > 0:
			var stage: Node = (load("res://scripts/world/tree_fall_stage.gd") as Script).new()
			stage.name = "TreeFallStage"
			stage.set(&"props", self)
			add_child(stage)
			break






const HEDGE_STEP: = Vector2(3.4, 5.6)
const HEDGE_UNDER_STEP: = Vector2(7.0, 14.0)



const HEDGE_CROWD: = 0.5


const HEDGE_MAIN: = 0.62
const HEDGE_SECOND: = 0.9














const HEDGE_WORKS_KEEP: = 2.4

var _works: FrontWorks = null


func _hedgerows(farm: FarmPlan) -> void :
	_works = farm.works
	var trees: Array = _hedge_trees()
	var under: Array = _hedge_under()
	var dead: Array = _hedge_dead()
	for ln: FarmPlan.Line in farm.lines:

		if CampaignBuild.timing:
			await CampaignBuild.point(&"plant_lay")
		var main: StringName = trees[_rng.randi() % trees.size()]
		var second: StringName = trees[_rng.randi() % trees.size()]
		var rows: = 3 if ln.primary and ln.width > 16.0 else 2
		var span: = ln.width * 0.62
		for r in rows:
			var lat: = - span * 0.5 + span * (float(r) + 0.5) / float(rows)
			var d: = _rng.randf_range(0.0, 3.0)
			while d < ln.length:
				var q: = farm.line_point(ln, d, lat + _rng.randf_range(-0.9, 0.9))
				d += _rng.randf_range(HEDGE_STEP.x, HEDGE_STEP.y)
				if farm.gap_at(ln, q):
					continue
				var roll: = _rng.randf()
				var id: StringName = main
				if roll >= HEDGE_SECOND:
					id = dead[_rng.randi() % dead.size()]
				elif roll >= HEDGE_MAIN:
					id = second
				var p: = Vector3(q.x, 0.0, q.y)
				if not _hedge_free(p, id):
					continue
				_put(id, p, _rng.randf_range(0.8, 1.18))

		if under.has(&"w_shrub"):
			_shrub_belt(farm, ln)
			continue
		for side: float in [-1.0, 1.0]:
			var d: = _rng.randf_range(0.0, 6.0)
			while d < ln.length:
				var q: = farm.line_point(ln, d, 
					side * ln.width * _rng.randf_range(0.32, 0.5))
				d += _rng.randf_range(HEDGE_UNDER_STEP.x, HEDGE_UNDER_STEP.y)
				if farm.gap_at(ln, q):
					continue
				var id: StringName = under[_rng.randi() % under.size()]
				var p: = Vector3(q.x, 0.0, q.y)
				if not _free(p, id, ROAD_KEEP):
					continue
				_put(id, p, _rng.randf_range(0.75, 1.2))










const HEDGE_LANES: = 4


func _hedgerows_natural(farm: FarmPlan) -> void :
	_works = farm.works
	var nat: = farm.nature
	var trees: Array = _hedge_trees()
	var under: Array = _hedge_under()
	var dead: Array = _hedge_dead()
	var ra: Array = nat.dials.get("rows_at", [0.45, 0.78])

	var step_k: = float(nat.dials.get("hedge_step", 1.0))

	var dead_k: = Autumn.BARE_K if dead.has(&"a_bare") else 1.0
	var east_thin: bool = EAST_COUNTRY.country()
	for ln: FarmPlan.Line in farm.lines:
		if CampaignBuild.timing:
			await CampaignBuild.point(&"plant_lay")
		var main: StringName = trees[_rng.randi() % trees.size()]
		var second: StringName = trees[_rng.randi() % trees.size()]
		var base: = 3 if ln.primary and ln.width > 16.0 else 2
		for r in HEDGE_LANES:
			var d: = _rng.randf_range(0.0, 3.0)
			while d < ln.length:
				var den: = nat.density_at(farm.front_point(farm.line_point(ln, d, 0.0)))
				var rows: = clampi(base - 1 + int(den > float(ra[0])) + int(den > float(ra[1])), 1, HEDGE_LANES)
				var span: = ln.width * lerpf(0.5, 0.78, den)
				var lat: = - span * 0.5 + span * (float(r) + 0.5) / float(rows)
				var q: = farm.line_point(ln, d, lat + _rng.randf_range(-0.9, 0.9))
				d += _rng.randf_range(HEDGE_STEP.x, HEDGE_STEP.y) * lerpf(1.3, 0.85, den) * step_k
				if r >= rows or farm.gap_at(ln, q) or not nat.keeps(farm.front_point(q), 0):
					continue
				var roll: = _rng.randf()
				var id: StringName = main
				if roll >= 1.0 - lerpf(0.22, 0.08, den) * dead_k:
					id = dead[_rng.randi() % dead.size()]
				elif roll >= HEDGE_MAIN:
					id = second
				var p: = Vector3(q.x, 0.0, q.y)
				if not _hedge_free(p, id):
					continue


				var grown: = 1.0
				if east_thin:
					grown = lerpf(EAST_COUNTRY.THIN_SIZE, 1.0, smoothstep(0.3, 0.7, den))
				_put(id, p, _rng.randf_range(0.8, 1.18) * grown)
		if under.has(&"w_shrub"):
			_shrub_belt(farm, ln)
			continue
		for side: float in [-1.0, 1.0]:
			var d: = _rng.randf_range(0.0, 6.0)
			while d < ln.length:
				var q: = farm.line_point(ln, d, 
					side * ln.width * _rng.randf_range(0.32, 0.5))
				d += _rng.randf_range(HEDGE_UNDER_STEP.x, HEDGE_UNDER_STEP.y)
				if farm.gap_at(ln, q) or not nat.keeps(farm.front_point(q), 1, 0.06):
					continue
				var id: StringName = under[_rng.randi() % under.size()]
				var p: = Vector3(q.x, 0.0, q.y)
				if not _free(p, id, ROAD_KEEP):
					continue
				_put(id, p, _rng.randf_range(0.75, 1.2))







const WOOD_CROWD: = 0.62








static var old_wood_cap: = UserArgs.args.has("--oldwoodcap")

static var wood_report: = {}


func _front_woods(farm: FarmPlan) -> void :
	if farm.woods.is_empty():
		return
	var nat: = farm.nature
	var half: float = _arena.half
	var org: = farm.front_point(Vector2.ZERO)
	var box: = Rect2(org - Vector2(half, half), Vector2(half, half) * 2.0)
	var grove: Array = _winter(&"grove", GRASS_GROVE) if _temperate(style) else PARK_TREES
	var under: Array = _hedge_under()
	var dead: Array = _hedge_dead()
	var planted: = 0

	var cap: int = nat.wood_trees_max
	var keep: = 1.0
	var asked: = 0
	var spots: Array = []
	if not old_wood_cap:
		var side: = maxf(1.0, half * 2.0 / CampaignFront.SECTOR)
		cap = roundi(float(nat.wood_trees_max) * side * side)
		for w: FrontNature.Wood in farm.woods:
			var pts: = nat.wood_trees(w, box)
			spots.append(pts)
			asked += pts.size()
		if asked > cap and asked > 0:
			keep = float(cap) / float(asked)
	var bare: = 0
	var rings: = 0
	var wi: = -1
	var ats: = PackedVector2Array()
	for w: FrontNature.Wood in farm.woods:
		wi += 1
		ats.append(w.centre - org)
		var wr: = RandomNumberGenerator.new()
		wr.seed = w.seed
		var main: StringName = grove[wr.randi() % grove.size()]
		var second: StringName = grove[wr.randi() % grove.size()]
		var mix: = wr.randf_range(0.55, 0.85)
		var had: = planted
		var cut: = false
		for fp in (nat.wood_trees(w, box) if old_wood_cap else spots[wi] as PackedVector2Array):
			if planted >= cap:
				cut = true
				break
			if keep < 1.0 and nat.h01(76, roundi(fp.x * 2.0), roundi(fp.y * 2.0)) >= keep:
				continue
			var lp: = fp - org
			var p: = Vector3(lp.x, 0.0, lp.y)
			var roll: = nat.h01(74, roundi(fp.x * 2.0), roundi(fp.y * 2.0))
			var id: StringName = main if roll < mix else second
			if roll > 1.0 - 0.035 * (Autumn.BARE_K if dead.has(&"a_bare") else 1.0):
				id = dead[_rng.randi() % dead.size()]
			if not _wood_free(p, id):
				continue
			_put(id, p, _rng.randf_range(0.82, 1.2))
			planted += 1
			if CampaignBuild.timing and planted % 40 == 0:
				await CampaignBuild.point(&"plant_lay")
		if cut and planted == had:
			bare += 1

		if planted == had and not old_wood_cap:
			continue
		rings += 1

		for b: Array in w.blobs:
			var c: Vector2 = b[0]
			var r: PackedFloat32Array = b[1]
			var th: = - PI
			while th < PI:
				var f: = (th + PI) / TAU * float(FrontNature.BINS) - 0.5
				var i0: = int(floor(f))
				var reach: = lerpf(r[posmod(i0, FrontNature.BINS)], r[posmod(i0 + 1, FrontNature.BINS)], 
					f - float(i0))
				var at: = c + Vector2.from_angle(th) * (reach + _rng.randf_range(-3.0, 2.0)) - org

				th += _rng.randf_range(2.2, 4.4) / maxf(reach, 10.0) * (2.0 if Autumn.on else 1.0)
				if not box.has_point(at + org) or w.gap(at + org) < -6.0:
					continue
				var id: StringName = under[_rng.randi() % under.size()]
				var p: = Vector3(at.x, 0.0, at.y)
				if id == &"w_shrub":
					if _shrub_free(p):
						_put(id, p, _rng.randf_range(0.75, 1.25), _bush_shape())
				elif _free(p, id, ROAD_KEEP):
					_put(id, p, _rng.randf_range(0.75, 1.2))
		if CampaignBuild.timing:
			await CampaignBuild.point(&"plant_lay")
	wood_report = {"woods": farm.woods.size(), "asked": asked, "cap": cap, "planted": planted, "bare": bare, 
		"rings": rings, "keep": keep, "at": ats}
	print("[woods] %d woods on the map: %d trees planted (the cap %d%s), %d left bare by the cap, %d with scrub round their edge" % [
		farm.woods.size(), planted, cap, "" if old_wood_cap else ", %d asked for, %.0f %% kept" % [asked, keep * 100.0], 
		bare, rings])




func _wood_free(p: Vector3, id: StringName) -> bool:
	if not _arena.dress_ok(p):
		return false
	var half: float = _arena.half
	if absf(p.x) > half - 1.0 or absf(p.z) > half - 1.0:
		return false
	if _arena.field != null and _arena.field.distance_at(p) < ROAD_KEEP_BIG:
		return false
	if _works != null and _works.near(Vector2(p.x, p.z), HEDGE_WORKS_KEEP):
		return false
	var wn = _arena.get("water")
	if wn != null and wn.wet(Vector2(p.x, p.z), 2.5):
		return false
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 9.0:
			return false
	if _solid(p, 0.6):
		return false
	return not _crowded(p, _spread(id) * WOOD_CROWD)









const SHRUB_EDGE_STEP: = Vector2(1.5, 2.6)
const SHRUB_MID_STEP: = Vector2(3.2, 5.5)


func _shrub_belt(farm: FarmPlan, ln: FarmPlan.Line) -> void :
	for lane: float in [-1.0, 1.0, 0.0]:
		var step: = SHRUB_MID_STEP if lane == 0.0 else SHRUB_EDGE_STEP

		if Autumn.on:
			step *= 1.7
		var d: = _rng.randf_range(0.0, 2.0)
		while d < ln.length:
			var lat: = lane * ln.width * _rng.randf_range(0.3, 0.46)\
			+ (_rng.randf_range(-1.6, 1.6) if lane == 0.0 else _rng.randf_range(-0.5, 0.5))
			var q: = farm.line_point(ln, d, lat)
			d += _rng.randf_range(step.x, step.y)
			if farm.gap_at(ln, q):
				continue

			if farm.nature != null and not farm.nature.keeps(farm.front_point(q), 1, 0.06):
				continue
			var p: = Vector3(q.x, 0.0, q.y)
			if not _shrub_free(p):
				continue
			_put(&"w_shrub", p, _rng.randf_range(0.7, 1.25), _bush_shape())





func _shrub_free(p: Vector3) -> bool:
	if not _arena.dress_ok(p):
		return false
	if _arena.field != null and _arena.field.distance_at(p) < ROAD_KEEP:
		return false
	if _works != null and _works.near(Vector2(p.x, p.z), 1.4):
		return false
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 7.0:
			return false
	if _solid(p, 0.5):
		return false
	return true




func _hedge_free(p: Vector3, id: StringName) -> bool:



	if not _arena.dress_ok(p):
		return false
	if _arena.field != null and _arena.field.distance_at(p) < ROAD_KEEP_BIG:
		return false


	if _works != null and _works.near(Vector2(p.x, p.z), HEDGE_WORKS_KEEP):
		return false
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 9.0:
			return false
	if _solid(p, 0.6):
		return false
	return not _crowded(p, _spread(id) * HEDGE_CROWD)











const ORCHARD_TREES: = [&"young_lime", &"young_ash"]
const ORCHARD_SCALE: = Vector2(0.78, 1.0)

const STREET_TREE_SHARE: = 0.42
const STREET_TREE_EVERY: = Vector2(11.0, 19.0)
const STREET_TREES: = [&"linden", &"maple", &"poplar", &"linden"]
const ORCHARD_STEP: = Vector2(4.6, 5.8)


const YARD_TREES: = [0.12, 0.55]
const YARD_TREE_SCALE: = Vector2(0.8, 1.08)
const GARDEN_SCRUB: = [&"scrub_bush", &"bramble", &"sapling"]


const EDGE_TREES: = [&"willow", &"poplar", &"ash", &"birch", &"oak"]









func _village_pick(temperate: Array, desert: Array) -> StringName:
	var kinds: Array = temperate if _temperate(style) else desert
	return kinds[_rng.randi() % kinds.size()]


func _village(v: VillagePlan) -> void :


	var cut: = CampaignBuild.timing
	for g in v.gardens:
		if cut:
			await CampaignBuild.point(&"plant_village")
		if g.orchard:
			_orchard(g)
		elif _rng.randf() < 0.35:

			for _k in _rng.randi_range(1, 2):
				var r: = g.rect.grow(-0.8)
				var p: = Vector3(_rng.randf_range(r.position.x, r.end.x), 0.0, 
					_rng.randf_range(r.position.y, r.end.y))
				var id: StringName = _village_pick(GARDEN_SCRUB, SCRUB)
				if _village_free(p, 2.4):
					_put(id, p, _rng.randf_range(0.75, 1.05))




	var garden_of: = {}
	for g in v.gardens:
		garden_of[g.plot] = g
	for i in v.plots.size():
		var p: TownPlan.Plot = v.plots[i]
		if p.square or p.church:
			continue
		if cut and i % 4 == 0:
			await CampaignBuild.point(&"plant_village")
		var roll: = _rng.randf()

		var want: = FrontLighter.yard_trees(v, roll, YARD_TREES)
		var r: = p.rect
		if garden_of.has(i):
			var g: VillagePlan.Garden = garden_of[i]
			var head: = g.rect
			var k: = 9.0
			if g.front.y < 0.0:
				head = Rect2(g.rect.position, Vector2(g.rect.size.x, minf(k, g.rect.size.y)))
			elif g.front.y > 0.0:
				head = Rect2(g.rect.position.x, g.rect.end.y - minf(k, g.rect.size.y), 
					g.rect.size.x, minf(k, g.rect.size.y))
			elif g.front.x < 0.0:
				head = Rect2(g.rect.position, Vector2(minf(k, g.rect.size.x), g.rect.size.y))
			else:
				head = Rect2(g.rect.end.x - minf(k, g.rect.size.x), g.rect.position.y, 
					minf(k, g.rect.size.x), g.rect.size.y)
			r = r.merge(head)
		r = r.grow(-0.9)
		if want == 0 or r.size.x < 2.0 or r.size.y < 2.0:
			continue
		var got: = 0
		for _tries in 24:
			var q: = Vector3(_rng.randf_range(r.position.x, r.end.x), 0.0, 
				_rng.randf_range(r.position.y, r.end.y))
			var id: StringName = _village_pick(_winter(&"yard", GRASS_LONE), PARK_TREES)
			if _trunk_free(q, 6.5, 1.0):
				_put(id, q, _rng.randf_range(YARD_TREE_SCALE.x, YARD_TREE_SCALE.y))
				got += 1
				if got >= want:
					break


	var street_share: = FrontLighter.street_trees(v, STREET_TREE_SHARE)
	for s in v.streets:
		if not s.main and _rng.randf() < 0.5:
			continue
		if cut:
			await CampaignBuild.point(&"plant_village")
		var across: = Vector2(0.0, 1.0) if s.axis == 0 else Vector2(1.0, 0.0)
		var t: = s.lo + _rng.randf_range(3.0, 10.0)
		while t < s.hi - 3.0:
			for side: float in [-1.0, 1.0]:
				if _rng.randf() > street_share:
					continue
				var at: = s.point(t) + across * (side * (s.width * 0.5 + 0.75))
				var q: = Vector3(at.x, 0.0, at.y)
				var id: StringName = _village_pick(_winter(&"street", STREET_TREES), PARK_TREES)
				if _trunk_free(q, 7.0, 0.5):
					_put(id, q, _rng.randf_range(0.82, 1.06))
			t += _rng.randf_range(STREET_TREE_EVERY.x, STREET_TREE_EVERY.y)


	var th: = - PI + _rng.randf() * 0.4

	var edge_keep: = FrontLighter.edge_trees(v)
	while th < PI:
		th += _rng.randf_range(0.3, 0.75)
		var base: = v.centre + Vector2.from_angle(th) * (v.outline_at(th)
			+ _rng.randf_range(-5.0, 2.5))
		var id: StringName = _village_pick(_winter(&"edge", EDGE_TREES), PARK_TREES)
		if edge_keep < 1.0 and _rng.randf() >= edge_keep:
			continue
		for _k in _rng.randi_range(2, 5):
			var at: = base + Vector2(_rng.randf_range(-7.0, 7.0), _rng.randf_range(-7.0, 7.0))
			var q: = Vector3(at.x, 0.0, at.y)
			if _village_free(q, 5.5):
				_put(id, q, _rng.randf_range(0.78, 1.08))
	if cut:
		await CampaignBuild.point(&"plant_village")
	if winter_pictures(style):
		_village_greens(v)
		if cut:
			await CampaignBuild.point(&"plant_village")
		if _winter(&"under", []).has(&"w_shrub"):
			_garden_hedges(v)
			if cut:
				await CampaignBuild.point(&"plant_village")
	if v.park.size.x > 0.0:
		_park_trees(v)
		if cut:
			await CampaignBuild.point(&"plant_village")

	if v is CityPlan and (v as CityPlan).parl_at != Vector2.INF:
		_capital_trees(v as CityPlan)
	_farm_trees(v)
	_east_town_edges(v)






func _east_town_edges(v: VillagePlan) -> void :
	if not (EAST_COUNTRY.country() and v is OneMapPlan):
		return
	var village_rng: = _rng
	for st: Array in (v as OneMapPlan).stamps:
		var vp: VillagePlan = st[0]
		var c: Vector2 = (st[1] as Vector2) + vp.centre
		_rng = RandomNumberGenerator.new()
		_rng.seed = hash([roundi(c.x * 10.0), roundi(c.y * 10.0), 58750])
		var th: = - PI + _rng.randf() * 0.4
		while th < PI:
			th += _rng.randf_range(0.3, 0.75)
			var base: = c + Vector2.from_angle(th) * (vp.outline_at(th) + _rng.randf_range(-5.0, 2.5))
			var id: StringName = _village_pick(_winter(&"edge", EDGE_TREES), PARK_TREES)
			for _k in _rng.randi_range(2, 5):
				var at: = base + Vector2(_rng.randf_range(-7.0, 7.0), _rng.randf_range(-7.0, 7.0))
				var q: = Vector3(at.x, 0.0, at.y)
				if _village_free(q, 5.5):
					_put(id, q, _rng.randf_range(0.78, 1.08))
	_rng = village_rng






func _farm_trees(v: VillagePlan) -> void :
	if not PointSites.look or v.point_sites == null:
		return
	for s: PointSites.Site in v.point_sites.sites:
		if s.kind != PointSites.Kind.ROCKS or s.yard.size.x <= 0.0:
			continue
		var village_rng: = _rng
		_rng = RandomNumberGenerator.new()
		_rng.seed = hash([roundi(s.at.x * 10.0), roundi(s.at.y * 10.0), 32485])
		var want: = _rng.randi_range(2, 4)
		var got: = 0
		var hull: = s.yard.merge(s.house).merge(s.barn) if s.barn.size.x > 0.0\
		else s.yard.merge(s.house)
		if s.garden.size.x > 0.0:
			hull = hull.merge(s.garden)
		for _tries in 40:
			if got >= want:
				break

			var by: Rect2 = s.house if (_rng.randf() < 0.6 or s.barn.size.x <= 0.0) else s.barn
			var out: = (by.get_center() - s.at).normalized()
			var at: = by.get_center() + out * (by.size.length() * 0.5 + _rng.randf_range(2.5, 7.0))\
			+ out.orthogonal() * _rng.randf_range(-7.0, 7.0)
			if hull.grow(1.5).has_point(at):
				continue
			var q: = Vector3(at.x, 0.0, at.y)
			var id: StringName = _village_pick(_winter(&"yard", GRASS_LONE), PARK_TREES)
			if _village_free(q, 6.0):
				_put(id, q, _rng.randf_range(YARD_TREE_SCALE.x, YARD_TREE_SCALE.y))
				got += 1
		_rng = village_rng






const GARDEN_HEDGE_SHARE: = 0.55
const GARDEN_HEDGE_STEP: = Vector2(1.3, 2.1)


func _garden_hedges(v: VillagePlan) -> void :
	for g in v.gardens:
		if _rng.randf() > GARDEN_HEDGE_SHARE:
			continue
		var r: = g.rect.grow(-0.7)
		if r.size.x < 3.0 or r.size.y < 3.0:
			continue

		var sides: Array = []
		if g.front.y < 0.0:
			sides.append([Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y)])
		elif g.front.y > 0.0:
			sides.append([r.position, Vector2(r.end.x, r.position.y)])
		elif g.front.x < 0.0:
			sides.append([Vector2(r.end.x, r.position.y), r.end])
		else:
			sides.append([r.position, Vector2(r.position.x, r.end.y)])
		if _rng.randf() < 0.4:

			if g.front.x == 0.0:
				var x: = r.position.x if _rng.randf() < 0.5 else r.end.x
				sides.append([Vector2(x, r.position.y), Vector2(x, r.end.y)])
			else:
				var z: = r.position.y if _rng.randf() < 0.5 else r.end.y
				sides.append([Vector2(r.position.x, z), Vector2(r.end.x, z)])
		for sd: Array in sides:
			var a: Vector2 = sd[0]
			var b: Vector2 = sd[1]
			var len: = a.distance_to(b)
			var d: = _rng.randf_range(0.2, 1.2)
			while d < len - 0.5:
				var q: = a.lerp(b, d / len)
				d += _rng.randf_range(GARDEN_HEDGE_STEP.x, GARDEN_HEDGE_STEP.y)
				var p: = Vector3(q.x, 0.0, q.y)
				if _solid(p, 0.35):
					continue
				_put(&"w_shrub", p, _rng.randf_range(0.55, 0.95), _bush_shape())










static var capital_trees_off: = UserArgs.args.has("--nocapitaltrees")
var capital_trees: = 0


func _capital_trees(v: CityPlan) -> void :
	if capital_trees_off:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = _arena_seed ^ 829719
	var line: Array = _winter(&"park", GRASS_LONE) if _temperate(style) else PARK_TREES
	var lime: StringName = &"w_lime" if line.has(&"w_lime") else line[0]
	var spots: Array[Vector3] = []
	var fc: = v.parl_forecourt
	var gx: = v.parl_gate.x

	for sx: float in [-1.0, 1.0]:
		for off: float in [preload("res://scripts/world/capital.gd").GATE_STREET_W * 0.5 + 3.4, fc.size.x * 0.5 - 2.6]:
			var z: = fc.position.y + 4.0
			while z <= fc.end.y - 3.0:
				spots.append(Vector3(gx + sx * off, 0.0, z))
				z += 8.0

	var c: = v.parl_compound
	var back_z: = c.position.y - 3.0 if c.end.y <= fc.position.y + 0.5 else c.end.y + 3.0
	var z0: = minf(c.position.y, c.end.y) + 6.0
	var z1: = maxf(c.position.y, c.end.y) - 6.0
	var zz: = z0
	while zz <= z1:
		spots.append(Vector3(c.position.x - 3.0, 0.0, zz))
		spots.append(Vector3(c.end.x + 3.0, 0.0, zz))
		zz += 9.0
	var xx: = c.position.x + 4.0
	while xx <= c.end.x - 4.0:
		spots.append(Vector3(xx, 0.0, back_z))
		xx += 9.0
	for q: Vector3 in spots:
		if _arena.field != null and _arena.field.distance_at(q) < 1.8:
			continue
		if _solid(q, 0.6):
			continue
		_put(lime, q, rng.randf_range(0.88, 1.06))
		capital_trees += 1


func _park_trees(v: VillagePlan) -> void :
	var r: = v.park
	var c: = r.get_center()
	var inset: = 2.2
	var ring: = Rect2(r.position + Vector2(inset, inset), r.size - Vector2(inset, inset) * 2.0)
	var per: = ring.size.x * 2.0 + ring.size.y * 2.0

	var line: Array = _winter(&"park", GRASS_LONE) if _temperate(style) else PARK_TREES
	var lime: StringName = &"w_lime" if line.has(&"w_lime") else line[0]
	var d: = _rng.randf_range(0.0, 4.0)
	while d < per:
		var q: = _perimeter(ring, d)
		d += _rng.randf_range(8.0, 10.5)

		if absf(q.x - c.x) < 3.4 or absf(q.y - c.y) < 3.4:
			continue
		_put(lime, Vector3(q.x, 0.0, q.y), _rng.randf_range(0.82, 1.08))

	if _winter(&"under", []).has(&"w_shrub"):
		var hedge: = Rect2(r.position + Vector2(0.9, 0.9), r.size - Vector2(1.8, 1.8))
		var hper: = hedge.size.x * 2.0 + hedge.size.y * 2.0
		var hd: = 0.0
		while hd < hper:
			var hq: = _perimeter(hedge, hd)
			hd += _rng.randf_range(1.1, 1.6)
			if absf(hq.x - c.x) < 2.8 or absf(hq.y - c.y) < 2.8:
				continue
			_put(&"w_shrub", Vector3(hq.x, 0.0, hq.y), _rng.randf_range(0.45, 0.6), _bush_shape())
	var lone: Array = _winter(&"lone", GRASS_LONE) if _temperate(style) else PARK_TREES
	for k in _rng.randi_range(1, 2):
		var sx: = 1.0 if _rng.randf() < 0.5 else -1.0
		var sz: = 1.0 if _rng.randf() < 0.5 else -1.0
		var q2: = c + Vector2(sx * r.size.x * 0.3, sz * r.size.y * 0.3)
		var p3: = Vector3(q2.x, 0.0, q2.y)
		if not _crowded(p3, 6.0):
			_put(lone[_rng.randi() % lone.size()], p3, _rng.randf_range(0.9, 1.1))







const RUIN_SCRUB: = [&"bush_small", &"bush_small", &"creosote", &"creosote_b", &"agave_small"]

const RUIN_SCRUB_PER: = 5.5
static var no_ruin_scrub: = UserArgs.args.has("--noruinscrub")
var ruin_scrub: = 0


func _ruin_scrub(ts: TerraceSet) -> void :
	if no_ruin_scrub:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = _arena_seed ^ 31249
	var kept: = _rng.state
	var kinds: Array = RUIN_SCRUB if style == MatchConfig.Style.DESERT else _scrub_list()
	var cat: = _cat()
	for st: HillSites.Site in ts.sites:
		if st.village:
			continue
		var lvl: int = ts.terraces[st.terrace].level
		var r: = st.rect()
		var perim: = 2.0 * (r.size.x + r.size.y)
		for _c in int(perim / RUIN_SCRUB_PER * rng.randf_range(0.7, 1.3)):
			var q: = _perimeter(r, rng.randf() * perim)
			var out: = (q - st.centre).normalized()

			var inner: = rng.randf() < 0.3 and minf(r.size.x, r.size.y) > 12.0
			var c: = q + out * ( - rng.randf_range(2.4, 5.0) if inner else rng.randf_range(3.0, 7.5))
			for _k in rng.randi_range(1, 3):
				var p2: = c + Vector2(rng.randf_range(-1.2, 1.2), rng.randf_range(-1.2, 1.2))
				var p: = Vector3(p2.x, st.y, p2.y)
				if ts.level_at(p2) != lvl or _solid(p, 0.1):
					continue
				if _arena.field != null and _arena.field.distance_at(p) < 1.6:
					continue
				var id: StringName = kinds[rng.randi() % kinds.size()]
				if not cat.has(id):
					continue
				_put(id, p, rng.randf_range(0.6, 1.05))
				ruin_scrub += 1
	_rng.state = kept



static func _perimeter(r: Rect2, d: float) -> Vector2:
	var w: = r.size.x
	var h: = r.size.y
	d = fposmod(d, 2.0 * (w + h))
	if d < w:
		return r.position + Vector2(d, 0.0)
	d -= w
	if d < h:
		return Vector2(r.end.x, r.position.y + d)
	d -= h
	if d < w:
		return Vector2(r.end.x - d, r.end.y)
	d -= w
	return Vector2(r.position.x, r.end.y - d)





func _village_greens(v: VillagePlan) -> void :
	for p: TownPlan.Plot in v.plots:
		if not (p.square or p.church) or p.park:
			continue
		var want: = _rng.randi_range(1, 2) if p.church else (1 if _rng.randf() < 0.7 else 0)
		var r: = p.rect.grow(-1.5)
		if r.size.x < 3.0 or r.size.y < 3.0:
			continue
		var got: = 0
		for _tries in 20:
			if got >= want:
				break
			var q: = Vector3(_rng.randf_range(r.position.x, r.end.x), 0.0, 
				_rng.randf_range(r.position.y, r.end.y))
			var lone: = _winter(&"lone", GRASS_LONE)
			var id: StringName = lone[_rng.randi() % lone.size()]
			if _trunk_free(q, 10.0, 1.0):
				_put(id, q, _rng.randf_range(0.86, 1.12))
				got += 1













const VILLAGE_PALM_STEP: = Vector2(3.9, 5.2)
const VILLAGE_SHRUBS: = [&"oasis_bush", &"oasis_bramble", &"oasis_thicket", 
	&"bush_small", &"creosote", &"oasis_bush"]



const VILLAGE_TRACK_STEP: = Vector2(8.0, 22.0)

const VILLAGE_EDGE_PER_M: = 0.28



const VILLAGE_LONE_PER: = 5000.0












static var city_palms: = not UserArgs.args.has("--nocitypalms")


static var young_palms: = not UserArgs.args.has("--noyoungpalms")
const CITY_PALM_STREETS: = 3
const STREET_PALM_GAP: = Vector2(7.0, 11.5)
const STREET_PALM_MISS: = 0.16
const STREET_PALM_OFF: = 1.7
const STREET_PALM_JUNCTION: = 9.0


const STREET_YOUNG_IN_GAP: = 0.5
const STREET_YOUNG_BETWEEN: = 0.12
var street_palms: = 0

var street_young: = 0

var palm_streets: = 0


func _street_palms(cp: CityPlan) -> void :
	var order: Array = []
	for si in cp.streets.size():
		order.append(si)

	for i in range(order.size() - 1, 0, -1):
		var j: = _rng.randi_range(0, i)
		var tmp = order[i]
		order[i] = order[j]
		order[j] = tmp
	if _rng.randf() < 0.5:
		for k in order.size():
			if cp.streets[order[k]].main:
				order.push_front(order.pop_at(k))
				break
	for si: int in order.slice(0, mini(CITY_PALM_STREETS, order.size())):
		var st = cp.streets[si]
		var sides: Array = [-1.0, 1.0] if _rng.randf() < 0.45 else [(-1.0 if _rng.randf() < 0.5 else 1.0)]
		var across: = Vector2(0.0, 1.0) if st.axis == 0 else Vector2(1.0, 0.0)

		var lo: float = st.lo
		var hi: float = st.hi
		if _rng.randf() < 0.5:
			var keep: = (hi - lo) * _rng.randf_range(0.45, 0.8)
			lo = _rng.randf_range(lo, hi - keep)
			hi = lo + keep
		var had: = street_palms
		for side: float in sides:
			var t: float = lo + _rng.randf_range(2.0, 6.0)
			while t < hi:
				var p2: Vector2 = st.point(t) + across * ((st.width * 0.5 + STREET_PALM_OFF) * side)
				var gap: = _rng.randf_range(STREET_PALM_GAP.x, STREET_PALM_GAP.y)
				t += gap

				var kind: = &"palm"
				if _rng.randf() < STREET_PALM_MISS:
					if not young_palms or _rng.randf() >= STREET_YOUNG_IN_GAP:
						continue
					kind = &"young_palm"
				if not _street_spot(cp, p2):
					continue
				var p: = Vector3(p2.x, 0.0, p2.y)
				if kind == &"young_palm":
					if _young_free(p):
						_put(kind, p, _rng.randf_range(0.8, 1.1))
						street_young += 1
					continue
				_put(&"palm", p, _rng.randf_range(0.86, 1.08))
				street_palms += 1

				if young_palms and _rng.randf() < STREET_YOUNG_BETWEEN and t < hi:
					var m2: Vector2 = st.point(t - gap * 0.5) + across * ((st.width * 0.5 + STREET_PALM_OFF) * side)
					if _street_spot(cp, m2) and not _crowded(Vector3(m2.x, 0.0, m2.y), 1.4)\
					and _young_free(Vector3(m2.x, 0.0, m2.y)):
						_put(&"young_palm", Vector3(m2.x, 0.0, m2.y), _rng.randf_range(0.75, 1.0))
						street_young += 1
		if street_palms > had:
			palm_streets += 1


	if cp.park.size.x <= 0.0:
		return
	var sq: = cp.park.grow(-2.6)
	var corners: = [sq.position, Vector2(sq.end.x, sq.position.y), sq.end, Vector2(sq.position.x, sq.end.y)]
	var skip: = _rng.randi_range(0, 3)
	for k in 4:
		if k == skip and _rng.randf() < 0.7:
			continue
		var a: Vector2 = corners[k]
		var b: Vector2 = corners[(k + 1) % 4]
		var d: = _rng.randf_range(1.0, 4.0)
		while d < a.distance_to(b):
			if _rng.randf() >= STREET_PALM_MISS:
				_square_palm(a.lerp(b, d / a.distance_to(b)))
			d += _rng.randf_range(STREET_PALM_GAP.x, STREET_PALM_GAP.y)









const CITY_COURT_SHARE: = 0.55
const CITY_COURT_N: = Vector2i(2, 5)
const CITY_COURT_OLD: = 0.22
const CITY_COURT_BIG: = 1200.0
var city_court_palms: = 0

var city_court_stands: = 0


func _city_courts(cp: CityPlan) -> void :
	for y: Rect2 in cp.yards:
		if y.size.x < 10.0 or y.size.y < 10.0:
			continue
		if _rng.randf() >= CITY_COURT_SHARE:
			continue
		var r: = y.grow(-2.6)
		for _s in (2 if y.get_area() > CITY_COURT_BIG else 1):
			var c: = Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))
			var want: = _rng.randi_range(CITY_COURT_N.x, CITY_COURT_N.y)
			var got: = 0
			for _t in want * 6:
				if got >= want:
					break
				var at: = c + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.0, 6.5)
				if not r.has_point(at):
					continue
				var old: = _rng.randf() < CITY_COURT_OLD
				var p: = Vector3(at.x, 0.0, at.y)
				if _park_free(p, PARK_TREE_APART if old else PARK_YOUNG_APART) and (old or _young_free(p)):
					_put(&"oasis_palm" if old else &"young_palm", p, 
						_rng.randf_range(0.82, 1.06) if old else _rng.randf_range(0.75, 1.1))
					got += 1
			city_court_palms += got
			if got > 0:
				city_court_stands += 1







const CITY_POCKET_EVERY: = Vector2(0.3, 0.62)
const CITY_POCKET_SKIP: = 0.35
const CITY_POCKET_OUT: = Vector2(6.0, 30.0)
const CITY_POCKET_N: = Vector2i(3, 8)
var city_pockets: = 0
var city_pocket_palms: = 0


func _city_pockets(cp: CityPlan) -> void :
	var th: = - PI + _rng.randf() * 0.5
	while th < PI:
		th += _rng.randf_range(CITY_POCKET_EVERY.x, CITY_POCKET_EVERY.y)
		if _rng.randf() < CITY_POCKET_SKIP:
			continue
		var base: = cp.centre + Vector2.from_angle(th)\
		* (cp.outline_at(th) + _rng.randf_range(CITY_POCKET_OUT.x, CITY_POCKET_OUT.y))
		var got: = 0
		for _j in _rng.randi_range(CITY_POCKET_N.x, CITY_POCKET_N.y):
			var at: = base + Vector2(_rng.randf_range(-7.5, 7.5), _rng.randf_range(-7.5, 7.5))
			var q: = Vector3(at.x, 0.0, at.y)
			var young: = _rng.randf() < STAND_YOUNG
			var id: StringName = &"young_palm" if young else &"oasis_palm"
			if _free(q, id, ROAD_KEEP) and ( not young or _young_free(q)):
				_put(id, q, _rng.randf_range(0.8, 1.1) if young else _rng.randf_range(0.8, 1.15))
				got += 1
		if got > 0:
			city_pockets += 1
			city_pocket_palms += got




func _street_spot(cp: CityPlan, p2: Vector2) -> bool:
	if cp.park.size.x > 0.0 and cp.park.grow(1.0).has_point(p2):
		return false
	for j: Vector2 in cp.village_junctions:
		if j.distance_to(p2) < STREET_PALM_JUNCTION:
			return false
	if _arena.plan != null and not _arena.plan.off_road(p2, 0.6):
		return false
	var p: = Vector3(p2.x, 0.0, p2.y)
	return _arena.ground_free(Rect2(p.x - 0.8, p.z - 0.8, 1.6, 1.6), 0.3, true) and not _solid(p, 0.8)





func _square_palm(p2: Vector2) -> void :
	var p: = Vector3(p2.x, 0.0, p2.y)
	if _solid(p, 1.0) or _crowded(p, PARK_TREE_APART):
		return
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 9.0:
			return
	if _arena.plan != null and not _arena.plan.off_road(p2, PARK_PATH_KEEP):
		return
	_put(&"palm", p, _rng.randf_range(0.82, 1.04))
	street_palms += 1





func _desert_yards(dv: Node, gy: = 0.0) -> void :
	var palm: StringName = &"oasis_palm"
	for pl: Array in dv.plantable:
		var r: Rect2 = pl[0]
		_gate = pl[2] if pl.size() > 2 else Vector2.INF
		if int(pl[1]) == 0:
			var step: = _rng.randf_range(VILLAGE_PALM_STEP.x, VILLAGE_PALM_STEP.y)
			var z: = r.position.y + step * 0.5
			while z < r.end.y - 0.5:
				var x: = r.position.x + step * 0.5 + _rng.randf_range(-0.6, 0.6)
				while x < r.end.x - 0.5:
					var q: = Vector3(x + _rng.randf_range(-0.7, 0.7), gy, z + _rng.randf_range(-0.7, 0.7))
					var roll: = _rng.randf()
					if roll < 0.86 and _inside_free(q, r, 1.2):
						_put(palm, q, _rng.randf_range(0.78, 1.18))
					elif young_palms and roll >= 0.86 and roll < 0.86 + GARDEN_YOUNG and _inside_free(q, r, 1.0)\
					and _young_free(q):
						_put(&"young_palm", q, _rng.randf_range(0.8, 1.15))
					x += step
				z += step
		else:
			var want: = 0 if _rng.randf() < 0.25 else (1 if _rng.randf() < 0.7 else 2)
			for _t in 12:
				if want <= 0:
					break
				var q: = Vector3(_rng.randf_range(r.position.x, r.end.x), gy, _rng.randf_range(r.position.y, r.end.y))
				if _inside_free(q, r, 1.3):
					_put(palm if _rng.randf() < 0.8 else &"elm", q, _rng.randf_range(0.72, 1.05))
					want -= 1
			_young_in(r, gy)
	_gate = Vector2.INF





const GARDEN_YOUNG: = 0.07
const COURT_YOUNG_SHARE: = 0.45
const COURT_YOUNG_MAX: = 3

const STAND_YOUNG: = 0.3

var court_young: = 0





const YOUNG_HOUSE_KEEP: = 2.0


var _house_cells: = {}
var _house_cells_built: = false



func _young_free(p: Vector3) -> bool:
	if not _house_cells_built:
		_house_cells_built = true
		var all: Array = _arena.buildings
		for bi in all.size():
			var b = all[bi]
			if b == null or b.fallen:
				continue
			var g: Rect2 = (b.rect as Rect2).grow(YOUNG_HOUSE_KEEP)
			for x in range(floori(g.position.x / CELL), floori(g.end.x / CELL) + 1):
				for z in range(floori(g.position.y / CELL), floori(g.end.y / CELL) + 1):
					var k: = Vector2i(x, z)
					if not _house_cells.has(k):
						_house_cells[k] = PackedInt32Array()
					var lst: PackedInt32Array = _house_cells[k]
					lst.append(bi)
					_house_cells[k] = lst
	var here: Variant = _house_cells.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)))
	if here == null:
		return true
	for bi: int in here:
		if (_arena.buildings[bi]).contains(p, YOUNG_HOUSE_KEEP):
			return false
	return true



func _young_in(r: Rect2, gy: = 0.0) -> void :
	if not young_palms or style != MatchConfig.Style.DESERT or _rng.randf() >= COURT_YOUNG_SHARE:
		return
	var want: = _rng.randi_range(1, COURT_YOUNG_MAX)
	for _t in 10:
		if want <= 0:
			break
		var q: = Vector3(_rng.randf_range(r.position.x, r.end.x), gy, _rng.randf_range(r.position.y, r.end.y))
		if _inside_free(q, r, 1.0) and _young_free(q):
			_put(&"young_palm", q, _rng.randf_range(0.7, 1.05))
			court_young += 1
			want -= 1


func _villages(vp: VillagesPlan, dv: Node) -> void :
	var temperate: = _temperate(style)
	var palm: StringName = &"oasis_palm"
	var fruit: StringName = &"elm"
	var shrubs: Array = VILLAGE_SHRUBS
	if temperate:
		shrubs = _scrub_list() if not _scrub_list().is_empty() else GRASS_MARK


	for pl: Array in dv.plantable:
		var r: Rect2 = pl[0]
		var garden: = int(pl[1]) == 0

		_gate = pl[2] if pl.size() > 2 else Vector2.INF
		if garden:
			var step: = _rng.randf_range(VILLAGE_PALM_STEP.x, VILLAGE_PALM_STEP.y)
			var z: = r.position.y + step * 0.5
			while z < r.end.y - 0.5:
				var x: = r.position.x + step * 0.5 + _rng.randf_range(-0.6, 0.6)
				while x < r.end.x - 0.5:
					var q: = Vector3(x + _rng.randf_range(-0.7, 0.7), 0.0, 
						z + _rng.randf_range(-0.7, 0.7))
					var roll: = _rng.randf()
					if roll < 0.86 and _inside_free(q, r, 1.2):
						var id: StringName = palm if not temperate else _village_pick(_winter(&"yard", GRASS_LONE), PARK_TREES)
						_put(id, q, _rng.randf_range(0.78, 1.18))
					elif young_palms and not temperate and roll >= 0.86 and roll < 0.86 + GARDEN_YOUNG\
					and _inside_free(q, r, 1.0) and _young_free(q):

						_put(&"young_palm", q, _rng.randf_range(0.8, 1.15))
					x += step
				z += step
			for _k in int(r.get_area() / 30.0):
				var q: = Vector3(_rng.randf_range(r.position.x, r.end.x), 0.0, 
					_rng.randf_range(r.position.y, r.end.y))
				if _inside_free(q, r, 1.1):
					_put(shrubs[_rng.randi() % shrubs.size()], q, _rng.randf_range(0.75, 1.15))
		else:

			var roll: = _rng.randf()
			var want: = 0 if roll < 0.18 else (1 if roll < 0.66 else 2)
			for _t in 12:
				if want <= 0:
					break
				var q: = Vector3(_rng.randf_range(r.position.x, r.end.x), 0.0, 
					_rng.randf_range(r.position.y, r.end.y))
				var id: StringName = palm if _rng.randf() < 0.78 else fruit
				if temperate:
					id = _village_pick(_winter(&"yard", GRASS_LONE), PARK_TREES)
				if _inside_free(q, r, 1.3):
					_put(id, q, _rng.randf_range(0.72, 1.05))
					want -= 1

			_young_in(r)


	for st in vp.sites:


		var stands: = int(st.radius / 5.0)
		for _k in stands:
			var ang: = _rng.randf() * TAU
			var base: = st.centre + Vector2.from_angle(ang) * st.radius * _rng.randf_range(0.8, 1.35)
			for _j in _rng.randi_range(3, 7):
				var at: = base + Vector2(_rng.randf_range(-5.5, 5.5), _rng.randf_range(-5.5, 5.5))
				var q: = Vector3(at.x, 0.0, at.y)
				var id: StringName = palm if not temperate else _village_pick(_winter(&"edge", EDGE_TREES), PARK_TREES)
				var young: = young_palms and not temperate and _rng.randf() < STAND_YOUNG
				if young:
					id = &"young_palm"
				if _village_free(q, 2.4 if young else 3.2) and ( not young or _young_free(q)):
					_put(id, q, _rng.randf_range(0.8, 1.1) if young else _rng.randf_range(0.75, 1.2))

			for _j in _rng.randi_range(1, 4):
				var at: = base + Vector2(_rng.randf_range(-7.0, 7.0), _rng.randf_range(-7.0, 7.0))
				var q: = Vector3(at.x, 0.0, at.y)
				if _village_free(q, 1.8):
					_put(shrubs[_rng.randi() % shrubs.size()], q, _rng.randf_range(0.8, 1.3))


	for o: Array in vp.outcrops:
		var c: Vector2 = o[0]
		var rad: float = o[1]
		for _j in _rng.randi_range(5, 10):
			var ang: = _rng.randf() * TAU
			var at: = c + Vector2.from_angle(ang) * _rng.randf_range(rad * 0.15, rad + 2.5)
			var q: = Vector3(at.x, 0.0, at.y)
			var id: StringName = shrubs[_rng.randi() % shrubs.size()]
			if _free(q, id, 1.5):
				_put(id, q, _rng.randf_range(0.8, 1.3), _bush_shape())







	var half: float = _arena.half
	var area: = half * half * 4.0



	var t: = _rng.randf_range(0.0, VILLAGE_TRACK_STEP.y)
	for rd: TownPlan.Road in vp.roads:
		if rd.kind != TownPlan.Road.Kind.HIGHWAY:
			continue
		var len: float = rd.a.distance_to(rd.b)
		if len < 2.0:
			continue
		var u: Vector2 = (rd.b - rd.a) / len
		var nrm: = Vector2( - u.y, u.x)
		while t < len:
			if _rng.randf() < 0.8:
				var side: = 1.0 if _rng.randf() < 0.5 else -1.0
				var at: Vector2 = rd.a + u * t + nrm * side * (rd.width * 0.5 + _rng.randf_range(1.2, 6.5))
				var q: = Vector3(at.x, 0.0, at.y)
				var keep: float = rd.width * 0.5 + 0.8
				if _rng.randf() < 0.1:
					var tree: StringName = fruit if not temperate\
					else _village_pick(_winter(&"yard", GRASS_LONE), PARK_TREES)
					if _free(q, tree, keep + 1.5):
						_put(tree, q, _rng.randf_range(0.55, 0.85))
				else:
					var n: = 1 if _rng.randf() < 0.7 else _rng.randi_range(2, 3)
					for j in n:
						var qq: = q
						if j > 0:
							qq += Vector3(_rng.randf_range(-1.8, 1.8), 0.0, _rng.randf_range(-1.8, 1.8))
						var id: StringName = shrubs[_rng.randi() % shrubs.size()]
						if _free(qq, id, keep):
							_put(id, qq, lerpf(0.55, 1.35, pow(_rng.randf(), 1.5)), _bush_shape())
			t += _rng.randf_range(VILLAGE_TRACK_STEP.x, VILLAGE_TRACK_STEP.y)
		t -= len

	for st in vp.sites:
		for _k in int(st.radius * VILLAGE_EDGE_PER_M):
			var at: = st.centre + Vector2.from_angle(_rng.randf() * TAU)\
			* st.radius * _rng.randf_range(0.95, 1.3)
			var q: = Vector3(at.x, 0.0, at.y)
			var n: = 1 if _rng.randf() < 0.65 else 2
			for j in n:
				var qq: = q
				if j > 0:
					qq += Vector3(_rng.randf_range(-1.6, 1.6), 0.0, _rng.randf_range(-1.6, 1.6))
				var id: StringName = shrubs[_rng.randi() % shrubs.size()]
				if _free(qq, id, 1.4):
					_put(id, qq, lerpf(0.6, 1.3, _rng.randf()), _bush_shape())

	var lone: = int(area / VILLAGE_LONE_PER)
	for _i in lone * 3:
		if lone <= 0:
			break
		var q: = Vector3(_rng.randf_range( - half + 6.0, half - 6.0), 0.0, 
			_rng.randf_range( - half + 6.0, half - 6.0))
		var id: StringName = shrubs[_rng.randi() % shrubs.size()]
		if _free(q, id, 2.0):
			_put(id, q, _rng.randf_range(0.45, 0.9), _bush_shape())
			lone -= 1




func _bush_shape() -> Vector3:
	return Vector3(_rng.randf_range(0.85, 1.35), _rng.randf_range(0.55, 0.9), 
		_rng.randf_range(0.85, 1.35))



var _gate: = Vector2.INF
const GATE_KEEP: = 3.4






func _inside_free(p: Vector3, r: Rect2, apart: float) -> bool:
	if not r.has_point(Vector2(p.x, p.z)):
		return false
	if _gate != Vector2.INF and Vector2(p.x, p.z).distance_to(_gate) < GATE_KEEP:
		return false
	if _solid(p, 0.35):
		return false

	if not RoofTerrace.old_landing:
		for sg: Rect2 in RoofTerrace.stair_ground:
			if sg.grow(0.6).has_point(Vector2(p.x, p.z)):
				return false
	var plan = _arena.plan
	if plan != null and not plan.off_road(Vector2(p.x, p.z), 0.8):
		return false
	return not _crowded(p, apart)


func _orchard(g: VillagePlan.Garden) -> void :
	var r: = g.rect.grow(-1.3)
	if r.size.x < 5.0 or r.size.y < 5.0:
		return

	var deep_z: = g.front.x == 0.0
	var depth: = r.size.y if deep_z else r.size.x
	var keep: = depth * _rng.randf_range(0.4, 0.7)
	if deep_z:
		if g.front.y < 0.0:
			r = Rect2(r.position.x, r.end.y - keep, r.size.x, keep)
		else:
			r = Rect2(r.position.x, r.position.y, r.size.x, keep)
	elif g.front.x < 0.0:
		r = Rect2(r.end.x - keep, r.position.y, keep, r.size.y)
	else:
		r = Rect2(r.position.x, r.position.y, keep, r.size.y)
	var step: = _rng.randf_range(ORCHARD_STEP.x, ORCHARD_STEP.y)
	var id: StringName = _village_pick(_winter(&"orchard", ORCHARD_TREES), PARK_TREES)


	var jit: = 0.5
	var fill: = 0.86
	if EAST_COUNTRY.country():
		jit = EAST_COUNTRY.ORCHARD_JIT
		fill = EAST_COUNTRY.ORCHARD_FILL
	var z: = r.position.y + step * 0.5
	while z < r.end.y:
		var x: = r.position.x + step * 0.5
		while x < r.end.x:
			var p: = Vector3(x + _rng.randf_range( - jit, jit), 0.0, 
				z + _rng.randf_range( - jit, jit))
			if _rng.randf() < fill and _village_free(p, step * 0.7):
				_put(id, p, _rng.randf_range(ORCHARD_SCALE.x, ORCHARD_SCALE.y))
			x += step
		z += step





func _trunk_free(p: Vector3, apart: float, road_pad: float) -> bool:
	var r: = Rect2(p.x - 0.5, p.z - 0.5, 1.0, 1.0)
	if not _arena.ground_free(r, 0.15):
		return false
	var plan = _arena.plan
	if plan != null and not plan.off_road(Vector2(p.x, p.z), road_pad):
		return false
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 7.0:
			return false
	return not _crowded(p, apart)




func _village_free(p: Vector3, apart: float) -> bool:
	var r: = Rect2(p.x - PARK_FIT * 0.5, p.z - PARK_FIT * 0.5, PARK_FIT, PARK_FIT)
	if not _arena.ground_free(r, 0.3):
		return false
	var plan = _arena.plan
	if plan != null and not plan.off_road(Vector2(p.x, p.z), 1.4):
		return false
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 7.0:
			return false
	if _solid(p, PARK_FIT * 0.5):
		return false
	return not _crowded(p, apart)





func _hedge_trees() -> Array:
	if not _temperate(style):
		return PARK_TREES
	if style == MatchConfig.Style.SNOW or Autumn.on:
		return _winter(&"line", [&"poplar", &"oak", &"ash", &"hornbeam", &"birch", 
			&"willow", &"young_ash", &"young_lime"])



	return [&"poplar", &"oak", &"ash", &"willow", &"young_ash", &"young_lime"]


func _hedge_under() -> Array:
	if not _temperate(style):
		return SCRUB
	return _winter(&"under", GRASS_MARK)


func _hedge_dead() -> Array:
	if not _temperate(style):
		return PARK_TREES

	if Autumn.on and Autumn.bare_on and style == MatchConfig.Style.GRASS and impostor_drawn(style, &"a_bare"):
		return Autumn.BARE_HAND
	return [&"dead_tree", &"dead_tree_b", &"dead_tree_c", &"dead_tree_d", 
		&"dead_conifer", &"dead_conifer_b", &"snag"]



















const WINTER_TREES: = {


	&"line": [&"w_lime", &"w_lime", &"w_spruce", &"w_lime", &"w_spruce", &"w_lime", 
		&"w_lime", &"w_spruce", &"w_lime", &"w_spruce", &"w_lime", &"w_oak"], 
	&"street": [&"w_lime", &"w_lime", &"w_lime_s"], 
	&"yard": [&"w_lime_s", &"w_spruce_s", &"w_lime", &"w_spruce", &"w_lime_s", 
		&"w_orchard", &"w_spruce_s"], 
	&"edge": [&"w_spruce", &"w_lime", &"w_spruce", &"w_lime_s", &"w_spruce_s", &"w_lime", 
		&"w_spruce", &"w_lime_s", &"w_spruce", &"w_lime", &"w_spruce_s", &"w_oak"], 
	&"orchard": [&"w_orchard"], 
	&"grove": [&"w_spruce", &"w_spruce", &"w_spruce", &"w_lime", &"w_spruce_s"], 
	&"park": [&"w_lime", &"w_lime", &"w_spruce", &"w_oak", &"w_lime_s"], 
	&"lone": [&"w_oak"], 
	&"under": [&"w_shrub"], 
}



static var old_town_trees: = UserArgs.args.has("--oldtowntrees")




static func winter_pictures(style_v: int) -> bool:

	if style_v == MatchConfig.Style.GRASS:
		return Autumn.on and not no_impostors and not _imp_set("aoak").is_empty()
	return style_v == MatchConfig.Style.SNOW and not old_town_trees and not no_impostors\
	and not _imp_set("woak").is_empty()




func _winter(role: StringName, old: Array) -> Array:
	if not winter_pictures(style):
		return old


	var got: Array = []
	for id: StringName in (Autumn.TREES if style == MatchConfig.Style.GRASS else WINTER_TREES).get(role, []):
		if impostor_drawn(style, id):
			got.append(id)
	return got if not got.is_empty() else old





func _layer(palette: Array, n: int, road_keep: float, drift: bool) -> void :
	if n <= 0:
		return
	var half: float = _arena.half




	for i in n * 3:
		if _count(palette) >= n:
			break
		var p: = Vector3(_rng.randf_range( - half + 3.0, half - 3.0), 0.0, 
			_rng.randf_range( - half + 3.0, half - 3.0))
		if drift and _drift.get_noise_2d(p.x, p.z) * 0.5 + 0.5 < DRIFT_GATE:
			continue
		var id: StringName = palette[_rng.randi() % palette.size()]
		if not _free(p, id, road_keep):
			continue
		_put(id, p, _rng.randf_range(0.82, 1.22))




















func _parks() -> void :
	var plan = _arena.plan
	if plan == null or plan.parks.is_empty():
		return
	var grass: bool = _temperate(style)
	var trees: Array = _winter(&"park", GRASS_LONE) if grass else PARK_TREES
	var scrub: Array = _scrub_list()
	for rect: Rect2 in plan.parks:
		var area: float = rect.size.x * rect.size.y




		var clumps: = maxi(1, int(area / PARK_CLUMP_PER))
		for i in clumps:
			var c: = Vector3(
				_rng.randf_range(rect.position.x + 3.0, rect.end.x - 3.0), 0.0, 
				_rng.randf_range(rect.position.y + 3.0, rect.end.y - 3.0))
			for k in _rng.randi_range(3, 6):
				var a: = _rng.randf() * TAU
				var d: = _rng.randf_range(1.5, PARK_CLUMP_R)
				var p: = c + Vector3(cos(a) * d, 0.0, sin(a) * d)
				if not rect.grow(-2.0).has_point(Vector2(p.x, p.z)):
					continue
				var id: StringName = trees[_rng.randi() % trees.size()]




				if _park_free(p, PARK_TREE_APART):
					_put(id, p, _rng.randf_range(0.86, 1.24))

			if young_palms and not grass and style == MatchConfig.Style.DESERT:
				for k2 in _rng.randi_range(0, 2):
					var a2: = _rng.randf() * TAU
					var p2: = c + Vector3(cos(a2), 0.0, sin(a2)) * _rng.randf_range(1.0, PARK_CLUMP_R + 1.5)
					if rect.grow(-1.5).has_point(Vector2(p2.x, p2.z)) and _park_free(p2, PARK_YOUNG_APART)\
					and _young_free(p2):
						_put(&"young_palm", p2, _rng.randf_range(0.75, 1.1))
		for i in int(area / PARK_SCRUB_PER):
			var p: = Vector3(
				_rng.randf_range(rect.position.x + 1.5, rect.end.x - 1.5), 0.0, 
				_rng.randf_range(rect.position.y + 1.5, rect.end.y - 1.5))
			var id: StringName = scrub[_rng.randi() % scrub.size()]
			if _park_free(p, PARK_SCRUB_APART):
				_put(id, p, _rng.randf_range(0.8, 1.2))




































func _park_free(p: Vector3, apart: float) -> bool:
	var r: = Rect2(p.x - PARK_FIT * 0.5, p.z - PARK_FIT * 0.5, PARK_FIT, PARK_FIT)


	if not _arena.ground_free(r, 0.4, true):
		return false
	var plan = _arena.plan
	if plan != null and not plan.off_road(Vector2(p.x, p.z), PARK_PATH_KEEP):
		return false
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 7.0:
			return false
	if _solid(p, PARK_FIT * 0.5):
		return false
	return not _crowded(p, apart)




const PARK_FIT: = 1.8


const PARK_TREE_APART: = 5.4
const PARK_SCRUB_APART: = 2.2

const PARK_YOUNG_APART: = 3.2


const PARK_CLUMP_PER: = 115.0
const PARK_CLUMP_R: = 6.5
const PARK_SCRUB_PER: = 42.0


const PARK_PATH_KEEP: = 0.9





const PARK_TREES: = [&"elm", &"palm"]








func _groves(n: int) -> void :
	var plan = _arena.plan
	if plan == null or n <= 0:
		return
	var anchors: Array = plan.plots if plan.plots.size() > 0 else []
	if anchors.is_empty():
		return
	for i in n:
		for attempt in 14:
			var a = anchors[_rng.randi() % anchors.size()]
			var c: Vector2 = a.rect.get_center() if a.rect is Rect2 else Vector2.ZERO
			var away: = Vector2(cos(_rng.randf() * TAU), sin(_rng.randf() * TAU))
			var at: = c + away * _rng.randf_range(14.0, 34.0)
			if not _grove_at(Vector3(at.x, 0.0, at.y)):
				continue
			break









func _grove_at(centre: Vector3) -> bool:
	var lay: = _layers()
	var n: Vector2i = lay["grove_n"]
	var want: = _rng.randi_range(n.x, n.y)
	var spread: = 2.2 + float(want) * 0.55
	var got: = 0
	var phase: = _rng.randf() * TAU

	var id: StringName = &"oasis_palm"
	if _temperate(style):
		var grove: = _winter(&"grove", GRASS_GROVE)
		id = grove[_rng.randi() % grove.size()]
	for i in want:
		var a: = phase + TAU * float(i) / float(want) + _rng.randf_range(-0.35, 0.35)
		var r: = spread * _rng.randf_range(0.25, 1.0)
		var p: = centre + Vector3(cos(a) * r, 0.0, sin(a) * r)
		if not _free(p, id, ROAD_KEEP_BIG):
			continue
		_put(id, p, _rng.randf_range(0.8, 1.2))
		got += 1

	if young_palms and style == MatchConfig.Style.DESERT and got >= 2:
		var want_young: = _rng.randi_range(1, 3)
		for _t in 8:
			if want_young <= 0:
				break
			var a3: = _rng.randf() * TAU
			var r3: = spread * _rng.randf_range(0.6, 1.8)
			var q3: = centre + Vector3(cos(a3) * r3, 0.0, sin(a3) * r3)
			if _free(q3, &"young_palm", ROAD_KEEP) and _young_free(q3):
				_put(&"young_palm", q3, _rng.randf_range(0.75, 1.1))
				want_young -= 1


	if style == MatchConfig.Style.GRASS and got >= 2:
		var marks: = _mark_list()
		for j in _rng.randi_range(2, 5):
			var a2: = _rng.randf() * TAU
			var r2: = spread * _rng.randf_range(0.9, 1.7)
			var q: = centre + Vector3(cos(a2) * r2, 0.0, sin(a2) * r2)
			var bid: StringName = marks[_rng.randi() % marks.size()]
			if _free(q, bid, ROAD_KEEP):
				_put(bid, q, _rng.randf_range(0.75, 1.25))
	return got >= 2



const WOOD_PER: = 70000.0

const LINE_TREES: = [&"poplar", &"ash", &"linden", &"willow", &"poplar", &"young_lime"]








func _tree_lines() -> void :
	if no_impostors or _arena.plan == null:
		return
	for r in _arena.plan.roads:
		if not r.highway:
			continue
		var a3: = Vector3(r.a.x, 0.0, r.a.y)
		var b3: = Vector3(r.b.x, 0.0, r.b.y)
		var len: = a3.distance_to(b3)
		if len < 20.0:
			continue
		var dir: = (b3 - a3) / len
		var side_n: = Vector3( - dir.z, 0.0, dir.x)
		var off: = maxf(r.width * 0.5 + 4.5, ROAD_KEEP_BIG + 0.8)
		for side: float in [-1.0, 1.0]:
			if _rng.randf() < 0.35:
				continue
			var t: = _rng.randf_range(0.0, 12.0)
			var run_left: = 0
			var id: StringName = LINE_TREES[0]
			while t < len:
				if run_left <= 0:

					t += _rng.randf_range(10.0, 45.0)
					run_left = _rng.randi_range(3, 11)
					id = LINE_TREES[_rng.randi() % LINE_TREES.size()]
					continue
				var p: = a3 + dir * t + side_n * side * (off + _rng.randf_range(-0.6, 0.9))
				if _free(p, id, ROAD_KEEP_BIG):
					_put(id, p, _rng.randf_range(0.85, 1.15))
				run_left -= 1
				t += _rng.randf_range(8.0, 11.0)






func _woods(n: int) -> void :
	if no_impostors or n <= 0:
		return
	var half: float = _arena.half
	var towns: Array = _arena.plan.towns if _arena.plan != null else []
	var broad: = [&"ash", &"hornbeam", &"willow", &"young_lime", &"young_ash", &"birch"]
	var marks: = _mark_list()
	for i in n:
		var c: = Vector3.INF
		for attempt in 30:
			var p: = Vector3(_rng.randf_range( - half + 25.0, half - 25.0), 0.0, 
				_rng.randf_range( - half + 25.0, half - 25.0))
			if _arena.field != null and _arena.field.distance_at(p) < 26.0:
				continue
			var near_town: = false
			for tw: Vector3 in towns:
				if Vector2(p.x - tw.x, p.z - tw.z).length() < 70.0:
					near_town = true
					break
			if near_town or not _arena.dress_ok(p):
				continue
			c = p
			break
		if c == Vector3.INF:
			continue
		var radius: = _rng.randf_range(16.0, 28.0)
		var want: = _rng.randi_range(20, 40)
		var firs: = _rng.randf() < 0.4
		for k in want * 2:
			if want <= 0:
				break
			var a: = _rng.randf() * TAU
			var rr: = radius * sqrt(_rng.randf())
			var p2: = c + Vector3(cos(a) * rr * 1.25, 0.0, sin(a) * rr * 0.8)
			var id: StringName = broad[_rng.randi() % broad.size()]
			if firs and _rng.randf() < 0.35:
				id = &"poplar"
			if _free(p2, id, ROAD_KEEP_BIG):
				_put(id, p2, _rng.randf_range(0.8, 1.2))
				want -= 1
		for k in _rng.randi_range(8, 16):
			var a3: = _rng.randf() * TAU
			var r3: = radius * _rng.randf_range(0.5, 1.25)
			var q: = c + Vector3(cos(a3) * r3 * 1.25, 0.0, sin(a3) * r3 * 0.8)
			var bid: StringName = marks[_rng.randi() % marks.size()]
			if _free(q, bid, ROAD_KEEP):
				_put(bid, q, _rng.randf_range(0.8, 1.3))




const GRASS_CLUMPS: = [&"grass_low", &"grass_mid", &"grass_tall"]




const GRASS_CELL: = 1.0
const GRASS_ZONE_FREQ: = 1.0 / 42.0
const GRASS_WAVE_FREQ: = 1.0 / 11.0
const GRASS_GATHER_FREQ: = 1.0 / 3.6

const GRASS_BLOW: = 0.7
var _grass_zone: = FastNoiseLite.new()

var grass_ms: = 0

var _arena_seed: = 0
var _grass_wave: = FastNoiseLite.new()
var _grass_gather: = FastNoiseLite.new()





func _put_grass(id: StringName, p: Vector3, scale: float) -> void :
	var e: Dictionary = _cat()[id]
	var k: float = float(e["fit_m"]) / maxf((e["size"] as Vector3).y, 0.001) * scale
	if not _placed.has(id):
		var fresh: Array[Transform3D] = []
		_placed[id] = fresh
	_placed[id].append(Transform3D(Basis().scaled(Vector3(k, k, k)), p))





















func _tall_grass() -> void :
	if no_impostors or no_tall_grass or _imp_set("tallgrass").is_empty():
		return
	var t0: = Time.get_ticks_msec()
	var rng: = RandomNumberGenerator.new()
	rng.seed = _arena_seed ^ 27223
	_grass_zone.seed = _arena_seed ^ 27221
	_grass_zone.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_grass_zone.frequency = GRASS_ZONE_FREQ
	_grass_zone.fractal_octaves = 3
	_grass_wave.seed = _arena_seed ^ 7479
	_grass_wave.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_grass_wave.frequency = GRASS_WAVE_FREQ
	_grass_wave.fractal_octaves = 2
	_grass_gather.seed = _arena_seed ^ 11085
	_grass_gather.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_grass_gather.frequency = GRASS_GATHER_FREQ
	_grass_gather.fractal_octaves = 1
	var half: float = _arena.half
	var n: = int(floor(half * 2.0 / GRASS_CELL))
	var ranked: = GrassRank.texture() != null
	var fit_low: float = float(_cat()[&"grass_low"]["fit_m"])
	var fit_mid: float = float(_cat()[&"grass_mid"]["fit_m"])
	var fit_tall: float = float(_cat()[&"grass_tall"]["fit_m"])
	for ix in n:
		for iz in n:
			var p: = Vector3( - half + (float(ix) + rng.randf()) * GRASS_CELL, 0.0, 
				- half + (float(iz) + rng.randf()) * GRASS_CELL)


			var rank: = GrassRank.rank_at(p) if ranked\
			else smoothstep(-0.05, 0.4, _grass_zone.get_noise_2d(p.x, p.z))


			var ranked_h: = smoothstep(0.08, 0.6, rank)
			var keep: = 0.012
			var wave: = 0.5
			var gather: = 0.5
			if ranked_h > 0.0:
				wave = _grass_wave.get_noise_2d(p.x, p.z) * 0.5 + 0.5




				gather = _grass_gather.get_noise_2d(p.x, p.z) * 0.5 + 0.5
				keep += 0.95 * ranked_h * (0.5 + 0.5 * wave)\
				* (0.12 + 0.88 * smoothstep(0.4, 0.7, gather))
			if rng.randf() > keep:
				continue
			if _arena.field != null and _arena.field.distance_at(p) < 4.2:
				continue
			if not _arena.dress_ok(p) or _solid(p, 0.4):
				continue
			var h: = lerpf(0.4, 1.1, rank) * (0.8 + 0.4 * wave) * (0.8 + 0.4 * gather)\
			* rng.randf_range(0.85, 1.15)
			if h < 0.52:
				_put_grass(&"grass_low", p, h / fit_low)
			elif h > 1.08:
				_put_grass(&"grass_tall", p, h / fit_tall)
			else:
				_put_grass(&"grass_mid", p, h / fit_mid)
	grass_ms = Time.get_ticks_msec() - t0







func _wall_fringe() -> void :
	if no_impostors or no_tall_grass or _imp_set("tallgrass").is_empty():
		return


	var rng: = RandomNumberGenerator.new()
	rng.seed = _arena_seed ^ 16145
	for b in _arena.boxes:
		if typeof(b) != TYPE_DICTIONARY or bool(b.get("dead", false))\
		or not bool(b.get("dress", false)):
			continue
		var c: Vector3 = b["center"]
		var sz: Vector3 = b["size"]
		if sz.y < 0.5 or maxf(sz.x, sz.z) > 40.0:
			continue
		var hx: = sz.x * 0.5
		var hz: = sz.z * 0.5
		var perim: = 2.0 * (sz.x + sz.z)
		var steps: = maxi(3, int(perim / 1.3))
		for k in steps:
			if rng.randf() > 0.72:
				continue

			var t: = (float(k) + rng.randf()) / float(steps) * perim
			var q: = Vector3.ZERO
			var out_n: = Vector3.ZERO
			if t < sz.x:
				q = Vector3( - hx + t, 0.0, - hz)
				out_n = Vector3(0, 0, -1)
			elif t < sz.x + sz.z:
				q = Vector3(hx, 0.0, - hz + (t - sz.x))
				out_n = Vector3(1, 0, 0)
			elif t < 2.0 * sz.x + sz.z:
				q = Vector3(hx - (t - sz.x - sz.z), 0.0, hz)
				out_n = Vector3(0, 0, 1)
			else:
				q = Vector3( - hx, 0.0, hz - (t - 2.0 * sz.x - sz.z))
				out_n = Vector3(-1, 0, 0)
			var p: = Vector3(c.x, 0.0, c.z) + q + out_n * rng.randf_range(0.35, 1.3)
			if _arena.field != null and _arena.field.distance_at(p) < 3.6:
				continue
			if not _arena.dress_ok(p):
				continue
			var id: StringName = &"grass_low" if rng.randf() < 0.35 else &"grass_mid"
			_put_grass(id, p, rng.randf_range(0.7, 1.1))



const BALE_ROW_PER: = 9000.0









func _bales(n: int) -> void :
	if n <= 0 or _imp_set("bale").is_empty() or no_impostors:
		return
	var half: float = _arena.half
	for i in n:
		var c: = Vector3.INF
		for attempt in 20:
			var p: = Vector3(_rng.randf_range( - half + 15.0, half - 15.0), 0.0, 
				_rng.randf_range( - half + 15.0, half - 15.0))
			if _arena.field != null and _arena.field.distance_at(p) < 14.0:
				continue
			if not _arena.dress_ok(p):
				continue
			c = p
			break
		if c == Vector3.INF:
			continue
		var dir: = Vector3.RIGHT.rotated(Vector3.UP, _rng.randf() * TAU)
		var bend: = _rng.randf_range(-0.12, 0.12)
		var at: = c
		for k in _rng.randi_range(3, 8):
			var q: = at + Vector3(dir.z, 0.0, - dir.x) * _rng.randf_range(-1.5, 1.5)
			if _free(q, &"bale", ROAD_KEEP_BIG):
				var sc: = _rng.randf_range(0.92, 1.08)
				_put(&"bale", q, sc)
				_arena.add_box(q, Vector3(1.4 * sc, 1.45 * sc, 1.4 * sc), null, 
					{"dress": false, "slots": false, "sight": false})
			dir = dir.rotated(Vector3.UP, bend)
			at += dir * _rng.randf_range(5.0, 12.0)



const THICKET_PER: = 1000.0









func _thickets(n: int) -> void :
	var half: float = _arena.half
	var marks: = _mark_list()
	if marks.is_empty():
		return
	for i in n:
		var c: = Vector3.INF
		for attempt in 16:
			var p: = Vector3(_rng.randf_range( - half + 8.0, half - 8.0), 0.0, 
				_rng.randf_range( - half + 8.0, half - 8.0))
			var verge: = _rng.randf() < 0.66
			if verge and _arena.field != null:
				var d: float = _arena.field.distance_at(p)
				if d < 5.0 or d > 25.0:
					continue
			if not _arena.dress_ok(p):
				continue
			c = p
			break
		if c == Vector3.INF:
			continue
		var want: = _rng.randi_range(5, 14)
		var reach: = _rng.randf_range(4.0, 11.0)
		for k in want:
			var a: = _rng.randf() * TAU
			var r: = reach * sqrt(_rng.randf())
			var p2: = c + Vector3(cos(a) * r, 0.0, sin(a) * r)
			var id: StringName = marks[_rng.randi() % marks.size()]
			if not _free(p2, id, ROAD_KEEP):
				continue
			_put(id, p2, _rng.randf_range(0.7, 1.3))









func _bank_thickets() -> void :
	var w: WaterNet = _arena.water
	if w == null:
		return
	var marks: = _mark_list()
	if marks.is_empty():
		return
	var gather: = FastNoiseLite.new()
	gather.seed = _arena_seed ^ 15127
	gather.frequency = 0.035
	for r: WaterNet.River in w.rivers:
		var rg: = w.course_range(r)
		var i: = rg.x
		while i < rg.y:
			var c: Vector2 = r.pts[i]
			var side: Vector2 = r.dir[i].orthogonal()
			if absf(c.x) > _arena.half - 4.0 or absf(c.y) > _arena.half - 4.0:
				i += 2
				continue
			for s: float in [-1.0, 1.0]:
				var q: = c + side * s * (r.hw[i] + 3.0)
				var clump: = smoothstep(-0.25, 0.45, gather.get_noise_2d(q.x, q.y))
				if _rng.randf() > 0.32 + 0.68 * clump:
					continue
				var hw: = w.half_width_at(c, r.hw[i], - s)
				for k in _rng.randi_range(2, 3 + int(clump * 5.0)):
					var off: = _rng.randf_range(0.2, WaterNet.BANK_RUN + 2.6)
					var p2: Vector2 = c + side * s * (hw + off)\
					+ r.dir[i] * _rng.randf_range( - WaterNet.STEP * 1.2, WaterNet.STEP * 1.2)
					if w.edge_at(p2) < 0.3:
						continue
					var id: StringName = marks[_rng.randi() % marks.size()]
					var p3: = Vector3(p2.x, w.ground_y(p2), p2.y)
					if not _bank_free(p3, id):
						continue
					_put(id, p3, _rng.randf_range(0.75, 1.4))



				if clump > 0.45 and _rng.randf() < 0.22:
					var tq: Vector2 = c + side * s * (hw + WaterNet.HOLE_PAD
						+ _rng.randf_range(0.8, 4.5))
					var tid: StringName = GRASS_GROVE[_rng.randi() % GRASS_GROVE.size()]\
					if _temperate(style) else &"birch"
					if _cat().has(tid) and w.edge_at(tq) > WaterNet.HOLE_PAD\
					and _free(Vector3(tq.x, 0.0, tq.y), tid, ROAD_KEEP):
						_put(tid, Vector3(tq.x, 0.0, tq.y), _rng.randf_range(0.8, 1.15))
			i += 1




func _bank_free(p: Vector3, id: StringName) -> bool:
	if not _arena.dress_ok(p):
		return false
	var w: = _spread(id)
	for b in _arena.bridges:
		if is_instance_valid(b) and b.on_bridge(p):
			return false
	if _arena.field != null and _arena.field.distance_at(p) < ROAD_KEEP:
		return false
	if _solid(p, w * 0.5):
		return false
	return not _crowded(p, w * 0.8)


func _lone_trees(n: int) -> void :
	var half: float = _arena.half
	var grass: bool = _temperate(style)
	for i in n:
		for attempt in 20:
			var p: = Vector3(_rng.randf_range( - half + 6.0, half - 6.0), 0.0, 
				_rng.randf_range( - half + 6.0, half - 6.0))

			if not _near_structure(p, 26.0):
				continue
			var lone: = _winter(&"yard", GRASS_LONE)
			var id: StringName = lone[_rng.randi() % lone.size()]\
			if grass else &"elm"
			if not _free(p, id, ROAD_KEEP_BIG):
				continue
			_put(id, p, _rng.randf_range(0.85, 1.15))
			break







func _free(p: Vector3, id: StringName, road_keep: float) -> bool:


	if not _arena.dress_ok(p):
		return false
	var w: = _spread(id)
	var r: = Rect2(p.x - w * 0.5, p.z - w * 0.5, w, w)
	if not _arena.ground_free(r, 0.6):
		return false
	if _arena.field != null and _arena.field.distance_at(p) < road_keep:
		return false
	for f in _arena.flags:
		if Vector2(p.x - f.x, p.z - f.z).length() < 7.0:
			return false


	if _solid(p, w * 0.5):
		return false



	return not _crowded(p, w)













const CELL: = 2.0

var _box_n: = 0
var _solid_grid: = {}
var _plant_grid: = {}



func _bake_solids() -> void :
	_solid_grid.clear()
	_box_n = _arena.boxes.size()
	for bi in _arena.boxes.size():
		var b: Dictionary = _arena.boxes[bi]
		if bool(b.get("dead", false)) or twin_skip.has(bi):
			continue
		var c: Vector3 = b.center
		var s: Vector3 = b.size
		var x0: = int(floor((c.x - s.x * 0.5) / CELL))
		var x1: = int(floor((c.x + s.x * 0.5) / CELL))
		var z0: = int(floor((c.z - s.z * 0.5) / CELL))
		var z1: = int(floor((c.z + s.z * 0.5) / CELL))
		for x in range(x0, x1 + 1):
			for z in range(z0, z1 + 1):
				_solid_grid[Vector2i(x, z)] = true




	for br in _arena.bridges:
		if not is_instance_valid(br):
			continue
		var reach: float = br.ramp_end() + 1.0
		var wide: float = br.deck_w * 0.5 + 1.2
		var t: = - reach
		while t <= reach:
			var o: = - wide
			while o <= wide:
				var q: Vector3 = br.origin + br.ax * t + br.sd * o
				_solid_grid[Vector2i(int(floor(q.x / CELL)), int(floor(q.z / CELL)))] = true
				o += CELL * 0.5
			t += CELL * 0.5


func _solid(p: Vector3, pad: float) -> bool:
	var reach: = pad + 0.4
	var x0: = int(floor((p.x - reach) / CELL))
	var x1: = int(floor((p.x + reach) / CELL))
	var z0: = int(floor((p.z - reach) / CELL))
	var z1: = int(floor((p.z + reach) / CELL))
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			if _solid_grid.has(Vector2i(x, z)):
				return true
	return false





func _crowded(p: Vector3, w: float) -> bool:


	var reach: = w * 0.55 + 3.0
	var x0: = int(floor((p.x - reach) / CELL))
	var x1: = int(floor((p.x + reach) / CELL))
	var z0: = int(floor((p.z - reach) / CELL))
	var z1: = int(floor((p.z + reach) / CELL))
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var cell: Variant = _plant_grid.get(Vector2i(x, z))
			if cell == null:
				continue
			for q: Vector3 in cell:

				if Vector2(p.x - q.x, p.z - q.z).length() < (w + q.y) * 0.55:
					return true
	return false





func planted_near(p: Vector3, within: float) -> bool:
	return _crowded_within(p, within)


func _crowded_within(p: Vector3, within: float) -> bool:
	var x0: = int(floor((p.x - within) / CELL))
	var x1: = int(floor((p.x + within) / CELL))
	var z0: = int(floor((p.z - within) / CELL))
	var z1: = int(floor((p.z + within) / CELL))
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var cell: Variant = _plant_grid.get(Vector2i(x, z))
			if cell == null:
				continue
			for q: Vector3 in cell:
				if Vector2(p.x - q.x, p.z - q.z).length() < within + q.y * 0.5:
					return true
	return false


func _mark(p: Vector3, w: float) -> void :
	var key: = Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))
	if not _plant_grid.has(key):
		_plant_grid[key] = []
	_plant_grid[key].append(Vector3(p.x, w, p.z))





func _spread(id: StringName) -> float:
	var e: Dictionary = _cat()[id]
	var s: Vector3 = e["size"]
	var k: float = float(e["fit_m"]) / maxf(s.y, 0.001)
	var w: = maxf(s.x, s.z) * k
	return w * 0.42 if e.has("trunk") else w * 0.85


func _put(id_in: StringName, p: Vector3, scale: float, shape: = Vector3.ONE) -> void :

	var id: = Autumn.species_at(id_in, p) if Autumn.on and style == MatchConfig.Style.GRASS else id_in

	if _cat()[id].has("kind"):
		id = _palm_pick(str(_cat()[id]["kind"]), p)
	var e: Dictionary = _cat()[id]
	var s: Vector3 = e["size"]
	var k: float = float(e["fit_m"]) / maxf(s.y, 0.001) * scale



	var b: = Basis(Vector3.UP, _rng.randf() * TAU)
	if not e.has("trunk"):
		b = b * Basis(Vector3(1, 0, 0), _rng.randf_range(-0.05, 0.05))\
		* Basis(Vector3(0, 0, 1), _rng.randf_range(-0.05, 0.05))
	elif e.has("lean"):


		var hl: = absi(hash([roundi(p.x * 8.0), roundi(p.z * 8.0), 7849]))
		var lean: = deg_to_rad(float(e["lean"])) * sqrt(float(hl & 65535) / 65536.0)
		b = Basis(Vector3.RIGHT.rotated(Vector3.UP, float((hl >> 16) & 1023) / 1024.0 * TAU), lean) * b




	b = b.scaled(Vector3(k * shape.x, k * shape.y, k * shape.z))
	if not _placed.has(id):
		var fresh: Array[Transform3D] = []
		_placed[id] = fresh
	_placed[id].append(Transform3D(b, p - Vector3(0.0, 0.02, 0.0)))
	_mark(p, _spread(id))

	if e.has("foot"):
		_palm_foot(p, float(e["foot"]) * scale)

	if e.has("trunk") and render_only:
		trees += 1
	elif e.has("trunk"):
		trees += 1
		var t: Vector2 = e["trunk"]
		var girth: = 1.0 if e.get("girth", false) else scale
		var trunk: = Vector3(t.x * 2.0 * girth, t.y * scale, t.x * 2.0 * girth)




		var opts: = {"dress": false, "slots": false, "sight": false}


		var shared: = _hedging or bool(e.get("shared", false))
		if shared:
			opts["body"] = false



		var big: = tree_cover and t.x * girth >= BIG_TRUNK_R
		if big:
			opts["slots"] = true
		var box_id: int = _arena.add_box(p, trunk, null, opts)
		if big and box_id >= 0:
			_arena.boxes[box_id]["tree"] = true

		if box_id >= 0:
			_arena.boxes[box_id]["tree_box"] = true




		var entry: = {
			"id": id, "index": _placed[id].size() - 1, "box": box_id, 
			"at": p, "down": false, 
		}
		if shared and box_id >= 0:
			entry["shape"] = _trunk_shape(p, trunk)




			_arena.boxes[box_id]["shape"] = entry["shape"]
		_standing.append(entry)
	elif id in CACTUS or id in GRASS_MARK or id in SNOW_MARK:
		cacti += 1
	else:
		scrub += 1




const PALM_SINGLES: = [&"date_palm_a", &"date_palm_b", &"date_palm_c", &"date_palm_d"]
const PALM_CLUMPS: = [&"date_palm_e", &"date_palm_f", &"date_palm_g"]
const PALM_YOUNG: = [&"date_palm_young_a", &"date_palm_young_b", &"date_palm_young_c"]

const PALM_CLUMP_SHARE: = 0.3

var palms_dealt: = {}






func _palm_pick(kind: String, p: Vector3) -> StringName:
	palms_dealt[kind] = int(palms_dealt.get(kind, 0)) + 1
	var cell: = Vector2i(floori(p.x / RENDER_CHUNK_M), floori(p.z / RENDER_CHUNK_M))
	var ch: = absi(hash([cell.x, cell.y, 55934]))
	var here: = absi(hash([roundi(p.x * 8.0), roundi(p.z * 8.0), 39454]))
	if kind == "young":
		var skip: = ch % PALM_YOUNG.size()
		var k: = (skip + 1 + (here >> 16) % (PALM_YOUNG.size() - 1)) % PALM_YOUNG.size()
		return PALM_YOUNG[k]
	if kind == "oasis" and float(here & 65535) / 65536.0 < PALM_CLUMP_SHARE:
		return PALM_CLUMPS[(ch >> 12) % PALM_CLUMPS.size()]
	var a: = ch % PALM_SINGLES.size()
	var b: = (a + 1 + (ch >> 4) % (PALM_SINGLES.size() - 1)) % PALM_SINGLES.size()
	return PALM_SINGLES[a if (here >> 16) % 2 == 0 else b]





const FOOT_SINK: = 0.03
var palm_feet: = 0


func _palm_foot(p: Vector3, size: float) -> void :
	var hf: = absi(hash([roundi(p.x * 8.0), roundi(p.z * 8.0), 61447]))
	var k: = size * (0.85 + 0.3 * float(hf & 65535) / 65536.0)
	var b: = Basis(Vector3.UP, float((hf >> 16) & 1023) / 1024.0 * TAU).scaled(Vector3(k, sqrt(k), k))
	if not _placed.has(&"palm_foot"):
		var fresh: Array[Transform3D] = []
		_placed[&"palm_foot"] = fresh
	_placed[&"palm_foot"].append(Transform3D(b, Vector3(p.x, p.y - FOOT_SINK, p.z)))
	palm_feet += 1





const BIG_TRUNK_R: = 0.23

static var tree_cover: = not UserArgs.args.has("--notreecover")










const TRUNK_CHUNK: = 64.0

var _hedging: = false
var _trunk_bodies: = {}


func _trunk_shape(p: Vector3, size: Vector3) -> CollisionShape3D:
	var key: = Vector2i(floori(p.x / TRUNK_CHUNK), floori(p.z / TRUNK_CHUNK))
	var body: StaticBody3D = _trunk_bodies.get(key)
	if body == null:
		body = StaticBody3D.new()
		body.name = "Trunks_%d_%d" % [key.x, key.y]
		body.collision_layer = 1
		body.collision_mask = 0
		add_child(body)
		_trunk_bodies[key] = body
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = p + Vector3(0.0, size.y * 0.5, 0.0)
	body.add_child(cs)
	return cs






func _near_structure(p: Vector3, within: float) -> bool:
	for i in _box_n:
		var b: Dictionary = _arena.boxes[i]
		if bool(b.get("dead", false)) or twin_skip.has(i):
			continue
		var s: Vector3 = b.size
		if s.y < 1.8:
			continue
		var c: Vector3 = b.center
		if Vector2(p.x - c.x, p.z - c.z).length() < within:
			return true
	return false


func _count(palette: Array) -> int:
	var n: = 0
	for id in palette:
		if _placed.has(id):
			n += _placed[id].size()
	return n




const STRIDE: = 16


func _build_multimesh(id: StringName) -> void :
	var rows: Array = _placed[id]
	if rows.is_empty():
		return



	var imp: = _impostor_mesh(id)
	var mesh: Mesh = imp
	if imp == null:
		mesh = load(str(_cat()[id].get("dir", _dir())) + str(_cat()[id]["file"])) as Mesh
	else:
		_imp_ids[id] = true
	if mesh == null:
		push_warning("terrain prop missing: %s" % _cat()[id]["file"])
		return
	if imp == null:
		mesh = _winterise(mesh)



	if imp != null:
		pass
	elif _cat()[id].has("tint"):
		mesh = _take_tint(mesh, _cat()[id])


	elif FOLIAGE_GRADE.has(style) and not (id in GRASS_SCRUB):
		mesh = _take_tint(mesh, FOLIAGE_GRADE[style])


	var flex: = TreeBlast.flex_of(id) if imp == null else 0.0



	if imp != null and TreeBlast.flex_of(id) > 0.0:
		var isz: Vector3 = _cat()[id]["size"]
		_sway[id] = Vector2(isz.y, 0.45 * minf(isz.x, isz.z) / maxf(isz.y, 0.001))
	if flex > 0.0:
		var swayed: = TreeBlast.swayed(mesh, flex)
		if swayed != mesh:
			mesh = swayed
			var sz: Vector3 = _cat()[id]["size"]
			_sway[id] = Vector2(mesh.get_aabb().end.y, 
				0.45 * minf(sz.x, sz.z) / maxf(sz.y, 0.001))




	var fronds: = bool(_cat()[id].get("far_fronds", false)) and not old_palm_far
	if imp == null and far_level and (float(_cat()[id]["fit_m"]) >= FAR_MIN_FIT or fronds):
		var far_mesh: = _with_far_level(mesh, 
			str(_cat()[id].get("dir", _dir())) + str(_cat()[id]["file"]), fronds)
		if far_mesh != mesh:
			_src_mesh[id] = mesh
			mesh = far_mesh
			_far_ids[id] = true

	var buf: = PackedFloat32Array()


	var tint: Color = _cat()[id].get("tint", Color.WHITE)
	if imp != null:


		tint = impostor_tint(style)



	var layers: = _row_layers(id, rows) if imp != null else PackedInt32Array()

	var lit_layers: Array = []
	var bare: = false
	if not layers.is_empty():
		var lit_frame: Dictionary = _imp_set(str(imp_spec(style, id)[0]))["frame"]
		if bool(lit_frame.get("lit", false)):
			lit_layers = lit_frame["layers"]

		bare = Autumn.BARE_SETS.has(str(imp_spec(style, id)[0]))
	for i in rows.size():
		var row_tint: = tint
		if not lit_layers.is_empty() and not bare:
			row_tint = tint * Autumn.tone_of((rows[i] as Transform3D).origin, 
				bool((lit_layers[layers[i]] as Dictionary).get("green", false)))
		_append(buf, rows[i], row_tint, (float(layers[i]) + 0.5) / LAYER_ALPHA
			if not layers.is_empty() else 1.0)
	if not layers.is_empty():
		_layer_of[id] = layers

	if not lit_layers.is_empty() and not old_near_tone:
		var tones: = PackedColorArray()
		tones.resize(rows.size())
		for i in rows.size():
			tones[i] = Color(buf[i * 16 + 12], buf[i * 16 + 13], buf[i * 16 + 14])
		_tone_of[id] = tones
	_chunk_rows(id, rows, mesh, buf)






const LAYER_ALPHA: = 64.0

var _layer_of: = {}




var _tone_of: = {}

static var old_near_tone: = UserArgs.args.has("--oldneartone")


var _foot_link: = {}

var _foot_ids: = {}

var _foot_tris: = {}





func _row_layers(id: StringName, rows: Array) -> PackedInt32Array:
	var out: = PackedInt32Array()
	if not IMPOSTOR.has(style):
		return out
	var spec: Array = imp_spec(style, id)
	if spec.is_empty():
		return out



	var look: Dictionary = _look_of(str(spec[0]))
	if float(look.get("layer_alpha", 0.0)) <= 0.0:
		return out
	var set_: Dictionary = _imp_set(str(spec[0]))
	if set_.is_empty():
		return out
	var n_layers: int = (set_["frame"]["layers"] as Array).size()
	var first: int = mini(int(spec[1]), n_layers - 1)
	var count: int = clampi(int(spec[2]), 1, n_layers - first) if int(spec[2]) > 0\
	else n_layers - first


	var turned: = PackedInt32Array()
	var green: = PackedInt32Array()
	if bool(set_["frame"].get("lit", false)):
		for i in range(first, first + count):
			var L: Dictionary = set_["frame"]["layers"][i]
			if int(L.get("view", 0)) == 0:
				if bool(L.get("green", false)):
					green.append(i)
				else:
					turned.append(i)
		if turned.is_empty():
			turned = green
		for t: Transform3D in rows:
			var o2: = t.origin
			var h2: = absi(hash(Vector2i(roundi(o2.x * 16.0) + 9137, roundi(o2.z * 16.0) - 4421)))
			var hand: = turned
			if not green.is_empty() and float(h2 % 1024) / 1024.0 < Autumn.green_at(o2):
				hand = green
			out.append(hand[(h2 >> 10) % hand.size()])
		return out
	for t: Transform3D in rows:
		var o: = t.origin
		var h: = absi(hash(Vector2i(roundi(o.x * 16.0) + 9137, roundi(o.z * 16.0) - 4421)))
		out.append(first + h % count)
	return out










func _build_feet() -> void :
	_foot_link.clear()
	_foot_ids.clear()
	for id: StringName in _layer_of:
		var spec: Array = imp_spec(style, id)
		var set_name: = str(spec[0])
		var set_: Dictionary = _imp_set(set_name)
		var layers: Array = set_["frame"]["layers"]
		var look: Dictionary = IMPOSTOR_LOOK.get(set_name, {})
		var e: Dictionary = _cat()[id]
		var src_h: float = float((e["size"] as Vector3).y)
		var true_fit: = float(e["fit_m"]) if bool(e.get("true_size", false)) else 0.0
		var rows: Array = _placed[id]
		var lay: PackedInt32Array = _layer_of[id]
		var by_foot: = {}
		var link: Array = []
		link.resize(rows.size())
		for i in rows.size():
			var L: Dictionary = layers[lay[i]]
			var foot: Dictionary = L.get("foot", {})
			if foot.is_empty():
				continue
			var key: = "%s|%s" % [str(foot["glb"]), str(foot["node"])]
			var t: Transform3D = rows[i]
			var s: = t.basis.y.length()

			var k: = s * src_h / true_fit if true_fit > 0.0\
			else s * src_h * float(look.get("scale", 1.0)) / maxf(float(L["height"]), 0.1)
			var b: = Basis(Vector3.UP, float(int(L.get("turn", 0))) * PI * 0.5).scaled(Vector3.ONE * k)
			if not by_foot.has(key):
				by_foot[key] = {"rows": [], "orig": PackedInt32Array(), "foot": foot, "set": set_name, 
					"h": float(L["height"])}
			(by_foot[key]["rows"] as Array).append(Transform3D(b, t.origin))
			var ix: PackedInt32Array = by_foot[key]["orig"]
			ix.append(i)
			by_foot[key]["orig"] = ix
		var n: = 0
		for key: String in by_foot:
			var d: Dictionary = by_foot[key]
			var mesh: = _foot_mesh(str(d["set"]), d["foot"], TreeBlast.flex_of(id), float(d["h"]))
			if mesh == null:
				continue
			var fid: = StringName("%s|foot%d" % [id, n])
			n += 1
			_foot_ids[fid] = true
			var frows: Array = d["rows"]
			_placed[fid] = frows
			var buf: = PackedFloat32Array()
			for t: Transform3D in frows:
				_append(buf, t)
			_chunk_rows(fid, frows, mesh, buf)
			var ft: = 0
			for si in mesh.get_surface_count():
				ft += mesh.surface_get_array_index_len(si) / 3 if mesh.surface_get_array_index_len(si) > 0\
				else mesh.surface_get_array_len(si) / 3
			_foot_tris[fid] = ft
			var orig: PackedInt32Array = d["orig"]
			for j in orig.size():
				link[orig[j]] = [fid, j]
		_foot_link[id] = link














var _near_root: Node3D = null

var _near_of: = {}
var _near: = false
var near_count: = 0
static var near_force: = 1 if UserArgs.args.has("--near3d")\
else (-1 if UserArgs.args.has("--nonear3d") else 0)



static var near_quality: = true

var _near_tried: = false


func _build_near() -> void :
	_near_of.clear()
	near_count = 0
	if near_force < 0 or render_only or (near_force == 0 and not near_quality):
		return
	_near_tried = true
	for id: StringName in _layer_of:
		var spec: Array = imp_spec(style, id)
		var set_name: = str(spec[0])

		if Autumn.on and Autumn.NO_NEAR.has(set_name):
			continue
		var set_: Dictionary = _imp_set(set_name)
		var layers: Array = set_["frame"]["layers"]
		var look: Dictionary = IMPOSTOR_LOOK.get(set_name, {})
		var e: Dictionary = _cat()[id]
		var src_h: float = float((e["size"] as Vector3).y)
		var true_fit: = float(e["fit_m"]) if bool(e.get("true_size", false)) else 0.0
		var rows: Array = _placed[id]
		var lay: PackedInt32Array = _layer_of[id]
		var tones: PackedColorArray = _tone_of.get(id, PackedColorArray())
		var nodes: Array = []
		nodes.resize(rows.size())
		var flex: = TreeBlast.flex_of(id)
		var lost: = ""
		for i in rows.size():
			var L: Dictionary = layers[lay[i]]
			var nd: Dictionary = L.get("near", {})
			if nd.is_empty():
				continue
			var mesh: = _near_mesh(set_name, nd, flex, float(L["height"]))
			if mesh == null:
				lost = "%s in %s" % [str(nd.get("node", "")), str(nd.get("glb", ""))]
				continue
			if _near_root == null:
				_near_root = Node3D.new()
				_near_root.name = "NearTrees"
				_near_root.visible = false
				add_child(_near_root)
			var t: Transform3D = rows[i]
			var sc: = t.basis.y.length()
			var k: = sc * src_h / true_fit if true_fit > 0.0\
			else sc * src_h * float(look.get("scale", 1.0)) / maxf(float(L["height"]), 0.1)
			var mi: = MeshInstance3D.new()
			mi.mesh = mesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			mi.transform = Transform3D(Basis(Vector3.UP, float(int(L.get("turn", 0))) * PI * 0.5)
				.scaled(Vector3.ONE * k), t.origin)


			mi.extra_cull_margin = 2.0
			if i < tones.size():
				mi.set_instance_shader_parameter(&"near_tone", tones[i])


			mi.visible = not ((_gone.get(id, {}) as Dictionary).has(i)
				or (_culled.get(id, {}) as Dictionary).has(i))
			_near_root.add_child(mi)
			nodes[i] = mi
			near_count += 1


			if CampaignBuild.timing and near_count % 48 == 0:
				await CampaignBuild.point(&"plant_near")





		if lost != "":
			push_warning("[trees] %s: a near copy did not load (%s); its pictures stand close in. Import the project." % [String(id), lost])
			for n in nodes:
				if n != null:
					(n as Node).queue_free()
					near_count -= 1
		elif nodes.any( func(n) -> bool: return n != null):
			_near_of[id] = nodes






func near_quality_changed() -> void :
	if near_force != 0 or render_only or not winter_pictures(style):
		return
	if near_quality and _near_root == null and not _near_tried:
		_build_near()
	elif not near_quality and _near_root != null:
		for key: String in _blast_swapped.keys():
			var e: Dictionary = _blast_swapped[key]
			_blast_swapped.erase(key)
			if is_instance_valid(e.node):
				(e.node as Node).queue_free()
			if not _restore_original(e.id, int(e.index)):
				_dirty[e.id] = false
		set_near(false)
		_near_root.queue_free()
		_near_root = null
		_near_of.clear()
		near_count = 0
		_near = false
		_near_tried = false

	_build_fall()




func set_near(on: bool) -> void :
	if near_force != 0:
		on = near_force > 0
	if on == _near or _near_root == null:
		_near = on and _near_root != null
		return
	_near = on
	felled_light.set_near(on)
	_near_root.visible = on
	var mode: = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if on\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for id: StringName in _near_of:
		for c: PlantChunk in _nodes.get(id, []):
			if is_instance_valid(c.node):
				c.node.cast_shadow = mode



func _near_show(id: StringName, index: int, on: bool) -> void :
	var nodes: Array = _near_of.get(id, [])
	if index < 0 or index >= nodes.size():
		return
	var mi = nodes[index]
	if mi != null and is_instance_valid(mi):
		(mi as Node3D).visible = on


static var _near_cache: = {}
const NEAR_SHADER: = "res://shaders/tree_near.gdshader"







static func release_caches() -> void :
	for k in _glb_cache.keys():
		var r = _glb_cache[k]
		if r != null and is_instance_valid(r) and r is Node:
			(r as Node).free()
	_glb_cache.clear()
	_near_cache.clear()
	_fall_cache.clear()
	_foot_cache.clear()







static func warm_near(map_style: int) -> int:
	if not IMPOSTOR.has(map_style) or no_impostors:
		return 0
	var made: = 0
	for id: StringName in IMPOSTOR[map_style]:
		var spec: Array = imp_spec(map_style, id)
		var set_name: = str(spec[0])
		if Autumn.NO_NEAR.has(set_name):
			continue
		var set_: Dictionary = _imp_set(set_name)
		if set_.is_empty():
			continue
		var layers: Array = set_["frame"]["layers"]
		var first: int = mini(int(spec[1]), layers.size() - 1)
		var count: int = clampi(int(spec[2]), 1, layers.size() - first) if int(spec[2]) > 0\
		else layers.size() - first
		var flex: = TreeBlast.flex_of(id)
		for li in range(first, first + count):
			var L: Dictionary = layers[li]
			var nd: Dictionary = L.get("near", {})
			if nd.is_empty():
				continue
			var key: = "%s|%s|%s|%.2f" % [set_name, str(nd.get("glb", "")), str(nd.get("node", "")), flex]
			if _near_cache.has(key):
				continue
			_near_mesh(set_name, nd, flex, float(L["height"]))
			made += 1
	return made







static var _town_held: = {}


static func warm_town(map_style: int) -> int:
	var tp: = TerrainProps.new()
	tp.style = map_style
	var made: = 0
	var cat: = tp._cat()
	var pics: Dictionary = IMPOSTOR.get(map_style, {})
	for id: StringName in GARDEN_SCRUB + EDGE_TREES + STREET_TREES + ORCHARD_TREES + GRASS_GROVE\
	+ GRASS_LONE + PARK_TREES:
		if not cat.has(id) or pics.has(id):
			continue
		var e: Dictionary = cat[id]
		if not e.has("file"):
			continue
		var path: = str(e.get("dir", tp._dir())) + str(e["file"])


		if not _town_held.has(path) and ResourceLoader.exists(path):
			_town_held[path] = load(path)
			made += 1
		if far_level and float(e.get("fit_m", 0.0)) >= FAR_MIN_FIT and not _far_cache.has(path)\
		and not e.has("kind"):
			tp._far_plan(path)
			made += 1

		if far_level and e.has("kind"):
			for pid: StringName in PALM_SINGLES + PALM_CLUMPS + PALM_YOUNG:
				var pe: Dictionary = cat.get(pid, {})
				if pe.is_empty():
					continue
				var pp: = str(pe.get("dir", tp._dir())) + str(pe["file"])
				if not _far_cache.has(pp + ("" if old_palm_far else "|fronds")):
					tp._far_plan(pp, true)
					made += 1
	for role: StringName in [&"yard", &"street", &"edge", &"orchard", &"grove", &"park", &"under", &"lone"]:
		for id: StringName in (Autumn.TREES if map_style == MatchConfig.Style.GRASS else WINTER_TREES).get(role, []):
			var spec: Array = pics.get(id, [])
			if not spec.is_empty() and not _imp_sets.has(str(spec[0])):
				_imp_set(str(spec[0]))
				made += 1
	tp.free()
	return made




static func _near_mesh(set_name: String, nd: Dictionary, flex: float, height: float) -> ArrayMesh:
	var key: = "%s|%s|%s|%.2f" % [set_name, str(nd.get("glb", "")), str(nd.get("node", "")), flex]
	if _near_cache.has(key):
		return _near_cache[key]
	var out: ArrayMesh = null
	var src: = _copy_source(set_name, nd)
	if src != null:
		out = ArrayMesh.new()
		for si in src.get_surface_count():
			out.add_surface_from_arrays(src.surface_get_primitive_type(si), 
				MeshRead.arrays(src, si), [], {}, _custom_flags(src, si))
			out.surface_set_material(si, _near_material(set_name, 
				src.surface_get_material(si) as BaseMaterial3D, flex, height, _green_copy(nd)))
	_near_cache[key] = out
	return out




static func _copy_source(set_name: String, nd: Dictionary) -> ArrayMesh:
	var dir: String = IMPOSTOR_DIR
	for dd: String in IMPOSTOR_DIRS:
		if FileAccess.file_exists(dd + set_name + ".json"):
			dir = dd
	var path: = dir + str(nd.get("glb", ""))
	var root: Node = _glb_cache.get(path)
	if root == null and ResourceLoader.exists(path):
		var ps: = load(path) as PackedScene
		if ps != null:
			root = ps.instantiate()
			_glb_cache[path] = root
	if root == null:
		return null



	var node: = root.find_child(str(nd.get("node", "")).validate_node_name(), true, false)\
	as MeshInstance3D
	return node.mesh as ArrayMesh if node != null and node.mesh is ArrayMesh else null




static func _green_copy(nd: Dictionary) -> bool:
	return str(nd.get("glb", "")).contains("_g_")


static func _near_material(set_name: String, sm: BaseMaterial3D, flex: float, 
		height: float, green: = false) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = load(NEAR_SHADER)
	var leaf: = false
	if sm != null:
		m.set_shader_parameter("near_albedo", sm.albedo_texture)
		m.set_shader_parameter("near_col", sm.albedo_color)
		m.set_shader_parameter("near_normal", sm.normal_texture)
		m.set_shader_parameter("near_has_normal", 1.0 if sm.normal_texture != null else 0.0)
		leaf = sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED\
		or String(sm.resource_name).begins_with("x_leaf")
	m.set_shader_parameter("near_cut", 0.5 if leaf else 0.0)
	if Autumn.on and leaf:
		var ng: Vector2 = Autumn.near_grade(set_name, green)
		m.set_shader_parameter("near_sat", ng.x)
		m.set_shader_parameter("near_val", ng.y)


	var nl: Dictionary = _look_of(set_name)
	m.set_shader_parameter("near_back", maxf(0.45, float(nl.get("back", 0.0))) if leaf else 0.0)
	m.set_shader_parameter("near_up", float(nl.get("up", 0.0)) if leaf else 0.0)
	m.set_shader_parameter("near_flex", flex)
	m.set_shader_parameter("near_height", height)

	m.set_shader_parameter("near_plane", 0.0 if old_imp_shadow
		else float(nl.get("plane", 0.0)))
	return m





static var cam_turn: = 0.0


func _canopy_turn_now() -> float:
	return cam_turn

















static var _fall_cache: = {}

var felled_light: = FelledLight.new()
static var old_felled: = UserArgs.args.has("--oldfelledflat")



func _fall_copy_kind() -> String:
	return "near" if near_force > 0 or (near_force == 0 and near_quality) else "fall"


func _fall_mesh(id: StringName, index: int, basis: Basis, want_kind: = "") -> Dictionary:
	if not _layer_of.has(id):
		return {}


	if old_felled and (near_force < 0 or (near_force == 0 and not near_quality)):
		return {}
	var lay: PackedInt32Array = _layer_of[id]
	if index < 0 or index >= lay.size():
		return {}
	var spec: Array = imp_spec(style, id)
	var set_name: = str(spec[0])
	var layers: Array = _imp_set(set_name)["frame"]["layers"]
	var L: Dictionary = layers[lay[index]]
	var kind: = want_kind if want_kind != "" else ("near" if old_felled else _fall_copy_kind())
	var nd: Dictionary = L.get(kind, {})
	if nd.is_empty():
		return {}
	var e: Dictionary = _cat()[id]
	var look: Dictionary = IMPOSTOR_LOOK.get(set_name, {})
	var src_h: float = float((e["size"] as Vector3).y)
	var true_fit: = float(e["fit_m"]) if bool(e.get("true_size", false)) else 0.0
	var sc: = basis.y.length()
	var k: = sc * src_h / true_fit if true_fit > 0.0\
	else sc * src_h * float(look.get("scale", 1.0)) / maxf(float(L["height"]), 0.1)
	var key: = "%s|%s|%s" % [set_name, str(nd.get("node", "")), kind]
	if not _fall_cache.has(key):
		_fall_cache[key] = _fall_copy(set_name, L, nd)
	if (_fall_cache[key] as Dictionary).is_empty():
		return {}
	return {"copy": _fall_cache[key], "k": k, "turn": int(L.get("turn", 0)), "key": key, 
		"kind": kind}





static func _fall_copy(set_name: String, L: Dictionary, nd: Dictionary) -> Dictionary:
	var src: = _copy_source(set_name, nd)
	if src == null:
		return {}
	var mats: Array[Material] = []
	for si in src.get_surface_count():
		var m: = _near_material(set_name, src.surface_get_material(si) as BaseMaterial3D, 
			0.0, float(L["height"]), _green_copy(nd))
		m.set_shader_parameter("near_spin", 0.0)
		m.set_shader_parameter("near_plane", 0.0)
		mats.append(m)
	var out: = {"mesh": src, "mats": mats}
	var foot: Dictionary = L.get("foot", {})
	var fm: = _foot_mesh(set_name, foot) if not foot.is_empty() else null
	if fm != null and fm.get_surface_count() > 1:


		var fo: = ArrayMesh.new()
		for si in fm.get_surface_count() - 1:
			fo.add_surface_from_arrays(fm.surface_get_primitive_type(si), 
				MeshRead.arrays(fm, si), [], {}, _custom_flags(fm, si))
			var m: = (fm.surface_get_material(si) as ShaderMaterial).duplicate() as ShaderMaterial
			m.set_shader_parameter("foot_spin", 0.0)
			fo.surface_set_material(si, m)
		out["foot"] = fo
	return out






func _fall_cut_h(id: StringName, k: float, sy: float) -> float:
	var e: Dictionary = _cat()[id]
	var k0: = float(e["fit_m"]) / maxf((e["size"] as Vector3).y, 0.001)
	return _cut_m(id) * (sy / maxf(k0, 1e-06)) / maxf(k, 1e-06)





func _fall_node(c: Dictionary, cut: float, tone: = Color.WHITE) -> Node3D:
	var node: = Node3D.new()
	node.name = &"Felled"
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for part: Array in [[c.mesh, c.mats], [c.get("foot"), []]]:
		if part[0] == null:
			continue
		var mi: = MeshInstance3D.new()
		mi.mesh = part[0]
		for si in (part[1] as Array).size():
			mi.set_surface_override_material(si, part[1][si])
		mi.set_instance_shader_parameter(&"fall_cut", cut)

		if part[0] == c.mesh and tone != Color.WHITE:
			mi.set_instance_shader_parameter(&"near_tone", tone)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		node.add_child(mi)
	return node






func _build_fall() -> void :
	if old_felled or render_only:
		return
	var t0: = Time.get_ticks_usec()
	var made: = {}
	for id: StringName in _layer_of:
		var lay: PackedInt32Array = _layer_of[id]
		var rows: Array = _placed[id]
		for i in mini(lay.size(), rows.size()):
			var fall3d: = _fall_mesh(id, i, (rows[i] as Transform3D).basis)
			if not fall3d.is_empty():
				made[fall3d.key] = true

				if FelledLight.on and fall3d.kind == "near":
					_fall_mesh(id, i, (rows[i] as Transform3D).basis, "fall")
	fall_build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	if not made.is_empty():
		print("[trees] felled copies (%s): %d in %.0f ms" % [_fall_copy_kind(), made.size(), 
			fall_build_ms])



var fall_build_ms: = 0.0











static var blast3d: = UserArgs.args.has("--blast3d")

var _blast_swapped: = {}
var _blast_root: Node3D = null


func _blast_swap(at: Vector3, radius: float) -> void :
	if _near or _near_of.is_empty():
		return
	var reach: = radius * TREE_BLAST * TreeBlast.REACH
	var until: = _clock_now() + TreeBlast.SWAY_LIFE
	for t: Dictionary in _standing:
		if t.down or not _near_of.has(t.id):
			continue
		var d: = Vector2(t.at.x - at.x, t.at.z - at.z).length()
		if d > reach:
			continue
		var key: = "%s|%d" % [t.id, int(t.index)]
		if _blast_swapped.has(key):
			_blast_swapped[key]["until"] = until
			continue
		var nodes: Array = _near_of[t.id]
		var mi = nodes[int(t.index)] if int(t.index) < nodes.size() else null
		if mi == null or not is_instance_valid(mi):
			continue
		if (_culled.get(t.id, {}) as Dictionary).has(int(t.index)):
			continue
		if not _remove_original(t.id, int(t.index)):
			_dirty[t.id] = false
		if _blast_root == null:
			_blast_root = Node3D.new()
			_blast_root.name = "BlastNearTrees"
			add_child(_blast_root)
		(mi as Node3D).reparent(_blast_root, false)
		(mi as Node3D).visible = true
		(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		(mi as GeometryInstance3D).set_instance_shader_parameter(&"near_plane_on", 0.0)
		_blast_swapped[key] = {"id": t.id, "index": int(t.index), "node": mi, "until": until}
	if not _blast_swapped.is_empty():
		set_process(true)



func _blast_keep(id: StringName, index: int) -> void :
	var key: = "%s|%d" % [id, index]
	if not _blast_swapped.has(key):
		return
	var e: Dictionary = _blast_swapped[key]
	_blast_swapped.erase(key)
	_blast_home(e.node)


func _blast_unswap() -> void :
	var now: = _clock_now()
	for key: String in _blast_swapped.keys():
		var e: Dictionary = _blast_swapped[key]
		if now < float(e.until):
			continue
		_blast_swapped.erase(key)
		_blast_home(e.node)
		if not _restore_original(e.id, int(e.index)):
			_dirty[e.id] = false


func _blast_home(mi) -> void :
	if mi == null or not is_instance_valid(mi) or _near_root == null:
		return
	(mi as Node3D).reparent(_near_root, false)
	(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(mi as GeometryInstance3D).set_instance_shader_parameter(&"near_plane_on", 1.0)


static func _clock_now() -> float:
	return TreeBlast.now()



func _foot_gone(id: StringName, index: int) -> void :
	var link: Array = _foot_link.get(id, [])
	if index < 0 or index >= link.size() or link[index] == null:
		return
	var fid: StringName = link[index][0]
	var j: int = link[index][1]
	if not _gone.has(fid):
		_gone[fid] = {}
	_gone[fid][j] = true
	if not _remove_original(fid, j):
		_dirty[fid] = false





static var _foot_cache: = {}
static var _glb_cache: = {}
const FOOT_SHADER: = "res://shaders/tree_foot.gdshader"


static func _foot_mesh(set_name: String, foot: Dictionary, flex: = 0.0, tree_h: = 0.0) -> ArrayMesh:
	var key: = "%s|%s|%s|%.2f|%.2f" % [set_name, str(foot.get("glb", "")), str(foot.get("node", "")), 
		flex, tree_h]
	if _foot_cache.has(key):
		return _foot_cache[key]
	var out: ArrayMesh = null
	var dir: String = IMPOSTOR_DIR
	for dd: String in IMPOSTOR_DIRS:
		if FileAccess.file_exists(dd + set_name + ".json"):
			dir = dd
	var path: = dir + str(foot.get("glb", ""))
	var root: Node = _glb_cache.get(path)
	if root == null and ResourceLoader.exists(path):
		var ps: = load(path) as PackedScene
		if ps != null:
			root = ps.instantiate()
			_glb_cache[path] = root
	if root != null:

		var node: = root.find_child(str(foot.get("node", "")).validate_node_name(), true, false)\
		as MeshInstance3D
		if node == null:
			for c in root.find_children("*", "MeshInstance3D", true, false):
				if String(c.name).begins_with(str(foot.get("node", "")).replace("|", "_")):
					node = c
					break
		if node != null and node.mesh is ArrayMesh:
			var src: = node.mesh as ArrayMesh
			out = ArrayMesh.new()
			var sh: Shader = load(FOOT_SHADER)
			for si in src.get_surface_count():

				out.add_surface_from_arrays(src.surface_get_primitive_type(si), 
					MeshRead.arrays(src, si), [], {}, _custom_flags(src, si))
				var sm: = src.surface_get_material(si) as BaseMaterial3D
				var m: = ShaderMaterial.new()
				m.shader = sh
				if sm != null:
					m.set_shader_parameter("foot_albedo", sm.albedo_texture)
					m.set_shader_parameter("foot_col", sm.albedo_color)
					m.set_shader_parameter("foot_normal", sm.normal_texture)
					m.set_shader_parameter("foot_has_normal", 1.0 if sm.normal_texture != null else 0.0)



				m.set_shader_parameter("tree_top", tree_h if flex > 0.0 else 0.0)
				m.set_shader_parameter("tree_sway", flex)
				if Autumn.on:
					m.set_shader_parameter("foot_value", Autumn.FOOT_VALUE)
					m.set_shader_parameter("foot_contact", Autumn.FOOT_CONTACT)
				out.surface_set_material(si, m)


			if not Autumn.on or Autumn.foot_mound:
				_foot_mound(out, float(foot.get("r", 0.4)))
	_foot_cache[key] = out
	return out




static func _custom_flags(src: ArrayMesh, si: int) -> int:
	var fmt: int = src.surface_get_format(si)
	var flags: = 0
	for c in 4:
		var shift: int = Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + c * Mesh.ARRAY_FORMAT_CUSTOM_BITS
		flags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << shift)
	return flags







static func _foot_mound(mesh: ArrayMesh, r0: float) -> void :
	const N: int = 20
	var r: = clampf(r0, 0.15, 1.2)
	var top: = clampf(0.07 + r * 0.16, 0.07, 0.22)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 20261014 + roundi(r0 * 1000.0)





	var rings: = [
		[0.8, 0.0, 1.0, Color(0.45, 0.47, 0.53)], 
		[1.2, 0.04, 0.7, Color(0.58, 0.61, 0.68)], 
		[1.65, 0.14, 0.34, Color(0.62, 0.65, 0.72)], 
		[2.1, 0.26, 0.08, Color(0.55, 0.56, 0.6)], 
		[2.55, 0.4, -0.3, Color(0.6, 0.62, 0.69)], 
	]



	if Autumn.on:
		rings = [
			[0.8, 0.0, 1.0, Color(0.11, 0.09, 0.06, 1.0)], 
			[1.2, 0.04, 0.7, Color(0.19, 0.15, 0.09, 1.0)], 
			[1.65, 0.14, 0.34, Color(0.22, 0.19, 0.1, 0.8)], 
			[2.1, 0.26, 0.08, Color(0.24, 0.22, 0.11, 0.4)], 
			[2.55, 0.4, -0.3, Color(0.25, 0.24, 0.12, 0.0)], 
		]
	var jit: Array = []
	for i in N:
		jit.append(Vector2(rng.randf_range(0.82, 1.22), rng.randf_range(0.75, 1.25)))
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array = []
	for ring: Array in rings:
		var row: Array = []
		for i in N:
			var a: = TAU * float(i) / float(N)
			var j: Vector2 = jit[i]
			var rad: = (r * float(ring[0]) + float(ring[1])) * (1.0 if ring == rings[0] else j.x)
			var y: = top * float(ring[2]) * (1.0 if float(ring[2]) < 0.0 else j.y)
			if float(ring[2]) < 0.0:
				y = float(ring[2]) * 0.1
			row.append([Vector3(cos(a) * rad, y, sin(a) * rad), ring[3]])
		pts.append(row)
	for k in pts.size() - 1:
		var lo: Array = pts[k]
		var hi: Array = pts[k + 1]
		for i in N:
			var i2: = (i + 1) % N
			for tri: Array in [[lo[i], hi[i], hi[i2]], [lo[i], hi[i2], lo[i2]]]:
				for v: Array in tri:
					st.set_color(v[1])
					st.add_vertex(v[0])
	st.generate_normals()
	var arr: = st.commit_to_arrays()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat: = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.88
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if Autumn.on:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat)





func _chunk_rows(id: StringName, rows: Array, mesh: Mesh, buf: PackedFloat32Array) -> void :
	_all[id] = buf
	var grouped: = {}
	for i in rows.size():
		var p: Vector3 = (rows[i] as Transform3D).origin
		var cell: = Vector2i(floori(p.x / RENDER_CHUNK_M), 
			floori(p.z / RENDER_CHUNK_M))
		var originals: PackedInt32Array = grouped.get(cell, PackedInt32Array())
		originals.append(i)
		grouped[cell] = originals
	var forward: = PackedInt32Array()
	var owners: = PackedInt32Array()
	forward.resize(rows.size())
	owners.resize(rows.size())
	var chunks: Array[PlantChunk] = []
	for cell: Vector2i in grouped:
		var chunk: = PlantChunk.new()
		chunk.originals = grouped[cell]
		chunk.inverse = chunk.originals.duplicate()
		chunk.visible = chunk.originals.size()
		chunk.buffer.resize(chunk.visible * STRIDE)
		var chunk_rows: Array = []
		for slot in chunk.visible:
			var original: int = chunk.originals[slot]
			owners[original] = chunks.size()
			forward[original] = slot
			chunk_rows.append(rows[original])
			for k in STRIDE:
				chunk.buffer[slot * STRIDE + k] = buf[original * STRIDE + k]
		chunk.node = _make_chunk_node(id, cell, chunk_rows, mesh, chunk.buffer)
		chunks.append(chunk)
	_nodes[id] = chunks
	_slot_for_original[id] = forward
	_chunk_for_original[id] = owners
	_index_cells(id, rows)


func _make_chunk_node(id: StringName, cell: Vector2i, rows: Array, 
		mesh: Mesh, buf: PackedFloat32Array) -> MultiMeshInstance3D:

	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = rows.size()
	mm.buffer = buf

	var mmi: = MultiMeshInstance3D.new()
	mmi.name = "%s_%d_%d" % [id, cell.x, cell.y]
	mmi.multimesh = mm








	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF














	var box: = _extent(rows, mesh.get_aabb())


	if _sway.has(id) or _foot_ids.has(id):
		box = box.grow(TreeBlast.AABB_PAD)
	mm.custom_aabb = box
	mmi.custom_aabb = box




	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON\
	if float((_cat().get(id, {}) as Dictionary).get("fit_m", 10.0)) >= 0.95\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if _far_ids.has(id):
		mmi.lod_bias = 0.0 if _far else 1.0
	add_child(mmi)
	return mmi





































static var far_level: = not UserArgs.args.has("--notreelod")



const FAR_LOD_KEY: = 1000000.0


const FAR_BARK_KEEP: = 0.35
static var far_bark_keep: = _arg_f("--farbarkkeep=", FAR_BARK_KEEP)

const FAR_LEAF_KEEP: = 0.4
static var far_leaf_keep: = _arg_f("--farleafkeep=", FAR_LEAF_KEEP)






const FAR_LEAF_GROW: = 1.25
static var far_leaf_grow: = _arg_f("--farleafgrow=", FAR_LEAF_GROW)




















static var old_palm_far: = UserArgs.args.has("--oldpalmfar")



const FRONDS_UV: = Rect2(0.0, 0.15, 0.49, 0.87)

const BARK_U: = Vector2(0.78, 0.92)


const FAR_FROND_TRUNK_ABOVE: = 0.8

const FAR_FROND_WIDEN: = 1.25
static var far_frond_widen: = _arg_f("--farfrondwiden=", FAR_FROND_WIDEN)




const FAR_FROND_REST_KEEP: = 0.0
static var far_frond_rest_keep: = _arg_f("--farfrondrest=", FAR_FROND_REST_KEEP)


static func _arg_f(key: String, d: float) -> float:
	for a in UserArgs.args:
		if String(a).begins_with(key):
			return float(String(a).substr(key.length()))
	return d

const FAR_MIN_TRIS: = 150



const FAR_MIN_FIT: = 4.0


const FAR_CARD_TRIS: = 12

const FAR_MIN_CARDS: = 40

const FAR_MERGE_ANGLE: = 60.0


static var _far_cache: = {}

var _far: = false

var _far_ids: = {}
var _src_mesh: = {}

var _far_tris: = {}




func set_far(on: bool) -> void :
	if on == _far:
		return
	_far = on
	var b: = 0.0 if on else 1.0
	for id in _far_ids:
		for c: PlantChunk in _nodes.get(id, []):
			if is_instance_valid(c.node):
				c.node.lod_bias = b





func set_foot_shadows(on: bool) -> void :
	if on == _foot_shadows:
		return
	_foot_shadows = on
	var mode: = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for id in _foot_ids:
		for c: PlantChunk in _nodes.get(id, []):
			if is_instance_valid(c.node):
				c.node.cast_shadow = mode


var _foot_shadows: = true



func far_on() -> bool:
	return _far



func far_tris_of(id: StringName) -> int:
	return int(_far_tris.get(id, 0))





func _with_far_level(mesh: Mesh, path: String, fronds: = false) -> Mesh:
	var src: = mesh as ArrayMesh
	if src == null:
		return mesh
	var plan: Array = _far_plan(path, fronds)
	if plan.size() != src.get_surface_count():
		return mesh
	var out: = ArrayMesh.new()
	var any: = false
	var far_tris: = 0
	for s in src.get_surface_count():
		var arr: = MeshRead.arrays(src, s)
		var fd: Dictionary = plan[s]
		var lods: = {}
		var idx: PackedInt32Array = fd.get("idx", PackedInt32Array())
		if not idx.is_empty():
			var extra: Dictionary = fd.get("extra", {})
			for slot: int in extra:
				var a: Variant = arr[slot]
				a.append_array(extra[slot])
				arr[slot] = a
			lods[FAR_LOD_KEY] = idx
			any = true
			far_tris += idx.size() / 3
		else:
			far_tris += src.surface_get_array_index_len(s) / 3

		var fmt: int = src.surface_get_format(s)
		var flags: = 0
		for c in 4:
			var shift: int = Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + c * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << shift)
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, [], lods, flags)
		out.surface_set_material(s, src.surface_get_material(s))
		out.surface_set_name(s, src.surface_get_name(s))
	if not any:
		return mesh
	if src.custom_aabb != AABB():
		out.custom_aabb = src.custom_aabb
	for id in _cat():
		if str(_cat()[id].get("dir", _dir())) + str(_cat()[id].get("file", "")) == path:
			_far_tris[id] = far_tris
	return out



func _far_plan(path: String, fronds: = false) -> Array:
	fronds = fronds and not old_palm_far


	var key: = path + ("|fronds" if fronds else "")
	if _far_cache.has(key):
		return _far_cache[key]
	var t0: = Time.get_ticks_usec()
	var plan: = []
	var m: = load(path) as ArrayMesh
	if m != null:
		for s in m.get_surface_count():
			plan.append(_far_surface(m, s, fronds))
	_far_cache[key] = plan
	far_build_ms += (Time.get_ticks_usec() - t0) / 1000.0
	return plan




static var far_build_ms: = 0.0


func _far_surface(m: ArrayMesh, s: int, fronds: = false) -> Dictionary:
	if m.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
		return {}
	var arr: = MeshRead.arrays(m, s)
	if arr[Mesh.ARRAY_INDEX] == null:
		return {}
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var tris: = idx.size() / 3
	if tris < FAR_MIN_TRIS:
		return {}


	for slot in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, 
			Mesh.ARRAY_CUSTOM3, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		if arr[slot] != null:
			return {}
	if fronds:
		return _far_fronds(arr, m.surface_get_format(s), idx, v)


	var parent: = PackedInt32Array()
	parent.resize(tris)
	for t in tris:
		parent[t] = t
	var seen: = {}
	for t in tris:
		for k in 3:
			var p: = v[idx[t * 3 + k]]
			var key: = Vector3i(roundi(p.x * 4096.0), roundi(p.y * 4096.0), roundi(p.z * 4096.0))
			var o: int = seen.get(key, -1)
			if o < 0:
				seen[key] = t
			else:
				var ra: = _uf_find(parent, t)
				var rb: = _uf_find(parent, o)
				if ra != rb:
					parent[maxi(ra, rb)] = mini(ra, rb)
	var pieces: = {}
	for t in tris:
		var r: = _uf_find(parent, t)
		var lst: PackedInt32Array = pieces.get(r, PackedInt32Array())
		lst.append(t)
		pieces[r] = lst


	var cards: Array[PackedInt32Array] = []
	var solid: = PackedInt32Array()
	var card_tris: = 0
	for r in pieces:
		var lst2: PackedInt32Array = pieces[r]
		if lst2.size() <= FAR_CARD_TRIS:
			cards.append(lst2)
			card_tris += lst2.size()
		else:
			for t2 in lst2:
				solid.append_array([idx[t2 * 3], idx[t2 * 3 + 1], idx[t2 * 3 + 2]])
	if cards.size() < FAR_MIN_CARDS:

		for c in cards:
			for t3 in c:
				solid.append_array([idx[t3 * 3], idx[t3 * 3 + 1], idx[t3 * 3 + 2]])
		cards.clear()
		card_tris = 0
	var out_idx: = _far_opaque(arr, m.surface_get_format(s), solid)
	var extra: = {}
	if not cards.is_empty():
		var mat: = m.surface_get_material(s) as BaseMaterial3D
		var cut: = mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		var grown: = _far_cards(arr, idx, v, cards, 1.0 if cut else far_leaf_grow)
		extra = grown.get("extra", {})
		out_idx.append_array(grown.get("idx", PackedInt32Array()))
	if out_idx.is_empty() or out_idx.size() > int(float(idx.size()) * 0.8):
		return {}
	return {"idx": out_idx, "extra": extra}


static func _uf_find(parent: PackedInt32Array, t: int) -> int:
	while parent[t] != t:
		parent[t] = parent[parent[t]]
		t = parent[t]
	return t





func _far_opaque(arr: Array, fmt: int, solid: PackedInt32Array, keep: = -1.0) -> PackedInt32Array:
	var share: = far_bark_keep if keep < 0.0 else keep
	var tris: = solid.size() / 3
	if tris < FAR_MIN_TRIS or share >= 1.0:
		return solid
	var a2: = arr.duplicate()
	a2[Mesh.ARRAY_INDEX] = solid
	var im: = ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a2, [], {}, null, "", fmt)
	im.generate_lods(FAR_MERGE_ANGLE, 0.0, [])
	var want: = int(float(tris) * share)
	var best: = PackedInt32Array()
	for l in im.get_surface_lod_count(0):
		var li: = im.get_surface_lod_indices(0, l)
		best = li
		if li.size() / 3 <= want:
			break
	if best.is_empty():
		return solid
	return best







func _far_cards(arr: Array, idx: PackedInt32Array, v: PackedVector3Array, 
		cards: Array[PackedInt32Array], more: float) -> Dictionary:
	var kept: Array[PackedInt32Array] = []
	for gi in cards.size():
		if float(hash(gi * 7919 + 104729) & 65535) / 65536.0 < far_leaf_keep:
			kept.append(cards[gi])
	if kept.is_empty():
		return {}
	var grow: = sqrt(float(cards.size()) / float(kept.size())) * more
	var base: = v.size()
	var src_of: = PackedInt32Array()
	var pos: = PackedVector3Array()
	var out_idx: = PackedInt32Array()
	for g in kept:
		var c: = Vector3.ZERO
		var n: = 0
		for tt in g:
			for k in 3:
				c += v[idx[tt * 3 + k]]
				n += 1
		c /= float(n)

		var local: = {}
		for tt in g:
			for k in 3:
				var vi: = idx[tt * 3 + k]
				if not local.has(vi):
					local[vi] = base + src_of.size()
					src_of.append(vi)
					pos.append(c + (v[vi] - c) * grow)
				out_idx.append(local[vi])
	return {"idx": out_idx, "extra": _far_extra(arr, src_of, pos)}




static func _far_extra(arr: Array, src_of: PackedInt32Array, pos: PackedVector3Array) -> Dictionary:
	var extra: = {Mesh.ARRAY_VERTEX: pos}
	if arr[Mesh.ARRAY_NORMAL] != null:
		var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var o: = PackedVector3Array()
		for vi in src_of:
			o.append(nn[vi])
		extra[Mesh.ARRAY_NORMAL] = o
	if arr[Mesh.ARRAY_TANGENT] != null:
		var tg: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
		var o2: = PackedFloat32Array()
		for vi in src_of:
			for k in 4:
				o2.append(tg[vi * 4 + k])
		extra[Mesh.ARRAY_TANGENT] = o2
	if arr[Mesh.ARRAY_COLOR] != null:
		var cc: PackedColorArray = arr[Mesh.ARRAY_COLOR]
		var o3: = PackedColorArray()
		for vi in src_of:
			o3.append(cc[vi])
		extra[Mesh.ARRAY_COLOR] = o3
	for slot in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
		if arr[slot] != null:
			var uu: PackedVector2Array = arr[slot]
			var o4: = PackedVector2Array()
			for vi in src_of:
				o4.append(uu[vi])
			extra[slot] = o4
	return extra








func _far_fronds(arr: Array, fmt: int, idx: PackedInt32Array, v: PackedVector3Array) -> Dictionary:
	if arr[Mesh.ARRAY_TEX_UV] == null:
		return {}
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var tris: = idx.size() / 3
	var parent: = PackedInt32Array()
	parent.resize(tris)
	for t in tris:
		parent[t] = t
	var first: = PackedInt32Array()
	first.resize(v.size())
	first.fill(-1)
	for t in tris:
		for k in 3:
			var vi: = idx[t * 3 + k]
			var o: = first[vi]
			if o < 0:
				first[vi] = t
			else:
				var ra: = _uf_find(parent, t)
				var rb: = _uf_find(parent, o)
				if ra != rb:
					parent[maxi(ra, rb)] = mini(ra, rb)
	var pieces: = {}
	for t in tris:
		var r: = _uf_find(parent, t)
		var lst: PackedInt32Array = pieces.get(r, PackedInt32Array())
		lst.append(t)
		pieces[r] = lst
	var leaves: Array[PackedInt32Array] = []
	var trunk: = PackedInt32Array()
	var solid: = PackedInt32Array()
	for r in pieces:
		var lst2: PackedInt32Array = pieces[r]
		var c: = Vector2.ZERO
		var top: = - INF
		for t2 in lst2:
			for k in 3:
				c += uv[idx[t2 * 3 + k]]
				top = maxf(top, v[idx[t2 * 3 + k]].y)
		c /= float(lst2.size() * 3)
		var tris3: = PackedInt32Array()
		for t2 in lst2:
			tris3.append_array([idx[t2 * 3], idx[t2 * 3 + 1], idx[t2 * 3 + 2]])
		if FRONDS_UV.has_point(c):
			leaves.append(lst2)
		elif c.x >= BARK_U.x and c.x < BARK_U.y and top > FAR_FROND_TRUNK_ABOVE:
			trunk.append_array(tris3)
		else:
			solid.append_array(tris3)
	if leaves.is_empty():
		return {}
	var out_idx: = PackedInt32Array() if far_frond_rest_keep <= 0.0\
	else _far_opaque(arr, fmt, solid, far_frond_rest_keep)
	out_idx.append_array(trunk)
	var tg: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT] if arr[Mesh.ARRAY_TANGENT] != null\
	else PackedFloat32Array()
	if is_equal_approx(far_frond_widen, 1.0):

		for g in leaves:
			for tt in g:
				out_idx.append_array([idx[tt * 3], idx[tt * 3 + 1], idx[tt * 3 + 2]])
		return {"idx": out_idx, "extra": {}}
	var base: = v.size()
	var src_of: = PackedInt32Array()
	var pos: = PackedVector3Array()
	for g in leaves:
		var c: = Vector3.ZERO
		var n: = 0
		for tt in g:
			for k in 3:
				c += v[idx[tt * 3 + k]]
				n += 1
		c /= float(n)




		var a0: = idx[g[0] * 3]
		var across: = Vector3.ZERO
		if tg.size() >= (a0 + 1) * 4:
			var fn: = (v[idx[g[0] * 3 + 1]] - v[a0]).cross(v[idx[g[0] * 3 + 2]] - v[a0]).normalized()
			across = Vector3(tg[a0 * 4], tg[a0 * 4 + 1], tg[a0 * 4 + 2])
			across = (across - fn * across.dot(fn)).normalized()
		var local: = {}
		for tt in g:
			for k in 3:
				var vi: = idx[tt * 3 + k]
				if not local.has(vi):
					local[vi] = base + src_of.size()
					src_of.append(vi)
					var d: = v[vi] - c
					if across != Vector3.ZERO:
						pos.append(c + d + across * (d.dot(across) * (far_frond_widen - 1.0)))
					else:
						pos.append(c + d * sqrt(far_frond_widen))
				out_idx.append(local[vi])
	return {"idx": out_idx, "extra": _far_extra(arr, src_of, pos)}




func _take_tint(mesh: Mesh, spec: = {}) -> Mesh:
	var out: = mesh.duplicate() as ArrayMesh
	if out == null:
		return mesh
	var dull: float = spec.get("dull", -1.0)
	for i in out.get_surface_count():
		var src: = out.surface_get_material(i) as BaseMaterial3D
		if src == null:
			continue

		var leaves: = dull >= 0.0 and src.albedo_texture != null\
		and src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		if src.vertex_color_use_as_albedo and not leaves:
			continue
		var m: = src.duplicate() as BaseMaterial3D
		m.vertex_color_use_as_albedo = true
		if leaves:
			m.albedo_texture = _dull_tex(src.albedo_texture, dull)
			m.albedo_color = Color(spec.get("bright", 1.4), spec.get("bright", 1.4), 
				spec.get("bright", 1.4))
		out.surface_set_material(i, m)
	return out








static var _dulled: = {}


static func _dull_tex(t: Texture2D, sat: float) -> Texture2D:
	var key: = "%s@%.2f" % [t.resource_path, sat]
	if _dulled.has(key):
		return _dulled[key]
	var img: = t.get_image()
	if img == null:
		return t
	if img.is_compressed():
		img.decompress()
	img.clear_mipmaps()
	img.adjust_bcs(1.0, 1.0, sat)
	img.generate_mipmaps()
	var out: = ImageTexture.create_from_image(img)
	_dulled[key] = out
	return out











func _extent(rows: Array, mesh_box: AABB) -> AABB:
	if rows.is_empty():
		return AABB(Vector3.ZERO, Vector3.ONE)
	var box: AABB = (rows[0] as Transform3D) * mesh_box
	for i in range(1, rows.size()):
		box = box.merge((rows[i] as Transform3D) * mesh_box)


	return box.grow(0.05)









static func drawn(mm: MultiMesh) -> int:
	if mm == null:
		return 0
	return mm.instance_count if mm.visible_instance_count < 0\
	else mini(mm.visible_instance_count, mm.instance_count)











static var tree_cells_on: = not UserArgs.args.has("--oldtreeblast")
var _tree_cells: = {}
var _tree_cells_n: = -1
static var tree_cell_reads: = 0




func _trees_in(at: Vector3, reach: float) -> Array:
	if not tree_cells_on:
		return _standing
	if _tree_cells_n != _standing.size():
		_index_trees()
	tree_cell_reads += 1
	var c0: = int(floor((at.x - reach) / BLAST_CELL))
	var c1: = int(floor((at.x + reach) / BLAST_CELL))
	var d0: = int(floor((at.z - reach) / BLAST_CELL))
	var d1: = int(floor((at.z + reach) / BLAST_CELL))
	var idx: = PackedInt32Array()
	for cx in range(c0, c1 + 1):
		for cz in range(d0, d1 + 1):
			var b = _tree_cells.get(Vector2i(cx, cz))
			if b != null:
				idx.append_array(b)
	var out: Array = []
	if idx.is_empty():
		return out
	idx.sort()
	for i in idx:
		out.append(_standing[i])
	return out





func clear_in(rect: Rect2, pad: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var r: = rect.grow(pad)
	var c: = r.get_center()
	for t in _trees_in(Vector3(c.x, 0.0, c.y), r.size.length() * 0.5):
		if t.down:
			continue
		var at: Vector3 = t.at
		if not r.has_point(Vector2(at.x, at.z)):
			continue
		t.down = true
		felled += 1
		var id: StringName = t.id
		if not _gone.has(id):
			_gone[id] = {}
		_gone[id][int(t.index)] = true
		_blast_keep(id, int(t.index))
		if not _remove_original(id, int(t.index)):
			_dirty[id] = false
		_foot_gone(id, int(t.index))
		var cleared: Rect2 = _arena.remove_box(int(t.box))
		if cleared.size.x > 0.0:
			out.append({"box": int(t.box), "rect": cleared})
		var sh = t.get("shape")
		if sh != null and is_instance_valid(sh):
			(sh as Node).queue_free()
	return out










func fell_under_hull(centre: Vector3, lead: Vector3, half_w: float, half_l: float, 
		ahead: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var fwd: = Vector3(lead.x, 0.0, lead.z)
	if fwd.length_squared() < 1e-06:
		return out
	fwd = fwd.normalized()
	var side: = Vector3( - fwd.z, 0.0, fwd.x)
	var nose: = centre + fwd * half_l
	if not logs.is_empty() or not _falling.is_empty():
		_crush_logs(nose, half_w)
	_flatten_scrub(nose, half_w)
	var mid: = centre + fwd * (ahead * 0.5)
	var long: = half_l + ahead * 0.5
	for t in _trees_in(mid, sqrt(half_w * half_w + long * long) + 0.6):
		if t.down:
			continue
		var d: Vector3 = (t.at as Vector3) - centre
		d.y = 0.0
		var along: = d.dot(fwd)
		var across: = d.dot(side)
		var r: = _trunk_half(t)
		if absf(across) > half_w + r or along < - half_l - r or along > half_l + ahead + r:
			continue

		var k: = clampf(absf(across) / maxf(half_w, 0.1), 0.0, 1.0)

		_fell_one(t, fwd + side * (signf(across) * k * 0.9), lerpf(0.55, 0.25, k), true, out)
		hull_felled += 1
		hull_felled_log.append("%s|%d" % [t.id, int(t.index)])
	if not _dirty.is_empty():
		set_process(true)
	return out




var hull_felled: = 0
var hull_felled_log: = PackedStringArray()




func _fell_one(t: Dictionary, away: Vector3, force: float, uproot: bool, out: Array[Dictionary]) -> void :
	t.down = true
	felled += 1
	var id: StringName = t.id
	if not _gone.has(id):
		_gone[id] = {}
	_gone[id][int(t.index)] = true
	_blast_keep(id, int(t.index))
	if not _remove_original(id, int(t.index)):
		_dirty[id] = false
	_foot_gone(id, int(t.index))
	_topple(id, int(t.index), away, force, uproot)
	var rect: Rect2 = _arena.remove_box(int(t.box))
	if rect.size.x > 0.0:
		out.append({"box": int(t.box), "rect": rect})
	var sh = t.get("shape")
	if sh != null and is_instance_valid(sh):
		(sh as Node).queue_free()



func _trunk_half(t: Dictionary) -> float:
	var b: = int(t.get("box", -1))
	if _arena != null and b >= 0 and b < _arena.boxes.size():
		return (_arena.boxes[b].size as Vector3).x * 0.5
	return 0.3




func _flatten_scrub(at: Vector3, reach: float) -> void :
	if reach <= 0.0:
		return
	var r2: = reach * reach
	var c0: = int(floor((at.x - reach) / BLAST_CELL))
	var c1: = int(floor((at.x + reach) / BLAST_CELL))
	var d0: = int(floor((at.z - reach) / BLAST_CELL))
	var d1: = int(floor((at.z + reach) / BLAST_CELL))
	var cat: = _cat()
	for id in _cells.keys():
		if _foot_ids.has(id) or (cat.get(id, {}) as Dictionary).has("trunk"):
			continue
		var grid: Dictionary = _cells[id]
		var src: PackedFloat32Array = _all[id]
		var dead: Dictionary = _gone.get(id, {})
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				for i in grid.get(Vector2i(cx, cz), PackedInt32Array()):
					if dead.has(i):
						continue
					var o: int = i * STRIDE
					var dx: float = src[o + 3] - at.x
					var dz: float = src[o + 11] - at.z
					if dx * dx + dz * dz > r2:
						continue
					if not _gone.has(id):
						_gone[id] = {}
						dead = _gone[id]
					dead[i] = true
					if not _remove_original(id, i):
						_dirty[id] = false






func timber_cells(a: Vector3, b: Vector3, band: float, grow: float, origin: float, cell: float, 
		n: int) -> Dictionary:
	var out: = {}
	if _arena == null:
		return out
	if _tree_cells_n != _standing.size():
		_index_trees()
	var pa: = Vector2(a.x, a.z)
	var pb: = Vector2(b.x, b.z)
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(band, band)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(band, band)
	for cx in range(floori(lo.x / BLAST_CELL), floori(hi.x / BLAST_CELL) + 1):
		for cz in range(floori(lo.y / BLAST_CELL), floori(hi.y / BLAST_CELL) + 1):
			var c0: = Vector2(float(cx) * BLAST_CELL, float(cz) * BLAST_CELL) - Vector2(band, band)
			if not Arena._seg_hits_rect(pa, pb, c0, c0 + Vector2.ONE * (BLAST_CELL + band * 2.0)):
				continue
			var bucket = _tree_cells.get(Vector2i(cx, cz))
			if bucket == null:
				continue
			for i: int in bucket:
				var t: Dictionary = _standing[i]
				var bi: = int(t.box)
				if t.down or bi < 0 or bi >= _arena.boxes.size():
					continue
				var box: Dictionary = _arena.boxes[bi]
				if box.dead:
					continue
				var bc: Vector3 = box.center
				var bs: Vector3 = box.size
				var r: = Rect2(bc.x - bs.x * 0.5 - grow, bc.z - bs.z * 0.5 - grow, bs.x + grow * 2.0, bs.z + grow * 2.0)
				if Arena._seg_hits_rect(pa, pb, r.position - Vector2(band, band), r.end + Vector2(band, band)):
					_mark_cells(out, r, origin, cell, n)
	if not _log_cells.is_empty():
		var seen: = {}
		for cx in range(floori(lo.x / LOG_CELL), floori(hi.x / LOG_CELL) + 1):
			for cz in range(floori(lo.y / LOG_CELL), floori(hi.y / LOG_CELL) + 1):
				for lg: Dictionary in _log_cells.get(Vector2i(cx, cz), []):
					if bool(lg.dead) or seen.has(int(lg.n)):
						continue
					seen[int(lg.n)] = true
					var r: Rect2 = (lg.rect as Rect2).grow(grow)
					if Arena._seg_hits_rect(pa, pb, r.position - Vector2(band, band), r.end + Vector2(band, band)):
						_mark_cells(out, r, origin, cell, n)
	return out



func standing_at(at: Vector3, reach: float) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var r2: = reach * reach
	for t in _trees_in(at, reach):
		if t.down:
			continue
		var p: Vector3 = t.at
		if Vector2(p.x - at.x, p.z - at.z).length_squared() <= r2:
			out.append(p)
	return out


static func _mark_cells(out: Dictionary, r: Rect2, origin: float, cell: float, n: int) -> void :
	var i0: = clampi(floori((r.position.x - origin) / cell), 0, n - 1)
	var i1: = clampi(floori((r.end.x - origin) / cell), 0, n - 1)
	var j0: = clampi(floori((r.position.y - origin) / cell), 0, n - 1)
	var j1: = clampi(floori((r.end.y - origin) / cell), 0, n - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			out[j * n + i] = true


func _index_trees() -> void :
	_tree_cells.clear()
	for i in _standing.size():
		var p: Vector3 = (_standing[i] as Dictionary).at
		var k: = Vector2i(int(floor(p.x / BLAST_CELL)), int(floor(p.z / BLAST_CELL)))
		if not _tree_cells.has(k):
			_tree_cells[k] = PackedInt32Array()
		var bucket: PackedInt32Array = _tree_cells[k]
		bucket.append(i)
		_tree_cells[k] = bucket
	_tree_cells_n = _standing.size()
	if UserArgs.args.has("--log"):
		print("[trees] %d standing trees indexed in %d cells of %.0f m" % [_tree_cells_n, 
			_tree_cells.size(), BLAST_CELL])








func _index_cells(id: StringName, rows: Array) -> void :
	var grid: = {}
	for i in rows.size():
		var p: Vector3 = (rows[i] as Transform3D).origin
		var k: = Vector2i(int(floor(p.x / BLAST_CELL)), int(floor(p.z / BLAST_CELL)))
		if not grid.has(k):
			grid[k] = PackedInt32Array()
		var bucket: PackedInt32Array = grid[k]
		bucket.append(i)
		grid[k] = bucket
	_cells[id] = grid









func _append(buf: PackedFloat32Array, t: Transform3D, tint: = Color.WHITE, alpha: = 1.0) -> void :
	var b: = t.basis
	var o: = t.origin
	buf.append_array(PackedFloat32Array([
		b.x.x, b.y.x, b.z.x, o.x, 
		b.x.y, b.y.y, b.z.y, o.y, 
		b.x.z, b.y.z, b.z.z, o.z, 
	]))
	var v: = _rng.randf_range(0.84, 1.1)
	var k: Color = PLANT_TINT.get(style, Color.WHITE) * tint
	buf.append_array(PackedFloat32Array([
		v * _rng.randf_range(0.97, 1.06) * k.r, v * k.g, 
		v * _rng.randf_range(0.94, 1.03) * k.b, alpha, 
	]))




















const FOLIAGE_GRADE: = {
	MatchConfig.Style.GRASS: {"dull": 0.62, "bright": 1.7}, 
}









const IMPOSTOR_DIR: = "res://Assets/Terrain/Grass/impostors/"






static var old_autumn_shrubs: bool = UserArgs.args.has("--oldautumnshrubs")
const AUTUMN_SHRUB: = ["bush", 6, 12]



static func imp_spec(style: int, id: StringName) -> Array:
	if not IMPOSTOR.has(style):
		return []
	if id == &"w_shrub" and style == MatchConfig.Style.GRASS and not old_autumn_shrubs:
		return AUTUMN_SHRUB
	return IMPOSTOR[style].get(id, [])




const IMPOSTOR_DIRS: = [IMPOSTOR_DIR, "res://Assets/Terrain/Snow/impostors/", 
	"res://Assets/Terrain/Autumn/impostors/"]
const IMPOSTOR: = {
	MatchConfig.Style.GRASS: {
		&"ash": ["broadleaf", 0, 4], &"willow": ["broadleaf", 4, 4], 
		&"young_lime": ["broadleaf", 8, 4], &"young_ash": ["broadleaf", 4, 4], 
		&"hornbeam": ["broadleaf", 0, 12], &"birch": ["broadleaf", 8, 4], 
		&"linden": ["broadleaf", 8, 4], &"maple": ["broadleaf", 0, 12], 
		&"oak": ["broadleaf", 0, 4], &"poplar": ["conifer", 0, 12], 
		&"sapling": ["conifer", 12, 12], 
		&"bale": ["bale", 0, 12], 






		&"grass_low": ["tallgrass", 0, 4, 12, 4], 
		&"grass_mid": ["tallgrass", 4, 4, 16, 4], 
		&"grass_tall": ["tallgrass", 8, 4, 20, 4], 


		&"thicket": ["bush", 6, 12], &"thicket_b": ["bush", 0, 18], 
		&"bramble": ["bush", 0, 12], &"scrub_bush": ["bush", 0, 6], 


		&"a_oak": ["aoak", 0, 0], &"a_maple": ["amaple", 0, 0], &"a_lime": ["alime", 0, 0], 
		&"a_birch": ["abirch", 0, 0], &"a_alder": ["aalder", 0, 0], &"a_poplar": ["apoplar", 0, 0], 
		&"a_birch_s": ["abirch", 0, 0], &"a_maple_s": ["amaple", 0, 0], &"a_lime_s": ["alime", 0, 0], 
		&"a_orchard": ["aoak", 0, 0], &"w_shrub": ["ashrub", 0, 0], 
		&"a_fir": ["afir", 0, 0], &"a_fir_s": ["afir", 0, 0], 
		&"a_bare": ["abare", 0, 0], &"a_thin": ["athin", 0, 0], 
	}, 


	MatchConfig.Style.SNOW: {
		&"w_oak": ["woak", 0, 0], &"w_lime": ["wlime", 0, 0], 
		&"w_spruce": ["wspruce", 0, 0], &"w_orchard": ["woak", 0, 0], 
		&"w_lime_s": ["wlime", 0, 0], &"w_spruce_s": ["wspruce", 0, 0], 
		&"w_shrub": ["wshrub", 0, 0], 
	}, 
}
static var no_impostors: = false


static var no_tall_grass: = false



const IMPOSTOR_LOOK: = {
	"broadleaf": {"shade": 0.35, "ao": 0.45, "tint": Color(1.28, 1.26, 1.1), "scale": 1.0}, 
	"conifer": {"shade": 0.35, "ao": 0.45, "tint": Color(1.2, 1.2, 1.08), "scale": 1.0}, 
	"bush": {"shade": 0.5, "ao": 0.6, "tint": Color(0.92, 0.95, 0.84), "scale": 1.6}, 
	"bale": {"shade": 0.4, "ao": 0.5, "tint": Color(0.92, 0.82, 0.64), "scale": 1.0}, 










	"tallgrass": {"shade": 0.15, "ao": 0.35, "tint": Color(1.06, 1.14, 1.22), "scale": 1.0, 
		"tint_dry": Color(1.06, 1.04, 1.1), "ground": 1.0, "dither": 1.0, "foot": 0.35, 
		"shadow": 0.4, "alpha_mip": 0.1}, 




















	"woak": {"shade": 0.55, "ao": 0.6, "tint": Color(1.0, 1.0, 1.0), "scale": 1.0, 
		"layer_alpha": 1.0, "plane": 0.4, "dither": 1.0, "alpha_mip": 0.12}, 
	"wlime": {"shade": 0.55, "ao": 0.6, "tint": Color(1.0, 1.0, 1.0), "scale": 1.0, 
		"layer_alpha": 1.0, "plane": 0.4, "dither": 1.0, "alpha_mip": 0.12}, 



	"wspruce": {"shade": 0.15, "ao": 0.25, "tint": Color(1.05, 1.05, 1.05), "scale": 1.0, 
		"layer_alpha": 1.0, "back": 0.55, "up": 0.35, "plane": 0.4, "dither": 1.0, "alpha_mip": 0.0}, 
	"wshrub": {"shade": 0.5, "ao": 0.55, "tint": Color(1.0, 1.0, 1.0), "scale": 1.0, 
		"plane": 0.2, "dither": 1.0, "alpha_mip": 0.15}, 
}
static var _imp_sets: = {}





static func _look_of(set_name: String) -> Dictionary:
	var look: Dictionary = (IMPOSTOR_LOOK.get(set_name, {}) as Dictionary).duplicate()
	for a in UserArgs.args:
		if not String(a).begins_with("--implook="):
			continue
		for part in String(a).substr(10).split(";", false):
			var kv: = part.split(":", true, 1)
			if kv.size() < 2 or kv[0] != set_name:
				continue
			for pair in kv[1].split(",", false):
				var p: = pair.split("=")
				if p.size() != 2:
					continue
				if p[0] == "tint":
					var g: = float(p[1])
					look["tint"] = Color(g, g, g)
				else:
					look[p[0]] = float(p[1])



	if old_imp_edge and not look.has("ground"):
		look.erase("dither")
		look.erase("alpha_mip")

	if Autumn.on and Autumn.LOOK.has(set_name):
		look.merge(Autumn.LOOK[set_name], true)
	return look










func _impostor_mesh(id: StringName) -> ArrayMesh:
	if no_impostors or not IMPOSTOR.has(style):
		return null
	var spec: Array = imp_spec(style, id)
	if spec.is_empty():
		return null
	var set_: Dictionary = _imp_set(str(spec[0]))
	if set_.is_empty():
		return null
	var layers: Array = set_["frame"]["layers"]
	var first: int = mini(int(spec[1]), layers.size() - 1)
	var count: int = clampi(int(spec[2]), 1, layers.size() - first) if int(spec[2]) > 0\
	else layers.size() - first

	var runs: Array[Vector2i] = [Vector2i(first, count)]
	if spec.size() > 4:
		var f2: int = mini(int(spec[3]), layers.size() - 1)
		runs.append(Vector2i(f2, clampi(int(spec[4]), 1, layers.size() - f2)))
	var src_h: float = float((_cat()[id]["size"] as Vector3).y)


	var look0: Dictionary = _look_of(str(spec[0]))
	var true_fit: = float(_cat()[id]["fit_m"]) if bool(_cat()[id].get("true_size", false)) else 0.0
	var reach: = 0.0
	var tall: = 0.0
	var every: Array[int] = []
	for run: Vector2i in runs:
		for i in range(run.x, run.x + run.y):
			every.append(i)
	for i in every:
		var L: Dictionary = layers[i]
		var k: = src_h / maxf(float(L["height"]), 0.1)
		if true_fit > 0.0:
			k = src_h / true_fit
		var mv: = float(L.get("metres_v", L["metres"]))
		reach = maxf(reach, maxf(maxf(float(L["metres"]), mv), float(L["sun_metres"])) * k)
		tall = maxf(tall, mv * 1.2248 * k)
	var grow: float = float(look0.get("scale", 1.0))
	reach *= 1.1 * grow
	tall *= grow
	var m: = ShaderMaterial.new()
	m.shader = set_["shader"]
	m.set_shader_parameter("imp_albedo", set_["albedo"])
	m.set_shader_parameter("imp_normal", set_["normal"])
	m.set_shader_parameter("imp_sil", set_["sil"])
	m.set_shader_parameter("imp_layers", layers.size())
	for key: String in ["metres", "sun_metres", "height", "metres_v"]:
		var arr: = PackedFloat32Array()
		for L: Dictionary in layers:
			arr.append(float(L.get(key, 0.0)))
		m.set_shader_parameter("imp_" + key, arr)
	m.set_shader_parameter("imp_true_fit", true_fit)
	m.set_shader_parameter("imp_layer_alpha", float(look0.get("layer_alpha", 0.0)))
	m.set_shader_parameter("imp_back", float(look0.get("back", 0.0)))
	m.set_shader_parameter("imp_up", float(look0.get("up", 0.0)))
	m.set_shader_parameter("imp_light_plane", 0.0 if old_imp_shadow else float(look0.get("plane", 0.0)))

	m.set_shader_parameter("imp_fell_flat", 1.0 if old_felled else 0.0)
	for key: String in ["anchor", "sun_anchor"]:
		var arr2: = PackedVector2Array()
		for L: Dictionary in layers:
			arr2.append(Vector2(float(L[key][0]), float(L[key][1])))
		m.set_shader_parameter("imp_" + key, arr2)



	for key: String in ["box", "sun_box"]:
		var arr4: = PackedVector4Array()
		for L: Dictionary in layers:
			var b: Array = L.get(key, [0.0, 0.0, 1.0, 1.0])
			arr4.append(Vector4(float(b[0]), float(b[1]), float(b[2]), float(b[3])))
		m.set_shader_parameter("imp_" + key, arr4)
	m.set_shader_parameter("imp_src_height", src_h)


	var nxt: = PackedInt32Array()
	var turned: = false
	for i in layers.size():
		var L: Dictionary = layers[i]
		var j: = i
		if L.has("view"):

			for o in layers.size():
				var L3: Dictionary = layers[o]
				if L3.get("bake") == L.get("bake") and L3.get("object") == L.get("object")\
				and int(L3.get("turn", 0)) == int(L.get("turn", 0))\
				and int(L3.get("view", 0)) == (int(L["view"]) + 1) % 4:
					j = o
		elif L.has("turn"):
			var same: Array[int] = []
			for o in layers.size():
				var L2: Dictionary = layers[o]
				if L2.get("bake") == L.get("bake") and L2.get("object") == L.get("object"):
					same.append(o)
			var want: = (int(L["turn"]) + 1) % maxi(same.size(), 1)
			for o: int in same:
				if int((layers[o] as Dictionary).get("turn", -1)) == want:
					j = o
		nxt.append(j)
		turned = turned or j != i
	m.set_shader_parameter("imp_turn_next", nxt)
	var lit_set: bool = bool(set_["frame"].get("lit", false))
	m.set_shader_parameter("imp_sun_turns", 1.0 if turned and (lit_set or not old_imp_turn) else 0.0)
	if lit_set:
		m.set_shader_parameter("imp_gain", float(set_["frame"].get("gain", 1.0)))
		m.set_shader_parameter("imp_dapple", float(look0.get("dapple", 0.0)))
		m.set_shader_parameter("imp_sky", float(look0.get("sky", 1.0)))
	m.set_shader_parameter("imp_first", first)
	m.set_shader_parameter("imp_count", count)




	var look: Dictionary = _look_of(str(spec[0])) if IMPOSTOR_LOOK.has(str(spec[0]))\
	else IMPOSTOR_LOOK["broadleaf"]
	m.set_shader_parameter("imp_shade", look["shade"])
	m.set_shader_parameter("imp_ao", look["ao"])
	m.set_shader_parameter("imp_tint", look["tint"])
	m.set_shader_parameter("imp_scale", look["scale"])

	m.set_shader_parameter("imp_flex", TreeBlast.flex_of(id))



	m.set_shader_parameter("imp_see_men", float(IMPOSTOR_SEE_MEN.get(str(spec[0]), 1.0)))





	if look.has("dither"):
		m.set_shader_parameter("imp_dither", look["dither"])
		m.set_shader_parameter("imp_alpha_mip", look.get("alpha_mip", 0.35))
	if look.has("ground"):
		m.set_shader_parameter("imp_ground", look["ground"])
		m.set_shader_parameter("imp_tint_dry", look["tint_dry"])
		m.set_shader_parameter("imp_foot", look["foot"])
		m.set_shader_parameter("imp_shadow", look["shadow"])
		if runs.size() > 1:
			m.set_shader_parameter("imp_dry_first", runs[1].x)
			m.set_shader_parameter("imp_dry_count", runs[1].y)



		var decks: Array[ShaderMaterial] = []
		if _arena != null:
			decks = _arena.deck_materials()
		if not decks.is_empty():
			for k: String in GRASS_PATCH_KEYS:
				var v: Variant = decks[0].get_shader_parameter(k)
				if v != null:
					m.set_shader_parameter(k, v)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)





	var rows_n: = IMPOSTOR_BEND_ROWS if TreeBlast.flex_of(id) > 0.0 else 1
	var y0: = -0.25 * reach
	var y1: = tall + reach * 0.5
	for j in rows_n:
		var va: = float(j) / float(rows_n)
		var vb: = float(j + 1) / float(rows_n)
		var corners: = [Vector3( - reach, lerpf(y0, y1, va), - reach), Vector3(reach, lerpf(y0, y1, va), reach), 
			Vector3(reach, lerpf(y0, y1, vb), reach), Vector3( - reach, lerpf(y0, y1, vb), - reach)]
		var uvs: = [Vector2(0, 1.0 - va), Vector2(1, 1.0 - va), Vector2(1, 1.0 - vb), Vector2(0, 1.0 - vb)]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_color(Color.WHITE)
			st.set_normal(Vector3.BACK)
			st.set_uv(uvs[i])
			st.add_vertex(corners[i])
	var mesh: = st.commit()
	mesh.surface_set_material(0, m)
	return mesh



const IMPOSTOR_BEND_ROWS: = 6


static var old_imp_shadow: = UserArgs.args.has("--oldimpshadow")


static var old_imp_turn: = UserArgs.args.has("--oldimpturn")





static var old_imp_edge: = UserArgs.args.has("--oldimpedge")



const IMPOSTOR_SEE_MEN: = {"tallgrass": 0.55, "bale": 0.0}





const GRASS_PATCH_KEYS: = ["canopy_dry", "canopy_dry_scale", "canopy_dry_soft", 
	"canopy_short", "canopy_short_scale", "canopy_short_soft", "canopy_aerial_on", "canopy_aerial", 
	"canopy_aerial_metres", "canopy_aerial_offset", "canopy_aerial_dry"]




static func impostor_drawn(style_v: int, id: StringName) -> bool:
	if no_impostors or not IMPOSTOR.has(style_v):
		return false
	var spec: Array = IMPOSTOR[style_v].get(id, [])
	return not spec.is_empty() and not _imp_set(str(spec[0])).is_empty()




static func impostor_tint(style_v: int) -> Color:
	var pt: Color = PLANT_TINT.get(style_v, Color.WHITE)
	return Color(1.0 / maxf(pt.r, 0.01), 1.0 / maxf(pt.g, 0.01), 1.0 / maxf(pt.b, 0.01))




static func _imp_set(name: String) -> Dictionary:
	if _imp_sets.has(name):
		return _imp_sets[name]
	var out: = {}
	var dir: String = IMPOSTOR_DIR
	for d: String in IMPOSTOR_DIRS:
		if FileAccess.file_exists(d + name + ".json"):
			dir = d
			break
	var jpath: = dir + name + ".json"

	var plate: = dir + name + "_light.png"
	var lit: = ResourceLoader.exists(plate)
	var paths: = [dir + name + "_albedo.png", plate if lit else dir + name + "_normal.png", 
		dir + name + "_sil.png"]
	var ok: = FileAccess.file_exists(jpath)
	for pth: String in paths:
		ok = ok and ResourceLoader.exists(pth)
	if ok:
		var fr: Variant = JSON.parse_string(FileAccess.get_file_as_string(jpath))
		if fr is Dictionary:
			out = {"frame": fr, "albedo": load(paths[0]), "normal": load(paths[1]), "sil": load(paths[2]), 
				"shader": lit_impostor_shader() if lit else load("res://shaders/plant_impostor.gdshader")}
	_imp_sets[name] = out
	return out


static var _lit_impostor: Shader = null




static func lit_impostor_shader() -> Shader:
	if _lit_impostor == null:
		var code: = (load("res://shaders/plant_impostor.gdshader") as Shader).code
		var at: = code.find("render_mode")
		var nl: = code.find("\n", code.find(";", at))
		_lit_impostor = Shader.new()
		_lit_impostor.code = code.substr(0, nl + 1) + "#define IMP_LIT\n" + code.substr(nl + 1)
	return _lit_impostor


const PLANT_TINT: = {




	MatchConfig.Style.GRASS: Color(0.95, 0.86, 0.66), 
}





const WINTER_SHADER: = "res://shaders/winter_foliage.gdshader"



static var winter_mats: Array[ShaderMaterial] = []

var _winter_shader: Shader = null
var _winter_by_src: = {}

























const FARM_CANOPY: = {
	MatchConfig.Style.GRASS: {
		"leaf_dead": Color(0.3, 0.33, 0.21), "leaf_turn": 0.78, 
		"leaf_value": 0.6, "leaf_thin": 0.24, "snow_lie": 0.0, "snow_cling": 0.0, 
	}, 
	MatchConfig.Style.SNOW: {
		"leaf_dead": Color(0.21, 0.18, 0.15), "leaf_turn": 1.0, 
		"leaf_value": 0.46, "leaf_thin": 0.52, "snow_lie": 0.32, "snow_cling": 0.24, 
	}, 
}


func _farm_canopy() -> Dictionary:
	if _arena == null or not bool(_arena.get("is_farmland")):
		return {}
	return FARM_CANOPY.get(style, {})


func _winterise(mesh: Mesh) -> Mesh:
	var canopy: = _farm_canopy()
	if style != MatchConfig.Style.SNOW and canopy.is_empty():
		return mesh
	if _winter_shader == null:
		_winter_shader = load(WINTER_SHADER)
	if _winter_shader == null:
		return mesh
	var out: = mesh.duplicate() as ArrayMesh
	if out == null:
		return mesh
	for i in out.get_surface_count():
		var src: = out.surface_get_material(i)
		var m: = _winter_mat(src as BaseMaterial3D)
		for k in canopy:
			m.set_shader_parameter(k, canopy[k])
		out.surface_set_material(i, m)
	return out











func _winter_mat(src: BaseMaterial3D) -> ShaderMaterial:
	var key: = src.get_instance_id() if src != null else 0
	var have: ShaderMaterial = _winter_by_src.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = _winter_shader
	if src != null:
		var tex: = src.albedo_texture
		if tex != null:
			m.set_shader_parameter("tex", tex)
		m.set_shader_parameter("base_col", src.albedo_color)
		m.set_shader_parameter("rough", src.roughness)
		var cut: = src.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.set_shader_parameter("alpha_cut", 
			src.alpha_scissor_threshold if cut else 0.0)




		m.set_shader_parameter("leaf_card", 1.0 if cut else 0.0)
	_winter_by_src[key] = m
	if m not in winter_mats:
		winter_mats.append(m)
	return m








func flush() -> void :
	if _dirty.is_empty():
		return
	var pending: = _dirty.duplicate()
	_dirty.clear()
	for id in pending:
		if bool(pending[id]):
			_flush_compacted(id)
		else:
			_refill(id)




func _flush_compacted(id: StringName) -> void :
	for chunk: PlantChunk in _nodes.get(id, []):
		if not chunk.dirty:
			continue
		_submit_chunk(chunk)



func _submit_chunk(chunk: PlantChunk) -> void :
	if chunk.visible > 0:
		chunk.node.multimesh.buffer = chunk.buffer
	chunk.node.multimesh.visible_instance_count = chunk.visible
	chunk.node.visible = chunk.visible > 0
	chunk.dirty = false









func cull(keep: Callable) -> void :
	_keep = keep



	var sliced: = CampaignBuild.timing
	for id in _nodes:





		var rejected: = {}
		if keep.is_valid() or not _cleared.is_empty():
			var src: PackedFloat32Array = _all.get(id, PackedFloat32Array())
			for i in int(src.size() / STRIDE):
				if sliced and i % CULL_SLICE == CULL_SLICE - 1:
					await CampaignBuild.point(&"plant_cull")
				var o: = i * STRIDE
				var p: = Vector3(src[o + 3], src[o + 7], src[o + 11])

				if (keep.is_valid() and not keep.call(p)) or ( not _cleared.is_empty() and _in_cleared(p)):
					rejected[i] = true
		_culled[id] = rejected
		_dirty.erase(id)
		_refill(id)
		if sliced:
			await CampaignBuild.point(&"plant_cull")



const CULL_SLICE: = 192



func _in_cleared(p: Vector3) -> bool:
	for r: Rect2 in _cleared:
		if r.has_point(Vector2(p.x, p.z)):
			return true
	return false




func culled() -> bool:
	return _keep.is_valid()











func cull_within(area: Rect2, reject: Callable) -> void :
	_cull_area(area, func(p: Vector3) -> bool: return not reject.call(p), false)






func clear_within(area: Rect2) -> PackedInt32Array:

	_cleared.append(area)
	cull_within(area, func(_p: Vector3) -> bool: return true)
	var out: = PackedInt32Array()
	if _arena == null:
		return out
	var c: = area.get_center()
	for t: Dictionary in _trees_in(Vector3(c.x, 0.0, c.y), area.size.length() * 0.5):
		if bool(t.down) or not area.has_point(Vector2(t.at.x, t.at.z)):
			continue
		t.down = true
		var bid: = int(t.get("box", -1))
		if bid >= 0:
			_arena.remove_box(bid)
			out.append(bid)
	return out






func recull_within(area: Rect2, keep: Callable) -> void :
	_cull_area(area, keep, true)





func _cull_area(area: Rect2, keep: Callable, restore: bool) -> void :
	var c0: = int(floor(area.position.x / BLAST_CELL))
	var c1: = int(floor(area.end.x / BLAST_CELL))
	var d0: = int(floor(area.position.y / BLAST_CELL))
	var d1: = int(floor(area.end.y / BLAST_CELL))
	for id in _cells.keys():
		var grid: Dictionary = _cells[id]
		var src: PackedFloat32Array = _all[id]
		var dead: Dictionary = _gone.get(id, {})
		var culled: Dictionary = _culled.get(id, {})
		var fresh: = not _culled.has(id)
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				var here: PackedInt32Array = grid.get(Vector2i(cx, cz), 
					PackedInt32Array())
				for i in here:
					var was: = culled.has(i)
					if was and not restore:
						continue
					var o: = i * STRIDE
					var p: = Vector3(src[o + 3], src[o + 7], src[o + 11])
					if not area.has_point(Vector2(p.x, p.z)):
						continue

					var out: bool = not keep.call(p) or (restore and not _cleared.is_empty() and _in_cleared(p))
					if out == was:
						continue
					if out:
						culled[i] = true
						if fresh:
							_culled[id] = culled
							fresh = false
						if not dead.has(i) and not _remove_original(id, i):
							_dirty[id] = false
					else:
						culled.erase(i)
						if not dead.has(i) and not _restore_original(id, i):
							_dirty[id] = false
	if not _dirty.is_empty():
		set_process(true)












func _refill(id: StringName) -> void :
	if not _nodes.has(id):
		return
	var src: PackedFloat32Array = _all[id]
	var dead: Dictionary = _gone.get(id, {})
	var culled: Dictionary = _culled.get(id, {})
	var rows: = int(src.size() / STRIDE)
	var forward: = PackedInt32Array()
	var owners: = PackedInt32Array()
	forward.resize(rows)
	owners.resize(rows)
	forward.fill(-1)
	var chunks: Array = _nodes[id]
	for ci in chunks.size():
		var chunk: PlantChunk = chunks[ci]
		chunk.inverse.fill(-1)
		var kept: = 0
		for original in chunk.originals:
			owners[original] = ci
			if dead.has(original) or culled.has(original):
				continue
			for k in STRIDE:
				chunk.buffer[kept * STRIDE + k] = src[original * STRIDE + k]
			forward[original] = kept
			chunk.inverse[kept] = original
			kept += 1
		chunk.visible = kept


		_submit_chunk(chunk)
	_slot_for_original[id] = forward
	_chunk_for_original[id] = owners


	if _near_of.has(id):
		var nodes: Array = _near_of[id]
		for i in nodes.size():
			var mi = nodes[i]
			if mi != null and is_instance_valid(mi) and (mi as Node).get_parent() == _near_root:
				(mi as Node3D).visible = not (dead.has(i) or culled.has(i))








func _remove_original(id: StringName, original: int) -> bool:
	if _near_of.has(id):
		_near_show(id, original, false)
	if not _nodes.has(id) or not _slot_for_original.has(id)\
	or not _chunk_for_original.has(id):
		return false
	var forward: PackedInt32Array = _slot_for_original[id]
	var owners: PackedInt32Array = _chunk_for_original[id]
	if original < 0 or original >= forward.size() or original >= owners.size():
		return false
	var slot: int = forward[original]
	if slot < 0:
		return true
	var chunks: Array = _nodes[id]
	var ci: int = owners[original]
	if ci < 0 or ci >= chunks.size():
		return false
	var chunk: PlantChunk = chunks[ci]
	var visible: = chunk.visible
	if visible <= 0 or slot >= visible:
		return false
	var last: = visible - 1
	if slot != last:
		var moved_original: int = chunk.inverse[last]
		if moved_original < 0:
			return false
		var dst: = slot * STRIDE
		var src: = last * STRIDE
		for k in STRIDE:
			chunk.buffer[dst + k] = chunk.buffer[src + k]
		forward[moved_original] = slot
		chunk.inverse[slot] = moved_original
	forward[original] = -1
	chunk.inverse[last] = -1
	_slot_for_original[id] = forward
	chunk.visible = last
	chunk.dirty = true

	if not _dirty.has(id):
		_dirty[id] = true
	return true







func _restore_original(id: StringName, original: int) -> bool:
	if _near_of.has(id):
		_near_show(id, original, true)
	if not _nodes.has(id) or not _slot_for_original.has(id)\
	or not _chunk_for_original.has(id):
		return false
	var forward: PackedInt32Array = _slot_for_original[id]
	var owners: PackedInt32Array = _chunk_for_original[id]
	if original < 0 or original >= forward.size() or original >= owners.size():
		return false
	if forward[original] >= 0:
		return true
	var chunks: Array = _nodes[id]
	var ci: int = owners[original]
	if ci < 0 or ci >= chunks.size():
		return false
	var chunk: PlantChunk = chunks[ci]
	var slot: = chunk.visible
	if slot >= chunk.originals.size():
		return false
	var src: PackedFloat32Array = _all[id]
	var dst: = slot * STRIDE
	var o: = original * STRIDE
	for k in STRIDE:
		chunk.buffer[dst + k] = src[o + k]
	forward[original] = slot
	chunk.inverse[slot] = original
	_slot_for_original[id] = forward
	chunk.visible = slot + 1
	chunk.dirty = true
	if not _dirty.has(id):
		_dirty[id] = true
	return true











const TREE_BLAST: = 1.15


const TREE_POWER: = 0.34



const SCRUB_BLAST: = 0.95











static var blast_cost: = PackedInt64Array([0, 0, 0, 0, 0, 0, 0])

















static var low_spread: bool = not SpeedSwitch.old("plantpass")


const LOW_PUMP_US: = 1500
const LOW_SLICE: = 1200
const LOW_JOBS_MAX: = 48

var _low_jobs: Array = []

var low_taken: = 0
var low_done: = 0


func blast(at: Vector3, radius: float, power: float, 
		ramming: = false, shake: = true) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var bt0: = Time.get_ticks_usec()





	if blast_fx != null and not ramming and shake:
		blast_fx.blast(at, radius, power)

	if ramming and ( not logs.is_empty() or not _falling.is_empty()):
		_crush_logs(at, radius)



	var bt1: = Time.get_ticks_usec()
	if power < TREE_POWER:
		_blow_grass(at, radius * GRASS_BLOW)
		blast_cost = PackedInt64Array([bt1 - bt0, 0, Time.get_ticks_usec() - bt1, 0, 0, 0, 0])
		return out
	var reach: = radius * TREE_BLAST
	for t in _trees_in(at, reach):
		if t.down:
			continue
		var d: Vector3 = t.at - at
		d.y = 0.0
		var dist: = d.length()
		if dist > reach:
			continue
		t.down = true
		felled += 1
		var id: StringName = t.id
		if not _gone.has(id):
			_gone[id] = {}
		_gone[id][int(t.index)] = true
		_blast_keep(id, int(t.index))
		if not _remove_original(id, int(t.index)):
			_dirty[id] = false
		_foot_gone(id, int(t.index))
		_topple(id, int(t.index), 
			d if dist > 0.05 else Vector3(1.0, 0.0, 0.0), 
			clampf(1.0 - dist / maxf(reach, 0.01), 0.0, 1.0))





		var rect: Rect2 = _arena.remove_box(int(t.box))
		if rect.size.x > 0.0:
			out.append({"box": int(t.box), "rect": rect})


		var sh = t.get("shape")
		if sh != null and is_instance_valid(sh):
			(sh as Node).queue_free()








	var bt2: = Time.get_ticks_usec()
	var looked: = 0
	var taken: = 0
	var cells_read: = 0
	var scrub_reach: = radius * SCRUB_BLAST
	var r2: = scrub_reach * scrub_reach
	var c0: = int(floor((at.x - scrub_reach) / BLAST_CELL))
	var c1: = int(floor((at.x + scrub_reach) / BLAST_CELL))
	var d0: = int(floor((at.z - scrub_reach) / BLAST_CELL))
	var d1: = int(floor((at.z + scrub_reach) / BLAST_CELL))

	var spread: = low_spread and not Game.in_nuke_ring and _low_jobs.size() < LOW_JOBS_MAX
	if spread:
		cells_read = _low_queue(at, r2, c0, c1, d0, d1)
	for id in ([] if spread else _cells.keys()):
		if _foot_ids.has(id):
			continue
		var grid: Dictionary = _cells[id]
		var src: PackedFloat32Array = _all[id]
		var dead: Dictionary = _gone.get(id, {})
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				var here: PackedInt32Array = grid.get(Vector2i(cx, cz), 
					PackedInt32Array())
				looked += here.size()
				cells_read += 1
				for i in here:
					if dead.has(i):
						continue
					var o: = i * STRIDE
					var dx: float = src[o + 3] - at.x
					var dz: float = src[o + 11] - at.z
					if dx * dx + dz * dz > r2:
						continue


					if not _gone.has(id):
						_gone[id] = {}
						dead = _gone[id]
					dead[i] = true
					taken += 1
					if not _remove_original(id, i):
						_dirty[id] = false

	blast_cost = PackedInt64Array([bt1 - bt0, bt2 - bt1, 0, Time.get_ticks_usec() - bt2, looked, taken, cells_read])


	if blast3d and not ramming:
		_blast_swap(at, radius)





	if not _dirty.is_empty():
		set_process(true)
	return out




func _low_queue(at: Vector3, r2: float, c0: int, c1: int, d0: int, d1: int) -> int:
	var home: = Vector2i(int(floor(at.x / BLAST_CELL)), int(floor(at.z / BLAST_CELL)))
	var first: Array = []
	var rest: Array = []
	for id in _cells.keys():
		if _foot_ids.has(id):
			continue
		var grid: Dictionary = _cells[id]
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				var key: = Vector2i(cx, cz)
				if not grid.has(key):
					continue
				if key == home:
					first.append([id, key])
				else:
					rest.append([id, key])
	first.append_array(rest)
	if first.is_empty():
		return 0
	_low_jobs.append({"at": at, "r2": r2, "units": first, "i": 0, "off": 0})
	return first.size()



func low_owed() -> bool:
	return not _low_jobs.is_empty()




func pump_low(budget_us: int) -> bool:
	if _low_jobs.is_empty():
		return false
	var t0: = Time.get_ticks_usec()
	while not _low_jobs.is_empty():
		var j: Dictionary = _low_jobs[0]
		var units: Array = j.units
		var ui: int = j.i
		if ui >= units.size():
			_low_jobs.pop_front()
			low_done += 1
			continue
		var u: Array = units[ui]
		var id: StringName = u[0]
		var grid: Dictionary = _cells.get(id, {})
		var here: PackedInt32Array = grid.get(u[1], PackedInt32Array())
		var from: int = j.off
		var to: = mini(from + LOW_SLICE, here.size())
		if _all.has(id) and to > from:
			var at: Vector3 = j.at
			var r2: float = j.r2
			var src: PackedFloat32Array = _all[id]
			var dead: Dictionary = _gone.get(id, {})
			for k in range(from, to):
				var i: = here[k]
				if dead.has(i):
					continue
				var o: = i * STRIDE
				var dx: float = src[o + 3] - at.x
				var dz: float = src[o + 11] - at.z
				if dx * dx + dz * dz > r2:
					continue
				if not _gone.has(id):
					_gone[id] = {}
					dead = _gone[id]
				dead[i] = true
				low_taken += 1
				if not _remove_original(id, i):
					_dirty[id] = false
		if to >= here.size():
			j.i = ui + 1
			j.off = 0
		else:
			j.off = to
		if Time.get_ticks_usec() - t0 >= budget_us:
			break
	if not _dirty.is_empty():
		set_process(true)
	return true



func finish_low() -> void :
	while pump_low(1000000):
		pass







































func _topple(id: StringName, index: int, away: Vector3, force: float, uproot: = false) -> Dictionary:
	var chunks: Array = _nodes.get(id, [])
	if chunks.is_empty():
		return {}


	var mmi: MultiMeshInstance3D = (chunks[0] as PlantChunk).node
	var src: PackedFloat32Array = _all[id]
	var o: = index * STRIDE
	if o + STRIDE > src.size():
		return {}
	var basis: = Basis(
		Vector3(src[o + 0], src[o + 4], src[o + 8]), 
		Vector3(src[o + 1], src[o + 5], src[o + 9]), 
		Vector3(src[o + 2], src[o + 6], src[o + 10]))
	var origin: = Vector3(src[o + 3], src[o + 7], src[o + 11])
	var f: = _fall_plan(id, basis, origin, away, force, uproot)
	var imp: bool = _imp_ids.has(id)


	var mesh: Mesh = _src_mesh.get(id, mmi.multimesh.mesh)






	var fall3d: = _fall_mesh(id, index, basis)
	if not fall3d.is_empty():
		var yaw: = float(fall3d.turn) * PI * 0.5 + _canopy_turn_now()
		var kk: = float(fall3d.k)
		f["mesh_rest"] = Basis(Vector3.UP, yaw).scaled(Vector3.ONE * kk)
		f["copy"] = str(fall3d.kind)
		f["copy_of"] = [id, index, basis]
		f["copy_near"] = fall3d.copy

		var tone: = Color(src[o + 12], src[o + 13], src[o + 14]) if _tone_of.has(id) else Color.WHITE

		var fnode: = _fall_node(fall3d.copy, -1000000.0 if uproot else _fall_cut_h(id, kk, float(f.sy)), tone)
		add_child(fnode)
		fnode.transform = _fall_xf(f, float(f.ang))
		f["node"] = fnode
		if not uproot:
			_add_stump(f)
		_falling.append(f)
		set_process(true)
		return f
	if not imp and not uproot:
		mesh = _cut_mesh(id, mesh, float(f.h) / maxf(float(f.sy), 1e-06))
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = imp
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_color(0, Color(src[o + 12], src[o + 13], src[o + 14], src[o + 15]))
	if imp:


		f["custom"] = Color(origin.x, origin.z, float(f.h), 1.0)
		mm.set_instance_custom_data(0, f.custom)
	var node: = MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = mmi.cast_shadow



	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(node)
	node.transform = _fall_xf(f, float(f.ang))
	f["node"] = node
	if not uproot:
		_add_stump(f)
	_falling.append(f)
	set_process(true)
	return f





func fall_kind(f: Dictionary) -> String:
	if f.has("mesh_rest"):
		return "3d " + str(f.get("copy", "near"))
	return "picture" if f.has("custom") else "scan"






static var log_cover: = not UserArgs.args.has("--nologcover")



const FALL_GRAV: = 9.81


const FALL_KICK_MIN: = 0.12
const FALL_KICK_HARD: = 0.55

const FALL_DRAG: = 0.04


const FALL_START: = 0.012


const FALL_REST: = 1.553
const FALL_REST_VAR: = 0.0175


const BOUNCE: = 0.2
const BOUNCE_2: = 0.1
const SETTLE_W: = 0.05
const FALL_SUBSTEP: = 1.0 / 120.0

const DRIFT: = 0.19
const ROLL: = 0.22







const CUT_TOP: = 1.08
const CUT_MIN: = 0.38
const CUT_MAX: = 0.75




func _cut_m(id: StringName) -> float:
	var tr: Vector2 = _cat()[id].get("trunk", Vector2(0.25, 3.0))
	return clampf(CUT_TOP - 2.0 * tr.x, CUT_MIN, CUT_MAX)







func _fall_plan(id: StringName, basis: Basis, origin: Vector3, away: Vector3, 
		force: float, uproot: = false) -> Dictionary:
	var e: Dictionary = _cat()[id]
	var size: Vector3 = e["size"]
	var k0: = float(e["fit_m"]) / maxf(size.y, 0.001)
	var sy: = basis.y.length()
	var scale: = sy / maxf(k0, 1e-06)
	var tr: Vector2 = e.get("trunk", Vector2(0.25, 3.0))

	var r: = float(e["bark_r"]) * scale if e.has("bark_r") else tr.x * scale
	var tall: = float(e["fit_m"]) * scale
	if _sway.has(id):
		tall = (_sway[id] as Vector2).x * sy


	var h: = 0.0 if uproot else _cut_m(id) * scale
	var hsh: = absi(hash(Vector2i(roundi(origin.x * 8.0), roundi(origin.z * 8.0))))
	var u1: = float(hsh & 1023) / 1023.0
	var u2: = float((hsh >> 10) & 1023) / 1023.0
	var u3: = float((hsh >> 20) & 1023) / 1023.0
	var dir: = Vector3(away.x, 0.0, away.z)
	if dir.length_squared() < 1e-06:
		dir = Vector3(1.0, 0.0, 0.0)
	dir = dir.normalized().rotated(Vector3.UP, (u1 - 0.5) * 2.0 * DRIFT)
	var f: = {
		"id": id, "rest": basis, "base": origin, "sy": sy, 
		"dir": dir, "axis": Vector3.UP.cross(dir).normalized(), 
		"pivot": origin + dir * r + Vector3.UP * h, 
		"r": r, "h": h, "tall": tall, "L": maxf(tall - h, 1.5), 
		"stop": FALL_REST + (u3 - 0.5) * 2.0 * FALL_REST_VAR, 
		"roll": (u2 - 0.5) * 2.0 * ROLL, 
		"ang": FALL_START, 
		"vel": FALL_KICK_MIN + FALL_KICK_HARD * clampf(force, 0.0, 1.0), 
		"hit": false, "bounces": 0, 



		"uproot": uproot, "sink": r * 0.5 if uproot else h * 0.6, 
	}
	if log_cover:
		f["log"] = _log_plan(f)
	return f



static func _sink_of(f: Dictionary) -> float:
	return float(f.get("sink", float(f.get("h", 0.0)) * 0.6))




func _fall_xf(f: Dictionary, ang: float) -> Transform3D:
	var t: = clampf(ang / maxf(float(f.stop), 0.01), 0.0, 1.0)
	var twist: = Basis(Vector3.UP, float(f.roll) * t * t * (3.0 - 2.0 * t))
	var fall: = Basis(f.axis, ang)
	var pivot: Vector3 = f.pivot

	return Transform3D(fall * twist * (f.get("mesh_rest", f.rest) as Basis), 
		pivot + fall * ((f.base as Vector3) - pivot))


func _process(delta: float) -> void :
	if not _dirty.is_empty():
		flush()
	if not _blast_swapped.is_empty():
		_blast_unswap()
	if _falling.is_empty() and _blast_swapped.is_empty():



		set_process(false)
		return
	var still: Array[Dictionary] = []
	for f in _falling:
		var ang: float = f.ang
		var vel: float = f.vel
		var a_g: = FALL_GRAV * 1.5 / float(f.L)
		var stop: float = f.stop
		var settled: = false
		var n: = clampi(ceili(delta / FALL_SUBSTEP), 1, 8)
		var dt: = delta / float(n)
		for _i in n:
			vel += (a_g * sin(ang) - FALL_DRAG * vel * absf(vel)) * dt
			ang += vel * dt
			if ang >= stop and vel > 0.0:
				ang = stop
				f.bounces = int(f.bounces) + 1
				if not f.hit:
					f.hit = true
					_impact(f, vel)
				vel = - vel * (BOUNCE if int(f.bounces) == 1 else BOUNCE_2)
				if int(f.bounces) >= 3 or absf(vel) < SETTLE_W:
					settled = true
					break
		var node: Node3D = f.node
		if settled:
			node.transform = _fall_xf(f, stop)
			_land(f)

			var lg_c: Dictionary = f.get("log", {})
			if crushed_sink_on and not lg_c.is_empty() and bool(lg_c.dead):
				_press(f, node)
			_lie_light(f, node)
			continue
		f.ang = ang
		f.vel = vel
		node.transform = _fall_xf(f, ang)
		still.append(f)
	_falling = still



func _lie_light(f: Dictionary, node: Node3D) -> void :
	var of: Array = f.get("copy_of", [])
	if of.is_empty() or node == null or node.get_child_count() == 0 or not (node.get_child(0) is MeshInstance3D):
		return
	var light: = _fall_mesh(of[0], int(of[1]), of[2], "fall") if str(f.get("copy", "")) == "near" else {}
	felled_light.near_now = _near
	felled_light.add(node.get_child(0) as MeshInstance3D, f.get("copy_near", {}) if not light.is_empty() else {}, 
		light.copy if not light.is_empty() else {})



func _impact(f: Dictionary, vel: float) -> void :
	var crown: = _crown_point(f)
	var q: = clampf(vel / 2.2, 0.25, 1.0)
	if blast_fx != null:
		var id: StringName = f.id
		var g: StringName = blast_fx._group(id)
		var shed: Dictionary = TreeBlast.SHED_SNOW if style == MatchConfig.Style.SNOW\
		else TreeBlast.SHED
		var look: Array[Color] = blast_fx._look(id)
		var tall: float = f.tall
		blast_fx.shed_hull(crown, crown + Vector3.UP * 0.2, maxf(tall * 0.12, 0.8), 
			maxf(tall * 0.22, 1.5), q, int(float(shed.get(g, 40.0)) * 0.55 * q), 
			look[0], look[1])
	if on_log.is_valid():
		on_log.call(f, &"impact")



func _crown_point(f: Dictionary) -> Vector3:
	var along: Vector3 = Basis(f.axis, float(f.stop)) * Vector3.UP
	var p: Vector3 = (f.pivot as Vector3) + along * (float(f.L) * 0.66)
	return Vector3(p.x, 0.0, p.z)






var _stump_mm: MultiMesh = null
var _stump_n: = 0




func _add_stump(f: Dictionary) -> void :
	if _stump_mm == null:
		_make_stumps()
	var base: Vector3 = f.base
	var r: float = f.r
	var hsh: = absi(hash(Vector2i(roundi(base.x * 8.0), roundi(base.z * 8.0)) + Vector2i(7, 3)))


	var dir: Vector3 = f.dir
	var yaw: = atan2( - dir.z, dir.x) + (float(hsh & 1023) / 1023.0 - 0.5) * 0.6
	var xf: = Transform3D(Basis(Vector3.UP, yaw)
		.scaled(Vector3(r * 1.04, float(f.h), r * 1.04)), base)
	if _stump_n >= _stump_mm.instance_count:
		var keep: = _stump_mm.buffer
		_stump_mm.instance_count = maxi(_stump_mm.instance_count * 2, 32)
		var buf: = _stump_mm.buffer


		if buf.size() >= keep.size() and not buf.is_empty():
			for i in keep.size():
				buf[i] = keep[i]
			_stump_mm.buffer = buf
	_stump_mm.set_instance_transform(_stump_n, xf)
	_stump_mm.set_instance_color(_stump_n, STUMP_TONE.get(style, Color.WHITE)
		* (0.9 + 0.2 * float((hsh >> 10) & 1023) / 1023.0))
	_stump_n += 1
	_stump_mm.visible_instance_count = _stump_n




const STUMP_TONE: = {
	MatchConfig.Style.DESERT: Color(1.08, 1.03, 0.96), 
	MatchConfig.Style.SNOW: Color(0.94, 0.95, 0.99), 
}


func _make_stumps() -> void :
	_stump_mm = MultiMesh.new()
	_stump_mm.transform_format = MultiMesh.TRANSFORM_3D
	_stump_mm.use_colors = true
	_stump_mm.mesh = _stump_mesh()
	_stump_mm.instance_count = 32
	_stump_mm.visible_instance_count = 0
	var half: float = float(_arena.get("half")) if _arena != null else 2000.0
	_stump_mm.custom_aabb = AABB(Vector3( - half, -1.0, - half), Vector3(half * 2.0, 4.0, half * 2.0))

	if stump_bark_on:
		var path: String = STUMP_BARK_SNOW if style == MatchConfig.Style.SNOW\
		else (STUMP_BARK_AUTUMN if Autumn.on else STUMP_BARK_ANY)
		var bark: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
		if bark != null:
			_stump_mm.mesh = _stump_mesh(bark)
	var node: = MultiMeshInstance3D.new()
	node.name = "Stumps"
	node.multimesh = _stump_mm
	node.custom_aabb = _stump_mm.custom_aabb
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(node)









func warm_felling(holder: Node3D) -> int:
	var n: = 0
	for key in _fall_cache:
		var c: Dictionary = _fall_cache[key]
		if c.is_empty():
			continue
		var node: = _fall_node(c, 0.5)
		holder.add_child(node)
		node.position = Vector3(float(n % 4) * 1.5 - 2.25, 0.0, float(n / 4) * 1.5 - 1.5)
		node.rotation = Vector3(PI * 0.5, float(n) * 0.7, 0.0)
		n += 1
	if _stump_mm == null:
		_make_stumps()
	if _stump_mm != null and _stump_n == 0 and _stump_mm.instance_count > 0:
		_stump_mm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3(0.3, 0.5, 0.3)), holder.global_position))
		_stump_mm.visible_instance_count = 1
		_stump_warm = true
	return n



func unwarm_felling() -> void :
	if _stump_warm and _stump_mm != null:
		_stump_mm.visible_instance_count = _stump_n
	_stump_warm = false


var _stump_warm: = false








static var stump_bark_on: bool = not UserArgs.args.has("--oldstump")
const STUMP_BARK_AUTUMN: = "res://Assets/Terrain/Autumn/impostors/aoak_3d_AM299_002_Quercus_Robur_Bark_001_BaseColor.jpg"
const STUMP_BARK_SNOW: = "res://Assets/Terrain/Snow/impostors/wspruce04_3d_chvol9_sprucebark_diffuse.jpg"
const STUMP_BARK_ANY: = "res://Assets/defences/lowpoly/bunker_timber_pine_bark.png"

const STUMP_BARK_WRAP: = 2.0
const STUMP_BARK_UP: = 0.8








static func _stump_mesh(bark_tex: Texture2D = null) -> ArrayMesh:
	const N: int = 12
	var textured: = bark_tex != null
	var bark: = Color(0.34, 0.3, 0.26) if not textured else Color(0.95, 0.92, 0.88)
	var foot_c: = Color(0.26, 0.23, 0.2) if not textured else Color(0.66, 0.62, 0.58)
	var wood: = Color(0.66, 0.57, 0.44)
	var heart: = Color(0.5, 0.41, 0.3)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 20261001
	var foot: Array[Vector3] = []
	var mid: Array[Vector3] = []
	var rim: Array[Vector3] = []
	for i in N:
		var a: float = TAU * float(i) / float(N)
		var d: Vector3 = Vector3(cos(a), 0.0, sin(a))
		foot.append(d * rng.randf_range(1.22, 1.38) + Vector3.UP * -0.05)
		mid.append(d * rng.randf_range(1.0, 1.08) + Vector3.UP * 0.22)


		rim.append(d * rng.randf_range(0.9, 1.0) + Vector3.UP * (rng.randf_range(0.66, 0.9)
			+ 0.1 * maxf(d.x, 0.0)))
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in N:
		var j: int = (i + 1) % N

		var u_i: float = float(i) / float(N) * STUMP_BARK_WRAP
		var u_j: float = float(i + 1) / float(N) * STUMP_BARK_WRAP
		for ring: Array in [[foot, mid, foot_c, bark], [mid, rim, bark, bark]]:
			var lo: Array = ring[0]
			var hi: Array = ring[1]
			var n_i: = Vector3(lo[i].x, 0.0, lo[i].z).normalized()
			var n_j: = Vector3(lo[j].x, 0.0, lo[j].z).normalized()
			var uv: Array = [Vector2(u_i, 1.0 - lo[i].y * STUMP_BARK_UP), Vector2(u_j, 1.0 - lo[j].y * STUMP_BARK_UP), 
				Vector2(u_j, 1.0 - hi[j].y * STUMP_BARK_UP), Vector2(u_i, 1.0 - hi[i].y * STUMP_BARK_UP)]
			_stump_tri(st, [lo[i], lo[j], hi[j]], [n_i, n_j, n_j], [ring[2], ring[2], ring[3]], 
				[uv[0], uv[1], uv[2]] if textured else [])
			_stump_tri(st, [lo[i], hi[j], hi[i]], [n_i, n_j, n_i], [ring[2], ring[3], ring[3]], 
				[uv[0], uv[2], uv[3]] if textured else [])

	var mesh: = ArrayMesh.new()
	if textured:
		st.commit(mesh)
		var side: = StandardMaterial3D.new()
		side.albedo_texture = bark_tex
		side.vertex_color_use_as_albedo = true
		side.vertex_color_is_srgb = true
		side.roughness = 0.95
		side.cull_mode = BaseMaterial3D.CULL_DISABLED
		mesh.surface_set_material(0, side)
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var c: = Vector3(0.05, 0.76, 0.0)
	for i in N:
		var j: int = (i + 1) % N
		_stump_tri(st, [rim[i], rim[j], c], [Vector3.UP, Vector3.UP, Vector3.UP], [wood, wood, heart])

	for i in [0, 1, 2, 5, 9]:
		var j: int = (i + 1) % N
		var base_mid: Vector3 = (rim[i] + rim[j]) * 0.5
		var tip: Vector3 = base_mid * rng.randf_range(0.55, 0.85)\
		+ Vector3.UP * rng.randf_range(1.05, 1.45)
		var n: = Vector3(base_mid.x, 0.0, base_mid.z).normalized()
		_stump_tri(st, [rim[i], base_mid.lerp(rim[j], 0.35), tip], [n, n, n], 
			[wood, wood, wood.lightened(0.08)])
	st.commit(mesh)
	var mat: = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true


	mat.vertex_color_is_srgb = true
	mat.roughness = 0.93
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
	return mesh


static func _stump_tri(st: SurfaceTool, p: Array, n: Array, c: Array, uv: Array = []) -> void :
	for k in 3:
		st.set_color(c[k])
		st.set_normal(n[k])
		if not uv.is_empty():
			st.set_uv(uv[k])
		st.add_vertex(p[k])






var _cut_meshes: = {}


var _imp_ids: = {}


static var old_tree_cut: = UserArgs.args.has("--oldtreecut")



const CUT_END: = 0.35















func _cut_mesh(id: StringName, src: Mesh, h_model: float) -> Mesh:
	if _cut_meshes.has(id):
		return _cut_meshes[id]
	var t0: = Time.get_ticks_usec()
	var surfaces: Array = []
	var cx: = 0.0
	var cz: = 0.0
	var cn: = 0
	var band: = h_model * 1.6
	for si in src.get_surface_count():
		var arr: = MeshRead.arrays(src, si)
		surfaces.append(arr)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for p in v:
			if p.y > h_model and p.y < band:
				cx += p.x
				cz += p.z
				cn += 1
	var cap: = Vector3(cx / cn, h_model, cz / cn) if cn > 0 else Vector3(0.0, h_model, 0.0)
	var out: = ArrayMesh.new()
	for si in surfaces.size():
		var arr: Array = surfaces[si]
		if not old_tree_cut and src.surface_get_primitive_type(si) == Mesh.PRIMITIVE_TRIANGLES:
			_cut_keep(arr, h_model)
		else:
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for i in v.size():
				if v[i].y < h_model:
					v[i] = cap
			arr[Mesh.ARRAY_VERTEX] = v

		var fmt: int = (src as ArrayMesh).surface_get_format(si) if src is ArrayMesh else 0
		var flags: = 0
		for c in 4:
			var shift: int = Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + c * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << shift)
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arr, [], {}, flags)
		out.surface_set_material(si, _still_mat(src.surface_get_material(si)))
	out.custom_aabb = src.get_aabb()
	_cut_meshes[id] = out
	cut_ms += (Time.get_ticks_usec() - t0) / 1000.0
	return out





static func _cut_keep(arr: Array, h: float) -> void :
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: = PackedInt32Array()
	if arr[Mesh.ARRAY_INDEX] != null:
		idx = arr[Mesh.ARRAY_INDEX]
	if idx.is_empty():
		idx.resize(v.size())
		for i in v.size():
			idx[i] = i
	var keep: = PackedInt32Array()

	var rim: Array[Vector2i] = []
	for t in range(0, idx.size() - 2, 3):
		var a: = idx[t]
		var b: = idx[t + 1]
		var c: = idx[t + 2]
		var la: = v[a].y < h
		var lb: = v[b].y < h
		var lc: = v[c].y < h
		if la and lb and lc:
			continue
		keep.append(a)
		keep.append(b)
		keep.append(c)
		if la and lb:
			rim.append(Vector2i(a, b))
		elif lb and lc:
			rim.append(Vector2i(b, c))
		elif lc and la:
			rim.append(Vector2i(c, a))
	for i in v.size():
		if v[i].y < h:
			v[i] = Vector3(v[i].x, h, v[i].z)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_INDEX] = keep
	_cut_close(arr, rim)









static func _cut_close(arr: Array, rim: Array[Vector2i]) -> void :
	if rim.is_empty():
		return
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n0: = v.size()


	var node: = {}
	var links: Array[PackedInt32Array] = []
	var edges: Array[Vector2i] = []
	var ends: Array[Vector2i] = []
	var seen: = {}
	for e in rim:
		var pair: = Vector2i(-1, -1)
		for j in 2:
			var i: = e.x if j == 0 else e.y
			var k: = Vector2i(roundi(v[i].x * 10000.0), roundi(v[i].z * 10000.0))
			if not node.has(k):
				node[k] = links.size()
				links.append(PackedInt32Array())
			pair[j] = int(node[k])
		var key: = Vector2i(mini(pair.x, pair.y), maxi(pair.x, pair.y))
		if pair.x == pair.y or seen.has(key):
			continue
		seen[key] = true
		links[pair.x].append(edges.size())
		links[pair.y].append(edges.size())
		edges.append(e)
		ends.append(pair)


	var loop_of: = PackedInt32Array()
	loop_of.resize(links.size())
	loop_of.fill(-1)
	var caps: Array[PackedInt32Array] = []
	for s in links.size():
		if loop_of[s] >= 0:
			continue
		loop_of[s] = caps.size()
		var here: = PackedInt32Array([s])
		var mine: = {}
		var closed: = true
		var q: = 0
		while q < here.size():
			var nd: = here[q]
			q += 1
			closed = closed and links[nd].size() == 2
			for ei in links[nd]:
				mine[ei] = true
				for o in [ends[ei].x, ends[ei].y]:
					if loop_of[o] < 0:
						loop_of[o] = caps.size()
						here.append(o)
		caps.append(PackedInt32Array(mine.keys()) if closed and here.size() >= 3
			else PackedInt32Array())
	var nrm: = PackedVector3Array()
	if arr[Mesh.ARRAY_NORMAL] != null:
		nrm = arr[Mesh.ARRAY_NORMAL]
	var uv: = PackedVector2Array()
	if arr[Mesh.ARRAY_TEX_UV] != null:
		uv = arr[Mesh.ARRAY_TEX_UV]
	var tan: = PackedFloat32Array()
	if arr[Mesh.ARRAY_TANGENT] != null:
		tan = arr[Mesh.ARRAY_TANGENT]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]


	var rest: = {}
	var each: = {}
	for ch: int in [Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0, 
			Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3, 
			Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		if arr[ch] != null and (arr[ch] as Variant).size() >= n0:
			each[ch] = (arr[ch] as Variant).size() / n0
			rest[ch] = arr[ch]
			arr[ch] = null
	for mine in caps:
		if mine.is_empty():
			continue
		var mid: = Vector3.ZERO
		var mid_uv: = Vector2.ZERO
		for ei in mine:
			mid += v[edges[ei].x] + v[edges[ei].y]
			if not uv.is_empty():
				mid_uv += uv[edges[ei].x] + uv[edges[ei].y]
		mid /= float(mine.size() * 2)
		mid_uv /= float(mine.size() * 2)
		var r: = 0.0
		for ei in mine:
			r += Vector2(v[edges[ei].x].x - mid.x, v[edges[ei].x].z - mid.z).length()
		r /= float(mine.size())
		if r < 0.001:
			continue
		var tip: = mid + Vector3.UP * (r * CUT_END)
		for ei in mine:
			var a: = edges[ei].x
			var b: = edges[ei].y


			if (v[b] - v[a]).cross(tip - v[a]).y < 0.0:
				var t: = a
				a = b
				b = t
			var face: = - ((v[b] - v[a]).cross(tip - v[a])).normalized()
			for corner in 3:
				var from: = a if corner == 0 else b if corner == 1 else a
				var p: = tip if corner == 2 else v[from]
				idx.append(v.size())
				v.append(p)
				if not nrm.is_empty():
					nrm.append(face)
				if not uv.is_empty():
					uv.append(mid_uv if corner == 2 else uv[from])
				if not tan.is_empty():
					var tv: = Vector3(tan[from * 4], tan[from * 4 + 1], tan[from * 4 + 2])
					tv = (tv - face * tv.dot(face)).normalized()
					if not tv.is_finite() or tv.length_squared() < 0.5:
						tv = face.cross(Vector3.FORWARD).normalized()
					tan.append_array(PackedFloat32Array([tv.x, tv.y, tv.z, tan[from * 4 + 3]]))
				for ch: int in rest:
					var w: int = each[ch]
					for k in w:
						rest[ch].append(rest[ch][from * w + k])
	arr[Mesh.ARRAY_VERTEX] = v
	if not nrm.is_empty():
		arr[Mesh.ARRAY_NORMAL] = nrm
	if not uv.is_empty():
		arr[Mesh.ARRAY_TEX_UV] = uv
	if not tan.is_empty():
		arr[Mesh.ARRAY_TANGENT] = tan
	arr[Mesh.ARRAY_INDEX] = idx
	for ch: int in rest:
		arr[ch] = rest[ch]











var _still_mats: = {}
static var old_fell_sway: = UserArgs.args.has("--oldfellsway")


func _still_mat(m: Material) -> Material:
	var sm: = m as ShaderMaterial
	if old_fell_sway or sm == null:
		return m
	var top: Variant = sm.get_shader_parameter(&"tree_top")
	if top == null or float(top) <= 0.0:
		return m
	if not _still_mats.has(sm.get_instance_id()):
		var still: = sm.duplicate() as ShaderMaterial
		still.set_shader_parameter(&"tree_top", 0.0)
		_still_mats[sm.get_instance_id()] = still
	return _still_mats[sm.get_instance_id()]



var cut_ms: = 0.0


























var logs: Array[Dictionary] = []



var on_log: Callable = Callable()


const LOG_SHARE: = 0.62
const LOG_MIN: = 2.2
const LOG_MAX: = 9.0

const LOG_MIN_HALF: = 0.24
const LOG_PAD: = 0.05



const LOG_TOP: = Vector2(0.7, 1.24)

const LOG_SLOT_INSET: = 0.55

const LOG_CELL: = 16.0
var _log_cells: = {}
var _log_bodies: = {}
var _log_seq: = 0


func _log_plan(f: Dictionary) -> Dictionary:
	var dir: Vector3 = f.dir
	var r: float = f.r
	var base: Vector3 = f.base
	var pivot: Vector3 = f.pivot
	var half_w: = maxf(r, LOG_MIN_HALF) + LOG_PAD
	var reach: = clampf(float(f.L) * LOG_SHARE, LOG_MIN, LOG_MAX)
	var a: = Vector3(base.x, 0.0, base.z) - dir * r
	var b: = Vector3(pivot.x, 0.0, pivot.z) + dir * reach
	var length: = a.distance_to(b)
	var centre: = (a + b) * 0.5



	var rise: = sin(PI * 0.5 - float(f.stop)) * reach * 0.5
	var top: = clampf(float(f.h) + 2.0 * r + rise, LOG_TOP.x, LOG_TOP.y)
	var basis: = Basis(Vector3.UP, atan2(dir.x, dir.z))
	_log_seq += 1
	var lg: = {
		"n": _log_seq, "centre": centre, "dir": dir, "basis": basis, 
		"half_w": half_w, "len": length, "top": top, 
		"rect": _oriented_rect(centre, dir, half_w, length * 0.5), 
		"slots": [], "shape": null, "landed": false, "dead": false, 
		"fall": f, 
	}
	lg["slots"] = _log_slots(lg)
	return lg


static func _oriented_rect(centre: Vector3, dir: Vector3, half_w: float, 
		half_l: float) -> Rect2:
	var ex: = absf(dir.x) * half_l + absf(dir.z) * half_w
	var ez: = absf(dir.z) * half_l + absf(dir.x) * half_w
	return Rect2(centre.x - ex, centre.z - ez, ex * 2.0, ez * 2.0)






func _log_slots(lg: Dictionary) -> Array:
	var out: Array = []
	var dir: Vector3 = lg.dir
	var centre: Vector3 = lg.centre
	var half_w: float = lg.half_w
	var top: float = lg.top
	var perp: = Vector3(dir.z, 0.0, - dir.x)
	var usable: = maxf(float(lg.len) * 0.5 - LOG_SLOT_INSET, 0.0)
	var count: = maxi(1, int(floor(usable * 2.0 / CoverSystem.LOW_SPACING)) + 1)
	var edge: = (float(_arena.get("half")) - 1.1) if _arena != null else 1000000000.0
	for side: float in [-1.0, 1.0]:
		var n: = perp * side
		for i in count:
			var s: = lerpf( - usable, usable, float(i) / float(count - 1)) if count > 1 else 0.0
			var on: = centre + dir * s
			var at: = on + n * (half_w + CoverSystem.STANDOFF)
			if absf(at.x) > edge or absf(at.z) > edge:
				continue
			var cp: = CoverPoint.new()
			cp.kind = CoverPoint.Kind.LOW
			cp.position = at
			cp.normal = n
			cp.half_width = float(lg.len) * 0.5
			var lip: = Vector3(on.x, top, on.z) + n * half_w
			cp.set_mass_slab(lip, half_w * 2.0)
			cp.brace_at = lip
			cp.mount_at = lip
			out.append(cp)
	return out




func _land(f: Dictionary) -> void :
	var lg: Dictionary = f.get("log", {})
	if lg.is_empty() or bool(lg.dead) or bool(lg.landed):
		return
	lg.landed = true
	lg.shape = _log_shape(lg)
	_index_log(lg)
	logs.append(lg)
	if has_node(^"TreeFallStage"):
		print("[treefall] down: %.1f m of trunk at (%.1f, %.1f), top %.2f m, %d slots" % [
			float(lg.len), (lg.centre as Vector3).x, (lg.centre as Vector3).z, 
			float(lg.top), (lg.slots as Array).size()])
	if on_log.is_valid():
		on_log.call(lg, &"landed")




func _log_shape(lg: Dictionary) -> CollisionShape3D:
	var c: Vector3 = lg.centre
	var key: = Vector2i(floori(c.x / TRUNK_CHUNK), floori(c.z / TRUNK_CHUNK))
	var body: StaticBody3D = _log_bodies.get(key)
	if body == null:
		body = StaticBody3D.new()
		body.name = "Logs_%d_%d" % [key.x, key.y]
		body.collision_layer = 1
		body.collision_mask = 0
		add_child(body)
		_log_bodies[key] = body
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(float(lg.half_w) * 2.0, float(lg.top), float(lg.len))
	cs.shape = bs
	cs.transform = Transform3D(lg.basis, c + Vector3.UP * float(lg.top) * 0.5)
	body.add_child(cs)
	return cs


func _index_log(lg: Dictionary) -> void :
	var r: Rect2 = lg.rect
	for cx in range(floori(r.position.x / LOG_CELL), floori(r.end.x / LOG_CELL) + 1):
		for cz in range(floori(r.position.y / LOG_CELL), floori(r.end.y / LOG_CELL) + 1):
			var k: = Vector2i(cx, cz)
			if not _log_cells.has(k):
				_log_cells[k] = []
			(_log_cells[k] as Array).append(lg)




func log_slots() -> Array:
	var out: Array = []
	for lg in logs:
		if not bool(lg.dead):
			out.append_array(lg.slots)
	return out




func nav_blocks() -> Array:
	var out: Array = []
	for lg in logs:
		if bool(lg.dead):
			continue
		out.append({"at": lg.centre, "basis": lg.basis, 
			"size": Vector3(float(lg.half_w) * 2.0, float(lg.top), float(lg.len))})
	return out







func log_crossing(from: Vector3, to: Vector3, half_w: float) -> Dictionary:
	if _log_cells.is_empty():
		return {}
	var lo: = Vector2(minf(from.x, to.x), minf(from.z, to.z))
	var hi: = Vector2(maxf(from.x, to.x), maxf(from.z, to.z))
	var seen: = {}
	var found: Dictionary = {}
	var span: = Vector2.ZERO
	for cx in range(floori(lo.x / LOG_CELL), floori(hi.x / LOG_CELL) + 1):
		for cz in range(floori(lo.y / LOG_CELL), floori(hi.y / LOG_CELL) + 1):
			for lg: Dictionary in _log_cells.get(Vector2i(cx, cz), []):
				if bool(lg.dead) or seen.has(int(lg.n)):
					continue
				seen[int(lg.n)] = true
				var inv: Basis = (lg.basis as Basis).transposed()
				var c: Vector3 = lg.centre
				var pa: Vector3 = inv * (from - c)
				var pb: Vector3 = inv * (to - c)
				var a2: = Vector2(pa.x, pa.z)
				var b2: = Vector2(pb.x, pb.z)
				var ext: = Vector2(float(lg.half_w), float(lg.len) * 0.5)
				var grow: = Vector2(half_w, half_w)
				if not Arena._seg_hits_rect(a2, b2, - ext - grow, ext + grow):
					continue
				var t: = Arena._seg_rect_span(a2, b2, - ext, ext)
				if t.x > t.y:
					continue
				if not found.is_empty():
					return {"two": true}
				found = lg
				span = t
	if found.is_empty():
		return {}
	return {"log": found, "top": float(found.top), "span": span}




func log_alive(lg: Dictionary) -> bool:
	return not lg.is_empty() and not bool(lg.dead) and bool(lg.landed)






func _crush_logs(at: Vector3, reach: float) -> void :
	for f in _falling:
		var lg0: Dictionary = f.get("log", {})
		if not lg0.is_empty() and not bool(lg0.dead)\
		and _rect_gap(lg0, at) <= reach:
			lg0.dead = true
			logs_crushed += 1
	var gone: Array[Dictionary] = []
	for lg in logs:
		if bool(lg.dead) or _rect_gap(lg, at) > reach:
			continue
		gone.append(lg)
	for lg in gone:
		_retire_log(lg)
		logs_crushed += 1
		var f: Dictionary = lg.fall
		var node: Node3D = f.get("node")
		if node != null and is_instance_valid(node):
			_press(f, node)
		if on_log.is_valid():
			on_log.call(lg, &"gone")



var logs_crushed: = 0



static var crushed_sink_on: bool = not UserArgs.args.has("--oldcrushsink")

const CRUSH_FLAT: = 0.55




func _press(f: Dictionary, node: Node3D) -> void :
	node.position.y -= _sink_of(f)
	if crushed_sink_on and not f.has("custom"):
		node.transform = Transform3D(Basis.from_scale(Vector3(1.0, CRUSH_FLAT, 1.0)) * node.transform.basis, 
			node.transform.origin)



static func _rect_gap(lg: Dictionary, at: Vector3) -> float:
	var l: Vector3 = (lg.basis as Basis).transposed() * (at - (lg.centre as Vector3))
	var dx: = maxf(absf(l.x) - float(lg.half_w), 0.0)
	var dz: = maxf(absf(l.z) - float(lg.len) * 0.5, 0.0)
	return sqrt(dx * dx + dz * dz)


func _retire_log(lg: Dictionary) -> void :
	lg.dead = true
	var sh = lg.get("shape")
	if sh != null and is_instance_valid(sh):
		(sh as Node).queue_free()
	lg.shape = null
	_drop_same(logs, lg)
	var r: Rect2 = lg.rect
	for cx in range(floori(r.position.x / LOG_CELL), floori(r.end.x / LOG_CELL) + 1):
		for cz in range(floori(r.position.y / LOG_CELL), floori(r.end.y / LOG_CELL) + 1):
			var cell: Array = _log_cells.get(Vector2i(cx, cz), [])
			_drop_same(cell, lg)




static func _drop_same(arr: Array, lg: Dictionary) -> void :
	for i in range(arr.size() - 1, -1, -1):
		if is_same(arr[i], lg):
			arr.remove_at(i)










func _blow_grass(at: Vector3, reach: float) -> void :
	if reach <= 0.0:
		return
	var r2: = reach * reach
	var c0: = int(floor((at.x - reach) / BLAST_CELL))
	var c1: = int(floor((at.x + reach) / BLAST_CELL))
	var d0: = int(floor((at.z - reach) / BLAST_CELL))
	var d1: = int(floor((at.z + reach) / BLAST_CELL))
	for id: StringName in GRASS_CLUMPS:
		var grid: Dictionary = _cells.get(id, {})
		if grid.is_empty():
			continue
		var src: PackedFloat32Array = _all[id]
		if not _gone.has(id):
			_gone[id] = {}
		var dead: Dictionary = _gone[id]
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				for i in grid.get(Vector2i(cx, cz), PackedInt32Array()):
					if dead.has(i):
						continue
					var o: int = i * STRIDE
					var dx: float = src[o + 3] - at.x
					var dz: float = src[o + 11] - at.z
					if dx * dx + dz * dz > r2:
						continue
					dead[i] = true
					if not _remove_original(id, i):
						_dirty[id] = false


func trees_near(at: Vector3, reach: float) -> Array:
	var out: Array = []
	if _sway.is_empty() or reach <= 0.0:
		return out
	var r2: = reach * reach
	var c0: = int(floor((at.x - reach) / BLAST_CELL))
	var c1: = int(floor((at.x + reach) / BLAST_CELL))
	var d0: = int(floor((at.z - reach) / BLAST_CELL))
	var d1: = int(floor((at.z + reach) / BLAST_CELL))
	for id: StringName in _sway:
		var grid: Dictionary = _cells.get(id, {})
		if grid.is_empty():
			continue
		var src: PackedFloat32Array = _all[id]
		var dead: Dictionary = _gone.get(id, {})
		var culled: Dictionary = _culled.get(id, {})
		var info: Vector2 = _sway[id]
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				var here: PackedInt32Array = grid.get(Vector2i(cx, cz), 
					PackedInt32Array())
				for i in here:
					if dead.has(i) or culled.has(i):
						continue
					var o: = i * STRIDE
					var dx: float = src[o + 3] - at.x
					var dz: float = src[o + 11] - at.z
					var dd: = dx * dx + dz * dz
					if dd > r2:
						continue
					var h: = info.x * Vector3(src[o + 1], src[o + 5], src[o + 9]).length()
					out.append({"id": id, "p": Vector3(src[o + 3], src[o + 7], src[o + 11]), 
						"h": h, "d": sqrt(dd), "crown": h * info.y})
	return out





func stand_near(p: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_score: = - INF
	for id: StringName in _sway:
		var src: PackedFloat32Array = _all[id]
		var dead: Dictionary = _gone.get(id, {})
		var culled: Dictionary = _culled.get(id, {})
		for i in int(src.size() / STRIDE):
			if dead.has(i) or culled.has(i):
				continue
			var o: = i * STRIDE
			var q: = Vector3(src[o + 3], src[o + 7], src[o + 11])
			var d: = Vector2(q.x - p.x, q.z - p.z).length()
			if d > 140.0:
				continue
			var score: = float(trees_near(q, 14.0).size()) * 10.0 - d * 0.3
			if score > best_score:
				best_score = score
				best = q
	if best == Vector3.INF and p.length() < 1000000.0:

		for id: StringName in _sway:
			var src: PackedFloat32Array = _all[id]
			if src.size() >= STRIDE:
				return Vector3(src[3], src[7], src[11])
	return best


func summary() -> String:
	var out: = "planting -- %d scrub, %d cactus, %d trees" % [scrub, cacti, trees]
	if not palms_dealt.is_empty():
		out += " (date palms: %d big, %d young; %d in courtyards' stands of young palms)" % [
			int(palms_dealt.get("palm", 0)) + int(palms_dealt.get("oasis", 0)), int(palms_dealt.get("young", 0)), 
			court_young]
	if street_palms > 0:
		out += " (%d palms along a city's streets, %d young among them; %d in its courtyards, %d in %d pockets round it)" % [
			street_palms, street_young, city_court_palms, city_pocket_palms, city_pockets]
	if felled > 0:
		out += " (%d felled, %d trunks down, cut %.1f ms)" % [felled, logs.size(), cut_ms]
	var g: = 0
	for id: StringName in GRASS_CLUMPS:
		g += (_placed.get(id, []) as Array).size()
	if g > 0:
		out += ", %d grass clumps (%d ms)" % [g, grass_ms]
	return out
