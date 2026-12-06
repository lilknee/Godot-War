class_name RtsFires
extends RefCounted



















































const PREP_FAR: = 95.0




const PREP_NEAR: = 46.0


const PREP_MEMORY: = 45.0







const BATTERY_MEMORY: = 70.0


const IDLE_BEFORE_MOVE: = 26.0


const REPOSITION_GAP: = 55.0



const STANDOFF: = 0.62

const RTS_TOS: = preload("res://scripts/logistics/rts_tos.gd")

const RTS_SCUD: = preload("res://scripts/logistics/rts_scud.gd")

const EXP_V2: = preload("res://scripts/logistics/exp_v2.gd")

var game: Node = null
var net: SupplyNet = null


var pictures: = {}



var _seen_batteries: = {}

var _prepped: = {}


var _idle: = {}
var _moved: = {}

var _missions: = 0
var _preps: = 0
var _cb: = 0
var _armour: = 0

var _on_units: = 0
var _moves: = 0


func setup(g: Node, n: SupplyNet) -> void :
	game = g
	net = n








func plan(team: int, p: CommanderPersonality, assaults: Array) -> void :
	if game == null or p == null:
		return
	var now: = _now()
	_remember_batteries(team, now)
	_remember_standing(team, now)
	_forget(_prepped, now, PREP_MEMORY)

	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player or not SupplyNet.mine(game, v):
			continue
		if not v.is_battery() or v.launcher == null:
			continue



		v.launcher.reserve_rounds = p.grad_hold
		if not v.launcher.ready():




			continue





		var frac: float = _draw_fraction(v)
		var thin: float = p.thin_ammo if RtsBrain.ammo_brain_on else -1.0
		if frac < thin:
			var rc = game.get("rts_commander")
			if rc != null and rc.brain != null:
				rc.brain._stat(team, "fires_held")

		if EXP_V2.barrage_fire(self, v, team, now):
			_missions += 1
			continue






		if v.launcher is ScudLauncher:
			if frac >= thin and RTS_SCUD.plan(self, v, assaults, now):
				_missions += 1
				continue



			if not (v.launcher as ScudLauncher).busy():
				_consider_move(v, team, now)
			continue
		if v.launcher is TosLauncher:
			if frac >= thin and RTS_TOS.plan(self, v, assaults, now):
				_missions += 1
				continue
			_consider_move(v, team, now)
			continue
		if _fire_counter_battery(v, p, now):
			continue
		if frac >= thin and _fire_prep(v, p, assaults, now):
			continue
		if frac >= thin * 0.5 and _fire_armour(v, now):
			continue
		_consider_move(v, team, now)





func _draw_fraction(v: Vehicle) -> float:
	if net == null:
		return 1.0
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != v.team or not f.built or f.hp <= 0.0:
			continue
		var d: float = v.global_position.distance_squared_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best.ammo_fraction() if best != null else 1.0










func _fire_counter_battery(v: Vehicle, p: CommanderPersonality, now: float) -> bool:
	if not p.counter_battery:
		return false
	var best: = Vector3.INF
	var best_d: = INF
	for id in _seen_batteries:
		var m: Dictionary = _seen_batteries[id]
		if m.team == v.team or now - float(m. when ) > BATTERY_MEMORY:
			continue
		if v.launcher.refusal(m.at) != "":
			continue


		if Surrender.holds_fire(game, v.team, m.at, _hold_r(v)):
			continue
		var d: float = v.global_position.distance_to(m.at)
		if d < best_d:
			best_d = d
			best = m.at
	if best == Vector3.INF:
		return false




	HowitzerFuze.ask(v.launcher, false)
	if not v.launcher.fire_mission(best, GradLauncher.SHEAF_MIN):
		HowitzerFuze.drop(v.launcher)
		return false
	_missions += 1
	_cb += 1
	return true




static func _hold_r(v: Vehicle) -> float:
	if v.launcher is TosLauncher:
		return float(v.launcher.min_sheaf()) + TosRocket.T_LETHAL + 10.0
	var heavy: bool = v.launcher is HeavyArtilleryLauncher

	return float(v.launcher.min_sheaf()) * float(v.launcher.spread_k())\
	+ (HeavyArtilleryShell.BLAST if heavy else GradRocket.BLAST) + 10.0









func _remember_batteries(team: int, now: float) -> void :
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		return
	for h in pic.hull_list(true):
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead:
			continue
		_seen_batteries[(v as Vehicle).get_instance_id()] = {
			"at": h.at, "when": float(h. when ), "team": int(h.team)}
	for id in _seen_batteries.keys():
		var v = instance_from_id(id)
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead\
		or now - float(_seen_batteries[id]. when ) > BATTERY_MEMORY:
			_seen_batteries.erase(id)





func _fire_prep(v: Vehicle, p: CommanderPersonality, assaults: Array, 
		now: float) -> bool:
	if not p.prep_fire or assaults.is_empty():
		return false
	for job in assaults:
		var at: Vector3 = job.at



		var bk: = _bunker_near(v.team, at)
		if bk != Vector3.INF:
			at = bk
		var key: = _key(at)
		if _prepped.has(key):
			continue
		if v.launcher.refusal(at) != "":
			continue
		var d: = _nearest_friendly_distance(v.team, at)



		if d > PREP_FAR or d < PREP_NEAR:
			continue


		HowitzerFuze.general(v.launcher, at, bk != Vector3.INF)
		if not v.launcher.fire_mission(at, GradLauncher.SHEAF_MIN * 1.5):
			HowitzerFuze.drop(v.launcher)
			continue
		_prepped[key] = now
		_missions += 1
		_preps += 1
		return true
	return false














const ARMOUR_STILL: = 8.0
const ARMOUR_STILL_R: = 3.0
const ARMOUR_SEEN: = 4.0
const ARMOUR_MEMORY: = 45.0



var _standing: = {}

var _shelled: = {}


func _remember_standing(team: int, now: float) -> void :
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		return
	var mine: Dictionary = _standing.get(team, {})
	var seen: = {}
	for h in pic.hull_list():
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead\
		or bool(h.battery) or bool(h.heli):
			continue
		var id: = (v as Vehicle).get_instance_id()
		seen[id] = true
		var at: Vector3 = h.at
		var was: Dictionary = mine.get(id, {})
		if was.is_empty() or (was.at as Vector3).distance_to(at) > ARMOUR_STILL_R:
			mine[id] = {"at": at, "since": now, "when": float(h. when )}
		else:
			was. when = float(h. when )
	for id in mine.keys():
		if not seen.has(id):
			mine.erase(id)
	_standing[team] = mine
	_forget(_shelled, now, ARMOUR_MEMORY)


func _fire_armour(v: Vehicle, now: float) -> bool:
	var mine: Dictionary = _standing.get(v.team, {})
	var best: = Vector3.INF
	var best_id: = 0
	var best_d: = INF
	for id in mine:
		var m: Dictionary = mine[id]
		if now - float(m.since) < ARMOUR_STILL or now - float(m. when ) > ARMOUR_SEEN\
		or _shelled.has(id):
			continue
		var at: Vector3 = m.at
		if v.launcher.refusal(at) != "":
			continue
		if _nearest_friendly_distance(v.team, at) < PREP_NEAR:
			continue
		var d: = v.global_position.distance_to(at)
		if d < best_d:
			best_d = d
			best = at
			best_id = id
	if best == Vector3.INF:
		return false


	var hull = instance_from_id(best_id)

	HowitzerFuze.ask(v.launcher, false)
	if v.launcher is HeavyArtilleryLauncher and hull is Vehicle\
	and (v.launcher as HeavyArtilleryLauncher).fire_unit(hull as Vehicle):
		_on_units += 1
	elif not v.launcher.fire_mission(best, GradLauncher.SHEAF_MIN):
		HowitzerFuze.drop(v.launcher)
		return false
	_shelled[best_id] = now
	_missions += 1
	_armour += 1
	return true




const PREP_BUNKER_R: = 30.0


func _bunker_near(team: int, at: Vector3) -> Vector3:
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		return Vector3.INF
	var best: = Vector3.INF
	var bd: = PREP_BUNKER_R
	for id in pic.works:
		var w: Dictionary = pic.works[id]

		if not String(w.get("kind", "")) in ["bunker", "post"] or int(w.get("team", team)) == team:
			continue
		var d: float = (w.at as Vector3).distance_to(at)
		if d < bd:
			bd = d
			best = w.at
	return best



func _nearest_friendly_distance(team: int, to: Vector3) -> float:
	var best: = INF
	for s: Soldier in game.soldiers:
		if s.team != team or s.dead or s.downed or s.stowed():
			continue
		best = minf(best, s.global_position.distance_to(to))
	return best





func _consider_move(v: Vehicle, team: int, now: float) -> void :
	if v.tracks_dead or v.has_orders() or v.launcher.rounds <= 0:
		return
	var id: = v.get_instance_id()
	if now - float(_moved.get(id, -999.0)) < REPOSITION_GAP:
		return
	var reach: = _something_in_reach(v)
	if reach:
		_idle[id] = now
		return
	var since: float = float(_idle.get(id, now))
	if not _idle.has(id):
		_idle[id] = now
		return
	if now - since < IDLE_BEFORE_MOVE:
		return

	var to: = _forward_post(v, team)
	if to == Vector3.INF:
		return
	v.order_to(to)
	_moved[id] = now
	_idle[id] = now
	_moves += 1







func _something_in_reach(v: Vehicle) -> bool:
	var pic: RtsPicture = pictures.get(v.team)
	if pic == null:
		return false
	for c in pic.contact_list():
		if v.launcher.refusal(c.pos) == "":
			return true
	for id in pic.bases:
		if v.launcher.refusal(pic.bases[id].at) == "":
			return true
	for id in pic.sheds:
		if v.launcher.refusal(pic.sheds[id].at) == "":
			return true
	return false








func _forward_post(v: Vehicle, team: int) -> Vector3:
	var mark: = Vector3.INF
	var best: = INF
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		return Vector3.INF
	for id in pic.bases:
		var d: float = v.global_position.distance_to(pic.bases[id].at)
		if d < best:
			best = d
			mark = pic.bases[id].at
	if mark == Vector3.INF:
		for c in pic.contact_list():
			var d: float = v.global_position.distance_to(c.pos)
			if d < best:
				best = d
				mark = c.pos
	if mark == Vector3.INF:
		return Vector3.INF
	var home: = _gate_of(team)
	var back: = home - mark
	back.y = 0.0
	if back.length_squared() < 1.0:
		back = v.global_position - mark
		back.y = 0.0
	if back.length_squared() < 1.0:
		return Vector3.INF

	var post: = mark + back.normalized() * (float(v.launcher.reach_max()) * STANDOFF)





	var half: float = game.arena.half - 14.0 if game.arena != null else 100.0
	post.x = clampf(post.x, - half, half)
	post.z = clampf(post.z, - half, half)
	if game.map != null and game.map.covers(post):
		post = game.map.nearest_free_vehicle(post)
	return Vector3(post.x, 0.0, post.z)




func _gate_of(team: int) -> Vector3:
	if net != null and team < net.gates.size() and net.gates[team] != Vector3.INF:
		return net.gates[team]
	if game.arena != null and team < game.arena.spawns.size():
		return game.arena.spawns[team]
	return Vector3.ZERO




func _key(at: Vector3) -> Vector2i:
	return Vector2i(int(round(at.x / 10.0)), int(round(at.z / 10.0)))


func _forget(d: Dictionary, now: float, life: float) -> void :
	for k in d.keys():
		if now - float(d[k]) > life:
			d.erase(k)


func _now() -> float:
	return float(SimClock.ms()) * 0.001






func summary(team: int) -> String:
	var guns: = 0
	var rounds: = 0
	var busy: = 0
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or not v.is_battery():
			continue
		guns += 1
		if v.launcher != null:
			rounds += v.launcher.rounds
			if v.launcher.busy():
				busy += 1
	if guns == 0:
		return ""
	return " guns=%d(%d busy) rds=%d prep=%d cb=%d arm=%d shift=%d" % [
		guns, busy, rounds, _preps, _cb, _armour, _moves]
