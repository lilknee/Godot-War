class_name Vehicle
extends CharacterBody3D




























































































































































enum Kind{TANK, APC, TRUCK, GRAD, TECHNICAL, ARTILLERY, HIND, LEOPARD, BMP, 
	BRADLEY, AMMO, RADAR, T90, SAM, BRIDGE, APACHE, BLACKHAWK, MTLB, TOS, STRYKER, BTR, 
	KOZAK, MAXXPRO, JEEP, EXCAVATOR, UGV, SCUD, T72, BM13}






const KIND_NAME_BASE: = ["TANK", "UTILITY VEHICLE", "TRUCK", "GRAD", "TECHNICAL", "2S35", 
	"HIND", "LEOPARD", "BMP-3", "BRADLEY", "AMMO TRUCK", "RADAR TRUCK", "T-90", 
	"AIR DEFENCE", "BRIDGE TANK", "APACHE", "BLACK HAWK", "UTILITY VEHICLE", "TOS-1A", 
	"STRYKER", "BTR-80", "KOZAK-5", "MAXXPRO", "JEEP", "DIGGER", "LAND DRONE", "SCUD", "T-72", "KATYUSHA"]


static var KIND_NAME: Array = _kind_names()


static func _kind_names() -> Array:
	var out: Array = KIND_NAME_BASE.duplicate()

	out[Kind.ARTILLERY] = "M119 HOWITZER"
	return out








const ROLE: = [Kind.TANK, Kind.APC, Kind.TRUCK, Kind.GRAD, Kind.TECHNICAL, 
	Kind.ARTILLERY, Kind.HIND, Kind.TANK, Kind.APC, Kind.APC, Kind.AMMO, Kind.RADAR, 
	Kind.TANK, Kind.SAM, Kind.BRIDGE, Kind.HIND, Kind.HIND, Kind.APC, Kind.GRAD, Kind.APC, Kind.APC, 
	Kind.TECHNICAL, Kind.TECHNICAL, Kind.TECHNICAL, 

	Kind.EXCAVATOR, 


	Kind.UGV, 



	Kind.GRAD, 

	Kind.TANK, 


	Kind.GRAD]








const APC_SCENE: = "res://Assets/Vehicles/lowpoly/m113u.scn"


const MTLB_SCENE: = "res://Assets/Vehicles/lowpoly/mtlb.scn"



const TOS_SCENE: = "res://Assets/Vehicles/lowpoly/tos.scn"




const STRYKER_SCENE: = "res://Assets/Vehicles/lowpoly/stryker.scn"
const BTR_SCENE: = "res://Assets/Vehicles/lowpoly/btr.scn"
const TRUCK_SCENE: = "res://Assets/Resource truck/lowpoly/truck.scn"



const GRAD_SCENE: = "res://Assets/Vehicles/TornadoG/tornado_g.scn"



const BM13_SCENE: = "res://Assets/Vehicles/BM13/bm13.scn"






const TECHNICAL_SCENE: = "res://Assets/Vehicles/lowpoly/technical.scn"
const OLD_TECHNICAL_SCENE: = "res://Assets/technicals/lowpoly/technical.scn"
const ZU = preload("res://scripts/vehicles/zu_mount.gd")



const KOZAK_SCENE: = "res://Assets/Vehicles/lowpoly/kozak.scn"
const MAXXPRO_SCENE: = "res://Assets/Vehicles/lowpoly/maxxpro.scn"



const JEEP_SCENE: = "res://Assets/Vehicles/lowpoly/jeep.scn"


const UGV_SCENE: = "res://Assets/Vehicles/lowpoly/ugv.scn"



const EXCAVATOR_SCENE: = "res://Assets/Vehicles/lowpoly/excavator.scn"
const HIND_SCENE: = "res://Assets/Helicopter/lowpoly/hind.scn"
const LEOPARD_SCENE: = "res://Assets/Vehicles/lowpoly/leopard.scn"
const BMP_SCENE: = "res://Assets/Vehicles/lowpoly/bmp.scn"
const BRADLEY_SCENE: = "res://Assets/Vehicles/lowpoly/bradley.scn"






const T90_SCENE: = "res://Assets/Vehicles/lowpoly/t90.scn"





const T72_SCENE: = "res://Assets/Vehicles/lowpoly/t72.scn"





const RADAR_SCENE: = "res://Assets/Vehicles/RadarTruck/radar_truck.gltf"













const HULL_BASE: Array[Vector3] = [
	Vector3(3.31, 2.3, 6.7), 
	Vector3(2.76, 2.17, 4.86), 
	Vector3(2.6, 2.78, 6.43), 
	Vector3(2.42, 2.86, 7.16), 



	Vector3(2.4, 2.29, 6.15), 
	Vector3(3.7, 4.25, 10.8), 







	Vector3(8.19, 4.34, 19.3), 








	Vector3(3.73, 2.62, 7.75), 


	Vector3(3.36, 2.5, 7.14), 
	Vector3(3.39, 2.92, 6.55), 




	Vector3(3.12, 2.2, 6.45), 



	Vector3(2.46, 3.4, 7.05), 




	Vector3(3.59, 2.55, 7.1), 



	Vector3(3.2, 2.7, 7.0), 



	Vector3(3.74, 3.97, 7.99), 



	Vector3(5.59, 3.2, 15.12), 



	Vector3(3.0, 3.09, 15.0), 


	Vector3(3.12, 1.83, 6.45), 



	Vector3(3.73, 3.1, 6.8), 


	Vector3(3.14, 2.62, 7.29), 
	Vector3(2.98, 2.32, 7.65), 



	Vector3(2.3, 2.4, 6.1), 
	Vector3(2.72, 3.25, 6.5), 


	Vector3(2.03, 2.2, 4.45), 


	Vector3(4.3, 3.3, 4.6), 


	Vector3(1.37, 0.81, 1.5), 


	Vector3(2.75, 3.62, 13.55), 



	Vector3(3.67, 2.59, 6.94), 



	Vector3(2.15, 2.82, 7.36), 
]


static var HULL: Array[Vector3] = _hull_table()


static func _hull_table() -> Array[Vector3]:
	var out: Array[Vector3] = HULL_BASE.duplicate()


	out[Kind.TRUCK] = Vector3(2.25, 2.49, 5.78)
	out[Kind.ARTILLERY] = Vector3(2.25, 2.49, 5.78)

	if UserArgs.args.has("--oldtechnical"):
		out[Kind.TECHNICAL] = Vector3(2.41, 2.1, 5.92)
	return out

































const MODEL_SCALE: = [1.0, 1.0, 0.85, 0.97, 1.0, 0.018, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 
	1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 0.97]


































const BASE_TOP_SPEED: = [4.05, 4.6, 5.3, 4.7, 6.65, 2.35, 24.0, 4.05, 4.4, 4.4, 5.6, 4.7, 
	4.05, 4.4, 3.6, 24.0, 24.0, 4.6, 3.8, 5.0, 5.0, 6.2, 5.4, 8.0, 3.6, 5.4, 4.3, 4.05, 5.9]



const SPEED_K: = 1.2
static var TOP_SPEED: Array = _top_speeds()


static func _top_speeds() -> Array:
	var out: Array = BASE_TOP_SPEED.duplicate()


	out[Kind.ARTILLERY] = 4.2
	if UserArgs.args.has("--oldvehspeed"):
		return out
	for k in out.size():
		if k != Kind.HIND and k != Kind.APACHE and k != Kind.BLACKHAWK:
			out[k] = float(out[k]) * SPEED_K
	return out


const REVERSE_SPEED_BASE: = [1.9, 2.3, 2.1, 2.0, 2.75, 1.05, 7.0, 1.9, 2.2, 2.2, 2.3, 1.9, 
	1.9, 2.1, 1.7, 7.0, 7.0, 2.3, 1.8, 2.4, 2.4, 2.6, 2.4, 3.2, 3.4, 3.4, 1.7, 1.9, 2.3]




static var REVERSE_SPEED: Array = _reverse_speeds()


static func _reverse_speeds() -> Array:
	var out: Array = REVERSE_SPEED_BASE.duplicate()
	if UserArgs.args.has("--olddrive") or UserArgs.args.has("--oldreverse"):
		return out
	for k in mini(out.size(), HullMotion.REVERSE_NEW.size()):
		out[k] = maxf(float(out[k]), float(HullMotion.REVERSE_NEW[k]))
	return out



const ACCEL: = [3.4, 4.2, 2.9, 2.7, 5.35, 1.35, 5.4, 3.4, 4.0, 4.0, 3.6, 2.5, 3.4, 3.8, 2.8, 5.4, 
	5.4, 4.0, 2.9, 4.2, 4.2, 4.6, 3.9, 6.8, 2.6, 6.0, 2.2, 3.4, 3.3]
const BRAKE: = [7.0, 8.0, 5.8, 5.6, 8.4, 4.2, 5.4, 7.0, 7.6, 7.6, 7.2, 5.4, 7.0, 7.4, 6.2, 5.4, 
	5.4, 8.0, 6.6, 7.6, 7.6, 7.8, 7.0, 9.6, 5.2, 9.0, 5.0, 7.0, 6.2]














const TURN_RATE: = [0.95, 0.95, 0.86, 0.7, 1.02, 0.4, 1.08, 0.95, 0.9, 0.9, 0.92, 0.72, 
	0.95, 0.9, 0.82, 1.08, 1.08, 0.92, 0.88, 0.8, 0.8, 0.88, 0.78, 1.25, 0.66, 1.4, 0.55, 0.95, 0.8]




const PIVOT_RATE: = [0.72, 0.72, 0.3, 0.22, 0.12, 0.28, 1.08, 0.72, 0.65, 0.65, 0.2, 0.18, 
	0.72, 0.65, 0.58, 1.08, 1.08, 0.68, 0.66, 0.18, 0.18, 0.14, 0.12, 0.16, 0.8, 1.3, 0.16, 0.72, 0.24]



const NEUTRAL_STEER: = [Kind.TANK, Kind.APC, Kind.LEOPARD, Kind.BMP, Kind.BRADLEY, Kind.T90, 
	Kind.SAM, Kind.BRIDGE, Kind.MTLB, Kind.TOS, Kind.EXCAVATOR, Kind.UGV, Kind.T72]












const ROAD_WHEELS: = 2.0
const ROAD_TRACKS: = 2.0
const OLD_ROAD_WHEELS: = 1.6
const OLD_ROAD_TRACKS: = 1.35
static var old_road: bool = UserArgs.args.has("--oldroadpace")
const ROAD_NEAR: = 4.5
const ROAD_EVERY: = 0.25
static var road_on: bool = not UserArgs.args.has("--noroadpace")



static func road_pace(k: int) -> float:
	if not road_on or k == Kind.TRUCK or k == Kind.AMMO or k == Kind.HIND\
	or k == Kind.APACHE or k == Kind.BLACKHAWK:
		return 1.0
	if old_road:
		return OLD_ROAD_TRACKS if k in NEUTRAL_STEER else OLD_ROAD_WHEELS
	return ROAD_TRACKS if k in NEUTRAL_STEER else ROAD_WHEELS


const REVERSE_ARC: = deg_to_rad(112.0)


const REVERSE_MAX: = 16.0











static var first_leg_astern_on: bool = UserArgs.args.has("--firstleg")

static var first_legs_astern: = 0






const ASTERN_LOOK: = 10.0



func _shut_ahead() -> bool:
	var nose: = - global_transform.basis.z
	nose.y = 0.0
	if nose.length_squared() < 0.0001:
		return false
	return not _corridor_clear(global_position, global_position + nose.normalized() * ASTERN_LOOK)


const STEER_FULL: = deg_to_rad(35.0)


const PIVOT_ARC: = deg_to_rad(52.0)


const ARRIVE: = 2.6
const WAYPOINT_HIT: = 3.4






















const LOOKAHEAD: = 4.6
const LOOKAHEAD_TIME: = 1.15















const PROBE_TIME: = 1.9
const PROBE_MIN: = 6.0
const WHISKER: = deg_to_rad(26.0)

const AVOID_STEER: = 0.85

const PROBE_STOP: = 2.2


const CRAWL: = 0.85





const REPLAN_INTERVAL: = 0.75





static func _hull_dt(base: float) -> float:
	var r: float = RtsSettings.i().hull_rate
	return base if r == 1.0 else base / maxf(r, 0.05)


const STALE_LOOK: = 10.0











const VEHICLE_KEEP: = 8.5
const YIELD_TIME: = 1.6


const CLEARANCE: = 0.42






const HOLD_TO_FIRE: = 24.0

const HOLD_REST: = 9.0


const STALL_TIME: = 1.4





const STOP_PATIENCE: = 5.0


const STALL_GIVE_UP: = 6





const SHUFFLE_TIME: = 1.1
const SHUFFLE_STEER: = 0.85






































const RAIL_MIN_SPEED: = 1.6








const RAIL_TRACK_GAIN: = 0.34
const RAIL_TRACK_MAX: = 0.55






const RAIL_MAX_OFF: = 2.4
const RAIL_PULL: = 3.2













const UTURN_RATE: = 2.15

const UTURN_DONE: = deg_to_rad(22.0)


const UTURN_MAX: = 3.4



































enum PitState{NONE, ENTERING, IN, LEAVING}



const PIT_OUT_SPEED: = 0.72


const PIT_OUT_STEER: = 0.3



const PIT_OUT_MAX: = 9.0


























enum PitStep{NONE, STAGE, ALIGN, WAIT, CREEP, PAUSE, REVERSE, TURN}



static var old_pit_swap: = UserArgs.args.has("--oldpitswap")

const PIT_IN_SPEED: = 1.3
const PIT_IN_BRAKE: = 0.75


const PIT_ALIGN_TOL: = deg_to_rad(2.0)
const PIT_ALIGN_LAT: = 0.3

const PIT_ALIGN_MAX: = 9.0
const PIT_WAIT_MAX: = 6.0
const PIT_CREEP_MAX: = 30.0
const PIT_TURN_MAX: = 8.0

const PIT_LOOK: = 3.0

const PIT_PAUSE: = 0.6

const PIT_TURN_TOL: = deg_to_rad(4.0)



const PIT_POSE_HZ: = 1.3
const PIT_POSE_ZETA: = 0.45
const PIT_POSE_MAX: = 0.25


const PIT_TRACK_END: = 0.35


const GAP_WALK: = 1.2
static var gap_walks: = 0



static var shove_fix: = not UserArgs.args.has("--oldshove")

const SHOVE_GUARD: = preload("res://scripts/vehicles/shove_guard.gd")
const SHOVE_LONG_STEP: = 0.12
static var shoves_walked: = 0







static var nose_on: = not UserArgs.args.has("--oldnose")
const NOSE_SLIDE: = 3.5
const NOSE_MOVING: = 0.6
static var nose_slides: = 0






















const CRUSH_STEP: = [0.55, 0.55, 0.0, 0.0, 0.0, 1.4, 0.0, 0.55, 0.55, 0.55, 0.0, 0.0, 0.55, 
	0.55, 0.55, 0.0, 0.0, 0.55, 0.55, 0.55, 0.55, 0.55, 0.55, 0.0, 0.0, 0.0, 0.0, 0.55, 0.0]



const CRUSH_PAD: = 0.72



const RAM_PAD: = 1.1




const RAM_CLEARANCE: = 0.7









const CRUSH_POWER: = [2.2, 2.1, 0.0, 0.0, 0.0, 1.357, 0.0, 2.2, 2.1, 2.1, 0.0, 0.0, 
	2.2, 2.1, 2.0, 0.0, 0.0, 2.1, 2.2, 2.1, 2.1, 1.8, 2.0, 0.0, 0.0, 0.0, 0.0, 2.2, 0.0]



const CRUSH_STALL_POWER: = [2.2, 2.1, 0.0, 0.0, 0.0, 2.242, 0.0, 2.2, 2.1, 2.1, 0.0, 0.0, 
	2.2, 2.1, 2.0, 0.0, 0.0, 2.1, 2.2, 2.1, 2.1, 1.8, 2.0, 0.0, 0.0, 0.0, 0.0, 2.2, 0.0]




const CRUSH_THROW: = [0.78, 0.6, 0.0, 0.0, 0.0, 0.22, 0.0, 0.78, 0.6, 0.6, 0.0, 0.0, 
	0.78, 0.6, 0.6, 0.0, 0.0, 0.6, 0.78, 0.6, 0.6, 0.55, 0.6, 0.0, 0.0, 0.0, 0.0, 0.78, 0.0]



const CRUSH_MIN_SPEED: = 0.55



const CRUSHERS: = [Kind.TANK, Kind.APC, Kind.ARTILLERY, Kind.LEOPARD, Kind.BMP, 
	Kind.BRADLEY, Kind.T90, Kind.SAM, Kind.BRIDGE, Kind.MTLB, Kind.TOS, Kind.STRYKER, Kind.BTR, 
	Kind.KOZAK, Kind.MAXXPRO, Kind.T72]




const RAMMERS: = [Kind.TANK, Kind.LEOPARD, Kind.BMP, Kind.BRADLEY, Kind.T90, Kind.T72]



const RAM_CONTACT_TIME: = 0.22




















const BULLDOZE_RATIO: = 1.9



const BULLDOZE_MAX: = 90.0



const RAM_BULLDOZE_RATIO: = 1.25
const RAM_BULLDOZE_MAX: = 120.0

const FACE_RATE: = 0.55
const FACE_DONE: = deg_to_rad(4.0)




const HULL_GUNNERY: = preload("res://scripts/vehicles/hull_gunnery.gd")
const ANSWER_REACH: = preload("res://scripts/vehicles/answer_reach.gd")


const HATCH_GUNNER: = preload("res://scripts/vehicles/hatch_gunner.gd")

const MRAP: = preload("res://scripts/vehicles/mrap_hull.gd")

const JEEP: = preload("res://scripts/vehicles/jeep_hull.gd")

const UGV_HULL: = preload("res://scripts/vehicles/ugv_hull.gd")

const GRAD_HULL: = preload("res://scripts/vehicles/grad_hull.gd")

const BM13_HULL: = preload("res://scripts/vehicles/bm13_hull.gd")


const OPEN_LORRY: = preload("res://scripts/vehicles/open_lorry.gd")


const SCUD_HULL: = preload("res://scripts/vehicles/scud_hull.gd")

const APC_GUNS: = preload("res://scripts/vehicles/apc_guns.gd")

const BMP_GUNS: = preload("res://scripts/vehicles/bmp3_guns.gd")
const GUN_RANGE: = 105.0



const RELOAD: = 13.5


const TRAVERSE: = deg_to_rad(46.0)

const LAY_TOLERANCE: = deg_to_rad(2.5)


const MIN_RANGE: = 12.0









const HULL_RANGE: = 240.0


const TOW_REACH: = 180.0


const SKIRMISH_BALANCE: = preload("res://scripts/modes/skirmish_balance.gd")



static func tow_reach() -> float:
	return TOW_REACH * SKIRMISH_BALANCE.tow_reach_k()














const GUN_SPREAD: = 0.0022
const GUN_SPREAD_MOVING: = 0.006
const LEAD_ERROR: = 0.22
const FIRST_ROUND: = 1.5
const BRACKET: = 0.8
const BRACKET_FLOOR: = 0.55

const BRACKET_LOST: = 8.0



const ATTACK_REPLAN: = 1.4



const ATTACK_CLOSE: = 0.8










static var fire_first_on: bool = not UserArgs.args.has("--oldattackclose")

var _attack_closing: = false

static var fired_first: = 0




func _attack_close_k() -> float:
	return ATTACK_CLOSE if (_attack_closing or not fire_first_on) else 1.0








const ATTACK_NEAREST: = 24.0

static var wall_sight_on: bool = not UserArgs.args.has("--oldwallsight")
static var attack_standoff: bool = not UserArgs.args.has("--oldattackdrive")




const ATTACK_BACK_OFF: = 1.35




const ATTACK_BACK_OFF_MARGIN: = 0.8



const AIM_TIME: = 0.85





const SHELL_LETHAL: = Grenade.LETHAL * 1.55
const SHELL_BLAST: = Grenade.BLAST * 1.55
const SHELL_DAMAGE: = Grenade.MAX_DAMAGE * 1.7






















const MG_RANGE: = 62.0
const MG_DAMAGE: = 21.0
const MG_INTERVAL: = 0.088



const MG_BURST: = [12, 24]
const MG_GAP: = [0.55, 1.3]



const MG_BELT: = 150
const MG_RELOAD: = 7.0



const MG_TRAVERSE: = deg_to_rad(135.0)
const MG_LAY: = deg_to_rad(7.0)


const MG_HOLD: = 3.2



const MG_MIN_RANGE: = 3.5




const TECH_MG_RANGE: = 78.0
const TECH_MG_DAMAGE: = 27.0
const TECH_MG_INTERVAL: = 0.058
const TECH_MG_BURST: = [30, 52]
const TECH_MG_GAP: = [0.34, 0.78]
const TECH_MG_BELT: = 260
const TECH_MG_RELOAD: = 6.2
const TECH_MG_TRAVERSE: = deg_to_rad(180.0)
const TECH_MG_LAY: = deg_to_rad(9.0)
const TECH_MG_HOLD: = 2.7



























const TECH_AA_RANGE: = 112.0
const TECH_AIR_HIT: = 2.6


const TECH_AA_LOOK: = 0.25



const TECH_MG_ELEVATE: = deg_to_rad(110.0)
const TECH_MG_MAX_ELEV: = deg_to_rad(72.0)
const TECH_MG_MIN_ELEV: = deg_to_rad(-8.0)



const APC_MG_ELEVATE: = deg_to_rad(70.0)
const APC_MG_MAX_ELEV: = deg_to_rad(45.0)
const APC_MG_MIN_ELEV: = deg_to_rad(-12.0)


static var aa_on: = not UserArgs.args.has("--noaa")














const IFV_RANGE: = 96.0
const IFV_MIN_RANGE: = 8.0
const IFV_RATE: = 0.26
const IFV_BURST: = [3, 6]
const IFV_GAP: = [1.1, 1.9]
const IFV_MAG: = 30
const IFV_RELOAD: = 9.0
const IFV_TRAVERSE: = deg_to_rad(62.0)
const IFV_LAY: = deg_to_rad(3.0)
const IFV_HOLD: = 3.0
const IFV_SPREAD: = deg_to_rad(1.15)


















const COAX_RANGE: = 70.0
const COAX_MIN_RANGE: = 6.0
const COAX_INTERVAL: = 0.095
const COAX_BURST: = [8, 16]
const COAX_GAP: = [0.7, 1.6]
const COAX_BELT: = 200
const COAX_RELOAD: = 8.0
const COAX_LAY: = deg_to_rad(4.0)




const COAX_OFFSET: = {
	Kind.LEOPARD: Vector3(-0.46, 0.04, 0.35), 


	Kind.T90: Vector3(0.322, -0.007, 0.256), 


	Kind.T72: Vector3(0.331, -0.023, 0.349), 
}





const COAX_FACE: = {
	Kind.T90: -1.11, 


	Kind.T72: -1.135, 
}
static var coax_on: = not UserArgs.args.has("--nocoax")








const TOW_MIN_RANGE: = 18.0
const TOW_RELOAD: = 45.0
const TOW_AIM: = 1.4
const TOW_ARMOUR: = 200.0



const TOW_SEAT: = Vector3(-1.16, 0.94, -0.72)


















const MAX_HP: = 300.0






























const HP_SCALE: = [1.0, 1.0, 0.26, 0.34, 0.3, 1.42, 1.25, 1.0, 1.0, 1.0, 0.55, 0.42, 
	1.0, 0.8, 0.85, 1.1, 1.0, 1.0, 1.0, 1.0, 1.0, 0.7, 0.85, 0.24, 0.65, 0.1, 0.5, 1.0, 0.3]








const SOFT_SKIN: = 4.2




const AMMO_PLATE: = 1.35


const AIRFRAME: = 2.1


const FRONT_ARC: = deg_to_rad(65.0)
const REAR_ARC: = deg_to_rad(115.0)
const FACE_FRONT: = 1.0
const FACE_SIDE: = 1.5
const FACE_REAR: = 3.0



const ROCKET_ARMOUR: = 100.0
const SHELL_ARMOUR: = 150.0

const GRENADE_ARMOUR: = 12.0













const DRONE_ARMOUR: = 70.0









const TRACK_HP: = 200.0



















const MINE_ARMOUR: = 120.0












































enum Zone{FLANK, FRONT, TURRET, GEAR_L, GEAR_R, REAR, GLANCE}


const HIT_MARK: = 24.0
const DECK_F: = 0.66
const GEAR_TOP_F: = 0.4




const SHED_MOBILITY: = 0.55
const SHED_PULL: = 0.12


const TYRES: = [0, 0, 3, 3, 2, 0, 0, 0, 0, 0, 2, 3, 0, 0, 0, 0, 0, 0, 0, 4, 4, 2, 2, 2, 0, 0, 5, 0, 3]
const TYRE_DEAD: = [0, 0, 2, 2, 2, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 3, 3, 2, 2, 2, 0, 0, 3, 0, 2]
const TYRE_MOBILITY: = 0.8
const TYRE_LIST: = deg_to_rad(2.6)

const CREW_HIT_FRONT: = 0.45
const CREW_HIT_TURRET: = 0.4
const ENGINE_SMOKE: = 28.0
const ENGINE_PUFF: = 0.45
static var hit_zones_on: = not UserArgs.args.has("--nohitzones")













































const RICOCHET_CHANCE: = [0.88, 0.46, 0.0, 0.0, 0.0, 0.55, 0.36, 0.88, 0.46, 0.46, 
	0.62, 0.0, 0.88, 0.42, 0.72, 0.3, 0.24, 0.4, 0.58, 0.46, 0.46, 0.22, 0.3, 0.0, 0.1, 0.0, 0.0, 0.88, 0.0]




















const RICOCHET_FATIGUE: = 0.8












const RICOCHET_BLEED: = 0.35



















const RICOCHET_SKID: = 0.55





















const RICOCHET_LIFT: = 0.55


const RICOCHET_SKEW: = 0.3



const RICOCHET_CLEAR: = 0.16









func ricochet_chance(from: Vector3) -> float:
	if dead:
		return 0.0



	if ROLE[kind] == Kind.HIND or kind == Kind.AMMO:
		return RICOCHET_CHANCE[kind] * pow(RICOCHET_FATIGUE, float(_deflections))
	if armour_multiplier(from) != FACE_FRONT:
		return 0.0
	return RICOCHET_CHANCE[kind] * pow(RICOCHET_FATIGUE, float(_deflections))









func note_deflection() -> void :
	_deflections += 1




func deflections() -> int:
	return _deflections





func reset_plate() -> void :
	_deflections = 0








static func deflect(incoming: Vector3, normal: Vector3) -> Vector3:
	var i: = incoming.normalized()
	var n: = normal.normalized()
	if n.length_squared() < 0.5:
		n = Vector3.UP

	if n.dot(i) > 0.0:
		n = - n
	var mirror: = (i - 2.0 * n * n.dot(i)).normalized()




	var slide: = i - n * n.dot(i)

	var out: = (mirror + slide * RICOCHET_SKID).normalized()



	out = (out + Vector3.UP * RICOCHET_LIFT).normalized()


	var up: = Vector3.UP if absf(out.y) < 0.94 else Vector3.RIGHT
	var x: = out.cross(up).normalized()
	var y: = out.cross(x).normalized()
	var cz: = randf_range(cos(RICOCHET_SKEW), 1.0)
	var sz: = sqrt(maxf(1.0 - cz * cz, 0.0))
	var ph: = randf() * TAU
	out = (out * cz + x * (sz * cos(ph)) + y * (sz * sin(ph))).normalized()

	var into: = out.dot(n)
	if into < RICOCHET_CLEAR:
		out = (out + n * (RICOCHET_CLEAR - into) * 1.8).normalized()
	return out





const SKIP_PROBE: = 150.0



const SKIP_LAND_BY: = 0.8






const SKIP_EDGE: = 4.0
const SKIP_SOONEST_EDGE: = 0.15































static func skip_drop(space: PhysicsDirectSpaceState3D, from: Vector3, 
		vel: Vector3, skipped: RID, reach: float, soonest: float, 
		fuse: float, half: = INF) -> float:
	var q: = PhysicsRayQueryParameters3D.create(from, 
		from + Vector3.DOWN * SKIP_PROBE, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	if skipped.is_valid():
		var ex: Array[RID] = [skipped]
		q.exclude = ex
	var hit: Dictionary = {}
	if space != null:
		hit = space.intersect_ray(q)

	var deck: float = (hit.position as Vector3).y if not hit.is_empty() else 0.0
	var height: = maxf(from.y - deck, 0.0)
	var across: = Vector2(vel.x, vel.z).length()
	var least: = soonest
	if half < INF and across > 0.1:

		var d: = Vector2(vel.x, vel.z) / across
		var room: = INF
		if absf(d.x) > 0.0001:
			room = minf(room, ((half if d.x > 0.0 else - half) - from.x) / d.x)
		if absf(d.y) > 0.0001:
			room = minf(room, ((half if d.y > 0.0 else - half) - from.z) / d.y)
		room = maxf(room - SKIP_EDGE, 0.0)
		if room < reach:
			reach = room
			least = clampf(room / across, SKIP_SOONEST_EDGE, soonest)
	var t: = clampf(reach / maxf(across, 0.1), least, 
		maxf(fuse * SKIP_LAND_BY, least))
	return maxf(2.0 * (height + vel.y * t) / (t * t), 0.0)





const STANDOFF: = 1.05



const FLANK_INSET: = 0.9























































const MARK_DECK_Y: = [1.556, 1.905, 3.245, 2.62, 1.36, 150.0, 2.44, 1.765, 1.95, 
	2.27, 2.7, 3.17, 1.335, 1.66, 1.62, 2.54, 2.34, 1.66, 1.32, 2.27, 1.95, 2.335, 2.94, 1.47, 3.2, 0.0, 3.05, 1.48, 1.83]
const MARK_DECK_Z: = [2.05, 1.2, 1.3, -1.78, 1.62, 115.0, 1.1, 3.3, 2.4, 
	2.18, -1.7, 2.4, 2.4, 2.55, 2.6, -1.0, 1.1, 2.1, 2.62, 2.25, 2.3, 1.46, 2.05, -1.32, 2.2, 0.0, -5.3, 2.4, -2.39]
const MARK_DECK_SIZE: = Vector2(0.92, 0.3)




const MARK_CHEEK_SIZE: = Vector2(0.38, 0.15)


const MARK_FLANK_X: = 1.325
const MARK_FLANK_Y: = 1.45
const MARK_FLANK_Z: = -1.3
const MARK_FLANK_SIZE: = Vector2(0.62, 0.15)









const MARK_CHEEK_OF: = {
	Kind.LEOPARD: [1.33, 1.39, 0.45, 1.2], 
	Kind.BRADLEY: [1.045, 1.18, 0.4, 0.25, 0.2, -0.4], 



	Kind.T90: [1.31, 1.31, 0.15, -0.35], 
}
const MARK_FLANK_OF: = {



	Kind.T72: [1.755, 1.755, 1.02, 1.8], 
	Kind.APC: [MARK_FLANK_X, MARK_FLANK_X, MARK_FLANK_Y, MARK_FLANK_Z], 

	Kind.BMP: [1.685, 1.685, 1.28, 0.75], 

	Kind.STRYKER: [1.4, 1.4, 1.72, -0.3], 
	Kind.BTR: [1.18, 1.18, 1.56, 1.25, deg_to_rad(36.0)], 

	Kind.MTLB: [1.405, 1.405, 1.3, 0.4], 

	Kind.TOS: [1.7, 1.7, 1.13, 0.53], 

	Kind.AMMO: [1.615, 1.615, 1.72, -1.05], 

	Kind.RADAR: [1.16, 1.16, 2.25, 1.2], 

	Kind.KOZAK: [1.015, 1.015, 1.72, 1.1], 
	Kind.MAXXPRO: [1.1, 1.1, 1.82, 1.05], 
}






const MARK_CAB_X: = 1.19
const MARK_CAB_Y: = 1.72
const MARK_CAB_Z: = -2.42
const MARK_CAB_SIZE: = Vector2(0.5, 0.15)
const MARK_TECH_CAB: = Vector3(1.205, 1.08, -1.42)





const FLANK_SLOTS: = 4
const REAR_SLOTS: = 3



static var _mark_cache: = {}








static var _scorch_mat: StandardMaterial3D = null

static var _wreck_mat: ShaderMaterial = null

signal knocked_out(who)

var kind: int = Kind.TANK


var _deflections: = 0
var team: = 0


var force: = 0:
	set(value):
		if force != value:
			force = value
			_repaint_marks()
var hp: = MAX_HP
var dead: = false










var wreck_boxed: = false




var wreck_box_id: = -1



var dressing: = false








var avoid_inv: = Transform3D()
var avoid_at: = Vector3(1000000000.0, 0.0, 1000000000.0)
var avoid_basis: = Basis()









static var wreck_cover_shared: = true


var tracks_dead: = false
var _flank_damage: = 0.0





var skin_meshes: Array[MeshInstance3D] = []
var skin_mats: Array[ShaderMaterial] = []
var _scar_next: = {}
var _coat_loss: = 0.0
var _coat_sent: = 0.0
var _net_recoil_prev: = 0.0



var _shake_t: = -1.0
var _shake_at: = Vector3.INF
var _shake_n: = 0.0
var _shake_reach: = 0.0



var mobility: = 1.0




var fuel_dry: = false


var _shed_side: = -1
var _shed_chain: TrackChain = null


var track_gone: = [false, false]
var chains: Array[TrackChain] = []
var tyres_gone: = [0, 0]
var _flat_slots: = 0

var _engine_smoke: = 0.0
var _engine_puff: = 0.0

var hits_taken: = 0
var last_zone: = -1
var _last_hit_side: = 0

var crew: VehicleCrew = null

var foliage: TankFoliage = null


var damage_fx: HullDamageFX = null


var era_spent: = 0




var men_paid: = 0



var hit_by: Node = null
var hit_by_ms: = 0

var crew_grade: = 0


var player: = false


var bay: TroopBay = null


var launcher: GradLauncher = null







var heli: Helicopter = null



var lod_stride: = 1



var point_ride: = false
var _pt_left: = -1.0
var _pt_n: = 0



var lb_want: = 0
var lb_step: = 0
var _lb_body = null
var _lb_acc: = 0.0


var net_cid: = -1
var net_xf: = Transform3D.IDENTITY
var _lod_acc: = 0.0
var _lod_n: = 0
var _lod_k: = 1


var ammo: AmmoTruck = null


var radar: RadarTruck = null

var bridger: BridgeLayer = null


var aad: AirDefence = null
const FLAK_GUNS: = preload("res://scripts/vehicles/flak_guns.gd")



var crates: ApcCrates = null


const UTILITY: = preload("res://scripts/vehicles/utility_vehicle.gd")
var utility: UTILITY = null





var hull_ammo = null

var game: Node = null
var map: TacticalMap = null
var cover: CoverSystem = null



var _ray_query: = PhysicsRayQueryParameters3D.new()
var _ray_exclude: Array[RID] = []


var dest: = Vector3.INF
var _route: = PackedVector3Array()
var _leg: = 0
var _reversing: = false









var _road_route: = PackedVector3Array()

const ROAD_DETOUR: = 24.0
static var road_run_on: bool = not UserArgs.args.has("--noroadrun")

var _speed: = 0.0

var _road_k: = 1.0
var _road_t: = 0.0




var _yaw_rate: = 0.0
var _steer_lock: = 0.0
var _corner_t: = 0.0
var _corner_v: = INF
var _touch_t: = 0.0


var _kturn: = 0
var _kturn_t: = 0.0
var kturns: = 0

var _creep_cool: = 0

var _turn_blocker: Object = null


var _short_tries: = 0
var _short_ms: = 0
const SHORT_TRIES: = 4
const SHORT_GAP_MS: = 1500
static var short_replans: = 0

var last_want: = 0.0
var _turn_block_t: = 0.0


var _wide: = false


var _floor_from: = Vector3.INF
var _floor_t: = 0.0

var _move_speed: = 0.0

const TURN_BLOCK_S: = 0.9
var contacts: = 0
var slid: = 0.0
var crept: = 0.0
var turn_blocks: = 0
var _factory_exit: = Vector3.INF
var _factory_gate: WeakRef
var _factory_after: = Vector3.INF
var _factory_floor_z: = 0.0

var _factory_base_y: = 0.0
var _factory_collision_mask: = 0
var _hold_t: = 0.0
var _round_t: = 0.0
var _stall_t: = 0.0
var _shuffle_t: = 0.0
var _shuffle_dir: = 1.0




var _snag_t: = 0.0
var _stall_n: = 0
var _replan_t: = 0.0


var _yield_t: = 0.0




var railed: = false


var _mask_was: = 0



var off_run: = false
var _back_issuing: = false
const LORRY_BACK: = preload("res://scripts/logistics/lorry_back.gd")















static var lorry_ghost_on: = not UserArgs.args.has("--nolorryghost")


static func lorry_ghost() -> bool:
	return lorry_ghost_on







func _ghost_lorries() -> void :
	if not lorry_ghost_on or game == null or net_puppet:
		return
	for other: Vehicle in game.vehicles:
		if other == self or not is_instance_valid(other):
			continue
		if kind == Kind.TRUCK or other.kind == Kind.TRUCK:
			add_collision_exception_with(other)
			other.add_collision_exception_with(self)

var _uturn_t: = 0.0


var _uturn_dir: = 1.0



var pit: TankPit = null
var pit_state: int = PitState.NONE


var _pit_after: = Vector3.INF

var pit_tow: PitTow = null



var _pit_next: TankPit = null


var _pit_ride_q: = -1
var _pit_out_t: = 0.0

var _pit_step: int = PitStep.NONE
var _pit_step_t: = 0.0


var _pit_join: = Vector3.INF
var _pit_joining: = false
var _pit_stage_tries: = 0

var _pit_evict_t: = 0.0





var _pose_model: Node3D = null
var _pose_rest: = Transform3D.IDENTITY
var _pose_xf: = Transform3D.IDENTITY
var _pose_x: = Vector2.ZERO
var _pose_v: = Vector2.ZERO
var _pose_want: = Vector2.ZERO
var _pose_live: = false

var _pose_lean: = 0

var pit_pose_peak: = 0.0
var pit_thumps: = 0


var _pose_at: = Vector3.INF
var _pose_seated: = false

var pit_puffs: = 0







var ride_y: = 0.0


var _rock_y: = 0.0

var _rock_ramp: = false








static var face_guard_on: = not UserArgs.args.has("--nofaceguard")


const FACE_STEP: = 1.2

static var face_stops: = 0



var _on_bridge: = false


var _crush_acc: = 0.0



var _ram_t: = 0.0


var _bulldozing: = false

var face_dir: = Vector3.INF




var _then: = Vector3.INF
var _then_tries: = 0



var route_queue: Array = []
var _rq_popping: = false
const THEN_TRIES: = 3

var _stale_n: = 0








var odometer: = 0.0

var _track_acc: = 0.0



var _dust_acc: = 0.0



var _dust_side: = 1.0


var _jams: Array = []
var shuffles: = 0
var gave_up: = 0
var arrivals: = 0


var _turret: Node3D = null
var _muzzle: Marker3D = null


var gun_lay: GunLay = null

var aerials: AerialSway = null
var _turret_yaw: = 0.0

var _turret_idle_t: = 0.0
const TURRET_HOME_AFTER: = 6.0
static var old_turret_home: bool = UserArgs.args.has("--oldturrethome")
var _turret_rest_pos: = Vector3.ZERO
var _target: Soldier = null
var _target_t: = 0.0


var _target_candidates: Array = []
var _target_ranked: Array[Soldier] = []
var _target_scores: Array[float] = []









const PICK_RETRY: = 0.3
var _pick_cd: = 0.0
var _target_pos: = PackedVector3Array()
var _target_cluster: = PackedInt32Array()
















var _auto_hull: Vehicle = null
var _hull_pick_cd: = 0.0
const HULL_PICK_EVERY: = 0.6


const HULL_PICK_RAYS: = 3

var _auto_struct = null
var _struct_cd: = 0.0
const STRUCT_PICK_EVERY: = 1.5


static var _no_armour: = -1


static func _no_armour_first() -> bool:
	if _no_armour < 0:
		_no_armour = 1 if UserArgs.args.has("--noarmourfirst") else 0
	return _no_armour == 1





var armour_first_off: = false



const WAY_BACK: = preload("res://scripts/vehicles/way_back.gd")

const KILLER_FIRST: = preload("res://scripts/vehicles/killer_first.gd")


const MISSILE_WARNING: = preload("res://scripts/vehicles/missile_warning.gd")
var dodge_t: = 0.0
var dodge_dir: = 0.0

const HULL_AND_MEN: = preload("res://scripts/vehicles/hull_and_men.gd")
var men_watch: = Vector3.INF
var men_watch_t: = -1000000000.0
var way_back = null
var trail: = PackedVector3Array()

var hull_direct = null
var attack_man: Soldier = null
var attack_hull: Vehicle = null



var attack_wall = null



var _forced_aim: = Vector3.INF





var _attack_drive: = 0.0


var _attack_issuing: = false
var _laid_t: = 0.0
var _reload_t: = 0.0
var _recoil: = 0.0




var tactics: ArmourTactics = null


var _tactics_issuing: = false



var carrier_drive = null



var reverse_reach: = REVERSE_MAX



var _seen: = {}


var _bracket_on: Vehicle = null
var _bracket_at: = Vector3.INF
var _bracket_n: = 0


var _smoke_clear_on: Vehicle = null
var _smoke_clear_at: = -1000
const SMOKE_ASK: = 6


var _mg: Node3D = null
var _mg_barrel: Node3D = null
var _mg_barrel_rest_z: = -0.3
var _mg_muzzle: Marker3D = null
var _mg_yaw: = 0.0
var _mg_cls: SoldierClass = null
var _mg_target: Soldier = null




var _mg_air = null

var mg_ugv = null
var mg_ugv_look: = 0.0
var _mg_pitch: = 0.0


var _mg_iv: float = MG_INTERVAL
var _mg_rl: float = MG_RELOAD
var _mg_hold_s: float = MG_HOLD
var _mg_trav: float = MG_TRAVERSE
var _mg_lay_e: float = MG_LAY
var _mg_burst_n: Array = MG_BURST
var _mg_gap_t: Array = MG_GAP
var _mg_kick: float = 0.05
var _mg_reach: float = MG_RANGE
var _mg_cap: int = MG_BELT
var _mg_air_t: = 0.0

var air_rounds: = 0
var air_hits: = 0
var _mg_hold: = 0.0
var _mg_cd: = 0.0
var _mg_left: = 0
var _mg_belt: = MG_BELT
var _mg_reload: = 0.0
var _mg_flash: = 0.0
var _mg_rounds: = 0

var _coax_muzzle: Marker3D = null
var _technical_feed: Node3D = null
var _technical_eject: GPUParticles3D = null


var _technical_gunner: Soldier = null


var zu: ZU = null

var hatch: HATCH_GUNNER = null

var digger_rig: DiggerRig = null
var digger: DiggerWork = null

var jeep: JEEP = null

var ugv: UGV_HULL = null

var apc_gun: RefCounted = null

var bmp_guns: RefCounted = null

var mg_wild: = 1.0


var _ifv_hull: Vehicle = null
var _ifv_rest: = Vector3.ZERO
var _ifv_laid: = 0.0
var _tow_t: = 0.0
var tows_fired: = 0


var _gear: MeshInstance3D = null
var _gear_primed: = false
var _gear_pos: = Vector3.ZERO
var _gear_yaw: = 0.0
var _travel_l: = 0.0
var _travel_r: = 0.0
var _gear_sent: = Vector4.ZERO



static var gear_on: = true







const RIDE_AXLE_Z: = [-1.95, 1.06, 2.24]
const RIDE_HALF_TRACK: = 1.01

const RIDE_BASE: = 3.6


const RIDE_PIVOT: = Vector3(0.0, 1.05, -0.15)



const RIDE_ROLL_Y: = 0.6




const RIDE_HZ: = Vector3(1.6, 1.35, 1.15)
const RIDE_ZETA: = Vector3(0.3, 0.32, 0.3)


const RIDE_FULL_SPEED: = 4.2








const RIDE_ROUGH: = 0.045
const RIDE_ROUGH_FREQ: = 0.45



const RIDE_POT_CELL: = 2.5
const RIDE_POT_CHANCE: = 0.2
const RIDE_POT_DEPTH: = Vector2(0.13, 0.26)
const RIDE_POT_RADIUS: = Vector2(0.32, 0.62)


const RIDE_SQUAT: = 0.0045
const RIDE_LEAN: = 0.0075


const RIDE_MAX: = Vector3(0.14, 0.09, 0.09)


static var ride_on: = not UserArgs.args.has("--notruckride")
static var _ride_noise: FastNoiseLite = null


var _ride_body: Node3D = null
var _ride_k: = 1.0

var _model_k: = 1.0



var _ride_axles: Array = RIDE_AXLE_Z
var _ride_half: float = RIDE_HALF_TRACK
var _ride_base: float = RIDE_BASE
var _ride_pivot: Vector3 = RIDE_PIVOT
var _ride_roll_y: float = RIDE_ROLL_Y


































const RIDE_TANK: = {











	Kind.APC: {
		&"axles": [-1.38, -0.685, -0.01, 0.65, 1.32], &"half": 1.12, 
		&"pivot": Vector3(0.0, 0.85, 0.0), &"roll_y": 0.5, 
		&"hz": Vector3(1.4, 1.0, 1.55), &"zeta": Vector3(0.28, 0.17, 0.3), 
		&"full": 3.0, &"road": 1.35, &"squat": 0.0085, &"dive": 0.0175, &"lean": 0.0048, 
		&"max": Vector3(0.12, 0.115, 0.075), 
	}, 



	Kind.MTLB: {
		&"axles": [-1.72, -0.97, -0.24, 0.49, 1.23, 1.96], &"half": 1.27, 
		&"pivot": Vector3(0.0, 0.8, 0.0), &"roll_y": 0.5, 
		&"hz": Vector3(1.35, 0.95, 1.5), &"zeta": Vector3(0.28, 0.17, 0.3), 
		&"full": 3.0, &"road": 1.35, &"squat": 0.008, &"dive": 0.0165, &"lean": 0.0045, 
		&"max": Vector3(0.12, 0.11, 0.075), 
	}, 
	Kind.LEOPARD: {




		&"axles": [-2.6, -1.77, -0.96, -0.15, 0.75, 1.54, 2.31], &"half": 1.41, 
		&"pivot": Vector3(0.0, 1.1, -0.1), &"roll_y": 0.55, 
		&"hz": Vector3(1.1, 0.9, 1.25), &"zeta": Vector3(0.34, 0.28, 0.38), 
		&"full": 3.2, &"road": 1.25, &"squat": 0.006, &"lean": 0.0026, 
		&"max": Vector3(0.12, 0.07, 0.06), 
	}, 
	Kind.T90: {





		&"axles": [-2.4, -1.63, -0.83, -0.04, 0.74, 1.58], &"half": 1.33, 
		&"pivot": Vector3(0.0, 1.0, 0.0), &"roll_y": 0.55, 
		&"hz": Vector3(1.15, 0.95, 1.3), &"zeta": Vector3(0.32, 0.26, 0.36), 
		&"full": 3.2, &"road": 1.25, &"squat": 0.0065, &"lean": 0.003, 
		&"max": Vector3(0.12, 0.075, 0.06), 
	}, 
	Kind.T72: {



		&"axles": [-2.283, -1.42, -0.631, 0.157, 0.982, 1.768], &"half": 1.43, 
		&"pivot": Vector3(0.0, 1.0, 0.0), &"roll_y": 0.55, 
		&"hz": Vector3(1.15, 0.95, 1.3), &"zeta": Vector3(0.32, 0.26, 0.36), 
		&"full": 3.2, &"road": 1.25, &"squat": 0.0065, &"lean": 0.003, 
		&"max": Vector3(0.12, 0.075, 0.06), 
	}, 



	Kind.STRYKER: {
		&"axles": [-2.068, -0.853, 0.634, 1.867], &"half": 1.22, 
		&"pivot": Vector3(0.0, 1.15, 0.0), &"roll_y": 0.75, 
		&"hz": Vector3(1.5, 1.15, 1.2), &"zeta": Vector3(0.3, 0.26, 0.28), 
		&"full": 3.4, &"road": 0.95, &"squat": 0.0055, &"dive": 0.0115, &"lean": 0.0085, 
		&"max": Vector3(0.12, 0.085, 0.085), 
	}, 
	Kind.BTR: {
		&"axles": [-2.11, -0.703, 0.948, 2.32], &"half": 1.278, 
		&"pivot": Vector3(0.0, 1.05, 0.0), &"roll_y": 0.7, 
		&"hz": Vector3(1.35, 1.05, 1.05), &"zeta": Vector3(0.28, 0.24, 0.26), 
		&"full": 3.4, &"road": 1.0, &"squat": 0.0065, &"dive": 0.0135, &"lean": 0.0105, 
		&"max": Vector3(0.13, 0.09, 0.095), 
	}, 


	Kind.BMP: {
		&"axles": [-1.85, -1.018, -0.175, 0.624, 1.45, 2.29], &"half": 1.349, 
		&"pivot": Vector3(0.0, 0.95, 0.0), &"roll_y": 0.5, 
		&"hz": Vector3(1.3, 0.98, 1.4), &"zeta": Vector3(0.3, 0.21, 0.32), 
		&"full": 3.0, &"road": 1.3, &"squat": 0.0075, &"dive": 0.0135, &"lean": 0.004, 
		&"max": Vector3(0.12, 0.095, 0.07), 
	}, 


	Kind.EXCAVATOR: {
		&"axles": [-1.32, -0.87, -0.43, 0.0, 0.42, 0.86, 1.31], &"half": 1.75, 
		&"pivot": Vector3(0.0, 0.7, 0.0), &"roll_y": 0.35, 
		&"hz": Vector3(1.55, 0.85, 1.05), &"zeta": Vector3(0.42, 0.34, 0.36), 
		&"full": 1.6, &"road": 0.75, &"squat": 0.006, &"dive": 0.012, &"lean": 0.003, 
		&"max": Vector3(0.05, 0.045, 0.04), 
	}, 



	Kind.TOS: {
		&"axles": [-2.34, -1.49, -0.69, 0.12, 0.96, 1.77], &"half": 1.36, 
		&"pivot": Vector3(0.0, 1.05, 0.0), &"roll_y": 0.6, 
		&"hz": Vector3(1.05, 0.88, 1.2), &"zeta": Vector3(0.32, 0.26, 0.36), 
		&"full": 3.2, &"road": 1.25, &"squat": 0.0075, &"dive": 0.011, &"lean": 0.0034, 
		&"max": Vector3(0.12, 0.08, 0.065), 
	}, 
}
static var tank_ride_on: = not UserArgs.args.has("--notankride")
const TANK_ROLL_SHARE: = 0.55









































const FIRE_LIFT: = {


	Kind.T90: {
		&"lift": deg_to_rad(2.4), &"fall": 3.8, &"bounce": 0.3, 
		&"rock": deg_to_rad(1.5), &"shove": 0.1, 
		&"foot": Vector2(-2.75, 1.93), 
	}, 


	Kind.T72: {
		&"lift": deg_to_rad(2.4), &"fall": 3.8, &"bounce": 0.3, 
		&"rock": deg_to_rad(1.5), &"shove": 0.1, 
		&"foot": Vector2(-2.64, 2.13), 
	}, 





	Kind.LEOPARD: {
		&"lift": deg_to_rad(2.2), &"fall": 3.4, &"bounce": 0.3, 
		&"rock": deg_to_rad(1.4), &"shove": 0.1, 
		&"foot": Vector2(-2.95, 2.66), 
	}, 
}


const LIFT_ROLL: = 0.7

const LIFT_REST_W: = 0.03
static var fire_lift_on: = not UserArgs.args.has("--nofirelift")

var _rs: = {}





func ride_kick(pitch_rate: float, roll_rate: float) -> void :
	if _rs.is_empty() or _ride_body == null:
		return
	_ride_xd.y += pitch_rate
	_ride_xd.z += roll_rate







func blast_rock(from: Vector3, peak: float) -> void :
	if _ride_body == null or dead or not ride_on or peak <= 0.0:
		return
	var away: = global_position - from
	away.y = 0.0
	if away.length_squared() < 0.01:
		return
	var d: = global_transform.basis.inverse() * away.normalized()
	var tank: = not _rs.is_empty()
	var w: float = (((_rs[&"hz"] as Vector3) if tank else RIDE_HZ) * TAU).y
	var z: float = ((_rs[&"zeta"] as Vector3) if tank else RIDE_ZETA).y
	var q: = sqrt(1.0 - z * z)

	var v: = peak * w / exp( - z / q * atan2(q, z))
	_ride_xd.y += v * d.z
	_ride_xd.z -= v * d.x
	_ride_still = false


var _ride_x: = Vector3.ZERO
var _ride_xd: = Vector3.ZERO
var _ride_u: = Vector3.ZERO
var _ride_primed: = false
var _ride_still: = true
var _ride_pos: = Vector3.ZERO
var _ride_fwd: = Vector3.FORWARD
var _ride_v: = 0.0
var _ride_a: = 0.0





var _lift_spec: = {}
var _lift_model: Node3D = null
var _lift_rest: = Transform3D.IDENTITY
var _lift_live: = false
var _lift_a: = 0.0
var _lift_w: = 0.0
var _lift_dir: = Vector3.FORWARD
var _lift_pivot: = Vector3.ZERO
var _lift_landed: = false
var fire_lifts: = 0


var lift_peak: = 0.0
var lift_slams: = 0




var hull_walk = null
var _slots: Array[CoverPoint] = []


var _slots_attached: = false
var _slot_local: Array = []
var _slot_prev: Array = []



const SLOT_VEL_SMOOTH: = 0.07









static var still_skip: = not UserArgs.args.has("--nohullstill")

var _slot_xf: = Transform3D()
var _slot_xf_ok: = false

static var still_slot_skips: = 0
static var still_drive_skips: = 0

var _shape: CollisionShape3D
var _smoke: GPUParticles3D = null
var _glow: OmniLight3D = null
var _flicker: = 0.0



var _soot: StandardMaterial3D = null














var _turret_flying: = false
var _turret_vel: = Vector3.ZERO
var _turret_spin: = Vector3.ZERO



var net_puppet: = false




var variant: = -1

var _net_prev: = Vector3.INF



var net_aboard: = 0
var net_orders: = false
var net_to: = Vector3.INF
var _turret_rest: = 0.0



var _turret_settle: = 0.0
var _turret_from: = Quaternion.IDENTITY
var _turret_to: = Quaternion.IDENTITY
var _turret_scale: = Vector3.ONE







var _cook_left: = 0.0
var _cook_gap: = 0.0
var _cook_burn: = 0.0
var _cook_emit: = 0.0
var _cook_dir: = Vector3.UP
var _cook_seat: = Vector3.ZERO



var _cook_axis: = Vector3.UP
var _cook_jets: = 0


func setup(g: Node, in_kind: int, in_team: int, at: Vector3, facing: Vector3) -> void :
	game = g
	map = g.map
	cover = g.cover




	if utility_kind(in_kind) and not net_puppet and in_team >= 0\
	and in_team < Game.factions.size():
		in_kind = Faction.utility_kind(Game.faction_of(in_team))

	if (in_kind == Kind.STRYKER or in_kind == Kind.BTR) and not net_puppet and in_team >= 0\
	and in_team < Game.factions.size():
		in_kind = Faction.apc_kind(Game.faction_of(in_team))



	if Faction.ARTY_ROLES.has(in_kind) and not net_puppet and in_team >= 0\
	and in_team < Game.factions.size():
		in_kind = Faction.hull_for(Game.faction_of(in_team), in_kind)





	if not net_puppet:
		in_kind = tank_of(in_kind, in_team)
	kind = in_kind
	team = in_team
	hp = max_hp()
	_ray_exclude.clear()
	_ray_exclude.append(get_rid())



	_soot = _shared_scorch_material()


	if kind == Kind.TRUCK and variant < 0 and not net_puppet:
		var net = g.get("supply")
		variant = RebelLorry.next_variant(team, net.get_instance_id() if net != null else 0)



	elif kind != Kind.TRUCK and variant < 0 and not net_puppet:
		variant = posmod(hash(String(name)), 9973)

	collision_layer = Soldier.LAYER_WORLD




	collision_mask = Soldier.LAYER_WORLD
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING


	if kind == Kind.TRUCK and lorry_ghost_on:
		collision_mask = 0
	_ghost_lorries()

	_mg_setup()
	_wide = WideHull.wide_kind(kind)
	var box: Vector3 = HULL[kind]
	_shape = CollisionShape3D.new()
	var bs: = BoxShape3D.new()








	var clear: float = UGV_HULL.CLEARANCE if kind == Kind.UGV and not UGV_HULL.old_box else CLEARANCE
	bs.size = Vector3(box.x, box.y - clear, box.z)
	_shape.shape = bs
	_shape.position = Vector3(0.0, clear + (box.y - clear) * 0.5, 0.0)
	add_child(_shape)

	_build_visual()














	if ROLE[kind] == Kind.HIND:
		collision_mask = 0
	elif not net_puppet:
		_build_slots(box)


	if net_puppet:
		collision_mask = 0














	if TroopBay.SEATS.has(kind):
		bay = TroopBay.new()
		bay.name = "Bay"
		add_child(bay)
		bay.setup(self, g)

	if (ROLE[kind] == Kind.APC or is_mrap()) and ApcCrates.enabled:
		crates = ApcCrates.new()
		crates.name = "Crates"
		add_child(crates)
		crates.setup(self, g)

	if is_utility() and UTILITY.enabled and not net_puppet:
		utility = UTILITY.new()
		add_child(utility)
		utility.setup(self, g)

	if is_digger() and not net_puppet:
		digger = DiggerWork.new()
		digger.setup(self, g)

	if VehicleCrew.enabled and kind < VehicleCrew.SEATS_OF.size()\
	and VehicleCrew.SEATS_OF[kind] > 0:
		crew = VehicleCrew.new()
		crew.name = "Crew"
		add_child(crew)
		crew.setup(self, g)

	global_position = Vector3(at.x, 0.0, at.z)
	var f: = Vector3(facing.x, 0.0, facing.z)
	if f.length_squared() < 0.001:
		f = Vector3.FORWARD
	look_at(global_position + f.normalized(), Vector3.UP)
	if net_puppet:
		return



	if ArmourTactics.enabled and (is_tank() or is_ifv() or is_utility() or is_mrap() or is_apc()):
		tactics = ArmourTactics.new()
		tactics.setup(self, g)
	_publish_slots()
	_hang_slots(true)










func _pit_slots(on: bool) -> void :
	if not TankPit.evict_on or cover == null or not is_instance_valid(cover)\
	or net_puppet:
		return
	if not on and _slots_attached:
		cover.detach(self)
		_slots_attached = false
	elif on and not dead:
		_hang_slots(true)












func _hang_slots(live: bool) -> void :
	if _slots_attached or cover == null or not is_instance_valid(cover)\
	or net_puppet or _slots.is_empty():
		return

	if TankPit.evict_on and game != null and game.has_method("pit_ride_y")\
	and game.pit_ride_y(global_position) < -0.3:
		return

	if live and is_logistics() and kind != Kind.SAM and logistics_cover_off():
		return
	cover.attach(self, _slots, team)
	_slots_attached = true





static func visual_of(kind: int, team: int, variant: = 0) -> Array:

	kind = tank_of(kind, team)
	var path: = T90_SCENE
	var bake: = "tools/blender/bake_t90.py, then tools/bake_armour.gd -- --only=t90"
	var rebel_lorry: = false
	if kind == Kind.APC:
		path = APC_SCENE
	elif kind == Kind.MTLB:
		path = MTLB_SCENE
	elif kind == Kind.TOS:
		path = TOS_SCENE
	elif kind == Kind.STRYKER:
		path = STRYKER_SCENE
	elif kind == Kind.BTR:
		path = BTR_SCENE
	elif kind == Kind.TRUCK:
		path = M35Truck.SCENE if M35Truck.on else TRUCK_SCENE
		bake = "tools/bake_m35.gd" if M35Truck.on else "tools/bake_truck.gd"


		var rebel: = RebelLorry.scene_path(Game.faction_of(team), variant)
		if rebel != "":
			path = rebel
			bake = "tools/bake_rebel_lorry.gd"
			rebel_lorry = true
	elif kind == Kind.GRAD:
		path = GRAD_SCENE
		bake = GRAD_HULL.BAKE
	elif kind == Kind.BM13:
		path = BM13_SCENE
		bake = BM13_HULL.BAKE
	elif kind == Kind.SCUD:
		path = SCUD_HULL.SCENE
		bake = SCUD_HULL.BAKE
	elif kind == Kind.TECHNICAL:

		path = TECHNICAL_SCENE if ZU.enabled else OLD_TECHNICAL_SCENE
		bake = "tools/blender/bake_technical_zu.py, then tools/bake_armour.gd -- --only=technical"\
		if ZU.enabled else "tools/bake_technical.gd"
	elif kind == Kind.KOZAK:
		path = KOZAK_SCENE
	elif kind == Kind.MAXXPRO:
		path = MAXXPRO_SCENE
	elif kind == Kind.JEEP:
		path = JEEP_SCENE
	elif kind == Kind.UGV:
		path = UGV_SCENE
		bake = "tools/blender/bake_ugv.py, then tools/bake_armour.gd -- --only=ugv"
	elif kind == Kind.EXCAVATOR:
		path = EXCAVATOR_SCENE
		bake = "tools/blender/bake_excavator.py, tools/bake_armour.gd -- --only=excavator, then tools/bake_excavator.gd"
	elif kind == Kind.ARTILLERY:


		path = M35Truck.SCENE
		bake = "tools/bake_m35.gd"
	elif ROLE[kind] == Kind.HIND:


		path = HIND_SCENE
		bake = "tools/bake_hind.gd"
		if Helicopter.scene_for(kind) != "":
			path = Helicopter.scene_for(kind)
			bake = Helicopter.bake_for(kind)
	elif kind == Kind.LEOPARD:
		path = LEOPARD_SCENE
	elif kind == Kind.BMP:
		path = BMP_SCENE
	elif kind == Kind.BRADLEY:
		path = BRADLEY_SCENE
	elif kind == Kind.T90:
		path = T90_SCENE
	elif kind == Kind.T72:
		path = T72_SCENE
		bake = "tools/blender/bake_t72.py, then tools/bake_armour.gd -- --only=t72"
	elif kind == Kind.AMMO:



		path = AmmoHull.scene_path(Game.faction_of(team))
		bake = AmmoHull.bake_of(Game.faction_of(team))
	elif kind == Kind.RADAR:
		path = RADAR_SCENE
		bake = "tools/blender/bake_radar_truck.py"
	elif kind == Kind.SAM:


		path = SamHull.scene_path(Game.faction_of(team))
		bake = SamHull.bake_of(Game.faction_of(team))
	elif kind == Kind.BRIDGE:


		path = BridgeLayer.scene_path(Game.faction_of(team))
	return [path, bake, rebel_lorry]


func _build_visual() -> void :


	if kind == Kind.TANK and not net_puppet:
		kind = tank_of(kind, team)
	var vis: = visual_of(kind, team, variant)
	var path: String = vis[0]
	var bake: String = vis[1]
	var rebel_lorry: bool = vis[2]


	var open_scene: String = OPEN_LORRY.scene_for(self) if kind == Kind.TRUCK else ""
	if open_scene != "":
		path = open_scene
	if not ResourceLoader.exists(path):


		push_warning("%s missing -- run %s" % [path, bake])
		var box: Vector3 = HULL[kind]
		var mi: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = box
		mi.mesh = bm
		mi.position = Vector3(0.0, box.y * 0.5, 0.0)
		add_child(mi)
		return
	var model: = (load(path) as PackedScene).instantiate() as Node3D
	model.name = "Model"
	var k: float = MODEL_SCALE[kind]

	if kind == Kind.AMMO:
		k *= AmmoHull.scale_of(Game.faction_of(team))

	if kind == Kind.ARTILLERY and M35Truck.on:
		k = MODEL_SCALE[Kind.TRUCK]
	_model_k = k
	if not is_equal_approx(k, 1.0):
		model.scale = Vector3.ONE * k
	if kind == Kind.ARTILLERY and not M35Truck.on:


		model.position.y = 0.49
	add_child(model)
	_gear = model.get_node_or_null("Gear") as MeshInstance3D
	_steer_base = AmmoHull.steer_base(Game.faction_of(team)) if kind == Kind.AMMO\
	else float(STEER_BASE.get(kind, 0.0))



	if (kind == Kind.TRUCK or (kind == Kind.ARTILLERY and M35Truck.on)) and _gear != null:
		_ride_body = model.get_node_or_null("Body") as Node3D
		_ride_k = k
		if rebel_lorry:
			RebelLorry.fit(self, model, Game.faction_of(team), variant)
		elif M35Truck.on:
			M35Truck.fit(self, model)
			_steer_base = M35Truck.STEER_BASE

			OPEN_LORRY.fit(self, model)


	elif kind == Kind.GRAD and _gear != null and model.get_node_or_null("Body") != null:
		_ride_body = model.get_node_or_null("Body") as Node3D
		_ride_k = k
		GRAD_HULL.fit(self, model)

	elif kind == Kind.BM13 and _gear != null and model.get_node_or_null("Body") != null:
		_ride_body = model.get_node_or_null("Body") as Node3D
		_ride_k = k
		BM13_HULL.fit(self, model)


	elif kind == Kind.SCUD and _gear != null and model.get_node_or_null("Body") != null:
		_ride_body = model.get_node_or_null("Body") as Node3D
		_ride_k = k
		SCUD_HULL.fit(self, model)




	elif (RIDE_TANK.has(kind) or is_mrap() or is_jeep() or is_ugv() or kind == Kind.SAM or kind == Kind.BRIDGE
			or (kind == Kind.TECHNICAL and ZU.enabled))\
			and _gear != null and tank_ride_on:
		var sprung: = Node3D.new()
		sprung.name = "Sprung"
		model.add_child(sprung)
		for child in model.get_children():
			if child == sprung or child == _gear:
				continue


			child.owner = null
			model.remove_child(child)
			sprung.add_child(child)
		_ride_body = sprung
		_ride_k = k
		_rs = SamHull.ride_of(Game.faction_of(team)) if kind == Kind.SAM\
		else (BridgeLayer.ride_of(Game.faction_of(team)) if kind == Kind.BRIDGE
			else (MRAP.RIDE[kind] if is_mrap()
				else (JEEP.RIDE if is_jeep() else (UGV_HULL.RIDE if is_ugv()
					else (ZU.RIDE if kind == Kind.TECHNICAL else RIDE_TANK[kind])))))


	if FIRE_LIFT.has(kind) and fire_lift_on:
		_lift_spec = FIRE_LIFT[kind]
		_lift_model = model
		_lift_rest = model.transform


	if ROLE[kind] != Kind.HIND:
		_pose_model = model
		_pose_rest = model.transform

	if kind == Kind.TECHNICAL and not ZU.enabled:
		_apply_technical_camo(model)


	var turret: = model.get_node_or_null("Turret") as Node3D
	if not _rs.is_empty() and _ride_body != null:
		turret = _ride_body.get_node_or_null("Turret") as Node3D



	if kind == Kind.BRIDGE:
		turret = null
	if is_ifv():


		_build_ifv(turret)
	elif is_utility():


		pass
	elif kind == Kind.TOS:


		pass
	elif is_mrap() or is_apc() or (kind == Kind.TECHNICAL and ZU.enabled):



		pass
	else:
		_turret = turret
		if _turret != null:
			_muzzle = _turret.get_node_or_null("Muzzle")
			_turret_rest_pos = _turret.position


			gun_lay = GunLay.make(self, _turret)
			if gun_lay != null and gun_lay.muzzle != null:
				_muzzle = gun_lay.muzzle
			aerials = AerialSway.make(self, _turret)
	if kind == Kind.TECHNICAL:
		if ZU.enabled:
			_build_zu(model)
		else:
			_build_technical_mg()
	elif is_mrap():
		_build_mg(turret)
		apc_gun = APC_GUNS.make(self, _mg_barrel)
		_mrap_gun_parts(_ride_body if _ride_body != null else model)
	elif is_apc():
		_build_mg(turret)
		apc_gun = APC_GUNS.make(self, _mg_barrel)


		if kind == Kind.STRYKER:
			_mrap_gun_parts(_ride_body if _ride_body != null else model)
		else:
			aerials = AerialSway.make(self, _ride_body if _ride_body != null else model)
	elif is_jeep():

		jeep = JEEP.new()
		jeep.setup(self, model)
	elif is_ugv():

		ugv = UGV_HULL.new()
		ugv.setup(self, model)
		aerials = AerialSway.make(self, _ride_body if _ride_body != null else model)
	elif kind == Kind.AMMO:
		_build_ammo_truck(model)
	elif kind == Kind.RADAR:
		_build_radar_truck(model)
	elif kind == Kind.SAM:

		aad = FLAK_GUNS.new() if SamHull.spec_of(Game.faction_of(team)).get("guns", false)\
		else AirDefence.new()
		aad.name = "AirDefence"
		add_child(aad)
		aad.setup(self, game, model)
	elif kind == Kind.BRIDGE:
		bridger = BridgeLayer.new()
		bridger.name = "BridgeLayer"
		add_child(bridger)
		bridger.setup(self, game, model)
	elif kind == Kind.EXCAVATOR:

		digger_rig = DiggerRig.make(self, _ride_body if _ride_body != null else model)
	elif is_tank() and _turret != null and coax_on:
		_build_coax()
	var stowage = load("res://scripts/vehicles/hull_ammo.gd")
	if stowage.carries(self):
		hull_ammo = stowage.make(self)










	elif ROLE[kind] == Kind.HIND:
		heli = Helicopter.new()
		heli.name = "Flight"
		add_child(heli)
		heli.setup(self, game, model)
	elif kind == Kind.GRAD:
		var rack: = GRAD_HULL.rack_of(model)
		if rack == null:
			push_warning("%s has no Body/Rack -- re-run %s" % [path, GRAD_HULL.BAKE])
		else:
			launcher = GradLauncher.new()
			launcher.name = "Launcher"
			add_child(launcher)
			launcher.setup(self, game, rack)
	elif kind == Kind.BM13:

		var rack: = BM13_HULL.rack_of(model)
		if rack == null:
			push_warning("%s has no Body/Rack -- re-run %s" % [path, BM13_HULL.BAKE])
		else:
			launcher = Bm13Launcher.new()
			launcher.name = "Launcher"
			add_child(launcher)
			launcher.setup(self, game, rack)
	elif kind == Kind.SCUD:

		launcher = ScudLauncher.new()
		launcher.name = "ScudLauncher"
		add_child(launcher)
		launcher.setup(self, game, model)
	elif kind == Kind.ARTILLERY:

		launcher = HowitzerLauncher.new() if M35Truck.on else HeavyArtilleryLauncher.new()
		launcher.name = "HeavyArtilleryLauncher"
		add_child(launcher)
		launcher.setup(self, game, model)
	elif kind == Kind.TOS:
		if turret == null:
			push_warning("%s has no Turret -- re-run tools/bake_armour.gd -- --only=tos" % path)
		else:
			launcher = TosLauncher.new()
			launcher.name = "TosLauncher"
			add_child(launcher)
			launcher.setup(self, game, turret)


	VehicleSkin.dress(self, model)
	if rebel_lorry:
		RebelLorry.paint(self, Game.faction_of(team), variant)
	if kind == Kind.EXCAVATOR:
		DiggerSkin.paint(self)


	foliage = TankFoliage.dress(self, model)
	_build_markings()





















func _build_markings() -> void :

	if is_digger():
		return




	var accent: Color = Game.force_accent(team, force)
	var mat: = _mark_mat(team, accent)




	var k: float = MODEL_SCALE[kind]



	var painted: Node3D = _ride_body if _ride_body != null else self

	if is_ugv():
		UGV_HULL.mark(self, mat, painted)
		return





	var own: Dictionary = RebelLorry.marks_for(Game.faction_of(team), variant)\
	if kind == Kind.TRUCK else {}
	if not own.is_empty():
		var dsz: Vector2 = own.deck_size
		_mark_plate(painted, _shared_mark_mesh(Vector3(dsz.x, 0.03, dsz.y)), mat, own.deck)
		var cab_at: Vector3 = own.cab
		var cbm: = _shared_mark_mesh(Vector3(0.04, MARK_CAB_SIZE.y, MARK_CAB_SIZE.x))
		for side in [-1.0, 1.0]:
			_mark_plate(painted, cbm, mat, Vector3(cab_at.x * side, cab_at.y, cab_at.z))
		return





	if kind == Kind.AMMO:
		own = AmmoHull.marks_for(Game.faction_of(team))

	elif kind == Kind.SAM:
		own = SamHull.marks_for(Game.faction_of(team))
	if not own.is_empty():
		var dsz: Vector2 = own.deck_size
		_mark_plate(painted, _shared_mark_mesh(Vector3(dsz.x, 0.03, dsz.y)), mat, own.deck)
		var f: Array = own.flank
		var fm: = _shared_mark_mesh(Vector3(0.04, MARK_FLANK_SIZE.y, MARK_FLANK_SIZE.x))
		var tilt: float = float(own.get("flank_tilt", 0.0))
		_mark_plate(painted, fm, mat, Vector3( - float(f[0]), f[2], f[3]), - tilt)
		_mark_plate(painted, fm, mat, Vector3(float(f[1]), f[2], f[3]), tilt)
		return



	if M35Truck.on and (kind == Kind.TRUCK or kind == Kind.ARTILLERY):
		M35Truck.mark(self, mat, painted)
		return


	if kind == Kind.TECHNICAL and ZU.enabled:
		ZU.mark(self, mat, painted)
		return


	var deck: = Vector3(MARK_DECK_SIZE.x, 0.03, MARK_DECK_SIZE.y) * k
	_mark_plate(painted, _shared_mark_mesh(deck), mat, 
		Vector3(0.0, MARK_DECK_Y[kind], MARK_DECK_Z[kind]) * k)






	var cheek_on: Node3D = _turret if _turret != null\
	else (_mg if is_ifv() else null)
	if MARK_CHEEK_OF.has(kind) and cheek_on != null:
		var c: Array = MARK_CHEEK_OF[kind]
		var cm: = _shared_mark_mesh(Vector3(0.04, MARK_CHEEK_SIZE.y, 
			MARK_CHEEK_SIZE.x))
		var left: = Vector3( - float(c[0]), c[2], c[3]) if c.size() < 6\
		else Vector3( - float(c[0]), c[4], c[5])
		_mark_plate(cheek_on, cm, mat, left)
		_mark_plate(cheek_on, cm, mat, Vector3(float(c[1]), c[2], c[3]))
	elif MARK_FLANK_OF.has(kind):
		var f: Array = MARK_FLANK_OF[kind]
		var fm: = _shared_mark_mesh(Vector3(0.04, MARK_FLANK_SIZE.y, 
			MARK_FLANK_SIZE.x))


		var on: Node3D = painted if is_mrap() or is_apc() or is_tank() else self
		var lean: float = float(f[4]) if f.size() > 4 else 0.0
		_mark_plate(on, fm, mat, Vector3( - float(f[0]), f[2], f[3]), - lean)
		_mark_plate(on, fm, mat, Vector3(float(f[0]), f[2], f[3]), lean)
	elif kind == Kind.GRAD:

		GRAD_HULL.mark(self, mat, painted)
	elif kind == Kind.BM13:

		BM13_HULL.mark(self, mat, painted)
	elif kind == Kind.SCUD:

		SCUD_HULL.mark(self, mat, painted)
	elif kind == Kind.TRUCK:
		var cab: = Vector3(0.04, MARK_CAB_SIZE.y, MARK_CAB_SIZE.x) * k
		var cbm: = _shared_mark_mesh(cab)
		for side in [-1.0, 1.0]:
			_mark_plate(painted, cbm, mat, Vector3(MARK_CAB_X * side, 
				MARK_CAB_Y, MARK_CAB_Z) * k)
	elif kind == Kind.TECHNICAL:
		var cab: = Vector3(0.025, MARK_CAB_SIZE.y, MARK_CAB_SIZE.x)
		var cbm: = _shared_mark_mesh(cab)
		for side in [-1.0, 1.0]:
			_mark_plate(self, cbm, mat, Vector3(MARK_TECH_CAB.x * side, 
				MARK_TECH_CAB.y, MARK_TECH_CAB.z))
	elif kind == Kind.ARTILLERY:
		var flank: = Vector3(0.035, 0.24, 0.78)
		var fm: = _shared_mark_mesh(flank)
		for side in [-1.0, 1.0]:
			_mark_plate(self, fm, mat, Vector3(1.67 * side, 2.25, 0.55))





func _mark_plate(under: Node3D, mesh: Mesh, mat: Material, at: Vector3, tilt: = 0.0) -> void :
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	if not is_zero_approx(tilt):
		mi.rotation.z = tilt


	if under == _ride_body and not is_equal_approx(_ride_k, 1.0):
		mi.position = at / _ride_k
		mi.scale = Vector3.ONE / _ride_k
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(mi)
	_mark_plates.append(mi)



var _mark_plates: Array = []


func _repaint_marks() -> void :
	if _mark_plates.is_empty():
		return
	var mat: = _mark_mat(team, Game.force_accent(team, force))
	for mi in _mark_plates:
		if is_instance_valid(mi):
			mi.material_override = mat






static func _mark_mat(for_team: int, accent: Color) -> StandardMaterial3D:



	var key: = "mark%d:%s" % [for_team, accent.to_html(false)]
	var m: StandardMaterial3D = _mark_cache.get(key)
	if m == null:
		m = StandardMaterial3D.new()
		m.albedo_color = accent.darkened(0.12)
		m.roughness = 0.62
		m.metallic = 0.0
		m.emission_enabled = true
		m.emission = accent
		m.emission_energy_multiplier = 0.3
		_mark_cache[key] = m
	return m


static func _shared_mark_mesh(size: Vector3) -> BoxMesh:
	var key: = "mesh%v" % size
	var m: BoxMesh = _mark_cache.get(key)
	if m == null:
		m = BoxMesh.new()
		m.size = size
		_mark_cache[key] = m
	return m




static func clear_shared_cache() -> void :
	_mark_cache.clear()
	_scorch_mat = null
	_wreck_mat = null







static func _shared_scorch_material() -> StandardMaterial3D:
	if _scorch_mat == null:
		_scorch_mat = StandardMaterial3D.new()
		_scorch_mat.albedo_color = Color(0.05, 0.045, 0.04, 0.72)
		_scorch_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_scorch_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		_scorch_mat.roughness = 1.0
		_scorch_mat.metallic = 0.0
	return _scorch_mat







func _apply_technical_camo(model: Node3D) -> void :
	var pal: Dictionary = Game.TEAM_CAMO[team % Game.TEAM_CAMO.size()]
	var seed: = randf()
	var warm: = randf_range(-0.12, 0.16)
	var base: Color = (pal.base as Color).lerp(Color(0.48, 0.35, 0.19), 
		maxf(warm, 0.0)).lerp(Color(0.2, 0.29, 0.18), maxf( - warm, 0.0))
	var blotch: Color = pal.blotch as Color
	var value_shift: = randf_range(-0.08, 0.12)
	blotch = blotch.lightened(value_shift) if value_shift >= 0.0\
	else blotch.darkened( - value_shift)
	var dark: Color = (pal.dark as Color).lerp(Color(0.09, 0.08, 0.06), randf_range(0.0, 0.35))
	for mi: MeshInstance3D in _all_meshes(model):
		var paint: = false
		for surface in mi.mesh.get_surface_count():
			var src: = mi.mesh.surface_get_material(surface)
			if src != null and src.resource_name.contains("toyota_destroy"):
				paint = true
				break
		if not paint:
			continue
		var mat: = ShaderMaterial.new()
		mat.shader = preload("res://shaders/technical_camo.gdshader")
		mat.set_shader_parameter(&"camo_base", base)
		mat.set_shader_parameter(&"camo_blotch", blotch)
		mat.set_shader_parameter(&"camo_dark", dark)
		mat.set_shader_parameter(&"camo_seed", seed)
		mat.set_shader_parameter(&"camo_alpha", randf_range(0.48, 0.64))
		mi.material_overlay = mat


static func _all_meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var here: Node = stack.pop_back()
		if here is MeshInstance3D and (here as MeshInstance3D).mesh != null:
			out.append(here)
		for child in here.get_children():
			stack.append(child)
	return out
















func _build_mg(cupola: Node3D = null) -> void :
	var box: Vector3 = HULL[kind]
	_mg_cls = _make_mg_class()




	if cupola != null and cupola.get_node_or_null("Gun") != null:
		_mg = cupola
		_mg_barrel = cupola.get_node("Gun") as Node3D
		_mg_barrel_rest_z = _mg_barrel.position.z
		_mg_muzzle = _mg_barrel.get_node_or_null("Muzzle") as Marker3D
		_mg_belt = _mg_cap


		if HATCH_GUNNER.enabled and not is_apc():
			hatch = HATCH_GUNNER.new()
			hatch.name = "Hatch"
			add_child(hatch)
			if not hatch.setup(self, game, cupola):
				hatch.queue_free()
				hatch = null
		return

	var yaw: = Node3D.new()
	yaw.name = "MG"
	yaw.position = Vector3(0.0, box.y, - box.z * 0.16)
	add_child(yaw)
	_mg = yaw

	var steel: = StandardMaterial3D.new()
	steel.albedo_color = Color(0.13, 0.135, 0.125)
	steel.roughness = 0.72
	steel.metallic = 0.35


	_mg_part(yaw, steel, BoxMesh.new(), Vector3(0.34, 0.16, 0.34), 
		Vector3(0.0, 0.08, 0.0))
	_mg_part(yaw, steel, BoxMesh.new(), Vector3(0.16, 0.3, 0.16), 
		Vector3(0.0, 0.31, 0.0))






	_mg_part(yaw, steel, BoxMesh.new(), Vector3(0.86, 0.42, 0.07), 
		Vector3(0.0, 0.63, -0.26))

	_mg_part(yaw, steel, BoxMesh.new(), Vector3(0.16, 0.17, 0.62), 
		Vector3(0.0, 0.55, 0.06))
	_mg_part(yaw, steel, BoxMesh.new(), Vector3(0.24, 0.2, 0.26), 
		Vector3(0.2, 0.52, 0.16))



	var barrel: = Node3D.new()
	barrel.name = "Barrel"
	barrel.position = Vector3(0.0, 0.58, -0.3)
	yaw.add_child(barrel)
	_mg_barrel = barrel










	var mz: = Marker3D.new()
	mz.name = "Muzzle"
	var pkm: = _pintle_pkm()
	if pkm != null:
		barrel.add_child(pkm)
		mz.position = Vector3(0.0, 0.065, -0.841)
	else:
		var cyl: = CylinderMesh.new()
		cyl.top_radius = 0.05
		cyl.bottom_radius = 0.06
		cyl.height = 1.15
		cyl.radial_segments = 8
		var bm: = MeshInstance3D.new()
		bm.mesh = cyl
		bm.material_override = steel
		bm.rotation = Vector3( - PI * 0.5, 0.0, 0.0)
		bm.position = Vector3(0.0, 0.0, -0.58)
		barrel.add_child(bm)
		mz.position = Vector3(0.0, 0.0, -1.18)
	barrel.add_child(mz)
	_mg_muzzle = mz
	_mg_barrel_rest_z = -0.3
	_mg_belt = MG_BELT





static var _pintle_steel: StandardMaterial3D = null






func _build_coax() -> void :
	var off: Vector3 = COAX_OFFSET.get(kind, Vector3(0.36, 0.06, 0.3))
	var face: = -1.4
	var mesh_node: = _turret.get_node_or_null("Mesh") as MeshInstance3D
	if COAX_FACE.has(kind):
		face = COAX_FACE[kind]
	elif mesh_node != null and mesh_node.mesh != null:
		var box: = mesh_node.mesh.get_aabb()
		face = box.position.z + box.size.z * 0.5
		var best: = INF
		for si in mesh_node.mesh.get_surface_count():
			var v: PackedVector3Array = MeshRead.arrays(mesh_node.mesh, si)[Mesh.ARRAY_VERTEX]
			for i in range(0, v.size(), 3):
				var p: = v[i]
				if absf(p.x) > 0.42 and absf(p.x) < 1.0 and p.y > -0.25 and p.y < 0.55\
				and p.z < best:
					best = p.z
		if best < INF:
			face = best



	var gun_y: = 0.2
	if _muzzle != null:
		var at: = _muzzle.position
		var up: = _muzzle.get_parent() as Node3D
		while up != null and up != _turret:
			at = up.transform * at
			up = up.get_parent() as Node3D
		gun_y = at.y
	_mg_belt = COAX_BELT
	_coax_muzzle = Marker3D.new()
	_coax_muzzle.name = "CoaxMuzzle"
	_coax_muzzle.position = Vector3(off.x, gun_y + off.y, face - off.z)
	_turret.add_child(_coax_muzzle)
	var barrel: = MeshInstance3D.new()
	barrel.name = "CoaxBarrel"
	barrel.mesh = _shared_coax_mesh()
	barrel.material_override = _shared_mark_material(&"coax", Color(0.11, 0.11, 0.12), 0.55, 0.6)
	barrel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	barrel.position = Vector3(off.x, gun_y + off.y, face - off.z * 0.5 + 0.05)
	_turret.add_child(barrel)



static var _coax_lying: ArrayMesh = null
static func _shared_coax_mesh() -> Mesh:
	if _coax_lying == null:
		var cyl: = CylinderMesh.new()
		cyl.top_radius = 0.034
		cyl.bottom_radius = 0.038
		cyl.height = 0.6
		cyl.radial_segments = 8
		cyl.rings = 1

		var arr: = cyl.get_mesh_arrays()
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		for i in v.size():
			v[i] = Vector3(v[i].x, v[i].z, - v[i].y)
			n[i] = Vector3(n[i].x, n[i].z, - n[i].y)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		_coax_lying = ArrayMesh.new()
		_coax_lying.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _coax_lying



static func _shared_mark_material(key: StringName, col: Color, rough: float, 
		metal: float) -> StandardMaterial3D:
	var k: = "plain_%s" % key
	if not _mark_cache.has(k):
		var m: = StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = rough
		m.metallic = metal
		_mark_cache[k] = m
	return _mark_cache[k]


func _pintle_pkm() -> Node3D:
	if not Soldier.weapon_models or not ResourceLoader.exists(Soldier.PKM_MODEL):
		return null
	var packed: = load(Soldier.PKM_MODEL) as PackedScene
	if packed == null:
		return null
	var gun: = packed.instantiate() as Node3D
	if gun == null:
		return null
	gun.name = "PKM"
	gun.rotation = Vector3(0.0, PI, 0.0)
	if _pintle_steel == null:
		_pintle_steel = StandardMaterial3D.new()
		_pintle_steel.albedo_color = Color(0.1, 0.1, 0.1)
		_pintle_steel.roughness = 0.62
		_pintle_steel.metallic = 0.42
	for mi in _all_meshes(gun):
		if String(mi.name).ends_with("_steel"):
			mi.material_override = _pintle_steel
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return gun







func _build_zu(model: Node3D) -> void :
	_mg_cls = _make_mg_class()
	_mg_belt = TECH_MG_BELT
	var m: ZU = ZU.new()
	if not m.setup(self, model):
		return
	zu = m
	_mg = m.turret
	_mg_barrel = m.gun
	_mg_barrel_rest_z = m.gun.position.z
	_mg_kick = 0.0
	_mg_muzzle = m.mid
	_mg_pitch = maxf(ZU.ELEV_REST, ZU.floor_at(_mg_yaw))
	m.gun.rotation.x = _mg_pitch
	m.turret.rotation.y = _mg_yaw
	m.paint(model)






func _build_technical_mg() -> void :
	_mg_cls = _make_mg_class()
	_mg_belt = TECH_MG_BELT

	var yaw: = Node3D.new()
	yaw.name = "HeavyMG"
	yaw.position = Vector3(0.0, 1.24, 0.48)
	add_child(yaw)
	_mg = yaw

	var steel: = StandardMaterial3D.new()
	steel.albedo_color = Color(0.105, 0.11, 0.095)
	steel.roughness = 0.62
	steel.metallic = 0.52
	var worn: = StandardMaterial3D.new()
	worn.albedo_color = Color(0.23, 0.205, 0.135)
	worn.roughness = 0.86
	worn.metallic = 0.18
	var brass: = StandardMaterial3D.new()
	brass.albedo_color = Color(0.72, 0.49, 0.16)
	brass.roughness = 0.38
	brass.metallic = 0.72
	var rubber: = StandardMaterial3D.new()
	rubber.albedo_color = Color(0.035, 0.032, 0.028)
	rubber.roughness = 0.94



	_mg_cylinder(yaw, steel, 0.38, 0.16, Vector3(0.0, 0.08, 0.0))
	_mg_cylinder(yaw, steel, 0.095, 0.48, Vector3(0.0, 0.36, 0.0))
	_mg_part(yaw, worn, BoxMesh.new(), Vector3(1.08, 0.56, 0.085), 
		Vector3(0.0, 0.73, -0.31))


	_mg_rod(yaw, steel, Vector3(-0.44, 0.47, -0.27), 
		Vector3(-0.13, 0.2, 0.0), 0.025)
	_mg_rod(yaw, steel, Vector3(0.44, 0.47, -0.27), 
		Vector3(0.13, 0.2, 0.0), 0.025)


	for x in [-0.43, 0.43]:
		for y in [0.52, 0.91]:
			_mg_round(yaw, brass, 0.025, 0.035, Vector3(x, y, -0.36), 
				Vector3(PI * 0.5, 0.0, 0.0))

	for side in [-1.0, 1.0]:
		_mg_part(yaw, steel, BoxMesh.new(), Vector3(0.18, 0.22, 0.68), 
			Vector3(0.135 * side, 0.7, 0.04))
		_mg_part(yaw, worn, BoxMesh.new(), Vector3(0.25, 0.27, 0.34), 
			Vector3(0.32 * side, 0.6, 0.14))

		_mg_part(yaw, steel, BoxMesh.new(), Vector3(0.13, 0.035, 0.2), 
			Vector3(0.32 * side, 0.745, 0.14))
		_mg_rod(yaw, steel, Vector3(0.27 * side, 0.79, 0.1), 
			Vector3(0.37 * side, 0.79, 0.1), 0.014)




	_technical_feed = Node3D.new()
	_technical_feed.name = "MovingAmmoBelts"
	yaw.add_child(_technical_feed)
	for side in [-1.0, 1.0]:
		for i in 8:
			var t: = float(i) / 7.0
			var p: = Vector3(lerpf(0.31, 0.16, t) * side, 
				lerpf(0.7, 0.74, t) - sin(t * PI) * 0.055, 
				lerpf(0.04, -0.03, t))
			_mg_round(_technical_feed, brass, 0.014, 0.075, p, 
				Vector3(0.0, 0.0, PI * 0.5))

	var barrel: = Node3D.new()
	barrel.name = "RecoilingBarrels"
	barrel.position = Vector3(0.0, 0.74, -0.26)
	yaw.add_child(barrel)
	_mg_barrel = barrel
	_mg_barrel_rest_z = barrel.position.z
	for side in [-1.0, 1.0]:
		var tube: = CylinderMesh.new()
		tube.top_radius = 0.052
		tube.bottom_radius = 0.072
		tube.height = 1.72
		tube.radial_segments = 10
		var mi: = MeshInstance3D.new()
		mi.mesh = tube
		mi.material_override = steel
		mi.rotation.x = - PI * 0.5
		mi.position = Vector3(0.13 * side, 0.0, -0.86)
		barrel.add_child(mi)


		var collar: = CylinderMesh.new()
		collar.top_radius = 0.082
		collar.bottom_radius = 0.082
		collar.height = 0.22
		collar.radial_segments = 10
		var cm: = MeshInstance3D.new()
		cm.mesh = collar
		cm.material_override = steel
		cm.rotation.x = - PI * 0.5
		cm.position = Vector3(0.13 * side, 0.0, -1.69)
		barrel.add_child(cm)

	var muzzle: = Marker3D.new()
	muzzle.name = "Muzzle"
	muzzle.position = Vector3(0.0, 0.0, -1.84)
	barrel.add_child(muzzle)
	_mg_muzzle = muzzle




	for side in [-1.0, 1.0]:
		_mg_rod(yaw, steel, Vector3(0.16 * side, 0.68, 0.26), 
			Vector3(0.27 * side, 0.63, 0.45), 0.018)
		_mg_round(yaw, rubber, 0.032, 0.15, 
			Vector3(0.3 * side, 0.61, 0.5), Vector3(0.25, 0.0, 0.0))
	var wheel: = MeshInstance3D.new()
	var torus: = TorusMesh.new()
	torus.inner_radius = 0.095
	torus.outer_radius = 0.125
	torus.rings = 12
	torus.ring_segments = 6
	wheel.mesh = torus
	wheel.material_override = steel
	wheel.position = Vector3(0.31, 0.39, 0.17)
	wheel.rotation.z = PI * 0.5
	yaw.add_child(wheel)

	_build_technical_ejector(yaw, brass)
	_build_technical_stowage(steel, worn, rubber)
	_build_technical_gunner(yaw)








func _build_ammo_truck(model: Node3D) -> void :
	ammo = AmmoTruck.new()
	ammo.name = "Ammo"
	add_child(ammo)
	ammo.setup(self, game, model)




func _build_radar_truck(model: Node3D) -> void :
	radar = RadarTruck.new()
	radar.name = "Radar"
	add_child(radar)
	radar.setup(self, game, model)


func _mg_cylinder(under: Node3D, mat: Material, radius: float, height: float, 
		at: Vector3) -> void :
	var mesh: = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	under.add_child(mi)


func _mg_round(under: Node3D, mat: Material, radius: float, height: float, 
		at: Vector3, rotation: Vector3 = Vector3.ZERO) -> void :
	var mesh: = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 8
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.rotation = rotation
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(mi)


func _mg_rod(under: Node3D, mat: Material, from: Vector3, to: Vector3, 
		radius: float) -> void :
	var direction: = to - from
	if direction.length_squared() < 1e-06:
		return
	var mesh: = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = direction.length()
	mesh.radial_segments = 8
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = (from + to) * 0.5
	mi.quaternion = Quaternion(Vector3.UP, direction.normalized())
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(mi)




func _build_technical_stowage(steel: Material, worn: Material, 
		rubber: Material) -> void :
	var stores: = Node3D.new()
	stores.name = "BedStowage"
	add_child(stores)
	for side in [-1.0, 1.0]:
		var x: float = 0.76 * float(side)
		_mg_part(stores, worn, BoxMesh.new(), Vector3(0.42, 0.31, 0.48), 
			Vector3(x, 1.22, 1.22))
		_mg_part(stores, steel, BoxMesh.new(), Vector3(0.44, 0.035, 0.5), 
			Vector3(x, 1.39, 1.22))
		_mg_part(stores, steel, BoxMesh.new(), Vector3(0.055, 0.34, 0.5), 
			Vector3(x - 0.1 * float(side), 1.22, 1.22))


	_mg_part(stores, worn, BoxMesh.new(), Vector3(0.94, 0.18, 0.28), 
		Vector3(-0.2, 1.18, 1.73))
	_mg_part(stores, steel, BoxMesh.new(), Vector3(0.06, 0.2, 0.3), 
		Vector3(-0.2, 1.28, 1.73))
	_mg_round(stores, rubber, 0.14, 0.8, Vector3(0.54, 1.28, 1.73), 
		Vector3(0.0, 0.0, PI * 0.5))
	for x in [0.34, 0.74]:
		_mg_part(stores, worn, BoxMesh.new(), Vector3(0.035, 0.3, 0.32), 
			Vector3(x, 1.28, 1.73))






func _mrap_gun_parts(frame: Node3D) -> void :
	aerials = AerialSway.make(self, frame)
	if _mg_barrel == null:
		return
	var brass: = StandardMaterial3D.new()
	brass.albedo_color = Color(0.72, 0.49, 0.16)
	brass.roughness = 0.38
	brass.metallic = 0.72
	_build_technical_ejector(_mg_barrel, brass)
	_technical_eject.amount = 28
	var at: = _mg_barrel.get_node_or_null("Eject") as Node3D
	if at != null:
		_technical_eject.position = at.position


func _build_technical_ejector(yaw: Node3D, brass: Material) -> void :
	var casings: = GPUParticles3D.new()
	casings.name = "EjectedCasings"
	casings.position = Vector3(0.28, 0.72, -0.02)
	casings.amount = 56
	casings.lifetime = 1.15
	casings.randomness = 0.45
	casings.local_coords = false
	casings.emitting = false
	casings.visibility_aabb = AABB(Vector3(-4.0, -3.0, -4.0), Vector3(8.0, 7.0, 8.0))
	var process: = ParticleProcessMaterial.new()
	process.direction = Vector3(0.78, 0.62, 0.12)
	process.spread = 34.0
	process.initial_velocity_min = 2.8
	process.initial_velocity_max = 5.1
	process.gravity = Vector3(0.0, -9.8, 0.0)
	process.scale_min = 0.75
	process.scale_max = 1.2
	casings.process_material = process
	var casing_mesh: = CylinderMesh.new()
	casing_mesh.top_radius = 0.012
	casing_mesh.bottom_radius = 0.015
	casing_mesh.height = 0.055
	casing_mesh.radial_segments = 6
	casing_mesh.material = brass
	casings.draw_pass_1 = casing_mesh
	yaw.add_child(casings)
	_technical_eject = casings


func _build_technical_gunner(yaw: Node3D) -> void :
	if not (game is Game) or game._model == null or game._anims == null:
		return
	var gunner: = Soldier.new()
	gunner.name = "MountedGunner"
	yaw.add_child(gunner)



	gunner.look = Faction.look_for_name(Game.faction_of(team), String(name))
	gunner.setup(game.model_for(team, gunner.look), game.anims_for(team, gunner.look), 
		team, game, SoldierClass.make(SoldierClass.Kind.LMG))
	gunner.position = Vector3(0.0, 0.06, 0.72)
	gunner.scale = Vector3.ONE * 0.94
	gunner.carrier = self
	gunner.on_hull = true
	gunner.collision_layer = 0
	gunner.collision_mask = 0
	for shape in gunner.find_children("*", "CollisionShape3D", true, false):
		(shape as CollisionShape3D).disabled = true


	var rifle: = gunner.find_child("Rifle", true, false) as Node3D
	if rifle != null:
		rifle.visible = false
	_technical_gunner = gunner


func _mg_part(under: Node3D, mat: Material, mesh: BoxMesh, size: Vector3, 
		at: Vector3) -> void :
	mesh.size = size
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(mi)








func _make_mg_class() -> SoldierClass:
	var c: = mg_class(ROLE[kind] == Kind.TECHNICAL or is_apc())
	if is_apc():
		APC_GUNS.dress(c, kind)

	if is_mrap():
		c.damage = float(MRAP.GUN[kind].damage)
		c.fire_interval = _mg_iv
		c.mag_size = MRAP.GUN_BELT
		c.sight_range = MRAP.GUN_RANGE
		c.spread = MRAP.GUN_SPREAD
		c.air_damage = float(MRAP.GUN[kind].air)
	return c














const MG_TRACER_HEAVY: = Vector2(0.05, 2.6)
const MG_TRACER_LIGHT: = Vector2(0.04, 2.2)
const MG_TRACER_EVERY: = 3
static var old_mg_tracers: = UserArgs.args.has("--oldmgtracers")
static func mg_class(heavy: bool) -> SoldierClass:
	var c: = SoldierClass.make(SoldierClass.Kind.LMG)



	c.mags = MgNest.NEST_MAGS - 1
	c.damage = TECH_MG_DAMAGE if heavy else MG_DAMAGE
	c.fire_interval = TECH_MG_INTERVAL if heavy else MG_INTERVAL
	c.mag_size = TECH_MG_BELT if heavy else MG_BELT
	c.spread = 2.35 if heavy else 2.05
	c.sight_range = TECH_MG_RANGE if heavy else MG_RANGE



	c.suppress_radius = 7.2 if heavy else 4.4
	c.suppression_weight = 5.2 if heavy else 3.1


	c.mounted_suppress_radius = 0.0
	c.mounted_suppression_weight = 0.0


	c.foot_gunner = false
	c.tracer_color = Color(1.0, 0.48, 0.12) if heavy else Color(1.0, 0.62, 0.22)






	if old_mg_tracers:
		c.tracer_width = 0.12 if heavy else 0.075
		c.tracer_len = 5.4 if heavy else 3.6
		c.tracer_every = 1 if heavy else 2
	else:
		c.tracer_width = MG_TRACER_HEAVY.x if heavy else MG_TRACER_LIGHT.x
		c.tracer_len = MG_TRACER_HEAVY.y if heavy else MG_TRACER_LIGHT.y
		c.tracer_every = MG_TRACER_EVERY
	c.muzzle_energy = 8.0 if heavy else 4.2
	c.muzzle_scale = 2.65 if heavy else 1.7
	c.sound_stem = "shot_lmg"




	c.air_damage = TECH_AIR_HIT if heavy else c.air_damage
	c.shoots_aircraft = false
	return c














func _build_slots(box: Vector3) -> void :
	var half_l: = box.z * 0.5
	var half_w: = box.x * 0.5
	var flank: = half_w + STANDOFF
	var aft: = half_l + STANDOFF

	_slot_local.clear()








	var reach: = half_l - FLANK_INSET
	for side in [-1.0, 1.0]:
		var n: = Vector3(side, 0.0, 0.0)
		for i in FLANK_SLOTS:
			var along: = lerpf( - reach, reach, float(i) / float(FLANK_SLOTS - 1))
			var lean: = Vector3(0, 0, -1) if along < 0.0 else Vector3(0, 0, 1)
			_slot_local.append([Vector3(flank * side, 0.0, along), n, lean])


	for i in REAR_SLOTS:
		var across: = lerpf( - (half_w - 0.5), half_w - 0.5, 
			float(i) / float(REAR_SLOTS - 1))


		var lean_x: float = signf(across) if absf(across) > 0.2 else 1.0
		_slot_local.append([Vector3(across, 0.0, aft), Vector3(0, 0, 1), 
			Vector3(lean_x, 0, 0)])

	_slots.clear()
	_slot_prev.clear()
	for i in _slot_local.size():
		var cp: = CoverPoint.new()
		cp.kind = CoverPoint.Kind.HIGH
		cp.half_width = 1.4


		var k: int = i % FLANK_SLOTS if i < 2 * FLANK_SLOTS else i - 2 * FLANK_SLOTS
		var last: int = FLANK_SLOTS - 1 if i < 2 * FLANK_SLOTS else REAR_SLOTS - 1
		cp.hull_end = k == 0 or k == last
		_slots.append(cp)






















static var parked_cover_on: bool = not UserArgs.args.has("--oldparkcover")
const STILL_COVER: = 4.0
var _still_cover_t: = 0.0
var _parked_hung: = false


func _park_cover(on: bool) -> void :
	if cover == null or not is_instance_valid(cover) or net_puppet or _slots.is_empty():
		return
	if on and not _slots_attached:
		if TankPit.evict_on and game != null and game.has_method("pit_ride_y") and game.pit_ride_y(global_position) < -0.3:
			return
		cover.attach(self, _slots, team)
		_slots_attached = true
		_parked_hung = true
	elif not on and _slots_attached and _parked_hung:
		cover.detach(self)
		_slots_attached = false
		_parked_hung = false


func _publish_slots(delta: float = 0.0) -> void :
	var xf: = global_transform
	if _slot_prev.size() != _slots.size():
		_slot_prev.resize(_slots.size())
		delta = 0.0
		_slot_xf_ok = false






	if still_skip and _slot_xf_ok and delta > 0.0 and xf == _slot_xf:
		still_slot_skips += 1

		if parked_cover_on and not _slots_attached and is_logistics() and not dead:
			_still_cover_t += delta
			if _still_cover_t >= STILL_COVER:
				_park_cover(true)
		var k: = clampf(delta / SLOT_VEL_SMOOTH, 0.0, 1.0)
		for cp: CoverPoint in _slots:
			if cp.velocity != Vector3.ZERO:
				cp.velocity = cp.velocity.lerp(Vector3.ZERO, k)
		return










	if parked_cover_on and _parked_hung and _slots_attached and not dead:
		_park_cover(false)
	_still_cover_t = 0.0
	avoid_inv = xf.affine_inverse()
	avoid_at = xf.origin
	avoid_basis = xf.basis
	_slot_xf = xf
	_slot_xf_ok = true
	for i in _slots.size():
		var spec: Array = _slot_local[i]
		var cp: CoverPoint = _slots[i]
		cp.position = xf * (spec[0] as Vector3)
		cp.position.y = 0.0
		cp.normal = (xf.basis * (spec[1] as Vector3)).normalized()
		cp.lean_axis = (xf.basis * (spec[2] as Vector3)).normalized()
		if delta > 0.0:





			var raw: Vector3 = (cp.position - (_slot_prev[i] as Vector3)) / delta
			cp.velocity = cp.velocity.lerp(raw, 
				clampf(delta / SLOT_VEL_SMOOTH, 0.0, 1.0))
		else:
			cp.velocity = Vector3.ZERO
		_slot_prev[i] = cp.position


func slots() -> Array[CoverPoint]:
	return _slots























func _release_slots() -> void :

	_hang_slots(false)
	if not wreck_cover_shared:
		return
	for p: CoverPoint in _slots:
		p.owner_team = -1






func is_snagged() -> bool:
	return _snag_t > STALL_TIME * 2.5


func engaging() -> bool:
	if is_ifv() and _ifv_hull != null and is_instance_valid(_ifv_hull)\
	and not _ifv_hull.dead:
		return true
	if apc_gun != null and apc_gun.hull != null:
		return true
	if _mg_air != null and is_instance_valid(_mg_air) and not _mg_air.dead:
		return true
	var who: Soldier = _target if is_tank() else _mg_target
	return who != null and is_instance_valid(who) and not who.dead






func order_to(at: Vector3) -> void :


	if kind == Kind.TRUCK and not _back_issuing and game != null and game.get("supply") != null\
	and LORRY_BACK.asked_back(game.supply, self, at):
		return



	if Terraces.on and heli == null:
		at = Terraces.hull_ground(at)
	if heli == null:
		at = HullRound.off_base(self, at)
	if hull_direct != null:
		hull_direct.ordered(at)




	if hull_ammo != null and not player and hull_ammo.busy() and not hull_ammo.ordering:
		return


	_then = Vector3.INF

	_pit_next = null

	if not _rq_popping:
		route_queue.clear()
	if factory_departing():
		if not _attack_issuing:
			clear_attack()
		_factory_after = at
		return




	if heli != null:



		if not _attack_issuing:
			clear_attack()
		if not dead:
			heli.order_to(at)
		return





	if tactics != null and not _tactics_issuing and not _attack_issuing\
	and tactics.absorb(at):
		return


	if way_back != null and way_back.held and not _tactics_issuing:
		way_back.after = Vector3(at.x, 0.0, at.z)
		return
	if way_back != null and WAY_BACK.trace:
		WAY_BACK.ended_outside(self, "order_to")
	way_back = null
	if not _tactics_issuing:
		reverse_reach = REVERSE_MAX





	if not _attack_issuing:
		clear_attack()




	if dead or tracks_dead:
		return




	if pit != null and is_instance_valid(pit) and pit_state != PitState.LEAVING:
		if pit.covers(at):
			return
		leave_pit(at)
		return


	if game != null and game.has_method("pit_hole_free"):
		at = game.pit_hole_free(at)
	dest = Vector3(at.x, 0.0, at.z)
	_road_route = PackedVector3Array()
	_stall_n = 0
	_short_tries = 0
	_short_ms = 0
	if kind == Kind.TRUCK and railed:
		off_run = true
	_unrail()
	_owe_plan()

	if ammo != null:
		ammo.on_order(dest)

	if radar != null:
		radar.on_order(dest)


	if bridger != null:
		bridger.on_order(dest)

	if digger != null:
		digger.on_order(dest)







func order_via(stage: Vector3, to: Vector3) -> void :
	order_to(stage)
	if not dead and not tracks_dead:
		_then = Vector3(to.x, 0.0, to.z)
		_then_tries = 0






func order_along(points: PackedVector3Array) -> void :
	if points.is_empty():
		return
	var last: = points[points.size() - 1]
	order_to(last)
	if points.size() < 2 or not road_run_on or dest == Vector3.INF\
	or Vector2(dest.x - last.x, dest.z - last.z).length() > 0.5:
		return
	_road_route = PackedVector3Array()
	for p: Vector3 in points:
		_road_route.append(Vector3(p.x, 0.0, p.z))

	_owe_plan()



func on_road_run() -> bool:
	return not _road_route.is_empty()










func enter_pit(p: TankPit) -> void :
	if dead or tracks_dead or p == null or not is_instance_valid(p):
		return
	if not p.built or ( not p.vacant() and p.occupant != self):
		return
	if pit == p and pit_state in [PitState.ENTERING, PitState.IN]:
		return



	clear_attack()
	_pit_next = null
	if pit != null and is_instance_valid(pit) and pit != p:






		var on_deck: = pit_state == PitState.ENTERING and not TankPit.old_drive\
		and _pit_step in [PitStep.STAGE, PitStep.ALIGN, PitStep.WAIT]
		var below: = pit_state != PitState.NONE and not on_deck and not old_pit_swap
		if below:
			if pit_state != PitState.LEAVING:
				leave_pit(Vector3.INF)

			if pit != null and is_instance_valid(pit) and pit_state == PitState.LEAVING:
				_pit_after = Vector3.INF
				_pit_next = p
				return
		elif pit != null and is_instance_valid(pit):
			pit.unclaim(self)

			if not old_pit_swap:
				pit.shut_net(false)
	pit = p
	p.claim(self)
	pit_state = PitState.ENTERING
	_pit_after = Vector3.INF
	_stall_n = 0
	if TankPit.old_drive:
		var route: = p.approach()



		var to: = route[0] - global_position
		to.y = 0.0
		follow_path(route, absf(_bearing(to)) > deg_to_rad(100.0))
		return


	p.evict(self)


	p.shut_net(false)
	_pit_step_t = 0.0
	_pit_join = Vector3.INF
	_pit_joining = false
	_pit_stage_tries = 0

	if PitTow.is_rig(self):
		if pit_tow == null:
			pit_tow = PitTow.new(self)
		pit_tow.begin(p)
		return


	var l: = p.to_pit(global_position)
	var stage_z: = p.stage_z(kind)
	if absf(l.x) < 1.2 and l.z <= p.ramp_top_z() - HULL[kind].z * 0.5\
	and l.z >= stage_z - 6.0:
		_pit_step = PitStep.ALIGN
		dest = Vector3.INF
		_route.clear()
		_leg = 0
		_unrail()
		return
	_pit_step = PitStep.STAGE
	var st: = p.stage_point(kind)
	if map != null and map.covers(st) and map.is_vehicle_blocked(st):
		st = map.nearest_free_vehicle(st)
	dest = Vector3(st.x, 0.0, st.z)
	_unrail()
	_owe_plan()



func _seat_in_pit() -> void :
	pit_state = PitState.IN
	_pit_step = PitStep.NONE
	_speed = 0.0
	velocity = Vector3.ZERO
	stop()




	collision_mask = 0
	if TankPit.old_drive or pit == null or not is_instance_valid(pit):
		return

	pit.set_blocking(true)



	if pit_tow == null:
		pit.shut_net(true)

	_pose_v.x -= 0.1
	_pose_live = true



func leave_pit(then_at: Vector3) -> void :
	if pit == null or not is_instance_valid(pit):
		_clear_pit()
		return
	_pit_after = then_at


	if not TankPit.old_drive and pit_state == PitState.ENTERING\
	and _pit_step in [PitStep.STAGE, PitStep.ALIGN, PitStep.WAIT]:
		_clear_pit()
		return
	pit_state = PitState.LEAVING
	_pit_out_t = PIT_OUT_MAX

	pit.shut_net(false)
	_unrail()



	collision_mask = 0
	dest = Vector3.INF
	_route.clear()
	_leg = 0
	_reversing = false
	_speed = 0.0
	if TankPit.old_drive:
		return

	pit.set_blocking(false)
	_pit_out_t = PIT_OUT_MAX + PIT_PAUSE + PIT_TURN_MAX
	_pit_step = PitStep.PAUSE
	_pit_step_t = 0.0

	_exhaust_puff()





func _exhaust_puff() -> void :
	if game == null or not game.has_method("spawn_engine_smoke") or fog_hid():
		return
	var box: Vector3 = HULL[kind]
	for i in 2:
		game.spawn_engine_smoke(to_global(Vector3(
			(0.25 if i == 0 else -0.25) * box.x, box.y * 0.55, box.z * 0.42)))
	pit_puffs += 1



func _clear_pit() -> void :
	_tall_net_release()

	_pit_slots(true)
	if pit != null and is_instance_valid(pit):
		pit.unclaim(self)



		pit.pay_renav()
	pit = null
	pit_state = PitState.NONE
	_pit_step = PitStep.NONE
	_pit_out_t = 0.0
	ride_y = 0.0
	collision_mask = Soldier.LAYER_WORLD

	if pit_tow != null:
		reverse_reach = REVERSE_MAX
	var after: = _pit_after
	_pit_after = Vector3.INF



	var nxt: = _pit_next
	_pit_next = null
	if nxt != null and is_instance_valid(nxt) and not dead and not tracks_dead:
		if nxt.built and (nxt.vacant() or nxt.occupant == self) and nxt.fits(kind):
			enter_pit(nxt)
		else:
			order_to(nxt.global_position)
		return
	if after != Vector3.INF:
		order_to(after)





func hull_down() -> bool:
	return pit_state == PitState.IN and pit != null and is_instance_valid(pit)








func _drive_out(delta: float) -> void :
	_pit_out_t -= delta
	var out_v: = - pit.axis()
	var target: = pit.exit_point()
	var to: = target - global_position
	to.y = 0.0

	if _pit_out_t <= 0.0 or to.dot(out_v) <= 0.0:
		_speed = 0.0
		velocity = Vector3.ZERO
		_clear_pit()
		return



	var nose: = - global_transform.basis.z
	nose.y = 0.0
	var err: = _bearing(pit.axis())
	rotate_y(clampf( - err, - PIT_OUT_STEER, PIT_OUT_STEER) * TURN_RATE[kind] * delta)
	_speed = move_toward(_speed, - REVERSE_SPEED[kind] * PIT_OUT_SPEED, 
		ACCEL[kind] * delta)
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	velocity = fwd.normalized() * _speed
	_slide_lod()
	global_position.y = 0.0





func _drive_in(delta: float) -> void :
	_pit_step_t += delta
	var a: = pit.axis()
	var here: = global_position
	var l: = pit.to_pit(Vector3(here.x, 0.0, here.z))
	var seat: = pit.seat_z(kind)
	match _pit_step:
		PitStep.ALIGN:




			var join_lim: = pit.ramp_top_z() - HULL[kind].z * 0.5 - 0.8
			if _pit_join == Vector3.INF and absf(l.x) > PIT_ALIGN_LAT\
			and l.z < join_lim - 1.5 and _pit_step_t < PIT_ALIGN_MAX:
				_pit_join = pit.axis_point(minf(l.z + maxf(2.5, absf(l.x) * 1.4), 
					join_lim))
				_pit_joining = false
			if _pit_join != Vector3.INF:
				var tj: = _pit_join - here
				tj.y = 0.0
				var ej: = _bearing(tj)
				var fwd_j: = - global_transform.basis.z
				if tj.length() < 0.45 or tj.dot(fwd_j) < 0.0\
				or _pit_step_t > PIT_ALIGN_MAX:
					_pit_join = Vector3.INF
					_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)
				elif not _pit_joining:
					_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)
					if absf(ej) <= 0.05 or not can_face():
						_pit_joining = true
					else:
						var rj: float = PIVOT_RATE[kind] * clampf(absf(ej) / 0.35, 0.25, 1.0)
						rotate_y(signf(ej) * minf(rj * delta, absf(ej)))
				else:
					rotate_y(clampf(ej * 1.6, -0.6, 0.6) * TURN_RATE[kind] * delta)
					_speed = move_toward(_speed, PIT_IN_SPEED, 
						ACCEL[kind] * 0.5 * delta)
			else:


				var tgt: = pit.axis_point(maxf(l.z + 6.0, pit.ramp_top_z() + 1.0))
				var to: = tgt - here
				to.y = 0.0
				var err: = _bearing(to)
				_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)
				if absf(err) <= PIT_ALIGN_TOL or _pit_step_t > PIT_ALIGN_MAX + 4.0:
					_pit_step = PitStep.WAIT
					_pit_step_t = 0.0


					pit.evict(self)
				elif can_face():


					var rate: float = PIVOT_RATE[kind] * clampf(absf(err) / 0.35, 0.25, 1.0)
					rotate_y(signf(err) * minf(rate * delta, absf(err)))
				else:

					_speed = move_toward(_speed, PIT_IN_SPEED * 0.6, ACCEL[kind] * delta)
					rotate_y(clampf(err * 2.0, -1.0, 1.0) * TURN_RATE[kind] * delta)
		PitStep.WAIT:
			_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)
			if pit.men_in_hole(team) == 0 or _pit_step_t > PIT_WAIT_MAX\
			or not TankPit.evict_on:
				_pit_step = PitStep.CREEP
				_pit_step_t = 0.0

				collision_mask = 0


				_pit_slots(false)
		PitStep.CREEP:
			collision_mask = 0
			var left: = seat - l.z
			if left <= 0.03 or _pit_step_t > PIT_CREEP_MAX:
				if pit.contains(here):
					_seat_in_pit()
				else:
					leave_pit(Vector3.INF)
				return


			var tgt2: = pit.axis_point(minf(l.z + PIT_LOOK, seat + 0.5))
			var to2: = tgt2 - here
			to2.y = 0.0
			var err2: = _bearing(to2)
			rotate_y(clampf(err2 * 1.6, -0.6, 0.6) * TURN_RATE[kind] * delta)


			var want: = minf(PIT_IN_SPEED, sqrt(2.0 * PIT_IN_BRAKE * maxf(left, 0.0)))
			if want < 0.12 and left > 0.03:
				want = 0.12
			_speed = move_toward(_speed, want, 
				(ACCEL[kind] * 0.5 if want > _speed else BRAKE[kind] * 0.5) * delta)
		_:
			return
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	velocity = fwd.normalized() * _speed
	if absf(_speed) > 0.001:
		_slide_lod()
	global_position.y = 0.0




func _drive_leave(delta: float) -> void :
	_pit_step_t += delta
	_pit_out_t -= delta
	match _pit_step:
		PitStep.PAUSE:
			_speed = 0.0
			velocity = Vector3.ZERO
			if _pit_step_t >= PIT_PAUSE:
				_pit_step = PitStep.REVERSE
				_pit_step_t = 0.0
			return
		PitStep.REVERSE:
			var out_v: = - pit.axis()
			var to: = pit.exit_point(kind) - global_position
			to.y = 0.0
			if _pit_out_t <= 0.0 or to.dot(out_v) <= 0.0:
				_speed = 0.0
				velocity = Vector3.ZERO
				var after: = _pit_after
				if after != Vector3.INF and can_face() and _pit_out_t > 0.0:
					var d: = after - global_position
					d.y = 0.0
					if d.length() > 4.0 and absf(_bearing(d)) > PIT_TURN_TOL:
						_pit_step = PitStep.TURN
						_pit_step_t = 0.0
						return
				_clear_pit()
				return



			var l: = pit.to_pit(Vector3(global_position.x, 0.0, global_position.z))
			var err: = _bearing(pit.axis()) + clampf( - l.x * 0.25, -0.12, 0.12)
			rotate_y(clampf( - err, - PIT_OUT_STEER, PIT_OUT_STEER) * TURN_RATE[kind] * delta)
			_speed = move_toward(_speed, - REVERSE_SPEED[kind] * PIT_OUT_SPEED, 
				ACCEL[kind] * 0.6 * delta)
		PitStep.TURN:
			_speed = 0.0
			var d2: = _pit_after - global_position
			d2.y = 0.0
			var err2: = _bearing(d2)
			if absf(err2) <= PIT_TURN_TOL or _pit_step_t > PIT_TURN_MAX\
			or _pit_after == Vector3.INF:
				velocity = Vector3.ZERO
				_clear_pit()
				return
			var rate: float = PIVOT_RATE[kind] * clampf(absf(err2) / 0.35, 0.3, 1.0)
			rotate_y(signf(err2) * minf(rate * delta, absf(err2)))
			velocity = Vector3.ZERO
			return
		_:
			_pit_step = PitStep.PAUSE
			return
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	velocity = fwd.normalized() * _speed
	_slide_lod()
	global_position.y = 0.0














func _pit_ground(p: TankPit) -> Vector2:
	var here: = global_position
	var lp: = p.to_pit(Vector3(here.x, 0.0, here.z))
	var inv_b: = p.global_transform.basis.inverse()
	var f3: Vector3 = inv_b * ( - global_transform.basis.z)
	var fl: = Vector2(f3.x, f3.z).normalized()
	var sl: = Vector2( - fl.y, fl.x)
	var half: float = float(_rs.get(&"half", HULL[kind].x * 0.38))\
	if not _rs.is_empty() else HULL[kind].x * 0.38
	var st: = pit_stations(kind, _rs)



	if absf(fl.y) > 0.2:
		for kz: float in [p.ramp_top_z(), - p.bay_len * 0.5, p.bay_len * 0.5]:
			var uk: = (kz - lp.z) / fl.y
			if uk > st[0] + 0.01 and uk < st[st.size() - 1] - 0.01:
				st.append(uk)
		st.sort()

	var us: PackedFloat32Array = PackedFloat32Array()
	var hs: PackedFloat32Array = PackedFloat32Array()
	for u in st:
		var c: = Vector2(lp.x, lp.z) + fl * u
		var h: = 0.5 * (p.ground_local(c.x + sl.x * half, c.y + sl.y * half)
			+ p.ground_local(c.x - sl.x * half, c.y - sl.y * half))
		us.append(u)
		hs.append(h)

	var hu: PackedFloat32Array = PackedFloat32Array()
	var hh: PackedFloat32Array = PackedFloat32Array()
	for i in us.size():
		while hu.size() >= 2:
			var n: = hu.size()
			var cross: = (hu[n - 1] - hu[n - 2]) * (hs[i] - hh[n - 2])\
			- (hh[n - 1] - hh[n - 2]) * (us[i] - hu[n - 2])
			if cross >= 0.0:
				hu.remove_at(n - 1)
				hh.remove_at(n - 1)
			else:
				break
		hu.append(us[i])
		hh.append(hs[i])

	var k: = 0
	while k < hu.size() - 2 and hu[k + 1] < 0.0:
		k += 1
	var du: = hu[k + 1] - hu[k]
	var slope: = (hh[k + 1] - hh[k]) / du if du > 0.0001 else 0.0
	var at0: = hh[k] + slope * (0.0 - hu[k])



	var base: = p.ground_local(lp.x, lp.z)
	_pose_us = us
	_pose_hs = PackedFloat32Array()
	for h in hs:
		_pose_hs.append(h - base)
	return Vector2(atan(slope), at0 - base)




var _pose_us: = PackedFloat32Array()
var _pose_hs: = PackedFloat32Array()








static func pose_step(x: Vector2, v: Vector2, want: Vector2, 
		us: PackedFloat32Array, hs: PackedFloat32Array, dt: float) -> Array:
	var w: = TAU * PIT_POSE_HZ
	var acc: = w * w * (want - x) - 2.0 * PIT_POSE_ZETA * w * v
	v += acc * dt
	x += v * dt
	x.x = clampf(x.x, - PIT_POSE_MAX, PIT_POSE_MAX)
	var pen: = 0.0
	var t: = tan(x.x)
	for i in mini(us.size(), hs.size()):
		pen = maxf(pen, hs[i] - (x.y + t * us[i]))
	if pen > 0.0:
		x.y += pen
		v.y = maxf(v.y, 0.0)
	return [x, v]






static func pit_stations(k: int, rs: Dictionary) -> Array[float]:
	var axles: Array = rs.get(&"axles", []) if not rs.is_empty() else []
	var st: Array[float] = []
	if axles.size() >= 2:
		for z in axles:
			st.append( - float(z))
	else:
		var hz: = HULL[k].z * 0.5 - 0.6
		for i in 5:
			st.append(lerpf( - hz, hz, float(i) / 4.0))
	st.sort()
	st.insert(0, st[0] - PIT_TRACK_END)
	st.append(st[st.size() - 1] + PIT_TRACK_END)
	return st







var _tall_net_on: = -1
var _net_held = null


func _tall_net_tick() -> void :
	if _tall_net_on < 0:
		_tall_net_on = 1 if TankPit.NET_BACK_KINDS.has(kind) else 0
	if _tall_net_on == 0:
		return
	var p = null
	if net_puppet:
		p = _pose_pit()
	elif pit != null and is_instance_valid(pit) and pit.built\
	and pit.carve.grow(3.0).has_point(Vector2(global_position.x, global_position.z)):
		p = pit
	if _net_held != null and _net_held != p:
		_tall_net_release()
	if p != null:
		(p as TankPit).roll_net(1.0)
		_net_held = p



func _tall_net_release() -> void :
	if _net_held != null and is_instance_valid(_net_held):
		(_net_held as TankPit).roll_net(0.0)
	_net_held = null




func _pose_pit() -> TankPit:
	if pit != null and is_instance_valid(pit):
		return pit
	if game == null or not net_puppet:
		return null
	var list = game.get("pits")
	if list == null:
		return null
	var p2: = Vector2(global_position.x, global_position.z)
	for t: TankPit in list:
		if is_instance_valid(t) and t.built and t.carve.grow(1.0).has_point(p2):
			return t
	return null






func _pit_pose(delta: float) -> void :

	if _pose_model == null or delta <= 0.0 or TankPit.old_drive or dead:
		return
	var p: = _pose_pit()
	var want: = Vector2.ZERO
	if p != null:


		if not _pose_live and (pit_state == PitState.IN
				or (net_puppet and global_position.distance_squared_to(_pose_at) < 0.0001)):

			_pose_seated = net_puppet and global_position.y < -0.5
			return

		if _pose_seated:
			_pose_seated = false
			_exhaust_puff()
		_pose_at = global_position
		want = _pit_ground(p)
		_pose_live = true
	elif Terraces.on and Terraces.on_ramp(global_position):

		want = _rock_ground()
		_pose_live = true
	elif not _pose_live:
		return



	var lean: = -1 if want.x < -0.06 else (1 if want.x > 0.06 else 0)
	if lean != _pose_lean:
		if _pose_lean != 0 and lean == 0 and game != null and game.has_method("spawn_dust") and not fog_hid():
			var box: Vector3 = HULL[kind]
			var back: = 1.0 if pit_state == PitState.LEAVING else -1.0
			var at: = to_global(Vector3(0.0, 0.1, box.z * 0.42 * back))
			if game.has_method("ground_dust_tint"):
				game.spawn_dust(at, global_transform.basis.z * back, 7, 1.5, 1.6, 
					game.call("ground_dust_tint"))
			else:
				game.spawn_dust(at, global_transform.basis.z * back, 7, 1.5)
			pit_thumps += 1
		_pose_lean = lean
	_pose_want = want
	if p == null:
		_pose_us = PackedFloat32Array()
		_pose_hs = PackedFloat32Array()
	var stepped: = pose_step(_pose_x, _pose_v, want, _pose_us, _pose_hs, delta)
	_pose_x = stepped[0]
	_pose_v = stepped[1]
	pit_pose_peak = maxf(pit_pose_peak, absf(_pose_x.x))

	if p == null and _pose_x.length() < 0.002 and _pose_v.length() < 0.004:
		_pose_x = Vector2.ZERO
		_pose_v = Vector2.ZERO
		_pose_live = false
	elif p != null and (pit_state == PitState.IN or net_puppet)\
	and _pose_x.length() < 0.002 and _pose_v.length() < 0.004\
	and want.length() < 0.002:
		_pose_x = Vector2.ZERO
		_pose_v = Vector2.ZERO
		_pose_live = false


	_pose_xf = Transform3D(Basis(Vector3.RIGHT, _pose_x.x), Vector3(0.0, _pose_x.y, 0.0))
	_write_model()





func _rock_ground() -> Vector2:
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 1e-06:
		return Vector2.ZERO
	fwd = fwd.normalized()
	var half: float = HULL[kind].z * 0.42
	var c: = Vector3(global_position.x, 0.0, global_position.z)
	var hf: = Terraces.y_at(c + fwd * half)
	var hb: = Terraces.y_at(c - fwd * half)
	return Vector2(atan2(hf - hb, half * 2.0), (hf + hb) * 0.5 - Terraces.y_at(c))




func _write_model(lift: = Transform3D.IDENTITY) -> void :
	if _lift_live and _lift_model != null and _lift_model == _pose_model:

		return
	if _pose_model != null and is_instance_valid(_pose_model):
		_pose_model.transform = _pose_xf * lift * _pose_rest










func follow_path(points: PackedVector3Array, turn_first: = false) -> void :
	if factory_departing():
		if not points.is_empty():
			_factory_after = points[points.size() - 1]
		return
	if dead or tracks_dead or points.is_empty():
		return
	if way_back != null and WAY_BACK.trace:
		WAY_BACK.ended_outside(self, "follow_path")
	way_back = null
	off_run = false
	_route = PackedVector3Array()
	_road_route = PackedVector3Array()
	for p: Vector3 in points:
		_route.append(Vector3(p.x, 0.0, p.z))
	dest = _route[_route.size() - 1]
	_leg = 0
	_reversing = false



















	_trim_passed()
	_stall_n = 0
	_stall_t = 0.0
	_snag_t = 0.0
	_shuffle_t = 0.0
	_yield_t = 0.0
	if not railed:
		_mask_was = collision_mask
		railed = true



	collision_mask = 0
	if turn_first:
		_begin_uturn()



func _begin_uturn() -> void :
	var to: = _current_leg() - global_position
	to.y = 0.0
	if to.length_squared() < 0.01 and _route.size() > 1:
		to = _route[1] - global_position
		to.y = 0.0
	var ang: = _bearing(to)
	_uturn_dir = 1.0 if ang >= 0.0 else -1.0
	_uturn_t = UTURN_MAX
	_speed = 0.0



func _unrail() -> void :
	if not railed:
		return
	railed = false
	_uturn_t = 0.0
	collision_mask = _mask_was












func _trim_passed() -> void :
	if _route.size() < 2:
		_leg = 0
		return
	var here: = global_position
	here.y = 0.0
	var best: = INF
	var best_i: = 1
	for i in range(1, _route.size()):
		var d: = _point_seg(here, _route[i - 1], _route[i])
		if d < best:
			best = d
			best_i = i
	_leg = best_i



static func _point_seg(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var l2: = ab.length_squared()
	var ap: = Vector3(p.x - a.x, 0.0, p.z - a.z)
	if l2 < 1e-06:
		return ap.length()
	var t: = clampf(ap.dot(ab) / l2, 0.0, 1.0)
	return (ap - ab * t).length()




static var stop_trace: bool = UserArgs.args.has("--stoptrace")


func stop() -> void :
	if stop_trace and dest != Vector3.INF and heli == null:
		print("[stoptrace] %s stopped %.1f m short of (%.0f, %.0f), leg %d of %d" % [str(name), 
			Vector2(global_position.x - dest.x, global_position.z - dest.z).length(), dest.x, dest.z, _leg, _route.size()])
		print_stack()
	if factory_departing():

		_factory_after = Vector3.INF
		return
	if heli != null:
		heli.stop()
		return

	if way_back != null and WAY_BACK.trace:
		WAY_BACK.ended_outside(self, "stop")
	way_back = null
	dest = Vector3.INF
	_then = Vector3.INF
	_route.clear()
	_road_route = PackedVector3Array()
	_leg = 0
	_reversing = false
	_unrail()













func cancel_orders() -> void :
	if heli != null:
		heli.cancel_orders()
		clear_attack()
		return
	var abandon_pit_entry: bool = pit != null and is_instance_valid(pit)\
	and pit_state == PitState.ENTERING
	clear_attack()
	route_queue.clear()



	_pit_after = Vector3.INF
	_pit_next = null
	face_dir = Vector3.INF
	_shuffle_t = 0.0
	_uturn_t = 0.0
	_yield_t = 0.0




	if abandon_pit_entry:
		leave_pit(Vector3.INF)
	else:
		stop()


func has_orders() -> bool:
	if net_puppet:
		return net_orders
	if factory_departing():
		return true
	if heli != null:
		return heli.has_orders()
	return dest != Vector3.INF







func order_point() -> Vector3:
	if net_puppet:
		return net_to
	if heli != null:
		return heli.order_point()


	return _then if _then != Vector3.INF and dest != Vector3.INF else dest







func can_face() -> bool:
	return heli == null and kind in NEUTRAL_STEER





func model_rest() -> Array:
	var m: = get_node_or_null("Model") as Node3D
	if m == null or m.scene_file_path == "":
		return []
	return [m.scene_file_path, _lift_rest if _lift_model == m else m.transform]












var plan_owed: = false








func route_crosses(r: Rect2) -> bool:
	if dead or heli != null or map == null or not has_orders()\
	or _route.is_empty() or not is_inside_tree():
		return false
	var prev: = global_position
	for k in range(_leg, _route.size()):
		var p: Vector3 = _route[k]
		var seg: = Rect2(Vector2(minf(prev.x, p.x), minf(prev.z, p.z)), 
			Vector2(absf(p.x - prev.x), absf(p.z - prev.z))).grow(0.5)
		if seg.intersects(r):
			var n: = maxi(int(prev.distance_to(p) / 0.5), 1)
			for i in n + 1:
				var q: = prev.lerp(p, float(i) / float(n))
				if r.has_point(Vector2(q.x, q.z)) and map.is_vehicle_blocked(q):
					return true
		prev = p
	return false




func pay_plan() -> void :
	if not plan_owed:
		return
	if dead or not has_orders():
		plan_owed = false
		return





	if map != null and TacticalMap.use_vehicle_grid():
		if map.veh_budget <= 0:
			return
		map.veh_budget -= 1
	plan_owed = false
	_plan()










func _owe_plan() -> void :
	if not TacticalMap.use_vehicle_grid() or game == null\
	or not game.has_method("_idle_work"):
		_plan()
		return
	_route.clear()
	_leg = 0
	_reversing = false
	_bulldozing = false
	_replan_t = _hull_dt(REPLAN_INTERVAL)
	if not has_orders():
		plan_owed = false
		return
	plan_owed = true
	_owed_frame = Engine.get_physics_frames()




var _owed_frame: = -1
const PLAN_TICK_GRACE: = 6


func _plan() -> void :

	if way_back != null:
		plan_owed = false
		return
	if _plan_probe_on():
		_plan_probed()
		return
	_plan_body()






static var _plan_probe: = -1


static func _plan_probe_on() -> bool:
	if _plan_probe < 0:
		_plan_probe = 1 if UserArgs.args.has("--vehplanprobe") else 0
	return _plan_probe == 1


func _plan_probed() -> void :
	var m: = map
	var c0: = [0, 0, 0, 0, 0, 0, 0]
	if m != null:
		c0 = [m.veh_paths, m.veh_fallbacks, m.hull_routes, m.hull_route_us, m.hull_exact_n, 
			m.hull_exact_us, m.sync_spent_us]
	var from: = global_position
	var t0: = Time.get_ticks_usec()
	_plan_body()
	var us: = Time.get_ticks_usec() - t0
	if us < 10000 or m == null:
		return
	var hier: = m.hull_route_us - int(c0[3])
	var exact: = m.hull_exact_us - int(c0[5])
	var man: = m.sync_spent_us - int(c0[6])
	print(("[vehplan] %.1f ms %s team %d: (%.0f,%.0f) -> (%.0f,%.0f) %.0f m | paths+%d fallbacks+%d"
		+ " | hier %.1f ms (+%d) exact %.1f ms (+%d) man %.1f ms | rest %.1f ms | unreach=%s miss=%s"
		+ " partial=%s on_grid(dest)=%s road=%d route=%d bulldoze=%s reversing=%s man_ok=%s") % [
		float(us) * 0.001, str(KIND_NAME[kind]) if kind < KIND_NAME.size() else str(kind), team, 
		from.x, from.z, dest.x, dest.z, Vector2(dest.x - from.x, dest.z - from.z).length(), 
		m.veh_paths - int(c0[0]), m.veh_fallbacks - int(c0[1]), float(hier) * 0.001, 
		m.hull_routes - int(c0[2]), float(exact) * 0.001, m.hull_exact_n - int(c0[4]), 
		float(man) * 0.001, float(us - hier - exact - man) * 0.001, str(m._hull_unreachable), 
		String(m._hull_miss), str(m._hull_partial), str(_on_grid(dest)), _road_route.size(), 
		_route.size(), str(_bulldozing), str(_reversing), str(m.last_path_ok)])

	if game == null or game.arena == null:
		return
	var ar = game.arena
	var half: float = HULL[kind].x * 0.5
	var ram: = kind in RAMMERS
	var tq: = Time.get_ticks_usec()
	var cc: = _corridor_clear(from, dest)
	var t_cc: = Time.get_ticks_usec() - tq
	tq = Time.get_ticks_usec()
	var bf: bool = ar.blocked_by_fixed(from, dest, half, ram)
	var t_bf: = Time.get_ticks_usec() - tq
	tq = Time.get_ticks_usec()
	var bx: int = ar.boxes_crossed(from, dest, half, RAM_BULLDOZE_BOXES + 1)
	var t_bx: = Time.get_ticks_usec() - tq
	tq = Time.get_ticks_usec()
	var lb: bool = ar.line_crosses_building(from, dest, half)
	var t_lb: = Time.get_ticks_usec() - tq
	var live: = 0
	var fixed: = 0
	for b: Dictionary in ar.boxes:
		if not b.dead:
			live += 1
			if b.get("fixed", false):
				fixed += 1
	print("[vehplan]   corridor %.1f ms (%s) | blocked_by_fixed %.1f ms (%s, ram %s) | boxes_crossed %.1f ms (%d) | line_crosses_building %.1f ms (%s) | boxes %d (%d live, %d fixed), buildings %d" % [
		float(t_cc) * 0.001, str(cc), float(t_bf) * 0.001, str(bf), str(ram), float(t_bx) * 0.001, bx, 
		float(t_lb) * 0.001, str(lb), ar.boxes.size(), live, fixed, ar.buildings.size()])







const ROAD_ASK_MIN: = 45.0
const ROAD_QUICKER: = 0.9
static var road_ways: = 0



func _road_way(range_m: float) -> PackedVector3Array:
	var none: = PackedVector3Array()

	if not HullMotion.road_on or not _new_drive() or map == null or range_m < ROAD_ASK_MIN or game == null\
	or game.arena == null or game.arena.field == null or road_pace(kind) <= 1.0 or hull_walk != null:
		return none
	var f: RoadField = game.arena.field
	var near: = false
	for t in [0.0, 0.25, 0.5, 0.75, 1.0]:
		if f.distance_at(global_position.lerp(dest, t)) < RoadField.RANGE - 1.0:
			near = true
			break
	if not near:
		return none


	var rnw: = _road_net_way(range_m, PackedVector3Array([dest]))
	if not rnw.is_empty():
		return rnw
	var r: PackedVector3Array = map.find_vehicle_path(global_position, dest)
	if r.size() < 2:
		return none
	var line: = PackedVector3Array([global_position, dest])
	var t_line: = _way_time(line, f)
	var way: = PackedVector3Array([global_position])
	way.append_array(r)
	if _way_time(way, f) < t_line * ROAD_QUICKER:
		return r
	return none






static var road_net_ways: = 0
static var road_net_detours: = 0

const ROAD_NET_DETOURS: = 3
const ROAD_NET_MISS: = 3.0


func _road_net_way(range_m: float, against: PackedVector3Array) -> PackedVector3Array:
	var none: = PackedVector3Array()

	if not HullMotion.road_on or not _new_drive() or range_m < ROAD_ASK_MIN or game == null or game.arena == null\
	or game.arena.field == null or road_pace(kind) <= 1.0 or hull_walk != null:
		return none
	var net: = RoadNet.of(game.arena)
	if net == null:
		return none
	var rn: = net.way(global_position, dest)
	if rn.size() < 2:
		return none


	var route: = PackedVector3Array()
	var pts: = rn.duplicate()
	pts.append(dest)
	var prev: = global_position
	var detours: = 0
	for i in pts.size():
		var p: Vector3 = pts[i]

		if i < pts.size() - 1 and map != null and _on_grid(p) and map.is_vehicle_blocked(p):
			continue
		if _corridor_clear(prev, p):
			route.append(p)
		else:
			if map == null or detours >= ROAD_NET_DETOURS:
				return none
			var det: PackedVector3Array = map.find_vehicle_path(prev, p)
			if det.is_empty() or Vector2(det[det.size() - 1].x - p.x, det[det.size() - 1].z - p.z).length() > ROAD_NET_MISS:
				return none
			route.append_array(det)
			detours += 1
		prev = p
	var f: RoadField = game.arena.field
	var mine: = PackedVector3Array([global_position])
	mine.append_array(route)
	var theirs: = PackedVector3Array([global_position])
	theirs.append_array(against)
	if _way_time(mine, f) >= _way_time(theirs, f) * ROAD_QUICKER:
		return none
	road_net_ways += 1
	road_net_detours += detours
	return route



func _way_time(pts: PackedVector3Array, f: RoadField) -> float:
	var top: float = maxf(TOP_SPEED[kind], 0.1)
	var on_k: float = road_pace(kind)
	var t: = 0.0
	for i in range(1, pts.size()):
		var a: = pts[i - 1]
		var b: = pts[i]
		var l: = Vector2(b.x - a.x, b.z - a.z).length()
		var n: = maxi(1, int(l / 4.0))
		for k in n:
			var p: = a.lerp(b, (float(k) + 0.5) / float(n))
			var on: = f.distance_at(p) < ROAD_NEAR
			t += (l / float(n)) / (top * (on_k if on else 1.0))
	return t


func _plan_body() -> void :
	plan_owed = false
	_route.clear()
	_leg = 0
	_reversing = false
	_bulldozing = false
	_replan_t = _hull_dt(REPLAN_INTERVAL)
	if not has_orders():
		return
	var to: = dest - global_position
	to.y = 0.0
	var range_m: = to.length()
	if range_m < ARRIVE:
		stop()
		return


	if not _road_route.is_empty() and _road_plan():
		return





	if absf(_bearing(to)) > REVERSE_ARC and range_m < reverse_reach\
	and _corridor_clear(global_position, dest) and not _attack_closes_on(dest):
		_reversing = true
		_route.append(dest)
		return






	if (_corridor_clear(global_position, dest) and not HullMotion.jammed_line(self, global_position, PackedVector3Array([dest])))\
	or not _on_grid(dest):

		if _on_grid(dest):
			var rw: = _road_way(range_m)
			if not rw.is_empty():
				_route = rw
				road_ways += 1
				return
		_route.append(dest)
		return



	if DiggerTrees.drives_over(self) and pit == null and DiggerTrees.line_ok(self, global_position, dest):
		if absf(_bearing(to)) > REVERSE_ARC and range_m < reverse_reach:
			_reversing = true
		_route.append(dest)
		_bulldozing = true
		DiggerTrees.dozes += 1
		return

	if map != null:

		_route = HullMotion.route_for(self, dest)
	if _route.is_empty():
		_route.append(dest)
		return


	var rnw: = _road_net_way(range_m, _route)

	if not rnw.is_empty() and not HullMotion.kept_off(self, global_position, rnw):
		_route = rnw
		road_ways += 1
		return




	var assault_ram: = kind in RAMMERS
	var bulldoze_max: float = RAM_BULLDOZE_MAX if assault_ram else BULLDOZE_MAX
	var bulldoze_ratio: float = RAM_BULLDOZE_RATIO if assault_ram else BULLDOZE_RATIO
	if kind in CRUSHERS and pit == null and range_m < bulldoze_max:
		var along: = 0.0
		var prev: = global_position
		for p: Vector3 in _route:
			along += Vector2(p.x - prev.x, p.z - prev.z).length()
			prev = p




		var wall: bool = game != null and game.arena != null\
		and game.arena.blocked_by_fixed(global_position, dest, 
			HULL[kind].x * 0.5, assault_ram)
		if along > range_m * bulldoze_ratio and not wall\
		and not _doze_vetoed(global_position, dest)\
		and not HullMotion.jammed_line(self, global_position, PackedVector3Array([dest])):
			_route.clear()
			_route.append(dest)
			_bulldozing = true



	if not _bulldozing and not TacticalMap.use_vehicle_grid():
		_widen_route()


	if first_leg_astern_on and not _bulldozing and _route.size() >= 2 and not (kind in NEUTRAL_STEER):
		var f0: Vector3 = _route[0] - global_position
		f0.y = 0.0
		if f0.length() < reverse_reach and absf(_bearing(f0)) > REVERSE_ARC and _shut_ahead()\
		and not _corridor_clear(global_position, _route[1]):
			_reversing = true
			first_legs_astern += 1







func _road_plan() -> bool:
	if _road_route.size() < 2:
		return false
	_route = _road_route.duplicate()
	_trim_passed()
	_leg = clampi(_leg, 0, _route.size() - 1)
	var first: Vector3 = _route[_leg]
	if map == null or not _on_grid(first) or _corridor_clear(global_position, first):
		return true
	var k: = _leg
	var along: = 0.0
	var prev: = global_position
	prev.y = 0.0
	while k < _route.size() - 1 and along < ROAD_DETOUR:
		along += prev.distance_to(_route[k])
		prev = _route[k]
		k += 1
	var det: = map.find_vehicle_path(global_position, _route[k])
	if det.is_empty():
		return true
	var rest: = _route.slice(k + 1)
	_route = det
	_route.append_array(rest)
	_leg = 0
	return true














func _doze_vetoed(a: Vector3, b: Vector3) -> bool:
	var half: = HULL[kind].x * 0.5



	if face_guard_on and Terraces.on and Terraces.crosses_face(a, b):
		return true


	if game != null and game.has_method("pit_crossed") and game.pit_crossed(a, b, half):
		return true
	if _house_doze():
		return false
	if game != null and game.arena != null:
		if game.arena.line_crosses_building(a, b, half):
			return true
		if game.arena.boxes_crossed(a, b, half, RAM_BULLDOZE_BOXES + 1)\
		> RAM_BULLDOZE_BOXES:
			return true
	if game == null:
		return false
	var ab: = Vector2(b.x - a.x, b.z - a.z)
	var l2: = ab.length_squared()
	for v in game.vehicles:
		if v == self or not is_instance_valid(v) or not v.dead:
			continue
		var p: = Vector2(v.global_position.x - a.x, v.global_position.z - a.z)
		var t: = clampf(p.dot(ab) / l2, 0.0, 1.0) if l2 > 1e-06 else 0.0
		var r: float = HULL[v.kind].z * 0.5 + half
		if (p - ab * t).length_squared() < r * r:
			return true
	return false



const RAM_BULLDOZE_BOXES: = 2
static var _house_doze_flag: = -1


static func _house_doze() -> bool:
	if _house_doze_flag < 0:
		_house_doze_flag = 1 if UserArgs.args.has("--housedoze") else 0
	return _house_doze_flag == 1
















func _widen_route() -> void :
	if map == null or _route.size() < 2 or _no_widen():
		return


	var want: float = HULL[kind].x * 0.5 - TacticalMap.SOLDIER_RADIUS + WIDEN_MARGIN
	for k in range(0, _route.size() - 1):
		var p: Vector3 = _route[k]
		if not _on_grid(p):
			continue
		var room: float = map.room_at(p)
		if room >= want or room <= 0.0:
			continue
		var best: = p
		var best_room: = room
		var step: = WIDEN_STEP
		while step <= WIDEN_REACH + 0.001 and best_room < want:
			for a in 8:
				var ang: = TAU * float(a) / 8.0
				var q: = p + Vector3(cos(ang), 0.0, sin(ang)) * step
				if not _on_grid(q):
					continue
				var r: float = map.room_at(q)
				if r > best_room:
					best_room = r
					best = q
			step += WIDEN_STEP
		if best == p:
			continue
		var prev: Vector3 = global_position if k == 0 else _route[k - 1]
		var next: Vector3 = _route[k + 1]
		if map.walk_clear(prev, best) and map.walk_clear(best, next):
			_route[k] = Vector3(best.x, 0.0, best.z)




const WIDEN_STEP: = 0.6
const WIDEN_REACH: = 2.4
const WIDEN_MARGIN: = 0.6


static var _no_widen_flag: = -1


static func _no_widen() -> bool:
	if _no_widen_flag < 0:
		_no_widen_flag = 1 if UserArgs.args.has("--nowiden") else 0
	return _no_widen_flag == 1










func _route_stale() -> bool:
	if _reversing or _route.is_empty() or map == null:
		return false
	var leg: = _current_leg()
	if not _on_grid(leg) or not _on_grid(global_position):
		_stale_n = 0
		return false
	var to: = leg - global_position
	to.y = 0.0
	var d: = minf(to.length(), STALE_LOOK)
	if d < CELL_TIE:
		_stale_n = 0
		return false














	if map.drive_reach(global_position, to, d) >= d - CELL_TIE:
		_stale_n = 0
		return false


	if _bulldozing and DiggerTrees.drives_over(self)\
	and DiggerTrees.line_ok(self, global_position, global_position + to.normalized() * d):
		_stale_n = 0
		return false
	_stale_n += 1
	return _stale_n >= 2



func _bearing(to: Vector3) -> float:
	var f: = - global_transform.basis.z
	f.y = 0.0
	if to.length_squared() < 0.0001 or f.length_squared() < 0.0001:
		return 0.0
	f = f.normalized()
	var d: = to.normalized()
	return atan2(f.cross(d).y, f.dot(d))




func factory_departing() -> bool:
	return _factory_exit != Vector3.INF

















const FACTORY_GHOST_REACH: = 30.0


const FACTORY_LANE_PATIENCE: = 4.0
static var factory_ghost_off: = -1




var _factory_ghost: = Vector3.INF
var _factory_ghosted: = 0.0
var _factory_wait: = 0.0
var _factory_join: = -2


var _factory_after_own: = Vector3.INF


static func factory_ghost() -> bool:
	if factory_ghost_off < 0:
		factory_ghost_off = 1 if UserArgs.args.has("--noexitghost") else 0
	return factory_ghost_off == 0


func begin_factory_departure(factory: Facility, exit_at: Vector3) -> void :
	_factory_exit = exit_at
	_factory_gate = weakref(factory)
	_factory_floor_z = factory.global_position.z + Facility.FAC_D * 0.5
	_factory_collision_mask = collision_mask

	_factory_base_y = factory.global_position.y


	collision_mask = 0
	global_position.y = _factory_base_y + 0.34
	ride_y = _factory_base_y + 0.34
	rotation.y = PI
	_speed = 0.0
	velocity = Vector3.ZERO

	var serial: int = game.vehicles.size() if game != null else 0
	_factory_after = exit_at + Vector3(6.0 if serial % 2 == 0 else -6.0, 0, 7.0)
	_factory_after_own = _factory_after
	_factory_ghost = Vector3.INF
	_factory_ghosted = 0.0
	_factory_wait = 0.0
	_factory_join = -2


func _step_factory_departure(delta: float) -> void :
	if _factory_ghost != Vector3.INF:
		_step_factory_ghost(delta)
		return
	var gate: = _factory_gate.get_ref() as Facility if _factory_gate != null else null
	var can_move: = not tracks_dead
	if gate != null and is_instance_valid(gate._door):
		can_move = can_move and gate._door_t >= 0.97


	if can_move and game != null:
		var ahead: = _factory_lane_blocker()
		if ahead != null:
			if not factory_ghost():
				can_move = false
			elif not ahead.dead:
				_factory_wait += delta
				can_move = _factory_wait >= FACTORY_LANE_PATIENCE
	if can_move and map != null and not factory_ghost():
		var nose: = global_position + Vector3(0, 0, HULL[kind].z * 0.5 + 0.5)


		if nose.z > _factory_floor_z + 1.4:
			can_move = map.covers(nose) and not map.is_solid_world(nose)
	if not can_move:
		_speed = 0.0
		velocity = Vector3.ZERO
		return
	_speed = move_toward(_speed, minf(TOP_SPEED[kind], 2.8), ACCEL[kind] * delta)
	var remaining: = _factory_exit.z - global_position.z
	var travel: = minf(remaining, _speed * delta)
	var before: = global_position
	global_position.z += travel
	global_position.x = _factory_exit.x
	ride_y = _factory_base_y + lerpf(0.34, 0.0, clampf((global_position.z - _factory_floor_z) / 4.3, 0.0, 1.0))
	global_position.y = ride_y
	velocity = Vector3(0, 0, travel / maxf(delta, 0.0001))
	if global_position.z > _factory_floor_z:
		_lay_tracks(before)
	if remaining <= travel + 0.001:
		if not factory_ghost() or _factory_clear_here():
			_end_factory_departure(true)
			return
		_factory_ghost = _factory_clear_spot()
		if _factory_ghost == Vector3.INF:
			_end_factory_departure(true)






func _step_factory_ghost(delta: float) -> void :


	if tracks_dead:
		_end_factory_departure(false)
		return
	var to: = _factory_ghost - global_position
	to.y = 0.0
	var dist: = to.length()
	if dist > 0.05:
		var turn: float = TURN_RATE[kind] * delta
		rotate_y(clampf(_bearing(to), - turn, turn))
	_speed = move_toward(_speed, minf(TOP_SPEED[kind], 2.8), ACCEL[kind] * delta)
	var travel: = minf(dist, _speed * delta)
	var dir: = to / dist if dist > 0.0001 else Vector3.ZERO
	var before: = global_position
	global_position += dir * travel
	global_position.y = _factory_base_y
	ride_y = _factory_base_y
	velocity = dir * (travel / maxf(delta, 0.0001))
	_factory_ghosted += travel
	_lay_tracks(before)
	if _factory_clear_here():
		_end_factory_departure(true)
	elif dist <= travel + 0.001:
		if _factory_ghosted >= FACTORY_GHOST_REACH or _factory_hulls_clear():
			_end_factory_departure(true)
			return
		_factory_ghost = _factory_clear_spot()
		if _factory_ghost == Vector3.INF:
			_end_factory_departure(true)




func _factory_lane_blocker() -> Vehicle:
	for other: Vehicle in game.vehicles:
		if other == self or not is_instance_valid(other) or other.heli != null:
			continue
		var gap: = other.global_position - global_position
		if gap.z > 0.0 and gap.z < (HULL[kind].z + HULL[other.kind].z) * 0.5 + 1.0\
		and absf(gap.x) < (HULL[kind].x + HULL[other.kind].x) * 0.5 + 0.3:
			return other
	return null



func _factory_clear_here() -> bool:
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	return _factory_ground_clear(global_position, fwd)\
	and _factory_joined(global_position) and _factory_hulls_clear()






func _factory_ground_clear(at: Vector3, fwd: Vector3) -> bool:
	if map == null:
		return true
	var half: = maxf(HULL[kind].z * 0.5 - TacticalMap.VEHICLE_RADIUS, 0.0)
	var n: = int(ceil(half * 2.0 / 1.5)) + 1
	for i in n:
		var p: = at + fwd * ( - half + half * 2.0 * float(i) / float(maxi(n - 1, 1)))
		if not map.covers(p) or map.is_vehicle_blocked(p):
			return false
	return true





func _factory_joined(p: Vector3) -> bool:
	if map == null:
		return true
	if _factory_join == -2:
		_factory_join = -1
		var net = game.get("supply") if game != null else null
		if net != null and team >= 0 and team < net.gates.size()\
		and net.gates[team] != Vector3.INF:
			_factory_join = _hull_component_at(net.gates[team])
	return _factory_join < 0 or _hull_component_at(p) == _factory_join





func _hull_component_at(p: Vector3) -> int:
	if map == null or map._hull_rep.is_empty() or map.VN <= 0:
		return -1
	var e: = map._hull_entry(p)
	return map._hull_comp_of(e) if e >= 0 else -1





func _factory_hulls_clear() -> bool:
	if game == null:
		return true
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var at: = Vector3(global_position.x, 0.0, global_position.z)
	var arm: = fwd * maxf(HULL[kind].z - HULL[kind].x, 0.0) * 0.5
	for other: Vehicle in game.vehicles:
		if other == self or not is_instance_valid(other) or other.heli != null:
			continue
		var ofwd: = - other.global_transform.basis.z
		ofwd.y = 0.0
		ofwd = ofwd.normalized()
		var oat: = Vector3(other.global_position.x, 0.0, other.global_position.z)
		var oarm: = ofwd * maxf(HULL[other.kind].z - HULL[other.kind].x, 0.0) * 0.5
		var near: = Geometry3D.get_closest_points_between_segments(at - arm, at + arm, 
			oat - oarm, oat + oarm)
		if near[0].distance_to(near[1]) < (HULL[kind].x + HULL[other.kind].x) * 0.5 + 0.3:
			return false
	return true






func _factory_clear_spot() -> Vector3:
	if map == null:
		return Vector3.INF
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var at: = Vector3(global_position.x, 0.0, global_position.z)
	var fits: = Vector3.INF
	var d: = 0.5
	while d <= FACTORY_GHOST_REACH:
		var p: = at + fwd * d
		if _factory_ground_clear(p, fwd):
			if _factory_joined(p):
				return p
			if fits == Vector3.INF:
				fits = p
		d += 0.5
	if fits != Vector3.INF:
		return fits
	var q: = map.nearest_free_vehicle(at)
	return q if q.distance_to(at) <= FACTORY_GHOST_REACH else Vector3.INF


func _end_factory_departure(resume_order: bool) -> void :



	var after: = _factory_after
	if after != Vector3.INF and after == _factory_after_own and _factory_ghosted > 0.0:
		after += Vector3(global_position.x - _factory_exit.x, 0.0, 
			global_position.z - _factory_exit.z)
		if map != null:
			after = map.nearest_free_vehicle(after)
	_factory_exit = Vector3.INF
	_factory_gate = null
	_factory_ghost = Vector3.INF
	_factory_after = Vector3.INF
	_factory_after_own = Vector3.INF
	collision_mask = _factory_collision_mask
	_speed = 0.0
	velocity = Vector3.ZERO
	ride_y = 0.0
	global_position.y = 0.0
	if resume_order and after != Vector3.INF and not dead and not tracks_dead:
		order_to(after)


func _physics_process(delta: float) -> void :
	if game == null:
		return




	if lod_stride > 1 and not QuietUnits.hull_parked(self):
		lod_stride = 1
	if lod_stride > 1 or _lod_acc > 0.0:
		_lod_acc += delta
		_lod_n += 1
		if lod_stride > 1 and heli == null and not dead\
		and (Engine.get_physics_frames() + get_instance_id()) % lod_stride != 0:
			return
		delta = _lod_acc
		_lod_acc = 0.0
		_lod_k = maxi(_lod_n, 1)
		_lod_n = 0
	else:
		_lod_k = 1





	var vt: int = game._prof_begin()


	if point_ride and LorryPoint.ready(self):
		LorryPoint.tick(self, delta)
	else:
		_tick_vehicle(delta)
	game._prof_end(&"vehicle", vt)








func _tick_puppet(delta: float) -> void :
	if heli != null:
		heli.net_tick(delta)
		if dead:
			_tick_fire(delta)
			_tick_turret(delta)
			_tick_cookoff(delta)
		return
	if dead:
		if ammo != null:
			ammo.net_tick(delta)
		_tick_fire(delta)
		_tick_turret(delta)
		_tick_cookoff(delta)
		return
	var before: = _net_prev if _net_prev != Vector3.INF else global_position
	_net_prev = global_position
	_lay_tracks(before)
	_lay_dust(before)
	if _gear != null:
		_tick_gear(delta)
	if _ride_body != null:
		_tick_ride(delta)

	if jeep != null:
		jeep.tick(delta)

	if ugv != null:
		ugv.tick(delta)

	if aerials != null:
		aerials.tick(delta)
	_tick_coat(delta)
	_tick_engine_smoke(delta)
	HullDamageFX.tick_hull(self, delta)


	if _shed_side >= 0 and _shed_chain != null and is_instance_valid(_shed_chain):
		if _shed_chain.extend(_track_point(_shed_side)) or tracks_dead:
			_finish_shed()


	if _recoil > 0.85 and _net_recoil_prev < 0.5:
		shake_coat(VehicleSkin.SHAKE_FIRE, _muzzle_point() if _turret != null else Vector3.INF, true)

		_fire_lift_kick()
	_net_recoil_prev = _recoil


	if _pose_model != null and (_pose_live or global_position.y < -0.02
			or (global_position.y > 0.02 and Terraces.on_ramp(global_position))):
		_pit_pose(delta)
	_tall_net_tick()
	_tick_fire_lift(delta)
	_recoil = maxf(0.0, _recoil - delta * 3.0)
	_mg_flash = maxf(0.0, _mg_flash - delta * 14.0)

	if _technical_eject != null and _technical_eject.emitting != (_mg_flash > 0.3):
		_technical_eject.emitting = _mg_flash > 0.3
	if _turret != null and not _turret_flying:
		_turret.rotation.y = _turret_yaw
		_kick_turret()
	if _mg != null:
		_mg.rotation.y = _mg_yaw
		if _mg_barrel != null:
			_mg_barrel.position.z = _mg_barrel_rest_z + _mg_flash * _mg_kick



			if ROLE[kind] == Kind.TECHNICAL or hatch != null or is_apc() or bmp_guns != null:
				_mg_barrel.rotation.x = _mg_pitch
		if bmp_guns != null:
			bmp_guns.net_tick(delta)
		_update_technical_gunner()

		if zu != null:
			zu.tick(delta)
		if hatch != null:
			hatch.net_tick(delta)
	if ammo != null:
		ammo.net_tick(delta)
	if radar != null:
		radar.net_tick(delta)
	if aad != null:
		aad.net_tick(delta)
	if bridger != null:
		bridger.net_tick(delta)







func puppet_die(net: Dictionary) -> void :
	if dead:
		return

	if net.has("dmg"):
		net_apply_damage(int(net["dmg"]))
	dead = true
	_speed = 0.0
	if _technical_gunner != null and is_instance_valid(_technical_gunner):
		_technical_gunner.visible = false
	if zu != null:
		zu.hull_dead()
	if hatch != null:
		hatch.hull_dead()
	if jeep != null:
		jeep.hull_dead()
	var n: = net.duplicate()
	n["puppet"] = true
	_burn(n)




func _slide_lod() -> void :
	if _lod_k <= 1:
		move_and_slide()
		return
	var k: = float(_lod_k)
	velocity *= k
	move_and_slide()
	velocity /= k


func _tick_vehicle(delta: float) -> void :
	if net_puppet:


		if kind == Kind.TRUCK and LorryBudget.level > 0:
			delta = LorryBudget.far_delta(self, delta)
			if delta <= 0.0:
				return
		_tick_puppet(delta)
		return









	if heli != null:
		var ht: int = game._prof_begin()
		heli.tick(delta)
		game._prof_end(&"veh_heli", ht)
		if dead:
			_tick_fire(delta)
			_tick_turret(delta)
			_tick_cookoff(delta)
		return
	if dead:
		if factory_departing():
			_end_factory_departure(false)
		if ammo != null:
			ammo.tick(delta)
		if radar != null:
			radar.tick(delta)
		_publish_slots(delta)












		_shove()
		_tick_fire(delta)



		_tick_turret(delta)
		_tick_cookoff(delta)
		return
	_tick_coat(delta)
	_tick_damage(delta)
	if factory_departing():
		_step_factory_departure(delta)
		_publish_slots(delta)
		_shove()
		if _gear != null:
			_tick_gear(delta)
		return
	_tick_pit()



	var t: int
	if tactics != null:
		t = game._prof_begin()
		tactics.tick(delta)
		game._prof_end(&"veh_tactics", t)





	if hull_direct != null:
		hull_direct.tick(delta)
	_tick_attack(delta)
	var drove_from: = global_position
	t = game._prof_begin()
	_drive(delta)

	if Terraces.on:
		_keep_off_faces(drove_from)
	game._prof_end(&"veh_drive", t)
	t = game._prof_begin()
	_publish_slots(delta)
	game._prof_end(&"veh_slots", t)
	t = game._prof_begin()
	_shove()
	game._prof_end(&"veh_shove", t)



	if _rock_y > 0.02:
		global_position.y = _rock_y
	if _gear != null:
		t = game._prof_begin()
		_tick_gear(delta)
		game._prof_end(&"veh_gear", t)

	if _ride_body != null:
		t = game._prof_begin()
		_tick_ride(delta)
		game._prof_end(&"veh_ride", t)

	if jeep != null:
		t = game._prof_begin()
		jeep.tick(delta)
		game._prof_end(&"veh_jeep", t)

	if ugv != null:
		t = game._prof_begin()
		ugv.tick(delta)
		game._prof_end(&"veh_ugv", t)

	if aerials != null:
		t = game._prof_begin()
		aerials.tick(delta)
		game._prof_end(&"veh_aerial", t)







	if hatch != null:
		t = game._prof_begin()
		hatch.tick(delta)
		game._prof_end(&"veh_hatch", t)
	t = game._prof_begin()



	if (crew != null and not crew.can_shoot()) or (SandboxTest.on and SandboxTest.ai_off(self)):


		if _technical_eject != null and _technical_eject.emitting:
			_technical_eject.emitting = false
	elif is_tank():
		_gun(delta)
	elif is_ifv():
		_ifv_tick(delta)

	elif (ROLE[kind] == Kind.TECHNICAL and not is_jeep()) or is_apc():
		_mg_tick(delta)


	if zu != null:
		zu.tick(delta)
	game._prof_end(&"veh_gun", t)

	if hull_ammo != null:
		t = game._prof_begin()
		hull_ammo.tick(delta)
		game._prof_end(&"veh_ammo", t)

	if _lift_live:
		t = game._prof_begin()
		_tick_fire_lift(delta)
		game._prof_end(&"veh_lift", t)


	if ammo != null:
		t = game._prof_begin()
		ammo.tick(delta)
		game._prof_end(&"veh_ammo", t)

	if radar != null:
		t = game._prof_begin()
		radar.tick(delta)
		game._prof_end(&"veh_radar", t)

	if bridger != null:
		t = game._prof_begin()
		bridger.tick(delta)
		game._prof_end(&"veh_bridge", t)

	if digger != null:
		t = game._prof_begin()
		digger.tick(delta)
		game._prof_end(&"veh_digger", t)

	if aad != null:
		t = game._prof_begin()
		aad.tick(delta)
		game._prof_end(&"veh_aad", t)


	if crates != null:
		crates.tick(delta)


	if utility != null:
		t = game._prof_begin()
		utility.tick(delta)
		game._prof_end(&"veh_utility", t)

	_ride_end(delta)




func _ride_end(delta: float) -> void :
	var t: int









	if pit != null and is_instance_valid(pit):
		ride_y = pit.ride_y(global_position)
	else:
		ride_y = game.bridge_ride_y(global_position)







		if ride_y == 0.0 and not TankPit.old:
			if _pit_ride_q < 0:
				_pit_ride_q = 1 if game.has_method("pit_ride_y") else 0
			if _pit_ride_q == 1:
				ride_y = game.pit_ride_y(global_position)



	_rock_y = Terraces.y_at(global_position) if Terraces.on and pit == null else 0.0
	_rock_ramp = Terraces.on and pit == null and Terraces.near_ramp(global_position, 5.0)


	if _rock_y > 0.0 or TankPit.old_ride:
		ride_y = maxf(ride_y, _rock_y)
	global_position.y = ride_y
	_bridge_mask()



	if _pose_model != null and (pit != null or _pose_live or (_rock_y > 0.0 and Terraces.on_ramp(global_position))):
		t = game._prof_begin()
		_pit_pose(delta)
		game._prof_end(&"veh_pitpose", t)
	_tall_net_tick()















func _bridge_mask() -> void :
	if pit != null or railed or (kind == Kind.TRUCK and lorry_ghost_on):
		return
	var want: = ride_y > 0.05 or _rock_ramp
	if want == _on_bridge:
		return
	_on_bridge = want
	collision_mask = 0 if want else Soldier.LAYER_WORLD







func _keep_off_faces(from: Vector3) -> void :
	if not face_guard_on or heli != null:
		return
	var to: = global_position
	var dx: = to.x - from.x
	var dz: = to.z - from.z
	if dx * dx + dz * dz < 1e-08:
		return
	var y0: = Terraces.y_at(from)
	if absf(Terraces.y_at(to) - y0) <= FACE_STEP:
		return
	var keep: = Vector3(from.x, to.y, from.z)
	var along_x: = Vector3(to.x, to.y, from.z)
	var along_z: = Vector3(from.x, to.y, to.z)
	var first: Vector3 = along_x if absf(dx) >= absf(dz) else along_z
	var second: Vector3 = along_z if absf(dx) >= absf(dz) else along_x
	if absf(Terraces.y_at(first) - y0) <= FACE_STEP:
		keep = first
	elif absf(Terraces.y_at(second) - y0) <= FACE_STEP:
		keep = second

	if HullMotion.slide_on and _new_drive():
		HullMotion.keep_off_face(self, Vector3(from.x, to.y, from.z), keep - from, get_physics_process_delta_time())
	else:
		global_position = keep
	face_stops += 1






func _tick_pit() -> void :
	if pit == null:
		return
	if not is_instance_valid(pit) or not pit.built:
		_clear_pit()
		return
	match pit_state:
		PitState.ENTERING:
			if not TankPit.old_drive:




				if _pit_step <= PitStep.ALIGN:
					_pit_evict_t -= get_physics_process_delta_time()
					if _pit_evict_t <= 0.0:
						_pit_evict_t = 1.0
						pit.evict(self)




				if _pit_step == PitStep.STAGE and not has_orders():

					if pit_tow != null:
						pit_tow.stage_next()
						return



					var st: = pit.stage_point(kind)
					if global_position.distance_to(st) > 8.0 and _pit_stage_tries < 2:
						_pit_stage_tries += 1
						dest = Vector3(st.x, 0.0, st.z)
						_owe_plan()
						return
					_pit_step = PitStep.ALIGN
					_pit_step_t = 0.0
				return



			if not has_orders():
				_seat_in_pit()
		PitState.IN:



			collision_mask = 0


func _drive(delta: float) -> void :
	_nd = _new_drive()
	_road_t -= delta
	if _road_t <= 0.0:
		_road_t = ROAD_EVERY

		if HullMotion.momentum_on and _nd:
			_road_k = HullMotion.road_k_step(self, _road_k, _road_factor(), ROAD_EVERY)
		else:
			_road_k = _road_factor()


	if tracks_dead:
		_speed = 0.0
		velocity = Vector3.ZERO
		return

	if crew != null and not crew.can_drive():
		_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)
		var fwd0: = - global_transform.basis.z
		fwd0.y = 0.0
		velocity = fwd0.normalized() * _speed
		if absf(_speed) > 0.01:
			_slide_lod()
			global_position.y = 0.0
		return





	if launcher != null and launcher.holds_vehicle():
		_speed = 0.0
		velocity = Vector3.ZERO
		return


	if bay != null and bay.holds_vehicle():
		_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)
		var fwd1: = - global_transform.basis.z
		fwd1.y = 0.0
		velocity = fwd1.normalized() * _speed
		if absf(_speed) > 0.01:
			_slide_lod()
			global_position.y = 0.0
		return




	if pit_state == PitState.LEAVING and pit != null and is_instance_valid(pit):
		if TankPit.old_drive:
			_drive_out(delta)
		elif pit_tow != null:
			pit_tow.tick_out(delta)
		else:
			_drive_leave(delta)
		return

	if pit_state == PitState.ENTERING and _pit_step >= PitStep.ALIGN\
	and pit != null and is_instance_valid(pit) and not TankPit.old_drive:
		if pit_tow != null:
			pit_tow.tick_in(delta)
		else:
			_drive_in(delta)
		return

	var want: = 0.0
	var steer: = 0.0
	_yield_t = maxf(0.0, _yield_t - delta)







	if _shuffle_t > 0.0:
		_shuffle_t -= delta



		var back_v: float = REVERSE_SPEED[kind]
		if hull_walk != null:
			back_v = absf(hull_walk.pace( - back_v))
		_speed = move_toward(_speed, - back_v, BRAKE[kind] * delta)


		if HullMotion.grip_on and _nd:
			var sy: = HullMotion.turn_free(self, HullMotion.yaw_step(self, _shuffle_dir * SHUFFLE_STEER, delta), delta)
			if sy != 0.0:
				rotate_y(sy)
		else:
			var back_turn: float = lerpf(PIVOT_RATE[kind], TURN_RATE[kind], 
				clampf(absf(_speed) / maxf(TOP_SPEED[kind], 0.01), 0.0, 1.0))
			if hull_walk != null:
				back_turn = hull_walk.turn_cap(back_turn)
			rotate_y(_shuffle_dir * SHUFFLE_STEER * - back_turn * delta)
		var fwd_s: = - global_transform.basis.z
		fwd_s.y = 0.0
		velocity = fwd_s.normalized() * _speed
		var before_s: = global_position
		_move_speed = absf(_speed)
		_slide_lod()
		global_position.y = 0.0
		if HullMotion.slide_on and _nd:
			HullMotion.after_move(self, before_s, delta)
		if _shuffle_t <= 0.0:
			_owe_plan()
		return





	if _uturn_t > 0.0:
		_uturn_t -= delta
		_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)

		rotate_y(_uturn_dir * (hull_walk.turn_cap(UTURN_RATE) if hull_walk != null else UTURN_RATE) * delta)
		var to_leg: = _current_leg() - global_position
		to_leg.y = 0.0
		if absf(_bearing(to_leg)) < UTURN_DONE:
			_uturn_t = 0.0
		velocity = Vector3.ZERO
		_slide_lod()
		global_position.y = 0.0
		return





















	var loaded: = _reload_t <= 0.0 and _recoil <= 0.0
	var laying_on: = (_target != null and is_instance_valid(_target)\
	and not _target.dead) or _auto_hull != null

	if laying_on and not player and is_tank() and loaded and way_back == null\
	and (tactics == null or not tactics.moving_on()):
		_hold_t += delta







		if _hold_t > HOLD_TO_FIRE:
			_hold_t = - HOLD_REST
	else:
		_hold_t = 0.0












	if face_dir != Vector3.INF and not has_orders():
		_speed = move_toward(_speed, 0.0, BRAKE[kind] * delta)
		var ferr: = _bearing(face_dir)
		if absf(ferr) > FACE_DONE and absf(_speed) < 0.35:
			rotate_y(signf(ferr) * minf((hull_walk.turn_cap(FACE_RATE) if hull_walk != null else FACE_RATE) * delta, 
				absf(ferr)))
		var ffwd: = - global_transform.basis.z
		ffwd.y = 0.0
		velocity = ffwd.normalized() * _speed
		_slide_lod()
		global_position.y = 0.0
		return



	if way_back != null:
		var wbs: Vector2 = way_back.drive(delta)
		steer = wbs.x
		want = wbs.y
	if way_back == null and has_orders() and _hold_t <= 0.0:

		if HullRound.on:
			HullRound.tick(self, delta)






		if plan_owed and Engine.get_physics_frames() - _owed_frame > PLAN_TICK_GRACE:





			var pf: int = game._prof_begin()
			_plan()
			game._prof_end(&"veh_plan", pf)
			if game.has_method("count_tick_fallback"):
				game.count_tick_fallback(&"vehplan")
		if not railed:
			_replan_t -= delta
			if _replan_t <= 0.0:
				_replan_t = _hull_dt(REPLAN_INTERVAL)
				var pt: int = game._prof_begin()
				if _route_stale():









					plan_owed = true
				game._prof_end(&"veh_plan", pt)

		var leg: = _current_leg()
		var to: = leg - global_position
		to.y = 0.0
		var gap: = to.length()

		if _arrived(gap):
			pass
		elif _reversing:




			var back: = _bearing( - to)
			steer = - clampf(back / STEER_FULL, -1.0, 1.0)
			want = - REVERSE_SPEED[kind]

			if absf(_bearing(to)) < deg_to_rad(70.0):
				_reversing = false


				if not (first_leg_astern_on and _route.size() >= 2):
					_owe_plan()
		else:
			var aim: = _pursuit_point()


			if carrier_drive != null:
				aim = carrier_drive.steer(aim, delta)

			if dodge_t > 0.0:
				aim = MISSILE_WARNING.dodge_aim(self, aim, delta)
			var pto: = aim - global_position
			pto.y = 0.0
			var ang: = _bearing(pto)
			steer = clampf(ang / STEER_FULL, -1.0, 1.0)





			if absf(ang) > PIVOT_ARC:
				want = TOP_SPEED[kind] * (0.0 if kind in NEUTRAL_STEER else 0.28)


				if not (kind in NEUTRAL_STEER) and HullMotion.grip_on and _nd:
					var kt: = HullMotion.k_turn(self, ang, delta)
					steer = kt.x
					want = kt.y
			else:
				_kturn = 0
				want = top_speed() * (1.0 - 0.45 * absf(ang) / PIVOT_ARC)
				want = minf(want, _approach_speed(gap))
				want = minf(want, _corner_speed(pto.length(), ang))


				if HullMotion.momentum_on and _nd:
					want = minf(want, HullMotion.corner_cap(self, delta))

				if carrier_drive != null:
					want *= carrier_drive.speed_k()

			if railed:








				steer = clampf(steer + _rail_correction(), -1.0, 1.0)



				if gap > _arrive_r():
					want = maxf(want, RAIL_MIN_SPEED)
			elif _bulldozing:







				pass
			else:



				var at: int = game._prof_begin()
				want = _avoid(want, minf(pto.length(), _to_end()))
				game._prof_end(&"veh_avoid", at)
				steer = clampf(steer + _avoid_steer, -1.0, 1.0)



				if not _road_route.is_empty():
					steer = clampf(steer + _rail_correction(), -1.0, 1.0)


				elif HullMotion.road_on and _nd and absf(ang) <= PIVOT_ARC:
					steer = clampf(steer + HullMotion.lane_keep(self, aim), -1.0, 1.0)


	if hull_walk != null:
		want = hull_walk.pace(want)







	last_want = want
	if HullMotion.momentum_on and _nd:
		_speed = HullMotion.speed_step(self, want * (0.0 if fuel_dry else mobility), delta)
	else:
		var rate: float = ACCEL[kind] if absf(want) > absf(_speed) else BRAKE[kind]
		_speed = move_toward(_speed, want * (0.0 if fuel_dry else mobility), rate * delta)






	if HullMotion.grip_on and _nd:
		var asked: = HullMotion.yaw_step(self, steer, delta)
		var yaw: = HullMotion.turn_free(self, asked, delta)


		_turn_block_t = _turn_block_t + delta if yaw == 0.0 and absf(asked) > 0.0001 else 0.0
		if yaw != 0.0:
			rotate_y(yaw)
	else:
		var moving: = clampf(absf(_speed) / maxf(TOP_SPEED[kind], 0.01), 0.0, 1.0)
		var turn: float = lerpf(PIVOT_RATE[kind], TURN_RATE[kind], moving)

		if hull_walk != null:
			turn = hull_walk.turn_cap(turn)


		if _speed < 0.0:
			turn = - turn
		if absf(steer) > 0.001:
			rotate_y(steer * turn * delta)

	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	velocity = fwd.normalized() * _speed
	var before: = global_position
	_move_speed = absf(_speed)
	var mt: int = game._prof_begin()
	_slide_lod()
	game._prof_end(&"veh_move", mt)
	global_position.y = 0.0
	if railed:
		_rail_hold(delta)


	elif HullMotion.slide_on and _nd:
		HullMotion.after_move(self, before, delta)
	odometer += before.distance_to(global_position)





	if before != global_position or not still_skip:
		mt = game._prof_begin()
		_lay_tracks(before)
		game._prof_end(&"veh_tracks", mt)
		mt = game._prof_begin()
		_lay_dust(before)
		game._prof_end(&"veh_dust", mt)
		mt = game._prof_begin()
		_crush(before)
		game._prof_end(&"veh_crush", mt)

		if way_back == null:
			WAY_BACK.crumb(self)
	else:
		still_drive_skips += 1
	mt = game._prof_begin()
	_check_stall(delta, before, want)
	game._prof_end(&"veh_stall", mt)






func _rail_correction() -> float:
	if _route.size() < 1:
		return 0.0
	var i: = mini(maxi(_leg, 1), _route.size() - 1)
	var a: Vector3 = _route[i - 1] if _route.size() > 1 else global_position
	var b: Vector3 = _route[i]
	var ab: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	if ab.length_squared() < 1e-06:
		return 0.0
	ab = ab.normalized()
	var ap: = Vector3(global_position.x - a.x, 0.0, global_position.z - a.z)


	var off: = ab.cross(ap).y
	return clampf( - off * RAIL_TRACK_GAIN, - RAIL_TRACK_MAX, RAIL_TRACK_MAX)











func _rail_hold(delta: float) -> void :
	if _route.size() < 2:
		return
	var i: = mini(maxi(_leg, 1), _route.size() - 1)
	var a: Vector3 = _route[i - 1]
	var b: Vector3 = _route[i]
	var ab: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return
	var ap: = Vector3(global_position.x - a.x, 0.0, global_position.z - a.z)
	var t: = clampf(ap.dot(ab) / l2, 0.0, 1.0)
	var on: = a + ab * t
	var off: = Vector3(global_position.x - on.x, 0.0, global_position.z - on.z)
	var d: = off.length()
	if d <= RAIL_MAX_OFF or d < 0.001:
		return
	var step: = minf(RAIL_PULL * delta, d - RAIL_MAX_OFF)
	global_position -= off / d * step












const TRACK_GAUGE_F: = [0.79, 0.82, 0.7, 0.806, 0.859, 0.8, 0.0, 0.744, 0.833, 0.755, 
	0.84, 0.74, 0.735, 0.8, 0.79, 0.0, 0.0, 0.82, 0.75, 0.777, 0.857, 0.84, 0.846, 0.81, 0.814, 0.844, 0.75, 0.76, 0.794]




const TRACK_WIDTH_F: = [0.21, 0.13, 0.09, 0.106, 0.117, 0.2, 0.0, 0.17, 0.121, 0.18, 
	0.12, 0.1, 0.17, 0.16, 0.21, 0.0, 0.0, 0.15, 0.155, 0.127, 0.15, 0.168, 0.146, 0.16, 0.186, 0.156, 0.145, 0.153, 0.19]




















static var fog_dust_on: bool = not UserArgs.args.has("--oldfogdust")


func fog_hid() -> bool:
	return fog_dust_on and not dead and not visible

var dust_laid: = 0
var dust_fogged: = 0


func _lay_tracks(before: Vector3) -> void :
	if dead or game == null or game.arena == null or game.arena.tracks == null:
		return

	if fog_hid():
		_track_acc = 0.0
		return
	var step: = before.distance_to(global_position)
	if step <= 0.0001:
		return
	_track_acc += step
	if _track_acc < TrackField.STAMP_STEP:
		return


	if _track_acc >= TrackField.STAMP_STEP * 2.0 and step < 4.0:
		var n: = int(_track_acc / TrackField.STAMP_STEP)
		_track_acc = 0.0
		var f2: = - global_transform.basis.z
		var back: = f2.normalized() * (HULL[kind].z * 0.35)
		for i in n:
			game.arena.tracks.lay(before.lerp(global_position, float(i + 1) / float(n)) - back, f2, 
				HULL[kind].x * TRACK_GAUGE_F[kind], HULL[kind].x * TRACK_WIDTH_F[kind])
		return
	_track_acc = 0.0
	var fwd: = - global_transform.basis.z






	var at: = global_position - fwd.normalized() * (HULL[kind].z * 0.35)
	game.arena.tracks.lay(at, fwd, 
		HULL[kind].x * TRACK_GAUGE_F[kind], HULL[kind].x * TRACK_WIDTH_F[kind])













const DUST_STEP: = 1.1



const DUST_MIN_SPEED: = 0.22

const DUST_GAUGE: = 0.4















const DUST_PUFFS: = 5
const DUST_SIZE: = 1.9
const DUST_LINGER: = 2.4


























func _crush(before: Vector3) -> void :

	if DiggerTrees.drives_over(self):
		DiggerTrees.tick(self, before)
		return

	var crush_k: int = kind if kind != Kind.AMMO else AmmoHull.crush_kind(kind, Game.faction_of(team))
	if game == null or not (crush_k in CRUSHERS) or tracks_dead:
		return


	if pit != null:
		return
	if absf(_speed) < CRUSH_MIN_SPEED:
		return
	_crush_acc += before.distance_to(global_position)
	var step: float = CRUSH_STEP[crush_k]
	if step <= 0.0 or _crush_acc < step:
		return
	_crush_acc = 0.0
	_crush_at(CRUSH_POWER[crush_k])





func _crush_at(power: float) -> bool:
	if game == null or not game.has_method("crush_terrain"):
		return false
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 1e-06:
		return false
	fwd = fwd.normalized()



	var box: Vector3 = HULL[kind]
	var leading: = fwd * signf(_speed if absf(_speed) > 0.05 else 1.0)
	var nose: = global_position + leading * (box.z * 0.5 - 0.3)
	var assault: = kind in RAMMERS
	var pad: float = RAM_PAD if assault else CRUSH_PAD
	var clear_w: float = box.x + RAM_CLEARANCE if assault else 0.0

	var crush_k: int = kind if kind != Kind.AMMO else AmmoHull.crush_kind(kind, Game.faction_of(team))
	return game.crush_terrain(Vector3(nose.x, 0.0, nose.z), box.x * 0.5 + pad, 
		power, leading, clear_w, CRUSH_THROW[crush_k])


func _lay_dust(before: Vector3) -> void :
	if dead or game == null or not game.has_method("spawn_dust"):
		return


	if kind == Kind.TRUCK and OPEN_LORRY.quiet(self):
		return

	if fog_hid():
		_dust_acc = 0.0
		dust_fogged += 1
		return
	var top: float = maxf(TOP_SPEED[kind], 0.01)
	if absf(_speed) / top < DUST_MIN_SPEED:
		return
	_dust_acc += before.distance_to(global_position)
	if _dust_acc < DUST_STEP:
		return
	_dust_acc = 0.0

	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.001:
		return
	fwd = fwd.normalized()
	var side: = global_transform.basis.x
	side.y = 0.0
	side = side.normalized() if side.length_squared() > 0.001 else Vector3.RIGHT




	var at: = global_position\
	- fwd * (HULL[kind].z * 0.45)\
	+ side * (_dust_side * HULL[kind].x * DUST_GAUGE)\
	+ Vector3.UP * 0.12
	at.y = maxf(at.y, 0.1)
	_dust_side = - _dust_side




	var f: float = clampf(absf(_speed) / top, 0.0, 1.0)
	var strength: float = DUST_SIZE * (0.45 + f * 0.75)\
	* clampf(HULL[kind].x / 3.0, 0.55, 1.25)

	dust_laid += 1
	if digger_rig != null:
		game.spawn_dust(at, - fwd, DUST_PUFFS, strength * 0.6, DUST_LINGER, digger_rig._dust())
		return
	game.spawn_dust(at, - fwd, DUST_PUFFS, strength, DUST_LINGER)


















const GHOST_S: = 3.5

const GHOST_HOLD_MS: = 12000
static var friend_ghost: bool = not UserArgs.args.has("--oldhulljam")
var _ghosts: = {}



func _ghost_friend() -> bool:
	if net_puppet:
		return false
	var now: = SimClock.ms()

	var cols: Array = []
	for i in get_slide_collision_count():
		cols.append(get_slide_collision(i).get_collider())
	if HullMotion.slide_on and is_instance_valid(_turn_blocker):
		cols.append(_turn_blocker)
	for col in cols:
		if col is Vehicle and col != self and is_instance_valid(col) and not (col as Vehicle).dead\
		and (col as Vehicle).team == team and not _ghosts.has(col):
			add_collision_exception_with(col)
			(col as Vehicle).add_collision_exception_with(self)
			_ghosts[col] = now + int(GHOST_S * 1000.0)
			return true
	return false



func _unghost() -> void :
	if _ghosts.is_empty():
		return
	var now: = SimClock.ms()
	for col in _ghosts.keys():
		if now < int(_ghosts[col]):
			continue


		if HullMotion.slide_on and is_instance_valid(col) and now < int(_ghosts[col]) + GHOST_HOLD_MS\
		and not HullMotion.apart(self, col as Vehicle, 0.1):
			continue
		_ghosts.erase(col)
		if is_instance_valid(col):
			remove_collision_exception_with(col)
			(col as Vehicle).remove_collision_exception_with(self)


func _check_stall(delta: float, before: Vector3, want: float) -> void :
	_unghost()

	if way_back != null:
		way_back.stall(delta, before, want)
		return
	if not has_orders():
		_stall_t = 0.0
		_snag_t = 0.0
		_ram_t = 0.0
		return






	if railed:
		_stall_t = 0.0
		_snag_t = 0.0
		_ram_t = 0.0
		return


	if _hold_t > 0.0:
		_stall_t = 0.0
		_ram_t = 0.0
		return

	if hull_walk != null and hull_walk.holding:
		_stall_t = 0.0
		_snag_t = 0.0
		_ram_t = 0.0
		return


	var turn_jam: = _nd and _turn_block_t > TURN_BLOCK_S
	if not turn_jam and (HullMotion.moving(self, before, want, delta) if _nd\
	else before.distance_to(global_position) > absf(_speed) * delta * 0.4):
		_stall_t = 0.0
		_snag_t = 0.0
		_ram_t = 0.0
		return





	if kind in RAMMERS and pit == null and absf(want) >= 0.05:
		_ram_t += delta
		if _ram_t >= RAM_CONTACT_TIME:
			_ram_t = 0.0
			if _crush_at(CRUSH_STALL_POWER[kind]):
				_stall_t = 0.0
				_snag_t = 0.0
				_stall_n = 0
				_replan_t = _hull_dt(REPLAN_INTERVAL)
				return
	else:
		_ram_t = 0.0

















	_snag_t += delta
	_stall_t += delta


	if _turn_block_t > TURN_BLOCK_S:
		_turn_block_t = 0.0
		_stall_t = maxf(_stall_t, STOP_PATIENCE)
	if absf(want) < 0.05:
		if _stall_t < STOP_PATIENCE:
			return
	elif _stall_t < STALL_TIME:
		return
	_stall_t = 0.0












	var crush_k: int = kind if kind != Kind.AMMO else AmmoHull.crush_kind(kind, Game.faction_of(team))
	if crush_k in CRUSHERS and pit == null:
		if _crush_at(CRUSH_STALL_POWER[crush_k]):
			_snag_t = 0.0
			_ram_t = 0.0
			_stall_n = 0
			_replan_t = _hull_dt(REPLAN_INTERVAL)
			return

	if DiggerTrees.drives_over(self) and pit == null and DiggerTrees.push(self):
		_snag_t = 0.0
		_ram_t = 0.0
		_stall_n = 0
		_replan_t = _hull_dt(REPLAN_INTERVAL)
		return

	if friend_ghost and _ghost_friend():
		_stall_n = 0
		_replan_t = _hull_dt(REPLAN_INTERVAL)
		return
	_stall_n += 1
	if _stall_n > STALL_GIVE_UP:
		gave_up += 1

		HullMotion.note_give_up(self)
		stop()
		return











	HullMotion.note_jam(self, want)
	shuffles += 1
	_shuffle_t = SHUFFLE_TIME
	_shuffle_dir = _escape_side()
	_reversing = false
	_replan_t = _hull_dt(REPLAN_INTERVAL)




func _escape_side() -> float:
	if map == null or not _on_grid(global_position):
		return - _shuffle_dir
	var tail: = global_transform.basis.z
	tail.y = 0.0
	if tail.length_squared() < 0.0001:
		return - _shuffle_dir
	tail = tail.normalized()
	var from: = global_position + tail * (HULL[kind].z * 0.5)
	var reach: = HULL[kind].z * 1.6
	var l: = map.drive_reach(from, tail.rotated(Vector3.UP, WHISKER * 1.6), reach)
	var r: = map.drive_reach(from, tail.rotated(Vector3.UP, - WHISKER * 1.6), reach)
	if absf(l - r) < CELL_TIE:
		return - _shuffle_dir
	return 1.0 if l > r else -1.0




const CELL_TIE: = 0.5










func _pursuit_point() -> Vector3:
	var ahead: float = LOOKAHEAD + absf(_speed) * LOOKAHEAD_TIME
	if _route.is_empty():
		return dest


	if _wide and _nd and WideHull.applies(self):
		return WideHull.aim(self, ahead, _point_along(ahead))
	return _point_along(ahead)



func _point_along(ahead: float) -> Vector3:
	var prev: = global_position
	prev.y = 0.0
	var left: = ahead
	for i in range(_leg, _route.size()):
		var w: Vector3 = _route[i]
		w.y = 0.0
		var seg: = w - prev
		var l: = seg.length()
		if l >= left:
			return prev + seg / l * left
		left -= l
		prev = w


	return prev
















func _corner_speed(dist: float, ang: float) -> float:

	if HullMotion.grip_on and _new_drive():
		return HullMotion.corner_speed(self, dist, ang)
	var s: = absf(sin(ang))
	if s < 0.02 or dist < 0.5:
		return TOP_SPEED[kind]

	var radius: = dist / (2.0 * s)
	return maxf(TURN_RATE[kind] * radius, TOP_SPEED[kind] * 0.22)





var _avoid_steer: = 0.0

















func _to_end() -> float:
	if _route.is_empty():
		return global_position.distance_to(dest)
	var total: = 0.0
	var prev: = global_position
	prev.y = 0.0
	for i in range(_leg, _route.size()):
		var w: Vector3 = _route[i]
		w.y = 0.0
		total += prev.distance_to(w)
		prev = w
	return total


func _avoid(want: float, horizon: float) -> float:
	_avoid_steer = 0.0
	if map == null or want <= 0.0:
		return want
	var nose: = - global_transform.basis.z
	nose.y = 0.0
	if nose.length_squared() < 0.0001:
		return want
	nose = nose.normalized()
	var from: = global_position + nose * (HULL[kind].z * 0.5)
	if not _on_grid(from):
		return want





















	var reach: float = maxf(PROBE_MIN, absf(_speed) * PROBE_TIME)
	var care: float = clampf(horizon - HULL[kind].z * 0.5, 0.0, reach)
	if care < CELL_TIE:
		return want

	var left_dir: = nose.rotated(Vector3.UP, WHISKER)
	var right_dir: = nose.rotated(Vector3.UP, - WHISKER)
	var ft: int = game._prof_begin()
	var ahead: float




	if HullMotion.momentum_on and _nd:
		var half_l: float = HULL[kind].z * 0.5
		ahead = map.drive_reach(global_position, nose, reach + half_l)\
		- maxf(half_l - TacticalMap.VEHICLE_RADIUS, 0.0)
	else:
		ahead = map.drive_reach(from, nose, reach)
	var left: = map.drive_reach(from, left_dir, reach)
	var right: = map.drive_reach(from, right_dir, reach)



	var squeeze: = false
	if HullMotion.momentum_on and _nd and ahead < HullMotion.SQUEEZE_CHECK:
		var box: = HullMotion.box_reach(self, nose, HullMotion.SQUEEZE_LOOK)
		if box > ahead + 0.25:
			ahead = box
			squeeze = true
	game._prof_end(&"veh_feel", ft)



	ft = game._prof_begin()
	var hull_gap: = _nearest_hull_ahead(nose, reach)
	var by_hull: = hull_gap < ahead
	ahead = minf(ahead, hull_gap)
	game._prof_end(&"veh_hulls", ft)





	if _yield_t > 0.0:
		return 0.0

	if ahead >= care:

		return minf(want, HullMotion.squeeze_v(self)) if squeeze else want


	var spread: = (left - right) / reach
	var urgency: = clampf(1.0 - ahead / maxf(care, 0.01), 0.0, 1.0)
	_avoid_steer = clampf(spread * 2.0, -1.0, 1.0) * AVOID_STEER * urgency















	if HullMotion.momentum_on and _nd:
		var lead_v: float = _ahead_hull_v if by_hull else 0.0
		var margin: float = HullMotion.FEEL_MARGIN_HULL if by_hull else HullMotion.FEEL_MARGIN
		var cap2: = sqrt(lead_v * lead_v + 2.0 * HullMotion.FEEL_BRAKE * maxf(ahead - margin, 0.0))
		if squeeze:
			cap2 = minf(cap2, HullMotion.squeeze_v(self))


		if by_hull:
			var keep_gap: float = HullMotion.FOLLOW_GAP + lead_v * HullMotion.FOLLOW_HEADWAY
			var follow_v: float = lead_v + HullMotion.FOLLOW_GAIN * (ahead - keep_gap)


			if ahead > HullMotion.FOLLOW_GAP * 0.6:
				follow_v = maxf(follow_v, lead_v * HullMotion.FOLLOW_FLOOR)
			cap2 = minf(cap2, maxf(follow_v, 0.0))
		return minf(want, maxf(cap2, CRAWL))
	if ahead <= PROBE_STOP:
		return minf(want, CRAWL)
	var cap: float = TOP_SPEED[kind] * clampf((ahead - PROBE_STOP)
		/ maxf(reach - PROBE_STOP, 0.01), 0.0, 1.0)
	return minf(want, maxf(cap, CRAWL))




var _ahead_hull_v: = 0.0
const FOLLOW_V: = 0.8

var _box_v: = 0.0
var _box_n: = 0









func _nearest_hull_ahead(nose: Vector3, reach: float) -> float:
	if game == null:
		return reach
	var best: = reach
	var half: = HULL[kind].z * 0.5







	var here: = global_position
	var cut: = reach + VEHICLE_KEEP
	var cut2: = cut * cut
	_ahead_hull_v = 0.0
	var follow: = HullMotion.momentum_on and _nd
	for other: Vehicle in game.vehicles:
		if other == self or not is_instance_valid(other):
			continue
		var op: Vector3 = other.global_position
		var tx: = op.x - here.x
		var tz: = op.z - here.z
		var d2: = tx * tx + tz * tz
		if d2 > cut2 or d2 < 0.0001:
			continue
		var to: = Vector3(tx, 0.0, tz)
		var d: = sqrt(d2)
		var along: = to.dot(nose)
		if along <= 0.0:
			continue
		var lateral: = (to - nose * along).length()
		var other_half: float = HULL[other.kind].z * 0.5
		if lateral > (HULL[kind].x + HULL[other.kind].x) * 0.5:
			continue
		var gap_o: = maxf(along - half - other_half, 0.0)


		var ov: float = other.velocity.dot(nose) if not other.dead else 0.0
		if gap_o < best:
			best = gap_o
			_ahead_hull_v = maxf(ov, 0.0)
		if follow and ov > FOLLOW_V:
			continue

		if not other.dead and d < VEHICLE_KEEP\
		and other.get_instance_id() < get_instance_id():
			_yield_t = YIELD_TIME
	return best




func _approach_speed(gap: float) -> float:
	if _leg < _route.size() - 1:
		return top_speed()



	if is_utility() and hard_stop_on:
		return clampf(sqrt(2.0 * HARD_STOP * maxf(gap - _arrive_r(), 0.0)) + 0.5, 0.6, top_speed())

	if HullMotion.momentum_on and _new_drive():
		return HullMotion.approach_speed(self, gap, top_speed())
	return lerpf(0.6, top_speed(), clampf((gap - _arrive_r()) / 9.0, 0.0, 1.0))




func _new_drive() -> bool:
	return HullMotion.on and not railed and not point_ride and heli == null



var _nd: = false




const HARD_STOP: = 4.6
static var hard_stop_on: = not UserArgs.args.has("--nohardstop")



func top_speed() -> float:
	return TOP_SPEED[kind] * _road_k


func _road_factor() -> float:
	var k: = road_pace(kind)
	if k == 1.0 or railed or game == null or game.arena == null or game.arena.field == null:
		return 1.0
	return k if game.arena.field.distance_at(global_position) < ROAD_NEAR else 1.0


func _current_leg() -> Vector3:
	if _route.is_empty():
		return dest
	return _route[mini(_leg, _route.size() - 1)]














func _arrive_r() -> float:
	return HullDirect.ARRIVE if hull_direct != null else ARRIVE


func _arrived(gap: float) -> bool:
	var last: = _leg >= _route.size() - 1
	var hit: = gap <= (_arrive_r() if last else WAYPOINT_HIT)


	if hit and not last and _wide and _nd and WideHull.applies(self) and not WideHull.done_with(self, gap):
		hit = false
	if not hit and not last and gap < WAYPOINT_HIT * 3.0:
		var to: = _current_leg() - global_position
		to.y = 0.0
		var nose: = - global_transform.basis.z
		nose.y = 0.0
		hit = to.dot(nose) < 0.0


		if _reversing and first_leg_astern_on:
			hit = to.dot(nose) > 0.0
	if not hit:
		return false
	if last:
		var then: = _then





		if then != Vector3.INF and _then_tries < THEN_TRIES and dest != Vector3.INF\
		and Vector2(global_position.x - dest.x, global_position.z - dest.z).length()\
		> ARRIVE * 2.0:
			_then_tries += 1
			_owe_plan()
			return false




		if HullMotion.on and then == Vector3.INF and dest != Vector3.INF and _short_tries < SHORT_TRIES\
		and Vector2(global_position.x - dest.x, global_position.z - dest.z).length() > ARRIVE * 3.0\
		and map != null and map.covers(dest) and not map.is_vehicle_blocked(dest):
			var now_ms: = SimClock.ms()
			if now_ms - _short_ms >= SHORT_GAP_MS:
				_short_ms = now_ms
				_short_tries += 1
				short_replans += 1
				_owe_plan()
			return false
		stop()
		if then != Vector3.INF:
			order_to(then)
			return false

		if not route_queue.is_empty():
			var nx: Vector3 = route_queue.pop_front()
			_rq_popping = true
			order_to(nx)
			_rq_popping = false
			return false
		arrivals += 1
		return true
	_leg += 1
	return false









static var _old_attack_reverse: bool = UserArgs.args.has("--oldattackreverse")



func _attack_closes_on(d: Vector3) -> bool:
	if _old_attack_reverse or not attacking():
		return false
	var at: = attack_point()
	if at == Vector3.INF:
		return false
	var flat: = Vector3(at.x, 0.0, at.z)
	return Vector3(d.x, 0.0, d.z).distance_to(flat) < Vector3(global_position.x, 0.0, global_position.z).distance_to(flat) - 0.5


func _corridor_clear(from: Vector3, to: Vector3) -> bool:
	if map == null:
		return true
	if not _on_grid(from) or not _on_grid(to):
		return true
	return map.drive_clear(from, to)


func _on_grid(p: Vector3) -> bool:
	return map != null and map.covers(p)










func _shove() -> void :
	if game == null or not game.has_method("near"):
		return
	var box: Vector3 = HULL[kind]
	var reach: = maxf(box.x, box.z) * 0.5 + 0.8
	var xf: = global_transform
	var inv: = xf.affine_inverse()





	var seated: = hull_down() and TankPit.evict_on
	var gap_dt: = get_physics_process_delta_time()
	for s: Soldier in game.near(global_position, reach):


		if s.dead or (s.below and TunnelNet.wall):
			continue




		if shove_fix and (s.blast_state == Soldier.Blast.FLIGHT or s.blast_state == Soldier.Blast.ROLL):
			continue
		var local: Vector3 = inv * s.global_position

		if seated and s.global_position.y < -0.4 and not s.downed and s.carrier == null\
		and not s.has_meta(&"howitzer")\
		and absf(local.x) <= TankPit.BAY_WIDE * 0.5 + 0.2\
		and local.z >= - box.z * 0.5 - 0.9 and local.z <= box.z * 0.5 + 0.1\
		and not (absf(local.x) < box.x * 0.5 and absf(local.z) < box.z * 0.5):
			var sgn: = 1.0 if local.x >= 0.0 else -1.0
			var gx: = sgn * (box.x * 0.5 + (TankPit.BAY_WIDE * 0.5 - box.x * 0.5) * 0.5)
			var step: = Vector3(clampf(gx - local.x, -1.0, 1.0), 0.0, 1.0).normalized()
			var move: Vector3 = xf.basis.orthonormalized() * step * (GAP_WALK * gap_dt)



			s.halt()
			s.velocity = Vector3.ZERO
			s.set("_planar_velocity", Vector3.ZERO)
			s.global_position += Vector3(move.x, 0.0, move.z)
			gap_walks += 1
			continue
		var pad: = 0.42
		var ox: = box.x * 0.5 + pad - absf(local.x)
		var oz: = box.z * 0.5 + pad - absf(local.z)
		if ox <= 0.0 or oz <= 0.0:
			continue


		var side: = local
		if ox < oz:
			side.x += signf(local.x) * ox if absf(local.x) > 0.01 else ox
		else:
			side.z += signf(local.z) * oz if absf(local.z) > 0.01 else oz

			if nose_on and absf(_speed) > NOSE_MOVING and local.z * - signf(_speed) > 0.0:
				var sx: float = signf(local.x) if absf(local.x) > 0.05\
				else (1.0 if s.get_instance_id() % 2 == 0 else -1.0)
				side.x += sx * minf(ox, NOSE_SLIDE * gap_dt)
				nose_slides += 1
		var out: Vector3 = xf * side
		out.y = s.global_position.y






		var here_solid: = shove_fix and map != null and map.covers(s.global_position)\
		and map.is_solid_world(s.global_position)
		var long_way: = false


		var arena_now = game.get("arena")
		if SHOVE_GUARD.off_roadway(arena_now, s.global_position, out):



			var found: = false
			for along_z: bool in [true, false]:
				side = local
				if along_z:
					side.z += signf(local.z) * oz if absf(local.z) > 0.01 else oz
				else:
					side.x += signf(local.x) * ox if absf(local.x) > 0.01 else ox
				out = xf * side
				out.y = s.global_position.y
				if not SHOVE_GUARD.off_roadway(arena_now, s.global_position, out):

					long_way = along_z == (ox < oz)
					found = true
					break
			if not found:
				continue
		elif map != null and map.covers(out) and map.is_solid_world(out) and not here_solid:
			side = local
			if ox < oz:
				side.z += signf(local.z) * oz if absf(local.z) > 0.01 else oz
			else:
				side.x += signf(local.x) * ox if absf(local.x) > 0.01 else ox
			out = xf * side
			out.y = s.global_position.y
			if map.covers(out) and map.is_solid_world(out):
				continue
			long_way = true


		if shove_fix and long_way:
			var go: = out - s.global_position
			go.y = 0.0
			if go.length() > SHOVE_LONG_STEP:
				out = s.global_position + go.normalized() * SHOVE_LONG_STEP
				shoves_walked += 1
		s.global_position = out











func _gun(delta: float) -> void :
	if _turret == null:
		return
	_reload_t = maxf(0.0, _reload_t - delta)
	_recoil = maxf(0.0, _recoil - delta * 3.0)














	var sight: Vector3 = _turret.global_position + Vector3.UP * 0.3







	_forced_aim = _attack_aim(sight)

	if hull_direct != null and hull_direct.shell_at != Vector3.INF:
		_forced_aim = hull_direct.shell_aim(sight)
	if attack_man != null and is_instance_valid(attack_man):
		_target = attack_man
	elif attack_hull != null or attack_wall != null:



		_target = null









	if attacking() or _no_armour_first() or armour_first_off:
		_auto_hull = null
	else:
		_hull_pick_cd -= delta
		var held: = _hull_aim_at(sight, _auto_hull) if _auto_hull != null\
		else Vector3.INF
		if held == Vector3.INF:
			_auto_hull = null
		if _hull_pick_cd <= 0.0 and (_auto_hull == null or _reload_t > 0.0):
			_hull_pick_cd = _hull_dt(HULL_PICK_EVERY)
			var better: = _pick_hull(sight)
			if better != null and better != _auto_hull:
				_auto_hull = better
				held = _hull_aim_at(sight, better)
		if _auto_hull != null and held != Vector3.INF:
			_forced_aim = held
			_target = null





	if not is_instance_valid(_target):
		_target = null
	var keep: bool = _turret_man_in_envelope(_target) and HULL_GUNNERY.sees(self, sight, _target)
	_target_t -= delta
	_pick_cd -= delta
	if not attacking() and _auto_hull == null\
	and ( not keep or (_target_t <= 0.0 and _reload_t > 0.0)):

















		if _pick_cd <= 0.0:
			_target_t = 2.5



			var reserve: bool = tactics != null and tactics.reserving()
			_target = _pick_target(ArmourTactics.RESERVE_NEAR if reserve else GUN_RANGE)
			_pick_cd = 0.0 if _target != null else (PICK_RETRY * 3.0 if reserve
				else PICK_RETRY)





	if _forced_aim == Vector3.INF and not attacking() and _auto_hull == null\
	and not _gun_man_in_envelope(_target) and not _no_armour_first() and not armour_first_off\
	and (tactics == null or not tactics.reserving()):
		_forced_aim = _structure_aim(sight, delta)

	var want: = _turret_yaw


	var aim: = Vector3.INF
	if _forced_aim != Vector3.INF:
		aim = _forced_aim
		var toh: Vector3 = _forced_aim - _turret.global_position
		toh.y = 0.0
		if toh.length_squared() > 0.01:
			want = wrapf(atan2( - toh.x, - toh.z) - global_rotation.y, - PI, PI)
	elif _target != null and is_instance_valid(_target)\
	and not _target.dead and not _target.downed:
		aim = _target.chest_position()
		var to: Vector3 = _target.chest_position() - _turret.global_position
		to.y = 0.0
		if to.length_squared() > 0.01:




			var world: = atan2( - to.x, - to.z)
			want = wrapf(world - global_rotation.y, - PI, PI)
	elif tactics != null:


		var w: = tactics.watch_point()
		if w != Vector3.INF:
			aim = w + Vector3.UP * 1.2
			var tw: Vector3 = w - _turret.global_position
			tw.y = 0.0
			if tw.length_squared() > 0.01:
				want = wrapf(atan2( - tw.x, - tw.z) - global_rotation.y, - PI, PI)


	if aim == Vector3.INF and HULL_AND_MEN.on:
		var mw: Vector3 = HULL_AND_MEN.watch(self)
		if mw != Vector3.INF:
			aim = mw + Vector3.UP * 1.2
			var tmw: Vector3 = mw - _turret.global_position
			tmw.y = 0.0
			if tmw.length_squared() > 0.01:
				want = wrapf(atan2( - tmw.x, - tmw.z) - global_rotation.y, - PI, PI)


	if aim == Vector3.INF and want == _turret_yaw and not old_turret_home:
		_turret_idle_t += delta
		if _turret_idle_t > TURRET_HOME_AFTER:
			want = 0.0
	else:
		_turret_idle_t = 0.0
	var err: = wrapf(want - _turret_yaw, - PI, PI)
	var step: float = TRAVERSE * float(Veterancy.GUN_TRAVERSE_MUL[crew_grade]) * delta
	_turret_yaw = wrapf(_turret_yaw + clampf(err, - step, step), - PI, PI)
	_turret.rotation.y = _turret_yaw
	if gun_lay != null:
		gun_lay.lay(delta, aim)
	_kick_turret()



	if _coax_muzzle != null:
		_coax_tick(delta, err if _forced_aim == Vector3.INF and keep else INF)





	if _forced_aim == Vector3.INF and not _gun_man_in_envelope(_target):
		_laid_t = 0.0
		return
	if absf(err) > LAY_TOLERANCE or _reload_t > 0.0:
		_laid_t = 0.0
		return


	if hull_ammo != null and not hull_ammo.may_main(attack_man != null or attack_hull != null
			or attack_wall != null or (hull_direct != null and hull_direct.shell_at != Vector3.INF), _forced_aim != Vector3.INF):
		_laid_t = 0.0
		return
	_laid_t += delta
	if _laid_t < AIM_TIME * float(Veterancy.GUN_AIM_MUL[crew_grade]):
		return
	if _forced_aim != Vector3.INF:




		var on_hull: = _laid_hull()
		if (_sees_hull(_muzzle_point(), on_hull) if on_hull != null
				else _sees_point(_muzzle_point(), _forced_aim))\
				and not (HULL_GUNNERY.friend_in_line(self, _muzzle_point(), _forced_aim)
					if on_hull != null and HULL_GUNNERY.brawl_on
					else HULL_GUNNERY.endangers(self, _muzzle_point(), _forced_aim)):
			_fire()
		return






	var muzzle: = _muzzle_point()
	if HULL_GUNNERY.shot(self, muzzle, _target):
		if not HULL_GUNNERY.endangers(self, muzzle, HULL_GUNNERY.strike(self, muzzle, _target), 
				HULL_GUNNERY.carry_for(self, _target)):
			_fire()
		elif attack_man == null:
			_target = null
			_laid_t = 0.0


func _gun_man_in_envelope(who: Soldier) -> bool:
	if who == null or not is_instance_valid(who) or who.dead or who.downed\
	or who.team == team:
		return false
	var d: = global_position.distance_to(who.global_position)
	return d >= MIN_RANGE and d <= GUN_RANGE





func _turret_man_in_envelope(who: Soldier) -> bool:
	if who == null or not is_instance_valid(who) or who.dead or who.downed\
	or who.team == team:
		return false
	var d: = global_position.distance_to(who.global_position)
	return d >= _turret_min_range() and d <= GUN_RANGE


func _turret_min_range() -> float:
	return COAX_MIN_RANGE if _coax_muzzle != null else MIN_RANGE



func _coax_man_in_envelope(who: Soldier) -> bool:
	if who == null or not is_instance_valid(who) or who.dead or who.downed\
	or who.team == team:
		return false
	var d: = global_position.distance_to(who.global_position)
	return d >= COAX_MIN_RANGE and d <= COAX_RANGE





func _coax_tick(delta: float, err: float) -> void :
	_mg_cd = maxf(0.0, _mg_cd - delta)
	_mg_flash = maxf(0.0, _mg_flash - delta * 14.0)
	_mg_reload = maxf(0.0, _mg_reload - delta)
	if _mg_belt <= 0 and _mg_reload <= 0.0:

		_mg_belt = hull_ammo.refill(COAX_BELT) if hull_ammo != null else COAX_BELT
		_mg_left = 0
		if _mg_belt > 0 and game != null and game.has_method("on_sound"):
			game.on_sound(null, global_position, Game.Sfx.RELOAD)
	if is_inf(err) or not _coax_man_in_envelope(_target):
		_mg_left = 0
		return
	if absf(err) > COAX_LAY or _mg_belt <= 0 or _mg_cd > 0.0:
		return
	if _mg_left <= 0:

		_mg_left = randi_range(COAX_BURST[0], COAX_BURST[1])
		_mg_cd = randf_range(COAX_GAP[0], COAX_GAP[1])
		if hull_ammo != null:
			_mg_left = hull_ammo.burst(_mg_left)
			_mg_cd = hull_ammo.gap(_mg_cd)
		return
	_mg_left -= 1
	_mg_belt -= 1
	_mg_rounds += 1
	_mg_cd = COAX_INTERVAL
	_mg_flash = 1.0
	if _mg_belt <= 0:
		_mg_reload = COAX_RELOAD
	if _mg_cls == null:
		_mg_cls = mg_class(false)
	_shoot_mg(_coax_muzzle.global_position, _target, MG_SMOKE_EVERY * 2)





func can_attack(who) -> bool:
	if who == null or dead or not is_instance_valid(who):
		return false




	if who is WallNet.Target:
		return heli == null and is_tank() and who.standing()








	if who is StructureDamage.Target:
		if not who.standing() or who.team() == team:
			return false
		if heli != null:
			return heli.can_attack(who)
		if launcher != null:
			return _battery_can(who)
		return is_tank() or is_ifv()




	if heli != null:
		return heli.can_attack(who)





	if launcher != null:
		return _battery_can(who)
	if who is Vehicle:




		if ((ROLE[kind] == Kind.TECHNICAL and not is_jeep()) or is_apc()) and aa_on and who.heli != null\
		and who.heli.airborne() and not who.dead and who.team != team:
			return true



		if kind == Kind.SAM:
			return aad != null and who.heli != null and who.heli.airborne()\
			and not who.dead and who.team != team




		if is_apc() or is_mrap():
			return who != self and who.team != team and APC_GUNS.can_hurt(kind, who)
		return (is_tank() or is_ifv()) and not who.dead and who.team != team\
		and who != self
	if who is Soldier:



		return weapon_range() > 0.0 and not who.dead and not who.downed\
		and who.team != team and not who.below
	return false








func attack(who) -> bool:



	if not can_attack(who):
		return false




	if launcher != null:
		return launcher.fire_mission(_battery_point(who), _battery_sheaf(who))
	var hull: Vehicle = who if who is Vehicle else null
	var man: Soldier = who if who is Soldier else null










	if heli != null:
		if not heli.attack(who):
			return false
		attack_hull = hull
		attack_man = man
		attack_wall = who if who is StructureDamage.Target else null
		return true
	cancel_orders()
	attack_hull = hull
	attack_man = man
	attack_wall = who if (who is WallNet.Target or who is StructureDamage.Target)\
	else null
	_attack_drive = 0.0

	_attack_closing = false
	if fire_first_on and is_inside_tree() and _attack_has_firing_solution():
		fired_first += 1
	return true





func _battery_point(who) -> Vector3:
	if who is Soldier:
		var s: = who as Soldier
		if s.dead or s.downed or s.team == team:
			return Vector3.INF
		return s.global_position
	if who is Vehicle:
		var v: = who as Vehicle
		if v.dead or v.team == team or v == self\
		or (v.heli != null and v.heli.airborne()):
			return Vector3.INF
		return v.global_position
	if who is StructureDamage.Target:
		if not who.standing() or who.team() == team:
			return Vector3.INF
		return who.centre()
	return Vector3.INF


func _battery_can(who) -> bool:
	if launcher == null or not launcher.can_aim():
		return false
	var at: = _battery_point(who)
	return at != Vector3.INF and launcher.refusal(at) == ""




func _battery_sheaf(who) -> float:
	var r: float = launcher.min_sheaf()
	if who is StructureDamage.Target:
		var e: Vector2 = who.half_extent()
		r = maxf(r, maxf(e.x, e.y))
	return clampf(r, launcher.min_sheaf(), launcher.max_sheaf())





func deliver(at: Vector3, toward: = Vector3.INF) -> bool:
	if heli == null or dead or bay == null or bay.aboard() <= 0:
		return false

	clear_attack()
	return heli.deliver(at, toward)


func clear_attack() -> void :
	var ordered_man: Soldier = attack_man
	var ordered_hull: Vehicle = attack_hull
	attack_man = null
	attack_hull = null
	attack_wall = null
	_forced_aim = Vector3.INF
	_attack_drive = 0.0
	if ordered_hull != null and _ifv_hull == ordered_hull:
		_ifv_hull = null
		_ifv_laid = 0.0
		_mg_left = 0



	if ordered_man != null:
		if _target == ordered_man:
			_target = null
			_laid_t = 0.0
		if _mg_target == ordered_man:
			_mg_target = null
			_mg_left = 0
	if ordered_hull != null and _mg_air == ordered_hull:
		_mg_air = null
		_mg_air_t = 0.0
		_mg_left = 0


func attacking() -> bool:
	return attack_man != null or attack_hull != null or attack_wall != null
















func _tick_attack(delta: float) -> void :
	if not attacking():
		return
	if attack_hull != null and ( not is_instance_valid(attack_hull)
			or attack_hull.dead or attack_hull.team == team):
		cancel_orders()
		return


	if attack_man != null and ( not is_instance_valid(attack_man)
			or attack_man.dead or attack_man.downed or attack_man.surrendered
			or attack_man.team == team or attack_man.below):
		cancel_orders()
		return
	if attack_wall != null and not attack_wall.standing():


		cancel_orders()
		return
	if attack_hull != null and attack_hull.heli != null:





		return
	var has_shot: = _attack_has_firing_solution()

	if has_shot and _attack_closing:
		_attack_closing = false






	if pit != null and is_instance_valid(pit):
		if has_shot:
			if has_orders():
				stop()



		elif not tracks_dead and pit_state != PitState.LEAVING:
			leave_pit(Vector3.INF)
		return
	_attack_drive = maxf(0.0, _attack_drive - delta)
	if _attack_drive > 0.0:
		return
	var at: Vector3 = attack_point()
	if at == Vector3.INF:
		return
	_attack_drive = ATTACK_REPLAN
	if has_shot:


		if has_orders():
			stop()
		return


	if attack_standoff and attack_wall == null and global_position.distance_to(at) < ATTACK_NEAREST:
		if has_orders():
			stop()
		return
	var drive_at: = _attack_drive_point(at)

	_attack_closing = true
	_attack_issuing = true
	order_to(drive_at)
	_attack_issuing = false








func _attack_has_firing_solution() -> bool:
	var at: = attack_point()
	if at == Vector3.INF:
		return false


	var reach: = _attack_hull_reach() if attack_hull != null else weapon_range()
	if reach <= 0.0:
		return false
	var minimum: = _min_range()
	var d: = global_position.distance_to(at)
	if d < minimum or d > reach * _attack_close_k():
		return false
	if attack_hull != null:





		var sight: = _turret.global_position + Vector3.UP * 0.3\
		if _turret != null else _muzzle_point()
		var aim: = _attack_aim(sight)
		return aim != Vector3.INF and _sees_hull(_muzzle_point(), attack_hull)
	if attack_wall != null:


		var wsight: = _turret.global_position + Vector3.UP * 0.3\
		if _turret != null else _muzzle_point()
		var waim: = _attack_aim(wsight)
		return waim != Vector3.INF and _sees_point(_muzzle_point(), waim)
	if attack_man != null:
		var sight: = _muzzle_point()
		if not is_tank() and _mg != null:
			sight = _mg.global_position + Vector3.UP * 0.55


		return HULL_GUNNERY.shot(self, sight, attack_man)
	return false









func _attack_drive_point(at: Vector3) -> Vector3:



	if attack_man != null and is_instance_valid(attack_man):
		var hold: Vector3 = HULL_GUNNERY.standoff(self, at, attack_man)
		if hold != Vector3.INF:
			return hold
	var minimum: = _min_range()
	var away: = global_position - at
	away.y = 0.0
	if away.length() >= minimum:
		return at
	if away.length_squared() < 0.01:
		away = global_transform.basis.z
		away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3.BACK
	var stand_off: = maxf(minimum * ATTACK_BACK_OFF, 
		minimum + ARRIVE + ATTACK_BACK_OFF_MARGIN)
	return at + away.normalized() * stand_off



func attack_point() -> Vector3:
	if attack_wall != null and attack_wall.standing():
		return attack_wall.aim_point(global_position)
	if attack_hull != null and is_instance_valid(attack_hull):
		return attack_hull.global_position
	if attack_man != null and is_instance_valid(attack_man):
		return attack_man.global_position
	return Vector3.INF





func _attack_aim(sight: Vector3) -> Vector3:
	if attack_wall != null:
		if not attack_wall.standing():
			return Vector3.INF
		var wat: Vector3 = attack_wall.aim_point(sight)
		var wd: = global_position.distance_to(wat)
		if wd > weapon_range() or wd < _min_range():
			return Vector3.INF
		return wat if _sees_point(sight, wat) else Vector3.INF
	if attack_hull == null or not is_instance_valid(attack_hull):
		return Vector3.INF
	var at: Vector3 = attack_hull.global_position + Vector3.UP * aim_height(attack_hull)
	var d: = global_position.distance_to(attack_hull.global_position)
	if d > _attack_hull_reach() or d < HULL_GUNNERY.hull_floor(self):
		return Vector3.INF
	if not _sees_hull(sight, attack_hull):
		return Vector3.INF
	return at




func _attack_hull_reach() -> float:
	if attack_standoff and is_ifv() and _tow_ready():
		return maxf(tow_reach(), hull_reach())
	return hull_reach()




func _hull_aim_at(sight: Vector3, h: Vehicle) -> Vector3:
	if h == null or not is_instance_valid(h) or h.dead or h.team == team\
	or h.heli != null:
		return Vector3.INF
	var d: = global_position.distance_to(h.global_position)

	if d > ANSWER_REACH.of(self, h, hull_reach()) or d < HULL_GUNNERY.hull_floor(self):
		return Vector3.INF
	var at: Vector3 = h.global_position + Vector3.UP * aim_height(h)
	return at if _sees_hull(sight, h) else Vector3.INF










static func aim_height(h: Vehicle) -> float:
	if h != null and h.hull_down() and not TankPit.old_shelter:
		return h.pit.aim_y(h.kind) - h.global_position.y

	if h != null and h.kind == Kind.UGV:
		return UGV_HULL.AIM_Y
	return clampf(HULL[h.kind].y * 0.5, 0.9, 1.6)



func hull_reach() -> float:
	if is_tank():
		return HULL_RANGE
	return weapon_range()













func _sees_hull(from: Vector3, h: Vehicle) -> bool:
	if h == null or not is_instance_valid(h):
		return false
	var at: Vector3 = h.global_position + Vector3.UP * aim_height(h)


	if not _sees_point(from, at, h):
		return false


	if h.hull_down() and not TankPit.old_shelter and game != null\
	and game.has_method("pit_berm_hit")\
	and game.pit_berm_hit(from, at) != Vector3.INF:
		return false





	var own: = from.distance_squared_to(global_position) < 64.0
	var frame: = Engine.get_physics_frames()
	if own and h == _smoke_clear_on and frame - _smoke_clear_at < SMOKE_ASK:
		return true
	if game != null and game.has_method("smoke_blocks") and game.smoke_blocks(from, at):
		if own:
			_smoke_clear_on = null
		return false
	if own:
		_smoke_clear_on = h
		_smoke_clear_at = frame
	return true



func sees_hull(from: Vector3, h: Vehicle) -> bool:
	return _sees_hull(from, h)



func _laid_hull() -> Vehicle:
	if attack_hull != null and is_instance_valid(attack_hull) and not attack_hull.dead:
		return attack_hull
	if _auto_hull != null and is_instance_valid(_auto_hull) and not _auto_hull.dead:
		return _auto_hull
	return null




func sight_point() -> Vector3:
	if _turret != null:
		return _turret.global_position + Vector3.UP * 0.3
	if _mg != null:
		return _mg.global_position + Vector3.UP * 0.5
	return global_position + Vector3.UP * 2.2




func has_duel_weapon() -> bool:
	return is_tank() or kind == Kind.BRADLEY or bmp_guns != null


func duel_reach() -> float:
	if kind == Kind.BRADLEY or bmp_guns != null:
		return tow_reach()
	return hull_reach()



func duel_ready(within: float) -> bool:
	if is_tank():
		return _reload_t <= within and (crew == null or crew.can_shoot())
	if kind == Kind.BRADLEY or bmp_guns != null:
		return _tow_t <= within and (crew == null or crew.can_shoot())
	return false



func mark_seen(by_team: int, now: float) -> void :
	_seen[by_team] = [global_position, now]



func seen_t(by_team: int) -> float:
	var s = _seen.get(by_team)
	return float(s[1]) if s != null else -1000000000.0



func seen_at(by_team: int) -> Vector3:
	var s = _seen.get(by_team)
	return s[0] if s != null else global_position






var fired_at: = -1000000000.0



func _reveal() -> void :
	if game == null:
		return
	var now_v = game.get("sim_time")
	var now: float = float(now_v) if now_v != null else float(SimClock.ms()) * 0.001
	fired_at = now
	var n: = 2
	var c = game.get("cfg")
	if c != null:
		n = maxi(int(c.teams), 2)
	for t in n:
		if t != team:
			mark_seen(t, now)




func _hull_fire_dir(from: Vector3, h: Vehicle) -> Vector3:
	var aim: Vector3 = h.global_position + Vector3.UP * aim_height(h)
	var grade: float = float(Veterancy.GUN_AIM_MUL[crew_grade])
	var vel: = h.velocity
	vel.y = 0.0

	var est: = vel * (1.0 + randfn(0.0, LEAD_ERROR * grade))
	var t: = from.distance_to(aim) / Shell.SPEED
	var lead: = aim + est * t
	t = from.distance_to(lead) / Shell.SPEED
	lead = aim + est * t
	lead.y += 0.5 * Shell.GRAVITY * t * t
	var dir: = (lead - from).normalized()
	var sigma: = GUN_SPREAD * grade
	var own: = velocity
	own.y = 0.0
	if own.length() > 0.6:
		sigma += GUN_SPREAD_MOVING
	if _bracket_on != h or _bracket_at.distance_to(h.global_position) > BRACKET_LOST:
		_bracket_on = h
		_bracket_n = 0
		sigma *= FIRST_ROUND
	else:
		_bracket_n += 1
		sigma *= maxf(BRACKET_FLOOR, pow(BRACKET, float(_bracket_n)))
	_bracket_at = h.global_position
	var right: = dir.cross(Vector3.UP)
	if right.length_squared() < 0.0001:
		return dir
	right = right.normalized()
	var up: = right.cross(dir).normalized()
	return (dir + right * randfn(0.0, sigma) + up * randfn(0.0, sigma)).normalized()





func _structure_aim(sight: Vector3, delta: float) -> Vector3:
	_struct_cd -= delta
	if _struct_cd <= 0.0:
		_struct_cd = _hull_dt(STRUCT_PICK_EVERY)
		_auto_struct = StructureDamage.nearest(game, global_position, team, 
			weapon_range(), is_tank())
	if _auto_struct == null or not _auto_struct.standing():
		return Vector3.INF
	var at: Vector3 = _auto_struct.aim_point(sight)
	var d: = global_position.distance_to(at)
	if d > weapon_range() or d < _min_range():
		return Vector3.INF
	return at if _sees_point(sight, at) else Vector3.INF








func _pick_hull(sight: Vector3) -> Vehicle:
	if game == null:
		return null
	var reach: = hull_reach()
	var floor_d: = HULL_GUNNERY.hull_floor(self)
	var here: = global_position
	var ranked: Array[Vehicle] = []
	var scores: Array[float] = []
	for v: Vehicle in game.vehicles:
		if v == self or not is_instance_valid(v) or v.dead or v.team == team\
		or v.heli != null:
			continue
		var d: = here.distance_to(v.global_position)

		if d > reach:
			if d > ANSWER_REACH.of(self, v, reach):
				continue
			if not TickCrew.phase or TickCrew.tally(&"AnswerReach.answers"):
				ANSWER_REACH.answers += 1
		if d < floor_d:
			continue

		if Surrender.holds_fire(game, team, v.global_position, SHELL_BLAST + 2.0):
			continue
		var s: = _hull_threat(v) + clampf(1.0 - d / reach, 0.0, 1.0)
		var at: = scores.size()
		while at > 0 and s > scores[at - 1]:
			at -= 1
		scores.insert(at, s)
		ranked.insert(at, v)
	for i in mini(ranked.size(), HULL_PICK_RAYS):
		if _hull_aim_at(sight, ranked[i]) != Vector3.INF:
			return ranked[i]
	return null







func _hull_threat(v: Vehicle) -> float:
	var s: = 1.0
	if v.is_tank():
		s = 10.0
		if v.attack_hull == self or v._auto_hull == self:
			s += 3.0
	elif v.is_ifv():
		s = 7.0
	elif v.is_apc():
		s = 6.5
	elif v.is_battery():
		s = 6.0
	elif v.is_utility() or ROLE[v.kind] == Kind.TECHNICAL:
		s = 4.0



	if v.armour_multiplier(global_position) > FACE_FRONT:
		s += 2.5
	return s + (1.0 - clampf(v.hp / maxf(v.max_hp(), 1.0), 0.0, 1.0))










func _sees_point(from: Vector3, at: Vector3, hull: Vehicle = null) -> bool:
	var space: = get_world_3d().direct_space_state
	_ray_query.from = from
	_ray_query.to = at
	_ray_query.collision_mask = Soldier.LAYER_WORLD
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true
	_ray_query.exclude = _ray_exclude
	var hit: = space.intersect_ray(_ray_query)
	if hit.is_empty():
		return true
	var col = hit.get("collider")



	if hull != null:
		if col == hull:
			return true
	elif col == attack_hull or (_auto_hull != null and col == _auto_hull):
		return true








	if wall_sight_on and hull != null and (hit.get("normal", Vector3.UP) as Vector3).y < 0.6:
		return false
	return Vector3(hit.get("position", at)).distance_to(at) < 3.2









func _pick_target(reach: float = GUN_RANGE) -> Soldier:
	if game == null:
		return null




	var from: Vector3 = _turret.global_position + Vector3.UP * 0.3\
	if _turret != null else global_position + Vector3.UP * 1.8


	var candidates: Array = game.enemies_near_into(team, global_position, 
		reach, _target_candidates)\
		if game.has_method("enemies_near_into")\
		else game.enemies_near(team, global_position, reach)









	_rank_targets(candidates)
	for s: Soldier in _target_ranked:
		if reach < GUN_RANGE and global_position.distance_to(s.global_position) > reach:
			continue

		if Surrender.holds_fire(game, team, s.global_position, SHELL_BLAST + 2.0):
			continue


		if HULL_GUNNERY.sees(self, from, s) and not HULL_GUNNERY.near_friend_of(self, from, s):
			return s
	return null







func _rank_targets(candidates: Array) -> void :




























	var n: = candidates.size()
	_target_pos.resize(n)
	_target_cluster.resize(n)
	for i in n:
		var c: Soldier = candidates[i]
		_target_cluster[i] = 0







		_target_pos[i] = c.global_position if not (c.dead or c.team == team or c.below
			or c.hidden_from(global_position))\
			else Vector3(INF, INF, INF)
	var blast_sq: = SHELL_BLAST * SHELL_BLAST
	for i in n:
		var pi: = _target_pos[i]
		if is_inf(pi.x):
			continue
		for j in range(i + 1, n):
			var pj: = _target_pos[j]
			if is_inf(pj.x):
				continue
			if pi.distance_squared_to(pj) < blast_sq:
				_target_cluster[i] += 1
				_target_cluster[j] += 1

	_target_ranked.clear()
	_target_scores.clear()
	var ranked: Array[Soldier] = _target_ranked
	var scores: Array[float] = _target_scores
	var here: = global_position

	var men_cells: Dictionary = HULL_AND_MEN.cells(game, team)
	for i in n:
		var s: Soldier = candidates[i]
		if s.dead or s.downed or s.surrendered or s.team == team or s.below\
		or s.hidden_from(here):
			continue
		var d: = here.distance_to(s.global_position)
		if d > GUN_RANGE or d < _turret_min_range():
			continue
		var score: = 1.0 + float(_target_cluster[i])


		score += clampf(1.0 - d / GUN_RANGE, 0.0, 1.0)

		score += KILLER_FIRST.weight(s, d)

		if not men_cells.is_empty() and HULL_AND_MEN.in_cells(men_cells, s.global_position):
			score += HULL_AND_MEN.MEN_GUN
		var rank: = scores.size()
		while rank > 0 and score > scores[rank - 1]:
			rank -= 1
		scores.insert(rank, score)
		ranked.insert(rank, s)


func _can_see(from: Vector3, who: Soldier) -> bool:

	if NightSight.k < 1.0 and not NightSight.hull_sees(self, from, who):
		return false
	var space: = get_world_3d().direct_space_state
	_ray_query.from = from
	_ray_query.to = who.chest_position()
	_ray_query.collision_mask = Soldier.LAYER_WORLD
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true
	_ray_query.exclude = _ray_exclude
	return space.intersect_ray(_ray_query).is_empty()


















const GUN_SMOKE_PUFFS: = 11
const GUN_SMOKE_SIZE: = 4.6
const GUN_SMOKE_SPEED: = 17.0






const PLUME_SCALE: = 1.0












const MG_SMOKE_EVERY: = 4
const MG_SMOKE_PUFFS: = 2
const MG_SMOKE_SIZE: = 0.75
const MG_SMOKE_SPEED: = 7.0



const VIEW_UP: = 0.42











func view_eye() -> Vector3:








	var box: Vector3 = HULL[kind]
	var y: float = global_position.y + box.y + VIEW_UP
	if _turret != null and is_instance_valid(_turret):
		var t: Vector3 = _turret.global_position
		return Vector3(t.x, y, t.z)
	return Vector3(global_position.x, y, global_position.z)





func view_look() -> Vector3:
	var from: = view_eye()
	if _forced_aim != Vector3.INF:
		return _forced_aim
	if _target != null and is_instance_valid(_target):
		return _target.chest_position()
	if apc_gun != null and _mg != null and apc_gun.hull != null and is_instance_valid(apc_gun.hull):
		return apc_gun.hull.global_position + Vector3.UP * 0.9
	if (is_ifv() or is_apc() or is_mrap()) and _mg != null:
		if _ifv_hull != null and is_instance_valid(_ifv_hull):
			return _ifv_hull.global_position + Vector3.UP * 0.9
		if _mg_target != null and is_instance_valid(_mg_target):
			return _mg_target.chest_position()
		return from - _mg.global_transform.basis.z * 60.0
	if _turret != null and is_instance_valid(_turret):
		return from - _turret.global_transform.basis.z * 60.0
	return from - global_transform.basis.z * 60.0











func _kick_turret() -> void :
	_turret.position = _turret_rest_pos + _turret.basis.z.normalized()\
	* (_recoil * (gun_lay.kick() if gun_lay != null else 0.28))
	if gun_lay != null:
		gun_lay.pose()




























func shake_coat(amount: float, at: = Vector3.INF, gun: = false) -> void :

	if foliage != null:
		foliage.shake(at if at != Vector3.INF else global_position
			- global_transform.basis.z * (HULL[kind].z * 0.6) + Vector3.UP, amount, gun)
	if skin_meshes.is_empty() or not VehicleSkin.coat_on:
		return
	var had: = _coat_loss
	_coat_loss = minf(1.0, _coat_loss + amount * (1.0 - _coat_loss))
	_coat_sent = _coat_loss
	if at == Vector3.INF:
		at = global_position - global_transform.basis.z * (HULL[kind].z * 0.6) + Vector3.UP



	var blast: = at
	var box: Vector3 = HULL[kind]
	var hp: Vector3 = global_transform.affine_inverse() * at
	hp.x = clampf(hp.x, -0.5 * box.x, 0.5 * box.x)
	hp.z = clampf(hp.z, -0.5 * box.z, 0.5 * box.z)
	at = global_transform * hp
	var now: = SimClock.ms() * 0.001
	var unit: = _model_k
	if Quality.is_compat():



		var lp: Vector3 = global_transform.affine_inverse() * at
		for m in skin_mats:
			m.set_shader_parameter(&"coat_loss", _coat_loss)
			m.set_shader_parameter(&"coat_shake", Vector4(now, had, lp.x * unit, lp.z * unit))
	else:
		for mi in skin_meshes:
			if not is_instance_valid(mi):
				continue
			var lp: Vector3 = mi.global_transform.affine_inverse() * at
			mi.set_instance_shader_parameter(&"coat_loss", _coat_loss)
			mi.set_instance_shader_parameter(&"coat_shake", Vector4(now, had, lp.x * unit, lp.z * unit))
	if game != null and game.has_method("spawn_shake_off"):
		game.spawn_shake_off(self, amount, had, at, gun, blast)






func _tick_coat(delta: float) -> void :
	if _shake_t >= 0.0 and game != null and game.has_method("tick_shake_off"):
		game.tick_shake_off(self, delta)
	if _coat_loss <= 0.0:
		return
	_coat_loss = maxf(0.0, _coat_loss - delta * VehicleSkin.RECOVER)
	if absf(_coat_loss - _coat_sent) >= 0.02 or _coat_loss == 0.0:
		_coat_sent = _coat_loss
		VehicleSkin.set_param(self, &"coat_loss", _coat_loss)


func _tick_gear(delta: float) -> void :
	if _gear == null or delta <= 0.0 or not gear_on:
		return
	var pos: = global_position
	var yaw: = global_rotation.y
	if not _gear_primed:
		_gear_primed = true
		_gear_pos = pos
		_gear_yaw = yaw
		return
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	var moved: = Vector3(pos.x - _gear_pos.x, 0.0, pos.z - _gear_pos.z)
	var cap: float = TOP_SPEED[kind] * 2.0


	var v: = clampf(moved.dot(fwd.normalized()) / delta, - cap, cap)
	var w: = clampf(wrapf(yaw - _gear_yaw, - PI, PI) / delta, -3.0, 3.0)
	_gear_pos = pos
	_gear_yaw = yaw
	var half: float = TRACK_GAUGE_F[kind] * HULL[kind].x * 0.5





	var inv_k: = 1.0 / _model_k

	var vl: = (v - w * half) * inv_k
	var vr: = (v + w * half) * inv_k
	_travel_l += vl * delta
	_travel_r += vr * delta
	var clock: = SimClock.ms() * 0.001
	var m: = Vector4(_travel_l - vl * clock, _travel_r - vr * clock, vl, vr)
	if m != _gear_sent:
		_gear_sent = m
		_gear.set_instance_shader_parameter(&"gear_motion", m)


	if _steer_base > 0.0:
		var lock: = clampf(atan2(_steer_base * w, maxf(absf(v), 0.7)), - STEER_MAX, STEER_MAX)\
		* (-1.0 if v < -0.2 else 1.0)
		_steer = move_toward(_steer, - lock, STEER_RATE * delta)
		if absf(_steer - _steer_sent) > 0.004:
			_steer_sent = _steer
			_gear.set_instance_shader_parameter(&"gear_steer", _steer)







const STEER_BASE: = {Kind.TECHNICAL: 3.55, Kind.STRYKER: 3.32, Kind.BTR: 3.74, Kind.KOZAK: 3.5, Kind.MAXXPRO: 3.8, 
	Kind.JEEP: 2.67}
const STEER_MAX: = deg_to_rad(32.0)
const STEER_RATE: = deg_to_rad(70.0)
var _steer_base: = 0.0
var _steer: = 0.0
var _steer_sent: = 0.0





func ride_xf() -> Transform3D:
	if _ride_body != null and is_instance_valid(_ride_body):
		return _ride_body.global_transform.orthonormalized()
	return global_transform




























func _tick_ride(delta: float) -> void :
	if _ride_body == null or not ride_on or delta <= 0.0:
		return
	var tank: = not _rs.is_empty()
	var xf: = global_transform
	var fwd: = - xf.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var pos: = Vector3(xf.origin.x, 0.0, xf.origin.z)
	var moved: = pos - _ride_pos
	var cap: float = TOP_SPEED[kind] * 1.5
	if not _ride_primed or moved.length() > cap * 2.0 * delta:

		_ride_primed = true
		_ride_pos = pos
		_ride_fwd = fwd
		_ride_v = 0.0
		return
	var v: = clampf(moved.dot(fwd) / delta, - cap, cap)
	var turn: = clampf(atan2(_ride_fwd.cross(fwd).y, _ride_fwd.dot(fwd)) / delta, 
		-3.0, 3.0)
	var accel: = clampf((v - _ride_v) / delta, -9.0, 9.0)
	_ride_pos = pos
	_ride_fwd = fwd
	_ride_v = v


	_ride_a = lerpf(_ride_a, accel, minf(1.0, delta / 0.1))
	var full: float = float(_rs[&"full"]) if tank else RIDE_FULL_SPEED
	var s: = clampf(absf(v) / full, 0.0, 1.0)
	s = s * s * (3.0 - 2.0 * s)
	if _ride_still and s == 0.0 and absf(_ride_a) < 0.01:
		return
	_ride_still = false
	var u: = Vector3.ZERO
	if s > 0.0:
		var side: = xf.basis.x
		side.y = 0.0
		if tank:
			u = _tank_road(pos, fwd, side.normalized()) * s
		else:
			side = side.normalized() * _ride_half
			var f0: = pos - fwd * float(_ride_axles[0])
			var m0: = pos - fwd * float(_ride_axles[1])
			var r0: = pos - fwd * float(_ride_axles[2])
			var fl: = ride_road_at(f0.x - side.x, f0.z - side.z)
			var fr: = ride_road_at(f0.x + side.x, f0.z + side.z)
			var bl: = 0.5 * (ride_road_at(m0.x - side.x, m0.z - side.z)
				+ ride_road_at(r0.x - side.x, r0.z - side.z))
			var br: = 0.5 * (ride_road_at(m0.x + side.x, m0.z + side.z)
				+ ride_road_at(r0.x + side.x, r0.z + side.z))
			var front: = 0.5 * (fl + fr)
			var rear: = 0.5 * (bl + br)
			u = Vector3(0.5 * (front + rear), (front - rear) / _ride_base, 
				((fr + br) - (fl + bl)) * 0.25 / _ride_half) * s




	var pitch_k: float = float(_rs[&"squat"]) if tank else RIDE_SQUAT
	if tank and _rs.has(&"dive") and _ride_a * v < 0.0:
		pitch_k = float(_rs[&"dive"])
	u.y += pitch_k * _ride_a
	u.z -= (float(_rs[&"lean"]) if tank else RIDE_LEAN) * v * turn
	var ud: = (u - _ride_u) / delta
	_ride_u = u
	var w: Vector3 = ((_rs[&"hz"] as Vector3) if tank else RIDE_HZ) * TAU
	var zeta: Vector3 = (_rs[&"zeta"] as Vector3) if tank else RIDE_ZETA
	var lim: Vector3 = (_rs[&"max"] as Vector3) if tank else RIDE_MAX
	var acc: = w * w * (u - _ride_x) + 2.0 * zeta * w * (ud - _ride_xd)
	_ride_xd += acc * delta
	_ride_x = (_ride_x + _ride_xd * delta).clamp( - lim, lim)
	if s == 0.0 and absf(_ride_a) < 0.01 and _ride_x.length_squared() < 1e-09\
	and _ride_xd.length_squared() < 1e-08:
		_still_ride()
		return


	var pb: = Basis(Vector3.RIGHT, _ride_x.y)
	var rb: = Basis(Vector3.BACK, _ride_x.z)
	var pivot: Vector3 = (_rs[&"pivot"] as Vector3) if tank else _ride_pivot
	var rc: = Vector3(0.0, float(_rs[&"roll_y"]) if tank else _ride_roll_y, 0.0)
	var o: = pivot + Vector3(0.0, _ride_x.x, 0.0) - pb * pivot\
	+ pb * (rc - rb * rc)

	_ride_body.transform = Transform3D(pb * rb, o / _ride_k)






func _tank_road(pos: Vector3, fwd: Vector3, side: Vector3) -> Vector3:
	var axles: Array = _rs[&"axles"]
	var half: float = _rs[&"half"]
	var gain: float = _rs[&"road"]
	var n: = axles.size()
	var sz: = 0.0
	var szz: = 0.0
	for z in axles:
		sz += float(z)
		szz += float(z) * float(z)
	var det: = float(n) * szz - sz * sz
	var mean: = [0.0, 0.0]
	var slope: = [0.0, 0.0]
	for k in 2:
		var sgn: = -1.0 if k == 0 else 1.0
		var sh: = 0.0
		var szh: = 0.0
		for z in axles:
			var at: = pos - fwd * float(z) + side * (half * sgn)
			var h: = ride_road_at(at.x, at.z) * gain
			sh += h
			szh += float(z) * h
		mean[k] = sh / float(n)

		slope[k] = (float(n) * szh - sz * sh) / det if absf(det) > 1e-06 else 0.0
	var heave: = 0.5 * (float(mean[0]) + float(mean[1]))
	var pitch: = -0.5 * (float(slope[0]) + float(slope[1]))



	var roll: = (float(mean[1]) - float(mean[0])) * 0.5 / half * TANK_ROLL_SHARE
	return Vector3(heave, pitch, roll)










static func ride_road_at(x: float, z: float) -> float:
	if _ride_noise == null:
		_ride_noise = FastNoiseLite.new()
		_ride_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_ride_noise.seed = 4320
		_ride_noise.frequency = RIDE_ROUGH_FREQ
		_ride_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
		_ride_noise.fractal_octaves = 2
		_ride_noise.fractal_lacunarity = 2.7
		_ride_noise.fractal_gain = 0.45
	var h: = _ride_noise.get_noise_2d(x, z) * RIDE_ROUGH
	var cx: = floori(x / RIDE_POT_CELL)
	var cz: = floori(z / RIDE_POT_CELL)
	var bits: = hash(Vector2i(cx, cz))
	if float(bits & 255) >= RIDE_POT_CHANCE * 256.0:
		return h
	var r: = lerpf(RIDE_POT_RADIUS.x, RIDE_POT_RADIUS.y, float((bits >> 8) & 63) / 63.0)
	var depth: = - lerpf(RIDE_POT_DEPTH.x, RIDE_POT_DEPTH.y, 
		float((bits >> 26) & 15) / 15.0)
	if ((bits >> 30) & 3) == 0:

		r *= 0.6
		depth *= -0.6
	var room: = RIDE_POT_CELL - 2.0 * r
	var px: = float(cx) * RIDE_POT_CELL + r + room * float((bits >> 14) & 63) / 63.0
	var pz: = float(cz) * RIDE_POT_CELL + r + room * float((bits >> 20) & 63) / 63.0
	var d2: = ((x - px) * (x - px) + (z - pz) * (z - pz)) / (r * r)
	if d2 >= 1.0:
		return h
	var q: = clampf((1.0 - sqrt(d2)) * 3.0, 0.0, 1.0)
	return h + depth * q * q * (3.0 - 2.0 * q)




func _still_ride() -> void :
	_ride_x = Vector3.ZERO
	_ride_xd = Vector3.ZERO
	_ride_u = Vector3.ZERO
	_ride_a = 0.0
	_ride_still = true
	if _ride_body != null and is_instance_valid(_ride_body):
		_ride_body.transform = Transform3D.IDENTITY







func _fire_lift_kick() -> void :
	if _lift_spec.is_empty() or _lift_model == null or dead:
		return
	var d: = Vector3( - sin(_turret_yaw), 0.0, - cos(_turret_yaw))
	var foot: Vector2 = _lift_spec[&"foot"]
	var half: float = (float(TRACK_GAUGE_F[kind]) + float(TRACK_WIDTH_F[kind]))\
	* 0.5 * HULL[kind].x


	var back: = - half * absf(d.x) + (foot.x * d.z if d.z > 0.0 else foot.y * d.z)
	var lift: float = _lift_spec[&"lift"]
	var fall: float = _lift_spec[&"fall"]



	if not _lift_live or _lift_a <= 0.0:
		_lift_dir = d
		_lift_pivot = d * back
	_lift_w = sqrt(2.0 * fall * maxf(lift - _lift_a, 0.0))
	_lift_landed = false
	_lift_live = true
	lift_peak = 0.0
	fire_lifts += 1


	if not _rs.is_empty() and _ride_body != null:
		var w: float = (_rs[&"hz"] as Vector3).y * TAU
		var z: float = (_rs[&"zeta"] as Vector3).y
		var q: = sqrt(1.0 - z * z)
		var v: float = float(_lift_spec[&"rock"]) * w / exp( - z / q * atan2(q, z))
		_ride_xd.y += v * - d.z
		_ride_xd.z += v * d.x * LIFT_ROLL
		_ride_still = false





func _tick_fire_lift(delta: float) -> void :
	if not _lift_live or delta <= 0.0:
		return
	if _lift_model == null or not is_instance_valid(_lift_model):
		_lift_live = false
		return
	var fall: float = _lift_spec[&"fall"]
	_lift_a += _lift_w * delta - 0.5 * fall * delta * delta
	_lift_w -= fall * delta
	lift_peak = maxf(lift_peak, _lift_a)
	if _lift_a <= 0.0:
		_lift_a = 0.0
		var hit: = - _lift_w
		if not _lift_landed:
			_lift_landed = true
			_lift_slam(hit)
		_lift_w = hit * float(_lift_spec[&"bounce"])
		if _lift_w < LIFT_REST_W:
			_still_lift()
			return
	var axis: = _lift_dir.cross(Vector3.UP).normalized()
	var r: = Basis(axis, _lift_a)
	var lift: float = _lift_spec[&"lift"]
	var off: = - _lift_dir * (float(_lift_spec[&"shove"]) * clampf(_lift_a / lift, 0.0, 1.0))


	_lift_model.transform = _pose_xf\
	* Transform3D(r, _lift_pivot - r * _lift_pivot + off) * _lift_rest





func _lift_slam(speed: float) -> void :
	if game == null or not game.has_method("spawn_dust") or fog_hid():
		return
	var v0: = sqrt(2.0 * float(_lift_spec[&"fall"]) * float(_lift_spec[&"lift"]))
	var k: = clampf(speed / maxf(v0, 0.001), 0.0, 1.0)
	if k < 0.2:
		return
	var foot: Vector2 = _lift_spec[&"foot"]
	var g: float = float(TRACK_GAUGE_F[kind]) * 0.5 * HULL[kind].x


	var corners: = [Vector3( - g, 0.0, foot.x), Vector3(g, 0.0, foot.x), 
		Vector3( - g, 0.0, foot.y), Vector3(g, 0.0, foot.y)]
	corners.sort_custom( func(a: Vector3, b: Vector3) -> bool:
		return a.dot(_lift_dir) > b.dot(_lift_dir))


	var tinted: bool = game.has_method("ground_dust_tint")
	var out: Vector3 = global_transform.basis * _lift_dir
	for c in [corners[0], corners[1]]:
		var at: Vector3 = global_transform * (c as Vector3)
		at.y = global_position.y + 0.12
		var n: = int(round(3.0 + 3.0 * k))
		if tinted:
			game.spawn_dust(at, out, n, 1.1 + 0.9 * k, 1.6, game.call("ground_dust_tint"))
		else:
			game.spawn_dust(at, out, n, 1.1 + 0.9 * k, 1.6)
	lift_slams += 1



func _still_lift() -> void :
	_lift_live = false
	_lift_a = 0.0
	_lift_w = 0.0
	if _lift_model != null and is_instance_valid(_lift_model):
		_lift_model.transform = _pose_xf * _lift_rest


func _muzzle_point() -> Vector3:
	if _muzzle != null:
		return _muzzle.global_position
	if (is_ifv() or is_apc() or is_mrap()) and _mg_muzzle != null:
		return _mg_muzzle.global_position
	if _turret != null:
		return _turret.global_position - _turret.global_transform.basis.z * 3.0
	return global_position + Vector3.UP * 1.6


func _fire() -> void :
	if hull_direct != null and hull_direct.shell_at != Vector3.INF:
		HullDirect.shells += 1
	if hull_ammo != null:
		hull_ammo.spent_main()
	_reload_t = RELOAD * float(Veterancy.GUN_RELOAD_MUL[crew_grade])
	_laid_t = 0.0
	_recoil = 1.0
	var from: = _muzzle_point()
	var dir: = gun_lay.bore() if gun_lay != null else - _turret.global_transform.basis.z
	var on_hull: = _laid_hull() if _forced_aim != Vector3.INF else null
	if on_hull != null:


		dir = _hull_fire_dir(from, on_hull)
	elif _forced_aim != Vector3.INF:
		var ah: Vector3 = _forced_aim - from
		if ah.length_squared() > 0.01:
			dir = ah.normalized()
	var fuse: = 0.0
	if on_hull == null and _forced_aim == Vector3.INF and _target != null\
	and is_instance_valid(_target):


		var aim: Vector3 = HULL_GUNNERY.aim(self, from, _target) - from
		if aim.length_squared() > 0.01:
			dir = aim.normalized()
		fuse = HULL_GUNNERY.fuse(self, from, _target)
	if on_hull != null:
		ArmourTactics.note_shot(self, on_hull, from.distance_to(on_hull.global_position))
	var shell: = Shell.new()
	shell.fuse_after = fuse
	game.add_child(shell)
	shell.launch(game, self, team, from, dir)
	game.shells_fired += 1
	if on_hull != null:
		HULL_GUNNERY.point_blank(shell, on_hull, from)


	_reveal()
	if tactics != null:
		tactics.on_fired()
	game.gun_flash(from, dir, 2.4)
	game.flash_light(from, Color(1.0, 0.78, 0.42), 9.0)








	var blast: bool = game.has_method("spawn_muzzle_blast") and game.spawn_muzzle_blast(from, dir)
	if blast:


		game.skip_gun_smoke(GUN_SMOKE_PUFFS)
	else:
		game.spawn_gun_smoke(from, dir, GUN_SMOKE_PUFFS, GUN_SMOKE_SIZE, 
			GUN_SMOKE_SPEED)






	if game.has_method("spawn_turret_plume"):
		game.spawn_turret_plume(from, dir, PLUME_SCALE, not blast)

	game.on_sound(null, from, Game.Sfx.TANK_GUN)

	shake_coat(VehicleSkin.SHAKE_FIRE, from, true)

	_fire_lift_kick()

















func _mg_tick(delta: float) -> void :
	if _mg == null or game == null:
		return
	_mg_cd = maxf(0.0, _mg_cd - delta)
	_mg_flash = maxf(0.0, _mg_flash - delta * 14.0)
	_mg_reload = maxf(0.0, _mg_reload - delta)
	if _technical_feed != null:
		_technical_feed.rotation.z = sin(float(_mg_rounds) * 1.7) * _mg_flash * 0.035
	if _technical_eject != null and (_mg_left <= 0 or _mg_cd > _mg_iv * 1.6):
		_technical_eject.emitting = false
	if _mg_belt <= 0 and _mg_reload <= 0.0:
		_mg_belt = hull_ammo.refill(_mg_belt_capacity()) if hull_ammo != null\
		else _mg_belt_capacity()
		_mg_left = 0
		if _mg_belt > 0:
			game.on_sound(null, global_position, Game.Sfx.RELOAD)





	var sight: = _mg.global_position + Vector3.UP * 0.55
	_mg_hold -= delta



	var on_air: = _mg_air_acquire(sight, delta)


	var on_ugv: Vehicle = SoldierBrain.UGV_FIRE.mg_target(self, sight, delta)\
	if not on_air and ( not UGV_HULL.live.is_empty() or mg_ugv != null) else null







	if not is_instance_valid(_mg_target):
		_mg_target = null
	if not is_instance_valid(attack_man):
		attack_man = null
	var forced: bool = not on_air and on_ugv == null and _mg_man_in_envelope(attack_man)\
	and _can_see(sight, attack_man)
	if forced:
		_mg_target = attack_man
	var keep: bool = _mg_man_in_envelope(_mg_target)\
	and _can_see(sight, _mg_target)






	if on_air or on_ugv != null:
		pass
	elif attacking() and not forced:
		_mg_target = null


		if apc_gun == null or attack_hull == null:
			_mg_left = 0
	elif not forced and ( not keep or _mg_hold <= 0.0):
		_mg_hold = _mg_hold_s
		_mg_target = _mg_pick(sight)
		if not keep:
			_mg_left = 0




	var want: = _mg_yaw
	var want_pitch: = 0.0
	var aim: = Vector3.INF

	var on_hull: Vehicle = apc_gun.hull_target(sight, delta) if apc_gun != null and not on_air\
	and (_mg_target == null or not is_instance_valid(_mg_target)) else null

	if on_ugv != null:
		on_hull = on_ugv
	if on_air:
		aim = _mg_air.air_centre()
	elif on_ugv != null:
		aim = on_ugv.global_position + Vector3.UP * UGV_HULL.AIM_Y
	elif zu != null and hull_direct != null and hull_direct.shell_at != Vector3.INF:

		aim = hull_direct.shell_at + Vector3.UP * 0.5
	elif _mg_target != null and is_instance_valid(_mg_target):
		aim = _mg_target.chest_position()
	elif on_hull != null:
		aim = on_hull.global_position + Vector3.UP * 1.1
	if aim != Vector3.INF:
		var to: Vector3 = aim - _mg.global_position
		var flat: = Vector3(to.x, 0.0, to.z)
		if flat.length_squared() > 0.01:
			want = wrapf(atan2( - to.x, - to.z) - global_rotation.y, - PI, PI)



			if on_air:


				var local: Vector3 = global_transform.basis.inverse() * to
				want_pitch = clampf(atan2(local.y, Vector2(local.x, local.z).length()), 
					float(apc_gun.spec["lo"]) if apc_gun != null else TECH_MG_MIN_ELEV, 
					float(apc_gun.spec["hi"]) if apc_gun != null else TECH_MG_MAX_ELEV)
			elif hatch != null and _mg_barrel != null:

				var lm: Vector3 = global_transform.basis.inverse()\
				* (aim - _mg_barrel.global_position)
				want_pitch = clampf(atan2(lm.y, Vector2(lm.x, lm.z).length()), 
					APC_MG_MIN_ELEV, APC_MG_MAX_ELEV)
			elif apc_gun != null and _mg_barrel != null:

				var la: Vector3 = global_transform.basis.inverse()\
				* (aim - _mg_barrel.global_position)
				want_pitch = clampf(atan2(la.y, Vector2(la.x, la.z).length()), 
					float(apc_gun.spec["lo"]), float(apc_gun.spec["hi"]))


	if zu != null:
		want_pitch = zu.want_pitch(aim)
	var err: = wrapf(want - _mg_yaw, - PI, PI)
	var step: float = _mg_trav * delta


	if hatch != null:
		step *= hatch.traverse()
	if zu != null:


		_mg_yaw = wrapf(_mg_yaw + zu.hold_at_cab(_mg_yaw, zu.slew_yaw(err, _mg_trav, delta), _mg_pitch), - PI, PI)
	else:
		_mg_yaw = wrapf(_mg_yaw + clampf(err, - step, step), - PI, PI)
	_mg.rotation.y = _mg_yaw
	var perr: = 0.0
	if _mg_barrel != null:
		_mg_barrel.position.z = _mg_barrel_rest_z + _mg_flash * _mg_kick
		if zu != null:

			want_pitch = maxf(want_pitch, maxf(ZU.floor_at(_mg_yaw), 
				ZU.floor_at(_mg_yaw + clampf(err, - ZU.CAB_LOOK, ZU.CAB_LOOK))))
			perr = want_pitch - _mg_pitch
			_mg_pitch += zu.slew_pitch(perr, delta)
			_mg_barrel.rotation.x = _mg_pitch
		elif ROLE[kind] == Kind.TECHNICAL and hatch == null:
			perr = want_pitch - _mg_pitch
			var pstep: = TECH_MG_ELEVATE * delta
			_mg_pitch += clampf(perr, - pstep, pstep)
			_mg_barrel.rotation.x = _mg_pitch
		elif hatch != null:
			perr = want_pitch - _mg_pitch
			var pstep_a: = APC_MG_ELEVATE * delta * hatch.traverse()
			_mg_pitch += clampf(want_pitch - _mg_pitch, - pstep_a, pstep_a)
			_mg_barrel.rotation.x = _mg_pitch
		elif apc_gun != null:
			perr = want_pitch - _mg_pitch
			var pstep_g: float = float(apc_gun.spec["elevate"]) * delta
			_mg_pitch += clampf(perr, - pstep_g, pstep_g)
			_mg_barrel.rotation.x = _mg_pitch
	_update_technical_gunner()

	if apc_gun != null:
		apc_gun.tick(delta, absf(err) <= _mg_lay_e and absf(perr) <= _mg_lay_e)

	if on_air:

		if absf(err) > TECH_MG_LAY or absf(perr) > TECH_MG_LAY\
		or _mg_belt <= 0 or _mg_cd > 0.0:
			return

		if hatch != null:
			mg_wild = hatch.wild()
			if not hatch.may_fire():
				return
	else:
		if on_hull == null and not _mg_man_in_envelope(_mg_target):
			_mg_left = 0
			return
		if absf(err) > _mg_lay_e or _mg_belt <= 0 or _mg_cd > 0.0:
			return

		if apc_gun != null and (absf(perr) > _mg_lay_e or (_mg_left <= 0 and not apc_gun.may_heavy())):
			return


		if hatch != null:
			mg_wild = hatch.wild()
			if not hatch.may_fire():
				return

	if _mg_left <= 0:



		_mg_left = randi_range(_mg_burst_n[0], _mg_burst_n[1])
		_mg_cd = randf_range(_mg_gap_t[0], _mg_gap_t[1])
		if hull_ammo != null:
			_mg_left = hull_ammo.burst(_mg_left)
			_mg_cd = hull_ammo.gap(_mg_cd)
		return
	_mg_fire(on_hull)


func _mg_man_in_envelope(who: Soldier) -> bool:
	if who == null or not is_instance_valid(who) or who.dead or who.downed\
	or who.team == team:
		return false
	var d: = global_position.distance_to(who.global_position)
	return d >= _min_range() and d <= _mg_range()









func _mg_air_acquire(sight: Vector3, delta: float) -> bool:
	if (ROLE[kind] != Kind.TECHNICAL and not is_apc()) or not aa_on:
		_mg_air = null
		return false
	_mg_air_t -= delta
	var was = _mg_air
	if attack_hull != null and is_instance_valid(attack_hull) and attack_hull.heli != null:
		if _mg_air_in_envelope(attack_hull):
			if _mg_air != attack_hull or _mg_air_t <= 0.0:
				_mg_air_t = TECH_AA_LOOK
				_mg_air = attack_hull if _sees_air(sight, attack_hull) else null
		else:
			_mg_air = null
	elif attacking():

		_mg_air = null
	else:
		if not _mg_air_in_envelope(_mg_air):
			_mg_air = null
		if _mg_air_t <= 0.0:
			_mg_air_t = TECH_AA_LOOK
			_mg_air = _mg_pick_air(sight)
	if _mg_air != was:
		_mg_left = 0
	return _mg_air != null





func _mg_air_in_envelope(v) -> bool:
	if not AirTarget.hostile(v, team):
		return false
	var d: = global_position.distance_to((v as Node3D).global_position)
	return d >= _min_range() and d <= TECH_AA_RANGE




func _mg_pick_air(from: Vector3) -> Node3D:
	if game == null or not ("vehicles" in game):
		return null
	var near: Array = []
	for v: Node3D in AirTarget.all(game, team):
		if not _mg_air_in_envelope(v):
			continue
		var d: = global_position.distance_squared_to(v.global_position)
		var i: = 0
		while i < near.size() and d >= float(near[i][0]):
			i += 1
		near.insert(i, [d, v])
	var rays: = 0
	for entry: Array in near:
		if rays >= 2:
			break
		rays += 1
		if _sees_air(from, entry[1]):
			return entry[1]
	return null






func _sees_air(from: Vector3, v) -> bool:
	var space: = get_world_3d().direct_space_state
	_ray_query.from = from
	_ray_query.to = v.air_centre()
	_ray_query.collision_mask = Soldier.LAYER_WORLD
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true
	_ray_query.exclude = _ray_exclude
	var hit: = space.intersect_ray(_ray_query)
	return hit.is_empty() or hit.get("collider") == v





func air_centre() -> Vector3:
	return to_global(Vector3(0.0, HULL[kind].y * 0.5, 0.0))











const AIR_FUSELAGE: = [Vector3(-1.55, 0.0, -9.65), Vector3(1.55, 4.34, 4.2)]
const AIR_WING: = [Vector3(-4.1, 1.55, -2.6), Vector3(4.1, 2.35, 2.6)]
const AIR_BOOM: = [Vector3(-0.75, 1.3, 4.2), Vector3(0.75, 3.3, 9.65)]




func air_boxes() -> Array:
	if heli != null and not heli.air_boxes.is_empty():
		return heli.air_boxes
	return [AIR_FUSELAGE, AIR_WING, AIR_BOOM]





func airframe_strike(from_w: Vector3, at_w: Vector3) -> Vector3:
	if heli == null:
		return at_w
	var inv: = global_transform.affine_inverse()
	var o: Vector3 = inv * from_w
	var d: Vector3 = (inv * at_w) - o
	if d.length_squared() < 1e-06:
		return at_w
	var best: = INF
	for box: Array in air_boxes():
		var t: = _ray_box(o, d, box[0], box[1])
		if t >= 0.0 and t < best:
			best = t
	if best == INF:
		return Vector3.INF
	return global_transform * (o + d * best)





func airframe_distance(p: Vector3) -> float:
	var l: Vector3 = global_transform.affine_inverse() * p
	var best: = INF
	for box: Array in air_boxes():
		var lo: Vector3 = box[0]
		var hi: Vector3 = box[1]
		best = minf(best, l.clamp(lo, hi).distance_to(l))
	return best






func take_warhead(through: float, from: Vector3, by: Node = null) -> void :
	if dead or through <= 0.0 or net_puppet or (SandboxTest.on and SandboxTest.guarded(self)):
		return
	if by != null and is_instance_valid(by):
		hit_by = by
		hit_by_ms = SimClock.ms()
	hp -= through
	if heli != null and hp > 0.0:
		heli.on_hit(through, from)
	if hp > 0.0:
		return
	_knocked_out(from)





static func _ray_box(o: Vector3, d: Vector3, lo: Vector3, hi: Vector3) -> float:
	var tmin: = 0.0
	var tmax: = INF
	for i in 3:
		if absf(d[i]) < 1e-07:
			if o[i] < lo[i] or o[i] > hi[i]:
				return -1.0
			continue
		var t1: float = (lo[i] - o[i]) / d[i]
		var t2: float = (hi[i] - o[i]) / d[i]
		tmin = maxf(tmin, minf(t1, t2))
		tmax = minf(tmax, maxf(t1, t2))
		if tmax < tmin:
			return -1.0
	return tmin















func _mg_pick(from: Vector3) -> Soldier:
	var best: Soldier = null
	var best_score: = 0.0
	var reach: = _mg_range()
	var candidates: Array = game.enemies_near(team, global_position, reach)

	var men_cells: Dictionary = HULL_AND_MEN.cells(game, team)
	for s: Soldier in candidates:

		if s.dead or s.downed or s.surrendered or s.team == team or s.below\
		or s.hidden_from(global_position):
			continue
		var d: = global_position.distance_to(s.global_position)
		if d > reach or d < _min_range():
			continue
		if not _can_see(from, s):
			continue
		var score: = 1.0
		for o: Soldier in candidates:
			if o == s or o.dead or o.downed or o.surrendered or o.team == team or o.below\
			or o.hidden_from(global_position):
				continue
			if o.global_position.distance_to(s.global_position) < _mg_cls.suppress_radius * 1.6:
				score += 0.8

		if s.is_moving():
			score += 1.2
		score += (1.0 - s.suppression) * 0.9
		score += clampf(1.0 - d / reach, 0.0, 1.0) * 0.6

		score += KILLER_FIRST.weight(s, d)

		if not men_cells.is_empty() and HULL_AND_MEN.in_cells(men_cells, s.global_position):
			score += HULL_AND_MEN.MEN_GUN
		if score > best_score:
			best_score = score
			best = s
	return best


func _mg_fire(on_hull: Vehicle = null) -> void :
	_mg_left -= 1
	_mg_belt -= 1
	_mg_rounds += 1
	_mg_cd = _mg_iv
	_mg_flash = 1.0
	if apc_gun != null:
		apc_gun.on_round()
		if _mg_left <= 0:
			apc_gun.burst_done()
	if _technical_eject != null:
		_technical_eject.emitting = true
	if _mg_belt <= 0:
		_mg_reload = _mg_rl

	var origin: = _mg_muzzle.global_position if _mg_muzzle != null\
	else _mg.global_position
	if zu != null:

		origin = zu.muzzle_of(_mg_rounds % 2)
	elif kind == Kind.TECHNICAL and _mg_muzzle != null:


		var side: = -0.13 if _mg_rounds % 2 == 0 else 0.13
		origin = _mg_muzzle.global_transform * Vector3(side, 0.0, 0.0)
	if _mg_air != null and is_instance_valid(_mg_air):


		air_rounds += 1
		if _shoot_mg_at(origin, _mg_air.air_centre(), 2, TECH_AA_RANGE + 12.0):
			air_hits += 1
		return
	if on_hull != null:

		_shoot_mg_at(origin, on_hull.global_position + Vector3.UP
			* (UGV_HULL.AIM_Y if on_hull.kind == Kind.UGV else 1.1), MG_SMOKE_EVERY)
		if on_hull.kind == Kind.UGV:
			SoldierBrain.UGV_FIRE.hull_rounds += 1
		return
	_shoot_mg(origin, _mg_target, 2 if ROLE[kind] == Kind.TECHNICAL else MG_SMOKE_EVERY)





func _shoot_mg(origin: Vector3, who: Soldier, smoke_every: int) -> void :
	_shoot_mg_at(origin, who.chest_position(), smoke_every)







func _shoot_mg_at(origin: Vector3, at: Vector3, smoke_every: int, 
		reach: = Soldier.MUZZLE_RANGE) -> bool:
	var dir: = (at - origin).normalized()



	var spread: float = Soldier.BASE_SPREAD * _mg_cls.spread * mg_wild\
	* (1.0 + absf(_speed) / maxf(TOP_SPEED[kind], 0.01)
		* (float(apc_gun.spec["motion"]) if apc_gun != null else 0.55))
	dir = (dir + Vector3(randfn(0.0, spread), randfn(0.0, spread * 0.7), 
		randfn(0.0, spread))).normalized()

	var to: = origin + dir * reach
	var space: = get_world_3d().direct_space_state
	_ray_query.from = origin
	_ray_query.to = to

	_ray_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER | IndGlass.LAYER
	_ray_query.collide_with_areas = false
	_ray_query.collide_with_bodies = true
	_ray_query.exclude = _ray_exclude
	var res: = space.intersect_ray(_ray_query)
	if not res.is_empty() and res.collider is IndGlass:
		res = (res.collider as IndGlass).round_meets(null, space, _ray_query, res)


	res = Soldier.ROUND_MEET.resolve(space, _ray_query, res, dir)

	var end: = to
	var hit_normal: = - dir
	var victim: Node = null
	var airframe: Vehicle = null
	var did_hit: = res.size() > 0
	if res:
		end = res.position
		hit_normal = res.normal
		var c = res.collider
		if c is Soldier and not c.dead:
			victim = c
		elif c is Vehicle and c.heli != null and not c.dead:

			var on: Vector3 = c.airframe_strike(origin, end)
			if on == Vector3.INF:
				did_hit = false
			else:
				airframe = c
				end = on
		elif c is Vehicle and c.kind == Kind.UGV and not c.dead and c.team != team:

			UGV_HULL.round_hit(c, SoldierBrain.UGV_FIRE.worth(_mg_cls.damage), origin, self)
		elif apc_gun != null and c is Vehicle and not c.dead and c.team != team:

			apc_gun.hull_round(c, origin)


	var bomber: Bomber = null
	if airframe == null and victim == null:
		var bh: = AirTarget.bomber_on_round(game, origin, end, team)
		if not bh.is_empty():
			bomber = bh[0]
			end = bh[1]
			hit_normal = - dir
			did_hit = true
	if victim != null and victim.team != team:
		victim.take_damage(_mg_cls.damage, self)
	if airframe != null and airframe.team != team:
		airframe.take_fire(_mg_cls.air_damage, origin)
	if bomber != null:
		bomber.hit_by = self
		bomber.take_fire(_mg_cls.air_damage, origin)

	game.on_vehicle_shot(team, _mg_cls, origin, end, victim, hit_normal, 
		did_hit, _mg_rounds % maxi(_mg_cls.tracer_every, 1) == 0, 
		airframe != null or bomber != null)


	var plumes: bool = game.has_method("muzzle_blast_ready") and game.muzzle_blast_ready(&"hmg")
	if _mg_rounds % smoke_every == 0 and plumes:
		game.skip_gun_smoke(3 if ROLE[kind] == Kind.TECHNICAL else MG_SMOKE_PUFFS)
	elif _mg_rounds % smoke_every == 0:
		game.spawn_gun_smoke(origin, dir, 
			3 if ROLE[kind] == Kind.TECHNICAL else MG_SMOKE_PUFFS, 
			1.05 if ROLE[kind] == Kind.TECHNICAL else MG_SMOKE_SIZE, 
			9.5 if ROLE[kind] == Kind.TECHNICAL else MG_SMOKE_SPEED)


	game.on_sound(null, origin, Game.Sfx.HULL_HMG if _mg_cls.muzzle_scale >= 2.5
		else Game.Sfx.HULL_MG)
	return airframe != null or bomber != null


func _mg_range() -> float:
	if is_ifv():
		return IFV_RANGE
	return _mg_reach




func _min_range() -> float:
	if is_tank():
		return MIN_RANGE
	if is_ifv():
		return IFV_MIN_RANGE
	return MG_MIN_RANGE





func _build_ifv(mount: Node3D) -> void :
	if mount == null:
		push_warning("%s has no Turret -- re-run tools/bake_armour.gd"
			%KIND_NAME[kind])
		return
	_mg = mount
	_mg_muzzle = mount.get_node_or_null("Muzzle") as Marker3D
	_mg_barrel = null
	_mg_cls = _make_mg_class()
	_mg_belt = IFV_MAG
	_ifv_rest = mount.position

	bmp_guns = BMP_GUNS.make(self, mount)
	if bmp_guns != null:
		_mg_barrel = bmp_guns.gun
		_mg_barrel_rest_z = _mg_barrel.position.z
		_mg_kick = 0.02
		var m30: = _mg_barrel.get_node_or_null("Muzzle") as Marker3D
		if m30 != null:
			_mg_muzzle = m30
		aerials = AerialSway.make(self, mount)














func _ifv_tick(delta: float) -> void :
	if _mg == null or game == null:
		return
	_mg_cd = maxf(0.0, _mg_cd - delta)
	_mg_flash = maxf(0.0, _mg_flash - delta * 8.0)
	_mg_reload = maxf(0.0, _mg_reload - delta)
	_tow_t = maxf(0.0, _tow_t - delta)
	if _mg_belt <= 0 and _mg_reload <= 0.0:
		_mg_belt = hull_ammo.refill(IFV_MAG) if hull_ammo != null else IFV_MAG
		_mg_left = 0
		if _mg_belt > 0:
			game.on_sound(null, global_position, Game.Sfx.RELOAD)

	var sight: = _mg.global_position + Vector3.UP * 0.5
	_mg_hold -= delta
	_pick_cd -= delta
	if attacking():



		_ifv_hull = attack_hull if attack_hull != null\
		and is_instance_valid(attack_hull) and not attack_hull.dead else null
		_mg_target = attack_man if _mg_man_in_envelope(attack_man)\
		and _can_see(sight, attack_man) else null
	else:
		var keep: = (_ifv_hull != null and _ifv_hull_ok(_ifv_hull, sight, 
			IFV_RANGE if not _tow_ready() else maxf(tow_reach(), IFV_RANGE), 0.0))\
			or (_ifv_hull == null and _mg_man_in_envelope(_mg_target)
			and _can_see(sight, _mg_target))
		if ( not keep or _mg_hold <= 0.0) and _pick_cd <= 0.0:
			var was_hull: = _ifv_hull
			var was_man: = _mg_target
			_ifv_retarget(sight)
			_mg_hold = IFV_HOLD


			_pick_cd = 0.0 if _ifv_hull != null or _mg_target != null\
			else PICK_RETRY
			if _ifv_hull != was_hull or _mg_target != was_man:
				_mg_left = 0
				_ifv_laid = 0.0
		elif not keep:
			_ifv_hull = null
			_mg_target = null

	var aim: = Vector3.INF
	var on_struct: = false
	if _ifv_hull != null and is_instance_valid(_ifv_hull):

		aim = _ifv_hull.global_position + Vector3.UP * (UGV_HULL.AIM_Y if _ifv_hull.kind == Kind.UGV else 0.9)
	elif _mg_target != null and is_instance_valid(_mg_target):
		aim = _mg_target.chest_position()
	elif attack_wall is StructureDamage.Target and attack_wall.standing():





		var wat: Vector3 = attack_wall.aim_point(sight)
		if _sees_point(sight, wat):
			aim = wat
			on_struct = true


	var want: = _mg_yaw
	if aim != Vector3.INF:
		var to: = aim - _mg.global_position
		to.y = 0.0
		if to.length_squared() > 0.01:
			want = wrapf(atan2( - to.x, - to.z) - global_rotation.y, - PI, PI)
	var err: = wrapf(want - _mg_yaw, - PI, PI)
	var step: float = IFV_TRAVERSE * delta
	_mg_yaw = wrapf(_mg_yaw + clampf(err, - step, step), - PI, PI)
	_mg.rotation.y = _mg_yaw

	_mg.position = _ifv_rest + _mg.basis.z.normalized() * (_mg_flash * 0.05)

	if bmp_guns != null:
		bmp_guns.tick(delta, aim, err)

	if aim == Vector3.INF or absf(err) > IFV_LAY or (bmp_guns != null and bmp_guns.masked()):
		_ifv_laid = 0.0
		return
	var d: = global_position.distance_to(aim)
	if _ifv_hull != null and _tow_ready() and d >= TOW_MIN_RANGE\
	and d <= tow_reach():


		_ifv_laid += delta
		if _ifv_laid >= TOW_AIM and _sees_hull(_tow_point(), _ifv_hull):
			_fire_tow(aim)
		return
	if d > IFV_RANGE or d < IFV_MIN_RANGE:
		_mg_left = 0
		return
	if _mg_belt <= 0 or _mg_cd > 0.0:
		return
	if _mg_left <= 0:
		_mg_left = randi_range(IFV_BURST[0], IFV_BURST[1])
		_mg_cd = randf_range(IFV_GAP[0], IFV_GAP[1])
		if hull_ammo != null:
			_mg_left = hull_ammo.burst(_mg_left)
			_mg_cd = hull_ammo.gap(_mg_cd)
		return
	_ifv_fire(aim)



	if on_struct:
		(attack_wall as StructureDamage.Target).chip(IFV_STRUCT_CHIP)













const IFV_STRUCT_CHIP: = 4.0


func _ifv_retarget(sight: Vector3) -> void :
	_ifv_hull = null
	_mg_target = null
	if _tow_ready():
		_ifv_hull = _ifv_pick_hull(sight, tow_reach(), TOW_MIN_RANGE)
		if _ifv_hull != null:
			return
	_mg_target = _mg_pick(sight)
	if _mg_target == null:
		_ifv_hull = _ifv_pick_hull(sight, IFV_RANGE, IFV_MIN_RANGE)





func _ifv_pick_hull(sight: Vector3, reach: float, minimum: float) -> Vehicle:
	var best: Vehicle = null
	var best_d: = INF
	for v in game.vehicles:
		if not _ifv_hull_ok(v, sight, reach, minimum):
			continue
		var d: float = global_position.distance_to(v.global_position)
		if v.is_tank():
			d *= 0.6
		if d < best_d:
			best_d = d
			best = v
	return best


func _ifv_hull_ok(v, sight: Vector3, reach: float, minimum: float) -> bool:
	if v == null or not is_instance_valid(v) or v == self:
		return false
	var h: = v as Vehicle

	if h == null or h.dead or h.team == team or h.heli != null:
		return false
	var d: = global_position.distance_to(h.global_position)
	if d > reach or d < minimum:
		return false
	return _sees_hull(sight, h)


func _tow_ready() -> bool:

	return (kind == Kind.BRADLEY or bmp_guns != null) and _tow_t <= 0.0\
	and (hull_ammo == null or hull_ammo.can_tow())


func _tow_point() -> Vector3:
	if bmp_guns != null:
		return bmp_guns.main_point()
	if _mg != null:
		return _mg.global_transform * TOW_SEAT
	return global_position + Vector3.UP * 2.6


func _ifv_fire(at: Vector3) -> void :
	_mg_left -= 1
	_mg_belt -= 1
	_mg_rounds += 1
	_mg_cd = IFV_RATE
	_mg_flash = 1.0
	if _mg_belt <= 0:
		_mg_reload = IFV_RELOAD
	var from: = _mg_muzzle.global_position if _mg_muzzle != null\
	else _mg.global_position + Vector3.UP * 0.5
	var dir: = (at - from).normalized()


	var cone: float = IFV_SPREAD\
	* (1.0 + absf(_speed) / maxf(TOP_SPEED[kind], 0.01) * 0.55)
	var a: = randf() * TAU
	var r: = sqrt(randf()) * cone
	var side: = dir.cross(Vector3.UP)
	if side.length_squared() < 0.001:
		side = Vector3.RIGHT
	side = side.normalized()
	var up: = side.cross(dir).normalized()
	dir = (dir + (side * cos(a) + up * sin(a)) * tan(r)).normalized()

	var sh: = CannonShell.new()

	sh.armour = CannonShell.ARMOUR * CannonShell.ifv_hull_k

	sh.at_air = AirTarget.alive(_ifv_hull)
	game.add_child(sh)
	sh.launch(game, self, team, from, dir)
	game.gun_flash(from, dir, 0.95)





	var blast: bool = VehicleGunSmoke.cannon(self, from, dir) or (game.has_method("spawn_muzzle_blast")\
	and game.spawn_muzzle_blast(from, dir, 0.9 if kind == Kind.BRADLEY else 1.0, &"cannon"))






	if blast:
		game.skip_gun_smoke(7 + (_mg_rounds % 2))
	else:
		game.spawn_gun_smoke(from, dir, 7 + (_mg_rounds % 2), 1.1, 8.5)
	game.on_sound(null, from, Game.Sfx.CANNON, true, -1.0)


	shake_coat(VehicleSkin.SHAKE_FIRE * 0.22, from)


func _fire_tow(at: Vector3) -> void :
	if hull_ammo != null:
		hull_ammo.spent_tow()
	_tow_t = TOW_RELOAD
	_ifv_laid = 0.0
	tows_fired += 1
	var from: = _tow_point()


	var tgt: Vehicle = _ifv_hull if _ifv_hull != null and is_instance_valid(_ifv_hull)\
	else null
	if tgt != null:
		var vel: = tgt.velocity
		vel.y = 0.0
		var t: = Rocket.flight_time(from.distance_to(at))
		at += vel * (1.0 + randfn(0.0, LEAD_ERROR)) * t

	at = SKIRMISH_BALANCE.tow_lay(from, at, tgt, HULL[tgt.kind] if tgt != null else Vector3(3.4, 2.4, 6.8))


	var dir: = Rocket.aim_dir(from, at, true)
	var r: = Rocket.new()
	r.armour = TOW_ARMOUR
	game.add_child(r)
	r.launch(game, self, team, from, dir, from.distance_to(at))
	if tgt != null:
		ArmourTactics.note_shot(self, tgt, from.distance_to(tgt.global_position))
	_reveal()
	if tactics != null:
		tactics.on_fired()
	if "rockets_fired" in game:
		game.rockets_fired += 1
	game.gun_flash(from, dir, 1.4)
	game.flash_light(from, Color(1.0, 0.72, 0.34), 5.0)



	if bmp_guns == null:
		game.spawn_gun_smoke(from, - dir, 8, 1.4, 6.0, Color(0.55, 0.53, 0.5, 0.0))
	else:
		_recoil = 0.9
	game.spawn_gun_smoke(from, dir, 5, 1.0, 10.0)
	game.on_sound(null, from, Game.Sfx.ROCKET, true, -2.0)
	shake_coat(VehicleSkin.SHAKE_FIRE * 0.5, from)


func _mg_belt_capacity() -> int:
	return _mg_cap


func _update_technical_gunner() -> void :
	if _technical_gunner == null or not is_instance_valid(_technical_gunner):
		return
	var forward: = - _mg.global_transform.basis.z
	_technical_gunner.desired_facing = forward
	_technical_gunner.aiming = true
	if _mg_air != null and is_instance_valid(_mg_air):

		_technical_gunner.aim_point = _mg_air.air_centre()
	elif _mg_target != null and is_instance_valid(_mg_target):
		_technical_gunner.aim_point = _mg_target.chest_position()
	elif _mg_barrel != null:


		_technical_gunner.aim_point = _mg.global_position\
		- _mg_barrel.global_transform.basis.z * 24.0 + Vector3.UP * 0.55
	else:
		_technical_gunner.aim_point = _mg.global_position + forward * 24.0\
		+ Vector3.UP * 0.55


func rounds_fired() -> int:
	return _mg_rounds


func weapon_range() -> float:
	if is_tank():
		return GUN_RANGE
	if aad != null:
		return float(aad.spec.get("reach", 0.0))
	if _mg != null:
		return _mg_range()
	return 0.0







func is_transport() -> bool:






	return bay != null and bay.inside_capacity() > 0 and heli == null and kind != Kind.TRUCK



func is_tank() -> bool:
	return ROLE[kind] == Kind.TANK



func is_ifv() -> bool:
	return kind == Kind.BMP or kind == Kind.BRADLEY



func is_mrap() -> bool:
	return kind == Kind.KOZAK or kind == Kind.MAXXPRO





func is_jeep() -> bool:
	return kind == Kind.JEEP




func is_ugv() -> bool:
	return kind == Kind.UGV




func is_digger() -> bool:
	return kind == Kind.EXCAVATOR



func digger_kick(k: Vector3) -> void :
	_ride_xd += k * 8.0
	_ride_still = false





func is_apc() -> bool:
	return kind == Kind.STRYKER or kind == Kind.BTR



func mg_elevates() -> bool:
	return kind == Kind.TECHNICAL or gun_lay != null or hatch != null or is_apc() or bmp_guns != null



func _mg_setup() -> void :
	if is_apc():
		var ag: Dictionary = APC_GUNS.SPEC[kind]
		_mg_iv = float(ag["interval"])
		_mg_rl = float(ag["reload"])
		_mg_hold_s = float(ag["hold"])
		_mg_trav = float(ag["traverse"])
		_mg_lay_e = float(ag["lay"])
		_mg_burst_n = ag["burst"]
		_mg_gap_t = ag["gap"]
		_mg_kick = float(ag["kick"])
		_mg_reach = float(ag["reach"])
		_mg_cap = int(ag["belt"])
	elif is_mrap():
		_mg_iv = float(MRAP.GUN[kind].interval)
		_mg_rl = MRAP.GUN_RELOAD
		_mg_hold_s = MRAP.GUN_HOLD
		_mg_trav = MRAP.GUN_TRAVERSE
		_mg_lay_e = MRAP.GUN_LAY
		_mg_burst_n = MRAP.GUN_BURST
		_mg_gap_t = MRAP.GUN_GAP
		_mg_kick = MRAP.GUN_KICK
		_mg_reach = MRAP.GUN_RANGE
		_mg_cap = MRAP.GUN_BELT
	elif kind == Kind.TECHNICAL:
		_mg_iv = TECH_MG_INTERVAL
		_mg_rl = TECH_MG_RELOAD
		_mg_hold_s = TECH_MG_HOLD
		_mg_trav = TECH_MG_TRAVERSE
		_mg_lay_e = TECH_MG_LAY
		_mg_burst_n = TECH_MG_BURST
		_mg_gap_t = TECH_MG_GAP

		_mg_kick = 0.0 if ZU.enabled else 0.11
		_mg_reach = TECH_MG_RANGE
		_mg_cap = TECH_MG_BELT




func is_utility() -> bool:
	return kind == Kind.APC or kind == Kind.MTLB


static func utility_kind(k: int) -> bool:
	return k == Kind.APC or k == Kind.MTLB







static func team_kind(role: int, for_team: int) -> int:


	if for_team < 0 or for_team >= Game.factions.size():
		return tank_of(role, for_team)
	return Faction.hull_for(Game.faction_of(for_team), role, 0)






static func tank_of(k: int, for_team: int) -> int:
	if k != Kind.TANK:
		return k
	if for_team >= 0 and for_team < Game.factions.size():
		k = Faction.hull_for(Game.faction_of(for_team), k)
	return Kind.T90 if k == Kind.TANK else k





func can_carry_riders() -> bool:
	return bay != null and bay.top_capacity() > 0






func is_soft_skin() -> bool:
	return kind == Kind.TRUCK












func is_logistics() -> bool:
	return kind == Kind.TRUCK or kind == Kind.AMMO or kind == Kind.RADAR\
	or kind == Kind.SAM or kind == Kind.BRIDGE or is_utility() or kind == Kind.EXCAVATOR\
	or kind == Kind.UGV




static var _lco: = -1
static func logistics_cover_off() -> bool:
	if _lco < 0:
		_lco = 0 if UserArgs.args.has("--lorrycover") else 1
	return _lco == 1
















func is_battery() -> bool:
	return launcher != null




func max_hp() -> float:
	return MAX_HP * HP_SCALE[kind]



func carrying() -> int:
	return bay.aboard() if bay != null else 0























func take_blast(amount: float, from: = Vector3.INF, glancing: = false, 
		arrive: = Vector3.ZERO, glance_dir: = Vector3.ZERO) -> void :
	if dead or amount <= 0.0:
		return

	if SandboxTest.on and SandboxTest.guarded(self):
		return
	var m: = armour_multiplier(from)
	var through: = amount * m








	if hull_down():
		through *= pit.shelter(from, arrive, self)
	hp -= through


	if heli != null and hp > 0.0:
		heli.on_hit(through, from)



	if hit_zones_on and from != Vector3.INF and heli == null and amount > 0.0:
		if glancing:


			_last_hit_side = 0 if to_local(from).x < 0.0 else 1





			var era: = ReactiveArmour.has_blocks(kind)
			if HullDamageFX.enabled or era:
				var surf: Vector3 = HullDamageFX.press(self, from)[0]
				if HullDamageFX.enabled:
					HullDamageFX.on_glance(self, from)
				var zone: int = ReactiveArmour.host_glance(self, from, glance_dir, surf, through)\
				if era else Zone.GLANCE
				if Net.tells() and game != null and game.get("net_game") != null:
					game.net_game.vehicles_part.on_hit(self, surf, zone, through)
		else:
			_hit_at(from, through, m)



	if not tracks_dead and m == FACE_SIDE and from != Vector3.INF:
		_flank_damage += through
		if _flank_damage >= TRACK_HP and hp > 0.0:
			if hit_zones_on and TYRES[kind] == 0 and heli == null:
				shed_track(_last_hit_side, from)
			else:
				_blow_tracks()
	if hp > 0.0:

		MISSILE_WARNING.hit(self, from)
		return
	_knocked_out(from)















func take_fire(amount: float, from: = Vector3.INF) -> void :
	if dead or heli == null or amount <= 0.0 or not aa_on or net_puppet\
	or (SandboxTest.on and SandboxTest.guarded(self)):
		return
	hp -= amount
	heli.on_fire(amount, from)
	if hp > 0.0:
		return
	_knocked_out(from)





func take_round(amount: float, from: Vector3, by: Node) -> void :
	if dead or heli != null or net_puppet or amount <= 0.0 or (SandboxTest.on and SandboxTest.guarded(self)):
		return
	if by != null and is_instance_valid(by):
		hit_by = by
		hit_by_ms = SimClock.ms()
	hp -= amount * armour_multiplier(from)
	if hp <= 0.0:
		_knocked_out(from)







func crew_skill_changed() -> void :
	crew_grade = 0
	if crew == null or not Veterancy.enabled:
		return
	var recs: Array = crew.records
	var r = null
	if recs.size() > VehicleCrew.GUNNER and recs[VehicleCrew.GUNNER] != null:
		r = recs[VehicleCrew.GUNNER]
	elif recs.size() > 0:
		r = recs[0]
	if r != null and (r as ServiceRecord).trade == ServiceRecord.Trade.CREW:
		crew_grade = clampi((r as ServiceRecord).grade, 0, Veterancy.GRADES - 1)


func _knocked_out(from: Vector3) -> void :
	dead = true
	_release_slots()

	if not net_puppet:
		Veterancy.credit_hull(game, self)









	if heli != null:
		heli.begin_crash(from)
	stop()
	_speed = 0.0
	_target = null
	_mg_target = null
	_mg_air = null
	if _technical_gunner != null and is_instance_valid(_technical_gunner):
		_technical_gunner.visible = false
	if zu != null:
		zu.hull_dead()
	if hatch != null:
		hatch.hull_dead()
	if jeep != null:
		jeep.hull_dead()


	_pit_next = null
	if pit != null and is_instance_valid(pit):
		pit.unclaim(self)
		pit = null
		pit_state = PitState.NONE







	if bay != null:
		var bailout_t: = _death_prof_begin()



		if lost_whole:
			bay.lost_with_hull(global_position)
		else:
			bay.on_hull_killed(from)
		_death_prof_end(&"veh_bailout", bailout_t)

	if utility != null:
		utility.on_hull_killed()
	var signal_t: = _death_prof_begin()
	knocked_out.emit(self)
	_death_prof_end(&"veh_knocked_out", signal_t)



	var burn_t: = _death_prof_begin()
	_burn()
	_death_prof_end(&"veh_burn_init", burn_t)


	if crew != null and not cooked and not lost_whole and heli == null:
		crew.escape(from)
	elif crew != null and (cooked or lost_whole):

		crew.lost_with_hull()


	if Net.tells() and game != null and game.get("net_game") != null:
		game.net_game.vehicles_part.on_died(self)







func _death_prof_begin() -> int:
	return game._prof_begin()\
	if game != null and game.has_method("_prof_begin") else 0


func _death_prof_end(key: StringName, started: int) -> void :
	if started != 0 and game != null and game.has_method("_prof_end"):
		game._prof_end(key, started)





























func mine_strike() -> void :
	if dead:
		return
	if not tracks_dead and ROLE[kind] != Kind.HIND:


		if hit_zones_on and TYRES[kind] == 0:
			shed_track(randi() % 2, global_position, true)
		else:
			_blow_tracks()
	take_blast(MINE_ARMOUR)










func make_wreck() -> void :
	if dead:
		return
	dead = true


	if launcher is TosLauncher:
		(launcher as TosLauncher).emptied()

	elif launcher is Bm13Launcher:
		(launcher as Bm13Launcher).emptied()

	dressing = true
	_release_slots()
	stop()
	_speed = 0.0
	_target = null
	_mg_target = null
	_mg_air = null
	if _gear != null:
		_gear.set_instance_shader_parameter(&"gear_motion", Vector4.ZERO)
	_still_ride()
	_still_lift()

	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(global_position.x * 8.0), 
		roundi(global_position.z * 8.0)))
	_strip_markings()


	var ring: = HullDamageFX.ring_of(self) if HullDamageFX.enabled and heli == null else {}
	_pose_wreck(rng)
	_coat_wreck()
	if heli == null:
		HullDamageFX.on_dressing(self, ring)







const WRECK_TURRET_OFF: = 0.34
const WRECK_TURRET_CROOKED: = 0.33





func _strip_markings() -> void :
	var mark: Material = _mark_cache.get("mark%d" % team)
	if mark == null:
		return
	for mi in _all_meshes(self):
		if mi.material_override == mark:
			mi.get_parent().remove_child(mi)
			mi.queue_free()


func _pose_wreck(rng: RandomNumberGenerator) -> void :
	if _turret != null and is_instance_valid(_turret):
		var roll: = rng.randf()
		if roll < WRECK_TURRET_OFF:
			_lay_turret_beside(rng)
		else:
			_turret_yaw = rng.randf_range( - PI, PI)
			_turret.rotation.y = _turret_yaw

			if gun_lay != null:
				gun_lay.droop()
			if roll < WRECK_TURRET_OFF + WRECK_TURRET_CROOKED:
				_turret.rotate_object_local(Vector3.RIGHT, rng.randf_range(-0.09, 0.09))
				_turret.rotate_object_local(Vector3.BACK, rng.randf_range(-0.11, 0.11))
				_turret.position.y += rng.randf_range(0.04, 0.1)
	if _mg != null and is_instance_valid(_mg):
		_mg_yaw = rng.randf_range( - PI, PI)
		_mg.rotation.y = _mg_yaw






func _lay_turret_beside(rng: RandomNumberGenerator) -> void :
	var world: = _turret.global_transform
	var parent: = _turret.get_parent()
	if parent != null and parent != self:
		parent.remove_child(_turret)
		add_child(_turret)
	_turret.global_transform = world
	var sc: = _turret.global_basis.get_scale()
	var box: = _mesh_bounds(_turret)
	var rest: = - box.position.y * sc.y if box.size != Vector3.ZERO else 0.55
	var ring: = box.size.x * sc.x * 0.5 if box.size != Vector3.ZERO else 1.3


	var th: = rng.randf() * TAU
	var hx: float = HULL[kind].x * 0.5
	var hz: float = HULL[kind].z * 0.5
	var edge: = 1.0 / sqrt(pow(cos(th) / hx, 2.0) + pow(sin(th) / hz, 2.0))
	var dir: = global_basis * Vector3(cos(th), 0.0, sin(th))
	dir.y = 0.0
	dir = dir.normalized()
	var at: = global_position + dir * (edge + ring + rng.randf_range(0.4, 2.0))
	at.y = global_position.y + rest - 0.12

	var yaw: = atan2( - dir.x, - dir.z) + rng.randf_range(-0.9, 0.9)
	var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, rng.randf_range(-0.12, 0.12))\
	* Basis(Vector3.BACK, rng.randf_range(-0.16, 0.16))
	_turret.global_transform = Transform3D(b.scaled(sc), at)
	_turret_yaw = 0.0






func _coat_wreck() -> void :
	var coat: = _shared_wreck_material()
	for mi in _all_meshes(self):
		if not mi.has_meta(&"foliage"):
			mi.material_overlay = coat


static func _shared_wreck_material() -> ShaderMaterial:
	if _wreck_mat == null:
		_wreck_mat = ShaderMaterial.new()
		_wreck_mat.shader = preload("res://shaders/wreck_coat.gdshader")
	_wreck_mat.set_shader_parameter(&"snow", 1.0 if Game.winter else 0.0)
	return _wreck_mat


func _blow_tracks() -> void :
	var pit_manoeuvre: bool = pit != null and is_instance_valid(pit)\
	and pit_state in [PitState.ENTERING, PitState.LEAVING]
	tracks_dead = true
	stop()
	_speed = 0.0
	velocity = Vector3.ZERO





	_pit_next = null
	if pit_manoeuvre:
		_pit_after = Vector3.INF
		_pit_out_t = 0.0
		if pit.built and pit.contains(global_position):
			pit_state = PitState.IN
			collision_mask = 0
		else:
			_clear_pit()
	if game != null and game.has_method("spawn_dust"):


		game.spawn_dust(global_position, - global_transform.basis.z, 5, 1.1)







func _hit_at(at: Vector3, through: float, m: float) -> void :
	var box: Vector3 = HULL[kind]
	var half: = box * 0.5
	var local: = to_local(at)
	var surf: = Vector3(clampf(local.x, - half.x, half.x), 
		clampf(local.y, 0.0, box.y), clampf(local.z, - half.z, half.z))

	var dx: = half.x - absf(surf.x)
	var dz: = half.z - absf(surf.z)
	var dy: = box.y - surf.y
	var zone: = Zone.FLANK
	var n_local: = Vector3.UP
	var turreted: = (_turret != null and not _turret_flying) or is_ifv() or is_apc()
	if turreted and surf.y > box.y * DECK_F and dy <= minf(dx, dz) + 0.05:
		zone = Zone.TURRET
	elif dx <= dz:
		n_local = Vector3(signf(surf.x) if absf(surf.x) > 0.01 else 1.0, 0.0, 0.0)
		surf.x = n_local.x * half.x
		if surf.y < box.y * GEAR_TOP_F:
			zone = Zone.GEAR_L if surf.x < 0.0 else Zone.GEAR_R
	else:
		n_local = Vector3(0.0, 0.0, signf(surf.z) if absf(surf.z) > 0.01 else -1.0)
		surf.z = n_local.z * half.z
		zone = Zone.FRONT if surf.z < 0.0 else Zone.REAR
	_last_hit_side = 0 if surf.x < 0.0 else 1
	hits_taken += 1
	last_zone = zone
	if through < HIT_MARK:
		return
	var world: = to_global(surf)
	var out: = (global_basis * n_local).normalized()
	_hit_marks(world, out, through, zone)
	if Net.tells() and game != null and game.get("net_game") != null:
		game.net_game.vehicles_part.on_hit(self, surf, zone, through)
	match zone:
		Zone.GEAR_L, Zone.GEAR_R:
			if TYRES[kind] > 0:
				blow_tyre(0 if zone == Zone.GEAR_L else 1, world)
		Zone.FRONT:
			if crew != null and randf() < CREW_HIT_FRONT\
			* clampf(through / ROCKET_ARMOUR, 0.4, 1.6):
				crew.kill(VehicleCrew.DRIVER, world)
		Zone.TURRET:
			if crew != null and randf() < CREW_HIT_TURRET\
			* clampf(through / ROCKET_ARMOUR, 0.4, 1.6):
				crew.kill(VehicleCrew.GUNNER, world)
		Zone.REAR:
			_engine_smoke = ENGINE_SMOKE




func _hit_marks(world: Vector3, out: Vector3, through: float, zone: int) -> void :
	VehicleSkin.scar(self, world, clampf(0.45 + through / 300.0, 0.45, 1.1))
	if foliage != null:
		foliage.hit(world, through)
	shake_coat(VehicleSkin.SHAKE_HIT, world)
	if game != null and game.has_method("spawn_hull_parts"):
		game.spawn_hull_parts(self, world, out, through, zone)

	HullDamageFX.on_hit(self, world, out, through, zone)




func net_hit(surf: Vector3, zone: int, through: float) -> void :



	if zone == Zone.GLANCE or zone >= ReactiveArmour.ZONE_BASE:
		HullDamageFX.on_glance(self, to_global(surf))
		if zone >= ReactiveArmour.ZONE_BASE:
			ReactiveArmour.fire_block(self, zone - ReactiveArmour.ZONE_BASE, surf, through)
		return
	hits_taken += 1
	last_zone = zone
	var out: = Vector3.UP
	var half: Vector3 = HULL[kind] * 0.5
	if absf(absf(surf.x) - half.x) < 0.02:
		out = Vector3(signf(surf.x), 0.0, 0.0)
	elif absf(absf(surf.z) - half.z) < 0.02:
		out = Vector3(0.0, 0.0, signf(surf.z))
	_hit_marks(to_global(surf), (global_basis * out).normalized(), through, zone)
	if zone == Zone.REAR:
		_engine_smoke = ENGINE_SMOKE



func _track_point(side: int) -> Vector3:
	var box: Vector3 = HULL[kind]
	var gauge: float = TRACK_GAUGE_F[kind] * box.x * 0.5
	return to_global(Vector3(( - gauge if side == 0 else gauge), 0.0, box.z * 0.5))




func _loop_len(side: int) -> float:
	if _gear != null and is_instance_valid(_gear) and _gear.mesh != null:
		var gm: = _gear.get_active_material(0) as ShaderMaterial
		if gm != null:
			var lens = gm.get_shader_parameter(&"loop_len")
			if lens is Vector2:
				var l: float = (lens.x if side == 0 else lens.y) * float(MODEL_SCALE[kind])
				if l > 2.0:
					return l
	return HULL[kind].z * 2.0 + 1.4









func shed_track(side: int, at: Vector3, immediate: = false) -> void :
	if dead or tracks_dead or _shed_side >= 0 or heli != null:
		return
	side = clampi(side, 0, 1)
	if track_gone[side]:
		return
	if TYRES[kind] > 0:
		_blow_tracks()
		return
	_shed_side = side
	track_gone[side] = true
	VehicleSkin.set_param(self, &"gear_cut", 
		Vector4(1.0 if track_gone[0] else 0.0, 1.0 if track_gone[1] else 0.0, 0.0, 0.0))
	mobility = minf(mobility, SHED_MOBILITY)
	var chain: = TrackChain.new()
	chain.name = "%s_Track%d" % [name, side]
	var holder: Node = game if game != null else get_parent()
	holder.add_child(chain)
	chain.begin(_track_point(side), TRACK_WIDTH_F[kind] * HULL[kind].x, _loop_len(side))
	chains.append(chain)
	_shed_chain = chain
	if game != null and game.has_method("spawn_dust"):
		game.spawn_dust(_track_point(side), - global_transform.basis.z, 4, 1.0)
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, at, Game.Sfx.BOUNCE, true, 4.0)
	if immediate:
		chain.lay_all(global_transform.basis.z)
		_finish_shed()


func _tick_damage(delta: float) -> void :
	_tick_engine_smoke(delta)
	HullDamageFX.tick_hull(self, delta)
	if _shed_side < 0:
		return
	if _shed_chain == null or not is_instance_valid(_shed_chain):
		_finish_shed()
		return


	if absf(_speed) > 0.3:
		rotate_y((SHED_PULL if _shed_side == 0 else - SHED_PULL) * delta * signf(_speed))
	if _shed_chain.extend(_track_point(_shed_side)):
		_finish_shed()




func _finish_shed() -> void :
	var side: = _shed_side
	_shed_side = -1
	if side < 0:
		return
	var front: = _track_point(side)
	if _shed_chain != null and is_instance_valid(_shed_chain) and not _shed_chain.complete():
		_shed_chain.lay_all(global_transform.basis.z)
	_shed_chain = null
	if game != null and game.has_method("spawn_hull_parts"):
		game.spawn_hull_parts(self, front, (global_basis * Vector3(-1.0 if side == 0 else 1.0, 0.3, 0.0)).normalized(), 
			60.0, Zone.GEAR_L if side == 0 else Zone.GEAR_R)
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, front, Game.Sfx.BOUNCE, true, 6.0)
	_blow_tracks()





func blow_tyre(side: int, at: Vector3) -> void :
	if dead or TYRES[kind] == 0 or tracks_dead or heli != null:
		return
	side = clampi(side, 0, 1)
	if tyres_gone[side] >= TYRES[kind]:
		return
	tyres_gone[side] += 1
	mobility *= TYRE_MOBILITY
	var lz: float = to_local(at).z / float(MODEL_SCALE[kind])
	if _gear != null and _flat_slots < 2:
		VehicleSkin.set_param(self, &"flat_a" if _flat_slots == 0 else &"flat_b", 
			Vector4(float(side), lz, 1.0, 0.0))
		_flat_slots += 1
	_list_body()
	if game != null and game.has_method("spawn_hull_parts"):
		game.spawn_hull_parts(self, at, (global_basis * Vector3(-1.0 if side == 0 else 1.0, 0.4, 0.0)).normalized(), 
			40.0, Zone.GEAR_L if side == 0 else Zone.GEAR_R)
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, at, Game.Sfx.IMPACT, true, 2.0)
	if tyres_gone[side] >= TYRE_DEAD[kind]:
		_blow_tracks()




func _list_body() -> void :
	var model: = get_node_or_null("Model") as Node3D
	if model == null:
		return
	var roll: = float(tyres_gone[1] - tyres_gone[0]) * TYRE_LIST * 0.5
	var pitch: = float(tyres_gone[0] + tyres_gone[1]) * TYRE_LIST * 0.15
	model.rotation = Vector3(pitch, 0.0, - roll)




func repair_gear() -> void :
	if dead:
		return
	track_gone = [false, false]
	tyres_gone = [0, 0]
	_flat_slots = 0
	_flank_damage = 0.0
	mobility = 1.0
	_shed_side = -1
	_shed_chain = null
	tracks_dead = false
	for c in chains:
		if is_instance_valid(c):
			c.take_up()
	chains.clear()
	VehicleSkin.set_param(self, &"gear_cut", Vector4.ZERO)
	VehicleSkin.set_param(self, &"flat_a", Vector4.ZERO)
	VehicleSkin.set_param(self, &"flat_b", Vector4.ZERO)
	_list_body()



func gear_damaged() -> bool:
	return not dead and (tracks_dead or track_gone[0] or track_gone[1]
		or tyres_gone[0] > 0 or tyres_gone[1] > 0)



func shedding() -> bool:
	return _shed_side >= 0





func repair_time() -> float:
	var t: = 0.0
	for side in 2:
		if track_gone[side]:
			t += SoldierBrain.REPAIR_TRACK_TIME
		t += float(tyres_gone[side]) * SoldierBrain.REPAIR_TYRE_TIME
	if t <= 0.0 and tracks_dead:
		t = SoldierBrain.REPAIR_TRACK_TIME
	return t




func repair_point(from: Vector3) -> Vector3:
	var box: Vector3 = HULL[kind]
	var side: = 0
	var l: int = (2 if track_gone[0] else 0) + int(tyres_gone[0])
	var r: int = (2 if track_gone[1] else 0) + int(tyres_gone[1])
	if r > l:
		side = 1
	elif r == l:
		side = 0 if to_local(from).x < 0.0 else 1
	var x: = (-1.0 if side == 0 else 1.0) * (box.x * 0.5 + 1.1)
	return to_global(Vector3(x, 0.0, 0.0))



func repair_cue(at: Vector3) -> void :
	if game == null:
		return
	if game.has_method("on_sound"):
		game.on_sound(null, at, Game.Sfx.IMPACT, false, -4.0)
	if game.has_method("spawn_impact_sparks") and randf() < 0.5:
		var out: = at - global_position
		out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.RIGHT
		game.spawn_impact_sparks(at + Vector3(0.0, 0.45, 0.0), - out, out, 0.25)





func net_damage() -> int:
	var b: = 0
	if track_gone[0]:
		b |= 1
	if track_gone[1]:
		b |= 2
	b |= clampi(tyres_gone[0], 0, 3) << 2
	b |= clampi(tyres_gone[1], 0, 3) << 4
	if crew != null:
		b |= crew.net_state() << 6
	return b





func net_apply_damage(b: int) -> void :
	for side in 2:
		if (b & (1 << side)) != 0 and not track_gone[side]:


			shed_track(side, global_position, tracks_dead)
		var tyres: int = (b >> (2 + side * 2)) & 3
		while tyres_gone[side] < tyres and TYRES[kind] > 0:
			var box: Vector3 = HULL[kind]
			var z: float = box.z * (-0.3 + 0.3 * float(tyres_gone[side]))
			var at: = to_global(Vector3((-1.0 if side == 0 else 1.0) * box.x * 0.5, 0.35, z))
			_net_blow_tyre(side, at)
	if crew != null:
		crew.net_apply((b >> 6) & 3)



func _net_blow_tyre(side: int, at: Vector3) -> void :
	tyres_gone[side] += 1
	var lz: float = to_local(at).z / float(MODEL_SCALE[kind])
	if _gear != null and _flat_slots < 2:
		VehicleSkin.set_param(self, &"flat_a" if _flat_slots == 0 else &"flat_b", 
			Vector4(float(side), lz, 1.0, 0.0))
		_flat_slots += 1
	_list_body()


func _tick_engine_smoke(delta: float) -> void :
	if _engine_smoke <= 0.0 or dead:
		return

	if HullDamageFX.ready_to_draw() and heli == null:
		_engine_smoke = 0.0
		return
	_engine_smoke -= delta
	_engine_puff -= delta
	if _engine_puff <= 0.0:
		_engine_puff = ENGINE_PUFF
		if game != null and game.has_method("spawn_engine_smoke"):
			var box: Vector3 = HULL[kind]
			game.spawn_engine_smoke(to_global(Vector3(randf_range(-0.25, 0.25) * box.x, 
				box.y * 0.62, box.z * 0.34)))











func armour_multiplier(from: Vector3) -> float:



















	if ROLE[kind] == Kind.HIND:
		return AIRFRAME




	if kind == Kind.TRUCK or kind == Kind.GRAD or kind == Kind.BM13 or kind == Kind.SCUD or kind == Kind.TECHNICAL\
	or kind == Kind.JEEP\
	or kind == Kind.UGV\
	or (kind == Kind.ARTILLERY and M35Truck.on):
		return SOFT_SKIN
	if kind == Kind.AMMO or kind == Kind.EXCAVATOR:
		return AMMO_PLATE

	if is_mrap():
		return MRAP.plate(self, from)
	if from == Vector3.INF:
		return FACE_SIDE
	var to: = from - global_position
	to.y = 0.0
	if to.length_squared() < 0.01:
		return FACE_SIDE
	var nose: = - global_transform.basis.z
	nose.y = 0.0
	var ang: = absf(nose.normalized().angle_to(to.normalized()))
	if ang <= FRONT_ARC:
		return FACE_FRONT
	if ang >= REAR_ARC:
		return FACE_REAR
	return FACE_SIDE










func hull_distance(at: Vector3) -> float:
	var box: Vector3 = HULL[kind]
	var local: Vector3 = global_transform.affine_inverse() * at
	var half: = box * 0.5


	var near: = Vector3(
		clampf(local.x, - half.x, half.x), 
		clampf(local.y, 0.0, box.y), 
		clampf(local.z, - half.z, half.z))
	return local.distance_to(near)




func facing_of(from: Vector3) -> int:
	var m: = armour_multiplier(from)
	return 0 if m == FACE_FRONT else (2 if m == FACE_REAR else 1)













const TURRET_G: = 15.0









const TURRET_UP: = Vector2(9.4, 12.6)








const TURRET_OUT: = Vector2(1.2, 7.4)







const TURRET_SPIN: = Vector2(1.5, 5.6)







const TURRET_LAND_KEEP: = 0.2
const TURRET_SPIN_KEEP: = 0.16






const TURRET_REST: = 1.7


















const TURRET_SETTLE: = 0.34









const COOK_DELAY: = 0.34
const COOK_TIME: = 7.6













const COOK_CHANCE: = 0.7









static var cook_always: = false


var cooked: = false






var lost_whole: = false
static var throw_always: = UserArgs.args.has("--throwalways")

static var cook_never: = UserArgs.args.has("--nocookoff")

















const COOK_TILT: = deg_to_rad(11.0)
const COOK_WOBBLE: = deg_to_rad(13.0)















const COOK_SURGE: = 0.42
const COOK_SURGE_SIZE: = 0.74





const COOK_SURGE_LIFE: = 1.0








const COOK_GAP: = Vector2(0.24, 0.66)
const COOK_BURST: = Vector2(0.2, 0.48)








const COOK_HZ: = 24.0












const COOK_FLAME: = Vector2(1.2, 2.3)







const COOK_LEAN: = deg_to_rad(34.0)

















func _throw_turret() -> void :
	if _turret == null or _turret_flying or not is_instance_valid(_turret):
		return




	_cook_seat = to_local(_turret.global_position)








	var world: = _turret.global_transform
	var parent: = _turret.get_parent()
	if parent != null and parent != self:
		parent.remove_child(_turret)
		add_child(_turret)
	_turret.global_transform = world





	var box: = _mesh_bounds(_turret)
	_turret_rest = - box.position.y * _turret.global_basis.get_scale().y\
	if box.size != Vector3.ZERO else 0.55

	var bearing: = randf() * TAU
	var out: = randf_range(TURRET_OUT.x, TURRET_OUT.y)
	_turret_vel = Vector3(cos(bearing) * out, 
		randf_range(TURRET_UP.x, TURRET_UP.y), sin(bearing) * out)


	var axis: = Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 
		randf_range(-1.0, 1.0))
	if axis.length_squared() < 0.0001:
		axis = Vector3.RIGHT
	_turret_spin = axis.normalized() * randf_range(TURRET_SPIN.x, TURRET_SPIN.y)

	_turret_flying = true



	_turret_scale = _turret.global_basis.get_scale()




	if game != null and game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(_turret.global_position, Vector3.UP, 9, 3.2, 7.0, 
			Color(0.3, 0.28, 0.27, 0.0))




func _tick_turret(delta: float) -> void :



	if _turret_settle > 0.0:
		_settle_turret(delta)
		return
	if not _turret_flying:
		return
	if not is_instance_valid(_turret):
		_turret_flying = false
		return

	_turret_vel.y -= TURRET_G * delta
	var t: = _turret.global_transform
	t.origin += _turret_vel * delta




	var rate: = _turret_spin.length()
	if rate > 0.001:
		t.basis = Basis(_turret_spin / rate, rate * delta) * t.basis
	_turret.global_transform = t

	if t.origin.y > _turret_rest:
		return




	var fall: = absf(_turret_vel.y)
	t.origin.y = _turret_rest
	_turret.global_transform = t
	if game != null and game.has_method("spawn_dust"):
		var along: = Vector3(_turret_vel.x, 0.0, _turret_vel.z)
		game.spawn_dust(Vector3(t.origin.x, 0.0, t.origin.z), along, 
			6, clampf(fall * 0.13, 0.8, 2.0), 1.5)
	if game != null and game.has_method("on_sound"):



		game.on_sound(null, t.origin, Game.Sfx.IMPACT, false, 6.0)

	if fall < TURRET_REST:







		_turret_flying = false
		_turret_vel = Vector3.ZERO
		_turret_spin = Vector3.ZERO
		_begin_settle()
		return

	_turret_vel.y = fall * TURRET_LAND_KEEP
	_turret_vel.x *= TURRET_LAND_KEEP
	_turret_vel.z *= TURRET_LAND_KEEP
	_turret_spin *= TURRET_SPIN_KEEP








func _begin_settle() -> void :
	if not is_instance_valid(_turret):
		return
	var b: = _turret.global_basis
	_turret_from = b.get_rotation_quaternion()


	var nose: = - b.z
	nose.y = 0.0
	if nose.length_squared() < 0.0001:



		nose = b.x
		nose.y = 0.0
		if nose.length_squared() < 0.0001:
			nose = Vector3.FORWARD
	_turret_to = Basis.looking_at(nose.normalized(), 
		Vector3.UP).get_rotation_quaternion()




	if _turret_from.dot(_turret_to) < 0.0:
		_turret_to = - _turret_to
	_turret_settle = TURRET_SETTLE



func _settle_turret(delta: float) -> void :
	if not is_instance_valid(_turret):
		_turret_settle = 0.0
		return
	_turret_settle -= delta
	var t: float = clampf(1.0 - _turret_settle / TURRET_SETTLE, 0.0, 1.0)





	var e: float = 1.0 - pow(1.0 - t, 3.0)
	var tf: = _turret.global_transform
	tf.basis = Basis(_turret_from.slerp(_turret_to, e)).scaled(_turret_scale)
	tf.origin.y = _turret_rest
	_turret.global_transform = tf
	if _turret_settle <= 0.0:
		_turret_settle = 0.0







func _mesh_bounds(n: Node3D) -> AABB:
	var out: = AABB()
	var seen: = false
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is VisualInstance3D:
			var vi: = c as VisualInstance3D
			var rel: = n.global_transform.affine_inverse() * vi.global_transform
			var box: = rel * vi.get_aabb()
			out = box if not seen else out.merge(box)
			seen = true
		for kid in c.get_children():
			stack.append(kid)
	return out if seen else AABB()












func _tick_cookoff(delta: float) -> void :
	if _cook_left <= 0.0:
		return
	_cook_left -= delta
	if _cook_left <= 0.0:
		return

	if _cook_left > COOK_TIME:
		return








	if _cook_jets > 0 and _cook_left <= _cook_jet_at():
		_cook_jets -= 1
		var first: = _cook_jets == 1
		if game != null and game.has_method("spawn_cookoff_jet"):
			game.spawn_cookoff_jet(to_global(_cook_seat), _cook_axis, 
				1.0 if first else COOK_SURGE_SIZE, 
				1.0 if first else COOK_SURGE_LIFE)

	if _cook_burn > 0.0:
		_cook_burn -= delta
		_cook_emit -= delta
		if _cook_emit <= 0.0:
			_cook_emit += 1.0 / COOK_HZ
			_cook_flame()
		return

	_cook_gap -= delta
	if _cook_gap > 0.0:
		return
	_begin_cook_burst()







func _cook_jet_at() -> float:
	return COOK_TIME if _cook_jets >= 2 else COOK_TIME * (1.0 - COOK_SURGE)



func _begin_cook_burst() -> void :
	_cook_burn = randf_range(COOK_BURST.x, COOK_BURST.y)
	_cook_gap = randf_range(COOK_GAP.x, COOK_GAP.y)
	_cook_emit = 0.0






	var bearing: = randf() * TAU
	var lean: = randf() * COOK_WOBBLE
	var side: = _cook_axis.cross(Vector3.RIGHT if absf(_cook_axis.x) < 0.9
		else Vector3.FORWARD).normalized()
	var other: = _cook_axis.cross(side).normalized()
	_cook_dir = (_cook_axis * cos(lean)
		+ (side * cos(bearing) + other * sin(bearing)) * sin(lean)).normalized()

	var at: = to_global(_cook_seat)




	if game != null and game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(at, _cook_dir, 7, 2.6, 8.0, 
			Color(0.26, 0.24, 0.23, 0.0))
	if game != null and game.has_method("on_sound"):




		game.on_sound(null, at, Game.Sfx.BLAST, false, -9.0)



func _cook_flame() -> void :
	if game == null:
		return
	var at: = to_global(_cook_seat)



	var spent: float = clampf(_cook_left / COOK_TIME, 0.0, 1.0)
	var size: float = randf_range(COOK_FLAME.x, COOK_FLAME.y) * (0.55 + spent * 0.45)


	var seat: = at + Vector3(randf_range(-0.22, 0.22), randf_range(-0.1, 0.14), 
		randf_range(-0.22, 0.22))
	if game.has_method("gun_flash"):


		game.gun_flash(seat, _cook_dir, size, false)
	if game.has_method("flash_light"):
		game.flash_light(seat, Color(1.0, 0.66, 0.3), 5.0 + size * 2.2)




static var old_air_kill: = UserArgs.args.has("--oldairkill")




func _burn(net: Dictionary = {}) -> void :

	if _technical_eject != null:
		_technical_eject.emitting = false


	if kind == Kind.TOS and TosCookoff.takes(self, net):
		return


	if kind == Kind.UGV and UGV_HULL.burn(self, net):
		return

	if foliage != null:
		foliage.burn()



	if _gear != null:
		_gear.set_instance_shader_parameter(&"gear_motion", Vector4.ZERO)


	_still_ride()
	_still_lift()
	var stage_t: = _death_prof_begin()






	var falling: = heli != null and heli.state == Helicopter.State.CRASHING and not old_air_kill
	if net.is_empty() and game != null and game.has_method("on_explosion") and not falling:






		game.on_explosion(global_position, team, Vector3.UP, 1.3, 
			ExplosionFX.Kind.VEHICLE)
	_death_prof_end(&"veh_burn_explosion", stage_t)


	if kind == Kind.AMMO and ammo != null:
		load("res://scripts/fx/ammo_cookoff.gd").truck_died(self, net)


	stage_t = _death_prof_begin()


	if game != null and game.has_method("burning_smoke")\
	and not (HullDamageFX.ready_to_draw() and heli == null):
		_smoke = game.burning_smoke()
		if _smoke != null:
			_smoke.position = Vector3(0.0, HULL[kind].y * 0.62, 0.0)
			_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(_smoke)
	_death_prof_end(&"veh_burn_smoke", stage_t)

	stage_t = _death_prof_begin()
	_scorch()
	_death_prof_end(&"veh_burn_scorch", stage_t)
























	var cooks: bool = bool(net.get("cook", false)) if not net.is_empty()\
	else ((is_tank() or is_ifv()) and (cook_always or ( not cook_never and randf() < COOK_CHANCE)))
	cooked = cooks


	if cooks and net.is_empty():
		BrewBlast.fire(self, game)
	stage_t = _death_prof_begin()
	if not net.get("still", false):
		if cooks or throw_always or not is_tank():
			_throw_turret()

			if net.has("tv") and _turret_flying:
				_turret_vel = net.tv
				_turret_spin = net.ts
		elif _turret != null and is_instance_valid(_turret):


			_turret.rotate_object_local(Vector3.RIGHT, randf_range(-0.07, 0.07))
			_turret.rotate_object_local(Vector3.BACK, randf_range(-0.09, 0.09))
			_turret.position.y += randf_range(0.04, 0.09)
	_death_prof_end(&"veh_burn_turret", stage_t)
	if cooks:







		if not _turret_flying:
			if is_ifv() and _mg != null and is_instance_valid(_mg):
				_cook_seat = to_local(_mg.global_position)
			else:
				_cook_seat = Vector3(0.0, HULL[kind].y * 0.92, 0.0)







		var tilt: = randf() * COOK_TILT
		var bearing: = randf() * TAU
		_cook_axis = Vector3(cos(bearing) * sin(tilt), cos(tilt), 
			sin(bearing) * sin(tilt)).normalized()
		_cook_jets = 2
		if net.has("axis"):
			_cook_axis = net.axis

		_cook_left = COOK_TIME + COOK_DELAY
		_cook_gap = 0.0
		_cook_burn = 0.0




	if heli == null:
		HullDamageFX.on_wreck(self)




	var glow: = OmniLight3D.new()
	glow.light_color = Color(1.0, 0.52, 0.2)
	glow.light_energy = 2.6
	glow.omni_range = 7.0
	glow.position = Vector3(0.0, HULL[kind].y * 0.5, 0.0)
	glow.shadow_enabled = false
	add_child(glow)
	_glow = glow











func start_cookoff(seat: Vector3) -> void :
	if _cook_left > 0.0:
		return
	_cook_seat = seat
	var tilt: = randf() * COOK_TILT
	var bearing: = randf() * TAU
	_cook_axis = Vector3(cos(bearing) * sin(tilt), cos(tilt), 
		sin(bearing) * sin(tilt)).normalized()
	_cook_jets = 2
	_cook_left = COOK_TIME + COOK_DELAY
	_cook_gap = 0.0
	_cook_burn = 0.0











func _scorch() -> void :


	var soot: Material = _soot if _soot != null else _shared_scorch_material()


	if heli == null and HullDamageFX.ready_to_draw():
		var burnt: = HullDamageFX.burnt_material(self)
		if burnt != null:
			soot = burnt
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()


		if n is MeshInstance3D and not n.has_meta(&"foliage"):
			(n as MeshInstance3D).material_overlay = soot
		for c in n.get_children():
			stack.append(c)
















const BURN_FADE: = 6.0


const BURN_LINGER: = 9.5
static var burn_time: = _read_burn_time()
var _burn_t: = 0.0


static func _read_burn_time() -> float:
	var t: = 120.0
	for a in UserArgs.args:
		if a == "--noburnout":
			return INF
		if a.begins_with("--burntime="):
			t = maxf(float(a.get_slice("=", 1)), 0.0)
	return t


func _tick_fire(delta: float) -> void :

	if damage_fx != null:
		damage_fx.tick(delta)
	if _glow == null:
		return
	_flicker += delta * 9.0
	var energy: = 2.1 + sin(_flicker) * 0.45 + sin(_flicker * 2.7) * 0.3
	_burn_t += delta
	if _burn_t >= burn_time:
		if _smoke != null and is_instance_valid(_smoke) and _smoke.emitting:
			_smoke.emitting = false
		var k: = clampf(1.0 - (_burn_t - burn_time) / BURN_FADE, 0.0, 1.0)
		energy *= k
		_glow.visible = k > 0.0
		if _burn_t >= burn_time + BURN_LINGER:
			_burn_out()
			return
	_glow.light_energy = energy



func _burn_out() -> void :
	HullDamageFX.on_burn_out(self)
	if _smoke != null and is_instance_valid(_smoke):
		_smoke.queue_free()
	_smoke = null
	if _glow != null and is_instance_valid(_glow):
		_glow.queue_free()
	_glow = null


func _exit_tree() -> void :
	_tall_net_release()
	if pit != null and is_instance_valid(pit):
		pit.unclaim(self)
		pit = null
	if cover != null and is_instance_valid(cover):
		cover.detach(self)

	if lorry_ghost_on and game != null and is_instance_valid(game) and not net_puppet:
		for other: Vehicle in game.vehicles:
			if other != self and is_instance_valid(other)\
			and (kind == Kind.TRUCK or other.kind == Kind.TRUCK):
				other.remove_collision_exception_with(self)


func label() -> String:
	return "%s %s" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], KIND_NAME[kind]]
