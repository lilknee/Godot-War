class_name Army
extends RefCounted






































const HULL_FIELDS: = ["tanks", "apcs", "grads", "technicals", "artillery", 
	"hinds", "leopards", "bmps", "bradleys", "t90s", "sams", "blackhawks", "tos", "kozaks", "maxxpros", 
	"utilities", "jeeps", 

	"diggers", 

	"ugvs"]

const HULL_NAME: = ["TANK", "APC", "GRAD", "TECHNICAL", "2S35 HEAVY", 
	"HIND GUNSHIP", "LEOPARD 2A7V", "BMP-3", "M2 BRADLEY", "T-90", "AIR DEFENCE", 
	"BLACK HAWK", "TOS-1A", "KOZAK-5", "MAXXPRO", "UTILITY VEHICLE", "JEEP", "DIGGER", "LAND DRONE"]





const HULL_KIND: = [Vehicle.Kind.TANK, Vehicle.Kind.STRYKER, Vehicle.Kind.GRAD, 
	Vehicle.Kind.TECHNICAL, Vehicle.Kind.ARTILLERY, Vehicle.Kind.HIND, 
	Vehicle.Kind.LEOPARD, Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, Vehicle.Kind.T90, 
	Vehicle.Kind.SAM, Vehicle.Kind.BLACKHAWK, Vehicle.Kind.TOS, Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO, 
	Vehicle.Kind.APC, Vehicle.Kind.JEEP, Vehicle.Kind.EXCAVATOR, Vehicle.Kind.UGV]



static func hull_index(kind: int) -> int:


	if kind == Vehicle.Kind.BTR:
		return HULL_KIND.find(Vehicle.Kind.STRYKER)
	if kind == Vehicle.Kind.MTLB:
		return HULL_KIND.find(Vehicle.Kind.APC)


	if kind == Vehicle.Kind.T72:
		return HULL_KIND.find(Vehicle.Kind.TANK)


	if kind == Vehicle.Kind.BM13:
		return HULL_KIND.find(Vehicle.Kind.GRAD)

	if kind == Vehicle.Kind.BLACKHAWK:
		return HULL_KIND.find(Vehicle.Kind.BLACKHAWK)


	if kind >= 0 and kind < Vehicle.ROLE.size() and Vehicle.ROLE[kind] == Vehicle.Kind.HIND:
		return HULL_KIND.find(Vehicle.Kind.HIND)
	return HULL_KIND.find(kind)








const PAIRED: = {
	SoldierClass.Kind.MORTAR: SoldierClass.Kind.MORTAR_AMMO, 
	SoldierClass.Kind.ATGM: SoldierClass.Kind.ATGM_AMMO, 
	SoldierClass.Kind.SNIPER: SoldierClass.Kind.SPOTTER, 
}


var men: Array = []

var hulls: Array = []



var sections: = 2


func _init() -> void :
	men.resize(SoldierClass.NAME.size())
	men.fill(0)
	hulls.resize(HULL_FIELDS.size())
	hulls.fill(0)







static func template(n: int, sec: int, tanks: = 0) -> Army:
	var a: = Army.new()
	var t: = SoldierClass.SQUAD_TEMPLATE
	for i in maxi(n, 0):
		a.men[t[i % t.size()]] += 1
	a.sections = maxi(sec, 1)
	a.hulls[0] = maxi(tanks, 0)
	return a


func total_men() -> int:
	var n: = 0
	for c in men:
		n += maxi(int(c), 0)
	return n


func total_hulls() -> int:
	var n: = 0
	for c in hulls:
		n += maxi(int(c), 0)
	return n






func set_men(kind: int, n: int) -> void :
	if kind < 0 or kind >= men.size():
		return
	men[kind] = maxi(n, 0)
	if PAIRED.has(kind):
		men[PAIRED[kind]] = men[kind]


func set_hulls(i: int, n: int) -> void :
	if i < 0 or i >= hulls.size():
		return
	hulls[i] = maxi(n, 0)






func section_count() -> int:
	return clampi(sections, 1, maxi(total_men(), 1))








func to_loadout() -> Loadout:
	var l: = Loadout.new()
	var kinds: = MatchConfig.force_kinds(men)
	if not kinds.is_empty():
		var n: = section_count()
		for _i in n:
			l.squads.append([])
		for i in kinds.size():
			(l.squads[i % n] as Array).append(kinds[i])
	for i in hulls.size():
		l.set(HULL_FIELDS[i], maxi(int(hulls[i]), 0))
	return l


func duplicate_army() -> Army:
	var a: = Army.new()
	a.men = men.duplicate()
	a.hulls = hulls.duplicate()
	a.sections = sections
	return a


func to_dict() -> Dictionary:
	return {"men": men.duplicate(), "hulls": hulls.duplicate(), 
		"sections": sections}









static func from_dict(d: Dictionary) -> Army:
	var a: = Army.new()
	var m: Array = d.get("men", [])
	for i in mini(m.size(), a.men.size()):
		a.men[i] = maxi(int(m[i]), 0)
	var h: Array = d.get("hulls", [])
	for i in mini(h.size(), a.hulls.size()):
		a.hulls[i] = maxi(int(h[i]), 0)
	a.sections = maxi(int(d.get("sections", 2)), 1)


	for k in PAIRED:
		a.men[PAIRED[k]] = a.men[k]
	return a
