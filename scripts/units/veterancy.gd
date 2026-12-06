class_name Veterancy
extends RefCounted






























static var enabled: = not UserArgs.args.has("--noveterans")
static var homeward_on: = not UserArgs.args.has("--noveterans")\
and not UserArgs.args.has("--nohomeward")
static var aircrew_on: = not UserArgs.args.has("--noveterans")\
and not UserArgs.args.has("--noaircrew")


const HULL_READOUT: = preload("res://scripts/ui/hull_readout.gd")



const GRADES: = 5





const XP_AT: = [0.0, 15.0, 45.0, 100.0, 180.0]


const RANK_SHORT: = [
	["PVT", "PFC", "CPL", "SGT", "SSG"], 
	["PVT", "EFR", "JR SGT", "SGT", "SR SGT"], 
	["RECRUIT", "FIGHTER", "HARDENED", "VETERAN", "CHIEF"], 
]
const RANK_FULL: = [
	["PRIVATE", "PRIVATE FIRST CLASS", "CORPORAL", "SERGEANT", "STAFF SERGEANT"], 
	["RYADOVOY", "YEFREYTOR", "MLADSHIY SERZHANT", "SERZHANT", "STARSHIY SERZHANT"], 
	["RECRUIT", "FIGHTER", "HARDENED", "VETERAN", "CHIEF"], 
]

const AIR_SHORT: = [
	["2LT", "1LT", "CPT", "MAJ", "LTC"], 
	["LT", "SR LT", "KPT", "MAJ", "LTC"], 
	["RECRUIT", "FIGHTER", "HARDENED", "VETERAN", "CHIEF"], 
]
const AIR_FULL: = [
	["SECOND LIEUTENANT", "FIRST LIEUTENANT", "CAPTAIN", "MAJOR", "LIEUTENANT COLONEL"], 
	["LEYTENANT", "STARSHIY LEYTENANT", "KAPITAN", "MAYOR", "PODPOLKOVNIK"], 
	["RECRUIT", "FIGHTER", "HARDENED", "VETERAN", "CHIEF"], 
]




const REACT_MUL: = [1.0, 0.92, 0.84, 0.74, 0.64]
const DISC_ADD: = [0.0, 0.06, 0.12, 0.18, 0.24]
const AIM_MUL: = [1.0, 0.95, 0.89, 0.83, 0.76]
const SETTLE_MUL: = [1.0, 0.95, 0.88, 0.8, 0.72]
const SIGHT_ADD: = [0.0, 2.0, 4.0, 7.0, 10.0]
const RELOAD_MUL: = [1.0, 0.97, 0.93, 0.89, 0.85]
const STEADY_MUL: = [1.0, 1.06, 1.14, 1.24, 1.35]



const JAM_MUL: = [1.0, 0.72, 0.52, 0.36, 0.24]

const EARS_MUL: = [1.0, 0.88, 0.73, 0.58, 0.42]







const IRREG_AIM: = [1.0, 0.92, 0.827, 0.733, 0.653]
const IRREG_BLIND: = [1.0, 0.855, 0.69, 0.51, 0.364]
const IRREG_HIPGAP: = [0.0, 0.113, 0.274, 0.484, 0.677]
const IRREG_REACH: = [0.74, 0.81, 0.88, 0.96, 1.0]



const GUN_AIM_MUL: = [1.0, 0.92, 0.84, 0.74, 0.64]
const GUN_RELOAD_MUL: = [1.0, 0.97, 0.93, 0.89, 0.85]
const GUN_TRAVERSE_MUL: = [1.0, 1.04, 1.08, 1.14, 1.2]

const ROCKET_BIAS_MUL: = [1.0, 0.93, 0.85, 0.77, 0.7]



const XP_DOWN: = 10.0


const XP_DOWN_KEY: = 4.0
const XP_HULL: = 40.0
const XP_HIND: = 60.0
const XP_REVIVE: = 12.0
const XP_REVIVED: = 8.0
const XP_CAPTURE: = 12.0
const XP_HOME: = 15.0

const LEADER_SHARE: = 0.25

const LEARN_MUL: = [1.0, 1.0, 1.25]






const SHARE_GUNNER: = 1.0
const SHARE_DRIVER: = 0.5
const SHARE_AIR: = 0.25





enum CrewClass{ARMOUR, CARRIER, FIRES, LIGHT, TRANSPORT, AIR}


const CREW_CLASS_OF: = [CrewClass.ARMOUR, CrewClass.CARRIER, CrewClass.TRANSPORT, 
	CrewClass.FIRES, CrewClass.LIGHT, CrewClass.FIRES, CrewClass.AIR, CrewClass.ARMOUR, 
	CrewClass.CARRIER, CrewClass.CARRIER, CrewClass.TRANSPORT, CrewClass.TRANSPORT, 
	CrewClass.ARMOUR, CrewClass.ARMOUR, 

	CrewClass.ARMOUR, CrewClass.AIR, CrewClass.AIR, CrewClass.CARRIER, CrewClass.FIRES, 
	CrewClass.CARRIER, CrewClass.CARRIER, 

	CrewClass.LIGHT, CrewClass.LIGHT, 

	CrewClass.LIGHT, 

	CrewClass.TRANSPORT, 

	CrewClass.LIGHT, CrewClass.FIRES, 

	CrewClass.ARMOUR, CrewClass.FIRES]




const HOMEWARD_MAX: = 6

const HOME_REACH: = 15.0

const HOME_TIMEOUT: = 240.0



const CRASH_W0: = [0.5, 0.28, 0.22]
const CRASH_W4: = [0.3, 0.3, 0.4]

const CRASH_LIVE: = [0.3, 0.55, 0.85]
const CRASH_LIVE_PER_GRADE: = 0.03
const CRASH_WOUNDED: = 0.4

const PAD_LIVE: = 0.9






const FIRST: = [
	["JAMES", "DANIEL", "MARCUS", "TOMAS", "LUKAS", "ERIK", "MATEO", "OWEN", "JONAS", 
		"PIOTR", "LUCA", "HUGO", "ANDRE", "KWAME", "CONOR", "FINN", "OSCAR", "VICTOR", 
		"RAFAEL", "CALEB", "EVAN", "NATHAN", "SIMON", "KARL", "SOREN", "MIGUEL", "DIEGO", 
		"THEO", "BEN", "LIAM", "NOAH", "ADAM", "DAVID", "SAMUEL", "AARON", "JULIAN", 
		"ELIAS", "MAX", "LEON", "TYLER"], 
	["ALEKSEI", "DMITRI", "IVAN", "SERGEI", "NIKOLAI", "PAVEL", "ANDREI", "MIKHAIL", 
		"YURI", "OLEG", "ARTYOM", "DENIS", "KIRILL", "MAKSIM", "ROMAN", "VIKTOR", "ILYA", 
		"EGOR", "BORIS", "STEPAN", "ANTON", "GLEB", "VADIM", "VLADIMIR", "KONSTANTIN", 
		"TIMOFEI", "FYODOR", "GRIGORY", "LEONID", "MATVEI", "NIKITA", "PYOTR", "RUSLAN", 
		"SEMYON", "TIMUR", "VASILY", "YAROSLAV", "ZAKHAR", "ARKADY", "EVGENY"], 
	["KARIM", "YUSUF", "DAVIT", "ARMAN", "RUSLAN", "TARIQ", "SAMIR", "OMAR", "AZIZ", 
		"BASHIR", "NABIL", "FARID", "HAMZA", "ILYAS", "JAMAL", "KHALID", "MALIK", "RASHID", 
		"SULTAN", "TIMUR", "VAHID", "ZAUR", "EMIL", "GORAN", "ADIL", "BEKIR", "DANYAR", 
		"ELDAR", "FARUK", "GALIB", "HAKIM", "JALIL", "KAMAL", "LATIF", "MURAT", "NADIR", 
		"ORHAN", "RAFIK", "SALIM", "TAHIR", "ULAN", "VAGIF", "YAVUZ", "ZAKIR", "ANVAR", 
		"BORAN", "CEMAL", "ARSEN"], 
]
const LAST: = [
	["MILLER", "HAYES", "REYES", "KOWALSKI", "BROOKS", "DAVIS", "NGUYEN", "OKAFOR", 
		"MURPHY", "JENSEN", "WALSH", "PARKER", "COLLINS", "SANTOS", "BAKER", "FISCHER", 
		"GRANT", "HOLT", "MORGAN", "TURNER", "DUBOIS", "HANSEN", "RIVERA", "SHAW", 
		"NOVAK", "LINDQVIST", "BRENNAN", "SCHMIDT", "TANAKA", "ADEBAYO", "MORENO", 
		"ROSSI", "KIM", "OSEI", "CARTER", "EVANS", "FOSTER", "GARCIA", "HUGHES", "KELLY", 
		"LARSEN", "MARTIN", "NIELSEN", "OLSEN", "PRICE", "QUINN", "ROSS", "SULLIVAN", 
		"VAUGHN", "WARD", "YOUNG", "ZIELINSKI", "BERG", "CHANG", "DOYLE", "ELLIS", 
		"FLYNN", "GRAHAM", "IVERSEN", "KERR"], 
	["IVANOV", "PETROV", "SOKOLOV", "VOLKOV", "KOZLOV", "MOROZOV", "ORLOV", "LEBEDEV", 
		"POPOV", "SEMYONOV", "EGOROV", "PAVLOV", "ZAITSEV", "BELOV", "TITOV", "KUZNETSOV", 
		"MAKAROV", "NIKITIN", "GROMOV", "FROLOV", "ZHUKOV", "KRYLOV", "DENISOV", "BORISOV", 
		"SMIRNOV", "VASILIEV", "FYODOROV", "MIKHAILOV", "NOVIKOV", "ALEKSEEV", "ROMANOV", 
		"STEPANOV", "YAKOVLEV", "GRIGORIEV", "BOGDANOV", "VOROBYOV", "KISELEV", "MAKSIMOV", 
		"POLYAKOV", "SOROKIN", "TARASOV", "BELYAEV", "KOMAROV", "KOVALEV", "ILYIN", 
		"GUSEV", "KULIKOV", "FILIPPOV", "MARKOV", "YEFIMOV", "ZAKHAROV", "ZUYEV", "PANOV", 
		"RYABOV", "SAVIN", "TROFIMOV", "ULYANOV", "SHCHERBAKOV", "CHERNOV", "DAVYDOV"], 
	["ALIYEV", "BAKIROV", "DAUDOV", "ERKIN", "FAROOQI", "GASANOV", "HADDAD", "ISMAILOV", 
		"JABBAR", "KARIMOV", "MANSUR", "NAZAROV", "OSMANI", "QADIR", "RAHIMI", "SAIDOV", 
		"YUSUPOV", "ZAMANI", "AKHMEDOV", "MUSAYEV", "NURI", "SABIR", "TAGIYEV", "VALIYEV"], 
]

const PATRONYMIC: = ["ALEKSEYEVICH", "DMITRIYEVICH", "IVANOVICH", "SERGEYEVICH", 
	"NIKOLAYEVICH", "PAVLOVICH", "ANDREYEVICH", "MIKHAILOVICH", "YURIYEVICH", 
	"OLEGOVICH", "VIKTOROVICH", "BORISOVICH", "STEPANOVICH", "ANTONOVICH", 
	"VLADIMIROVICH", "PETROVICH"]

const WAR_NAME: = ["THE WOLF", "GHOST", "HAWK", "SPARROW", "THE TEACHER", "THE MECHANIC", 
	"STONE", "FALCON", "SMOKE", "RAVEN", "THE OLD MAN", "DUST", "THE TAILOR", "IRON", 
	"SHADOW", "THE FOX", "LANTERN", "THUNDER", "NEEDLE", "THE BAKER", "SCORPION", 
	"WINTER", "BRIDGE", "THE DOCTOR"]









class Book:
	extends Node

	var game: Node = null
	var next_id: = 1

	var used: = {}

	var bodies: = {}

	var seats: = {}

	var pools: = {}

	var homeward: Array = []


	var leaving: Array = []



	var staying: Array = []

	var fallen: = {}

	var feed: Array = []

	var flashes: Array = []

	var pool_serial: = 0

	var dirty: = {}
	var _t: = 0.0
	var _net_t: = 0.0

	var promotions: = 0
	var reported_in: = 0
	var drawn: = 0
	var survivors: = 0

	static var _log: = UserArgs.args.has("--log")
	var _log_t: = 0.0



	static var _stage: = UserArgs.args.has("--vettest")
	var _staged: = false

	func _physics_process(delta: float) -> void :
		_t += delta
		_net_t += delta
		if _stage and not _staged and not Net.puppet() and now() > 20.0:
			_staged = true
			var n: = {}
			for s in bodies.values():
				if s == null or not is_instance_valid(s) or s.dead or s.record == null:
					continue
				var k: int = int(n.get(s.team, 0))
				if k >= 6:
					continue
				n[s.team] = k + 1
				Veterancy.credit(game, s.record, float(Veterancy.XP_AT[1 + k % 3]) + 1.0, 
					"--vettest", false)
		if _log:
			_log_t += delta
			if _log_t >= 30.0:
				_log_t = 0.0
				print(summary())
		if _t < 0.5:
			return
		var step: = _t
		_t = 0.0
		if homeward.is_empty() and leaving.is_empty() and dirty.is_empty()\
		and staying.is_empty():
			return
		var t0: int = Time.get_ticks_usec()
		if not homeward.is_empty() and not Net.puppet():
			_tick_home(step)
		if not leaving.is_empty() and not Net.puppet():
			_tick_leaving()
		if not staying.is_empty() and not Net.puppet():
			_tick_stay()
		if _net_t >= 1.5 and not dirty.is_empty():
			_net_t = 0.0
			NetVeterans.flush(game, self)
		if game != null and game.has_method("_prof_end"):
			game._prof_end(&"veterans", t0)



	func summary() -> String:
		var by: = {}
		for s in bodies.values():
			if s == null or not is_instance_valid(s) or s.dead or s.record == null:
				continue
			var t: int = s.team
			if not by.has(t):
				by[t] = [0, 0, 0, 0, 0]
			by[t][clampi(s.record.grade, 0, 4)] += 1
		var sides: Array = []
		for t in by.keys():
			sides.append("t%d=%s" % [t, "/".join(PackedStringArray(by[t].map( func(x): return str(x))))])
		return "[vet] t=%.0f promo=%d %s walking=%d kept=%d in=%d pooled=%d drawn=%d air_alive=%d fallen=%d" % [
			now(), promotions, " ".join(sides), homeward.size(), staying.size(), reported_in, 
			pooled(0).size() + pooled(1).size(), drawn, survivors, 
			(fallen.get(0, []) as Array).size() + (fallen.get(1, []) as Array).size()]

	func now() -> float:
		var t = game.get("_round_t") if game != null else null
		return float(t) if t != null else float(SimClock.ms()) * 0.001

	func pool(team: int, cls: int) -> Array:
		if not pools.has(team):
			pools[team] = {}
		var p: Dictionary = pools[team]
		if not p.has(cls):
			p[cls] = []
		return p[cls]

	func pooled(team: int) -> Array:
		var out: Array = []
		if pools.has(team):
			for cls in pools[team]:
				out.append_array(pools[team][cls])
		return out

	func note(team: int, text: String, kind: int) -> void :
		feed.append({"t": SimClock.ms() * 0.001, "text": text, "kind": kind, 
			"team": team})
		while feed.size() > 12:
			feed.pop_front()






	func go_home(s: Soldier, credit: int, from_kind: int) -> bool:
		if not Veterancy.homeward_on or Net.puppet() or s == null or s.record == null:
			return false
		if game == null or game.get("supply") == null:
			return false
		var mine: = 0
		for e in homeward:
			if int(e.team) == s.team:
				mine += 1
		if mine >= Veterancy.HOMEWARD_MAX:
			_report_nearest(s.team)
		homeward.append({"s": s, "rec": s.record, "team": s.team, 
			"cls": s.record.crew_class, "credit": credit, "since": now(), 
			"dest": Vector3.INF, "order_t": -999.0, "hull": from_kind})
		return true



	func go_away(s: Soldier, from: Vector3) -> void :
		if s == null or Net.puppet():
			return
		if s.brain != null and s.brain.has_method("flee_from"):
			s.brain.flee_from(from)
		leaving.append([s, now(), from])









	func stay(s: Soldier, credit: int, from_kind: int) -> void :
		if not Veterancy.homeward_on or Net.puppet() or s == null or s.record == null:
			return
		if game == null or game.get("supply") == null:
			return

		var b = s.brain
		var serial: int = int(b.direct_serial) if b != null and is_instance_valid(b) else 0
		var sent: = false
		if b != null and is_instance_valid(b) and b.order_direct and b.order_at != Vector3.INF:
			var home: = Veterancy.home_for(game, s.team, s.record.crew_class, s.global_position)
			sent = home != Vector3.INF and Vector2(b.order_at.x - home.x, 
				b.order_at.z - home.z).length() <= Veterancy.HOME_REACH + 4.0
		staying.append({"s": s, "rec": s.record, "team": s.team, 
			"cls": s.record.crew_class, "credit": credit, "since": now(), 
			"sent": sent, "serial": serial, "hull": from_kind})










	func _tick_stay() -> void :
		for i in range(staying.size() - 1, -1, -1):
			var e: Dictionary = staying[i]
			var s = e.s
			if s == null or not is_instance_valid(s) or s.dead or s.retired or s.surrendered:
				staying.remove_at(i)
				continue
			if s.carrier != null:
				var crew = s.carrier.get("crew")
				if crew != null and is_instance_valid(crew) and (crew.men as Array).has(s):
					staying.remove_at(i)
				continue
			if s.downed:
				continue
			var b = s.brain
			if b == null or not is_instance_valid(b):
				continue
			var home: = Veterancy.home_for(game, s.team, int(e.cls), s.global_position)
			if home == Vector3.INF:
				continue
			var to: Vector3 = b.order_at
			var bound: = to != Vector3.INF and Vector2(to.x - home.x, to.z - home.z).length()\
			<= Veterancy.HOME_REACH + 4.0
			if int(b.direct_serial) != int(e.serial):
				e.serial = int(b.direct_serial)
				e.sent = bound
			elif not bound:
				e.sent = false
			if not bool(e.sent):
				continue
			var d: = Vector2(s.global_position.x - home.x, s.global_position.z - home.z).length()
			if d <= Veterancy.HOME_REACH:
				staying.remove_at(i)
				_report_in(e)

	func _tick_leaving() -> void :
		var t: = now()
		for i in range(leaving.size() - 1, -1, -1):
			var e: Array = leaving[i]
			var s = e[0]
			if s == null or not is_instance_valid(s) or s.dead or s.retired or s.surrendered:
				leaving.remove_at(i)
				continue
			if s.downed:
				continue
			if s.global_position.distance_to(e[2]) >= VehicleCrew.AWAY_DIST\
			or t - float(e[1]) >= VehicleCrew.AWAY_TIME * 1.5:
				leaving.remove_at(i)
				bodies.erase(s.record.id if s.record != null else -1)
				if game.has_method("unhook_soldier"):
					game.unhook_soldier(s)
				s.vanish()

	func _tick_home(_step: float) -> void :
		var t: = now()
		for i in range(homeward.size() - 1, -1, -1):
			var e: Dictionary = homeward[i]
			var s = e.s
			if s == null or not is_instance_valid(s) or s.dead or s.retired\
			or s.surrendered or s.carrier != null:


				if s == null or not is_instance_valid(s) or s.dead or s.retired\
				or s.surrendered:
					homeward.remove_at(i)
				continue
			if s.downed:
				continue
			var dest: = Veterancy.home_for(game, s.team, int(e.cls), s.global_position)
			if dest == Vector3.INF:
				if t - float(e.since) > Veterancy.HOME_TIMEOUT:
					homeward.remove_at(i)
					_report_in(e)
				continue
			var d: = Vector2(s.global_position.x - dest.x, s.global_position.z - dest.z).length()
			if d <= Veterancy.HOME_REACH or t - float(e.since) > Veterancy.HOME_TIMEOUT:
				homeward.remove_at(i)
				_report_in(e)
				continue



			var b = s.brain
			if b == null:
				continue
			var moved: bool = (e.dest as Vector3) == Vector3.INF\
			or (e.dest as Vector3).distance_to(dest) > 4.0
			if ( not b.has_order() or moved) and t - float(e.order_t) > 4.0:
				e.dest = dest
				e.order_t = t
				b.take_order(dest)


	func _report_nearest(team: int) -> void :
		var best: = -1
		var best_d: = INF
		for i in homeward.size():
			var e: Dictionary = homeward[i]
			if int(e.team) != team:
				continue
			var s = e.s
			var d: = 0.0
			if s != null and is_instance_valid(s):
				var dest: = Veterancy.home_for(game, team, int(e.cls), s.global_position)
				d = s.global_position.distance_to(dest) if dest != Vector3.INF else 0.0
			if d < best_d:
				best_d = d
				best = i
		if best >= 0:
			var e: Dictionary = homeward[best]
			homeward.remove_at(best)
			_report_in(e)



	func _report_in(e: Dictionary) -> void :
		var rec: ServiceRecord = e.rec
		var team: = int(e.team)
		var s = e.s
		rec.status = ServiceRecord.Status.HOME
		rec.escapes += 1
		var kind: = int(e.hull)
		var what: String = "the crash" if rec.trade == ServiceRecord.Trade.AIR\
		else "a wrecked " + Vehicle.KIND_NAME[clampi(kind, 0, Vehicle.KIND_NAME.size() - 1)]
		Veterancy.credit(game, rec, Veterancy.XP_HOME, "Got home from " + what, false)
		pool(team, int(e.cls)).append(rec)
		pool_serial += 1
		reported_in += 1
		var net = game.get("supply")
		if int(e.credit) > 0 and net != null and is_instance_valid(net)\
		and net.has_method(&"credit_men"):
			net.credit_men(team, float(e.credit))
			net.men_back[team] = int(net.men_back.get(team, 0)) + int(e.credit)
		if team == int(game.get("player_team")):
			note(team, "%s HOME  ·  READY FOR THE NEXT %s" % [rec.short_name(), 
				Veterancy.class_word(int(e.cls))], 1)
			if s != null and is_instance_valid(s) and net != null and is_instance_valid(net)\
			and net.has_method(&"announce"):
				net.announce(s.global_position + Vector3.UP, 
					[["HOME", rec.short_name(), Veterancy.GOLD]])
		if s != null and is_instance_valid(s) and not s.dead:
			bodies.erase(rec.id)
			if game.has_method("unhook_soldier"):
				game.unhook_soldier(s)
			s.vanish()
		NetVeterans.pool_changed(game, self, team)




const GOLD: = Color(0.93, 0.8, 0.52)


static func book(game: Node) -> Book:
	if game == null or not is_instance_valid(game):
		return null
	var b: = game.get_node_or_null("VeteranBook") as Book
	if b == null:
		b = Book.new()
		b.name = "VeteranBook"
		b.game = game
		game.add_child(b)
	return b



static func new_round(game: Node) -> void :
	var b: = game.get_node_or_null("VeteranBook") as Book
	if b != null:
		b.queue_free()
		game.remove_child(b)
	HULL_READOUT.forget()


static func title(faction: int, trade: int, grade: int, short: = true) -> String:
	var f: = clampi(faction, 0, RANK_SHORT.size() - 1)
	var g: = clampi(grade, 0, GRADES - 1)
	if trade == ServiceRecord.Trade.AIR:
		return String((AIR_SHORT if short else AIR_FULL)[f][g])
	return String((RANK_SHORT if short else RANK_FULL)[f][g])




static func class_word(cls: int, faction: = -1) -> String:
	if cls == CrewClass.AIR and faction >= 0:
		return Helicopter.name_for(Helicopter.gunship_of(faction))
	match cls:
		CrewClass.ARMOUR:
			return "TANK"
		CrewClass.CARRIER:
			return "CARRIER"
		CrewClass.FIRES:
			return "GUN"
		CrewClass.LIGHT:
			return "TECHNICAL"
		CrewClass.TRANSPORT:
			return "TRUCK"
		CrewClass.AIR:
			return "HIND"
	return "HULL"


static func crew_class_of(kind: int) -> int:
	return int(CREW_CLASS_OF[kind]) if kind >= 0 and kind < CREW_CLASS_OF.size()\
	else CrewClass.ARMOUR


static func irregular(faction: int) -> bool:
	return Faction.aim_spread(faction) > 1.01


static func _u(seed: int, k: int) -> float:
	return float(Interrogation.mix(seed, k, 7919) % 10007) / 10006.0


static func _seed(game: Node, b: Book, team: int, role: int) -> int:
	var gs = game.get("seed") if game != null else null
	return Interrogation.mix(b.next_id, team * 31 + role, int(gs) if gs != null else 0)




static func make_record(game: Node, team: int, trade: int, role: int, cls: = -1) -> ServiceRecord:
	var b: = book(game)
	var r: = ServiceRecord.new()
	var seed: = _seed(game, b, team, role)
	r.id = b.next_id
	b.next_id += 1
	r.team = team
	r.faction = Game.faction_of(team)
	r.trade = trade
	r.role = role
	r.crew_class = cls
	r.reaction = lerpf(0.2, 0.48, _u(seed, 1))

	r.aggression = lerpf(SoldierBrain.NERVE_FLOOR if SoldierBrain.nerve_on else 0.32, 1.0, _u(seed, 2))
	r.discipline = lerpf(SoldierBrain.NERVE_FLOOR if SoldierBrain.nerve_on else 0.35, 1.0, _u(seed, 3))
	r.patience = lerpf(0.75, 1.35, _u(seed, 4))



	if role == SoldierClass.Kind.SNIPER or role == SoldierClass.Kind.SPOTTER:
		r.grade = 3 if role == SoldierClass.Kind.SNIPER else 2
		r.xp = float(XP_AT[r.grade])
		r.discipline = maxf(r.discipline, 0.85)
		r.patience = maxf(r.patience, 1.2)
	_deal_name(b, r, seed)
	return r


static func _deal_name(b: Book, r: ServiceRecord, seed: int) -> void :
	var f: = clampi(r.faction, 0, FIRST.size() - 1)
	var rebels: = f == Faction.Kind.REBELS
	var bank: Array = FIRST[f] if rebels else LAST[f]
	if not b.used.has(r.team):
		b.used[r.team] = {}
	var used: Dictionary = b.used[r.team]
	var n: = bank.size()
	var k: = Interrogation.mix(seed, 911, 5) % n
	for i in n:
		if not used.has(bank[(k + i) % n]):
			k = (k + i) % n
			break
	var call: String = bank[k]
	used[call] = true
	if rebels:
		r.first = call
		r.last = String(LAST[f][Interrogation.mix(seed, 17, 3) % LAST[f].size()])
	else:
		r.last = call
		r.first = String(FIRST[f][Interrogation.mix(seed, 17, 3) % FIRST[f].size()])
		if f == Faction.Kind.RED:
			r.first += " " + String(PATRONYMIC[Interrogation.mix(seed, 29, 11) % PATRONYMIC.size()])






static func enlist(game: Node, s: Soldier, brain, rec: ServiceRecord = null) -> ServiceRecord:
	if not enabled or s == null or Net.puppet() or s.net_puppet:
		return null
	if rec == null:
		rec = s.record
	if rec == null:
		var kind: int = s.cls.kind if s.cls != null else SoldierClass.Kind.RIFLEMAN
		var trade: = ServiceRecord.Trade.CREW if kind == SoldierClass.Kind.CREW\
		else ServiceRecord.Trade.INFANTRY
		rec = make_record(game, s.team, trade, kind)
	rec.status = ServiceRecord.Status.ACTIVE
	s.record = rec
	var b: = book(game)
	b.bodies[rec.id] = s
	if not s.died.is_connected(_on_died):
		s.died.connect(_on_died.bind(game))
	apply(s, brain)
	b.dirty[rec.id] = s
	return rec


static func _on_died(s: Soldier, game: Node) -> void :
	if s == null or s.record == null or Net.puppet():
		return
	var r: ServiceRecord = s.record
	if r.status == ServiceRecord.Status.KIA:
		return
	r.status = ServiceRecord.Status.KIA
	r.serial += 1
	var b: = book(game)
	if b == null:
		return
	if not b.fallen.has(r.team):
		b.fallen[r.team] = []
	(b.fallen[r.team] as Array).append(r)
	b.bodies.erase(r.id)
	b.dirty[r.id] = s
	if r.team == int(game.get("player_team")):
		var what: String = SoldierClass.NAME[clampi(r.role, 0, SoldierClass.NAME.size() - 1)]
		var tail: = ("  ·  %d DOWN" % r.downs) if r.downs > 0 else ""
		b.note(r.team, "KIA  ·  %s  ·  %s%s" % [r.short_name(), what, tail], 2)




static func seat_killed(game: Node, r: ServiceRecord) -> void :
	if r == null or Net.puppet() or r.status == ServiceRecord.Status.KIA:
		return
	r.status = ServiceRecord.Status.KIA
	r.serial += 1
	var b: = book(game)
	if b == null:
		return
	b.seats.erase(r.id)
	if not b.fallen.has(r.team):
		b.fallen[r.team] = []
	(b.fallen[r.team] as Array).append(r)
	if r.team == int(game.get("player_team")) and (r.grade > 0 or r.escapes > 0):
		b.note(r.team, "KIA  ·  %s  ·  %s CREW" % [r.short_name(), 
			class_word(r.crew_class, Game.faction_of(r.team))], 2)




static func apply(s: Soldier, brain) -> void :
	if not enabled or s == null or s.record == null:
		return
	var r: ServiceRecord = s.record
	var g: = clampi(r.grade, 0, GRADES - 1)
	var f: = r.faction
	var irreg: = irregular(f)
	if brain != null and is_instance_valid(brain):
		brain.reaction = r.reaction * REACT_MUL[g]
		brain.aggression = r.aggression
		brain.discipline = minf(1.0, r.discipline + DISC_ADD[g])
		brain.patience = r.patience
		brain.ears = EARS_MUL[g]
		if irreg:
			brain._blind_bias = Faction.blind_bias(f) * IRREG_BLIND[g]
			brain._hipfire_gap = lerpf(Faction.hipfire_gap(f), 1.0, IRREG_HIPGAP[g])
			brain.fire_reach = IRREG_REACH[g]
		else:
			brain.fire_reach = 1.0
	apply_body(s)






static func body_numbers(kind: int, f: int, g: int) -> Dictionary:
	g = clampi(g, 0, GRADES - 1)
	var base: = SoldierClass.make(kind)
	return {"settle_time": base.settle_time * SETTLE_MUL[g], 
		"sight_range": base.sight_range + SIGHT_ADD[g], 
		"reload_time": base.reload_time * RELOAD_MUL[g], 
		"aim_spread": Faction.aim_spread(f) * (IRREG_AIM[g] if irregular(f) else AIM_MUL[g]), 
		"steady_rate": STEADY_MUL[g], 
		"jam_rate": Faction.jam(f) * JAM_MUL[g]}





static func apply_body(s: Soldier) -> void :
	if s == null or s.record == null or s.cls == null:
		return
	var g: = clampi(s.record.grade, 0, GRADES - 1)
	var n: = body_numbers(s.cls.kind, s.record.faction, g)
	s.cls.settle_time = n.settle_time
	s.cls.sight_range = n.sight_range
	s.cls.reload_time = n.reload_time
	s.aim_spread = n.aim_spread
	s.steady_rate = n.steady_rate
	s.jam_rate = n.jam_rate
	s.wear_rank(g)

	s.arm_rank(g)






static func credit(game: Node, rec: ServiceRecord, amount: float, deed: = "", 
		leader_share: = true) -> void :
	if not enabled or rec == null or Net.puppet() or amount <= 0.0:
		return
	var b: = book(game)
	var gained: float = amount * float(LEARN_MUL[clampi(rec.faction, 0, LEARN_MUL.size() - 1)])
	if Royale.on:
		gained *= Royale.XP_K
	rec.xp += gained
	if deed != "":
		rec.add_deed(b.now() if b != null else 0.0, deed)
	else:
		rec.serial += 1
	var promoted: = false
	while rec.grade < GRADES - 1 and rec.xp >= float(XP_AT[rec.grade + 1]):
		rec.grade += 1
		promoted = true
	_nicknames(rec)
	var s = b.bodies.get(rec.id) if b != null else null
	if s != null and not is_instance_valid(s):
		b.bodies.erase(rec.id)
		s = null
	if b != null:
		b.dirty[rec.id] = s if s != null else rec
	if promoted:
		_promoted(game, b, rec, s)

	if leader_share and s != null and s.brain != null and s.brain.squad != null:
		var lead = s.brain.squad.leader
		if lead != null and is_instance_valid(lead) and lead.body != null\
		and lead.body != s and lead.body.record != null and not lead.body.dead:
			credit(game, lead.body.record, amount * LEADER_SHARE, "", false)


static func _promoted(game: Node, b: Book, rec: ServiceRecord, s) -> void :
	if b == null:
		return
	b.promotions += 1
	rec.add_deed(b.now(), "Promoted to " + rec.title(false))
	if s != null and is_instance_valid(s) and not s.dead:
		apply(s, s.brain)
		b.flashes.append({"id": rec.id, "t": SimClock.ms() * 0.001})


		if s.brain != null and s.brain.squad != null:
			var lead = s.brain.squad.leader
			if lead == null or not is_instance_valid(lead) or lead.body == null\
			or lead.body.record == null or lead.body.record.grade < rec.grade:
				s.brain.squad._promote_leader()
	var v = b.seats.get(rec.id)
	if v != null and is_instance_valid(v) and v.has_method("crew_skill_changed"):
		v.crew_skill_changed()
	if rec.team == int(game.get("player_team")):
		b.note(rec.team, "PROMOTED  ·  %s" % rec.short_name(), 0)


	if s != null and is_instance_valid(s) and not s.dead and s.brain != null and s.brain.squad != null:
		s.brain.squad.set_meta(&"promoted", s)
	var radio = game.get("radio")
	if radio != null:
		radio.promoted(rec, s if s != null and is_instance_valid(s) else null)




static func _nicknames(r: ServiceRecord) -> void :
	if r.nick != "" or r.grade < 2:
		return
	if r.revives >= 5:
		r.nick = "DOC"
	elif r.hulls >= 2:
		r.nick = "TIN-OPENER"
	elif r.wounded >= 2:
		r.nick = "LUCKY"
	elif r.escapes >= 2:
		r.nick = "CAT"
	elif r.captures >= 3:
		r.nick = "WARDEN"
	elif r.role == SoldierClass.Kind.LMG and r.downs >= 12:
		r.nick = "HAMMER"
	elif r.role == SoldierClass.Kind.MARKSMAN and r.downs >= 6:
		r.nick = "HAWKEYE"
	elif r.faction == Faction.Kind.REBELS:
		r.nick = String(WAR_NAME[Interrogation.mix(r.id, 41, 13) % WAR_NAME.size()])




static func resolve(from) -> Array:
	var out: Array = []
	if from == null or not is_instance_valid(from):
		return out
	if from is Soldier:
		if (from as Soldier).record != null:
			out.append([(from as Soldier).record, 1.0])
		return out
	if from is Vehicle:
		var v: = from as Vehicle
		if v.heli != null:
			for r in v.heli.aircrew:
				if r != null:
					out.append([r, SHARE_AIR])
			return out
		if v.crew != null:
			var recs: Array = v.crew.records
			if recs.size() > 1 and recs[1] != null:
				out.append([recs[1], SHARE_GUNNER])
			if recs.size() > 0 and recs[0] != null:
				out.append([recs[0], SHARE_DRIVER if recs.size() > 1 and recs[1] != null\
				else SHARE_GUNNER])
		return out
	for key in [&"shooter", &"thrower", &"operator"]:
		var by = from.get(key)
		if by != null and is_instance_valid(by) and by != from:
			return resolve(by)
	return out


static func _key_man(s: Soldier) -> bool:
	if s.is_leader:
		return true
	if s.cls == null:
		return false
	var k: int = s.cls.kind
	return k == SoldierClass.Kind.LMG or k == SoldierClass.Kind.MARKSMAN\
	or k == SoldierClass.Kind.ROCKET or k == SoldierClass.Kind.CREW



static func credit_casualty(game: Node, victim: Soldier, from) -> void :
	if Royale.on and victim != null and game.get("royale") != null:
		game.royale.on_casualty(victim, from)
	if not enabled or victim == null or Net.puppet() or victim.net_puppet:
		return
	if victim.record != null:
		victim.record.wounded += 1
		victim.record.serial += 1

	HULL_READOUT.credit(from, victim.team, false)
	var who: = resolve(from)
	if who.is_empty():
		return
	var amount: = XP_DOWN + (XP_DOWN_KEY if _key_man(victim) else 0.0)
	var what: String = SoldierClass.NAME[victim.cls.kind] if victim.cls != null else "SOLDIER"
	var from_pos: = Vector3.INF
	if from is Node3D:
		from_pos = (from as Node3D).global_position
	var dist: int = int(round(from_pos.distance_to(victim.global_position)))\
	if from_pos != Vector3.INF else 0
	for pair in who:
		var r: ServiceRecord = pair[0]
		if r.team == victim.team:
			continue
		r.downs += 1
		var deed: = ("Put down a %s at %d m" % [what.to_lower(), dist]) if dist > 0\
		else "Put down a %s" % what.to_lower()
		credit(game, r, amount * float(pair[1]), deed)




static func credit_hull(game: Node, v: Vehicle) -> void :
	if not enabled or v == null or Net.puppet() or v.net_puppet:
		return
	var by = v.hit_by
	if by == null or not is_instance_valid(by):
		return
	if SimClock.ms() - v.hit_by_ms > 4000:
		return
	HULL_READOUT.credit(by, v.team, true)
	var amount: = XP_HIND if v.heli != null else XP_HULL
	var name: String = Vehicle.KIND_NAME[clampi(v.kind, 0, Vehicle.KIND_NAME.size() - 1)]
	for pair in resolve(by):
		var r: ServiceRecord = pair[0]
		if r.team == v.team:
			continue
		r.hulls += 1
		credit(game, r, amount * float(pair[1]), "Destroyed a %s" % name)



static func credit_revive(game: Node, medic: Soldier, casualty: Soldier) -> void :

	if Royale.on and game != null and game.get("royale") != null and game.royale.wounded != null and not Net.puppet():
		game.royale.wounded.revived(medic, casualty)
	if not enabled or Net.puppet():
		return
	if medic != null and medic.record != null:
		medic.record.revives += 1
		credit(game, medic.record, XP_REVIVE, "Revived %s" % _name_or(casualty, "a casualty"))
	if casualty != null and casualty.record != null:
		credit(game, casualty.record, XP_REVIVED, "Wounded, and back on his feet", false)



static func credit_capture(game: Node, captor: Soldier, prisoner: Soldier) -> void :
	if not enabled or Net.puppet() or captor == null or captor.record == null:
		return
	captor.record.captures += 1
	credit(game, captor.record, XP_CAPTURE, "Took %s prisoner" % _name_or(prisoner, "a man"))
	if prisoner != null and prisoner.record != null:
		prisoner.record.status = ServiceRecord.Status.CAPTURED
		prisoner.record.serial += 1


static func _name_or(s: Soldier, fallback: String) -> String:
	if s != null and is_instance_valid(s) and s.record != null:
		return s.record.call_name()
	return fallback







static func man_hull(game: Node, crew: VehicleCrew) -> void :
	var v: Vehicle = crew.vehicle
	crew.records = [null, null]
	if not enabled or Net.puppet() or v == null or v.net_puppet:
		return
	var n: int = crew.seats()
	if n <= 0:
		return
	var cls: = crew_class_of(v.kind)
	var b: = book(game)
	var drew: = _draw(b, v.team, cls, n)
	var order: Array = [VehicleCrew.GUNNER, VehicleCrew.DRIVER] if n >= 2 else [VehicleCrew.DRIVER]
	for role in order:
		var r: ServiceRecord = drew.pop_front() if not drew.is_empty() else null
		if r == null:
			r = make_record(game, v.team, ServiceRecord.Trade.CREW, SoldierClass.Kind.CREW, cls)
		r.crew_class = cls
		r.status = ServiceRecord.Status.ACTIVE
		crew.records[role] = r
		b.seats[r.id] = v
	v.crew_skill_changed()
	_announce_crew(game, b, v, crew.records)



static func man_aircraft(game: Node, v: Vehicle, heli: Helicopter) -> void :
	heli.aircrew = []
	if not aircrew_on or Net.puppet() or v == null or v.net_puppet:
		return
	var b: = book(game)
	var drew: = _draw(b, v.team, CrewClass.AIR, 2)
	for i in 2:
		var r: ServiceRecord = drew.pop_front() if not drew.is_empty() else null
		if r == null:
			r = make_record(game, v.team, ServiceRecord.Trade.AIR, SoldierClass.Kind.CREW, 
				CrewClass.AIR)
		r.status = ServiceRecord.Status.ACTIVE
		heli.aircrew.append(r)
		b.seats[r.id] = v
	_announce_crew(game, b, v, heli.aircrew)



static func _draw(b: Book, team: int, cls: int, n: int) -> Array:
	var p: Array = b.pool(team, cls)
	if p.is_empty():
		return []
	p.sort_custom( func(a: ServiceRecord, c: ServiceRecord) -> bool: return a.xp > c.xp)
	var out: Array = []
	while out.size() < n and not p.is_empty():
		out.append(p.pop_front())
	b.drawn += out.size()
	b.pool_serial += 1
	NetVeterans.pool_changed(b.game, b, team)
	return out


static func _announce_crew(game: Node, b: Book, v: Vehicle, recs: Array) -> void :
	var vets: Array = []
	for r in recs:
		if r != null and (r.grade > 0 or r.escapes > 0):
			vets.append(r)
	if vets.is_empty() or v.team != int(game.get("player_team")):
		return
	var names: Array = []
	for r in vets:
		names.append(r.short_name())
	b.note(v.team, "VETERAN CREW  ·  %s" % ", ".join(names), 1)
	var net = game.get("supply")
	if net != null and is_instance_valid(net) and net.has_method(&"announce"):
		net.announce(v.global_position + Vector3.UP * 2.5, 
			[["CREW", ", ".join(names), GOLD]])






static func home_for(game: Node, team: int, cls: int, from: Vector3) -> Vector3:
	var net = game.get("supply") if game != null else null
	if net == null or not is_instance_valid(net):
		return Vector3.INF
	var best: = Vector3.INF
	var best_d: = INF
	var want: = -1
	if cls == CrewClass.AIR:
		want = Facility.Kind.HELIPAD
	elif cls != CrewClass.TRANSPORT:
		want = Facility.Kind.FACTORY
	var f: = Game.faction_of(team)
	if want == Facility.Kind.FACTORY and Faction.has_radar(f):
		var vs = game.get("vehicles")
		if vs != null:
			for v in vs:
				if v == null or not is_instance_valid(v) or v.dead or v.team != team\
				or v.radar == null or not v.radar.deployed():
					continue
				var d: float = v.global_position.distance_to(from)
				if d < best_d:
					best_d = d
					best = v.global_position
	if best == Vector3.INF and want >= 0:
		for fac in net.facilities:
			if fac == null or not is_instance_valid(fac) or fac.team != team\
			or fac.kind != want or not fac.built or fac.hp <= 0.0:
				continue
			var d: float = fac.global_position.distance_to(from)
			if d < best_d:
				best_d = d
				best = fac.global_position
	if best == Vector3.INF:
		for fob in net.fobs:
			if fob == null or not is_instance_valid(fob) or fob.team != team\
			or not fob.built or fob.hp <= 0.0:
				continue
			var d: float = fob.global_position.distance_to(from)
			if d < best_d:
				best_d = d
				best = fob.global_position


	if best == Vector3.INF and team >= 0 and team < net.gates.size():
		best = net.gates[team]
	return best




static func crash_weights(heli: Helicopter) -> Array:
	var g: = 0
	if aircrew_on and heli != null and not heli.aircrew.is_empty() and heli.aircrew[0] != null:
		g = clampi((heli.aircrew[0] as ServiceRecord).grade, 0, GRADES - 1)
	var k: = float(g) / float(GRADES - 1)
	return [lerpf(CRASH_W0[0], CRASH_W4[0], k), lerpf(CRASH_W0[1], CRASH_W4[1], k), 
		lerpf(CRASH_W0[2], CRASH_W4[2], k)]




static func aircrew_out(game: Node, heli: Helicopter, crash_kind: int, on_pad: bool) -> void :
	if not aircrew_on or Net.puppet() or heli == null or heli.aircrew.is_empty():
		return
	var v: Vehicle = heli.veh
	if v == null or not game.has_method("spawn_crewman"):
		return
	var b: = book(game)
	var pilot_g: int = (heli.aircrew[0] as ServiceRecord).grade if heli.aircrew[0] != null else 0
	var live: float = PAD_LIVE if on_pad\
	else float(CRASH_LIVE[clampi(crash_kind, 0, CRASH_LIVE.size() - 1)])\
	+ CRASH_LIVE_PER_GRADE * float(pilot_g)
	var credit_left: int = int(v.men_paid)
	var alive_n: = 0
	for r in heli.aircrew:
		if r == null:
			continue
		b.seats.erase(r.id)
		if randf() > live:
			r.status = ServiceRecord.Status.KIA
			if not b.fallen.has(r.team):
				b.fallen[r.team] = []
			(b.fallen[r.team] as Array).append(r)
			b.dirty[r.id] = r
			continue
		var a: = randf() * TAU
		var at: Vector3 = v.global_position + Vector3(cos(a), 0.0, sin(a)) * randf_range(4.5, 6.5)


		var s = game.spawn_crewman(v.team, at, v, r)
		if s == null:
			continue
		b.survivors += 1
		alive_n += 1
		var craft: = heli.airframe_name.capitalize()
		var a_craft: = ("an " if "AEIOU".contains(craft.left(1)) else "a ") + craft
		credit(game, r, XP_HOME * 0.5, "Walked away from %s crash" % a_craft if not on_pad\
		else "Got out of a burning %s" % craft, false)
		if not on_pad and randf() < CRASH_WOUNDED:
			s.take_damage(s.hp + 5.0, null)
		var give: = 1 if credit_left > 0 else 0
		credit_left -= give
		if VehicleCrew.stays(game, v.team):


			if s.brain != null and is_instance_valid(s.brain) and not s.brain.has_order():
				s.brain.hold_here()
			b.stay(s, give, v.kind)
		elif not b.go_home(s, give, v.kind):
			b.go_away(s, v.global_position)
	heli.aircrew = []
	if v.team == int(game.get("player_team")):
		b.note(v.team, "PILOT DOWN  ·  %s  ·  %d OF 2 ALIVE" % [heli.airframe_name, alive_n], 2)
	b.pool_serial += 1







static func receive(game: Node, s: Soldier, d: Dictionary) -> void :
	if s == null or d.is_empty():
		return
	var r: ServiceRecord = s.record
	var was_grade: = r.grade if r != null else -1
	var was_status: = r.status if r != null else -1
	if r == null:
		r = ServiceRecord.new()
		s.record = r
	r.from_net(d)
	apply_body(s)
	var b: = book(game)
	if b == null:
		return
	b.bodies[r.id] = s
	var ours: bool = r.team == int(game.get("player_team"))
	if was_grade >= 0 and r.grade > was_grade:
		b.flashes.append({"id": r.id, "t": SimClock.ms() * 0.001})
		if ours:
			b.note(r.team, "PROMOTED  ·  %s" % r.short_name(), 0)

		var radio = game.get("radio")
		if radio != null:
			radio.promoted(r, s)
	if was_status >= 0 and was_status != r.status and r.status == ServiceRecord.Status.KIA:
		if not b.fallen.has(r.team):
			b.fallen[r.team] = []
		(b.fallen[r.team] as Array).append(r)
		if ours:
			b.note(r.team, "KIA  ·  %s" % r.short_name(), 2)



static func receive_pool(game: Node, team: int, data: Array) -> void :
	var b: = book(game)
	if b == null:
		return
	var p: = {}
	for d in data:
		if not (d is Dictionary):
			continue
		var r: = ServiceRecord.new()
		r.from_net(d)
		if not p.has(r.crew_class):
			p[r.crew_class] = []
		(p[r.crew_class] as Array).append(r)
	b.pools[team] = p
	b.pool_serial += 1
