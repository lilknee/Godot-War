class_name FirstBattleActs
extends RefCounted






























const STAGE: = preload("res://scripts/modes/first_battle_stage.gd")
const INTEL: = preload("res://scripts/ui/prisoner_intel.gd")
const DIRECT_STANCE: = preload("res://scripts/ai/direct_stance.gd")
const HULL_GUNNERY: = preload("res://scripts/vehicles/hull_gunnery.gd")


const GARRISON_TOOL: = "SQ_SUPPORT"


const COUNTER_TOOLS: = ["SQ_SUPPORT", "SQ_SUPPORT"]
const TRENCH_TOOLS: = ["SQ_RIFLES"]


const STALL_S: = 120.0
const STALL_LOST: = 3

const STALL_CLEAR_S: = 90.0











const HOME_S: = 25.0
const GONE_R: = 55.0
const HOME_GIVE_UP: = 3
const HOME_RESEND: = 3.0
const HOUSE_KEEP: = 2






const DEFENDERS: = 3







const CLEAR_S: = 25.0
const SET_THREE_S: = 12.0
const SET_MAX_S: = 18.0
const HOME_NEAR: = 90.0






const HOME_BEHIND: = 18.0
const HOME_EVERY: = 0.5

const REVEAL_PAD: = 5.0
const REVEAL_S: = 2.5


const TANK_HP: = 30.0
const TANK_STAND_S: = 80.0
const TANK_SHELLS: = 2
const TANK_SECOND_S: = 20.0
const TANK_NO_SHOT_S: = 45.0












const TANK_TRACK_R: = 22.0
const TANK_TRACK_S: = 2.5
const TANK_NEARED: = 45.0
const TANK_AWAY: = 5.0



const SHELL_GRACE: = 25.0
const TANK_TOLD_MAX: = 50.0









static var tank_brake_on: bool = not UserArgs.args.has("--tutorialoldtankstop")
const STAND_R: = 7.0
const STILL_V: = 0.3
const STILL_S: = 3.0
var _still_from: = -1.0






const REPUT_MAX: = 2
var _reput_n: = 0
var _tried_from: Array = []
var _drive_t0: = -1.0









static var tank_gun_on: bool = not UserArgs.args.has("--tutorialoldtankgun")
static var gun_log: bool = UserArgs.args.has("--tutorialgunlog")
var _gun_log_t: = -100.0







const RELAY_S: = 2.0
var _relay_t: = -100.0
var relaid: = 0
const WARN_S: = 3.0
var warn_shell_t: = -1.0
var _warn_aimed: = false
var _warn_room: = ""




const CLEAR_OF_HOUSE: = 13.0


const TRENCH_LIMITS: = {"max_s": 170.0, "broke_s": 60.0, "stall_s": 30.0, "held_r": 26.0}
const COUNTER_LIMITS: = {"max_s": 100.0, "broke_s": 45.0, "stall_s": 25.0, "held_r": 26.0}

const START_NEAR: = 55.0

const MRAP_ARRIVE_R: = 9.0
const MRAP_MAX_S: = 45.0







const GUN_HOLD_TOP: = 2.5
const MRAP_CLEAR_R: = 13.0
const MRAP_CLEAR_S: = 24.0
const AT_STEP: = 22.0


const ATTACK_MET_S: = 1.5

const MISS_S: = 6.0
const AT_TEAMS_MAX: = 6
const AT_AGAIN_S: = 3.0

const FRESH_BEHIND: = 55.0
const FRESH_MAX: = 3


var m = null
var game: Node = null
var team: = 0
var enemy: = 1
var _t: = 0.0



var trench: = {}
var house: = {}
var laid: = false

var map_trench: = ""

var garrison: Array = []
var garrison_t: = -1.0
var assault_t: = -1.0
var house_ours_t: = -1.0
var house_pulled: = false
var _pulled_t: = -1.0

var counter_lost: = false
var _reveal_t: = 0.0
var want_reveal: = false
var drill: = {"fire": false, "stack": false, "frag": false, "inside": false}
var fortified: = false

var tank: Vehicle = null




var tank_mg_out: bool = not UserArgs.args.has("--tutorialtankmg")

var _up_at_tank: = -1

var mended: = 0
var tank_cost: = -1
var _at_sqs: Array = []
var tank_t: = -1.0
var tank_seen_t: = -1.0
var tank_stand: = Vector3.INF
var _tank_way: = 0.0
var _tank_from: = Vector3.INF
var _tank_best: = INF
var _tank_why: = ""
var _stands: Array = []
var _stand_i: = 0
var _stood_t: = -1.0
var _track_t: = -1.0
var _told_t: = -1.0
var _shell_t: = -1.0
var _seen_n: = 0
var shells: = 0
var first_shell_t: = -1.0
var _reload_last: = 0.0
var condemned_t: = -1.0
var house_down_t: = -1.0
var in_at_condemn: = 0
var crushed: = 0
var _alive_before_fall: = -1
var tank_dead_t: = -1.0

var mrap: Vehicle = null
var at_sq = null
var at_teams: = 0
var at_t: = -1.0
var at_out: = false
var mrap_stop: = Vector3.INF
var mrap_lost: = false
var mrap_lost_t: = -1.0
var _unloaded: = false
var _unload_t: = -1.0
var _at_sent: = false

var _gun_free: = false
var gun_held_s: = 0.0
var _again_t: = -1.0
var _rockets0: = -1
var _rocket_t: = -1.0
var misses: = 0
var hits: = 0


var home_on: bool = not UserArgs.args.has("--tutorialnohome")
var _homing: Array = []
var _home_sqs: Array = []
var _home_why: = ""
var _home_t0: = -1.0
var _home_until: = -1.0
var _home_tick: = 0.0
var _home_send_t: = 0.0

var _house_due: = false
var house_set: = false

var _holders: Array = []

var _clear_until: = -1.0
var _clear_tick: = 0.0
var _clear_keep: = true
var cleared: = 0
var clear_on: bool = UserArgs.args.has("--tutorialclear")

var _ceased: Array = []
var house_def0: = -1

var homed: = 0
var home_sent: = 0
var home_gone: = 0
var home_gave_up: = 0
var home_stayed: = 0

var _assault_men0: = -1

var fresh: = 0
var _fresh_t: = -100.0
var prisoner_forced: = false
var _intel0: = -1












static var near_prisoner_on: bool = not UserArgs.args.has("--tutorialoldprisoner")
const GIVE_UP_NEAR: = 25.0




static var drop_lesson_on: bool = not UserArgs.args.has("--tutorialnodrop")
const DROP_R_MIN: = 35.0
const DROP_R_MAX: = 60.0
const DROP_HOLD: = 30.0
var drop_id: = -1
var drop_at: = Vector3.INF
var _drop_tried: = false

static var counter_plate_on: bool = not UserArgs.args.has("--tutorialnocounterplate")
const COUNTER_PLATE_S: = 12.0

const AT_HOUSE_R: = 12.0

var _give_up_due: Array = []
var _due_tick: = 0.0
const DUE_EVERY: = 0.5

var gave_up_late: = 0
var gave_up_near: Array = []


func setup(mission) -> void :
	m = mission
	game = mission.get("game")
	team = int(mission.get("team"))
	enemy = int(mission.get("enemy"))
	_intel0 = int(INTEL.reveals_applied)


static func _flat(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z)


static func _v(p) -> String:
	if p is Vector3 and p != Vector3.INF:
		return "(%d, %d)" % [roundi(p.x), roundi(p.z)]
	return "--"


func _ok(o) -> bool:
	return o != null and is_instance_valid(o)


func on() -> bool:
	return not trench.is_empty() and not house.is_empty()






func lay_ground(men: Vector3, enemy_hq: Vector3) -> bool:
	trench = STAGE.trench_piece(game, men, enemy_hq)
	map_trench = "none within %.0f m" % STAGE.TRENCH_MAX
	if not trench.is_empty():
		house = STAGE.house_pick(game, trench.mid, men)
		if house.is_empty():
			map_trench = "no house beyond the one at %s" % _v(trench.mid)
		elif float(house.d) < STAGE.MAP_TRENCH_NEAR or float(house.d) > STAGE.MAP_TRENCH_FAR:
			map_trench = "the one at %s is %.0f m from the nearest house" % [_v(trench.mid), float(house.d)]
		else:
			map_trench = ""
			return true
		trench = {}
		house = {}

	house = STAGE.house_near(game, men, enemy_hq)
	if house.is_empty():
		return false
	trench = STAGE.lay_trench(game, team, house, men)
	if trench.is_empty():
		house = {}
		return false
	house.d = _flat(house.at).distance_to(_flat(trench.mid))
	laid = true
	return true



func start_place(men: Vector3, hq: Vector3) -> Vector3:
	if not on() or _flat(men).distance_to(_flat(trench.mid)) <= START_NEAR:
		return Vector3.INF
	var back: = STAGE._dir(house.at, trench.mid)
	return STAGE._free(game, STAGE._inside(game, _flat(trench.mid) + back * STAGE.MEN_BEHIND, 20.0))


func house_b():
	return house.get("b") if not house.is_empty() else null


func ours_in_house(pad: = 0.0) -> int:
	return STAGE.inside(house_b(), m.watch.our_men(), pad)


func theirs_in_house(pad: = 1.2) -> int:
	var b = house_b()
	if b == null:
		return 0
	var n: = 0
	for s in game.soldiers:
		if _ok(s) and int(s.team) != team and not s.dead and not s.downed and not s.surrendered\
		and b.contains(s.global_position, pad):
			n += 1
	return n


func _frame():
	var a = game.get("arena")
	var i: = int(house.get("i", -1))
	return a.frames[i] if a != null and i >= 0 and i < a.frames.size() else null


func house_down() -> bool:
	var b = house_b()
	return b == null or bool(b.get("fallen"))


func house_shaking() -> bool:
	var fr = _frame()
	return fr != null and int(fr.state) == BuildingFrame.State.FAILING














static var house_click_on: bool = not UserArgs.args.has("--tutorialoldhouseclick")


func enemy_house(b) -> bool:
	if not house_click_on or not on() or b == null or b != house_b() or house_down() or house_ours_t >= 0.0:
		return false
	return not bool(m.get("released")) and String(m.call("step_id")) == "house"




func _sent_at_house(sq) -> bool:
	if not _ok(sq):
		return false
	var c: = _flat(house.at)
	var near: float = float(house.r) + 10.0
	var fo = sq.field_order
	if fo != null and is_instance_valid(fo) and int(fo.kind) == FieldOrder.Kind.ATTACK\
	and (fo.target == house_b() or _flat(fo.at).distance_to(c) < near):
		return true
	return int(sq.cmd) == Squad.Cmd.ASSAULT and _flat(sq.cmd_at).distance_to(c) < near





func do(what: String) -> bool:
	match what:
		"trench_attack":
			if on():
				m.call("_send_attack", trench.mid, null, _tools(TRENCH_TOOLS), _behind_house(trench.mid), "trench", TRENCH_LIMITS)
		"trench_over":

			if on():
				_go_home((m.attackers as Array).duplicate(), "the trench attack", true)
		"garrison_house":




			if garrison_t < 0.0:
				_home_end()
				_garrison()
		"counter_house":
			if on() and not house_down():
				m.call("_send_attack", house.at, null, _tools(COUNTER_TOOLS), _behind_house(house.at), "counter", COUNTER_LIMITS)



				if counter_plate_on:
					m.call("plate", "counter", "ENEMY COUNTERATTACK INCOMING", "ON THE HOUSE", COUNTER_PLATE_S, 
						HighCommandAlerts.MARK_RED, true, _flat(house.at))
		"tank":
			_tank()
		"at_team":
			_at_team()
		"digger":
			_digger_back()
		"prisoner":
			_prisoner(true)
		"supply_drop":
			_drop()
		"house_menu":

			var fv = game.get("floor_view")
			if on() and not house_down() and fv != null and is_instance_valid(fv) and fv.has_method("set_clicked"):
				fv.set_clicked(house_b())
		"after_counter":



			if on():
				counter_lost = cond("house_lost") == 1
				_prisoner(false)
				want_reveal = false
				var sqs: Array = (m.attackers as Array).duplicate()
				for sq in _squads_at_house():
					if not sqs.has(sq):
						sqs.append(sq)
				_go_home(sqs, "the counterattack")
		_:
			return false
	return true


func _tools(names: Array) -> Array:
	var out: Array = []
	for n in names:
		out.append(CommandLayer.Tool.get(String(n)))
	return out




func _behind_house(target: Vector3) -> Vector3:
	var dir: = STAGE._dir(trench.mid, house.at)
	var best: = Vector3.INF
	var far: = Vector3.INF
	for k: float in [0.0, 14.0, -14.0, 28.0, -28.0]:
		var d: = dir.rotated(Vector3.UP, deg_to_rad(k))
		var r: = 30.0
		while r <= 170.0:
			var raw: Vector3 = _flat(house.at) + d * r
			var p: = STAGE._inside(game, raw, 26.0)
			if p.distance_to(raw) > 1.0:
				break
			if STAGE._off_houses(game, p, 6.0) and STAGE._off_bases(game, p, STAGE.BASE_CLEAR):
				if far == Vector3.INF or p.distance_to(_flat(target)) > far.distance_to(_flat(target)):
					far = p
				if STAGE.unseen(game, team, p):
					best = p
					break
			r += 10.0
		if best != Vector3.INF:
			break
	if best == Vector3.INF:
		best = far if far != Vector3.INF else STAGE._inside(game, _flat(house.at) + dir * 60.0, 26.0)
	return STAGE._free(game, best)


func _garrison() -> void :
	if not on() or house_down() or garrison_t >= 0.0:
		return
	garrison_t = _t
	want_reveal = true

	if ours_in_house(12.0) > 0:
		house_set = true
		_note("the house: his men are at it already (%d within 12 m): nobody of theirs is put in it" % ours_in_house(12.0))
		return
	var b = house_b()
	var c: = _flat(house.at)
	var cands: Array = []
	for s in game.soldiers:
		if not _ok(s) or int(s.team) == team or s.dead or s.downed or s.surrendered or s.carrier != null or _busy(s):
			continue
		var d: = _flat(s.global_position).distance_to(c)
		if d < GONE_R:
			cands.append([d, s])
	cands.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
	var spots: Array = STAGE.house_spots(game, b, mini(cands.size(), DEFENDERS), trench.mid)
	for i in mini(cands.size(), spots.size()):
		var who = cands[i][1]
		if who.brain != null and _ok(who.brain):

			DIRECT_STANCE.set_rule(who.brain, DIRECT_STANCE.Rule.FREE)
			_ceased.erase(who.brain)
			who.brain.hold_building(b, spots[i].at as Vector3, null, true)
			_holders.append(who)
	_note("the house: %d of theirs still standing by it told to hold it (%d with their hands free within %.0f m; %d inside now), %.0f m from his trench" % [
		_holders.size(), cands.size(), GONE_R, theirs_in_house(), float(house.d)])
	_clear_keep = true
	_clear_until = _t + CLEAR_S
	_clear_tick = 1.0
	var out: = _clear_house(_holders)
	if out > 0:
		_note("the house: %d more of theirs standing in it, their attack over, sent out of it by its far side" % out)
	if _holders.is_empty():
		_put_three("nobody of theirs left by it")




func _clear_house(keep: Array) -> int:
	var b = house_b()
	if b == null or not clear_on:
		return 0
	var from: Vector3 = _flat(house.at) + STAGE._dir(house.at, trench.mid) * (float(house.r) + 4.0)
	var n: = 0
	for s in game.soldiers:
		if not _ok(s) or int(s.team) == team or s.dead or s.downed or s.surrendered or keep.has(s)\
		or s.brain == null or not _ok(s.brain) or not _ceased.has(s.brain):
			continue
		if not b.contains(s.global_position, 1.5) or _busy(s):
			continue
		s.brain.evacuate(from, float(house.r) + 22.0)
		n += 1
	cleared += n
	return n



func _put_three(why: String) -> void :
	if not garrison.is_empty() or house_down():
		return
	garrison = STAGE.garrison(game, enemy, house_b(), trench.mid, CommandLayer.Tool.get(GARRISON_TOOL))
	_note("the house: %d of theirs put in it (%s), %d inside now" % [m.watch.standing(garrison, Vector3.INF, 0.0), why, 
		theirs_in_house()])




func _drawn_in_house() -> int:
	var b = house_b()
	if b == null:
		return 0
	var n: = 0
	for s in game.soldiers:
		if _ok(s) and int(s.team) != team and not s.dead and not s.downed and not s.surrendered and (s as Node3D).visible\
		and b.contains(s.global_position):
			n += 1
	return n



func _defenders_up() -> int:
	var n: = 0
	var c: = _flat(house.at)
	var all: Array = _holders.duplicate()
	for sq in garrison:
		if _ok(sq):
			for b in sq.alive():
				if b.body != null and not all.has(b.body):
					all.append(b.body)
	for s in all:
		if _ok(s) and not s.dead and not s.downed and not s.surrendered and s.brain != null and not _ceased.has(s.brain)\
		and _flat(s.global_position).distance_to(c) < 30.0:
			n += 1
	return n



func _theirs_by_house() -> int:
	var n: = 0
	var c: = _flat(house.at)
	for s in game.soldiers:
		if _ok(s) and int(s.team) != team and not s.dead and not s.downed and not s.surrendered\
		and _flat(s.global_position).distance_to(c) < GONE_R:
			n += 1
	return n


func _tank() -> void :
	if not on() or _ok(tank) or tank_t >= 0.0:
		return
	_stands = STAGE.tank_stands(game, house, trench.mid)
	_stand_i = 0
	tank_stand = _stands[0]
	var from: Vector3 = STAGE.tank_from(game, team, tank_stand, trench.mid)
	var straight: = from != Vector3.INF
	if not straight:
		from = _behind_house(trench.mid)
	_tank_way = _flat(from).distance_to(tank_stand)
	_tank_from = _flat(from)
	var forced: = _tank_from_arg()
	if forced != Vector3.INF:
		from = forced
		_tank_way = _flat(from).distance_to(tank_stand)
		_tank_from = _flat(from)
	tank = STAGE.tank(game, enemy, from, TANK_HP)
	tank_t = _t
	_drive_t0 = _t
	if not _ok(tank):
		_note("the tank could not be put down: the house is condemned on the clock")
		return
	Vehicle.cook_always = true

	if tank_gun_on:
		tank.armour_first_off = true

	if tank.get("hull_ammo") != null:
		tank.hull_ammo.save = true
		if tank_mg_out:
			tank.hull_ammo.stow = 0
			tank.set("_mg_belt", 0)
	_up_at_tank = _rifles_up()

	tank.order_to(tank.global_position if UserArgs.args.has("--tutorialtankstuck") else tank_stand)
	_reload_last = float(tank.get("_reload_t"))
	_note("the tank: put down at %s, %.0f m from his trench, %.0f health of %.0f; its stand %s, %.0f m from his trench, %.0f m off %s" % [
		_v(tank.global_position), _flat(tank.global_position).distance_to(trench.mid), float(tank.hp), 
		float(tank.max_hp()), _v(tank_stand), tank_stand.distance_to(_flat(trench.mid)), _tank_way, 
		"by a straight way clear of houses" if straight else "(no straight way found: beyond the house)"])


func _at_team() -> void :
	if at_teams >= AT_TEAMS_MAX:
		return
	var net = game.get("supply")
	var gate: Vector3 = m.spots.get("hq", _flat(trench.mid))
	if net != null and team < (net.gates as Array).size() and (net.gates[team] as Vector3) != Vector3.INF:
		gate = net.gates[team]
	mrap_stop = STAGE._inside(game, _flat(trench.mid) + STAGE._dir(trench.mid, m.spots.get("hq", gate)) * STAGE.MRAP_BEHIND, 20.0)


	at_fire = Vector3.INF
	at_fire_turn = 0.0
	if fire_line_on and _ok(tank) and not tank.dead:
		var want: Vector3 = mrap_stop + STAGE._dir(mrap_stop, trench.mid) * AT_STEP
		var seat: = _flat(tank.global_position)

		var near: = into_reach(want, seat)
		var spot: = fire_spot(near, seat)
		if spot == Vector3.INF:
			_note("the AT team: its line to the tank at %s is behind a building and no place within %.0f degrees of it is clear; sent as before" % [
				_v(seat), FIRE_STEP_DEG * float(FIRE_STEPS)])
		elif spot.distance_to(_flat(want)) > 1.0:
			at_fire = spot
			at_fire_turn = rad_to_deg((_flat(want) - seat).signed_angle_to(spot - seat, Vector3.UP))
			mrap_stop = STAGE._inside(game, spot + STAGE._dir(spot, m.spots.get("hq", gate)) * AT_STEP, 20.0)
			if spot.distance_to(near) > 1.0:
				_note("the AT team: from %s its line to the tank at %s is behind a building; it fires from %s (%.0f degrees round the tank, %.0f m from it)" % [
					_v(near), _v(seat), _v(spot), at_fire_turn, spot.distance_to(seat)])
			else:
				_note("the AT team: from %s the tank at %s is %.0f m off, past a rocket's reach; it fires from %s, %.0f m from it" % [
					_v(want), _v(seat), _flat(want).distance_to(seat), _v(spot), spot.distance_to(seat)])
	var r: Dictionary = STAGE.at_team(game, team, gate)
	mrap = r.v
	at_sq = r.sq
	if _ok(at_sq):
		_at_sqs.append(at_sq)
	at_teams += 1
	at_t = _t
	at_out = false
	_unloaded = false
	_unload_t = -1.0
	_at_sent = false
	_gun_free = false
	mrap_lost = false
	mrap_lost_t = -1.0
	_again_t = -1.0
	if _rockets0 < 0:
		_rockets0 = int(CommandLayer.rockets_by_hand)
	if _ok(mrap):
		mrap.order_to(mrap_stop)
	elif _ok(at_sq):
		at_sq.objective = mrap_stop
		at_sq.cmd = Squad.Cmd.MOVE
		at_sq.cmd_at = mrap_stop
	_note("the AT team %d: %s, %d men, from %s to %s" % [at_teams, "in its MRAP" if _ok(mrap) else "on foot (no hull)", 
		(at_sq.alive() as Array).size() if _ok(at_sq) else 0, _v(gate), _v(mrap_stop)])




func _prisoner(last: = true) -> void :
	if prisoner_forced:
		return
	if last:
		prisoner_forced = true
	var sur = game.get("surrender")
	if sur == null:
		return
	for s in game.soldiers:
		if _ok(s) and int(s.team) != team and s.surrendered and not s.dead:
			prisoner_forced = true
			return
	var a = game.get("arena")
	var from: Vector3 = m.call("_men_centre")
	var cands: Array = []
	for s in game.soldiers:
		if not _ok(s) or int(s.team) == team or s.dead or s.downed or s.surrendered or s.carrier != null:
			continue
		if s.cls != null and int(s.cls.kind) == SoldierClass.Kind.CREW:
			continue
		if a != null and a.building_at(s.global_position, 3.0) != null:
			continue
		var d: = _flat(s.global_position).distance_to(from)

		if near_prisoner_on:
			d = _his_nearest(s)
			if d > GIVE_UP_NEAR:
				continue
		if d < 160.0:
			cands.append([d, s])
	if cands.is_empty():
		_note("the prisoner: nobody of theirs out of doors within %.0f m%s: none made%s" % [
			GIVE_UP_NEAR if near_prisoner_on else 160.0, " of a man of his" if near_prisoner_on else "", 
			"" if last else " yet"])
		return
	cands.sort_custom( func(x, y): return float(x[0]) < float(y[0]))

	for i in mini(cands.size(), 4):
		var who = cands[i][1]
		if sur.force(who):
			prisoner_forced = true
			_keep_prisoner(who)
			_note("the prisoner: %s made to give up, %.0f m from his men (taken)" % [who.name, float(cands[i][0])])
			return
	_note("the prisoner: %d of theirs out of doors asked, none would" % mini(cands.size(), 4))




func tick(delta: float) -> void :
	_t += delta
	if not on():
		return
	_tick_home(delta)
	_tick_give_up(delta)
	_tick_house(delta)
	_tick_tank()
	_tick_at()
	_tick_gun(delta)
	_tick_fresh()
	if _intel0 >= 0 and int(INTEL.reveals_applied) > _intel0:
		_intel0 = int(INTEL.reveals_applied)
		m.watch._moment("P02")


func _tick_house(delta: float) -> void :




	if garrison_t < 0.0 and _house_due and not house_down():
		for esq in m.watch.our_squads():
			if _sent_at_house(esq):
				_note("the house: his attack on it ordered %.0f s into their retreat, before he was asked: its defenders are told off now" % (
					_t - _home_t0))
				_garrison()
				break
	if garrison_t < 0.0 or house_down():
		return


	if _clear_until >= 0.0 and _t < _clear_until and house_ours_t < 0.0:
		_clear_tick -= delta
		if _clear_tick <= 0.0:
			_clear_tick = 1.0
			_clear_house(_holders if _clear_keep else [])
	if not house_set:
		var seen_in: = _drawn_in_house()
		if seen_in > 0:
			house_set = true
			_note("the house: %d of theirs in it in his sight, %.0f s after it was set (%d of theirs by it)" % [seen_in, 
				_t - garrison_t, _theirs_by_house()])
		elif _t - garrison_t >= SET_THREE_S and garrison.is_empty() and ours_in_house(12.0) == 0:
			_put_three("nobody of theirs inside it in his sight %.0f s on" % (_t - garrison_t))
		elif _t - garrison_t >= SET_MAX_S:
			house_set = true
			_note("the house: nobody of theirs in it in his sight %.0f s on: his assault is asked for all the same" % (_t - garrison_t))
	if want_reveal and house_ours_t < 0.0:
		_reveal_t -= delta
		if _reveal_t <= 0.0:
			_reveal_t = REVEAL_S * 0.5




			var sh = game.get("shroud")
			if sh != null and is_instance_valid(sh) and sh.has_method("reveal_told"):
				sh.reveal_told(self, _flat(house.at), float(house.r) + REVEAL_PAD)
			INTEL.reveals.append({"team": team, "at": _flat(house.at), "r": float(house.r) + REVEAL_PAD, 
				"until": Time.get_ticks_msec() + int(REVEAL_S * 1000.0)})

	if not fortified and "forts" in game:
		for f in game.forts:
			if _ok(f) and f.building == house_b():
				fortified = true
				m.watch._moment("H05f")
				_note("the house: he fortifies it")
				break
	if house_ours_t < 0.0:
		for sq in m.watch.our_squads():
			var ap = sq.assault
			var active: bool = ap != null and ap.active()


			var fo = sq.field_order
			var ordered: bool = fo != null and is_instance_valid(fo) and int(fo.kind) == FieldOrder.Kind.ATTACK\
			and (fo.target == house_b() or _flat(fo.at).distance_to(_flat(house.at)) < float(house.r) + 10.0)
			if assault_t < 0.0 and (ordered or active or int(sq.breach) != Squad.Breach.NONE
					or int(sq.cmd) in [Squad.Cmd.ASSAULT, Squad.Cmd.FLANK_L, Squad.Cmd.FLANK_R]):
				assault_t = _t
				_assault_men0 = m.watch.our_men().size()
				house_def0 = _theirs_by_house()
				_note("the house: his assault ordered (%s, picked %s); %d of his men standing; %d of theirs in the house, %d within %.0f m of it, %d inside in his sight" % [
					"a play running" if active else "the order given", 
					AssaultPlay.NAME[int(ap.pick)] if ap != null else "nothing", _assault_men0, theirs_in_house(), house_def0, 
					GONE_R, _drawn_in_house()])
			if assault_t >= 0.0:
				if (active and int(ap.phase) >= AssaultPlay.Phase.SUPPRESS) or sq.in_contact():
					drill.fire = true
				if int(sq.breach) >= Squad.Breach.STACK:
					drill.stack = true
				if int(sq.breach) >= Squad.Breach.FRAG or (active and int(ap.phase) == AssaultPlay.Phase.GRENADE):
					drill.frag = true
				if int(sq.breach) >= Squad.Breach.INSIDE:
					drill.inside = true
		if ours_in_house() > 0:
			drill.inside = true
			if assault_t < 0.0:
				assault_t = _t

		if assault_t >= 0.0 and not house_pulled and theirs_in_house() > 0:
			var lost: int = maxi(_assault_men0 - m.watch.our_men().size(), 0) if _assault_men0 >= 0 else 0
			if _t - assault_t >= (STALL_CLEAR_S if clear_on else STALL_S):
				pull_garrison("the assault stalled %.0f s" % (_t - assault_t))
			elif lost >= STALL_LOST:
				pull_garrison("%d of his %d off their feet %.0f s into the assault" % [lost, _assault_men0, _t - assault_t])







		var his: bool = assault_t >= 0.0 and house_set and _t - garrison_t > 1.5 and theirs_in_house() == 0\
		and _defenders_up() == 0
		if house_pulled and _pulled_t >= 0.0 and _t - _pulled_t >= 8.0:
			his = true
		if his:
			house_ours_t = _t
			want_reveal = false
			drill.inside = true
			_note("the house: his, %.0f s after his assault began%s; %d of his men standing" % [
				_t - assault_t if assault_t >= 0.0 else -1.0, " (their men pulled out)" if house_pulled else "", 
				m.watch.our_men().size()])



func pull_garrison(why: String) -> void :
	house_pulled = true
	_pulled_t = _t
	want_reveal = false
	_note("the house: their men ordered out (%s)" % why)
	var sqs: Array = _squads_at_house()
	for gsq in garrison:
		if _ok(gsq) and not sqs.has(gsq):
			sqs.append(gsq)
	if home_on:
		_go_home(sqs, "his assault on the house")

		_clear_keep = false
		_clear_until = _t + 12.0
		_clear_tick = 1.0
		var out: = _clear_house([])
		if clear_on:
			_note("the house: %d of theirs standing in it sent out of it by its far side" % out)
		return
	var b = house_b()
	for s in game.soldiers:
		if not _ok(s) or int(s.team) == team or s.dead or s.downed or s.surrendered or b == null\
		or not b.contains(s.global_position, 1.2):
			continue
		if s.brain != null and _ok(s.brain):
			s.brain.clear_order(true)
			if s.brain.squad != null and _ok(s.brain.squad):
				STAGE.withdraw(s.brain.squad, m.call("_rally_for", s.brain.squad))





func _squads_at_house() -> Array:
	var out: Array = []
	var b = house_b()
	if b == null:
		return out
	for s in game.soldiers:
		if not _ok(s) or int(s.team) == team or s.dead or s.downed or s.surrendered or not b.contains(s.global_position, 3.0):
			continue
		if s.brain != null and _ok(s.brain) and s.brain.squad != null and _ok(s.brain.squad) and not out.has(s.brain.squad):
			out.append(s.brain.squad)
	return out



func _home() -> Vector3:
	var hq: Vector3 = m.spots.get("enemy_hq", Vector3.INF)
	if hq == Vector3.INF:
		return Vector3.INF
	return STAGE._inside(game, _flat(hq) + STAGE._dir(trench.mid, hq) * HOME_BEHIND, 12.0)




func _go_home(sqs: Array, why: String, house_after: = false) -> void :
	var home: = _home()
	if not home_on or home == Vector3.INF:
		if house_after:
			_garrison()
		return

	_home_end()
	m.set("attack_home", true)
	_home_why = why
	_house_due = house_after
	for sq in sqs:
		if not _ok(sq) or (sq.alive() as Array).is_empty():
			continue
		_home_sqs.append(sq)
		_cease(sq)
		_send_home(sq, home)
		for b in sq.alive():
			if b.body != null and _ok(b.body) and not _homing.has(b.body):
				_homing.append(b.body)
	home_sent += _homing.size()
	_home_t0 = _t
	_home_until = _t + HOME_S
	_home_tick = HOME_EVERY
	_home_send_t = HOME_RESEND
	var put: = _home_pass()
	_note("%s is over: %d of theirs given the MOVE home to %s (%d of them within %.0f m of the house; %d put there at once, on ground he has not explored)" % [
		why, _homing.size() + put, _v(home), _home_near().size(), GONE_R, put])



func _cease(sq) -> void :
	for b in sq.alive():
		if _ok(b) and b.body != null and _ok(b.body) and not _ceased.has(b):
			DIRECT_STANCE.set_rule(b, DIRECT_STANCE.Rule.HOLD)
			_ceased.append(b)



func release() -> void :
	for b in _ceased:
		if _ok(b) and b.body != null and _ok(b.body):
			DIRECT_STANCE.set_rule(b, DIRECT_STANCE.Rule.FREE)
	_ceased.clear()



func _send_home(sq, home: Vector3) -> void :
	for b in sq.alive():
		if _ok(b) and b.body != null and _ok(b.body) and not b.body.downed and b.has_order():
			b.clear_order(true)
	sq.order_move(STAGE._free(game, home), Vector3.ZERO)


func _tick_home(delta: float) -> void :
	if _home_until < 0.0:
		return
	_home_tick -= delta
	if _home_tick > 0.0:
		return
	_home_tick = HOME_EVERY
	var home: = _home()
	_home_pass()
	_home_send_t -= HOME_EVERY
	if _home_send_t <= 0.0:
		_home_send_t = HOME_RESEND
		for sq in _home_sqs:
			if _ok(sq) and not (sq.alive() as Array).is_empty() and int(sq.cmd) != Squad.Cmd.MOVE\
			and _flat(sq.centre()).distance_to(home) > HOME_NEAR:
				_send_home(sq, home)
	if _t >= _home_until or (_t - _home_t0 >= 3.0 and _home_near().is_empty()):
		_home_end()




func _home_end() -> void :
	if _home_until < 0.0:
		return
	var took: = _t - _home_t0
	_home_until = -1.0
	var near: = _home_near()

	var due: = _house_due
	_house_due = false
	if due:
		_garrison()
	var gave: = 0
	var inside: = 0
	var sur = game.get("surrender")
	var a = game.get("arena")
	var waiting: = 0
	for s in near:
		if _holders.has(s):
			inside += 1
			continue
		if a != null and a.building_at(s.global_position, 3.0) != null:
			inside += 1
			continue

		if sur != null and home_gave_up + gave < HOME_GIVE_UP and not _busy(s):

			if near_prisoner_on and _his_nearest(s) > GIVE_UP_NEAR:
				if not _give_up_due.has(s):
					_give_up_due.append(s)
				waiting += 1
				continue
			if sur.force(s):
				gave += 1
				_keep_prisoner(s)
	var gone: = 0
	for s in _homing:
		if _ok(s) and not s.dead and not s.downed and not s.surrendered and not near.has(s):
			gone += 1
	home_gone += gone
	home_gave_up += gave
	home_stayed += near.size() - gave
	if gave > 0:
		prisoner_forced = true
	_note("%s: %.0f s on, %d of theirs gone past %.0f m of the house, %d gave up, %d still there (%d of them in a building or told to hold the house)" % [
		_home_why, took, gone, GONE_R, gave, near.size() - gave, inside])
	if waiting > 0:
		_note("%s: %d of them would give up, but no man of his is within %.0f m: they give up when one comes that near" % [
			_home_why, waiting, GIVE_UP_NEAR])
	_homing.clear()
	_home_sqs.clear()



func _his_nearest(s) -> float:
	var best: = INF
	var at: = _flat(s.global_position)
	for o in m.watch.our_men():
		if not _ok(o) or o.dead or o.downed or o.surrendered:
			continue
		best = minf(best, _flat(o.global_position).distance_to(at))
	return best



func _keep_prisoner(s) -> void :
	gave_up_near.append(snappedf(_his_nearest(s), 0.1))
	var sur = game.get("surrender")
	if near_prisoner_on and sur != null and sur.has_method("keep"):
		sur.keep(s)




func _tick_give_up(delta: float) -> void :
	if _give_up_due.is_empty():
		return
	_due_tick -= delta
	if _due_tick > 0.0:
		return
	_due_tick = DUE_EVERY
	var sur = game.get("surrender")
	var a = game.get("arena")
	var c: = _flat(house.at) if on() else Vector3.INF
	for s in _give_up_due.duplicate():
		if not _ok(s) or s.dead or s.downed or s.surrendered or home_gave_up >= HOME_GIVE_UP\
		or (c != Vector3.INF and _flat(s.global_position).distance_to(c) > GONE_R + 10.0):
			_give_up_due.erase(s)
			continue
		if s.carrier != null or _busy(s) or (a != null and a.building_at(s.global_position, 3.0) != null):
			continue
		var d: = _his_nearest(s)
		if d > GIVE_UP_NEAR or sur == null or not sur.force(s):
			continue
		_give_up_due.erase(s)
		home_gave_up += 1
		gave_up_late += 1
		prisoner_forced = true
		_keep_prisoner(s)
		_note("the prisoner: %s gave up as a man of his came %.0f m from him (%.0f m from the house)" % [
			s.name, d, _flat(s.global_position).distance_to(c) if c != Vector3.INF else -1.0])



func _home_near() -> Array:
	var out: Array = []
	if not on():
		return out
	var c: = _flat(house.at)
	for s in _homing:
		if _ok(s) and not s.dead and not s.downed and not s.surrendered and s.carrier == null\
		and _flat(s.global_position).distance_to(c) < GONE_R:
			out.append(s)
	return out




func _home_pass() -> int:
	var home: = _home()
	var put: = 0
	for s in _homing.duplicate():
		if not _ok(s) or s.dead:
			_homing.erase(s)
			continue
		if s.downed or s.surrendered or s.carrier != null:
			continue
		if _flat(s.global_position).distance_to(home) < HOME_NEAR:
			continue
		if (s as Node3D).visible or _busy(s):
			continue
		_put_home(s, home, homed + put)
		put += 1
	homed += put
	return put



func _busy(s) -> bool:
	var b = s.brain
	if b == null or not _ok(b):
		return true
	return String(b.state_name()) in ["TO CASUALTY", "DRAGGING", "REVIVING", "ESCORTING", "ROPE", "TO HATCH", "WITH THE HULL", 
		"HAND UP", "DOWN", "KIA"]


func _put_home(s, home: Vector3, k: int) -> void :
	var a: = TAU * float(k % 8) / 8.0
	var p: Vector3 = STAGE._free(game, home + Vector3(cos(a), 0.0, sin(a)) * (5.0 + 2.5 * float(k / 8)))
	var b = s.brain
	s.halt()
	if b != null and _ok(b):
		if b.cp != null:
			if b.cp.reserved_by == s:
				b.cp.reserved_by = null
			b.cp = null
	s.global_position = Vector3(p.x, 0.0, p.z)
	s.reset_physics_interpolation()


func _tick_tank() -> void :
	if tank_t < 0.0:
		return
	if tank_dead_t < 0.0 and ( not _ok(tank) or tank.dead):
		tank_dead_t = _t
		Vehicle.cook_always = false
		tank_cost = maxi(_up_at_tank - _rifles_up(), 0) if _up_at_tank >= 0 else -1
		_note("the tank: dead %.0f s after it was put down, %d rockets by his hand, %d misses%s; %d of his section off their feet since it came (%d up then)" % [
			_t - tank_t, maxi(int(CommandLayer.rockets_by_hand) - maxi(_rockets0, 0), 0), misses, 
			", cooked off" if _ok(tank) and bool(tank.get("cooked")) else "", tank_cost, _up_at_tank])

	if _alive_before_fall < 0 and house_down_t < 0.0 and house_shaking():
		_alive_before_fall = m.watch.our_men().size()
		in_at_condemn = ours_in_house(CLEAR_OF_HOUSE)
		if condemned_t < 0.0:
			condemned_t = _t
			_note("the house: failing by its own damage, %d of his men in it" % in_at_condemn)
		if in_at_condemn > 0:
			m.watch._moment("K02")
	if house_down() and house_down_t < 0.0:
		house_down_t = _t
		if _ok(tank) and tank.hull_direct != null:
			tank.hull_direct.shell_at = Vector3.INF
		if _alive_before_fall >= 0:
			crushed = maxi(_alive_before_fall - m.watch.our_men().size(), 0)
		_note("the house: down %.0f s after the tank's first shell, %d of his men in it when it was condemned, %d lost in the fall" % [
			_t - first_shell_t if first_shell_t >= 0.0 else -1.0, in_at_condemn, crushed])
	if not _ok(tank) or tank.dead:

		if house_down_t < 0.0 and condemned_t < 0.0 and _t - tank_t >= TANK_NO_SHOT_S:
			_condemn("no tank")
		return



	if float(tank.hp) > TANK_HP:
		tank.hp = TANK_HP
	if not tank_brake_on and _stood_t >= 0.0 and not bool(tank.tracks_dead):
		tank.call("_blow_tracks")
		mended += 1




	var warn_due: bool = _warn_aimed and warn_shell_t < 0.0
	if (_shell_t < 0.0 and not warn_due) or (house_down_t >= 0.0 and (at_t < 0.0 or not _ok(mrap) or mrap.dead)):
		_keep_loading()


	if tank_gun_on and house_down_t < 0.0 and (warn_due or _shell_t >= 0.0) and tank.hull_direct != null\
	and tank.hull_direct.shell_at != Vector3.INF and _t - _relay_t >= RELAY_S:
		_relay_t = _t
		var mz0: Vector3 = tank.call("_muzzle_point")
		if not _still_on_wall(mz0, tank.hull_direct.shell_at):
			var sp: = _seen_point(warn_due)
			if sp != Vector3.INF:
				tank.hull_direct.shell_at = sp
				relaid += 1
				_note("the tank: laid again on a point its gun sees, %s" % _warn_room)


	if gun_log and house_down_t < 0.0 and (warn_due or (_shell_t >= 0.0 and shells == 0)) and _t - _gun_log_t >= 2.0:
		_gun_log_t = _t
		var aim: Vector3 = tank.get("_forced_aim")
		var mz: Vector3 = tank.call("_muzzle_point")
		var sees: bool = aim != Vector3.INF and bool(tank.call("_sees_point", mz, aim))
		var bad_friend: bool = aim != Vector3.INF and bool(HULL_GUNNERY.endangers(tank, mz, aim))
		_note("gun: shell_at %s, aim %s, reload %.1f, laid %.1f, sees %s, a friend in it %s, rounds %s" % [
			_v(tank.hull_direct.shell_at) if tank.hull_direct != null else "-", _v(aim), float(tank.get("_reload_t")), 
			float(tank.get("_laid_t")), sees, bad_friend, 
			str(tank.hull_ammo.shells) if tank.hull_ammo != null else "?"])

	if tank_seen_t < 0.0 and _t - tank_t > 1.0:
		_seen_n = _seen_n + 1 if (tank as Node3D).visible else 0
		if _seen_n >= 4:
			tank_seen_t = _t
			_note("the tank: seen %.0f s after it was put down, %.0f m from his trench" % [_t - tank_t, 
				_flat(tank.global_position).distance_to(trench.mid)])

	var rl: = float(tank.get("_reload_t"))
	if rl > _reload_last + 1.0 and _shell_t >= 0.0 and house_down_t < 0.0:
		shells += 1
		if first_shell_t < 0.0:
			first_shell_t = _t
		_note("the tank: shell %d on the house, %.0f s after it was free to" % [shells, _t - _shell_t])
	elif rl > _reload_last + 1.0 and _warn_aimed and warn_shell_t < 0.0 and house_down_t < 0.0:

		warn_shell_t = _t
		_note("the tank: its first round into the house %.1f s after it stopped (%s)" % [_t - _stood_t, _warn_room])
		if tank.hull_direct != null:
			var again: = _seen_point(false) if tank_gun_on else Vector3.INF
			tank.hull_direct.shell_at = again if again != Vector3.INF else STAGE.shell_point(house_b(), tank.global_position)
	_reload_last = rl

	if _told_t < 0.0:
		var said0: Dictionary = m.watch._said
		if (said0.has("K01") or said0.has("K01x")) and not (m.voice.busy() and String(m.voice.line).begins_with("K01")):
			_told_t = _t
	var d: = _flat(tank.global_position).distance_to(tank_stand)
	if _stood_t < 0.0 and tank_brake_on:


		_tank_best = minf(_tank_best, d)
		var late2: bool = _t - tank_t >= maxf(TANK_STAND_S, _tank_way / 1.3 + 20.0)
		var stuck2: bool = _t - _drive_t0 >= 14.0 and _flat(tank.global_position).distance_to(_tank_from) < 6.0

		if stuck2 and _reput_n < REPUT_MAX and tank_seen_t < 0.0 and not (tank as Node3D).visible:
			_tried_from.append(_tank_from)
			var again: Vector3 = STAGE.tank_from(game, team, tank_stand, trench.mid, _tried_from)
			if again != Vector3.INF:
				_reput_n += 1
				var was: = _tank_from
				tank.global_position = Vector3(again.x, tank.global_position.y, again.z)
				tank.reset_physics_interpolation()
				tank.order_to(tank_stand)
				_tank_from = _flat(again)
				_tank_way = _tank_from.distance_to(tank_stand)
				_drive_t0 = _t
				_tank_best = INF
				_note("the tank: could not move from %s in 14 s, unseen: put down again at %s, %.0f m from its stand (%d of %d)" % [
					_v(was), _v(again), _tank_way, _reput_n, REPUT_MAX])
				return
		var leaving2: bool = _tank_best < TANK_NEARED and d > _tank_best + TANK_AWAY
		var still: bool = absf(float(tank.get("_speed"))) < STILL_V
		if still and _still_from < 0.0:
			_still_from = _t
		elif not still:
			_still_from = -1.0
		var rested: bool = still and _still_from >= 0.0 and _t - _still_from >= STILL_S and d <= TANK_NEARED
		if (d <= STAND_R and still) or rested or late2 or stuck2 or leaving2:
			_tank_why = "on its stand" if d <= STAND_R else ("still near it" if rested else ("its time is up" if late2\
			else ("it cannot move" if stuck2 else "it was going on past it")))
			if d > STAND_R:
				tank.order_to(tank.global_position)
			_stood_t = _t
			_note("the tank: stopped %.0f s after it was put down, %.0f m from its stand, %.0f m from his trench (%s; braked, its tracks on)" % [
				_t - tank_t, d, _flat(tank.global_position).distance_to(trench.mid), _tank_why])
			var put2: = _tank_put_place()
			if put2 != Vector3.INF:
				_put_tank(put2)
		return
	if _stood_t < 0.0:

		if _track_t < 0.0:


			var late: bool = _t - tank_t >= maxf(TANK_STAND_S, _tank_way / 1.3 + 20.0)

			var stuck: bool = _t - tank_t >= 14.0 and _flat(tank.global_position).distance_to(_tank_from) < 6.0
			_tank_best = minf(_tank_best, d)
			var leaving: bool = _tank_best < TANK_NEARED and d > _tank_best + TANK_AWAY
			if d <= TANK_TRACK_R or late or stuck or leaving:
				_track_t = _t
				tank.shed_track(0, tank.global_position, true)
				_tank_why = "its time is up" if late else ("it cannot move" if stuck else ("it was going on past it" if leaving else "near its stand"))
				_note("the tank: throws a track %.0f s after it was put down, %.0f m from its stand (%s; its nearest to it %.0f m)" % [
					_t - tank_t, d, _tank_why, _tank_best])
		elif bool(tank.tracks_dead) or _t - _track_t >= TANK_TRACK_S:
			if not bool(tank.tracks_dead):
				tank.call("_blow_tracks")
			_stood_t = _t
			_note("the tank: stopped %.0f s after it was put down, %.0f m from its stand, %.0f m from his trench" % [
				_t - tank_t, d, _flat(tank.global_position).distance_to(trench.mid)])
			var put: = _tank_put_place()
			if put != Vector3.INF:
				_put_tank(put)
		return


	if house_down_t >= 0.0:
		return
	if _shell_t < 0.0:

		if tank.hull_direct != null and tank.hull_direct.shell_at == Vector3.INF:
			tank.hull_direct.shell_at = STAGE.shell_point(house_b(), tank.global_position)




		if ((_told_t >= 0.0 and (_t - _told_t >= SHELL_GRACE or ours_in_house(CLEAR_OF_HOUSE) == 0))
				and ( not tank_gun_on or warn_shell_t >= 0.0)) or _t - _stood_t >= TANK_TOLD_MAX:
			_shell_t = _t
			_note("the tank: free to shell the house %.0f s after it stopped, %.0f s after he was told, %d of his men in it" % [
				_t - _stood_t, _t - _told_t if _told_t >= 0.0 else -1.0, ours_in_house(CLEAR_OF_HOUSE)])
		elif tank_gun_on and warn_shell_t < 0.0 and _t - _stood_t >= WARN_S:

			if not _warn_aimed:
				_warn_aimed = true
				if tank.hull_direct != null:
					var seen: = _seen_point(true)
					tank.hull_direct.shell_at = seen if seen != Vector3.INF else _warn_point()
				_note("the tank: laid for its first round %.0f s after it stopped, %s" % [_t - _stood_t, _warn_room])


				m.call("_glide", _flat(house.at).lerp(_flat(tank.global_position), 0.25), false)
		else:
			_keep_loading()
		return
	if house_down_t >= 0.0:
		return
	if condemned_t < 0.0:
		if shells + (1 if warn_shell_t >= 0.0 else 0) >= TANK_SHELLS:
			_condemn("its second shell")
		elif first_shell_t >= 0.0 and _t - first_shell_t >= TANK_SECOND_S:
			_condemn("%.0f s after its first shell" % TANK_SECOND_S)
		elif first_shell_t < 0.0 and _t - _shell_t >= TANK_NO_SHOT_S:
			_condemn("no shell in %.0f s of being told" % TANK_NO_SHOT_S)





func _seen_point(empty_room: bool) -> Vector3:
	var b = house_b()
	if b == null or not _ok(tank):
		return Vector3.INF
	var mz: Vector3 = tank.call("_muzzle_point")
	var r: Rect2 = b.rect
	var tp: = Vector2(tank.global_position.x, tank.global_position.z)
	var floor_y: float = float(b.centre.y)
	var walls: Array = []
	if tp.x < r.position.x:
		walls.append([Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y), Vector2(-1, 0)])
	if tp.x > r.end.x:
		walls.append([Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), Vector2(1, 0)])
	if tp.y < r.position.y:
		walls.append([Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), Vector2(0, -1)])
	if tp.y > r.end.y:
		walls.append([Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), Vector2(0, 1)])
	var men: Array = m.watch.our_men()
	var mid: = r.get_center()
	var best: = Vector3.INF
	var best_s: = INF
	var best_n: = 0
	for w in walls:
		for i in 7:
			var q: Vector2 = (w[0] as Vector2).lerp(w[1], (float(i) + 0.5) / 7.0) + (w[2] as Vector2) * 0.45

			var inward: Vector2 = q - (w[2] as Vector2) * 1.2
			var n: = 0
			for room in b.rooms:
				if (room.rect as Rect2).grow(0.3).has_point(inward):
					for s in men:
						if _ok(s) and not s.dead and (room.rect as Rect2).grow(0.4).has_point(Vector2(s.global_position.x, s.global_position.z)):
							n += 1
					break
			for h in [1.4, 1.1, 1.8]:
				var p: = Vector3(q.x, floor_y + h, q.y)
				if not _wall_sees(mz, p, w[2] as Vector2):
					continue

				var off: float = Geometry2D.get_closest_point_to_segment(q, tp, mid).distance_to(q)
				var sc: float = off + (1000.0 * float(n) if empty_room else 0.0)
				if sc < best_s:
					best_s = sc
					best = p
					best_n = n
				break
	if best != Vector3.INF:
		_warn_room = "a point on its wall its gun sees, %d of his men in the room behind it, %.0f m from the tank" % [best_n, 
			Vector2(best.x, best.z).distance_to(tp)]
	return best







func _wall_sees(mz: Vector3, p: Vector3, n: Vector2) -> bool:
	var into: = Vector3(p.x - n.x * 1.0, p.y, p.z - n.y * 1.0)
	var q: = PhysicsRayQueryParameters3D.create(mz, into, Soldier.LAYER_WORLD)
	var ex = tank.get("_ray_exclude")
	if ex is Array:
		q.exclude = ex
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return false
	var nn: Vector3 = hit.get("normal", Vector3.UP)
	var hp: Vector3 = hit.get("position", into)
	return absf(nn.y) < 0.45 and Vector2(hp.x, hp.z).distance_to(Vector2(p.x, p.z)) < 1.2



func _drop() -> void :
	if not drop_lesson_on or _drop_tried:
		return
	_drop_tried = true
	var sd = SupplyDrops.i
	if not SupplyDrops.on or sd == null or not is_instance_valid(sd) or not sd.has_method("deal_near"):
		_note("the supply drop: none to call (the drops are off)")
		return
	var near: Vector3 = m.call("_men_centre")
	var d = sd.deal_near(near, DROP_R_MIN, DROP_R_MAX, DROP_HOLD)
	if d == null:
		_note("the supply drop: no open ground near his men")
		return
	drop_id = int(d.id)
	drop_at = d.at
	_note("the supply drop: called down at %s, %.0f m from his men, %d supply, %.0f s to hold" % [_v(d.at), 
		_flat(d.at).distance_to(_flat(near)), int(d.value), float(d.hold_s)])



func _my_drop():
	var sd = SupplyDrops.i
	if sd == null or not is_instance_valid(sd) or drop_id < 0:
		return null
	for d in sd.drops:
		if int(d.id) == drop_id:
			return d
	return null




func _still_on_wall(mz: Vector3, p: Vector3) -> bool:
	var b = house_b()
	if b == null:
		return bool(tank.call("_sees_point", mz, p))
	var r: Rect2 = b.rect
	var n: = Vector2.ZERO
	if absf(p.x - (r.position.x - 0.45)) < 0.2:
		n = Vector2(-1, 0)
	elif absf(p.x - (r.end.x + 0.45)) < 0.2:
		n = Vector2(1, 0)
	elif absf(p.z - (r.position.y - 0.45)) < 0.2:
		n = Vector2(0, -1)
	elif absf(p.z - (r.end.y + 0.45)) < 0.2:
		n = Vector2(0, 1)
	if n == Vector2.ZERO:
		return bool(tank.call("_sees_point", mz, p))
	return _wall_sees(mz, p, n)




func _warn_point() -> Vector3:
	var b = house_b()
	var from: Vector3 = tank.global_position
	if b == null:
		return Vector3.INF
	var best = null
	var best_s: = INF
	var men: Array = m.watch.our_men()
	for room in b.rooms:
		var rr: Rect2 = room.rect
		var n: = 0
		for s in men:
			if _ok(s) and not s.dead and rr.grow(0.4).has_point(Vector2(s.global_position.x, s.global_position.z)):
				n += 1
		var near: = Vector2(clampf(from.x, rr.position.x, rr.end.x), clampf(from.z, rr.position.y, rr.end.y))
		var sc: float = Vector2(from.x, from.z).distance_to(near) + 1000.0 * float(n)
		if sc < best_s:
			best_s = sc
			best = room
	if best == null:
		_warn_room = "the house's near wall (no rooms)"
		return STAGE.shell_point(b, from)
	var r: Rect2 = best.rect
	var p: = Vector3(clampf(from.x, r.position.x, r.end.x), 0.0, clampf(from.z, r.position.y, r.end.y))
	var out: = _flat(from) - p
	out = out.normalized() if out.length() > 0.5 else Vector3.FORWARD
	var q: = p + out * 0.45
	_warn_room = "a room with %d of his men in it, %.0f m from the tank" % [int(best_s / 1000.0), Vector2(from.x, from.z).distance_to(Vector2(q.x, q.z))]
	return Vector3(q.x, 1.4, q.z)


func _condemn(why: String) -> void :
	condemned_t = _t
	in_at_condemn = ours_in_house(CLEAR_OF_HOUSE)
	_alive_before_fall = m.watch.our_men().size()
	var fr = _frame()
	if fr != null and int(fr.state) == BuildingFrame.State.SOUND:
		fr.condemn()
		game.call("_condemn_building", int(house.i))
		_note("the house: condemned (%s), %d of his men in it" % [why, in_at_condemn])
	else:
		_note("the house: already failing by its own damage (%s), %d of his men in it" % [why, in_at_condemn])
	if in_at_condemn > 0:
		m.watch._moment("K02")


func _tick_at() -> void :
	if at_t < 0.0:
		return
	if not at_out:
		if _ok(mrap) and not mrap.dead:
			var d: = _flat(mrap.global_position).distance_to(mrap_stop)
			var slow: bool = absf(float(mrap.get("_speed"))) < 0.3 and _t - at_t > 5.0
			if not _unloaded and (d <= MRAP_ARRIVE_R or (slow and d < 24.0) or _t - at_t >= MRAP_MAX_S):
				_unloaded = true
				_unload_t = _t
				var toward: Vector3 = tank.global_position if _ok(tank) else house.at
				if mrap.bay != null:
					mrap.bay.unload(toward)
				_note("the AT team %d: out of the MRAP %.0f s after it set off, %.0f m from its stop" % [at_teams, _t - at_t, d])
		elif _ok(mrap) and mrap.dead and not mrap_lost:
			mrap_lost = true
			mrap_lost_t = _t
			m.watch._moment("R08")
			_note("the AT team %d: the MRAP killed %.0f s after it set off, its men %s" % [at_teams, _t - at_t, 
				"out" if _unloaded else "still aboard"])
		if _ok(at_sq):
			var live: Array = at_sq.alive()
			var riding: = 0
			for b in live:
				if b.body != null and b.body.carrier != null:
					riding += 1
			if riding == 0 and (_unloaded or mrap_lost or not _ok(mrap)):
				at_out = true



				var by_door: bool = _unloaded and _ok(mrap) and not mrap.dead


				var from: Vector3 = _flat(mrap.global_position) if by_door else _flat(at_sq.centre())
				var seat: Vector3 = _flat(tank.global_position) if _ok(tank) and not tank.dead else Vector3.INF
				var short: bool = seat != Vector3.INF and into_reach(from, seat).distance_to(from) > 1.0
				if not _at_sent and not live.is_empty() and (by_door or short):
					_at_sent = true
					var to: Vector3 = from + STAGE._dir(from, trench.mid) * AT_STEP if by_door else from
					if at_fire != Vector3.INF:
						to = at_fire
					var why: = "to the place it fires from" if at_fire != Vector3.INF else "toward his trench"
					if seat != Vector3.INF and into_reach(to, seat).distance_to(to) > 1.0:
						to = into_reach(to, seat)
						why = "into a rocket's reach of the tank (%.0f m from it)" % to.distance_to(seat)


					var across: = Vector3( - (to - from).normalized().z, 0.0, (to - from).normalized().x)
					var k: = 0
					for ab in live:
						if ab.body != null and _ok(ab.body):
							var spot: Vector3 = STAGE._free(game, to + across * (float(k) - 1.0) * 3.0)



							if CommandRows.reach_on:
								DirectControl.set_on(ab, true)
								DirectControl.send(ab, spot, null)
							else:
								ab.take_order(spot, null, 4.0, false, SoldierBrain.OrderKind.MOVE)
							k += 1
					_note("the AT team %d: sent on %.0f m %s, to %s" % [at_teams, to.distance_to(from), why, _v(to)])





				if CommandRows.reach_on and not live.is_empty():
					for ab in live:
						DirectControl.set_on(ab, true)
					_note("the AT team %d: held where it was sent by his hand (%d of %d under DIRECT CONTROL)" % [at_teams, 
						DirectControl.men_of(live).size(), live.size()])
		else:
			at_out = true

	if at_out and _ok(mrap) and mrap.dead and not mrap_lost:
		mrap_lost = true
		mrap_lost_t = _t
		m.watch._moment("R08")
		_note("the AT team %d: the MRAP killed %.0f s after its doors opened, its men out" % [at_teams, _t - _unload_t])
	if mrap_lost and tank_dead_t < 0.0 and _t - mrap_lost_t < 40.0 and m.voice.busy():
		m.watch.keep_moment("R08")
	if tank_dead_t >= 0.0:
		return

	var fired: = int(CommandLayer.rockets_by_hand) - maxi(_rockets0, 0)
	if fired > hits + misses and _rocket_t < 0.0:
		_rocket_t = _t
	if _rocket_t >= 0.0 and _t - _rocket_t >= MISS_S:
		_rocket_t = -1.0
		misses = fired - hits
		m.watch._moment("R04")

	if at_out and STAGE.rocket_men(at_sq).is_empty() and at_teams < AT_TEAMS_MAX:
		if _again_t < 0.0:
			_again_t = _t
			m.watch._moment("R06")
			_note("the AT team %d: no rocket man with a round left" % at_teams)
		elif _t - _again_t >= AT_AGAIN_S:
			_at_team()



func _rifles_up() -> int:
	var n: = 0
	for s in m.watch.our_men():
		if s.brain == null or not _at_sqs.has(s.brain.squad):
			n += 1
	return n




func _tick_gun(delta: float) -> void :
	if not _ok(tank) or tank.dead:
		return
	if _gun_free:

		if tank_gun_on and tank.hull_direct != null:
			if _ok(mrap) and not mrap.dead:
				tank.hull_direct.shell_at = mrap.global_position + Vector3.UP * 1.2
			elif house_down_t >= 0.0:
				tank.hull_direct.shell_at = Vector3.INF
		return
	if at_t < 0.0:

		if gun_idle_hold and house_down_t >= 0.0:
			gun_idle_s += delta
			_keep_loading()
		return
	if not _ok(mrap) or mrap.dead:
		_gun_free = true
		return
	if _unloaded:
		var near: = 0
		if _ok(at_sq):
			var hull: = _flat(mrap.global_position)
			for b in at_sq.alive():
				if b.body != null and _ok(b.body) and not b.body.dead\
				and (b.body.carrier != null or _flat(b.body.global_position).distance_to(hull) < MRAP_CLEAR_R):
					near += 1
		if near == 0 or _t - _unload_t >= MRAP_CLEAR_S:
			_gun_free = true
			_note("the tank: its gun is its own again %.0f s after the AT team's doors opened (%d of them within %.0f m of the MRAP), kept %.0f s" % [
				_t - _unload_t, near, MRAP_CLEAR_R, gun_held_s])
			return
	gun_held_s += delta
	_keep_loading()

















static var digger_back_on: bool = not UserArgs.args.has("--tutorialnodigger")
static var gun_idle_hold: bool = not UserArgs.args.has("--tutorialgunidle")

var diggers_given: = 0
var gun_idle_s: = 0.0

const DIGGER_CLEAR: = 8.0


func _digger_back() -> void :
	if not digger_back_on or not DiggerWork.enabled or m.watch.vehicle(Vehicle.Kind.EXCAVATOR) != null:
		return
	var hq: Fob = m.watch.hq()
	if hq == null:
		return
	var c: = _flat(hq.global_position)
	var toward: Vector3 = m.spots.get("enemy_hq", Vector3.INF)
	var fwd: Vector3 = STAGE._dir(c, toward) if toward != Vector3.INF else STAGE._dir(c, trench.mid if on() else c + Vector3.FORWARD)

	var at: = Vector3.INF
	for turn in [0.0, 0.7, -0.7, 1.4, -1.4, 2.1, -2.1, PI]:
		var p: Vector3 = _flat(hq.approach_point(c + fwd.rotated(Vector3.UP, float(turn)) * 200.0, Fob.HULL_CLEAR))
		var clear: = true
		for v in game.vehicles:
			if _ok(v) and _flat(v.global_position).distance_to(p) < DIGGER_CLEAR:
				clear = false
				break
		if clear:
			at = p
			break
	if at == Vector3.INF:
		at = STAGE._free(game, _flat(hq.approach_point(c + fwd * 200.0, Fob.HULL_CLEAR)))
	var d: Vehicle = game.spawn_rts_vehicle(m.team, at, Vehicle.Kind.EXCAVATOR)
	if d != null:
		diggers_given += 1
		_note("his digger was gone as a step asked for it: another beside his HQ at %s (%d given)" % [_v(at), diggers_given])
	else:
		_note("his digger was gone as a step asked for it, and none could be put down at %s" % _v(at))















static var fire_line_on: bool = not UserArgs.args.has("--tutorialoldatspot")

const FIRE_PAD: = 5.0

const FIRE_NEAR: = 10.0
const FIRE_NEAR_PAD: = 2.5

const FIRE_STEP_DEG: = 8.0
const FIRE_STEPS: = 9
const FIRE_R_MIN: = 78.0
const FIRE_R_MAX: = 105.0

var at_fire: = Vector3.INF
var at_fire_turn: = 0.0






const AT_REACH_PAD: = 10.0




func at_reach() -> float:
	return CommandRows.hull_reach( not _ok(tank) or tank.dead or CommandRows.is_still(tank)) - AT_REACH_PAD




func into_reach(p: Vector3, seat: Vector3) -> Vector3:
	var w: = _flat(p)
	var t: = _flat(seat)
	var most: = at_reach()
	if w.distance_to(t) <= most:
		return w
	return t + (w - t).normalized() * most








const TANK_BEHIND: = 15.0



func _tank_from_arg() -> Vector3:
	for a in UserArgs.args:
		var arg: = String(a)
		if arg.begins_with("--tutorialtankfrom="):
			var xz: = arg.trim_prefix("--tutorialtankfrom=").split(",")
			if xz.size() == 2:
				return Vector3(float(xz[0]), 0.0, float(xz[1]))
	return Vector3.INF



func _tank_put_place() -> Vector3:
	for a in UserArgs.args:
		var arg: = String(a)
		if arg.begins_with("--tutorialtankbehind="):
			var xz: = arg.trim_prefix("--tutorialtankbehind=").split(",")
			if xz.size() == 2:
				return Vector3(float(xz[0]), 0.0, float(xz[1]))
		elif arg == "--tutorialtankbehind":
			return _flat(house.at) + STAGE._dir(_at_old_place(), house.at) * TANK_BEHIND
	return Vector3.INF



func _at_old_place() -> Vector3:
	var net = game.get("supply")
	var gate: Vector3 = m.spots.get("hq", _flat(trench.mid))
	if net != null and team < (net.gates as Array).size() and (net.gates[team] as Vector3) != Vector3.INF:
		gate = net.gates[team]
	var stop: Vector3 = STAGE._inside(game, _flat(trench.mid) + STAGE._dir(trench.mid, m.spots.get("hq", gate)) * STAGE.MRAP_BEHIND, 20.0)
	return stop + STAGE._dir(stop, trench.mid) * AT_STEP


func _put_tank(to: Vector3) -> void :
	tank.global_position = Vector3(to.x, tank.global_position.y, to.z)
	tank.reset_physics_interpolation()
	_note("the tank: PUT at %s for the check (--tutorialtankbehind), %.0f m from the house, %.0f m from %s where his AT team was always sent" % [
		_v(to), _flat(to).distance_to(_flat(house.at)), _flat(to).distance_to(_at_old_place()), _v(_at_old_place())])



func fire_clear(from: Vector3, to: Vector3) -> bool:
	var ar = game.get("arena")
	if ar == null:
		return true
	var a: = _flat(from)
	var b: = _flat(to)
	var n: = maxi(int(ceil(a.distance_to(b) / 1.5)), 1)
	for i in n + 1:
		var q: = a.lerp(b, float(i) / float(n))
		var pad: = FIRE_NEAR_PAD if q.distance_to(b) < FIRE_NEAR else FIRE_PAD
		for bd in ar.buildings:
			if bd != null and bd.contains(q, pad):
				return false
	return true







func fire_spot(want: Vector3, at: Vector3) -> Vector3:
	var w: = _flat(want)
	var t: = _flat(at)
	if fire_clear(w, t):
		return w
	var most: = at_reach()
	var r: = clampf(w.distance_to(t), minf(FIRE_R_MIN, most), minf(FIRE_R_MAX, most))
	var out: = (w - t).normalized()
	var ours: Vector3 = STAGE._dir(t, trench.mid)
	var home: Vector3 = _flat(m.spots.get("hq", trench.mid))
	for k in range(1, FIRE_STEPS + 1):
		var best: = Vector3.INF
		var best_d: = INF
		for way in [-1.0, 1.0]:
			var d: Vector3 = out.rotated(Vector3.UP, deg_to_rad(FIRE_STEP_DEG * float(k)) * float(way))
			if d.dot(ours) < 0.2:
				continue
			var c: Vector3 = t + d * r
			if STAGE._inside(game, c, 12.0).distance_to(c) > 0.5 or not STAGE._off_houses(game, c, 6.0):
				continue
			if not fire_clear(c, t):
				continue
			if c.distance_to(home) < best_d:
				best_d = c.distance_to(home)
				best = c
		if best != Vector3.INF:
			return best
	return Vector3.INF



func _keep_loading() -> void :
	if float(tank.get("_reload_t")) < GUN_HOLD_TOP - 1.0:
		tank.set("_reload_t", GUN_HOLD_TOP)
	_reload_last = float(tank.get("_reload_t"))



func _tick_fresh() -> void :
	if fresh >= FRESH_MAX or _t - _fresh_t < 8.0 or at_t >= 0.0 or not bool(m.call("fight_on")):
		return
	if not m.watch.our_squads().is_empty():
		return
	fresh += 1
	_fresh_t = _t
	var at: = STAGE._inside(game, _flat(trench.mid) + STAGE._dir(trench.mid, m.spots.get("hq", trench.mid)) * FRESH_BEHIND, 20.0)
	var sq = game.spawn_squad_card(team, STAGE._free(game, at), CommandLayer.Tool.SQ_RIFLES)
	if sq != null:


		for fb in sq.alive():
			if fb.body != null and _ok(fb.body) and fb.body.cls != null and int(fb.body.cls.kind) == SoldierClass.Kind.ROCKET:
				fb.body.rockets = 0
		m.watch._moment("C07")
		_note("a fresh squad (%d) after his was lost" % fresh)

		if fresh >= 2 and garrison_t >= 0.0 and house_ours_t < 0.0 and not house_pulled:
			pull_garrison("his squad lost twice")





func cond(c: String) -> int:
	match c:
		"has_ground":
			return int(on())
		"trench_in":
			var n: = 0
			for s in m.watch.our_men():
				if s.brain != null and s.brain.in_trench():
					n += 1
			return int(n >= mini(3, maxi(m.watch.our_men().size(), 1)))
		"attack_met":

			if m.watch.done("attack_over"):
				return 1
			if float(m.watch._t) - float(m.watch.attack_t0) < ATTACK_MET_S:
				return 0
			if m.watch.attack_contact():
				return 1
			for sq in m.attackers:
				if not _ok(sq):
					continue
				for b in sq.alive():
					if b.body != null and _ok(b.body) and (b.body as Node3D).visible:
						return 1
			return 0
		"enemy_fixing":
			return int(_half(Squad.Order.BASE_OF_FIRE).size() >= 2)
		"enemy_flanking":
			return int(_half(Squad.Order.MANOEUVRE).size() >= 2)
		"enemy_split":
			return int(cond("enemy_fixing") == 1 and cond("enemy_flanking") == 1)
		"house_assault_on":
			return int(assault_t >= 0.0 or house_ours_t >= 0.0 or house_down())
		"house_ours":
			return int(house_ours_t >= 0.0 or house_down())
		"house_open":

			var rv = game.get("roof_view")
			return int(house_down() or (rv != null and is_instance_valid(rv) and bool(rv.is_open(house_b()))))
		"drops_on":

			return int(drop_lesson_on and SupplyDrops.on and SupplyDrops.i != null and is_instance_valid(SupplyDrops.i)
				and SupplyDrops.i.has_method("deal_near"))
		"drop_down":

			if _drop_tried and drop_id < 0:
				return 1
			var dd = _my_drop()
			return int((dd != null and bool(dd.down)) or cond("drop_ours") == 1 or (drop_id >= 0 and dd == null))
		"drop_ours":
			if SupplyDrops.i == null or not is_instance_valid(SupplyDrops.i) or drop_id < 0:
				return int(_drop_tried and drop_id < 0)
			var lt: Array = SupplyDrops.i.last_taken
			return int(int(lt[0]) == drop_id and int(lt[1]) == team)
		"at_the_house":



			if house_ours_t >= 0.0 or house_down():
				return 1
			if bool(drill.stack) or bool(drill.frag) or bool(drill.inside):
				return 1
			return int(ours_in_house(AT_HOUSE_R) > 0)
		"house_held":



			if house_down():
				return 1
			var hb = house_b()
			var told: = 0
			for s in m.watch.our_men():
				if s.brain != null and s.brain.order_house == hb:
					told += 1
			return int(hb != null and told >= mini(3, maxi(m.watch.our_men().size(), 1)) and ours_in_house(1.0) >= 1)
		"house_lost":
			return int( not house_down() and ours_in_house() == 0 and theirs_in_house() > 0)
		"fortified":
			return int(fortified)
		"tank_seen":
			return int(tank_seen_t >= 0.0 or tank_dead_t >= 0.0 or house_down_t >= 0.0)
		"out_of_house":
			return int(house_down() or ours_in_house(CLEAR_OF_HOUSE) == 0)
		"house_down":
			return int(house_down())
		"men_in_house":
			return int( not house_down() and ours_in_house(CLEAR_OF_HOUSE) > 0)
		"men_crushed":
			return int(crushed > 0)
		"at_out":
			return int(at_out or tank_dead_t >= 0.0)
		"mrap_lost":
			return int(mrap_lost)
		"prisoner_taken":
			return int(_prisoner_now() != null)
		"house_set":
			return int(house_set or house_down())
		"tank_dead":
			return int(tank_t >= 0.0 and tank_dead_t >= 0.0)
		"tank_alive":
			return int(_ok(tank) and not tank.dead)
		"on_play":


			for sq in m.watch.our_squads():
				if not _at_sqs.has(sq) and sq.assault != null and int(sq.assault.pick) != AssaultPlay.Play.DEFAULT:
					return 1
			return 0
	return -1



func _half(order: int) -> Array:
	var out: Array = []
	for sq in m.attackers:
		if not _ok(sq):
			continue
		for b in sq.alive():
			if b.body == null or not _ok(b.body) or not (b.body as Node3D).visible:
				continue
			if int(sq.orders.get(b, Squad.Order.FOLLOW)) == order:
				out.append(b.body)
	return out


func _centre(bodies: Array) -> Vector3:
	var c: = Vector3.ZERO
	for s in bodies:
		c += s.global_position
	return _flat(c / float(maxi(bodies.size(), 1)))





func drill_ticks() -> Array:
	return [["FIRE", bool(drill.fire)], ["STACK", bool(drill.stack)], ["GRENADE", bool(drill.frag)], ["INSIDE", bool(drill.inside)]]



func place(what: String) -> Vector3:
	match what:
		"trench0":
			return _flat(trench.mid) if on() else Vector3.INF
		"house":
			return _flat(house.at) if on() else Vector3.INF
		"trench_front":

			return _flat(trench.mid).lerp(_flat(house.at), 0.22) if on() else Vector3.INF
		"tank":
			if _ok(tank) and not tank.dead:
				return _flat(tank.global_position).lerp(_flat(house.at), 0.5)
			return _flat(house.at) if on() else Vector3.INF
		"mrap":
			if _ok(mrap):
				return _flat(mrap.global_position)
			return mrap_stop
		"at_team":
			if _ok(at_sq) and not (at_sq.alive() as Array).is_empty():
				return _flat(at_sq.centre())
			return mrap_stop
		"prisoner":
			var pr = _prisoner_now()
			return _flat(pr.global_position) if pr != null else Vector3.INF
		"drop":
			return _flat(drop_at) if drop_at != Vector3.INF else Vector3.INF
	return Vector3.INF



func _prisoner_now():
	var from: Vector3 = m.call("_men_centre")
	var best = null
	var best_d: = INF
	for s in game.soldiers:
		if _ok(s) and int(s.team) != team and s.surrendered and not s.dead:
			var d: = _flat(s.global_position).distance_to(from)
			if d < best_d:
				best_d = d
				best = s
	return best



func world(what: String, out: Array) -> bool:
	match what:
		"drop":
			if drop_at != Vector3.INF and cond("drop_ours") == 0:
				out.append({"t": "ring", "id": "drop", "at": drop_at, "r": 8.0})
				out.append({"t": "pin", "id": "drop:pin", "at": drop_at, "word": "SUPPLY DROP"})
			return true
		"trench0":
			if on():
				out.append({"t": "road", "id": "trench0", "path": PackedVector3Array([trench.a, trench.mid, trench.b])})
				out.append({"t": "pin", "id": "trench0:pin", "at": trench.mid, "word": "TRENCH"})
		"house":
			if on() and not house_down():
				var theirs: = house_ours_t < 0.0 and garrison_t >= 0.0
				out.append({"t": "ring", "id": "house", "at": house.at, "r": float(house.r) + 3.0, "red": theirs})
				out.append({"t": "pin", "id": "house:pin", "at": house.at, "word": "ENEMY" if theirs else "HOUSE", "red": theirs})
		"house_danger":

			if on() and not house_down():
				out.append({"t": "ring", "id": "house:danger", "at": house.at, "r": float(house.r) + CLEAR_OF_HOUSE, "red": true})
				out.append({"t": "pin", "id": "house:danger:pin", "at": house.at, "word": "GET CLEAR", "red": true})
		"house_far":

			if on() and not house_down():
				out.append({"t": "pin", "id": "house:pin", "at": house.at, "word": "ENEMY", "red": true})
		"enemy_fire":
			var f: = _half(Squad.Order.BASE_OF_FIRE)
			if f.size() >= 2:
				out.append({"t": "pin", "id": "enemy:fire", "at": _centre(f), "word": "FIRE", "red": true})
		"enemy_move":
			var mv: = _half(Squad.Order.MANOEUVRE)
			if mv.size() >= 2:
				out.append({"t": "pin", "id": "enemy:move", "at": _centre(mv), "word": "MOVE", "red": true})
		"tank":
			if _ok(tank) and not tank.dead and (tank as Node3D).visible:
				out.append({"t": "ring", "id": "tank", "at": tank.global_position, "r": 5.5, "red": true})
				out.append({"t": "pin", "id": "tank:pin", "at": tank.global_position, "word": "TANK", "red": true})
		"mrap":
			if _ok(mrap) and not mrap.dead and not at_out:
				out.append({"t": "ring", "id": "mrap", "at": mrap.global_position, "r": 4.6})
				out.append({"t": "pin", "id": "mrap:pin", "at": mrap.global_position, "word": "AT TEAM"})
		"at_team":
			if _ok(at_sq):
				for b in at_sq.alive():
					if b.body != null and _ok(b.body) and b.body.carrier == null:
						out.append({"t": "dot", "id": "man:%d" % b.body.get_instance_id(), "at": b.body.global_position, "r": 0.9})
		"prisoner":
			var pr = _prisoner_now()
			if pr != null and (pr as Node3D).visible:
				out.append({"t": "ring", "id": "prisoner", "at": pr.global_position, "r": 1.6})
				out.append({"t": "pin", "id": "prisoner:pin", "at": pr.global_position, "word": "PRISONER"})
		_:
			return false
	return true


func _note(s: String) -> void :
	m.call("_note", s)



func summary() -> Dictionary:
	return {"ground": on(), "laid": laid, "trench_n": int(trench.get("n", 0)), "house_d": float(house.get("d", -1.0)), 
		"assault_s": house_ours_t - assault_t if house_ours_t >= 0.0 and assault_t >= 0.0 else -1.0, 
		"pulled": house_pulled, "shells": shells, 
		"fall_s": house_down_t - first_shell_t if house_down_t >= 0.0 and first_shell_t >= 0.0 else -1.0, 
		"in_at_condemn": in_at_condemn, "crushed": crushed, 
		"tank_s": tank_dead_t - tank_t if tank_dead_t >= 0.0 else -1.0, "at_teams": at_teams, "misses": misses, 
		"mrap_lost": mrap_lost, "mrap_lost_out": mrap_lost and _unloaded, "gun_held_s": snappedf(gun_held_s, 0.1), 
		"gun_idle_s": snappedf(gun_idle_s, 0.1), "diggers_given": diggers_given, "fire_turn": snappedf(at_fire_turn, 1.0), 
		"tank_cost": tank_cost, "tank_mg_out": tank_mg_out, "house_def0": house_def0, "ceased": _ceased.size(), "cleared": cleared, "home_sent": home_sent, "home_gone": home_gone, "home_gave_up": home_gave_up, "home_stayed": home_stayed, "homed": homed, 
		"assault_men0": _assault_men0, "counter_lost": counter_lost, "mended": mended, 
		"fresh": fresh, 


		"warn_shell_s": snappedf(warn_shell_t - _stood_t, 0.1) if warn_shell_t >= 0.0 and _stood_t >= 0.0 else -1.0, 
		"tracks_off": bool(tank.tracks_dead) if _ok(tank) else false, "gave_up_near": gave_up_near, 
		"gave_up_late": gave_up_late}
