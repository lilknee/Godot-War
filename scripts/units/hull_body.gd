class_name HullBody
extends RefCounted





























const HULL_SKIN: = preload("res://scripts/vehicles/hull_skin.gd")

static var hand_on: bool = not UserArgs.args.has("--nohullhand")


const HAND_HIGH: = 1.26
const HAND_LOW: = 0.98


const REACH_ON: = 0.92
const REACH_OFF: = 0.99

const PLANT_AHEAD: = 0.22
const PLANT_BEHIND: = 0.2
const PLANT_T: = 0.26
const PLANT_LIFT: = 0.07

const LEAN_IN: = 0.26

const HAND_IN: = 5.0
const HAND_OUT: = 7.0

const ON_S: = Vector2(5.0, 11.0)
const OFF_S: = Vector2(2.0, 5.0)

const PALM: = 0.035


const LANES: = [Vector2(0.0, 0.03), Vector2(0.2, 0.03), Vector2(-0.2, 0.03), Vector2(0.0, 0.06), 
	Vector2(0.36, 0.04), Vector2(-0.36, 0.04), Vector2(0.5, 0.05), Vector2(-0.5, 0.05)]

var hull: Vehicle = null





var own_way: = false

var hand_w: = 0.0

var _want: = false

var _hand_local: = Vector3.INF
var _from_local: = Vector3.INF
var _plant_t: = 1.0

var _n_local: = Vector3.ZERO
var _top: = false

var _beat_on: = true
var _beat_at: = 0.0

var _never: = false

var _lean: = Vector3.ZERO

var _skin = null


enum Over{NONE, REST, LEDGE}
var over: int = Over.NONE
var crest_local: = Vector3.INF
var over_aim: = Vector3.INF

static var over_plans: = [0, 0, 0]

var why: = "-"

static var pushes: = 0


func begin(b: Soldier, v: Vehicle) -> void :
	hull = v
	_skin = HULL_SKIN.of(v)
	over = Over.NONE
	_over = false
	_never = (b.get_instance_id() % 3) == 0
	_beat_on = true
	_beat_at = _now() + randf_range(1.0, 4.0)
	_hand_local = Vector3.INF
	_want = false



func end(b: Soldier) -> void :
	_want = false
	_over = false
	over = Over.NONE
	hand_w = 0.0
	_lean = Vector3.ZERO
	if b != null and is_instance_valid(b) and b._pose != null:
		b._pose.hull_hand = 0.0
		b._pose.hull_walker = false
		b._pose.brush_drift = Vector3.ZERO
	hull = null



func idle() -> void :
	_want = false
	_over = false




func busy(across: = false) -> void :
	_want = false
	_over = across




func net_want(on: bool) -> void :
	_want = on
	_over = false



func wanted() -> bool:
	return _want


static func _now() -> float:
	return float(SimClock.ms()) * 0.001



func walk(b: Soldier, rec: Dictionary, fights: bool, _threat_at: Vector3, _delta: float) -> void :
	var now: = _now()
	if now >= _beat_at:
		_beat_on = not _beat_on
		_beat_at = now + (randf_range(ON_S.x, ON_S.y) if _beat_on else randf_range(OFF_S.x, OFF_S.y))
	_over = false
	_want = hand_on and not _never and _beat_on and int(rec.row) == 0 and not b.reloading and not b.throwing\
	and b.suppression < 0.55 and not (fights and b.aiming)




func plan_over(b: Soldier, aim_at: Vector3) -> void :
	over = Over.NONE
	over_aim = Vector3.INF
	if _skin == null or hull == null or not is_instance_valid(hull) or aim_at == Vector3.INF:
		over_plans[Over.NONE] += 1
		return
	var inv: = hull.global_transform.affine_inverse()
	var l: Vector3 = inv * b.global_position
	var t: Vector3 = inv * aim_at
	var flat: = Vector3(t.x - l.x, 0.0, t.z - l.z)
	var dist: = flat.length()
	if dist < 6.0:
		over_plans[Over.NONE] += 1
		return
	var into: = flat / dist
	var cs: Array = _skin.crests(l, into, l.y)

	for i in range(cs.size() - 1, -1, -1):
		var c: Vector3 = cs[i]
		if c.y - l.y > _skin.CREST_AIM:
			continue
		var from: = c + Vector3.UP * 0.17 + into * 0.05
		if _skin.clear_over(from, (t - from).normalized(), 0.07):
			over = Over.REST
			crest_local = c
			over_aim = aim_at
			break

	if over == Over.NONE and not cs.is_empty():
		var c2: Vector3 = cs[cs.size() - 1]
		var from2: = c2 + Vector3.UP * 0.17 + into * 0.05
		var dir2: = (t - from2).normalized()
		for lane in LANES:
			var d2: = into.rotated(Vector3.UP, float(lane.x))
			d2.y = maxf(dir2.y, float(lane.y))
			d2 = d2.normalized()
			if _skin.clear_over(from2, d2, 0.06):
				over = Over.LEDGE
				crest_local = c2
				over_aim = hull.global_transform * (from2 + d2 * dist)
				break
	over_plans[over] += 1



func crest_world() -> Vector3:
	if hull == null or not is_instance_valid(hull) or crest_local == Vector3.INF:
		return Vector3.INF
	return hull.ride_xf() * crest_local




func _touch(at: Vector3, feet_y: float) -> Array:
	if _skin != null:
		return _skin.touch(at, feet_y)
	var box: Vector3 = Vehicle.HULL[hull.kind]
	var hw: = box.x * 0.5
	var hl: = box.z * 0.5
	var p: = Vector3(clampf(at.x, - hw, hw), at.y, clampf(at.z, - hl, hl))
	var n: = Vector3.ZERO

	var dx: = absf(at.x) - hw
	var dz: = absf(at.z) - hl
	if dx >= dz:
		n = Vector3(signf(at.x), 0.0, 0.0)
		p.x = hw * signf(at.x)
	else:
		n = Vector3(0.0, 0.0, signf(at.z))
		p.z = hl * signf(at.z)
	p.y = minf(at.y, box.y - 0.08)
	return [p, n, false, true]



func push(b: Soldier, delta: float) -> void :
	var pose = b._pose
	if pose == null:
		return
	pose.hull_walker = true
	pushes += 1
	if hull == null or not is_instance_valid(hull) or hull.dead:
		_want = false
	var target: = 0.0
	why = "not wanted" if not _want else "hands busy"
	if _want and not (b.aiming or b.blind_fire or b.bracing or b.throwing or b.reloading or b.firing_rpg
			or b.downed or b.dead or b.crawling or b.vault_state != Soldier.Vault.NONE):
		var xf: = hull.ride_xf()
		var inv: = xf.affine_inverse()
		var arm: float = pose._arm_len * Soldier.MODEL_SCALE
		var fwd: = Vector3( - b.global_transform.basis.z.x, 0.0, - b.global_transform.basis.z.z).normalized()
		var left: = Vector3(fwd.z, 0.0, - fwd.x)
		var shoulder: = b.global_position + Vector3.UP * lerpf(1.46, 1.08, b.crouch_amount) + left * 0.19
		if pose.shoulders_ready:
			shoulder = b._skel.global_transform * (pose.shoulder_local[SoldierPose.LEFT] - pose.brush_drift_sk)

		var ask: = shoulder + fwd * PLANT_AHEAD
		ask.y = b.global_position.y + lerpf(HAND_HIGH, HAND_LOW, b.crouch_amount)
		var t: Array = _touch(inv * ask, (inv * b.global_position).y)
		var spot: Vector3 = t[0]
		var n: Vector3 = t[1]
		var nw: = (xf.basis * n).normalized()


		var to_it: = xf * spot - shoulder
		to_it.y = 0.0
		var toward: = to_it.normalized() if to_it.length_squared() > 0.0001 else - nw
		var side_ok: = toward.dot(left) > 0.25 or toward.dot(fwd) > 0.45
		why = "the plate is on his right"
		if not bool(t[3]):
			side_ok = false
			why = "nothing there to put a hand on"
		if side_ok:
			if _hand_local == Vector3.INF or hand_w < 0.04:
				_hand_local = spot
				_from_local = spot
				_plant_t = 1.0
				_n_local = n
				_top = bool(t[2])
			elif _plant_t >= 1.0:
				var held: = xf * _hand_local
				var rel: = held - shoulder
				if - rel.dot(fwd) > PLANT_BEHIND or rel.length() > REACH_OFF * arm:
					_from_local = _hand_local
					_hand_local = spot
					_plant_t = 0.0
					_n_local = n
					_top = bool(t[2])
			var held2: = xf * _hand_local
			var need: = (held2 - (shoulder + _lean)).length() / maxf(arm, 0.01)
			var lim: = REACH_OFF if hand_w > 0.5 else REACH_ON

			var gap: = (held2 - shoulder)
			gap.y = 0.0
			var short: = maxf(gap.length() - arm * 0.72, 0.0)
			var lean_want: = gap.normalized() * minf(short, LEAN_IN) if gap.length() > 0.01 else Vector3.ZERO
			_lean = _lean.lerp(lean_want, 1.0 - exp(-4.0 * delta))
			why = "out of reach (%.2f of his arm)" % need
			if need <= lim:
				target = 1.0
				why = ""
	if target <= 0.0:
		_lean = _lean.lerp(Vector3.ZERO, 1.0 - exp(-3.0 * delta))
	hand_w = move_toward(hand_w, target, (HAND_IN if target > hand_w else HAND_OUT) * delta)
	if hand_w <= 0.001 or _hand_local == Vector3.INF or hull == null or not is_instance_valid(hull):
		pose.hull_hand = 0.0
		if _lean.length_squared() < 1e-06:
			_lean = Vector3.ZERO
		pose.brush_drift = _lean
		return
	var xf2: = hull.ride_xf()
	var at_local: = _hand_local
	if _plant_t < 1.0:
		_plant_t = minf(1.0, _plant_t + delta / PLANT_T)
		var s: = _plant_t * _plant_t * (3.0 - 2.0 * _plant_t)
		at_local = _from_local.lerp(_hand_local, s) + _n_local * sin(_plant_t * PI) * PLANT_LIFT
	var nw2: = (xf2.basis * _n_local).normalized()
	pose.hull_hand_at = xf2 * at_local + nw2 * PALM
	pose.hull_hand_n = nw2
	pose.hull_hand_top = _top
	pose.hull_hand = hand_w * hand_w * (3.0 - 2.0 * hand_w)
	pose.brush_drift = _lean




func fire_excludes(ex: Array) -> void :
	if hull != null and is_instance_valid(hull) and _over:
		ex.append(hull.get_rid())



var _over: = false
