class_name MissileWarning
extends RefCounted






















static var on: bool = not UserArgs.args.has("--nomissilewarn")

static var mine_on: bool = UserArgs.args.has("--myhullsreact")


const SEE_R: = 260.0
const NEAR_R: = 70.0

const SHTORA_R: = 420.0

const LINE_R: = 7.0

const REACT_GAP: = 7.0

const BACK: = 24.0

const DODGE_S: = 1.6
const DODGE_AMP: = 7.0

const SMOKES: = 2

const HIT_BY_MS: = 500


static var warned: = 0
static var smoked: = 0
static var backed: = 0
static var dodged: = 0
static var faced: = 0
static var unseen: = 0
static var shtora: = 0


static func _now() -> float:
	return float(SimClock.ms()) * 0.001




static func _reacts(h) -> bool:
	if h == null or not is_instance_valid(h) or h.dead or h.heli != null or h.net_puppet or h.railed:
		return false
	if h.is_logistics() or h.is_battery() or h.tracks_dead:
		return false
	if h.crew != null and not h.crew.can_drive():
		return false
	return not h.player or mine_on





static func launched(g: Node, p: int, by: Node, team: int, from: Vector3, vel: Vector3) -> void :
	if not on or g == null or Net.puppet():
		return
	var P: = NetVehicles.P
	if p != P.ROCKET and p != P.SPIKE and p != P.HELLFIRE and p != P.HELI_ROCKET:
		return
	var dir: = Vector3(vel.x, 0.0, vel.z)
	if dir.length_squared() < 1e-06:
		return
	dir = dir.normalized()
	var list = g.get("vehicles")
	if list == null:
		return

	var guided: bool = p == P.SPIKE or p == P.HELLFIRE or (p == P.ROCKET and by is Vehicle)
	var standoff: bool = guided or p == P.HELI_ROCKET
	var reach: = SHTORA_R if guided else SEE_R
	var best = null
	var best_t: = INF
	for h in list:
		if h == null or not is_instance_valid(h) or h.dead or h.heli != null or int(h.team) == team:
			continue
		var rel: Vector3 = h.global_position - from
		rel.y = 0.0
		var t: = rel.dot(dir)
		if t < 2.0 or t > reach or t >= best_t:
			continue
		if (rel - dir * t).length() > LINE_R:
			continue
		best_t = t
		best = h
	if best == null or not _reacts(best):
		return
	var d: float = best.global_position.distance_to(from)
	var by_shtora: bool = guided and best.kind == Vehicle.Kind.T90
	if not by_shtora and d > NEAR_R:
		if d > SEE_R or not best._sees_point(best.sight_point(), from + Vector3.UP * 0.6):
			return
	warned += 1
	if by_shtora:
		shtora += 1
	_answer(g, best, from, true, standoff)





static func hit(h, from: Vector3) -> void :
	if not on or from == Vector3.INF or Net.puppet() or not _reacts(h):
		return

	if _now() - float(h.get_meta(&"mw_t", -1000000000.0)) < REACT_GAP:
		return
	var g = h.game
	if g == null:
		return
	var src = h.hit_by
	var named: bool = src != null and is_instance_valid(src) and SimClock.ms() - int(h.hit_by_ms) < HIT_BY_MS
	if named:
		var st = src.get("team")
		if st != null and int(st) == int(h.team):
			return
	var at: = from
	if named and src is Node3D:
		at = (src as Node3D).global_position
		if _saw(h, src):
			return
	else:
		var dir: Vector3 = from - h.global_position
		dir.y = 0.0
		if dir.length_squared() < 0.01:
			return
		at = h.global_position + dir.normalized() * 120.0
	unseen += 1
	_answer(g, h, at, false, true)



static func _saw(h, src) -> bool:
	var sight: Vector3 = h.sight_point()
	if src is Vehicle:
		var v: Vehicle = src

		var gt = h.game.get("sim_time") if h.game != null else null
		var now: = float(gt) if gt != null else float(SimClock.ms()) * 0.001
		return now - v.seen_t(h.team) < 3.0 or h.sees_hull(sight, v)
	if src is Soldier:
		var s: Soldier = src
		return not s.hidden_from(h.global_position) and h._can_see(sight, s)
	return false




static func _answer(g, h, threat: Vector3, launch: bool, back_out: bool) -> void :
	var now: = _now()
	var to: Vector3 = threat - h.global_position
	to.y = 0.0
	if to.length_squared() < 1.0:
		return
	to = to.normalized()
	if now - float(h.get_meta(&"mw_t", -1000000000.0)) < REACT_GAP:
		if launch:
			_dodge(h, threat)
		return
	h.set_meta(&"mw_t", now)
	_smoke(g, h, to)
	if launch and absf(h._speed) > 1.0:
		_dodge(h, threat)
	elif h.can_face() and not h.has_orders():
		h.face_dir = to
		faced += 1
	if back_out and not h.player and _may_back(h) and WayBack.back_out(h, BACK) and h.way_back != null:
		h.way_back.held = true
		backed += 1




static func _may_back(h) -> bool:
	if h.pit != null or h.attacking() or h.way_back != null or h.hull_direct != null:
		return false
	if h.hull_ammo != null and h.hull_ammo.busy():
		return false
	if h.tactics != null and h.tactics.engaged():
		return false
	return true



static func _smoke(g, h, to: Vector3) -> void :
	if not ArmourTactics.smoke_on:
		return
	var up = g.get("smokes")
	if up is Array and (up as Array).size() >= ArmourTactics.SMOKE_CAP:
		return
	var t = h.tactics
	if t != null:
		if t.smoke_left <= 0:
			return
		t.smoke_left -= 1
		t._smoke_t = t._now()
	else:
		var left: = int(h.get_meta(&"mw_smokes", SMOKES))
		if left <= 0:
			return
		h.set_meta(&"mw_smokes", left - 1)
	smoked += 1
	ArmourTactics.salvo(g, h, to)



static func _dodge(h, threat: Vector3) -> void :
	if absf(h._speed) < 0.8:
		return
	var nose: Vector3 = - h.global_transform.basis.z
	nose.y = 0.0
	var to: Vector3 = threat - h.global_position
	to.y = 0.0
	h.dodge_t = DODGE_S
	h.dodge_dir = -1.0 if nose.cross(to).y > 0.0 else 1.0
	dodged += 1




static func dodge_aim(h, aim: Vector3, delta: float) -> Vector3:
	h.dodge_t = maxf(0.0, float(h.dodge_t) - delta)
	var nose: Vector3 = - h.global_transform.basis.z
	nose.y = 0.0
	if nose.length_squared() < 1e-06:
		return aim
	nose = nose.normalized()
	var left: = Vector3( - nose.z, 0.0, nose.x)
	return aim + left * float(h.dodge_dir) * DODGE_AMP


static func summary() -> String:
	return "warned %d (shtora %d) unseen %d | smoked %d faced %d dodged %d backed %d" % [warned, shtora, unseen, 
		smoked, faced, dodged, backed]
