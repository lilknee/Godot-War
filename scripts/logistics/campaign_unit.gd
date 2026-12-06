class_name CampaignUnit
extends RefCounted






















enum Kind{RIFLES, MG, AT, MORTAR, RECON, TANKS, IFV, ENGINEERS, ARTILLERY, GRAD, AMMO, RADAR, 
	HELI, AA, APC}

enum Order{HOLD, MOVE, ATTACK, WITHDRAW, RESUPPLY}
const ORDER_NAME: = ["holding", "moving", "attacking", "pulling back", "rearming"]






const INFANTRY_REACH: = 1.6
static var infantry_scale: float = 1.0 if UserArgs.args.has("--nocampaignreach") else INFANTRY_REACH


const SPREAD: = 15.0
















static var old_reach: bool = UserArgs.args.has("--oldcampaignreach")
const OLD_REACH: = [380.0, 480.0, 420.0, 1400.0, 380.0, 850.0, 650.0, 380.0, 1400.0, 1400.0, 0.0, 0.0, 
	380.0, 380.0, 650.0]
static var _man_reach: float = SoldierBrain.SIGHT_RANGE * infantry_scale + SPREAD





static var _aa_reach: float = (ManpadsGunner.REACH_BEFORE if UserArgs.args.has("--oldmanpadsrange")
	else Helicopter.ROCKET_MAX) + SPREAD




static var reach_men: Array = OLD_REACH if old_reach else [_man_reach, _man_reach, _man_reach, 
	1400.0, _man_reach, Vehicle.GUN_RANGE + SPREAD, Vehicle.IFV_RANGE + SPREAD, _man_reach, 
	0.0, 0.0, 0.0, 0.0, Helicopter.ROCKET_MAX + SPREAD, _man_reach, Vehicle.IFV_RANGE + SPREAD]
static var reach_hulls: Array = OLD_REACH if old_reach else [SoldierBrain.ARMOUR_SHOT_RANGE + SPREAD, 
	_man_reach, AtgmTeam.RANGE + SPREAD, 1400.0, _man_reach, Vehicle.HULL_RANGE + SPREAD, 
	Vehicle.IFV_RANGE + SPREAD, SoldierBrain.ARMOUR_SHOT_RANGE + SPREAD, 0.0, 0.0, 0.0, 0.0, 
	Helicopter.ROCKET_MAX + SPREAD, _aa_reach, Vehicle.IFV_RANGE + SPREAD]

const HULL_HP: = 8.0

var id: = 0
var side: = 0

var def: = 0
var kind: = Kind.RIFLES
var label: = ""

var men: Array = []

var hulls: Array = []

var pos: = Vector2.ZERO

var face: = Vector2(0.0, -1.0)
var ammo: = 1.0
var morale: = 1.0


var broken: = false
var suppression: = 0.0

var dug: = 0.0


var fort: = 0
var dug_at: = Vector2.INF
var order: = Order.HOLD
var goal: = Vector2.INF





var carry: = Vector2.INF




var as_left: = {}

var area: = -1

var hurt: = 0.0
var hull_hurt: = 0.0

var engaged_t: = - INF

var close_t: = - INF

var player_order: = false





var held: = false
static var hold_on: bool = not UserArgs.args.has("--oldplayerhold")


var bought: = false




var full_control: = false



var by_road: = false


var op: = 0
var op_role: = ""




const ERRAND: = -1

var live: = false


var ride: = ""
var ride_speed: = 0.0
var via: = PackedVector2Array()


var said: = ""





var next_volley: = 0.0




var last_volley: = - INF
var tasked_until: = - INF


var held_until: = - INF
var fire_at: = -1







var aim_id: = -1
var aim_at: = Vector2.INF
var aim_left: = 0
var aim_spot: = Vector2.INF
var aim_seen: = false
var aim_player: = false

var aim_sheaf: = 0.0



func aiming() -> bool:
	return aim_id >= 0 or aim_at != Vector2.INF



func drop_aim() -> void :
	aim_id = -1
	aim_at = Vector2.INF
	aim_left = 0
	aim_spot = Vector2.INF
	aim_seen = false
	aim_player = false
	aim_sheaf = 0.0


func setup(id_v: int, side_v: int, def_v: int, number: int, next_man: int) -> int:
	id = id_v
	side = side_v
	bind(def_v)
	var d: = _d
	label = "%s %d" % [String(d.get("unit_name", d.name)), number]
	for cls in (d.men_i as PackedInt32Array):
		men.append({"id": next_man, "cls": cls})
		next_man += 1
	for hk in (d.hulls_i as PackedInt32Array):
		hulls.append({"kind": hk, "hp": 1.0})
	face = Vector2(0.0, -1.0) if side == 0 else Vector2(0.0, 1.0)
	return next_man



var _d: Dictionary = {}
var _hull: = false
var _indirect: = false

var air: = false




func bind(def_v: int) -> void :
	def = def_v
	_d = CampaignBook.i().unit(def)
	kind = int(_d.role_i)
	_hull = not (_d.hulls_i as PackedInt32Array).is_empty() and (_d.men_i as PackedInt32Array).is_empty()
	_indirect = _d.has("indirect")
	air = kind == Kind.HELI


func book_entry() -> Dictionary:
	if _d.is_empty():
		bind(def)
	return _d



func def_id() -> String:
	return String(book_entry().id)




func template_men() -> PackedInt32Array:
	return book_entry().men_i


func template_hulls() -> PackedInt32Array:
	return book_entry().hulls_i



func ammo_seconds() -> float:
	return maxf(float(book_entry().ammo_seconds), 1.0)




func is_hull() -> bool:
	return _hull





func assaults() -> bool:
	return kind == Kind.RIFLES or kind == Kind.MG or kind == Kind.AT or kind == Kind.TANKS\
	or kind == Kind.IFV or kind == Kind.APC




func flies() -> bool:
	return air




func seats_free() -> int:
	return maxi(0, int(book_entry().get("seats", 0)) - men.size())





func depth_held() -> float:
	match kind:
		Kind.MORTAR:
			return 500.0
		Kind.TANKS, Kind.IFV, Kind.ENGINEERS:
			return 850.0
		Kind.GRAD:
			return 2600.0
		Kind.ARTILLERY:
			return 3200.0
		Kind.AMMO:

			return 380.0
		Kind.RADAR:

			return 1800.0
		Kind.APC:
			return 850.0
		Kind.AA:

			return 320.0
		Kind.HELI:

			return 2400.0
	return 140.0


func empty() -> bool:
	return men.is_empty() and hulls.is_empty()



func strength() -> float:
	return float(men.size()) + float(hulls.size()) * float(RtsForce.HULL_MEN)




func mix() -> Dictionary:
	var n: = men.size() * 64 + hulls.size()
	if n == _mix_n:
		return _mix
	_mix_n = n
	_mix = {}
	for man in men:
		RtsEstimator.add(_mix, RtsEstimator.role_of_class(int(man.cls)))
	for h in hulls:
		RtsEstimator.add(_mix, RtsEstimator.role_of_hull(int(h.kind)))
	return _mix


var _mix: = {}
var _mix_n: = -1



func fire_mix() -> Dictionary:
	if kind != Kind.MORTAR:
		return mix()
	var m: = {}
	for man in men:
		if int(man.cls) == SoldierClass.Kind.MORTAR:
			RtsEstimator.add(m, RtsEstimator.Role.MORTAR)
	return m




func players() -> bool:

	return player_order or (held and hold_on) or full_control




func yours() -> bool:
	return (held and hold_on) or full_control



func can_attack() -> bool:
	return not empty() and ammo > 0.25 and morale > 0.4 and not broken




func speed() -> float:

	var sky: = 1.0 if kind == Kind.HELI else CampaignWeather.speed_for(_hull or ride != "")
	if ride != "" and ride_speed > 0.0:
		return ride_speed * (1.0 - 0.5 * suppression) * sky
	return base_speed() * (1.0 - 0.5 * suppression) * sky









const HULL_PACE: = 0.92
static var pace_on: bool = not UserArgs.args.has("--oldcampaignpace")


static var human_side: = 0


static var human_sides: = [true, false]




var force: = 0
static var ordering_force: = -1




static func forces_of(side: int) -> int:

	if Hunt.on:
		return Hunt.forces_of(side)
	if Net.session == null or side < 0 or side >= Net.session.side_forces.size():
		return 1
	return maxi(1, int(Net.session.side_forces[side]))



static func is_human(side: int) -> bool:
	return side >= 0 and side < human_sides.size() and bool(human_sides[side])



func owned_by(by: int) -> bool:
	return by < 0 or forces_of(side) < 2 or force == by


static var all_live: = false








func hands_off() -> bool:
	return live and not all_live


func base_speed() -> float:
	var book: = float(book_entry().speed)

	if OneMapFront.on and pace_on and hulls.is_empty() and kind != Kind.HELI and not air:
		return onemap_foot()
	if not pace_on or hulls.is_empty() or kind == Kind.HELI:
		return book
	var top: = INF
	for h in hulls:
		var hk: = int(h.kind)
		if hk >= 0 and hk < Vehicle.TOP_SPEED.size():
			top = minf(top, float(Vehicle.TOP_SPEED[hk]))
	if top == INF:
		return book
	var s: = top * HULL_PACE
	if by_road and not via.is_empty():
		s *= Vehicle.road_pace(int(hulls[0].kind))
	return s








func onemap_foot() -> float:
	return SquadDrill.PACE_PLAYER if is_human(side) else SquadDrill.PACE_AI



func reach() -> float:
	if indirect():
		return indirect_range()
	return maxf(float(reach_men[kind]), float(reach_hulls[kind]))



func reach_on(b: CampaignUnit) -> float:
	if indirect():
		return indirect_range()
	return float(reach_hulls[kind] if b.is_hull() else reach_men[kind])



func sight() -> float:

	return float(book_entry().sight) * CampaignWeather.sight_k * CampaignNight.thermal_back(self)



func indirect() -> bool:
	return _indirect




func indirect_range() -> float:
	var ind: Dictionary = book_entry().get("indirect", {})
	if old_reach and kind == Kind.MORTAR:
		return 1400.0
	return float(ind.get("range", 0.0))



func fire_def() -> Dictionary:
	return book_entry().get("indirect", {})




func fire_sheaf() -> float:
	if aim_sheaf > 0.0 and aiming():
		return aim_sheaf
	return float(fire_def().get("sheaf", 40.0))





func long_gun() -> bool:
	return kind == Kind.ARTILLERY or kind == Kind.GRAD



func volley() -> int:
	return maxi(1, int(fire_def().get("volley", 1)))


func load_rounds() -> int:
	return maxi(1, int(fire_def().get("rounds", 40)))


func cycle() -> float:
	return maxf(1.0, float(fire_def().get("cycle", 30.0)))



func barrage_weight() -> float:
	return float(fire_def().get("weight", 0.0))



func summary() -> String:
	var who: = "%d men" % men.size() if not is_hull() else "%d hulls" % hulls.size()
	return "%s · %s · %s · ammo %d%%" % [label, who, ORDER_NAME[order], roundi(ammo * 100.0)]
