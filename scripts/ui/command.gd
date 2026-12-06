class_name CommandLayer
extends Node3D

































static var GRID_COL: = Color(0.31, 0.62, 1.0, 0.34)
static var GRID_BAD: = Color(1.0, 0.32, 0.22, 0.34)


static var GHOST_GAP: = Color(1.0, 0.7, 0.38, 0.5)
static var GHOST_ALONG: = Color(0.31, 0.62, 1.0, 0.14)
static var GHOST_FACE: = Color(0.62, 0.82, 1.0, 0.6)
static var SEL_COL: = Color(0.35, 0.85, 1.0, 0.9)



static var MAN_COL: = Color(0.45, 1.0, 0.55, 0.95)
static var MAN_ORDER_COL: = Color(0.45, 1.0, 0.55, 0.55)



static var VEHICLE_COL: = Color(1.0, 0.78, 0.24, 0.95)
static var VEHICLE_ORDER_COL: = Color(1.0, 0.78, 0.24, 0.55)


const PICK_PIXELS: = 30.0



const BOX_MIN: = 7.0





const CELL_PAD: = TrenchNet.CELL



const SPREAD_BASE: = 7.0
const SPREAD_PER_MAN: = 1.6
const SPREAD_MAX: = 20.0



















const ORDER_COVER_NEAR: = 4.0


const OPEN_SPACING: = 2.3



const VEHICLE_SPACING: = 8.0




const DEFEND_SPACING: = 3.0
const DEFEND_ROW: = 6
const DEFEND_RANK: = 2.6



const DEFEND_FACE_W: = 1.8


static var DEFEND_COL: = Color(0.45, 1.0, 0.55, 0.8)
static var DEFEND_FAINT: = Color(0.45, 1.0, 0.55, 0.3)




























enum Tool{TRENCH, WIRE, MINE, NETTING, TANKPIT, FOB, BARRACKS, FACTORY, 
	RESEARCH, RIFLEMAN, GUNNER, MEDIC, MARKSMAN, DRONE, APC, TANK, GRAD, 
	TECHNICAL, ARTILLERY, TRUCK, CWALL, MORTAR, HELIPAD, HIND, TANKTRAP, HMG, 
	TOWER, ROCKET, MEDIC_TENT, MEDEVAC, AMMO_TRUCK, ENGINEER, SHAFT, TUNNEL, 
	LEOPARD, BMP, BRADLEY, RADAR, 
	DUMP, CHARGE, TRAP_PUNJI, TRAP_WIRE, TRAP_LOG, TRAP_DEADFALL, 
	AID_POST, QUARTERS, AIRSTRIKE, T90, SAM, MANPADS, DOCKS, BRIDGE_TANK, 
	BLACKHAWK, BUNKER, NUKE, SILO, ATGM, DEFENCES, SANDBAGS, RECON, MECH, TOS, 
	KOZAK, MAXXPRO, STRYKER, BTR, JEEP, 
	SQ_RIFLES, SQ_MG, SQ_AT, SQ_RECON, SQ_SAPPERS, SQ_MANPADS, SQ_MORTARS, SQ_SNIPERS, EXCAVATOR, 
	SQ_ATGM, SQ_SUPPORT, UGV, T72, BM13, SCUD, IED, SQ_SF, BUNKER_FORT, OUTPOST}
































const TUNNEL_FIXTURE_TOOLS: = [Tool.DUMP, Tool.CHARGE, Tool.TRAP_PUNJI, Tool.TRAP_WIRE, 
	Tool.TRAP_LOG, Tool.TRAP_DEADFALL, Tool.AID_POST, Tool.QUARTERS]

const TOOL_NAME: = ["TRENCH", "WIRE", "MINES", "CAMO NET", "TANK TRENCH", 
	"FORWARD BASE", "BARRACKS", "FACTORY", "RESEARCH", 
	"RIFLEMAN", "GUNNER", "MEDIC", "MARKSMAN", "DRONE OP", "UTILITY VEHICLE", "TANK", "GRAD", 
	"TECHNICAL", "2S35 HEAVY", "SUPPLY LORRY", "CONCRETE WALL", 
	"MORTAR TEAM", "HELIPAD", "HIND GUNSHIP", "TANK TRAPS", "MACHINE GUN", 
	"THE TOWER", "RPG", "MEDIC TENT", "MEDEVAC", "AMMO TRUCK", "ENGINEER", 
	"TUNNEL HATCH", "TUNNEL", 



	"LEOPARD 2", "BMP", "BRADLEY", 


	"RADAR TRUCK", 



	"SUPPLY DUMP", "C4 CHARGE", "PUNJI PIT", "TRIPWIRE", "SPIKE LOG", "DEADFALL", 


	"TUNNEL AID POST", "TUNNEL BARRACKS", 


	"AIR STRIKE", 


	"T-90", 




	"AIR DEFENCE", "MANPADS", 



	"THE DOCKS", 




	"BRIDGE TANK", 


	"BLACK HAWK", 


	"BUNKER", 




	"TACTICAL NUKE", 


	"MISSILE SILO", 


	"ATGM TEAM", 

	"DEFENCE LINE", 

	"SANDBAGS", 


	"RECON SQUAD", 


	"MECH SQUAD", 


	"TOS-1A", 


	"KOZAK-5", "MAXXPRO", 


	"STRYKER", "BTR-80", 

	"JEEP", 



	"RIFLE SQUAD", "MG TEAM", "AT TEAM", "RECON TEAM", "ENGINEERS", "MANPADS TEAM", 
	"MORTAR SECTION", "SNIPER PAIR", 

	"DIGGER", 

	"ATGM TEAM", 

	"SUPPORT SQUAD", 

	"LAND DRONE", 

	"T-72", 

	"KATYUSHA", 

	"SCUD", 

	"IED", 

	"SPECIAL FORCES", 

	"CONCRETE BUNKER", 

	"OUTPOST"]

































const TOOL_COST: = [0, 2, 4, 15, 26, int(SupplyNet.FOB_COST), 
	int(Facility.COST[Facility.Kind.BARRACKS]), 
	int(Facility.COST[Facility.Kind.FACTORY]), 
	int(Facility.COST[Facility.Kind.RESEARCH]), 














































































	34, 45, 42, 62, 102, 227, 672, 671, 195, 405, 135, 11, 















	125, 





















	300, 1552, 












	7, 









	34, 









	58, 









	56, 




	int(Facility.COST[Facility.Kind.MEDIC_TENT]), 42, 







	158, 




	45, 





	26, 4, 









	610, 421, 421, 



	285, 





	60, 16, 6, 5, 10, 12, 




	120, 130, 







	2000, 





	672, 








	285, 140, 


	int(Facility.COST[Facility.Kind.DOCKS]), 





	240, 






	1287, 




	72, 






	15000, 


	int(Facility.COST[Facility.Kind.SILO]), 







	1000, 


	3, 


	20, 



	300, 






	971, 



	2000, 


	205, 220, 

	215, 215, 


	150, 












	275, 190, 145, 420, 440, 400, 440, 600, 


	320, 



	1000, 


	60, 






	270, 

	672, 



	186, 



	1500, 




	70, 


	2310, 


	480, 


	100]

const OUTPOST_PLACE: = preload("res://scripts/ui/outpost_place.gd")


const TOOL_NOTE: = [
	"Dug by your nearest infantry.", 
	"Slows anyone crossing it. The enemy goes round once they see it.", 
	"Hidden until someone finds one.", 
	"Stops one drone strike on the dug bay under it.", 
	"A dug-in, netted position for your tank. Drag to face it.", 
	"Your men dig it. A supply road follows.", 
	"Trains infantry.", 
	"Builds vehicles.", 
	"Unlocks the marksman and the tank while it stands.", 
	"One rifleman. He joins the section that is short.", 
	"One machine gunner.", 
	"Treats the wounded.", 
	"Long-range rifleman. Needs research.", 
	"Flies FPV drones at what you point at. Out of the fight while he flies.", 
	"Carries ten inside and six on the roof.", 
	"Main battle tank. Needs research.", 
	"Rocket battery, thirty rounds out to 170 m.", 
	"Fast pickup with a twin heavy machine gun. Unarmoured.", 
	"Super-heavy artillery, four rounds out to 260 m once deployed.", 
	"A second lorry on a base's road.", 
	"Stops small arms. Three anti-armour hits bring it down.", 
	"Two men and a 60 mm mortar, 42 to 210 m.", 
	"Where gunships are bought, land and re-arm.", 
	"Gunship with rockets and a chin gun. One anti-armour hit brings it down.", 
	"Vehicles can't cross. Infantry fire over them.", 
	"A heavy machine gun on a tripod. Needs a man on it.", 
	"Six men on top see over every wall.", 
	"Anti-tank rocket man, three rounds.", 
	"Trains medevac men and heals the casualties they bring in.", 
	"Stretcher bearer. Brings the wounded and the dead back to the tent.", 
	"Parks where you send it and hands out ammunition.", 
	"Repairs tracks and tyres.", 
	"A shaft and ladder down to the tunnels.", 
	"Dug from inside in straight lines. Unseen from above.", 
	"Main battle tank. Needs research.", 
	"Tracked carrier with a cannon. Ten inside, six on the roof.", 
	"Tracked carrier with a cannon. Ten inside, six on the roof.", 
	"Sets up where you place it. Tanks are called in through it.", 
	"Ammunition crates in a trench, kept full by two porters.", 
	"Brings a stretch of tunnel down when blown.", 
	"A covered pit of stakes in a tunnel.", 
	"A grenade on a wire across a tunnel.", 
	"A spiked log that swings down a tunnel when tripped.", 
	"Drops a tunnel's roof on whoever trips it.", 
	"Beds, a doctor and two bearers underground.", 
	"Trains men underground.", 
	"Ten bombs along a lane you drag.", 
	"Main battle tank. Needs research.", 
	"Radar-guided missiles against gunships.", 
	"Shoulder-fired missiles against gunships.", 
	"A riverside depot. Unlocks the bridge tank.", 
	"Lays a 40 m bridge across a river.", 
	"Carries twelve and ropes them in. Two door gunners.", 
	"A roof over a dug trench. Drag to face it. Mortars and drones can't get in. Five tank rounds bring it down.", 
	"Built in your silo. Three minutes after, it launches at your target, and everyone sees the clock.", 
	"Builds and launches the nuke. Destroy one and its nuke goes with it.", 
	"Two men and a Spike missile launcher. Right-click them to set it up.", 
	"Hold and drag to face it, then draw it. A trench with its guns, nets and a bunker, then wire, tank traps, tank trenches and mines. Your men nearby build it, a stage at a time.", 
	"Sandbags along a dug trench's front, a loophole at each firing post. Rounds stop on the bags; your men fire through the slits. Click the trench.", 
	"A sniper and his spotter in ghillie suits. Stealth from their card; look through his thermal scope. Needs research.", 
	"A carrier and its fourteen men. The rocket men ride the roof; the squad mends its own tracks.", 
	"Twenty-four thermobaric rockets. Right-click it, click the places to hit, then FIRE. Short range. Needs research.", 
	"An armoured truck with a heavy machine gun. Carries eight men and four crates of ammunition. It takes more than one rocket.", 
	"A mine-resistant truck with a heavy machine gun. Carries seven men and four crates of ammunition. Slower than a pickup, and it takes three rockets.", 
	"An armoured carrier. Ten men in and out of a rear ramp, and a remote .50 cal aimed from inside.", 
	"An armoured carrier. Ten men in and out of its side doors, and a 14.5 mm machine gun in a turret.", 
	"The fastest thing on the ground. A driver and three riflemen, two standing in the back. All three shoot on the move.", 

	"Nine men: riflemen, two machine guns, a rocket, a medic, a marksman and a loader. Out of the barracks as one squad.", 
	"Five men round two machine guns. Holds ground.", 
	"Two anti-tank rocket men and a rifleman. Kills tanks up close.", 
	"A marksman, a drone operator and two riflemen. Sees first.", 
	"Four engineers and two riflemen. Repair your buildings and vehicles, and dig.", 
	"A shoulder-fired missile gunner and his rifleman. Against gunships.", 
	"Two mortars and their loaders, 42 to 210 m.", 
	"A sniper and his spotter in ghillie suits. Stealth from their card. Needs research.", 
	"Digs your trenches far quicker than men can and puts your buildings up faster. Built at a base or the factory.", 
	"A Spike missile launcher, its two men and a rifleman. Kills tanks from far off.", 
	"Three men with carbines, cheap and easily shaken. They build defences and tunnels a tenth quicker.", 
	"A robot with two mortar bombs strapped on. Drive it in close and DETONATE: a blast twice a TOS rocket's. One rocket stops it.", 
	"Main battle tank. Called in by your radar truck.", 
	"Rocket battery, seven rockets out to 136 m. Reloads fast, scatters wide. Called in by your radar truck.", "Ballistic missile, one at a time, anywhere on the map. A long set-up, then back to a base to re-arm. Called in by your radar truck.", 
	"A bomb dressed as rubbish. Drag out its trip wire as you place it; click it to DETONATE.", 
	"Five men at the top rank, parachuted in: a leader, a machine gunner, a sniper, an RPG man and a drone operator. Within 400 m of your bases. One team at a time.", 
	"A square of trench under a concrete roof: sixteen firing slits, four ways in by trench, very hard to break. A defence, not a base: no supply, nothing to capture. Right-click it with men held to man its slits.", 
	"A dug-in outpost in front of a forward base: two machine guns, sandbags, wire and an ammunition store. Its trench to the base is laid out with it and runners keep it stocked. Click a base to choose which one feeds it."]






const TOOL_FACILITY: = [-1, -1, -1, -1, -1, -1, 
	Facility.Kind.BARRACKS, Facility.Kind.FACTORY, Facility.Kind.RESEARCH, 
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 
	Facility.Kind.HELIPAD, -1, -1, -1, -1, -1, Facility.Kind.MEDIC_TENT, -1, -1, -1, 
	-1, -1, -1, -1, -1, -1, 
	-1, -1, -1, -1, -1, -1, 
	-1, -1, -1, 

	-1, 

	-1, -1, 

	Facility.Kind.DOCKS, 

	-1, 

	-1, 

	-1, 

	-1, 

	Facility.Kind.SILO, 

	-1, 

	-1, 

	-1, 

	-1, 

	-1, 

	-1, 

	-1, -1, 

	-1, -1, 

	-1, 

	-1, -1, -1, -1, -1, -1, -1, -1, 

	-1, 

	-1, 

	-1, 

	-1, 

	-1, 

	-1, -1, 

	-1, 

	-1, 

	-1, 

	-1]









const AREA_TOOLS: = [Tool.BUNKER_FORT, Tool.OUTPOST, Tool.TANKPIT, Tool.FOB, Tool.BARRACKS, Tool.FACTORY, 
	Tool.RESEARCH, Tool.HELIPAD, Tool.TOWER, Tool.MEDIC_TENT, Tool.SHAFT, Tool.DOCKS, 
	Tool.RADAR, Tool.DUMP, Tool.CHARGE, Tool.TRAP_PUNJI, Tool.TRAP_WIRE, 
	Tool.TRAP_LOG, Tool.TRAP_DEADFALL, Tool.AID_POST, Tool.QUARTERS, Tool.BUNKER, Tool.SILO, 
	Tool.SANDBAGS]




const DEFENCE_AREA_TOOLS: = [Tool.TANKPIT, Tool.TOWER, Tool.SHAFT, Tool.DUMP, 
	Tool.CHARGE, Tool.TRAP_PUNJI, Tool.TRAP_WIRE, Tool.TRAP_LOG, Tool.TRAP_DEADFALL, 
	Tool.AID_POST, Tool.QUARTERS, Tool.BUNKER, Tool.SANDBAGS]




const SUPPLY_TOOLS: = [Tool.FOB, Tool.BARRACKS, Tool.FACTORY, Tool.RESEARCH, 
	Tool.RIFLEMAN, Tool.GUNNER, Tool.MEDIC, Tool.MARKSMAN, Tool.DRONE, 
	Tool.MORTAR, Tool.APC, Tool.TANK, Tool.GRAD, Tool.TECHNICAL, 
	Tool.ARTILLERY, Tool.TRUCK, Tool.HELIPAD, Tool.HIND, Tool.ROCKET, 
	Tool.MEDIC_TENT, Tool.MEDEVAC, Tool.AMMO_TRUCK, Tool.ENGINEER, 
	Tool.LEOPARD, Tool.BMP, Tool.BRADLEY, Tool.RADAR, Tool.AIRSTRIKE, Tool.T90, 
	Tool.SAM, Tool.MANPADS, Tool.DOCKS, Tool.BRIDGE_TANK, Tool.BLACKHAWK, 

	Tool.NUKE, 

	Tool.SILO, 

	Tool.ATGM, 

	Tool.RECON, 

	Tool.MECH, 

	Tool.TOS, 

	Tool.KOZAK, Tool.MAXXPRO, 

	Tool.STRYKER, Tool.BTR, 

	Tool.JEEP, 

	Tool.SQ_RIFLES, Tool.SQ_MG, Tool.SQ_AT, Tool.SQ_RECON, Tool.SQ_SAPPERS, Tool.SQ_MANPADS, 
	Tool.SQ_MORTARS, Tool.SQ_SNIPERS, Tool.SQ_ATGM, Tool.SQ_SUPPORT, 

	Tool.EXCAVATOR, 

	Tool.UGV, 

	Tool.T72, 

	Tool.BM13, 

	Tool.SCUD, 

	Tool.SQ_SF]


















const UNIT_TOOLS: = [Tool.RIFLEMAN, Tool.GUNNER, Tool.MEDIC, Tool.MARKSMAN, 
	Tool.DRONE, Tool.MORTAR, Tool.APC, Tool.TANK, Tool.GRAD, Tool.TECHNICAL, 
	Tool.ARTILLERY, Tool.TRUCK, Tool.HIND, Tool.ROCKET, Tool.MEDEVAC, 
	Tool.AMMO_TRUCK, Tool.ENGINEER, Tool.LEOPARD, Tool.BMP, Tool.BRADLEY, 


	Tool.AIRSTRIKE, 

	Tool.T90, 


	Tool.SAM, Tool.MANPADS, 

	Tool.BRIDGE_TANK, 

	Tool.BLACKHAWK, 

	Tool.NUKE, 

	Tool.ATGM, 

	Tool.RECON, 

	Tool.MECH, 

	Tool.TOS, 

	Tool.KOZAK, Tool.MAXXPRO, 

	Tool.STRYKER, Tool.BTR, 

	Tool.JEEP, 


	Tool.SQ_RIFLES, Tool.SQ_MG, Tool.SQ_AT, Tool.SQ_RECON, Tool.SQ_SAPPERS, Tool.SQ_MANPADS, 
	Tool.SQ_MORTARS, Tool.SQ_SNIPERS, Tool.SQ_ATGM, Tool.SQ_SUPPORT, 

	Tool.EXCAVATOR, 

	Tool.UGV, 

	Tool.T72, 

	Tool.BM13, 

	Tool.SCUD, 

	Tool.SQ_SF]






const _TOOL_TRAINER: = [-1, -1, -1, -1, -1, -1, -1, -1, -1, 
	Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, 
	Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, 
	Facility.Kind.FACTORY, Facility.Kind.FACTORY, Facility.Kind.FACTORY, 
	Facility.Kind.FACTORY, Facility.Kind.FACTORY, -1, -1, 





	Facility.Kind.BARRACKS, 







	-1, Facility.Kind.HELIPAD, -1, -1, -1, 

	Facility.Kind.BARRACKS, 

	-1, Facility.Kind.MEDIC_TENT, 


	-1, 

	Facility.Kind.BARRACKS, 

	-1, -1, 

	Facility.Kind.FACTORY, Facility.Kind.FACTORY, Facility.Kind.FACTORY, 

	-1, 

	-1, -1, -1, -1, -1, -1, -1, -1, 

	Facility.Kind.HELIPAD, 

	Facility.Kind.FACTORY, 

	Facility.Kind.FACTORY, Facility.Kind.BARRACKS, 

	-1, 


	Facility.Kind.FACTORY, 

	Facility.Kind.HELIPAD, 

	-1, 


	Facility.Kind.SILO, 

	-1, 


	Facility.Kind.BARRACKS, 

	-1, 


	-1, 


	Facility.Kind.BARRACKS, 


	Facility.Kind.FACTORY, 

	Facility.Kind.FACTORY, 

	Facility.Kind.FACTORY, Facility.Kind.FACTORY, 

	Facility.Kind.FACTORY, Facility.Kind.FACTORY, 

	Facility.Kind.FACTORY, 


	Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, 
	Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, Facility.Kind.BARRACKS, 

	Facility.Kind.FACTORY, 

	Facility.Kind.BARRACKS, 

	Facility.Kind.BARRACKS, 

	Facility.Kind.FACTORY, 

	Facility.Kind.FACTORY, 

	Facility.Kind.FACTORY, 1, 

	-1, 

	Facility.Kind.BARRACKS, 

	-1, 

	-1]


static var TOOL_TRAINER: Array = _trainers()

static var old_city_cards: bool = UserArgs.args.has("--oldcitycards")






const OFF_THE_TAB: = [Tool.TOWER, Tool.DUMP, Tool.SANDBAGS, Tool.DEFENCES]
static var old_defence_cards: bool = UserArgs.args.has("--olddefencecards")


static func _trainers() -> Array:
	var t: Array = _TOOL_TRAINER.duplicate()
	if UserArgs.args.has("--nosilo") or UserArgs.args.has("--oldnukedrop"):
		t[Tool.NUKE] = Facility.Kind.HELIPAD
	return t
const TOOL_UNIT: = [-1, -1, -1, -1, -1, -1, -1, -1, -1, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, 
	SoldierClass.Kind.MEDIC, SoldierClass.Kind.MARKSMAN, 
	SoldierClass.Kind.DRONE, 
	Vehicle.Kind.APC, Vehicle.Kind.TANK, Vehicle.Kind.GRAD, Vehicle.Kind.TECHNICAL, 
	Vehicle.Kind.ARTILLERY, -1, -1, SoldierClass.Kind.MORTAR, 
	-1, Vehicle.Kind.HIND, -1, -1, -1, 
	SoldierClass.Kind.ROCKET, -1, SoldierClass.Kind.MEDEVAC, -1, 
	SoldierClass.Kind.ENGINEER, -1, -1, 
	Vehicle.Kind.LEOPARD, Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, -1, 
	-1, -1, -1, -1, -1, -1, -1, -1, 

	SupplyNet.AIRSTRIKE_UNIT, 
	Vehicle.Kind.T90, 
	Vehicle.Kind.SAM, SoldierClass.Kind.MANPADS, 

	-1, 
	Vehicle.Kind.BRIDGE, 
	Vehicle.Kind.BLACKHAWK, 

	-1, 


	SupplyNet.NUKE_UNIT, 

	-1, 

	SoldierClass.Kind.ATGM, 

	-1, 

	-1, 

	SoldierClass.Kind.SNIPER, 


	SupplyNet.MECH_UNIT, 
	Vehicle.Kind.TOS, 
	Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO, 
	Vehicle.Kind.STRYKER, Vehicle.Kind.BTR, 
	Vehicle.Kind.JEEP, 



	220, 221, 222, 223, 224, 225, 226, 227, 
	Vehicle.Kind.EXCAVATOR, 

	228, 

	229, 

	Vehicle.Kind.UGV, 

	Vehicle.Kind.T72, 

	Vehicle.Kind.BM13, 

	Vehicle.Kind.SCUD, 

	-1, 

	230, 

	-1, 

	-1]

























const TOOL_TECH: = [false, false, false, false, false, false, false, false, 
	false, false, false, false, true, false, false, true, false, false, true, 
	false, false, false, false, false, false, false, false, false, false, false, 
	false, false, false, false, 

	true, false, false, 

	false, 

	false, false, false, false, false, false, false, false, 

	false, 

	true, 


	false, false, 

	false, 

	false, 

	false, 

	false, 



	false, 


	false, 


	false, 

	false, 

	false, 


	true, 

	false, 

	true, 

	false, false, 

	false, false, 

	false, 



	false, false, false, false, false, false, false, true, 

	false, 

	false, 

	false, 

	false, 

	true, 

	false, true, 

	false, 

	false, 

	false, 

	false]








const TOOL_CAT: = [
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 


	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.BUILDINGS, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.VEHICLES, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.INFANTRY, 
	BuildRing.Cat.DEFENCES, 
	BuildRing.Cat.BUILDINGS, 
]

const COST: = 3





const FORTIFY_COST: = 20



const HESCO_TAKE: = preload("res://scripts/ui/hesco_take.gd")

const BUNKER_SCRIPT: = preload("res://scripts/world/bunker.gd")


const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")

const HC_ALERTS: = preload("res://scripts/ui/high_command_alerts.gd")
const NUKE_CLOCK: = preload("res://scripts/ui/nuke_countdown.gd")

const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")

const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")

const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")
const SCOPE_VIEW: = preload("res://scripts/weapons/scope_view.gd")

const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")


const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")

const IED_PLACE: = preload("res://scripts/ui/ied_place.gd")

var _hc_alerts: CanvasLayer = null
var _nuke_clock: CanvasLayer = null

var game: Node = null
var trench: TrenchNet = null









var net_mouse = null
var net_says = null





var stage_pointer: = Vector2.INF
















var spectating: = false


var out_watching: = false



var team: = 0



var force: = 0




var orders_only: = false




var claim_hulls: = false











var free_strikes: = false

var build_mode: = false
var tool: int = Tool.TRENCH
var sandbags: = 240


const FREE_BUILD: = 1000000000

var selected: = -1



















var squad_held: = false

var verb: int = Squad.Cmd.MOVE




var selected_men: Array = []







var selected_vehicles: Array = []

var _boxing: = false
var _box_from: = Vector2.ZERO
var _box_to: = Vector2.ZERO
var _overlay: Control = null

var _site_tags: SiteTags = null


var _ui_overlay: Control = null


var _reticle: AttackReticle = null

const POINTER_MARKS: = preload("res://scripts/ui/pointer_marks.gd")
var _pointer_marks: Control = null






const MARKS_LAYER: = 7
const SHARP_LAYER: = 9








var _picking: DroneOperator = null
var _pick_radius: = FPVDrone.NOTICE_RANGE

const PICK_MIN: = 10.0
const PICK_MAX: = 180.0
const PICK_STEP: = 8.0
static var PICK_COL: = Color(0.3, 0.86, 0.9, 0.85)
























var _aiming = null:
	set(v):
		_aiming = v


		_aim_smoke = false

		_aim_air = false


var _aim_smoke: = false

var smoke_screens: = 0



var _aim_air: = false
var _circle_air: = false
var air_circles: = 0







var _dropping: Array = []





const DROP_SPACING: = 44.0


const DROP_ROW: = 4

const DROP_RING: = 5.5
static var DROP_COL: = Color(0.45, 1.0, 0.55, 0.95)
var _aim_radius: = GradLauncher.SHEAF_MIN
static var FIRE_COL: = Color(1.0, 0.44, 0.2, 0.92)
static var FIRE_BAD_COL: = Color(0.62, 0.62, 0.66, 0.55)


static var SMOKE_COL: = Color(0.3, 0.62, 1.0, 0.95)


const AIM_STEP: = 6.0































static var fire_draw_on: = not UserArgs.args.has("--nofiredraw")












static var right_fire_on: bool = UserArgs.args.has("--oldrightfire")


static var gauges_on: = not UserArgs.args.has("--nogauges")


var _fire_press: = Vector2.INF
var _fire_from: = Vector3.INF
var _fire_drag: = false
var _fire_bat = null


















static var fire_card_on: = not UserArgs.args.has("--nofirecard")












static var standing_fire_on: = not UserArgs.args.has("--nostandingfire")


var _standing: Array = []
var _standing_scan: = -10.0
const STANDING_SCAN: = 0.3

var _fire_left: = false

var _fire_all: = false


var tos_plan: TosFirePlan = null

var _fire_pulses: Array = []
const PULSE_S: = 0.9



var _fire_on_unit: Node3D = null
const GUN_MARK_MAN: = 1.8

const FIRE_DOTS: = 30






static var DRONE_FRIEND_COL: = Color(0.32, 0.92, 0.44, 0.55)
static var DRONE_ENEMY_COL: = Color(0.98, 0.24, 0.2, 0.66)












static var BOARD_COL: = Color(0.45, 1.0, 0.55, 0.92)










static var MEDIC_COL: = Color(0.1, 0.8, 0.42, 0.97)
static var MEDIC_RIM: = Color(0.97, 0.98, 0.96, 0.95)







static var BUILD_COL: = Color(1.0, 0.78, 0.28, 0.95)




const BUILD_CLICK: = 5.0




const LINE_CLICK: = 1.8
static var old_work_click: bool = UserArgs.args.has("--oldworkclick")










static var GARRISON_COL: = Color(0.45, 1.0, 0.55, 0.92)




















static var ATTACK_COL: = Color(0.72, 0.05, 0.02, 0.95)




const ATTACK_PICK_PIXELS: = 30.0









const PER_WINDOW: = 2




const THREAT_PROBE: = 5.0








const THREAT_WEIGHT: = 5.0


const WINDOW_SPREAD: = 6.5
const SPREAD_PENALTY: = 0.9

var _panel: DronePanel = null
var _build_ring: BuildRing = null



var _ride_menu: RideMenu = null


var _fort_menu: FortifyMenu = null
var _fort_b = null
var _fort_men: Array = []





var _block_look: = -1
var _block_click: = Vector3.INF
var _ride_at: Vehicle = null


var _stance_menu: StanceMenu = null
var _ghosts: StanceGhosts = null




var _ghost_plan: Array = []







var _pend_men: = {}
var _pend_hulls: = {}
const PEND_MS: = 2500
static var net_pending_on: bool = not UserArgs.args.has("--nonetpending")
var _ghost_at: = Vector3.INF
var _ghost_face: = Vector3.ZERO
var _ghost_sel: = 0
var _ghost_ms: = 0



var _defend_press: = Vector3.INF
var _defend_screen: = Vector2.INF
var _defend_face: = Vector3.ZERO





var _defend_hulls: = false


var _defend_ms: = 0


var _arrival_cache: = {}
var _arrival_frame: = -1
var _arrival_left: = 0
const ARRIVAL_ROUTES_A_FRAME: = 3
const ARRIVAL_CHORD: = 8.0



const HULL_GHOSTS: = preload("res://scripts/ui/hull_ghosts.gd")

const SQUAD_BOOK: = preload("res://scripts/core/squad_book.gd")

const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")
const SQUAD_FORMATION: = preload("res://scripts/ai/squad_formation.gd")
const SQUAD_BAR: = preload("res://scripts/ui/squad_bar.gd")


const UNIT_MARKS: = preload("res://scripts/ui/unit_marks.gd")
const UNIT_ROSTER: = preload("res://scripts/ui/unit_roster.gd")

const CONTROL_GROUPS: = preload("res://scripts/core/control_groups.gd")
const SQUAD_HULLS: = preload("res://scripts/ai/squad_hulls.gd")
const HULL_GROUPS: = preload("res://scripts/core/hull_groups.gd")

const FIELD_ORDER: = preload("res://scripts/ai/field_order.gd")

const STANDING: = preload("res://scripts/ai/standing_order.gd")

const ASSAULT_PLAY: = preload("res://scripts/ai/assault_play.gd")

const AMMO_ORDERS: = preload("res://scripts/ai/ammo_orders.gd")

const HULL_READOUT: = preload("res://scripts/ui/hull_readout.gd")
const REARM_MARK: = preload("res://scripts/ui/rearm_mark.gd")


const UI_GUIDE: = preload("res://scripts/ui/ui_guide.gd")
var _squad_bar: SQUAD_BAR = null

var _unit_marks: UNIT_MARKS = null
var _unit_roster: UNIT_ROSTER = null
var _hull_ghosts: HULL_GHOSTS = null


var _hull_ghost_plan: Array = []
var _hull_ghost_face: = Vector3.ZERO
var _hull_ghost_ms: = 0


static var hull_face_on: = not UserArgs.args.has("--nohullface")















static var face_all_on: bool = not UserArgs.args.has("--oldtrackface")


const WHEEL_PARK: = preload("res://scripts/vehicles/wheel_park.gd")
const HOLD_GHOST_MS: = 220













var _nest_face: = Vector3.ZERO
var _nest_press: = Vector2.INF
var _nest_ghost: MultiMeshInstance3D = null
var _nest_ghost_mat: ShaderMaterial = null
var _nest_xray_mat: ShaderMaterial = null
var _nest_ok: = true
var _nest_appear: = 1.0




var _nest_site: Dictionary = {}
var _nest_site_from: = Vector2i(-9999, -9999)





var _nest_asked: = Vector3.INF
const NEST_ASK_MOVE: = 0.3
static var nest_follow_on: = not UserArgs.args.has("--oldnestsnap")
var _nest_ghost_gun: MultiMeshInstance3D = null
var _nest_ghost_lip: = false

var _nest_why: = ""



var _rts_sidebar: RtsSidebar = null

var order_drag = null

var _hold_was_live: = false


const GUN_PANEL: = preload("res://scripts/ui/gun_panel.gd")
const BORROWED: = preload("res://scripts/ui/borrowed_hand.gd")
const ORDER_DRAG: = preload("res://scripts/ui/order_drag.gd")
const HOLD_WATCH: = preload("res://scripts/ui/hold_fire_watch.gd")


func order_drag_of():
	if order_drag == null:
		order_drag = ORDER_DRAG.new(self)
	return order_drag





var atgm_drag = null
const ATGM_DRAG: = preload("res://scripts/ui/atgm_place.gd")


func atgm_drag_of():
	if atgm_drag == null:
		atgm_drag = ATGM_DRAG.new(self)
	return atgm_drag






var way_back_drag = null
const WAY_BACK_DRAG: = preload("res://scripts/ui/way_back_drag.gd")
const WAY_BACK: = preload("res://scripts/vehicles/way_back.gd")


func way_back_drag_of():
	if way_back_drag == null:
		way_back_drag = WAY_BACK_DRAG.new(self)
	return way_back_drag

var _dragging: = false
var _erasing: = false



var _rpress: = Vector2.ZERO
var _rdrag: = false





const ERASE_PX: = 24.0
const ERASE_STANDING_PX: = 72.0
static var old_wobble: = UserArgs.args.has("--oldrightwobble")
var _rdrag_far: = false


var _last_click: = {}


const UNDO_CLICK_MS: = 1000
var _from: = Vector2i(-9999, -9999)
var _hover: = Vector2i(-9999, -9999)



var _brush_raw: = PackedVector2Array()
var _erase_path: = PackedVector2Array()
var _brush: = {}
var _brush_flags: = PackedByteArray()
var _brush_ok: = false
var _brush_cost: = 0
var _brush_kind: = 0
var _brush_style: = 0
var _brush_flip: = false
var _brush_t: = 0.0


var _brush_gaps: Array = []
var _brush_gaps_shown: = false
var _brush_fits: = {}


var _brush_hand: = 0



var _defence_raw: = PackedVector2Array()
var _defence_face: = Vector2.ZERO
var _defence_kit: = DefenceLine.KIT_ALL
var _defence: = DefenceBrush.new()
var _defence_works: = DefenceWorks.new()
var _ghost: MeshInstance3D
var _marks: MeshInstance3D

var _ink: OrderInk = null
var _ghost_mat: StandardMaterial3D


func setup(g: Node) -> void :
	game = g
	trench = g.trench

	_ghost_mat = StandardMaterial3D.new()
	_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ghost_mat.vertex_color_use_as_albedo = true
	_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ghost_mat.no_depth_test = true

	_ghost = MeshInstance3D.new()
	_ghost.material_override = _ghost_mat
	_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


	_ghost.layers = 1 | TunnelNet.LAYER
	add_child(_ghost)

	_marks = MeshInstance3D.new()
	_marks.mesh = ImmediateMesh.new()
	_marks.material_override = _ghost_mat
	_marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marks.layers = 1 | TunnelNet.LAYER
	add_child(_marks)


	if not OrderInk.old:
		_ink = OrderInk.new()
		_ink.layers = 1 | TunnelNet.LAYER
		add_child(_ink)







	var cl: = CanvasLayer.new()
	cl.layer = MARKS_LAYER
	add_child(cl)



	_site_tags = SiteTags.new()
	_site_tags.command = self
	cl.add_child(_site_tags)


	cl.add_child(preload("res://scripts/ui/post_marks.gd").new(self))
	cl.add_child(preload("res://scripts/ui/world_tags.gd").new(self))
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_badges)
	_overlay.draw.connect(_draw_rally)

	ScreenFit.allow_off(_overlay)
	cl.add_child(_overlay)





	var sharp: = CanvasLayer.new()
	sharp.layer = SHARP_LAYER
	add_child(sharp)
	_ui_overlay = Control.new()
	_ui_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(_ui_overlay)
	_ui_overlay.draw.connect(_draw_box)
	_ui_overlay.draw.connect(_draw_area_why)
	_ui_overlay.draw.connect(_draw_board_why)
	_ui_overlay.draw.connect(_draw_mount_top)
	_ui_overlay.draw.connect(_draw_pit_why)
	_ui_overlay.draw.connect(TrenchMarkers.draw_gaps.bind(self))
	_ui_overlay.draw.connect(_draw_bridge_why)

	_ui_overlay.draw.connect(_draw_nest_why)
	_ui_overlay.draw.connect(_draw_fire_words)
	_ui_overlay.draw.connect(_draw_strike_words)
	_ui_overlay.draw.connect(_draw_drone_words)
	_ui_overlay.draw.connect(_draw_nuke_words)

	_ui_overlay.draw.connect(_draw_sf_words)
	_ui_overlay.draw.connect(_draw_note)
	sharp.add_child(_ui_overlay)


	if not spectating and not AttackReticle.old:
		_reticle = AttackReticle.new()
		_reticle.name = "AttackReticle"
		_reticle.command = self
		sharp.add_child(_reticle)
		if POINTER_MARKS.on:
			_pointer_marks = POINTER_MARKS.new()
			_pointer_marks.name = "PointerMarks"
			_pointer_marks.set("command", self)
			sharp.add_child(_pointer_marks)




	_panel = DronePanel.new()
	_panel.name = "DronePanel"
	add_child(_panel)
	_panel.pick_area_requested.connect(_begin_pick)
	_panel.launch_requested.connect(_relaunch)
	_panel.stand_down_requested.connect(_stand_down)
	_panel.fly_requested.connect(_fly_fpv)





	var rl: = CanvasLayer.new()
	rl.layer = 11
	add_child(rl)
	_build_ring = BuildRing.new()
	_build_ring.name = "BuildRing"
	rl.add_child(_build_ring)
	_build_ring.chose.connect( func(a) -> void : _with_hand(_ring_chose, [a]))
	_build_ring.dismissed.connect(_ring_dismissed)




	_build_ring.refresh.connect(_ring_refresh)




	_ride_menu = RideMenu.new()
	rl.add_child(_ride_menu)
	_ride_menu.chose.connect( func(a) -> void : _with_hand(_ride_chose, [a]))
	_ride_menu.dismissed.connect(_ride_dismissed)

	_fort_menu = FortifyMenu.new()
	rl.add_child(_fort_menu)
	_fort_menu.chose.connect( func(a) -> void : _with_hand(_fort_chose, [a]))
	_fort_menu.dismissed.connect( func() -> void :
		_fort_b = null
		_fort_men = [])



	_stance_menu = StanceMenu.new()
	rl.add_child(_stance_menu)
	_stance_menu.chose.connect(_stance_chose)
	_ghosts = StanceGhosts.new()
	add_child(_ghosts)
	_ui_overlay.draw.connect(_draw_stance_chip)

	_ui_overlay.draw.connect(CommandRows.draw_echo.bind(self))
	_ui_overlay.draw.connect(HOLD_WATCH.draw.bind(self))
	_hull_ghosts = HULL_GHOSTS.new()
	add_child(_hull_ghosts)



	if CampaignBuild.timing:
		await CampaignBuild.point(&"cmd_ring", CampaignBuild.SLICE_US)






	if g.supply != null and not spectating and ( not Hunt.on or DefendCards.console()) and not RoyaleRules.on:
		_rts_sidebar = RtsSidebar.new()
		_rts_sidebar.name = "RtsSidebar"
		add_child(_rts_sidebar)
		_rts_sidebar.setup(g, self)
		_rts_sidebar.tool_requested.connect( func(a) -> void : _with_hand(_sidebar_chose, [a]))
		_rts_sidebar.cancel_requested.connect(_sidebar_cancel)
		_rts_sidebar.help_requested.connect(_open_help)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"cmd_sidebar")




	if g.supply != null:
		tool = Tool.FOB



	_fob_menu = FobMenu.new()
	rl.add_child(_fob_menu)
	_fob_menu.buy_requested.connect(_fob_buy)
	_fob_menu.ammo_requested.connect(_fob_buy_ammo)
	_fob_menu.digger_requested.connect(_fob_buy_digger)
	_fob_menu.dismissed.connect(_fob_dismissed)

	_post_panel = OutpostPanel.new()
	rl.add_child(_post_panel)
	_post_panel.runner_requested.connect(_post_buy_runner)
	_post_panel.medevacs_requested.connect(_post_buy_medevacs)
	_post_panel.dismissed.connect(_fob_dismissed)

	_tent_menu = TentMenu.new()
	rl.add_child(_tent_menu)


	_site_menu = SiteMenu.new()
	_site_menu.refund_of = site_refund
	_site_menu.stake_refund_of = stake_refund
	rl.add_child(_site_menu)
	_site_menu.cancel_requested.connect(_site_cancel)
	_site_menu.stake_cancel_requested.connect(TrenchMarkers.panel_cancel.bind(self))

	_trench_bar = TrenchBar.new()
	_trench_bar.cmd = self
	rl.add_child(_trench_bar)



	if not spectating:
		_hover_plate = HoverPlate.new()
		_hover_plate.name = "HoverPlate"
		_hover_plate.command = self
		add_child(_hover_plate)


		_dossier = Dossier.new()
		_dossier.name = "Dossier"
		_dossier.command = self
		add_child(_dossier)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"cmd_plates")


	_nuke_clock = NUKE_CLOCK.new()
	_nuke_clock.command = self
	_nuke_clock.game = g
	add_child(_nuke_clock)




	_hc_alerts = HC_ALERTS.new()
	_hc_alerts.command = self
	_hc_alerts.game = g
	add_child(_hc_alerts)




	if g.supply != null and not spectating:
		_help_panel = HelpPanel.new()
		_help_panel.name = "HelpPanel"


		if not g.locked:
			_help_panel.keys_hint = "F4  unit UI on or off: everything over your units, the marks, badges, "\
			+ "status words and speech bubbles.\n"\
			+ "0  the same, with no tenth squad.   \\  speech bubbles alone."
		add_child(_help_panel)
		if (g.locked or g.menu != null) and DisplayServer.get_name() != "headless":
			_help_panel.arm_first_time()
		if CampaignBuild.timing:
			await CampaignBuild.point(&"cmd_help")






	if ( not spectating or g.sandbox != null) and UI_GUIDE.enabled:
		_guide = UI_GUIDE.new()
		_guide.name = "UiGuide"
		add_child(_guide)
		_guide.setup(g, self)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"cmd_guide")



	elif g.supply != null and not spectating and Tutorial.enabled and g.get("survival") == null:
		_tutorial = Tutorial.new()
		_tutorial.name = "Tutorial"
		add_child(_tutorial)
		_tutorial.setup(g, self, _rts_sidebar)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"cmd_tutorial")





	if not spectating and UNIT_MARKS.on:
		CONTROL_GROUPS.clear()
		HULL_GROUPS.clear()
		_unit_marks = UNIT_MARKS.new()
		_unit_marks.name = "UnitMarks"
		_unit_marks.command = self
		add_child(_unit_marks)
		_unit_roster = UNIT_ROSTER.new()
		_unit_roster.name = "UnitRoster"
		_unit_roster.command = self
		_unit_roster.marks = _unit_marks
		add_child(_unit_roster)
	elif not spectating and squads_on:
		_squad_bar = SQUAD_BAR.new()
		_squad_bar.name = "SQUAD_BAR"
		_squad_bar.command = self
		add_child(_squad_bar)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"cmd_squadbar")



	if g.supply != null and not spectating and ArmyBar.enabled:
		_army_bar = ArmyBar.new()
		_army_bar.name = "ArmyBar"
		_army_bar.command = self
		add_child(_army_bar)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"cmd_armybar")




	_glow_mat = _ghost_mat.duplicate()
	_glow = MeshInstance3D.new()
	_glow.material_override = _glow_mat
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow.visible = false
	add_child(_glow)



	if g.supply != null and not spectating and BuildMask.enabled():
		build_mask = BuildMask.new()
		build_mask.setup(g, self)
		add_child(build_mask)



var _fob_menu: FobMenu = null

var _post_panel: OutpostPanel = null
var _tent_menu: TentMenu = null

var _site_menu: SiteMenu = null
var _trench_bar: TrenchBar = null

var _hover_plate: HoverPlate = null
var _dossier: Dossier = null

var _army_bar: ArmyBar = null

var _help_panel: HelpPanel = null

var _guide: CanvasLayer = null

var _tutorial: Tutorial = null


func _open_help() -> void :
	if _help_panel == null:
		return
	if _help_panel.is_open():
		_help_panel.close()
	else:
		_help_panel.open()





func hover_target() -> Object:

	var m = _man_for_click()
	if m != null:
		return m
	var v: = _vehicle_for_click()
	if v != null:
		return v
	var e = _enemy_under_mouse()
	if e != null:
		return e
	var ev: = _enemy_vehicle_under_mouse()
	if ev != null:
		return ev
	var f: = _fob_under_mouse()
	if f != null:
		return f
	var opost: = _post_under_mouse()
	if opost != null:
		return opost
	var fac: = _facility_under_mouse()
	if fac != null:
		return fac
	return _structure_under_mouse()



func is_gesturing() -> bool:
	return _boxing or _dragging or _strike_drag



func console_width() -> int:
	if _rts_sidebar != null and is_instance_valid(_rts_sidebar) and _rts_sidebar.visible:
		return int(RtsSidebar.PANEL_W + RtsSidebar.EDGE_PAD)
	return 0





func panel_rects(with_foot: = true) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for p in [_rts_sidebar, _squad_bar, _unit_roster, _dossier]:
		if p != null and is_instance_valid(p):
			var r: Rect2 = p.used_rect()
			if r.has_area():
				out.append(r)


	if with_foot and _dossier != null and is_instance_valid(_dossier) and _dossier.has_method(&"foot_rect"):
		var fr: Rect2 = _dossier.foot_rect()
		if fr.has_area():
			out.append(fr)

	var sbx = game.get("sandbox") if game != null else null
	if sbx != null and is_instance_valid(sbx) and sbx.get("mind") != null and is_instance_valid(sbx.mind):
		for r: Rect2 in sbx.mind.used_rects():
			out.append(r)
	return out





func select_units(men: Array, hulls: Array, additive: bool) -> void :
	squad_held = false
	_drop_fob()
	if not additive:
		selected_men.clear()
		selected_vehicles.clear()
		_held_with.clear()
	var added: = false
	for m in men:
		if is_instance_valid(m) and not selected_men.has(m) and _mine(m):
			selected_men.append(m)
			added = true
	for v in hulls:
		if is_instance_valid(v) and not selected_vehicles.has(v) and _mine(v):
			selected_vehicles.append(v)
			added = true
	if added:
		_say(RadioChatter.Act.SELECT)
	_follow_selection()





func tool_hull(t: int) -> int:

	if t == Tool.MECH:
		return MECH_SQUAD.carrier_kind(team)
	if t < 0 or t >= TOOL_TRAINER.size() or TOOL_TRAINER[t] != Facility.Kind.FACTORY:
		return -1
	var k: int = TOOL_UNIT[t]
	if game != null and game.has_method("rts_hull_kind"):
		k = game.rts_hull_kind(k, team)
	return k



const M119_NOTE: = "Towed 105 mm howitzer on its truck, eight rounds, laid by hand by its two men."



static func name_of(t: int) -> String:
	if t == Tool.ARTILLERY and M35Truck.on:
		return "M119 HOWITZER"
	return TOOL_NAME[t]


static func tool_note(t: int) -> String:
	if t == Tool.ARTILLERY and M35Truck.on:
		return M119_NOTE
	return TOOL_NOTE[t]





func tool_label(t: int) -> String:

	if t == Tool.MECH:
		return TOOL_NAME[t]

	if t == Tool.FOB and game != null and game.supply != null and game.supply.hq_due_now(team):
		return "HQ"

	if t == Tool.SAM:
		return SamHull.label(Game.faction_of(team))

	if t == Tool.HIND:
		return Helicopter.gunship_label(Game.faction_of(team))

	if t == Tool.ARTILLERY and M35Truck.on:
		return "M119 HOWITZER"
	var k: = tool_hull(t)
	if k >= 0 and k != TOOL_UNIT[t]:
		return Vehicle.KIND_NAME[k]
	return TOOL_NAME[t]





var _glow: MeshInstance3D = null


var build_mask: BuildMask = null
var _glow_mat: StandardMaterial3D = null
var _glow_key: = ""
var _glow_t: = 0.0









func budget() -> int:
	if game != null and game.supply != null:

		return int(game.supply.balance(team, force))
	return sandbags




func charge(amount: int) -> bool:
	if amount <= 0:
		return true
	if game != null and game.supply != null:
		return game.supply.spend(team, float(amount), force)
	if sandbags < amount:
		return false
	sandbags -= amount
	return true



func refund(amount: int) -> void :
	if amount <= 0:
		return
	if game != null and game.supply != null:
		game.supply.credit(team, float(amount), force)
	else:
		sandbags += amount



func area_tool() -> bool:
	return tool in AREA_TOOLS



static func unit_tool(t: int) -> bool:
	return t in UNIT_TOOLS



func tool_available(t: int) -> bool:


	if orders_only:
		return false


	if t in OFF_THE_TAB and not old_defence_cards:
		return false


	if game != null and game.get("survival") != null and not t in Survival.TOOLS:
		return false


	if game != null and game.get("campaign") != null and not t in Campaign.TOOLS:
		return false

	if DefendCards.sells(team, t):
		return true
	if Hunt.on and not Hunt.offers(t):
		return false
	if RoyaleRules.on and not RoyaleRules.offers(t):
		return false

	if preload("res://scripts/modes/infantry_mode.gd").is_out(t):
		return false

	if t == Tool.HELIPAD and CityAssault.units():
		return false


	if CityAssault.units() and not old_city_cards and t < TOOL_TRAINER.size() and int(TOOL_TRAINER[t]) == Facility.Kind.HELIPAD:
		return false

	if t == Tool.DEFENCES and not brush_ready():
		return false


	if t == Tool.BUNKER_FORT and ( not HescoFob.on or not FobBunker.enabled or game == null or game.get("supply") == null):
		return false

	if t == Tool.OUTPOST and ( not Outpost.on or game == null or game.get("supply") == null or trench == null or trench.runs == null):
		return false


	if t == Tool.DRONE and game != null and game.get("cfg") != null\
	and not bool(game.get("cfg").get("drones")):
		return false

	if (t == Tool.MEDIC_TENT or t == Tool.MEDEVAC) and not MedicTent.enabled():
		return false


	if t == Tool.MEDIC and game != null and game.supply != null\
	and MedicTent.medics_tent_only():
		return false

	if t == Tool.AMMO_TRUCK and not AmmoTruck.enabled:
		return false




	if (t == Tool.DOCKS or t == Tool.BRIDGE_TANK) and ( not DocksVisual.enabled() or game == null
			or game.get("arena") == null or game.arena.water == null
			or game.arena.water.rivers.is_empty()):
		return false

	if (t == Tool.SHAFT or t == Tool.TUNNEL)\
	and ( not TunnelNet.enabled or game == null or game.get("tunnels") == null):
		return false


	if (t == Tool.SHAFT or t == Tool.TUNNEL) and not Faction.can_tunnel(Game.faction_of(team)):
		return false





	if t in TUNNEL_FIXTURE_TOOLS and t != Tool.DUMP and ( not TunnelNet.enabled or game == null
			or game.get("tunnels") == null or not Faction.can_tunnel(Game.faction_of(team))):
		return false


	if t in [Tool.TRAP_PUNJI, Tool.TRAP_WIRE, Tool.TRAP_LOG, Tool.TRAP_DEADFALL]\
	and not TunnelTrap.enabled:
		return false






	if t == Tool.MECH:
		if not MECH_SQUAD.fields(team):
			return false
	elif t < TOOL_TRAINER.size() and TOOL_TRAINER[t] == Facility.Kind.FACTORY\
	and not Faction.fields(Game.faction_of(team), TOOL_UNIT[t]):
		return false

	if (t == Tool.STRYKER or t == Tool.BTR) and TOOL_UNIT[t] != Faction.apc_kind(Game.faction_of(team)):
		return false


	if t == Tool.HIND and not Faction.fields_role(Game.faction_of(team), Vehicle.Kind.HIND):
		return false

	if t == Tool.BLACKHAWK and not Faction.fields(Game.faction_of(team), Vehicle.Kind.BLACKHAWK):
		return false

	if t == Tool.EXCAVATOR and not DiggerWork.enabled:
		return false

	if t == Tool.ATGM and not ATGM_TEAM.enabled:
		return false

	if t == Tool.RECON and not RECON_TEAM.enabled:
		return false



	if t == Tool.MANPADS and not Faction.MANPADS[clampi(Game.faction_of(team), 0, 
			Faction.MANPADS.size() - 1)]:
		return false



	if SQUAD_CARDS.hides(t, game, team):
		return false


	if t == Tool.AIRSTRIKE and ( not Bomber.enabled
			or not Faction.builds(Game.faction_of(team), Facility.Kind.HELIPAD)):
		return false




	if t == Tool.NUKE and ( not NukeStrike.offered()
			or not Faction.builds(Game.faction_of(team), int(TOOL_TRAINER[Tool.NUKE]))):
		return false


	if t == Tool.SILO and ( not NUKE_SILO.enabled or not NukeStrike.offered()):
		return false

	if t == Tool.IED and (UserArgs.args.has("--noied") or Game.faction_of(team) != Faction.Kind.REBELS):
		return false



	if t == Tool.RADAR and ( not RadarTruck.enabled or not Faction.has_radar(Game.faction_of(team))):
		return false



	if t < TOOL_FACILITY.size() and TOOL_FACILITY[t] >= 0\
	and not Faction.builds(Game.faction_of(team), TOOL_FACILITY[t]):
		return false


	if t == Tool.BUNKER and ( not BUNKER_SCRIPT.enabled or trench == null or trench.runs == null):
		return false

	if t == Tool.SANDBAGS and ( not TrenchNet.PARAPET_SCRIPT.enabled or trench == null\
	or trench.runs == null):
		return false
	if t in SUPPLY_TOOLS:
		return game != null and game.supply != null




	return trench != null















static func is_free_tool(t: int) -> bool:
	return t == Tool.TRENCH and float(RtsSettings.cost(t)) <= 0.0


func price_of(t: int) -> float:
	if DefendCards.sells(team, t):
		return DefendCards.price(team, t)

	if t == Tool.AIRSTRIKE and strikes_ready() > 0:
		return 0.0
	if t == Tool.NUKE and nukes_ready() > 0:
		return 0.0
	if game != null and game.supply != null:
		return game.supply.unit_price(team, t)
	return RtsSettings.cost(t)





func strikes_ready() -> int:
	if free_strikes:
		return 1 if Bomber.enabled else 0
	if game == null or game.supply == null:
		return 0
	return int(game.supply.strikes_ready(team))






func medic_roll(t: int) -> String:



	if t == Tool.FOB:
		if game == null or game.supply == null or not SupplyNet.rule_on("--nofobcap"):
			return ""


		if not FrontZones.limit_on and int(game.supply._zone_limit()) > 0:
			return ""
		return "%d OF %d" % [game.supply.bases_counted(team), game.supply.base_cap()]

	if t == Tool.AIRSTRIKE:
		var n: = strikes_ready()
		if n <= 0:
			return ""





		if free_strikes:
			return "CLICK OR P" if STRIKE_CLICKS.on else "CLICK OR B, THEN DRAG"
		return "READY" if n == 1\
		else "%d READY" % n



	if t == Tool.NUKE:
		var flying: = NukeStrike.current()
		if flying != null and flying.team == team:
			return "IN THE AIR"
		if silo_flow() and not free_strikes:
			var armed = _armed_silo()
			if armed == null:
				return ""
			if bool(armed.held):
				return "HOLDING"
			var secs: = int(ceil(float(armed.left)))
			return "%d:%02d" % [floori(float(secs) / 60.0), secs % 60]
		if nukes_ready() <= 0:
			return ""
		return "CLICK, THEN DRAG" if free_strikes else "READY"
	if t != Tool.MEDEVAC or game == null or game.supply == null:
		return ""
	var men: = 0
	var room: = 0
	for f in game.supply.facilities:
		if not is_instance_valid(f) or f.team != team\
		or f.kind != Facility.Kind.MEDIC_TENT or not f.built or f.hp <= 0.0:
			continue
		men += f.medic_count()
		room += Facility.MEDICS_PER_TENT
	return "" if room == 0 else "%d OF %d" % [mini(men, room), room]


func ring_items() -> Array:
	var out: Array = []
	var have: = budget()
	for t in TOOL_NAME.size():

		if t == Tool.OUTPOST:
			continue
		if tool_available(t):
			out.append(ring_item(t, have))
		if t == Tool.FOB and tool_available(Tool.OUTPOST):
			out.append(ring_item(Tool.OUTPOST, have))
	return out






func ring_item(t: int, have: int) -> Dictionary:
	var why: = tool_locked(t)
	var price: = price_of(t)
	if why == "" and float(have) < price:
		why = "CAN'T AFFORD"
	var item: = {
		"tool": t, 
		"name": tool_label(t), 
		"cost": int(price), 

		"was": int(RtsSettings.cost(t)), 
		"note": tool_note(t), 
		"cat": TOOL_CAT[t], 
		"ok": why == "", 
		"why": why, 
		"roll": medic_roll(t), 
		"current": build_mode and tool == t, 



		"queue": queue_state(t), 





		"keep": unit_tool(t), 
	}
	DefendCards.dress(self, item)
	return item














func queue_state(t: int) -> Dictionary:
	var out: = {"count": 0, "front": false, "running": false, 
		"progress": 0.0, "seconds": 0}
	if not unit_tool(t) or game == null or TOOL_TRAINER[t] < 0:
		return out
	var net = game.get("supply")

	if net != null and t == Tool.EXCAVATOR:
		DiggerBook.queue_into(net, team, out)

	if net != null and TOOL_TRAINER[t] == Facility.Kind.FACTORY\
	and Faction.calls_in(Game.faction_of(team), TOOL_UNIT[t]):
		out.count = int(net.pending_calls(team))
		if out.count > 0:
			out.front = true
			out.running = true
			out.progress = float(net.call_progress(team))
			out.seconds = int(ceil((1.0 - float(out.progress)) * SupplyNet.call_lead()))
		return out
	if net == null:
		return out
	var trainer: = int(TOOL_TRAINER[t])
	var unit: = int(TOOL_UNIT[t])

	var q_mine: = _ally_force()
	for f in net.facilities:

		if not is_instance_valid(f) or f.team != team or f.kind != trainer:
			continue
		if not SupplyNet.counts_for(int(f.force), q_mine):
			continue
		for q in f.queue:
			if int(q) == unit:
				out.count += 1
		if f.queue.is_empty() or int(f.queue.front()) != unit:
			continue
		out.front = true
		var p: = float(f.progress())
		var live: = bool(f.supplied())
		if p > float(out.progress) + 0.0001:
			out.progress = p
			out.running = live
			out.seconds = int(ceil(float(f.cycle_time()) * (1.0 - p)))
		elif absf(p - float(out.progress)) <= 0.0001 and live:


			out.running = true
			out.seconds = int(ceil(float(f.cycle_time()) * (1.0 - p)))



	var cyc: = float(game.supply.cycle_of(team, trainer))\
	if game != null and game.supply != null else float(Facility.CYCLE[trainer])

	cyc *= SQUAD_CARDS.cycle_factor(unit)
	out["rate"] = 1.0 / cyc if bool(out.running) and cyc > 0.0 else 0.0
	return out



















var selected_fob: Fob = null



var selected_facility: Facility = null




var selected_radar: Vehicle = null
var _rally_was_up: = false

var _rearm_was_up: = false

var _pen_was_up: = false




func _truck_target() -> Fob:
	if game == null or game.supply == null:
		return null
	if selected_fob != null and is_instance_valid(selected_fob)\
	and selected_fob.team == team and selected_fob.hp > 0.0 and _ally_owns(selected_fob):
		return selected_fob
	return game.supply.truck_base(team)





func _fob_buy(f: Fob) -> void :
	selected_fob = f
	if _buy_unit(Tool.TRUCK) and _rts_sidebar != null\
	and is_instance_valid(_rts_sidebar):
		_rts_sidebar.purchase_accepted(Tool.TRUCK)
	_ring_refresh()




func _fob_buy_digger(f: Fob) -> void :
	if game == null or game.supply == null or f == null or not is_instance_valid(f):
		return

	if not _ally_owns(f):
		return
	if Net.puppet():
		if budget() >= int(ceil(price_of(Tool.EXCAVATOR))) and _net_send("_fob_buy_digger", [f])\
		and _rts_sidebar != null and is_instance_valid(_rts_sidebar):
			_rts_sidebar.purchase_accepted(Tool.EXCAVATOR)
		return
	var ok: bool = DiggerBook.buy(game.supply, team, f) != null
	if ok:
		game.on_sound(null, f.global_position, Game.Sfx.RADIO, false)
		if _rts_sidebar != null and is_instance_valid(_rts_sidebar):
			_rts_sidebar.purchase_accepted(Tool.EXCAVATOR)
	if PlayLog.on:
		PlayLog.note("BUY" if ok else "REFUSED", "DIGGER at a base  %d supply" % int(ceil(price_of(Tool.EXCAVATOR))))
	_ring_refresh()



func _fob_buy_ammo(f: Fob) -> void :
	selected_fob = f
	if _buy_unit(Tool.AMMO_TRUCK) and _rts_sidebar != null\
	and is_instance_valid(_rts_sidebar):
		_rts_sidebar.purchase_accepted(Tool.AMMO_TRUCK)
	_ring_refresh()




func _post_buy_runner(f: Fob) -> void :
	if f == null or not is_instance_valid(f) or f.outpost == null or f.team != team or not _ally_owns(f):
		return
	if Net.puppet():
		_net_send("_post_buy_runner", [f])
		return
	if f.outpost.runners != null and f.outpost.runners.buy():
		game.on_sound(null, f.global_position, Game.Sfx.RADIO, false)



func _post_buy_medevacs(f: Fob) -> void :
	if f == null or not is_instance_valid(f) or f.outpost == null or f.team != team or not _ally_owns(f):
		return
	if Net.puppet():
		_net_send("_post_buy_medevacs", [f])
		return
	if f.outpost.runners != null:
		var md = f.outpost.runners.medevacs()
		if md != null and bool(md.buy()):
			game.on_sound(null, f.global_position, Game.Sfx.RADIO, false)


func _fob_dismissed() -> void :
	selected_fob = null





func _post_train(f: Fob, role: int) -> void :
	if f == null or not is_instance_valid(f) or f.outpost == null or f.team != team or not _ally_owns(f):
		return
	if Net.puppet():
		_net_send("_post_train", [f, role])
		return
	if f.outpost.runners == null:
		return
	var gr = f.outpost.runners.garrison_of()
	if gr != null and bool(gr.call("buy", role)):
		game.on_sound(null, f.global_position, Game.Sfx.RADIO, false)
		if PlayLog.on:
			PlayLog.note("BUY", "%s at an outpost" % str(gr.get("ROLE_NAME")[role]))




func _gun_word(n: MgNest, word: int) -> void :
	if n == null or not is_instance_valid(n) or (int(n.team) != team and not bool(n.neutral)):
		return
	if Net.puppet():
		_net_send("_gun_word", [n, word])
		return
	if word == 1:
		n.leave_empty()
	else:
		n.man_it(team)
	game.on_sound(null, n.global_position, Game.Sfx.RADIO, false)





func _drop_fob() -> void :
	selected_fob = null
	selected_facility = null
	selected_radar = null
	if _fob_menu != null and _fob_menu.is_open():
		_fob_menu.close()
	if _post_panel != null and _post_panel.is_open():
		_post_panel.close()
	if _tent_menu != null and _tent_menu.is_open():
		_tent_menu.close()
	if _site_menu != null and _site_menu.is_open():
		_site_menu.close()




const BASE_CLICK: = preload("res://scripts/ui/base_click.gd")


const POST_CLICK: = preload("res://scripts/ui/post_click.gd")



func _man_for_click():
	return BASE_CLICK.man(self, _man_under_mouse())



func _vehicle_for_click() -> Vehicle:
	return BASE_CLICK.vehicle(self, _vehicle_under_mouse())








func _fob_under_mouse() -> Fob:
	if game == null or game.supply == null:
		return null
	var cam: Camera3D = game.view_camera()
	var p: = _ground_under_mouse()
	var mp: = pointer()
	var half: = Fob.PAD * 0.5
	var reach: = 0.0
	if cam != null:
		reach = half * 0.8 / maxf(cam.size, 1.0)\
		* float(get_viewport().get_visible_rect().size.y)
	for f: Fob in game.supply.fobs:
		if not is_instance_valid(f) or f.team != team or f.hp <= 0.0:
			continue
		if p != Vector3.INF:
			var d: = p - f.global_position
			if absf(d.x) <= half and absf(d.z) <= half:
				return f
		if cam != null:
			var mid: = f.global_position + Vector3.UP * 2.5
			if not cam.is_position_behind(mid)\
			and cam.unproject_position(mid).distance_to(mp) <= reach:
				return f


			if BASE_CLICK.on and f.dug != null and net_mouse == null\
			and f.dug.pick(cam.project_ray_origin(mp), cam.project_ray_normal(mp)) != Vector3.INF:
				return f
	return null




func _post_under_mouse() -> Fob:
	if game == null or game.supply == null or Outpost.live.is_empty():
		return null
	var p: = _ground_under_mouse()


	if POST_CLICK.on:
		return POST_CLICK.post_under(self, p)
	if p == Vector3.INF:
		return null
	var o: = Outpost.at(game, p, 0.6)
	if o == null or o.team != team or o.fob == null or not is_instance_valid(o.fob) or o.fob.hp <= 0.0:
		return null
	return o.fob






func _facility_under_mouse() -> Facility:
	if game == null or game.supply == null:
		return null
	var cam: Camera3D = game.view_camera()
	var p: = _ground_under_mouse()
	var mp: = pointer()
	var px_per_m: = 0.0
	if cam != null:
		px_per_m = float(get_viewport().get_visible_rect().size.y) / maxf(cam.size, 1.0)
	for f: Facility in game.supply.facilities:
		if not is_instance_valid(f) or f.team != team or f.hp <= 0.0:
			continue
		var half: float = Facility.PAD[f.kind] * 0.5
		if p != Vector3.INF:
			if f.kind == Facility.Kind.DOCKS:
				if f.blast_gap(p) <= 0.0:
					return f
			else:
				var d: = p - f.global_position
				if absf(d.x) <= half and absf(d.z) <= half:
					return f
		if cam != null:
			var mid: = f.target_centre() + Vector3.UP * 3.0
			if not cam.is_position_behind(mid)\
			and cam.unproject_position(mid).distance_to(mp) <= half * 0.7 * px_per_m:
				return f
	return null






func _rally_click() -> bool:
	if _radar_rally_click():
		return true
	var f: = selected_facility
	if f == null:
		return false
	if not is_instance_valid(f) or f.hp <= 0.0:
		selected_facility = null
		return false
	if not selected_men.is_empty() or not selected_vehicles.is_empty() or squad_held:
		return false
	if _facility_under_mouse() == f:
		if Net.puppet():
			_net_send("@rally", [f, Vector3.INF])
		f.rally = Vector3.INF
		return true
	var p: = _ground_under_mouse()
	if p != Vector3.INF:
		if Net.puppet():
			_net_send("@rally", [f, Vector3(p.x, 0.0, p.z)])
		f.rally = Vector3(p.x, 0.0, p.z)
		f.rally_sent = 0
	return true






func _radar_rally_click() -> bool:
	var v: = selected_radar
	if v == null:
		return false
	if not is_instance_valid(v) or v.dead or v.radar == null or not v.radar.standing():
		selected_radar = null
		return false
	if not selected_men.is_empty() or not selected_vehicles.is_empty() or squad_held:
		return false
	var p: = _ground_under_mouse()
	if Input.is_key_pressed(KEY_SHIFT):
		if p == Vector3.INF:
			return true
		selected_vehicles = [v]
		_order_vehicles_to(p)
		selected_vehicles = []
		selected_radar = null
		return true


	var on_it: bool = _vehicle_under_mouse() == v or (p != Vector3.INF
		and Vector2(p.x - v.global_position.x, p.z - v.global_position.z).length() < RadarTruck.PAD * 0.5)
	if on_it:
		if Net.puppet():
			_net_send("@radar_rally", [v, Vector3.INF])
		v.radar.rally = Vector3.INF
		return true
	if p != Vector3.INF:
		var at: = Vector3(p.x, 0.0, p.z)
		if Net.puppet():
			_net_send("@radar_rally", [v, at])
		v.radar.rally = at
		v.radar.rally_sent = 0
		_say(RadioChatter.Act.SELECT)
	return true








var _why_was_up: = false


func _area_why_up() -> bool:
	return (build_mode and area_tool() and not _erasing and not spectating) or _why_was_up


func _draw_area_why() -> void :

	if _op_place != null and game != null:
		_op_place.draw(_ui_overlay)
	if not (build_mode and area_tool()) or _erasing or spectating or game == null:
		return
	if game.supply == null and not (tool in DEFENCE_AREA_TOOLS):
		return
	var at: = _area_at()
	var cam: Camera3D = game.view_camera()
	if at == Vector3.INF or cam == null or cam.is_position_behind(at):
		return
	var why: = _area_error(at, _pit_yaw() if tool == Tool.TANKPIT else INF)



	if BaseWorth.on:
		var bh: = _area_pad() * 0.5
		var lo: = Vector2(INF, INF)
		var hi: = Vector2( - INF, - INF)
		for o in [Vector3( - bh, 0.0, - bh), Vector3(bh, 0.0, - bh), Vector3(bh, 0.0, bh), Vector3( - bh, 0.0, bh)]:
			var q: = cam.unproject_position(at + o)
			lo = lo.min(q)
			hi = hi.max(q)
		var fig: = {}
		var zone: = ""
		if tool == Tool.FOB and game.supply != null:
			if game.supply.campaign_rules():
				zone = FrontZones.ghost_words(game.get("campaign"), team, at) if why == "" else ""
			elif not UserArgs.args.has("--nobaseworth"):
				fig = BaseWorth.at_spot(game.supply, at, team, SupplyNet.ghost_guess)
		elif tool == Tool.OUTPOST and why == "":
			zone = op_place().words(at)
		if why != "" or zone != "" or not fig.is_empty():
			BaseWorth.ghost(self, lo, hi, why, zone, fig)
		return


	var worth: = ""


	var front_war: bool = game.supply != null and game.supply.campaign_rules()
	if why == "" and tool == Tool.FOB and front_war:
		worth = FrontZones.ghost_words(game.get("campaign"), team, at)
	elif why == "" and tool == Tool.FOB and not UserArgs.args.has("--nobaseworth") and game.supply != null\
	and game.supply.has_method(&"rate_at"):



		var r: Dictionary = game.supply.rate_at(at, team, SupplyNet.ghost_guess)
		worth = "~%d SUPPLY A MINUTE A LORRY  ·  %d A RUN" % [roundi(float(r.per_min)), roundi(float(r.load))]
	if why == "" and worth == "":
		return
	var col: = Color(0.82, 0.84, 0.86, 0.95)
	if worth != "":
		why = worth
		col = Color(0.62, 0.9, 0.64, 0.96)
	elif why.contains("ENEMY"):
		col = Color(1.0, 0.42, 0.34, 0.98)
	elif why.contains("TOO NEAR") or why.contains("NEEDS A BASE") or why.contains("ZONE") or why.contains("NO FOBS LEFT"):
		col = Color(1.0, 0.8, 0.3, 0.98)
	var font: = ThemeDB.fallback_font
	var fs: = 16
	var w: = font.get_string_size(why, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x


	var h: = _area_pad() * 0.5
	var low: = - INF
	for o in [Vector3( - h, 0.0, - h), Vector3(h, 0.0, - h), Vector3(h, 0.0, h), Vector3( - h, 0.0, h)]:
		low = maxf(low, cam.unproject_position(at + o).y)
	var mid: = cam.unproject_position(at)
	var p: = Vector2(mid.x - w * 0.5, low + 24.0)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), Vector2(w + 16.0, float(fs) + 11.0)), 
		Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, why, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)






const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")





func _men_gold() -> Color:
	return _ink.ink(OrderInk.Ink.HULL) if _ink != null else WORLD_WORDS.MEN_GOLD








func _draw_board_why() -> void :
	if spectating or game == null or build_mode or _picking != null or _boxing\
	or selected_men.is_empty() or not TroopBay.board_fix:
		return

	if mount_top_up():
		return
	var v: = _board_under_mouse()
	var cam: Camera3D = game.view_camera()
	if v == null or cam == null or cam.is_position_behind(v.global_position):
		return
	var cap: int = v.bay.inside_capacity() + v.bay.top_capacity()
	var aboard: int = v.bay.aboard()
	var men: = 0
	for m in selected_men:
		if is_instance_valid(m) and m.body != null and m.body.carrier == null:
			men += 1
	var n: = mini(men, v.bay.free_seats())
	var text: = ""
	var col: = Color(BOARD_COL.r, BOARD_COL.g, BOARD_COL.b, 0.98)
	if n <= 0:
		text = "FULL  %d / %d" % [aboard, cap]
		col = Color(1.0, 0.62, 0.3, 0.98)
	else:
		text = "BOARD %d, %d / %d SEATS" % [n, aboard, cap]
		if v.heli != null:
			text += "   " + ("LANDED" if not v.heli.airborne() else "ROPES DOWN TO THEM")
	if WORLD_WORDS.on:

		var at: = cam.unproject_position(v.global_position)
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(at.x, at.y + 44.0), text.replace(", ", "  "), 
			WORLD_WORDS.Tone.WARN if n <= 0 else WORLD_WORDS.Tone.SAY)
		return
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var mid: = cam.unproject_position(v.global_position)
	var p: = Vector2(mid.x - w * 0.5, mid.y + 44.0)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), 
		Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)






func _draw_pit_why() -> void :
	if spectating or game == null or build_mode or selected_vehicles.is_empty()\
	or not game.has_method("pit_at") or TankPit.old:
		return
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return
	var pit: TankPit = game.pit_at(at, team)
	var cam: Camera3D = game.view_camera()
	if pit == null or cam == null or cam.is_position_behind(pit.bay_centre()):
		return
	var who: = _pit_hull(pit, selected_vehicles)
	var text: = ""
	var col: = Color(0.62, 0.92, 0.7, 0.98)
	if who != null:
		text = "INTO THE PIT  %s" % Vehicle.KIND_NAME[who.kind]
	elif not pit.vacant():
		text = "OCCUPIED"
		col = Color(1.0, 0.8, 0.3, 0.98)
	else:
		text = "WON'T FIT"
		col = Color(1.0, 0.62, 0.3, 0.98)
	if WORLD_WORDS.on:
		var at_scr: = cam.unproject_position(pit.bay_centre())
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(at_scr.x, at_scr.y + 40.0), text, 
			WORLD_WORDS.Tone.SAY if who != null else WORLD_WORDS.Tone.WARN)
		return
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var mid: = cam.unproject_position(pit.bay_centre())
	var p: = Vector2(mid.x - w * 0.5, mid.y + 40.0)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), 
		Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)




func _pit_hull(pit: TankPit, hulls: Array) -> Vehicle:
	for v in hulls:
		if is_instance_valid(v) and v == pit.occupant:
			return v
	if not pit.vacant():
		return null
	for v in hulls:
		if is_instance_valid(v) and not v.dead and v.heli == null and pit.fits(v.kind):
			return v
	return null




func _draw_rally() -> void :
	_draw_radar_rally()
	_draw_casualty_points()
	var f: = selected_facility
	if f == null or not is_instance_valid(f) or f.hp <= 0.0 or game == null:
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var green: = Color(0.56, 0.92, 0.56, 0.95)
	var shade: = Color(0.0, 0.0, 0.0, 0.6)
	var c: = f.global_position
	var half: float = Facility.PAD[f.kind] * 0.5
	var ring: = PackedVector2Array()
	var outline: Array = [Vector3( - half, 0.1, - half), Vector3(half, 0.1, - half), 
		Vector3(half, 0.1, half), Vector3( - half, 0.1, half), Vector3( - half, 0.1, - half)]
	if f.kind == Facility.Kind.DOCKS:

		var fp: Array = DocksVisual.layout().get("footprint", [-15.0, -22.0, 30.0, 31.0])
		var x0: = float(fp[0])
		var z0: = float(fp[1])
		var x1: = x0 + float(fp[2])
		var z1: = z0 + float(fp[3])
		outline.clear()
		for lc: Vector3 in [Vector3(x0, 0.1, z0), Vector3(x1, 0.1, z0), Vector3(x1, 0.1, z1), 
				Vector3(x0, 0.1, z1), Vector3(x0, 0.1, z0)]:
			outline.append(f.global_transform.basis * lc)
	for o in outline:
		var w: Vector3 = c + o
		if not _has_place(cam, w):
			return
		ring.append(cam.unproject_position(w))
	if WORLD_WORDS.on:
		WORLD_WORDS.held_mark(_overlay, ring, _men_gold())
	else:
		_overlay.draw_polyline(ring, Color(green, 0.75), 2.0, true)

	var font: = ThemeDB.fallback_font
	var top: = cam.unproject_position(c + Vector3.UP * 7.0)
	var point: = "CASUALTY POINT" if f.kind == Facility.Kind.MEDIC_TENT else "RALLY POINT"
	var lines: = [String(Facility.KIND_NAME[f.kind]), 
		("RIGHT-CLICK THE GROUND: %s" % point) if f.rally == Vector3.INF
			else ("RIGHT-CLICK IT AGAIN: NO %s" % point)]
	if WORLD_WORDS.on:
		WORLD_WORDS.held_words(_overlay, WORLD_WORDS.held_foot(cam, f, top), lines)
	else:
		for i in lines.size():
			var fs: = 15 if i == 0 else 12
			var s: String = lines[i]
			var w: = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at: = top + Vector2( - w * 0.5, float(i) * 16.0)
			_overlay.draw_string(font, at + Vector2(1, 1), s, HORIZONTAL_ALIGNMENT_LEFT, 
				-1, fs, shade)
			_overlay.draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 
				green if i == 0 else Color(0.9, 0.92, 0.88, 0.95))

	if f.rally == Vector3.INF:
		return
	var door: Vector3 = f.vehicle_exit_point() if f.kind == Facility.Kind.FACTORY\
	else f.spawn_point()
	_draw_rally_line(cam, door, f.rally, green, shade)




static var old_rally_line: = UserArgs.args.has("--oldrallyline")















static func _has_place(cam: Camera3D, at: Vector3) -> bool:
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL and not old_rally_line:
		return true
	return not cam.is_position_behind(at)





func _draw_rally_line(cam: Camera3D, from: Vector3, to: Vector3, green: Color, 
		shade: Color) -> void :
	var flag: = _has_place(cam, to)
	if old_rally_line and not flag:
		return
	if not flag or not _has_place(cam, from):

		var eye: = cam.global_transform
		var ahead: = - eye.basis.z.normalized()
		var df: = ahead.dot(from - eye.origin) - cam.near
		var dt: = ahead.dot(to - eye.origin) - cam.near
		if df < 0.0 and dt < 0.0:
			return
		if df < 0.0:
			from = from.lerp(to, df / (df - dt))
		elif dt < 0.0:
			to = to.lerp(from, dt / (dt - df))
	var a: = cam.unproject_position(from)
	var b: = cam.unproject_position(to)
	if WORLD_WORDS.on:
		WORLD_WORDS.rally_line(_overlay, a, b, flag, _men_gold())
		return
	_overlay.draw_dashed_line(a + Vector2(1, 1), b + Vector2(1, 1), shade, 2.0, 7.0)
	_overlay.draw_dashed_line(a, b, green, 2.0, 7.0)
	if not flag:
		return

	var pole: = b + Vector2(0.0, -26.0)
	_overlay.draw_line(b + Vector2(1, 1), pole + Vector2(1, 1), shade, 2.5)
	_overlay.draw_line(b, pole, Color(0.92, 0.94, 0.9, 1.0), 2.0)
	_overlay.draw_colored_polygon(PackedVector2Array([pole, pole + Vector2(15, 5), 
		pole + Vector2(0, 10)]), green)
	_overlay.draw_arc(b, 5.0, 0.0, TAU, 16, green, 1.5, true)




func _draw_radar_rally() -> void :
	var v: = selected_radar
	if v == null or not is_instance_valid(v) or v.dead or v.radar == null or game == null:
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var green: = Color(0.56, 0.92, 0.56, 0.95)
	var shade: = Color(0.0, 0.0, 0.0, 0.6)
	var c: = v.global_position
	var half: float = RadarTruck.PAD * 0.5
	var ring: = PackedVector2Array()
	for o in [Vector3( - half, 0.1, - half), Vector3(half, 0.1, - half), 
			Vector3(half, 0.1, half), Vector3( - half, 0.1, half), Vector3( - half, 0.1, - half)]:
		var w: Vector3 = c + o
		if not _has_place(cam, w):
			return
		ring.append(cam.unproject_position(w))
	if WORLD_WORDS.on:
		WORLD_WORDS.held_mark(_overlay, ring, _men_gold())
	else:
		_overlay.draw_polyline(ring, Color(green, 0.75), 2.0, true)
	var font: = ThemeDB.fallback_font
	var top: = cam.unproject_position(c + Vector3.UP * 7.4)
	var r: RadarTruck = v.radar
	var lines: = ["RADAR TRUCK", 
		("RIGHT-CLICK THE GROUND: RALLY POINT" if r.rally == Vector3.INF
			else "RIGHT-CLICK IT AGAIN: NO RALLY POINT"), 
		"SHIFT + RIGHT-CLICK: PACK UP AND MOVE"]
	if WORLD_WORDS.on:
		WORLD_WORDS.held_words(_overlay, WORLD_WORDS.held_foot(cam, v, top), lines)
	else:
		for i in lines.size():
			var fs: = 15 if i == 0 else 12
			var s: String = lines[i]
			var w: = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at: = top + Vector2( - w * 0.5, float(i) * 16.0)
			_overlay.draw_string(font, at + Vector2(1, 1), s, HORIZONTAL_ALIGNMENT_LEFT, 
				-1, fs, shade)
			_overlay.draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 
				green if i == 0 else Color(0.9, 0.92, 0.88, 0.95))
	if r.rally == Vector3.INF:
		return
	_draw_rally_line(cam, c, r.rally, green, shade)
















func _refresh_glow(delta: float) -> void :
	if _glow == null:
		return
	var fk: int = TOOL_FACILITY[tool] if build_mode else -1


	if build_mask != null:
		fk = -1
	if fk < 0 or game == null or game.supply == null:
		_glow.visible = false
		_glow_key = ""
		return
	var key: = "%d" % fk
	var hosts: Array = []
	for f: Fob in game.supply.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			hosts.append(f)
			key += "|%d" % f.get_instance_id()
	if key != _glow_key:
		_glow_key = key
		_glow.mesh = _glow_mesh(hosts, 
			Fob.PAD * 0.5 + Facility.PAD[fk] * 0.5 + 3.0, 
			Facility.NEAR_BASE if fk != Facility.Kind.DOCKS else DocksVisual.NEAR_BASE)
	_glow.visible = _glow.mesh != null
	_glow_t += delta
	_glow_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.8 + 0.2 * sin(_glow_t * 2.4))


static var GLOW_COL: = Color(0.3, 1.0, 0.42)
const GLOW_SEGS: = 72


func _glow_mesh(hosts: Array, r_in: float, r_out: float) -> ArrayMesh:
	if hosts.is_empty():
		return null


	var band: = [[r_in, 0.36], [r_in + 0.6, 0.13], [(r_in + r_out) * 0.5, 0.08], 
		[r_out - 1.0, 0.16], [r_out, 0.55], [r_out + 1.8, 0.0]]
	var v: = PackedVector3Array()
	var cl: = PackedColorArray()
	for f in hosts:
		var c: Vector3 = f.global_position
		c.y = 0.09
		for k in band.size() - 1:
			var ra: float = band[k][0]
			var rb: float = band[k + 1][0]
			var ca: = Color(GLOW_COL, float(band[k][1]))
			var cb: = Color(GLOW_COL, float(band[k + 1][1]))
			for i in GLOW_SEGS:
				var a0: = TAU * float(i) / float(GLOW_SEGS)
				var a1: = TAU * float(i + 1) / float(GLOW_SEGS)
				var d0: = Vector3(cos(a0), 0.0, sin(a0))
				var d1: = Vector3(cos(a1), 0.0, sin(a1))
				v.append_array([c + d0 * ra, c + d0 * rb, c + d1 * rb, 
					c + d0 * ra, c + d1 * rb, c + d1 * ra])
				cl.append_array([ca, cb, cb, ca, cb, ca])
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


func tool_locked(t: int) -> String:
	if DefendCards.sells(team, t):
		return DefendCards.locked(self, t)



	if t == Tool.FOB:
		var bn = game.supply if game != null else null
		if bn != null and bn.at_base_cap(team):
			return bn.cap_words(team)
		return ""




	if t == Tool.HELIPAD or t == Tool.SILO:
		var hn = game.supply if game != null else null

		if hn != null and not hn.tech_open(team, force):
			var rs: = _unfinished_shed(Facility.Kind.RESEARCH, _ally_force())
			return rs.lock_words() if rs != null else "NEEDS RESEARCH"
		return ""


	if t == Tool.RADAR:
		var rn = game.supply if game != null else null
		if rn == null:
			return "NO SUPPLY"
		if not RadarTruck.enabled:
			return "NOT IN THIS BUILD"
		var have = rn.radar_of(team)
		return "THE RADAR IS ALREADY ON THE MAP" if have != null else ""
	if not unit_tool(t):
		return ""


	if t == Tool.AIRSTRIKE and strikes_ready() > 0:
		return ""


	if t == Tool.NUKE and nukes_ready() > 0:
		if silo_flow():
			return ""
		return "ONE AT A TIME" if NukeStrike.any_live() else ""
	var net = game.supply if game != null else null
	if net == null:
		return "NO SUPPLY"

	if t == Tool.SQ_SF:
		if not SpecialForces.side_has(team):
			return "NO SPECIAL FORCES"
		var sfw: = SpecialForces.busy_words(game, team, force)
		if sfw != "":
			return sfw

	if t == Tool.AIRSTRIKE and not free_strikes and not net.tech_open(team, force):
		return "NEEDS RESEARCH"


	if t == Tool.NUKE and not free_strikes:
		if not net.tech_open(team, force):
			return "NEEDS RESEARCH"
		if silo_flow():
			if NUKE_SILO.busy(team):
				return "ONE AT A TIME"
		elif net.nuke_pending(team) or NukeStrike.any_live():
			return "ONE AT A TIME"


	if t == Tool.HIND and net.hinds_over_pads(team, force):
		return "ONE HIND PER HELIPAD"

	if t == Tool.BLACKHAWK and net.hinds_over_pads(team, force):
		return "ONE AIRCRAFT PER HELIPAD"

	if t == Tool.SCUD and net.scud_over_cap(team):
		return "ONE AT A TIME"




	if t == Tool.BRIDGE_TANK and net.facility_count(team, Facility.Kind.DOCKS, _ally_force()) <= 0:
		var dk: = _unfinished_shed(Facility.Kind.DOCKS, _ally_force())
		return dk.lock_words() if dk != null else "NEEDS THE DOCKS"


	if TOOL_TRAINER[t] == Facility.Kind.FACTORY\
	and Faction.calls_in(Game.faction_of(team), TOOL_UNIT[t]):
		var why_c: String = net.tank_call_error(team, TOOL_UNIT[t])
		return "" if why_c == "NOT ENOUGH SUPPLY" else why_c




	if t == Tool.TRUCK:

		if net.fob_count(team, _ally_force()) <= 0:
			return "NEEDS A BASE"
		var f: = _truck_target()
		if f == null:
			return "EVERY BASE HAS ITS LORRY" if SupplyNet.extra_lorries() <= 1\
			else "EVERY BASE HAS ITS LORRIES"
		var why: String = net.truck_error(team, f)


		return "" if why == "NOT ENOUGH SUPPLY" else why

	if t == Tool.EXCAVATOR:


		var dig_mine: = _ally_force()
		if dig_mine >= 0 and net.producer(team, Facility.Kind.FACTORY, false, false, dig_mine, true) == null:
			if net.fob_count(team, dig_mine) <= 0:
				return "NEEDS A BASE"
			var dig_why: String = DiggerBook.error(net, team, _truck_target() if _truck_target() != null
				else net.ammo_truck_base(team))
			return "" if dig_why == "NOT ENOUGH SUPPLY" else dig_why
		return DiggerBook.lock_words(net, team, _truck_target())

	if t == Tool.AMMO_TRUCK:
		if not AmmoTruck.enabled:
			return "NOT IN THIS BUILD"
		if net.fob_count(team, _ally_force()) <= 0:
			return "NEEDS A BASE"
		var f: = _truck_target()
		var why: String = net.ammo_truck_error(team, f)
		return "" if why == "NOT ENOUGH SUPPLY" else why
	var need: int = TOOL_TRAINER[t]


	var mine: int = net.shed_force(team, force)
	if net.facility_count(team, need, mine) <= 0:


		var site: = _unfinished_shed(need, mine)
		if site != null:
			return site.lock_words()
		return "NEEDS %s" % Facility.KIND_NAME[need]
	if net.producer(team, need, false, false, mine, mine >= 0) == null:
		if Facility.site_words_on and _shed_orphaned(need, mine):
			return "%s OFFLINE, NO BASE" % Facility.KIND_NAME[need]
		return "%s IS CUT OFF" % Facility.KIND_NAME[need]

	if need == Facility.Kind.MEDIC_TENT and net.producer(team, need, true, false, mine, mine >= 0) == null:
		return "EVERY MEDIC TENT HAS ITS %d" % Facility.MEDICS_PER_TENT

	if TOOL_TECH[t] and not net.tech_open(team, force):
		return "NEEDS RESEARCH"


	var men_need: = SupplyNet.men_for_tool(t)
	if men_need > 0 and net.has_method(&"has_men") and not net.has_men(team, men_need):
		return net.no_men_words(team, men_need)



	if MenCap.on():
		return "" if MenCap.room(net, team, MenCap.soldiers_of_tool(t)) else MenCap.words(net, team)





	if not net.has_force_room(team, _cap_weight(t)):


		if Facility.site_words_on:
			return "UNIT CAP %d/%d" % [int(ceil(net.force_used(team))), 
				int(net.force_cap(team))]
		return "UNIT CAP REACHED"
	return ""




func _unfinished_shed(kind: int, mine: = -1) -> Facility:
	if not Facility.site_words_on or game == null or game.supply == null:
		return null
	var best: Facility = null
	for f in game.supply.facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != kind\
		or f.built or f.hp <= 0.0:
			continue

		if mine >= 0 and int(f.force) >= 0 and int(f.force) != mine:
			continue
		if best == null or f.site_done() > best.site_done():
			best = f
	return best




func _shed_orphaned(kind: int, mine: = -1) -> bool:
	var any: = false
	for f in game.supply.facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != kind\
		or not f.built or f.hp <= 0.0:
			continue
		if mine >= 0 and int(f.force) >= 0 and int(f.force) != mine:
			continue
		any = true
		if not f.orphaned():
			return false
	return any



static func _cap_weight(t: int) -> float:
	if t == Tool.TRUCK or t == Tool.AMMO_TRUCK or t == Tool.AIRSTRIKE or t == Tool.NUKE:
		return 0.0
	if TOOL_TRAINER[t] == Facility.Kind.FACTORY:
		return RtsSettings.i().hull_cap_weight
	return 1.0













func _buy_unit(t: int, play_ring_sound: = true, below: = false) -> bool:
	var price: = int(ceil(price_of(t))) if PlayLog.on and unit_tool(t) else 0
	var ok: = _buy_unit_now(t, play_ring_sound, below)

	if ok and Net.puppet() and unit_tool(t) and game != null and game.supply != null\
	and TOOL_TRAINER[t] == Facility.Kind.FACTORY and Faction.calls_in(Game.faction_of(team), TOOL_UNIT[t]):
		game.supply.joiner_called(team, int(TOOL_UNIT[t]))
	if PlayLog.on and unit_tool(t):
		_log_buy(t, ok, price)
	return ok



func _log_buy(t: int, ok: bool, price: int) -> void :
	var what: = tool_label(t)
	if ok:
		var men: = SupplyNet.men_for_tool(t)
		PlayLog.note("BUY", "%s  %d supply%s%s" % [what, price, 
			(", %d men" % men) if men > 0 else "", "  (sent to the host)" if Net.puppet() else ""])
		return
	var why: = tool_locked(t)
	if why == "" and budget() < price:
		why = "NOT ENOUGH SUPPLY"
	PlayLog.note("REFUSED", "%s  %s" % [what, why if why != "" else "not taken"])




func _shed_held(t: int) -> Facility:
	var f: = selected_facility
	if f == null or not is_instance_valid(f) or f.team != team or int(f.kind) != int(TOOL_TRAINER[t]):
		return null
	return f


func _buy_unit_now(t: int, play_ring_sound: bool, below: bool) -> bool:
	if game == null or game.supply == null or not unit_tool(t):
		return false
	if DefendCards.sells(team, t):
		return DefendCards.buy(self, t)

	if t == Tool.SQ_SF:
		return false
	if tool_locked(t) != "":
		return false




	if Net.puppet():
		if budget() < int(ceil(price_of(t))):
			return false

		if not game.supply.has_men(team, SupplyNet.men_for_tool(t)):
			return false
		return _net_send("_buy_unit", [t, play_ring_sound, bool(game.get("view_below"))])
	if t == Tool.TRUCK:



		var f: = _truck_target()
		if not game.supply.buy_truck(team, f):
			return false
		if play_ring_sound and f != null:
			game.on_sound(null, f.global_position, Game.Sfx.RADIO, false)
		return true
	if t == Tool.AMMO_TRUCK:



		var f: = _truck_target()
		var at_base: Fob = game.supply.buy_ammo_truck(team, f)
		if at_base == null:
			return false
		if play_ring_sound:
			game.on_sound(null, at_base.global_position, Game.Sfx.RADIO, false)
		return true


	if t == Tool.EXCAVATOR and game.supply.producer(team, Facility.Kind.FACTORY, true, false, _ally_force(), 
			_ally_force() >= 0) == null:
		var dig_base: Fob = DiggerBook.buy(game.supply, team, _truck_target())
		if dig_base == null:
			return false
		if play_ring_sound:
			game.on_sound(null, dig_base.global_position, Game.Sfx.RADIO, false)
		return true
	if TOOL_TRAINER[t] == Facility.Kind.FACTORY\
	and Faction.calls_in(Game.faction_of(team), TOOL_UNIT[t]):



		if not game.supply.call_tank(team, TOOL_UNIT[t], price_of(t)):
			return false
		var r: Vehicle = game.supply.radar_of(team)
		if play_ring_sound and r != null:
			game.on_sound(null, r.global_position, Game.Sfx.RADIO, false)
		return true


	var at = game.supply.train(team, TOOL_TRAINER[t], TOOL_UNIT[t], price_of(t), 
		below or bool(game.get("view_below")), _shed_held(t))
	if at == null:
		return false





	if play_ring_sound:
		game.on_sound(null, at.global_position, Game.Sfx.RADIO, false)
	return true




func _draw_casualty_points() -> void :
	if not Ambulance.on or game == null or game.supply == null or _overlay == null:
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	for f in game.supply.facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != Facility.Kind.MEDIC_TENT or f.rally == Vector3.INF\
		or f == selected_facility:
			continue
		var w: Vector3 = f.rally + Vector3.UP * 0.2
		if cam.is_position_behind(w):
			continue
		var c: = cam.unproject_position(w)
		var r: = 6.0
		_overlay.draw_rect(Rect2(c - Vector2(r + 2.0, r + 2.0), Vector2(r + 2.0, r + 2.0) * 2.0), Color(0.92, 0.93, 0.9, 0.85))
		_overlay.draw_rect(Rect2(c - Vector2(r, 2.0), Vector2(r * 2.0, 4.0)), Color(0.13, 0.55, 0.24))
		_overlay.draw_rect(Rect2(c - Vector2(2.0, r), Vector2(4.0, r * 2.0)), Color(0.13, 0.55, 0.24))




func ambulance_why(f: Facility) -> String:
	if not Ambulance.on:
		return "OFF"
	if game == null or game.supply == null or f == null or not is_instance_valid(f) or f.team != team\
	or not f.built or f.hp <= 0.0:
		return "NO TENT"
	if Ambulance.of_tent(f) != null:
		return "ONE AT THIS TENT"
	if float(budget()) < float(Ambulance.PRICE):
		return "NOT ENOUGH SUPPLY"
	if not game.supply.has_men(team, Ambulance.CREW_MEN, force):
		return "NO MEN"
	return ""


func train_ambulance(f: Facility) -> bool:
	if ambulance_why(f) != "":
		return false
	if Net.puppet():
		return _net_send("train_ambulance", [f])
	var hull: = Ambulance.train(game, team, force, f)
	if hull != null:
		game.on_sound(null, f.global_position, Game.Sfx.RADIO, false)
	return hull != null





func medevac_why(f: Facility) -> String:
	if game == null or game.supply == null or f == null or not is_instance_valid(f) or f.team != team\
	or not f.built or f.hp <= 0.0:
		return "NO TENT"
	if f.medic_count() >= Facility.MEDICS_PER_TENT or ( not Net.puppet() and f.medic_room() <= 0):
		return "TENT FULL"
	if float(budget()) < price_of(Tool.MEDEVAC):
		return "NOT ENOUGH SUPPLY"
	if not game.supply.has_men(team, SupplyNet.men_for_tool(Tool.MEDEVAC)):
		return "NO MEN"
	return ""


func train_medevac(f: Facility) -> bool:
	if medevac_why(f) != "":
		return false
	if Net.puppet():
		return _net_send("train_medevac", [f])
	var ok: bool = game.supply.train_at(team, f, TOOL_UNIT[Tool.MEDEVAC], price_of(Tool.MEDEVAC))
	if ok:
		game.on_sound(null, f.global_position, Game.Sfx.RADIO, false)
	if PlayLog.on:
		PlayLog.note("BUY" if ok else "REFUSED", "MEDEVAC at the medic tent  %d supply" % int(ceil(price_of(Tool.MEDEVAC))))
	return ok




func _nearest_own_base() -> Vector3:
	if game == null or game.supply == null:
		return Vector3.INF
	var best: = Vector3.INF
	var far: = INF
	var eye: Vector3 = game.camera_focus() if game.has_method("camera_focus")\
	else Vector3.ZERO
	for f in game.supply.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built:
			continue
		var d: float = f.global_position.distance_to(eye)
		if d < far:
			far = d
			best = f.global_position
	return best






static var old_ring_key: bool = UserArgs.args.has("--oldbuildringkey")



func ring_on_b() -> bool:
	return old_ring_key or _rts_sidebar == null





func open_ring(at: = Vector2(-1.0, -1.0)) -> void :
	if _build_ring == null:
		return
	var items: = ring_items()
	if items.is_empty():
		return
	if at.x < 0.0:
		at = get_viewport().get_mouse_position()
	_build_ring.show_at(at, items, build_mode)




func _ring_refresh() -> void :
	if _build_ring != null and _build_ring.open:
		_build_ring.update_items(ring_items())


func _ring_chose(t: int) -> void :











	if t == Tool.AIRSTRIKE and strikes_ready() > 0:
		_begin_airstrike()
		return

	if t == Tool.NUKE and nukes_ready() > 0:
		toggle_nuke()
		return

	if t == Tool.SQ_SF:
		_begin_sf()
		return
	if unit_tool(t):
		_buy_unit(t)
		return
	tool = t
	build_mode = true
	_dragging = false
	_erasing = false

	_drop_fob()











	if _site_tool(t) or (t == Tool.TRENCH and brush_ready() and not TrenchFit.old):
		if selected_men.is_empty():
			selected_men = _held_squad_men()
	else:
		selected_men.clear()


	if _site_tool(t) or t == Tool.TRENCH:
		var diggers: = _held_diggers()
		selected_vehicles.clear()
		selected_vehicles.append_array(diggers)
	else:
		selected_vehicles.clear()
	squad_held = false





	_hover = _cell_under_mouse()
	_refresh_ghost()





func _sidebar_chose(t: int) -> void :

	if out_watching:
		return
	if t == Tool.AIRSTRIKE and strikes_ready() > 0:
		_begin_airstrike()
		return
	if t == Tool.NUKE and nukes_ready() > 0:
		toggle_nuke()
		return

	if t == Tool.SQ_SF:
		_begin_sf()
		return
	if unit_tool(t):
		if _buy_unit(t, false) and _rts_sidebar != null\
		and is_instance_valid(_rts_sidebar):
			_rts_sidebar.purchase_accepted(t)
		return
	_ring_chose(t)




func _sidebar_cancel(t: int) -> void :
	if cancel_unit(t) and _rts_sidebar != null and is_instance_valid(_rts_sidebar):
		_rts_sidebar.cancel_accepted(t)






func cancel_unit(t: int) -> bool:
	if game == null or game.supply == null or not unit_tool(t) or spectating:
		return false
	if DefendCards.sells(team, t):
		return DefendCards.cancel(self, t)
	if Net.puppet():
		return _net_send("cancel_unit", [t])
	var back: Vector2 = game.supply.cancel_unit(team, t)
	if back.x < 0.0:
		return false
	PlayLog.note("CANCELLED", "%s off the book, %d supply%s back" % [tool_label(t), 
		int(round(back.x)), (" and %d men" % int(back.y)) if back.y > 0.0 else ""])
	return true


func _ring_dismissed(stop_building: bool) -> void :
	if stop_building:
		build_mode = false
		_dragging = false
		_refresh_ghost()




func my_squads() -> Array:
	var out: Array = []
	if game == null:
		return out
	for sq in game.squads:
		if sq.team == team and _mine(sq):


			if M35Truck.on and HowitzerCrew.hides_squad(sq):
				continue
			out.append(sq)
	return out







func _mine(o) -> bool:
	if CampaignUnit.forces_of(team) < 2:
		return true
	if o is Squad:
		for m in (o as Squad).alive():
			var b = m.body if m is SoldierBrain else m
			if b != null and is_instance_valid(b):
				return int(b.get("force")) == force
		return true
	var body = o.body if o is SoldierBrain else o
	if body == null or not is_instance_valid(body):
		return false
	var f = body.get("force")
	return f == null or int(f) == force


func selected_squad() -> Squad:
	var mine: = my_squads()
	if selected < 0 or selected >= mine.size():
		return null
	return mine[selected]






















func my_vehicles() -> Array:
	var out: Array = []
	if game == null:
		return out
	for v in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.dead\
		and ( not v.is_soft_skin() or _reserve_lorry(v)) and _mine(v):
			out.append(v)
	return out








func my_men() -> Array:
	var out: Array = []
	for sq in my_squads():
		for m in sq.alive():
			out.append(m)
	return out










func _aboard_aircraft(m) -> bool:
	if m == null or m.body == null or m.body.carrier == null:
		return false
	var c: Vehicle = m.body.carrier
	return is_instance_valid(c) and c.heli != null







func _unhandled_input(e: InputEvent) -> void :





	if UNIT_MARKS.unit_ui_all and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F4\
	and not (e.alt_pressed or e.ctrl_pressed or e.meta_pressed or e.shift_pressed)\
	and not ChatBox.typing and not PlayLog.typing:
		toggle_unit_ui()
		get_viewport().set_input_as_handled()
		return


	if game != null and game.get("sandbox") != null and SandboxBuild.deploy_gate(self, e):
		return
	if (e is InputEventMouseButton or e is InputEventKey) and not selected_men.is_empty():


		var orders: Dictionary = FIELD_ORDER.snapshot(selected_men)


		var hands: Dictionary = DIRECT.snapshot(selected_men)

		var boarders: Dictionary = _boarding_before()

		var walkers: Dictionary = HULL_WALK.snapshot(selected_men)
		DIRECT.hand += 1
		if squads_on and not old_pick:
			var before: = _alone_before()
			_take_input(e)
			_alone_after(before)
		else:
			_take_input(e)
		DIRECT.hand -= 1
		FIELD_ORDER.settle(orders)
		DIRECT.settle(hands)
		_boarding_after(boarders)
		HULL_WALK.settle(walkers)
		return
	_take_input(e)





func _alone_before() -> Dictionary:
	var out: = {}
	if not squads_on or old_pick:
		return out
	var whole: Array = []
	var asked: = false
	for m in selected_men:
		if not is_instance_valid(m) or m.squad == null or not is_instance_valid(m.squad)\
		or not m.squad.formed or m.body == null:
			continue
		if not asked:
			whole = held_squads()
			asked = true
		if not whole.has(m.squad):
			out[m] = [m.squad, _order_sig(m)]


	if SquadDrill.orders_kept_on and asked and not Net.puppet():
		var on_move: = {}
		for sq in whole:
			if _ours_formed(sq) and sq.cmd == Squad.Cmd.MOVE and sq.drill != null and not sq.drill.firm:
				var sigs: = {}
				for m in sq.alive():
					if is_instance_valid(m) and m.body != null:
						sigs[m] = _order_sig(m)
				on_move[sq] = [_squad_word(sq), sigs]
		if not on_move.is_empty():
			out[WHOLE_ON_MOVE] = on_move
	return out





func _alone_after(before: Dictionary) -> void :
	for m in before:
		if not is_instance_valid(m) or m.body == null or m.squad == null\
		or not is_instance_valid(m.squad):
			continue
		var was: Array = before[m]
		if m.squad == was[0] and was[1] != _order_sig(m):
			m.squad.send_alone(m)
	var on_move = before.get(WHOLE_ON_MOVE)
	if on_move is Dictionary:
		for sq in on_move:
			_ended_by_hand(sq, on_move[sq])




const WHOLE_ON_MOVE: = &"the squads held whole on a move"



static func _squad_word(sq) -> Array:
	return [sq.cmd, sq.cmd_at, sq.breach_at, sq.drill.marches if sq.drill != null else -1]








func _ended_by_hand(sq, rec: Array) -> void :
	if not _ours_formed(sq) or sq.drill == null or Net.puppet():
		return
	if sq.cmd != Squad.Cmd.MOVE or sq.drill.firm or _squad_word(sq) != rec[0]:
		return


	for m in sq.alive():
		if is_instance_valid(m) and m.body != null and (m.body.carrier != null or TroopBay.boarding(m.body)):
			return
	var was: Dictionary = rec[1]
	var hands: = 0
	var changed: = false
	for m in sq.alive():
		if not is_instance_valid(m) or m.body == null or m.suspended or sq.away(m):
			continue
		if not sq.drill.his_own(m):
			return
		hands += 1
		if not was.has(m) or was[m] != _order_sig(m):
			changed = true
	if hands > 0 and changed:
		sq.end_move_by_hand()



static func _order_sig(m) -> Array:
	return [m.order_at, m.suspended, m.body.carrier, m.build_job_at, m.order_house, 
		m.order_garrison]


func _take_input(e: InputEvent) -> void :
	if game == null or trench == null:
		return



	if out_watching:
		return
	if spectating:




		if free_strikes:
			if _strike and _strike_input(e):
				get_viewport().set_input_as_handled()
				return

			if _nuke and _nuke_input(e):
				get_viewport().set_input_as_handled()
				return
			if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_P:
				toggle_airstrike()
				get_viewport().set_input_as_handled()
				return



		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT\
		and game.tunnels != null and _hatch_under_mouse() != null:
			game.set_view_below( not bool(game.get("view_below")))
			get_viewport().set_input_as_handled()
		return


	if tos_plan != null and tos_plan.is_open():
		if tos_plan.input(e):
			get_viewport().set_input_as_handled()
			return

	if direct_plan != null and direct_plan.is_open():
		if direct_plan.input(e):
			get_viewport().set_input_as_handled()
			return

	if mount_top_tool != null and mount_top_tool.is_open():
		if mount_top_tool.input(e):
			get_viewport().set_input_as_handled()
			return



	if _picking != null or _aiming != null or not _dropping.is_empty():
		if _pick_input(e):
			get_viewport().set_input_as_handled()
			return

	if _placing != Placing.NONE:
		if _place_input(e):
			get_viewport().set_input_as_handled()
			return

	if _strike:
		if _strike_input(e):
			get_viewport().set_input_as_handled()
			return

	if _drone_aim:
		if _drone_aim_input(e):
			get_viewport().set_input_as_handled()
			return

	if _nuke:
		if _nuke_input(e):
			get_viewport().set_input_as_handled()
			return

	if _sf_aim != null and _sf_aim.active:
		if _sf_aim.input(e):
			get_viewport().set_input_as_handled()
			return


	if IED_PLACE.input(self, e):
		get_viewport().set_input_as_handled()
		return

	if e is InputEventKey and e.pressed and not e.echo:


		if _standing_pressed and e.keycode == KEY_ESCAPE:
			_standing_cancel()
			get_viewport().set_input_as_handled()
			return

		if e.keycode == KEY_ESCAPE and atgm_drag != null and atgm_drag.pressing:
			atgm_drag.cancel()
			get_viewport().set_input_as_handled()
			return


		if e.keycode == KEY_ESCAPE and way_back_drag != null and way_back_drag.pressing:
			way_back_drag.cancel()
			get_viewport().set_input_as_handled()
			return
		if not build_mode and WAY_BACK.on and way_back_drag_of().key(e):
			get_viewport().set_input_as_handled()
			return

		if DIRECT.on and not build_mode and direct_plan_of().key(e):
			get_viewport().set_input_as_handled()
			return





		if game.locked and not (e.keycode == KEY_B or e.keycode == KEY_SLASH
				or (e.keycode == KEY_P and free_strikes)
				or (e.keycode == KEY_ESCAPE and build_mode)


				or (brush_active() and e.keycode in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT, KEY_COMMA, 
					KEY_PERIOD, KEY_SEMICOLON])

				or e.keycode == KEY_BACKSPACE
				or (squads_on and (e.keycode == KEY_S and e.shift_pressed
					or (e.keycode >= KEY_1 and e.keycode <= KEY_9) or e.keycode == KEY_0
					or e.keycode == KEY_DELETE))):
			return


		if (e.keycode == KEY_BACKSPACE or e.keycode == KEY_DELETE) and _stake_key():
			get_viewport().set_input_as_handled()
			return
		if game.locked and e.keycode == KEY_BACKSPACE:
			return



		if _squad_key(e):
			get_viewport().set_input_as_handled()
			return
		match e.keycode:
			KEY_SLASH:


				_open_help()
			KEY_B:










				if not ring_on_b():
					return
				if _build_ring != null and _build_ring.open:
					_build_ring.close()
				else:
					open_ring()
				get_viewport().set_input_as_handled()
			KEY_F4 when not UNIT_MARKS.unit_ui_all:



				if game.has_method("set_unit_markers"):
					game.set_unit_markers((int(game.get("unit_markers")) + 1) % UnitBadge.MARKER_NAME.size())
					_note_now("UNIT MARKERS:  " + String(UnitBadge.MARKER_NAME[
						clampi(int(game.get("unit_markers")), 0, UnitBadge.MARKER_NAME.size() - 1)]))
				get_viewport().set_input_as_handled()
			KEY_0 when not game.locked:




				toggle_unit_ui()
				get_viewport().set_input_as_handled()
			KEY_BACKSLASH:

				if game.has_method("set_speech_bubbles"):
					game.set_speech_bubbles( not SpeechBubbles.enabled)
					_note_now("SPEECH BUBBLES:  %s"
						%("ON" if SpeechBubbles.enabled else "OFF"))
				get_viewport().set_input_as_handled()
			KEY_ESCAPE when build_mode:
				cancel_build()
				get_viewport().set_input_as_handled()

			KEY_ESCAPE when game.get("campaign") != null and is_instance_valid(game.campaign) and bool(game.campaign.get("reserve_armed")):
				game.campaign.reserve_armed = false
				get_viewport().set_input_as_handled()
			KEY_1, KEY_2, KEY_3, KEY_4:
				var i: int = e.keycode - KEY_1
				if i < my_squads().size():
					selected = i
					squad_held = true
					build_mode = false
					_drop_fob()



					selected_men.clear()
					selected_vehicles.clear()
				get_viewport().set_input_as_handled()
			KEY_5, KEY_6, KEY_7, KEY_8, KEY_9:











				var t: int = e.keycode - KEY_5
				if t < TOOL_NAME.size() and tool_available(t):
					tool = t
					build_mode = true
					_refresh_ghost()
				get_viewport().set_input_as_handled()




			KEY_COMMA when line_tool_active() and tool == Tool.TANKTRAP:
				_line_rows = 1
				_remake_line()
				_refresh_ghost()
				get_viewport().set_input_as_handled()
			KEY_PERIOD when line_tool_active() and tool == Tool.TANKTRAP:
				_line_rows = 2
				_remake_line()
				_refresh_ghost()
				get_viewport().set_input_as_handled()
			KEY_COMMA when brush_active():
				set_brush_kind(wrapi(_brush_kind - 1, 0, BRUSH_KIND_NAME.size()))
				get_viewport().set_input_as_handled()
			KEY_PERIOD when brush_active():
				set_brush_kind(wrapi(_brush_kind + 1, 0, BRUSH_KIND_NAME.size()))
				get_viewport().set_input_as_handled()
			KEY_BRACKETLEFT when brush_active():
				step_brush_style(-1)
				get_viewport().set_input_as_handled()
			KEY_BRACKETRIGHT when brush_active():
				step_brush_style(1)
				get_viewport().set_input_as_handled()



			KEY_BRACKETLEFT:
				var n: = order_tunnel(true)
				if n > 0:
					_note_now("%d DOWN THE HATCH" % n)
				get_viewport().set_input_as_handled()
			KEY_BRACKETRIGHT:
				var n2: = order_tunnel(false)
				if n2 > 0:
					_note_now("%d CLIMBING OUT" % n2)
				get_viewport().set_input_as_handled()


			KEY_SEMICOLON when brush_active() or (build_mode and tool == Tool.BUNKER):
				_brush_flip = not _brush_flip
				_remake_brush()
				_refresh_ghost()
				get_viewport().set_input_as_handled()
			KEY_TAB when build_mode:





				for _i in TOOL_NAME.size():
					tool = wrapi(tool + 1, 0, TOOL_NAME.size())
					if tool_available(tool) and not unit_tool(tool):
						break
				_refresh_ghost()
				get_viewport().set_input_as_handled()
			KEY_A:





				if _begin_fire_mission():
					get_viewport().set_input_as_handled()
			KEY_M: verb = Squad.Cmd.MOVE
			KEY_F:











				var view: = _camera_follow_target()
				if game.unit_view_active() or view != null:
					game.cycle_unit_view(view)
					get_viewport().set_input_as_handled()
				else:
					verb = Squad.Cmd.HOLD
			KEY_T:











				if _garrison_click(_nearest_holdable()):
					get_viewport().set_input_as_handled()
			KEY_L:





				if _dismount_key():
					get_viewport().set_input_as_handled()
			KEY_V: verb = Squad.Cmd.SUPPRESS
			KEY_Z: verb = Squad.Cmd.FLANK_L
			KEY_X: verb = Squad.Cmd.FLANK_R
			KEY_C:





				var target: = _camera_follow_target()
				if game.camera_following() or target != null:
					game.toggle_follow_camera(target)
					get_viewport().set_input_as_handled()
				else:
					verb = Squad.Cmd.ASSAULT







			KEY_P when free_strikes:
				toggle_airstrike()
				get_viewport().set_input_as_handled()
			KEY_P: verb = Squad.Cmd.CAPTURE
			KEY_U:




				var sq: = selected_squad()
				if sq != null:
					if Net.puppet():
						_net_send("@force_rescue")
					else:
						sq.force_rescue = true
				get_viewport().set_input_as_handled()
			KEY_R when game.operation != null:






				if Net.puppet():
					_net_send("@call_in")
					game.look_at_ground(game.operation.landing_point(team))
					get_viewport().set_input_as_handled()
					return
				var op = game.operation
				var to: = Vector3.ZERO
				var sq: = selected_squad()
				if sq != null:
					to = sq.objective
				if op.call_in(team, to):
					game.look_at_ground(op.landing_point(team))
					if sq != null and sq.leader != null\
					and is_instance_valid(sq.leader):
						game.on_sound(sq.leader.body, 
							sq.leader.body.global_position, Game.Sfx.RADIO)
				get_viewport().set_input_as_handled()
			KEY_Y when game.operation != null:




				game.look_at_ground(game.operation.landing_point(team))
				get_viewport().set_input_as_handled()
			KEY_BACKSPACE:



				if Net.puppet():
					_net_send("@backspace")
					get_viewport().set_input_as_handled()
					return
				var held: = false
				for v in selected_vehicles:
					if is_instance_valid(v):
						v.cancel_orders()


						if claim_hulls:
							v.player = false
						held = true
				for m in selected_men:
					if is_instance_valid(m):
						m.clear_order()
						held = true
				if not held:
					var sq: = selected_squad()
					if sq != null:
						sq.cmd = Squad.Cmd.NONE
						sq.force_rescue = false
				get_viewport().set_input_as_handled()
		return

	if e is InputEventMouseButton:



		if e.shift_pressed:
			if _shift_click(e):
				get_viewport().set_input_as_handled()



			elif shift_queue_on and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed and not build_mode\
			and waypoints_on and _queue_click():
				get_viewport().set_input_as_handled()
			return
		if e.button_index == MOUSE_BUTTON_LEFT and e.pressed:

			if not e.double_click:
				_last_click = {}

			if not build_mode and _op_place != null and not e.double_click and _op_place.click():
				get_viewport().set_input_as_handled()
				return


			if not build_mode and _reserve_click():
				get_viewport().set_input_as_handled()
				return
			if build_mode:







				if e.double_click:
					_undo_click()
					cancel_build()
					get_viewport().set_input_as_handled()
					return

				if tool == Tool.OUTPOST and op_place().pick():
					get_viewport().set_input_as_handled()
					return


				if tool == Tool.NETTING and _renet_click(_ground_under_mouse()):
					get_viewport().set_input_as_handled()
					return
				_from = _cell_under_mouse()
				_dragging = true
				_erasing = false

				_nest_press = get_viewport().get_mouse_position()
				_nest_face = Vector3.ZERO


				_pit_press = _ground_under_mouse() if tool == Tool.TANKPIT\
				or tool == Tool.BUNKER or tool == Tool.OUTPOST else Vector3.INF
				_pit_face = Vector3.ZERO

				if _nest_tool():
					_nest_site_from = Vector2i(-9999, -9999)
					_nest_snap()
			else:



				if e.double_click:


					if _unit_marks != null and not build_mode:
						var mark_hit: Dictionary = _unit_marks.at(get_viewport().get_mouse_position())
						if not mark_hit.is_empty() and _pick_kind(mark_hit, _additive(e)):
							get_viewport().set_input_as_handled()
							return



					if _undo_click():
						get_viewport().set_input_as_handled()
						return


					if not build_mode and BASE_CLICK.give_back(self):
						get_viewport().set_input_as_handled()
						return




					var hv: = _grad_under_mouse()
					if hv != null and not BASE_CLICK.takes(self, hv):
						hv = null
					if not build_mode and hv != null\
					and hv.launcher is HeavyArtilleryLauncher\
					and _grad_click(hv):
						get_viewport().set_input_as_handled()
						return




					var tr: = _mountable_under_mouse()
					if tr != null and not BASE_CLICK.takes(self, tr):
						tr = null
					if tr != null:



						var msq: Squad = MECH_SQUAD.squad_of_carrier(game, tr, team)
						if msq != null and held_squads().has(msq):
							if tr.bay.aboard() > 0:
								_unload(tr)
							else:
								_load(tr)
							get_viewport().set_input_as_handled()
							return






						if not selected_men.is_empty():
							if _offer_ride(tr):
								get_viewport().set_input_as_handled()
								return
						elif tr.bay.aboard() > 0:
							_unload(tr)
							get_viewport().set_input_as_handled()
							return


					if not build_mode and not selected_men.is_empty()\
					and _hatch_click(_hatch_under_mouse()):
						get_viewport().set_input_as_handled()
						return

					var m = _man_for_click()






					if m != null and _open_drone_panel(m, e):
						get_viewport().set_input_as_handled()
						return
					if m != null:


						if squad_click() and _unit_marks != null and m.squad != null and is_instance_valid(m.squad)\
						and not Input.is_key_pressed(KEY_ALT)\
						and _pick_kind(_unit_marks.entry_of(m.squad), _additive(e)):
							get_viewport().set_input_as_handled()
							return
						_select_squad_of(m, _additive(e))
						get_viewport().set_input_as_handled()
						return













					if not build_mode and _nest_click(_nest_under_mouse()):
						get_viewport().set_input_as_handled()
						return
					if not build_mode\
					and _garrison_click(_hover_garrison_target(), true):
						get_viewport().set_input_as_handled()
						return
				_boxing = true
				_box_from = get_viewport().get_mouse_position()
				_box_to = _box_from
				_overlay.queue_redraw()
				_ui_overlay.queue_redraw()
			get_viewport().set_input_as_handled()
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:


			if not build_mode and _rally_click():
				get_viewport().set_input_as_handled()
				return


			if not build_mode and WAY_BACK.on and Input.is_key_pressed(KEY_R)\
			and way_back_drag_of().press(_ground_under_mouse()):
				get_viewport().set_input_as_handled()
				return


			if not build_mode and e.alt_pressed and waypoints_on and _queue_click():
				get_viewport().set_input_as_handled()
				return










			if not build_mode and _capture_click():
				get_viewport().set_input_as_handled()
				return
			if not build_mode and _attack_cue_click():
				get_viewport().set_input_as_handled()
				return





			var who = _man_under_mouse()
			if who != null and _begin_drone_pick(who, e):
				get_viewport().set_input_as_handled()
				return





			if not build_mode and _stance_click(who):
				get_viewport().set_input_as_handled()
				return
			if not build_mode and who == null and _hull_wheel_click():
				get_viewport().set_input_as_handled()
				return




			if not build_mode and _rescue_click(_casualty_under_mouse()):
				get_viewport().set_input_as_handled()
				return


			if not build_mode and _free_click(_prisoner_under_mouse()):
				get_viewport().set_input_as_handled()
				return






			if not build_mode:
				var pr_take = _enemy_prisoner_under_mouse()
				if pr_take != null:
					_take_click(pr_take)
					get_viewport().set_input_as_handled()
					return





			if not build_mode and _build_click(_work_under_mouse()):
				get_viewport().set_input_as_handled()
				return







			if not build_mode and _hatch_click(_hatch_under_mouse()):
				get_viewport().set_input_as_handled()
				return




			if not build_mode and _gear_click(_gear_under_mouse()):
				get_viewport().set_input_as_handled()
				return



			if not build_mode and _repair_click(_repair_under_mouse()):
				get_viewport().set_input_as_handled()
				return


			if not build_mode and _salvage_click(_wreck_under_mouse()):
				get_viewport().set_input_as_handled()
				return





			if not build_mode and _drop_click(_mountable_under_mouse()):
				get_viewport().set_input_as_handled()
				return














			if not build_mode and _transport_click(_mountable_under_mouse()):
				get_viewport().set_input_as_handled()
				return

			if not build_mode and selected_men.is_empty() and not selected_vehicles.is_empty()\
			and _pickup_click(_man_under_mouse()):
				get_viewport().set_input_as_handled()
				return




			if not build_mode and not selected_men.is_empty() and _cover_click(_vehicle_under_mouse()):
				get_viewport().set_input_as_handled()
				return


			if not build_mode and _reserve_click():
				get_viewport().set_input_as_handled()
				return


			if not build_mode and _truck_follow_click():
				get_viewport().set_input_as_handled()
				return






			if not build_mode and _grad_click(_grad_under_mouse()):
				get_viewport().set_input_as_handled()
				return




			if not build_mode and _mortar_click(_mortar_under_mouse()):
				get_viewport().set_input_as_handled()
				return










			if not build_mode and _nest_click(_nest_under_mouse()):
				get_viewport().set_input_as_handled()
				return





			if not build_mode and _attack_under_mouse_click():
				get_viewport().set_input_as_handled()
				return




			if not build_mode and atgm_drag_of().press():
				get_viewport().set_input_as_handled()
				return














			if not build_mode and _medic_click(_ground_under_mouse()):
				_say(RadioChatter.Act.MOVE)
				get_viewport().set_input_as_handled()
				return
			if not build_mode and _garrison_click(_hover_garrison_target(), true):


				_say(RadioChatter.Act.MOVE)






				_order_vehicles_to(_ground_under_mouse())
				get_viewport().set_input_as_handled()
				return
			if build_mode:
				_last_click = {}
				if _dragging and not _erasing:



					_abort_drag()
				else:




					_from = _cell_under_mouse()
					_dragging = true
					_erasing = true
					_rpress = get_viewport().get_mouse_position()
					_rdrag_far = false
					_rdrag = false
			elif not selected_men.is_empty() or not selected_vehicles.is_empty():



				var to: = _ground_under_mouse()




				if _fire_press_on(to, e):
					get_viewport().set_input_as_handled()
					return


				if CommandLayout.on and order_drag_of().press(to):
					get_viewport().set_input_as_handled()
					return


				if _defend_press_on(to):
					get_viewport().set_input_as_handled()
					return



				if _standing_press_on(to):
					get_viewport().set_input_as_handled()
					return
				hull_hand(false)
				_order_men_to(to)
				_order_vehicles_to(to)




				_say(standing_said)
			elif not squad_held and (game.supply != null\
			or _stake_at(_ground_under_mouse()) != TrenchNet.NONE) and TrenchMarkers.press(self):
				pass
			else:
				_order_at(_ground_under_mouse())
			get_viewport().set_input_as_handled()
		elif not e.pressed and e.button_index == MOUSE_BUTTON_RIGHT\
		and way_back_drag != null and way_back_drag.pressing:
			way_back_drag.release()
			get_viewport().set_input_as_handled()
		elif not e.pressed and e.button_index == MOUSE_BUTTON_RIGHT\
		and atgm_drag != null and atgm_drag.pressing:
			atgm_drag.release()
			get_viewport().set_input_as_handled()
		elif not e.pressed and e.button_index == MOUSE_BUTTON_RIGHT\
		and _unstake_press != Vector2.INF:
			TrenchMarkers.release(self)
			get_viewport().set_input_as_handled()
		elif not e.pressed and e.button_index == MOUSE_BUTTON_RIGHT\
		and _fire_press != Vector2.INF:
			_fire_release()
			get_viewport().set_input_as_handled()
		elif not e.pressed and e.button_index == MOUSE_BUTTON_RIGHT\
		and _defend_press != Vector3.INF:
			_defend_release()
			get_viewport().set_input_as_handled()
		elif not e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and _standing_pressed:
			_standing_release()
			get_viewport().set_input_as_handled()
		elif not e.pressed and _boxing and e.button_index == MOUSE_BUTTON_LEFT:
			_boxing = false
			_box_to = get_viewport().get_mouse_position()
			_overlay.queue_redraw()
			_ui_overlay.queue_redraw()
			if _box_from.distance_to(_box_to) < BOX_MIN:
				_click_select(_box_to, _additive(e))
			else:
				_box_select(_box_from, _box_to, _additive(e))
			get_viewport().set_input_as_handled()
		elif not e.pressed and _dragging\
		and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:



			if _erasing and not _rdrag and get_viewport().get_mouse_position()\
			.distance_to(_rpress) < _erase_px():
				cancel_build()
			else:
				_commit()
			get_viewport().set_input_as_handled()

	elif e is InputEventMouseMotion:
		if way_back_drag != null and way_back_drag.pressing:
			way_back_drag.motion()
		if atgm_drag != null and atgm_drag.pressing:
			atgm_drag.motion()
		if _unstake_press != Vector2.INF:
			TrenchMarkers.motion(self)
		elif not build_mode and not _boxing:
			TrenchMarkers.hover(self)
		if _fire_press != Vector2.INF:
			_fire_motion()
		elif _defend_press != Vector3.INF:
			_defend_motion()
		elif _standing_pressed:
			_sec_motion()
		elif _boxing:
			_box_to = get_viewport().get_mouse_position()
			_overlay.queue_redraw()
			_ui_overlay.queue_redraw()
		elif build_mode:
			if _dragging and _erasing:
				var from_press: = get_viewport().get_mouse_position().distance_to(_rpress)
				if from_press >= _erase_px():
					_rdrag = true
				if from_press >= ERASE_STANDING_PX:
					_rdrag_far = true
			if _nest_aiming():
				_nest_motion()
			var c: = _cell_under_mouse()
			if c != _hover:
				_hover = c
				_refresh_ghost()









func _open_drone_panel(m, e: InputEvent) -> bool:
	if m == null or m.body == null or m.body.drone_op == null:
		return false
	if _additive(e):
		return false


	selected_men = [m]
	selected_vehicles.clear()
	_follow_selection()
	_picking = null
	_panel.open(m.body.drone_op, get_viewport().get_mouse_position())
	return true




func _begin_drone_pick(m, e: InputEvent) -> bool:
	if m == null or m.body == null or m.body.drone_op == null or _additive(e):
		return false
	var op: DroneOperator = m.body.drone_op
	if not op.ready_to_launch():
		return _open_drone_panel(m, e)
	selected_men = [m]
	selected_vehicles.clear()
	_follow_selection()
	_picking = op
	_pick_radius = op.area_radius
	FpvPilot.offer(self, op)
	return true


func _begin_pick() -> void :
	if _panel.op == null and selected_men.is_empty():
		return



	for m in selected_men:
		if is_instance_valid(m) and m.body.drone_op != null:
			_picking = m.body.drone_op
			_pick_radius = m.body.drone_op.area_radius
			return


func _relaunch() -> void :
	if Net.puppet():
		_net_send("_relaunch")
		return
	for m in selected_men:
		if is_instance_valid(m) and m.body.drone_op != null:
			var op: DroneOperator = m.body.drone_op
			if op.area != Vector3.INF:
				op.launch_at(op.area, op.area_radius)
				_radio_from(m)
			return




func _fly_fpv() -> void :
	_picking = null
	for m in selected_men:
		if is_instance_valid(m) and m.body.drone_op != null:
			FpvPilot.request(game, m.body.drone_op)
			return


func _stand_down() -> void :
	if Net.puppet():
		_net_send("_stand_down")
		return
	for m in selected_men:
		if is_instance_valid(m) and m.body.drone_op != null:
			m.body.drone_op.stand_down()
			return





func _pick_input(e: InputEvent) -> bool:
	if not _dropping.is_empty():
		return _drop_input(e)
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		_picking = null
		_aiming = null
		_fire_press = Vector2.INF
		_fire_left = false
		_fire_all = false
		return true

	if _fire_press != Vector2.INF:
		if e is InputEventMouseMotion:
			_fire_motion()
			return true
		if e is InputEventMouseButton and not e.pressed\
		and e.button_index == (MOUSE_BUTTON_LEFT if _fire_left else MOUSE_BUTTON_RIGHT):


			if _fire_left:
				_fire_left = false
				var lf: = _fire_from
				var lb = _fire_bat

				var lu: = _fire_on_unit if not _fire_drag else null
				_fire_on_unit = null
				_fire_press = Vector2.INF
				_fire_drag = false
				_fire_bat = null
				if lb != null and is_instance_valid(lb):
					_picking = null
					_aim_again(lb)
					if lu != null and GunZeroing.can_target(lu, team):
						_commit_fire_unit(lu.global_position)
					else:
						_commit_fire_mission(lf)
				return true
			if not _fire_release():
				_picking = null
				_aiming = null
			return true
	if not (e is InputEventMouseButton) or not e.pressed:
		return false
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			var at: = _ground_under_mouse()
			if at != Vector3.INF:

				if _aiming != null and fire_card_on and fire_draw_on:
					_fire_press = get_viewport().get_mouse_position()
					_fire_from = at
					_fire_drag = false
					_fire_bat = _aiming
					_fire_left = true

					_fire_on_unit = null if _aim_air else _gun_target_under_mouse(_aiming)
				elif _aiming != null:
					var gu: Node3D = null if _aim_air else _gun_target_under_mouse(_aiming)
					if gu != null:
						_commit_fire_unit(gu.global_position)
					else:
						_commit_fire_mission(at)
				elif _picking != null:
					var op: = _picking
					_picking = null
					if Net.puppet():
						_net_send("@drone_launch", [op.body, at, _pick_radius])
					elif op.launch_at(at, _pick_radius):



						if game.has_method("on_sound")\
						and is_instance_valid(op.body):
							game.on_sound(op.body, op.body.global_position, 
								Game.Sfx.RADIO)
			return true
		MOUSE_BUTTON_RIGHT:





			if _aiming != null and fire_draw_on and right_fire_on:
				var at2: = _ground_under_mouse()
				if at2 != Vector3.INF:
					_fire_press = get_viewport().get_mouse_position()
					_fire_from = at2
					_fire_drag = false
					_fire_bat = _aiming
					return true
			_picking = null
			_aiming = null
			return true
		MOUSE_BUTTON_WHEEL_UP:


			if _aiming != null:
				_aim_radius = minf(_aim_radius + AIM_STEP, 
					_aiming.max_sheaf())
			else:
				_pick_radius = minf(_pick_radius + PICK_STEP, PICK_MAX)
			return true
		MOUSE_BUTTON_WHEEL_DOWN:
			if _aiming != null:
				_aim_radius = maxf(_aim_radius - AIM_STEP, 
					_aiming.min_sheaf())
			else:
				_pick_radius = maxf(_pick_radius - PICK_STEP, PICK_MIN)
			return true
	return false









func _drop_input(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		_dropping = []
		return true
	if not (e is InputEventMouseButton) or not e.pressed or e.shift_pressed:
		return false
	if e.button_index != MOUSE_BUTTON_LEFT and e.button_index != MOUSE_BUTTON_RIGHT:
		return false
	var at: = _ground_under_mouse()
	if at != Vector3.INF:
		_commit_drop(at)
	return true














func _drop_click(v: Vehicle) -> bool:
	if v == null or v.heli == null or not selected_men.is_empty():
		return false
	var hinds: Array = []
	if selected_vehicles.has(v):
		for h in selected_vehicles:
			if _can_drop(h):
				hinds.append(h)
	elif _can_drop(v):
		hinds.append(v)
	if hinds.is_empty():
		return false
	if not selected_vehicles.has(v):
		selected_vehicles = [v]
		squad_held = false
	_picking = null
	_aiming = null
	_dropping = hinds
	return true


func _can_drop(h) -> bool:
	return h is Vehicle and is_instance_valid(h) and not h.dead\
	and h.heli != null and h.heli.can_deliver()




func _commit_drop(at: Vector3) -> bool:
	if Net.puppet():
		var sent: = at != Vector3.INF and not _dropping.is_empty()\
		and _net_send("_commit_drop", [at])
		_dropping = []
		return sent
	var hinds: Array = _dropping.filter(_can_drop)
	_dropping = []
	if at == Vector3.INF or hinds.is_empty():
		return false
	var any: = false
	for pair in _drop_plan(at, hinds):
		var h: Vehicle = pair[0]
		var spot: Vector3 = pair[1]
		if h.deliver(spot, _threat_toward(spot, h.team)):
			_claim(h)
			any = true


	if any:
		_say(RadioChatter.Act.MOVE)
	return any














static func _drop_plan(at: Vector3, hinds: Array) -> Array:
	var n: = hinds.size()
	var out: Array = []
	if n == 0:
		return out
	var c: = Vector3(at.x, 0.0, at.z)
	var from: = Vector3.ZERO
	for h in hinds:
		from += (h as Vehicle).global_position
	from /= float(n)
	var ahead: = Vector3(c.x - from.x, 0.0, c.z - from.z)
	if ahead.length_squared() < 1.0:
		ahead = Vector3.FORWARD
	ahead = ahead.normalized()
	var across: = Vector3( - ahead.z, 0.0, ahead.x)
	var spots: Array = []
	for i in n:
		spots.append(_drop_spot(c, ahead, across, i, n))
	var hs: = hinds.duplicate()
	hs.sort_custom( func(x, y): return (x as Vehicle).global_position.dot(across)\
	< (y as Vehicle).global_position.dot(across))
	spots.sort_custom( func(x, y): return (x as Vector3).dot(across)\
	< (y as Vector3).dot(across))
	for i in n:
		out.append([hs[i], spots[i]])
	return out






static func _drop_spot(c: Vector3, ahead: Vector3, across: Vector3, i: int, 
		n: int) -> Vector3:
	var rank: = i / DROP_ROW
	var in_rank: = mini(n - rank * DROP_ROW, DROP_ROW)
	var k: = i % DROP_ROW
	var lateral: = (float(k) - float(in_rank - 1) * 0.5) * DROP_SPACING
	if rank % 2 == 1:
		lateral += DROP_SPACING * 0.5
	return c + across * lateral + ahead * (float(rank) * DROP_SPACING)






func _threat_toward(from: Vector3, team: int) -> Vector3:
	var toward: = Vector3.INF
	var best: = 1e+18
	for s in game.soldiers:
		if s.team == team or s.dead or s.downed or s.stowed():
			continue
		var d: float = from.distance_squared_to(s.global_position)
		if d < best:
			best = d
			toward = s.global_position
	return toward








func _drop_mark(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var half: float = maxf(cam.size, 1.0) * 0.022
	var w: = half * 0.1
	var shadow: Vector3 = ( - r + - u) * (w * 0.9)
	for pass_i in 2:
		var c: Color = Color(0.0, 0.0, 0.0, col.a * 0.55) if pass_i == 0 else col
		var o: Vector3 = shadow if pass_i == 0 else Vector3.ZERO
		var tip: Vector3 = at - u * (half * 0.45) + o

		_bar(im, at + u * (half * 1.05) + o, tip + u * (half * 0.08), r, w, c)


		for side in [-1.0, 1.0]:
			var dx: float = half * 0.42 * side
			var dy: = half * 0.42
			_bar(im, tip, tip + r * dx + u * dy, _across(r, u, dx, dy), w, c)

		var g: Vector3 = at - u * (half * 0.8) + o
		_bar(im, g - r * (half * 0.72), g + r * (half * 0.72), u, w, c)






func _grad_under_mouse() -> Vehicle:
	var v: = _vehicle_under_mouse()
	if v == null or v.dead or v.launcher == null:
		return null
	return v









func _mortar_under_mouse() -> MortarTeam:


	var m = _man_under_mouse()
	if m == null:
		return null
	var body: Soldier = m.body as Soldier
	if body == null:
		return null
	return MortarTeam.of_man(body)








func _mortar_click(t: MortarTeam) -> bool:
	if t == null or not t.ready_to_fire():
		return false
	if _holding_ammo_truck():
		return false
	selected_men.clear()
	squad_held = false
	selected_vehicles.clear()
	_picking = null
	_aiming = t
	_fire_all = false
	_aim_radius = clampf(_aim_radius, t.min_sheaf(), t.max_sheaf())
	return true







const NEST_PICK_PIXELS: = 44.0














const HOLD_KEY_REACH: = 34.0

func _nearest_holdable():
	_prune_selection()
	if selected_men.is_empty() or game == null or game.arena == null:
		return null
	var mid: = Vector3.ZERO
	var n: = 0
	for m in selected_men:
		if m == null or m.body == null or not is_instance_valid(m.body):
			continue
		mid += m.body.global_position
		n += 1
	if n == 0:
		return null
	mid /= float(n)
	var best = null
	var best_d: = HOLD_KEY_REACH * HOLD_KEY_REACH
	for b in game.arena.buildings:
		if b == null or b.fallen:
			continue
		if b.windows.is_empty() and b.doors.is_empty():
			continue
		var d: float = Vector2(b.centre.x - mid.x, b.centre.z - mid.z)\
		.length_squared()
		if d < best_d:
			best_d = d
			best = b
	return best
















func _dismount_key() -> bool:
	if game == null:
		return false
	if Net.puppet():
		return _net_send("_dismount_key")
	_prune_selection()
	var off: = _guns_off()
	var hulls: Array[Vehicle] = []
	for v: Vehicle in selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.bay != null\
		and v.bay.aboard() > 0:
			hulls.append(v)
	if hulls.is_empty() and not selected_men.is_empty():



		for v: Vehicle in my_vehicles():
			if v.dead or v.bay == null or v.bay.aboard() <= 0:
				continue
			for m in selected_men:
				if m != null and m.body != null and is_instance_valid(m.body)\
				and m.body.carrier == v:
					hulls.append(v)
					break
	if hulls.is_empty() and selected_men.is_empty()\
	and selected_vehicles.is_empty():
		for v: Vehicle in my_vehicles():
			if not v.dead and v.bay != null and v.bay.aboard() > 0:
				hulls.append(v)
	if hulls.is_empty():
		return off
	for v in hulls:
		_unload(v)
	return true





func _guns_off() -> bool:
	if game == null:
		return false
	if Net.puppet():
		return held_gunners() > 0 and _net_send("_guns_off")
	_prune_selection()
	var any: = false
	for n in game.get("nests"):
		if not is_instance_valid(n) or not n.manned():
			continue
		for m in selected_men:
			if m != null and m.body == n.gunner:
				n.stand_down()
				any = true
				break
	return any



func _drawn_on(n: MgNest) -> bool:
	for s2 in game.soldiers:
		if is_instance_valid(s2) and s2.on_gun == n and (s2.gun_act == 1 or s2.gun_act == 2):
			return true
	return false




func held_gunners() -> int:
	var k: = 0
	for m in selected_men:
		if m != null and m.body != null and is_instance_valid(m.body)\
		and m.body.on_gun != null and m.body.gun_act != 3:
			k += 1
	return k























const NEST_PICK_M: = 3.4
static var old_nest_pick: bool = UserArgs.args.has("--oldnestpick")


func _nest_under_mouse() -> MgNest:
	if game == null:
		return null
	var list = game.get("nests")
	if list == null:
		return null
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null

	var mp: = pointer()
	var best: MgNest = null
	var best_d: = NEST_PICK_PIXELS
	for n: MgNest in list:


		if not is_instance_valid(n) or (n.team != team and n.team >= 0):
			continue

		var p: Vector3 = n.global_position + Vector3.UP * n.bore_h()
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = n



	if best == null and not old_nest_pick:
		var g: = _ground_under_mouse()
		if g != Vector3.INF:
			var best_m: = NEST_PICK_M * NEST_PICK_M
			for n: MgNest in list:
				if not is_instance_valid(n) or (n.team != team and n.team >= 0):
					continue

				if n.manned() or (Net.puppet() and _drawn_on(n)):
					continue
				var dm: = Vector2(n.global_position.x - g.x, n.global_position.z - g.z).length_squared()
				if dm < best_m:
					best_m = dm
					best = n
	return best





















func _nest_click(n: MgNest) -> bool:
	if n == null or game == null:
		return false


	if n.manned() or (Net.puppet() and _drawn_on(n)):
		if Net.puppet():
			return _net_send("_nest_click", [n])

		n.stand_down()
		return true
	_prune_selection()
	var men: Array = selected_men
	if men.is_empty():
		return false
	var best = null
	var best_d: = MgNest.MOUNT_CALL * MgNest.MOUNT_CALL
	for m in men:
		if m == null or m.body == null or not is_instance_valid(m.body):
			continue
		if m.body.dead or m.body.downed:
			continue
		var d: float = m.body.global_position.distance_squared_to(
			n.global_position)
		if d < best_d:
			best_d = d
			best = m
	if best == null:
		return false
	if Net.puppet():
		return _net_send("_nest_click", [n])


	return n.order_to_man(best.body, best, true)







func _renet_click(at: Vector3) -> bool:
	if game == null or at == Vector3.INF or not game.has_method("pit_at"):
		return false
	var pit: TankPit = game.pit_at(at, team)
	if pit == null or not pit.needs_net():
		return false
	if Net.puppet():
		return _net_send("_renet_click", [at])
	var cost: = int(RtsSettings.cost(Tool.NETTING))
	if not charge(cost):
		return false
	if not pit.renet():
		refund(cost)
		return false
	return true







static var _old_truck_click: bool = UserArgs.args.has("--oldtruckclick")
func _holding_ammo_truck() -> bool:
	if _old_truck_click:
		return false
	for v in selected_vehicles:
		if is_instance_valid(v) and v.ammo != null:
			return true
	return false





func _truck_follow_click() -> bool:
	if not TruckFollow.on or not selected_men.is_empty() or not _holding_ammo_truck():
		return false
	return _truck_follow(_man_under_mouse())





func _truck_follow(m) -> bool:
	if m == null or not is_instance_valid(m) or m.body == null or m.squad == null or not TruckFollow.on:
		return false
	_prune_selection()
	if Net.puppet():
		return _net_send("_truck_follow", [m])
	var put: Array = []
	for v in selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.ammo != null and int(v.team) == int(m.body.team)\
		and TruckFollow.put(v, m.squad):
			put.append(v)
	if put.is_empty():
		return false

	stamp_his(put)
	_say(RadioChatter.Act.MOVE)
	if PlayLog.on:
		PlayLog.note("ORDER", "ammunition: %d truck(s) put on a squad of %d" % [put.size(), m.squad.alive().size()])
	return true





const RESERVE_LORRY_NEAR: = 40.0
func _reserve_lorry(v) -> bool:
	if v.has_meta(&"reserve_lorry"):
		return true
	if not Net.puppet() or v.kind != Vehicle.Kind.TRUCK or game == null:
		return false
	var cg = game.get("campaign")
	if cg == null or not is_instance_valid(cg) or int(cg.live) < 0 or cg.front == null:
		return false
	var fat: Vector2 = cg.front.front_of(int(cg.live), v.global_position)
	for L in (cg.snap.get("reserve", {}) as Dictionary).get("lifts", []):
		if int(L.side) == int(v.team) and String(L.st) == "ride" and L.get("at") is Vector2\
		and (L.at as Vector2).distance_to(fat) <= RESERVE_LORRY_NEAR:
			return true
	return false





func _reserve_click() -> bool:
	var cg = game.get("campaign") if game != null else null
	if cg == null or not is_instance_valid(cg) or not bool(cg.get("reserve_armed")):
		return false
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return false
	cg.deploy_reserve(at)
	_say(RadioChatter.Act.MOVE)
	if PlayLog.on:
		PlayLog.note("ORDER", "the reserve sent for, to %.0f,%.0f" % [at.x, at.z])
	return true








func _grad_click(v: Vehicle) -> bool:
	if v == null or v.launcher == null:
		return false

	if _holding_ammo_truck():
		return false

	if v.launcher is TosLauncher:
		return _open_tos_plan(v)



	if v.launcher is HeavyArtilleryLauncher\
	and not v.launcher.deployed_or_deploying():
		if Net.puppet():
			_net_send("_grad_click", [v])
		elif not v.launcher.deploy():
			return false
		_claim(v)
		selected_men.clear()
		squad_held = false
		selected_vehicles = [v]
		_picking = null
		_aiming = null
		if game.has_method("on_sound"):
			game.on_sound(null, v.global_position, Game.Sfx.RADIO)
		return true
	if not _takes_circle(v.launcher):
		return false
	_claim(v)
	selected_men.clear()
	squad_held = false
	selected_vehicles = [v]
	_picking = null
	_aiming = v.launcher
	_fire_all = false
	_aim_radius = clampf(_aim_radius, v.launcher.min_sheaf(), 
		v.launcher.max_sheaf())
	return true









func _begin_fire_mission() -> bool:
	_prune_selection()
	_fire_all = false
	for v: Vehicle in selected_vehicles:

		if v.launcher is TosLauncher:
			if _open_tos_plan(v):
				return true
			continue




		if v.launcher is HeavyArtilleryLauncher\
		and not v.launcher.deployed_or_deploying() and _puts_down_on_press(v.launcher):
			if Net.puppet():
				_net_send("@deploy", [v])
			else:
				v.launcher.deploy()
		if v.launcher != null and _takes_circle(v.launcher):
			_picking = null
			_aiming = v.launcher
			_aim_radius = clampf(_aim_radius, v.launcher.min_sheaf(), 
				v.launcher.max_sheaf())
			return true



	for m in selected_men:
		var t: = MortarTeam.of_man(m.body) if is_instance_valid(m) else null
		if t != null and is_instance_valid(t) and t.ready_to_fire():
			_picking = null
			_aiming = t
			_aim_radius = clampf(_aim_radius, t.min_sheaf(), t.max_sheaf())
			return true
	return false






static var ugv_card_on: bool = not UserArgs.args.has("--nougvcard")

var detonated: = 0


func ugv_card() -> Dictionary:
	if not ugv_card_on or spectating:
		return {}
	var n: = _ugvs_held().size()
	if n == 0:
		return {}
	return {"on": false, "word": "DETONATE", "note": "ARMED" if n == 1 else "%d DRONES" % n, "ok": true}



func _ugvs_held() -> Array:
	var out: Array = []
	for v in selected_vehicles:
		if is_instance_valid(v) and not v.dead and int(v.team) == team and v.kind == Vehicle.Kind.UGV and _mine(v):
			out.append(v)
	return out



func ugv_card_press() -> bool:
	if not ugv_card_on:
		return false
	_prune_selection()
	var n: = 0
	for v in _ugvs_held():
		if detonate_ugv(v):
			n += 1
	return n > 0



func detonate_ugv(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or v.kind != Vehicle.Kind.UGV or int(v.team) != team\
	or not _mine(v):
		return false
	selected_vehicles.erase(v)
	if Net.puppet():
		_net_send("detonate_ugv", [v])
		return true
	if not Vehicle.UGV_HULL.detonate(v):
		return false
	detonated += 1
	return true




func stake_ied(at: Vector3, to: Vector3, look: int, yaw: float) -> bool:
	return IED_PLACE.stake_for(self, at, to, look, yaw)



func detonate_ied(id: int) -> bool:
	return IED_PLACE.detonate_for(self, id)






func fire_card() -> Dictionary:
	if not fire_card_on or spectating:
		return {}

	var tos: = _tos_held()
	if tos != null:
		return _tos_plan().chip(tos.launcher as TosLauncher)
	var guns: = 0
	var rounds: = 0
	var ready: = 0
	var packed: = 0
	var busy: = 0
	var noun: = ""
	var seen: = {}
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead or v.launcher == null or int(v.team) != team:
			continue
		guns += 1
		rounds += int(v.launcher.rounds)
		noun = String(v.launcher.label()) if noun == "" else noun
		if _takes_circle(v.launcher):
			ready += 1
		elif v.launcher is HeavyArtilleryLauncher and not v.launcher.deployed_or_deploying()\
		and _puts_down_on_press(v.launcher):
			packed += 1
		else:
			busy += 1
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null:
			continue
		var t = m.body.mortar_team
		if t == null or not is_instance_valid(t) or seen.has(t) or int(t.team) != team:
			continue
		seen[t] = true
		guns += 1
		rounds += int(t.rounds)
		noun = "MORTAR" if noun == "" else noun
		if t.ready_to_fire():
			ready += 1
		else:
			busy += 1
	if guns == 0:
		return {}

	var on: bool = _aiming != null and is_instance_valid(_aiming) and not _aim_smoke and not _aim_air
	var note: = ""
	if on:
		note = "DRAG TO SIZE · %d M" % int(round(_aim_radius))
	elif ready > 0 and rounds <= 0:

		note = "RE-ARMING"
	elif ready > 0:
		note = "%d ROUNDS" % rounds if guns == 1 else "%d GUNS · %d ROUNDS" % [guns, rounds]
	elif packed > 0:
		note = "DEPLOY FIRST"
	elif rounds <= 0:
		note = "NO ROUNDS"
	else:
		note = "NOT READY"

	var cease: = batteries_cease_on and not on and not _ceasable_held().is_empty()
	if cease and ready == 0 and packed == 0:
		note = "FIRING"


		var stuck: = ""
		var going: = 0
		for v in selected_vehicles:
			if not is_instance_valid(v) or v.dead or v.launcher == null or int(v.team) != team:
				continue
			if v.launcher.state == GradLauncher.State.LAYING or v.launcher.state == GradLauncher.State.FIRING:
				var w: String = v.launcher.stuck_note() if v.launcher.has_method(&"stuck_note") else ""
				if w == "":
					going += 1
				elif stuck == "":
					stuck = w
		if stuck != "" and going == 0:
			note = stuck
	return {"on": on, "word": "FIRE MISSION", "note": note, "ok": ready > 0 or packed > 0, 
		"noun": noun, "cease": cease}











static var batteries_cease_on: bool = not UserArgs.args.has("--nobatterycease")

var ceases: = 0




func _ceasable_held() -> Array:
	var out: Array = []
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead or int(v.team) != team or v.launcher == null:
			continue
		if v.launcher is TosLauncher or not v.launcher.has_method("ceasable"):
			continue
		if v.launcher.ceasable() or _war_aiming(v):
			out.append(v.launcher)
	var seen: = {}
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null:
			continue
		var t = m.body.mortar_team
		if t == null or not is_instance_valid(t) or seen.has(t) or int(t.team) != team:
			continue
		seen[t] = true
		if t.ceasable() or _war_aiming(t.no1):
			out.append(t)
	return out




func _war_aiming(holder) -> bool:
	if holder == null or not is_instance_valid(holder) or not holder.has_meta(&"campaign_unit"):
		return false
	var c = game.get("campaign") if game != null else null
	if c == null or not is_instance_valid(c) or c.get("war") == null:
		return false
	var u = c.war.unit(int(holder.get_meta(&"campaign_unit")))
	return u != null and u.has_method("aiming") and u.aiming()



func fire_card_cease() -> bool:
	if not batteries_cease_on:
		return false
	_prune_selection()
	_aiming = null
	_fire_press = Vector2.INF
	_fire_left = false
	_fire_all = false
	if Net.puppet():
		_net_send("fire_card_cease")
		return true
	var bats: = _ceasable_held()
	if bats.is_empty():
		return false
	_campaign_cease(bats)
	var n: = 0
	var at: = Vector3.INF
	for b in bats:
		if is_instance_valid(b) and b.cease():
			n += 1
			if at == Vector3.INF and b.has_method("gun_position"):
				at = b.gun_position()
	ceases += 1
	PlayLog.note("ORDER", "CEASE FIRE  %d of %d batteries" % [n, bats.size()])
	if game.has_method("on_sound") and at != Vector3.INF:
		game.on_sound(null, at, Game.Sfx.RADIO)
	return true





func _campaign_cease(bats: Array) -> bool:
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c) or c.get("war") == null or int(c.live) < 0:
		return false
	var ids: Array = []
	for b in bats:
		var holder: Node = null
		if b is GradLauncher:
			holder = (b as GradLauncher).veh
		elif b is MortarTeam:
			holder = (b as MortarTeam).no1
		if holder == null or not is_instance_valid(holder) or not holder.has_meta(&"campaign_unit"):
			continue
		var id: = int(holder.get_meta(&"campaign_unit"))
		if not ids.has(id):
			ids.append(id)
	if ids.is_empty():
		return false
	return String(c.submit("cease", {"units": ids})) == ""




func fire_card_press() -> bool:
	if not fire_card_on:
		return false
	_prune_selection()

	var tos: = _tos_held()
	if tos != null:
		var tp: = _tos_plan()
		if tp.is_open() and tp.launcher == tos.launcher:
			if tp.points.is_empty():
				tp.close()
			else:
				_commit_tos_plan(tos, tp.points.duplicate())
			return true
		return _open_tos_plan(tos)

	if _aiming != null and not _aim_smoke and not _aim_air:
		_aiming = null
		_fire_press = Vector2.INF
		_fire_left = false
		_fire_all = false
		return true






	var deployed: = false
	for v: Vehicle in selected_vehicles:
		if is_instance_valid(v) and v.launcher is HeavyArtilleryLauncher\
		and not v.launcher.deployed_or_deploying() and _puts_down_on_press(v.launcher):
			if Net.puppet():
				_net_send("@deploy", [v])
				deployed = true
			elif v.launcher.deploy():
				deployed = true
	var first = null
	for v: Vehicle in selected_vehicles:
		if is_instance_valid(v) and v.launcher != null and _takes_circle(v.launcher):
			first = v.launcher
			break
	if first == null:
		for m in selected_men:
			var t: = MortarTeam.of_man(m.body) if is_instance_valid(m) else null
			if t != null and is_instance_valid(t) and t.ready_to_fire():
				first = t
				break
	if first == null:
		return deployed
	_picking = null
	_aiming = first
	_fire_all = true
	_fire_left = false
	_aim_radius = clampf(_aim_radius, first.min_sheaf(), first.max_sheaf())
	if game.has_method("on_sound"):
		game.on_sound(null, first.gun_position(), Game.Sfx.RADIO)
	return true






func smoke_card() -> Dictionary:
	if not MortarSmoke.on or not fire_card_on or spectating:
		return {}
	var t: = _smoke_pair_held(false)
	if t == null:
		return {}
	var on: bool = _aim_smoke and _aiming != null and is_instance_valid(_aiming)
	var note: = ""
	if on:
		note = "DRAG TO SIZE · %d M" % int(round(_aim_radius * 2.0))
	elif t.laying_smoke():
		note = "LAYING"
	elif t.ready_to_fire():
		note = "%d ROUNDS" % t.rounds
	elif t.rounds <= 0:
		note = "NO ROUNDS"
	else:
		note = "NOT READY"
	return {"on": on, "word": "SMOKE SCREEN", "note": note, "ok": t.ready_to_fire(), "glyph": "smoke"}




func smoke_card_press() -> bool:
	if not MortarSmoke.on or not fire_card_on:
		return false
	_prune_selection()
	if _aiming != null and _aim_smoke:
		_aiming = null
		_fire_press = Vector2.INF
		_fire_left = false
		_fire_all = false
		return true
	var t: = _smoke_pair_held(true)
	if t == null:
		return false
	_picking = null
	_aiming = t
	_aim_smoke = true
	_fire_all = false
	_fire_left = false
	_aim_radius = clampf(_aim_radius, t.min_sheaf(), t.max_sheaf())
	if game.has_method("on_sound"):
		game.on_sound(null, t.gun_position(), Game.Sfx.RADIO)
	return true








func air_card() -> Dictionary:
	if not HowitzerFuze.on() or not fire_card_on or spectating:
		return {}
	var guns: = 0
	var ready: = 0
	var rounds: = 0
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead or int(v.team) != team or not (v.launcher is HowitzerLauncher):
			continue
		guns += 1
		rounds += int(v.launcher.rounds)
		if _takes_circle(v.launcher):
			ready += 1
	if guns == 0:
		return {}
	var on: bool = _aim_air and _aiming != null and is_instance_valid(_aiming)
	var note: = ""
	if on:
		note = "DRAG TO SIZE · %d M" % int(round(_aim_radius))
	elif ready > 0 and rounds <= 0:
		note = "RE-ARMING"
	elif ready > 0:
		var hr: = ShellAirburst.height_range()
		note = "%d-%d M UP · %d ROUNDS" % [int(round(hr.x)), int(round(hr.y)), rounds]
	elif rounds <= 0:
		note = "NO ROUNDS"
	else:
		note = "NOT READY"
	return {"on": on, "word": "AIRBURST", "note": note, "ok": ready > 0, "glyph": "air"}




func air_card_press() -> bool:
	if not HowitzerFuze.on() or not fire_card_on:
		return false
	_prune_selection()
	if _aiming != null and _aim_air:
		_aiming = null
		_fire_press = Vector2.INF
		_fire_left = false
		_fire_all = false
		return true
	var first = null
	for v: Vehicle in selected_vehicles:
		if is_instance_valid(v) and int(v.team) == team and v.launcher is HowitzerLauncher\
		and _takes_circle(v.launcher):
			first = v.launcher
			break
	if first == null:
		return false
	_picking = null
	_aiming = first
	_aim_air = true
	_fire_all = true
	_fire_left = false
	_aim_radius = clampf(_aim_radius, first.min_sheaf(), first.max_sheaf())
	ShellAirburst.warm(game)
	if game.has_method("on_sound"):
		game.on_sound(null, first.gun_position(), Game.Sfx.RADIO)
	return true









static var smoke_aim_keep_on: bool = not UserArgs.args.has("--oldsmokeaim")



func _aim_again(bat) -> void :
	var smoke: bool = smoke_aim_keep_on and _aim_smoke and bat == _aiming

	var air: bool = _aim_air and bat == _aiming
	_aiming = bat
	_aim_smoke = smoke
	_aim_air = air



func _smoke_pair_held(ready: bool) -> MortarTeam:
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		var t: = MortarTeam.of_man(m.body)
		if t == null or int(t.team) != team or not _mine(m):
			continue
		if not ready or t.ready_to_fire():
			return t
	return null





func _commit_smoke(g, at: Vector3) -> void :
	if not (g is MortarTeam) or not is_instance_valid(g) or not (g as MortarTeam).smoke_mission(at, _aim_radius):
		return
	var mt: = g as MortarTeam
	smoke_screens += 1
	PlayLog.note("ORDER", "SMOKE SCREEN  %d rounds, %d m wide" % [mt.owed, int(round(_aim_radius * 2.0))])



	if not UserArgs.args.has("--onetube"):
		var k: = 1
		for m in selected_men:
			if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
				continue
			var t2: = MortarTeam.of_man(m.body)
			if t2 == null or t2 == mt or int(t2.team) != team or not _mine(m) or not t2.ready_to_fire() or t2.laying_smoke():
				continue
			var off: Vector3 = mt.smoke_axis * (MortarSmoke.SPACING * 0.5 * float(k))
			if t2.smoke_mission(at + off, _aim_radius, mt.smoke_axis):
				k = - k if k > 0 else - k + 1
				PlayLog.note("ORDER", "SMOKE SCREEN  its second tube too, %d rounds" % t2.owed)
	var gp: Vector3 = mt.gun_position()
	if game.has_method("on_sound") and gp != Vector3.INF:
		game.on_sound(null, gp, Game.Sfx.RADIO)
	_fire_pulses.append([Vector3(at.x, 0.0, at.z), _aim_radius, float(Time.get_ticks_msec()) * 0.001, true])
	if standing_fire_on:
		_let_go_batteries()


func _commit_fire_mission(at: Vector3) -> void :
	if Net.puppet():


		var ok: bool = _aiming != null and is_instance_valid(_aiming) and _aim_refusal(_aiming, at) == ""
		if ok:

			_fire_pulses.append([Vector3(at.x, 0.0, at.z), _aim_radius, 
				float(Time.get_ticks_msec()) * 0.001, _aim_smoke])
		_net_send("_commit_fire_mission", [at])
		_aiming = null

		if ok and standing_fire_on:
			_let_go_batteries()
		return
	var g = _aiming

	var smoking: = _aim_smoke

	var airing: = _aim_air
	_aiming = null
	var all: = _fire_all
	_fire_all = false
	if g == null or not is_instance_valid(g):
		return

	if smoking:
		_commit_smoke(g, at)
		return



	_circle_air = airing and HowitzerFuze.on()
	if standing_fire_on and HowitzerFuze.on():
		for b in ([g] + (_card_batteries() if all and fire_card_on else [])):
			if b is HowitzerLauncher and is_instance_valid(b):
				HowitzerFuze.ask(b, _circle_air)


	if not (standing_fire_on and _campaign_fire(g, at, all)):



		var others: = 0
		if all and fire_card_on:
			for b in _card_batteries():
				if b == g or not is_instance_valid(b) or _aim_refusal(b, at) != "":
					continue
				if _circle_air and not (b is HowitzerLauncher):
					continue
				if _give_circle(b, at, clampf(_aim_radius, b.min_sheaf(), b.max_sheaf())):
					others += 1




		if not _give_circle(g, at, _aim_radius) and others == 0:
			_circle_air = false
			return
	if _circle_air:
		air_circles += 1
		PlayLog.note("ORDER", "AIRBURST  %d m, fuzed %d m over the ground" % [int(round(_aim_radius)), 
			int(round(ShellAirburst.HEIGHT))])
	_circle_air = false
	var gp: Vector3 = g.gun_position()
	if game.has_method("on_sound") and gp != Vector3.INF:
		game.on_sound(null, gp, Game.Sfx.RADIO)

	_fire_pulses.append([Vector3(at.x, 0.0, at.z), _aim_radius, 
		float(Time.get_ticks_msec()) * 0.001])

	if standing_fire_on:
		_let_go_batteries()








func _campaign_fire(g, at: Vector3, all: bool) -> bool:
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c) or c.get("war") == null or int(c.live) < 0:
		return false
	var ids: Array = []
	var bats: Array = [g]
	if all and fire_card_on:

		for b in _card_batteries():
			if b != g and is_instance_valid(b):
				bats.append(b)
	for b in bats:
		var holder: Node = null
		if b is GradLauncher:
			holder = (b as GradLauncher).veh
		elif b is MortarTeam:
			holder = (b as MortarTeam).no1
		if holder == null or not is_instance_valid(holder) or not holder.has_meta(&"campaign_unit"):
			continue
		var id: = int(holder.get_meta(&"campaign_unit"))
		if not ids.has(id):
			ids.append(id)
	if ids.is_empty():
		return false
	var front: Vector2 = c.front.front_of(c.live, at)
	var why: String = c.submit("fire", {"units": ids, "at": front, "player": true, "seen": true, 
		"sheaf": _aim_radius})
	return why == ""




func _let_go_batteries() -> void :
	selected_men.clear()
	selected_vehicles.clear()
	squad_held = false
	_held_with.clear()




func _standing_live() -> bool:
	if not standing_fire_on or game == null:
		return false
	var now: = float(Time.get_ticks_msec()) * 0.001
	if now - _standing_scan >= STANDING_SCAN:
		_standing_scan = now
		_standing.clear()
		for v: Vehicle in selected_vehicles:
			if is_instance_valid(v) and not v.dead and v.launcher != null and v.launcher.standing():
				_standing.append(v.launcher)
		for m in selected_men:
			if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
				continue
			var t = m.body.mortar_team
			if t != null and is_instance_valid(t) and t is MortarTeam and t.no1 == m.body\
			and t.standing() and not _standing.has(t):
				_standing.append(t)
	return not _standing.is_empty()



func _holds_battery(l) -> bool:
	if l is GradLauncher:
		return selected_vehicles.has((l as GradLauncher).veh)
	if l is MortarTeam:
		return _holds_body((l as MortarTeam).no1)
	return false



func _tos_plan() -> TosFirePlan:
	if tos_plan == null:
		tos_plan = TosFirePlan.new()
		tos_plan.name = "TosFirePlan"
		add_child(tos_plan)
		tos_plan.setup(self)
	return tos_plan



func _tos_held() -> Vehicle:
	for v in selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.launcher is TosLauncher\
		and int(v.team) == team:
			return v
	return null




func _open_tos_plan(v: Vehicle) -> bool:
	if v == null or not (v.launcher is TosLauncher) or not v.launcher.can_aim():
		return false
	_claim(v)
	selected_men.clear()
	squad_held = false
	selected_vehicles = [v]
	_picking = null
	_aiming = null
	_fire_press = Vector2.INF
	_tos_plan().open(v.launcher as TosLauncher)
	if game.has_method("on_sound"):
		game.on_sound(null, v.global_position, Game.Sfx.RADIO)
	return true





func _commit_tos_plan(v: Vehicle, pts: Array) -> void :

	if v == null or not is_instance_valid(v) or not (v.launcher is TosLauncher) or pts.is_empty()\
	or not _mine(v):
		return
	var l: = v.launcher as TosLauncher
	if Net.puppet():
		_net_send("_commit_tos_plan", [v, pts])
	elif not l.fire_plan(pts):
		return

	if tos_plan != null and net_mouse == null:
		tos_plan.fired(l, pts)
		tos_plan.close()
	if game.has_method("on_sound"):
		game.on_sound(null, v.global_position, Game.Sfx.RADIO)
	selected_vehicles.erase(v)









func _takes_circle(l) -> bool:
	if l is HowitzerLauncher:
		return (l as HowitzerLauncher).can_order()
	return l.can_aim()



func _aim_refusal(l, at: Vector3) -> String:
	if l is HowitzerLauncher:
		return (l as HowitzerLauncher).order_refusal(at)
	return l.refusal(at)



func _aim_note(l, at: Vector3) -> String:
	if l is HowitzerLauncher:
		return (l as HowitzerLauncher).order_note(at)
	return ""



func _give_circle(l, at: Vector3, r: float) -> bool:
	if l is HowitzerLauncher:

		return HowitzerFuze.order(l, at, r, _circle_air, standing_fire_on)
	return l.fire_mission(at, r, 0, standing_fire_on)





func _gun_target_under_mouse(bat) -> Node3D:
	if not GunZeroing.enabled or not (bat is HeavyArtilleryLauncher):
		return null
	var u: Node3D = _enemy_vehicle_under_mouse()
	if u == null:
		u = _enemy_under_mouse()
	return u if GunZeroing.can_target(u, team) else null



func _give_unit(l, u: Node3D) -> bool:
	if l is HowitzerLauncher:
		return (l as HowitzerLauncher).order_unit(u)
	if l is HeavyArtilleryLauncher:
		return (l as HeavyArtilleryLauncher).fire_unit(u)
	return false








func _commit_fire_unit(at: Vector3) -> void :
	if Net.puppet():
		var ok: bool = _aiming != null and is_instance_valid(_aiming) and _aim_refusal(_aiming, at) == ""
		if ok:
			_fire_pulses.append([Vector3(at.x, 0.0, at.z), GUN_MARK_MAN * 2.0, float(Time.get_ticks_msec()) * 0.001])
		_net_send("_commit_fire_unit", [at])
		_aiming = null
		if ok and standing_fire_on:
			_let_go_batteries()
		return
	var g = _aiming
	if g == null or not is_instance_valid(g):
		_aiming = null
		return
	var u: = GunZeroing.unit_near(game, at, team)
	if u == null:
		_commit_fire_mission(at)
		return
	_aiming = null
	var all: = _fire_all
	_fire_all = false
	var given: = 0
	var bats: Array = [g]
	if all and fire_card_on:
		for b in _card_batteries():
			if b != g and is_instance_valid(b):
				bats.append(b)
	for b in bats:
		if b is HeavyArtilleryLauncher:
			if _give_unit(b, u):
				given += 1
		elif _aim_refusal(b, at) == "" and _give_circle(b, at, clampf(_aim_radius, b.min_sheaf(), b.max_sheaf())):
			given += 1
	if given == 0:
		return
	var gp: Vector3 = g.gun_position()
	if game.has_method("on_sound") and gp != Vector3.INF:
		game.on_sound(null, gp, Game.Sfx.RADIO)
	_fire_pulses.append([Vector3(at.x, 0.0, at.z), GUN_MARK_MAN * 2.0, float(Time.get_ticks_msec()) * 0.001])
	if standing_fire_on:
		_let_go_batteries()




func _puts_down_on_press(l) -> bool:
	return not (l is HowitzerLauncher and HowitzerLauncher.orders_on)








func _card_batteries() -> Array:
	if not HowitzerLauncher.orders_on:
		return _batteries_held()
	var out: Array = []
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead or v.launcher == null or int(v.team) != team\
		or v.launcher is TosLauncher or not _takes_circle(v.launcher):
			continue
		out.append(v.launcher)
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null:
			continue
		var t = m.body.mortar_team
		if t != null and is_instance_valid(t) and t is MortarTeam and int(t.team) == team\
		and t.ready_to_fire() and not out.has(t):
			out.append(t)
	return out






func _batteries_held() -> Array:
	var out: Array = []
	if not selected_vehicles.is_empty() and selected_men.is_empty():
		for v: Vehicle in selected_vehicles:
			if not is_instance_valid(v) or v.dead or v.launcher == null\
			or not _takes_circle(v.launcher):
				return []
			out.append(v.launcher)
		return out
	if not selected_men.is_empty() and selected_vehicles.is_empty():
		for m in selected_men:
			var t: = MortarTeam.of_man(m.body) if is_instance_valid(m) else null
			if t == null or not is_instance_valid(t) or not t.ready_to_fire():
				return []
			if not out.has(t):
				out.append(t)
		return out
	return []






func _fire_press_on(to: Vector3, e: InputEventMouseButton) -> bool:

	if not fire_draw_on or not right_fire_on or build_mode or to == Vector3.INF:
		return false
	var bats: = _batteries_held()
	if bats.is_empty():
		return false
	var bat = bats[0]
	_fire_all = false
	_fire_left = false
	if e.double_click:
		_fire_press = Vector2.INF
		_picking = null
		_aiming = bat
		_aim_radius = clampf(_aim_radius, bat.min_sheaf(), bat.max_sheaf())
		_commit_fire_mission(to)
		return true
	_fire_press = get_viewport().get_mouse_position()
	_fire_from = to
	_fire_drag = false
	_fire_bat = bat
	return true





func _fire_motion() -> void :
	if _fire_press == Vector2.INF:
		return
	if not _fire_drag:
		if get_viewport().get_mouse_position().distance_to(_fire_press) < BOX_MIN:
			return
		_fire_drag = true
		if _fire_bat != null and is_instance_valid(_fire_bat):
			_picking = null
			_aim_again(_fire_bat)
	if _aiming == null or not is_instance_valid(_aiming):
		return
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return
	var r: = Vector2(at.x - _fire_from.x, at.z - _fire_from.z).length()
	_aim_radius = clampf(r, _aiming.min_sheaf(), _aiming.max_sheaf())






func _fire_release() -> bool:
	var was_drag: = _fire_drag
	var from: = _fire_from
	var bat = _fire_bat
	var in_aim: = _aiming != null
	_fire_press = Vector2.INF
	_fire_drag = false
	_fire_bat = null
	if was_drag and bat != null and is_instance_valid(bat):
		_picking = null
		_aim_again(bat)
		_commit_fire_mission(from)
		return true
	if in_aim:
		return false
	_order_vehicles_to(from)
	_order_men_to(from)
	_say(RadioChatter.Act.MOVE)
	return true























static var STRIKE_COL: = Color(1.0, 0.36, 0.16, 0.95)

const STRIKE_DRAG_MIN: = 5.0
static var old_strike_lane: = UserArgs.args.has("--oldstrikelane")
static var STRIKE_DIM: = Color(1.0, 0.36, 0.16, 0.42)

static var STRIKE_INK: = Color(0.04, 0.03, 0.02, 0.85)
var _strike: = false
var _strike_from: = Vector3.INF
var _strike_press: = Vector2.INF
var _strike_drag: = false
var _strike_was_up: = false
var _strike_to_fixed: = Vector3.INF



const STRIKE_EYES: = preload("res://scripts/logistics/strike_eyes.gd")
const STRIKE_RUN_IN: = preload("res://scripts/logistics/strike_run_in.gd")

static var STRIKE_BLIND: = Color(0.7, 0.7, 0.68, 0.5)
var _strike_blind_t: = -1000000000.0


const STRIKE_CLICKS: = preload("res://scripts/ui/strike_clicks.gd")
var _strike_clicks = STRIKE_CLICKS.new()


func _begin_airstrike() -> void :
	if strikes_ready() <= 0:
		return
	_strike = true
	_strike_from = Vector3.INF
	_strike_press = Vector2.INF
	_strike_drag = false
	_strike_clicks.reset()
	_picking = null
	_aiming = null
	build_mode = false
	_dragging = false
	_refresh_ghost()


func _end_airstrike() -> void :
	_strike = false
	_strike_from = Vector3.INF
	_strike_to_fixed = Vector3.INF
	_strike_press = Vector2.INF
	_strike_drag = false
	_strike_clicks.reset()




func strike_point_ok(at: Vector3) -> bool:
	return game == null or STRIKE_EYES.point_ok(game, team, at)





func toggle_airstrike() -> bool:
	if _strike:
		_end_airstrike()
		return false
	_begin_airstrike()
	return _strike



func airstrike_active() -> bool:
	return _strike





func _strike_lane() -> Array:

	if STRIKE_CLICKS.on:
		return _strike_clicks.lane(self)
	var up: Vector3 = game.view_up() if game != null and game.has_method("view_up") else Vector3.FORWARD
	if _strike_to_fixed != Vector3.INF and _strike_from != Vector3.INF:
		return _laid(_strike_from, _strike_to_fixed, up, true)
	var cur: = _ground_under_mouse()
	if _strike_from == Vector3.INF:
		return _laid(cur, cur, up, false) if cur != Vector3.INF else []
	if cur == Vector3.INF or not _strike_drag:
		return _laid(_strike_from, _strike_from, up, false)
	return _laid(_strike_from, cur, up, true)





func _laid(from: Vector3, to: Vector3, up: Vector3, dragged: bool) -> Array:
	if STRIKE_RUN_IN.on and game != null:
		return STRIKE_RUN_IN.relay(game, team, from, to if dragged else from)
	if dragged:
		return strike_lane(from, to, up, true)
	return lane_up_screen(from, from, up)




func _strike_blind(lane: Array) -> int:
	if lane.size() != 2 or game == null or not STRIKE_EYES.required(game):
		return 0
	var n: = 0
	for bl: bool in STRIKE_EYES.blind(game, team, STRIKE_EYES.asked_of(lane[0], lane[1])):
		if bl:
			n += 1
	return n








static func strike_lane(from: Vector3, to: Vector3, up: Vector3, dragged: bool) -> Array:
	var a: = Vector3(from.x, 0.0, from.z)
	var d: = Vector3(to.x, 0.0, to.z) - a
	if old_strike_lane:
		return lane_up_screen(from, to if dragged else from, up)
	if not dragged or d.length() < STRIKE_DRAG_MIN:
		return lane_up_screen(from, from, up)
	return [a, a + d]










static func lane_up_screen(from: Vector3, to: Vector3, up: Vector3) -> Array:
	var u: = Vector3(up.x, 0.0, up.z)
	u = u.normalized() if u.length_squared() > 0.01 else Vector3.FORWARD
	var a: = Vector3(from.x, 0.0, from.z)
	var d: = maxf((Vector3(to.x, 0.0, to.z) - a).dot(u), 1.0)
	return [a, a + u * d]





func _px_metres(at: Vector3, px: float) -> float:
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam == null or cam.is_position_behind(at):
		return 0.0
	var s: = cam.unproject_position(at) + Vector2(px, 0.0)
	var o: = cam.project_ray_origin(s)
	var d: = cam.project_ray_normal(s)
	if absf(d.y) < 0.0001:
		return 0.0
	var p: = o + d * ((at.y - o.y) / d.y)
	return Vector2(p.x - at.x, p.z - at.z).length()




func stage_strike_lane(from: Vector3, to: Vector3) -> void :
	_strike = true
	_strike_from = Vector3(from.x, 0.0, from.z)
	_strike_to_fixed = Vector3(to.x, 0.0, to.z)
	_strike_drag = true
	_strike_press = Vector2.ZERO


func _strike_input(e: InputEvent) -> bool:

	if STRIKE_CLICKS.on:
		return _strike_clicks.input(self, e)
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		_end_airstrike()
		return true
	if e is InputEventMouseMotion:
		if _strike_press != Vector2.INF and not _strike_drag\
		and get_viewport().get_mouse_position().distance_to(_strike_press) >= BOX_MIN:
			_strike_drag = true
		return _strike_press != Vector2.INF
	if not (e is InputEventMouseButton):
		return false
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			if e.pressed:
				var at: = _ground_under_mouse()
				if at == Vector3.INF:
					return true
				_strike_from = Vector3(at.x, 0.0, at.z)
				_strike_press = get_viewport().get_mouse_position()
				_strike_drag = false
				return true
			if _strike_from == Vector3.INF:
				return true
			var lane: = _strike_lane()


			if _strike_blind(lane) > 0:
				_strike_from = Vector3.INF
				_strike_press = Vector2.INF
				_strike_drag = false
				_strike_blind_t = float(Time.get_ticks_msec()) * 0.001
				return true
			var to: Vector3 = lane[1] if lane.size() == 2 else _strike_from
			_commit_airstrike(_strike_from, Vector3(to.x, 0.0, to.z))
			return true
		MOUSE_BUTTON_RIGHT:
			if e.pressed:
				_end_airstrike()
			return true
	return false





func _commit_airstrike(from: Vector3, to: Vector3) -> void :
	_end_airstrike()
	if Net.puppet():
		_net_send("_commit_airstrike", [from, to])
		return
	if game == null or not game.has_method("call_airstrike"):
		return
	if game.call_airstrike(team, from, to):
		_say(RadioChatter.Act.ATTACK)



		if team == game.player_team:
			_fire_pulses.append([Vector3(from.x, 0.0, from.z), Bomber.LANE_WIDTH * 0.5, 
				float(Time.get_ticks_msec()) * 0.001])



func _draw_strike_lane(im: ImmediateMesh) -> void :

	if STRIKE_CLICKS.on and _strike_from == Vector3.INF:
		_strike_clicks.draw_mark(self, im)
		return
	var lane: = _strike_lane()
	if lane.size() != 2:
		return
	var up: Vector3 = game.view_up() if game.has_method("view_up") else Vector3.FORWARD
	var aims: = Bomber.lane_points(lane[0], lane[1], up)
	if aims.size() < 2:
		return


	var blind: Array[bool] = []
	if STRIKE_EYES.required(game):
		blind = STRIKE_EYES.blind(game, team, aims.slice(0, 1) if STRIKE_EYES.first_only else aims)
	var dir: = (aims[1] - aims[0]).normalized()
	var side: = Vector3( - dir.z, 0.0, dir.x)
	var half_w: = Bomber.LANE_WIDTH * 0.5
	var pad: = Bomber.GAP_MIN * 0.5
	var a: = aims[0] - dir * pad
	var b: = aims[aims.size() - 1] + dir * pad
	var y: = 0.14
	var col: = STRIKE_COL
	_line_begin(im)












	var px: = _px_metres((a + b) * 0.5, 1.0)
	if px > 0.0:
		for off: float in [px * 1.2, px * 2.2]:
			for sgn in [-1.0, 1.0]:
				var w: float = half_w * 1.024 + off if sgn > 0.0 else half_w - off
				var a2: Vector3 = a - dir * (off * sgn)
				var b2: Vector3 = b + dir * (off * sgn)
				var cs: = [a2 - side * w, b2 - side * w, b2 + side * w, a2 + side * w]
				for i in 4:
					var q0: Vector3 = cs[i]
					var q1: Vector3 = cs[(i + 1) % 4]
					im.surface_set_color(STRIKE_INK)
					im.surface_add_vertex(Vector3(q0.x, y, q0.z))
					im.surface_set_color(STRIKE_INK)
					im.surface_add_vertex(Vector3(q1.x, y, q1.z))
			for p in aims:
				for d in [dir + side, dir - side]:
					var dd: Vector3 = (d as Vector3).normalized() * 2.6
					var n: = Vector3( - dd.z, 0.0, dd.x).normalized() * off
					for s2 in [-1.0, 1.0]:
						im.surface_set_color(STRIKE_INK)
						im.surface_add_vertex(Vector3(p.x - dd.x + n.x * s2, y, p.z - dd.z + n.z * s2))
						im.surface_set_color(STRIKE_INK)
						im.surface_add_vertex(Vector3(p.x + dd.x + n.x * s2, y, p.z + dd.z + n.z * s2))

	for k in 3:
		var w: = half_w * (1.0 + 0.012 * float(k))
		var c: = Color(col.r, col.g, col.b, col.a * (1.0 - 0.3 * float(k)))
		var corners: = [a - side * w, b - side * w, b + side * w, a + side * w]
		for i in 4:
			var p0: Vector3 = corners[i]
			var p1: Vector3 = corners[(i + 1) % 4]
			im.surface_set_color(c)
			im.surface_add_vertex(Vector3(p0.x, y, p0.z))
			im.surface_set_color(c)
			im.surface_add_vertex(Vector3(p1.x, y, p1.z))

	im.surface_set_color(STRIKE_DIM)
	im.surface_add_vertex(Vector3(a.x, y, a.z))
	im.surface_set_color(STRIKE_DIM)
	im.surface_add_vertex(Vector3(b.x, y, b.z))
	for ai in aims.size():
		var p: Vector3 = aims[ai]
		var k: = 2.6
		var cc: Color = STRIKE_BLIND if ai < blind.size() and blind[ai] else col
		for d in [dir + side, dir - side]:
			var dd: Vector3 = d.normalized() * k
			im.surface_set_color(cc)
			im.surface_add_vertex(Vector3(p.x - dd.x, y, p.z - dd.z))
			im.surface_set_color(cc)
			im.surface_add_vertex(Vector3(p.x + dd.x, y, p.z + dd.z))



	for i in 3:
		var tip: = a - dir * (6.0 + 9.0 * float(i))
		var back: = tip - dir * 5.0
		for sgn in [-1.0, 1.0]:
			im.surface_set_color(col)
			im.surface_add_vertex(Vector3(tip.x, y, tip.z))
			im.surface_set_color(col)
			im.surface_add_vertex(Vector3(back.x + side.x * 5.0 * sgn, y, back.z + side.z * 5.0 * sgn))


	var back_n: = 10
	if STRIKE_RUN_IN.on:
		var en: Vector3 = STRIKE_RUN_IN.entry(game, team)
		back_n = clampi(int((Vector2(a.x - en.x, a.z - en.z).length() - 34.0) / 14.0), 10, 120)
	elif STRIKE_CLICKS.on:


		var half: float = float(game.arena.half) if game.get("arena") != null else 300.0
		var en2: Vector3 = Bomber.start_of(lane[0], lane[1], half)
		back_n = clampi(int((Vector2(a.x - en2.x, a.z - en2.z).length() - 34.0) / 14.0), 10, 120)
	for i in range(10, back_n):
		var f0: = a - dir * (34.0 + 14.0 * float(i))
		var f1: = f0 - dir * 7.0
		im.surface_set_color(STRIKE_DIM)
		im.surface_add_vertex(Vector3(f0.x, y, f0.z))
		im.surface_set_color(STRIKE_DIM)
		im.surface_add_vertex(Vector3(f1.x, y, f1.z))
	for i in 10:
		var d0: = a - dir * (34.0 + 14.0 * float(i))
		var d1: = d0 - dir * 7.0
		im.surface_set_color(STRIKE_DIM)
		im.surface_add_vertex(Vector3(d0.x, y, d0.z))
		im.surface_set_color(STRIKE_DIM)
		im.surface_add_vertex(Vector3(d1.x, y, d1.z))
		var e0: = b + dir * (10.0 + 14.0 * float(i))
		var e1: = e0 + dir * 7.0
		im.surface_set_color(STRIKE_DIM)
		im.surface_add_vertex(Vector3(e0.x, y, e0.z))
		im.surface_set_color(STRIKE_DIM)
		im.surface_add_vertex(Vector3(e1.x, y, e1.z))


	var t: = float(Time.get_ticks_msec()) * 0.001
	var u: = fmod(t / 1.5, 1.0)
	var sp: = a + (b - a) * u
	var bright: = Color(1.0, 0.86, 0.66, col.a)
	for k in 3:
		var w2: = half_w * (0.96 + 0.02 * float(k))
		var c2: = Color(bright.r, bright.g, bright.b, bright.a * (1.0 - 0.28 * float(k)))
		im.surface_set_color(c2)
		im.surface_add_vertex(Vector3(sp.x - side.x * w2, y, sp.z - side.z * w2))
		im.surface_set_color(c2)
		im.surface_add_vertex(Vector3(sp.x + side.x * w2, y, sp.z + side.z * w2))



func _draw_strike_words() -> void :
	if not _strike or (spectating and not free_strikes) or game == null:
		return

	var lane: = _strike_clicks.words_at(self) if STRIKE_CLICKS.on else _strike_lane()
	var cam: Camera3D = game.view_camera()
	if lane.size() != 2 or cam == null:
		return
	var from: Vector3 = lane[0]
	var to: Vector3 = lane[1]
	var mid: = (from + to) * 0.5
	if cam.is_position_behind(mid):
		return
	var text: = ""
	var blind: = false
	if STRIKE_CLICKS.on:
		var said: Array = _strike_clicks.words(self)
		text = said[0]
		blind = said[1]
	else:
		if _strike_from == Vector3.INF:
			text = "AIR STRIKE"
		elif not _strike_drag:
			text = "AIR STRIKE  %d BOMBS" % Bomber.PAYLOAD
		else:
			text = "AIR STRIKE  %d BOMBS OVER %d M" % [Bomber.PAYLOAD, 
				int(round(Bomber.stick_length(from, to)))]

		blind = _strike_blind(lane) > 0\
		or float(Time.get_ticks_msec()) * 0.001 - _strike_blind_t < 1.6
		if blind:
			text = "AIR STRIKE  NOT IN SIGHT"
	var col: = Color(1.0, 0.72, 0.52, 0.98)
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var low: = - INF
	for p in [from, to]:
		low = maxf(low, cam.unproject_position(p).y)
	var m2: = cam.unproject_position(mid)
	var vs: = _ui_overlay.get_viewport_rect().size
	var y: = low + 30.0
	if y > vs.y - 12.0:
		y = m2.y - 30.0
	if WORLD_WORDS.on:
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(m2.x, y), text, 
			WORLD_WORDS.Tone.WARN if blind else WORLD_WORDS.Tone.SAY, true)
		return
	var p: = Vector2(clampf(m2.x - w * 0.5, 12.0, vs.x - w - 12.0), y)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), 
		Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)














var _nuke: = false
var _nuke_from: = Vector3.INF
var _nuke_press: = Vector2.INF
var _nuke_drag: = false
static var NUKE_COL: = Color(1.0, 0.86, 0.38, 0.95)

const NUKE_RUN_IN: = 150.0
const NUKE_RUN_OUT: = 70.0





func nukes_ready() -> int:
	if free_strikes:
		return 1 if NukeStrike.enabled else 0
	if game == null or game.supply == null:
		return 0

	if silo_flow():
		return 1 if _armed_silo() != null else 0
	return int(game.supply.nukes_ready(team))




func _armed_silo() -> RefCounted:
	var s = NUKE_SILO.armed_of(team)
	if s == null:
		return null
	var fac = s.get("fac")
	if fac != null and is_instance_valid(fac) and not _ally_owns(fac):
		return null
	return s




static func silo_flow() -> bool:
	return NUKE_SILO.enabled




var _my_nuke_target: = Vector3.INF




var _sf_aim: ParaAim = null


func _begin_sf() -> void :
	if game == null or not SpecialForces.on:
		return
	var why: = tool_locked(Tool.SQ_SF) if game.supply != null else ""
	if why != "":
		if PlayLog.on:
			PlayLog.note("REFUSED", "SPECIAL FORCES  %s" % why)
		return
	if _strike:
		_end_airstrike()
	if _nuke:
		_end_nuke()
	_picking = null
	_aiming = null
	build_mode = false
	_dragging = false
	if _sf_aim == null:
		_sf_aim = ParaAim.new(self)
	_sf_aim.open()



func sf_aiming() -> bool:
	return _sf_aim != null and _sf_aim.active


func _draw_sf_words() -> void :
	if _sf_aim != null and _sf_aim.active and _ui_overlay != null:
		_sf_aim.draw_words(_ui_overlay)





func _commit_sf(at: Vector3) -> void :
	if Net.puppet():
		_net_send("_commit_sf", [at])
		return
	if game == null:
		return
	var pd: = ParaDrop.ensure(game)
	if pd == null:
		return
	var why: = pd.call_down(team, force, Vector3(at.x, 0.0, at.z))
	if why == "":
		_say(RadioChatter.Act.ATTACK)
	elif PlayLog.on:
		PlayLog.note("SF", "%s's call refused: %s" % [PlayLog.side(team), why])


func toggle_nuke() -> bool:
	if _nuke:
		_end_nuke()
		return false
	if not NukeStrike.enabled or NukeStrike.any_live() or nukes_ready() <= 0:
		return false
	if _strike:
		_end_airstrike()
	_picking = null
	_aiming = null
	build_mode = false
	_dragging = false
	_nuke = true
	_nuke_from = Vector3.INF
	_nuke_press = Vector2.INF
	_nuke_drag = false
	return true


func _end_nuke() -> void :
	_nuke = false
	_nuke_from = Vector3.INF
	_nuke_press = Vector2.INF
	_nuke_drag = false



func nuke_active() -> bool:
	return _nuke





func _nuke_lane() -> Array:
	var up: Vector3 = game.view_up() if game != null and game.has_method("view_up") else Vector3.FORWARD
	var cur: = _ground_under_mouse()
	if _nuke_from == Vector3.INF:
		return lane_up_screen(cur, cur, up) if cur != Vector3.INF else []
	if cur == Vector3.INF or not _nuke_drag:
		return lane_up_screen(_nuke_from, _nuke_from, up)
	return strike_lane(_nuke_from, cur, up, true)


func _nuke_input(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		_end_nuke()
		return true
	if e is InputEventMouseMotion:
		if _nuke_press != Vector2.INF and not _nuke_drag\
		and get_viewport().get_mouse_position().distance_to(_nuke_press) >= BOX_MIN:
			_nuke_drag = true
		return _nuke_press != Vector2.INF
	if not (e is InputEventMouseButton):
		return false
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			if e.pressed:
				var at: = _ground_under_mouse()
				if at == Vector3.INF:
					return true
				_nuke_from = Vector3(at.x, 0.0, at.z)
				_nuke_press = get_viewport().get_mouse_position()
				_nuke_drag = false
				return true
			if _nuke_from == Vector3.INF:
				return true
			var lane: = _nuke_lane()
			var way: = Vector3.ZERO
			if lane.size() == 2:
				way = (lane[1] as Vector3) - (lane[0] as Vector3)
				way.y = 0.0
				way = way.normalized() if way.length() > 0.01 else Vector3.ZERO
			_commit_nuke(_nuke_from, way)
			return true
		MOUSE_BUTTON_RIGHT:
			if e.pressed:
				_end_nuke()
			return true
	return false








func _commit_nuke(at: Vector3, heading: = Vector3.ZERO) -> void :
	_end_nuke()
	if silo_flow() and not free_strikes:
		_my_nuke_target = Vector3(at.x, 0.0, at.z)
		if Net.puppet():
			_net_send("_commit_nuke", [at, heading])
			return
		var armed = _armed_silo()
		if armed != null:
			armed.set_target(at)
			_say(RadioChatter.Act.ATTACK)
		return
	if Net.puppet():
		_net_send("_commit_nuke", [at, heading])
		return
	if game == null or not game.has_method("call_nuke"):
		return
	if not free_strikes:
		var net = game.supply
		if net == null or not net.take_nuke(team):
			return
		if not game.call_nuke(team, at, heading):
			net.stock_nuke(team)
			return
	elif not game.call_nuke(team, at, heading):
		return
	_say(RadioChatter.Act.ATTACK)




func _draw_nuke_rings(im: ImmediateMesh) -> void :
	var c: = _nuke_from if _nuke_from != Vector3.INF else _ground_under_mouse()
	if c == Vector3.INF:
		return
	c.y = 0.14
	_line_begin(im)
	var px: = _px_metres(c, 1.0)
	for ring: Array in [[NukeStrike.KILL_R, 1.0], [NukeStrike.DOWN_R, 0.45]]:
		var r: float = ring[0]
		var k: float = ring[1]
		var n: = 120


		for pass_i in 2:
			var rr: = r + (px * 1.6 if pass_i == 0 else 0.0)
			var col: = STRIKE_INK if pass_i == 0 else Color(NUKE_COL.r, NUKE_COL.g, NUKE_COL.b, NUKE_COL.a * k)
			if pass_i == 0 and px <= 0.0:
				continue
			for i in n:
				var a0: = TAU * float(i) / float(n)
				var a1: = TAU * float(i + 1) / float(n)

				if k < 1.0 and i % 2 == 1:
					continue
				im.surface_set_color(col)
				im.surface_add_vertex(c + Vector3(cos(a0), 0.0, sin(a0)) * rr)
				im.surface_set_color(col)
				im.surface_add_vertex(c + Vector3(cos(a1), 0.0, sin(a1)) * rr)
	for d: Vector3 in [Vector3(1, 0, 1), Vector3(1, 0, -1)]:
		var dd: = d.normalized() * 6.0
		im.surface_set_color(NUKE_COL)
		im.surface_add_vertex(c - dd)
		im.surface_set_color(NUKE_COL)
		im.surface_add_vertex(c + dd)



	if silo_flow() and not free_strikes:
		return
	var lane: = _nuke_lane()
	if lane.size() != 2:
		return
	var dir: = (lane[1] as Vector3) - (lane[0] as Vector3)
	dir.y = 0.0
	if dir.length() < 0.01:
		return
	dir = dir.normalized()
	var side: = Vector3( - dir.z, 0.0, dir.x)
	var a: = c - dir * NUKE_RUN_IN
	var b: = c + dir * NUKE_RUN_OUT
	var steps: = int((NUKE_RUN_IN + NUKE_RUN_OUT) / 8.0)
	for i in steps:
		if i % 2 == 1:
			continue
		var p0: = a.lerp(b, float(i) / float(steps))
		var p1: = a.lerp(b, float(i + 1) / float(steps))
		im.surface_set_color(Color(NUKE_COL, 0.7))
		im.surface_add_vertex(p0)
		im.surface_set_color(Color(NUKE_COL, 0.7))
		im.surface_add_vertex(p1)
	for k in 4:
		var tip: = c - dir * (NUKE_RUN_IN * (0.85 - 0.22 * float(k)))
		for s_ in [-1.0, 1.0]:
			im.surface_set_color(NUKE_COL)
			im.surface_add_vertex(tip)
			im.surface_set_color(NUKE_COL)
			im.surface_add_vertex(tip - dir * 6.0 + side * (5.0 * s_))







func _draw_nuke_target(im: ImmediateMesh) -> void :
	if _nuke or not silo_flow() or free_strikes or game == null:
		return
	var armed = _armed_silo()
	if armed == null:
		_my_nuke_target = Vector3.INF
		return
	var c: Vector3 = armed.target
	if Net.puppet() or c == Vector3.INF:
		c = _my_nuke_target if _my_nuke_target != Vector3.INF else armed.default_target()
	if c == Vector3.INF:
		return
	c.y = 0.14
	_line_begin(im)
	var col: = Color(NUKE_COL.r, NUKE_COL.g, NUKE_COL.b, 0.42)
	var n: = 96
	for i in n:
		if i % 2 == 1:
			continue
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		im.surface_set_color(col)
		im.surface_add_vertex(c + Vector3(cos(a0), 0.0, sin(a0)) * NukeStrike.KILL_R)
		im.surface_set_color(col)
		im.surface_add_vertex(c + Vector3(cos(a1), 0.0, sin(a1)) * NukeStrike.KILL_R)
	for d: Vector3 in [Vector3(1, 0, 1), Vector3(1, 0, -1)]:
		var dd: = d.normalized() * 4.5
		im.surface_set_color(col)
		im.surface_add_vertex(c - dd)
		im.surface_set_color(col)
		im.surface_add_vertex(c + dd)


func _draw_nuke_words() -> void :
	if not _nuke or game == null:
		return
	var cam: Camera3D = game.view_camera()
	var c: = _nuke_from if _nuke_from != Vector3.INF else _ground_under_mouse()
	if cam == null or c == Vector3.INF or cam.is_position_behind(c):
		return
	var text: = "TACTICAL NUKE" if _nuke_from == Vector3.INF or _nuke_drag\
	or silo_flow()\
	else "TACTICAL NUKE  DRAG TO SET THE RUN"
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var vs: = _ui_overlay.get_viewport_rect().size
	var m2: = cam.unproject_position(c)
	if WORLD_WORDS.on:
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(m2.x, clampf(m2.y + 46.0, 30.0, vs.y - 12.0)), text, 
			WORLD_WORDS.Tone.SAY, true)
		return
	var p: = Vector2(clampf(m2.x - w * 0.5, 12.0, vs.x - w - 12.0), clampf(m2.y + 46.0, 30.0, vs.y - 12.0))
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), 
		Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, NUKE_COL)






func _my_operators() -> Array:
	var out: Array = []
	for m in my_men():
		if m.body.drone_op != null and is_instance_valid(m.body.drone_op):
			out.append(m.body.drone_op)
	return out


func _radio_from(m) -> void :
	if game.has_method("on_sound") and is_instance_valid(m):
		game.on_sound(m.body, m.body.global_position, Game.Sfx.RADIO)






func _additive(e: InputEvent) -> bool:
	return e.ctrl_pressed or e.meta_pressed

















func _order_at(at: Vector3) -> void :
	var sq: = selected_squad()
	if sq == null or at == Vector3.INF:
		return
	if not squad_held and game != null and game.supply != null:
		verb = Squad.Cmd.MOVE
		return
	if Net.puppet():
		_net_send("_order_at", [at])
		verb = Squad.Cmd.MOVE
		return
	sq.cmd = verb
	sq.cmd_at = Vector3(at.x, 0.0, at.z)
	sq.force_rescue = false




	for m in sq.members:
		m.clear_order()


	verb = Squad.Cmd.MOVE









func _man_under_mouse():
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null

	var mp: = pointer()
	var best = null
	var best_d: = PICK_PIXELS
	for m in my_men():

		if _aboard_aircraft(m) or not _on_this_storey(m) or (SquadDrill.till_told_on and m.body.bay_hidden):
			continue
		var p: Vector3 = m.body.global_position + Vector3.UP * 0.9
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = m
	return best








func my_casualties() -> Array:
	var out: Array = []
	for sq in my_squads():
		for m in sq.members:
			if m.body.dead or not m.body.downed:
				continue
			if m.body.carrier != null or m.body.being_dragged:
				continue


			if sq.fetching(m):
				continue
			out.append(m)
	return out





const CASUALTY_PICK_PIXELS: = 34.0


func _casualty_under_mouse():
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null
	var mp: = get_viewport().get_mouse_position()
	var best = null
	var best_d: = CASUALTY_PICK_PIXELS
	for m in my_casualties():
		var p: Vector3 = m.body.global_position + Vector3.UP * 0.35
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = m
	return best














func _rescue_click(cas) -> bool:
	if cas == null or selected_men.is_empty():
		return false
	_prune_selection()

	if DIRECT.on and not DIRECT.men_of(selected_men).is_empty():
		return bool(_give("direct_get_him", [cas]))
	var at: Vector3 = cas.body.global_position
	var who = null
	var best: = 1000000000.0
	for m in selected_men:
		if not is_instance_valid(m) or m == cas:
			continue
		var d: float = m.body.global_position.distance_squared_to(at)
		if d < best:
			best = d
			who = m
	if who == null:
		return false
	if Net.puppet():
		return _net_send("_rescue_click", [cas])
	if not who.squad.order_rescue(who, cas):
		return false
	_radio_from(who)
	return true






func my_prisoners() -> Array:
	var out: Array = []


	var talk = game.get("interrogation") if game != null else null
	if talk != null and not talk.any_prisoner():
		return out
	for sq in my_squads():
		for m in sq.members:
			if not is_instance_valid(m) or m.body == null:
				continue
			var b: Soldier = m.body
			if b.surrendered and not b.dead and not b.downed and not b.retired\
			and b.visible:
				out.append(m)
	return out




func _prisoner_under_mouse():
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null
	var mp: = get_viewport().get_mouse_position()
	var best = null
	var best_d: = PICK_PIXELS
	for m in my_prisoners():
		if not _on_this_storey(m):
			continue
		var p: Vector3 = m.body.global_position + Vector3.UP * 0.9
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = m
	return best











func _free_click(pr) -> bool:
	if pr == null or selected_men.is_empty():
		return false
	_prune_selection()
	var at: Vector3 = pr.body.global_position
	var who = null
	var best: = 1000000000.0
	for m in selected_men:
		if not is_instance_valid(m) or m == pr or m.body.carrier != null:
			continue
		var d: float = m.body.global_position.distance_squared_to(at)
		if d < best:
			best = d
			who = m
	if who == null:
		return false
	if Net.puppet():
		return _net_send("_free_click", [pr])
	if game.surrender == null:
		return false




	var c = game.surrender.record_of(pr.body)
	var penned: bool = c != null and PrisonerPens.penned(c) and c.pen != null
	if penned:
		_order_attack(c.pen.at)
	if not game.surrender.send_freer(pr.body, who):
		if penned:
			_radio_from(who)
		return penned
	_radio_from(who)
	return true



func _hover_free_target():
	if build_mode or _picking != null or _boxing or selected_men.is_empty():
		return null
	var pr = _prisoner_under_mouse()
	if pr == null:
		return null
	for m in selected_men:
		if is_instance_valid(m) and m != pr and not m.body.dead and not m.body.downed\
		and not m.body.surrendered and m.body.carrier == null:
			return pr
	return null






func _enemy_prisoner_under_mouse():
	if not Surrender.escort_stop_on or selected_men.is_empty() or game == null\
	or game.soldiers == null:
		return null
	var sur = game.get("surrender")
	if not Net.puppet() and (sur == null or (sur.captives as Array).is_empty()):
		return null
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null
	var mp: = get_viewport().get_mouse_position()
	var below: bool = game.get("view_below") == true
	var best = null
	var best_d: = PICK_PIXELS
	for s in game.soldiers:
		if s == null or not is_instance_valid(s) or s.team == team or not s.surrendered\
		or (s.below == true) != below or not Surrender.takeable(s):
			continue
		var p: Vector3 = s.global_position + Vector3.UP * 0.9
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = s
	return best






func _take_click(pr) -> bool:
	if pr == null or selected_men.is_empty():
		return false
	_prune_selection()
	var at: Vector3 = pr.global_position
	var who = null
	var best: = 1000000000.0
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null or m.body.carrier != null\
		or m.body.surrendered:
			continue


		if not Net.puppet() and (m.body.guarding != null or m.suspended):
			continue
		var d: float = m.body.global_position.distance_squared_to(at)
		if d < best:
			best = d
			who = m
	if who == null:
		PlayLog.note("TAKE", "refused: nobody held can go (%d held)" % selected_men.size())
		return false
	if Net.puppet():
		return _net_send("_take_click", [pr])
	var sur = game.get("surrender")
	if sur == null or not sur.take_by(pr, who):

		PlayLog.note("TAKE", "refused: %s for %s at %.0f m: takeable %s, can guard %s, his state %s%s" % [
			str(who.body.name), str(pr.name), who.body.global_position.distance_to(pr.global_position), 
			str(Surrender.takeable(pr, false)), str(sur != null and sur._can_guard(who.body, true)), 
			str(SoldierBrain.State.keys()[who.state]), ", under direct control" if who.direct_on else ""])
		return false
	_radio_from(who)
	return true



func _hover_take_target():
	if build_mode or _picking != null or _boxing or selected_men.is_empty():
		return null
	return _enemy_prisoner_under_mouse()













func _enemy_under_mouse():
	var cam: Camera3D = game.view_camera()
	if cam == null or game.soldiers == null:
		return null
	var mp: = pointer()
	var best = null
	var best_d: = ATTACK_PICK_PIXELS





	var ortho: = cam.projection == Camera3D.PROJECTION_ORTHOGONAL
	var ref: Vector3 = cam.global_position - cam.global_transform.basis.z * 10.0
	var metre: = cam.unproject_position(ref + Vector3.UP) - cam.unproject_position(ref)

	if AttackReticle.old:
		metre = Vector2.ZERO
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.team == team or s.dead or s.downed\
		or s.surrendered or not s.visible:
			continue
		var p: Vector3 = s.global_position + Vector3.UP * 0.9
		if cam.is_position_behind(p):
			continue
		var c: = cam.unproject_position(p)
		var d: = c.distance_to(mp)
		if metre != Vector2.ZERO and d < best_d + metre.length() * 0.9:


			var up: = metre if ortho else cam.unproject_position(p + Vector3.UP) - c
			var head: = c + up * (0.0 if s.is_prone() else 0.75)
			var feet: = c - up * (0.9 if s.is_prone() else 0.85)
			d = mp.distance_to(Geometry2D.get_closest_point_to_segment(mp, feet, head))
		if d < best_d:
			best_d = d
			best = s
	return best














func _enemy_vehicle_under_mouse() -> Vehicle:
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null
	var mp: = pointer()
	var best: Vehicle = null
	var best_d: = INF
	for v: Vehicle in game.vehicles:



		if not is_instance_valid(v) or v.team == team or v.dead or not v.visible:
			continue
		var p: Vector3 = v.global_position + Vector3.UP * 1.2
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)



		var box: Vector3 = Vehicle.HULL[v.kind]



		var span: float = maxf(box.x, box.z)
		var reach: float = maxf(ATTACK_PICK_PIXELS, 
			span / maxf(cam.size, 1.0) * float(get_viewport().get_visible_rect().size.y) * 0.5)
		if d < reach and d < best_d:
			best_d = d
			best = v
	return best










func _enemy_house_under_mouse():
	if game.arena == null or game.soldiers == null:
		return null
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return null
	var b = game.arena.building_at(at)
	if b == null or b.fallen:
		return null



	if preload("res://scripts/modes/first_battle_gate.gd").enemy_house(game, b):
		return b

	if inside_move_on and _looked_into(b):
		return null
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.team == team or s.dead or s.downed\
		or s.surrendered or not s.visible:
			continue
		if b.contains(s.global_position):
			return b
	return null












static var inside_move_on: bool = not UserArgs.args.has("--oldhouseclick")



func _looked_into(b) -> bool:
	if b == null:
		return false
	var blk = b.get("block")
	if blk != null and int(blk.focus) >= 0:
		return true
	for m in selected_men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead\
		and not m.body.downed and b.contains(m.body.global_position):
			return true
	return false













static var inside_attack_on: bool = not UserArgs.args.has("--oldmanclick")







static var shed_attack_on: bool = not UserArgs.args.has("--oldshedattack")


func _den_of(t):
	if not inside_attack_on or not (t is Soldier) or game == null or game.arena == null:
		return null
	var p: Vector3 = (t as Soldier).global_position
	var b = game.arena.building_at(p)
	if b == null or b.fallen or not b.contains(p) or (b.get("hall") != null and not shed_attack_on):
		return null
	if (b.doors as Array).is_empty() and (b.entries() as Array).is_empty():
		return null
	return b

















static var upper_drill_on: bool = UserArgs.args.has("--upperdrill")






func _over_ground(b, sq) -> bool:
	if not upper_drill_on or b == null or sq == null or not is_instance_valid(sq) or game == null\
	or not (b is BuildingGen.Building) or b.fallen:
		return false
	for e in game.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		var p: Vector3 = e.global_position
		if not b.contains(p):
			continue
		if b.get("block") != null:
			if int(b.block.storey_of(p)) >= 1:
				return true
		elif b.upstairs(p):
			return true
	return false




func _den_for(sq, den) -> bool:
	if den == null or sq == null or not is_instance_valid(sq):
		return false
	if den.get("block") != null or not den.contains(sq.centre(), -1.0):
		return true

	if den.get("hall") != null:
		return false

	var at: Vector3 = sq.leader.body.global_position if sq.leader != null and is_instance_valid(sq.leader)\
	and sq.leader.body != null else sq.centre()
	return Squad.HOUSE_CLEAR.has_step(sq, den, at)
















func _wall_under_mouse():
	if game == null or game.walls == null or game.walls.segs.is_empty():
		return null
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null
	var mp: = pointer()
	var from: = cam.project_ray_origin(mp)
	var q: = PhysicsRayQueryParameters3D.create(from, 
		from + cam.project_ray_normal(mp) * 900.0, Soldier.LAYER_WORLD)
	var hit: = cam.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return null
	var c: Vector2i = game.walls.cell_of_body(hit.get("collider"))
	if c.x < -9000:
		return null
	var t = game.walls.target_at(c)
	if t == null or (t.team() == team and not _force_fire()):
		return null
	return t




func _force_fire() -> bool:
	return Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META)












func _hover_attack_target():
	if build_mode or _picking != null or _aiming != null or _boxing\
	or not _dropping.is_empty():
		return null



	if selected_men.is_empty() and selected_vehicles.is_empty():
		return null


	if _capture_target() != null:
		return null
	var target = _attack_target_under_mouse()
	return target if _selection_can_attack(target) else null




func _attack_target_under_mouse():
	var m = _enemy_under_mouse()
	if m != null:
		return m
	var v: = _enemy_vehicle_under_mouse()
	if v != null:
		return v



	var w = _wall_under_mouse()
	if w != null:
		return w


	var bk = _enemy_bunker_under_mouse()
	if bk != null:
		return bk


	var st = _structure_under_mouse()
	if st != null:
		return st
	return _enemy_house_under_mouse()




func _enemy_bunker_under_mouse():
	if game == null or not game.has_method("bunker_at"):
		return null
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return null
	for bk in game.bunkers:

		if is_instance_valid(bk) and bk.built and not bk.fallen and int(bk.team) != team\
		and int(bk.team) >= 0 and bk.covers(at, 0.3):
			return bk.target()
	return null









func _structure_under_mouse():
	if game == null or game.get("supply") == null:
		return null
	var cam: Camera3D = game.view_camera()
	if cam != null:
		var mp: = pointer()
		var from: = cam.project_ray_origin(mp)
		var q: = PhysicsRayQueryParameters3D.create(from, 
			from + cam.project_ray_normal(mp) * 900.0, Soldier.LAYER_WORLD)
		var hit: = cam.get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			var t = StructureDamage.target_at(game, hit.get("position"), team, 0.6)
			if t != null:
				return t
	return StructureDamage.target_at(game, _ground_under_mouse(), team, 0.0)







func _selection_can_attack(t) -> bool:
	if t == null:
		return false



	if t is WallNet.Target:
		for m in selected_men:
			if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
			and not m.body.dead and not m.body.downed and m.body.has_rocket():
				return true
		for v in selected_vehicles:
			if is_instance_valid(v) and v.can_attack(t):
				return true
		return false


	if t is StructureDamage.Target:
		for m in selected_men:
			if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
			and not m.body.dead and not m.body.downed:
				return true
		for v in selected_vehicles:
			if is_instance_valid(v) and v.can_attack(t):
				return true
		return false

	if HullWord.holds_squad(t):
		if HullWord.anybody(selected_men, t):
			return true
		for v in selected_vehicles:
			if is_instance_valid(v) and v.can_attack(t):
				return true
		return false
	for m in selected_men:
		if is_instance_valid(m) and m.body != null\
		and is_instance_valid(m.body) and not m.body.dead and not m.body.downed:
			return true


	if not (t is Soldier) and not (t is Vehicle):
		return false
	for v in selected_vehicles:
		if is_instance_valid(v) and v.can_attack(t):
			return true
	return false








func _attack_under_mouse_click() -> bool:
	var target = _attack_target_under_mouse()
	if target == null:
		return false




	if (target is WallNet.Target or target is StructureDamage.Target)\
	and not _selection_can_attack(target):
		return false
	_prune_selection()
	if selected_men.is_empty() and selected_vehicles.is_empty():
		return false
	if _selection_can_attack(target) and _attack_click(target) and _reticle != null:
		_reticle.fire(target)
	return true





func _attack_cue_click() -> bool:
	var target = _hover_attack_target()
	if target == null:
		return false



	if _attack_click(target) and _reticle != null:
		_reticle.fire(target)
	return true















func _attack_click(t) -> bool:
	if t == null:
		return false
	_prune_selection()
	if selected_men.is_empty() and selected_vehicles.is_empty():
		return false
	if Net.puppet():
		return _net_send("_attack_click", [t])


	if riders_stay_on and not _riders_off\
	and (t is Soldier or t is Vehicle or t is WallNet.Target or t is StructureDamage.Target):
		var kept: = {}
		var riders: = _riders_held()
		for m in riders:
			if (riders[m] as Vehicle).can_attack(t):
				kept[m] = riders[m]
		if not kept.is_empty():
			var took: = false
			var done: = {}
			for m in kept:
				var rv: Vehicle = kept[m]
				if done.has(rv):
					continue
				done[rv] = true
				if selected_vehicles.has(rv):
					took = true
				elif rv.attack(t):
					_claim(rv)
					took = true
			var keep_men: = selected_men
			var keep_named = net_held
			selected_men = keep_men.filter( func(m): return not kept.has(m))
			net_held = _net_held_less(kept)
			_riders_off = true
			var rest: bool = _attack_click(t)
			_riders_off = false
			selected_men = keep_men
			net_held = keep_named
			riders_kept += 1
			if took and not rest:
				_say(RadioChatter.Act.ATTACK)
			return rest or took
	var any: = false
	var who = null







	var held: = selected_men
	var shelled: = {}
	for m in held:
		if not is_instance_valid(m) or m.body == null:
			continue
		var mt = m.body.mortar_team
		if mt == null or not is_instance_valid(mt) or not (mt is MortarTeam)\
		or shelled.has(mt):
			continue
		if mt.fire_on(t):
			shelled[mt] = true
			any = true
			if who == null:
				who = m
	if not shelled.is_empty():
		selected_men = held.filter( func(x): return not (is_instance_valid(x)
			and x.body != null and shelled.has(x.body.mortar_team)))



	if t is Vehicle:
		var locked: = {}
		for m in selected_men:
			if not is_instance_valid(m) or m.body == null:
				continue
			var at_t = m.body.atgm_team
			if at_t == null or not is_instance_valid(at_t) or not (at_t is ATGM_TEAM)\
			or locked.has(at_t):
				continue
			if at_t.fire_on(t):
				locked[at_t] = true
				any = true
				if who == null:
					who = m
		if not locked.is_empty():
			selected_men = selected_men.filter( func(x): return not (is_instance_valid(x)
				and x.body != null and locked.has(x.body.atgm_team)))



	var is_house: bool = not (t is Soldier) and not (t is Vehicle)\
	and not (t is WallNet.Target) and not (t is StructureDamage.Target)





	var breaching: = {}

	var den = _den_of(t) if not is_house else null
	var sqs: Array = held_squads()


	var ordered: Array = []
	if den == null:

		ordered = _squads_attack_as_order(sqs.filter( func(q): return not (is_house and _over_ground(t, q))), t, is_house)
	else:
		var of_den: Array = []
		var of_man: Array = []
		for sq in sqs:
			if _den_for(sq, den):
				if not _over_ground(den, sq):
					of_den.append(sq)
			else:
				of_man.append(sq)
		ordered = _squads_attack_as_order(of_den, den, true)
		ordered.append_array(_squads_attack_as_order(of_man, t, false))
	for sq in sqs:
		var as_den: bool = _den_for(sq, den)
		if ordered.has(sq) or _squad_attack(sq, den if as_den else t, is_house or as_den):
			any = true

			if as_den and den != null and den.get("hall") != null and t is Soldier and not ordered.has(sq)\
			and sq.breach_at != Vector3.INF:
				var tp: Vector3 = (t as Soldier).global_position
				sq.cmd_at = Vector3(tp.x, 0.0, tp.z)
				sq.objective = sq.cmd_at
			if is_house:
				breaching[sq] = true
			if who == null and sq.leader != null and is_instance_valid(sq.leader):
				who = sq.leader
	if not breaching.is_empty():
		selected_men = selected_men.filter( func(x): return not (is_instance_valid(x)
			and breaching.has(x.squad)))
	if is_house and not selected_men.is_empty():
		_garrison_click(t)
	for m in selected_men:
		if not is_instance_valid(m):
			continue
		if HullWord.holds_man(m, t):
			continue
		if m.attack(t):
			any = true
			HullWord.given(m, t)
			if who == null:
				who = m
	selected_men = held





	if not is_house:
		for v in selected_vehicles:
			if not is_instance_valid(v):
				continue
			if v.attack(t):
				_claim(v)
				any = true
	if any and who != null:
		_radio_from(who)



	if any:
		_say(RadioChatter.Act.ATTACK)
	return any















static var attack_shows_on: bool = not UserArgs.args.has("--oldattackclick")





static func attack_goal_of(m) -> Vector3:
	if m == null or not is_instance_valid(m):
		return Vector3.INF
	if m.order_kind == SoldierBrain.OrderKind.ATTACK and m.order_goal != Vector3.INF:
		return m.order_goal
	if not attack_shows_on or m.net_stub or m.field_order != null:
		return Vector3.INF
	var sq = m.squad
	if sq == null or not is_instance_valid(sq) or not sq.formed or sq.struck_at == Vector3.INF\
	or sq.cmd != Squad.Cmd.ASSAULT or sq.cmd_at.distance_squared_to(sq.struck_at) > 1.0 or sq.away(m):
		return Vector3.INF
	return sq.struck_at







func _squads_attack_as_order(sqs: Array, t, is_house: bool) -> Array:
	var out: Array = []
	if not attack_shows_on or not ASSAULT_PLAY.on or not SoldierBrain.orders_on or game == null or t == null:
		return out
	var at: = Vector3.INF
	var b = null
	if is_house:
		if not (t is BuildingGen.Building) or t.fallen:
			return out
		b = t
		var doors: Array = b.doors if not b.doors.is_empty() else b.entries()
		if doors.is_empty():
			return out
		at = Vector3(b.centre.x, 0.0, b.centre.z)
	elif t is Soldier or t is Vehicle:
		if HullWord.holds_squad(t):
			return out
		var p: Vector3 = (t as Node3D).global_position
		at = Vector3(p.x, 0.0, p.z)
	else:
		return out
	var men: Array = []
	for sq in sqs:
		if sq == null or not is_instance_valid(sq) or sq.assault == null\
		or sq.assault.pick == ASSAULT_PLAY.Play.DEFAULT:
			continue
		if b != null and ((sq.block_clear != null and sq.block_clear.b == b) or b.contains(sq.centre(), -1.0)):
			continue
		var live: Array = sq.alive()
		if live.is_empty():
			continue
		out.append(sq)
		men.append_array(live)
	if out.is_empty():
		return out
	var fos: Array = FIELD_ORDER.give_attack(game, team, men, out, at, t)
	var took: Array = []
	for sq in out:
		if sq.field_order != null and fos.has(sq.field_order):

			sq.sent_alone.clear()
			took.append(sq)
	return took



static var blind_door_on: bool = not UserArgs.args.has("--oldneardoor")

const BLIND_DOOR_M: = 14.0




func _watchers_in(b, sq) -> Array:
	var out: Array = []
	if game == null or b == null:
		return out
	for e in game.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		if b.contains(e.global_position, 0.3):
			out.append(e.global_position)
	return out




func _squad_attack(sq: Squad, t, is_house: bool) -> bool:
	if sq == null or not is_instance_valid(sq) or t == null:
		return false
	var from: Vector3 = sq.centre()
	if is_house:
		if not (t is BuildingGen.Building):
			return false
		var b: BuildingGen.Building = t


		if sq.block_clear != null and sq.block_clear.b == b:

			if not inside_attack_on or sq.breach_at != Vector3.INF:
				return true
			sq.block_clear = null
		var doors: Array = b.doors if not b.doors.is_empty() else b.entries()
		if doors.is_empty() or b.contains(from, -1.0):

			if not sq.clear_block(b):
				sq.breach_at = Vector3.INF
				sq.breach_into = Vector3.INF
				sq.cmd = Squad.Cmd.ASSAULT
				sq.cmd_at = Vector3(b.centre.x, 0.0, b.centre.z)
		else:
			var best = doors[0]
			var best_d: = INF




			var watchers: Array = _watchers_in(b, sq) if blind_door_on else []
			for o in doors:
				var sp: Vector3 = o.stack_point()
				var d: float = from.distance_to(sp)
				if not watchers.is_empty():
					var nrm: Vector3 = o.normal
					nrm.y = 0.0
					nrm = nrm.normalized()
					var seen: = 0
					for w: Vector3 in watchers:
						for out_m: float in [1.5, 6.0]:
							if sq._perch_line(w, sp + nrm * out_m + Vector3.UP * 1.2):
								seen += 1
								break
					d += float(seen) * BLIND_DOOR_M
				if d < best_d:
					best_d = d
					best = o
			sq.breach = Squad.Breach.NONE
			sq.breach_at = best.stack_point()
			sq.breach_into = best.inside_point()
			sq.cmd = Squad.Cmd.ASSAULT
			sq.cmd_at = Vector3(b.centre.x, 0.0, b.centre.z)
	else:

		if HullWord.holds_squad(t):
			return false
		var at: Vector3 = (t as Node3D).global_position if t is Node3D else Vector3.INF
		if at == Vector3.INF:
			return false
		sq.breach_at = Vector3.INF
		sq.breach_into = Vector3.INF
		sq.breach = Squad.Breach.NONE


		if inside_attack_on:
			sq.block_clear = null
		sq.cmd = Squad.Cmd.ASSAULT
		sq.cmd_at = Vector3(at.x, 0.0, at.z)
	sq.objective = sq.cmd_at


	sq.struck_at = sq.cmd_at if attack_shows_on and sq.cmd == Squad.Cmd.ASSAULT\
	and not (sq.block_clear != null and sq.block_clear.b == t) else Vector3.INF
	if sq.drill != null:
		sq.drill.firm = false
		sq.drill._end_ride(sq.drill.riding())

	var on_job: = OwnJob.keep(sq)
	sq.sent_alone.clear()
	for m in on_job:
		sq.sent_alone[m] = true
	for m in sq.alive():
		if not on_job.has(m):
			m.clear_order(true)
	return true









func _attack_mark_at(t) -> Vector3:
	if t is Soldier:



		return t.global_position + Vector3.UP * 2.45
	if t is Vehicle:
		var box: Vector3 = Vehicle.HULL[t.kind]
		return t.global_position + Vector3.UP * (box.y + 1.9)
	if t is WallNet.Target:


		return t.centre() + Vector3.UP * (WallNet.HEIGHT + 2.2)
	if t is StructureDamage.Target:
		return t.centre() + Vector3.UP * 8.0
	return t.centre + Vector3.UP * (BuildingGen.WALL_H + 2.4)













func _work_under_mouse() -> Vector2i:
	if trench == null:
		return Vector2i(-9999, -9999)




	if TroopBay.board_fix and not selected_men.is_empty() and net_mouse == null\
	and _transport_under_mouse() != null:
		return Vector2i(-9999, -9999)



	if not selected_men.is_empty() and _hatch_under_mouse() != null:
		return Vector2i(-9999, -9999)
	var p: = _ground_under_mouse()
	if p == Vector3.INF:
		return Vector2i(-9999, -9999)
	var here: = trench.cell_of(p)
	if _mine_to_build(here):
		return here
	var site: = _site_at(p)
	if site.x > -9000:
		return site
	var reach: = int(ceil(BUILD_CLICK / TrenchNet.CELL))
	var best: = Vector2i(-9999, -9999)
	var best_d: = BUILD_CLICK * BUILD_CLICK
	var line_click: float = BUILD_CLICK if old_work_click else LINE_CLICK
	for dx in range( - reach, reach + 1):
		for dz in range( - reach, reach + 1):
			var c: = Vector2i(here.x + dx, here.y + dz)
			if not _mine_to_build(c):
				continue
			var w: = trench.centre_of(c)
			var d: = Vector2(w.x - p.x, w.z - p.z).length_squared()
			if d < best_d and (d < line_click * line_click or trench._is_site(c)):
				best_d = d
				best = c

	var sk: = trench.section_near(p, line_click)
	if sk != TrenchNet.NONE and _mine_to_build(sk):
		var sw: = trench.centre_of(sk)
		if best.x < -9000 or Vector2(sw.x - p.x, sw.z - p.z).length_squared() < best_d:
			best = sk
			best_d = Vector2(sw.x - p.x, sw.z - p.z).length_squared()

	var lk: Vector2i = trench.line_near(Vector2(p.x, p.z), line_click, false)
	if lk != TrenchNet.NONE and _mine_to_build(lk):
		var lw: = trench.centre_of(lk)
		if best.x < -9000 or Vector2(lw.x - p.x, lw.z - p.z).length_squared() < best_d:
			best = lk



	if best.x > -9000 and not old_work_click and not trench._is_site(best) and _hover_garrison_target() != null:
		return Vector2i(-9999, -9999)
	return best


func _mine_to_build(c: Vector2i) -> bool:
	if not trench.staked(c):
		return false
	return int((trench.works[c] as Dictionary).get("team", 0)) == team








func _site_at(p: Vector3) -> Vector2i:
	var net = game.get("supply") if game != null else null
	if net == null:
		return Vector2i(-9999, -9999)
	for list in [net.fobs, net.posts, net.facilities]:
		for b in list:
			if is_instance_valid(b) and b.team == team and not b.built\
			and _mine_to_build(b.site_cell) and RepairJobs.covers(b, p):
				return b.site_cell
	return Vector2i(-9999, -9999)














func _build_click(c: Vector2i) -> bool:
	if c.x < -9000:
		return false


	if trench != null and trench.works.has(c)\
	and bool((trench.works[c].get("meta", {}) as Dictionary).get("salvage", false)):
		return _salvage_click(instance_from_id(int((trench.works[c].meta as Dictionary).get("repair", 0))))
	_prune_selection()



	var men: Array = selected_men
	if men.is_empty() and squad_held and trench.staked(c) and trench._is_site(c):
		men = _held_squad_men()

	var diggers: = _held_diggers()
	if men.is_empty() and diggers.is_empty():
		return false
	if Net.puppet():
		if men.is_empty() and not DiggerWork.takes_kind(trench, c):
			return false
		return _net_send("_build_click", [c])
	var sent_digger: = false
	for d in diggers:
		if d.digger != null and d.digger.can_take(c):
			_claim(d)
			d.digger.order_work(c)
			sent_digger = true
	if sent_digger and PlayLog.on:
		PlayLog.note("ORDER", "digger sent to the work")
	if men.is_empty():
		return sent_digger


	if TrenchNet.is_section(c):
		var s: = trench.stroke_of(c)
		if s != null:
			var ord: Array = trench.stroke_order(s.id, trench.centre_of(c))
			if ord[0] != Vector3.INF:
				_squads_to_work(selected_men, ord[0])
				for m in selected_men:
					if is_instance_valid(m):
						m.order_build_at(ord[0], float(ord[1]))
				_radio_from(selected_men[0])
				_log_crew(selected_men, ord[0], "sent to dig")
				return true

	if TrenchNet.is_line_key(c):
		var lord: Array = trench.line_order(c.x - TrenchNet.LINE_X, trench.centre_of(c))
		if lord[0] != Vector3.INF:
			_squads_to_work(men, lord[0])
			for m in men:
				if is_instance_valid(m):
					m.order_build_at(lord[0], float(lord[1]))
			_radio_from(men[0])
			_log_crew(men, lord[0], "sent to lay")
			return true
	var at: = trench.centre_of(c)
	_squads_to_work(men, at)
	for m in men:
		if is_instance_valid(m):
			m.order_build_at(at)
	_radio_from(men[0])
	_log_crew(men, at, "sent to build")
	return true







func _salvage_click(v) -> bool:
	if v == null or not is_instance_valid(v) or not Salvage.can(game, v):
		return false
	_prune_selection()
	var eng: = _held_engineers()
	var digs: = _held_diggers()
	if eng.is_empty() and digs.is_empty():
		return false
	if Net.puppet():
		return _net_send("_salvage_click", [v])
	var sv: = Salvage.of(game)
	if sv == null:
		return false
	for d in digs:
		_claim(d)
	var ok: = sv.order(v, team, force, eng, digs)
	if ok:
		if not eng.is_empty():
			_radio_from(eng[0])
		if PlayLog.on:
			PlayLog.note("ORDER", "salvage: %d engineers and %d diggers to the wreck" % [eng.size(), digs.size()])
	return ok



func _held_engineers() -> Array:
	var out: = []
	for m in selected_men:
		if is_instance_valid(m) and m.body != null and m.body.cls != null\
		and m.body.cls.kind == SoldierClass.Kind.ENGINEER:
			out.append(m)
	return out



func _wreck_under_mouse():
	if game == null or not Salvage.on:
		return null
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null
	var mp: = get_viewport().get_mouse_position()
	var best = null
	var best_d: = VEHICLE_PICK_PIXELS
	for v in game.vehicles:
		if not Salvage.can(game, v):
			continue
		var p: Vector3 = v.global_position + Vector3.UP * 1.0
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = v
	return best



static var digger_work_first: bool = not UserArgs.args.has("--olddiggerwheel")

static var digger_build_mark: bool = not UserArgs.args.has("--olddiggermark")



func _digger_work_under_mouse() -> bool:
	var digs: = _held_diggers()
	if digs.is_empty() or trench == null:
		return false
	var c: = _work_under_mouse()
	if c.x <= -9000:
		return false
	if Net.puppet():
		return DiggerWork.takes_kind(trench, c)
	for d in digs:
		if d.digger != null and d.digger.can_take(c):
			return true
	return false


func _held_diggers() -> Array:
	var out: = []
	for v in selected_vehicles:
		if is_instance_valid(v) and v.is_digger() and not v.dead and v.team == team:
			out.append(v)
	return out









func _squads_to_work(men: Array, at: Vector3) -> void :
	if not Squad.work_on or not squads_on:
		return
	for sq in held_squads():
		for m in men:
			if is_instance_valid(m) and m.squad == sq:
				sq.order_work(at)
				break






func _log_crew(men: Array, at: Vector3, how: String) -> void :
	if not PlayLog.on:
		return
	if men.is_empty():
		PlayLog.note("CREW", "nobody held: the site at %.0f,%.0f waits" % [at.x, at.z])
		return
	var who: = "%d men" % men.size()
	var sqs: Array = []
	for m in men:
		if is_instance_valid(m) and m.squad != null and is_instance_valid(m.squad)\
		and m.squad.formed and not sqs.has(m.squad.callsign):
			sqs.append(m.squad.callsign)
	if not sqs.is_empty():
		var tags: = ""
		for n in sqs:
			tags += (", " if tags != "" else "") + "squad %d" % n
		who += " (%s)" % tags
	PlayLog.note("CREW", "%s %s at %.0f,%.0f" % [who, how, at.x, at.z])




func _site_tool(t: int) -> bool:
	if t == Tool.FOB or t == Tool.TOWER or t == Tool.BUNKER or t == Tool.OUTPOST:
		return true
	return t >= 0 and t < TOOL_FACILITY.size() and int(TOOL_FACILITY[t]) >= 0




func _held_squad_men() -> Array:
	var out: Array = []
	var sq: Squad = selected_squad() if squad_held else null
	if sq == null or not is_instance_valid(sq):
		return out
	for m in sq.alive():
		if not _aboard_aircraft(m):
			out.append(m)
	return out







func _repair_under_mouse() -> Object:
	if trench == null:
		return null
	var v: = _vehicle_under_mouse()
	if v != null and not _bay_for_click(v) and RepairJobs.needs(v):
		return v




	if v != null and _bay_for_click(v) and TroopBay.board_fix:
		return null
	var p: = _ground_under_mouse()
	var net = game.get("supply")
	if p == Vector3.INF or net == null:
		return null
	for f in net.fobs:
		if is_instance_valid(f) and f.team == team and RepairJobs.covers(f, p)\
		and RepairJobs.needs(f):
			return f
	for s in net.facilities:
		if is_instance_valid(s) and s.team == team and RepairJobs.covers(s, p)\
		and RepairJobs.needs(s):
			return s
	return null




func _gear_under_mouse() -> Vehicle:
	var v: = _vehicle_under_mouse()
	if v == null or v.dead or v.team != team:
		return null
	var wants_seat: bool = v.crew != null and (v.crew.wants(VehicleCrew.DRIVER)
		or v.crew.wants(VehicleCrew.GUNNER))
	if not v.gear_damaged() and not wants_seat:
		return null
	return v





func _gear_click(v: Vehicle) -> bool:
	if v == null or selected_men.is_empty():
		return false
	_prune_selection()



	if not _bay_for_click(v) and ENGINEER_SQUAD.squad_mends(selected_men, v):
		return false
	var fitters: Array = []
	var fillers: Array = []
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null or m.body.dead:
			continue
		if m.body.cls != null and m.body.cls.repairs:
			fitters.append(m)
		elif m.body.cls != null and m.body.cls.kind in VehicleCrew.FILLERS:
			fillers.append(m)
	var wants_seat: bool = v.crew != null and (v.crew.wants(VehicleCrew.DRIVER)
		or v.crew.wants(VehicleCrew.GUNNER))
	if (fitters.is_empty() or not v.gear_damaged()) and (fillers.is_empty() or not wants_seat):
		return false
	if Net.puppet():
		return _net_send("_gear_order", [v])
	return _gear_order(v)


func _gear_order(v: Vehicle) -> bool:
	_prune_selection()
	var any: = false
	var who = null
	if v.gear_damaged():
		for m in selected_men:
			if is_instance_valid(m) and m.body.cls != null and m.body.cls.repairs\
			and m.repair(v):
				any = true
				who = m
				break
	if v.crew != null:
		for role in [VehicleCrew.DRIVER, VehicleCrew.GUNNER]:
			if not v.crew.wants(role):
				continue
			var best = null
			var best_d: = INF
			for m in selected_men:
				if not is_instance_valid(m) or m.body.cls == null\
				or not (m.body.cls.kind in VehicleCrew.FILLERS) or m.hull_errand() != null:
					continue
				var d: float = m.body.global_position.distance_to(v.global_position)
				if d < best_d:
					best_d = d
					best = m
			if best != null and best.crew_order(v, role):
				v.crew.filler[role] = best.body
				any = true
				if who == null:
					who = best
	if any and who != null:
		_radio_from(who)
	return any



func _repair_click(t: Object) -> bool:
	if t == null or selected_men.is_empty():
		return false
	return _repair_order(t)




func _repair_order(t: Object) -> bool:
	_prune_selection()
	if selected_men.is_empty():
		return false
	if Net.puppet():
		return _net_send("_repair_order", [t])
	var jobs: = RepairJobs.of(game)
	if jobs == null or jobs.start(t, team) == TrenchNet.NONE:
		return false
	var at: = jobs.order_point(t)


	if ENGINEER_SQUAD.on:
		_squads_to_work(selected_men, at)
	for m in selected_men:
		if is_instance_valid(m):
			m.order_build_at(at)
	_radio_from(selected_men[0])
	return true





const VEHICLE_PICK_PIXELS: = 58.0


func _vehicle_under_mouse() -> Vehicle:
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null

	var mp: = pointer()
	var best: Vehicle = null
	var best_d: = VEHICLE_PICK_PIXELS
	for v: Vehicle in my_vehicles():
		var p: Vector3 = v.global_position + Vector3.UP * 1.2
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = v
	return best

















func _mountable_under_mouse() -> Vehicle:
	var v: = _vehicle_under_mouse()







	if v == null:
		v = _falling_under_mouse()
	if v == null or v.bay == null:
		return null


	if not selected_men.is_empty() and not _bay_for_click(v):
		return null
	if v.dead and (v.heli == null or v.heli.down()):
		return null
	return v








func _falling_under_mouse() -> Vehicle:
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return null
	var mp: = get_viewport().get_mouse_position()
	var best: Vehicle = null
	var best_d: = VEHICLE_PICK_PIXELS
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team != team or not v.dead:
			continue
		if v.heli == null or v.heli.down() or v.bay == null or v.bay.aboard() <= 0:
			continue
		var p: Vector3 = v.global_position + Vector3.UP * 1.2
		if cam.is_position_behind(p):
			continue
		var d: = cam.unproject_position(p).distance_to(mp)
		if d < best_d:
			best_d = d
			best = v
	return best


func _transport_under_mouse() -> Vehicle:
	var v: = _vehicle_under_mouse()



	if v == null or v.dead or v.bay == null or v.bay.inside_capacity() <= 0:
		return null
	return v








func _transport_click(v: Vehicle) -> bool:
	if v == null:
		return false
	if not selected_men.is_empty():
		return _offer_ride(v)



	if not old_ride_click and not selected_vehicles.is_empty():
		return false

	if _mount_under_way(v):
		mount_twice_kept += 1
		if PlayLog.on:
			PlayLog.note("ORDER", "a second click on %s while his men board it: nobody put out" % PlayLog.thing(v))
		return true
	if v.bay.aboard() > 0:
		_unload(v)
		return true
	return false










static var mount_twice_on: bool = not UserArgs.args.has("--oldmounttwice")
const MOUNT_TWICE_MS: = 4000

static var mount_twice_kept: = 0



func _mounted_now(v) -> void :
	if v != null and is_instance_valid(v):
		v.set_meta(&"his_mount_ms", Time.get_ticks_msec())




func _mount_under_way(v: Vehicle) -> bool:
	if not mount_twice_on or v == null or not is_instance_valid(v) or v.bay == null:
		return false
	if Time.get_ticks_msec() - int(v.get_meta(&"his_mount_ms", -1000000)) < MOUNT_TWICE_MS:
		return true
	if v.net_puppet:
		return false
	if v.bay.walking_in() > 0:
		return true
	for s in v.bay.claimed:
		var c: Array = v.bay.claimed[s]
		if is_instance_valid(s) and c.size() >= 3 and bool(c[2]):
			return true
	return false




static var old_ride_click: bool = UserArgs.args.has("--oldrideclick")




func _pickup_click(b) -> bool:
	if old_ride_click or b == null or not is_instance_valid(b) or b.body == null or b.body.dead:
		return false
	var carriers: Array = []
	for v in selected_vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.bay != null and v.heli == null\
		and v.bay.inside_capacity() > 0 and v.bay.free_seats() > 0:
			carriers.append(v)
	if carriers.is_empty() or not selected_men.is_empty() or int(b.body.team) != team:
		return false
	if Net.puppet():
		return _net_send("_pickup_click", [b])
	var men: Array = [b]
	var sq = b.get("squad")
	if sq != null and is_instance_valid(sq) and sq.has_method(&"alive"):
		men = sq.alive()
	var v: Vehicle = carriers[0]
	var at: Vector3 = b.body.global_position
	if v.global_position.distance_to(at) > PICKUP_DRIVE:
		v.order_to(at + (v.global_position - at).normalized() * 8.0)
	var took: = 0
	for m in men:
		if is_instance_valid(m) and m.body != null and not m.body.dead and m.body.carrier == null\
		and v.bay.order_aboard(m.body, true, mount_yields_on):
			took += 1
	if took > 0:
		_say(RadioChatter.Act.MOVE)
		if PlayLog.on:
			PlayLog.note("ORDER", "pick-up: %d men to the %s" % [took, Vehicle.Kind.keys()[v.kind]])
	return took > 0



const PICKUP_DRIVE: = 35.0
















func _offer_ride(v: Vehicle) -> bool:
	if v == null or v.bay == null or selected_men.is_empty():
		return false





	var fix: = RepairJobs.needs(v)
	if v.heli != null:
		if v.dead:
			return false
		if not fix:
			_load(v)
			_say(RadioChatter.Act.MOVE)
			return true







	if not old_ride_click and (v.bay.inside_capacity() > 0 or CommandLayout.on) and v.bay.free_seats() > 0\
	and not Input.is_key_pressed(KEY_SHIFT) and not fix:




		var sent: Array = selected_men.duplicate()
		var took: bool = _load(v)
		_say(RadioChatter.Act.MOVE)
		if took and HULL_WALK.can_cover(v) and not sent.is_empty() and ride_after_on:
			_ride_at = v
			_ride_sent = sent
			_ride_menu.open_after(get_viewport().get_mouse_position())
		return true
	_ride_at = v
	_ride_sent = []
	_ride_menu.open_at(get_viewport().get_mouse_position(), _ride_seats(v), 
		v.bay.aboard(), fix, v.heli == null)
	return true





func _ride_seats(v: Vehicle) -> int:
	if v == null or v.bay == null:
		return 0
	return mini(v.bay.free_seats(), selected_men.size())


func _ride_chose(what: int) -> void :
	var v: = _ride_at
	_ride_at = null

	var sent: Array = _ride_sent
	_ride_sent = []
	if v == null or not is_instance_valid(v) or v.dead:
		return
	if not sent.is_empty():
		if what != RideMenu.Choice.COVER:
			return
		selected_men = sent.filter( func(m) -> bool:
			return is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead)
	if what == RideMenu.Choice.MOUNT:
		_load(v)
		return
	if what == RideMenu.Choice.REPAIR:
		_repair_order(v)
		return
	if what == RideMenu.Choice.DISMOUNT:





		_unload(v)
		return



	if HULL_WALK.on:
		_cover_hull(v)
		return





	_order_men_to(v.global_position)
	_say(RadioChatter.Act.MOVE)



const HULL_WALK: = preload("res://scripts/ai/hull_walk.gd")


var _ride_sent: Array = []

static var ride_after_on: bool = not UserArgs.args.has("--noridecoveroffer")



func _cover_click(v: Vehicle) -> bool:
	if v == null or _bay_for_click(v) or not HULL_WALK.can_cover(v) or v.team != team:
		return false
	return _cover_hull(v)





func _bay_for_click(v) -> bool:
	if v == null or v.bay == null:
		return false
	return not (DECK_MOUNT.only(v) and v.bay.inside_capacity() <= 0)






func _cover_hull(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or v.team != team or not HULL_WALK.on:
		return false
	_prune_selection()
	if selected_men.is_empty():
		return false
	if Net.puppet():
		return _net_send("_cover_hull", [v])
	if not HULL_WALK.can_cover(v):
		return false
	var men: Array = []
	for m in selected_men:


		if (HULL_WALK.can_walk(m) or HULL_WALK.aboard_this(v, m)) and int(m.body.team) == v.team:
			men.append(m)
	if men.is_empty():
		return false
	if HULL_WALK.attach(game, v, men, true) == null:
		return false
	_say(RadioChatter.Act.MOVE)
	if PlayLog.on:
		PlayLog.note("ORDER", "cover: %d men behind the %s" % [men.size(), Vehicle.Kind.keys()[v.kind]])
	return true


func _ride_dismissed() -> void :
	_ride_at = null
	_ride_sent = []










func _load(v: Vehicle) -> bool:
	if Net.puppet():
		if not _net_send("_load", [v]):
			return false
		_mounted_now(v)
		selected_men.clear()
		return true
	var took: = 0
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null:
			continue
		if m.body.team != v.team:
			continue


		if v.bay.order_aboard(m.body, true, mount_yields_on):
			took += 1
	if took == 0:
		return false



	_mounted_now(v)
	selected_men.clear()
	return true










func _unload(v: Vehicle) -> void :
	if Net.puppet():
		_net_send("_unload", [v])
		return
	v.bay.unload(_threat_toward(v.global_position, v.team))




func unload_hull(v) -> bool:
	if v == null or not is_instance_valid(v) or not (v is Vehicle) or v.team != team or v.bay == null\
	or v.bay.aboard() <= 0:
		return false
	_unload(v)
	_say(RadioChatter.Act.MOVE)
	return true






static var mount_yields_on: bool = not UserArgs.args.has("--oldmountlock")



func _boarding_before() -> Dictionary:
	var out: = {}
	if not mount_yields_on:
		return out
	for m in selected_men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and TroopBay.boarding(m.body):
			out[m] = _order_sig(m)
	return out




func _boarding_after(before: Dictionary) -> void :
	for m in before:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and before[m] != _order_sig(m)\
		and TroopBay.boarding(m.body):
			stamp_his([m])



















func _voice_unit() -> int:
	if not selected_men.is_empty():
		return RadioChatter.Unit.INFANTRY
	if selected_vehicles.is_empty():
		return -1
	var cold: = false
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.heli == null:
			continue
		if v.heli.rotor_audible():
			return RadioChatter.Unit.HIND
		cold = true
	return RadioChatter.Unit.HIND_COLD if cold else RadioChatter.Unit.ARMOUR










func _say(act: int) -> void :
	if game == null or not game.has_method("say"):
		return
	var unit: = _voice_unit()
	if unit >= 0:
		if net_says != null:
			net_says.append([unit, act])
			return
		game.say(unit, act)



func _net_send(fn: String, args: Array = []) -> bool:
	if go_codes != null and go_codes.take(fn, args):
		return true
	var ng = game.get("net_game") if game != null else null
	if ng == null or ng.command == null:
		return false
	return ng.command.send_order(self, fn, args)







func _net_commit() -> void :
	var brush: = stroke_active()
	var area: = area_tool() and not _erasing
	var g: = _area_at()
	var placed: = area and g != Vector3.INF\
	and (game.supply != null or tool in DEFENCE_AREA_TOOLS)\
	and _area_error(g, _pit_yaw() if tool == Tool.TANKPIT else INF) == ""
	var one: = placed or (brush_active() and not _erasing and not TrenchBrush.is_line(_brush_kind))\
	or (line_tool_active() and not _erasing and bool(_line_lay.get("click", false)))\
	or ( not brush and not area and not _erasing and _from == _cell_under_mouse())\
	or _nest_tool()


	_net_send("_commit")
	if placed and tool == Tool.OUTPOST:
		op_place().sent(g)
	_nest_face = Vector3.ZERO
	_pit_press = Vector3.INF
	_pit_face = Vector3.ZERO
	_nest_press = Vector2.INF
	if brush:
		_brush_raw = PackedVector2Array()
		_erase_path = PackedVector2Array()
		_brush = {}
		_brush_gaps = []
	if placed:
		build_mode = false
		_dragging = false
	if one:
		_last_click = {"net": true, "t": Time.get_ticks_msec()}
	_refresh_ghost()




const LEFT_TELL_S: = 20.0
const LEFT_TELL_MAX: = 3
static var left_click_tell: bool = not UserArgs.args.has("--noleftclicktell")
var _left_ground_at: = -100.0
var _left_told: = 0






func _post_click() -> bool:
	var opost: = _post_under_mouse()
	if opost == null or not _ally_owns(opost):
		return false
	if not opost.built:
		_open_site(opost)
		return true
	if _post_panel == null or not OutpostRunners.on:
		return false
	BASE_CLICK.keep(opost)
	_drop_fob()
	selected_men.clear()
	selected_vehicles.clear()
	_post_panel.open_on(game, opost)
	return true


func _click_select(_at: Vector2, additive: bool) -> void :


	if _unit_marks != null and not build_mode and not Input.is_key_pressed(KEY_ALT):
		var hit: Dictionary = _unit_marks.at(_at)
		if not hit.is_empty():
			_pick_mark(hit, additive)
			return

	BASE_CLICK.before(self)


	squad_held = false



	if not additive:
		_drop_fob()
		_held_with.clear()

	var m = _man_for_click()
	if m == null:






		if game.tunnels != null and not build_mode:
			if _hatch_under_mouse() != null:
				game.set_view_below( not bool(game.get("view_below")))
				return




		var veh: = _vehicle_for_click()
		if veh != null:



			if not additive and veh.radar != null and veh.radar.standing()\
			and veh.team == team:
				selected_men.clear()
				selected_vehicles.clear()
				_drop_fob()
				selected_radar = veh
				_say(RadioChatter.Act.SELECT)
				return
			if not additive:
				selected_men.clear()
				selected_vehicles.clear()
				selected_vehicles.append(veh)







				var alt: = Input.is_key_pressed(KEY_ALT)
				var owner_sq: Squad = squad_for_hull_click(veh, alt)
				if owner_sq != null:
					_hold_squad(owner_sq, true)
				_say(RadioChatter.Act.SELECT)
			elif selected_vehicles.has(veh):



				selected_vehicles.erase(veh)
			else:
				selected_vehicles.append(veh)
				_say(RadioChatter.Act.SELECT)
			return











		if not additive and not selected_men.is_empty() and not BASE_CLICK.opens(self)\
		and (_hover_garrison_target() != null
				or _nest_under_mouse() != null):
			return



		if not additive:



			if POST_CLICK.on and _post_click():
				return



			if selected_men.is_empty() and GUN_PANEL.on:
				var gun_n: = _nest_under_mouse()

				if gun_n != null and POST_CLICK.on and POST_CLICK.post_of_gun(game, gun_n) != null:
					gun_n = null
				if gun_n != null:
					_drop_fob()
					selected_vehicles.clear()
					GUN_PANEL.open(self, gun_n)
					return



			var stake: = _stake_at(_ground_under_mouse())
			if stake != TrenchNet.NONE:
				TrenchMarkers.open_panel(self, stake)
				return
			var f: = _fob_under_mouse()


			if f != null and not _ally_owns(f):
				f = null

			var opost: Fob = _post_under_mouse() if f == null else null
			if opost != null and not opost.built and _ally_owns(opost):
				_open_site(opost)
				return

			if opost != null and _ally_owns(opost) and _post_panel != null and OutpostRunners.on:
				_drop_fob()
				selected_men.clear()
				selected_vehicles.clear()
				_post_panel.open_on(game, opost)
				return


			if f != null and not f.built:
				_open_site(f)
				return
			if f != null:

				BASE_CLICK.keep(f)
				selected_men.clear()
				selected_vehicles.clear()
				selected_fob = f
				if _fob_menu != null:
					_fob_menu.open_on(game, f)
				return




			var fac: = _facility_under_mouse()


			if fac != null and not _ally_owns(fac):
				fac = null
			if fac != null and not fac.built:
				_open_site(fac)
				return

			if fac != null and fac.kind == Facility.Kind.MEDIC_TENT and _tent_menu != null\
			and MedicTent.enabled():
				selected_men.clear()
				selected_vehicles.clear()
				_tent_menu.open_on(game, self, fac)


				if Ambulance.on:
					selected_facility = fac
				return
			if fac != null and fac.kind != Facility.Kind.RESEARCH\
			and fac.kind != Facility.Kind.MEDIC_TENT:
				selected_men.clear()
				selected_vehicles.clear()
				selected_facility = fac
				return

			var gp: = _ground_under_mouse()
			var st: Node = _structure_under(gp) if gp != Vector3.INF else null
			if (st is Tower or st is TankPit or st is BUNKER_SCRIPT or st is TunnelEntrance) and not bool(st.get("built")):
				_open_site(st)
				return




		if not additive and left_click_tell and ( not selected_men.is_empty() or not selected_vehicles.is_empty()):
			var now_s: = float(Time.get_ticks_msec()) * 0.001
			if now_s - _left_ground_at < LEFT_TELL_S and _left_told < LEFT_TELL_MAX:
				_left_told += 1
				_note_now("RIGHT CLICK TO SEND THEM")
			_left_ground_at = now_s




		if not additive:
			selected_men.clear()
			selected_vehicles.clear()
			_drop_fob()
		return


	if squad_click() and m.squad != null and is_instance_valid(m.squad) and not Input.is_key_pressed(KEY_ALT):
		_pick_squad_of(m, additive)
		return


	var whole: Squad = null
	if squads_on and old_pick and m.squad != null and is_instance_valid(m.squad)\
	and m.squad.formed and not Input.is_key_pressed(KEY_ALT):
		whole = m.squad
	if additive:
		if selected_men.has(m):
			if whole != null:
				for o in whole.members:
					selected_men.erase(o)
				for v in whole.hulls:
					selected_vehicles.erase(v)
			else:
				selected_men.erase(m)
		else:
			if whole != null:
				_hold_squad(whole, true)
			else:
				selected_men.append(m)
			_say(RadioChatter.Act.SELECT)
	else:
		selected_vehicles.clear()
		selected_men = [m]
		if whole != null:
			_hold_squad(whole, true)
		_say(RadioChatter.Act.SELECT)
	_follow_selection()


func _box_select(a: Vector2, b: Vector2, additive: bool) -> void :
	squad_held = false
	if not additive:
		_drop_fob()
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var r: = Rect2(a, Vector2.ZERO).expand(b)
	if not additive:
		selected_men.clear()
		selected_vehicles.clear()
		_held_with.clear()
	var had: = selected_men.size() + selected_vehicles.size()
	for m in my_men():
		if _aboard_aircraft(m) or not _on_this_storey(m):
			continue
		var p: Vector3 = m.body.global_position + Vector3.UP * 0.9
		if cam.is_position_behind(p):
			continue
		if r.has_point(cam.unproject_position(p)) and not selected_men.has(m):
			selected_men.append(m)



	for v: Vehicle in my_vehicles():
		var p: Vector3 = v.global_position + Vector3.UP * 1.2
		if cam.is_position_behind(p):
			continue
		if r.has_point(cam.unproject_position(p)) and not selected_vehicles.has(v):
			selected_vehicles.append(v)


	if squads_on and not old_pick and not Input.is_key_pressed(KEY_ALT):
		for v in selected_vehicles.duplicate():
			var msq: Squad = MECH_SQUAD.squad_of_carrier(game, v, team)
			if msq != null:
				_hold_squad(msq, true)










	if old_pick:
		_expand_to_squads()
	elif squad_click() and not Input.is_key_pressed(KEY_ALT):

		_box_to_squads()
	if selected_men.size() + selected_vehicles.size() > had:
		_say(RadioChatter.Act.SELECT)
	_follow_selection()


func _select_squad_of(m, additive: bool) -> void :



	if squads_on and not old_pick and m.squad != null and is_instance_valid(m.squad)\
	and m.squad.formed:
		return


	squad_held = false
	if not additive:
		selected_men.clear()
	for other in m.squad.alive():
		if not selected_men.has(other) and not _aboard_aircraft(other):
			selected_men.append(other)




	_say(RadioChatter.Act.SELECT)
	_follow_selection()






static var squads_on: = not UserArgs.args.has("--nosquads")

const SQUAD_TAP_MS: = 380
var _squad_tap: = {}








static var old_pick: = UserArgs.args.has("--oldsquadpick")





static var man_click: = UserArgs.args.has("--manclick")


func squad_click() -> bool:
	return UNIT_MARKS.on and not man_click and not old_pick







static var hull_squad_click: = not UserArgs.args.has("--oldhullclick")


func hull_holds_squad() -> bool:
	return squad_click() and hull_squad_click




func squad_for_hull_click(veh, alt: bool) -> Squad:
	if not squads_on or alt or veh == null or not is_instance_valid(veh):
		return null
	var sq: Squad = SQUAD_BOOK.squad_of_hull(game, veh) if (old_pick or hull_holds_squad()) else null
	if sq == null:
		sq = MECH_SQUAD.squad_of_carrier(game, veh, team)
	if sq == null or sq.team != team or (SQUAD_NUMBERS.on and not _mine(sq)):
		return null
	return sq




func _pick_squad_of(m, additive: bool) -> void :
	var sq: Squad = m.squad
	if squads_on and sq.formed:
		if additive and held_squads().has(sq):
			for o in sq.alive():
				selected_men.erase(o)
			for v in sq.hulls:
				selected_vehicles.erase(v)
			_held_with.erase(sq)
			_follow_selection()
			return
		select_squad(sq, false, additive)
		return

	var men: Array = []
	for o in sq.alive():
		if not _aboard_aircraft(o) and _on_this_storey(o):
			men.append(o)
	var all_held: = not men.is_empty()
	for o in men:
		if not selected_men.has(o):
			all_held = false
	squad_held = false
	if additive and all_held:
		for o in men:
			selected_men.erase(o)
	else:
		if not additive:
			selected_men.clear()
			selected_vehicles.clear()
			_held_with.clear()
		for o in men:
			if not selected_men.has(o):
				selected_men.append(o)
		_say(RadioChatter.Act.SELECT)
	_follow_selection()




func _pick_mark(e: Dictionary, additive: bool) -> void :
	if not bool(e.get("mine", false)):
		return
	var sq = e.get("sq")
	var v = e.get("hull")
	if sq != null and is_instance_valid(sq):
		var men: Array = (sq as Squad).alive()
		if men.is_empty():
			return
		if not additive:
			_drop_fob()
			_held_with.clear()
		_pick_squad_of(men[0], additive)
	elif v != null and is_instance_valid(v):
		if additive and selected_vehicles.has(v):
			selected_vehicles.erase(v)
			_follow_selection()
			return
		hold_units([], [v], additive)

		if not additive and hull_holds_squad():
			var hsq: Squad = squad_for_hull_click(v, Input.is_key_pressed(KEY_ALT))
			if hsq != null and not hsq.alive().is_empty():
				_hold_squad(hsq, true)
				_follow_selection()




func _pick_kind(e: Dictionary, additive: bool) -> bool:
	if _unit_marks == null:
		return false
	var list: Array = _unit_marks.same_kind(e)
	if list.size() < 2:
		return false
	var squads: Array = []
	var hulls: Array = []
	for k in list:
		if k.get("sq") != null and is_instance_valid(k.sq):
			squads.append(k.sq)
		elif k.get("hull") != null and is_instance_valid(k.hull):
			hulls.append(k.hull)
	hold_units(squads, hulls, additive)
	return true





func hold_units(squads: Array, hulls: Array, additive: bool, look: = -1) -> void :
	squad_held = false
	build_mode = false
	_drop_fob()
	if not additive:
		selected_men.clear()
		selected_vehicles.clear()
		_held_with.clear()
	var spots: Array = []
	for s in squads:
		if s == null or not is_instance_valid(s) or not (s is Squad) or not _mine(s):
			continue
		var sq: Squad = s
		if squads_on and sq.formed:
			_hold_squad(sq, true)
		else:
			for o in sq.alive():
				if not _aboard_aircraft(o) and not selected_men.has(o):
					selected_men.append(o)
		var L = sq.leader
		spots.append(L.body.global_position if L != null and is_instance_valid(L) and L.body != null
			else sq.centre())
	for v in hulls:
		if v == null or not is_instance_valid(v) or v.dead or not _mine(v):
			continue
		if not selected_vehicles.has(v):
			selected_vehicles.append(v)
		spots.append((v as Node3D).global_position)
	if spots.is_empty():
		return
	_say(RadioChatter.Act.SELECT)
	_follow_selection()
	if look >= 0 and game != null and game.has_method("look_at_ground"):
		game.look_at_ground(spots[look % spots.size()])



func _box_to_squads() -> void :
	var seen: = {}
	for m in selected_men.duplicate():
		if not is_instance_valid(m) or m.squad == null or not is_instance_valid(m.squad):
			continue
		var sq: Squad = m.squad
		if seen.has(sq):
			continue
		seen[sq] = true
		if squads_on and sq.formed:
			_hold_squad(sq, true)
		else:
			for o in sq.alive():
				if not _aboard_aircraft(o) and _on_this_storey(o) and not selected_men.has(o):
					selected_men.append(o)




var _held_with: = {}


var net_held = null






func held_squads() -> Array:
	var out: Array = []
	if not squads_on:
		return out
	if net_held is Array:
		for sq in net_held:
			if _our_squad(sq) and not out.has(sq):
				out.append(sq)
		return out
	if old_pick:
		for m in selected_men:
			if is_instance_valid(m) and m.squad != null and is_instance_valid(m.squad)\
			and m.squad.formed and m.squad.team == team and not out.has(m.squad):
				out.append(m.squad)
		return out
	var held: = {}
	for m in selected_men:
		if is_instance_valid(m):
			held[m] = true
	for sq in _held_with:
		if not _ours_formed(sq) or out.has(sq):
			continue
		var live: Array = sq.alive()
		var whole: = false
		for m in _held_with[sq]:


			if not is_instance_valid(m) or m.squad != sq or not live.has(m)\
			or _aboard_aircraft(m):
				continue
			if not held.has(m):
				whole = false
				break
			whole = true
		if whole:
			out.append(sq)
	var asked: = {}
	for m in selected_men:
		if not is_instance_valid(m) or m.squad == null or asked.has(m.squad):
			continue
		asked[m.squad] = true
		if not _ours_formed(m.squad) or out.has(m.squad):
			continue
		var live: Array = m.squad.alive()
		var all: = not live.is_empty()
		for o in live:
			if not held.has(o) and not _aboard_aircraft(o):
				all = false
				break
		if all:
			out.append(m.squad)
	return out


func _our_squad(sq) -> bool:
	return _ours_formed(sq) and not sq.alive().is_empty()


func _ours_formed(sq) -> bool:
	return is_instance_valid(sq) and sq is Squad and sq.formed and sq.team == team




func _hold_squad(sq: Squad, additive: bool) -> void :
	if not additive:
		selected_men.clear()
		selected_vehicles.clear()
		_held_with.clear()
	var men_in: Array = []
	for m in sq.alive():
		if _aboard_aircraft(m):
			continue
		men_in.append(m)
		if not selected_men.has(m):
			selected_men.append(m)
	_held_with[sq] = men_in
	for v in sq.hulls:
		if is_instance_valid(v) and not v.dead and not selected_vehicles.has(v):
			selected_vehicles.append(v)




func select_squad(sq: Squad, look: = false, additive: = false) -> void :
	if sq == null or not is_instance_valid(sq):
		return


	if SQUAD_NUMBERS.on and not _mine(sq):
		return
	squad_held = false
	build_mode = false
	_drop_fob()
	_hold_squad(sq, additive)
	_say(RadioChatter.Act.SELECT)
	_follow_selection()
	if look and game != null and game.has_method("look_at_ground"):
		var L = sq.leader
		var at: Vector3 = L.body.global_position if L != null and is_instance_valid(L)\
		and L.body != null else sq.centre()
		game.look_at_ground(at)





func select_squads(sqs: Array, look: Squad = null, additive: = false) -> void :
	var held_one: = false
	for sq in sqs:
		if sq == null or not is_instance_valid(sq) or not (sq is Squad) or not _mine(sq):
			continue
		if not held_one:
			squad_held = false
			build_mode = false
			_drop_fob()
		_hold_squad(sq, additive or held_one)
		held_one = true
	if not held_one:
		return
	_say(RadioChatter.Act.SELECT)
	_follow_selection()
	if look != null and is_instance_valid(look) and game != null and game.has_method("look_at_ground"):
		var L = look.leader
		var at: Vector3 = L.body.global_position if L != null and is_instance_valid(L)\
		and L.body != null else look.centre()
		game.look_at_ground(at)






func create_squad() -> bool:
	if not squads_on:
		return false
	_prune_selection()
	if selected_men.is_empty():

		if HULL_GROUPS.on and UNIT_MARKS.on and not selected_vehicles.is_empty():
			var taken: Array = []
			for s in SQUAD_NUMBERS.squads_of(game, team, SQUAD_NUMBERS.list_force(team, force)):
				taken.append(int(s.callsign))
			var free: = HULL_GROUPS.free_number(taken)
			if HULL_GROUPS.assign(free, selected_vehicles):
				_say(RadioChatter.Act.SELECT)
				if _unit_roster != null:
					_unit_roster.set("_t", 0.0)
				return true
		return false


	if CONTROL_GROUPS.active() and UNIT_MARKS.on and not old_pick and CONTROL_GROUPS.joins(self):
		if Net.puppet():
			return _net_send("create_squad", [])
		return CONTROL_GROUPS.join_held(self)
	if not old_pick and _one_squad_held():
		return false
	if Net.puppet():
		return _net_send("create_squad", [])
	var made: Array = SQUAD_BOOK.form_all(game, team, selected_men, selected_vehicles)
	if made.is_empty():
		return false
	selected_men.clear()
	selected_vehicles.clear()
	_held_with.clear()
	for sq in made:
		_hold_squad(sq, true)
	_say(RadioChatter.Act.SELECT)
	if PlayLog.on:
		for sq in made:
			PlayLog.note("SQUAD", "made squad %d of %d men, %d hulls" % [sq.callsign, 
				sq.alive().size(), sq.hulls.size()])
	return true



func _one_squad_held() -> bool:
	var sqs: = held_squads()
	if sqs.size() != 1:
		return false
	for m in selected_men:
		if is_instance_valid(m) and m.squad != sqs[0]:
			return false
	return true






func assign_group(n: int) -> bool:
	if not squads_on or n < 1 or n > SQUAD_BOOK.NUMBERS:
		return false
	_prune_selection()
	if selected_men.is_empty() and selected_vehicles.is_empty():
		return false



	if CONTROL_GROUPS.active() and UNIT_MARKS.on:
		var cg: int = CONTROL_GROUPS.take(self, n)
		if cg != CONTROL_GROUPS.ONE_SQUAD:
			return cg == CONTROL_GROUPS.MADE



	if HULL_GROUPS.on and UNIT_MARKS.on and selected_men.is_empty():
		if not HULL_GROUPS.assign(n, selected_vehicles):
			return false
		_say(RadioChatter.Act.SELECT)
		if PlayLog.on:
			PlayLog.note("SQUAD", "vehicle group %d now %d hulls" % [n, HULL_GROUPS.of_number(n).size()])
		if _unit_roster != null:
			_unit_roster.set("_t", 0.0)
		return true
	if Net.puppet():
		return _net_send("assign_group", [n])
	var sq: = SQUAD_BOOK.assign(game, team, n, selected_men, selected_vehicles, held_squads())
	if sq == null:
		return false
	_group_on_map(n, sq)
	var left: = 0
	for m in selected_men:
		if is_instance_valid(m) and m.squad != sq:
			left += 1
	_hold_squad(sq, false)
	_say(RadioChatter.Act.SELECT)
	if PlayLog.on:
		PlayLog.note("SQUAD", "squad %d now %d men, %d hulls%s" % [sq.callsign, 
			sq.alive().size(), sq.hulls.size(), 
			", full: %d held left out" % left if left > 0 else ""])
	return true





func _group_on_map(n: int, sq: Squad) -> void :
	var c = game.get("campaign")
	if c == null or not CampaignGroups.sync_on or not OneMapFront.on or c.war == null:
		return
	var ids: Array = []
	for m in sq.alive():
		var b = m.body
		if b != null and is_instance_valid(b) and b.has_meta(&"campaign_unit"):
			var id: = int(b.get_meta(&"campaign_unit"))
			if not ids.has(id):
				ids.append(id)
	for v in sq.hulls:
		if is_instance_valid(v) and v.has_meta(&"campaign_unit"):
			var id2: = int(v.get_meta(&"campaign_unit"))
			if not ids.has(id2):
				ids.append(id2)
	if not ids.is_empty():
		c.submit("group", {"num": n, "units": ids, "from_battle": true})








func dismount_squad(sq: Squad) -> bool:
	if sq == null or not is_instance_valid(sq) or sq.team != team:
		return false
	if Net.puppet():
		return _net_send("dismount_squad", [sq])
	var any: = false
	for v in sq.hulls:
		if is_instance_valid(v) and not v.dead and v.bay != null and (v.bay.aboard() > 0 or v.bay.has_claims()):


			if sq.drill != null and sq.drill.has_method("dismount_now"):
				sq.drill.dismount_now(v, _threat_toward(v.global_position, v.team))
			else:
				v.bay.release_claims()
				v.bay.unload(_threat_toward(v.global_position, v.team))
			any = true


	if TroopBay.carrier_of_squad(sq) != null:
		for sat: Vehicle in TroopBay.carriers_of_squad(sq):
			if not (sq.hulls as Array).has(sat):
				sat.bay.release_claims()
				sat.bay.unload(_threat_toward(sat.global_position, sat.team))
				any = true
	if any:
		_say(RadioChatter.Act.MOVE)
	return any


func mount_squad(sq: Squad) -> bool:
	if sq == null or not is_instance_valid(sq) or sq.team != team:
		return false
	if Net.puppet():
		return _net_send("mount_squad", [sq])

	DIRECT.set_squad(sq, false)

	if sq.drill != null and sq.drill.has_method("mount_up") and sq.drill.mount_up():
		_say(RadioChatter.Act.MOVE)
		return true
	var took: = 0
	for m in sq.alive():
		if m.body == null or m.body.carrier != null or m.body.dead or m.body.downed:
			continue
		for v in sq.hulls:
			if is_instance_valid(v) and not v.dead and not v.tracks_dead and v.bay != null\
			and v.heli == null and v.bay.can_take() and v.bay.order_aboard(m.body, true, mount_yields_on):


				took += 1
				break
	if took > 0:
		_say(RadioChatter.Act.MOVE)
	return took > 0






func detach_hull(v) -> bool:
	if v == null or not is_instance_valid(v) or not (v is Vehicle) or v.team != team or not SQUAD_HULLS.detach_on:
		return false
	if Net.puppet():
		selected_vehicles.erase(v)
		return _net_send("detach_hull", [v])
	return SQUAD_HULLS.detach(self, v)


func disband_squad(sq: Squad) -> bool:
	if sq == null or not is_instance_valid(sq) or sq.team != team or not sq.formed:
		return false
	if Net.puppet():
		return _net_send("disband_squad", [sq])
	var n: = sq.callsign
	var men: = sq.alive().size()
	SQUAD_BOOK.disband(game, sq)
	_held_with.erase(sq)
	if PlayLog.on:
		PlayLog.note("SQUAD", "disbanded squad %d: %d men" % [n, men])
	return true



func make_leader(m) -> bool:
	if m == null or not is_instance_valid(m) or not (m is SoldierBrain)\
	or m.squad == null or not m.squad.formed or m.body.team != team:
		return false
	if Net.puppet():
		return _net_send("make_leader", [m])
	return m.squad.make_leader(m)



func set_formation(sq: Squad, shape: int) -> bool:
	if sq == null or not is_instance_valid(sq) or sq.team != team or not sq.formed\
	or shape < 0 or shape >= SQUAD_FORMATION.NAME.size():
		return false
	if Net.puppet():
		return _net_send("set_formation", [sq, shape])
	sq.formation = shape
	return true







func set_assault_play(sq: Squad, i: int) -> bool:
	if sq == null or not is_instance_valid(sq) or sq.team != team or not ASSAULT_PLAY.on\
	or i < 0 or i >= ASSAULT_PLAY.NAME.size():
		return false
	if Net.puppet():
		if sq.assault == null:
			sq.assault = ASSAULT_PLAY.new(sq)
		sq.assault.pick = i
		sq.assault.picked = true
		sq.assault.pick_hold_ms = Time.get_ticks_msec() + 1500

		if default_moves_on and i == ASSAULT_PLAY.Play.DEFAULT:
			if sq.formed and sq.standing == STANDING.Kind.ATTACK and STANDING.on:
				sq.standing = STANDING.Kind.MOVE
				sq.standing_until = Time.get_ticks_msec() + 1500
		elif sq.formed and sq.standing == STANDING.Kind.MOVE and STANDING.on and STANDING.allowed(STANDING.Kind.ATTACK, team):
			sq.standing = STANDING.Kind.ATTACK
			sq.standing_until = Time.get_ticks_msec() + 1500
		return _net_send("set_assault_play", [sq, i])
	sq.set_play(i)





















	if default_moves_on and i == ASSAULT_PLAY.Play.DEFAULT:
		if sq.formed and sq.standing == STANDING.Kind.ATTACK:
			set_standing(sq, STANDING.Kind.MOVE)
	elif sq.formed and sq.standing == STANDING.Kind.MOVE:
		set_standing(sq, STANDING.Kind.ATTACK)
	return true




static var default_moves_on: bool = not UserArgs.args.has("--oldplaystanding")







func set_standing(sq: Squad, k: int) -> bool:
	if sq == null or not is_instance_valid(sq) or sq.team != team or not sq.formed\
	or not STANDING.on or not STANDING.allowed(k, team):
		return false


	var was_direct: bool = sq.standing == STANDING.Kind.DIRECT
	if Net.puppet():
		sq.standing = k
		sq.standing_until = Time.get_ticks_msec() + 1500
		if was_direct or k == STANDING.Kind.DIRECT:
			_stand_ins_direct(sq.alive(), k == STANDING.Kind.DIRECT)
		return _net_send("set_standing", [sq, k])
	if k == STANDING.Kind.DIRECT:
		DIRECT.set_squad(sq, true)
		return true
	if was_direct:
		DIRECT.set_squad(sq, false)
	sq.standing = k
	return true






func set_ammo_orders(x, which: int, value: int) -> bool:
	if x is SoldierBrain:
		x = x.body
	if x == null or not is_instance_valid(x) or not AMMO_ORDERS.on\
	or not (x is Squad or x is Soldier or x is Vehicle) or int(x.team) != team\
	or (which != 0 and which != 1) or (value != 0 and value != 1):
		return false
	var auto: int = value if which == 0 else AMMO_ORDERS.KEEP
	var save: int = value if which == 1 else AMMO_ORDERS.KEEP
	if x is Squad:
		AMMO_ORDERS.set_squad(x, auto, save)
	elif x is Soldier:
		AMMO_ORDERS.set_men([x], auto, save)
	else:
		AMMO_ORDERS.set_hull(x, auto, save)
	if Net.puppet():
		AMMO_ORDERS.hold(x)
		return _net_send("set_ammo_orders", [x, which, value])
	return true



func cycle_standing(sq: Squad) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false


	if CommandLayout.on:

		return set_standing(sq, STANDING.Kind.MOVE if sq.standing == STANDING.Kind.ATTACK else STANDING.Kind.ATTACK)
	return set_standing(sq, STANDING.next(sq.standing, team))





func _standing_secure_men() -> Array:
	var f: = Engine.get_process_frames()
	if f == _stand_frame:
		return _stand_men
	_stand_frame = f
	_stand_men = []
	if not STANDING.on or _placing != Placing.NONE or spectating or build_mode\
	or selected_men.is_empty():
		return _stand_men
	var sqs: = held_squads()
	if not STANDING.any(sqs, team):
		return _stand_men
	var held: = {}
	for m in selected_men:
		held[m] = true
	for sq in sqs:
		if sq.standing != STANDING.Kind.SECURE and sq.standing != STANDING.Kind.AMBUSH:
			continue
		if not STANDING.allowed(sq.standing, team):
			continue
		for m in sq.alive():
			if held.has(m):
				_stand_men.append(m)
	return _stand_men




func _secure_cap() -> int:
	if _placing == Placing.NONE:
		return _standing_secure_men().size()
	return selected_men.size()





func _standing_press_on(to: Vector3) -> bool:
	if to == Vector3.INF or build_mode or _standing_secure_men().is_empty():
		return false
	_sec_press = get_viewport().get_mouse_position()
	_sec_from = to
	_sec_drag = false
	_standing_pressed = true
	return true




func _standing_release() -> void :
	var dragged: = _sec_drag
	var at: = _sec_from if dragged else _ground_under_mouse()
	if at == Vector3.INF:
		at = _sec_from
	_standing_pressed = false
	_sec_press = Vector2.INF
	_sec_drag = false
	if at == Vector3.INF:
		return
	_standing_dragged = dragged
	_order_men_to(at)
	_order_vehicles_to(at)
	_say(standing_said)
	_standing_dragged = false



func _standing_cancel() -> void :
	_standing_pressed = false
	_sec_press = Vector2.INF
	_sec_drag = false




var standing_said: int = RadioChatter.Act.MOVE





func _squad_key(e: InputEventKey) -> bool:
	if not squads_on or game == null:
		return false
	if e.keycode == KEY_S and e.shift_pressed and not (e.ctrl_pressed or e.meta_pressed):
		create_squad()
		return true


	if e.keycode == KEY_DELETE and not old_pick:
		var sqs: = held_squads()
		if sqs.is_empty():

			if HULL_GROUPS.on and selected_men.is_empty() and not selected_vehicles.is_empty():
				var grouped: = false
				for v in selected_vehicles:
					if HULL_GROUPS.number_of(v) > 0:
						grouped = true
				if grouped:
					HULL_GROUPS.leave(selected_vehicles)
					if _unit_roster != null:
						_unit_roster.set("_t", 0.0)
					return true
			return false
		for sq in sqs:
			disband_squad(sq)
		return true

	if (e.keycode < KEY_1 or e.keycode > KEY_9) and e.keycode != KEY_0:
		return false
	var n: int = 10 if e.keycode == KEY_0 else e.keycode - KEY_1 + 1
	if e.ctrl_pressed or e.meta_pressed:
		assign_group(n)
		return true


	if CONTROL_GROUPS.active() and UNIT_MARKS.on and CONTROL_GROUPS.press(self, n, e.shift_pressed):
		return true

	var sq: = SQUAD_NUMBERS.of_number(game, team, n, SQUAD_NUMBERS.list_force(team, force))
	if HULL_GROUPS.on and UNIT_MARKS.on:


		var group: Array = HULL_GROUPS.of_number(n)
		if not group.is_empty():
			var t_now: = Time.get_ticks_msec()
			var twice: = t_now - int(_squad_tap.get(n, -100000)) < SQUAD_TAP_MS
			_squad_tap[n] = t_now
			hold_units([], group, e.shift_pressed, 0 if twice else -1)
			return true
	if sq == null:





		return game.locked
	var now: = Time.get_ticks_msec()
	var again: = now - int(_squad_tap.get(n, -100000)) < SQUAD_TAP_MS
	_squad_tap[n] = now
	select_squad(sq, again, e.shift_pressed)
	return true





func _expand_to_squads() -> void :
	if not squads_on or Input.is_key_pressed(KEY_ALT):
		return
	var seen: = {}
	for m in selected_men.duplicate():
		if not is_instance_valid(m) or m.squad == null or not is_instance_valid(m.squad):
			continue
		var sq: Squad = m.squad
		if not sq.formed or seen.has(sq):
			continue
		seen[sq] = true
		_hold_squad(sq, true)
	for v in selected_vehicles.duplicate():
		var hsq: = SQUAD_BOOK.squad_of_hull(game, v)
		if hsq != null and hsq.team == team and not seen.has(hsq):
			seen[hsq] = true
			_hold_squad(hsq, true)









func _pend(men: Array, hulls: Array, at: Vector3) -> void :
	if not net_pending_on or at == Vector3.INF:
		return
	var now: = Time.get_ticks_msec()
	var to: = Vector3(at.x, 0.0, at.z)
	for m in men:
		if is_instance_valid(m) and m.body != null:
			_pend_men[m] = [to, now, _man_line_end(m)]
	for v in hulls:
		if is_instance_valid(v) and not v.dead:
			_pend_hulls[v] = [to, now, v.order_point() if v.has_orders() else Vector3.INF]



func _man_line_end(m) -> Vector3:
	return m.order_at if m.has_order() else squad_end_of(m)




func _pend_at(book: Dictionary, k, now_end: Vector3) -> Vector3:
	if book.is_empty() or not book.has(k):
		return Vector3.INF
	var e: Array = book[k]
	var was: Vector3 = e[2]
	var answered: = now_end != was and not (now_end != Vector3.INF and was != Vector3.INF\
	and Vector2(now_end.x - was.x, now_end.z - was.z).length() < 0.5)
	if answered or Time.get_ticks_msec() - int(e[1]) > PEND_MS or not is_instance_valid(k):
		book.erase(k)
		return Vector3.INF
	return e[0]


static func squad_end_of(m) -> Vector3:
	if m == null or not is_instance_valid(m) or m.has_order():
		return Vector3.INF
	if m.net_stub:
		return m.net_end
	var sq: Squad = m.squad
	if sq == null or not is_instance_valid(sq) or not sq.formed or sq.drill == null\
	or sq.drill.firm or sq.cmd != Squad.Cmd.MOVE:
		return Vector3.INF
	return sq.drill.end_spot(m)





func _order_squads_to(at: Vector3, face: Vector3, skip: Array = []) -> Array:
	var moved: Array = []


	if _order_below(at) or _order_in_channel(at):
		return moved
	for e in _squad_points(at, face, skip):
		var sq: Squad = e[0]
		sq.order_move(e[1], face)
		for m in sq.alive():
			moved.append(m)
	return moved






func _squad_points(at: Vector3, face: Vector3, skip: Array = []) -> Array:
	var out: Array = []
	var sqs: = held_squads()

	for sq in skip:
		sqs.erase(sq)

	for sq in sqs.duplicate():
		if sq.standing == STANDING.Kind.DIRECT:
			sqs.erase(sq)
	if sqs.is_empty():
		return out
	var to: = _storey_target(at)




	if BlockRoute.block_at(game, to) != null:
		return out
	var c: = Vector3.ZERO
	for sq in sqs:
		c += sq.centre()
	c /= float(sqs.size())
	var ahead: = Vector3(to.x - c.x, 0.0, to.z - c.z)
	if face.length_squared() > 0.0001:
		ahead = Vector3(face.x, 0.0, face.z)
	ahead = ahead.normalized() if ahead.length_squared() > 0.0001 else Vector3.FORWARD
	var across: = Vector3( - ahead.z, 0.0, ahead.x)

	sqs.sort_custom( func(a, b) -> bool:
		return across.dot(a.centre() - c) < across.dot(b.centre() - c))
	var n: = sqs.size()



	var parl_up = ParlRoute.floor_of(game, to) if n > 1 else null
	var pts: Array[Vector3] = []
	for i in n:
		var sq: Squad = sqs[i]
		var p: = to + across * ((float(i) - float(n - 1) * 0.5) * 16.0)
		p.y = to.y
		if parl_up != null:
			p = ParlRoute.floor_spot(parl_up, to, p, pts)
			pts.append(p)
		elif n > 1:
			p = _standable(p, to)
		out.append([sq, p])
	return out






func _ghost_men_plan(at: Vector3, face: Vector3) -> Array:
	var out: Array = []
	var in_squad: = {}
	for e in _squad_points(at, face):
		var sq: Squad = e[0]
		var p: Vector3 = e[1]
		if sq.drill == null:
			continue
		var f: = Vector3(face.x, 0.0, face.z)
		var L = sq.leader
		if f.length_squared() < 0.0001 and L != null and is_instance_valid(L) and L.body != null:
			f = Vector3(p.x - L.body.global_position.x, 0.0, p.z - L.body.global_position.z)
		f = f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD
		var plan: Dictionary = sq.drill.plan_at(p, f)
		for m in plan:
			var pe: Array = plan[m]
			var slot: CoverPoint = pe[1]
			out.append([m, slot, slot.position if slot != null else pe[0], f])
			in_squad[m] = true
	if in_squad.is_empty():
		return _men_plan(at, selected_men, face)
	var rest: Array = []
	for m in selected_men:
		if not in_squad.has(m):
			rest.append(m)
	out.append_array(_men_plan(at, rest, face))
	return out





func _follow_selection() -> void :
	if selected_men.is_empty():
		return
	var mine: = my_squads()
	var i: = mine.find(selected_men[0].squad)
	if i >= 0:
		selected = i







func _camera_follow_target() -> Node3D:
	_prune_selection()
	for m in selected_men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
			return m.body
	for v in selected_vehicles:
		if is_instance_valid(v):
			return v
	return null






func _prune_selection() -> void :
	var live: Array = []
	for m in selected_men:
		if is_instance_valid(m) and not m.body.dead and not m.body.downed\
		and not m.body.surrendered and not _aboard_aircraft(m):
			live.append(m)
		elif not _held_with.is_empty():


			for sq in _held_with:
				(_held_with[sq] as Array).erase(m)
	selected_men = live
	var hulls: Array = []
	for v in selected_vehicles:
		if is_instance_valid(v) and not v.dead:
			hulls.append(v)
	selected_vehicles = hulls





















func set_digger_auto(v: Vehicle, on: int) -> bool:
	if v == null or not is_instance_valid(v) or v.team != team or v.digger_rig == null or not DiggerWork.auto_on\
	or (on != 0 and on != 1):
		return false
	if Net.puppet():
		DiggerWork.set_auto(v, on == 1, true)
		return _net_send("set_digger_auto", [v, on])
	DiggerWork.set_auto(v, on == 1)
	PlayLog.note("DIGGER", "%s AUTO BUILD %s" % [v.name, "ON" if on == 1 else "OFF"])
	return true


func land_hull(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or v.team != team or v.heli == null:
		return false
	if Net.puppet():
		return _net_send("land_hull", [v])
	HeliLand.send(v, game)
	return true







func order_way_back(pts: PackedVector3Array, mode: int) -> void :
	_prune_selection()
	if selected_vehicles.is_empty() or not WAY_BACK.on or mode < 0 or mode > 2:
		return
	if Net.puppet():
		_net_send("order_way_back", [pts, mode])
		return
	stamp_his(selected_vehicles)
	var hulls: Array = []
	var his_now: = Time.get_ticks_msec()
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead or v.heli != null:
			continue
		if squads_on:
			var hsq: = SQUAD_BOOK.squad_of_hull(game, v)
			if hsq != null and hsq.drill != null:
				hsq.drill.hull_alone[v.get_instance_id()] = true
		v.set_meta(&"his_alone_ms", his_now)
		_claim(v)
		hulls.append(v)
	var n: int = WAY_BACK.order(hulls, pts, mode)
	if n <= 0:
		return
	if NetCommand.order_force < 0 and game.audio != null and game.audio.vehicles != null:
		game.audio.vehicles.ordered(hulls)
	PlayLog.note("ORDER", "WAY BACK %s  %d HULL%s" % [WAY_BACK.MODE_NAME[mode], n, "" if n == 1 else "S"])


func order_held_to(at: Vector3) -> void :
	_prune_selection()
	if not selected_men.is_empty():
		_order_men_to(at)
	if not selected_vehicles.is_empty():
		_order_vehicles_to(at)


func _order_vehicles_to(at: Vector3, face: = Vector3.ZERO) -> void :
	_prune_selection()
	if go_codes != null and go_codes.take("_order_vehicles_to", [at, face]):
		return
	if at == Vector3.INF or selected_vehicles.is_empty():
		return


	if NetCommand.order_force < 0 and game.audio != null and game.audio.vehicles != null:
		game.audio.vehicles.ordered(selected_vehicles)
	face = Vector3(face.x, 0.0, face.z)
	face = face.normalized() if face.is_finite() and face.length_squared() > 0.0001\
	else Vector3.ZERO
	if Net.puppet():
		_net_send("_order_vehicles_to", [at, face])
		_pend([], selected_vehicles, at)
		return
	stamp_his(selected_vehicles)
	var to: = Vector3(at.x, 0.0, at.z)

	var hulls: = selected_vehicles.duplicate()


	if squads_on:
		var sqs: = held_squads()
		for v in hulls.duplicate():
			var hsq: = SQUAD_BOOK.squad_of_hull(game, v)
			if hsq != null and sqs.has(hsq):
				hulls.erase(v)
			elif hsq != null and hsq.drill != null:


				hsq.drill.hull_alone[v.get_instance_id()] = true
		if hulls.is_empty():
			return


	var his_now: = Time.get_ticks_msec()
	for v in hulls:
		if is_instance_valid(v):
			v.set_meta(&"his_alone_ms", his_now)
	hulls.sort_custom( func(x, y):
		return x.global_position.distance_squared_to(to)\
		< y.global_position.distance_squared_to(to))
	for v in hulls:
		_claim(v)


		if v.can_face():
			v.face_dir = Vector3.INF







	if _on_river(to):
		var bt: = _held_bridge_tank(to, true)
		for v in hulls.duplicate():
			if v.bridger != null:
				hulls.erase(v)
		if bt != null:
			bt.bridger.order_lay(to)






	var pit: TankPit = null
	if game.has_method("pit_at"):
		pit = game.pit_at(to, team)
	if pit != null and not hulls.is_empty()\
	and (pit.vacant() or pit.occupant == hulls[0]):



		var into: = _pit_hull(pit, hulls)
		if into == null:
			PlayLog.note("REFUSED", "TANK PIT  WON'T FIT")
			return
		into.enter_pit(pit)
		var k: = 1
		for v in hulls:
			if v != into:
				v.order_to(_hull_spot(to, k))
				k += 1
		return

	if face != Vector3.ZERO:
		for e in _hull_plan(to, hulls, face):
			var v: Vehicle = e[0]

			var park: PackedVector3Array = WHEEL_PARK.path(v, e[1], face) if WHEEL_PARK.wants(v)\
			else PackedVector3Array()
			if not park.is_empty():
				v.order_along(park)
				WHEEL_PARK.laid += 1
			elif e[2] != Vector3.INF:
				v.order_via(e[2], e[1])
			else:
				v.order_to(e[1])
			if v.can_face():
				v.face_dir = face


		var air: = hulls.filter( func(v): return v.heli != null)
		for i in air.size():
			air[i].order_to(to if air.size() == 1 else _hull_spot(to, i))
		return

	for i in hulls.size():
		hulls[i].order_to(to if hulls.size() == 1 else _hull_spot(to, i))








func _claim(v) -> void :
	if Net.puppet():
		return
	if claim_hulls and v is Vehicle and is_instance_valid(v) and v.team == team:
		v.player = true





func _hull_spot(to: Vector3, i: int) -> Vector3:
	var ring: = i / 6
	var step: = i % 6
	var r: = VEHICLE_SPACING * float(ring + 1)
	var a: = TAU * float(step) / 6.0 + float(ring) * 0.5
	return to + Vector3(cos(a) * r, 0.0, sin(a) * r)






const HULL_ROW: = 6
const HULL_RANK: = 12.0












func _hull_plan(to: Vector3, hulls_in: Array, face: Vector3) -> Array:
	var out: Array = []
	var hulls: Array = []
	for v in hulls_in:
		if is_instance_valid(v) and not v.dead and v.heli == null:
			hulls.append(v)
	if hulls.is_empty():
		return out
	var c: = Vector3(to.x, 0.0, to.z)
	if hulls.size() == 1:
		out.append([hulls[0], _hull_ground(c, c, hulls[0]), Vector3.INF])
		return out
	var ahead: = Vector3(face.x, 0.0, face.z).normalized()
	var across: = Vector3( - ahead.z, 0.0, ahead.x)
	hulls.sort_custom( func(x, y):
		return x.global_position.dot(ahead) > y.global_position.dot(ahead))
	var rank: = 0
	var i: = 0
	while i < hulls.size():
		var row: = hulls.slice(i, mini(i + HULL_ROW, hulls.size()))
		row.sort_custom( func(x, y):
			return x.global_position.dot(across) < y.global_position.dot(across))
		for k in row.size():
			var lateral: = (float(k) - float(row.size() - 1) * 0.5) * VEHICLE_SPACING
			if rank % 2 == 1:
				lateral += VEHICLE_SPACING * 0.5
			var p: = c + across * lateral - ahead * (float(rank) * HULL_RANK)
			out.append([row[k], _hull_ground(p, c, row[k])])
		i += row.size()
		rank += 1
	for e in out:
		e.append(_hull_stage(e[0], e[1], out, ahead))
	return out





func _hull_ghost_turn(v: Vehicle, spot: Vector3, face: Vector3) -> Vector3:
	if v.can_face() and face != Vector3.ZERO:
		return face

	if face != Vector3.ZERO and WHEEL_PARK.wants(v) and not WHEEL_PARK.path(v, spot, face).is_empty():
		return Vector3(face.x, 0.0, face.z).normalized()
	return _wheel_arrival(v, spot)








func _wheel_arrival(v: Vehicle, spot: Vector3) -> Vector3:
	var flat: = Vector3(spot.x, 0.0, spot.z)
	var to: = Vector3(spot.x - v.global_position.x, 0.0, spot.z - v.global_position.z)
	var nose: = - v.global_transform.basis.z
	nose.y = 0.0
	var clear: bool = v._corridor_clear(v.global_position, flat)
	if to.length() > Vehicle.ARRIVE and nose.length_squared() > 0.001 and to.length() < v.reverse_reach\
	and nose.normalized().angle_to(to.normalized()) > Vehicle.REVERSE_ARC and clear:
		return nose.normalized()
	if clear or game == null or game.map == null or not v._on_grid(flat):
		return _hull_arrival(v, spot)
	var key: = "%d:%d:%d" % [v.get_instance_id(), roundi(spot.x * 0.5), roundi(spot.z * 0.5)]
	if _arrival_cache.has(key):
		return _arrival_cache[key]
	var f: = Engine.get_process_frames()
	if f != _arrival_frame:
		_arrival_frame = f
		_arrival_left = ARRIVAL_ROUTES_A_FRAME
	if _arrival_left <= 0:
		return _hull_arrival(v, spot)
	_arrival_left -= 1
	var way: = _hull_arrival(v, spot)
	var r: PackedVector3Array = game.map.find_vehicle_path(v.global_position, flat)
	if r.size() >= 1:




		var line: = PackedVector3Array([Vector3(v.global_position.x, 0.0, v.global_position.z)])
		line.append_array(r)
		var end: = line[line.size() - 1]
		var a: = line[0]
		var left: = ARRIVAL_CHORD
		for i in range(line.size() - 2, -1, -1):
			var seg: = Vector2(line[i].x - line[i + 1].x, line[i].z - line[i + 1].z).length()
			if seg >= left:
				a = line[i + 1] + (line[i] - line[i + 1]) * (left / maxf(seg, 0.001))
				break
			left -= seg
			a = line[i]
		var leg: = Vector3(end.x - a.x, 0.0, end.z - a.z)
		if leg.length_squared() > 1.0:
			way = leg.normalized()
	_arrival_cache[key] = way
	return way





const HULL_STAGE: = 11.0











func _hull_stage(v: Vehicle, spot: Vector3, plan: Array, ahead: Vector3) -> Vector3:
	if plan.size() < 2 or v.pit != null or v.factory_departing():
		return Vector3.INF
	var a: = Vector2(v.global_position.x, v.global_position.z)
	var b: = Vector2(spot.x, spot.z)
	var f: = Vector2(ahead.x, ahead.z)
	var r: = Vector2( - f.y, f.x)
	var mine: float = Vehicle.HULL[v.kind].x * 0.5
	var through: = false
	for e in plan:
		var o: Vehicle = e[0]
		if o == v:
			continue
		var c: = Vector2(e[1].x, e[1].z)
		var half: = Vector2(Vehicle.HULL[o.kind].z * 0.5 + mine + 0.4, 
			Vehicle.HULL[o.kind].x * 0.5 + mine + 0.4)
		if _seg_hits_box(Vector2((a - c).dot(f), (a - c).dot(r)), 
				Vector2((b - c).dot(f), (b - c).dot(r)), half):
			through = true
			break
	if not through:
		return Vector3.INF
	var side: = 1.0 if (a - b).dot(f) > HULL_STAGE * 0.5 else -1.0
	return _hull_ground(spot + ahead * side * HULL_STAGE, spot)




static func _seg_hits_box(p: Vector2, q: Vector2, half: Vector2) -> bool:
	var d: = q - p
	var t0: = 0.0
	var t1: = 1.0
	for k in 2:
		if absf(d[k]) < 1e-06:
			if absf(p[k]) > half[k]:
				return false
			continue
		var ta: = ( - half[k] - p[k]) / d[k]
		var tb: = (half[k] - p[k]) / d[k]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
		if t0 > t1:
			return false
	return true






func _hull_ground(p: Vector3, to: Vector3, hull = null) -> Vector3:
	var mp: TacticalMap = game.map if game != null else null
	if mp == null or not mp.covers(p) or not mp.is_vehicle_blocked(p):
		return p
	if DiggerTrees.drives_over(hull) and DiggerTrees.spot_ok(hull, p):
		return p
	var back: = Vector3(to.x - p.x, 0.0, to.z - p.z)
	var home: = back.normalized() if back.length_squared() > 0.01 else Vector3.FORWARD
	for r in [2.0, 4.0, 6.0]:
		for k in 8:
			var q: = p + home.rotated(Vector3.UP, TAU * float(k) / 8.0) * float(r)
			if mp.covers(q) and not mp.is_vehicle_blocked(q):
				return q
	return mp.nearest_free_vehicle(p)








static func stamp_his(things: Array) -> void :
	var now: = Time.get_ticks_msec()
	for o in things:
		if o != null and is_instance_valid(o):
			o.set_meta(&"his_ms", now)


















func _order_men_to(at: Vector3, face: = Vector3.ZERO, spots = null) -> void :
	_prune_selection()
	if go_codes != null and go_codes.take("_order_men_to", [at, face, spots]):
		return




	var riders: = {}
	if SquadDrill.till_told_on and not Net.puppet():
		for m in selected_men:
			var rv: = _ride_of(m)
			if rv != null:
				riders[m] = rv

	var lent: Array = BORROWED.among(selected_men)
	if not lent.is_empty():
		BORROWED.then_go(lent, at)
		var all_held: = selected_men
		selected_men = all_held.filter( func(m): return not lent.has(m))
		_order_men_to(at, face, spots)
		selected_men = all_held
		return
	if riders.is_empty():
		_order_men_now(at, face, spots)
		return
	var held: = selected_men
	selected_men = held.filter( func(m): return not riders.has(m))

	var named = net_held
	if riders_stay_on:
		net_held = _net_held_less(riders)
		riders_kept += 1
	_order_men_now(at, face, spots)
	net_held = named
	selected_men = held
	var hulls: Array = []
	for m in riders:
		var rv: Vehicle = riders[m]
		if not selected_vehicles.has(rv) and not hulls.has(rv):
			hulls.append(rv)
	if hulls.is_empty():
		return
	var keep: = selected_vehicles
	selected_vehicles = hulls
	_order_vehicles_to(at, face)
	selected_vehicles = keep















static var riders_stay_on: bool = not UserArgs.args.has("--oldridertold")

static var riders_kept: = 0

var _riders_off: = false



func _riders_held() -> Dictionary:
	var out: = {}
	if not SquadDrill.till_told_on or Net.puppet():
		return out
	for m in selected_men:
		var rv: = _ride_of(m)
		if rv != null:
			out[m] = rv
	return out




func _net_held_less(riders: Dictionary):
	if not (net_held is Array):
		return net_held
	var out: Array = []
	for sq in net_held:
		var has: = false
		if is_instance_valid(sq):
			for m in sq.members:
				if riders.has(m):
					has = true
					break
		if not has:
			out.append(sq)
	return out




func _ride_of(m) -> Vehicle:
	if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
		return null
	var v = m.body.carrier
	if v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead or v.heli != null\
	or v.bay == null or v.team != team or not v.bay.seated(m.body):
		return null
	if m.squad != null and is_instance_valid(m.squad) and (m.squad.hulls as Array).has(v):
		return null
	return v


func _order_men_now(at: Vector3, face: Vector3, spots) -> void :
	standing_said = RadioChatter.Act.MOVE
	if at == Vector3.INF or selected_men.is_empty():
		return


	var dm: Array = _direct_men_for_order()
	if Net.puppet():
		if not dm.is_empty():
			var w: Array = []
			for e in _direct_plan(at, face, dm):
				w.append([e[0], e[2]])
			_net_send("_order_direct", [at, face, w])
			_pend(selected_men, [], at)
			return




		if _any_defending(selected_men) and held_squads().is_empty():
			var plan: = _plan_for(at, face)
			var wire: Array = []
			for e in plan:
				wire.append([e[0], e[2]])
			_net_send("_order_plan", [at, wire])
		else:
			_net_send("_order_men_to", [at, face])
		_pend(selected_men, [], at)
		return

	if held_move_on and dm.is_empty() and _move_past_held(at):
		return
	stamp_his(selected_men)



	for t in held_recons():
		t.set_watch(face)




	var sqs: = held_squads()
	var taken: Array = []
	if STANDING.any(sqs, team):
		taken = STANDING.give(game, team, sqs, selected_men, at, _attack_point(at), 
			_secure_r, null if _standing_dragged else _secure_thing_under())
		for sq in taken:
			if sq.standing == STANDING.Kind.ATTACK:
				standing_said = RadioChatter.Act.ATTACK

	if not dm.is_empty():
		_send_direct(at, face, dm, spots)
	for sq in sqs:
		if sq.standing == STANDING.Kind.DIRECT and not taken.has(sq):
			taken.append(sq)


	var moved: = _order_squads_to(at, face, taken)
	for sq in taken:
		moved.append_array(sq.alive())
	moved.append_array(dm)

	var up_sqs: = _squads_up(at, sqs, taken)
	if moved.is_empty():
		_apply_plan(_plan_for(at, face))
		_sent_up_alone(up_sqs)
		return
	var rest: Array = []
	for m in selected_men:
		if not moved.has(m):
			rest.append(m)
	if not rest.is_empty():
		_apply_plan(_men_plan(at, rest, face))
	_sent_up_alone(up_sqs)












static var held_move_on: bool = not UserArgs.args.has("--oldheldmove")
static var held_moves: = 0


func _move_past_held(at: Vector3) -> bool:
	if game == null or game.get("arena") == null or game.arena == null:
		return false
	var b = game.arena.building_at(at, 0.5)
	if b == null or b.get("block") == null or b.fallen:
		return false
	var blk = b.block
	var kt: int = blk.layout.storey_of_y(at.y)
	var held: Array = []
	for e in game.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == team:
			continue
		if b.contains(e.global_position):
			var kk: int = blk.storey_of(e.global_position)
			if kk >= 0 and not held.has(kk):
				held.append(kk)
	if held.is_empty():
		return false
	var sqs: Array = []
	var passes: = false
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body)\
		or m.squad == null or not is_instance_valid(m.squad):
			continue
		if not sqs.has(m.squad):
			sqs.append(m.squad)
		var km: int = blk.storey_of(m.body.global_position) if b.contains(m.body.global_position) else -1
		for hk: int in held:
			if hk == kt:
				continue

			if (hk > mini(km, kt) and hk < maxi(km, kt)) or (km < 0 and hk < kt):
				passes = true
	if not passes or sqs.is_empty():
		return false
	var took: = false
	for sq in sqs:
		if _squad_attack(sq, b, true):
			took = true
	if took:
		held_moves += 1
		held.sort()
		var names: Array = []
		for hk: int in held:
			names.append(str(hk + 1))
		PlayLog.note("ORDER", "a move to storey %d of %s would pass the storeys that are held (%s): the block's assault instead" % [
			kt + 1, str(blk.name), ", ".join(names)])
	return took





func _squads_up(at: Vector3, sqs: Array, taken: Array) -> Array:
	var out: Array = []
	if sqs.is_empty() or game == null or BlockRoute.block_at(game, _storey_target(at)) == null:
		return out
	for sq in sqs:
		if sq != null and is_instance_valid(sq) and not taken.has(sq) and sq.standing != STANDING.Kind.DIRECT:
			out.append(sq)
	return out






func _sent_up_alone(up_sqs: Array) -> void :
	for sq in up_sqs:
		for m in sq.alive():
			if is_instance_valid(m) and selected_men.has(m) and m.has_order():
				sq.send_alone(m)





func _plan_for(at: Vector3, face: Vector3) -> Array:
	if not _ghost_plan.is_empty() and _ghost_at != Vector3.INF\
	and Vector2(_ghost_at.x - at.x, _ghost_at.z - at.z).length() < 0.35\
	and _ghost_face.is_equal_approx(face) and _ghost_sel == _selection_key()\
	and Time.get_ticks_msec() - _ghost_ms < 600:
		var ok: = true
		for e in _ghost_plan:
			var slot: CoverPoint = e[1]
			if not is_instance_valid(e[0]) or (slot != null and ( not slot.is_valid()
					or (slot.reserved_by != null and is_instance_valid(slot.reserved_by)
						and slot.reserved_by != e[0].body))):
				ok = false
				break
		if ok:
			return _ghost_plan
	return _men_plan(at, selected_men, face)



func _apply_plan(plan: Array) -> void :
	for e in plan:
		var m = e[0]
		if not is_instance_valid(m):
			continue
		var slot: CoverPoint = e[1]
		if slot != null:




			m.take_order(slot.position, slot, SoldierBrain.ORDER_COVER_RADIUS, true)
		else:
			m.take_order(e[2], null, SoldierBrain.ORDER_COVER_RADIUS, true)















func _parl_floor_plan(pl, to: Vector3, men: Array, f: Vector3) -> Array:
	var out: Array = []
	var taken: Array[Vector3] = []
	var k: = 0
	for m in men:
		var slot: CoverPoint = ParlRoute.floor_slot(pl, to, f, taken, m.body, 2.5)
		if slot != null:
			taken.append(slot.position)
			out.append([m, slot, slot.position, _slot_face(slot, f)])
			continue
		var p: = ParlRoute.floor_spot(pl, to, _open_spot(to, k), taken)
		k += 1
		taken.append(p)
		out.append([m, null, p, f])
	return out


func _men_plan(at: Vector3, men_in: Array, face: = Vector3.ZERO) -> Array:
	var out: Array = []
	if at == Vector3.INF or men_in.is_empty() or game == null:
		return out

	if _order_below(at):
		return _below_plan(at, men_in, face)
	var to: = _storey_target(at)
	var men: Array = []
	for m in men_in:
		if is_instance_valid(m) and m.body != null:
			men.append(m)
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(to)\
		< y.body.global_position.distance_squared_to(to))
	var f: = face
	if f.length_squared() < 0.01:
		f = _default_face(to, men)



	var parl_up = ParlRoute.floor_of(game, to)
	if parl_up != null:
		return _parl_floor_plan(parl_up, to, men, f)





	var bodies: Array = []
	for m in men:
		bodies.append(m.body)
	var up = BLOCK_TAKE.storey_slots(game, to, bodies)


	var roof_house = null
	if up == null:
		roof_house = _house_storey(to)
		if roof_house != null:
			up = _house_storey_slots(roof_house, to, bodies)
	var slots: Array = []
	if up != null:
		slots = up
	else:
		slots = _slots_near(to, men)


		if not _cover_at(to, slots):
			slots = []
	var taken: Array[Vector3] = []
	var open: Array = []
	var defend_group: = _any_defending(men)
	for m in men:
		var want: Vector3 = f if defend_group\
		and SoldierBrain.posts(m.stance) else Vector3.ZERO
		var slot: = _best_slot_for(m, to, slots, taken, want)
		if slot != null:
			slots.erase(slot)
			taken.append(slot.position)
			out.append([m, slot, slot.position, _slot_face(slot, f)])
		else:
			open.append(m)
	if open.is_empty():
		return out





	var up_spots: = BlockView.open_spots_at(game, to, open.size())
	if not up_spots.is_empty():


		var free: = up_spots.duplicate()
		for m in open:
			var best: = 0
			var best_d: = INF
			for i in free.size():
				var d: float = m.body.global_position.distance_squared_to(free[i])
				if d < best_d:
					best_d = d
					best = i
			var p3: Vector3 = free[best]
			free.remove_at(best)
			out.append([m, null, p3, f])
			if free.is_empty():
				break
		if out.size() == men.size():
			return out
		var placed: = {}
		for e in out:
			placed[e[0]] = true
		var rest: Array = []
		for m in open:
			if not placed.has(m):
				rest.append(m)
		open = rest


	if roof_house != null:


		var k: = 0
		for i in open.size():
			var sp: = _roof_spot(roof_house, to, k)
			k += 1
			while not BuildingGen.old_roof_places and RoofWalk.in_well(roof_house, sp) and k < i + 48:
				sp = _roof_spot(roof_house, to, k)
				k += 1
			out.append([open[i], null, RoofWalk.clear_of_well(roof_house, sp) if not BuildingGen.old_roof_places else sp, f])
		return out

	var chan: = _channel_spots(to, open.size())
	if not chan.is_empty():
		for i in open.size():
			out.append([open[i], null, chan[mini(i, chan.size() - 1)], f])
		return out
	if not defend_group:
		for i in open.size():
			var p: = _open_spot(to, i)



			if to.y > 1.6:
				p.y = to.y
			taken.append(p)
			out.append([open[i], null, p, f])
		return out


	var spots: = _line_spots(to, f, open.size())
	for m in open:
		var best: = -1
		var best_d: = INF
		for i in spots.size():
			if spots[i] == Vector3.INF:
				continue
			var d: float = m.body.global_position.distance_squared_to(spots[i])
			if d < best_d:
				best_d = d
				best = i
		var p2: Vector3 = spots[best]
		spots[best] = Vector3.INF
		out.append([m, null, p2, f])
	return out






func _line_spots(to: Vector3, face: Vector3, n: int) -> Array:
	var ahead: = Vector3(face.x, 0.0, face.z).normalized()
	var across: = Vector3( - ahead.z, 0.0, ahead.x)
	var out: Array = []
	for i in n:
		var rank: = i / DEFEND_ROW
		var in_rank: = mini(n - rank * DEFEND_ROW, DEFEND_ROW)
		var k: = i % DEFEND_ROW
		var lateral: = (float(k) - float(in_rank - 1) * 0.5) * DEFEND_SPACING
		if rank % 2 == 1:
			lateral += DEFEND_SPACING * 0.5
		var p: = to + across * lateral - ahead * (float(rank) * DEFEND_RANK)
		p.y = to.y
		out.append(_standable(p, to))
	return out






func _standable(p: Vector3, to: Vector3) -> Vector3:
	var under: bool = game.get("tunnels") != null and game.tunnels != null\
	and game.tunnels.below(to)
	var mp = game.tunnels.tmap if under else game.map
	if mp == null or not mp.is_solid_world(p):
		return p
	var back: = Vector3(to.x - p.x, 0.0, to.z - p.z)
	var home: = back.normalized() if back.length_squared() > 0.01 else Vector3.FORWARD
	for r in [0.8, 1.6, 2.4]:
		for k in 8:
			var a: = TAU * float(k) / 8.0
			var d: = home.rotated(Vector3.UP, a) * float(r)
			var q: = p + d
			if not mp.is_solid_world(q):
				return q
	return p





func _default_face(to: Vector3, men: Array) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for m in men:
		if is_instance_valid(m) and m.body != null:
			c += m.body.global_position
			n += 1
	if n > 0:
		c /= float(n)
		var d: = Vector3(to.x - c.x, 0.0, to.z - c.z)
		if d.length() > 3.0:
			return d.normalized()
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam != null:
		var fwd: = - cam.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() > 0.001:
			return fwd.normalized()
	return Vector3.FORWARD




static func _slot_face(slot: CoverPoint, face: Vector3) -> Vector3:
	var n: = Vector3( - slot.normal.x, 0.0, - slot.normal.z)
	return n.normalized() if n.length_squared() > 0.01 else face


static func _any_defending(men: Array) -> bool:
	if not SoldierBrain.stances_on:
		return false
	for m in men:
		if is_instance_valid(m) and SoldierBrain.posts(m.stance):
			return true
	return false



func _selection_key() -> int:
	return _men_key(selected_men)



func _men_key(men: Array) -> int:
	var h: = men.size()
	for m in men:
		if is_instance_valid(m):
			h = hash([h, m.get_instance_id(), m.stance])
	return h








func _order_plan(at: Vector3, wire: Array) -> void :
	_prune_selection()
	if at == Vector3.INF or selected_men.is_empty():
		return
	stamp_his(selected_men)
	var to: = _storey_target(at)
	var reach: = SPREAD_MAX + DEFEND_SPACING * float(DEFEND_ROW)
	var done: = {}
	var plan: Array = []
	for e in wire:
		if not (e is Array) or (e as Array).size() < 2:
			continue
		var m = e[0]
		var p = e[1]
		if m == null or not is_instance_valid(m) or not selected_men.has(m)\
		or done.has(m) or not (p is Vector3):
			continue
		if Vector2(p.x - to.x, p.z - to.z).length() > reach or absf(p.y - to.y) > 4.0:
			continue
		var slot: = _free_slot_at(p, m)
		plan.append([m, slot, slot.position if slot != null else p, Vector3.ZERO])
		done[m] = true
	var rest: Array = []
	for m in selected_men:
		if not done.has(m):
			rest.append(m)
	if not rest.is_empty():
		plan.append_array(_men_plan(at, rest))
	_apply_plan(plan)



func _free_slot_at(p: Vector3, m) -> CoverPoint:
	var under: bool = game.get("tunnels") != null and game.tunnels != null\
	and game.tunnels.below(p)
	var cov: CoverSystem = game.tunnels.cover if under else game.cover
	if cov == null:
		return null
	for c: CoverPoint in cov.near(p, 0.6, team):
		if c.position.distance_to(p) > 0.35 or not c.is_valid():
			continue
		if c.reserved_by != null and is_instance_valid(c.reserved_by)\
		and c.reserved_by != m.body:
			continue
		return c
	return null





func _stance_click(who) -> bool:
	if who == null or _stance_menu == null or not SoldierBrain.stances_on:
		return false
	_prune_selection()
	if not selected_men.has(who):
		return false
	var cur: = -2
	for m in selected_men:
		var st: int = m.stance
		cur = st if cur == -2 else (cur if cur == st else -1)
	_defend_press = Vector3.INF

	if SoldierBrain.orders_on:


		if CommandLayout.on:
			return false
		_end_placing()
		if CommandWheel.on and DIRECT.on:
			_open_wheel(false)
			return true
		_stance_menu.open_at(get_viewport().get_mouse_position(), -1, 
			selected_men.size(), order_rows(), true)
		return true
	_stance_menu.open_at(get_viewport().get_mouse_position(), maxi(cur, -1), 
		selected_men.size(), stance_rows())
	return true





func stance_rows() -> Array:
	var rows: Array = [SoldierBrain.Stance.ATTACK_MOVE, SoldierBrain.Stance.DEFEND]
	if SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
		rows.append(SoldierBrain.Stance.AMBUSH)
	return rows



func _open_wheel(by_key: bool) -> void :
	var w: = wheel_rows()
	_stance_menu.open_wheel(get_viewport().get_mouse_position(), w.inner, w.outer, w.lit, w.off, selected_men.size(), by_key)



func open_wheel_by_key() -> bool:
	if _stance_menu == null or not SoldierBrain.orders_on or build_mode or spectating:
		return false

	if CommandLayout.on:
		return false
	if _stance_menu.is_open():
		_stance_menu.close()
		return true
	_prune_selection()
	if selected_men.is_empty() and HullDirect.hulls_of(selected_vehicles).is_empty():
		return false
	_end_placing()
	_open_wheel(true)
	return true



func _hull_wheel_click() -> bool:
	if _stance_menu == null or not CommandWheel.on or not DIRECT.on or not selected_men.is_empty() or selected_vehicles.is_empty():
		return false

	if CommandLayout.on:
		return false



	if digger_work_first and _digger_work_under_mouse():
		return false
	var v: = _vehicle_under_mouse()
	if v == null or not selected_vehicles.has(v) or not HullDirect.can(v):
		return false
	_end_placing()
	_open_wheel(false)
	return true



func wheel_rows() -> Dictionary:
	_prune_selection()
	var inner: Array = []
	var outer: Array = []
	var lit: = {}
	var off: = {}
	if selected_men.is_empty():
		var hs: Array = HullDirect.hulls_of(selected_vehicles)
		var on_n: = 0
		var firing: = false
		var smoke: = 0
		for v in hs:
			if v.hull_direct != null:
				on_n += 1
				smoke += int(v.hull_direct.smokes)
				if v.hull_direct.shell_at != Vector3.INF:
					firing = true
			else:
				smoke += HullDirect.SMOKES
		outer = [StanceMenu.DIRECT_OFF if on_n == hs.size() and on_n > 0 else StanceMenu.DIRECT_ON]

		var ring_smoke: = false
		var ring_shell: = false
		for v in hs:
			ring_smoke = ring_smoke or HullDirect.has_smoke(v)
			ring_shell = ring_shell or HullDirect.can_shell(v)
		if ring_smoke:
			outer.append(StanceMenu.POP_SMOKE)
		if ring_shell:
			outer.append(StanceMenu.HULL_CEASE if firing else StanceMenu.SHELL)
		if smoke <= 0:
			off[StanceMenu.POP_SMOKE] = true
		return {"inner": inner, "outer": outer, "lit": lit, "off": off}
	for r in order_rows():
		if int(r) < StanceMenu.DIRECT_ON or StanceMenu.unit_row(int(r)):
			outer.append(r)

	if mount_top_offered():
		outer.append(StanceMenu.MOUNT_TOP)
		if mount_top_up():
			lit[StanceMenu.MOUNT_TOP] = true

	if not launchers_on_top().is_empty():
		outer.append(StanceMenu.GET_OFF_TOP)
	var can: Array = []
	for m in selected_men:
		if DIRECT.can(m):
			can.append(m)
	if can.is_empty():
		return {"inner": inner, "outer": outer, "lit": lit, "off": off}
	inner = [StanceMenu.POST_AUTO, StanceMenu.POST_STAND, StanceMenu.POST_CROUCH, StanceMenu.POST_PRONE, 
		StanceMenu.FIRE_FREE, StanceMenu.FIRE_RETURN, StanceMenu.FIRE_HOLD]
	var smoke: = 0
	var nade: = 0
	var post: = -2
	var rule: = -2
	var field: = false
	var under: = true
	for m in can:
		smoke += int(m.body.smokes)
		nade += int(m.body.grenades)
		post = int(m.body.posture) if post == -2 or post == int(m.body.posture) else -1
		rule = int(m.body.fire_rule) if rule == -2 or rule == int(m.body.fire_rule) else -1
		field = field or m.fof_at != Vector3.INF
		under = under and m.direct_on
	if post >= 0 and under:
		lit[StanceMenu.POST_AUTO + post] = true
	if rule >= 0 and under:
		lit[StanceMenu.FIRE_FREE + rule] = true
	outer.append_array([StanceMenu.THROW_SMOKE, StanceMenu.THROW_NADE, 
		StanceMenu.CEASE if DIRECT.suppressing(DIRECT.men_of(selected_men)) != null else StanceMenu.SUPPRESS, 
		StanceMenu.BREACH, StanceMenu.BLOW, StanceMenu.BOUND, StanceMenu.GET_HIM, 
		StanceMenu.FIELD_CLEAR if field else StanceMenu.FIELD, StanceMenu.GO_CODE, StanceMenu.LENS, 
		StanceMenu.DIRECT_OFF if under else StanceMenu.DIRECT_ON])
	if smoke <= 0:
		off[StanceMenu.THROW_SMOKE] = true
	if nade <= 0:
		off[StanceMenu.THROW_NADE] = true
	if lens != null and lens.sticky:
		lit[StanceMenu.LENS] = true
	if go_codes != null and go_codes.any():
		lit[StanceMenu.GO_CODE] = true
	return {"inner": inner, "outer": outer, "lit": lit, "off": off}



func _stance_chose(st: int) -> void :
	if selected_men.is_empty() and selected_vehicles.is_empty():
		return
	if SoldierBrain.orders_on:
		_order_chose(st)
		return
	_set_stance(st)
	_say(RadioChatter.Act.MOVE)
	_pick_note(StanceMenu.WORDS[clampi(st, 0, StanceMenu.WORDS.size() - 1)])






func _set_stance(st: int) -> void :
	_prune_selection()
	if selected_men.is_empty():
		return
	st = clampi(st, 0, SoldierBrain.Stance.size() - 1)


	if not SoldierBrain.stance_allowed(st, team):
		return
	if Net.puppet():
		_net_send("_set_stance", [st])
		for m in selected_men:
			m.stance = st
			m.stance_until = Time.get_ticks_msec() + 1500
		return
	for m in selected_men:
		m.set_stance(st)





const DIRECT: = preload("res://scripts/ai/direct_control.gd")
const DIRECT_PLAN: = preload("res://scripts/ui/direct_plan.gd")
var direct_plan = null




const DECK_MOUNT: = preload("res://scripts/vehicles/deck_mount.gd")

const ENGINEER_SQUAD: = preload("res://scripts/units/engineer_squad.gd")
const MOUNT_TOP_TOOL: = preload("res://scripts/ui/mount_top_tool.gd")
var mount_top_tool = null


func mount_top_tool_of():
	if mount_top_tool == null:
		mount_top_tool = MOUNT_TOP_TOOL.new(self)
	return mount_top_tool



func mount_top_up() -> bool:
	return mount_top_tool != null and mount_top_tool.is_open()



func mount_top_offered() -> bool:
	return DECK_MOUNT.side(team) and not selected_men.is_empty() and not mount_top_tool_of().launchers().is_empty()





func mount_top(v) -> bool:
	if v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead or int(v.team) != team:
		return false
	_prune_selection()
	if selected_men.is_empty():
		return false
	if Net.puppet():
		var asked: Array = mount_top_tool_of().launchers()
		if asked.is_empty() or DECK_MOUNT.room(v) <= 0 or not _net_send("mount_top", [v]):
			return false
		for m in asked:
			selected_men.erase(m)
		return true
	var went: Array = DECK_MOUNT.send(selected_men, v, game, true, mount_yields_on)
	if went.is_empty():
		return false
	for i in range(selected_men.size() - 1, -1, -1):
		var m = selected_men[i]
		if is_instance_valid(m) and went.has(m.get("body")):
			selected_men.remove_at(i)
	_say(RadioChatter.Act.MOVE)
	if PlayLog.on:
		PlayLog.note("ORDER", "on top: %d launcher men onto the %s" % [went.size(), Vehicle.Kind.keys()[v.kind]])
	return true


func _draw_mount_top() -> void :
	if mount_top_tool != null and mount_top_tool.is_open():
		mount_top_tool.draw(_ui_overlay)



func launchers_on_top() -> Array:
	var out: Array = []
	if not DECK_MOUNT.on:
		return out
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.get("body") == null or not is_instance_valid(m.body):
			continue
		var s = m.body
		var v = s.carrier
		if s.dead or not s.on_hull or v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead\
		or v.heli != null or int(s.team) != team or not DECK_MOUNT.launcher(s):
			continue
		out.append(m)
	return out




func get_off_top() -> bool:
	_prune_selection()
	var men: Array = launchers_on_top()
	if men.is_empty():
		return false
	if Net.puppet():
		return _net_send("get_off_top", [])
	var by_hull: = {}
	for m in men:
		var v = m.body.carrier
		if v.bay == null:
			continue
		if not by_hull.has(v):
			by_hull[v] = []
		(by_hull[v] as Array).append(m.body)
	var n: = 0
	for v in by_hull:
		n += int(v.bay.unload(_threat_toward(v.global_position, v.team), by_hull[v]))
	if n <= 0:
		return false
	_say(RadioChatter.Act.MOVE)
	if PlayLog.on:
		PlayLog.note("ORDER", "off the top: %d launcher men down" % n)
	return true


func direct_plan_of():
	if direct_plan == null:
		direct_plan = DIRECT_PLAN.new(self)
	return direct_plan





func _with_hand(fn: Callable, args: Array) -> void :





	var kept: bool = SquadDrill.orders_kept_on and squads_on and not old_pick
	var orders: Dictionary = FIELD_ORDER.snapshot(selected_men) if kept else {}
	var hands: Dictionary = DIRECT.snapshot(selected_men)

	var walkers: Dictionary = HULL_WALK.snapshot(selected_men)
	DIRECT.hand += 1
	var alone: Dictionary = _alone_before() if kept else {}
	fn.callv(args)
	if kept:
		_alone_after(alone)
	DIRECT.hand -= 1
	if kept:
		FIELD_ORDER.settle(orders)
	DIRECT.settle(hands)
	HULL_WALK.settle(walkers)




func direct_card() -> Dictionary:
	if not DIRECT.on or spectating or game == null or build_mode:
		return {}
	var c = game.get("campaign")
	if c != null and is_instance_valid(c):
		var cmap = c.get("map")
		if cmap != null and is_instance_valid(cmap) and cmap.shown():
			return {}
	var n: = 0
	var some: = 0
	var smoke: = 0
	var nade: = 0
	var firing: = false
	var post: = -2
	var rule: = -2
	var field: = false
	for m in selected_men:
		if not DIRECT.can(m):
			continue
		n += 1
		if m.direct_on:
			some += 1
			smoke += int(m.body.smokes)
			nade += int(m.body.grenades)
			if m.direct_job != null and m.direct_job.kind == DIRECT.Kind.SUPPRESS:
				firing = true
			post = int(m.body.posture) if post == -2 or post == int(m.body.posture) else -1
			rule = int(m.body.fire_rule) if rule == -2 or rule == int(m.body.fire_rule) else -1
			field = field or m.fof_at != Vector3.INF
	var tool: int = direct_plan.tool if direct_plan != null else -1
	var go: Array = go_codes.summary() if go_codes != null else [[0, false], [0, false], [0, false]]
	if n == 0:
		if selected_men.is_empty():
			var hs: Array = HullDirect.hulls_of(selected_vehicles)
			if not hs.is_empty():
				var on_n: = 0
				var shelling: = false
				var pops: = 0

				var can_smoke: = false
				var can_shell: = false
				for v in hs:
					can_smoke = can_smoke or HullDirect.has_smoke(v)
					can_shell = can_shell or HullDirect.can_shell(v)
					if v.hull_direct != null:
						on_n += 1
						pops += int(v.hull_direct.smokes)
						shelling = shelling or v.hull_direct.shell_at != Vector3.INF
				return {"hull": true, "on": on_n == hs.size(), "some": on_n, "n": hs.size(), "smoke": pops, "firing": shelling, 
					"tool": tool, "go": go, "can_smoke": can_smoke, "can_shell": can_shell}
		if go_codes != null and go_codes.any():
			return {"go_only": true, "go": go}
		return {}
	var circle: float = (direct_plan.field_r if tool == DIRECT_PLAN.FIELD else direct_plan.r) if direct_plan != null else DIRECT.SUPPRESS_R
	return {"on": some == n, "some": some, "n": n, "smoke": smoke, "nade": nade, "tool": tool, 
		"firing": firing, "r": circle, "post": post, "rule": rule, "field": field, 
		"lens": lens != null and lens.sticky, "go": go}





func direct_card_press(which: int) -> void :
	_prune_selection()
	if which == 0:
		var st: = direct_card()
		if st.is_empty():
			return
		if bool(st.get("hull", false)):
			_give("hull_direct", [ not bool(st.get("on", false))])
		else:
			set_direct( not bool(st.get("on", false)))
		_say(RadioChatter.Act.MOVE)
		return
	if which >= 60:
		go_codes_of().clear(which - 60)
		return
	if which >= 50:
		go_codes_of().press(which - 50)
		return
	if which == 41:
		var shelling: = false
		for v in HullDirect.hulls_of(selected_vehicles):
			shelling = shelling or (v.hull_direct != null and v.hull_direct.shell_at != Vector3.INF)
		if shelling:
			_give("hull_cease", [])
		else:
			_hulls_first()
			direct_plan_of().toggle(DIRECT_PLAN.SHELL)
		return
	if which == 40:
		_hulls_first()
		_give("hull_pop", [])
		return
	if which >= 30:
		_give("direct_rule", [which - 30])
		return
	if which >= 20:
		_give("direct_posture", [which - 20])
		return
	if which == 9:
		lens_of().toggle()
		return
	if which == 3 and DIRECT.suppressing(selected_men) != null:
		_direct_cease_hand()
		return
	if which == 8 and _any_field():
		_give("direct_field_clear", [])
		return
	direct_plan_of().toggle(CHIP_TOOL[which - 1])



const CHIP_TOOL: = [0, 1, 2, DIRECT_PLAN.BREACH, DIRECT_PLAN.BLOW, DIRECT_PLAN.BOUND, DIRECT_PLAN.GET_HIM, DIRECT_PLAN.FIELD]

var go_codes = null
var lens = null


func go_codes_of():
	if go_codes == null:
		go_codes = GoCodes.new(self)
	return go_codes


func lens_of():
	if lens == null:
		lens = DefiladeLens.new(self)
		add_child(lens)
	return lens



func _give(fn: String, args: Array):
	if go_codes != null and go_codes.take(fn, args):
		return true
	if Net.puppet():
		var sent: bool = _net_send(fn, args)
		_give_here(fn, args)
		return sent
	return callv(fn, args)



func _give_here(fn: String, args: Array) -> void :
	var until: = Time.get_ticks_msec() + 1500
	match fn:
		"direct_posture", "direct_rule":
			for m in selected_men:
				if is_instance_valid(m) and m is SoldierBrain and m.body != null and m.direct_on:
					m.direct_until = until
					if fn == "direct_posture":
						m.body.posture = args[0]
					else:
						m.body.fire_rule = args[0]
		"direct_field", "direct_field_clear":
			for m in selected_men:
				if is_instance_valid(m) and m is SoldierBrain and m.direct_on:
					m.direct_until = until
					m.fof_at = args[0] if fn == "direct_field" else Vector3.INF
					m.fof_r = float(args[1]) if fn == "direct_field" else 0.0
		"hull_direct":
			for v in selected_vehicles:
				HullDirect.set_on(v, args[0])
		"hull_shell":
			for v in selected_vehicles:
				if is_instance_valid(v) and v.hull_direct != null:
					v.hull_direct.shell_at = args[0]
		"hull_cease":
			for v in selected_vehicles:
				if is_instance_valid(v) and v.hull_direct != null:
					v.hull_direct.shell_at = Vector3.INF
		"hull_pop":
			for v in selected_vehicles:
				if is_instance_valid(v) and v.hull_direct != null and v.hull_direct.smokes > 0:
					v.hull_direct.smokes -= 1


func _any_field() -> bool:
	for m in DIRECT.men_of(selected_men):
		if m.fof_at != Vector3.INF:
			return true
	return false



func _direct_first() -> void :
	if DIRECT.men_of(selected_men).is_empty() and not selected_men.is_empty():
		set_direct(true)


func _hulls_first() -> void :
	var any_off: = false
	for v in HullDirect.hulls_of(selected_vehicles):
		any_off = any_off or v.hull_direct == null
	if any_off:
		_give("hull_direct", [true])






func hull_hand(take: bool) -> void :
	if not CommandLayout.on or not HullDirect.on:
		return
	var hs: Array = HullDirect.hulls_of(selected_vehicles)
	if hs.is_empty():
		return
	if take:
		_hulls_first()
		return
	var any_on: = false
	for v in hs:
		if v.hull_direct != null:
			if v.hull_direct.shell_at != Vector3.INF:
				return
			any_on = true
	if any_on:
		_give("hull_direct", [false])



func direct_posture(p: int) -> bool:
	_prune_selection()
	for m in DIRECT.men_of(selected_men):
		SoldierBrain.DIRECT_STANCE.set_posture(m, p)
	return true


func direct_rule(r: int) -> bool:
	_prune_selection()
	for m in DIRECT.men_of(selected_men):
		SoldierBrain.DIRECT_STANCE.set_rule(m, r)
	return true


func direct_field(at: Vector3, r: float) -> bool:
	_prune_selection()
	for m in DIRECT.men_of(selected_men):
		SoldierBrain.DIRECT_STANCE.set_field(m, at, r)
	return true


func direct_field_clear() -> bool:
	_prune_selection()
	for m in DIRECT.men_of(selected_men):
		SoldierBrain.DIRECT_STANCE.set_field(m, Vector3.INF, 0.0)
	return true


func direct_get_him(cas) -> bool:
	_prune_selection()
	return DirectGetHim.start(selected_men, cas)


func direct_bound(at: Vector3, fire_at: Vector3, r: float) -> bool:
	_prune_selection()
	return DirectBound.start(selected_men, at, Vector3.INF if fire_at.y < -500.0 else fire_at, r)


func direct_breach(b, idx: int) -> bool:
	_prune_selection()
	return DirectBreach.start(selected_men, DirectBreach.hole_at(b, idx))


func direct_blow(b, at: Vector3, normal: Vector3) -> bool:
	_prune_selection()
	return DirectBlow.start(selected_men, b, at, normal)



func hull_direct(turn_on: bool) -> bool:
	_prune_selection()
	for v in selected_vehicles:
		HullDirect.set_on(v, turn_on)
	return true


func hull_pop() -> bool:
	_prune_selection()
	var any: = false
	for v in HullDirect.hulls_of(selected_vehicles):

		if not HullDirect.has_smoke(v):
			continue
		if v.hull_direct == null:
			HullDirect.set_on(v, true)
		if v.hull_direct.pop():
			any = true
	return any


func hull_shell(at: Vector3) -> bool:
	_prune_selection()
	var any: = false
	for v in HullDirect.hulls_of(selected_vehicles):

		if not HullDirect.can_shell(v):
			continue
		if v.hull_direct == null:
			HullDirect.set_on(v, true)

		var d: Vector3 = (v.global_position + Vector3.UP * 1.6 - at).normalized()
		v.hull_direct.shell_at = at + d * 0.35
		any = true
	return any


func hull_cease() -> bool:
	_prune_selection()
	for v in HullDirect.hulls_of(selected_vehicles):
		if v.hull_direct != null:
			v.hull_direct.shell_at = Vector3.INF
	return true


func _direct_cease_hand() -> void :
	if go_codes != null and go_codes.take("direct_cease", []):
		return
	if Net.puppet():
		_net_send("direct_cease", [])
		for m in selected_men:
			if is_instance_valid(m):
				m.direct_job = null
		return
	direct_cease()



func direct_rows() -> Array:
	if not DIRECT.on:
		return []
	var dm: Array = DIRECT.men_of(selected_men)
	if dm.is_empty():
		for m in selected_men:
			if DIRECT.can(m):
				return [StanceMenu.DIRECT_ON]
		return []
	var rows: Array = []
	var smoke: = 0
	var nade: = 0
	for m in dm:
		smoke += int(m.body.smokes)
		nade += int(m.body.grenades)
	if smoke > 0:
		rows.append(StanceMenu.THROW_SMOKE)
	if nade > 0:
		rows.append(StanceMenu.THROW_NADE)
	rows.append(StanceMenu.CEASE if DIRECT.suppressing(dm) != null else StanceMenu.SUPPRESS)
	rows.append(StanceMenu.DIRECT_OFF)
	return rows


func direct_row_chose(i: int) -> void :
	if i != StanceMenu.DIRECT_OFF and i != StanceMenu.LENS and i != StanceMenu.GO_CODE and i < StanceMenu.POP_SMOKE:
		_direct_first()
	match i:
		StanceMenu.DIRECT_ON, StanceMenu.DIRECT_OFF:
			if selected_men.is_empty():
				_give("hull_direct", [i == StanceMenu.DIRECT_ON])
			else:
				set_direct(i == StanceMenu.DIRECT_ON)
			_say(RadioChatter.Act.MOVE)
		StanceMenu.THROW_SMOKE:
			direct_plan_of().toggle(DIRECT.Kind.SMOKE, true)
		StanceMenu.THROW_NADE:
			direct_plan_of().toggle(DIRECT.Kind.GRENADE, true)
		StanceMenu.SUPPRESS:
			direct_plan_of().toggle(DIRECT.Kind.SUPPRESS, true)
		StanceMenu.CEASE:
			_direct_cease_hand()
		StanceMenu.POST_AUTO, StanceMenu.POST_STAND, StanceMenu.POST_CROUCH, StanceMenu.POST_PRONE:
			_give("direct_posture", [i - StanceMenu.POST_AUTO])
		StanceMenu.FIRE_FREE, StanceMenu.FIRE_RETURN, StanceMenu.FIRE_HOLD:
			_give("direct_rule", [i - StanceMenu.FIRE_FREE])
		StanceMenu.FIELD:
			direct_plan_of().toggle(DIRECT_PLAN.FIELD, true)
		StanceMenu.FIELD_CLEAR:
			_give("direct_field_clear", [])
		StanceMenu.BREACH:
			direct_plan_of().toggle(DIRECT_PLAN.BREACH, true)
		StanceMenu.BLOW:
			direct_plan_of().toggle(DIRECT_PLAN.BLOW, true)
		StanceMenu.BOUND:
			direct_plan_of().toggle(DIRECT_PLAN.BOUND, true)
		StanceMenu.GET_HIM:
			direct_plan_of().toggle(DIRECT_PLAN.GET_HIM, true)
		StanceMenu.GO_CODE:
			go_codes_of().wheel()
		StanceMenu.LENS:
			lens_of().toggle()
		StanceMenu.POP_SMOKE:
			_hulls_first()
			_give("hull_pop", [])
		StanceMenu.SHELL:
			_hulls_first()
			direct_plan_of().toggle(DIRECT_PLAN.SHELL, true)
		StanceMenu.HULL_CEASE:
			_give("hull_cease", [])
		StanceMenu.MOUNT_TOP:
			mount_top_tool_of().toggle()
		StanceMenu.GET_OFF_TOP:
			get_off_top()
	_pick_note(StanceMenu.ORDER_WORDS[i])




func set_direct(turn_on: bool) -> bool:
	_prune_selection()
	if not DIRECT.on or selected_men.is_empty():
		return false
	if Net.puppet():
		_stand_ins_direct(selected_men, turn_on)
		for sq in held_squads():
			sq.standing = STANDING.Kind.DIRECT if turn_on else STANDING.Kind.MOVE
			sq.standing_until = Time.get_ticks_msec() + 1500
		return _net_send("set_direct", [turn_on])
	for sq in held_squads():
		DIRECT.set_squad(sq, turn_on)
	for m in selected_men:


		if not turn_on and BORROWED.on_loan(m):
			continue
		DIRECT.set_on(m, turn_on)
	if turn_on:
		BORROWED.forget(selected_men)
	return true


func _stand_ins_direct(men: Array, turn_on: bool) -> void :
	var until: = Time.get_ticks_msec() + 1500
	for m in men:
		if not is_instance_valid(m) or not (m is SoldierBrain) or (turn_on and not DIRECT.can(m)):
			continue
		m.direct_on = turn_on
		m.stance = SoldierBrain.Stance.DEFEND if turn_on else SoldierBrain.Stance.ATTACK_MOVE
		m.direct_until = until
		m.stance_until = until
		if not turn_on:
			m.direct_job = null





func _direct_men_for_order() -> Array:
	if not DIRECT.on:
		return []
	for sq in held_squads():
		var stands: bool = sq.standing == STANDING.Kind.DIRECT
		if Net.puppet():
			continue
		for m in sq.alive():
			if stands and not m.direct_on:
				DIRECT.set_on(m, true)
			elif not stands and m.direct_on and not BORROWED.on_loan(m):
				DIRECT.set_on(m, false)
	return DIRECT.men_of(selected_men)




func _direct_plan(at: Vector3, face: Vector3, dm: Array) -> Array:
	var out: Array = []
	var named: = {}
	for e in _plan_for(at, face):
		if dm.has(e[0]) and not named.has(e[0]):
			out.append(e)
			named[e[0]] = true
	if named.size() < dm.size():
		var rest: Array = []
		for m in dm:
			if not named.has(m):
				rest.append(m)
		out.append_array(_men_plan(at, rest, face))
	return out



func _send_direct(at: Vector3, face: Vector3, dm: Array, wire) -> void :
	if wire is Array and not (wire as Array).is_empty():
		var to: = _storey_target(at)
		var reach: = SPREAD_MAX + DEFEND_SPACING * float(DEFEND_ROW)
		var done: = {}
		for e in wire:
			if not (e is Array) or (e as Array).size() < 2:
				continue
			var m = e[0]
			var p = e[1]
			if m == null or not is_instance_valid(m) or not dm.has(m) or done.has(m) or not (p is Vector3):
				continue
			if Vector2(p.x - to.x, p.z - to.z).length() > reach or absf(p.y - to.y) > 4.0:
				continue
			DIRECT.send(m, p, _free_slot_at(p, m))
			done[m] = true
		var rest: Array = []
		for m in dm:
			if not done.has(m):
				rest.append(m)
		if not rest.is_empty():
			for e in _men_plan(at, rest, face):
				DIRECT.send(e[0], e[2], e[1])
		return
	for e in _direct_plan(at, face, dm):
		DIRECT.send(e[0], e[2], e[1])



func _order_direct(at: Vector3, face: Vector3, wire: Array) -> void :
	_order_men_to(at, face, wire)



func direct_throw(kind: int, at: Vector3) -> bool:
	_prune_selection()
	if DIRECT.give_throw(selected_men, kind, at):
		return true


	return BORROWED.throw_with(self, kind, at)








func direct_rocket(at: Vector3) -> bool:
	_prune_selection()
	if not direct_rocket_on or at == Vector3.INF:
		return false
	var m = CommandRows.rocket_man(self, at)


	if m == null:
		m = CommandRows.rocket_man(self, at, true)
		if m == null:
			return false
		_rocket_wait.append([weakref(m.body), at, Time.get_ticks_msec() + ROCKET_WAIT_MS])
		return true
	var s = m.body
	if _rocket_now(s, at):
		return true

	_rocket_wait.append([weakref(s), at, Time.get_ticks_msec() + ROCKET_WAIT_MS])
	return true




func _rocket_now(s, at: Vector3) -> bool:
	var d: = Vector3(at.x - s.global_position.x, 0.0, at.z - s.global_position.z)
	if s.firing_rpg or s.throwing:
		return false
	if d.length() > CommandRows.rocket_reach(self, s, at):
		return false
	s.halt()
	if d.length_squared() > 0.01:
		s.face(d.normalized())
	if not s.start_rocket(at, true):
		return false
	rockets_by_hand += 1
	if PlayLog.on:
		PlayLog.note("ORDER", "rocket by hand at (%.0f,%.0f), %.0f m" % [at.x, at.z, d.length()])
	return true




var _rocket_wait: Array = []
const ROCKET_WAIT_MS: = 9000


func _rocket_wait_tick() -> void :
	if _rocket_wait.is_empty():
		return
	var now: = Time.get_ticks_msec()
	for i in range(_rocket_wait.size() - 1, -1, -1):
		var e: Array = _rocket_wait[i]
		var s = (e[0] as WeakRef).get_ref()
		if s == null or not is_instance_valid(s) or s.dead or s.downed or int(s.rockets) <= 0 or now > int(e[2]):
			_rocket_wait.remove_at(i)
			continue

		var first: = true
		for k in i:
			if (_rocket_wait[k][0] as WeakRef).get_ref() == s:
				first = false
				break
		if first and _rocket_now(s, e[1]):
			_rocket_wait.remove_at(i)


static var direct_rocket_on: bool = not UserArgs.args.has("--nodirectrocket")

static var rockets_by_hand: = 0



func direct_suppress(at: Vector3, r: float) -> bool:
	_prune_selection()
	return DIRECT.give_suppress(selected_men, at, r)



func direct_cease() -> bool:
	_prune_selection()
	return DIRECT.cease(selected_men)






















enum Placing{NONE, ATTACK, SECURE, AMBUSH}
var _placing: int = Placing.NONE
var _secure_r: = 18.0


var _sec_press: = Vector2.INF
var _sec_from: = Vector3.INF
var _sec_drag: = false






var _standing_pressed: = false



var _standing_dragged: = false
var _stand_frame: = -1
var _stand_men: Array = []

var standing_preview_up: = false

var _sec_plan: Array = []
var _sec_plan_at: = Vector3.INF
var _sec_plan_r: = -1.0
var _sec_plan_ms: = 0
var _sec_plan_sel: = -1
var _sec_plan_thing = null

var secure_plan_us: = 0
const SECURE_STEP: = 3.0



static var ORDER_RED: = Color(0.96, 0.24, 0.18, 0.92)
static var ORDER_RED_FAINT: = Color(0.96, 0.24, 0.18, 0.45)

static var SECURE_COL: = Color(0.45, 1.0, 0.55, 0.85)
static var SECURE_FAINT: = Color(0.45, 1.0, 0.55, 0.3)





func order_rows() -> Array:
	var rows: Array = [SoldierBrain.Stance.ATTACK_MOVE, SoldierBrain.Stance.DEFEND]
	if SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
		rows.append(SoldierBrain.Stance.AMBUSH)


	if held_gunners() > 0:
		rows.append(StanceMenu.GUN_OFF)


	var at: = atgm_row()
	if at >= 0:
		rows.push_front(at)

	var rr: = recon_rows()
	for i in range(rr.size() - 1, -1, -1):
		rows.push_front(rr[i])

	rows.append_array(direct_rows())
	return rows



func held_recons() -> Array:
	var out: Array = []
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null\
		or not is_instance_valid(m.body):
			continue
		var t = m.body.recon_team
		if t != null and is_instance_valid(t) and t is RECON_TEAM and not out.has(t)\
		and int(t.team) == team:
			out.append(t)
	return out





func recon_rows() -> Array:
	var teams: = held_recons()
	if teams.is_empty():
		return []
	var hidden: = true
	for t in teams:
		if not t.stealth:
			hidden = false
	var rows: Array = [StanceMenu.OPEN_FIRE if hidden else StanceMenu.STEALTH]
	if teams.size() == 1 and teams[0].can_scope():
		rows.append(StanceMenu.SCOPE)


	var can: = false
	var up: = false
	for t in teams:
		if t.drone_can_go():
			can = true
		if t.drone_up():
			up = true
	if can:
		rows.append(StanceMenu.DRONE)
	if up:
		rows.append(StanceMenu.RECALL)
	return rows




func recon_order(on: bool) -> bool:
	_prune_selection()
	var teams: = held_recons()
	if teams.is_empty():
		return false
	if Net.puppet():
		return _net_send("recon_order", [on])
	for t in teams:
		t.set_stealth(on)
	_say(RadioChatter.Act.MOVE)
	return true







func recon_drone(op: int, at: Vector3) -> bool:
	_prune_selection()
	var teams: = held_recons()
	if teams.is_empty():
		return false
	if Net.puppet():
		return _net_send("recon_drone", [op, at])
	var any: = false
	for t in teams:
		if op == 0:
			if t.drone_go(at):
				any = true
		elif t.drone_home():
			any = true
	if any:
		_say(RadioChatter.Act.MOVE)
	return any



var _drone_aim: = false

const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")


func _begin_drone_aim() -> void :
	if held_recons().is_empty():
		return
	if _strike:
		_end_airstrike()
	if _nuke:
		_end_nuke()
	_end_placing()
	_picking = null
	_aiming = null
	build_mode = false
	_dragging = false
	_drone_aim = true


func _end_drone_aim() -> void :
	_drone_aim = false


func _drone_aim_input(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		_end_drone_aim()
		return true
	if held_recons().is_empty():
		_end_drone_aim()
		return false
	if not (e is InputEventMouseButton) or not e.pressed:
		return false
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			var at: = _ground_under_mouse()
			if at == Vector3.INF:
				return true
			_end_drone_aim()
			if recon_drone(0, Vector3(at.x, 0.0, at.z)):
				_pick_note(StanceMenu.ORDER_WORDS[StanceMenu.DRONE])
			return true
		MOUSE_BUTTON_RIGHT:
			_end_drone_aim()
			return true
	return false



func _draw_drone_aim(im: ImmediateMesh) -> void :
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return
	_line_begin(im)
	var r: float = SCOUT_DRONE.SIGHT
	var n: = 48
	var col: = Color(0.86, 0.92, 0.88, 0.55)
	for i in n:
		if i % 2 == 1:
			continue
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(at.x + sin(a0) * r, 0.14, at.z + cos(a0) * r))
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(at.x + sin(a1) * r, 0.14, at.z + cos(a1) * r))
	for d in [Vector3(1, 0, 0), Vector3(0, 0, 1)]:
		im.surface_set_color(col)
		im.surface_add_vertex(at - d * 3.0 + Vector3.UP * 0.14)
		im.surface_set_color(col)
		im.surface_add_vertex(at + d * 3.0 + Vector3.UP * 0.14)



func _draw_drone_words() -> void :
	if not _drone_aim or game == null:
		return
	var at: = _ground_under_mouse()
	var cam: Camera3D = game.view_camera()
	if at == Vector3.INF or cam == null or cam.is_position_behind(at):
		return
	var m2: = cam.unproject_position(at)
	var text: = "DRONE  CLICK WHERE IT LOOKS"
	if WORLD_WORDS.on:
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(m2.x, m2.y + 34.0), text, WORLD_WORDS.Tone.SAY, true)
		return
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p: = Vector2(m2.x - w * 0.5, m2.y + 34.0)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), Vector2(w + 16.0, float(fs) + 11.0)), 
		Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.92, 0.95, 0.92, 0.98))




func scope_order() -> bool:
	_prune_selection()
	var teams: = held_recons()
	if teams.size() != 1 or not teams[0].can_scope() or game == null\
	or not game.has_method("scope_view"):
		return false
	return game.scope_view(teams[0])






func scope_net(op: int, at: Vector3, zero: = 100.0) -> bool:
	_prune_selection()
	var teams: = held_recons()
	if teams.size() != 1:
		return false
	if Net.puppet():
		return _net_send("scope_net", [op, at, zero])
	var t = teams[0]
	match op:
		0:
			return t.scope_on()
		1:
			t.scope_aim(at, 0.12)
			return true
		2:

			return t.scope_fire_owed(at, SCOPE_VIEW.REACH, zero) if Net.role == Net.Role.HOST\
			else t.scope_fire(at, SCOPE_VIEW.REACH, zero)
		3:
			t.scope_off()
			return true
	return false



func held_atgms() -> Array:
	var out: Array = []
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null\
		or not is_instance_valid(m.body):
			continue
		var t = m.body.atgm_team
		if t != null and is_instance_valid(t) and t is ATGM_TEAM and not out.has(t)\
		and int(t.team) == team:
			out.append(t)
	return out




func atgm_row() -> int:
	var pack: = false
	for t in held_atgms():
		if t.can_set_up():
			return StanceMenu.SET_UP
		if t.can_pack():
			pack = true
	return StanceMenu.PACK_UP if pack else -1




func atgm_order(set_up: bool) -> bool:
	_prune_selection()
	var teams: = held_atgms()
	if teams.is_empty():
		return false
	if Net.puppet():
		return _net_send("atgm_order", [set_up])
	var any: = false
	for t in teams:
		if set_up and t.set_up():
			any = true
		elif not set_up and t.pack_up():
			any = true
	if any:
		_say(RadioChatter.Act.MOVE)
	return any







const ATGM_APART: = 4.0


func atgm_place(at: Vector3, face: Vector3) -> bool:
	_prune_selection()
	var teams: = held_atgms()
	if teams.is_empty() or at == Vector3.INF or not at.is_finite():
		return false
	if Net.puppet():
		if not _net_send("atgm_place", [at, face]):
			return false
		_pend(selected_men, [], at)
		return true
	var f: = Vector3(face.x, 0.0, face.z)
	f = f.normalized() if f.length_squared() > 0.0001 else Vector3.ZERO
	var side: = Vector3( - f.z, 0.0, f.x) if f != Vector3.ZERO else Vector3.RIGHT
	var crew: = {}
	var n: = 0
	for t in teams:
		crew[t.no1] = true
		crew[t.no2] = true

		var off: = float((n + 1) / 2) * ATGM_APART * (1.0 if n % 2 == 1 else -1.0)
		if t.place(at + side * off, f):
			n += 1
	if n == 0:
		return false
	var rest: Array = selected_men.filter( func(m): return (is_instance_valid(m) and m.body != null
		and is_instance_valid(m.body) and not crew.has(m.body)))
	if not rest.is_empty():
		var keep: = selected_men
		selected_men = rest
		_order_men_to(at - f * 3.0 - side * 2.0)
		selected_men = keep
	stamp_his(selected_men)
	PlayLog.note("ORDER", "ATGM: set up at (%.0f, %.1f, %.0f), %d team%s" % [at.x, at.y, at.z, n, "" if n == 1 else "s"])
	_say(RadioChatter.Act.MOVE)
	return true





func _right_tail() -> void :
	if build_mode or spectating or (selected_men.is_empty() and selected_vehicles.is_empty()):
		return
	if _medic_click(_ground_under_mouse()):
		_say(RadioChatter.Act.MOVE)
		return
	if _garrison_click(_hover_garrison_target(), true):
		_say(RadioChatter.Act.MOVE)
		_order_vehicles_to(_ground_under_mouse())
		return
	var to: = _ground_under_mouse()
	if CommandLayout.on and order_drag_of().press(to):
		order_drag.release()
		return
	if _defend_press_on(to):
		_defend_release()
		return
	if _standing_press_on(to):
		_standing_release()
		return
	hull_hand(false)
	_order_men_to(to)
	_order_vehicles_to(to)
	_say(standing_said)



func _order_chose(i: int) -> void :
	_prune_selection()

	if i == StanceMenu.DRONE:
		_begin_drone_aim()
		return
	if i == StanceMenu.RECALL:
		if recon_drone(1, Vector3.INF):
			_pick_note(StanceMenu.ORDER_WORDS[i])
		return
	if i >= StanceMenu.DIRECT_ON:
		direct_row_chose(i)
		return
	if selected_men.is_empty():
		return
	match i:
		SoldierBrain.Stance.ATTACK_MOVE:
			_placing = Placing.ATTACK
		SoldierBrain.Stance.DEFEND:
			_placing = Placing.SECURE
		SoldierBrain.Stance.AMBUSH:
			if not SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
				return
			_placing = Placing.AMBUSH
		StanceMenu.GUN_OFF:

			if _guns_off():
				_pick_note(StanceMenu.ORDER_WORDS[StanceMenu.GUN_OFF])
			return
		StanceMenu.SET_UP, StanceMenu.PACK_UP:

			if atgm_order(i == StanceMenu.SET_UP):
				_pick_note(StanceMenu.ORDER_WORDS[i])
			return
		StanceMenu.STEALTH, StanceMenu.OPEN_FIRE:

			if recon_order(i == StanceMenu.STEALTH):
				_pick_note(StanceMenu.ORDER_WORDS[i])
			return
		StanceMenu.SCOPE:
			scope_order()
			return
		_:
			return
	_sec_press = Vector2.INF
	_sec_drag = false
	_secure_r = clampf(_secure_r, FIELD_ORDER.SECURE_MIN_R, 
		FIELD_ORDER.max_radius(selected_men.size()))
	_sec_plan = []
	_pick_note(StanceMenu.ORDER_WORDS[clampi(i, 0, StanceMenu.ORDER_WORDS.size() - 1)])



func placing_order() -> bool:
	return _placing != Placing.NONE


func _end_placing() -> void :
	if direct_plan != null:
		direct_plan.close()
	if mount_top_tool != null:
		mount_top_tool.close()
	_placing = Placing.NONE
	_sec_press = Vector2.INF
	_sec_drag = false
	_sec_plan = []
	if _ghosts != null:
		_ghosts.hide_spots()





func _place_input(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		_end_placing()
		return true
	_prune_selection()
	if selected_men.is_empty():
		_end_placing()
		return false
	var secure: = _placing != Placing.ATTACK
	if secure and _sec_press != Vector2.INF:
		if e is InputEventMouseMotion:
			_sec_motion()
			return true
		if e is InputEventMouseButton and not e.pressed\
		and e.button_index == MOUSE_BUTTON_RIGHT:
			var at: = _sec_from if _sec_drag else _ground_under_mouse()
			var thing = null if _sec_drag else _secure_thing_under()
			_sec_press = Vector2.INF
			_sec_drag = false
			_commit_secure(at, _secure_r, thing)
			return true
	if not (e is InputEventMouseButton) or not e.pressed or e.shift_pressed:
		return false
	match e.button_index:
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
			var at: = _ground_under_mouse()
			if at == Vector3.INF:
				return true
			if not secure:
				_commit_attack(at)
				return true
			if e.button_index == MOUSE_BUTTON_RIGHT:
				_sec_press = get_viewport().get_mouse_position()
				_sec_from = at
				_sec_drag = false
				return true
			_commit_secure(at, _secure_r, _secure_thing_under())
			return true
		MOUSE_BUTTON_WHEEL_UP:
			if secure:
				_secure_r = minf(_secure_r + SECURE_STEP, 
					FIELD_ORDER.max_radius(selected_men.size()))
				return true
		MOUSE_BUTTON_WHEEL_DOWN:
			if secure:
				_secure_r = maxf(_secure_r - SECURE_STEP, FIELD_ORDER.SECURE_MIN_R)
				return true
	return false



func _sec_motion() -> void :
	if get_viewport().get_mouse_position().distance_to(_sec_press) < BOX_MIN * 2.0:
		return
	var g: = _ground_under_mouse()
	if g == Vector3.INF:
		return
	_sec_drag = true
	_secure_r = clampf(Vector2(g.x - _sec_from.x, g.z - _sec_from.z).length(), 
		FIELD_ORDER.SECURE_MIN_R, FIELD_ORDER.max_radius(maxi(_secure_cap(), 1)))



func _secure_thing_under():
	var h = _hover_garrison_target()
	return h if h is BuildingGen.Building and not h.fallen else null


func _commit_attack(at: Vector3) -> void :
	_end_placing()
	if at == Vector3.INF:
		return
	at = _attack_point(at)
	if Net.puppet():
		_net_send("_order_attack", [at])
		_say(RadioChatter.Act.ATTACK)
		return
	if _order_attack(at):
		_say(RadioChatter.Act.ATTACK)





func _attack_point(at: Vector3) -> Vector3:
	if net_mouse != null:
		return at
	var f: = _capture_target()
	if f != null:
		return Vector3(f.global_position.x, 0.0, f.global_position.z)
	var t = _attack_target_under_mouse()
	if t is BuildingGen.Building and not t.fallen:
		return Vector3(t.centre.x, 0.0, t.centre.z)
	var h = _hover_garrison_target()
	if h is BuildingGen.Building and not h.fallen:
		return Vector3(h.centre.x, 0.0, h.centre.z)
	return at


func _commit_secure(at: Vector3, r: float, thing) -> void :
	var lay: = _placing == Placing.AMBUSH
	_end_placing()
	if at == Vector3.INF:
		return
	if Net.puppet():
		_net_send("_order_secure", [at, r, thing, lay])
		_say(RadioChatter.Act.MOVE)
		return
	if _order_secure(at, r, thing, lay):
		_say(RadioChatter.Act.MOVE)





func _order_attack(at: Vector3) -> bool:
	_prune_selection()
	if go_codes != null and go_codes.take("_order_attack", [at]):
		return true
	if at == Vector3.INF or selected_men.is_empty() or game == null:
		return false
	var fos: Array = FIELD_ORDER.give_attack(game, team, selected_men, held_squads(), at)
	_order_vehicles_to(at)
	return not fos.is_empty()




func _order_secure(at: Vector3, r: float, thing, lay: bool) -> bool:
	_prune_selection()
	if go_codes != null and go_codes.take("_order_secure", [at, r, thing, lay]):
		return true
	if at == Vector3.INF or selected_men.is_empty() or game == null:
		return false
	if lay and not SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
		lay = false
	r = clampf(r, FIELD_ORDER.SECURE_MIN_R, FIELD_ORDER.max_radius(selected_men.size()))
	if thing != null and not (thing is BuildingGen.Building and not thing.fallen):
		thing = null
	var fos: Array = FIELD_ORDER.give_secure(game, team, selected_men, held_squads(), at, 
		r, thing, lay)
	_order_vehicles_to(at)
	return not fos.is_empty()












func _secure_plan(at: Vector3, r: float, men_in: Array, thing = null) -> Array:
	var out: Array = []
	if at == Vector3.INF or game == null:
		return out
	var men: Array = []
	for m in men_in:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
		and not m.body.dead and not m.body.downed:
			men.append(m)
	if men.is_empty():
		return out
	var c: = Vector3(at.x, 0.0, at.z)
	var face: = _default_face(c, men)
	var bodies: = {}
	for m in men:
		bodies[m.body] = true

	var cand: Array = []
	if thing != null and thing is BuildingGen.Building:



		if thing.get("block") != null and not BLOCK_TAKE.old:
			var blk = thing.block
			for slot in BLOCK_TAKE.slots(blk, men.size(), bodies.keys(), BlockView.NONE, c):
				var up: float = 11.0 if blk.layout.storey_of_y(slot.position.y) >= blk.storeys else 10.0
				cand.append([up + _covers_from(slot, face), slot.position, slot, "window", thing])
		for slot in _window_slots(thing):
			cand.append([9.0, slot.position, slot, "window", thing])
		for d in _door_spots(thing):
			cand.append([4.0, d, null, "window", thing])
	else:
		for n in game.nests:
			if not is_instance_valid(n) or n.team != team or n.manned()\
			or Vector2(n.global_position.x - c.x, n.global_position.z - c.z).length() > r:
				continue
			cand.append([14.0, n.global_position, null, "nest", n])
		for t in game.towers:
			if not is_instance_valid(t) or not t.built or t.fallen or t.team != team:
				continue
			var foot: Vector3 = t.ladder_foot()
			if Vector2(foot.x - c.x, foot.z - c.z).length() > r:
				continue
			for slot in t.roof_slots(men):
				cand.append([11.0, slot.position, slot, "tower", t])
		var arena = game.get("arena")
		if arena != null:
			for b in arena.buildings:
				if not (b is BuildingGen.Building) or b.fallen\
				or Vector2(b.centre.x - c.x, b.centre.z - c.z).length() > r:
					continue
				for slot in _window_slots(b):
					cand.append([7.0 + _covers_from(slot, face), slot.position, slot, 
						"window", b])
		if game.cover != null:
			for p: CoverPoint in game.cover.near(c, r, team):
				if not p.is_valid() or p.upper or p.window or p.carrier != null:
					continue
				if p.reserved_by != null and is_instance_valid(p.reserved_by)\
				and not bodies.has(p.reserved_by):
					continue
				if Vector2(p.position.x - c.x, p.position.z - c.z).length() > r:
					continue
				var base: = 9.0 if p.kind == CoverPoint.Kind.TRENCH else 5.0
				cand.append([base + _covers_from(p, face) * 2.0, p.position, p, "cover", null])
	cand.sort_custom( func(a, b): return a[0] > b[0])


	var teams: = _plan_teams(men)
	if teams.size() >= 2:
		var tp: = _team_plan(cand, teams, c, r, face, thing)
		if not tp.is_empty():
			return tp
	var free: = men.duplicate()
	var taken: Array = []
	for e in cand:
		if free.is_empty():
			break
		var pos: Vector3 = e[1]
		var crowded: = false
		if e[3] != "window":
			for q in taken:
				if (q as Vector3).distance_to(pos) < 2.2:
					crowded = true
					break
		if crowded:
			continue
		var bi: = 0
		var bd: = INF
		for i in free.size():
			var d: float = free[i].body.global_position.distance_squared_to(pos)
			if d < bd:
				bd = d
				bi = i
		var m = free[bi]
		free.remove_at(bi)
		taken.append(pos)
		var f: = face
		if e[2] != null:
			var nn: Vector3 = - (e[2] as CoverPoint).normal
			nn.y = 0.0
			if nn.length_squared() > 0.01:
				f = nn.normalized()
		out.append([m, e[2], pos, f, e[3], e[4]])


	var n_open: = free.size()
	for k in n_open:
		var rr: = maxf(r * 0.5, 2.0)
		var a: = (float(k) - float(n_open - 1) * 0.5) * (OPEN_SPACING * 1.2 / rr)
		var p: = c + face.rotated(Vector3.UP, a) * rr
		out.append([free[k], null, _standable(p, c), face, "open", null])
	return out














func _plan_teams(men: Array) -> Array:
	if not Squad.fire_teams_on or men.size() < Squad.TEAM_SPLIT_AT:
		return []
	var sq = null
	var one: = true
	for m in men:
		if sq == null:
			sq = m.squad
		elif m.squad != sq:
			one = false
	var by: = {}
	if one and sq != null and is_instance_valid(sq) and sq.team_count >= 2:
		for m in men:
			var t: int = sq.team_index(m)
			if not by.has(t):
				by[t] = []
			(by[t] as Array).append(m)
	else:
		var k: = Squad.teams_for(men.size(), 1)
		if k < 2:
			return []
		var ldr = null
		for m in men:
			if ldr == null or Squad._outranks(m, ldr):
				ldr = m
		var d: Dictionary = Squad.deal_men(men, k, ldr)
		for m in men:
			var t: int = int(d.team.get(m, 0))
			if not by.has(t):
				by[t] = []
			(by[t] as Array).append(m)
	var keys: Array = by.keys()
	keys.sort()
	var out: Array = []
	for t in keys:
		if not (by[t] as Array).is_empty():
			out.append(by[t])
	return out if out.size() >= 2 else []











const POS_R: = 8.0
const POS_SHORT: = 2.5
const POS_MAX: = 8

static var team_log: = UserArgs.args.has("--teamlog")


func _team_plan(cand: Array, teams: Array, c: Vector3, r: float, face: Vector3, thing) -> Array:
	var poss: Array = []
	if thing != null:
		var front: Array = []
		var back: Array = []
		for e in cand:
			var f: = face
			if e[2] != null:
				f = _slot_face(e[2] as CoverPoint, face)
			(front if f.dot(face) >= 0.0 else back).append(e)
		if front.is_empty() or back.is_empty():
			var across: = Vector3( - face.z, 0.0, face.x)
			front.clear()
			back.clear()
			for e in cand:
				var f: = face
				if e[2] != null:
					f = _slot_face(e[2] as CoverPoint, face)
				(front if f.dot(across) >= 0.0 else back).append(e)
		for grp in [front, back]:
			if not grp.is_empty():
				poss.append(_pos_of(grp, face))
	else:
		var by_thing: = {}
		var loose: Array = []
		for e in cand:
			if e[4] != null and (e[3] == "window" or e[3] == "tower"):
				if not by_thing.has(e[4]):
					by_thing[e[4]] = []
				(by_thing[e[4]] as Array).append(e)
			else:
				loose.append(e)
		for k in by_thing:
			poss.append(_pos_of(by_thing[k], face))


		var used: = {}
		for e in loose:
			if used.has(e):
				continue
			if e[3] == "nest":
				var near_p = null
				var near_d: = POS_R * 1.5
				for P in poss:
					var d: = _flat_dist(P.mid, e[1])
					if d < near_d:
						near_d = d
						near_p = P
				if near_p != null:
					(near_p.cands as Array).append(e)
					used[e] = true
					continue
			var grp: Array = [e]
			used[e] = true
			for o in loose:
				if not used.has(o) and _flat_dist(o[1], e[1]) <= POS_R:
					grp.append(o)
					used[o] = true
			poss.append(_pos_of(grp, face))
	if poss.size() < teams.size():
		return []
	for P in poss:
		(P.cands as Array).sort_custom( func(a, b): return a[0] > b[0])

	var big: = 0
	for t in teams:
		big = maxi(big, (t as Array).size())
	poss.sort_custom( func(a, b): return _pos_q(a, big) > _pos_q(b, big))
	poss = poss.slice(0, POS_MAX)
	var pick: = _pos_pick(poss, teams)
	if team_log:
		var row: Array = []
		for i in poss.size():
			var P: Dictionary = poss[i]
			var kinds: = {}
			for e in P.cands:
				kinds[e[3]] = int(kinds.get(e[3], 0)) + 1
			row.append("#%d%s q%.1f n%d %s @(%.0f,%.0f) f(%.1f,%.1f)" % [i, "*" if pick.has(i) else "", 
				_pos_q(P, big), (P.cands as Array).size(), str(kinds), P.mid.x, P.mid.z, P.face.x, P.face.z])
		print("[teamplan] %d teams %s at (%.0f,%.0f) r%.0f: %s" % [teams.size(), 
			str(teams.map( func(t): return (t as Array).size())), c.x, c.z, r, " | ".join(row)])
	if pick.is_empty():
		return []
	var out: Array = []
	var taken: = {}
	var spots: Array = []
	for ti in teams.size():
		var men: Array = (teams[ti] as Array).duplicate()
		var P: Dictionary = poss[pick[ti]]

		var near: Array = (P.cands as Array).duplicate()
		for oi in poss.size():
			if pick.has(oi) or oi == pick[ti]:
				continue
			for e in poss[oi].cands:
				if _flat_dist(e[1], P.mid) <= POS_R * 1.75:
					near.append(e)
		for e in near:
			if men.is_empty():
				break
			if taken.has(e):
				continue
			var pos: Vector3 = e[1]
			var crowded: = false
			if e[3] != "window":
				for q in spots:
					if (q as Vector3).distance_to(pos) < 2.2:
						crowded = true
						break
			if crowded:
				continue
			var bi: = 0
			var bd: = INF
			for i in men.size():
				var d: float = men[i].body.global_position.distance_squared_to(pos)
				if d < bd:
					bd = d
					bi = i
			var m = men[bi]
			men.remove_at(bi)
			taken[e] = true
			spots.append(pos)
			var f: = face
			if e[2] != null:
				f = _slot_face(e[2] as CoverPoint, face)
			out.append([m, e[2], pos, f, e[3], e[4]])

		var n_open: = men.size()
		var tf: Vector3 = P.face
		for k in n_open:
			var a: = (float(k) - float(n_open - 1) * 0.5) * (OPEN_SPACING * 1.2 / 6.0)
			var p: Vector3 = P.mid + tf.rotated(Vector3.UP, a) * 4.0
			if _flat_dist(p, c) > r:
				p = c + Vector3(p.x - c.x, 0.0, p.z - c.z).normalized() * r * 0.9
			out.append([men[k], null, _standable(p, c), tf, "open", null])
	return out


func _pos_of(grp: Array, face: Vector3) -> Dictionary:
	var mid: = Vector3.ZERO
	var f: = Vector3.ZERO
	for e in grp:
		mid += e[1]
		f += _slot_face(e[2] as CoverPoint, face) if e[2] != null else face
	mid /= float(grp.size())
	f.y = 0.0
	return {"cands": grp, "mid": Vector3(mid.x, 0.0, mid.z), 
		"face": f.normalized() if f.length_squared() > 0.01 else face}




func _pos_q(P: Dictionary, n: int) -> float:
	var cs: Array = P.cands
	var k: = mini(n, cs.size())
	var sum: = 0.0
	for i in k:
		sum += float(cs[i][0])
	return sum / float(maxi(n, 1)) - POS_SHORT * float(maxi(0, n - cs.size())) / float(maxi(n, 1))



func _pos_pick(poss: Array, teams: Array) -> Array:
	var nt: = teams.size()
	var best: Array = []
	var best_k: = - INF
	for a in poss.size():
		for b in poss.size():
			if b == a:
				continue
			if nt == 2:
				var k: = _pos_q(poss[a], (teams[0] as Array).size())\
				+ _pos_q(poss[b], (teams[1] as Array).size()) + _pos_pair(poss[a], poss[b])
				if k > best_k:
					best_k = k
					best = [a, b]
				continue
			for d in poss.size():
				if d == a or d == b:
					continue
				var k: = _pos_q(poss[a], (teams[0] as Array).size())\
				+ _pos_q(poss[b], (teams[1] as Array).size())\
				+ _pos_q(poss[d], (teams[2] as Array).size())\
				+ (_pos_pair(poss[a], poss[b]) + _pos_pair(poss[a], poss[d])
					+ _pos_pair(poss[b], poss[d])) * 0.67
				if k > best_k:
					best_k = k
					best = [a, b, d]
	return best




func _pos_pair(P: Dictionary, Q: Dictionary) -> float:
	var d: = _flat_dist(P.mid, Q.mid)
	var k: = 0.0
	if d < 9.0:
		k -= 3.0
	elif d > Squad.TEAM_SUPPORT_R:
		k -= (d - Squad.TEAM_SUPPORT_R) * 0.12
	k += 1.6 * (1.0 - maxf(0.0, (P.face as Vector3).dot(Q.face)))
	var mp = game.map if game != null else null
	if mp != null and mp.has_method("sight_clear")\
	and mp.sight_clear(P.mid + Vector3.UP * 1.5, Q.mid + Vector3.UP * 1.5):
		k += 1.0
	return k


static func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()




func _covers_from(p: CoverPoint, face: Vector3) -> float:
	var nn: Vector3 = - p.normal
	nn.y = 0.0
	if nn.length_squared() < 0.01 or face.length_squared() < 0.01:
		return 0.0
	return nn.normalized().dot(face)






func _update_secure_ghosts(men: Array) -> bool:
	if _ghosts == null:
		return false
	var at: = _sec_from if (_sec_press != Vector2.INF and _sec_drag) else _ground_under_mouse()
	if at == Vector3.INF or (net_mouse == null and _sec_press == Vector2.INF
			and get_viewport().gui_get_hovered_control() != null):
		_ghosts.hide_spots()
		return false
	var thing = null if _sec_drag else _secure_thing_under()
	var key: = _men_key(men)
	var r: = clampf(_secure_r, FIELD_ORDER.SECURE_MIN_R, 
		FIELD_ORDER.max_radius(maxi(men.size(), 1)))
	var now: = Time.get_ticks_msec()
	if _sec_plan.is_empty() or _sec_plan_sel != key or _sec_plan_thing != thing\
	or absf(_sec_plan_r - r) > 0.5\
	or Vector2(_sec_plan_at.x - at.x, _sec_plan_at.z - at.z).length() > GHOST_REPLAN\
	or now - _sec_plan_ms > GHOST_STALE_MS:
		var t0: = Time.get_ticks_usec()
		_sec_plan = _secure_plan(at, r, men, thing)
		secure_plan_us = Time.get_ticks_usec() - t0
		_sec_plan_at = at
		_sec_plan_r = r
		_sec_plan_sel = key
		_sec_plan_ms = now
		_sec_plan_thing = thing
	var spots: Array = []
	for e in _sec_plan:
		spots.append([e[2], e[3]])
	_ghosts.use_faction(Game.faction_of(team))
	_ghosts.show_spots(spots)
	return true






func _draw_placing(im: ImmediateMesh) -> void :
	if _placing == Placing.ATTACK:
		var at: = _ground_under_mouse()
		if at == Vector3.INF:
			return
		var d: = Vector3(at.x, 0.09, at.z)
		if _ink != null:

			var red: = _ink.ink(OrderInk.Ink.ATTACK)
			for m in selected_men:
				if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
					_ink.want(m.body.global_position + Vector3.UP * 0.07, d, red, OrderInk.Mark.GOAL, -1, false)
			_ink.flush()
			_ink.mark(d, OrderInk.Mark.GOAL, red)
			return
		for m in selected_men:
			if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
				continue
			_line_begin(im)
			im.surface_set_color(ORDER_RED_FAINT)
			im.surface_add_vertex(m.body.global_position + Vector3.UP * 0.07)
			im.surface_set_color(ORDER_RED)
			im.surface_add_vertex(d)
		_ring(im, d, 1.1, ORDER_RED)
		_ring(im, d, 0.7, ORDER_RED)
		_ring(im, d, 1.16, Color(ORDER_RED, 0.4))
		return
	_draw_secure_preview(im)





func _draw_secure_preview(im: ImmediateMesh) -> void :
	var dragging: = _sec_press != Vector2.INF and _sec_drag
	var c: = _sec_from if dragging else _ground_under_mouse()
	if c == Vector3.INF:
		return
	var r: = clampf(_secure_r, FIELD_ORDER.SECURE_MIN_R, 
		FIELD_ORDER.max_radius(maxi(_secure_cap(), 1)))
	var thing = null if dragging else _secure_thing_under()
	if thing != null:
		c = Vector3(thing.centre.x, 0.0, thing.centre.z)
		r = FIELD_ORDER._house_r(thing)
	var col: = SECURE_COL
	_area_ring(im, c, r, col)
	var cc: = Vector3(c.x, 0.12, c.z)
	_ring(im, cc, r * 1.012, Color(col, col.a * 0.55))
	_ring(im, cc, r * 0.988, Color(col, col.a * 0.55))
	if dragging:
		var g: = _ground_under_mouse()
		if g != Vector3.INF:
			_line_begin(im)
			im.surface_set_color(Color(col, 0.3))
			im.surface_add_vertex(cc)
			im.surface_set_color(col)
			im.surface_add_vertex(Vector3(g.x, 0.12, g.z))











static var waypoints_on: = not UserArgs.args.has("--nowaypoints")




static var shift_select_on: = not UserArgs.args.has("--noshiftselect")

static var shift_queue_on: = not UserArgs.args.has("--noshiftqueue")
var _shift_press: = Vector2.INF

const MAN_PICK: = preload("res://scripts/ui/man_pick.gd")


func _queue_click() -> bool:
	_prune_selection()
	if selected_men.is_empty() and selected_vehicles.is_empty():
		return false
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return false
	if Net.puppet():
		_net_send("_queue_move", [at])
		_say(RadioChatter.Act.MOVE)
		return true
	_queue_move(at)
	_say(RadioChatter.Act.MOVE)
	return true





func _queue_move(at: Vector3) -> void :
	_prune_selection()
	if at == Vector3.INF or game == null:
		return

	if riders_stay_on and not _riders_off:
		var riders: = _riders_held()
		if not riders.is_empty():
			var keep_men: = selected_men
			var keep_hulls: = selected_vehicles
			var keep_named = net_held
			selected_men = keep_men.filter( func(m): return not riders.has(m))
			var with: Array = keep_hulls.duplicate()
			for m in riders:
				if not with.has(riders[m]):
					with.append(riders[m])
			selected_vehicles = with
			net_held = _net_held_less(riders)
			_riders_off = true
			_queue_move(at)
			_riders_off = false
			selected_men = keep_men
			selected_vehicles = keep_hulls
			net_held = keep_named
			riders_kept += 1
			return
	var to: = Vector3(at.x, 0.0, at.z)



	var freed: = {}
	for m in selected_men:
		if is_instance_valid(m) and m.field_order != null and is_instance_valid(m.field_order):
			freed[m] = true
			if not m.field_order.party and m.field_order.squad == m.squad\
			and not m.field_order.solos.has(m):
				freed[m.squad] = true
				m.field_order.let_squad_go()
			else:
				m.field_order.release(m)
	var in_squads: = {}
	for sq in held_squads():

		if sq.standing == STANDING.Kind.DIRECT:
			continue
		for m in sq.alive():
			in_squads[m] = true
		var going: bool = sq.cmd == Squad.Cmd.MOVE and sq.drill != null and not sq.drill.firm\
		and sq.field_order == null and not freed.has(sq)
		if going:
			if sq.waypoints.size() < SoldierBrain.WAYPOINTS_MAX:
				sq.waypoints.append(to)
		else:

			var on_job: = OwnJob.keep(sq)
			sq.sent_alone.clear()
			for m in on_job:
				sq.sent_alone[m] = true
			sq.order_move(to)
	var loose: Array = []
	for m in selected_men:
		if is_instance_valid(m) and m.body != null and not in_squads.has(m):
			loose.append(m)
	if not loose.is_empty():
		for e in _men_plan(to, loose):
			var m = e[0]
			if not is_instance_valid(m):
				continue
			var slot: CoverPoint = e[1]
			if (m._obeying() or not m.waypoints.is_empty()) and not freed.has(m):
				if m.waypoints.size() < SoldierBrain.WAYPOINTS_MAX:
					m.waypoints.append([e[2] if slot == null else slot.position, slot])
			elif m.direct_on:
				DIRECT.send(m, e[2], slot)
			else:
				m.take_order(slot.position if slot != null else e[2], slot, 
					SoldierBrain.ORDER_COVER_RADIUS, true)
	var idle: Array = []
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		if v.has_orders():
			if v.route_queue.size() < SoldierBrain.WAYPOINTS_MAX:
				v.route_queue.append(to)
		else:
			idle.append(v)
	if not idle.is_empty():
		var held: = selected_vehicles
		selected_vehicles = idle
		_order_vehicles_to(to)
		selected_vehicles = held




func _draw_routes(im: ImmediateMesh) -> void :
	if _ink != null:
		_ink.routes(self)
		return
	var col: = Color(MAN_ORDER_COL, MAN_ORDER_COL.a * 0.8)
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null or m.waypoints.is_empty():
			continue
		var from: Vector3 = m.order_at if m.has_order() else m.body.global_position
		for w in m.waypoints:
			var p: Vector3 = w[0]
			_route_leg(im, from, p, col)
			from = p
	if squads_on:
		for sq in held_squads():
			if sq.waypoints.is_empty():
				continue
			var from: Vector3 = sq.cmd_at
			for p in sq.waypoints:
				_route_leg(im, from, p, SEL_COL)
				from = p
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead or v.route_queue.is_empty():
			continue
		var from: Vector3 = v.order_point()
		if from == Vector3.INF:
			from = v.global_position
		for p in v.route_queue:
			_route_leg(im, from, p, VEHICLE_ORDER_COL)
			from = p


func _route_leg(im: ImmediateMesh, a: Vector3, b: Vector3, col: Color) -> void :
	var p: = Vector3(a.x, 0.1, a.z)
	var q: = Vector3(b.x, 0.1, b.z)
	_line_begin(im)
	im.surface_set_color(Color(col, col.a * 0.6))
	im.surface_add_vertex(p)
	im.surface_set_color(col)
	im.surface_add_vertex(q)
	_ring(im, q, 0.32, col)




func _shift_click(e: InputEventMouseButton) -> bool:
	if not shift_select_on or build_mode or e.button_index != MOUSE_BUTTON_LEFT:
		return false
	if e.pressed:
		_shift_press = get_viewport().get_mouse_position()
		return false
	if _shift_press == Vector2.INF:
		return false
	var moved: = get_viewport().get_mouse_position().distance_to(_shift_press)
	_shift_press = Vector2.INF
	if moved >= BOX_MIN:
		return false



	if MAN_PICK.click(self, get_viewport().get_mouse_position()):
		return true
	if _man_under_mouse() == null and _vehicle_under_mouse() == null:
		return false
	_click_select(get_viewport().get_mouse_position(), true)
	return true





func _defend_press_on(to: Vector3) -> bool:
	if to == Vector3.INF or build_mode:
		return false


	var men: = not selected_men.is_empty()\
	and (_any_defending(selected_men) or not held_recons().is_empty())
	var hulls: = _hulls_face_at(to)
	if not men and not hulls:
		return false
	_defend_press = to
	_defend_screen = get_viewport().get_mouse_position()
	_defend_face = Vector3.ZERO
	_defend_hulls = hulls
	_defend_ms = Time.get_ticks_msec()
	_arrival_cache.clear()
	return true






func _hulls_face_at(to: Vector3) -> bool:
	if not hull_face_on or to == Vector3.INF:
		return false
	var any: = false
	for v in selected_vehicles:

		if is_instance_valid(v) and not v.dead and (v.can_face() or (face_all_on and v.heli == null)):
			any = true
			break
	if not any:
		return false
	if _on_river(to) and _held_bridge_tank(to) != null:
		return false
	return not (game.has_method("pit_at") and game.pit_at(to, team) != null)





func _defend_motion() -> void :

	if order_drag != null and order_drag.motion():
		return
	if get_viewport().get_mouse_position().distance_to(_defend_screen) < BOX_MIN * 2.0:
		return
	var g: = _ground_under_mouse()
	if g == Vector3.INF:
		return
	var d: = Vector3(g.x - _defend_press.x, 0.0, g.z - _defend_press.z)
	if d.length() > 1.0:
		_defend_face = d.normalized()





func _defend_release() -> void :

	if order_drag != null and order_drag.release():
		return
	var at: = _defend_press
	var face: = _defend_face
	var hulls: = _defend_hulls
	_defend_press = Vector3.INF
	_defend_screen = Vector2.INF
	_defend_face = Vector3.ZERO
	_defend_hulls = false
	if at == Vector3.INF:
		return

	if selected_men.is_empty():
		hull_hand(hulls and face != Vector3.ZERO)
	_order_men_to(at, face)
	_order_vehicles_to(at, face if hulls else Vector3.ZERO)
	_say(RadioChatter.Act.MOVE)






const HULL_GHOST_STALE_MS: = 250


func _update_hull_ghosts() -> void :
	if _hull_ghosts == null:
		return
	var face: = _defend_face
	var now: = Time.get_ticks_msec()

	var held: bool = face_all_on and face == Vector3.ZERO and now - _defend_ms >= HOLD_GHOST_MS
	if spectating or not _defend_hulls or _defend_press == Vector3.INF\
	or (face == Vector3.ZERO and not held):
		if not _hull_ghost_plan.is_empty():
			_hull_ghost_plan = []
			_hull_ghosts.hide_spots()
		return
	if _hull_ghost_plan.is_empty() or (face == Vector3.ZERO) != (_hull_ghost_face == Vector3.ZERO)\
	or (face != Vector3.ZERO and face.angle_to(_hull_ghost_face) > 0.004)\
	or now - _hull_ghost_ms > HULL_GHOST_STALE_MS:
		var sent: = _hulls_sent()
		_hull_ghost_plan = _plain_plan(_defend_press, sent) if face == Vector3.ZERO\
		else _hull_plan(_defend_press, sent, face)
		_hull_ghost_face = face
		_hull_ghost_ms = now
	var spots: Array = []
	for e in _hull_ghost_plan:


		if not is_instance_valid(e[0]) or e[0].dead:
			continue
		var v: Vehicle = e[0]
		spots.append([v, e[1], _hull_ghost_turn(v, e[1], face)
			if face_all_on else (face if v.can_face() else _hull_arrival(v, e[1]))])
	_hull_ghosts.show_spots(spots)





func _plain_plan(to: Vector3, hulls_in: Array) -> Array:
	var c: = Vector3(to.x, 0.0, to.z)
	var hulls: Array = []
	for v in hulls_in:
		if is_instance_valid(v) and not v.dead:
			hulls.append(v)
	hulls.sort_custom( func(x, y):
		return x.global_position.distance_squared_to(c) < y.global_position.distance_squared_to(c))
	var out: Array = []
	for i in hulls.size():
		if hulls[i].heli == null:
			out.append([hulls[i], c if hulls.size() == 1 else _hull_spot(c, i), Vector3.INF])
	return out




func _hulls_sent() -> Array:
	var out: Array = []
	var sqs: Array = held_squads() if squads_on else []
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		if squads_on and not sqs.is_empty():
			var hsq = SQUAD_BOOK.squad_of_hull(game, v)
			if hsq != null and sqs.has(hsq):
				continue
		out.append(v)
	return out




static func _hull_arrival(v: Vehicle, spot: Vector3) -> Vector3:
	var d: = Vector3(spot.x - v.global_position.x, 0.0, spot.z - v.global_position.z)
	if d.length_squared() > 1.0:
		return d.normalized()
	var nose: = - v.global_transform.basis.z
	nose.y = 0.0
	return nose.normalized() if nose.length_squared() > 0.001 else Vector3.FORWARD





const GHOST_REPLAN: = 0.3
const GHOST_STALE_MS: = 400







func _update_ghosts(busy: bool) -> void :

	standing_preview_up = false

	if atgm_drag != null and atgm_drag.pressing and atgm_drag.dragged and _ghosts != null:
		_ghosts.use_faction(Game.faction_of(team))
		_ghosts.show_spots(atgm_drag.ghost_spots())
		return
	if _placing == Placing.SECURE or _placing == Placing.AMBUSH:
		_update_secure_ghosts(selected_men)
		return


	if _standing_pressed or ( not _standing_secure_men().is_empty()
			and _plain_click_point(busy) != Vector3.INF):
		standing_preview_up = _update_secure_ghosts(_standing_secure_men())
		return


	if order_drag != null and order_drag.on and order_drag.line and _ghosts != null:
		_ghosts.use_faction(Game.faction_of(team))
		_ghosts.show_spots(order_drag.ghost_spots())
		return
	var at: = _ghost_point(busy)
	if at != Vector3.INF and CommandLayout.on and _defend_press == Vector3.INF and order_drag_of().hands_back():
		at = Vector3.INF
	if at == Vector3.INF:
		if not _ghost_plan.is_empty():
			_ghost_plan = []
			_ghost_at = Vector3.INF
		if _ghosts != null:
			_ghosts.hide_spots()
		return
	var face: = _defend_face if _defend_press != Vector3.INF else Vector3.ZERO
	var key: = _selection_key()
	var now: = Time.get_ticks_msec()
	if _ghost_plan.is_empty() or _ghost_sel != key or not _ghost_face.is_equal_approx(face)\
	or Vector2(_ghost_at.x - at.x, _ghost_at.z - at.z).length() > GHOST_REPLAN\
	or now - _ghost_ms > GHOST_STALE_MS:
		var t0: = Time.get_ticks_usec()
		_ghost_plan = _ghost_men_plan(at, face)
		ghost_plan_us = Time.get_ticks_usec() - t0
		_ghost_at = at
		_ghost_face = face
		_ghost_sel = key
		_ghost_ms = now
	var spots: Array = []
	for e in _ghost_plan:
		if is_instance_valid(e[0]) and SoldierBrain.posts(e[0].stance):
			spots.append([e[2], e[3], SoldierBrain.DIRECT_STANCE.ghost_pose(e[0])])
	_ghosts.use_faction(Game.faction_of(team))
	_ghosts.show_spots(spots)



var ghost_plan_us: = 0






func _ghost_point(busy: bool) -> Vector3:
	if spectating or build_mode or _ghosts == null or selected_men.is_empty()\
	or not _any_defending(selected_men):
		return Vector3.INF
	if _defend_press != Vector3.INF:
		return _defend_press
	return _plain_click_point(busy)






func _plain_click_point(busy: bool) -> Vector3:
	if busy or _boxing or _picking != null or _aiming != null or not _dropping.is_empty()\
	or _strike or _fire_press != Vector2.INF or (direct_plan != null and direct_plan.is_open()):
		return Vector3.INF
	if (_stance_menu != null and _stance_menu.is_open())\
	or (_ride_menu != null and _ride_menu.is_open())\
	or (_fort_menu != null and _fort_menu.is_open())\
	or (_build_ring != null and _build_ring.open):
		return Vector3.INF


	if net_mouse == null and get_viewport().gui_get_hovered_control() != null:
		return Vector3.INF
	var who = _man_under_mouse() if net_mouse == null else null
	if who != null and selected_men.has(who):
		return Vector3.INF
	if net_mouse == null and (_mountable_under_mouse() != null
			or _nest_under_mouse() != null or _capture_target() != null):
		return Vector3.INF
	return _ground_under_mouse()




const GHOST_DISC_SEGS: = 28


func _ghost_disc(im: ImmediateMesh, at: Vector3, r: float, col: Color) -> void :
	var inner: = Color(col, 0.04)
	var outer: = Color(col, 0.26)
	var r0: = r * 0.55
	for i in GHOST_DISC_SEGS:
		var a0: = TAU * float(i) / float(GHOST_DISC_SEGS)
		var a1: = TAU * float(i + 1) / float(GHOST_DISC_SEGS)
		var d0: = Vector3(cos(a0), 0.0, sin(a0))
		var d1: = Vector3(cos(a1), 0.0, sin(a1))
		for q in [[at, inner], [at + d0 * r0, inner], [at + d1 * r0, inner], 
				[at + d0 * r0, inner], [at + d0 * r, outer], [at + d1 * r, outer], 
				[at + d0 * r0, inner], [at + d1 * r, outer], [at + d1 * r0, inner]]:
			im.surface_set_color(q[1])
			im.surface_add_vertex(q[0])





func _post_mark(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	_ring(im, at, 0.42, col)
	_line_begin(im)
	for k in 4:
		var a: = PI * 0.25 + PI * 0.5 * float(k)
		var d: = Vector3(cos(a), 0.0, sin(a))
		im.surface_set_color(col)
		im.surface_add_vertex(at + d * 0.52)
		im.surface_set_color(col)
		im.surface_add_vertex(at + d * 0.8)





func _draw_stance_chip() -> void :
	if _ghosts == null or not _ghosts.is_up() or spectating or _ui_overlay == null:
		return
	var n: = 0


	var st: = -1

	var direct: = false
	for e in _ghost_plan:
		if is_instance_valid(e[0]) and SoldierBrain.posts(e[0].stance):
			n += 1
			st = e[0].stance if st == -1 or st == e[0].stance\
			else SoldierBrain.Stance.DEFEND
			direct = direct or e[0].direct_on
	if n == 0:
		return

	if direct and CommandLayout.on:
		return
	Dossier.type()
	var word: String = "DIRECT" if direct else StanceMenu.WORDS[st]
	if direct:
		st = StanceMenu.DIRECT_ON
	var num: = str(n)
	var w: = Dossier.width(Dossier.caps_font, word, 10)
	var wn: = Dossier.width(Dossier.caps_font, num, 10)
	var mp: = get_viewport().get_mouse_position()



	var cam: Camera3D = game.view_camera() if game != null else null
	if net_mouse != null and cam != null and net_mouse[0] is Vector3\
	and net_mouse[0] != Vector3.INF:
		mp = cam.unproject_position(net_mouse[0])
	var r: = Rect2(mp + Vector2(20.0, 30.0), Vector2(w + wn + 38.0, 20.0))
	Dossier.tab_glass(_ui_overlay, r, true)
	StanceMenu.glyph(_ui_overlay, st, 
		r.position + Vector2(11.0, 10.0), 5.0, WORLD_WORDS.men_flat(Color(MAN_COL, 0.95)), 1.3)
	Dossier.words(_ui_overlay, Dossier.caps_font, r.position + Vector2(21.0, 14.0), word, 10, 
		Dossier.INK)
	Dossier.words(_ui_overlay, Dossier.caps_font, Vector2(r.end.x - 7.0, r.position.y + 14.0), 
		num, 10, Dossier.MUTE, true)
























func order_tunnel(down: bool, hatch: TunnelEntrance = null) -> int:
	if game == null or game.get("tunnels") == null or not TunnelNet.enabled:
		return 0
	_prune_selection()
	var men: Array = []
	var centre: = Vector3.ZERO
	for m in selected_men:
		if m == null or not is_instance_valid(m) or m.body == null or m.body.dead:
			continue
		if m.body.below == down:
			continue
		men.append(m)
		centre += m.body.global_position
	if men.is_empty():
		return 0
	centre /= float(men.size())
	var tn: TunnelNet = game.tunnels
	if hatch == null or not is_instance_valid(hatch) or not hatch.built:
		hatch = null
		var best_d: = INF
		for e: TunnelEntrance in tn.entrances:
			if not is_instance_valid(e) or not e.built or not hatch_known(e):
				continue

			if not down:
				var here: Vector2i = tn.cell_near(centre)
				if here == TrenchNet.NONE or tn.cell_route(here, e.cell).is_empty():
					continue
			var d: = Vector2(e.global_position.x - centre.x, e.global_position.z - centre.z).length()
			if d < best_d:
				best_d = d
				hatch = e
	if hatch == null:
		_note_now("NO HATCH TO USE")
		return 0



	var at: Vector3
	if down:
		var fp: Vector3 = hatch.floor_point()
		var away: Vector3 = fp - hatch.ladder_foot()
		away.y = 0.0
		away = away.normalized() if away.length_squared() > 0.0001 else Vector3.BACK
		at = tn.nearest_channel_point(fp + away * 2.2, 0.4)
	else:
		var head: Vector3 = hatch.surface_point()
		var out: Vector3 = head - hatch.global_position
		out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.0001 else Vector3.FORWARD
		at = head + out * 4.0
	var bodies: Array = []
	for m in men:
		bodies.append(m.body)
	hatch.begin_passage(bodies, down)
	var keep: = selected_men
	selected_men = men
	_order_men_to(at)
	selected_men = keep
	return men.size()






func _hatch_under_mouse() -> TunnelEntrance:
	if game == null or game.get("tunnels") == null or not TunnelNet.enabled:
		return null
	return known_hatch_at(_floor_under_mouse())






func known_hatch_at(p: Vector3) -> TunnelEntrance:
	if game == null or game.get("tunnels") == null or not TunnelNet.enabled\
	or p == Vector3.INF:
		return null
	var hatch: TunnelEntrance = game.tunnels.entrance_at(p, -1)
	if hatch == null or not hatch.built or not hatch_known(hatch):
		return null
	return hatch



func hatch_known(hatch: TunnelEntrance) -> bool:
	if hatch == null or not is_instance_valid(hatch) or not hatch.built:
		return false
	if hatch.team == team:
		return true
	var tf = game.tunnels.fog if game != null and game.get("tunnels") != null else null
	return tf == null or tf.hatch_known(hatch, team)













func _hatch_click(hatch: TunnelEntrance) -> bool:
	var way: = _hatch_way(hatch)
	if way == 0:
		return false
	if order_tunnel(way > 0, hatch) <= 0:
		return false
	_say(RadioChatter.Act.MOVE)
	return true







func _hatch_way(hatch: TunnelEntrance) -> int:
	if hatch == null or selected_men.is_empty():
		return 0
	var up: = held_on_storey(false)
	var down: = held_on_storey(true)
	if up == 0 and down == 0:
		return 0
	if up > 0 and down > 0:
		return -1 if bool(game.get("view_below")) else 1
	return 1 if up > 0 else -1









func _hover_hatch_target() -> Array:
	if build_mode or _picking != null or _boxing or selected_men.is_empty():
		return []
	var hatch: = _hatch_under_mouse()
	var way: = _hatch_way(hatch)
	if way == 0:
		return []
	return [hatch, way > 0]




func held_on_storey(below: bool) -> int:
	var n: = 0
	for m in selected_men:
		if m != null and is_instance_valid(m) and m.body != null and not m.body.dead\
		and m.body.below == below:
			n += 1
	return n





func blow_charge(cell: Vector2i) -> bool:
	if game == null or game.get("tunnels") == null:
		return false
	if Net.puppet():
		_net_send("blow_charge", [cell])
		return true
	var f = game.tunnels.fixture_at(cell)
	if not (f is TunnelCharge) or f.team != team or not f.built:
		return false
	var went: bool = game.tunnels.blow_charge(cell)
	if went:
		_note_now("CHARGE BLOWN")
	return went







func _cover_at(to: Vector3, slots: Array) -> bool:
	for p: CoverPoint in slots:
		if Vector2(p.position.x - to.x, p.position.z - to.z).length()\
		<= ORDER_COVER_NEAR:
			return true
	return false

























static var tunnel_orders_on: bool = not UserArgs.args.has("--oldtunnelorder")

static var hatch_up_on: bool = not UserArgs.args.has("--oldhatchclick")










static var trench_walk_on: bool = not UserArgs.args.has("--oldtrenchwalk")




func _order_in_channel(at: Vector3) -> bool:
	if not trench_walk_on or at == Vector3.INF or game == null or game.trench == null or game.trench.runs == null\
	or selected_men.is_empty() or not game.trench.runs.contains(Vector3(at.x, 0.0, at.z)):
		return false
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null or not m.in_trench():
			return false
	return true




func _channel_spots(to: Vector3, n: int) -> Array:
	var out: Array = []
	if not trench_walk_on or n <= 0 or game == null or game.trench == null or game.trench.runs == null:
		return out
	var runs = game.trench.runs
	if not runs.contains(Vector3(to.x, 0.0, to.z)):
		return out
	var sys: int = runs.system_at(Vector2(to.x, to.z))
	out.append(Vector3(to.x, 0.0, to.z))
	var step: = 0.9
	var r: = step
	var gap: = OPEN_SPACING * 0.75
	while out.size() < n and r <= 16.0:
		var k: = int(ceil(TAU * r / step))
		for i in k:
			var a: = TAU * float(i) / float(k)
			var q: = Vector3(to.x + cos(a) * r, 0.0, to.z + sin(a) * r)
			if not runs.contains(q) or runs.system_at(Vector2(q.x, q.z)) != sys:
				continue
			var ok: = true
			for o in out:
				if Vector2(o.x - q.x, o.z - q.z).length() < gap:
					ok = false
					break
			if ok:
				out.append(q)
				if out.size() >= n:
					break
		r += step
	return out






func _order_below(at: Vector3) -> bool:
	if not tunnel_orders_on or at == Vector3.INF or game == null or game.tunnels == null\
	or (game.tunnels.cells as Dictionary).is_empty():
		return false
	if _storey_target(at).y < TunnelNet.BELOW_Y:
		return true



	if hatch_up_on and game.tunnels.entrance_at(at) != null:
		return false
	if selected_men.is_empty() or not game.tunnels.cells.has(game.tunnels.cell_of(at)):
		return false
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null or not m.body.below:
			return false
	return true




func _below_plan(at: Vector3, men_in: Array, face: Vector3) -> Array:
	var out: Array = []
	var tn: TunnelNet = game.tunnels
	var men: Array = []
	for m in men_in:
		if is_instance_valid(m) and m.body != null:
			men.append(m)
	if men.is_empty():
		return out
	var start: Vector2i = tn.cell_of(at)
	if not tn.cells.has(start):
		var best_d: = INF
		for c: Vector2i in tn.cells:
			var w: = tn.centre_of(c)
			var d: = Vector2(w.x - at.x, w.z - at.z).length_squared()
			if d < best_d:
				best_d = d
				start = c
	var order: Array[Vector2i] = [start]
	var seen: = {start: true}
	var i: = 0
	while i < order.size() and order.size() < men.size():
		for d: Vector2i in TrenchNet.DIRS:
			var n: Vector2i = order[i] + d
			if tn.cells.has(n) and not seen.has(n):
				seen[n] = true
				order.append(n)
		i += 1
	men.sort_custom( func(x, y):
		return Vector2(x.body.global_position.x - at.x, x.body.global_position.z - at.z).length_squared()\
		< Vector2(y.body.global_position.x - at.x, y.body.global_position.z - at.z).length_squared())
	var f: = face if face.length_squared() > 0.01 else Vector3.ZERO
	for k in men.size():
		var c: Vector2i = order[mini(k, order.size() - 1)]
		var w: = tn.centre_of(c)

		var p: = Vector3(at.x, TunnelNet.FLOOR, at.z) if k == 0 and c == tn.cell_of(at) else Vector3(w.x, TunnelNet.FLOOR, w.z)
		out.append([men[k], null, p, f])
	return out


func _storey_target(at: Vector3, direct: = false) -> Vector3:

	if game.tunnels != null and game.tunnels.below(at):
		return Vector3(at.x, TunnelNet.FLOOR, at.z)

	if at.y > 1.0 and BlockRoute.block_at(game, at) != null:
		return at

	if at.y > 1.0 and _house_storey(at) != null:
		return at

	if at.y > 1.0 and Parliament.at_upper(at):
		return at
	var flat: = Vector3(at.x, 0.0, at.z)
	if game.arena == null:
		return flat
	var b = game.arena.building_at(flat)
	if b == null:
		return flat
	if _means_upstairs(b, flat, direct or _direct_held()):
		return Vector3(flat.x, b.upper_y, flat.z)
	return flat











static var old_direct_roof: = UserArgs.args.has("--olddirectroof")
const HOUSE_ROOF_IN: = 0.35


func _house_roof_point(from: Vector3, dir: Vector3) -> Vector3:
	if old_direct_roof or game == null or game.arena == null or dir.y > -0.0001:
		return Vector3.INF
	var best_t: = INF
	var best: = Vector3.INF
	for b in game.arena.buildings:
		if b == null or b.fallen or not b.has_upper or b.block != null:
			continue
		var t: = (float(b.upper_y) - from.y) / dir.y
		if t <= 0.0 or t >= best_t:
			continue
		var p: = from + dir * t
		if not (b.upper_rect as Rect2).grow( - HOUSE_ROOF_IN).has_point(Vector2(p.x, p.z)):
			continue
		best_t = t
		best = Vector3(p.x, b.upper_y, p.z)
	return best



func _house_storey(at: Vector3):
	if old_direct_roof or game == null or game.arena == null:
		return null
	for b in game.arena.buildings:
		if b == null or b.fallen or not b.has_upper or b.block != null:
			continue
		if absf(at.y - float(b.upper_y)) < 0.6 and (b.upper_rect as Rect2).grow(0.3).has_point(Vector2(at.x, at.z)):
			return b
	return null



func _house_storey_slots(b, to: Vector3, bodies: Array) -> Array:
	var ours: = {}
	for body in bodies:
		ours[body] = true
	var out: Array = []
	for cp: CoverPoint in b.upper_slots:
		if cp.reserved_by != null and is_instance_valid(cp.reserved_by) and not ours.has(cp.reserved_by):
			continue
		out.append(cp)
	out.sort_custom( func(a: CoverPoint, c: CoverPoint) -> bool:
		return a.position.distance_squared_to(to) < c.position.distance_squared_to(to))
	return out




func _roof_spot(b, to: Vector3, i: int) -> Vector3:
	var r: Rect2 = (b.upper_rect as Rect2).grow(-0.9)
	var p: = _open_spot(to, i)
	if r.size.x > 0.0 and r.size.y > 0.0:
		p.x = clampf(p.x, r.position.x, r.end.x)
		p.z = clampf(p.z, r.position.y, r.end.y)
	p.y = float(b.upper_y)
	return p



func _direct_held() -> bool:
	if not DIRECT.on:
		return false
	for m in selected_men:
		if is_instance_valid(m) and m is SoldierBrain and m.direct_on:
			return true
	return false












const STAIR_CLICK: = 3.2


func _slots_near(to: Vector3, men: Array) -> Array:
	var radius: = minf(SPREAD_BASE + SPREAD_PER_MAN * float(men.size()), SPREAD_MAX)
	var ours: = {}
	for m in men:
		ours[m.body] = true





	var want_upper: bool = to.y > 1.6



	var dug_only: bool = game.trench != null and game.trench.contains_point(to)


	var under: bool = game.tunnels != null and game.tunnels.below(to)
	if under:
		dug_only = false
	var cov: CoverSystem = game.tunnels.cover if under else game.cover
	var mp: TacticalMap = game.tunnels.tmap if under else game.map





	var left: = {}
	if not dug_only and not under and posts_leave_line and game.trench != null\
	and game.trench.has_channels() and (game.trench.runs == null\
	or not game.trench.runs.near(to, LINE_NEAR)):
		var runs: TrenchRuns = game.trench.runs
		for m in men:
			var bp: Vector3 = m.body.global_position
			if bp.y < -0.5 and game.trench.contains_point(bp):
				var sys: = runs.system_at(Vector2(bp.x, bp.z)) if runs != null else -2
				if sys != -1:
					left[sys] = true
	var out: Array = []
	for p: CoverPoint in cov.near(to, radius, team):
		if not left.is_empty() and p.position.y < -0.5 and _in_left_line(p.position, left):
			continue


		if p.carrier != null and HULL_WALK.under_way(p):
			continue
		if p.reserved_by != null and is_instance_valid(p.reserved_by)\
		and not ours.has(p.reserved_by):
			continue
		if p.upper != want_upper:
			continue

		if want_upper and absf(p.position.y - to.y) > 1.4:
			continue
		if Vector2(p.position.x - to.x, p.position.z - to.z).length() > radius:
			continue
		if mp.is_solid_world(p.position):
			continue

		if dug_only and p.position.y > -0.5:
			continue
		out.append(p)
	return out




static var posts_leave_line: = not UserArgs.args.has("--oldtrenchposts")

const LINE_NEAR: = 3.0




func _in_left_line(p: Vector3, left: Dictionary) -> bool:
	if game.trench == null:
		return false
	var runs: TrenchRuns = game.trench.runs
	if runs == null:
		return left.has(-2) and game.trench.contains_point(p)
	return left.has(runs.system_at(Vector2(p.x, p.z)))












func _best_slot_for(m, to: Vector3, slots: Array, taken: Array[Vector3], 
		face: = Vector3.ZERO) -> CoverPoint:
	var here: Vector3 = m.body.global_position
	var best: CoverPoint = null
	var best_score: = -1000000000.0
	for p: CoverPoint in slots:
		var score: = - p.position.distance_to(to) * 1.0



		if face != Vector3.ZERO:
			score += DEFEND_FACE_W * _slot_face(p, face).dot(face)
		score -= here.distance_to(p.position) * 0.16
		score -= game.map.exposure_at(m.body.team, p.position) * 1.3


		if p.position.y < -0.5:
			score += 2.6


		for t in taken:
			var d: = t.distance_to(p.position)
			if d < 3.0:
				score -= (3.0 - d) * 1.4
		if score > best_score:
			best_score = score
			best = p
	return best





func _open_spot(to: Vector3, i: int) -> Vector3:
	if i == 0:
		return to
	var ring: = int(floor((sqrt(float(i) * 1.4) + 1.0)))
	var a: = TAU * float(i) * 0.618034
	return to + Vector3(cos(a), 0.0, sin(a)) * OPEN_SPACING * float(ring)














func _capture_target() -> Fob:
	if build_mode or selected_men.is_empty() or _force_fire():
		return null
	var t = _structure_under_mouse()
	if t == null or not (t.host is Fob):
		return null
	var f: Fob = t.host


	var walls: bool = HESCO_TAKE.on and f.hesco != null and f.hesco.built
	if not f.built or (f.bunker == null and f.dug == null and not walls) or f.team == team:
		return null
	return f





func _capture_click() -> bool:
	var f: = _capture_target()
	if f == null:
		return false
	if f.dug == null and f.bunker == null:

		if not HESCO_TAKE.take(self, f):
			return false
	elif not _garrison_click(f.dug if f.dug != null else f.bunker):
		return false
	_say(RadioChatter.Act.MOVE)
	_order_vehicles_to(_ground_under_mouse())
	return true
















func _garrison_click(b, ask: = false) -> bool:
	if b == null:
		return false
	_prune_selection()
	if selected_men.is_empty():
		return false


	if b is Tower:
		return _tower_click(b)


	if b is BUNKER_SCRIPT:
		return _bunker_click(b)

	if b is FobBunker:
		return _dug_click((b as FobBunker).fob, _dug_point(b as FobBunker))


	if b.get("block") != null:
		_block_aim(b.block)
		var took: = _garrison(b, selected_men.duplicate(), false)
		_block_look = BlockView.NONE
		_block_click = Vector3.INF
		return took







	var priced: bool = game != null and game.supply != null



	var begun: = _fortified(b) if _old_fort_ask else _fort_begun(b)
	if ask and priced and _fort_menu != null and not begun\
	and b.get("fob_owner") == null:
		_fort_b = b
		_fort_men = selected_men.duplicate()
		var cost: = 0 if _fortified(b) else FORTIFY_COST
		_fort_menu.open_at(get_viewport().get_mouse_position(), cost, budget() >= cost)
		return true
	return _garrison(b, selected_men.duplicate(), not priced)




func _garrison(b, men: Array, fortify: bool) -> bool:
	if Net.puppet():
		return _net_send("_garrison", [b, men, fortify])
	if b.get("block") != null:
		return _garrison_block(b, men)
	var slots: = _window_slots(b)
	var doors: = _door_spots(b)


	var to: Vector3 = b.centre
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(to)\
		< y.body.global_position.distance_squared_to(to))




	var roof: = RoofWalk.roof_slots(b, func(p): return p.reserved_by == null or not is_instance_valid(p.reserved_by)\
	or _is_selected(p.reserved_by), men.size())
	var spare: = 0
	for m in men:
		if not roof.is_empty():
			var up: CoverPoint = roof.pop_front()
			m.hold_building(b, up.position, up, true)
		elif not slots.is_empty():
			var slot: CoverPoint = slots.pop_front()
			m.hold_building(b, slot.position, slot, true)
		elif not doors.is_empty():







			m.hold_building(b, doors.pop_front(), null, true)
		else:




			m.hold_building(b, _spare_spot(b, spare), null, true)
			spare += 1










	if fortify and game != null and game.has_method("fortify_building"):
		game.fortify_building(b, team)
	return true











func _garrison_block(b, men: Array) -> bool:
	var blk = b.block
	var bodies: Array = []
	for m in men:
		bodies.append(m.body)
	var look: = _block_look
	var at: Vector3 = _block_click if _block_click != Vector3.INF else blk.building.centre
	_block_look = BlockView.NONE
	_block_click = Vector3.INF
	if not BLOCK_TAKE.old:
		return _take_block(b, men, bodies, look, at)
	var slots: = BlockView.garrison_slots(blk, men.size(), team, bodies)
	var to: Vector3 = blk.layout.entrance_out(0)
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(to)\
		< y.body.global_position.distance_squared_to(to))
	var spare: = 0
	for m in men:
		if not slots.is_empty():
			var slot: CoverPoint = slots.pop_front()
			m.hold_building(b, slot.position, slot, true)
		else:
			var s: int = spare % blk.layout.sections.size()
			var k: int = clampi(1 + (spare / blk.layout.sections.size()) % maxi(blk.storeys - 1, 1), 1, blk.storeys - 1)
			m.hold_building(b, blk.layout.hall_point(s, k), null, true)
			spare += 1
	return true




func _take_block(b, men: Array, bodies: Array, look: int, at: Vector3) -> bool:
	var blk = b.block
	var slots: Array = BLOCK_TAKE.slots(blk, men.size(), bodies, look, at)
	var k: int = BLOCK_TAKE.storey_of(blk, look)


	var left: Array = []
	for m in men:
		var mine = m.get("cp")
		if mine != null and slots.has(mine):
			slots.erase(mine)
			m.hold_building(b, mine.position, mine, true)
		else:
			left.append(m)

	var to: Vector3 = blk.layout.entrance_out(0)
	left.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(to)\
		< y.body.global_position.distance_squared_to(to))
	var hall_k: int = clampi(k, 1, blk.storeys - 1)
	var spare: = 0
	for m in left:
		if not slots.is_empty():
			var slot: CoverPoint = slots.pop_front()
			m.hold_building(b, slot.position, slot, true)
		else:
			var s: int = spare % blk.layout.sections.size()
			m.hold_building(b, blk.layout.hall_point(s, hall_k), null, true)
			spare += 1
	return true




func _block_target(ob: Vector3, db: Vector3):
	var hb = BlockView.hovered(game, ob, db)
	if hb == null:
		return null


	if BlockView.roof_point(game, ob, db) != Vector3.INF:
		return null
	if hb.building.fallen:
		return null





	if hb.focus >= 0 and (BLOCK_TAKE.old or BlockView.focus_point(game, ob, db) != Vector3.INF):
		return null
	return hb.building





func _block_aim(blk) -> void :
	_block_look = blk.focus
	_block_click = blk.building.centre
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam == null or net_mouse != null:
		return
	var mp: = get_viewport().get_mouse_position()
	var from: = cam.project_ray_origin(mp)
	var dir: = cam.project_ray_normal(mp)
	var hit: = BlockView.hovered_at(game, from, dir)
	if hit[0] == blk and float(hit[1]) < INF:
		_block_click = from + dir * float(hit[1])




func _fort_chose(what: int) -> void :
	if Net.puppet():
		_net_send("_fort_chose", [what])
		_fort_b = null
		_fort_men = []
		return
	var b = _fort_b
	_fort_b = null
	var men: Array = []
	for m in _fort_men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
		and not m.body.dead:
			men.append(m)
	_fort_men = []
	if b == null or not is_instance_valid(b) or b.fallen or men.is_empty():
		return

	var paid: bool = not _old_fort_ask and _fortified(b)
	var fortify: bool = what == FortifyMenu.Choice.FORTIFY and (paid or charge(FORTIFY_COST))
	_garrison(b, men, fortify)
	_say(RadioChatter.Act.MOVE)




static var _old_fort_ask: bool = UserArgs.args.has("--oldfortask")
func _fort_begun(b) -> bool:
	if game == null or not ("forts" in game):
		return false

	if Net.puppet():
		return _fortified(b)
	for f in game.forts:
		if is_instance_valid(f) and f.building == b:
			if float(f.progress) > 0.0 or f.garrison() > 0:
				return true


			for s in game.soldiers:
				if is_instance_valid(s) and s.team == team and not s.dead and s.brain != null\
				and s.brain.get("order_house") == b:
					return true
			return false
	return false



func _fortified(b) -> bool:
	if game == null or not ("forts" in game):
		return false
	for f in game.forts:
		if is_instance_valid(f) and f.building == b:
			return true
	return false












func _tower_click(t: Tower) -> bool:
	if not t.built or t.fallen:
		return false
	if Net.puppet():
		return _net_send("_tower_click", [t])
	var men: = selected_men.duplicate()
	var foot: = t.ladder_foot()
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(foot)\
		< y.body.global_position.distance_squared_to(foot))
	var slots: = t.roof_slots(men)
	var spare: = 0
	for m in men:
		if not slots.is_empty():
			var slot: CoverPoint = slots.pop_front()
			m.hold_building(t, slot.position, slot)
		else:
			m.hold_building(t, t.ground_spot(spare), null)
			spare += 1
	return true









func _medic_click(at: Vector3) -> bool:
	var sur = game.get("survival") if game != null else null
	if sur == null or selected_men.is_empty() or spectating or at == Vector3.INF\
	or game.supply == null:
		return false
	var tent: Facility = null
	for fac in game.supply.facilities:
		if is_instance_valid(fac) and fac.kind == Facility.Kind.MEDIC_TENT\
		and fac.team == team and fac.built\
		and fac.footprint_rect().grow(1.5).has_point(Vector2(at.x, at.z)):
			tent = fac
			break
	if tent == null:
		return false
	if Net.puppet():
		return _net_send("_medic_click", [at])
	var n: int = sur.make_medic(selected_men, tent)
	sur.note("THE MEDIC TENT IS FULL" if n == 0\
	else ("%d %s TO THE MEDIC TENT" % [n, "MAN GOES" if n == 1 else "MEN GO"]))
	return true













func _dug_click(f, at: = Vector3.INF, face: = Vector3.ZERO) -> bool:
	if f == null or not is_instance_valid(f) or not (f is Fob) or (f as Fob).dug == null:
		return false
	var b: FobBunker = (f as Fob).dug
	if Net.puppet():
		return _net_send("_dug_click", [f, at if at != Vector3.INF else b.centre, face])
	if not FobBunker.place_on:
		return _bunker_click(b)
	if not b.built or b.fallen:
		return false
	var rows: Array = b.place(selected_men, at, face)
	if rows.is_empty():
		return false

	for r: Array in rows:
		r[0].hold_building(b, r[2], r[1], true, FobBunker.POST_LEASH)
	return true






func _dug_point(b: FobBunker) -> Vector3:
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam == null or net_mouse != null or b == null:
		return _ground_under_mouse()
	var mp: = pointer()
	var p: = b.pick(cam.project_ray_origin(mp), cam.project_ray_normal(mp))
	return p if p != Vector3.INF else _ground_under_mouse()





func _own_dug_under_mouse() -> Fob:
	if game == null or game.get("supply") == null:
		return null
	var at: = _ground_under_mouse()
	var cam: Camera3D = game.view_camera() if net_mouse == null else null
	var o: = Vector3.ZERO
	var d: = Vector3.ZERO
	if cam != null:
		var mp: = pointer()
		o = cam.project_ray_origin(mp)
		d = cam.project_ray_normal(mp)
	if at == Vector3.INF and cam == null:
		return null

	for f in game.supply.dug_hosts():
		if not is_instance_valid(f) or f.dug == null or not f.built or int(f.team) != team:
			continue
		if (at != Vector3.INF and f.dug.covers(at, 0.5)) or (cam != null and f.dug.pick(o, d) != Vector3.INF):
			return f
	return null





func _dug_marks(im: ImmediateMesh, b: FobBunker) -> void :

	if selected_men.is_empty() or not b.built or b.fallen or int(b.team) != team:
		return

	var lift: float = (FobBunker.TOP + 0.32) if b.ghost_alpha() > 0.5 else (0.08 - FobBunker.DEPTH)
	var cam: Camera3D = game.view_camera()


	var w: float = maxf(maxf(cam.size, 1.0) * 0.0015, 0.028) if cam != null else 0.04
	for r: Array in b.place(selected_men, _dug_point(b)):
		var p: Vector3 = r[2]
		_dug_post(im, Vector3(p.x, b.centre.y + lift, p.z), w, WORLD_WORDS.men(GARRISON_COL, _men_gold()))



func _dug_post(im: ImmediateMesh, at: Vector3, w: float, col: Color) -> void :
	var r: = 0.44
	var pts: = [at + Vector3(r, 0.0, 0.0), at + Vector3(0.0, 0.0, r), at + Vector3( - r, 0.0, 0.0), at + Vector3(0.0, 0.0, - r)]
	for i in 4:
		var a: Vector3 = pts[i]
		var c: Vector3 = pts[(i + 1) % 4]
		var along: = (c - a).normalized()
		_bar(im, a - along * w, c + along * w, Vector3( - along.z, 0.0, along.x), w, col)
	_bar(im, at - Vector3(w * 1.2, 0.0, 0.0), at + Vector3(w * 1.2, 0.0, 0.0), Vector3(0.0, 0.0, 1.0), w * 1.2, col)





func _bunker_click(b) -> bool:
	if b == null or not is_instance_valid(b) or not b.built or b.fallen:
		return false
	if Net.puppet():
		return _net_send("_bunker_click", [b])
	var men: = selected_men.duplicate()
	var mid: Vector3 = b.centre
	men.sort_custom( func(x, y):
		return x.body.global_position.distance_squared_to(mid)\
		< y.body.global_position.distance_squared_to(mid))
	var slots: Array = b.roof_slots(men)
	var spare: = 0
	for m in men:
		if not slots.is_empty():
			var slot: CoverPoint = slots.pop_front()
			m.hold_building(b, slot.position, slot)
		else:
			m.hold_building(b, b.ground_spot(spare), null)
			spare += 1
	return true

















func _window_slots(b) -> Array:
	var slots: Array = []
	if game.cover == null:
		return slots






	var wins: = {}
	var reach: = maxf(b.rect.size.x, b.rect.size.y) * 0.75 + 6.0
	for p: CoverPoint in game.cover.near(b.centre, reach, team):
		if not p.window or p.upper:
			continue




		if not b.contains(p.position):
			continue
		if p.reserved_by != null and is_instance_valid(p.reserved_by)\
		and not _is_selected(p.reserved_by):
			continue
		if game.map != null and game.map.is_solid_world(p.position):
			continue
		if not wins.has(p.source_box):


			var outside: Vector3 = p.position - p.normal * THREAT_PROBE
			var threat: = 0.0
			if game.map != null:
				threat = game.map.exposure_at(team, outside)
			wins[p.source_box] = {"at": p.position, "threat": threat, 
				"slots": []}
		wins[p.source_box]["slots"].append(p)

















	var taken: Array[Vector3] = []
	while not wins.is_empty():
		var best_key = null
		var best: = -1000000000.0
		for k in wins:
			var w: Dictionary = wins[k]
			var sc: float = w["threat"] * THREAT_WEIGHT
			for t in taken:
				var d: float = t.distance_to(w["at"])
				if d < WINDOW_SPREAD:
					sc -= (WINDOW_SPREAD - d) * SPREAD_PENALTY
			if sc > best:
				best = sc
				best_key = k
		var w2: Dictionary = wins[best_key]
		taken.append(w2["at"])
		slots.append_array(w2["slots"])
		wins.erase(best_key)
	return slots








func _door_spots(b) -> Array:
	var out: Array = []
	for o in b.doors:
		var inside: Vector3 = o.inside_point()
		var score: = 0.0
		if game.map != null:
			score = game.map.exposure_at(team, o.pos + o.normal * THREAT_PROBE)
		out.append([score, o])
	out.sort_custom( func(x, y): return x[0] > y[0])
	var spots: Array = []
	for e in out:
		var o = e[1]
		var along: = Vector3( - o.normal.z, 0.0, o.normal.x)
		for k in PER_WINDOW:
			var side: = (float(k) - float(PER_WINDOW - 1) * 0.5) * 1.35
			spots.append(o.inside_point() + along * side)
	return spots












static var _old_spare: bool = UserArgs.args.has("--oldsparespot")


func _spare_spot(b, i: int) -> Vector3:
	if i == 0:
		return b.centre
	var ring: = int(floor(sqrt(float(i) * 1.4) + 1.0))
	var a: = TAU * float(i) * 0.618034
	var at: Vector3 = b.centre + Vector3(cos(a), 0.0, sin(a)) * OPEN_SPACING * float(ring)
	if _old_spare or not b.has_method("contains") or b.contains(at, -1.0):
		return at

	for pad: float in [-1.0, -0.3]:
		for k in range(1, 9):
			var p: Vector3 = at.lerp(b.centre, float(k) / 8.0)
			if b.contains(p, pad):
				return p
	return b.centre


func _is_selected(who: Node) -> bool:
	for m in selected_men:
		if is_instance_valid(m) and m.body == who:
			return true
	return false











var _badges: Dictionary = {}





var _markers_mode: int = UnitBadge.Markers.OFF


var _bubbles: = SpeechBubbles.new()
var _bubbles_were_live: = false



var marker_probe = null

var markers_drawn: = 0


var _markers_note_until: = 0.0
const MARKERS_NOTE_TIME: = 1.6

var _markers_note: = ""







func redraw_men_overlay() -> void :
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.queue_redraw()





func _note_now(word: String) -> void :
	_markers_note = word
	_markers_note_until = float(Time.get_ticks_msec()) * 0.001 + MARKERS_NOTE_TIME






func unit_ui_on() -> bool:
	return game != null and bool(game.get("soldier_ui")) and not SpeechBubbles.menu_up(game)




func toggle_unit_ui() -> void :
	if game == null or not game.has_method("set_soldier_ui"):
		return
	game.set_soldier_ui( not bool(game.get("soldier_ui")))
	_note_now("UNIT UI:  %s" % ("ON" if game.get("soldier_ui") else "OFF"))
	redraw_men_overlay()




func _pick_note(word: String) -> void :
	if not CommandLayout.on:
		_note_now(word)







func _draw_badges() -> void :
	if game == null or spectating:
		return
	var now: float = float(Time.get_ticks_msec()) * 0.001
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return

	var seen: Dictionary = {}



	var badge_scale: float = UnitBadge.scale_for_zoom(cam.size)





	var men_ui: bool = unit_ui_on()




	var marks_up: bool = _unit_marks != null and _markers_mode != UnitBadge.Markers.OFF
	if _markers_mode != UnitBadge.Markers.OFF and men_ui and _unit_marks == null:
		_draw_unit_markers(cam, badge_scale)
	else:
		markers_drawn = 0

	if men_ui:
		for b in _ringed:
			if not is_instance_valid(b) or b.dead:
				continue
			_one_badge(cam, b, _drawn(b), UnitBadge.ANCHOR_UP, 
				b.cls.kind, false, b.team, now, seen, badge_scale)

	for v in selected_vehicles:

		if not is_instance_valid(v) or marks_up or ( not men_ui and UNIT_MARKS.unit_ui_all):
			continue


		_one_badge(cam, v, _drawn(v), UnitBadge.ANCHOR_UP_VEHICLE, 
			Vehicle.ROLE[v.kind], true, v.team, now, seen, badge_scale)

	_badges = seen

	if men_ui or not UNIT_MARKS.unit_ui_all:
		_draw_gauges(cam, badge_scale)

		REARM_MARK.draw_all(_overlay, game, cam, badge_scale, selected_vehicles)

	PenMark.draw_all(_overlay, game, cam, badge_scale)

	SupplyDropMark.draw_all(_overlay, game, cam, badge_scale)


	if men_ui:
		_bubbles.draw(_overlay, game, cam, badge_scale, 
			func(who: Soldier) -> bool: return _ringed.has(who), 
			_markers_mode != UnitBadge.Markers.OFF and _unit_marks == null)




func _gauge_live() -> bool:
	if not gauges_on or game == null:
		return false
	var ours: int = game.player_team
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == ours and v.ammo != null\
		and v.ammo.deployed():
			return true
	return false






func _draw_gauges(cam: Camera3D, badge_scale: float) -> void :
	if not gauges_on:
		return
	var size: Vector2 = _overlay.get_viewport_rect().size
	var far_alpha: float = UnitBadge.gauge_alpha(cam.size)

	var ours: int = game.player_team
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != ours:
			continue
		var held: = selected_vehicles.has(v)
		var crates: = -1
		var crates_max: = 0
		var tubes: = 0
		var tubes_max: = 0
		if v.ammo != null:
			if not held and not v.ammo.deployed():
				continue
			crates = int(v.ammo.stock)
			crates_max = int(AmmoTruck.stock_max())
			tubes = v.ammo.tubes
			tubes_max = v.ammo.tubes_max()
		elif v.crates != null:
			if not held:
				continue
			crates = v.crates.stock
			crates_max = v.crates.cap
		else:
			continue
		var world: = _drawn(v) + Vector3.UP * UnitBadge.ANCHOR_UP_VEHICLE
		if cam.is_position_behind(world):
			continue
		var p: = cam.unproject_position(world)
		if p.x < -80.0 or p.y < -80.0 or p.x > size.x + 80.0 or p.y > size.y + 80.0:
			continue

		var at: = p
		if held:
			var m: = UnitBadge.plate_centre(p, 1.0, badge_scale)
			at = Vector2(p.x, m.y - UnitBadge.R * UnitBadge.ASPECT * badge_scale)
		var accent: Color = Game.force_accent(v.team, int(v.force))
		UnitBadge.draw_gauge(_overlay, at, crates, crates_max, tubes, tubes_max, 
			accent, 1.0 if held else far_alpha, badge_scale)







func _drawn(n: Node3D) -> Vector3:
	return n.get_global_transform_interpolated().origin if UNIT_MARKS.follow_drawn else n.global_position









func _one_badge(cam: Camera3D, who: Object, at: Vector3, up: float, glyph: int, 
		is_vehicle: bool, team: int, now: float, seen: Dictionary, 
		display_scale: float) -> void :
	var world: = at + Vector3.UP * up
	if cam.is_position_behind(world):
		return
	var p: = cam.unproject_position(world)










	var size: Vector2 = _overlay.get_viewport_rect().size


	var m: float = (UnitBadge.R * 2.0 + UnitBadge.TIP_GAP) * display_scale
	if p.x < - m or p.y < - m or p.x > size.x + m or p.y > size.y + m:
		return

	var id: = who.get_instance_id()
	var born: float = _badges.get(id, now)
	seen[id] = born



	var fo = who.get("force")
	var accent: Color = Game.force_accent(team, int(fo) if fo != null else 0)
	UnitBadge.draw_badge(_overlay, p, glyph, is_vehicle, accent, now - born, 
		display_scale)



	var rec: ServiceRecord = _rank_of(who)
	if rec != null and (rec.grade > 0 or rec.trade == ServiceRecord.Trade.AIR):
		var hh: float = 12.0 * display_scale
		var air: = rec.trade == ServiceRecord.Trade.AIR
		var mc: = UnitBadge.plate_centre(p, 1.0, display_scale)


		var off: = 0.0
		if is_vehicle or glyph != SoldierClass.Kind.RIFLEMAN:
			off = UnitBadge.R * 0.5 * display_scale + 5.0 * display_scale\
			+ RankInsignia.width(rec.grade, rec.faction, hh, air) * 0.5
		RankInsignia.draw(_overlay, mc + Vector2(off, 0.0), rec.grade, rec.faction, hh, 
			0.95, air)




	if not is_vehicle and who is Soldier and (who as Soldier).brain != null\
	and not SpeechBubbles.enabled:
		UnitBadge.draw_status(_overlay, p, (who as Soldier).brain.status_word(), 
			display_scale)



func _rank_of(who: Object) -> ServiceRecord:
	if who is Soldier:
		return (who as Soldier).record
	if who is Vehicle:
		var v: = who as Vehicle

		var recs: Array = HULL_READOUT.crew_of(v)
		var best: ServiceRecord = null
		for r in recs:
			if r != null and (best == null or (r as ServiceRecord).grade > best.grade):
				best = r
		return best
	return null




























func _draw_unit_markers(cam: Camera3D, badge_scale: float) -> void :
	var all: bool = _markers_mode == UnitBadge.Markers.ALL
	var size: Vector2 = _overlay.get_viewport_rect().size


	var mg: float = (UnitBadge.R * 2.0 + UnitBadge.TIP_GAP) * badge_scale\
	* UnitBadge.LITE_SIZE
	var x1: float = size.x + mg
	var y1: float = size.y + mg
	var a_ours: float = UnitBadge.light_alpha(cam.size, false)
	var a_theirs: float = UnitBadge.light_alpha(cam.size, true)
	var up_man: = Vector3(0.0, UnitBadge.ANCHOR_UP, 0.0)
	var up_hull: = Vector3(0.0, UnitBadge.ANCHOR_UP_VEHICLE, 0.0)
	var probe = marker_probe
	var n: = 0

	for u in game.soldiers:
		if not is_instance_valid(u):
			continue
		var s: Soldier = u
		if s.dead or not s.visible or s.carrier != null or s.surrendered\
		or s.selected:
			continue
		var a: float = a_ours
		if s.team != team:
			if not all or s.downed:
				continue
			a = a_theirs
		elif s.downed:
			a *= UnitBadge.LITE_DOWNED
		var w: Vector3 = s.global_position + up_man
		if cam.is_position_behind(w):
			continue
		var p: Vector2 = cam.unproject_position(w)
		if p.x < - mg or p.y < - mg or p.x > x1 or p.y > y1:
			continue
		UnitBadge.draw_light(_overlay, p, s.cls.kind, false, 
			Game.force_accent(s.team, int(s.force)), a, badge_scale)
		n += 1
		if probe != null:
			probe[s.get_instance_id()] = true

	var held_hulls: bool = not selected_vehicles.is_empty()
	for u in game.vehicles:
		if not is_instance_valid(u):
			continue
		var v: Vehicle = u
		if v.dead or not v.visible or (held_hulls and selected_vehicles.has(v)):
			continue
		var a: float = a_ours
		if v.team != team:
			if not all:
				continue
			a = a_theirs
		var w: Vector3 = v.global_position + up_hull
		if cam.is_position_behind(w):
			continue
		var p: Vector2 = cam.unproject_position(w)
		if p.x < - mg or p.y < - mg or p.x > x1 or p.y > y1:
			continue
		UnitBadge.draw_light(_overlay, p, Vehicle.ROLE[v.kind], true, 
			Game.force_accent(v.team, int(v.force)), a, badge_scale)
		n += 1
		if probe != null:
			probe[v.get_instance_id()] = true

	if n > 0:
		UnitBadge.end_light(_overlay)
	markers_drawn = n




func _draw_note() -> void :

	if _markers_note_until > 0.0 and game != null:
		_draw_markers_note(float(Time.get_ticks_msec()) * 0.001)



const U2_HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")





func _draw_markers_note(now: float) -> void :
	if now >= _markers_note_until:
		_markers_note_until = 0.0
		return
	var word: String = _markers_note if _markers_note != ""\
	else "UNIT MARKERS:  " + String(UnitBadge.MARKER_NAME[
		clampi(_markers_mode, 0, UnitBadge.MARKER_NAME.size() - 1)])

	if WORLD_WORDS.on and U2_HUD_LOOK.u2_rest:
		var vs: Vector2 = _ui_overlay.get_viewport_rect().size
		WORLD_WORDS.plate(_ui_overlay, Vector2(vs.x * 0.5, roundf(vs.y * 0.16) + 27.0 - WORLD_WORDS.PLATE_H * 0.5), word)
		return
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: float = font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var size: Vector2 = _ui_overlay.get_viewport_rect().size
	var k: float = clampf((_markers_note_until - now) / 0.3, 0.0, 1.0)
	var box: = Rect2(size.x * 0.5 - w * 0.5 - 10.0, size.y * 0.16, w + 20.0, 
		fs + 12.0)
	_ui_overlay.draw_rect(box, Color(UnitBadge.GLASS_BOT.r, UnitBadge.GLASS_BOT.g, 
		UnitBadge.GLASS_BOT.b, 0.78 * k))
	_ui_overlay.draw_string(font, Vector2(box.position.x + 10.0, box.end.y - 8.0), 
		word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.93, 0.95, 0.97, k))













func release_stuck_input() -> void :
	_boxing = false
	_unstake_press = Vector2.INF
	_defend_press = Vector3.INF
	_defend_hulls = false
	if _dragging:
		_dragging = false
		_erasing = false
		_refresh_ghost()
	_overlay.queue_redraw()
	_ui_overlay.queue_redraw()





func cancel_build() -> void :
	build_mode = false
	_abort_drag()




func _abort_drag() -> void :
	_dragging = false
	_erasing = false
	_rdrag = false
	_nest_face = Vector3.ZERO
	_nest_press = Vector2.INF
	_pit_press = Vector3.INF
	_pit_face = Vector3.ZERO
	_brush_raw = PackedVector2Array()
	_erase_path = PackedVector2Array()
	_brush = {}
	_brush_gaps = []
	_ui_overlay.queue_redraw()
	_defence.abort(self)
	_refresh_ghost()







func _undo_click() -> bool:
	var last: = _last_click
	_last_click = {}
	if last.is_empty() or Time.get_ticks_msec() - int(last.t) > UNDO_CLICK_MS:
		return false
	if Net.puppet():
		return _net_send("_undo_click")
	if last.has("cell"):
		var c: Vector2i = last.cell
		if not trench.staked(c):
			return false
		trench.unplan(c)
		refund(int(last.cost))
	elif last.has("stroke"):
		if trench.unplan_stroke(int(last.stroke)) == 0:
			return false
		refund(int(last.cost))
	elif last.has("line"):

		if trench.unplan_line(int(last.line)) == 0:
			return false
		refund(int(last.cost))
	elif last.has("node"):


		var o = (last.node as WeakRef).get_ref()
		if o == null or not _may_demolish(o):
			return false
		_demolish(o)
	_refresh_ghost()
	return true




func _commit() -> void :
	_dragging = false
	if not build_mode:
		return

	if defence_active() and _defence.aim_release(self):
		return

	if brush_active() and not _erasing and net_mouse == null and not TrenchFit.old\
	and TrenchBrush.is_line(_brush_kind) and TrenchBrush.length_of(_brush_raw) < TrenchBrush.MIN_LEN\
	and (_brush_style != BRUSH_RING or _brush_raw.size() < 2):
		_note_now("HOLD AND DRAW THE LINE")
	if Net.puppet():
		_net_commit()
		if defence_active() and not _erasing:
			_defence.drawn(self)
		return
	if defence_active():
		_defence.commit(self)
		return

	if line_tool_active():
		_commit_line()
		return
	if brush_active():
		_commit_brush()
		return



	if area_tool() and not _erasing:
		_commit_area()
		return


	if tool == Tool.HMG and not _erasing and MgNest.aim_on():
		_commit_nest()
		return

	var to: = _cell_under_mouse()
	if _from.x < -9000 or to.x < -9000:
		_refresh_ghost()
		return



	if tool == Tool.TUNNEL and not _erasing:
		_commit_tunnel(trench.line(_from, to))
		return















	var cost: = int(RtsSettings.cost(tool))
	var remesh: = false
	var dug: = false
	var placed: Array[Vector2i] = []





	var lo: = Vector2(1000000000.0, 1000000000.0)
	var hi: = Vector2(-1000000000.0, -1000000000.0)
	for c: Vector2i in trench.line(_from, to):
		if _erasing:








			var geometry: bool = not trench.wire.has(c) and not trench.mines.has(c)\
			and not trench.netting.has(c) and not trench.net_torn.has(c) and trench.has(c)


			var drawn: bool = geometry or trench.wire.has(c) or trench.mines.has(c)
			if not _erase_at(c):
				continue
			remesh = remesh or drawn
			dug = dug or geometry
		else:
			if budget() < cost:
				break
			if not _place_at(c):
				continue
			charge(cost)
			placed.append(c)


		var w: = trench.centre_of(c)
		lo = Vector2(minf(lo.x, w.x - CELL_PAD), minf(lo.y, w.z - CELL_PAD))
		hi = Vector2(maxf(hi.x, w.x + CELL_PAD), maxf(hi.y, w.z + CELL_PAD))


	if _from == to and placed.size() == 1:
		_last_click = {"cell": placed[0], "cost": cost, "t": Time.get_ticks_msec()}
	if remesh:
		trench.rebuild()
		if dug:
			game.rebuild_terrain_near(Rect2(lo, hi - lo))
	_refresh_ghost()














const BRUSH_KIND_NAME: = ["FIRE TRENCH", "COMMUNICATION", "SAP", "PIT", "DUGOUT"]





const BRUSH_STYLE_NAME: = ["ZIG-ZAG", "SNAKE", "BAYS", "AS DRAWN", "SAWTOOTH", "SQUARE", "STRAIGHT", "RING"]
const BRUSH_STYLE_ORDER: = [0, 4, 5, 1, 2, 3, 6, 7]
const BRUSH_STRAIGHT: = 6
const BRUSH_RING: = 7

const BRUSH_RING_MIN: = 4.2



const BRUSH_COST: = [1.0, 0.8, 0.7, 1.5, 3.0]


const BRUSH_STEP: = 0.5
const BRUSH_REMAKE: = 0.05
const BRUSH_SHARE: = 5.0
static var old_brush_pace: bool = UserArgs.args.has("--oldbrushpace")




func brush_ready() -> bool:
	return TrenchBrush.enabled and trench != null and trench.runs != null


func brush_active() -> bool:
	return build_mode and tool == Tool.TRENCH and brush_ready()



func defence_active() -> bool:
	return build_mode and tool == Tool.DEFENCES and brush_ready()



func defence_works() -> DefenceWorks:
	if _defence_works.game != game:
		_defence_works.setup(game)
	return _defence_works




func brush_status() -> String:
	if defence_active():
		return _defence.status(self)
	if line_tool_active():
		return _line_status()
	var s: String = BRUSH_KIND_NAME[_brush_kind]
	s += " · " + (BRUSH_STYLE_NAME[_brush_style] if TrenchBrush.is_line(_brush_kind)
		else "CLICK TO PLACE")
	if _brush_flip:
		s += " · FACING BACK"
	if _dragging and not _erasing and _brush_cost > 0:
		s += " · %d" % _brush_cost
	return s




func _brush_front() -> Vector2:
	var f: = TrenchBrush.enemy_front(game.arena if game != null else null, team)
	return - f if _brush_flip else f


func _brush_each(kind: int) -> int:

	if float(RtsSettings.cost(Tool.TRENCH)) <= 0.0:
		return 0
	return maxi(1, int(ceil(float(RtsSettings.cost(Tool.TRENCH)) * float(BRUSH_COST[kind]))))




func _brush_tick(delta: float) -> void :
	if defence_active():
		_defence.tick(self, delta)
		return
	_brush_t -= delta
	if not _dragging:
		if not _brush_raw.is_empty() or not _erase_path.is_empty():
			_brush_raw = PackedVector2Array()
			_erase_path = PackedVector2Array()
			_brush = {}
		if _brush_t <= 0.0:
			_brush_t = BRUSH_REMAKE
			_refresh_ghost()
		return
	var g: = _ground_under_mouse()
	if g != Vector3.INF:
		var p: = Vector2(g.x, g.z)
		var path: = _erase_path if _erasing else _brush_raw
		if path.is_empty() or path[path.size() - 1].distance_to(p) >= BRUSH_STEP:

			if path.is_empty() and not _erasing and tool == Tool.TRENCH and not TrenchFit.old:
				_fit().begin()
			path.append(p)
			if _erasing:
				_erase_path = path
			else:
				_brush_raw = path
	if _brush_t <= 0.0:
		_brush_t = BRUSH_REMAKE
		var t0: = Time.get_ticks_usec()
		if not _erasing:
			_remake_brush()
		_refresh_ghost()





		if not old_brush_pace:
			_brush_t = maxf(BRUSH_REMAKE, float(Time.get_ticks_usec() - t0) * 1e-06 * BRUSH_SHARE)



		if not _brush_gaps.is_empty() or _brush_gaps_shown:
			_ui_overlay.queue_redraw()




func _brush_path(raw: PackedVector2Array) -> PackedVector2Array:
	if raw.size() < 2:
		return raw
	var a: = raw[0]
	var b: = raw[raw.size() - 1]
	match _brush_style:
		BRUSH_STRAIGHT:
			return TrenchBrush.resample(PackedVector2Array([a, b]), 0.5)
		BRUSH_RING:
			var r: = maxf(a.distance_to(b), BRUSH_RING_MIN)
			var at: = (b - a).angle()
			var n: = maxi(24, int(ceil(TAU * r / 0.75)))
			var out: = PackedVector2Array()
			for i in n + 1:
				out.append(a + Vector2.from_angle(at + TAU * float(i) / float(n)) * r)
			out[n] = out[0]
			return out
	return raw



func _brush_lay() -> int:
	return FrontWorks.Style.DRAWN if _brush_style >= BRUSH_STRAIGHT else _brush_style



func step_brush_style(by: int) -> void :
	var at: = BRUSH_STYLE_ORDER.find(_brush_style)
	set_brush_style(BRUSH_STYLE_ORDER[wrapi(at + by, 0, BRUSH_STYLE_ORDER.size())])


func set_brush_style(style: int) -> void :
	_brush_style = clampi(style, 0, BRUSH_STYLE_NAME.size() - 1)

	if not TrenchBrush.is_line(_brush_kind):
		_brush_kind = FrontWorks.Kind.FIRE
	_remake_brush()
	_refresh_ghost()


func set_brush_kind(kind: int) -> void :
	_brush_kind = clampi(kind, 0, BRUSH_KIND_NAME.size() - 1)
	_remake_brush()
	_refresh_ghost()


func flip_brush() -> void :
	_brush_flip = not _brush_flip
	_remake_brush()
	_refresh_ghost()




func _remake_brush(preview: = true) -> void :
	if line_tool_active():
		_remake_line()
		return
	_brush = {}
	_brush_flags = PackedByteArray()
	_brush_lines = []
	_brush_keep = PackedByteArray()
	_brush_gaps = []
	_brush_ok = false
	_brush_cost = 0
	if not TrenchBrush.is_line(_brush_kind) or _brush_raw.size() < 2:
		return
	if TrenchFit.old:
		_brush = TrenchBrush.make(_brush_path(_brush_raw), _brush_lay(), _brush_front(), trench.runs)
		var line: PackedVector2Array = _brush.line
		if line.size() < 2:
			return
		_brush_flags = TrenchBrush.check_line(_brush.dense, _brush_kind, trench, trench.runs, 
			trench.half, _brush.snap_a != Vector2.INF, _brush.snap_b != Vector2.INF)


		_brush_split()
	else:



		_brush = _fit().fit(_brush_path(_brush_raw), _brush_lay(), _brush_front(), _brush_kind, preview)
		if (_brush.line as PackedVector2Array).size() < 2:
			return
		_brush_flags = _brush.flags
		_brush_keep = _brush.keep
		_brush_lines = _brush.lines
		_brush_gaps = _brush.gaps
	_brush_ok = not _brush_lines.is_empty()
	var each: = _brush_each(_brush_kind)
	for piece: PackedVector2Array in _brush_lines:
		_brush_cost += TrenchBrush.sections(piece).size() * each




func _fit() -> TrenchFit:
	var f: TrenchFit = _brush_fits.get(team)
	if f == null or f.net != trench:
		f = TrenchFit.new(trench, team)
		_brush_fits[team] = f
	return f




func _commit_brush() -> void :
	if _erasing:
		_brush_erase(_erase_path)
	elif TrenchBrush.is_line(_brush_kind):
		_remake_brush(false)
		if _brush_ok and budget() >= _brush_cost:
			var each: = _brush_each(_brush_kind)
			_brush_hand += 1
			var ids: Array[int] = []
			for piece: PackedVector2Array in _brush_lines:
				if piece.size() < 2:
					continue
				var id: = trench.plan_stroke(piece, _brush_kind, _brush_front(), team, 
					{"hand": _brush_hand})
				if id != 0:
					ids.append(id)
					charge(TrenchBrush.sections(piece).size() * each)

					for d in _held_diggers():
						if d.digger != null and d.digger.order_stroke_id == 0:
							_claim(d)
							d.digger.order_stroke(id)
			TrenchMarkers.crew(self, ids)

			if net_mouse == null and not ids.is_empty() and selected_men.is_empty()\
			and _held_diggers().is_empty() and not TrenchMarkers.in_call(self, ids):
				_note_now("NOBODY NEAR  SEND MEN TO THE LINE")
			if PlayLog.on and not ids.is_empty():
				PlayLog.note("BUILD", "%s %s, %d m in %d pieces, %d words" % [BRUSH_KIND_NAME[_brush_kind], 
					BRUSH_STYLE_NAME[_brush_style], roundi(TrenchBrush.length_of(_brush.line)), ids.size(), 
					_brush_gaps.size()])
	else:
		_brush_stamp()
	_brush_raw = PackedVector2Array()
	_erase_path = PackedVector2Array()
	_brush = {}
	_brush_gaps = []
	_ui_overlay.queue_redraw()
	_refresh_ghost()




func _stamp_outline() -> PackedVector2Array:
	var g: = _ground_under_mouse()
	if g == Vector3.INF:
		return PackedVector2Array()
	var c: = Vector2(g.x, g.z)
	var pts: = _stamp_at(c)


	if TrenchFit.old or _stamp_ok(pts):
		return pts
	for r: float in [1.0, 2.0, 3.0, 4.0]:
		for k in 8:
			var q: = _stamp_at(c + Vector2.from_angle(TAU * float(k) / 8.0) * r)
			if _stamp_ok(q):
				return q
	return pts


func _stamp_at(c: Vector2) -> PackedVector2Array:
	if _brush_kind == FrontWorks.Kind.PIT:
		return TrenchBrush.pit_ring(c)
	var f: = _brush_front()
	return TrenchBrush.dugout_box(c, Vector2( - f.y, f.x))





func _stamp_ok(pts: PackedVector2Array) -> bool:
	if pts.is_empty():
		return false
	var c: = TrenchRuns._centroid(pts)
	var r: = FrontWorks.PIT_R if _brush_kind == FrontWorks.Kind.PIT\
	else FrontWorks.DUGOUT_SIZE.length() * 0.5
	if absf(c.x) > trench.half - TrenchBrush.EDGE or absf(c.y) > trench.half - TrenchBrush.EDGE:
		return false
	if trench.blocked_at(Vector3(c.x, 0.0, c.y), r + 0.15):
		return false
	var d: = trench.runs.sdf(c.x, c.y)
	return d >= r + TrenchBrush.EARTH or d < r - 0.4


func _brush_stamp() -> void :
	var pts: = _stamp_outline()
	var cost: = _brush_each(_brush_kind)
	if not _stamp_ok(pts) or budget() < cost:
		return
	_brush_hand += 1
	var id: = trench.plan_stroke(pts, _brush_kind, _brush_front(), team, {"hand": _brush_hand})
	if id != 0:
		charge(cost)
		_last_click = {"stroke": id, "cost": cost, "t": Time.get_ticks_msec()}




func _brush_erase(path: PackedVector2Array, structures: = true) -> void :
	var hit: = {}


	for p in TrenchBrush.resample(path, 1.0) if not TrenchFit.old else path:
		var c: = trench.section_near(Vector3(p.x, 0.0, p.y), 1.6)
		if c != TrenchNet.NONE:
			hit[c] = true
	var by: = {}
	for c: Vector2i in hit:
		var s: = trench.stroke_of(c)


		if s == null or s.team != team:
			continue
		if not by.has(s.id):
			by[s.id] = []
		(by[s.id] as Array).append(c)
	for id: int in by:
		var s: TrenchNet.Stroke = trench.strokes[id]
		var each: = _brush_each(s.kind)
		var left: = 0
		for k in s.spans.size():
			if trench.works.has(TrenchNet.section_key(id, k)):
				left += 1
		var taking: Array = by[id]
		if taking.size() >= left and s.dug_count() == 0:
			refund(each * trench.unplan_stroke(id))
			continue
		for c: Vector2i in taking:
			if trench.unplan(c):
				refund(each)

	if not structures:
		return
	for o: Node in _structures_along(path):
		if is_instance_valid(o) and _may_erase(o):
			_demolish(o)






func _ghost_brush(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray) -> void :
	if defence_active():
		_defence.ghost(self, v, n, cl)
		return
	if line_tool_active():
		_ghost_line(v, n, cl)
		return
	if _dragging and _erasing:
		for p in _erase_path:
			trench._push_box(v, n, cl, Vector3(p.x, 0.12, p.y), Vector3(0.7, 0.04, 0.7), GRID_BAD)
		for o: Node in _structures_along(_erase_path):
			_ghost_structure(v, n, cl, o)
		return
	if not TrenchBrush.is_line(_brush_kind):
		var pts: = _stamp_outline()
		var ok: = _stamp_ok(pts) and budget() >= _brush_each(_brush_kind)
		for i in pts.size():
			_ghost_seg(v, n, cl, pts[i], pts[(i + 1) % pts.size()], 0.35, 
				GRID_COL if ok else GRID_BAD)
		return
	var w: = TrenchBrush.width_of(_brush_kind)
	var dense: PackedVector2Array = _brush.get("dense", PackedVector2Array())
	if _dragging and dense.size() >= 2:





		var afford: = budget() >= _brush_cost
		var kept: = _brush_keep.size() == dense.size()
		var flags_ok: = _brush_flags.size() == dense.size()
		for i in dense.size() - 1:
			var bad: bool = not afford or not kept\
			or _brush_keep[i] == 0 or _brush_keep[i + 1] == 0
			if bad and afford and kept and not TrenchFit.old:
				TrenchMarkers.ghost_gap(self, v, n, cl, dense, i, flags_ok and _brush_flags[i] == TrenchBrush.Bad.ALONG)
				continue
			_ghost_seg(v, n, cl, dense[i], dense[i + 1], w, GRID_BAD if bad else GRID_COL)
		if not TrenchFit.old and kept and _brush_kind == FrontWorks.Kind.FIRE:
			TrenchMarkers.ghost_facing(self, v, n, cl, dense, w)
		var ends: = [kept and _brush_keep[0] == 1, kept and _brush_keep[dense.size() - 1] == 1]
		var snaps: = [_brush.get("snap_a", Vector2.INF), _brush.get("snap_b", Vector2.INF)]
		for k in 2:
			var sp: Vector2 = snaps[k]
			if sp != Vector2.INF and ends[k]:
				trench._push_box(v, n, cl, Vector3(sp.x, 0.16, sp.y), Vector3(1.0, 0.05, 1.0), 
					GRID_COL.lightened(0.35))
		return
	var g: = _ground_under_mouse()
	if g != Vector3.INF:
		var q: = Vector2(g.x, g.z)
		var tip: = GRID_COL
		if not TrenchFit.old:

			var f: = _fit()
			f.ground.refresh()
			if trench.blocked_at(Vector3(q.x, 0.0, q.y), w * 0.5 + 0.15):
				tip = GHOST_GAP
			var ridge: Vector2 = f.ground.ridge_point(q, TrenchBrush.SNAP)
			if ridge != Vector2.INF:
				trench._push_box(v, n, cl, Vector3(ridge.x, 0.16, ridge.y), Vector3(1.0, 0.05, 1.0), 
					GRID_COL.lightened(0.35))
		trench._push_box(v, n, cl, Vector3(g.x, 0.12, g.z), Vector3(w, 0.04, w), tip)


func _ghost_seg(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		a: Vector2, b: Vector2, w: float, col: Color) -> void :
	var seg: = b - a
	var len: = seg.length()
	if len < 0.01:
		return
	var al: = seg / len
	var basis: = Basis(Vector3(al.x, 0.0, al.y), Vector3.UP, Vector3( - al.y, 0.0, al.x))
	trench._push_box(v, n, cl, Vector3((a.x + b.x) * 0.5, 0.12, (a.y + b.y) * 0.5), 
		Vector3(len + 0.02, 0.04, w), col, basis)

















const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")
const TRAP_LINE: = preload("res://scripts/world/trap_line.gd")
const LINE_TOOLS: = [Tool.WIRE, Tool.TANKTRAP, Tool.NETTING]
const LINE_ROWS_NAME: = ["ONE ROW", "TWO ROWS"]

var _line_rows: = 1


var _line_lay: = {}
var _line_pieces: Array = []
var _line_cost: = 0


var _line_ghost: Array[MultiMeshInstance3D] = []




func line_tool_active() -> bool:
	if not build_mode or not (tool in LINE_TOOLS) or trench == null:
		return false
	if FIELD_LINES.old() or not TrenchBrush.enabled:
		return false
	return trench.line_handler(String(TOOL_JOB.get(tool, ""))) != null



func stroke_active() -> bool:
	return brush_active() or line_tool_active() or defence_active()


func _line_job() -> String:
	return String(TOOL_JOB.get(tool, ""))


func _line_opts() -> Dictionary:
	return {"front": TrenchBrush.enemy_front(game.arena if game != null else null, team), 
		"rows": _line_rows if tool == Tool.TANKTRAP else 1}



func _tool_of_job(job: String) -> int:
	for t: int in TOOL_JOB:
		if TOOL_JOB[t] == job:
			return t
	return Tool.WIRE




func _line_erasable(L, laid: bool) -> bool:
	return L.team == team or (laid and L.team < 0)



func _line_price(L) -> int:
	var each: = maxi(1, int(RtsSettings.cost(_tool_of_job(L.job))))
	return each * maxi(1, int(L.meta.get("rows", 1)))




func _remake_line() -> void :
	_line_lay = {}
	_line_pieces = []
	_line_cost = 0
	_brush_flags = PackedByteArray()
	_brush_keep = PackedByteArray()
	var h = trench.line_handler(_line_job())
	if h == null:
		return
	var raw: = _brush_raw
	if raw.is_empty():
		var g: = _ground_under_mouse()
		if g == Vector3.INF:
			return
		raw = PackedVector2Array([Vector2(g.x, g.z)])
	var opts: = _line_opts()
	_line_lay = h.layout(raw, team, opts) if trench._argc(h, &"layout") >= 3\
	else h.layout(raw, team)
	var dense: PackedVector2Array = _line_lay.get("dense", PackedVector2Array())
	if dense.size() < 2:
		return
	var copts: = opts.duplicate()
	for key in ["snap_a", "snap_b", "click"]:
		if _line_lay.has(key):
			copts[key] = _line_lay[key]
	_brush_flags = h.check(dense, team, copts) if trench._argc(h, &"check") >= 3\
	else h.check(dense, team)
	_brush_keep.resize(dense.size())
	var last: = dense.size() - 1
	var runs: Array[Vector2i] = []
	if bool(_line_lay.get("click", false)):
		if TrenchBrush.all_ok(_brush_flags):
			runs.append(Vector2i(0, last))
	else:
		runs = TrenchBrush.ok_runs(_brush_flags, dense, FIELD_LINES.RUN_MIN)
	var each: = maxi(1, int(RtsSettings.cost(tool)))
	for r: Vector2i in runs:
		var piece: = _corners(dense.slice(r.x, r.y + 1))
		var popts: = opts.duplicate()
		if r.x == 0 and _line_lay.get("snap_a", Vector2.INF) != Vector2.INF:
			popts["snap_a"] = _line_lay.snap_a
		if r.y == last and _line_lay.get("snap_b", Vector2.INF) != Vector2.INF:
			popts["snap_b"] = _line_lay.snap_b
		var pv: Dictionary = h.preview(piece, team, popts) if h.has_method("preview")\
		else {"items": [], "sections": TrenchBrush.sections(piece).size(), "mult": 1}
		var pc: = {"line": piece, "items": pv.get("items", []), 
			"sections": int(pv.get("sections", 0)), "mult": int(pv.get("mult", 1)), 
			"meta": popts}


		if pv.has("net"):
			pc["net"] = pv.net
		if not (pv.get("cells", []) as Array).is_empty():
			pc["cells"] = pv.cells
		_line_pieces.append(pc)
		_line_cost += int(pc.sections) * each * int(pc.mult)
		for i in range(r.x, r.y + 1):
			_brush_keep[i] = 1




func _commit_line() -> void :
	if _erasing:
		_line_erase(_erase_path)
	else:
		_remake_line()
		if not _line_pieces.is_empty() and _line_cost > 0 and budget() >= _line_cost:
			var each: = maxi(1, int(RtsSettings.cost(tool)))
			var last_id: = 0
			var spent: = 0
			var n: = 0
			for pc: Dictionary in _line_pieces:
				if int(pc.sections) <= 0:
					continue


				if pc.has("cells"):
					var got: int = trench.line_handler(_line_job()).stake_cells(pc.cells, team)
					if got > 0:
						charge(got * each)
						spent += got * each
					continue
				var id: int = trench.plan_line(pc.line, _line_job(), team, pc.meta)
				if id != 0:
					var cost: int = int(pc.sections) * each * int(pc.mult)
					charge(cost)
					spent += cost
					last_id = id
					n += 1


			if n == 1 and bool(_line_lay.get("click", false)):
				_last_click = {"line": last_id, "cost": spent, "t": Time.get_ticks_msec()}
	_brush_raw = PackedVector2Array()
	_erase_path = PackedVector2Array()
	_brush = {}
	_line_lay = {}
	_line_pieces = []
	_refresh_ghost()










func _line_erase(path: PackedVector2Array) -> void :
	var staked: = {}
	var laid: = {}
	for p in path:
		for on: bool in [false, true]:
			var c: Vector2i = trench.line_near(p, 1.6, on)
			if c == TrenchNet.NONE:
				continue
			var L = trench.line_of(c)
			if L == null or not _line_erasable(L, on):
				continue
			(laid if on else staked)[c] = true
	var by: = {}
	for c: Vector2i in staked:
		var id: = c.x - TrenchNet.LINE_X
		if not by.has(id):
			by[id] = []
		(by[id] as Array).append(c)
	for id: int in by:
		var L = trench.lines.get(id)
		if L == null:
			continue
		var price: = _line_price(L)
		var left: = 0
		for k in L.spans.size():
			if trench.works.has(TrenchNet.line_key(id, k)):
				left += 1
		var taking: Array = by[id]
		if taking.size() >= left and L.laid_count() == 0:
			refund(price * trench.unplan_line(id))
			continue
		for c: Vector2i in taking:
			if trench.unplan(c):
				refund(price)
	for c: Vector2i in laid:
		var L = trench.line_of(c)
		if L == null:
			continue

		var price: = _line_price(L) if L.team == team and not trench.net_torn.has(c) else 0
		if trench.remove_line_section(L.id, c.y) and price > 0:
			refund(price)


	var seen: = {}
	var remesh: = false
	for p in path:
		var c: Vector2i = trench.cell_of(Vector3(p.x, 0.0, p.y))
		if seen.has(c):
			continue
		seen[c] = true
		var surf: bool = trench.wire.has(c) or trench.mines.has(c)\
		or trench.netting.has(c) or trench.net_torn.has(c) or trench.traps.has(c)
		if surf or trench.job_at(c) != "":
			remesh = remesh or trench.wire.has(c) or trench.mines.has(c)
			_erase_at(c)
	if remesh:
		trench.rebuild()
	for o: Node in _structures_along(path):
		if is_instance_valid(o) and _may_erase(o):
			_demolish(o)






func _ghost_line(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray) -> void :
	var traps: Array = []
	if _dragging and _erasing:
		_ghost_line_erase(v, n, cl)
		_place_line_ghosts(traps)
		_place_net_ghost()
		return
	if not _dragging:
		_remake_line()
	var h = trench.line_handler(_line_job())
	var w: = 1.2
	if h != null:
		w = float(h.width())
		if tool == Tool.TANKTRAP and _line_rows >= 2:
			w += TRAP_LINE.ROW_GAP
	var afford: = budget() >= _line_cost
	var dense: PackedVector2Array = _line_lay.get("dense", PackedVector2Array())
	var kept: = _brush_keep.size() == dense.size()
	if _dragging and dense.size() >= 2:
		for i in dense.size() - 1:
			var bad: bool = not afford or not kept\
			or _brush_keep[i] == 0 or _brush_keep[i + 1] == 0
			_ghost_seg(v, n, cl, dense[i], dense[i + 1], w * 0.55, 
				GRID_BAD if bad else GRID_COL)
		for key in ["snap_a", "snap_b"]:
			var sp: Vector2 = _line_lay.get(key, Vector2.INF)
			if sp != Vector2.INF:
				trench._push_box(v, n, cl, Vector3(sp.x, 0.16, sp.y), Vector3(1.0, 0.05, 1.0), 
					GRID_COL.lightened(0.35))
	for pc: Dictionary in _line_pieces:
		for it: Dictionary in pc.items:
			var ok: bool = bool(it.get("ok", true)) and afford
			if it.has("a"):

				var a: Vector2 = it.a
				var b: Vector2 = it.b
				var seg: = b - a
				var len: = seg.length()
				if len < 0.05:
					continue
				var al: = seg / len
				trench._push_box(v, n, cl, Vector3((a.x + b.x) * 0.5, 0.3, (a.y + b.y) * 0.5), 
					Vector3(len * 0.96, 0.52, 0.62), GRID_COL if ok else GRID_BAD, 
					Basis(Vector3(al.x, 0.0, al.y), Vector3.UP, Vector3( - al.y, 0.0, al.x)))
			else:
				traps.append([it.at, float(it.yaw), ok])
				var at: Vector2 = it.at
				trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.y), 
					Vector3(TRAP_LINE.CORE, 0.04, TRAP_LINE.CORE), GRID_COL if ok else GRID_BAD, 
					Basis(Vector3.UP, float(it.yaw)))
	_place_line_ghosts(traps)
	_place_net_ghost()




func _ghost_line_erase(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray) -> void :
	var seen: = {}
	for p in _erase_path:
		trench._push_box(v, n, cl, Vector3(p.x, 0.12, p.y), Vector3(0.7, 0.04, 0.7), GRID_BAD)
		for on: bool in [false, true]:
			var c: Vector2i = trench.line_near(p, 1.6, on)
			if c == TrenchNet.NONE or seen.has(c):
				continue
			seen[c] = true
			var L = trench.line_of(c)
			if L == null or not _line_erasable(L, on):
				continue
			var pts: PackedVector2Array = L.piece(c.y)
			for i in pts.size() - 1:
				_ghost_seg(v, n, cl, pts[i], pts[i + 1], 1.4, ERASE_COL)
		var cell: Vector2i = trench.cell_of(Vector3(p.x, 0.0, p.y))
		if not seen.has(cell) and (trench.wire.has(cell) or trench.mines.has(cell)
				or trench.netting.has(cell) or trench.net_torn.has(cell)
				or trench.traps.has(cell)):
			seen[cell] = true
			var w: = trench.centre_of(cell)
			trench._push_box(v, n, cl, Vector3(w.x, 0.12, w.z), 
				Vector3(TrenchNet.CELL * 0.92, 0.06, TrenchNet.CELL * 0.92), ERASE_COL)
	for o: Node in _structures_along(_erase_path):
		_ghost_structure(v, n, cl, o)





func _place_line_ghosts(traps: Array) -> void :
	if traps.is_empty():
		for g in _line_ghost:
			g.visible = false
		return
	if _line_ghost.is_empty():
		var src = trench.get("_trap_mm")
		if src == null or src.multimesh == null or src.multimesh.mesh == null:
			return
		for ok: bool in [true, false]:
			var mat: = ShaderMaterial.new()
			mat.shader = load("res://shaders/stance_ghost.gdshader")
			var xr: = ShaderMaterial.new()
			xr.shader = load("res://shaders/stance_ghost_xray.gdshader")
			mat.next_pass = xr
			for m: ShaderMaterial in [mat, xr]:
				m.set_shader_parameter("tint", NEST_TINT_OK if ok else NEST_TINT_BAD)
				m.set_shader_parameter("height", TrenchNet.TRAP_H)
			var mm: = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = src.multimesh.mesh
			var g: = MultiMeshInstance3D.new()
			g.name = "TrapGhost" if ok else "TrapGhostBad"
			g.multimesh = mm
			g.material_override = mat
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			g.visible = false
			add_child(g)
			_line_ghost.append(g)
	for gi in 2:
		var g: MultiMeshInstance3D = _line_ghost[gi]
		var want: = gi == 0
		var xf: Array = []
		for t: Array in traps:
			if bool(t[2]) == want:
				var at: Vector2 = t[0]
				xf.append(Transform3D(Basis(Vector3.UP, float(t[1])), Vector3(at.x, 0.0, at.y)))
		var mm: = g.multimesh
		if xf.is_empty():
			mm.visible_instance_count = 0
			g.visible = false
			continue
		if mm.instance_count < xf.size():
			mm.instance_count = xf.size() + 16
		mm.visible_instance_count = xf.size()
		var one: = mm.mesh.get_aabb()
		var box: = (xf[0] as Transform3D) * one
		for i in xf.size():
			mm.set_instance_transform(i, xf[i])
			mm.set_instance_custom_data(i, Color(1.0, 0.0, 0.0, 0.0))
			box = box.merge((xf[i] as Transform3D) * one)
		mm.custom_aabb = box
		g.custom_aabb = box
		g.visible = true






var _net_ghost: MeshInstance3D = null
var _net_ghost_mat: ShaderMaterial = null
var _net_ghost_key: = ""
static var NET_GHOST_OK: = Color(0.4, 0.7, 1.0, 0.3)
static var NET_GHOST_BAD: = Color(1.0, 0.36, 0.26, 0.45)


func _place_net_ghost() -> void :
	if tool != Tool.NETTING or not line_tool_active() or (_dragging and _erasing):
		if _net_ghost != null:
			_net_ghost.visible = false
		return
	var h = trench.line_handler(_line_job())
	var mesh: ArrayMesh = h.ghost_mesh(_line_pieces, team) if h != null\
	and h.has_method("ghost_mesh") else null
	if mesh == null:
		if _net_ghost != null:
			_net_ghost.visible = false
		return
	var CAMO = TrenchNet.CAMO_NET
	var style: int = CAMO.style_now(game)
	var fac: int = Game.faction_of(team) if game != null else 0
	var key: = "%d:%d" % [style, fac]
	if _net_ghost_mat == null or key != _net_ghost_key:
		_net_ghost_key = key
		_net_ghost_mat = (CAMO.material(style, fac, true) as ShaderMaterial).duplicate()
		_net_ghost_mat.set_shader_parameter("ghost", 0.62)
	if _net_ghost == null:
		_net_ghost = MeshInstance3D.new()
		_net_ghost.name = "NetGhost"
		_net_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_net_ghost.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(_net_ghost)
	_net_ghost_mat.set_shader_parameter("ghost_tint", 
		NET_GHOST_OK if budget() >= _line_cost else NET_GHOST_BAD)
	_net_ghost.material_override = _net_ghost_mat
	_net_ghost.mesh = mesh
	_net_ghost.visible = true




func _line_status() -> String:
	var s: String = name_of(tool)
	if tool == Tool.TANKTRAP:
		s += " · " + LINE_ROWS_NAME[clampi(_line_rows - 1, 0, 1)]
	if _dragging and not _erasing:
		var items: = 0
		var metres: = 0.0
		for pc: Dictionary in _line_pieces:
			for it: Dictionary in pc.items:
				if bool(it.get("ok", true)):
					items += 1
			metres += TrenchBrush.length_of(pc.line)
		if tool == Tool.TANKTRAP:
			s += " · %d HEDGEHOGS" % items
		else:
			s += " · %d M" % roundi(metres)
		if _line_cost > 0:
			s += " · %d" % _line_cost
	else:
		s += " · DRAW TO LAY"

	if tool == Tool.NETTING and not _erasing:
		var h = trench.line_handler(_line_job()) if trench != null else null
		if h != null and h.has_method("why"):
			var w: String = h.why(_brush_flags)
			if w != "":
				s += " · " + w
	return s






static var NEST_TINT_OK: = Color(0.45, 1.0, 0.55, 1.0)
static var NEST_TINT_BAD: = Color(1.0, 0.36, 0.26, 1.0)
static var NEST_ARC_OK: = Color(0.45, 1.0, 0.55, 0.26)
static var NEST_ARC_BAD: = Color(1.0, 0.36, 0.26, 0.26)


const NEST_ARC_IN: = 2.2
const NEST_ARC_OUT: = 15.0


const NEST_AIM_MIN: = 1.0

const NEST_APPEAR_S: = 0.24




func _nest_tool() -> bool:
	return build_mode and tool == Tool.HMG and MgNest.aim_on()\
	and not (_dragging and _erasing)



func _nest_aiming() -> bool:
	return _nest_tool() and _dragging




func _nest_facing(c: Vector2i) -> Vector3:
	if _nest_face != Vector3.ZERO:
		return _nest_face

	if _lip_site_ok():
		return _nest_site.out
	return MgNest.default_facing(game.arena if game != null else null, 
		trench.centre_of(c), team)




func _nest_snap() -> Dictionary:
	if trench == null or not MgNest.lip_on:
		_nest_site = {}
		return _nest_site
	if _dragging and _nest_site_from == _from and _from.x > -9000:
		return _nest_site
	var g: = _ground_under_mouse()
	if g == Vector3.INF:
		_nest_site = {}
		return _nest_site
	_nest_site = trench.nest_lip(g, team)
	_nest_site_from = _from if _dragging else Vector2i(-9999, -9999)
	return _nest_site


func _lip_site_ok() -> bool:
	return not _nest_site.is_empty() and bool(_nest_site.get("ok", false))








func _nest_motion() -> void :
	if _from.x < -9000:
		return
	if net_mouse == null and _nest_press != Vector2.INF\
	and get_viewport().get_mouse_position().distance_to(_nest_press) < BOX_MIN * 2.0:
		return
	var g: = _ground_under_mouse()
	if g == Vector3.INF:
		return
	var w: = trench.centre_of(_from)
	var site: = _nest_snap()
	if not site.is_empty():
		w = site.at
	var d: = Vector3(g.x - w.x, 0.0, g.z - w.z)
	if d.length() > NEST_AIM_MIN:
		_nest_face = d.normalized()
		if not site.is_empty():
			var out: Vector3 = site.out
			var o: = atan2(out.x, out.z)
			var a: = o + clampf(angle_difference(o, atan2(d.x, d.z)), 
				- MgNest.LIP_YAW_MAX, MgNest.LIP_YAW_MAX)
			_nest_face = Vector3(sin(a), 0.0, cos(a))






func _commit_nest() -> void :
	var c: = _from
	var site: = {}
	if c.x > -9000:
		if net_mouse != null:


			if not _nest_site.is_empty():
				site = trench.nest_lip(_nest_site.get("at", Vector3.ZERO), team, 
					_nest_site.get("out", Vector3.ZERO))
				_nest_site = site
		elif _nest_site_from == c:


			site = _nest_site
		else:
			site = _nest_snap()
	var face: = _nest_facing(c) if c.x > -9000 else Vector3.ZERO
	_nest_press = Vector2.INF
	_nest_face = Vector3.ZERO
	_nest_site_from = Vector2i(-9999, -9999)
	if c.x < -9000:
		_refresh_ghost()
		return
	var cost: = int(RtsSettings.cost(tool))
	if not site.is_empty():


		var so: Vector3 = site.get("out", Vector3.ZERO)
		var fy: = atan2(face.x, face.z)
		if Vector2(so.x, so.z).length_squared() > 0.5:
			var o: = atan2(so.x, so.z)
			fy = o + clampf(angle_difference(o, fy), - MgNest.LIP_YAW_MAX, MgNest.LIP_YAW_MAX)
		if bool(site.get("ok", false)) and budget() >= cost\
		and trench.plan_lip_nest(site, team, fy):
			charge(cost)
			_last_click = {"cell": site.cell, "cost": cost, "t": Time.get_ticks_msec()}
		_refresh_ghost()
		return
	if budget() >= cost and _open_nest_ok(c) and trench.plan_job(c, TrenchNet.JOB_HMG, team, 
			{"yaw": atan2(face.x, face.z)}):
		charge(cost)

		_last_click = {"cell": c, "cost": cost, "t": Time.get_ticks_msec()}
	_refresh_ghost()






func _open_nest_ok(c: Vector2i) -> bool:
	return trench == null or not trench.nest_over_channel(c)







func _ghost_nest(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> bool:
	var c: = _from if _dragging else _hover
	if c.x < -9000:
		_nest_why = ""
		return false
	var site: = _nest_snap()
	var lip: = not site.is_empty()
	var ok: = false
	var at: = trench.centre_of(c)
	at.y = 0.0
	_nest_why = ""
	if lip:
		at = site.at
		_nest_why = String(site.get("why", ""))
		ok = _nest_why == ""
	else:
		ok = _can_place(c) and _open_nest_ok(c)
		if not ok and not _open_nest_ok(c) and not trench.works.has(c)\
		and trench.can_place_nest(c, true):
			_nest_why = "ON THE EDGE OF THE TRENCH, NOT OVER IT"
	if ok and budget() < int(RtsSettings.cost(tool)):
		ok = false
		_nest_why = "NOT ENOUGH SUPPLY"
	var f: = _nest_facing(c)
	var yaw: = atan2(f.x, f.z)
	var base_yaw: = yaw
	var lo: = yaw - MgNest.ARC
	var hi: = yaw + MgNest.ARC
	if lip:
		var out: Vector3 = site.out
		base_yaw = atan2(out.x, out.z)

		var off: = angle_difference(base_yaw, yaw)
		lo = yaw - minf(MgNest.ARC, MgNest.LIP_OUT_ARC + off)
		hi = yaw + minf(MgNest.ARC, MgNest.LIP_OUT_ARC - off)
	_place_nest_ghost(at, yaw, ok, lip, base_yaw)
	var col: = NEST_ARC_OK if ok else NEST_ARC_BAD
	var o: = Vector2(at.x, at.z)

	for a: float in [lo, hi]:
		var dir: = Vector2(sin(a), cos(a))
		_ghost_seg(v, n, cl, o + dir * NEST_ARC_IN, o + dir * NEST_ARC_OUT, 0.1, col)
	var segs: = 14
	for i in segs:
		var a0: = lerpf(lo, hi, float(i) / float(segs))
		var a1: = lerpf(lo, hi, float(i + 1) / float(segs))
		_ghost_seg(v, n, cl, o + Vector2(sin(a0), cos(a0)) * NEST_ARC_OUT, 
			o + Vector2(sin(a1), cos(a1)) * NEST_ARC_OUT, 0.1, col)

	if _dragging:
		var fwd: = Vector2(sin(yaw), cos(yaw))
		_ghost_seg(v, n, cl, o + fwd * NEST_ARC_IN, o + fwd * (NEST_ARC_OUT * 0.5), 
			0.16, Color(col.r, col.g, col.b, 0.55))
	return true




func _draw_nest_why() -> void :
	if _nest_why == "" or not _nest_tool() or _nest_ghost == null or not _nest_ghost.visible\
	or game == null:
		return
	var cam: Camera3D = game.view_camera()
	var at: = _nest_ghost.global_position
	if cam == null or cam.is_position_behind(at):
		return
	var font: = ThemeDB.fallback_font
	var fs: = 16
	var w: = font.get_string_size(_nest_why, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var low: = cam.unproject_position(at).y
	for o: Vector3 in [Vector3(-1.4, 0.0, -1.4), Vector3(1.4, 0.0, -1.4), 
			Vector3(1.4, 0.0, 1.4), Vector3(-1.4, 0.0, 1.4)]:
		low = maxf(low, cam.unproject_position(at + o).y)
	var mid: = cam.unproject_position(at)
	if WORLD_WORDS.on:
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(mid.x, low + 24.0, fs), _nest_why, 
			WORLD_WORDS.refusal(_nest_why))
		return
	var p: = Vector2(mid.x - w * 0.5, low + 24.0)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), 
		Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, _nest_why, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 
		Color(1.0, 0.8, 0.3, 0.98) if _nest_why.contains("SUPPLY")\
		else Color(0.82, 0.84, 0.86, 0.95))





func _nest_ghost_node() -> MultiMeshInstance3D:
	if _nest_ghost != null:
		return _nest_ghost
	_nest_ghost_mat = ShaderMaterial.new()
	_nest_ghost_mat.shader = load("res://shaders/stance_ghost.gdshader")
	_nest_xray_mat = ShaderMaterial.new()
	_nest_xray_mat.shader = load("res://shaders/stance_ghost_xray.gdshader")
	_nest_ghost_mat.next_pass = _nest_xray_mat
	for m: ShaderMaterial in [_nest_ghost_mat, _nest_xray_mat]:
		m.set_shader_parameter("tint", NEST_TINT_OK)
	_nest_ok = true
	var mesh: = MgNest.ghost_mesh()
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_custom_data(0, Color(1.0, 0.0, 0.0, 0.0))
	_nest_ghost = MultiMeshInstance3D.new()
	_nest_ghost.name = "NestGhost"
	_nest_ghost.multimesh = mm
	_nest_ghost.material_override = _nest_ghost_mat
	_nest_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


	_nest_ghost.custom_aabb = mesh.get_aabb().grow(0.5)
	_nest_ghost.visible = false
	add_child(_nest_ghost)
	return _nest_ghost




func _nest_gun_ghost() -> MultiMeshInstance3D:
	if _nest_ghost_gun != null:
		return _nest_ghost_gun
	_nest_ghost_node()
	var mesh: = MgNest.ghost_mesh(MgNest.GHOST_LIP_GUN)
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_custom_data(0, Color(1.0, 0.0, 0.0, 0.0))
	_nest_ghost_gun = MultiMeshInstance3D.new()
	_nest_ghost_gun.name = "NestGhostGun"
	_nest_ghost_gun.multimesh = mm
	_nest_ghost_gun.material_override = _nest_ghost_mat
	_nest_ghost_gun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nest_ghost_gun.custom_aabb = mesh.get_aabb().grow(0.5)
	_nest_ghost_gun.visible = false
	add_child(_nest_ghost_gun)
	return _nest_ghost_gun




func _place_nest_ghost(at: Vector3, yaw: float, ok: bool, lip: = false, 
		base_yaw: = 0.0) -> void :
	var g: = _nest_ghost_node()
	if not g.visible:
		g.visible = true
		_nest_appear = 0.0
		for m: ShaderMaterial in [_nest_ghost_mat, _nest_xray_mat]:
			m.set_shader_parameter("appear", 0.0)
	if lip != _nest_ghost_lip:
		_nest_ghost_lip = lip
		var mesh: = MgNest.ghost_mesh(MgNest.GHOST_LIP_BASE if lip else MgNest.GHOST_OPEN)
		g.multimesh.mesh = mesh
		g.custom_aabb = mesh.get_aabb().grow(0.5)
	g.global_transform = Transform3D(Basis(Vector3.UP, base_yaw if lip else yaw), at)
	var gun: = _nest_gun_ghost()
	gun.visible = lip
	if lip:
		gun.global_transform = Transform3D(Basis(Vector3.UP, yaw), at)
	if ok != _nest_ok:
		_nest_ok = ok
		for m: ShaderMaterial in [_nest_ghost_mat, _nest_xray_mat]:
			m.set_shader_parameter("tint", NEST_TINT_OK if ok else NEST_TINT_BAD)




func _tick_nest_ghost(delta: float) -> void :
	if _nest_ghost == null or not _nest_ghost.visible:
		return
	if not _nest_tool():
		_nest_ghost.visible = false
		if _nest_ghost_gun != null:
			_nest_ghost_gun.visible = false
		_nest_why = ""
		return
	if _nest_appear < 1.0:
		_nest_appear = minf(_nest_appear + delta / NEST_APPEAR_S, 1.0)
		for m: ShaderMaterial in [_nest_ghost_mat, _nest_xray_mat]:
			m.set_shader_parameter("appear", _nest_appear)
















const BRIDGE_PICK: = 2.0


const BRIDGE_ASK_S: = 0.1
const BRIDGE_ASK_MOVE: = 1.0
const BRIDGE_ASK_OLD: = 0.75

const BRIDGE_APPEAR_S: = 0.55

const BRIDGE_TAIL: = 4.6
var _bg: Node3D = null
var _bg_span: Node3D = null
var _bg_tank: Node3D = null
var _bg_mat: ShaderMaterial = null
var _bg_xray: ShaderMaterial = null
var _bg_plan: = {}
var _bg_asked: = Vector3.INF
var _bg_who: Vehicle = null
var _bg_wait: = 0.0
var _bg_age: = 0.0
var _bg_appear: = 0.0
var _bg_ok: = true

var _bg_words: = ""
var _bg_words_at: = Vector3.INF
var _bg_words_ok: = false



func _on_river(at: Vector3) -> bool:
	if game == null or at == Vector3.INF or not at.is_finite():
		return false
	var arena = game.get("arena")
	if arena == null or arena.water == null or arena.water.rivers.is_empty():
		return false
	return arena.water.edge_at(Vector2(at.x, at.z)) < BRIDGE_PICK





func _held_bridge_tank(at: Vector3, free_only: = false) -> Vehicle:
	var best: Vehicle = null
	var bd: = INF
	var best_free: = false
	for v in selected_vehicles:
		if not is_instance_valid(v) or v.dead or v.bridger == null:
			continue
		var free: bool = v.bridger.has_bridge() and not v.bridger.committed()
		if free_only and not free:
			continue
		var d: float = v.global_position.distance_squared_to(at)
		if (free and not best_free) or (free == best_free and d < bd):
			best = v
			bd = d
			best_free = free
	return best


func _tick_bridge_ghost(delta: float) -> void :
	_bg_words = ""
	var v: Vehicle = null
	var at: = Vector3.INF
	if not build_mode and _picking == null and not selected_vehicles.is_empty():
		for h in selected_vehicles:
			if is_instance_valid(h) and h.bridger != null:
				at = _ground_under_mouse()
				if _on_river(at):
					v = _held_bridge_tank(at)
				break
	if v == null:
		if _bg != null and _bg.visible:
			_bridge_ghost_hide()
		return
	var bl: BridgeLayer = v.bridger
	if not bl.has_bridge() or bl.committed():
		_bridge_ghost_hide()
		_bg_words = "ALREADY LAYING ITS BRIDGE" if bl.committed() else "NO BRIDGE ABOARD"
		_bg_words_at = at
		_bg_words_ok = false
		return
	_bg_wait -= delta
	_bg_age += delta
	if v != _bg_who or _bg_plan.is_empty() or (_bg_wait <= 0.0
			and (at.distance_to(_bg_asked) > BRIDGE_ASK_MOVE or _bg_age > BRIDGE_ASK_OLD)):
		_bg_who = v
		_bg_asked = at
		_bg_wait = BRIDGE_ASK_S
		_bg_age = 0.0
		_bg_plan = bl.plan_at(at)
	if not _bg_plan.has("at"):
		_bridge_ghost_hide()
		_bg_words = String(_bg_plan.get("why", "NO SITE"))
		_bg_words_at = at
		_bg_words_ok = false
		return
	_show_bridge_ghost(bl, _bg_plan, delta)
	_bg_words_ok = bool(_bg_plan.get("ok", false))
	_bg_words = "LAY A %d M BRIDGE" % roundi(float(_bg_plan.get("gap", 0.0)))\
	if _bg_words_ok else String(_bg_plan.get("why", "NO SITE"))
	_bg_words_at = _bg_plan.at


func _bridge_ghost_hide() -> void :
	if _bg != null:
		_bg.visible = false
	_bg_plan = {}
	_bg_who = null
	_bg_words = ""






func _bridge_ghost_node(bl: BridgeLayer) -> Node3D:
	if _bg != null:
		return _bg
	_bg_mat = ShaderMaterial.new()
	_bg_mat.shader = load("res://shaders/bridge_ghost.gdshader")
	_bg_xray = ShaderMaterial.new()
	_bg_xray.shader = load("res://shaders/bridge_ghost_xray.gdshader")
	_bg_mat.next_pass = _bg_xray
	_bg = Node3D.new()
	_bg.name = "BridgeGhost"
	_bg.visible = false
	add_child(_bg)
	_bg_span = Node3D.new()
	_bg_span.name = "Span"
	_bg.add_child(_bg_span)
	var gm: = TankBridge.geo()
	for half in ["near", "far"]:
		var mi: = MeshInstance3D.new()
		mi.name = String(half).capitalize()
		mi.mesh = gm.get(half + "_mesh")
		mi.transform = gm.get(half, Transform3D.IDENTITY)
		_bg_span.add_child(mi)
	_bg_tank = Node3D.new()
	_bg_tank.name = "Tank"
	_bg.add_child(_bg_tank)
	for part in bl.ghost_parts():
		var mi: = MeshInstance3D.new()
		mi.mesh = part[0]
		mi.transform = part[1]
		_bg_tank.add_child(mi)
	for n in _bg.find_children("*", "MeshInstance3D", true, false):
		var mi: = n as MeshInstance3D
		mi.material_override = _bg_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bg_ok = true
	for m: ShaderMaterial in [_bg_mat, _bg_xray]:
		m.set_shader_parameter("tint", NEST_TINT_OK)
	return _bg




func _show_bridge_ghost(bl: BridgeLayer, plan: Dictionary, delta: float) -> void :
	var g: = _bridge_ghost_node(bl)
	var ok: = bool(plan.get("ok", false))
	var axis: Vector3 = plan.axis
	var at: Vector3 = plan.at
	var half: = float(TankBridge.geo().get("length", TankBridge.LENGTH)) * 0.5
	_bg_span.global_transform = Transform3D(Basis.looking_at(axis, Vector3.UP), at)
	_bg_tank.visible = ok
	var start: = at - axis * half
	if ok:
		var sf: = bl.stand_frame(plan)
		_bg_tank.global_transform = sf
		start = sf.origin - axis * BRIDGE_TAIL
	if not g.visible:
		g.visible = true
		_bg_appear = 0.0
	_bg_appear = minf(_bg_appear + delta / BRIDGE_APPEAR_S, 1.0)
	var reach: = maxf((at - start).dot(axis) + half, 1.0)
	for m: ShaderMaterial in [_bg_mat, _bg_xray]:
		m.set_shader_parameter("appear", _bg_appear)
		m.set_shader_parameter("start", start)
		m.set_shader_parameter("axis", axis)
		m.set_shader_parameter("reach", reach)
	if ok != _bg_ok:
		_bg_ok = ok
		for m: ShaderMaterial in [_bg_mat, _bg_xray]:
			m.set_shader_parameter("tint", NEST_TINT_OK if ok else NEST_TINT_BAD)




func _draw_bridge_why() -> void :
	if _bg_words == "" or game == null or _bg_words_at == Vector3.INF:
		return
	var cam: Camera3D = game.view_camera()
	if cam == null or cam.is_position_behind(_bg_words_at):
		return
	var col: = Color(BOARD_COL.r, BOARD_COL.g, BOARD_COL.b, 0.98) if _bg_words_ok\
	else Color(1.0, 0.42, 0.34, 0.98)
	if WORLD_WORDS.on:
		var at: = cam.unproject_position(_bg_words_at)
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(at.x, at.y + 44.0), _bg_words, 
			WORLD_WORDS.Tone.SAY if _bg_words_ok else WORLD_WORDS.refusal(_bg_words))
		return
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(_bg_words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var mid: = cam.unproject_position(_bg_words_at)
	var p: = Vector2(mid.x - w * 0.5, mid.y + 44.0)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), 
		Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, _bg_words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)















func _place_at(c: Vector2i) -> bool:
	match tool:
		Tool.WIRE: return trench.plan_job(c, TrenchNet.JOB_WIRE, team)
		Tool.MINE: return trench.plan_job(c, TrenchNet.JOB_MINE, team)
		Tool.NETTING: return trench.plan_job(c, TrenchNet.JOB_NET, team)
		Tool.CWALL: return trench.plan_job(c, TrenchNet.JOB_WALL, team)
		Tool.TANKTRAP: return trench.plan_job(c, TrenchNet.JOB_TRAPS, team)

		Tool.HMG: return trench.plan_job(c, TrenchNet.JOB_HMG, team)


		Tool.TUNNEL: return game.tunnels != null and game.tunnels.plan_cell(c, team)

		Tool.IED: return false
		_: return trench.plan(c)





const TOOL_JOB: = {
	Tool.WIRE: TrenchNet.JOB_WIRE, 
	Tool.MINE: TrenchNet.JOB_MINE, 
	Tool.NETTING: TrenchNet.JOB_NET, 
	Tool.CWALL: TrenchNet.JOB_WALL, 
	Tool.TANKTRAP: TrenchNet.JOB_TRAPS, 
	Tool.HMG: TrenchNet.JOB_HMG, 
	Tool.SANDBAGS: TrenchNet.JOB_SANDBAG, 

	Tool.IED: TrenchNet.JOB_IED, 
}





func _erase_at(c: Vector2i) -> bool:


	if game != null and bool(game.get("view_below")):
		if game.tunnels != null and game.tunnels.erase_at(c):
			refund(int(RtsSettings.cost(Tool.TUNNEL)))
			return true
		return false



	var o: = _structure_under(trench.centre_of(c))
	if o == null:
		o = _site_owner(c)
	if trench.wire.has(c):
		trench.wire.erase(c)
		refund(int(RtsSettings.cost(Tool.WIRE)))
	elif trench.mines.has(c):
		trench.mines.erase(c)
		refund(int(RtsSettings.cost(Tool.MINE)))
	elif trench.netting.has(c) or trench.net_torn.has(c):


		if trench.take_net(c) == 2:
			refund(int(RtsSettings.cost(Tool.NETTING)))
	elif trench.nests.has(c):




		trench.remove_nest(c)
		refund(int(RtsSettings.cost(Tool.HMG)))
	elif trench.traps.has(c):




		trench.remove_traps(c)
		refund(int(RtsSettings.cost(Tool.TANKTRAP)))
	elif game.walls != null and game.walls.has(c):







		var left: float = 1.0 - float(game.walls.hits_on(c)) / float(WallNet.HITS)
		game.walls.demolish(c)
		refund(int(round(RtsSettings.cost(Tool.CWALL) * left)))
	elif o != null:



		if not _may_erase(o):
			return false








		_demolish(o)





	elif trench.staked(c):



		var job: = trench.job_at(c)


		if (trench.works[c].get("meta", {}) as Dictionary).has("repair"):
			trench.unplan(c)
			return true

		var shaft: bool = (trench.works[c].get("meta", {}) as Dictionary).has("shaft")
		trench.unplan(c)
		var back: = int(RtsSettings.cost(Tool.TRENCH))
		if shaft:
			back = int(RtsSettings.cost(Tool.SHAFT))
			if game.tunnels != null:
				game.tunnels.sync_entrances()
		for t: int in TOOL_JOB:
			if TOOL_JOB[t] == job:
				back = int(RtsSettings.cost(t))


		if job == TrenchNet.JOB_DUMP:
			back = int(RtsSettings.cost(Tool.DUMP))
			trench.sync_fixtures()
		refund(back)
	elif trench.has(c):
		trench.erase_cell(c)
		refund(int(RtsSettings.cost(Tool.TRENCH)))
	else:
		return false
	return true


















const DEMOLISH_BACK: = 0.5

static var ERASE_COL: = Color(1.0, 0.22, 0.14, 0.5)

static var ERASE_NONE: = Color(0.62, 0.62, 0.66, 0.14)

static var ERASE_KEEP: = Color(0.62, 0.62, 0.66, 0.42)





var _brush_lines: Array = []
var _brush_keep: = PackedByteArray()




func _structure_under(p: Vector3) -> Node:
	if game == null:
		return null


	if hatch_cancel_on and game.get("tunnels") != null:
		var he = game.tunnels.entrance_at(p, team)
		if he != null and not he.built:
			return he
	if game.has_method("tower_at"):
		var tw = game.tower_at(p, team, false)
		if tw != null:
			return tw


	if game.has_method("bunker_at"):
		var bk = game.bunker_at(p, team, false, 0.0)
		if bk != null and int(bk.team) == team:
			return bk
	var q: = Vector2(p.x, p.z)
	var pits = game.get("pits")
	if pits != null:
		for pit in pits:
			if is_instance_valid(pit) and pit.team == team and (pit as TankPit).carve.has_point(q):
				return pit
	var net = game.get("supply")
	if net == null:
		return null
	for fac in net.facilities:
		if is_instance_valid(fac) and fac.team == team\
		and (fac as Facility).footprint_rect().has_point(q):
			return fac

	for f in net.dug_hosts():
		if is_instance_valid(f) and f.team == team and (f as Fob).traffic_rect().has_point(q):
			return f
	return null






func _site_owner(c: Vector2i) -> Node:
	if trench == null or not trench.staked(c):
		return null
	var meta: Dictionary = trench.works[c].get("meta", {})
	for k: String in ["pit", "fob", "facility", "tower", "bunker"]:
		if meta.has(k):
			var o = instance_from_id(int(meta[k]))
			if o is Node and is_instance_valid(o) and int(o.get("team")) == team:
				return o
			return null
	return null





func _erase_px() -> float:
	return BOX_MIN if old_wobble else ERASE_PX



func _may_erase(o: Node) -> bool:
	if not _may_demolish(o):
		return false
	return old_wobble or _rdrag_far or not bool(o.get("built"))


func _may_demolish(o: Node) -> bool:

	if not _ally_owns(o):
		return false

	if o is Fob and (o as Fob).built and not (o as Fob).post and game != null and game.supply != null:
		return game.supply.fob_count(team) >= 2
	return true




func _ally_force() -> int:
	if game == null or game.supply == null:
		return -1
	return int(game.supply.ally_force(team, force))




func _ally_owns(o: Object) -> bool:
	if o == null:
		return true
	var of = o.get("force")
	if of == null:
		return true
	return SupplyNet.counts_for(int(of), _ally_force())



func _structure_rect(o: Node) -> Rect2:
	if o is Tower:
		return (o as Tower).rect
	if o is BUNKER_SCRIPT:
		return o.rect
	if o is TankPit:
		return (o as TankPit).carve
	if o is Facility:
		return (o as Facility).footprint_rect()
	if o is Fob:
		return (o as Fob).traffic_rect()
	if o is TunnelEntrance:
		var hp: = (o as Node3D).global_position
		return Rect2(hp.x - 1.5, hp.z - 1.5, 3.0, 3.0)
	return Rect2()






func _demolish(o: Node, how: = "TAKEN BACK") -> int:
	var paid: = _paid_for(o)
	var frac: = 1.0

	var what: = PlayLog.thing(o) if PlayLog.on else ""
	_clear_site_orders(_structure_rect(o))
	if o is Tower:
		var tw: = o as Tower
		if tw.built:
			frac = tw.left()
		tw.demolish()
		game.towers.erase(tw)
		tw.queue_free()
	elif o is BUNKER_SCRIPT:


		if o.built:
			frac = DEMOLISH_BACK * float(o.left())
		o.demolish()
		game.bunkers.erase(o)
		o.queue_free()
	elif o is TankPit:
		var pit: = o as TankPit
		if pit.built:
			frac = DEMOLISH_BACK
		pit.demolish()
	elif o is Facility:
		var fac: = o as Facility
		if fac.built:
			frac = DEMOLISH_BACK * fac.integrity()
		game.supply.on_facility_lost(fac)
	elif o is Fob:
		var f: = o as Fob
		if f.built:
			frac = DEMOLISH_BACK * f.integrity()
		game.supply.on_fob_lost(f, true)
	elif o is TunnelEntrance:


		var he: = o as TunnelEntrance
		if he.built or trench == null:
			return 0
		trench.unplan(he.cell)
		if game.tunnels != null:
			game.tunnels.sync_entrances()
	else:
		return 0
	var back: = int(round(paid * frac))
	refund(back)
	PlayLog.note(how, "%s, %d supply back" % [what, back])
	return back





func _paid_for(o: Node) -> float:
	var paid: = float(o.get_meta("paid", -1.0))
	if paid >= 0.0:
		return paid
	if o is Tower:
		return RtsSettings.cost(Tool.TOWER)
	if o is BUNKER_SCRIPT:
		return RtsSettings.cost(Tool.BUNKER)
	if o is TankPit:
		return RtsSettings.cost(Tool.TANKPIT)
	if o is Facility:
		return float(Facility.cost((o as Facility).kind))
	if o is Fob:
		return SupplyNet.fob_cost()
	if o is TunnelEntrance:
		return RtsSettings.cost(Tool.SHAFT)
	return 0.0









var _stake_hover: = TrenchNet.NONE

var _unstake_press: = Vector2.INF
var _unstake_path: = PackedVector2Array()
var _unstake_at: = Vector3.INF


func _stake_at(p: Vector3) -> Vector2i:
	return TrenchMarkers.at(self, p)


func cancel_stake(key: Vector2i) -> int:
	return TrenchMarkers.cancel(self, key)


func stake_refund(key: Vector2i) -> int:
	return TrenchMarkers.refund_of(self, key)


func erase_stakes(path: PackedVector2Array) -> void :
	TrenchMarkers.erase(self, path)


func undo_stroke() -> bool:
	return TrenchMarkers.undo(self)


func can_undo_stroke() -> bool:
	return TrenchMarkers.can_undo(self)


func _stake_key() -> bool:
	if TrenchMarkers.key_cancel(self):
		return true


	if not hatch_cancel_on or build_mode or not selected_men.is_empty() or not selected_vehicles.is_empty() or squad_held:
		return false
	var gp: = _ground_under_mouse()
	var st: Node = _structure_under(gp) if gp != Vector3.INF else null
	if st != null and SiteMenu.is_site(st) and not bool(st.get("built")):
		return cancel_site(st) >= 0
	return false



static var hatch_cancel_on: bool = not UserArgs.args.has("--oldhatchcancel")












func _open_site(o: Node) -> void :
	selected_men.clear()
	selected_vehicles.clear()
	if _site_menu != null:
		_site_menu.open_on(game, o)



func _site_cancel(o: Node) -> void :
	var at: Vector3 = (o as Node3D).global_position\
	if o != null and is_instance_valid(o) else Vector3.INF
	var back: = cancel_site(o)
	if _site_menu != null and _site_menu.is_open():
		_site_menu.close()

	if back >= 0 and at != Vector3.INF and game != null and game.has_method("on_sound"):
		game.on_sound(null, at, Game.Sfx.TALLY, false, -9.0)





func cancel_site(o: Node) -> int:
	if o == null or not is_instance_valid(o) or not SiteMenu.is_site(o)\
	or int(o.get("team")) != team or bool(o.get("built")):
		return -1
	if Net.puppet():
		return 0 if _net_send("cancel_site", [o]) else -1
	if not _may_demolish(o):
		return -1
	return _demolish(o, "CANCELLED")




func site_refund(o: Node) -> int:
	if o == null or not is_instance_valid(o):
		return 0
	return int(round(_paid_for(o)))






func _clear_site_orders(foot: Rect2) -> void :
	if game == null or foot.size.x <= 0.0:
		return
	var r: = foot.grow(2.0)
	for s: Soldier in game.soldiers:
		if s.team != team or s.dead or s.brain == null or not is_instance_valid(s.brain):
			continue
		var br = s.brain
		if not br.build_ordered or br.order_at == Vector3.INF:
			continue
		if r.has_point(Vector2(br.order_at.x, br.order_at.z)):
			br.clear_order()




func _erasable_at(c: Vector2i, o: Node) -> bool:
	if trench.wire.has(c) or trench.mines.has(c) or trench.netting.has(c) or trench.net_torn.has(c)\
	or trench.nests.has(c) or trench.traps.has(c):
		return true
	if game.walls != null and game.walls.has(c):
		return true
	if o == null:
		o = _site_owner(c)
	if o != null:
		return _may_erase(o)
	return trench.staked(c) or trench.has(c)





func _ghost_erase(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	if _from.x < -9000 or _hover.x < -9000:
		return
	var seen: = {}
	for c: Vector2i in trench.line(_from, _hover):
		var w: = trench.centre_of(c)
		var o: = _structure_under(w)
		if o == null:
			o = _site_owner(c)
		if o != null:
			seen[o] = true
		trench._push_box(v, n, cl, Vector3(w.x, 0.12, w.z), 
			Vector3(TrenchNet.CELL * 0.92, 0.06, TrenchNet.CELL * 0.92), 
			ERASE_COL if _erasable_at(c, o) else ERASE_NONE)
	for o: Node in seen:
		_ghost_structure(v, n, cl, o)



func _ghost_structure(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, o: Node) -> void :
	var r: = _structure_rect(o)
	if r.size.x <= 0.0:
		return
	var c: = r.get_center()
	trench._push_box(v, n, cl, Vector3(c.x, 0.2, c.y), Vector3(r.size.x, 0.18, r.size.y), 
		ERASE_COL if _may_erase(o) else ERASE_KEEP)



func _structures_along(path: PackedVector2Array) -> Array:
	var out: Array = []
	for p in path:
		var o: = _structure_under(Vector3(p.x, 0.0, p.y))
		if o != null and not out.has(o):
			out.append(o)
	return out







func _brush_split() -> void :
	_brush_lines = []
	_brush_keep = PackedByteArray()
	var dense: PackedVector2Array = _brush.get("dense", PackedVector2Array())
	_brush_keep.resize(dense.size())
	if dense.size() < 2 or _brush_flags.size() != dense.size():
		return
	if TrenchBrush.all_ok(_brush_flags):
		_brush_keep.fill(1)
		_brush_lines.append(_brush.line)
		return
	var ea: bool = _brush.get("snap_a", Vector2.INF) != Vector2.INF
	var eb: bool = _brush.get("snap_b", Vector2.INF) != Vector2.INF
	var last: = dense.size() - 1
	for r: Vector2i in TrenchBrush.ok_runs(_brush_flags, dense):
		_brush_take(dense, r.x, r.y, ea and r.x == 0, eb and r.y == last, 1)





func _brush_take(dense: PackedVector2Array, a: int, b: int, ea: bool, eb: bool, 
		tries: int) -> void :
	var piece: = dense.slice(a, b + 1)
	var flags: = TrenchBrush.check_line(piece, _brush_kind, trench, trench.runs, 
		trench.half, ea, eb)
	if TrenchBrush.all_ok(flags):
		_brush_lines.append(_corners(piece))
		for i in range(a, b + 1):
			_brush_keep[i] = 1
		return
	if tries <= 0:
		return
	var tail: = piece.size() - 1
	for r: Vector2i in TrenchBrush.ok_runs(flags, piece):
		_brush_take(dense, a + r.x, a + r.y, ea and r.x == 0, eb and r.y == tail, 
			tries - 1)





static func _corners(pts: PackedVector2Array) -> PackedVector2Array:
	if pts.size() < 3:
		return pts
	var out: = PackedVector2Array([pts[0]])
	for i in range(1, pts.size() - 1):
		var d0: = (pts[i] - out[out.size() - 1]).normalized()
		var d1: = (pts[i + 1] - pts[i]).normalized()
		if d0.dot(d1) < 0.9994:
			out.append(pts[i])
	out.append(pts[pts.size() - 1])
	return out




func _dashed_square(im: ImmediateMesh, at: Vector3, h: float, col: Color) -> void :
	_line_begin(im)
	var corners: = [Vector3( - h, 0.0, - h), Vector3(h, 0.0, - h), Vector3(h, 0.0, h), 
		Vector3( - h, 0.0, h)]
	for s in 4:
		var a: Vector3 = at + corners[s]
		var b: Vector3 = at + corners[(s + 1) % 4]
		for i in range(0, 8, 2):
			im.surface_set_color(col)
			im.surface_add_vertex(a.lerp(b, float(i) / 8.0))
			im.surface_set_color(col)
			im.surface_add_vertex(a.lerp(b, float(i + 1) / 8.0))







func _commit_area() -> void :





	if game == null or (game.supply == null and not (tool in DEFENCE_AREA_TOOLS)):
		return
	if tool == Tool.OUTPOST:
		_commit_outpost()
		return
	var at: = _area_at()


	var pit_yaw: = _pit_yaw()
	var bk_flip: = (1 if _bunker_flip(at) else 0) if tool == Tool.BUNKER else -1
	_pit_press = Vector3.INF
	_pit_face = Vector3.ZERO
	if at == Vector3.INF or _erasing:
		_refresh_ghost()
		return
	var why: = _area_error(at, pit_yaw, bk_flip)
	if why != "":



		PlayLog.note("REFUSED", "%s at %.0f,%.0f  %s" % [TOOL_NAME[tool], at.x, at.z, why])
		_refresh_ghost()
		return
	var placed: = false

	var building: Node = null


	var before: = budget()

	var put: Node = null
	if tool == Tool.TANKPIT:





		var pit: TankPit = game.build_tank_pit(at, team, pit_yaw)
		if pit != null:
			charge(int(RtsSettings.cost(tool)))
			pit.set_meta("paid", float(before - budget()))
			placed = true
			put = pit
	elif tool == Tool.TOWER:

		building = game.build_tower(at, team)
		if building != null:
			charge(int(RtsSettings.cost(tool)))
			placed = true
	elif tool == Tool.BUNKER:


		building = game.build_bunker(BUNKER_SCRIPT.fit(game, at, team, bk_flip == 1), team)
		if building != null:
			charge(int(RtsSettings.cost(tool)))
			placed = true
	elif tool == Tool.BUNKER_FORT:

		building = game.supply.build_post(at, team)
		placed = building != null
	elif tool == Tool.SANDBAGS:


		if trench != null and trench.plan_sandbags(at, team):
			charge(int(RtsSettings.cost(tool)))
			placed = true
	elif tool == Tool.SHAFT:




		var inside: bool = game.tunnels != null and TunnelExit.cell_under(game, at, team) != TrenchNet.NONE
		var hatch: TunnelEntrance = null
		if inside:
			hatch = TunnelExit.place(game, at, team)
		elif game.tunnels != null:
			hatch = game.tunnels.build_entrance(at, team)
		if hatch != null:
			if inside:
				PlayLog.note("BUILD", "TUNNEL EXIT staked from inside at %d,%d" % [int(at.x), int(at.z)])
			charge(int(RtsSettings.cost(tool)))
			hatch.set_meta("paid", float(before - budget()))
			placed = true
			put = hatch
	elif tool == Tool.DUMP and not _dump_below(at):



		var td: TunnelDump = trench.plan_dump(at, team, TunnelDump.BUILD_WORK, 
			TunnelDump.BUILD_CREW) if trench != null else null
		if td != null:
			charge(int(RtsSettings.cost(tool)))
			td.set_meta("paid", float(before - budget()))
			placed = true
			put = td
	elif tool in TUNNEL_FIXTURE_TOOLS:


		var meta: = {}
		var work: = 30.0
		var crew: = 1
		match tool:
			Tool.DUMP:
				meta = {"dump": true}
				work = TunnelDump.BUILD_WORK
				crew = TunnelDump.BUILD_CREW
			Tool.CHARGE:
				meta = {"charge": true}
				work = TunnelCharge.BUILD_WORK
				crew = TunnelCharge.BUILD_CREW
			Tool.AID_POST:
				meta = {"aid": true}
				work = TunnelAidPost.BUILD_WORK
				crew = TunnelAidPost.BUILD_CREW
			Tool.QUARTERS:
				meta = {"quarters": true}
				work = TunnelQuarters.BUILD_WORK
				crew = TunnelQuarters.BUILD_CREW
			_:
				var tk: int = tool - Tool.TRAP_PUNJI
				meta = {"trap": tk}
				work = TunnelTrap.WORK[tk]
				crew = TunnelTrap.CREW[tk]
		var fix: Node3D = game.tunnels.plan_fixture(at, team, meta, work, crew)\
		if game.tunnels != null else null
		if fix != null:
			charge(int(RtsSettings.cost(tool)))
			fix.set_meta("paid", float(before - budget()))
			placed = true
			put = fix
	elif tool == Tool.RADAR:




		var truck: Vehicle = game.supply.call_radar(at, team)
		if truck != null:
			placed = true
			game.on_sound(null, at, Game.Sfx.RADIO, false)
	else:
		var fk: int = TOOL_FACILITY[tool]
		if fk >= 0:
			building = game.supply.build_facility(at, team, fk)
		else:

			building = game.supply.build_fob(at, team, true)
		placed = building != null
	if building != null:
		building.set_meta("paid", float(before - budget()))
	if building != null and not building.built:
		_crew_site(building.site_cell)








	if placed:
		PlayLog.note("SITED", "%s at %.0f,%.0f  %d supply" % [TOOL_NAME[tool], at.x, at.z, 
			before - budget()])
		build_mode = false
		_dragging = false


		if put == null:
			put = building
		if put != null:
			_last_click = {"node": weakref(put), "t": Time.get_ticks_msec()}
	_refresh_ghost()




var _op_place = null
var _op_base: Fob = null
var _op_was_up: = false


func op_place():
	if _op_place == null:
		_op_place = OUTPOST_PLACE.new(self)
	return _op_place




func _commit_outpost() -> void :
	var at: = _area_at()
	var face: = _pit_face
	_pit_press = Vector3.INF
	_pit_face = Vector3.ZERO
	if at == Vector3.INF or _erasing or game == null or game.supply == null:
		_refresh_ghost()
		return

	var op = op_place() if net_mouse == null else OUTPOST_PLACE.new(self)
	op.settle(at, face)
	var why: String = op.why(at)
	if why != "":
		PlayLog.note("REFUSED", "%s at %.0f,%.0f  %s" % [TOOL_NAME[tool], at.x, at.z, why])
		_refresh_ghost()
		return
	var before: = budget()
	var building: Fob = game.supply.build_outpost(at, team, op.facing_at(at, face), op.found_base(), op.search)
	op.placed(building)
	if building != null:
		building.set_meta("paid", float(before - budget()))
		if not building.built:
			_crew_site(building.site_cell)
		PlayLog.note("SITED", "%s at %.0f,%.0f  %d supply" % [TOOL_NAME[tool], at.x, at.z, before - budget()])
		build_mode = false
		_dragging = false
		_last_click = {"node": weakref(building), "t": Time.get_ticks_msec()}
	_refresh_ghost()




func _op_link(post: Fob, base: Fob) -> void :
	if Net.puppet():
		_net_send("_op_link", [post, base])
		return
	if post == null or base == null or not is_instance_valid(post) or not is_instance_valid(base) or post.outpost == null:
		return
	if post.team != team or base.team != team or post.outpost.ruin:
		return
	if OutpostLink.why_not(game, post.outpost.centre, team, base, post.outpost) != "":
		return
	if OutpostLink.lay(post.outpost, base):
		PlayLog.note("LINK", "OUTPOST at %.0f,%.0f run from %.0f,%.0f" % [post.outpost.centre.x, 
			post.outpost.centre.z, base.global_position.x, base.global_position.z])












func _crew_site(c: Vector2i) -> void :
	if game == null or trench == null or not trench.staked(c):
		return
	var at: = trench.centre_of(c)
	var sent: Array = []
	_prune_selection()

	_squads_to_work(selected_men, at)
	for m in selected_men:
		if is_instance_valid(m) and _can_crew(m):
			m.order_build_at(at)
			sent.append(m)
	(trench.works[c].meta as Dictionary)["chosen"] = true

	for d in _held_diggers():
		if d.digger != null:
			_claim(d)
			d.digger.order_work(c)
	if not sent.is_empty():
		_radio_from(sent[0])
	_log_crew(sent, at, "put on the site placed")



func _can_crew(br) -> bool:
	var s: Soldier = br.body
	return is_instance_valid(s) and not s.dead and not s.downed\
	and not s.stowed() and not br.suspended











func _area_error(at: Vector3, pit_yaw: = INF, bk_flip: = -1) -> String:
	if game == null:
		return "NO GROUND"
	if tool == Tool.TANKPIT:
		var pit_why: = TankPit.placement_error(game, at, team, pit_yaw)
		if pit_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return pit_why
	if tool == Tool.TOWER:
		var tower_why: = Tower.placement_error(game, at, team)
		if tower_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return tower_why

	if tool == Tool.BUNKER_FORT:
		if game.supply == null:
			return "NO SUPPLY"
		var post_why: String = game.supply.post_error(at, team)
		if post_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return post_why

	if tool == Tool.OUTPOST:
		return op_place().why(at)
	if tool == Tool.BUNKER:


		var bf: = BUNKER_SCRIPT.fit(game, at, team, 
			bk_flip == 1 if bk_flip >= 0 else _bunker_flip(at))
		var bunker_why: String = bf.why
		if bunker_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return bunker_why
	if tool == Tool.SANDBAGS:
		var sbf: Dictionary = TrenchNet.PARAPET_SCRIPT.fit(game, at)
		var sb_why: = String(sbf.get("why", ""))
		if sb_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return sb_why
	if tool == Tool.SHAFT:


		var shaft_why: String = TunnelExit.error(game, at, team)\
		if TunnelExit.cell_under(game, at, team) != TrenchNet.NONE\
		else TunnelEntrance.placement_error(game, at, team)
		if shaft_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return shaft_why
	if tool == Tool.DUMP and not _dump_below(at):


		if trench == null:
			return "NO GROUND"
		var dump_why: String = trench.dump_error(at, team)
		if dump_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return dump_why
	if tool in TUNNEL_FIXTURE_TOOLS:


		if game.tunnels == null:
			return "NO TUNNELS"
		if not bool(game.get("view_below")) and net_mouse == null:
			return "GO DOWN A HATCH FIRST"
		var fix_why: String = game.tunnels.fixture_error(at, team)
		if fix_why == "" and float(budget()) < RtsSettings.cost(tool):
			return "NOT ENOUGH SUPPLY"
		return fix_why
	if game.supply == null:
		return "NO SUPPLY"


	if tool == Tool.RADAR:
		return game.supply.radar_error(team, at)
	var why: = ground_error(tool, at, team)



	if why == "" and tool == Tool.FOB:
		why = game.supply.stake_error(at, team)

	if why == "" and tool == Tool.FOB and FobHouse.site_of(game, at) != null:
		return "NOT ENOUGH SUPPLY" if float(budget()) < game.supply.fob_price_at(team, at) else ""


	if why == "" and float(budget()) < price_of(tool):
		return "NOT ENOUGH SUPPLY"
	return why







func ground_error(t: int, at: Vector3, side: int) -> String:
	var fk: int = TOOL_FACILITY[t]
	return Facility.placement_error(game, at, side, fk) if fk >= 0\
	else game.supply.placement_error(at, side, true)




func mask_tool() -> int:
	if not build_mode or spectating or _erasing or game == null or game.supply == null:
		return -1
	if tool != Tool.FOB and TOOL_FACILITY[tool] < 0:
		return -1
	if bool(game.get("view_below")):
		return -1
	return tool



func _area_pad() -> float:
	if tool == Tool.TANKPIT:
		return float(TankPit.dims_for(team, game).get(&"bay_len", TankPit.BAY_LEN))
	if tool == Tool.TOWER:
		return Tower.TOP
	if tool == Tool.BUNKER or tool == Tool.SANDBAGS:
		return 6.0
	if tool == Tool.SHAFT:
		return TrenchNet.CELL
	if tool in TUNNEL_FIXTURE_TOOLS:
		return 1.3
	if tool == Tool.RADAR:
		return RadarTruck.PAD

	if tool == Tool.BUNKER_FORT:
		return 2.0 * (FobBunker.REACH + 0.4)
	if tool == Tool.OUTPOST:
		return 2.0 * OutpostPlan.PIT_MAX
	var fk: int = TOOL_FACILITY[tool]
	return Facility.PAD[fk] if fk >= 0 else Fob.PAD







func _can_place(c: Vector2i) -> bool:
	if TOOL_JOB.has(tool):
		return not trench.works.has(c) and trench.can_place_job(c, TOOL_JOB[tool])
	if tool == Tool.TUNNEL:
		return game.tunnels != null and game.tunnels.can_plan(c, team)
	return trench.can_place(c)

















func _tunnel_plan(line: Array) -> Dictionary:
	var out: = {"cells": line, "ok": [], "hatch": Vector3.INF, "cost": 0}
	var tn: TunnelNet = game.tunnels if game != null else null
	if tn == null or line.is_empty():
		for c in line:
			out.ok.append(false)
		return out
	var ordered: Array = line
	if not tn.can_plan(line[0], team) and tn.can_plan(line[line.size() - 1], team):
		ordered = line.duplicate()
		ordered.reverse()
	out.cells = ordered
	var pending: = {}
	var have: = budget()
	var cell_cost: = int(RtsSettings.cost(Tool.TUNNEL))
	var hatch_cost: = int(RtsSettings.cost(Tool.SHAFT))
	var cost: = 0
	for i in ordered.size():
		var c: Vector2i = ordered[i]
		if i == 0 and not tn.can_plan(c, team):

			var w: Vector3 = tn.centre_of(c)
			w.y = 0.0
			if TunnelEntrance.placement_error(game, w, team) == "" and have >= hatch_cost:
				out.hatch = w
				have -= hatch_cost
				cost += hatch_cost
				pending[c] = true
				out.ok.append(true)
				continue
			out.ok.append(false)
			continue
		var ok: bool = tn.can_plan(c, team, pending) and have >= cell_cost
		if ok:
			have -= cell_cost
			cost += cell_cost
			pending[c] = true
		out.ok.append(ok)
	out.cost = cost
	return out


func _commit_tunnel(line: Array) -> void :
	var tn: TunnelNet = game.tunnels if game != null else null
	if tn == null:
		_refresh_ghost()
		return
	var plan: = _tunnel_plan(line)
	var placed: = 0
	var cells: Array = plan.cells
	var oks: Array = plan.ok
	for i in cells.size():
		if not bool(oks[i]):
			continue
		var c: Vector2i = cells[i]
		if i == 0 and plan.hatch != Vector3.INF:
			var hatch: TunnelEntrance = tn.build_entrance(plan.hatch, team)
			if hatch == null:
				break
			var before: = budget()
			charge(int(RtsSettings.cost(Tool.SHAFT)))
			hatch.set_meta("paid", float(before - budget()))
			placed += 1
			continue
		if not tn.plan_cell(c, team):
			break
		charge(int(RtsSettings.cost(Tool.TUNNEL)))
		placed += 1
	if placed == 1 and cells.size() == 1 and plan.hatch == Vector3.INF:
		_last_click = {"cell": cells[0], "cost": int(RtsSettings.cost(Tool.TUNNEL)), 
			"t": Time.get_ticks_msec()}
	_refresh_ghost()










static var AREA_OK: = Color(0.32, 0.92, 0.42, 0.3)
static var AREA_NEAR: = Color(1.0, 0.78, 0.24, 0.3)
static var AREA_ENEMY: = Color(1.0, 0.3, 0.24, 0.3)
static var AREA_BAD: = Color(0.62, 0.62, 0.66, 0.28)






static var REACH_COL: = Color(1.0, 0.8, 0.2, 0.9)
static var REACH_MIN_COL: = Color(1.0, 0.24, 0.18, 0.9)
static var AREA_RING_OWN: = Color(0.35, 0.85, 1.0, 0.55)
static var AREA_RING_ENEMY: = Color(1.0, 0.36, 0.28, 0.5)





func _ghost_sandbags(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		at: Vector3, why: String) -> void :
	var col: = AREA_OK if why == "" else (AREA_BAD if not why.contains("SUPPLY") else AREA_NEAR)
	var P = TrenchNet.PARAPET_SCRIPT
	var f: Dictionary = P.fit(game, at)
	var posts: Array = f.get("posts", [])
	if posts.is_empty():
		trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.z), Vector3(1.2, 0.06, 1.2), col)
		return
	for i in posts.size():
		var pos: Vector3 = posts[i][0]
		var nn: Vector3 = posts[i][1]
		var out: = - Vector3(nn.x, 0.0, nn.z).normalized()
		var along: = Vector3.UP.cross(out).normalized()
		var deck: = pos.y + TrenchNet.DEPTH
		var c: Vector3 = Vector3(pos.x, deck, pos.z)\
		+ out * (float(P.POST_OFF) + float(P.SETBACK) + float(P.DEPTH_T) * 0.5)\
		+ Vector3.UP * (float(P.TOP) * 0.5)
		trench._push_box(v, n, cl, c, Vector3(2.2, float(P.TOP), float(P.DEPTH_T)), col, 
			Basis(along, Vector3.UP, out))



func _ghost_area(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	if game == null or (game.supply == null and not (tool in DEFENCE_AREA_TOOLS)):
		return
	if (tool == Tool.TANKPIT or tool == Tool.BUNKER or tool == Tool.OUTPOST) and _dragging:
		_pit_motion()
	var at: = _area_at()
	if at == Vector3.INF:
		return
	var why: = _area_error(at, _pit_yaw() if tool == Tool.TANKPIT else INF)
	if tool == Tool.TANKPIT:
		_ghost_pit(v, n, cl, at, why)
		return
	if tool == Tool.TOWER:
		_ghost_tower(v, n, cl, at, why)
		return
	if tool == Tool.BUNKER:
		_ghost_bunker(v, n, cl, at, why)
		return
	if tool == Tool.SANDBAGS:
		_ghost_sandbags(v, n, cl, at, why)
		return
	if tool == Tool.DUMP and not _dump_below(at):



		var dc: = AREA_OK if why == "" else (AREA_BAD if not why.contains("SUPPLY") else AREA_NEAR)
		var dat: = Vector3(at.x, 0.1, at.z)
		if trench != null and trench.contains_point(at):
			dat = trench.dump_anchor(at, team).at + Vector3.UP * 0.06
		trench._push_box(v, n, cl, dat, Vector3(1.2, 0.06, 1.2), dc)
		return
	if tool in TUNNEL_FIXTURE_TOOLS:


		var fc: = AREA_OK if why == "" else (AREA_BAD if not why.contains("SUPPLY") else AREA_NEAR)
		var fcell: Vector2i = game.tunnels.cell_of(at) if game.tunnels != null else TrenchNet.NONE
		var fat: = at
		if game.tunnels != null and game.tunnels.has(fcell):
			fat = game.tunnels.fixture_anchor(fcell).at
		var fy: float = TunnelNet.FLOOR + 0.06 if bool(game.get("view_below")) else 0.1
		trench._push_box(v, n, cl, Vector3(fat.x, fy, fat.z), Vector3(1.2, 0.06, 1.2), fc)
		return
	if tool == Tool.SHAFT:

		var sc: = AREA_OK if why == "" else (AREA_BAD if not why.contains("SUPPLY") else AREA_NEAR)




		var ts: = TunnelEntrance.trench_site(game, at, team)
		if not ts.is_empty():
			var floor_y: = - TrenchNet.DEPTH + TunnelEntrance.TRENCH_SILL
			if ts.has("why"):
				var rw: Vector3 = trench.centre_of(trench.cell_of(at))
				trench._push_box(v, n, cl, Vector3(rw.x, floor_y + 0.06, rw.z), 
					Vector3(TrenchNet.CELL * 0.92, 0.06, TrenchNet.CELL * 0.92), sc)
				return
			var ta: Vector3 = ts.at
			var tb: = Basis.looking_at(ts.toward, Vector3.UP)
			trench._push_box(v, n, cl, Vector3(ta.x, floor_y + 0.06, ta.z), 
				Vector3(2.0, 0.06, 2.0), sc, tb)
			trench._push_box(v, n, cl, Vector3(ta.x, floor_y + 0.12, ta.z), 
				Vector3(TunnelEntrance.HATCH, 0.06, TunnelEntrance.HATCH), 
				Color(0.05, 0.05, 0.06, 0.7), tb)
			return


		var site: Vector2i = TunnelEntrance.site_cell(game, at, team)
		var sw: Vector3 = trench.centre_of(site if site != TrenchNet.NONE else trench.cell_of(at))
		trench._push_box(v, n, cl, Vector3(sw.x, 0.1, sw.z), 
			Vector3(TrenchNet.CELL * 0.92, 0.06, TrenchNet.CELL * 0.92), sc)
		trench._push_box(v, n, cl, Vector3(sw.x, 0.16, sw.z), 
			Vector3(TunnelEntrance.HATCH, 0.06, TunnelEntrance.HATCH), 
			Color(0.05, 0.05, 0.06, 0.7))
		return
	var col: = AREA_OK
	if why.contains("ENEMY"):
		col = AREA_ENEMY
	elif why.contains("TOO NEAR") or why.contains("NEEDS A BASE"):
		col = AREA_NEAR
	elif why != "":
		col = AREA_BAD
	if tool == Tool.RADAR:
		_ghost_radar(v, n, cl, at, col)
		return
	if tool == Tool.DOCKS:
		_ghost_docks(v, n, cl, at, col)
		return

	if tool == Tool.OUTPOST:
		op_place().ghost(v, n, cl, at, why, AREA_NEAR if why.begins_with("TOO ") and not why.contains("ENEMY") else col)
		return


	if tool == Tool.FOB and FobHouse.enabled:
		var hs = FobHouse.site_of(game, at)
		if hs != null:
			FobHouse.ghost(game, hs, team, trench, v, n, cl, col)
			return

	var pad: = _area_pad()
	trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.z), 
		Vector3(pad, 0.1, pad), col)


	if TOOL_FACILITY[tool] >= 0:
		return
	_ghost_spacing(v, n, cl)



	var ring: = float(Fob.RING_CELLS) * TrenchNet.CELL
	var thin: = TrenchNet.CELL * 0.9
	for side in 4:
		var along: = ring - thin
		var off: = (ring - thin) * 0.5
		var c: Vector3
		var s: Vector3
		match side:
			0: c = Vector3(at.x, 0.12, at.z - off);s = Vector3(along, 0.12, thin)
			1: c = Vector3(at.x, 0.12, at.z + off);s = Vector3(along, 0.12, thin)
			2: c = Vector3(at.x - off, 0.12, at.z);s = Vector3(thin, 0.12, along)
			_: c = Vector3(at.x + off, 0.12, at.z);s = Vector3(thin, 0.12, along)
		trench._push_box(v, n, cl, c, s, Color(col.r, col.g, col.b, col.a * 0.55))







func _ghost_docks(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, at: Vector3, col: Color) -> void :
	var site: = DocksVisual.site_for(game, at)
	if not site.has("at"):
		trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.z), Vector3(3.0, 0.1, 3.0), col)
		return
	var b: Basis = site.basis
	var lay: = DocksVisual.layout()
	var fp: Array = lay.get("footprint", [-15.0, -22.0, 30.0, 31.0])
	var wh: Array = lay.get("wharf", {}).get("rect", [-15.0, -7.0, 30.0, 8.2])
	var hg: Array = lay.get("hangar", {}).get("rect", [1.0, -14.6, 12.0, 23.2])
	var parts: = [

		[float(fp[0]), float(fp[1]), float(fp[2]), float(wh[1]) - float(fp[1]), 0.1, 0.8], 

		[float(wh[0]), float(wh[1]), float(wh[2]), float(wh[3]), 0.16, 1.0], 

		[float(hg[0]), float(hg[1]), float(hg[2]), float(hg[3]), 0.3, 1.0], 
	]
	for d: Dictionary in lay.get("decks", []):
		if String(d.get("name", "")) == "pontoon":
			var r: Array = d.rect
			parts.append([float(r[0]), float(r[1]), float(r[2]), float(r[3]), 0.12, 0.9])
	for part: Array in parts:
		var c: = DocksVisual.world_of(site, float(part[0]) + float(part[2]) * 0.5, 
			float(part[1]) + float(part[3]) * 0.5)
		var y: = 0.1 + float(part[4])
		var k: = float(part[5])
		trench._push_box(v, n, cl, Vector3(c.x, y, c.z), 
			Vector3(float(part[2]), 0.1, float(part[3])), Color(col.r, col.g, col.b, col.a * k), b)





func _ghost_radar(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, at: Vector3, col: Color) -> void :
	var pad: = RadarTruck.PAD
	trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.z), 
		Vector3(pad, 0.1, pad), col)
	var ring: = Color(col.r, col.g, col.b, col.a * 0.6)
	var r: = 3.2
	var segs: = 28
	for i in segs:
		var a: = TAU * float(i) / float(segs)
		var c: = Vector3(at.x + cos(a) * r, 0.12, at.z + sin(a) * r)
		trench._push_box(v, n, cl, c, Vector3(0.36, 0.12, 0.36), ring)

	trench._push_box(v, n, cl, Vector3(at.x, 1.2, at.z), Vector3(0.3, 2.4, 0.3), ring)








func _ghost_spacing(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	if game.supply == null or not SupplyNet.rule_on("--nofobspacing"):
		return
	var net: SupplyNet = game.supply
	var r: = net.own_spacing()
	var col: = Color(AREA_RING_OWN.r, AREA_RING_OWN.g, AREA_RING_OWN.b, 0.5)
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0:
			_ghost_dashes(v, n, cl, f.global_position, r, col)
	if net._has_base(team) and team < net.gates.size() and net.gates[team] != Vector3.INF:
		_ghost_dashes(v, n, cl, net.gates[team], r, col)


func _ghost_dashes(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, at: Vector3, r: float, col: Color) -> void :
	const STEPS: = 48
	var w: = clampf(r * 0.02, 1.0, 2.2)
	var y: = Vector3(0.0, 0.14, 0.0)
	for i in range(0, STEPS, 2):
		var a0: = TAU * float(i) / float(STEPS)
		var a1: = TAU * float(i + 1) / float(STEPS)
		var d0: = Vector3(cos(a0), 0.0, sin(a0))
		var d1: = Vector3(cos(a1), 0.0, sin(a1))
		var q: = [at + d0 * (r - w * 0.5) + y, at + d0 * (r + w * 0.5) + y, 
			at + d1 * (r + w * 0.5) + y, at + d1 * (r - w * 0.5) + y]
		for k in [0, 1, 2, 0, 2, 3]:
			v.append(q[k])
			n.append(Vector3.UP)
			cl.append(col)









func _ghost_pit(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, at: Vector3, why: String) -> void :
	var col: = AREA_OK
	if why.contains("TOO NEAR"):
		col = AREA_NEAR
	elif why != "":
		col = AREA_BAD


	var py: = _pit_yaw()
	var yaw: = py if py != INF else TankPit._yaw_for(game, at, team)
	var d: = TankPit.dims_for(team, game)
	var bay: float = d.get(&"bay_len", TankPit.BAY_LEN)
	var ramp: float = d.get(&"ramp_len", TankPit.RAMP_LEN)
	var b: = Basis(Vector3.UP, yaw)
	var f: = b.z.normalized()
	var faint: = Color(col.r, col.g, col.b, col.a * 0.5)

	trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.z), 
		Vector3(TankPit.BAY_WIDE, 0.1, bay), col, b)
	trench._push_box(v, n, cl, 
		at - f * (bay * 0.5 + ramp * 0.5)
			+ Vector3(0.0, 0.1, 0.0), 
		Vector3(TankPit.BAY_WIDE, 0.1, ramp), faint, b)


	for e: float in [-1.0, 1.0]:
		var side: = Vector3( - f.z, 0.0, f.x) * e
		trench._push_box(v, n, cl, 
			at + side * (TankPit.BAY_WIDE * 0.5 + TankPit.BERM_T * 0.5)
				+ Vector3(0.0, 0.16, 0.0), 
			Vector3(TankPit.BERM_T, 0.22, bay), faint, b)
	trench._push_box(v, n, cl, 
		at + f * (bay * 0.5 + TankPit.BERM_T * 0.5)
			+ Vector3(0.0, 0.24, 0.0), 
		Vector3(TankPit.BAY_WIDE + TankPit.BERM_T * 2.0, 0.38, TankPit.BERM_T), 
		col, b)

	if _pit_press != Vector3.INF:
		var tip: = at + f * (bay * 0.5 + TankPit.BERM_T + 4.0)
		var root: = at + f * (bay * 0.5 + TankPit.BERM_T + 0.6)
		var mid: = (tip + root) * 0.5
		trench._push_box(v, n, cl, mid + Vector3(0.0, 0.16, 0.0), 
			Vector3(0.22, 0.06, tip.distance_to(root)), col, b)
		for e2: float in [-1.0, 1.0]:
			var side2: = Vector3( - f.z, 0.0, f.x) * e2
			var hb: = Basis(Vector3.UP, yaw + e2 * deg_to_rad(35.0))
			trench._push_box(v, n, cl, 
				tip - f * 0.55 + side2 * 0.32 + Vector3(0.0, 0.16, 0.0), 
				Vector3(0.22, 0.06, 1.3), col, hb)






func _ghost_tower(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, at: Vector3, why: String) -> void :
	var col: = AREA_OK
	if why.contains("TOO NEAR"):
		col = AREA_NEAR
	elif why != "":
		col = AREA_BAD
	var faint: = Color(col.r, col.g, col.b, col.a * 0.5)
	var b: = Basis.IDENTITY
	trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.z), 
		Vector3(Tower.TOP, 0.1, Tower.TOP), col, b)
	trench._push_box(v, n, cl, Vector3(at.x, 0.22, at.z), 
		Vector3(Tower.BODY, 0.14, Tower.BODY), faint, b)
	for e: float in [-1.0, 1.0]:
		trench._push_box(v, n, cl, 
			at + Vector3(e * (Tower.BODY * 0.5 - 0.05 + Tower.STUB_LEN * 0.5), 0.16, 0.0), 
			Vector3(Tower.STUB_LEN, 0.22, Tower.STUB_T), faint, b)
	trench._push_box(v, n, cl, 
		at + Vector3(0.0, 0.24, Tower.TOP * 0.5 + 0.5), 
		Vector3(0.9, 0.38, 0.6), col, b)










var _bk_ghost: MeshInstance3D = null
var _bk_ghost_mat: ShaderMaterial = null
var _bk_ghost_key: = ""
var _bk_ghost_t: = -1.0
const BK_GHOST_HZ: = 12.0


func _ghost_bunker(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, at: Vector3, why: String) -> void :
	var flip: = _bunker_flip(at)
	var f: = BUNKER_SCRIPT.fit(game, at, team, flip)
	if not bool(f.get("ok", false)):
		trench._push_box(v, n, cl, Vector3(at.x, 0.1, at.z), Vector3(1.3, 0.08, 1.3), 
			AREA_BAD if not why.contains("ANOTHER") else AREA_NEAR)
		return
	if _bk_ghost == null:
		_bk_ghost_mat = ShaderMaterial.new()
		_bk_ghost_mat.shader = load("res://shaders/bridge_ghost.gdshader")
		_bk_ghost = MeshInstance3D.new()
		_bk_ghost.name = "BunkerGhost"
		_bk_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bk_ghost.material_override = _bk_ghost_mat
		add_child(_bk_ghost)
	var c: Vector3 = f.centre
	var key: = "%d:%d:%d:%d:%d" % [roundi(c.x * 20.0), roundi(c.z * 20.0), int(f.n), 
		int(flip), team]
	var now: = float(Time.get_ticks_msec()) * 0.001
	if key != _bk_ghost_key and (now - _bk_ghost_t >= 1.0 / BK_GHOST_HZ or _bk_ghost.mesh == null):
		_bk_ghost_key = key
		_bk_ghost_t = now
		_bk_ghost.mesh = BUNKER_SCRIPT.ghost_mesh(f, team)
		var st: PackedVector3Array = f.stations
		var ax: = (st[st.size() - 1] - st[0]).normalized()
		_bk_ghost_mat.set_shader_parameter("start", st[0] - ax * BUNKER_SCRIPT.END_OUT)
		_bk_ghost_mat.set_shader_parameter("axis", ax)
		_bk_ghost_mat.set_shader_parameter("reach", 
			st[0].distance_to(st[st.size() - 1]) + 2.0 * BUNKER_SCRIPT.END_OUT)
		_bk_ghost_mat.set_shader_parameter("appear", 1.0)
	_bk_ghost_mat.set_shader_parameter("tint", NEST_TINT_OK if why == "" else NEST_TINT_BAD)
	_bk_ghost.visible = _bk_ghost.mesh != null





func _refresh_ghost() -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var gun: = false


	if _bk_ghost != null:
		_bk_ghost.visible = false

	if _unstake_press != Vector2.INF:

		for p in _unstake_path:
			trench._push_box(v, n, cl, Vector3(p.x, 0.12, p.y), Vector3(0.7, 0.04, 0.7), GRID_BAD)
	elif not build_mode and _stake_hover != TrenchNet.NONE:
		TrenchMarkers.ghost(self, v, n, cl, _stake_hover)
	elif build_mode and _dragging and _erasing and not stroke_active():

		_ghost_erase(v, n, cl)
	elif build_mode and area_tool():
		_ghost_area(v, n, cl)
	elif build_mode and stroke_active():
		_ghost_brush(v, n, cl)
	elif _nest_tool():
		gun = _ghost_nest(v, n, cl)
	elif build_mode and _hover.x > -9000 and tool != Tool.IED:

		var cells: Array = trench.line(_from, _hover) if _dragging else [_hover]
		var spend: = 0
		var cost: = int(RtsSettings.cost(tool))


		var plan: = {}
		if tool == Tool.TUNNEL and not _erasing:
			plan = _tunnel_plan(cells)
			cells = plan.cells
			if plan.hatch != Vector3.INF:
				var hz: = _plane_y()
				trench._push_box(v, n, cl, Vector3(plan.hatch.x, hz + 0.2, plan.hatch.z), 
					Vector3(TunnelEntrance.HATCH, 0.06, TunnelEntrance.HATCH), 
					Color(0.05, 0.05, 0.06, 0.75))
		var k: = 0
		for c: Vector2i in cells:
			var ok: bool
			if _erasing:
				ok = trench.has(c) or trench.staked(c)\
				or trench.wire.has(c) or trench.mines.has(c)\
				or (game.tunnels != null and game.tunnels.staked(c))
			elif not plan.is_empty():
				ok = bool(plan.ok[k])
			else:
				ok = _can_place(c) and budget() - spend >= cost
				if ok:
					spend += cost
			k += 1
			var w: = trench.centre_of(c)


			var tall: = 0.06 if tool != Tool.NETTING else TrenchNet.CAMO_NET.RIDGE_TOP

			var gy: = _plane_y()
			trench._push_box(v, n, cl, Vector3(w.x, gy + 0.12 + tall * 0.5, w.z), 
				Vector3(TrenchNet.CELL * 0.92, tall, TrenchNet.CELL * 0.92), 
				GRID_COL if ok else GRID_BAD)

	if not gun and _nest_ghost != null:
		_nest_ghost.visible = false
		if _nest_ghost_gun != null:
			_nest_ghost_gun.visible = false
		_nest_why = ""

	if not _line_ghost.is_empty() and not line_tool_active():
		for lg in _line_ghost:
			lg.visible = false
	if _net_ghost != null and _net_ghost.visible and not (line_tool_active() and tool == Tool.NETTING):
		_net_ghost.visible = false
	if v.is_empty():
		_ghost.mesh = null
		return
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_ghost.mesh = am


func _process(_delta: float) -> void :

	if _stake_hover != TrenchNet.NONE and ( not is_instance_valid(trench) or not trench.staked(_stake_hover)):
		_stake_hover = TrenchNet.NONE
		_refresh_ghost()


	var still: = PauseHands.still(game)

	if SoldierBrain.orders_on and not Net.puppet() and not still:
		FIELD_ORDER.tick_loose()

		DirectBlow.tick()

	if not Net.puppet() and not _defence_works.lines.is_empty() and not still:
		defence_works().tick(_delta)
	if spectating:


		if _bg_words != "" or (_bg != null and _bg.visible):
			_bridge_ghost_hide()
		_draw_markers()


		if _strike or _strike_was_up or _markers_note_until > 0.0:
			_ui_overlay.queue_redraw()
		_strike_was_up = _strike
		return
	if build_mode and area_tool():



		_refresh_ghost()
	elif build_mode and stroke_active():
		_brush_tick(_delta)
	elif _nest_aiming():


		_nest_motion()
		_refresh_ghost()
	elif nest_follow_on and _nest_tool() and not _dragging and MgNest.lip_on:


		var gp: = _ground_under_mouse()
		if gp != Vector3.INF and (_nest_asked == Vector3.INF
				or Vector2(gp.x - _nest_asked.x, gp.z - _nest_asked.z).length() > NEST_ASK_MOVE):
			_nest_asked = gp
			_hover = _cell_under_mouse()
			_refresh_ghost()
	elif build_mode and _dragging:
		var c: = _cell_under_mouse()
		if c != _hover:
			_hover = c
			_refresh_ghost()
	_tick_nest_ghost(_delta)
	_tick_bridge_ghost(_delta)
	_update_hull_ghosts()

	if way_back_drag != null:
		way_back_drag.tick()
	_refresh_glow(_delta)
	if build_mask != null:
		build_mask.tick(_delta)
	_prune_selection()
	_sync_rings()
	_draw_markers()
	if _hover_plate != null:
		_hover_plate.tick(_delta)
	if _dossier != null:
		_dossier.tick(_delta)


	if not still:
		BORROWED.tick()
		if order_drag != null:
			order_drag.tick()

	HOLD_WATCH.tick(self, _delta)

	if not still:
		_rocket_wait_tick()
	if _hc_alerts != null and not still:
		_hc_alerts.tick(_delta)
	if _nuke_clock != null and not still:
		_nuke_clock.tick(_delta)







	var rally_up: = selected_facility != null or selected_radar != null
	var op_up: bool = _op_place != null and _op_place.up()



	var mk = game.get("unit_markers")
	_markers_mode = mk if mk is int else UnitBadge.Markers.OFF




	var men_ui: = unit_ui_on()
	if Engine.get_process_frames() % SpeechBubbles.TICK_EVERY == 0\
	and (men_ui or SpeechBubbles.for_voices(game)):
		_bubbles.tick(game)


	var rearm_up: bool = REARM_MARK.live(game)
	var pen_up: bool = PenMark.live(game) or SupplyDropMark.live(game)
	if _markers_mode != UnitBadge.Markers.OFF or _markers_note_until > 0.0\
	or not _badges.is_empty() or not selected_men.is_empty()\
	or not selected_vehicles.is_empty() or squad_held\
	or rally_up or _rally_was_up or _area_why_up() or op_up or _op_was_up\
	or _aiming != null or not _fire_pulses.is_empty() or _gauge_live() or _standing_live()\
	or rearm_up or _rearm_was_up or pen_up or _pen_was_up\
	or _strike or _strike_was_up\
	or HOLD_WATCH.live() or _hold_was_live\
	or (men_ui and (_bubbles.live() or _bubbles_were_live)):
		_overlay.queue_redraw()
		_ui_overlay.queue_redraw()
	_hold_was_live = HOLD_WATCH.live()
	_rally_was_up = rally_up
	_rearm_was_up = rearm_up
	_pen_was_up = pen_up
	_strike_was_up = _strike
	_bubbles_were_live = men_ui and _bubbles.live()
	_why_was_up = build_mode and area_tool() and not _erasing and not spectating
	_op_was_up = op_up

















func _sync_rings() -> void :
	var want: Array = []
	for m in selected_men:
		if is_instance_valid(m) and m.body != null:
			want.append(m.body)



	var sq: = selected_squad()
	if squad_held and sq != null:
		for m in sq.members:
			if is_instance_valid(m) and m.body != null and not m.body.dead:
				want.append(m.body)
	for b in _ringed:
		if is_instance_valid(b) and not want.has(b):
			b.selected = false
	for b in want:
		b.selected = true
	_ringed = want





var _ringed: Array = []



const CHAIN_LINE: = preload("res://scripts/ui/chain_line.gd")













func _draw_supply(im: ImmediateMesh) -> void :
	if game == null or game.supply == null:
		return
	var net: SupplyNet = game.supply
	for f: Fob in net.fobs:
		if not is_instance_valid(f):
			continue
		var mine: = f.team == team


		if f == selected_fob:
			_solid_ring(im, f.global_position, f.pad() * 0.64, SEL_COL)
			_solid_ring(im, f.global_position, f.pad() * 0.68, 
				Color(SEL_COL.r, SEL_COL.g, SEL_COL.b, 0.35))
		if build_mode and area_tool():






			if TOOL_FACILITY[tool] >= 0:


				if mine and f.built and build_mask == null:
					_dashed_ring(im, f.global_position, Facility.NEAR_BASE, 
						AREA_RING_OWN)
			elif mine and SupplyNet.rule_on("--nofobspacing"):



				pass
			elif mine:


				_dashed_square(im, f.global_position, 
					f.traffic_rect().size.x + SupplyNet.OWN_BASE_GAP, AREA_RING_OWN)
			else:
				_dashed_ring(im, f.global_position, net.enemy_spacing(), AREA_RING_ENEMY)
		if not mine or not f.built:
			continue



		var link: Dictionary = net.links.get(f.get_instance_id(), {})
		var to = link.get("to", null)
		if to != null and not is_instance_valid(to):
			continue
		var target: Vector3 = net.gates[f.team] if to == null\
		else FobHouse.chain_end(to)
		var live: = net.is_live(f)
		var col: = Color(0.42, 0.92, 0.52, 0.7) if live\
		else Color(0.62, 0.62, 0.66, 0.4)

		if CHAIN_LINE.look_new:
			col = CHAIN_LINE.ink(live, _men_gold())


		var chain_roads: Array = link.get("roads", [])
		if CHAIN_LINE.on and not chain_roads.is_empty():
			var pts: PackedVector3Array = CHAIN_LINE.points(game, f, chain_roads, target)

			_line_begin(im)

			if CHAIN_LINE.look_new and live:
				CHAIN_LINE.under(im, pts)
			im.surface_set_color(col)
			for i in range(1, pts.size()):
				if live or i % 2 == 1:
					im.surface_add_vertex(pts[i - 1])
					im.surface_add_vertex(pts[i])
			continue
		var a: = FobHouse.chain_end(f) + Vector3.UP * 0.4
		var b: = target + Vector3.UP * 0.4
		if CHAIN_LINE.look_new and live:
			_line_begin(im)
			CHAIN_LINE.under(im, PackedVector3Array([a, b]))
		if live:
			_line(im, a, b, col)
		else:



			var steps: = maxi(4, int(a.distance_to(b) / 4.0))
			for i in range(0, steps, 2):
				_line(im, a.lerp(b, float(i) / float(steps)), 
					a.lerp(b, float(i + 1) / float(steps)), col)






func _line(im: ImmediateMesh, a: Vector3, b: Vector3, col: Color) -> void :
	_line_begin(im)
	im.surface_set_color(col)
	im.surface_add_vertex(a)
	im.surface_set_color(col)
	im.surface_add_vertex(b)










func _gather_aircraft(im: ImmediateMesh, brackets: Array) -> void :
	for d in game.drones:
		if not is_instance_valid(d):
			continue
		if d.team == team:


			if not spectating and not _drone_held(d):
				continue


			if im != null:
				_area_ring(im, d.area, d.area_radius, 
					Color(PICK_COL.r, PICK_COL.g, PICK_COL.b, 0.34))
			brackets.append([d.global_position, DRONE_FRIEND_COL])
		else:



			var t: = float(Time.get_ticks_msec()) * 0.001
			var a: float = DRONE_ENEMY_COL.a * (0.62 + 0.38 * absf(sin(t * 4.4)))
			brackets.append([d.global_position, Color(DRONE_ENEMY_COL.r, 
				DRONE_ENEMY_COL.g, DRONE_ENEMY_COL.b, a)])



















func _draw_aircraft_only(im: ImmediateMesh) -> void :


	var lane: = _strike and free_strikes
	if game == null or (game.drones.is_empty() and not lane and not _nuke):
		return
	var brackets: Array = []
	_line_open = false
	if not game.drones.is_empty():
		_gather_aircraft(im, brackets)
	if lane:
		_draw_strike_lane(im)

	if _nuke:
		_draw_nuke_rings(im)

	if _sf_aim != null and _sf_aim.active:
		_sf_aim.draw(im)
	if _line_open:
		im.surface_end()
		_line_open = false
	if brackets.is_empty():
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_never_empty(im, 3)
	for br in brackets:
		_drone_bracket(im, br[0], br[1])
	im.surface_end()





func _draw_markers() -> void :
	var im: = _marks.mesh as ImmediateMesh
	im.clear_surfaces()

	if _ink != null:
		_ink.begin(game)
	if spectating:
		_draw_aircraft_only(im)
		if _ink != null:
			_ink.end()
		return






	_line_open = false
	_draw_supply(im)
	if _line_open:
		im.surface_end()
		_line_open = false
	var sq: = selected_squad()



	var ops: = _my_operators()



	var cue_board: = _hover_board_target()
	var cue_hatch: = _hover_hatch_target()
	var cue_medic = _hover_medic_target()
	var cue_free = _hover_free_target() if cue_medic == null else null
	var cue_take = _hover_take_target() if cue_medic == null and cue_free == null else null
	var cue_build: = _hover_build_target()
	var cue_house = _hover_garrison_target()
	var cue_attack = _hover_attack_target()






	if cue_attack != null:
		cue_house = null


	if _placing != Placing.NONE:
		cue_board = null
		cue_hatch = []
		cue_medic = null
		cue_free = null
		cue_take = null
		cue_build = Vector3.INF
		cue_house = null
		cue_attack = null





	if _reticle != null:
		_reticle.offer(cue_attack)
	var cue_attack_mark = cue_attack if _reticle == null else null


	var dug_cue: FobBunker = (cue_house as FobBunker) if (cue_house is FobBunker and FobBunker.place_on) else null

	if _pointer_marks != null:
		_offer_pointer(cue_board, cue_hatch, cue_medic, cue_free, cue_take, cue_build, cue_house, cue_attack)



	_update_ghosts(cue_board != null or not cue_hatch.is_empty() or cue_medic != null
		or cue_free != null or cue_take != null or cue_build != Vector3.INF or cue_house != null
		or cue_attack != null)


	if _pointer_marks != null:
		cue_board = null
		cue_hatch = []
		cue_medic = null
		cue_free = null
		cue_take = null
		cue_build = Vector3.INF
		cue_house = null











	var working: = _working_men()








	var brackets: Array = []
	_bands.clear()
	_arcs.clear()
	_draw_lines(im, sq, ops, brackets)

	if _ink != null and AssaultPlanInk.on:
		AssaultPlanInk.draw(self, _ink)
	if _ink != null:
		_ink.end()










	var cue_drop: = Vector3.INF
	if not _dropping.is_empty():
		cue_drop = _ground_under_mouse()
	var ghosts_up: = _ghosts != null and _ghosts.is_up() and not _ghost_plan.is_empty()


	if cue_attack != null:
		_queue_attack_arcs(cue_attack)
	if brackets.is_empty() and cue_board == null and cue_medic == null\
	and cue_free == null and cue_take == null and cue_build == Vector3.INF and cue_house == null\
	and cue_attack_mark == null and working.is_empty() and _bands.is_empty()\
	and cue_drop == Vector3.INF and cue_hatch.is_empty() and not ghosts_up\
	and _arcs.is_empty() and dug_cue == null:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_never_empty(im, 3)
	for arc in _arcs:
		_arc_dots(im, arc[0], arc[1], arc[2])

	if ghosts_up:
		for e in _ghost_plan:
			if is_instance_valid(e[0]) and SoldierBrain.posts(e[0].stance):
				var gp: Vector3 = e[2]
				_ghost_disc(im, Vector3(gp.x, gp.y + 0.08, gp.z), 0.78, WORLD_WORDS.men(DEFEND_COL, _men_gold()))
	for br in brackets:
		_drone_bracket(im, br[0], br[1])
	for bd in _bands:
		_band_ring(im, bd[0], bd[1], bd[2])
	if cue_build != Vector3.INF:
		_hammer(im, cue_build + Vector3.UP * 2.6, BUILD_COL)
	for m in working:



		_hammer(im, m.body.global_position + Vector3.UP * 2.15, 
			Color(BUILD_COL, 0.62), 0.66)
	if cue_board != null:



		var box: Vector3 = Vehicle.HULL[cue_board.kind]
		_board_chevrons(im, cue_board.global_position + Vector3.UP * (box.y + 2.3))
	if not cue_hatch.is_empty():




		var h: TunnelEntrance = cue_hatch[0]
		var base: Vector3 = h.ladder_foot() if bool(game.get("view_below"))\
		else h.global_position
		var going_down: bool = cue_hatch[1]



		_board_chevrons(im, base + Vector3.UP * (2.3 if going_down else 0.5), not going_down)
	if cue_medic != null:
		_medic_cross(im, cue_medic.body.global_position + Vector3.UP * 1.15)
	if cue_free != null:

		_free_mark(im, cue_free.body.global_position + Vector3.UP * 1.05)
	if cue_take != null:
		_take_mark(im, cue_take.global_position + Vector3.UP * 1.05)
	if cue_attack_mark != null:
		_attack_reticle(im, _attack_mark_at(cue_attack_mark), ATTACK_COL)
	if cue_drop != Vector3.INF:



		_drop_mark(im, cue_drop + Vector3.UP * 2.2, WORLD_WORDS.men(DROP_COL, _men_gold()))
	if cue_house != null:



		var cue_h: float = cue_house.cue_height() if (cue_house is Tower or cue_house is BUNKER_SCRIPT)\
		else BuildingGen.WALL_H + 2.4



		if not BLOCK_TAKE.old and cue_house.get("block") != null:
			cue_h = BLOCK_TAKE.cue_height(cue_house.block, cue_house.block.focus)
		_garrison_house(im, cue_house.centre + Vector3.UP * cue_h, GARRISON_COL)

	if dug_cue != null:
		_dug_marks(im, dug_cue)
	im.surface_end()





func _offer_pointer(board, hatch: Array, medic, free, take, build: Vector3, house, attack) -> void :
	var kind: int = POINTER_MARKS.Kind.NONE
	var key = null
	if attack != null:
		pass
	elif _placing == Placing.ATTACK:
		kind = POINTER_MARKS.Kind.ATTACK_MOVE if _ground_under_mouse() != Vector3.INF else POINTER_MARKS.Kind.CANNOT
	elif _placing != Placing.NONE:
		pass
	elif medic != null:
		kind = POINTER_MARKS.Kind.TREAT
		key = medic
	elif free != null:
		kind = POINTER_MARKS.Kind.PRISONER
		key = free
	elif take != null:
		kind = POINTER_MARKS.Kind.PRISONER
		key = take
	elif build != Vector3.INF:
		kind = POINTER_MARKS.Kind.BUILD
		key = Vector3i(build.round())
	elif not hatch.is_empty():
		kind = POINTER_MARKS.Kind.GET_IN if bool(hatch[1]) else POINTER_MARKS.Kind.GET_OUT
		key = hatch[0]
	elif board != null:
		kind = POINTER_MARKS.Kind.GET_IN
		key = board
	elif house != null:
		kind = POINTER_MARKS.Kind.GET_IN
		key = house
	_pointer_marks.call("offer", kind, key)







func _draw_lines(im: ImmediateMesh, sq: Squad, ops: Array, brackets: Array) -> void :


	_line_open = false





	for o in ops:


		if not fire_marks_all and _picking != o and not _holds_body(o.body):
			continue
		var at: Vector3 = o.body.global_position + Vector3.UP * 0.05
		_dashed_ring(im, at, 0.92, PICK_COL if o.ready_to_launch()
			else Color(PICK_COL.r, PICK_COL.g, PICK_COL.b, 0.28))




	if _picking != null:
		var at: = _ground_under_mouse()
		if at != Vector3.INF:
			_area_ring(im, at, _pick_radius, PICK_COL)





	if _aiming != null and is_instance_valid(_aiming):


		var at2: = _fire_from if _fire_drag else _ground_under_mouse()


		var gu: Node3D = null if _fire_drag or _aim_air else _gun_target_under_mouse(_aiming)
		if gu != null:
			at2 = gu.global_position
		if at2 != Vector3.INF:
			var why: String = _aim_refusal(_aiming, at2)
			if gu != null:
				_draw_gun_mark(im, gu, why == "")
			else:
				_draw_fire_circle(im, at2, _aim_radius, why == "")



			var anchor: Vector3 = _aiming.gun_position()
			if _aiming is MortarTeam:



				if why == "":
					_arcs.append([(_aiming as MortarTeam).arc_from(), 
						Vector3(at2.x, _deck_at(at2), at2.z), ARC_COL])
			elif anchor != Vector3.INF:
				var gp: Vector3 = anchor + Vector3.UP * 0.1
				var col: = Color(FIRE_COL.r, FIRE_COL.g, FIRE_COL.b, 0.34)
				_line_begin(im)
				im.surface_set_color(col)
				im.surface_add_vertex(gp)
				im.surface_set_color(col)
				im.surface_add_vertex(Vector3(at2.x, 0.1, at2.z))


	if standing_fire_on and _standing_live():
		_draw_standing(im)

	if _strike:
		_draw_strike_lane(im)

	if _drone_aim:
		_draw_drone_aim(im)

	if _nuke:
		_draw_nuke_rings(im)

	if _sf_aim != null and _sf_aim.active:
		_sf_aim.draw(im)

	_draw_nuke_target(im)

	if not _fire_pulses.is_empty():
		var now: = float(Time.get_ticks_msec()) * 0.001
		for i in range(_fire_pulses.size() - 1, -1, -1):
			var pu: Array = _fire_pulses[i]
			var u: = (now - float(pu[2])) / PULSE_S
			if u >= 1.0:
				_fire_pulses.remove_at(i)
				continue
			var ease: = 1.0 - (1.0 - u) * (1.0 - u)

			var pcol: Color = SMOKE_COL if pu.size() > 3 and bool(pu[3]) else FIRE_COL
			var pc: = Color(pcol.r, pcol.g, pcol.b, 0.85 * (1.0 - u))
			var c: = Vector3((pu[0] as Vector3).x, 0.12, (pu[0] as Vector3).z)
			_ring(im, c, float(pu[1]) * (1.0 + 0.55 * ease), pc)
			_ring(im, c, float(pu[1]) * (1.0 - 0.35 * ease), Color(pc.r, pc.g, pc.b, pc.a * 0.6))





	if not _dropping.is_empty():
		var dat: = _ground_under_mouse()
		if dat != Vector3.INF:
			var drop_col: Color = WORLD_WORDS.men(DROP_COL, _men_gold())
			var faint: = Color(drop_col.r, drop_col.g, drop_col.b, 0.34)
			for pair in _drop_plan(dat, _dropping.filter(_can_drop)):
				var hp: Vector3 = (pair[0] as Vehicle).global_position


				var sp: Vector3 = RoofDrop.shown(game, pair[1], pair[0])
				_dashed_ring(im, sp + Vector3(0.0, 0.14, 0.0), DROP_RING, drop_col)
				_line_begin(im)
				im.surface_set_color(faint)
				im.surface_add_vertex(hp)
				im.surface_set_color(faint)
				im.surface_add_vertex(sp + Vector3(0.0, 0.1, 0.0))






	var ringed: Array = []
	for vb: Vehicle in selected_vehicles:
		if is_instance_valid(vb) and not vb.dead and vb.launcher != null:
			ringed.append(vb.launcher)
	if _aiming != null and is_instance_valid(_aiming) and _aiming is GradLauncher\
	and not ringed.has(_aiming):
		ringed.append(_aiming)


	for gl3: GradLauncher in ringed:
		var gp3: Vector3 = gl3.gun_position()
		if gp3 == Vector3.INF:
			continue
		_bands.append([gp3, gl3.reach_max(), REACH_COL])
		_bands.append([gp3, gl3.reach_min(), REACH_MIN_COL])




	for veh2: Vehicle in my_vehicles():
		var gl: GradLauncher = veh2.launcher
		if gl == null or gl.owed <= 0 or gl.target == Vector3.INF:
			continue

		if not fire_marks_all and _aiming != gl and not selected_vehicles.has(veh2):
			continue
		_area_ring(im, gl.target, gl.sheaf, 
			Color(FIRE_COL.r, FIRE_COL.g, FIRE_COL.b, 0.4))









	for mt: MortarTeam in _my_mortars():
		if mt.owed <= 0 or mt.target == Vector3.INF or not _mortar_held(mt):
			continue

		if mt.laying_smoke():
			var sc: = Color(SMOKE_COL.r, SMOKE_COL.g, SMOKE_COL.b, 0.4)
			for sp: Vector3 in mt.smoke_marks:
				var sp2: = Vector3(sp.x, 0.12, sp.z)
				_ring(im, sp2, SmokeCloud.RADIUS * SmokeCloud.BLOCK_FRACTION, sc)
				_ring(im, sp2, 0.85, Color(sc.r, sc.g, sc.b, 0.8))
		else:
			_area_ring(im, mt.target, mt.sheaf, 
				Color(FIRE_COL.r, FIRE_COL.g, FIRE_COL.b, 0.4))
		if mt.state == MortarTeam.State.FIRING or mt.state == MortarTeam.State.SETTING:
			_arcs.append([mt.arc_from(), mt.target, ARC_COL])







	_gather_aircraft(im, brackets)




	for veh: Vehicle in selected_vehicles:
		var vbox: Vector3 = Vehicle.HULL[veh.kind]
		var vc: Vector3 = veh.global_position + Vector3.UP * 0.07
		_ring(im, vc, maxf(vbox.x, vbox.z) * 0.62, VEHICLE_COL)


		var vto: Vector3 = veh.order_point()

		var vp: = _pend_at(_pend_hulls, veh, vto if veh.has_orders() else Vector3.INF)
		if vp != Vector3.INF:
			vto = vp
		if (veh.has_orders() or vp != Vector3.INF) and vto != Vector3.INF:
			var vd: = Vector3(vto.x, 0.09, vto.z)

			if veh.way_back != null and _ink != null:
				var rem: PackedVector3Array = veh.way_back.remaining()
				var hc: Color = _ink.ink(OrderInk.Ink.HULL)
				var prev: = vc
				for i in range(1, rem.size()):
					var q: = Vector3(rem[i].x, 0.09, rem[i].z)
					if i == 1:
						_ink.order(vc, q, hc, OrderInk.Mark.NONE, false, maxf(vbox.x, vbox.z) * 0.62)
					else:
						_ink.seg(prev, q, hc, 0.0, 0.0, OrderInk.SETTLED_S)
					prev = q
				_ink.mark(vd, OrderInk.Mark.RING, hc, OrderInk.HULL_RING_R)
				continue
			if _ink != null:

				_ink.order(vc, vd, _ink.ink(OrderInk.Ink.HULL), OrderInk.Mark.RING, true, 
					maxf(vbox.x, vbox.z) * 0.62, OrderInk.HULL_RING_R, veh.get_instance_id())
				continue
			_line_begin(im)
			im.surface_set_color(VEHICLE_ORDER_COL)
			im.surface_add_vertex(vc)
			im.surface_set_color(VEHICLE_ORDER_COL)
			im.surface_add_vertex(vd)
			_ring(im, vd, 1.3, VEHICLE_COL)









	if squad_held and sq != null:
		if sq.cmd != Squad.Cmd.NONE:
			var c: = Vector3(sq.cmd_at.x, 0.08, sq.cmd_at.z)
			if _ink != null:
				_ink.mark(c, OrderInk.Mark.RING, _ink.ink(OrderInk.Ink.MOVE), OrderInk.SQUAD_RING_R)
			else:
				_ring(im, c, 1.1, SEL_COL)
				_ring(im, c, 0.7, SEL_COL)















	if _placing != Placing.NONE:
		_draw_placing(im)
	elif standing_preview_up:
		_draw_secure_preview(im)

	if direct_plan != null:
		direct_plan.draw(im)

	if order_drag != null:
		order_drag.draw(im)

	if way_back_drag != null:
		way_back_drag.draw(im)




	if atgm_drag != null or (ATGM_DRAG.on and not selected_men.is_empty()):
		atgm_drag_of().draw(im)





	var goals: Array = []
	var areas: Array = []
	for m in selected_men:
		var p: Vector3 = m.body.global_position + Vector3.UP * 0.07
		var own: bool = m.has_order()
		var d: Vector3 = m.order_at if own else squad_end_of(m)

		var pd: = _pend_at(_pend_men, m, d)
		if pd != Vector3.INF:
			pd.y += 0.09
			if _ink != null:
				_ink.want(p, pd, _ink.ink(OrderInk.Ink.MOVE), OrderInk.Mark.DOT, m.get_instance_id())
				continue
			_line_begin(im)
			im.surface_set_color(MAN_ORDER_COL)
			im.surface_add_vertex(p)
			im.surface_set_color(MAN_ORDER_COL)
			im.surface_add_vertex(pd)
			_ring(im, pd, 0.42, MAN_COL)
			continue

		var atk: = attack_goal_of(m)
		if SoldierBrain.orders_on and atk != Vector3.INF:
			var g: = Vector3(atk.x, 0.09, atk.z)
			if _ink != null:

				_ink.want(p, g, _ink.ink(OrderInk.Ink.ATTACK), OrderInk.Mark.GOAL, m.get_instance_id(), false)
			else:
				_line_begin(im)
				im.surface_set_color(ORDER_RED_FAINT)
				im.surface_add_vertex(p)
				im.surface_set_color(ORDER_RED)
				im.surface_add_vertex(g)
			var seen: = false
			for q in goals:
				if (q as Vector3).distance_to(g) < 0.5:
					seen = true
					break
			if not seen:
				goals.append(g)
			continue
		if SoldierBrain.orders_on and m.order_kind == SoldierBrain.OrderKind.SECURE\
		and m.secure_at != Vector3.INF:
			var key: = [Vector3(m.secure_at.x, 0.0, m.secure_at.z), m.secure_r]
			if not areas.has(key):
				areas.append(key)
			if d != Vector3.INF:
				d.y += 0.09
				if _ink != null:
					_ink.want(p, d, _ink.ink(OrderInk.Ink.MOVE), OrderInk.Mark.POST, m.get_instance_id())
					continue
				_line_begin(im)
				im.surface_set_color(SECURE_FAINT)
				im.surface_add_vertex(p)
				im.surface_set_color(SECURE_COL)
				im.surface_add_vertex(d)
				_post_mark(im, d, SECURE_COL)
			continue
		if d != Vector3.INF:
			d.y += 0.09



			var post: bool = m.defending() or ( not own and SoldierBrain.stances_on
				and SoldierBrain.posts(m.stance))
			if _ink != null:

				_ink.want(p, d, _ink.ink(OrderInk.Ink.MOVE), 
					OrderInk.Mark.POST if post else OrderInk.Mark.DOT, m.get_instance_id())
				continue
			_line_begin(im)
			im.surface_set_color(MAN_ORDER_COL)
			im.surface_add_vertex(p)
			im.surface_set_color(MAN_ORDER_COL)
			im.surface_add_vertex(d)
			if post:
				_post_mark(im, d, DEFEND_COL)
			else:
				_ring(im, d, 0.42, MAN_COL)
	if _ink != null:
		_ink.flush()
	for g in goals:
		if _ink != null:
			_ink.mark(g, OrderInk.Mark.GOAL, _ink.ink(OrderInk.Ink.ATTACK))
			continue
		_ring(im, g, 1.1, ORDER_RED)
		_ring(im, g, 0.7, ORDER_RED)
	if waypoints_on:
		_draw_routes(im)
	for ar in areas:
		_area_ring(im, ar[0], float(ar[1]), WORLD_WORDS.men(SECURE_FAINT, _men_gold()))



	if _ghosts != null and _ghosts.is_up():

		var def_col: Color = WORLD_WORDS.men(DEFEND_COL, _men_gold())
		var def_faint: Color = WORLD_WORDS.men(DEFEND_FAINT, _men_gold())
		for e in _ghost_plan:
			var gm = e[0]
			if not is_instance_valid(gm) or not SoldierBrain.posts(gm.stance):
				continue
			var gp: Vector3 = e[2]
			var g: = Vector3(gp.x, gp.y + 0.09, gp.z)
			var gf: Vector3 = e[3]
			_ring(im, g, 0.55, def_col)
			if gf.length_squared() > 0.01:
				var a: = g + gf * 0.7
				var b: = g + gf * 1.25
				var side: = Vector3( - gf.z, 0.0, gf.x) * 0.22
				_line_begin(im)
				for pr in [[a, b], [b, b - gf * 0.26 + side], [b, b - gf * 0.26 - side]]:
					im.surface_set_color(def_col)
					im.surface_add_vertex(pr[0])
					im.surface_set_color(def_col)
					im.surface_add_vertex(pr[1])
			var mp3: Vector3 = gm.body.global_position + Vector3.UP * 0.07
			if mp3.distance_to(g) > 1.2:
				_line_begin(im)
				im.surface_set_color(Color(def_faint, 0.0))
				im.surface_add_vertex(mp3)
				im.surface_set_color(def_faint)
				im.surface_add_vertex(g)
	if _line_open:
		im.surface_end()
		_line_open = false





func _draw_box() -> void :
	if not _boxing:
		return
	var r: = Rect2(_box_from, Vector2.ZERO).expand(_box_to)
	if r.size.length() < BOX_MIN:
		return


	_ui_overlay.draw_rect(r, WORLD_WORDS.men(Color(MAN_COL.r, MAN_COL.g, MAN_COL.b, 0.1), _men_gold()), true)
	_ui_overlay.draw_rect(r, WORLD_WORDS.men(Color(MAN_COL.r, MAN_COL.g, MAN_COL.b, 0.85), _men_gold()), false, 1.5)






func _area_ring(im: ImmediateMesh, at: Vector3, r: float, col: Color) -> void :
	_line_begin(im)
	var c: = Vector3(at.x, 0.1, at.z)
	_ring(im, c, r, col)
	_ring(im, c, r * 0.94, Color(col.r, col.g, col.b, col.a * 0.4))
	var faint: = Color(col.r, col.g, col.b, col.a * 0.5)
	for d in [Vector3.RIGHT, Vector3.FORWARD]:
		im.surface_set_color(faint)
		im.surface_add_vertex(c - d * r)
		im.surface_set_color(faint)
		im.surface_add_vertex(c + d * r)





func _fire_dots(im: ImmediateMesh, c: Vector3, r: float, dot: Color) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = 4242
	_line_begin(im)
	for i in FIRE_DOTS:
		var a: = rng.randf() * TAU
		var d: = (rng.randf() * 0.5 + rng.randf() * 0.5) * r * 0.92
		var p: = c + Vector3(cos(a) * d, 0.0, sin(a) * d)
		var k: = maxf(r * 0.022, 0.35)
		im.surface_set_color(dot)
		im.surface_add_vertex(p + Vector3( - k, 0.0, - k))
		im.surface_set_color(dot)
		im.surface_add_vertex(p + Vector3(k, 0.0, k))
		im.surface_set_color(dot)
		im.surface_add_vertex(p + Vector3( - k, 0.0, k))
		im.surface_set_color(dot)
		im.surface_add_vertex(p + Vector3(k, 0.0, - k))







func _draw_standing(im: ImmediateMesh) -> void :
	for l in _standing:
		if l == null or not is_instance_valid(l) or not l.standing() or not _holds_battery(l):
			continue
		var at: Vector3 = l.standing_at
		var r: float = l.standing_r
		var col: = Color(FIRE_COL.r, FIRE_COL.g, FIRE_COL.b, FIRE_COL.a * 0.8)
		_area_ring(im, at, r, col)
		var c: = Vector3(at.x, 0.12, at.z)
		_ring(im, c, r * 1.012, Color(col.r, col.g, col.b, col.a * 0.5))
		_fire_dots(im, c, r, Color(col.r, col.g, col.b, col.a * 0.5))
		var anchor: Vector3 = l.gun_position()
		if anchor != Vector3.INF:
			var lc: = Color(FIRE_COL.r, FIRE_COL.g, FIRE_COL.b, 0.3)
			_line_begin(im)
			im.surface_set_color(lc)
			im.surface_add_vertex(anchor + Vector3.UP * 0.1)
			im.surface_set_color(lc)
			im.surface_add_vertex(Vector3(at.x, 0.1, at.z))





func _draw_gun_mark(im: ImmediateMesh, u: Node3D, ok: bool) -> void :
	var col: = FIRE_COL if ok else FIRE_BAD_COL
	var r: = GUN_MARK_MAN
	if u is Vehicle:
		var box: Vector3 = Vehicle.HULL[(u as Vehicle).kind]
		r = maxf(box.x, box.z) * 0.5 + 1.4
	var c: = Vector3(u.global_position.x, u.global_position.y + 0.15, u.global_position.z)
	_ring(im, c, r, col)
	_ring(im, c, r * 1.03, Color(col.r, col.g, col.b, col.a * 0.55))
	_ring(im, c, r * 1.25, Color(col.r, col.g, col.b, col.a * 0.3))
	for k in 4:
		var a: = TAU * 0.25 * float(k)
		var d: = Vector3(cos(a), 0.0, sin(a))
		im.surface_set_color(col)
		im.surface_add_vertex(c + d * r * 0.55)
		im.surface_set_color(col)
		im.surface_add_vertex(c + d * r * 1.5)
	var t: = float(Time.get_ticks_msec()) * 0.001
	var a0: = fmod(t / 1.2, 1.0) * TAU
	var steps: = 8
	for i in steps:
		var aa: = a0 + TAU * 0.25 * float(i) / float(steps)
		var ab: = a0 + TAU * 0.25 * float(i + 1) / float(steps)
		var sc: = Color(1.0, 0.86, 0.66, col.a * float(i + 1) / float(steps))
		im.surface_set_color(sc)
		im.surface_add_vertex(c + Vector3(cos(aa), 0.0, sin(aa)) * r * 1.12)
		im.surface_set_color(sc)
		im.surface_add_vertex(c + Vector3(cos(ab), 0.0, sin(ab)) * r * 1.12)













func _draw_smoke_plan(im: ImmediateMesh, at: Vector3, r: float, ok: bool) -> void :
	var col: = SMOKE_COL if ok else FIRE_BAD_COL
	var mt: MortarTeam = _aiming as MortarTeam if is_instance_valid(_aiming) and _aiming is MortarTeam else null
	var c: = Vector3(at.x, 0.12, at.z)
	_area_ring(im, at, r, Color(col.r, col.g, col.b, col.a * 0.5))
	_ring(im, c, r * 1.012, Color(col.r, col.g, col.b, col.a * 0.25))
	var n: = MortarSmoke.rounds_for(r)
	if mt != null:
		n = clampi(mini(n, mt.rounds), 1, MortarSmoke.MAX_ROUNDS)
	var ax: = MortarSmoke.axis_for(mt.gun_position() if mt != null else Vector3.INF, at)
	var side: = Vector3( - ax.z, 0.0, ax.x)
	_line_begin(im)
	for k in 3:
		var o: = side * (0.16 * float(k - 1))
		var lc: = Color(col.r, col.g, col.b, col.a * (1.0 if k == 1 else 0.4))
		im.surface_set_color(lc)
		im.surface_add_vertex(c - ax * r + o)
		im.surface_set_color(lc)
		im.surface_add_vertex(c + ax * r + o)
	var hide_r: = SmokeCloud.RADIUS * SmokeCloud.BLOCK_FRACTION
	var pts: = MortarSmoke.marks(c, r, n, ax)
	for i in pts.size():
		var p: Vector3 = pts[i]
		_ring(im, p, hide_r, Color(col.r, col.g, col.b, col.a * (0.7 if i == 0 else 0.5)))
		_ring(im, p, 0.85, col)
	if _fire_drag:
		var cur: = _ground_under_mouse()
		if cur != Vector3.INF:
			var arm: = Vector3(cur.x - c.x, 0.0, cur.z - c.z)
			if arm.length_squared() > 0.01:
				var dir: = arm.normalized()
				var rim: = c + dir * r
				var perp: = Vector3( - dir.z, 0.0, dir.x)
				_line_begin(im)
				for pr in [[c, rim], [rim - perp * r * 0.06, rim + perp * r * 0.06]]:
					im.surface_set_color(col)
					im.surface_add_vertex(pr[0])
					im.surface_set_color(col)
					im.surface_add_vertex(pr[1])


func _draw_fire_circle(im: ImmediateMesh, at: Vector3, r: float, ok: bool) -> void :

	if _aim_smoke and _aiming is MortarTeam:
		_draw_smoke_plan(im, at, r, ok)
		return
	var col: = FIRE_COL if ok else FIRE_BAD_COL
	_area_ring(im, at, r, col)
	var c: = Vector3(at.x, 0.12, at.z)


	_ring(im, c, r * 1.012, Color(col.r, col.g, col.b, col.a * 0.55))
	_ring(im, c, r * 0.988, Color(col.r, col.g, col.b, col.a * 0.55))
	_ring(im, c, r * 1.024, Color(col.r, col.g, col.b, col.a * 0.22))

	_fire_dots(im, c, r, Color(col.r, col.g, col.b, col.a * 0.55))


	var t: = float(Time.get_ticks_msec()) * 0.001
	var a0: = fmod(t / 1.5, 1.0) * TAU
	var bright: = Color(1.0, 0.86, 0.66, col.a)
	var steps: = 10
	for k in 3:
		var rr: = r * (1.045 + 0.012 * float(k))
		for i in steps:
			var aa: = a0 + TAU * 0.25 * float(i) / float(steps)
			var ab: = a0 + TAU * 0.25 * float(i + 1) / float(steps)
			var fade: = float(i + 1) / float(steps)
			var sc: = Color(bright.r, bright.g, bright.b, bright.a * fade * (1.0 - 0.25 * float(k)))
			im.surface_set_color(sc)
			im.surface_add_vertex(c + Vector3(cos(aa) * rr, 0.0, sin(aa) * rr))
			im.surface_set_color(sc)
			im.surface_add_vertex(c + Vector3(cos(ab) * rr, 0.0, sin(ab) * rr))


	if _fire_drag:
		var cur: = _ground_under_mouse()
		if cur != Vector3.INF:
			var to: = Vector3(cur.x, 0.12, cur.z)
			var arm: = to - c
			arm.y = 0.0
			if arm.length_squared() > 0.01:
				var dir: = arm.normalized()
				var rim: = c + dir * r
				var perp: = Vector3( - dir.z, 0.0, dir.x)
				im.surface_set_color(col)
				im.surface_add_vertex(c)
				im.surface_set_color(col)
				im.surface_add_vertex(rim)
				im.surface_set_color(col)
				im.surface_add_vertex(rim - perp * r * 0.06)
				im.surface_set_color(col)
				im.surface_add_vertex(rim + perp * r * 0.06)





func _draw_fire_words() -> void :
	if spectating or game == null or _aiming == null or not is_instance_valid(_aiming):
		return
	var at: = _fire_from if _fire_drag else _ground_under_mouse()
	var cam: Camera3D = game.view_camera()
	if at == Vector3.INF or cam == null or cam.is_position_behind(at):
		return
	var why: String = _aim_refusal(_aiming, at)
	var rounds: = 0
	if _aiming is GradLauncher:
		rounds = mini((_aiming as GradLauncher).rounds, GradLauncher.ROUNDS)
	elif _aiming is MortarTeam:
		rounds = mini((_aiming as MortarTeam).rounds, MortarTeam.ROUNDS)
	var text: = "SHEAF %d m" % int(round(_aim_radius))
	if rounds > 0:

		text += "  %d %s" % [rounds, "BOMBS" if _aiming is MortarTeam
			else ("ROUNDS" if _aiming is HeavyArtilleryLauncher else "ROCKETS")]

	var smoking: bool = _aim_smoke and _aiming is MortarTeam
	if smoking:
		text = "SMOKE SCREEN %d m  %d OF %d BOMBS" % [int(round(_aim_radius * 2.0)), 
			mini(MortarSmoke.rounds_for(_aim_radius), rounds), rounds]

	elif _aim_air and _aiming is HowitzerLauncher:
		var hr: = ShellAirburst.height_range()
		text = "AIRBURST %d m  %d ROUNDS  %d-%d M UP" % [int(round(_aim_radius)), rounds, int(round(hr.x)), 
			int(round(hr.y))]


	var cost: = _aim_note(_aiming, at)
	if cost != "":
		text += "  ·  " + cost
	if why != "":
		text = why
	var col: = Color(1.0, 0.72, 0.52, 0.98) if why == "" else Color(0.82, 0.84, 0.86, 0.95)
	if smoking and why == "":
		col = Color(0.62, 0.8, 1.0, 0.98)
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var low: = - INF
	var high: = INF
	for o in [Vector3( - _aim_radius, 0.0, 0.0), Vector3(_aim_radius, 0.0, 0.0), 
			Vector3(0.0, 0.0, - _aim_radius), Vector3(0.0, 0.0, _aim_radius)]:
		var sy: = cam.unproject_position(at + o).y
		low = maxf(low, sy)
		high = minf(high, sy)
	var mid: = cam.unproject_position(at)
	var vs: = _ui_overlay.get_viewport_rect().size

	var y: = low + 22.0
	if y > vs.y - 12.0:
		y = high - 14.0
	if WORLD_WORDS.on:
		WORLD_WORDS.plate(_ui_overlay, WORLD_WORDS.old_centre(mid.x, y), text, 
			WORLD_WORDS.Tone.SAY if why == "" else WORLD_WORDS.refusal(why), true)
		return
	var p: = Vector2(clampf(mid.x - w * 0.5, 12.0, vs.x - w - 12.0), y)
	_ui_overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), 
		Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	_ui_overlay.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)











func _hover_board_target() -> Vehicle:
	if build_mode or _picking != null or _boxing or selected_men.is_empty():
		return null
	var v: = _board_under_mouse()
	if v == null or not v.bay.can_take():
		return null
	return v





func _board_under_mouse() -> Vehicle:
	var v: = _transport_under_mouse()
	if v != null or not CommandLayout.on:
		return v
	v = _mountable_under_mouse()
	if v == null or v.dead or v.bay.free_seats() <= 0:
		return null
	return v









func _hover_build_target() -> Vector3:
	if build_mode or _picking != null or _boxing:
		return Vector3.INF
	if selected_men.is_empty():




		if digger_build_mark and _digger_work_under_mouse():
			var dc: = _work_under_mouse()
			return trench.centre_of(dc) if dc.x > -9000 else Vector3.INF
		return Vector3.INF
	var c: = _work_under_mouse()
	if c.x < -9000:



		var r: = _repair_under_mouse()
		return (r as Node3D).global_position if r != null else Vector3.INF
	return trench.centre_of(c)








func _working_men() -> Array:
	var out: Array = []
	for m in selected_men:
		if is_instance_valid(m) and m.body != null and m.body.digging:
			out.append(m)
	return out















func _hover_garrison_target():
	if build_mode or _picking != null or _boxing or selected_men.is_empty():
		return null

	if direct_plan != null and direct_plan.is_open():
		return null
	if game.arena == null:
		return null


	var taking: = _capture_target()
	if taking != null:
		return taking.dug if taking.dug != null else taking.bunker

	var own_dug: = _own_dug_under_mouse()
	if own_dug != null:
		return own_dug.dug



	var cam_b: Camera3D = game.view_camera()
	if cam_b != null and net_mouse == null:
		var mpb: = get_viewport().get_mouse_position()

		if game.floor_view != null and game.floor_view.has_method(&"over_tabs")\
		and game.floor_view.over_tabs(mpb):
			return null
		var ob: = cam_b.project_ray_origin(mpb)
		var db: = cam_b.project_ray_normal(mpb)
		if BlockView.hovered(game, ob, db) != null:
			return _block_target(ob, db)


		var ptw = Parliament.tower_under_ray(ob, db)
		if ptw != null:
			return ptw
	var at: = _ground_under_mouse()
	if at == Vector3.INF:
		return null
	var b = game.arena.building_at(at)
	if b == null:


		if game.has_method("tower_at"):
			var tw = game.tower_at(at, team)
			if tw != null:
				return tw

		if game.has_method("bunker_at"):
			return game.bunker_at(at, team)
		return null
	if b.fallen:
		return null

	if preload("res://scripts/ai/shed_walk.gd").walked_into(b, at):
		return null


	if Parliament.walked_into(b, at):
		return null



	if b.windows.is_empty() and b.doors.is_empty():
		return null
	if _means_upstairs(b, at):
		return null
	return b






func _means_upstairs(b, at: Vector3, direct: = false) -> bool:
	if b == null or not b.has_upper:
		return false

	if Parliament.tabs_on and Parliament.of_building(b) != null:
		return false
	if b.block != null:
		return at.y > 1.6
	if b.focus_floor >= 2:
		return true


	if direct:
		return false
	return Vector2(at.x - b.stair_foot.x, at.z - b.stair_foot.z).length()\
	< STAIR_CLICK\
	or Vector2(at.x - b.stair_head.x, at.z - b.stair_head.z).length()\
	< STAIR_CLICK



func _hover_medic_target():
	if build_mode or _picking != null or _boxing or selected_men.is_empty():
		return null
	var cas = _casualty_under_mouse()
	if cas == null:
		return null


	for m in selected_men:
		if is_instance_valid(m) and m != cas:
			return cas
	return null


















func _board_chevrons(im: ImmediateMesh, at: Vector3, up: = false) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	if up:
		u = - u
	var half: float = maxf(cam.size, 1.0) * 0.018
	var w: = half * 0.22
	var pitch: = half * 1.15
	for i in 3:


		var col: = Color(BOARD_COL.r, BOARD_COL.g, BOARD_COL.b, 
			BOARD_COL.a * (1.0 - float(i) * 0.24))
		var c: Vector3 = at - u * (pitch * float(i))
		var tip: Vector3 = c - u * half





		for side in [-1.0, 1.0]:
			var dx: float = half * side
			var dy: = half * 1.15
			var arm: Vector3 = r * dx + u * dy
			_bar(im, tip, tip + arm, _across(r, u, dx, dy), w, col)





func _across(r: Vector3, u: Vector3, a: float, b: float) -> Vector3:
	var v: Vector3 = r * - b + u * a
	if v.length_squared() < 1e-09:
		return r
	return v.normalized()





func _medic_cross(im: ImmediateMesh, at: Vector3) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var half: float = maxf(cam.size, 1.0) * 0.018
	var w: = half * 0.26



	var e: = w * 0.75
	_bar(im, at - u * (half + e), at + u * (half + e), r, w + e, MEDIC_RIM)
	_bar(im, at - r * (half * 0.82 + e), at + r * (half * 0.82 + e), u, w + e, MEDIC_RIM)
	_bar(im, at - u * half, at + u * half, r, w, MEDIC_COL)
	_bar(im, at - r * (half * 0.82), at + r * (half * 0.82), u, w, MEDIC_COL)









static var FREE_COL: = Color(0.97, 0.96, 0.92, 0.98)
static var FREE_RIM: = Color(0.04, 0.05, 0.04, 0.92)




func _take_mark(im: ImmediateMesh, at: Vector3) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var rad: float = maxf(cam.size, 1.0) * 0.019
	var w: = rad * 0.22
	var steps: = 24
	for k in 2:
		var ww: = w * (2.1 if k == 0 else 1.0)
		var col: = FREE_RIM if k == 0 else FREE_COL
		var prev: = Vector3.INF
		for i in steps + 1:
			var a: = TAU * float(i) / float(steps)
			var p: = at + r * (sin(a) * rad) + u * (cos(a) * rad)
			if prev != Vector3.INF:
				var d: = (p - prev).normalized()
				_bar(im, prev - d * ww * 0.5, p + d * ww * 0.5, b.z.cross(d).normalized(), ww, col)
			prev = p


func _free_mark(im: ImmediateMesh, at: Vector3) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var rad: float = maxf(cam.size, 1.0) * 0.019
	var w: = rad * 0.22
	var gap: = 0.62
	var steps: = 24




	for k in 2:
		var ww: = w * (2.1 if k == 0 else 1.0)
		var col: = FREE_RIM if k == 0 else FREE_COL
		var prev: = Vector3.INF
		for i in steps + 1:
			var a: = gap + (TAU - 2.0 * gap) * float(i) / float(steps)
			var p: = at + r * (sin(a) * rad) + u * (cos(a) * rad)
			if prev != Vector3.INF:
				var d: = (p - prev).normalized()
				_bar(im, prev - d * ww * 0.5, p + d * ww * 0.5, b.z.cross(d).normalized(), ww, col)
			prev = p

		var e: = at + r * (sin(gap) * rad) + u * (cos(gap) * rad)
		var tip: = e + (u * 0.85 + r * 0.5).normalized() * rad * 0.75
		_bar(im, e, tip, b.z.cross(tip - e).normalized(), ww, col)




















func _garrison_house(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var half: float = maxf(cam.size, 1.0) * 0.021
	var w: = half * 0.17
	var eave: = half * 0.1
	var apex: Vector3 = at + u * half
	var lw: Vector3 = at - r * half + u * eave
	var rw: Vector3 = at + r * half + u * eave
	var lf: Vector3 = at - r * half - u * half
	var rf: Vector3 = at + r * half - u * half


	_bar(im, lw, apex, _across(r, u, half - eave, half), w, col)
	_bar(im, apex, rw, _across(r, u, - (half - eave), half), w, col)

	_bar(im, lw, lf, r, w, col)
	_bar(im, rw, rf, r, w, col)
	_bar(im, lf, rf, u, w, col)

	_bar(im, at - u * half + u * w, at - u * (half * 0.1), r, half * 0.26, col)



















func _attack_reticle(im: ImmediateMesh, at: Vector3, col: Color, k: = 1.0) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var half: float = maxf(cam.size, 1.0) * 0.028 * k







	var w: = half * 0.038



	var gap: = half * 0.66







	var k1: = 0.7071
	var diag: = [
		Vector3(r * k1 + u * k1), Vector3(r * k1 - u * k1), 
		Vector3( - r * k1 + u * k1), Vector3( - r * k1 - u * k1), 
	]
















	var drop: Vector3 = ( - r + - u) * (w * 0.9)
	for pass_i in 2:
		var c: Color = Color(0.0, 0.0, 0.0, col.a * 0.55) if pass_i == 0\
		else col
		var o: Vector3 = drop if pass_i == 0 else Vector3.ZERO
		for d in diag:




			var across: Vector3 = _across(r, u, d.dot(r), d.dot(u))
			_bar(im, at + d * half + o, at + d * gap + o, across, w, c)
















func _hammer(im: ImmediateMesh, at: Vector3, col: Color, k: = 1.0) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var half: float = maxf(cam.size, 1.0) * 0.019 * k
	var w: = half * 0.2

	var lean: = 0.42
	var foot: Vector3 = at - u * half - r * (half * lean)
	var head: Vector3 = at + u * half + r * (half * lean)
	_bar(im, foot, head, _across(r, u, half * lean * 2.0, half * 2.0), w, col)








	var along: Vector3 = (head - foot).normalized()
	var side: Vector3 = _across(r, u, half * lean * 2.0, half * 2.0)
	var a: Vector3 = head - side * (half * 0.42) - along * (half * 0.1)
	var c: Vector3 = head + side * (half * 0.86) - along * (half * 0.1)
	_bar(im, a, c, along, w * 1.55, col)





















func _drone_bracket(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var b: = cam.global_transform.basis
	var r: = b.x
	var u: = b.y
	var half: float = maxf(cam.size, 1.0) * 0.04
	var arm: = half * 0.46
	var w: = half * 0.042
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var c: Vector3 = at + r * (half * sx) + u * (half * sy)


			_bar(im, c + r * (w * sx), c - r * (arm * sx), u, w, col)
			_bar(im, c + u * (w * sy), c - u * (arm * sy), r, w, col)























var _line_open: = false


func _line_begin(im: ImmediateMesh) -> void :
	if _line_open:
		return
	_line_open = true
	im.surface_begin(Mesh.PRIMITIVE_LINES)





	_never_empty(im, 2)




static var _old_empty_marks: bool = UserArgs.args.has("--oldemptymarks")
func _never_empty(im: ImmediateMesh, n: int) -> void :
	if _old_empty_marks:
		return
	for i in n:
		im.surface_set_color(Color(0.0, 0.0, 0.0, 0.0))
		im.surface_add_vertex(Vector3(0.0, -50.0, 0.0))




func _bar(im: ImmediateMesh, from: Vector3, to: Vector3, across: Vector3, 
		w: float, col: Color) -> void :
	var o: = across * w
	var p: = [from + o, from - o, to - o, to + o]
	for i in [0, 1, 2, 0, 2, 3]:
		im.surface_set_color(col)
		im.surface_add_vertex(p[i])






func _dashed_ring(im: ImmediateMesh, at: Vector3, r: float, col: Color) -> void :
	_line_begin(im)
	var steps: = 16
	for i in steps:
		if i % 2 == 1:
			continue
		var a: = TAU * float(i) / float(steps)
		var b: = TAU * float(i + 1) / float(steps)
		im.surface_set_color(col)
		im.surface_add_vertex(at + Vector3(cos(a) * r, 0.0, sin(a) * r))
		im.surface_set_color(col)
		im.surface_add_vertex(at + Vector3(cos(b) * r, 0.0, sin(b) * r))



var _bands: Array = []












static var fire_marks_all: = UserArgs.args.has("--allmarkers")


func _holds_body(b: Node) -> bool:
	if b == null:
		return false
	for m in selected_men:
		if is_instance_valid(m) and m.body == b:
			return true
	return false


func _mortar_held(mt: MortarTeam) -> bool:
	return fire_marks_all or _aiming == mt or _holds_body(mt.no1) or _holds_body(mt.no2)





func _drone_held(d) -> bool:
	if fire_marks_all:
		return true
	var by = d.get("operator")
	if by != null and is_instance_valid(by) and _holds_body(by):
		return true
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null:
			continue
		var op = m.body.drone_op
		if op != null and is_instance_valid(op) and op.get("flying") == d:
			return true
	return _picking != null and is_instance_valid(_picking) and _picking.get("flying") == d



func _my_mortars() -> Array:
	var out: Array = []
	var all_mortars = game.get("mortars") if game != null else null
	if all_mortars == null:
		return out
	for mt in all_mortars:


		if is_instance_valid(mt) and mt is MortarTeam and mt.team == team:
			out.append(mt)
	return out











static var ARC_COL: = Color(1.0, 0.64, 0.4, 0.72)
const ARC_DOTS: = 30

const ARC_DOT_PX: = 1.9

const ARC_FLOW: = 0.7

var _arcs: Array = []




func _queue_attack_arcs(t) -> void :
	var at: = MortarTeam.thing_at(t)
	if at == Vector3.INF:
		return
	var seen: = {}
	for m in selected_men:
		if not is_instance_valid(m) or m.body == null:
			continue
		var mt = m.body.mortar_team
		if mt == null or not is_instance_valid(mt) or not (mt is MortarTeam)\
		or seen.has(mt):
			continue
		seen[mt] = true
		if mt.refusal_on(t) != "" or not MortarBomb.in_range(mt._flat_range(at)):
			continue
		_arcs.append([mt.arc_from(), at, Color(ARC_COL.r, ARC_COL.g, ARC_COL.b, 
			ARC_COL.a * 0.75)])




func _deck_at(at: Vector3) -> float:
	if game == null:
		return 0.0
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return 0.0
	var q: = PhysicsRayQueryParameters3D.create(Vector3(at.x, 60.0, at.z), 
		Vector3(at.x, -8.0, at.z), Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = cam.get_world_3d().direct_space_state.intersect_ray(q)
	return (hit.position as Vector3).y if not hit.is_empty() else 0.0





func _arc_dots(im: ImmediateMesh, from: Vector3, to: Vector3, col: Color) -> void :
	if from == Vector3.INF or to == Vector3.INF or game == null:
		return
	var pts: = MortarBomb.arc(from, to, 56)
	if pts.size() < 2:
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var vh: float = maxf(get_viewport().get_visible_rect().size.y, 1.0)
	var r: float = ARC_DOT_PX * cam.size / vh
	var bx: = cam.global_transform.basis.x
	var by: = cam.global_transform.basis.y
	var lens: = PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		lens.append(lens[i - 1] + pts[i].distance_to(pts[i - 1]))
	var total: float = lens[lens.size() - 1]
	if total < 0.5:
		return
	var phase: = fmod(float(Time.get_ticks_msec()) * 0.001 * ARC_FLOW, 1.0)
	var j: = 1
	for i in ARC_DOTS:
		var f: = (float(i) + phase) / float(ARC_DOTS)
		var want: = f * total
		while j < lens.size() - 1 and lens[j] < want:
			j += 1
		var seg: = maxf(lens[j] - lens[j - 1], 0.0001)
		var p: Vector3 = pts[j - 1].lerp(pts[j], clampf((want - lens[j - 1]) / seg, 0.0, 1.0))

		var a: float = col.a * pow(sin(PI * f), 0.7)
		var c: = Color(col.r, col.g, col.b, a)
		for k in 6:
			var a0: = TAU * float(k) / 6.0
			var a1: = TAU * float(k + 1) / 6.0
			im.surface_set_color(c)
			im.surface_add_vertex(p)
			im.surface_set_color(c)
			im.surface_add_vertex(p + (bx * cos(a0) + by * sin(a0)) * r)
			im.surface_set_color(c)
			im.surface_add_vertex(p + (bx * cos(a1) + by * sin(a1)) * r)








func _band_ring(im: ImmediateMesh, at: Vector3, r: float, col: Color) -> void :
	if r <= 0.0:
		return
	var w: = 0.25
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam != null:
		var vh: float = maxf(get_viewport().get_visible_rect().size.y, 1.0)
		w = maxf(0.12, 2.8 * cam.size / vh)
	var c: = Vector3(at.x, 0.14, at.z)
	var steps: = clampi(int(r * 0.55), 32, 240) * 2
	for i in range(0, steps, 2):
		var a: = TAU * float(i) / float(steps)
		var b: = TAU * float(i + 1) / float(steps)
		var pa: = c + Vector3(cos(a) * r, 0.0, sin(a) * r)
		var pb: = c + Vector3(cos(b) * r, 0.0, sin(b) * r)
		var mid: = (a + b) * 0.5
		_bar(im, pa, pb, Vector3(cos(mid), 0.0, sin(mid)), w, col)




func _solid_ring(im: ImmediateMesh, at: Vector3, r: float, col: Color) -> void :
	_ring(im, Vector3(at.x, 0.15, at.z), r, col)


func _ring(im: ImmediateMesh, at: Vector3, r: float, col: Color) -> void :
	_line_begin(im)
	var steps: = 22
	for i in steps:
		var a: = TAU * float(i) / float(steps)
		var b: = TAU * float(i + 1) / float(steps)
		im.surface_set_color(col)
		im.surface_add_vertex(at + Vector3(cos(a) * r, 0.0, sin(a) * r))
		im.surface_set_color(col)
		im.surface_add_vertex(at + Vector3(cos(b) * r, 0.0, sin(b) * r))






func pointer() -> Vector2:
	return stage_pointer if stage_pointer != Vector2.INF else get_viewport().get_mouse_position()




func reticle_up() -> bool:
	return (_reticle != null and _reticle.is_up())\
	or (_pointer_marks != null and is_instance_valid(_pointer_marks) and bool(_pointer_marks.call("is_up")))





func _ground_under_mouse() -> Vector3:
	if net_mouse != null:
		return net_mouse[0]
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return Vector3.INF
	var mp: = pointer()
	var from: = cam.project_ray_origin(mp)
	var dir: = cam.project_ray_normal(mp)
	if absf(dir.y) < 0.0001:
		return Vector3.INF


	var bp: = BlockView.focus_point(game, from, dir)
	if bp != Vector3.INF:
		return bp


	if not build_mode:
		var pp: = Parliament.focus_point(from, dir)
		if pp != Vector3.INF:
			return pp



	if not build_mode:
		var rp: = BlockView.roof_point(game, from, dir)
		if rp != Vector3.INF:
			return rp

		if _direct_held():
			var hp: = _house_roof_point(from, dir)
			if hp != Vector3.INF:
				return hp


	var py: = _plane_y()
	if Terraces.on and py == 0.0:
		var tp: = Terraces.ray_ground(from, dir)
		if tp != Vector3.INF:
			return tp

	var t: = (py - from.y) / dir.y
	if t < 0.0:
		return Vector3.INF
	return from + dir * t












func _floor_under_mouse() -> Vector3:
	var p: = _ground_under_mouse()
	if net_mouse != null or p == Vector3.INF or game == null or trench == null\
	or bool(game.get("view_below")) or not trench.has_channels()\
	or not trench.contains_point(p):
		return p
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return p
	var mp: = get_viewport().get_mouse_position()
	var from: = cam.project_ray_origin(mp)
	var q: = PhysicsRayQueryParameters3D.create(from, 
		from + cam.project_ray_normal(mp) * 900.0, Soldier.LAYER_WORLD)
	var hit: = cam.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return p
	var h: Vector3 = hit.get("position")
	return h if h.y < -0.3 else p




func _area_at() -> Vector3:


	if (tool == Tool.TANKPIT or tool == Tool.BUNKER) and _pit_press != Vector3.INF:
		return _pit_press

	if tool == Tool.OUTPOST:
		return op_place().snap(_pit_press if _pit_press != Vector3.INF else _ground_under_mouse())

	if tool == Tool.FOB and FobHouse.enabled and game != null:
		var under: = _ground_under_mouse()
		var hs = FobHouse.site_of(game, under)
		if hs != null:
			var hc: Vector2 = (hs.rect as Rect2).get_center()
			return Vector3(hc.x, 0.0, hc.y)
	return _floor_under_mouse() if tool == Tool.SHAFT else _ground_under_mouse()









var _pit_press: = Vector3.INF
var _pit_face: = Vector3.ZERO

const PIT_AIM_MIN: = 3.0


func _pit_motion() -> void :
	if _pit_press == Vector3.INF:
		return
	var g: = _ground_under_mouse()
	if g == Vector3.INF:
		return
	var d: = Vector3(g.x - _pit_press.x, 0.0, g.z - _pit_press.z)

	if d.length() > (BUNKER_AIM_MIN if tool == Tool.BUNKER or tool == Tool.OUTPOST else PIT_AIM_MIN):
		_pit_face = d.normalized()



func _pit_yaw() -> float:
	return TankPit.yaw_of(_pit_face) if _pit_face != Vector3.ZERO else INF














const BUNKER_AIM_MIN: = 1.0
var _bk_flip_key: = Vector4.INF
var _bk_flip_was: = false




func _bunker_flip(at: Vector3) -> bool:
	if _pit_face == Vector3.ZERO or game == null or at == Vector3.INF:
		return _brush_flip
	var key: = Vector4(at.x, at.z, _pit_face.x, _pit_face.z)
	if key == _bk_flip_key:
		return _bk_flip_was
	var f: = BUNKER_SCRIPT.fit(game, at, team, false)
	var flip: = _brush_flip
	if bool(f.get("ok", false)):
		var fr: Vector3 = f.front
		flip = Vector2(fr.x, fr.z).dot(Vector2(_pit_face.x, _pit_face.z)) < 0.0
	_bk_flip_key = key
	_bk_flip_was = flip
	return flip






func _dump_below(at: Vector3) -> bool:
	if net_mouse != null:
		return TunnelNet.under_deck(at)
	return game != null and bool(game.get("view_below"))




func _plane_y() -> float:
	if game != null and bool(game.get("view_below")):
		return TunnelNet.FLOOR
	return 0.0




func _on_this_storey(m) -> bool:
	if game == null or m == null or m.body == null:
		return true
	return (m.body.get("below") == true) == (game.get("view_below") == true)


func _cell_under_mouse() -> Vector2i:
	if net_mouse != null:
		return net_mouse[1]
	var p: = _ground_under_mouse()
	if p == Vector3.INF:
		return Vector2i(-9999, -9999)
	return trench.cell_of(p)
