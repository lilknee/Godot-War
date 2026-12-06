class_name RtsCommander
extends Node


















































































































enum Task{SCREEN, DIG, GARRISON, RAID, INTERDICT, REARM, FEINT, FIREBASE, 
	FLANK, STORM, SCOUT, WITHDRAW, RESERVE, COUNTER, AIR, HOUSE, DEMOLISH, 
	CAPTURE, MUSTER, APPROACH, HUNT, AMBUSH}






const TASK_NAME: = ["SCREEN", "DIG", "GARRISON", "RAID", "INTERDICT", "REARM", 
	"FEINT", "FIREBASE", "FLANK", "STORM", "SCOUT", "WITHDRAW", "RESERVE", 
	"COUNTER", "AIR", "HOUSE", "DEMOLISH", "CAPTURE", "MUSTER", "APPROACH", "HUNT", 
	"AMBUSH"]







































const INTEL_LIFE: = 26.0


































const FRONT_PLAN: = preload("res://scripts/logistics/rts_front_plan.gd")

const FIRST_BATTLE: = preload("res://scripts/modes/first_battle_gate.gd")
static var sheds_forward: = not UserArgs.args.has("--oldsheds")









static var answer_on: = not UserArgs.args.has("--noanswer")















static var killer_seen_on: = not UserArgs.args.has("--oldkillerseen")
static var aa_tag_on: = not UserArgs.args.has("--oldaatag")
static var tank_answer_on: = not UserArgs.args.has("--oldtankanswer")
static var site_seen_on: = not UserArgs.args.has("--oldsiteseen")
static var pick_draw_on: = not UserArgs.args.has("--oldpick")
const SITE_SEEN_R: = 230.0
const PICK_CLOSE: = 0.35
const SITE_CLOSE: = 0.06





func _owns_base(team: int) -> bool:
	return net.fobs_owned(team) > 0








const SITE_STEP: = 18.0






const SITE_POINTS_MAX: = 3100



const SITE_SHORTLIST: = 8




















const FRONT_NEAR: = 1.6


const LINE_BAND: = 0.5


const LINE_SLACK: = 0.25
const W_AHEAD: = 2.0



const W_LINE: = 0.8


const W_BALANCE: = 0.25








const MEN_FLOOR: = 7
const MEN_PER_BASE: = 3









const HULLS_PER_BASE: = 2.0




const QUEUE_MAX: = 2





const INTERDICT_PAIR: = 190.0

var game: Node = null
var net: SupplyNet = null

var engineer: RtsEngineer = null
var fires: RtsFires = null
var armour: RtsArmour = null



var generals: = {}

var _t: = 0.0

var _plan: = {}



var pictures: = {}

var opponents: = {}


var ops: RtsOps = null
var air: RtsAir = null


var nuke_ai = null
const NUKE_AI: = preload("res://scripts/logistics/rts_nuke.gd")


const RTS_AMMO_ORDERS: = preload("res://scripts/logistics/rts_ammo_orders.gd")


const RTS_RECON: = preload("res://scripts/logistics/rts_recon.gd")





const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")

const ENGINEER_SQUAD: = preload("res://scripts/units/engineer_squad.gd")

const RTS_TOS: = preload("res://scripts/logistics/rts_tos.gd")

const RTS_CARDS: = preload("res://scripts/logistics/rts_cards.gd")
const RTS_BEHIND: = preload("res://scripts/logistics/rts_behind.gd")


const GENERAL_ROSTER: = preload("res://scripts/logistics/general_roster.gd")

const AI_GENERAL_PICK: = preload("res://scripts/logistics/ai_general_pick.gd")

const GEN_ADAPT: = preload("res://scripts/logistics/general_adapt.gd")

const GEN_STRATEGY: = preload("res://scripts/logistics/general_strategy.gd")

const RTS_SCUD: = preload("res://scripts/logistics/rts_scud.gd")
var ground: RtsGround = null



var tunnel: RtsTunnel = null






enum Step{PIC_UNITS, PIC_STRUCT, PIC_FIELDS, OPPONENT, SPEND, ENGINEER, 
	BOARD, EXECUTORS, DONE}
var _due: = {}
var _task: = {}
var _cost: = {}
var _pass_us: = {}


var _step_us: = {}
var _step_acc: = {}
var _pass_started: = {}
var _pass_period: = {}

var _attacks: = {}

var _last_note: = {}

var _last_expand: = {}












var _last_best: = {}
var _last_sites: = {}
var _last_why: = {}
var _spend_note: = {}






var front_off: = false
var hook_off: = false



var war: RtsWar = null

var scout: RtsScout = null



var build_once_off: = false


func setup(g: Node) -> void :
	game = g
	net = g.supply
	var args: = UserArgs.args
	front_off = args.has("--nofront")
	hook_off = args.has("--nohook")
	build_once_off = args.has("--nobuildonce")
	engineer = RtsEngineer.new()
	engineer.setup(g, net)
	fires = RtsFires.new()
	fires.setup(g, net)
	armour = RtsArmour.new()
	armour.setup(g, net)
	ground = RtsGround.new()
	ground.setup(g, net)
	engineer.ground = ground
	air = RtsAir.new()
	air.setup(g, net)
	air.cmd = self
	nuke_ai = NUKE_AI.new()
	nuke_ai.setup(g, net)
	ops = RtsOps.new()
	ops.setup(self)
	if not args.has("--noaitunnels"):
		tunnel = RtsTunnel.new()
		tunnel.setup(self)

	foe = RtsFoe.new()
	foe.setup(self)
	for team in g.cfg.teams:
		generals[team] = CommanderPersonality.make(_general_kind(team), 
			int(g.cfg.map_seed) + team)
		if not runs(team):
			continue
		_make_picture(team)


	AI_GENERAL_PICK.deal(self)

	GENERAL_ROSTER.seat(self)

	engineer.pictures = pictures
	fires.pictures = pictures
	armour.pictures = pictures
	air.pictures = pictures
	if nuke_ai != null:
		nuke_ai.pictures = pictures
	war = RtsWar.new()
	war.setup(self)

	if RTS_MOUNTED.on:
		mounted = RTS_MOUNTED.new()
		mounted.setup(self)
		armour.mounted = mounted
	scout = RtsScout.new()
	empty_base = RTS_EMPTY_BASE.new()
	empty_base.setup(self)
	hq_home = RTS_HQ_HOME.new()
	hq_home.setup(self)
	scout.setup(war)
	if RTS_KNOWS.on:
		knows = RTS_KNOWS.new()
		knows.setup(self)


	if RtsBrain.on:
		brain = RtsBrain.new()
		brain.setup(self)
		economy = RtsEconomy.new()
		economy.setup(war)

		if RTS_BOOK.on:
			book = RTS_BOOK.new()
			book.setup(self)



const RTS_MOUNTED: = preload("res://scripts/logistics/rts_mounted.gd")
var mounted = null

const RTS_EMPTY_BASE: = preload("res://scripts/logistics/rts_empty_base.gd")
var empty_base = null

const PLAYER_ONE: = preload("res://scripts/logistics/player_one.gd")


const RTS_SHED: = preload("res://scripts/logistics/rts_shed_site.gd")

const EXP_OPENING: = preload("res://scripts/logistics/exp_opening.gd")
const RTS_HQ_HOME: = preload("res://scripts/logistics/rts_hq_home.gd")
var hq_home = null


var brain: RtsBrain = null


const RTS_KNOWS: = preload("res://scripts/logistics/rts_knows.gd")
var knows = null



const RTS_BOOK: = preload("res://scripts/logistics/rts_book.gd")
var book = null
var _book_closed: = false


const RTS_PROF: = preload("res://scripts/logistics/rts_prof.gd")

const EXP_V2: = preload("res://scripts/logistics/exp_v2.gd")

const ARMOUR_PUSH: = preload("res://scripts/logistics/armour_push.gd")

const STEP_PART: Array[StringName] = [&"pic_units", &"pic_struct", &"pic_fields", &"opponent", &"spend", 
	&"engineer", &"board", &"executors"]
var _prof_t: = 0.0

var foe: RtsFoe = null
var economy: RtsEconomy = null





func _general_kind(team: int) -> int:
	return game.cfg.general_for(team)




func note_death(who) -> void :
	if brain != null:
		brain.note_death(who)








func note_air_strike(b: Bomber) -> void :
	if b == null or not AirTarget.bombers_on:
		return
	for t in pictures.keys():
		if int(t) != b.team:
			strikes_seen[int(t)] = _now()



var strikes_seen: = {}
const STRIKE_MEMORY: = 600.0



func strike_threat(team: int) -> bool:
	return strikes_seen.has(team) and _now() - float(strikes_seen[team]) < STRIKE_MEMORY




func _pic(team: int) -> RtsPicture:
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		pic = _make_picture(team)
	return pic


func _make_picture(team: int) -> RtsPicture:
	var pic: = RtsPicture.new()
	pic.setup(game, net, team, engineer)
	pictures[team] = pic
	if not opponents.has(team):
		var op: = RtsOpponent.new()
		op.setup(game, net, team, pic)
		opponents[team] = op
	return pic



func opponent(team: int) -> RtsOpponent:
	if not opponents.has(team):
		_pic(team)
	return opponents[team]









func note_lorry_lost(team: int, at: Vector3, truck = null, truck_id: = 0) -> void :
	if not opponents.has(team):
		return
	var killer = null
	if answer_on and truck != null and is_instance_valid(truck) and truck is Vehicle:
		var by = (truck as Vehicle).hit_by
		if by != null and is_instance_valid(by)\
		and SimClock.ms() - int((truck as Vehicle).hit_by_ms) < 10000:
			killer = by






	if killer_seen_on and killer is Vehicle and is_instance_valid(killer)\
	and not (killer as Vehicle).dead and pictures.has(team)\
	and (killer as Node3D).global_position.distance_to(at) <= RtsOpponent.KILLER_SEEN_R:
		_pic(team).note_hull_report(killer as Vehicle)
	if not RtsOpponent.guard_on():
		opponents[team].note_lorry_lost(at, killer)
		return
	var tid: = truck_id
	if tid == 0 and truck != null and is_instance_valid(truck):
		tid = (truck as Object).get_instance_id()
	var opp: RtsOpponent = opponents[team]
	if tid != 0 and opp.counted(tid):
		return
	opp.note_lorry_lost(at, killer, tid)
	if brain != null:
		brain.note_hull_lost(team, at)







const ROAD_HOT_R: = 60.0
const ROAD_LOSS_HOT: = 150.0


const TRUCK_LOSS_WAIT: = 180.0
const ROAD_SEEN_HOT: = 60.0

const AT_MAX: = 8


const AT_QUICK: = 2









func road_hot(team: int, f) -> bool:
	if not answer_on or f == null or not is_instance_valid(f) or not (f is Fob):
		return false
	var path: = net.haul_path(f)
	if path.size() < 2:
		return false
	var opp: RtsOpponent = opponent(team)
	var now: = _now()
	var losses: = 0
	for e in opp.lorries_lost:
		if now - float(e. when ) <= ROAD_LOSS_HOT and _near_path(e.at, path, ROAD_HOT_R):
			losses += 1


	for r in opp.raiders:
		if now - float(r. when ) <= ROAD_LOSS_HOT and _near_path(r.lorry, path, ROAD_HOT_R):
			var dup: = false
			for e2 in opp.lorries_lost:
				if absf(float(e2. when ) - float(r. when )) < 1.0:
					dup = true
					break
			if not dup:
				losses += 1
	if losses >= 2:
		return true
	var reach: = ROAD_HOT_R * (2.0 if losses > 0 else 1.0)
	for h in _pic(team).hull_list():
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead\
		or (v as Vehicle).is_soft_skin():
			continue
		if now - float(h. when ) <= ROAD_SEEN_HOT and _near_path(h.at, path, reach):
			return true
	return false



static func _near_path(p: Vector3, path: PackedVector3Array, r: float) -> bool:
	var q: = Vector2(p.x, p.z)
	for i in path.size() - 1:
		var a: = Vector2(path[i].x, path[i].z)
		var b: = Vector2(path[i + 1].x, path[i + 1].z)
		var ab: = b - a
		var t: = 0.0
		if ab.length_squared() > 0.0001:
			t = clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if q.distance_to(a + ab * t) < r:
			return true
	return false





func _armour_threat(team: int) -> int:
	var ids: = opponent(team).raider_hulls()
	for h in _pic(team).hull_list():
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead\
		or (v as Vehicle).is_soft_skin() or bool(h.get("heli", false)):
			continue
		ids[(v as Vehicle).get_instance_id()] = true
	return ids.size()



func _queued_class(team: int, kind: int) -> int:
	var n: = 0
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.BARRACKS:
			n += fac.queue.count(kind)

			for u in fac.queue:
				n += SQUAD_CARDS.kind_count(int(u), kind)
	return n










func _anti_armour_want(team: int) -> Dictionary:
	if not answer_on:
		return {}
	var n: = _armour_threat(team)
	var floor_n: = 0
	if brain != null and brain.armour_sign(team):
		n = maxi(n, roundi(brain.armour_believed(team)))
		floor_n = clampi(RtsSettings.i().ai_at_floor, 0, AT_MAX)
	if n <= 0 and floor_n <= 0:
		return {}
	var want: int = mini(maxi(2 + 2 * n if n > 0 else 0, floor_n), AT_MAX)
	var have: int = _class_count(team, SoldierClass.Kind.ROCKET)\
	+ _queued_class(team, SoldierClass.Kind.ROCKET)


	if SQUAD_CARDS.rts_on(game):
		have += _class_count(team, SoldierClass.Kind.ATGM) + _queued_class(team, SoldierClass.Kind.ATGM)
	if have >= want or not _can_produce(team, Facility.Kind.BARRACKS, SoldierClass.Kind.ROCKET):
		return {}
	return {"trainer": Facility.Kind.BARRACKS, "unit": SoldierClass.Kind.ROCKET, 
		"cost": _unit_cost(Facility.Kind.BARRACKS, SoldierClass.Kind.ROCKET, team), 
		"want": want, "have": have, "hulls": n, "floor": floor_n}







func _answer_armour(team: int, p: CommanderPersonality) -> bool:
	var w: = _anti_armour_want(team)
	if w.is_empty() or not net.has_force_room(team, 1.0):
		return false



	var quick: bool = int(w.have) < AT_QUICK
	if not war._men_ok(team, Facility.Kind.BARRACKS, SoldierClass.Kind.ROCKET, 
			not quick):
		return false



	var hold: = _lorry_hold(team)
	if not _order_unit(team, Facility.Kind.BARRACKS, SoldierClass.Kind.ROCKET, hold):
		return false
	_last_note[team] = "RPG men against their armour: %d of %d, %d hulls of theirs known%s" % [
		int(w.have) + 1, int(w.want), int(w.hulls), 
		(" (kept %d: they field armour)" % int(w.floor)) if int(w.get("floor", 0)) > 0 else ""]
	answers[team] = int(answers.get(team, 0)) + 1
	return true








func _lorry_hold(team: int) -> float:
	if not RtsOpponent.guard_on() or net.lorries_lost(team) <= 0:
		return 0.0
	var tb: = net.truck_base(team)
	if tb == null or road_hot(team, tb):
		return 0.0
	return RtsSettings.i().truck_cost










const SURRENDER_HOLD: = 45.0
static var surrender_on: = not UserArgs.args.has("--nosurrender")

var _beaten_since: = {}


func _surrenders(team: int) -> bool:
	if not surrender_on or brain == null or bool(game.get("match_over")):
		return false
	if game.has_method(&"human_team") and bool(game.human_team(team)):
		return false
	if not _beaten(team):
		_beaten_since.erase(team)
		return false
	var since: float = float(_beaten_since.get(team, _now()))
	_beaten_since[team] = since
	if _now() - since < SURRENDER_HOLD:
		return false
	var other: = -1
	for t in game.cfg.teams:
		if t != team and not ThreeSides.is_out(t):
			other = t
			break
	print("[rts] %s surrenders: no lorry, no money, its strength %d against %d" % [
		Game.TEAM_NAME[team], _strength_of(team), _strongest_other(team)])
	var why: = "%s surrendered: nothing left to fight with"\
	%Game.TEAM_NAME[clampi(team, 0, Game.TEAM_NAME.size() - 1)]

	if game.has_method(&"rts_give_up") and bool(game.rts_give_up(team, why)):
		return true
	game.net_forfeit(other, why)
	return true






static var concede_spent: bool = not UserArgs.args.has("--oldconcede")


func _can_buy(team: int) -> bool:
	for f in net.facilities:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and (f.kind == Facility.Kind.BARRACKS or f.kind == Facility.Kind.FACTORY or f.kind == Facility.Kind.HELIPAD):
			return true
	return false


func _beaten(team: int) -> bool:
	if net.balance(team) >= _unit_cost(Facility.Kind.BARRACKS, SoldierClass.Kind.RIFLEMAN, team)\
	and ( not concede_spent or _can_buy(team)):
		return false
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0 and net.lorries_of(f) > 0:
			return false
	return float(_strength_of(team)) < float(_strongest_other(team)) * 0.5





func _strongest_other(team: int) -> int:
	var most: = 0
	for t in game.cfg.teams:
		if t != team and not ThreeSides.is_out(t):
			most = maxi(most, _strength_of(t))
	return most





func runs(team: int) -> bool:
	if ThreeSides.is_out(team):
		return false
	if game != null and game.has_method(&"human_team"):
		return not bool(game.human_team(team))
	return team != 0 or (game != null and game.get("cfg") != null and bool(game.cfg.spectator))




func on_side_out(team: int) -> void :
	_due[team] = false
	_task[team] = 0
	if foe != null:
		foe.on_side_out(team)



func _strength_of(team: int) -> int:
	var n: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and not s.downed and s.team == team:
			n += 1
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and not v.is_logistics():
			n += RtsForce.HULL_MEN
	return n












const FORT_FAR: = 70.0

const FORT_BACK: = 25.0

const FORT_KEEP: = 60.0


const FORT_ARMY: = 50.0
static var fort_truck: = not UserArgs.args.has("--nofortruck")

var _fort: = {}

var _fort_truck: = {}


func _fortified_far(team: int) -> Vector3:
	if not fort_truck or brain == null:
		return Vector3.INF
	var cands: Array[Vector3] = []
	for n: MgNest in game.nests:
		if is_instance_valid(n) and n.team == team and not n.neutral\
		and (n.manned() or is_instance_valid(n.runner)):
			cands.append(n.global_position)
	for t: Tower in game.towers:
		if not is_instance_valid(t) or t.team != team or not t.built or t.fallen:
			continue
		for m in game.soldiers:
			if m.team == team and not m.dead and not m.downed\
			and m.global_position.distance_to(t.global_position) < 14.0:
				cands.append(t.global_position)
				break
	if net.points != null:
		for pt in net.points.points:
			if int(pt.holder) == team and int(pt.present.get(team, 0)) > 0\
			and not pt.contested():
				cands.append(pt.at)
	var now: = _now()
	var old: Dictionary = _fort.get(team, {})
	var best: = Vector3.INF
	var best_d: = FORT_FAR
	for at in cands:
		var d: = _base_distance(team, at)
		if d <= FORT_FAR:
			continue
		if not old.is_empty() and at.distance_to(old.at) < 12.0:
			best = old.at
			break
		if d > best_d:
			best_d = d
			best = at
	if best != Vector3.INF:
		_fort[team] = {"at": best, "seen": now}
		return best
	if not old.is_empty() and now - float(old.seen) < FORT_KEEP\
	and _base_distance(team, old.at) > FORT_FAR:
		return old.at
	_fort.erase(team)
	return Vector3.INF



func _base_distance(team: int, at: Vector3) -> float:
	var d: = INF
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			d = minf(d, f.global_position.distance_to(at))
	return d




func _fort_truck_of(team: int, trucks: Array, at: Vector3) -> Vehicle:
	var had = _fort_truck.get(team)
	if had != null and is_instance_valid(had) and not (had as Vehicle).dead and had in trucks:
		return had
	var best: Vehicle = null
	var best_d: = INF
	for v in trucks:
		var a: AmmoTruck = (v as Vehicle).ammo
		if a == null or _truck_away(a):
			continue
		var d: float = (v as Vehicle).global_position.distance_to(at)
		if d < best_d:
			best_d = d
			best = v
	if best != null:
		_fort_truck[team] = best
	return best







func _fort_spot(at: Vector3, bearing: Vector3) -> Vector3:
	var half: float = game.arena.half - 12.0
	var m: TacticalMap = game.get("map")
	for r: float in [FORT_BACK, FORT_BACK - 8.0, FORT_BACK + 8.0, FORT_BACK + 16.0, 12.0]:
		for j in 9:
			var turn: = float((j + 1) / 2) * 0.35 * (1.0 if j % 2 == 0 else -1.0)
			var p: = at - bearing.rotated(Vector3.UP, turn) * r
			p = Vector3(clampf(p.x, - half, half), 0.0, clampf(p.z, - half, half))
			if m == null or not m.covers(p) or m.drive_clear(p, p):
				return p
	return Vector3.INF



static func _truck_away(a: AmmoTruck) -> bool:
	return a.state == AmmoTruck.State.TO_BASE or a.state == AmmoTruck.State.LOADING\
	or a.state == AmmoTruck.State.RETURNING







func _answer_air(team: int) -> bool:
	var w: = _air_defence_want(team)
	if w.is_empty():
		return false

	for f: Facility in net.facilities:
		if is_instance_valid(f) and f.team == team and int(f.kind) == int(w.trainer)\
		and (f.queue as Array).has(int(w.unit)):
			return false

	var hold: = _lorry_hold(team)
	if not _order_unit(team, int(w.trainer), int(w.unit), hold):
		return false
	_last_note[team] = "air defence against their gunship"
	answers[team] = int(answers.get(team, 0)) + 1
	return true








func _answer_tank(team: int, p: CommanderPersonality) -> bool:
	if not _tank_answer_due(team):
		return false
	if not _order_armour(team, p, 0.0, true):
		return false
	_last_note[team] = "a tank against their tanks, off the whole bank"
	answers[team] = int(answers.get(team, 0)) + 1
	return true




func _tank_answer_due(team: int) -> bool:
	if not tank_answer_on or brain == null or not tank_want_on:
		return false
	if _tanks(team) > 0 or tank_short(team) <= 0:
		return false
	return brain.intel.believed(team, [RtsEstimator.Role.TANK]) >= 2.0








func _restore_lorry(team: int) -> bool:
	if not answer_on or net.lorries_lost(team) <= 0:
		return false
	var tb: = net.truck_base(team)
	if tb == null or road_hot(team, tb) or net.truck_error(team, tb) != "":
		return false


	if net.main_lorry_due(tb) >= 0.0:
		return false
	if not net.buy_truck(team, tb):
		return false
	lorries_back[team] = int(lorries_back.get(team, 0)) + 1
	_last_note[team] = "the lorry back on the road to (%d,%d)" % [
		roundi(tb.global_position.x), roundi(tb.global_position.z)]
	return true



var lorries_back: = {}

var answers: = {}
var lorries_held: = {}




func note_hit(f: Fob, from: Vector3, amount: float) -> void :
	if f == null or not pictures.has(f.team):
		return
	_log_hit(f, from, amount)
	_pic(f.team).note_hit(f, from, amount)
	if ops != null:
		ops.note_hit(f, from, amount)






var _hit_t: = {}


func _log_hit(f: Fob, from: Vector3, amount: float) -> void :
	if from == Vector3.INF or not UserArgs.args.has("--log"):
		return
	var id: = f.get_instance_id()
	var now: = _now()
	if now - float(_hit_t.get(id, -9999.0)) < 10.0:
		return
	_hit_t[id] = now
	var parts: PackedStringArray = []
	for t in game.cfg.teams:
		var best: = INF
		var what: = "-"
		for s in game.soldiers:
			if s.dead or s.team != t:
				continue
			var d: float = s.global_position.distance_to(from)
			if d < best:
				best = d
				what = String(SoldierClass.TAG[s.cls.kind]).to_lower()
		var hb: = INF
		for v: Vehicle in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.team == t:
				hb = minf(hb, v.global_position.distance_to(from))
		parts.append("%s man %s@%s hull %s" % [Game.TEAM_NAME[int(t) % Game.TEAM_NAME.size()], 
			what, "-" if best == INF else "%.0fm" % best, 
			"-" if hb == INF else "%.0fm" % hb])
	print("[hit] %s base (%d,%d) -%.1f -> %.0f%%, burst %.0f m off; nearest: %s" % [
		Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], roundi(f.global_position.x), 
		roundi(f.global_position.z), amount, f.integrity() * 100.0, 
		from.distance_to(f.global_position), " | ".join(parts)])





func general(team: int) -> CommanderPersonality:
	if not generals.has(team):
		generals[team] = CommanderPersonality.make(
			_general_kind(team) if game != null else 0, 
			int(game.cfg.map_seed) + team if game != null else -1)
	return generals[team]




func effective(team: int) -> CommanderPersonality:
	if not opponents.has(team):
		return general(team)
	return opponents[team].effective(general(team))


var _scatter_t: = 1.0




func close_book() -> void :
	if book != null and not _book_closed:
		_book_closed = true
		book.finish()


func _exit_tree() -> void :
	close_book()
	RTS_PROF.report(PackedStringArray(Step.keys()))


func _physics_process(delta: float) -> void :
	if game != null and game.match_over:
		close_book()


	if game == null or net == null or game.match_over or PerfLab.no_generals or BenchBattles.holding:
		return


	if FIRST_BATTLE.holds(game):
		return

	_scatter_t -= delta
	if _scatter_t <= 0.0:
		_scatter_t = 1.0
		for team in game.cfg.teams:
			if not runs(team):
				continue
			ShellScatter.pass_for(game, team)
	_t -= delta
	if _t > 0.0:
		return


	var period: = 9.9
	for team in game.cfg.teams:
		if not runs(team):
			continue
		period = minf(period, general(team).replan)
	_t = maxf(period, 0.5)
	if RTS_PROF.sums_on and _now() >= _prof_t:
		_prof_t = _now() + RTS_PROF.EVERY
		RTS_PROF.report(PackedStringArray(Step.keys()))



	for team in game.cfg.teams:


		if not runs(team):
			continue
		if not _due.get(team, false):
			_due[team] = true
			_pass_period[team] = _now() - float(_pass_started.get(team, _now()))
			_pass_started[team] = _now()










func idle_step(budget_us: int) -> bool:
	if game == null or net == null or game.match_over:
		return false
	var t0: = Time.get_ticks_usec()
	var did: = false
	for team in game.cfg.teams:
		if not _due.get(team, false):
			continue
		if ThreeSides.is_out(team):
			_due[team] = false
			_task[team] = 0
			continue
		while _due.get(team, false) and Time.get_ticks_usec() - t0 < budget_us:
			_step_team(team)
			did = true
		if Time.get_ticks_usec() - t0 >= budget_us:
			break
	return did



func _step_team(team: int) -> void :
	var step: int = int(_task.get(team, 0))
	var t0: = Time.get_ticks_usec()
	RTS_PROF.begin()
	preload("res://scripts/logistics/general_push.gd").step(self, team)
	GEN_ADAPT.step(self, team)
	GENERAL_ROSTER.enter(team)
	_run_step(team, step)
	GENERAL_ROSTER.leave()
	RTS_PROF.mark(STEP_PART[step])
	var us: = float(Time.get_ticks_usec() - t0)
	RTS_PROF.end(team, step, int(us), step + 1 >= Step.DONE)
	_cost[team] = float(_cost.get(team, 0.0)) + us
	var acc: PackedFloat32Array = _step_acc.get(team, PackedFloat32Array())
	if acc.size() != Step.DONE:
		acc.resize(Step.DONE)
		acc.fill(0.0)
	acc[step] = us
	_step_acc[team] = acc
	step += 1
	if step >= Step.DONE:
		_task[team] = 0
		_due[team] = false
		_pass_us[team] = float(_cost.get(team, 0.0))
		_cost[team] = 0.0
		_step_us[team] = acc.duplicate()
	else:
		_task[team] = step











static var seat_armies_on: bool = not UserArgs.args.has("--oldseatarmies")



func one_army(team: int) -> bool:
	return seat_armies_on and net != null and net.split(team) and net._side_owns(team)


func _run_step(team: int, step: int) -> void :
	match step:
		Step.PIC_UNITS:
			_take_production(team)
			RTS_PROF.mark(&"take_production")
			_pic(team).refresh_units()
		Step.PIC_STRUCT:
			_pic(team).refresh_structures()


			if knows != null:
				knows.seed(team)
				RTS_PROF.mark(&"knows")
		Step.PIC_FIELDS:
			_pic(team).refresh_fields()
		Step.OPPONENT:
			opponent(team).update()
			RTS_PROF.mark(&"opponent.update")

			if foe != null:
				foe.update(team)

			if brain != null:
				brain.update(team)
				RTS_PROF.mark(&"brain")

			if book != null:
				book.observe(team)
				RTS_PROF.mark(&"book")
		Step.SPEND:








			_spend_note[team] = war.spend(team, _pic(team).contact_list(), 
				effective(team))
		Step.ENGINEER:
			var p: = effective(team)
			_track_income(team)


			var allow: float = float(war.envelopes(team, p).works)
			var fund: float = maxf(net.balance(team) - allow, 0.0)

			engineer.fronts[team] = front_line(team)



			var spent: = 0.0
			var tun_spent: = 0.0
			if tunnel != null and Faction.can_tunnel(Game.faction_of(team)):
				tun_spent = tunnel.plan(team, p, float(war.envelopes(team, p).tunnels))
				RTS_PROF.mark(&"eng.tunnel")
			spent += engineer.plan(team, p, _forward_bearing(team), 
				fund, maxf(allow - spent, 0.0))
			RTS_PROF.mark(&"eng.plan")
			war.took(team, "works", spent)
			war.took(team, "tunnels", tun_spent)
		Step.BOARD:
			if _surrenders(team):
				return
			if net.split(team) and not one_army(team):
				for f in net.forces_of(team):
					SupplyNet.ordering_force = f
					_deal(team, effective(team))
				SupplyNet.ordering_force = -1
			else:
				_deal(team, effective(team))
		Step.EXECUTORS:
			if net.split(team) and not one_army(team):
				for f in net.forces_of(team):
					SupplyNet.ordering_force = f
					_executors(team, effective(team))
				SupplyNet.ordering_force = -1
			else:
				_executors(team, effective(team))


			RTS_AMMO_ORDERS.think(self, team, effective(team))








var _earned_hist: = {}
var _income_rate: = {}
const INCOME_WINDOW: = 90.0


func _track_income(team: int) -> void :
	var now: = _now()
	var hist: Array = _earned_hist.get(team, [])
	hist.append([now, net.earned_total(team)])
	while hist.size() > 2 and now - float(hist[0][0]) > INCOME_WINDOW:
		hist.pop_front()
	_earned_hist[team] = hist
	var span: float = now - float(hist[0][0])
	if span > 10.0:
		_income_rate[team] = (net.earned_total(team) - float(hist[0][1])) / span
	elif not _income_rate.has(team):


		_income_rate[team] = 0.7


func income_rate(team: int) -> float:
	return float(_income_rate.get(team, 0.0))



func _plan_team(team: int) -> void :
	for step in Step.DONE:
		GENERAL_ROSTER.enter(team)
		_run_step(team, step)
		GENERAL_ROSTER.leave()





















func _take_production(team: int) -> void :
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team:
			fac.auto = false





	for q in net.quarters(team):
		if is_instance_valid(q):
			q.auto = false















func intel(team: int) -> Array:
	if game == null:
		return []
	return _pic(team).contact_list()



func threat_at(picture: Array, at: Vector3, r: float) -> float:
	var n: = 0.0
	for c in picture:
		if (c.pos as Vector3).distance_to(at) <= r:
			n += c.conf
	return n




























const BEHIND_LINE: = 1.3



const BEHIND_STEP: = 3.0








func _behind_the_line(team: int, at: Vector3) -> bool:
	var known: Dictionary = _pic(team).trench
	if known.is_empty() or game == null or game.trench == null:
		return false
	var from: = _team_centre(team)
	var span: = at - from
	span.y = 0.0
	var n: = int(span.length() / BEHIND_STEP)
	if n <= 1:
		return false
	for i in range(1, n):
		var p: Vector3 = from + span * (float(i) / float(n))
		if known.has(game.trench.cell_of(p)):
			return true
	return false


























const TRENCH_SPOT: = 105.0








const STORM_SPAN: = 34.0




const STORM_JOBS: = 2








const STORM_MANNED: = 18.0




const DIST_CAP: = 1.8














func _gk(team: int) -> int:
	var f: = SupplyNet.ordering_force
	return team if f < 1 or net == null or not net.split(team) else team + 2 * f


func _deal(team: int, p: CommanderPersonality) -> void :
	var picture: = _pic(team).contact_list()
	var squads: = _my_squads(team)
	_attacks[_gk(team)] = []
	if squads.is_empty():
		return

	var jobs: = _jobs(team, picture, p)
	jobs.sort_custom( func(a, b): return a.score > b.score)
	RTS_PROF.mark(&"board.jobs")

	var free: = squads.duplicate()

	if mounted != null:
		for sq in mounted.held(team):
			free.erase(sq)

	if empty_base != null:
		for sq in empty_base.keep(team, free):
			free.erase(sq)
			_release_if_line(sq)







	if ops != null:
		for sq in ops.withdrawals(team, p, free):
			free.erase(sq)
			_release_if_line(sq)
		for sq in ops.tick(team, p, jobs, free):
			free.erase(sq)
			_release_if_line(sq)
	RTS_PROF.mark(&"board.ops")

	if mounted != null:
		for sq in mounted.step(team, p, free):
			free.erase(sq)
		RTS_PROF.mark(&"board.mounted")











	var kept_crews: Array = FRONT_PLAN.crews(self, team) if p.feint else []
	if p.feint and free.size() - FRONT_PLAN.among(kept_crews, free) >= 3:
		var decoy: = _feint_target(team, jobs)
		if decoy != Vector3.INF:



			var cands: Array = free.filter( func(q) -> bool: return not war.is_picket(team, q))
			cands = cands.filter( func(q) -> bool: return not kept_crews.has(q))
			var sq = _nearest(cands, decoy)
			if sq != null:
				free.erase(sq)
				_assign(sq, {"at": decoy, "task": Task.FEINT, "score": 0.0, 
					"ref": null})
















	RTS_PROF.mark(&"board.feint")
	var sent: = war.command(team, p, free)
	RTS_PROF.mark(&"war.rest")




	var commit: int = maxi(1, int(ceil(float(free.size() + sent) * p.commit)))

	var la: Dictionary = _last_attack.get(team, {})
	var held_at: Vector3 = la.get("at", Vector3.INF)\
	if int(la.get("hooks", 0)) > 0 and _now() - float(la.get("seen", -9999.0)) <= ATTACK_LAPSE\
	else Vector3.INF
	for j in jobs:
		if free.is_empty() or sent >= commit:
			break






		if held_at != Vector3.INF and _is_attack(j.task)\
		and held_at.distance_to(j.at) < ATTACK_SAME:
			continue



		if _is_attack(j.task):
			continue

		var sq = ENGINEER_SQUAD.pick(self, free, j)
		if sq == null:
			sq = _nearest(free, j.at)
		if sq == null:
			break








		if _is_attack(j.task) and sq.ammo_state() < p.attack_ammo:
			var depot: = _stocked_base(team, sq.centre())
			free.erase(sq)
			if depot != Vector3.INF:
				_assign(sq, {"at": depot, "task": Task.REARM, "score": 0.0, 
					"ref": null})
			else:
				_assign(sq, {"at": _fallback_focus(team), "task": Task.SCREEN, 
					"score": 0.0, "ref": null})
			continue
		free.erase(sq)
		_assign(sq, j)
		sent += 1



	var focus: = _fallback_focus(team)

	var spread: = front_line(team).has("anchor")
	var taken: Array = []
	for sq in free:
		var post: = _screen_point(team, focus, sq.centre(), taken if spread else [])
		if spread:
			taken.append(post)
		_assign(sq, {"at": post, "task": Task.SCREEN, "score": 0.0, "ref": null})

	RTS_PROF.mark(&"board.assign")



	_man_nests(team)
	RTS_PROF.mark(&"board.nests")
	_man_towers(team)
	RTS_PROF.mark(&"board.towers")
	_man_bunkers(team)
	RTS_PROF.mark(&"board.bunkers")


	var attacks: Array = []


	attacks.append_array(war.attack_jobs(team))
	for j in jobs:
		if _is_attack(j.task):
			attacks.append(j)
	_attacks[_gk(team)] = attacks

	if empty_base != null:
		empty_base.find(team)
		RTS_PROF.mark(&"board.emptybase")





const LIP_MAN_NEAR: = 18.0

static var nest_pick_on: = not UserArgs.args.has("--oldnestpick")


func _man_nests(team: int) -> void :
	for n in game.get("nests"):
		if not is_instance_valid(n) or n.team != team or n.manned():
			continue
		if n.get("walker") != null and is_instance_valid(n.get("walker")):
			continue
		var best = null
		var best_k: = -1.0
		for s in game.soldiers:
			if s.team != team or s.dead or s.downed or s.stowed() or not net.mine_now(s):
				continue

			if s.on_gun != null:
				continue
			var d: float = s.global_position.distance_to(n.global_position)
			if d > MgNest.MOUNT_CALL:
				continue
			var k: int = s.cls.kind
			if k == SoldierClass.Kind.MEDIC or k == SoldierClass.Kind.DRONE\
			or k == SoldierClass.Kind.MORTAR or k == SoldierClass.Kind.MORTAR_AMMO\
			or k == SoldierClass.Kind.MEDEVAC or k == SoldierClass.Kind.ATGM\
			or k == SoldierClass.Kind.ATGM_AMMO or SoldierClass.is_recon(k):
				continue
			var br = s.brain
			if br == null or not is_instance_valid(br):
				continue
			if br.get("order_house") != null:
				continue





			if nest_pick_on:
				var gw = br.get("gun_walk")
				if gw != null and is_instance_valid(gw) and gw != n and gw.get("walker") == s:
					continue
			var sq = br.get("squad")
			if sq != null and is_instance_valid(sq) and sq.leader == br:
				continue
			var score: float = (2.0 if k == SoldierClass.Kind.LMG else 1.0) - d / MgNest.MOUNT_CALL


			if n.lip and s.global_position.y < -0.6\
			and s.global_position.distance_to(n.station()) < LIP_MAN_NEAR:
				score += 1.5
			if score > best_k:
				best_k = score
				best = s
		if best != null:
			n.order_to_man(best, best.brain)




func _man_towers(team: int) -> void :
	for t in game.get("towers"):
		if not is_instance_valid(t) or t.team != team or not t.built or t.fallen:
			continue
		var slots: Array = t.roof_slots([])
		if slots.is_empty():
			continue
		var foot: Vector3 = t.ladder_foot()
		var cands: Array = []
		for s in game.soldiers:
			if s.team != team or s.dead or s.downed or s.stowed() or not net.mine_now(s):
				continue
			if s.global_position.distance_to(foot) > 36.0:
				continue
			var br = s.brain
			if br == null or not is_instance_valid(br) or br.get("order_house") != null:
				continue
			var k: int = s.cls.kind
			if k == SoldierClass.Kind.MEDIC or k == SoldierClass.Kind.MORTAR\
			or k == SoldierClass.Kind.MORTAR_AMMO or k == SoldierClass.Kind.MEDEVAC\
			or k == SoldierClass.Kind.ATGM or k == SoldierClass.Kind.ATGM_AMMO\
			or SoldierClass.is_recon(k):
				continue
			var sq = br.get("squad")
			if sq != null and is_instance_valid(sq) and sq.leader == br:
				continue
			var pri: float = 3.0 if k == SoldierClass.Kind.MARKSMAN\
			else (2.0 if k == SoldierClass.Kind.DRONE else 1.0)
			cands.append({"s": s, "pri": pri - s.global_position.distance_to(foot) / 36.0})
		cands.sort_custom( func(a, b): return a.pri > b.pri)
		var sent: = 0
		for c in cands:
			if sent >= 3 or slots.is_empty():
				break
			var slot: CoverPoint = slots.pop_front()
			(c.s as Soldier).brain.hold_building(t, slot.position, slot)
			sent += 1







const BUNKER_CALL: = 30.0


func _man_bunkers(team: int) -> void :
	for b in game.get("bunkers"):
		if not is_instance_valid(b) or int(b.team) != team or not b.built or b.fallen:
			continue
		var slots: Array = b.roof_slots([])
		if slots.is_empty():
			continue
		var mid: Vector3 = b.centre
		var cands: Array = []
		for s in game.soldiers:
			if s.team != team or s.dead or s.downed or s.stowed() or not net.mine_now(s):
				continue
			var dd: float = s.global_position.distance_to(mid)
			if dd > BUNKER_CALL:
				continue
			var br = s.brain
			if br == null or not is_instance_valid(br) or br.get("order_house") != null:
				continue
			if s.get("on_gun") != null:
				continue
			var k: int = s.cls.kind
			if k == SoldierClass.Kind.MEDIC or k == SoldierClass.Kind.MORTAR\
			or k == SoldierClass.Kind.MORTAR_AMMO or k == SoldierClass.Kind.MEDEVAC\
			or k == SoldierClass.Kind.DRONE or k == SoldierClass.Kind.ATGM\
			or k == SoldierClass.Kind.ATGM_AMMO or SoldierClass.is_recon(k):
				continue
			var sq = br.get("squad")
			if sq != null and is_instance_valid(sq) and sq.leader == br:
				continue
			var pri: float = (2.0 if k == SoldierClass.Kind.LMG else 1.0)\
			+ (1.0 if s.global_position.y < -0.6 else 0.0) - dd / BUNKER_CALL
			cands.append({"s": s, "pri": pri})
		cands.sort_custom( func(x, y): return x.pri > y.pri)
		for c in cands:
			if slots.is_empty():
				break
			var slot: CoverPoint = slots.pop_front()
			(c.s as Soldier).brain.hold_building(b, slot.position, slot)





func _executors(team: int, p: CommanderPersonality) -> void :
	var squads: = _my_squads(team)
	var attacks: Array = _attacks.get(_gk(team), [])



	if nuke_ai != null:
		var es: Dictionary = NUKE_AI.enemy_silo(team)
		if not es.is_empty():
			attacks = attacks.duplicate()
			attacks.push_front({"at": es.at, "task": Task.RAID, "score": 99.0, "ref": es.ref, 
				"silo": true})
	fires.plan(team, p, attacks)
	armour.plan(team, p, attacks[0].at if not attacks.is_empty()
		else _fallback_focus(team), squads)
	if air != null:
		air.plan(team, p, attacks, squads)

	if nuke_ai != null:
		nuke_ai.plan(team)
	if AmmoTruck.enabled and ai_ammo:
		_place_ammo_trucks(team)









func _scout_point(team: int) -> Vector3:
	var to: = _enemy_ground(team)
	if to == Vector3.INF:
		return Vector3.INF
	var n: = int(_scout_bearing.get(team, 0))
	if n == 0:
		return to
	var here: = _team_centre(team)
	var across: Vector3 = to - here
	across.y = 0.0
	across = across.normalized().cross(Vector3.UP)\
	* (game.arena.half * 0.34 * (1.0 if n % 2 == 1 else -1.0))
	var at: Vector3 = to + across * (1.0 + floor(float(n - 1) * 0.5) * 0.5)
	var lim: float = game.arena.half - 14.0
	return Vector3(clampf(at.x, - lim, lim), 0.0, clampf(at.z, - lim, lim))




var _scout_bearing: Dictionary = {}


func _is_attack(task: int) -> bool:
	return task == Task.RAID or task == Task.INTERDICT or task == Task.FEINT\
	or task == Task.FIREBASE or task == Task.FLANK or task == Task.STORM
















































func _deliberate_attack(team: int, p: CommanderPersonality, jobs: Array, 
		free: Array, from_at: = Vector3.INF) -> int:
	if p.assault_sections <= 0 or free.size() < p.assault_sections:
		return 0








	var target: = {}
	for j in jobs:
		if (j.task == Task.RAID or j.task == Task.STORM)\
		and j.score >= p.assault_score:
			target = j
			break
	if target.is_empty():
		return 0





	var able: Array = []
	for sq in free:
		if sq.ammo_state() >= p.attack_ammo:
			able.append(sq)
	if able.size() < p.assault_sections:
		return 0

	var at: Vector3 = target.at




	var from: = from_at if from_at != Vector3.INF else _team_centre(team)
	var back: = from - at
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.01\
	else _forward_bearing(team) * -1.0

	var committed: = 0




	var hk: = _hook_state(team, at)
	var by: Dictionary = hk.by
	var flankers: Array = []
	for sq in able:
		if by.has(sq.get_instance_id()):
			flankers.append(sq)





	var fire_at: = at + back * FIREBASE_STANDOFF
	var pool: Array = []
	for sq in able:
		if not flankers.has(sq):
			pool.append(sq)
	var base_sq = _nearest(able if pool.is_empty() else pool, fire_at)
	if base_sq != null:
		able.erase(base_sq)
		flankers.erase(base_sq)
		free.erase(base_sq)
		_assign(base_sq, {"at": fire_at, "task": Task.FIREBASE, 
			"score": target.score, "ref": target.get("ref")})
		committed += 1






	var flanks: int = 2 if able.size() >= p.assault_sections + 1 else 1
	var sides: Array = [1.0, -1.0]
	if flanks == 1:
		var keep: = 0.0
		for f in flankers:
			keep = float(by[f.get_instance_id()].sgn)
			break
		sides = [keep if keep != 0.0 else _open_side(team, at, back)]
	var still_by: = {}
	var hooking: = 0
	for sgn: float in sides:
		if able.is_empty():
			break


		var side: = Vector3( - back.z, 0.0, back.x) * sgn
		var sq = null
		for f in flankers:
			if able.has(f) and is_equal_approx(float(by[f.get_instance_id()].sgn), sgn):
				sq = f
				break
		if sq == null:
			sq = _nearest(able, at + side * FLANK_HINT)
		if sq == null:
			break
		able.erase(sq)
		free.erase(sq)
		var job: = _flank_job(team, sq, target, at, back, sgn, by)
		still_by[sq.get_instance_id()] = by[sq.get_instance_id()]
		if bool(job.get("hook", false)):
			hooking += 1
		_assign(sq, job)
		committed += 1


	hk.by = still_by


	var wait: = hooking > 0




	var assault: = mini(able.size(), p.assault_max)
	var perp: = Vector3( - back.z, 0.0, back.x)
	for i in assault:
		var sq = _nearest(able, at)
		if sq == null:
			break
		able.erase(sq)
		free.erase(sq)
		if wait:



			var off: Vector3 = perp * (14.0 * (floorf(float(i) * 0.5) + 1.0))\
			* (1.0 if i % 2 == 0 else -1.0)
			_assign(sq, {"at": fire_at + off, "task": Task.FIREBASE, 
				"score": target.score, "ref": target.get("ref")})
			committed += 1
			continue







		_assign(sq, {"at": at, "task": int(target.task), "score": target.score, 
			"ref": target.get("ref")})
		committed += 1

	if committed > 0:








		var prev: Dictionary = _last_attack.get(team, {})
		var fresh: bool = prev.is_empty()\
		or Vector3(prev.get("at", Vector3.INF)).distance_to(at) >= ATTACK_SAME\
		or _now() - float(prev.get("seen", -9999.0)) > ATTACK_LAPSE
		var since: float = _now() if fresh else float(prev.get("since", _now()))
		_last_attack[team] = {"at": at, "since": since, "seen": _now(), 
			"n": committed, "task": int(target.task), "hooks": hooking, 
			"flanks": still_by.size()}
		if fresh:
			_last_note[team] = "deliberate attack: %d sections on %s%s" % [
				committed, TASK_NAME[int(target.task)].to_lower(), 
				(", %d going round" % hooking) if hooking > 0 else ""]



			if air != null:
				air.request_run(team, at)
	return committed



const ATTACK_SAME: = 30.0



const ATTACK_LAPSE: = 20.0









const FIREBASE_STANDOFF: = 46.0





const FLANK_HINT: = 55.0


var _last_attack: = {}




func _jobs(team: int, picture: Array, p: CommanderPersonality) -> Array:
	var jobs: Array = []

	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team:
			continue
		var threat: = threat_at(picture, f.global_position, 34.0)
		if not f.built:






			jobs.append({"at": f.approach_point(_gate_of(team)) if Fob.fix_on()\
			else f.global_position, "task": Task.DIG, 
				"score": 3.0 + threat * 0.4, "ref": f})
			continue
		var thin: = f.ammo_fraction() < p.thin_ammo





		var cut: = not net.is_live(f)
		if threat > 0.15 or thin or cut:
			jobs.append({"at": _garrison_point(team, f), "task": Task.GARRISON, 
				"score": 1.2 + threat * 1.4 + (0.5 if thin else 0.0)
					+ (1.3 if cut else 0.0), 
				"ref": f})



	if staking_party(team):
		jobs.append({"at": stake_point(team), "task": Task.DIG, "score": 3.0, "ref": null})








	for fac: Facility in net.facilities:
		if not is_instance_valid(fac) or fac.team != team or fac.built:
			continue
		jobs.append({"at": fac.global_position, "task": Task.DIG, 
			"score": 2.6, "ref": fac})







	var mend: = RepairJobs.of(game)
	if mend != null:
		var hosts: Array = []
		hosts.append_array(net.fobs)
		hosts.append_array(net.facilities)
		for h in hosts:
			if not is_instance_valid(h) or h.team != team or not h.built:
				continue
			if h.integrity() >= 0.75 or threat_at(picture, h.global_position, 34.0) > 0.1:
				continue
			if mend.start(h, team) == TrenchNet.NONE:
				continue
			jobs.append({"at": mend.order_point(h), "task": Task.DIG, 
				"score": 2.0 + (1.0 - h.integrity()), "ref": null})



	ENGINEER_SQUAD.board_jobs(self, team, picture, jobs)








	for at in engineer.ambush_points(team):
		if _open_work_near(team, at, TrenchNet.DIG_CALL) <= 0:
			continue
		jobs.append({"at": at, "task": Task.DIG, "score": 1.9, "ref": null})











	var pic: = _pic(team)
	var cut_points: Dictionary = pic.believed_articulation()
	var here: = _team_centre(team)
	var half: float = maxf(game.arena.half, 1.0)
	var full: = at_ceiling(team, p)
	for id in pic.bases:
		var m: Dictionary = pic.bases[id]
		if m.team == team:
			continue
		var f = instance_from_id(id)
		var score: float = 1.4 * p.raid_appetite


		if cut_points.has(id):
			score += p.raid_cut_bonus


		if full:
			score += CEILING_TAKE




		if pic.believed_cut(id):
			score += 0.8
		score -= here.distance_to(m.at) / half * 0.9
		score -= threat_at(picture, m.at, 26.0) * 0.35

		if _behind_the_line(team, m.at):
			score -= BEHIND_LINE
		jobs.append({"at": m.at, "task": Task.RAID, "score": score, "ref": f})



	for st in _storm_targets(team, picture, p):
		jobs.append(st)


	if p.interdict > 0.0:
		for at in _interdict_points(team):
			var score: float = 1.25 * p.interdict
			score -= here.distance_to(at) / half * 0.9
			score -= threat_at(picture, at, 30.0) * 0.5
			jobs.append({"at": at, "task": Task.INTERDICT, "score": score, 
				"ref": null})

	return jobs


































func _storm_targets(team: int, picture: Array, p: CommanderPersonality) -> Array:
	if p.storm_appetite <= 0.0 or game == null or game.trench == null:
		return []
	var known: Dictionary = _pic(team).trench
	if known.is_empty():
		return []
	var here: = _team_centre(team)
	var half: float = maxf(game.arena.half, 1.0)











	var axis: = _flat(_fallback_focus(team) - here)
	axis = axis.normalized() if axis.length_squared() > 0.01 else Vector3.ZERO













	var ours: = {}
	for s2 in game.soldiers:
		if s2.team != team or s2.dead or s2.downed:
			continue
		ours[game.trench.cell_of(s2.global_position)] = true

	var scored: Array = []
	for c: Vector2i in known:


		if not game.trench.is_dug_key(c) or ours.has(c):
			continue
		var at: Vector3 = game.trench.centre_of(c)
		if TrenchNet.is_section(c) and ours.has(game.trench.cell_of(at)):
			continue









		var held: = threat_at(picture, at, STORM_MANNED)













		var score: float = 2.2 * p.storm_appetite
		score += minf(held, 3.0) * 0.85 * p.storm_appetite









		score -= minf(here.distance_to(at) / half, DIST_CAP) * 0.9
		var toward: = _flat(at - here)
		if axis != Vector3.ZERO and toward.length_squared() > 0.01:
			score += toward.normalized().dot(axis) * 0.45
		scored.append({"at": at, "score": score, "held": held})
	if scored.is_empty():
		return []
	scored.sort_custom( func(a, b): return a.score > b.score)

	var out: Array = []
	for e in scored:
		if out.size() >= STORM_JOBS:
			break
		var clash: = false
		for o in out:
			if (o.at as Vector3).distance_to(e.at) < STORM_SPAN:
				clash = true
				break
		if clash:
			continue
		out.append({"at": e.at, "task": Task.STORM, "score": e.score, 
			"ref": null})
	return out






func _nearest_enemy_cell(team: int) -> float:
	if game == null or game.trench == null or engineer == null:
		return -1.0
	var best: = INF
	for c: Vector2i in _pic(team).trench:
		if not game.trench.is_dug_key(c):
			continue
		var at: Vector3 = game.trench.centre_of(c)
		for s2 in game.soldiers:
			if s2.team != team or s2.dead:
				continue
			best = minf(best, s2.global_position.distance_to(at))
	return -1.0 if best == INF else best


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)



















func _garrison_point(team: int, f: Fob) -> Vector3:
	var trench = game.trench
	if trench == null:
		return f.approach_point(f.global_position + _forward_bearing(team) * 60.0)\
		if Fob.fix_on() else f.global_position
	var toward: = _forward_bearing(team)
	var home: Vector3 = f.global_position



	var best: = Vector3.INF
	var best_score: = - INF


	var dug_at: Array = []
	for c in trench.cells:
		dug_at.append(trench.centre_of(c))
	if engineer != null:
		dug_at.append_array(engineer.held_points(team))
	for at: Vector3 in dug_at:
		var off: = at - home
		off.y = 0.0
		var d: = off.length()
		if d > GARRISON_BELT:
			continue
		var facing: float = off.normalized().dot(toward) if d > 0.5 else 0.0

		var score: float = facing * 2.0 - d / maxf(GARRISON_BELT, 1.0)
		if score > best_score:
			best_score = score
			best = at


	if best != Vector3.INF:
		return best
	return f.approach_point(home + toward * 60.0) if Fob.fix_on() else home


































func _screen_point(team: int, focus: Vector3, from: Vector3, 
		taken: Array = []) -> Vector3:
	var trench = game.trench
	if trench == null or engineer == null:
		return focus
	var best: = Vector3.INF
	var best_d: float = from.distance_to(focus)


	for at: Vector3 in engineer.held_points(team):
		var near_taken: = false
		for t: Vector3 in taken:
			if at.distance_to(t) < SCREEN_APART:
				near_taken = true
				break
		if near_taken:
			continue
		var d: float = at.distance_to(focus)
		if d < best_d:
			best_d = d
			best = at
	if best != Vector3.INF:
		return best






	var home: Fob = null
	var home_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d2: float = f.global_position.distance_to(from)
		if d2 < home_d:
			home_d = d2
			home = f
	if home == null:
		return focus
	var out: = focus - home.global_position
	out.y = 0.0
	if out.length_squared() < 1.0:
		return home.global_position
	return home.global_position + out.normalized() * SCREEN_OFF





const GARRISON_BELT: = 34.0

const SCREEN_OFF: = 46.0


const SCREEN_APART: = 22.0



func _open_work_near(team: int, at: Vector3, r: float) -> int:
	if game.trench == null:
		return 0
	var n: = 0
	for c in game.trench.works:
		if game.trench.works[c].get("team", 0) != team:
			continue
		if game.trench.centre_of(c).distance_to(at) <= r:
			n += 1
	return n














func _interdict_points(team: int) -> Array:
	var mine: Array = []
	var pic: = _pic(team)
	for id in pic.bases:
		var m: Dictionary = pic.bases[id]
		if m.team == team:
			continue
		mine.append(m.at)
	var out: Array = []
	for i in mine.size():
		for j in range(i + 1, mine.size()):
			var a: Vector3 = mine[i]
			var b: Vector3 = mine[j]
			if a.distance_to(b) > INTERDICT_PAIR:
				continue
			out.append((a + b) * 0.5)




	var gate: = _gate_of(_enemy_of(team))
	var near: = Vector3.INF
	var best: = INF
	for at in mine:
		var d: float = at.distance_to(gate)
		if d < best:
			best = d
			near = at
	if near != Vector3.INF and best > 40.0:
		out.append(gate.lerp(near, 0.62))
	return out









func _feint_target(team: int, jobs: Array) -> Vector3:
	var main: = Vector3.INF
	var decoy: = Vector3.INF
	for j in jobs:
		if not _is_attack(j.task):
			continue
		if main == Vector3.INF:
			main = j.at
			continue


		if j.at.distance_to(main) > 70.0:
			decoy = j.at
			break
	return decoy




func _assign(sq, job: Dictionary) -> void :
	var was: Dictionary = _plan.get(sq.get_instance_id(), {})


	var line_ref = job.get("ref") if int(job.task) == Task.GARRISON else null
	var screen_line: bool = int(job.task) == Task.SCREEN and defend_lines\
	and game.trench != null and game.trench.contains_point(job.at)
	if bool(was.get("line", false)):
		var same: bool = (line_ref != null and was.get("line_ref") == line_ref)\
		or (screen_line and was.get("line_ref") == null\
		and (was.get("at", Vector3.INF) as Vector3).distance_to(job.at) < LINE_KEEP)
		if not same:
			_release_line(sq)



	if ops != null and not bool(job.get("walked", false)) and ops.through_tunnel(sq, job):
		return


	if int(job.task) == Task.DIG and bool(job.get("tunnel", false)):
		_assign_tunnel_party(sq, job, was)
		_plan[sq.get_instance_id()] = {"task": Task.DIG, "at": job.at, "since": _now(), 
			"tunnel": true}
		return
	sq.objective = job.at
	match job.task:
		Task.SCOUT:







			sq.cmd = Squad.Cmd.MOVE
			sq.cmd_at = job.at
		Task.DIG, Task.GARRISON, Task.REARM:












			sq.cmd = Squad.Cmd.MOVE
			sq.cmd_at = job.at
		Task.RAID, Task.FEINT, Task.STORM:





			sq.cmd = Squad.Cmd.ASSAULT
			sq.cmd_at = job.at
		Task.FIREBASE:






			sq.cmd = Squad.Cmd.SUPPRESS
			sq.cmd_at = job.at
		Task.FLANK:
			if bool(job.get("hook", false)):


				sq.cmd = Squad.Cmd.MOVE
				sq.cmd_at = job.at
			else:













				var fs: float = float(job.get("fs", 
					1.0 if int(job.get("side", 0)) == 0 else -1.0))
				sq.cmd = Squad.Cmd.FLANK_L if fs > 0.0 else Squad.Cmd.FLANK_R
				sq.cmd_at = job.at
		Task.INTERDICT:




			sq.cmd = Squad.Cmd.MOVE
			sq.cmd_at = job.at
		Task.CAPTURE:






			sq.cmd = Squad.Cmd.CAPTURE if bool(job.get("ring", false)) else Squad.Cmd.MOVE
			sq.cmd_at = job.at
		_:
			sq.cmd = Squad.Cmd.MOVE
			sq.cmd_at = job.at





























	var task: int = job.task
	if task == Task.DIG:
		var same_job: bool = not build_once_off\
		and int(was.get("task", -1)) == Task.DIG\
		and (was.get("at", Vector3.INF) as Vector3).distance_to(job.at) < 0.5



		for m in sq.alive():
			if same_job and m.build_ordered and m.build_job_at.distance_to(job.at) < 0.5:
				continue
			m.order_build_at(job.at)
	elif int(was.get("task", Task.SCREEN)) == Task.DIG:
		for m in sq.alive():
			m.clear_order()



	var line: = false
	var line_at: Vector3 = job.at
	if task == Task.GARRISON and line_ref is Fob and is_instance_valid(line_ref):
		line = _post_line(sq, line_ref as Fob, job.at)
	elif screen_line:




		if bool(was.get("line", false)) and was.get("line_ref") == null\
		and (was.get("at", Vector3.INF) as Vector3).distance_to(job.at) < LINE_KEEP:
			line_at = was.at
		line = _post_screen(sq, line_at)
	_plan[sq.get_instance_id()] = {"task": task, "at": line_at if line else job.at, 
		"since": _now(), "line": line, "line_ref": line_ref if line else null}
















static var defend_lines: = not UserArgs.args.has("--nodefendlines")
const LINE_NEAR: = 45.0
const LINE_SPACING: = 3.4
const LINE_POSTS_PER_PASS: = 2








const AMBUSH_QUIET: = 45.0

const LINE_KEEP: = 14.0

const SCREEN_LINE_R: = 16.0


const LINE_REACH: = RtsEngineer.FIRE_R + 7.0


func _post_line(sq, f: Fob, at: Vector3) -> bool:
	if not defend_lines or not SoldierBrain.stances_on or game.cover == null\
	or game.trench == null or engineer == null:
		return false
	var out: = engineer.facing_of(sq.team, f)
	var home: Vector3 = f.global_position
	var cells: Array = []



	for w: Vector3 in engineer.held_points(sq.team):
		var off: = Vector3(w.x - home.x, 0.0, w.z - home.z)
		var d: = off.length()
		if d < RtsEngineer.BELT_R + 3.0 or d > LINE_REACH:
			continue
		if off.normalized().dot(out) < 0.2:
			continue
		cells.append(w)
	if cells.size() < 3:
		return false
	var centre: = home + out * RtsEngineer.FIRE_R
	return _post_cells(sq, cells, centre)




func _post_screen(sq, at: Vector3) -> bool:
	if not defend_lines or not SoldierBrain.stances_on or game.trench == null\
	or engineer == null:
		return false
	var cells: Array = []
	for w: Vector3 in engineer.held_points(sq.team):
		if Vector2(w.x - at.x, w.z - at.z).length() <= SCREEN_LINE_R:
			cells.append(w)
	if cells.size() < 3:
		return false
	return _post_cells(sq, cells, at)





func _post_cells(sq, cells: Array, centre: Vector3) -> bool:
	cells.sort_custom( func(a, b) -> bool:
		return (a as Vector3).distance_squared_to(centre) < (b as Vector3).distance_squared_to(centre))
	var men: Array = sq.alive()
	var posts: Array = []
	for w: Vector3 in cells:
		if posts.size() >= men.size():
			break
		var clash: = false
		for p: Vector3 in posts:
			if Vector2(p.x - w.x, p.z - w.z).length() < LINE_SPACING:
				clash = true
				break
		if not clash:
			posts.append(w)

	var need: Array = []
	for m in men:
		var kept: = false
		if m.defending():
			for i in posts.size():
				var p2: Vector3 = posts[i]
				if Vector2(m.order_at.x - p2.x, m.order_at.z - p2.z).length() < 1.5:
					posts.remove_at(i)
					kept = true
					break
		if not kept:
			need.append(m)
	need.sort_custom( func(a, b) -> bool:
		return a.body.global_position.distance_squared_to(centre)\
		< b.body.global_position.distance_squared_to(centre))
	var sent: = 0
	for m in need:
		if sent >= LINE_POSTS_PER_PASS or posts.is_empty():
			break
		if m.suspended or m.body == null or m.body.dead or m.body.downed\
		or m.build_ordered:
			continue


		if m.get("gun_run") != null:
			continue
		if m.body.global_position.distance_to(centre) > LINE_NEAR:
			continue
		var best: = 0
		var best_d: = INF
		for i in posts.size():
			var d2: float = m.body.global_position.distance_squared_to(posts[i])
			if d2 < best_d:
				best_d = d2
				best = i
		var post: Vector3 = posts[best]
		posts.remove_at(best)
		m.take_order(post, null, SoldierBrain.DEFEND_RADIUS)
		m.set_stance(post_stance(int(sq.team), post))
		sent += 1
	return true







func post_stance(team: int, at: Vector3, m = null) -> int:
	if m != null and SoldierBrain.posts(m.stance):
		return m.stance
	if not SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
		return SoldierBrain.Stance.DEFEND
	if _pic(team).threat_at(at, AMBUSH_QUIET) > 0.0:
		return SoldierBrain.Stance.DEFEND
	return SoldierBrain.Stance.AMBUSH




func _release_line(sq) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	for m in sq.alive():
		if SoldierBrain.posts(m.stance):
			m.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
			if m.has_order() and not m.build_ordered:
				m.clear_order()
	var st: Dictionary = _plan.get(sq.get_instance_id(), {})
	if not st.is_empty():
		st["line"] = false
		st["line_ref"] = null




func _release_if_line(sq) -> void :
	if bool((_plan.get(sq.get_instance_id(), {}) as Dictionary).get("line", false)):
		_release_line(sq)



func _lines_held(team: int) -> int:
	var n: = 0
	for sq in _my_squads(team):
		if bool((_plan.get(sq.get_instance_id(), {}) as Dictionary).get("line", false)):
			n += 1
	return n












func _assign_tunnel_party(sq, job: Dictionary, was: Dictionary) -> void :
	var face: Vector3 = job.at
	var rally: Vector3 = job.get("rally", face)
	sq.objective = face
	sq.cmd = Squad.Cmd.MOVE
	sq.cmd_at = rally
	var same_job: bool = not build_once_off\
	and int(was.get("task", -1)) == Task.DIG\
	and (was.get("at", Vector3.INF) as Vector3).distance_to(face) < 0.5
	var men: Array = sq.alive()
	var party: Array = []
	for m in men:
		if m.build_ordered and m.build_job_at.distance_to(face) < 0.5:
			party.append(m)
	if party.size() < RtsTunnel.PARTY:
		var rest: Array = []
		for m in men:
			if not party.has(m):
				rest.append(m)
		rest.sort_custom( func(a, b) -> bool:
			return _party_key(sq, a, face) < _party_key(sq, b, face))
		for m in rest:
			if party.size() >= RtsTunnel.PARTY:
				break
			party.append(m)
	for m in men:
		if party.has(m):
			if same_job and m.build_ordered and m.build_job_at.distance_to(face) < 0.5:
				continue
			m.order_build_at(face)
		elif m.build_ordered:
			m.clear_order()


func _party_key(sq, m, face: Vector3) -> float:
	var k: float = m.body.global_position.distance_to(face)
	if m.body.below:
		k -= 1000.0
	if m == sq.leader:
		k += 10000.0
	return k











func _replace_losses(team: int, p: CommanderPersonality) -> bool:



	var men: = _men(team) - (war.picket_men(team) if war != null else 0)
	var want: int = MEN_FLOOR + MEN_PER_BASE * _bases(team)
	if men >= mini(want, MEN_FLOOR):
		return false

	if economy != null and EXP_OPENING.holds_men(economy, team, _men(team)):
		return false
	return _order_infantry(team, p, true)









func _open_first_base(team: int, picture: Array, p: CommanderPersonality) -> bool:
	if _has_base(team) or _unbuilt(team) > 0 or staking_party(team):
		return false
	if net.balance(team) < net.fob_price(team):
		return false




	var site: = _best_site(team, picture, p, false)
	if not site.has("at"):
		return false
	_start_base(team, site.at)
	return true







func _first_barracks(team: int, p: CommanderPersonality) -> bool:
	if not _has_base(team) or net.facility_count(team, Facility.Kind.BARRACKS) > 0:
		return false
	if _staking(team, Facility.Kind.BARRACKS):
		return false

	var p1: int = PLAYER_ONE.first_barracks(self, team, p)
	if p1 >= 0:
		return p1 == 1
	return _place_facility(team, Facility.Kind.BARRACKS, p)





















func _relink(team: int, picture: Array, p: CommanderPersonality) -> bool:
	if not _has_dark_base(team) or _unbuilt(team) > 0 or staking_party(team):
		return false
	if at_ceiling(team, p):
		return false
	if net.balance(team) < net.fob_price(team) + p.reserve * 0.5:
		return false
	var site: = _best_site(team, picture, p, false, 
		_dark_bases(team) if SupplyNet.rule_on("--nofobrelink") else [])
	if not site.has("at"):
		return false
	_start_base(team, site.at)
	return true





func _by_radar(team: int) -> bool:
	return RadarTruck.enabled and Faction.has_radar(Game.faction_of(team))





func _may_build(team: int, kind: int) -> bool:

	return Faction.builds(Game.faction_of(team), kind) and not preload("res://scripts/modes/infantry_mode.gd").shed_out(kind)





func _wants_radar(team: int, p: CommanderPersonality) -> bool:
	if not _by_radar(team) or not ai_radar:
		return false
	if net.radar_of(team) != null:
		return false
	return _bases(team) >= mini(2, maxi(p.factory_at_bases, 1)) and _men(team) >= MEN_FLOOR

























const GROUND_FIRST_BASES: = 3




















var _expand_blocked: = {}
const EXPAND_RETRY: = 30.0

















func ceiling(team: int, p: CommanderPersonality = null) -> int:
	if p == null:
		p = effective(team)


	if SupplyNet.ai_seat_bases_on and SupplyNet.bases_apart_on and net.split(team) and net._side_owns(team)\
	and net._zone_limit() <= 0:
		return mini(p.max_bases, net.base_cap()) * net.forces_of(team)
	return mini(p.max_bases, net.base_cap())



func at_ceiling(team: int, p: CommanderPersonality = null) -> bool:
	return net.fobs_owned(team) >= ceiling(team, p)






var _stakes: = {}






const STAKE_WALK: = 420.0
const STAKE_STALL: = 120.0
const STAKE_GAIN: = 4.0





const STAKE_AVOID: = 150.0
const STAKE_AVOID_R: = 40.0
var _stake_failed: = {}

var _party_ok: = {}
var _party_lost: = {}




func _start_base(team: int, at: Vector3) -> bool:
	var chosen: = at

	at = FobHouse.ai_pick(net, team, at)

	if not FRONT_PLAN.house_ok(FRONT_PLAN.frame(game, net, team), chosen, at):
		at = chosen
	if not net.men_near(at, team):
		_stakes[team] = {"at": at, "t": _now(), "moved": _now(), 
			"best": net.nearest_man(at, team), "force": SupplyNet.ordering_force}
		_last_why[team] = "a party walking out to the site"
		return false
	_stakes.erase(team)
	if net.build_fob(at, team) != null:
		_last_expand[team] = _now()
		_expand_blocked.erase(team)
		return true
	return false



func staking_party(team: int) -> bool:
	return _stakes.has(team)



func stake_point(team: int) -> Vector3:
	return (_stakes[team] as Dictionary).at if _stakes.has(team) else Vector3.INF





func _advance_stake(team: int) -> void :

	RtsBrain.EXP_GEN.digger_out(self, team)

	preload("res://scripts/logistics/digger_danger.gd").note(self, team)

	PLAYER_ONE.step(self, team)
	if not _stakes.has(team):
		return
	var st: Dictionary = _stakes[team]

	if int(st.get("force", -1)) >= 0 and SupplyNet.ordering_force != int(st.force):
		return
	var at: Vector3 = st.at
	var now: = _now()
	var d: = net.nearest_man(at, team, SupplyNet.STAKE_R)
	if d < float(st.get("best", INF)) - STAKE_GAIN:
		st.best = d
		st.moved = now






	if d > SupplyNet.STAKE_R and d < SupplyNet.STAKE_R * 2.2\
	and now - float(st.get("moved", st.t)) > STAKE_SHORT\
	and net.balance(team) >= net.fob_price(team):
		var near: = _stake_short_site(team, at)
		if near != Vector3.INF:
			at = near
			d = 0.0
	var patience: float = GEN_STRATEGY.w_of(self, team, &"stake_patience", 1.0)
	if now - float(st.t) > STAKE_WALK * patience or now - float(st.get("moved", st.t)) > STAKE_STALL * patience\
	or net.placement_error(at, team) != "":
		_stakes.erase(team)
		_stake_failed[team] = {"at": at, "t": now}
		_party_lost[team] = int(_party_lost.get(team, 0)) + 1
		return
	if d > SupplyNet.STAKE_R or net.balance(team) < net.fob_price(team):
		return
	_stakes.erase(team)
	if net.build_fob(at, team) != null:
		_party_ok[team] = int(_party_ok.get(team, 0)) + 1
		_last_expand[team] = _now()
		_expand_blocked.erase(team)



const STAKE_SHORT: = 20.0





func _stake_short_site(team: int, at: Vector3) -> Vector3:
	var man: = Vector3.INF
	var best_d: = INF
	for s in game.soldiers:
		if s.team != team or s.dead or s.downed or s.stowed():
			continue
		var dd: float = Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length()
		if dd < best_d:
			best_d = dd
			man = s.global_position
	if man == Vector3.INF:
		return Vector3.INF
	var spacing: = net.min_spacing()


	var spots: Array = []
	for r in [8.0, 16.0, 24.0, 32.0, 40.0]:
		for i in 12:
			var a: = TAU * float(i) / 12.0
			var c: = Vector3(man.x + cos(a) * r, 0.0, man.z + sin(a) * r)
			spots.append([Vector2(c.x - at.x, c.z - at.z).length(), c])
	spots.sort_custom( func(x, y) -> bool: return float(x[0]) < float(y[0]))
	var plan_fr: Dictionary = FRONT_PLAN.frame(game, net, team)
	for sp in spots:
		var c2: Vector3 = sp[1]
		if not FRONT_PLAN.legal(plan_fr, c2):
			continue
		if _spaced_ok(c2, team, spacing) and _road_ok(c2)\
		and net.placement_error(c2, team) == "":
			return c2
	return Vector3.INF



func _avoided(team: int, at: Vector3) -> bool:
	if not _stake_failed.has(team):
		return false
	var f: Dictionary = _stake_failed[team]
	if _now() - float(f.t) > STAKE_AVOID:
		_stake_failed.erase(team)
		return false
	return (f.at as Vector3).distance_to(at) < STAKE_AVOID_R














const LEAP_MARGIN: = 0.45


const CEILING_TAKE: = 0.3
const LEAP_LOOK: = 30.0
const LEAP_GAP: = 240.0
const LEAP_KEEP: = 3
static var leap_on: = not UserArgs.args.has("--nofobleap")
var _leap_looked: = {}
var _last_leap: = {}

var leaps: = {}


func _consider_leap(team: int, picture: Array, p: CommanderPersonality) -> bool:
	if not leap_on or not at_ceiling(team, p) or _unbuilt(team) > 0 or staking_party(team):
		return false
	var now: = _now()
	if now - float(_last_leap.get(team, -9999.0)) < LEAP_GAP\
	or now - float(_leap_looked.get(team, -9999.0)) < LEAP_LOOK:
		return false
	_leap_looked[team] = now
	var bases: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			bases.append(f)
	if bases.size() < LEAP_KEEP:
		return false
	var hosts: = {}
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.host != null\
		and is_instance_valid(fac.host):
			hosts[fac.host.get_instance_id()] = true
	var home: = _gate_of(team)
	var away: = _enemy_ground(team)
	var spacing: = net.min_spacing()
	var front: Dictionary = front_line(team)
	var worst: Fob = null
	var worst_s: = INF
	var dark: Fob = null
	for f: Fob in bases:
		if hosts.has(f.get_instance_id()) or threat_at(picture, f.global_position, 40.0) > 0.1:
			continue
		if dark == null and not net.is_live(f):
			dark = f

		var leap_plan: Dictionary = FRONT_PLAN.scan(self, team, f)
		var s: = _site_score(team, f.global_position, picture, home, away, p, 
			spacing, false, {} if not leap_plan.is_empty() else front, {"plan": leap_plan} if not leap_plan.is_empty() else {})
		if s < worst_s:
			worst_s = s
			worst = f
	var pick: Fob = dark if dark != null else worst
	if pick == null:
		return false


	var site: = _best_site(team, picture, p, true, [], true)
	var back: = float(pick.get_meta("paid", net.fob_cost()))\
	* CommandLayer.DEMOLISH_BACK * pick.integrity()




	if dark == null:
		if not site.has("at"):
			return false
		if float(site.score) - worst_s < LEAP_MARGIN:
			_last_why[team] = "at its ceiling; best site %.2f vs its worst base %.2f" % [
				float(site.score), worst_s]
			return false
		if net.balance(team) + back < net.fob_price(team):
			return false
	net.on_fob_lost(pick, true)
	net.credit(team, back)
	_last_leap[team] = now
	leaps[team] = int(leaps.get(team, 0)) + 1
	_last_note[team] = "pulled down a %s base to move forward" % ("cut-off" if pick == dark else "rear")
	if site.has("at") and net.balance(team) >= net.fob_price(team):
		_start_base(team, site.at)
	return true




func _place_facility(team: int, kind: int, p: CommanderPersonality, only: Fob = null) -> bool:
	var need: float = Facility.cost(kind)



	if kind != Facility.Kind.BARRACKS or net.facility_count(team, kind) > 0:
		need += p.reserve
	if net.balance(team) < need:
		return false
	var at: = _ring_site(team, kind, [only]) if only != null and sheds_forward\
	else _facility_site(team, kind)

	if only == null and economy != null:
		at = economy.sheds.site(team, kind, at)
	if at == Vector3.INF:
		return false
	var fac: = net.build_facility(at, team, kind)
	if fac == null:
		return false


	if game.get("_log") == true:
		var hb: Variant = (_hub.get(team, {}) as Dictionary).get("fob", null)
		print("[rts] %s shed %s staked at (%.0f,%.0f), %.2f forward, hub %s" % [
			Game.TEAM_NAME[team], Facility.KIND_NAME[kind], at.x, at.z, _hub_proj(team, at), 
			("(%.0f,%.0f)" % [(hb as Fob).global_position.x, (hb as Fob).global_position.z])
				if is_instance_valid(hb) else "-"])
	return true





func _staking(team: int, kind: int) -> bool:
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == kind\
		and not fac.built:
			return true
	return false


















static var first_squad_on: bool = not UserArgs.args.has("--oldfirstsquad")


func _first_squad_quick(team: int, shed) -> bool:
	if not first_squad_on or war == null or net == null or net.points == null or net.points.points.is_empty():
		return false
	if RtsConquest.of(game) != null or (shed != null and shed.queued() > 0):
		return false
	if int(war.points_held(team)[0]) > 0:
		return false
	return (SQUAD_CARDS.standing(game, team) as Dictionary).is_empty()




func _order_infantry(team: int, p: CommanderPersonality, urgent: bool, 
		hold: = -1.0, room: = 1 << 20) -> bool:
	var shed: = net.producer(team, Facility.Kind.BARRACKS)
	if shed == null or shed.queued() >= QUEUE_MAX:
		return false

	if MenCap.on():
		room = mini(room, MenCap.left(net, team))



	if SQUAD_CARDS.rts_on(game):
		var keep_s: float = 0.0 if urgent else (hold if hold >= 0.0 else p.reserve)
		var unit: int = SQUAD_CARDS.general_pick(self, team, brain.infantry_mix(team, p)
			if brain != null else p.infantry_mix, net.balance(team) - keep_s, 
			minf(net.men(team) if SupplyNet.manpower_enabled() else INF, float(room)), _first_squad_quick(team, shed))

		unit = GEN_STRATEGY.squad_pick(self, team, unit, urgent or _first_squad_quick(team, shed), 
			brain.infantry_mix(team, p) if brain != null else p.infantry_mix)
		if unit < 0 or not net.has_men(team, SupplyNet.men_for(Facility.Kind.BARRACKS, unit)):
			return false
		return net.train(team, Facility.Kind.BARRACKS, unit, 
			_unit_cost(Facility.Kind.BARRACKS, unit, team)) != null

	var kind: = _pick_weighted(team, brain.infantry_mix(team, p) if brain != null
		else p.infantry_mix, Facility.Kind.BARRACKS)
	if kind < 0:
		return false
	var cost: = _unit_cost(Facility.Kind.BARRACKS, kind, team)
	if cost <= 0.0:
		return false
	var keep: float = 0.0 if urgent else (hold if hold >= 0.0 else p.reserve)
	if net.balance(team) < cost + keep:
		return false
	return net.train(team, Facility.Kind.BARRACKS, kind, cost) != null






func _order_armour(team: int, p: CommanderPersonality, hold: = -1.0, 
		tank_first: = false, only_role: = -1) -> bool:
	var shed: = net.producer(team, Facility.Kind.FACTORY)


	var by_radar: = _by_radar(team)
	if (shed == null or shed.queued() >= QUEUE_MAX) and not by_radar:
		return false
	var want: = int(floor(float(_bases(team)) * HULLS_PER_BASE))
	var hold_v: float = hold if hold >= 0.0 else p.reserve



	var reach: bool = tank_in_reach(team, hold_v)


	var tanks_short: bool = tank_short(team) > 0 and reach\
	and _can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK)
	if _hulls(team) >= maxi(want, 0) and not tanks_short:
		return false



	if not net.has_force_room(team, RtsSettings.i().hull_cap_weight):
		return false
	var mix: Array = brain.armour_mix(team, p) if brain != null else p.armour_mix

	mix = ARMOUR_PUSH.line_mix(team, mix)
	if not reach and mix.size() > Vehicle.Kind.TANK:
		mix = mix.duplicate()
		mix[Vehicle.Kind.TANK] = 0.0

	var seats_wait: bool = mounted != null and mounted.full_up(team)
	if seats_wait:
		mix = mix.duplicate()
		for k in mix.size():
			if float(mix[k]) > 0.0 and mounted.carries(game.rts_hull_kind(k, team, 0, true) if game.has_method(&"rts_hull_kind") else k):
				mix[k] = 0.0
	var kind: = _pick_weighted(team, mix, Facility.Kind.FACTORY)

	if tank_first and reach and _can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK)\
	and _tanks(team) == 0:
		kind = Vehicle.Kind.TANK

	if tanks_short:
		kind = Vehicle.Kind.TANK


	if not reach and kind >= 0 and kind != Vehicle.Kind.APC and not seats_wait:
		var pk: int = game.rts_hull_kind(kind, team, 0, true)\
		if game.has_method(&"rts_hull_kind") else kind
		if net.balance(team) < _unit_cost(Facility.Kind.FACTORY, pk, team) + hold_v:
			kind = Vehicle.Kind.APC

	if only_role >= 0:
		kind = only_role
	if kind < 0:
		return false





	var of_role: = 0
	if kind < Vehicle.ROLE.size():
		for v: Vehicle in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.team == team\
			and Vehicle.ROLE[v.kind] == Vehicle.ROLE[kind]:
				of_role += 1

	if kind < Vehicle.ROLE.size() and Vehicle.ROLE[kind] == Vehicle.Kind.APC and game.has_method(&"carrier_turn"):
		of_role = game.carrier_turn(team)

	var ap_ifv: int = ARMOUR_PUSH.ifv_for(team, kind)
	kind = game.rts_hull_kind(kind, team, of_role, true)\
	if game.has_method(&"rts_hull_kind") else kind
	if ap_ifv >= 0:
		kind = ap_ifv
	if not _unit_allowed(team, Facility.Kind.FACTORY, kind):
		return false

	if not net.has_men(team, SupplyNet.men_for(Facility.Kind.FACTORY, kind)):
		return false
	var cost: = _unit_cost(Facility.Kind.FACTORY, kind, team)
	if cost <= 0.0:
		return false



	if Faction.calls_in(Game.faction_of(team), kind):
		if net.radar_of(team) == null:
			return _order_radar(team, hold if hold >= 0.0 else p.reserve)
		if net.tank_call_error(team, kind) != "":
			return false
		if net.balance(team) < cost + (hold if hold >= 0.0 else p.reserve):
			return false
		return net.call_tank(team, kind, cost)
	if shed == null or shed.queued() >= QUEUE_MAX:
		return false
	if net.balance(team) < cost + (hold if hold >= 0.0 else p.reserve):
		return false
	return net.train(team, Facility.Kind.FACTORY, kind, cost) != null






static var ai_radar: = not UserArgs.args.has("--noairadar")


func _order_radar(team: int, hold: float) -> bool:
	if not RadarTruck.enabled or not ai_radar:
		return false
	if brain != null and brain.burned(team, Vehicle.Kind.RADAR):
		return false
	if not Faction.has_radar(Game.faction_of(team)) or net.radar_of(team) != null:
		return false
	if _bases(team) < 1 or _men(team) < 4:
		return false
	var cost: = RtsSettings.cost(CommandLayer.Tool.RADAR)
	if net.balance(team) < cost + maxf(hold, 0.0):
		return false
	var at: = _radar_site(team)
	if at == Vector3.INF:
		return false
	return net.call_radar(at, team) != null





func _radar_site(team: int) -> Vector3:
	var home: Fob = net.truck_base(team)
	if home == null:
		for f: Fob in net.fobs:
			if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
				home = f
				break
	if home == null:
		return Vector3.INF
	var fwd: = _forward_bearing(team)
	var best: = Vector3.INF
	var best_score: = - INF
	for ring in [22.0, 28.0, 34.0]:
		for i in 12:
			var a: = TAU * float(i) / 12.0
			var dir: = Vector3(cos(a), 0.0, sin(a))
			var at: Vector3 = home.global_position + dir * ring
			if net.radar_error(team, at) != "":
				continue

			var score: float = - dir.dot(fwd) * 10.0 - float(ring) * 0.1
			if score > best_score:
				best_score = score
				best = at
		if best != Vector3.INF:
			break
	return best







static var ai_ammo: = not UserArgs.args.has("--noaiammo")


func _order_ammo_truck(team: int) -> bool:
	if not AmmoTruck.enabled or not ai_ammo:
		return false
	if _bases(team) < 1 or _men(team) < 8:
		return false


	if brain != null and brain.burned(team, Vehicle.Kind.AMMO):
		return false




	var far_fort: = _fortified_far(team)
	if (_bases(team) < 2 and far_fort == Vector3.INF)\
	or _men(team) < RtsWar._core(general(team))\
	or (net.facility_count(team, Facility.Kind.FACTORY) == 0
			and not (_by_radar(team) and net.radar_of(team) != null)):
		return false
	var cost: = RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK)
	if net.balance(team) < cost + general(team).reserve:
		return false




	var thrifty: bool = brain != null
	if thrifty:


		var have_trucks: int = net.ammo_trucks(team).size()
		for f2: Fob in net.fobs:
			if is_instance_valid(f2) and f2.team == team and f2.training_ammo_truck():
				have_trucks += 1


		var cap_trucks: int = maxi(1, _bases(team) / 2)\
		+ (1 if far_fort != Vector3.INF else 0)





		if RtsBrain.ammo_brain_on and ammo_short(team, general(team)):
			cap_trucks = mini(cap_trucks + 1, maxi(_bases(team), 1))
		if have_trucks >= cap_trucks:
			return false





		if RtsBrain.ammo_brain_on and war != null and not war._infantry_ok(team, 
				SupplyNet.men_for_tool(CommandLayer.Tool.AMMO_TRUCK)):
			return false
		for e in opponent(team).lorries_lost:
			if _now() - float(e. when ) <= TRUCK_LOSS_WAIT:
				return false
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if net.ammo_truck_error(team, f) != "":
			continue
		if thrifty and road_hot(team, f):
			continue
		return net.buy_ammo_truck(team, f) != null
	return false




func thin_bases(team: int, p: CommanderPersonality) -> Array:
	var thin: = 0
	var built: = 0
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		built += 1
		if f.ammo_fraction() < p.thin_ammo:
			thin += 1
	return [thin, built]



func bases_dry(team: int, p: CommanderPersonality) -> bool:
	var tb: = thin_bases(team, p)
	return int(tb[1]) > 0 and int(tb[0]) == int(tb[1])




func ammo_short(team: int, p: CommanderPersonality) -> bool:
	var thin: = false
	var spare: = false
	var load: float = RtsSettings.i().ammo_truck_stock + 2.0
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if f.ammo_fraction() < p.thin_ammo:
			thin = true
		elif f.ammo >= load:
			spare = true
	return thin and spare















func _place_ammo_trucks(team: int) -> void :
	var trucks: Array = net.ammo_trucks(team)
	if trucks.is_empty():
		return
	var bearing: = _forward_bearing(team)
	var half: float = game.arena.half - 12.0




	var far: = _fortified_far(team)
	var fort_v: Vehicle = null
	if far == Vector3.INF:
		_fort_truck.erase(team)
	else:
		var behind: = _fort_spot(far, bearing)
		fort_v = _fort_truck_of(team, trucks, far) if behind != Vector3.INF else null
		if fort_v != null and not _truck_away(fort_v.ammo):
			if fort_v.ammo.spot == Vector3.INF or fort_v.ammo.spot.distance_to(behind) > 20.0:
				fort_v.ammo.deploy_at(behind)
	var fore: = Vector3.INF
	var best: = - INF
	var support_on: bool = mounted != null and not UserArgs.args.has("--oldsupportpost")
	for sq in _my_squads(team):
		var c: Vector3 = sq.centre()
		if far != Vector3.INF and c.distance_to(far) < FORT_ARMY:
			continue

		if support_on and mounted.holds_squad(sq):
			continue
		var along: = c.dot(bearing)
		if along > best:
			best = along
			fore = c
	if fore == Vector3.INF and not support_on:
		return





	if support_on:
		var fwd: = Vector3.INF
		if fore != Vector3.INF:
			fwd = fore - bearing * 30.0
			fwd = Vector3(clampf(fwd.x, - half, half), 0.0, clampf(fwd.z, - half, half))
		var fwd_ok: bool = fwd != Vector3.INF and mounted.support_safe(team, fwd, 130.0)
		var k: = 0
		for v in trucks:
			if v == fort_v:
				continue
			var a0: AmmoTruck = (v as Vehicle).ammo

			if a0 == null or a0.state == AmmoTruck.State.TO_BASE or a0.state == AmmoTruck.State.LOADING:
				continue
			if fwd_ok:
				if a0.spot == Vector3.INF or a0.spot.distance_to(fwd) > 60.0:
					a0.deploy_at(fwd)
				continue
			if a0.spot != Vector3.INF and mounted.support_safe(team, a0.spot, 80.0):
				continue
			var spot: Vector3 = mounted.support_spot(team, k)
			k += 1

			var j: = 0
			while j < trucks.size():
				var w: AmmoTruck = (trucks[j] as Vehicle).ammo
				if trucks[j] != v and w != null and w.spot != Vector3.INF and w.spot.distance_to(spot) < 9.0\
				and k < trucks.size() + 4:
					spot = mounted.support_spot(team, k)
					k += 1
					j = 0
					continue
				j += 1
			if a0.spot == Vector3.INF or a0.spot.distance_to(spot) > 20.0:
				a0.deploy_at(spot)
		return
	var want: = fore - bearing * 30.0
	want = Vector3(clampf(want.x, - half, half), 0.0, clampf(want.z, - half, half))
	for v in trucks:
		if v == fort_v:
			continue
		var a: AmmoTruck = (v as Vehicle).ammo
		if a == null or _truck_away(a):
			continue
		if a.spot == Vector3.INF or a.spot.distance_to(want) > 60.0:
			a.deploy_at(want)





const HINDS_PER_SIDE: = 2









func pad_aircraft(team: int) -> int:
	if air == null or not air.separate_lift(team):
		return Vehicle.Kind.HIND
	if air.gunships(team) > 0 and air.lifters(team) == 0 and general(team).plan_air >= 1.0:
		return air.lift_unit(team)
	return Vehicle.Kind.HIND






func _specialist_want(team: int, p: CommanderPersonality) -> Dictionary:



	var aa: = _air_defence_want(team)
	if not aa.is_empty():
		return aa






	if _bases(team) < GROUND_FIRST_BASES:
		return {}




	if MedicTent.enabled() and _can_produce(team, Facility.Kind.MEDIC_TENT, 
			SoldierClass.Kind.MEDEVAC):
		return {"trainer": Facility.Kind.MEDIC_TENT, "unit": SoldierClass.Kind.MEDEVAC, 
			"cost": _unit_cost(Facility.Kind.MEDIC_TENT, SoldierClass.Kind.MEDEVAC, team)}





	var eng_want: = _engineer_want(team)
	if eng_want > 0 and _class_count(team, SoldierClass.Kind.ENGINEER) < eng_want\
	and _can_produce(team, Facility.Kind.BARRACKS, SoldierClass.Kind.ENGINEER):
		return {"trainer": Facility.Kind.BARRACKS, "unit": SoldierClass.Kind.ENGINEER, 
			"cost": _unit_cost(Facility.Kind.BARRACKS, SoldierClass.Kind.ENGINEER, team)}
	if p.wants_drones > 0 and _men(team) >= MEN_FLOOR\
	and _class_count(team, SoldierClass.Kind.DRONE) < p.wants_drones\
	and _can_produce(team, Facility.Kind.BARRACKS, SoldierClass.Kind.DRONE):
		return {"trainer": Facility.Kind.BARRACKS, "unit": SoldierClass.Kind.DRONE, 
			"cost": _unit_cost(Facility.Kind.BARRACKS, SoldierClass.Kind.DRONE, team)}






	if p.wants_mortars > 0 and _men(team) >= MEN_FLOOR\
	and _class_count(team, SoldierClass.Kind.MORTAR) < p.wants_mortars\
	and _can_produce(team, Facility.Kind.BARRACKS, 
				SoldierClass.Kind.MORTAR):
		return {"trainer": Facility.Kind.BARRACKS, 
			"unit": SoldierClass.Kind.MORTAR, 
			"cost": _unit_cost(Facility.Kind.BARRACKS, SoldierClass.Kind.MORTAR, team)}





	if p.wants_grads > 0 and _bases(team) >= EXP_V2.grad_bases(team)\
	and _batteries(team) < p.wants_grads and ARMOUR_PUSH.battery_ok(self, team)\
	and _can_produce(team, Facility.Kind.FACTORY, battery_unit(team)):
		return {"trainer": Facility.Kind.FACTORY, "unit": battery_unit(team), 
			"cost": _unit_cost(Facility.Kind.FACTORY, battery_unit(team), team)}














	var air_unit: = pad_aircraft(team)
	if _aircraft(team) < HINDS_PER_SIDE and not net.hinds_over_pads(team)\
	and _can_produce(team, Facility.Kind.HELIPAD, air_unit):
		return {"trainer": Facility.Kind.HELIPAD, "unit": air_unit, 
			"cost": _unit_cost(Facility.Kind.HELIPAD, air_unit, team)}




	if air != null and air.strike_buy_wanted(team)\
	and _can_produce(team, Facility.Kind.HELIPAD, SupplyNet.AIRSTRIKE_UNIT):
		return {"trainer": Facility.Kind.HELIPAD, "unit": SupplyNet.AIRSTRIKE_UNIT, 
			"cost": _unit_cost(Facility.Kind.HELIPAD, SupplyNet.AIRSTRIKE_UNIT, team)}



	var nuke_at: = int(CommandLayer.TOOL_TRAINER[CommandLayer.Tool.NUKE])
	if nuke_ai != null and nuke_ai.buy_wanted(team)\
	and _can_produce(team, nuke_at, SupplyNet.NUKE_UNIT):
		return {"trainer": nuke_at, "unit": SupplyNet.NUKE_UNIT, 
			"cost": _unit_cost(nuke_at, SupplyNet.NUKE_UNIT, team)}
	return {}






const ENGINEERS_MAX: = 3


func _engineer_want(team: int) -> int:
	if not SoldierBrain.hull_errands_on or not Vehicle.hit_zones_on:
		return 0
	var hulls: = 0
	var broken: = 0
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead or v.is_logistics()\
		or v.heli != null:
			continue
		hulls += 1
		if v.gear_damaged():
			broken += 1
	if hulls == 0:
		return 0
	return clampi(maxi(int(ceil(float(hulls) / 3.0)), 1 if broken > 0 else 0), 0, ENGINEERS_MAX)
















func _aircraft(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.dead\
		and v.heli != null:
			n += 1
	for f: Facility in net.facilities:
		if is_instance_valid(f) and f.team == team\
		and f.kind == Facility.Kind.HELIPAD:
			n += f.queued()
	return n







func _can_produce(team: int, trainer: int, unit: int) -> bool:

	unit = SQUAD_CARDS.unit_for(game, trainer, unit)



	if trainer == Facility.Kind.BARRACKS and unit == SoldierClass.Kind.DRONE\
	and game != null:
		var c = game.get("cfg")
		if c != null and not bool(c.get("drones")):
			return false


	if trainer == Facility.Kind.FACTORY and Faction.calls_in(Game.faction_of(team), unit):
		return net.tank_call_error(team, unit) in ["", "NOT ENOUGH SUPPLY"]\
		and _unit_allowed(team, trainer, unit)
	var shed: = net.producer(team, trainer)
	if shed == null or shed.queued() >= QUEUE_MAX:
		return false
	return _unit_allowed(team, trainer, unit)





func bridge_tanks(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team\
		and v.kind == Vehicle.Kind.BRIDGE:
			n += 1
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			n += fac.queue.count(Vehicle.Kind.BRIDGE)
	for c: Dictionary in net._calls.get(team, []):
		if int(c.get("kind", -1)) == Vehicle.Kind.BRIDGE:
			n += 1
	return n














const DOCKS_PER_THINK: = 6
const DOCKS_REMAKE: = 30.0
const DOCKS_RETRY: = 20.0
var _docks_scan: = {}


func _docks_site(team: int) -> Vector3:
	var arena = game.get("arena")
	if arena == null or arena.water == null or arena.water.rivers.is_empty():
		return Vector3.INF
	var now: = _now()
	var sc: Dictionary = _docks_scan.get(team, {})
	if now < float(sc.get("wait", - INF)):
		return Vector3.INF
	if sc.is_empty() or not sc.has("spots") or now - float(sc.get("t", - INF)) > DOCKS_REMAKE:
		sc = {"spots": _docks_spots(team, arena), "k": 0, "t": now}
		_docks_scan[team] = sc
	var spots: Array = sc.spots
	var k: int = sc.k
	var stop: = mini(k + DOCKS_PER_THINK, spots.size())
	while k < stop:
		var at: Vector3 = spots[k][1]
		k += 1
		if DocksVisual.placement_error(game, at, team) == "":
			_docks_scan.erase(team)
			return at
	sc.k = k
	if k >= spots.size():
		_docks_scan[team] = {"wait": now + DOCKS_RETRY}
	return Vector3.INF




func _docks_spots(team: int, arena) -> Array:
	var spots: Array = []
	var lim: float = arena.half - 12.0
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0\
		or not net.is_live(f):
			continue
		var home: = Vector2(f.global_position.x, f.global_position.z)
		for r: WaterNet.River in arena.water.rivers:
			var n: = mini(r.pts.size(), mini(r.dir.size(), r.hw.size()))
			for i in range(4, n - 4, 2):
				var c: Vector2 = r.pts[i]


				if c.distance_to(home) > DocksVisual.NEAR_BASE + 30.0:
					continue
				var acr: Vector2 = r.dir[i].orthogonal().normalized()
				if acr.dot(home - c) < 0.0:
					acr = - acr
				for up: float in [9.0, 13.0, 17.0]:
					var p2: Vector2 = c + acr * (float(r.hw[i]) + up)
					if absf(p2.x) > lim or absf(p2.y) > lim:
						continue
					spots.append([p2.distance_to(home), Vector3(p2.x, 0.0, p2.y)])
	spots.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	return spots







static var aa_wait_on: bool = not UserArgs.args.has("--oldaarebuy")
const AA_REBUY_WAIT: = 90.0

var _aa_alive: = {}
var _aa_lost_t: = {}
const AIR_DEFENCE_MAX: = 3







func _air_defence_want(team: int) -> Dictionary:
	var seen: = _air_seen(team)
	if seen <= 0:

		return RTS_CARDS.pad_want(self, team)
	var want: = mini(seen + 1, AIR_DEFENCE_MAX)
	var f: = Game.faction_of(team)


	if Faction.MANPADS[clampi(f, 0, Faction.MANPADS.size() - 1)]:
		if _class_count(team, SoldierClass.Kind.MANPADS) < want + 1\
		and _can_produce(team, Facility.Kind.BARRACKS, SoldierClass.Kind.MANPADS):
			return {"trainer": Facility.Kind.BARRACKS, "unit": SoldierClass.Kind.MANPADS, 
				"cost": _unit_cost(Facility.Kind.BARRACKS, SoldierClass.Kind.MANPADS, team)}
	if not Faction.fields(f, Vehicle.Kind.SAM):
		return {}
	var have: = 0
	var ids: = {}
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == Vehicle.Kind.SAM:
			have += 1
			ids[v.get_instance_id()] = true

	if aa_wait_on:
		for id in (_aa_alive.get(team, {}) as Dictionary):
			if not ids.has(id):
				_aa_lost_t[team] = _now()
		_aa_alive[team] = ids
		if _now() - float(_aa_lost_t.get(team, - INF)) < AA_REBUY_WAIT:
			return {}
	if have < want and _can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.SAM):
		return {"trainer": Facility.Kind.FACTORY, "unit": Vehicle.Kind.SAM, 
			"cost": _unit_cost(Facility.Kind.FACTORY, Vehicle.Kind.SAM, team)}
	return {}








func _air_seen(team: int) -> int:
	var seen: = 0
	for e: Dictionary in _pic(team).hulls.values():
		if not bool(e.get("heli", false)):
			continue
		var v = e.get("v")
		if v is Vehicle and is_instance_valid(v) and not (v as Vehicle).dead:
			seen += 1
	if strike_threat(team):
		seen += 1
	if aa_tag_on and seen <= 0 and opponents.has(team) and opponents[team].has("AIR"):
		seen = 1


	if seen <= 0 and book != null and book.lesson_due(team, "air", RTS_BOOK.AIR_LEAD):
		seen = 1
	return seen



func _order_unit(team: int, trainer: int, unit: int, hold: float) -> bool:

	unit = SQUAD_CARDS.unit_for(game, trainer, unit)
	if not _can_produce(team, trainer, unit):
		return false
	var cost: = _unit_cost(trainer, unit, team)
	if cost <= 0.0 or net.balance(team) < cost + maxf(hold, 0.0):
		return false
	if not net.has_men(team, SupplyNet.men_for(trainer, unit)):
		return false

	if trainer == Facility.Kind.FACTORY and Faction.calls_in(Game.faction_of(team), unit):
		return net.call_tank(team, unit, cost)
	return net.train(team, trainer, unit, cost) != null



func _class_count(team: int, kind: int) -> int:
	var n: = 0
	for s in game.soldiers:
		if s.team == team and not s.dead and s.cls.kind == kind:
			n += 1
	return n











func _pick_weighted(team: int, weights: Array, trainer: int) -> int:
	var total: = 0.0
	for i in weights.size():
		if weights[i] > 0.0 and _unit_allowed(team, trainer, i):
			total += weights[i]
	if total <= 0.0:
		return -1
	var have: = _standing(team, trainer)
	var n: = 0.0
	for k in have:
		n += float(have[k])
	var gaps: Array = []
	for i in weights.size():
		if weights[i] <= 0.0 or not _unit_allowed(team, trainer, i):
			continue
		var share: float = weights[i] / total
		gaps.append([share * (n + 1.0) - float(have.get(i, 0)), i])
	if gaps.is_empty():
		return -1
	gaps.sort_custom( func(a, b) -> bool: return float(a[0]) > float(b[0]))




	if pick_draw_on and brain != null and gaps.size() >= 2\
	and float(gaps[1][0]) >= float(gaps[0][0]) - PICK_CLOSE:
		var close: Array = []
		var tw: = 0.0
		for e in gaps:
			if float(e[0]) < float(gaps[0][0]) - PICK_CLOSE:
				break
			var w: float = exp((float(e[0]) - float(gaps[0][0])) * 2.0)
			close.append([w, int(e[1])])
			tw += w
		var r: float = brain._rand(team).randf() * tw
		for e in close:
			r -= float(e[0])
			if r <= 0.0:
				return int(e[1])
		return int(close[close.size() - 1][1])
	return int(gaps[0][1])




func _unit_allowed(team: int, trainer: int, unit: int) -> bool:
	var t: = _unit_tool(trainer, unit)
	if t < 0:
		return false

	if preload("res://scripts/modes/infantry_mode.gd").is_out(t):
		return false




	if SQUAD_CARDS.is_card(t) and SQUAD_CARDS.hides(t, game, team):
		return false


	if brain != null and (trainer == Facility.Kind.FACTORY or trainer == Facility.Kind.HELIPAD)\
	and brain.burned(team, unit):
		return false





	if brain != null and trainer == Facility.Kind.HELIPAD\
	and SupplyNet.aircraft_unit(unit)\
	and (brain.intel.believed(team, [RtsEstimator.Role.AA_HULL]) >= 0.5
			or brain.intel.believed(team, [RtsEstimator.Role.AA_MAN]) >= 2.0):
		return false




	if CommandLayer.TOOL_TECH[t] and not net.tech_open(team)\
	and not (trainer == Facility.Kind.FACTORY
			and Faction.calls_in(Game.faction_of(team), unit)):
		return false




	if trainer == Facility.Kind.FACTORY and unit >= 0 and unit < Vehicle.ROLE.size():
		var f: = Game.faction_of(team)
		if not Faction.fields(f, unit) and not Faction.fields_role(f, Vehicle.ROLE[unit]):
			return false


	if trainer == Facility.Kind.FACTORY and unit == SupplyNet.MECH_UNIT:
		if not SupplyNet.MECH_SQUAD.fields(team):
			return false
		if brain != null and brain.burned(team, Vehicle.Kind.APC):
			return false
	if trainer == Facility.Kind.HELIPAD and unit == Vehicle.Kind.HIND\
	and not Faction.fields_role(Game.faction_of(team), Vehicle.Kind.HIND):
		return false

	if trainer == Facility.Kind.HELIPAD and unit == Vehicle.Kind.BLACKHAWK\
	and not Faction.fields(Game.faction_of(team), Vehicle.Kind.BLACKHAWK):
		return false


	if trainer == Facility.Kind.BARRACKS and unit == SoldierClass.Kind.MEDIC\
	and MedicTent.medics_tent_only():
		return false

	if trainer == Facility.Kind.FACTORY and (unit == Vehicle.Kind.GRAD or unit == Vehicle.Kind.ARTILLERY
			or unit == Vehicle.Kind.BM13):
		var p: = general(team)
		if _batteries(team) >= p.wants_grads:
			return false
	return true



func _standing(team: int, trainer: int) -> Dictionary:
	var out: = {}
	if trainer == Facility.Kind.BARRACKS:
		for s in game.soldiers:
			if s.team != team or s.dead:
				continue
			out[s.cls.kind] = int(out.get(s.cls.kind, 0)) + 1
	else:




		for v: Vehicle in game.vehicles:
			if not is_instance_valid(v) or v.dead or v.team != team\
			or v.is_logistics():
				continue
			var role: int = Vehicle.ROLE[v.kind]
			out[role] = int(out.get(role, 0)) + 1
	return out









func _unit_tool(trainer: int, unit: int) -> int:
	for t in CommandLayer.TOOL_TRAINER.size():
		if CommandLayer.TOOL_TRAINER[t] == trainer and CommandLayer.TOOL_UNIT[t] == unit:
			return t
	return -1







func _unit_cost(trainer: int, unit: int, team: = -1) -> float:
	var t: = _unit_tool(trainer, unit)
	if t < 0:
		return 0.0
	if team >= 0 and net != null:
		return net.unit_price(team, t)
	return RtsSettings.cost(t)










func _best_site(team: int, picture: Array, p: CommanderPersonality, 
		choosy: = true, bridge: Array = [], ignore_cap: = false) -> Dictionary:
	var half: float = game.arena.half - 12.0


	var step: = maxf(SITE_STEP, half * 2.0 / (sqrt(float(SITE_POINTS_MAX)) - 1.0))
	var reach: = net.relink_reach()
	var home: = _gate_of(team)
	var away: = _enemy_ground(team)
	var cands: Array = []

	var spacing: = net.min_spacing()






















	var opening: = not _owns_base(team)
	var floor_d: = 0.0 if opening else spacing





	var front: Dictionary = front_line(team) if choosy and not opening else {}




	var pre: = _site_pre(team)


	if choosy and not opening:
		var plan_now: Dictionary = FRONT_PLAN.scan(self, team)
		if not plan_now.is_empty():
			pre["plan"] = plan_now
			front = {}
		else:
			pre["rim"] = FRONT_PLAN.rim_pack(self, team)
	var x: = - half
	while x <= half:
		var z: = - half
		while z <= half:
			var at: = Vector3(x, 0.0, z)


















			if _spaced_ok(at, team, spacing) and _road_ok(at)\
			and _bridges(at, bridge, reach) and not _avoided(team, at)\
			and _site_seen_ok(team, at, pre) and FRONT_PLAN.legal(pre.get("plan", pre.get("rim", {})), at):
				cands.append({"at": at, 
					"score": _site_score(team, at, picture, home, away, p, 
						floor_d, opening, front, pre)})
			z += step
		x += step

	cands.sort_custom( func(a, b): return a.score > b.score)
	_last_sites[team] = cands.size()
	_last_best[team] = cands[0].score if not cands.is_empty() else -99.0
	_last_why[team] = "no candidate cleared spacing" if cands.is_empty() else ""
	var tried: = 0
	var ok: Array = []
	for c in cands:
		if tried >= SITE_SHORTLIST:
			break
		if choosy and c.score < p.expand_threshold:
			_last_why[team] = "best %.2f under threshold" % c.score
			break




		if not ok.is_empty() and float(c.score) < float((ok[0] as Dictionary).score) - SITE_CLOSE:
			break
		tried += 1
		var err: String = net.placement_error(c.at, team, false, ignore_cap)
		if err == "":
			if not pick_draw_on or brain == null or not choosy or opening:
				return c
			ok.append(c)
			if ok.size() >= 3:
				break
			continue
		_last_why[team] = err
	if not ok.is_empty():
		return ok[brain._rand(team).randi_range(0, ok.size() - 1)]
	return {}











func _site_seen_ok(team: int, at: Vector3, pre: Dictionary) -> bool:
	if not site_seen_on or not pictures.has(team) or not pre.has("links"):
		return true
	var links: PackedVector3Array = pre.links
	if links.is_empty():
		return true
	if _pic(team).explored_at(at):
		return true
	var reach: float = maxf(SITE_SEEN_R, net.min_spacing() + 50.0)
	for b: Vector3 in links:
		if b.distance_to(at) <= reach:
			return true
	return false




static func _bridges(at: Vector3, bridge: Array, reach: float) -> bool:
	if bridge.is_empty():
		return true
	for b in bridge:
		if is_instance_valid(b) and (b as Node3D).global_position.distance_to(at) <= reach:
			return true
	return false









func _spaced_ok(at: Vector3, team: int, spacing: float) -> bool:
	for f: Fob in net.fobs:
		if not is_instance_valid(f):
			continue


		if f.team != team and not f.built:
			continue

		if at.distance_to(f.global_position) < (spacing if f.team == team else net.enemy_spacing()):
			return false


























	if _owns_base(team):
		var gate: = _gate_of(team)
		return at.distance_to(gate) >= spacing
	return true






func _road_ok(at: Vector3) -> bool:
	return net.off_supply_road(at, SupplyNet.ROAD_CLEAR + Fob.PAD * 0.5)

































































const OPENING_LABOUR: = 2.6
const OPENING_FORWARD: = 0.35




func _site_score(team: int, at: Vector3, picture: Array, home: Vector3, 
		away: Vector3, p: CommanderPersonality, spacing: = 0.0, 
		opening: = false, front: = {}, pre: = {}) -> float:
	var half: float = maxf(game.arena.half, 1.0)





	var reach: float = maxf(half - spacing, 1.0)
	var score: = net.area_value(at) * p.w_value



	var forward: = (home.distance_to(at) - away.distance_to(at)) / (half * 2.0)


	if front.has("anchor"):
		var anchor: Vector3 = front.anchor
		forward = minf(forward, 
			(home.distance_to(anchor) - away.distance_to(anchor)) / (half * 2.0))

	if pre.has("plan"):
		var band: Vector3 = FRONT_PLAN.band_point(pre.plan, at)
		forward = minf(forward, (home.distance_to(band) - away.distance_to(band)) / (half * 2.0))
	score += forward * p.w_forward * (OPENING_FORWARD if opening else 1.0)
	if front.has("anchor"):
		score += _line_score(at, front, maxf(spacing, 1.0))

	if pre.has("plan"):
		score += FRONT_PLAN.site_term(pre.plan, at)
	elif pre.has("rim"):
		score += FRONT_PLAN.rim_term(pre.rim, at)

	score -= threat_at(picture, at, 40.0) * p.w_threat


	if GEN_STRATEGY.on and p.w_haul > 0.0 and team < net.gates.size() and net.gates[team] != Vector3.INF:
		score += (SupplyNet.haul_k_at((net.gates[team] as Vector3).distance_to(at) * 1.15) - 1.0) * p.w_haul






	if game.arena != null and game.arena.field != null:
		var road: float = game.arena.field.distance_at(at)
		score -= clampf(1.0 - road / 17.0, 0.0, 1.0) * p.w_road



	var link: = home.distance_to(at)
	if pre.has("links"):
		for b: Vector3 in (pre.links as PackedVector3Array):
			link = minf(link, b.distance_to(at))
	else:
		for f: Fob in net.fobs:
			if is_instance_valid(f) and f.team == team and f.built:
				link = minf(link, f.global_position.distance_to(at))
	score -= (maxf(link - spacing, 0.0) / reach) * p.w_chain











	var walk: = half
	if pre.has("centres"):
		for c: Vector3 in (pre.centres as PackedVector3Array):
			walk = minf(walk, c.distance_to(at))
	else:
		for sq in _my_squads(team):
			walk = minf(walk, (sq.centre() as Vector3).distance_to(at))
	score -= (maxf(walk - spacing, 0.0) / reach) * p.w_labour\
	* (OPENING_LABOUR if opening else 1.0)
	return score





func _site_pre(team: int) -> Dictionary:
	var centres: = PackedVector3Array()
	for sq in _my_squads(team):
		centres.append(sq.centre() as Vector3)
	var links: = PackedVector3Array()
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built:
			links.append(f.global_position)
	return {"centres": centres, "links": links}







func _facility_site(team: int, kind: int) -> Vector3:
	return _shed_site(team, kind)










func _shed_site(team: int, kind: int) -> Vector3:
	var away: = _enemy_ground(team)
	var bases: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and net.is_live(f):
			bases.append(f)


	if kind == Facility.Kind.SILO:
		bases.sort_custom( func(a, b) -> bool:
			return (a as Fob).global_position.distance_to(away)\
			> (b as Fob).global_position.distance_to(away))
		return _ring_site(team, kind, bases)
	if sheds_forward:
		return _ring_site(team, kind, _hub_order(team, kind, bases))





	var hub: = {}
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.built\
		and fac.kind == Facility.Kind.BARRACKS and fac.host != null:
			hub[fac.host] = true
	bases.sort_custom( func(a, b) -> bool:
		var ha: bool = hub.has(a)
		var hb: bool = hub.has(b)
		if ha != hb:
			return ha
		return (a as Fob).global_position.distance_to(away)\
		> (b as Fob).global_position.distance_to(away))
	return _ring_site(team, kind, bases)





func _ring_site(team: int, kind: int, bases: Array, keep_off: = 0.0) -> Vector3:
	var away: = _enemy_ground(team)
	var r0: float = Fob.PAD * 0.5 + Facility.PAD[kind] * 0.5 + 4.0
	var r1: float = Facility.NEAR_BASE - 3.0
	for f: Fob in bases:
		var home: Vector3 = f.global_position
		var fwd: = away - home
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length_squared() > 1.0 else Vector3.ZERO




		var spots: Array = []
		var r: = r0
		var ring: = 0
		while r <= r1:
			for i in 24:
				var a: = TAU * (float(i) + (0.5 if ring % 2 == 1 else 0.0)) / 24.0
				var dir: = Vector3(cos(a), 0.0, sin(a))
				spots.append([ - dir.dot(fwd) - (r - r0) / maxf(r1 - r0, 1.0) * 0.6, 
					home + dir * r])
			r += 4.0
			ring += 1
		spots.sort_custom( func(x, y) -> bool: return float(x[0]) > float(y[0]))
		for sp in spots:
			if keep_off > 0.0 and RTS_SHED.theirs_near(self, team, sp[1], keep_off):
				continue
			if Facility.placement_error(game, sp[1], team, kind) == "":
				return sp[1]
	return Vector3.INF







static func forward_kind(kind: int) -> bool:
	return kind == Facility.Kind.BARRACKS or kind == Facility.Kind.MEDIC_TENT\
	or kind == Facility.Kind.FACTORY






const HUB_HOLD: = 30.0
const HUB_QUIET: = 75.0
const HUB_EVERY: = 3.0











const HUB_MEN_R: = 70.0
const HUB_MEN_ON: = 2.0
const HUB_FIRE_ON: = 0.6
const HUB_DANGER_ON: = 1.5
const HUB_HULL_R: = 140.0




const HUB_THEIRS_R: = 150.0



var _hub: = {}
var _hub_rival: = {}
var _hub_asked: = {}
var _fought: = {}






func _hub_order(team: int, kind: int, bases: Array) -> Array:
	var fwd: = forward_kind(kind) and RtsSettings.i().ai_forward_sheds > 0.0
	var hub: Fob = forward_hub(team) if fwd else null
	if hub != null and ( not bases.has(hub) or base_contested(team, hub)):
		hub = null
	var safe: Array = []
	var hot: Array = []
	for f: Fob in bases:
		if f == hub:
			continue
		if base_contested(team, f):
			hot.append(f)
		else:
			safe.append(f)
	safe.sort_custom( func(a, b) -> bool:
		var pa: = _hub_proj(team, (a as Fob).global_position)
		var pb: = _hub_proj(team, (b as Fob).global_position)
		return pa > pb if fwd else pa < pb)
	hot.sort_custom( func(a, b) -> bool:
		return _hub_proj(team, (a as Fob).global_position)\
		< _hub_proj(team, (b as Fob).global_position))
	var out: Array = []
	if hub != null:
		out.append(hub)
	out.append_array(safe)


	if kind != Facility.Kind.MEDIC_TENT:
		out.append_array(hot)
	return out





func _hub_proj(team: int, at: Vector3) -> float:
	var g: = _gate_of(team)
	var run: = _enemy_ground(team) - g
	run.y = 0.0
	var l: = run.length()
	if l < 1.0:
		return 0.0
	var d: = at - g
	d.y = 0.0
	return d.dot(run / l) / l








func forward_hub(team: int) -> Fob:
	var now: = _now()
	var asked: Dictionary = _hub_asked.get(team, {})
	if not asked.is_empty() and now - float(asked.t) < HUB_EVERY:
		var was: Variant = asked.fob
		if was == null:
			return null
		if is_instance_valid(was) and (was as Fob).team == team and (was as Fob).built\
		and (was as Fob).hp > 0.0 and net.is_live(was as Fob):
			return was as Fob

	if not asked.is_empty() and now - float(asked.t) > HUB_HOLD:
		_hub_rival.erase(team)
	var hub: = _forward_hub(team, now)
	_hub_asked[team] = {"t": now, "fob": hub}
	return hub


func _forward_hub(team: int, now: float) -> Fob:
	var lo: = INF
	var hi: = - INF
	var safe: Array = []
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0\
		or not net.is_live(f):
			continue
		var pr: = _hub_proj(team, f.global_position)
		lo = minf(lo, pr)
		if base_contested(team, f):
			continue
		hi = maxf(hi, pr)
		safe.append(f)
	if safe.is_empty():
		_hub.erase(team)
		_hub_rival.erase(team)
		return null
	var target: = lerpf(lo, hi, clampf(RtsSettings.i().ai_forward_sheds, 0.0, 1.0))
	var best: Fob = null
	var best_d: = INF
	for f: Fob in safe:
		var pr: = _hub_proj(team, f.global_position)
		var d: = absf(pr - target)
		if best == null or d < best_d - 0.001\
		or (d <= best_d + 0.001 and pr > _hub_proj(team, best.global_position)):
			best_d = d
			best = f
	var held: Variant = (_hub.get(team, {}) as Dictionary).get("fob", null)
	var cur: Fob = held as Fob if is_instance_valid(held) else null
	if cur == null or not safe.has(cur):
		_hub[team] = {"fob": best, "since": now}
		_hub_rival.erase(team)
		return best
	if best == cur:
		_hub_rival.erase(team)
		return cur
	var rv: Dictionary = _hub_rival.get(team, {})
	var rf: Variant = rv.get("fob", null)
	if not is_instance_valid(rf) or rf != best:
		_hub_rival[team] = {"fob": best, "since": now}
		return cur
	if now - float(rv.since) < HUB_HOLD:
		return cur
	_hub[team] = {"fob": best, "since": now}
	_hub_rival.erase(team)
	return best






func base_contested(team: int, f: Fob) -> bool:
	var id: = f.get_instance_id()
	var now: = _now()
	if ops != null and ops._being_taken(team) == f:
		_fought[id] = now
		return true
	var care: = maxf(RtsSettings.i().ai_shed_safe, 0.0)
	if care <= 0.0:
		return false
	var at: = f.global_position
	var pic: = _pic(team)
	var hot: = false
	if ops != null:
		var h: Dictionary = ops._hits.get(team, {})
		if not h.is_empty() and h.get("fob") == f\
		and now - float(h. when ) < RtsOps.HIT_LIFE:
			hot = true
	if not hot and pic != null:
		if pic.threat_at(at, HUB_MEN_R) >= HUB_MEN_ON / care:
			hot = true
		else:
			for hv: Dictionary in pic.hull_list():


				var k: int = int(hv.get("kind", -1))
				if k in [Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, Vehicle.Kind.RADAR, 
						Vehicle.Kind.SAM, Vehicle.Kind.BRIDGE, Vehicle.Kind.EXCAVATOR]:
					continue
				if (hv.at as Vector3).distance_to(at) <= HUB_HULL_R * care:
					hot = true
					break
	if not hot:
		var fire: = 0.0
		var dg: = 0.0
		for o: Vector3 in [Vector3.ZERO, Vector3(20, 0, 0), Vector3(-20, 0, 0), 
				Vector3(0, 0, 20), Vector3(0, 0, -20)]:
			if game.map != null:
				fire = maxf(fire, game.map.fire_at_point(team, at + o))
			if brain != null and brain.danger != null:
				dg = maxf(dg, brain.danger.at(team, at + o))
		hot = fire >= HUB_FIRE_ON / care or dg > HUB_DANGER_ON / care
	if hot:
		_fought[id] = now
		return true
	if now - float(_fought.get(id, - INF)) < HUB_QUIET:
		return true
	if pic != null:
		var r: = HUB_THEIRS_R * care
		for m: Dictionary in pic.bases.values():
			if (m.at as Vector3).distance_to(at) <= r:
				return true
		for m: Dictionary in pic.sheds.values():
			if (m.at as Vector3).distance_to(at) <= r:
				return true
	return false




func _has_base(team: int) -> bool:
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			return true
	return false


func _bases(team: int) -> int:
	var n: = 0
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			n += 1
	return n


func _unbuilt(team: int) -> int:
	var n: = 0
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and not f.built:
			n += 1
	return n



func _has_dark_base(team: int) -> bool:
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and not net.is_live(f):
			return true
	return false



func _dark_bases(team: int) -> Array:
	var out: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and not net.is_live(f):
			out.append(f)
	return out


func _men(team: int) -> int:
	var n: = 0
	for s in game.soldiers:
		if s.team == team and not s.dead:
			n += 1
	return n










func armour_short(team: int) -> bool:
	if not _can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK):
		return false

	if tank_short(team) > 0:
		return true
	var want: = int(floor(float(_bases(team)) * HULLS_PER_BASE))
	var shed: = net.producer(team, Facility.Kind.FACTORY)
	var booked: int = shed.queued() if shed != null else 0
	return _hulls(team) + booked < mini(want, 1 + int(floor(float(_men(team)) / 10.0)))














static var tank_want_on: = not UserArgs.args.has("--oldtankwant")
const TANK_SHARE: = 0.5


func tank_want(team: int) -> int:
	if not tank_want_on or brain == null:
		return 0
	var fac: bool = net.producer(team, Facility.Kind.FACTORY) != null\
	or (_by_radar(team) and net.radar_of(team) != null)
	if not fac or not _unit_allowed(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK):
		return 0
	var want: = int(floor(float(_bases(team)) * HULLS_PER_BASE))
	var n: = maxi(int(ceil(float(want) * TANK_SHARE)), 1)
	n = maxi(n, roundi(brain.intel.believed(team, [RtsEstimator.Role.TANK])))





	if preload("res://scripts/modes/infantry_mode.gd").on:
		return 0
	return mini(n, mini(maxi(want, 1), 1 + int(floor(float(_men(team)) / 10.0))))




func tank_short(team: int) -> int:
	var w: = tank_want(team)
	if w <= 0:
		return 0
	var n: = _tanks(team)
	for fac: Facility in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			for k: int in fac.queue:
				if k >= 0 and k < Vehicle.ROLE.size() and Vehicle.ROLE[k] == Vehicle.Kind.TANK:
					n += 1
	if _by_radar(team):
		n += net.pending_calls(team)
	return maxi(w - n, 0)























static var hull_now_on: = not UserArgs.args.has("--oldtankonly")




func tank_in_reach(team: int, hold: float) -> bool:
	if not hull_now_on or economy == null or tank_short(team) <= 0:
		return true
	var cost: = tank_cost(team)
	if cost <= 0.0:
		return true
	var h: float = maxf(hold, 0.0)
	if net.balance(team) >= cost + h:
		return true
	return economy._within(team, cost, h, maxf(income_rate(team), 0.05))




func tank_cost(team: int) -> float:
	var kind: int = Vehicle.Kind.TANK
	if game.has_method(&"rts_hull_kind"):
		kind = game.rts_hull_kind(kind, team, _tanks(team), true)
	return _unit_cost(Facility.Kind.FACTORY, kind, team)



func _tanks(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team\
		and Vehicle.ROLE[v.kind] == Vehicle.Kind.TANK:
			n += 1
	return n


func _hulls(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team\
		and not v.is_logistics():
			n += 1
	return n







func battery_unit(team: int) -> int:
	return Faction.hull_for(Game.faction_of(team), Vehicle.Kind.GRAD)


func _batteries(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.is_battery():
			n += 1
	return n






func _stocked_base(team: int, from: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.can_issue():
			continue
		var d: float = f.global_position.distance_to(from)
		if d < best_d:
			best_d = d
			best = f.global_position
	return best


func _my_squads(team: int) -> Array:
	var out: Array = []


	var only: int = SupplyNet.ordering_force if net != null and net.split(team) else -1
	for sq in game.squads:


		if sq.has_meta(&"op_garrison"):
			continue





		if sq.team == team and not sq.alive().is_empty() and not Vehicle.JEEP.rides_jeep(sq)\
		and (only < 0 or SupplyNet.squad_force(sq) == only) and not sq.has_meta(&"stage_hold"):
			out.append(sq)
	return out


func _nearest(pool: Array, to: Vector3):
	var best = null
	var best_d: = INF
	for sq in pool:
		var d: float = (sq.centre() as Vector3).distance_to(to)
		if d < best_d:
			best_d = d
			best = sq
	return best


func _team_centre(team: int) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for s in game.soldiers:
		if s.team != team or s.dead:
			continue
		c += s.global_position
		n += 1
	return c / maxf(float(n), 1.0) if n > 0 else _gate_of(team)


func _gate_of(team: int) -> Vector3:
	if net != null and team < net.gates.size() and net.gates[team] != Vector3.INF:
		return net.gates[team]
	if game.arena != null and team < game.arena.spawns.size():
		return game.arena.spawns[team]
	return Vector3.ZERO



func _enemy_of(team: int) -> int:
	return RtsFoe.pick(game, team)




func _enemy_ground(team: int) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for t in game.cfg.teams:
		if t == team or ThreeSides.is_out(t):
			continue
		c += _gate_of(t)
		n += 1
	return c / maxf(float(n), 1.0) if n > 0 else Vector3.ZERO


func _forward_bearing(team: int) -> Vector3:
	var d: = _enemy_ground(team) - _gate_of(team)
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.01 else Vector3.FORWARD

















func front_line(team: int) -> Dictionary:
	if front_off or net == null or game == null:
		return {}
	var ours: Array = []
	var at: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0:
			ours.append(f)
			at.append(f.global_position)
	if ours.is_empty():
		return {}
	var fr: = line_frame(at, _known_enemy_ground(team), net.min_spacing())
	if fr.has("anchor"):
		var bases: Array = []
		for i: int in fr.line:
			bases.append(ours[i])
		fr["bases"] = bases
	return fr










static func line_frame(ours: Array, theirs: Array, spacing: float) -> Dictionary:
	var s: = maxf(spacing, 1.0)
	var best_i: = -1
	var best_d: = INF
	var enemy: = Vector3.INF
	for i in ours.size():
		var a: Vector3 = ours[i]
		for e: Vector3 in theirs:
			var d: = Vector2(a.x - e.x, a.z - e.z).length()
			if d < best_d:
				best_d = d
				best_i = i
				enemy = e
	if best_i < 0:
		return {}
	if best_d > FRONT_NEAR * s:
		return {"gap": best_d}
	var anchor: Vector3 = ours[best_i]
	var fwd: = enemy - anchor
	fwd.y = 0.0
	if fwd.length_squared() < 1.0:
		return {"gap": best_d}
	fwd = fwd.normalized()
	var side: = Vector3( - fwd.z, 0.0, fwd.x)
	var on: Array = []
	var lean: = 0.0
	for i in ours.size():
		var rel: Vector3 = (ours[i] as Vector3) - anchor
		rel.y = 0.0
		if rel.dot(fwd) < - LINE_BAND * s:
			continue
		var lat: = rel.dot(side)
		on.append({"i": i, "lat": lat})
		lean += lat
	on.sort_custom( func(a, b): return float(a.lat) < float(b.lat))
	var idx: Array = []
	for e in on:
		idx.append(int(e.i))
	return {"gap": best_d, "anchor": anchor, "fwd": fwd, "side": side, 
		"enemy": enemy, "line": idx, "lean": lean / float(on.size()), 
		"width": float(on[on.size() - 1].lat) - float(on[0].lat)}




func _known_enemy_ground(team: int) -> Array:
	var out: Array = []
	var pic: = _pic(team)
	for id in pic.bases:
		var m: Dictionary = pic.bases[id]
		if int(m.team) != team:
			out.append(m.at)
	for id in pic.sheds:
		var m2: Dictionary = pic.sheds[id]
		if int(m2.team) != team:
			out.append(m2.at)
	out.append(_gate_of(_enemy_of(team)))
	return out








static func _line_score(at: Vector3, front: Dictionary, s: float) -> float:
	var rel: Vector3 = at - (front.anchor as Vector3)
	rel.y = 0.0
	var ahead: float = rel.dot(front.fwd as Vector3)
	var out: = 0.0
	if ahead > LINE_SLACK * s:
		out -= W_AHEAD * (ahead - LINE_SLACK * s) / s
	out += W_LINE * (1.0 - clampf(absf(ahead) / s, 0.0, 1.0))
	var lat: float = rel.dot(front.side as Vector3)
	var lean: float = float(front.get("lean", 0.0))
	if absf(lean) > 1.0 and lat * lean < 0.0:
		out += W_BALANCE * clampf(absf(lat) / s, 0.0, 1.0)
	return out
















const HOOK_WIDE: = [65.0, 85.0, 105.0]


const HOOK_PAST: = 12.0

const HOOK_REACHED: = 16.0










const HOOK_PACE: = 1.0
const HOOK_SLACK: = 30.0
const HOOK_WALK_MAX: = 300.0




const HOOK_THREAT: = 3.0
const HOOK_LINE: = 0.12


var _hooks: = {}




func _hook_state(team: int, at: Vector3) -> Dictionary:
	var hk: Dictionary = _hooks.get(team, {})
	var now: = _now()
	if hk.is_empty() or (hk.at as Vector3).distance_to(at) >= ATTACK_SAME\
	or now - float(hk.seen) > ATTACK_LAPSE:
		hk = {"at": at, "since": now, "seen": now, "by": {}}
	hk.seen = now
	_hooks[team] = hk
	return hk






func _hook_point(team: int, at: Vector3, back: Vector3, sgn: float) -> Dictionary:
	var side: = Vector3( - back.z, 0.0, back.x) * sgn
	var pic: = _pic(team)
	var lim: = 1000000000.0
	if game != null and game.arena != null:
		lim = float(game.arena.half) - 12.0
	var best: = {}
	for w: float in HOOK_WIDE:
		var p: Vector3 = at + side * w - back * HOOK_PAST
		if absf(p.x) > lim or absf(p.z) > lim:
			continue
		if game.map != null:
			var fc: Vector2i = game.map.nearest_free(p)
			var fw: Vector3 = game.map.fine_to_world(fc.x, fc.y)
			p = Vector3(fw.x, 0.0, fw.z)
		var cost: float = pic.threat_at(p, 35.0)\
		+ float(_known_line_near(team, p, 28.0)) * HOOK_LINE + w * 0.004
		if cost > HOOK_THREAT:
			continue
		if best.is_empty() or cost < float(best.cost):
			best = {"at": p, "cost": cost}
	return best




func _open_side(team: int, at: Vector3, back: Vector3) -> float:
	if hook_off:
		return 1.0
	var l: = _hook_point(team, at, back, 1.0)
	var r: = _hook_point(team, at, back, -1.0)
	if r.is_empty():
		return 1.0
	if l.is_empty():
		return -1.0
	return 1.0 if float(l.cost) <= float(r.cost) else -1.0



func _known_line_near(team: int, p: Vector3, r: float) -> int:
	var known: Dictionary = _pic(team).trench
	if known.is_empty() or game == null or game.trench == null:
		return 0
	var c0: Vector2i = game.trench.cell_of(p)
	var k: = int(ceil(r / TrenchNet.CELL))
	var n: = 0
	for dx in range( - k, k + 1):
		for dy in range( - k, k + 1):
			if known.has(c0 + Vector2i(dx, dy)):
				n += 1
	return n







static func _flank_sign(c: Vector3, at: Vector3, want: Vector3) -> float:
	var to: = at - c
	to.y = 0.0
	if to.length_squared() < 0.01:
		return 1.0
	to = to.normalized()
	return 1.0 if Vector3( - to.z, 0.0, to.x).dot(want) >= 0.0 else -1.0









const HOOK_STALL: = 60.0
const HOOK_PROGRESS: = 12.0









func _flank_job(team: int, sq, target: Dictionary, at: Vector3, back: Vector3, 
		sgn: float, by: Dictionary) -> Dictionary:
	var id: int = sq.get_instance_id()
	var h: Dictionary = by.get(id, {})
	var c: Vector3 = sq.centre()
	if h.is_empty():
		var hook: Dictionary = {} if hook_off else _hook_point(team, at, back, sgn)
		var go: Vector3 = hook.get("at", Vector3.INF)

		var due: = _now()
		var start_d: = 0.0
		if go != Vector3.INF:
			start_d = c.distance_to(go)
			due += minf(start_d / HOOK_PACE + HOOK_SLACK, HOOK_WALK_MAX)
		h = {"via": go, "sgn": sgn, "t": _now(), "due": due, "best": start_d, 
			"best_t": _now(), "done": hook.is_empty(), "fs": 0.0}
		by[id] = h
	var via: Vector3 = h.via
	if not bool(h.done):
		var d: = c.distance_to(via)
		if d < float(h.best) - HOOK_PROGRESS:
			h.best = d
			h.best_t = _now()
		if d < HOOK_REACHED or sq.in_contact() or _now() > float(h.due)\
		or _now() - float(h.best_t) > HOOK_STALL:
			h.done = true
	var job: = {"at": at, "task": Task.FLANK, "score": target.score, 
		"ref": target.get("ref")}
	if not bool(h.done):
		job.at = via
		job["hook"] = true
		return job
	if is_zero_approx(float(h.fs)):

		var side: = Vector3( - back.z, 0.0, back.x) * sgn
		var want: Vector3 = side if via == Vector3.INF else - back
		h.fs = _flank_sign(c, at, want)
	job["fs"] = float(h.fs)
	return job








func _fallback_focus(team: int) -> Vector3:
	var here: = _team_centre(team)
	var best: = Vector3.INF
	var best_d: = INF
	var pic: = _pic(team)
	for id in pic.bases:
		var m: Dictionary = pic.bases[id]
		if m.team == team:
			continue
		var d: float = here.distance_to(m.at)
		if d < best_d:
			best_d = d
			best = m.at
	return best if best != Vector3.INF else _enemy_ground(team)


func _now() -> float:
	return float(SimClock.ms()) * 0.001











func summary(team: int) -> String:
	GENERAL_ROSTER.enter(team)
	var out: = _summary_own(team)
	GENERAL_ROSTER.leave()
	return out


func _summary_own(team: int) -> String:
	_print_map(team)
	var bases: = 0
	var digging: = 0





	var hurt: = 1.0
	var shed: = 0
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team:
			continue
		bases += 1
		if not f.built:
			digging += 1
		hurt = minf(hurt, f.integrity())
		shed += int(f.get("_shed_next"))



	if not runs(team):
		return "sup=%.0f%s bases=%d(%d digging)%s  [%s]" % [
			net.balance(team), net.purse_words(team), bases, digging, net.town_summary(team), 
			"out" if ThreeSides.is_out(team) else "player"]
	var p: = general(team)
	var tasks: = {}
	for sq in _my_squads(team):
		var st: Dictionary = _plan.get(sq.get_instance_id(), {})
		if st.is_empty():
			continue
		var task_name: String = TASK_NAME[st.get("task", Task.SCREEN)]
		tasks[task_name] = tasks.get(task_name, 0) + 1
	var site: = ""
	if String(_last_why.get(team, "")) != "":
		site = "  site:%d best=%.2f (%s)" % [int(_last_sites.get(team, 0)), 
			float(_last_best.get(team, -99.0)), _last_why[team]]
	var fac: = ""
	for k in Facility.KIND_NAME.size():
		var n: int = net.facility_count(team, k)
		if n > 0:
			fac += " %s=%d" % [Facility.KIND_NAME[k].substr(0, 3).to_lower(), n]


	if _by_radar(team):
		var rv: Vehicle = net.radar_of(team)
		fac += " radar=%s" % ("none" if rv == null or rv.radar == null
			else "%s/%d+%d" % [RadarTruck.STATE_NAME[rv.radar.state].to_lower().replace(" ", "_"), 
				rv.radar.pending, rv.radar.arrived])





	var atk: = ""
	if _last_attack.has(team):
		var a: Dictionary = _last_attack[team]







		atk = " atk=%dx%s@%.0fs" % [int(a.get("n", 0)), 
			TASK_NAME[int(a.get("task", Task.RAID))], 
			_now() - float(a.get("since", 0.0))]



		if int(a.get("flanks", 0)) > 0:
			atk += " hook=%d/%d" % [int(a.get("hooks", 0)), int(a.get("flanks", 0))]






	var mix: = ""
	for k: int in [SoldierClass.Kind.DRONE, SoldierClass.Kind.MARKSMAN, 
			SoldierClass.Kind.MEDIC, SoldierClass.Kind.LMG]:
		var n: = _class_count(team, k)
		if n > 0:
			mix += " %d %s" % [n, SoldierClass.TAG[k].to_lower()]
	if mix != "":
		mix = "(%s)" % mix.strip_edges()












	var known: Dictionary = _pic(team).trench
	var st: = _storm_targets(team, intel(team), p)
	var line: = " line=%d/%s@%.0fm" % [known.size(), 
		"-" if st.is_empty() else "%.2f" % float(st[0].score), 
		_nearest_enemy_cell(team)]



	var hurt_s: = " hp=%.0f%%/%dshed" % [hurt * 100.0, shed] if bases > 0 else ""
	var lorry: = ""
	if net.trucks_bought(team) > 0:
		lorry = " lorry=%d/%d" % [net.trucks_bought(team), net.truck_cap(team)]






	var party: = ""
	if staking_party(team):
		var pst: Dictionary = _stakes[team]
		var psq = pst.get("sq")
		if psq != null and is_instance_valid(psq):
			party = "(p%d d%.0f %s%s)" % [(psq.alive() as Array).size(), 
				(psq.centre() as Vector3).distance_to(pst.at), 
				String(Squad.Cmd.keys()[int(psq.cmd)]) if int(psq.cmd) < Squad.Cmd.size() else "?", 
				" ctc" if psq.in_contact() else ""]
		else:
			party = "(nobody)"
	lorry += " lim=%d/%d%s%s%s%s%s" % [net.fobs_owned(team), ceiling(team, p), 
		("+walk@%.0fm%s" % [float((_stakes[team] as Dictionary).get("best", -1.0)), party])\
		if staking_party(team) else "", 
		" walk=%d/%d" % [int(_party_ok.get(team, 0)), int(_party_lost.get(team, 0))]\
		if _party_ok.has(team) or _party_lost.has(team) else "", 
		" leap=%d" % int(leaps[team]) if leaps.has(team) else "", 
		" mend=%d" % net.relinked if net.relinked > 0 else "", 
		" off=%d" % net.sites_called_off if net.sites_called_off > 0 else ""]




	var fr: = front_line(team)
	var front_s: = ""
	if fr.has("anchor"):
		front_s = " front=%d/w%.0f@%.0fm" % [(fr.bases as Array).size(), 
			float(fr.width), float(fr.gap)]
	elif fr.has("gap"):
		front_s = " front=-@%.0fm" % float(fr.gap)


	if sheds_forward:
		var hb: Variant = (_hub.get(team, {}) as Dictionary).get("fob", null)
		front_s += (" hub=%.0f,%.0f" % [(hb as Fob).global_position.x, 
			(hb as Fob).global_position.z]) if is_instance_valid(hb) else " hub=-"


	return "%s sup=%.0f%s>%s bases=%d(%d digging)%s%s%s%s%s men=%d/%.0f%s%s%s%s %s seen=%d%s%s %s%s" % [
		p.label(), net.balance(team), net.purse_words(team), _spend_note.get(team, "-"), bases, digging, 
		net.town_summary(team) + net.men_summary(team), front_s, hurt_s, lorry, fac, _men(team), 
		net.force_cap(team), mix, 
		engineer.summary(team) + engineer.position_summary(team)
			+ (" held=%d" % _lines_held(team) if defend_lines else "")
			+ (war.points_summary(team) if war != null else ""), armour.summary(team), 
		fires.summary(team), _work_state(team), _pic(team).bases.size(), line, atk, 
		tasks, site]




func mind_summary(team: int) -> String:
	GENERAL_ROSTER.enter(team)
	var out: = _mind_summary_own(team)
	GENERAL_ROSTER.leave()
	return out


func _mind_summary_own(team: int) -> String:
	if not runs(team):
		return "[out]" if ThreeSides.is_out(team) else "[player]"
	var p: = general(team)
	var s: = "doc=%s" % p.label()

	if foe != null and foe.summary(team) != "":
		s += " " + foe.summary(team)
	if ops != null:
		s += " " + ops.summary(team)
	if mounted != null:
		s += " " + mounted.summary(team)
	s += " " + _pic(team).summary()
	if opponents.has(team):
		s += " " + opponents[team].summary()
	if air != null:
		s += air.summary(team)
	if tunnel != null:
		var ts: = tunnel.summary(team)
		if ts != "":
			s += " " + ts
	s += " mind=%.1fms/pass@%.1fs" % [float(_pass_us.get(team, 0.0)) * 0.001, 
		float(_pass_period.get(team, 0.0))]
	var su: PackedFloat32Array = _step_us.get(team, PackedFloat32Array())
	if su.size() == Step.DONE:
		var parts: PackedStringArray = []
		for i in su.size():
			parts.append("%.1f" % (su[i] * 0.001))
		s += "[" + "/".join(parts) + "]"
		if su[Step.ENGINEER] > 20000.0 and engineer != null:
			s += " eng=" + engineer.laps()
	s += RTS_PROF.line(team)
	if war != null:
		s += " " + war.summary(team)
	if scout != null:
		s += scout.summary(team)
	if empty_base != null and empty_base.summary(team) != "":
		s += " " + empty_base.summary(team)
	if hq_home != null:
		s += hq_home.summary(team)

	s += RTS_RECON.report(team)
	s += RTS_TOS.report(team)
	s += RTS_SCUD.report(team)


	if brain != null:
		s += " " + brain.summary(team)

		if brain.closer != null:
			s += " " + brain.closer.summary(team)
		s += RtsBrain.EXP_GEN.lead_summary(self, team)

		if war != null and war.force != null:
			s += RTS_BEHIND.of(brain).summary(war.force, team)
		s += GEN_STRATEGY.summary(self, team)
		if knows != null and int(knows.told_n.get(team, 0)) > 0:
			s += " start_known=%d" % int(knows.told_n[team])
		if book != null:
			s += " " + book.summary(team)
		if economy != null:
			s += " " + economy.summary(team)
		s += " why=\"%s\"" % brain.explain(team)

	if armour != null:
		var ps: = armour.pit_summary(team)
		if ps != "":
			s += " " + ps
	var note: String = String(_last_note.get(team, ""))
	if note != "":
		s += " last=\"%s\"" % note
	return s








var _map_t: = {}
const MAP_EVERY: = 60.0


func _print_map(team: int) -> void :
	var now: = _now()
	if now - float(_map_t.get(team, -9999.0)) < MAP_EVERY:
		return
	_map_t[team] = now
	var g: = _gate_of(team)
	var bases: PackedStringArray = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0:
			bases.append("%d,%d%s" % [roundi(f.global_position.x), 
				roundi(f.global_position.z), "" if f.built else "*"])
	var dug: PackedStringArray = []
	var ftr: PackedStringArray = []
	var tn = game.trench
	if engineer != null and tn != null:
		for w: Vector3 in engineer.held_points(team):
			dug.append("%d,%d" % [roundi(w.x), roundi(w.z)])
		var designs: Dictionary = engineer._designs.get(team, {})
		for key in engineer._front_keys.get(team, []):
			var d: Dictionary = designs.get(key, {})
			for c: Vector2i in d.get("cells", []):
				var w2: Vector3 = tn.centre_of(c)
				ftr.append("%d,%d%s" % [roundi(w2.x), roundi(w2.z), 
					"" if tn.cells.has(c) else "*"])
	var fr: = front_line(team)
	var anchor: = ""
	if fr.has("anchor"):
		var a: Vector3 = fr.anchor
		var fw: Vector3 = fr.fwd
		anchor = " anchor=%d,%d fwd=%.2f,%.2f" % [roundi(a.x), roundi(a.z), fw.x, fw.z]
	print("[map] %d t=%.0f half=%.0f spacing=%.0f gate=%d,%d bases=%s%s dug=%s ftr=%s" % [
		team, now, float(game.arena.half) if game.arena != null else 0.0, 
		net.min_spacing(), roundi(g.x), roundi(g.z), ";".join(bases), anchor, 
		";".join(dug), ";".join(ftr)])










func _work_state(team: int) -> String:
	if game.trench == null:
		return "work=-"
	var staked: = 0
	var crewed: = 0
	var near: = INF
	for c in game.trench.works:
		var w: Dictionary = game.trench.works[c]
		if w.get("team", 0) != team:
			continue
		staked += 1
		if not (w.crew as Array).is_empty():
			crewed += 1
		var at: Vector3 = game.trench.centre_of(c)
		for s in game.soldiers:
			if s.team != team or s.dead or s.downed:
				continue
			near = minf(near, s.global_position.distance_to(at))
	var sqs: = ""
	for sq in _my_squads(team):
		sqs += " [%s@%s->%.0fm]" % [Squad.CMD_NAME[sq.cmd], 
			Squad.PLAN_NAME[sq.plan], 
			(sq.centre() as Vector3).distance_to(sq.cmd_at)]
	return "work=%d/%d near=%s%s" % [crewed, staked, 
		"-" if near == INF else "%.0f" % near, sqs]
