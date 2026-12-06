class_name TroopBay
extends Node3D
































const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")

const MRAP: = preload("res://scripts/vehicles/mrap_hull.gd")

const CLIMB: = preload("res://scripts/vehicles/climb_doors.gd")
const ROOF_ROCKETS: = preload("res://scripts/vehicles/roof_rockets.gd")
const DISCHARGERS: = preload("res://scripts/vehicles/smoke_dischargers.gd")


const DECK_MOUNT: = preload("res://scripts/vehicles/deck_mount.gd")


const OPEN_LORRY: = preload("res://scripts/vehicles/open_lorry.gd")





const CAPACITY: = 10







const HIND_CAPACITY: = 12








































const SEATS: = {

	Vehicle.Kind.APC: [


		{"at": Vector3(-0.27, 0.876, 0.17), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.876, 0.31), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.27, 0.876, 0.17), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.876, 0.31), "kneel": false, "face": Vector3(1, 0, 0)}, 
	], 


	Vehicle.Kind.MTLB: [
		{"at": Vector3(-0.27, 0.925, 0.18), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.925, 0.29), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.925, 0.4), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.27, 0.925, 0.18), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.925, 0.29), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.925, 0.4), "kneel": false, "face": Vector3(1, 0, 0)}, 
	], 


	Vehicle.Kind.KOZAK: [], 
	Vehicle.Kind.MAXXPRO: [], 








	Vehicle.Kind.JEEP: [
		{"at": Vector3(0.232, 0.3295, 0.0816), "kneel": false, "face": Vector3(0, 0, -1), 
			"chair": true, "arc": Vector2(deg_to_rad(-32.0), deg_to_rad(140.0)), "turn": deg_to_rad(95.0)}, 
		{"at": Vector3(-0.15, 0.417, 0.25), "kneel": false, "stand": true, "face": Vector3(-1, 0, 0.25)}, 
		{"at": Vector3(0.15, 0.417, 0.345), "kneel": false, "stand": true, "face": Vector3(1, 0, 0.25)}, 
	], 
	Vehicle.Kind.TECHNICAL: [




		{"at": Vector3(-0.22, 0.619, 0.32), "kneel": false, "face": Vector3(-1, 0, 0.5)}, 
		{"at": Vector3(0.22, 0.619, 0.32), "kneel": false, "face": Vector3(1, 0, 0.5)}, 
	], 




	Vehicle.Kind.LEOPARD: [







		{"at": Vector3(-0.26, 0.675, 0.44), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.26, 0.675, 0.44), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(-0.16, 0.924, -0.091), "kneel": true, "face": Vector3(-1, 0, 0.35)}, 
		{"at": Vector3(0.16, 0.924, -0.091), "kneel": true, "face": Vector3(1, 0, 0.35)}, 
	], 
	Vehicle.Kind.BMP: [

		{"at": Vector3(-0.27, 0.8, 0.21), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.8, 0.325), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.8, 0.44), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.27, 0.8, 0.21), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.8, 0.325), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.8, 0.44), "kneel": false, "face": Vector3(1, 0, 0)}, 
	], 


	Vehicle.Kind.STRYKER: [
		{"at": Vector3(-0.29, 0.882, 0.16), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.29, 0.882, 0.27), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.29, 0.882, 0.38), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.29, 0.882, 0.16), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.29, 0.882, 0.27), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.29, 0.882, 0.38), "kneel": false, "face": Vector3(1, 0, 0)}, 
	], 
	Vehicle.Kind.BTR: [
		{"at": Vector3(-0.27, 0.87, 0.08), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.87, 0.2), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.87, 0.32), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.27, 0.87, 0.08), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.87, 0.2), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.87, 0.32), "kneel": false, "face": Vector3(1, 0, 0)}, 
	], 
	Vehicle.Kind.BRADLEY: [





		{"at": Vector3(-0.27, 0.69, 0.3), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(-0.27, 0.69, 0.415), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.27, 0.702, 0.3), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(0.27, 0.702, 0.415), "kneel": false, "face": Vector3(1, 0, 0)}, 
	], 



	Vehicle.Kind.HIND: [], 


	Vehicle.Kind.BLACKHAWK: [], 







	Vehicle.Kind.T90: [
		{"at": Vector3(-0.167, 0.524, 0.261), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.167, 0.524, 0.261), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(-0.167, 0.524, 0.359), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.167, 0.524, 0.359), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(-0.111, 0.745, 0.077), "kneel": true, "face": Vector3(-1, 0, 0.35)}, 
		{"at": Vector3(0.111, 0.745, 0.077), "kneel": true, "face": Vector3(1, 0, 0.35)}, 
	], 




	Vehicle.Kind.T72: [
		{"at": Vector3(-0.163, 0.571, 0.281), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.163, 0.571, 0.281), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(-0.163, 0.571, 0.367), "kneel": false, "face": Vector3(-1, 0, 0)}, 
		{"at": Vector3(0.163, 0.571, 0.367), "kneel": false, "face": Vector3(1, 0, 0)}, 
		{"at": Vector3(-0.095, 0.807, 0.086), "kneel": true, "face": Vector3(-1, 0, 0.35)}, 
		{"at": Vector3(0.095, 0.807, 0.086), "kneel": true, "face": Vector3(1, 0, 0.35)}, 
	], 

}













const LORRY_CAPACITY: = 12
static var lorry_seats_on: = not UserArgs.args.has("--nolorryride")












static var crew_apart: bool = not UserArgs.args.has("--oldcarriercount")



static func is_crew(s) -> bool:
	if s == null:
		return false
	var v = s.carrier
	if v == null or not is_instance_valid(v) or v.bay == null:
		return false
	return not (v.bay.inside.has(s) or v.bay.on_top.has(s))






static func carrier_of_squad(sq) -> Vehicle:
	if sq == null or not is_instance_valid(sq):
		return null
	var found: Vehicle = null
	var sat: = 0
	var standing: = 0
	for m in sq.alive():
		if m.body == null or m.body.downed or m.body.surrendered:
			continue

		if crew_apart and is_crew(m.body):
			continue
		standing += 1
		var v = m.body.carrier

		if v != null and is_instance_valid(v) and not v.dead and v.bay != null and v.is_transport():
			found = v
			sat += 1
	return found if sat > 0 and sat * 2 >= standing else null




static func carriers_of_squad(sq) -> Array[Vehicle]:
	var out: Array[Vehicle] = []
	if sq == null or not is_instance_valid(sq):
		return out
	for m in sq.alive():
		if m.body == null:
			continue
		var v = m.body.carrier
		if v != null and is_instance_valid(v) and not v.dead and v.bay != null and v.is_transport() and not out.has(v):
			out.append(v)
	return out




static func squad_aboard(sq, game: Node) -> bool:
	if carrier_of_squad(sq) != null:
		return true
	if not Net.puppet() or sq == null or not is_instance_valid(sq) or game == null:
		return false
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return false
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == sq.team and v.net_aboard > 0 and v.is_transport()\
		and v.global_position.distance_squared_to(L.body.global_position) < 16.0:
			return true
	return false




static func lorry_bay(v: Vehicle, g: Node) -> TroopBay:
	if v == null or not is_instance_valid(v) or v.dead:
		return null
	if v.bay != null:

		if lorry_seats_on and v.kind == Vehicle.Kind.TRUCK and v.heli == null:
			v.bay.deck_only = false
		return v.bay
	if not lorry_seats_on or v.heli != null or v.kind != Vehicle.Kind.TRUCK or v.net_puppet:
		return null
	var b: = TroopBay.new()
	b.name = "Bay"
	v.add_child(b)
	b.setup(v, g)
	v.bay = b
	return b


const TAIL_LIP_Y: = 1.25
const TAIL_LIP_AFT: = 3.0

const TAIL_STAND: = 1.1

const TAIL_LAND: = 1.6







const ROPES: = 4



const ROPE_SPEED: = 3.1
const ROPE_ACCEL: = 5.5






const CLIMB_SPEED: = 1.35
const CLIMB_PULL_HZ: = 0.85



const CLIMB_FOLLOW: = 4.0
const CLIMB_PER_ROPE: = 2



const CLIMB_REACH: = 2.2
const CLIMB_BLEND: = 0.45
const CLIMB_TOP: = 0.3


const CLIMB_QUEUE: = 7.0




const ROPE_STAGGER: = 0.17
const ROPE_JITTER: = 0.09



const ROPE_DROP_T: = 1.4


const ROPE_SLACK: = 1.6


const ROPE_START: = 0.0










const BOARD_RANGE: = 4.4



const ORDER_DRIFT: = 2.5
const STEP_IN: = 0.7






const CLIMB_TIME: = 1.15




const JUMP_TIME: = 0.55










const CLIMB_RATE: = 1.3
const DROP_RATE: = 1.25
const ROLL_RATE: = 1.45





const RIDE_BLEND: = 0.2




const RIDER_SPREAD: = 2.35







const RIDE_KILL_DAMAGE: = 120.0
const RIDE_KILL_THROW: = 9.5





const DEATH_CLEAR: = 2.4




const DEATH_TIME: = 1.55
const DEATH_GROUND: = 0.53125







const DEATH_RISE: = 0.16








const DEATH_SKID: = 0.55


const DOOR_TIME: = 0.62
const DOOR_ANGLE: = deg_to_rad(96.0)




const DOOR_CLEAR: = 0.72





const EXIT_INTERVAL: = 0.55







const DEBUS_SPEED: = 2.1
const MIN_OUT_TIME: = 0.55

const BAIL_SPEED: = 4.6



func open_for(seconds: float) -> void :
	door_want = 1.0
	_door_hold = maxf(_door_hold, seconds)



const DOOR_HOLD: = 1.6










const SCREEN_MIN: = 2
const SCREEN_MAX: = 3




const SCREEN_N: = 3
static var old_screen: = UserArgs.args.has("--oldscreen")

const SCREEN_STANDOFF: = 11.0

const SCREEN_SPREAD: = deg_to_rad(42.0)


var screened_at: = -1000000000.0
const SCREENED_FOR: = 16.0












const BAIL_WOUNDED_FRAC: = 0.2





const BAIL_STUMBLE_FRAC: = 0.5



const BAIL_INTERVAL: = 0.09

var vehicle: Vehicle = null
var game: Node = null


var deck_only: = false



var inside: Array[Soldier] = []

var on_top: Array[Soldier] = []



















var claimed: = {}







var _yields: = {}




const CLAIM_LIFE: = 22.0





























static var board_fix: = not UserArgs.args.has("--nohindboard")

const BOARD_ORDER_R: = 1.0

const BOARD_RESEND: = 1.5

const CLIMB_WAIT_MAX: = 24.0

var _ropes_out_at: = -1000000000.0

var _walk_best: = {}


const STUCK_AT_HULL: = 3.0

const AT_HULL: = 2.5
static var board_stuck: = not UserArgs.args.has("--oldboarding")

var _door_best: = {}

var _board_sent: = {}




static func boarding(s: Object) -> bool:
	if not board_fix or s == null or not s.has_meta(&"boarding"):
		return false
	var b = s.get_meta(&"boarding")
	return b != null and is_instance_valid(b) and b is TroopBay\
	and (b as TroopBay).claimed.has(s)




func _send_board(s: Soldier, at: Vector3, spot: = false) -> void :
	if s.brain == null:
		return
	var direct: = false
	if claimed.has(s) and (claimed[s] as Array).size() > 2:
		direct = bool(claimed[s][2])
	_board_sent[s] = _now()
	if (board_fix and vehicle != null and vehicle.heli != null) or spot:
		s.brain.take_order(at, null, BOARD_ORDER_R, direct)
	else:
		s.brain.take_order(at, null)

	if _yields.has(s):
		(_yields[s] as Array)[0] = int(s.brain.direct_serial)




func _board_stale(s: Soldier, at: Vector3) -> bool:
	if s.brain == null:
		return false
	if s.brain.order_at.distance_to(at) > ORDER_DRIFT:
		return true
	if not board_fix or vehicle == null or vehicle.heli == null:
		return false
	if _now() - float(_board_sent.get(s, -1000000000.0)) < BOARD_RESEND:
		return false
	return not s.brain.has_order() or s.brain.order_radius > BOARD_ORDER_R + 0.01

















static var walk_in_on: = not UserArgs.args.has("--oldwalkin")

const WALK_IN_SPEED: = 1.45



const AT_FOOT: = 0.06

const IN_GAP: = 0.7
const QUEUE_GAP: = 1.0

const DOOR_AHEAD: = 9.0

const WALK_IN_MAX: = 9.0









const GANGWAY: = {
	Vehicle.Kind.APC: {"plane": 2.04, "sill": 0.47, "floor": 0.48, "foot": 3.62, 
		"hide": 1.55, "deep": 1.05, "ramp": true, "stoop": 0.9}, 
	Vehicle.Kind.MTLB: {"plane": 2.98, "sill": 0.81, "floor": 0.69, "foot": 3.7, 
		"hide": 2.96, "deep": 2.2, "ramp": false, "stoop": 1.0}, 




	Vehicle.Kind.KOZAK: {"plane": 2.76, "sill": 1.31, "floor": 1.08, "foot": 3.72, 
		"hide": 2.4, "deep": 1.7, "ramp": false, "stoop": 1.0, "climb": true}, 
	Vehicle.Kind.MAXXPRO: {"plane": 2.81, "sill": 1.4, "floor": 1.36, "foot": 3.82, 
		"hide": 2.56, "deep": 1.25, "ramp": false, "stoop": 0.9, "climb": true}, 



	Vehicle.Kind.BMP: {"plane": 3.39, "sill": 1.19, "floor": 1.14, "foot": 4.35, 
		"hide": 3.03, "deep": 2.33, "ramp": false, "stoop": 1.0, "climb": true}, 
	Vehicle.Kind.BTR: {"plane": 1.2, "sill": 1.33, "floor": 1.02, "foot": 2.1, 
		"hide": 0.6, "deep": -0.1, "ramp": false, "stoop": 1.0}, 
}


const CLIMB_GAP: = 1.25

const DOOR_STEPS: = ["drop_step", "drop_land"]
const DOOR_UP_CLIMB: = 0.66


const STOOP_FROM: = 1.0
const STOOP_FULL: = 0.15



var _walk_in: = {}



var _walk_out: = {}

var _in_last: = -1000000000.0


var _after: = {}
var _gang: = {}


var door: = 0.0
var door_want: = 0.0
var _leaves: Array[Node3D] = []

var _ramp: = false




const RAMP_ANGLE: = deg_to_rad(104.8)



const RAMP_ANGLE_M113: = deg_to_rad(100.9)


const RAMP_ANGLE_STRYKER: = deg_to_rad(116.0)
const BTR_DOOR_LEAN: = deg_to_rad(35.8)
const BTR_DOOR_OPEN: = deg_to_rad(104.0)

var _ramp_angle: = RAMP_ANGLE


var _door_slow: = 1.0
var _door_tilt: = Basis.IDENTITY
const DOOR_PAINT: = {
	Vehicle.Kind.BMP: Color(0.19, 0.22, 0.15), 
}
var _door_hold: = 0.0


var _exit_queue: Array = []






static var exit_once_on: bool = not UserArgs.args.has("--oldbayexit")
var _exit_t: = 0.0






var _debus_face: = Vector3.ZERO
var _exit_gap: = EXIT_INTERVAL
var _exit_walk: = DEBUS_SPEED





enum Fate{CLEAN, STUMBLE, CRAWL}
var _fate: = {}


var _bail_from: = Vector3.INF








enum Move{IN, CLIMB, OUT, JUMP, FALL, HATCH_IN, HATCH_OUT, TAIL_IN, DOOR_UP, BED_IN, BED_OUT}
var _moving: = {}

var _tail_outs: = 0


var crew_men: Array[Soldier] = []
var _hatch_land: = {}


const HATCH_OUT_TIME: = 1.05











var _drop_next: = 0




var _pickup_dirty: = false



var _rope: FastRope = null
var _ropers: = {}
var _rope_queue: Array[Soldier] = []
var _rope_t: = 0.0
var _rope_next: PackedFloat32Array = PackedFloat32Array()




var _rope_up: = false
var _climb_open: = false


var _climbers: = {}


var _rope_of: = {}


var _rope_chaos: = false



const CHAOS_HASTE: = 0.45





















const FIRE_RANGE: = 62.0




const LOOK_INTERVAL: = 0.34



const TARGET_HOLD: = 1.1


var _aim_t: = {}


func setup(v: Vehicle, g: Node) -> void :
	vehicle = v
	game = g
	_build_doors()






func door_point() -> Vector3:
	if vehicle == null:
		return Vector3.INF




	if vehicle.heli != null:
		return vehicle.heli.boarding_point()
	if CLIMB.climbs(vehicle):
		return CLIMB.stand(vehicle, 1)
	var back: = vehicle.global_transform.basis.z

	if _tailgate():
		var tp: = vehicle.global_position + back * (TAIL_LIP_AFT + TAIL_STAND)
		tp.y = vehicle.global_position.y
		return tp
	return vehicle.global_position\
	+ back * (Vehicle.HULL[vehicle.kind].z * 0.5 + 1.7)



func door_point_for(s: Soldier) -> Vector3:
	if s != null and CLIMB.climbs(vehicle):
		return CLIMB.stand(vehicle, CLIMB.side_of(vehicle, s.global_position))
	return door_point()



func _tailgate() -> bool:
	return lorry_seats_on and not deck_only and vehicle != null and vehicle.heli == null\
	and vehicle.kind == Vehicle.Kind.TRUCK



func _tail_lip() -> Vector3:
	var b: = vehicle.global_transform.basis
	return vehicle.global_position + b.z * TAIL_LIP_AFT + b.y * TAIL_LIP_Y










func plan() -> Array:
	if vehicle == null:
		return SEATS[Vehicle.Kind.APC]

	if vehicle.kind == Vehicle.Kind.TRUCK and OPEN_LORRY.is_open(vehicle):
		return OPEN_LORRY.seats(vehicle)




	if vehicle.kind == Vehicle.Kind.TECHNICAL and Vehicle.ZU.enabled:
		return DECK_MOUNT.places(vehicle)
	var row: Array = SEATS.get(vehicle.kind, [])

	return row if not row.is_empty() else DECK_MOUNT.places(vehicle)






func inside_capacity() -> int:

	if vehicle != null and MRAP.SEATS.has(vehicle.kind):
		return int(MRAP.SEATS[vehicle.kind])
	if vehicle == null or Vehicle.ROLE[vehicle.kind] == Vehicle.Kind.APC:
		return CAPACITY
	if _tailgate():

		return 0 if OPEN_LORRY.is_open(vehicle) else LORRY_CAPACITY


	if Vehicle.ROLE[vehicle.kind] == Vehicle.Kind.HIND:
		return int(Helicopter.airframe().capacity(vehicle.kind))
	return 0



func top_capacity() -> int:
	return plan().size()




func _top_slots() -> Array:
	var out: Array = []
	if vehicle == null:
		return out
	var box: Vector3 = Vehicle.HULL[vehicle.kind]


	var t: = vehicle.ride_xf()
	for seat in plan():
		var f: Vector3 = seat["at"]
		var loc: = Vector3(f.x * box.x, f.y * box.y, f.z * box.z)

		if seat.has("slew") and vehicle.digger_rig != null:
			loc = Basis(Vector3.UP, vehicle.digger_rig.slew) * loc
		out.append(t * loc)
	return out






func free_seats() -> int:


	if vehicle != null and vehicle.net_puppet:
		return maxi(inside_capacity() + top_capacity() - vehicle.net_aboard, 0)
	return maxi(inside_capacity() - _committed_inside(), 0)\
	+ maxi(top_capacity() - _committed_top(), 0)


func has_room() -> bool:
	if vehicle != null and vehicle.net_puppet:
		return vehicle.net_aboard < inside_capacity()
	return _committed_inside() < inside_capacity()


func top_room() -> bool:
	if vehicle != null and vehicle.net_puppet:
		return vehicle.net_aboard < inside_capacity() + top_capacity()
	return _committed_top() < top_capacity()




func _top_takes(s) -> bool:
	return vehicle == null or not DECK_MOUNT.only(vehicle) or DECK_MOUNT.launcher(s)



func can_take() -> bool:
	return has_room() or top_room()


func aboard() -> int:

	if vehicle != null and vehicle.net_puppet:
		return vehicle.net_aboard
	return inside.size() + on_top.size() + _ropers.size() + _climbers.size()




func has_claims() -> bool:
	return not claimed.is_empty()





func _committed_inside() -> int:


	var n: = inside.size() + _climbers.size()
	for s in claimed:
		if not bool(claimed[s][0]):
			n += 1
	return n


func _committed_top() -> int:
	var n: = on_top.size()
	for s in claimed:
		if bool(claimed[s][0]):
			n += 1
	return n
















func order_aboard(s: Soldier, direct: = false, yields: = false, on_top_asked: = false) -> bool:
	if s == null or s.dead or s.downed or s.carrier != null:
		return false
	if vehicle != null and vehicle.dead:
		return false
	if claimed.has(s):



		claimed[s][1] = _now()

		if not yields:
			_yields.erase(s)
		return true
	var top: = not has_room()


	if MECH_SQUAD.wants_roof(s, vehicle) and top_room():
		top = true
	if on_top_asked and top_room():
		top = true
	if top and not top_room():
		return false

	if top and not _top_takes(s):
		return false
	claimed[s] = [top, _now(), direct]
	_walk_best.erase(s)
	_door_best.erase(s)
	if board_fix:
		s.set_meta(&"boarding", self)







		if vehicle != null and vehicle.heli != null and is_instance_valid(vehicle):
			s.add_collision_exception_with(vehicle)


	if vehicle != null and vehicle.heli != null:
		_pickup_dirty = true
	if s.brain != null:






		_send_board(s, _board_reach(s, top))


	if yields and s.brain != null:
		_yields[s] = _yield_rec(s)
	else:
		_yields.erase(s)
	return true



static func _yield_rec(s) -> Array:
	var b = s.brain
	return [int(b.direct_serial) if b != null and is_instance_valid(b) else 0, SimClock.ms()]




func _his_since(s) -> bool:
	var b = s.brain
	if b == null or not is_instance_valid(b):
		return false
	var rec: Array = _yields[s]
	return int(b.direct_serial) != int(rec[0]) or int(b.get_meta(&"his_ms", 0)) > int(rec[1])





func _board_reach(s: Soldier, top: bool) -> Vector3:
	if vehicle != null and vehicle.heli != null and not vehicle.heli.can_board():
		return _rope_foot(_rope_index(s))
	return vehicle.global_position if top else door_point_for(s)


func _now() -> float:
	return float(SimClock.ms()) * 0.001








func release_claims() -> void :
	for s in claimed:
		if is_instance_valid(s):
			_let_through(s, false)
		if is_instance_valid(s) and not s.dead and s.brain != null:
			s.brain.clear_order()
	claimed.clear()
	_rope_of.clear()
	_yields.clear()




func let_go(s) -> void :
	claimed.erase(s)
	_yields.erase(s)
	_rope_of.erase(s)
	_walk_best.erase(s)
	_door_best.erase(s)
	_board_sent.erase(s)
	if is_instance_valid(s):
		_let_through(s, false)




func _let_through(s: Soldier, through: bool) -> void :
	if vehicle == null or not is_instance_valid(vehicle) or vehicle.heli == null:
		return
	if through:
		s.add_collision_exception_with(vehicle)
	else:
		s.remove_collision_exception_with(vehicle)






func embark(s: Soldier, top: = false, walk: = true) -> bool:
	if s == null or s.dead or s.downed or s.carrier != null:
		return false
	if top:
		if on_top.size() >= top_capacity() or not _top_takes(s):
			return false
	elif inside.size() >= inside_capacity():
		return false
	claimed.erase(s)
	s.carrier = vehicle
	s.on_hull = top
	var tq: int = game._prof_begin() if game != null else 0
	_take_body(s, top)
	if game != null:
		game._prof_end(&"bay_take", tq)
		game.men_lifted += 1
		if top:
			game.men_on_roof += 1
	if top:
		on_top.append(s)

		if OPEN_LORRY.is_open(vehicle):
			OPEN_LORRY.begin_in(self, s)
			return true
		var climb: = _climb_clip()
		_moving[s] = [Move.CLIMB, 0.0, _ride_time(climb, CLIMB_TIME), 
			s.global_position, _seat_of(s), climb]





		s.ride_pose = _seat_pose(s)
	else:
		inside.append(s)
		door_want = 1.0
		_door_hold = maxf(_door_hold, DOOR_TIME + STEP_IN)
		if _tailgate():

			var tc: = _climb_clip()
			var back: = vehicle.global_transform.basis.z
			s.face(Vector3( - back.x, 0.0, - back.z))


			var lane: = (float(inside.size() % 2) - 0.5) * 0.7
			_moving[s] = [Move.TAIL_IN, 0.0, _ride_time(tc, CLIMB_TIME) * 1.25, s.global_position, 
				_tail_lip() + vehicle.global_transform.basis.x * lane, tc]
			s.ride_pose = Soldier.Ride.NONE
		elif walk and _walks(s) and CLIMB.climbs(vehicle):
			_begin_climb(s)
		elif walk and _walks(s):
			_begin_walk_in(s)
		else:
			_moving[s] = [Move.IN, 0.0, STEP_IN, s.global_position, door_point()]
	return true






func _take_body(s: Soldier, top: = false) -> void :
	if s.brain != null:
		s.brain.suspended = true
	s.ride_pose = Soldier.Ride.NONE
	s.ride_clip = null
	s.ride_weight = 0.0
	_aim_t.erase(s)
	s.halt()
	s.stop_aiming()
















	s.collision_layer = Soldier.LAYER_SOLDIER if top else 0
	s.collision_mask = 0
	s.velocity = Vector3.ZERO

	if game != null and game.cover != null:
		game.cover.release_all_for(s)







func release_now(s: Soldier) -> bool:
	if s == null or not (inside.has(s) or on_top.has(s)):
		return false
	inside.erase(s)
	on_top.erase(s)
	_moving.erase(s)
	_walk_in.erase(s)
	_walk_out.erase(s)
	_after.erase(s)
	claimed.erase(s)
	if is_instance_valid(s):
		_release_body(s, Vector3.ZERO)
	return true











const DOOR_HOLD_MAX: = 15.0
var _door_hold_t: = -1.0
var _door_hold_n: = 0



func walking_in() -> int:
	return _walk_in.size()




func seated(s: Soldier) -> bool:
	if s == null or not (inside.has(s) or on_top.has(s)):
		return false
	for e in _exit_queue:
		if e[0] == s:
			return false
	return true



func _at_doors() -> int:
	if claimed.is_empty():
		return 0
	var dp: = door_point()
	var n: = 0
	var two: = CLIMB.climbs(vehicle)
	for s in claimed:
		if is_instance_valid(s) and not s.dead and not s.downed and not bool(claimed[s][0])\
		and s.global_position.distance_squared_to(door_point_for(s) if two else dp) < DOOR_AHEAD * DOOR_AHEAD:
			n += 1
	return n



static var old_ride_wait: bool = UserArgs.args.has("--oldridewait")

const WAIT_R: = 60.0



func _walking_to_me() -> int:
	if claimed.is_empty() or vehicle == null:
		return 0
	var dp: = door_point()
	var n: = 0
	for s in claimed:
		if not is_instance_valid(s) or s.dead or s.downed:
			continue
		var c: Array = claimed[s]
		if c.size() < 3 or not bool(c[2]):
			continue



		if bool(c[0]):
			if (s.global_position as Vector3).distance_squared_to(vehicle.global_position) < WAIT_R * WAIT_R:
				n += 1
			continue
		var d2: float = (s.global_position as Vector3).distance_squared_to(dp)
		if d2 >= DOOR_AHEAD * DOOR_AHEAD and d2 < WAIT_R * WAIT_R:
			n += 1
	return n



const ROLL_BOARD: = 1.2
func _rolling() -> bool:
	return SquadDrill.ride_keep_on and vehicle != null and vehicle.heli == null and absf(vehicle._speed) > ROLL_BOARD



func _doors_holding() -> bool:
	return SquadDrill.ride_keep_on and _door_hold_t >= 0.0 and _now() - _door_hold_t < DOOR_HOLD_MAX


func holds_vehicle() -> bool:
	if not SquadDrill.ride_keep_on or vehicle == null or vehicle.heli != null:
		return false


	if not vehicle.has_orders():
		_door_hold_t = -1.0
		return false



	var n: = _at_doors()




	if not old_ride_wait:
		n += _walking_to_me()


	if not _walk_in.is_empty():
		for m in _walk_in.keys():
			if not is_instance_valid(m):
				_walk_in.erase(m)

	for m in _walk_in:
		if inside.has(m) or _after.has(m):
			n += 1


	for m in _moving:

		if int(_moving[m][0]) == Move.DOOR_UP or int(_moving[m][0]) == Move.BED_IN:
			n += 1
	if n == 0:
		_door_hold_t = -1.0
		return false
	var now: = _now()
	if _door_hold_t < 0.0 or n < _door_hold_n:
		_door_hold_t = now
	_door_hold_n = n
	return now - _door_hold_t < DOOR_HOLD_MAX






func keep_aboard(men: Array) -> int:
	var n: = 0
	for i in range(_exit_queue.size() - 1, -1, -1):
		if men.has(_exit_queue[i][0]):
			_exit_queue.remove_at(i)
			n += 1
	return n



func release_everyone() -> void :
	release_claims()
	var all: Array = []
	all.append_array(inside)
	all.append_array(on_top)
	for s in all:
		release_now(s)



func _release_body(s: Soldier, facing: Vector3) -> void :





	s.clear_pending_knock()
	s.carrier = null
	s.on_hull = false




	s.ride_pose = Soldier.Ride.NONE
	s.ride_clip = null
	s.ride_weight = 0.0
	s.stop_aiming()

	s.carried_crouch = -1.0
	s.collision_layer = Soldier.LAYER_SOLDIER
	s.collision_mask = Soldier.BODY_MASK
	_let_through(s, false)
	s.set_bay_hidden(false)
	if facing.length_squared() > 0.001:
		s.desired_facing = facing.normalized()
		s.face(facing.normalized())
	if s.brain != null:
		s.brain.suspended = false


		s.brain.clear_order()











static var take_enabled: = true



func _climb_clip() -> RideAnim.Clip:
	if not take_enabled:
		return null
	return Soldier.ride_clips().get("climb", null) as RideAnim.Clip



func _deal_drop() -> RideAnim.Clip:
	if not take_enabled:
		return null
	var clips: = Soldier.ride_clips()
	var n: = RideAnim.DROPS.size()
	for _i in n:
		var key: String = RideAnim.DROPS[_drop_next % n]
		_drop_next += 1
		var c: = clips.get(key, null) as RideAnim.Clip
		if c != null:
			return c
	return null





static func _ride_time(c: RideAnim.Clip, fallback: float) -> float:
	if c == null:
		return fallback
	var rate: float = DROP_RATE
	match c.key:
		"drop_roll": rate = ROLL_RATE
		"climb": rate = CLIMB_RATE
	return maxf(c.length / rate, 0.2)


func _seat_of(s: Soldier) -> Vector3:
	var slots: = _top_slots()
	var i: = on_top.find(s)
	if i < 0 or slots.is_empty():
		return vehicle.global_position + Vector3.UP * 2.0
	return slots[i % slots.size()]






func _seat_index(s: Soldier) -> int:
	var n: = plan().size()
	if n <= 0:
		return -1
	var i: = on_top.find(s)
	return -1 if i < 0 else i % n



func _seat_pose(s: Soldier) -> int:
	var i: = _seat_index(s)
	if i < 0:
		return Soldier.Ride.NONE
	var seat: Dictionary = plan()[i]
	if bool(seat.get("stand", false)):
		return Soldier.Ride.STAND
	return Soldier.Ride.KNEEL if bool(seat["kneel"]) else Soldier.Ride.SEAT




func seat_now(s: Soldier) -> bool:
	if not embark(s, true, false):
		return false
	_moving.erase(s)
	s.ride_pose = _seat_pose(s)
	s.global_position = _seat_of(s)
	var out: = _seat_face(s)
	if out.length_squared() > 0.001:
		s.face(out, true)
	return true



func _seat_row(s: Soldier) -> Dictionary:
	var i: = _seat_index(s)
	return {} if i < 0 else (plan()[i] as Dictionary)




func _in_arc(s: Soldier, at: Vector3) -> bool:
	var seat: = _seat_row(s)
	if not seat.has("arc") or vehicle == null:
		return true
	var arc: Vector2 = seat["arc"]
	var to: = vehicle.global_transform.basis.inverse() * (at - s.global_position)
	var b: = atan2(to.x, - to.z)
	return b >= arc.x and b <= arc.y



func _seat_face(s: Soldier) -> Vector3:
	var i: = _seat_index(s)
	if i < 0 or vehicle == null:
		return Vector3.ZERO
	var seat: Dictionary = plan()[i]
	var face: Vector3 = seat["face"]

	if seat.has("slew") and vehicle.digger_rig != null:
		face = Basis(Vector3.UP, vehicle.digger_rig.slew) * face
	var d: Vector3 = vehicle.global_transform.basis * face
	d.y = 0.0
	return Vector3.ZERO if d.length_squared() < 0.001 else d.normalized()

















static var debus_halts: bool = not UserArgs.args.has("--olddebus")


func unload(toward: = Vector3.INF, only: Array = []) -> int:
	if vehicle == null or inside.is_empty() and on_top.is_empty():
		return 0
	var some: bool = not only.is_empty() and (vehicle.heli == null or not vehicle.heli.airborne())
	if some:
		var mine: = 0
		for s in inside:
			if only.has(s):
				mine += 1
		for s in on_top:
			if only.has(s):
				mine += 1
		if mine == 0:
			return 0



	if not some:
		release_claims()



	if vehicle.heli != null and vehicle.heli.airborne():




		if _rope != null and not _rope_up:
			return 0
		vehicle.heli.request_rope(toward)
		return inside.size()
	var n: = aboard()
	if some:
		n = 0
		for s in inside:
			if only.has(s):
				n += 1
		for s in on_top:
			if only.has(s):
				n += 1




	if debus_halts and vehicle.heli == null and not bool(vehicle.get("railed")) and not vehicle.net_puppet\
	and absf(float(vehicle.get("_speed"))) > 1.5:
		vehicle.stop()

	var bearing: = toward - vehicle.global_position if toward != Vector3.INF else Vector3.ZERO
	bearing.y = 0.0
	if bearing.length_squared() < 0.5:
		bearing = - vehicle.global_transform.basis.z
		bearing.y = 0.0
	bearing = bearing.normalized()

	_debus_face = bearing





	if not _tailgate():
		_lay_screen(bearing)




	if OPEN_LORRY.is_open(vehicle):
		OPEN_LORRY.queue_out(self, some, only)
	else:
		for s in on_top.duplicate():
			if not some or only.has(s):
				_start_jump(s, bearing)





	_exit_gap = maxf(EXIT_INTERVAL, CLIMB.OUT_GAP) if CLIMB.climbs(vehicle) else EXIT_INTERVAL
	_exit_walk = DEBUS_SPEED
	door_want = 1.0
	_choose_exit(toward)
	var i: = 0
	var queued: = {}
	if exit_once_on:
		for e in _exit_queue:
			queued[e[0]] = true
	for s in inside:
		if some and not only.has(s):
			continue

		if queued.has(s):
			continue
		_exit_queue.append([s, _debus_spot(i, bearing)])
		i += 1
	_exit_t = 0.0
	return n














func _debus_spot(i: int, bearing: Vector3, tight: = false) -> Vector3:












	var back: = vehicle.global_transform.basis.z
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.001 else - bearing
	var across: = Vector3( - back.z, 0.0, back.x)
	var abreast: = 4 if tight else 2
	var gap: = 1.1 if tight else 1.5
	var stand: = 1.9 if tight else 2.2
	var row: = i % abreast
	var rank: = i / abreast



	var step: = (2.6 if not tight else 1.5) + float(rank) * 0.35
	var side: = (float(row) - (float(abreast) - 1.0) * 0.5) * step
	var at: = vehicle.global_position + back * (Vehicle.HULL[vehicle.kind].z * 0.5
		+ stand + float(rank) * gap)\
		+ across * side
	return _on_ground(at)















func _lay_screen(bearing: Vector3, roster: Array = []) -> void :
	if game == null:
		return





	if SquadDrill.ride_keep_on and roster.is_empty() and vehicle != null\
	and not _enemy_within(vehicle.global_position, SCREEN_NEED):
		return





	if not DISCHARGERS.old and vehicle != null and not vehicle.dead and roster.is_empty():
		if _now() - screened_at < SCREENED_FOR:
			return
		var pts: Array = DISCHARGERS.wall(vehicle.global_position, bearing)
		if DISCHARGERS.fire(game, vehicle, pts, 
				SmokeCloud.deal_takes(pts.size(), vehicle.global_position)) > 0:
			screened_at = _now()
			return
	var want: = SCREEN_N
	if old_screen:
		want = mini(SCREEN_MIN + (1 if randf() < 0.6 else 0), SCREEN_MAX)
	var takes: = SmokeCloud.deal_takes(want, vehicle.global_position) if not old_screen\
	else PackedInt32Array()
	var pool: Array = roster
	if pool.is_empty():
		pool = []
		pool.append_array(inside)
		pool.append_array(on_top)
	var carriers: Array[Soldier] = []
	for s in pool:

		if is_instance_valid(s) and s.smokes > 0 and not s.is_leader:
			carriers.append(s)

	for k in want:



		var spread: float = (float(k) - (float(want) - 1.0) * 0.5) * SCREEN_SPREAD
		var dir: = bearing.rotated(Vector3.UP, spread)
		var at: = vehicle.global_position + dir * SCREEN_STANDOFF
		at.y = Terraces.y_at(at)
		if k < carriers.size():
			carriers[k].smokes -= 1
		_pop_smoke(at, takes[k] if k < takes.size() else -1)



const SCREEN_NEED: = 160.0




func _enemy_within(at: Vector3, r: float) -> bool:
	if game == null or vehicle == null:
		return false
	var r2: = r * r
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team == vehicle.team or s.dead or s.downed or s.surrendered:
			continue
		if Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length_squared() < r2:
			return true
	for o in game.vehicles:
		if not is_instance_valid(o) or o.team == vehicle.team or o.dead:
			continue
		if Vector2(o.global_position.x - at.x, o.global_position.z - at.z).length_squared() < r2:
			return true
	return false





func _pop_smoke(at: Vector3, take: = -1) -> void :
	var from: Vector3 = vehicle.global_position + Vector3.UP * 1.9
	var s: = SmokeGrenade.new()
	s.take = take
	game.add_child(s)
	s.launch(game, vehicle, vehicle.team, from, 
		Grenade.clear_arc(vehicle.get_world_3d().direct_space_state, from, at))




func _start_jump(s: Soldier, bearing: Vector3) -> void :
	on_top.erase(s)
	var from: Vector3 = s.global_position
	var out: = from - vehicle.global_position
	out.y = 0.0
	if out.length_squared() < 0.04:
		out = - bearing
	out = out.normalized()
	var to: Vector3 = _on_ground(vehicle.global_position + out\
	* (Vehicle.HULL[vehicle.kind].x * 0.5 + 1.9))
	var drop: = _deal_drop()
	_moving[s] = [Move.JUMP, 0.0, _ride_time(drop, JUMP_TIME), from, to, drop]




	s.ride_pose = Soldier.Ride.NONE



	if out.length_squared() > 0.001:
		s.stop_aiming()
		s.face(out)



























func bail_out(from: = Vector3.INF) -> void :
	var all: Array[Soldier] = []
	all.append_array(inside)
	all.append_array(on_top)
	release_claims()
	if all.is_empty():
		return




	var bearing: = Vector3.ZERO
	if from != Vector3.INF:
		bearing = from - vehicle.global_position
		bearing.y = 0.0
	if bearing.length_squared() < 0.5:
		bearing = - vehicle.global_transform.basis.z
	bearing = bearing.normalized()
	_bail_from = vehicle.global_position + bearing * 30.0



	_debus_face = Vector3.ZERO





	_lay_screen(bearing, all)




	var hurt: = mini(roundi(float(all.size()) * BAIL_WOUNDED_FRAC), all.size())
	var rough: = roundi(float(all.size() - hurt) * BAIL_STUMBLE_FRAC)
	_fate.clear()
	for i in all.size():
		var s: Soldier = all[i]
		if not is_instance_valid(s) or s.dead:
			continue
		if i < hurt:
			_fate[s] = Fate.CRAWL
		elif i < hurt + rough:
			_fate[s] = Fate.STUMBLE
		else:
			_fate[s] = Fate.CLEAN





	door = 1.0
	door_want = 1.0
	_door_hold = DOOR_HOLD
	_exit_gap = BAIL_INTERVAL
	_exit_walk = BAIL_SPEED
	_choose_exit(from)














	_exit_queue.clear()
	var i: = 0
	for s in inside:
		_exit_queue.append([s, _debus_spot(i, bearing, true), Vector3.INF])
		i += 1
	var seats: = _top_slots()
	for k in on_top.size():
		var s: Soldier = on_top[k]


		var seat: Vector3 = seats[k % maxi(seats.size(), 1)] if not seats.is_empty()\
		else s.global_position
		_exit_queue.append([s, _debus_spot(i, bearing, true), seat])
		i += 1
	_exit_t = 0.0



































static var measure: = false
static var tick_usec: = 0


func _physics_process(delta: float) -> void :
	if vehicle == null or not is_instance_valid(vehicle):
		return
	if measure:
		var t0: = Time.get_ticks_usec()
		_tick_bay(delta)
		tick_usec += Time.get_ticks_usec() - t0
	else:
		_tick_bay(delta)


func _tick_bay(delta: float) -> void :
	_tick_doors(delta)
	_tick_moves(delta)
	_tick_exit(delta)
	_tick_pickup()
	_tick_rope(delta)
	_check_arrivals()




	_check_casualties()
	_hold_riders()
	_tick_rider_fire(delta)


func _tick_doors(delta: float) -> void :


	if not _slides_looked and vehicle != null and vehicle.heli != null:
		_find_slides()
	if not _slides.is_empty():
		_tick_slides(delta)
		return
	if _door_hold > 0.0:
		_door_hold -= delta
	elif door_want > 0.0 and _exit_queue.is_empty() and not _door_busy():
		door_want = 0.0
	door = move_toward(door, door_want, delta / (DOOR_TIME * (1.6 if _ramp else _door_slow)))
	if _ramp:


		if not _leaves.is_empty():
			var u: = door * door * (3.0 - 2.0 * door)
			_leaves[0].rotation.x = _ramp_angle * u
		return

	if not _leaf_axis.is_empty():
		var lstep: float = 1000000000.0 if vehicle.net_puppet else delta / DOOR_TIME
		for i in _leaves.size():
			var want: float = door if (door_mask >> i) & 1 else 0.0

			_leaf_open[i] = want if delta <= 0.0 else move_toward(float(_leaf_open[i]), want, lstep)
			var lu: float = _leaf_open[i]
			_leaves[i].basis = Basis(_leaf_axis[i], _leaf_swing[i] * lu * lu * (3.0 - 2.0 * lu))
		return
	for i in _leaves.size():


		var sign_: = -1.0 if i == 0 else 1.0
		if _door_tilt != Basis.IDENTITY:

			_leaves[i].basis = _door_tilt * Basis(Vector3.UP, sign_ * DOOR_ANGLE * door) * _door_tilt.inverse()
		else:
			_leaves[i].rotation.y = sign_ * DOOR_ANGLE * door





func _door_busy() -> bool:
	for s in _moving:
		var w: Array = _walk_out.get(s, [])
		if w.size() < 5 or (w[4] as PackedVector3Array).is_empty()\
		or float(w[1]) - _length(w[0]) < 1.0:
			return true
	return false




var _slides: Array[Node3D] = []
var _slide_rest: Array[Vector3] = []
var _slide_len: = 0.0
var _slides_looked: = false


func _find_slides() -> void :
	_slides_looked = true
	var model: = vehicle.get_node_or_null("Model") if vehicle != null else null
	if model == null:
		return
	for nm in ["CabinDoorL", "CabinDoorR"]:
		var n: = model.get_node_or_null(nm) as Node3D
		if n != null:
			_slides.append(n)
			_slide_rest.append(n.position)
	_slide_len = Helicopter.airframe().get_f(vehicle.kind, "door_slide", 1.7)







func _tick_slides(delta: float) -> void :
	if not vehicle.net_puppet and vehicle.heli != null:
		var h: Helicopter = vehicle.heli
		var busy: bool = _rope != null or h.state == Helicopter.State.ROPING\
		or (h.state == Helicopter.State.GROUNDED and (has_claims()\
		or not _exit_queue.is_empty() or not _moving.is_empty()))
		if busy:
			door_want = 1.0
			_door_hold = DOOR_HOLD
		elif _door_hold > 0.0:
			_door_hold -= delta
		else:
			door_want = 0.0

	door = move_toward(door, door_want, delta / (DOOR_TIME * 1.5))
	var u: = door * door * (3.0 - 2.0 * door)
	for i in _slides.size():
		if is_instance_valid(_slides[i]):
			_slides[i].position = _slide_rest[i] + Vector3(0.0, 0.0, _slide_len * u)



func _tick_moves(delta: float) -> void :
	for s in _moving.keys():
		if not is_instance_valid(s):
			_moving.erase(s)
			continue
		var m: Array = _moving[s]





		if s.dead and int(m[0]) != Move.FALL:
			_moving.erase(s)
			continue
		m[1] += delta
		var u: = clampf(m[1] / maxf(m[2], 0.01), 0.0, 1.0)
		var kind: int = m[0]
		var from: Vector3 = m[3]
		var to: Vector3 = m[4]





		var take: RideAnim.Clip = m[5] if m.size() > 5 else null
		_ride_state(s, take, u)


		if kind == Move.IN and _walk_in.has(s) and CLIMB.climbs(vehicle):
			_tick_climb_walk(s, delta)
			continue

		if kind == Move.IN and _walk_in.has(s):
			if _tick_walk_in(s, delta):
				_moving.erase(s)
				_walk_in.erase(s)
				_ride_state(s, null, 1.0)
				s.drive_carried(Vector3.ZERO)
				s.set_bay_hidden(true)
				s.global_position = vehicle.global_position
				_call_after(s)
			continue
		if kind == Move.OUT and _walk_out.has(s):
			if _tick_walk_out(s, delta):
				_moving.erase(s)
				_walk_out.erase(s)
				_ride_state(s, null, 1.0)
				s.drive_carried(Vector3.ZERO)
				if _after.has(s):
					s.carrier = null
					s.set_bay_hidden(false)
					_call_after(s)
				else:
					_land(s, false)
			continue

		match kind:
			Move.IN:



				s.global_position = from.lerp(door_point(), u)
				s.set_bay_hidden(u >= 0.85)
			Move.CLIMB:











				var seat: = _seat_of(s)
				var clip: RideAnim.Clip = m[5] if m.size() > 5 else null
				var along: = u if clip == null else clip.travel_at(u)
				var p: = from.lerp(seat, along)
				p.y = lerpf(from.y, seat.y, _ease_in_out(u)) + sin(u * PI) * 0.28
				s.global_position = p
			Move.OUT:





				var src: Vector3 = door_point() if from == Vector3.INF else from
				var po: = src.lerp(to, u)




				po.y = lerpf(src.y, to.y, clampf(u * 1.7, 0.0, 1.0))








				_walk_velocity(s, src, to, m[2])
				s.global_position = po
				s.set_bay_hidden(false)
			Move.FALL:







				var dout: Vector3 = m[6] if m.size() > 6 else Vector3.ZERO
				var flight: = clampf(u / DEATH_GROUND, 0.0, 1.0)
				var pd: = from.lerp(to, flight)






				var h: = maxf(from.y - to.y, 0.0)
				var av: = _death_lift(h, float(m[7]) if m.size() > 7 else DEATH_RISE)
				pd.y = to.y + maxf(h + av * flight - (av + h) * flight * flight, 0.0)
				if u > DEATH_GROUND:


					var k: = clampf((u - DEATH_GROUND) / (1.0 - DEATH_GROUND), 0.0, 1.0)
					pd += dout * (DEATH_SKID * (1.0 - (1.0 - k) * (1.0 - k)))
				s.global_position = pd
				s.set_bay_hidden(false)
			Move.HATCH_IN:



				var hc: RideAnim.Clip = m[5] if m.size() > 5 else null
				var along_h: = u if hc == null else hc.travel_at(u)
				var ph: = from.lerp(to, along_h)
				ph.y = lerpf(from.y, to.y, _ease_in_out(minf(u * 1.25, 1.0))) + sin(u * PI) * 0.22
				if u > 0.8:
					ph.y -= (u - 0.8) * 5.0 * 0.9
				s.global_position = ph
				s.set_bay_hidden(u >= 0.97)
			Move.BED_IN:

				OPEN_LORRY.tick_in(self, s, m)
			Move.BED_OUT:

				OPEN_LORRY.tick_out(self, s, m)
			Move.TAIL_IN:




				var tcl: RideAnim.Clip = m[5] if m.size() > 5 else null
				var tu: = minf(u / 0.8, 1.0)
				var along_t: = tu if tcl == null else tcl.travel_at(tu)
				var pt: = from.lerp(to, along_t)
				pt.y = lerpf(from.y, to.y, _ease_in_out(tu)) + sin(tu * PI) * 0.18



				if u > 0.8 and vehicle != null:
					var k: = (u - 0.8) / 0.2
					var b: = vehicle.global_transform.basis

					var way: Vector3 = m[6] if m.size() > 6 else - b.z
					pt = to + way * (k * 0.6) - b.y * (k * 0.5)

				if m.size() > 6:
					s.carried_crouch = 0.95 * _ease_in_out((u - 0.45) / 0.35)
				s.global_position = pt
				s.set_bay_hidden(u >= 0.84)
			Move.DOOR_UP:



				var dg: = gangway()
				var dcl: RideAnim.Clip = m[5] if m.size() > 5 else null
				var dxf: = vehicle.global_transform
				var lip: = _gang_at(float(dg["plane"]), float(dg["sill"]))
				if u < DOOR_UP_CLIMB:
					var du: = u / DOOR_UP_CLIMB
					var along_d: = du if dcl == null else dcl.travel_at(du)
					var pu: = from.lerp(lip, along_d)
					pu.y = lerpf(from.y, lip.y, _ease_in_out(du)) + sin(du * PI) * 0.16
					s.global_position = pu
					s.carried_crouch = _stoop_at((dxf.affine_inverse() * pu).z, dg)
					s.set_bay_hidden(false)
				else:
					var di: = (u - DOOR_UP_CLIMB) / (1.0 - DOOR_UP_CLIMB)
					var at_d: = Vector3(0.0, lerpf(float(dg["sill"]), float(dg["floor"]), minf(di * 2.0, 1.0)), 
						lerpf(float(dg["plane"]), float(dg["deep"]), di))
					_step_to(s, dxf * at_d, dxf * (at_d - Vector3(0.0, 0.0, 0.25)), WALK_IN_SPEED)
					s.carried_crouch = float(dg["stoop"])
					s.set_bay_hidden(at_d.z <= float(dg["hide"]))
			Move.HATCH_OUT:



				var oc: RideAnim.Clip = m[5] if m.size() > 5 else null
				var rise: = _ease_in_out(u)
				var po2: = from.lerp(to, rise)
				po2 += (to - from).normalized() * 0.0
				s.global_position = po2
				s.set_bay_hidden(false)
			Move.JUMP:
				var clip2: RideAnim.Clip = m[5] if m.size() > 5 else null







				var g: = 1.0 if clip2 == null else clip2.ground_phase
				var fall: = clampf(u / maxf(g, 0.05), 0.0, 1.0)
				var along2: = u if clip2 == null else clip2.travel_at(u)
				var p2: = from.lerp(to, along2)


				p2.y = lerpf(from.y, to.y, fall * fall) + sin(fall * PI) * 0.35
				s.global_position = p2
				s.set_bay_hidden(false)

		if u < 1.0:
			continue
		_moving.erase(s)






		_ride_state(s, null, 1.0)
		if kind == Move.OUT:
			s.drive_carried(Vector3.ZERO)
		match kind:
			Move.IN, Move.TAIL_IN, Move.DOOR_UP:
				s.set_bay_hidden(true)
				s.global_position = vehicle.global_position
				if kind == Move.DOOR_UP or m.size() > 6:
					s.carried_crouch = -1.0
					s.crouch_target = 0.0
					s.drive_carried(Vector3.ZERO)
				if m.size() > 6:
					_walk_in.erase(s)
				_call_after(s)
			Move.HATCH_IN:
				s.set_bay_hidden(true)
				s.global_position = vehicle.global_position
				if vehicle.crew != null:
					vehicle.crew.boarded(s)
			Move.HATCH_OUT:

				var land: Vector3 = _on_ground(_hatch_land.get(s, s.global_position + Vector3(2.0, 0.0, 0.0)))
				_hatch_land.erase(s)
				var drop: = _deal_drop()
				_moving[s] = [Move.JUMP, 0.0, _ride_time(drop, JUMP_TIME), 
					s.global_position, land, drop]
			Move.OUT, Move.JUMP:

				if _after.has(s):
					s.carrier = null
					s.set_bay_hidden(false)
					_call_after(s)
				else:

					_land(s, kind == Move.JUMP and not bool(gangway().get("climb", false)))
			Move.FALL:
				_land_dead(s)
			Move.BED_IN:
				OPEN_LORRY.end_in(s)
			Move.BED_OUT:

				OPEN_LORRY.off_lip(self, s, m)























func _ride_state(s: Soldier, clip: RideAnim.Clip, u: float) -> void :
	if clip == null:
		s.ride_clip = null
		s.ride_weight = 0.0
		return
	s.ride_clip = clip
	s.ride_phase = clampf(u, 0.0, 1.0)




	var w: = minf(u / RIDE_BLEND, (1.0 - u) / RIDE_BLEND)
	s.ride_weight = clampf(w * w * (3.0 - 2.0 * clampf(w, 0.0, 1.0)), 0.0, 1.0)\
	if w < 1.0 else 1.0




static func _ease_in_out(u: float) -> float:
	var x: = clampf(u, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func _walk_velocity(s: Soldier, from: Vector3, to: Vector3, over: float) -> void :
	var d: = to - from
	d.y = 0.0
	s.drive_carried(d / maxf(over, 0.01))












func _land_dead(s: Soldier) -> void :
	s.drive_carried(Vector3.ZERO)
	s.clear_pending_knock()
	s.carrier = null
	s.on_hull = false
	s.set_bay_hidden(false)
	s.global_position.y = Terraces.y_at(s.global_position)



	s.collision_layer = 0
	s.collision_mask = Soldier.BODY_MASK
	s.ride_pose = Soldier.Ride.NONE
	s.ride_seat_blend = 0.0
	s.ride_kneel_blend = 0.0
	if s.brain != null:
		s.brain.suspended = false




func _land(s: Soldier, jumped: bool, deck: = INF) -> void :
	if deck == INF:
		deck = Terraces.y_at(s.global_position)
	s.drive_carried(Vector3.ZERO)




	var facing: = _debus_face
	if facing.length_squared() < 0.001:
		facing = s.global_position - vehicle.global_position
	facing.y = 0.0
	s.global_position.y = deck
	_release_body(s, facing)
	if jumped:
		s.stagger_t = Soldier.STAGGER_TIME * 0.45
		s.stagger = 1.0
	if not _fate.has(s):

		if vehicle.heli != null and vehicle.heli.roof != null:
			_take_roof(s)
		return






	var fate: int = _fate[s]
	_fate.erase(s)
	match fate:
		Fate.CRAWL:





			s.take_damage(s.hp + 1.0, null)
			return
		Fate.STUMBLE:



			s.stagger_t = maxf(s.stagger_t, Soldier.STAGGER_TIME * 0.85)
			s.stagger = 1.0





	if s.brain != null:
		s.brain.flee_from(_bail_from)








func _take_roof(s: Soldier) -> void :
	var r: RoofDrop = vehicle.heli.roof
	if s.brain == null or not r.standing()\
	or r.block.storey_of(s.global_position) != r.block.storeys:
		return
	var got: Array = r.post(s, _debus_face)
	var mine: bool = game != null and game.has_method("human_team") and game.human_team(s.team)
	s.brain.take_order(got[0], got[1], SoldierBrain.ORDER_COVER_RADIUS, mine)







func crew_in(s: Soldier, hatch: Vector3) -> void :
	if s == null or s.dead or s.carrier != null:
		return
	claimed.erase(s)
	s.carrier = vehicle
	s.on_hull = false
	_take_body(s, false)
	crew_men.append(s)
	var climb: = _climb_clip()
	_moving[s] = [Move.HATCH_IN, 0.0, _ride_time(climb, CLIMB_TIME) * 1.1, 
		s.global_position, hatch, climb]
	s.ride_pose = Soldier.Ride.NONE






func crew_out(s: Soldier, hatch: Vector3, land: Vector3, from: Vector3) -> void :
	if s == null or s.dead:
		return
	if s.carrier != vehicle:
		s.carrier = vehicle
		s.on_hull = false
		_take_body(s, false)
	crew_men.erase(s)
	var bearing: = from - vehicle.global_position if from != Vector3.INF else Vector3.ZERO
	bearing.y = 0.0
	if bearing.length_squared() < 0.5:
		bearing = - vehicle.global_transform.basis.z
	_bail_from = vehicle.global_position + bearing.normalized() * 30.0
	_debus_face = Vector3.ZERO
	_fate[s] = Fate.STUMBLE
	_hatch_land[s] = land
	s.set_bay_hidden(false)
	s.global_position = hatch - Vector3(0.0, 1.05, 0.0)
	s.ride_pose = Soldier.Ride.NONE
	_moving[s] = [Move.HATCH_OUT, 0.0, HATCH_OUT_TIME, 
		hatch - Vector3(0.0, 1.05, 0.0), hatch, _climb_clip()]


func _tick_exit(delta: float) -> void :
	if _exit_queue.is_empty():
		return

	if door < DOOR_CLEAR:
		return
	_exit_t -= delta
	if _exit_t > 0.0:
		return
	_exit_t = _exit_gap
	var e: Array = _exit_queue.pop_front()

	if not is_instance_valid(e[0]):
		return
	var s: Soldier = e[0]

	if on_top.has(s) and not s.dead and OPEN_LORRY.is_open(vehicle):
		OPEN_LORRY.begin_out(self, s)
		_door_hold = DOOR_HOLD
		return


	var aboard_now: bool = inside.has(s) or on_top.has(s)



	inside.erase(s)
	on_top.erase(s)
	if not is_instance_valid(s) or s.dead:
		return
	if exit_once_on and not aboard_now:
		return




	var src: Vector3 = e[2] if e.size() > 2 else Vector3.INF


	if src == Vector3.INF and _tailgate():
		var lip: = _tail_lip()
		var back: = vehicle.global_transform.basis.z
		var side: = vehicle.global_transform.basis.x


		var k: = float(_tail_outs % 3) - 1.0
		var rank: = float((_tail_outs / 3) % 2)
		_tail_outs += 1
		var land: = _on_ground(lip + Vector3(back.x, 0.0, back.z).normalized() * (TAIL_LAND + rank * 0.9) + side * (k * 0.7))
		s.global_position = lip
		s.set_bay_hidden(false)
		s.face(Vector3(back.x, 0.0, back.z))
		var drop: = _deal_drop()
		_moving[s] = [Move.JUMP, 0.0, _ride_time(drop, JUMP_TIME), lip, land, drop]
		s.ride_pose = Soldier.Ride.NONE
		_door_hold = DOOR_HOLD
		return


	if src == Vector3.INF and CLIMB.climbs(vehicle):
		_climb_out(s)
		return


	if src == Vector3.INF and walk_in_on and vehicle != null and vehicle.heli == null:
		_begin_walk_out(s, e[1])
		_door_hold = DOOR_HOLD
		return
	if src == Vector3.INF:
		s.global_position = door_point()
	s.set_bay_hidden(false)






	var walk_from: Vector3 = door_point() if src == Vector3.INF else src
	var out_time: = maxf(walk_from.distance_to(e[1]) / _exit_walk, MIN_OUT_TIME)


	_moving[s] = [Move.OUT, 0.0, out_time, walk_from, e[1]]
	_door_hold = DOOR_HOLD



func _check_arrivals() -> void :
	if claimed.is_empty():
		if not _walk_best.is_empty() or not _board_sent.is_empty() or not _door_best.is_empty()\
		or not _yields.is_empty():
			_walk_best.clear()
			_board_sent.clear()
			_door_best.clear()
			_yields.clear()
			_spot_sent.clear()
		return
	var dp: = door_point()
	var now: = _now()
	var two_doors: = CLIMB.climbs(vehicle)
	for s in claimed.keys():
		if not is_instance_valid(s) or s.dead or s.downed:
			claimed.erase(s)
			_rope_of.erase(s)
			_yields.erase(s)
			continue


		if _yields.has(s) and _his_since(s):
			let_go(s)
			continue
		if two_doors:
			dp = door_point_for(s)

		if walk_in_on and vehicle != null and vehicle.heli == null and not bool(claimed[s][0])\
		and s.global_position.distance_to(dp) < DOOR_AHEAD:
			if two_doors:
				_open_side(CLIMB.side_of(vehicle, s.global_position))
			door_want = 1.0
			_door_hold = maxf(_door_hold, 1.0)

		var by_rope: bool = vehicle != null and vehicle.heli != null\
		and not vehicle.heli.can_board()






		if by_rope:
			var foot: = _rope_foot(_rope_index(s))
			if not _rope_up or (Vector2(s.global_position.x - foot.x, 
					s.global_position.z - foot.z).length() <= CLIMB_QUEUE
					and ( not board_fix or now - _ropes_out_at < CLIMB_WAIT_MAX)):
				claimed[s][1] = now
		elif board_fix and vehicle != null and vehicle.heli != null:


			var dd: float = s.global_position.distance_to(dp)
			if dd < float(_walk_best.get(s, INF)) - 0.5:
				_walk_best[s] = dd
				claimed[s][1] = now
		elif SquadDrill.ride_keep_on and vehicle != null:




			var to: Vector3 = vehicle.global_position if bool(claimed[s][0]) else dp
			var dd: float = s.global_position.distance_to(to)
			if dd < float(_walk_best.get(s, INF)) - 0.5:
				_walk_best[s] = dd
				claimed[s][1] = now


		if now - float(claimed[s][1]) > CLAIM_LIFE:
			if s.brain != null:
				s.brain.clear_order()
			_let_through(s, false)
			claimed.erase(s)
			continue
		if by_rope:
			_arrive_rope(s)
			continue
		var top: bool = bool(claimed[s][0])


		var reach: Vector3 = dp if not top else vehicle.global_position
		var need: = BOARD_RANGE if not top\
		else Vehicle.HULL[vehicle.kind].x * 0.5 + BOARD_RANGE
		if s.global_position.distance_to(reach) > need:

















			if board_stuck and not top and vehicle.heli == null and _stuck_at_hull(s, reach, now):
				embark(s, top, false)
				continue


			if board_stuck and top and vehicle.heli == null and _stuck_at_hull(s, reach, now):
				embark(s, true)
				continue

			if door_resend and not top and vehicle.heli == null and _stopped_short(s, reach, now):
				_spot_sent[s] = now
				_send_board(s, reach, true)
				door_resends += 1
				continue

			if door_resend and _spot_sent.has(s) and s.brain != null and s.brain.has_order()\
			and s.brain.order_radius <= BOARD_ORDER_R + 0.01 and s.brain.order_at.distance_to(reach) <= ORDER_DRIFT:
				continue
			if _board_stale(s, reach):
				_send_board(s, reach)
			continue



		if vehicle.heli != null and not vehicle.heli.can_board():
			continue


		if not top and _rolling():
			continue
		embark(s, top)













static var door_resend: bool = not UserArgs.args.has("--oldapcboard")
const SHORT_S: = 3.0

static var door_resends: = 0

var _spot_sent: = {}


func _stopped_short(s: Soldier, door: Vector3, now: float) -> bool:
	var best: Array = _door_best.get(s, [])
	if best.is_empty() or now - float(best[1]) < SHORT_S or now - float(_spot_sent.get(s, -1000000000.0)) < SHORT_S:
		return false
	if s.brain == null or s.velocity.length() > 0.3:
		return false

	return not (s.brain.has_order() and s.brain.order_radius <= BOARD_ORDER_R + 0.01
		and s.brain.order_at.distance_to(door) <= ORDER_DRIFT)




func _stuck_at_hull(s: Soldier, door: Vector3, now: float) -> bool:
	var d: = s.global_position.distance_to(door)
	var best: Array = _door_best.get(s, [])
	if best.is_empty() or d < float(best[0]) - 0.3:
		_door_best[s] = [d, now]
		return false
	if now - float(best[1]) < STUCK_AT_HULL:
		return false
	var box: Vector3 = Vehicle.HULL[vehicle.kind]
	var p: = s.global_position - vehicle.global_position
	return Vector2(p.x, p.z).length() <= maxf(box.x, box.z) * 0.5 + AT_HULL







var door_mask: = 3
var _leaf_open: = [0.0, 0.0]

var _leaf_axis: Array[Vector3] = []
var _leaf_swing: Array[float] = []

var _exit_side: = 0
var _exit_turn: = 0

var _door_turn: = [-1000000000.0, -1000000000.0]





func door_wire() -> int:
	if _leaf_axis.is_empty():
		return clampi(roundi(door * 255.0), 0, 255)
	return (clampi(roundi(door * 63.0), 0, 63) << 2) | (door_mask & 3)


func door_unwire(b: int) -> void :
	if _leaf_axis.is_empty():
		door = float(b) / 255.0
	else:
		door = float(b >> 2) / 63.0
		door_mask = b & 3
	door_want = door
	_tick_doors(0.0)


func _open_side(side: int) -> void :
	var bit: = 1 if side < 0 else 2
	door_mask = bit if door <= 0.02 and door_want <= 0.0 else (door_mask | bit)




func _choose_exit(from: Vector3) -> void :
	_exit_side = 0
	if not CLIMB.climbs(vehicle):
		return
	door_mask = 3
	if from == Vector3.INF:
		return
	var d: Vector3 = vehicle.to_local(from)
	if absf(d.x) > 0.4 * absf(d.z):
		_exit_side = -1 if d.x > 0.0 else 1
		door_mask = 1 if _exit_side < 0 else 2



func _begin_climb(s: Soldier) -> void :
	var side: int = CLIMB.side_of(vehicle, s.global_position)
	_open_side(side)
	var waiting: = 0
	for o in _walk_in:
		if int(_walk_in[o][2]) == side:
			waiting += 1
	var si: = 0 if side < 0 else 1
	var turn: = maxf(_now(), float(_door_turn[si]) + CLIMB.GAP)
	_door_turn[si] = turn
	_walk_in[s] = [turn, waiting, side, 0.0]
	_moving[s] = [Move.IN, 0.0, 1.0, s.global_position, door_point_for(s)]
	s.set_bay_hidden(false)




func _tick_climb_walk(s: Soldier, delta: float) -> void :
	var w: Array = _walk_in[s]
	var side: int = w[2]
	var foot: Vector3 = CLIMB.stand(vehicle, side)

	if Vector2(foot.x - s.global_position.x, foot.z - s.global_position.z).length() > WALK_IN_MAX + 3.0\
	and not _doors_holding():
		release_now(s)
		return
	if door < DOOR_CLEAR or _now() < float(w[0]):
		var spot: Vector3 = CLIMB.queue(vehicle, side, int(w[1]))
		_walk_toward(s, spot, WALK_IN_SPEED, delta)
		if s.global_position.distance_to(spot) < 0.3:
			s.face(CLIMB.inward(vehicle, side), true)
		return
	var left: = Vector2(foot.x - s.global_position.x, foot.z - s.global_position.z).length()
	if left > maxf(WALK_IN_SPEED * delta + 0.02, AT_FOOT):
		_walk_toward(s, foot, WALK_IN_SPEED, delta)
		return
	var tc: = _climb_clip()
	s.drive_carried(Vector3.ZERO)
	s.face(CLIMB.inward(vehicle, side), true)
	_moving[s] = [Move.TAIL_IN, 0.0, _ride_time(tc, CLIMB_TIME) * 1.2, s.global_position, 
		CLIMB.lip(vehicle, side), tc, CLIMB.inward(vehicle, side)]
	s.ride_pose = Soldier.Ride.NONE



func _climb_out(s: Soldier) -> void :
	var side: = _exit_side
	if side == 0:
		side = -1 if _exit_turn % 2 == 0 else 1
	var n: = _exit_turn
	_exit_turn += 1
	var lip: Vector3 = CLIMB.lip(vehicle, side)
	var land: Vector3 = _on_ground(CLIMB.land(vehicle, side, n / (1 if _exit_side != 0 else 2)))
	s.global_position = lip
	s.set_bay_hidden(false)
	s.face(CLIMB.outward(vehicle, side))
	var drop: = _deal_drop()
	_moving[s] = [Move.JUMP, 0.0, _ride_time(drop, JUMP_TIME), lip, land, drop]
	s.ride_pose = Soldier.Ride.NONE
	_door_hold = DOOR_HOLD








func walk_in_extra(s: Soldier, done: Callable) -> void :
	if s == null or vehicle == null:
		return
	s.carrier = vehicle
	s.collision_layer = 0
	s.collision_mask = 0
	s.halt()
	s.velocity = Vector3.ZERO
	_after[s] = done
	door_want = 1.0
	_door_hold = maxf(_door_hold, DOOR_TIME + STEP_IN)
	if walk_in_on and vehicle.heli == null:
		_begin_walk_in(s)
	else:
		_moving[s] = [Move.IN, 0.0, STEP_IN, s.global_position, door_point()]


func walk_out_extra(s: Soldier, to: Vector3, done: Callable) -> void :
	if s == null or vehicle == null:
		return
	s.carrier = vehicle
	_after[s] = done
	door_want = 1.0
	_door_hold = maxf(_door_hold, DOOR_HOLD)
	if walk_in_on and vehicle.heli == null:
		_begin_walk_out(s, to)
		return
	s.global_position = _on_ground(to)
	s.carrier = null
	s.set_bay_hidden(false)
	_call_after(s)


func _call_after(s: Soldier) -> void :
	if not _after.has(s):
		return
	var cb: Callable = _after[s]
	_after.erase(s)
	if cb.is_valid():
		cb.call(s)




func _walks(s: Soldier) -> bool:
	if not walk_in_on or vehicle == null or vehicle.heli != null or vehicle.dead:
		return false
	return s.global_position.distance_to(door_point()) <= WALK_IN_MAX





func gangway() -> Dictionary:
	if not _gang.is_empty():
		return _gang
	var box: Vector3 = Vehicle.HULL[vehicle.kind]
	var g: = {"plane": box.z * 0.5, "sill": 0.55, "floor": 0.5, "foot": box.z * 0.5 + 0.9, 
		"hide": box.z * 0.5 - 0.55, "deep": box.z * 0.5 - 1.3, "ramp": false, "stoop": 0.9}
	if GANGWAY.has(vehicle.kind):
		var row: Dictionary = GANGWAY[vehicle.kind]
		for k in row:
			g[k] = row[k]
	elif not _leaves.is_empty():
		var inv: = vehicle.global_transform.affine_inverse()
		var hinge: Vector3 = inv * _leaves[0].global_position
		if _ramp:

			var reach: = _reach_of(_leaves[0])
			var flat: = sqrt(maxf(reach * reach - hinge.y * hinge.y, 0.0))
			g["plane"] = hinge.z
			g["sill"] = maxf(hinge.y, 0.0)
			g["floor"] = maxf(hinge.y, 0.0)
			g["foot"] = hinge.z + flat + 0.25
			g["ramp"] = true
		else:


			g["plane"] = hinge.z
			g["sill"] = box.y * 0.39
			g["floor"] = box.y * 0.36
			g["foot"] = hinge.z + 0.9
			g["stoop"] = 1.0


		g["hide"] = float(g["plane"]) - (0.55 if bool(g["ramp"]) else 0.02)
		g["deep"] = float(g["plane"]) - 1.3
	_gang = g
	return g



static func _reach_of(n: Node3D) -> float:
	var best: = 0.0
	var inv: = n.global_transform.affine_inverse()
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi: = c as MeshInstance3D
		if mi.mesh == null:
			continue
		var ab: = mi.get_aabb()
		var xf: = inv * mi.global_transform
		for i in 8:
			best = maxf(best, (xf * ab.get_endpoint(i)).length())
	return best if best > 0.0 else 1.2




func _gang_at(z: float, y: float) -> Vector3:
	var p: = vehicle.global_transform * Vector3(0.0, 0.0, z)
	p.y = y
	return p



func _begin_walk_in(s: Soldier) -> void :
	var waiting: = 0
	for o in _walk_in:
		if float(_walk_in[o][3]) == 0.0 and (_walk_in[o][2] as PackedVector3Array).is_empty():
			waiting += 1
	var turn: = maxf(_now(), _in_last + (CLIMB_GAP if bool(gangway().get("climb", false)) else IN_GAP))
	_in_last = turn
	_walk_in[s] = [turn, waiting, PackedVector3Array(), 0.0]
	_moving[s] = [Move.IN, 0.0, 1.0, s.global_position, door_point()]
	s.set_bay_hidden(false)



func _tick_walk_in(s: Soldier, delta: float) -> bool:
	var w: Array = _walk_in[s]
	var g: = gangway()
	var xf: = vehicle.global_transform
	var path: PackedVector3Array = w[2]
	var stride: = WALK_IN_SPEED * delta
	var along: float = float(w[3]) + stride
	if path.is_empty():
		var foot: = _gang_at(float(g["foot"]), 0.0)


		if not _after.has(s) and Vector2(foot.x - s.global_position.x, 
				foot.z - s.global_position.z).length() > WALK_IN_MAX + 3.0 and not _doors_holding():
			release_now(s)
			return false
		if float(w[3]) == 0.0:



			var spot: = _gang_at(float(g["foot"]) + 0.45 + QUEUE_GAP * float(w[1]), 0.0)
			var across: = xf.basis.x
			across.y = 0.0
			if int(w[1]) > 0 and across.length_squared() > 0.01:
				spot += across.normalized() * (0.45 if int(w[1]) % 2 == 1 else -0.45)
			_walk_toward(s, spot, WALK_IN_SPEED, delta)
			if door < DOOR_CLEAR or _now() < float(w[0]):
				var inward: = xf * Vector3(0.0, 0.0, float(g["plane"])) - s.global_position
				inward.y = 0.0
				if s.global_position.distance_to(spot) < 0.3 and inward.length_squared() > 0.01:
					s.face(inward.normalized(), true)
				return false
			w[3] = -1.0



		var left: = Vector2(foot.x - s.global_position.x, foot.z - s.global_position.z).length()
		if left > maxf(stride + 0.02, AT_FOOT):
			_walk_toward(s, foot, WALK_IN_SPEED, delta)
			return false

		if bool(g.get("climb", false)):
			var tc: = _climb_clip()
			var aft: = xf.basis.z
			s.face(Vector3( - aft.x, 0.0, - aft.z), true)
			s.drive_carried(Vector3.ZERO)
			_walk_in.erase(s)
			_moving[s] = [Move.DOOR_UP, 0.0, _ride_time(tc, CLIMB_TIME) * 1.25 / DOOR_UP_CLIMB, 
				s.global_position, _gang_at(float(g["plane"]), float(g["sill"])), tc]
			s.ride_pose = Soldier.Ride.NONE
			return false


		path.append(Vector3(0.0, 0.0, float(g["foot"])))
		if bool(g["ramp"]):
			path.append(Vector3(0.0, float(g["sill"]), float(g["plane"])))
		else:

			path.append(Vector3(0.0, 0.0, float(g["plane"]) + 0.55))
			path.append(Vector3(0.0, float(g["sill"]), float(g["plane"])))
		path.append(Vector3(0.0, float(g["floor"]), float(g["deep"])))
		w[2] = path

		along = maxf(stride - left, 0.0)
	w[3] = along
	var at: = _along(path, along)
	_step_to(s, xf * at, xf * _along(path, along + 0.25), WALK_IN_SPEED)
	s.carried_crouch = _stoop_at(at.z, g)

	s.set_bay_hidden(at.z <= float(g["hide"]))
	var done: = along >= _length(path)
	if done:
		s.carried_crouch = -1.0
		s.crouch_target = 0.0
	return done



func _begin_walk_out(s: Soldier, to: Vector3) -> void :
	var g: = gangway()


	var path: = PackedVector3Array()
	path.append(Vector3(0.0, float(g["floor"]), float(g["deep"])))
	path.append(Vector3(0.0, float(g["sill"]), float(g["plane"])))
	if bool(g["ramp"]):
		path.append(Vector3(0.0, 0.0, float(g["foot"])))
	elif not bool(g.get("climb", false)):
		path.append(Vector3(0.0, 0.0, float(g["plane"]) + 0.55))
	_walk_out[s] = [path, 0.0, maxf(_exit_walk, WALK_IN_SPEED), _on_ground(to), 
		PackedVector3Array()]
	_moving[s] = [Move.OUT, 0.0, 1.0, Vector3.INF, to]
	s.global_position = _gang_at(float(g["deep"]), float(g["floor"]))
	s.set_bay_hidden(true)

	s.crouch_amount = float(g["stoop"])
	s.carried_crouch = float(g["stoop"])



func _tick_walk_out(s: Soldier, delta: float) -> bool:
	var w: Array = _walk_out[s]
	var g: = gangway()
	var path: PackedVector3Array = w[0]
	var speed: = float(w[2])
	var along: float = float(w[1]) + speed * delta
	w[1] = along
	var aboard: = _length(path)
	if along < aboard:

		var xf: = vehicle.global_transform
		var at: = _along(path, along)
		_step_to(s, xf * at, xf * _along(path, along + 0.25), speed)
		s.carried_crouch = _stoop_at(at.z, g)
		s.set_bay_hidden(at.z <= float(g["hide"]))
		return false

	if bool(g.get("climb", false)):
		_jump_off_lip(s)
		return false




	var ground: PackedVector3Array = w[4]
	if ground.is_empty():
		ground = _ground_out(path, w[3], g)
		w[4] = ground
	var on: = along - aboard
	_step_to(s, _along(ground, on), _along(ground, on + 0.25), speed)
	s.carried_crouch = 0.0
	s.set_bay_hidden(false)
	var done: = on >= _length(ground)
	if done:
		s.carried_crouch = -1.0
		s.crouch_target = 0.0
	return done





func _jump_off_lip(s: Soldier) -> void :
	var g: = gangway()
	var xf: = vehicle.global_transform
	var lip: = _gang_at(float(g["plane"]), float(g["sill"]))
	var aft: = Vector3(xf.basis.z.x, 0.0, xf.basis.z.z).normalized()
	var k: = float(_tail_outs % 3) - 1.0
	var rank: = float((_tail_outs / 3) % 2)
	_tail_outs += 1
	var land: = _on_ground(lip + aft * (TAIL_LAND + rank * 0.9) + xf.basis.x * (k * 0.7))
	_walk_out.erase(s)
	s.global_position = lip
	s.set_bay_hidden(false)
	s.carried_crouch = -1.0
	s.crouch_target = 0.0
	s.drive_carried(Vector3.ZERO)
	s.face(aft, true)


	var drop: = Soldier.ride_clips().get(DOOR_STEPS[_tail_outs % DOOR_STEPS.size()], null) as RideAnim.Clip\
	if take_enabled else null
	_moving[s] = [Move.JUMP, 0.0, _ride_time(drop, JUMP_TIME), lip, land, drop]
	s.ride_pose = Soldier.Ride.NONE





func _ground_out(path: PackedVector3Array, to: Vector3, g: Dictionary) -> PackedVector3Array:
	var last: = path[path.size() - 1]
	var down: = _on_ground(vehicle.global_transform * Vector3(last.x, 0.0, last.z))
	var out: = PackedVector3Array([down])
	if float(g["foot"]) > last.z + 0.1:
		out.append(_on_ground(_gang_at(float(g["foot"]), 0.0)))
	out.append(_on_ground(to))
	return out




func _step_to(s: Soldier, p: Vector3, ahead: Vector3, speed: float) -> void :
	var dir: = ahead - p
	dir.y = 0.0
	s.global_position = p
	if dir.length_squared() > 0.0001:
		s.face(dir.normalized(), true)
		s.drive_carried(dir.normalized() * speed)





static func _stoop_at(z: float, g: Dictionary) -> float:
	var plane: = float(g["plane"])
	var u: = clampf((plane + STOOP_FROM - z) / maxf(STOOP_FROM - STOOP_FULL, 0.01), 0.0, 1.0)
	return float(g["stoop"]) * u * u * (3.0 - 2.0 * u)





func _on_ground(p: Vector3) -> Vector3:
	return Terraces.ground_on(p, vehicle.global_position)



func _walk_toward(s: Soldier, to: Vector3, speed: float, delta: float) -> void :
	var d: = to - s.global_position
	d.y = 0.0
	var dist: = d.length()
	if dist < 0.05:
		s.drive_carried(Vector3.ZERO)
		s.global_position.y = Terraces.y_at(s.global_position)
		return
	var step: = minf(speed * delta, dist)
	var v: = d / dist
	s.global_position += v * step
	s.global_position.y = Terraces.y_at(s.global_position)
	s.face(v, true)
	s.drive_carried(v * (step / maxf(delta, 0.0001)))


static func _length(path: PackedVector3Array) -> float:
	var n: = 0.0
	for i in range(1, path.size()):
		n += path[i - 1].distance_to(path[i])
	return n



static func _along(path: PackedVector3Array, d: float) -> Vector3:
	if path.is_empty():
		return Vector3.ZERO
	var left: = maxf(d, 0.0)
	for i in range(1, path.size()):
		var seg: = path[i - 1].distance_to(path[i])
		if left <= seg and seg > 0.0:
			return path[i - 1].lerp(path[i], left / seg)
		left -= seg
	return path[path.size() - 1]






func _hold_riders() -> void :
	var slots: = _top_slots()
	for i in on_top.size():
		var s: Soldier = on_top[i]
		if not is_instance_valid(s) or s.dead:
			continue
		if _moving.has(s):
			continue
		s.global_position = slots[i % maxi(slots.size(), 1)]



		s.ride_pose = _seat_pose(s)


		if s.firing_rpg:
			s.ride_pose = Soldier.Ride.KNEEL
			continue










		if s.aiming:
			continue
		var out: = _seat_face(s)
		if out.length_squared() < 0.001:
			out = s.global_position - vehicle.global_position
			out.y = 0.0
		if out.length_squared() > 0.01:
			s.face(out.normalized())
	for s in inside:
		if is_instance_valid(s) and not _moving.has(s):
			s.global_position = vehicle.global_position

	for s in crew_men:
		if is_instance_valid(s) and not _moving.has(s):
			s.global_position = vehicle.global_position












func _check_casualties() -> void :
	for s in on_top.duplicate():
		if not is_instance_valid(s):
			on_top.erase(s)
			continue
		if _moving.has(s):
			continue
		if s.dead or s.downed:
			_start_death_fall(s)













func _start_death_fall(s: Soldier) -> void :
	var from: Vector3 = s.global_position
	var out: = _seat_face(s)
	if out.length_squared() < 0.001:
		out = from - vehicle.global_position
		out.y = 0.0
	if out.length_squared() < 0.04:
		out = vehicle.global_transform.basis.x
	out = out.normalized()


	var rise: = DEATH_RISE
	if OPEN_LORRY.is_open(vehicle):
		out = - out
		rise = OPEN_LORRY.FALL_RISE
	on_top.erase(s)
	_aim_t.erase(s)
	s.stop_aiming()

	s.face(out)
	var to: Vector3 = _on_ground(vehicle.global_position + out\
	* (Vehicle.HULL[vehicle.kind].x * 0.5 + DEATH_CLEAR))


	if OPEN_LORRY.is_open(vehicle):
		var fl: Array = OPEN_LORRY.fall(vehicle, s, out)
		to = _on_ground(fl[0])
		rise = float(fl[1])
	s.ride_pose = Soldier.Ride.NONE
	_moving[s] = [Move.FALL, 0.0, DEATH_TIME, from, to, null, out, rise]



	var air: = DEATH_TIME * DEATH_GROUND
	var h: = maxf(from.y - to.y, 0.0)
	var av: = _death_lift(h, rise)
	var across: = to - from
	across.y = 0.0
	s.thrown_off_hull(across / air + Vector3.UP * (av / air), 2.0 * (av + h) / (air * air))




static func _death_lift(h: float, rise: = DEATH_RISE) -> float:
	return 2.0 * rise + 2.0 * sqrt(rise * rise + rise * h)





















func _tick_rider_fire(delta: float) -> void :
	if on_top.is_empty() or vehicle == null or vehicle.dead or game == null:
		return

	if OPEN_LORRY.is_open(vehicle):
		return
	for s in on_top:
		if not is_instance_valid(s) or s.dead or s.downed or _moving.has(s):
			continue


		if s.manpads != null and DECK_MOUNT.manpads_tick(s, vehicle, delta):
			s.stop_aiming()
			continue

		if s.firing_rpg:
			continue
		var e: Array = _aim_t.get(s, [0.0, null, 0.0])
		e[0] = float(e[0]) - delta
		if e[0] <= 0.0:
			e[0] = LOOK_INTERVAL

			if ROOF_ROCKETS.try_fire(s, vehicle, game):
				e[1] = null
				_aim_t[s] = e
				s.stop_aiming()
				continue
			var found: = _rider_target(s)
			if found != null:
				e[1] = found
				e[2] = TARGET_HOLD
		e[2] = float(e[2]) - delta
		_aim_t[s] = e
		var target = e[1]
		if target == null or not is_instance_valid(target) or target.dead\
		or float(e[2]) <= 0.0:
			e[1] = null
			s.stop_aiming()
			continue
		var at: Vector3 = target.chest_position()



		var face: = at - s.global_position
		face.y = 0.0


		var seat: = _seat_row(s)
		if seat.has("turn") and face.length_squared() > 0.01:
			var rest: = _seat_face(s)
			var lim: float = seat["turn"]
			var off: = clampf(rest.signed_angle_to(face.normalized(), Vector3.UP), - lim, lim)
			face = rest.rotated(Vector3.UP, off)
		if face.length_squared() > 0.01:
			s.face(face.normalized())
		s.aim(at, delta)
		if s.can_fire() and s.aiming:






			s.fire_at(at, RIDER_SPREAD)
		elif s.needs_reload():
			s.start_reload()



func _rider_target(s: Soldier) -> Soldier:
	var best: Soldier = null
	var best_d: = FIRE_RANGE * FIRE_RANGE
	var pool: Array = game.soldiers
	if game.has_method("near"):
		var got: Array = game.near(s.global_position, FIRE_RANGE)
		if not got.is_empty():
			pool = got
	for other: Soldier in pool:


		if other.team == s.team or other.dead or other.downed or other.surrendered\
		or other.stowed() or other.below:
			continue
		if not other.visible:
			continue
		var d: float = s.global_position.distance_squared_to(other.global_position)
		if d >= best_d:
			continue
		if not _in_arc(s, other.global_position):
			continue
		if not _rider_can_see(s, other):
			continue
		best_d = d
		best = other
	return best





func _rider_can_see(s: Soldier, other: Soldier) -> bool:
	var from: = s.chest_position()
	var to: = other.chest_position()
	var space: = s.get_world_3d().direct_space_state
	var ex: Array[RID] = [s.get_rid(), other.get_rid()]
	if vehicle != null:
		ex.append(vehicle.get_rid())
	var q: = PhysicsRayQueryParameters3D.create(from, to, Soldier.LAYER_WORLD, ex)
	q.collide_with_areas = false
	return space.intersect_ray(q).is_empty()






















func throw_riders(from: = Vector3.INF) -> void :
	release_claims()
	var centre: Vector3 = vehicle.global_position if vehicle != null else from
	for s in on_top.duplicate():
		if not is_instance_valid(s) or s.dead:
			continue
		on_top.erase(s)
		_moving.erase(s)
		_aim_t.erase(s)

		var out: Vector3 = s.global_position - centre
		out.y = 0.0
		if out.length_squared() < 0.04:
			out = - vehicle.global_transform.basis.z
		_release_body(s, out.normalized())





		var dmg: = RIDE_KILL_DAMAGE
		var spared: = false
		if dmg >= s.hp and ( not Soldier.spare_once_on or s.hp > Soldier.BLAST_SPARED_HP + 0.5)\
		and randf() < Soldier.BLAST_SURVIVAL:
			dmg = maxf(s.hp - Soldier.BLAST_SPARED_HP, 0.0)
			spared = true
		s.take_damage(dmg, null)



		s.knock_back(centre, RIDE_KILL_THROW, spared)





func on_hull_killed(from: = Vector3.INF) -> void :




	if vehicle != null and vehicle.heli != null and vehicle.heli.airborne():
		release_claims()
		_climb_open = false
		return
	if inside_capacity() > 0:
		bail_out(from)
	else:
		throw_riders(from)












static var lost: = 0


func lost_with_hull(centre: Vector3) -> void :
	var all: Array[Soldier] = []
	all.append_array(inside)
	all.append_array(on_top)
	release_claims()
	inside.clear()
	on_top.clear()
	for s: Soldier in all:
		if not is_instance_valid(s) or s.dead:
			continue
		_moving.erase(s)
		var a: = randf() * TAU
		var p: = centre + Vector3(cos(a), 0.0, sin(a)) * randf_range(2.0, 4.0)
		p.y = maxf(centre.y, 0.0)
		s.global_position = p
		var out: Vector3 = p - centre
		out.y = 0.0
		_release_body(s, out.normalized() if out.length_squared() > 0.01 else Vector3.FORWARD)
		s.take_damage(s.hp + 500.0, null)

		if is_instance_valid(s) and not s.dead:
			s._die()
	lost += all.size()


func crash_out(centre: Vector3) -> void :
	release_claims()
	var all: Array[Soldier] = []
	all.append_array(inside)
	for s in _ropers.keys():
		all.append(s)
	for s in _climbers.keys():
		all.append(s)
	inside.clear()
	_ropers.clear()
	_climbers.clear()
	_rope_queue.clear()
	_rope_up = false
	_climb_open = false
	if _rope != null:
		_rope.release()
	for s: Soldier in all:
		if not is_instance_valid(s) or s.dead:
			continue
		_moving.erase(s)
		if s.global_position.distance_to(centre) < 1.5:
			var a: = randf() * TAU
			s.global_position = centre + Vector3(cos(a), 0.0, sin(a)) * randf_range(2.0, 4.5)
		var out: Vector3 = s.global_position - centre
		out.y = 0.0
		if out.length_squared() < 0.04:
			out = - vehicle.global_transform.basis.z
		s.global_position.y = maxf(centre.y, 0.0)
		_release_body(s, out.normalized())
		var dmg: = RIDE_KILL_DAMAGE
		var spared: = false
		if dmg >= s.hp and ( not Soldier.spare_once_on or s.hp > Soldier.BLAST_SPARED_HP + 0.5)\
		and randf() < Soldier.BLAST_SURVIVAL:
			dmg = maxf(s.hp - Soldier.BLAST_SPARED_HP, 0.0)
			spared = true
		s.take_damage(dmg, null)
		s.knock_back(centre, RIDE_KILL_THROW, spared)








func _tick_pickup() -> void :
	if not _pickup_dirty:
		return
	_pickup_dirty = false
	if vehicle == null or vehicle.heli == null:
		return
	var sum: = Vector3.ZERO
	var n: = 0
	var walk: = false
	for s in claimed:
		if is_instance_valid(s) and not s.dead:
			sum += s.global_position
			n += 1


			if (claimed[s] as Array).size() > 2 and bool(claimed[s][2]):
				walk = true
	if n == 0:
		return
	var at: = sum / float(n)
	vehicle.heli.collect(Vector3(at.x, 0.0, at.z), walk)



func rope_active() -> bool:
	return _rope != null



func on_ropes() -> int:
	return _ropers.size() + _climbers.size()









var net_ropes: = 0


func rope_wire() -> int:
	if _rope == null:
		return 0
	match _rope.state:
		FastRope.RopeState.HANGING:
			return 1
		FastRope.RopeState.RETRACTING:
			return 2
	return 3


func net_rope_tick(delta: float) -> void :
	if _rope == null:


		if net_ropes != 1 and net_ropes != 2:
			return
		var deck: = - INF
		for d: Vector3 in _rope_doors():
			deck = maxf(deck, vehicle.heli._ground_under(vehicle.global_transform * d))
		_deploy_ropes(deck)
		_rope_up = net_ropes == 2
	if net_ropes == 2:
		_rope.retract()
	elif net_ropes != 1:
		_rope.release()
	_rope.tick(delta)
	if _rope.settled():
		_rope.queue_free()
		_rope = null





var _doors_of: Array[Vector3] = []


func _rope_doors() -> Array[Vector3]:
	if _doors_of.is_empty() and vehicle != null:
		_doors_of = Helicopter.airframe().rope_doors(vehicle.kind)
		if _doors_of.is_empty():
			_doors_of = Helicopter.ROPE_DOORS.duplicate()
	return _doors_of







func begin_rope(toward: = Vector3.INF) -> bool:
	if vehicle == null or vehicle.heli == null or _rope != null:
		return false
	if inside.is_empty():
		vehicle.heli.rope_finished()
		return true
	_rope_up = false
	_rope_chaos = vehicle.dead
	if _rope_chaos:


		_bail_from = vehicle.global_position
		_fate.clear()
		for s in inside:
			_fate[s] = Fate.STUMBLE
	var bearing: = Vector3.ZERO
	if toward != Vector3.INF:
		bearing = toward - vehicle.global_position
		bearing.y = 0.0
	_debus_face = bearing.normalized() if bearing.length_squared() > 0.5\
	else Vector3.ZERO
	_deploy_ropes()
	_rope_queue.clear()
	for s in inside:
		_rope_queue.append(s)
	_ropers.clear()
	_rope_t = ROPE_DROP_T * (CHAOS_HASTE if _rope_chaos else 1.0)
	_rope_next.resize(_rope.count())
	for i in _rope.count():



		_rope_next[i] = (ROPE_STAGGER * float(i) + randf() * ROPE_JITTER)\
		* (CHAOS_HASTE if _rope_chaos else 1.0)
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, vehicle.global_position, Game.Sfx.RESUPPLY, false, -6.0)
	return true




func _deploy_ropes(deck: = INF) -> void :
	_rope = FastRope.new()
	_rope.name = "Ropes"




	vehicle.add_child(_rope)
	var doors: Array[Vector3] = _rope_doors()


	if deck == INF:
		deck = vehicle.heli.rope_deck()
	var top_y: float = (vehicle.global_transform * doors[0]).y
	_rope.deploy(vehicle, doors, top_y - deck + ROPE_SLACK, 
		Callable(vehicle.heli, "_ground_under"))









func begin_pickup() -> bool:
	if vehicle == null or vehicle.heli == null:
		return false
	if _rope != null:
		return false
	_deploy_ropes()
	_rope_up = true
	_climb_open = true
	_rope_chaos = false
	_climbers.clear()
	_rope_t = ROPE_DROP_T
	_ropes_out_at = _now()

	var now: = _now()
	for s in claimed:
		claimed[s][1] = now
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, vehicle.global_position, Game.Sfx.RESUPPLY, false, -6.0)
	return true





func close_pickup() -> void :
	_climb_open = false
	release_claims()



func climbing() -> int:
	return _climbers.size()





func _rope_index(s: Soldier) -> int:
	if _rope_of.has(s):
		return int(_rope_of[s])
	var used: = PackedInt32Array([0, 0, 0, 0])
	for w in _rope_of:
		used[int(_rope_of[w])] += 1
	for c in _climbers:
		used[int((_climbers[c] as Array)[0])] += 1
	var best: = 0
	var best_d: = INF
	for i in ROPES:
		var d: float = used[i] * 1000.0\
		+ s.global_position.distance_to(_rope_foot(i))
		if d < best_d:
			best_d = d
			best = i
	_rope_of[s] = best
	return best




func _rope_foot(i: int) -> Vector3:
	var heli: Helicopter = vehicle.heli
	if _rope != null and _rope_up and i < _rope.count():
		var p: Vector3 = _rope.point_at(i, _climb_start(i))
		return Vector3(p.x, _rope.ground_under(i), p.z)
	var doors: = _rope_doors()
	var d: Vector3 = doors[i % doors.size()]
	var spot: Vector3 = heli.pickup_spot()
	var at: Vector3 = spot + Basis(Vector3.UP, heli.pickup_yaw()) * Vector3(d.x, 0.0, d.z)
	return Vector3(at.x, heli.deck_at(at), at.z)




func _climb_start(i: int) -> float:
	var top: Vector3 = vehicle.global_transform * _rope_doors()[i]
	return clampf(top.y - _rope.ground_under(i) - 0.15, CLIMB_TOP + 0.5, 
		_rope.length - 0.05)




func _arrive_rope(s: Soldier) -> void :
	var i: = _rope_index(s)
	var foot: = _rope_foot(i)
	if Vector2(s.global_position.x - foot.x, 
			s.global_position.z - foot.z).length() > CLIMB_REACH:
		if _board_stale(s, foot):
			_send_board(s, foot)
		return
	if not _rope_up or not _climb_open or _rope == null\
	or not _rope.attached() or _rope_t > 0.0 or vehicle.dead:
		return




	var start: = _climb_start(i)
	var on_it: = 0
	for c in _climbers:
		var r: Array = _climbers[c]
		if int(r[0]) != i:
			continue
		on_it += 1
		if float(r[1]) > start - CLIMB_FOLLOW:
			return
	if on_it >= CLIMB_PER_ROPE:
		return
	_start_climber(s, i)





func _start_climber(s: Soldier, i: int) -> void :
	claimed.erase(s)
	_rope_of.erase(s)
	s.carrier = vehicle
	s.on_hull = true
	_take_body(s, true)
	s.set_bay_hidden(false)
	s.ride_pose = Soldier.Ride.ROPE
	_climbers[s] = [i, _climb_start(i), s.global_position, 0.0, 
		randf() * TAU, randf_range(0.88, 1.12)]
	if game != null:
		game.men_lifted += 1


func _tick_climb(delta: float) -> void :
	for s in _climbers.keys():
		if not is_instance_valid(s):
			_climbers.erase(s)
			continue
		var r: Array = _climbers[s]
		var i: int = r[0]
		if s.dead or s.downed:


			_climbers.erase(s)
			_start_death_fall(s)
			continue


		if not vehicle.dead:
			r[4] = float(r[4]) + delta * CLIMB_PULL_HZ * TAU
			var pull: = 0.35 + 1.3 * maxf(sin(float(r[4])), 0.0)
			r[1] = float(r[1]) - CLIMB_SPEED * float(r[5]) * pull * delta
		r[3] = float(r[3]) + delta
		var p: Vector3 = _rope.point_at(i, float(r[1]))
		var b: = clampf(float(r[3]) / CLIMB_BLEND, 0.0, 1.0)
		if b < 1.0:
			p = (r[2] as Vector3).lerp(p, b * b * (3.0 - 2.0 * b))
		s.global_position = p
		s.drive_carried(Vector3.ZERO)
		s.ride_pose = Soldier.Ride.ROPE
		var face: = _rope_face(i)
		if face.length_squared() > 0.001:
			s.face(face)
		if float(r[1]) <= CLIMB_TOP:
			_climb_in(s)
	if vehicle.dead:
		return


	if _climbers.is_empty() and ( not _climb_open or claimed.is_empty()):
		_climb_open = false
		_rope.retract()
		vehicle.heli.pickup_finished()




func _climb_in(s: Soldier) -> void :
	_climbers.erase(s)
	s.on_hull = false
	s.collision_layer = 0
	s.set_bay_hidden(true)
	s.ride_pose = Soldier.Ride.NONE
	s.ride_clip = null
	s.ride_weight = 0.0
	s.global_position = vehicle.global_position
	inside.append(s)


func _tick_rope(delta: float) -> void :
	if _rope == null:
		return
	_rope.tick(delta)
	if _rope.settled():
		_rope.queue_free()
		_rope = null
		_rope_up = false
		return
	if not _rope.attached():


		return
	_rope_t -= delta
	if _rope_up:
		_tick_climb(delta)
		return
	if _rope_t > 0.0:
		return



	for i in _rope.count():
		if _rope_queue.is_empty() or (vehicle.dead and not _rope_chaos):




			break
		_rope_next[i] -= delta
		if _rope_next[i] > 0.0:
			continue
		var busy: = false
		for s in _ropers:
			if int((_ropers[s] as Array)[0]) == i:
				busy = true
				break
		if busy:
			continue
		var nxt: Soldier = _rope_queue.pop_front()
		if not is_instance_valid(nxt) or nxt.dead:
			continue
		_start_roper(nxt, i)

	for s in _ropers.keys():
		if not is_instance_valid(s):
			_ropers.erase(s)
			continue
		var r: Array = _ropers[s]
		var i: int = r[0]
		if s.dead or s.downed:

			_ropers.erase(s)
			s.on_hull = true
			_start_death_fall(s)
			continue
		var top_speed: = ROPE_SPEED * (1.3 if _rope_chaos else 1.0)
		var v: float = minf(float(r[2]) + ROPE_ACCEL * delta, top_speed)
		var at: float = float(r[1]) + v * delta
		r[1] = at
		r[2] = v
		var feet: Vector3 = _rope.point_at(i, at)
		var deck: float = _rope.ground_under(i)
		s.global_position = feet
		s.drive_carried(Vector3.ZERO)
		s.ride_pose = Soldier.Ride.ROPE
		var face: = _rope_face(i)
		if face.length_squared() > 0.001:
			s.face(face)
		if at >= _rope.length - 0.05 and feet.y > deck + 0.6:



			_ropers.erase(s)
			var to: = Vector3(feet.x, deck, feet.z)
			var h: = feet.y - deck
			var drop: = _deal_drop()
			_moving[s] = [Move.JUMP, 0.0, maxf(_ride_time(drop, JUMP_TIME), 
				sqrt(2.0 * h / 9.8) * 1.15), feet, to, drop]
			s.ride_pose = Soldier.Ride.NONE
			continue
		if feet.y <= deck + 0.16 or at >= _rope.length - 0.05:
			_ropers.erase(s)
			s.global_position.y = deck
			_land(s, false, deck)


			s.stagger_t = maxf(s.stagger_t, Soldier.STAGGER_TIME * 0.2)
			s.stagger = 1.0
	if _rope_queue.is_empty() and _ropers.is_empty():
		_rope.release()
		vehicle.heli.rope_finished()



func _start_roper(s: Soldier, i: int) -> void :
	inside.erase(s)
	_moving.erase(s)



	s.on_hull = true
	s.set_bay_hidden(false)
	s.collision_layer = Soldier.LAYER_SOLDIER
	s.collision_mask = 0
	s.ride_pose = Soldier.Ride.ROPE
	s.global_position = _rope.point_at(i, ROPE_START)
	var face: = _rope_face(i)
	if face.length_squared() > 0.001:
		s.face(face)
	_ropers[s] = [i, ROPE_START, 0.0]




func _rope_face(i: int) -> Vector3:
	var doors: = _rope_doors()
	if vehicle == null or i >= doors.size():
		return Vector3.ZERO
	var d: Vector3 = doors[i]
	var side: Vector3 = vehicle.global_transform.basis.x * ( - signf(d.x))
	side.y = 0.0
	return side.normalized() if side.length_squared() > 0.001 else Vector3.ZERO

















func _build_doors() -> void :



	if vehicle == null or inside_capacity() <= 0:
		return






	if Vehicle.ROLE[vehicle.kind] == Vehicle.Kind.HIND:
		return


	if _tailgate():
		return







	if vehicle.kind == Vehicle.Kind.BRADLEY or vehicle.kind == Vehicle.Kind.APC\
	or vehicle.kind == Vehicle.Kind.STRYKER:
		var model: = vehicle.get_node_or_null("Model")
		var ramp: = model.find_child("Ramp", true, false) as Node3D\
		if model != null else null
		if ramp != null:
			_leaves.append(ramp)
			_ramp = true
			_ramp_angle = RAMP_ANGLE_M113 if vehicle.kind == Vehicle.Kind.APC\
			else (RAMP_ANGLE_STRYKER if vehicle.kind == Vehicle.Kind.STRYKER else RAMP_ANGLE)
		return

	if MRAP.SEATS.has(vehicle.kind):
		var model_m: = vehicle.get_node_or_null("Model")
		var leaf_m: = model_m.find_child("Door", true, false) as Node3D if model_m != null else null
		if leaf_m != null:
			_leaves.append(leaf_m)
			_door_slow = MRAP.DOOR_SLOW
			var lean: float = float(MRAP.DOOR_LEAN.get(vehicle.kind, 0.0))
			_door_tilt = Basis(Vector3.RIGHT, lean) if lean != 0.0 else Basis.IDENTITY
			return





	if vehicle.kind == Vehicle.Kind.MTLB or vehicle.kind == Vehicle.Kind.BMP or vehicle.kind == Vehicle.Kind.BTR:
		var model: = vehicle.get_node_or_null("Model")
		if model != null:
			for nm in ["DoorL", "DoorR"]:
				var leaf: = model.find_child(nm, true, false) as Node3D
				if leaf != null:
					_leaves.append(leaf)
		if _leaves.size() == 2:
			if vehicle.kind == Vehicle.Kind.BTR:
				var lean: = Vector3(sin(BTR_DOOR_LEAN), cos(BTR_DOOR_LEAN), 0.0)
				_leaf_axis = [lean, Vector3( - lean.x, lean.y, 0.0)]
				_leaf_swing = [ - BTR_DOOR_OPEN, BTR_DOOR_OPEN]
			return
		_leaves.clear()
	var box: Vector3 = Vehicle.HULL[vehicle.kind]
	var w: = box.x * 0.25
	var h: = box.y * 0.34
	var mat: = StandardMaterial3D.new()







	mat.albedo_color = DOOR_PAINT.get(vehicle.kind, Color(0.156, 0.212, 0.148))
	mat.roughness = 0.74
	mat.metallic = 0.24

	for i in 2:
		var side: = -1.0 if i == 0 else 1.0
		var pivot: = Node3D.new()
		pivot.name = "DoorHinge%d" % i







		pivot.position = Vector3(side * w, box.y * 0.56, box.z * 0.5 + 0.03)
		add_child(pivot)
		var mi: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(w, h, 0.06)
		mi.mesh = bm


		mi.position = Vector3( - side * w * 0.5, 0.0, 0.0)
		mi.material_override = mat
		pivot.add_child(mi)
		_leaves.append(pivot)
