class_name DesertMap
extends RefCounted






















static var on: = false

const WORD: = "DESERT"

static var never: = UserArgs.args.has("--nodesertmap")




static func sync(cfg: MatchConfig) -> void :
	on = cfg != null and bool(cfg.get("desert_map"))







static func offered() -> bool:
	return not never and not TesterMenu.demo()






static func batch_on() -> bool:
	return offered()



static func asked() -> bool:
	return UserArgs.args.has("--campaignstart=desert") or DesertRiver.asked()






const TOWNS: = [
	[Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, -1), Vector2i(0, -1)], 
	[Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1)], 
	[Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(0, -1)], 
	[Vector2i(1, 1), Vector2i(-1, 1), Vector2i(0, -1), Vector2i(1, -1)], 
]


static func town_spots(seed_v: int) -> Array:
	return TOWNS[absi(hash(seed_v ^ 56926)) % TOWNS.size()]



enum Kind{ADOBE, CONCRETE, RUIN, MIXED}
const KIND_NAME: = ["adobe", "concrete", "ruin", "mixed"]


static func town_kind(seed_v: int, k: int) -> int:
	var order: = [Kind.ADOBE, Kind.CONCRETE, Kind.RUIN, Kind.MIXED]
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ 28865
	for i in range(order.size() - 1, 0, -1):
		var j: = rng.randi_range(0, i)
		var tmp: int = order[i]
		order[i] = order[j]
		order[j] = tmp
	return order[posmod(k, order.size())]





const NAME_HEAD: = ["Tell", "Ain", "Bir", "Qasr", "Khirbat", "Ras", "Kafr", "Umm", "Jabal", "Wadi", "Tall", "Qalat"]
const NAME_TAIL: = ["Zahrun", "Habbara", "Sukhayr", "Rummana", "Haliba", "Mazrun", "Qadira", "Saruj", "Dahma", 
	"Ghaniya", "Kharim", "Asfara", "Baydun", "Shuqra", "Nimra", "Raqim", "Jaddah", "Waryan", "Mukhrab", "Tayba"]


static func town_name(rng: RandomNumberGenerator) -> String:
	return "%s %s" % [NAME_HEAD[rng.randi() % NAME_HEAD.size()], NAME_TAIL[rng.randi() % NAME_TAIL.size()]]







const DIALS: = {
	"woods_every": 100000.0, "wood_share": 0.0, "wood_trees_max": 0, 
	"bias": 0.0, 
	"town_road_wander": 52.0, "town_road_step": 220.0, "road_w": 5.4, 
	"rows_at": [0.82, 0.97], "gap_share": [0.7, 0.3], "gap_long": [6.0, 2.5], 

	"town_parks": [false, false], 
}






const ROADS: = {
	"road_half_w": 3.4, 
	"rut_at": 2.25, 
	"rut_width": 0.36, 
	"rut_depth": 0.3, 
	"rut_follow": 0.2, 
	"rut_many": 0.55, 

	"rut_step": 0.5, 
}
static var old_roads: = UserArgs.args.has("--olddesertroads")







const LINE_K: = 0.25
const OASIS_K: = 0.95

const OASIS_LIFT: = 0.3
const OASIS_IN: = 90.0
const OASIS_OUT: = 420.0

const FIELD_REACH: = 380.0



static func oasis(nat, p: Vector2) -> float:
	var best: = 0.0
	for t: Dictionary in nat.towns:
		var d: = p.distance_to(t.centre) - float(t.get("radius", 64.0))
		if d < OASIS_OUT:
			best = maxf(best, 1.0 - smoothstep(OASIS_IN, OASIS_OUT, d))
	return best * OASIS_K



static func field_near(nat, p: Vector2) -> bool:
	if nat == null:
		return true
	for t: Dictionary in nat.towns:
		var d: = p.distance_to(t.centre) - float(t.get("radius", 64.0))
		if d < FIELD_REACH:
			return true
	return false




static func field_odds() -> Array:
	return [[FarmPlan.Kind.SHOOTS, 0.34], [FarmPlan.Kind.PLOUGH, 0.24], [FarmPlan.Kind.STUBBLE, 0.2], 
		[FarmPlan.Kind.FALLOW, 0.22]]






const WALLS: = {
	Kind.ADOBE: [Color(0.66, 0.53, 0.38), Color(0.61, 0.49, 0.35), Color(0.7, 0.58, 0.43), Color(0.57, 0.46, 0.34), 
		Color(0.74, 0.66, 0.54), Color(0.64, 0.51, 0.36)], 
	Kind.CONCRETE: [Color(0.66, 0.64, 0.59), Color(0.72, 0.69, 0.62), Color(0.6, 0.59, 0.55), Color(0.76, 0.72, 0.64), 
		Color(0.69, 0.65, 0.57), Color(0.63, 0.61, 0.58)], 
	Kind.RUIN: [Color(0.7, 0.62, 0.5), Color(0.64, 0.57, 0.47), Color(0.73, 0.66, 0.55), Color(0.6, 0.53, 0.43)], 
	Kind.MIXED: [Color(0.66, 0.53, 0.38), Color(0.72, 0.69, 0.62), Color(0.61, 0.49, 0.35), Color(0.66, 0.64, 0.59), 
		Color(0.74, 0.66, 0.54), Color(0.76, 0.72, 0.64)], 
}

const RUIN_SHARE: = {Kind.ADOBE: 0.12, Kind.CONCRETE: 0.16, Kind.RUIN: 0.58, Kind.MIXED: 0.2}

const SHOP_SHARE: = {Kind.ADOBE: 0.16, Kind.CONCRETE: 0.22, Kind.RUIN: 0.06, Kind.MIXED: 0.18}



static func house_look(kind: int, seed_v: int, plot: Rect2) -> Dictionary:
	var walls: Array = WALLS.get(kind, WALLS[Kind.MIXED])
	return {"walls": walls[absi(seed_v * 31 + 7) % walls.size()], "terrace": true, "plot": plot, 
		"kind": kind}
