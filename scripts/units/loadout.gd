class_name Loadout
extends RefCounted


















































const COST: = [10, 16, 20, 26, 12, 32, 38, 30, 18, 14, 18, 8, 12, 36, 80, 40, 60, 36]




const TANK_COST: = 150
const APC_COST: = 90


const UTILITY_COST: = 90







const GRAD_COST: = 130



const BM13_COST: = 65


const TECHNICAL_COST: = 110



const ARTILLERY_COST: = 260













const HIND_COST: = 280





const LEOPARD_COST: = 150
const BMP_COST: = 110
const BRADLEY_COST: = 125


const T90_COST: = 150



const SAM_COST: = 140



const BLACKHAWK_COST: = 230



const TOS_COST: = ARTILLERY_COST * 2



const KOZAK_COST: = 115
const MAXXPRO_COST: = 125


const JEEP_COST: = 95


const DIGGER_COST: = 90


const UGV_COST: = 60




const SQUAD_MIN: = 2




const SQUAD_MAX: = 24

const SQUADS_MAX: = 24


const VEHICLES_MAX: = 16


var squads: Array = []
var tanks: = 0
var apcs: = 0
var grads: = 0
var technicals: = 0
var artillery: = 0
var hinds: = 0
var leopards: = 0
var bmps: = 0
var bradleys: = 0
var t90s: = 0
var sams: = 0
var blackhawks: = 0
var tos: = 0
var kozaks: = 0
var maxxpros: = 0
var jeeps: = 0

var utilities: = 0

var diggers: = 0

var ugvs: = 0









static func standard(credits: int) -> Loadout:
	var l: = Loadout.new()
	var left: = _auto_budget(credits)




	var core: = _template_cost()
	if left >= TANK_COST + core * 2:
		l.tanks = 1
		left -= TANK_COST

	while left >= core and l.squads.size() < 4:
		l.squads.append(_template())
		left -= core

	if l.squads.is_empty():

		var sq: Array = []
		while left >= COST[SoldierClass.Kind.RIFLEMAN] and sq.size() < SQUAD_MAX:
			sq.append(SoldierClass.Kind.RIFLEMAN)
			left -= COST[SoldierClass.Kind.RIFLEMAN]
		if sq.size() >= SQUAD_MIN:
			l.squads.append(sq)
		return l



	var i: = 0
	while left >= COST[SoldierClass.Kind.RIFLEMAN]:
		var sq: Array = l.squads[i % l.squads.size()]
		if sq.size() >= SQUAD_MAX:
			i += 1
			if i > l.squads.size() * 2:
				break
			continue
		sq.append(SoldierClass.Kind.RIFLEMAN)
		left -= COST[SoldierClass.Kind.RIFLEMAN]
		i += 1
	return l










static func ai(credits: int) -> Loadout:
	var l: = Loadout.new()
	var left: = _auto_budget(credits)
	var drone_core: = [SoldierClass.Kind.DRONE, SoldierClass.Kind.LMG, 
		SoldierClass.Kind.MEDIC, SoldierClass.Kind.RIFLEMAN, 
		SoldierClass.Kind.SUPPORT]
	var core_cost: = _cost_of(drone_core)



	for _i in 2:
		if left < core_cost:
			break
		l.squads.append(drone_core.duplicate())
		left -= core_cost




	if l.squads.size() < 2:
		return standard(credits)



	const FOLLOW_ON_MIN: = 58
	if left >= TANK_COST + FOLLOW_ON_MIN:
		l.tanks = 1
		left -= TANK_COST



	var assault: = [SoldierClass.Kind.LMG, SoldierClass.Kind.MEDIC, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.ROCKET, 
		SoldierClass.Kind.SUPPORT]
	var assault_cost: = _cost_of(assault)
	if left >= assault_cost and l.squads.size() < SQUADS_MAX:
		l.squads.append(assault)
		left -= assault_cost




	var template_cost: = _template_cost()
	while left >= template_cost and l.squads.size() < SQUADS_MAX:
		l.squads.append(_template())
		left -= template_cost



	var i: = 0
	while left >= COST[SoldierClass.Kind.RIFLEMAN]:
		var sq: Array = l.squads[i % l.squads.size()]
		if sq.size() < SQUAD_MAX:
			sq.append(SoldierClass.Kind.RIFLEMAN)
			left -= COST[SoldierClass.Kind.RIFLEMAN]
		i += 1
		if i > l.squads.size() * SQUAD_MAX * 2:
			break




	while l.vehicles() < VEHICLES_MAX:
		if l.tanks < 2 and left >= TANK_COST:
			l.tanks += 1
			left -= TANK_COST
		elif l.hinds < 1 and left >= HIND_COST + TANK_COST:








			l.hinds += 1
			left -= HIND_COST
		elif left >= APC_COST:
			l.apcs += 1
			left -= APC_COST
		else:
			break
	return l









const AUTO_BUDGET: = 700


static func _auto_budget(credits: int) -> int:
	return AUTO_BUDGET if credits >= MatchConfig.UNLIMITED_CREDITS else credits


static func _cost_of(kinds: Array) -> int:
	var n: = 0
	for k in kinds:
		n += COST[k]
	return n




static func _template() -> Array:
	return [SoldierClass.Kind.LMG, SoldierClass.Kind.MEDIC, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MARKSMAN, 
		SoldierClass.Kind.SUPPORT]


static func _template_cost() -> int:
	var n: = 0
	for k in _template():
		n += COST[k]
	return n


func duplicate_loadout() -> Loadout:
	var l: = Loadout.new()
	for sq in squads:
		l.squads.append((sq as Array).duplicate())
	l.tanks = tanks
	l.apcs = apcs
	l.grads = grads
	l.technicals = technicals
	l.artillery = artillery
	l.hinds = hinds
	l.leopards = leopards
	l.bmps = bmps
	l.bradleys = bradleys
	l.t90s = t90s
	l.sams = sams
	l.blackhawks = blackhawks
	l.tos = tos
	l.kozaks = kozaks
	l.maxxpros = maxxpros
	l.utilities = utilities
	l.jeeps = jeeps
	l.diggers = diggers
	return l



func cost(faction: = -1) -> int:
	var n: = tanks * TANK_COST + apcs * APC_COST + grads * grad_cost(faction)\
	+ technicals * TECHNICAL_COST + artillery * ARTILLERY_COST\
	+ hinds * HIND_COST + leopards * LEOPARD_COST + bmps * BMP_COST\
	+ bradleys * BRADLEY_COST + t90s * T90_COST + sams * SAM_COST\
	+ blackhawks * BLACKHAWK_COST + tos * TOS_COST + kozaks * KOZAK_COST + maxxpros * MAXXPRO_COST\
	+ utilities * UTILITY_COST + jeeps * JEEP_COST + diggers * DIGGER_COST
	for sq in squads:
		for k in sq:
			n += COST[k]
	return n




static func grad_cost(faction: int) -> int:
	if faction >= 0 and Faction.fields(faction, Vehicle.Kind.BM13) and not Faction.fields(faction, Vehicle.Kind.GRAD):
		return BM13_COST
	return GRAD_COST


func men() -> int:
	var n: = 0
	for sq in squads:
		n += (sq as Array).size()
	return n


func vehicles() -> int:



	return tanks + apcs + grads + technicals + artillery + hinds\
	+ leopards + bmps + bradleys + t90s + sams + blackhawks + tos + kozaks + maxxpros + utilities\
	+ jeeps + diggers





func undersized() -> Array:
	var out: Array = []
	for i in squads.size():
		if (squads[i] as Array).size() < SQUAD_MIN:
			out.append(i)
	return out


func deployable() -> bool:
	return men() > 0 and undersized().is_empty()



func blocker() -> String:
	if men() <= 0:
		return "buy somebody"
	var thin: = undersized()
	if not thin.is_empty():
		return "squad %d needs at least %d men" % [int(thin[0]) + 1, SQUAD_MIN]
	return ""




func count_of(kind: int) -> int:
	var n: = 0
	for sq in squads:
		for k in sq:
			if k == kind:
				n += 1
	return n



func widest() -> int:
	var n: = 0
	for sq in squads:
		n = maxi(n, (sq as Array).size())
	return n
