extends RefCounted




























const SPEC: = {
	Vehicle.Kind.STRYKER: {

		"damage": 40.0, "interval": 0.109, "air": 3.2, "spread": 1.15, "reach": 92.0, 
		"burst": [4, 9], "gap": [0.55, 1.15], "belt": 200, "reload": 8.2, "hold": 4.2, 

		"traverse": deg_to_rad(120.0), "elevate": deg_to_rad(80.0), "lay": deg_to_rad(2.4), 
		"lo": deg_to_rad(-18.0), "hi": deg_to_rad(58.0), "kick": 0.03, 

		"motion": 0.18, 
		"hull_round": 2.0, 
	}, 
	Vehicle.Kind.BTR: {

		"damage": 62.0, "interval": 0.1, "air": 5.2, "spread": 1.75, "reach": 98.0, 
		"burst": [6, 15], "gap": [0.6, 1.25], "belt": 150, "reload": 7.6, "hold": 3.4, 

		"traverse": deg_to_rad(78.0), "elevate": deg_to_rad(52.0), "lay": deg_to_rad(4.5), 
		"lo": deg_to_rad(-4.0), "hi": deg_to_rad(60.0), "kick": 0.07, 
		"motion": 0.55, 
		"hull_round": 4.0, 

		"nod": 0.022, 
	}, 



	Vehicle.Kind.KOZAK: {"reach": 84.0, "lo": deg_to_rad(-12.0), "hi": deg_to_rad(72.0), 
		"elevate": deg_to_rad(70.0), "motion": 0.55, "hull_round": 2.0, "nod": 0.007}, 
	Vehicle.Kind.MAXXPRO: {"reach": 84.0, "lo": deg_to_rad(-12.0), "hi": deg_to_rad(72.0), 
		"elevate": deg_to_rad(70.0), "motion": 0.55, "hull_round": 2.0, "nod": 0.006}, 
}

const PKT_REACH: = 58.0
const PKT_INTERVAL: = 0.088
const PKT_BURST: = [12, 28]
const PKT_GAP: = [0.35, 0.85]
const PKT_BELT: = 250
const PKT_BELTS: = 8
const PKT_RELOAD: = 5.0


const THIN: = [Vehicle.Kind.TRUCK, Vehicle.Kind.GRAD, Vehicle.Kind.TECHNICAL, Vehicle.Kind.AMMO, 
	Vehicle.Kind.RADAR, Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO, Vehicle.Kind.BM13]
const LIGHT: = [Vehicle.Kind.APC, Vehicle.Kind.MTLB, Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, 
	Vehicle.Kind.STRYKER, Vehicle.Kind.BTR, Vehicle.Kind.SAM, Vehicle.Kind.ARTILLERY]

static var on: bool = not UserArgs.args.has("--oldapcguns")

var v: Vehicle = null
var spec: = {}

var hull: Vehicle = null
var _look_t: = 0.0

var pkt_cls: SoldierClass = null
var pkt_muzzle: Marker3D = null
var pkt_belt: = 0
var pkt_stow: = 0
var _pkt_left: = 0
var _pkt_cd: = 0.0
var _pkt_reload: = 0.0
var _heavy_turn: = true

var pkt_rounds: = 0


static func is_kind(k: int) -> bool:
	return k == Vehicle.Kind.STRYKER or k == Vehicle.Kind.BTR or k == Vehicle.Kind.KOZAK\
	or k == Vehicle.Kind.MAXXPRO



static func make(hull_of: Vehicle, gun: Node3D) -> RefCounted:
	if not is_kind(hull_of.kind):
		return null

	if not on and not Vehicle.MRAP.is_kind(hull_of.kind):
		return null
	var g = load("res://scripts/vehicles/apc_guns.gd").new()
	g.v = hull_of
	g.spec = SPEC[hull_of.kind]
	if hull_of.kind == Vehicle.Kind.BTR:
		g.pkt_cls = Vehicle.mg_class(false)
		g.pkt_belt = PKT_BELT
		g.pkt_stow = PKT_BELT * (PKT_BELTS - 1)
		g.pkt_muzzle = gun.get_node_or_null("MuzzleCoax") as Marker3D if gun != null else null
	return g




static func dress(c: SoldierClass, kind: int) -> void :
	var s: Dictionary = SPEC[kind]
	c.damage = float(s["damage"])
	c.fire_interval = float(s["interval"])
	c.mag_size = int(s["belt"])
	c.sight_range = float(s["reach"])
	c.spread = float(s["spread"])
	c.air_damage = float(s["air"])



static func can_hurt(kind: int, other: Vehicle) -> bool:
	if other == null or not is_instance_valid(other) or other.dead or other.heli != null:
		return false
	if other.kind in THIN:
		return true
	return kind == Vehicle.Kind.BTR and other.kind in LIGHT



func hull_round(other: Vehicle, from: Vector3) -> void :
	if can_hurt(v.kind, other):
		other.take_round(float(spec["hull_round"]), from, v)




func hull_target(sight: Vector3, delta: float) -> Vehicle:


	if not is_instance_valid(hull):
		hull = null
	if v.attack_hull != null and is_instance_valid(v.attack_hull) and v.attack_hull.heli == null:
		hull = v.attack_hull if v.attack_hull != v and can_hurt(v.kind, v.attack_hull)\
		and _in_reach(v.attack_hull) else null
		return hull
	if v.attacking():
		hull = null
		return null
	if hull != null and ( not _in_reach(hull) or not can_hurt(v.kind, hull)):
		hull = null
	_look_t -= delta
	if _look_t > 0.0:
		return hull
	_look_t = 0.33
	if hull != null and not v._sees_hull(sight, hull):
		hull = null
	if hull != null:
		return hull
	var best: Vehicle = null
	var best_d: = INF
	for o in v.game.vehicles:
		if o == v or not is_instance_valid(o) or o.dead or o.team == v.team or o.heli != null:
			continue
		var h: = o as Vehicle
		if h == null or not can_hurt(v.kind, h) or not _in_reach(h):
			continue
		var d: = v.global_position.distance_squared_to(h.global_position)
		if d < best_d and v._sees_hull(sight, h):
			best_d = d
			best = h
	hull = best
	return hull


func _in_reach(h: Vehicle) -> bool:
	if h == null or not is_instance_valid(h) or h.dead:
		return false
	var d: = v.global_position.distance_to(h.global_position)
	return d <= float(spec["reach"]) and d >= Vehicle.MG_MIN_RANGE





func may_heavy() -> bool:
	if v.kind != Vehicle.Kind.BTR or pkt_cls == null:
		return true
	return _heavy_turn or not _pkt_wanted()


func _pkt_wanted() -> bool:
	var who: Soldier = v._mg_target
	if who == null or not is_instance_valid(who) or pkt_belt <= 0:
		return false
	return v.global_position.distance_to(who.global_position) <= PKT_REACH



func burst_done() -> void :
	if v.kind != Vehicle.Kind.BTR:
		return
	_heavy_turn = randf() < 0.34 or not _pkt_wanted()



func on_round() -> void :
	var nod: = float(spec.get("nod", 0.0))
	if nod > 0.0:
		v.ride_kick(nod, 0.0)




func tick(delta: float, laid: bool) -> void :
	if pkt_cls == null or v.game == null:
		return
	_pkt_cd = maxf(0.0, _pkt_cd - delta)
	_pkt_reload = maxf(0.0, _pkt_reload - delta)
	if pkt_belt <= 0 and _pkt_reload <= 0.0 and pkt_stow > 0:
		pkt_belt = mini(PKT_BELT, pkt_stow)
		pkt_stow -= pkt_belt
		_pkt_left = 0
	if not laid or not _pkt_wanted():
		_pkt_left = 0
		return

	if v._mg_left > 0 or (_heavy_turn and v._mg_belt > 0):
		return
	if _pkt_cd > 0.0:
		return
	if _pkt_left <= 0:
		if _pkt_left == 0 and pkt_rounds > 0:
			burst_done()
			if _heavy_turn and v._mg_belt > 0:
				_pkt_left = -1
				return
		_pkt_left = randi_range(PKT_BURST[0], PKT_BURST[1])
		_pkt_cd = randf_range(PKT_GAP[0], PKT_GAP[1])
		if v.hull_ammo != null:
			_pkt_left = v.hull_ammo.burst(_pkt_left)
			_pkt_cd = v.hull_ammo.gap(_pkt_cd)
		return
	_pkt_left -= 1
	pkt_belt -= 1
	pkt_rounds += 1
	_pkt_cd = PKT_INTERVAL
	if pkt_belt <= 0:
		_pkt_reload = PKT_RELOAD
	var main_cls: SoldierClass = v._mg_cls
	v._mg_cls = pkt_cls
	v._mg_rounds += 1
	v._mg_flash = maxf(v._mg_flash, 0.45)
	var from: Vector3 = pkt_muzzle.global_position if pkt_muzzle != null else v._muzzle_point()
	v._shoot_mg(from, v._mg_target, Vehicle.MG_SMOKE_EVERY)
	v._mg_cls = main_cls



func rearmed() -> void :
	if pkt_cls != null:
		pkt_stow = PKT_BELT * (PKT_BELTS - 1)
		pkt_belt = PKT_BELT
