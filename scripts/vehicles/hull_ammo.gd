extends RefCounted






































static var on: bool = not UserArgs.args.has("--nohullammo")




const SHELLS: = {Vehicle.Kind.TANK: 24, Vehicle.Kind.LEOPARD: 24, Vehicle.Kind.T90: 24, Vehicle.Kind.BMP: 12, 
	Vehicle.Kind.T72: 24}


const BELTS: = {Vehicle.Kind.TANK: 4, Vehicle.Kind.LEOPARD: 4, Vehicle.Kind.T90: 4, Vehicle.Kind.T72: 4, 
	Vehicle.Kind.TECHNICAL: 2, Vehicle.Kind.KOZAK: 4, Vehicle.Kind.MAXXPRO: 4, Vehicle.Kind.BMP: 7, 
	Vehicle.Kind.BRADLEY: 9, Vehicle.Kind.STRYKER: 5, Vehicle.Kind.BTR: 5}
const MISSILES: = {Vehicle.Kind.BRADLEY: 4, Vehicle.Kind.BMP: 4}

const COST: = {Vehicle.Kind.TANK: 2.0, Vehicle.Kind.LEOPARD: 2.0, Vehicle.Kind.T90: 2.0, Vehicle.Kind.T72: 2.0, 
	Vehicle.Kind.APC: 1.0, Vehicle.Kind.TECHNICAL: 1.0, Vehicle.Kind.KOZAK: 1.0, 
	Vehicle.Kind.MAXXPRO: 1.0, Vehicle.Kind.BMP: 2.0, 
	Vehicle.Kind.BRADLEY: 2.0, Vehicle.Kind.STRYKER: 1.0, Vehicle.Kind.BTR: 1.0}
const TIME: = {Vehicle.Kind.TANK: 40.0, Vehicle.Kind.LEOPARD: 40.0, Vehicle.Kind.T90: 40.0, Vehicle.Kind.T72: 40.0, 
	Vehicle.Kind.APC: 24.0, Vehicle.Kind.TECHNICAL: 20.0, Vehicle.Kind.KOZAK: 22.0, 
	Vehicle.Kind.MAXXPRO: 22.0, Vehicle.Kind.BMP: 36.0, 
	Vehicle.Kind.BRADLEY: 36.0, Vehicle.Kind.STRYKER: 24.0, Vehicle.Kind.BTR: 24.0}

const TIME_MIN: = 4.0


const LOW: = 0.25

const BASE_NEAR: = 26.0
const TRUCK_NEAR: = 16.0

const SCAN: = 0.5



const TRIP_MAX: = 150.0
const WAIT_MAX: = 60.0
const COOL: = 30.0

const SAVE_BURST: = 0.5
const SAVE_GAP: = 1.6


const MAIN_SHARE: = 0.7
const TOW_SHARE: = 0.4



enum Phase{NONE, DRIVE, WAIT, LOAD}

var veh: Vehicle = null
var shells: = 0
var shells_max: = 0
var stow: = 0
var stow_max: = 0
var tows: = 0
var tows_max: = 0

var auto: = true
var save: = false
var phase: = Phase.NONE
var at: = 0
var why: = 0


var left: = 0.0
var full_t: = 0.0
var cost: = 0.0
var _src: Object = null
var _depot: = Vector3.INF
var _back_to: = Vector3.INF
var _depot_at: = 0
var _scan_t: = 0.0
var _near: Object = null
var _phase_t: = 0.0
var _cool_t: = 0.0


var net_dry: = false
var hold_until: = 0


var ordering: = false









static var old_held: = UserArgs.args.has("--oldrearmheld")
static var orders_let_go: = 0


var _attack_back = null



static func carries(v: Vehicle) -> bool:
	return on and v != null and v.heli == null and v.launcher == null\
	and BELTS.has(v.kind)


static func make(v: Vehicle) -> RefCounted:
	var h = load("res://scripts/vehicles/hull_ammo.gd").new()
	h.veh = v
	h.shells_max = int(SHELLS.get(v.kind, 0))
	h.stow_max = int(BELTS.get(v.kind, 0)) * belt_size(v.kind)
	h.tows_max = int(MISSILES.get(v.kind, 0))
	h.shells = h.shells_max
	h.stow = h.stow_max
	h.tows = h.tows_max
	return h



static func belt_size(kind: int) -> int:
	match kind:
		Vehicle.Kind.TECHNICAL:
			return Vehicle.TECH_MG_BELT
		Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO:
			return Vehicle.MRAP.GUN_BELT
		Vehicle.Kind.STRYKER, Vehicle.Kind.BTR:
			return int(Vehicle.APC_GUNS.SPEC[kind]["belt"])
		Vehicle.Kind.APC:
			return Vehicle.MG_BELT
		Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY:
			return Vehicle.IFV_MAG
	return Vehicle.COAX_BELT





func feed() -> int:
	return belt_size(veh.kind)


func can_main() -> bool:
	return shells > 0


func spent_main() -> void :
	shells = maxi(shells - 1, 0)





func may_main(forced: bool, worth_it: bool) -> bool:
	return shells > 0 and ( not save or forced or worth_it)



func refill(size: int) -> int:
	var n: = mini(size, stow)
	stow -= n
	return n


func can_tow() -> bool:
	return tows > 0


func spent_tow() -> void :
	tows = maxi(tows - 1, 0)



func burst(n: int) -> int:
	return maxi(int(round(float(n) * SAVE_BURST)), 2) if save else n


func gap(t: float) -> float:
	return t * SAVE_GAP if save else t






func main_frac() -> float:
	if shells_max > 0 and not veh.is_ifv():
		return float(shells) / float(shells_max)
	var size: = belt_size(veh.kind)
	return float(maxi(veh._mg_belt, 0) + stow) / float(maxi(size + stow_max, 1))


func low() -> bool:
	return main_frac() <= LOW



func dry() -> bool:
	if veh.net_puppet:
		return net_dry
	return shells <= 0 and stow <= 0 and veh._mg_belt <= 0 and tows <= 0



func missing() -> float:
	var size: = belt_size(veh.kind)
	var belt: = 1.0 - float(maxi(veh._mg_belt, 0) + stow) / float(maxi(size + stow_max, 1))

	if shells_max > 0 and tows_max > 0:
		return 0.5 * belt + 0.3 * (1.0 - float(shells) / float(shells_max))\
		+ 0.2 * (1.0 - float(tows) / float(tows_max))
	if shells_max > 0:
		return MAIN_SHARE * (1.0 - float(shells) / float(shells_max)) + (1.0 - MAIN_SHARE) * belt
	if tows_max > 0:
		return (1.0 - TOW_SHARE) * belt + TOW_SHARE * (1.0 - float(tows) / float(tows_max))
	return belt


func full() -> bool:
	return missing() <= 0.0001




func busy() -> bool:
	return phase != Phase.NONE




func tick(delta: float) -> void :
	if veh == null or veh.dead:
		return

	if SandboxTest.on and SandboxTest.ai_off(veh):
		return
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = SCAN
		_near = _supply_near()
	_cool_t = maxf(_cool_t - delta, 0.0)
	_phase_t += delta
	match phase:
		Phase.NONE:
			_idle()
		Phase.DRIVE:
			_drive()
		_:
			_load(delta)


func _idle() -> void :
	if full():
		return
	var go: = low() if auto else dry()
	if not _economy():



		if go:
			_near = self
			_begin_load()
		return
	var free: = not veh.has_orders() and veh.attack_man == null and veh.attack_hull == null\
	and veh.attack_wall == null

	if not free and go and not old_held and _cool_t <= 0.0 and _unserved_attack()\
	and (_near != null or _nearest_supply() != Vector3.INF):
		var was = veh.attack_hull if veh.attack_hull != null else (veh.attack_wall if veh.attack_wall != null
			else veh.attack_man)
		_attack_back = was
		veh.clear_attack()
		veh.stop()
		orders_let_go += 1
		free = true
	if not free:
		return

	if _near != null and _cool_t <= 0.0:
		_begin_load()
		return
	if go and _cool_t <= 0.0:
		_begin_trip()




func _unserved_attack() -> bool:
	if veh.attack_hull == null and veh.attack_wall == null and veh.attack_man == null:
		return false
	if dry():
		return true
	if veh.attack_man != null:
		return false
	return shells_max > 0 and not veh.is_ifv() and shells <= 0 and tows <= 0


func _begin_trip() -> void :
	var p: = _nearest_supply()
	if p == Vector3.INF:
		return
	_depot = p
	_back_to = veh.global_position
	phase = Phase.DRIVE
	why = 0
	at = _depot_at
	_phase_t = 0.0
	_order(_depot)


func _drive() -> void :
	if _near != null:
		veh.stop()
		_begin_load()
		return

	if _phase_t > TRIP_MAX or ( not veh.has_orders()
			and Vector2(veh.global_position.x - _depot.x, veh.global_position.z - _depot.z).length() < 8.0):
		_give_up()
		return
	if not veh.has_orders():

		_order(_depot)
		return

	if Vector2(veh.dest.x - _depot.x, veh.dest.z - _depot.z).length() > 6.0:
		cancel()


func _begin_load() -> void :
	_src = _near
	at = HullReadout.At.BASE if _src is Fob\
	else (HullReadout.At.TRUCK if _src is Vehicle else HullReadout.At.NONE)
	var m: = missing()
	cost = float(COST.get(veh.kind, 1.0)) * m if _src != self else 0.0
	full_t = maxf(float(TIME.get(veh.kind, 30.0)) * m, TIME_MIN)
	left = full_t
	phase = Phase.WAIT
	why = 0
	_phase_t = 0.0


func _load(delta: float) -> void :


	if _src != self and (veh.has_orders() or not _src_ok()):
		cancel()
		return
	if _src is Fob:
		var f: = _src as Fob
		if not f.reload_turn(self, cost):
			phase = Phase.WAIT

			why = HullReadout.Why.SHORT if f.ammo - OutpostFight.keeps(f, self, cost) < cost else HullReadout.Why.LINE
			_wait_long()
			return
	elif _src is Vehicle:
		var tr = (_src as Vehicle).ammo
		if tr == null or float(tr.stock) < cost:
			phase = Phase.WAIT
			why = HullReadout.Why.SHORT
			_wait_long()
			return
	phase = Phase.LOAD
	why = 0
	left -= delta
	if left > 0.0:
		return
	if _src is Fob:
		(_src as Fob).deliver( - cost)
		(_src as Fob).leave_reload_line(self)
	elif _src is Vehicle:
		var tr = (_src as Vehicle).ammo
		tr.stock = maxf(float(tr.stock) - cost, 0.0)
	shells = shells_max
	stow = stow_max
	tows = tows_max
	if veh.apc_gun != null:
		veh.apc_gun.rearmed()
	if veh.bmp_guns != null:
		veh.bmp_guns.rearmed()
	if veh._mg_belt < belt_size(veh.kind):
		veh._mg_belt = belt_size(veh.kind)
		veh._mg_reload = 0.0
	if veh.game != null and veh.game.has_method("on_sound"):
		veh.game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)
	var back: = _back_to
	var again = _attack_back
	_attack_back = null
	_end()

	if typeof(again) == TYPE_OBJECT and is_instance_valid(again) and veh.attack(again):
		return
	if back != Vector3.INF and veh.global_position.distance_to(back) > 8.0:
		_order(back)


func _order(to: Vector3) -> void :
	ordering = true
	veh.order_to(to)
	ordering = false




func _wait_long() -> void :
	if not veh.player and _phase_t > WAIT_MAX:
		_give_up()



func _give_up() -> void :
	cancel()
	_cool_t = COOL



func cancel() -> void :
	_attack_back = null


	if is_instance_valid(_src) and _src is Fob:
		(_src as Fob).leave_reload_line(self)
	_end()


func _end() -> void :
	phase = Phase.NONE
	at = 0
	why = 0
	left = 0.0
	cost = 0.0
	_src = null
	_depot = Vector3.INF
	_back_to = Vector3.INF


func _src_ok() -> bool:
	if _src == self:
		return true
	if _src == null or not is_instance_valid(_src):
		return false
	if _src is Vehicle:
		var v: = _src as Vehicle
		return not v.dead and veh.global_position.distance_to(v.global_position) <= TRUCK_NEAR + 2.0
	if _src is Fob:
		var f: = _src as Fob
		return f.built and f.team == veh.team\
		and veh.global_position.distance_to(f.global_position) <= BASE_NEAR + f.pad() * 0.5 + 2.0
	return false


func _economy() -> bool:
	var g = veh.game
	if g == null:
		return false
	var cfg = g.get("cfg")
	return cfg != null and cfg.has_supply_economy() and g.get("supply") != null




func _supply_near() -> Object:
	if not _economy():
		return null
	var g = veh.game
	var best: Object = null
	var best_d: = INF
	for f: Fob in g.supply.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built:
			continue
		var d: = veh.global_position.distance_to(f.global_position)
		if d <= BASE_NEAR + f.pad() * 0.5 and d < best_d:
			best = f
			best_d = d
	if best != null:
		return best
	for v: Vehicle in g.vehicles:
		if v != veh and not v.dead and v.team == veh.team and v.kind == Vehicle.Kind.AMMO\
		and veh.global_position.distance_to(v.global_position) <= TRUCK_NEAR:
			return v
	return null




func _nearest_supply() -> Vector3:
	var g = veh.game
	var best: = Vector3.INF
	var best_d: = INF
	for f: Fob in g.supply.fobs:
		if not is_instance_valid(f) or f.team != veh.team or not f.built:
			continue
		var d: = veh.global_position.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			var off: = veh.global_position - f.global_position
			off.y = 0.0
			off = off.normalized() if off.length_squared() > 1.0 else Vector3.FORWARD
			best = f.global_position + off * (f.pad() * 0.5 + 6.0)
			_depot_at = HullReadout.At.BASE
	for v: Vehicle in g.vehicles:
		if v == veh or v.dead or v.team != veh.team or v.kind != Vehicle.Kind.AMMO\
		or v.ammo == null or not v.ammo.deployed() or float(v.ammo.stock) < 1.0:
			continue
		var d: = veh.global_position.distance_to(v.global_position)
		if d < best_d:
			best_d = d
			var off: = veh.global_position - v.global_position
			off.y = 0.0
			off = off.normalized() if off.length_squared() > 1.0 else Vector3.FORWARD
			best = v.global_position + off * 8.0
			_depot_at = HullReadout.At.TRUCK
	return best
