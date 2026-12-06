class_name HullReadout
extends RefCounted










































const NET_HULL_WALK: = preload("res://scripts/core/net_hull_walk.gd")

const DECK_MOUNT: = preload("res://scripts/vehicles/deck_mount.gd")
static var on: bool = not UserArgs.args.has("--nohullcard")
static var marks_on: bool = not UserArgs.args.has("--norearmmark")


enum Phase{NONE, DRIVE, WAIT, LOAD}

enum At{NONE, BASE, TRUCK, PAD}

enum Why{NONE, LINE, SHORT}


enum Arm{GUN, BELT, STORE, WORD}

enum Look{CELLS, DOTS}

enum Plan{TRACKS, WHEELS, AIR}



const KICKER: = ["MAIN BATTLE TANK", "WOUNDED · PRISONERS · AMMUNITION", "LOGISTICS", 
	"ROCKET ARTILLERY", 
	"LIGHT VEHICLE", "SELF-PROPELLED GUN", "GUNSHIP", "MAIN BATTLE TANK", "FIGHTING VEHICLE", 
	"FIGHTING VEHICLE", "AMMUNITION TRUCK", "FACTORY", "MAIN BATTLE TANK", "AIR DEFENCE", 
	"BRIDGE LAYER", "GUNSHIP", "TRANSPORT HELICOPTER", "WOUNDED · PRISONERS · AMMUNITION", 
	"THERMOBARIC ARTILLERY", "ARMOURED PERSONNEL CARRIER", "ARMOURED PERSONNEL CARRIER", 
	"ARMED TROOP CARRIER", "ARMED TROOP CARRIER", 

	"FAST ATTACK VEHICLE", 

	"CONSTRUCTION", 

	"KAMIKAZE · ANTI-TANK", "BALLISTIC MISSILE", 

	"MAIN BATTLE TANK", "ROCKET ARTILLERY"]


const PHOTO_TOOL: = {
	Vehicle.Kind.TANK: CommandLayer.Tool.TANK, Vehicle.Kind.APC: CommandLayer.Tool.APC, 
	Vehicle.Kind.TRUCK: CommandLayer.Tool.TRUCK, Vehicle.Kind.GRAD: CommandLayer.Tool.GRAD, 

	Vehicle.Kind.BM13: CommandLayer.Tool.BM13, 

	Vehicle.Kind.SCUD: CommandLayer.Tool.SCUD, 
	Vehicle.Kind.TECHNICAL: CommandLayer.Tool.TECHNICAL, 
	Vehicle.Kind.ARTILLERY: CommandLayer.Tool.ARTILLERY, Vehicle.Kind.HIND: CommandLayer.Tool.HIND, 
	Vehicle.Kind.LEOPARD: CommandLayer.Tool.LEOPARD, Vehicle.Kind.BMP: CommandLayer.Tool.BMP, 
	Vehicle.Kind.BRADLEY: CommandLayer.Tool.BRADLEY, Vehicle.Kind.AMMO: CommandLayer.Tool.AMMO_TRUCK, 
	Vehicle.Kind.RADAR: CommandLayer.Tool.RADAR, Vehicle.Kind.T90: CommandLayer.Tool.T90, 

	Vehicle.Kind.T72: CommandLayer.Tool.T72, 
	Vehicle.Kind.SAM: CommandLayer.Tool.SAM, Vehicle.Kind.BRIDGE: CommandLayer.Tool.BRIDGE_TANK, 
	Vehicle.Kind.APACHE: CommandLayer.Tool.HIND, Vehicle.Kind.BLACKHAWK: CommandLayer.Tool.BLACKHAWK, 
	Vehicle.Kind.MTLB: CommandLayer.Tool.APC, 
	Vehicle.Kind.TOS: CommandLayer.Tool.TOS, 
	Vehicle.Kind.KOZAK: CommandLayer.Tool.KOZAK, Vehicle.Kind.MAXXPRO: CommandLayer.Tool.MAXXPRO, 
	Vehicle.Kind.STRYKER: CommandLayer.Tool.STRYKER, Vehicle.Kind.BTR: CommandLayer.Tool.BTR, 
	Vehicle.Kind.JEEP: CommandLayer.Tool.JEEP, 
	Vehicle.Kind.EXCAVATOR: CommandLayer.Tool.EXCAVATOR, 
	Vehicle.Kind.UGV: CommandLayer.Tool.UGV, 
}

const LOW: = 0.25

const PKT_FULL: = 60.0

static var _photos: = {}




static var _tally: = {}


static var _wire: = {}
static var _crew: = {}
static var _hits: = {}




static func hull_name(v: Vehicle) -> String:
	if v.kind == Vehicle.Kind.AMMO and v.ammo != null:
		return v.ammo.hull_name()
	return name_of(v.kind, Game.faction_of(v.team))




static func name_of(kind: int, f: int) -> String:

	if kind == Vehicle.Kind.TANK:
		kind = Faction.hull_for(f, kind) if f >= 0 and f < Faction.NAME.size() else Vehicle.Kind.T90
		if kind == Vehicle.Kind.TANK:
			kind = Vehicle.Kind.T90
	match kind:
		Vehicle.Kind.TRUCK:
			return "SUPPLY LORRY"
		Vehicle.Kind.SAM:
			return SamHull.label(f)
		Vehicle.Kind.HIND, Vehicle.Kind.APACHE, Vehicle.Kind.BLACKHAWK:
			return Helicopter.name_for(kind)
		Vehicle.Kind.AMMO:
			return AmmoHull.label(f)
	return String(Vehicle.KIND_NAME[clampi(kind, 0, Vehicle.KIND_NAME.size() - 1)])


static func photo_for(v: Vehicle) -> Texture2D:
	return photo_of(v.kind, Game.faction_of(v.team))



static func photo_of(kind: int, f: int) -> Texture2D:

	if kind == Vehicle.Kind.TANK:
		kind = Faction.hull_for(f, kind) if f >= 0 and f < Faction.NAME.size() else Vehicle.Kind.T90
		if kind == Vehicle.Kind.TANK:
			kind = Vehicle.Kind.T90
	if not PHOTO_TOOL.has(kind):
		return null
	var tool: int = PHOTO_TOOL[kind]
	var key: = tool * 8 + f
	if not _photos.has(key):


		var path: = ""
		for side in [f, Faction.Kind.REBELS, Faction.Kind.RED, Faction.Kind.BLUE]:
			path = RtsSidebar.card_path(tool, side)
			if path != "" and ResourceLoader.exists(path):
				break
		var tex: Texture2D = load(path) as Texture2D if path != ""\
		and ResourceLoader.exists(path) else null
		_photos[key] = tex
		if tex != null:

			Dossier._crops[tex] = Dossier.CROP_HULL
	return _photos[key]


static func plan_of(v: Vehicle) -> int:
	if v.heli != null:
		return Plan.AIR
	if int(Vehicle.TYRES[v.kind]) > 0:
		return Plan.WHEELS
	return Plan.TRACKS



static func turreted(kind: int) -> bool:
	return kind in [Vehicle.Kind.TANK, Vehicle.Kind.LEOPARD, Vehicle.Kind.T90, Vehicle.Kind.T72, Vehicle.Kind.BMP, 
		Vehicle.Kind.BRADLEY, Vehicle.Kind.SAM, Vehicle.Kind.ARTILLERY, Vehicle.Kind.APC, 
		Vehicle.Kind.MTLB, Vehicle.Kind.TOS, Vehicle.Kind.STRYKER, Vehicle.Kind.BTR]






static func crew_of(v: Vehicle) -> Array:
	if v.net_puppet:
		return _crew.get(v.get_instance_id(), [])
	if v.heli != null:
		return v.heli.aircrew
	return v.crew.records if v.crew != null else []




static func lead_of(v: Vehicle) -> ServiceRecord:
	var recs: = crew_of(v)
	if v.heli == null and recs.size() > VehicleCrew.GUNNER and recs[VehicleCrew.GUNNER] != null:
		return recs[VehicleCrew.GUNNER]
	var best: ServiceRecord = null
	for r in recs:
		if r != null and (best == null or (r as ServiceRecord).xp > best.xp):
			best = r
	return best


static func seat_word(v: Vehicle, role: int) -> String:
	if v.heli != null:
		return "PILOT" if role == 0 else "GUNNER"
	if v.kind == Vehicle.Kind.RADAR and role == VehicleCrew.GUNNER:
		return "OPERATOR"
	return String(VehicleCrew.ROLE_NAME[clampi(role, 0, VehicleCrew.ROLE_NAME.size() - 1)])







static func credit(from, victim_team: int, hull: bool) -> void :
	var v: = _hull_of(from)
	if v == null or v.team == victim_team:
		return
	var id: = v.get_instance_id()
	var t: Array = _tally.get(id, [0, 0])
	t[1 if hull else 0] = int(t[1 if hull else 0]) + 1
	_tally[id] = t


static func _hull_of(from) -> Vehicle:
	for _hop in 4:
		if from == null or not is_instance_valid(from):
			return null
		if from is Vehicle:
			return from as Vehicle
		if from is Soldier:
			return null
		var by = null
		for key in [&"shooter", &"thrower", &"operator"]:
			var o = from.get(key)
			if o != null and is_instance_valid(o) and o != from:
				by = o
				break
		from = by
	return null



static func tally_of(v: Vehicle) -> Array:
	var id: = v.get_instance_id()
	var t: Array = _tally.get(id, [0, 0])
	var hits: int = int(_hits.get(id, v.hits_taken)) if v.net_puppet else v.hits_taken
	return [int(t[0]), int(t[1]), hits]



static func forget() -> void :
	_tally.clear()
	_wire.clear()
	_crew.clear()
	_hits.clear()








static func rearm(v: Vehicle) -> Dictionary:
	var st: = {"phase": Phase.NONE, "frac": 0.0, "left": 0.0, "at": At.NONE, "why": Why.NONE, 
		"have": 0, "need": 0}
	if v == null or not is_instance_valid(v) or v.dead:
		return st
	if v.net_puppet:
		return _rearm_wire(v, st)
	if v.heli != null:
		var h: Helicopter = v.heli
		var left: = h.rearm_left()
		if h.rearm_short and h.state == Helicopter.State.GROUNDED:
			st.phase = Phase.WAIT
			st.at = At.PAD
			st.why = Why.SHORT
			st.need = int(h.rearm_cost())
		elif left > 0.0:
			st.phase = Phase.LOAD
			st.at = At.PAD
			st.left = left
			st.frac = clampf(1.0 - left / Helicopter.REARM_TIME, 0.0, 1.0)
		elif h._going_home:
			st.phase = Phase.DRIVE
			st.at = At.PAD
		return st
	if v.launcher != null:
		var L: GradLauncher = v.launcher
		var heavy: = L is HeavyArtilleryLauncher
		if L.state == GradLauncher.State.REARM_DRIVE:
			st.phase = Phase.DRIVE
			st.at = At.BASE
		elif L.state == GradLauncher.State.REARM_LOAD:

			var full: float = HeavyArtilleryLauncher.REARM_TIME_HEAVY if heavy else L._rack_rearm_time()
			var cost: float = HeavyArtilleryLauncher.REARM_CRATES_HEAVY if heavy\
			else L._rack_rearm_crates()

			if L is TosLauncher:
				full = TosLauncher.TOS_REARM_TIME
				cost = TosLauncher.TOS_REARM_CRATES
			st.at = At.BASE
			_load_or_wait(st, L._nearest_fob(), L, cost, L._rearm_t, full)
		return st
	if v.aad != null and v.aad.state == AirDefence.State.REARM:
		var a: AirDefence = v.aad
		var src: Object = a._supply_near()
		var full: = float(a.spec["reload_time"])
		if src == null:
			st.phase = Phase.DRIVE
			st.at = At.BASE
		elif src is Fob:
			st.at = At.BASE
			_load_or_wait(st, src as Fob, a, float(a.spec["reload_crates"]), a._rearm_t, full)
		else:


			st.at = At.TRUCK if src is Vehicle else At.NONE
			st.phase = Phase.LOAD
			st.left = a._rearm_t
			st.frac = clampf(1.0 - a._rearm_t / maxf(full, 0.01), 0.0, 1.0)
		return st


	if v.hull_ammo != null:
		var ha = v.hull_ammo
		if int(ha.phase) != 0:
			st.phase = int(ha.phase)
			st.at = int(ha.at)
			st.why = int(ha.why)
			st.left = float(ha.left)
			st.frac = clampf(1.0 - float(ha.left) / maxf(float(ha.full_t), 0.01), 0.0, 1.0)
			st.need = int(ceil(float(ha.cost)))
			var src = ha._src
			if not is_instance_valid(src):
				st.have = 0
			elif src is Fob:
				st.have = (src as Fob).crates()
			elif src is Vehicle and (src as Vehicle).ammo != null:
				st.have = int(floor(float((src as Vehicle).ammo.stock)))
		return st
	if v.ammo != null:
		var am: AmmoTruck = v.ammo
		if am.state == AmmoTruck.State.TO_BASE:
			st.phase = Phase.DRIVE
			st.at = At.BASE
		elif am.state == AmmoTruck.State.LOADING:
			st.phase = Phase.LOAD
			st.at = At.BASE
			st.left = maxf(AmmoTruck.LOAD_TIME - am._load_t, 0.0)
			st.frac = clampf(am._load_t / AmmoTruck.LOAD_TIME, 0.0, 1.0)
	return st





static func _load_or_wait(st: Dictionary, f: Fob, who: Object, cost: float, t: float, 
		full: float) -> void :
	var why: = Why.NONE
	if f != null and is_instance_valid(f):
		if SupplyNet.rule_on("--oldfobammo"):
			var mine = f._reload_line.get(who.get_instance_id())
			var now: = Engine.get_physics_frames()
			if mine is Array:
				for e in f._reload_line.values():
					if now - int(e[1]) <= Fob.LINE_FORGET and int(e[0]) < int(mine[0]):
						why = Why.LINE
						break
		if why == Why.NONE and f.ammo - OutpostFight.keeps(f, who, cost) < cost:
			why = Why.SHORT
		st.have = f.crates()
		st.need = int(ceil(cost))
	if why != Why.NONE:
		st.phase = Phase.WAIT
		st.why = why
		return
	st.phase = Phase.LOAD
	st.left = t
	st.frac = clampf(1.0 - t / maxf(full, 0.01), 0.0, 1.0)


static func _rearm_wire(v: Vehicle, st: Dictionary) -> Dictionary:
	var w: Dictionary = _wire.get(v.get_instance_id(), {})
	if w.is_empty():

		if v.heli != null:
			if v.heli.rearm_short and v.heli.state == Helicopter.State.GROUNDED:
				st.phase = Phase.WAIT
				st.at = At.PAD
				st.why = Why.SHORT
				st.need = int(v.heli.rearm_cost())
			elif v.heli.rearm_left() > 0.0:
				st.phase = Phase.LOAD
				st.at = At.PAD
				st.left = v.heli.rearm_left()
				st.frac = clampf(1.0 - st.left / Helicopter.REARM_TIME, 0.0, 1.0)
		return st
	var fl: = int(w.get("flags", 0))
	st.phase = (fl >> 1) & 3
	st.at = (fl >> 3) & 3
	st.why = (fl >> 5) & 3
	st.frac = float(w.get("rp", 0)) / 255.0
	st.left = float(w.get("left", 0))
	st.have = int(w.get("have", 0))
	if st.why == Why.SHORT:

		st.need = (int(w.get("ls", 0)) & 15) if v.hull_ammo != null else _cost_of(v)
	return st




static func _cost_of(v: Vehicle) -> int:
	if v.heli != null:
		return int(v.heli.rearm_cost())
	if v.launcher is TosLauncher:
		return int(ceil(TosLauncher.TOS_REARM_CRATES))
	if v.launcher != null:
		return int(ceil(HeavyArtilleryLauncher.REARM_CRATES_HEAVY if v.launcher is HeavyArtilleryLauncher
			else (v.launcher as GradLauncher)._rack_rearm_crates()))
	if v.aad != null:
		return int(ceil(float(v.aad.spec["reload_crates"])))
	return 0




static func rearm_words(st: Dictionary) -> Array:
	match int(st.phase):
		Phase.LOAD:
			var s: = int(ceil(float(st.left)))
			return ["RE-ARMING", "%d:%02d" % [s / 60, s % 60]]
		Phase.WAIT:
			if int(st.why) == Why.LINE:
				return ["IN LINE AT THE BASE", ""]
			if int(st.at) == At.PAD:
				return ["WAITING FOR SUPPLY", "%d" % int(st.need)]
			return ["WAITING FOR CRATES", "%d / %d" % [int(st.have), int(st.need)]
				if int(st.need) > 0 else ""]
		Phase.DRIVE:
			match int(st.at):
				At.PAD:
					return ["TO THE PAD TO RE-ARM", ""]
				At.TRUCK:
					return ["TO A TRUCK TO RE-ARM", ""]
			return ["TO A BASE TO RE-ARM", ""]
	return ["", ""]





static func gun_reload(v: Vehicle) -> float:
	if v.launcher is HeavyArtilleryLauncher:
		return HeavyArtilleryLauncher.RELOAD_TIME
	var g: = 0
	var r: = lead_of(v)
	if r != null and r.trade == ServiceRecord.Trade.CREW:
		g = clampi(r.grade, 0, Veterancy.GRADES - 1)
	return Vehicle.RELOAD * float(Veterancy.GUN_RELOAD_MUL[g])


static func belt_size(v: Vehicle) -> int:
	match Vehicle.ROLE[v.kind]:
		Vehicle.Kind.TANK:
			return Vehicle.COAX_BELT
		Vehicle.Kind.TECHNICAL:
			return v._mg_cap
	if v.is_ifv():
		return Vehicle.IFV_MAG
	if v.is_apc():
		return int(Vehicle.APC_GUNS.SPEC[v.kind]["belt"])
	return Vehicle.MG_BELT




static func guns(v: Vehicle) -> Dictionary:
	if v.net_puppet:
		var w: Dictionary = _wire.get(v.get_instance_id(), {})
		var sec: = int(w.get("sec", 255))
		return {"main": float(w.get("main", 0)) * 0.25, "belt": float(sec & 127) / 127.0, 
			"changing": (sec & 128) != 0 and not w.is_empty(), "tow": float(w.get("tow", 0)) * 0.25, 
			"engaging": (int(w.get("flags", 0)) & 1) != 0}
	var main: = v._reload_t
	if v.launcher is HeavyArtilleryLauncher:
		main = (v.launcher as HeavyArtilleryLauncher)._reload_left


	if v.bmp_guns != null:
		main = v.bmp_guns._main_t
	elif v.apc_gun != null and v.apc_gun.pkt_cls != null:
		main = PKT_FULL * float(v.apc_gun.pkt_belt) / float(Vehicle.APC_GUNS.PKT_BELT)
	var size: = belt_size(v)
	return {"main": maxf(main, 0.0), "belt": clampf(float(v._mg_belt) / float(maxi(size, 1)), 0.0, 1.0), 
		"changing": v._mg_belt <= 0 and v._mg_reload > 0.0, 
		"tow": maxf(v._tow_t, 0.0) if v.kind == Vehicle.Kind.BRADLEY or v.kind == Vehicle.Kind.BMP else 0.0, 
		"engaging": v._target != null or v.attack_hull != null or v.attack_man != null
			or v._ifv_hull != null or v._mg_target != null}






static func stores(v: Vehicle) -> Dictionary:
	if v == null or not is_instance_valid(v) or v.hull_ammo == null:
		return {"has": false}
	var ha = v.hull_ammo
	var size: = maxi(int(ha.feed()), 1)
	return {"has": true, "shells": int(ha.shells), "shells_max": int(ha.shells_max), 
		"belts": int(ceil(float(ha.stow) / float(size))), "belts_max": int(ha.stow_max) / size, 
		"tows": int(ha.tows), "tows_max": int(ha.tows_max), "auto": bool(ha.auto), 
		"save": bool(ha.save), "dry": bool(ha.dry()) and int(ha.phase) == 0}




static func _belts(sw: Dictionary, word: String, loading: float) -> Dictionary:
	return {"word": word, "arm": Arm.STORE, "n": int(sw.belts), "max": int(sw.belts_max), 
		"look": Look.CELLS, "fill": loading}








static func arms(v: Vehicle, st: Dictionary) -> Array:
	var out: Array = []
	var gs: = guns(v)
	var loading: float = float(st.frac) if int(st.phase) == Phase.LOAD else 0.0
	var role: int = Vehicle.ROLE[v.kind]



	var sw: = stores(v)
	var stowed: = bool(sw.get("has", false))
	if role == Vehicle.Kind.TANK:

		out.append({"word": "MAIN GUN", "arm": Arm.GUN, "left": float(gs.main), 
			"full": gun_reload(v), "empty": stowed and int(sw.shells) <= 0})
		if stowed:
			out.append({"word": "ROUNDS", "arm": Arm.STORE, "n": int(sw.shells), 
				"max": int(sw.shells_max), "look": Look.DOTS if int(sw.shells_max) > 12 else Look.CELLS, 
				"fill": loading})
		if Vehicle.coax_on:
			out.append({"word": "COAXIAL MG", "arm": Arm.BELT, "frac": float(gs.belt), 
				"changing": bool(gs.changing)})
			if stowed:
				out.append(_belts(sw, "BELTS", loading))
	elif v.kind == Vehicle.Kind.APC or v.is_apc() or Vehicle.ROLE[v.kind] == Vehicle.Kind.TECHNICAL:
		out.append({"word": "HEAVY MG", "arm": Arm.BELT, "frac": float(gs.belt), 
			"changing": bool(gs.changing)})
		if stowed:
			out.append(_belts(sw, "BELTS", loading))
		if v.kind == Vehicle.Kind.BTR:
			out.append({"word": "COAXIAL MG", "arm": Arm.BELT, 
				"frac": clampf(float(gs.main) / PKT_FULL, 0.0, 1.0), "changing": float(gs.main) <= 0.0})
	elif v.is_ifv():
		out.append({"word": "CANNON", "arm": Arm.BELT, "frac": float(gs.belt), 
			"changing": bool(gs.changing)})
		if stowed:
			out.append(_belts(sw, "MAGAZINES", loading))
		if v.kind == Vehicle.Kind.BMP and Vehicle.BMP_GUNS.on:
			out.append({"word": "100 MM GUN", "arm": Arm.GUN, "left": float(gs.main), 
				"full": Vehicle.BMP_GUNS.MAIN_RELOAD, "empty": stowed and int(sw.shells) <= 0})
			if stowed:
				out.append({"word": "ROUNDS", "arm": Arm.STORE, "n": int(sw.shells), 
					"max": int(sw.shells_max), "look": Look.CELLS, "fill": loading})
		if v.kind == Vehicle.Kind.BRADLEY or (v.kind == Vehicle.Kind.BMP and Vehicle.BMP_GUNS.on):
			out.append({"word": "TOW MISSILE" if v.kind == Vehicle.Kind.BRADLEY else "GUN MISSILE", 
				"arm": Arm.GUN, "left": float(gs.tow), 
				"full": Vehicle.TOW_RELOAD, "empty": stowed and int(sw.tows_max) > 0
					and int(sw.tows) <= 0})
			if stowed and int(sw.tows_max) > 0:
				out.append({"word": "MISSILES", "arm": Arm.STORE, "n": int(sw.tows), 
					"max": int(sw.tows_max), "look": Look.CELLS, "fill": loading})
	if v.launcher != null:
		var heavy: = v.launcher is HeavyArtilleryLauncher


		var mx: int = v.launcher.full_rounds()
		if heavy:
			out.append({"word": "MAIN GUN", "arm": Arm.GUN, "left": float(gs.main), 
				"full": HeavyArtilleryLauncher.RELOAD_TIME})
		out.append({"word": "SHELLS" if heavy else "ROCKETS", "arm": Arm.STORE, 
			"n": v.launcher.rounds, "max": mx, "look": Look.CELLS if heavy else Look.DOTS, 
			"fill": loading})
	if v.aad != null and v.aad.spec.get("guns", false):

		out.append({"word": "35 MM", "arm": Arm.BELT, 
			"frac": float(v.aad.rounds) / maxf(float(v.aad.spec["rounds"]), 1.0)})
	elif v.aad != null:
		out.append({"word": "MISSILES", "arm": Arm.STORE, "n": v.aad.rounds, 
			"max": int(v.aad.spec["rounds"]), "look": Look.CELLS, "fill": loading})
	if v.heli != null:
		var h: Helicopter = v.heli
		if h.hellfires_max > 0:
			out.append({"word": "HELLFIRE", "arm": Arm.STORE, "n": h.hellfires, 
				"max": h.hellfires_max, "look": Look.CELLS, "fill": loading})
		if h.rockets_max > 0 and h.door_gun == null:
			out.append({"word": "ROCKETS", "arm": Arm.STORE, "n": h.rockets, "max": h.rockets_max, 
				"look": Look.DOTS, "fill": loading})
		if Helicopter.flares_on:
			out.append({"word": "FLARES", "arm": Arm.STORE, "n": h.flares, 
				"max": Helicopter.FLARE_SALVOS, "look": Look.CELLS, "fill": loading})
	if v.ammo != null:
		out.append({"word": "CRATES", "arm": Arm.STORE, "n": int(v.ammo.stock), 
			"max": int(AmmoTruck.stock_max()), "look": Look.CELLS, "fill": 0.0})
		if v.ammo.tubes_max() > 0:
			out.append({"word": "LAUNCHERS", "arm": Arm.STORE, "n": v.ammo.tubes, 
				"max": v.ammo.tubes_max(), "look": Look.DOTS, "fill": loading})
	if v.crates != null:
		out.append({"word": "CRATES", "arm": Arm.STORE, "n": v.crates.stock, 
			"max": v.crates.cap, "look": Look.CELLS, "fill": 0.0})
	if v.bridger != null:
		var has: = v.bridger.has_bridge()
		out.append({"word": "BRIDGE", "arm": Arm.WORD, "say": "ABOARD" if has else "LAID", 
			"tone": Dossier.Tone.QUIET if has else Dossier.Tone.WARN})


	if v.bay != null and (v.bay.inside_capacity() > 0 or Vehicle.OPEN_LORRY.is_open(v)):
		out.append({"word": "CABIN", "arm": Arm.WORD, "say": "%d / %d" % [v.bay.aboard(), 
			v.bay.inside_capacity() + v.bay.top_capacity()], "tone": Dossier.Tone.QUIET})


	if DECK_MOUNT.racked(v):
		out.append({"word": "ROCKET RACK", "arm": Arm.STORE, "n": DECK_MOUNT.rounds(v), "max": DECK_MOUNT.RACK, 
			"look": Look.CELLS, "fill": 0.0})
	return out





static func harm(v: Vehicle) -> Array:
	var out: Array = []
	if v.heli != null:
		if v.heli._damaged:
			out.append(["DAMAGED", Dossier.Tone.WARN, "FLYING HOME" if v.heli._going_home else ""])
		return out
	var mend: = "ENGINEER AT WORK" if _fitter(v) else "NEEDS AN ENGINEER"
	if v.tracks_dead or v.track_gone[0] or v.track_gone[1]:
		out.append(["IMMOBILISED" if v.tracks_dead else "TRACK OFF", Dossier.Tone.BAD, mend])
	elif v.shedding():
		out.append(["TRACK COMING OFF", Dossier.Tone.WARN, ""])
	elif int(v.tyres_gone[0]) + int(v.tyres_gone[1]) > 0:
		var n: int = int(v.tyres_gone[0]) + int(v.tyres_gone[1])
		out.append(["%d TYRE%s BLOWN" % [n, "S" if n > 1 else ""], Dossier.Tone.WARN, mend])
	if v.crew != null:
		for role in v.crew.seats():
			if bool(v.crew.alive[role]):
				continue
			var coming: bool = not v.net_puppet and v.crew.filler[role] != null\
			and is_instance_valid(v.crew.filler[role])
			var what: = "NO DRIVER"
			if role == VehicleCrew.GUNNER:
				what = "GUN SILENT" if Vehicle.ROLE[v.kind] in [Vehicle.Kind.TANK, Vehicle.Kind.APC, 
					Vehicle.Kind.SAM, Vehicle.Kind.ARTILLERY] or v.is_mrap() else "NO " + seat_word(v, role)
			out.append([what, Dossier.Tone.BAD, "A MAN IS COMING" if coming else ""])
	return out




static func _fitter(v: Vehicle) -> bool:
	if v.net_puppet:
		return (int((_wire.get(v.get_instance_id(), {}) as Dictionary).get("flags", 0)) & 128) != 0
	return v.has_meta(&"fitter") and v.get_meta(&"fitter") != null\
	and is_instance_valid(v.get_meta(&"fitter"))





static func plan(v: Vehicle) -> Dictionary:
	var seats: Array = []
	if v.heli != null:
		for r in crew_of(v):
			seats.append(1 if r != null else 2)
		while seats.size() < 2:
			seats.append(1)
	elif v.crew != null:
		for role in 2:
			if role >= v.crew.seats():
				seats.append(0)
			elif bool(v.crew.alive[role]):
				seats.append(1)
			else:
				seats.append(3 if not v.net_puppet and v.crew.filler[role] != null else 2)
	var tr: Array = [0, 0]
	for side in 2:
		if bool(v.track_gone[side]):
			tr[side] = 2
		elif v.shedding() and v._shed_side == side:
			tr[side] = 1
	if v.tracks_dead and tr[0] == 0 and tr[1] == 0:
		tr = [2, 2]
	return {"shape": plan_of(v), "turret": turreted(v.kind), "kind": v.kind, "track": tr, 
		"tyres": int(Vehicle.TYRES[v.kind]), "blown": [int(v.tyres_gone[0]), int(v.tyres_gone[1])], 
		"seats": seats, "rotor": v.heli != null and v.heli.door_gun == null}






static func doing(v: Vehicle, st: Dictionary) -> Array:
	var rw: = rearm_words(st)
	if String(rw[0]) != "":
		return [rw[0], Dossier.Tone.WARN if int(st.phase) == Phase.WAIT else Dossier.Tone.CALM]
	if v.heli != null:
		match v.heli.state:
			Helicopter.State.CRASHING:
				return ["GOING DOWN", Dossier.Tone.BAD]
			Helicopter.State.GROUNDED:
				return ["ON THE GROUND", Dossier.Tone.CALM]
	if v.launcher != null:
		var L: GradLauncher = v.launcher
		if L is HeavyArtilleryLauncher:
			var hl: = L as HeavyArtilleryLauncher
			if hl._stance == HeavyArtilleryLauncher.Stance.DEPLOYING:
				return ["DEPLOYING", Dossier.Tone.CALM]
			if hl._stance == HeavyArtilleryLauncher.Stance.PACKING:
				return ["PACKING UP", Dossier.Tone.CALM]
		match L.state:
			GradLauncher.State.LAYING:

				if L.stuck_why() != "":
					return ["HOLDING FIRE" if L.stuck_why() == "MASKED" else "CANNOT LAY", Dossier.Tone.BAD]
				return ["LAYING", Dossier.Tone.CALM]
			GradLauncher.State.FIRING:

				if L.stuck_why() == "MASKED":
					return ["HOLDING FIRE", Dossier.Tone.BAD]
				return ["FIRING", Dossier.Tone.CALM]
			GradLauncher.State.STOWING:
				return ["PACKING UP", Dossier.Tone.CALM]
		if L.rounds <= 0:
			return ["EMPTY", Dossier.Tone.WARN]
		if L is HeavyArtilleryLauncher and (L as HeavyArtilleryLauncher)._stance\
		== HeavyArtilleryLauncher.Stance.DEPLOYED:
			return ["DEPLOYED", Dossier.Tone.CALM]
	if v.aad != null and v.aad.lock_k > 0.0:
		return ["LOCKED ON" if v.aad.lock_k >= 0.99 else "LOCKING ON", Dossier.Tone.CALM]
	if v.ammo != null:
		match v.ammo.state:
			AmmoTruck.State.DEPLOYED:
				return ["ISSUING", Dossier.Tone.CALM]
			AmmoTruck.State.RETURNING:
				return ["RETURNING", Dossier.Tone.CALM]
	if v.radar != null:
		match v.radar.state:
			RadarTruck.State.SETTING_UP:
				return ["SETTING UP", Dossier.Tone.CALM]
			RadarTruck.State.DEPLOYED:
				return ["DEPLOYED", Dossier.Tone.CALM]
			RadarTruck.State.PACKING:
				return ["PACKING UP", Dossier.Tone.CALM]
	if v.bridger != null and v.bridger.state != BridgeLayer.State.CARRY:
		return [v.bridger.status_words(), Dossier.Tone.CALM]

	if v.is_digger():
		return [DiggerWork.status_of(v), Dossier.Tone.CALM]

	if bool(stores(v).get("dry", false)):
		return ["OUT OF AMMUNITION", Dossier.Tone.BAD]
	if bool(guns(v).engaging):
		return ["ENGAGING", Dossier.Tone.CALM]


	if v.hull_walk != null and v.has_orders():
		return ["WAITING FOR ITS MEN" if bool(v.hull_walk.holding) else "AT THE MEN'S PACE", Dossier.Tone.CALM]

	if v.net_puppet and v.has_orders():
		var walk_told: int = NET_HULL_WALK.card(v)
		if walk_told > 0:
			return ["WAITING FOR ITS MEN" if walk_told == 2 else "AT THE MEN'S PACE", Dossier.Tone.CALM]
	if v.has_orders():
		return ["MOVING", Dossier.Tone.CALM]
	return ["HOLDING", Dossier.Tone.CALM]





static func vm(v: Vehicle, game: Node) -> Dictionary:
	var f: = Game.faction_of(v.team)
	var air: = v.heli != null
	var kicker: Array = [String(KICKER[clampi(v.kind, 0, KICKER.size() - 1)])]
	var sq: Squad = CommandLayer.SQUAD_BOOK.squad_of_hull(game, v)
	if sq != null and sq.callsign > 0:
		kicker.append("SQUAD %d" % sq.callsign)
	var st: = rearm(v)
	var d: = doing(v, st)
	var out: = {"id": v.get_instance_id(), "kind": v.kind, "faction": f, "air": air, 
		"kicker": kicker, "name": hull_name(v), "photo": photo_for(v), 
		"hp": clampf(v.hp / maxf(v.max_hp(), 1.0), 0.0, 1.0), 
		"hp_word": "AIRFRAME" if air else "HULL", "plan": plan(v), "harm": harm(v), 
		"arms": arms(v, st), "rearm": st, "word": d[0], "tone": d[1], 
		"watching": game != null and game.has_method("camera_follow_target")
			and game.camera_follow_target() == v}
	var t: = tally_of(v)
	out["stats"] = [[str(t[0]), "DOWN"], [str(t[1]), "HULLS"], [str(t[2]), "HITS TAKEN"]]


	var lead: = lead_of(v)
	if lead != null:
		var top: = lead.grade >= Veterancy.GRADES - 1
		var ladder: Array = []
		for g in Veterancy.GRADES:
			ladder.append(Veterancy.title(lead.faction, lead.trade, g, true))
		out["grade"] = lead.grade
		out["rank"] = lead.title(false)
		out["xp"] = "%d XP" % int(lead.xp) if top else "%d / %d XP" % [int(lead.xp), 
			int(Veterancy.XP_AT[lead.grade + 1])]
		out["ladder"] = ladder
		out["level"] = float(lead.grade) + (0.0 if top else lead.progress())
		out["nick"] = lead.nick
		out["lead_air"] = lead.trade == ServiceRecord.Trade.AIR
	var crew: Array = []
	var recs: = crew_of(v)
	var n: int = recs.size() if air else (v.crew.seats() if v.crew != null else 0)
	for role in n:
		var r = recs[role] if role < recs.size() else null
		var row: = {"seat": seat_word(v, role), "lead": r != null and r == lead}
		if r != null:
			var rec: = r as ServiceRecord
			row["grade"] = rec.grade
			row["faction"] = rec.faction
			row["air"] = rec.trade == ServiceRecord.Trade.AIR
			row["rank"] = rec.title(true)
			row["name"] = rec.call_name()
		else:
			row["name"] = ""
			row["empty"] = v.crew != null and role < v.crew.alive.size() and not bool(v.crew.alive[role])
		crew.append(row)
	out["crew"] = crew
	return out






static func wired(v: Vehicle, game: Node) -> bool:
	return (on or marks_on) and game != null and game.has_method("human_team")\
	and bool(game.human_team(v.team))



static func net_pack(v: Vehicle, b: StreamPeerBuffer) -> void :
	var gs: = guns(v)
	var st: = rearm(v)
	b.put_u8(clampi(roundi(float(gs.main) * 4.0), 0, 255))
	b.put_u8(clampi(roundi(float(gs.belt) * 127.0), 0, 127) | (128 if bool(gs.changing) else 0))
	b.put_u8(clampi(roundi(float(gs.tow) * 4.0), 0, 255))
	b.put_u8((1 if bool(gs.engaging) else 0) | (int(st.phase) << 1) | (int(st.at) << 3)
		| (int(st.why) << 5) | (128 if _fitter(v) else 0))
	b.put_u8(clampi(roundi(float(st.frac) * 255.0), 0, 255))
	b.put_u8(clampi(int(ceil(float(st.left))), 0, 255))
	var ha = v.hull_ammo


	if v.launcher != null:
		b.put_u8(clampi(v.launcher.rounds, 0, 255))

		var lst: int = clampi(v.launcher.state, 0, 15)
		if v.launcher.has_method(&"stuck_why") and v.launcher.stuck_why() != "":
			lst = GradLauncher.NET_MASKED if v.launcher.stuck_why() == "MASKED" else GradLauncher.NET_STUCK
		b.put_u8(lst | (clampi(int(st.have), 0, 15) << 4))
	elif ha != null:
		b.put_u8(clampi(int(ha.shells), 0, 255))
		b.put_u8(clampi(int(st.need), 0, 15) | (clampi(int(st.have), 0, 15) << 4))
	else:
		b.put_u8(0)
		b.put_u8(clampi(int(st.have), 0, 15) << 4)

	if ha != null:
		var sw: = stores(v)
		b.put_u8(clampi(int(sw.belts), 0, 15) | (clampi(int(sw.tows), 0, 15) << 4))
		b.put_u8(1 | (2 if bool(ha.auto) else 0) | (4 if bool(ha.save) else 0)
			| (8 if bool(sw.dry) else 0))
	else:
		b.put_u8(0)
		b.put_u8(0)


static func net_unpack(b: StreamPeerBuffer) -> Dictionary:
	return {"main": b.get_u8(), "sec": b.get_u8(), "tow": b.get_u8(), "flags": b.get_u8(), 
		"rp": b.get_u8(), "left": b.get_u8(), "rounds": b.get_u8(), "ls": b.get_u8(), 
		"stow": b.get_u8(), "ho": b.get_u8()}





static func net_apply(v: Vehicle, d: Dictionary) -> void :
	var ls: = int(d.get("ls", 0))
	d["have"] = ls >> 4
	_wire[v.get_instance_id()] = d
	if v.launcher != null:
		v.launcher.rounds = int(d.get("rounds", 0))
		var lstate: int = ls & 15
		if v.launcher.get("net_stuck") != null:
			v.launcher.net_stuck = 1 if lstate == GradLauncher.NET_STUCK else (2 if lstate == GradLauncher.NET_MASKED else 0)
			if lstate == GradLauncher.NET_STUCK:
				lstate = GradLauncher.State.LAYING
			elif lstate == GradLauncher.NET_MASKED:
				lstate = GradLauncher.State.FIRING
		v.launcher.state = lstate


	var ha = v.hull_ammo
	var ho: = int(d.get("ho", 0))
	if ha != null and (ho & 1) != 0:
		ha.shells = int(d.get("rounds", 0))
		ha.stow = (int(d.get("stow", 0)) & 15) * int(ha.feed())
		ha.tows = int(d.get("stow", 0)) >> 4
		ha.net_dry = (ho & 8) != 0
		if Time.get_ticks_msec() >= int(ha.hold_until):
			ha.auto = (ho & 2) != 0
			ha.save = (ho & 4) != 0




static func crew_net(v: Vehicle) -> Dictionary:
	var c: Array = []
	for r in crew_of(v):
		var d: Dictionary = (r as ServiceRecord).to_net() if r != null else {}

		d.erase("dd")
		c.append(d)
	var t: = tally_of(v)
	return {"c": c, "d": t[0], "h": t[1], "x": t[2]}


static func crew_sig(v: Vehicle) -> int:
	var h: = 17
	for r in crew_of(v):
		if r == null:
			h = h * 31 + 7
		else:
			h = h * 31 + (r as ServiceRecord).id * 1009 + (r as ServiceRecord).serial
	var t: = tally_of(v)
	return hash([h, t[0], t[1], t[2]])



static func crew_apply(v: Vehicle, d: Dictionary) -> void :
	var id: = v.get_instance_id()
	var had: Array = _crew.get(id, [])
	var recs: Array = []
	var c: Array = d.get("c", [])
	for i in c.size():
		var cd = c[i]
		if not (cd is Dictionary) or (cd as Dictionary).is_empty():
			recs.append(null)
			continue
		var r: ServiceRecord = had[i] if i < had.size() and had[i] != null else ServiceRecord.new()
		r.from_net(cd)
		recs.append(r)
	_crew[id] = recs
	_tally[id] = [int(d.get("d", 0)), int(d.get("h", 0))]
	_hits[id] = int(d.get("x", 0))
