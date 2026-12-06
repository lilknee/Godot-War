class_name RtsEstimator
extends RefCounted




















enum Role{INF, MG, AT, DMR, MORTAR, DRONE, AA_MAN, TANK, IFV, TECH, ARTY, AIR, 
	AA_HULL, NONE}
const ROLE_NAME: = ["inf", "mg", "at", "dmr", "mortar", "drone", "manpads", "tank", 
	"ifv", "tech", "arty", "air", "aa", "none"]






const DPS_BASE: = [1.0, 1.6, 0.8, 1.2, 1.2, 1.0, 0.5, 6.0, 3.5, 2.6, 3.0, 6.5, 1.0, 0.0]
static var DPS: Array = _dps(UserArgs.args.has("--oldgunner") or UserArgs.args.has("--oldgunnerdamage"))


static func _dps(old: bool) -> Array:
	var d: Array = DPS_BASE.duplicate()
	if not old:
		d[Role.MG] = float(d[Role.MG]) * SoldierClass.GUNNER_DAMAGE_K
	return d
const HP: = [1.0, 1.0, 1.0, 1.0, 1.6, 1.0, 1.0, 8.0, 4.5, 1.6, 2.0, 5.0, 4.0, 0.5]



const COUNTER: = {
	Role.INF: {Role.TANK: 0.05, Role.IFV: 0.15, Role.TECH: 0.8, Role.AIR: 0.1, 
		Role.AA_HULL: 0.2, Role.ARTY: 0.6}, 
	Role.MG: {Role.INF: 2.0, Role.DMR: 1.5, Role.AT: 2.0, Role.MORTAR: 1.5, 
		Role.AA_MAN: 2.0, Role.TANK: 0.03, Role.IFV: 0.2, Role.TECH: 1.2, Role.AIR: 0.3, 
		Role.AA_HULL: 0.2}, 
	Role.AT: {Role.TANK: 3.0, Role.IFV: 2.5, Role.TECH: 2.5, Role.AA_HULL: 2.5, 
		Role.ARTY: 2.0, Role.INF: 0.6, Role.MG: 0.6, Role.AIR: 0.4}, 
	Role.DMR: {Role.MG: 1.8, Role.AT: 1.5, Role.MORTAR: 1.6, Role.DRONE: 1.6, 
		Role.INF: 1.2, Role.TANK: 0.02, Role.IFV: 0.1, Role.AIR: 0.1}, 


	Role.MORTAR: {Role.INF: 1.6, Role.MG: 1.6, Role.AT: 1.4, Role.TANK: 0.25, 
		Role.IFV: 0.3, Role.TECH: 0.8, Role.AIR: 0.0, Role.AA_HULL: 0.3}, 
	Role.DRONE: {Role.TANK: 2.0, Role.IFV: 2.0, Role.ARTY: 2.0, Role.TECH: 1.5, 
		Role.AA_HULL: 1.5, Role.INF: 0.8, Role.AIR: 0.0}, 
	Role.AA_MAN: {Role.AIR: 3.0, Role.INF: 0.6, Role.TANK: 0.05, Role.IFV: 0.2}, 
	Role.TANK: {Role.INF: 1.4, Role.MG: 1.4, Role.AT: 1.2, Role.TANK: 1.0, 
		Role.IFV: 1.6, Role.TECH: 2.0, Role.AIR: 0.2}, 
	Role.IFV: {Role.INF: 1.5, Role.MG: 1.5, Role.TECH: 1.8, Role.TANK: 0.4, 
		Role.IFV: 1.0, Role.AIR: 0.3}, 
	Role.TECH: {Role.INF: 1.6, Role.MG: 1.4, Role.AT: 1.4, Role.TANK: 0.05, 
		Role.IFV: 0.2, Role.AIR: 0.4}, 
	Role.ARTY: {Role.INF: 1.5, Role.MG: 1.5, Role.MORTAR: 1.5, Role.TANK: 0.6, 
		Role.AIR: 0.0}, 
	Role.AIR: {Role.TANK: 2.0, Role.IFV: 2.0, Role.TECH: 2.0, Role.ARTY: 2.0, 
		Role.INF: 1.4, Role.AIR: 0.5}, 
	Role.AA_HULL: {Role.AIR: 4.0, Role.INF: 0.4, Role.TECH: 0.5, Role.TANK: 0.2, 
		Role.IFV: 0.2}, 
}


static func role_of_class(kind: int) -> int:
	match kind:
		SoldierClass.Kind.LMG:
			return Role.MG
		SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER:
			return Role.DMR
		SoldierClass.Kind.ROCKET, SoldierClass.Kind.ATGM:
			return Role.AT
		SoldierClass.Kind.DRONE:
			return Role.DRONE
		SoldierClass.Kind.MORTAR:
			return Role.MORTAR
		SoldierClass.Kind.MANPADS:
			return Role.AA_MAN
		SoldierClass.Kind.MEDEVAC, SoldierClass.Kind.PORTER:
			return Role.NONE
	return Role.INF


static func role_of_hull(kind: int) -> int:
	match kind:
		Vehicle.Kind.TANK, Vehicle.Kind.LEOPARD, Vehicle.Kind.T90, Vehicle.Kind.T72:
			return Role.TANK



		Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO, \
		Vehicle.Kind.STRYKER, Vehicle.Kind.BTR:
			return Role.IFV


		Vehicle.Kind.TECHNICAL, Vehicle.Kind.JEEP, Vehicle.Kind.UGV:
			return Role.TECH

		Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY, Vehicle.Kind.TOS, Vehicle.Kind.BM13, Vehicle.Kind.SCUD:
			return Role.ARTY
		Vehicle.Kind.HIND, Vehicle.Kind.APACHE, Vehicle.Kind.BLACKHAWK:
			return Role.AIR
		Vehicle.Kind.SAM:
			return Role.AA_HULL

		Vehicle.Kind.BRIDGE:
			return Role.NONE
	return Role.NONE


static func add(mix: Dictionary, role: int, n: = 1.0) -> void :
	if role == Role.NONE or n <= 0.0:
		return
	mix[role] = float(mix.get(role, 0.0)) + n


static func count(mix: Dictionary) -> float:
	var n: = 0.0
	for r in mix:
		n += float(mix[r])
	return n



static func mix_of(squads: Array, hulls: Array) -> Dictionary:
	var mix: = {}
	for sq in squads:
		if sq == null or not is_instance_valid(sq):
			continue

		for m in sq.alive():
			var b = m.body if m.get("body") != null else m
			if b != null and not b.dead and not b.downed:
				add(mix, role_of_class(int(b.cls.kind)))
	for v in hulls:
		if v != null and is_instance_valid(v) and not (v as Vehicle).dead:
			add(mix, role_of_hull(int((v as Vehicle).kind)))
	return mix




static func men_equiv(mix: Dictionary) -> float:
	var n: = 0.0
	for r in mix:
		var k: = int(r)
		n += float(mix[r]) * (float(RtsForce.HULL_MEN) if k >= Role.TANK and k != Role.NONE
			else 1.0)
	return n


static func mult(a: int, b: int) -> float:
	var row: Dictionary = COUNTER.get(a, {})
	var m: = float(row.get(b, 1.0))


	if a == Role.IFV and b >= Role.TANK and b != Role.NONE:
		m *= _ifv_air_m if b == Role.AIR else _ifv_hull_m
	return m









const IFV_CANNON_SHARE: = 0.85
static var _ifv_hull_m: float = 1.0 if UserArgs.args.has("--oldifvcannon")\
else 1.0 - IFV_CANNON_SHARE * (1.0 - CannonShell.IFV_HULL_K)
static var _ifv_air_m: float = 1.0 if UserArgs.args.has("--oldifvcannon") else CannonShell.IFV_HULL_K



static func effectiveness(a: Dictionary, b: Dictionary) -> float:
	var bt: = maxf(count(b), 1.0)
	var total: = 0.0
	for ra in a:
		var na: = float(a[ra])
		if na <= 0.0:
			continue
		for rb in b:
			total += na * float(DPS[int(ra)]) * mult(int(ra), int(rb)) * float(b[rb]) / bt
	return total


static func power(a: Dictionary, b: Dictionary, order: = -1.0) -> float:
	var n: = count(a)
	if n <= 0.0:
		return 0.0
	if order <= 0.0:
		order = RtsSettings.i().ai_attrition
	var hp: = 0.0
	for r in a:
		hp += float(a[r]) * float(HP[int(r)])
	return effectiveness(a, b) / n * pow(n, order) * (hp / n)




static func ratio(att: Dictionary, def: Dictionary, fort: = 0.0, unc: = 0.0) -> float:
	if count(def) < 0.05:
		return INF
	var pa: = power(att, def)
	var s: = RtsSettings.i()
	var pd: = power(def, att) * (1.0 + s.ai_fort_weight * maxf(fort, 0.0))\
	* (1.0 + maxf(unc, 0.0))
	return pa / maxf(pd, 0.001)





static func scale_for(att: Dictionary, def: Dictionary, fort: float, unc: float, 
		want: float) -> float:
	var r: = ratio(att, def, fort, unc)
	if is_inf(r):
		return 0.0
	if r <= 0.0:
		return INF
	return pow(want / r, 1.0 / maxf(RtsSettings.i().ai_attrition, 0.5))



static func describe(mix: Dictionary) -> String:
	var parts: = PackedStringArray()
	for r in mix:
		if float(mix[r]) >= 0.05:
			parts.append("%s %s" % [ROLE_NAME[int(r)], 
				("%d" % roundi(float(mix[r]))) if absf(float(mix[r]) - roundf(float(mix[r]))) < 0.05
				else "%.1f" % float(mix[r])])
	return " ".join(parts) if not parts.is_empty() else "nobody"
