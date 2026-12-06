class_name Faction
extends RefCounted



















































enum Kind{BLUE, RED, REBELS}

const NAME: = ["BLUE", "RED", "REBELS"]





const SIDE_WORD: = ["BLUFOR", "REDFOR", "REBELS"]
const SIDE_ALT_WORD: = ["BLUFOR II", "REDFOR II", "MILITIA"]



static func side_word(i: int, alt: = false) -> String:
	var at: = clampi(i, 0, NAME.size() - 1)
	if UserArgs.args.has("--oldsidepage"):
		return String(ALT_NAME[at] if alt else NAME[at])
	return String(SIDE_ALT_WORD[at] if alt else SIDE_WORD[at])



const NOTE: = [
	"Regulars in MultiCam with the Leopard 2, APC and Bradley.", 
	"Regulars in digital camouflage with the T-90 and BMP.", 
	"Irregulars with technicals, T-72s and Katyushas called in by a radar truck. The only side that digs tunnels.", 
]


























const MODELS: = [
	["res://Assets/New soldier/Swat.fbx", "res://Assets/West/mc_1.gltf", 
		"res://Assets/West/mc_2.gltf", "res://Assets/West/mc_3.gltf", 
		"res://Assets/West/mc_4.gltf", "res://Assets/West/mc_5.gltf", 
		"res://Assets/West/mc_crew.gltf"], 


	["res://Assets/New soldier/Swat.fbx", "res://Assets/East/ru_1.gltf", 
		"res://Assets/East/ru_2.gltf", "res://Assets/East/ru_3.gltf", 
		"res://Assets/East/ru_4.gltf", "res://Assets/East/ru_5.gltf", 
		"res://Assets/East/ru_crew.gltf", "res://Assets/East/ru_ratnik.gltf", "res://Assets/East/ru_naval.gltf"], 
	["res://Assets/Rebels/reb_1.gltf", "res://Assets/Rebels/reb_2.gltf", 
		"res://Assets/Rebels/reb_3.gltf", "res://Assets/Rebels/reb_4.gltf", 
		"res://Assets/Rebels/reb_5.gltf"], 
]




const DEALT_FROM: = [1, 1, 0]





const CREW_LOOK: = [6, 6, -1]



const FAMILY: = {
	"res://Assets/West/mc_2.gltf": "res://Assets/West/mc_1.gltf", 
	"res://Assets/West/mc_3.gltf": "res://Assets/West/mc_1.gltf", 
	"res://Assets/West/mc_4.gltf": "res://Assets/West/mc_1.gltf", 
	"res://Assets/West/mc_5.gltf": "res://Assets/West/mc_1.gltf", 
	"res://Assets/West/mc_crew.gltf": "res://Assets/West/mc_1.gltf", 
	"res://Assets/East/ru_2.gltf": "res://Assets/East/ru_1.gltf", 
	"res://Assets/East/ru_3.gltf": "res://Assets/East/ru_1.gltf", 
	"res://Assets/East/ru_4.gltf": "res://Assets/East/ru_1.gltf", 
	"res://Assets/East/ru_5.gltf": "res://Assets/East/ru_1.gltf", 
	"res://Assets/East/ru_crew.gltf": "res://Assets/East/ru_1.gltf", 
	"res://Assets/Rebels/reb_2.gltf": "res://Assets/Rebels/reb_1.gltf", 
	"res://Assets/Rebels/reb_3.gltf": "res://Assets/Rebels/reb_1.gltf", 
	"res://Assets/Rebels/reb_4.gltf": "res://Assets/Rebels/reb_1.gltf", 
	"res://Assets/Rebels/reb_5.gltf": "res://Assets/Rebels/reb_1.gltf", 
}









const OWN_KIT: = [false, false, true]
const AS_SCANNED: = {
	"res://Assets/West/mc_1.gltf": true, "res://Assets/West/mc_2.gltf": true, 
	"res://Assets/West/mc_3.gltf": true, "res://Assets/West/mc_4.gltf": true, 
	"res://Assets/West/mc_5.gltf": true, "res://Assets/West/mc_crew.gltf": true, 
	"res://Assets/East/ru_1.gltf": true, "res://Assets/East/ru_2.gltf": true, 
	"res://Assets/East/ru_3.gltf": true, "res://Assets/East/ru_4.gltf": true, 
	"res://Assets/East/ru_5.gltf": true, "res://Assets/East/ru_crew.gltf": true, 
	"res://Assets/East/ru_ratnik.gltf": true, 
	"res://Assets/East/ru_naval.gltf": true, 
}






const RIBBON: = [Color(0.16, 0.52, 1.0), Color(0.85, 0.1, 0.1), 
	Color(0.24, 0.82, 0.38)]
const ACCENT: = [Color(0.24, 0.62, 1.0), Color(1.0, 0.44, 0.15), 
	Color(0.3, 0.86, 0.42)]
const BODY: = [Color(0.36, 0.43, 0.55), Color(0.55, 0.39, 0.33), 
	Color(0.48, 0.34, 0.26)]



const CAMO_ROW: = [0, 1, 2]











const ALT_NAME: = ["BLUE II", "RED II", "MILITIA"]
const ALT_RIBBON: = [Color(0.55, 0.8, 1.0), Color(1.0, 0.55, 0.2), 
	Color(0.95, 0.66, 0.16)]
const ALT_ACCENT: = [Color(0.6, 0.84, 1.0), Color(1.0, 0.62, 0.28), 
	Color(0.98, 0.72, 0.22)]





const ALT_CLOTH_COLOUR: = [Color(0.5, 0.68, 0.86), Color(0.55, 0.3, 0.14), 
	Color(0.58, 0.4, 0.12)]




static func second_of_kit(team: int) -> bool:

	if team >= 2 and team < Game.factions.size():
		for u in team:
			if int(Game.factions[u]) == int(Game.factions[team]):
				return true
		return false
	return team == 1 and Game.factions.size() >= 2\
	and int(Game.factions[0]) == int(Game.factions[1])


























































const ROSTER_BASE: = [
	[Vehicle.Kind.LEOPARD, Vehicle.Kind.APC, Vehicle.Kind.BRADLEY, Vehicle.Kind.STRYKER, 
		Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY, Vehicle.Kind.APACHE, 
		Vehicle.Kind.BLACKHAWK, 
		Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, Vehicle.Kind.SAM, Vehicle.Kind.BRIDGE, 
		Vehicle.Kind.MAXXPRO, Vehicle.Kind.EXCAVATOR], 
	[Vehicle.Kind.T90, Vehicle.Kind.BMP, Vehicle.Kind.MTLB, Vehicle.Kind.BTR, 
		Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY, Vehicle.Kind.HIND, 
		Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, Vehicle.Kind.SAM, Vehicle.Kind.BRIDGE, 
		Vehicle.Kind.TOS, Vehicle.Kind.KOZAK, Vehicle.Kind.EXCAVATOR], 
	[Vehicle.Kind.TECHNICAL, Vehicle.Kind.T72, 
		Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, Vehicle.Kind.BRIDGE, 
		Vehicle.Kind.JEEP, Vehicle.Kind.EXCAVATOR, Vehicle.Kind.UGV, Vehicle.Kind.BM13, Vehicle.Kind.SCUD], 
]






static var ROSTER: Array = _roster_table()


static func _roster_table() -> Array:
	var out: Array = ROSTER_BASE.duplicate(true)


	(out[0] as Array).erase(Vehicle.Kind.GRAD)
	(out[1] as Array).erase(Vehicle.Kind.ARTILLERY)

	if UserArgs.args.has("--not72"):
		var reb: Array = out[Kind.REBELS]
		var i: = reb.find(Vehicle.Kind.T72)
		if i >= 0:
			reb[i] = Vehicle.Kind.T90
	return out



const TUNNELS: = [false, false, true]







const AMBUSH: = [false, false, true]










const RADAR: = [false, false, true]













const SHEDS: = [
	[Facility.Kind.BARRACKS, Facility.Kind.FACTORY, Facility.Kind.RESEARCH, 
		Facility.Kind.HELIPAD, Facility.Kind.MEDIC_TENT, Facility.Kind.DOCKS, Facility.Kind.SILO], 
	[Facility.Kind.BARRACKS, Facility.Kind.FACTORY, Facility.Kind.RESEARCH, 
		Facility.Kind.HELIPAD, Facility.Kind.MEDIC_TENT, Facility.Kind.DOCKS, Facility.Kind.SILO], 
	[Facility.Kind.BARRACKS, Facility.Kind.FACTORY, Facility.Kind.MEDIC_TENT, 
		Facility.Kind.DOCKS], 
]














const FOB_MODEL: = [
	"res://Assets/Buildings/BlueFob/blue_fob.glb", 
	"res://Assets/Buildings/RedFob/red_fob.glb", 
	"res://Assets/Buildings/RebelFob/rebel_fob.glb", 
	"res://Assets/fob_reference/fob.glb", 
]
const FOB_LAYOUT: = [
	"res://Assets/Buildings/BlueFob/blue_fob_layout.json", 
	"res://Assets/Buildings/RedFob/red_fob_layout.json", 
	"res://Assets/Buildings/RebelFob/rebel_fob_layout.json", 
	"res://Assets/fob_reference/fob_layout.json", 
]

const LEGACY_FOB: = 3


static var red_fob: = not UserArgs.args.has("--noredfob")








const LORRY: = [[], [], ["pickup", "rusty"]]







const AMMO: = ["m113", "mtlb", "mtlb"]









const UTILITY: = [Vehicle.Kind.APC, Vehicle.Kind.MTLB, Vehicle.Kind.MTLB]


static func utility_kind(f: int) -> int:
	return UTILITY[clampi(f, 0, UTILITY.size() - 1)]








const APC_OF: = [Vehicle.Kind.STRYKER, Vehicle.Kind.BTR, Vehicle.Kind.BTR]

static var apcs_on: bool = not UserArgs.args.has("--noapcs")


static func apc_kind(f: int) -> int:
	return APC_OF[clampi(f, 0, APC_OF.size() - 1)]







const SAM: = ["gepard", "kub", ""]









const MANPADS: = [true, true, true]










































const KIT: = {








	"res://Assets/Rebels/reb_1.gltf": {"pack_back": [-0.185, -0.298, -0.318, -0.318, -0.312], 
		"crate_out": [0.225, 0.338, 0.358, 0.358, 0.352], 
		"carry_out": [0.0, 0.03, 0.034, 0.034, 0.027], "cloth_band_r": 0.07, "pack": 0.0}, 
	"res://Assets/Rebels/reb_2.gltf": {"pack_back": [-0.184, -0.185, -0.318, -0.234, -0.231], 
		"crate_out": [0.224, 0.225, 0.358, 0.274, 0.271], 
		"carry_out": [0.0, 0.0, 0.033, 0.035, 0.035], "cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/Rebels/reb_3.gltf": {"pack_back": [-0.185, -0.298, -0.318, -0.318, -0.32], 
		"crate_out": [0.225, 0.338, 0.358, 0.358, 0.36], 
		"carry_out": [0.0, 0.03, 0.034, 0.034, 0.029], "cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/Rebels/reb_4.gltf": {"pack_back": [-0.297, -0.318, -0.307, -0.307, -0.307], 
		"crate_out": [0.337, 0.358, 0.347, 0.347, 0.347], 
		"carry_out": [0.03, 0.034, 0.041, 0.044, 0.044], "cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/Rebels/reb_5.gltf": {"pack_back": [-0.185, -0.298, -0.29, -0.293, -0.293], 
		"crate_out": [0.225, 0.338, 0.33, 0.333, 0.333], 
		"carry_out": [0.0, 0.029, 0.035, 0.008, 0.008], "cloth_band_r": 0.075, "pack": 0.0}, 




	"res://Assets/West/mc_1.gltf": {"pack_back": -0.231, "crate_out": 0.271, "carry_out": 0.035, 
		"cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/West/mc_2.gltf": {"pack_back": -0.231, "crate_out": 0.271, "carry_out": 0.035, 
		"cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/West/mc_3.gltf": {"pack_back": -0.234, "crate_out": 0.274, "carry_out": 0.035, 
		"cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/West/mc_4.gltf": {"pack_back": -0.234, "crate_out": 0.274, "carry_out": 0.035, 
		"cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/West/mc_5.gltf": {"pack_back": -0.234, "crate_out": 0.274, "carry_out": 0.035, 
		"cloth_band_r": 0.075, "pack": 0.0}, 
	"res://Assets/West/mc_crew.gltf": {"pack_back": -0.183, "crate_out": 0.223, 
		"cloth_band_r": 0.075, "pack": 0.0}, 








	"res://Assets/East/ru_1.gltf": {"pack_back": [-0.204, -0.269, -0.195, -0.283, -0.279], 
		"crate_out": [0.244, 0.309, 0.235, 0.323, 0.319], 
		"carry_out": [0.0, 0.0, 0.047, 0.047, 0.04], "arm_band_r": 0.08, "head_band": 0.0, "pack": 0.0}, 
	"res://Assets/East/ru_2.gltf": {"pack_back": [-0.261, -0.269, -0.195, -0.283, -0.283], 
		"crate_out": [0.301, 0.309, 0.235, 0.323, 0.323], 
		"carry_out": [0.0, 0.0, 0.039, 0.039, 0.039], "arm_band_r": 0.08, "head_band": 0.0, "pack": 0.0}, 
	"res://Assets/East/ru_3.gltf": {"pack_back": [-0.288, -0.321, -0.195, -0.195, -0.195], 
		"crate_out": [0.328, 0.361, 0.235, 0.235, 0.235], 
		"carry_out": [0.0, 0.0, 0.046, 0.046, 0.046], "arm_band_r": 0.08, "head_band": 0.0, "pack": 0.0}, 
	"res://Assets/East/ru_4.gltf": {"pack_back": [-0.315, -0.316, -0.195, -0.273, -0.273], 
		"crate_out": [0.355, 0.356, 0.235, 0.313, 0.313], 
		"carry_out": [0.0, 0.0, 0.041, 0.041, 0.041], "arm_band_r": 0.08, "head_band": 0.0, "pack": 0.0}, 
	"res://Assets/East/ru_5.gltf": {"pack_back": [-0.343, -0.343, -0.194, -0.318, -0.318], 
		"crate_out": [0.383, 0.383, 0.234, 0.358, 0.358], 
		"carry_out": [0.0, 0.0, 0.043, 0.043, 0.043], "arm_band_r": 0.08, "head_band": 0.0, "pack": 0.0}, 
	"res://Assets/East/ru_crew.gltf": {"pack_back": -0.188, "crate_out": 0.228, 
		"arm_band_r": 0.08, "head_band": 0.0, "pack": 0.0}, 






	"res://Assets/East/ru_ratnik.gltf": {"pack_back": -0.226, "crate_out": 0.266, 
		"carry_out": 0.044, "aim_out": 0.023, "arm_band_r": 0.095, "head_band": 0.0, "pack": 0.0}, 







	"res://Assets/East/ru_naval.gltf": {"pack_back": -0.39, "crate_out": 0.285, 
		"carry_out": 0.063, "aim_out": 0.061, "arm_band_r": 0.08, "head_band": 0.0, "pack": 0.0, "lean": 0.76}, 
}








const SKIN: = [[], [], []]



















const INFANTRY_PRICE: = [1.0, 1.0, 0.5]






const MANPOWER: = [Vector3(0.85, 0.8, 0.8), Vector3(1.0, 1.0, 1.0), 
	Vector3(1.25, 1.33, 1.3)]

const AIM_SPREAD: = [1.0, 1.0, 1.5]




const BLIND_BIAS: = [0.0, 0.0, 0.55]


const HIPFIRE_GAP: = [1.0, 1.0, 0.38]



const RECOIL: = [1.0, 1.0, 1.7]




const JAM: = [1.0, 1.0, 2.5]










const HEAD_BAND: = [false, true, false]


















const CLOTH_BAND: = [true, false, true]
const CLOTH_TIED: = [false, false, true]
const CLOTH_STRIP: = [0.034, 0.036, 0.06]
const CLOTH_COLOUR: = [Color(0.15, 0.3, 0.62), Color(0.45, 0.25, 0.24), 
	Color(0.2, 0.42, 0.22)]















const TAPE: = {"res://Assets/West/mc_1.gltf": "res://Assets/West/west_mc_tape.png", 
	"res://Assets/East/ru_1.gltf": "res://Assets/East/east_ru_tape.png", 
	"res://Assets/East/ru_ratnik.gltf": "res://Assets/East/east_ratnik_tape.png", 
	"res://Assets/East/ru_naval.gltf": "res://Assets/East/east_naval_tape.png"}
static var paint_tape: = not UserArgs.args.has("--notapemask")

















const RIFLE_SIDE: = ["blue", "red", "rebels"]
const RIFLE_DIR: = "res://Assets/Rifles/"
static var rank_rifles: = not UserArgs.args.has("--norankrifles")






static var old_west_rifle: = UserArgs.args.has("--oldwestrifle")



static func rifle_stem(f: int) -> String:
	var k: = clampi(f, 0, RIFLE_SIDE.size() - 1)
	if k == Kind.BLUE and not old_west_rifle:
		return "blue_ac"
	return RIFLE_SIDE[k]















const WINTER: = {
	"res://Assets/West/mc_1.gltf": ["res://Assets/West/west_mc_atlas.png", [
		"res://Assets/West/west_mc_winter_1.png", "res://Assets/West/west_mc_winter_2.png", 
		"res://Assets/West/west_mc_winter_3.png", "res://Assets/West/west_mc_winter_4.png"]], 
	"res://Assets/East/ru_1.gltf": ["res://Assets/East/east_ru_atlas.png", [
		"res://Assets/East/east_ru_winter_1.png", "res://Assets/East/east_ru_winter_2.png", 
		"res://Assets/East/east_ru_winter_3.png", "res://Assets/East/east_ru_winter_4.png"]], 

	"res://Assets/East/ru_ratnik.gltf": ["res://Assets/East/east_ratnik_atlas.png", [
		"res://Assets/East/east_ratnik_winter_1.png", "res://Assets/East/east_ratnik_winter_2.png", 
		"res://Assets/East/east_ratnik_winter_3.png", "res://Assets/East/east_ratnik_winter_4.png"]], 




	"res://Assets/Rebels/reb_1.gltf": ["res://Assets/Rebels/reb_atlas.png", [
		"res://Assets/Rebels/reb_winter_1.png", "res://Assets/Rebels/reb_winter_2.png", 
		"res://Assets/Rebels/reb_winter_3.png", "res://Assets/Rebels/reb_winter_4.png"]], 
}



const WINTER_HAND: = [0, 0, 1, 1, 2, 3]









const GRASS: = {
	"res://Assets/West/mc_1.gltf": ["res://Assets/West/west_mc_atlas.png", [
		"res://Assets/West/west_mc_grass_1.png", "res://Assets/West/west_mc_grass_2.png", 
		"res://Assets/West/west_mc_grass_3.png", "res://Assets/West/west_mc_grass_4.png"]], 
	"res://Assets/East/ru_1.gltf": ["res://Assets/East/east_ru_atlas.png", [
		"res://Assets/East/east_ru_grass_1.png", "res://Assets/East/east_ru_grass_2.png", 
		"res://Assets/East/east_ru_grass_3.png", "res://Assets/East/east_ru_grass_4.png"]], 


	"res://Assets/East/ru_ratnik.gltf": ["res://Assets/East/east_ratnik_atlas.png", [
		"res://Assets/East/east_ratnik_grass_1.png", "res://Assets/East/east_ratnik_grass_2.png", 
		"res://Assets/East/east_ratnik_grass_3.png", "res://Assets/East/east_ratnik_grass_4.png"]], 

	"res://Assets/East/ru_naval.gltf": ["res://Assets/East/east_naval_atlas.png", [
		"res://Assets/East/east_naval_grass_1.png", "res://Assets/East/east_naval_grass_2.png", 
		"res://Assets/East/east_naval_grass_3.png", "res://Assets/East/east_naval_grass_4.png"]], 
	"res://Assets/Rebels/reb_1.gltf": ["res://Assets/Rebels/reb_atlas.png", [
		"res://Assets/Rebels/reb_grass_1.png", "res://Assets/Rebels/reb_grass_2.png", 
		"res://Assets/Rebels/reb_grass_3.png", "res://Assets/Rebels/reb_grass_4.png"]], 
}

const GRASS_HAND: = [0, 0, 1, 1, 2, 3]
static var winter_kits: = not UserArgs.args.has("--nowinterkit")




static var west_season_kit: = UserArgs.args.has("--westseasonkit")
static var winter_force: = _winter_force()
static var grass_kits: = not UserArgs.args.has("--nograsskit")
static var grass_force: = _kit_force("--grasskit=")
static var _winter_deal: = {}


static var _winter_rng: = RandomNumberGenerator.new()
static var _winter_tex: = {}


static func _winter_force() -> int:
	return _kit_force("--winterkit=")


static func _kit_force(flag: String) -> int:
	for a in UserArgs.args:
		if a.begins_with(flag):
			return clampi(int(a.substr(flag.length())) - 1, 0, 3)
	return -1








static func _season() -> Array:
	if Game.winter:
		return [WINTER, WINTER_HAND, winter_kits, winter_force]
	if Game.grass and not Autumn.plain_kit():
		return [GRASS, GRASS_HAND, grass_kits, grass_force]
	return [{}, [], false, -1]






static func deal_winter(f: int, look: = 0, plain: = false) -> int:
	var p: = model_path(f, look)
	var season: = _season()
	if plain or not _dealt_season(f, p, season):
		return -1
	if int(season[3]) >= 0:
		return int(season[3])
	var hand: Array = _winter_deal.get(f, [])
	if hand.is_empty():
		hand = (season[1] as Array).duplicate()
		for i in range(hand.size() - 1, 0, -1):
			var j: = _winter_rng.randi_range(0, i)
			var t = hand[i]
			hand[i] = hand[j]
			hand[j] = t
		_winter_deal[f] = hand
	return int(hand.pop_back())





static func winter_for_name(f: int, look: int, name: String) -> int:
	var p: = model_path(f, look)
	var season: = _season()
	if not _dealt_season(f, p, season):
		return -1
	if int(season[3]) >= 0:
		return int(season[3])
	var hand: Array = season[1]
	return int(hand[posmod(hash(name.trim_suffix("_n")), hand.size())])




static func _dealt_season(f: int, p: String, season: Array) -> bool:
	if f == Kind.BLUE and not west_season_kit:
		return false
	return bool(season[2]) and (season[0] as Dictionary).has(FAMILY.get(p, p))




static func winter_swap(f: int, look: int, kit: int) -> Array:
	var p: = model_path(f, look)
	var row: Array = (_season()[0] as Dictionary).get(FAMILY.get(p, p), [])
	if kit < 0 or row.is_empty():
		return []
	var copies: Array = row[1]
	var path: String = copies[posmod(kit, copies.size())]
	if not _winter_tex.has(path):
		_winter_tex[path] = load(path)
	return [row[0], _winter_tex[path]]





static func warm_winter(factions: Array) -> void :
	var season: = _season()
	if not bool(season[2]):
		return
	for f in factions:
		for look in looks(f):

			if not shown(f, look):
				continue
			var p: = model_path(f, look)
			var row: Array = (season[0] as Dictionary).get(FAMILY.get(p, p), [])
			if row.is_empty() or not _dealt_season(f, p, season):
				continue
			for path in row[1]:
				if not _winter_tex.has(path):
					_winter_tex[path] = load(path)


const DEFAULT: = [Kind.BLUE, Kind.RED]




static func of(factions: Array, team: int) -> int:
	if team >= 0 and team < factions.size():
		return clampi(int(factions[team]), 0, NAME.size() - 1)
	return Kind.BLUE if team % 2 == 0 else Kind.RED







static func third_of(a: int, b: int) -> int:
	for k in NAME.size():
		if k != a and k != b:
			return k
	return Kind.REBELS



static func parse(s: String, fallback: = -1) -> int:
	var t: = s.strip_edges().to_upper()
	if t.is_valid_int():
		var i: = int(t)
		return i if i >= 0 and i < NAME.size() else fallback
	for i in NAME.size():
		if NAME[i] == t or NAME[i].begins_with(t) and t.length() >= 3:
			return i
	return fallback



static func fields(f: int, kind: int) -> bool:
	if kind == Vehicle.Kind.TOS and not TosLauncher.enabled:
		return false
	if not Vehicle.MRAP.enabled and Vehicle.MRAP.is_kind(kind):
		return false
	if kind == Vehicle.Kind.JEEP and not Vehicle.JEEP.enabled:
		return false
	if kind == Vehicle.Kind.UGV and not Vehicle.UGV_HULL.enabled:
		return false
	if kind == Vehicle.Kind.BM13 and not Vehicle.BM13_HULL.enabled:
		return false
	if kind == Vehicle.Kind.SCUD and not Vehicle.SCUD_HULL.enabled:
		return false
	var roster: Array = ROSTER[clampi(f, 0, ROSTER.size() - 1)]


	if Vehicle.utility_kind(kind):
		return utility_kind(f) in roster

	if kind == Vehicle.Kind.STRYKER or kind == Vehicle.Kind.BTR:
		return apcs_on and apc_kind(f) in roster
	return kind in roster




static func fields_role(f: int, role: int) -> bool:
	for k in ROSTER[clampi(f, 0, ROSTER.size() - 1)]:
		if Vehicle.ROLE[k] == role and (Vehicle.MRAP.enabled or not Vehicle.MRAP.is_kind(k))\
		and (Vehicle.JEEP.enabled or k != Vehicle.Kind.JEEP)\
		and (Vehicle.BM13_HULL.enabled or k != Vehicle.Kind.BM13)\
		and k != Vehicle.Kind.SCUD:
			return true
	return false












static func hull_for(f: int, kind: int, nth: = 0, by_role: = false) -> int:
	var roster: Array = ROSTER[clampi(f, 0, ROSTER.size() - 1)]



	if not by_role and Vehicle.utility_kind(kind):
		return utility_kind(f)

	if not by_role and (kind == Vehicle.Kind.STRYKER or kind == Vehicle.Kind.BTR):
		return apc_kind(f)
	if not by_role and kind in roster:
		return kind
	if kind < 0 or kind >= Vehicle.ROLE.size():
		return kind
	var role: int = Vehicle.ROLE[kind]


	if ARTY_ROLES.has(role) and not _has_role(roster, role):
		for other in ARTY_ROLES:
			if other != role and _has_role(roster, other):
				role = other
				kind = other
				break
	var same: Array[int] = []
	for k in roster:


		if Vehicle.ROLE[k] == role and not Vehicle.utility_kind(k) and k != Vehicle.Kind.TOS and k != Vehicle.Kind.SCUD\
		and (Vehicle.MRAP.enabled or not Vehicle.MRAP.is_kind(k))\
		and (Vehicle.JEEP.enabled or k != Vehicle.Kind.JEEP)\
		and (Vehicle.BM13_HULL.enabled or k != Vehicle.Kind.BM13)\
		and (apcs_on or (k != Vehicle.Kind.STRYKER and k != Vehicle.Kind.BTR)):
			same.append(k)
	if same.is_empty():
		return kind
	return same[posmod(nth, same.size())]



const ARTY_ROLES: = [Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY]


static func _has_role(roster: Array, role: int) -> bool:
	for k in roster:
		if Vehicle.ROLE[k] == role:
			return true
	return false






static func line_hulls(f: int) -> Array[int]:
	var out: Array[int] = []
	for k in ROSTER[clampi(f, 0, ROSTER.size() - 1)]:
		var role: int = Vehicle.ROLE[k]

		if calls_in(f, k):
			continue
		if not Vehicle.MRAP.enabled and Vehicle.MRAP.is_kind(k):
			continue
		if not Vehicle.JEEP.enabled and k == Vehicle.Kind.JEEP:
			continue
		if not apcs_on and (k == Vehicle.Kind.STRYKER or k == Vehicle.Kind.BTR):
			continue

		if (role == Vehicle.Kind.TANK or role == Vehicle.Kind.APC
				or role == Vehicle.Kind.TECHNICAL) and not Vehicle.utility_kind(k):
			out.append(k)
	return out


static func can_tunnel(f: int) -> bool:
	return TUNNELS[clampi(f, 0, TUNNELS.size() - 1)]



static func ambushes(f: int) -> bool:
	return AMBUSH[clampi(f, 0, AMBUSH.size() - 1)]



static func has_radar(f: int) -> bool:
	return RADAR[clampi(f, 0, RADAR.size() - 1)]




static func builds(f: int, kind: int) -> bool:
	if kind == Facility.Kind.FACTORY and has_radar(f) and RadarTruck.enabled:
		return false
	return kind in SHEDS[clampi(f, 0, SHEDS.size() - 1)]






static func calls_in(f: int, kind: int) -> bool:

	if kind == Vehicle.Kind.EXCAVATOR:
		return false
	if not has_radar(f) or kind < 0 or kind >= Vehicle.ROLE.size():
		return false


	if kind == Vehicle.Kind.TANK and not fields(f, kind):
		kind = hull_for(f, kind, 0, true)
	if not fields(f, kind):
		return false
	var role: int = Vehicle.ROLE[kind]
	return role != Vehicle.Kind.TRUCK and role != Vehicle.Kind.AMMO


static func fob_model(f: int) -> String:
	return FOB_MODEL[fob_row(f)]




static func fob_row(f: int) -> int:
	if f == Kind.RED and not red_fob:
		return LEGACY_FOB
	return clampi(f, 0, LEGACY_FOB - 1)



static func lorries(f: int) -> Array:
	return LORRY[clampi(f, 0, LORRY.size() - 1)]



static func ammo_model(f: int) -> String:
	return String(AMMO[clampi(f, 0, AMMO.size() - 1)])


static func fob_layout(f: int) -> String:
	return FOB_LAYOUT[fob_row(f)]





static func model_path(f: int, look: = 0) -> String:
	var row: Array = MODELS[clampi(f, 0, MODELS.size() - 1)]
	return row[look] if look >= 0 and look < looks(f) else row[0]




static func look_of(f: int, path: String) -> int:
	var i: = (MODELS[clampi(f, 0, MODELS.size() - 1)] as Array).find(path)
	return i if i < looks(f) else -1





static var west_men: = not UserArgs.args.has("--nowestmen")



static var east_men: = not UserArgs.args.has("--noeastmen")









static var ratnik: = not UserArgs.args.has("--noratnik")
















static var naval: = not UserArgs.args.has("--nonaval")
static var naval_only: = UserArgs.args.has("--navalonly")
const NAVAL_LOOK: = 8
const RATNIK_LOOK: = 7



const NAVAL_MIX: = [NAVAL_LOOK, NAVAL_LOOK, NAVAL_LOOK, NAVAL_LOOK, NAVAL_LOOK, RATNIK_LOOK, RATNIK_LOOK, RATNIK_LOOK, 
	-1, -1]






const ONE_BODY: = {"res://Assets/East/ru_ratnik.gltf": true, 
	"res://Assets/West/mc_1.gltf": true, "res://Assets/West/mc_2.gltf": true, "res://Assets/West/mc_3.gltf": true, 
	"res://Assets/West/mc_4.gltf": true, "res://Assets/West/mc_5.gltf": true}



static func looks(f: int) -> int:
	if f == Kind.BLUE and not west_men or f == Kind.RED and not east_men:
		return 1
	var n: = (MODELS[clampi(f, 0, MODELS.size() - 1)] as Array).size()


	if f == Kind.RED and not naval:
		n -= 1
		if not ratnik:
			n -= 1
	return n




static func only_look(f: int) -> int:
	return NAVAL_LOOK if f == Kind.RED and naval and naval_only and looks(f) > NAVAL_LOOK else -1



static func mix_on(f: int) -> bool:
	return f == Kind.RED and naval and not naval_only and looks(f) > NAVAL_LOOK





static func shown(f: int, look: int) -> bool:
	var o: = only_look(f)
	if o >= 0:
		return look == o
	if mix_on(f):
		return rifle_looks(f).has(look)
	return look >= 0 and look < looks(f)




static func crew_look(f: int) -> int:
	if f == Kind.RED and naval and looks(f) > NAVAL_LOOK:
		return NAVAL_LOOK
	return int(CREW_LOOK[clampi(f, 0, CREW_LOOK.size() - 1)])





static var _vol3_deal: Array = []

static func _mix_look(f: int, recon: bool) -> int:
	var hand: Array = _deal.get(f, [])
	if hand.is_empty():
		hand = NAVAL_MIX.duplicate()
		if not ratnik:
			for i in hand.size():
				if int(hand[i]) == RATNIK_LOOK:
					hand[i] = -1
		hand.shuffle()
		_deal[f] = hand
	var pick: = -1
	var at: = hand.size() - 1
	if recon:
		at = -1
		for k in range(hand.size() - 1, -1, -1):
			var l: = int(hand[k])
			if l == -1 or GhillieSuit.fits(model_path(f, l)):
				at = k
				break
		if at < 0:
			return NAVAL_LOOK
	pick = int(hand[at])
	hand.remove_at(at)
	return _vol3_look(f) if pick == -1 else pick



static func _vol3_look(f: int) -> int:
	if _vol3_deal.is_empty():
		for l in rifle_looks(f):
			if int(l) < CREW_LOOK[clampi(f, 0, CREW_LOOK.size() - 1)]:
				_vol3_deal.append(int(l))
		_vol3_deal.shuffle()
	return int(_vol3_deal.pop_back()) if not _vol3_deal.is_empty() else NAVAL_LOOK







static var _deal: = {}

static func deal_look(f: int, plain: = false, recon: = false) -> int:
	var n: = looks(f)
	if n <= 1:
		return 0


	var only: = only_look(f)
	if only >= 0 and ( not recon or GhillieSuit.fits(model_path(f, only))):
		return only

	if mix_on(f):
		return crew_look(f) if plain else _mix_look(f, recon)





	if plain:
		var crew: int = CREW_LOOK[clampi(f, 0, CREW_LOOK.size() - 1)]
		if crew >= 0 and crew < n:
			return crew
		if not own_kit(f, 0):
			return 0
	var hand: Array = _deal.get(f, [])
	if hand.is_empty():
		hand = rifle_looks(f)
		hand.shuffle()
		_deal[f] = hand



	if recon:
		for k in range(hand.size() - 1, -1, -1):
			if GhillieSuit.fits(model_path(f, int(hand[k]))):
				var got: = int(hand[k])
				hand.remove_at(k)
				return got
		for l in rifle_looks(f):
			if GhillieSuit.fits(model_path(f, int(l))):
				return int(l)
	return int(hand.pop_back())





static func rifle_looks(f: int) -> Array:
	var n: = looks(f)
	if n <= 1:
		return [0]
	var crew: int = CREW_LOOK[clampi(f, 0, CREW_LOOK.size() - 1)]
	var out: = []
	for i in range(DEALT_FROM[clampi(f, 0, DEALT_FROM.size() - 1)], n):
		if i != crew:
			out.append(i)
	return out


static func reset_deal() -> void :
	_deal.clear()
	_vol3_deal.clear()

	_winter_deal.clear()
	_winter_rng.seed = 2609






static func look_for_name(f: int, name: String) -> int:
	var only: = only_look(f)
	if only >= 0:
		return only

	if mix_on(f):
		var h: = hash(name.trim_suffix("_n"))
		var e: = int(NAVAL_MIX[posmod(h, NAVAL_MIX.size())])
		if e == RATNIK_LOOK and not ratnik:
			e = -1
		if e >= 0:
			return e
		var vol3: Array = []
		for l in rifle_looks(f):
			if int(l) < CREW_LOOK[clampi(f, 0, CREW_LOOK.size() - 1)]:
				vol3.append(int(l))
		return int(vol3[posmod(h / NAVAL_MIX.size(), vol3.size())]) if not vol3.is_empty() else NAVAL_LOOK
	var pool: = rifle_looks(f)
	return int(pool[posmod(hash(name.trim_suffix("_n")), pool.size())])




static func own_kit(f: int, look: = 0) -> bool:
	return OWN_KIT[clampi(f, 0, OWN_KIT.size() - 1)] or AS_SCANNED.has(model_path(f, look))




static func rifle_model(f: int, grade: = 0) -> String:
	var g: = clampi(grade, 0, 4) if rank_rifles else 0
	return RIFLE_DIR + "%s_g%d.glb" % [rifle_stem(f), g]



static func rifle_atlas(f: int) -> String:
	return RIFLE_DIR + "%s_atlas.png" % rifle_stem(f)




static func kit_val(f: int, key: String, fallback: float, look: = 0, grade: = 0) -> float:
	var d: Dictionary = KIT.get(model_path(f, look), {})
	if not d.has(key):
		return fallback

	var v = d[key]
	return float(v[clampi(grade, 0, v.size() - 1)]) if v is Array else float(v)




static func is_skin(f: int, mat_name: String) -> bool:
	var stem: = mat_name.to_lower()
	for s in SKIN[clampi(f, 0, SKIN.size() - 1)]:
		if stem.begins_with(s):
			return true
	return false


static func label(f: int) -> String:
	return NAME[clampi(f, 0, NAME.size() - 1)]



static func infantry_price(f: int) -> float:
	return INFANTRY_PRICE[clampi(f, 0, INFANTRY_PRICE.size() - 1)]



static func manpower(f: int) -> Vector3:
	return MANPOWER[clampi(f, 0, MANPOWER.size() - 1)]


static func aim_spread(f: int) -> float:
	return AIM_SPREAD[clampi(f, 0, AIM_SPREAD.size() - 1)]


static func blind_bias(f: int) -> float:
	return BLIND_BIAS[clampi(f, 0, BLIND_BIAS.size() - 1)]


static func hipfire_gap(f: int) -> float:
	return HIPFIRE_GAP[clampi(f, 0, HIPFIRE_GAP.size() - 1)]


static func recoil(f: int) -> float:
	return RECOIL[clampi(f, 0, RECOIL.size() - 1)]


static func jam(f: int) -> float:
	return JAM[clampi(f, 0, JAM.size() - 1)]


static func head_band(f: int) -> bool:
	return HEAD_BAND[clampi(f, 0, HEAD_BAND.size() - 1)]


static func cloth_band(f: int) -> bool:
	return CLOTH_BAND[clampi(f, 0, CLOTH_BAND.size() - 1)]


static func cloth_tied(f: int) -> bool:
	return CLOTH_TIED[clampi(f, 0, CLOTH_TIED.size() - 1)]


static func cloth_strip(f: int) -> float:
	return CLOTH_STRIP[clampi(f, 0, CLOTH_STRIP.size() - 1)]




static func tape_mask(f: int, look: = 0) -> String:



	if not paint_tape or cloth_tied(f):
		return ""
	var p: = model_path(f, look)
	var mask: = String(TAPE.get(FAMILY.get(p, p), ""))
	if mask == "":
		return ""




	if not _tape_loads.has(mask):
		_tape_loads[mask] = ResourceLoader.exists(mask) and load(mask) is Texture2D
	return mask if _tape_loads[mask] else ""
static var _tape_loads: = {}


static func cloth_colour(f: int, team: = -1) -> Color:
	if team >= 0 and second_of_kit(team):
		return ALT_CLOTH_COLOUR[clampi(f, 0, ALT_CLOTH_COLOUR.size() - 1)]
	return CLOTH_COLOUR[clampi(f, 0, CLOTH_COLOUR.size() - 1)]
















static var harness_look: = 0

static func harness_rig() -> String:
	var ours: int = Kind.BLUE
	var theirs: int = Kind.RED
	var named: = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--faction="):
			ours = parse(a.substr(10), ours)
			named = true
		elif a.begins_with("--enemy="):
			theirs = parse(a.substr(8), theirs)
			named = true
		elif a.begins_with("--look="):
			harness_look = maxi(0, int(a.substr(7)))
	if named:
		if theirs == ours:
			theirs = (ours + 1) % NAME.size()
		Game.apply_factions([ours, theirs])
	return model_path(Game.faction_of(0), harness_look)
