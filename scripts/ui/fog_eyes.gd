class_name FogEyes
extends RefCounted























const MAN: = 80.0

const HULL: = 130.0

const HELI: = 240.0

const BASE: = 64.0

const FACILITY: = 46.0

const DRONE: = 60.0



const BAND: = 8.0

const SIGHTING_R: = 14.0

const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")


const SKIRMISH_BALANCE: = preload("res://scripts/modes/skirmish_balance.gd")




static func man(s) -> float:
	if s == null:
		return MAN
	var cls = s.get("cls")
	if cls == null:
		return MAN
	var own: float = float(cls.sight_range) * ROOF_REACH.reach_k(s)
	if s is Soldier:
		own *= TRENCH_REST.reach_k(s)
	return maxf(MAN, own)







static func hull(v) -> float:
	if v == null:
		return HULL
	return HELI if v.get("heli") != null else HULL * SKIRMISH_BALANCE.sight_k(v)



static func table() -> Dictionary:
	return {"man": MAN, "hull": HULL, "heli": HELI, "base": BASE, "facility": FACILITY, 
		"drone": DRONE, "band": BAND, "sighting": SIGHTING_R}
