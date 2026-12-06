class_name RtsAir
extends RefCounted







































enum Lift{COLLECT, RUN, DROP, DONE, ABORTED}
const LIFT_NAME: = ["COLLECT", "RUN", "DROP", "DONE", "ABORTED"]


const COLLECT_TIMEOUT: = 80.0



const COLLECT_PATIENCE: = 40.0
const COLLECT_MIN: = 3

const LIFT_TIMEOUT: = 170.0

const ENOUGH: = 0.6

const NEAR: = 14.0


const FLANK_OFF: = 90.0
const KEEP_OFF: = 90.0

const LOOK_NEAR: = 30.0

const RUN_LIFE: = 40.0








static var patrol_on: = not UserArgs.args.has("--oldairidle")
const PATROL_EVERY: = 40.0
const PATROL_R: = 420.0
const PATROL_AA_R: = 110.0

const RTS_AIR_TASK: = preload("res://scripts/logistics/rts_air_task.gd")

const RTS_STRIKE: = preload("res://scripts/logistics/rts_strike_plan.gd")
var tasker = null
var strike_plan = null

var cmd: RtsCommander = null

var _patrol_t: = {}
var _patrols: = 0

var game: Node = null
var net: SupplyNet = null

var pictures: = {}


var _lift: = {}

var _order: = {}

var _look: = {}

var _looking: = {}

var _run: = {}
var _sorties: = 0
var _drops: = 0

var _roofs: = 0
var _looks: = 0
var _runs: = 0
var _aborts: = 0


func setup(g: Node, n: SupplyNet) -> void :
	game = g
	net = n





func plan(team: int, _p: CommanderPersonality, _attacks: Array, _squads: Array) -> void :
	if game == null:
		return
	_advance_lifts(team)
	_plan_strike(team)

	if RTS_STRIKE.on and not Net.puppet():
		var spic: RtsPicture = pictures.get(team)
		if spic != null:
			strike().note(team, spic)
	var run: Dictionary = _run.get(team, {})
	if not run.is_empty() and _now() - float(run. when ) > RUN_LIFE:
		_run.erase(team)
		run = {}
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player\
		or v.heli == null or not SupplyNet.mine(game, v):
			continue
		var id: = v.get_instance_id()
		if _lift.has(id):
			continue
		if v.heli.down() or v.heli.damaged():
			continue



		if not run.is_empty() and not v.heli.dry() and not _looking.has(id)\
		and v.heli.door_gun == null:
			var target = _run_target(team, run.at)
			if target != null and v.attack(target):
				_order[id] = _now()
				_runs += 1
				_run.erase(team)
				run = {}
				continue

		if _looking.has(id):
			var at: Vector3 = _looking[id]
			if v.global_position.distance_to(at) <= LOOK_NEAR:
				_looking.erase(id)
				if v.heli.pad != Vector3.INF:
					v.order_to(v.heli.pad)
					_order[id] = _now()
			continue
		var want: Vector3 = _look.get(team, Vector3.INF)
		if want != Vector3.INF and idle(v):
			_look.erase(team)
			_looking[id] = want
			v.order_to(want)
			_order[id] = _now()
			_looks += 1
			continue



		if RTS_AIR_TASK.on and cmd != null and cmd.brain != null:
			if task().step(team, v):
				continue
		elif patrol_on and cmd != null and cmd.brain != null and v.heli.door_gun == null\
		and idle(v) and _now() - float(_patrol_t.get(team, - INF)) >= PATROL_EVERY:
			var prey = _patrol_target(team, v)
			if prey != null and v.attack(prey):
				if patrol_hold_on and _best_held:
					v.heli.range_attack = true
					_held_range += 1
				_patrol_t[team] = _now()
				_order[id] = _now()
				_patrols += 1
				continue
		_default(v)















const STRIKE_KNOT: = 5
const STRIKE_KNOT_R: = 32.0
const STRIKE_CLEAR: = 60.0
const STRIKE_GAP: = 75.0
const STRIKE_LANE: = 150.0



const STRIKE_TURNS: = [0.0, -35.0, 35.0, -70.0, 70.0, -110.0, 110.0]
const FLAK_BEFORE: = 520.0
const FLAK_AFTER: = 300.0

const STRIKE_HEADROOM: = 140.0
static var ai_strikes: = not UserArgs.args.has("--noaistrikes")
var _strike_t: = {}





func strike_buy_wanted(team: int) -> bool:
	if not ai_strikes or not Bomber.enabled or net == null or game == null:
		return false
	if net.strikes_ready(team) > 0:
		return false
	var pad = net.producer(team, Facility.Kind.HELIPAD, false)
	if pad == null or pad.queued() > 0:
		return false
	if net.fob_count(team) < 2:
		return false

	if RTS_STRIKE.on and not strike().due(team):
		return false
	return net.balance(team) >= RtsSettings.cost(CommandLayer.Tool.AIRSTRIKE) + STRIKE_HEADROOM


func _plan_strike(team: int) -> void :
	if not ai_strikes or not Bomber.enabled or net == null or Net.puppet():
		return
	if net.strikes_ready(team) <= 0:
		return
	if _now() - float(_strike_t.get(team, - INF)) < STRIKE_GAP:
		return
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		return

	var knot: = strike().knot_for_call(team, pic) if RTS_STRIKE.on else _strike_knot(team, pic)
	if knot == Vector3.INF:
		return



	if STRIKE_RUN_IN.on:
		_plan_run_in(team, pic, knot)
		return
	_plan_turned(team, pic, knot)








func _plan_turned(team: int, pic: RtsPicture, knot: Vector3) -> void :
	var inward: = Vector3.FORWARD
	if game.has_method("inward_of"):
		inward = game.inward_of(team)
	var flak: = _flak_seen(pic)
	var best_from: = Vector3.INF
	var best_to: = Vector3.INF
	var best_clear: = - INF



	var eyes: bool = STRIKE_EYES.required(game)
	for turn: float in STRIKE_TURNS:
		var bearing: = inward.rotated(Vector3.UP, deg_to_rad(turn))
		var from: = knot - bearing * STRIKE_LANE * 0.5
		if eyes and STRIKE_EYES.first_only:
			from = _seen_start(team, knot, bearing)
			if from == Vector3.INF:
				continue
		var to: = from + bearing * STRIKE_LANE
		if not _lane_clear(team, from, to):
			continue
		var clear: = _flak_clear(flak, knot, bearing) - absf(turn) * 0.05
		if clear > best_clear + 1.0:
			best_clear = clear
			best_from = from
			best_to = to
	if best_from == Vector3.INF:
		return


	if clicks_on:
		var near_path: = _flak_on_run_in(flak, best_from, best_to)
		if near_path >= RUN_IN_FLAK_HOLD:
			run_in_held[team] = int(run_in_held.get(team, 0)) + 1
			_strike_t[team] = _now() - STRIKE_GAP * 0.5
			if game.get("_log") == true:
				print("[rts] %s's strike held: %d anti-air seen on its best run-in" % [
					Game.TEAM_NAME[team % Game.TEAM_NAME.size()], near_path])
			return
	if game.has_method("call_airstrike") and game.call_airstrike(team, best_from, best_to):
		_strike_t[team] = _now()
		if not flak.is_empty() and game.get("_log") == true:
			print("[rts] %s's strike turned off %d anti-air seen: %.0f m clear" % [
				Game.TEAM_NAME[team % Game.TEAM_NAME.size()], flak.size(), best_clear])



const STRIKE_RUN_IN: = preload("res://scripts/logistics/strike_run_in.gd")
const STRIKE_EYES: = preload("res://scripts/logistics/strike_eyes.gd")


const RUN_IN_FLAK_R: = 200.0

const RUN_IN_FLAK_HOLD: = 2

var run_in_held: = {}


static var clicks_on: bool = not UserArgs.args.has("--oldstrikeclick")





func _seen_start(team: int, knot: Vector3, bearing: Vector3) -> Vector3:
	for k in [3, 2, 1, 0]:
		var p: = knot - bearing * STRIKE_LANE * float(k) / 6.0
		if STRIKE_EYES.sees(game, team, Vector3(p.x, 0.0, p.z)):
			return Vector3(p.x, 0.0, p.z)
	return Vector3.INF





func _flak_on_run_in(flak: Array[Vector3], from: Vector3, to: Vector3) -> int:
	if flak.is_empty():
		return 0
	var half: float = float(game.arena.half) if game.get("arena") != null else 300.0
	var entry: = Bomber.start_of(from, to, half)
	var ab: = Vector3(from.x - entry.x, 0.0, from.z - entry.z)
	var n: = 0
	for p in flak:
		var t: = clampf(Vector3(p.x - entry.x, 0.0, p.z - entry.z).dot(ab) / maxf(ab.length_squared(), 1.0), 0.0, 1.0)
		var q: = entry + ab * t
		if Vector2(p.x - q.x, p.z - q.z).length() < RUN_IN_FLAK_R:
			n += 1
	return n






func _plan_run_in(team: int, pic: RtsPicture, knot: Vector3) -> void :
	var bearing: Vector3 = STRIKE_RUN_IN.heading(game, team, knot)
	var entry: Vector3 = STRIKE_RUN_IN.entry(game, team)
	var flak: = _flak_seen(pic)
	var near_path: = 0
	for p in flak:
		var ab: = Vector3(knot.x - entry.x, 0.0, knot.z - entry.z)
		var t: = clampf(Vector3(p.x - entry.x, 0.0, p.z - entry.z).dot(ab) / maxf(ab.length_squared(), 1.0), 0.0, 1.0)
		var q: = entry + ab * t
		if Vector2(p.x - q.x, p.z - q.z).length() < RUN_IN_FLAK_R:
			near_path += 1
	if near_path >= RUN_IN_FLAK_HOLD:
		run_in_held[team] = int(run_in_held.get(team, 0)) + 1
		_strike_t[team] = _now() - STRIKE_GAP * 0.5
		if game.get("_log") == true:
			print("[rts] %s's strike held: %d anti-air seen on its run-in" % [
				Game.TEAM_NAME[team % Game.TEAM_NAME.size()], near_path])
		return
	for length: float in [STRIKE_LANE, Bomber.GAP_MIN * float(Bomber.PAYLOAD - 1)]:
		var from: = knot - bearing * length * 0.5
		var to: = knot + bearing * length * 0.5
		if not _lane_clear(team, from, to):
			continue
		if STRIKE_EYES.required(game) and not STRIKE_EYES.all_seen(game, team, STRIKE_EYES.aims_of(from, to)):
			continue
		if game.has_method("call_airstrike") and game.call_airstrike(team, from, to):
			_strike_t[team] = _now()
			if game.get("_log") == true:
				print("[rts] %s's strike called in from home: %.0f m lane, %d anti-air seen near its run-in" % [
					Game.TEAM_NAME[team % Game.TEAM_NAME.size()], length, near_path])
			return





func _strike_knot(team: int, pic: RtsPicture) -> Vector3:
	var best: = Vector3.INF
	var best_n: = STRIKE_KNOT - 1
	var contacts: = pic.contact_list()
	for c in contacts:
		var e = c.get("enemy")
		if e == null or not is_instance_valid(e):
			continue
		var n: = 0
		for o in contacts:
			if (o.pos as Vector3).distance_to(c.pos) < STRIKE_KNOT_R:
				n += 1
		for h in pic.hull_list():
			var v = h.get("v")
			if v != null and is_instance_valid(v) and not (v as Vehicle).dead\
			and (h.at as Vector3).distance_to(c.pos) < STRIKE_KNOT_R:
				n += 2
		if n > best_n:
			best_n = n
			best = c.pos
	return best




func _flak_seen(pic: RtsPicture) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for h in pic.hull_list():
		var k: = int(h.get("kind", -1))
		if k == Vehicle.Kind.SAM or (k >= 0 and k < Vehicle.ROLE.size() and Vehicle.ROLE[k] == Vehicle.Kind.TECHNICAL):
			out.append(h.at)
	for c in pic.contact_list():
		var e = c.get("enemy")
		if e is Soldier and is_instance_valid(e) and (e as Soldier).cls != null\
		and int((e as Soldier).cls.kind) == SoldierClass.Kind.MANPADS:
			out.append(c.pos)
	return out




func _flak_clear(flak: Array[Vector3], knot: Vector3, bearing: Vector3) -> float:
	if flak.is_empty():
		return 1000000.0
	var a: = knot - bearing * FLAK_BEFORE
	var ab: = bearing * (FLAK_BEFORE + FLAK_AFTER)
	var best: = INF
	for p in flak:
		var t: = clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var q: = a + ab * t
		best = minf(best, Vector2(p.x - q.x, p.z - q.z).length())
	return best




func _lane_clear(team: int, from: Vector3, to: Vector3) -> bool:
	var aims: = Bomber.lane_points(from, to)
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.team != team:
			continue
		for a in aims:
			if s.global_position.distance_to(a) < STRIKE_CLEAR:
				return false
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team:
			continue
		for a in aims:
			if v.global_position.distance_to(a) < STRIKE_CLEAR:
				return false
	for f in net.fobs:
		if not is_instance_valid(f) or f.team != team:
			continue
		for a in aims:
			if f.global_position.distance_to(a) < STRIKE_CLEAR:
				return false
	return true





func can_lift(v: Vehicle) -> bool:
	return v != null and is_instance_valid(v) and v.heli != null and v.bay != null\
	and int(Helicopter.airframe().capacity(v.kind)) > 0





func lift_unit(team: int) -> int:
	var f: = Game.faction_of(team)
	for k in Faction.ROSTER[clampi(f, 0, Faction.ROSTER.size() - 1)]:
		if Vehicle.ROLE[int(k)] == Vehicle.Kind.HIND\
		and int(Helicopter.airframe().capacity(int(k))) > 0:
			return int(k)
	return -1




func separate_lift(team: int) -> bool:
	var lift: = lift_unit(team)
	return lift >= 0 and lift != Faction.hull_for(Game.faction_of(team), 
		Vehicle.Kind.HIND, 0, true)



func lifters(team: int) -> int:
	return _count_air(team, true)



func gunships(team: int) -> int:
	return _count_air(team, false)


func _count_air(team: int, lift: bool) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.heli != null\
		and (int(Helicopter.airframe().capacity(v.kind)) > 0) == lift:
			n += 1
	for f in net.facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != Facility.Kind.HELIPAD:
			continue
		for u in (f.queue as Array):
			if not SupplyNet.aircraft_unit(int(u)):
				continue

			var k: = int(u)
			if k == Vehicle.Kind.HIND:
				k = Faction.hull_for(Game.faction_of(team), Vehicle.Kind.HIND, 0, true)
			if (int(Helicopter.airframe().capacity(k)) > 0) == lift:
				n += 1
	return n



func idle_lifter(team: int) -> Vehicle:
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.player and idle(v)\
		and can_lift(v) and SupplyNet.mine(game, v):
			return v
	return null


func idle(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or v.heli == null:
		return false
	if v.heli.airborne() or v.heli.damaged() or v.heli.down():
		return false
	if v.heli.dry() or _lift.has(v.get_instance_id()):
		return false
	if v.bay != null and (v.bay.aboard() > 0 or v.bay.has_claims()):
		return false
	return not v.heli.has_orders()



func idle_aircraft(team: int) -> Vehicle:
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.player and idle(v) and SupplyNet.mine(game, v):
			return v
	return null










func commanded(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or v.heli == null or v.player:
		return false
	return true




var _recalled: = {}
const RECALL_HOLD: = 60.0




func recall(team: int) -> bool:
	if _now() - float(_recalled.get(team, -999.0)) < RECALL_HOLD:
		return false
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player\
		or v.heli == null or v.heli.down():
			continue

		if not can_lift(v):
			continue
		var id: = v.get_instance_id()
		if _lift.has(id) or _looking.has(id):
			continue
		if v.heli.pad == Vector3.INF:
			continue
		v.heli.held = true
		v.heli.land(v.heli.pad)
		_order[id] = _now()
		_recalled[team] = _now()
		_held[id] = _now()
		return true
	return false



var _held: = {}



func _default(v: Vehicle) -> void :
	var id: = v.get_instance_id()
	if _held.has(id) and _now() - float(_held[id]) > RECALL_HOLD:
		_held.erase(id)
		v.heli.held = false
	if not v.heli.airborne():
		return
	if v.heli.has_orders() or v.heli.dry():
		return
	if v.heli.pad != Vector3.INF:
		v.heli.land(v.heli.pad)
		_order[id] = _now()


func request_look(team: int, at: Vector3) -> void :
	_look[team] = at






func _patrol_target(team: int, v: Vehicle):
	_best_held = false
	var pic: RtsPicture = pictures.get(team)
	if pic == null or cmd == null or cmd.brain == null:
		return null
	var intel: RtsIntel = cmd.brain.intel
	var from: Vector3 = v.global_position
	var best = null
	var best_s: = INF
	for h in pic.hull_list():
		var hd: Dictionary = h
		var t = hd.get("v")
		if t == null or not is_instance_valid(t) or (t as Vehicle).dead\
		or bool(hd.get("heli", false)):
			continue
		var at: Vector3 = hd.at
		var d: float = from.distance_to(at)
		if d > PATROL_R or _flak_near(team, intel, at) or Surrender.holds_fire(game, team, at, 15.0):
			continue
		var held: = _held_near(team, intel, at)
		var sc: float = d * (0.6 if (t as Vehicle).is_soft_skin() else 1.0) * (PATROL_HELD_K if held else 1.0)
		if sc < best_s:
			best_s = sc
			best = t
			_best_held = held
	if best != null:
		return best
	for id in pic.sheds:
		var m: Dictionary = pic.sheds[id]
		var o = instance_from_id(id)
		if o == null or not is_instance_valid(o) or float(o.hp) <= 0.0 or int(o.team) == team:
			continue
		var at2: Vector3 = m.at
		var d2: float = from.distance_to(at2)
		if d2 > PATROL_R or _flak_near(team, intel, at2) or Surrender.holds_fire(game, team, at2, 15.0):
			continue
		var held2: = _held_near(team, intel, at2)
		var sc2: float = d2 * (PATROL_HELD_K if held2 else 1.0)
		if sc2 < best_s:
			best_s = sc2
			best = o
			_best_held = held2
	return best













static var patrol_hold_on: = not UserArgs.args.has("--oldairpatrolhold")
const PATROL_HOLD_MEN: = 4.0
const PATROL_HELD_K: = 1.6

var _held_skips: = 0
var _held_range: = 0
var _best_held: = false


func _held_near(team: int, intel: RtsIntel, at: Vector3) -> bool:
	if not patrol_hold_on:
		return false
	var R: = RtsEstimator.Role
	var mix: Dictionary = intel.near(team, at, PATROL_AA_R).get("mix", {})
	var men: = 0.0
	for role in [R.INF, R.MG, R.AT, R.DMR]:
		men += float(mix.get(role, 0.0))
	if men >= PATROL_HOLD_MEN or float(mix.get(R.AT, 0.0)) >= 1.0:
		_held_skips += 1
		return true
	return false


func _flak_near(team: int, intel: RtsIntel, at: Vector3) -> bool:
	var R: = RtsEstimator.Role
	if int(intel.hulls_near(team, PackedVector3Array([at]), PATROL_AA_R, 0.3, [R.AA_HULL]).n) > 0:
		return true
	var nb: Dictionary = intel.near(team, at, PATROL_AA_R)
	return float((nb.mix as Dictionary).get(R.AA_MAN, 0.0)) >= 0.5


func request_run(team: int, at: Vector3) -> void :
	_run[team] = {"at": at, "when": _now()}


func _run_target(team: int, at: Vector3):
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		return null
	var best = null
	var best_d: = 70.0
	for h in pic.hull_list():
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead:
			continue
		if (v as Vehicle).heli != null and (v as Vehicle).heli.airborne():
			continue

		if Surrender.holds_fire(game, team, h.at, 15.0):
			continue
		var d: float = (h.at as Vector3).distance_to(at)
		if d < best_d:
			best_d = d
			best = v
	if best != null:
		return best
	var best_n: = 1
	for c in pic.contact_list():
		var e = c.get("enemy")
		if e == null or not is_instance_valid(e) or (c.pos as Vector3).distance_to(at) > 60.0:
			continue
		if Surrender.holds_fire(game, team, c.pos, 15.0):
			continue
		var n: = 0
		for o in pic.contact_list():
			if (o.pos as Vector3).distance_to(c.pos) < 14.0:
				n += 1
		if n > best_n:
			best_n = n
			best = e
	return best






func start_lift(team: int, v: Vehicle, sq, objective: Vector3, drop: Vector3) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or v.heli == null\
	or v.bay == null or sq == null or not is_instance_valid(sq):
		return false
	if not can_lift(v):
		return false
	if _lift.has(v.get_instance_id()) or not idle(v):
		return false
	v.heli.held = false
	_held.erase(v.get_instance_id())



	var roof: = RoofDrop.near_roof(game, drop, objective, RtsSettings.i().ai_roof_drop, v.kind)
	if roof != Vector3.INF:
		drop = roof
		_roofs += 1
	var wp: = _flank_waypoint(team, sq.centre(), drop)
	_lift[v.get_instance_id()] = {"squad": sq, "objective": objective, "drop": drop, 
		"stage": Lift.COLLECT, "since": _now(), "started": _now(), "wp": wp, 
		"leg": 0, "team": team, "roof": roof != Vector3.INF}
	_sorties += 1
	return true



func lift_stage(v: Vehicle) -> int:
	if v == null or not is_instance_valid(v):
		return -1
	var st: Dictionary = _lift.get(v.get_instance_id(), {})
	return int(st.get("stage", -1)) if not st.is_empty() else -1


func lifting(sq) -> bool:
	for id in _lift:
		if _lift[id].squad == sq:
			return true
	return false


func _advance_lifts(team: int) -> void :
	for id in _lift.keys():
		var st: Dictionary = _lift[id]
		if int(st.team) != team:
			continue
		var v: Vehicle = instance_from_id(id) as Vehicle
		var sq = st.squad
		var now: = _now()
		if v == null or not is_instance_valid(v) or v.dead or v.heli == null\
		or v.heli.down() or sq == null or not is_instance_valid(sq)\
		or sq.alive().is_empty() or now - float(st.started) > LIFT_TIMEOUT:
			_abort(id, v, st)
			continue

		if v.heli.damaged() and int(st.stage) != Lift.DROP and v.heli.airborne():
			if v.bay.aboard() > 0:
				v.bay.unload(st.objective)
				st.stage = Lift.DROP
				st.since = now
				_lift[id] = st
				continue
			_abort(id, v, st)
			continue


		if bool(st.get("shot", false)) and int(st.stage) == Lift.RUN and v.heli.airborne()\
		and (v.heli.evade == null or not v.heli.evade.active()):
			if v.bay.aboard() > 0:
				v.bay.unload(st.objective)
				st.stage = Lift.DROP
				st.since = now
				_lift[id] = st
				continue
			_abort(id, v, st)
			continue
		match int(st.stage):
			Lift.COLLECT:
				if now - float(st.since) > COLLECT_TIMEOUT:
					_abort(id, v, st)
					continue
				var want: int = maxi(1, int(ceil(float(sq.alive().size()) * ENOUGH)))
				if now - float(st.since) > COLLECT_PATIENCE and v.bay.aboard() >= COLLECT_MIN:
					want = mini(want, v.bay.aboard())
				if v.bay.aboard() >= want:
					v.bay.release_claims()
					st.stage = Lift.RUN
					st.since = now
					st.leg = 0
					v.order_to(st.wp)
					_order[id] = now
				else:
					for m in sq.alive():
						if m.body.carrier == null:
							v.bay.order_aboard(m.body)
			Lift.RUN:
				var goal: Vector3 = st.wp if int(st.leg) == 0 else st.drop
				var here: Vector3 = v.global_position


				var roofed: bool = int(st.leg) == 1 and bool(st.get("roof", false))
				if roofed and (v.heli.state == Helicopter.State.ROPING or v.bay.aboard() == 0):
					st.stage = Lift.DROP
					st.since = now
				elif not roofed and Vector2(goal.x - here.x, goal.z - here.z).length() <= NEAR:
					if int(st.leg) == 0:
						st.leg = 1
						_run_to_drop(v, st)
						_order[id] = now
					else:
						v.bay.unload(st.objective)
						st.stage = Lift.DROP
						st.since = now
				elif not v.heli.has_orders():
					if int(st.leg) == 1:
						_run_to_drop(v, st)
					else:
						v.order_to(goal)
					_order[id] = now
			Lift.DROP:
				if v.bay.aboard() == 0 and not v.bay.rope_active():
					_drops += 1
					st.stage = Lift.DONE
					st.since = now

					var target = _run_target(team, st.objective)
					if target != null and not v.heli.dry():
						v.attack(target)
					elif v.heli.pad != Vector3.INF:
						v.order_to(v.heli.pad)
					_order[id] = now
				elif now - float(st.since) > 40.0:


					v.bay.unload(st.objective)
					st.since = now
					st.stage = Lift.DONE if v.bay.aboard() == 0 else Lift.DROP
			Lift.DONE:

				_lift.erase(id)
		if _lift.has(id):
			_lift[id] = st





func _run_to_drop(v: Vehicle, st: Dictionary) -> void :
	if bool(st.get("roof", false)) and v.deliver(st.drop, st.objective):
		return
	st.roof = false
	v.order_to(st.drop)


func _abort(id: int, v: Vehicle, st: Dictionary) -> void :
	_aborts += 1
	if v != null and is_instance_valid(v) and v.bay != null:
		if v.bay.aboard() > 0:
			v.bay.unload(st.get("objective", Vector3.INF))
		else:
			v.bay.release_claims()
	if v != null and is_instance_valid(v) and v.heli != null and not v.heli.down():
		if v.heli.pad != Vector3.INF and v.bay != null and v.bay.aboard() == 0:
			v.order_to(v.heli.pad)
	st.stage = Lift.ABORTED
	_lift[id] = st

	call_deferred("_forget", id)


func _forget(id: int) -> void :
	_lift.erase(id)




func _flank_waypoint(team: int, from: Vector3, drop: Vector3) -> Vector3:
	var along: = drop - from
	along.y = 0.0
	if along.length_squared() < 1.0:
		return drop
	var dir: = along.normalized()
	var perp: = Vector3( - dir.z, 0.0, dir.x)
	var mid: = from + along * 0.55
	var pic: RtsPicture = pictures.get(team)
	var best: = mid + perp * FLANK_OFF
	var best_score: = - INF
	var half: float = game.arena.half - 10.0 if game.arena != null else 100.0
	for side: float in [1.0, -1.0]:
		var wp: Vector3 = mid + perp * (FLANK_OFF * side)
		wp.x = clampf(wp.x, - half, half)
		wp.z = clampf(wp.z, - half, half)
		var score: = 0.0
		if pic != null:
			for c in pic.contact_list():
				var d: float = (c.pos as Vector3).distance_to(wp)
				if d < KEEP_OFF:
					score -= (KEEP_OFF - d) * float(c.conf)
			for wid in pic.works:
				var w: Dictionary = pic.works[wid]
				if String(w.kind) == "nest":
					var d2: float = (w.at as Vector3).distance_to(wp)
					if d2 < KEEP_OFF:
						score -= (KEEP_OFF - d2) * 0.8
		if score > best_score:
			best_score = score
			best = wp
	return best


func _now() -> float:
	return float(SimClock.ms()) * 0.001












static var aa_note_on: bool = not UserArgs.args.has("--noaiairthreat")
var _shot_at: = 0


func fired_on(v: Vehicle, by: Vehicle) -> void :
	if not aa_note_on or v == null or by == null or not is_instance_valid(v) or not is_instance_valid(by):
		return
	var pic: RtsPicture = pictures.get(v.team)
	if pic == null:
		return
	pic.note_hull_report(by)
	_shot_at += 1
	if v.player:
		return
	var id: = v.get_instance_id()
	_looking.erase(id)

	if _lift.has(id) and int((_lift[id] as Dictionary).stage) == Lift.RUN:
		(_lift[id] as Dictionary)["shot"] = true
	if tasker != null:
		tasker.shot_at(id)
	if game != null and game.get("_log") == true:
		print("[air] %s's %s shot at by %s at %v: in its picture, the aircraft out" % [
			Game.TEAM_NAME[v.team % Game.TEAM_NAME.size()], v.name, by.name, by.global_position.round()])




func summary(team: int) -> String:
	var s: = ""
	for id in _lift:
		var st: Dictionary = _lift[id]
		if int(st.team) == team:
			s += " lift:%s@%.0fs" % [LIFT_NAME[int(st.stage)], _now() - float(st.since)]
	if _sorties + _looks + _runs + _aborts + _patrols + _held_skips > 0:
		s += " sorties=%d drops=%d roofs=%d looks=%d runs=%d aborts=%d patrols=%d held=%d range=%d" % [
			_sorties, _drops, _roofs, _looks, _runs, _aborts, _patrols, _held_skips, _held_range]
	if _shot_at > 0:
		s += " shot_at=%d" % _shot_at
	if tasker != null:
		s += tasker.summary()
	if strike_plan != null:
		s += strike_plan.summary(team)
	return s



func task() -> RtsAirTask:
	if tasker == null:
		tasker = RTS_AIR_TASK.new()
		tasker.setup(self)
	return tasker



func strike() -> RtsStrikePlan:
	if strike_plan == null:
		strike_plan = RTS_STRIKE.new()
		strike_plan.setup(self)
	return strike_plan
