class_name TankPit
extends Node3D














































































































































const BAY_LEN: = 9.6




const BAY_WIDE: = 5.2















const DEPTH: = 1.3




const RAMP_LEN: = 6.6









const BERM_H: = 0.52







const FRONT_H: = 0.3
const BERM_T: = 1.25



















const WALL: = 0.45








const DECK_GAP: = 0.014







const EDGE_BLEND: = 0.9













const CAMO: = preload("res://scripts/world/camo_net.gd")











const NET_HEAD: = 0.38

const NET_SAG: = 0.12









const NET_EAVE: = 2.35
const NET_EAVE_OUT: = 0.18



const NET_EAVE_DRAPED: = 1.3
const NET_PEG_OUT: = 1.85

const NET_EAVE_OLD: = 0.85
const NET_PEG_OUT_OLD: = 1.4



const NET_RIDGE_LEAST: = 3.05
const NET_RIDGE_LEAST_DRAPED: = 2.9


const NET_ROLLED_LEN: = 0.26
const NET_ROLLED_H: = 0.8
const NET_ROLLED_OPEN: = 0.15


const NET_SECTIONS: = 3



const NET_BACK: = 0.25


const NET_BACK_RIG: = 1.0




const NET_SPENT: = 0.25



const NET_TOP_SLACK: = 0.05









const SHELTER: = 0.34



const SHELTER_PLUNGE: = 0.86

const PLUNGE_DOT: = 0.62








const FLAT_DOT: = 0.18














const BUILD_SPEED: = 1.7



const SITE_LONG: = 6
const SITE_ACROSS: = 2




const CLEAR_OF: = 4.0























const FIT: = {


	Vehicle.Kind.LEOPARD: {&"ring": 1.574, &"bore": 1.958, &"barrel": 1.824, 
		&"roof": 2.46, &"top": 2.6, &"peak": 2.74, &"len": 7.75, &"wid": 3.73}, 


	Vehicle.Kind.T90: {&"ring": 1.297, &"bore": 1.528, &"barrel": 1.43, 
		&"roof": 2.04, &"top": 2.39, &"peak": 2.56, &"len": 7.1, &"wid": 3.59}, 

	Vehicle.Kind.T72: {&"ring": 1.38, &"bore": 1.642, &"barrel": 1.525, 
		&"roof": 2.16, &"top": 2.35, &"peak": 2.59, &"len": 6.94, &"wid": 3.67}, 

	Vehicle.Kind.BMP: {&"ring": 1.894, &"bore": 2.135, &"barrel": 2.076, 
		&"roof": 2.45, &"top": 2.64, &"peak": 2.8, &"len": 7.14, &"wid": 3.54}, 

	Vehicle.Kind.STRYKER: {&"ring": 2.433, &"bore": 3.086, &"barrel": 9.0, 
		&"roof": 3.14, &"top": 3.14, &"peak": 3.14, &"len": 7.29, &"wid": 3.14}, 
	Vehicle.Kind.BTR: {&"ring": 1.786, &"bore": 2.079, &"barrel": 9.0, 
		&"roof": 2.27, &"top": 2.27, &"peak": 2.32, &"len": 7.65, &"wid": 2.98}, 
	Vehicle.Kind.BRADLEY: {&"ring": 2.043, &"bore": 2.474, &"barrel": 9.0, 
		&"roof": 3.2, &"top": 3.33, &"peak": 3.41, &"len": 6.55, &"wid": 3.39}, 

	Vehicle.Kind.APC: {&"ring": 1.833, &"bore": 1.876, &"barrel": 9.0, 
		&"roof": 2.13, &"top": 2.17, &"peak": 2.17, &"len": 4.86, &"wid": 2.76}, 

	Vehicle.Kind.MTLB: {&"ring": 1.673, &"bore": 1.674, &"barrel": 9.0, 
		&"roof": 1.94, &"top": 1.94, &"peak": 1.94, &"len": 6.45, &"wid": 3.12}, 

	Vehicle.Kind.TOS: {&"ring": 1.254, &"bore": 2.605, &"barrel": 9.0, 
		&"roof": 3.06, &"top": 3.07, &"peak": 3.07, &"len": 6.8, &"wid": 3.73}, 

	Vehicle.Kind.GRAD: {&"ring": 2.563, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 2.56, &"top": 2.86, &"peak": 2.87, &"len": 7.16, &"wid": 2.42}, 


	Vehicle.Kind.BM13: {&"ring": 1.743, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 1.74, &"top": 2.77, &"peak": 2.78, &"len": 7.36, &"wid": 2.15}, 

	Vehicle.Kind.ARTILLERY: {&"ring": 2.407, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 2.41, &"top": 2.46, &"peak": 2.46, &"len": 5.78, &"wid": 2.25}, 

	Vehicle.Kind.KOZAK: {&"ring": 2.293, &"bore": 2.729, &"barrel": 9.0, 
		&"roof": 2.71, &"top": 2.76, &"peak": 3.0, &"len": 6.1, &"wid": 2.43}, 
	Vehicle.Kind.MAXXPRO: {&"ring": 3.28, &"bore": 3.823, &"barrel": 9.0, 
		&"roof": 3.83, &"top": 3.88, &"peak": 3.89, &"len": 6.5, &"wid": 2.9}, 


	Vehicle.Kind.SAM: {&"ring": 1.47, &"bore": 2.193, &"barrel": 9.0, 
		&"roof": 2.65, &"top": 3.56, &"peak": 3.74, &"len": 7.0, &"wid": 3.14}, 




	Vehicle.Kind.TRUCK: {&"ring": 2.727, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 2.73, &"top": 2.77, &"peak": 2.78, &"len": 5.78, &"wid": 2.25}, 


	Vehicle.Kind.AMMO: {&"ring": 1.833, &"bore": 1.876, &"barrel": 9.0, 
		&"roof": 2.13, &"top": 2.17, &"peak": 2.17, &"len": 4.86, &"wid": 2.76}, 


	Vehicle.Kind.TECHNICAL: {&"ring": 1.618, &"bore": 1.92, &"barrel": 9.0, 
		&"roof": 2.24, &"top": 2.29, &"peak": 2.29, &"len": 6.15, &"wid": 2.57}, 
	Vehicle.Kind.JEEP: {&"ring": 1.35, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 1.35, &"top": 2.17, &"peak": 2.19, &"len": 4.45, &"wid": 2.03}, 


	Vehicle.Kind.UGV: {&"ring": 0.507, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 0.51, &"top": 0.79, &"peak": 0.8, &"len": 1.5, &"wid": 1.18}, 


	Vehicle.Kind.RADAR: {&"ring": 2.994, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 2.99, &"top": 6.21, &"peak": 6.79, &"len": 7.05, &"wid": 2.46}, 
	Vehicle.Kind.EXCAVATOR: {&"ring": 0.938, &"bore": 9.0, &"barrel": 9.0, 
		&"roof": 0.94, &"top": 0.94, &"peak": 6.62, &"len": 4.32, &"wid": 4.3}, 

	Vehicle.Kind.BRIDGE: {&"ring": 2.662, &"bore": 2.445, &"barrel": -0.017, 
		&"roof": 3.92, &"top": 3.92, &"peak": 4.01, &"len": 7.99, &"wid": 3.74}, 
}




const FIT_FACTION: = {
	1: {
		Vehicle.Kind.SAM: {&"ring": 1.703, &"bore": 1.99, &"barrel": 9.0, 
			&"roof": 3.13, &"top": 3.43, &"peak": 3.46, &"len": 6.69, &"wid": 3.19}, 
		Vehicle.Kind.AMMO: {&"ring": 1.673, &"bore": 1.674, &"barrel": 9.0, 
			&"roof": 1.94, &"top": 1.94, &"peak": 1.94, &"len": 6.45, &"wid": 3.12}, 
	}, 
	2: {
		Vehicle.Kind.AMMO: {&"ring": 1.673, &"bore": 1.674, &"barrel": 9.0, 
			&"roof": 1.94, &"top": 1.94, &"peak": 1.94, &"len": 6.45, &"wid": 3.12}, 
		Vehicle.Kind.TRUCK: {&"ring": 1.287, &"bore": 9.0, &"barrel": 9.0, 
			&"roof": 1.29, &"top": 2.28, &"peak": 2.31, &"len": 5.78, &"wid": 2.25}, 
	}, 
}



const NET_BACK_KINDS: = {Vehicle.Kind.RADAR: true, Vehicle.Kind.EXCAVATOR: true, Vehicle.Kind.BRIDGE: true}



const SIDE_HULLS: = {
	Vehicle.Kind.LEOPARD: [Vehicle.Kind.LEOPARD, Vehicle.Kind.APC, Vehicle.Kind.BRADLEY, Vehicle.Kind.STRYKER, 
		Vehicle.Kind.ARTILLERY, Vehicle.Kind.MAXXPRO, Vehicle.Kind.SAM], 
	Vehicle.Kind.T90: [Vehicle.Kind.T90, Vehicle.Kind.BMP, Vehicle.Kind.MTLB, Vehicle.Kind.BTR, Vehicle.Kind.GRAD, 
		Vehicle.Kind.TOS, Vehicle.Kind.KOZAK], 

	Vehicle.Kind.T72: [Vehicle.Kind.T72, Vehicle.Kind.TECHNICAL, Vehicle.Kind.JEEP, 

		Vehicle.Kind.BM13], 
}

const OLD_FIT_KINDS: = [Vehicle.Kind.LEOPARD, Vehicle.Kind.T90, Vehicle.Kind.BMP, Vehicle.Kind.STRYKER, Vehicle.Kind.BTR, 
	Vehicle.Kind.BRADLEY, Vehicle.Kind.APC]



const NOSE_ROOM: = 0.5
const TAIL_ROOM: = 1.1


const RING_UNDER: = 0.03


const BORE_CLEAR: = 0.06


const FRONT_VARY: = 0.1


const RAMP_GRADE: = deg_to_rad(11.5)




const HULL_DOWN_SLACK: = 0.45


const AIM_OVER_RING: = 0.4

const AIM_UNDER_ROOF: = 0.15


const STAGE_BACK: = 6.0

const OUT_PAST: = 1.2







const EARTH: = 0.3
const OPEN: = 1.0


const REAR_HALF: = deg_to_rad(30.0)


const STEEP: = 0.62

const TOP_BAND: = 0.15


const ON_HULL: = 1.0

const HIGH: = 1.2



const BERM_CORE_H: = 0.8
const BERM_CORE_OUT: = 0.62





const EVICT_PAD: = 0.5

const EVICT_OUT: = 2.5





static var old: = UserArgs.args.has("--oldpit")
static var old_drive: = old or UserArgs.args.has("--oldpitdrive")
static var old_shelter: = old or UserArgs.args.has("--oldpitshelter")
static var evict_on: = not old and not UserArgs.args.has("--nopitevict")


static var old_fit: = old or UserArgs.args.has("--oldpitfit")
static var old_net: = old_fit or UserArgs.args.has("--oldpitnet")

static var old_ride: = UserArgs.args.has("--oldpitride")

static var old_drape: = old_net or UserArgs.args.has("--oldpitdrape")











const COL_CUT: = Color(0.232, 0.18, 0.122)
const COL_FLOOR: = Color(0.198, 0.16, 0.116)




const COL_EARTH: = Color(0.243, 0.196, 0.141)
const COL_SPOIL: = Color(0.398, 0.338, 0.24)
const COL_PLANK: = Color(0.128, 0.074, 0.038)
const COL_BEAM: = Color(0.176, 0.108, 0.058)
const COL_STAKE: = Color(0.541, 0.451, 0.29)
const COL_TAPE: = Color(0.85, 0.72, 0.2)

var game: Node = null
var team: = 0
var built: = false


var occupant: Vehicle = null




var net_roll: = 0.0




var netted: = true

var net_torn: = PackedByteArray([0, 0, 0])


var net_hit_point: = Vector3.ZERO
var net_hit_section: = -1


var net_owed: = false




var net_shut: = false

var net_tears: = 0
var net_builds: = 0
var net_build_us: = 0





var carve: = Rect2()




var mbt: int = Vehicle.Kind.TANK
var depth: = DEPTH
var bay_len: = BAY_LEN
var ramp_len: = RAMP_LEN


var released: = false


var blocking: = false

var site_cells: Array[Vector2i] = []
var _cells_left: = 0
var _site: Node3D = null


var _site_done: = -1.0
var _site_t: = 0.0

var _net_mi: MeshInstance3D = null
var _boxes: Array[int] = []
var _batches: = {}
var _rng: = RandomNumberGenerator.new()



















static var easy_place: bool = not UserArgs.args.has("--oldpitplace")


static func placement_error(g: Node, at: Vector3, in_team: int, yaw: = INF) -> String:
	if g == null or g.arena == null or g.trench == null:
		return "NO GROUND"
	var trench: TrenchNet = g.trench
	var half: float = g.arena.half - 6.0
	if absf(at.x) > half or absf(at.z) > half:
		return "OFF MAP"
	var y: = snap_yaw(yaw) if yaw != INF else _yaw_for(g, at, in_team)
	var d: = dims_for(in_team, g)
	var r: = footprint(at, y, d).grow(1.0)
	var point_why: = CapturePoints.ground_error(g, Vector3(r.get_center().x, 0.0, 
		r.get_center().y), maxf(r.size.x, r.size.y) * 0.5)
	if point_why != "":
		return point_why




	var foot: = footprint(at, y, d)
	if not g.arena.ground_free(foot.grow(0.25) if easy_place else r, 0.0):
		return "NO ROOM"

	var graded = g.arena.get("way")
	if graded != null and graded.live():
		if not easy_place:
			if graded.covers(Vector2(at.x, at.z), maxf(r.size.x, r.size.y) * 0.5):
				return "ON THE ROAD"
		else:

			var hw: = minf(foot.size.x, foot.size.y) * 0.5 + 0.6
			var a: = foot.position + Vector2(hw, hw)
			var b: = foot.end - Vector2(hw, hw)
			var n: = maxi(1, int(ceil(a.distance_to(b) / 3.0)))
			for i in n + 1:
				if graded.covers(a.lerp(b, float(i) / float(n)), hw):
					return "ON THE ROAD"
	if trench.on_carve(at):
		return "TOO NEAR ANOTHER PIT"
	for p in g.pits:
		if not is_instance_valid(p):
			continue
		if (p as TankPit).carve.grow(0.5 if easy_place else 2.0).intersects(r):
			return "TOO NEAR ANOTHER PIT"








	var live: = r.grow(-0.5)
	for b in g.arena.boxes:
		if b.dead:
			continue
		var bc: Vector3 = b.center
		var bs: Vector3 = b.size
		if live.intersects(Rect2(bc.x - bs.x * 0.5, bc.z - bs.z * 0.5, bs.x, bs.z)):
			return "SOMETHING IN THE WAY"



	if not old and trench.runs != null:
		var runs: TrenchRuns = trench.runs
		var x: = r.position.x
		while x <= r.end.x:
			var z: = r.position.y
			while z <= r.end.y:
				if runs.sdf(x, z) < 0.4:
					return "ON A TRENCH"
				z += 1.2
			x += 1.2




	var plan: = _site_plan(trench, at, y, d)
	var ok: = 0
	for c: Vector2i in plan:
		if trench.can_place(c):
			ok += 1
	if ok < plan.size() - 1:
		return "CANNOT BE DUG HERE"
	return ""








static func footprint(at: Vector3, yaw: float, d: = {}) -> Rect2:
	var bay: float = d.get(&"bay_len", BAY_LEN)
	var ramp: float = d.get(&"ramp_len", RAMP_LEN)
	var along: = bay + ramp
	var mid: = - ramp * 0.5





	var long_z: bool = absf(cos(yaw)) > 0.5
	var cx: float = at.x + (0.0 if long_z else mid * signf(sin(yaw)))
	var cz: float = at.z + (mid * signf(cos(yaw)) if long_z else 0.0)
	var sx: float = BAY_WIDE if long_z else along
	var sz: float = along if long_z else BAY_WIDE
	return Rect2(cx - sx * 0.5, cz - sz * 0.5, sx, sz)









static func snap_yaw(yaw: float) -> float:
	return roundf(yaw / (PI * 0.5)) * PI * 0.5



static func yaw_of(f: Vector3) -> float:
	if f == Vector3.INF or Vector2(f.x, f.z).length_squared() < 1e-06:
		return INF
	return snap_yaw(atan2(f.x, f.z))






static func _yaw_for(g: Node, at: Vector3, in_team: int) -> float:





	var to: = Vector3(0.0, 0.0, -1.0)
	if g != null and g.arena != null and not g.arena.spawns.is_empty():
		var home: Vector3 = g.arena.spawns[in_team % g.arena.spawns.size()]
		to = at - home
	to.y = 0.0
	if to.length_squared() < 0.01:
		to = Vector3(0.0, 0.0, -1.0)
	to = to.normalized()

	return snap_yaw(atan2(to.x, to.z))








static func _site_plan(trench: TrenchNet, at: Vector3, yaw: float, 
		d: = {}) -> Array[Vector2i]:
	var bay: float = d.get(&"bay_len", BAY_LEN)
	var ramp: float = d.get(&"ramp_len", RAMP_LEN)
	var f: = Vector3(sin(yaw), 0.0, cos(yaw))
	var s: = Vector3( - f.z, 0.0, f.x)
	var out: Array[Vector2i] = []
	for i in SITE_LONG:
		var t: = lerpf( - bay * 0.5 - ramp + 1.8, bay * 0.5 - 1.0, 
			float(i) / float(SITE_LONG - 1))
		for j in SITE_ACROSS:
			var u: = (float(j) - 0.5) * (BAY_WIDE * 0.5 + BERM_T * 0.5)
			var c: Vector2i = trench.cell_of(at + f * t + s * u)
			if not out.has(c):
				out.append(c)
	return out















static func dims_for(in_team: int, g: Node = null) -> Dictionary:
	if old:
		return legacy_dims()
	return dims_of(mbt_for(in_team, g))



static func mbt_for(in_team: int, g: Node = null) -> int:
	if old:
		return Vehicle.Kind.TANK
	var k: int
	if g != null and g.has_method("rts_hull_kind"):
		k = int(g.rts_hull_kind(Vehicle.Kind.TANK, in_team))
	else:
		k = Faction.hull_for(Game.faction_of(in_team), Vehicle.Kind.TANK)
	k = Vehicle.tank_of(k, in_team)
	return k if FIT.has(k) else Vehicle.Kind.T90



static func legacy_dims() -> Dictionary:
	return {&"kind": Vehicle.Kind.TANK, &"depth": DEPTH, &"bay_len": BAY_LEN, 
		&"ramp_len": RAMP_LEN}








static func dims_of(kind: int) -> Dictionary:
	if not FIT.has(kind):
		return legacy_dims()
	var fit: Dictionary = FIT[kind]
	var by_ring: float = float(fit[&"ring"]) + RING_UNDER - FRONT_H
	var by_gun: float = float(fit[&"barrel"]) - BORE_CLEAR\
	- FRONT_H * (1.0 + FRONT_VARY * 0.5)
	var dp: = minf(by_ring, by_gun)
	var bay: = float(fit[&"len"]) + NOSE_ROOM + TAIL_ROOM
	if not old_fit:
		bay = maxf(bay, side_bay(kind))
	return {&"kind": kind, &"depth": dp, &"bay_len": bay, &"ramp_len": dp / tan(RAMP_GRADE)}




static func side_bay(k: int) -> float:
	var bay: = 0.0
	var side: Array = SIDE_HULLS.get(k, [k])
	for h: int in side:
		if FIT.has(h):
			bay = maxf(bay, float(FIT[h][&"len"]) + NOSE_ROOM + TAIL_ROOM)
	if side.has(Vehicle.Kind.ARTILLERY) and M35Truck.on:
		bay = maxf(bay, PitTow.BAY)
	return bay



static func side_peak(k: int) -> float:
	var top: = float(FIT[k][&"peak"]) if FIT.has(k) else 0.0
	for h: int in SIDE_HULLS.get(k, []):
		if FIT.has(h):
			top = maxf(top, float(FIT[h][&"peak"]))
	return top



static func fit_of(kind: int) -> Dictionary:
	return FIT.get(kind, {})



func row(kind: int) -> Dictionary:
	var f: int = Game.faction_of(team) if game != null else team
	var o: Dictionary = FIT_FACTION.get(f, {})
	return o.get(kind, FIT.get(kind, {}))



func dims() -> Dictionary:
	return {&"kind": mbt, &"depth": depth, &"bay_len": bay_len, &"ramp_len": ramp_len}




func crest() -> float:
	return depth + FRONT_H







func fit_error(kind: int) -> String:
	if old:
		return ""
	if not FIT.has(kind):
		return "WON'T FIT"

	if old_fit and not OLD_FIT_KINDS.has(kind):
		return "WON'T FIT"


	if not old_fit:

		return "WON'T FIT" if kind == Vehicle.Kind.ARTILLERY and not M35Truck.on else ""
	if not OLD_FIT_KINDS.has(kind):
		return "WON'T FIT"
	var fit: Dictionary = FIT[kind]
	if float(fit[&"len"]) > bay_len - NOSE_ROOM - 0.4\
	or float(fit[&"wid"]) > BAY_WIDE - 1.0:
		return "WON'T FIT"
	var c: = crest()
	if float(fit[&"ring"]) > c + HULL_DOWN_SLACK:
		return "WON'T FIT"
	if float(fit[&"barrel"]) < c + FRONT_H * FRONT_VARY * 0.5 + 0.02:
		return "WON'T FIT"



	if FIT.has(mbt) and float(fit[&"peak"]) > float(FIT[mbt][&"peak"]) + NET_TOP_SLACK:
		return "WON'T FIT"
	return ""


func fits(kind: int) -> bool:
	return fit_error(kind) == ""










func setup(g: Node, in_team: int, at: Vector3, yaw: = INF, kind: = -1) -> void :
	game = g
	team = in_team
	global_position = Vector3(at.x, 0.0, at.z)
	rotation.y = snap_yaw(yaw) if yaw != INF else _yaw_for(g, global_position, in_team)
	var d: = dims_of(kind) if kind >= 0 and not old else dims_for(in_team, g)
	mbt = int(d[&"kind"])
	depth = float(d[&"depth"])
	bay_len = float(d[&"bay_len"])
	ramp_len = float(d[&"ramp_len"])
	_rng.seed = hash(Vector2(at.x, at.z))
	carve = footprint(global_position, rotation.y, d)
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.born(g, self)
	_build_site()
	_stake()









func axis() -> Vector3:
	return global_transform.basis.z.normalized()


func bay_centre() -> Vector3:
	return global_position



func mouth() -> Vector3:
	return global_position - axis() * (bay_len * 0.5)



func ramp_top_z() -> float:
	return - bay_len * 0.5 - ramp_len






func exit_point(kind: = -1) -> Vector3:
	return global_position + axis() * exit_z(kind)


func exit_z(kind: = -1) -> float:
	if kind < 0 or old_drive:
		return - (bay_len * 0.5 + ramp_len + CLEAR_OF)
	if PitTow.rig_kind(kind):
		return PitTow.exit_z(self)
	var fit: = row(kind)
	var half: float = float(fit.get(&"len", Vehicle.HULL[kind].z)) * 0.5
	return ramp_top_z() - half - OUT_PAST




func stage_point(kind: int) -> Vector3:
	return global_position + axis() * stage_z(kind)


func stage_z(kind: int) -> float:
	if PitTow.rig_kind(kind):
		return PitTow.stage_z(self)
	var fit: = row(kind)
	var half: float = float(fit.get(&"len", Vehicle.HULL[kind].z)) * 0.5
	return ramp_top_z() - half - STAGE_BACK




func seat_z(kind: int) -> float:
	if old_drive:
		return 0.6
	if PitTow.rig_kind(kind):
		return PitTow.seat_z(self)
	var fit: = row(kind)
	var half: float = float(fit.get(&"len", Vehicle.HULL[kind].z)) * 0.5
	return bay_len * 0.5 - NOSE_ROOM - half


func seat_point(kind: int) -> Vector3:
	return global_position + axis() * seat_z(kind)



func axis_point(z: float) -> Vector3:
	return global_position + axis() * z




func to_pit(p: Vector3) -> Vector3:
	return global_transform.affine_inverse() * p












func approach() -> PackedVector3Array:
	var a: = axis()
	var out: = PackedVector3Array()
	out.append(global_position - a * (bay_len * 0.5 + ramp_len + 1.2))
	out.append(mouth())
	out.append(global_position + a * 0.6)
	return out



static func hole_at(g: Node, p: Vector3, t: int) -> TankPit:
	if g == null or not (g is Game):
		return null
	for q: TankPit in (g as Game).pits:
		if is_instance_valid(q) and q.built and not q.released and q.team == t and q.in_hole(p):
			return q
	return null



func contains(p: Vector3) -> bool:
	var l: Vector3 = global_transform.affine_inverse() * Vector3(p.x, 0.0, p.z)
	return absf(l.x) <= BAY_WIDE * 0.5 and absf(l.z) <= bay_len * 0.5



func in_hole(p: Vector3) -> bool:
	var l: Vector3 = global_transform.affine_inverse() * Vector3(p.x, 0.0, p.z)
	return absf(l.x) <= BAY_WIDE * 0.5 and l.z <= bay_len * 0.5\
	and l.z >= ramp_top_z()




func covers(p: Vector3) -> bool:
	var reach: = BERM_T * 0.5 if old_net else net_hw() + NET_PEG_OUT - BAY_WIDE * 0.5
	return carve.grow(reach).has_point(Vector2(p.x, p.z))







func vacant() -> bool:
	return built and (occupant == null or not is_instance_valid(occupant)
		or occupant.dead)


func claim(v: Vehicle) -> void :
	occupant = v







func seat_now(v: Vehicle) -> void :
	if v == null or not is_instance_valid(v) or not built:
		return
	if v.pit != null and is_instance_valid(v.pit) and v.pit != self:
		v.pit.unclaim(v)
	v.pit = self
	claim(v)
	v.pit_state = Vehicle.PitState.ENTERING
	var at: = seat_point(v.kind)
	v.global_position = Vector3(at.x, 0.0, at.z)

	var rig: = PitTow.is_rig(v)
	if rig:
		if v.pit_tow == null:
			v.pit_tow = PitTow.new(v)
		v.pit_tow.pit = self
	v.look_at(v.global_position + ( - axis() if rig else axis()), Vector3.UP)
	v._seat_in_pit()
	v.ride_y = ride_y(v.global_position)
	v.global_position.y = v.ride_y
	v.reset_physics_interpolation()
	if rig:
		(v.launcher as HowitzerLauncher).rig.hitch_now()
	pay_net()


func unclaim(v: Vehicle) -> void :
	if occupant == v:
		occupant = null


		set_blocking(false)
















func ride_y(p: Vector3) -> float:
	var l: Vector3 = global_transform.affine_inverse() * Vector3(p.x, 0.0, p.z)
	return ground_local(l.x, l.z)





func ground_local(lx: float, lz: float) -> float:
	var half_w: = BAY_WIDE * 0.5
	var half_l: = bay_len * 0.5

	var across: = 1.0 - clampf((absf(lx) - half_w) / EDGE_BLEND, 0.0, 1.0)
	if across <= 0.0:
		return 0.0

	var along: float
	if lz > half_l:
		along = 1.0 - clampf((lz - half_l) / EDGE_BLEND, 0.0, 1.0)
	elif lz >= - half_l:
		along = 1.0
	else:
		along = clampf(1.0 - ( - half_l - lz) / ramp_len, 0.0, 1.0)
	return - depth * along * across




func _stake() -> void :
	var trench: TrenchNet = game.trench if game != null else null
	if trench == null:
		return
	for c: Vector2i in _site_plan(trench, global_position, rotation.y, dims()):
		if trench.plan(c, team, {"pit": get_instance_id(), "speed": BUILD_SPEED, 
				"quiet": true}):
			site_cells.append(c)
	_cells_left = site_cells.size()
	if _cells_left == 0:




		push_warning("[pit] nothing diggable at %v -- raising immediately"
			%global_position)
		_raise()








func finish_now() -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, finish_now, [NetWorks.Ev.PIT_OP, self, NetWorks.Op.FINISH])
		return
	var trench: TrenchNet = game.trench if game != null else null
	if trench != null:
		for c: Vector2i in site_cells:
			trench.unplan(c)
	site_cells.clear()
	_cells_left = 0
	_raise()


func on_cell_built(_cell: Vector2i) -> void :
	_cells_left -= 1
	if _cells_left <= 0:
		_raise()


func _raise() -> void :
	if built:
		return
	built = true
	set_process(false)
	if _site != null:
		_site.queue_free()
		_site = null


	var trench: TrenchNet = game.trench if game != null else null
	if trench != null and not trench.carves.has(carve):
		trench.carves.append(carve)

	if game != null and game.arena != null and game.arena.get("skin") != null:
		game.arena.skin.stones_off(carve)
	_build_pit()
	_register_boxes()

	if game != null and "_pit_reach_dirty" in game:
		game._pit_reach_dirty = true
	if game != null and game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(carve.grow(TrenchNet.CELL))
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, global_position, Game.Sfx.RESUPPLY, false)



func release() -> void :


	released = true
	blocking = false

	renav_owed = false
	if game != null and "_pit_reach_dirty" in game:
		game._pit_reach_dirty = true
	var trench: TrenchNet = game.trench if game != null else null
	if trench != null:
		for c: Vector2i in site_cells:
			trench.unplan(c)
		var i: = trench.carves.find(carve)
		if i >= 0:
			trench.carves.remove_at(i)
	if occupant != null and is_instance_valid(occupant):
		occupant.leave_pit(Vector3.INF)
	if game != null and game.arena != null:
		for id: int in _boxes:
			game.arena.remove_box(id)
	_boxes.clear()






func demolish() -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, demolish, [NetWorks.Ev.PIT_OP, self, NetWorks.Op.DEMOLISH])
		return
	var gone: = PackedInt32Array(_boxes)
	var was_built: = built
	release()
	if game != null:
		if not gone.is_empty() and game.has_method("_after_geometry_change"):
			game._after_geometry_change(gone, [carve])
		if was_built and game.has_method("rebuild_terrain_near"):
			game.rebuild_terrain_near(carve.grow(TrenchNet.CELL))
		var list = game.get("pits")
		if list != null:
			list.erase(self)
	queue_free()
























const CUT_LIFT: = 0.022
const CUT_LIP: = 0.03



const SITE_REDRAW: = 1.0 / 12.0

const SITE_STEP: = 0.004


const SITE_SINK: = 0.07


func _build_site() -> void :
	_site = Node3D.new()
	_site.name = "Site"
	add_child(_site)
	_draw_site(0.0)
	set_process(true)








func _process(delta: float) -> void :
	if built or game == null or game.trench == null:
		set_process(false)
		return
	_site_t -= delta
	if _site_t > 0.0:
		return
	_site_t = SITE_REDRAW
	var trench: TrenchNet = game.trench
	var sum: = 0.0
	for c: Vector2i in site_cells:



		sum += 1.0 if not trench.staked(c) else trench.work_progress(c)
	var f: float = sum / float(maxi(site_cells.size(), 1))
	if absf(f - _site_done) < SITE_STEP:
		return
	_site_done = f
	_draw_site(f)








func _draw_site(done: float) -> void :
	if _site == null:
		return
	for ch in _site.get_children():
		ch.queue_free()
	_batches.erase(_site)

	var stake: = _mat(COL_STAKE)
	var tape: = _mat(COL_TAPE, 0.8)
	var cut: = _mat(COL_CUT.darkened(0.22))
	var spoil: = _mat(COL_SPOIL)
	var beam: = _mat(COL_BEAM)

	var hw: = BAY_WIDE * 0.5
	var hl: = bay_len * 0.5
	var out_x: = hw + WALL + BERM_T
	var z0: = - hl - ramp_len
	var z1: = hl + WALL + BERM_T





	var corners: = [Vector3( - out_x, 0.0, z0), Vector3(out_x, 0.0, z0), 
		Vector3(out_x, 0.0, z1), Vector3( - out_x, 0.0, z1)]
	for p: Vector3 in corners:
		_box(_site, p + Vector3(0.0, 0.34, 0.0), Vector3(0.09, 0.9, 0.09), stake)
	for i in corners.size():
		var a: Vector3 = corners[i]
		var b: Vector3 = corners[(i + 1) % corners.size()]
		var seg: = b - a
		var len_: = seg.length()
		if len_ > 0.01:
			_box(_site, (a + b) * 0.5 + Vector3(0.0, 0.62, 0.0), 
				Vector3(0.02, 0.05, len_), tape, 
				Basis(Vector3.UP, atan2(seg.x, seg.z)))






	var wide: = clampf(pow(done, 0.55), 0.0, 1.0)
	var deep: = clampf(pow(done, 1.35), 0.0, 1.0)
	if done > 0.01:
		var w: = lerpf(1.4, BAY_WIDE, wide)


		var back: = lerpf( - hl * 0.5, z0 + 0.4, clampf((done - 0.28) / 0.72, 0.0, 1.0))
		var front: = lerpf(hl * 0.4, hl, wide)
		var mid_z: = (back + front) * 0.5
		var run: = front - back

		_box(_site, Vector3(0.0, CUT_LIFT - 0.04, mid_z), 
			Vector3(w, 0.08, run), cut)



		for e: float in [-1.0, 1.0]:
			var lumps: = int(maxf(3.0, run / 1.3))
			for i in lumps:
				var h: = _hash(i * 23 + int(e) * 7, 17)
				var t: = lerpf(back, front, (float(i) + 0.5) / float(lumps))
				var y: = BERM_H * (0.55 + h * 0.6) * deep
				if y < 0.02:
					continue
				_box(_site, Vector3(e * (w * 0.5 + 0.18 + BERM_T * 0.42 * deep), 
						(y - SITE_SINK) * 0.5, t), 
					Vector3(BERM_T * (0.5 + 0.5 * deep) * (0.8 + h * 0.4), 
						y + SITE_SINK, run / float(lumps) * 1.8), 
					spoil, Basis(Vector3.UP, (h - 0.5) * 0.24))



		if done > 0.55:
			var g: = clampf((done - 0.55) / 0.45, 0.0, 1.0)
			var cleats: = int(float(int(ramp_len / 0.85)) * g)
			for i in cleats:
				var hc: = _hash(i * 41, 13)
				var f: = (float(i) + 0.5) / float(maxi(int(ramp_len / 0.85), 1))
				_box(_site, Vector3((hc - 0.5) * 0.16, CUT_LIP, 
						- hl - ramp_len * f), 
					Vector3(BAY_WIDE * (0.86 + hc * 0.1), 0.09, 
						0.16 + hc * 0.06), 
					_wood(beam, hc), Basis(Vector3.UP, (hc - 0.5) * 0.05))
	_flush(_site)























const BANK_STATION: = 0.6

const BANK_REACH: = 1.25
const BANK_SINK: = 0.22
const BANK_VARY: = 0.28
const PARAPET_VARY: = 0.3




const FACE_WANDER: = 0.08


func _build_pit() -> void :
	var trench: TrenchNet = game.trench if game != null else null
	if trench == null:
		return
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()

	var hw: = BAY_WIDE * 0.5
	var hl: = bay_len * 0.5
	var ramp_ang: = atan2(depth, ramp_len)
	var ramp_run: = sqrt(ramp_len * ramp_len + depth * depth)
	var z0: = - hl - ramp_len
	var z1: = hl + WALL





	trench._push_box(v, n, cl, Vector3(0.0, - depth - 0.22, 0.0), 
		Vector3(BAY_WIDE + 0.12, 0.44, bay_len + 0.12), COL_FLOOR, 
		Basis.IDENTITY, TrenchNet.KIND_EARTH)
	trench._push_box(v, n, cl, 
		Vector3(0.0, - depth * 0.5 - 0.22 - DECK_GAP * 0.5, - hl - ramp_len * 0.5), 
		Vector3(BAY_WIDE + 0.12, 0.44, ramp_run), COL_FLOOR, 
		Basis(Vector3(1, 0, 0), ramp_ang), TrenchNet.KIND_EARTH)










	var cleats: = int(ramp_len / 0.85)
	for i in cleats:
		var hc: = _hash(i * 41, 13)
		var f: = (float(i) + 0.5) / float(cleats)
		trench._push_box(v, n, cl, 
			Vector3((hc - 0.5) * 0.16, - depth * (1.0 - f) + 0.03, 
				- hl - ramp_len * f), 
			Vector3(BAY_WIDE * (0.88 + hc * 0.1), 0.1, 0.16 + hc * 0.06), 
			COL_BEAM, Basis(Vector3(1, 0, 0), ramp_ang)
				* Basis(Vector3.UP, (hc - 0.5) * 0.05), TrenchNet.KIND_TIMBER)


	_sweep(trench, v, n, cl, Vector3(1, 0, 0), Vector3(0, 0, 1), hw, 
		z0, z1, BERM_H, 11, true)
	_sweep(trench, v, n, cl, Vector3(-1, 0, 0), Vector3(0, 0, 1), hw, 
		z0, z1, BERM_H, 23, true)

	_sweep(trench, v, n, cl, Vector3(0, 0, 1), Vector3(1, 0, 0), hl, 
		- (hw + WALL), hw + WALL, FRONT_H, 37, false, 
		PARAPET_VARY if old else FRONT_VARY)





	var courses: = 4
	for e: float in [-1.0, 1.0]:
		for i in courses:
			var h: = _hash(int(e) * 31 + i, 7)
			var y: = - depth + (float(i) + 0.5) * (depth / float(courses))
			trench._push_box(v, n, cl, Vector3(e * (hw - 0.05), y, 0.0), 
				Vector3(0.08, depth / float(courses) * 0.92, bay_len * 0.98), 
				COL_PLANK.lightened(h * 0.42), 
				Basis(Vector3(0, 0, 1), (h - 0.5) * 0.05 * e), 
				TrenchNet.KIND_TIMBER)
		for k in 5:
			var t: = lerpf( - hl * 0.86, hl * 0.86, float(k) / 4.0)
			trench._push_box(v, n, cl, Vector3(e * (hw - 0.1), - depth * 0.5, t), 
				Vector3(0.13, depth, 0.16), COL_BEAM, Basis.IDENTITY, 
				TrenchNet.KIND_TIMBER)

	var mi: = MeshInstance3D.new()
	mi.name = "Pit"
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mi.mesh = am




	mi.material_override = trench._mat
	add_child(mi)

	_build_net()
	_build_collider()












func _sweep(trench: TrenchNet, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, out: Vector3, along: Vector3, inner: float, 
		u0: float, u1: float, crest: float, salt: int, 
		follow_floor: bool, vary: = PARAPET_VARY) -> void :
	var segs: = maxi(int(round((u1 - u0) / BANK_STATION)), 2)
	var rows: Array = []
	for k in segs + 1:
		rows.append(_profile(out, along, inner, 
			lerpf(u0, u1, float(k) / float(segs)), crest, salt, follow_floor, vary))








	if follow_floor:
		for pair in [[0, 1.0], [1, 0.5]]:
			var row: Array = rows[pair[0]]
			var f: float = pair[1]
			var base: Vector3 = row[2]
			row[3] = (base + out * 0.16 + Vector3.UP * 0.1).lerp(row[3], 1.0 - f)
			row[4] = (base + out * 0.34 + Vector3.UP * 0.03).lerp(row[4], 1.0 - f)
			row[5] = (base + out * 0.52 + Vector3.UP * ( - BANK_SINK)).lerp(row[5], 1.0 - f)

	var bands: = [
		[0, 1, COL_CUT, COL_CUT.lerp(COL_EARTH, 0.55), - out], 
		[1, 2, COL_EARTH.lerp(COL_SPOIL, 0.3), COL_EARTH.lerp(COL_SPOIL, 0.55), Vector3.UP], 
		[2, 3, COL_SPOIL.lerp(COL_EARTH, 0.42), COL_SPOIL.lerp(COL_EARTH, 0.2), 
			(Vector3.UP * 1.6 - out).normalized()], 
		[3, 4, COL_SPOIL, COL_SPOIL.lerp(COL_EARTH, 0.16), 
			(out + Vector3.UP * 1.4).normalized()], 
		[4, 5, COL_SPOIL.lerp(COL_EARTH, 0.16), COL_SPOIL.lightened(0.05), 
			(out + Vector3.UP * 2.2).normalized()], 
	]
	for band in bands:
		var lo: int = band[0]
		var hi: int = band[1]
		var col: Color = (band[2] as Color).lerp(band[3] as Color, 0.5)
		var want: Vector3 = band[4]
		for k in segs:
			var a: Array = rows[k]
			var b: Array = rows[k + 1]



			var t: = 0.88 + _hash(k * 17 + lo * 101 + salt, 29) * 0.24
			trench._push_quad(v, n, cl, a[lo], b[lo], b[hi], a[hi], 
				Color(col.r * t, col.g * t, col.b * t), want, 
				TrenchNet.KIND_EARTH)





func _profile(out: Vector3, along: Vector3, inner: float, u: float, 
		crest: float, salt: int, follow_floor: bool, vary: = PARAPET_VARY) -> Array:
	var idx: = int(round(u / BANK_STATION))
	var slow: = _hash(int(floor(float(idx) / 3.0)) * 7717 + salt, 31)
	var fast: = _hash(idx * 131 + salt, 37)
	var mix: = slow * 0.65 + fast * 0.35
	var high: = crest * (1.0 - vary * 0.5 + vary * mix)
	var reach: = BANK_REACH * (1.0 - BANK_VARY * 0.5 + BANK_VARY * fast)
	var wander: = _hash(idx * 31 + salt, 41) * FACE_WANDER





	var berm: = 0.035 + slow * 0.045
	var p: = along * u


	var fl: = - depth
	if follow_floor and u < - bay_len * 0.5:
		fl = - depth * clampf(1.0 - ( - bay_len * 0.5 - u) / ramp_len, 0.0, 1.0)
	return [
		p + out * (inner + wander) + Vector3.UP * (fl - 0.06), 
		p + out * (inner + wander) + Vector3.UP * berm, 
		p + out * (inner + WALL) + Vector3.UP * (berm + 0.02), 




		p + out * (inner + WALL + 0.18 + reach * 0.1) + Vector3.UP * high, 
		p + out * (inner + WALL + reach * 0.62) + Vector3.UP * (high * 0.42), 
		p + out * (inner + WALL + reach) + Vector3.UP * ( - BANK_SINK), 
	]







func net_ridge() -> float:
	if old_net:
		return float(fit_of(mbt).get(&"peak", Vehicle.HULL[mbt].y)) - depth + NET_HEAD + NET_SAG
	return maxf(side_peak(mbt) - depth + NET_HEAD + NET_SAG, NET_RIDGE_LEAST_DRAPED if old_drape else NET_RIDGE_LEAST)




func net_eave() -> float:
	if old_net:
		return NET_EAVE_OLD
	return NET_EAVE_DRAPED if old_drape else NET_EAVE


func net_peg() -> float:
	if old_net:
		return NET_PEG_OUT_OLD
	return NET_PEG_OUT if old_drape else CAMO.LIFT_HEM_OUT



static func lifted() -> bool:
	return not old_drape



func net_hw() -> float:
	return BAY_WIDE * 0.5 + WALL + NET_EAVE_OUT




func net_back_z() -> float:
	return - bay_len * 0.5 - (NET_BACK_RIG if takes_rig() else NET_BACK)



func takes_rig() -> bool:
	return not old_fit and M35Truck.on and (SIDE_HULLS.get(mbt, []) as Array).has(Vehicle.Kind.ARTILLERY)


func net_front_z() -> float:
	return bay_len * 0.5 + WALL + NET_EAVE_OUT




func net_opts() -> Dictionary:
	var o: = {"ridge": net_ridge(), "eave": net_eave(), "eave_front": net_eave(), 
		"sag": NET_SAG, "peg_out": net_peg(), "front": 0.0, 
		"stations": NET_SECTIONS, "open_end": 0 if net_shut else -1, "torn": net_torn, 
		"seed": int(hash(Vector2(global_position.x, global_position.z))) & 1048575}
	if lifted():



		o["lift"] = true
		o["hem_ends"] = true
		o["hem_start"] = net_shut
		o["drape_start"] = false
		o["drape_end"] = false
	return o







func net_y(lx: float, lz: float) -> float:
	if not netted or not built or net_roll > NET_ROLLED_OPEN:
		return - INF
	var hw: = net_hw()
	if absf(lx) > hw + net_peg():
		return - INF
	var nb: = net_back_z()
	var length: = net_front_z() - nb
	var s: = lz - nb
	if _net_o.is_empty():
		_net_o = net_opts()
	if lifted():
		return _net_y_up(lx, s, length, hw)
	if s < 0.0:


		if not net_shut or - s > CAMO.END_OUT or _torn(0):
			return - INF
		var kb: = pow(clampf(1.0 + s / CAMO.END_OUT, 0.0, 1.0), 1.35)
		return maxf(CAMO.profile_y(lx, hw, _net_o) * kb, 0.03)
	var o: = _net_o
	if s <= length:
		var sec: = length / float(NET_SECTIONS)
		var si: = mini(int(s / sec), NET_SECTIONS - 1)
		if _torn(si) and s > float(si) * sec + 0.35 and s < float(si + 1) * sec - 0.35:
			return - INF
		return CAMO.y_at(lx, hw, (s - float(si) * sec) / sec, o)
	var e: = s - length
	if e > CAMO.END_OUT or _torn(NET_SECTIONS - 1):
		return - INF
	var k: = pow(clampf(1.0 - e / CAMO.END_OUT, 0.0, 1.0), 1.35)
	return maxf(CAMO.profile_y(lx, hw, o) * k, 0.03)





func _net_y_up(lx: float, s: float, length: float, hw: float) -> float:
	var hem: = CAMO.LIFT_HEM_OUT
	if s < ( - hem if net_shut else 0.0) or s > length + hem:
		return - INF
	var sec: = length / float(NET_SECTIONS)
	var si: = clampi(int(floor(s / sec)), 0, NET_SECTIONS - 1)
	if _torn(si) and (s < 0.0 or s > length
			or (s > float(si) * sec + 0.35 and s < float(si + 1) * sec - 0.35)):
		return - INF
	if s < 0.0 or s > length:
		var e: = - s if s < 0.0 else s - length
		return CAMO.profile_y(lx, hw, _net_o) - CAMO.LIFT_HEM_DROP * e / hem
	return CAMO.y_at(lx, hw, (s - float(si) * sec) / sec, _net_o)




var _net_o: = {}


func _torn(si: int) -> bool:
	return si >= 0 and si < net_torn.size() and net_torn[si] != 0




func net_section(lz: float) -> int:
	var nb: = net_back_z()
	var sec: = (net_front_z() - nb) / float(NET_SECTIONS)
	return clampi(int((lz - nb) / sec), 0, NET_SECTIONS - 1)





func net_covers(p: Vector3) -> bool:
	if not netted or not built or net_roll > NET_ROLLED_OPEN:
		return false
	var l: = to_pit(p)
	if absf(l.x) > net_hw() or l.z < net_back_z() or l.z > net_front_z():
		return false
	return not _torn(net_section(l.z))



func needs_net() -> bool:
	return built and ( not netted or net_torn.has(1))






func _build_net() -> void :
	var t0: = Time.get_ticks_usec()
	net_owed = false
	if not netted or not built:
		if _net_mi != null:
			_net_mi.queue_free()
			_net_mi = null
		return
	var nb: = net_back_z()
	var nf: = net_front_z()


	var xf: = Transform3D(Basis(Vector3.UP, - PI * 0.5), Vector3(0.0, 0.0, (nb + nf) * 0.5))
	var o: = net_opts()
	var mesh: ArrayMesh = CAMO.canopy(xf, Vector2(nf - nb, net_hw() * 2.0), float(o.ridge), o)
	if mesh.get_surface_count() > 0:
		var fac: int = Game.faction_of(team) if game != null else team
		mesh.surface_set_material(0, CAMO.material(CAMO.style_now(game), fac))
	if _net_mi == null:
		_net_mi = MeshInstance3D.new()
		_net_mi.name = "Net"
		add_child(_net_mi)
		_place_net()
	_net_mi.mesh = mesh
	net_builds += 1
	net_build_us = Time.get_ticks_usec() - t0



func roll_net(k: float) -> void :
	k = clampf(k, 0.0, 1.0)
	if absf(k - net_roll) < 0.002:
		return
	net_roll = k
	_place_net()



func _place_net() -> void :
	if _net_mi == null:
		return
	var sz: = lerpf(1.0, NET_ROLLED_LEN, net_roll)
	var sy: = lerpf(1.0, NET_ROLLED_H, net_roll)
	_net_mi.transform = Transform3D(Basis.from_scale(Vector3(1.0, sy, sz)), Vector3(0.0, 0.0, net_back_z() * (1.0 - sz)))




func pay_net() -> bool:
	if not net_owed:
		return false
	_build_net()
	return true












func net_hit(a: Vector3, b: Vector3) -> bool:
	if not netted or not built or net_roll > NET_ROLLED_OPEN:
		return false
	var inv: = global_transform.affine_inverse()
	var la: Vector3 = inv * a
	var lb: Vector3 = inv * b
	if maxf(la.y, lb.y) < 0.0 or minf(la.y, lb.y) > net_ridge() + 0.35:
		return false
	var reach: = net_hw() + net_peg()
	var nb: = net_back_z() - (CAMO.END_OUT if net_shut else (CAMO.LIFT_HEM_OUT if lifted() else 0.0))
	var nf: = net_front_z() + CAMO.END_OUT
	if maxf(la.x, lb.x) < - reach or minf(la.x, lb.x) > reach\
	or maxf(la.z, lb.z) < nb or minf(la.z, lb.z) > nf:
		return false
	var n: = clampi(int(ceil(la.distance_to(lb) / 0.15)), 1, 96)
	var prev: = la
	var prev_y: = net_y(la.x, la.z)
	if prev_y != - INF and la.y <= prev_y:
		return false
	for i in range(1, n + 1):
		var p: = la.lerp(lb, float(i) / float(n))
		var y: = net_y(p.x, p.z)
		if y != - INF and p.y <= y:

			if prev_y == - INF:




				if lifted() and _edge_holds(prev):
					var q: = _edge_point(prev, p)
					net_hit_point = global_transform * q
					net_hit_section = net_section(q.z)
					return true
				return false
			var above: = prev.y - prev_y
			var below: = y - p.y
			var f: = above / maxf(above + below, 1e-06)
			var q: = prev.lerp(p, f)
			net_hit_point = global_transform * Vector3(q.x, net_y(q.x, q.z) if net_y(q.x, q.z) != - INF else q.y, q.z)
			net_hit_section = net_section(q.z)
			return true
		prev = p
		prev_y = y
	return false





func _edge_holds(from: Vector3) -> bool:
	var hem: = CAMO.LIFT_HEM_OUT
	if absf(from.x) > net_hw() + hem:
		return true
	var s: = from.z - net_back_z()
	if s > net_front_z() - net_back_z() + hem:
		return true
	if s < - hem:
		return net_shut
	return false




func _edge_point(from: Vector3, to: Vector3) -> Vector3:
	var lo: = from
	var hi: = to
	for k in 8:
		var m: = lo.lerp(hi, 0.5)
		if net_y(m.x, m.z) == - INF:
			lo = m
		else:
			hi = m
	return hi






func tear_net(si: int) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, tear_net.bind(si), 
			[NetWorks.Ev.PIT_OP, self, NetWorks.Op.TEAR, si]))
	if not netted or not built or si < 0 or si >= net_torn.size() or net_torn[si] != 0:
		return false
	net_torn[si] = 1
	net_tears += 1
	net_owed = true
	return true




func strip_net() -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, strip_net, 
			[NetWorks.Ev.PIT_OP, self, NetWorks.Op.STRIP]))
	if not netted:
		return false
	netted = false
	net_torn.fill(0)
	net_owed = false
	if _net_mi != null:
		_net_mi.queue_free()
		_net_mi = null
	return true





func renet() -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, renet, [NetWorks.Ev.PIT_OP, self, NetWorks.Op.RENET]))
	if not needs_net():
		return false
	netted = true
	net_torn.fill(0)
	net_owed = true
	return true






func shut_net(on: bool) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, shut_net.bind(on), 
			[NetWorks.Ev.PIT_OP, self, NetWorks.Op.SHUT, 1 if on else 0]))
	if on == net_shut or not built:
		return false
	net_shut = on
	if netted:
		net_owed = true
	return true




func torn_mask() -> int:
	var m: = 0
	for i in net_torn.size():
		if net_torn[i] != 0:
			m |= 1 << i
	if net_shut:
		m |= 1 << 7
	return m if netted else -1
























func shelter(from: Vector3, arrive: = Vector3.ZERO, v: Vehicle = null) -> float:
	if not built:
		return 1.0
	if old_shelter:
		return _shelter_old(from)
	if from == Vector3.INF:
		last_zone = "unknown"
		return EARTH
	var kind: int = v.kind if v != null else mbt
	var fit: = row(kind)
	var centre: Vector3 = v.global_position if v != null else seat_point(kind)
	var floor_y: = - depth
	var to: = from - centre
	to.y = 0.0
	if to.length_squared() > 0.04 and ( - axis()).angle_to(to) <= REAR_HALF:
		last_zone = "astern"
		return OPEN
	var steep: = arrive.length_squared() > 1e-06 and - arrive.normalized().y >= STEEP
	var roof: float = floor_y + float(fit.get(&"roof", Vehicle.HULL[kind].y))
	if v != null:
		var local: Vector3 = v.global_transform.affine_inverse() * from
		var box: Vector3 = Vehicle.HULL[v.kind]





		if absf(local.x) <= box.x * 0.5 + ON_HULL and absf(local.z) <= box.z * 0.5 + ON_HULL\
		and from.y >= -0.05 and from.y <= roof + ON_HULL:
			if steep or from.y >= roof - TOP_BAND:
				last_zone = "roof"
				return OPEN
			last_zone = "turret"
			return EARTH
	if in_hole(from) and from.y < FRONT_H + 0.6:
		last_zone = "hole"
		return OPEN
	if from.y > roof + HIGH:
		last_zone = "over"
		return OPEN
	last_zone = "earth"
	return EARTH



static var last_zone: = ""









func _shelter_old(from: Vector3) -> float:
	if from == Vector3.INF:
		return SHELTER
	var to: = from - global_position
	if to.length_squared() < 0.01:
		return SHELTER
	var up: = absf(to.normalized().y)
	if up >= PLUNGE_DOT:
		return SHELTER_PLUNGE
	if up <= FLAT_DOT:
		return SHELTER
	return lerpf(SHELTER, SHELTER_PLUNGE, 
		clampf((up - FLAT_DOT) / (PLUNGE_DOT - FLAT_DOT), 0.0, 1.0))











func berm_hit(a: Vector3, b: Vector3) -> Vector3:
	if not built or old:
		return Vector3.INF
	var inv: = global_transform.affine_inverse()
	var la: Vector3 = inv * a
	var lb: Vector3 = inv * b
	var best: = 2.0
	for box: AABB in berm_boxes():
		var t: = _seg_box(la, lb, box)
		if t < best:
			best = t
	if best > 1.0:
		return Vector3.INF
	return a.lerp(b, best)







static func cut_ray(g: Node, q: PhysicsRayQueryParameters3D) -> Vector3:
	if not (g is Game) or (g as Game).pits.is_empty():
		return Vector3.INF
	var h: Vector3 = (g as Game).pit_berm_hit(q.from, q.to)
	if h != Vector3.INF:
		q.to = h
	return h



func berm_boxes() -> Array[AABB]:
	var hw: = BAY_WIDE * 0.5
	var hl: = bay_len * 0.5
	var out_r: = BANK_REACH * BERM_CORE_OUT
	var side_h: = BERM_H * BERM_CORE_H
	var front_h: = FRONT_H * BERM_CORE_H

	var z0: = ramp_top_z() + 1.0
	var z1: = hl + WALL
	var out: Array[AABB] = []
	out.append(AABB(Vector3(hw + WALL, -0.05, z0), Vector3(out_r, side_h + 0.05, z1 - z0)))
	out.append(AABB(Vector3( - hw - WALL - out_r, -0.05, z0), 
		Vector3(out_r, side_h + 0.05, z1 - z0)))
	out.append(AABB(Vector3( - hw - WALL, -0.05, hl + WALL), 
		Vector3(BAY_WIDE + WALL * 2.0, front_h + 0.05, out_r)))
	return out



func berm_rect() -> Rect2:
	return carve.grow(WALL + BANK_REACH)



static func _seg_box(a: Vector3, b: Vector3, box: AABB) -> float:
	var d: = b - a
	var t0: = 0.0
	var t1: = 1.0
	var lo: = box.position
	var hi: = box.end
	for ax in 3:
		if absf(d[ax]) < 1e-07:
			if a[ax] < lo[ax] or a[ax] > hi[ax]:
				return 2.0
			continue
		var ta: float = (lo[ax] - a[ax]) / d[ax]
		var tb: float = (hi[ax] - a[ax]) / d[ax]
		if ta > tb:
			var sw: = ta
			ta = tb
			tb = sw
		t0 = maxf(t0, ta)
		t1 = minf(t1, tb)
		if t0 > t1:
			return 2.0
	return t0









func aim_y(kind: int) -> float:
	var fit: = row(kind)
	var ring: float = float(fit.get(&"ring", Vehicle.HULL[kind].y * 0.6))

	return - depth + minf(ring + AIM_OVER_RING, float(fit.get(&"roof", ring + 1.0)) - AIM_UNDER_ROOF)









func evict(by: Vehicle) -> int:
	if not evict_on or not built or game == null or Net.puppet():
		return 0
	var grown: = carve.grow(EVICT_PAD)


	var list = game.near(Vector3(grown.get_center().x, 0.0, grown.get_center().y), 
		grown.size.length() * 0.5) if game.has_method("near") else game.get("soldiers")
	if list == null:
		return 0
	var a: = axis()
	var side: = Vector3( - a.z, 0.0, a.x)
	var map = game.get("map")
	var n: = 0
	for s in list:
		if not is_instance_valid(s) or s.dead or s.downed or s.below\
		or s.carrier != null or s.brain == null:
			continue


		if by != null and s.team != by.team:
			continue
		var p: Vector3 = s.global_position
		if not grown.has_point(Vector2(p.x, p.z)):
			continue
		var l: = to_pit(Vector3(p.x, 0.0, p.z))
		var sgn: = 1.0 if l.x >= 0.0 else -1.0
		var at: = axis_point(ramp_top_z() + 0.8)\
		+ side * sgn * (BAY_WIDE * 0.5 + WALL + BERM_T + EVICT_OUT)
		if map != null and map.covers(at) and map.is_solid_world(at):
			at = axis_point(ramp_top_z() + 0.8)\
			- side * sgn * (BAY_WIDE * 0.5 + WALL + BERM_T + EVICT_OUT)




		s.brain.take_order(Vector3(at.x, 0.0, at.z), null, 3.0, true)
		n += 1
	evicted += n
	return n







func way_out(from: Vector3) -> PackedVector3Array:
	var l: = to_pit(from)
	var out: = PackedVector3Array()
	var stops: Array[float] = [clampf(l.z, ramp_top_z() + 0.5, bay_len * 0.5 - 1.0)]
	for zz: float in [ - bay_len * 0.5, ramp_top_z() + 0.4, ramp_top_z() - 1.6]:
		if zz < stops[0] - 0.2:
			stops.append(zz)
	for zz in stops:
		var p: = axis_point(zz)
		out.append(Vector3(p.x, ride_y(p), p.z))
	return out





func men_in_hole(side: = -1) -> int:
	if game == null:
		return 0
	var list = game.get("soldiers")
	if list == null:
		return 0
	var n: = 0
	var grown: = carve.grow(0.3)
	for s in list:
		if not is_instance_valid(s) or s.dead or s.below or s.carrier != null:
			continue
		if side >= 0 and s.team != side:
			continue
		var p: Vector3 = s.global_position
		if grown.has_point(Vector2(p.x, p.z)):
			n += 1
	return n



var evicted: = 0


















func set_blocking(on: bool, now: = false) -> void :
	on = on and evict_on and built and not released
	if on == blocking:
		return
	blocking = on
	renav_owed = true
	if now:
		pay_renav()




func pay_renav() -> bool:
	if not renav_owed:
		return false
	renav_owed = false
	if released or game == null or not game.has_method("_renav_near"):
		return false
	var t0: = Time.get_ticks_usec()
	stamp_at = occupant.global_position if blocking and occupant != null\
	and is_instance_valid(occupant) else Vector3.INF
	game._renav_near(carve.grow(1.0))
	renav_us = Time.get_ticks_usec() - t0
	renavs += 1
	return true




var stamp_at: = Vector3.INF




var renav_us: = 0
var renavs: = 0


var renav_owed: = false







static var tree_guard: bool = not UserArgs.args.has("--oldtreeguard")








func hull_block() -> Dictionary:
	if not blocking or occupant == null or not is_instance_valid(occupant)\
	or occupant.dead:
		return {}
	if tree_guard and ( not is_inside_tree() or not occupant.is_inside_tree()):
		return {}
	var at: = axis_point(to_pit(occupant.global_position).z)
	var box: Vector3 = Vehicle.HULL[occupant.kind]
	return {"at": Vector3(at.x, 0.0, at.z), "basis": global_transform.basis, 
		"size": Vector3(BAY_WIDE, box.y, box.z)}







func carve_pieces() -> Array:
	if not blocking or occupant == null or not is_instance_valid(occupant):
		return [carve]
	var box: Vector3 = Vehicle.HULL[occupant.kind]
	var p: = occupant.global_position
	var long_z: bool = absf(axis().z) > 0.5
	var hx: float = (box.x if long_z else box.z) * 0.5
	var hz: float = (box.z if long_z else box.x) * 0.5
	var h: = Rect2(p.x - hx, p.z - hz, hx * 2.0, hz * 2.0)
	var c: = carve
	var out: Array = []





	if long_z:
		if h.position.y > c.position.y:
			out.append(Rect2(c.position.x, c.position.y, c.size.x, h.position.y - c.position.y))
		if h.end.y < c.end.y:
			out.append(Rect2(c.position.x, h.end.y, c.size.x, c.end.y - h.end.y))
	else:
		if h.position.x > c.position.x:
			out.append(Rect2(c.position.x, c.position.y, h.position.x - c.position.x, c.size.y))
		if h.end.x < c.end.x:
			out.append(Rect2(h.end.x, c.position.y, c.end.x - h.end.x, c.size.y))




	var keep: Array = []
	for r: Rect2 in out:
		if minf(r.size.x, r.size.y) >= TacticalMap.SOLDIER_RADIUS * 2.0 + TacticalMap.CELL:
			keep.append(r)
	return keep







































func _register_boxes() -> void :
	if game == null or game.arena == null:
		return
	var mat: = _mat(COL_CUT)
	for sp in wall_boxes(dims()):
		var at: Vector3 = global_transform * (sp.at as Vector3)
		var size: Vector3 = sp.size



		if absf(sin(rotation.y)) > 0.5:
			size = Vector3(size.z, size.y, size.x)


		var id: int = game.arena.add_box(Vector3(at.x, sp.at.y, at.z), size, mat, 
			{"dress": false, "fixed": true, "slots": false, "walk": true, 
				"sight": false})
		if id >= 0:
			_boxes.append(id)









static func wall_boxes(d: = {}) -> Array:
	var bay: float = d.get(&"bay_len", BAY_LEN)
	var ramp: float = d.get(&"ramp_len", RAMP_LEN)
	var dp: float = d.get(&"depth", DEPTH)
	var hw: = BAY_WIDE * 0.5
	var hl: = bay * 0.5
	var run: = bay + ramp
	var mid: = - ramp * 0.5
	var h: = dp - DECK_GAP
	return [
		{"at": Vector3(hw + WALL * 0.5, - dp, mid), 
			"size": Vector3(WALL, h, run)}, 
		{"at": Vector3( - hw - WALL * 0.5, - dp, mid), 
			"size": Vector3(WALL, h, run)}, 
		{"at": Vector3(0.0, - dp, hl + WALL * 0.5), 
			"size": Vector3(BAY_WIDE + WALL * 2.0, h, WALL)}, 
	]







func _build_collider() -> void :
	var body: = StaticBody3D.new()
	body.name = "Floor"
	body.collision_layer = Soldier.LAYER_WORLD
	body.collision_mask = 0
	add_child(body)
	var ramp_ang: = atan2(depth, ramp_len)
	var ramp_run: = sqrt(ramp_len * ramp_len + depth * depth)
	_shape(body, Vector3(0.0, - depth - 0.22, 0.0), 
		Vector3(BAY_WIDE, 0.44, bay_len), Basis.IDENTITY)
	_shape(body, Vector3(0.0, - depth * 0.5 - 0.22, - bay_len * 0.5 - ramp_len * 0.5), 
		Vector3(BAY_WIDE, 0.44, ramp_run), Basis(Vector3(1, 0, 0), ramp_ang))


func _shape(under: StaticBody3D, at: Vector3, size: Vector3, b: Basis) -> void :
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(b, at)
	under.add_child(cs)




func _box(under: Node3D, at: Vector3, size: Vector3, mat: Material, 
		b: = Basis.IDENTITY) -> void :
	var batch: BoxBatch = _batches.get(under)
	if batch == null:
		batch = BoxBatch.new()
		_batches[under] = batch
	batch.add(at, size, mat, b, 
		maxf(maxf(size.x, size.y), size.z) >= 0.52)


func _flush(under: Node3D) -> void :
	var batch: BoxBatch = _batches.get(under)
	if batch == null:
		return
	batch.flush(under)
	_batches.erase(under)





func _shade(base: Material, h: float) -> Material:
	var step: = int(clampf(h, 0.0, 0.999) * 4.0)
	var key: = "%d/%d" % [base.get_instance_id(), step]
	if _shades.has(key):
		return _shades[key]
	var m: StandardMaterial3D = (base as StandardMaterial3D).duplicate()
	m.albedo_color = m.albedo_color.lightened(float(step) * 0.055)
	_shades[key] = m
	return m


func _wood(base: Material, h: float) -> Material:
	return _shade(base, h)


var _shades: = {}


func _mat(col: Color, rough: = 0.9) -> Material:
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m


func _hash(a: int, salt: int) -> float:
	var x: int = (a * 374761393 + salt * 668265263) & 2147483647
	x = (x ^ (x >> 13)) * 1274126177
	return float((x >> 8) & 65535) / 65535.0
