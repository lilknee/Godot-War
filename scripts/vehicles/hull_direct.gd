class_name HullDirect
extends RefCounted













const DISCHARGERS: = preload("res://scripts/vehicles/smoke_dischargers.gd")

static var on: bool = not UserArgs.args.has("--nohulldirect")


const PARK_R: = 1.6

const ARRIVE: = 1.0
const TRIES: = 3
const RETRY_S: = 2.0
const SMOKES: = 3
const SMOKE_GAP: = 6.0

const SMALL_RANGE: = 90.0
const IFV_EVERY: = 0.35
const MG_EVERY: = 0.12
const MG_HEIGHT: = 2.3


static var shells: = 0

static var spend_on: = not UserArgs.args.has("--oldshellfree")





static var gunner_on: = not UserArgs.args.has("--oldshellgunner")
static var pops: = 0

var v = null
var spot: = Vector3.INF
var shell_at: = Vector3.INF
var smokes: = SMOKES
var _smoke_t: = - INF
var _retry: = 0.0
var _tries: = 0
var _parking: = false
var _mg_t: = 0.0












static var tools_by_hull: bool = not UserArgs.args.has("--oldhulltools")


static func can_shell(h) -> bool:
	if h == null or not is_instance_valid(h):
		return false
	if not tools_by_hull:
		return true
	return h.is_tank() or h.is_ifv() or (h._mg != null and h.aad == null)


static func has_smoke(h) -> bool:
	if h == null or not is_instance_valid(h):
		return false
	if not tools_by_hull:
		return true
	var role: int = Vehicle.ROLE[h.kind]
	return role == Vehicle.Kind.TANK or role == Vehicle.Kind.APC or DISCHARGERS.POINTS.has(h.kind)



static func can(h) -> bool:
	return on and h != null and is_instance_valid(h) and not h.dead and h.heli == null and h.launcher == null


static func hulls_of(list: Array) -> Array:
	return list.filter( func(h): return can(h))



static func set_on(h, turn_on: bool) -> void :
	if h == null or not is_instance_valid(h):
		return
	if not turn_on:
		h.hull_direct = null
		h._forced_aim = Vector3.INF
		return
	if not can(h) or h.hull_direct != null:
		return
	var d: = HullDirect.new()
	d.v = h
	d.spot = h.global_position

	if not has_smoke(h):
		d.smokes = 0
	h.hull_direct = d



func ordered(at: Vector3) -> void :
	if not _parking:
		spot = at
		_tries = 0



func tick(delta: float) -> void :
	if shell_at != Vector3.INF and not v.is_tank():
		_small_guns(delta)


	if v.way_back != null:
		return
	if spot == Vector3.INF:
		return
	_retry -= delta
	if _retry > 0.0 or absf(v._speed) > 0.15 or v.tracks_dead:
		return
	_retry = RETRY_S
	var off: = Vector2(v.global_position.x - spot.x, v.global_position.z - spot.z).length()

	if off > PARK_R * 3.0:
		_tries = 0
	if off > PARK_R and _tries < TRIES:
		_tries += 1
		_parking = true
		v.order_to(spot)
		_parking = false
	elif off <= PARK_R:
		_tries = 0



func shell_aim(sight: Vector3) -> Vector3:
	if shell_at == Vector3.INF:
		return Vector3.INF
	var d: float = v.global_position.distance_to(shell_at)
	if d > v.weapon_range() or d < v._min_range():
		return Vector3.INF
	return shell_at



func _small_guns(delta: float) -> void :

	if not can_shell(v):
		shell_at = Vector3.INF
		return
	_mg_t -= delta
	if _mg_t > 0.0 or v.global_position.distance_to(shell_at) > SMALL_RANGE:
		return
	if not manned():
		return
	if v.is_ifv():
		_mg_t = IFV_EVERY
		v._ifv_fire(shell_at)
	else:
		_mg_t = MG_EVERY

		var from: Vector3 = v._mg_muzzle.global_position if v._mg_muzzle != null\
		else v.global_position + Vector3.UP * MG_HEIGHT





		var n: = 3
		if spend_on and v.hull_ammo != null:
			if v._mg_belt <= 0:
				v._mg_belt = v.hull_ammo.refill(int(v._mg_cap))
				if v._mg_belt <= 0:
					return
			n = mini(n, int(v._mg_belt))
			v._mg_belt -= n
			v._mg_rounds += n
		v._shoot_mg_at(from, shell_at, n)
	shells += 1




func manned() -> bool:
	if not gunner_on:
		return true
	if v.crew != null and not v.crew.can_shoot():
		return false
	if v.hatch != null and is_instance_valid(v.hatch):
		v.mg_wild = v.hatch.wild()
		if not v.hatch.may_fire():
			return false
	return true


func pop() -> bool:
	if smokes <= 0 or v.dead or DirectControl._now() - _smoke_t < SMOKE_GAP:
		return false
	if not has_smoke(v):
		return false
	var game = v.game
	var bearing: Vector3 = - v.global_transform.basis.z
	if v._turret != null:
		bearing = - v._turret.global_transform.basis.z
	var pts: Array = DISCHARGERS.wall(v.global_position, bearing)
	if pts.is_empty() or DISCHARGERS.fire(game, v, pts) == 0:
		return false
	smokes -= 1
	_smoke_t = DirectControl._now()
	pops += 1
	return true
