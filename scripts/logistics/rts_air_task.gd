class_name RtsAirTask
extends RefCounted


















































static func round2() -> bool:
	return not UserArgs.args.has("--oldround2")
static var round2_on: bool = round2()
static var on: bool = not UserArgs.args.has("--oldairtask") and round2()
static var shell_look_on: bool = not UserArgs.args.has("--noairshellook") and round2()


const TASK_R: = 900.0

const FRESH_S: = 15.0

const HOME_R: = 350.0

const HIT_R: = 120.0
const HIT_LIFE: = 60.0

const LONE_R: = 80.0


const HELD_R: = 110.0
const HELD_MEN: = 4.0
const HELD_K: = 1.6

const SUPPORT_R: = 70.0


const AA_HULL_R: = 240.0
const AA_MAN_R: = 170.0

const ROUTE_STEP: = 60.0

const GAP: = 4.0

const HUNT_LIFE: = 75.0

const DIST_K: = 400.0
const PRI: = [3.0, 2.0, 1.5, 1.0]
const PRI_NAME: = ["P1", "P2", "P3", "P4"]

const BATTERY_HIT_R: = 600.0



const SHELL_NEAR: = 60.0
const SHELL_LIFE: = 60.0
const SHELL_MIN: = 2
const SHELL_EXPLAINED_R: = 700.0
const SHELL_ARC: = deg_to_rad(45.0)
const LOOK_D: = 400.0
const SHELL_GAP: = 45.0
const SHELL_KEEP: = 64
const BEARINGS: = 16



static var _rounds: Array = []

var air = null

var _gap: = {}

var _hunt: = {}

var _flak: = {}
var counts: = [0, 0, 0, 0]
var hunts: = 0
var found: = 0
var skipped_aa: = 0

var pulled: = 0

var shell_looks: = 0
var _shell_t: = {}


func setup(a) -> void :
	air = a


func _now() -> float:
	return float(SimClock.ms()) * 0.001




func step(team: int, v: Vehicle) -> bool:
	if air == null or v == null or not is_instance_valid(v) or v.heli == null:
		return false
	var id: = v.get_instance_id()
	var now: = _now()
	if _hunt.has(id):
		var h: Dictionary = _hunt[id]
		var live = v.heli._live_target()
		if live != null and v.heli.dest != Vector3.INF:

			if v.attack(live):
				found += 1
				air._order[id] = now
			_hunt.erase(id)
			return true
		if v.heli.has_orders() and now - float(h.t) < HUNT_LIFE:
			return true
		_hunt.erase(id)
	if not can_task(v):
		return false
	if now - float(_gap.get(id, - INF)) < GAP:
		return false
	var t: = target(team, v, true)
	if t.is_empty():
		return _shell_look(team, v, now)
	_gap[id] = now
	var pri: int = int(t.pri)
	counts[pri] = int(counts[pri]) + 1
	air._order[id] = now
	var obj = t.get("obj")
	if bool(t.fresh) and obj != null and v.attack(obj):
		if bool(t.held):
			v.heli.range_attack = true
		return true

	var at: Vector3 = t.at
	v.order_to(at)
	_hunt[id] = {"at": at, "t": now, "pri": pri}
	hunts += 1
	return true




func shot_at(id: int) -> void :
	_hunt.erase(id)
	_gap.erase(id)
	pulled += 1




func can_task(v: Vehicle) -> bool:
	var hl: Helicopter = v.heli
	if v.player or v.dead or hl.door_gun != null or hl.down() or hl.damaged() or hl.dry() or hl.held:
		return false
	if v.hp < v.max_hp() * Helicopter.HURT_HOME:
		return false

	if hl.evade != null and hl.evade.active():
		return false

	if Helicopter.flares_on and hl.flares <= 0:
		return false
	var id: = v.get_instance_id()
	if air._lift.has(id) or air._looking.has(id):
		return false
	if v.bay != null and (v.bay.aboard() > 0 or v.bay.has_claims()):
		return false
	if hl.has_orders():
		return false
	if not hl.airborne() and hl._rearm_t > 0.0 and hl.rockets < hl.pass_rockets and hl.hellfires <= 0:
		return false
	return true




func target(team: int, v: Vehicle, count: = false) -> Dictionary:
	if air == null or v == null or not is_instance_valid(v):
		return {}
	var pic: RtsPicture = air.pictures.get(team)
	var cmd = air.cmd
	if pic == null or cmd == null or cmd.brain == null or air.game == null or air.net == null:
		return {}
	var intel: RtsIntel = cmd.brain.intel
	var game: Node = air.game
	var from: Vector3 = v.global_position
	var now: = _now()
	var flak: = _flak_list(team, intel, now)
	var bases: = _bases(team)
	var objs: = _objectives(team)
	var hulls: Array = pic.hull_list()
	var best: = {}
	var best_s: = 0.0
	for hd: Dictionary in hulls:
		var o = hd.get("v")
		if o == null or not is_instance_valid(o) or (o as Vehicle).dead or int((o as Vehicle).team) == team:
			continue
		var tv: = o as Vehicle
		if tv.heli != null and tv.heli.airborne():
			continue

		if RtsEstimator.role_of_hull(tv.kind) == RtsEstimator.Role.AA_HULL:
			continue
		var at: Vector3 = hd.at
		var d: = from.distance_to(at)
		if d > TASK_R:
			continue


		var top: float = float(PRI[_priority(tv, hd, at, bases, objs, hulls, false)]) * _worth(tv) / (1.0 + d / DIST_K)
		if top <= best_s:
			continue
		if Surrender.holds_fire(game, team, at, 15.0):
			continue
		var held: = _held(team, intel, at)

		var gun_truck: bool = Vehicle.ROLE[tv.kind] == Vehicle.Kind.TECHNICAL or tv.is_mrap()
		var standoff: float = _standoff(v, held or gun_truck)
		if _flak_route(flak, from, at, standoff):
			if count:
				skipped_aa += 1
			continue
		var pri: = _priority(tv, hd, at, bases, objs, hulls, held)
		var s: float = float(PRI[pri]) * _worth(tv) / (1.0 + d / DIST_K) / (HELD_K if held else 1.0)
		if s > best_s:
			best_s = s
			best = {"obj": tv, "at": at, "pri": pri, "fresh": now - float(hd. when ) <= FRESH_S, 
				"held": held or gun_truck, "score": s, "d": d}

	for oat: Vector3 in objs:
		var od: = from.distance_to(oat)
		if od > TASK_R or float(PRI[2]) * 0.6 / (1.0 + od / DIST_K) <= best_s\
		or _hull_near(hulls, oat, SUPPORT_R, team):
			continue
		var k: = _knot_at(pic, oat)
		if k.is_empty():
			continue
		var kat: Vector3 = k.at
		if Surrender.holds_fire(game, team, kat, 15.0):
			continue
		var kheld: = _held(team, intel, kat)
		if _flak_route(flak, from, kat, _standoff(v, kheld)):
			if count:
				skipped_aa += 1
			continue
		var ks: float = float(PRI[2]) * 0.6 / (1.0 + od / DIST_K) / (HELD_K if kheld else 1.0)
		if ks > best_s:
			best_s = ks
			best = {"obj": k.man, "at": kat, "pri": 2, "fresh": float(k.age) <= FRESH_S, "held": kheld, 
				"score": ks, "d": od}

	for sid in pic.sheds:
		var m: Dictionary = pic.sheds[sid]
		var so = instance_from_id(int(sid))
		if so == null or not is_instance_valid(so) or float(so.hp) <= 0.0 or int(so.team) == team:
			continue
		var sat: Vector3 = m.at
		var sd: = from.distance_to(sat)
		if sd > TASK_R or float(PRI[3]) * 0.4 / (1.0 + sd / DIST_K) <= best_s\
		or Surrender.holds_fire(game, team, sat, 15.0):
			continue
		var sheld: = _held(team, intel, sat)
		if _flak_route(flak, from, sat, _standoff(v, sheld)):
			if count:
				skipped_aa += 1
			continue
		var ss: float = float(PRI[3]) * 0.4 / (1.0 + sd / DIST_K) / (HELD_K if sheld else 1.0)
		if ss > best_s:
			best_s = ss
			best = {"obj": StructureDamage.Target.new(so as Node3D), "at": sat, "pri": 3, "fresh": true, 
				"held": sheld, "score": ss, "d": sd}
	return best



func _priority(tv: Vehicle, hd: Dictionary, at: Vector3, bases: Array, objs: Array, hulls: Array, 
		held: bool) -> int:
	var role: = RtsEstimator.role_of_hull(tv.kind)
	var armour: bool = role == RtsEstimator.Role.TANK or role == RtsEstimator.Role.IFV
	var battery: bool = bool(hd.get("battery", false))
	for b: Array in bases:
		var bd: float = Vector2(at.x - (b[0] as Vector3).x, at.z - (b[0] as Vector3).z).length()
		if (battery or armour) and bd <= HOME_R:
			return 0
		if bool(b[1]) and (bd <= HIT_R or (battery and bd <= BATTERY_HIT_R)):
			return 0
	if _hauls(tv) or ( not held and _lone(tv, at, hulls)):
		return 1
	for oat: Vector3 in objs:
		if Vector2(at.x - oat.x, at.z - oat.z).length() <= SUPPORT_R:
			return 2
	return 3



func _worth(tv: Vehicle) -> float:
	if tv.is_battery():
		return 1.0
	match RtsEstimator.role_of_hull(tv.kind):
		RtsEstimator.Role.TANK:
			return 1.0
		RtsEstimator.Role.IFV:
			return 0.8
		RtsEstimator.Role.TECH:
			return 0.6
	if _hauls(tv):
		return 0.7
	return 0.5



static func _hauls(tv: Vehicle) -> bool:
	return tv.is_soft_skin() or int(tv.kind) == Vehicle.Kind.AMMO



func _standoff(v: Vehicle, ranged: bool) -> float:
	if ranged:
		return float(v.heli.rocket_max) * Helicopter.RANGE_K
	return Helicopter.STANDOFF




func _held(team: int, intel: RtsIntel, at: Vector3) -> bool:
	if not RtsAir.patrol_hold_on:
		return false
	var R: = RtsEstimator.Role
	var mix: Dictionary = intel.near(team, at, HELD_R).get("mix", {})
	var men: = 0.0
	for role in [R.INF, R.MG, R.AT, R.DMR]:
		men += float(mix.get(role, 0.0))
	return men >= HELD_MEN or float(mix.get(R.AT, 0.0)) >= 1.0


func _lone(tv: Vehicle, at: Vector3, hulls: Array) -> bool:
	for hd: Dictionary in hulls:
		var o = hd.get("v")
		if o == null or o == tv or not is_instance_valid(o) or (o as Vehicle).dead:
			continue
		if int((o as Vehicle).team) != int(tv.team):
			continue
		if (hd.at as Vector3).distance_to(at) <= LONE_R:
			return false
	return true


func _hull_near(hulls: Array, at: Vector3, r: float, team: int) -> bool:
	for hd: Dictionary in hulls:
		var o = hd.get("v")
		if o == null or not is_instance_valid(o) or (o as Vehicle).dead or int((o as Vehicle).team) == team:
			continue
		if (hd.at as Vector3).distance_to(at) <= r:
			return true
	return false




func _knot_at(pic: RtsPicture, at: Vector3) -> Dictionary:
	var cs: Array = pic.contact_list()
	var best: = {}
	var best_n: = 1
	for c: Dictionary in cs:
		var e = c.get("enemy")
		if e == null or not is_instance_valid(e) or (c.pos as Vector3).distance_to(at) > 60.0:
			continue
		var n: = 0
		for o: Dictionary in cs:
			if (o.pos as Vector3).distance_to(c.pos) < 14.0:
				n += 1
		if n > best_n:
			best_n = n
			best = {"at": c.pos, "man": e, "age": float(c.get("age", 0.0))}
	return best



func _bases(team: int) -> Array:
	var out: Array = []
	var ms: = SimClock.ms()
	for f in air.net.fobs:
		if not is_instance_valid(f) or int(f.team) != team or float(f.hp) <= 0.0:
			continue
		var hit_ms: = int(f.last_hit_ms)
		out.append([(f as Node3D).global_position, hit_ms > 0 and float(ms - hit_ms) <= HIT_LIFE * 1000.0])
	return out



func _objectives(team: int) -> Array:
	var out: Array = []
	var cmd = air.cmd
	if cmd == null or cmd.war == null or cmd.war.force == null:
		return out
	var force: RtsForce = cmd.war.force
	for g: Dictionary in force._groups.get(force._k(team), []):
		if int(g.phase) != RtsForce.Phase.ATTACK or int(g.plan) == RtsForce.Plan.PROBE:
			continue
		if bool(g.get("weak", false)) and not g.has("answer"):
			continue
		var tg: Dictionary = g.get("target", {})
		if tg.has("at"):
			out.append(tg.at as Vector3)
	return out




func _flak_list(team: int, intel: RtsIntel, now: float) -> Array:
	var cached: Array = _flak.get(team, [])
	if not cached.is_empty() and now - float(cached[0]) < 1.0:
		return cached[1]
	var out: Array = []
	var R: = RtsEstimator.Role
	var rec: Dictionary = intel._rec.get(team, {})
	for id in rec:
		var e: Dictionary = rec[id]
		var role: = int(e.get("role", -1))
		if role != R.AA_HULL and role != R.AA_MAN:
			continue
		var c: = RtsIntel.conf_of(e, now)
		if role == R.AA_HULL and c >= 0.3:
			out.append([e.pos as Vector3, AA_HULL_R])
		elif role == R.AA_MAN and c >= 0.5:
			out.append([e.pos as Vector3, AA_MAN_R])
	_flak[team] = [now, out]
	return out




func _flak_route(flak: Array, from: Vector3, at: Vector3, standoff: float) -> bool:
	if flak.is_empty():
		return false
	var dir: = Vector3(from.x - at.x, 0.0, from.z - at.z)
	if dir.length_squared() < 1.0:
		dir = Vector3.FORWARD
	var post: Vector3 = at + dir.normalized() * standoff
	var pts: = PackedVector3Array([at, post])
	var n: = int(ceil(Vector2(post.x - from.x, post.z - from.z).length() / ROUTE_STEP))
	for i in range(1, n):
		pts.append(from.lerp(post, float(i) / float(n)))
	for f: Array in flak:
		var p: Vector3 = f[0]
		var r: float = f[1]
		for q: Vector3 in pts:
			if Vector2(q.x - p.x, q.z - p.z).length() <= r:
				return true
	return false




static func note_round(at: Vector3, team: int, vel: Vector3) -> void :
	if not on or not shell_look_on or Net.puppet():
		return
	var h: = Vector2( - vel.x, - vel.z)
	if h.length_squared() < 0.01:
		return
	h = h.normalized()
	_rounds.append([at.x, at.z, SimClock.ms(), team, h.x, h.y])
	while _rounds.size() > SHELL_KEEP:
		_rounds.pop_front()



static func clear_rounds() -> void :
	_rounds.clear()





func look_for_shells(team: int) -> Vector3:
	if not shell_look_on or air == null or air.net == null or _rounds.is_empty():
		return Vector3.INF
	var pic: RtsPicture = air.pictures.get(team)
	var ms: = SimClock.ms()
	var best: = Vector3.INF
	var best_n: = SHELL_MIN - 1
	for f in air.net.fobs:
		if not is_instance_valid(f) or int(f.team) != team or float(f.hp) <= 0.0:
			continue
		var fp: Vector3 = (f as Node3D).global_position
		var sum: = Vector2.ZERO
		var n: = 0
		for r: Array in _rounds:
			if int(r[3]) == team or float(ms - int(r[2])) > SHELL_LIFE * 1000.0:
				continue
			if Vector2(float(r[0]) - fp.x, float(r[1]) - fp.z).length() > SHELL_NEAR:
				continue
			sum += Vector2(float(r[4]), float(r[5]))
			n += 1
		if n <= best_n or sum.length_squared() < 0.01:
			continue
		var a: = snappedf(atan2(sum.y, sum.x), TAU / float(BEARINGS))
		var dir: = Vector2(cos(a), sin(a))
		if _battery_that_way(pic, team, fp, dir):
			continue
		var half: float = (air.game.arena.half - 30.0) if air.game.get("arena") != null else LOOK_D
		best = Vector3(clampf(fp.x + dir.x * LOOK_D, - half, half), 0.0, clampf(fp.z + dir.y * LOOK_D, - half, half))
		best_n = n
	return best




func _battery_that_way(pic: RtsPicture, team: int, fp: Vector3, dir: Vector2) -> bool:
	if pic == null:
		return false
	for hd: Dictionary in pic.hull_list(true):
		var o = hd.get("v")
		if o == null or not is_instance_valid(o) or (o as Vehicle).dead or int((o as Vehicle).team) == team:
			continue
		var d: = Vector2((hd.at as Vector3).x - fp.x, (hd.at as Vector3).z - fp.z)
		if d.length() <= SHELL_EXPLAINED_R and (d.length() < 1.0 or absf(d.angle_to(dir)) <= SHELL_ARC):
			return true
	return false




func _shell_look(team: int, v: Vehicle, now: float) -> bool:
	if not shell_look_on or now - float(_shell_t.get(team, - INF)) < SHELL_GAP:
		return false
	var look: = look_for_shells(team)
	if look == Vector3.INF:
		return false
	var cmd = air.cmd
	if cmd == null or cmd.brain == null:
		return false
	if _flak_route(_flak_list(team, cmd.brain.intel, now), v.global_position, look, 0.0):
		skipped_aa += 1
		return false
	var id: = v.get_instance_id()
	_shell_t[team] = now
	_gap[id] = now
	v.order_to(look)
	_hunt[id] = {"at": look, "t": now, "pri": 0}
	shell_looks += 1
	air._order[id] = now
	return true



func summary() -> String:
	if not on:
		return ""
	return " task=P1:%d P2:%d P3:%d P4:%d hunt=%d found=%d aa=%d shells=%d" % [int(counts[0]), int(counts[1]), 
		int(counts[2]), int(counts[3]), hunts, found, skipped_aa, shell_looks]
