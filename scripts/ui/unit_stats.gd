extends RefCounted





































const RECON_STEALTH: = preload("res://scripts/ai/recon_stealth.gd")
const AIM_CONE: = preload("res://scripts/units/aim_cone.gd")

const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")

const DECK_MOUNT: = preload("res://scripts/vehicles/deck_mount.gd")


const AT: = 30.0
const RANGES: = [15.0, 30.0, 60.0]


const BODY_R: = 0.38
const BODY_H: = 1.72


const DOWNED_ROUND: = 0.55


const SHAKE: = 0.42

const HIT_SUPPRESSION: = 0.32

const VERTICAL: = 0.75



static func class_word(kind: int) -> String:
	return String(SoldierClass.NAME[clampi(kind, 0, SoldierClass.NAME.size() - 1)])





static func man(s: Soldier) -> Dictionary:
	if s == null or not is_instance_valid(s) or s.cls == null:
		return {}
	var r: ServiceRecord = s.record
	var f: int = r.faction if r != null else Game.faction_of(s.team)
	var g: int = clampi(r.grade if r != null else 0, 0, Veterancy.GRADES - 1)
	var d: = of_kind(s.cls.kind, f, g, s.down_count, _capsule(s))
	if d.is_empty():
		return d
	d["id"] = r.id if r != null else -1

	var reaction: float = r.reaction if r != null else 0.3
	d.nerve["reaction"] = reaction * float(Veterancy.REACT_MUL[g])


	d.nerve["squad"] = s.squad_steady
	d.body["hp_now"] = s.hp
	d.body["down_now"] = (s.bleed_limit() - s.downed_t) if s.downed and not s.dead else -1.0
	if r != null:
		d["xp"] = r.xp
		var top: = g >= Veterancy.GRADES - 1
		d["xp_next"] = -1.0 if top else float(Veterancy.XP_AT[g + 1])
		var reacts: Array = []
		for k in Veterancy.GRADES:
			reacts.append(reaction * float(Veterancy.REACT_MUL[k]))
		d.ladder["reaction"] = reacts
	return d





static func of_kind(kind: int, faction: int, g: int, downs: = 0, cap: = Vector3.ZERO) -> Dictionary:
	if kind < 0 or kind >= SoldierClass.NAME.size():
		return {}
	g = clampi(g, 0, Veterancy.GRADES - 1)
	if cap == Vector3.ZERO:
		cap = Vector3(BODY_R, BODY_H, CoverPoint.STAND_EYE - 0.28)
	var cls: = SoldierClass.make(kind)
	var n: = Veterancy.body_numbers(kind, faction, g)
	cls.settle_time = float(n.settle_time)
	cls.sight_range = float(n.sight_range)
	cls.reload_time = float(n.reload_time)
	var aim: float = float(n.aim_spread)
	var out: = {"kind": kind, "faction": faction, "grade": g, "word": class_word(kind), 
		"irregular": Veterancy.irregular(faction)}
	out["weapon"] = _weapon(cls)
	out["cone"] = _cone(cls, aim, cap, faction, g)
	out["body"] = _body(downs)
	out["nerve"] = _nerve(cls, n, g)
	out["kit"] = kit(kind, cls)
	out["move"] = {"run": Soldier.RUN_SPEED * cls.move_scale, "walk": Soldier.WALK_SPEED * cls.move_scale}
	out["ladder"] = _ladder(kind, faction, cap)
	return out



static func sig(s: Soldier) -> int:
	if s == null or not is_instance_valid(s) or s.cls == null:
		return 0
	var g: int = s.record.grade if s.record != null else 0

	return hash([s.cls.kind, g, s.down_count, s.downed, int(s.hp), s.dead, 
		int(s.downed_t) if s.downed else -1])




static func _weapon(cls: SoldierClass) -> Dictionary:
	var dmg: = cls.damage
	return {"damage": dmg, 
		"hits": int(ceil(Soldier.MAX_HP / dmg - 0.0001)), 
		"hits_revived": int(ceil(Soldier.REVIVE_HP / dmg - 0.0001)), 
		"rpm": 60.0 / maxf(cls.fire_interval, 0.001), 
		"mag": cls.mag_size, "spares": cls.mags, "rounds": cls.total_rounds(), 
		"reload": cls.reload_time, "burst": [cls.burst_lo, cls.burst_hi], 
		"sight": cls.sight_range, "reach": Soldier.MUZZLE_RANGE, "likes": cls.ideal_range, 
		"bipod": cls.has_bipod, "scope": cls.has_scope, 

		"jams": not cls.has_bipod}




static func _cone(cls: SoldierClass, aim: float, cap: Vector3, faction: int, g: int) -> Dictionary:
	var st: = cls.settle_time
	var fresh: = AIM_CONE.spread(cls, 0.0, 0.0, 0.0, 0.0, false, false, 0.0, 1.0, aim)
	var settled: = AIM_CONE.spread(cls, 0.0, 0.0, st, 0.0, false, false, 0.0, 1.0, aim)
	var crouched: = AIM_CONE.spread(cls, 0.0, 0.0, st, 1.0, false, false, 0.0, 1.0, aim)
	var prone: = AIM_CONE.spread(cls, 0.0, 0.0, st * Soldier.PRONE_SETTLE, 1.0, true, false, 
		0.0, 1.0, aim)
	var mounted: = AIM_CONE.spread(cls, 0.0, 0.0, st, 1.0, false, true, 0.0, 1.0, aim)\
	if cls.has_bipod else -1.0



	var trench: = AIM_CONE.spread(cls, 0.0, 0.0, st, 0.0, false, false, 0.0, 1.0, aim, 
		TRENCH_REST.RESTED) if not cls.has_bipod and TRENCH_REST.rest_on else -1.0
	var walking: = AIM_CONE.spread(cls, 0.0, Soldier.WALK_SPEED * cls.move_scale, st, 0.0, false, 
		false, 0.0, 1.0, aim)
	var pinned: = AIM_CONE.spread(cls, 1.0, 0.0, st, 0.0, false, false, 0.0, 1.0, aim)
	var one_hit: = AIM_CONE.spread(cls, HIT_SUPPRESSION, 0.0, st, 0.0, false, false, 0.0, 1.0, aim)
	var range_line: Array = []
	for d in RANGES:
		range_line.append(hit_chance(crouched, float(d), cap))
	var hit: = {"fresh": hit_chance(fresh, AT, cap), "settled": hit_chance(settled, AT, cap), 
		"crouched": hit_chance(crouched, AT, cap), "prone": hit_chance(prone, AT, cap)}
	if mounted > 0.0:
		hit["mounted"] = hit_chance(mounted, AT, cap)
	if trench > 0.0:
		hit["trench"] = hit_chance(trench, AT, cap)
	return {"fresh": fresh, "settled": settled, "crouched": crouched, "prone": prone, 
		"mounted": mounted, "trench": trench, "walking": walking, "pinned": pinned, "one_hit": one_hit, 
		"settle_time": st, "prone_settle": st * Soldier.PRONE_SETTLE, "hit": hit, 
		"range_line": range_line, "ranges": RANGES.duplicate(), 
		"side": Faction.aim_spread(faction), 
		"rank": float(Veterancy.IRREG_AIM[g]) if Veterancy.irregular(faction)\
		else float(Veterancy.AIM_MUL[g]), 
		"aim": aim}


static func _body(downs: int) -> Dictionary:
	var bleeds: Array = []
	var revives: Array = []
	for k in 4:
		bleeds.append(Soldier.bleed_out * pow(Soldier.WOUND_TIME_FALLOFF, float(downs + k)))
		revives.append(Soldier.REVIVE_HP * pow(Soldier.WOUND_HP_FALLOFF, float(downs + k)))
	return {"hp": Soldier.MAX_HP, "limp": Soldier.MAX_HP * Soldier.HURT_GAIT_AT, 
		"downs": downs, "bleed": bleeds[0], "bleeds": bleeds, "revive": revives[0], 
		"revives": revives, "downed_round": DOWNED_ROUND, 

		"rifle_round": Soldier.DAMAGE * DOWNED_ROUND, 
		"heal": Squad.HEAL_TIME, "heal_medic": Squad.HEAL_TIME * SoldierClass.make(
			SoldierClass.Kind.MEDIC).heal_scale, 
		"hit_suppression": HIT_SUPPRESSION, "hp_now": Soldier.MAX_HP, "down_now": -1.0}


static func _nerve(cls: SoldierClass, n: Dictionary, g: int) -> Dictionary:
	var steady: float = float(n.steady_rate)
	var jam: float = JamDrill.CHANCE * float(n.jam_rate)
	return {"steady": steady, "squad": 1.0, "shake": 1.0 / (SHAKE * steady), 
		"reaction": 0.3 * float(Veterancy.REACT_MUL[g]), 
		"jam_in": 0 if cls.has_bipod or jam <= 0.0 else int(round(1.0 / jam)), 
		"ears": SoldierBrain.EARS_GUESS * float(Veterancy.EARS_MUL[g])}




static func _ladder(kind: int, faction: int, cap: Vector3) -> Dictionary:
	var aims: Array = []
	var settles: Array = []
	var reloads: Array = []
	var sights: Array = []
	var shakes: Array = []
	var jams: Array = []
	var ears: Array = []
	var hits: Array = []
	var names: Array = []
	var trade: = ServiceRecord.Trade.INFANTRY
	for k in Veterancy.GRADES:
		var n: = Veterancy.body_numbers(kind, faction, k)
		var cls: = SoldierClass.make(kind)
		cls.settle_time = float(n.settle_time)
		var cr: = AIM_CONE.spread(cls, 0.0, 0.0, cls.settle_time, 1.0, false, false, 0.0, 1.0, 
			float(n.aim_spread))
		aims.append(float(n.aim_spread))
		settles.append(float(n.settle_time))
		reloads.append(float(n.reload_time))
		sights.append(float(n.sight_range))
		shakes.append(1.0 / (SHAKE * float(n.steady_rate)))
		var jam: float = JamDrill.CHANCE * float(n.jam_rate)
		jams.append(0 if cls.has_bipod or jam <= 0.0 else int(round(1.0 / jam)))
		ears.append(SoldierBrain.EARS_GUESS * float(Veterancy.EARS_MUL[k]))
		hits.append(hit_chance(cr, AT, cap))
		names.append(Veterancy.title(faction, trade, k, true))
	return {"aim": aims, "settle": settles, "reload": reloads, "sight": sights, 
		"shake": shakes, "jam": jams, "ears": ears, "hit": hits, "names": names, 
		"xp_at": Veterancy.XP_AT.duplicate()}




static func kit(kind: int, cls: SoldierClass = null) -> Array:
	if cls == null:
		cls = SoldierClass.make(kind)
	var out: Array = []
	var tank_hp: = Vehicle.MAX_HP * float(Vehicle.HP_SCALE[Vehicle.Kind.TANK])
	if cls.grenade_kit() > 0:
		out.append({"n": str(cls.grenade_kit()), "word": "GRENADES" if cls.grenade_kit() > 1 else "GRENADE", 
			"note": "%d inside %s m, nothing past %s m, thrown %s m" % [int(Grenade.MAX_DAMAGE), 
				_m(Grenade.LETHAL), _m(Grenade.BLAST), _m(Grenade.THROW_CAP)]})
	if cls.rockets > 0 and kind != SoldierClass.Kind.MANPADS:
		out.append({"n": str(cls.rockets), "word": "ROCKETS", 
			"note": "%d inside %s m; a tank takes %d front, %d flank, %d rear" % [
				int(round(Rocket.MEN_DAMAGE)), _m(Rocket.MEN_LETHAL), 
				_hits(tank_hp, Vehicle.ROCKET_ARMOUR * Vehicle.FACE_FRONT), 
				_hits(tank_hp, Vehicle.ROCKET_ARMOUR * Vehicle.FACE_SIDE), 
				_hits(tank_hp, Vehicle.ROCKET_ARMOUR * Vehicle.FACE_REAR)]})
	match kind:
		SoldierClass.Kind.LMG:
			out.append({"n": "%d%%" % int(round((AIM_CONE.MOUNTED - 1.0) * 100.0)), "word": "ON THE BIPOD", 
				"note": "his cone on a wall's lip; lying in the dirt %d%% more" % int(round(
					(AIM_CONE.BIPOD_PRONE - 1.0) * 100.0))})
			out.append({"n": "%.1f m" % cls.suppress_radius, "word": "PINS", 
				"note": "keeps heads down this near; %.1f m on the bipod" % cls.mounted_suppress_radius})
		SoldierClass.Kind.MARKSMAN:
			out.append({"n": "%.1f s" % cls.fire_interval, "word": "A ROUND", 
				"note": "a scoped rifle, one shot at a time"})
		SoldierClass.Kind.MEDIC, SoldierClass.Kind.MEDEVAC:
			out.append({"n": "%.1f s" % (Squad.HEAL_TIME * cls.heal_scale), "word": "TO GET A MAN UP", 
				"note": "anyone else takes %.1f s" % Squad.HEAL_TIME})
		SoldierClass.Kind.SUPPORT, SoldierClass.Kind.MORTAR_AMMO:
			if cls.crates > 0:
				out.append({"n": str(cls.crates), "word": "AMMO CRATE", 
					"note": "the men round it fill their magazines from it"})
		SoldierClass.Kind.DRONE:
			out.append({"n": str(DroneOperator.DRONES), "word": "FPV DRONES", 
				"note": "%d inside %s m; a tank takes %d front, %d flank, %d rear" % [
					int(FPVDrone.MAX_DAMAGE), _m(FPVDrone.LETHAL), 
					_hits(tank_hp, Vehicle.DRONE_ARMOUR * Vehicle.FACE_FRONT), 
					_hits(tank_hp, Vehicle.DRONE_ARMOUR * Vehicle.FACE_SIDE), 
					_hits(tank_hp, Vehicle.DRONE_ARMOUR * Vehicle.FACE_REAR)]})
		SoldierClass.Kind.MORTAR:
			out.append({"n": str(MortarTeam.ROUNDS), "word": "BOMBS", 
				"note": "%d inside %s m, nothing past %s m; %d to %d m" % [
					int(round(MortarBomb.DAMAGE)), _m(MortarBomb.LETHAL), _m(MortarBomb.BLAST), 
					int(MortarBomb.MIN_RANGE), int(MortarBomb.max_range())]})
		SoldierClass.Kind.ENGINEER:
			out.append({"n": "", "word": "MENDS TRACKS", 
				"note": "puts a thrown track or a blown tyre right"})
		SoldierClass.Kind.ATGM, SoldierClass.Kind.ATGM_AMMO:
			out.append({"n": str(AtgmTeam.MISSILES), "word": "MISSILES", 
				"note": ("%d%% hit, %d%% kill, %d to %d m (%d on a roof), sets up in %d s" % [
					int(round(AtgmTeam.hit_chance() * 100.0)), int(round(AtgmTeam.KILL_CHANCE * 100.0)), 
					int(AtgmTeam.MIN_RANGE), int(AtgmTeam.REACH_GROUND), 
					int(AtgmTeam.REACH_GROUND * AtgmTeam.ROOF_REACH.REACH), int(AtgmTeam.SET_UP)])
					if AtgmTeam.reach_on else ("%d%% a kill on any side, %d to %d m, sets up in %d s" % [
					int(round(AtgmTeam.KILL_CHANCE * 100.0)), int(AtgmTeam.MIN_RANGE), 
					int(AtgmTeam.RANGE), int(AtgmTeam.SET_UP)])})
		SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER:
			out.append({"n": "", "word": "STEALTH", 
				"note": "hidden in cover from %d m, in the open from %d m" % [
					int(RECON_STEALTH.HIDE_SPOT), int(RECON_STEALTH.OPEN_SPOT)]})
		SoldierClass.Kind.MANPADS:
			out.append({"n": str(ManpadsGunner.MISSILES), "word": "MISSILES", 
				"note": ("at aircraft, %d to %d m" % [int(ManpadsGunner.MIN_RANGE), int(ManpadsGunner.base_for(null))])
					+ ("" if ManpadsGunner.old_reach else ", %d from a roof" % int(ManpadsGunner.base_for(null) * ManpadsGunner.ROOF_BONUS))})
	if cls.shoots_aircraft and cls.air_damage > 0.0:
		var hind: = Vehicle.MAX_HP * float(Vehicle.HP_SCALE[Vehicle.Kind.HIND])
		out.append({"n": str(_hits(hind, cls.air_damage)), "word": "ROUNDS A GUNSHIP", 
			"note": "of his belt bring a fresh one down"})
	return out



static func _hits(hp: float, each: float) -> int:
	return int(ceil(hp / maxf(each, 0.001) - 0.0001))


static func _m(v: float) -> String:
	return str(int(round(v))) if absf(v - round(v)) < 0.05 else "%.1f" % v




static func _capsule(s: Soldier) -> Vector3:
	var r: = BODY_R
	var h: = BODY_H
	var cap = s.get("_cap")
	if cap is CollisionShape3D and (cap as CollisionShape3D).shape is CapsuleShape3D:
		var cs: = (cap as CollisionShape3D).shape as CapsuleShape3D
		r = cs.radius
		h = cs.height
	return Vector3(r, h, CoverPoint.STAND_EYE - 0.28)




const HULL_READOUT: = preload("res://scripts/ui/hull_readout.gd")







static func hull(v: Vehicle) -> Dictionary:
	if v == null or not is_instance_valid(v):
		return {}
	var k: = v.kind
	var role: int = Vehicle.ROLE[k]
	var lead: ServiceRecord = HULL_READOUT.lead_of(v)
	var g: = 0
	if lead != null and lead.trade == ServiceRecord.Trade.CREW:
		g = clampi(lead.grade, 0, Veterancy.GRADES - 1)
	var hp: = Vehicle.MAX_HP * float(Vehicle.HP_SCALE[k])
	var f: int = Game.faction_of(v.team)
	var out: = {"hull": true, "id": -1000 - v.get_instance_id(), "kind": k, "role": role, 
		"word": HULL_READOUT.name_of(k, f), "grade": g, "faction": f, "hp": hp, "hp_now": v.hp, 
		"irregular": false}

	var faces: = [Vehicle.FACE_FRONT, Vehicle.FACE_SIDE, Vehicle.FACE_REAR]
	var soft: = role == Vehicle.Kind.TRUCK or role == Vehicle.Kind.GRAD\
	or (role == Vehicle.Kind.TECHNICAL and not v.is_mrap())
	if soft:
		faces = [Vehicle.SOFT_SKIN, Vehicle.SOFT_SKIN, Vehicle.SOFT_SKIN]
	elif v.is_mrap():
		faces = [Vehicle.MRAP.PLATE_FRONT, Vehicle.MRAP.PLATE_SIDE, Vehicle.MRAP.PLATE_REAR]
	elif k == Vehicle.Kind.AMMO:
		faces = [Vehicle.AMMO_PLATE, Vehicle.AMMO_PLATE, Vehicle.AMMO_PLATE]
	var takes: Array = []
	for w in [["ROCKETS", Vehicle.ROCKET_ARMOUR], ["DRONES", Vehicle.DRONE_ARMOUR], 
			["TANK ROUNDS", Vehicle.SHELL_ARMOUR]]:
		var row: = [String(w[0])]
		for fm in faces:
			row.append(_hits(hp, float(w[1]) * float(fm)))
		takes.append(row)
	out["takes"] = takes
	out["soft"] = soft
	out["spike"] = AtgmTeam.KILL_CHANCE
	out["speed"] = Vehicle.TOP_SPEED[k]
	out["road"] = Vehicle.road_pace(k)
	out["seats"] = v.bay.inside_capacity() if v.bay != null else 0

	out["deck"] = maxi(v.bay.top_capacity() if v.bay != null else 0, DECK_MOUNT.places_on(v))

	var guns: Array = []
	if role == Vehicle.Kind.TANK and k != Vehicle.Kind.BRIDGE:
		guns.append({"n": "%d" % int(round(Vehicle.SHELL_DAMAGE)), "word": "MAIN GUN", 
			"note": "on men inside %s m, nothing past %s m" % [_m(Vehicle.SHELL_LETHAL), _m(Vehicle.SHELL_BLAST)]})
		guns.append({"n": "%d / %d / %d" % [_hits(Vehicle.MAX_HP, Vehicle.SHELL_ARMOUR), 
				_hits(Vehicle.MAX_HP, Vehicle.SHELL_ARMOUR * Vehicle.FACE_SIDE), 
				_hits(Vehicle.MAX_HP, Vehicle.SHELL_ARMOUR * Vehicle.FACE_REAR)], "word": "TO KILL A TANK", 
			"note": "its rounds into the front, the flank, the rear"})
		guns.append({"n": "%.1f s" % (Vehicle.RELOAD * float(Veterancy.GUN_RELOAD_MUL[g])), "word": "RELOAD", 
			"note": "laid in %.2f s; men out to %d m, hulls to %d m" % [Vehicle.AIM_TIME * float(Veterancy.GUN_AIM_MUL[g]), 
				int(Vehicle.GUN_RANGE), int(Vehicle.HULL_RANGE)], "key": "reload"})
		guns.append(_mg_line("COAX", Vehicle.MG_DAMAGE, Vehicle.COAX_INTERVAL, Vehicle.COAX_BELT, 
			Vehicle.COAX_RELOAD, Vehicle.COAX_RANGE))
	elif v.is_ifv():
		guns.append({"n": "%d" % int(round(Grenade.MAX_DAMAGE * CannonShell.DAMAGE_F)), "word": "CANNON", 
			"note": "a %s m burst, %d rpm, %d a magazine, out to %d m" % [
				_m(Grenade.BLAST * CannonShell.BLAST_F), int(round(60.0 / Vehicle.IFV_RATE)), Vehicle.IFV_MAG, 
				int(Vehicle.IFV_RANGE)]})
		if k == Vehicle.Kind.BMP and Vehicle.BMP_GUNS.on:
			guns.append({"n": "%d s" % int(Vehicle.BMP_GUNS.MAIN_RELOAD), "word": "100 MM", 
				"note": "a big fragmentation round at bunched or dug-in men, works and thin hulls, out to %d m"\
				%int(Vehicle.BMP_GUNS.MAIN_REACH)})
		if k == Vehicle.Kind.BRADLEY or (k == Vehicle.Kind.BMP and Vehicle.BMP_GUNS.on):
			guns.append({"n": "%d s" % int(Vehicle.TOW_RELOAD), "word": "TOW" if k == Vehicle.Kind.BRADLEY else "GUN MISSILE", 
				"note": "a tank takes %d front, %d flank, %d rear; out to %d m" % [
					_hits(Vehicle.MAX_HP, Vehicle.TOW_ARMOUR), _hits(Vehicle.MAX_HP, Vehicle.TOW_ARMOUR * Vehicle.FACE_SIDE), 
					_hits(Vehicle.MAX_HP, Vehicle.TOW_ARMOUR * Vehicle.FACE_REAR), int(Vehicle.tow_reach())]})
	elif v.is_mrap():
		guns.append(_mg_line("HEAVY GUN", float(Vehicle.MRAP.GUN[k].damage), float(Vehicle.MRAP.GUN[k].interval), 
			Vehicle.MRAP.GUN_BELT, Vehicle.MRAP.GUN_RELOAD, Vehicle.MRAP.GUN_RANGE))
	elif v.is_apc():
		var sp: Dictionary = Vehicle.APC_GUNS.SPEC[k]
		guns.append(_mg_line("HEAVY MG", float(sp["damage"]), float(sp["interval"]), int(sp["belt"]), 
			float(sp["reload"]), float(sp["reach"])))
		if k == Vehicle.Kind.BTR:
			guns.append(_mg_line("COAXIAL MG", float(Vehicle.mg_class(false).damage), Vehicle.APC_GUNS.PKT_INTERVAL, 
				Vehicle.APC_GUNS.PKT_BELT, Vehicle.APC_GUNS.PKT_RELOAD, Vehicle.APC_GUNS.PKT_REACH))
	elif role == Vehicle.Kind.TECHNICAL:
		guns.append(_mg_line("HEAVY GUN", Vehicle.TECH_MG_DAMAGE, Vehicle.TECH_MG_INTERVAL, 
			Vehicle.TECH_MG_BELT, Vehicle.TECH_MG_RELOAD, Vehicle.TECH_MG_RANGE))
	elif role == Vehicle.Kind.APC:
		guns.append(_mg_line("MACHINE GUN", Vehicle.MG_DAMAGE, Vehicle.MG_INTERVAL, Vehicle.MG_BELT, 
			Vehicle.MG_RELOAD, Vehicle.MG_RANGE))
	out["guns"] = guns

	var names: Array = []
	var lay: Array = []
	var rel: Array = []
	var trav: Array = []
	for gg in Veterancy.GRADES:
		names.append(Veterancy.title(f, ServiceRecord.Trade.CREW, gg, true))
		lay.append(Vehicle.AIM_TIME * float(Veterancy.GUN_AIM_MUL[gg]))
		rel.append(Vehicle.RELOAD * float(Veterancy.GUN_RELOAD_MUL[gg]))
		trav.append(rad_to_deg(Vehicle.TRAVERSE) * float(Veterancy.GUN_TRAVERSE_MUL[gg]))
	out["ladder"] = {"names": names, "lay": lay, "reload": rel, "traverse": trav, 
		"xp_at": Veterancy.XP_AT.duplicate()}
	out["xp"] = lead.xp if lead != null else 0.0
	out["xp_next"] = -1.0 if lead == null or g >= Veterancy.GRADES - 1 else float(Veterancy.XP_AT[g + 1])
	out["has_gun"] = role == Vehicle.Kind.TANK
	return out


static func _mg_line(word: String, dmg: float, interval: float, belt: int, _reload: float, 
		reach: float) -> Dictionary:
	return {"n": "%d" % int(round(dmg)), "word": word, 
		"note": "%d hits to down, %d rpm, belt of %d, out to %d m" % [
			int(ceil(Soldier.MAX_HP / dmg - 0.0001)), int(round(60.0 / interval)), belt, int(reach)]}



static func hull_sig(v: Vehicle) -> int:
	if v == null or not is_instance_valid(v):
		return 0
	var lead: ServiceRecord = HULL_READOUT.lead_of(v)
	return hash([v.kind, lead.grade if lead != null else -1, int(v.hp), v.dead])









static func hit_chance(spread: float, d: float, cap: = Vector3.ZERO) -> float:
	if cap == Vector3.ZERO:
		cap = Vector3(BODY_R, BODY_H, CoverPoint.STAND_EYE - 0.28)
	var sh: = maxf(spread * d, 0.0001)
	var sv: = maxf(spread * VERTICAL * d, 0.0001)
	var r: = cap.x
	var h: = cap.y
	var aim: = cap.z
	var steps: = 64
	var dx: = 2.0 * r / float(steps)
	var total: = 0.0
	for i in steps + 1:
		var x: = - r + dx * float(i)
		var half: = sqrt(maxf(r * r - x * x, 0.0))
		var lo: = r - half
		var hi: = h - r + half
		var py: = _phi((hi - aim) / sv) - _phi((lo - aim) / sv)
		var px: = exp(-0.5 * (x / sh) * (x / sh)) / (sh * sqrt(TAU))
		var wgt: = 1.0 if i == 0 or i == steps else (4.0 if i % 2 == 1 else 2.0)
		total += wgt * px * py
	return clampf(total * dx / 3.0, 0.0, 1.0)




static func _phi(z: float) -> float:
	var x: = absf(z) / sqrt(2.0)
	var t: = 1.0 / (1.0 + 0.3275911 * x)
	var y: = 1.0 - (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t\
	+ 0.254829592) * t * exp( - x * x)
	return 0.5 * (1.0 + (y if z >= 0.0 else - y))
